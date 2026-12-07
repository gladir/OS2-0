{ @author: Sylvain Maltais (support@gladir.com)
  @created: 2026
  @website(https://www.gladir.com/clonedraw)
  @website(https://www.gladir.com/os2-0)
  @abstract(Target: OS2PC -COS2)
  @description: SOLDERUN - SolderRun-BPM, editeur de diagrammes de flux de
                donnees (DFD) hierarchiques, pour le Presentation Manager
                d'OS2-Zero (dossier Developer Kit du bureau).
}

{ Portage vers OS2-Zero (OS2PC -COS2) de SR.PAS du depot CloneDRAW (clone
  de SolderRun) : le modele (processus, magasins, entites externes, flux,
  decomposition hierarchique 1, 1.1, 1.1.1...), les dictionnaires, les
  rapports, la verification, les formats de fichiers (.SRD natif, lecture
  des .DFD de SolderRun 3.1 et 2.2.4, export SVG et CSV) et les cinq
  langues (LANGUAGE=EN, GR, SP, IT ; francais par defaut) sont conserves.
  Pour OS/2, l'interface dessinee par la version DOS est remplacee par
  celle de Presentation Manager, avec l'apparence d'OS/2 Warp :
   - fenetre de PM avec sa barre de titre, son menu systeme et la barre
     de menus de PM construite a partir des tables de menus d'origine
     (Fichier, Edition, Affichage, Modele, Projet, Outils, Fenetre, Aide,
     sous-menus, mnemoniques ~, raccourcis, coches et choix grises) ; elle
     est refaite quand la liste des fichiers recents ou des fenetres
     change ;
   - menu contextuel du diagramme : menu surgissant de PM ;
   - fenetres de diagramme (MDI) dans le style d'OS/2 : cadre gris en
     relief, barre de titre bleu marine (grise si inactive) au titre
     centre, menu systeme a gauche (Restaurer, Reduire, Agrandir, Fermer),
     boutons Reduire et Agrandir a droite ;
   - palette d'outils flottante et barre d'outils en relief d'OS/2 ;
   - boites de dialogue de PM : messages et questions (WinMessageBox),
     saisie, formulaires (etiquettes, champs de saisie, cases a cocher,
     boutons de choix), listes (liste de PM, barre de defilement, boutons) ;
   - boite de fichiers de PM pour Ouvrir, Enregistrer sous, Fusionner,
     Scinder, Importer-Exporter, Fichiers HTML, Imprimer dans un fichier
     et l'enregistrement des rapports : nom du fichier, type de fichier
     (liste deroulante), unite, repertoires, fichiers, repertoire courant,
     boutons Ouvrir/Enregistrer, Annuler et Aide (FileDlg).
  SolderRun-BPM est distribue sous la licence MIT (Aide -> Licences).
  Le diagramme est dessine par le moteur de la version DOS dans une image
  en memoire de 640 x 480, montree dans la zone client par GpiDrawBits
  (les lignes 0 a 35, barre de titre et menus de la version DOS, ne sont
  pas montrees). Les cliquer-glisser (deplacer, redimensionner, plier un
  flux, defiler) gardent leur boucle d'origine, alimentee par la file de
  messages de PM. Maj + clic etend la selection.

  Parametres : SOLDERUN [fichier.SRD|fichier.DFD]
               SOLDERUN /EXEMPLE   ouvre un modele d'exemple (traitement
                                   des commandes, avec sa decomposition)

  En-tete de la version d'origine : }

{ @author: Sylvain Maltais (support@gladir.com)
  @created: 2026
  @version: 1.00
  @website(https://www.gladir.com/office-0)
  @abstract(Target: Turbo Pascal 7, Free Pascal
  @description: Clone de l'application SolderRun (SOLDERRUN-BPM) : editeur
                de diagrammes de flux de donnees (DFD) hierarchiques.
}

{ Liste de points implementes :
  ---------------------------------------------------------------------------
   1. Interface graphique style Windows : barre de titre, menus deroulants
      avec sous-menus (File, Edit, Display, Model, Project, Tools, Window,
      Help), barre d'outils, palette flottante d'outils, fenetre de diagramme
      (MDI) avec cadre "Context", barres de defilement et barre d'etat
   2. Souris et clavier : Alt+lettre, F10, fleches, Entree, Echap
   3. Objets DFD : processus (numero, nom, ressource), magasins (S-n),
      entites externes, flux (nom, qualifiant, point de pliage), textes
   4. Decomposition hierarchique : ouvrir/creer le diagramme enfant d'un
      processus, remonter au parent, numerotation 1, 1.1, 1.1.1 ...
   5. Edition : annuler/refaire, couper/copier/coller/dupliquer/effacer,
      tout selectionner, selectionner par nom, aller au diagramme
   6. Affichage : zoom, ajuster, taille du dessin, alignement, premier plan,
      arriere-plan, masquer/afficher, surlignage, redresser les flux,
      inverser le sens d'un flux, libelles et qualifiants
   7. Modele : listes des processus, flux, magasins, entites, ressources,
      qualifiants, diagrammes, description du modele, champs utilisateur
   8. Projet : dictionnaires (domaines, types, elements communs, structures,
      systemes cibles, concepts etendus) et description du projet
   9. Outils : verification d'integrite, nettoyage, generation de rapports,
      fusion, scission, arbre des processus, parent du processus racine,
      mise a jour de l'environnement, renumerotation, options
  10. Interface MDI : plusieurs modeles ouverts en meme temps (4 au maximum),
      chacun avec ses fenetres de diagrammes, son fichier, son historique
      d'annulation ; cascade, mosaique, fermer tout, icones
  11. Fichiers : lecture des fichiers .DFD de SolderRun (versions 3.1 et
      2.2.4 : processus, hierarchie, entites, magasins, flux, positions
      des processus), enregistrement/lecture au format natif .SRD, export
      SVG / CSV, import de processus (texte), rapport, impression texte
  12. Langues : francais par defaut, LANGUAGE=EN (anglais), LANGUAGE=GR
      (allemand), LANGUAGE=SP (espagnol), LANGUAGE=IT (italien)
}

Program SOLDERUN;

{$R-,S-,I-}

{ ====================================================================== }
{                              CONSTANTES                                }
{ ====================================================================== }

Const
 SCR_W        = 640;
 SCR_H        = 467;          { zone client de PM : lignes 0 a 466 }
 TITLE_H      = 18;
 MENU_Y       = 18;
 MENU_H       = 18;
 TOOL_Y       = 36;
 TOOL_H       = 28;
 STAT_H       = 16;
 NMENU        = 8;            { menus principaux }
 NMTOT        = 16;           { menus principaux + sous-menus }
 MAXITEM      = 24;

 { Couleurs VGA }
 cBlk=0; cNavy=1; cGrn=2; cCyn=3; cRed=4; cMag=5; cBrn=6; cLGr=7;
 cDGr=8; cLBl=9; cLGn=10; cLCy=11; cLRd=12; cLMg=13; cYel=14; cWht=15;

 { Codes de touches : caractere = ord ; etendue = 256 + code }
 K_ESC    = 27;
 K_ENTER  = 13;
 K_BKSP   = 8;
 K_TAB    = 9;
 K_UP     = 328;
 K_DOWN   = 336;
 K_LEFT   = 331;
 K_RIGHT  = 333;
 K_HOME   = 327;
 K_END    = 335;
 K_PGUP   = 329;
 K_PGDN   = 337;
 K_INS    = 338;
 K_DEL    = 339;
 K_F1     = 315;
 K_F2     = 316;
 K_F10    = 324;
 K_STAB   = 271;
 K_CF4    = 353;

 { Limites des donnees }
 MAXEL    = 130;
 MAXFL    = 180;
 MAXDG    = 50;
 MAXWIN   = 12;
 MAXDOC   = 4;
 MAXDE    = 40;
 NCAT     = 15;
 UNDOMAX  = 6;
 CBMAX    = 40;
 CBFMAX   = 60;
 MAXTL    = 400;

 NotOpts = 'Gane-Sarson|Yourdon|Merise|Ward-Mellor';

 { Genres d'objets }
 ekProc=1; ekStore=2; ekEnt=3; ekText=4; ekInfo=5; ekRect=6; ekRRect=7;
 ekEll=8; ekLine=9;

 { Outils de la palette }
 tlSelect=1; tlProc=2; tlEnt=3; tlStore=4; tlFlow=5; tlText=6;
 tlQual=7; tlRes=8; tlRect=9; tlRRect=10; tlEll=11; tlLineA=12; tlLineB=13;
 tlLineC=14; tlFuse=15; tlMove=16; tlNote=17;

 { Categories des dictionnaires }
 dcRes=1; dcQual=2; dcDom=3; dcType=4; dcComm=5; dcStruct=6; dcTarget=7;
 dcRule=8; dcEvent=9; dcLoc=10; dcCarac=11; dcCorr=12; dcSet=13; dcCat=14;
   dcComp=15;

 { Commandes }
 cmNew=101; cmOpen=102; cmClose=103; cmSave=104; cmSaveAs=105; cmPass=106;
 cmImpExp=107; cmReport=108; cmPageSetup=109; cmPrint=110; cmExit=111;
 cmUndo=120; cmRedo=121; cmCut=122; cmCopy=123; cmPaste=124; cmClear=125;
 cmDup=126; cmSelAll=127; cmSelect=128; cmGoto=129;
 cmToolbars=140; cmStraight=141; cmChgDir=142; cmFit=143; cmRestore=144;
 cmResize=145; cmHide=146; cmHilite=147; cmUnHilite=148; cmFont=149;
 cmDrawSize=150;
 cmLabName=151; cmLabQual=152; cmLabNum=153; cmLabRes=154;
 cmShowAll=155; cmFront=157; cmBack=158;
 cmZoom25=160; cmZoom50=161; cmZoom75=162; cmZoom100=163; cmZoom150=164;
 cmZoom200=165; cmZoomIn=166; cmZoomOut=167;
 cmAlL=170; cmAlR=171; cmAlT=172; cmAlB=173; cmAlH=174; cmAlV=175;
 cmMProc=180; cmMFlow=181; cmMStore=182; cmMEnt=183; cmMRes=184;
 cmMQual=185; cmMDiag=186; cmMDesc=187; cmMUdf=188;
 cmPDom=190; cmPType=191; cmPComm=192; cmPStruct=193; cmPTarget=194;
 cmPRule=195; cmPEvent=196; cmPLoc=197; cmPDesc=198;
 cmVerify=200; cmCleanup=201; cmGenList=203; cmGenTree=204; cmGenDict=205;
 cmMerge=206; cmSplit=207; cmTree=208; cmTreeUpd=209; cmParent=210;
 cmEnv=211; cmEnvFlow=212; cmRenum=213; cmWRM=214; cmOptions=216;
 cmAddIns=217;
 cmCascade=230; cmTileH=231; cmTileV=232; cmCloseAll=233; cmArrange=234;
 cmWin1=280;
 cmHelp=250; cmGuide=251; cmRelNotes=252; cmLicenses=253; cmAbout=254;
 cmProps=260; cmDecomp=261; cmParentUp=262; cmEnvUp=263; cmRename=264;
 cmCenter=265; cmNextObj=266; cmNote=267; cmFuse=268; cmMove=269;
 cmFitObj=300; cmLabShow=301; cmLabPlace=302; cmZoomNorm=303; cmZoomPan=304;
 cmGenCode=305; cmGenItems=306; cmGenHtml=307; cmGenTpl=308; cmPalettes=309;
 cmCtx=310; cmFlowSty0=311; cmFlowSty1=312; cmFlowSty2=313; cmFlowDash=314;
 cmRecent1=320; cmGuide2=330; cmGuide3=331; cmSelComp=332; cmShowSel=333;
 cmRenumAuto=334; cmRenumSel=335; cmEpurer=336; cmCompl=337;
 cmCSet=340; cmCCat=341; cmComp=342; cmCCarac=343; cmCCorr=344;
 cmCUpd=345; cmNotice=346; cmPopSty=347;

{ ====================================================================== }
{                                TYPES                                   }
{ ====================================================================== }

Type
 TElem = Record
  Used: Boolean;
  Kind: Byte;
  Id: Integer;
  Diag: Integer;
  X,Y,W,H: Integer;
  Z: Integer;
  Num: String[12];
  Name: String[40];
  Desc: String[40];
  Res: Integer;
  Child: Integer;
  Hid,Hi,Sel: Boolean;
  FS: Byte;
  U1,U2,U3: String[10];
  Qual,Str: Integer;
  Col,Fil: Byte;
  Code: String[20];
  Note: String[60];
 End;

 TFlow = Record
  Used: Boolean;
  Diag: Integer;
  A,B: Integer;                 { identifiants d'elements }
  Name: String[30];
  Desc: String[40];
  Qual: Integer;
  Bend: Boolean;
  BX,BY: Integer;
  Sel,Hid,Hi: Boolean;
  Num: String[8];
  Str: Integer;
  Col,Dir,Sty,Dsh: Byte;
  LOX,LOY: Integer;
 End;

 TDiag = Record
  Used: Boolean;
  Parent: Integer;              { identifiant du processus parent, 0 = racine }
  Title: String[40];
  W,H: Integer;
  NP: Integer;                  { prochain numero de processus }
 End;

 TModel = Record
  El: Array[1..MAXEL] Of TElem;
  Fl: Array[1..MAXFL] Of TFlow;
  Dg: Array[1..MAXDG] Of TDiag;
  NextId,NextZ: Integer;
  NS,NE,NF,NT: Integer;
 End;
 PModel = ^TModel;

 TDEntry = Record
  Name: String[20];
  Desc: String[44];
 End;
 TDict = Array[1..NCAT,1..MAXDE] Of TDEntry;
 PDict = ^TDict;

 TCfg = Record
  ProjName,Author: String[40];
  Desc1,Desc2: String[60];
  Ver: String[10];
  MName: String[40];
  MDesc: String[60];
  UdfN: Array[1..3] Of String[16];
  Pass: String[12];
  Grid: Integer;
  Snap,ShowGrid: Boolean;
  ShName,ShQual,ShNum,ShRes: Boolean;
  Landscape: Boolean;
  Margin: Integer;
  WRM,AutoOpen,AutoFit: Boolean;
  DefSty: Byte;
  Created,Modified: String[10];
  PW,PH: Integer;
  Notation: Byte;
  ZDesc: Array[1..3] Of Byte;
  ZJus: Array[1..3] Of Byte;
 End;

 TWin = Record
  Used: Boolean;
  Doc: Integer;
  Diag,Zoom: Integer;
  SX,SY: LongInt;
  X,Y,W,H: Integer;
  Iconic: Boolean;
 End;

 TDoc = Record
  Used: Boolean;
  M: PModel;
  D: PDict;
  Cfg: TCfg;
  US,RS: Array[1..UNDOMAX] Of PModel;
  UN,RN: Integer;
  FileN: String[79];
  Named,Modified,FromDFD,TreeOpen: Boolean;
 End;

 TEvent = Record
  { 0 rien, 1 touche, 2 bouton gauche bas, 3 bouton gauche haut,
    4 mouvement, 5 bouton droit bas }
  Kind : Byte;
  Key  : Word;
  X,Y,B: LongInt;
 End;

 TCBEl = Array[1..CBMAX] Of TElem;
 PCBEl = ^TCBEl;
 TCBFl = Array[1..CBFMAX] Of TFlow;
 PCBFl = ^TCBFl;

 TTL = Array[1..MAXTL] Of String[78];
 PTL = ^TTL;

 TForm = Record
  Title: String[44];
  N: Integer;
  Lbl: Array[1..14] Of String[28];
  Kind: Array[1..14] Of Byte;     { 0 texte, 1 nombre, 2 case, 3 dico, 4 choix }
  Val: Array[1..14] Of String[70];
  Opt: Array[1..14] Of String[70];
  Len: Array[1..14] Of Byte;
  Info: String[70];
 End;

{ ====================================================================== }
{                              VARIABLES                                 }
{ ====================================================================== }

Var
 Lang      : Integer;                 { 1 fr, 2 en, 3 de, 4 es, 5 it }
 Mdl       : PModel;
 Dict      : PDict;
 Cfg       : TCfg;
 ExtSel,CtxClick: Boolean;
 PopX,PopY,FuseA,LastEl: Integer;
 UStk,RStk : Array[1..UNDOMAX] Of PModel;
 UN,RN     : Integer;
 CBEl      : PCBEl;
 CBFl      : PCBFl;
 CBN,CBFN  : Integer;
 TL        : PTL;
 TLN       : Integer;
 FileN     : String[79];
 Named,Modified,FromDFD : Boolean;
 Quit      : Boolean;
 Docs      : Array[1..MAXDOC] Of TDoc;
 CurDoc    : Integer;
 Wn        : Array[1..MAXWIN] Of TWin;
 WZo      : Array[1..MAXWIN] Of Integer;   { ordre : dernier = actif }
 WCnt      : Integer;
 WMax      : Boolean;
 ToolBarOn,ToolBoxOn,StatusOn : Boolean;
 TbX,TbY   : Integer;
 CurTool   : Integer;
 StatMsg   : String[78];
 TreeOpen  : Boolean;

 MX,MY,MB,LastB : LongInt;
 PrevMX,PrevMY  : LongInt;
 LastClickT,LastClickX,LastClickY : LongInt;
 MenuOpen,MenuHi,SubOpen,SubHi : Integer;
 Dirty     : Boolean;


Const
 CanvasTop = 36;
 CanvasBot = 466;

{ ================================================================== }
{ OS/2-0 : PRESENTATION MANAGER, GRAPH ET CRT EMULES                  }
{ ================================================================== }
{ La version DOS dessine avec l'unite Graph du BGI (640 x 480, 16     }
{ couleurs) et lit le clavier et la souris dans sa propre boucle.     }
{ Ici :                                                               }
{  - le dessin va dans une image en memoire de 640 x 480 (un octet    }
{    par point), montree dans la zone client d'une fenetre de PM par  }
{    GpiDrawBits (seules les zones modifiees sont recopiees) ;        }
{  - les lignes 0 a MENU_H - 1 de la version DOS (barre de menus      }
{    dessinee par le programme) sont remplacees par la barre de       }
{    titre et la barre de menus de PM, construites a partir des       }
{    tables de menus d'origine (dans la langue choisie) ;             }
{  - les routines de Graph utilisees (Line, Rectangle, Bar, Circle,   }
{    Arc, FillEllipse, PieSlice, PutPixel, OutTextXY agrandi par      }
{    SetTextStyle, styles de trait et de remplissage) sont ecrites    }
{    ici ;                                                            }
{  - la file de messages de PM (WinPeekMsg) est videe dans une file   }
{    d'evenements : touches (WM_CHAR, en codes du BIOS de la version  }
{    DOS), clics (WM_BUTTON1DOWN), commandes des menus (WM_COMMAND) ; }
{  - les messages et les questions passent par WinMessageBox.         }
{ Palette de l'image : couleurs 0 a 15 du BGI, puis 16 a 31 : memes   }
{ couleurs foncees, lisibles sur le fond blanc des pages de texte.    }

Const
 NormalPut = 0;
 ClipOn = True; ClipOff = False;
 WM_SIZE = $0007; WM_COMMAND = $0020; WM_SYSCOMMAND = $0021; WM_PAINT = $0023;
 WM_CLOSE = $0029; WM_MENUEND = $0035; WM_QUIT = $002A; WM_INITMENU = $0033; WM_MOUSEMOVE = $0070;
 WM_BUTTON1DOWN = $0071; WM_BUTTON1UP = $0072; WM_BUTTON1DBLCLK = $0073;
 WM_BUTTON2DOWN = $0074; WM_CHAR = $007A;
 FCF_TITLEBAR = 1; FCF_SYSMENU = 2; FCF_MINBUTTON = $10; FCF_DLGBORDER = $100;
 FCF_TASKLIST = $800;
 HWND_DESKTOP = 1; HWND_TOP = 3;
 VK_SHIFT = 9;              { touche Maj (codes VK_ de PM) : WinGetKeyState }

 SWP_SIZE = 1; SWP_MOVE = 2; SWP_ZORDER = 4; SWP_SHOW = 8; SWP_ACTIVATE = $80;
 MIS_TEXT = 1; MIS_SEPARATOR = 4; MIS_SUBMENU = $10; MIA_CHECKED = $2000;
 MIA_DISABLED = $4000; MM_SETITEMATTR = $0192;
 MB_OK = 0; MB_YESNO = 4; MB_ICONQUESTION = $10; MB_ICONEXCLAMATION = $20;
 MB_INFORMATION = $30; MB_MOVEABLE = $4000; MBID_YES = 6;
 KC_CHAR = 1; KC_VIRTUALKEY = 2; KC_SCANCODE = 4; KC_SHIFT = 8; KC_CTRL = $10;
 KC_ALT = $20; KC_KEYUP = $40;
 VK_BACKSPACE = $05; VK_TAB = $06; VK_BACKTAB = $07; VK_NEWLINE = $08;
 VK_ESC = $0F; VK_PAGEUP = $11; VK_PAGEDOWN = $12; VK_END = $13; VK_HOME = $14;
 VK_LEFT = $15; VK_UP = $16; VK_RIGHT = $17; VK_DOWN = $18; VK_INSERT = $1A;
 VK_DELETE = $1B; VK_ENTER = $1E; VK_F1 = $20;
 SC_APPMENU = $8006; CMDSRC_ACCELERATOR = 3;
 PM_REMOVE = 1;
 FbW = 640; FbH = 480;
 EvQMax = 64;
 { evenements : 1 touche, 2 clic, 5 commande de menu (9999 = fermer) }
 EV_KEY = 1; EV_CLICK = 2; EV_CMD = 5; CMD_CLOSE = 9999;

Type
 PointType = Record
  X, Y : Integer;
 End;
 FillPatternType = Array[1..8] Of Byte;

Function WinInitialize(Fl : LongInt) : LongInt; External 'PMWIN';
Function WinCreateMsgQueue(Hab, N : LongInt) : LongInt; External 'PMWIN';
Function WinGetKeyState(HD, Vk : LongInt) : LongInt; External 'PMWIN';
Function WinPeekMsg(Hab, P, HF, First, Last, Fl : LongInt) : LongInt; External 'PMWIN';
Function WinDispatchMsg(Hab, P : LongInt) : LongInt; External 'PMWIN';
Function WinRegisterClass(Hab, PName, Proc, Style, Cb : LongInt) : LongInt; External 'PMWIN';
Function WinCreateStdWindow(HPar, Style, PFl, PCls, PTitle, CStyle, Hmod, Id, PClient : LongInt) : LongInt; External 'PMWIN';
Function WinDestroyWindow(H : LongInt) : LongInt; External 'PMWIN';
Function WinDefWindowProc(H, Msg, Mp1, Mp2 : LongInt) : LongInt; External 'PMWIN';
Function WinSysClassProc(H, Msg, Mp1, Mp2 : LongInt) : LongInt; External 'PMWIN' Name 'WINSYSCLASSPROC';
Function WinSubclassWindow(H, Proc : LongInt) : LongInt; External 'PMWIN';
Function WinBeginPaint(H, Hps, P : LongInt) : LongInt; External 'PMWIN';
Function WinEndPaint(Hps : LongInt) : LongInt; External 'PMWIN';
Function WinSetWindowPos(H, HB, X, Y, Cx, Cy, Fl : LongInt) : LongInt; External 'PMWIN';
Function WinSetWindowText(H, P : LongInt) : LongInt; External 'PMWIN';
Function WinMessageBox(HPar, HOwn, PText, PCap, Id, Fl : LongInt) : LongInt; External 'PMWIN';
Function WinSendMsg(H, Msg, Mp1, Mp2 : LongInt) : LongInt; External 'PMWIN';
Function WinCreateMenu(HPar, P : LongInt) : LongInt; External 'PMWIN';
Function WinQuerySysValue(HD, Ix : LongInt) : LongInt; External 'PMWIN';
Function WinSetFocus(HD, H : LongInt) : LongInt; External 'PMWIN';
Function WinSetCapture(HD, H : LongInt) : LongInt; External 'PMWIN';
Function WinQueryCapture(HD : LongInt) : LongInt; External 'PMWIN';
Function WinQueryActiveWindow(HD : LongInt) : LongInt; External 'PMWIN';
Function WinGetPS(H : LongInt) : LongInt; External 'PMWIN';
Function WinReleasePS(Hps : LongInt) : LongInt; External 'PMWIN';
Function WinCalcFrameRect(H, P, FClient : LongInt) : LongInt; External 'PMWIN';
Function GpiDrawBits(Hps, PBits, Pbmi, N, P, Rop, Fl : LongInt) : LongInt; External 'PMGPI';
Function DosSleep(Ms : LongInt) : LongInt; External 'DOSCALLS';

{ police 8 x 8 (256 caracteres, page de codes 437) : police du BGI }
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
    $36,$36,$36,$36,$F6,$36,$36,$36,$60,$30,$78,$CC,$FC,$CC,$CC,$00,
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
    $00,$00,$3C,$3C,$3C,$3C,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00
  );

Var
 OsHab, OsHmq, OsFrame, OsClient, Dummy, OsMenu : LongInt;
 Fb : Array[0..FbW * FbH - 1] Of Byte;     { image, lignes de bas en haut }
 Bmi : Array[0..16 + 256 * 4 - 1] Of Byte;   { BITMAPINFO2 et palette }
 DirtyX1, DirtyY1, DirtyX2, DirtyY2 : LongInt;
 GColor, GBk, GFillStyle, GFillColor, GLineStyle, GThick, GWrite : LongInt;
 GLinePat, GTextSz, GJustH, GJustV : LongInt;
 EvMX, EvMY, EvMB : LongInt;
 EvKind, EvKey, EvX, EvY : Array[0..EvQMax - 1] Of LongInt;
 EvHead, EvTail : LongInt;
 NameZ, NameZ2 : Array[0..1023] Of Byte;
 TxtBuf : Array[0..4095] Of Byte;
 MenuT : Array[0..16383] Of Byte;
 MenuLen : LongInt;
 Qmsg : Array[0..7] Of LongInt;
 OsTitle : String;
 MnemoKeys : String;                         { lettres des titres de menus }
 PaperMode : Boolean;                        { page sur fond blanc }
 { fenetre de Graph (SetViewPort) : origine et rectangle de decoupe }
 GVOX, GVOY, ClipX1, ClipY1, ClipX2, ClipY2 : LongInt;
 GFillPat : Array[1..8] Of Byte;
 { Crt emule : touches (codes du BIOS), commandes des menus, souris }
 KeyQ : Array[0..127] Of LongInt;
 KeyH, KeyT, PendScan : LongInt;
 CmdQ : Array[0..31] Of LongInt;
 CmdH, CmdT : LongInt;
 MBtn, MLatch : LongInt;
 MenuUp, MenuStale, WasActive : LongInt;

{ --- utilitaires --- }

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

Function S16(V : LongInt) : LongInt;
Begin
 V := V And $FFFF;
 If V >= $8000 Then V := V - $10000;
 S16 := V;
End;

Function GMin2(A, B : LongInt) : LongInt;
Begin
 If A < B Then GMin2 := A Else GMin2 := B;
End;

Function GMax2(A, B : LongInt) : LongInt;
Begin
 If A > B Then GMax2 := A Else GMax2 := B;
End;

{ --- image et zones modifiees --- }

Procedure GTouch(X1, Y1, X2, Y2 : LongInt);
Begin
 If X1 < 0 Then X1 := 0;
 If Y1 < 0 Then Y1 := 0;
 If X2 > FbW - 1 Then X2 := FbW - 1;
 If Y2 > FbH - 1 Then Y2 := FbH - 1;
 If (X2 < X1) Or (Y2 < Y1) Then Exit;
 If DirtyX1 < 0 Then
 Begin
  DirtyX1 := X1; DirtyY1 := Y1; DirtyX2 := X2; DirtyY2 := Y2;
 End
 Else
 Begin
  If X1 < DirtyX1 Then DirtyX1 := X1;
  If Y1 < DirtyY1 Then DirtyY1 := Y1;
  If X2 > DirtyX2 Then DirtyX2 := X2;
  If Y2 > DirtyY2 Then DirtyY2 := Y2;
 End;
End;

Procedure Plot(X, Y, C : LongInt);
Var A : LongInt;
Begin
 If (X < ClipX1) Or (Y < ClipY1) Or (X > ClipX2) Or (Y > ClipY2) Then Exit;
 A := (FbH - 1 - Y) * FbW + X;
 If GWrite = XORPut Then Fb[A] := (Fb[A] Xor C) And 255 Else Fb[A] := C And 255;
End;

Procedure HSpan(X1, X2, Y, C : LongInt);
Var A, X : LongInt;
Begin
 If (Y < ClipY1) Or (Y > ClipY2) Then Exit;
 If X1 < ClipX1 Then X1 := ClipX1;
 If X2 > ClipX2 Then X2 := ClipX2;
 If X2 < X1 Then Exit;
 A := (FbH - 1 - Y) * FbW;
 If GWrite = XORPut Then
  For X := X1 To X2 Do Fb[A + X] := (Fb[A + X] Xor C) And 255
 Else
  For X := X1 To X2 Do Fb[A + X] := C And 255;
End;

{ motif de remplissage : bit du point (X, Y) }
Function FillBit(X, Y : LongInt) : Boolean;
Var B : LongInt;
Begin
 Case GFillStyle Of
  EmptyFill : B := 0;
  SolidFill : B := $FF;
  LineFill : If (Y And 7) < 2 Then B := $FF Else B := 0;
  LtSlashFill, SlashFill : B := $80 Shr ((X + Y) And 7);
  BkSlashFill, LtBkSlashFill : B := $01 Shl ((X + Y) And 7);
  HatchFill : If (Y And 7) = 0 Then B := $FF Else B := $80;
  XHatchFill : B := ($80 Shr ((X + Y) And 7)) Or ($01 Shl ((X + Y) And 7));
  InterleaveFill : If (Y And 1) = 0 Then B := $CC Else B := $33;
  WideDotFill : If (Y And 7) = 0 Then B := $80 Else B := 0;
  CloseDotFill : If (Y And 1) = 0 Then B := $88 Else B := 0;
  UserFill : B := GFillPat[(Y And 7) + 1];
 Else
  B := $FF;
 End;
 FillBit := (B And ($80 Shr (X And 7))) <> 0;
End;

{ ligne horizontale remplie selon le motif (bits a 0 : couleur de fond) }
Procedure FillSpan(X1, X2, Y : LongInt);
Var X : LongInt;
Begin
 If GFillStyle = SolidFill Then
 Begin
  HSpan(X1, X2, Y, GFillColor);
  Exit;
 End;
 For X := X1 To X2 Do
  If FillBit(X, Y) Then Plot(X, Y, GFillColor) Else Plot(X, Y, GBk);
End;

{ --- Graph : etat --- }

{ sur une page a fond blanc (PaperMode), les traits et le texte prennent
  la version foncee de leur couleur (blanc -> noir) ; les remplissages
  gardent leurs couleurs }
Procedure SetColor(C : Integer);
Begin
 C := C And 255;
 If PaperMode And (C > 0) And (C < 16) Then C := 16 + C;
 GColor := C;
End;

Function GetColor : Integer;
Begin
 GetColor := GColor;
End;

Procedure SetLineStyle(Style : Integer; Pattern : Word; Thick : Integer);
Begin
 GLineStyle := Style;
 Case Style Of
  DottedLn : GLinePat := $CCCC;
  CenterLn : GLinePat := $FC78;
  DashedLn : GLinePat := $F8F8;
  UserBitLn : GLinePat := Pattern;
 Else
  GLinePat := $FFFF;
 End;
 If Thick >= 3 Then GThick := 3 Else GThick := 1;
End;

Procedure SetFillStyle(Pattern : Integer; Color : Integer);
Begin
 GFillStyle := Pattern;
 GFillColor := Color And 255;
End;

Procedure SetTextStyle(Font, Dir, Size : Integer);
Begin
 If Size < 1 Then Size := 1;
 If Size > 10 Then Size := 10;
 GTextSz := Size;
End;

Procedure SetTextJustify(H, V : Integer);
Begin
 GJustH := H;
 GJustV := V;
End;

{ --- Graph : traits --- }

Procedure LineThin(X1, Y1, X2, Y2 : LongInt);
Var Dx, Dy, Sx, Sy, E, E2, N : LongInt;
Begin
 Dx := Abs(X2 - X1); Dy := -Abs(Y2 - Y1);
 If X1 < X2 Then Sx := 1 Else Sx := -1;
 If Y1 < Y2 Then Sy := 1 Else Sy := -1;
 E := Dx + Dy; N := 0;
 While True Do
 Begin
  If (GLinePat And ($8000 Shr (N And 15))) <> 0 Then Plot(X1, Y1, GColor);
  Inc(N);
  If (X1 = X2) And (Y1 = Y2) Then Exit;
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

Procedure LineA(X1, Y1, X2, Y2 : Integer);
Begin
 GTouch(GMin2(X1, X2) - 1, GMin2(Y1, Y2) - 1, GMax2(X1, X2) + 1, GMax2(Y1, Y2) + 1);
 If GThick = 3 Then
 Begin
  If Abs(X2 - X1) >= Abs(Y2 - Y1) Then
  Begin
   LineThin(X1, Y1 - 1, X2, Y2 - 1); LineThin(X1, Y1, X2, Y2); LineThin(X1, Y1 + 1, X2, Y2 + 1);
  End
  Else
  Begin
   LineThin(X1 - 1, Y1, X2 - 1, Y2); LineThin(X1, Y1, X2, Y2); LineThin(X1 + 1, Y1, X2 + 1, Y2);
  End;
 End
 Else LineThin(X1, Y1, X2, Y2);
End;

Procedure RectangleA(X1, Y1, X2, Y2 : Integer);
Begin
 LineA(X1, Y1, X2, Y1); LineA(X2, Y1, X2, Y2);
 LineA(X2, Y2, X1, Y2); LineA(X1, Y2, X1, Y1);
End;

Procedure BarA(X1, Y1, X2, Y2 : Integer);
Var Y, T : LongInt;
Begin
 If X1 > X2 Then
 Begin
  T := X1; X1 := X2; X2 := T;
 End;
 If Y1 > Y2 Then
 Begin
  T := Y1; Y1 := Y2; Y2 := T;
 End;
 GTouch(X1, Y1, X2, Y2);
 For Y := Y1 To Y2 Do FillSpan(X1, X2, Y);
End;

Procedure PutPixelA(X, Y : Integer; C : Word);
Begin
 GTouch(X, Y, X, Y);
 Plot(X, Y, C);
End;

Function GetPixelA(X, Y : Integer) : Word;
Begin
 If (X < 0) Or (Y < 0) Or (X >= FbW) Or (Y >= FbH) Then GetPixelA := 0
 Else GetPixelA := Fb[(FbH - 1 - Y) * FbW + X];
End;

{ --- Graph : remplissage d'une region bornee par la couleur Border
  (FloodFill du BGI : lignes de balayage, pile de germes) --- }
Type TFloodMap = Array[0..FbW * FbH - 1] Of Byte;
Var FloodMap : ^TFloodMap;

Procedure FloodFill(X, Y : Integer; Border : Word);
Var Sx, Sy : Array[0..4095] Of Integer; N, L, R, I, Cx, Cy, Dy, Ny : LongInt; Run : Boolean;

 Function Inside(A, B : LongInt) : Boolean;
 Begin
  Inside := (A >= ClipX1) And (A <= ClipX2) And (B >= ClipY1) And (B <= ClipY2) And
   (FloodMap^[B * FbW + A] = 0) And (GetPixelA(A, B) <> (Border And 255));
 End;

Begin
 If FloodMap = Nil Then GetMem(FloodMap, FbW * FbH);
 FillChar(FloodMap^, FbW * FbH, 0);
 N := 0;
 Sx[0] := X + GVOX; Sy[0] := Y + GVOY; N := 1;
 While N > 0 Do
 Begin
  Dec(N); Cx := Sx[N]; Cy := Sy[N];
  If Inside(Cx, Cy) Then
  Begin
   L := Cx; R := Cx;
   While Inside(L - 1, Cy) Do Dec(L);
   While Inside(R + 1, Cy) Do Inc(R);
   For I := L To R Do FloodMap^[Cy * FbW + I] := 1;
   FillSpan(L, R, Cy);
   For Dy := -1 To 1 Do
    If Dy <> 0 Then
    Begin
     Ny := Cy + Dy; Run := False;
     For I := L To R Do
      If Inside(I, Ny) Then
      Begin
       If (Not Run) And (N <= 4095) Then
       Begin
        Sx[N] := I; Sy[N] := Ny; Inc(N);
       End;
       Run := True;
      End
      Else Run := False;
    End;
  End;
 End;
End;

Procedure CloseGraph;
Begin
End;

{ --- Graph : ellipses (angles en degres, sens trigonometrique) --- }

Procedure EllipseA(X, Y : Integer; StAngle, EndAngle : Word; XR, YR : Word);
Var A, A2, Steps, K, Px, Py, Qx, Qy : LongInt; T : Double;
Begin
 If (XR = 0) And (YR = 0) Then
 Begin
  PutPixelA(X, Y, GColor);
  Exit;
 End;
 A := StAngle; A2 := EndAngle;
 If A2 <= A Then A2 := A2 + 360;
 If (StAngle = 0) And (EndAngle = 360) Then A2 := 360;
 Steps := ((A2 - A) * (XR + YR)) Div 60 + 8;
 If Steps > 720 Then Steps := 720;
 GTouch(X - XR - 2, Y - YR - 2, X + XR + 2, Y + YR + 2);
 T := A * Pi / 180;
 Px := X + Round(XR * Cos(T)); Py := Y - Round(YR * Sin(T));
 For K := 1 To Steps Do
 Begin
  T := (A + (A2 - A) * K / Steps) * Pi / 180;
  Qx := X + Round(XR * Cos(T)); Qy := Y - Round(YR * Sin(T));
  If (Qx <> Px) Or (Qy <> Py) Then
  Begin
   If GThick = 3 Then LineA(Px, Py, Qx, Qy) Else LineThin(Px, Py, Qx, Qy);
   Px := Qx; Py := Qy;
  End;
 End;
End;

Procedure FillEllipseA(X, Y : Integer; XR, YR : Word);
Var Dy, W : LongInt; T : Double;
Begin
 GTouch(X - XR - 1, Y - YR - 1, X + XR + 1, Y + YR + 1);
 For Dy := -YR To YR Do
 Begin
  If YR = 0 Then W := XR
  Else
  Begin
   T := 1 - (Dy * Dy) / (YR * 1.0 * YR);
   If T < 0 Then T := 0;
   W := Round(XR * Sqrt(T));
  End;
  FillSpan(X - W, X + W, Y + Dy);
 End;
 EllipseA(X, Y, 0, 360, XR, YR);
End;

Procedure ArcA(X, Y : Integer; StAngle, EndAngle, Radius : Word);
Begin
 EllipseA(X, Y, StAngle, EndAngle, Radius, Radius);
End;

Procedure CircleA(X, Y : Integer; Radius : Word);
Begin
 EllipseA(X, Y, 0, 360, Radius, Radius);
End;

{ secteur plein de StAngle a EndAngle (degres), puis son contour }
Procedure PieSliceA(X, Y : Integer; StAngle, EndAngle, Radius : Word);
Var Dx, Dy, R2, A0, A1 : LongInt; Ang : Double; Inside : Boolean;
Begin
 A0 := StAngle; A1 := EndAngle;
 If A1 < A0 Then A1 := A1 + 360;
 R2 := LongInt(Radius) * Radius;
 GTouch(X - Radius - 1, Y - Radius - 1, X + Radius + 1, Y + Radius + 1);
 For Dy := -Radius To Radius Do
  For Dx := -Radius To Radius Do
   If Dx * Dx + Dy * Dy <= R2 Then
   Begin
    If (Dx = 0) And (Dy = 0) Then Ang := 0
    Else
    Begin
     If Dx = 0 Then
     Begin
      If Dy < 0 Then Ang := 90 Else Ang := 270;
     End
     Else
     Begin
      Ang := ArcTan(-Dy / Dx) * 180 / Pi;
      If Dx < 0 Then Ang := Ang + 180
      Else If -Dy < 0 Then Ang := Ang + 360;
     End;
    End;
    Inside := (Ang >= A0) And (Ang <= A1);
    If (Not Inside) And (A1 > 360) Then Inside := Ang + 360 <= A1;
    If Inside Then
    Begin
     If FillBit(X + Dx, Y + Dy) Then Plot(X + Dx, Y + Dy, GFillColor)
     Else Plot(X + Dx, Y + Dy, GBk);
    End;
   End;
 { contour : couleur du trait ; si c'est la version foncee (page blanche)
   de la couleur de remplissage, la couleur de remplissage (comme le BGI,
   ou le secteur et son contour sont de la meme couleur) }
 If GColor = 16 + GFillColor Then GColor := GFillColor;
 EllipseA(X, Y, StAngle, EndAngle, Radius, Radius);
 LineA(X, Y, X + Round(Radius * Cos(A0 * Pi / 180)), Y - Round(Radius * Sin(A0 * Pi / 180)));
 LineA(X, Y, X + Round(Radius * Cos(A1 * Pi / 180)), Y - Round(Radius * Sin(A1 * Pi / 180)));
End;

{ --- Graph : texte (police 8 x 8 agrandie GTextSz fois, fond transparent) --- }

Procedure OutTextXYA(X, Y : Integer; S : String);
Var I, R, K, B, C, Sz, W, Cx, R0 : LongInt; Hat : Boolean;
Begin
 If S = '' Then Exit;
 Sz := GTextSz;
 W := Length(S) * 8 * Sz;
 If GJustH = CenterText Then X := X - W Div 2
 Else If GJustH = RightText Then X := X - W;
 If GJustV = CenterText Then Y := Y - 4 * Sz
 Else If GJustV = BottomText Then Y := Y - 8 * Sz;
 GTouch(X, Y - Sz, X + W - 1, Y + 8 * Sz - 1);
 For I := 1 To Length(S) Do
 Begin
  C := Ord(S[I]);
  { a, e, i, o, u circonflexes : dans la police 8 x 8, l'accent colle a
    la lettre ; on dessine la lettre de base puis l'accent au-dessus }
  Hat := True;
  Case C Of
   131 : C := Ord('a');
   136 : C := Ord('e');
   140 : C := Ord('i');
   147 : C := Ord('o');
   150 : C := Ord('u');
  Else Hat := False;
  End;
  If Hat Then R0 := 2 Else R0 := 0;
  Cx := X + (I - 1) * 8 * Sz;
  For R := R0 To 7 Do
  Begin
   B := Font8[C * 8 + R];
   If B <> 0 Then
    For K := 0 To 7 Do
     If (B And ($80 Shr K)) <> 0 Then
     Begin
      If Sz = 1 Then Plot(Cx + K, Y + R, GColor)
      Else For W := 0 To Sz - 1 Do
       HSpan(Cx + K * Sz, Cx + (K + 1) * Sz - 1, Y + R * Sz + W, GColor);
     End;
  End;
  If Hat Then
   For W := 0 To Sz - 1 Do
   Begin
    HSpan(Cx + 3 * Sz, Cx + 5 * Sz - 1, Y - Sz + W, GColor);
    HSpan(Cx + 2 * Sz, Cx + 3 * Sz - 1, Y + W, GColor);
    HSpan(Cx + 5 * Sz, Cx + 6 * Sz - 1, Y + W, GColor);
   End;
 End;
End;

Procedure ClearDevice;
Var K : LongInt;
Begin
 For K := 0 To FbW * FbH - 1 Do Fb[K] := GBk;
 GTouch(0, 0, FbW - 1, FbH - 1);
End;

{ --- Graph : fenetre (SetViewPort), fonctions publiques (coordonnees
  relatives a la fenetre courante) --- }

Procedure SetViewPort(X1, Y1, X2, Y2 : Integer; Clip : Boolean);
Begin
 GVOX := X1; GVOY := Y1;
 If Clip Then
 Begin
  ClipX1 := GMax2(X1, 0); ClipY1 := GMax2(Y1, 0);
  ClipX2 := GMin2(X2, FbW - 1); ClipY2 := GMin2(Y2, FbH - 1);
 End
 Else
 Begin
  ClipX1 := 0; ClipY1 := 0; ClipX2 := FbW - 1; ClipY2 := FbH - 1;
 End;
End;

Procedure ClearViewPort;
Var Y : LongInt;
Begin
 GTouch(ClipX1, ClipY1, ClipX2, ClipY2);
 For Y := ClipY1 To ClipY2 Do HSpan(ClipX1, ClipX2, Y, GBk);
End;

Function GetMaxX : Integer;
Begin
 GetMaxX := FbW - 1;
End;

Function GetMaxY : Integer;
Begin
 GetMaxY := CanvasBot;
End;

Function GraphResult : Integer;
Begin
 GraphResult := 0;
End;

Procedure SetBkColor(C : Integer);
Begin
 GBk := C And 255;
End;

Procedure SetWriteMode(M : Integer);
Begin
 If M = XORPut Then GWrite := XORPut Else GWrite := NormalPut;
End;

Procedure SetFillPattern(Pat : FillPatternType; Color : Integer);
Var I : Integer;
Begin
 For I := 1 To 8 Do GFillPat[I] := Pat[I];
 GFillStyle := UserFill;
 GFillColor := Color And 255;
End;

Function TextWidth(S : String) : Integer;
Begin
 TextWidth := Length(S) * 8 * GTextSz;
End;

Function TextHeight(S : String) : Integer;
Begin
 TextHeight := 8 * GTextSz;
End;

Procedure Line(X1, Y1, X2, Y2 : Integer);
Begin
 LineA(X1 + GVOX, Y1 + GVOY, X2 + GVOX, Y2 + GVOY);
End;

Procedure Rectangle(X1, Y1, X2, Y2 : Integer);
Begin
 RectangleA(X1 + GVOX, Y1 + GVOY, X2 + GVOX, Y2 + GVOY);
End;

Procedure Bar(X1, Y1, X2, Y2 : Integer);
Begin
 BarA(X1 + GVOX, Y1 + GVOY, X2 + GVOX, Y2 + GVOY);
End;

Procedure PutPixel(X, Y : Integer; C : Word);
Begin
 PutPixelA(X + GVOX, Y + GVOY, C);
End;

Function GetPixel(X, Y : Integer) : Word;
Begin
 GetPixel := GetPixelA(X + GVOX, Y + GVOY);
End;

Procedure Ellipse(X, Y : Integer; StAngle, EndAngle : Word; XR, YR : Word);
Begin
 EllipseA(X + GVOX, Y + GVOY, StAngle, EndAngle, XR, YR);
End;

Procedure FillEllipse(X, Y : Integer; XR, YR : Word);
Begin
 FillEllipseA(X + GVOX, Y + GVOY, XR, YR);
End;

Procedure Arc(X, Y : Integer; StAngle, EndAngle, Radius : Word);
Begin
 ArcA(X + GVOX, Y + GVOY, StAngle, EndAngle, Radius);
End;

Procedure Circle(X, Y : Integer; Radius : Word);
Begin
 CircleA(X + GVOX, Y + GVOY, Radius);
End;

Procedure PieSlice(X, Y : Integer; StAngle, EndAngle, Radius : Word);
Begin
 PieSliceA(X + GVOX, Y + GVOY, StAngle, EndAngle, Radius);
End;

Procedure OutTextXY(X, Y : Integer; S : String);
Begin
 OutTextXYA(X + GVOX, Y + GVOY, S);
End;

{ polygone plein (regle pair-impair), puis son contour }
Procedure FillPoly(N : Integer; Var Pts);
Type TPts = Array[1..512] Of PointType;
Var P : ^TPts; I, J, Y, Y1, Y2, K, Cnt, T, Xa, Ya, Xb, Yb : LongInt; Xs : Array[0..127] Of LongInt;
Begin
 P := @Pts;
 If (N < 2) Or (N > 512) Then Exit;
 Y1 := P^[1].Y; Y2 := P^[1].Y;
 For I := 2 To N Do
 Begin
  If P^[I].Y < Y1 Then Y1 := P^[I].Y;
  If P^[I].Y > Y2 Then Y2 := P^[I].Y;
 End;
 For Y := Y1 To Y2 Do
 Begin
  Cnt := 0;
  For I := 1 To N Do
  Begin
   J := I + 1;
   If J > N Then J := 1;
   Xa := P^[I].X; Ya := P^[I].Y; Xb := P^[J].X; Yb := P^[J].Y;
   If ((Ya <= Y) And (Yb > Y)) Or ((Yb <= Y) And (Ya > Y)) Then
    If Cnt < 128 Then
    Begin
     Xs[Cnt] := Xa + ((Y - Ya) * (Xb - Xa)) Div (Yb - Ya);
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
   GTouch(Xs[I] + GVOX, Y + GVOY, Xs[I + 1] + GVOX, Y + GVOY);
   FillSpan(Xs[I] + GVOX, Xs[I + 1] + GVOX, Y + GVOY);
   I := I + 2;
  End;
 End;
 For I := 1 To N Do
 Begin
  J := I + 1;
  If J > N Then J := 1;
  Line(P^[I].X, P^[I].Y, P^[J].X, P^[J].Y);
 End;
End;

Procedure DrawPoly(N : Integer; Var Pts);
Type TPtsD = Array[1..512] Of PointType;
Var P : ^TPtsD; I : LongInt;
Begin
 P := @Pts;
 For I := 1 To N - 1 Do Line(P^[I].X, P^[I].Y, P^[I + 1].X, P^[I + 1].Y);
End;

{ images : largeur, hauteur (2 mots) puis un octet par point }
Function ImageSize(X1, Y1, X2, Y2 : Integer) : Word;
Begin
 ImageSize := (Abs(X2 - X1) + 1) * (Abs(Y2 - Y1) + 1) + 4;
End;

Procedure GetImage(X1, Y1, X2, Y2 : Integer; Var BitMap);
Type TBy64K = Array[0..65535] Of Byte;
Var P : ^TBy64K; X, Y, W, H, K : LongInt;
Begin
 P := @BitMap;
 W := X2 - X1 + 1; H := Y2 - Y1 + 1;
 P^[0] := W And 255; P^[1] := W Shr 8; P^[2] := H And 255; P^[3] := H Shr 8;
 K := 4;
 For Y := Y1 To Y2 Do
  For X := X1 To X2 Do
  Begin
   P^[K] := GetPixel(X, Y);
   Inc(K);
  End;
End;

Procedure PutImage(X1, Y1 : Integer; Var BitMap; Op : Word);
Type TBP = Array[0..65535] Of Byte;
Var P : ^TBP; X, Y, W, H, K, Old : LongInt;
Begin
 P := @BitMap;
 W := P^[0] + P^[1] * 256; H := P^[2] + P^[3] * 256;
 Old := GWrite;
 If Op = XORPut Then GWrite := XORPut Else GWrite := NormalPut;
 GTouch(X1 + GVOX, Y1 + GVOY, X1 + GVOX + W - 1, Y1 + GVOY + H - 1);
 K := 4;
 For Y := 0 To H - 1 Do
  For X := 0 To W - 1 Do
  Begin
   Plot(X1 + GVOX + X, Y1 + GVOY + Y, P^[K]);
   Inc(K);
  End;
 GWrite := Old;
End;

{ --- palette de l'image (BITMAPINFO2 de 8 bits) --- }

Procedure InitBmi;
Const
 Pal : Array[0..31] Of LongInt = (
  $000000, $0000AA, $00AA00, $00AAAA, $AA0000, $AA00AA, $AA5500, $AAAAAA,
  $555555, $5555FF, $55FF55, $55FFFF, $FF5555, $FF55FF, $FFFF55, $FFFFFF,
  { couleurs foncees pour le fond blanc (16 + couleur du BGI) }
  $000000, $00008C, $00782A, $006E78, $A00000, $820082, $8C4600, $505050,
  $969696, $1E46C8, $00963C, $0082A0, $D21E1E, $B400B4, $A07800, $000000);
Var I, A : LongInt;
Begin
 FillChar(Bmi, SizeOf(Bmi), 0);
 WrL(LongInt(@Bmi), 16);
 WrL(LongInt(@Bmi) + 4, FbW);
 WrL(LongInt(@Bmi) + 8, FbH);
 WrW(LongInt(@Bmi) + 12, 1);
 WrW(LongInt(@Bmi) + 14, 8);
 For I := 0 To 31 Do
 Begin
  A := LongInt(@Bmi) + 16 + I * 4;
  WrB(A, Pal[I] And 255);
  WrB(A + 1, (Pal[I] Shr 8) And 255);
  WrB(A + 2, (Pal[I] Shr 16) And 255);
 End;
 GColor := White; GBk := Black; GFillStyle := SolidFill; GFillColor := White;
 GLineStyle := SolidLn; GLinePat := $FFFF; GThick := 1; GWrite := NormalPut;
 GTextSz := 1; GJustH := LeftText; GJustV := TopText; PaperMode := False;
 GVOX := 0; GVOY := 0; ClipX1 := 0; ClipY1 := 0; ClipX2 := FbW - 1; ClipY2 := FbH - 1;
 KeyH := 0; KeyT := 0; PendScan := -1; MenuUp := 0; MenuStale := 0; WasActive := 1; CmdH := 0; CmdT := 0; MBtn := 0; MLatch := 0;
 DirtyX1 := -1;
End;

{ couleur I de la palette de l'image (32 a 255 : couleurs du programme),
  RGB = $RRGGBB }
Procedure SetPalEntry(I, RGB : LongInt);
Var A : LongInt;
Begin
 A := LongInt(@Bmi) + 16 + I * 4;
 WrB(A, RGB And 255);
 WrB(A + 1, (RGB Shr 8) And 255);
 WrB(A + 2, (RGB Shr 16) And 255);
End;

{ couleur foncee (lisible sur fond blanc) d'une couleur du BGI }
Function DocCol(C : Integer) : Integer;
Begin
 DocCol := 16 + (C And 15);
End;

{ --- affichage dans la zone client --- }

{ montrer la zone X1..X2, Y1..Y2 de l'image (Y vers le bas) dans la zone
  client : seules les lignes CanvasTop a CanvasBot de l'image sont
  montrees ; la ligne Y de l'image est la ligne CanvasBot - Y du client }
{ fenetre secondaire de PM (vue graphique dans sa propre fenetre) : elle
  montre le rectangle CatX0, CatY0, CatW x CatH de l'image, sauf les
  rectangles de ses controles (PMWIN ne decoupe pas le dessin du parent
  autour de ses fenetres filles) }
Var
 CatFr, CatCl, CatX0, CatY0, CatW, CatH, CatNEx : LongInt;
 CatMode : LongInt;                  { 0 : rectangles exclus ; 1 : seuls ceux-ci sont montres }
 CatSrc : Pointer;                   { image montree (Nil : Fb) }
 CatSave : Pointer;                  { image de la fenetre principale figee }
 CatEx : Array[0..63, 0..3] Of LongInt;

Procedure CatBlitK(Hps, X1, Y1, X2, Y2, K : LongInt);
Var P : Array[0..7] Of LongInt; A1, B1, A2, B2 : LongInt;
Begin
 If (X2 < X1) Or (Y2 < Y1) Then Exit;
 If K < CatNEx Then
 Begin
  A1 := CatEx[K, 0]; B1 := CatEx[K, 1]; A2 := CatEx[K, 2]; B2 := CatEx[K, 3];
  If (A1 > X2) Or (A2 < X1) Or (B1 > Y2) Or (B2 < Y1) Then
   CatBlitK(Hps, X1, Y1, X2, Y2, K + 1)
  Else
  Begin
   If B1 > Y1 Then CatBlitK(Hps, X1, Y1, X2, B1 - 1, K + 1);
   If B2 < Y2 Then CatBlitK(Hps, X1, B2 + 1, X2, Y2, K + 1);
   If B1 > Y1 Then Y1 := B1;
   If B2 < Y2 Then Y2 := B2;
   If A1 > X1 Then CatBlitK(Hps, X1, Y1, A1 - 1, Y2, K + 1);
   If A2 < X2 Then CatBlitK(Hps, A2 + 1, Y1, X2, Y2, K + 1);
  End;
  Exit;
 End;
 P[0] := X1 - CatX0; P[1] := CatY0 + CatH - 1 - Y2;
 P[2] := X2 + 1 - CatX0; P[3] := CatY0 + CatH - Y1;
 P[4] := X1; P[5] := FbH - 1 - Y2; P[6] := X2 + 1; P[7] := FbH - Y1;
 If CatSrc <> Nil Then Dummy := GpiDrawBits(Hps, LongInt(CatSrc), LongInt(@Bmi), 4, LongInt(@P), $CC, 0)
 Else Dummy := GpiDrawBits(Hps, LongInt(@Fb), LongInt(@Bmi), 4, LongInt(@P), $CC, 0);
End;

Procedure CatBlit(Hps, X1, Y1, X2, Y2 : LongInt);
Var K, N, A1, B1, A2, B2 : LongInt;
Begin
 If X1 < CatX0 Then X1 := CatX0;
 If Y1 < CatY0 Then Y1 := CatY0;
 If X2 > CatX0 + CatW - 1 Then X2 := CatX0 + CatW - 1;
 If Y2 > CatY0 + CatH - 1 Then Y2 := CatY0 + CatH - 1;
 If CatMode = 0 Then
 Begin
  CatBlitK(Hps, X1, Y1, X2, Y2, 0);
  Exit;
 End;
 { seuls les rectangles de la liste (parties dessinees) sont montres }
 N := CatNEx; CatNEx := 0;
 For K := 0 To N - 1 Do
 Begin
  A1 := CatEx[K, 0]; B1 := CatEx[K, 1]; A2 := CatEx[K, 2]; B2 := CatEx[K, 3];
  If A1 < X1 Then A1 := X1;
  If B1 < Y1 Then B1 := Y1;
  If A2 > X2 Then A2 := X2;
  If B2 > Y2 Then B2 := Y2;
  If (A1 <= A2) And (B1 <= B2) Then CatBlitK(Hps, A1, B1, A2, B2, 0);
 End;
 CatNEx := N;
End;

Procedure Blit(Hps, X1, Y1, X2, Y2 : LongInt);
Var P : Array[0..7] Of LongInt; Src : LongInt;
Begin
 Src := LongInt(@Fb);
 If (CatCl <> 0) And (CatSave <> Nil) Then Src := LongInt(CatSave);
 If Y1 < CanvasTop Then Y1 := CanvasTop;
 If Y2 > CanvasBot Then Y2 := CanvasBot;
 If (X2 < X1) Or (Y2 < Y1) Then Exit;
 P[0] := X1; P[1] := CanvasBot - Y2; P[2] := X2 + 1; P[3] := CanvasBot - Y1 + 1;
 P[4] := X1; P[5] := FbH - 1 - Y2; P[6] := X2 + 1; P[7] := FbH - Y1;
 Dummy := GpiDrawBits(Hps, Src, LongInt(@Bmi), 4, LongInt(@P), $CC, 0);
End;

{ envoyer a l'ecran ce qui a change depuis le dernier appel }
Procedure FlushScreen;
Var Hps, Cap : LongInt;
Begin
 If OsClient = 0 Then Exit;
 { PM ne decoupe pas le dessin par les fenetres qui recouvrent celle-ci :
   rien n'est montre hors de WM_PAINT quand un menu est ouvert ou que la
   fenetre n'est pas active ; tout est remontre au retour }
 Cap := WinQueryCapture(HWND_DESKTOP);
 If (MenuUp <> 0) And (Cap = 0) Then
 Begin
  Inc(MenuStale);
  If MenuStale > 5 Then MenuUp := 0;
 End
 Else MenuStale := 0;
 { vue graphique dans une fenetre a part : seule celle-ci est mise a jour }
 If CatCl <> 0 Then
 Begin
  WasActive := 0;
  If (MenuUp = 0) And (DirtyX1 >= 0) And (WinQueryActiveWindow(HWND_DESKTOP) = CatFr) Then
  Begin
   Hps := WinGetPS(CatCl);
   If Hps <> 0 Then
   Begin
    CatBlit(Hps, DirtyX1, DirtyY1, DirtyX2, DirtyY2);
    Dummy := WinReleasePS(Hps);
   End;
   DirtyX1 := -1;
  End;
  Exit;
 End;
 If (MenuUp <> 0) Or ((Cap <> 0) And (Cap <> OsClient)) Or
    (WinQueryActiveWindow(HWND_DESKTOP) <> OsFrame) Then
 Begin
  WasActive := 0;
  Exit;
 End;
 If WasActive = 0 Then
 Begin
  GTouch(0, 0, FbW - 1, FbH - 1);
  WasActive := 1;
 End;
 If DirtyX1 < 0 Then Exit;
 Hps := WinGetPS(OsClient);
 If Hps <> 0 Then
 Begin
  Blit(Hps, DirtyX1, DirtyY1, DirtyX2, DirtyY2);
  Dummy := WinReleasePS(Hps);
 End;
 DirtyX1 := -1;
End;

{ --- file d'evenements (remplie par la procedure de fenetre) --- }

Procedure EvPush(K, Key, X, Y : LongInt);
Var N : LongInt;
Begin
 N := (EvTail + 1) Mod EvQMax;
 If N = EvHead Then Exit;
 EvKind[EvTail] := K; EvKey[EvTail] := Key; EvX[EvTail] := X; EvY[EvTail] := Y;
 EvTail := N;
End;

{ Alt + lettre -> code de balayage du clavier du PC }
Function AltScan(C : Char) : LongInt;
Const
 R1 : String[10] = 'QWERTYUIOP';
 R2 : String[9] = 'ASDFGHJKL';
 R3 : String[7] = 'ZXCVBNM';
Begin
 AltScan := 0;
 C := UpCase(C);
 If Pos(C, R1) > 0 Then AltScan := 15 + Pos(C, R1);
 If Pos(C, R2) > 0 Then AltScan := 29 + Pos(C, R2);
 If Pos(C, R3) > 0 Then AltScan := 43 + Pos(C, R3);
End;

{ touche de PM (WM_CHAR) -> code de la version DOS : caractere = Ord,
  touche etendue = 256 + code de balayage du BIOS }
Function KeyCode(Mp1, Mp2 : LongInt) : LongInt;
Var Fl, Ch, Vk, K : LongInt;
Begin
 KeyCode := -1;
 Fl := Lo16(Mp1); Ch := Lo16(Mp2); Vk := Hi16(Mp2);
 If (Fl And KC_KEYUP) <> 0 Then Exit;
 K := -1;
 If (Fl And KC_VIRTUALKEY) <> 0 Then
 Begin
  Case Vk Of
   VK_ESC : K := 27;
   VK_NEWLINE, VK_ENTER : K := 13;
   VK_BACKSPACE : K := 8;
   VK_TAB : If (Fl And KC_SHIFT) <> 0 Then K := 271 Else K := 9;
   VK_BACKTAB : K := 271;
   VK_UP : K := 328;
   VK_DOWN : K := 336;
   VK_LEFT : If (Fl And KC_CTRL) <> 0 Then K := 371 Else K := 331;
   VK_RIGHT : If (Fl And KC_CTRL) <> 0 Then K := 372 Else K := 333;
   VK_HOME : If (Fl And KC_CTRL) <> 0 Then K := 375 Else K := 327;
   VK_END : If (Fl And KC_CTRL) <> 0 Then K := 373 Else K := 335;
   VK_PAGEUP : If (Fl And KC_CTRL) <> 0 Then K := 388 Else K := 329;
   VK_PAGEDOWN : If (Fl And KC_CTRL) <> 0 Then K := 374 Else K := 337;
   VK_INSERT : K := 338;
   VK_DELETE : K := 339;
  End;
  If (Vk >= VK_F1) And (Vk <= VK_F1 + 9) And ((Fl And (KC_ALT Or KC_CTRL Or KC_SHIFT)) = 0) Then
   K := 315 + Vk - VK_F1;
 End;
 If (K < 0) And ((Fl And KC_ALT) <> 0) And (Ch > 0) And (Ch < 256) Then
 Begin
  { Alt + lettre d'un titre de menu : laissee a la barre de menus de PM }
  If (AltScan(Chr(Ch)) > 0) And (Pos(UpCase(Chr(Ch)), MnemoKeys) = 0) Then
   K := 256 + AltScan(Chr(Ch));
 End
 Else If (K < 0) And ((Fl And KC_CHAR) <> 0) And (Ch > 0) And (Ch < 256) Then
 Begin
  K := Ch;
  If ((Fl And KC_CTRL) <> 0) And (UpCase(Chr(Ch)) >= 'A') And (UpCase(Chr(Ch)) <= 'Z') Then
   K := Ord(UpCase(Chr(Ch))) - 64;
 End;
 { Ctrl + lettre sans KC_CHAR }
 If (K < 0) And ((Fl And KC_CTRL) <> 0) And ((Fl And KC_ALT) = 0) And (Ch > 0) And (Ch < 256) Then
  If (UpCase(Chr(Ch)) >= 'A') And (UpCase(Chr(Ch)) <= 'Z') Then K := Ord(UpCase(Chr(Ch))) - 64;
 KeyCode := K;
End;

Procedure MenuInit(M : LongInt); Forward;
Procedure BuildMenuBar; Forward;

Procedure KeyPush(K : LongInt);
Var N : LongInt;
Begin
 N := (KeyT + 1) And 127;
 If N = KeyH Then Exit;
 KeyQ[KeyT] := K;
 KeyT := N;
End;

Procedure CmdPush(C : LongInt);
Var N : LongInt;
Begin
 N := (CmdT + 1) And 31;
 If N = CmdH Then Exit;
 CmdQ[CmdT] := C;
 CmdT := N;
End;

{ procedure de la zone client : touches (file des touches, codes du BIOS),
  souris (position, boutons ; un clic bref reste vu une fois par
  GetMouseState) et commandes des menus (file des commandes) }
Function ClientProc(H, Msg, Mp1, Mp2 : LongInt) : LongInt;
Var Hps, K, X, Y : LongInt; Rc : Array[0..3] Of LongInt;
Begin
 ClientProc := 0;
 Case Msg Of
  WM_PAINT :
   Begin
    Hps := WinBeginPaint(H, 0, LongInt(@Rc));
    Blit(Hps, 0, CanvasTop, FbW - 1, CanvasBot);
    Dummy := WinEndPaint(Hps);
   End;
  WM_CHAR :
   Begin
    K := KeyCode(Mp1, Mp2);
    If K >= 0 Then
    Begin
     KeyPush(K);
     ClientProc := 1;
    End
    Else ClientProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
   End;
  WM_MOUSEMOVE :
   Begin
    EvMX := S16(Mp1); EvMY := CanvasBot - S16(Mp1 Shr 16);
    ClientProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
   End;
  WM_BUTTON1DOWN, WM_BUTTON1DBLCLK, WM_BUTTON2DOWN, $0076 :
   Begin
    EvMX := S16(Mp1); EvMY := CanvasBot - S16(Mp1 Shr 16);
    Dummy := WinSetFocus(HWND_DESKTOP, H);
    Dummy := WinSetCapture(HWND_DESKTOP, H);
    If (Msg = WM_BUTTON1DOWN) Or (Msg = WM_BUTTON1DBLCLK) Then K := 1 Else K := 2;
    MBtn := MBtn Or K; MLatch := MLatch Or K;
    EvPush(EV_CLICK, K, EvMX, EvMY);
    ClientProc := 1;
   End;
  WM_BUTTON1UP, $0075 :
   Begin
    EvMX := S16(Mp1); EvMY := CanvasBot - S16(Mp1 Shr 16);
    If Msg = WM_BUTTON1UP Then MBtn := MBtn And Not 1 Else MBtn := MBtn And Not 2;
    If MBtn = 0 Then Dummy := WinSetCapture(HWND_DESKTOP, 0);
    ClientProc := 1;
   End;
  WM_COMMAND : CmdPush(Lo16(Mp1));
  WM_INITMENU : Begin MenuUp := 1; MenuInit(Lo16(Mp1)); End;
  WM_MENUEND : MenuUp := 0;
  WM_CLOSE : CmdPush(CMD_CLOSE);
 Else
  ClientProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
 End;
End;

Procedure PumpMessages;
Begin
 While WinPeekMsg(OsHab, LongInt(@Qmsg), 0, 0, 0, PM_REMOVE) <> 0 Do
 Begin
  If Qmsg[1] = WM_QUIT Then CmdPush(CMD_CLOSE)
  Else Dummy := WinDispatchMsg(OsHab, LongInt(@Qmsg));
 End;
End;

{ --- Crt et souris emules --- }

Function KeyPressed : Boolean;
Begin
 FlushScreen;
 PumpMessages;
 If (KeyH = KeyT) And (PendScan < 0) Then Dummy := DosSleep(1);
 KeyPressed := (KeyH <> KeyT) Or (PendScan >= 0);
End;

{ touche etendue (code >= 256) : #0 puis le code de balayage }
Function ReadKey : Char;
Var K : LongInt;
Begin
 If PendScan >= 0 Then
 Begin
  ReadKey := Chr(PendScan);
  PendScan := -1;
  Exit;
 End;
 While KeyH = KeyT Do
 Begin
  FlushScreen;
  PumpMessages;
  If KeyH = KeyT Then Dummy := DosSleep(10);
 End;
 K := KeyQ[KeyH];
 KeyH := (KeyH + 1) And 127;
 If K >= 256 Then
 Begin
  PendScan := K - 256;
  ReadKey := #0;
 End
 Else ReadKey := Chr(K);
End;

Procedure Delay(Ms : Word);
Begin
 FlushScreen;
 PumpMessages;
 Dummy := DosSleep(Ms);
End;

Procedure GetMouseState(Var X, Y, Button : LongInt);
Begin
 FlushScreen;
 PumpMessages;
 X := EvMX; Y := EvMY;
 Button := MBtn Or MLatch;
 MLatch := 0;
End;

{ commande de la barre de menus en attente (CMD_CLOSE : fermeture) }
Function PollCmd(Var C : LongInt) : Boolean;
Begin
 PumpMessages;
 PollCmd := CmdH <> CmdT;
 If CmdH <> CmdT Then
 Begin
  C := CmdQ[CmdH];
  CmdH := (CmdH + 1) And 31;
 End;
End;

{ --- gabarit de la barre de menus (MENUTEMPLATE) --- }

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
Var K : LongInt;
Begin
 MnW(Style); MnW(Attr); MnW(Id);
 If (Style And MIS_SEPARATOR) = 0 Then
 Begin
  For K := 1 To Length(S) Do MnB(Ord(S[K]));
  MnB(0);
 End;
End;

Procedure MnAttr(Id, Attr : LongInt; On : Boolean);
Var V : LongInt;
Begin
 If On Then V := Attr Else V := 0;
 Dummy := WinSendMsg(OsMenu, MM_SETITEMATTR, Id Or $10000, Attr Or (V Shl 16));
End;

{ libelle de la version DOS ('&Fichier') -> libelle de PM ('~Fichier') }
Function PmLabel(S : String) : String;
Var I : Integer;
Begin
 For I := 1 To Length(S) Do If S[I] = '&' Then S[I] := '~';
 PmLabel := S;
End;

{ --- boites de message d'OS/2 --- }

Function PmBox(Title, Txt : String; Fl : LongInt) : LongInt;
Begin
 FlushScreen;
 PutZ(LongInt(@TxtBuf), Txt);
 PmBox := WinMessageBox(HWND_DESKTOP, OsFrame, LongInt(@TxtBuf), OsZ(Title), 0, Fl Or MB_MOVEABLE);
End;

{ titre de la fenetre (change seulement s'il differe) }
Procedure SetTitle(S : String);
Begin
 If (S = OsTitle) Or (OsFrame = 0) Then Exit;
 OsTitle := S;
 Dummy := WinSetWindowText(OsFrame, OsZ(S));
End;

{ fenetre principale : zone client de 640 x (CanvasBot + 1 - CanvasTop) }
Procedure OpenWindow(Cls, Title : String);
Var Fl, W, H, X, Y, Sw, Sh : LongInt; Rc : Array[0..3] Of LongInt;
Begin
 OsHab := WinInitialize(0);
 OsHmq := WinCreateMsgQueue(OsHab, 64);
 Dummy := WinRegisterClass(OsHab, OsZ(Cls), LongInt(@ClientProc), 0, 0);
 Fl := FCF_TITLEBAR Or FCF_SYSMENU Or FCF_MINBUTTON Or FCF_TASKLIST Or FCF_DLGBORDER;
 OsClient := 0;
 OsFrame := WinCreateStdWindow(HWND_DESKTOP, 0, LongInt(@Fl), OsZ(Cls),
   OsZ2(Title), 0, 0, 0, LongInt(@OsClient));
 OsTitle := Title;
 BuildMenuBar;
 Rc[0] := 0; Rc[1] := 0; Rc[2] := FbW; Rc[3] := CanvasBot + 1 - CanvasTop;
 Dummy := WinCalcFrameRect(OsFrame, LongInt(@Rc), 0);
 W := Rc[2] - Rc[0]; H := Rc[3] - Rc[1];
 Sw := WinQuerySysValue(HWND_DESKTOP, 20); Sh := WinQuerySysValue(HWND_DESKTOP, 21);
 X := (Sw - W) Div 2; Y := (Sh - H) Div 2;
 If X < 0 Then X := 0;
 { ecran trop petit : barre de titre en haut de l'ecran }
 If Y < 0 Then Y := Sh - H;
 Dummy := WinSetWindowPos(OsFrame, HWND_TOP, X, Y, W, H,
   SWP_SIZE Or SWP_MOVE Or SWP_ZORDER Or SWP_SHOW Or SWP_ACTIVATE);
 Dummy := WinSetFocus(HWND_DESKTOP, OsClient);
End;

{ --- elements d'interface dessines dans le style d'OS/2 --- }

{ relief : clair en haut a gauche, sombre en bas a droite (ou l'inverse) }
Procedure Bevel(X1, Y1, X2, Y2 : Integer; Sunken : Boolean);
Begin
 If Sunken Then SetColor(DarkGray) Else SetColor(White);
 Line(X1, Y1, X2, Y1);
 Line(X1, Y1, X1, Y2);
 If Sunken Then SetColor(White) Else SetColor(DarkGray);
 Line(X1, Y2, X2, Y2);
 Line(X2, Y1, X2, Y2);
End;

{ barre de defilement verticale d'OS/2 (fleches, glissiere, curseur) }
Procedure DrawVScroll(X1, Y1, X2, Y2 : Integer; Top, N, Vis : LongInt);
Var Ty, Th, Cx, R : LongInt;
Begin
 SetFillStyle(SolidFill, LightGray);
 Bar(X1, Y1, X2, Y2);
 For Ty := Y1 + 14 To Y2 - 14 Do
  For Cx := X1 To X2 Do
   If ((Cx + Ty) And 1) = 0 Then Plot(Cx, Ty, White);
 Bar(X1, Y1, X2, Y1 + 13);
 Bevel(X1, Y1, X2, Y1 + 13, False);
 Bar(X1, Y2 - 13, X2, Y2);
 Bevel(X1, Y2 - 13, X2, Y2, False);
 Cx := (X1 + X2) Div 2;
 SetColor(Black);
 For R := 0 To 3 Do
 Begin
  Line(Cx - R, Y1 + 5 + R, Cx + R, Y1 + 5 + R);
  Line(Cx - R, Y2 - 5 - R, Cx + R, Y2 - 5 - R);
 End;
 If (N <= Vis) Or (N <= 0) Then Exit;
 Th := (Y2 - Y1 - 28) * Vis Div N;
 If Th < 12 Then Th := 12;
 Ty := Y1 + 14 + (Y2 - Y1 - 28 - Th) * Top Div (N - Vis);
 Bar(X1, Ty, X2, Ty + Th);
 Bevel(X1, Ty, X2, Ty + Th, False);
End;

Procedure InitializeGraphics;
Begin
 InitBmi;
 OsFrame := 0; OsClient := 0;
 OpenWindow('SOLDERUN', 'SolderRun-BPM');
 SetColor(White);
 SetLineStyle(0,0,1);
End;

{ souris de PM (couche OS/2) : le pointeur est celui du systeme }
Function MouseDriverFound: Boolean;
Begin
 MouseDriverFound := True;
End;

Procedure ShowMouse;
Begin
End;

Procedure HideMouse;
Begin
End;

{ ====================================================================== }
{                  LANGUE (FR defaut, EN, GR, SP, IT)                    }
{ ====================================================================== }

{ Codes d'accents dans les chaines sources : @e=e aigu @g=e grave @c=e circ.
  @a=a grave @q=a circ. @i=i circ. @y=i trema @o=o circ. @u=u grave
  @w=u circ. @k=c cedille @t=e trema @E=E aigu @1=ae @2=oe @3=ue @4=Ae
  @5=Oe @6=Ue @7=sz @r=a aigu @j=i aigu @p=o aigu @v=u aigu @n=n tilde
  @?=point d'interrogation inverse @!=exclamation inverse @l=i grave
  @m=o grave @@=arobase }
Function Dc(Const S: String): String;
Var I: Integer; R: String; C: Char;
Begin
 R:='';I:=1;
 While I<=Length(S) Do Begin
  If (S[I]='@') And (I<Length(S)) Then Begin
   C:=S[I+1];
   Case C Of
    'e': R:=R+#130;
    'E': R:=R+#144;
    'g': R:=R+#138;
    'c': R:=R+#136;
    'a': R:=R+#133;
    'q': R:=R+#131;
    'i': R:=R+#140;
    'y': R:=R+#139;
    'o': R:=R+#147;
    'u': R:=R+#151;
    'w': R:=R+#150;
    'k': R:=R+#135;
    't': R:=R+#137;
    '1': R:=R+#132;
    '2': R:=R+#148;
    '3': R:=R+#129;
    '4': R:=R+#142;
    '5': R:=R+#153;
    '6': R:=R+#154;
    '7': R:=R+#225;
    'r': If Lang=5 Then R:=R+#133 Else R:=R+#160;
    'j': If Lang=5 Then R:=R+#141 Else R:=R+#161;
    'p': R:=R+#162;
    'v': R:=R+#163;
    'n': R:=R+#164;
    '?': R:=R+#168;
    '!': R:=R+#173;
    'l': R:=R+#141;
    'm': R:=R+#149;
    'A': R:=R+'A';
    '@': R:=R+'@';
    Else R:=R+'@'+C;
   End;
   Inc(I,2);
  End Else Begin
   R:=R+S[I];Inc(I);
  End;
 End;
 Dc:=R;
End;

Function T5(Const F,E,G,S,I: String): String;
Begin
 Case Lang Of
  2: T5:=Dc(E);
  3: T5:=Dc(G);
  4: T5:=Dc(S);
  5: T5:=Dc(I);
  Else T5:=Dc(F);
 End;
End;

Function Upper(S: String): String;
Var I: Integer;
Begin
 For I:=1 To Length(S) Do S[I]:=UpCase(S[I]);
 Upper:=S;
End;

Procedure DetectLanguage;
Var S: String;
Begin
 S:=Upper(GetEnv('LANGUAGE'));
 Lang:=1;
 If Copy(S,1,2)='EN' Then Lang:=2;
 If (Copy(S,1,2)='GR') Or (Copy(S,1,2)='DE') Then Lang:=3;
 If (Copy(S,1,2)='SP') Or (Copy(S,1,2)='ES') Then Lang:=4;
 If Copy(S,1,2)='IT' Then Lang:=5;
End;

{ ====================================================================== }
{                       UTILITAIRES GENERAUX                             }
{ ====================================================================== }

Function IntStr(N: LongInt): String;
Var S: String;
Begin
 Str(N,S);
 IntStr:=S;
End;

Function TrimStr(S: String): String;
Begin
 While (Length(S)>0) And (S[1]=' ') Do Delete(S,1,1);
 While (Length(S)>0) And (S[Length(S)]=' ') Do Delete(S,Length(S),1);
 TrimStr:=S;
End;

Function Min2(A,B: LongInt): LongInt;
Begin
 If A<B Then Min2:=A Else Min2:=B;
End;

Function Max2(A,B: LongInt): LongInt;
Begin
 If A>B Then Max2:=A Else Max2:=B;
End;

Function ValInt(Const S: String; Def: LongInt): LongInt;
Var V: LongInt; Code: Integer; T: String;
Begin
 T:=TrimStr(S);
 Val(T,V,Code);
 If (Code<>0) Or (T='') Then ValInt:=Def Else ValInt:=V;
End;

Function Tick: LongInt;
Var H,M,S,S100: Word;
Begin
 GetTime(H,M,S,S100);
 Tick:=((H*60+M)*60+S)*100+S100;
End;

Function FileExists(Const N: String): Boolean;
Var F: File;
Begin
 {$I-}
 Assign(F,N);
 Reset(F,1);
 {$I+}
 If IOResult=0 Then Begin
  Close(F);
  FileExists:=True;
 End Else FileExists:=False;
End;

Function ShortName(Const N: String): String;
Var I: Integer; S: String;
Begin
 S:=N;
 For I:=Length(S) DownTo 1 Do
  If (S[I]='\') Or (S[I]='/') Or (S[I]=':') Then Begin
   ShortName:=Copy(S,I+1,80);Exit;
  End;
 ShortName:=S;
End;

Function HasExt(Const N: String): Boolean;
Var I: Integer;
Begin
 HasExt:=False;
 For I:=Length(N) DownTo 1 Do Begin
  If (N[I]='\') Or (N[I]='/') Then Exit;
  If N[I]='.' Then Begin HasExt:=True;Exit;End;
 End;
End;

Function AddExt(Const N,Ext: String): String;
Begin
 If HasExt(N) Then AddExt:=N Else AddExt:=N+'.'+Ext;
End;

Function ChangeExt(Const N,Ext: String): String;
Var I: Integer;
Begin
 For I:=Length(N) DownTo 1 Do Begin
  If (N[I]='\') Or (N[I]='/') Then Begin ChangeExt:=N+'.'+Ext;Exit;End;
  If N[I]='.' Then Begin ChangeExt:=Copy(N,1,I-1)+'.'+Ext;Exit;End;
 End;
 ChangeExt:=N+'.'+Ext;
End;

Function Pad(Const S: String; N: Integer): String;
Var R: String;
Begin
 R:=S;
 While Length(R)<N Do R:=R+' ';
 Pad:=Copy(R,1,N);
End;

Function ExtOf(Const N: String): String;
Var I: Integer;
Begin
 ExtOf:='';
 For I:=Length(N) DownTo 1 Do Begin
  If (N[I]='\') Or (N[I]='/') Then Exit;
  If N[I]='.' Then Begin ExtOf:=Upper(Copy(N,I+1,5));Exit;End;
 End;
End;

{ ====================================================================== }
{                  MODELE : OBJETS, SELECTION, ANNULATION                }
{ ====================================================================== }

Procedure FixWindows; Forward;
Procedure DrawAll; Forward;

Procedure AllocData;
Var I: Integer;
Begin
 New(CBEl);New(CBFl);New(TL);
 Mdl:=Nil;Dict:=Nil;CurDoc:=0;
 For I:=1 To MAXDOC Do Docs[I].Used:=False;
 For I:=1 To UNDOMAX Do Begin UStk[I]:=Nil;RStk[I]:=Nil;End;
 UN:=0;RN:=0;CBN:=0;CBFN:=0;TLN:=0;
End;

Function FindEl(Id: Integer): Integer;
Var I: Integer;
Begin
 FindEl:=0;
 If Id<=0 Then Exit;
 For I:=1 To MAXEL Do
  If Mdl^.El[I].Used And (Mdl^.El[I].Id=Id) Then Begin FindEl:=I;Exit;End;
End;

Function ElName(I: Integer): String;
Begin
 If Mdl^.El[I].Name<>'' Then ElName:=Mdl^.El[I].Name Else
   ElName:=Mdl^.El[I].Num;
End;

Function DictName(Cat,I: Integer): String;
Begin
 If (I>=1) And (I<=MAXDE) Then DictName:=Dict^[Cat,I].Name Else DictName:='';
End;

Function DictLabel(Cat,I: Integer): String;
Begin
 If (I>=1) And (I<=MAXDE) Then Begin
  If Dict^[Cat,I].Desc<>'' Then DictLabel:=Dict^[Cat,I].Desc
  Else DictLabel:=Dict^[Cat,I].Name;
 End Else DictLabel:='';
End;

Function DiagCount: Integer;
Var I,N: Integer;
Begin
 N:=0;
 For I:=1 To MAXDG Do If Mdl^.Dg[I].Used Then Inc(N);
 DiagCount:=N;
End;

Function RootDiag: Integer;
Var I: Integer;
Begin
 RootDiag:=0;
 For I:=1 To MAXDG Do
  If Mdl^.Dg[I].Used And (Mdl^.Dg[I].Parent=0) Then Begin RootDiag:=I;Exit;End;
End;

Function NewDiag(Parent: Integer; Const Title: String): Integer;
Var I: Integer;
Begin
 NewDiag:=0;
 For I:=1 To MAXDG Do
  If Not Mdl^.Dg[I].Used Then Begin
   FillChar(Mdl^.Dg[I],SizeOf(TDiag),0);
   Mdl^.Dg[I].Used:=True;
   Mdl^.Dg[I].Parent:=Parent;
   Mdl^.Dg[I].Title:=Title;
   Mdl^.Dg[I].W:=720;
   Mdl^.Dg[I].H:=480;
   Mdl^.Dg[I].NP:=1;
   NewDiag:=I;
   Exit;
  End;
End;

Function ProcNum(D: Integer): String;
Var P: Integer; S: String;
Begin
 P:=FindEl(Mdl^.Dg[D].Parent);
 S:=IntStr(Mdl^.Dg[D].NP);
 If P>0 Then S:=Mdl^.El[P].Num+'.'+S;
 Inc(Mdl^.Dg[D].NP);
 ProcNum:=S;
End;

Function NewEl(Kind,Diag,X,Y: Integer): Integer;
Var I: Integer;
Begin
 NewEl:=0;
 For I:=1 To MAXEL Do
  If Not Mdl^.El[I].Used Then Begin
   FillChar(Mdl^.El[I],SizeOf(TElem),0);
   With Mdl^.El[I] Do Begin
    Used:=True;Kind:=Kind;Id:=Mdl^.NextId;Diag:=Diag;
    Z:=Mdl^.NextZ;FS:=1;
   End;
   Inc(Mdl^.NextId);Inc(Mdl^.NextZ);
   With Mdl^.El[I] Do Begin
    Kind:=Kind;
   End;
   Mdl^.El[I].Kind:=Kind;
   Mdl^.El[I].Diag:=Diag;
   Case Kind Of
    ekProc: Begin
      Mdl^.El[I].W:=Cfg.PW;Mdl^.El[I].H:=Cfg.PH;
      Mdl^.El[I].Num:=ProcNum(Diag);
     End;
    ekStore: Begin
      Mdl^.El[I].W:=150;Mdl^.El[I].H:=34;
      Inc(Mdl^.NS);
      Mdl^.El[I].Num:='S-'+IntStr(Mdl^.NS);
      Mdl^.El[I].Name:=Mdl^.El[I].Num;
     End;
    ekEnt: Begin
      Mdl^.El[I].W:=100;Mdl^.El[I].H:=44;
      Inc(Mdl^.NE);
      Mdl^.El[I].Num:='E-'+IntStr(Mdl^.NE);
      Mdl^.El[I].Name:=Mdl^.El[I].Num;
     End;
    ekText: Begin
      Mdl^.El[I].W:=90;Mdl^.El[I].H:=18;
      Mdl^.El[I].Name:=T5('Texte','Text','Text','Texto','Testo');
     End;
    ekInfo: Begin
      Mdl^.El[I].W:=260;Mdl^.El[I].H:=112;
     End;
    ekRect,ekRRect: Begin Mdl^.El[I].W:=120;Mdl^.El[I].H:=64;End;
    ekEll: Begin Mdl^.El[I].W:=110;Mdl^.El[I].H:=64;End;
    ekLine: Begin Mdl^.El[I].W:=120;Mdl^.El[I].H:=40;Mdl^.El[I].FS:=1;End;
   End;
   Mdl^.El[I].X:=X-Mdl^.El[I].W Div 2;
   Mdl^.El[I].Y:=Y-Mdl^.El[I].H Div 2;
   NewEl:=I;
   Exit;
  End;
End;

Function NewFl(Diag,A,B: Integer): Integer;
Var I: Integer;
Begin
 NewFl:=0;
 For I:=1 To MAXFL Do
  If Not Mdl^.Fl[I].Used Then Begin
   FillChar(Mdl^.Fl[I],SizeOf(TFlow),0);
   Mdl^.Fl[I].Used:=True;
   Mdl^.Fl[I].Diag:=Diag;
   Mdl^.Fl[I].A:=A;Mdl^.Fl[I].B:=B;
   Inc(Mdl^.NF);
   Mdl^.Fl[I].Num:='F-'+IntStr(Mdl^.NF);
   Mdl^.Fl[I].Sty:=Cfg.DefSty;
   NewFl:=I;
   Exit;
  End;
End;

Procedure DelDiag(D: Integer); Forward;

Procedure DelEl(I: Integer);
Var K,C: Integer; Id: Integer;
Begin
 If Not Mdl^.El[I].Used Then Exit;
 Id:=Mdl^.El[I].Id;
 For K:=1 To MAXFL Do
  If Mdl^.Fl[K].Used And ((Mdl^.Fl[K].A=Id) Or (Mdl^.Fl[K].B=Id)) Then
    Mdl^.Fl[K].Used:=False;
 C:=Mdl^.El[I].Child;
 Mdl^.El[I].Used:=False;
 If (C>0) And Mdl^.Dg[C].Used Then DelDiag(C);
End;

Procedure DelDiag(D: Integer);
Var K: Integer;
Begin
 If (D<1) Or Not Mdl^.Dg[D].Used Then Exit;
 Mdl^.Dg[D].Used:=False;
 For K:=1 To MAXEL Do
  If Mdl^.El[K].Used And (Mdl^.El[K].Diag=D) Then DelEl(K);
 For K:=1 To MAXFL Do
  If Mdl^.Fl[K].Used And (Mdl^.Fl[K].Diag=D) Then Mdl^.Fl[K].Used:=False;
 FixWindows;
End;

Function SelCount(D: Integer): Integer;
Var I,N: Integer;
Begin
 N:=0;
 For I:=1 To MAXEL Do
  If Mdl^.El[I].Used And Mdl^.El[I].Sel And (Mdl^.El[I].Diag=D) Then Inc(N);
 For I:=1 To MAXFL Do
  If Mdl^.Fl[I].Used And Mdl^.Fl[I].Sel And (Mdl^.Fl[I].Diag=D) Then Inc(N);
 SelCount:=N;
End;

Function SelElCount(D: Integer): Integer;
Var I,N: Integer;
Begin
 N:=0;
 For I:=1 To MAXEL Do
  If Mdl^.El[I].Used And Mdl^.El[I].Sel And (Mdl^.El[I].Diag=D) Then Inc(N);
 SelElCount:=N;
End;

Function SelFlCount(D: Integer): Integer;
Var I,N: Integer;
Begin
 N:=0;
 For I:=1 To MAXFL Do
  If Mdl^.Fl[I].Used And Mdl^.Fl[I].Sel And (Mdl^.Fl[I].Diag=D) Then Inc(N);
 SelFlCount:=N;
End;

Procedure ClearSel;
Var I: Integer;
Begin
 For I:=1 To MAXEL Do Mdl^.El[I].Sel:=False;
 For I:=1 To MAXFL Do Mdl^.Fl[I].Sel:=False;
End;

Function HiddenCount(D: Integer): Integer;
Var I,N: Integer;
Begin
 N:=0;
 For I:=1 To MAXEL Do
  If Mdl^.El[I].Used And Mdl^.El[I].Hid And (Mdl^.El[I].Diag=D) Then Inc(N);
 For I:=1 To MAXFL Do
  If Mdl^.Fl[I].Used And Mdl^.Fl[I].Hid And (Mdl^.Fl[I].Diag=D) Then Inc(N);
 HiddenCount:=N;
End;

Function FlowOK(KA,KB: Integer): Boolean;
Begin
 FlowOK:=((KA=ekProc) And (KB<=ekEnt)) Or ((KB=ekProc) And (KA<=ekEnt));
End;

Function SnapV(V: LongInt): Integer;
Var G: Integer;
Begin
 G:=Cfg.Grid;
 If Cfg.Snap And (G>1) Then Begin
  If V>=0 Then SnapV:=((V+G Div 2) Div G)*G Else SnapV:=-(((-V+G Div 2) Div
    G)*G);
 End Else SnapV:=V;
End;

{ ---- annulation / retablissement ---- }

Function AllocSnap: PModel;
Var P: PModel;
Begin
 AllocSnap:=Nil;
 New(P);
 AllocSnap:=P;
End;

Procedure ClearRedo;
Var I: Integer;
Begin
 For I:=1 To RN Do Begin
  If RStk[I]<>Nil Then Dispose(RStk[I]);
  RStk[I]:=Nil;
 End;
 RN:=0;
End;

Procedure PushUndo;
Var I: Integer; P: PModel;
Begin
 ClearRedo;
 P:=AllocSnap;
 If (P=Nil) And (UN>0) Then Begin
  Dispose(UStk[1]);
  For I:=1 To UN-1 Do UStk[I]:=UStk[I+1];
  UStk[UN]:=Nil;Dec(UN);
  P:=AllocSnap;
 End;
 If P=Nil Then Begin Modified:=True;Exit;End;
 If UN=UNDOMAX Then Begin
  Dispose(UStk[1]);
  For I:=1 To UN-1 Do UStk[I]:=UStk[I+1];
  Dec(UN);
 End;
 P^:=Mdl^;
 Inc(UN);UStk[UN]:=P;
 Modified:=True;
End;

Procedure DoUndo;
Var P: PModel;
Begin
 If UN=0 Then Exit;
 P:=AllocSnap;
 If P<>Nil Then Begin
  P^:=Mdl^;
  If RN<UNDOMAX Then Begin Inc(RN);RStk[RN]:=P;End Else Dispose(P);
 End;
 Mdl^:=UStk[UN]^;
 Dispose(UStk[UN]);UStk[UN]:=Nil;Dec(UN);
 Modified:=True;
 FixWindows;
End;

Procedure DoRedo;
Var P: PModel;
Begin
 If RN=0 Then Exit;
 P:=AllocSnap;
 If P<>Nil Then Begin
  P^:=Mdl^;
  If UN<UNDOMAX Then Begin Inc(UN);UStk[UN]:=P;End Else Dispose(P);
 End;
 Mdl^:=RStk[RN]^;
 Dispose(RStk[RN]);RStk[RN]:=Nil;Dec(RN);
 Modified:=True;
 FixWindows;
End;

Procedure FlushUndo;
Var I: Integer;
Begin
 For I:=1 To UN Do Begin
  If UStk[I]<>Nil Then Dispose(UStk[I]);
  UStk[I]:=Nil;
 End;
 UN:=0;
 ClearRedo;
End;

{ ---- numerotation ---- }

Procedure RenumDiag(D: Integer; Const Prefix: String);
Var Idx: Array[1..MAXEL] Of Integer; N,I,J,T,P: Integer; S: String;
Begin
 N:=0;
 For I:=1 To MAXEL Do
  If Mdl^.El[I].Used And (Mdl^.El[I].Diag=D) And (Mdl^.El[I].Kind=ekProc) Then
    Begin
   Inc(N);Idx[N]:=I;
  End;
 For I:=1 To N-1 Do
  For J:=I+1 To N Do
   If (Mdl^.El[Idx[J]].Y<Mdl^.El[Idx[I]].Y) Or
      ((Mdl^.El[Idx[J]].Y=Mdl^.El[Idx[I]].Y) And
       (Mdl^.El[Idx[J]].X<Mdl^.El[Idx[I]].X)) Then Begin
    T:=Idx[I];Idx[I]:=Idx[J];Idx[J]:=T;
   End;
 For I:=1 To N Do Begin
  S:=IntStr(I);
  If Prefix<>'' Then S:=Prefix+'.'+S;
  Mdl^.El[Idx[I]].Num:=S;
 End;
 Mdl^.Dg[D].NP:=N+1;
 For I:=1 To N Do Begin
  P:=Mdl^.El[Idx[I]].Child;
  If (P>0) And Mdl^.Dg[P].Used Then RenumDiag(P,Mdl^.El[Idx[I]].Num);
 End;
End;

Procedure RenumAll;
Var I: Integer;
Begin
 For I:=1 To MAXDG Do
  If Mdl^.Dg[I].Used And (Mdl^.Dg[I].Parent=0) Then RenumDiag(I,'');
End;

Function DiagTitle(D: Integer): String;
Begin
 If (D>=1) And (D<=MAXDG) And Mdl^.Dg[D].Used Then DiagTitle:=Mdl^.Dg[D].Title
 Else DiagTitle:='';
End;

{ ---- presse-papiers ---- }

Procedure CopySel(D: Integer);
Var I,J,K: Integer;
Begin
 CBN:=0;CBFN:=0;
 For I:=1 To MAXEL Do
  If Mdl^.El[I].Used And Mdl^.El[I].Sel And (Mdl^.El[I].Diag=D) And (CBN<CBMAX)
    Then Begin
   Inc(CBN);CBEl^[CBN]:=Mdl^.El[I];
   CBEl^[CBN].Child:=0;
  End;
 For I:=1 To MAXFL Do
  If Mdl^.Fl[I].Used And (Mdl^.Fl[I].Diag=D) And (CBFN<CBFMAX) Then Begin
   J:=0;K:=0;
   For J:=1 To CBN Do Begin
    If CBEl^[J].Id=Mdl^.Fl[I].A Then K:=K+1;
    If CBEl^[J].Id=Mdl^.Fl[I].B Then K:=K+10;
   End;
   If K=11 Then Begin Inc(CBFN);CBFl^[CBFN]:=Mdl^.Fl[I];End;
  End;
End;

Procedure PasteCB(D,Off: Integer);
Var Map: Array[1..CBMAX] Of Integer; I,J,K,E,F: Integer;
Begin
 ClearSel;
 For I:=1 To CBN Do Begin
  E:=NewEl(CBEl^[I].Kind,D,0,0);
  Map[I]:=0;
  If E>0 Then Begin
   Map[I]:=Mdl^.El[E].Id;
   K:=Mdl^.El[E].Id;J:=Mdl^.El[E].Z;
   Mdl^.El[E]:=CBEl^[I];
   Mdl^.El[E].Id:=K;Mdl^.El[E].Z:=J;
   Mdl^.El[E].Diag:=D;Mdl^.El[E].Child:=0;
   Mdl^.El[E].X:=Mdl^.El[E].X+Off;Mdl^.El[E].Y:=Mdl^.El[E].Y+Off;
   Mdl^.El[E].Sel:=True;Mdl^.El[E].Hid:=False;
   If Mdl^.El[E].Kind=ekProc Then Mdl^.El[E].Num:=ProcNum(D);
  End;
 End;
 For I:=1 To CBFN Do Begin
  K:=0;J:=0;
  For E:=1 To CBN Do Begin
   If CBEl^[E].Id=CBFl^[I].A Then K:=Map[E];
   If CBEl^[E].Id=CBFl^[I].B Then J:=Map[E];
  End;
  If (K>0) And (J>0) Then Begin
   F:=NewFl(D,K,J);
   If F>0 Then Begin
    Mdl^.Fl[F].Name:=CBFl^[I].Name;Mdl^.Fl[F].Desc:=CBFl^[I].Desc;
    Mdl^.Fl[F].Qual:=CBFl^[I].Qual;
    Mdl^.Fl[F].Bend:=CBFl^[I].Bend;
    Mdl^.Fl[F].BX:=CBFl^[I].BX+Off;Mdl^.Fl[F].BY:=CBFl^[I].BY+Off;
    Mdl^.Fl[F].Sel:=True;
   End;
  End;
 End;
End;

{ ---- dictionnaires ---- }

Procedure AddQual(Const Code,Fr,En: String);
Var I: Integer;
Begin
 For I:=1 To MAXDE Do
  If Dict^[dcQual,I].Name='' Then Begin
   Dict^[dcQual,I].Name:=Code;
   Dict^[dcQual,I].Desc:=T5(Fr,En,En,En,En);
   Exit;
  End;
End;

Procedure DefaultDict;
Begin
 FillChar(Dict^,SizeOf(TDict),0);
 AddQual('ctrl','Contr@ole','Control');
 AddQual('info','Information','Information');
 AddQual('en','Energie','Energy');
 AddQual('mat','Mati@gre','Matter');
 AddQual('a verif','A v@erifier','To verify');
 AddQual('verif','V@erifi@e','Verified');
 AddQual('ref','Refus@e','Refused');
 AddQual('con','Controvers@e','Disputed');
 AddQual('air','Air','Air');
 AddQual('mer','Mer','Sea');
 AddQual('ter','Terre','Land');
 AddQual('t@el','T@el@ephone','Telephone');
 AddQual('cou','Courrier','Mail');
 AddQual('ora','Orale','Oral');
 AddQual('ecr','Ecrite','Written');
 AddQual('fax','Fax','Fax');
 AddQual('aud','Audit','Audit');
 AddQual('ver','V@erification','Verification');
 AddQual('test','Test','Test');
 AddQual('dec','D@ecision','Decision');
 AddQual('hom','Homme','Human');
 AddQual('homm','Homme-machine','Human-machine');
 AddQual('auto','Automatis@e','Automated');
 AddQual('on','Direct (on-line)','Direct (on-line)');
 AddQual('off','Diff@er@e','Deferred');
 AddQual('main','Mainframe','Mainframe');
 AddQual('stat','Station de travail','Workstation');
 AddQual('dis','Disque','Disk');
 AddQual('disk','Disquette','Diskette');
 AddQual('bnd','Bande','Tape');
 AddQual('arc','Archive','Archive');
 AddQual('cop','Copie de travail','Working copy');
End;

Function TodayStr: String;
Var Y,M,D,W: Word; A,B: String;
Begin
 GetDate(Y,M,D,W);
 A:=IntStr(M);If Length(A)<2 Then A:='0'+A;
 B:=IntStr(D);If Length(B)<2 Then B:='0'+B;
 If Lang=2 Then TodayStr:=A+'/'+B+'/'+IntStr(Y) Else
   TodayStr:=B+'/'+A+'/'+IntStr(Y);
End;

Procedure DefaultCfg;
Begin
 FillChar(Cfg,SizeOf(Cfg),0);
 Cfg.ProjName:='Projet1';
 Cfg.MName:='Model_1';
 Cfg.Created:=TodayStr;Cfg.Modified:=Cfg.Created;
 Cfg.PW:=120;Cfg.PH:=110;Cfg.Notation:=1;
 Cfg.ZDesc[1]:=2;Cfg.ZDesc[2]:=3;Cfg.ZDesc[3]:=5;
 Cfg.ZJus[1]:=2;Cfg.ZJus[2]:=2;Cfg.ZJus[3]:=2;
 Cfg.Grid:=10;Cfg.Snap:=True;Cfg.ShowGrid:=False;
 Cfg.ShName:=True;Cfg.ShQual:=True;Cfg.ShNum:=True;Cfg.ShRes:=True;
 Cfg.Landscape:=True;Cfg.Margin:=10;Cfg.AutoOpen:=True;
 Cfg.Ver:='1.0';
End;


{ ---- documents (modeles) multiples : MDI ---- }

Procedure SaveDoc;
Var I: Integer;
Begin
 If CurDoc<1 Then Exit;
 With Docs[CurDoc] Do Begin
  M:=Mdl;D:=Dict;
 End;
 Docs[CurDoc].Cfg:=Cfg;
 For I:=1 To UNDOMAX Do Begin
  Docs[CurDoc].US[I]:=UStk[I];Docs[CurDoc].RS[I]:=RStk[I];
 End;
 Docs[CurDoc].UN:=UN;Docs[CurDoc].RN:=RN;
 Docs[CurDoc].FileN:=FileN;Docs[CurDoc].Named:=Named;
 Docs[CurDoc].Modified:=Modified;Docs[CurDoc].FromDFD:=FromDFD;
 Docs[CurDoc].TreeOpen:=TreeOpen;
End;

Procedure LoadDocState(N: Integer);
Var I: Integer;
Begin
 CurDoc:=N;
 Mdl:=Docs[N].M;Dict:=Docs[N].D;Cfg:=Docs[N].Cfg;
 For I:=1 To UNDOMAX Do Begin UStk[I]:=Docs[N].US[I];RStk[I]:=Docs[N].RS[I];End;
 UN:=Docs[N].UN;RN:=Docs[N].RN;
 FileN:=Docs[N].FileN;Named:=Docs[N].Named;Modified:=Docs[N].Modified;
 FromDFD:=Docs[N].FromDFD;TreeOpen:=Docs[N].TreeOpen;
End;

Procedure SelectDoc(N: Integer);
Begin
 If (N<1) Or (N>MAXDOC) Or (N=CurDoc) Then Exit;
 If Not Docs[N].Used Then Exit;
 SaveDoc;
 LoadDocState(N);
End;

{ cree un document vide et le rend courant ; 0 si impossible }
Function NewDocSlot: Integer;
Var I,F: Integer;
Begin
 NewDocSlot:=0;
 F:=0;
 For I:=1 To MAXDOC Do If (F=0) And Not Docs[I].Used Then F:=I;
 If F=0 Then Exit;
 SaveDoc;
 FillChar(Docs[F],SizeOf(TDoc),0);
 New(Docs[F].M);New(Docs[F].D);
 Docs[F].Used:=True;
 LoadDocState(F);
 NewDocSlot:=F;
End;

{ libere le document courant (ses fenetres doivent etre deja fermees) }
Procedure FreeCurDoc;
Begin
 If CurDoc<1 Then Exit;
 FlushUndo;
 Dispose(Mdl);Dispose(Dict);
 Docs[CurDoc].Used:=False;
 Mdl:=Nil;Dict:=Nil;CurDoc:=0;
End;

{ ---- fenetres ---- }

Procedure WinToFront(W: Integer);
Var I,P: Integer;
Begin
 P:=0;
 For I:=1 To WCnt Do If WZo[I]=W Then P:=I;
 If P=0 Then Exit;
 For I:=P To WCnt-1 Do WZo[I]:=WZo[I+1];
 WZo[WCnt]:=W;
 SelectDoc(Wn[W].Doc);
End;

Function ActiveWin: Integer;
Begin
 If WCnt>0 Then ActiveWin:=WZo[WCnt] Else ActiveWin:=0;
End;

Function CurDiag: Integer;
Var W: Integer;
Begin
 W:=ActiveWin;
 If W>0 Then CurDiag:=Wn[W].Diag Else CurDiag:=0;
End;

Function OpenWin(D: Integer): Integer;
Var I,F: Integer;
Begin
 OpenWin:=0;
 For I:=1 To MAXWIN Do
  If Wn[I].Used And (Wn[I].Diag=D) And (Wn[I].Doc=CurDoc) Then Begin
   Wn[I].Iconic:=False;
   WinToFront(I);OpenWin:=I;Exit;
  End;
 F:=0;
 For I:=1 To MAXWIN Do If (F=0) And Not Wn[I].Used Then F:=I;
 If F=0 Then Begin
  F:=ActiveWin;
  If F=0 Then Exit;
  Wn[F].Diag:=D;Wn[F].Doc:=CurDoc;
 End Else Begin
  FillChar(Wn[F],SizeOf(TWin),0);
  Wn[F].Used:=True;Wn[F].Diag:=D;Wn[F].Doc:=CurDoc;Wn[F].Zoom:=100;
  Wn[F].X:=20+(WCnt Mod 8)*20;Wn[F].Y:=10+(WCnt Mod 8)*20;Wn[F].W:=480;
    Wn[F].H:=300;
  Inc(WCnt);WZo[WCnt]:=F;
 End;
 Wn[F].SX:=0;Wn[F].SY:=0;Wn[F].Iconic:=False;
 WinToFront(F);
 OpenWin:=F;
End;

Procedure CloseWin(W: Integer);
Var I,P: Integer;
Begin
 If Not Wn[W].Used Then Exit;
 Wn[W].Used:=False;
 P:=0;
 For I:=1 To WCnt Do If WZo[I]=W Then P:=I;
 If P>0 Then Begin
  For I:=P To WCnt-1 Do WZo[I]:=WZo[I+1];
  Dec(WCnt);
 End;
End;

Procedure FixWindows;
Var I,K,Top: Integer;
Begin
 For I:=1 To MAXWIN Do
  If Wn[I].Used And (Wn[I].Doc=CurDoc) Then
   If (Wn[I].Diag<1) Or (Wn[I].Diag>MAXDG) Or
      Not Mdl^.Dg[Wn[I].Diag].Used Then CloseWin(I);
 K:=0;
 For I:=1 To MAXWIN Do If Wn[I].Used And (Wn[I].Doc=CurDoc) Then Inc(K);
 If (K=0) And (RootDiag>0) Then OpenWin(RootDiag);
 Top:=0;
 For I:=1 To WCnt Do If Wn[WZo[I]].Doc=CurDoc Then Top:=WZo[I];
 If Top>0 Then WinToFront(Top);
End;

{ ====================================================================== }
{                  PRIMITIVES DE DESSIN (style Windows)                  }
{ ====================================================================== }

Procedure Bx(X1,Y1,X2,Y2,C: Integer);
Begin
 If (X2<X1) Or (Y2<Y1) Then Exit;
 SetFillStyle(SolidFill,C);
 Bar(X1,Y1,X2,Y2);
End;

Procedure Ln(X1,Y1,X2,Y2,C: Integer);
Begin
 SetColor(C);
 SetLineStyle(SolidLn,0,1);
 Line(X1,Y1,X2,Y2);
End;

Procedure Frame(X1,Y1,X2,Y2,C: Integer);
Begin
 SetColor(C);
 SetLineStyle(SolidLn,0,1);
 Rectangle(X1,Y1,X2,Y2);
End;

{ relief d'OS/2 : face grise, clair en haut a gauche, ombre de deux
  points en bas a droite }
Procedure Raised(X1,Y1,X2,Y2: Integer);
Begin
 Bx(X1,Y1,X2,Y2,cLGr);
 Ln(X1,Y1,X2-1,Y1,cWht);Ln(X1,Y1,X1,Y2-1,cWht);
 Ln(X1,Y2,X2,Y2,cDGr);Ln(X2,Y1,X2,Y2,cDGr);
 If (X2-X1>6) And (Y2-Y1>6) Then Begin
  Ln(X1+1,Y2-1,X2-1,Y2-1,cDGr);Ln(X2-1,Y1+1,X2-1,Y2-1,cDGr);
 End;
End;

Procedure Sunken(X1,Y1,X2,Y2,C: Integer);
Begin
 Bx(X1,Y1,X2,Y2,C);
 Ln(X1,Y1,X2-1,Y1,cDGr);Ln(X1,Y1,X1,Y2-1,cDGr);
 Ln(X1+1,Y1+1,X2-2,Y1+1,cBlk);Ln(X1+1,Y1+1,X1+1,Y2-2,cBlk);
 Ln(X1,Y2,X2,Y2,cWht);Ln(X2,Y1,X2,Y2,cWht);
 Ln(X1+1,Y2-1,X2-1,Y2-1,cLGr);Ln(X2-1,Y1+1,X2-1,Y2-1,cLGr);
End;

Procedure Etched(X1,Y1,X2,Y2: Integer);
Begin
 SetLineStyle(SolidLn,0,1);
 SetColor(cDGr);Rectangle(X1,Y1,X2-1,Y2-1);
 SetColor(cWht);Rectangle(X1+1,Y1+1,X2,Y2);
End;

Procedure FocusRect(X1,Y1,X2,Y2: Integer);
Begin
 SetColor(cBlk);
 SetLineStyle(UserBitLn,$AAAA,1);
 Rectangle(X1,Y1,X2,Y2);
 SetLineStyle(SolidLn,0,1);
End;

Procedure Arw(CX,CY,Dir,C: Integer);
Var I: Integer;
Begin
 SetColor(C);
 SetLineStyle(SolidLn,0,1);
 Case Dir Of
  1: For I:=0 To 3 Do Line(CX-I,CY-2+I,CX+I,CY-2+I);
  2: For I:=0 To 3 Do Line(CX-I,CY+2-I,CX+I,CY+2-I);
  3: For I:=0 To 3 Do Line(CX-2+I,CY-I,CX-2+I,CY+I);
  4: For I:=0 To 3 Do Line(CX+2-I,CY-I,CX+2-I,CY+I);
 End;
End;

Procedure Tx(X,Y: Integer; Const S: String; C: Integer);
Begin
 SetColor(C);
 OutTextXY(X,Y,S);
End;

Procedure TxB(X,Y: Integer; Const S: String; C: Integer);
Begin
 SetColor(C);
 OutTextXY(X,Y,S);
 OutTextXY(X+1,Y,S);
End;

Procedure TxGray(X,Y: Integer; Const S: String);
Begin
 Tx(X+1,Y+1,S,cWht);
 Tx(X,Y,S,cDGr);
End;

Function TextW(Const S: String): Integer;
Var I,N: Integer;
Begin
 N:=0;
 For I:=1 To Length(S) Do If S[I]<>'&' Then Inc(N);
 TextW:=N*8;
End;

{ Texte avec lettre soulignee : '&' precede la lettre }
Procedure UTx(X,Y: Integer; Const S: String; C: Integer);
Var I,P: Integer; Mark: Boolean;
Begin
 SetColor(C);
 P:=0;Mark:=False;
 For I:=1 To Length(S) Do Begin
  If (S[I]='&') And Not Mark Then Mark:=True
  Else Begin
   OutTextXY(X+P*8,Y,S[I]);
   If Mark Then Begin
    SetLineStyle(SolidLn,0,1);
    Line(X+P*8,Y+9,X+P*8+7,Y+9);
    Mark:=False;
   End;
   Inc(P);
  End;
 End;
End;

Function StripAmp(Const S: String): String;
Var I: Integer; R: String;
Begin
 R:='';
 For I:=1 To Length(S) Do If S[I]<>'&' Then R:=R+S[I];
 StripAmp:=R;
End;

Function InBox(X,Y,X1,Y1,X2,Y2: LongInt): Boolean;
Begin
 InBox:=(X>=X1) And (X<=X2) And (Y>=Y1) And (Y<=Y2);
End;

Procedure CenterTx(X1,X2,Y: Integer; Const S: String; C: Integer);
Begin
 Tx(X1+((X2-X1+1)-Length(S)*8) Div 2,Y,S,C);
End;

Procedure Button(X1,Y1,X2,Y2: Integer; Const S: String; Foc,Ena: Boolean);
Var L: Integer;
Begin
 Raised(X1,Y1,X2,Y2);
 If Foc Then FocusRect(X1+3,Y1+3,X2-3,Y2-3);
 L:=TextW(S);
 If Ena Then UTx(X1+((X2-X1+1)-L) Div 2,Y1+((Y2-Y1)-7) Div 2,S,cBlk)
 Else Begin
  Tx(X1+((X2-X1+1)-L) Div 2+1,Y1+((Y2-Y1)-7) Div 2+1,StripAmp(S),cWht);
  Tx(X1+((X2-X1+1)-L) Div 2,Y1+((Y2-Y1)-7) Div 2,StripAmp(S),cDGr);
 End;
End;

{ ====================================================================== }
{                  EVENEMENTS (clavier / souris)                         }
{ ====================================================================== }

Procedure PollEvent(Var E: TEvent);
Var Ch: Char; K: Word;
Begin
 E.Kind:=0;E.Key:=0;E.X:=MX;E.Y:=MY;E.B:=MB;
 If KeyPressed Then Begin
  Ch:=ReadKey;
  If Ch=#0 Then K:=256+Ord(ReadKey) Else K:=Ord(Ch);
  E.Kind:=1;E.Key:=K;
  Exit;
 End;
 PrevMX:=MX;PrevMY:=MY;LastB:=MB;
 GetMouseState(MX,MY,MB);
 E.X:=MX;E.Y:=MY;E.B:=MB;
 If ((MB And 1)<>0) And ((LastB And 1)=0) Then E.Kind:=2
 Else If ((MB And 1)=0) And ((LastB And 1)<>0) Then E.Kind:=3
 Else If ((MB And 2)<>0) And ((LastB And 2)=0) Then E.Kind:=5
 Else If (MX<>PrevMX) Or (MY<>PrevMY) Then E.Kind:=4
 Else Delay(4);
End;

Function IsDouble(X,Y: LongInt): Boolean;
Var T: LongInt;
Begin
 T:=Tick;
 IsDouble:=(Abs(T-LastClickT)<45) And (Abs(X-LastClickX)<5)
     And (Abs(Y-LastClickY)<5);
 LastClickT:=T;LastClickX:=X;LastClickY:=Y;
End;


{ ================================================================== }
{ OS/2-0 : BOITES DE DIALOGUE NATIVES DE PRESENTATION MANAGER         }
{ ================================================================== }
{ La version DOS dessinait elle-meme ses boites (cadre, champ de      }
{ saisie, boutons, barres de defilement) et lisait clavier et souris  }
{ dans sa propre boucle. Ici ce sont de vraies fenetres de PM :       }
{  - saisie : boite modale avec un champ de saisie (WC_ENTRYFIELD) et }
{    les boutons OK / Annuler (WC_BUTTON) ;                           }
{  - resultats : fenetre modale dont le texte defile avec deux barres }
{    de defilement de PM (WC_SCROLLBAR), boutons Enregistrer et       }
{    Fermer ;                                                         }
{  - messages et questions : WinMessageBox.                           }
{ Pendant une boite modale, la fenetre qui l'a ouverte est desactivee }
{ (WinEnableWindow) et les messages sont distribues par WinGetMsg.    }

Const
 WC_BUTTON = $FFFF0003; WC_STATIC = $FFFF0005; WC_ENTRYFIELD = $FFFF0006;
 WC_LISTBOX = $FFFF0007; WC_SCROLLBAR = $FFFF0008;
 WS_VISIBLE = $80000000; WS_TABSTOP = $00020000; WS_GROUP = $00010000;
 BS_PUSHBUTTON = 0; BS_DEFAULT = $0400;
 ES_AUTOSCROLL = 4; ES_MARGIN = 8;
 SBS_HORZ = 0; SBS_VERT = 1;
 EM_SETTEXTLIMIT = $0143; EM_SETSEL = $0142;
 SBM_SETSCROLLBAR = $01A0; SBM_SETPOS = $01A1; SBM_SETTHUMBSIZE = $01A6;
 LM_QUERYITEMCOUNT = $0160; LM_INSERTITEM = $0161; LM_SETTOPINDEX = $0162;
 LM_SELECTITEM = $0164; LM_QUERYSELECTION = $0165; LM_QUERYTOPINDEX = $016D;
 LM_DELETEALL = $016E;
 LN_SELECT = 1; LN_ENTER = 5;
 WM_CREATE = $0001; WM_CONTROL = $0030; WM_VSCROLL = $0031; WM_HSCROLL = $0032;
 SB_LINEUP = 1; SB_LINEDOWN = 2; SB_PAGEUP = 3; SB_PAGEDOWN = 4;
 SB_SLIDERTRACK = 5; SB_SLIDERPOSITION = 6;
 CLR_PMWHITE = -2; CLR_PMBLACK = -1; CLR_PMBLUE = 1; CLR_PMDARKBLUE = 9;
 CLR_PALEGRAY = 15;
 ID_POK = 1; ID_PCANCEL = 2; ID_PSAVE = 3; ID_PEF = 20; ID_PVSB = 21; ID_PHSB = 22;
 PmChW = 8; PmChH = 16;

Function WinGetMsg(Hab, P, HF, First, Last : LongInt) : LongInt; External 'PMWIN';
Function WinCreateWindow(HPar, PCls, PName, Style, X, Y, Cx, Cy, HOwn, HBehind, Id, PCtl, PPres : LongInt) : LongInt; External 'PMWIN';
Function WinFillRect(Hps, P, C : LongInt) : LongInt; External 'PMWIN';
Function WinDrawText(Hps, Cch, P, PR, Fg, Bg, Fl : LongInt) : LongInt; External 'PMWIN';
Function WinInvalidateRect(H, P, Inc : LongInt) : LongInt; External 'PMWIN';
Function WinQueryWindowRect(H, P : LongInt) : LongInt; External 'PMWIN';
Function WinQueryWindowText(H, Cch, P : LongInt) : LongInt; External 'PMWIN';
Function WinEnableWindow(H, En : LongInt) : LongInt; External 'PMWIN';
Function WinSetActiveWindow(HD, H : LongInt) : LongInt; External 'PMWIN';
Function WinPostMsg(H, Msg, Mp1, Mp2 : LongInt) : LongInt; External 'PMWIN';

Var
 PmTopFr : LongInt;                       { fenetre qui recoit la saisie }
 PmLevel : LongInt;                       { profondeur des boites modales }
 PmEnd : Array[0..7] Of LongInt;          { 0 : ouverte, 1 : OK, 2 : annulee }
 PmClsDone, RsClsDone : Boolean;
 { boite de saisie }
 InFr, InCl, InEf : LongInt;
 InP1, InP2, InVal : String;
 InMax : LongInt;
 { fenetre des resultats }
 RsFr, RsCl, RsVsb, RsHsb : LongInt;
 RsTop, RsLeft, RsRows, RsCols, RsMaxLen : LongInt;

Function PmLo(V : LongInt) : LongInt;
Begin
 PmLo := V And $FFFF;
End;

Function PmHi(V : LongInt) : LongInt;
Begin
 PmHi := (V Shr 16) And $FFFF;
End;

Function PmS16(V : LongInt) : LongInt;
Begin
 V := V And $FFFF;
 If V >= $8000 Then V := V - $10000;
 PmS16 := V;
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

{ cadre de fenetre de dialogue de la taille de zone client W x H, centre
  sur la fenetre principale }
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

{ boucle modale : la fenetre Fr recoit la saisie jusqu'a PmEnd[niveau] }
Function PmModal(Fr, Focus, Ef : LongInt) : LongInt;
Var Prev, Lv, N : LongInt; Buf : Array[0..259] Of Byte;
Begin
 FlushScreen;
 If PmTopFr = 0 Then PmTopFr := OsFrame;
 Prev := PmTopFr;
 Inc(PmLevel); Lv := PmLevel;
 PmEnd[Lv] := 0;
 { la fenetre qui avait la souris (clic en cours) la rend }
 Dummy := WinSetCapture(HWND_DESKTOP, 0);
 MBtn := 0; MLatch := 0;
 Dummy := WinEnableWindow(Prev, 0);
 PmTopFr := Fr;
 If Focus <> 0 Then Dummy := WinSetFocus(HWND_DESKTOP, Focus);
 While PmEnd[Lv] = 0 Do
 Begin
  If WinGetMsg(OsHab, LongInt(@Qmsg), 0, 0, 0) = 0 Then
  Begin
   CmdPush(CMD_CLOSE);
   PmEnd[Lv] := 2;
  End
  Else Dummy := WinDispatchMsg(OsHab, LongInt(@Qmsg));
 End;
 PmModal := PmEnd[Lv];
 { texte du champ de saisie, lu avant la destruction de la boite }
 If (Ef <> 0) And (PmEnd[Lv] = 1) Then
 Begin
  N := WinQueryWindowText(Ef, 252, LongInt(@Buf));
  If N < 0 Then N := 0;
  InVal := '';
  While (Length(InVal) < N) And (Buf[Length(InVal)] <> 0) Do InVal := InVal + Chr(Buf[Length(InVal)]);
 End;
 Dec(PmLevel);
 Dummy := WinEnableWindow(Prev, 1);
 PmTopFr := Prev;
 { la fenetre d'origine redevient active (barre de titre) avant que la
   boite disparaisse }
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
 Fl := PmLo(Mp1); Vk := PmHi(Mp2);
 PmDlgKey := 1;
 If ((Fl And KC_KEYUP) = 0) And ((Fl And KC_VIRTUALKEY) <> 0) And
    ((Vk = VK_ENTER) Or (Vk = VK_NEWLINE)) Then PmDone(1)
 Else If ((Fl And KC_KEYUP) = 0) And ((Fl And KC_VIRTUALKEY) <> 0) And (Vk = VK_ESC) Then PmDone(2)
 Else PmDlgKey := WinDefWindowProc(H, Msg, Mp1, Mp2);
End;

{ --- boite de saisie --- }

Function InputProc(H, Msg, Mp1, Mp2 : LongInt) : LongInt;
Var Hps, W, Y : LongInt; Rc : Array[0..3] Of LongInt;
Begin
 InputProc := 0;
 Case Msg Of
  WM_PAINT :
   Begin
    Hps := WinBeginPaint(H, 0, 0);
    Dummy := WinQueryWindowRect(H, LongInt(@Rc));
    Dummy := WinFillRect(Hps, LongInt(@Rc), CLR_PALEGRAY);
    Y := 8;
    PmText(Hps, Rc[3], 12, Y, InP1, CLR_PMBLACK, CLR_PALEGRAY);
    If InP2 <> '' Then PmText(Hps, Rc[3], 12, Y + PmChH, InP2, CLR_PMBLACK, CLR_PALEGRAY);
    Dummy := WinEndPaint(Hps);
   End;
  WM_COMMAND :
   If PmLo(Mp1) = ID_POK Then PmDone(1) Else If PmLo(Mp1) = ID_PCANCEL Then PmDone(2);
  WM_CHAR : InputProc := PmDlgKey(H, Msg, Mp1, Mp2);
  WM_CLOSE : PmDone(2);
 Else
  InputProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
 End;
End;

{ controles de la boite de saisie (zone client W de large) }
Procedure InControls(H, W : LongInt);
Begin
 InEf := WinCreateWindow(H, WC_ENTRYFIELD, 0, WS_VISIBLE Or WS_TABSTOP Or ES_AUTOSCROLL Or ES_MARGIN,
   12, 44, W - 24, 20, H, HWND_TOP, ID_PEF, 0, 0);
 Dummy := WinSendMsg(InEf, EM_SETTEXTLIMIT, InMax, 0);
 Dummy := WinCreateWindow(H, WC_BUTTON, OsZ('OK'), WS_VISIBLE Or WS_TABSTOP Or BS_PUSHBUTTON Or BS_DEFAULT,
   W - 196, 8, 88, 26, H, HWND_TOP, ID_POK, 0, 0);
 Dummy := WinCreateWindow(H, WC_BUTTON, OsZ('Annuler'), WS_VISIBLE Or WS_TABSTOP Or BS_PUSHBUTTON,
   W - 100, 8, 88, 26, H, HWND_TOP, ID_PCANCEL, 0, 0);
End;

Procedure PmRegister;
Begin
 If PmClsDone Then Exit;
 PmClsDone := True;
 Dummy := WinRegisterClass(OsHab, OsZ('ASTROIN'), LongInt(@InputProc), 0, 0);
End;

{ coupe un texte trop long en deux lignes (a un espace) }
Procedure PmSplit(S : String; Max : LongInt; Var A, B : String);
Var K : LongInt;
Begin
 A := S; B := '';
 If Length(S) <= Max Then Exit;
 K := Max;
 While (K > 1) And (S[K] <> ' ') Do Dec(K);
 If K <= 1 Then K := Max;
 A := Copy(S, 1, K);
 B := Copy(S, K + 1, 255);
 While (B <> '') And (B[1] = ' ') Do Delete(B, 1, 1);
 If Length(B) > Max Then B := Copy(B, 1, Max);
End;

Function PmInput(Title, Prompt : String; Var S : String; MaxLen : LongInt) : Boolean;
Var W, H, L, R : LongInt;
Begin
 PmRegister;
 PmSplit(Prompt, 70, InP1, InP2);
 L := Length(InP1);
 If Length(InP2) > L Then L := Length(InP2);
 W := L * PmChW + 24;
 If W < 380 Then W := 380;
 If W < Length(Title) * PmChW + 80 Then W := Length(Title) * PmChW + 80;
 If W > 600 Then W := 600;
 H := 96;
 If InP2 <> '' Then H := H + PmChH;
 If MaxLen < 1 Then MaxLen := 1;
 If MaxLen > 250 Then MaxLen := 250;
 InMax := MaxLen;
 InFr := PmOpenBox('ASTROIN', Title, W, H, InCl);
 If InFr = 0 Then
 Begin
  PmInput := False;
  Exit;
 End;
 InControls(InCl, W);
 Dummy := WinSetWindowText(InEf, OsZ(S));
 Dummy := WinSendMsg(InEf, EM_SETSEL, Length(S) Shl 16, 0);
 R := PmModal(InFr, InEf, InEf);
 If R = 1 Then S := InVal;
 PmInput := R = 1;
End;


{ ================================================================== }
{ OS/2-0 : FENETRES DE PRESENTATION MANAGER COMMUNES (OFFICE-0)        }
{ ================================================================== }
{  - boucle modale qui garde la boite (MxBegin, MxWait, MxEnd) ;       }
{  - vue dessinee dans une fenetre de PM a part : la partie de l'image }
{    dessinee par la version DOS (sa boite sans cadre ni titre) est    }
{    montree dans une fenetre de PM dont les boutons sont de vrais     }
{    boutons de PM (clic transmis au bouton dessine) ;                 }
{  - titre de la fenetre principale.                                   }
{ Le programme declare Dirty (image a redessiner) avant cette partie.   }

Const
 BS_AUTOCHECKBOX = 2;
 SS_TEXT = 1; DT_VCENTER = $0400; DT_RIGHT = $0200;
 ES_READONLY = $20;
 BM_QUERYCHECK = $0124; BM_SETCHECK = $0125;
 ID_MLIST = 31; ID_MLSB = 32; ID_MBTN = 40;
 MXF_ROWS = 12;
 VK_F2 = $21; VK_F4 = $23;

Function WinSetPresParam(H, Id, Cb, P : LongInt) : LongInt; External 'PMWIN';
Function WinQueryFocus(HD : LongInt) : LongInt; External 'PMWIN';
Function WinPopupMenu(HPar, HOwn, HMenu, X, Y, Id, Fs : LongInt) : LongInt; External 'PMWIN';
Function WinIsWindowVisible(H : LongInt) : LongInt; External 'PMWIN';

Var
 MxPrev : Array[0..7] Of LongInt;
 { vue dessinee dans une fenetre a part }
 MxCatWant, MxCatOwn, MxCatClsDone : Boolean;
 MxCatPrev : LongInt;
 MxBN : LongInt;
 MxBR : Array[0..11, 0..3] Of LongInt;
 MxBH : Array[0..11] Of LongInt;
 MxBL : Array[0..11] Of String[40];
 { titre de la fenetre principale }
 MxLastTitle : String[80];

Procedure MxGray(H : LongInt);
Var C : LongInt;
Begin
 C := CLR_PALEGRAY;
 Dummy := WinSetPresParam(H, 4, 4, LongInt(@C));
End;

Function MxTilde(S : String) : String;
Var I : Integer;
Begin
 For I := 1 To Length(S) Do If S[I] = '&' Then S[I] := '~';
 MxTilde := S;
End;

Function MxText(H : LongInt) : String;
Var N : LongInt; Buf : Array[0..259] Of Byte; S : String;
Begin
 N := WinQueryWindowText(H, 252, LongInt(@Buf));
 S := '';
 While (Length(S) < N) And (Buf[Length(S)] <> 0) Do S := S + Chr(Buf[Length(S)]);
 MxText := S;
End;

{ --- boucle modale qui ne detruit pas la boite (fiche, visionneuse) --- }

Procedure MxBegin(Fr : LongInt);
Begin
 FlushScreen;
 If PmTopFr = 0 Then PmTopFr := OsFrame;
 Inc(PmLevel);
 MxPrev[PmLevel] := PmTopFr;
 Dummy := WinSetCapture(HWND_DESKTOP, 0);
 MBtn := 0; MLatch := 0;
 Dummy := WinEnableWindow(PmTopFr, 0);
 PmTopFr := Fr;
End;

{ attend une action de la boite (PmDone) et la retourne }
Function MxWait(Focus : LongInt) : LongInt;
Var Lv : LongInt;
Begin
 Lv := PmLevel;
 PmEnd[Lv] := 0;
 Dummy := WinSetActiveWindow(HWND_DESKTOP, PmTopFr);
 If Focus <> 0 Then Dummy := WinSetFocus(HWND_DESKTOP, Focus);
 While PmEnd[Lv] = 0 Do
 Begin
  If WinGetMsg(OsHab, LongInt(@Qmsg), 0, 0, 0) = 0 Then
  Begin
   CmdPush(CMD_CLOSE);
   PmEnd[Lv] := 2;
  End
  Else Dummy := WinDispatchMsg(OsHab, LongInt(@Qmsg));
 End;
 MxWait := PmEnd[Lv];
End;

Procedure MxEnd(Fr : LongInt);
Var Prev : LongInt;
Begin
 Prev := MxPrev[PmLevel];
 Dec(PmLevel);
 Dummy := WinEnableWindow(Prev, 1);
 PmTopFr := Prev;
 Dummy := WinSetActiveWindow(HWND_DESKTOP, Prev);
 If Prev = OsFrame Then Dummy := WinSetFocus(HWND_DESKTOP, OsClient);
 Dummy := WinDestroyWindow(Fr);
 Dirty := True;
End;

{ --- vue dessinee dans une fenetre de PM a part --- }

Function MxCatProc(H, Msg, Mp1, Mp2 : LongInt) : LongInt;
Var Hps, K, B : LongInt; Rc : Array[0..3] Of LongInt;
Begin
 MxCatProc := 0;
 Case Msg Of
  WM_PAINT :
   Begin
    Hps := WinBeginPaint(H, 0, LongInt(@Rc));
    CatBlit(Hps, CatX0, CatY0, CatX0 + CatW - 1, CatY0 + CatH - 1);
    Dummy := WinEndPaint(Hps);
   End;
  WM_CHAR :
   Begin
    K := KeyCode(Mp1, Mp2);
    If K >= 0 Then
    Begin
     KeyPush(K);
     MxCatProc := 1;
    End
    Else MxCatProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
   End;
  WM_MOUSEMOVE :
   Begin
    EvMX := CatX0 + PmS16(Mp1); EvMY := CatY0 + CatH - 1 - PmS16(Mp1 Shr 16);
    MxCatProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
   End;
  WM_BUTTON1DOWN, WM_BUTTON1DBLCLK, WM_BUTTON2DOWN, $0076 :
   Begin
    EvMX := CatX0 + PmS16(Mp1); EvMY := CatY0 + CatH - 1 - PmS16(Mp1 Shr 16);
    Dummy := WinSetFocus(HWND_DESKTOP, H);
    Dummy := WinSetCapture(HWND_DESKTOP, H);
    If (Msg = WM_BUTTON1DOWN) Or (Msg = WM_BUTTON1DBLCLK) Then K := 1 Else K := 2;
    MBtn := MBtn Or K; MLatch := MLatch Or K;
    MxCatProc := 1;
   End;
  WM_BUTTON1UP, $0075 :
   Begin
    EvMX := CatX0 + PmS16(Mp1); EvMY := CatY0 + CatH - 1 - PmS16(Mp1 Shr 16);
    If Msg = WM_BUTTON1UP Then MBtn := MBtn And Not 1 Else MBtn := MBtn And Not 2;
    If MBtn = 0 Then Dummy := WinSetCapture(HWND_DESKTOP, 0);
    MxCatProc := 1;
   End;
  WM_COMMAND :
   Begin
    { bouton de PM : clic au centre du bouton dessine qu'il recouvre }
    B := PmLo(Mp1) - ID_MBTN;
    If (B >= 0) And (B < MxBN) Then
    Begin
     EvMX := (MxBR[B, 0] + MxBR[B, 2]) Div 2;
     EvMY := (MxBR[B, 1] + MxBR[B, 3]) Div 2;
     MLatch := MLatch Or 1;
    End;
    Dummy := WinSetFocus(HWND_DESKTOP, H);
   End;
  WM_CLOSE : KeyPush(27);
 Else
  MxCatProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
 End;
End;

Procedure MxCatOpen(Title : String; X1, Y1, X2, Y2 : LongInt);
Begin
 If Not MxCatClsDone Then
 Begin
  MxCatClsDone := True;
  Dummy := WinRegisterClass(OsHab, OsZ('MXCAT'), LongInt(@MxCatProc), 0, 0);
 End;
 FlushScreen;
 If CatSave = Nil Then GetMem(CatSave, FbW * FbH);
 Move(Fb, CatSave^, FbW * FbH);
 CatX0 := X1; CatY0 := Y1; CatW := X2 - X1 + 1; CatH := Y2 - Y1 + 1;
 CatNEx := 0; CatMode := 0; MxBN := 0;
 MBtn := 0; MLatch := 0;
 Dummy := WinSetCapture(HWND_DESKTOP, 0);
 If PmTopFr = 0 Then PmTopFr := OsFrame;
 { la fenetre qui l'ouvre (principale ou boite de PM) est desactivee }
 MxCatPrev := PmTopFr;
 Dummy := WinEnableWindow(MxCatPrev, 0);
 CatFr := PmOpenBox('MXCAT', Title, CatW, CatH, CatCl);
 PmTopFr := CatFr;
 Dummy := WinSetFocus(HWND_DESKTOP, CatCl);
End;

{ bouton de PM sur le bouton dessine X1, Y1, X2, Y2 de la vue }
Procedure MxCatBtn(X1, Y1, X2, Y2 : LongInt; L : String; Dflt : Boolean);
Var I, X, Y, W, H, St : LongInt;
Begin
 If (CatCl = 0) Or Not MxCatOwn Then Exit;
 If (X1 < CatX0) Or (X2 >= CatX0 + CatW) Or (Y1 < CatY0) Or (Y2 >= CatY0 + CatH) Then Exit;
 L := MxTilde(L);
 For I := 0 To MxBN - 1 Do
  If (MxBR[I, 0] = X1) And (MxBR[I, 1] = Y1) And (MxBR[I, 2] = X2) And (MxBR[I, 3] = Y2) Then
  Begin
   If MxBL[I] <> L Then
   Begin
    MxBL[I] := L;
    Dummy := WinSetWindowText(MxBH[I], OsZ(L));
   End;
   Exit;
  End;
 If MxBN > 11 Then Exit;
 W := X2 - X1 + 1; H := Y2 - Y1 + 1;
 If H < 24 Then
 Begin
  Y1 := Y1 - (24 - H) Div 2;
  H := 24;
 End;
 X := X1 - CatX0;
 Y := CatY0 + CatH - Y1 - H;
 St := WS_VISIBLE Or BS_PUSHBUTTON;
 If Dflt Then St := St Or BS_DEFAULT;
 MxBH[MxBN] := WinCreateWindow(CatCl, WC_BUTTON, OsZ(L), St, X, Y, W, H, CatCl, HWND_TOP, ID_MBTN + MxBN, 0, 0);
 MxBR[MxBN, 0] := X1; MxBR[MxBN, 1] := Y1; MxBR[MxBN, 2] := X2; MxBR[MxBN, 3] := Y1 + H - 1;
 MxBL[MxBN] := L;
 If CatNEx <= 63 Then
 Begin
  CatEx[CatNEx, 0] := X1; CatEx[CatNEx, 1] := Y1;
  CatEx[CatNEx, 2] := X2; CatEx[CatNEx, 3] := Y1 + H - 1;
  Inc(CatNEx);
 End;
 Inc(MxBN);
End;

Procedure MxCatClose;
Var Fr : LongInt;
Begin
 Fr := CatFr;
 { l'image d'avant la vue revient dans la fenetre principale }
 If CatSave <> Nil Then Move(CatSave^, Fb, FbW * FbH);
 CatFr := 0; CatCl := 0; CatNEx := 0; MxBN := 0;
 If MxCatPrev = 0 Then MxCatPrev := OsFrame;
 PmTopFr := MxCatPrev;
 MBtn := 0; MLatch := 0;
 Dummy := WinSetCapture(HWND_DESKTOP, 0);
 Dummy := WinEnableWindow(MxCatPrev, 1);
 Dummy := WinSetActiveWindow(HWND_DESKTOP, MxCatPrev);
 If MxCatPrev = OsFrame Then Dummy := WinSetFocus(HWND_DESKTOP, OsClient);
 If Fr <> 0 Then Dummy := WinDestroyWindow(Fr);
 Dirty := True;
End;

{ fin d'une vue dessinee ouverte par MxCatWant }
Procedure MxCatDone;
Begin
 MxCatWant := False;
 If MxCatOwn Then
 Begin
  MxCatOwn := False;
  MxCatClose;
 End;
 Dirty := True;
End;

{ titre de la fenetre principale }
Procedure MxTitle(S : String);
Begin
 If (OsFrame = 0) Or (S = MxLastTitle) Then Exit;
 MxLastTitle := S;
 Dummy := WinSetWindowText(OsFrame, OsZ(S));
End;




{ ================================================================== }
{ OS2-Zero : BOITES DE DIALOGUE DE SOLDERRUN-BPM                      }
{ ================================================================== }
{ La version DOS dessinait ses boites (cadre bleu, champs, boutons,   }
{ listes) dans l'ecran graphique et les menait dans sa propre boucle. }
{ Ici ce sont des fenetres de Presentation Manager :                  }
{  - messages et questions : WinMessageBox ;                          }
{  - saisie d'une valeur : boite de saisie de PM ;                    }
{  - formulaires (proprietes, options, dictionnaires...) : etiquettes,}
{    champs de saisie (WC_ENTRYFIELD), cases a cocher et boutons de   }
{    choix (un clic passe a la valeur suivante) de PM ;               }
{  - listes (ouvrir, modele, rapports...) : liste de PM (WC_LISTBOX), }
{    sa barre de defilement et les boutons demandes.                  }

Const
 ID_SLIST = 60; ID_SLSB = 61; ID_SBTN = 70; ID_SFLD = 100;
 SL_ESC = 100;
 MB_OKCANCEL = 1; MB_YESNOCANCEL = 5; MBID_OK = 1; MBID_NO = 7;
 APP_TITLE = 'SolderRun-BPM';
 { menu systeme des fenetres de diagramme }
 cmSysRestore = 360; cmSysMin = 361; cmSysMax = 362; cmSysClose = 363;

Var
 SrClsDone : Boolean;
 SlFr, SlCl, SlLb, SlSb, SlRows, SlN, SlSel, SlNB : LongInt;
 SlView : Boolean;
 SfFr, SfCl, SfN, SfOk, SfCan : LongInt;
 SfH : Array[1..14] Of LongInt;

Function MsgBox(Const Msg: String; Kind: Integer): Integer;
{ Kind : 1 OK ; 2 OK/Annuler ; 3 Oui/Non/Annuler ; 4 Oui/Non
  Retour : 1 premier bouton (OK/Oui), 2 Non, 3 Annuler }
Var R, I: Integer; S: String;
Begin
 S:=Msg;
 For I:=1 To Length(S) Do If S[I]='~' Then S[I]:=#10;
 Case Kind Of
  1: Begin Dummy:=PmBox(APP_TITLE,S,MB_OK Or MB_INFORMATION);R:=1;End;
  2: If PmBox(APP_TITLE,S,MB_OKCANCEL Or MB_ICONQUESTION)=MBID_OK Then R:=1
     Else R:=3;
  3: Begin
      R:=PmBox(APP_TITLE,S,MB_YESNOCANCEL Or MB_ICONQUESTION);
      If R=MBID_YES Then R:=1 Else If R=MBID_NO Then R:=2 Else R:=3;
     End;
  Else If PmBox(APP_TITLE,S,MB_YESNO Or MB_ICONQUESTION)=MBID_YES Then R:=1
   Else R:=2;
 End;
 Dirty:=True;
 MsgBox:=R;
End;

Procedure Msg(Const S: String);
Var R: Integer;
Begin
 R:=MsgBox(S,1);
End;

{ ---- formulaire generique ---- }

Var
 Frm: TForm;

Procedure FormBegin(Const Title: String);
Begin
 FillChar(Frm,SizeOf(Frm),0);
 Frm.Title:=Title;
End;

Procedure FormAdd(Kind: Integer; Const Lbl,Val: String; MaxL: Integer; Const
  Opt: String);
Begin
 If Frm.N>=14 Then Exit;
 Inc(Frm.N);
 Frm.Lbl[Frm.N]:=Lbl;Frm.Kind[Frm.N]:=Kind;Frm.Val[Frm.N]:=Val;
 Frm.Len[Frm.N]:=MaxL;Frm.Opt[Frm.N]:=Opt;
End;

Function OptCount(Const O: String): Integer;
Var I,N: Integer;
Begin
 N:=1;
 For I:=1 To Length(O) Do If O[I]='|' Then Inc(N);
 OptCount:=N;
End;

Function OptItem(Const O: String; N: Integer): String;
Var I,K: Integer; S: String;
Begin
 S:='';K:=1;
 For I:=1 To Length(O) Do Begin
  If O[I]='|' Then Inc(K)
  Else If K=N Then S:=S+O[I];
 End;
 OptItem:=S;
End;

Function DictNext(Cat,Cur,Dir: Integer): Integer;
Var I,N: Integer;
Begin
 N:=Cur;
 For I:=1 To MAXDE+1 Do Begin
  N:=N+Dir;
  If N>MAXDE Then N:=0;
  If N<0 Then N:=MAXDE;
  If (N=0) Or (Dict^[Cat,N].Name<>'') Then Begin DictNext:=N;Exit;End;
 End;
 DictNext:=Cur;
End;

Function FormText(I: Integer): String;
Var K: Integer;
Begin
 Case Frm.Kind[I] Of
  2: If Frm.Val[I]='1' Then FormText:='[x]' Else FormText:='[ ]';
  3: Begin
      K:=ValInt(Frm.Val[I],0);
      If K=0 Then FormText:=T5('<aucun>','<none>','<keine>','<ninguno>',
        '<nessuno>')
      Else FormText:=Copy(DictLabel(ValInt(Frm.Opt[I],1),K),1,28);
     End;
  4: FormText:=OptItem(Frm.Opt[I],ValInt(Frm.Val[I],1));
  Else FormText:=Frm.Val[I];
 End;
End;

{ choix (dictionnaire ou liste d'options) : valeur suivante ou precedente }
Procedure FormCycle(I,Dir: Integer);
Var Rd: Integer;
Begin
 If Frm.Kind[I]=3 Then
  Frm.Val[I]:=IntStr(DictNext(ValInt(Frm.Opt[I],1),ValInt(Frm.Val[I],0),Dir))
 Else If Frm.Kind[I]=4 Then Begin
  Rd:=ValInt(Frm.Val[I],1)+Dir;
  If Rd>OptCount(Frm.Opt[I]) Then Rd:=1;
  If Rd<1 Then Rd:=OptCount(Frm.Opt[I]);
  Frm.Val[I]:=IntStr(Rd);
 End;
End;

{ libelle du bouton d'un choix : la valeur et une fleche }
Function FormBtnText(I: Integer): String;
Begin
 FormBtnText:=Copy(FormText(I),1,26)+' '+#16;
End;

{ fenetre du formulaire : OK, Annuler, boutons de choix ; Tab passe au
  controle suivant }
Function SfProc(H, Msg, Mp1, Mp2 : LongInt) : LongInt;
Var Hps, Id, Fl, Vk, F, I, K, N : LongInt; Rc : Array[0..3] Of LongInt;
    L : Array[0..15] Of LongInt;
Begin
 SfProc := 0;
 Case Msg Of
  WM_PAINT :
   Begin
    Hps := WinBeginPaint(H, 0, 0);
    Dummy := WinQueryWindowRect(H, LongInt(@Rc));
    Dummy := WinFillRect(Hps, LongInt(@Rc), CLR_PALEGRAY);
    Dummy := WinEndPaint(Hps);
   End;
  WM_COMMAND :
   Begin
    Id := PmLo(Mp1);
    If Id = ID_POK Then PmDone(1)
    Else If Id = ID_PCANCEL Then PmDone(2)
    Else If (Id > ID_SFLD) And (Id <= ID_SFLD + SfN) Then
    Begin
     I := Id - ID_SFLD;
     FormCycle(I, 1);
     Dummy := WinSetWindowText(SfH[I], OsZ(FormBtnText(I)));
    End;
   End;
  WM_CHAR :
   Begin
    Fl := PmLo(Mp1); Vk := PmHi(Mp2);
    If ((Fl And KC_KEYUP) = 0) And ((Fl And KC_VIRTUALKEY) <> 0) And
       ((Vk = VK_TAB) Or (Vk = VK_BACKTAB)) Then
    Begin
     N := 0;
     For I := 1 To SfN Do Begin L[N] := SfH[I]; Inc(N); End;
     L[N] := SfOk; Inc(N); L[N] := SfCan; Inc(N);
     F := WinQueryFocus(HWND_DESKTOP);
     K := 0;
     For I := 0 To N - 1 Do If L[I] = F Then K := I;
     If (Vk = VK_BACKTAB) Or ((Fl And KC_SHIFT) <> 0) Then K := (K + N - 1) Mod N
     Else K := (K + 1) Mod N;
     Dummy := WinSetFocus(HWND_DESKTOP, L[K]);
     SfProc := 1;
    End
    Else SfProc := PmDlgKey(H, Msg, Mp1, Mp2);
   End;
  WM_CLOSE : PmDone(2);
 Else
  SfProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
 End;
End;

{ liste : double clic ou Entree = premier bouton, Echap = aucun }
Procedure SlSync;
Var T, M : LongInt;
Begin
 M := SlN - SlRows; If M < 0 Then M := 0;
 T := WinSendMsg(SlLb, LM_QUERYTOPINDEX, 0, 0);
 If T < 0 Then T := 0;
 Dummy := WinSendMsg(SlSb, SBM_SETTHUMBSIZE, SlRows Or (SlN Shl 16), 0);
 Dummy := WinSendMsg(SlSb, SBM_SETSCROLLBAR, T, M Shl 16);
 Dummy := WinEnableWindow(SlSb, Ord(M > 0));
End;

Procedure SlEnd(V : LongInt);
Begin
 SlSel := WinSendMsg(SlLb, LM_QUERYSELECTION, -1, 0) + 1;
 PmDone(V);
End;

Function SlProc(H, Msg, Mp1, Mp2 : LongInt) : LongInt;
Var Hps, T, C, Fl, Vk, Id : LongInt; Rc : Array[0..3] Of LongInt;
Begin
 SlProc := 0;
 Case Msg Of
  WM_PAINT :
   Begin
    Hps := WinBeginPaint(H, 0, 0);
    Dummy := WinQueryWindowRect(H, LongInt(@Rc));
    Dummy := WinFillRect(Hps, LongInt(@Rc), CLR_PALEGRAY);
    Dummy := WinEndPaint(Hps);
   End;
  WM_CONTROL :
   If PmLo(Mp1) = ID_SLIST Then
   Begin
    If (PmHi(Mp1) = LN_ENTER) And Not SlView Then SlEnd(1)
    Else SlSync;
   End;
  WM_VSCROLL :
   Begin
    T := WinSendMsg(SlLb, LM_QUERYTOPINDEX, 0, 0);
    C := PmHi(Mp2);
    Case C Of
     SB_LINEUP : Dec(T);
     SB_LINEDOWN : Inc(T);
     SB_PAGEUP : T := T - (SlRows - 1);
     SB_PAGEDOWN : T := T + (SlRows - 1);
     SB_SLIDERTRACK, SB_SLIDERPOSITION : T := PmS16(Mp2);
    End;
    If T > SlN - SlRows Then T := SlN - SlRows;
    If T < 0 Then T := 0;
    Dummy := WinSendMsg(SlLb, LM_SETTOPINDEX, T, 0);
    SlSync;
   End;
  WM_COMMAND :
   Begin
    Id := PmLo(Mp1);
    If (Id > ID_SBTN) And (Id <= ID_SBTN + SlNB) Then SlEnd(Id - ID_SBTN);
   End;
  WM_CHAR :
   Begin
    Fl := PmLo(Mp1); Vk := PmHi(Mp2);
    SlProc := 1;
    If ((Fl And KC_KEYUP) = 0) And ((Fl And KC_VIRTUALKEY) <> 0) And
       ((Vk = VK_ENTER) Or (Vk = VK_NEWLINE)) Then SlEnd(1)
    Else If ((Fl And KC_KEYUP) = 0) And ((Fl And KC_VIRTUALKEY) <> 0) And
       (Vk = VK_ESC) Then SlEnd(SL_ESC)
    Else SlProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
   End;
  WM_CLOSE : SlEnd(SL_ESC);
 Else
  SlProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
 End;
End;

Procedure SrRegister;
Begin
 PmRegister;
 If SrClsDone Then Exit;
 SrClsDone := True;
 Dummy := WinRegisterClass(OsHab, OsZ('SRFORM'), LongInt(@SfProc), 0, 0);
 Dummy := WinRegisterClass(OsHab, OsZ('SRLIST'), LongInt(@SlProc), 0, 0);
End;

{ formulaire de PM : une ligne par champ (etiquette a gauche, controle a
  droite), boutons OK et Annuler en bas ; retour True si OK }
Function RunForm: Boolean;
Var W,H,I,Rd,FX,FW,Y,Top,R,St,L: LongInt; S: String;
Begin
 RunForm:=False;
 SrRegister;
 Rd:=0;
 For I:=1 To Frm.N Do If Length(Frm.Lbl[I])>Rd Then Rd:=Length(Frm.Lbl[I]);
 FW:=248;
 FX:=14+Rd*8+12;
 W:=FX+FW+14;
 If W<420 Then Begin W:=420;FX:=W-14-FW;End;
 If W>620 Then Begin W:=620;FX:=W-14-FW;End;
 Top:=10;
 If Frm.Info<>'' Then Top:=Top+22;
 H:=Top+Frm.N*28+50;
 SfFr:=PmOpenBox('SRFORM',Frm.Title,W,H,SfCl);
 If SfFr=0 Then Exit;
 SfN:=Frm.N;
 If Frm.Info<>'' Then Begin
  L:=WinCreateWindow(SfCl,WC_STATIC,OsZ(Copy(Frm.Info,1,(W-28) Div 8)),
    WS_VISIBLE Or SS_TEXT Or DT_VCENTER,14,H-10-20,W-28,20,SfCl,HWND_TOP,0,0,0);
  MxGray(L);
 End;
 For I:=1 To Frm.N Do Begin
  For R:=1 To Length(Frm.Lbl[I]) Do If Frm.Lbl[I][R]='&' Then Frm.Lbl[I][R]:='~';
  Y:=H-Top-I*28;
  L:=WinCreateWindow(SfCl,WC_STATIC,OsZ(Frm.Lbl[I]),WS_VISIBLE Or SS_TEXT Or
    DT_VCENTER,14,Y,FX-20,24,SfCl,HWND_TOP,0,0,0);
  MxGray(L);
  Case Frm.Kind[I] Of
   2: Begin
       SfH[I]:=WinCreateWindow(SfCl,WC_BUTTON,OsZ(''),WS_VISIBLE Or
         WS_TABSTOP Or BS_AUTOCHECKBOX,FX,Y,FW,24,SfCl,HWND_TOP,ID_SFLD+20+I,0,0);
       MxGray(SfH[I]);
       Dummy:=WinSendMsg(SfH[I],BM_SETCHECK,Ord(Frm.Val[I]='1'),0);
      End;
   3,4: SfH[I]:=WinCreateWindow(SfCl,WC_BUTTON,OsZ(FormBtnText(I)),WS_VISIBLE
       Or WS_TABSTOP Or BS_PUSHBUTTON,FX,Y,FW,24,SfCl,HWND_TOP,ID_SFLD+I,0,0);
   Else Begin
    SfH[I]:=WinCreateWindow(SfCl,WC_ENTRYFIELD,0,WS_VISIBLE Or WS_TABSTOP Or
      ES_AUTOSCROLL Or ES_MARGIN,FX+2,Y+2,FW-4,20,SfCl,HWND_TOP,ID_SFLD+40+I,0,0);
    L:=Frm.Len[I];If L<1 Then L:=70;
    Dummy:=WinSendMsg(SfH[I],EM_SETTEXTLIMIT,L,0);
    S:=Frm.Val[I];
    If Frm.Kind[I]=1 Then S:=TrimStr(S);
    Dummy:=WinSetWindowText(SfH[I],OsZ(S));
   End;
  End;
 End;
 St:=WS_VISIBLE Or WS_TABSTOP Or BS_PUSHBUTTON;
 SfOk:=WinCreateWindow(SfCl,WC_BUTTON,OsZ('OK'),St Or BS_DEFAULT,W-196,10,88,
   26,SfCl,HWND_TOP,ID_POK,0,0);
 SfCan:=WinCreateWindow(SfCl,WC_BUTTON,OsZ(T5('Annuler','Cancel','Abbrechen',
   'Cancelar','Annulla')),St,W-100,10,88,26,SfCl,HWND_TOP,ID_PCANCEL,0,0);
 MxBegin(SfFr);
 If Frm.N>0 Then R:=MxWait(SfH[1]) Else R:=MxWait(SfOk);
 If R=1 Then Begin
  For I:=1 To Frm.N Do
   Case Frm.Kind[I] Of
    0: Frm.Val[I]:=Copy(MxText(SfH[I]),1,70);
    1: Begin
        S:=MxText(SfH[I]);Frm.Val[I]:='';
        For L:=1 To Length(S) Do
         If S[L] In ['0'..'9','-'] Then Frm.Val[I]:=Frm.Val[I]+S[L];
       End;
    2: If WinSendMsg(SfH[I],BM_QUERYCHECK,0,0)<>0 Then Frm.Val[I]:='1'
       Else Frm.Val[I]:='0';
   End;
  RunForm:=True;
 End;
 MxEnd(SfFr);
 For I:=1 To Frm.N Do If Frm.Kind[I]=1 Then Frm.Val[I]:=TrimStr(Frm.Val[I]);
 Dirty:=True;
End;

Function InputBox(Const Title,Prompt: String; Var S: String; MaxL: Integer):
  Boolean;
{ boite de saisie de PM : champ de saisie, boutons OK et Annuler }
Begin
 InputBox:=PmInput(Title,Prompt,S,MaxL);
 Dirty:=True;
End;

{ ====================================================================== }
{ OS2-Zero : BOITE DE FICHIERS DE PRESENTATION MANAGER                    }
{ ====================================================================== }
{ Boite Ouvrir / Enregistrer sous, sur le modele de la boite de fichiers  }
{ standard d'OS/2 Warp :                                                  }
{  - Nom du fichier : champ de saisie (un nom, un chemin complet, une     }
{    unite "D:", un repertoire, ou un masque comme *.SRD) ;               }
{  - Type de fichier : liste deroulante (WC_COMBOBOX) des types, chacun   }
{    avec ses masques entre parentheses, separes par ";" ;                }
{  - Unite : liste deroulante des unites (DosQueryCurrentDisk) ;          }
{  - Repertoire : liste des sous-repertoires (".." remonte) ; double clic }
{    ou Entree pour y entrer ;                                            }
{  - Fichier : liste triee des fichiers du type choisi ; un clic copie le }
{    nom dans le champ, un double clic choisit le fichier ;               }
{  - le repertoire courant est affiche en entier sous le champ du nom ;   }
{  - boutons Ouvrir (ou Enregistrer), Annuler et Aide ; Tab et Maj+Tab    }
{    passent d'un controle a l'autre, Echap annule.                       }
{ En ouverture, un fichier qui n'existe pas est refuse ; en               }
{ enregistrement, le nom sans extension recoit celle du type choisi. Le   }
{ dernier repertoire visite est garde pour la boite suivante.            }

Const
 FD_MAXF = 400; FD_MAXD = 200; FD_MAXT = 8;
 ID_FDEF = 140; ID_FDTYPE = 141; ID_FDDRV = 142; ID_FDDIRS = 143;
 ID_FDFILES = 144; ID_FDHELP = 146;
 WC_COMBOBOX = $FFFF0002;
 CBN_LBSELECT = 3;

Function DosQueryCurrentDisk(PDisk, PLogical : LongInt) : LongInt; External 'DOSCALLS';

Type
 TFdName = String[79];

Var
 FdClsDone, FdSave, FdBusy : Boolean;
 FdFr, FdCl, FdEf, FdTy, FdDv, FdDl, FdFl, FdCur, FdOk, FdCan, FdHlp : LongInt;
 FdDir : String;                            { repertoire courant, finit par \ }
 FdMask : String;                           { masques du type, separes par ; }
 FdRes : String;
 FdTypes : String;
 FdNT, FdDrvN : Integer;
 FdFile : Array[0..FD_MAXF - 1] Of TFdName;
 FdSub : Array[0..FD_MAXD - 1] Of TFdName;
 FdNF, FdND : Integer;
 FdDrv : Array[0..25] Of Char;

{ masques d'un type : "Modeles SolderRun (*.SRD;*.DFD)" -> "*.SRD;*.DFD" }
Function FdTypeMask(T : String) : String;
Var A, B, K : Integer;
Begin
 A := 0; B := 0;
 For K := 1 To Length(T) Do
 Begin
  If T[K] = '(' Then A := K;
  If T[K] = ')' Then B := K;
 End;
 If (A > 0) And (B > A) Then FdTypeMask := Copy(T, A + 1, B - A - 1)
 Else FdTypeMask := '*.*';
End;

{ comparaison avec jokers * et ? (sans tenir compte de la casse) }
Function FdMatch(P, N : String) : Boolean;
Var I, J, SI, SJ : Integer;
Begin
 P := Upper(P); N := Upper(N);
 If P = '*.*' Then
 Begin
  FdMatch := True;
  Exit;
 End;
 I := 1; J := 1; SI := 0; SJ := 0;
 While J <= Length(N) Do
 Begin
  If (I <= Length(P)) And ((P[I] = '?') Or (P[I] = N[J])) Then
  Begin
   Inc(I); Inc(J);
  End
  Else If (I <= Length(P)) And (P[I] = '*') Then
  Begin
   SI := I; SJ := J; Inc(I);
  End
  Else If SI > 0 Then
  Begin
   I := SI + 1; Inc(SJ); J := SJ;
  End
  Else
  Begin
   FdMatch := False;
   Exit;
  End;
 End;
 While (I <= Length(P)) And (P[I] = '*') Do Inc(I);
 { "NOM.*" accepte aussi un nom sans extension }
 If (I + 1 = Length(P)) And (P[I] = '.') And (P[I + 1] = '*') Then I := I + 2;
 FdMatch := I > Length(P);
End;

Function FdMaskOk(N : String) : Boolean;
Var M, P : String; K : Integer;
Begin
 FdMaskOk := True;
 M := FdMask + ';';
 P := '';
 For K := 1 To Length(M) Do
  If M[K] = ';' Then
  Begin
   P := TrimStr(P);
   If (P <> '') And FdMatch(P, N) Then Exit;
   P := '';
  End
  Else P := P + M[K];
 FdMaskOk := False;
End;

{ premiere extension du type (pour l'enregistrement) : "" si joker }
Function FdDefExt : String;
Var S : String; K : Integer;
Begin
 S := FdMask;
 K := Pos(';', S);
 If K > 0 Then S := Copy(S, 1, K - 1);
 K := Pos('.', S);
 If K > 0 Then S := Copy(S, K + 1, 10) Else S := '';
 If (Pos('*', S) > 0) Or (Pos('?', S) > 0) Then S := '';
 FdDefExt := TrimStr(S);
End;

{ tri par insertion des noms FdFile[0..N-1] ou FdSub[A..N-1] }
Procedure FdSortFiles;
Var I, J : Integer; T : TFdName;
Begin
 For I := 1 To FdNF - 1 Do
 Begin
  T := FdFile[I]; J := I - 1;
  While (J >= 0) And (Upper(FdFile[J]) > Upper(T)) Do
  Begin
   FdFile[J + 1] := FdFile[J]; Dec(J);
  End;
  FdFile[J + 1] := T;
 End;
End;

Procedure FdSortDirs(A : Integer);
Var I, J : Integer; T : TFdName;
Begin
 For I := A + 1 To FdND - 1 Do
 Begin
  T := FdSub[I]; J := I - 1;
  While (J >= A) And (Upper(FdSub[J]) > Upper(T)) Do
  Begin
   FdSub[J + 1] := FdSub[J]; Dec(J);
  End;
  FdSub[J + 1] := T;
 End;
End;

{ relit le repertoire FdDir : sous-repertoires et fichiers du type }
Procedure FdFill;
Var SR : SearchRec; N : String; I : Integer;
Begin
 FdBusy := True;
 FdNF := 0; FdND := 0;
 If Length(FdDir) > 3 Then
 Begin
  FdSub[0] := '..'; FdND := 1;
 End;
 FindFirst(FdDir + '*.*', AnyFile, SR);
 While DosError = 0 Do
 Begin
  N := SR.Name;
  If (N <> '.') And (N <> '..') And (N <> '') Then
  Begin
   If (SR.Attr And Directory) <> 0 Then
   Begin
    If FdND < FD_MAXD Then
    Begin
     FdSub[FdND] := Copy(N, 1, 79); Inc(FdND);
    End;
   End
   Else If ((SR.Attr And VolumeID) = 0) And FdMaskOk(N) And (FdNF < FD_MAXF) Then
   Begin
    FdFile[FdNF] := Copy(N, 1, 79); Inc(FdNF);
   End;
  End;
  FindNext(SR);
 End;
 FindClose(SR);
 If Length(FdDir) > 3 Then FdSortDirs(1) Else FdSortDirs(0);
 FdSortFiles;
 Dummy := WinSendMsg(FdDl, LM_DELETEALL, 0, 0);
 For I := 0 To FdND - 1 Do Dummy := WinSendMsg(FdDl, LM_INSERTITEM, -1, OsZ(FdSub[I]));
 Dummy := WinSendMsg(FdFl, LM_DELETEALL, 0, 0);
 For I := 0 To FdNF - 1 Do Dummy := WinSendMsg(FdFl, LM_INSERTITEM, -1, OsZ(FdFile[I]));
 Dummy := WinSetWindowText(FdCur, OsZ(Copy(T5('R@epertoire courant : ', 'Current directory: ',
   'Aktuelles Verzeichnis: ', 'Directorio actual: ', 'Cartella corrente: ') + FdDir, 1, 72)));
 { unite courante dans sa liste }
 For I := 0 To FdDrvN - 1 Do
  If UpCase(FdDir[1]) = FdDrv[I] Then Dummy := WinSendMsg(FdDv, LM_SELECTITEM, I, 1);
 FdBusy := False;
End;

{ un repertoire est-il lisible ? (unite sans support, repertoire absent) }
Function FdDirOk(D : String) : Boolean;
Var SR : SearchRec;
Begin
 FindFirst(D + '*.*', AnyFile, SR);
 FdDirOk := (DosError = 0) Or (DosError = 18);
 FindClose(SR);
End;

Procedure FdGo(D : String);
Begin
 If (D <> '') And (D[Length(D)] <> '\') Then D := D + '\';
 If FdDirOk(D) Then FdDir := D
 Else Msg(T5('Impossible de lire ', 'Cannot read ', 'Kann nicht lesen: ',
   'No se puede leer ', 'Impossibile leggere ') + D);
 FdFill;
End;

Procedure FdEnter(D : String);
Var K : Integer;
Begin
 If D = '..' Then
 Begin
  K := Length(FdDir) - 1;
  While (K > 0) And (FdDir[K] <> '\') Do Dec(K);
  If K > 0 Then FdGo(Copy(FdDir, 1, K));
 End
 Else FdGo(FdDir + D + '\');
End;

{ choix du nom S : True si la boite est finie (nom complet dans FdRes) }
Function FdChoose(S : String) : Boolean;
Var SR : SearchRec; E : String;
Begin
 FdChoose := False;
 S := TrimStr(S);
 If S = '' Then Exit;
 If (Pos('*', S) > 0) Or (Pos('?', S) > 0) Then
 Begin
  FdMask := S;
  FdFill;
  Exit;
 End;
 If S = '..' Then
 Begin
  FdEnter('..');
  Exit;
 End;
 If (Length(S) = 2) And (S[2] = ':') Then S := S + '\';
 If (Pos(':', S) = 0) And (S[1] <> '\') Then S := FdDir + S
 Else If S[1] = '\' Then S := Copy(FdDir, 1, 2) + S;
 If S[Length(S)] = '\' Then
 Begin
  FdGo(S);
  Exit;
 End;
 FindFirst(S, Directory, SR);
 If (DosError = 0) And ((SR.Attr And Directory) <> 0) Then
 Begin
  FindClose(SR);
  FdGo(S + '\');
  Exit;
 End;
 FindClose(SR);
 E := FdDefExt;
 If FdSave Then
 Begin
  If (E <> '') And Not HasExt(S) Then S := S + '.' + E;
 End
 Else If Not FileExists(S) Then
 Begin
  If (Not HasExt(S)) And (E <> '') And FileExists(S + '.' + E) Then S := S + '.' + E
  Else
  Begin
   Msg(T5('Fichier introuvable : ', 'File not found: ', 'Datei nicht gefunden: ',
     'Archivo no encontrado: ', 'File non trovato: ') + S);
   Exit;
  End;
 End;
 FdRes := S;
 FdChoose := True;
End;

{ nouveau type choisi : masques, et en enregistrement l'extension du nom }
Procedure FdTypeSel;
Var I : LongInt; S : String;
Begin
 I := WinSendMsg(FdTy, LM_QUERYSELECTION, -1, 0);
 If (I < 0) Or (I >= FdNT) Then Exit;
 FdMask := FdTypeMask(OptItem(FdTypes, I + 1));
 If FdSave Then
 Begin
  S := TrimStr(MxText(FdEf));
  If (S <> '') And (FdDefExt <> '') And (Pos('*', S) = 0) Then
   Dummy := WinSetWindowText(FdEf, OsZ(ChangeExt(S, FdDefExt)));
 End;
 FdFill;
End;

Procedure FdHelp;
Begin
 Msg(T5('Tapez un nom de fichier ou choisissez-le dans la liste Fichier. '+
   'Double-cliquez sur un r@epertoire pour y entrer (.. remonte). '+
   'Type de fichier filtre la liste ; un masque comme *.SRD tap@e dans le '+
   'champ du nom la filtre aussi.',
   'Type a file name or pick it in the File list. Double-click a directory '+
   'to enter it (.. goes up). File type filters the list; a mask such as '+
   '*.SRD typed in the name field filters it too.',
   'Dateinamen eingeben oder in der Dateiliste w@1hlen. Doppelklick auf ein '+
   'Verzeichnis @2ffnet es (.. geht nach oben). Dateityp filtert die Liste.',
   'Escriba un nombre de archivo o el@jjalo en la lista. Doble clic en un '+
   'directorio para entrar (.. sube). Tipo de archivo filtra la lista.',
   'Digitare un nome di file o sceglierlo nell''elenco. Doppio clic su una '+
   'cartella per entrarvi (.. risale). Tipo di file filtra l''elenco.'));
End;

Function FdProc(H, Msg, Mp1, Mp2 : LongInt) : LongInt;
Var Hps, I, Id, Code, Fl, Vk, F, K, N : LongInt; Rc : Array[0..3] Of LongInt;
    L : Array[0..9] Of LongInt;
Begin
 FdProc := 0;
 Case Msg Of
  WM_PAINT :
   Begin
    Hps := WinBeginPaint(H, 0, 0);
    Dummy := WinQueryWindowRect(H, LongInt(@Rc));
    Dummy := WinFillRect(Hps, LongInt(@Rc), CLR_PALEGRAY);
    Dummy := WinEndPaint(Hps);
   End;
  WM_CONTROL :
   If Not FdBusy Then
   Begin
    Id := PmLo(Mp1); Code := PmHi(Mp1);
    If (Id = ID_FDTYPE) And (Code = CBN_LBSELECT) Then FdTypeSel
    Else If (Id = ID_FDDRV) And (Code = CBN_LBSELECT) Then
    Begin
     I := WinSendMsg(FdDv, LM_QUERYSELECTION, -1, 0);
     If (I >= 0) And (I < FdDrvN) Then
      If FdDrv[I] <> UpCase(FdDir[1]) Then FdGo(FdDrv[I] + ':\');
    End
    Else If (Id = ID_FDDIRS) And (Code = LN_ENTER) Then
    Begin
     I := WinSendMsg(FdDl, LM_QUERYSELECTION, -1, 0);
     If (I >= 0) And (I < FdND) Then FdEnter(FdSub[I]);
    End
    Else If (Id = ID_FDFILES) And ((Code = LN_SELECT) Or (Code = LN_ENTER)) Then
    Begin
     I := WinSendMsg(FdFl, LM_QUERYSELECTION, -1, 0);
     If (I >= 0) And (I < FdNF) Then
     Begin
      Dummy := WinSetWindowText(FdEf, OsZ(FdFile[I]));
      If Code = LN_ENTER Then
       If FdChoose(FdFile[I]) Then PmDone(1);
     End;
    End;
   End;
  WM_COMMAND :
   Begin
    Id := PmLo(Mp1);
    If Id = ID_POK Then
    Begin
     If FdChoose(MxText(FdEf)) Then PmDone(1);
    End
    Else If Id = ID_PCANCEL Then PmDone(2)
    Else If Id = ID_FDHELP Then FdHelp;
   End;
  WM_CHAR :
   Begin
    Fl := PmLo(Mp1); Vk := PmHi(Mp2);
    FdProc := 1;
    If ((Fl And KC_KEYUP) = 0) And ((Fl And KC_VIRTUALKEY) <> 0) And
       ((Vk = VK_TAB) Or (Vk = VK_BACKTAB)) Then
    Begin
     L[0] := FdEf; L[1] := FdTy; L[2] := FdDv; L[3] := FdDl; L[4] := FdFl;
     L[5] := FdOk; L[6] := FdCan; L[7] := FdHlp; N := 8;
     F := WinQueryFocus(HWND_DESKTOP);
     K := 0;
     For I := 0 To N - 1 Do If L[I] = F Then K := I;
     If (Vk = VK_BACKTAB) Or ((Fl And KC_SHIFT) <> 0) Then K := (K + N - 1) Mod N
     Else K := (K + 1) Mod N;
     Dummy := WinSetFocus(HWND_DESKTOP, L[K]);
    End
    Else If ((Fl And KC_KEYUP) = 0) And ((Fl And KC_VIRTUALKEY) <> 0) And
       ((Vk = VK_ENTER) Or (Vk = VK_NEWLINE)) Then
    Begin
     F := WinQueryFocus(HWND_DESKTOP);
     If F = FdCan Then PmDone(2)
     Else If F = FdHlp Then FdHelp
     Else If F = FdDl Then
     Begin
      I := WinSendMsg(FdDl, LM_QUERYSELECTION, -1, 0);
      If (I >= 0) And (I < FdND) Then FdEnter(FdSub[I]);
     End
     Else If FdChoose(MxText(FdEf)) Then PmDone(1);
    End
    Else If ((Fl And KC_KEYUP) = 0) And ((Fl And KC_VIRTUALKEY) <> 0) And (Vk = VK_ESC) Then
     PmDone(2)
    Else FdProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
   End;
  WM_CLOSE : PmDone(2);
 Else
  FdProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
 End;
End;

Function FdLabel(X, Y, W : LongInt; S : String) : LongInt;
Var L : LongInt;
Begin
 L := WinCreateWindow(FdCl, WC_STATIC, OsZ(S), WS_VISIBLE Or SS_TEXT Or DT_VCENTER,
   X, Y, W, 18, FdCl, HWND_TOP, 0, 0, 0);
 MxGray(L);
 FdLabel := L;
End;

{ boite de fichiers : Types = "Libelle (*.A;*.B)|Libelle (*.C)|..." deja
  traduits ; FN : nom propose, puis nom complet choisi }
Function FileDlg(Title, Types : String; Save : Boolean; Var FN : String) : Boolean;
Var W, H, I, K, LW, D, Map, St : LongInt; S, B : String;
Begin
 FileDlg := False;
 SrRegister;
 If Not FdClsDone Then
 Begin
  FdClsDone := True;
  Dummy := WinRegisterClass(OsHab, OsZ('SRFILEDLG'), LongInt(@FdProc), 0, 0);
 End;
 { repertoire de depart : celui du nom propose, sinon le dernier visite,
   sinon le repertoire courant }
 S := TrimStr(FN);
 K := Length(S);
 While (K > 0) And (S[K] <> '\') Do Dec(K);
 If (K > 0) And (Pos(':', S) = 2) Then
 Begin
  FdDir := Copy(S, 1, K);
  Delete(S, 1, K);
 End;
 If FdDir <> '' Then
  If Not FdDirOk(FdDir) Then FdDir := '';
 If FdDir = '' Then
 Begin
  GetDir(0, FdDir);
  If (FdDir = '') Or (FdDir[Length(FdDir)] <> '\') Then FdDir := FdDir + '\';
 End;
 FdTypes := Types;
 FdNT := OptCount(Types);
 If FdNT > FD_MAXT Then FdNT := FD_MAXT;
 FdMask := FdTypeMask(OptItem(Types, 1));
 FdSave := Save;
 FdBusy := True;
 W := 600; H := 372; LW := 220;
 FdFr := PmOpenBox('SRFILEDLG', Title, W, H, FdCl);
 If FdFr = 0 Then Exit;
 { Nom du fichier / Type de fichier }
 Dummy := FdLabel(10, H - 26, 300, T5('Nom du fichier :', 'File name:', 'Dateiname:',
   'Nombre del archivo:', 'Nome del file:'));
 FdEf := WinCreateWindow(FdCl, WC_ENTRYFIELD, 0, WS_VISIBLE Or WS_TABSTOP Or ES_AUTOSCROLL Or ES_MARGIN,
   12, H - 50, 296, 20, FdCl, HWND_TOP, ID_FDEF, 0, 0);
 Dummy := WinSendMsg(FdEf, EM_SETTEXTLIMIT, 250, 0);
 Dummy := FdLabel(324, H - 26, W - 334, T5('Type de fichier :', 'File type:', 'Dateityp:',
   'Tipo de archivo:', 'Tipo di file:'));
 FdTy := WinCreateWindow(FdCl, WC_COMBOBOX, 0, WS_VISIBLE Or WS_TABSTOP Or 4,
   324, H - 51, W - 334, 22, FdCl, HWND_TOP, ID_FDTYPE, 0, 0);
 For I := 1 To FdNT Do Dummy := WinSendMsg(FdTy, LM_INSERTITEM, -1, OsZ(OptItem(Types, I)));
 Dummy := WinSendMsg(FdTy, LM_SELECTITEM, 0, 1);
 { repertoire courant }
 FdCur := FdLabel(10, H - 78, W - 20, '');
 { Unite }
 Dummy := FdLabel(10, H - 102, LW, T5('Unit@e :', 'Drive:', 'Laufwerk:', 'Unidad:', 'Unit@a:'));
 FdDv := WinCreateWindow(FdCl, WC_COMBOBOX, 0, WS_VISIBLE Or WS_TABSTOP Or 4,
   12, H - 127, LW - 2, 22, FdCl, HWND_TOP, ID_FDDRV, 0, 0);
 D := 0; Map := 0;
 Dummy := DosQueryCurrentDisk(LongInt(@D), LongInt(@Map));
 If Map = 0 Then Map := 4;
 FdDrvN := 0;
 For I := 0 To 25 Do
  If ((Map Shr I) And 1) <> 0 Then
  Begin
   FdDrv[FdDrvN] := Chr(65 + I);
   Inc(FdDrvN);
   Dummy := WinSendMsg(FdDv, LM_INSERTITEM, -1, OsZ(Chr(65 + I) + ':'));
  End;
 { Repertoire / Fichier }
 Dummy := FdLabel(10, H - 154, LW, T5('R@epertoire :', 'Directory:', 'Verzeichnis:',
   'Directorio:', 'Cartella:'));
 FdDl := WinCreateWindow(FdCl, WC_LISTBOX, 0, WS_VISIBLE Or WS_TABSTOP,
   12, 48, LW - 2, H - 156 - 48, FdCl, HWND_TOP, ID_FDDIRS, 0, 0);
 Dummy := FdLabel(LW + 22, H - 102, W - LW - 32, T5('Fichier :', 'File:', 'Datei:',
   'Archivo:', 'File:'));
 FdFl := WinCreateWindow(FdCl, WC_LISTBOX, 0, WS_VISIBLE Or WS_TABSTOP,
   LW + 22, 48, W - LW - 34, H - 104 - 48, FdCl, HWND_TOP, ID_FDFILES, 0, 0);
 { boutons }
 If Save Then B := T5('Enregistrer', 'Save', 'Speichern', 'Guardar', 'Salva')
 Else B := T5('Ouvrir', 'Open', '@5ffnen', 'Abrir', 'Apri');
 St := WS_VISIBLE Or WS_TABSTOP Or BS_PUSHBUTTON;
 FdOk := WinCreateWindow(FdCl, WC_BUTTON, OsZ(B), St Or BS_DEFAULT,
   12, 10, 104, 26, FdCl, HWND_TOP, ID_POK, 0, 0);
 FdCan := WinCreateWindow(FdCl, WC_BUTTON, OsZ(T5('Annuler', 'Cancel', 'Abbrechen',
   'Cancelar', 'Annulla')), St, 124, 10, 104, 26, FdCl, HWND_TOP, ID_PCANCEL, 0, 0);
 FdHlp := WinCreateWindow(FdCl, WC_BUTTON, OsZ(T5('Aide', 'Help', 'Hilfe', 'Ayuda',
   'Aiuto')), St, 236, 10, 104, 26, FdCl, HWND_TOP, ID_FDHELP, 0, 0);
 FdFill;
 Dummy := WinSetWindowText(FdEf, OsZ(S));
 Dummy := WinSendMsg(FdEf, EM_SETSEL, Length(S) Shl 16, 0);
 FdRes := '';
 If PmModal(FdFr, FdEf, 0) = 1 Then
  If FdRes <> '' Then
  Begin
   FN := FdRes;
   FileDlg := True;
  End;
 Dirty := True;
End;

{ types de fichiers des boites de SolderRun }
Function FtModel : String;
Begin
 FtModel := T5('Mod@gles SolderRun (*.SRD;*.DFD)|SolderRun (*.SRD)|Diagrammes DFD (*.DFD)|'+
   'Tous les fichiers (*.*)',
   'SolderRun models (*.SRD;*.DFD)|SolderRun (*.SRD)|DFD diagrams (*.DFD)|All files (*.*)',
   'SolderRun-Modelle (*.SRD;*.DFD)|SolderRun (*.SRD)|DFD-Diagramme (*.DFD)|Alle Dateien (*.*)',
   'Modelos SolderRun (*.SRD;*.DFD)|SolderRun (*.SRD)|Diagramas DFD (*.DFD)|'+
   'Todos los archivos (*.*)',
   'Modelli SolderRun (*.SRD;*.DFD)|SolderRun (*.SRD)|Diagrammi DFD (*.DFD)|Tutti i file (*.*)');
End;

{ un type et "Tous les fichiers" }
Function FtOne(Lbl, Ext : String) : String;
Begin
 FtOne := Lbl + ' (*.' + Ext + ')|' + T5('Tous les fichiers (*.*)', 'All files (*.*)',
   'Alle Dateien (*.*)', 'Todos los archivos (*.*)', 'Tutti i file (*.*)');
End;

{ ---- liste a choisir / visionneuse de texte ---- }

Var
 LRef  : Array[1..MAXTL] Of Integer;
 LNoSel: Boolean;
 LWide : Integer;

{ Items dans TL^[1..TLN] ; retour : numero du bouton (0 = Echap) ;
  liste de PM et ses boutons ; LNoSel : texte a lire (rapport) }
Function ListBox(Const Title,Btns: String; Var Sel: Integer): Integer;
Var W,H,I,NB,BW,R,Rows,St: LongInt; Lb: String;
Begin
 ListBox:=0;
 SrRegister;
 NB:=OptCount(Btns);
 If NB>6 Then NB:=6;
 If LWide=0 Then W:=440 Else W:=LWide;
 If W>616 Then W:=616;
 Rows:=TLN;If Rows<8 Then Rows:=8;If Rows>18 Then Rows:=18;
 SlN:=TLN;SlRows:=Rows;SlNB:=NB;SlView:=LNoSel;SlSel:=0;
 H:=Rows*16+4+56;
 SlFr:=PmOpenBox('SRLIST',Title,W,H,SlCl);
 If SlFr=0 Then Exit;
 SlLb:=WinCreateWindow(SlCl,WC_LISTBOX,0,WS_VISIBLE Or WS_TABSTOP,
   10,46,W-36,Rows*16+4,SlCl,HWND_TOP,ID_SLIST,0,0);
 SlSb:=WinCreateWindow(SlCl,WC_SCROLLBAR,0,WS_VISIBLE Or SBS_VERT,
   W-26,46,16,Rows*16+4,SlCl,HWND_TOP,ID_SLSB,0,0);
 BW:=(W-20-(NB-1)*6) Div NB;If BW>110 Then BW:=110;
 For I:=1 To NB Do Begin
  Lb:=OptItem(Btns,I);
  For R:=1 To Length(Lb) Do If Lb[R]='&' Then Lb[R]:='~';
  St:=WS_VISIBLE Or WS_TABSTOP Or BS_PUSHBUTTON;
  If I=1 Then St:=St Or BS_DEFAULT;
  Dummy:=WinCreateWindow(SlCl,WC_BUTTON,OsZ(Lb),St,10+(I-1)*(BW+6),10,BW,26,
    SlCl,HWND_TOP,ID_SBTN+I,0,0);
 End;
 For I:=1 To TLN Do Dummy:=WinSendMsg(SlLb,LM_INSERTITEM,-1,OsZ(TL^[I]));
 If (Sel<1) Or (Sel>TLN) Then Sel:=1;
 If (TLN>0) And Not LNoSel Then Begin
  Dummy:=WinSendMsg(SlLb,LM_SELECTITEM,Sel-1,1);
  If Sel>Rows Then Dummy:=WinSendMsg(SlLb,LM_SETTOPINDEX,Sel-Rows,0);
 End;
 SlSync;
 R:=PmModal(SlFr,SlLb,0);
 If (R<1) Or (R>NB) Then R:=0;
 If (R>0) And (SlSel>0) And Not LNoSel Then Sel:=SlSel;
 ListBox:=R;
 Dirty:=True;
End;

Procedure TLClear;
Begin
 TLN:=0;
End;

Procedure TLAdd(Const S: String);
Begin
 If TLN<MAXTL Then Begin Inc(TLN);TL^[TLN]:=Copy(S,1,78);LRef[TLN]:=0;End;
End;

Procedure SaveTextLines(Const FN: String);
Var F: Text; I: Integer;
Begin
 {$I-}
 Assign(F,FN);Rewrite(F);
 {$I+}
 If IOResult<>0 Then Begin
  Msg(T5('Impossible d''@ecrire le fichier.','Cannot write the file.',
     'Datei kann nicht geschrieben werden.','No se puede escribir el archivo.',
     'Impossibile scrivere il file.'));
  Exit;
 End;
 For I:=1 To TLN Do WriteLn(F,TL^[I]);
 Close(F);
End;

Procedure ShowText(Const Title: String);
Var Sel,R: Integer; FN: String;
Begin
 Sel:=1;LNoSel:=True;LWide:=600;
 Repeat
  R:=ListBox(Title,T5('Enregistrer...|Fermer','Save...|Close',
    'Speichern...|Schlie@7en',
     'Guardar...|Cerrar','Salva...|Chiudi'),Sel);
  If R=1 Then Begin
   FN:='RAPPORT.TXT';
   If FileDlg(T5('Enregistrer le texte','Save text','Text speichern',
     'Guardar texto','Salva testo'),FtOne(T5('Fichiers texte','Text files','Textdateien','Archivos de texto','File di testo'),'TXT'),True,FN) Then Begin
    SaveTextLines(FN);
    R:=2;
   End;
  End;
 Until R<>1;
 LNoSel:=False;LWide:=0;
End;

{ ====================================================================== }
{                      MENUS DEROULANTS (SIMPLY.PAS)                     }
{ ====================================================================== }

Procedure DoCmd(Cm: Integer); Forward;

Var
 MT    : Array[1..NMTOT] Of String[28];
 MLb   : Array[1..NMTOT,1..MAXITEM] Of String[60];
 MCm   : Array[1..NMTOT,1..MAXITEM] Of Integer;
 MCnt  : Array[1..NMTOT] Of Integer;
 MRX1,MRY1,MRX2,MRY2 : Array[1..NMTOT] Of Integer;

Procedure MAdd(M: Integer; Const Lb: String; Cm: Integer);
Begin
 Inc(MCnt[M]);
 MLb[M,MCnt[M]]:=Lb;
 MCm[M,MCnt[M]]:=Cm;
End;

Function FileTitle: String;
Begin
 If FileN='' Then FileTitle:=T5('SansTitre','Untitled','Unbenannt','SinTitulo',
   'SenzaTitolo')+IntStr(CurDoc)
 Else FileTitle:=ShortName(FileN);
End;

Function WinTitle(W: Integer): String;
Var P,Old: Integer; T: String;
Begin
 Old:=CurDoc;
 SelectDoc(Wn[W].Doc);
 T:=DiagTitle(Wn[W].Diag);
 P:=FindEl(Mdl^.Dg[Wn[W].Diag].Parent);
 If P>0 Then T:=Mdl^.El[P].Num;
 WinTitle:='('+IntStr(Wn[W].Doc)+') '+FileTitle+' - '+T;
 SelectDoc(Old);
End;

Procedure BuildWindowMenu;
Var I,K: Integer;
Begin
 MCnt[7]:=0;
 MAdd(7,T5('Cascade','Cascade','@6berlappend','Cascada','Sovrapponi'),
   cmCascade);
 MAdd(7,T5('Mosa@yque horizontale','Tile Horizontally','Horizontal anordnen',
   'Mosaico horizontal','Affianca orizzontalmente'),cmTileH);
 MAdd(7,T5('Mosa@yque verticale','Tile Vertically','Vertikal anordnen',
   'Mosaico vertical','Affianca verticalmente'),cmTileV);
 MAdd(7,T5('Fermer tout','Close All','Alle schlie@7en','Cerrar todo',
   'Chiudi tutto'),cmCloseAll);
 MAdd(7,T5('R@eorganiser ic@ones','Arrange Icons','Symbole anordnen',
   'Organizar iconos','Disponi icone'),cmArrange);
 If WCnt>0 Then MAdd(7,'-',0);
 K:=0;
 For I:=1 To WCnt Do Begin
  Inc(K);
  MAdd(7,IntStr(K)+' '+WinTitle(WZo[I]),cmWin1+WZo[I]);
 End;
End;

{ ---- fichiers recents (SR.INI) ---- }

Var
 Recent  : Array[1..4] Of String[79];
 NRecent : Integer;

Procedure SaveIni;
Var F: Text; I: Integer;
Begin
 {$I-}
 Assign(F,'SR.INI');Rewrite(F);
 {$I+}
 If IOResult<>0 Then Exit;
 For I:=1 To NRecent Do WriteLn(F,Recent[I]);
 Close(F);
End;

Procedure LoadIni;
Var F: Text; S: String;
Begin
 NRecent:=0;
 If Not FileExists('SR.INI') Then Exit;
 {$I-}
 Assign(F,'SR.INI');Reset(F);
 {$I+}
 If IOResult<>0 Then Exit;
 While (Not Eof(F)) And (NRecent<4) Do Begin
  ReadLn(F,S);
  If (S<>'') And FileExists(S) Then Begin Inc(NRecent);Recent[NRecent]:=S;End;
 End;
 Close(F);
End;

Procedure AddRecent(Const FN: String);
Var I,K: Integer; S: String[79];
Begin
 S:=FN;
 K:=0;
 For I:=1 To NRecent Do If Recent[I]=S Then K:=I;
 If K=0 Then Begin
  If NRecent<4 Then Inc(NRecent);
  K:=NRecent;
 End;
 For I:=K DownTo 2 Do Recent[I]:=Recent[I-1];
 Recent[1]:=S;
 SaveIni;
End;

Procedure BuildFileMenu;
Var I,P: Integer; S: String;
Begin
 MCnt[1]:=0;
 MAdd(1,T5('Nouveau|Ctrl+N','New|Ctrl+N','Neu|Strg+N','Nuevo|Ctrl+N',
   'Nuovo|Ctrl+N'),cmNew);
 MAdd(1,T5('Ouvrir...|Ctrl+O','Open...|Ctrl+O','@5ffnen...|Strg+O',
   'Abrir...|Ctrl+O','Apri...|Ctrl+O'),cmOpen);
 MAdd(1,T5('Fermer|Ctrl+F4','Close|Ctrl+F4','Schlie@7en|Strg+F4',
   'Cerrar|Ctrl+F4','Chiudi|Ctrl+F4'),cmClose);
 MAdd(1,'-',0);
 MAdd(1,T5('Enregistrer|Ctrl+S','Save|Ctrl+S','Speichern|Strg+S',
   'Guardar|Ctrl+S','Salva|Ctrl+S'),cmSave);
 MAdd(1,T5('Enregistrer sous...','Save As...','Speichern unter...',
   'Guardar como...','Salva con nome...'),cmSaveAs);
 MAdd(1,T5('Mots de passe...','Passwords...','Passw@2rter...','Contrase@nas...',
   'Password...'),cmPass);
 MAdd(1,'-',0);
 MAdd(1,T5('Importer-Exporter...','Import-Export...','Import-Export...',
   'Importar-Exportar...','Importa-Esporta...'),cmImpExp);
 MAdd(1,T5('Rapport...','Report...','Bericht...','Informe...','Rapporto...'),
   cmReport);
 MAdd(1,'-',0);
 MAdd(1,T5('Mise en page...','Page Setup...','Seite einrichten...',
   'Configurar p@rgina...','Imposta pagina...'),cmPageSetup);
 MAdd(1,T5('Imprimer...|Ctrl+P','Print...|Ctrl+P','Drucken...|Strg+P',
   'Imprimir...|Ctrl+P','Stampa...|Ctrl+P'),cmPrint);
 MAdd(1,'-',0);
 If NRecent>0 Then Begin
  For I:=1 To NRecent Do Begin
   S:=Recent[I];
   P:=Length(S);
   While (P>0) And (S[P]<>'/') And (S[P]<>'\') Do Dec(P);
   MAdd(1,IntStr(I)+' '+Copy(S,P+1,40),cmRecent1+I-1);
  End;
  MAdd(1,'-',0);
 End;
 MAdd(1,T5('Quitter','Exit','Beenden','Salir','Esci'),cmExit);
End;

Procedure BuildMenus;
Begin
 FillChar(MCnt,SizeOf(MCnt),0);
 MT[1]:=T5('&Fichier','&File','&Datei','&Archivo','&File');
 MT[2]:=T5('&Edition','&Edit','&Bearbeiten','&Edici@pn','&Modifica');
 MT[3]:=T5('&Affichage','&Display','&Anzeige','&Ver','&Visualizza');
 MT[4]:=T5('&Mod@gle','&Model','&Modell','&Modelo','Mo&dello');
 MT[5]:=T5('&Projet','&Project','&Projekt','&Proyecto','&Progetto');
 MT[6]:=T5('&Outils','&Tools','&Werkzeuge','&Herramientas','S&trumenti');
 MT[7]:=T5('Fe&n@etre','&Window','&Fenster','Ven&tana','Fi&nestra');
 MT[8]:=T5('Ai&de','&Help','&Hilfe','A&yuda','&Aiuto');
 BuildFileMenu;
 { Edition }
 MAdd(2,T5('Annuler|Ctrl+Z','Undo|Ctrl+Z','R@3ckg@1ngig|Strg+Z',
   'Deshacer|Ctrl+Z','Annulla|Ctrl+Z'),cmUndo);
 MAdd(2,T5('R@etablir|Ctrl+Y','Redo|Ctrl+Y','Wiederholen|Strg+Y',
   'Rehacer|Ctrl+Y','Ripeti|Ctrl+Y'),cmRedo);
 MAdd(2,'-',0);
 MAdd(2,T5('Couper|Ctrl+X','Cut|Ctrl+X','Ausschneiden|Strg+X','Cortar|Ctrl+X',
   'Taglia|Ctrl+X'),cmCut);
 MAdd(2,T5('Copier|Ctrl+C','Copy|Ctrl+C','Kopieren|Strg+C','Copiar|Ctrl+C',
   'Copia|Ctrl+C'),cmCopy);
 MAdd(2,T5('Coller|Ctrl+V','Paste|Ctrl+V','Einf@3gen|Strg+V','Pegar|Ctrl+V',
   'Incolla|Ctrl+V'),cmPaste);
 MAdd(2,T5('Effacer|Suppr','Clear|Del','L@2schen|Entf','Borrar|Supr',
   'Cancella|Canc'),cmClear);
 MAdd(2,T5('Dupliquer|Ctrl+D','Duplicate|Ctrl+D','Duplizieren|Strg+D',
   'Duplicar|Ctrl+D','Duplica|Ctrl+D'),cmDup);
 MAdd(2,'-',0);
 MAdd(2,T5('S@electionner tout|Ctrl+A','Select All|Ctrl+A',
   'Alles ausw@1hlen|Strg+A','Seleccionar todo|Ctrl+A',
   'Seleziona tutto|Ctrl+A'),cmSelAll);
 MAdd(2,T5('S@electionner...|Ctrl+L','Select...|Ctrl+L','Ausw@1hlen...|Strg+L',
   'Seleccionar...|Ctrl+L','Seleziona...|Ctrl+L'),cmSelect);
 MAdd(2,T5('Atteindre la page...|Ctrl+G','Go to Page...|Ctrl+G',
   'Gehe zu Seite...|Strg+G','Ir a p@rgina...|Ctrl+G','Vai a pagina...|Ctrl+G'),
   cmGoto);
 { Affichage }
 MAdd(3,T5('Palettes...','Palettes...','Paletten...','Paletas...',
   'Tavolozze...'),cmPalettes);
 MAdd(3,'-',0);
 MAdd(3,T5('Tendre les flux|Ctrl+T','Straighten Flows|Ctrl+T',
   'Fl@3sse begradigen|Strg+T','Enderezar flujos|Ctrl+T',
   'Raddrizza flussi|Ctrl+T'),cmStraight);
 MAdd(3,T5('Changer la direction des flux|Ctrl+U',
   'Change Flow Direction|Ctrl+U','Flussrichtung @1ndern|Strg+U',
   'Cambiar sentido|Ctrl+U','Cambia direzione|Ctrl+U'),cmChgDir);
 MAdd(3,T5('Libell@es et qualificatifs','Labels and Qualifiers',
   'Beschriftungen und Qualifizierer','Etiquetas y calificadores',
   'Etichette e qualificatori'),1009);
 MAdd(3,'-',0);
 MAdd(3,T5('Cadrer|Ctrl+F','Fit to Text|Ctrl+F','An Text anpassen|Strg+F',
   'Ajustar al texto|Ctrl+F','Adatta al testo|Ctrl+F'),cmFitObj);
 MAdd(3,T5('Remettre @a la taille par d@efaut','Restore to Default Size',
   'Standardgr@2@7e','Tama@no predeterminado','Dimensione predefinita'),
   cmRestore);
 MAdd(3,T5('Dimensionner...','Resize...','Gr@2@7e @1ndern...',
   'Cambiar tama@no...','Ridimensiona...'),cmResize);
 MAdd(3,T5('Cacher|Ctrl+H','Hide|Ctrl+H','Ausblenden|Strg+H','Ocultar|Ctrl+H',
   'Nascondi|Ctrl+H'),cmHide);
 MAdd(3,T5('Montrer','Show','Einblenden','Mostrar','Mostra'),1010);
 MAdd(3,T5('Mettre en @evidence','Highlight','Hervorheben','Resaltar',
   'Evidenzia'),cmHilite);
 MAdd(3,T5('Enlever la mise en @evidence','Remove Highlight',
   'Hervorhebung entfernen','Quitar resaltado','Rimuovi evidenziazione'),
   cmUnHilite);
 MAdd(3,T5('Police du texte libre...','Free Text Font...',
   'Schrift f@3r freien Text...','Fuente del texto libre...',
   'Carattere del testo libero...'),cmFont);
 MAdd(3,T5('Disposition','Arrange','Anordnen','Organizar','Disponi'),1011);
 MAdd(3,'-',0);
 MAdd(3,T5('Surface de travail...','Drawing Size...','Zeichnungsgr@2@7e...',
   'Tama@no del dibujo...','Dimensione disegno...'),cmDrawSize);
 MAdd(3,'Zoom',1012);
 MAdd(3,T5('Aligner','Align','Ausrichten','Alinear','Allinea'),1013);
 { Modele }
 MAdd(4,T5('Processus|Ctrl+1','Processes|Ctrl+1','Prozesse|Strg+1',
   'Procesos|Ctrl+1','Processi|Ctrl+1'),cmMProc);
 MAdd(4,T5('Flux|Ctrl+2','Flows|Ctrl+2','Fl@3sse|Strg+2','Flujos|Ctrl+2',
   'Flussi|Ctrl+2'),cmMFlow);
 MAdd(4,T5('D@ep@ots|Ctrl+3','Stores|Ctrl+3','Speicher|Strg+3',
   'Almacenes|Ctrl+3','Archivi|Ctrl+3'),cmMStore);
 MAdd(4,T5('Entit@es externes|Ctrl+4','External Entities|Ctrl+4',
   'Externe Entit@1ten|Strg+4','Entidades externas|Ctrl+4',
   'Entit@r esterne|Ctrl+4'),cmMEnt);
 MAdd(4,T5('Ressources|Ctrl+5','Resources|Ctrl+5','Ressourcen|Strg+5',
   'Recursos|Ctrl+5','Risorse|Ctrl+5'),cmMRes);
 MAdd(4,T5('Qualificatifs|Ctrl+6','Qualifiers|Ctrl+6','Qualifizierer|Strg+6',
   'Calificadores|Ctrl+6','Qualificatori|Ctrl+6'),cmMQual);
 MAdd(4,T5('Diagrammes|Ctrl+7','Diagrams|Ctrl+7','Diagramme|Strg+7',
   'Diagramas|Ctrl+7','Diagrammi|Ctrl+7'),cmMDiag);
 MAdd(4,'-',0);
 MAdd(4,T5('Description du mod@gle','Model Description','Modellbeschreibung',
   'Descripci@pn del modelo','Descrizione del modello'),cmMDesc);
 MAdd(4,'-',0);
 MAdd(4,T5('Champs utilisateur','User Defined Fields',
   'Benutzerdefinierte Felder','Campos definidos por el usuario',
   'Campi definiti dall''utente'),cmMUdf);
 { Projet }
 MAdd(5,T5('Domaines','Domains','Dom@1nen','Dominios','Domini'),cmPDom);
 MAdd(5,T5('Types de donn@ees','Data Types','Datentypen','Tipos de datos',
   'Tipi di dati'),cmPType);
 MAdd(5,T5('Items communs','Common Items','Gemeinsame Elemente',
   'Elementos comunes','Elementi comuni'),cmPComm);
 MAdd(5,T5('Structures de donn@ees','Data Structures','Datenstrukturen',
   'Estructuras de datos','Strutture dati'),cmPStruct);
 MAdd(5,T5('Syst@gmes cibles','Target Systems','Zielsysteme',
   'Sistemas de destino','Sistemi di destinazione'),cmPTarget);
 MAdd(5,T5('R@gles d''affaires','Business Rules','Gesch@1ftsregeln',
   'Reglas de negocio','Regole di business'),cmPRule);
 MAdd(5,T5('Ev@enements','Events','Ereignisse','Eventos','Eventi'),cmPEvent);
 MAdd(5,T5('Sites','Locations','Standorte','Ubicaciones','Sedi'),cmPLoc);
 MAdd(5,'-',0);
 MAdd(5,T5('Concepts avanc@es','Advanced Concepts','Erweiterte Konzepte',
   'Conceptos avanzados','Concetti avanzati'),1014);
 MAdd(5,'-',0);
 MAdd(5,T5('Description du projet','Project Description','Projektbeschreibung',
   'Descripci@pn del proyecto','Descrizione del progetto'),cmPDesc);
 { Outils }
 MAdd(6,T5('V@erifier l''int@egrit@e...','Verify Integrity...',
   'Integrit@1t pr@3fen...','Verificar integridad...','Verifica integrit@r...'),
   cmVerify);
 MAdd(6,T5('@Epurer...','Cleanup...','Bereinigen...','Depurar...',
   'Purifica...'),cmEpurer);
 MAdd(6,T5('G@en@erer','Generate','Generieren','Generar','Genera'),1015);
 MAdd(6,'-',0);
 MAdd(6,T5('Compl@ements','Add-Ins','Add-Ins','Complementos',
   'Componenti aggiuntivi'),cmCompl);
 MAdd(6,'-',0);
 MAdd(6,T5('Grouper...','Merge...','Gruppieren...','Agrupar...','Raggruppa...'),
   cmMerge);
 MAdd(6,T5('Scinder...','Split...','Aufteilen...','Dividir...','Dividi...'),
   cmSplit);
 MAdd(6,'-',0);
 MAdd(6,T5('Cr@eer/ouvrir l''arbre des processus...',
   'Create/Open Process Tree...','Prozessbaum erstellen/@2ffnen...',
   'Crear/abrir @rrbol de procesos...','Crea/apri albero dei processi...'),
   cmTree);
 MAdd(6,T5('Mettre @a jour l''arbre des processus...','Update Process Tree...',
   'Prozessbaum aktualisieren...','Actualizar @rrbol de procesos...',
   'Aggiorna albero dei processi...'),cmTreeUpd);
 MAdd(6,T5('Cr@eer un parent de l''occurrence processus racine...',
   'Create Parent of Root Process Occurrence...',
   'Eltern des Wurzelprozesses erstellen...','Crear padre del proceso ra@jz...',
   'Crea genitore del processo radice...'),cmParent);
 MAdd(6,T5('Mettre @a jour l''environnement','Update Environment',
   'Umgebung aktualisieren','Actualizar entorno','Aggiorna ambiente'),cmEnv);
 MAdd(6,T5('Mettre @a jour l''environnement (+ propri@et@es des flux)',
   'Update Environment (+ Flow Properties)',
   'Umgebung aktualisieren (+ Flusseigenschaften)',
   'Actualizar entorno (+ propiedades de flujo)',
   'Aggiorna ambiente (+ propriet@r dei flussi)'),cmEnvFlow);
 MAdd(6,'-',0);
 MAdd(6,T5('Renum@eroter...','Renumber...','Neu nummerieren...','Renumerar...',
   'Rinumera...'),cmRenum);
 MAdd(6,T5('Utiliser le dictionnaire DIC','Use DIC Dictionary',
   'DIC-W@2rterbuch verwenden','Usar diccionario DIC','Usa dizionario DIC'),
   cmWRM);
 MAdd(6,'-',0);
 MAdd(6,T5('Options...','Options...','Optionen...','Opciones...','Opzioni...'),
   cmOptions);
 { Fenetre : dynamique }
 BuildWindowMenu;
 { Aide }
 MAdd(8,T5('Aide SolderRun-BPM|F1','SolderRun-BPM Help|F1',
   'SolderRun-BPM-Hilfe|F1','Ayuda de SolderRun-BPM|F1',
   'Guida di SolderRun-BPM|F1'),cmHelp);
 MAdd(8,'-',0);
 MAdd(8,T5('Guide de l''utilisateur BPM','BPM User''s Guide',
   'BPM-Benutzerhandbuch','Gu@ja del usuario BPM','Guida utente BPM'),cmGuide);
 MAdd(8,T5('Guide de l''utilisateur DFD','DFD User''s Guide',
   'DFD-Benutzerhandbuch','Gu@ja del usuario DFD','Guida utente DFD'),cmGuide2);
 MAdd(8,T5('Guide de r@ef@erence','Reference Guide','Referenzhandbuch',
   'Gu@ja de referencia','Guida di riferimento'),cmGuide3);
 MAdd(8,'-',0);
 MAdd(8,T5('Nouveaut@es','Release Notes','Versionshinweise',
   'Notas de la versi@pn','Note di rilascio'),cmRelNotes);
 MAdd(8,T5('Licences','Licenses','Lizenzen','Licencias','Licenze'),cmLicenses);
 MAdd(8,'-',0);
 MAdd(8,T5('A propos de SolderRun-BPM...','About SolderRun-BPM...',
   '@6ber SolderRun-BPM...','Acerca de SolderRun-BPM...',
   'Informazioni su SolderRun-BPM...'),cmAbout);
 { Sous-menus }
 MAdd(9,T5('Montrer','Show','Anzeigen','Mostrar','Mostra'),cmLabShow);
 MAdd(9,T5('Replacer','Reset Positions','Zur@3cksetzen','Reubicar',
   'Riposiziona'),cmLabPlace);
 MAdd(10,T5('Tout montrer','Show All','Alles einblenden','Mostrar todo',
   'Mostra tutto'),cmShowAll);
 MAdd(10,T5('S@election...','Selection...','Auswahl...','Selecci@pn...',
   'Selezione...'),cmShowSel);
 MAdd(11,T5('Premier plan','Bring to Front','In den Vordergrund',
   'Traer al frente','Porta in primo piano'),cmFront);
 MAdd(11,T5('Arri@gre-plan','Send to Back','In den Hintergrund',
   'Enviar al fondo','Porta in secondo piano'),cmBack);
 MAdd(12,T5('Taille normale','Normal Size','Normalgr@2@7e','Tama@no normal',
   'Dimensione normale'),cmZoomNorm);
 MAdd(12,T5('Agrandir','Zoom In','Vergr@2@7ern','Acercar','Ingrandisci'),
   cmZoomIn);
 MAdd(12,T5('R@eduire','Zoom Out','Verkleinern','Alejar','Riduci'),cmZoomOut);
 MAdd(12,T5('Panoramique','Panorama','Panorama','Panor@rmica','Panoramica'),
   cmZoomPan);
 MAdd(12,'-',0);
 MAdd(12,'25 %',cmZoom25);MAdd(12,'50 %',cmZoom50);MAdd(12,'75 %',cmZoom75);
 MAdd(12,'100 %',cmZoom100);MAdd(12,'150 %',cmZoom150);MAdd(12,'200 %',
   cmZoom200);
 MAdd(13,T5('Gauche','Left','Links','Izquierda','Sinistra'),cmAlL);
 MAdd(13,T5('Droite','Right','Rechts','Derecha','Destra'),cmAlR);
 MAdd(13,T5('Haut','Top','Oben','Arriba','Alto'),cmAlT);
 MAdd(13,T5('Bas','Bottom','Unten','Abajo','Basso'),cmAlB);
 MAdd(13,T5('Centrer horizontalement','Center Horizontally',
   'Horizontal zentrieren','Centrar horizontalmente','Centra orizzontalmente'),
   cmAlH);
 MAdd(13,T5('Centrer verticalement','Center Vertically','Vertikal zentrieren',
   'Centrar verticalmente','Centra verticalmente'),cmAlV);
 MAdd(14,T5('Ensembles de composantes','Component Sets','Komponentenmengen',
   'Conjuntos de componentes','Insiemi di componenti'),cmCSet);
 MAdd(14,T5('Cat@egories de composantes','Component Categories',
   'Komponentenkategorien','Categor@jas de componentes',
   'Categorie di componenti'),cmCCat);
 MAdd(14,T5('Composantes','Components','Komponenten','Componentes',
   'Componenti'),cmComp);
 MAdd(14,T5('Caract@eristiques d''une composante','Component Characteristics',
   'Komponentenmerkmale','Caracter@jsticas de un componente',
   'Caratteristiche di un componente'),cmCCarac);
 MAdd(14,T5('Cat@egories de correspondance','Mapping Categories',
   'Zuordnungskategorien','Categor@jas de correspondencia',
   'Categorie di corrispondenza'),cmCCorr);
 MAdd(14,'-',0);
 MAdd(14,T5('Mise @a jour des composantes','Update Components',
   'Komponenten aktualisieren','Actualizar componentes','Aggiorna componenti'),
   cmCUpd);
 MAdd(15,T5('Noms cod@es...','Coded Names...','Codierte Namen...',
   'Nombres codificados...','Nomi codificati...'),cmGenCode);
 MAdd(15,T5('Items communs...','Common Items...','Gemeinsame Elemente...',
   'Elementos comunes...','Elementi comuni...'),cmGenItems);
 MAdd(15,'-',0);
 MAdd(15,T5('Fichiers HTML...','HTML Files...','HTML-Dateien...',
   'Archivos HTML...','File HTML...'),cmGenHtml);
 MAdd(15,T5('@A partir de gabarits...','From Templates...','Aus Vorlagen...',
   'Desde plantillas...','Da modelli...'),cmGenTpl);
End;

{ ---- etat des commandes ---- }

Function CmdEnabled(Cm: Integer): Boolean;
Var D: Integer;
Begin
 CmdEnabled:=True;
 D:=CurDiag;
 Case Cm Of
  cmUndo: CmdEnabled:=UN>0;
  cmRedo: CmdEnabled:=RN>0;
  cmCut,cmCopy,cmClear,cmDup,cmHide,cmHilite,cmUnHilite,cmFront,cmBack:
    CmdEnabled:=(D>0) And (SelCount(D)>0);
  cmPaste: CmdEnabled:=(CBN>0) And (D>0);
  cmStraight,cmChgDir: CmdEnabled:=(D>0) And (SelFlCount(D)>0);
  cmResize,cmRestore: CmdEnabled:=(D>0) And (SelElCount(D)>0);
  cmShowAll: CmdEnabled:=(D>0) And (HiddenCount(D)>0);
  cmAlL,cmAlR,cmAlT,cmAlB,cmAlH,cmAlV: CmdEnabled:=(D>0) And (SelElCount(D)>=2);
  cmFont: CmdEnabled:=(D>0) And (SelElCount(D)>0);
  cmTreeUpd: CmdEnabled:=TreeOpen;
  cmCompl,cmCUpd: CmdEnabled:=False;
  cmSysRestore: CmdEnabled:=WMax Or ((ActiveWin>0) And Wn[ActiveWin].Iconic);
  cmSysMax: CmdEnabled:=Not WMax;
  cmEnv,cmEnvFlow,cmParentUp: CmdEnabled:=(D>0) And (Mdl^.Dg[D].Parent<>0);
  cmCloseAll,cmCascade,cmTileH,cmTileV,cmArrange: CmdEnabled:=WCnt>0;
  cmZoomIn,cmZoomOut,cmFit,cmDrawSize,cmSelAll,cmSelect,cmFitObj,cmZoomNorm,
  cmZoomPan,cmLabPlace,cmShowSel: CmdEnabled:=D>0;
 End;
End;

Function CmdChecked(Cm: Integer): Boolean;
Begin
 CmdChecked:=False;
 Case Cm Of
  cmLabName: CmdChecked:=Cfg.ShName;
  cmLabQual: CmdChecked:=Cfg.ShQual;
  cmLabNum: CmdChecked:=Cfg.ShNum;
  cmLabRes: CmdChecked:=Cfg.ShRes;
  cmWRM: CmdChecked:=Cfg.WRM;
  cmFlowSty0..cmFlowSty2: CmdChecked:=False;
  cmWin1+1..cmWin1+MAXWIN: CmdChecked:=(Cm-cmWin1=ActiveWin);
 End;
End;

{ ---- barre de menus et menus contextuels de PM ---- }

{ La barre de menus d'OS/2 est construite a partir des tables de la
  version DOS (MT, MLb, MCm) : l'identificateur d'un choix est le numero
  de sa commande, un sous-menu (MCm >= 1000) a l'identificateur 900 + son
  numero. A l'ouverture d'un menu (WM_INITMENU), les choix sont coches et
  grises par CmdChecked et CmdEnabled. Les menus Fichier (fichiers
  recents) et Fenetre (liste des fenetres) changent : la barre est
  reconstruite quand le contenu des tables change (MenuSync). Le menu
  contextuel (menu 16) devient un menu surgissant de PM ; la commande
  choisie revient par WM_COMMAND, comme celles de la barre de menus. }

Var
 MenuHash : LongInt;
 PopMenu  : LongInt;

Function MenuMnem(M: Integer): Char;
Var P: Integer;
Begin
 P:=Pos('&',MT[M]);
 If (P>0) And (P<Length(MT[M])) Then MenuMnem:=UpCase(MT[M][P+1]) Else
   MenuMnem:=#0;
End;

{ libelle de PM : '&' -> '~', '|raccourci' -> tabulation }
Function PmMenuText(S: String): String;
Var I: Integer;
Begin
 For I:=1 To Length(S) Do If S[I]='&' Then S[I]:='~';
 I:=Pos('|',S);
 If I>0 Then S[I]:=#9;
 PmMenuText:=S;
End;

{ articles du menu M (et de ses sous-menus) dans le gabarit ; Attr :
  coches et choix grises mis tout de suite (menu contextuel) }
Procedure MnEmit(M,Depth: Integer; Attr: Boolean);
Var I,S,H1: Integer; A: LongInt;
Begin
 For I:=1 To MCnt[M] Do
  If MLb[M,I]='-' Then MnItem(MIS_SEPARATOR,0,0,'')
  Else If MCm[M,I]>=1000 Then Begin
   S:=MCm[M,I]-1000;
   MnItem(MIS_TEXT Or MIS_SUBMENU,0,900+S,PmMenuText(MLb[M,I]));
   H1:=MnOpen;
   If (Depth<3) And (S<>M) Then MnEmit(S,Depth+1,Attr);
   MnClose(H1,MCnt[S]);
  End Else Begin
   A:=0;
   If Attr Then Begin
    If Not CmdEnabled(MCm[M,I]) Then A:=A Or MIA_DISABLED;
    If CmdChecked(MCm[M,I]) Then A:=A Or MIA_CHECKED;
   End;
   MnItem(MIS_TEXT,A,MCm[M,I],PmMenuText(MLb[M,I]));
  End;
End;

Procedure BuildMenuBar;
Var M,H0,H1: Integer;
Begin
 MenuLen:=0;
 MnemoKeys:='';
 H0:=MnOpen;
 For M:=1 To NMENU Do Begin
  MnemoKeys:=MnemoKeys+MenuMnem(M);
  MnItem(MIS_TEXT Or MIS_SUBMENU,0,900+M,PmMenuText(MT[M]));
  H1:=MnOpen;
  MnEmit(M,1,False);
  MnClose(H1,MCnt[M]);
 End;
 MnClose(H0,NMENU);
 OsMenu:=WinCreateMenu(OsFrame,LongInt(@MenuT));
End;

{ ouverture d'un menu : coches et choix grises de la version DOS }
Procedure MenuInit(M: LongInt);
Var K,I: Integer;
Begin
 For K:=1 To NMTOT-1 Do
  For I:=1 To MCnt[K] Do
   If (MLb[K,I]<>'-') And (MCm[K,I]>0) And (MCm[K,I]<1000) Then Begin
    MnAttr(MCm[K,I],MIA_CHECKED,CmdChecked(MCm[K,I]));
    MnAttr(MCm[K,I],MIA_DISABLED,Not CmdEnabled(MCm[K,I]));
   End;
End;

{ empreinte des tables de menus : la barre de PM est refaite si elle
  change (fichiers recents, fenetres ouvertes, titres) }
Function MenuSum: LongInt;
Var K,I,J: Integer; H: LongInt;
Begin
 H:=0;
 For K:=1 To NMTOT-1 Do Begin
  For J:=1 To Length(MT[K]) Do H:=(H*31+Ord(MT[K][J])) And $3FFFFFF;
  For I:=1 To MCnt[K] Do Begin
   H:=(H*7+MCm[K,I]) And $3FFFFFF;
   For J:=1 To Length(MLb[K,I]) Do H:=(H*31+Ord(MLb[K,I][J])) And $3FFFFFF;
  End;
 End;
 MenuSum:=H;
End;

Procedure MenuSync;
Var H: LongInt;
Begin
 BuildFileMenu;
 BuildWindowMenu;
 H:=MenuSum;
 If H<>MenuHash Then Begin
  MenuHash:=H;
  If OsFrame<>0 Then BuildMenuBar;
 End;
End;

{ menu contextuel (menu numero 16) : remplir avec MAdd(16,..) ; menu
  surgissant de PM au point PX, PY de l'image, mene jusqu'a sa fermeture ;
  la commande choisie est remise dans la file des commandes (traitee par
  MainLoop comme une commande de la barre de menus) }
Procedure RunPopup(PX,PY: Integer);
Var H0,NK,K: Integer; C,Got: LongInt; Keep: Array[0..31] Of LongInt;
 Procedure Scan;
 Begin
  While CmdH<>CmdT Do Begin
   C:=CmdQ[CmdH];CmdH:=(CmdH+1) And 31;
   If (Got=0) And (C>0) And (C<900) Then Got:=C
   Else If NK<32 Then Begin Keep[NK]:=C;Inc(NK);End;
  End;
 End;
Begin
 If MCnt[16]=0 Then Exit;
 MenuLen:=0;
 H0:=MnOpen;
 MnEmit(16,1,True);
 MnClose(H0,MCnt[16]);
 MCnt[16]:=0;
 PopMenu:=WinCreateMenu(HWND_DESKTOP,LongInt(@MenuT));
 If PopMenu=0 Then Exit;
 FlushScreen;
 Dummy:=WinSetCapture(HWND_DESKTOP,0);
 MBtn:=0;MLatch:=0;
 If PY<CanvasTop Then PY:=CanvasTop;
 Dummy:=WinPopupMenu(OsClient,OsClient,PopMenu,PX,CanvasBot-PY,0,0);
 Got:=0;NK:=0;
 Repeat
  PumpMessages;
  Scan;
  If Got=0 Then Dummy:=DosSleep(10);
 Until (Got<>0) Or (WinIsWindowVisible(PopMenu)=0);
 PumpMessages;
 Scan;
 Dummy:=WinDestroyWindow(PopMenu);
 PopMenu:=0;
 If Got<>0 Then CmdPush(Got);
 For K:=0 To NK-1 Do CmdPush(Keep[K]);
 Dirty:=True;
End;

{ ====================================================================== }
{                  FENETRES DE DIAGRAMME, BARRES, PALETTE                }
{ ====================================================================== }

Var
 VZ,VOX,VOY : LongInt;       { zoom (%), origine d'affichage }
 VSX,VSY    : LongInt;       { decalage de defilement (pixels zoomes) }
 VW,VH      : Integer;       { taille de la zone visible }
 CVX,CVY    : Integer;       { origine ecran de la zone de dessin }
 TbCmd      : Array[1..12] Of Integer;
 TbX1       : Array[1..12] Of Integer;
 BoxCmd     : Array[1..16] Of Integer;

Function WsY0: Integer;
Begin
 If ToolBarOn Then WsY0:=TOOL_Y+TOOL_H Else WsY0:=TOOL_Y;
End;

Function WsY1: Integer;
Begin
 If StatusOn Then WsY1:=SCR_H-STAT_H-1 Else WsY1:=SCR_H-1;
End;

Function IconIndex(W: Integer): Integer;
Var I,N: Integer;
Begin
 N:=0;
 For I:=1 To WCnt Do Begin
  If Wn[WZo[I]].Iconic Then Inc(N);
  If WZo[I]=W Then Begin IconIndex:=N-1;Exit;End;
 End;
 IconIndex:=0;
End;

Procedure WinRect(W: Integer; Var X1,Y1,X2,Y2: Integer);
Begin
 If Wn[W].Iconic Then Begin
  X1:=4+IconIndex(W)*164;Y2:=WsY1-1;Y1:=Y2-19;X2:=X1+160;
 End Else If WMax Then Begin
  X1:=0;Y1:=WsY0;X2:=SCR_W-1;Y2:=WsY1;
 End Else Begin
  X1:=Wn[W].X;Y1:=WsY0+Wn[W].Y;X2:=X1+Wn[W].W-1;Y2:=Y1+Wn[W].H-1;
 End;
End;

Procedure CanvasRect(W: Integer; Var X1,Y1,X2,Y2: Integer);
Var A,B,C,D: Integer;
Begin
 WinRect(W,A,B,C,D);
 X1:=A+3;Y1:=B+TITLE_H+2;X2:=C-3-16;Y2:=D-3-16;
End;

Function ContentW(W: Integer): LongInt;
Begin
 ContentW:=LongInt(Mdl^.Dg[Wn[W].Diag].W)*Wn[W].Zoom Div 100+16;
End;

Function ContentH(W: Integer): LongInt;
Begin
 ContentH:=LongInt(Mdl^.Dg[Wn[W].Diag].H)*Wn[W].Zoom Div 100+16;
End;

Procedure ClampScroll(W: Integer);
Var X1,Y1,X2,Y2: Integer; M: LongInt;
Begin
 CanvasRect(W,X1,Y1,X2,Y2);
 M:=ContentW(W)-(X2-X1+1);If M<0 Then M:=0;
 If Wn[W].SX>M Then Wn[W].SX:=M;
 If Wn[W].SX<0 Then Wn[W].SX:=0;
 M:=ContentH(W)-(Y2-Y1+1);If M<0 Then M:=0;
 If Wn[W].SY>M Then Wn[W].SY:=M;
 If Wn[W].SY<0 Then Wn[W].SY:=0;
End;

Procedure SetZoom(W,Z: Integer);
Begin
 If Z<10 Then Z:=10;
 If Z>400 Then Z:=400;
 Wn[W].SX:=Wn[W].SX*Z Div Wn[W].Zoom;
 Wn[W].SY:=Wn[W].SY*Z Div Wn[W].Zoom;
 Wn[W].Zoom:=Z;
 ClampScroll(W);
End;

Procedure FitWin(W: Integer);
Var X1,Y1,X2,Y2,Z1,Z2,Z: Integer; D: Integer;
Begin
 CanvasRect(W,X1,Y1,X2,Y2);
 D:=Wn[W].Diag;
 Z1:=(X2-X1-14)*100 Div Mdl^.Dg[D].W;
 Z2:=(Y2-Y1-14)*100 Div Mdl^.Dg[D].H;
 Z:=Z1;If Z2<Z Then Z:=Z2;
 If Z<10 Then Z:=10;
 If Z>400 Then Z:=400;
 Wn[W].Zoom:=Z;Wn[W].SX:=0;Wn[W].SY:=0;
End;

Function OpenFit(D: Integer): Integer;
Var I,W: Integer; Found: Boolean;
Begin
 Found:=False;
 For I:=1 To MAXWIN Do If Wn[I].Used And (Wn[I].Diag=D) Then Found:=True;
 W:=OpenWin(D);
 If (W>0) And Not Found Then FitWin(W);
 OpenFit:=W;
End;

{ ---- conversions modele <-> ecran (zone de dessin de la fenetre) ---- }

Function SXc(X: LongInt): Integer;
Begin
 SXc:=VOX+X*VZ Div 100-VSX;
End;

Function SYc(Y: LongInt): Integer;
Begin
 SYc:=VOY+Y*VZ Div 100-VSY;
End;

Function MXc(PX: LongInt): LongInt;
Begin
 MXc:=(PX-VOX+VSX)*100 Div VZ;
End;

Function MYc(PY: LongInt): LongInt;
Begin
 MYc:=(PY-VOY+VSY)*100 Div VZ;
End;

Procedure SetView(W: Integer);
Var X1,Y1,X2,Y2: Integer;
Begin
 CanvasRect(W,X1,Y1,X2,Y2);
 VZ:=Wn[W].Zoom;VSX:=Wn[W].SX;VSY:=Wn[W].SY;
 VOX:=0;VOY:=0;CVX:=X1;CVY:=Y1;VW:=X2-X1+1;VH:=Y2-Y1+1;
End;

{ ---- rendu des objets ---- }

Procedure DrawWrap(X1,Y1,X2,Y2: Integer; Const S: String; C,J: Integer);
Var Per,Rows,N,I,P,Last,Start: Integer; L: Array[1..6] Of String[40]; Cur,Wd:
  String;
Begin
 Per:=(X2-X1+1) Div 8;Rows:=(Y2-Y1+1) Div 10;
 If (Per<2) Or (Rows<1) Or (S='') Then Exit;
 If Rows>6 Then Rows:=6;
 If Per>40 Then Per:=40;
 N:=0;Cur:='';Wd:='';
 I:=1;
 While (I<=Length(S)+1) And (N<Rows) Do Begin
  If (I>Length(S)) Or (S[I]=' ') Then Begin
   If Wd<>'' Then Begin
    If Cur='' Then Cur:=Wd
    Else If Length(Cur)+1+Length(Wd)<=Per Then Cur:=Cur+' '+Wd
    Else Begin Inc(N);L[N]:=Cur;Cur:=Wd;End;
    While (Length(Cur)>Per) And (N<Rows) Do Begin
     Inc(N);L[N]:=Copy(Cur,1,Per);Delete(Cur,1,Per);
    End;
    Wd:='';
   End;
  End Else Wd:=Wd+S[I];
  Inc(I);
 End;
 If (Cur<>'') And (N<Rows) Then Begin Inc(N);L[N]:=Cur;End;
 Start:=Y1+((Y2-Y1+1)-N*10) Div 2;
 For I:=1 To N Do
  Case J Of
   1: Tx(X1,Start+(I-1)*10,L[I],C);
   3: Tx(X2-Length(L[I])*8+1,Start+(I-1)*10,L[I],C);
   Else CenterTx(X1,X2,Start+(I-1)*10,L[I],C);
  End;
 P:=0;Last:=0;
End;

Procedure RoundBox(X1,Y1,X2,Y2,R,C: Integer);
Begin
 SetColor(C);SetLineStyle(SolidLn,0,1);
 Line(X1+R,Y1,X2-R,Y1);Line(X1+R,Y2,X2-R,Y2);
 Line(X1,Y1+R,X1,Y2-R);Line(X2,Y1+R,X2,Y2-R);
 Arc(X1+R,Y1+R,90,180,R);Arc(X2-R,Y1+R,0,90,R);
 Arc(X1+R,Y2-R,180,270,R);Arc(X2-R,Y2-R,270,360,R);
End;

Procedure DrawInfoBox(X1,Y1,X2,Y2,C: Integer);
Var R1,R2,MX1,MX2: Integer;
Begin
 R1:=Y1+(Y2-Y1)*34 Div 100;R2:=Y1+(Y2-Y1)*67 Div 100;
 MX1:=X1+(X2-X1)*70 Div 100;MX2:=X1+(X2-X1)*52 Div 100;
 Bx(X1,Y1,X2,Y2,cWht);
 SetColor(C);SetLineStyle(SolidLn,0,1);
 Line(X1+8,Y1,X2-8,Y1);Line(X1,Y1+8,X1,Y2);Line(X2,Y1+8,X2,Y2);
 Line(X1,Y2,X2,Y2);
 Arc(X1+8,Y1+8,90,180,8);Arc(X2-8,Y1+8,0,90,8);
 Line(X1,R1,X2,R1);Line(X1,R2,X2,R2);
 Line(MX1,R1,MX1,R2);Line(MX2,R2,MX2,Y2);
 If VZ<50 Then Exit;
 Tx(X1+4,Y1+3,T5('Nom du mod@gle','Model Name','Modellname',
    'Nombre del modelo','Nome del modello'),cDGr);
 Tx(X1+4,Y1+13,Copy(Cfg.MName,1,(X2-X1) Div 8-1),C);
 Tx(X1+4,R1+3,T5('Cr@eateur','Creator','Ersteller','Creador','Creatore'),
    cDGr);
 Tx(X1+4,R1+13,Copy(Cfg.Author,1,(MX1-X1) Div 8-1),C);
 Tx(MX1+4,R1+3,'Version',cDGr);
 Tx(MX1+4,R1+13,Cfg.Ver,C);
 Tx(X1+4,R2+3,T5('Cr@e@e le','Created','Erstellt','Creado','Creato'),cDGr);
 Tx(X1+4,R2+13,Cfg.Created,C);
 Tx(MX2+4,R2+3,T5('Modifi@e le','Modified','Ge@1ndert','Modificado',
    'Modificato'),cDGr);
 Tx(MX2+4,R2+13,Cfg.Modified,C);
End;

Function ElColor(I: Integer): Integer;
Begin
 If Mdl^.El[I].Hi Then ElColor:=cLRd
 Else If Mdl^.El[I].Col>0 Then ElColor:=Mdl^.El[I].Col-1
 Else ElColor:=cBlk;
End;

Function FillC(I: Integer): Integer;
Begin
 If Mdl^.El[I].Fil>0 Then FillC:=Mdl^.El[I].Fil-1 Else FillC:=cWht;
End;

Function ZoneText(I,Z: Integer): String;
Var K: Integer; C: Integer;
Begin
 ZoneText:='';
 K:=Cfg.ZDesc[Z];
 Case K Of
  2: ZoneText:=Mdl^.El[I].Num;
  3: ZoneText:=Mdl^.El[I].Name;
  4: ZoneText:=Mdl^.El[I].Desc;
  5: If Mdl^.El[I].Res>0 Then ZoneText:=DictLabel(dcRes,Mdl^.El[I].Res);
  6: Begin
      C:=Mdl^.El[I].Child;
      If (C>0) And Mdl^.Dg[C].Used Then ZoneText:=Mdl^.Dg[C].Title;
     End;
 End;
End;

Procedure ZoneLine(X1,X2,Y: Integer; Const S: String; J,C: Integer);
Var T: String;
Begin
 T:=Copy(S,1,(X2-X1-4) Div 8);
 Case J Of
  1: Tx(X1+3,Y,T,C);
  3: Tx(X2-3-Length(T)*8,Y,T,C);
  Else CenterTx(X1,X2,Y,T,C);
 End;
End;

Procedure CurveSeg(X1,Y1,CX,CY,X2,Y2: Integer);
Var T: Integer; PX,PY,QX,QY,U: LongInt;
Begin
 PX:=X1;PY:=Y1;
 For T:=1 To 10 Do Begin
  U:=T*100 Div 10;
  QX:=((100-U)*(100-U)*X1+2*U*(100-U)*CX+U*U*X2) Div 10000;
  QY:=((100-U)*(100-U)*Y1+2*U*(100-U)*CY+U*U*Y2) Div 10000;
  Line(PX,PY,QX,QY);PX:=QX;PY:=QY;
 End;
End;

Procedure DrawElem(I: Integer);
Var X1,Y1,X2,Y2,B,R,C,DX,TY1,TY2,Z,TC,F,Nt: Integer;
Begin
 If Mdl^.El[I].Hid Then Exit;
 X1:=SXc(Mdl^.El[I].X);Y1:=SYc(Mdl^.El[I].Y);
 X2:=SXc(Mdl^.El[I].X+Mdl^.El[I].W);Y2:=SYc(Mdl^.El[I].Y+Mdl^.El[I].H);
 If (X2<0) Or (Y2<0) Or (X1>VW) Or (Y1>VH) Then Exit;
 C:=ElColor(I);F:=FillC(I);Nt:=Cfg.Notation;
 R:=8*VZ Div 100;If R<3 Then R:=3;
 B:=16*VZ Div 100;If B<4 Then B:=4;
 SetLineStyle(SolidLn,0,1);
 Case Mdl^.El[I].Kind Of
  ekProc: Begin
    Bx(X1,Y1,X2,Y2,F);
    TY1:=Y1+2;TY2:=Y2-2;
    If (Nt=2) Or (Nt=4) Then Begin
     SetColor(C);SetFillStyle(SolidFill,F);
     FillEllipse((X1+X2) Div 2,(Y1+Y2) Div 2,(X2-X1) Div 2,(Y2-Y1) Div 2);
     If VZ>=50 Then Begin
      If Cfg.ZDesc[1]>1 Then
       CenterTx(X1,X2,Y1+(Y2-Y1) Div 5,ZoneText(I,1),cMag);
      If Cfg.ZDesc[2]>1 Then
       DrawWrap(X1+8,Y1+(Y2-Y1) Div 3,X2-8,Y2-(Y2-Y1) Div 4,
          ZoneText(I,2),C,2);
      If Cfg.ZDesc[3]>1 Then
       CenterTx(X1,X2,Y2-(Y2-Y1) Div 5-6,ZoneText(I,3),C);
     End;
    End Else Begin
     RoundBox(X1,Y1,X2,Y2,R,C);
     If Cfg.ZDesc[1]>1 Then Begin Ln(X1,Y1+B,X2,Y1+B,C);TY1:=Y1+B+2;End;
     If Cfg.ZDesc[3]>1 Then Begin Ln(X1,Y2-B,X2,Y2-B,C);TY2:=Y2-B-2;End;
     If VZ>=50 Then Begin
      For Z:=1 To 3 Do
       If Cfg.ZDesc[Z]>1 Then Begin
        If Cfg.ZDesc[Z]=2 Then TC:=cMag Else TC:=C;
        Case Z Of
         1: ZoneLine(X1,X2,Y1+(B-7) Div 2+1,ZoneText(I,1),Cfg.ZJus[1],TC);
         2: DrawWrap(X1+3,TY1+1,X2-3,TY2-1,ZoneText(I,2),TC,Cfg.ZJus[2]);
         3: ZoneLine(X1,X2,Y2-B+(B-7) Div 2+1,ZoneText(I,3),Cfg.ZJus[3],TC);
        End;
       End;
     End;
    End;
   End;
  ekStore: Begin
    DX:=(X2-X1)*3 Div 10;If DX<6 Then DX:=6;
    Bx(X1,Y1,X2,Y2,F);
    If (Nt=2) Or (Nt=4) Then Begin
     Ln(X1,Y1,X2,Y1,C);Ln(X1,Y2,X2,Y2,C);
     If VZ>=50 Then DrawWrap(X1+4,Y1+2,X2-4,Y2-2,Mdl^.El[I].Name,C,2);
    End Else If Nt=3 Then Begin
     Ln(X1,Y1,X2,Y1,C);Ln(X1,Y2,X2,Y2,C);Ln(X1,Y1,X1,Y2,C);
     Ln(X1,(Y1+Y2) Div 2,X2,(Y1+Y2) Div 2,C);
     If VZ>=50 Then
      DrawWrap(X1+3,Y1+2,X2-3,(Y1+Y2) Div 2-2,Mdl^.El[I].Name,C,2);
    End Else Begin
     Ln(X1,Y1,X2,Y1,C);Ln(X1,Y2,X2,Y2,C);Ln(X1,Y1,X1,Y2,C);
     Ln(X1+DX,Y1,X1+DX,Y2,C);
     If VZ>=50 Then Begin
      DrawWrap(X1+1,Y1+2,X1+DX-1,Y2-2,Mdl^.El[I].Num,C,1);
      DrawWrap(X1+DX+3,Y1+2,X2-3,Y2-2,Mdl^.El[I].Name,C,1);
     End;
    End;
   End;
  ekEnt: Begin
    Bx(X1,Y1,X2,Y2,F);
    If Nt=3 Then RoundBox(X1,Y1,X2,Y2,R,C)
    Else Begin Frame(X1,Y1,X2,Y2,C);Frame(X1+2,Y1+2,X2-2,Y2-2,C);End;
    If VZ>=50 Then DrawWrap(X1+5,Y1+5,X2-5,Y2-5,ElName(I),C,2);
   End;
  ekInfo: DrawInfoBox(X1,Y1,X2,Y2,C);
  ekText: Begin
    If VZ>=50 Then Begin
     Tx(X1+2,Y1+(Y2-Y1-7) Div 2,
        Copy(Mdl^.El[I].Name,1,(X2-X1) Div 8+4),C);
     If Mdl^.El[I].FS=2 Then
      Tx(X1+3,Y1+(Y2-Y1-7) Div 2,
         Copy(Mdl^.El[I].Name,1,(X2-X1) Div 8+4),C);
    End;
    If Mdl^.El[I].Sel Then Frame(X1,Y1,X2,Y2,cDGr);
   End;
  ekRect: Begin
    If Mdl^.El[I].Fil>0 Then Bx(X1,Y1,X2,Y2,F);
    Frame(X1,Y1,X2,Y2,C);
   End;
  ekRRect: Begin
    If Mdl^.El[I].Fil>0 Then Bx(X1+2,Y1+2,X2-2,Y2-2,F);
    RoundBox(X1,Y1,X2,Y2,R,C);
   End;
  ekEll: Begin
    SetColor(C);SetLineStyle(SolidLn,0,1);
    If Mdl^.El[I].Fil>0 Then Begin
     SetFillStyle(SolidFill,F);
     FillEllipse((X1+X2) Div 2,(Y1+Y2) Div 2,(X2-X1) Div 2,(Y2-Y1) Div 2);
    End Else
     Ellipse((X1+X2) Div 2,(Y1+Y2) Div 2,0,360,(X2-X1) Div 2,(Y2-Y1) Div 2);
   End;
  ekLine: Begin
    SetColor(C);SetLineStyle(SolidLn,0,1);
    Case Mdl^.El[I].FS Of
     2: Begin Line(X1,Y1,X1,Y2);Line(X1,Y2,X2,Y2);End;
     3: CurveSeg(X1,Y2,X2,Y1,X2,Y2);
     Else Line(X1,Y1,X2,Y2);
    End;
   End;
 End;
 If (Mdl^.El[I].Note<>'') And (Mdl^.El[I].Kind<=ekEnt) Then Begin
  Bx(X2-9,Y1-4,X2+1,Y1+6,cYel);Frame(X2-9,Y1-4,X2+1,Y1+6,cBlk);
 End;
End;

Procedure ClipRect(I: Integer; TX,TY: LongInt; Var OX,OY: LongInt);
Var CX,CY,DX,DY,HW,HH,T1,T2,T: LongInt;
Begin
 CX:=Mdl^.El[I].X+Mdl^.El[I].W Div 2;CY:=Mdl^.El[I].Y+Mdl^.El[I].H Div 2;
 HW:=Mdl^.El[I].W Div 2;HH:=Mdl^.El[I].H Div 2;
 DX:=TX-CX;DY:=TY-CY;
 OX:=CX;OY:=CY;
 If (DX=0) And (DY=0) Then Exit;
 If DX=0 Then T1:=100000 Else T1:=HW*1000 Div Abs(DX);
 If DY=0 Then T2:=100000 Else T2:=HH*1000 Div Abs(DY);
 If T1<T2 Then T:=T1 Else T:=T2;
 If T>=1000 Then Exit;
 OX:=CX+DX*T Div 1000;OY:=CY+DY*T Div 1000;
End;

Const MAXPT = 12;

Var
 FPX,FPY : Array[1..MAXPT] Of LongInt;
 FPN     : Integer;

{ chemin du flux en coordonnees modele (apres decoupe sur les objets) }
Function FlowPath(F: Integer): Boolean;
Var A,B,K: Integer; CAx,CAy,CBx,CBy,MX,MY,SX,SY,EX,EY,CPX,CPY,U: LongInt;
Begin
 FlowPath:=False;
 A:=FindEl(Mdl^.Fl[F].A);B:=FindEl(Mdl^.Fl[F].B);
 If (A=0) Or (B=0) Then Exit;
 CAx:=Mdl^.El[A].X+Mdl^.El[A].W Div 2;CAy:=Mdl^.El[A].Y+Mdl^.El[A].H Div 2;
 CBx:=Mdl^.El[B].X+Mdl^.El[B].W Div 2;CBy:=Mdl^.El[B].Y+Mdl^.El[B].H Div 2;
 Case Mdl^.Fl[F].Sty Of
  1: Begin
    If Mdl^.Fl[F].Bend Then Begin MX:=Mdl^.Fl[F].BX;MY:=Mdl^.Fl[F].BY;End
    Else Begin MX:=(CAx+CBx) Div 2;MY:=(CAy+CBy) Div 2;End;
    If Abs(CBx-CAx)>=Abs(CBy-CAy) Then Begin
     ClipRect(A,MX,CAy,SX,SY);ClipRect(B,MX,CBy,EX,EY);
     FPN:=4;
     FPX[1]:=SX;FPY[1]:=CAy;FPX[2]:=MX;FPY[2]:=CAy;
     FPX[3]:=MX;FPY[3]:=CBy;FPX[4]:=EX;FPY[4]:=CBy;
    End Else Begin
     ClipRect(A,CAx,MY,SX,SY);ClipRect(B,CBx,MY,EX,EY);
     FPN:=4;
     FPX[1]:=CAx;FPY[1]:=SY;FPX[2]:=CAx;FPY[2]:=MY;
     FPX[3]:=CBx;FPY[3]:=MY;FPX[4]:=CBx;FPY[4]:=EY;
    End;
   End;
  2: Begin
    If Mdl^.Fl[F].Bend Then Begin CPX:=Mdl^.Fl[F].BX;CPY:=Mdl^.Fl[F].BY;End
    Else Begin
     CPX:=(CAx+CBx) Div 2+(CBy-CAy) Div 4;CPY:=(CAy+CBy) Div 2-(CBx-CAx) Div 4;
    End;
    ClipRect(A,CPX,CPY,SX,SY);ClipRect(B,CPX,CPY,EX,EY);
    FPN:=9;
    For K:=0 To 8 Do Begin
     U:=K*100 Div 8;
     FPX[K+1]:=((100-U)*(100-U)*SX+2*U*(100-U)*CPX+U*U*EX) Div 10000;
     FPY[K+1]:=((100-U)*(100-U)*SY+2*U*(100-U)*CPY+U*U*EY) Div 10000;
    End;
   End;
  Else Begin
    If Mdl^.Fl[F].Bend Then Begin
     ClipRect(A,Mdl^.Fl[F].BX,Mdl^.Fl[F].BY,SX,SY);
     ClipRect(B,Mdl^.Fl[F].BX,Mdl^.Fl[F].BY,EX,EY);
     FPN:=3;FPX[2]:=Mdl^.Fl[F].BX;FPY[2]:=Mdl^.Fl[F].BY;
     FPX[1]:=SX;FPY[1]:=SY;FPX[3]:=EX;FPY[3]:=EY;
    End Else Begin
     ClipRect(A,CBx,CBy,SX,SY);ClipRect(B,CAx,CAy,EX,EY);
     FPN:=2;FPX[1]:=SX;FPY[1]:=SY;FPX[2]:=EX;FPY[2]:=EY;
    End;
   End;
 End;
 FlowPath:=True;
End;

{ extremites du flux (premier et dernier point du chemin) }
Function FlowGeom(F: Integer; Var X1,Y1,X2,Y2: LongInt): Boolean;
Begin
 FlowGeom:=False;
 If Not FlowPath(F) Then Exit;
 X1:=FPX[1];Y1:=FPY[1];X2:=FPX[FPN];Y2:=FPY[FPN];
 FlowGeom:=True;
End;

Procedure ArrowHead(X1,Y1,X2,Y2,C: Integer);
Var DX,DY,L,Sz: LongInt; Pt: Array[1..3] Of PointType; PX,PY: LongInt;
Begin
 DX:=X2-X1;DY:=Y2-Y1;
 L:=Trunc(Sqrt(Sqr(DX*1.0)+Sqr(DY*1.0)));
 If L<1 Then Exit;
 Sz:=8*VZ Div 100;If Sz<5 Then Sz:=5;
 PX:=X2-DX*Sz Div L;PY:=Y2-DY*Sz Div L;
 Pt[1].X:=X2;Pt[1].Y:=Y2;
 Pt[2].X:=PX-DY*(Sz Div 2) Div L;Pt[2].Y:=PY+DX*(Sz Div 2) Div L;
 Pt[3].X:=PX+DY*(Sz Div 2) Div L;Pt[3].Y:=PY-DX*(Sz Div 2) Div L;
 SetColor(C);SetFillStyle(SolidFill,C);SetLineStyle(SolidLn,0,1);
 FillPoly(3,Pt);
End;

Function FlowLabel(F: Integer): String;
Var S: String;
Begin
 S:='';
 If Cfg.ShName Then S:=Mdl^.Fl[F].Name;
 If Cfg.ShQual And (Mdl^.Fl[F].Qual>0) Then Begin
  If S<>'' Then S:=S+' ';
  S:=S+'['+DictName(dcQual,Mdl^.Fl[F].Qual)+']';
 End;
 FlowLabel:=S;
End;

Procedure FlowLabelPos(F: Integer; Var LX,LY: Integer);
Var M1,M2: Integer;
Begin
 M1:=(FPN+1) Div 2;M2:=FPN Div 2+1;
 LX:=SXc((FPX[M1]+FPX[M2]) Div 2+Mdl^.Fl[F].LOX);
 LY:=SYc((FPY[M1]+FPY[M2]) Div 2+Mdl^.Fl[F].LOY);
End;

Procedure DrawFlow(F: Integer);
Var K,C,LX,LY: Integer; S: String;
Begin
 If Mdl^.Fl[F].Hid Then Exit;
 If Not FlowPath(F) Then Exit;
 If Mdl^.Fl[F].Sel Then C:=cLBl Else If Mdl^.Fl[F].Hi Then C:=cLRd
 Else If Mdl^.Fl[F].Col>0 Then C:=Mdl^.Fl[F].Col-1 Else C:=cBlk;
 SetColor(C);
 If Mdl^.Fl[F].Dsh=1 Then SetLineStyle(DashedLn,0,1)
 Else SetLineStyle(SolidLn,0,1);
 For K:=1 To FPN-1 Do
  Line(SXc(FPX[K]),SYc(FPY[K]),SXc(FPX[K+1]),SYc(FPY[K+1]));
 SetLineStyle(SolidLn,0,1);
 If Mdl^.Fl[F].Dir In [0,2] Then
  ArrowHead(SXc(FPX[FPN-1]),SYc(FPY[FPN-1]),SXc(FPX[FPN]),SYc(FPY[FPN]),C);
 If Mdl^.Fl[F].Dir In [1,2] Then
  ArrowHead(SXc(FPX[2]),SYc(FPY[2]),SXc(FPX[1]),SYc(FPY[1]),C);
 FlowLabelPos(F,LX,LY);
 If Mdl^.Fl[F].Sel Then Begin
  Bx(SXc(FPX[1])-2,SYc(FPY[1])-2,SXc(FPX[1])+2,SYc(FPY[1])+2,cBlk);
  Bx(SXc(FPX[FPN])-2,SYc(FPY[FPN])-2,SXc(FPX[FPN])+2,SYc(FPY[FPN])+2,cBlk);
  Bx(LX-2,LY-2,LX+2,LY+2,cBlk);
 End;
 If VZ>=50 Then Begin
  S:=FlowLabel(F);
  If S<>'' Then Begin
   S:=Copy(S,1,24);
   Bx(LX-Length(S)*4-1,LY-14,LX+Length(S)*4,LY-5,cWht);
   CenterTx(LX-Length(S)*4,LX+Length(S)*4,LY-13,S,C);
  End;
 End;
End;

Procedure Handles(I: Integer);
Var X1,Y1,X2,Y2,MXx,MYy: Integer;
Begin
 X1:=SXc(Mdl^.El[I].X);Y1:=SYc(Mdl^.El[I].Y);
 X2:=SXc(Mdl^.El[I].X+Mdl^.El[I].W);Y2:=SYc(Mdl^.El[I].Y+Mdl^.El[I].H);
 MXx:=(X1+X2) Div 2;MYy:=(Y1+Y2) Div 2;
 Bx(X1-2,Y1-2,X1+2,Y1+2,cBlk);Bx(X2-2,Y1-2,X2+2,Y1+2,cBlk);
 Bx(X1-2,Y2-2,X1+2,Y2+2,cBlk);Bx(X2-2,Y2-2,X2+2,Y2+2,cBlk);
 Bx(MXx-2,Y1-2,MXx+2,Y1+2,cBlk);Bx(MXx-2,Y2-2,MXx+2,Y2+2,cBlk);
 Bx(X1-2,MYy-2,X1+2,MYy+2,cBlk);Bx(X2-2,MYy-2,X2+2,MYy+2,cBlk);
End;

{ poignee touchee : 1 NO 2 N 3 NE 4 E 5 SE 6 S 7 SO 8 O ; 0 aucune }
Function HandleHit(I: Integer; PX,PY: LongInt): Integer;
Var X1,Y1,X2,Y2,MXx,MYy: Integer;
Function Near(HX,HY: Integer): Boolean;
Begin
 Near:=(Abs(PX-HX)<=4) And (Abs(PY-HY)<=4);
End;
Begin
 HandleHit:=0;
 X1:=SXc(Mdl^.El[I].X);Y1:=SYc(Mdl^.El[I].Y);
 X2:=SXc(Mdl^.El[I].X+Mdl^.El[I].W);Y2:=SYc(Mdl^.El[I].Y+Mdl^.El[I].H);
 MXx:=(X1+X2) Div 2;MYy:=(Y1+Y2) Div 2;
 If Near(X1,Y1) Then HandleHit:=1
 Else If Near(MXx,Y1) Then HandleHit:=2
 Else If Near(X2,Y1) Then HandleHit:=3
 Else If Near(X2,MYy) Then HandleHit:=4
 Else If Near(X2,Y2) Then HandleHit:=5
 Else If Near(MXx,Y2) Then HandleHit:=6
 Else If Near(X1,Y2) Then HandleHit:=7
 Else If Near(X1,MYy) Then HandleHit:=8;
End;

Procedure DrawDiagram(W: Integer);
Var D,I,J,K,R,X1,Y1,X2,Y2,HB,N,GX,GY,G: Integer;
    Ord: Array[1..MAXEL] Of Integer; T: Integer;
Begin
 D:=Wn[W].Diag;
 Bx(0,0,VW-1,VH-1,cWht);
 X1:=SXc(0);Y1:=SYc(0);X2:=SXc(Mdl^.Dg[D].W);Y2:=SYc(Mdl^.Dg[D].H);
 { grille }
 If Cfg.ShowGrid And (VZ>=50) And (Cfg.Grid>=4) Then Begin
  G:=Cfg.Grid;
  GX:=G;
  While GX<Mdl^.Dg[D].W Do Begin
   GY:=G;
   While GY<Mdl^.Dg[D].H Do Begin
    If (SXc(GX)>=0) And (SXc(GX)<VW) And (SYc(GY)>=0) And (SYc(GY)<VH) Then
      PutPixel(SXc(GX),SYc(GY),cDGr);
    Inc(GY,G);
   End;
   Inc(GX,G);
  End;
 End;
 { cadre }
 HB:=24*VZ Div 100;If HB<12 Then HB:=12;
 R:=8*VZ Div 100;If R<3 Then R:=3;
 SetColor(cBlk);SetLineStyle(SolidLn,0,ThickWidth);
 Line(X1+R,Y1,X2-R,Y1);Line(X1,Y1+R,X1,Y2);Line(X2,Y1+R,X2,Y2);Line(X1,Y2,X2,
   Y2);
 Arc(X1+R,Y1+R,90,180,R);Arc(X2-R,Y1+R,0,90,R);
 Line(X1,Y1+HB,X2,Y1+HB);
 SetLineStyle(SolidLn,0,1);
 If VZ>=40 Then CenterTx(X1,X2,Y1+(HB-7) Div 2+2,Mdl^.Dg[D].Title,cBlk);
 { flux puis objets (par Z) }
 For I:=1 To MAXFL Do
  If Mdl^.Fl[I].Used And (Mdl^.Fl[I].Diag=D) Then DrawFlow(I);
 N:=0;
 For I:=1 To MAXEL Do
  If Mdl^.El[I].Used And (Mdl^.El[I].Diag=D) And Not Mdl^.El[I].Hid Then Begin
   Inc(N);Ord[N]:=I;
  End;
 For I:=1 To N-1 Do
  For J:=I+1 To N Do
   If Mdl^.El[Ord[J]].Z<Mdl^.El[Ord[I]].Z Then Begin
    T:=Ord[I];Ord[I]:=Ord[J];Ord[J]:=T;
   End;
 For I:=1 To N Do DrawElem(Ord[I]);
 K:=0;J:=0;
 For I:=1 To N Do
  If Mdl^.El[Ord[I]].Sel Then Begin Inc(K);J:=Ord[I];End;
 If K=1 Then Handles(J)
 Else If K>1 Then
  For I:=1 To N Do
   If Mdl^.El[Ord[I]].Sel Then Begin
    X1:=SXc(Mdl^.El[Ord[I]].X);Y1:=SYc(Mdl^.El[Ord[I]].Y);
    X2:=SXc(Mdl^.El[Ord[I]].X+Mdl^.El[Ord[I]].W);
      Y2:=SYc(Mdl^.El[Ord[I]].Y+Mdl^.El[Ord[I]].H);
    Bx(X1-2,Y1-2,X1+2,Y1+2,cBlk);Bx(X2-2,Y1-2,X2+2,Y1+2,cBlk);
    Bx(X1-2,Y2-2,X1+2,Y2+2,cBlk);Bx(X2-2,Y2-2,X2+2,Y2+2,cBlk);
   End;
End;

{ ---- icones 16x16 ---- }

Procedure DrawIcon(Id,X,Y: Integer);
Var Pt: Array[1..5] Of PointType;
Begin
 SetLineStyle(SolidLn,0,1);
 Case Id Of
  1: Begin Bx(X+3,Y+1,X+12,Y+14,cWht);Frame(X+3,Y+1,X+12,Y+14,cBlk);Ln(X+9,Y+1,
    X+12,Y+4,cBlk);End;
  2: Begin Bx(X+1,Y+4,X+14,Y+13,cYel);Frame(X+1,Y+4,X+14,Y+13,cBlk);Bx(X+1,Y+2,
    X+6,Y+4,cYel);Frame(X+1,Y+2,X+6,Y+4,cBlk);End;
  3: Begin Bx(X+1,Y+1,X+14,Y+14,cNavy);Bx(X+4,Y+1,X+11,Y+6,cWht);Bx(X+4,Y+9,
    X+11,Y+14,cLGr);End;
  4: Begin Bx(X+1,Y+6,X+14,Y+12,cLGr);Frame(X+1,Y+6,X+14,Y+12,cBlk);Bx(X+4,Y+1,
    X+11,Y+6,cWht);Frame(X+4,Y+1,X+11,Y+6,cBlk);Bx(X+4,Y+10,X+11,Y+14,cWht);
    Frame(X+4,Y+10,X+11,Y+14,cBlk);End;
  5: Begin Ln(X+4,Y+2,X+11,Y+10,cBlk);Ln(X+11,Y+2,X+4,Y+10,cBlk);Circle(X+4,
    Y+12,2);Circle(X+11,Y+12,2);End;
  6: Begin Bx(X+2,Y+1,X+9,Y+10,cWht);Frame(X+2,Y+1,X+9,Y+10,cBlk);Bx(X+6,Y+5,
    X+13,Y+14,cWht);Frame(X+6,Y+5,X+13,Y+14,cBlk);End;
  7: Begin Bx(X+2,Y+2,X+13,Y+14,cBrn);Bx(X+5,Y+1,X+10,Y+3,cLGr);Bx(X+4,Y+5,X+11,
    Y+13,cWht);End;
  8: Begin Arc(X+8,Y+9,0,180,5);Ln(X+3,Y+9,X+3,Y+5,cNavy);Ln(X+3,Y+5,X+1,Y+8,
    cNavy);Ln(X+3,Y+5,X+6,Y+8,cNavy);End;
  9: Begin Arc(X+8,Y+9,0,180,5);Ln(X+13,Y+9,X+13,Y+5,cNavy);Ln(X+13,Y+5,X+10,
    Y+8,cNavy);Ln(X+13,Y+5,X+15,Y+8,cNavy);End;
  10,11,27,37: Begin
    SetColor(cBlk);Circle(X+6,Y+6,5);Ln(X+10,Y+10,X+14,Y+14,cBlk);Ln(X+4,Y+6,
      X+8,Y+6,cBlk);
    If (Id=11) Or (Id=37) Then Ln(X+6,Y+4,X+6,Y+8,cBlk);
   End;
  12: Begin Bx(X+2,Y+1,X+13,Y+14,cMag);Bx(X+3,Y+2,X+12,Y+13,cWht);Ln(X+4,Y+5,
    X+11,Y+5,cMag);Ln(X+4,Y+8,X+11,Y+8,cMag);End;
  20: Begin Frame(X+2,Y+1,X+13,Y+10,cBlk);Ln(X+2,Y+4,X+13,Y+4,cBlk);Ln(X+8,Y+11,
    X+8,Y+14,cBlk);Ln(X+6,Y+12,X+8,Y+14,cBlk);Ln(X+10,Y+12,X+8,Y+14,cBlk);End;
  21: Begin Tx(X+4,Y+4,'A',cBlk);Tx(X+5,Y+4,'A',cBlk);End;
  22: Begin Bx(X+3,Y+1,X+12,Y+14,cWht);Frame(X+3,Y+1,X+12,Y+14,cBlk);Ln(X+5,Y+5,
    X+10,Y+5,cBlk);Ln(X+5,Y+8,X+10,Y+8,cBlk);Ln(X+5,Y+11,X+10,Y+11,cBlk);End;
  23: Begin Frame(X+1,Y+1,X+6,Y+6,cBlk);Frame(X+9,Y+9,X+14,Y+14,cBlk);Ln(X+7,
    Y+7,X+8,Y+8,cBlk);Ln(X+8,Y+8,X+6,Y+8,cBlk);Ln(X+8,Y+8,X+8,Y+6,cBlk);End;
  24: Begin Tx(X+4,Y+4,'#',cBlk);Frame(X+1,Y+2,X+14,Y+13,cBlk);End;
  25: Begin Circle(X+8,Y+4,3);Frame(X+4,Y+8,X+12,Y+14,cBlk);Ln(X+4,Y+8,X+12,Y+8,
    cBlk);End;
  26: Begin Bx(X+2,Y+2,X+13,Y+13,cYel);Frame(X+2,Y+2,X+13,Y+13,cBlk);Ln(X+4,
    Y+10,X+11,Y+4,cBlk);End;
  30: Begin
    Pt[1].X:=X+4;Pt[1].Y:=Y+1;Pt[2].X:=X+4;Pt[2].Y:=Y+13;Pt[3].X:=X+7;
      Pt[3].Y:=Y+10;
    Pt[4].X:=X+11;Pt[4].Y:=Y+10;Pt[5].X:=X+4;Pt[5].Y:=Y+1;
    SetColor(cBlk);SetFillStyle(SolidFill,cBlk);FillPoly(5,Pt);
   End;
  31: Begin RoundBox(X+1,Y+1,X+14,Y+14,3,cBlk);Ln(X+1,Y+5,X+14,Y+5,cBlk);Ln(X+1,
    Y+11,X+14,Y+11,cBlk);End;
  32: Begin Frame(X+1,Y+2,X+14,Y+13,cBlk);Frame(X+3,Y+4,X+12,Y+11,cBlk);End;
  33: Begin Frame(X+1,Y+4,X+14,Y+11,cBlk);Ln(X+5,Y+4,X+5,Y+11,cBlk);End;
  34: Begin Ln(X+1,Y+13,X+12,Y+3,cBlk);Ln(X+12,Y+3,X+8,Y+3,cBlk);Ln(X+12,Y+3,
    X+12,Y+7,cBlk);End;
  35: Begin Ln(X+8,Y+14,X+8,Y+3,cBlk);Ln(X+3,Y+8,X+8,Y+3,cBlk);Ln(X+13,Y+8,X+8,
    Y+3,cBlk);Ln(X+7,Y+14,X+7,Y+4,cBlk);Ln(X+9,Y+14,X+9,Y+4,cBlk);End;
  38: Begin Circle(X+5,Y+8,4);Circle(X+10,Y+8,4);Ln(X+7,Y+4,X+8,Y+12,cBlk);End;
  39: Begin Frame(X+4,Y+1,X+11,Y+5,cBlk);Ln(X+7,Y+6,X+7,Y+9,cBlk);Ln(X+3,Y+9,
    X+12,Y+9,cBlk);Frame(X+1,Y+10,X+6,Y+14,cBlk);Frame(X+9,Y+10,X+14,Y+14,cBlk);
    End;
  36: Begin Circle(X+8,Y+8,5);Ln(X+8,Y+1,X+8,Y+14,cBlk);Ln(X+1,Y+8,X+14,Y+8,
    cBlk);End;
 End;
End;

Procedure InitToolbar;
Const Cmds: Array[1..12] Of Integer = (cmNew,cmOpen,cmSave,cmPrint,cmCut,cmCopy,
  cmPaste,cmUndo,cmRedo,cmZoomOut,cmZoomIn,cmHelp);
Var I,X: Integer;
Begin
 X:=4;
 For I:=1 To 12 Do Begin
  If (I=5) Or (I=8) Or (I=10) Or (I=12) Then Inc(X,8);
  TbCmd[I]:=Cmds[I];TbX1[I]:=X;Inc(X,26);
 End;
End;

Function IconOfCmd(Cm: Integer): Integer;
Begin
 Case Cm Of
  cmNew: IconOfCmd:=1; cmOpen: IconOfCmd:=2; cmSave: IconOfCmd:=3;
  cmPrint: IconOfCmd:=4; cmCut: IconOfCmd:=5; cmCopy: IconOfCmd:=6;
  cmPaste: IconOfCmd:=7; cmUndo: IconOfCmd:=8; cmRedo: IconOfCmd:=9;
  cmZoomOut: IconOfCmd:=10; cmZoomIn: IconOfCmd:=11; cmHelp: IconOfCmd:=12;
  Else IconOfCmd:=0;
 End;
End;

Procedure Fade(X1,Y1,X2,Y2: Integer);
Var Y: Integer;
Begin
 SetColor(cLGr);
 For Y:=Y1 To Y2 Do Begin
  If Odd(Y) Then SetLineStyle(UserBitLn,$AAAA,1) Else SetLineStyle(UserBitLn,
    $5555,1);
  Line(X1,Y,X2,Y);
 End;
 SetLineStyle(SolidLn,0,1);
End;

Procedure DrawToolbar;
Var I: Integer; En: Boolean;
Begin
 Bx(0,TOOL_Y,SCR_W-1,TOOL_Y+TOOL_H-1,cLGr);
 Ln(0,TOOL_Y+TOOL_H-1,SCR_W-1,TOOL_Y+TOOL_H-1,cDGr);
 For I:=1 To 12 Do Begin
  En:=CmdEnabled(TbCmd[I]);
  Raised(TbX1[I],TOOL_Y+2,TbX1[I]+23,TOOL_Y+25);
  If En Then DrawIcon(IconOfCmd(TbCmd[I]),TbX1[I]+4,TOOL_Y+6)
  Else Begin
   DrawIcon(IconOfCmd(TbCmd[I]),TbX1[I]+4,TOOL_Y+6);
   Fade(TbX1[I]+3,TOOL_Y+5,TbX1[I]+20,TOOL_Y+22);
  End;
 End;
End;

Function ToolHit(X,Y: LongInt): Integer;
Var I: Integer;
Begin
 ToolHit:=0;
 If Not ToolBarOn Then Exit;
 For I:=1 To 12 Do
  If InBox(X,Y,TbX1[I],TOOL_Y+2,TbX1[I]+23,TOOL_Y+25) Then ToolHit:=TbCmd[I];
End;

{ ---- palette flottante : 2 colonnes x 8 lignes ---- }

Procedure InitBox;
Begin
 { colonne gauche (actions) puis colonne droite (outils) : index = ligne*2-1 /
   ligne*2 }
 BoxCmd[1]:=cmProps;   BoxCmd[2]:=1000+tlSelect;
 BoxCmd[3]:=1000+tlNote;BoxCmd[4]:=1000+tlProc;
 BoxCmd[5]:=cmDecomp;  BoxCmd[6]:=1000+tlEnt;
 BoxCmd[7]:=1000+tlFuse;BoxCmd[8]:=1000+tlStore;
 BoxCmd[9]:=1000+tlMove;BoxCmd[10]:=1000+tlFlow;
 BoxCmd[11]:=1000+tlRes;BoxCmd[12]:=cmParentUp;
 BoxCmd[13]:=1000+tlQual;BoxCmd[14]:=cmZoomPan;
 BoxCmd[15]:=cmZoomOut;BoxCmd[16]:=cmZoomIn;
End;

Function BoxIcon(K: Integer): Integer;
Begin
 Case K Of
  1: BoxIcon:=22;  2: BoxIcon:=30;
  3: BoxIcon:=26;  4: BoxIcon:=31;
  5: BoxIcon:=20;  6: BoxIcon:=32;
  7: BoxIcon:=38;  8: BoxIcon:=33;
  9: BoxIcon:=39;  10: BoxIcon:=34;
  11: BoxIcon:=25; 12: BoxIcon:=35;
  13: BoxIcon:=24; 14: BoxIcon:=36;
  15: BoxIcon:=10; 16: BoxIcon:=11;
 End;
End;

Procedure BoxRect(Var X1,Y1,X2,Y2: Integer);
Begin
 X1:=TbX;Y1:=TbY;X2:=TbX+59;Y2:=TbY+14+8*26+4;
End;

{ palette flottante dans le style d'OS/2 : cadre gris en relief, barre
  de titre bleu marine, bouton de masquage (petit carre) a droite }
Procedure DrawToolBox;
Var X1,Y1,X2,Y2,K,BXX,BYY,T: Integer;
Begin
 If Not ToolBoxOn Then Exit;
 BoxRect(X1,Y1,X2,Y2);
 Raised(X1,Y1,X2,Y2);
 Bx(X1+2,Y1+2,X2-3,Y1+12,cNavy);
 Raised(X2-14,Y1+2,X2-4,Y1+12);
 Bx(X2-10,Y1+6,X2-8,Y1+8,cBlk);
 Bx(X1+2,Y1+14,X2-3,Y2-3,cLGr);
 For K:=1 To 16 Do Begin
  BXX:=X1+4+((K-1) Mod 2)*26;BYY:=Y1+16+((K-1) Div 2)*26;
  T:=0;
  If BoxCmd[K]>=1000 Then T:=BoxCmd[K]-1000;
  If (T>0) And (T=CurTool) Then Sunken(BXX,BYY,BXX+24,BYY+24,cLGr)
  Else Raised(BXX,BYY,BXX+24,BYY+24);
  DrawIcon(BoxIcon(K),BXX+5,BYY+5);
  If (BoxCmd[K]<1000) And Not CmdEnabled(BoxCmd[K]) Then Begin
   Fade(BXX+4,BYY+4,BXX+20,BYY+20);
  End;
 End;
End;

Function BoxHit(X,Y: LongInt): Integer;
Var X1,Y1,X2,Y2,K,BXX,BYY: Integer;
Begin
 BoxHit:=0;
 If Not ToolBoxOn Then Exit;
 BoxRect(X1,Y1,X2,Y2);
 If Not InBox(X,Y,X1,Y1,X2,Y2) Then Exit;
 If InBox(X,Y,X2-14,Y1+1,X2-3,Y1+12) Then Begin BoxHit:=-2;Exit;End;
 If Y<Y1+14 Then Begin BoxHit:=-1;Exit;End;
 BoxHit:=-3;
 For K:=1 To 16 Do Begin
  BXX:=X1+4+((K-1) Mod 2)*26;BYY:=Y1+16+((K-1) Div 2)*26;
  If InBox(X,Y,BXX,BYY,BXX+24,BYY+24) Then BoxHit:=K;
 End;
End;

{ ---- barres de defilement ---- }

Procedure DrawScrollBars(W: Integer);
Var A,B,C,D,CX1,CY1,CX2,CY2,TL,TH,Tsz,Tp: Integer; M,V: LongInt;
Begin
 WinRect(W,A,B,C,D);
 CanvasRect(W,CX1,CY1,CX2,CY2);
 { verticale }
 Bx(CX2+2,CY1,C-3,CY2,cLGr);
 Raised(CX2+2,CY1,C-3,CY1+15);Arw((CX2+2+C-3) Div 2,CY1+8,1,cBlk);
 Raised(CX2+2,CY2-15,C-3,CY2);Arw((CX2+2+C-3) Div 2,CY2-7,2,cBlk);
 TL:=CY1+16;TH:=CY2-16-TL;
 M:=ContentH(W);V:=CY2-CY1+1;
 If (TH>10) And (M>V) Then Begin
  Tsz:=TH*V Div M;If Tsz<10 Then Tsz:=10;
  Tp:=TL+(TH-Tsz)*Wn[W].SY Div (M-V);
  Raised(CX2+2,Tp,C-3,Tp+Tsz);
 End Else Raised(CX2+2,TL,C-3,TL+TH-1);
 { horizontale }
 Bx(CX1,CY2+2,CX2,D-3,cLGr);
 Raised(CX1,CY2+2,CX1+15,D-3);Arw(CX1+8,(CY2+2+D-3) Div 2,3,cBlk);
 Raised(CX2-15,CY2+2,CX2,D-3);Arw(CX2-7,(CY2+2+D-3) Div 2,4,cBlk);
 TL:=CX1+16;TH:=CX2-16-TL;
 M:=ContentW(W);V:=CX2-CX1+1;
 If (TH>10) And (M>V) Then Begin
  Tsz:=TH*V Div M;If Tsz<10 Then Tsz:=10;
  Tp:=TL+(TH-Tsz)*Wn[W].SX Div (M-V);
  Raised(Tp,CY2+2,Tp+Tsz,D-3);
 End Else Raised(TL,CY2+2,TL+TH-1,D-3);
 Raised(CX2+2,CY2+2,C-3,D-3);
End;


{ boutons de la barre de titre d'une fenetre de diagramme (style
  d'OS/2) : menu systeme a gauche, reduire et agrandir (ou restaurer) a
  droite ; pas de bouton de fermeture (menu systeme ou double-clic) }
Procedure SysMenuBox(X,Y: Integer);
Begin
 Raised(X,Y,X+14,Y+13);
 Bx(X+3,Y+3,X+10,Y+9,cWht);
 Frame(X+3,Y+3,X+10,Y+9,cBlk);
 Bx(X+4,Y+4,X+9,Y+5,cNavy);
End;

Procedure MinBox(X,Y: Integer);
Begin
 Raised(X,Y,X+15,Y+13);
 Bx(X+6,Y+8,X+9,Y+10,cBlk);
End;

Procedure MaxBox(X,Y: Integer; Restore: Boolean);
Begin
 Raised(X,Y,X+15,Y+13);
 If Restore Then Begin
  Frame(X+6,Y+2,X+12,Y+7,cBlk);Ln(X+6,Y+3,X+12,Y+3,cBlk);
  Bx(X+3,Y+5,X+9,Y+11,cLGr);
  Frame(X+3,Y+5,X+9,Y+11,cBlk);Ln(X+3,Y+6,X+9,Y+6,cBlk);
 End Else Begin
  Frame(X+3,Y+2,X+12,Y+11,cBlk);Ln(X+3,Y+3,X+12,Y+3,cBlk);
 End;
End;

Procedure DrawWindow(W: Integer; Act: Boolean);
Var A,B,C,D,TC,FC,CX1,CY1,CX2,CY2,L,TW: Integer; S: String;
Begin
 WinRect(W,A,B,C,D);
 If Act Then Begin TC:=cNavy;FC:=cWht;End Else Begin TC:=cLGr;FC:=cBlk;End;
 If Wn[W].Iconic Then Begin
  { fenetre reduite : bouton gris avec l'icone du menu systeme }
  Raised(A,B,C,D);
  SysMenuBox(A+3,B+3);
  Tx(A+22,B+7,Copy(WinTitle(W),1,16),cBlk);
  Exit;
 End;
 Raised(A,B,C,D);
 Frame(A+2,B+2,C-2,B+TITLE_H,cDGr);
 Bx(A+3,B+3,C-3,B+TITLE_H-1,TC);
 SysMenuBox(A+3,B+3);
 MinBox(C-35,B+3);
 MaxBox(C-19,B+3,WMax);
 { titre centre entre les boutons }
 L:=(C-A-62) Div 8;
 If L<0 Then L:=0;
 S:=Copy(WinTitle(W),1,L);
 TW:=Length(S)*8;
 TxB(A+19+((C-36)-(A+19)-TW) Div 2,B+7,S,FC);
 CanvasRect(W,CX1,CY1,CX2,CY2);
 Sunken(CX1-1,CY1-1,CX2+1,CY2+1,cWht);
 SetView(W);
 SetViewPort(CX1,CY1,CX2,CY2,True);
 DrawDiagram(W);
 SetViewPort(0,0,SCR_W-1,SCR_H-1,True);
 DrawScrollBars(W);
End;

Function WinAt(X,Y: LongInt): Integer;
Var I,W,A,B,C,D: Integer;
Begin
 WinAt:=0;
 For I:=WCnt DownTo 1 Do Begin
  W:=WZo[I];
  WinRect(W,A,B,C,D);
  If InBox(X,Y,A,B,C,D) Then Begin WinAt:=W;Exit;End;
 End;
End;

{ ---- ecran principal ---- }

Procedure DrawStatus;
Var D,W: Integer; S: String;
Begin
 If Not StatusOn Then Exit;
 Bx(0,SCR_H-STAT_H,SCR_W-1,SCR_H-1,cLGr);
 Sunken(2,SCR_H-STAT_H+1,SCR_W-170,SCR_H-2,cLGr);
 Sunken(SCR_W-168,SCR_H-STAT_H+1,SCR_W-3,SCR_H-2,cLGr);
 D:=CurDiag;W:=ActiveWin;
 If StatMsg<>'' Then S:=StatMsg Else S:=T5('Pr@ct','Ready','Bereit','Listo',
   'Pronto');
 If ExtSel Then S:=S+T5(' [s@election @etendue]',' [extend select]',
   ' [Mehrfachauswahl]',' [selecci@pn ext.]',' [selez. estesa]');
 Tx(8,SCR_H-STAT_H+4,Copy(S,1,(SCR_W-190) Div 8),cBlk);
 If W>0 Then
  Tx(SCR_W-160,SCR_H-STAT_H+4,
    'Zoom '+IntStr(Wn[W].Zoom)+'%'+'  '+IntStr(SelCount(D))+' sel',cBlk);
End;


{ ecran principal : la barre de titre et la barre de menus sont celles de
  PM (lignes 0 a 35 de l'image non montrees) }
Procedure DrawMain;
Var I: Integer;
Begin
 { fond de l'espace de travail }
 Bx(0,WsY0,SCR_W-1,WsY1,cDGr);
 If ToolBarOn Then DrawToolbar;
 For I:=1 To WCnt Do
  If Not Wn[WZo[I]].Iconic Then Begin
   SelectDoc(Wn[WZo[I]].Doc);
   DrawWindow(WZo[I],I=WCnt);
  End;
 For I:=1 To WCnt Do
  If Wn[WZo[I]].Iconic Then DrawWindow(WZo[I],False);
 If WCnt>0 Then SelectDoc(Wn[WZo[WCnt]].Doc);
 DrawToolBox;
 DrawStatus;
 SetTitle(APP_TITLE+' - '+FileTitle);
 { barre de menus de PM a jour (fenetres, fichiers recents) }
 If MenuUp=0 Then MenuSync;
End;

Procedure DrawAll;
Begin
 HideMouse;
 DrawMain;
 ShowMouse;
 Dirty:=False;
End;

{ ====================================================================== }
{                  FICHIERS : FORMAT NATIF .SRD                          }
{ ====================================================================== }

Const
 SRMAGIC = 'SRCLONE3';

Function ImportDFD(Const FN: String; P: PModel; D: PDict; Var C: TCfg): Integer;
  Forward;

Procedure XorPass(Var S: String);
Var I: Integer;
Begin
 For I:=1 To Length(S) Do S[I]:=Chr(Ord(S[I]) Xor $5A);
End;

Function WriteSRD(Const FN: String; M: PModel): Boolean;
Var F: File; C: TCfg; Mg: String[8]; OK: Boolean;
Begin
 WriteSRD:=False;
 {$I-}
 Assign(F,FN);Rewrite(F,1);
 {$I+}
 If IOResult<>0 Then Exit;
 Cfg.Modified:=TodayStr;
 Mg:=SRMAGIC;C:=Cfg;
 XorPass(C.Pass);
 {$I-}
 BlockWrite(F,Mg[1],8);
 BlockWrite(F,C,SizeOf(C));
 BlockWrite(F,Dict^,SizeOf(TDict));
 BlockWrite(F,M^,SizeOf(TModel));
 Close(F);
 {$I+}
 OK:=(IOResult=0);
 WriteSRD:=OK;
End;

{ 0 ok, 1 erreur d'E/S, 2 format invalide }
Function ReadSRD(Const FN: String; P: PModel; D: PDict; Var C: TCfg): Integer;
Var F: File; Mg: String[8]; Rd: Word; Res: Integer;
Begin
 ReadSRD:=1;
 {$I-}
 Assign(F,FN);Reset(F,1);
 {$I+}
 If IOResult<>0 Then Exit;
 Mg[0]:=#8;
 {$I-}
 BlockRead(F,Mg[1],8,Rd);
 {$I+}
 If (Rd<>8) Or (Mg<>SRMAGIC) Then Begin Close(F);ReadSRD:=2;Exit;End;
 Res:=0;
 {$I-}
 BlockRead(F,C,SizeOf(C),Rd);If Rd<>SizeOf(C) Then Res:=2;
 If Res=0 Then Begin BlockRead(F,D^,SizeOf(TDict),Rd);If Rd<>SizeOf(TDict) Then
   Res:=2;End;
 If Res=0 Then Begin BlockRead(F,P^,SizeOf(TModel),Rd);If Rd<>SizeOf(TModel)
   Then Res:=2;End;
 Close(F);
 {$I+}
 If IOResult<>0 Then Res:=1;
 XorPass(C.Pass);
 ReadSRD:=Res;
End;

Function IsDFDFile(Const FN: String): Boolean;
Var F: File; B: Array[1..8] Of Char; Rd: Word;
Begin
 IsDFDFile:=False;
 {$I-}
 Assign(F,FN);Reset(F,1);
 {$I+}
 If IOResult<>0 Then Exit;
 {$I-}
 BlockRead(F,B,8,Rd);
 Close(F);
 {$I+}
 If IOResult<>0 Then Exit;
 IsDFDFile:=(Rd=8) And (B[1]=#7) And (Copy(B[2]+B[3]+B[4]+B[5]+B[6]+B[7]+B[8],1,
   7)='VERSION');
End;

Function ReadAnyFile(Const FN: String; P: PModel; D: PDict; Var C: TCfg):
  Integer;
Begin
 If IsDFDFile(FN) Then ReadAnyFile:=ImportDFD(FN,P,D,C)
 Else ReadAnyFile:=ReadSRD(FN,P,D,C);
End;

{ ====================================================================== }
{                  GOTO, PROPRIETES, LISTES                              }
{ ====================================================================== }

Procedure CenterOn(W: Integer; X,Y: LongInt);
Var CX1,CY1,CX2,CY2: Integer;
Begin
 CanvasRect(W,CX1,CY1,CX2,CY2);
 Wn[W].SX:=X*Wn[W].Zoom Div 100-(CX2-CX1+1) Div 2;
 Wn[W].SY:=Y*Wn[W].Zoom Div 100-(CY2-CY1+1) Div 2;
 ClampScroll(W);
End;

Procedure GotoElem(I: Integer);
Var W: Integer;
Begin
 W:=OpenFit(Mdl^.El[I].Diag);
 If W=0 Then Exit;
 ClearSel;
 Mdl^.El[I].Sel:=True;Mdl^.El[I].Hid:=False;
 CenterOn(W,Mdl^.El[I].X+Mdl^.El[I].W Div 2,Mdl^.El[I].Y+Mdl^.El[I].H Div 2);
 DrawAll;
End;

Procedure ElemProps(I: Integer);
Var K,N,Cn: Integer; Ch: Integer; S: String;
Begin
 If Mdl^.El[I].Kind=ekInfo Then Begin
  FormBegin(T5('Nom du mod@gle','Model Name','Modellname',
     'Nombre del modelo','Nome del modello'));
  FormAdd(0,T5('Nom du mod@gle','Model name','Modellname',
     'Nombre del modelo','Nome del modello'),Cfg.MName,40,'');
  FormAdd(0,T5('Cr@eateur','Creator','Ersteller','Creador','Creatore'),
     Cfg.Author,40,'');
  FormAdd(0,'Version',Cfg.Ver,10,'');
  If RunForm Then Begin
   PushUndo;
   Cfg.MName:=Frm.Val[1];Cfg.Author:=Frm.Val[2];Cfg.Ver:=Frm.Val[3];
  End;
  Exit;
 End;
 FormBegin(T5('Propri@et@es','Properties','Eigenschaften','Propiedades',
   'Propriet@r'));
 K:=Mdl^.El[I].Kind;
 If K<ekRect Then Begin
  FormAdd(0,T5('Num@ero','Number','Nummer','N@vmero','Numero'),Mdl^.El[I].Num,
    12,'');
  FormAdd(0,T5('Nom','Name','Name','Nombre','Nome'),Mdl^.El[I].Name,40,'');
  If K<>ekText Then FormAdd(0,'Description',Mdl^.El[I].Desc,40,'');
  If K=ekProc Then
   FormAdd(3,T5('Ressource','Resource','Ressource','Recurso','Risorsa'),
     IntStr(Mdl^.El[I].Res),0,IntStr(dcRes));
  If K<>ekText Then Begin
   If Cfg.UdfN[1]<>'' Then FormAdd(0,Cfg.UdfN[1],Mdl^.El[I].U1,10,'');
   If Cfg.UdfN[2]<>'' Then FormAdd(0,Cfg.UdfN[2],Mdl^.El[I].U2,10,'');
   If Cfg.UdfN[3]<>'' Then FormAdd(0,Cfg.UdfN[3],Mdl^.El[I].U3,10,'');
  End;
  If K<=ekEnt Then Begin
   FormAdd(0,T5('Nom cod@e','Coded name','Codierter Name','Nombre codificado',
     'Nome codificato'),Mdl^.El[I].Code,20,'');
   FormAdd(3,T5('Qualificatif','Qualifier','Qualifizierer','Calificador',
     'Qualificatore'),IntStr(Mdl^.El[I].Qual),0,IntStr(dcQual));
   FormAdd(3,T5('Structure','Structure','Struktur','Estructura','Struttura'),
     IntStr(Mdl^.El[I].Str),0,IntStr(dcStruct));
   FormAdd(0,'Notice',Mdl^.El[I].Note,60,'');
  End;
 End;
 FormAdd(1,T5('Couleur du trait (0=d@efaut)','Line color (0=default)',
   'Linienfarbe (0=Standard)','Color de l@jnea (0=defecto)',
   'Colore linea (0=predefinito)'),IntStr(Mdl^.El[I].Col),2,'');
 FormAdd(1,T5('Remplissage (0=d@efaut)','Fill (0=default)',
   'F@3llung (0=Standard)','Relleno (0=defecto)','Riempimento (0=predefinito)'),
   IntStr(Mdl^.El[I].Fil),2,'');
 If Not RunForm Then Exit;
 PushUndo;
 N:=1;
 If K<ekRect Then Begin
  Mdl^.El[I].Num:=Frm.Val[N];Inc(N);
  Mdl^.El[I].Name:=Frm.Val[N];Inc(N);
  If K<>ekText Then Begin Mdl^.El[I].Desc:=Frm.Val[N];Inc(N);End;
  If K=ekProc Then Begin Mdl^.El[I].Res:=ValInt(Frm.Val[N],0);Inc(N);End;
  If K<>ekText Then Begin
   If Cfg.UdfN[1]<>'' Then Begin Mdl^.El[I].U1:=Frm.Val[N];Inc(N);End;
   If Cfg.UdfN[2]<>'' Then Begin Mdl^.El[I].U2:=Frm.Val[N];Inc(N);End;
   If Cfg.UdfN[3]<>'' Then Begin Mdl^.El[I].U3:=Frm.Val[N];Inc(N);End;
  End;
  If K<=ekEnt Then Begin
   Mdl^.El[I].Code:=Frm.Val[N];Inc(N);
   Mdl^.El[I].Qual:=ValInt(Frm.Val[N],0);Inc(N);
   Mdl^.El[I].Str:=ValInt(Frm.Val[N],0);Inc(N);
   Mdl^.El[I].Note:=Frm.Val[N];Inc(N);
  End;
 End;
 Mdl^.El[I].Col:=Byte(Max2(0,Min2(16,ValInt(Frm.Val[N],0))));Inc(N);
 Mdl^.El[I].Fil:=Byte(Max2(0,Min2(16,ValInt(Frm.Val[N],0))));
 If K<ekRect Then Begin
  Cn:=Mdl^.El[I].Child;
  If (Cn>0) And Mdl^.Dg[Cn].Used Then Begin
   If Mdl^.El[I].Name<>'' Then Mdl^.Dg[Cn].Title:=Mdl^.El[I].Name Else
     Mdl^.Dg[Cn].Title:=Mdl^.El[I].Num;
  End;
  If Cfg.AutoFit And (K<>ekInfo) Then Begin
   Cn:=Length(Mdl^.El[I].Name)*8+16;
   If Cn<48 Then Cn:=48;
   If Cn>200 Then Cn:=200;
   Mdl^.El[I].W:=Cn;
  End;
 End;
 Ch:=0;S:='';
End;

Procedure FlowProps(F: Integer);
Begin
 FormBegin(T5('Propri@et@es du flux','Flow Properties','Flusseigenschaften',
   'Propiedades del flujo','Propriet@r del flusso'));
 FormAdd(0,T5('Num@ero','Number','Nummer','N@vmero','Numero'),Mdl^.Fl[F].Num,8,
   '');
 FormAdd(0,T5('Nom','Name','Name','Nombre','Nome'),Mdl^.Fl[F].Name,30,'');
 FormAdd(0,'Description',Mdl^.Fl[F].Desc,40,'');
 FormAdd(3,T5('Qualifiant','Qualifier','Qualifizierer','Calificador',
   'Qualificatore'),IntStr(Mdl^.Fl[F].Qual),0,IntStr(dcQual));
 FormAdd(3,T5('Structure','Structure','Struktur','Estructura','Struttura'),
   IntStr(Mdl^.Fl[F].Str),0,IntStr(dcStruct));
 FormAdd(4,T5('Style','Style','Stil','Estilo','Stile'),IntStr(Mdl^.Fl[F].Sty+1),
   0,T5('Angulaire|Orthogonal|Courbe','Angular|Orthogonal|Curved',
   'Eckig|Orthogonal|Kurve','Angular|Ortogonal|Curvo',
   'Angolare|Ortogonale|Curvo'));
 FormAdd(4,T5('Direction','Direction','Richtung','Direcci@pn','Direzione'),
   IntStr(Mdl^.Fl[F].Dir+1),0,T5('Vers B|Vers A|Les deux|Aucune',
   'To B|To A|Both|None','Nach B|Nach A|Beide|Keine',
   'Hacia B|Hacia A|Ambos|Ninguna','Verso B|Verso A|Entrambi|Nessuna'));
 FormAdd(4,T5('Trait','Line','Linie','L@jnea','Linea'),IntStr(Mdl^.Fl[F].Dsh+1),
   0,T5('Continu|Discontinu','Continuous|Dashed','Durchgezogen|Gestrichelt',
   'Continua|Discontinua','Continua|Tratteggiata'));
 FormAdd(1,T5('Couleur (0=d@efaut)','Color (0=default)','Farbe (0=Standard)',
   'Color (0=defecto)','Colore (0=predefinito)'),IntStr(Mdl^.Fl[F].Col),2,'');
 If Not RunForm Then Exit;
 PushUndo;
 Mdl^.Fl[F].Num:=Frm.Val[1];Mdl^.Fl[F].Name:=Frm.Val[2];
 Mdl^.Fl[F].Desc:=Frm.Val[3];Mdl^.Fl[F].Qual:=ValInt(Frm.Val[4],0);
 Mdl^.Fl[F].Str:=ValInt(Frm.Val[5],0);
 Mdl^.Fl[F].Sty:=Byte(ValInt(Frm.Val[6],1)-1);
 Mdl^.Fl[F].Dir:=Byte(ValInt(Frm.Val[7],1)-1);
 Mdl^.Fl[F].Dsh:=Byte(ValInt(Frm.Val[8],1)-1);
 Mdl^.Fl[F].Col:=Byte(Max2(0,Min2(16,ValInt(Frm.Val[9],0))));
End;

Function FlowDesc(F: Integer): String;
Var A,B: Integer; S: String;
Begin
 A:=FindEl(Mdl^.Fl[F].A);B:=FindEl(Mdl^.Fl[F].B);
 S:='';
 If (A>0) And (B>0) Then S:=' ('+Copy(ElName(A),1,14)+' > '+Copy(ElName(B),1,
   14)+')';
 FlowDesc:=Pad(Mdl^.Fl[F].Num,6)+Copy(Mdl^.Fl[F].Name,1,26)+S;
End;

Function FirstSel(D: Integer; Var IsFlow: Boolean): Integer;
Var I: Integer;
Begin
 FirstSel:=0;IsFlow:=False;
 For I:=1 To MAXEL Do
  If Mdl^.El[I].Used And Mdl^.El[I].Sel And (Mdl^.El[I].Diag=D) Then Begin
    FirstSel:=I;Exit;End;
 For I:=1 To MAXFL Do
  If Mdl^.Fl[I].Used And Mdl^.Fl[I].Sel And (Mdl^.Fl[I].Diag=D) Then Begin
    FirstSel:=I;IsFlow:=True;Exit;End;
End;

Procedure PropsOfSel;
Var I: Integer; IsF: Boolean;
Begin
 I:=FirstSel(CurDiag,IsF);
 If I=0 Then Begin
  Msg(T5('S@electionnez d''abord un objet.','Select an object first.',
    'Zuerst ein Objekt ausw@1hlen.','Seleccione primero un objeto.',
    'Selezionare prima un oggetto.'));
  Exit;
 End;
 If IsF Then FlowProps(I) Else ElemProps(I);
 DrawAll;
End;

{ ---- listes du modele ---- }

Function ListTitle(Kind,Cat: Integer): String;
Begin
 Case Kind Of
  1: ListTitle:=T5('Processus','Processes','Prozesse','Procesos','Processi');
  2: ListTitle:=T5('Flux','Flows','Fl@3sse','Flujos','Flussi');
  3: ListTitle:=T5('D@ep@ots','Stores','Speicher','Almacenes','Archivi');
  4: ListTitle:=T5('Entit@es externes','External Entities','Externe Entit@1ten',
    'Entidades externas','Entit@r esterne');
  5: ListTitle:=T5('Diagrammes','Diagrams','Diagramme','Diagramas','Diagrammi');
  Else Case Cat Of
   dcRes: ListTitle:=T5('Ressources','Resources','Ressourcen','Recursos',
     'Risorse');
   dcQual: ListTitle:=T5('Qualificatifs','Qualifiers','Qualifizierer',
     'Calificadores','Qualificatori');
   dcDom: ListTitle:=T5('Domaines','Domains','Dom@1nen','Dominios','Domini');
   dcType: ListTitle:=T5('Types de donn@ees','Data Types','Datentypen',
     'Tipos de datos','Tipi di dati');
   dcComm: ListTitle:=T5('Items communs','Common Items','Gemeinsame Elemente',
     'Elementos comunes','Elementi comuni');
   dcStruct: ListTitle:=T5('Structures de donn@ees','Data Structures',
     'Datenstrukturen','Estructuras de datos','Strutture dati');
   dcTarget: ListTitle:=T5('Syst@gmes cibles','Target Systems','Zielsysteme',
     'Sistemas de destino','Sistemi di destinazione');
   dcRule: ListTitle:=T5('R@gles d''affaires','Business Rules',
     'Gesch@1ftsregeln','Reglas de negocio','Regole di business');
   dcEvent: ListTitle:=T5('Ev@enements','Events','Ereignisse','Eventos',
     'Eventi');
   dcCarac: ListTitle:=T5('Caract@eristiques d''une composante',
     'Component Characteristics','Komponentenmerkmale',
     'Caracter@jsticas de un componente','Caratteristiche di un componente');
   dcCorr: ListTitle:=T5('Cat@egories de correspondance','Mapping Categories',
     'Zuordnungskategorien','Categor@jas de correspondencia',
     'Categorie di corrispondenza');
   dcSet: ListTitle:=T5('Ensembles de composantes','Component Sets',
     'Komponentenmengen','Conjuntos de componentes','Insiemi di componenti');
   dcCat: ListTitle:=T5('Cat@egories de composantes','Component Categories',
     'Komponentenkategorien','Categor@jas de componentes',
     'Categorie di componenti');
   dcComp: ListTitle:=T5('Composantes','Components','Komponenten','Componentes',
     'Componenti');
   Else ListTitle:=T5('Sites','Locations','Standorte','Ubicaciones','Sedi');
  End;
 End;
End;

Procedure BuildList(Kind,Cat: Integer);
Var I,N: Integer; Ek: Integer;
Begin
 TLClear;
 Case Kind Of
  1,3,4: Begin
    Ek:=ekProc;If Kind=3 Then Ek:=ekStore;If Kind=4 Then Ek:=ekEnt;
    For I:=1 To MAXEL Do
     If Mdl^.El[I].Used And (Mdl^.El[I].Kind=Ek) Then Begin
      TLAdd(Pad(Mdl^.El[I].Num,9)+Pad(Mdl^.El[I].Name,
        26)+' ['+Copy(DiagTitle(Mdl^.El[I].Diag),1,12)+']');
      LRef[TLN]:=I;
     End;
   End;
  2: For I:=1 To MAXFL Do
      If Mdl^.Fl[I].Used Then Begin TLAdd(FlowDesc(I));LRef[TLN]:=I;End;
  5: Begin
    N:=0;
    For I:=1 To MAXDG Do
     If Mdl^.Dg[I].Used Then Begin
      Inc(N);TLAdd(Pad(IntStr(N),4)+Pad(Mdl^.Dg[I].Title,40));LRef[TLN]:=I;
     End;
   End;
  Else For I:=1 To MAXDE Do
        If Dict^[Cat,I].Name<>'' Then Begin
         TLAdd(Pad(Dict^[Cat,I].Name,22)+Dict^[Cat,I].Desc);LRef[TLN]:=I;
        End;
 End;
End;

Procedure DictEdit(Cat,Slot: Integer);
Var NewS: Boolean;
Begin
 NewS:=(Slot=0);
 If NewS Then Begin
  For Slot:=1 To MAXDE Do If Dict^[Cat,Slot].Name='' Then Begin
   FormBegin(ListTitle(6,Cat));
   FormAdd(0,T5('Nom','Name','Name','Nombre','Nome'),'',20,'');
   FormAdd(0,'Description','',44,'');
   If RunForm Then Begin
    If TrimStr(Frm.Val[1])<>'' Then Begin
     Dict^[Cat,Slot].Name:=TrimStr(Frm.Val[1]);Dict^[Cat,Slot].Desc:=Frm.Val[2];
       Modified:=True;
    End;
   End;
   Exit;
  End;
  Msg(T5('Liste pleine.','List is full.','Liste ist voll.','Lista llena.',
    'Elenco pieno.'));
  Exit;
 End;
 FormBegin(ListTitle(6,Cat));
 FormAdd(0,T5('Nom','Name','Name','Nombre','Nome'),Dict^[Cat,Slot].Name,20,'');
 FormAdd(0,'Description',Dict^[Cat,Slot].Desc,44,'');
 If RunForm Then Begin
  If TrimStr(Frm.Val[1])<>'' Then Begin
   Dict^[Cat,Slot].Name:=TrimStr(Frm.Val[1]);Dict^[Cat,Slot].Desc:=Frm.Val[2];
     Modified:=True;
  End;
 End;
End;

Procedure ModelList(Kind,Cat: Integer);
Var Sel,R,I,Ref: Integer; Btns: String; Done: Boolean;
Begin
 Sel:=1;Done:=False;
 Repeat
  BuildList(Kind,Cat);
  If TLN=0 Then Begin TLAdd(T5('(aucun)','(none)','(keine)','(ninguno)',
    '(nessuno)'));LRef[1]:=0;End;
  Case Kind Of
   1,2,3,4: Btns:=T5('Aller @a|Propri@et@es...|Supprimer|Fermer',
     'Go to|Properties...|Delete|Close',
     'Gehe zu|Eigenschaften...|L@2schen|Schlie@7en',
     'Ir a|Propiedades...|Borrar|Cerrar','Vai a|Propriet@r...|Elimina|Chiudi');
   5: Btns:=T5('Ouvrir|Supprimer|Fermer','Open|Delete|Close',
     '@2ffnen|L@2schen|Schlie@7en','Abrir|Borrar|Cerrar','Apri|Elimina|Chiudi');
   Else Btns:=T5('Ajouter...|Modifier...|Supprimer|Fermer',
     'Add...|Edit...|Delete|Close',
     'Hinzuf@3gen...|@4ndern...|L@2schen|Schlie@7en',
     'A@nadir...|Modificar...|Borrar|Cerrar',
     'Aggiungi...|Modifica...|Elimina|Chiudi');
  End;
  R:=ListBox(ListTitle(Kind,Cat),Btns,Sel);
  Ref:=0;
  If (Sel>=1) And (Sel<=TLN) Then Ref:=LRef[Sel];
  Case Kind Of
   1,2,3,4: Case R Of
     1: If Ref>0 Then Begin
         If Kind=2 Then Begin
          I:=OpenFit(Mdl^.Fl[Ref].Diag);
          ClearSel;Mdl^.Fl[Ref].Sel:=True;
         End Else GotoElem(Ref);
         Done:=True;
        End;
     2: If Ref>0 Then Begin If Kind=2 Then FlowProps(Ref) Else ElemProps(Ref);
       End;
     3: If Ref>0 Then Begin
         If MsgBox(T5('Supprimer cet objet ?','Delete this object?',
           'Dieses Objekt l@2schen?','@?Borrar este objeto?',
           'Eliminare questo oggetto?'),4)=1 Then Begin
          PushUndo;
          If Kind=2 Then Mdl^.Fl[Ref].Used:=False Else DelEl(Ref);
          FixWindows;
         End;
        End;
     Else Done:=True;
    End;
   5: Case R Of
     1: If Ref>0 Then Begin OpenFit(Ref);Done:=True;End;
     2: If Ref>0 Then Begin
         If Mdl^.Dg[Ref].Parent=0 Then
          Msg(T5('Le diagramme racine ne peut pas @etre supprim@e.',
            'The root diagram cannot be deleted.',
            'Das Wurzeldiagramm kann nicht gel@2scht werden.',
            'El diagrama ra@jz no se puede borrar.',
            'Il diagramma radice non pu@m essere eliminato.'))
         Else If MsgBox(T5('Supprimer ce diagramme et ses sous-diagrammes ?',
           'Delete this diagram and its sub-diagrams?',
           'Dieses Diagramm und seine Unterdiagramme l@2schen?',
           '@?Borrar este diagrama y sus subdiagramas?',
           'Eliminare questo diagramma e i sottodiagrammi?'),4)=1 Then Begin
          PushUndo;
          I:=FindEl(Mdl^.Dg[Ref].Parent);
          If I>0 Then Mdl^.El[I].Child:=0;
          DelDiag(Ref);
         End;
        End;
     Else Done:=True;
    End;
   Else Case R Of
     1: DictEdit(Cat,0);
     2: If Ref>0 Then DictEdit(Cat,Ref);
     3: If Ref>0 Then Begin
         If MsgBox(T5('Supprimer cet @el@ement ?','Delete this entry?',
           'Diesen Eintrag l@2schen?','@?Borrar esta entrada?',
           'Eliminare questa voce?'),4)=1 Then Begin
          Dict^[Cat,Ref].Name:='';Dict^[Cat,Ref].Desc:='';
          If Cat=dcRes Then
           For I:=1 To MAXEL Do If Mdl^.El[I].Res=Ref Then Mdl^.El[I].Res:=0;
          If Cat=dcQual Then
           For I:=1 To MAXFL Do If Mdl^.Fl[I].Qual=Ref Then Mdl^.Fl[I].Qual:=0;
          Modified:=True;
         End;
        End;
     Else Done:=True;
    End;
  End;
  If R=0 Then Done:=True;
 Until Done;
 DrawAll;
End;

{ ---- descriptions ---- }

Procedure CmdModelDesc;
Var R,I: Integer; Found: Boolean;
Begin
 FormBegin(T5('Description du mod@gle','Model Description','Modellbeschreibung',
   'Descripci@pn del modelo','Descrizione del modello'));
 FormAdd(0,T5('Nom du mod@gle','Model name','Modellname','Nombre del modelo',
   'Nome del modello'),Cfg.MName,40,'');
 FormAdd(0,'Description',Cfg.MDesc,60,'');
If RunForm Then Begin
  Cfg.MName:=Frm.Val[1];Cfg.MDesc:=Frm.Val[2];Modified:=True;
  R:=RootDiag;Found:=False;
  For I:=1 To MAXEL Do
   If Mdl^.El[I].Used And (Mdl^.El[I].Kind=ekInfo) Then Found:=True;
  If (R>0) And Not Found Then Begin
   PushUndo;
   I:=NewEl(ekInfo,R,Mdl^.Dg[R].W Div 2,Mdl^.Dg[R].H-70);
  End;
 End;
End;

Procedure CmdProjDesc;
Begin
 FormBegin(T5('Description du projet','Project Description',
   'Projektbeschreibung','Descripci@pn del proyecto',
   'Descrizione del progetto'));
 FormAdd(0,T5('Nom du projet','Project name','Projektname',
   'Nombre del proyecto','Nome del progetto'),Cfg.ProjName,40,'');
 FormAdd(0,T5('Auteur','Author','Autor','Autor','Autore'),Cfg.Author,40,'');
 FormAdd(0,'Version',Cfg.Ver,10,'');
 FormAdd(0,'Description',Cfg.Desc1,60,'');
 FormAdd(0,'Description',Cfg.Desc2,60,'');
 If RunForm Then Begin
  Cfg.ProjName:=Frm.Val[1];Cfg.Author:=Frm.Val[2];Cfg.Ver:=Frm.Val[3];
  Cfg.Desc1:=Frm.Val[4];Cfg.Desc2:=Frm.Val[5];Modified:=True;
 End;
End;

Procedure CmdUdf;
Var I: Integer;
Begin
 FormBegin(T5('Champs utilisateur','User Defined Fields',
   'Benutzerdefinierte Felder','Campos definidos por el usuario',
   'Campi definiti dall''utente'));
 For I:=1 To 3 Do
  FormAdd(0,T5('Champ ','Field ','Feld ','Campo ','Campo ')+IntStr(I),
    Cfg.UdfN[I],16,'');
 If RunForm Then Begin
  For I:=1 To 3 Do Cfg.UdfN[I]:=Frm.Val[I];
  Modified:=True;
 End;
End;

{ ---- rapports ---- }

Procedure TreeLines(D,Lev: Integer);
Var I: Integer; S: String;
Begin
 For I:=1 To MAXEL Do
  If Mdl^.El[I].Used And (Mdl^.El[I].Diag=D) And (Mdl^.El[I].Kind=ekProc) Then
    Begin
   S:='';
   If Lev>0 Then S:=Copy('                                        ',1,Lev*3);
   TLAdd(S+Mdl^.El[I].Num+' '+Mdl^.El[I].Name);
   LRef[TLN]:=I;
   If (Mdl^.El[I].Child>0) And Mdl^.Dg[Mdl^.El[I].Child].Used Then
     TreeLines(Mdl^.El[I].Child,Lev+1);
  End;
End;

Function Dbl(Const S: String): String;
Var R: String; I: Integer;
Begin
 R:='';
 For I:=1 To Length(S) Do R:=R+'=';
 Dbl:=R;
End;

Procedure GenReport(K: Integer);
Var I,J,R: Integer; T: String;
Begin
 TLClear;
 Case K Of
  1: Begin
    T:=T5('Liste des processus','Process list','Prozessliste',
      'Lista de procesos','Elenco dei processi');
    TLAdd(T);TLAdd(Dbl(T));
    For I:=1 To MAXEL Do
     If Mdl^.El[I].Used And (Mdl^.El[I].Kind=ekProc) Then
      TLAdd(Pad(Mdl^.El[I].Num,10)+Pad(Mdl^.El[I].Name,34)+Pad(DictLabel(dcRes,
        Mdl^.El[I].Res),16)+DiagTitle(Mdl^.El[I].Diag));
   End;
  2: Begin
    T:=T5('Liste des flux','Flow list','Flussliste','Lista de flujos',
      'Elenco dei flussi');
    TLAdd(T);TLAdd(Dbl(T));
    For I:=1 To MAXFL Do If Mdl^.Fl[I].Used Then
      TLAdd(FlowDesc(I)+' ['+DictName(dcQual,Mdl^.Fl[I].Qual)+']');
   End;
  3: Begin
    T:=T5('Entrep@ots et entit@es externes','Stores and external entities',
      'Speicher und externe Entit@1ten','Almacenes y entidades externas',
      'Archivi ed entit@r esterne');
    TLAdd(Dc(T));TLAdd(Dbl(Dc(T)));
    For I:=1 To MAXEL Do
     If Mdl^.El[I].Used And (Mdl^.El[I].Kind In [ekStore,ekEnt]) Then
      TLAdd(Pad(Mdl^.El[I].Num,10)+Pad(Mdl^.El[I].Name,34)+Mdl^.El[I].Desc);
   End;
  4: Begin
    T:=T5('Dictionnaire de donn@ees','Data dictionary','Datenw@2rterbuch',
      'Diccionario de datos','Dizionario dati');
    TLAdd(T);TLAdd(Dbl(T));
    For J:=1 To NCAT Do Begin
     R:=0;
     For I:=1 To MAXDE Do If Dict^[J,I].Name<>'' Then Inc(R);
     If R>0 Then Begin
      TLAdd('');TLAdd('['+ListTitle(6,J)+']');
      For I:=1 To MAXDE Do
       If Dict^[J,I].Name<>'' Then TLAdd('  '+Pad(Dict^[J,I].Name,22)+Dict^[J,
         I].Desc);
     End;
    End;
   End;
  Else Begin
    T:=T5('Arbre des processus','Process tree','Prozessbaum',
      '@rrbol de procesos','Albero dei processi');
    TLAdd(T);TLAdd(Dbl(T));
    R:=RootDiag;
    If R>0 Then TreeLines(R,0);
   End;
 End;
 If TLN=0 Then TLAdd('-');
End;

Procedure ShowReport(K: Integer);
Begin
 GenReport(K);
 ShowText(T5('Rapport','Report','Bericht','Informe','Rapporto'));
End;

Procedure CmdReport;
Begin
 FormBegin(T5('Rapport','Report','Bericht','Informe','Rapporto'));
 FormAdd(4,T5('Type de rapport','Report type','Berichtstyp','Tipo de informe',
   'Tipo di rapporto'),'1',0,
   T5('Processus|Flux|Entrep@ots et entit@es|Dictionnaire|Arbre',
     'Processes|Flows|Stores and entities|Dictionary|Tree',
     'Prozesse|Fl@3sse|Speicher und Entit@1ten|W@2rterbuch|Baum',
     'Procesos|Flujos|Almacenes y entidades|Diccionario|@rrbol',
     'Processi|Flussi|Archivi ed entit@r|Dizionario|Albero'));
 If RunForm Then ShowReport(ValInt(Frm.Val[1],1));
End;

{ ---- verification d'integrite ---- }

Function FlowCount(Id: Integer; Var NIn,NOut: Integer): Integer;
Var I: Integer;
Begin
 NIn:=0;NOut:=0;
 For I:=1 To MAXFL Do
  If Mdl^.Fl[I].Used Then Begin
   If Mdl^.Fl[I].A=Id Then Inc(NOut);
   If Mdl^.Fl[I].B=Id Then Inc(NIn);
  End;
 FlowCount:=NIn+NOut;
End;

Procedure CmdVerify;
Var I,J,NI,NO,Bad: Integer; S: String;
Begin
 TLClear;Bad:=0;
 TLAdd(T5('V@erification de l''int@egrit@e','Integrity check',
   'Integrit@1tspr@3fung','Verificaci@pn de integridad',
   'Verifica di integrit@r'));
 TLAdd('');
 For I:=1 To MAXEL Do
  If Mdl^.El[I].Used Then Begin
   S:=Mdl^.El[I].Num+' '+Mdl^.El[I].Name;
   FlowCount(Mdl^.El[I].Id,NI,NO);
   If Mdl^.El[I].Kind=ekProc Then Begin
    If Mdl^.El[I].Name='' Then Begin Inc(Bad);
      TLAdd(Mdl^.El[I].Num+' : '+T5('processus sans nom','process without name',
      'Prozess ohne Namen','proceso sin nombre','processo senza nome'));End;
    If (NI=0) And (NO>0) Then Begin Inc(Bad);
      TLAdd(S+' : '+T5('aucune entr@ee (miracle)','no input (miracle)',
      'keine Eingabe','sin entradas','nessun ingresso'));End;
    If (NO=0) And (NI>0) Then Begin Inc(Bad);
      TLAdd(S+' : '+T5('aucune sortie (trou noir)','no output (black hole)',
      'keine Ausgabe','sin salidas','nessuna uscita'));End;
    If (NI=0) And (NO=0) Then Begin Inc(Bad);TLAdd(S+' : '+T5('aucun flux',
      'no flows','keine Fl@3sse','sin flujos','nessun flusso'));End;
    If (Mdl^.El[I].Child>0) And Mdl^.Dg[Mdl^.El[I].Child].Used Then Begin
     J:=0;
     For NI:=1 To MAXEL Do
      If Mdl^.El[NI].Used And (Mdl^.El[NI].Diag=Mdl^.El[I].Child) Then Inc(J);
     If J=0 Then Begin Inc(Bad);TLAdd(S+' : '+T5('diagramme enfant vide',
       'empty child diagram','leeres Unterdiagramm','diagrama hijo vac@jo',
       'diagramma figlio vuoto'));End;
    End;
   End Else If (Mdl^.El[I].Kind<>ekText) And (Mdl^.El[I].Kind<>ekInfo)
      And (NI+NO=0) Then Begin
    Inc(Bad);TLAdd(S+' : '+T5('objet non connect@e','unconnected object',
      'nicht verbundenes Objekt','objeto no conectado',
      'oggetto non collegato'));
   End;
   For J:=I+1 To MAXEL Do
    If Mdl^.El[J].Used And (Mdl^.El[J].Kind=Mdl^.El[I].Kind) And
      (Mdl^.El[J].Num=Mdl^.El[I].Num)
       And (Mdl^.El[I].Kind=ekProc) Then Begin
     Inc(Bad);TLAdd(Mdl^.El[I].Num+' : '+T5('num@ero en double',
       'duplicate number','doppelte Nummer','n@vmero duplicado',
       'numero duplicato'));
    End;
  End;
 For I:=1 To MAXFL Do
  If Mdl^.Fl[I].Used Then Begin
   If (FindEl(Mdl^.Fl[I].A)=0) Or (FindEl(Mdl^.Fl[I].B)=0) Then Begin
    Inc(Bad);TLAdd(Mdl^.Fl[I].Num+' : '+T5('flux avec extr@emit@e manquante',
      'flow with missing end','Fluss mit fehlendem Ende',
      'flujo con extremo faltante','flusso con estremit@r mancante'));
   End Else If Mdl^.Fl[I].Name='' Then Begin
    Inc(Bad);TLAdd(Mdl^.Fl[I].Num+' : '+T5('flux sans nom','flow without name',
      'Fluss ohne Namen','flujo sin nombre','flusso senza nome'));
   End;
  End;
 TLAdd('');
 If Bad=0 Then TLAdd(T5('Aucun probl@gme d@etect@e.','No problem found.',
   'Keine Probleme gefunden.','No se encontraron problemas.',
   'Nessun problema rilevato.'))
 Else TLAdd(IntStr(Bad)+' '+T5('probl@gme(s) d@etect@e(s).','problem(s) found.',
   'Problem(e) gefunden.','problema(s) encontrado(s).',
   'problema/i rilevato/i.'));
 ShowText(T5('V@erifier l''int@egrit@e','Verify Integrity',
   'Integrit@1t pr@3fen','Verificar integridad','Verifica integrit@r'));
End;

Procedure CmdCleanup;
Var I,N,NI,NO: Integer;
Begin
 If MsgBox(T5('Supprimer les flux orphelins et les objets inutiles ?',
   'Remove orphan flows and unused objects?',
   'Verwaiste Fl@3sse und unn@2tige Objekte entfernen?',
   '@?Eliminar flujos hu@erfanos y objetos innecesarios?',
   'Rimuovere flussi orfani e oggetti inutili?'),4)<>1 Then Exit;
 PushUndo;N:=0;
 For I:=1 To MAXFL Do
  If Mdl^.Fl[I].Used And ((FindEl(Mdl^.Fl[I].A)=0) Or (FindEl(Mdl^.Fl[I].B)=0))
    Then Begin
   Mdl^.Fl[I].Used:=False;Inc(N);
  End;
 For I:=1 To MAXEL Do
  If Mdl^.El[I].Used And (Mdl^.El[I].Kind In [ekStore,ekEnt]) Then Begin
   FlowCount(Mdl^.El[I].Id,NI,NO);
   If (NI+NO=0) And (Mdl^.El[I].Name=Mdl^.El[I].Num) Then Begin
     Mdl^.El[I].Used:=False;Inc(N);End;
  End;
 Msg(IntStr(N)+' '+T5('objet(s) supprim@e(s).','object(s) removed.',
   'Objekt(e) entfernt.','objeto(s) eliminado(s).','oggetto/i rimosso/i.'));
End;

{ ====================================================================== }
{                  COMMANDES DE L'APPLICATION                            }
{ ====================================================================== }

{ ---- nouveau modele ---- }

Procedure InitDocContent;
Var D,E,W: Integer;
Begin
 FlushUndo;
 FillChar(Mdl^,SizeOf(TModel),0);
 Mdl^.NextId:=1;Mdl^.NextZ:=1;
 DefaultDict;
 DefaultCfg;
 D:=NewDiag(0,T5('Contexte','Context','Kontext','Contexto','Contesto'));
 E:=NewEl(ekInfo,D,360,414);
 FileN:='';Named:=False;Modified:=False;FromDFD:=False;
 TreeOpen:=False;
 WMax:=True;
 W:=OpenWin(D);
 If W>0 Then FitWin(W);
End;

Procedure TooManyDocs;
Begin
 Msg(T5('Nombre maximal de mod@gles ouverts atteint.',
  'Maximum number of open models reached.',
  'Maximale Anzahl offener Modelle erreicht.',
  'N@vmero m@rximo de modelos abiertos alcanzado.',
  'Numero massimo di modelli aperti raggiunto.'));
End;

Function NewDocument: Boolean;
Begin
 NewDocument:=False;
 If NewDocSlot=0 Then Begin
  If CurDoc>0 Then TooManyDocs;
  Exit;
 End;
 InitDocContent;
 NewDocument:=True;
End;

Var ImpStats: String[120];

Function ConfirmSave: Integer;     { 1 oui, 2 non, 3 annuler }
Begin
 If Not Modified Then Begin ConfirmSave:=2;Exit;End;
 ConfirmSave:=MsgBox(T5('Enregistrer les modifications ?','Save changes?',
   '@4nderungen speichern?','@?Guardar los cambios?','Salvare le modifiche?'),
   3);
End;

Function DoSaveAs: Boolean;
Var S: String;
Begin
 DoSaveAs:=False;
 If FileN<>'' Then S:=ChangeExt(FileN,'SRD') Else S:=FileTitle+'.SRD';
 If Not FileDlg(T5('Enregistrer sous','Save As','Speichern unter',
   'Guardar como','Salva con nome'),FtOne(T5('Mod@gles SolderRun',
   'SolderRun models','SolderRun-Modelle','Modelos SolderRun',
   'Modelli SolderRun'),'SRD'),True,S) Then Exit;
 S:=AddExt(TrimStr(S),'SRD');
 If FileExists(S) And (S<>FileN) Then
  If MsgBox(T5('Le fichier existe d@ej@a. Le remplacer ?',
    'The file already exists. Replace it?',
    'Die Datei existiert bereits. Ersetzen?',
    'El archivo ya existe. @?Reemplazarlo?',
    'Il file esiste gi@a. Sostituirlo?'),4)<>1 Then Exit;
 If WriteSRD(S,Mdl) Then Begin
  FileN:=S;Named:=True;Modified:=False;FromDFD:=False;DoSaveAs:=True;
  AddRecent(S);
 End Else Msg(T5('Erreur d''@ecriture du fichier.','File write error.',
   'Fehler beim Schreiben der Datei.','Error al escribir el archivo.',
   'Errore di scrittura del file.'));
End;

Function DoSave: Boolean;
Begin
 If (FileN='') Or FromDFD Then Begin DoSave:=DoSaveAs;Exit;End;
 If WriteSRD(FileN,Mdl) Then Begin Modified:=False;DoSave:=True;End
 Else Begin
  Msg(T5('Erreur d''@ecriture du fichier.','File write error.',
    'Fehler beim Schreiben der Datei.','Error al escribir el archivo.',
    'Errore di scrittura del file.'));
  DoSave:=False;
 End;
End;

Procedure CloseDocWindows(N: Integer);
Var I: Integer;
Begin
 For I:=1 To MAXWIN Do
  If Wn[I].Used And (Wn[I].Doc=N) Then CloseWin(I);
End;

Procedure ResetWindows;
Var W,R: Integer;
Begin
 CloseDocWindows(CurDoc);
 WMax:=True;
 R:=RootDiag;
 If R>0 Then Begin
  W:=OpenFit(R);
  If W>0 Then FitWin(W);
  If (W>0) And (Wn[W].Zoom>100) Then Begin
   Wn[W].Zoom:=100;ClampScroll(W);
  End;
  If (W>0) And (Wn[W].Zoom<50) Then SetZoom(W,50);
 End;
End;

Function PickFile(Var FN: String): Boolean;
{ boite Ouvrir de PM : unites, repertoires, fichiers, type de fichier }
Begin
 FN:='';
 PickFile:=FileDlg(T5('Ouvrir','Open','@5ffnen','Abrir','Apri'),FtModel,False,
   FN);
End;

Procedure LoadFile(FN: String);
Var T: PModel; TD: PDict; TC: TCfg; Res: Integer; PW: String;
Begin
 If Not FileExists(FN) Then Begin
  If FileExists(FN+'.SRD') Then FN:=FN+'.SRD'
  Else If FileExists(FN+'.DFD') Then FN:=FN+'.DFD'
  Else Begin Msg(T5('Fichier introuvable.','File not found.',
    'Datei nicht gefunden.','Archivo no encontrado.','File non trovato.'));Exit;
    End;
 End;
 New(T);New(TD);
 Res:=ReadAnyFile(FN,T,TD,TC);
 If Res=0 Then Begin
  If TC.Pass<>'' Then Begin
   PW:='';
   FormBegin(T5('Mot de passe','Password','Passwort','Contrase@na','Password'));
   FormAdd(0,T5('Mot de passe','Password','Passwort','Contrase@na','Password'),
     '',12,'');
   If Not RunForm Then Res:=3
   Else If Frm.Val[1]<>TC.Pass Then Begin
    Msg(T5('Mot de passe incorrect.','Wrong password.','Falsches Passwort.',
      'Contrase@na incorrecta.','Password errata.'));Res:=3;
   End;
  End;
 End;
 If Res=0 Then Begin
  If (CurDoc>0) And (FileN='') And Not Modified Then Begin
   CloseDocWindows(CurDoc);
   FlushUndo;
  End Else If NewDocSlot=0 Then Begin
   TooManyDocs;Res:=3;
  End;
 End;
 If Res=0 Then Begin
  Mdl^:=T^;Dict^:=TD^;Cfg:=TC;
  FileN:=FN;Named:=True;Modified:=False;FromDFD:=IsDFDFile(FN);
  AddRecent(FN);
  TreeOpen:=False;
  ResetWindows;
  If FromDFD Then Msg(T5('Fichier SolderRun (.DFD) import@e : ',
    'SolderRun (.DFD) file imported: ','SolderRun-Datei (.DFD) importiert: ',
    'Archivo SolderRun (.DFD) importado: ',
    'File SolderRun (.DFD) importato: ')+ImpStats+'~'+T5('Positions des '+
    'processus lues ; autres objets plac@es automatiquement. Utilisez '+
    'Enregistrer sous (.SRD).',
    'Process positions read; other objects placed automatically. Use Save As '+
    '(.SRD).','Prozesspositionen gelesen; andere Objekte automatisch '+
    'platziert. Zum Speichern Speichern unter (.SRD) verwenden.',
    'Posiciones de procesos le@jdas; otros objetos colocados '+
    'autom@rticamente. Use Guardar como (.SRD).',
    'Posizioni dei processi lette; altri oggetti posizionati automaticamente.'+
    ' Usare Salva con nome (.SRD).'));
 End Else If Res=1 Then
  Msg(T5('Erreur de lecture du fichier.','File read error.',
    'Fehler beim Lesen der Datei.','Error al leer el archivo.',
    'Errore di lettura del file.'))
 Else If Res=2 Then
  Msg(T5('Format de fichier invalide.','Invalid file format.',
    'Ung@3ltiges Dateiformat.','Formato de archivo no v@rlido.',
    'Formato di file non valido.'))
 Else If Res=4 Then
  Msg(T5('Fichier .DFD reconnu, mais aucun diagramme exploitable n''a @et@e '+
    'trouv@e.','DFD file recognised, but no usable diagram was found.',
    'DFD-Datei erkannt, aber kein verwendbares Diagramm gefunden.',
    'Archivo DFD reconocido, pero no se encontr@p ning@vn diagrama utilizable.',
    'File DFD riconosciuto, ma nessun diagramma utilizzabile trovato.'))
 Else If Res=5 Then
  Msg(T5('Fichier .DFD trop volumineux pour cette version (maximum 64 Ko).',
    'DFD file too large for this version (64 KB maximum).',
    'DFD-Datei zu gro@7 f@3r diese Version (maximal 64 KB).',
    'Archivo DFD demasiado grande para esta versi@pn (m@rximo 64 KB).',
    'File DFD troppo grande per questa versione (massimo 64 KB).'));
 Dispose(TD);Dispose(T);
 DrawAll;
End;

Procedure CmdNew;
Begin
 If NewDocument Then DrawAll;
End;

Procedure CmdOpen;
Var FN: String;
Begin
 If PickFile(FN) Then LoadFile(FN);
 DrawAll;
End;

{ ferme le modele N (demande l'enregistrement) ; False si annule }
Function CloseDoc(N: Integer): Boolean;
Var I,Top: Integer; R: Integer;
Begin
 CloseDoc:=False;
 Top:=0;
 For I:=1 To WCnt Do If Wn[WZo[I]].Doc=N Then Top:=WZo[I];
 If Top>0 Then WinToFront(Top) Else SelectDoc(N);
 R:=ConfirmSave;
 If R=1 Then Begin If Not DoSave Then Exit;End
 Else If R=3 Then Exit;
 CloseDocWindows(N);
 FreeCurDoc;
 If WCnt>0 Then WinToFront(WZo[WCnt])
 Else If Not NewDocument Then Begin End;
 CloseDoc:=True;
End;

Procedure CmdQuit;
Var I: Integer; Ok: Boolean;
Begin
 Ok:=True;
 For I:=1 To MAXDOC Do
  If Ok And Docs[I].Used Then Ok:=CloseDoc(I);
 If Ok Then Quit:=True Else DrawAll;
End;

Function DocWinCount(N: Integer): Integer;
Var I,K: Integer;
Begin
 K:=0;
 For I:=1 To MAXWIN Do If Wn[I].Used And (Wn[I].Doc=N) Then Inc(K);
 DocWinCount:=K;
End;

Procedure CmdCloseWin;
Var W: Integer;
Begin
 W:=ActiveWin;
 If W=0 Then Exit;
 If DocWinCount(Wn[W].Doc)>1 Then Begin
  CloseWin(W);
  If WCnt>0 Then WinToFront(WZo[WCnt]);
 End Else Begin
  If Not CloseDoc(Wn[W].Doc) Then Exit;
 End;
 DrawAll;
End;

Procedure CmdCloseAll;
Var I: Integer; Ok: Boolean;
Begin
 Ok:=True;
 For I:=1 To MAXDOC Do
  If Ok And Docs[I].Used Then Ok:=CloseDoc(I);
 DrawAll;
End;

{ ---- edition ---- }

Procedure DelSel;
Var I,D: Integer;
Begin
 D:=CurDiag;
 If (D=0) Or (SelCount(D)=0) Then Exit;
 PushUndo;
 For I:=1 To MAXFL Do
  If Mdl^.Fl[I].Used And Mdl^.Fl[I].Sel And (Mdl^.Fl[I].Diag=D) Then
    Mdl^.Fl[I].Used:=False;
 For I:=1 To MAXEL Do
  If Mdl^.El[I].Used And Mdl^.El[I].Sel And (Mdl^.El[I].Diag=D) Then DelEl(I);
 FixWindows;
End;

Procedure SelectByName;
Var S: String; D,I,N: Integer;
Begin
 D:=CurDiag;If D=0 Then Exit;
 S:='';
 If Not InputBox(T5('S@electionner','Select','Ausw@1hlen','Seleccionar',
   'Seleziona'),
    T5('Nom contenant :','Name containing:','Name enth@1lt:',
      'Nombre que contiene:','Nome contenente:'),S,30) Then Exit;
 S:=Upper(TrimStr(S));
 ClearSel;N:=0;
 For I:=1 To MAXEL Do
  If Mdl^.El[I].Used And (Mdl^.El[I].Diag=D) And Not Mdl^.El[I].Hid And (Pos(S,
    Upper(Mdl^.El[I].Name))>0) Then Begin
   Mdl^.El[I].Sel:=True;Inc(N);
  End;
 For I:=1 To MAXFL Do
  If Mdl^.Fl[I].Used And (Mdl^.Fl[I].Diag=D) And Not Mdl^.Fl[I].Hid And (Pos(S,
    Upper(Mdl^.Fl[I].Name))>0) Then Begin
   Mdl^.Fl[I].Sel:=True;Inc(N);
  End;
 StatMsg:=IntStr(N)+' '+T5('objet(s) s@electionn@e(s)','object(s) selected',
   'Objekt(e) ausgew@1hlt','objeto(s) seleccionado(s)',
   'oggetto/i selezionato/i');
End;

Procedure GotoPage;
Var I,K,N: Integer;
Begin
 FormBegin(T5('Aller @a la page','Go to Page','Gehe zu Seite','Ir a p@rgina',
   'Vai a pagina'));
 FormAdd(1,T5('Page (1-','Page (1-','Seite (1-','P@rgina (1-',
   'Pagina (1-')+IntStr(DiagCount)+')','1',4,'');
 If Not RunForm Then Exit;
 N:=ValInt(Frm.Val[1],1);K:=0;
 For I:=1 To MAXDG Do
  If Mdl^.Dg[I].Used Then Begin
   Inc(K);
   If K=N Then Begin OpenFit(I);Exit;End;
  End;
End;

Procedure AlignSel(Cm: Integer);
Var D,I,N: Integer; MinX,MaxR,MinY,MaxB: LongInt;
Begin
 D:=CurDiag;
 If SelElCount(D)<2 Then Exit;
 PushUndo;
 MinX:=32000;MaxR:=-32000;MinY:=32000;MaxB:=-32000;
 For I:=1 To MAXEL Do
  If Mdl^.El[I].Used And Mdl^.El[I].Sel And (Mdl^.El[I].Diag=D) Then Begin
   If Mdl^.El[I].X<MinX Then MinX:=Mdl^.El[I].X;
   If Mdl^.El[I].X+Mdl^.El[I].W>MaxR Then MaxR:=Mdl^.El[I].X+Mdl^.El[I].W;
   If Mdl^.El[I].Y<MinY Then MinY:=Mdl^.El[I].Y;
   If Mdl^.El[I].Y+Mdl^.El[I].H>MaxB Then MaxB:=Mdl^.El[I].Y+Mdl^.El[I].H;
  End;
 For I:=1 To MAXEL Do
  If Mdl^.El[I].Used And Mdl^.El[I].Sel And (Mdl^.El[I].Diag=D) Then
   Case Cm Of
    cmAlL: Mdl^.El[I].X:=MinX;
    cmAlR: Mdl^.El[I].X:=MaxR-Mdl^.El[I].W;
    cmAlT: Mdl^.El[I].Y:=MinY;
    cmAlB: Mdl^.El[I].Y:=MaxB-Mdl^.El[I].H;
    cmAlH: Mdl^.El[I].X:=(MinX+MaxR) Div 2-Mdl^.El[I].W Div 2;
    cmAlV: Mdl^.El[I].Y:=(MinY+MaxB) Div 2-Mdl^.El[I].H Div 2;
   End;
 N:=0;
End;

Procedure ResizeSel;
Var D,I,F: Integer;
Begin
 D:=CurDiag;
 F:=0;
 For I:=1 To MAXEL Do If (F=0) And Mdl^.El[I].Used And Mdl^.El[I].Sel And
   (Mdl^.El[I].Diag=D) Then F:=I;
 If F=0 Then Exit;
 FormBegin(T5('Redimensionner','Resize','Gr@2@7e @1ndern','Cambiar tama@no',
   'Ridimensiona'));
 FormAdd(1,T5('Largeur','Width','Breite','Ancho','Larghezza'),
   IntStr(Mdl^.El[F].W),4,'');
 FormAdd(1,T5('Hauteur','Height','H@2he','Alto','Altezza'),IntStr(Mdl^.El[F].H),
   4,'');
 If Not RunForm Then Exit;
 PushUndo;
 For I:=1 To MAXEL Do
  If Mdl^.El[I].Used And Mdl^.El[I].Sel And (Mdl^.El[I].Diag=D) Then Begin
   Mdl^.El[I].W:=Integer(Max2(20,Min2(600,ValInt(Frm.Val[1],Mdl^.El[I].W))));
   Mdl^.El[I].H:=Integer(Max2(12,Min2(400,ValInt(Frm.Val[2],Mdl^.El[I].H))));
  End;
End;

Procedure RestoreSize;
Var D,I: Integer;
Begin
 D:=CurDiag;PushUndo;
 For I:=1 To MAXEL Do
  If Mdl^.El[I].Used And Mdl^.El[I].Sel And (Mdl^.El[I].Diag=D) Then
   Case Mdl^.El[I].Kind Of
    ekProc: Begin Mdl^.El[I].W:=Cfg.PW;Mdl^.El[I].H:=Cfg.PH;End;
    ekStore: Begin Mdl^.El[I].W:=150;Mdl^.El[I].H:=34;End;
    ekEnt: Begin Mdl^.El[I].W:=100;Mdl^.El[I].H:=44;End;
    ekInfo: Begin Mdl^.El[I].W:=260;Mdl^.El[I].H:=112;End;
    Else Begin Mdl^.El[I].W:=90;Mdl^.El[I].H:=18;End;
   End;
End;

Procedure ChangeFont;
Var D,I: Integer;
Begin
 D:=CurDiag;
 FormBegin(T5('Police du texte libre','Free Text Font',
   'Schrift f@3r freien Text','Fuente del texto libre',
   'Carattere del testo libero'));
 FormAdd(4,T5('Style','Style','Stil','Estilo','Stile'),'1',0,T5('Normal|Gras',
   'Normal|Bold','Normal|Fett','Normal|Negrita','Normale|Grassetto'));
 If Not RunForm Then Exit;
 PushUndo;
 For I:=1 To MAXEL Do
  If Mdl^.El[I].Used And Mdl^.El[I].Sel And (Mdl^.El[I].Diag=D) And
    (Mdl^.El[I].Kind=ekText) Then
   Mdl^.El[I].FS:=ValInt(Frm.Val[1],1);
End;

Procedure DrawSize;
Var D: Integer;
Begin
 D:=CurDiag;If D=0 Then Exit;
 FormBegin(T5('Taille du dessin','Drawing Size','Zeichnungsgr@2@7e',
   'Tama@no del dibujo','Dimensione disegno'));
 FormAdd(1,T5('Largeur','Width','Breite','Ancho','Larghezza'),
   IntStr(Mdl^.Dg[D].W),4,'');
 FormAdd(1,T5('Hauteur','Height','H@2he','Alto','Altezza'),IntStr(Mdl^.Dg[D].H),
   4,'');
 If Not RunForm Then Exit;
 PushUndo;
 Mdl^.Dg[D].W:=Integer(Max2(300,Min2(3000,ValInt(Frm.Val[1],720))));
 Mdl^.Dg[D].H:=Integer(Max2(200,Min2(3000,ValInt(Frm.Val[2],480))));
 ClampScroll(ActiveWin);
End;

Procedure CmdPalettes;
Var T,C1,C2,I,D: Integer;
Begin
 FormBegin(T5('Palettes','Palettes','Paletten','Paletas','Tavolozze'));
 FormAdd(2,T5('Barre d''outils','Toolbar','Symbolleiste',
   'Barra de herramientas','Barra degli strumenti'),Chr(48+Ord(ToolBarOn)),0,
   '');
 FormAdd(2,T5('Palette d''outils','Tool box','Werkzeugpalette',
   'Paleta de herramientas','Tavolozza strumenti'),Chr(48+Ord(ToolBoxOn)),0,'');
 FormAdd(2,T5('Barre d''@etat','Status bar','Statusleiste','Barra de estado',
   'Barra di stato'),Chr(48+Ord(StatusOn)),0,'');
 FormAdd(4,T5('Outil de dessin','Drawing tool','Zeichenwerkzeug',
   'Herramienta de dibujo','Strumento di disegno'),'1',0,
  T5('(aucun)|Texte|Rectangle|Rectangle arrondi|Ellipse|Ligne|Ligne '+
    'orthogonale|Courbe',
    '(none)|Text|Rectangle|Rounded rectangle|Ellipse|Line|Right-angle '+
    'line|Curve',
    '(keiner)|Text|Rechteck|Abgerundetes Rechteck|Ellipse|Linie|Rechtwinklige'+
    ' Linie|Kurve',
    '(ninguna)|Texto|Rect@rngulo|Rect@rngulo redondeado|Elipse|L@jnea|L@jnea '+
    'ortogonal|Curva',
    '(nessuno)|Testo|Rettangolo|Rettangolo arrotondato|Ellisse|Linea|Linea '+
    'ortogonale|Curva'));
 FormAdd(1,T5('Couleur trait (1-16)','Line color (1-16)','Linienfarbe (1-16)',
   'Color l@jnea (1-16)','Colore linea (1-16)'),'0',2,'');
 FormAdd(1,T5('Remplissage (1-16)','Fill color (1-16)','F@3llfarbe (1-16)',
   'Relleno (1-16)','Riempimento (1-16)'),'0',2,'');
 If RunForm Then Begin
  ToolBarOn:=Frm.Val[1]='1';ToolBoxOn:=Frm.Val[2]='1';StatusOn:=Frm.Val[3]='1';
  T:=ValInt(Frm.Val[4],1);
  Case T Of
   2: CurTool:=tlText;
   3: CurTool:=tlRect;
   4: CurTool:=tlRRect;
   5: CurTool:=tlEll;
   6: CurTool:=tlLineA;
   7: CurTool:=tlLineB;
   8: CurTool:=tlLineC;
  End;
  C1:=Integer(Max2(0,Min2(16,ValInt(Frm.Val[5],0))));
  C2:=Integer(Max2(0,Min2(16,ValInt(Frm.Val[6],0))));
  D:=CurDiag;
  If (D>0) And ((C1>0) Or (C2>0)) Then Begin
   PushUndo;
   For I:=1 To MAXEL Do
    If Mdl^.El[I].Used And Mdl^.El[I].Sel And (Mdl^.El[I].Diag=D) Then Begin
     If C1>0 Then Mdl^.El[I].Col:=C1;
     If C2>0 Then Mdl^.El[I].Fil:=C2;
    End;
   For I:=1 To MAXFL Do
    If Mdl^.Fl[I].Used And Mdl^.Fl[I].Sel And (Mdl^.Fl[I].Diag=D) Then
     If C1>0 Then Mdl^.Fl[I].Col:=C1;
  End;
  FixWindows;
 End;
End;

Procedure ProcPrefs;
Var Dd,Jj,I: Integer; Opt1,Opt2: String;
Begin
 Opt1:=T5('(aucun)|ID num@erique|Nom|Description|Ressources|Diagramme enfant',
   '(none)|Numerical ID|Name|Description|Resources|Child diagram',
   '(keine)|Numerische ID|Name|Beschreibung|Ressourcen|Unterdiagramm',
   '(ninguno)|ID num@erico|Nombre|Descripci@pn|Recursos|Diagrama hijo',
   '(nessuno)|ID numerico|Nome|Descrizione|Risorse|Diagramma figlio');
 Opt2:=T5('Gauche|Centr@e|Droite','Left|Center|Right','Links|Zentriert|Rechts',
   'Izquierda|Centrado|Derecha','Sinistra|Centrato|Destra');
 FormBegin(T5('Pr@ef@erences des processus','Process Preferences',
   'Prozessvorgaben','Preferencias de procesos','Preferenze dei processi'));
 FormAdd(4,T5('Notation','Notation','Notation','Notaci@pn','Notazione'),
   IntStr(Cfg.Notation),0,NotOpts);
 For I:=1 To 3 Do Begin
  FormAdd(4,T5('Zone ','Zone ','Zone ','Zona ','Zona ')+IntStr(I),
    IntStr(Cfg.ZDesc[I]),0,Opt1);
  FormAdd(4,T5('  Justification','  Justification','  Ausrichtung',
    '  Justificaci@pn','  Giustificazione'),IntStr(Cfg.ZJus[I]),0,Opt2);
 End;
 FormAdd(1,T5('Largeur par d@efaut (mm)','Default width (mm)',
   'Standardbreite (mm)','Ancho predeterminado (mm)',
   'Larghezza predefinita (mm)'),IntStr(Cfg.PW Div 4),3,'');
 FormAdd(1,T5('Hauteur par d@efaut (mm)','Default height (mm)',
   'Standardh@2he (mm)','Alto predeterminado (mm)','Altezza predefinita (mm)'),
   IntStr(Cfg.PH Div 4),3,'');
 If Not RunForm Then Exit;
 Cfg.Notation:=ValInt(Frm.Val[1],1);
 For I:=1 To 3 Do Begin
  Dd:=ValInt(Frm.Val[2*I],1);Jj:=ValInt(Frm.Val[2*I+1],2);
  Cfg.ZDesc[I]:=Dd;Cfg.ZJus[I]:=Jj;
 End;
 Cfg.PW:=Integer(Max2(60,Min2(600,ValInt(Frm.Val[8],30)*4)));
 Cfg.PH:=Integer(Max2(40,Min2(400,ValInt(Frm.Val[9],22)*4)));
 Modified:=True;
End;

Procedure CmdPass;
Begin
 FormBegin(T5('Mots de passe','Passwords','Passw@2rter','Contrase@nas',
   'Password'));
 FormAdd(0,T5('Nouveau mot de passe','New password','Neues Passwort',
   'Nueva contrase@na','Nuova password'),Cfg.Pass,12,'');
 FormAdd(0,T5('Confirmation','Confirm','Best@1tigen','Confirmar','Conferma'),
   Cfg.Pass,12,'');
 If RunForm Then Begin
  If Frm.Val[1]=Frm.Val[2] Then Begin Cfg.Pass:=Frm.Val[1];Modified:=True;End
  Else Msg(T5('Les mots de passe ne correspondent pas.',
    'Passwords do not match.','Passw@2rter stimmen nicht @3berein.',
    'Las contrase@nas no coinciden.','Le password non corrispondono.'));
 End;
End;

Procedure CmdPageSetup;
Begin
 FormBegin(T5('Mise en page','Page Setup','Seite einrichten',
   'Configurar p@rgina','Imposta pagina'));
 FormAdd(4,T5('Orientation','Orientation','Ausrichtung','Orientaci@pn',
   'Orientamento'),Chr(49+Ord(Cfg.Landscape)),0,T5('Portrait|Paysage',
   'Portrait|Landscape','Hochformat|Querformat','Vertical|Horizontal',
   'Verticale|Orizzontale'));
 FormAdd(1,T5('Marge (mm)','Margin (mm)','Rand (mm)','Margen (mm)',
   'Margine (mm)'),IntStr(Cfg.Margin),3,'');
 If RunForm Then Begin
  Cfg.Landscape:=Frm.Val[1]='2';
  Cfg.Margin:=Integer(Max2(0,Min2(50,ValInt(Frm.Val[2],10))));
 End;
End;

Procedure CmdPrint;
Var FN: String; K: Integer; F: Text; I: Integer;
Begin
 FN:='SRPRINT.TXT';
 If Not FileDlg(T5('Imprimer dans un fichier','Print to file',
   'In Datei drucken','Imprimir en archivo','Stampa su file'),
   FtOne(T5('Fichiers texte','Text files','Textdateien','Archivos de texto','File di testo'),'TXT'),True,FN) Then Exit;
 {$I-}
 Assign(F,FN);Rewrite(F);
 {$I+}
 If IOResult<>0 Then Begin Msg(T5('Impression impossible.','Cannot print.',
   'Drucken nicht m@2glich.','No se puede imprimir.','Impossibile stampare.'));
   Exit;End;
 WriteLn(F,'SOLDERRUN-BPM - ',FileTitle);
 WriteLn(F);
 For K:=1 To 5 Do Begin
  GenReport(K);
  For I:=1 To TLN Do WriteLn(F,TL^[I]);
  WriteLn(F);
 End;
 Close(F);
 Msg(T5('Rapport envoy@e vers ','Report sent to ','Bericht gesendet an ',
   'Informe enviado a ','Rapporto inviato a ')+FN);
End;

{ ---- import / export ---- }

Function Esc(Const S: String): String;
Var I: Integer; R: String;
Begin
 R:='';
 For I:=1 To Length(S) Do
  Case S[I] Of
   '&': R:=R+'&amp;';
   '<': R:=R+'&lt;';
   '>': R:=R+'&gt;';
   '"': R:=R+'&quot;';
   Else R:=R+S[I];
  End;
 Esc:=R;
End;

Procedure ExportSVG(Const FN: String);
Var F: Text; D,I: Integer; X1,Y1,X2,Y2: LongInt; A,B: Integer;
Begin
 D:=CurDiag;If D=0 Then Exit;
 {$I-}
 Assign(F,FN);Rewrite(F);
 {$I+}
 If IOResult<>0 Then Begin Msg(T5('Erreur d''@ecriture du fichier.',
   'File write error.','Fehler beim Schreiben der Datei.',
   'Error al escribir el archivo.','Errore di scrittura del file.'));Exit;End;
 WriteLn(F,'<?xml version="1.0" encoding="ISO-8859-1"?>');
 WriteLn(F,'<svg xmlns="http://www.w3.org/2000/svg" width="',Mdl^.Dg[D].W,
   '" height="',Mdl^.Dg[D].H,'" font-family="Arial" font-size="12">');
 WriteLn(F,'<defs><marker id="a" markerWidth="10" markerHeight="8" refX="9" '+
   'refY="4" orient="auto"><path d="M0,0 L10,4 L0,8 z"/></marker></defs>');
 WriteLn(F,'<rect x="1" y="1" width="',Mdl^.Dg[D].W-2,'" height="',
   Mdl^.Dg[D].H-2,'" rx="10" fill="white" stroke="black" stroke-width="3"/>');
 WriteLn(F,'<line x1="1" y1="18" x2="',Mdl^.Dg[D].W-1,
   '" y2="18" stroke="black" stroke-width="3"/>');
 WriteLn(F,'<text x="',Mdl^.Dg[D].W Div 2,'" y="14" text-anchor="middle">',
   Esc(Mdl^.Dg[D].Title),'</text>');
 For I:=1 To MAXFL Do
  If Mdl^.Fl[I].Used And (Mdl^.Fl[I].Diag=D) And FlowGeom(I,X1,Y1,X2,Y2) Then
    Begin
   If Mdl^.Fl[I].Bend Then
    WriteLn(F,'<polyline points="',X1,',',Y1,' ',Mdl^.Fl[I].BX,',',
      Mdl^.Fl[I].BY,' ',X2,',',Y2,
      '" fill="none" stroke="black" marker-end="url(#a)"/>')
   Else WriteLn(F,'<line x1="',X1,'" y1="',Y1,'" x2="',X2,'" y2="',Y2,
     '" stroke="black" marker-end="url(#a)"/>');
   WriteLn(F,'<text x="',(X1+X2) Div 2,'" y="',(Y1+Y2) Div 2-4,
     '" text-anchor="middle">',Esc(Mdl^.Fl[I].Name),'</text>');
  End;
 For I:=1 To MAXEL Do
  If Mdl^.El[I].Used And (Mdl^.El[I].Diag=D) Then Begin
   X1:=Mdl^.El[I].X;Y1:=Mdl^.El[I].Y;X2:=Mdl^.El[I].W;Y2:=Mdl^.El[I].H;
   Case Mdl^.El[I].Kind Of
    ekProc: Begin
      WriteLn(F,'<rect x="',X1,'" y="',Y1,'" width="',X2,'" height="',Y2,
        '" rx="8" fill="white" stroke="black"/>');
      WriteLn(F,'<line x1="',X1,'" y1="',Y1+16,'" x2="',X1+X2,'" y2="',Y1+16,
        '" stroke="black"/>');
      WriteLn(F,'<line x1="',X1,'" y1="',Y1+Y2-16,'" x2="',X1+X2,'" y2="',
        Y1+Y2-16,'" stroke="black"/>');
      WriteLn(F,'<text x="',X1+X2 Div 2,'" y="',Y1+12,
        '" text-anchor="middle" fill="purple">',Esc(Mdl^.El[I].Num),'</text>');
      WriteLn(F,'<text x="',X1+X2 Div 2,'" y="',Y1+Y2 Div 2+4,
        '" text-anchor="middle">',Esc(Mdl^.El[I].Name),'</text>');
      WriteLn(F,'<text x="',X1+X2 Div 2,'" y="',Y1+Y2-4,
        '" text-anchor="middle">',Esc(DictLabel(dcRes,Mdl^.El[I].Res)),
        '</text>');
     End;
    ekStore: Begin
      WriteLn(F,'<rect x="',X1,'" y="',Y1,'" width="',X2,'" height="',Y2,
        '" fill="white" stroke="black"/>');
      WriteLn(F,'<line x1="',X1+X2*3 Div 10,'" y1="',Y1,'" x2="',X1+X2*3 Div 10,
        '" y2="',Y1+Y2,'" stroke="black"/>');
      WriteLn(F,'<text x="',X1+4,'" y="',Y1+Y2 Div 2+4,'">',Esc(Mdl^.El[I].Num),
        '</text>');
      WriteLn(F,'<text x="',X1+X2*3 Div 10+4,'" y="',Y1+Y2 Div 2+4,'">',
        Esc(Mdl^.El[I].Name),'</text>');
     End;
    ekEnt: Begin
      WriteLn(F,'<rect x="',X1,'" y="',Y1,'" width="',X2,'" height="',Y2,
        '" fill="white" stroke="black"/>');
      WriteLn(F,'<text x="',X1+X2 Div 2,'" y="',Y1+Y2 Div 2+4,
        '" text-anchor="middle">',Esc(ElName(I)),'</text>');
     End;
    Else WriteLn(F,'<text x="',X1,'" y="',Y1+12,'">',Esc(Mdl^.El[I].Name),
      '</text>');
   End;
  End;
 A:=0;B:=0;
 WriteLn(F,'</svg>');
 Close(F);
End;

Procedure ExportCSV(Const FN: String);
Var F: Text; I: Integer;
Begin
 {$I-}
 Assign(F,FN);Rewrite(F);
 {$I+}
 If IOResult<>0 Then Begin Msg(T5('Erreur d''@ecriture du fichier.',
   'File write error.','Fehler beim Schreiben der Datei.',
   'Error al escribir el archivo.','Errore di scrittura del file.'));Exit;End;
 WriteLn(F,'Type;Num;Name;Diagram;Description;Resource');
 For I:=1 To MAXEL Do
  If Mdl^.El[I].Used Then
   WriteLn(F,Mdl^.El[I].Kind,';',Mdl^.El[I].Num,';',Mdl^.El[I].Name,';',
     DiagTitle(Mdl^.El[I].Diag),';',Mdl^.El[I].Desc,';',DictLabel(dcRes,
     Mdl^.El[I].Res));
 WriteLn(F,'Flow;Num;Name;From;To;Qualifier');
 For I:=1 To MAXFL Do
  If Mdl^.Fl[I].Used And (FindEl(Mdl^.Fl[I].A)>0) And (FindEl(Mdl^.Fl[I].B)>0)
    Then
   WriteLn(F,'F;',Mdl^.Fl[I].Num,';',Mdl^.Fl[I].Name,';',
     ElName(FindEl(Mdl^.Fl[I].A)),';',ElName(FindEl(Mdl^.Fl[I].B)),';',
     DictName(dcQual,Mdl^.Fl[I].Qual));
 Close(F);
End;

Procedure ImportNames(Const FN: String);
Var F: Text; S: String; D,E,N: Integer;
Begin
 D:=CurDiag;If D=0 Then Exit;
 {$I-}
 Assign(F,FN);Reset(F);
 {$I+}
 If IOResult<>0 Then Begin Msg(T5('Fichier introuvable.','File not found.',
   'Datei nicht gefunden.','Archivo no encontrado.','File non trovato.'));Exit;
   End;
 PushUndo;N:=0;
 While Not Eof(F) Do Begin
  ReadLn(F,S);S:=TrimStr(S);
  If S<>'' Then Begin
   E:=NewEl(ekProc,D,90+(N Mod 5)*130,70+(N Div 5)*105);
   If E>0 Then Begin Mdl^.El[E].Name:=Copy(S,1,40);Inc(N);End;
  End;
 End;
 Close(F);
 Msg(IntStr(N)+' '+T5('processus import@es.','processes imported.',
   'Prozesse importiert.','procesos importados.','processi importati.'));
End;

Procedure CmdImpExp;
Var FN: String; K: Integer;
Begin
 FormBegin(T5('Importer-Exporter','Import-Export','Import-Export',
   'Importar-Exportar','Importa-Esporta'));
 FormAdd(4,T5('Op@eration','Operation','Vorgang','Operaci@pn','Operazione'),'1',
   0,
  T5('Exporter en SVG|Exporter en CSV|Importer des processus (texte)',
    'Export to SVG|Export to CSV|Import processes (text)',
    'Als SVG exportieren|Als CSV exportieren|Prozesse importieren (Text)',
    'Exportar a SVG|Exportar a CSV|Importar procesos (texto)',
    'Esporta in SVG|Esporta in CSV|Importa processi (testo)'));
 If Not RunForm Then Exit;
 K:=ValInt(Frm.Val[1],1);
 Case K Of
  1: Begin
      FN:=ChangeExt(FileTitle,'SVG');
      If Not FileDlg(T5('Exporter en SVG','Export to SVG','Als SVG exportieren',
        'Exportar a SVG','Esporta in SVG'),FtOne(T5('Images SVG','SVG images',
        'SVG-Bilder','Im@rgenes SVG','Immagini SVG'),'SVG'),True,FN) Then Exit;
     End;
  2: Begin
      FN:=ChangeExt(FileTitle,'CSV');
      If Not FileDlg(T5('Exporter en CSV','Export to CSV','Als CSV exportieren',
        'Exportar a CSV','Esporta in CSV'),FtOne(T5('Valeurs s@epar@ees (CSV)',
        'Comma-separated values','CSV-Dateien','Valores separados (CSV)',
        'Valori separati (CSV)'),'CSV'),True,FN) Then Exit;
     End;
  Else Begin
      FN:='';
      If Not FileDlg(T5('Importer des processus','Import processes',
        'Prozesse importieren','Importar procesos','Importa processi'),
        FtOne(T5('Fichiers texte','Text files','Textdateien','Archivos de texto','File di testo'),'TXT'),False,FN) Then Exit;
     End;
 End;
 Case K Of
  1: ExportSVG(AddExt(FN,'SVG'));
  2: ExportCSV(AddExt(FN,'CSV'));
  3: ImportNames(FN);
 End;
End;

{ ---- fusion / scission ---- }

Procedure CmdMerge;
Var FN: String; T: PModel; TD: PDict; TC: TCfg; Res,I,J,E,F,D: Integer;
    DMap: Array[1..MAXDG] Of Integer; NewId: Array[1..MAXEL] Of Integer; Sid,Sz,
      K: Integer;
Function MapId(Old: Integer): Integer;
Var Q: Integer;
Begin
 MapId:=0;
 For Q:=1 To MAXEL Do If T^.El[Q].Used And (T^.El[Q].Id=Old) Then
   MapId:=NewId[Q];
End;
Begin
 FN:='';
 If Not PickFile(FN) Then Exit;
 New(T);New(TD);
 Res:=ReadAnyFile(FN,T,TD,TC);
 If Res<>0 Then Begin
  Msg(T5('Impossible de lire ce fichier.','Cannot read this file.',
    'Datei kann nicht gelesen werden.','No se puede leer este archivo.',
    'Impossibile leggere questo file.'));
  Dispose(TD);Dispose(T);Exit;
 End;
 PushUndo;
 For I:=1 To MAXDG Do Begin
  DMap[I]:=0;
  If T^.Dg[I].Used Then Begin
   D:=NewDiag(0,T^.Dg[I].Title);DMap[I]:=D;
   If D>0 Then Begin Mdl^.Dg[D].W:=T^.Dg[I].W;Mdl^.Dg[D].H:=T^.Dg[I].H;
     Mdl^.Dg[D].NP:=T^.Dg[I].NP;End;
  End;
 End;
 For I:=1 To MAXEL Do Begin
  NewId[I]:=0;
  If T^.El[I].Used And (DMap[T^.El[I].Diag]>0) Then Begin
   E:=NewEl(T^.El[I].Kind,DMap[T^.El[I].Diag],0,0);
   If E>0 Then Begin
    Sid:=Mdl^.El[E].Id;Sz:=Mdl^.El[E].Z;
    Mdl^.El[E]:=T^.El[I];
    Mdl^.El[E].Id:=Sid;Mdl^.El[E].Z:=Sz;Mdl^.El[E].Diag:=DMap[T^.El[I].Diag];
    Mdl^.El[E].Sel:=False;Mdl^.El[E].Res:=0;
    If T^.El[I].Child>0 Then Mdl^.El[E].Child:=DMap[T^.El[I].Child] Else
      Mdl^.El[E].Child:=0;
    NewId[I]:=Sid;
   End;
  End;
 End;
 For I:=1 To MAXDG Do
  If T^.Dg[I].Used And (DMap[I]>0) And (T^.Dg[I].Parent>0) Then
    Mdl^.Dg[DMap[I]].Parent:=MapId(T^.Dg[I].Parent);
 For I:=1 To MAXFL Do
  If T^.Fl[I].Used And (DMap[T^.Fl[I].Diag]>0) Then Begin
   J:=MapId(T^.Fl[I].A);K:=MapId(T^.Fl[I].B);
   If (J>0) And (K>0) Then Begin
    F:=NewFl(DMap[T^.Fl[I].Diag],J,K);
    If F>0 Then Begin
     Mdl^.Fl[F].Name:=T^.Fl[I].Name;Mdl^.Fl[F].Desc:=T^.Fl[I].Desc;
     Mdl^.Fl[F].Bend:=T^.Fl[I].Bend;Mdl^.Fl[F].BX:=T^.Fl[I].BX;
       Mdl^.Fl[F].BY:=T^.Fl[I].BY;
    End;
   End;
  End;
 Dispose(TD);Dispose(T);
 Msg(T5('Fusion termin@ee : les diagrammes ont @et@e ajout@es.',
   'Merge complete: diagrams were added.',
   'Zusammenf@3hren abgeschlossen: Diagramme hinzugef@3gt.',
   'Combinaci@pn terminada: diagramas a@nadidos.',
   'Unione completata: diagrammi aggiunti.'));
End;

Function InSubtree(D,Root: Integer): Boolean;
Var C,Guard,P: Integer;
Begin
 C:=D;Guard:=0;
 While (C>0) And (Guard<MAXDG+2) Do Begin
  If C=Root Then Begin InSubtree:=True;Exit;End;
  P:=FindEl(Mdl^.Dg[C].Parent);
  If P=0 Then C:=0 Else C:=Mdl^.El[P].Diag;
  Inc(Guard);
 End;
 InSubtree:=False;
End;

Procedure CmdSplit;
Var D,I: Integer; FN: String; T: PModel; Sv: PModel;
Begin
 D:=CurDiag;If D=0 Then Exit;
 FN:=ChangeExt(FileTitle+'_'+IntStr(D),'SRD');
 If Not FileDlg(T5('Scinder','Split','Aufteilen','Dividir','Dividi'),
   FtOne(T5('Mod@gles SolderRun','SolderRun models','SolderRun-Modelle',
   'Modelos SolderRun','Modelli SolderRun'),'SRD'),True,FN) Then Exit;
 New(T);
 T^:=Mdl^;
 For I:=1 To MAXDG Do If T^.Dg[I].Used And Not InSubtree(I,D) Then
   T^.Dg[I].Used:=False;
 For I:=1 To MAXEL Do If T^.El[I].Used And Not T^.Dg[T^.El[I].Diag].Used Then
   T^.El[I].Used:=False;
 For I:=1 To MAXFL Do If T^.Fl[I].Used And Not T^.Dg[T^.Fl[I].Diag].Used Then
   T^.Fl[I].Used:=False;
 T^.Dg[D].Parent:=0;
 If WriteSRD(AddExt(FN,'SRD'),T) Then
  Msg(T5('Sous-mod@gle enregistr@e : ','Sub-model saved: ',
    'Teilmodell gespeichert: ','Submodelo guardado: ',
    'Sottomodello salvato: ')+AddExt(FN,'SRD'))
 Else Msg(T5('Erreur d''@ecriture du fichier.','File write error.',
   'Fehler beim Schreiben der Datei.','Error al escribir el archivo.',
   'Errore di scrittura del file.'));
 Dispose(T);
 Sv:=Nil;
End;

{ ---- hierarchie ---- }

Procedure DoDecompose;
Var D,I,C: Integer; IsF: Boolean; S: String;
Begin
 D:=CurDiag;If D=0 Then Exit;
 I:=FirstSel(D,IsF);
 If (I=0) Or IsF Or (Mdl^.El[I].Kind<>ekProc) Then Begin
  Msg(T5('S@electionnez un processus.','Select a process.',
    'Einen Prozess ausw@1hlen.','Seleccione un proceso.',
    'Selezionare un processo.'));Exit;
 End;
 C:=Mdl^.El[I].Child;
 If (C=0) Or Not Mdl^.Dg[C].Used Then Begin
  PushUndo;
  S:=Mdl^.El[I].Name;If S='' Then S:=Mdl^.El[I].Num;
  C:=NewDiag(Mdl^.El[I].Id,S);
  If C=0 Then Begin Msg(T5('Trop de diagrammes.','Too many diagrams.',
    'Zu viele Diagramme.','Demasiados diagramas.','Troppi diagrammi.'));Exit;
    End;
  Mdl^.El[I].Child:=C;
 End;
 ClearSel;
 OpenFit(C);
End;

Procedure DoParentUp;
Var D,P: Integer;
Begin
 D:=CurDiag;If D=0 Then Exit;
 P:=FindEl(Mdl^.Dg[D].Parent);
 If P=0 Then Begin Msg(T5('Ce diagramme est la racine.',
   'This diagram is the root.','Dieses Diagramm ist die Wurzel.',
   'Este diagrama es la ra@jz.','Questo diagramma @a la radice.'));Exit;End;
 GotoElem(P);
End;

Procedure CmdTree;
Var Sel,R,Ref,Rt: Integer;
Begin
 TreeOpen:=True;Sel:=1;
 Repeat
  TLClear;
  Rt:=RootDiag;
  If Rt>0 Then TreeLines(Rt,0);
  If TLN=0 Then Begin TLAdd('-');LRef[1]:=0;End;
  R:=ListBox(T5('Arbre des processus','Process Tree','Prozessbaum',
    '@rrbol de procesos','Albero dei processi'),
     T5('Aller @a|Fermer','Go to|Close','Gehe zu|Schlie@7en','Ir a|Cerrar',
       'Vai a|Chiudi'),Sel);
  Ref:=0;If (Sel>=1) And (Sel<=TLN) Then Ref:=LRef[Sel];
  If (R=1) And (Ref>0) Then Begin GotoElem(Ref);R:=2;End;
 Until R<>1;
End;

Procedure CmdParent;
Var R,ND,E: Integer;
Begin
 R:=RootDiag;If R=0 Then Exit;
 PushUndo;
 ND:=NewDiag(0,T5('Contexte','Context','Kontext','Contexto','Contesto'));
 If ND=0 Then Exit;
 E:=NewEl(ekProc,ND,360,240);
 If E=0 Then Exit;
 Mdl^.El[E].Child:=R;
 Mdl^.El[E].Name:=Cfg.ProjName;
 Mdl^.Dg[R].Parent:=Mdl^.El[E].Id;
 Mdl^.Dg[R].Title:=Cfg.ProjName;
 RenumAll;
 OpenFit(ND);
End;

Procedure CmdEnv(WithFlow: Boolean);
Var D,P,DP,I,J,O,E,K,N,Y: Integer;
Begin
 D:=CurDiag;If D=0 Then Exit;
 P:=FindEl(Mdl^.Dg[D].Parent);
 If P=0 Then Exit;
 DP:=Mdl^.El[P].Diag;
 PushUndo;N:=0;Y:=60;
 For I:=1 To MAXFL Do
  If Mdl^.Fl[I].Used And (Mdl^.Fl[I].Diag=DP) And ((Mdl^.Fl[I].A=Mdl^.El[P].Id)
    Or (Mdl^.Fl[I].B=Mdl^.El[P].Id)) Then Begin
   If Mdl^.Fl[I].A=Mdl^.El[P].Id Then O:=FindEl(Mdl^.Fl[I].B) Else
     O:=FindEl(Mdl^.Fl[I].A);
   If (O>0) And (Mdl^.El[O].Kind<>ekProc) Then Begin
    E:=0;
    For J:=1 To MAXEL Do
     If Mdl^.El[J].Used And (Mdl^.El[J].Diag=D) And
       (Mdl^.El[J].Kind=Mdl^.El[O].Kind) And (Mdl^.El[J].Name=Mdl^.El[O].Name)
       Then E:=J;
    If E=0 Then Begin
     E:=NewEl(Mdl^.El[O].Kind,D,0,0);
     If E>0 Then Begin
      Mdl^.El[E].Name:=Mdl^.El[O].Name;Mdl^.El[E].Num:=Mdl^.El[O].Num;
        Mdl^.El[E].Desc:=Mdl^.El[O].Desc;
      Mdl^.El[E].X:=20;Mdl^.El[E].Y:=Y;Inc(Y,Mdl^.El[E].H+16);
      Inc(N);
     End;
    End;
   End;
  End;
 If WithFlow Then
  For I:=1 To MAXFL Do
   If Mdl^.Fl[I].Used And (Mdl^.Fl[I].Diag=D) Then
    For J:=1 To MAXFL Do
     If Mdl^.Fl[J].Used And (Mdl^.Fl[J].Diag=DP) And
       (Mdl^.Fl[J].Name=Mdl^.Fl[I].Name) And (Mdl^.Fl[I].Name<>'') Then Begin
      Mdl^.Fl[I].Qual:=Mdl^.Fl[J].Qual;Mdl^.Fl[I].Desc:=Mdl^.Fl[J].Desc;
     End;
 K:=0;
 Msg(IntStr(N)+' '+T5('objet(s) d''environnement ajout@e(s).',
   'environment object(s) added.','Umgebungsobjekt(e) hinzugef@3gt.',
   'objeto(s) de entorno a@nadido(s).','oggetto/i di ambiente aggiunto/i.'));
End;

Procedure CmdRenum;
Var D,P: Integer; Pre: String;
Begin
 FormBegin(T5('Renum@eroter','Renumber','Neu nummerieren','Renumerar',
   'Rinumera'));
 FormAdd(4,T5('Port@ee','Scope','Bereich','Alcance','Ambito'),'1',0,
   T5('Tout le mod@gle|Diagramme courant','Whole model|Current diagram',
   'Gesamtes Modell|Aktuelles Diagramm','Todo el modelo|Diagrama actual',
   'Intero modello|Diagramma corrente'));
 If Not RunForm Then Exit;
 PushUndo;
 If Frm.Val[1]='1' Then RenumAll
 Else Begin
  D:=CurDiag;If D=0 Then Exit;
  P:=FindEl(Mdl^.Dg[D].Parent);
  If P>0 Then Pre:=Mdl^.El[P].Num Else Pre:='';
  RenumDiag(D,Pre);
 End;
End;

{ ---- fenetres ---- }

Procedure ArrangeWins(Mode: Integer);
Var I,K,N,X,Y,W0,H0,W: Integer;
Begin
 N:=0;
 For I:=1 To WCnt Do If Not Wn[WZo[I]].Iconic Then Inc(N);
 If N=0 Then Exit;
 WMax:=False;
 W0:=SCR_W;H0:=WsY1-WsY0+1-22;
 K:=0;
 For I:=1 To WCnt Do Begin
  W:=WZo[I];
  If Not Wn[W].Iconic Then Begin
   Case Mode Of
    1: Begin
      Wn[W].X:=8+K*24;Wn[W].Y:=4+K*22;
      Wn[W].W:=Integer(Min2(W0-Wn[W].X-8,520));
        Wn[W].H:=Integer(Min2(H0-Wn[W].Y-4,320));
     End;
    2: Begin Wn[W].X:=0;Wn[W].W:=W0;Wn[W].H:=H0 Div N;Wn[W].Y:=K*Wn[W].H;End;
    Else Begin Wn[W].Y:=0;Wn[W].H:=H0;Wn[W].W:=W0 Div N;Wn[W].X:=K*Wn[W].W;End;
   End;
   SelectDoc(Wn[W].Doc);
   FitWin(W);
   Inc(K);
  End;
 End;
 X:=0;Y:=0;
 If WCnt>0 Then SelectDoc(Wn[WZo[WCnt]].Doc);
End;

Procedure ZoomCmd(Z: Integer);
Var W: Integer;
Begin
 W:=ActiveWin;If W=0 Then Exit;
 SetZoom(W,Z);
End;

Procedure ZStep(Dir: Integer);
Const Steps: Array[1..9] Of Integer = (10,25,50,75,100,150,200,300,400);
Var W,I,N: Integer;
Begin
 W:=ActiveWin;If W=0 Then Exit;
 N:=0;
 If Dir>0 Then Begin
  For I:=9 DownTo 1 Do If Steps[I]>Wn[W].Zoom Then N:=Steps[I];
 End Else Begin
  For I:=1 To 9 Do If Steps[I]<Wn[W].Zoom Then N:=Steps[I];
 End;
 If N>0 Then SetZoom(W,N);
End;

Procedure HelpText(K: Integer);
Begin
 TLClear;
 Case K Of
  1: Begin
    TLAdd(T5('AIDE DE SOLDERRUN-BPM','SOLDERRUN-BPM HELP',
      'SOLDERRUN-BPM-HILFE','AYUDA DE SOLDERRUN-BPM',
      'GUIDA DI SOLDERRUN-BPM'));
    TLAdd('');
    TLAdd(T5('Palette d''outils (colonne de droite) : Pointeur,',
      'Tool box (right column): Pointer,','Werkzeugpalette (rechts): Zeiger,',
      'Paleta (columna derecha): Puntero,',
      'Tavolozza (colonna destra): Puntatore,'));
    TLAdd(T5('  Processus, Entit@e, D@ep@ot, Flux, Parent,',
      '  Process, Entity, Store, Flow, Parent,',
      '  Prozess, Entit@1t, Speicher, Fluss, Eltern,',
      '  Proceso, Entidad, Almac@gn, Flujo, Padre,',
      '  Processo, Entit@r, Archivio, Flusso, Genitore,'));
    TLAdd(T5('  Panoramique, Agrandir.','  Panorama, Zoom in.',
      '  Panorama, Vergr@2@7ern.','  Panor@rmica, Acercar.',
      '  Panoramica, Ingrandisci.'));
    TLAdd(T5('Colonne de gauche : @edition rapide, notice, @eclatement,',
      'Left column: quick edit, notice, explode,',
      'Linke Spalte: Schnellbearbeitung, Notiz, Aufl@2sen,',
      'Columna izquierda: edici@pn r@rpida, nota, explotar,',
      'Colonna sinistra: modifica rapida, nota, esplodi,'));
    TLAdd(T5('fusion, changement de hi@erarchie, ressource, qualificatif,',
      'merge, change hierarchy, resource, qualifier,',
      'Fusion, Hierarchie, Ressource, Qualifizierer,',
      'fusi@pn, jerarqu@ja, recurso, calificador,',
      'fusione, gerarchia, risorsa, qualificatore,'));
    TLAdd(T5('r@eduire (zoom arri@gre).','zoom out.','Verkleinern.','alejar.',
      'riduci.'));
    TLAdd('');
    TLAdd(T5('Flux : outil Flux, cliquer l''origine puis la destination.',
      'Flows: Flow tool, click the source then the target.',
      'Fl@3sse: Flusswerkzeug, Quelle dann Ziel anklicken.',
      'Flujos: herramienta Flujo, clic en origen y luego destino.',
      'Flussi: strumento Flusso, clic su origine poi destinazione.'));
    TLAdd(T5('Double-clic : propri@et@es. Glisser un flux : point de pliage.',
      'Double-click: properties. Drag a flow: bend point.',
      'Doppelklick: Eigenschaften. Fluss ziehen: Knickpunkt.',
      'Doble clic: propiedades. Arrastrar un flujo: punto de pliegue.',
      'Doppio clic: propriet@r. Trascinare un flusso: punto di piegatura.'));
    TLAdd(T5('Clic droit : menu contextuel. Ins : s@election @etendue.',
      'Right-click: context menu. Ins: extended selection.',
      'Rechtsklick: Kontextmen@3. Einfg: Mehrfachauswahl.',
      'Clic derecho: men@3 contextual. Ins: selecci@pn extendida.',
      'Clic destro: menu contestuale. Ins: selezione estesa.'));
   End;
  2: Begin
    TLAdd(T5('GUIDE DE L''UTILISATEUR BPM','BPM USER''S GUIDE',
      'BPM-BENUTZERHANDBUCH','GU@jA DEL USUARIO BPM','GUIDA UTENTE BPM'));
    TLAdd('');
    TLAdd('F1 ........ '+T5('Aide','Help','Hilfe','Ayuda','Guida'));
    TLAdd('F2 ........ '+T5('Renommer','Rename','Umbenennen','Renombrar',
      'Rinomina'));
    TLAdd('F10 ....... '+T5('Menus','Menus','Men@3s','Men@3s','Menu'));
    TLAdd('Alt+lettre  '+T5('Ouvre un menu','Opens a menu','@2ffnet ein Men@3',
      'Abre un men@3','Apre un menu'));
    TLAdd('Alt+1..7 .. '+T5('Listes du mod@gle (Ctrl+1..7)',
      'Model lists (Ctrl+1..7)','Modelllisten (Strg+1..7)',
      'Listas del modelo (Ctrl+1..7)','Elenchi del modello (Ctrl+1..7)'));
    TLAdd('Ctrl+N/O/S '+T5('Nouveau / Ouvrir / Enregistrer','New / Open / Save',
      'Neu / @2ffnen / Speichern','Nuevo / Abrir / Guardar',
      'Nuovo / Apri / Salva'));
    TLAdd('Ctrl+Z/Y .. '+T5('Annuler / R@etablir','Undo / Redo',
      'R@3ckg@1ngig / Wiederholen','Deshacer / Rehacer','Annulla / Ripeti'));
    TLAdd('Ctrl+X/C/V '+T5('Couper / Copier / Coller','Cut / Copy / Paste',
      'Ausschneiden / Kopieren / Einf@3gen','Cortar / Copiar / Pegar',
      'Taglia / Copia / Incolla'));
    TLAdd('Ctrl+D .... '+T5('Dupliquer','Duplicate','Duplizieren','Duplicar',
      'Duplica'));
    TLAdd('Ctrl+A/L/G '+T5('Tout / S@electionner / Aller @a la page',
      'All / Select / Go to page','Alle / Ausw@1hlen / Gehe zu Seite',
      'Todo / Seleccionar / Ir a p@rgina','Tutto / Seleziona / Vai a pagina'));
    TLAdd('Ctrl+T/U .. '+T5('Redresser / Inverser un flux',
      'Straighten / Reverse a flow','Fluss begradigen / umkehren',
      'Enderezar / invertir flujo','Raddrizza / inverti flusso'));
    TLAdd('Ctrl+F .... '+T5('Ajuster','Fit','Anpassen','Ajustar','Adatta'));
    TLAdd('Ctrl+H .... '+T5('Masquer','Hide','Ausblenden','Ocultar',
      'Nascondi'));
    TLAdd('Suppr/Del .. '+T5('Effacer','Clear','L@2schen','Borrar','Cancella'));
    TLAdd('Tab ....... '+T5('Objet suivant','Next object','N@1chstes Objekt',
      'Objeto siguiente','Oggetto successivo'));
    TLAdd('+ / - ..... Zoom');
   End;
  3: Begin
    TLAdd(T5('NOTES DE VERSION','RELEASE NOTES','VERSIONSHINWEISE',
      'NOTAS DE LA VERSI@pN','NOTE DI RILASCIO'));
    TLAdd('');
    TLAdd('1.00');
    TLAdd(T5('- Premi@gre version de SolderRun-BPM.',
      '- First version of SolderRun-BPM.',
      '- Erste Version von SolderRun-BPM.',
      '- Primera versi@pn de SolderRun-BPM.',
      '- Prima versione di SolderRun-BPM.'));
    TLAdd(T5('- Lecture des fichiers .DFD de SolderRun (3.1 et 2.2.4), '+
      'positions des processus lues.',
      '- Reading SolderRun .DFD files (3.1 and 2.2.4), process positions read.',
      '- Lesen von SolderRun-.DFD-Dateien (3.1 und 2.2.4), Prozesspositionen '+
      'gelesen.','- Lectura de archivos .DFD de SolderRun (3.1 y 2.2.4), '+
      'posiciones de procesos le@jdas.',
      '- Lettura di file .DFD di SolderRun (3.1 e 2.2.4), posizioni dei '+
      'processi lette.'));
    TLAdd(T5('- Enregistrement au format natif .SRD.',
      '- Saving in the native .SRD format.',
      '- Speichern im nativen .SRD-Format.',
      '- Guardado en el formato nativo .SRD.',
      '- Salvataggio nel formato nativo .SRD.'));
    TLAdd(T5('- Interface MDI : plusieurs mod@gles ouverts simultan@ement.',
      '- MDI interface: several models open at the same time.',
      '- MDI-Oberfl@1che: mehrere Modelle gleichzeitig ge@2ffnet.',
      '- Interfaz MDI: varios modelos abiertos a la vez.',
      '- Interfaccia MDI: pi@m modelli aperti contemporaneamente.'));
   End;
  5: Begin
    TLAdd(T5('GUIDE DE L''UTILISATEUR DFD','DFD USER''S GUIDE',
      'DFD-BENUTZERHANDBUCH','GU@jA DEL USUARIO DFD','GUIDA UTENTE DFD'));
    TLAdd('');
    TLAdd(T5('Un diagramme de flux de donn@ees (DFD) montre des',
      'A data flow diagram (DFD) shows','Ein Datenflussdiagramm (DFD) zeigt',
      'Un diagrama de flujo de datos (DFD) muestra',
      'Un diagramma di flusso dei dati (DFD) mostra'));
    TLAdd(T5('processus, des d@ep@ots, des entit@es externes',
      'processes, stores, external entities',
      'Prozesse, Speicher, externe Entit@1ten',
      'procesos, almacenes, entidades externas',
      'processi, archivi, entit@r esterne'));
    TLAdd(T5('et les flux qui les relient.','and the flows that link them.',
      'und die sie verbindenden Fl@3sse.','y los flujos que los unen.',
      'e i flussi che li collegano.'));
    TLAdd('');
    TLAdd(T5('Formalismes (Options) : Gane-Sarson, Yourdon,',
      'Formalisms (Options): Gane-Sarson, Yourdon,',
      'Formalismen (Optionen): Gane-Sarson, Yourdon,',
      'Formalismos (Opciones): Gane-Sarson, Yourdon,',
      'Formalismi (Opzioni): Gane-Sarson, Yourdon,'));
    TLAdd(T5('Merise, Ward-Mellor.','Merise, Ward-Mellor.',
      'Merise, Ward-Mellor.','Merise, Ward-Mellor.','Merise, Ward-Mellor.'));
    TLAdd('');
    TLAdd(T5('D@ecomposition : outil @Eclatement (ou double-clic)',
      'Decomposition: Explode tool (or double-click)',
      'Zerlegung: Werkzeug Aufl@2sen (oder Doppelklick)',
      'Descomposici@pn: herramienta Explotar (o doble clic)',
      'Scomposizione: strumento Esplodi (o doppio clic)'));
    TLAdd(T5('cr@ee le diagramme enfant d''un processus.',
      'creates the child diagram of a process.',
      'erzeugt das Unterdiagramm eines Prozesses.',
      'crea el diagrama hijo de un proceso.',
      'crea il diagramma figlio di un processo.'));
    TLAdd(T5('Parent : remonte au diagramme parent.',
      'Parent: goes up to the parent diagram.',
      'Eltern: geht zum @3bergeordneten Diagramm.',
      'Padre: sube al diagrama padre.',
      'Genitore: sale al diagramma genitore.'));
    TLAdd(T5('Fusion : fusionne deux objets de m@eme genre.',
      'Merge: merges two objects of the same kind.',
      'Fusion: verschmilzt zwei Objekte gleicher Art.',
      'Fusi@pn: fusiona dos objetos del mismo tipo.',
      'Fusione: unisce due oggetti dello stesso tipo.'));
    TLAdd(T5('Hi@erarchie : d@eplace un objet vers un autre diagramme.',
      'Hierarchy: moves an object to another diagram.',
      'Hierarchie: verschiebt ein Objekt in ein anderes Diagramm.',
      'Jerarqu@ja: mueve un objeto a otro diagrama.',
      'Gerarchia: sposta un oggetto in un altro diagramma.'));
    TLAdd(T5('Notice : attache une note @a un objet.',
      'Notice: attaches a note to an object.',
      'Notiz: h@1ngt eine Notiz an ein Objekt.',
      'Nota: adjunta una nota a un objeto.',
      'Nota: allega una nota a un oggetto.'));
    TLAdd('');
    TLAdd(T5('Menu contextuel : clic droit sur un objet, un flux',
      'Context menu: right-click an object, a flow',
      'Kontextmen@3: Rechtsklick auf Objekt, Fluss',
      'Men@3 contextual: clic derecho en objeto, flujo',
      'Menu contestuale: clic destro su oggetto, flusso'));
    TLAdd(T5('ou le fond. Ins : s@election @etendue.',
      'or the background. Ins: extended selection.',
      'oder Hintergrund. Einfg: Mehrfachauswahl.',
      'o el fondo. Ins: selecci@pn extendida.',
      'o lo sfondo. Ins: selezione estesa.'));
   End;
  6: Begin
    TLAdd(T5('GUIDE DE R@eF@eRENCE','REFERENCE GUIDE','REFERENZHANDBUCH',
      'GU@jA DE REFERENCIA','GUIDA DI RIFERIMENTO'));
    TLAdd('');
    TLAdd(T5('Fichier    : nouveau, ouvrir (.SRD/.DFD), enregistrer,',
      'File       : new, open (.SRD/.DFD), save,',
      'Datei      : neu, @2ffnen (.SRD/.DFD), speichern,',
      'Archivo    : nuevo, abrir (.SRD/.DFD), guardar,',
      'File       : nuovo, apri (.SRD/.DFD), salva,'));
    TLAdd(T5('             mots de passe, import/export, rapport.',
      '             passwords, import/export, report.',
      '             Passw@2rter, Import/Export, Bericht.',
      '             contrase@nas, importar/exportar, informe.',
      '             password, importa/esporta, rapporto.'));
    TLAdd(T5('Edition    : annuler, couper/copier/coller, s@election.',
      'Edit       : undo, cut/copy/paste, selection.',
      'Bearbeiten : R@3ckg@1ngig, Ausschneiden/Kopieren, Auswahl.',
      'Edici@pn    : deshacer, cortar/copiar/pegar, selecci@pn.',
      'Modifica   : annulla, taglia/copia/incolla, selezione.'));
    TLAdd(T5('Affichage  : palettes, flux, libell@es, cadrer, zoom.',
      'Display    : palettes, flows, labels, fit, zoom.',
      'Anzeige    : Paletten, Fl@3sse, Beschriftungen, Zoom.',
      'Ver        : paletas, flujos, etiquetas, zoom.',
      'Visualizza : tavolozze, flussi, etichette, zoom.'));
    TLAdd(T5('Mod@gle     : listes des objets du mod@gle.',
      'Model      : lists of the model objects.',
      'Modell     : Listen der Modellobjekte.',
      'Modelo     : listas de objetos del modelo.',
      'Modello    : elenchi degli oggetti del modello.'));
    TLAdd(T5('Projet     : dictionnaires, concepts avanc@es.',
      'Project    : dictionaries, advanced concepts.',
      'Projekt    : W@2rterb@3cher, erweiterte Konzepte.',
      'Proyecto   : diccionarios, conceptos avanzados.',
      'Progetto   : dizionari, concetti avanzati.'));
    TLAdd(T5('Outils     : v@erifier, @epurer, g@en@erer, grouper,',
      'Tools      : verify, cleanup, generate, merge,',
      'Werkzeuge  : pr@3fen, bereinigen, generieren, gruppieren,',
      'Herramientas: verificar, depurar, generar, agrupar,',
      'Strumenti  : verifica, purifica, genera, raggruppa,'));
    TLAdd(T5('             scinder, arbre, renum@eroter, options.',
      '             split, tree, renumber, options.',
      '             aufteilen, Baum, Neu nummerieren, Optionen.',
      '             dividir, @rrbol, renumerar, opciones.',
      '             dividi, albero, rinumera, opzioni.'));
   End;
  Else Begin
    TLAdd(T5('LICENCES','LICENSES','LIZENZEN','LICENCIAS','LICENZE'));
    TLAdd('');
    TLAdd('SolderRun-BPM 1.00 - OS2-Zero');
    TLAdd(T5('@Editeur de diagrammes de flux de donn@ees (DFD) hi@erarchiques.',
      'Hierarchical data flow diagram (DFD) editor.',
      'Editor f@3r hierarchische Datenflussdiagramme (DFD).',
      'Editor de diagramas de flujo de datos (DFD) jer@rrquicos.',
      'Editor di diagrammi di flusso di dati (DFD) gerarchici.'));
    TLAdd('');
    TLAdd('Copyright (c) 2026 Sylvain Maltais');
    TLAdd(T5('Logiciel libre distribu@e sous la licence MIT ;',
      'Free software released under the MIT License;',
      'Freie Software unter der MIT-Lizenz;',
      'Software libre distribuido bajo la licencia MIT;',
      'Software libero distribuito con licenza MIT;'));
    TLAdd(T5('le texte officiel (en anglais) suit.',
      'the official text follows.',
      'der offizielle Text (Englisch) folgt.',
      'el texto oficial (en ingl@gs) sigue.',
      'segue il testo ufficiale (in inglese).'));
    TLAdd('');
    TLAdd(T5('Origine  : SR.PAS du d@ep@ot CloneDRAW','Origin   : SR.PAS, CloneDRAW repository',
      'Herkunft : SR.PAS, Repository CloneDRAW','Origen   : SR.PAS, repositorio CloneDRAW',
      'Origine  : SR.PAS, repository CloneDRAW'));
    TLAdd('           https://github.com/gladir/clonedraw');
    TLAdd(T5('Courriel : ','E-mail   : ','E-Mail   : ','Correo   : ','E-mail   : ')+
      'support@gladir.com');
    TLAdd(T5('Site Web : ','Web site : ','Website  : ','Sitio web: ','Sito web : ')+
      'https://www.gladir.com/os2-0');
    TLAdd('');
    TLAdd('MIT License');
    TLAdd('');
    TLAdd('Copyright (c) 2026 Sylvain Maltais');
    TLAdd('');
    TLAdd('Permission is hereby granted, free of charge, to any person');
    TLAdd('obtaining a copy of this software and associated documentation');
    TLAdd('files (the "Software"), to deal in the Software without');
    TLAdd('restriction, including without limitation the rights to use,');
    TLAdd('copy, modify, merge, publish, distribute, sublicense, and/or');
    TLAdd('sell copies of the Software, and to permit persons to whom the');
    TLAdd('Software is furnished to do so, subject to the following');
    TLAdd('conditions:');
    TLAdd('');
    TLAdd('The above copyright notice and this permission notice shall be');
    TLAdd('included in all copies or substantial portions of the');
    TLAdd('Software.');
    TLAdd('');
    TLAdd('THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY');
    TLAdd('KIND, EXPRESS OR IMPLIED, INCLUDING BUT NOT LIMITED TO THE');
    TLAdd('WARRANTIES OF MERCHANTABILITY, FITNESS FOR A PARTICULAR');
    TLAdd('PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE AUTHORS OR');
    TLAdd('COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER');
    TLAdd('LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR');
    TLAdd('OTHERWISE, ARISING FROM, OUT OF OR IN CONNECTION WITH THE');
    TLAdd('SOFTWARE OR THE USE OR OTHER DEALINGS IN THE SOFTWARE.');
   End;
 End;
End;

Procedure ShowHelp(K: Integer);
Begin
 HelpText(K);
 ShowText(T5('Aide','Help','Hilfe','Ayuda','Guida'));
End;

{ ====================================================================== }
{          COMMANDES AVANCEES (CADRER, GENERER, EPURER, ...)             }
{ ====================================================================== }

Procedure CmdFitObj;
Var D,I,N,Mn: Integer; Any: Boolean;
Begin
 D:=CurDiag;If D=0 Then Exit;
 Any:=SelElCount(D)>0;
 PushUndo;
 For I:=1 To MAXEL Do
  If Mdl^.El[I].Used And (Mdl^.El[I].Diag=D) And Not Mdl^.El[I].Hid
     And (Mdl^.El[I].Sel Or Not Any)
     And (Mdl^.El[I].Kind In [ekProc,ekStore,ekEnt,ekText]) Then Begin
   N:=Length(Mdl^.El[I].Name)*8+16;
   If Mdl^.El[I].Kind=ekText Then Mn:=16 Else Mn:=48;
   If N<Mn Then N:=Mn;
   If N>200 Then N:=200;
   Mdl^.El[I].W:=N;
  End;
End;

Procedure CmdLabShow;
Begin
 FormBegin(T5('Libell@es et qualificatifs','Labels and Qualifiers',
   'Beschriftungen und Qualifizierer','Etiquetas y calificadores',
   'Etichette e qualificatori'));
 FormAdd(2,T5('Noms des flux','Flow names','Flussnamen','Nombres de flujos',
   'Nomi dei flussi'),Chr(48+Ord(Cfg.ShName)),0,'');
 FormAdd(2,T5('Qualificatifs','Qualifiers','Qualifizierer','Calificadores',
   'Qualificatori'),Chr(48+Ord(Cfg.ShQual)),0,'');
 FormAdd(2,T5('Num@eros','Numbers','Nummern','N@vmeros','Numeri'),
   Chr(48+Ord(Cfg.ShNum)),0,'');
 FormAdd(2,T5('Ressources','Resources','Ressourcen','Recursos','Risorse'),
   Chr(48+Ord(Cfg.ShRes)),0,'');
 If RunForm Then Begin
  Cfg.ShName:=Frm.Val[1]='1';Cfg.ShQual:=Frm.Val[2]='1';
  Cfg.ShNum:=Frm.Val[3]='1';Cfg.ShRes:=Frm.Val[4]='1';
 End;
End;

{ replace les libelles des flux a leur position par defaut }
Procedure CmdLabPlace;
Var D,I: Integer; Any: Boolean;
Begin
 D:=CurDiag;If D=0 Then Exit;
 Any:=SelFlCount(D)>0;
 PushUndo;
 For I:=1 To MAXFL Do
  If Mdl^.Fl[I].Used And (Mdl^.Fl[I].Diag=D) And (Mdl^.Fl[I].Sel Or Not Any)
    Then Begin
   Mdl^.Fl[I].LOX:=0;Mdl^.Fl[I].LOY:=0;
  End;
End;

{ montrer une partie des objets caches }
Procedure CmdShowSel;
Var D,I,Sel,R: Integer; Done: Boolean;
Begin
 D:=CurDiag;If D=0 Then Exit;
 Sel:=1;Done:=False;
 Repeat
  TLClear;
  For I:=1 To MAXEL Do
   If Mdl^.El[I].Used And (Mdl^.El[I].Diag=D) And Mdl^.El[I].Hid Then Begin
    TLAdd(Pad(Mdl^.El[I].Num,9)+Mdl^.El[I].Name);LRef[TLN]:=I;
   End;
  If TLN=0 Then Begin
   TLAdd(T5('(aucun objet cach@e)','(no hidden object)',
     '(keine versteckten Objekte)','(ning@vn objeto oculto)',
     '(nessun oggetto nascosto)'));
   LRef[1]:=0;
  End;
  R:=ListBox(T5('Montrer','Show','Einblenden','Mostrar','Mostra'),
     T5('Montrer|Fermer','Show|Close','Einblenden|Schlie@7en','Mostrar|Cerrar',
       'Mostra|Chiudi'),Sel);
  If (R=1) And (Sel>=1) And (Sel<=TLN) And (LRef[Sel]>0) Then Begin
   PushUndo;Mdl^.El[LRef[Sel]].Hid:=False;
  End Else Done:=True;
 Until Done;
End;

{ direction des fleches : B, A, les deux, aucune }
Procedure CmdChgDir;
Var D,I: Integer;
Begin
 D:=CurDiag;If D=0 Then Exit;
 PushUndo;
 For I:=1 To MAXFL Do
  If Mdl^.Fl[I].Used And Mdl^.Fl[I].Sel And (Mdl^.Fl[I].Diag=D) Then
   Mdl^.Fl[I].Dir:=(Mdl^.Fl[I].Dir+1) Mod 4;
End;

Procedure SetFlowStyle(S: Integer);
Var D,I: Integer;
Begin
 D:=CurDiag;If D=0 Then Exit;
 PushUndo;
 For I:=1 To MAXFL Do
  If Mdl^.Fl[I].Used And Mdl^.Fl[I].Sel And (Mdl^.Fl[I].Diag=D) Then Begin
   If S=3 Then Mdl^.Fl[I].Dsh:=1-Mdl^.Fl[I].Dsh
   Else Begin Mdl^.Fl[I].Sty:=S;Mdl^.Fl[I].Bend:=False;End;
  End;
End;

{ ---- composantes (concepts avances) ---- }

{ ---- generation : noms codes ---- }

Procedure CmdGenCode;
Var I,N: Integer; PP,PS,PE: String; Ow: Boolean; C,Nm: String; K: Integer;
Begin
 FormBegin(T5('Noms cod@es','Coded Names','Codierte Namen',
   'Nombres codificados','Nomi codificati'));
 FormAdd(0,T5('Pr@efixe des processus','Process prefix','Prozesspr@1fix',
   'Prefijo de procesos','Prefisso dei processi'),'P',4,'');
 FormAdd(0,T5('Pr@efixe des d@ep@ots','Store prefix','Speicherpr@1fix',
   'Prefijo de almacenes','Prefisso degli archivi'),'D',4,'');
 FormAdd(0,T5('Pr@efixe des entit@es','Entity prefix','Entit@1tspr@1fix',
   'Prefijo de entidades','Prefisso delle entit@r'),'E',4,'');
 FormAdd(1,T5('Longueur maximale','Maximum length','Maximale L@1nge',
   'Longitud m@rxima','Lunghezza massima'),'12',2,'');
 FormAdd(2,T5('Remplacer les codes existants','Replace existing codes',
   'Vorhandene Codes ersetzen','Reemplazar c@pdigos existentes',
   'Sostituisci i codici esistenti'),'0',0,'');
 If Not RunForm Then Exit;
 PP:=Frm.Val[1];PS:=Frm.Val[2];PE:=Frm.Val[3];
 K:=Integer(Max2(4,Min2(20,ValInt(Frm.Val[4],12))));
 Ow:=Frm.Val[5]='1';
 PushUndo;
 N:=0;
 TLClear;
 TLAdd(T5('Noms cod@es','Coded names','Codierte Namen','Nombres codificados',
   'Nomi codificati'));
 TLAdd('');
 For I:=1 To MAXEL Do
  If Mdl^.El[I].Used And (Mdl^.El[I].Kind In [ekProc,ekStore,ekEnt]) Then Begin
   If Ow Or (Mdl^.El[I].Code='') Then Begin
    Nm:=Mdl^.El[I].Num;C:='';
    While Pos('.',Nm)>0 Do Begin Delete(Nm,Pos('.',Nm),1);End;
    Case Mdl^.El[I].Kind Of
     ekProc: C:=PP+Nm;
     ekStore: C:=PS+Nm;
     Else C:=PE+Nm;
    End;
    Mdl^.El[I].Code:=Copy(C,1,K);Inc(N);
   End;
   TLAdd(Pad(Mdl^.El[I].Code,K+2)+Mdl^.El[I].Name);
  End;
 ShowText(T5('Noms cod@es','Coded names','Codierte Namen','Nombres codificados',
   'Nomi codificati'));
End;

{ ---- generation : items communs a partir des noms de flux ---- }

Procedure CmdGenItems;
Var I,J,N,Slot: Integer; S: String; Found: Boolean;
Begin
 If MsgBox(T5('Cr@eer des items communs @a partir des noms de flux ?',
   'Create common items from flow names?',
   'Gemeinsame Elemente aus Flussnamen erstellen?',
   '@?Crear elementos comunes desde los nombres de flujo?',
   'Creare elementi comuni dai nomi dei flussi?'),4)<>1 Then Exit;
 PushUndo;N:=0;
 For I:=1 To MAXFL Do
  If Mdl^.Fl[I].Used And (Mdl^.Fl[I].Name<>'') Then Begin
   S:=Copy(Mdl^.Fl[I].Name,1,20);
   Found:=False;Slot:=0;
   For J:=1 To MAXDE Do Begin
    If Dict^[dcComm,J].Name=S Then Found:=True;
    If (Dict^[dcComm,J].Name='') And (Slot=0) Then Slot:=J;
   End;
   If (Not Found) And (Slot>0) Then Begin
    Dict^[dcComm,Slot].Name:=S;
    Dict^[dcComm,Slot].Desc:=Copy(Mdl^.Fl[I].Desc,1,44);
    Inc(N);
   End;
  End;
 Modified:=True;
 Msg(IntStr(N)+' '+T5('item(s) commun(s) cr@e@e(s).','common item(s) created.',
   'gemeinsame(s) Element(e) erstellt.','elemento(s) com@vn(es) creado(s).',
   'elemento/i comune/i creato/i.'));
End;

{ ---- generation : fichiers HTML ---- }

Function HtmlEsc(Const S: String): String;
Const
 Cp : Array[128..165] Of Byte = (199,252,233,226,228,224,229,231,234,235,
  232,239,238,236,196,197,201,230,198,244,246,242,251,249,255,214,220,
  162,163,165,80,102,225,237,243,250,241,209);
Var I: Integer; R: String; C: Byte;
Begin
 R:='';
 For I:=1 To Length(S) Do Begin
  C:=Ord(S[I]);
  Case S[I] Of
   '&': R:=R+'&amp;';
   '<': R:=R+'&lt;';
   '>': R:=R+'&gt;';
   Else If C>=128 Then Begin
     If C<=165 Then R:=R+'&#'+IntStr(Cp[C])+';' Else R:=R+'?';
    End Else R:=R+S[I];
  End;
 End;
 HtmlEsc:=R;
End;

Procedure CmdGenHtml;
Var FN: String; F: Text; D,I,N: Integer;
Begin
 FN:=ChangeExt(FileTitle,'HTM');
 If Not FileDlg(T5('Fichiers HTML','HTML Files','HTML-Dateien','Archivos HTML',
   'File HTML'),FtOne(T5('Pages HTML','HTML pages','HTML-Seiten','P@rginas HTML',
   'Pagine HTML'),'HTM'),True,FN) Then Exit;
 FN:=AddExt(TrimStr(FN),'HTM');
 {$I-}
 Assign(F,FN);Rewrite(F);
 {$I+}
 If IOResult<>0 Then Begin Msg(T5('Erreur d''@ecriture du fichier.',
   'File write error.','Fehler beim Schreiben der Datei.',
   'Error al escribir el archivo.','Errore di scrittura del file.'));Exit;End;
 WriteLn(F,'<html><head><title>',HtmlEsc(Cfg.MName),'</title></head><body>');
 WriteLn(F,'<h1>',HtmlEsc(Cfg.MName),'</h1>');
 WriteLn(F,'<p>',HtmlEsc(Cfg.MDesc),'</p>');
 N:=0;
 For D:=1 To MAXDG Do
  If Mdl^.Dg[D].Used Then Begin
   Inc(N);
   WriteLn(F,'<h2>',HtmlEsc(DiagTitle(D)),'</h2>');
   WriteLn(F,'<table border="1"><tr><th>#</th><th>',
     T5('Nom','Name','Name','Nombre','Nome'),'</th><th>Description</th></tr>');
   For I:=1 To MAXEL Do
    If Mdl^.El[I].Used And (Mdl^.El[I].Diag=D) And (Mdl^.El[I].Kind In [ekProc,
      ekStore,ekEnt]) Then
     WriteLn(F,'<tr><td>',HtmlEsc(Mdl^.El[I].Num),'</td><td>',
       HtmlEsc(Mdl^.El[I].Name),
       '</td><td>',HtmlEsc(Mdl^.El[I].Desc),'</td></tr>');
   WriteLn(F,'</table>');
   WriteLn(F,'<ul>');
   For I:=1 To MAXFL Do
    If Mdl^.Fl[I].Used And (Mdl^.Fl[I].Diag=D) Then
     WriteLn(F,'<li>',HtmlEsc(Mdl^.Fl[I].Num),' ',HtmlEsc(Mdl^.Fl[I].Name),' (',
       HtmlEsc(ElName(FindEl(Mdl^.Fl[I].A))),' &gt; ',
         HtmlEsc(ElName(FindEl(Mdl^.Fl[I].B))),')</li>');
   WriteLn(F,'</ul>');
  End;
 WriteLn(F,'</body></html>');
 Close(F);
 Msg(IntStr(N)+' '+T5('diagramme(s) export@e(s) vers ',
   'diagram(s) exported to ','Diagramm(e) exportiert nach ',
   'diagrama(s) exportado(s) a ','diagramma/i esportato/i in ')+FN);
End;

{ ---- generation : a partir de gabarits ---- }

Procedure CmdGenTpl;
Var TN,ON,L,O: String; F,G: Text; I,P: Integer; Rep: Boolean;
Function Subst(S: String; E: Integer): String;
Var Q: Integer;
Begin
 Q:=Pos('%NUM%',S);
 While Q>0 Do Begin Delete(S,Q,5);Insert(Mdl^.El[E].Num,S,Q);Q:=Pos('%NUM%',S);
   End;
 Q:=Pos('%NAME%',S);
 While Q>0 Do Begin Delete(S,Q,6);Insert(Mdl^.El[E].Name,S,Q);Q:=Pos('%NAME%',
   S);End;
 Q:=Pos('%DESC%',S);
 While Q>0 Do Begin Delete(S,Q,6);Insert(Mdl^.El[E].Desc,S,Q);Q:=Pos('%DESC%',
   S);End;
 Q:=Pos('%CODE%',S);
 While Q>0 Do Begin Delete(S,Q,6);Insert(Mdl^.El[E].Code,S,Q);Q:=Pos('%CODE%',
   S);End;
 Subst:=S;
End;
Begin
 TN:='SR.TPL';ON:=ChangeExt(FileTitle,'TXT');
 FormBegin(T5('@A partir de gabarits','From Templates','Aus Vorlagen',
   'Desde plantillas','Da modelli'));
 FormAdd(0,T5('Gabarit','Template','Vorlage','Plantilla','Modello'),TN,60,'');
 FormAdd(0,T5('Fichier g@en@er@e','Output file','Ausgabedatei',
   'Archivo generado','File generato'),ON,60,'');
 Frm.Info:=T5('Lignes avec %NUM% %NAME% %DESC% %CODE% : r@ep@et@ees par '+
   'processus','Lines with %NUM% %NAME% %DESC% %CODE%: repeated per process',
   'Zeilen mit %NUM% %NAME% %DESC% %CODE%: pro Prozess',
   'L@jneas con %NUM% %NAME% %DESC% %CODE%: por proceso',
   'Righe con %NUM% %NAME% %DESC% %CODE%: per processo');
 If Not RunForm Then Exit;
 TN:=TrimStr(Frm.Val[1]);ON:=TrimStr(Frm.Val[2]);
 If Not FileExists(TN) Then Begin
  {$I-}
  Assign(G,TN);Rewrite(G);
  {$I+}
  If IOResult=0 Then Begin
   WriteLn(G,'Processus / Processes');
   WriteLn(G,'%NUM% %NAME% - %DESC%');
   Close(G);
  End;
  Msg(T5('Gabarit cr@e@e : ','Template created: ','Vorlage erstellt: ',
    'Plantilla creada: ','Modello creato: ')+TN);
  Exit;
 End;
 {$I-}
 Assign(F,TN);Reset(F);Assign(G,ON);Rewrite(G);
 {$I+}
 If IOResult<>0 Then Begin Msg(T5('Erreur d''@ecriture du fichier.',
   'File write error.','Fehler beim Schreiben der Datei.',
   'Error al escribir el archivo.','Errore di scrittura del file.'));Exit;End;
 P:=0;
 While Not Eof(F) Do Begin
  ReadLn(F,L);
  Rep:=(Pos('%NUM%',L)>0) Or (Pos('%NAME%',L)>0) Or (Pos('%DESC%',L)>0) Or
    (Pos('%CODE%',L)>0);
  If Rep Then Begin
   For I:=1 To MAXEL Do
    If Mdl^.El[I].Used And (Mdl^.El[I].Kind=ekProc) Then Begin
     O:=Subst(L,I);WriteLn(G,O);Inc(P);
    End;
  End Else WriteLn(G,L);
 End;
 Close(F);Close(G);
 Msg(IntStr(P)+' '+T5('ligne(s) g@en@er@ee(s) vers ','line(s) generated to ',
   'Zeile(n) erzeugt nach ','l@jnea(s) generada(s) en ',
   'riga/e generata/e in ')+ON);
End;

{ ---- epurer ---- }

Procedure CmdEpurer;
Var I,J,N,NI,NO,D,K: Integer; OF1,OE,OD,OU: Boolean; Used: Boolean;
Begin
 FormBegin(T5('@Epurer','Cleanup','Bereinigen','Depurar','Purifica'));
 FormAdd(2,T5('Flux orphelins','Orphan flows','Verwaiste Fl@3sse',
   'Flujos hu@erfanos','Flussi orfani'),'1',0,'');
 FormAdd(2,T5('Entit@es et d@ep@ots non connect@es',
   'Unconnected entities and stores','Nicht verbundene Entit@1ten und Speicher',
   'Entidades y almacenes no conectados','Entit@r e archivi non collegati'),'1',
   0,'');
 FormAdd(2,T5('Diagrammes vides','Empty diagrams','Leere Diagramme',
   'Diagramas vac@jos','Diagrammi vuoti'),'1',0,'');
 FormAdd(2,T5('Ressources et qualificatifs inutilis@es',
   'Unused resources and qualifiers','Unbenutzte Ressourcen und Qualifizierer',
   'Recursos y calificadores sin uso','Risorse e qualificatori inutilizzati'),
   '0',0,'');
 If Not RunForm Then Exit;
 OF1:=Frm.Val[1]='1';OE:=Frm.Val[2]='1';OD:=Frm.Val[3]='1';OU:=Frm.Val[4]='1';
 PushUndo;N:=0;
 If OF1 Then
  For I:=1 To MAXFL Do
   If Mdl^.Fl[I].Used And ((FindEl(Mdl^.Fl[I].A)=0) Or (FindEl(Mdl^.Fl[I].B)=0))
     Then Begin
    Mdl^.Fl[I].Used:=False;Inc(N);
   End;
 If OE Then
  For I:=1 To MAXEL Do
   If Mdl^.El[I].Used And (Mdl^.El[I].Kind In [ekStore,ekEnt]) Then Begin
    FlowCount(Mdl^.El[I].Id,NI,NO);
    If NI+NO=0 Then Begin DelEl(I);Inc(N);End;
   End;
 If OD Then
  For D:=1 To MAXDG Do
   If Mdl^.Dg[D].Used And (Mdl^.Dg[D].Parent<>0) Then Begin
    K:=0;
    For I:=1 To MAXEL Do If Mdl^.El[I].Used And (Mdl^.El[I].Diag=D) Then Inc(K);
    If K=0 Then Begin
     I:=FindEl(Mdl^.Dg[D].Parent);
     If I>0 Then Mdl^.El[I].Child:=0;
     DelDiag(D);Inc(N);
    End;
   End;
 If OU Then Begin
  For J:=1 To MAXDE Do Begin
   If Dict^[dcRes,J].Name<>'' Then Begin
    Used:=False;
    For I:=1 To MAXEL Do If Mdl^.El[I].Used And (Mdl^.El[I].Res=J) Then
      Used:=True;
    If Not Used Then Begin Dict^[dcRes,J].Name:='';Dict^[dcRes,J].Desc:='';
      Inc(N);End;
   End;
   If Dict^[dcQual,J].Name<>'' Then Begin
    Used:=False;
    For I:=1 To MAXFL Do If Mdl^.Fl[I].Used And (Mdl^.Fl[I].Qual=J) Then
      Used:=True;
    If Not Used Then Begin Dict^[dcQual,J].Name:='';Dict^[dcQual,J].Desc:='';
      Inc(N);End;
   End;
  End;
 End;
 FixWindows;
 Msg(IntStr(N)+' '+T5('@el@ement(s) supprim@e(s).','item(s) removed.',
   'Element(e) entfernt.','elemento(s) eliminado(s).','elemento/i rimosso/i.'));
End;

{ ---- notice (note jaune sur un objet) ---- }

Procedure NoticeOn(I: Integer);
Var S: String;
Begin
 S:=Mdl^.El[I].Note;
 If InputBox(T5('Notice','Notice','Notiz','Nota','Nota'),T5('Texte :','Text:',
   'Text:','Texto:','Testo:'),S,60) Then Begin
  PushUndo;Mdl^.El[I].Note:=S;
 End;
End;

{ ---- options ---- }

Procedure CmdOptions;
Begin
 FormBegin(T5('Options','Options','Optionen','Opciones','Opzioni'));
 FormAdd(4,T5('Formalisme','Formalism','Formalismus','Formalismo','Formalismo'),
   IntStr(Cfg.Notation),0,NotOpts);
 FormAdd(2,T5('Aimanter @a la grille','Snap to grid','Am Raster ausrichten',
   'Ajustar a la cuadr@jcula','Allinea alla griglia'),Chr(48+Ord(Cfg.Snap)),0,
   '');
 FormAdd(1,T5('Pas de la grille','Grid size','Rastergr@2@7e',
   'Tama@no de cuadr@jcula','Passo della griglia'),IntStr(Cfg.Grid),3,'');
 FormAdd(2,T5('Afficher la grille','Show grid','Raster anzeigen',
   'Mostrar cuadr@jcula','Mostra griglia'),Chr(48+Ord(Cfg.ShowGrid)),0,'');
 FormAdd(2,T5('Montrer les noms des flux','Show flow names','Flussnamen zeigen',
   'Mostrar nombres de flujos','Mostra nomi dei flussi'),
   Chr(48+Ord(Cfg.ShName)),0,'');
 FormAdd(2,T5('Montrer les qualificatifs','Show qualifiers',
   'Qualifizierer zeigen','Mostrar calificadores','Mostra qualificatori'),
   Chr(48+Ord(Cfg.ShQual)),0,'');
 FormAdd(2,T5('Montrer les num@eros','Show numbers','Nummern zeigen',
   'Mostrar n@vmeros','Mostra numeri'),Chr(48+Ord(Cfg.ShNum)),0,'');
 FormAdd(2,T5('Montrer les ressources','Show resources','Ressourcen zeigen',
   'Mostrar recursos','Mostra risorse'),Chr(48+Ord(Cfg.ShRes)),0,'');
 FormAdd(2,T5('Cadrage automatique','Automatic fit to text',
   'Automatisch an Text anpassen','Ajuste autom@rtico al texto',
   'Adatta automaticamente al testo'),Chr(48+Ord(Cfg.AutoFit)),0,'');
 FormAdd(4,T5('Style des nouveaux flux','New flow style','Stil neuer Fl@3sse',
   'Estilo de flujos nuevos','Stile dei nuovi flussi'),IntStr(Cfg.DefSty+1),0,
   T5('Angulaire|Orthogonal|Courbe','Angular|Orthogonal|Curved',
   'Eckig|Orthogonal|Kurve','Angular|Ortogonal|Curvo',
   'Angolare|Ortogonale|Curvo'));
 FormAdd(2,T5('Double-clic ouvre l''enfant','Double-click opens child',
   'Doppelklick @2ffnet Unterdiagramm','Doble clic abre el hijo',
   'Doppio clic apre il figlio'),Chr(48+Ord(Cfg.AutoOpen)),0,'');
 FormAdd(2,T5('Pr@ef@erences des processus...','Process preferences...',
   'Prozessvorgaben...','Preferencias de procesos...',
   'Preferenze dei processi...'),'0',0,'');
 If RunForm Then Begin
  Cfg.Notation:=ValInt(Frm.Val[1],1);
  Cfg.Snap:=Frm.Val[2]='1';
  Cfg.Grid:=Integer(Max2(2,Min2(100,ValInt(Frm.Val[3],10))));
  Cfg.ShowGrid:=Frm.Val[4]='1';
  Cfg.ShName:=Frm.Val[5]='1';Cfg.ShQual:=Frm.Val[6]='1';
  Cfg.ShNum:=Frm.Val[7]='1';Cfg.ShRes:=Frm.Val[8]='1';
  Cfg.AutoFit:=Frm.Val[9]='1';
  Cfg.DefSty:=Byte(ValInt(Frm.Val[10],1)-1);
  Cfg.AutoOpen:=Frm.Val[11]='1';
  Modified:=True;
  If Frm.Val[12]='1' Then ProcPrefs;
 End;
End;

{ ====================================================================== }
{                  EDITION A LA SOURIS DANS LE DIAGRAMME                 }
{ ====================================================================== }

Procedure XorRect(X1,Y1,X2,Y2: Integer);
Begin
 SetWriteMode(XORPut);
 SetColor(cWht);
 SetLineStyle(SolidLn,0,1);
 Rectangle(X1,Y1,X2,Y2);
 SetWriteMode(CopyPut);
End;

Procedure XorLine(X1,Y1,X2,Y2: Integer);
Begin
 SetWriteMode(XORPut);
 SetColor(cWht);
 SetLineStyle(SolidLn,0,1);
 Line(X1,Y1,X2,Y2);
 SetWriteMode(CopyPut);
End;

Function HitElem(D: Integer; PX,PY: LongInt): Integer;
Var I,Best: Integer;
Begin
 Best:=0;
 For I:=1 To MAXEL Do
  If Mdl^.El[I].Used And (Mdl^.El[I].Diag=D) And Not Mdl^.El[I].Hid Then
   If InBox(PX,PY,SXc(Mdl^.El[I].X),SYc(Mdl^.El[I].Y),
     SXc(Mdl^.El[I].X+Mdl^.El[I].W),SYc(Mdl^.El[I].Y+Mdl^.El[I].H)) Then Begin
    If (Best=0) Or (Mdl^.El[I].Z>Mdl^.El[Best].Z) Then Best:=I;
   End;
 HitElem:=Best;
End;

Function DistSeg2(PX,PY,AX,AY,BX,BY: LongInt): LongInt;
Var DX,DY,T,L2,QX,QY: LongInt;
Begin
 DX:=BX-AX;DY:=BY-AY;L2:=DX*DX+DY*DY;
 If L2=0 Then T:=0 Else T:=((PX-AX)*DX+(PY-AY)*DY)*1000 Div L2;
 If T<0 Then T:=0;If T>1000 Then T:=1000;
 QX:=AX+DX*T Div 1000;QY:=AY+DY*T Div 1000;
 DistSeg2:=(PX-QX)*(PX-QX)+(PY-QY)*(PY-QY);
End;

Function HitFlow(D: Integer; PX,PY: LongInt): Integer;
Var I,K: Integer;
Begin
 HitFlow:=0;
 For I:=1 To MAXFL Do
  If Mdl^.Fl[I].Used And (Mdl^.Fl[I].Diag=D) And Not Mdl^.Fl[I].Hid And
    FlowPath(I) Then
   For K:=1 To FPN-1 Do
    If DistSeg2(PX,PY,SXc(FPX[K]),SYc(FPY[K]),SXc(FPX[K+1]),SYc(FPY[K+1]))<=25
      Then HitFlow:=I;
End;

Procedure ClipView(W: Integer);
Var X1,Y1,X2,Y2: Integer;
Begin
 CanvasRect(W,X1,Y1,X2,Y2);
 SetViewPort(X1,Y1,X2,Y2,True);
End;

Procedure NoClip;
Begin
 SetViewPort(0,0,SCR_W-1,SCR_H-1,True);
End;

{ deplacement de la selection avec contours XOR }
Procedure MoveDrag(W: Integer; SX0,SY0: LongInt);
Var D,I,F,First: Integer; E: TEvent; DX,DY,NDX,NDY: LongInt; Moved,Cancel:
  Boolean;
Procedure Outlines;
Var K: Integer;
Begin
 For K:=1 To MAXEL Do
  If Mdl^.El[K].Used And Mdl^.El[K].Sel And (Mdl^.El[K].Diag=D) Then
   XorRect(SXc(Mdl^.El[K].X+DX),SYc(Mdl^.El[K].Y+DY),
     SXc(Mdl^.El[K].X+Mdl^.El[K].W+DX),SYc(Mdl^.El[K].Y+Mdl^.El[K].H+DY));
End;
Begin
 D:=Wn[W].Diag;
 First:=0;
 For I:=1 To MAXEL Do If (First=0) And Mdl^.El[I].Used And Mdl^.El[I].Sel And
   (Mdl^.El[I].Diag=D) Then First:=I;
 If First=0 Then Exit;
 DX:=0;DY:=0;Moved:=False;Cancel:=False;
 HideMouse;ClipView(W);ShowMouse;
 Repeat
  PollEvent(E);
  If E.Kind=1 Then If E.Key=K_ESC Then Cancel:=True;
  If E.Kind=4 Then Begin
   NDX:=SnapV(Mdl^.El[First].X+(E.X-CVX-SX0)*100 Div VZ)-Mdl^.El[First].X;
   NDY:=SnapV(Mdl^.El[First].Y+(E.Y-CVY-SY0)*100 Div VZ)-Mdl^.El[First].Y;
   If (NDX<>DX) Or (NDY<>DY) Then Begin
    HideMouse;
    If Moved Then Outlines;
    DX:=NDX;DY:=NDY;Moved:=True;
    Outlines;
    ShowMouse;
   End;
  End;
 Until (E.Kind=3) Or Cancel;
 HideMouse;
 If Moved Then Outlines;
 NoClip;ShowMouse;
 If Moved And Not Cancel And ((DX<>0) Or (DY<>0)) Then Begin
  PushUndo;
  For I:=1 To MAXEL Do
   If Mdl^.El[I].Used And Mdl^.El[I].Sel And (Mdl^.El[I].Diag=D) Then Begin
    Mdl^.El[I].X:=Mdl^.El[I].X+Integer(DX);
      Mdl^.El[I].Y:=Mdl^.El[I].Y+Integer(DY);
   End;
  For F:=1 To MAXFL Do
   If Mdl^.Fl[F].Used And (Mdl^.Fl[F].Diag=D) And Mdl^.Fl[F].Bend Then Begin
    If Mdl^.El[FindEl(Mdl^.Fl[F].A)].Sel And Mdl^.El[FindEl(Mdl^.Fl[F].B)].Sel
      Then Begin
     Mdl^.Fl[F].BX:=Mdl^.Fl[F].BX+Integer(DX);
       Mdl^.Fl[F].BY:=Mdl^.Fl[F].BY+Integer(DY);
    End;
   End;
 End;
End;

Procedure ResizeDrag(W,I,H: Integer);
Var D: Integer; E: TEvent; X1,Y1,X2,Y2,NX1,NY1,NX2,NY2: LongInt; Moved,Cancel:
  Boolean;
Begin
 D:=Wn[W].Diag;
 X1:=Mdl^.El[I].X;Y1:=Mdl^.El[I].Y;X2:=X1+Mdl^.El[I].W;Y2:=Y1+Mdl^.El[I].H;
 NX1:=X1;NY1:=Y1;NX2:=X2;NY2:=Y2;Moved:=False;Cancel:=False;
 HideMouse;ClipView(W);ShowMouse;
 Repeat
  PollEvent(E);
  If E.Kind=1 Then If E.Key=K_ESC Then Cancel:=True;
  If E.Kind=4 Then Begin
   HideMouse;
   If Moved Then XorRect(SXc(NX1),SYc(NY1),SXc(NX2),SYc(NY2));
   NX1:=X1;NY1:=Y1;NX2:=X2;NY2:=Y2;
   If H In [1,7,8] Then NX1:=SnapV(MXc(E.X-CVX));
   If H In [3,4,5] Then NX2:=SnapV(MXc(E.X-CVX));
   If H In [1,2,3] Then NY1:=SnapV(MYc(E.Y-CVY));
   If H In [5,6,7] Then NY2:=SnapV(MYc(E.Y-CVY));
   If NX2-NX1<24 Then Begin If H In [1,7,8] Then NX1:=NX2-24 Else NX2:=NX1+24;
     End;
   If NY2-NY1<14 Then Begin If H In [1,2,3] Then NY1:=NY2-14 Else NY2:=NY1+14;
     End;
   XorRect(SXc(NX1),SYc(NY1),SXc(NX2),SYc(NY2));Moved:=True;
   ShowMouse;
  End;
 Until (E.Kind=3) Or Cancel;
 HideMouse;
 If Moved Then XorRect(SXc(NX1),SYc(NY1),SXc(NX2),SYc(NY2));
 NoClip;ShowMouse;
 If Moved And Not Cancel Then Begin
  PushUndo;
  Mdl^.El[I].X:=Integer(NX1);Mdl^.El[I].Y:=Integer(NY1);
  Mdl^.El[I].W:=Integer(NX2-NX1);Mdl^.El[I].H:=Integer(NY2-NY1);
 End;
End;

Procedure Marquee(W: Integer; SX0,SY0: LongInt; Extend: Boolean);
Var D,I: Integer; E: TEvent; X1,Y1,X2,Y2,CX,CY: LongInt; Moved,Cancel: Boolean;
  A,B: Integer;
    FX1,FY1,FX2,FY2: LongInt; LX1,LY1,LX2,LY2: Integer;
Begin
 D:=Wn[W].Diag;
 LX1:=SX0;LY1:=SY0;LX2:=SX0;LY2:=SY0;Moved:=False;Cancel:=False;
 HideMouse;ClipView(W);ShowMouse;
 Repeat
  PollEvent(E);
  If E.Kind=1 Then If E.Key=K_ESC Then Cancel:=True;
  If E.Kind=4 Then Begin
   HideMouse;
   If Moved Then XorRect(LX1,LY1,LX2,LY2);
   LX2:=E.X-CVX;LY2:=E.Y-CVY;Moved:=True;
   XorRect(LX1,LY1,LX2,LY2);
   ShowMouse;
  End;
 Until (E.Kind=3) Or Cancel;
 HideMouse;
 If Moved Then XorRect(LX1,LY1,LX2,LY2);
 NoClip;ShowMouse;
 If Not Extend Then ClearSel;
 If Moved And Not Cancel Then Begin
  X1:=Min2(MXc(LX1),MXc(LX2));X2:=Max2(MXc(LX1),MXc(LX2));
  Y1:=Min2(MYc(LY1),MYc(LY2));Y2:=Max2(MYc(LY1),MYc(LY2));
  For I:=1 To MAXEL Do
   If Mdl^.El[I].Used And (Mdl^.El[I].Diag=D) And Not Mdl^.El[I].Hid Then
    If (Mdl^.El[I].X<=X2) And (Mdl^.El[I].X+Mdl^.El[I].W>=X1) And
       (Mdl^.El[I].Y<=Y2) And (Mdl^.El[I].Y+Mdl^.El[I].H>=Y1) Then
         Mdl^.El[I].Sel:=True;
  For I:=1 To MAXFL Do
   If Mdl^.Fl[I].Used And (Mdl^.Fl[I].Diag=D) And Not Mdl^.Fl[I].Hid And
     FlowGeom(I,FX1,FY1,FX2,FY2) Then Begin
    CX:=(FX1+FX2) Div 2;CY:=(FY1+FY2) Div 2;
    If (CX>=X1) And (CX<=X2) And (CY>=Y1) And (CY<=Y2) Then
      Mdl^.Fl[I].Sel:=True;
   End;
 End;
 A:=0;B:=0;
End;

Procedure NameNewFlow(F: Integer);
Var S: String;
Begin
 S:='';
 If InputBox(T5('Nom du flux','Flow name','Flussname','Nombre del flujo',
   'Nome del flusso'),
    T5('Nom :','Name:','Name:','Nombre:','Nome:'),S,30) Then Begin
  Mdl^.Fl[F].Name:=S;
 End;
End;

Procedure FlowTool(W: Integer; PX,PY: LongInt);
Var D,A,B,F: Integer; E: TEvent; CX,CY,LX,LY: Integer; Done,Drag,Moved: Boolean;
Begin
 D:=Wn[W].Diag;
 A:=HitElem(D,PX,PY);
 If (A=0) Or (Mdl^.El[A].Kind>ekEnt) Then Exit;
 CX:=SXc(Mdl^.El[A].X+Mdl^.El[A].W Div 2);CY:=SYc(Mdl^.El[A].Y+Mdl^.El[A].H Div
   2);
 LX:=CX;LY:=CY;Done:=False;Drag:=True;Moved:=False;
 HideMouse;ClipView(W);ShowMouse;
 Repeat
  PollEvent(E);
  If E.Kind=1 Then Begin If E.Key=K_ESC Then Done:=True;End;
  If E.Kind=4 Then Begin
   HideMouse;
   If Moved Then XorLine(CX,CY,LX,LY);
   LX:=E.X-CVX;LY:=E.Y-CVY;Moved:=True;
   XorLine(CX,CY,LX,LY);
   ShowMouse;
  End;
  If ((E.Kind=3) And Drag) Or ((E.Kind=2) And Not Drag) Then Begin
   B:=HitElem(D,E.X-CVX,E.Y-CVY);
   If (B>0) And (B<>A) Then Begin
    HideMouse;If Moved Then XorLine(CX,CY,LX,LY);Moved:=False;NoClip;ShowMouse;
    If (Mdl^.El[B].Kind=ekText) Or Not FlowOK(Mdl^.El[A].Kind,Mdl^.El[B].Kind)
      Then
     Msg(T5('Un flux doit relier un processus @a un autre objet.',
       'A flow must connect a process to another object.',
       'Ein Fluss muss einen Prozess mit einem anderen Objekt verbinden.',
       'Un flujo debe conectar un proceso con otro objeto.',
       'Un flusso deve collegare un processo a un altro oggetto.'))
    Else Begin
     PushUndo;
     F:=NewFl(D,Mdl^.El[A].Id,Mdl^.El[B].Id);
     If F>0 Then Begin ClearSel;Mdl^.Fl[F].Sel:=True;NameNewFlow(F);End;
    End;
    Done:=True;
    HideMouse;ClipView(W);ShowMouse;
   End Else Begin
    If E.Kind=3 Then Drag:=False Else Done:=True;
   End;
  End;
 Until Done;
 HideMouse;
 If Moved Then XorLine(CX,CY,LX,LY);
 NoClip;ShowMouse;
End;

Procedure BendDrag(W,F: Integer);
Var E: TEvent; X1,Y1,X2,Y2: LongInt; LX,LY: Integer; Moved,Cancel: Boolean; SA,
  SB,EA,EB: Integer;
Begin
 If Not FlowGeom(F,X1,Y1,X2,Y2) Then Exit;
 SA:=SXc(X1);SB:=SYc(Y1);EA:=SXc(X2);EB:=SYc(Y2);
 LX:=0;LY:=0;Moved:=False;Cancel:=False;
 HideMouse;ClipView(W);ShowMouse;
 Repeat
  PollEvent(E);
  If E.Kind=1 Then If E.Key=K_ESC Then Cancel:=True;
  If E.Kind=4 Then Begin
   HideMouse;
   If Moved Then Begin XorLine(SA,SB,LX,LY);XorLine(LX,LY,EA,EB);End;
   LX:=E.X-CVX;LY:=E.Y-CVY;Moved:=True;
   XorLine(SA,SB,LX,LY);XorLine(LX,LY,EA,EB);
   ShowMouse;
  End;
 Until (E.Kind=3) Or Cancel;
 HideMouse;
 If Moved Then Begin XorLine(SA,SB,LX,LY);XorLine(LX,LY,EA,EB);End;
 NoClip;ShowMouse;
 If Moved And Not Cancel Then Begin
  PushUndo;
  Mdl^.Fl[F].Bend:=True;
  Mdl^.Fl[F].BX:=SnapV(MXc(LX));Mdl^.Fl[F].BY:=SnapV(MYc(LY));
 End;
End;

Procedure PlaceElem(W,Kind: Integer; PX,PY: LongInt);
Var D,I: Integer; S: String;
Begin
 D:=Wn[W].Diag;
 PushUndo;
 I:=NewEl(Kind,D,Integer(MXc(PX)),Integer(MYc(PY)));
 If I=0 Then Begin Msg(T5('Trop d''objets.','Too many objects.',
   'Zu viele Objekte.','Demasiados objetos.','Troppi oggetti.'));Exit;End;
 Mdl^.El[I].X:=SnapV(Mdl^.El[I].X);Mdl^.El[I].Y:=SnapV(Mdl^.El[I].Y);
 If Mdl^.El[I].X<6 Then Mdl^.El[I].X:=6;
 If Mdl^.El[I].Y<30 Then Mdl^.El[I].Y:=30;
 ClearSel;Mdl^.El[I].Sel:=True;
 LastEl:=I;
 CurTool:=tlSelect;
 If Kind=ekText Then Begin
  S:=Mdl^.El[I].Name;
  If InputBox(T5('Texte','Text','Text','Texto','Testo'),T5('Texte :','Text:',
    'Text:','Texto:','Testo:'),S,40) Then Mdl^.El[I].Name:=S;
 End;
End;

Procedure PickDict(Cat: Integer; Var Cur: Integer; Const Title: String);
Begin
 FormBegin(Title);
 FormAdd(3,ListTitle(6,Cat),IntStr(Cur),0,IntStr(Cat));
 If RunForm Then Cur:=ValInt(Frm.Val[1],0);
End;

{ fusion de deux objets de meme genre }
Procedure FuseClick(I: Integer);
Var K: Integer;
Begin
 If I=0 Then Begin FuseA:=0;StatMsg:='';Exit;End;
 If Mdl^.El[I].Kind>ekEnt Then Exit;
 If (FuseA=0) Or Not Mdl^.El[FuseA].Used Or (FuseA=I) Then Begin
  FuseA:=I;ClearSel;Mdl^.El[I].Sel:=True;
  StatMsg:=T5('Fusion : cliquez l''objet @a fusionner.',
    'Merge: click the object to merge.',
    'Fusion: Objekt zum Verschmelzen anklicken.',
    'Fusi@pn: pulse el objeto a fusionar.',
    'Fusione: fare clic sull''oggetto da unire.');
  Exit;
 End;
 If Mdl^.El[FuseA].Kind<>Mdl^.El[I].Kind Then Begin
  Msg(T5('Les deux objets doivent @etre du m@eme genre.',
    'Both objects must be of the same kind.',
    'Beide Objekte m@3ssen gleicher Art sein.',
    'Ambos objetos deben ser del mismo tipo.',
    'I due oggetti devono essere dello stesso tipo.'));
  FuseA:=0;StatMsg:='';Exit;
 End;
 PushUndo;
 For K:=1 To MAXFL Do
  If Mdl^.Fl[K].Used Then Begin
   If Mdl^.Fl[K].A=Mdl^.El[I].Id Then Mdl^.Fl[K].A:=Mdl^.El[FuseA].Id;
   If Mdl^.Fl[K].B=Mdl^.El[I].Id Then Mdl^.Fl[K].B:=Mdl^.El[FuseA].Id;
   If Mdl^.Fl[K].A=Mdl^.Fl[K].B Then Mdl^.Fl[K].Used:=False;
  End;
 DelEl(I);
 ClearSel;Mdl^.El[FuseA].Sel:=True;
 FuseA:=0;StatMsg:='';CurTool:=tlSelect;
 FixWindows;
End;

{ changement de hierarchie : deplace un objet vers un autre diagramme }
Procedure MoveToLevel(I: Integer);
Var T,K,N,Sel,R: Integer; Cyc: Boolean;
Begin
 TLClear;
 For T:=1 To MAXDG Do
  If Mdl^.Dg[T].Used And (T<>Mdl^.El[I].Diag) Then Begin
   TLAdd(Pad(IntStr(T),4)+Pad(Mdl^.Dg[T].Title,40));LRef[TLN]:=T;
  End;
 If TLN=0 Then Exit;
 Sel:=1;
 R:=ListBox(T5('Changement de hi@erarchie','Change Hierarchy',
   'Hierarchie @1ndern','Cambio de jerarqu@ja','Cambio di gerarchia'),
   T5('D@eplacer|Annuler','Move|Cancel','Verschieben|Abbrechen',
     'Mover|Cancelar','Sposta|Annulla'),Sel);
 If (R<>1) Or (Sel<1) Or (Sel>TLN) Then Exit;
 T:=LRef[Sel];
 Cyc:=False;K:=T;
 While K>0 Do Begin
  If (Mdl^.El[I].Child=K) Then Cyc:=True;
  N:=FindEl(Mdl^.Dg[K].Parent);
  If N>0 Then K:=Mdl^.El[N].Diag Else K:=0;
 End;
 If Cyc Then Begin
  Msg(T5('D@eplacement impossible (boucle dans la hi@erarchie).',
    'Move impossible (loop in the hierarchy).',
    'Verschieben unm@2glich (Schleife in der Hierarchie).',
    'Movimiento imposible (bucle en la jerarqu@ja).',
    'Spostamento impossibile (ciclo nella gerarchia).'));
  Exit;
 End;
 N:=0;
 For K:=1 To MAXFL Do
  If Mdl^.Fl[K].Used And ((Mdl^.Fl[K].A=Mdl^.El[I].Id) Or
    (Mdl^.Fl[K].B=Mdl^.El[I].Id)) Then Inc(N);
 If N>0 Then
  If MsgBox(T5('Les flux de l''objet seront supprim@es. Continuer ?',
    'The object''s flows will be deleted. Continue?',
    'Die Fl@3sse des Objekts werden gel@2scht. Fortfahren?',
    'Los flujos del objeto se eliminar@rn. @?Continuar?',
    'I flussi dell''oggetto saranno eliminati. Continuare?'),4)<>1 Then Exit;
 PushUndo;
 For K:=1 To MAXFL Do
  If Mdl^.Fl[K].Used And ((Mdl^.Fl[K].A=Mdl^.El[I].Id) Or
    (Mdl^.Fl[K].B=Mdl^.El[I].Id)) Then Mdl^.Fl[K].Used:=False;
 Mdl^.El[I].Diag:=T;
 If Mdl^.El[I].Kind=ekProc Then RenumAll;
 ClearSel;
 FixWindows;
End;

{ menu contextuel (clic droit) }
Procedure ContextMenu(W: Integer; PX,PY: LongInt);
Var D,I,F: Integer;
Begin
 D:=Wn[W].Diag;
 MCnt[16]:=0;
 I:=HitElem(D,PX,PY);
 If I>0 Then Begin
  If Not Mdl^.El[I].Sel Then Begin ClearSel;Mdl^.El[I].Sel:=True;End;
  MAdd(16,T5('Propri@et@es','Properties','Eigenschaften','Propiedades',
    'Propriet@r'),cmProps);
  If Mdl^.El[I].Kind=ekProc Then Begin
   MAdd(16,T5('D@ecomposer','Decompose','Zerlegen','Descomponer','Scomponi'),
     cmDecomp);
   MAdd(16,T5('Diagramme parent','Parent Diagram','@3bergeordnetes Diagramm',
     'Diagrama padre','Diagramma genitore'),cmParentUp);
  End;
  MAdd(16,'-',0);
  MAdd(16,T5('Couper|Ctrl+X','Cut|Ctrl+X','Ausschneiden|Strg+X','Cortar|Ctrl+X',
    'Taglia|Ctrl+X'),cmCut);
  MAdd(16,T5('Copier|Ctrl+C','Copy|Ctrl+C','Kopieren|Strg+C','Copiar|Ctrl+C',
    'Copia|Ctrl+C'),cmCopy);
  MAdd(16,T5('Dupliquer|Ctrl+D','Duplicate|Ctrl+D','Duplizieren|Strg+D',
    'Duplicar|Ctrl+D','Duplica|Ctrl+D'),cmDup);
  MAdd(16,T5('Effacer|Suppr','Clear|Del','L@2schen|Entf','Borrar|Supr',
    'Cancella|Canc'),cmClear);
  MAdd(16,'-',0);
  MAdd(16,T5('Cadrer|Ctrl+F','Fit to Text|Ctrl+F','An Text anpassen|Strg+F',
    'Ajustar al texto|Ctrl+F','Adatta al testo|Ctrl+F'),cmFitObj);
  MAdd(16,T5('Cacher|Ctrl+H','Hide|Ctrl+H','Ausblenden|Strg+H','Ocultar|Ctrl+H',
    'Nascondi|Ctrl+H'),cmHide);
  MAdd(16,T5('Mettre en @evidence','Highlight','Hervorheben','Resaltar',
    'Evidenzia'),cmHilite);
  MAdd(16,T5('Enlever la mise en @evidence','Remove Highlight',
    'Hervorhebung entfernen','Quitar resaltado','Rimuovi evidenziazione'),
    cmUnHilite);
  MAdd(16,T5('Premier plan','Bring to Front','In den Vordergrund',
    'Traer al frente','Porta in primo piano'),cmFront);
  MAdd(16,T5('Arri@gre-plan','Send to Back','In den Hintergrund',
    'Enviar al fondo','Porta in secondo piano'),cmBack);
 End Else Begin
  F:=HitFlow(D,PX,PY);
  If F>0 Then Begin
   If Not Mdl^.Fl[F].Sel Then Begin ClearSel;Mdl^.Fl[F].Sel:=True;End;
   MAdd(16,T5('Propri@et@es','Properties','Eigenschaften','Propiedades',
     'Propriet@r'),cmProps);
   MAdd(16,T5('Changer la direction|Ctrl+U','Change Direction|Ctrl+U',
     'Richtung @1ndern|Strg+U','Cambiar sentido|Ctrl+U',
     'Cambia direzione|Ctrl+U'),cmChgDir);
   MAdd(16,T5('Tendre|Ctrl+T','Straighten|Ctrl+T','Begradigen|Strg+T',
     'Enderezar|Ctrl+T','Raddrizza|Ctrl+T'),cmStraight);
   MAdd(16,'-',0);
   MAdd(16,T5('Style angulaire','Angular Style','Eckiger Stil','Estilo angular',
     'Stile angolare'),cmFlowSty0);
   MAdd(16,T5('Style orthogonal','Orthogonal Style','Orthogonaler Stil',
     'Estilo ortogonal','Stile ortogonale'),cmFlowSty1);
   MAdd(16,T5('Style courbe','Curved Style','Kurvenstil','Estilo curvo',
     'Stile curvo'),cmFlowSty2);
   MAdd(16,T5('Trait continu / discontinu','Solid / Dashed Line',
     'Durchgezogen / gestrichelt','L@jnea continua / discontinua',
     'Linea continua / tratteggiata'),cmFlowDash);
   MAdd(16,'-',0);
   MAdd(16,T5('Cacher|Ctrl+H','Hide|Ctrl+H','Ausblenden|Strg+H',
     'Ocultar|Ctrl+H','Nascondi|Ctrl+H'),cmHide);
   MAdd(16,T5('Replacer le libell@e','Reset Label','Beschriftung zur@3cksetzen',
     'Reubicar etiqueta','Riposiziona etichetta'),cmLabPlace);
   MAdd(16,T5('Effacer|Suppr','Clear|Del','L@2schen|Entf','Borrar|Supr',
     'Cancella|Canc'),cmClear);
  End Else Begin
   MAdd(16,T5('Coller|Ctrl+V','Paste|Ctrl+V','Einf@3gen|Strg+V','Pegar|Ctrl+V',
     'Incolla|Ctrl+V'),cmPaste);
   MAdd(16,T5('S@electionner tout|Ctrl+A','Select All|Ctrl+A',
     'Alles ausw@1hlen|Strg+A','Seleccionar todo|Ctrl+A',
     'Seleziona tutto|Ctrl+A'),cmSelAll);
   MAdd(16,'-',0);
   MAdd(16,T5('Taille normale','Normal Size','Normalgr@2@7e','Tama@no normal',
     'Dimensione normale'),cmZoomNorm);
   MAdd(16,T5('Panoramique','Panorama','Panorama','Panor@rmica','Panoramica'),
     cmZoomPan);
   MAdd(16,T5('Tout montrer','Show All','Alles einblenden','Mostrar todo',
     'Mostra tutto'),cmShowAll);
   MAdd(16,'-',0);
   MAdd(16,T5('Surface de travail...','Drawing Size...','Zeichnungsgr@2@7e...',
     'Tama@no del dibujo...','Dimensione disegno...'),cmDrawSize);
   MAdd(16,T5('Options...','Options...','Optionen...','Opciones...',
     'Opzioni...'),cmOptions);
  End;
 End;
 DrawAll;
 RunPopup(PopX,PopY);
End;

Procedure CanvasDown(W: Integer; X,Y: LongInt; Right,Dbl: Boolean);
Var D,CX1,CY1,CX2,CY2,I,F,H,K: Integer; PX,PY: LongInt; Q: Integer;
Begin
 SetView(W);
 CanvasRect(W,CX1,CY1,CX2,CY2);
 PX:=X;PY:=Y;
 D:=Wn[W].Diag;
 If CtxClick Then Begin
  If CurTool<>tlSelect Then CurTool:=tlSelect Else ContextMenu(W,PX,PY);
  Exit;
 End;
 Case CurTool Of
  tlProc: PlaceElem(W,ekProc,PX,PY);
  tlEnt: PlaceElem(W,ekEnt,PX,PY);
  tlStore: PlaceElem(W,ekStore,PX,PY);
  tlText: PlaceElem(W,ekText,PX,PY);
  tlRect: PlaceElem(W,ekRect,PX,PY);
  tlRRect: PlaceElem(W,ekRRect,PX,PY);
  tlEll: PlaceElem(W,ekEll,PX,PY);
  tlLineA,tlLineB,tlLineC: Begin
    PlaceElem(W,ekLine,PX,PY);
    If LastEl>0 Then Mdl^.El[LastEl].FS:=Byte(CurTool-tlLineA+1);
   End;
  tlNote: Begin
    I:=HitElem(D,PX,PY);
    If (I>0) And (Mdl^.El[I].Kind<=ekEnt) Then NoticeOn(I);
   End;
  tlFuse: FuseClick(HitElem(D,PX,PY));
  tlMove: Begin
    I:=HitElem(D,PX,PY);
    If (I>0) And (Mdl^.El[I].Kind<=ekEnt) Then MoveToLevel(I);
   End;
  tlFlow: FlowTool(W,PX,PY);
  tlQual: Begin
    F:=HitFlow(D,PX,PY);
    If F>0 Then Begin
     Q:=Mdl^.Fl[F].Qual;
     PickDict(dcQual,Q,T5('Qualifiant','Qualifier','Qualifizierer',
       'Calificador','Qualificatore'));
     If Q<>Mdl^.Fl[F].Qual Then Begin PushUndo;Mdl^.Fl[F].Qual:=Q;End;
    End;
   End;
  tlRes: Begin
    I:=HitElem(D,PX,PY);
    If (I>0) And (Mdl^.El[I].Kind=ekProc) Then Begin
     Q:=Mdl^.El[I].Res;
     PickDict(dcRes,Q,T5('Ressource','Resource','Ressource','Recurso',
       'Risorsa'));
     If Q<>Mdl^.El[I].Res Then Begin PushUndo;Mdl^.El[I].Res:=Q;End;
    End;
   End;
  Else Begin
   { outil de selection }
   K:=0;
   For I:=1 To MAXEL Do If Mdl^.El[I].Used And Mdl^.El[I].Sel And
     (Mdl^.El[I].Diag=D) Then Begin Inc(K);F:=I;End;
   If (K=1) And (SelFlCount(D)=0) Then Begin
    H:=HandleHit(F,PX,PY);
    If H>0 Then Begin ResizeDrag(W,F,H);Exit;End;
   End;
   I:=HitElem(D,PX,PY);
   If I>0 Then Begin
    If Dbl Then Begin
     If (Mdl^.El[I].Kind=ekProc) And (Mdl^.El[I].Child>0) And Cfg.AutoOpen And
       Mdl^.Dg[Mdl^.El[I].Child].Used Then Begin
      OpenFit(Mdl^.El[I].Child);
     End Else ElemProps(I);
     Exit;
    End;
    If Right Then Mdl^.El[I].Sel:=Not Mdl^.El[I].Sel
    Else If Not Mdl^.El[I].Sel Then Begin ClearSel;Mdl^.El[I].Sel:=True;End;
    DrawAll;
    If Not Right Then MoveDrag(W,X,Y);
   End Else Begin
    F:=HitFlow(D,PX,PY);
    If F>0 Then Begin
     If Dbl Then Begin FlowProps(F);Exit;End;
     If Right Then Mdl^.Fl[F].Sel:=Not Mdl^.Fl[F].Sel
     Else Begin ClearSel;Mdl^.Fl[F].Sel:=True;End;
     DrawAll;
     If Not Right Then BendDrag(W,F);
    End Else Marquee(W,X,Y,Right);
   End;
  End;
 End;
End;

{ ---- defilement ---- }

Function ScrollMouse(W: Integer; X,Y: LongInt): Boolean;
Var A,B,C,D,CX1,CY1,CX2,CY2,TL,TH,Th2,Tp: Integer; M,V: LongInt; E: TEvent; Off:
  LongInt;
Begin
 ScrollMouse:=False;
 WinRect(W,A,B,C,D);
 CanvasRect(W,CX1,CY1,CX2,CY2);
 { verticale }
 If InBox(X,Y,CX2+2,CY1,C-3,CY2) Then Begin
  ScrollMouse:=True;
  M:=ContentH(W);V:=CY2-CY1+1;
  TL:=CY1+16;TH:=CY2-16-TL;
  If Y<CY1+16 Then Dec(Wn[W].SY,24)
  Else If Y>CY2-16 Then Inc(Wn[W].SY,24)
  Else If (M>V) And (TH>10) Then Begin
   Th2:=TH*V Div M;If Th2<10 Then Th2:=10;
   Tp:=TL+(TH-Th2)*Wn[W].SY Div (M-V);
   If Y<Tp Then Dec(Wn[W].SY,V)
   Else If Y>Tp+Th2 Then Inc(Wn[W].SY,V)
   Else Begin
    Off:=Y-Tp;
    Repeat
     PollEvent(E);
     If E.Kind=4 Then Begin
      Wn[W].SY:=(E.Y-Off-TL)*(M-V) Div (TH-Th2);
      ClampScroll(W);DrawAll;
     End;
    Until E.Kind=3;
   End;
  End;
  ClampScroll(W);Exit;
 End;
 { horizontale }
 If InBox(X,Y,CX1,CY2+2,CX2,D-3) Then Begin
  ScrollMouse:=True;
  M:=ContentW(W);V:=CX2-CX1+1;
  TL:=CX1+16;TH:=CX2-16-TL;
  If X<CX1+16 Then Dec(Wn[W].SX,24)
  Else If X>CX2-16 Then Inc(Wn[W].SX,24)
  Else If (M>V) And (TH>10) Then Begin
   Th2:=TH*V Div M;If Th2<10 Then Th2:=10;
   Tp:=TL+(TH-Th2)*Wn[W].SX Div (M-V);
   If X<Tp Then Dec(Wn[W].SX,V)
   Else If X>Tp+Th2 Then Inc(Wn[W].SX,V)
   Else Begin
    Off:=X-Tp;
    Repeat
     PollEvent(E);
     If E.Kind=4 Then Begin
      Wn[W].SX:=(E.X-Off-TL)*(M-V) Div (TH-Th2);
      ClampScroll(W);DrawAll;
     End;
    Until E.Kind=3;
   End;
  End;
  ClampScroll(W);
 End;
End;

Procedure MoveWinDrag(W: Integer; SX0,SY0: LongInt);
Var E: TEvent; A,B,C,D,DX,DY: Integer; Moved: Boolean;
Begin
 WinRect(W,A,B,C,D);
 DX:=0;DY:=0;Moved:=False;
 Repeat
  PollEvent(E);
  If E.Kind=4 Then Begin
   HideMouse;
   If Moved Then XorRect(A+DX,B+DY,C+DX,D+DY);
   DX:=E.X-SX0;DY:=E.Y-SY0;Moved:=True;
   XorRect(A+DX,B+DY,C+DX,D+DY);
   ShowMouse;
  End;
 Until E.Kind=3;
 HideMouse;
 If Moved Then XorRect(A+DX,B+DY,C+DX,D+DY);
 ShowMouse;
 Wn[W].X:=Wn[W].X+DX;Wn[W].Y:=Wn[W].Y+DY;
 If Wn[W].X<0 Then Wn[W].X:=0;
 If Wn[W].Y<0 Then Wn[W].Y:=0;
End;

Procedure MoveBoxDrag(SX0,SY0: LongInt);
Var E: TEvent; X1,Y1,X2,Y2,DX,DY: Integer; Moved: Boolean;
Begin
 BoxRect(X1,Y1,X2,Y2);
 DX:=0;DY:=0;Moved:=False;
 Repeat
  PollEvent(E);
  If E.Kind=4 Then Begin
   HideMouse;
   If Moved Then XorRect(X1+DX,Y1+DY,X2+DX,Y2+DY);
   DX:=E.X-SX0;DY:=E.Y-SY0;Moved:=True;
   XorRect(X1+DX,Y1+DY,X2+DX,Y2+DY);
   ShowMouse;
  End;
 Until E.Kind=3;
 HideMouse;
 If Moved Then XorRect(X1+DX,Y1+DY,X2+DX,Y2+DY);
 ShowMouse;
 TbX:=TbX+DX;TbY:=TbY+DY;
 If TbX<0 Then TbX:=0;
 If TbY<WsY0 Then TbY:=WsY0;
 If TbX>SCR_W-60 Then TbX:=SCR_W-60;
 If TbY>WsY1-60 Then TbY:=WsY1-60;
End;

Procedure MouseDown(X,Y: LongInt; Right: Boolean);
Var T,Cm,K,W,A,B,C,D,CX1,CY1,CX2,CY2: Integer; Dbl: Boolean;
Begin
 Dbl:=IsDouble(X,Y);
 StatMsg:='';
 Cm:=ToolHit(X,Y);
 If Cm>0 Then Begin If CmdEnabled(Cm) Then DoCmd(Cm);Exit;End;
 K:=BoxHit(X,Y);
 If K<>0 Then Begin
  If K=-2 Then ToolBoxOn:=False
  Else If K=-1 Then MoveBoxDrag(X,Y)
  Else If K>0 Then Begin
   If BoxCmd[K]>=1000 Then CurTool:=BoxCmd[K]-1000
   Else If CmdEnabled(BoxCmd[K]) Then DoCmd(BoxCmd[K]);
  End;
  DrawAll;Exit;
 End;
 W:=WinAt(X,Y);
 If W=0 Then Exit;
 If Wn[W].Iconic Then Begin Wn[W].Iconic:=False;WinToFront(W);DrawAll;Exit;End;
 If W<>ActiveWin Then Begin WinToFront(W);DrawAll;End;
 WinRect(W,A,B,C,D);
 CanvasRect(W,CX1,CY1,CX2,CY2);
 If InBox(X,Y,A,B,C,B+TITLE_H) Then Begin
  { menu systeme : menu surgissant (Restaurer, Reduire, Agrandir, Fermer) }
  If InBox(X,Y,A+3,B+3,A+17,B+16) Then Begin
   MCnt[16]:=0;
   MAdd(16,T5('&Restaurer','&Restore','&Wiederherstellen','&Restaurar',
     '&Ripristina'),cmSysRestore);
   MAdd(16,T5('R@e&duire','Mi&nimize','&Minimieren','&Minimizar',
     'Ri&duci'),cmSysMin);
   MAdd(16,T5('&Agrandir','Ma&ximize','Ma&ximieren','Ma&ximizar',
     'Ingr&andisci'),cmSysMax);
   MAdd(16,'-',0);
   MAdd(16,T5('&Fermer|Ctrl+F4','&Close|Ctrl+F4','&Schlie@7en|Strg+F4',
     '&Cerrar|Ctrl+F4','&Chiudi|Ctrl+F4'),cmSysClose);
   RunPopup(A+3,B+17);
   Exit;
  End;
  If InBox(X,Y,C-19,B+3,C-4,B+16) Then Begin WMax:=Not WMax;ClampScroll(W);
    DrawAll;Exit;End;
  If InBox(X,Y,C-35,B+3,C-20,B+16) Then Begin Wn[W].Iconic:=True;DrawAll;Exit;
    End;
  If Dbl Then Begin WMax:=Not WMax;ClampScroll(W);DrawAll;Exit;End;
  If Not WMax Then Begin MoveWinDrag(W,X,Y);DrawAll;End;
  Exit;
 End;
 If ScrollMouse(W,X,Y) Then Begin DrawAll;Exit;End;
 If InBox(X,Y,CX1,CY1,CX2,CY2) Then Begin
  CtxClick:=Right;PopX:=X;PopY:=Y;
  Right:=ExtSel;
  If (WinGetKeyState(HWND_DESKTOP,VK_SHIFT) And $8000)<>0 Then Right:=True;
  CanvasDown(W,X-CX1,Y-CY1,Right,Dbl);
  CtxClick:=False;
  DrawAll;
 End;
End;

{ ====================================================================== }
{                  DISPATCH DES COMMANDES                                }
{ ====================================================================== }

Procedure SetFlag(Var B: Boolean);
Begin
 B:=Not B;
End;

Procedure DoCmd(Cm: Integer);
Var D,W,I,K: Integer; MinZ: Integer;
Begin
 D:=CurDiag;W:=ActiveWin;
 Case Cm Of
  cmNew: CmdNew;
  cmOpen: CmdOpen;
  cmClose: CmdCloseWin;
  cmSave: K:=Ord(DoSave);
  cmSaveAs: K:=Ord(DoSaveAs);
  cmPass: CmdPass;
  cmImpExp: CmdImpExp;
  cmReport: CmdReport;
  cmPageSetup: CmdPageSetup;
  cmPrint: CmdPrint;
  cmExit: CmdQuit;
  cmUndo: DoUndo;
  cmRedo: DoRedo;
  cmCut: If D>0 Then Begin CopySel(D);DelSel;End;
  cmCopy: If D>0 Then CopySel(D);
  cmPaste: If D>0 Then Begin PushUndo;PasteCB(D,20);End;
  cmClear: DelSel;
  cmDup: If D>0 Then Begin CopySel(D);PushUndo;PasteCB(D,20);End;
  cmSelAll: If D>0 Then Begin
      ClearSel;
      For I:=1 To MAXEL Do If Mdl^.El[I].Used And (Mdl^.El[I].Diag=D) And Not
        Mdl^.El[I].Hid Then Mdl^.El[I].Sel:=True;
      For I:=1 To MAXFL Do If Mdl^.Fl[I].Used And (Mdl^.Fl[I].Diag=D) And Not
        Mdl^.Fl[I].Hid Then Mdl^.Fl[I].Sel:=True;
     End;
  cmSelect: SelectByName;
  cmGoto: GotoPage;
  cmToolbars,cmPalettes: CmdPalettes;
  cmFitObj: CmdFitObj;
  cmLabShow: CmdLabShow;
  cmLabPlace: CmdLabPlace;
  cmShowSel: CmdShowSel;
  cmZoomNorm: ZoomCmd(100);
  cmZoomPan: If W>0 Then FitWin(W);
  cmGenCode: CmdGenCode;
  cmGenItems: CmdGenItems;
  cmGenHtml: CmdGenHtml;
  cmGenTpl: CmdGenTpl;
  cmEpurer: CmdEpurer;
  cmCSet: ModelList(6,dcSet);
  cmCCat: ModelList(6,dcCat);
  cmComp: ModelList(6,dcComp);
  cmCCarac: ModelList(6,dcCarac);
  cmCCorr: ModelList(6,dcCorr);
  cmFlowSty0..cmFlowSty2: SetFlowStyle(Cm-cmFlowSty0);
  cmFlowDash: SetFlowStyle(3);
  cmRecent1..cmRecent1+3: If Cm-cmRecent1+1<=NRecent Then
    LoadFile(Recent[Cm-cmRecent1+1]);
  cmGuide2: ShowHelp(5);
  cmGuide3: ShowHelp(6);
  cmStraight: If D>0 Then Begin
      PushUndo;
      For I:=1 To MAXFL Do If Mdl^.Fl[I].Used And Mdl^.Fl[I].Sel And
        (Mdl^.Fl[I].Diag=D) Then Mdl^.Fl[I].Bend:=False;
     End;
  cmChgDir: CmdChgDir;
  cmLabName: SetFlag(Cfg.ShName);
  cmLabQual: SetFlag(Cfg.ShQual);
  cmLabNum: SetFlag(Cfg.ShNum);
  cmLabRes: SetFlag(Cfg.ShRes);
  cmFit,cmCenter: If W>0 Then FitWin(W);
  cmRestore: If D>0 Then RestoreSize;
  cmResize: If D>0 Then ResizeSel;
  cmHide: If D>0 Then Begin
      PushUndo;
      For I:=1 To MAXEL Do If Mdl^.El[I].Used And Mdl^.El[I].Sel And
        (Mdl^.El[I].Diag=D) Then Begin Mdl^.El[I].Hid:=True;
        Mdl^.El[I].Sel:=False;End;
      For I:=1 To MAXFL Do If Mdl^.Fl[I].Used And Mdl^.Fl[I].Sel And
        (Mdl^.Fl[I].Diag=D) Then Begin Mdl^.Fl[I].Hid:=True;
        Mdl^.Fl[I].Sel:=False;End;
     End;
  cmShowAll: If D>0 Then Begin
      PushUndo;
      For I:=1 To MAXEL Do If Mdl^.El[I].Used And (Mdl^.El[I].Diag=D) Then
        Mdl^.El[I].Hid:=False;
      For I:=1 To MAXFL Do If Mdl^.Fl[I].Used And (Mdl^.Fl[I].Diag=D) Then
        Mdl^.Fl[I].Hid:=False;
     End;
  cmHilite,cmUnHilite: If D>0 Then Begin
      PushUndo;
      For I:=1 To MAXEL Do If Mdl^.El[I].Used And Mdl^.El[I].Sel And
        (Mdl^.El[I].Diag=D) Then Mdl^.El[I].Hi:=(Cm=cmHilite);
      For I:=1 To MAXFL Do If Mdl^.Fl[I].Used And Mdl^.Fl[I].Sel And
        (Mdl^.Fl[I].Diag=D) Then Mdl^.Fl[I].Hi:=(Cm=cmHilite);
     End;
  cmFont: ChangeFont;
  cmFront,cmBack: If D>0 Then Begin
      PushUndo;
      MinZ:=32000;
      For I:=1 To MAXEL Do If Mdl^.El[I].Used And (Mdl^.El[I].Z<MinZ) Then
        MinZ:=Mdl^.El[I].Z;
      For I:=1 To MAXEL Do
       If Mdl^.El[I].Used And Mdl^.El[I].Sel And (Mdl^.El[I].Diag=D) Then Begin
        If Cm=cmFront Then Begin Mdl^.El[I].Z:=Mdl^.NextZ;Inc(Mdl^.NextZ);End
        Else Begin Dec(MinZ);Mdl^.El[I].Z:=MinZ;End;
       End;
     End;
  cmDrawSize: DrawSize;
  cmZoom25: ZoomCmd(25);
  cmZoom50: ZoomCmd(50);
  cmZoom75: ZoomCmd(75);
  cmZoom100: ZoomCmd(100);
  cmZoom150: ZoomCmd(150);
  cmZoom200: ZoomCmd(200);
  cmZoomIn: ZStep(1);
  cmZoomOut: ZStep(-1);
  cmAlL..cmAlV: AlignSel(Cm);
  cmMProc: ModelList(1,0);
  cmMFlow: ModelList(2,0);
  cmMStore: ModelList(3,0);
  cmMEnt: ModelList(4,0);
  cmMRes: ModelList(6,dcRes);
  cmMQual: ModelList(6,dcQual);
  cmMDiag: ModelList(5,0);
  cmMDesc: CmdModelDesc;
  cmMUdf: CmdUdf;
  cmPDom: ModelList(6,dcDom);
  cmPType: ModelList(6,dcType);
  cmPComm: ModelList(6,dcComm);
  cmPStruct: ModelList(6,dcStruct);
  cmPTarget: ModelList(6,dcTarget);
  cmPRule: ModelList(6,dcRule);
  cmPEvent: ModelList(6,dcEvent);
  cmPLoc: ModelList(6,dcLoc);
  cmPDesc: CmdProjDesc;
  cmVerify: CmdVerify;
  cmCleanup: CmdCleanup;
  cmGenList: ShowReport(1);
  cmGenTree: ShowReport(5);
  cmGenDict: ShowReport(4);
  cmMerge: CmdMerge;
  cmSplit: CmdSplit;
  cmTree: CmdTree;
  cmTreeUpd: Begin PushUndo;RenumAll;Msg(T5('Arbre des processus mis @a jour.',
    'Process tree updated.','Prozessbaum aktualisiert.',
    '@rrbol de procesos actualizado.','Albero dei processi aggiornato.'));End;
  cmParent: CmdParent;
  cmEnv,cmEnvUp: CmdEnv(False);
  cmEnvFlow: CmdEnv(True);
  cmRenum: CmdRenum;
  cmWRM: SetFlag(Cfg.WRM);
  cmOptions: CmdOptions;
  cmCascade: ArrangeWins(1);
  cmTileH: ArrangeWins(2);
  cmTileV: ArrangeWins(3);
  cmCloseAll: CmdCloseAll;
  cmArrange: Begin
      For I:=1 To MAXWIN Do If Wn[I].Used And Wn[I].Iconic Then
        Wn[I].Iconic:=True;
     End;
  cmWin1+1..cmWin1+MAXWIN: Begin
      I:=Cm-cmWin1;
      If Wn[I].Used Then Begin Wn[I].Iconic:=False;WinToFront(I);End;
     End;
  cmHelp: ShowHelp(1);
  cmGuide: ShowHelp(2);
  cmRelNotes: ShowHelp(3);
  cmLicenses: ShowHelp(4);
  cmAbout: Msg(T5('SolderRun-BPM pour OS2-Zero','SolderRun-BPM for OS2-Zero',
    'SolderRun-BPM f@3r OS2-Zero','SolderRun-BPM para OS2-Zero',
    'SolderRun-BPM per OS2-Zero')+'~'+T5('Version 1.00 - licence MIT',
    'Version 1.00 - MIT License','Version 1.00 - MIT-Lizenz',
    'Versi@pn 1.00 - licencia MIT','Versione 1.00 - licenza MIT')+
    '~Copyright (c) 2026 Sylvain Maltais~support@gladir.com~'+
    'https://www.gladir.com/os2-0');
  cmProps: PropsOfSel;
  cmRename: PropsOfSel;
  cmDecomp: DoDecompose;
  cmParentUp: DoParentUp;
  cmNextObj: If D>0 Then Begin
      K:=0;
      For I:=1 To MAXEL Do If Mdl^.El[I].Used And Mdl^.El[I].Sel And
        (Mdl^.El[I].Diag=D) Then K:=I;
      ClearSel;
      For I:=K+1 To MAXEL Do
       If (K<MAXEL) And Mdl^.El[I].Used And (Mdl^.El[I].Diag=D) And Not
         Mdl^.El[I].Hid Then Begin
        Mdl^.El[I].Sel:=True;K:=MAXEL;
       End;
     End;
  1001..1099: CurTool:=Cm-1000;
 End;
 If Not Quit Then DrawAll;
End;

{ ====================================================================== }
{                          CLAVIER ET BOUCLE                             }
{ ====================================================================== }

Procedure MoveSelBy(DX,DY: Integer);
Var D,I: Integer; Any: Boolean;
Begin
 D:=CurDiag;If D=0 Then Exit;
 Any:=False;
 For I:=1 To MAXEL Do If Mdl^.El[I].Used And Mdl^.El[I].Sel And
   (Mdl^.El[I].Diag=D) Then Any:=True;
 If Not Any Then Exit;
 PushUndo;
 For I:=1 To MAXEL Do
  If Mdl^.El[I].Used And Mdl^.El[I].Sel And (Mdl^.El[I].Diag=D) Then Begin
   Mdl^.El[I].X:=Mdl^.El[I].X+DX;Mdl^.El[I].Y:=Mdl^.El[I].Y+DY;
  End;
End;

Procedure HandleKey(K: Word);
Var L,W,G: Integer;
Begin
 W:=ActiveWin;
 G:=Cfg.Grid;If G<2 Then G:=2;
 Case K Of
  K_F1: DoCmd(cmHelp);
  K_F2: DoCmd(cmRename);
  14: DoCmd(cmNew);
  15: DoCmd(cmOpen);
  19: DoCmd(cmSave);
  16: DoCmd(cmPrint);
  26: DoCmd(cmUndo);
  25: DoCmd(cmRedo);
  24: If CmdEnabled(cmCut) Then DoCmd(cmCut);
  3: If CmdEnabled(cmCopy) Then DoCmd(cmCopy);
  22: If CmdEnabled(cmPaste) Then DoCmd(cmPaste);
  4: If CmdEnabled(cmDup) Then DoCmd(cmDup);
  1: DoCmd(cmSelAll);
  12: DoCmd(cmSelect);
  7: DoCmd(cmGoto);
  20: If CmdEnabled(cmStraight) Then DoCmd(cmStraight);
  21: If CmdEnabled(cmChgDir) Then DoCmd(cmChgDir);
  6: DoCmd(cmFitObj);
  K_INS: Begin ExtSel:=Not ExtSel;End;
  K_BKSP: If CmdEnabled(cmHide) Then DoCmd(cmHide);
  K_CF4: DoCmd(cmClose);
  K_DEL: DoCmd(cmClear);
  K_ENTER: DoCmd(cmProps);
  K_TAB: DoCmd(cmNextObj);
  K_ESC: Begin CurTool:=tlSelect;Dirty:=True;End;
  43,61: ZStep(1);
  45: ZStep(-1);
  K_LEFT: If (CurDiag>0) And (SelElCount(CurDiag)>0) Then MoveSelBy(-G,0) Else
    If W>0 Then Begin Dec(Wn[W].SX,20);ClampScroll(W);End;
  K_RIGHT: If (CurDiag>0) And (SelElCount(CurDiag)>0) Then MoveSelBy(G,0) Else
    If W>0 Then Begin Inc(Wn[W].SX,20);ClampScroll(W);End;
  K_UP: If (CurDiag>0) And (SelElCount(CurDiag)>0) Then MoveSelBy(0,-G) Else If
    W>0 Then Begin Dec(Wn[W].SY,20);ClampScroll(W);End;
  K_DOWN: If (CurDiag>0) And (SelElCount(CurDiag)>0) Then MoveSelBy(0,G) Else If
    W>0 Then Begin Inc(Wn[W].SY,20);ClampScroll(W);End;
  K_PGUP: If W>0 Then Begin Dec(Wn[W].SY,200);ClampScroll(W);End;
  K_PGDN: If W>0 Then Begin Inc(Wn[W].SY,200);ClampScroll(W);End;
  K_HOME: If W>0 Then Begin Wn[W].SX:=0;Wn[W].SY:=0;End;
  376..382: If CmdEnabled(cmMProc) Then DoCmd(cmMProc+(K-376-0));
 End;
 { Alt+1..7 : codes etendus 120..126 }
 If (K>=376) And (K<=382) Then Begin End;
 Dirty:=True;
End;


{ commandes du menu systeme d'une fenetre de diagramme }
Procedure SysCmd(Cm: Integer);
Var W: Integer;
Begin
 W:=ActiveWin;
 If W=0 Then Exit;
 Case Cm Of
  cmSysRestore: Begin WMax:=False;Wn[W].Iconic:=False;ClampScroll(W);End;
  cmSysMin: Wn[W].Iconic:=True;
  cmSysMax: Begin WMax:=True;Wn[W].Iconic:=False;ClampScroll(W);End;
  cmSysClose: CmdCloseWin;
 End;
End;

{ boucle principale : commandes de la barre de menus et des menus
  surgissants de PM (file des commandes), puis clavier et souris ; la
  barre de menus est refaite quand ses tables changent (hors d'un menu
  ouvert) }
Procedure MainLoop;
Var E: TEvent; C: LongInt;
Begin
 MenuHash:=-1;
 MenuSync;
 Repeat
  If Dirty Then DrawAll;
  If PollCmd(C) Then Begin
   StatMsg:='';
   If C=CMD_CLOSE Then CmdQuit
   Else If (C>=cmSysRestore) And (C<=cmSysClose) Then SysCmd(C)
   Else If (C>0) And (C<900) Then Begin
    If CmdEnabled(C) Then DoCmd(C);
   End;
   Dirty:=True;
  End Else Begin
   PollEvent(E);
   Case E.Kind Of
    1: HandleKey(E.Key);
    2: MouseDown(E.X,E.Y,False);
    5: MouseDown(E.X,E.Y,True);
   End;
  End;
 Until Quit;
End;

Procedure ShowHelpLine;
Begin
 WriteLn('SOLDERUN - SolderRun-BPM, diagrammes de flux de donnees ',
   '(licence MIT).');
 WriteLn;
 WriteLn('Utilisation : SR [fichier.SRD|fichier.DFD] [/?]');
 WriteLn;
 WriteLn('  fichier   Fichier de diagramme a ouvrir.');
 WriteLn('  /?        Affiche cette aide.');
 WriteLn;
 WriteLn('Langue : LANGUAGE=EN (anglais), LANGUAGE=GR (allemand),');
 WriteLn('         LANGUAGE=SP (espagnol), LANGUAGE=IT (italien), francais '+
   'par defaut.');
End;

{ ====================================================================== }
{          IMPORTATION DES FICHIERS .DFD DE SOLDERRUN (3.1 / 2.2.4)      }
{ ====================================================================== }

{ Le fichier .DFD est une base d'objets binaire : enregistrements d'entites,
  de magasins, de processus (numerotes .1, .1.2 ...) et de flux. Les noms,
  les numeros, la hierarchie et les liens des flux sont reconstitues ; les
  positions sont recalculees automatiquement (disposition en grille). }

Const
 IMAXE = 80;
 IMAXP = 120;
 IMAXF = 220;
 IMAXK = 300;
 IMAXG = 260;

Type
 TFBuf = Array[0..65000] Of Byte;
 PFBuf = ^TFBuf;
 TIObj = Record
  Kind: Byte;                 { 1 entite, 2 magasin, 3 table unique }
  Idx: Integer;
  Name: String[40];
  Id: Word;
  Has: Boolean;
  PX,PY,PW,PH: Integer;
 End;
 TIGfx = Record
  Hid: Word;
  X,Y,W,H: Integer;
 End;
 TIProc = Record
  Num: String[14];
  Diag: Word;
  Name: String[40];
  Depth: Integer;
  El,Child: Integer;
  Id: Word;
  Has: Boolean;
  PX,PY,PW,PH: Integer;
 End;
 TIFlow = Record
  Num: String[8];
  Name: String[30];
  NR: Integer;
  R: Array[1..6] Of Word;
 End;
 TIKey = Record
  Diag,Key,El: Integer;
 End;
 TImp = Record
  O: Array[1..IMAXE] Of TIObj;
  P: Array[1..IMAXP] Of TIProc;
  F: Array[1..IMAXF] Of TIFlow;
  K: Array[1..IMAXK] Of TIKey;
  G: Array[1..IMAXG] Of TIGfx;
  NO,NP,NF,NK,NG: Integer;
 End;
 PImp = ^TImp;

Var
 IB   : PFBuf;
 IBN  : LongInt;
 ITag : Word;
 ImPtrM   : PModel;
 ImPtrD   : PDict;
 ImCfgOut : TCfg;

Function U16(O: LongInt): Word;
Begin
 If (O<0) Or (O+1>=IBN) Then U16:=0 Else U16:=IB^[O]+IB^[O+1]*256;
End;

Function SInt(O: LongInt): LongInt;
Begin
 If (O<0) Or (O+3>=IBN) Then SInt:=0
 Else SInt:=LongInt(IB^[O])+LongInt(IB^[O+1])*256+LongInt(IB^[O+2])*65536
      +LongInt(Shortint(IB^[O+3]))*16777216;
End;

Function U32(O: LongInt): LongInt;
Begin
 If (O<0) Or (O+3>=IBN) Then U32:=0
 Else U32:=LongInt(IB^[O])+LongInt(IB^[O+1])*256+LongInt(IB^[O+2])*65536
      +LongInt(IB^[O+3] And $7F)*16777216;
End;

{ Latin-1 / Windows-1252 vers page de codes 437 }
Function L2D(C: Byte): Char;
Begin
 Case C Of
  $E9: L2D:=#130; $E8: L2D:=#138; $EA: L2D:=#136; $EB: L2D:=#137;
  $E0: L2D:=#133; $E2: L2D:=#131; $E4: L2D:=#132; $EE: L2D:=#140;
  $EF: L2D:=#139; $F4: L2D:=#147; $F6: L2D:=#148; $F9: L2D:=#151;
  $FB: L2D:=#150; $FC: L2D:=#129; $E7: L2D:=#135; $C9: L2D:=#144;
  $C4: L2D:=#142; $D6: L2D:=#153; $DC: L2D:=#154; $F1: L2D:=#164;
  $E1: L2D:=#160; $ED: L2D:=#161; $F3: L2D:=#162; $FA: L2D:=#163;
  $DF: L2D:=#225; $C0,$C1,$C2,$C3,$C5: L2D:='A'; $C8,$CA,$CB: L2D:='E';
  $CE,$CF: L2D:='I'; $D4: L2D:='O'; $D9,$DB: L2D:='U'; $C7: L2D:=#128;
  $92,$91: L2D:=#39;
  Else If C<128 Then L2D:=Chr(C) Else If C>=160 Then L2D:=Chr(C) Else L2D:=' ';
 End;
End;

{ lit une chaine a longueur 16 ou 32 bits terminee par 0 }
Function ReadStr(O: LongInt; Var S: String; Var Nx: LongInt): Boolean;
Var N: LongInt; F,I: Integer; C: Byte;
Begin
 ReadStr:=False;S:='';
 If (O<0) Or (O+6>=IBN) Then Exit;
 N:=U16(O);
 If (N>0) And (U16(O+2)=0) Then F:=4 Else F:=2;
 If (N<1) Or (N>80) Or (O+F+N>IBN) Then Exit;
 If IB^[O+F+N-1]<>0 Then Exit;
 For I:=0 To N-2 Do Begin
  C:=IB^[O+F+I];
  If C<32 Then Exit;
  S:=S+L2D(C);
 End;
 Nx:=O+F+N;
 ReadStr:=True;
End;

Function ReadNum(O: LongInt; Var S: String; Var Nx: LongInt): Boolean;
Var N: LongInt; F,I: Integer; C: Byte;
Begin
 ReadNum:=False;S:='';
 If (O<0) Or (O+8>=IBN) Then Exit;
 N:=U16(O);
 If (N>0) And (U16(O+2)=0) Then F:=4 Else F:=2;
 If (N<3) Or (N>14) Or (O+F+N>IBN) Then Exit;
 If (IB^[O+F]<>46) Or (IB^[O+F+N-1]<>0) Then Exit;
 For I:=0 To N-2 Do Begin
  C:=IB^[O+F+I];
  If Not (C In [46,48..57]) Then Exit;
  S:=S+Chr(C);
 End;
 Nx:=O+F+N;
 ReadNum:=True;
End;

Function PlausibleName(Const S: String): Boolean;
Var I,L: Integer;
Begin
 PlausibleName:=False;
 If (Length(S)<1) Then Exit;
 L:=0;
 For I:=1 To Length(S) Do If UpCase(S[I]) In ['A'..'Z'] Then Inc(L);
 PlausibleName:=L>0;
End;

Procedure ScanObjects(M: PImp);
Var I,J: LongInt; Sg,K: Byte; Idx: Word; Tg: Word; S: String; Nx: LongInt;
Begin
 I:=0;
 While I<IBN-40 Do Begin
  K:=0;
  If (IB^[I]=$A1) And (IB^[I+1]=$80) Then K:=1
  Else If (IB^[I]=$81) And (IB^[I+1]=$60) Then K:=2
  Else If (IB^[I]=$90) And (IB^[I+1]=$58) Then K:=3;
  If K>0 Then Begin
   J:=I+6;
   While J<I+34 Do Begin
    If (IB^[J]=0) And (IB^[J+1]=0) Then Begin
     Idx:=U16(J+2);Tg:=U16(J+4);
     If (Idx>=1) And (Idx<=300) And ((ITag=0) Or (Tg=ITag)) Then
      If ReadStr(J+6,S,Nx) And PlausibleName(S) Then Begin
       If ITag=0 Then ITag:=Tg;
       If M^.NO<IMAXE Then Begin
        Inc(M^.NO);
        M^.O[M^.NO].Kind:=K;M^.O[M^.NO].Idx:=Idx;M^.O[M^.NO].Name:=Copy(S,1,40);
        M^.O[M^.NO].Id:=U16(I+6);M^.O[M^.NO].Has:=False;
       End;
       I:=Nx-1;J:=I+100;
      End;
    End;
    Inc(J);
   End;
  End;
  Inc(I);
 End;
End;

{ identifiant logique de l'enregistrement dont la chaine numerotee est en O }
Function HdrId(O: LongInt): Word;
Var K,J: LongInt;
Begin
 HdrId:=0;
 K:=O-1;
 While (K>O-130) And Not ((IB^[K]=$80) And (IB^[K+1]=$21)) Do Dec(K);
 If (K>O-130) And (K>0) Then Begin HdrId:=U16(K+7);Exit;End;
 J:=O-1;
 While (J>O-130) And (IB^[J]=0) Do Dec(J);
 If (IB^[J]=$18) And (IB^[J-1]>=$C0) Then Begin
  K:=J-1;
  While (IB^[K+1]=$18) And (IB^[K]>=$C0) And (IB^[K]<=$C8) Do Dec(K,6);
  HdrId:=U16(K);
 End;
End;

{ enregistrements graphiques (rectangles des objets) }
Procedure ScanGfx(M: PImp);
Var I,K: LongInt; T: Byte; Hid: Word; Xmin,Xmax,Ymin,Ymax: LongInt;
Begin
 I:=60;
 While I<IBN-30 Do Begin
  If (IB^[I]=0) And (IB^[I+2]=0) And (U16(I+3)=ITag) And (IB^[I+7]=0) Then Begin
   T:=IB^[I+8];
   If (T=$18) And (M^.NG<IMAXG) Then Begin
    K:=I-27;
    If (IB^[K]=$FF) And (IB^[K+1]=$FF) And (IB^[K+5]=$FF) Then Hid:=U16(K-6)
    Else Begin
     K:=I-4;
     While (K>I-48) And Not ((IB^[K+1]=$18) And (IB^[K]>=$C1) And (IB^[K]<=$C8))
       Do Dec(K);
     Hid:=U16(K-6);
    End;
    Inc(M^.NG);
    M^.G[M^.NG].Hid:=Hid;
    Ymin:=SInt(I+9);Xmax:=SInt(I+13);Xmin:=SInt(I+17);Ymax:=SInt(I+21);
    M^.G[M^.NG].X:=Integer(((Xmin-2000)*100) Div 2646);
    M^.G[M^.NG].Y:=Integer(((-Ymax-2000)*100) Div 2646);
    M^.G[M^.NG].W:=Integer(((Xmax-Xmin)*100) Div 2646);
    M^.G[M^.NG].H:=Integer(((Ymax-Ymin)*100) Div 2646);
   End;
  End;
  Inc(I);
 End;
End;

Procedure AssignPos(M: PImp);
Var I,G: Integer;
Begin
 For I:=1 To M^.NO Do
  For G:=1 To M^.NG Do
   If M^.G[G].Hid=M^.O[I].Id+1 Then Begin
    M^.O[I].Has:=True;M^.O[I].PX:=M^.G[G].X;M^.O[I].PY:=M^.G[G].Y;
    M^.O[I].PW:=M^.G[G].W;M^.O[I].PH:=M^.G[G].H;
   End;
 For I:=1 To M^.NP Do
  For G:=1 To M^.NG Do
   If M^.G[G].Hid=M^.P[I].Id+1 Then Begin
    M^.P[I].Has:=True;M^.P[I].PX:=M^.G[G].X;M^.P[I].PY:=M^.G[G].Y;
    M^.P[I].PW:=M^.G[G].W;M^.P[I].PH:=M^.G[G].H;
   End;
End;

Procedure ScanProcesses(M: PImp);
Var O,P: LongInt; Num,Num2,Nm: String; Nx,Nx2: LongInt; Dg,Skip: Integer; Sk:
  Array[1..5] Of Integer;
    Ok: Boolean; K,Dp,I: Integer;
Begin
 Sk[1]:=2;Sk[2]:=4;Sk[3]:=0;Sk[4]:=6;Sk[5]:=8;
 O:=0;
 While O<IBN-30 Do Begin
  If ReadNum(O,Num,Nx) Then Begin
   P:=Nx+2;
   If ReadNum(P,Num2,Nx2) And (Num2=Num) Then Begin
    Dg:=U16(Nx2);
    If U16(Nx2+2)=ITag Then Begin
     P:=Nx2+4;
     Ok:=False;Nm:='';
     For K:=1 To 5 Do
      If Not Ok Then
       If ReadStr(P+Sk[K],Nm,Nx) And (Length(Nm)>0) Then Ok:=True;
     If Ok And (M^.NP<IMAXP) Then Begin
      Inc(M^.NP);
      M^.P[M^.NP].Num:=Num;M^.P[M^.NP].Diag:=Dg;M^.P[M^.NP].Name:=Copy(Nm,1,40);
      Dp:=0;
      For I:=1 To Length(Num) Do If Num[I]='.' Then Inc(Dp);
      M^.P[M^.NP].Depth:=Dp;M^.P[M^.NP].El:=0;M^.P[M^.NP].Child:=0;
      M^.P[M^.NP].Id:=HdrId(O);M^.P[M^.NP].Has:=False;
      O:=Nx-1;
     End;
    End;
   End;
  End;
  Inc(O);
 End;
End;

Procedure ScanFlows(M: PImp);
Const Pat: Array[0..11] Of Byte = (1,0,0,0,0,0,1,0,0,0,0,0);
Var I: LongInt; J: Integer; Hit: Boolean; Num,Nm: String; Nx,P: LongInt; NR:
  Integer; R: Array[1..6] Of Word;
    Ok: Boolean;
Begin
 I:=0;
 While I<IBN-60 Do Begin
  Hit:=True;
  For J:=0 To 11 Do If IB^[I+J]<>Pat[J] Then Hit:=False;
  If Hit Then Begin
   If ReadStr(I+12,Num,Nx) And (Length(Num)>0) And (Length(Num)<=8) And
     (Num[1]<>'.') Then Begin
    P:=Nx;NR:=0;
    While (U16(P)<>ITag) And (NR<6) Do Begin Inc(NR);R[NR]:=U16(P);Inc(P,2);End;
    If (U16(P)=ITag) And (NR>=1) And (M^.NF<IMAXF) Then Begin
     Inc(P,2);
     Nm:='';
     If U16(P)=$FFFF Then Inc(P,4)
     Else If (IB^[P+3] And $80)<>0 Then Inc(P,4);
     Ok:=ReadStr(P,Nm,Nx);
     If Not Ok Then Nm:='';
     Inc(M^.NF);
     M^.F[M^.NF].Num:=Num;M^.F[M^.NF].Name:=Copy(Nm,1,30);M^.F[M^.NF].NR:=NR;
     For J:=1 To NR Do M^.F[M^.NF].R[J]:=R[J];
     I:=Nx-1;
    End;
   End;
  End;
  Inc(I);
 End;
End;

Function ObjName(M: PImp; Kind,Idx: Integer; Var Real_: Integer): String;
Var I: Integer;
Begin
 ObjName:='';Real_:=0;
 For I:=1 To M^.NO Do
  If (M^.O[I].Kind=Kind) And (M^.O[I].Idx=Idx) Then Begin ObjName:=M^.O[I].Name;
    Real_:=I;Exit;End;
End;

Function IsStoreName(Const S: String): Boolean;
Var U: String; I: Integer;
Const W: Array[1..12] Of String[10] = ('JOURNAL','FICHIER','DOSSIER','CLASSEUR',
  'ARCHIVE','REGISTRE','LISTE','INVENTAIRE','RETENUE','EMPLOYE','STOCK',
  'COMPTE');
Begin
 U:=Upper(S);IsStoreName:=False;
 For I:=1 To 12 Do If Pos(W[I],U)>0 Then IsStoreName:=True;
End;

{ ---- construction du modele ---- }

Var
 ImM    : PImp;
 ImD0   : Integer;       { identifiant du diagramme de contexte }
 ImRoot : Integer;
 ImSB,ImEB : Integer;    { bases des identifiants magasins / entites }
 ImSingle  : Boolean;

Function ProcByNum(Const Num: String): Integer;
Var I: Integer;
Begin
 ProcByNum:=0;
 For I:=1 To ImM^.NP Do If ImM^.P[I].Num=Num Then Begin ProcByNum:=I;Exit;End;
End;

Function ChildDiagOf(K: Integer): Integer;
Var E,D: Integer;
Begin
 ChildDiagOf:=0;
 If (K<1) Or (K>ImM^.NP) Then Exit;
 If ImM^.P[K].Child>0 Then Begin ChildDiagOf:=ImM^.P[K].Child;Exit;End;
 E:=ImM^.P[K].El;
 If E=0 Then Exit;
 D:=NewDiag(Mdl^.El[E].Id,Mdl^.El[E].Name);
 If D=0 Then Exit;
 If Mdl^.El[E].Name='' Then Mdl^.Dg[D].Title:=Mdl^.El[E].Num;
 Mdl^.El[E].Child:=D;
 ImM^.P[K].Child:=D;
 ChildDiagOf:=D;
End;

Function DiagOfId(Id: Integer): Integer;
Begin
 If Id=ImD0 Then DiagOfId:=ImRoot
 Else If (Id>ImD0) And (Id<=ImD0+ImM^.NP) Then DiagOfId:=ChildDiagOf(Id-ImD0)
 Else DiagOfId:=0;
End;

Function KeyEl(D,Key: Integer): Integer;
Var I: Integer;
Begin
 KeyEl:=0;
 For I:=1 To ImM^.NK Do If (ImM^.K[I].Diag=D) And (ImM^.K[I].Key=Key) Then Begin
   KeyEl:=ImM^.K[I].El;Exit;End;
End;

Procedure AddKey(D,Key,E: Integer);
Begin
 If ImM^.NK<IMAXK Then Begin
  Inc(ImM^.NK);ImM^.K[ImM^.NK].Diag:=D;ImM^.K[ImM^.NK].Key:=Key;
    ImM^.K[ImM^.NK].El:=E;
 End;
End;

{ renvoie l'element (dans le diagramme D) qui represente l'identifiant logique
  Id ; 0 si inconnu }
Function ResolveEl(D,Id: Integer): Integer;
Var K,I,E,RI,Kd,Ix: Integer; Nm: String; Own: Integer;
Begin
 ResolveEl:=0;
 If Id>ImD0 Then Begin
  K:=Id-ImD0;
  If K>ImM^.NP Then Exit;
  E:=ImM^.P[K].El;
  If E=0 Then Exit;
  If Mdl^.El[E].Diag=D Then Begin ResolveEl:=E;Exit;End;
  I:=KeyEl(D,5000+K);
  If I=0 Then Begin
   I:=NewEl(ekEnt,D,0,0);
   If I=0 Then Exit;
   Mdl^.El[I].Name:=Copy(Mdl^.El[E].Num+' '+Mdl^.El[E].Name,1,40);
   Mdl^.El[I].Num:='';
   AddKey(D,5000+K,I);
  End;
  ResolveEl:=I;Exit;
 End;
 If Id=ImD0 Then Exit;
 { entite / magasin }
 Kd:=0;Ix:=0;
 If ImSingle Then Begin
  Ix:=Id-ImSB;
  Nm:=ObjName(ImM,3,Ix,RI);
  If RI>0 Then Begin If IsStoreName(Nm) Then Kd:=ekStore Else Kd:=ekEnt;End;
 End Else Begin
  Ix:=Id-ImSB;Nm:=ObjName(ImM,2,Ix,RI);
  If RI>0 Then Kd:=ekStore Else Begin
   Ix:=Id-ImEB;Nm:=ObjName(ImM,1,Ix,RI);
   If RI>0 Then Kd:=ekEnt;
  End;
 End;
 If Kd=0 Then Exit;
 I:=KeyEl(D,Kd*1000+Ix);
 If I=0 Then Begin
  I:=NewEl(Kd,D,0,0);
  If I=0 Then Exit;
  Mdl^.El[I].Name:=Nm;
  If Kd=ekStore Then Mdl^.El[I].Num:='S-'+IntStr(Ix) Else
    Mdl^.El[I].Num:='E-'+IntStr(Ix);
  If (D=ImRoot) And ImM^.O[RI].Has Then Begin
   Mdl^.El[I].X:=ImM^.O[RI].PX;Mdl^.El[I].Y:=ImM^.O[RI].PY;
   If ImM^.O[RI].PW>=40 Then Mdl^.El[I].W:=ImM^.O[RI].PW;
   If ImM^.O[RI].PH>=20 Then Mdl^.El[I].H:=ImM^.O[RI].PH;
   Mdl^.El[I].FS:=9;
  End;
  AddKey(D,Kd*1000+Ix,I);
 End;
 ResolveEl:=I;
 Own:=0;
End;

Procedure SolveBases;
Var Ends: Array[1..120] Of Word; Cn: Array[1..120] Of Integer; NE,I,J,F,SB,EB,
  Smax,X,RI: Integer;
    Sc,Best: LongInt; Dup: Boolean; S: String;
Begin
 NE:=0;
 For F:=1 To ImM^.NF Do
  If ImM^.F[F].NR>=3 Then
   For J:=1 To 2 Do Begin
    X:=ImM^.F[F].R[J];
    If (X<ImD0) And (X>0) Then Begin
     Dup:=False;
     For I:=1 To NE Do If Ends[I]=X Then Begin Dup:=True;Inc(Cn[I]);End;
     If Not Dup And (NE<120) Then Begin Inc(NE);Ends[NE]:=X;Cn[NE]:=1;End;
    End;
   End;
 Smax:=0;
 For I:=1 To ImM^.NO Do If (ImM^.O[I].Kind=2) And (ImM^.O[I].Idx>Smax) Then
   Smax:=ImM^.O[I].Idx;
 Best:=-1;ImSB:=0;ImEB:=0;
 If ImSingle Then Begin
  For SB:=0 To 400 Do Begin
   Sc:=0;
   For I:=1 To NE Do Begin S:=ObjName(ImM,3,Ends[I]-SB,RI);If RI>0 Then Inc(Sc,
     Cn[I]);End;
   If Sc*100>Best Then Begin Best:=Sc*100;ImSB:=SB;End;
  End;
 End Else Begin
  For SB:=0 To 400 Do
   For EB:=SB+Smax+13 To SB+Smax+26 Do Begin
    Sc:=0;
    For I:=1 To NE Do Begin
     S:=ObjName(ImM,2,Ends[I]-SB,RI);
     If RI>0 Then Inc(Sc,Cn[I]) Else Begin S:=ObjName(ImM,1,Ends[I]-EB,RI);If
       RI>0 Then Inc(Sc,Cn[I]);End;
    End;
    Sc:=Sc*100-Abs(EB-SB-Smax-13)*10;
    If Sc>Best Then Begin Best:=Sc;ImSB:=SB;ImEB:=EB;End;
   End;
 End;
End;

Function NumPart(Const S: String; K: Integer): LongInt;
Var I,C: Integer; V: LongInt;
Begin
 C:=0;V:=0;
 For I:=1 To Length(S) Do Begin
  If S[I]='.' Then Begin Inc(C);If C=K Then Begin NumPart:=V;Exit;End;V:=0;End
  Else If S[I] In ['0'..'9'] Then V:=V*10+Ord(S[I])-48;
 End;
 If C+1=K Then NumPart:=V Else NumPart:=-1;
End;

Function NumLess(Const A,B: String): Boolean;
Var K: Integer; X,Y: LongInt;
Begin
 For K:=1 To 8 Do Begin
  X:=NumPart(A,K);Y:=NumPart(B,K);
  If X<>Y Then Begin NumLess:=X<Y;Exit;End;
 End;
 NumLess:=False;
End;

Function Overlaps(D,Skip,X,Y,W,H: Integer): Boolean;
Var I: Integer;
Begin
 Overlaps:=False;
 For I:=1 To MAXEL Do
  If Mdl^.El[I].Used And (Mdl^.El[I].Diag=D) And (I<>Skip) And
     (Mdl^.El[I].FS In [8,9]) And (Mdl^.El[I].Kind<>ekInfo) Then
   If (X<Mdl^.El[I].X+Mdl^.El[I].W+8) And (X+W+8>Mdl^.El[I].X) And
      (Y<Mdl^.El[I].Y+Mdl^.El[I].H+8) And (Y+H+8>Mdl^.El[I].Y) Then
        Overlaps:=True;
End;

Procedure PlaceFree(D,I,SX,SY,Step: Integer);
Var X,Y: Integer; Done: Boolean;
Begin
 Done:=False;
 Y:=SY;
 While (Y<2600) And Not Done Do Begin
  X:=SX;
  While (X<1400) And Not Done Do Begin
   If Not Overlaps(D,I,X,Y,Mdl^.El[I].W,Mdl^.El[I].H) Then Begin
    Mdl^.El[I].X:=X;Mdl^.El[I].Y:=Y;Mdl^.El[I].FS:=8;Done:=True;
   End;
   Inc(X,Step);
  End;
  Inc(Y,18);
 End;
 If Not Done Then Begin Mdl^.El[I].X:=SX;Mdl^.El[I].Y:=SY;Mdl^.El[I].FS:=8;End;
End;

Procedure LayoutImported(D: Integer);
Var I,J,K,NPr,Cols,MaxR,MaxB,Wd,Ht: Integer;
Begin
 { rang des processus non positionnes, par numero }
 NPr:=0;
 For I:=1 To MAXEL Do
  If Mdl^.El[I].Used And (Mdl^.El[I].Diag=D) And (Mdl^.El[I].Kind=ekProc)
     And (Mdl^.El[I].FS<>9) Then Inc(NPr);
 Cols:=3;If NPr>6 Then Cols:=4;
 For I:=1 To MAXEL Do
  If Mdl^.El[I].Used And (Mdl^.El[I].Diag=D) And (Mdl^.El[I].Kind=ekProc)
     And (Mdl^.El[I].FS<>9) Then Begin
   K:=0;
   For J:=1 To MAXEL Do
    If Mdl^.El[J].Used And (Mdl^.El[J].Diag=D) And (Mdl^.El[J].Kind=ekProc)
       And (Mdl^.El[J].FS<>9) And (J<>I) Then
     If NumLess(Mdl^.El[J].Num,Mdl^.El[I].Num) Then Inc(K);
   Mdl^.El[I].Z:=K;
  End;
 For I:=1 To MAXEL Do
  If Mdl^.El[I].Used And (Mdl^.El[I].Diag=D) And (Mdl^.El[I].Kind=ekProc)
     And (Mdl^.El[I].FS<>9) Then Begin
   K:=Mdl^.El[I].Z;
   Mdl^.El[I].X:=280+(K Mod Cols)*160;Mdl^.El[I].Y:=40+(K Div Cols)*150;
   Mdl^.El[I].FS:=8;
  End;
 For I:=1 To MAXEL Do
  If Mdl^.El[I].Used And (Mdl^.El[I].Diag=D) And (Mdl^.El[I].FS=9) Then Begin
   If Mdl^.El[I].X<6 Then Mdl^.El[I].X:=6;
   If Mdl^.El[I].Y<30 Then Mdl^.El[I].Y:=30;
  End;
 { entites, objets externes et magasins non positionnes }
 For I:=1 To MAXEL Do
  If Mdl^.El[I].Used And (Mdl^.El[I].Diag=D) And (Mdl^.El[I].FS<>9)
     And (Mdl^.El[I].FS<>8) And (Mdl^.El[I].Kind In [ekEnt,ekText]) Then
   PlaceFree(D,I,14,40,24);
 MaxR:=0;MaxB:=0;
 For I:=1 To MAXEL Do
  If Mdl^.El[I].Used And (Mdl^.El[I].Diag=D) And (Mdl^.El[I].Kind<>ekInfo) Then
    Begin
   If Mdl^.El[I].X+Mdl^.El[I].W>MaxR Then MaxR:=Mdl^.El[I].X+Mdl^.El[I].W;
   If Mdl^.El[I].Y+Mdl^.El[I].H>MaxB Then MaxB:=Mdl^.El[I].Y+Mdl^.El[I].H;
  End;
 For I:=1 To MAXEL Do
  If Mdl^.El[I].Used And (Mdl^.El[I].Diag=D) And (Mdl^.El[I].FS<>9)
     And (Mdl^.El[I].FS<>8) And (Mdl^.El[I].Kind=ekStore) Then
   PlaceFree(D,I,30,MaxB+20,24);
 MaxR:=0;MaxB:=0;
 For I:=1 To MAXEL Do
  If Mdl^.El[I].Used And (Mdl^.El[I].Diag=D) And (Mdl^.El[I].Kind<>ekInfo) Then
    Begin
   If Mdl^.El[I].X+Mdl^.El[I].W>MaxR Then MaxR:=Mdl^.El[I].X+Mdl^.El[I].W;
   If Mdl^.El[I].Y+Mdl^.El[I].H>MaxB Then MaxB:=Mdl^.El[I].Y+Mdl^.El[I].H;
  End;
 Wd:=MaxR+40;If Wd<720 Then Wd:=720;
 Ht:=MaxB+40;
 If Mdl^.Dg[D].Parent=0 Then Ht:=Ht+130;
 If Ht<480 Then Ht:=480;
 Mdl^.Dg[D].W:=Wd;Mdl^.Dg[D].H:=Ht;
 For I:=1 To MAXEL Do
  If Mdl^.El[I].Used And (Mdl^.El[I].Diag=D) Then Begin
   If Mdl^.El[I].Kind=ekInfo Then Begin
    Mdl^.El[I].X:=(Wd-Mdl^.El[I].W) Div 2;Mdl^.El[I].Y:=Ht-Mdl^.El[I].H-14;
   End;
   Mdl^.El[I].FS:=1;
  End;
End;

Function BuildFromImp(M: PImp; Const FN: String): Integer;
Var I,J,K,D,E,A,B,F,Dp,Par,Dgm,NSk,NOk: Integer; Num: String; PN: String; Pos2:
  Integer;
    SaveCfg: TCfg; SaveM: PModel; SaveD: PDict; NProcBad: Integer;
Begin
 BuildFromImp:=4;
 If M^.NP=0 Then Exit;
 ImM:=M;
 ImD0:=0;
 For I:=1 To M^.NP Do
  If M^.P[I].Depth=1 Then Begin
   If (ImD0=0) Or (M^.P[I].Diag<ImD0) Then ImD0:=M^.P[I].Diag;
  End;
 If ImD0=0 Then Exit;
 ImSingle:=False;
 For I:=1 To M^.NO Do If M^.O[I].Kind=3 Then ImSingle:=True;
 SolveBases;
 { remplace le modele global le temps de la construction }
 SaveM:=Mdl;SaveD:=Dict;SaveCfg:=Cfg;
 Mdl:=ImPtrM;Dict:=ImPtrD;
 FillChar(Mdl^,SizeOf(TModel),0);
 Mdl^.NextId:=1;Mdl^.NextZ:=1;
 DefaultDict;DefaultCfg;
 Cfg.MName:=ShortName(FN);
 If Pos('.',Cfg.MName)>0 Then Cfg.MName:=Copy(Cfg.MName,1,Pos('.',Cfg.MName)-1);
 Cfg.MName:=Copy(Cfg.MName,1,30);
 Cfg.ProjName:=Cfg.MName;
 M^.NK:=0;
 ImRoot:=NewDiag(0,T5('Contexte','Context','Kontext','Contexto','Contesto'));
 E:=NewEl(ekInfo,ImRoot,0,0);
 NOk:=0;NSk:=0;NProcBad:=0;
 { processus, du niveau le plus haut au plus bas }
 For Dp:=1 To 8 Do
  For I:=1 To M^.NP Do
   If M^.P[I].Depth=Dp Then Begin
    PN:=M^.P[I].Num;
    If Dp=1 Then Dgm:=ImRoot
    Else Begin
     Pos2:=Length(PN);
     While (Pos2>1) And (PN[Pos2]<>'.') Do Dec(Pos2);
     Par:=ProcByNum(Copy(PN,1,Pos2-1));
     If Par>0 Then Dgm:=ChildDiagOf(Par) Else Dgm:=0;
    End;
    If Dgm>0 Then Begin
     E:=NewEl(ekProc,Dgm,0,0);
     If E>0 Then Begin
      Mdl^.El[E].Num:=Copy(PN,2,20);
      Mdl^.El[E].Name:=M^.P[I].Name;
      M^.P[I].El:=E;
      If M^.P[I].Has Then Begin
       Mdl^.El[E].X:=M^.P[I].PX;Mdl^.El[E].Y:=M^.P[I].PY;
       If M^.P[I].PW>=40 Then Mdl^.El[E].W:=M^.P[I].PW;
       If M^.P[I].PH>=30 Then Mdl^.El[E].H:=M^.P[I].PH;
       Mdl^.El[E].FS:=9;
      End;
      Inc(NOk);
     End Else Inc(NProcBad);
    End;
   End;
 { flux }
 For F:=1 To M^.NF Do Begin
  J:=M^.F[F].NR;
  If J>=3 Then Begin
   D:=DiagOfId(M^.F[F].R[J]);
   If D>0 Then Begin
    A:=ResolveEl(D,M^.F[F].R[1]);
    B:=ResolveEl(D,M^.F[F].R[2]);
    If (A>0) And (B>0) And (A<>B) And FlowOK(Mdl^.El[A].Kind,Mdl^.El[B].Kind)
      Then Begin
     K:=NewFl(D,Mdl^.El[A].Id,Mdl^.El[B].Id);
     If K>0 Then Begin
      Mdl^.Fl[K].Name:=M^.F[F].Name;Mdl^.Fl[K].Num:=Copy(M^.F[F].Num,1,8);
      Inc(NOk);
     End Else Inc(NSk);
    End Else Inc(NSk);
   End Else Inc(NSk);
  End Else Inc(NSk);
 End;
 For D:=1 To MAXDG Do
  If Mdl^.Dg[D].Used Then Begin
   LayoutImported(D);
   K:=0;
   For I:=1 To MAXEL Do If Mdl^.El[I].Used And (Mdl^.El[I].Diag=D) And
     (Mdl^.El[I].Kind=ekProc) Then Inc(K);
   Mdl^.Dg[D].NP:=K+1;
  End;
 ImpStats:=IntStr(M^.NP)+' '+T5('processus','processes','Prozesse','procesos',
   'processi')+', '+
   IntStr(M^.NF)+' '+T5('flux','flows','Fl@3sse','flujos',
     'flussi')+' ('+IntStr(NSk)+' '+
   T5('non reli@es ignor@es','unlinked skipped','nicht verbunden',
     'sin enlace omitidos','non collegati ignorati')+')';
 ImpStats:=Dc(ImpStats);
 Cfg.Created:=TodayStr;Cfg.Modified:=Cfg.Created;
 ImCfgOut:=Cfg;
 Mdl:=SaveM;Dict:=SaveD;Cfg:=SaveCfg;
 BuildFromImp:=0;
End;

Function ImportDFD(Const FN: String; P: PModel; D: PDict; Var C: TCfg): Integer;
Var F: File; Rd: Word; Sz: LongInt; M: PImp; Res: Integer;
Begin
 ImportDFD:=4;
 {$I-}
 Assign(F,FN);Reset(F,1);
 {$I+}
 If IOResult<>0 Then Begin ImportDFD:=1;Exit;End;
 Sz:=FileSize(F);
 If Sz>64000 Then Begin Close(F);ImportDFD:=5;Exit;End;
 GetMem(IB,Sz+64);
 FillChar(IB^,Sz+64,0);
 {$I-}
 BlockRead(F,IB^,Sz,Rd);
 Close(F);
 {$I+}
 IBN:=Sz;
 If IOResult<>0 Then Begin FreeMem(IB,Sz+64);ImportDFD:=1;Exit;End;
 New(M);
 FillChar(M^,SizeOf(TImp),0);
 ITag:=0;
 ScanObjects(M);
 If ITag=0 Then Begin
  { pas d'entite ni de magasin : etiquette a partir d'un processus }
  ITag:=0;
 End;
 If ITag<>0 Then Begin
  ScanProcesses(M);
  ScanFlows(M);
  ScanGfx(M);
  AssignPos(M);
 End;
 ImPtrM:=P;ImPtrD:=D;
 If ITag=0 Then Res:=4 Else Res:=BuildFromImp(M,FN);
 If Res=0 Then C:=ImCfgOut;
 Dispose(M);
 FreeMem(IB,Sz+64);
 ImportDFD:=Res;
End;

{ ====================================================================== }
{                  EXEMPLE (SOLDERUN /EXEMPLE)                           }
{ ====================================================================== }

{ Modele d'exemple construit en memoire : diagramme de contexte d'un
  traitement des commandes (deux entites externes, un processus, quatre
  flux) et sa decomposition (trois processus, deux reserves). Il sert de
  point de depart et aux captures d'ecran ; Fichier -> Enregistrer sous
  le garde sur le disque. }

Var
 SmpGo : Boolean;
 SmpI  : Integer;

Function SmpEl(Kind,D,X,Y: Integer; Const Nm: String): Integer;
Var I: Integer;
Begin
 I:=NewEl(Kind,D,X,Y);
 If I>0 Then Mdl^.El[I].Name:=Nm;
 SmpEl:=I;
End;

{ flux de A vers B, plie au point BX, BY du diagramme (BX = 0 : droit) }
Procedure SmpFl(D,A,B,BX,BY: Integer; Const Nm: String);
Var F: Integer;
Begin
 If (A=0) Or (B=0) Then Exit;
 F:=NewFl(D,Mdl^.El[A].Id,Mdl^.El[B].Id);
 If F=0 Then Exit;
 Mdl^.Fl[F].Name:=Nm;
 If BX>0 Then Begin
  Mdl^.Fl[F].Bend:=True;Mdl^.Fl[F].BX:=BX;Mdl^.Fl[F].BY:=BY;
 End;
End;

Procedure MakeSample;
Var D,C,P,Cl,Fo,P1,P2,P3,S1,S2,I,W: Integer;
Begin
 D:=CurDiag;
 If D=0 Then Exit;
 Cfg.ProjName:=T5('Traitement des commandes','Order Processing',
   'Auftragsbearbeitung','Proceso de pedidos','Gestione degli ordini');
 Cfg.Author:='OS2-Zero';
 For I:=1 To MAXEL Do
  If Mdl^.El[I].Used And (Mdl^.El[I].Kind=ekInfo) Then Begin
   Mdl^.El[I].X:=440;Mdl^.El[I].Y:=350;
  End;
 Cl:=SmpEl(ekEnt,D,110,200,T5('Client','Customer','Kunde','Cliente','Cliente'));
 Fo:=SmpEl(ekEnt,D,610,200,T5('Fournisseur','Supplier','Lieferant',
   'Proveedor','Fornitore'));
 P:=SmpEl(ekProc,D,360,200,T5('Traiter les commandes','Process Orders',
   'Auftr@1ge bearbeiten','Procesar pedidos','Gestire gli ordini'));
 SmpFl(D,Cl,P,235,172,T5('Commande','Order','Auftrag','Pedido','Ordine'));
 SmpFl(D,P,Cl,235,228,T5('Facture','Invoice','Rechnung','Factura','Fattura'));
 SmpFl(D,P,Fo,485,172,T5('Bon d''achat','Purchase order','Bestellung',
   'Orden de compra','Ordine d''acquisto'));
 SmpFl(D,Fo,P,485,228,T5('Livraison','Delivery','Lieferung','Entrega','Consegna'));
 If P=0 Then Exit;
 { decomposition du processus }
 C:=NewDiag(Mdl^.El[P].Id,Mdl^.El[P].Name);
 If C=0 Then Exit;
 Mdl^.El[P].Child:=C;
 P1:=SmpEl(ekProc,C,150,110,T5('Valider la commande','Check Order',
   'Auftrag pr@3fen','Validar el pedido','Convalidare l''ordine'));
 P2:=SmpEl(ekProc,C,560,110,T5('Pr@eparer la livraison','Prepare Delivery',
   'Lieferung vorbereiten','Preparar la entrega','Preparare la consegna'));
 P3:=SmpEl(ekProc,C,360,360,T5('Facturer','Bill Customer','Abrechnen',
   'Facturar','Fatturare'));
 S1:=SmpEl(ekStore,C,150,250,T5('Clients','Customers','Kunden','Clientes',
   'Clienti'));
 S2:=SmpEl(ekStore,C,560,250,T5('Stock','Inventory','Lager','Existencias',
   'Magazzino'));
 SmpFl(C,S1,P1,0,0,T5('Compte','Account','Konto','Cuenta','Conto'));
 SmpFl(C,P1,P2,0,0,T5('Commande valide','Valid order','G@3ltiger Auftrag',
   'Pedido v@rlido','Ordine valido'));
 SmpFl(C,P2,S2,0,0,T5('Sortie de stock','Stock issue','Lagerabgang',
   'Salida de stock','Uscita merce'));
 SmpFl(C,P2,P3,0,0,T5('Bordereau','Packing slip','Lieferschein','Albar@rn',
   'Bolla'));
 SmpFl(C,S1,P3,0,0,T5('Adresse','Address','Adresse','Direcci@pn','Indirizzo'));
 { palette a droite, hors du diagramme }
 TbX:=SCR_W-70;
 W:=ActiveWin;
 If W>0 Then FitWin(W);
 Modified:=False;
 Dirty:=True;
End;

{ ====================================================================== }
{                          PROGRAMME PRINCIPAL                           }
{ ====================================================================== }

BEGIN
 If (ParamCount>=1) And ((ParamStr(1)='/?') Or (ParamStr(1)='-h') Or
    (ParamStr(1)='--help')) Then Begin
  ShowHelpLine;
  Halt(0);
 End;
 CheckBreak:=False;
 DetectLanguage;
 AllocData;
 Quit:=False;Dirty:=True;
 ToolBarOn:=True;ToolBoxOn:=True;StatusOn:=True;
 TbX:=10;TbY:=100;CurTool:=tlSelect;StatMsg:='';
 MX:=0;MY:=0;MB:=0;LastB:=0;LastClickT:=0;LastClickX:=0;LastClickY:=0;
 MenuOpen:=0;MenuHi:=0;SubOpen:=0;SubHi:=0;
 NewDocument;
 LoadIni;
 BuildMenus;
 InitToolbar;
 InitBox;

 InitializeGraphics;
 If MouseDriverFound Then ShowMouse;
 SmpGo:=False;
 For SmpI:=1 To ParamCount Do
  If (Upper(ParamStr(SmpI))='/EXEMPLE') Or (Upper(ParamStr(SmpI))='/SAMPLE') Then
   SmpGo:=True;
 If SmpGo Then MakeSample;
 If (ParamCount>=1) And Not SmpGo Then LoadFile(ParamStr(1));
 MainLoop;
 CloseGraph;
END.
