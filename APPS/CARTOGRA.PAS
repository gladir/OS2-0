{ @author: Sylvain Maltais (support@gladir.com)
  @created: 2026
  @website(https://www.gladir.com/os2-0)
  @abstract(Target: OS2PC -COS2)
  @description: CARTOGRA - Cartographium, systeme d'information
  geographique (SIG) pour Presentation Manager.
}

{ Cartographium - systeme d'information geographique d'OS2-Zero
  =============================================================

  Origine
  -------
  Porte du depot GEO-COMMANDER (QGIS.PAS / QGIS_PROCESS.PAS) du meme
  auteur : le programme d'origine dessinait lui-meme son interface en
  VGA 640 x 480 (unite Graph, souris par l'interruption 33h, menus et
  boites de dialogue dessines a la main). Ici, toute l'interface est
  celle de Presentation Manager, avec l'apparence d'OS/2 Warp 3 : barre
  de menus de PM (mnemoniques ~, raccourcis), boites de dialogue grises
  faites de controles de PM (zones de saisie, listes, cases a cocher,
  boutons), barre d'outils et panneau des couches dessines en GPI avec
  le relief de Warp 3. Le coeur (lecture des formats, projections,
  dessin des entites, selection, mesures, ecriture des fichiers) est
  repris presque tel quel du programme d'origine.

  Fenetre principale
  ------------------
  - barre de menus : Projet, Edition, Vue, Couche, Reglages,
    Extensions, Vecteur, Raster, Traitement, Aide ;
  - barre d'outils (16 boutons dessines en GPI) : nouveau, ouvrir,
    enregistrer, deplacer, zoom avant, zoom arriere, identifier,
    selectionner, mesurer, zoom sur tout, zoom sur la couche, zoom sur
    la selection, zoom precedent et suivant, table d'attributs, boite a
    outils de traitement ;
  - panneau des couches (a gauche) : case de visibilite, symbole (couleur
    et type de geometrie), nom ; clic = couche active, double clic =
    proprietes, bouton 2 = menu contextuel (zoom, table, proprietes,
    monter, descendre, couleur, supprimer) ;
  - canevas de la carte : image 8 bits en memoire (palette du VGA)
    recopiee par GpiDrawBits ; glisser = deplacer, molette = zoom,
    rectangle = zoom avant ou selection ; les etiquettes, la barre
    d'echelle, la mesure et le rectangle elastique sont dessines par
    GPI par-dessus l'image ;
  - barre d'etat sur deux lignes : message ; coordonnees sous la souris,
    echelle, SCR (EPSG) du projet, projet modifie, rendu en cours.

  Fil de travail
  --------------
  Un programme de PM n'est pas preempte : le dessin d'une couche de
  1 ou 2 Mo et la lecture d'un projet bloqueraient le bureau. Un fil
  d'execution (DosCreateThread, cree une seule fois) fait ce travail :
  rendu de la carte dans l'image de fond (puis echange avec l'image
  affichee), lecture d'un projet ou de couches, exportation d'une image.
  Il cede le processeur (DosSleep(0)) toutes les 20 ms ; un rendu en
  cours est abandonne des que la vue change. La fenetre lit l'etat du
  fil a la minuterie (50 ms).

  Formats
  -------
  Lus : GeoJSON (.GJS, .GEOJSON, .JSON ; un fichier qui commence par
  { est lu comme du GeoJSON), Shapefile (.SHP + .DBF + .PRJ), texte
  delimite (.CSV, .TXT, .TSV : colonnes X/Y, lon/lat, degres-minutes-
  secondes ou WKT), grilles ESRI ASCII (.ASC) et projets .QGS (format
  XML de QGIS : arbre des couches, etendue, SCR, couleur).
  Ecrits : GeoJSON, projet .QGS, DXF (R12), PNG et BMP (image de la
  carte). Les textes lus en UTF-8 ou Latin-1 sont convertis dans la page
  de codes 850 d'OS2-Zero (et reconvertis a l'ecriture).
  Systemes de coordonnees : EPSG:4326 et EPSG:3857 (reprojection a la
  volee entre les deux) ; les autres sont affiches tels quels.

  Traitement
  ----------
  Les menus Vecteur, Raster et Traitement (boite a outils avec filtre)
  lancent CARTPROC.EXE (dans le repertoire de CARTOGRA.EXE, puis C:\,
  puis le PATH) avec les memes arguments que QGIS_PROCESS : "list",
  "help ID", "run ID --PARAM=valeur...". La sortie de CARTPROC est
  recueillie dans un fichier (DosExecPgm asynchrone, sortie standard
  redirigee, DosWaitChild interroge a la minuterie : le bureau ne fige
  pas) ; les couches produites (section Results) sont ajoutees au
  projet. Historique et journal du dernier algorithme dans le dossier
  de travail.

  Cartes
  ------
  Les cartes d'exemple (48 projets .QGS et leurs couches .GJS) sont dans
  C:\CARTOGRA (systeme installe) ; lance sans fichier, le programme s'y
  place, et Projet -> Cartes d'exemple donne la liste des projets avec
  leur titre. Elles ne sont plus sur le CD en direct : KERNEL/BUILD.sh
  les emballe dans CARTOGRA.PAK (TOOLS/MKPAK.PAS /Z), present seulement
  sur le CD d'installation, et INSTALL.EXE le deplie dans C:\CARTOGRA.
  Sans ce dossier (CD en direct), le programme demarre sur la carte vide,
  la boite Ouvrir part du repertoire de travail et Projet -> Cartes
  d'exemple explique ou les trouver (MapsOk, MsgNoMaps).
  Les fichiers ecrits (reglages CARTOGRA.INI, exportations, resultats
  des traitements) vont dans un repertoire ou l'on peut ecrire : C:\
  sur un disque dur, D:\ (disque virtuel) sur le CD en direct.

  Ligne de commande
  -----------------
  CARTOGRA [options] [fichiers] : --help, --version, --nologo,
  --noversioncheck, --noplugins, --nocustomization, --optionspath,
  --configpath, --profiles-path, --profile, --project, --snapshot
  (avec --width, --height, --extent), --code, --python, --dxf-export
  (avec --dxf-extent, --dxf-scale-denom, --dxf-encoding,
  --dxf-symbology-mode, --dxf-preset). --snapshot et --dxf-export
  travaillent sans fenetre. --code et --python lancent C:\PYTHON3.EXE.
  /TEST : essais sans fenetre, resultats sur COM1 (lecture de cartes,
  projections, ecriture GeoJSON, DXF et BMP).
}

Program Cartographium;

{$R-,S-,I-}

Const
 VersionStr='1.00';
 QgisCompat='3.34';
 AppTitle='Cartographium';

 { Dimensions de l'interface }
 ToolH=30;
 StatH=40;
 PanelW=160;
 RowH=18;

 { Limites (machine de 128 Mo) : tampons alloues a la demande }
 MaxPtsF=200000;
 MaxPartsF=50000;
 MaxFeat=400000;
 MaxOff=4000000;
 MaxRaster=1000000;
 MaxLines=2000;
 MaxFields=32;
 MaxLayers=16;
 MaxAlgos=260;
 MaxParams=40;
 MaxCross=511;
 MaxHist=8;
 MaxLbl=400;

 { Couleurs du VGA (indices de l'image de la carte) }
 Black=0; Blue=1; Green=2; Cyan=3; Red=4; Magenta=5; Brown=6; LightGray=7;
 DarkGray=8; LightBlue=9; LightGreen=10; LightCyan=11; LightRed=12;
 LightMagenta=13; Yellow=14; White=15;

 { Types de couche }
 lkVector=1;
 lkRaster=2;

 { Types de geometrie }
 gkNone=0;
 gkPoint=1;
 gkLine=2;
 gkPoly=3;

 { Systemes de coordonnees }
 crsOther=0;
 crs4326=1;
 crs3857=2;

 { Outils }
 tlPan=0;
 tlZoomIn=1;
 tlZoomOut=2;
 tlIdentify=3;
 tlSelect=4;
 tlMeasure=5;

 { Commandes (identificateurs des articles des menus) }
 cmNone=0;
 cmNew=1; cmOpen=2; cmSave=3; cmSaveAs=4; cmRecent=5; cmExportImage=6;
 cmExportDXF=7; cmProjProps=8; cmQuit=9; cmSamples=15;
 cmSelAll=10; cmDeselect=11; cmSelInvert=12; cmSelExpr=13; cmCopyExtent=14;
 cmToolPan=20; cmToolZoomIn=21; cmToolZoomOut=22; cmToolIdentify=23;
 cmToolSelect=24; cmToolMeasure=25; cmZoomAll=26; cmZoomLayer=27;
 cmZoomSel=28; cmZoomPrev=29; cmZoomNext=30; cmAttrTable=31; cmLabels=32;
 cmRefresh=33; cmPanel=34; cmGrid=35; cmZoomInC=36; cmZoomOutC=37;
 cmAddVector=40; cmAddCSV=41; cmAddRaster=42; cmRemoveLayer=43; cmLayerUp=44;
 cmLayerDown=45; cmLayerColor=46; cmLayerProps=47; cmSaveLayer=48;
 cmLayerFill=49; cmLayerVis=50;
 cmCrs4326=60; cmCrs3857=61; cmCrsLayer=62; cmOptions=63; cmProfileInfo=64;
 cmCmdLine=65; cmBackground=66;
 cmPlugins=70; cmPython=71;
 cmVecBuffer=80; cmVecCentroids=81; cmVecHull=82; cmVecSimplify=83;
 cmVecReproject=84; cmVecClip=85; cmVecDissolve=86; cmVecBBox=87;
 cmVecPolyLines=88; cmVecExtent=89;
 cmRasSlope=100; cmRasAspect=101; cmRasHillshade=102; cmRasContour=103;
 cmRasFill=104; cmRasCalc=105; cmRasPolygonize=106;
 cmToolbox=110; cmProcHistory=111; cmProcLast=112; cmProcLog=113;
 cmProcStop=114;
 cmHelp=120; cmAbout=121; cmUpdate=122; cmHelpUse=123;
 { menu contextuel du panneau des couches }
 cmCtxZoom=130; cmCtxTable=131; cmCtxProps=132; cmCtxUp=133; cmCtxDown=134;
 cmCtxColor=135; cmCtxRemove=136;

 { messages de PM }
 WM_CREATE=$0001; WM_DESTROY=$0002; WM_SIZE=$0007; WM_SETFOCUS=$000F;
 WM_COMMAND=$0020; WM_PAINT=$0023; WM_TIMER=$0024; WM_CLOSE=$0029;
 WM_QUIT=$002A; WM_CONTROL=$0030; WM_VSCROLL=$0031; WM_HSCROLL=$0032;
 WM_INITMENU=$0033; WM_ERASEBACKGROUND=$004F;
 WM_MOUSEMOVE=$0070; WM_BUTTON1DOWN=$0071; WM_BUTTON1UP=$0072;
 WM_BUTTON1DBLCLK=$0073; WM_BUTTON2DOWN=$0074; WM_BUTTON2UP=$0075;
 WM_CHAR=$007A; WM_USER=$1000;
 { fenetres }
 FCF_TITLEBAR=1; FCF_SYSMENU=2; FCF_SIZEBORDER=8; FCF_MINBUTTON=$10;
 FCF_MAXBUTTON=$20; FCF_DLGBORDER=$100; FCF_TASKLIST=$800;
 HWND_DESKTOP=1; HWND_TOP=3;
 SWP_SIZE=1; SWP_MOVE=2; SWP_ZORDER=4; SWP_SHOW=8; SWP_HIDE=$10;
 SWP_ACTIVATE=$80;
 WS_VISIBLE=$80000000; WS_CLIPCHILDREN=$20000000; WS_GROUP=$00010000;
 WS_TABSTOP=$00020000;
 WC_BUTTON=$FFFF0003; WC_STATIC=$FFFF0005; WC_ENTRYFIELD=$FFFF0006;
 WC_LISTBOX=$FFFF0007; WC_SCROLLBAR=$FFFF0008;
 BS_PUSHBUTTON=0; BS_AUTOCHECKBOX=2; BS_DEFAULT=$0400;
 SS_TEXT=1; DT_VCENTER=$0400;
 ES_AUTOSCROLL=4; ES_MARGIN=8; ES_READONLY=$40;
 EN_SETFOCUS=1; EN_CHANGE=4;
 SBS_VERT=1;
 EM_SETSEL=$0142; EM_SETTEXTLIMIT=$0143;
 BM_QUERYCHECK=$0124; BM_SETCHECK=$0125;
 LM_QUERYITEMCOUNT=$0160; LM_INSERTITEM=$0161; LM_SELECTITEM=$0164;
 LM_QUERYSELECTION=$0165; LM_SETITEMTEXT=$0166; LM_SETTOPINDEX=$016A;
 LM_DELETEALL=$016E;
 LN_SELECT=1; LN_ENTER=5;
 SBM_SETSCROLLBAR=$01A0; SBM_SETPOS=$01A1; SBM_SETTHUMBSIZE=$01A6;
 SB_LINEUP=1; SB_LINEDOWN=2; SB_PAGEUP=3; SB_PAGEDOWN=4;
 SB_SLIDERTRACK=5; SB_SLIDERPOSITION=6;
 MIS_TEXT=1; MIS_SEPARATOR=4; MIS_SUBMENU=$10;
 MIA_CHECKED=$2000; MIA_DISABLED=$4000;
 MM_SETITEMATTR=$0192;
 SV_CXSCREEN=20; SV_CYSCREEN=21;
 SPTR_ARROW=1; SPTR_WAIT=3;
 PU_MOUSEBUTTON1=$40; PU_KEYBOARD=$200; PU_HCONSTRAIN=$2000; PU_VCONSTRAIN=$4000;
 { boites de message }
 MB_OK=0; MB_OKCANCEL=1; MB_YESNO=4;
 MB_ICONQUESTION=$10; MB_ICONWARNING=$20; MB_ICONINFO=$30;
 MB_ICONERROR=$40; MB_MOVEABLE=$4000;
 MBID_OK=1; MBID_CANCEL=2; MBID_YES=6; MBID_NO=7;
 { clavier }
 KC_CHAR=1; KC_VIRTUALKEY=2; KC_SCANCODE=4; KC_SHIFT=8; KC_CTRL=$10;
 KC_ALT=$20; KC_KEYUP=$40;
 PVK_BACKSPACE=$05; PVK_TAB=$06; PVK_BACKTAB=$07; PVK_NEWLINE=$08;
 PVK_ESC=$0F; PVK_SPACE=$10; PVK_PAGEUP=$11; PVK_PAGEDOWN=$12; PVK_END=$13;
 PVK_HOME=$14; PVK_LEFT=$15; PVK_UP=$16; PVK_RIGHT=$17;
 PVK_DOWN=$18; PVK_INSERT=$1A; PVK_DELETE=$1B; PVK_ENTER=$1E;
 PVK_F1=$20; PVK_F5=$24; PVK_F6=$25; PVK_F9=$28;
 { couleurs de l'interface (RVB) }
 ClrFace=$CCCCCC; ClrShadow=$808080; ClrHi=$FFFFFF; ClrDark=0;
 ClrNavy=$000080; ClrWhite=$FFFFFF; ClrBlack=0; ClrRed=$C00000;
 { minuterie }
 TID_MAIN=1;

Type
 TPt=Record
  X,Y:Double;
 End;
 PPtArr=^TPtArr;
 TPtArr=Array[0..MaxPtsF]of TPt;
 PLongArr=^TLongArr;
 TLongArr=Array[0..MaxPartsF]of LongInt;
 PByteArr=^TByteArr;
 TByteArr=Array[0..MaxPartsF]of Byte;
 PStr=^String;
 PStrArr=^TStrArr;
 TStrArr=Array[0..MaxFields]of PStr;
 PFeature=^TFeature;
 TFeature=Record
  Kind:Byte;
  Sel:Boolean;
  NPts,NParts:LongInt;
  Pts:PPtArr;
  Ends:PLongArr;
  Outer:PByteArr;
  NA:Integer;
  Attr:PStrArr;
  MinX,MinY,MaxX,MaxY:Double;
 End;
 PFeatArr=^TFeatArr;
 TFeatArr=Array[1..MaxFeat]of PFeature;
 PSingleArr=^TSingleArr;
 TSingleArr=Array[0..MaxRaster]of Single;
 POffBuf=^TOffBuf;
 TOffBuf=Array[0..MaxOff]of Byte;

 TLayer=Record
  Used,Visible,Fill:Boolean;
  Kind:Byte;
  GType:Byte;
  Name:String[40];
  Source:String;
  CRS:String[24];
  CrsId:Byte;
  Color:Byte;
  NF,Cap:LongInt;
  Feats:PFeatArr;
  NFld:Integer;
  Fld:Array[1..MaxFields]of String[24];
  LblFld:Integer;
  HasExt:Boolean;
  MinX,MinY,MaxX,MaxY:Double;
  RW,RH:LongInt;
  RX0,RY0,RCell,RMin,RMax,RNoData:Double;
  RData:PSingleArr;
 End;

 TLayArr=Array[1..MaxLayers]of TLayer;
 PLayArr=^TLayArr;

 TAlgo=Record
  Id:String[44];
  Title:String[43];
 End;
 TAlgoArr=Array[1..MaxAlgos]of TAlgo;
 PAlgoArr=^TAlgoArr;

 PLineList=^TLineList;
 TLineList=Array[1..MaxLines]of PStr;

 TParam=Record
  Name:String[30];
  Typ:String[20];
  Desc:String[120];
  Req:Boolean;
  Def:String[40];
  Value:String;
 End;

 TLbl=Record
  X,Y:LongInt;
  S:String[24];
 End;
 TLblArr=Array[1..MaxLbl]of TLbl;
 PLblArr=^TLblArr;

 PLong=^LongInt;

Var
 { Options de ligne de commande }
 OptNoLogo,OptNoVerCheck,OptNoPlugins,OptNoCustom:Boolean;
 OptOptionsPath,OptConfigPath,OptProfilesPath,OptProfile:String;
 OptProject,OptSnapshot,OptCode,OptPython,OptDxfExport,OptDxfExtent:String;
 OptExtent,OptDxfEncoding,OptDxfPreset,OptDxfSymb,OptDxfScale:String;
 OptWidth,OptHeight:LongInt;
 OptFiles:Array[1..16]of String;
 OptNFiles:Integer;
 OptTest,OptVersion,OptHelp:Boolean;

 { Profil et reglages }
 ProfileDir,SettingsFile,TmpDir,ProcDir:String;
 LastDir:String;
 Recent:Array[1..5]of String;
 NRecent:Integer;
 Background:Byte;
 ExeDir,MapsDir,WorkDir:String;
 { dossier des cartes d'exemple present ? (le CD en direct ne les a
   plus : CARTOGRA.PAK du CD d'installation, deplie dans C:\CARTOGRA) }
 MapsOk:Boolean;

 { Projet }
 Lay:PLayArr;
 NLay,ActiveLay:Integer;
 ProjCrsId:Byte;
 ProjCRS:String[24];
 ProjFile,ProjTitle:String;
 Dirty:Boolean;

 { Vue }
 CX,CY,UPP:Double;
 ClipL,ClipT,ClipR,ClipB:LongInt;
 Hist:Array[1..MaxHist]of Record X,Y,U:Double; End;
 HistN,HistPos:Integer;
 ShowPanel,ShowLabels,ShowGrid:Boolean;
 Tool:Byte;

 { Surface de rendu }
 OffScr:Boolean;
 OffBuf:POffBuf;
 OffW,OffH:LongInt;
 OffFlip:Boolean;          { lignes de bas en haut (image de GpiDrawBits) }
 GuiMode:Boolean;          { rendu pour la fenetre : etiquettes recueillies }
 LblOut:PLblArr;           { etiquettes recueillies pendant le rendu }
 LblN:LongInt;

 { Interface }
 StatusMsg:String;
 MeasPts:Array[1..64]of TPt;
 MeasN:Integer;
 LastMapX,LastMapY:Double;

 { Traitement }
 QPath:String;
 NAlgo:Integer;
 Algos:PAlgoArr;
 LastAlgo:String;
 LastLog:String;
 RunCount:LongInt;

 { Tampons de lecture des fichiers }
 TmpPts:PPtArr;
 TmpEnds:PLongArr;
 TmpGrp:PLongArr;
 TmpN,TmpParts:LongInt;
 XCross:Array[0..MaxCross]of Double;

 { Fil de travail : cession du processeur et abandon }
 WkInside:Boolean;
 WkAbort:Boolean;
 WkLastY:LongInt;
 WkProgress:LongInt;

 { Presentation Manager }
 Hab,Hmq,Frame,Client,MenuHw,Dummy:LongInt;
 Qmsg:Array[0..7]of LongInt;
 NameZ,NameZ2:Array[0..299]of Byte;
 TxtBuf:Array[0..299]of Byte;
 PaintH:LongInt;
 CanW,CanH:LongInt;        { taille de la carte (points) }

{ ------------------------------------------------------------------ }
{ Appels du systeme                                                   }
{ ------------------------------------------------------------------ }

Function DosOpen(PName,PHf,PAct,Cb,Attr,Fl,Mode,PEa:LongInt):LongInt; External 'DOSCALLS';
Function DosRead(H,B,Cb,PA:LongInt):LongInt; External 'DOSCALLS';
Function DosWrite(H,B,Cb,PA:LongInt):LongInt; External 'DOSCALLS';
Function DosClose(H:LongInt):LongInt; External 'DOSCALLS';
Function DosDelete(PName:LongInt):LongInt; External 'DOSCALLS';
Function DosFindFirst(PSpec,PHDir,Attr,PBuf,CbBuf,PCount,Level:LongInt):LongInt; External 'DOSCALLS';
Function DosFindNext(HDir,PBuf,CbBuf,PCount:LongInt):LongInt; External 'DOSCALLS';
Function DosFindClose(HDir:LongInt):LongInt; External 'DOSCALLS';
Function DosQueryPathInfo(PName,Level,PInfo,Cb:LongInt):LongInt; External 'DOSCALLS';
Function DosQueryCurrentDisk(PDisk,PMap:LongInt):LongInt; External 'DOSCALLS';
Function DosScanEnv(PName,PVal:LongInt):LongInt; External 'DOSCALLS';
Function DosQuerySysInfo(I0,I1,PBuf,Cb:LongInt):LongInt; External 'DOSCALLS';
Function DosSleep(Ms:LongInt):LongInt; External 'DOSCALLS';
Function DosCreateThread(PTid,PFn,Param,Flags,CbStack:LongInt):LongInt; External 'DOSCALLS';
Function DosExecPgm(PObj,CbObj,Flags,PArg,PEnv,PRes,PName:LongInt):LongInt; External 'DOSCALLS';
Function DosWaitChild(Action,Option,PRes,PPid,Pid:LongInt):LongInt; External 'DOSCALLS';
Function DosKillProcess(Action,Pid:LongInt):LongInt; External 'DOSCALLS';
Function SetStdHandle(N,H:LongInt):LongInt; External 'DOSCALLS';
Function DosBeep(Freq,Dur:LongInt):LongInt; External 'DOSCALLS';
Function KDisk(Op,P1,P2:LongInt):LongInt; External 'DOSCALLS' Name 'KrnDiskCtl';

Function WinInitialize(Fl:LongInt):LongInt; External 'PMWIN';
Function WinCreateMsgQueue(Hab,N:LongInt):LongInt; External 'PMWIN';
Function WinGetMsg(Hab,P,HF,First,Last:LongInt):LongInt; External 'PMWIN';
Function WinDispatchMsg(Hab,P:LongInt):LongInt; External 'PMWIN';
Function WinRegisterClass(Hab,PName,Proc,Style,Cb:LongInt):LongInt; External 'PMWIN';
Function WinCreateStdWindow(HPar,Style,PFl,PCls,PTitle,CStyle,Hmod,Id,PClient:LongInt):LongInt; External 'PMWIN';
Function WinCreateWindow(HPar,PCls,PName,Style,X,Y,Cx,Cy,HOwn,HBehind,Id,PCtl,PPres:LongInt):LongInt; External 'PMWIN';
Function WinDestroyWindow(H:LongInt):LongInt; External 'PMWIN';
Function WinDefWindowProc(H,Msg,Mp1,Mp2:LongInt):LongInt; External 'PMWIN';
Function WinBeginPaint(H,Hps,P:LongInt):LongInt; External 'PMWIN';
Function WinEndPaint(Hps:LongInt):LongInt; External 'PMWIN';
Function WinInvalidateRect(H,P,Inc:LongInt):LongInt; External 'PMWIN';
Function WinQueryWindowRect(H,P:LongInt):LongInt; External 'PMWIN';
Function WinSetWindowPos(H,HB,X,Y,Cx,Cy,Fl:LongInt):LongInt; External 'PMWIN';
Function WinSetWindowText(H,P:LongInt):LongInt; External 'PMWIN';
Function WinQueryWindowText(H,Cch,P:LongInt):LongInt; External 'PMWIN';
Function WinMessageBox(HPar,HOwn,PText,PCap,Id,Fl:LongInt):LongInt; External 'PMWIN';
Function WinSendMsg(H,Msg,Mp1,Mp2:LongInt):LongInt; External 'PMWIN';
Function WinPostMsg(H,Msg,Mp1,Mp2:LongInt):LongInt; External 'PMWIN';
Function WinCreateMenu(HPar,P:LongInt):LongInt; External 'PMWIN';
Function WinPopupMenu(HPar,HOwn,HMenu,X,Y,Id,Fs:LongInt):LongInt; External 'PMWIN';
Function WinQuerySysValue(HD,Ix:LongInt):LongInt; External 'PMWIN';
Function WinSetFocus(HD,H:LongInt):LongInt; External 'PMWIN';
Function WinSetActiveWindow(HD,H:LongInt):LongInt; External 'PMWIN';
Function WinEnableWindow(H,En:LongInt):LongInt; External 'PMWIN';
Function WinCalcFrameRect(H,P,FClient:LongInt):LongInt; External 'PMWIN';
Function WinSetPresParam(H,Id,Cb,P:LongInt):LongInt; External 'PMWIN';
Function WinUpdateWindow(H:LongInt):LongInt; External 'PMWIN';
Function WinStartTimer(Hab,H,Id,Ms:LongInt):LongInt; External 'PMWIN';
Function WinStopTimer(Hab,H,Id:LongInt):LongInt; External 'PMWIN';
Function WinSetCapture(HD,H:LongInt):LongInt; External 'PMWIN';
Function WinSetPointer(HD,H:LongInt):LongInt; External 'PMWIN';
Function WinQuerySysPointer(HD,Id,Copy:LongInt):LongInt; External 'PMWIN';
Function WinOpenClipbrd(Hab:LongInt):LongInt; External 'PMWIN';
Function WinEmptyClipbrd(Hab:LongInt):LongInt; External 'PMWIN';
Function WinSetClipbrdData(Hab,Data,Fmt,Info:LongInt):LongInt; External 'PMWIN';
Function WinCloseClipbrd(Hab:LongInt):LongInt; External 'PMWIN';
Function GpiCreateLogColorTable(Hps,Opt,Fmt,St,N,P:LongInt):LongInt; External 'PMGPI';
Function GpiSetColor(Hps,C:LongInt):LongInt; External 'PMGPI';
Function GpiMove(Hps,P:LongInt):LongInt; External 'PMGPI';
Function GpiLine(Hps,P:LongInt):LongInt; External 'PMGPI';
Function GpiBox(Hps,Fl,P,H,V:LongInt):LongInt; External 'PMGPI';
Function GpiCharStringAt(Hps,PPt,N,P:LongInt):LongInt; External 'PMGPI';
Function GpiDrawBits(Hps,PBits,Pbmi,N,P,Rop,Fl:LongInt):LongInt; External 'PMGPI';
Function GpiSetPel(Hps,P:LongInt):LongInt; External 'PMGPI';

{ ------------------------------------------------------------------ }
{ Petits utilitaires de PM                                            }
{ ------------------------------------------------------------------ }

Function RdB(A:LongInt):LongInt;
Type PB_=^Byte;
Var Q:PB_;
Begin
 Q:=Pointer(A);
 RdB:=Q^;
End;

Procedure WrB(A,V:LongInt);
Type PB_=^Byte;
Var Q:PB_;
Begin
 Q:=Pointer(A);
 Q^:=V and 255;
End;

Function MemL(A:LongInt):LongInt;
Var Q:PLong;
Begin
 Q:=Pointer(A);
 MemL:=Q^;
End;

Procedure PutZ(A:LongInt;S:String);
Var K:LongInt;
Begin
 For K:=1 to Length(S)do WrB(A+K-1,Ord(S[K]));
 WrB(A+Length(S),0);
End;

Function GetZ(A:LongInt):String;
Var S:String; K:LongInt;
Begin
 S:='';
 K:=0;
 While(K<255)and(RdB(A+K)<>0)do Begin
  S:=S+Chr(RdB(A+K));
  Inc(K);
 End;
 GetZ:=S;
End;

Function Z(S:String):LongInt;
Begin
 PutZ(LongInt(@NameZ),S);
 Z:=LongInt(@NameZ);
End;

Function Z2(S:String):LongInt;
Begin
 PutZ(LongInt(@NameZ2),S);
 Z2:=LongInt(@NameZ2);
End;

Function Lo16(V:LongInt):LongInt;
Begin
 Lo16:=V and $FFFF;
End;

Function Hi16(V:LongInt):LongInt;
Begin
 Hi16:=(V shr 16)and $FFFF;
End;

Function S16(V:LongInt):LongInt;
Begin
 V:=V and $FFFF;
 If V>=$8000 Then V:=V-$10000;
 S16:=V;
End;

Function Mk2(A,B:LongInt):LongInt;
Begin
 Mk2:=(A and $FFFF)or(B shl 16);
End;

Function MinI(A,B:LongInt):LongInt;
Begin
 If A<B Then MinI:=A Else MinI:=B;
End;

Function MaxI(A,B:LongInt):LongInt;
Begin
 If A>B Then MaxI:=A Else MaxI:=B;
End;

Function MsCount:LongInt;
Var V:LongInt;
Begin
 V:=0;
 DosQuerySysInfo(14,14,LongInt(@V),4);
 MsCount:=V;
End;

{ Fil de travail : ceder le processeur toutes les 20 ms (un programme de
  PM n'est pas preempte) }
Procedure WkYield;
Var T:LongInt;
Begin
 If Not WkInside Then Exit;
 T:=MsCount;
 If(T-WkLastY>=20)or(T<WkLastY)Then Begin
  DosSleep(0);
  WkLastY:=MsCount;
 End;
End;

{ Rendu a abandonner (la vue a change) ? }
Function WkStop:Boolean;
Begin
 WkStop:=WkInside and WkAbort;
End;

{ Sortie sur COM1 (mode /TEST) : ecriture directe dans le port serie
  (les programmes s'executent en anneau 0), comme les autres /TEST }
Procedure ComLn(S:String);
Var I,C:LongInt;
Begin
 S:=S+Chr(13)+Chr(10);
 For I:=1 to Length(S)do Begin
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

{ ------------------------------------------------------------------ }
{ Utilitaires                                                         }
{ ------------------------------------------------------------------ }

Function StrUp(Const S:String):String;
Var
 I:Integer;
 R:String;
Begin
 R:=S;
 For I:=1 to Length(R)do R[I]:=UpCase(R[I]);
 StrUp:=R;
End;

Function StrLow(Const S:String):String;
Var
 I:Integer;
 R:String;
Begin
 R:=S;
 For I:=1 to Length(R)do If R[I] in['A'..'Z']Then R[I]:=Chr(Ord(R[I])+32);
 StrLow:=R;
End;

Function Trim(Const S:String):String;
Var
 A,B:Integer;
Begin
 A:=1;
 B:=Length(S);
 While(A<=B)and(S[A]<=' ')do Inc(A);
 While(B>=A)and(S[B]<=' ')do Dec(B);
 Trim:=Copy(S,A,B-A+1);
End;

Function IntStr(V:LongInt):String;
Var
 S:String;
Begin
 Str(V,S);
 IntStr:=S;
End;

Function RealStr(V:Double;Dec:Integer):String;
Var
 S:String;
Begin
 Str(V:0:Dec,S);
 RealStr:=S;
End;

{ Nombre le plus court possible (6 decimales au maximum) }
Function NumStr(V:Double):String;
Var
 S:String;
 L:Integer;
Begin
 If Abs(V)>=1E15 Then Begin
  Str(V:0:0,S);
 End
  Else
 Begin
  Str(V:0:6,S);
  If Pos('.',S)>0 Then Begin
   L:=Length(S);
   While(L>0)and(S[L]='0')do Dec(L);
   If(L>0)and(S[L]='.')Then Dec(L);
   S:=Copy(S,1,L);
  End;
 End;
 If S='-0' Then S:='0';
 NumStr:=S;
End;

Function StrToReal(Const S:String;Var V:Double):Boolean;
Var
 E:Integer;
 T:String;
Begin
 T:=Trim(S);
 If T='' Then Begin
  StrToReal:=False;
  Exit;
 End;
 Val(T,V,E);
 StrToReal:=E=0;
End;

Function StrToLong(Const S:String;Var V:LongInt):Boolean;
Var
 E:Integer;
 T:String;
Begin
 T:=Trim(S);
 If T='' Then Begin
  StrToLong:=False;
  Exit;
 End;
 Val(T,V,E);
 StrToLong:=E=0;
End;

Function PadR(Const S:String;N:Integer):String;
Var
 R:String;
Begin
 R:=S;
 While Length(R)<N do R:=R+' ';
 PadR:=Copy(R,1,N);
End;

Function MinL(A,B:LongInt):LongInt;
Begin
 If A<B Then MinL:=A Else MinL:=B;
End;

Function MaxL(A,B:LongInt):LongInt;
Begin
 If A>B Then MaxL:=A Else MaxL:=B;
End;

Function MinD(A,B:Double):Double;
Begin
 If A<B Then MinD:=A Else MinD:=B;
End;

Function MaxD(A,B:Double):Double;
Begin
 If A>B Then MaxD:=A Else MaxD:=B;
End;

Function ClampL(V,A,B:LongInt):LongInt;
Begin
 If V<A Then V:=A;
 If V>B Then V:=B;
 ClampL:=V;
End;

Function DirSep:Char;
Begin
 {$IFDEF UNIX}
 DirSep:='/';
 {$ELSE}
 DirSep:='\';
 {$ENDIF}
End;

Function IsSep(C:Char):Boolean;
Begin
 IsSep:=(C='/')or(C='\');
End;

Function JoinPath(Const D,N:String):String;
Begin
 If D='' Then JoinPath:=N Else
 If IsSep(D[Length(D)])Then JoinPath:=D+N
                       Else JoinPath:=D+DirSep+N;
End;

Function DirOf(Const P:String):String;
Var
 I:Integer;
Begin
 I:=Length(P);
 While(I>0)and Not IsSep(P[I])and(P[I]<>':')do Dec(I);
 If I<=1 Then DirOf:=Copy(P,1,I) Else
 If P[I]=':' Then DirOf:=Copy(P,1,I)
             Else DirOf:=Copy(P,1,I-1);
End;

Function FileOf(Const P:String):String;
Var
 I:Integer;
Begin
 I:=Length(P);
 While(I>0)and Not IsSep(P[I])and(P[I]<>':')do Dec(I);
 FileOf:=Copy(P,I+1,255);
End;

Function ExtOf(Const P:String):String;
Var
 I:Integer;
 N:String;
Begin
 N:=FileOf(P);
 I:=Length(N);
 While(I>0)and(N[I]<>'.')do Dec(I);
 If I=0 Then ExtOf:='' Else ExtOf:=StrLow(Copy(N,I,255));
End;

Function BaseOf(Const P:String):String;
Var
 I:Integer;
 N:String;
Begin
 N:=FileOf(P);
 I:=Length(N);
 While(I>0)and(N[I]<>'.')do Dec(I);
 If I=0 Then BaseOf:=N Else BaseOf:=Copy(N,1,I-1);
End;

Function ChangeExt(Const P,E:String):String;
Var
 I:Integer;
Begin
 I:=Length(P);
 While(I>0)and(P[I]<>'.')and Not IsSep(P[I])do Dec(I);
 If(I=0)or IsSep(P[I])Then ChangeExt:=P+E Else ChangeExt:=Copy(P,1,I-1)+E;
End;

Function IsAbsPath(Const P:String):Boolean;
Begin
 IsAbsPath:=(Length(P)>0)and(IsSep(P[1])or((Length(P)>1)and(P[2]=':')));
End;

{ Attributs d'un fichier (DosQueryPathInfo, tampon local : le fil de
  travail s'en sert aussi) ; -1 s'il n'existe pas }
Function PathAttr(Const P:String;Var Size:LongInt):LongInt;
Var
 N:Array[0..259]of Byte;
 B:Array[0..63]of LongInt;
 K:Integer;
Begin
 PathAttr:=-1;
 Size:=0;
 If(P='')or(Length(P)>250)Then Exit;
 For K:=1 to Length(P)do N[K-1]:=Ord(P[K]);
 N[Length(P)]:=0;
 If DosQueryPathInfo(LongInt(@N),1,LongInt(@B),64)<>0 Then Exit;
 Size:=B[3];
 PathAttr:=B[5];
End;

Function FileExist(Const P:String):Boolean;
Var
 A,Sz:LongInt;
Begin
 A:=PathAttr(P,Sz);
 FileExist:=(A<>-1)and((A and $10)=0);
End;

Function DirExist(Const P:String):Boolean;
Var
 A,Sz:LongInt;
 Q:String;
Begin
 Q:=P;
 If(Length(Q)>3)and IsSep(Q[Length(Q)])Then Delete(Q,Length(Q),1);
 If(Length(Q)<=3)and(Length(Q)>=2)and(Q[2]=':')Then Begin
  DirExist:=True;
  Exit;
 End;
 A:=PathAttr(Q,Sz);
 DirExist:=(A<>-1)and((A and $10)<>0);
End;

Function FullPath(Const P:String):String;
Var
 D:String;
Begin
 If P='' Then Begin
  FullPath:='';
  Exit;
 End;
 If IsAbsPath(P)Then FullPath:=P Else Begin
  GetDir(0,D);
  FullPath:=JoinPath(D,P);
 End;
End;

Procedure MakeDirs(Const P:String);
Var
 I:Integer;
 S:String;
Begin
 If P=''Then Exit;
 For I:=1 to Length(P)do Begin
  If IsSep(P[I])and(I>1)and(P[I-1]<>':')Then Begin
   S:=Copy(P,1,I-1);
   If Not DirExist(S)Then Begin
    {$I-}MkDir(S);{$I+}
    If IOResult<>0 Then;
   End;
  End;
 End;
 If Not DirExist(P)Then Begin
  {$I-}MkDir(P);{$I+}
  If IOResult<>0 Then;
 End;
End;

Function ReadFirstLine(Const FN:String):String;
Var
 F:Text;
 S:String;
Begin
 S:='';
 If Not FileExist(FN)Then Begin
  ReadFirstLine:='';
  Exit;
 End;
 Assign(F,FN);
 {$I-}Reset(F);{$I+}
 If IOResult=0 Then Begin
  {$I-}ReadLn(F,S);{$I+}
  If IOResult<>0 Then S:='';
  Close(F);
 End;
 ReadFirstLine:=S;
End;

Function FileSizeOf(Const FN:String):LongInt;
Var
 A,Sz:LongInt;
Begin
 A:=PathAttr(FN,Sz);
 If(A=-1)or((A and $10)<>0)Then FileSizeOf:=-1 Else FileSizeOf:=Sz;
End;

{ Remplace les caracteres non alphanumeriques (noms de couches DXF) }
Function Sanitize(Const S:String):String;
Var
 I:Integer;
 R:String;
Begin
 R:=StrUp(S);
 For I:=1 to Length(R)do
  If Not(R[I] in['A'..'Z','0'..'9','_','-'])Then R[I]:='_';
 If R=''Then R:='0';
 Sanitize:=R;
End;

Function ReplaceAll(Const S,A,B:String):String;
Var
 R,T:String;
 P:Integer;
Begin
 If A=''Then Begin
  ReplaceAll:=S;
  Exit;
 End;
 R:='';
 T:=S;
 P:=Pos(A,T);
 While P>0 do Begin
  R:=R+Copy(T,1,P-1)+B;
  Delete(T,1,P+Length(A)-1);
  P:=Pos(A,T);
 End;
 ReplaceAll:=R+T;
End;
{ ------------------------------------------------------------------ }
{ Systemes de coordonnees                                             }
{ ------------------------------------------------------------------ }

Function CrsIdOf(Const S:String):Byte;
Var
 U:String;
Begin
 U:=StrUp(S);
 If(U='EPSG:4326')or(U='CRS:84')or(U='WGS84')Then CrsIdOf:=crs4326 Else
 If(U='EPSG:3857')or(U='EPSG:900913')or(U='EPSG:3785')Then CrsIdOf:=crs3857
                                                       Else CrsIdOf:=crsOther;
End;

Procedure XfPt(FromId,ToId:Byte;Var X,Y:Double);
Const
 R=6378137.0;
Var
 Lat:Double;
Begin
 If(FromId=ToId)or(FromId=crsOther)or(ToId=crsOther)Then Exit;
 If(FromId=crs4326)and(ToId=crs3857)Then Begin
  Lat:=Y;
  If Lat>85.05112878 Then Lat:=85.05112878;
  If Lat<-85.05112878 Then Lat:=-85.05112878;
  X:=X*Pi/180*R;
  Y:=R*Ln(Sin((Lat+90)*Pi/360)/Cos((Lat+90)*Pi/360));
 End
  Else
 If(FromId=crs3857)and(ToId=crs4326)Then Begin
  X:=X/R*180/Pi;
  Y:=(2*ArcTan(Exp(Y/R))-Pi/2)*180/Pi;
 End;
End;

{ Distance sur la sphere (haversine) entre deux positions lon/lat en degres }
Function GeoDist(Lon1,Lat1,Lon2,Lat2:Double):Double;
Const
 R=6371008.8;
Var
 A,B,C:Double;
Begin
 A:=(Lat2-Lat1)*Pi/360;
 B:=(Lon2-Lon1)*Pi/360;
 C:=Sin(A)*Sin(A)+Cos(Lat1*Pi/180)*Cos(Lat2*Pi/180)*Sin(B)*Sin(B);
 If C>1 Then C:=1;
 GeoDist:=2*R*ArcTan(Sqrt(C)/Sqrt(1-C+1E-300));
End;

{ Distance entre deux points exprimes dans le SCR du projet }
Function ProjDist(A,B:TPt):Double;
Var
 X1,Y1,X2,Y2:Double;
Begin
 X1:=A.X;Y1:=A.Y;X2:=B.X;Y2:=B.Y;
 If ProjCrsId=crs3857 Then Begin
  XfPt(crs3857,crs4326,X1,Y1);
  XfPt(crs3857,crs4326,X2,Y2);
 End;
 If ProjCrsId<>crsOther Then ProjDist:=GeoDist(X1,Y1,X2,Y2)
                        Else ProjDist:=Sqrt(Sqr(X2-X1)+Sqr(Y2-Y1));
End;

{ ------------------------------------------------------------------ }
{ Surface de rendu (ecran ou memoire)                                 }
{ ------------------------------------------------------------------ }

Procedure SetClip(L,T,R,B:LongInt);
Begin
 ClipL:=L;ClipT:=T;ClipR:=R;ClipB:=B;
End;

{ Ligne Y de l'image : de haut en bas (fichiers PNG et BMP) ou de bas en
  haut (image de GpiDrawBits, OffFlip) }
Function RowOfs(Y:LongInt):LongInt;
Begin
 If OffFlip Then RowOfs:=(OffH-1-Y)*OffW Else RowOfs:=Y*OffW;
End;

Procedure SPix(X,Y:LongInt;C:Byte);
Begin
 If(X<ClipL)or(X>ClipR)or(Y<ClipT)or(Y>ClipB)Then Exit;
 If OffScr Then OffBuf^[RowOfs(Y)+X]:=C;
End;

Procedure SHLine(X1,X2,Y:LongInt;C:Byte);
Var
 T,R:LongInt;
Begin
 If(Y<ClipT)or(Y>ClipB)Then Exit;
 If X1>X2 Then Begin T:=X1;X1:=X2;X2:=T;End;
 If X1<ClipL Then X1:=ClipL;
 If X2>ClipR Then X2:=ClipR;
 If X1>X2 Then Exit;
 If OffScr Then Begin
  R:=RowOfs(Y);
  FillChar(OffBuf^[R+X1],X2-X1+1,C);
 End;
End;

Procedure SBar(X1,Y1,X2,Y2:LongInt;C:Byte);
Var
 Y:LongInt;
Begin
 If X1<ClipL Then X1:=ClipL;
 If Y1<ClipT Then Y1:=ClipT;
 If X2>ClipR Then X2:=ClipR;
 If Y2>ClipB Then Y2:=ClipB;
 If(X1>X2)or(Y1>Y2)Then Exit;
 For Y:=Y1 to Y2 do SHLine(X1,X2,Y,C);
End;

{ Trait deja decoupe a la fenetre }
Procedure SLineI(X1,Y1,X2,Y2:LongInt;C:Byte);
Var
 DX,DY,SX,SY,E,E2:LongInt;
Begin
 DX:=Abs(X2-X1);
 DY:=-Abs(Y2-Y1);
 If X1<X2 Then SX:=1 Else SX:=-1;
 If Y1<Y2 Then SY:=1 Else SY:=-1;
 E:=DX+DY;
 While True do Begin
  SPix(X1,Y1,C);
  If(X1=X2)and(Y1=Y2)Then Exit;
  E2:=2*E;
  If E2>=DY Then Begin
   E:=E+DY;
   X1:=X1+SX;
  End;
  If E2<=DX Then Begin
   E:=E+DX;
   Y1:=Y1+SY;
  End;
 End;
End;

{ Decoupage de Liang-Barsky ; retourne False si le segment est hors fenetre }
Function ClipSeg(Var X1,Y1,X2,Y2:Double;XMin,YMin,XMax,YMax:Double):Boolean;
Var
 T0,T1,DX,DY:Double;
 Ok:Boolean;
 Procedure Test(P,Q:Double);
 Var
  R:Double;
 Begin
  If Not Ok Then Exit;
  If P=0 Then Begin
   If Q<0 Then Ok:=False;
   Exit;
  End;
  R:=Q/P;
  If P<0 Then Begin
   If R>T1 Then Ok:=False Else If R>T0 Then T0:=R;
  End
   Else
  Begin
   If R<T0 Then Ok:=False Else If R<T1 Then T1:=R;
  End;
 End;
Begin
 T0:=0;T1:=1;Ok:=True;
 DX:=X2-X1;DY:=Y2-Y1;
 Test(-DX,X1-XMin);
 Test(DX,XMax-X1);
 Test(-DY,Y1-YMin);
 Test(DY,YMax-Y1);
 If Ok Then Begin
  If T1<1 Then Begin
   X2:=X1+T1*DX;
   Y2:=Y1+T1*DY;
  End;
  If T0>0 Then Begin
   X1:=X1+T0*DX;
   Y1:=Y1+T0*DY;
  End;
 End;
 ClipSeg:=Ok;
End;

Procedure SLineD(X1,Y1,X2,Y2:Double;C:Byte);
Begin
 If(Abs(X1)>1E9)or(Abs(Y1)>1E9)or(Abs(X2)>1E9)or(Abs(Y2)>1E9)Then Exit;
 If ClipSeg(X1,Y1,X2,Y2,ClipL,ClipT,ClipR,ClipB)Then
  SLineI(Round(X1),Round(Y1),Round(X2),Round(Y2),C);
End;

{ ------------------------------------------------------------------ }
{ Jeux de caracteres : UTF-8 / Latin-1 <-> page de codes 850          }
{ ------------------------------------------------------------------ }

Const
 Cp850ToLatin1:Array[128..255]of Byte=(
  199,252,233,226,228,224,229,231,234,235,232,239,238,236,196,197,
  201,230,198,244,246,242,251,249,255,214,220,248,163,216,215,63,
  225,237,243,250,241,209,170,186,191,174,172,189,188,161,171,187,
  63,63,63,63,63,193,194,192,169,63,63,63,63,162,165,63,
  63,63,63,63,63,63,227,195,63,63,63,63,63,63,63,164,
  240,208,202,203,200,63,205,206,207,63,63,63,63,166,204,63,
  211,223,212,210,245,213,181,254,222,218,219,217,253,221,175,180,
  173,177,63,190,182,167,247,184,176,168,183,185,179,178,63,160);

Var
 Latin1ToCp850:Array[128..255]of Byte;

Procedure InitCharsets;
Var
 I:Integer;
Begin
 For I:=128 to 255 do Latin1ToCp850[I]:=63;
 For I:=255 downto 128 do
  If Cp850ToLatin1[I]<>63 Then Latin1ToCp850[Cp850ToLatin1[I]]:=I;
End;

{ Texte lu dans un fichier (UTF-8, sinon Latin-1) vers la page de code DOS }
Function FromExternal(Const S:String):String;
Var
 I,N:Integer;
 B,B2:Byte;
 Cp:LongInt;
 R:String;
 Function Cont(K:Integer):Boolean;
 Begin
  Cont:=(K<=N)and((Ord(S[K])and $C0)=$80);
 End;
 Procedure Put(C:LongInt);
 Begin
  If Length(R)>=255 Then Exit;
  If C<128 Then R:=R+Chr(C) Else
  If C<256 Then R:=R+Chr(Latin1ToCp850[C])
           Else R:=R+'?';
 End;
Begin
 R:='';
 N:=Length(S);
 I:=1;
 While I<=N do Begin
  B:=Ord(S[I]);
  If B<128 Then Begin
   Put(B);
   Inc(I);
  End
   Else
  If(B>=$C2)and(B<=$DF)and Cont(I+1)Then Begin
   B2:=Ord(S[I+1]);
   Cp:=((B and $1F)shl 6)or(B2 and $3F);
   Put(Cp);
   Inc(I,2);
  End
   Else
  If(B>=$E0)and(B<=$EF)and Cont(I+1)and Cont(I+2)Then Begin
   Cp:=((B and $0F)shl 12)or((Ord(S[I+1])and $3F)shl 6)or(Ord(S[I+2])and $3F);
   If(Cp=$2018)or(Cp=$2019)Then Put(39) Else
   If(Cp=$201C)or(Cp=$201D)Then Put(34) Else
   If(Cp=$2013)or(Cp=$2014)Then Put(45) Else
   If Cp=$2026 Then Put(46) Else
   If Cp=$20AC Then Put(213)
               Else Put(256);
   Inc(I,3);
  End
   Else
  If(B>=$F0)and(B<=$F7)and Cont(I+1)and Cont(I+2)and Cont(I+3)Then Begin
   Put(256);
   Inc(I,4);
  End
   Else Begin
   Put(B);
   Inc(I);
  End;
 End;
 FromExternal:=R;
End;

{ Texte de la page de codes 850 vers l'UTF-8 (ecriture des projets) }
Function ToUtf8(Const S:String):String;
Var
 I:Integer;
 C:Integer;
 R:String;
Begin
 R:='';
 For I:=1 to Length(S)do Begin
  C:=Ord(S[I]);
  If C>=128 Then C:=Cp850ToLatin1[C];
  If C<128 Then R:=R+Chr(C) Else
  If Length(R)<254 Then R:=R+Chr($C0 or(C shr 6))+Chr($80 or(C and $3F));
 End;
 ToUtf8:=R;
End;

{ ------------------------------------------------------------------ }
{ Chaines entreposees dans le tas                                     }
{ ------------------------------------------------------------------ }

Function NewStr(Const S:String):PStr;
Var
 P:PStr;
Begin
 GetMem(P,Length(S)+1);
 Move(S,P^,Length(S)+1);
 NewStr:=P;
End;

Procedure FreeStr(P:PStr);
Begin
 If P<>Nil Then FreeMem(P,Length(P^)+1);
End;
{ ------------------------------------------------------------------ }
{ Couches et entites                                                  }
{ ------------------------------------------------------------------ }

Const
 LayerColors:Array[0..7]of Byte=(LightGreen,LightBlue,Yellow,LightRed,
   LightCyan,LightMagenta,Brown,LightGray);
 LayerDark:Array[0..15]of Byte=(Black,Blue,Green,Cyan,Red,Magenta,Brown,
   DarkGray,Black,Blue,Green,Cyan,Red,Magenta,Brown,DarkGray);

Var
 LoadErr:String;
 ColorCount:Integer;
 AttrV:Array[1..MaxFields]of String[120];
 AttrMax:Integer;
 GrpCounter:LongInt;
 PartStart:LongInt;
 TmpKind:Byte;
 Truncated:Boolean;
 JF:File;
 JBuf:Array[0..4095]of Char;
 JP,JN:LongInt;
 JEof:Boolean;
 JCrsName:String;

Procedure InitLayer(Var L:TLayer);
Begin
 FillChar(L,SizeOf(L),0);
 L.Visible:=True;
 L.Fill:=True;
 L.CRS:='EPSG:4326';
 L.CrsId:=crs4326;
End;

Procedure FreeFeature(F:PFeature);
Var
 I:Integer;
Begin
 If F=Nil Then Exit;
 If F^.Pts<>Nil Then FreeMem(F^.Pts,F^.NPts*SizeOf(TPt));
 If F^.Ends<>Nil Then FreeMem(F^.Ends,F^.NParts*SizeOf(LongInt));
 If F^.Outer<>Nil Then FreeMem(F^.Outer,F^.NParts);
 If F^.Attr<>Nil Then Begin
  For I:=0 to F^.NA-1 do FreeStr(F^.Attr^[I]);
  FreeMem(F^.Attr,F^.NA*SizeOf(PStr));
 End;
 Dispose(F);
End;

Procedure FreeLayerData(Var L:TLayer);
Var
 I:LongInt;
Begin
 If L.Feats<>Nil Then Begin
  For I:=1 to L.NF do FreeFeature(L.Feats^[I]);
  FreeMem(L.Feats,L.Cap*SizeOf(PFeature));
  L.Feats:=Nil;
 End;
 If L.RData<>Nil Then Begin
  FreeMem(L.RData,L.RW*L.RH*SizeOf(Single));
  L.RData:=Nil;
 End;
 L.NF:=0;L.Cap:=0;
End;

Procedure ClearAttrs;
Var
 I:Integer;
Begin
 For I:=1 to MaxFields do AttrV[I]:='';
 AttrMax:=0;
End;

Procedure ResetTmp;
Begin
 TmpN:=0;TmpParts:=0;PartStart:=0;GrpCounter:=0;TmpKind:=gkNone;
 ClearAttrs;
End;

Function FieldIndex(Var L:TLayer;Const Name:String):Integer;
Var
 I:Integer;
 N:String;
Begin
 N:=Copy(Name,1,24);
 For I:=1 to L.NFld do
  If L.Fld[I]=N Then Begin
   FieldIndex:=I;
   Exit;
  End;
 If L.NFld>=MaxFields Then Begin
  FieldIndex:=0;
  Exit;
 End;
 Inc(L.NFld);
 L.Fld[L.NFld]:=N;
 FieldIndex:=L.NFld;
End;

Procedure SetAttr(I:Integer;Const V:String);
Begin
 If(I<1)or(I>MaxFields)Then Exit;
 AttrV[I]:=Copy(FromExternal(V),1,120);
 If I>AttrMax Then AttrMax:=I;
End;

Procedure AddTmpPt(X,Y:Double);
Begin
 If TmpN>=MaxPtsF Then Begin
  Truncated:=True;
  Exit;
 End;
 TmpPts^[TmpN].X:=X;
 TmpPts^[TmpN].Y:=Y;
 Inc(TmpN);
End;

Procedure FinishPart;
Begin
 If TmpN<=PartStart Then Exit;
 If TmpParts>=MaxPartsF Then Exit;
 TmpEnds^[TmpParts]:=TmpN;
 TmpGrp^[TmpParts]:=GrpCounter;
 Inc(TmpParts);
 PartStart:=TmpN;
End;

{ Ajoute l'entite decrite par les tampons a la couche }
Procedure CommitFeature(Var L:TLayer);
Var
 F:PFeature;
 NewCap:LongInt;
 NewF:PFeatArr;
 I:LongInt;
 P:PStrArr;
Begin
 WkYield;
 If L.NF>=MaxFeat Then Begin
  Truncated:=True;
  Exit;
 End;
 If L.NF>=L.Cap Then Begin
  If L.Cap=0 Then NewCap:=256 Else NewCap:=L.Cap*2;
  If NewCap>MaxFeat Then NewCap:=MaxFeat;
  GetMem(NewF,NewCap*SizeOf(PFeature));
  If L.Feats<>Nil Then Begin
   Move(L.Feats^,NewF^,L.NF*SizeOf(PFeature));
   FreeMem(L.Feats,L.Cap*SizeOf(PFeature));
  End;
  L.Feats:=NewF;
  L.Cap:=NewCap;
 End;
 New(F);
 FillChar(F^,SizeOf(F^),0);
 F^.Kind:=TmpKind;
 If TmpParts=0 Then F^.Kind:=gkNone;
 If F^.Kind<>gkNone Then Begin
  F^.NPts:=TmpN;
  F^.NParts:=TmpParts;
  GetMem(F^.Pts,TmpN*SizeOf(TPt));
  Move(TmpPts^,F^.Pts^,TmpN*SizeOf(TPt));
  GetMem(F^.Ends,TmpParts*SizeOf(LongInt));
  Move(TmpEnds^,F^.Ends^,TmpParts*SizeOf(LongInt));
  GetMem(F^.Outer,TmpParts);
  For I:=0 to TmpParts-1 do
   If(I=0)or(TmpGrp^[I]<>TmpGrp^[I-1])Then F^.Outer^[I]:=1
                                       Else F^.Outer^[I]:=0;
  F^.MinX:=1E300;F^.MinY:=1E300;F^.MaxX:=-1E300;F^.MaxY:=-1E300;
  For I:=0 to TmpN-1 do Begin
   If TmpPts^[I].X<F^.MinX Then F^.MinX:=TmpPts^[I].X;
   If TmpPts^[I].X>F^.MaxX Then F^.MaxX:=TmpPts^[I].X;
   If TmpPts^[I].Y<F^.MinY Then F^.MinY:=TmpPts^[I].Y;
   If TmpPts^[I].Y>F^.MaxY Then F^.MaxY:=TmpPts^[I].Y;
  End;
  If L.GType=gkNone Then L.GType:=F^.Kind;
  If L.HasExt Then Begin
   If F^.MinX<L.MinX Then L.MinX:=F^.MinX;
   If F^.MinY<L.MinY Then L.MinY:=F^.MinY;
   If F^.MaxX>L.MaxX Then L.MaxX:=F^.MaxX;
   If F^.MaxY>L.MaxY Then L.MaxY:=F^.MaxY;
  End
   Else
  Begin
   L.MinX:=F^.MinX;L.MinY:=F^.MinY;L.MaxX:=F^.MaxX;L.MaxY:=F^.MaxY;
   L.HasExt:=True;
  End;
 End;
 If AttrMax>0 Then Begin
  F^.NA:=AttrMax;
  GetMem(P,AttrMax*SizeOf(PStr));
  For I:=0 to AttrMax-1 do P^[I]:=NewStr(AttrV[I+1]);
  F^.Attr:=P;
 End;
 Inc(L.NF);
 L.Feats^[L.NF]:=F;
 ResetTmp;
End;

Function FeatAttr(Var L:TLayer;F:PFeature;Idx:Integer):String;
Begin
 If(F=Nil)or(Idx<1)or(Idx>F^.NA)or(F^.Attr=Nil)Then FeatAttr:='' Else
   FeatAttr:=F^.Attr^[Idx-1]^;
End;

{ Guess du SCR d'une couche d'apres l'etendue de ses coordonnees }
Procedure GuessCrs(Var L:TLayer);
Begin
 If L.CRS<>'EPSG:4326' Then Exit;
 If Not L.HasExt Then Exit;
 If(L.MinX<-180.001)or(L.MaxX>180.001)or(L.MinY<-90.001)or(L.MaxY>90.001)Then
   Begin
  L.CRS:='EPSG:3857';
  L.CrsId:=crs3857;
 End;
End;

Procedure SetLayerCrs(Var L:TLayer;Const S:String);
Begin
 L.CRS:=Copy(S,1,24);
 L.CrsId:=CrsIdOf(S);
End;

Procedure RecalcExtent(Var L:TLayer);
Var
 I:LongInt;
 F:PFeature;
Begin
 L.HasExt:=False;
 For I:=1 to L.NF do Begin
  F:=L.Feats^[I];
  If F^.Kind<>gkNone Then
   If L.HasExt Then Begin
    If F^.MinX<L.MinX Then L.MinX:=F^.MinX;
    If F^.MinY<L.MinY Then L.MinY:=F^.MinY;
    If F^.MaxX>L.MaxX Then L.MaxX:=F^.MaxX;
    If F^.MaxY>L.MaxY Then L.MaxY:=F^.MaxY;
   End
    Else
   Begin
    L.MinX:=F^.MinX;L.MinY:=F^.MinY;L.MaxX:=F^.MaxX;L.MaxY:=F^.MaxY;
    L.HasExt:=True;
   End;
 End;
End;

{ ------------------------------------------------------------------ }
{ Lecture tamponnee (JSON, grilles ASCII)                             }
{ ------------------------------------------------------------------ }

Function OpenStream(Const FN:String):Boolean;
Begin
 If Not FileExist(FN)Then Begin
  OpenStream:=False;
  Exit;
 End;
 Assign(JF,FN);
 {$I-}Reset(JF,1);{$I+}
 If IOResult<>0 Then Begin
  OpenStream:=False;
  Exit;
 End;
 JP:=0;JN:=0;JEof:=False;
 OpenStream:=True;
End;

Procedure CloseStream;
Begin
 Close(JF);
End;

Function JPeek:Char;
Begin
 If JP>=JN Then Begin
  If JEof Then Begin
   JPeek:=#0;
   Exit;
  End;
  JN:=0;
  {$I-}BlockRead(JF,JBuf,SizeOf(JBuf),JN);{$I+}
  If IOResult<>0 Then JN:=0;
  JP:=0;
  WkYield;
  If JN<=0 Then Begin
   JEof:=True;
   JN:=0;
   JPeek:=#0;
   Exit;
  End;
 End;
 JPeek:=JBuf[JP];
End;

Procedure JAdv;
Begin
 If JP<JN Then Inc(JP);
End;

Procedure JSkipWs;
Begin
 While(JPeek in[' ',#9,#10,#13])and Not JEof do JAdv;
End;

Function HexVal(C:Char):Integer;
Begin
 Case C of
  '0'..'9':HexVal:=Ord(C)-48;
  'a'..'f':HexVal:=Ord(C)-87;
  'A'..'F':HexVal:=Ord(C)-55;
  Else HexVal:=0;
 End;
End;

{ Lit une chaine JSON (le guillemet ouvrant est le caractere courant) }
Procedure JStr(Var S:String);
Var
 C,E:Char;
 I,Code:Integer;
Begin
 S:='';
 JAdv;
 While True do Begin
  C:=JPeek;
  If JEof Then Exit;
  JAdv;
  If C='"' Then Exit;
  If C='\' Then Begin
   E:=JPeek;
   JAdv;
   Case E of
    'n','r','t':C:=' ';
    'b','f':C:=' ';
    'u':Begin
     Code:=0;
     For I:=1 to 4 do Begin
      Code:=Code*16+HexVal(JPeek);
      JAdv;
     End;
     If Code<256 Then C:=Chr(Code) Else C:='?';
    End;
    Else C:=E;
   End;
  End;
  If Length(S)<255 Then S:=S+C;
 End;
End;

{ Lit un jeton brut (nombre, true, false, null) }
Procedure JToken(Var S:String);
Var
 C:Char;
Begin
 S:='';
 While True do Begin
  C:=JPeek;
  If JEof or(C in[',',']','}',' ',#9,#10,#13])Then Exit;
  If Length(S)<255 Then S:=S+C;
  JAdv;
 End;
End;

Procedure JSkip;
Var
 Depth:Integer;
 C:Char;
 Dummy:String;
Begin
 JSkipWs;
 C:=JPeek;
 If C='"' Then Begin
  JStr(Dummy);
  Exit;
 End;
 If(C='{')or(C='[')Then Begin
  Depth:=0;
  While Not JEof do Begin
   C:=JPeek;
   If C='"' Then JStr(Dummy) Else Begin
    JAdv;
    If(C='{')or(C='[')Then Inc(Depth);
    If(C='}')or(C=']')Then Begin
     Dec(Depth);
     If Depth=0 Then Exit;
    End;
   End;
  End;
  Exit;
 End;
 JToken(Dummy);
End;

Function JIsNumStart(C:Char):Boolean;
Begin
 JIsNumStart:=C in['0'..'9','-','+','.'];
End;

{ Element suivant d'un conteneur JSON : True si le curseur est sur un element,
  False a la fermeture (le caractere de fermeture est consomme) }
Function JNext(Close:Char):Boolean;
Var
 C:Char;
Begin
 JNext:=False;
 While Not JEof do Begin
  JSkipWs;
  C:=JPeek;
  If C=Close Then Begin
   JAdv;
   Exit;
  End;
  If C=',' Then JAdv Else Begin
   JNext:=True;
   Exit;
  End;
 End;
End;

{ Lit une cle d'objet et le ':' qui la suit }
Procedure JKey(Var Key:String);
Begin
 JStr(Key);
 JSkipWs;
 If JPeek=':' Then JAdv;
 JSkipWs;
End;

{ Lit un tableau de coordonnees ; retourne la profondeur (1=position) }
Function JCoords:Integer;
Var
 Depth,Sub,Cnt:Integer;
 X,Y,V:Double;
 S:String;
Begin
 JAdv;
 JSkipWs;
 Depth:=0;
 If JIsNumStart(JPeek)Then Begin
  Cnt:=0;
  X:=0;Y:=0;
  While JNext(']')do Begin
   JToken(S);
   If S='' Then JAdv Else Begin
    If Not StrToReal(S,V)Then V:=0;
    Inc(Cnt);
    If Cnt=1 Then X:=V Else If Cnt=2 Then Y:=V;
   End;
  End;
  If Cnt>=2 Then AddTmpPt(X,Y);
  JCoords:=1;
  Exit;
 End;
 While JNext(']')do Begin
  If JPeek='[' Then Begin
   Sub:=JCoords;
   If Sub+1>Depth Then Depth:=Sub+1;
   If Sub=2 Then FinishPart;
  End
   Else JSkip;
 End;
 If Depth=3 Then Inc(GrpCounter);
 JCoords:=Depth;
End;

Function KindOfType(Const T:String):Byte;
Begin
 KindOfType:=gkNone;
 If Pos('point',T)>0 Then KindOfType:=gkPoint Else
 If Pos('linestring',T)>0 Then KindOfType:=gkLine Else
 If Pos('polygon',T)>0 Then KindOfType:=gkPoly;
End;

Procedure JParseGeometry;
Var
 Key,T:String;
 K:Byte;
 Sub:Integer;
Begin
 JSkipWs;
 If JPeek<>'{' Then Begin
  JSkip;
  Exit;
 End;
 JAdv;
 T:='';
 While JNext('}')do Begin
  If JPeek='"' Then Begin
   JKey(Key);
   If Key='type' Then Begin
    If JPeek='"' Then JStr(T) Else JSkip;
    T:=StrLow(T);
   End
    Else
   If(Key='coordinates')and(JPeek='[')Then Begin
    Sub:=JCoords;
    If(Sub=1)or(Sub=2)Then FinishPart;
   End
    Else
   If(Key='geometries')and(JPeek='[')Then Begin
    JAdv;
    While JNext(']')do JParseGeometry;
   End
    Else JSkip;
  End
   Else JAdv;
 End;
 K:=KindOfType(T);
 If K>TmpKind Then TmpKind:=K;
End;

Procedure JParseProps(Var L:TLayer);
Var
 Key,V:String;
 C:Char;
 Idx:Integer;
Begin
 JSkipWs;
 If JPeek<>'{' Then Begin
  JSkip;
  Exit;
 End;
 JAdv;
 While JNext('}')do Begin
  If JPeek='"' Then Begin
   JKey(Key);
   C:=JPeek;
   If C='"' Then JStr(V) Else
   If(C='{')or(C='[')Then Begin
    JSkip;
    V:='';
   End
    Else
   Begin
    JToken(V);
    If V='null' Then V:='';
   End;
   Idx:=FieldIndex(L,Key);
   If Idx>0 Then SetAttr(Idx,V);
  End
   Else JAdv;
 End;
End;

Procedure JParseCrs;
Var
 Key:String;
Begin
 JSkipWs;
 If JPeek<>'{' Then Begin
  JSkip;
  Exit;
 End;
 JAdv;
 While JNext('}')do Begin
  If JPeek='"' Then Begin
   JKey(Key);
   If JPeek='{' Then JParseCrs Else
   If(JPeek='"')and(Key='name')Then JStr(JCrsName)
                               Else JSkip;
  End
   Else JAdv;
 End;
End;

Procedure JParseFeature(Var L:TLayer;IsRoot:Boolean);
Var
 Key,T:String;
 Sub:Integer;
Begin
 JSkipWs;
 If JPeek<>'{' Then Begin
  JSkip;
  Exit;
 End;
 JAdv;
 T:='';
 While JNext('}')do Begin
  If JPeek='"' Then Begin
   JKey(Key);
   If Key='type' Then Begin
    If JPeek='"' Then JStr(T) Else JSkip;
   End
    Else
   If Key='properties' Then JParseProps(L) Else
   If Key='geometry' Then JParseGeometry Else
   If Key='crs' Then JParseCrs Else
   If(Key='coordinates')and(JPeek='[')Then Begin
    Sub:=JCoords;
    If(Sub=1)or(Sub=2)Then FinishPart;
   End
    Else
   If(Key='geometries')and(JPeek='[')Then Begin
    JAdv;
    While JNext(']')do JParseGeometry;
   End
    Else
   If(Key='features')and(JPeek='[')Then Begin
    JAdv;
    While JNext(']')do Begin
     ResetTmp;
     JParseFeature(L,False);
    End;
   End
    Else JSkip;
  End
   Else JAdv;
 End;
 If TmpKind=gkNone Then TmpKind:=KindOfType(StrLow(T));
 If Not IsRoot Then CommitFeature(L) Else
 If StrLow(T)<>'featurecollection' Then CommitFeature(L);
End;

Function EpsgFromName(Const S:String):String;
Var
 I:Integer;
 Num:String;
Begin
 EpsgFromName:='';
 If Pos('CRS84',StrUp(S))>0 Then Begin
  EpsgFromName:='EPSG:4326';
  Exit;
 End;
 If Pos('EPSG',StrUp(S))=0 Then Exit;
 Num:='';
 I:=Length(S);
 While(I>0)and(S[I] in['0'..'9'])do Begin
  Num:=S[I]+Num;
  Dec(I);
 End;
 If Num<>'' Then EpsgFromName:='EPSG:'+Num;
End;

Function AllocTmp:Boolean;
Begin
 If TmpPts=Nil Then Begin
  GetMem(TmpPts,(MaxPtsF+1)*SizeOf(TPt));
  GetMem(TmpEnds,(MaxPartsF+1)*SizeOf(LongInt));
  GetMem(TmpGrp,(MaxPartsF+1)*SizeOf(LongInt));
 End;
 AllocTmp:=TmpPts<>Nil;
End;

Function LoadGeoJSON(Var L:TLayer;Const FN:String):Boolean;
Var
 E:String;
Begin
 LoadGeoJSON:=False;
 If Not AllocTmp Then Begin
  LoadErr:='M'#130'moire insuffisante';
  Exit;
 End;
 If Not OpenStream(FN)Then Begin
  LoadErr:='Impossible d''ouvrir '+FN;
  Exit;
 End;
 ResetTmp;
 JCrsName:='';
 Truncated:=False;
 JSkipWs;
 If JPeek=#$EF Then Begin
  JAdv;JAdv;JAdv;
  JSkipWs;
 End;
 If JPeek<>'{' Then Begin
  CloseStream;
  LoadErr:='Ce fichier n''est pas du GeoJSON : '+FN;
  Exit;
 End;
 JParseFeature(L,True);
 CloseStream;
 If JCrsName<>'' Then Begin
  E:=EpsgFromName(JCrsName);
  If E<>'' Then SetLayerCrs(L,E);
 End;
 If JCrsName='' Then GuessCrs(L);
 If L.NF=0 Then Begin
  LoadErr:='Aucune entit'#130' dans '+FN;
  Exit;
 End;
 LoadGeoJSON:=True;
End;
{ ------------------------------------------------------------------ }
{ Shapefile                                                           }
{ ------------------------------------------------------------------ }

Const
 SBufMax=2000000;

Type
 TByteBuf=Array[0..SBufMax]of Byte;
 PByteBuf=^TByteBuf;

Var
 SBuf:PByteBuf;

Function RdL(Off:LongInt):LongInt;
Var
 V:LongInt;
Begin
 Move(SBuf^[Off],V,4);
 RdL:=V;
End;

Function RdD(Off:LongInt):Double;
Var
 V:Double;
Begin
 Move(SBuf^[Off],V,8);
 RdD:=V;
End;

Function DetectPrj(Const S:String):String;
Var
 U,Name:String;
 I,J,P:Integer;
 Num:String;
Begin
 U:=StrUp(S);
 DetectPrj:='';
 If S='' Then Exit;
 If(Pos('WEB_MERCATOR',U)>0)or(Pos('PSEUDO-MERCATOR',
   U)>0)or(Pos('"EPSG","3857"',U)>0)Then Begin
  DetectPrj:='EPSG:3857';
  Exit;
 End;
 If Copy(U,1,6)='GEOGCS' Then Begin
  DetectPrj:='EPSG:4326';
  Exit;
 End;
 If Copy(U,1,6)='PROJCS' Then Begin
  P:=0;
  For I:=1 to Length(U)-18 do
   If Copy(U,I,18)='AUTHORITY["EPSG","' Then P:=I+18;
  If P>0 Then Begin
   Num:='';
   J:=P;
   While(J<=Length(U))and(U[J] in['0'..'9'])do Begin
    Num:=Num+U[J];
    Inc(J);
   End;
   If Num<>'' Then Begin
    DetectPrj:='EPSG:'+Num;
    Exit;
   End;
  End;
  Name:='';
  I:=Pos('"',S);
  If I>0 Then Begin
   J:=I+1;
   While(J<=Length(S))and(S[J]<>'"')do Begin
    Name:=Name+S[J];
    Inc(J);
   End;
  End;
  DetectPrj:='USER:'+Copy(Name,1,18);
 End;
End;

Procedure ApplyPrj(Var L:TLayer;Const FN:String);
Var
 S:String;
Begin
 S:=DetectPrj(ReadFirstLine(ChangeExt(FN,'.prj')));
 If S='' Then S:=DetectPrj(ReadFirstLine(ChangeExt(FN,'.PRJ')));
 If S<>'' Then SetLayerCrs(L,S) Else GuessCrs(L);
End;

Function ShpRingArea(Start,Stop:LongInt):Double;
Var
 I:LongInt;
 A:Double;
Begin
 A:=0;
 For I:=Start to Stop-1 do Begin
  If I=Stop-1 Then
   A:=A+(TmpPts^[I].X*TmpPts^[Start].Y-TmpPts^[Start].X*TmpPts^[I].Y)
  Else
   A:=A+(TmpPts^[I].X*TmpPts^[I+1].Y-TmpPts^[I+1].X*TmpPts^[I].Y);
 End;
 ShpRingArea:=A/2;
End;

Function LoadShapefile(Var L:TLayer;Const FN:String):Boolean;
Var
 SF,DF:File;
 Hdr:Array[0..99]of Byte;
 RH:Array[0..7]of Byte;
 ShpType,Typ,NP,NPt,I,J,Cnt:LongInt;
 ContLen,Got:LongInt;
 HasDbf:Boolean;
 DbfRecs,DbfHdrLen,DbfRecLen,NDf:LongInt;
 DbfOff,DbfLen:Array[1..MaxFields]of LongInt;
 DbfIdx:Array[1..MaxFields]of Integer;
 DH:Array[0..31]of Byte;
 DRec:Array[0..4095]of Byte;
 Fld:String;
 Rn:LongInt;
 PStart,PEnd,Part:LongInt;
 Ar:Double;
 Dbfn:String;
 Ok:Boolean;
 K:Integer;
Begin
 LoadShapefile:=False;
 If Not AllocTmp Then Begin
  LoadErr:='M'#130'moire insuffisante';
  Exit;
 End;
 If Not FileExist(FN)Then Begin
  LoadErr:='Impossible d''ouvrir '+FN;
  Exit;
 End;
 Assign(SF,FN);
 {$I-}Reset(SF,1);{$I+}
 If IOResult<>0 Then Begin
  LoadErr:='Impossible d''ouvrir '+FN;
  Exit;
 End;
 {$I-}BlockRead(SF,Hdr,100,Got);{$I+}
 If(IOResult<>0)or(Got<100)Then Begin
  Close(SF);
  LoadErr:='Fichier .shp invalide';
  Exit;
 End;
 Move(Hdr[32],ShpType,4);
 If SBuf=Nil Then GetMem(SBuf,SBufMax+1);
 If SBuf=Nil Then Begin
  Close(SF);
  LoadErr:='M'#130'moire insuffisante';
  Exit;
 End;
 { Table dBASE }
 HasDbf:=False;
 NDf:=0;
 Dbfn:=ChangeExt(FN,'.dbf');
 If Not FileExist(Dbfn)Then Dbfn:=ChangeExt(FN,'.DBF');
 If FileExist(Dbfn)Then Begin
  Assign(DF,Dbfn);
  {$I-}Reset(DF,1);{$I+}
  If IOResult=0 Then Begin
   BlockRead(DF,DH,32,Got);
   If Got=32 Then Begin
    Move(DH[4],DbfRecs,4);
    DbfHdrLen:=DH[8]+DH[9]*256;
    DbfRecLen:=DH[10]+DH[11]*256;
    If(DbfRecLen>0)and(DbfRecLen<4090)Then Begin
     HasDbf:=True;
     Cnt:=1;
     While(Cnt*32<DbfHdrLen-1)and(NDf<MaxFields)do Begin
      BlockRead(DF,DH,32,Got);
      If(Got<32)or(DH[0]=$0D)Then Cnt:=DbfHdrLen
      Else Begin
       Inc(NDf);
       Fld:='';
       For I:=0 to 10 do If DH[I]<>0 Then Fld:=Fld+Chr(DH[I]);
       DbfLen[NDf]:=DH[16];
       If NDf=1 Then DbfOff[NDf]:=1 Else DbfOff[NDf]:=DbfOff[NDf-1]+
         DbfLen[NDf-1];
       DbfIdx[NDf]:=FieldIndex(L,Fld);
       Inc(Cnt);
      End;
     End;
     Seek(DF,DbfHdrLen);
    End;
   End;
   If Not HasDbf Then Close(DF);
  End;
 End;
 ResetTmp;
 Truncated:=False;
 Rn:=0;
 Ok:=True;
 While Ok and Not Eof(SF)do Begin
  {$I-}BlockRead(SF,RH,8,Got);{$I+}
  If(IOResult<>0)or(Got<8)Then Ok:=False Else Begin
   ContLen:=(LongInt(RH[4])*16777216+LongInt(RH[5])*65536+LongInt(RH[6])*256+
     RH[7])*2;
   Inc(Rn);
   ResetTmp;
   If(ContLen<4)or(ContLen>SBufMax)Then Begin
    { Enregistrement trop gros : on saute son contenu }
    If ContLen>=0 Then Seek(SF,FilePos(SF)+ContLen);
    TmpKind:=gkNone;
    Typ:=0;
    ContLen:=0;
   End
    Else
   Begin
    BlockRead(SF,SBuf^,ContLen,Got);
    If Got<ContLen Then Ok:=False;
    Typ:=RdL(0);
   End;
   If Ok Then Begin
    TmpKind:=gkNone;
    If ContLen>=4 Then Begin
     Case Typ of
      1,11,21:Begin
       If ContLen>=20 Then Begin
        AddTmpPt(RdD(4),RdD(12));
        FinishPart;
        TmpKind:=gkPoint;
       End;
      End;
      8,18,28:Begin
       If ContLen>=40 Then Begin
        NPt:=RdL(36);
        For I:=0 to NPt-1 do
         If 40+I*16+16<=ContLen Then AddTmpPt(RdD(40+I*16),RdD(48+I*16));
        FinishPart;
        TmpKind:=gkPoint;
       End;
      End;
      3,13,23,5,15,25:Begin
       If ContLen>=44 Then Begin
        NP:=RdL(36);
        NPt:=RdL(40);
        If(NP>0)and(NP<=MaxPartsF)and(NPt>0)and(44+NP*4+NPt*16<=ContLen)Then
          Begin
         For I:=0 to NPt-1 do
          AddTmpPt(RdD(44+NP*4+I*16),RdD(52+NP*4+I*16));
         For Part:=0 to NP-1 do Begin
          PStart:=RdL(44+Part*4);
          If Part=NP-1 Then PEnd:=NPt Else PEnd:=RdL(44+(Part+1)*4);
          If PEnd>TmpN Then PEnd:=TmpN;
          If PEnd>PStart Then Begin
           If Typ in[5,15,25]Then Begin
            Ar:=ShpRingArea(PStart,PEnd);
            If(Ar<=0)or(Part=0)Then Inc(GrpCounter);
           End
            Else Inc(GrpCounter);
           TmpEnds^[TmpParts]:=PEnd;
           TmpGrp^[TmpParts]:=GrpCounter;
           Inc(TmpParts);
          End;
         End;
         If Typ in[5,15,25]Then TmpKind:=gkPoly Else TmpKind:=gkLine;
        End;
       End;
      End;
     End;
    End;
    { Attributs }
    If HasDbf and(Rn<=DbfRecs)Then Begin
     BlockRead(DF,DRec,DbfRecLen,Got);
     If Got=DbfRecLen Then
      For K:=1 to NDf do Begin
       Fld:='';
       For J:=0 to DbfLen[K]-1 do
        If Length(Fld)<120 Then Fld:=Fld+Chr(DRec[DbfOff[K]+J]);
       SetAttr(DbfIdx[K],Trim(Fld));
      End;
    End;
    CommitFeature(L);
   End;
  End;
 End;
 Close(SF);
 If HasDbf Then Close(DF);
 ApplyPrj(L,FN);
 If L.NF=0 Then Begin
  LoadErr:='Aucune entit'#130' dans '+FN;
  Exit;
 End;
 LoadShapefile:=True;
End;

{ ------------------------------------------------------------------ }
{ WKT (lecture incrementale) et coordonnees texte                     }
{ ------------------------------------------------------------------ }

Var
 WType:String;
 WDepth,WKind,WPoly,WCnt:Integer;
 WNum:String;
 WCur:Array[1..4]of Double;
 WInWord:Boolean;

Procedure WktBegin;
Begin
 TmpN:=0;TmpParts:=0;PartStart:=0;GrpCounter:=0;TmpKind:=gkNone;
 WType:='';WDepth:=0;WKind:=gkNone;WPoly:=0;WCnt:=0;WNum:='';WInWord:=True;
End;

Procedure WktFlushNum;
Var
 V:Double;
Begin
 If WNum<>'' Then Begin
  If Not StrToReal(WNum,V)Then V:=0;
  Inc(WCnt);
  If WCnt<=4 Then WCur[WCnt]:=V;
  WNum:='';
 End;
End;

Procedure WktEndPos;
Begin
 WktFlushNum;
 If WCnt>=2 Then AddTmpPt(WCur[1],WCur[2]);
 WCnt:=0;
End;

Procedure WktFeed(C:Char);
Var
 U:String;
Begin
 If WInWord Then Begin
  If C='(' Then Begin
   U:=StrUp(WType);
   WKind:=gkNone;
   If Pos('POINT',U)>0 Then WKind:=gkPoint Else
   If Pos('LINESTRING',U)>0 Then WKind:=gkLine Else
   If Pos('POLYGON',U)>0 Then WKind:=gkPoly;
   If Pos('MULTIPOLYGON',U)>0 Then WPoly:=1 Else WPoly:=0;
   WInWord:=False;
   WDepth:=1;
  End
   Else
  If C in['A'..'Z','a'..'z']Then WType:=WType+C;
  Exit;
 End;
 Case C of
  '(':Inc(WDepth);
  ')':Begin
   WktEndPos;
   FinishPart;
   Dec(WDepth);
   If(WKind=gkPoly)and(WDepth=WPoly)Then Inc(GrpCounter);
  End;
  ',':WktEndPos;
  ' ',#9,#10,#13:WktFlushNum;
  Else If C in['0'..'9','+','-','.','e','E']Then WNum:=WNum+C;
 End;
End;

Procedure WktEnd;
Begin
 WktEndPos;
 FinishPart;
 TmpKind:=WKind;
End;

{ Nombre decimal ou degres-minutes-secondes (50d12'N, 66d22'W...) }
Function ParseCoord(Const S:String;Var V:Double):Boolean;
Var
 I,N:Integer;
 Num:String;
 Parts:Array[1..3]of Double;
 T:Double;
 Neg:Boolean;
 C:Char;
 Dec:Boolean;
Begin
 ParseCoord:=False;
 If StrToReal(S,V)Then Begin
  ParseCoord:=True;
  Exit;
 End;
 N:=0;Num:='';Neg:=False;Dec:=False;
 For I:=1 to Length(S)+1 do Begin
  If I<=Length(S)Then C:=S[I] Else C:=' ';
  If C in['0'..'9']Then Num:=Num+C Else
  If(C='.')or(C=',')Then Begin
   If Num<>'' Then Num:=Num+'.';
   Dec:=True;
  End
   Else
  Begin
   If Num<>'' Then Begin
    If Num[Length(Num)]='.' Then Delete(Num,Length(Num),1);
    If(N<3)and StrToReal(Num,T)Then Begin
     Inc(N);
     Parts[N]:=T;
    End;
    Num:='';
   End;
   If(C in['S','s','W','w','O','o'])Then Neg:=True;
   If C='-' Then Neg:=True;
  End;
 End;
 If Dec Then;
 If N=0 Then Exit;
 T:=Parts[1];
 If N>=2 Then T:=T+Parts[2]/60;
 If N>=3 Then T:=T+Parts[3]/3600;
 If Neg Then T:=-T;
 V:=T;
 ParseCoord:=True;
End;

{ ------------------------------------------------------------------ }
{ CSV                                                                 }
{ ------------------------------------------------------------------ }

Function ColIs(Const Name:String;Const List:String):Boolean;
Begin
 ColIs:=Pos(','+StrLow(Trim(Name))+',',','+List+',')>0;
End;

{ Lit un champ ; RowEnd est vrai si une fin de ligne (ou de fichier) a ete lue }
Procedure CsvField(Var S:String;Delim:Char;Var RowEnd:Boolean);
Var
 C:Char;
 InQ,Fin:Boolean;
Begin
 S:='';
 RowEnd:=False;
 InQ:=False;
 Fin:=False;
 If JPeek='"' Then Begin
  JAdv;
  InQ:=True;
  While InQ and Not JEof do Begin
   C:=JPeek;
   If Not JEof Then Begin
    JAdv;
    If C='"' Then Begin
     If JPeek='"' Then Begin
      JAdv;
      If Length(S)<255 Then S:=S+'"';
     End
      Else InQ:=False;
    End
     Else If Length(S)<255 Then S:=S+C;
   End;
  End;
 End;
 While Not Fin do Begin
  C:=JPeek;
  If JEof Then Begin
   RowEnd:=True;
   Fin:=True;
  End
   Else
  If C=Delim Then Begin
   JAdv;
   Fin:=True;
  End
   Else
  If(C=#13)or(C=#10)Then Begin
   JAdv;
   If(C=#13)and(JPeek=#10)Then JAdv;
   RowEnd:=True;
   Fin:=True;
  End
   Else
  Begin
   JAdv;
   If Length(S)<255 Then S:=S+C;
  End;
 End;
End;

{ Champ contenant du WKT : analyse directement dans le flux (longueur
  illimitee) }
Procedure CsvWktField(Delim:Char;Var RowEnd:Boolean);
Var
 C:Char;
 Q,Fin:Boolean;
Begin
 WktBegin;
 RowEnd:=False;
 Fin:=False;
 Q:=False;
 If JPeek='"' Then Begin
  JAdv;
  Q:=True;
 End;
 While Not Fin do Begin
  C:=JPeek;
  If JEof Then Begin
   RowEnd:=True;
   Fin:=True;
  End
   Else
  If Q and(C='"')Then Begin
   JAdv;
   If JPeek='"' Then Begin
    JAdv;
    WktFeed('"');
   End
    Else Q:=False;
  End
   Else
  If Not Q and(C=Delim)Then Begin
   JAdv;
   Fin:=True;
  End
   Else
  If Not Q and((C=#13)or(C=#10))Then Begin
   JAdv;
   If(C=#13)and(JPeek=#10)Then JAdv;
   RowEnd:=True;
   Fin:=True;
  End
   Else
  Begin
   JAdv;
   WktFeed(C);
  End;
 End;
 WktEnd;
End;

Function LoadCSV(Var L:TLayer;Const FN:String):Boolean;
Var
 C:Char;
 Delim:Char;
 Cnt:Array[1..4]of Integer;
 I,Col,NC,XCol,YCol,WCol,Best:Integer;
 Names:Array[1..MaxFields]of String[24];
 FIdx:Array[1..MaxFields]of Integer;
 S,XS,YS,Nm:String;
 RowEnd,Blank:Boolean;
 X,Y:Double;
Const
 Delims:Array[1..4]of Char=(',',';',#9,'|');
Begin
 LoadCSV:=False;
 If Not AllocTmp Then Begin
  LoadErr:='M'#130'moire insuffisante';
  Exit;
 End;
 If Not OpenStream(FN)Then Begin
  LoadErr:='Impossible d''ouvrir '+FN;
  Exit;
 End;
 { Choix du separateur d'apres la ligne d'en-tete }
 For I:=1 to 4 do Cnt[I]:=0;
 C:=JPeek;
 While Not JEof and(C<>#10)and(C<>#13)do Begin
  For I:=1 to 4 do If C=Delims[I]Then Inc(Cnt[I]);
  JAdv;
  C:=JPeek;
 End;
 CloseStream;
 Best:=1;
 For I:=2 to 4 do If Cnt[I]>Cnt[Best]Then Best:=I;
 Delim:=Delims[Best];
 OpenStream(FN);
 If JPeek=#$EF Then Begin
  JAdv;JAdv;JAdv;
 End;
 NC:=0;
 RowEnd:=False;
 While Not RowEnd do Begin
  CsvField(S,Delim,RowEnd);
  If NC<MaxFields Then Begin
   Inc(NC);
   Nm:=Trim(S);
   If Nm='' Then Nm:='field_'+IntStr(NC);
   Names[NC]:=Nm;
   FIdx[NC]:=FieldIndex(L,Names[NC]);
  End;
 End;
 XCol:=0;YCol:=0;WCol:=0;
 For I:=1 to NC do Begin
  If(XCol=0)and ColIs(Names[I],
    'x,lon,long,longitude,lng,lon_dd,easting,xcoord')Then XCol:=I;
  If(YCol=0)and ColIs(Names[I],'y,lat,latitude,lat_dd,northing,ycoord')Then
    YCol:=I;
  If(WCol=0)and ColIs(Names[I],'wkt,geom,geometry,the_geom,wkt_geom')Then
    WCol:=I;
 End;
 If(XCol=0)or(YCol=0)Then Begin
  XCol:=0;YCol:=0;
 End;
 ResetTmp;
 Truncated:=False;
 C:=JPeek;
 While Not JEof do Begin
  ResetTmp;
  XS:='';YS:='';
  Col:=0;
  RowEnd:=False;
  Blank:=False;
  Repeat
   Inc(Col);
   If Col=WCol Then CsvWktField(Delim,RowEnd) Else Begin
    CsvField(S,Delim,RowEnd);
    If(Col=1)and RowEnd and(S='')Then Blank:=True;
    If Col<=NC Then SetAttr(FIdx[Col],S);
    If Col=XCol Then XS:=S;
    If Col=YCol Then YS:=S;
   End;
  Until RowEnd;
  If Not Blank Then Begin
   If(WCol=0)and(XCol>0)Then
    If ParseCoord(XS,X)and ParseCoord(YS,Y)Then Begin
     AddTmpPt(X,Y);
     FinishPart;
     TmpKind:=gkPoint;
    End;
   CommitFeature(L);
  End;
  C:=JPeek;
 End;
 CloseStream;
 GuessCrs(L);
 If L.NF=0 Then Begin
  LoadErr:='Aucune ligne de donn'#130'es dans '+FN;
  Exit;
 End;
 LoadCSV:=True;
End;

{ ------------------------------------------------------------------ }
{ Grille ESRI ASCII                                                   }
{ ------------------------------------------------------------------ }

Function AscToken(Var S:String):Boolean;
Var
 C:Char;
Begin
 S:='';
 JSkipWs;
 C:=JPeek;
 While Not JEof and Not(C in[' ',#9,#10,#13])do Begin
  If Length(S)<40 Then S:=S+C;
  JAdv;
  C:=JPeek;
 End;
 AscToken:=S<>'';
End;

Function LoadASC(Var L:TLayer;Const FN:String):Boolean;
Var
 S,Key:String;
 NC,NR,Sx,R,Cc,RWo,RHo:LongInt;
 XLL,YLL,Cell,NoData,V:Double;
 XCenter,YCenter,Pend,HaveCell:Boolean;
 Idx:LongInt;
 First:Boolean;
 NVals:LongInt;
Begin
 LoadASC:=False;
 If Not OpenStream(FN)Then Begin
  LoadErr:='Impossible d''ouvrir '+FN;
  Exit;
 End;
 NC:=0;NR:=0;XLL:=0;YLL:=0;Cell:=1;NoData:=-9999;
 XCenter:=False;YCenter:=False;Pend:=False;HaveCell:=False;NVals:=0;
 While Not Pend and AscToken(Key)do Begin
  Key:=StrLow(Key);
  If Key='ncols' Then Begin AscToken(S);StrToLong(S,NC);End Else
  If Key='nrows' Then Begin AscToken(S);StrToLong(S,NR);End Else
  If Key='xllcorner' Then Begin AscToken(S);StrToReal(S,XLL);End Else
  If Key='xllcenter' Then Begin AscToken(S);StrToReal(S,XLL);XCenter:=True;
    End Else
  If Key='yllcorner' Then Begin AscToken(S);StrToReal(S,YLL);End Else
  If Key='yllcenter' Then Begin AscToken(S);StrToReal(S,YLL);YCenter:=True;
    End Else
  If Key='cellsize' Then Begin AscToken(S);StrToReal(S,Cell);HaveCell:=True;
    End Else
  If Key='nodata_value' Then Begin AscToken(S);StrToReal(S,NoData);End
  Else Pend:=True;
 End;
 If(NC<=0)or(NR<=0)or(Cell<=0)or Not HaveCell or Not Pend Then Begin
  CloseStream;
  LoadErr:='En-t'#136'te de grille ASCII invalide : '+FN;
  Exit;
 End;
 If XCenter Then XLL:=XLL-Cell/2;
 If YCenter Then YLL:=YLL-Cell/2;
 Sx:=1;
 While((NC+Sx-1)div Sx)*((NR+Sx-1)div Sx)>MaxRaster do Inc(Sx);
 RWo:=(NC+Sx-1)div Sx;
 RHo:=(NR+Sx-1)div Sx;
 GetMem(L.RData,RWo*RHo*SizeOf(Single));
 If L.RData=Nil Then Begin
  CloseStream;
  LoadErr:='M'#130'moire insuffisante';
  Exit;
 End;
 L.RW:=RWo;L.RH:=RHo;
 For Idx:=0 to RWo*RHo-1 do L.RData^[Idx]:=-1E30;
 L.RMin:=1E300;L.RMax:=-1E300;
 First:=True;
 For R:=0 to NR-1 do
  For Cc:=0 to NC-1 do Begin
   If First and Pend Then Begin
    S:=Key;
    First:=False;
   End
    Else
   Begin
    First:=False;
    If Not AscToken(S)Then S:='';
   End;
   If S<>'' Then Inc(NVals);
   If(R mod Sx=0)and(Cc mod Sx=0)Then Begin
    If StrToReal(S,V)Then Begin
     Idx:=(R div Sx)*RWo+(Cc div Sx);
     If Abs(V-NoData)>1E-9 Then Begin
      L.RData^[Idx]:=V;
      If V<L.RMin Then L.RMin:=V;
      If V>L.RMax Then L.RMax:=V;
     End;
    End;
   End;
  End;
 CloseStream;
 If NVals<NC*NR Then Begin
  FreeMem(L.RData,RWo*RHo*SizeOf(Single));
  L.RData:=Nil;
  L.RW:=0;L.RH:=0;
  LoadErr:='Grille ASCII incomplete : '+FN;
  Exit;
 End;
 If L.RMin>L.RMax Then Begin
  L.RMin:=0;L.RMax:=1;
 End;
 L.Kind:=lkRaster;
 L.RX0:=XLL;
 L.RY0:=YLL+NR*Cell;
 L.RCell:=Cell*Sx;
 L.RNoData:=-1E30;
 L.MinX:=XLL;L.MinY:=YLL;L.MaxX:=XLL+NC*Cell;L.MaxY:=YLL+NR*Cell;
 L.HasExt:=True;
 ApplyPrj(L,FN);
 LoadASC:=True;
End;

{ ------------------------------------------------------------------ }
{ Ajout et suppression de couches                                     }
{ ------------------------------------------------------------------ }

Procedure PickLabelField(Var L:TLayer);
Var
 I:Integer;
 N:String;
Begin
 L.LblFld:=0;
 For I:=1 to L.NFld do Begin
  N:=StrLow(L.Fld[I]);
  If(N='name')or(N='nom')or(N='label')or(N='title')or(N='nam')Then Begin
   L.LblFld:=I;
   Exit;
  End;
 End;
 If L.NFld>0 Then L.LblFld:=1;
End;

Function ExtIsVector(Const E:String):Boolean;
Begin
 ExtIsVector:=(E='.geojson')or(E='.json')or(E='.gjs')or(E='.shp')or(E='.csv')
   or(E='.txt')or(E='.tsv');
End;

{ Le fichier commence-t-il par une accolade (GeoJSON) ? }
Function SniffJson(Const FN:String):Boolean;
Var
 S:String;
 I:Integer;
Begin
 S:=ReadFirstLine(FN);
 I:=1;
 While(I<=Length(S))and(S[I] in[' ',#9,#239,#187,#191])do Inc(I);
 SniffJson:=(I<=Length(S))and(S[I]='{');
End;

Function AddLayerFromFile(Const FN,LName:String):Integer;
Var
 I:Integer;
 E:String;
 Ok:Boolean;
Begin
 AddLayerFromFile:=0;
 LoadErr:='';
 If NLay>=MaxLayers Then Begin
  LoadErr:='Trop de couches (maximum '+IntStr(MaxLayers)+')';
  Exit;
 End;
 If Not FileExist(FN)Then Begin
  LoadErr:='Fichier introuvable : '+FN;
  Exit;
 End;
 E:=ExtOf(FN);
 If Not(ExtIsVector(E)or(E='.asc'))Then Begin
  LoadErr:='Format non pris en charge ('+E+
    ') ; utiliser GeoJSON, SHP, CSV ou ASC';
  Exit;
 End;
 For I:=NLay downto 1 do Lay^[I+1]:=Lay^[I];
 InitLayer(Lay^[1]);
 Inc(NLay);
 Lay^[1].Used:=True;
 If LName<>'' Then Lay^[1].Name:=Copy(LName,1,
   40) Else Lay^[1].Name:=Copy(BaseOf(FN),1,40);
 Lay^[1].Source:=FN;
 Lay^[1].Color:=LayerColors[ColorCount mod 8];
 Inc(ColorCount);
 If E='.asc' Then Ok:=LoadASC(Lay^[1],FN) Else
 If(E='.geojson')or(E='.json')or(E='.gjs')or((E<>'.shp')and SniffJson(FN))Then
  Ok:=LoadGeoJSON(Lay^[1],FN) Else
 If E='.shp' Then Ok:=LoadShapefile(Lay^[1],FN)
             Else Ok:=LoadCSV(Lay^[1],FN);
 If Not Ok Then Begin
  FreeLayerData(Lay^[1]);
  For I:=1 to NLay-1 do Lay^[I]:=Lay^[I+1];
  Dec(NLay);
  Exit;
 End;
 If Lay^[1].Kind=0 Then Lay^[1].Kind:=lkVector;
 If Lay^[1].Kind=lkVector Then PickLabelField(Lay^[1]);
 If NLay=1 Then Begin
  ProjCrsId:=Lay^[1].CrsId;
  ProjCRS:=Lay^[1].CRS;
 End;
 ActiveLay:=1;
 Dirty:=True;
 AddLayerFromFile:=1;
End;

Procedure RemoveLayerAt(Idx:Integer);
Var
 I:Integer;
Begin
 If(Idx<1)or(Idx>NLay)Then Exit;
 FreeLayerData(Lay^[Idx]);
 For I:=Idx to NLay-1 do Lay^[I]:=Lay^[I+1];
 Dec(NLay);
 If ActiveLay>NLay Then ActiveLay:=NLay;
 If(ActiveLay=0)and(NLay>0)Then ActiveLay:=1;
 Dirty:=True;
End;

Procedure ClearProject;
Begin
 While NLay>0 do RemoveLayerAt(NLay);
 ActiveLay:=0;
 ProjFile:='';
 ProjTitle:='';
 ProjCrsId:=crs4326;
 ProjCRS:='EPSG:4326';
 MeasN:=0;
 Dirty:=False;
End;
{ ------------------------------------------------------------------ }
{ Ecriture GeoJSON                                                    }
{ ------------------------------------------------------------------ }

Function JEsc(Const S:String):String;
Var
 I:Integer;
 R,H:String;
 C:Char;
Begin
 R:='';
 For I:=1 to Length(S)do Begin
  C:=S[I];
  If C='"' Then R:=R+'\"' Else
  If C='\' Then R:=R+'\\' Else
  If C<' ' Then R:=R+' ' Else
  If Ord(C)>127 Then Begin
   H:='0123456789abcdef';
   R:=R+'\u00'+H[(Cp850ToLatin1[Ord(C)]shr 4)+1]+H[(Cp850ToLatin1[Ord(C)]and
     15)+1];
  End
   Else R:=R+C;
 End;
 JEsc:=R;
End;

Function LooksNumeric(Const S:String):Boolean;
Var
 V:Double;
Begin
 LooksNumeric:=False;
 If S='' Then Exit;
 If Not(S[1] in['0'..'9','-'])Then Exit;
 If(Length(S)>1)and(S[1]='0')and(S[2] in['0'..'9'])Then Exit;
 If(Length(S)>1)and(S[1]='-')and(S[2]='0')and(Length(S)>2)
   and(S[3] in['0'..'9'])Then Exit;
 If Pos('E',StrUp(S))>0 Then Exit;
 LooksNumeric:=StrToReal(S,V);
End;

Procedure WritePt(Var T:Text;Const P:TPt);
Begin
 Write(T,'[',NumStr(P.X),',',NumStr(P.Y),']');
End;

Procedure WriteRing(Var T:Text;F:PFeature;P:LongInt);
Var
 A,B,I:LongInt;
Begin
 If P=0 Then A:=0 Else A:=F^.Ends^[P-1];
 B:=F^.Ends^[P];
 Write(T,'[');
 For I:=A to B-1 do Begin
  If I>A Then Write(T,',');
  WritePt(T,F^.Pts^[I]);
 End;
 Write(T,']');
End;

Procedure WriteGeometry(Var T:Text;F:PFeature);
Var
 I,N:LongInt;
 Open:Boolean;
Begin
 If F^.Kind=gkNone Then Begin
  Write(T,'null');
  Exit;
 End;
 Case F^.Kind of
  gkPoint:Begin
   If F^.NPts=1 Then Begin
    Write(T,'{"type":"Point","coordinates":');
    WritePt(T,F^.Pts^[0]);
   End
    Else
   Begin
    Write(T,'{"type":"MultiPoint","coordinates":[');
    For I:=0 to F^.NPts-1 do Begin
     If I>0 Then Write(T,',');
     WritePt(T,F^.Pts^[I]);
    End;
    Write(T,']');
   End;
   Write(T,'}');
  End;
  gkLine:Begin
   If F^.NParts=1 Then Begin
    Write(T,'{"type":"LineString","coordinates":');
    WriteRing(T,F,0);
   End
    Else
   Begin
    Write(T,'{"type":"MultiLineString","coordinates":[');
    For I:=0 to F^.NParts-1 do Begin
     If I>0 Then Write(T,',');
     WriteRing(T,F,I);
    End;
    Write(T,']');
   End;
   Write(T,'}');
  End;
  gkPoly:Begin
   N:=0;
   For I:=0 to F^.NParts-1 do If F^.Outer^[I]=1 Then Inc(N);
   If N<=1 Then Begin
    Write(T,'{"type":"Polygon","coordinates":[');
    For I:=0 to F^.NParts-1 do Begin
     If I>0 Then Write(T,',');
     WriteRing(T,F,I);
    End;
    Write(T,']');
   End
    Else
   Begin
    Write(T,'{"type":"MultiPolygon","coordinates":[');
    Open:=False;
    For I:=0 to F^.NParts-1 do Begin
     If F^.Outer^[I]=1 Then Begin
      If Open Then Write(T,'],');
      Write(T,'[');
      Open:=True;
     End
      Else Write(T,',');
     WriteRing(T,F,I);
    End;
    If Open Then Write(T,']');
    Write(T,']');
   End;
   Write(T,'}');
  End;
 End;
End;

Function WriteGeoJSON(Var L:TLayer;Const FN:String;OnlySel:Boolean):Boolean;
Var
 T:Text;
 I,J:LongInt;
 F:PFeature;
 Comma:Boolean;
 V:String;
Begin
 WriteGeoJSON:=False;
 Assign(T,FN);
 {$I-}Rewrite(T);{$I+}
 If IOResult<>0 Then Exit;
 Write(T,'{"type":"FeatureCollection","name":"',JEsc(L.Name),'",');
 If L.CRS<>'EPSG:4326' Then
  If Copy(L.CRS,1,5)='EPSG:' Then
   Write(T,'"crs":{"type":"name","properties":{"name":"urn:ogc:def:crs:EPSG::',
     Copy(L.CRS,6,10),'"}},');
 WriteLn(T,'"features":[');
 Comma:=False;
 For I:=1 to L.NF do Begin
  F:=L.Feats^[I];
  If F^.Sel or Not OnlySel Then Begin
   If Comma Then WriteLn(T,',');
   Comma:=True;
   Write(T,'{"type":"Feature","properties":{');
   For J:=1 to L.NFld do Begin
    If J>1 Then Write(T,',');
    V:=FeatAttr(L,F,J);
    Write(T,'"',JEsc(L.Fld[J]),'":');
    If LooksNumeric(V)Then Write(T,V) Else Write(T,'"',JEsc(V),'"');
   End;
   Write(T,'},"geometry":');
   WriteGeometry(T,F);
   Write(T,'}');
  End;
 End;
 WriteLn(T);
 WriteLn(T,']}');
 Close(T);
 WriteGeoJSON:=IOResult=0;
End;

{ ------------------------------------------------------------------ }
{ DXF (format R12 ASCII)                                              }
{ ------------------------------------------------------------------ }

Var
 DxfCnt:LongInt;

Procedure DxfG(Var T:Text;Code:Integer;Const V:String);
Begin
 WriteLn(T,Code:3);
 WriteLn(T,V);
End;

Procedure DxfXYZ(Var T:Text;X,Y:Double);
Begin
 DxfG(T,10,RealStr(X,6));
 DxfG(T,20,RealStr(Y,6));
 DxfG(T,30,'0.0');
End;

Procedure TransformToProj(Var L:TLayer;Var X,Y:Double);
Begin
 If L.CrsId<>ProjCrsId Then XfPt(L.CrsId,ProjCrsId,X,Y);
End;

{ Etendue de la couche dans le SCR du projet }
Procedure LayerProjExtent(Var L:TLayer;Var X1,Y1,X2,Y2:Double);
Var
 A,B,C,D:Double;
Begin
 A:=L.MinX;B:=L.MinY;C:=L.MaxX;D:=L.MaxY;
 TransformToProj(L,A,B);
 TransformToProj(L,C,D);
 X1:=MinD(A,C);X2:=MaxD(A,C);
 Y1:=MinD(B,D);Y2:=MaxD(B,D);
End;

Function ExportDXF(Const FN:String;UseExt:Boolean;EX1,EY1,EX2,
  EY2:Double):Boolean;
Var
 T:Text;
 I,K,J,A,B,P:LongInt;
 L:Integer;
 F:PFeature;
 LName:String;
 X,Y,MnX,MnY,MxX,MxY:Double;
 Pt:TPt;
 Closed:Boolean;
 FX1,FY1,FX2,FY2:Double;
Begin
 ExportDXF:=False;
 DxfCnt:=0;
 Assign(T,FN);
 {$I-}Rewrite(T);{$I+}
 If IOResult<>0 Then Exit;
 MnX:=1E300;MnY:=1E300;MxX:=-1E300;MxY:=-1E300;
 For L:=1 to NLay do
  If(Lay^[L].Kind=lkVector)and Lay^[L].HasExt Then Begin
   LayerProjExtent(Lay^[L],FX1,FY1,FX2,FY2);
   MnX:=MinD(MnX,FX1);MnY:=MinD(MnY,FY1);MxX:=MaxD(MxX,FX2);MxY:=MaxD(MxY,FY2);
  End;
 If MnX>MxX Then Begin
  MnX:=0;MnY:=0;MxX:=0;MxY:=0;
 End;
 If OptDxfScale<>'' Then DxfG(T,999,'Scale denominator '+OptDxfScale);
 DxfG(T,999,'Exporte par Cartographium (OS2-Zero)');
 DxfG(T,0,'SECTION');DxfG(T,2,'HEADER');
 DxfG(T,9,'$ACADVER');DxfG(T,1,'AC1009');
 DxfG(T,9,'$DWGCODEPAGE');
 If StrUp(OptDxfEncoding)='UTF-8' Then DxfG(T,3,'ANSI_1252') Else
 If OptDxfEncoding<>'' Then DxfG(T,3,OptDxfEncoding)
                       Else DxfG(T,3,'ANSI_1252');
 DxfG(T,9,'$EXTMIN');DxfXYZ(T,MnX,MnY);
 DxfG(T,9,'$EXTMAX');DxfXYZ(T,MxX,MxY);
 DxfG(T,0,'ENDSEC');
 DxfG(T,0,'SECTION');DxfG(T,2,'TABLES');
 DxfG(T,0,'TABLE');DxfG(T,2,'LTYPE');DxfG(T,70,'1');
 DxfG(T,0,'LTYPE');DxfG(T,2,'CONTINUOUS');DxfG(T,70,'0');DxfG(T,3,'Solid line');
 DxfG(T,72,'65');DxfG(T,73,'0');DxfG(T,40,'0.0');
 DxfG(T,0,'ENDTAB');
 K:=0;
 For L:=1 to NLay do If Lay^[L].Kind=lkVector Then Inc(K);
 DxfG(T,0,'TABLE');DxfG(T,2,'LAYER');DxfG(T,70,IntStr(K+1));
 DxfG(T,0,'LAYER');DxfG(T,2,'0');DxfG(T,70,'0');DxfG(T,62,'7');DxfG(T,6,
   'CONTINUOUS');
 For L:=1 to NLay do
  If Lay^[L].Kind=lkVector Then Begin
   DxfG(T,0,'LAYER');DxfG(T,2,Sanitize(Lay^[L].Name));DxfG(T,70,'0');
   DxfG(T,62,IntStr(1+(Lay^[L].Color mod 7)));DxfG(T,6,'CONTINUOUS');
  End;
 DxfG(T,0,'ENDTAB');
 DxfG(T,0,'ENDSEC');
 DxfG(T,0,'SECTION');DxfG(T,2,'ENTITIES');
 For L:=1 to NLay do
  If Lay^[L].Kind=lkVector Then Begin
   LName:=Sanitize(Lay^[L].Name);
   For I:=1 to Lay^[L].NF do Begin
    F:=Lay^[L].Feats^[I];
    If F^.Kind<>gkNone Then Begin
     FX1:=F^.MinX;FY1:=F^.MinY;FX2:=F^.MaxX;FY2:=F^.MaxY;
     TransformToProj(Lay^[L],FX1,FY1);
     TransformToProj(Lay^[L],FX2,FY2);
     If Not UseExt or((MaxD(FX1,FX2)>=EX1)and(MinD(FX1,FX2)<=EX2)and
                      (MaxD(FY1,FY2)>=EY1)and(MinD(FY1,FY2)<=EY2))Then Begin
      If F^.Kind=gkPoint Then Begin
       For J:=0 to F^.NPts-1 do Begin
        X:=F^.Pts^[J].X;Y:=F^.Pts^[J].Y;
        TransformToProj(Lay^[L],X,Y);
        DxfG(T,0,'POINT');DxfG(T,8,LName);DxfXYZ(T,X,Y);
        Inc(DxfCnt);
       End;
      End
       Else
      Begin
       For P:=0 to F^.NParts-1 do Begin
        If P=0 Then A:=0 Else A:=F^.Ends^[P-1];
        B:=F^.Ends^[P];
        Closed:=F^.Kind=gkPoly;
        DxfG(T,0,'POLYLINE');DxfG(T,8,LName);DxfG(T,66,'1');
        If Closed Then DxfG(T,70,'1') Else DxfG(T,70,'0');
        For J:=A to B-1 do Begin
         Pt:=F^.Pts^[J];
         X:=Pt.X;Y:=Pt.Y;
         TransformToProj(Lay^[L],X,Y);
         DxfG(T,0,'VERTEX');DxfG(T,8,LName);DxfXYZ(T,X,Y);
        End;
        DxfG(T,0,'SEQEND');DxfG(T,8,LName);
        Inc(DxfCnt);
       End;
      End;
     End;
    End;
   End;
  End;
 DxfG(T,0,'ENDSEC');
 DxfG(T,0,'EOF');
 Close(T);
 ExportDXF:=IOResult=0;
End;

{ ------------------------------------------------------------------ }
{ Ecriture PNG et BMP de la surface hors ecran                        }
{ ------------------------------------------------------------------ }

Const
 VgaPal:Array[0..15,0..2]of Byte=(
  (0,0,0),(0,0,170),(0,170,0),(0,170,170),(170,0,0),(170,0,170),(170,85,0),
    (170,170,170),
  (85,85,85),(85,85,255),(85,255,85),(85,255,255),(255,85,85),(255,85,255),
    (255,255,85),(255,255,255));
 PngBlk=32768;

Var
 CrcTab:Array[0..255]of LongInt;
 CrcReady:Boolean;
 PngBuf:^TByteArr;

Procedure CrcInit;
Var
 N,K:Integer;
 C:LongInt;
Begin
 For N:=0 to 255 do Begin
  C:=N;
  For K:=1 to 8 do
   If(C and 1)<>0 Then C:=(C shr 1)xor(-306674912)
                  Else C:=C shr 1;
  CrcTab[N]:=C;
 End;
 CrcReady:=True;
End;

Function CrcUpdate(Crc:LongInt;Var Buf;Len:LongInt):LongInt;
Var
 I:LongInt;
 B:^TByteArr;
Begin
 B:=@Buf;
 For I:=0 to Len-1 do Crc:=CrcTab[(Crc xor B^[I])and 255]xor(Crc shr 8);
 CrcUpdate:=Crc;
End;

Procedure PutBE(Var A:Array of Byte;V:LongInt);
Begin
 A[0]:=(V shr 24)and 255;
 A[1]:=(V shr 16)and 255;
 A[2]:=(V shr 8)and 255;
 A[3]:=V and 255;
End;

Procedure PngChunk(Var F:File;Typ:String;Var Data;Len:LongInt);
Var
 H:Array[0..3]of Byte;
 Crc:LongInt;
Begin
 PutBE(H,Len);
 BlockWrite(F,H,4);
 BlockWrite(F,Typ[1],4);
 Crc:=CrcUpdate(-1,Typ[1],4);
 If Len>0 Then Begin
  BlockWrite(F,Data,Len);
  Crc:=CrcUpdate(Crc,Data,Len);
 End;
 PutBE(H,Crc xor(-1));
 BlockWrite(F,H,4);
End;

Function RawByte(I:LongInt):Byte;
Var
 Row,Col:LongInt;
Begin
 Row:=I div(OffW+1);
 Col:=I mod(OffW+1);
 If Col=0 Then RawByte:=0 Else RawByte:=OffBuf^[Row*OffW+Col-1];
End;

Function SavePNG(Const FN:String):Boolean;
Var
 F:File;
 Sig:Array[0..7]of Byte;
 Ihdr:Array[0..12]of Byte;
 Pal:Array[0..47]of Byte;
 I,J,Raw,Nb,Pos,N,Crc,IdatLen:LongInt;
 A,B:LongInt;
 H:Array[0..4]of Byte;
 Z:Array[0..3]of Byte;
 TagI:String;
Begin
 SavePNG:=False;
 If Not CrcReady Then CrcInit;
 Assign(F,FN);
 {$I-}Rewrite(F,1);{$I+}
 If IOResult<>0 Then Exit;
 Sig[0]:=137;Sig[1]:=80;Sig[2]:=78;Sig[3]:=71;Sig[4]:=13;Sig[5]:=10;Sig[6]:=26;
   Sig[7]:=10;
 BlockWrite(F,Sig,8);
 PutBE(Ihdr,OffW);
 Z[0]:=0;
 PutBE(Z,OffH);
 Move(Z,Ihdr[4],4);
 Ihdr[8]:=8;Ihdr[9]:=3;Ihdr[10]:=0;Ihdr[11]:=0;Ihdr[12]:=0;
 PngChunk(F,'IHDR',Ihdr,13);
 For I:=0 to 15 do
  For J:=0 to 2 do Pal[I*3+J]:=VgaPal[I,J];
 PngChunk(F,'PLTE',Pal,48);
 Raw:=(OffW+1)*OffH;
 Nb:=(Raw+PngBlk-1)div PngBlk;
 IdatLen:=2+Raw+5*Nb+4;
 A:=1;B:=0;
 For I:=0 to Raw-1 do Begin
  A:=(A+RawByte(I))mod 65521;
  B:=(B+A)mod 65521;
 End;
 PutBE(Z,IdatLen);
 BlockWrite(F,Z,4);
 TagI:='IDAT';
 BlockWrite(F,TagI[1],4);
 Crc:=CrcUpdate(-1,TagI[1],4);
 H[0]:=$78;H[1]:=1;
 BlockWrite(F,H,2);
 Crc:=CrcUpdate(Crc,H,2);
 Pos:=0;
 GetMem(PngBuf,PngBlk);
 While Pos<Raw do Begin
  N:=Raw-Pos;
  If N>PngBlk Then N:=PngBlk;
  If Pos+N>=Raw Then H[0]:=1 Else H[0]:=0;
  H[1]:=N and 255;H[2]:=(N shr 8)and 255;
  H[3]:=(not N)and 255;H[4]:=((not N)shr 8)and 255;
  BlockWrite(F,H,5);
  Crc:=CrcUpdate(Crc,H,5);
  For I:=0 to N-1 do PngBuf^[I]:=RawByte(Pos+I);
  BlockWrite(F,PngBuf^,N);
  Crc:=CrcUpdate(Crc,PngBuf^,N);
  Pos:=Pos+N;
 End;
 FreeMem(PngBuf,PngBlk);
 PutBE(Z,(B shl 16)or A);
 BlockWrite(F,Z,4);
 Crc:=CrcUpdate(Crc,Z,4);
 PutBE(Z,Crc xor(-1));
 BlockWrite(F,Z,4);
 PngChunk(F,'IEND',Z,0);
 Close(F);
 SavePNG:=IOResult=0;
End;

Function SaveBMP(Const FN:String):Boolean;
Var
 F:File;
 Hd:Array[0..53]of Byte;
 Pal:Array[0..255,0..3]of Byte;
 Row:Array[0..4095]of Byte;
 I,X,Y,Stride,Size:LongInt;
 Procedure LE(Off,V:LongInt);
 Begin
  Hd[Off]:=V and 255;
  Hd[Off+1]:=(V shr 8)and 255;
  Hd[Off+2]:=(V shr 16)and 255;
  Hd[Off+3]:=(V shr 24)and 255;
 End;
Begin
 SaveBMP:=False;
 If OffW>4092 Then Exit;
 Stride:=((OffW+3)div 4)*4;
 Size:=54+1024+Stride*OffH;
 FillChar(Hd,SizeOf(Hd),0);
 Hd[0]:=Ord('B');Hd[1]:=Ord('M');
 LE(2,Size);LE(10,54+1024);
 LE(14,40);LE(18,OffW);LE(22,OffH);
 Hd[26]:=1;Hd[28]:=8;
 LE(34,Stride*OffH);LE(46,16);
 FillChar(Pal,SizeOf(Pal),0);
 For I:=0 to 15 do Begin
  Pal[I,0]:=VgaPal[I,2];Pal[I,1]:=VgaPal[I,1];Pal[I,2]:=VgaPal[I,0];
 End;
 Assign(F,FN);
 {$I-}Rewrite(F,1);{$I+}
 If IOResult<>0 Then Exit;
 BlockWrite(F,Hd,54);
 BlockWrite(F,Pal,1024);
 FillChar(Row,SizeOf(Row),0);
 For Y:=OffH-1 downto 0 do Begin
  For X:=0 to OffW-1 do Row[X]:=OffBuf^[Y*OffW+X];
  BlockWrite(F,Row,Stride);
 End;
 Close(F);
 SaveBMP:=IOResult=0;
End;
{ ------------------------------------------------------------------ }
{ Profil, reglages et lancement de commandes externes                 }
{ ------------------------------------------------------------------ }

Var
 LoadWarn:String;
 PExtOk:Boolean;
 PEx1,PEy1,PEx2,PEy2:Double;
 XBuf:PByteBuf;
 XLen:LongInt;

{ Peut-on ecrire dans ce repertoire ? (le CD-ROM est en lecture seule) }
Function CanWrite(Const Dir:String):Boolean;
Var
 N:Array[0..259]of Byte;
 S:String;
 K:Integer;
 H,Act,W:LongInt;
 B:Array[0..3]of Byte;
Begin
 CanWrite:=False;
 S:=JoinPath(Dir,'CARTOGRA.$$$');
 If Length(S)>250 Then Exit;
 For K:=1 to Length(S)do N[K-1]:=Ord(S[K]);
 N[Length(S)]:=0;
 H:=0;Act:=0;
 If DosOpen(LongInt(@N),LongInt(@H),LongInt(@Act),0,0,$12,$41,0)<>0 Then Exit;
 B[0]:=79;B[1]:=75;W:=0;
 K:=DosWrite(H,LongInt(@B),2,LongInt(@W));
 DosClose(H);
 DosDelete(LongInt(@N));
 CanWrite:=(K=0)and(W=2);
End;

Procedure EnsureDirs;
Begin
 MakeDirs(TmpDir);
 MakeDirs(ProcDir);
End;

{ Profil : le repertoire de travail (C:\ sur un disque dur, D:\ sur le
  CD en direct) sauf si --configpath, --profiles-path ou --profile
  disent autre chose ; reglages dans CARTOGRA.INI }
Procedure SetupProfile;
Var
 Root:String;
Begin
 If OptConfigPath<>'' Then Root:=JoinPath(OptConfigPath,'PROFILES') Else
 If OptProfilesPath<>'' Then Root:=OptProfilesPath
                        Else Root:=WorkDir;
 If OptProfile<>'' Then ProfileDir:=JoinPath(Root,OptProfile)
                   Else ProfileDir:=Root;
 If OptOptionsPath<>'' Then SettingsFile:=JoinPath(OptOptionsPath,'CARTOGRA.INI')
                       Else SettingsFile:=JoinPath(ProfileDir,'CARTOGRA.INI');
 TmpDir:=JoinPath(ProfileDir,'CARTOWRK');
 ProcDir:=TmpDir;
End;

Procedure LoadSettings;
Var
 T:Text;
 S,K,V:String;
 P,I,E:Integer;
Begin
 NRecent:=0;
 If Not FileExist(SettingsFile)Then Exit;
 Assign(T,SettingsFile);
 {$I-}Reset(T);{$I+}
 If IOResult<>0 Then Exit;
 While Not Eof(T)do Begin
  {$I-}ReadLn(T,S);{$I+}
  If IOResult<>0 Then S:='';
  P:=Pos('=',S);
  If P>1 Then Begin
   K:=StrLow(Trim(Copy(S,1,P-1)));
   V:=Trim(Copy(S,P+1,255));
   If K='lastdir' Then Begin
    If DirExist(V)Then LastDir:=V;
   End
    Else
   If K='background' Then Begin
    Val(V,I,E);
    If(E=0)and(I>=0)and(I<=15)Then Background:=I;
   End
    Else
   If K='labels' Then ShowLabels:=V='1' Else
   If K='grid' Then ShowGrid:=V='1' Else
   If K='panel' Then ShowPanel:=V<>'0' Else
   If(Copy(K,1,6)='recent')and(NRecent<5)and(V<>'')Then Begin
    Inc(NRecent);
    Recent[NRecent]:=V;
   End;
  End;
 End;
 Close(T);
End;

Procedure SaveSettings;
Var
 T:Text;
 I:Integer;
Begin
 Assign(T,SettingsFile);
 {$I-}Rewrite(T);{$I+}
 If IOResult<>0 Then Exit;
 WriteLn(T,'[Cartographium]');
 WriteLn(T,'LastDir=',LastDir);
 WriteLn(T,'Background=',Background);
 If ShowLabels Then WriteLn(T,'Labels=1') Else WriteLn(T,'Labels=0');
 If ShowGrid Then WriteLn(T,'Grid=1') Else WriteLn(T,'Grid=0');
 If ShowPanel Then WriteLn(T,'Panel=1') Else WriteLn(T,'Panel=0');
 For I:=1 to NRecent do WriteLn(T,'Recent',I,'=',Recent[I]);
 Close(T);
 If IOResult<>0 Then;
End;

Procedure AddRecent(Const FN:String);
Var
 I,J:Integer;
Begin
 For I:=1 to NRecent do
  If StrUp(Recent[I])=StrUp(FN)Then Begin
   For J:=I downto 2 do Recent[J]:=Recent[J-1];
   Recent[1]:=FN;
   Exit;
  End;
 If NRecent<5 Then Inc(NRecent);
 For J:=NRecent downto 2 do Recent[J]:=Recent[J-1];
 Recent[1]:=FN;
End;

{ Variable d'environnement }
Function EnvStr(Name:String):String;
Var
 P,K:LongInt;
 S:String;
Begin
 P:=0;S:='';
 If DosScanEnv(Z(Name),LongInt(@P))=0 Then Begin
  K:=0;
  While(RdB(P+K)<>0)and(K<250)do Begin
   S:=S+Chr(RdB(P+K));
   Inc(K);
  End;
 End;
 EnvStr:=S;
End;

{ Programme cherche dans le repertoire de CARTOGRA.EXE, puis a la racine
  de C:, puis dans le PATH }
Function FindProgram(Const Nm:String):String;
Var
 P,Path,D:String;
 I:Integer;
Begin
 FindProgram:='';
 P:=JoinPath(ExeDir,Nm);
 If FileExist(P)Then Begin
  FindProgram:=P;
  Exit;
 End;
 P:='C:\'+Nm;
 If FileExist(P)Then Begin
  FindProgram:=P;
  Exit;
 End;
 Path:=EnvStr('PATH')+';';
 D:='';
 For I:=1 to Length(Path)do
  If Path[I]=';' Then Begin
   D:=Trim(D);
   If D<>'' Then Begin
    P:=JoinPath(D,Nm);
    If FileExist(P)Then Begin
     FindProgram:=P;
     Exit;
    End;
   End;
   D:='';
  End
   Else D:=D+Path[I];
End;

Function FindCartProc:String;
Begin
 FindCartProc:=FindProgram('CARTPROC.EXE');
End;

{ ------------------------------------------------------------------ }
{ Listes de lignes de texte                                           }
{ ------------------------------------------------------------------ }

Procedure FreeLines(Var P:PLineList;Var N:Integer);
Var
 I:Integer;
Begin
 If P=Nil Then Exit;
 For I:=1 to N do FreeStr(P^[I]);
 FreeMem(P,MaxLines*SizeOf(PStr));
 P:=Nil;
 N:=0;
End;

Procedure NewLines(Var P:PLineList;Var N:Integer);
Begin
 GetMem(P,MaxLines*SizeOf(PStr));
 N:=0;
End;

Procedure AddLine(P:PLineList;Var N:Integer;Const S:String);
Begin
 If N>=MaxLines Then Exit;
 Inc(N);
 P^[N]:=NewStr(S);
End;

{ Remplace les tabulations et les caracteres hors ASCII }
Function CleanLine(Const S:String):String;
Var
 I:Integer;
 R:String;
 C:Char;
Begin
 R:='';
 For I:=1 to Length(S)do Begin
  C:=S[I];
  If C=#9 Then Begin
   Repeat
    R:=R+' ';
   Until(Length(R)mod 8=0)or(Length(R)>=250);
  End
   Else
  If C=#13 Then
   Else
  If(C<' ')Then R:=R+' ' Else
  If Ord(C)>126 Then R:=R+'?' Else R:=R+C;
  If Length(R)>250 Then Begin
   CleanLine:=R;
   Exit;
  End;
 End;
 CleanLine:=R;
End;

Procedure LoadFileLines(Const FN:String;Var P:PLineList;Var N:Integer);
Var
 T:Text;
 S:String;
Begin
 NewLines(P,N);
 If Not FileExist(FN)Then Exit;
 Assign(T,FN);
 {$I-}Reset(T);{$I+}
 If IOResult<>0 Then Exit;
 While Not Eof(T)and(N<MaxLines)do Begin
  {$I-}ReadLn(T,S);{$I+}
  If IOResult<>0 Then S:='';
  AddLine(P,N,CleanLine(S));
 End;
 Close(T);
End;

{ Coupe un texte (lignes separees par '|') pour tenir dans Width caracteres }
Procedure TextToLines(Const Txt:String;Width:Integer;Var P:PLineList;
  Var N:Integer);
Var
 I,Last:Integer;
 Cur,Word:String;
 Procedure Flush;
 Begin
  AddLine(P,N,Cur);
  Cur:='';
 End;
Begin
 NewLines(P,N);
 Cur:='';
 Word:='';
 For I:=1 to Length(Txt)+1 do Begin
  If I>Length(Txt)Then Last:=1 Else Last:=0;
  If Last=1 Then Begin
   If Length(Cur)+Length(Word)>Width Then Flush;
   Cur:=Cur+Word;
   Flush;
  End
   Else
  If Txt[I]='|' Then Begin
   If Length(Cur)+Length(Word)>Width Then Flush;
   Cur:=Cur+Word;
   Word:='';
   Flush;
  End
   Else
  If Txt[I]=' ' Then Begin
   If Length(Cur)+Length(Word)>Width Then Flush;
   Cur:=Cur+Word+' ';
   Word:='';
  End
   Else
  Begin
   Word:=Word+Txt[I];
   If Length(Word)>Width Then Begin
    If Cur<>'' Then Flush;
    Cur:=Word;
    Flush;
    Word:='';
   End;
  End;
 End;
End;

{ ------------------------------------------------------------------ }
{ Projet .qgs                                                         }
{ ------------------------------------------------------------------ }

Function XmlEsc(Const S:String):String;
Var
 R:String;
Begin
 R:=ReplaceAll(ToUtf8(S),'&','&amp;');
 R:=ReplaceAll(R,'<','&lt;');
 R:=ReplaceAll(R,'>','&gt;');
 R:=ReplaceAll(R,'"','&quot;');
 XmlEsc:=R;
End;

Function XmlUnesc(Const S:String):String;
Var
 R:String;
Begin
 R:=ReplaceAll(S,'&lt;','<');
 R:=ReplaceAll(R,'&gt;','>');
 R:=ReplaceAll(R,'&quot;','"');
 R:=ReplaceAll(R,'&apos;','''');
 R:=ReplaceAll(R,'&amp;','&');
 XmlUnesc:=R;
End;

Function RelPath(Const Dir,Src:String):String;
Var
 P:String;
Begin
 P:=JoinPath(Dir,'');
 If(Dir<>'')and(StrLow(Copy(Src,1,Length(P)))=StrLow(P))Then RelPath:='./'+
   Copy(Src,Length(P)+1,255)
                                                         Else RelPath:=Src;
End;

Function GeomName(G:Byte):String;
Begin
 Case G of
  gkPoint:GeomName:='Point';
  gkLine:GeomName:='Line';
  gkPoly:GeomName:='Polygon';
  Else GeomName:='No Geometry';
 End;
End;

Function SaveProject(Const FN:String):Boolean;
Var
 T:Text;
 I:Integer;
 Dir,Id:String;
 X1,Y1,X2,Y2:Double;
 Function LId(I:Integer):String;
 Begin
  LId:=Sanitize(Lay^[I].Name)+'_'+IntStr(I);
 End;
Begin
 SaveProject:=False;
 Dir:=DirOf(FullPath(FN));
 Assign(T,FN);
 {$I-}Rewrite(T);{$I+}
 If IOResult<>0 Then Exit;
 WriteLn(T,'<!DOCTYPE qgis PUBLIC ''http://mrcc.com/qgis.dtd'' ''SYSTEM''>');
 WriteLn(T,'<qgis projectname="',XmlEsc(ProjTitle),'" version="',QgisCompat,
   '.0-Pascal">');
 WriteLn(T,'  <title>',XmlEsc(ProjTitle),'</title>');
 WriteLn(T,'  <projectCrs>');
 WriteLn(T,'    <spatialrefsys><authid>',ProjCRS,'</authid></spatialrefsys>');
 WriteLn(T,'  </projectCrs>');
 WriteLn(T,'  <layer-tree-group>');
 For I:=1 to NLay do Begin
  Write(T,'    <layer-tree-layer id="',LId(I),'" name="',XmlEsc(Lay^[I].Name),
    '" source="',XmlEsc(RelPath(Dir,Lay^[I].Source)),'" providerKey=');
  If Lay^[I].Kind=lkRaster Then Write(T,'"gdal"') Else Write(T,'"ogr"');
  If Lay^[I].Visible Then WriteLn(T,' checked="Qt::Checked" expanded="1"/>')
                    Else WriteLn(T,' checked="Qt::Unchecked" expanded="1"/>');
 End;
 WriteLn(T,'  </layer-tree-group>');
 X1:=CX-UPP*(ClipR-ClipL)/2;X2:=CX+UPP*(ClipR-ClipL)/2;
 Y1:=CY-UPP*(ClipB-ClipT)/2;Y2:=CY+UPP*(ClipB-ClipT)/2;
 WriteLn(T,'  <mapcanvas name="theMapCanvas">');
 WriteLn(T,'    <units>',Ord(ProjCrsId=crs3857),'</units>');
 WriteLn(T,'    <extent><xmin>',NumStr(X1),'</xmin><ymin>',NumStr(Y1),
   '</ymin><xmax>',NumStr(X2),'</xmax><ymax>',NumStr(Y2),'</ymax></extent>');
 WriteLn(T,'    <destinationsrs><spatialrefsys><authid>',ProjCRS,
   '</authid></spatialrefsys></destinationsrs>');
 WriteLn(T,'  </mapcanvas>');
 WriteLn(T,'  <projectlayers>');
 For I:=1 to NLay do Begin
  Id:=LId(I);
  If Lay^[I].Kind=lkRaster Then WriteLn(T,'    <maplayer type="raster">')
  Else WriteLn(T,'    <maplayer type="vector" geometry="',
    GeomName(Lay^[I].GType),'">');
  WriteLn(T,'      <id>',Id,'</id>');
  WriteLn(T,'      <datasource>',XmlEsc(RelPath(Dir,Lay^[I].Source)),
    '</datasource>');
  WriteLn(T,'      <layername>',XmlEsc(Lay^[I].Name),'</layername>');
  WriteLn(T,'      <srs><spatialrefsys><authid>',Lay^[I].CRS,
    '</authid></spatialrefsys></srs>');
  If Lay^[I].Kind=lkRaster Then WriteLn(T,'      <provider>gdal</provider>')
                          Else WriteLn(T,
                            '      <provider encoding="UTF-8">ogr</provider>');
  WriteLn(T,'      <customproperties><Option type="Map"><Option name="pascal'+
    '_color" value="',Lay^[I].Color,
      '" type="QString"/></Option></customproperties>');
  WriteLn(T,'    </maplayer>');
 End;
 WriteLn(T,'  </projectlayers>');
 WriteLn(T,'</qgis>');
 Close(T);
 SaveProject:=IOResult=0;
End;

Function ReadWhole(Const FN:String):Boolean;
Var
 F:File;
 Got:LongInt;
 Sz:LongInt;
Begin
 ReadWhole:=False;
 Sz:=FileSizeOf(FN);
 If(Sz<=0)or(Sz>SBufMax)Then Begin
  LoadErr:='Fichier projet vide ou trop gros';
  Exit;
 End;
 GetMem(XBuf,Sz+1);
 Assign(F,FN);
 {$I-}Reset(F,1);{$I+}
 If IOResult<>0 Then Begin
  FreeMem(XBuf,Sz+1);
  XBuf:=Nil;
  Exit;
 End;
 BlockRead(F,XBuf^,Sz,Got);
 Close(F);
 XBuf^[Sz]:=0;
 XLen:=Got;
 ReadWhole:=True;
End;

Function XFind(Const Pat:String;From,Upto:LongInt):LongInt;
Var
 I,J,N:LongInt;
 Ok:Boolean;
Begin
 XFind:=-1;
 N:=Length(Pat);
 If Upto>XLen Then Upto:=XLen;
 I:=From;
 While I<=Upto-N do Begin
  If XBuf^[I]=Ord(Pat[1])Then Begin
   Ok:=True;
   J:=2;
   While Ok and(J<=N)do Begin
    If XBuf^[I+J-1]<>Ord(Pat[J])Then Ok:=False;
    Inc(J);
   End;
   If Ok Then Begin
    XFind:=I;
    Exit;
   End;
  End;
  Inc(I);
 End;
End;

Function XSub(A,B:LongInt):String;
Var
 S:String;
 I:LongInt;
Begin
 S:='';
 If B-A>255 Then B:=A+255;
 For I:=A to B-1 do S:=S+Chr(XBuf^[I]);
 XSub:=S;
End;

{ Contenu de <Tag>...</Tag> dans [From,Upto] }
Function XText(Const Tag:String;From,Upto:LongInt):String;
Var
 A,B:LongInt;
Begin
 XText:='';
 A:=XFind('<'+Tag+'>',From,Upto);
 If A<0 Then Exit;
 A:=A+Length(Tag)+2;
 B:=XFind('</'+Tag+'>',A,Upto);
 If B<0 Then Exit;
 XText:=XmlUnesc(XSub(A,B));
End;

{ Valeur de l'attribut Name dans l'etiquette ouvrante comprise dans
  [From,Upto] }
Function XAttr(From,Upto:LongInt;Const Name:String):String;
Var
 A,B:LongInt;
Begin
 XAttr:='';
 A:=XFind(' '+Name+'="',From,Upto);
 If A<0 Then Exit;
 A:=A+Length(Name)+3;
 B:=XFind('"',A,Upto);
 If B<0 Then Exit;
 XAttr:=XmlUnesc(XSub(A,B));
End;

Function ResolveSource(Const Src,Dir:String):String;
Var
 S:String;
 P:Integer;
Begin
 S:=Src;
 P:=Pos('|',S);
 If P>0 Then S:=Copy(S,1,P-1);
 P:=Pos('?',S);
 If P>0 Then S:=Copy(S,1,P-1);
 If Copy(S,1,8)='file:///' Then Begin
  {$IFDEF UNIX}
  S:=Copy(S,8,255);
  {$ELSE}
  S:=Copy(S,9,255);
  {$ENDIF}
 End
  Else If Copy(S,1,7)='file://' Then S:=Copy(S,8,255);
 If Copy(S,1,2)='./' Then S:=Copy(S,3,255);
 If Not IsAbsPath(S)Then S:=JoinPath(Dir,S);
 ResolveSource:=S;
End;

Function LoadProject(Const FN:String):Boolean;
Type
 TInfo=Record
  Id:String[60];
  Name:String[60];
  Src:String;
  Chk:Boolean;
 End;
Var
 Dir,S,Authid,Id:String;
 Tree:Array[1..MaxLayers]of TInfo;
 NT,NM,I,J,K,Skipped,Loaded:Integer;
 Ml:Array[1..MaxLayers]of Record
  Id:String[60];
  Name:String[60];
  Src:String;
  Col:Integer;
 End;
 P,Q,E,Pe:LongInt;
 Code:Integer;
 Order:Array[1..MaxLayers]of Integer;
 NO:Integer;
Begin
 LoadProject:=False;
 LoadErr:='';
 LoadWarn:='';
 PExtOk:=False;
 If ExtOf(FN)='.qgz' Then Begin
  LoadErr:='Les projets compress'#130's .qgz ne sont pas pris en charge ; enregis'+
    'trer en .qgs';
  Exit;
 End;
 If Not FileExist(FN)Then Begin
  LoadErr:='Fichier introuvable : '+FN;
  Exit;
 End;
 WkYield;
 If Not ReadWhole(FN)Then Begin
  If LoadErr=''Then LoadErr:='Lecture impossible : '+FN;
  Exit;
 End;
 If XFind('<qgis',0,XLen)<0 Then Begin
  FreeMem(XBuf,XLen+1);XBuf:=Nil;
  LoadErr:='Ce fichier n''est pas un projet .qgs : '+FN;
  Exit;
 End;
 ClearProject;
 Dir:=DirOf(FullPath(FN));
 ProjTitle:=FromExternal(XText('title',0,XLen));
 P:=XFind('<projectCrs>',0,XLen);
 If P>=0 Then Begin
  Authid:=XText('authid',P,XLen);
  If Authid<>'' Then Begin
   ProjCRS:=Copy(Authid,1,24);
   ProjCrsId:=CrsIdOf(Authid);
  End;
 End;
 { Arbre des couches }
 NT:=0;
 P:=0;
 Repeat
  P:=XFind('<layer-tree-layer ',P,XLen);
  If P>=0 Then Begin
   Pe:=XFind('>',P,XLen);
   If Pe<0 Then P:=-1 Else Begin
    If NT<MaxLayers Then Begin
     Inc(NT);
     Tree[NT].Id:=XAttr(P,Pe,'id');
     Tree[NT].Name:=XAttr(P,Pe,'name');
     Tree[NT].Src:=XAttr(P,Pe,'source');
     Tree[NT].Chk:=Pos('Unchecked',XAttr(P,Pe,'checked'))=0;
    End;
    P:=Pe;
   End;
  End;
 Until P<0;
 { Couches du projet }
 NM:=0;
 P:=0;
 Repeat
  P:=XFind('<maplayer',P,XLen);
  If P>=0 Then Begin
   Pe:=XFind('</maplayer>',P,XLen);
   If Pe<0 Then P:=-1 Else Begin
    If NM<MaxLayers Then Begin
     Inc(NM);
     Ml[NM].Id:=XText('id',P,Pe);
     Ml[NM].Name:=XText('layername',P,Pe);
     Ml[NM].Src:=XText('datasource',P,Pe);
     Ml[NM].Col:=-1;
     Q:=XFind('name="pascal_color" value="',P,Pe);
     If Q>=0 Then Begin
      Q:=Q+27;
      E:=XFind('"',Q,Pe);
      If E>Q Then Begin
       Val(XSub(Q,E),Ml[NM].Col,Code);
       If Code<>0 Then Ml[NM].Col:=-1;
      End;
     End;
    End;
    P:=Pe;
   End;
  End;
 Until P<0;
 { Etendue sauvegardee }
 P:=XFind('<mapcanvas',0,XLen);
 If P>=0 Then Begin
  PExtOk:=True;
  S:=XText('xmin',P,XLen);If Not StrToReal(S,PEx1)Then PExtOk:=False;
  S:=XText('ymin',P,XLen);If Not StrToReal(S,PEy1)Then PExtOk:=False;
  S:=XText('xmax',P,XLen);If Not StrToReal(S,PEx2)Then PExtOk:=False;
  S:=XText('ymax',P,XLen);If Not StrToReal(S,PEy2)Then PExtOk:=False;
 End;
 { Ordre de chargement : du bas vers le haut de l'arbre }
 NO:=0;
 If NT>0 Then Begin
  For I:=NT downto 1 do Begin
   K:=0;
   For J:=1 to NM do If Ml[J].Id=Tree[I].Id Then K:=J;
   If K>0 Then Begin
    Inc(NO);
    Order[NO]:=K;
   End;
  End;
 End;
 If NO=0 Then
  For I:=NM downto 1 do Begin
   Inc(NO);
   Order[NO]:=I;
  End;
 Skipped:=0;
 Loaded:=0;
 For I:=1 to NO do Begin
  K:=Order[I];
  S:=ResolveSource(Ml[K].Src,Dir);
  Id:=FromExternal(Ml[K].Name);
  If AddLayerFromFile(S,Id)>0 Then Begin
   Inc(Loaded);
   If Ml[K].Col>=0 Then Lay^[1].Color:=Ml[K].Col;
   For J:=1 to NT do
    If Tree[J].Id=Ml[K].Id Then Lay^[1].Visible:=Tree[J].Chk;
  End
   Else
  Begin
   Inc(Skipped);
   If LoadWarn='' Then LoadWarn:=LoadErr;
  End;
 End;
 FreeMem(XBuf,XLen+1);
 XBuf:=Nil;
 If Authid<>'' Then Begin
  ProjCRS:=Copy(Authid,1,24);
  ProjCrsId:=CrsIdOf(Authid);
 End;
 ProjFile:=FN;
 Dirty:=False;
 If Skipped>0 Then LoadWarn:=IntStr(Skipped)+' couche(s) non charg'#130'e(s) : '+
   LoadWarn;
 If NLay>0 Then ActiveLay:=1;
 LoadProject:=True;
End;
{ ------------------------------------------------------------------ }
{ Vue cartographique                                                  }
{ ------------------------------------------------------------------ }

Var
 VCX,VCY:Double;           { Centre de la fenetre en pixels }
 VX1,VY1,VX2,VY2:Double;   { Etendue visible dans le SCR du projet }
 ScPts:PPtArr;
 ScCap:LongInt;
 ScEnds:PLongArr;
 ScEndCap:LongInt;
 ScN,ScParts:LongInt;
 InHistMove:Boolean;

Procedure UpdateView;
Var
 W,H:Double;
Begin
 W:=ClipR-ClipL+1;
 H:=ClipB-ClipT+1;
 VCX:=ClipL+W/2;
 VCY:=ClipT+H/2;
 VX1:=CX-(W/2)*UPP;VX2:=CX+(W/2)*UPP;
 VY1:=CY-(H/2)*UPP;VY2:=CY+(H/2)*UPP;
End;

Procedure SetupCanvas;
Begin
 SetClip(0,0,CanW-1,CanH-1);
 UpdateView;
End;

Function MapToPxX(X:Double):Double;
Begin
 MapToPxX:=VCX+(X-CX)/UPP;
End;

Function MapToPxY(Y:Double):Double;
Begin
 MapToPxY:=VCY-(Y-CY)/UPP;
End;

Function PxToMapX(X:Double):Double;
Begin
 PxToMapX:=CX+(X-VCX)*UPP;
End;

Function PxToMapY(Y:Double):Double;
Begin
 PxToMapY:=CY-(Y-VCY)*UPP;
End;

Procedure PushView;
Var
 I:Integer;
Begin
 If InHistMove Then Exit;
 If HistPos<HistN Then HistN:=HistPos;
 If HistN>=MaxHist Then Begin
  For I:=2 to HistN do Hist[I-1]:=Hist[I];
  Dec(HistN);
 End;
 Inc(HistN);
 Hist[HistN].X:=CX;Hist[HistN].Y:=CY;Hist[HistN].U:=UPP;
 HistPos:=HistN;
End;

Procedure SetView(X,Y,U:Double);
Begin
 CX:=X;CY:=Y;UPP:=U;
 If UPP<1E-9 Then UPP:=1E-9;
 If UPP>1E8 Then UPP:=1E8;
 UpdateView;
 PushView;
End;

Procedure ZoomToExtent(X1,Y1,X2,Y2:Double);
Var
 W,H,U,UX,UY,Pad:Double;
Begin
 W:=ClipR-ClipL+1;
 H:=ClipB-ClipT+1;
 If X2<X1 Then Begin U:=X1;X1:=X2;X2:=U;End;
 If Y2<Y1 Then Begin U:=Y1;Y1:=Y2;Y2:=U;End;
 If ProjCrsId=crs4326 Then Pad:=0.05 Else Pad:=500;
 If(X2-X1<Pad/100)and(Y2-Y1<Pad/100)Then Begin
  X1:=X1-Pad;X2:=X2+Pad;Y1:=Y1-Pad;Y2:=Y2+Pad;
 End;
 UX:=(X2-X1)/W;
 UY:=(Y2-Y1)/H;
 If UX>UY Then U:=UX Else U:=UY;
 SetView((X1+X2)/2,(Y1+Y2)/2,U*1.06);
End;

Procedure ZoomWorld;
Begin
 If ProjCrsId=crs3857 Then ZoomToExtent(-20037508,-20037508,20037508,
   20037508) Else
 If ProjCrsId=crs4326 Then ZoomToExtent(-180,-90,180,90)
                      Else ZoomToExtent(-1000,-1000,1000,1000);
End;

Function ZoomAllExtent(Var X1,Y1,X2,Y2:Double;OnlyVisible:Boolean):Boolean;
Var
 I:Integer;
 A,B,C,D:Double;
 Any:Boolean;
Begin
 Any:=False;
 For I:=1 to NLay do
  If(Lay^[I].Visible or Not OnlyVisible)and Lay^[I].HasExt Then Begin
   LayerProjExtent(Lay^[I],A,B,C,D);
   If Any Then Begin
    X1:=MinD(X1,A);Y1:=MinD(Y1,B);X2:=MaxD(X2,C);Y2:=MaxD(Y2,D);
   End
    Else
   Begin
    X1:=A;Y1:=B;X2:=C;Y2:=D;
    Any:=True;
   End;
  End;
 ZoomAllExtent:=Any;
End;

Procedure ZoomAll;
Var
 X1,Y1,X2,Y2:Double;
Begin
 If ZoomAllExtent(X1,Y1,X2,Y2,True)Then ZoomToExtent(X1,Y1,X2,Y2)
                                   Else ZoomWorld;
End;

Procedure ZoomLayerIdx(I:Integer);
Var
 X1,Y1,X2,Y2:Double;
Begin
 If(I<1)or(I>NLay)Then Exit;
 If Not Lay^[I].HasExt Then Exit;
 LayerProjExtent(Lay^[I],X1,Y1,X2,Y2);
 ZoomToExtent(X1,Y1,X2,Y2);
End;

Function SelectionExtent(Var X1,Y1,X2,Y2:Double):Boolean;
Var
 I:Integer;
 J:LongInt;
 F:PFeature;
 A,B,C,D:Double;
 Any:Boolean;
Begin
 Any:=False;
 For I:=1 to NLay do
  If Lay^[I].Kind=lkVector Then
   For J:=1 to Lay^[I].NF do Begin
    F:=Lay^[I].Feats^[J];
    If F^.Sel and(F^.Kind<>gkNone)Then Begin
     A:=F^.MinX;B:=F^.MinY;C:=F^.MaxX;D:=F^.MaxY;
     TransformToProj(Lay^[I],A,B);
     TransformToProj(Lay^[I],C,D);
     If Any Then Begin
      X1:=MinD(X1,MinD(A,C));Y1:=MinD(Y1,MinD(B,D));
      X2:=MaxD(X2,MaxD(A,C));Y2:=MaxD(Y2,MaxD(B,D));
     End
      Else
     Begin
      X1:=MinD(A,C);Y1:=MinD(B,D);X2:=MaxD(A,C);Y2:=MaxD(B,D);
      Any:=True;
     End;
    End;
   End;
 SelectionExtent:=Any;
End;

Procedure ApplyHist(P:Integer);
Begin
 If(P<1)or(P>HistN)Then Exit;
 HistPos:=P;
 CX:=Hist[P].X;CY:=Hist[P].Y;UPP:=Hist[P].U;
 UpdateView;
End;

Procedure ZoomFactor(F:Double);
Begin
 SetView(CX,CY,UPP*F);
End;

Procedure PanBy(DXpx,DYpx:Double);
Begin
 SetView(CX+DXpx*UPP,CY-DYpx*UPP,UPP);
End;

{ Echelle approximative (denominateur) pour un ecran de 96 dpi }
Function ScaleDenom:Double;
Var
 Mpp,Lat,X,Y:Double;
Begin
 If ProjCrsId=crs4326 Then Mpp:=UPP*111319.49*Cos(CY*Pi/180) Else
 If ProjCrsId=crs3857 Then Begin
  X:=CX;Y:=CY;
  XfPt(crs3857,crs4326,X,Y);
  Lat:=Y;
  Mpp:=UPP*Cos(Lat*Pi/180);
 End
  Else Mpp:=UPP;
 ScaleDenom:=Mpp*96/0.0254;
End;

Function MetersPerPixel:Double;
Begin
 MetersPerPixel:=ScaleDenom*0.0254/96;
End;

Function CoordStr(X,Y:Double):String;
Begin
 If ProjCrsId=crs4326 Then CoordStr:=RealStr(X,5)+','+RealStr(Y,5) Else
 If ProjCrsId=crs3857 Then CoordStr:=RealStr(X,1)+','+RealStr(Y,1)
                      Else CoordStr:=RealStr(X,2)+','+RealStr(Y,2);
End;

{ ------------------------------------------------------------------ }
{ Rendu                                                               }
{ ------------------------------------------------------------------ }

Procedure EnsureScr(NP,NPa:LongInt);
Begin
 If NP>ScCap Then Begin
  If ScPts<>Nil Then FreeMem(ScPts,ScCap*SizeOf(TPt));
  ScCap:=NP+NP div 2+16;
  If ScCap>MaxPtsF+1 Then ScCap:=MaxPtsF+1;
  GetMem(ScPts,ScCap*SizeOf(TPt));
 End;
 If NPa>ScEndCap Then Begin
  If ScEnds<>Nil Then FreeMem(ScEnds,ScEndCap*SizeOf(LongInt));
  ScEndCap:=NPa+NPa div 2+16;
  If ScEndCap>MaxPartsF+1 Then ScEndCap:=MaxPartsF+1;
  GetMem(ScEnds,ScEndCap*SizeOf(LongInt));
 End;
End;

{ Projette les sommets d'une entite en pixels (sommets voisins fusionnes) }
Procedure FeatToScreen(Var L:TLayer;F:PFeature);
Var
 P,I,A,B:LongInt;
 X,Y,SX,SY,LX,LY:Double;
 Need,First:Boolean;
Begin
 EnsureScr(F^.NPts,F^.NParts);
 Need:=L.CrsId<>ProjCrsId;
 ScN:=0;ScParts:=0;
 For P:=0 to F^.NParts-1 do Begin
  If P=0 Then A:=0 Else A:=F^.Ends^[P-1];
  B:=F^.Ends^[P];
  First:=True;
  LX:=0;LY:=0;
  For I:=A to B-1 do Begin
   X:=F^.Pts^[I].X;Y:=F^.Pts^[I].Y;
   If Need Then XfPt(L.CrsId,ProjCrsId,X,Y);
   SX:=VCX+(X-CX)/UPP;
   SY:=VCY-(Y-CY)/UPP;
   If First or(Abs(SX-LX)>=0.5)or(Abs(SY-LY)>=0.5)or(I=B-1)Then Begin
    ScPts^[ScN].X:=SX;ScPts^[ScN].Y:=SY;
    Inc(ScN);
    LX:=SX;LY:=SY;
    First:=False;
   End;
  End;
  ScEnds^[ScParts]:=ScN;
  Inc(ScParts);
 End;
End;

Procedure FillScreenPoly(C:Byte);
Var
 Y,YMin,YMax,P,I,A,B,J,N,K:LongInt;
 MnY,MxY,Yc,X1,Y1,X2,Y2,T:Double;
 XA,XB:LongInt;
Begin
 MnY:=1E300;MxY:=-1E300;
 For I:=0 to ScN-1 do Begin
  If ScPts^[I].Y<MnY Then MnY:=ScPts^[I].Y;
  If ScPts^[I].Y>MxY Then MxY:=ScPts^[I].Y;
 End;
 If(MxY<ClipT)or(MnY>ClipB)Then Exit;
 If MnY<ClipT Then MnY:=ClipT;
 If MxY>ClipB+1 Then MxY:=ClipB+1;
 YMin:=Trunc(MnY);
 YMax:=Trunc(MxY)+1;
 If YMax>ClipB Then YMax:=ClipB;
 For Y:=YMin to YMax do Begin
  Yc:=Y+0.5;
  N:=0;
  A:=0;
  For P:=0 to ScParts-1 do Begin
   B:=ScEnds^[P];
   If B-A>=2 Then
    For I:=A to B-1 do Begin
     If I=B-1 Then J:=A Else J:=I+1;
     Y1:=ScPts^[I].Y;Y2:=ScPts^[J].Y;
     If(Y1<=Yc)<>(Y2<=Yc)Then Begin
      X1:=ScPts^[I].X;X2:=ScPts^[J].X;
      If N<=MaxCross Then Begin
       XCross[N]:=X1+(Yc-Y1)/(Y2-Y1)*(X2-X1);
       Inc(N);
      End;
     End;
    End;
   A:=B;
  End;
  { Tri par insertion }
  For I:=1 to N-1 do Begin
   T:=XCross[I];
   K:=I-1;
   While(K>=0)and(XCross[K]>T)do Begin
    XCross[K+1]:=XCross[K];
    Dec(K);
   End;
   XCross[K+1]:=T;
  End;
  K:=0;
  While K+1<N do Begin
   If(XCross[K+1]>=ClipL)and(XCross[K]<=ClipR+1)Then Begin
    If XCross[K]<ClipL-1 Then XCross[K]:=ClipL-1;
    If XCross[K+1]>ClipR+2 Then XCross[K+1]:=ClipR+2;
    XA:=Trunc(XCross[K]+0.5);
    XB:=Trunc(XCross[K+1]-0.5);
    If XB<XA Then XB:=XA;
    SHLine(XA,XB,Y,C);
   End;
   K:=K+2;
  End;
 End;
End;

Procedure OutlineScreen(C:Byte;Closed:Boolean);
Var
 P,I,A,B:LongInt;
Begin
 A:=0;
 For P:=0 to ScParts-1 do Begin
  B:=ScEnds^[P];
  If(B-A=1)and(Abs(ScPts^[A].X)<1E7)and(Abs(ScPts^[A].Y)<1E7)Then
    SPix(Round(ScPts^[A].X),Round(ScPts^[A].Y),C);
  For I:=A to B-2 do
   SLineD(ScPts^[I].X,ScPts^[I].Y,ScPts^[I+1].X,ScPts^[I+1].Y,C);
  If Closed and(B-A>2)Then
   SLineD(ScPts^[B-1].X,ScPts^[B-1].Y,ScPts^[A].X,ScPts^[A].Y,C);
  A:=B;
 End;
End;

Procedure DrawPointMark(X,Y:Double;Fill,Edge:Byte);
Var
 IX,IY:LongInt;
Begin
 If(Abs(X)>1E7)or(Abs(Y)>1E7)Then Exit;
 IX:=Round(X);IY:=Round(Y);
 If(IX<ClipL-3)or(IX>ClipR+3)or(IY<ClipT-3)or(IY>ClipB+3)Then Exit;
 SBar(IX-2,IY-2,IX+2,IY+2,Fill);
 SLineI(IX-3,IY-3,IX+3,IY-3,Edge);
 SLineI(IX-3,IY+3,IX+3,IY+3,Edge);
 SLineI(IX-3,IY-3,IX-3,IY+3,Edge);
 SLineI(IX+3,IY-3,IX+3,IY+3,Edge);
End;

Function FeatInView(Var L:TLayer;F:PFeature):Boolean;
Var
 A,B,C,D:Double;
Begin
 A:=F^.MinX;B:=F^.MinY;C:=F^.MaxX;D:=F^.MaxY;
 If L.CrsId<>ProjCrsId Then Begin
  XfPt(L.CrsId,ProjCrsId,A,B);
  XfPt(L.CrsId,ProjCrsId,C,D);
 End;
 FeatInView:=(C>=VX1)and(A<=VX2)and(D>=VY1)and(B<=VY2);
End;

Procedure DrawFeatureScr(Var L:TLayer;F:PFeature;Sel:Boolean);
Var
 Fc,Lc:Byte;
 I:LongInt;
Begin
 If Sel Then Begin
  Fc:=Yellow;Lc:=Red;
 End
  Else
 Begin
  Fc:=L.Color;Lc:=LayerDark[L.Color and 15];
 End;
 FeatToScreen(L,F);
 Case F^.Kind of
  gkPoint:Begin
   For I:=0 to ScN-1 do DrawPointMark(ScPts^[I].X,ScPts^[I].Y,Fc,Lc);
  End;
  gkLine:Begin
   If Sel Then OutlineScreen(Red,False) Else OutlineScreen(Lc,False);
  End;
  gkPoly:Begin
   If L.Fill or Sel Then FillScreenPoly(Fc);
   OutlineScreen(Lc,True);
  End;
 End;
End;

Function RampColor(T:Double):Byte;
Const
 Ramp:Array[0..9]of Byte=(Blue,LightBlue,Cyan,LightCyan,LightGreen,Green,
   Yellow,Brown,LightRed,White);
Var
 I:Integer;
Begin
 If T<0 Then T:=0;
 If T>0.9999 Then T:=0.9999;
 I:=Trunc(T*10);
 RampColor:=Ramp[I];
End;

Procedure DrawRaster(Var L:TLayer);
Var
 PX,PY,C,R:LongInt;
 X,Y,XX,YY,V,Rng:Double;
 Need:Boolean;
Begin
 If L.RData=Nil Then Exit;
 Need:=L.CrsId<>ProjCrsId;
 Rng:=L.RMax-L.RMin;
 If Rng<=0 Then Rng:=1;
 For PY:=ClipT to ClipB do Begin
  WkYield;
  If WkStop Then Exit;
  Y:=CY-(PY+0.5-VCY)*UPP;
  For PX:=ClipL to ClipR do Begin
   X:=CX+(PX+0.5-VCX)*UPP;
   XX:=X;YY:=Y;
   If Need Then XfPt(ProjCrsId,L.CrsId,XX,YY);
   If(Abs(XX)>1E12)or(Abs(YY)>1E12)or(L.RCell<=0)Then Begin
    C:=-1;R:=-1;
   End
    Else Begin
    V:=(XX-L.RX0)/L.RCell;
    If(V>-1E9)and(V<1E9)Then C:=Trunc(V) Else C:=-1;
    V:=(L.RY0-YY)/L.RCell;
    If(V>-1E9)and(V<1E9)Then R:=Trunc(V) Else R:=-1;
   End;
   If(XX>=L.RX0)and(YY<=L.RY0)and(C>=0)and(C<L.RW)and(R>=0)and(R<L.RH)Then Begin
    V:=L.RData^[R*L.RW+C];
    If V>-1E29 Then SPix(PX,PY,RampColor((V-L.RMin)/Rng));
   End;
  End;
 End;
End;

Procedure DrawGrid;
Var
 Raw,Mag,Step,V,Lo,Hi:Double;
 K:Integer;
 P:Double;
Begin
 Raw:=90*UPP;
 If Raw<=0 Then Exit;
 Mag:=Exp(Ln(10)*Int(Ln(Raw)/Ln(10)));
 If Raw<Mag Then Mag:=Mag/10;
 If Raw<=Mag Then Step:=Mag Else
 If Raw<=2*Mag Then Step:=2*Mag Else
 If Raw<=5*Mag Then Step:=5*Mag
                Else Step:=10*Mag;
 Lo:=VX1;Hi:=VX2;
 V:=Int(Lo/Step)*Step;
 K:=0;
 While(V<=Hi)and(K<200)do Begin
  P:=MapToPxX(V);
  SLineD(P,ClipT,P,ClipB,LightGray);
  V:=V+Step;
  Inc(K);
 End;
 Lo:=VY1;Hi:=VY2;
 V:=Int(Lo/Step)*Step;
 K:=0;
 While(V<=Hi)and(K<200)do Begin
  P:=MapToPxY(V);
  SLineD(ClipL,P,ClipR,P,LightGray);
  V:=V+Step;
  Inc(K);
 End;
End;

Procedure DrawLabels(Var L:TLayer);
Var
 I,Cnt:LongInt;
 F:PFeature;
 S:String;
 X,Y:Double;
 TX,TY:LongInt;
Begin
 If Not GuiMode or(L.LblFld<1)or(LblOut=Nil)Then Exit;
 Cnt:=LblN;
 For I:=1 to L.NF do Begin
  If Cnt>=MaxLbl Then Exit;
  If WkStop Then Exit;
  F:=L.Feats^[I];
  If(F^.Kind<>gkNone)and FeatInView(L,F)Then Begin
   S:=FeatAttr(L,F,L.LblFld);
   If S<>'' Then Begin
    S:=Copy(S,1,24);
    If F^.Kind=gkPoint Then Begin
     X:=F^.Pts^[0].X;Y:=F^.Pts^[0].Y;
     If L.CrsId<>ProjCrsId Then XfPt(L.CrsId,ProjCrsId,X,Y);
     TX:=Round(MapToPxX(X))+6;
     TY:=Round(MapToPxY(Y))-3;
    End
     Else
    Begin
     X:=(F^.MinX+F^.MaxX)/2;Y:=(F^.MinY+F^.MaxY)/2;
     If L.CrsId<>ProjCrsId Then XfPt(L.CrsId,ProjCrsId,X,Y);
     TX:=Round(MapToPxX(X))-Length(S)*4;
     TY:=Round(MapToPxY(Y))-4;
    End;
    If(TX>=ClipL)and(TX+Length(S)*8<=ClipR)and(TY>=ClipT)and(TY+
      8<=ClipB)Then Begin
     Inc(Cnt);
     LblOut^[Cnt].X:=TX;
     LblOut^[Cnt].Y:=TY;
     LblOut^[Cnt].S:=S;
     LblN:=Cnt;
    End;
   End;
  End;
 End;
End;

Procedure DrawMeasure;
Var
 I:Integer;
 X,Y,PX,PY:Double;
Begin
 PX:=0;PY:=0;
 For I:=1 to MeasN do Begin
  X:=MapToPxX(MeasPts[I].X);
  Y:=MapToPxY(MeasPts[I].Y);
  If I>1 Then SLineD(PX,PY,X,Y,Red);
  DrawPointMark(X,Y,Red,Black);
  PX:=X;PY:=Y;
 End;
End;

Procedure RenderMap;
Var
 I:Integer;
 J:LongInt;
 F:PFeature;
Begin
 UpdateView;
 SBar(ClipL,ClipT,ClipR,ClipB,Background);
 If ShowGrid Then DrawGrid;
 For I:=NLay downto 1 do
  If Lay^[I].Visible Then Begin
   WkProgress:=((NLay-I)*100)div NLay;
   If Lay^[I].Kind=lkRaster Then DrawRaster(Lay^[I]) Else Begin
    For J:=1 to Lay^[I].NF do Begin
     If(J and 31)=0 Then Begin
      WkYield;
      If WkStop Then Exit;
     End;
     F:=Lay^[I].Feats^[J];
     If(F^.Kind<>gkNone)and Not F^.Sel and FeatInView(Lay^[I],
       F)Then DrawFeatureScr(Lay^[I],F,False);
    End;
    For J:=1 to Lay^[I].NF do Begin
     If(J and 255)=0 Then Begin
      WkYield;
      If WkStop Then Exit;
     End;
     F:=Lay^[I].Feats^[J];
     If(F^.Kind<>gkNone)and F^.Sel and FeatInView(Lay^[I],
       F)Then DrawFeatureScr(Lay^[I],F,True);
    End;
   End;
  End;
 LblN:=0;
 If ShowLabels Then
  For I:=1 to NLay do
   If Lay^[I].Visible and(Lay^[I].Kind=lkVector)Then DrawLabels(Lay^[I]);
 If(MeasN>0)and Not GuiMode Then DrawMeasure;
End;

{ Rendu hors ecran dans OffBuf (largeur W, hauteur H) ; l'etendue est celle du
  projet (UseExt faux) ou celle donnee dans le SCR du projet }
Function RenderOffscreen(W,H:LongInt;UseExt:Boolean;EX1,EY1,EX2,
  EY2:Double):Boolean;
Var
 SvL,SvT,SvR,SvB:LongInt;
 SvCX,SvCY,SvU:Double;
 X1,Y1,X2,Y2,Pad:Double;
 Have,SvG:Boolean;
Begin
 RenderOffscreen:=False;
 If(W<16)or(H<16)or(W*H>MaxOff)Then Begin
  LoadErr:='Dimensions de l''image invalides ou trop grandes';
  Exit;
 End;
 GetMem(OffBuf,W*H);
 If OffBuf=Nil Then Begin
  LoadErr:='M'#130'moire insuffisante';
  Exit;
 End;
 OffW:=W;OffH:=H;
 FillChar(OffBuf^,W*H,Background);
 SvL:=ClipL;SvT:=ClipT;SvR:=ClipR;SvB:=ClipB;
 SvCX:=CX;SvCY:=CY;SvU:=UPP;
 SvG:=GuiMode;
 GuiMode:=False;
 OffFlip:=False;
 OffScr:=True;
 SetClip(0,0,W-1,H-1);
 If UseExt Then Begin
  X1:=EX1;Y1:=EY1;X2:=EX2;Y2:=EY2;
  Have:=True;
  Pad:=1;
 End
  Else
 Begin
  Have:=ZoomAllExtent(X1,Y1,X2,Y2,True);
  Pad:=1.06;
  If Have Then Begin
   If ProjCrsId=crs4326 Then Begin
    If(X2-X1<0.0001)and(Y2-Y1<0.0001)Then Begin
     X1:=X1-0.05;X2:=X2+0.05;Y1:=Y1-0.05;Y2:=Y2+0.05;
    End;
   End;
  End;
 End;
 If Have Then Begin
  CX:=(X1+X2)/2;
  CY:=(Y1+Y2)/2;
  If(X2-X1)/W>(Y2-Y1)/H Then UPP:=(X2-X1)/W*Pad Else UPP:=(Y2-Y1)/H*Pad;
  If UPP<=0 Then UPP:=1;
 End
  Else
 Begin
  CX:=0;CY:=0;
  If ProjCrsId=crs4326 Then UPP:=360/W Else UPP:=40000000/W;
 End;
 UpdateView;
 RenderMap;
 OffScr:=False;
 GuiMode:=SvG;
 SetClip(SvL,SvT,SvR,SvB);
 CX:=SvCX;CY:=SvCY;UPP:=SvU;
 UpdateView;
 RenderOffscreen:=True;
End;

Procedure FreeOffscreen;
Begin
 If OffBuf<>Nil Then FreeMem(OffBuf,OffW*OffH);
 OffBuf:=Nil;
End;
{ ------------------------------------------------------------------ }
{ Interface : primitives                                              }
{ ------------------------------------------------------------------ }
{ Presentation Manager : dessin et boites de dialogue                 }
{ ------------------------------------------------------------------ }

Type
 POrdArr=^TOrdArr;
 TOrdArr=Array[1..MaxFeat]of LongInt;

Var
 CliW,CliH:LongInt;        { taille de la zone cliente }
 ModalDepth:LongInt;
 PsH:LongInt;              { espace de presentation du dessin en cours }
 { fil de travail }
 WkState:LongInt;          { 0 libre, 1 au travail, 2 termine (a recueillir) }
 WkJob:LongInt;
 WkQuit:Boolean;
 WkTid:LongInt;
 WkOk:Boolean;
 LoadBusy:Boolean;         { lecture en cours : les couches ne sont pas lisibles }

Const
 jkRender=1; jkProject=2; jkFiles=3; jkResults=4; jkExport=5;

{ Glyphes absents de la police de PM : lettre sans accent }
Function PmChar(C:LongInt):LongInt;
Begin
 Case C of
  $B5,$B6,$B7,$C7:PmChar:=65;
  $C6:PmChar:=97;
  $D2,$D3,$D4:PmChar:=69;
  $D5:PmChar:=105;
  $D6,$D7,$D8,$DE:PmChar:=73;
  $E0,$E2,$E3,$E5,$9D:PmChar:=79;
  $E4,$9B:PmChar:=111;
  $E9,$EA,$EB:PmChar:=85;
  $EC:PmChar:=121;
  $ED:PmChar:=89;
  $9E:PmChar:=120;
  $B8,$BD:PmChar:=99;
  $CF:PmChar:=36;
  Else PmChar:=C;
 End;
End;

Function PmFix(S:String):String;
Var
 K:Integer;
Begin
 For K:=1 to Length(S)do
  If Ord(S[K])>=128 Then S[K]:=Chr(PmChar(Ord(S[K])));
 PmFix:=S;
End;

Function VgaRGB(I:LongInt):LongInt;
Begin
 I:=I and 15;
 VgaRGB:=(LongInt(VgaPal[I,0])shl 16)or(LongInt(VgaPal[I,1])shl 8)or VgaPal[I,2];
End;

{ Coordonnees comptees depuis le haut (PaintH : hauteur de la fenetre) }
Procedure Bar(X1,Y1,X2,Y2,C:LongInt);
Var
 P:Array[0..1]of LongInt;
Begin
 If(X2<=X1)or(Y2<=Y1)Then Exit;
 GpiSetColor(PsH,C);
 P[0]:=X1;P[1]:=PaintH-Y2;
 GpiMove(PsH,LongInt(@P));
 P[0]:=X2-1;P[1]:=PaintH-Y1-1;
 GpiBox(PsH,3,LongInt(@P),0,0);
End;

Procedure Lin(X1,Y1,X2,Y2,C:LongInt);
Var
 P:Array[0..1]of LongInt;
Begin
 GpiSetColor(PsH,C);
 P[0]:=X1;P[1]:=PaintH-1-Y1;
 GpiMove(PsH,LongInt(@P));
 P[0]:=X2;P[1]:=PaintH-1-Y2;
 GpiLine(PsH,LongInt(@P));
End;

Procedure Rect(X1,Y1,X2,Y2,C:LongInt);
Begin
 Lin(X1,Y1,X2,Y1,C);
 Lin(X2,Y1,X2,Y2,C);
 Lin(X2,Y2,X1,Y2,C);
 Lin(X1,Y2,X1,Y1,C);
End;

{ Relief de Warp 3 : saillant ou creux }
Procedure Bevel(X1,Y1,X2,Y2:LongInt;Raised:Boolean);
Begin
 If Raised Then Begin
  Lin(X1,Y1,X2-1,Y1,ClrHi);
  Lin(X1,Y1,X1,Y2-1,ClrHi);
  Lin(X1,Y2,X2,Y2,ClrBlack);
  Lin(X2,Y1,X2,Y2,ClrBlack);
  Lin(X1+1,Y2-1,X2-1,Y2-1,ClrShadow);
  Lin(X2-1,Y1+1,X2-1,Y2-1,ClrShadow);
 End
  Else
 Begin
  Lin(X1,Y1,X2,Y1,ClrShadow);
  Lin(X1,Y1,X1,Y2,ClrShadow);
  Lin(X1+1,Y1+1,X2-1,Y1+1,ClrBlack);
  Lin(X1+1,Y1+1,X1+1,Y2-1,ClrBlack);
  Lin(X1,Y2,X2,Y2,ClrHi);
  Lin(X2,Y1,X2,Y2,ClrHi);
 End;
End;

{ Texte (police 8 x 16) ; Y : haut de la ligne }
Procedure Txt(X,Y:LongInt;S:String;C:LongInt);
Var
 P:Array[0..1]of LongInt;
Begin
 If S='' Then Exit;
 S:=PmFix(S);
 PutZ(LongInt(@TxtBuf),S);
 GpiSetColor(PsH,C);
 P[0]:=X;P[1]:=PaintH-Y-12;
 GpiCharStringAt(PsH,LongInt(@P),Length(S),LongInt(@TxtBuf));
End;

{ Texte coupe a W points }
Function Fit(S:String;W:LongInt):String;
Var
 N:LongInt;
Begin
 N:=W div 8;
 If N<1 Then N:=0;
 If Length(S)>N Then Begin
  If N>3 Then S:=Copy(S,1,N-2)+'..' Else S:=Copy(S,1,N);
 End;
 Fit:=S;
End;

{ Zone a redessiner (coordonnees depuis le haut) }
Procedure InvalTop(X1,Y1,X2,Y2:LongInt);
Var
 R:Array[0..3]of LongInt;
Begin
 If Client=0 Then Exit;
 R[0]:=X1;R[1]:=CliH-Y2;R[2]:=X2;R[3]:=CliH-Y1;
 WinInvalidateRect(Client,LongInt(@R),0);
End;

Procedure InvalStatus;
Begin
 InvalTop(0,CliH-StatH,CliW,CliH);
End;

Procedure InvalTools;
Begin
 InvalTop(0,0,CliW,ToolH);
End;

Procedure InvalPanel;
Begin
 InvalTop(0,ToolH,PanelW,CliH-StatH);
End;

Procedure SetMsg(Const S:String);
Begin
 StatusMsg:=S;
 InvalStatus;
End;

Procedure Beep;
Begin
 DosBeep(880,60);
End;

{ ------------------------------------------------------------------ }
{ Boites de message                                                   }
{ ------------------------------------------------------------------ }

Function NlText(S:String):String;
Var
 K:Integer;
Begin
 For K:=1 to Length(S)do If S[K]='|' Then S[K]:=#10;
 NlText:=PmFix(S);
End;

Procedure MsgBox(Const Title,Text:String);
Begin
 WinMessageBox(HWND_DESKTOP,Frame,Z(NlText(Text)),Z2(PmFix(Title)),0,MB_OK or MB_ICONINFO or MB_MOVEABLE);
End;

Procedure MsgErr(Const Title,Text:String);
Begin
 WinMessageBox(HWND_DESKTOP,Frame,Z(NlText(Text)),Z2(PmFix(Title)),0,MB_OK or MB_ICONERROR or MB_MOVEABLE);
End;

Function AskYesNo(Const Title,Text:String):Boolean;
Begin
 AskYesNo:=WinMessageBox(HWND_DESKTOP,Frame,Z(NlText(Text)),Z2(PmFix(Title)),0,
   MB_YESNO or MB_ICONQUESTION or MB_MOVEABLE)=MBID_YES;
End;

{ ------------------------------------------------------------------ }
{ Boites de dialogue : controles de PM dans une fenetre grise          }
{ ------------------------------------------------------------------ }

Const
 MaxDC=24;
 dmNone=0; dmPick=1; dmForm=2; dmFile=3; dmProps=4; dmView=5; dmAbout=6;

Var
 DlgFrm,DlgWnd,DlgW,DlgH,DlgRes,DFirst,DlgMode:LongInt;
 DlgDone:Boolean;
 DlgPlace:LongInt;
 DCtl,DKind:Array[0..MaxDC-1]of LongInt;
 DVal:Array[0..MaxDC-1]of String;
 DLs:Array[0..MaxDC-1]of LongInt;
 DChk:Array[0..MaxDC-1]of Boolean;

Procedure Gray(H:LongInt);
Var
 C:LongInt;
Begin
 C:=15;
 WinSetPresParam(H,4,4,LongInt(@C));
End;

Function CtlText(H:LongInt):String;
Begin
 FillChar(TxtBuf,260,0);
 WinQueryWindowText(H,255,LongInt(@TxtBuf));
 CtlText:=GetZ(LongInt(@TxtBuf));
End;

Procedure SetText(H:LongInt;S:String);
Begin
 WinSetWindowText(H,Z(PmFix(S)));
End;

Function DlgCreate(Title:String;W,H:LongInt):Boolean;
Var
 Rc:Array[0..3]of LongInt;
 Fl,Fw,Fh,K,Sx,Sy,X,Y:LongInt;
Begin
 DlgDone:=False;DlgRes:=2;
 DlgW:=W;DlgH:=H;DFirst:=-1;
 For K:=0 to MaxDC-1 do Begin
  DCtl[K]:=0;DVal[K]:='';DChk[K]:=False;DKind[K]:=0;DLs[K]:=-1;
 End;
 Fl:=FCF_TITLEBAR or FCF_SYSMENU or FCF_DLGBORDER;
 DlgWnd:=0;
 PutZ(LongInt(@NameZ2),'CartDlg');
 DlgFrm:=WinCreateStdWindow(HWND_DESKTOP,0,LongInt(@Fl),LongInt(@NameZ2),Z(PmFix(Title)),0,0,0,
   LongInt(@DlgWnd));
 DlgCreate:=DlgFrm<>0;
 If DlgFrm=0 Then Exit;
 Rc[0]:=0;Rc[1]:=0;Rc[2]:=W;Rc[3]:=H;
 WinCalcFrameRect(DlgFrm,LongInt(@Rc),0);
 Fw:=Rc[2]-Rc[0];Fh:=Rc[3]-Rc[1];
 Sx:=WinQuerySysValue(HWND_DESKTOP,SV_CXSCREEN);
 Sy:=WinQuerySysValue(HWND_DESKTOP,SV_CYSCREEN);
 { place : 0 au centre, 1 en bas a droite, 2 en bas a gauche }
 If DlgPlace=1 Then Begin X:=Sx-Fw-4;Y:=34;End Else
 If DlgPlace=2 Then Begin X:=4;Y:=34;End Else
 Begin X:=(Sx-Fw)div 2;Y:=(Sy-Fh)div 2;End;
 DlgPlace:=0;
 WinSetWindowPos(DlgFrm,HWND_TOP,MaxI(0,X),MaxI(0,Y),Fw,Fh,
   SWP_SIZE or SWP_MOVE or SWP_ZORDER or SWP_SHOW or SWP_ACTIVATE);
End;

{ controle a X, Y (Y vers le bas depuis le haut de la boite) }
Function DMake(Cls:LongInt;T:String;Style,X,Y,W,H,Id:LongInt):LongInt;
Begin
 DMake:=WinCreateWindow(DlgWnd,Cls,Z(PmFix(T)),WS_VISIBLE or Style,X,DlgH-Y-H,W,H,DlgWnd,HWND_TOP,Id,0,0);
End;

Function DLabel(T:String;X,Y,W:LongInt):LongInt;
Var
 H:LongInt;
Begin
 H:=DMake(WC_STATIC,T,SS_TEXT or DT_VCENTER,X,Y,W,20,0);
 Gray(H);
 DLabel:=H;
End;

Procedure DEdit(Ix:LongInt;T:String;X,Y,W,Lim:LongInt);
Begin
 DCtl[Ix]:=DMake(WC_ENTRYFIELD,'',ES_AUTOSCROLL or ES_MARGIN or WS_TABSTOP,X,Y,W,22,100+Ix);
 WinSendMsg(DCtl[Ix],EM_SETTEXTLIMIT,Lim,0);
 SetText(DCtl[Ix],T);
 DKind[Ix]:=1;
 If DFirst<0 Then DFirst:=Ix;
End;

Procedure DCheck(Ix:LongInt;T:String;X,Y,W:LongInt;On:Boolean);
Begin
 DCtl[Ix]:=DMake(WC_BUTTON,T,BS_AUTOCHECKBOX or WS_TABSTOP,X,Y,W,20,100+Ix);
 Gray(DCtl[Ix]);
 WinSendMsg(DCtl[Ix],BM_SETCHECK,Ord(On),0);
 DKind[Ix]:=2;
End;

Procedure DList(Ix:LongInt;X,Y,W,H:LongInt);
Begin
 DCtl[Ix]:=DMake(WC_LISTBOX,'',WS_TABSTOP,X,Y,W,H,100+Ix);
 DKind[Ix]:=3;
 If DFirst<0 Then DFirst:=Ix;
End;

Procedure LAdd(H:LongInt;S:String);
Begin
 WinSendMsg(H,LM_INSERTITEM,-1,Z(PmFix(S)));
End;

Function LSel(H:LongInt):LongInt;
Begin
 LSel:=WinSendMsg(H,LM_QUERYSELECTION,-1,0);
End;

Procedure LSelect(H,I:LongInt);
Begin
 If I>=0 Then WinSendMsg(H,LM_SELECTITEM,I,1);
End;

Function DBtn(Id:LongInt;T:String;X,Y,W:LongInt):LongInt;
Begin
 DBtn:=DMake(WC_BUTTON,T,BS_PUSHBUTTON or WS_TABSTOP,X,Y,W,28,Id);
End;

{ boutons au bas de la boite, a gauche (comme dans OS/2) }
Procedure DButtons(OkText:String;Cancel:Boolean);
Var
 W:LongInt;
Begin
 W:=MaxI(90,Length(OkText)*8+24);
 DMake(WC_BUTTON,OkText,BS_PUSHBUTTON or BS_DEFAULT or WS_TABSTOP,10,DlgH-38,W,28,1);
 If Cancel Then DMake(WC_BUTTON,'Annuler',BS_PUSHBUTTON or WS_TABSTOP,18+W,DlgH-38,90,28,2);
End;

Procedure DlgCollect;
Var
 K:LongInt;
Begin
 For K:=0 to MaxDC-1 do
  If DCtl[K]<>0 Then Begin
   If DKind[K]=1 Then DVal[K]:=CtlText(DCtl[K]) Else
   If DKind[K]=2 Then DChk[K]:=WinSendMsg(DCtl[K],BM_QUERYCHECK,0,0)<>0 Else
   If DKind[K]=3 Then DLs[K]:=LSel(DCtl[K]);
  End;
End;

{ ---- donnees des boites particulieres ---- }
Var
 { liste de choix avec filtre }
 PkLines:PLineList;
 PkN:Integer;
 PkMap:Array[0..MaxLines]of Integer;
 PkShown:Integer;
 PkSel:Integer;
 PkFilter:Boolean;
 PkW,PkH:LongInt;
 { formulaire des parametres d'un algorithme }
 FPrm:Array[0..MaxParams-1]of TParam;
 FNP,FCur:Integer;
 FDesc1,FDesc2:LongInt;
 { boite de choix d'un fichier }
 FbDir,FbExts,FbRes:String;
 FbSave:Boolean;
 FbN:LongInt;
 FbItem:Array[0..499]of String[80];
 FbLbl:LongInt;
 FbAll:Boolean;

Function LowS(S:String):String;
Begin
 LowS:=StrLow(S);
End;

{ liste de choix : remplir selon le filtre }
Procedure PkFill;
Var
 I:Integer;
 F,S:String;
 H:LongInt;
Begin
 H:=DCtl[1];
 WinSendMsg(H,LM_DELETEALL,0,0);
 If PkFilter Then F:=StrUp(Trim(CtlText(DCtl[0]))) Else F:='';
 PkShown:=0;
 For I:=1 to PkN do Begin
  S:=PkLines^[I]^;
  If(F='')or(Pos(F,StrUp(S))>0)Then Begin
   PkMap[PkShown]:=I;
   Inc(PkShown);
   LAdd(H,S);
  End;
 End;
 If PkShown>0 Then Begin
  For I:=0 to PkShown-1 do
   If PkMap[I]=PkSel Then Begin
    LSelect(H,I);
    Exit;
   End;
  LSelect(H,0);
 End;
End;

{ formulaire : texte d'une ligne de la liste }
Function FLine(I:Integer):String;
Var
 S:String;
Begin
 S:=FPrm[I].Name;
 If FPrm[I].Req Then S:=S+' *';
 FLine:=PadR(S,24)+'= '+FPrm[I].Value;
End;

Procedure FShow(I:Integer);
Var
 S:String;
Begin
 If(I<0)or(I>=FNP)Then Exit;
 FCur:=-1;
 SetText(DCtl[2],FPrm[I].Value);
 FCur:=I;
 S:=FPrm[I].Desc+' (type : '+FPrm[I].Typ;
 If FPrm[I].Def<>'' Then S:=S+', d'#130'faut : '+FPrm[I].Def;
 S:=S+')';
 SetText(FDesc1,Copy(S,1,72));
 SetText(FDesc2,Copy(S,73,72));
End;

{ boite de fichiers }
Function FbMatch(N:String):Boolean;
Var
 E,X:String;
 K:Integer;
Begin
 FbMatch:=True;
 If FbAll or(FbExts='')Then Exit;
 E:=ExtOf(N);
 X:=';'+FbExts+';';
 FbMatch:=(E<>'')and(Pos(';'+E+';',X)>0);
End;

Procedure FbAdd(S:String);
Begin
 If FbN>499 Then Exit;
 FbItem[FbN]:=S;
 Inc(FbN);
 LAdd(DCtl[1],S);
End;

Procedure FbFill;
Var
 H,N,Rc,Off,A,K,Pass,Dsk,Map:LongInt;
 S:String;
 Buf:Array[0..4095]of Byte;
Begin
 WinSendMsg(DCtl[1],LM_DELETEALL,0,0);
 FbN:=0;
 If Length(FbDir)>3 Then FbAdd('[..]');
 For Pass:=1 to 2 do Begin
  H:=-1;N:=1;
  Rc:=DosFindFirst(Z(FbDir+'*.*'),LongInt(@H),$37,LongInt(@Buf),SizeOf(Buf),LongInt(@N),1);
  While(Rc=0)and(N>0)do Begin
   Off:=0;
   While N>0 do Begin
    A:=Buf[Off+24];
    S:='';
    For K:=0 to Buf[Off+28]-1 do
     If K<78 Then S:=S+Chr(Buf[Off+29+K]);
    If(S<>'.')and(S<>'..')Then Begin
     If Pass=1 Then Begin
      If(A and $10)<>0 Then FbAdd('['+S+']');
     End
      Else If((A and $10)=0)and FbMatch(S)Then FbAdd(S);
    End;
    Dec(N);
    K:=Buf[Off]or(Buf[Off+1]shl 8);
    If K=0 Then N:=0 Else Off:=Off+K;
   End;
   N:=1;
   Rc:=DosFindNext(H,LongInt(@Buf),SizeOf(Buf),LongInt(@N));
  End;
  If H<>-1 Then DosFindClose(H);
 End;
 Dsk:=0;Map:=0;
 If DosQueryCurrentDisk(LongInt(@Dsk),LongInt(@Map))=0 Then
  For K:=0 to 25 do
   If((Map shr K)and 1)<>0 Then FbAdd('[-'+Chr(65+K)+'-]');
 S:='Dossier : '+FbDir;
 If FbAll Then S:=S+'*.*' Else S:=S+'('+FbExts+')';
 SetText(FbLbl,Fit(S,DlgW-20));
End;

Procedure FbEnter(D:String);
Var
 K:LongInt;
Begin
 If D='..' Then Begin
  K:=Length(FbDir)-1;
  While(K>0)and(FbDir[K]<>'\')do Dec(K);
  If K>0 Then FbDir:=Copy(FbDir,1,K);
 End
  Else FbDir:=FbDir+D+'\';
 FbFill;
End;

Function FbChoose(S:String):Boolean;
Var
 R:Boolean;
 A,Sz:LongInt;
Begin
 R:=False;
 S:=Trim(S);
 If S='' Then
  Else
 If(Length(S)=5)and(Copy(S,1,2)='[-')and(Copy(S,4,2)='-]')Then Begin
  FbDir:=S[3]+':\';FbFill;
 End
  Else
 If(S[1]='[')and(S[Length(S)]=']')Then FbEnter(Copy(S,2,Length(S)-2))
  Else
 Begin
  If(Length(S)=2)and(S[2]=':')Then S:=S+'\';
  If(Pos(':',S)=0)and(S[1]<>'\')Then S:=FbDir+S Else
  If S[1]='\' Then S:=Copy(FbDir,1,2)+S;
  If S[Length(S)]='\' Then Begin
   FbDir:=S;FbFill;
  End
   Else
  Begin
   A:=PathAttr(S,Sz);
   If(A<>-1)and((A and $10)<>0)Then Begin
    FbDir:=S+'\';FbFill;
   End
    Else
   If(Not FbSave)and(A=-1)Then
    MsgErr(AppTitle,'Fichier introuvable : '+S)
   Else
   Begin
    FbRes:=S;
    R:=True;
   End;
  End;
 End;
 FbChoose:=R;
End;

Procedure PropShowNothing;
Begin
End;

{ evenements des controles d'une boite (Id, notification) }
Procedure DlgEvent(Id,Nt:LongInt);
Var
 I:LongInt;
 S:String;
Begin
 Case DlgMode of
  dmPick:Begin
   If(Id=100)and(Nt=EN_CHANGE)Then PkFill Else
   If(Id=101)and(Nt=LN_ENTER)Then WinPostMsg(DlgWnd,WM_COMMAND,1,0);
  End;
  dmView:Begin
   If(Id=100)and(Nt=LN_ENTER)Then WinPostMsg(DlgWnd,WM_COMMAND,1,0);
  End;
  dmForm:Begin
   If(Id=100)and(Nt=LN_SELECT)Then Begin
    I:=LSel(DCtl[0]);
    If I>=0 Then FShow(I);
   End
    Else
   If(Id=100)and(Nt=LN_ENTER)Then WinSetFocus(HWND_DESKTOP,DCtl[2])
    Else
   If(Id=102)and(Nt=EN_CHANGE)and(FCur>=0)Then Begin
    FPrm[FCur].Value:=CtlText(DCtl[2]);
    WinSendMsg(DCtl[0],LM_SETITEMTEXT,FCur,Z(PmFix(FLine(FCur))));
   End;
  End;
  dmFile:Begin
   If Id=101 Then Begin
    I:=LSel(DCtl[1]);
    If(I>=0)and(I<FbN)Then Begin
     If Nt=LN_ENTER Then Begin
      If FbChoose(FbItem[I])Then Begin
       DlgRes:=1;DlgDone:=True;
      End;
     End
      Else
     If(Nt=LN_SELECT)and(FbItem[I][1]<>'[')Then SetText(DCtl[0],FbItem[I]);
    End;
   End
    Else
   If(Id=102)and(Nt<>0)Then Begin
    FbAll:=WinSendMsg(DCtl[2],BM_QUERYCHECK,0,0)<>0;
    FbFill;
   End;
  End;
 End;
End;

{ bouton OK d'une boite particuliere : False garde la boite ouverte }
Function DlgOkHook:Boolean;
Var
 I:LongInt;
Begin
 DlgOkHook:=True;
 Case DlgMode of
  dmPick:Begin
   I:=LSel(DCtl[1]);
   If(I<0)or(I>=PkShown)Then DlgOkHook:=False Else PkSel:=PkMap[I];
  End;
  dmFile:Begin
   If Trim(CtlText(DCtl[0]))<>'' Then DlgOkHook:=FbChoose(CtlText(DCtl[0])) Else Begin
    I:=LSel(DCtl[1]);
    If(I>=0)and(I<FbN)Then DlgOkHook:=FbChoose(FbItem[I])
                      Else DlgOkHook:=False;
   End;
  End;
  dmForm:Begin
   If FCur>=0 Then FPrm[FCur].Value:=CtlText(DCtl[2]);
  End;
 End;
End;

{ Globe de la boite A propos (Y vers le bas) }
Procedure Globe(X,Y,R:LongInt);
Var
 K,W,R2:LongInt;
Begin
 R2:=R*R;
 For K:=-R to R do Begin
  W:=Round(Sqrt(R2-K*K));
  Lin(X-W,Y+K,X+W,Y+K,$3070E0);
 End;
 { continents (taches vertes) }
 For K:=-12 to 6 do Begin
  W:=Round(Sqrt(MaxI(0,144-K*K)))div 2+2;
  Lin(X-14-W div 2,Y+K-4,X-10+W,Y+K-4,$30A030);
 End;
 For K:=-6 to 14 do Begin
  W:=Round(Sqrt(MaxI(0,196-K*K)))div 2+1;
  Lin(X+6,Y+K+2,X+8+W,Y+K+2,$30A030);
 End;
 { meridiens et parallele }
 Lin(X-R,Y,X+R,Y,$104080);
 Lin(X,Y-R,X,Y+R,$104080);
 For K:=0 to 31 do Begin
  W:=Round(R*Cos(K*Pi/16));
  Lin(X+Round(R*Sin(K*Pi/16)),Y+Round(R*Cos(K*Pi/16)),X+Round(R*Sin((K+1)*Pi/16)),
    Y+Round(R*Cos((K+1)*Pi/16)),$000040);
  Lin(X+Round(R*0.5*Sin(K*Pi/16)),Y+Round(R*Cos(K*Pi/16)),X+Round(R*0.5*Sin((K+1)*Pi/16)),
    Y+Round(R*Cos((K+1)*Pi/16)),$104080);
 End;
End;

Function DlgProc(H,Msg,Mp1,Mp2:LongInt):LongInt;
Var
 Hps,Fl,Vk,SvP,SvH:LongInt;
 Rc:Array[0..3]of LongInt;
Begin
 DlgProc:=0;
 Case Msg of
  WM_PAINT:Begin
   Hps:=WinBeginPaint(H,0,0);
   If Hps<>0 Then Begin
    Rc[2]:=0;Rc[3]:=0;
    WinQueryWindowRect(H,LongInt(@Rc));
    SvP:=PsH;SvH:=PaintH;
    PsH:=Hps;PaintH:=Rc[3];
    GpiCreateLogColorTable(Hps,0,3,0,0,0);
    Bar(0,0,Rc[2],Rc[3],ClrFace);
    Lin(8,Rc[3]-48,Rc[2]-9,Rc[3]-48,ClrShadow);
    Lin(8,Rc[3]-47,Rc[2]-9,Rc[3]-47,ClrHi);
    If DlgMode=dmAbout Then Globe(44,52,30);
    WinEndPaint(Hps);
    PsH:=SvP;PaintH:=SvH;
   End;
  End;
  WM_ERASEBACKGROUND:DlgProc:=0;
  WM_COMMAND:Case Lo16(Mp1)of
   1:Begin
    If DlgOkHook Then Begin
     DlgCollect;
     DlgRes:=1;DlgDone:=True;
    End;
   End;
   2:Begin
    DlgRes:=2;DlgDone:=True;
   End;
   Else Begin
    DlgRes:=Lo16(Mp1);
    DlgCollect;
    DlgDone:=True;
   End;
  End;
  WM_CONTROL:DlgEvent(Lo16(Mp1),Hi16(Mp1));
  WM_CHAR:Begin
   Fl:=Lo16(Mp1);Vk:=Hi16(Mp2);
   DlgProc:=1;
   If((Fl and KC_KEYUP)<>0)or((Fl and KC_VIRTUALKEY)=0)Then
    DlgProc:=WinDefWindowProc(H,Msg,Mp1,Mp2)
   Else If(Vk=PVK_NEWLINE)or(Vk=PVK_ENTER)Then WinPostMsg(H,WM_COMMAND,1,0)
   Else If Vk=PVK_ESC Then WinPostMsg(H,WM_COMMAND,2,0)
   Else DlgProc:=WinDefWindowProc(H,Msg,Mp1,Mp2);
  End;
  WM_CLOSE:Begin
   DlgRes:=2;DlgDone:=True;
  End;
  Else DlgProc:=WinDefWindowProc(H,Msg,Mp1,Mp2);
 End;
End;

Procedure ModalLoop;
Var
 Q:Boolean;
 M:Array[0..7]of LongInt;
Begin
 Inc(ModalDepth);
 WinEnableWindow(Frame,0);
 Q:=False;
 If(DFirst>=0)and(DCtl[DFirst]<>0)Then Begin
  WinSetFocus(HWND_DESKTOP,DCtl[DFirst]);
  If DKind[DFirst]=1 Then WinSendMsg(DCtl[DFirst],EM_SETSEL,Mk2(0,255),0);
 End;
 While Not DlgDone do Begin
  If WinGetMsg(Hab,LongInt(@M),0,0,0)=0 Then Begin
   Q:=True;
   DlgDone:=True;
  End
   Else WinDispatchMsg(Hab,LongInt(@M));
 End;
 WinEnableWindow(Frame,1);
 If DlgFrm<>0 Then WinDestroyWindow(DlgFrm);
 DlgFrm:=0;DlgWnd:=0;
 WinSetActiveWindow(HWND_DESKTOP,Frame);
 WinSetFocus(HWND_DESKTOP,Client);
 Dec(ModalDepth);
 DlgMode:=dmNone;
 If Q Then WinPostMsg(Client,WM_CLOSE,0,0);
End;

{ ------------------------------------------------------------------ }
{ Boites generiques                                                   }
{ ------------------------------------------------------------------ }

Function InputBox(Const Title,Prompt:String;Var S:String;Max:Integer):Boolean;
Begin
 InputBox:=False;
 DlgMode:=dmNone;
 If Not DlgCreate(Title,520,130)Then Exit;
 DLabel(Prompt,10,10,500);
 DEdit(0,S,10,38,500,Max);
 DButtons('OK',True);
 ModalLoop;
 If DlgRes=1 Then Begin
  S:=DVal[0];
  InputBox:=True;
 End;
End;

{ Texte (liste de lignes) dans une liste deroulante }
Procedure ViewLines(Const Title:String;P:PLineList;N:Integer;W,H:LongInt);
Var
 I,C:Integer;
 S:String;
Begin
 DlgMode:=dmView;
 W:=MaxI(300,MinI(W,600));
 H:=MaxI(160,MinI(H,380));
 If Not DlgCreate(Title,W,H)Then Exit;
 DList(0,10,10,W-20,H-68);
 C:=(W-44)div 8;
 For I:=1 to N do Begin
  S:=P^[I]^;
  Repeat
   LAdd(DCtl[0],Copy(S,1,C));
   Delete(S,1,C);
   If S<>'' Then S:='  '+S;
  Until S='';
 End;
 DButtons('Fermer',False);
 ModalLoop;
End;

Procedure ViewFile(Const Title,FN:String);
Var
 P:PLineList;
 N:Integer;
Begin
 LoadFileLines(FN,P,N);
 If N=0 Then AddLine(P,N,'(aucune sortie)');
 ViewLines(Title,P,N,600,380);
 FreeLines(P,N);
End;

{ Liste de choix (Sel : 1..N) ; Filter : zone de saisie qui filtre }
Function PickList(Const Title:String;P:PLineList;N:Integer;Var Sel:Integer;Filter:Boolean):Boolean;
Var
 Y,W,H:LongInt;
Begin
 PickList:=False;
 If N<=0 Then Exit;
 PkLines:=P;PkN:=N;PkSel:=Sel;PkFilter:=Filter;
 DlgMode:=dmPick;
 W:=PkW;H:=PkH;
 PkW:=600;PkH:=390;
 If Not DlgCreate(Title,W,H)Then Exit;
 If Filter Then Begin
  DLabel('Filtre :',10,10,70);
  DEdit(0,'',84,9,W-94,60);
  Y:=40;
 End
  Else
 Begin
  DCtl[0]:=0;
  Y:=10;
 End;
 DList(1,10,Y,W-20,H-60-Y);
 If Not Filter Then DFirst:=1;
 PkFill;
 DButtons('OK',True);
 ModalLoop;
 If DlgRes=1 Then Begin
  Sel:=PkSel;
  PickList:=True;
 End;
End;

{ Petite liste : elements separes par | }
Function SmallPick(Const Title,Items:String;Var Sel:Integer):Boolean;
Var
 P:PLineList;
 N:Integer;
 I:Integer;
 S:String;
Begin
 NewLines(P,N);
 S:='';
 For I:=1 to Length(Items)+1 do
  If(I>Length(Items))or(Items[I]='|')Then Begin
   AddLine(P,N,S);
   S:='';
  End
   Else S:=S+Items[I];
 PkW:=360;PkH:=MinI(390,N*16+90);
 SmallPick:=PickList(Title,P,N,Sel,False);
 FreeLines(P,N);
End;

Function SmallPickL(Const Title:String;P:PLineList;N:Integer;Var Sel:Integer):Boolean;
Begin
 PkW:=600;PkH:=MinI(390,N*16+90);
 SmallPickL:=PickList(Title,P,N,Sel,False);
End;

{ Choix d'un fichier (WinFileDlg ne rend rien dans OS2-Zero : boite faite
  de controles, reprise du Carnet d'adresses) ; Exts : '.qgs' ou
  '.gjs;.geojson;.json' }
Function FileDlg(Const Title,Exts:String;Save:Boolean;Var Path:String):Boolean;
Var
 I:Integer;
 S,E:String;
Begin
 FileDlg:=False;
 FbSave:=Save;
 FbExts:=StrLow(Exts);
 FbAll:=False;
 Path:=Trim(Path);
 I:=Length(Path);
 While(I>0)and(Path[I]<>'\')do Dec(I);
 FbDir:=Copy(Path,1,I);
 If(Length(FbDir)<3)or(FbDir[2]<>':')Then FbDir:=LastDir;
 If(Length(FbDir)>0)and(FbDir[Length(FbDir)]<>'\')Then FbDir:=FbDir+'\';
 If(Length(FbDir)<3)or(FbDir[2]<>':')Then FbDir:='C:\';
 If Not DirExist(FbDir)Then FbDir:=Copy(FbDir,1,3);
 S:=Copy(Path,I+1,255);
 DlgMode:=dmFile;
 If Not DlgCreate(Title,480,350)Then Exit;
 DLabel('Nom du fichier :',10,8,460);
 DEdit(0,S,10,30,460,250);
 FbLbl:=DLabel('',10,56,460);
 DList(1,10,80,460,192);
 DCheck(2,'Tous les fichiers (*.*)',10,278,300,False);
 If Save Then DButtons('Enregistrer',True) Else DButtons('Ouvrir',True);
 { le nom du fichier a le focus : on peut le taper tout de suite }
 FbRes:='';
 FbFill;
 ModalLoop;
 If(DlgRes=1)and(FbRes<>'')Then Begin
  Path:=FbRes;
  If Save and(ExtOf(Path)='')and(FbExts<>'')Then Begin
   E:=FbExts;
   I:=Pos(';',E);
   If I>0 Then E:=Copy(E,1,I-1);
   Path:=Path+StrUp(E);
  End;
  LastDir:=DirOf(Path);
  If(Length(LastDir)=2)and(LastDir[2]=':')Then LastDir:=LastDir+'\';
  FileDlg:=True;
 End;
End;

{ Parametres d'un algorithme : liste NOM = valeur, zone de saisie }
Function FormDlg(Const Title:String;Var Prm:Array of TParam;NP:Integer):Boolean;
Var
 I:Integer;
Begin
 FormDlg:=False;
 FNP:=NP;
 If FNP>MaxParams Then FNP:=MaxParams;
 For I:=0 to FNP-1 do FPrm[I]:=Prm[I];
 FCur:=-1;
 DlgMode:=dmForm;
 If Not DlgCreate(Title,600,400)Then Exit;
 DLabel('Param'#138'tres (* : obligatoire) - choisir une ligne puis taper sa valeur',10,6,580);
 DList(0,10,28,580,200);
 FDesc1:=DLabel('',10,234,580);
 FDesc2:=DLabel('',10,254,580);
 DLabel('Valeur :',10,282,70);
 DEdit(2,'',84,281,506,250);
 For I:=0 to FNP-1 do LAdd(DCtl[0],FLine(I));
 DButtons('Ex'#130'cuter',True);
 DFirst:=2;
 If FNP>0 Then Begin
  LSelect(DCtl[0],0);
  FShow(0);
 End;
 ModalLoop;
 If DlgRes=1 Then Begin
  For I:=0 to FNP-1 do Prm[I]:=FPrm[I];
  FormDlg:=True;
 End;
End;

Function SegDist(PX,PY,X1,Y1,X2,Y2:Double):Double;
Var
 DX,DY,T,L2:Double;
Begin
 DX:=X2-X1;DY:=Y2-Y1;
 L2:=DX*DX+DY*DY;
 If L2<=0 Then T:=0 Else T:=((PX-X1)*DX+(PY-Y1)*DY)/L2;
 If T<0 Then T:=0;
 If T>1 Then T:=1;
 SegDist:=Sqrt(Sqr(PX-(X1+T*DX))+Sqr(PY-(Y1+T*DY)));
End;

{ Distance en pixels d'un point a l'entite deja projetee dans ScPts }
Function ScreenDist(Kind:Byte;PX,PY:Double):Double;
Var
 P,I,A,B,J,Cr:LongInt;
 D,Best,Y1,Y2,X1,X2:Double;
Begin
 Best:=1E30;
 A:=0;
 Cr:=0;
 For P:=0 to ScParts-1 do Begin
  B:=ScEnds^[P];
  If Kind=gkPoint Then Begin
   For I:=A to B-1 do Begin
    D:=Sqrt(Sqr(PX-ScPts^[I].X)+Sqr(PY-ScPts^[I].Y));
    If D<Best Then Best:=D;
   End;
  End
   Else
  Begin
   For I:=A to B-1 do Begin
    If I=B-1 Then Begin
     If Kind=gkPoly Then J:=A Else J:=-1;
    End
     Else J:=I+1;
    If J>=0 Then Begin
     X1:=ScPts^[I].X;Y1:=ScPts^[I].Y;X2:=ScPts^[J].X;Y2:=ScPts^[J].Y;
     D:=SegDist(PX,PY,X1,Y1,X2,Y2);
     If D<Best Then Best:=D;
     If Kind=gkPoly Then
      If(Y1<=PY)<>(Y2<=PY)Then
       If PX<X1+(PY-Y1)/(Y2-Y1)*(X2-X1)Then Inc(Cr);
    End;
   End;
  End;
  A:=B;
 End;
 If(Kind=gkPoly)and Odd(Cr)Then Best:=0;
 ScreenDist:=Best;
End;

Function FeatureAt(Var L:TLayer;PX,PY,Tol:Double):LongInt;
Var
 I,Found:LongInt;
 F:PFeature;
 D,Best:Double;
Begin
 Found:=0;
 Best:=Tol+1;
 For I:=1 to L.NF do Begin
  F:=L.Feats^[I];
  If(F^.Kind<>gkNone)and FeatInView(L,F)Then Begin
   FeatToScreen(L,F);
   D:=ScreenDist(F^.Kind,PX,PY);
   If(D<=Tol)and(D<Best)Then Begin
    Best:=D;
    Found:=I;
   End;
  End;
 End;
 FeatureAt:=Found;
End;

Function FeatureHitsRect(F:PFeature;RL,RT,RR,RB:Double):Boolean;
Var
 P,I,A,B,Cr,J:LongInt;
 X1,Y1,X2,Y2,CxR,CyR:Double;
 Hit:Boolean;
Begin
 FeatureHitsRect:=False;
 Hit:=False;
 A:=0;
 Cr:=0;
 CxR:=(RL+RR)/2;CyR:=(RT+RB)/2;
 For P:=0 to ScParts-1 do Begin
  B:=ScEnds^[P];
  For I:=A to B-1 do Begin
   X1:=ScPts^[I].X;Y1:=ScPts^[I].Y;
   If(X1>=RL)and(X1<=RR)and(Y1>=RT)and(Y1<=RB)Then Hit:=True;
   If F^.Kind<>gkPoint Then Begin
    If I=B-1 Then Begin
     If F^.Kind=gkPoly Then J:=A Else J:=-1;
    End
     Else J:=I+1;
    If J>=0 Then Begin
     X2:=ScPts^[J].X;Y2:=ScPts^[J].Y;
     If ClipSeg(X1,Y1,X2,Y2,RL,RT,RR,RB)Then Hit:=True;
     X1:=ScPts^[I].X;Y1:=ScPts^[I].Y;X2:=ScPts^[J].X;Y2:=ScPts^[J].Y;
     If F^.Kind=gkPoly Then
      If(Y1<=CyR)<>(Y2<=CyR)Then
       If CxR<X1+(CyR-Y1)/(Y2-Y1)*(X2-X1)Then Inc(Cr);
    End;
   End;
  End;
  A:=B;
 End;
 If(F^.Kind=gkPoly)and Odd(Cr)Then Hit:=True;
 FeatureHitsRect:=Hit;
End;

Function SelectInRect(Var L:TLayer;X1,Y1,X2,Y2:Double;Add:Boolean):LongInt;
Var
 I,N:LongInt;
 F:PFeature;
 T:Double;
Begin
 If X1>X2 Then Begin T:=X1;X1:=X2;X2:=T;End;
 If Y1>Y2 Then Begin T:=Y1;Y1:=Y2;Y2:=T;End;
 N:=0;
 For I:=1 to L.NF do Begin
  F:=L.Feats^[I];
  If Not Add Then F^.Sel:=False;
  If(F^.Kind<>gkNone)and FeatInView(L,F)Then Begin
   FeatToScreen(L,F);
   If FeatureHitsRect(F,X1,Y1,X2,Y2)Then Begin
    F^.Sel:=True;
   End;
  End;
  If F^.Sel Then Inc(N);
 End;
 SelectInRect:=N;
End;

Function CountSelected(Var L:TLayer):LongInt;
Var
 I,N:LongInt;
Begin
 N:=0;
 If L.Kind=lkVector Then
  For I:=1 to L.NF do If L.Feats^[I]^.Sel Then Inc(N);
 CountSelected:=N;
End;

Function TotalSelected:LongInt;
Var
 I:Integer;
 N:LongInt;
Begin
 N:=0;
 For I:=1 to NLay do N:=N+CountSelected(Lay^[I]);
 TotalSelected:=N;
End;

Procedure ClearSelection;
Var
 I:Integer;
 J:LongInt;
Begin
 For I:=1 to NLay do
  If Lay^[I].Kind=lkVector Then
   For J:=1 to Lay^[I].NF do Lay^[I].Feats^[J]^.Sel:=False;
End;

{ Selection par expression simple : champ OP valeur }
Function SelectByExpr(Var L:TLayer;Const Expr:String):LongInt;
Const
 Ops:Array[1..7]of String[6]=('<=','>=','!=','<>',' like ','=','<');
Var
 I,N:LongInt;
 K,P,OpIdx:Integer;
 Fld,Val1,Op,U,V:String;
 FI:Integer;
 A,B:Double;
 Num,Ok:Boolean;
 F:PFeature;
 C:Integer;
Begin
 SelectByExpr:=-1;
 U:=StrLow(Expr);
 OpIdx:=0;P:=0;
 For K:=1 to 7 do
  If OpIdx=0 Then Begin
   P:=Pos(Ops[K],U);
   If P>1 Then OpIdx:=K;
  End;
 If OpIdx=0 Then Begin
  P:=Pos('>',U);
  If P>1 Then Begin
   OpIdx:=8;
  End;
 End;
 If OpIdx=0 Then Exit;
 Fld:=Trim(Copy(Expr,1,P-1));
 If OpIdx=8 Then Begin
  Op:='>';
  Val1:=Trim(Copy(Expr,P+1,255));
 End
  Else
 Begin
  Op:=Trim(Ops[OpIdx]);
  Val1:=Trim(Copy(Expr,P+Length(Ops[OpIdx]),255));
 End;
 If Op='<>' Then Op:='!=';
 If(Length(Val1)>=2)and(Val1[1] in['''','"'])Then Val1:=Copy(Val1,2,
   Length(Val1)-2);
 If(Length(Fld)>=2)and(Fld[1]='"')Then Fld:=Copy(Fld,2,Length(Fld)-2);
 FI:=0;
 For K:=1 to L.NFld do If StrUp(L.Fld[K])=StrUp(Fld)Then FI:=K;
 If FI=0 Then Exit;
 N:=0;
 For I:=1 to L.NF do Begin
  F:=L.Feats^[I];
  V:=FeatAttr(L,F,FI);
  Num:=StrToReal(V,A)and StrToReal(Val1,B);
  If Num Then Begin
   If A<B Then C:=-1 Else If A>B Then C:=1 Else C:=0;
  End
   Else Begin
   If StrUp(V)<StrUp(Val1)Then C:=-1 Else If StrUp(V)>StrUp(Val1)Then C:=1
     Else C:=0;
  End;
  Ok:=False;
  If Op='=' Then Ok:=C=0 Else
  If Op='!=' Then Ok:=C<>0 Else
  If Op='<' Then Ok:=C<0 Else
  If Op='>' Then Ok:=C>0 Else
  If Op='<=' Then Ok:=C<=0 Else
  If Op='>=' Then Ok:=C>=0 Else
  If Op='like' Then Ok:=Pos(StrUp(Val1),StrUp(V))>0;
  F^.Sel:=Ok;
  If Ok Then Inc(N);
 End;
 SelectByExpr:=N;
End;

Procedure InvertSelection(Var L:TLayer);
Var
 I:LongInt;
Begin
 For I:=1 to L.NF do L.Feats^[I]^.Sel:=Not L.Feats^[I]^.Sel;
End;

{ ------------------------------------------------------------------ }
{ Mesures et description des entites                                  }
{ ------------------------------------------------------------------ }

Function RingLength(Var L:TLayer;F:PFeature;A,B:LongInt;Closed:Boolean):Double;
Var
 I:LongInt;
 S:Double;
 Function Seg(P,Q:TPt):Double;
 Var
  X1,Y1,X2,Y2:Double;
 Begin
  X1:=P.X;Y1:=P.Y;X2:=Q.X;Y2:=Q.Y;
  If L.CrsId=crs3857 Then Begin
   XfPt(crs3857,crs4326,X1,Y1);
   XfPt(crs3857,crs4326,X2,Y2);
   Seg:=GeoDist(X1,Y1,X2,Y2);
  End
   Else
  If L.CrsId=crs4326 Then Seg:=GeoDist(X1,Y1,X2,Y2)
                     Else Seg:=Sqrt(Sqr(X2-X1)+Sqr(Y2-Y1));
 End;
Begin
 S:=0;
 For I:=A to B-2 do S:=S+Seg(F^.Pts^[I],F^.Pts^[I+1]);
 If Closed and(B-A>2)Then S:=S+Seg(F^.Pts^[B-1],F^.Pts^[A]);
 RingLength:=S;
End;

Function RingArea(Var L:TLayer;F:PFeature;A,B:LongInt):Double;
Const
 R=6371008.8;
Var
 I,J:LongInt;
 S,X1,Y1,X2,Y2:Double;
Begin
 S:=0;
 For I:=A to B-1 do Begin
  If I=B-1 Then J:=A Else J:=I+1;
  X1:=F^.Pts^[I].X;Y1:=F^.Pts^[I].Y;X2:=F^.Pts^[J].X;Y2:=F^.Pts^[J].Y;
  If L.CrsId=crs3857 Then Begin
   XfPt(crs3857,crs4326,X1,Y1);
   XfPt(crs3857,crs4326,X2,Y2);
  End;
  If L.CrsId<>crsOther Then
   S:=S+(X2-X1)*Pi/180*(2+Sin(Y1*Pi/180)+Sin(Y2*Pi/180))
  Else S:=S+(X1*Y2-X2*Y1)*2;
 End;
 If L.CrsId<>crsOther Then RingArea:=Abs(S)*R*R/2 Else RingArea:=Abs(S)/2;
End;

Procedure FeatureMeasures(Var L:TLayer;F:PFeature;Var Len,Area:Double);
Var
 P,A,B:LongInt;
Begin
 Len:=0;Area:=0;
 A:=0;
 For P:=0 to F^.NParts-1 do Begin
  B:=F^.Ends^[P];
  If F^.Kind=gkLine Then Len:=Len+RingLength(L,F,A,B,False) Else
  If F^.Kind=gkPoly Then Begin
   Len:=Len+RingLength(L,F,A,B,True);
   If F^.Outer^[P]=1 Then Area:=Area+RingArea(L,F,A,B)
                     Else Area:=Area-RingArea(L,F,A,B);
  End;
  A:=B;
 End;
End;

Function GeomLabel(K:Byte):String;
Begin
 Case K of
  gkPoint:GeomLabel:='Point';
  gkLine:GeomLabel:='Ligne';
  gkPoly:GeomLabel:='Polygone';
  Else GeomLabel:='Sans g'#130'om'#130'trie';
 End;
End;

Procedure IdentifyFeature(LIdx:Integer;FIdx:LongInt);
Var
 P:PLineList;
 N,I:Integer;
 F:PFeature;
 Len,Area:Double;
 U,S:String;
Begin
 F:=Lay^[LIdx].Feats^[FIdx];
 NewLines(P,N);
 AddLine(P,N,'Couche   : '+Lay^[LIdx].Name);
 AddLine(P,N,'Entit'#130'   : '+IntStr(FIdx)+' / '+IntStr(Lay^[LIdx].NF));
 AddLine(P,N,'G'#130'om'#130'trie: '+GeomLabel(F^.Kind));
 If Lay^[LIdx].CrsId=crsOther Then U:=' (unites de la couche)' Else U:='';
 If F^.Kind=gkPoint Then
  AddLine(P,N,'X, Y     : '+NumStr(F^.Pts^[0].X)+', '+NumStr(F^.Pts^[0].Y));
 If F^.Kind in[gkLine,gkPoly]Then Begin
  FeatureMeasures(Lay^[LIdx],F,Len,Area);
  If F^.Kind=gkPoly Then S:='P'#130'rim'#138'tre: ' Else S:='Longueur : ';
  If Lay^[LIdx].CrsId=crsOther Then AddLine(P,N,S+RealStr(Len,3)+U)
  Else AddLine(P,N,S+RealStr(Len/1000,3)+' km');
  If F^.Kind=gkPoly Then Begin
   If Lay^[LIdx].CrsId=crsOther Then AddLine(P,N,'Aire     : '+RealStr(Area,3)+
     U)
   Else AddLine(P,N,'Aire     : '+RealStr(Area/1000000,3)+' km2');
  End;
 End;
 AddLine(P,N,'Sommets  : '+IntStr(F^.NPts)+' dans '+IntStr(F^.NParts)+
   ' partie(s)');
 AddLine(P,N,'');
 AddLine(P,N,'Attributs :');
 For I:=1 to Lay^[LIdx].NFld do
  AddLine(P,N,'  '+PadR(Lay^[LIdx].Fld[I],14)+' = '+FeatAttr(Lay^[LIdx],F,I));
 ViewLines('R'#130'sultats de l''identification',P,N,360,280);
 FreeLines(P,N);
End;

Procedure IdentifyRaster(LIdx:Integer;MX,MY:Double);
Var
 X,Y,V:Double;
 C,R:LongInt;
 S:String;
Begin
 X:=MX;Y:=MY;
 If Lay^[LIdx].CrsId<>ProjCrsId Then XfPt(ProjCrsId,Lay^[LIdx].CrsId,X,Y);
 C:=Trunc((X-Lay^[LIdx].RX0)/Lay^[LIdx].RCell);
 R:=Trunc((Lay^[LIdx].RY0-Y)/Lay^[LIdx].RCell);
 If(X<Lay^[LIdx].RX0)or(Y>Lay^[LIdx].RY0)or(C<0)or(C>=Lay^[LIdx].RW)or(R<0)
   or(R>=Lay^[LIdx].RH)Then
  SetMsg('Hors de la couche raster '+Lay^[LIdx].Name)
 Else Begin
  V:=Lay^[LIdx].RData^[R*Lay^[LIdx].RW+C];
  If V<-1E29 Then S:='aucune donn'#130'e' Else S:=NumStr(V);
  SetMsg(Lay^[LIdx].Name+' : colonne '+IntStr(C+1)+', ligne '+IntStr(R+1)+
    ', valeur = '+S);
 End;
End;

Procedure LayerProperties(I:Integer);
Var
 P:PLineList;
 N,K:Integer;
 S:String;
Begin
 If(I<1)or(I>NLay)Then Exit;
 NewLines(P,N);
 AddLine(P,N,'Nom      : '+Lay^[I].Name);
 AddLine(P,N,'Source   : '+Lay^[I].Source);
 AddLine(P,N,'SCR      : '+Lay^[I].CRS);
 If Lay^[I].Kind=lkRaster Then Begin
  AddLine(P,N,'Type     : Raster (grille ASCII)');
  AddLine(P,N,'Taille   : '+IntStr(Lay^[I].RW)+' x '+IntStr(Lay^[I].RH)+
    ' cellules');
  AddLine(P,N,'Cellule  : '+NumStr(Lay^[I].RCell));
  AddLine(P,N,'Minimum  : '+NumStr(Lay^[I].RMin));
  AddLine(P,N,'Maximum  : '+NumStr(Lay^[I].RMax));
 End
  Else
 Begin
  AddLine(P,N,'Type     : Vecteur - '+GeomLabel(Lay^[I].GType));
  AddLine(P,N,'Entit'#130's  : '+IntStr(Lay^[I].NF)+' ('+
    IntStr(CountSelected(Lay^[I]))+' s'#130'lectionn'#130'e(s))');
  AddLine(P,N,'Champs   : '+IntStr(Lay^[I].NFld));
 End;
 If Lay^[I].HasExt Then Begin
  AddLine(P,N,''#144'tendue  :');
  AddLine(P,N,'   X de '+NumStr(Lay^[I].MinX)+' a '+NumStr(Lay^[I].MaxX));
  AddLine(P,N,'   Y de '+NumStr(Lay^[I].MinY)+' a '+NumStr(Lay^[I].MaxY));
 End;
 If Lay^[I].Kind=lkVector Then Begin
  AddLine(P,N,'');
  AddLine(P,N,'Champs :');
  For K:=1 to Lay^[I].NFld do Begin
   S:='  '+PadR(Lay^[I].Fld[K],24);
   If K=Lay^[I].LblFld Then S:=S+' ('#130'tiquette)';
   AddLine(P,N,S);
  End;
 End;
 ViewLines('Propri'#130't'#130's de la couche',P,N,520,300);
 FreeLines(P,N);
End;

{ ------------------------------------------------------------------ }
{ Table d'attributs                                                   }
{ ------------------------------------------------------------------ }

Function AttrLess(Var L:TLayer;Col:Integer;A,B:LongInt;Desc:Boolean):Boolean;
Var
 SA,SB:String;
 NA,NB:Double;
 R:Boolean;
Begin
 If Col=0 Then Begin
  NA:=A;NB:=B;
  R:=NA<NB;
 End
  Else
 Begin
  SA:=FeatAttr(L,L.Feats^[A],Col);
  SB:=FeatAttr(L,L.Feats^[B],Col);
  If StrToReal(SA,NA)and StrToReal(SB,NB)Then R:=NA<NB
  Else R:=StrUp(SA)<StrUp(SB);
 End;
 If Desc Then AttrLess:=Not R and(A<>B) Else AttrLess:=R;
End;

Procedure SortOrder(Var L:TLayer;OrdA:POrdArr;Col:Integer;Desc:Boolean);
Var
 Gap,I,J,T:LongInt;
Begin
 Gap:=L.NF div 2;
 While Gap>0 do Begin
  For I:=Gap+1 to L.NF do Begin
   T:=OrdA^[I];
   J:=I;
   While(J>Gap)and AttrLess(L,Col,T,OrdA^[J-Gap],Desc)do Begin
    OrdA^[J]:=OrdA^[J-Gap];
    J:=J-Gap;
   End;
   OrdA^[J]:=T;
  End;
  Gap:=Gap div 2;
 End;
End;
{ ------------------------------------------------------------------ }
{ Etat des commandes                                                  }
{ ------------------------------------------------------------------ }

Var
 LayLocked:Boolean;        { lecture de couches en cours (fil de travail) }
 ProcRunning:Boolean;      { CARTPROC ou PYTHON3 en cours }

Function LayerIsVector:Boolean;
Begin
 LayerIsVector:=Not LayLocked and(ActiveLay>=1)and(ActiveLay<=NLay)
   and(Lay^[ActiveLay].Kind=lkVector);
End;

Function LayerIsRaster:Boolean;
Begin
 LayerIsRaster:=Not LayLocked and(ActiveLay>=1)and(ActiveLay<=NLay)
   and(Lay^[ActiveLay].Kind=lkRaster);
End;

Function AnyVector:Boolean;
Var
 I:Integer;
Begin
 AnyVector:=False;
 If LayLocked Then Exit;
 For I:=1 to NLay do If Lay^[I].Kind=lkVector Then AnyVector:=True;
End;

Function IsEnabled(Cmd:Integer):Boolean;
Begin
 Case Cmd of
  cmSelAll,cmDeselect,cmSelInvert,cmSelExpr,cmAttrTable,
    cmSaveLayer:IsEnabled:=LayerIsVector;
  cmZoomLayer,cmRemoveLayer,cmLayerVis,cmLayerColor,cmLayerProps,
    cmCrsLayer:IsEnabled:=Not LayLocked and(ActiveLay>0);
  cmLayerFill:IsEnabled:=LayerIsVector;
  cmLayerUp:IsEnabled:=Not LayLocked and(ActiveLay>1);
  cmLayerDown:IsEnabled:=Not LayLocked and(ActiveLay>0)and(ActiveLay<NLay);
  cmZoomSel:IsEnabled:=AnyVector;
  cmZoomPrev:IsEnabled:=HistPos>1;
  cmZoomNext:IsEnabled:=HistPos<HistN;
  cmExportDXF:IsEnabled:=AnyVector;
  cmExportImage,cmSave,cmSaveAs:IsEnabled:=Not LayLocked;
  cmRecent:IsEnabled:=NRecent>0;
  cmPlugins:IsEnabled:=Not OptNoPlugins and(QPath<>'');
  cmPython:IsEnabled:=Not OptNoPlugins;
  cmUpdate:IsEnabled:=Not OptNoVerCheck;
  cmVecBuffer..cmVecExtent,cmRasSlope..cmRasPolygonize,cmToolbox,cmProcLast,
    cmProcHistory,cmProcLog:
   IsEnabled:=QPath<>'';
  Else IsEnabled:=True;
 End;
End;

Function IsChecked(Cmd:Integer):Boolean;
Begin
 Case Cmd of
  cmToolPan:IsChecked:=Tool=tlPan;
  cmToolZoomIn:IsChecked:=Tool=tlZoomIn;
  cmToolZoomOut:IsChecked:=Tool=tlZoomOut;
  cmToolIdentify:IsChecked:=Tool=tlIdentify;
  cmToolSelect:IsChecked:=Tool=tlSelect;
  cmToolMeasure:IsChecked:=Tool=tlMeasure;
  cmLabels:IsChecked:=ShowLabels;
  cmGrid:IsChecked:=ShowGrid;
  cmPanel:IsChecked:=ShowPanel;
  cmCrs4326:IsChecked:=ProjCrsId=crs4326;
  cmCrs3857:IsChecked:=ProjCrsId=crs3857;
  cmLayerFill:IsChecked:=LayerIsVector and Lay^[ActiveLay].Fill;
  cmLayerVis:IsChecked:=Not LayLocked and(ActiveLay>0)and(ActiveLay<=NLay)and Lay^[ActiveLay].Visible;
  Else IsChecked:=False;
 End;
End;

{ ------------------------------------------------------------------ }
{ Aide                                                                }
{ ------------------------------------------------------------------ }

Procedure HelpLines(P:PLineList;Var N:Integer);
Begin
 AddLine(P,N,AppTitle+' '+VersionStr+' (compatible avec les projets .qgs '+QgisCompat+')');
 AddLine(P,N,'');
 AddLine(P,N,'Syntaxe : CARTOGRA [options] [fichiers]');
 AddLine(P,N,'');
 AddLine(P,N,'Options :');
 AddLine(P,N,'  --help                 Affiche l''aide des param'#138'tres');
 AddLine(P,N,'  --version              Affiche la version de Cartographium');
 AddLine(P,N,'  --nologo               N''affiche pas le bandeau de d'#130'marrage');
 AddLine(P,N,'  --noversioncheck       D'#130'sactive la v'#130'rification de mise '#133' jour');
 AddLine(P,N,'  --noplugins            D'#130'sactive les extensions');
 AddLine(P,N,'  --nocustomization      Ignore les personnalisations (CUSTOM.INI du');
 AddLine(P,N,'                         profil, lignes HideMenu=nom)');
 AddLine(P,N,'  --optionspath <rep>    R'#130'pertoire du fichier CARTOGRA.INI');
 AddLine(P,N,'  --configpath <rep>     R'#130'pertoire de configuration (profils)');
 AddLine(P,N,'  --profiles-path <rep>  Emplacement des profils');
 AddLine(P,N,'  --profile <nom>        Utilise un profil particulier');
 AddLine(P,N,'  --project <fichier>    Ouvre un projet (.qgs)');
 AddLine(P,N,'  --snapshot <fichier>   Produit une image de la carte (.png ou .bmp)');
 AddLine(P,N,'  --width <n>            Largeur de l''image (d'#130'faut 800)');
 AddLine(P,N,'  --height <n>           Hauteur de l''image (d'#130'faut 600)');
 AddLine(P,N,'  --extent <x1,y1,x2,y2> '#144'tendue de l''image (SCR du projet)');
 AddLine(P,N,'  --code <fichier>       Execute du code Python au d'#130'marrage');
 AddLine(P,N,'  --python <fichier>     Execute un script Python');
 AddLine(P,N,'  --dxf-export <fichier> Export DXF des couches vecteur');
 AddLine(P,N,'  --dxf-extent <x1,y1,x2,y2>  '#144'tendue de l''export DXF');
 AddLine(P,N,'  --dxf-scale-denom <n>  Denominateur d'''#130'chelle du DXF');
 AddLine(P,N,'  --dxf-encoding <nom>   Encodage du DXF (ex. CP1252)');
 AddLine(P,N,'  --dxf-symbology-mode <no|symbollayer|feature>  (accepte)');
 AddLine(P,N,'  --dxf-preset <nom>     Pr'#130'r'#130'glage de visibilite (accepte)');
 AddLine(P,N,'  /TEST                  Essais sans fen'#136'tre (r'#130'sultats sur COM1)');
 AddLine(P,N,'');
 AddLine(P,N,'Fichiers : projets .qgs, couches .gjs .geojson .json .shp .csv .txt,');
 AddLine(P,N,'rasters .asc');
 AddLine(P,N,'');
 AddLine(P,N,'Les algorithmes (menus Vecteur, Raster et Traitement) sont ex'#130'cut'#130's par');
 AddLine(P,N,'CARTPROC.EXE (r'#130'pertoire de CARTOGRA.EXE, racine de C: ou PATH).');
 AddLine(P,N,'--snapshot et --dxf-export travaillent sans fen'#136'tre ; --code et --python');
 AddLine(P,N,'lancent l''interpr'#130'teur C:\PYTHON3.EXE.');
End;

Procedure UsageLines(P:PLineList;Var N:Integer);
Begin
 AddLine(P,N,AppTitle+' - syst'#138'me d''information g'#130'ographique');
 AddLine(P,N,'');
 AddLine(P,N,'Ouvrir une carte : Projet -> Cartes d''exemple (48 projets du dossier');
 AddLine(P,N,MapsDir+'), Projet -> Ouvrir (Ctrl+O) pour un projet .qgs,');
 If Not MapsOk Then
  AddLine(P,N,'(cartes d''exemple absentes du CD en direct : install'#130'es dans C:\CARTOGRA)');
 AddLine(P,N,'Couche -> Ajouter (Ctrl+V, Ctrl+T, Ctrl+R) pour une couche GeoJSON,');
 AddLine(P,N,'Shapefile, texte d'#130'limit'#130' (CSV) ou une grille ESRI ASCII.');
 AddLine(P,N,'');
 AddLine(P,N,'Barre d''outils (de gauche a droite) : nouveau, ouvrir, enregistrer ;');
 AddLine(P,N,'d'#130'placer la carte, zoom avant, zoom arri'#138're, identifier, s'#130'lectionner,');
 AddLine(P,N,'mesurer, zoom sur tout ; zoom sur la couche, sur la s'#130'lection, zoom');
 AddLine(P,N,'pr'#130'c'#130'dent et suivant, table d''attributs ; bo'#140'te a outils (F9).');
 AddLine(P,N,'');
 AddLine(P,N,'Souris sur la carte :');
 AddLine(P,N,'  D'#130'placer       glisser la carte');
 AddLine(P,N,'  Zoom avant     clic (x2) ou rectangle trace a la souris');
 AddLine(P,N,'  Zoom arri'#138're   clic');
 AddLine(P,N,'  Identifier     clic sur une entit'#130' (couche active, puis les autres)');
 AddLine(P,N,'  S'#130'lectionner   clic ou rectangle (couche active)');
 AddLine(P,N,'  Mesurer        clic = point, bouton 2 = recommencer');
 AddLine(P,N,'  Molette        zoom avant ou arri'#138're sous le pointeur');
 AddLine(P,N,'');
 AddLine(P,N,'Panneau des couches : clic = couche active, case = visible ou non,');
 AddLine(P,N,'double clic = propri'#130't'#130's (nom, couleur, '#130'tiquettes, remplissage),');
 AddLine(P,N,'bouton 2 = menu de la couche (zoom, table, monter, descendre...).');
 AddLine(P,N,'');
 AddLine(P,N,'Clavier : fleches = d'#130'placer, Pg.Prec./Pg.Suiv. ou + et - = zoom,');
 AddLine(P,N,'Origine = zoom sur tout, F5 = rafraichir, F6 = table d''attributs,');
 AddLine(P,N,'F9 = bo'#140'te a outils, Suppr = supprimer la couche, Echap = effacer la');
 AddLine(P,N,'mesure ; Ctrl+N, Ctrl+O, Ctrl+S, Ctrl+Q : projet ; Ctrl+A, Ctrl+D :');
 AddLine(P,N,'s'#130'lection.');
 AddLine(P,N,'');
 AddLine(P,N,'Table d''attributs : clic sur un en-t'#136'te = tri (encore = ordre inverse),');
 AddLine(P,N,'clic ou Espace = s'#130'lectionner une entit'#130', Entr'#130'e = zoom sur la s'#130'lection.');
 AddLine(P,N,'');
 AddLine(P,N,'S'#130'lection par expression (Edition) : champ OP valeur, ou OP est =, !=,');
 AddLine(P,N,'<, >, <=, >= ou LIKE (ex. : population > 100000, nom like mont).');
 AddLine(P,N,'');
 AddLine(P,N,'Traitement : les menus Vecteur et Raster et la bo'#140'te a outils lancent');
 AddLine(P,N,'CARTPROC.EXE ; les param'#138'tres se remplissent avec la couche active ; le');
 AddLine(P,N,'r'#130'sultat est ajoute comme nouvelle couche. Historique et journal :');
 AddLine(P,N,'menu Traitement.');
 AddLine(P,N,'');
 AddLine(P,N,'Fichiers '#130'crits (r'#130'glages CARTOGRA.INI, images, DXF, r'#130'sultats) : dans');
 AddLine(P,N,WorkDir+' (r'#130'pertoire ou l''on peut '#130'crire).');
End;

{ ------------------------------------------------------------------ }
{ Table d'attributs : fenetre dessinee (en-tetes, tri, selection)     }
{ ------------------------------------------------------------------ }

Const
 TbW=620; TbH=400; TbRowH=16; TbHdrH=20;

Var
 TbL:Integer;
 TbOrd:POrdArr;
 TbTop,TbCur,TbRows,TbColOff,TbNCol:LongInt;
 TbColW:Array[0..MaxFields]of Integer;
 TbSortCol:Integer;
 TbSortDesc,TbDone,TbZoom:Boolean;
 TbFrm,TbWnd,TbSb:LongInt;

Procedure TbWidths;
Var
 C,R,M,Lim:LongInt;
 S:String;
Begin
 TbColW[0]:=6;
 For C:=1 to Lay^[TbL].NFld do Begin
  M:=Length(Lay^[TbL].Fld[C]);
  Lim:=Lay^[TbL].NF;
  If Lim>100 Then Lim:=100;
  For R:=1 to Lim do Begin
   S:=FeatAttr(Lay^[TbL],Lay^[TbL].Feats^[R],C);
   If Length(S)>M Then M:=Length(S);
  End;
  If M>22 Then M:=22;
  If M<3 Then M:=3;
  TbColW[C]:=M+1;
 End;
End;

Procedure TbFix;
Begin
 If TbCur<1 Then TbCur:=1;
 If TbCur>Lay^[TbL].NF Then TbCur:=Lay^[TbL].NF;
 If TbCur<TbTop Then TbTop:=TbCur;
 If TbCur>=TbTop+TbRows Then TbTop:=TbCur-TbRows+1;
 If TbTop>Lay^[TbL].NF-TbRows+1 Then TbTop:=Lay^[TbL].NF-TbRows+1;
 If TbTop<1 Then TbTop:=1;
End;

Procedure TbScroll;
Begin
 If TbSb=0 Then Exit;
 WinSendMsg(TbSb,SBM_SETSCROLLBAR,TbTop,Mk2(1,MaxI(1,Lay^[TbL].NF-TbRows+1)));
 WinSendMsg(TbSb,SBM_SETTHUMBSIZE,Mk2(TbRows,MaxI(TbRows,Lay^[TbL].NF)),0);
End;

Procedure TbRefresh;
Begin
 TbFix;
 TbScroll;
 If TbWnd<>0 Then WinInvalidateRect(TbWnd,0,0);
End;

Procedure TbPaint(H:LongInt);
Var
 Hps,R,C,X,Y,Idx,Fi,W,Nsel,Bg,Fg:LongInt;
 Rc:Array[0..3]of LongInt;
 S:String;
 Sel:Boolean;
 SvP,SvH:LongInt;
Begin
 Hps:=WinBeginPaint(H,0,0);
 If Hps=0 Then Exit;
 SvP:=PsH;SvH:=PaintH;
 PsH:=Hps;PaintH:=TbH;
 GpiCreateLogColorTable(Hps,0,3,0,0,0);
 Bar(0,0,TbW,TbH,ClrFace);
 { cadre creux de la grille }
 Bar(8,8,TbW-26,8+TbHdrH+TbRows*TbRowH+2,ClrWhite);
 Bevel(7,7,TbW-25,9+TbHdrH+TbRows*TbRowH+2,False);
 { en-tetes }
 X:=9;
 C:=TbColOff;
 While(C<TbNCol)and(X<TbW-28)do Begin
  W:=TbColW[C]*8+4;
  If X+W>TbW-27 Then W:=TbW-27-X;
  Bar(X,9,X+W,9+TbHdrH,ClrFace);
  Bevel(X,9,X+W-1,9+TbHdrH-1,True);
  If C=0 Then S:='fid' Else S:=Lay^[TbL].Fld[C];
  If C=TbSortCol Then Begin
   If TbSortDesc Then S:=Copy(S,1,TbColW[C]-2)+' v' Else S:=Copy(S,1,TbColW[C]-2)+' ^';
  End;
  Txt(X+3,11,Fit(S,W-4),ClrBlack);
  X:=X+W;
  Inc(C);
 End;
 { lignes }
 For R:=0 to TbRows-1 do Begin
  Idx:=TbTop+R;
  If Idx<=Lay^[TbL].NF Then Begin
   Fi:=TbOrd^[Idx];
   Sel:=Lay^[TbL].Feats^[Fi]^.Sel;
   Y:=9+TbHdrH+R*TbRowH;
   If Sel Then Begin
    Bg:=ClrNavy;Fg:=ClrWhite;
   End
    Else
   Begin
    If Idx=TbCur Then Bg:=$C0FFFF Else Bg:=ClrWhite;
    Fg:=ClrBlack;
   End;
   Bar(9,Y,TbW-27,Y+TbRowH,Bg);
   If Idx=TbCur Then Rect(9,Y,TbW-28,Y+TbRowH-1,ClrShadow);
   X:=9;
   C:=TbColOff;
   While(C<TbNCol)and(X<TbW-28)do Begin
    W:=TbColW[C]*8+4;
    If X+W>TbW-27 Then W:=TbW-27-X;
    If C=0 Then S:=IntStr(Fi) Else S:=FeatAttr(Lay^[TbL],Lay^[TbL].Feats^[Fi],C);
    Txt(X+3,Y,Fit(S,W-4),Fg);
    X:=X+W;
    Inc(C);
   End;
  End;
 End;
 Nsel:=CountSelected(Lay^[TbL]);
 Txt(10,TbH-66,IntStr(Lay^[TbL].NF)+' entit'#130's, '+IntStr(Nsel)+
   ' s'#130'lectionn'#130'e(s) - Espace : s'#130'lectionner, Entr'#130'e : zoom',ClrBlack);
 Lin(8,TbH-46,TbW-9,TbH-46,ClrShadow);
 Lin(8,TbH-45,TbW-9,TbH-45,ClrHi);
 WinEndPaint(Hps);
 PsH:=SvP;PaintH:=SvH;
End;

Procedure TbSortBy(C:Integer);
Begin
 If TbSortCol=C Then TbSortDesc:=Not TbSortDesc Else Begin
  TbSortCol:=C;
  TbSortDesc:=False;
 End;
 SortOrder(Lay^[TbL],TbOrd,C,TbSortDesc);
 TbTop:=1;TbCur:=1;
End;

Function TbHeaderCol(X:LongInt):Integer;
Var
 C,XX,W:LongInt;
Begin
 TbHeaderCol:=-1;
 XX:=9;
 C:=TbColOff;
 While(C<TbNCol)and(XX<TbW-28)do Begin
  W:=TbColW[C]*8+4;
  If(X>=XX)and(X<XX+W)Then TbHeaderCol:=C;
  XX:=XX+W;
  Inc(C);
 End;
End;

Procedure TbToggle;
Var
 F:PFeature;
Begin
 If(TbCur<1)or(TbCur>Lay^[TbL].NF)Then Exit;
 F:=Lay^[TbL].Feats^[TbOrd^[TbCur]];
 F^.Sel:=Not F^.Sel;
End;

Procedure TbCommand(Id:LongInt);
Var
 I:LongInt;
 X1,Y1,X2,Y2:Double;
Begin
 Case Id of
  1,2:TbDone:=True;
  10:For I:=1 to Lay^[TbL].NF do Lay^[TbL].Feats^[I]^.Sel:=False;
  11:For I:=1 to Lay^[TbL].NF do Lay^[TbL].Feats^[I]^.Sel:=True;
  12:If SelectionExtent(X1,Y1,X2,Y2)Then Begin
   TbZoom:=True;
   TbDone:=True;
  End;
 End;
 TbRefresh;
End;

Function TableProc(H,Msg,Mp1,Mp2:LongInt):LongInt;
Var
 X,Y,K,Fl,Vk,Ch:LongInt;
Begin
 TableProc:=0;
 Case Msg of
  WM_PAINT:TbPaint(H);
  WM_ERASEBACKGROUND:TableProc:=0;
  WM_COMMAND:TbCommand(Lo16(Mp1));
  WM_BUTTON1DOWN,WM_BUTTON1DBLCLK:Begin
   X:=S16(Lo16(Mp1));Y:=TbH-1-S16(Hi16(Mp1));
   WinSetFocus(HWND_DESKTOP,H);
   If(Y>=9)and(Y<9+TbHdrH)Then Begin
    K:=TbHeaderCol(X);
    If K>=0 Then TbSortBy(K);
   End
    Else
   If(Y>=9+TbHdrH)and(Y<9+TbHdrH+TbRows*TbRowH)and(X>=9)and(X<TbW-27)Then Begin
    K:=TbTop+(Y-9-TbHdrH)div TbRowH;
    If(K>=1)and(K<=Lay^[TbL].NF)Then Begin
     TbCur:=K;
     If Msg=WM_BUTTON1DBLCLK Then Begin
      Lay^[TbL].Feats^[TbOrd^[TbCur]]^.Sel:=True;
      TbZoom:=True;
      TbDone:=True;
     End
      Else TbToggle;
    End;
   End;
   TbRefresh;
   TableProc:=1;
  End;
  WM_VSCROLL:Begin
   Case Hi16(Mp2)of
    SB_LINEUP:Dec(TbTop,3);
    SB_LINEDOWN:Inc(TbTop,3);
    SB_PAGEUP:Dec(TbTop,TbRows-1);
    SB_PAGEDOWN:Inc(TbTop,TbRows-1);
    SB_SLIDERTRACK,SB_SLIDERPOSITION:TbTop:=S16(Lo16(Mp2));
   End;
   If TbTop>Lay^[TbL].NF-TbRows+1 Then TbTop:=Lay^[TbL].NF-TbRows+1;
   If TbTop<1 Then TbTop:=1;
   If TbCur<TbTop Then TbCur:=TbTop;
   If TbCur>=TbTop+TbRows Then TbCur:=TbTop+TbRows-1;
   TbRefresh;
  End;
  WM_CHAR:Begin
   Fl:=Lo16(Mp1);Vk:=Hi16(Mp2);Ch:=Lo16(Mp2);
   TableProc:=1;
   If(Fl and KC_KEYUP)<>0 Then Exit;
   If(Fl and KC_VIRTUALKEY)<>0 Then Begin
    Case Vk of
     PVK_UP:Dec(TbCur);
     PVK_DOWN:Inc(TbCur);
     PVK_PAGEUP:Dec(TbCur,TbRows-1);
     PVK_PAGEDOWN:Inc(TbCur,TbRows-1);
     PVK_HOME:TbCur:=1;
     PVK_END:TbCur:=Lay^[TbL].NF;
     PVK_LEFT:If TbColOff>0 Then Dec(TbColOff);
     PVK_RIGHT:If TbColOff<TbNCol-1 Then Inc(TbColOff);
     PVK_SPACE:TbToggle;
     PVK_ESC:TbDone:=True;
     PVK_ENTER,PVK_NEWLINE:Begin
      Lay^[TbL].Feats^[TbOrd^[TbCur]]^.Sel:=True;
      TbZoom:=True;
      TbDone:=True;
     End;
     Else TableProc:=WinDefWindowProc(H,Msg,Mp1,Mp2);
    End;
    TbRefresh;
   End
    Else
   If((Fl and KC_CHAR)<>0)and(Ch=32)Then Begin
    TbToggle;
    TbRefresh;
   End
    Else TableProc:=WinDefWindowProc(H,Msg,Mp1,Mp2);
  End;
  WM_CLOSE:TbDone:=True;
  Else TableProc:=WinDefWindowProc(H,Msg,Mp1,Mp2);
 End;
End;

{ Rend True si l'on doit faire un zoom sur la selection }
Function AttrTable(LIdx:Integer):Boolean;
Var
 I:LongInt;
 Fl,Fw,Fh:LongInt;
 Rc:Array[0..3]of LongInt;
 M:Array[0..7]of LongInt;
 Q:Boolean;
Begin
 AttrTable:=False;
 If(LIdx<1)or(LIdx>NLay)or(Lay^[LIdx].Kind<>lkVector)Then Begin
  MsgBox('Table d''attributs','Cette couche n''a pas de table d''attributs.');
  Exit;
 End;
 If Lay^[LIdx].NF=0 Then Exit;
 TbL:=LIdx;
 TbZoom:=False;TbDone:=False;
 GetMem(TbOrd,Lay^[LIdx].NF*SizeOf(LongInt));
 For I:=1 to Lay^[LIdx].NF do TbOrd^[I]:=I;
 TbNCol:=Lay^[LIdx].NFld+1;
 TbWidths;
 TbRows:=(TbH-9-TbHdrH-72)div TbRowH;
 TbTop:=1;TbCur:=1;TbColOff:=0;TbSortCol:=-1;TbSortDesc:=False;
 Fl:=FCF_TITLEBAR or FCF_SYSMENU or FCF_DLGBORDER;
 TbWnd:=0;TbSb:=0;
 PutZ(LongInt(@NameZ2),'CartTable');
 TbFrm:=WinCreateStdWindow(HWND_DESKTOP,0,LongInt(@Fl),LongInt(@NameZ2),
   Z(PmFix('Table d''attributs - '+Lay^[LIdx].Name)),0,0,0,LongInt(@TbWnd));
 If TbFrm=0 Then Begin
  FreeMem(TbOrd,Lay^[LIdx].NF*SizeOf(LongInt));
  Exit;
 End;
 TbSb:=WinCreateWindow(TbWnd,WC_SCROLLBAR,Z(''),WS_VISIBLE or SBS_VERT,TbW-24,TbH-(9+TbHdrH+TbRows*TbRowH+2),
   16,TbHdrH+TbRows*TbRowH+2,TbWnd,HWND_TOP,20,0,0);
 WinCreateWindow(TbWnd,WC_BUTTON,Z('Fermer'),WS_VISIBLE or BS_PUSHBUTTON or BS_DEFAULT,10,8,90,28,TbWnd,HWND_TOP,1,0,0);
 WinCreateWindow(TbWnd,WC_BUTTON,Z('D'#130's'#130'lectionner'),WS_VISIBLE or BS_PUSHBUTTON,108,8,130,28,TbWnd,HWND_TOP,10,0,0);
 WinCreateWindow(TbWnd,WC_BUTTON,Z('Tout s'#130'lectionner'),WS_VISIBLE or BS_PUSHBUTTON,246,8,150,28,TbWnd,HWND_TOP,11,0,0);
 WinCreateWindow(TbWnd,WC_BUTTON,Z('Zoom s'#130'lection'),WS_VISIBLE or BS_PUSHBUTTON,404,8,130,28,TbWnd,HWND_TOP,12,0,0);
 Rc[0]:=0;Rc[1]:=0;Rc[2]:=TbW;Rc[3]:=TbH;
 WinCalcFrameRect(TbFrm,LongInt(@Rc),0);
 Fw:=Rc[2]-Rc[0];Fh:=Rc[3]-Rc[1];
 WinSetWindowPos(TbFrm,HWND_TOP,MaxI(0,(WinQuerySysValue(HWND_DESKTOP,SV_CXSCREEN)-Fw)div 2),
   MaxI(0,(WinQuerySysValue(HWND_DESKTOP,SV_CYSCREEN)-Fh)div 2),Fw,Fh,
   SWP_SIZE or SWP_MOVE or SWP_ZORDER or SWP_SHOW or SWP_ACTIVATE);
 TbScroll;
 WinSetFocus(HWND_DESKTOP,TbWnd);
 Inc(ModalDepth);
 WinEnableWindow(Frame,0);
 Q:=False;
 While Not TbDone do Begin
  If WinGetMsg(Hab,LongInt(@M),0,0,0)=0 Then Begin
   Q:=True;
   TbDone:=True;
  End
   Else WinDispatchMsg(Hab,LongInt(@M));
 End;
 WinEnableWindow(Frame,1);
 WinDestroyWindow(TbFrm);
 TbFrm:=0;TbWnd:=0;TbSb:=0;
 WinSetActiveWindow(HWND_DESKTOP,Frame);
 WinSetFocus(HWND_DESKTOP,Client);
 Dec(ModalDepth);
 FreeMem(TbOrd,Lay^[LIdx].NF*SizeOf(LongInt));
 If Q Then WinPostMsg(Client,WM_CLOSE,0,0);
 AttrTable:=TbZoom;
End;

{ ------------------------------------------------------------------ }
{ Proprietes d'une couche                                             }
{ ------------------------------------------------------------------ }

Const
 ColorNames='Vert clair|Bleu clair|Jaune|Rouge clair|Cyan clair|Magenta clai'+
   'r|Brun|Gris clair|Vert|Bleu|Rouge|Magenta|Cyan|Noir|Gris fonc'#130'|Blanc';
 ColorCodes:Array[1..16]of Byte=(LightGreen,LightBlue,Yellow,LightRed,
   LightCyan,LightMagenta,Brown,LightGray,Green,Blue,Red,Magenta,Cyan,Black,
     DarkGray,White);

Function ColorName(C:Byte):String;
Var
 I,K,N:Integer;
 S:String;
Begin
 ColorName:='';
 N:=0;
 For I:=1 to 16 do If ColorCodes[I]=C Then N:=I;
 If N=0 Then Exit;
 K:=1;S:='';
 For I:=1 to Length(ColorNames)+1 do
  If(I>Length(ColorNames))or(ColorNames[I]='|')Then Begin
   If K=N Then Begin
    ColorName:=S;
    Exit;
   End;
   Inc(K);S:='';
  End
   Else S:=S+ColorNames[I];
End;

Procedure ChooseColor(Var C:Byte;Const Title:String);
Var
 Sel,I:Integer;
Begin
 Sel:=1;
 For I:=1 to 16 do If ColorCodes[I]=C Then Sel:=I;
 If SmallPick(Title,ColorNames,Sel)Then C:=ColorCodes[Sel];
End;

{ Lignes de description d'une couche (reprises de LayerProperties) }
Procedure LayerInfo(I:Integer;P:PLineList;Var N:Integer);
Var
 K:Integer;
 S:String;
Begin
 AddLine(P,N,'Source  : '+Lay^[I].Source);
 AddLine(P,N,'SCR     : '+Lay^[I].CRS);
 If Lay^[I].Kind=lkRaster Then Begin
  AddLine(P,N,'Type    : Raster (grille ASCII)');
  AddLine(P,N,'Taille  : '+IntStr(Lay^[I].RW)+' x '+IntStr(Lay^[I].RH));
  AddLine(P,N,'Cellule : '+NumStr(Lay^[I].RCell));
  AddLine(P,N,'Minimum : '+NumStr(Lay^[I].RMin));
  AddLine(P,N,'Maximum : '+NumStr(Lay^[I].RMax));
 End
  Else
 Begin
  AddLine(P,N,'Type    : Vecteur - '+GeomLabel(Lay^[I].GType));
  AddLine(P,N,'Entit'#130's : '+IntStr(Lay^[I].NF)+' ('+IntStr(CountSelected(Lay^[I]))+' s'#130'l.)');
  AddLine(P,N,'Champs  : '+IntStr(Lay^[I].NFld));
 End;
 If Lay^[I].HasExt Then Begin
  AddLine(P,N,''#144'tendue :');
  AddLine(P,N,' X '+NumStr(Lay^[I].MinX)+' a '+NumStr(Lay^[I].MaxX));
  AddLine(P,N,' Y '+NumStr(Lay^[I].MinY)+' a '+NumStr(Lay^[I].MaxY));
 End;
 If Lay^[I].Kind=lkVector Then Begin
  AddLine(P,N,'Champs :');
  For K:=1 to Lay^[I].NFld do AddLine(P,N,'  '+Lay^[I].Fld[K]);
 End;
End;

{ Boite des proprietes : nom, couleur, etiquette, visible, remplir ;
  rend True si quelque chose a change }
Function LayerPropsDlg(I:Integer):Boolean;
Var
 P:PLineList;
 N,K,Sel:Integer;
 S:String;
 Vec:Boolean;
 C:LongInt;
Begin
 LayerPropsDlg:=False;
 If(I<1)or(I>NLay)Then Exit;
 Vec:=Lay^[I].Kind=lkVector;
 DlgMode:=dmProps;
 If Not DlgCreate('Propri'#130't'#130's de la couche - '+Lay^[I].Name,600,390)Then Exit;
 DLabel('Description :',10,6,300);
 DList(0,10,28,320,302);
 NewLines(P,N);
 LayerInfo(I,P,N);
 For K:=1 to N do LAdd(DCtl[0],Copy(P^[K]^,1,39));
 FreeLines(P,N);
 DLabel('Nom :',340,6,250);
 DEdit(1,Lay^[I].Name,340,28,250,40);
 DLabel('Couleur :',340,56,250);
 DList(2,340,78,250,96);
 S:='';
 Sel:=0;
 For K:=1 to 16 do If ColorCodes[K]=Lay^[I].Color Then Sel:=K-1;
 K:=1;
 For N:=1 to Length(ColorNames)+1 do
  If(N>Length(ColorNames))or(ColorNames[N]='|')Then Begin
   LAdd(DCtl[2],S);
   S:='';
  End
   Else S:=S+ColorNames[N];
 LSelect(DCtl[2],Sel);
 DLabel(#144'tiquettes (champ) :',340,180,250);
 DList(3,340,202,250,80);
 LAdd(DCtl[3],'(aucune)');
 If Vec Then For K:=1 to Lay^[I].NFld do LAdd(DCtl[3],Lay^[I].Fld[K]);
 If Vec and(Lay^[I].LblFld>=1)and(Lay^[I].LblFld<=Lay^[I].NFld)Then LSelect(DCtl[3],Lay^[I].LblFld)
                                                                Else LSelect(DCtl[3],0);
 DCheck(4,'Couche visible',340,288,250,Lay^[I].Visible);
 If Vec Then DCheck(5,'Remplir les polygones',340,310,250,Lay^[I].Fill);
 DButtons('OK',True);
 DFirst:=1;
 C:=0;
 ModalLoop;
 If DlgRes<>1 Then Exit;
 If Trim(DVal[1])<>'' Then Lay^[I].Name:=Copy(Trim(DVal[1]),1,40);
 { selections des listes lues avant la destruction de la boite }
 If(DLs[2]>=0)and(DLs[2]<16)Then Lay^[I].Color:=ColorCodes[DLs[2]+1];
 If Vec Then Begin
  If(DLs[3]>=1)and(DLs[3]<=Lay^[I].NFld)Then Lay^[I].LblFld:=DLs[3] Else
  If DLs[3]=0 Then Lay^[I].LblFld:=0;
  Lay^[I].Fill:=DChk[5];
  If(Lay^[I].LblFld>0)and Not ShowLabels Then ShowLabels:=True;
 End;
 Lay^[I].Visible:=DChk[4];
 LayerPropsDlg:=True;
End;

{ ------------------------------------------------------------------ }
{ Images de la carte et fil de travail                                }
{ ------------------------------------------------------------------ }

Var
 BufA,BufB,FrontBuf,BackBuf:POffBuf;
 BufCap:LongInt;
 FrontOk:Boolean;
 FrontCW,FrontH,FrontStride:LongInt;
 LblA,LblB,FrontLbl,BackLbl:PLblArr;
 FrontLblN:LongInt;
 CanL,CanT:LongInt;        { coin de la carte dans la zone cliente }
 Stride:LongInt;
 Bmi:Array[0..16+16*4-1]of Byte;
 RenderAgain:Boolean;
 WkPath,WkTitle,WkMsg:String;
 WkCount,WkW,WkH:LongInt;
 WkBmp:Boolean;
 { souris sur la carte }
 DragOn,BandOn:Boolean;
 DragX0,DragY0,DragX1,DragY1:LongInt;
 PanDX,PanDY:LongInt;
 MouseX,MouseY:LongInt;
 MouseIn:Boolean;
 ToolHot:Integer;
 ToolDown:Integer;
 { traitement en cours (CARTPROC ou PYTHON3) }
 ExecF:Text;
 ArgBuf:Array[0..1279]of Byte;
 ArgLen:LongInt;
 FailBuf:Array[0..63]of Byte;
 ProcPid,ProcKind,ProcT0:LongInt;
 ProcId,ProcTitle,ProcOut,ProcHist:String;
 ProcHistArgs:Array[0..MaxParams-1]of String;
 ProcNA:Integer;
 PyPath:String;
 CtxMenu:LongInt;
 MenuT:Array[0..4095]of Byte;
 MenuLen:LongInt;
 Hidden:Array[0..9]of Boolean;
 Quitting:Boolean;
 IsVga16:Boolean;
 HintSave:String;

Const
 jkStartup=6;
 pkAlgo=1; pkPython=2;


Procedure InitBmi(W,H:LongInt);
Var
 I,C:LongInt;
Begin
 FillChar(Bmi,SizeOf(Bmi),0);
 Bmi[0]:=16;
 Bmi[4]:=W and 255;Bmi[5]:=(W shr 8)and 255;
 Bmi[8]:=H and 255;Bmi[9]:=(H shr 8)and 255;
 Bmi[12]:=1;Bmi[14]:=8;
 For I:=0 to 15 do Begin
  C:=VgaRGB(I);
  Bmi[16+I*4]:=C and 255;
  Bmi[17+I*4]:=(C shr 8)and 255;
  Bmi[18+I*4]:=(C shr 16)and 255;
 End;
End;

{ execution d'un travail par le fil (le fil principal attend la fin
  par sa minuterie) }
Function LoadResults(Const Title:String):Integer; Forward;

Procedure StartupJob;
Var
 I:Integer;
Begin
 WkMsg:='';
 WkCount:=0;
 If OptProject<>'' Then Begin
  If LoadProject(OptProject)Then Begin
   AddRecent(FullPath(OptProject));
   If LoadWarn<>'' Then WkMsg:=WkMsg+LoadWarn+'|';
  End
   Else Begin
   Inc(WkCount);
   WkMsg:=WkMsg+LoadErr+'|';
  End;
 End;
 For I:=1 to OptNFiles do Begin
  If ExtOf(OptFiles[I])='.qgs' Then Begin
   If LoadProject(OptFiles[I])Then AddRecent(FullPath(OptFiles[I])) Else Begin
    Inc(WkCount);
    WkMsg:=WkMsg+LoadErr+'|';
   End;
  End
   Else
  If AddLayerFromFile(OptFiles[I],'')=0 Then Begin
   Inc(WkCount);
   WkMsg:=WkMsg+LoadErr+'|';
  End;
 End;
End;

Procedure RunJob;
Var
 Ok:Boolean;
Begin
 WkOk:=False;
 Case WkJob of
  jkRender:Begin
   OffBuf:=BackBuf;
   OffW:=Stride;OffH:=CanH;
   OffFlip:=True;
   GuiMode:=True;
   LblOut:=BackLbl;
   OffScr:=True;
   SetClip(0,0,CanW-1,CanH-1);
   RenderMap;
   OffScr:=False;
   OffBuf:=Nil;
   WkOk:=Not WkAbort;
  End;
  jkProject:WkOk:=LoadProject(WkPath);
  jkFiles:Begin
   WkCount:=AddLayerFromFile(WkPath,'');
   WkOk:=WkCount>0;
  End;
  jkResults:Begin
   WkCount:=LoadResults(WkTitle);
   WkOk:=True;
  End;
  jkExport:Begin
   If RenderOffscreen(WkW,WkH,True,VX1,VY1,VX2,VY2)Then Begin
    If WkBmp Then Ok:=SaveBMP(WkPath) Else Ok:=SavePNG(WkPath);
    FreeOffscreen;
    WkOk:=Ok;
    If Not Ok Then LoadErr:='Impossible d'''#130'crire '+WkPath;
   End;
  End;
  jkStartup:Begin
   StartupJob;
   WkOk:=True;
  End;
 End;
End;

Function Worker(Arg:LongInt):LongInt;
Begin
 While Not WkQuit do Begin
  If WkState=1 Then Begin
   WkLastY:=MsCount;
   WkInside:=True;
   RunJob;
   WkInside:=False;
   WkState:=2;
  End
   Else DosSleep(15);
 End;
 Worker:=0;
End;

Function Busy:Boolean;
Begin
 Busy:=(WkState<>0)and(WkJob<>jkRender);
End;

{ arrete le rendu en cours (le fil s'arrete au prochain point de cession) }
Procedure Idle;
Begin
 If(WkState=1)and(WkJob=jkRender)Then Begin
  WkAbort:=True;
  While WkState=1 do DosSleep(1);
 End;
 If(WkState=2)and(WkJob=jkRender)Then WkState:=0;
 WkAbort:=False;
End;

Procedure StartJob(J:LongInt);
Begin
 Idle;
 WkJob:=J;
 WkAbort:=False;
 LayLocked:=J in[jkProject,jkFiles,jkResults,jkStartup];
 If LayLocked Then WinSetPointer(HWND_DESKTOP,WinQuerySysPointer(HWND_DESKTOP,SPTR_WAIT,0));
 WkState:=1;
End;

Procedure InvalCanvas;
Begin
 InvalTop(CanL,CanT,CanL+CanW,CanT+CanH);
End;

Procedure RequestRender;
Begin
 If Busy Then Begin
  RenderAgain:=True;
  Exit;
 End;
 Idle;
 If(BackBuf=Nil)or(CanW<8)or(CanH<8)Then Exit;
 WkProgress:=0;
 StartJob(jkRender);
 InvalStatus;
End;

{ la carte : nouvelle vue (le rendu suit) }
Procedure MapChanged;
Begin
 RequestRender;
 InvalCanvas;
 InvalStatus;
 InvalTools;
End;

Procedure LayersChanged;
Begin
 RequestRender;
 InvalPanel;
 InvalCanvas;
 InvalStatus;
 InvalTools;
End;

{ Deplace l'image affichee en attendant le nouveau rendu }
Procedure ShiftFront(DX,DY:LongInt);
Var
 Y,SY,W,X0,S0:LongInt;
 Tmp:POffBuf;
Begin
 If Not FrontOk or(FrontBuf=Nil)Then Exit;
 If(Abs(DX)>=FrontCW)or(Abs(DY)>=FrontH)Then Begin
  FillChar(FrontBuf^,FrontStride*FrontH,Background);
  FrontLblN:=0;
  Exit;
 End;
 { lignes de bas en haut : la ligne Y de la carte est la ligne H-1-Y }
 W:=FrontCW-Abs(DX);
 If DX>=0 Then Begin X0:=DX;S0:=0;End Else Begin X0:=0;S0:=-DX;End;
 If DY>=0 Then Begin
  For Y:=FrontH-1 downto 0 do Begin
   SY:=Y-DY;
   If SY>=0 Then Move(FrontBuf^[(FrontH-1-SY)*FrontStride+S0],FrontBuf^[(FrontH-1-Y)*FrontStride+X0],W)
            Else FillChar(FrontBuf^[(FrontH-1-Y)*FrontStride],FrontStride,Background);
  End;
 End
  Else
 Begin
  For Y:=0 to FrontH-1 do Begin
   SY:=Y-DY;
   If SY<FrontH Then Move(FrontBuf^[(FrontH-1-SY)*FrontStride+S0],FrontBuf^[(FrontH-1-Y)*FrontStride+X0],W)
                Else FillChar(FrontBuf^[(FrontH-1-Y)*FrontStride],FrontStride,Background);
  End;
 End;
 For Y:=0 to FrontH-1 do Begin
  If DX>0 Then FillChar(FrontBuf^[(FrontH-1-Y)*FrontStride],DX,Background) Else
  If DX<0 Then FillChar(FrontBuf^[(FrontH-1-Y)*FrontStride+FrontCW+DX],-DX,Background);
 End;
 For Y:=1 to FrontLblN do Begin
  Inc(FrontLbl^[Y].X,DX);
  Inc(FrontLbl^[Y].Y,DY);
 End;
End;

{ Disposition de la fenetre ; tampons de la carte a la bonne taille }
Procedure Layout;
Var
 Need:LongInt;
Begin
 If ShowPanel Then CanL:=PanelW+3 Else CanL:=3;
 CanT:=ToolH+3;
 CanW:=CliW-CanL-3;
 CanH:=CliH-StatH-3-CanT;
 If CanW<8 Then CanW:=8;
 If CanH<8 Then CanH:=8;
 Stride:=(CanW+3)and Not 3;
 Need:=Stride*CanH;
 If Need>BufCap Then Begin
  Idle;
  If BufA<>Nil Then FreeMem(BufA,BufCap);
  If BufB<>Nil Then FreeMem(BufB,BufCap);
  BufCap:=Need;
  GetMem(BufA,BufCap);
  GetMem(BufB,BufCap);
  FillChar(BufA^,BufCap,Background);
  FillChar(BufB^,BufCap,Background);
  FrontBuf:=BufA;BackBuf:=BufB;
  FrontOk:=False;
 End;
 If Not(WkInside)Then SetClip(0,0,CanW-1,CanH-1);
 UpdateView;
End;

{ ------------------------------------------------------------------ }
{ Programmes externes (CARTPROC, PYTHON3)                             }
{ ------------------------------------------------------------------ }

Procedure ArgReset(Const Prog:String);
Var
 K:Integer;
Begin
 ArgLen:=0;
 For K:=1 to Length(Prog)do Begin
  ArgBuf[ArgLen]:=Ord(Prog[K]);
  Inc(ArgLen);
 End;
 ArgBuf[ArgLen]:=0;
 Inc(ArgLen);
 ArgBuf[ArgLen]:=0;
 ArgBuf[ArgLen+1]:=0;
End;

Procedure ArgAdd(Const S:String);
Var
 K:Integer;
 Q:Boolean;
Begin
 Q:=(Pos(' ',S)>0)or(S='');
 If ArgLen+Length(S)+6>High(ArgBuf)Then Exit;
 If ArgBuf[ArgLen]<>0 Then Begin
  { deja un argument : espace }
 End;
 If(ArgLen>0)and(ArgBuf[ArgLen-1]<>0)Then Begin
  ArgBuf[ArgLen]:=32;
  Inc(ArgLen);
 End;
 If Q Then Begin ArgBuf[ArgLen]:=34;Inc(ArgLen);End;
 For K:=1 to Length(S)do Begin
  ArgBuf[ArgLen]:=Ord(S[K]);
  Inc(ArgLen);
 End;
 If Q Then Begin ArgBuf[ArgLen]:=34;Inc(ArgLen);End;
 ArgBuf[ArgLen]:=0;
 ArgBuf[ArgLen+1]:=0;
End;

{ Lance le programme (sortie dans OutFile) ; rend le numero du processus
  ou 0 }
Function StartProc(Const Exe,OutFile:String):LongInt;
Var
 Res:Array[0..1]of LongInt;
 Rc:LongInt;
 PL:PLong;
Begin
 StartProc:=0;
 Assign(ExecF,OutFile);
 {$I-}Rewrite(ExecF);{$I+}
 If IOResult<>0 Then Exit;
 PL:=@ExecF;
 SetStdHandle(-11,PL^);
 SetStdHandle(-12,PL^);
 Res[0]:=0;Res[1]:=0;
 Rc:=DosExecPgm(LongInt(@FailBuf),64,2,LongInt(@ArgBuf),0,LongInt(@Res),Z(Exe));
 SetStdHandle(-11,0);
 SetStdHandle(-12,0);
 If Rc<>0 Then Begin
  {$I-}Close(ExecF);{$I+}
  If IOResult<>0 Then;
  Exit;
 End;
 StartProc:=Res[0];
End;

{ -1 : en cours ; sinon code de sortie }
Function PollProc(Pid:LongInt):LongInt;
Var
 Res:Array[0..1]of LongInt;
 P,R:LongInt;
Begin
 Res[0]:=0;Res[1]:=0;P:=0;
 R:=DosWaitChild(0,1,LongInt(@Res),LongInt(@P),Pid);
 If R=129 Then PollProc:=-1 Else Begin
  If R<>0 Then Res[1]:=0;
  {$I-}Close(ExecF);{$I+}
  If IOResult<>0 Then;
  PollProc:=Res[1];
 End;
End;

{ Execution courte (list, help, plugins) : la fenetre attend, PM continue
  de tourner. Rend le code de sortie ou -1 }
Function RunWait(Const Exe,OutFile:String):LongInt;
Var
 Pid,R,T0:LongInt;
 M:Array[0..7]of LongInt;
Begin
 RunWait:=-1;
 Pid:=StartProc(Exe,OutFile);
 If Pid=0 Then Exit;
 T0:=MsCount;
 If Frame<>0 Then Begin
  Inc(ModalDepth);
  WinEnableWindow(Frame,0);
  WinSetPointer(HWND_DESKTOP,WinQuerySysPointer(HWND_DESKTOP,SPTR_WAIT,0));
 End;
 Repeat
  R:=PollProc(Pid);
  If R=-1 Then Begin
   If MsCount-T0>120000 Then Begin
    DosKillProcess(0,Pid);
    R:=PollProc(Pid);
    R:=-2;
   End
    Else
   If Frame<>0 Then Begin
    If WinGetMsg(Hab,LongInt(@M),0,0,0)<>0 Then WinDispatchMsg(Hab,LongInt(@M))
    Else Quitting:=True;
   End
    Else DosSleep(30);
  End;
 Until R<>-1;
 If Frame<>0 Then Begin
  WinEnableWindow(Frame,1);
  Dec(ModalDepth);
  WinSetPointer(HWND_DESKTOP,WinQuerySysPointer(HWND_DESKTOP,SPTR_ARROW,0));
  WinSetActiveWindow(HWND_DESKTOP,Frame);
 End;
 If R<0 Then R:=-1;
 RunWait:=R;
End;

Function QpRun(Const Args,OutFile:String):Integer;
Var
 S,T:String;
 P:Integer;
Begin
 QpRun:=-1;
 If QPath='' Then Exit;
 ArgReset(QPath);
 S:=Args;
 While S<>'' do Begin
  P:=Pos(' ',S);
  If P=0 Then P:=Length(S)+1;
  T:=Copy(S,1,P-1);
  Delete(S,1,P);
  If T<>'' Then ArgAdd(T);
 End;
 QpRun:=RunWait(QPath,OutFile);
End;

{ ------------------------------------------------------------------ }
{ Traitement (CARTPROC.EXE)                                            }
{ ------------------------------------------------------------------ }

Function ListFile:String;
Begin
 ListFile:=JoinPath(TmpDir,'ALGOS.TXT');
End;

Function LogFile:String;
Begin
 LogFile:=JoinPath(TmpDir,'LASTRUN.TXT');
End;

Function HistoryFile:String;
Begin
 HistoryFile:=JoinPath(ProcDir,'HISTORY.LOG');
End;

Function NeedQgisProcess:Boolean;
Begin
 NeedQgisProcess:=QPath<>'';
 If QPath='' Then
  MsgBox('CARTPROC introuvable',
    'Les algorithmes de traitement sont ex'#130'cut'#130's par CARTPROC.EXE. Placer '+
    'CARTPROC.EXE dans le r'#130'pertoire de CARTOGRA.EXE, '#133' la racine de C: ou dans un '+
    'r'#130'pertoire du PATH.');
End;

Function LoadAlgos:Boolean;
Var
 P:PLineList;
 N,I,T:Integer;
 S:String;
Begin
 LoadAlgos:=NAlgo>0;
 If NAlgo>0 Then Exit;
 If Not NeedQgisProcess Then Exit;
 If Algos=Nil Then GetMem(Algos,SizeOf(TAlgoArr));
 EnsureDirs;
 SetMsg('Lecture de la liste des algorithmes...');
 If QpRun('list',ListFile)<>0 Then Begin
  SetMsg('');
  MsgErr('Erreur','Impossible d''obtenir la liste des algorithmes.');
  Exit;
 End;
 LoadFileLines(ListFile,P,N);
 For I:=1 to N do Begin
  S:=P^[I]^;
  If(Length(S)>8)and(S[1]=' ')and(NAlgo<MaxAlgos)Then Begin
   S:=Trim(S);
   T:=Pos(' ',S);
   If T>0 Then Begin
    Inc(NAlgo);
    Algos^[NAlgo].Id:=Copy(S,1,T-1);
    Algos^[NAlgo].Title:=Trim(Copy(S,T+1,255));
   End;
  End;
 End;
 FreeLines(P,N);
 SetMsg(IntStr(NAlgo)+' algorithmes');
 LoadAlgos:=NAlgo>0;
End;

{ Chemin GeoJSON d'une couche (la couche est exportee si necessaire) }
Function LayerGeoJsonPath(I:Integer):String;
Var
 E,Path:String;
Begin
 E:=ExtOf(Lay^[I].Source);
 If((E='.geojson')or(E='.json')or(E='.gjs'))and FileExist(Lay^[I].Source)Then Begin
  LayerGeoJsonPath:=Lay^[I].Source;
  Exit;
 End;
 EnsureDirs;
 Path:=JoinPath(ProcDir,'COUCHE'+IntStr(I)+'.GJS');
 If WriteGeoJSON(Lay^[I],Path,False)Then LayerGeoJsonPath:=Path Else
   LayerGeoJsonPath:='';
End;

{ Lit les parametres d'un algorithme dans la sortie de "help" }
Function ReadHelp(Const Id:String;Var Prm:Array of TParam;Var NP:Integer;
  Var Title:String):Boolean;
Var
 P:PLineList;
 N,I:Integer;
 S,T:String;
 InArgs:Boolean;
 Cur:Integer;
 K:Integer;
Begin
 ReadHelp:=False;
 NP:=0;
 Title:=Id;
 If QpRun('help '+Id,JoinPath(TmpDir,'HELP.TXT'))<>0 Then Exit;
 LoadFileLines(JoinPath(TmpDir,'HELP.TXT'),P,N);
 If N=0 Then Exit;
 K:=Pos(' (',P^[1]^);
 If K>1 Then Title:=Copy(P^[1]^,1,K-1);
 InArgs:=False;
 Cur:=-1;
 For I:=1 to N do Begin
  S:=P^[I]^;
  If S='Arguments' Then InArgs:=True Else
  If S='Outputs' Then InArgs:=False Else
  If InArgs and(Length(S)>0)and(S[1]<>' ')and(S[1]<>'-')Then Begin
   K:=Pos(': ',S);
   If(K>1)and(NP<=High(Prm))Then Begin
    Cur:=NP;
    Inc(NP);
    Prm[Cur].Name:=Copy(S,1,K-1);
    Prm[Cur].Desc:=Copy(S,K+2,120);
    Prm[Cur].Typ:='';
    Prm[Cur].Req:=False;
    Prm[Cur].Def:='';
    Prm[Cur].Value:='';
   End;
  End
   Else
  If InArgs and(Cur>=0)and(Length(S)>0)and(S[1]=' ')Then Begin
   T:=Trim(S);
   If Copy(T,1,14)='Argument type:' Then Prm[Cur].Typ:=Trim(Copy(T,15,40)) Else
   If T='Required' Then Prm[Cur].Req:=True Else
   If Copy(T,1,14)='Default value:' Then Prm[Cur].Def:=Trim(Copy(T,15,40));
  End;
 End;
 FreeLines(P,N);
 ReadHelp:=True;
End;

Function NextVectorLayer(After:Integer):Integer;
Var
 I:Integer;
Begin
 NextVectorLayer:=0;
 For I:=After+1 to NLay do
  If Lay^[I].Kind=lkVector Then Begin
   NextVectorLayer:=I;
   Exit;
  End;
End;

Function NextRasterLayer(After:Integer):Integer;
Var
 I:Integer;
Begin
 NextRasterLayer:=0;
 For I:=After+1 to NLay do
  If Lay^[I].Kind=lkRaster Then Begin
   NextRasterLayer:=I;
   Exit;
  End;
End;

Procedure FillDefaults(Const Id:String;Var Prm:Array of TParam;NP:Integer);
Var
 I,VecCount,RasCount,Cur:Integer;
 T:String;
Begin
 VecCount:=0;
 RasCount:=0;
 Inc(RunCount);
 For I:=0 to NP-1 do Begin
  T:=Prm[I].Typ;
  Prm[I].Value:=Prm[I].Def;
  If T='vector' Then Begin
   Inc(VecCount);
   Cur:=0;
   If VecCount=1 Then Begin
    If LayerIsVector Then Cur:=ActiveLay Else Cur:=NextVectorLayer(0);
   End
    Else Begin
    Cur:=NextVectorLayer(0);
    If Cur=ActiveLay Then Cur:=NextVectorLayer(Cur);
   End;
   If Cur>0 Then Prm[I].Value:=LayerGeoJsonPath(Cur);
  End
   Else
  If T='raster' Then Begin
   Inc(RasCount);
   Cur:=0;
   If RasCount=1 Then Begin
    If LayerIsRaster Then Cur:=ActiveLay Else Cur:=NextRasterLayer(0);
   End
    Else Begin
    Cur:=NextRasterLayer(0);
    If Cur=ActiveLay Then Cur:=NextRasterLayer(Cur);
   End;
   If Cur>0 Then Prm[I].Value:=Lay^[Cur].Source;
  End
   Else
  If T='vectorDestination' Then
   Prm[I].Value:=JoinPath(ProcDir,'OUT'+IntStr(RunCount)+'.GJS')
  Else
  If T='rasterDestination' Then
   Prm[I].Value:=JoinPath(ProcDir,'OUT'+IntStr(RunCount)+'.ASC')
  Else
  If T='fileDestination' Then
   Prm[I].Value:=JoinPath(ProcDir,'OUT'+IntStr(RunCount)+'.TXT')
  Else
  If T='crs' Then Begin
   If Prm[I].Def='' Then Prm[I].Value:=ProjCRS;
  End;
 End;
End;

{ Ajoute les couches produites par un algorithme (section "Results") }
Function LoadResults(Const Title:String):Integer;
Var
 P:PLineList;
 N,I,K,Added:Integer;
 S,Nm,V:String;
 InRes:Boolean;
 E:String;
Begin
 Added:=0;
 LoadFileLines(ProcOut,P,N);
 InRes:=False;
 For I:=1 to N do Begin
  S:=P^[I]^;
  If S='Results' Then InRes:=True Else
  If InRes and(Length(S)>2)and(S[1]<>'-')Then Begin
   K:=Pos(':',S);
   If K>1 Then Begin
    Nm:=Copy(S,1,K-1);
    V:=Trim(Copy(S,K+1,255));
    E:=ExtOf(V);
    If FileExist(V)and((E='.geojson')or(E='.json')or(E='.gjs')or(E='.asc'))Then
     If AddLayerFromFile(V,Copy(Title+' '+Nm,1,40))>0 Then Inc(Added);
   End;
  End;
 End;
 FreeLines(P,N);
 LoadResults:=Added;
End;

Procedure AppendHistory(Const Line:String);
Var
 H:Text;
Begin
 Assign(H,HistoryFile);
 If FileExist(HistoryFile)Then Begin
  {$I-}Append(H);{$I+}
 End
  Else Begin
  {$I-}Rewrite(H);{$I+}
 End;
 If IOResult<>0 Then Exit;
 {$I-}
 WriteLn(H,Line);
 Close(H);
 {$I+}
 If IOResult<>0 Then;
End;

Procedure RunAlgorithm(Const Id:String);
Var
 Prm:Array[0..MaxParams-1]of TParam;
 NP,I:Integer;
 Title,H:String;
 Ok:Boolean;
Begin
 If ProcPid<>0 Then Begin
  MsgBox('Traitement','Un traitement est d'#130'j'#133' en cours (Traitement -> Arr'#136'ter).');
  Exit;
 End;
 If Not NeedQgisProcess Then Exit;
 EnsureDirs;
 SetMsg('Lecture des param'#138'tres de '+Id+'...');
 If Not ReadHelp(Id,Prm,NP,Title)Then Begin
  SetMsg('');
  MsgErr('Algorithme inconnu','CARTPROC ne conna'#140't pas l''algorithme '+Id+'.');
  Exit;
 End;
 SetMsg('');
 FillDefaults(Id,Prm,NP);
 LastAlgo:=Id;
 Ok:=False;
 While Not Ok do Begin
  If NP>0 Then
   If Not FormDlg(Title+' ('+Id+')',Prm,NP)Then Exit;
  Ok:=True;
  For I:=0 to NP-1 do
   If Ok and Prm[I].Req and(Trim(Prm[I].Value)='')Then Begin
    Ok:=False;
    MsgErr('Param'#138'tre manquant','Le param'#138'tre '+Prm[I].Name+' est obligatoire.');
   End;
 End;
 ArgReset(QPath);
 ArgAdd('run');
 ArgAdd(Id);
 ProcNA:=0;
 For I:=0 to NP-1 do
  If Trim(Prm[I].Value)<>'' Then Begin
   ArgAdd('--'+Prm[I].Name+'='+Trim(Prm[I].Value));
   ProcHistArgs[ProcNA]:='--'+Prm[I].Name+'='+Trim(Prm[I].Value);
   Inc(ProcNA);
  End;
 ProcOut:=LogFile;
 ProcPid:=StartProc(QPath,ProcOut);
 If ProcPid=0 Then Begin
  MsgErr('Traitement','Impossible de lancer '+QPath+'.');
  Exit;
 End;
 ProcKind:=pkAlgo;
 ProcId:=Id;
 ProcTitle:=Title;
 ProcT0:=MsCount;
 ProcRunning:=True;
 SetMsg('Ex'#130'cution de '+Id+'... (Traitement -> Arr'#136'ter)');
 InvalTools;
End;

{ fin d'un algorithme (minuterie) }
Procedure AlgoFinished(Code:LongInt);
Var
 I:Integer;
 H:String;
 T:Text;
Begin
 ProcPid:=0;
 ProcRunning:=False;
 LastLog:=ProcOut;
 { historique : run ID --NOM=valeur ... -> code }
 Assign(T,HistoryFile);
 If FileExist(HistoryFile)Then Begin
  {$I-}Append(T);{$I+}
 End
  Else Begin
  {$I-}Rewrite(T);{$I+}
 End;
 If IOResult=0 Then Begin
  {$I-}
  Write(T,'run ',ProcId);
  For I:=0 to ProcNA-1 do Write(T,' ',ProcHistArgs[I]);
  WriteLn(T,'  -> ',Code);
  Close(T);
  {$I+}
  If IOResult<>0 Then;
 End;
 If Code<>0 Then Begin
  SetMsg(#144'chec de '+ProcId+' (code '+IntStr(Code)+')');
  ViewFile('Erreur - '+ProcId+' (code '+IntStr(Code)+')',ProcOut);
  Exit;
 End;
 WkTitle:=ProcTitle;
 SetMsg(ProcTitle+' : lecture du r'#130'sultat...');
 StartJob(jkResults);
 InvalPanel;
End;

Procedure ResultsLoaded;
Begin
 If WkCount>0 Then Begin
  SetMsg(ProcTitle+' : termin'#130', '+IntStr(WkCount)+' couche(s) ajout'#130'e(s)');
  If NLay=WkCount Then ZoomAll;
  ActiveLay:=1;
  Dirty:=True;
 End
  Else
 Begin
  SetMsg(ProcTitle+' : termin'#130);
  ViewFile('R'#130'sultat - '+ProcId,ProcOut);
 End;
 LayersChanged;
End;

Procedure StopProc;
Begin
 If ProcPid=0 Then Exit;
 DosKillProcess(0,ProcPid);
 PollProc(ProcPid);
 ProcPid:=0;
 ProcRunning:=False;
 SetMsg('Traitement arr'#136't'#130);
 InvalTools;
End;

Procedure Toolbox;
Var
 P:PLineList;
 N,I,Sel:Integer;
Begin
 If Not LoadAlgos Then Exit;
 NewLines(P,N);
 For I:=1 to NAlgo do AddLine(P,N,PadR(Algos^[I].Id,30)+Algos^[I].Title);
 Sel:=1;
 { boite en bas a droite : la carte et les couches restent visibles }
 PkW:=470;PkH:=330;DlgPlace:=1;
 If PickList('Bo'#140'te '#133' outils de traitement',P,N,Sel,True)Then Begin
  FreeLines(P,N);
  RunAlgorithm(Algos^[Sel].Id);
 End
  Else FreeLines(P,N);
End;

{ Interpreteur Python d'OS2-Zero }
Function PythonExe:String;
Begin
 PythonExe:='';
 If FileExist('C:\PYTHON3.EXE')Then PythonExe:='C:\PYTHON3.EXE' Else
  PythonExe:=FindProgram('PYTHON3.EXE');
End;

Procedure StartPython(Const Script:String);
Var
 Py:String;
Begin
 Py:=PythonExe;
 If Py='' Then Begin
  MsgErr('Script Python','L''interpr'#130'teur Python (C:\PYTHON3.EXE) n''est pas install'#130'. '+
   'Installer le composant qui le contient, puis recommencer.');
  Exit;
 End;
 If ProcPid<>0 Then Begin
  MsgBox('Script Python','Un traitement est d'#130'j'#133' en cours.');
  Exit;
 End;
 EnsureDirs;
 ArgReset(Py);
 ArgAdd(Script);
 ProcOut:=LogFile;
 ProcPid:=StartProc(Py,ProcOut);
 If ProcPid=0 Then Begin
  MsgErr('Script Python','Impossible de lancer '+Py+'.');
  Exit;
 End;
 ProcKind:=pkPython;
 PyPath:=Script;
 ProcId:=FileOf(Script);
 ProcRunning:=True;
 SetMsg('Ex'#130'cution de '+FileOf(Script)+'...');
End;

Procedure PythonFinished(Code:LongInt);
Begin
 ProcPid:=0;
 ProcRunning:=False;
 LastLog:=ProcOut;
 If Code<>0 Then SetMsg('Le script a signal'#130' une erreur (code '+IntStr(Code)+')')
            Else SetMsg('Script termin'#130);
 ViewFile('Sortie de '+FileOf(PyPath)+' (code '+IntStr(Code)+')',ProcOut);
End;

{ ------------------------------------------------------------------ }
{ Cartes d'exemple                                                    }
{ ------------------------------------------------------------------ }

Function QgsTitle(Const FN:String):String;
Var
 H,Act,N,K,A,B:LongInt;
 Buf:Array[0..1535]of Byte;
 S:String;
Begin
 QgsTitle:='';
 H:=0;Act:=0;N:=0;
 If DosOpen(Z(FN),LongInt(@H),LongInt(@Act),0,0,1,$40,0)<>0 Then Exit;
 DosRead(H,LongInt(@Buf),SizeOf(Buf),LongInt(@N));
 DosClose(H);
 A:=-1;
 For K:=0 to N-8 do
  If(A<0)and(Buf[K]=60)and(Buf[K+1]=116)and(Buf[K+2]=105)and(Buf[K+3]=116)and
    (Buf[K+4]=108)and(Buf[K+5]=101)and(Buf[K+6]=62)Then A:=K+7;
 If A<0 Then Exit;
 S:='';
 B:=A;
 While(B<N)and(Buf[B]<>60)and(Length(S)<200)do Begin
  S:=S+Chr(Buf[B]);
  Inc(B);
 End;
 QgsTitle:=XmlUnesc(FromExternal(S));
End;

Procedure OpenProjectFile(Const FN:String); Forward;

{ cartes d'exemple absentes (CD en direct) : ou les trouver }
Procedure MsgNoMaps;
Begin
 MsgBox('Cartes d''exemple',
  'Les cartes d''exemple ne sont pas sur le CD en direct : elles sont install'#130'es avec OS2-Zero '+
  '(CD-ROM d''installation) dans C:\CARTOGRA. Projet -> Ouvrir lit vos propres projets .QGS et '+
  'couches GeoJSON.');
End;

Procedure SamplesDlg;
Var
 P:PLineList;
 N,Sel,K:Integer;
 H,Cnt,Rc,Off,I:LongInt;
 Buf:Array[0..4095]of Byte;
 Nm:Array[1..80]of String[12];
 NN:Integer;
 S,T:String;
Begin
 If Not DirExist(MapsDir)Then Begin
  MsgNoMaps;
  Exit;
 End;
 NN:=0;
 H:=-1;Cnt:=1;
 Rc:=DosFindFirst(Z(JoinPath(MapsDir,'*.QGS')),LongInt(@H),$27,LongInt(@Buf),SizeOf(Buf),LongInt(@Cnt),1);
 While(Rc=0)and(Cnt>0)do Begin
  Off:=0;
  While Cnt>0 do Begin
   S:='';
   For I:=0 to Buf[Off+28]-1 do If I<12 Then S:=S+Chr(Buf[Off+29+I]);
   If NN<80 Then Begin
    Inc(NN);
    Nm[NN]:=StrUp(S);
   End;
   Dec(Cnt);
   I:=Buf[Off]or(Buf[Off+1]shl 8);
   If I=0 Then Cnt:=0 Else Off:=Off+I;
  End;
  Cnt:=1;
  Rc:=DosFindNext(H,LongInt(@Buf),SizeOf(Buf),LongInt(@Cnt));
 End;
 If H<>-1 Then DosFindClose(H);
 If NN=0 Then Begin
  MsgBox('Cartes d''exemple','Aucun projet .QGS dans '+MapsDir+'.');
  Exit;
 End;
 { tri par nom }
 For I:=1 to NN-1 do
  For K:=I+1 to NN do
   If Nm[K]<Nm[I]Then Begin
    S:=Nm[I];Nm[I]:=Nm[K];Nm[K]:=S;
   End;
 SetMsg('Lecture des titres des cartes...');
 NewLines(P,N);
 For I:=1 to NN do Begin
  T:=QgsTitle(JoinPath(MapsDir,Nm[I]));
  If T='' Then T:='(sans titre)';
  AddLine(P,N,PadR(Nm[I],13)+T);
 End;
 SetMsg(IntStr(NN)+' cartes dans '+MapsDir);
 Sel:=1;
 If PickList('Cartes d''exemple ('+IntStr(NN)+' projets de '+MapsDir+')',P,N,Sel,True)Then Begin
  FreeLines(P,N);
  OpenProjectFile(JoinPath(MapsDir,Nm[Sel]));
 End
  Else FreeLines(P,N);
End;

{ ------------------------------------------------------------------ }
{ Commandes                                                           }
{ ------------------------------------------------------------------ }

Procedure SetTitle;
Var
 S:String;
Begin
 If Frame=0 Then Exit;
 S:=AppTitle;
 If ProjTitle<>'' Then S:=S+' - '+ProjTitle Else
 If ProjFile<>'' Then S:=S+' - '+FileOf(ProjFile);
 If Length(S)>70 Then S:=Copy(S,1,68)+'..';
 WinSetWindowText(Frame,Z(PmFix(S)));
End;

Function ConfirmDiscard:Boolean;
Begin
 If Dirty and(NLay>0)Then ConfirmDiscard:=AskYesNo(AppTitle,
   'Le projet a '#130't'#130' modifi'#130'. Abandonner les modifications ?')
                     Else ConfirmDiscard:=True;
End;

Procedure ShowLoadError;
Begin
 If LoadErr<>'' Then MsgErr('Erreur de chargement',LoadErr);
End;

Procedure AddFile(Const FN:String);
Begin
 WkPath:=FN;
 SetMsg('Lecture de '+FileOf(FN)+'...');
 StartJob(jkFiles);
 InvalPanel;
End;

Procedure FileLoaded;
Begin
 If WkOk Then Begin
  If Truncated Then SetMsg('Attention : couche tronqu'#130'e (limite de m'#130'moire atteinte)')
               Else SetMsg('Couche ajout'#130'e : '+Lay^[1].Name);
  ActiveLay:=1;
  If NLay=1 Then ZoomAll;
  Dirty:=True;
 End
  Else ShowLoadError;
 LayersChanged;
End;

Procedure OpenProjectFile(Const FN:String);
Begin
 If Not ConfirmDiscard Then Exit;
 WkPath:=FN;
 SetMsg('Ouverture de '+FileOf(FN)+'...');
 MeasN:=0;
 StartJob(jkProject);
 InvalPanel;
End;

Procedure ProjectLoaded;
Begin
 If WkOk Then Begin
  AddRecent(FullPath(WkPath));
  LastDir:=DirOf(FullPath(WkPath));
  HistN:=0;HistPos:=0;
  If PExtOk Then ZoomToExtent(PEx1,PEy1,PEx2,PEy2) Else ZoomAll;
  If(ActiveLay<1)or(ActiveLay>NLay)Then ActiveLay:=1;
  If NLay=0 Then ActiveLay:=0;
  If LoadWarn<>'' Then MsgBox('Projet',LoadWarn)
                  Else SetMsg('Projet ouvert : '+WkPath);
 End
  Else
 Begin
  ShowLoadError;
 End;
 SetTitle;
 LayersChanged;
End;

Procedure StartupLoaded;
Begin
 If PExtOk and(OptProject<>'')Then ZoomToExtent(PEx1,PEy1,PEx2,PEy2) Else ZoomAll;
 If NLay>0 Then ActiveLay:=1;
 If WkMsg<>'' Then MsgBox('Chargement',WkMsg)
 Else SetMsg(IntStr(NLay)+' couche(s)');
 SetTitle;
 LayersChanged;
 If OptCode<>'' Then StartPython(OptCode) Else
 If OptPython<>'' Then StartPython(OptPython);
End;

Procedure DoSaveAs;
Var
 Path:String;
Begin
 Path:=ProjFile;
 If(Path='')or Not CanWrite(DirOf(FullPath(Path)))Then Path:=JoinPath(WorkDir,'PROJET.QGS');
 If FileDlg('Enregistrer le projet sous','.qgs',True,Path)Then Begin
  If ExtOf(Path)<>'.qgs' Then Path:=Path+'.QGS';
  If FileExist(Path)Then
   If Not AskYesNo('Enregistrer',FileOf(Path)+' existe d'#130'j'#133'. Remplacer ?')Then
     Exit;
  ProjFile:=Path;
  If SaveProject(Path)Then Begin
   Dirty:=False;
   AddRecent(FullPath(Path));
   SetMsg('Projet enregistr'#130' : '+Path);
  End
   Else MsgErr('Erreur','Impossible d'''#130'crire '+Path);
  SetTitle;
 End;
End;

Procedure DoSave;
Begin
 If(ProjFile='')or Not CanWrite(DirOf(FullPath(ProjFile)))Then DoSaveAs Else Begin
  If SaveProject(ProjFile)Then Begin
   Dirty:=False;
   SetMsg('Projet enregistr'#130' : '+ProjFile);
  End
   Else MsgErr('Erreur','Impossible d'''#130'crire '+ProjFile);
 End;
End;

{ dossier ou l'on peut ecrire pour une sortie (le CD est en lecture seule) }
Function OutDir:String;
Begin
 If(LastDir<>'')and CanWrite(LastDir)Then OutDir:=LastDir Else OutDir:=WorkDir;
End;

Procedure DoExportImage;
Var
 Path:String;
Begin
 Path:=JoinPath(OutDir,'CARTE.PNG');
 If Not FileDlg('Exporter la carte en image (.png ou .bmp)','.png;.bmp',True,Path)Then Exit;
 If ExtOf(Path)<>'.bmp' Then Begin
  If ExtOf(Path)<>'.png' Then Path:=Path+'.PNG';
 End;
 WkPath:=Path;
 WkBmp:=ExtOf(Path)='.bmp';
 WkW:=CanW;WkH:=CanH;
 SetMsg('Rendu de l''image...');
 StartJob(jkExport);
End;

Procedure ExportDone;
Begin
 If WkOk Then SetMsg('Image enregistr'#130'e : '+WkPath+' ('+IntStr(WkW)+' x '+IntStr(WkH)+')')
         Else MsgErr('Erreur',LoadErr);
End;

Procedure DoExportDXF;
Var
 Path:String;
Begin
 Path:=JoinPath(OutDir,'EXPORT.DXF');
 If Not FileDlg('Exporter en DXF','.dxf',True,Path)Then Exit;
 If ExtOf(Path)<>'.dxf' Then Path:=Path+'.DXF';
 WinSetPointer(HWND_DESKTOP,WinQuerySysPointer(HWND_DESKTOP,SPTR_WAIT,0));
 If ExportDXF(Path,False,0,0,0,0)Then SetMsg('DXF enregistr'#130' ('+IntStr(DxfCnt)+
   ' entit'#130's) : '+Path)
                                 Else MsgErr('Erreur','Impossible d'''#130'crire '+Path);
 WinSetPointer(HWND_DESKTOP,WinQuerySysPointer(HWND_DESKTOP,SPTR_ARROW,0));
End;

Procedure SetTool(T:Byte);
Begin
 Tool:=T;
 BandOn:=False;
 DragOn:=False;
 Case T of
  tlPan:SetMsg('D'#130'placer la carte : glisser avec la souris');
  tlZoomIn:SetMsg('Zoom avant : cliquer ou tracer un rectangle');
  tlZoomOut:SetMsg('Zoom arri'#138're : cliquer sur la carte');
  tlIdentify:SetMsg('Identifier : cliquer sur une entit'#130' (couche active d''abord)');
  tlSelect:SetMsg('S'#130'lection : cliquer ou tracer un rectangle (couche active)');
  tlMeasure:SetMsg('Mesure : bouton 1 = point, bouton 2 = recommencer');
 End;
 InvalTools;
End;

Procedure SelectionMsg;
Begin
 SetMsg(IntStr(TotalSelected)+' entit'#130'(s) s'#130'lectionn'#130'e(s)');
End;

Procedure DoSelectExpr;
Var
 S:String;
 N:LongInt;
Begin
 If Not LayerIsVector Then Exit;
 S:='';
 If InputBox('S'#130'lection par expression - '+Lay^[ActiveLay].Name,
   'champ OP valeur (OP : =, !=, <, >, <=, >=, LIKE)',S,80)Then Begin
  N:=SelectByExpr(Lay^[ActiveLay],S);
  If N<0 Then MsgErr('Expression invalide',
    'Syntaxe : champ OP valeur, o'#151' OP est =, !=, <, >, <=, >= ou LIKE. La couche a '+
      IntStr(Lay^[ActiveLay].NFld)+' champ(s) (Couche -> Propri'#130't'#130's).')
  Else Begin
   MapChanged;
   SelectionMsg;
  End;
 End;
End;

Procedure MoveLayer(Dir:Integer);
Var
 T:TLayer;
 A,B:Integer;
Begin
 A:=ActiveLay;
 B:=A+Dir;
 If(A<1)or(B<1)or(B>NLay)Then Exit;
 T:=Lay^[A];Lay^[A]:=Lay^[B];Lay^[B]:=T;
 ActiveLay:=B;
 Dirty:=True;
 LayersChanged;
End;

Procedure SetProjCrs(Id:Byte;Const Name:String);
Begin
 ProjCrsId:=Id;
 ProjCRS:=Name;
 Dirty:=True;
 MeasN:=0;
 ZoomAll;
 LayersChanged;
End;

Procedure DoCmdLineInfo;
Var
 P:PLineList;
 N:Integer;
 S:String;
 Procedure Opt(Const Nm,V:String);
 Begin
  If V<>'' Then AddLine(P,N,'  '+Nm+' '+V);
 End;
Begin
 NewLines(P,N);
 AddLine(P,N,'Profil        : '+ProfileDir);
 AddLine(P,N,'R'#130'glages      : '+SettingsFile);
 AddLine(P,N,'Travail       : '+TmpDir);
 AddLine(P,N,'Cartes        : '+MapsDir);
 If QPath<>'' Then S:=QPath Else S:='(introuvable)';
 AddLine(P,N,'CARTPROC      : '+S);
 S:=PythonExe;
 If S='' Then S:='(non install'#130')';
 AddLine(P,N,'Python        : '+S);
 AddLine(P,N,'');
 AddLine(P,N,'Options actives :');
 If OptNoLogo Then AddLine(P,N,'  --nologo');
 If OptNoVerCheck Then AddLine(P,N,'  --noversioncheck');
 If OptNoPlugins Then AddLine(P,N,'  --noplugins');
 If OptNoCustom Then AddLine(P,N,'  --nocustomization');
 Opt('--profile',OptProfile);
 Opt('--configpath',OptConfigPath);
 Opt('--optionspath',OptOptionsPath);
 Opt('--profiles-path',OptProfilesPath);
 Opt('--project',OptProject);
 ViewLines('Options de lancement',P,N,600,300);
 FreeLines(P,N);
End;

Procedure DoAbout;
Var
 S:String;
Begin
 DlgMode:=dmAbout;
 If Not DlgCreate('A propos de Cartographium',500,270)Then Exit;
 DLabel(AppTitle+' '+VersionStr,90,12,400);
 DLabel('Syst'#138'me d''information g'#130'ographique pour OS2-Zero',90,32,400);
 DLabel('Compatible avec les projets .qgs '+QgisCompat+' ; couches',90,64,400);
 DLabel('GeoJSON, Shapefile, CSV, grille ESRI ASCII ;',90,82,400);
 DLabel('exports GeoJSON, DXF, PNG et BMP.',90,100,400);
 If QPath<>'' Then S:='Traitement : '+QPath Else S:='Traitement : CARTPROC.EXE (absent)';
 DLabel(S,90,124,400);
 DLabel('Port'#130' du d'#130'p'#147't GEO-COMMANDER vers Presentation',90,156,400);
 DLabel('Manager (look & feel OS/2).',90,174,400);
 DLabel('Auteur : Sylvain Maltais (support@gladir.com)',90,196,400);
 DButtons('OK',False);
 ModalLoop;
End;

Procedure DoPython;
Var
 Path:String;
Begin
 If PythonExe='' Then Begin
  StartPython('');
  Exit;
 End;
 Path:=JoinPath(LastDir,'SCRIPT.PY');
 If Not FileDlg('Ex'#130'cuter un script Python','.py',False,Path)Then Exit;
 StartPython(Path);
End;

Procedure ProcAlgo(Const Id:String);
Begin
 RunAlgorithm(Id);
End;

Procedure ShowLines(Const Title:String;Usage:Boolean);
Var
 P:PLineList;
 N:Integer;
Begin
 NewLines(P,N);
 If Usage Then UsageLines(P,N) Else HelpLines(P,N);
 ViewLines(Title,P,N,600,380);
 FreeLines(P,N);
End;

Procedure ZoomCenter(F:Double);
Begin
 ZoomFactor(F);
 MapChanged;
End;

Procedure LayerDlg(I:Integer);
Begin
 If LayerPropsDlg(I)Then Begin
  Dirty:=True;
  LayersChanged;
 End;
End;

Procedure ExecCmd(Cmd:Integer);
Var
 Path:String;
 X1,Y1,X2,Y2:Double;
 Sel,I:Integer;
 S:String;
 P:PLineList;
 N:Integer;
Begin
 If ModalDepth>0 Then Exit;
 If Busy and Not(Cmd in[cmHelp,cmHelpUse,cmAbout,cmProcStop,cmQuit])Then Begin
  SetMsg('Lecture en cours : patienter...');
  Beep;
  Exit;
 End;
 If(Cmd=cmQuit)and Busy Then Exit;
 If Not IsEnabled(Cmd)Then Exit;
 Idle;
 Case Cmd of
  cmNew:Begin
   If ConfirmDiscard Then Begin
    ClearProject;
    MeasN:=0;
    HistN:=0;HistPos:=0;
    ZoomWorld;
    SetTitle;
    LayersChanged;
    SetMsg('Nouveau projet');
   End;
  End;
  cmOpen:Begin
   Path:=ProjFile;
   If Path='' Then Path:=JoinPath(LastDir,'');
   If FileDlg('Ouvrir un projet (.qgs)','.qgs',False,Path)Then OpenProjectFile(Path);
  End;
  cmSamples:SamplesDlg;
  cmRecent:Begin
   NewLines(P,N);
   For I:=1 to NRecent do AddLine(P,N,Recent[I]);
   Sel:=1;
   If SmallPickL('Projets r'#130'cents',P,N,Sel)Then Path:=Recent[Sel] Else Path:='';
   FreeLines(P,N);
   If Path<>'' Then OpenProjectFile(Path);
  End;
  cmSave:DoSave;
  cmSaveAs:DoSaveAs;
  cmExportImage:DoExportImage;
  cmExportDXF:DoExportDXF;
  cmProjProps:Begin
   S:=ProjTitle;
   If InputBox('Propri'#130't'#130's du projet','Titre du projet (SCR : '+ProjCRS+', '+
     IntStr(NLay)+' couche(s))',S,60)Then Begin
    ProjTitle:=S;
    Dirty:=True;
    SetTitle;
   End;
  End;
  cmQuit:If ConfirmDiscard Then Begin
   Quitting:=True;
   WinPostMsg(Client,WM_QUIT,0,0);
  End;

  cmSelAll:Begin
   For I:=1 to Lay^[ActiveLay].NF do Lay^[ActiveLay].Feats^[I]^.Sel:=True;
   MapChanged;
   SelectionMsg;
  End;
  cmDeselect:Begin
   ClearSelection;
   MapChanged;
   SelectionMsg;
  End;
  cmSelInvert:Begin
   InvertSelection(Lay^[ActiveLay]);
   MapChanged;
   SelectionMsg;
  End;
  cmSelExpr:DoSelectExpr;

  cmToolPan:SetTool(tlPan);
  cmToolZoomIn:SetTool(tlZoomIn);
  cmToolZoomOut:SetTool(tlZoomOut);
  cmToolIdentify:SetTool(tlIdentify);
  cmToolSelect:SetTool(tlSelect);
  cmToolMeasure:SetTool(tlMeasure);
  cmZoomInC:ZoomCenter(0.5);
  cmZoomOutC:ZoomCenter(2);
  cmZoomAll:Begin
   ZoomAll;
   MapChanged;
  End;
  cmZoomLayer:Begin
   ZoomLayerIdx(ActiveLay);
   MapChanged;
  End;
  cmZoomSel:Begin
   If SelectionExtent(X1,Y1,X2,Y2)Then Begin
    ZoomToExtent(X1,Y1,X2,Y2);
    MapChanged;
   End
    Else SetMsg('Aucune entit'#130' s'#130'lectionn'#130'e');
  End;
  cmZoomPrev:Begin
   InHistMove:=True;
   ApplyHist(HistPos-1);
   InHistMove:=False;
   MapChanged;
  End;
  cmZoomNext:Begin
   InHistMove:=True;
   ApplyHist(HistPos+1);
   InHistMove:=False;
   MapChanged;
  End;
  cmAttrTable:Begin
   If LayerIsVector Then Begin
    If AttrTable(ActiveLay)and SelectionExtent(X1,Y1,X2,Y2)Then ZoomToExtent(X1,Y1,X2,Y2);
    MapChanged;
    SelectionMsg;
   End
    Else MsgBox('Table d''attributs',
      'S'#130'lectionner une couche vecteur dans le panneau des couches.');
  End;
  cmLabels:Begin
   ShowLabels:=Not ShowLabels;
   MapChanged;
  End;
  cmGrid:Begin
   ShowGrid:=Not ShowGrid;
   MapChanged;
  End;
  cmPanel:Begin
   ShowPanel:=Not ShowPanel;
   Layout;
   FrontOk:=False;
   WinInvalidateRect(Client,0,0);
   LayersChanged;
  End;
  cmRefresh:Begin
   WinInvalidateRect(Client,0,0);
   LayersChanged;
  End;

  cmAddVector:Begin
   Path:=JoinPath(LastDir,'');
   If FileDlg('Ajouter une couche vecteur','.gjs;.geojson;.json;.shp;.csv;.txt',
     False,Path)Then AddFile(Path);
  End;
  cmAddCSV:Begin
   Path:=JoinPath(LastDir,'');
   If FileDlg('Ajouter un texte d'#130'limit'#130,'.csv;.txt;.tsv',False,
     Path)Then AddFile(Path);
  End;
  cmAddRaster:Begin
   Path:=JoinPath(LastDir,'');
   If FileDlg('Ajouter une couche raster (grille ASCII)','.asc',False,
     Path)Then AddFile(Path);
  End;
  cmRemoveLayer:Begin
   If AskYesNo('Supprimer la couche','Retirer la couche '+Lay^[ActiveLay].Name+' du projet ?')Then Begin
    RemoveLayerAt(ActiveLay);
    If ActiveLay>NLay Then ActiveLay:=NLay;
    Dirty:=True;
    LayersChanged;
   End;
  End;
  cmLayerUp:MoveLayer(-1);
  cmLayerDown:MoveLayer(1);
  cmLayerVis:Begin
   Lay^[ActiveLay].Visible:=Not Lay^[ActiveLay].Visible;
   Dirty:=True;
   LayersChanged;
  End;
  cmLayerFill:Begin
   Lay^[ActiveLay].Fill:=Not Lay^[ActiveLay].Fill;
   Dirty:=True;
   LayersChanged;
  End;
  cmLayerColor:Begin
   ChooseColor(Lay^[ActiveLay].Color,'Couleur de la couche - '+Lay^[ActiveLay].Name);
   Dirty:=True;
   LayersChanged;
  End;
  cmLayerProps:LayerDlg(ActiveLay);
  cmSaveLayer:Begin
   S:=Sanitize(Lay^[ActiveLay].Name);
   If Length(S)>8 Then S:=Copy(S,1,8);
   If S='' Then S:='COUCHE';
   Path:=JoinPath(OutDir,StrUp(S)+'.GJS');
   If FileDlg('Enregistrer la couche en GeoJSON','.gjs;.geojson;.json',True,
     Path)Then Begin
    If(ExtOf(Path)<>'.geojson')and(ExtOf(Path)<>'.json')and(ExtOf(Path)<>'.gjs')Then Path:=Path+
      '.GJS';
    If WriteGeoJSON(Lay^[ActiveLay],Path,(CountSelected(Lay^[ActiveLay])>0)and
       AskYesNo('Enregistrer',
         'Enregistrer seulement les entit'#130's s'#130'lectionn'#130'es ?'))Then
     SetMsg('Couche enregistr'#130'e : '+Path)
    Else MsgErr('Erreur','Impossible d'''#130'crire '+Path);
   End;
  End;

  cmCrs4326:SetProjCrs(crs4326,'EPSG:4326');
  cmCrs3857:SetProjCrs(crs3857,'EPSG:3857');
  cmCrsLayer:SetProjCrs(Lay^[ActiveLay].CrsId,Lay^[ActiveLay].CRS);
  cmBackground:Begin
   ChooseColor(Background,'Couleur de fond de la carte');
   MapChanged;
  End;
  cmProfileInfo,cmCmdLine:DoCmdLineInfo;

  cmPlugins:Begin
   EnsureDirs;
   If QpRun('plugins',LogFile)=0 Then ViewFile('Gestionnaire d''extensions',LogFile)
   Else MsgErr('Erreur','Impossible d''obtenir la liste des extensions.');
  End;
  cmPython:DoPython;

  cmVecBuffer:ProcAlgo('native:buffer');
  cmVecCentroids:ProcAlgo('native:centroids');
  cmVecHull:ProcAlgo('native:convexhull');
  cmVecSimplify:ProcAlgo('native:simplifygeometries');
  cmVecReproject:ProcAlgo('native:reprojectlayer');
  cmVecClip:ProcAlgo('native:clip');
  cmVecDissolve:ProcAlgo('native:dissolve');
  cmVecBBox:ProcAlgo('native:boundingboxes');
  cmVecPolyLines:ProcAlgo('native:polygonstolines');
  cmVecExtent:ProcAlgo('native:layerextent');
  cmRasSlope:ProcAlgo('gdal:slope');
  cmRasAspect:ProcAlgo('gdal:aspect');
  cmRasHillshade:ProcAlgo('gdal:hillshade');
  cmRasContour:ProcAlgo('gdal:contour');
  cmRasFill:ProcAlgo('gdal:fillnodata');
  cmRasCalc:ProcAlgo('gdal:rastercalculator');
  cmRasPolygonize:ProcAlgo('gdal:polygonize');

  cmToolbox:Toolbox;
  cmProcLast:Begin
   If LastAlgo='' Then MsgBox('Traitement',
     'Aucun algorithme n''a encore '#130't'#130' ex'#130'cut'#130'.')
                  Else ProcAlgo(LastAlgo);
  End;
  cmProcStop:Begin
   If ProcPid<>0 Then StopProc Else SetMsg('Aucun traitement en cours');
  End;
  cmProcHistory:Begin
   If FileExist(HistoryFile)Then ViewFile('Historique de traitement',HistoryFile)
   Else MsgBox('Traitement','L''historique est vide.');
  End;
  cmProcLog:Begin
   If(LastLog<>'')and FileExist(LastLog)Then
     ViewFile('Journal du dernier algorithme',LastLog)
   Else MsgBox('Traitement','Aucun journal disponible.');
  End;

  cmHelp:ShowLines('Aide - ligne de commande',False);
  cmHelpUse:ShowLines('Utilisation de Cartographium',True);
  cmAbout:DoAbout;
  cmUpdate:MsgBox('Mise '#133' jour',
    'Aucune mise '#133' jour disponible : la v'#130'rification n''est pas possible hors ligne.');

  cmCtxZoom:ExecCmd(cmZoomLayer);
  cmCtxTable:ExecCmd(cmAttrTable);
  cmCtxProps:ExecCmd(cmLayerProps);
  cmCtxUp:ExecCmd(cmLayerUp);
  cmCtxDown:ExecCmd(cmLayerDown);
  cmCtxColor:ExecCmd(cmLayerColor);
  cmCtxRemove:ExecCmd(cmRemoveLayer);
 End;
 InvalTools;
 InvalPanel;
 InvalStatus;
End;

{ ------------------------------------------------------------------ }
{ Menus                                                               }
{ ------------------------------------------------------------------ }

Procedure MB(V:LongInt);
Begin
 MenuT[MenuLen]:=V and 255;
 Inc(MenuLen);
End;

Procedure MW(V:LongInt);
Begin
 MB(V and 255);MB((V shr 8)and 255);
End;

Function MSubBegin:LongInt;
Begin
 MSubBegin:=MenuLen;
 MW(0);MW(0);MW(0);
End;

Procedure MSubEnd(H,Count:LongInt);
Begin
 MenuT[H]:=(MenuLen-H)and 255;MenuT[H+1]:=((MenuLen-H)shr 8)and 255;
 MenuT[H+4]:=Count and 255;MenuT[H+5]:=0;
End;

Procedure MAdd(Style,Id:LongInt;S:String);
Var
 K:LongInt;
Begin
 MW(Style);MW(0);MW(Id);
 If(Style and MIS_SEPARATOR)=0 Then Begin
  For K:=1 to Length(S)do MB(Ord(S[K]));
  MB(0);
 End;
End;

Var
 MCnt:LongInt;

Procedure MI(Id:LongInt;S,Key:String);
Begin
 If Key<>'' Then S:=S+Chr(9)+Key;
 MAdd(MIS_TEXT,Id,S);
 Inc(MCnt);
End;

Procedure MSep;
Begin
 MAdd(MIS_SEPARATOR,0,'');
 Inc(MCnt);
End;

Procedure ReadCustom;
Var
 T:Text;
 S,K,V:String;
 P,I,J:Integer;
Const
 Names='projet|edition|vue|couche|r'#130'glages|extensions|vecteur|raster|traitement|aide|';
Begin
 For I:=0 to 9 do Hidden[I]:=False;
 If OptNoCustom Then Exit;
 S:=JoinPath(ProfileDir,'CUSTOM.INI');
 If Not FileExist(S)Then Exit;
 Assign(T,S);
 {$I-}Reset(T);{$I+}
 If IOResult<>0 Then Exit;
 While Not Eof(T)do Begin
  {$I-}ReadLn(T,S);{$I+}
  If IOResult<>0 Then S:='';
  P:=Pos('=',S);
  If P>1 Then Begin
   K:=StrLow(Trim(Copy(S,1,P-1)));
   V:=StrLow(Trim(Copy(S,P+1,255)));
   If(K='hidemenu')and(V<>'')Then Begin
    P:=Pos(V+'|',Names);
    If P>0 Then Begin
     I:=0;
     For J:=1 to P-1 do If Names[J]='|' Then Inc(I);
     If(I>0)and(I<9)Then Hidden[I]:=True;
    End;
   End;
  End;
 End;
 Close(T);
End;

Procedure BuildMenu;
Var
 H0,H1,NTop:LongInt;
Begin
 ReadCustom;
 MenuLen:=0;NTop:=0;
 H0:=MSubBegin;
 MAdd(MIS_TEXT or MIS_SUBMENU,1000,'~Projet');Inc(NTop);
 H1:=MSubBegin;MCnt:=0;
 MI(cmNew,'~Nouveau','Ctrl+N');
 MI(cmOpen,'~Ouvrir...','Ctrl+O');
 MI(cmSamples,'~Cartes d''exemple...','');
 MI(cmRecent,'Projets ~r'#130'cents...','');
 MSep;
 MI(cmSave,'~Enregistrer','Ctrl+S');
 MI(cmSaveAs,'Enregistrer ~sous...','');
 MSep;
 MI(cmExportImage,'Exporter la carte en ~image...','');
 MI(cmExportDXF,'Exporter en ~DXF...','');
 MSep;
 MI(cmProjProps,'~Propri'#130't'#130's du projet...','');
 MSep;
 MI(cmQuit,'~Quitter','Ctrl+Q');
 MSubEnd(H1,MCnt);
 If Not Hidden[1]Then Begin
  MAdd(MIS_TEXT or MIS_SUBMENU,1001,#144'~dition');Inc(NTop);
  H1:=MSubBegin;MCnt:=0;
  MI(cmSelAll,'~S'#130'lectionner tout','Ctrl+A');
  MI(cmDeselect,'~D'#130's'#130'lectionner tout','Ctrl+D');
  MI(cmSelInvert,'~Inverser la s'#130'lection','');
  MSep;
  MI(cmSelExpr,'S'#130'lectionner par ~expression...','');
  MSubEnd(H1,MCnt);
 End;
 If Not Hidden[2]Then Begin
  MAdd(MIS_TEXT or MIS_SUBMENU,1002,'~Vue');Inc(NTop);
  H1:=MSubBegin;MCnt:=0;
  MI(cmToolPan,'~D'#130'placer la carte','');
  MI(cmToolZoomIn,'Zoom ~avant','');
  MI(cmToolZoomOut,'Zoom a~rri'#138're','');
  MI(cmToolIdentify,'~Identifier les entit'#130's','');
  MI(cmToolSelect,'~S'#130'lectionner les entit'#130's','');
  MI(cmToolMeasure,'~Mesurer une distance','');
  MSep;
  MI(cmZoomAll,'~Zoom sur tout','Origine');
  MI(cmZoomLayer,'Zoom sur la ~couche','');
  MI(cmZoomSel,'Zoom sur la s'#130'~lection','');
  MI(cmZoomPrev,'Zoom ~pr'#130'c'#130'dent','');
  MI(cmZoomNext,'Zoom suiva~nt','');
  MSep;
  MI(cmAttrTable,'~Table d''attributs','F6');
  MI(cmLabels,#144'~tiquettes','');
  MI(cmGrid,'~Grille','');
  MI(cmPanel,'Panneau des c~ouches','');
  MSep;
  MI(cmRefresh,'Ra~fra'#140'chir','F5');
  MSubEnd(H1,MCnt);
 End;
 If Not Hidden[3]Then Begin
  MAdd(MIS_TEXT or MIS_SUBMENU,1003,'~Couche');Inc(NTop);
  H1:=MSubBegin;MCnt:=0;
  MI(cmAddVector,'Ajouter une couche ~vecteur...','Ctrl+V');
  MI(cmAddCSV,'Ajouter un ~texte d'#130'limit'#130'...','Ctrl+T');
  MI(cmAddRaster,'Ajouter une couche ~raster...','Ctrl+R');
  MSep;
  MI(cmRemoveLayer,'~Supprimer la couche','Suppr');
  MI(cmLayerUp,'~Monter la couche','');
  MI(cmLayerDown,'~Descendre la couche','');
  MI(cmLayerVis,'Couche visi~ble','');
  MI(cmLayerFill,'Remplir les ~polygones','');
  MI(cmLayerColor,'Changer la ~couleur...','');
  MSep;
  MI(cmSaveLayer,'~Enregistrer en GeoJSON...','');
  MI(cmLayerProps,'Pr~opri'#130't'#130's de la couche...','');
  MSubEnd(H1,MCnt);
 End;
 If Not Hidden[4]Then Begin
  MAdd(MIS_TEXT or MIS_SUBMENU,1004,'~R'#130'glages');Inc(NTop);
  H1:=MSubBegin;MCnt:=0;
  MI(cmCrs4326,'SCR du projet : EPSG:~4326','');
  MI(cmCrs3857,'SCR du projet : EPSG:~3857','');
  MI(cmCrsLayer,'SCR de la couche ~active','');
  MSep;
  MI(cmBackground,'Couleur de ~fond...','');
  MI(cmProfileInfo,'~Profil utilisateur...','');
  MI(cmCmdLine,'~Options de lancement...','');
  MSubEnd(H1,MCnt);
 End;
 If Not Hidden[5]Then Begin
  MAdd(MIS_TEXT or MIS_SUBMENU,1005,'E~xtensions');Inc(NTop);
  H1:=MSubBegin;MCnt:=0;
  MI(cmPlugins,'~Gestionnaire d''extensions...','');
  MI(cmPython,'~Ex'#130'cuter un script Python...','');
  MSubEnd(H1,MCnt);
 End;
 If Not Hidden[6]Then Begin
  MAdd(MIS_TEXT or MIS_SUBMENU,1006,'Vec~teur');Inc(NTop);
  H1:=MSubBegin;MCnt:=0;
  MI(cmVecBuffer,'~Tampon...','');
  MI(cmVecCentroids,'~Centro'#139'des...','');
  MI(cmVecHull,'~Enveloppe convexe...','');
  MI(cmVecSimplify,'~Simplifier...','');
  MI(cmVecReproject,'~Reprojeter la couche...','');
  MI(cmVecClip,'~D'#130'couper...','');
  MI(cmVecDissolve,'D~issoudre...','');
  MI(cmVecBBox,'~Bo'#140'tes englobantes...','');
  MI(cmVecPolyLines,'~Polygones en lignes...','');
  MI(cmVecExtent,#144'te~ndue de la couche...','');
  MSubEnd(H1,MCnt);
 End;
 If Not Hidden[7]Then Begin
  MAdd(MIS_TEXT or MIS_SUBMENU,1007,'R~aster');Inc(NTop);
  H1:=MSubBegin;MCnt:=0;
  MI(cmAddRaster,'~Ajouter une couche raster...','');
  MSep;
  MI(cmRasSlope,'~Pente...','');
  MI(cmRasAspect,'~Exposition...','');
  MI(cmRasHillshade,'~Ombrage...','');
  MI(cmRasContour,'~Courbes de niveau...','');
  MI(cmRasFill,'Com~bler les vides...','');
  MI(cmRasCalc,'Ca~lculatrice raster...','');
  MI(cmRasPolygonize,'Pol~ygoniser...','');
  MSubEnd(H1,MCnt);
 End;
 If Not Hidden[8]Then Begin
  MAdd(MIS_TEXT or MIS_SUBMENU,1008,'Trait~ement');Inc(NTop);
  H1:=MSubBegin;MCnt:=0;
  MI(cmToolbox,'~Bo'#140'te '#133' outils...','F9');
  MI(cmProcLast,'~Relancer le dernier algorithme','');
  MI(cmProcStop,'~Arr'#136'ter le traitement en cours','');
  MSep;
  MI(cmProcHistory,'~Historique','');
  MI(cmProcLog,'~Journal du dernier algorithme','');
  MSubEnd(H1,MCnt);
 End;
 MAdd(MIS_TEXT or MIS_SUBMENU,1009,'Ai~de');Inc(NTop);
 H1:=MSubBegin;MCnt:=0;
 MI(cmHelpUse,'~Utilisation','F1');
 MI(cmHelp,'Aide de la ~ligne de commande','');
 MI(cmUpdate,'Rechercher une ~mise '#133' jour...','');
 MSep;
 MI(cmAbout,'~A propos de Cartographium...','');
 MSubEnd(H1,MCnt);
 MSubEnd(H0,NTop);
 MenuHw:=WinCreateMenu(Frame,LongInt(@MenuT));
End;

Procedure MSet(Id:LongInt;Chk,Dis:Boolean);
Var
 V:LongInt;
Begin
 V:=0;
 If Chk Then V:=V or MIA_CHECKED;
 If Dis Then V:=V or MIA_DISABLED;
 WinSendMsg(MenuHw,MM_SETITEMATTR,Id or(1 shl 16),(MIA_CHECKED or MIA_DISABLED)or(V shl 16));
End;

Procedure SyncMenu;
Var
 C:Integer;
 B:Boolean;
Begin
 If MenuHw=0 Then Exit;
 For C:=1 to 123 do Begin
  B:=Busy and Not(C in[cmHelp,cmHelpUse,cmAbout,cmQuit]);
  If C=cmProcStop Then MSet(C,False,ProcPid=0)
  Else MSet(C,IsChecked(C),B or Not IsEnabled(C));
 End;
End;

{ ------------------------------------------------------------------ }
{ Barre d'outils                                                      }
{ ------------------------------------------------------------------ }

Const
 NTools=16;
 ToolCmd:Array[1..NTools]of Byte=(cmNew,cmOpen,cmSave,cmToolPan,cmToolZoomIn,
   cmToolZoomOut,cmToolIdentify,cmToolSelect,cmToolMeasure,cmZoomAll,
   cmZoomLayer,cmZoomSel,cmZoomPrev,cmZoomNext,cmAttrTable,cmToolbox);

Function ToolX(I:Integer):LongInt;
Var
 X:LongInt;
Begin
 X:=4+(I-1)*26;
 If I>3 Then Inc(X,8);
 If I>9 Then Inc(X,8);
 If I>14 Then Inc(X,8);
 ToolX:=X;
End;

Function ToolHint(I:Integer):String;
Begin
 Case I of
  1:ToolHint:='Nouveau projet (Ctrl+N)';
  2:ToolHint:='Ouvrir un projet (Ctrl+O)';
  3:ToolHint:='Enregistrer le projet (Ctrl+S)';
  4:ToolHint:='D'#130'placer la carte';
  5:ToolHint:='Zoom avant';
  6:ToolHint:='Zoom arri'#138're';
  7:ToolHint:='Identifier les entit'#130's';
  8:ToolHint:='S'#130'lectionner les entit'#130's';
  9:ToolHint:='Mesurer une distance';
  10:ToolHint:='Zoom sur tout (Origine)';
  11:ToolHint:='Zoom sur la couche active';
  12:ToolHint:='Zoom sur la s'#130'lection';
  13:ToolHint:='Zoom pr'#130'c'#130'dent';
  14:ToolHint:='Zoom suivant';
  15:ToolHint:='Table d''attributs (F6)';
  16:ToolHint:='Bo'#140'te '#133' outils de traitement (F9)';
  Else ToolHint:='';
 End;
End;

Function ToolAt(X,Y:LongInt):Integer;
Var
 I:Integer;
Begin
 ToolAt:=0;
 If(Y<3)or(Y>=27)Then Exit;
 For I:=1 to NTools do
  If(X>=ToolX(I))and(X<ToolX(I)+24)Then ToolAt:=I;
End;

Var
 IcDis:Boolean;

Function IC(C:LongInt):LongInt;
Begin
 If IcDis Then Begin
  If C=ClrWhite Then IC:=ClrFace Else IC:=ClrShadow;
 End
  Else IC:=C;
End;

Procedure Circle(X,Y,R,C:LongInt);
Var
 K:Integer;
 A,PX,PY,NX,NY:LongInt;
Const
 Cs:Array[0..16]of Integer=(100,92,71,38,0,-38,-71,-92,-100,-92,-71,-38,0,38,71,92,100);
 Sn:Array[0..16]of Integer=(0,38,71,92,100,92,71,38,0,-38,-71,-92,-100,-92,-71,-38,0);
Begin
 PX:=X+(R*Cs[0])div 100;PY:=Y+(R*Sn[0])div 100;
 For K:=1 to 16 do Begin
  NX:=X+(R*Cs[K])div 100;NY:=Y+(R*Sn[K])div 100;
  Lin(PX,PY,NX,NY,C);
  PX:=NX;PY:=NY;
 End;
End;

Procedure Dotted(X1,Y1,X2,Y2,C:LongInt);
Var
 K:LongInt;
Begin
 K:=X1;
 While K<=X2 do Begin
  Lin(K,Y1,MinI(K+1,X2),Y1,C);Lin(K,Y2,MinI(K+1,X2),Y2,C);
  Inc(K,4);
 End;
 K:=Y1;
 While K<=Y2 do Begin
  Lin(X1,K,X1,MinI(K+1,Y2),C);Lin(X2,K,X2,MinI(K+1,Y2),C);
  Inc(K,4);
 End;
End;

Procedure Magnifier(X,Y:LongInt);
Begin
 Circle(X+6,Y+6,5,IC(ClrBlack));
 Bar(X+3,Y+3,X+10,Y+10,IC($E0F0FF));
 Circle(X+6,Y+6,5,IC(ClrBlack));
 Lin(X+10,Y+10,X+15,Y+15,IC($804000));
 Lin(X+11,Y+10,X+15,Y+14,IC($804000));
 Lin(X+10,Y+11,X+14,Y+15,IC($804000));
End;

Procedure DrawIcon(N,X,Y:LongInt);
Var
 K:LongInt;
Begin
 Case N of
  1:Begin
   Bar(X+3,Y+1,X+13,Y+16,IC(ClrWhite));
   Rect(X+3,Y+1,X+12,Y+15,IC(ClrBlack));
   Lin(X+9,Y+1,X+12,Y+4,IC(ClrBlack));
   Lin(X+9,Y+1,X+9,Y+4,IC(ClrBlack));Lin(X+9,Y+4,X+12,Y+4,IC(ClrBlack));
  End;
  2:Begin
   Bar(X+1,Y+4,X+7,Y+6,IC($E0C000));
   Bar(X+1,Y+6,X+15,Y+14,IC($F0D040));
   Rect(X+1,Y+5,X+14,Y+13,IC($806000));
  End;
  3:Begin
   Bar(X+1,Y+1,X+15,Y+15,IC($000080));
   Bar(X+4,Y+1,X+12,Y+6,IC(ClrWhite));
   Bar(X+4,Y+9,X+12,Y+15,IC($C0C0C0));
   Bar(X+9,Y+2,X+11,Y+5,IC($000080));
  End;
  4:Begin
   Lin(X+8,Y+1,X+8,Y+15,IC(ClrBlack));Lin(X+1,Y+8,X+15,Y+8,IC(ClrBlack));
   Lin(X+8,Y+1,X+5,Y+4,IC(ClrBlack));Lin(X+8,Y+1,X+11,Y+4,IC(ClrBlack));
   Lin(X+8,Y+15,X+5,Y+12,IC(ClrBlack));Lin(X+8,Y+15,X+11,Y+12,IC(ClrBlack));
   Lin(X+1,Y+8,X+4,Y+5,IC(ClrBlack));Lin(X+1,Y+8,X+4,Y+11,IC(ClrBlack));
   Lin(X+15,Y+8,X+12,Y+5,IC(ClrBlack));Lin(X+15,Y+8,X+12,Y+11,IC(ClrBlack));
  End;
  5,6:Begin
   Magnifier(X,Y);
   Lin(X+4,Y+6,X+8,Y+6,IC(ClrBlack));
   If N=5 Then Lin(X+6,Y+4,X+6,Y+8,IC(ClrBlack));
  End;
  7:Begin
   Bar(X+3,Y+3,X+14,Y+14,IC($2060E0));
   Circle(X+8,Y+8,6,IC($2060E0));
   Circle(X+8,Y+8,7,IC($000080));
   Bar(X+7,Y+4,X+9,Y+6,IC(ClrWhite));
   Bar(X+7,Y+7,X+9,Y+13,IC(ClrWhite));
  End;
  8:Begin
   Dotted(X+1,Y+1,X+12,Y+10,IC(ClrBlack));
   Lin(X+7,Y+6,X+7,Y+15,IC(ClrBlack));
   Lin(X+7,Y+6,X+14,Y+13,IC(ClrBlack));
   Lin(X+7,Y+15,X+10,Y+12,IC(ClrBlack));
   Lin(X+10,Y+12,X+14,Y+13,IC(ClrBlack));
  End;
  9:Begin
   Bar(X+1,Y+5,X+16,Y+11,IC($F0E060));
   Rect(X+1,Y+5,X+15,Y+10,IC(ClrBlack));
   K:=3;
   While K<15 do Begin
    If(K and 3)=3 Then Lin(X+K,Y+5,X+K,Y+8,IC(ClrBlack)) Else Lin(X+K,Y+5,X+K,Y+7,IC(ClrBlack));
    Inc(K,2);
   End;
  End;
  10:Begin
   Bar(X+3,Y+3,X+14,Y+14,IC($40A0FF));
   Circle(X+8,Y+8,6,IC($40A0FF));
   Circle(X+8,Y+8,7,IC($004080));
   Lin(X+1,Y+8,X+15,Y+8,IC($004080));
   Lin(X+8,Y+1,X+8,Y+15,IC($004080));
   Lin(X+4,Y+3,X+4,Y+13,IC($004080));Lin(X+12,Y+3,X+12,Y+13,IC($004080));
   Bar(X+5,Y+5,X+8,Y+8,IC($30A030));
  End;
  11:Begin
   Bar(X+1,Y+1,X+11,Y+11,IC($A0E0A0));
   Rect(X+1,Y+1,X+10,Y+10,IC($006000));
   Magnifier(X+2,Y+2);
  End;
  12:Begin
   Bar(X+1,Y+1,X+11,Y+11,IC($FFFF80));
   Dotted(X+1,Y+1,X+10,Y+10,IC(ClrRed));
   Magnifier(X+2,Y+2);
  End;
  13,14:Begin
   If N=13 Then Begin
    For K:=0 to 6 do Lin(X+2+K,Y+8-K,X+2+K,Y+8+K,IC($008000));
    Bar(X+9,Y+6,X+15,Y+11,IC($008000));
   End
    Else Begin
    For K:=0 to 6 do Lin(X+14-K,Y+8-K,X+14-K,Y+8+K,IC($008000));
    Bar(X+2,Y+6,X+8,Y+11,IC($008000));
   End;
  End;
  15:Begin
   Bar(X+1,Y+2,X+16,Y+15,IC(ClrWhite));
   Bar(X+1,Y+2,X+16,Y+5,IC($000080));
   Rect(X+1,Y+2,X+15,Y+14,IC(ClrBlack));
   For K:=1 to 3 do Lin(X+1,Y+5+K*3,X+15,Y+5+K*3,IC(ClrShadow));
   Lin(X+6,Y+5,X+6,Y+14,IC(ClrShadow));Lin(X+11,Y+5,X+11,Y+14,IC(ClrShadow));
  End;
  16:Begin
   Circle(X+8,Y+8,6,IC(ClrBlack));
   Circle(X+8,Y+8,2,IC(ClrBlack));
   For K:=0 to 3 do Begin
    Bar(X+7,Y+0,X+10,Y+3,IC(ClrBlack));
    Bar(X+7,Y+14,X+10,Y+17,IC(ClrBlack));
    Bar(X+0,Y+7,X+3,Y+10,IC(ClrBlack));
    Bar(X+14,Y+7,X+17,Y+10,IC(ClrBlack));
   End;
   Bar(X+3,Y+3,X+5,Y+5,IC(ClrBlack));Bar(X+12,Y+12,X+14,Y+14,IC(ClrBlack));
   Bar(X+12,Y+3,X+14,Y+5,IC(ClrBlack));Bar(X+3,Y+12,X+5,Y+14,IC(ClrBlack));
  End;
 End;
End;

Procedure PaintToolbar;
Var
 I,X:LongInt;
 Down,En:Boolean;
Begin
 Bar(0,0,CliW,ToolH,ClrFace);
 Lin(0,ToolH-1,CliW,ToolH-1,ClrShadow);
 For I:=1 to NTools do Begin
  X:=ToolX(I);
  Down:=IsChecked(ToolCmd[I])or(ToolDown=I);
  En:=IsEnabled(ToolCmd[I])and Not Busy;
  If Down Then Bar(X+1,4,X+23,26,$E0E0E0);
  If Down Then Bevel(X,3,X+23,26,False) Else
  If ToolHot=I Then Bevel(X,3,X+23,26,True);
  IcDis:=Not En;
  If Down Then DrawIcon(I,X+5,7) Else DrawIcon(I,X+4,6);
  IcDis:=False;
 End;
 X:=ToolX(NTools)+34;
 If ProcPid<>0 Then Txt(X,7,Fit('Traitement : '+ProcId,CliW-X-6),ClrRed);
End;

{ ------------------------------------------------------------------ }
{ Panneau des couches                                                 }
{ ------------------------------------------------------------------ }

Function PanelRows:LongInt;
Begin
 PanelRows:=(CliH-StatH-ToolH-28)div RowH;
End;

{ rang du panneau sous le point (0 : rien) ; OnCheck : sur la case }
Function PanelHit(X,Y:LongInt;Var OnCheck:Boolean):Integer;
Var
 R:LongInt;
Begin
 PanelHit:=0;
 OnCheck:=False;
 If Not ShowPanel or LayLocked or(X>=PanelW)or(Y<ToolH+24)Then Exit;
 R:=(Y-ToolH-24)div RowH+1;
 If(R>=1)and(R<=NLay)and(R<=PanelRows)Then Begin
  PanelHit:=R;
  OnCheck:=(X>=6)and(X<20);
 End;
End;

Procedure LayerSymbol(I,X,Y:LongInt);
Var
 C,K:LongInt;
Begin
 C:=VgaRGB(Lay^[I].Color);
 If Lay^[I].Kind=lkRaster Then Begin
  For K:=0 to 13 do Lin(X+K,Y,X+K,Y+11,(K*18)*$10101);
  Rect(X,Y,X+13,Y+11,ClrBlack);
 End
  Else
 Case Lay^[I].GType of
  gkPoint:Begin
   Bar(X+4,Y+3,X+10,Y+9,C);
   Rect(X+4,Y+3,X+9,Y+8,ClrBlack);
  End;
  gkLine:Begin
   Lin(X,Y+9,X+5,Y+3,C);Lin(X+5,Y+3,X+9,Y+8,C);Lin(X+9,Y+8,X+13,Y+2,C);
   Lin(X,Y+10,X+5,Y+4,C);Lin(X+5,Y+4,X+9,Y+9,C);Lin(X+9,Y+9,X+13,Y+3,C);
  End;
  Else Begin
   If Lay^[I].Fill Then Bar(X,Y,X+14,Y+12,C) Else Bar(X,Y,X+14,Y+12,ClrWhite);
   Rect(X,Y,X+13,Y+11,ClrBlack);
   If Not Lay^[I].Fill Then Rect(X+1,Y+1,X+12,Y+10,C);
  End;
 End;
End;

Procedure PaintPanel;
Var
 I,Y,R,B:LongInt;
 Fg:LongInt;
Begin
 If Not ShowPanel Then Exit;
 B:=CliH-StatH;
 Bar(0,ToolH,PanelW,B,ClrFace);
 Bar(3,ToolH+3,PanelW-3,ToolH+21,ClrNavy);
 Txt(7,ToolH+4,'Couches',ClrWhite);
 Bar(3,ToolH+21,PanelW-3,B-3,ClrWhite);
 Bevel(2,ToolH+2,PanelW-3,B-3,False);
 If LayLocked Then Begin
  Txt(8,ToolH+28,'Chargement...',ClrBlack);
  Exit;
 End;
 If NLay=0 Then Begin
  Txt(8,ToolH+28,'(aucune couche)',ClrShadow);
  Txt(8,ToolH+48,'Projet ->',ClrShadow);
  Txt(8,ToolH+64,'Cartes d''exemple',ClrShadow);
  Exit;
 End;
 R:=PanelRows;
 For I:=1 to NLay do Begin
  If I>R Then Begin
   Txt(8,ToolH+24+R*RowH,'+ '+IntStr(NLay-R)+' autre(s)',ClrShadow);
   Exit;
  End;
  Y:=ToolH+24+(I-1)*RowH;
  If I=ActiveLay Then Begin
   Bar(4,Y,PanelW-4,Y+RowH,ClrNavy);
   Fg:=ClrWhite;
  End
   Else Fg:=ClrBlack;
  { case a cocher }
  Bar(6,Y+3,18,Y+15,ClrWhite);
  Rect(6,Y+3,17,Y+14,ClrShadow);
  If Lay^[I].Visible Then Begin
   Lin(8,Y+8,10,Y+11,ClrBlack);Lin(10,Y+11,15,Y+5,ClrBlack);
   Lin(8,Y+9,10,Y+12,ClrBlack);Lin(10,Y+12,15,Y+6,ClrBlack);
  End;
  LayerSymbol(I,22,Y+3);
  Txt(40,Y+1,Fit(Lay^[I].Name,PanelW-46),Fg);
 End;
End;

{ ------------------------------------------------------------------ }
{ Barre d'etat                                                        }
{ ------------------------------------------------------------------ }

Function ScaleText:String;
Var
 D:Double;
Begin
 D:=ScaleDenom;
 If(D>0)and(D<2.0E9)Then ScaleText:='1:'+IntStr(Round(D)) Else ScaleText:='1:?';
End;

Procedure PaintStatus;
Var
 Y,X,W:LongInt;
 S:String;
Begin
 Y:=CliH-StatH;
 Bar(0,Y,CliW,CliH,ClrFace);
 Lin(0,Y,CliW,Y,ClrHi);
 Bar(4,Y+3,CliW-4,Y+19,ClrFace);
 Bevel(3,Y+2,CliW-4,Y+19,False);
 Txt(7,Y+3,Fit(StatusMsg,CliW-14),ClrBlack);
 { coordonnees, echelle, SCR, rendu }
 W:=CliW-8;
 X:=4;
 Bevel(X-1,Y+21,X+218,Y+38,False);
 If MouseIn Then S:=CoordStr(LastMapX,LastMapY) Else S:='';
 Txt(X+3,Y+22,Fit(S,214),ClrBlack);
 X:=X+224;
 Bevel(X-1,Y+21,X+130,Y+38,False);
 Txt(X+3,Y+22,Fit(ScaleText,126),ClrBlack);
 X:=X+136;
 Bevel(X-1,Y+21,X+100,Y+38,False);
 Txt(X+3,Y+22,Fit(ProjCRS,96),ClrBlack);
 X:=X+106;
 If X<CliW-30 Then Begin
  Bevel(X-1,Y+21,CliW-5,Y+38,False);
  If LayLocked Then S:='Lecture...' Else
  If(WkState=1)and(WkJob=jkRender)Then S:='Rendu '+IntStr(WkProgress)+' %' Else
  If WkState=1 Then S:='Travail...' Else
  If ProcPid<>0 Then S:='Traitement...' Else
  If Dirty Then S:='Modifi'#130 Else S:='Pr'#136't';
  Txt(X+3,Y+22,Fit(S,CliW-X-10),ClrBlack);
 End;
End;

{ ------------------------------------------------------------------ }
{ Carte : image et dessins par-dessus                                 }
{ ------------------------------------------------------------------ }

Function MapPX(X:Double):LongInt;
Begin
 X:=MapToPxX(X);
 If X<-30000 Then X:=-30000;
 If X>30000 Then X:=30000;
 MapPX:=Round(X);
End;

Function MapPY(Y:Double):LongInt;
Begin
 Y:=MapToPxY(Y);
 If Y<-30000 Then Y:=-30000;
 If Y>30000 Then Y:=30000;
 MapPY:=Round(Y);
End;

Procedure CanLn(X1,Y1,X2,Y2,C:LongInt);
Begin
 If(MaxI(X1,X2)<0)or(MinI(X1,X2)>=CanW)or(MaxI(Y1,Y2)<0)or(MinI(Y1,Y2)>=CanH)Then Exit;
 If X1<-2000 Then X1:=-2000;If X2<-2000 Then X2:=-2000;
 If X1>CanW+2000 Then X1:=CanW+2000;If X2>CanW+2000 Then X2:=CanW+2000;
 If Y1<-2000 Then Y1:=-2000;If Y2<-2000 Then Y2:=-2000;
 If Y1>CanH+2000 Then Y1:=CanH+2000;If Y2>CanH+2000 Then Y2:=CanH+2000;
 Lin(CanL+X1,CanT+Y1,CanL+X2,CanT+Y2,C);
End;

Procedure PaintScaleBar;
Var
 Mpp,Target,Mag,Len:Double;
 Px,X0,Y0:LongInt;
 S:String;
Begin
 Mpp:=MetersPerPixel;
 If(Mpp<=0)or(Mpp>1E9)Then Exit;
 Target:=100*Mpp;
 Mag:=Exp(Ln(10)*Int(Ln(Target)/Ln(10)));
 If Target<Mag Then Mag:=Mag/10;
 If Target>=5*Mag Then Len:=5*Mag Else
 If Target>=2*Mag Then Len:=2*Mag Else Len:=Mag;
 If Len/Mpp>10000 Then Exit;
 Px:=Round(Len/Mpp);
 If Px<10 Then Exit;
 X0:=CanL+12;
 Y0:=CanT+CanH-12;
 If Px+80>CanW Then Exit;
 If Len>=1000 Then S:=NumStr(Len/1000)+' km' Else S:=NumStr(Len)+' m';
 Bar(X0-5,Y0-20,X0+MaxI(Px,Length(S)*8)+8,Y0+5,ClrWhite);
 Rect(X0-5,Y0-20,X0+MaxI(Px,Length(S)*8)+7,Y0+4,ClrShadow);
 Lin(X0,Y0,X0+Px,Y0,ClrBlack);
 Lin(X0,Y0-1,X0+Px,Y0-1,ClrBlack);
 Lin(X0,Y0-4,X0,Y0+2,ClrBlack);
 Lin(X0+Px,Y0-4,X0+Px,Y0+2,ClrBlack);
 Txt(X0,Y0-19,S,ClrBlack);
End;

Procedure PaintMeasure;
Var
 I,X,Y,PX,PY:LongInt;
Begin
 PX:=0;PY:=0;
 For I:=1 to MeasN do Begin
  X:=MapPX(MeasPts[I].X);
  Y:=MapPY(MeasPts[I].Y);
  If I>1 Then Begin
   CanLn(PX,PY,X,Y,ClrRed);
   CanLn(PX,PY+1,X,Y+1,ClrRed);
  End;
  If(X>=3)and(Y>=3)and(X<CanW-3)and(Y<CanH-3)Then Begin
   Bar(CanL+X-2,CanT+Y-2,CanL+X+3,CanT+Y+3,ClrRed);
   Rect(CanL+X-3,CanT+Y-3,CanL+X+3,CanT+Y+3,ClrBlack);
  End;
  PX:=X;PY:=Y;
 End;
End;

Var
 PlX1,PlY1,PlX2,PlY2:Array[1..MaxLbl]of LongInt;

Procedure PaintCanvas;
Var
 P:Array[0..7]of LongInt;
 W,H,DX,DY,C0,R0,I,X,Y,K,NPl:LongInt;
 S:String;
 Ok:Boolean;
Begin
 Bevel(CanL-2,CanT-2,CanL+CanW+1,CanT+CanH+1,False);
 If DragOn and(Tool=tlPan)Then Begin
  DX:=PanDX;DY:=PanDY;
 End
  Else Begin
  DX:=0;DY:=0;
 End;
 If Not FrontOk or(DX<>0)or(DY<>0)or(FrontCW<CanW)or(FrontH<CanH)Then
  Bar(CanL,CanT,CanL+CanW,CanT+CanH,VgaRGB(Background));
 If FrontOk and(FrontBuf<>Nil)Then Begin
  W:=MinI(FrontCW,CanW);
  H:=MinI(FrontH,CanH);
  InitBmi(FrontStride,FrontH);
  If DX>=0 Then C0:=0 Else C0:=-DX;
  If DY>=0 Then R0:=0 Else R0:=-DY;
  W:=W-Abs(DX);H:=H-Abs(DY);
  If(W>0)and(H>0)Then Begin
   P[0]:=CanL+C0+DX;
   P[1]:=CliH-CanT-(R0+DY+H);
   P[2]:=P[0]+W;
   P[3]:=P[1]+H;
   P[4]:=C0;
   P[5]:=FrontH-(R0+H);
   P[6]:=C0+W;
   P[7]:=P[5]+H;
   GpiDrawBits(PsH,LongInt(FrontBuf),LongInt(@Bmi),4,LongInt(@P),$CC,0);
  End;
  { etiquettes : une etiquette qui chevauche une etiquette deja posee
    (couche plus haute d'abord) n'est pas dessinee }
  If ShowLabels Then Begin
   NPl:=0;
   For I:=1 to FrontLblN do Begin
    X:=FrontLbl^[I].X+DX;Y:=FrontLbl^[I].Y+DY-4;
    S:=FrontLbl^[I].S;
    W:=Length(S)*8;
    Ok:=(X>=0)and(Y>=0)and(X+W<=CanW)and(Y+14<=CanH);
    K:=1;
    While Ok and(K<=NPl)do Begin
     If(X<PlX2[K])and(X+W>PlX1[K])and(Y<PlY2[K])and(Y+14>PlY1[K])Then Ok:=False;
     Inc(K);
    End;
    If Ok Then Begin
     Txt(CanL+X,CanT+Y,S,ClrBlack);
     Inc(NPl);
     PlX1[NPl]:=X-2;PlX2[NPl]:=X+W+2;PlY1[NPl]:=Y;PlY2[NPl]:=Y+15;
    End;
   End;
  End;
 End;
 If(MeasN>0)and Not(DragOn and(Tool=tlPan))Then PaintMeasure;
 If NLay>0 Then PaintScaleBar;
 If BandOn Then Begin
  Rect(CanL+MinI(DragX0,DragX1),CanT+MinI(DragY0,DragY1),CanL+MaxI(DragX0,DragX1),
    CanT+MaxI(DragY0,DragY1),ClrBlack);
  Rect(CanL+MinI(DragX0,DragX1)+1,CanT+MinI(DragY0,DragY1)+1,CanL+MaxI(DragX0,DragX1)-1,
    CanT+MaxI(DragY0,DragY1)-1,ClrWhite);
 End;
 If(NLay=0)and Not LayLocked Then Begin
  Txt(CanL+CanW div 2-180,CanT+CanH div 2-24,'Aucune couche : Projet -> Cartes d''exemple,',ClrBlack);
  Txt(CanL+CanW div 2-180,CanT+CanH div 2-6,'Projet -> Ouvrir ou Couche -> Ajouter.',ClrBlack);
 End;
End;

Procedure PaintAll(H:LongInt);
Var
 Hps:LongInt;
 Rc:Array[0..3]of LongInt;
Begin
 Hps:=WinBeginPaint(H,0,0);
 If Hps=0 Then Exit;
 PsH:=Hps;
 PaintH:=CliH;
 GpiCreateLogColorTable(Hps,0,3,0,0,0);
 PaintToolbar;
 PaintPanel;
 If ShowPanel Then Bar(PanelW,ToolH,CanL-2,CliH-StatH,ClrFace) Else Bar(0,ToolH,CanL-2,CliH-StatH,ClrFace);
 Bar(CanL+CanW+2,ToolH,CliW,CliH-StatH,ClrFace);
 Bar(CanL-2,CliH-StatH-1,CliW,CliH-StatH,ClrFace);
 PaintCanvas;
 PaintStatus;
 WinEndPaint(Hps);
End;

{ ------------------------------------------------------------------ }
{ Souris                                                              }
{ ------------------------------------------------------------------ }

Procedure MeasureAdd(MX,MY:Double);
Var
 I:Integer;
 Tot:Double;
Begin
 If MeasN>=64 Then Exit;
 Inc(MeasN);
 MeasPts[MeasN].X:=MX;
 MeasPts[MeasN].Y:=MY;
 Tot:=0;
 For I:=2 to MeasN do Tot:=Tot+ProjDist(MeasPts[I-1],MeasPts[I]);
 If ProjCrsId=crsOther Then SetMsg('Distance : '+RealStr(Tot,3)+' unit'#130's')
 Else If Tot>=1000 Then SetMsg('Distance : '+RealStr(Tot/1000,3)+' km ('+
   RealStr(Tot,0)+' m) - '+IntStr(MeasN)+' point(s)')
 Else SetMsg('Distance : '+RealStr(Tot,2)+' m - '+IntStr(MeasN)+' point(s)');
 InvalCanvas;
End;

Procedure Identify(X,Y:LongInt);
Var
 MX,MY:Double;
 Idx:LongInt;
 L,K:Integer;
 WasSel:Boolean;
Begin
 MX:=PxToMapX(X);
 MY:=PxToMapY(Y);
 If ActiveLay<1 Then SetMsg('Aucune couche active') Else
 If Lay^[ActiveLay].Kind=lkRaster Then IdentifyRaster(ActiveLay,MX,MY)
 Else Begin
  L:=ActiveLay;
  Idx:=FeatureAt(Lay^[L],X,Y,5);
  K:=0;
  While(Idx=0)and(K<NLay)do Begin
   Inc(K);
   If(K<>ActiveLay)and Lay^[K].Visible and(Lay^[K].Kind=lkVector)Then Begin
    Idx:=FeatureAt(Lay^[K],X,Y,5);
    If Idx>0 Then L:=K;
   End;
  End;
  If Idx>0 Then Begin
   WasSel:=Lay^[L].Feats^[Idx]^.Sel;
   Lay^[L].Feats^[Idx]^.Sel:=True;
   { rendu de l'entite en surbrillance avant la boite }
   RequestRender;
   While WkState=1 do DosSleep(5);
   If WkState=2 Then Begin
    WkState:=0;
    If WkOk Then Begin
     OffBuf:=FrontBuf;FrontBuf:=BackBuf;BackBuf:=OffBuf;OffBuf:=Nil;
     LblOut:=FrontLbl;FrontLbl:=BackLbl;BackLbl:=LblOut;LblOut:=Nil;
     FrontLblN:=LblN;FrontCW:=CanW;FrontH:=CanH;FrontStride:=Stride;FrontOk:=True;
    End;
   End;
   WinInvalidateRect(Client,0,0);
   WinUpdateWindow(Client);
   { la boite laisse voir l'entite }
   If CanL+X<CliW div 2 Then DlgPlace:=1 Else DlgPlace:=2;
   IdentifyFeature(L,Idx);
   Lay^[L].Feats^[Idx]^.Sel:=WasSel;
   MapChanged;
  End
   Else SetMsg('Aucune entit'#130' '#133' cet endroit');
 End;
End;

Procedure CanvasDown(X,Y,Btn:LongInt);
Var
 MX,MY:Double;
Begin
 If Busy Then Begin
  SetMsg('Lecture en cours : patienter...');
  Exit;
 End;
 Idle;
 MX:=PxToMapX(X);
 MY:=PxToMapY(Y);
 If Btn=2 Then Begin
  If Tool=tlMeasure Then Begin
   MeasN:=0;
   InvalCanvas;
   SetMsg('Mesure r'#130'initialis'#130'e');
  End;
  Exit;
 End;
 Case Tool of
  tlPan:Begin
   DragOn:=True;
   DragX0:=X;DragY0:=Y;DragX1:=X;DragY1:=Y;
   PanDX:=0;PanDY:=0;
   WinSetCapture(HWND_DESKTOP,Client);
  End;
  tlZoomIn,tlSelect:Begin
   DragOn:=True;
   DragX0:=X;DragY0:=Y;DragX1:=X;DragY1:=Y;
   BandOn:=True;
   WinSetCapture(HWND_DESKTOP,Client);
  End;
  tlZoomOut:Begin
   SetView(MX,MY,UPP*2);
   MapChanged;
  End;
  tlMeasure:MeasureAdd(MX,MY);
  tlIdentify:Identify(X,Y);
 End;
End;

Procedure CanvasUp(X,Y:LongInt);
Var
 DX,DY:LongInt;
 Idx:LongInt;
Begin
 If Not DragOn Then Exit;
 DragOn:=False;
 WinSetCapture(HWND_DESKTOP,0);
 If BandOn Then Begin
  BandOn:=False;
  InvalCanvas;
 End;
 X:=MaxI(0,MinI(X,CanW-1));
 Y:=MaxI(0,MinI(Y,CanH-1));
 DX:=X-DragX0;
 DY:=Y-DragY0;
 Case Tool of
  tlPan:Begin
   If(Abs(DX)>1)or(Abs(DY)>1)Then Begin
    Idle;
    ShiftFront(DX,DY);
    PanBy(-DX,-DY);
    MapChanged;
   End;
   PanDX:=0;PanDY:=0;
  End;
  tlZoomIn:Begin
   If(Abs(DX)<4)and(Abs(DY)<4)Then SetView(PxToMapX(X),PxToMapY(Y),UPP/2)
   Else ZoomToExtent(PxToMapX(DragX0),PxToMapY(DragY0),PxToMapX(X),PxToMapY(Y));
   MapChanged;
  End;
  tlSelect:Begin
   If ActiveLay<1 Then Exit;
   If Lay^[ActiveLay].Kind<>lkVector Then Begin
    SetMsg('La couche active n''est pas une couche vecteur');
    Exit;
   End;
   Idle;
   ClearSelection;
   If(Abs(DX)<4)and(Abs(DY)<4)Then Begin
    Idx:=FeatureAt(Lay^[ActiveLay],X,Y,5);
    If Idx>0 Then Lay^[ActiveLay].Feats^[Idx]^.Sel:=True;
   End
    Else SelectInRect(Lay^[ActiveLay],DragX0,DragY0,X,Y,False);
   MapChanged;
   SelectionMsg;
  End;
 End;
End;

Procedure CanvasMove(X,Y:LongInt);
Var
 OX1,OY1:LongInt;
Begin
 LastMapX:=PxToMapX(X);
 LastMapY:=PxToMapY(Y);
 MouseIn:=True;
 If DragOn Then Begin
  OX1:=DragX1;OY1:=DragY1;
  DragX1:=MaxI(0,MinI(X,CanW-1));
  DragY1:=MaxI(0,MinI(Y,CanH-1));
  If Tool=tlPan Then Begin
   PanDX:=X-DragX0;PanDY:=Y-DragY0;
   InvalCanvas;
  End
   Else If BandOn Then
   InvalTop(CanL+MinI(DragX0,MinI(OX1,DragX1))-1,CanT+MinI(DragY0,MinI(OY1,DragY1))-1,
     CanL+MaxI(DragX0,MaxI(OX1,DragX1))+2,CanT+MaxI(DragY0,MaxI(OY1,DragY1))+2);
 End;
 InvalTop(0,CliH-StatH+20,CliW,CliH);
End;

Procedure PanelDown(X,Y,Btn:LongInt;Dbl:Boolean);
Var
 I:Integer;
 OnCheck:Boolean;
 P:Array[0..1]of LongInt;
 H0:LongInt;
Begin
 If Busy Then Exit;
 I:=PanelHit(X,Y,OnCheck);
 If I<=0 Then Exit;
 Idle;
 If Btn=2 Then Begin
  ActiveLay:=I;
  InvalPanel;
  { menu contextuel de la couche }
  MenuLen:=0;MCnt:=0;
  H0:=MSubBegin;
  MI(cmCtxZoom,'~Zoom sur la couche','');
  If Lay^[I].Kind=lkVector Then MI(cmCtxTable,'~Table d''attributs','F6');
  MI(cmCtxProps,'~Propri'#130't'#130's...','');
  MSep;
  MI(cmCtxUp,'~Monter','');
  MI(cmCtxDown,'~Descendre','');
  MI(cmCtxColor,'Changer la ~couleur...','');
  MSep;
  MI(cmCtxRemove,'~Supprimer','Suppr');
  MSubEnd(H0,MCnt);
  If CtxMenu<>0 Then WinDestroyWindow(CtxMenu);
  CtxMenu:=WinCreateMenu(HWND_DESKTOP,LongInt(@MenuT));
  If CtxMenu<>0 Then WinPopupMenu(Client,Client,CtxMenu,X,CliH-1-Y,cmCtxZoom,0);
  Exit;
 End;
 If OnCheck Then Begin
  Lay^[I].Visible:=Not Lay^[I].Visible;
  Dirty:=True;
  LayersChanged;
 End
  Else
 Begin
  ActiveLay:=I;
  InvalPanel;
  InvalTools;
  If Dbl Then LayerDlg(I);
 End;
End;

{ ------------------------------------------------------------------ }
{ Clavier                                                             }
{ ------------------------------------------------------------------ }

Function HandleKey(Fl,Ch,Vk:LongInt):Boolean;
Var
 Step:Double;
 C:Char;
Begin
 HandleKey:=True;
 Step:=CanW*0.2;
 If(Fl and KC_VIRTUALKEY)<>0 Then Begin
  Case Vk of
   PVK_F1:Begin ExecCmd(cmHelpUse);Exit;End;
   PVK_F5:Begin ExecCmd(cmRefresh);Exit;End;
   PVK_F6:Begin ExecCmd(cmAttrTable);Exit;End;
   PVK_F9:Begin ExecCmd(cmToolbox);Exit;End;
   PVK_HOME:Begin ExecCmd(cmZoomAll);Exit;End;
   PVK_DELETE:Begin ExecCmd(cmRemoveLayer);Exit;End;
   PVK_ESC:Begin
    If ProcPid<>0 Then ExecCmd(cmProcStop) Else
    If MeasN>0 Then Begin
     MeasN:=0;
     InvalCanvas;
    End;
    Exit;
   End;
  End;
  If Busy or(ModalDepth>0)Then Exit;
  Case Vk of
   PVK_UP:Begin Idle;PanBy(0,-Step);MapChanged;End;
   PVK_DOWN:Begin Idle;PanBy(0,Step);MapChanged;End;
   PVK_LEFT:Begin Idle;PanBy(-Step,0);MapChanged;End;
   PVK_RIGHT:Begin Idle;PanBy(Step,0);MapChanged;End;
   PVK_PAGEUP:ExecCmd(cmZoomInC);
   PVK_PAGEDOWN:ExecCmd(cmZoomOutC);
   Else HandleKey:=False;
  End;
  Exit;
 End;
 If(Fl and KC_CHAR)=0 Then Begin
  HandleKey:=False;
  Exit;
 End;
 If(Fl and KC_CTRL)<>0 Then Begin
  If(Ch>=1)and(Ch<=26)Then Ch:=Ch+96;
  C:=UpCase(Chr(Ch and 255));
  Case C of
   'N':ExecCmd(cmNew);
   'O':ExecCmd(cmOpen);
   'S':ExecCmd(cmSave);
   'Q':ExecCmd(cmQuit);
   'A':ExecCmd(cmSelAll);
   'D':ExecCmd(cmDeselect);
   'V':ExecCmd(cmAddVector);
   'T':ExecCmd(cmAddCSV);
   'R':ExecCmd(cmAddRaster);
   Else HandleKey:=False;
  End;
  Exit;
 End;
 Case Chr(Ch and 255)of
  '+','=':ExecCmd(cmZoomInC);
  '-','_':ExecCmd(cmZoomOutC);
  Else HandleKey:=False;
 End;
End;

{ ------------------------------------------------------------------ }
{ Fenetre principale                                                  }
{ ------------------------------------------------------------------ }

Procedure TimerTick;
Var
 R:LongInt;
 J:LongInt;
Begin
 If WkState=2 Then Begin
  J:=WkJob;
  If(J=jkRender)or(ModalDepth=0)Then Begin
   WkState:=0;
   LayLocked:=False;
   If J<>jkRender Then WinSetPointer(HWND_DESKTOP,WinQuerySysPointer(HWND_DESKTOP,SPTR_ARROW,0));
   Case J of
    jkRender:Begin
     If WkOk Then Begin
      OffBuf:=FrontBuf;FrontBuf:=BackBuf;BackBuf:=OffBuf;OffBuf:=Nil;
      LblOut:=FrontLbl;FrontLbl:=BackLbl;BackLbl:=LblOut;LblOut:=Nil;
      FrontLblN:=LblN;
      FrontCW:=CanW;FrontH:=CanH;FrontStride:=Stride;
      FrontOk:=True;
      InvalCanvas;
     End;
     InvalStatus;
    End;
    jkProject:ProjectLoaded;
    jkFiles:FileLoaded;
    jkResults:ResultsLoaded;
    jkExport:Begin
     ExportDone;
     InvalStatus;
    End;
    jkStartup:StartupLoaded;
   End;
   If RenderAgain and(WkState=0)Then Begin
    RenderAgain:=False;
    RequestRender;
   End;
  End;
 End;
 If(WkState=1)and(WkJob=jkRender)Then InvalTop(0,CliH-StatH+20,CliW,CliH);
 If(ProcPid<>0)and(ModalDepth=0)Then Begin
  R:=PollProc(ProcPid);
  If R<>-1 Then Begin
   If ProcKind=pkPython Then PythonFinished(R) Else AlgoFinished(R);
   InvalTools;
  End;
 End;
End;

Function ClientProc(H,Msg,Mp1,Mp2:LongInt):LongInt;
Var
 X,Y,I,Fl:LongInt;
 Rc:Array[0..3]of LongInt;
 B:Boolean;
Begin
 ClientProc:=0;
 Case Msg of
  WM_CREATE:;
  WM_SIZE:Begin
   CliW:=Lo16(Mp2);CliH:=Hi16(Mp2);
   If(CliW>0)and(CliH>0)Then Begin
    Idle;
    Layout;
    RequestRender;
   End;
  End;
  WM_PAINT:PaintAll(H);
  WM_ERASEBACKGROUND:ClientProc:=0;
  WM_TIMER:TimerTick;
  WM_INITMENU:Begin
   If ToolHot<>0 Then Begin
    ToolHot:=0;
    SetMsg(HintSave);
    InvalTools;
   End;
   SyncMenu;
  End;
  WM_COMMAND:Begin
   I:=Lo16(Mp1);
   If I=cmQuit Then Begin
    If ModalDepth=0 Then ExecCmd(cmQuit);
   End
    Else ExecCmd(I);
  End;
  WM_MOUSEMOVE:Begin
   X:=S16(Lo16(Mp1));Y:=CliH-1-S16(Hi16(Mp1));
   If(Y<ToolH)and Not DragOn Then Begin
    I:=ToolAt(X,Y);
    If I<>ToolHot Then Begin
     If(ToolHot=0)and(I>0)Then HintSave:=StatusMsg;
     ToolHot:=I;
     InvalTools;
     If I>0 Then SetMsg(ToolHint(I)) Else SetMsg(HintSave);
    End;
   End
    Else If ToolHot<>0 Then Begin
    ToolHot:=0;
    InvalTools;
    SetMsg(HintSave);
   End;
   If DragOn or((X>=CanL)and(X<CanL+CanW)and(Y>=CanT)and(Y<CanT+CanH))Then
    CanvasMove(X-CanL,Y-CanT)
   Else If MouseIn Then Begin
    MouseIn:=False;
    InvalStatus;
   End;
   ClientProc:=WinDefWindowProc(H,Msg,Mp1,Mp2);
  End;
  WM_BUTTON1DOWN,WM_BUTTON1DBLCLK,WM_BUTTON2DOWN:Begin
   X:=S16(Lo16(Mp1));Y:=CliH-1-S16(Hi16(Mp1));
   WinSetFocus(HWND_DESKTOP,H);
   If Y<ToolH Then Begin
    I:=ToolAt(X,Y);
    If(I>0)and(Msg<>WM_BUTTON2DOWN)Then Begin
     ToolDown:=I;
     InvalTools;
     WinUpdateWindow(H);
     ToolDown:=0;
     SetMsg(HintSave);
     ToolHot:=0;
     ExecCmd(ToolCmd[I]);
     InvalTools;
    End;
   End
    Else
   If(X>=CanL)and(X<CanL+CanW)and(Y>=CanT)and(Y<CanT+CanH)Then Begin
    If Msg=WM_BUTTON2DOWN Then CanvasDown(X-CanL,Y-CanT,2) Else CanvasDown(X-CanL,Y-CanT,1);
   End
    Else
   If ShowPanel and(X<PanelW)Then Begin
    If Msg=WM_BUTTON2DOWN Then PanelDown(X,Y,2,False)
    Else PanelDown(X,Y,1,Msg=WM_BUTTON1DBLCLK);
   End;
   ClientProc:=1;
  End;
  WM_BUTTON1UP:Begin
   X:=S16(Lo16(Mp1));Y:=CliH-1-S16(Hi16(Mp1));
   CanvasUp(X-CanL,Y-CanT);
   ClientProc:=1;
  End;
  WM_VSCROLL:Begin
   { molette : zoom sous le pointeur }
   If(Mp1=0)and Not Busy and(ModalDepth=0)and(NLay>0)Then Begin
    Idle;
    I:=Hi16(Mp2);
    If MouseIn Then Begin
     If I=SB_LINEUP Then SetView(LastMapX+(CX-LastMapX)*0.5,LastMapY+(CY-LastMapY)*0.5,UPP*0.5)
     Else If I=SB_LINEDOWN Then SetView(LastMapX+(CX-LastMapX)*2,LastMapY+(CY-LastMapY)*2,UPP*2);
    End
     Else
    Begin
     If I=SB_LINEUP Then ZoomFactor(0.5) Else If I=SB_LINEDOWN Then ZoomFactor(2);
    End;
    MapChanged;
   End;
  End;
  WM_CHAR:Begin
   Fl:=Lo16(Mp1);
   If((Fl and KC_KEYUP)=0)and HandleKey(Fl,Lo16(Mp2),Hi16(Mp2))Then ClientProc:=1
   Else ClientProc:=WinDefWindowProc(H,Msg,Mp1,Mp2);
  End;
  WM_CLOSE:Begin
   If ModalDepth>0 Then Exit;
   If Busy Then Begin
    SetMsg('Lecture en cours : patienter...');
    Exit;
   End;
   If ConfirmDiscard Then Begin
    Quitting:=True;
    WinPostMsg(H,WM_QUIT,0,0);
   End;
  End;
  Else ClientProc:=WinDefWindowProc(H,Msg,Mp1,Mp2);
 End;
End;

{ ------------------------------------------------------------------ }
{ Ligne de commande                                                   }
{ ------------------------------------------------------------------ }

Function ParseExtent(Const S:String;Var X1,Y1,X2,Y2:Double):Boolean;
Var
 V:Array[1..4]of Double;
 P,K:Integer;
 T,Part:String;
Begin
 ParseExtent:=False;
 T:=S+',';
 K:=0;
 While(T<>'')and(K<4)do Begin
  P:=Pos(',',T);
  If P=0 Then P:=Pos(';',T);
  If P=0 Then P:=Length(T)+1;
  Part:=Trim(Copy(T,1,P-1));
  Delete(T,1,P);
  Inc(K);
  If Not StrToReal(Part,V[K])Then Exit;
 End;
 If K<>4 Then Exit;
 X1:=V[1];Y1:=V[2];X2:=V[3];Y2:=V[4];
 ParseExtent:=(X2>X1)and(Y2>Y1);
End;

Procedure PrintHelp;
Var
 P:PLineList;
 N,I:Integer;
Begin
 NewLines(P,N);
 HelpLines(P,N);
 For I:=1 to N do WriteLn(P^[I]^);
 FreeLines(P,N);
End;

Procedure BadOption(Const S:String);
Begin
 WriteLn('Erreur : ',S);
 WriteLn('Essayer CARTOGRA --help pour la liste des options.');
 Halt(1);
End;

Procedure ParseArgs;
Var
 I,P:Integer;
 A,Nm,V:String;
 HasV:Boolean;
 Function Need:String;
 Begin
  Need:='';
  If HasV Then Need:=V Else Begin
   If I<ParamCount Then Begin
    Inc(I);
    Need:=ParamStr(I);
   End
    Else BadOption('l''option '+Nm+' attend une valeur.');
  End;
 End;
Begin
 OptNFiles:=0;
 OptWidth:=800;
 OptHeight:=600;
 I:=1;
 While I<=ParamCount do Begin
  A:=ParamStr(I);
  If(A='/?')or(A='-h')or(A='-?')or(StrUp(A)='/H')Then A:='--help';
  If A='-v' Then A:='--version';
  If StrUp(A)='/TEST' Then OptTest:=True Else
  If Copy(A,1,2)='--' Then Begin
   P:=Pos('=',A);
   HasV:=P>0;
   If HasV Then Begin
    Nm:=StrLow(Copy(A,1,P-1));
    V:=Copy(A,P+1,255);
   End
    Else Begin
    Nm:=StrLow(A);
    V:='';
   End;
   If Nm='--help' Then OptHelp:=True Else
   If Nm='--version' Then OptVersion:=True Else
   If Nm='--nologo' Then OptNoLogo:=True Else
   If Nm='--noversioncheck' Then OptNoVerCheck:=True Else
   If Nm='--noplugins' Then OptNoPlugins:=True Else
   If Nm='--nocustomization' Then OptNoCustom:=True Else
   If Nm='--optionspath' Then OptOptionsPath:=Need Else
   If Nm='--configpath' Then OptConfigPath:=Need Else
   If Nm='--profiles-path' Then OptProfilesPath:=Need Else
   If Nm='--profile' Then OptProfile:=Need Else
   If Nm='--project' Then OptProject:=Need Else
   If Nm='--snapshot' Then OptSnapshot:=Need Else
   If Nm='--code' Then OptCode:=Need Else
   If Nm='--python' Then OptPython:=Need Else
   If Nm='--dxf-export' Then OptDxfExport:=Need Else
   If Nm='--dxf-extent' Then OptDxfExtent:=Need Else
   If Nm='--dxf-scale-denom' Then OptDxfScale:=Need Else
   If Nm='--dxf-encoding' Then OptDxfEncoding:=Need Else
   If Nm='--dxf-symbology-mode' Then OptDxfSymb:=Need Else
   If Nm='--dxf-preset' Then OptDxfPreset:=Need Else
   If Nm='--extent' Then OptExtent:=Need Else
   If Nm='--width' Then Begin
    If Not StrToLong(Need,OptWidth)Then BadOption('--width attend un entier.');
   End
    Else
   If Nm='--height' Then Begin
    If Not StrToLong(Need,OptHeight)Then BadOption('--height attend un entier.');
   End
    Else
   { options acceptees sans effet }
   If(Nm='--lang')or(Nm='--customizationfile')or(Nm='--globalsettingsfile')or
     (Nm='--authdbdirectory')Then V:=Need Else
   If(Nm='--skipbadlayers')or(Nm='--hide-browser')or(Nm='--dxf-use-title')or
     (Nm='--dxf-no-oblique')or(Nm='--dxf-force-2d')or(Nm='--dxf-mtext')or
     (Nm='--version-migration')Then
   Else BadOption('option inconnue '+A);
  End
   Else
  Begin
   If OptNFiles<16 Then Begin
    Inc(OptNFiles);
    OptFiles[OptNFiles]:=A;
   End;
  End;
  Inc(I);
 End;
End;

{ Nom de fichier relatif absent du repertoire courant : cherche dans le
  dossier des cartes }
Function SmpFile(Const N:String):String;
Begin
 SmpFile:=N;
 If(N='')or(Pos('\',N)>0)or(Pos('/',N)>0)or(Pos(':',N)>0)Then Exit;
 If Not FileExist(N)and FileExist(JoinPath(MapsDir,N))Then SmpFile:=JoinPath(MapsDir,N);
End;

{ ------------------------------------------------------------------ }
{ Sans fenetre : --snapshot et --dxf-export                           }
{ ------------------------------------------------------------------ }

Function LoadStartupCon:Integer;
Begin
 StartupJob;
 If WkMsg<>'' Then Begin
  Delete(WkMsg,Length(WkMsg),1);
  WriteLn('Erreur : ',ReplaceAll(WkMsg,'|',#13#10+'         '));
 End;
 LoadStartupCon:=WkCount;
End;

Procedure RunScriptsCon;
Var
 Script,Py,L:String;
 Pid,R:LongInt;
 F:Text;
Begin
 Script:=OptCode;
 If Script='' Then Script:=OptPython;
 If Script='' Then Exit;
 If Not FileExist(Script)Then Begin
  WriteLn('Erreur : script introuvable : ',Script);
  Exit;
 End;
 Py:=PythonExe;
 If Py='' Then Begin
  WriteLn('Erreur : l''interpr'#130'teur Python (C:\PYTHON3.EXE) n''est pas install'#130'.');
  Exit;
 End;
 EnsureDirs;
 ArgReset(Py);
 ArgAdd(Script);
 R:=RunWait(Py,LogFile);
 { sortie du script recopiee sur la console }
 Assign(F,LogFile);
 Reset(F);
 If IOResult=0 Then Begin
  While Not Eof(F)do Begin
   ReadLn(F,L);
   WriteLn(L);
  End;
  Close(F);
 End;
 If R=-1 Then WriteLn('Erreur : impossible d''ex'#130'cuter l''interpr'#130'teur Python.')
 Else If R<>0 Then WriteLn('Le script Python s''est termin'#130' avec le code ',R);
End;

Function RunHeadless:Integer;
Var
 X1,Y1,X2,Y2:Double;
 UseExt,Ok:Boolean;
 Err:Integer;
Begin
 RunHeadless:=0;
 SetClip(0,0,OptWidth-1,OptHeight-1);
 CanW:=OptWidth;CanH:=OptHeight;
 Err:=LoadStartupCon;
 If(NLay=0)and(Err>0)Then Begin
  RunHeadless:=2;
  Exit;
 End;
 RunScriptsCon;
 If OptDxfExport<>'' Then Begin
  UseExt:=False;
  If OptDxfExtent<>'' Then Begin
   If Not ParseExtent(OptDxfExtent,X1,Y1,X2,Y2)Then Begin
    WriteLn('Erreur : --dxf-extent attend xmin,ymin,xmax,ymax');
    RunHeadless:=1;
    Exit;
   End;
   UseExt:=True;
  End;
  If Not AnyVector Then Begin
   WriteLn('Erreur : aucune couche vecteur '#133' exporter.');
   RunHeadless:=2;
   Exit;
  End;
  If ExportDXF(OptDxfExport,UseExt,X1,Y1,X2,Y2)Then
   WriteLn('Export DXF : ',DxfCnt,' entit'#130'(s) -> ',OptDxfExport)
  Else Begin
   WriteLn('Erreur : impossible d'''#130'crire ',OptDxfExport);
   RunHeadless:=3;
   Exit;
  End;
 End;
 If OptSnapshot<>'' Then Begin
  If NLay=0 Then Begin
   WriteLn('Erreur : aucune couche '#133' repr'#130'senter.');
   RunHeadless:=2;
   Exit;
  End;
  UseExt:=False;
  If OptExtent<>'' Then Begin
   If Not ParseExtent(OptExtent,X1,Y1,X2,Y2)Then Begin
    WriteLn('Erreur : --extent attend xmin,ymin,xmax,ymax');
    RunHeadless:=1;
    Exit;
   End;
   UseExt:=True;
  End
   Else
  If PExtOk and(OptProject<>'')Then Begin
   X1:=PEx1;Y1:=PEy1;X2:=PEx2;Y2:=PEy2;
   UseExt:=True;
  End;
  If Not RenderOffscreen(OptWidth,OptHeight,UseExt,X1,Y1,X2,Y2)Then Begin
   WriteLn('Erreur : ',LoadErr);
   RunHeadless:=3;
   Exit;
  End;
  If ExtOf(OptSnapshot)='.bmp' Then Ok:=SaveBMP(OptSnapshot) Else
    Ok:=SavePNG(OptSnapshot);
  FreeOffscreen;
  If Ok Then WriteLn('Capture enregistr'#130'e : ',OptSnapshot,' (',OptWidth,'x',
    OptHeight,')')
  Else Begin
   WriteLn('Erreur : impossible d'''#130'crire ',OptSnapshot);
   RunHeadless:=3;
  End;
 End;
End;

{ ------------------------------------------------------------------ }
{ Essais (/TEST) : resultats sur COM1                                 }
{ ------------------------------------------------------------------ }

Var
 TOk,TTot:LongInt;

Procedure TCheck(Good:Boolean;Const S:String);
Begin
 Inc(TTot);
 If Good Then Begin
  Inc(TOk);
  ComLn('  OK    '+S);
 End
  Else ComLn('  ECHEC '+S);
End;

Function SizeStr(Const FN:String):String;
Begin
 SizeStr:=IntStr(FileSizeOf(FN))+' octets';
End;

Procedure TestProject(Const Nm:String);
Var
 FN,S:String;
 T0,I:LongInt;
 Ok:Boolean;
Begin
 FN:=JoinPath(MapsDir,Nm);
 T0:=MsCount;
 Ok:=LoadProject(FN);
 If Not Ok Then Begin
  TCheck(False,Nm+' : '+LoadErr);
  Exit;
 End;
 TCheck(NLay>0,Nm+' : '+IntStr(NLay)+' couche(s), SCR '+ProjCRS+', lu en '+IntStr(MsCount-T0)+' ms');
 T0:=MsCount;
 Ok:=RenderOffscreen(468,350,PExtOk,PEx1,PEy1,PEx2,PEy2);
 If Ok Then FreeOffscreen;
 TCheck(Ok,Nm+' : rendu 468 x 350 en '+IntStr(MsCount-T0)+' ms');
 ComLn('        titre : '+ProjTitle);
 For I:=1 to NLay do Begin
  S:='        '+PadR(Lay^[I].Name,26);
  If Lay^[I].Kind=lkVector Then S:=S+IntStr(Lay^[I].NF)+' entit'#130's, '+GeomLabel(Lay^[I].GType)
   Else S:=S+'raster '+IntStr(Lay^[I].RW)+'x'+IntStr(Lay^[I].RH);
  ComLn(S);
  If Lay^[I].HasExt Then
   ComLn('          X '+RealStr(Lay^[I].MinX,4)+' .. '+RealStr(Lay^[I].MaxX,4)+
     '  Y '+RealStr(Lay^[I].MinY,4)+' .. '+RealStr(Lay^[I].MaxY,4));
 End;
End;

Procedure RunTest;
Var
 X,Y,D:Double;
 A,B:TPt;
 N,I,K,L:LongInt;
 S,FN,Wd:String;
 Ok:Boolean;
 Code:LongInt;
 P:PLineList;
 NP:Integer;
Begin
 TOk:=0;TTot:=0;
 ComLn('');
 ComLn('CARTOGRA /TEST : '+AppTitle+' '+VersionStr+' (OS2-Zero)');
 ComLn('  cartes : '+MapsDir+'   travail : '+WorkDir+'   CARTPROC : '+QPath);
 TCheck(DirExist(MapsDir),'dossier des cartes '+MapsDir);

 { projections }
 X:=-73.5673;Y:=45.5017;
 XfPt(crs4326,crs3857,X,Y);
 TCheck((Abs(X+8189500)<2000)and(Abs(Y+0)>5700000)and(Abs(Y-5701000)<5000),
   'EPSG:4326 -> 3857 : Montr'#130'al = '+RealStr(X,1)+', '+RealStr(Y,1));
 XfPt(crs3857,crs4326,X,Y);
 TCheck((Abs(X+73.5673)<1E-6)and(Abs(Y-45.5017)<1E-6),'EPSG:3857 -> 4326 : '+RealStr(X,6)+', '+RealStr(Y,6));
 A.X:=-73.5673;A.Y:=45.5017;B.X:=2.3522;B.Y:=48.8566;
 D:=GeoDist(A.X,A.Y,B.X,B.Y);
 TCheck(Abs(D/1000-5510)<40,'distance Montr'#130'al - Paris : '+RealStr(D/1000,1)+' km');

 { projets d'exemple }
 TestProject('MONDE.QGS');
 TestProject('QUEBEC.QGS');
 TestProject('METROMTL.QGS');
 TestProject('STEDOROT.QGS');

 { rendu, images, DXF, GeoJSON }
 Wd:=TmpDir;
 EnsureDirs;
 If NLay>0 Then Begin
  N:=MsCount;
  Ok:=RenderOffscreen(468,350,PExtOk,PEx1,PEy1,PEx2,PEy2);
  K:=0;
  If Ok Then For I:=0 to 468*350-1 do If OffBuf^[I]<>Background Then Inc(K);
  TCheck(Ok and(K>1000),'rendu 468 x 350 de STEDOROT en '+IntStr(MsCount-N)+' ms ('+IntStr(K)+' points dessin'#130's)');
  If Ok Then Begin
   FN:=JoinPath(Wd,'TEST.BMP');
   TCheck(SaveBMP(FN),'image BMP '+FN+' : '+SizeStr(FN));
   FN:=JoinPath(Wd,'TEST.PNG');
   TCheck(SavePNG(FN),'image PNG '+FN+' : '+SizeStr(FN));
   FreeOffscreen;
  End;
  FN:=JoinPath(Wd,'TEST.DXF');
  TCheck(ExportDXF(FN,False,0,0,0,0)and(DxfCnt>0),'export DXF '+FN+' : '+IntStr(DxfCnt)+' entit'#130's, '+SizeStr(FN));
  L:=0;
  For I:=1 to NLay do If(L=0)and(Lay^[I].Kind=lkVector)and(Lay^[I].NFld>0)Then L:=I;
  If L>0 Then Begin
   N:=Lay^[L].NF;
   FN:=JoinPath(Wd,'TEST.GJS');
   Ok:=WriteGeoJSON(Lay^[L],FN,False);
   TCheck(Ok,'GeoJSON '+FN+' ('+Lay^[L].Name+') : '+SizeStr(FN));
   { selection par expression sur la premiere valeur }
   S:=Lay^[L].Fld[1]+' = '+FeatAttr(Lay^[L],Lay^[L].Feats^[1],1);
   K:=SelectByExpr(Lay^[L],S);
   TCheck(K>=1,'s'#130'lection par expression "'+S+'" : '+IntStr(K));
   ClearSelection;
   If Ok Then Begin
    I:=AddLayerFromFile(FN,'Relue');
    TCheck((I>0)and(Lay^[1].NF=N),'relecture du GeoJSON : '+IntStr(Lay^[1].NF)+' / '+IntStr(N)+' entit'#130's');
   End;
  End;
 End;

 { texte delimite }
 FN:=JoinPath(MapsDir,'SEPTILES.CSV');
 If FileExist(FN)Then Begin
  ClearProject;
  I:=AddLayerFromFile(FN,'');
  If I>0 Then TCheck(Lay^[1].NF>0,'CSV SEPTILES.CSV : '+IntStr(Lay^[1].NF)+' entit'#130's')
         Else TCheck(False,'CSV SEPTILES.CSV : '+LoadErr);
 End;

 { couche la plus grosse : temps de lecture }
 FN:=JoinPath(MapsDir,'STEDOR10.GJS');
 If FileExist(FN)Then Begin
  ClearProject;
  N:=MsCount;
  I:=AddLayerFromFile(FN,'');
  TCheck(I>0,'STEDOR10.GJS ('+SizeStr(FN)+') : '+IntStr(Lay^[1].NF)+' entit'#130's en '+IntStr(MsCount-N)+' ms');
  If I>0 Then Begin
   ProjCrsId:=crs4326;ProjCRS:='EPSG:4326';
   SetClip(0,0,467,349);
   ZoomAll;
   N:=MsCount;
   Ok:=RenderOffscreen(468,350,False,0,0,0,0);
   TCheck(Ok,'rendu de STEDOR10.GJS en '+IntStr(MsCount-N)+' ms');
   If Ok Then FreeOffscreen;
  End;
 End;

 { CARTPROC }
 If QPath<>'' Then Begin
  ClearProject;
  FN:=JoinPath(MapsDir,'QUEBEC04.GJS');
  ArgReset(QPath);
  ArgAdd('list');
  Code:=RunWait(QPath,ListFile);
  LoadFileLines(ListFile,P,NP);
  K:=0;
  For I:=1 to NP do If(Length(P^[I]^)>8)and(P^[I]^[1]=' ')Then Inc(K);
  FreeLines(P,NP);
  TCheck((Code=0)and(K>20),'CARTPROC list : code '+IntStr(Code)+', '+IntStr(K)+' algorithmes');
  If FileExist(FN)Then Begin
   ArgReset(QPath);
   ArgAdd('run');ArgAdd('native:centroids');
   ArgAdd('--INPUT='+FN);
   ArgAdd('--OUTPUT='+JoinPath(ProcDir,'TCENTR.GJS'));
   ProcOut:=LogFile;
   Code:=RunWait(QPath,ProcOut);
   K:=LoadResults('Centro'#139'des');
   TCheck((Code=0)and(K=1)and(NLay=1),'CARTPROC run native:centroids : code '+IntStr(Code)+', '+IntStr(K)+
     ' couche(s), '+IntStr(Lay^[1].NF)+' entit'#130's');
  End;
 End
  Else ComLn('  (CARTPROC.EXE absent : essais du traitement omis)');

 ComLn('CARTOGRA /TEST : '+IntStr(TOk)+' / '+IntStr(TTot)+' essais r'#130'ussis');
End;

{ ------------------------------------------------------------------ }
{ Initialisation et programme principal                               }
{ ------------------------------------------------------------------ }

Procedure InitGlobals;
Begin
 InitCharsets;
 GetMem(Lay,SizeOf(TLayArr));
 FillChar(Lay^,SizeOf(TLayArr),0);
 Algos:=Nil;
 NLay:=0;ActiveLay:=0;
 ProjCrsId:=crs4326;
 ProjCRS:='EPSG:4326';
 ProjTitle:='';ProjFile:='';
 Dirty:=False;
 CX:=0;CY:=0;UPP:=0.5;
 HistN:=0;HistPos:=0;
 ShowPanel:=True;ShowLabels:=False;ShowGrid:=False;
 Tool:=tlPan;
 Background:=White;
 MeasN:=0;
 StatusMsg:='';
 NAlgo:=0;LastAlgo:='';LastLog:='';RunCount:=0;
 NRecent:=0;LastDir:='';
 TmpPts:=Nil;TmpEnds:=Nil;TmpGrp:=Nil;SBuf:=Nil;
 ScPts:=Nil;ScEnds:=Nil;ScCap:=0;ScEndCap:=0;
 OffBuf:=Nil;OffScr:=False;OffFlip:=False;GuiMode:=False;LblOut:=Nil;LblN:=0;
 InHistMove:=False;
 CrcReady:=False;
 DxfCnt:=0;
 WkInside:=False;WkAbort:=False;WkState:=0;WkQuit:=False;
 ModalDepth:=0;DlgPlace:=0;PkW:=600;PkH:=390;
 Frame:=0;Client:=0;MenuHw:=0;CtxMenu:=0;
 BufA:=Nil;BufB:=Nil;BufCap:=0;FrontBuf:=Nil;BackBuf:=Nil;FrontOk:=False;
 ProcPid:=0;ProcRunning:=False;LayLocked:=False;
 OptTest:=False;OptHelp:=False;OptVersion:=False;
End;

{ repertoires : programme, cartes, travail (on peut y ecrire) }
Procedure SetupDirs;
Var
 S:String;
 K:Integer;
Begin
 S:=ParamStr(0);
 K:=Length(S);
 While(K>0)and(S[K]<>'\')do Dec(K);
 ExeDir:=Copy(S,1,K);
 If ExeDir='' Then ExeDir:='C:\';
 MapsDir:='';
 If(Length(ExeDir)>=2)and(ExeDir[2]=':')and DirExist(Copy(ExeDir,1,2)+'\CARTOGRA')Then
  MapsDir:=Copy(ExeDir,1,2)+'\CARTOGRA'
 Else If DirExist('C:\CARTOGRA')Then MapsDir:='C:\CARTOGRA'
 Else If DirExist('D:\CARTOGRA')Then MapsDir:='D:\CARTOGRA'
 Else MapsDir:='C:\CARTOGRA';
 MapsOk:=DirExist(MapsDir);
 If CanWrite('C:\')Then WorkDir:='C:\' Else
 If CanWrite('D:\')Then WorkDir:='D:\' Else
 Begin
  GetDir(0,S);
  WorkDir:=S;
 End;
 { sans les cartes (CD en direct) : la boite Ouvrir part du repertoire
   de travail }
 If MapsOk Then LastDir:=MapsDir Else LastDir:=WorkDir;
End;

Procedure RunGui;
Var
 Fl,Sw,Sh,W,H,Hdc,Bpp:LongInt;
 Rc:Array[0..3]of LongInt;
Begin
 Hab:=WinInitialize(0);
 Hmq:=WinCreateMsgQueue(Hab,0);
 PutZ(LongInt(@NameZ),'Cartographium');
 WinRegisterClass(Hab,LongInt(@NameZ),LongInt(@ClientProc),0,0);
 PutZ(LongInt(@NameZ),'CartDlg');
 WinRegisterClass(Hab,LongInt(@NameZ),LongInt(@DlgProc),0,0);
 PutZ(LongInt(@NameZ),'CartTable');
 WinRegisterClass(Hab,LongInt(@NameZ),LongInt(@TableProc),0,0);
 GetMem(LblA,SizeOf(TLblArr));
 GetMem(LblB,SizeOf(TLblArr));
 FrontLbl:=LblA;BackLbl:=LblB;FrontLblN:=0;
 WkState:=0;
 DosCreateThread(LongInt(@WkTid),LongInt(@Worker),0,0,65536);
 Fl:=FCF_TITLEBAR or FCF_SYSMENU or FCF_SIZEBORDER or FCF_MINBUTTON or FCF_MAXBUTTON or FCF_TASKLIST;
 PutZ(LongInt(@NameZ),'Cartographium');
 CliW:=0;CliH:=0;
 Frame:=WinCreateStdWindow(HWND_DESKTOP,0,LongInt(@Fl),LongInt(@NameZ),Z(AppTitle),0,0,0,LongInt(@Client));
 If Frame=0 Then Halt(1);
 BuildMenu;
 Sw:=WinQuerySysValue(HWND_DESKTOP,SV_CXSCREEN);
 Sh:=WinQuerySysValue(HWND_DESKTOP,SV_CYSCREEN);
 W:=MinI(Sw,640);H:=MinI(Sh,480);
 If Sw>800 Then W:=MinI(Sw-40,800);
 If Sh>600 Then H:=MinI(Sh-40,600);
 WinSetWindowPos(Frame,HWND_TOP,(Sw-W)div 2,(Sh-H)div 2,W,H,
   SWP_SIZE or SWP_MOVE or SWP_ZORDER or SWP_SHOW or SWP_ACTIVATE);
 Rc[0]:=0;Rc[1]:=0;Rc[2]:=0;Rc[3]:=0;
 WinQueryWindowRect(Client,LongInt(@Rc));
 If(CliW=0)and(Rc[2]>0)Then Begin
  CliW:=Rc[2];CliH:=Rc[3];
 End;
 Layout;
 ZoomWorld;
 SetTitle;
 WinStartTimer(Hab,Client,TID_MAIN,50);
 WinSetFocus(HWND_DESKTOP,Client);
 If MapsOk Then SetMsg('Pr'#136't - Projet -> Cartes d''exemple pour ouvrir une carte, F1 = utilisation')
 Else SetMsg('Pr'#136't - cartes d''exemple absentes (CD en direct), F1 = utilisation');
 If(OptProject<>'')or(OptNFiles>0)Then Begin
  SetMsg('Chargement...');
  StartJob(jkStartup);
 End
  Else
 Begin
  RequestRender;
  If OptCode<>'' Then StartPython(OptCode) Else
  If OptPython<>'' Then StartPython(OptPython);
 End;
 While WinGetMsg(Hab,LongInt(@Qmsg),0,0,0)<>0 do WinDispatchMsg(Hab,LongInt(@Qmsg));
 Idle;
 WinStopTimer(Hab,Client,TID_MAIN);
 If ProcPid<>0 Then StopProc;
 WkQuit:=True;
 SaveSettings;
 WinDestroyWindow(Frame);
End;

Var
 ExitCode:Integer;
 I:Integer;

BEGIN
 InitGlobals;
 ParseArgs;
 If OptHelp Then Begin
  PrintHelp;
  Halt(0);
 End;
 If OptVersion Then Begin
  WriteLn(AppTitle,' ',VersionStr,' (compatible avec les projets .qgs ',QgisCompat,') - OS2-Zero');
  Halt(0);
 End;
 SetupDirs;
 SetupProfile;
 LoadSettings;
 If LastDir='' Then
  If MapsOk Then LastDir:=MapsDir Else LastDir:=WorkDir;
 QPath:=FindCartProc;
 If OptProject<>'' Then OptProject:=SmpFile(OptProject);
 For I:=1 to OptNFiles do OptFiles[I]:=SmpFile(OptFiles[I]);
 If OptTest Then Begin
  RunTest;
  Halt(0);
 End;
 If(OptDxfExport<>'')or(OptSnapshot<>'')Then Begin
  ExitCode:=RunHeadless;
  Halt(ExitCode);
 End;
 { lance sans fichier : le dossier des cartes devient le repertoire courant }
 If(OptProject='')and(OptNFiles=0)and DirExist(MapsDir)Then Begin
  {$I-}ChDir(MapsDir);{$I+}
  If IOResult<>0 Then;
  LastDir:=MapsDir;
 End;
 RunGui;
END.
