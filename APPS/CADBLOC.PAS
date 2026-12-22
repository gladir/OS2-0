{ @author: Sylvain Maltais (support@gladir.com)
  @created: 2026
  @website(https://www.gladir.com/clonedraw)
  @website(https://www.gladir.com/os2-0)
  @abstract(Target: OS2PC -COS2)
  @description: CADBLOC - Cadre de Bloc, logiciel de conception assistee
                par ordinateur pour assembler des briques de construction
                en 3D (fichiers LDraw .LDR, .MPD et .DAT), pour le
                Presentation Manager d'OS2-Zero (dossier Loisirs du bureau).
}

{ Portage vers OS2-Zero (OS2PC -COS2) de LEOCAD.PAS du depot CloneDRAW,
  porte sur Presentation Manager et renomme Cadre de Bloc. Tout le modeleur
  de la version d'origine est conserve :
   - fichiers LDraw : lecture et ecriture des .LDR et .MPD (sous-modeles
     "0 FILE"), lecture des pieces .DAT (types 1 a 5, BFC, lignes
     optionnelles, couleurs directes 0x2RRGGBB, !CATEGORY, !KEYWORDS),
     meta-commandes "0 !LEOCAD" (GROUP, CAMERA, PIECE HIDDEN, STEP_HIDE,
     LOCKED) ; couleurs de LDCONFIG.LDR (chrome, perle, metal, caoutchouc,
     translucidite) ;
   - rendu 3D logiciel : perspective ou orthogonal, ombrage a deux lumieres,
     aretes, elimination des faces cachees (BFC), grille, tenons (complets,
     simples ou aucun), filaire, 1 ou 4 vues ;
   - edition : selection (cadre, mode ajout), groupes, verrouillage,
     insertion avec aimantation sur le reseau de tenons, deplacement et
     rotation par poignees, alignement, repartition, miroir, tableau,
     transformation numerique, pivot, couper / copier / coller, annuler /
     retablir (12 niveaux), etapes ("0 STEP"), sous-modeles (onglets),
     plusieurs documents ouverts ;
   - cameras nommees, champ de vision, animation (images cles, lecture,
     lecture des etapes, GIF anime) ;
   - panneaux : Pieces (categories, recherche, miniatures), Proprietes
     (champs modifiables, matrice), Chronologie, palette de couleurs ;
   - exports : image PNG / BMP / GIF (rendu de qualite : tampon de
     profondeur, translucidite, ombres, antialiasing), instructions HTML
     par etape, POV-Ray, Wavefront OBJ, 3D Studio, XML d'inventaire
     BrickLink (export et import), liste des pieces ;
   - preferences (CADBLOC.INI), raccourcis clavier modifiables
     (CADBLOC.KEY), sauvegarde automatique (CADBLOC.AUT) avec recuperation.
  Pour OS/2, l'interface dessinee par la version DOS (barre de menus et
  boites de dialogue) est remplacee par celle de Presentation Manager :
   - fenetre de PM (titre "Cadre de Bloc - fichier", bordure de
     redimensionnement, agrandissement) avec la barre de menus de PM :
     Fichier, Edition, Affichage, Piece, Transformer, Etapes, Sous-modeles,
     Camera, Aide (mnemoniques, raccourcis, coches, articles grises) ;
   - boites de dialogue grises de PM : messages, saisie, listes, choix d'un
     fichier (repertoires, lecteurs, type de fichier), preferences,
     raccourcis clavier, pieces utilisees, aide, A propos ;
   - la barre d'outils grise, les onglets des sous-modeles, les vues 3D,
     le panneau a droite (Pieces, Proprietes, Chronologie, couleurs) et la
     barre d'etat sont dessines par le code d'origine dans une image en
     memoire recopiee par GpiDrawBits (voir la couche Graph plus bas).
  Seule la langue francaise est gardee (le fichier LANG\EN.LNG de la
  version d'origine n'est pas livre ; s'il est present, il est lu).

  Fichiers : la bibliotheque de pieces (sous-ensemble a plat : pieces et
  sous-pieces P\ dans le meme repertoire, index PARTS.LST), LDCONFIG.LDR et
  les plans d'exemple sont dans C:\CADBLOC (repertoire CADBLOC a cote du
  programme). Les pieces sont aussi cherchees dans le repertoire du fichier
  ouvert, puis dans la bibliotheque LDraw de la variable LDRAWDIR (parts,
  p, p\48, parts\s). Les fichiers du programme (CADBLOC.INI, CADBLOC.KEY,
  CADBLOC.AUT) vont dans le repertoire du programme ; s'il est en lecture
  seule (CD-ROM), dans D:\.

  Ligne de commande :
   CADBLOC [fichier.ldr|fichier.mpd|fichier.dat]
   CADBLOC /TEST    essais automatiques sans fenetre (resultats sur COM1)

  En-tete de la version d'origine (LEOCAD.PAS du depot CloneDRAW) : }

{ @author: Sylvain Maltais (support@gladir.com)
  @created: 2026
  @version: 1.00
  @website(https://www.gladir.com/clonedraw)
  @abstract(Target: Turbo Pascal 7, Free Pascal
  @description: Clone de l'application LEOCAD

  LeoCAD est un logiciel libre de CAO pour assembler des briques en 3D.
  Ce clone est entierement contenu dans ce fichier (aucun fichier d'inclusion,
  aucune unite externe en dehors de DOS, Crt, Graph / PtcGraph).

  Fonctionnalites :
   - Fichiers LDraw : lecture et ecriture de .LDR et .MPD (sous-modeles
     "0 FILE"), lecture des pieces .DAT (types 1 a 5, BFC, lignes optionnelles,
     couleurs directes 0x2RRGGBB, !CATEGORY, !KEYWORDS), meta !LEOCAD (CAMERA,
     GROUP, PIECE HIDDEN / STEP_HIDE / LOCKED), !TEXMAP ignore avec repli
   - Bibliotheque : SAMPLES\LEOCAD\LEGO\*.DAT (index PARTS.LST reconstruit
     au besoin) ou bibliotheque officielle LDraw (variable LDRAWDIR, dossiers
     parts, p, p/48, p/8, parts/s), couleurs de LDCONFIG.LDR (finitions
     chrome, perle, metal, caoutchouc, translucidite)
   - Plans de montage : SAMPLES\LEOCAD\PLAN\*.LDR et *.MPD
   - Rendu 3D logiciel : perspective ou orthogonal, ombrage a deux lumieres,
     aretes, elimination des faces cachees (BFC), grille, 1 ou 4 vues
   - Edition : selection (mode ajout), groupes, verrouillage, insertion avec
     aimantation sur le reseau de tenons, deplacement et rotation par
     poignees, alignement, repartition, miroir, tableau, pivot, copier/coller,
     annuler/retablir, etapes ("0 STEP"), sous-modeles, plusieurs documents
   - Cameras nommees, champ de vision, animation (images cles, lecture, etapes)
   - Panneaux : Pieces (categories, recherche, miniatures), Proprietes (champs
     modifiables, matrice), Chronologie, palette de couleurs LDraw defilante
   - Exports : images PNG/BMP/GIF avec rendu haute qualite (tampon de profondeur,
     translucidite, ombres, antialiasing), GIF anime, instructions HTML par
     etape, POV-Ray, Wavefront OBJ, 3D Studio, BrickLink XML (export/import),
     liste des pieces ; ouverture d'un .DAT comme modele
   - Preferences (LEOCAD.INI), raccourcis personnalisables (LEOCAD.KEY),
     sauvegarde automatique avec recuperation, francais et anglais
     (SAMPLES\LEOCAD\LANG\EN.LNG), molette de la souris sous Turbo Pascal
     (pilote CuteMouse)
}

Program CADBLOC;

{$R-,S-,I-}

Uses Dos;

Var
 WheelDelta:Integer;
 Force16,MaxScreen:Boolean;
 I0:Integer;
 ArgFile:String;

{ ====================================================================== }
{ Presentation Manager : constantes, appels et emulation de Graph/Crt    }
{ ====================================================================== }

{ La version DOS dessine toute son interface avec l'unite Graph et lit la
  souris et le clavier dans sa propre boucle. Pour OS2-Zero :
   - la zone client de la fenetre de PM montre une image de 256 couleurs
     gardee en memoire (un octet par point, palette du programme : 16
     couleurs VGA, 32 groupes de 6 nuances pour les briques, 48 entrees
     pour l'interface) ; les routines de Graph utilisees (Line, Rectangle,
     Bar, FillPoly, PutPixel, GetPixel, OutTextXY, Circle, Arc, Ellipse,
     GetImage, PutImage, SetViewPort, mode XOR) dessinent dans cette image ;
     seules les zones modifiees sont recopiees par GpiDrawBits ;
   - la barre de menus est celle de PM (gabarit construit en memoire a
     partir de la table des menus de la version DOS) ; les coches et les
     articles grises sont mis a jour a l'ouverture (WM_INITMENU) ;
   - les boites de dialogue (messages, saisie, listes, fichiers, aide,
     preferences, raccourcis, pieces utilisees) sont des fenetres de PM ;
   - la souris (WM_MOUSEMOVE, WM_BUTTON1/2/3) et le clavier (WM_CHAR,
     traduit en codes de Crt.ReadKey) remplissent l'etat lu par PollMouse,
     KeyPressed et ReadKey ; les commandes des menus passent par une file.
  La boucle principale d'origine est gardee : elle traite les evenements
  puis rend la main a PM (DosSleep), le bureau n'est donc jamais bloque. }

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


Var
 Hab,Hmq,Frame,Client,MenuHw,Dummy:LongInt;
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
 ExeDir,CfgDir,SaveDir:String;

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
 If Not GMain Then Exit;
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

{ copie de l'image de la zone de dessin (rectangle X1..X2, Y1..Y2 compte
  depuis le haut) dans la fenetre de dessin }
Procedure BlitFb(Hps,X1,Y1,X2,Y2:LongInt);
Var P:Array[0..7] of LongInt;
Begin
 If X1<0 Then X1:=0;
 If Y1<0 Then Y1:=0;
 If X2>FbW-1 Then X2:=FbW-1;
 If Y2>FbH-1 Then Y2:=FbH-1;
 If(X2<X1)or(Y2<Y1)Then Exit;
 P[0]:=X1; P[1]:=FbH-1-Y2; P[2]:=X2+1; P[3]:=FbH-Y1;
 P[4]:=X1; P[5]:=FbMaxH-1-Y2; P[6]:=X2+1; P[7]:=FbMaxH-Y1;
 Dummy:=GpiDrawBits(Hps,LongInt(Fb),LongInt(@Bmi),4,LongInt(@P),$CC,0);
End;

{ copie d'un rectangle W x H de l'image auxiliaire (SX, SY depuis le haut)
  au point (DX, DY) d'une fenetre de hauteur WinH (DY depuis le haut) }
Procedure FlushScreen;
Var Hps:LongInt;
Begin
 { palette changee : toute l'image est recopiee (les couleurs des zones
   deja montrees changent aussi) }
 If PalDirty Then Begin
  DirtyX1:=0; DirtyY1:=0; DirtyX2:=FbW-1; DirtyY2:=FbH-1;
  PalDirty:=False;
 End;
 If(DirtyX1<0)Or(Client=0)Or TestMode Then Exit;
 Hps:=WinGetPS(Client);
 If Hps<>0 Then Begin
  BlitFb(Hps,DirtyX1,DirtyY1,DirtyX2,DirtyY2);
  Dummy:=WinReleasePS(Hps);
 End;
 DirtyX1:=-1;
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
   Else Dummy:=WinDispatchMsg(Hab,LongInt(@Qmsg));
 End;
End;

Function KeyPressed:Boolean;
Begin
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
 While KeyH=KeyT Do Begin
  PumpMessages;
  If KeyH=KeyT Then Dummy:=DosSleep(10);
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
 If Ms>0 Then Dummy:=DosSleep(Ms);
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

{ les messages en attente sont traites d'abord ; un appui bref (relache
  avant la lecture) est rendu une fois comme enfonce (MLatch) }
Function WinQueryPointerPos(HD,P:LongInt):LongInt; External 'PMWIN';
Function WinMapWindowPoints(HFrom,HTo,P,N:LongInt):LongInt; External 'PMWIN';

{ pointeur hors de la zone client (menu, cadre, autre fenetre) : position
  hors champ, pour que les survols (infobulles, fantome de piece) cessent }
Procedure PointerCheck;
Var Pt:Array[0..1] Of LongInt;
Begin
 If(Client=0)Or(EvMB<>0)Or InModal Then Exit;
 If WinQueryPointerPos(HWND_DESKTOP,LongInt(@Pt))=0 Then Exit;
 Dummy:=WinMapWindowPoints(HWND_DESKTOP,Client,LongInt(@Pt),1);
 If(Pt[0]<0)Or(Pt[1]<0)Or(Pt[0]>=FbW)Or(Pt[1]>=FbH)Then Begin
  EvMX:=-1000; EvMY:=-1000;
 End;
End;

Procedure GetMouseState(Var X,Y,Button:LongInt);
Begin
 If Not InModal Then PumpMessages;
 X:=EvMX; Y:=EvMY;
 Button:=EvMB Or MLatch;
 MLatch:=0;
End;


{ ====================================================================== }
{ Constantes                                                             }
{ ====================================================================== }

Const
 { Chaines : \e=e aigu \g=e grave \a=a grave \c=c cedille \h=e circonflexe
   \o=o circonflexe \u=u grave \i=i circonflexe \E=E aigu (page 437) }
 PROG_NAME='CADBLOC';
 MAXMOD=96;               { modeles (fichier principal + sous-modeles) }
 MAXVIEW=4;
 MAXPOLY=300000;          { polygones d'une scene (liste chainee) }
 UNDO_MAX=12;
 CACHE_MAX=160;           { pieces gardees en memoire }
 NSHADE=6;
 GRP_MAX=32;              { groupes de nuances (6 entrees de palette chacun) }
 UI_BASE=208;             { entrees de palette reservees a l'interface }
 UI_SLOTS=48;
 EPS=0.000001;

 { Types de primitives LDraw }
 PK_REF=1; PK_LINE=2; PK_TRI=3; PK_QUAD=4; PK_STUD=5; PK_OPT=6;

 { Finitions de couleur }
 FN_CHROME=1; FN_PEARL=2; FN_RUBBER=4; FN_MATTE=8; FN_METAL=16;

 { Outils }
 TL_SELECT=0; TL_INSERT=1; TL_ORBIT=2; TL_PAN=3; TL_ZOOM=4;

 { Panneaux }
 PN_PARTS=0; PN_PROPS=1; PN_TIME=2;

 { Menus }
 MENU_COUNT=9;
 M_FILE=0; M_EDIT=1; M_VIEW=2; M_PIECE=3; M_XFORM=4; M_STEP=5; M_SUB=6; M_CAM=7; M_HELP=8;

 { Commandes (menus, clavier, barre d'outils) }
 CM_NONE=0;
 CM_NEW=1; CM_OPEN=2; CM_SAVE=3; CM_SAVEAS=4; CM_EXP_IMG=5; CM_EXP_HTML=6; CM_EXP_POV=7;
 CM_EXP_OBJ=8; CM_EXP_3DS=9; CM_EXP_BL=10; CM_EXP_LIST=11; CM_IMP_BL=12; CM_PARTSUSED=13;
 CM_INFO=14; CM_PREFS=15; CM_REINDEX=16; CM_DOCS=17; CM_QUIT=18;
 CM_UNDO=20; CM_REDO=21; CM_CUT=22; CM_COPY=23; CM_PASTE=24; CM_DELETE=25; CM_SELALL=26;
 CM_SELNONE=27; CM_SELINV=28; CM_SELCOL=29; CM_SELPART=30; CM_ADDMODE=31;
 CM_VIEWS=40; CM_PERSP=41; CM_V_HOME=42; CM_V_FRONT=43; CM_V_BACK=44; CM_V_LEFT=45;
 CM_V_RIGHT=46; CM_V_TOP=47; CM_V_BOTTOM=48; CM_ZOOMIN=49; CM_ZOOMOUT=50; CM_FIT=51;
 CM_GRID=52; CM_EDGES=53; CM_WIRE=54; CM_STUDS=55; CM_PN_PARTS=56; CM_PN_PROPS=57;
 CM_PN_TIME=58; CM_NEXTVIEW=59;
 CM_INSERT=60; CM_DUP=61; CM_UP8=62; CM_DN8=63; CM_UP24=64; CM_DN24=65; CM_RXP=66;
 CM_RXM=67; CM_RYP=68; CM_RYM=69; CM_RZP=70; CM_RZM=71; CM_APPLYCOL=72; CM_HIDE=73;
 CM_SHOWALL=74; CM_GROUP=75; CM_UNGROUP=76; CM_LOCK=77; CM_UNLOCK=78; CM_SELTOOL=79;
 CM_AL_L=80; CM_AL_R=81; CM_AL_F=82; CM_AL_B=83; CM_AL_T=84; CM_AL_D=85; CM_CEN_X=86;
 CM_CEN_Z=87; CM_DIST_X=88; CM_DIST_Y=89; CM_DIST_Z=90; CM_MIR_X=91; CM_MIR_Y=92;
 CM_MIR_Z=93; CM_ARRAY=94; CM_NUMXF=95; CM_PIVOT=96;
 CM_STEP_NEXT=100; CM_STEP_PREV=101; CM_STEP_FIRST=102; CM_STEP_LAST=103; CM_STEP_INS=104;
 CM_STEP_DEL=105; CM_STEP_SEL=106;
 CM_SUB_NEW=110; CM_SUB_FROMSEL=111; CM_SUB_INS=112; CM_SUB_EDIT=113; CM_SUB_MAIN=114;
 CM_SUB_DEL=115;
 CM_CAM_NEW=120; CM_CAM_GO=121; CM_CAM_DEL=122; CM_FOV=123; CM_KEY_ADD=124; CM_KEY_DEL=125;
 CM_KEY_PLAY=126; CM_ANIM_EXP=127; CM_STEPS_PLAY=128;
 CM_HELP=130; CM_ABOUT=131; CM_KEYS=132; CM_CLOSEDOC=19; CM_NEXTDOC=133;
 CM_TOOL_SEL=140; CM_TOOL_INS=141; CM_TOOL_ORB=142; CM_TOOL_PAN=143; CM_TOOL_ZOOM=144;

 { Interface }
 UI_BG=7; UI_HI=15; UI_SH=8; UI_DK=0; UI_SEL=1;
 MENU_H=0; TB_H=28; TAB_H=18; ST_H=18; DOCK_W=196;

Type
 TVec=Record X,Y,Z:Real; End;
 TMat=Record R:Array[0..2,0..2] Of Real; T:TVec; End;

 PPart=^TPart;
 PPrim=^TPrim;
 TPrim=Record
  Next:PPrim;
  Kind,Cull:Byte;       { Cull : 0 aucun, 1 CCW certifie, 2 CW certifie }
  Col:LongInt;
  Inv:Boolean;          { INVERTNEXT }
  Case Byte Of
   0:(P:Array[0..3] Of TVec);
   1:(M:TMat; Ref:PPart);
 End;
 TPart=Record
  Name:String[40];
  Prims:PPrim;          { definition d'origine (avec references) }
  Tail:PPrim;
  Flat:PPrim;           { geometrie aplatie (sans references), pour le rendu }
  FlatTail:PPrim;
  Flattened:Boolean;
  Next:PPart;
  Found:Boolean;
  BBox:Boolean;
  AMin,AMax:TVec;      { boite englobante, tenons compris }
  BMin,BMax:TVec;      { boite du corps, sans les tenons }
 End;

 PPiece=^TPiece;
 TPiece=Record
  Name:String[40];
  Col:LongInt;
  M:TMat;
  Step,HideStep:Integer;
  Group:LongInt;
  Sel,Hidden,Locked,Mark:Boolean;
  Part:PPart;
  Epoch:LongInt;
  SubIdx:Integer;
  SubEpoch:LongInt;
  Next,Prev:PPiece;
 End;

 TModel=Record
  Used:Boolean;
  Name:String[40];
  First,Last:PPiece;
  Count:Integer;
  CurStep:Integer;
 End;

 PSnapMod=^TSnapMod;
 TSnapMod=Record
  Name:String[40];
  List:PPiece;
  Step:Integer;
  Next:PSnapMod;
 End;
 PSnap=^TSnap;
 TSnap=Record
  NMod,Cur:Integer;
  Col:LongInt;
  Mods:PSnapMod;
  Next:PSnap;
 End;

 PCat=^TCat;
 TCat=Record
  FileN:String[20];
  Desc:String[60];
  Keys:String[48];
  CatI:Integer;
  Next:PCat;
 End;
 PFil=^TFil;
 TFil=Record
  C:PCat;
  Next:PFil;
 End;
 PCategory=^TCategory;
 TCategory=Record
  Name:String[24];
  Next:PCategory;
 End;

 PColor=^TColor;
 TColor=Record
  Code:LongInt;
  Name:String[32];
  R,G,B,ER,EG,EB,Alpha,Fin:Byte;
  Next:PColor;
 End;

 PPoly=^TPoly;
 TPoly=Record
  Next:PPoly;
  Z:LongInt;
  Col:Word;
  N,Fl:Byte;
  Owner:Integer;
  X,Y:Array[0..3] Of Integer;
 End;

 PGroup=^TGroup;
 TGroup=Record
  Id:LongInt;
  Name:String[40];
  Next:PGroup;
 End;

 PCamera=^TCamera;
 TCamera=Record
  Name:String[30];
  Persp:Boolean;
  Yaw,Pitch,Dist,Zoom,Fov:Real;
  Tgt:TVec;
  Next:PCamera;
 End;

 PKey=^TKey;
 TKey=Record
  Time:Integer;           { image de l'animation }
  Persp:Boolean;
  Yaw,Pitch,Dist,Zoom,Fov:Real;
  Tgt:TVec;
  Step:Integer;
  Next:PKey;
 End;

 TView=Record
  Persp:Boolean;
  Yaw,Pitch,Dist,Zoom,Fov:Real;
  Tgt:TVec;
  X1,Y1,X2,Y2:Integer;
  Name:String[12];
 End;

 TModelArr=Array[0..MAXMOD-1] Of TModel;
 TViewArr=Array[0..MAXVIEW-1] Of TView;

 TMenuItem=Record
  Caption:String[34];
  Shortcut:String[12];
  Cmd:Integer;
  Enabled,Checked,Separator:Boolean;
 End;

 PBind=^TBind;
 TBind=Record
  Key:Integer;            { code ASCII, ou 256 + code etendu }
  Cmd:Integer;
  Next:PBind;
 End;
 TMenu=Record
  Title:String[14];
  Items:Array[0..23] Of TMenuItem;
  ItemCount:Byte;
  X,Width:Integer;
 End;

Var
 { ecran }
 ScreenW,ScreenH:Integer;
 Palette256:Boolean;
 Running:Boolean;
 { souris / clavier }
 MX,MY,MB,OldMB:Integer;
 MHid:Integer;
 { repertoires }
 BaseDir,LibDir,PlanDir,ExtraDir,AltLibDir:String;
 PathSep:Char;
 { couleurs : liste chainee (LDConfig.ldr ou table integree) }
 ColHead,ColTail:PColor;
 NCol:Integer;
 ColCache:Array[0..255] Of PColor;
 VgaR,VgaG,VgaB:Array[0..15] Of Byte;
 CurColor:LongInt;             { code LDraw de la couleur courante }
 ColTop:Integer;
 { palette dynamique (256 couleurs) }
 GrpKey:Array[0..GRP_MAX-1] Of LongInt;
 GrpR,GrpG,GrpB:Array[0..GRP_MAX-1] Of Byte;
 GrpN:Integer;
 { bibliotheque }
 Cache:PPart;
 CacheCount:Integer;
 Epoch:LongInt;
 CatHead,CatTail:PCat;
 CatCount:Integer;
 CatList,CatListTail:PCategory;
 CatN:Integer;
 FilHead,FilTail:PFil;
 FilN:Integer;
 CatSel,CatTop,PartTop,PartSel:Integer;
 SearchStr:String[20];
 SearchEdit:Boolean;
 CurPart:String[40];
 CurPartDesc:String[60];
 { documents }
 Models:TModelArr;
 ModelCount,CurModel:Integer;
 ModEpoch:LongInt;
 DocFile:String;
 Modified:Boolean;
 GroupHead:PGroup;
 NextGroupId:LongInt;
 CamHead:PCamera;
 KeyHead:PKey;
 BindHead:PBind;
 AutoMin,BgIdx:Integer;
 ListThumbs:Boolean;
 PrefLib:String;
 LastAuto:LongInt;
 DocList,CurDoc:Pointer;
 AddMode:Boolean;
 PivotMode:Integer;
 { annuler / retablir : piles chainees }
 UndoTop,RedoTop:PSnap;
 UndoN,RedoN:Integer;
 Clip:PPiece;
 ClipN:Integer;
 { vues }
 Views:TViewArr;
 ViewCount,ActiveView:Integer;
 Tool:Integer;
 GridOn,EdgesOn,WireOn:Boolean;
 StudMode:Integer;            { 0 auto, 1 complets, 2 simples, 3 aucun }
 StudEff:Integer;
 { scene : liste chainee de polygones }
 PolyHead,PolyPool:PPoly;
 PolyN,PolyMax:LongInt;
 { camera courante }
 CamM:TMat;
 CamPos:TVec;
 CamPersp:Boolean;
 CamFocal,CamOrtho,CamCX,CamCY:Real;
 { interface }
 Menus:Array[0..MENU_COUNT-1] Of TMenu;
 MenuActive:Boolean;
 ActiveMenu,ActiveMenuItem:Integer;
 PanelSel:Integer;
 StatusMsg:String;
 InsM:TMat;
 InsValid:Boolean;
 InsX,InsY,InsZ:Real;
 NeedViews,NeedDock,NeedStatus,NeedTools:Boolean;
 PropField:Integer;
 PropText:String[16];
 PropFresh:Boolean;
 TimeTop:Integer;
 LastOpenDir:String;

{ ====================================================================== }
{ Utilitaires                                                            }
{ ====================================================================== }

{$IFDEF FPC}
Function MaxAvail:LongInt;
Begin
 MaxAvail:=MaxLongInt Div 2;
End;

Function MemAvail:LongInt;
Begin
 MemAvail:=MaxLongInt Div 2;
End;
{$ENDIF}

Function Max(A,B:LongInt):LongInt;
Begin
 If A>B Then Max:=A Else Max:=B;
End;

Function Min(A,B:LongInt):LongInt;
Begin
 If A<B Then Min:=A Else Min:=B;
End;

Function UpStr(Const S:String):String;
Var I:Integer; R:String;
Begin
 R:=S;
 For I:=1 To Length(R) Do If(R[I]>='a')And(R[I]<='z')Then R[I]:=Chr(Ord(R[I])-32);
 UpStr:=R;
End;

Function IntStr(N:LongInt):String;
Var S:String;
Begin
 Str(N,S);
 IntStr:=S;
End;

Function PadR(Const S:String;N:Integer):String;
Var R:String;
Begin
 R:=S;
 While Length(R)<N Do R:=R+' ';
 PadR:=R;
End;

Type
 PLng=^TLng;
 TLng=Record
  K,V:String[100];
  Next:PLng;
 End;

Var
 LngHead:PLng;
 Lang:Integer;

Function IsLet(C:Char):Boolean;
Begin
 IsLet:=((C>='A')And(C<='Z'))Or((C>='a')And(C<='z'))Or(C='\');
End;

{ Traduction par fragments (dictionnaire LANG\EN.LNG, cles les plus longues d'abord) }
Function TrLang(Const S:String):String;
Var I,L:Integer; R:String; P:PLng; Hit:Boolean;
Begin
 R:=''; I:=1;
 While I<=Length(S) Do Begin
  Hit:=False;
  P:=LngHead;
  While(P<>Nil)And Not Hit Do Begin
   L:=Length(P^.K);
   If(L>0)And(I+L-1<=Length(S))And(Copy(S,I,L)=P^.K)Then Begin
    If(Not(IsLet(P^.K[1])And(I>1)And IsLet(S[I-1])))
      And(Not(IsLet(P^.K[L])And(I+L<=Length(S))And IsLet(S[I+L])))Then Begin
     R:=R+P^.V; Inc(I,L); Hit:=True;
    End;
   End;
   If Not Hit Then P:=P^.Next;
  End;
  If Not Hit Then Begin R:=R+S[I]; Inc(I); End;
 End;
 TrLang:=R;
End;

{ Convertit les sequences \e \g \a ... en caracteres accentues (page 437) }
Function Fx(Const S0:String):String;
Var I:Integer; R:String; C:Char; S:String;
Begin
 If(Lang=1)And(LngHead<>Nil)Then S:=TrLang(S0) Else S:=S0;
 R:=''; I:=1;
 While I<=Length(S) Do Begin
  If(S[I]='\')And(I<Length(S))Then Begin
   C:=S[I+1];
   Case C Of
    'e':R:=R+#130; 'g':R:=R+#138; 'a':R:=R+#133; 'c':R:=R+#135;
    'h':R:=R+#136; 'o':R:=R+#147; 'u':R:=R+#151; 'i':R:=R+#140;
    'E':R:=R+#144;
   Else R:=R+S[I]+C;
   End;
   Inc(I,2);
  End
   Else Begin R:=R+S[I]; Inc(I); End;
 End;
 Fx:=R;
End;

Function RStr(X:Real;D:Integer):String;
Var S:String;
Begin
 Str(X:0:D,S);
 RStr:=S;
End;

{ Nombre pour fichier LDraw : entier si possible, sinon 4 decimales utiles }
Function FmtNum(X:Real):String;
Var S:String;
Begin
 If Abs(X-Round(X))<0.00005 Then Begin
  Str(Round(X):0,S);
  If S='-0' Then S:='0';
 End
  Else Begin
   Str(X:0:4,S);
   While(Length(S)>1)And(S[Length(S)]='0')Do Delete(S,Length(S),1);
   If S[Length(S)]='.' Then Delete(S,Length(S),1);
  End;
 FmtNum:=S;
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

Function ForceExt(Const S,E:String):String;
Var I:Integer;
Begin
 For I:=Length(S) DownTo 1 Do Begin
  If S[I]='.' Then Begin ForceExt:=Copy(S,1,I-1)+E; Exit; End;
  If(S[I]='\')Or(S[I]='/')Or(S[I]=':')Then Begin ForceExt:=S+E; Exit; End;
 End;
 ForceExt:=S+E;
End;

Function Tok(Var S:String):String;
Var I:Integer;
Begin
 I:=1;
 While(I<=Length(S))And((S[I]=' ')Or(S[I]=#9))Do Inc(I);
 Delete(S,1,I-1);
 I:=1;
 While(I<=Length(S))And(S[I]<>' ')And(S[I]<>#9)Do Inc(I);
 Tok:=Copy(S,1,I-1);
 Delete(S,1,I-1);
End;

Function NumTok(Var S:String;Var V:Real):Boolean;
Var T:String; C:Integer; L:LongInt;
Begin
 T:=Tok(S);
 If(Length(T)>2)And(T[1]='0')And((T[2]='x')Or(T[2]='X'))Then Begin
  Val('$'+Copy(T,3,20),L,C);
  V:=L;
 End
  Else Val(T,V,C);
 NumTok:=(C=0)And(T<>'');
End;

Function TrimStr(Const S:String):String;
Var A,B:Integer;
Begin
 A:=1; B:=Length(S);
 While(A<=B)And((S[A]=' ')Or(S[A]=#9)Or(S[A]=#13)Or(S[A]=#10))Do Inc(A);
 While(B>=A)And((S[B]=' ')Or(S[B]=#9)Or(S[B]=#13)Or(S[B]=#10))Do Dec(B);
 TrimStr:=Copy(S,A,B-A+1);
End;


Function LoStr(Const S:String):String;
Var I:Integer; R:String;
Begin
 R:=S;
 For I:=1 To Length(R) Do If(R[I]>='A')And(R[I]<='Z')Then R[I]:=Chr(Ord(R[I])+32);
 LoStr:=R;
End;

Function ToSep(Const S:String):String;
Var I:Integer; R:String;
Begin
 R:=S;
 For I:=1 To Length(R) Do If(R[I]='/')Or(R[I]='\')Then R[I]:=PathSep;
 ToSep:=R;
End;

Function FileOK(Const P:String):Boolean;
Var F:File;
Begin
 {$I-}
 Assign(F,P);
 Reset(F,1);
 
 If IOResult=0 Then Begin Close(F); FileOK:=True; End Else FileOK:=False;
End;

Function DirWritable(Const D:String):Boolean;
Var F:File; N:String; B:Byte; Ok:Boolean;
Begin
 N:=D+'CADBLOC.$$$';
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
 { racine d'un lecteur (X:\) : il suffit que le lecteur reponde }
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

{ Cherche un fichier (OS/2 ne tient pas compte de la casse : un seul essai) }
Function FindCI(Const Dir,Name:String;Var Res:String):Boolean;
Begin
 Res:=Dir+Name;
 FindCI:=FileOK(Res);
End;

{ ====================================================================== }
{ Souris                                                                 }
{ ====================================================================== }

Procedure MouseOff;
Begin
 If MHid=0 Then HideMouse;
 Inc(MHid);
End;

Procedure MouseOn;
Begin
 If MHid>0 Then Dec(MHid);
 If MHid=0 Then ShowMouse;
End;

Var
 LatchL,LatchR,LatchM,LatchRel:Boolean;
 LatchX,LatchY,PrevPoll:Integer;

{ Lecture de la souris ; les fronts montants sont memorises (verrou) pour ne
  pas perdre un clic bref survenu pendant un rendu long }
Procedure PollMouse;
Var X,Y,B:LongInt;
Begin
 GetMouseState(X,Y,B);
 MX:=X; MY:=Y; MB:=B;
 If((MB And 1)<>0)And((PrevPoll And 1)=0)Then Begin LatchL:=True; LatchX:=MX; LatchY:=MY; End;
 If((MB And 2)<>0)And((PrevPoll And 2)=0)Then Begin LatchR:=True; LatchX:=MX; LatchY:=MY; End;
 If((MB And 4)<>0)And((PrevPoll And 4)=0)Then Begin LatchM:=True; LatchX:=MX; LatchY:=MY; End;
 If((MB And 7)=0)And((PrevPoll And 7)<>0)Then LatchRel:=True;
 PrevPoll:=MB;
End;

Procedure ClearLatch;
Begin
 LatchL:=False; LatchR:=False; LatchM:=False; LatchRel:=False;
End;

Procedure LatchMouse;
Begin
 PollMouse;
End;

{ ====================================================================== }
{ Maths 3D                                                               }
{ ====================================================================== }

Function ArcSin(X:Real):Real;
Begin
 If X>=1 Then ArcSin:=Pi/2
 Else If X<=-1 Then ArcSin:=-Pi/2
 Else ArcSin:=ArcTan(X/Sqrt(1-X*X));
End;

Function ATan2(Y,X:Real):Real;
Begin
 If Abs(X)<EPS Then Begin
  If Y>0 Then ATan2:=Pi/2 Else If Y<0 Then ATan2:=-Pi/2 Else ATan2:=0;
 End
  Else If X>0 Then ATan2:=ArcTan(Y/X)
  Else If Y>=0 Then ATan2:=ArcTan(Y/X)+Pi
  Else ATan2:=ArcTan(Y/X)-Pi;
End;

Procedure VSet(Var V:TVec;X,Y,Z:Real);
Begin
 V.X:=X; V.Y:=Y; V.Z:=Z;
End;

Function VDot(Const A,B:TVec):Real;
Begin
 VDot:=A.X*B.X+A.Y*B.Y+A.Z*B.Z;
End;

Procedure VCross(Const A,B:TVec;Var C:TVec);
Var T:TVec;
Begin
 T.X:=A.Y*B.Z-A.Z*B.Y;
 T.Y:=A.Z*B.X-A.X*B.Z;
 T.Z:=A.X*B.Y-A.Y*B.X;
 C:=T;
End;

Procedure VNorm(Var V:TVec);
Var L:Real;
Begin
 L:=Sqrt(V.X*V.X+V.Y*V.Y+V.Z*V.Z);
 If L>EPS Then Begin V.X:=V.X/L; V.Y:=V.Y/L; V.Z:=V.Z/L; End;
End;

Procedure MatIdent(Var M:TMat);
Var I,J:Integer;
Begin
 For I:=0 To 2 Do For J:=0 To 2 Do If I=J Then M.R[I,J]:=1 Else M.R[I,J]:=0;
 M.T.X:=0; M.T.Y:=0; M.T.Z:=0;
End;

{ C = A applique apres B : v' = A.R*(B.R*v+B.T)+A.T }
Procedure MatMul(Const A,B:TMat;Var C:TMat);
Var T:TMat; I,J:Integer;
Begin
 For I:=0 To 2 Do
  For J:=0 To 2 Do
   T.R[I,J]:=A.R[I,0]*B.R[0,J]+A.R[I,1]*B.R[1,J]+A.R[I,2]*B.R[2,J];
 T.T.X:=A.R[0,0]*B.T.X+A.R[0,1]*B.T.Y+A.R[0,2]*B.T.Z+A.T.X;
 T.T.Y:=A.R[1,0]*B.T.X+A.R[1,1]*B.T.Y+A.R[1,2]*B.T.Z+A.T.Y;
 T.T.Z:=A.R[2,0]*B.T.X+A.R[2,1]*B.T.Y+A.R[2,2]*B.T.Z+A.T.Z;
 C:=T;
End;

Procedure MatApply(Const M:TMat;Const V:TVec;Var O:TVec);
Var X,Y,Z:Real;
Begin
 X:=M.R[0,0]*V.X+M.R[0,1]*V.Y+M.R[0,2]*V.Z+M.T.X;
 Y:=M.R[1,0]*V.X+M.R[1,1]*V.Y+M.R[1,2]*V.Z+M.T.Y;
 Z:=M.R[2,0]*V.X+M.R[2,1]*V.Y+M.R[2,2]*V.Z+M.T.Z;
 O.X:=X; O.Y:=Y; O.Z:=Z;
End;

Function MatDet(Const M:TMat):Real;
Begin
 MatDet:=M.R[0,0]*(M.R[1,1]*M.R[2,2]-M.R[1,2]*M.R[2,1])
        -M.R[0,1]*(M.R[1,0]*M.R[2,2]-M.R[1,2]*M.R[2,0])
        +M.R[0,2]*(M.R[1,0]*M.R[2,1]-M.R[1,1]*M.R[2,0]);
End;

{ Rotation pure autour d'un axe monde (0=X,1=Y,2=Z), angle en degres }
Procedure MatRotAxis(Axis:Integer;Deg:Real;Var M:TMat);
Var C,S,A:Real;
Begin
 A:=Deg*Pi/180;
 C:=Cos(A); S:=Sin(A);
 { valeurs exactes pour les multiples de 90 degres }
 If Abs(C)<0.0000001 Then C:=0;
 If Abs(S)<0.0000001 Then S:=0;
 If Abs(C-1)<0.0000001 Then C:=1; If Abs(C+1)<0.0000001 Then C:=-1;
 If Abs(S-1)<0.0000001 Then S:=1; If Abs(S+1)<0.0000001 Then S:=-1;
 MatIdent(M);
 Case Axis Of
  0:Begin M.R[1,1]:=C; M.R[1,2]:=-S; M.R[2,1]:=S; M.R[2,2]:=C; End;
  1:Begin M.R[0,0]:=C; M.R[0,2]:=S; M.R[2,0]:=-S; M.R[2,2]:=C; End;
 Else Begin M.R[0,0]:=C; M.R[0,1]:=-S; M.R[1,0]:=S; M.R[1,1]:=C; End;
 End;
End;

Procedure MatFromEuler(RX,RY,RZ:Real;Var M:TMat);
Var A,B,C:TMat;
Begin
 MatRotAxis(0,RX,A); MatRotAxis(1,RY,B); MatRotAxis(2,RZ,C);
 MatMul(B,A,M);
 MatMul(C,M,M);
End;

Function AngNorm(A:Real):Real;
Begin
 While A>180.0001 Do A:=A-360;
 While A<-179.9999 Do A:=A+360;
 AngNorm:=A;
End;

Procedure EulerFromMat(Const M:TMat;Var RX,RY,RZ:Real);
Var SY,AX,AY,AZ:Real;
Begin
 SY:=-M.R[2,0];
 If SY>1 Then SY:=1; If SY<-1 Then SY:=-1;
 RY:=ArcSin(SY);
 If Abs(Cos(RY))>0.0001 Then Begin
  RX:=ATan2(M.R[2,1],M.R[2,2]);
  RZ:=ATan2(M.R[1,0],M.R[0,0]);
 End
  Else Begin
   RX:=ATan2(-M.R[1,2],M.R[1,1]);
   RZ:=0;
  End;
 RX:=RX*180/Pi; RY:=RY*180/Pi; RZ:=RZ*180/Pi;
 { solution equivalente (RX+180, 180-RY, RZ+180) : on garde la plus simple }
 AX:=AngNorm(RX+180); AY:=AngNorm(180-RY); AZ:=AngNorm(RZ+180);
 If Abs(AX)+Abs(AY)+Abs(AZ)+0.001<Abs(RX)+Abs(RY)+Abs(RZ)Then Begin
  RX:=AX; RY:=AY; RZ:=AZ;
 End;
End;

Function Sgn(X:Real):Integer;
Begin
 If X<0 Then Sgn:=-1 Else Sgn:=1;
End;

{ ====================================================================== }
{ Couleurs LDraw (liste chainee)                                        }
{ ====================================================================== }

Var
 PalR,PalG,PalB:Array[0..255] Of Byte;
 GrpIdx:Array[0..GRP_MAX-1,0..NSHADE-1] Of Byte;
 CGCode:Array[0..255] Of LongInt;
 CGGrp:Array[0..255] Of Integer;
 CGTr:Array[0..255] Of Boolean;

Procedure ColFree;
Var C,N:PColor; I:Integer;
Begin
 C:=ColHead;
 While C<>Nil Do Begin N:=C^.Next; Dispose(C); C:=N; End;
 ColHead:=Nil; ColTail:=Nil; NCol:=0;
 For I:=0 To 255 Do ColCache[I]:=Nil;
End;

Procedure AddColor(Code:LongInt;Const Nm:String;R,G,B,ER,EG,EB,Alpha,Fin:Byte);
Var C:PColor;
Begin
 New(C);
 C^.Code:=Code; C^.Name:=Copy(Nm,1,32);
 C^.R:=R; C^.G:=G; C^.B:=B; C^.ER:=ER; C^.EG:=EG; C^.EB:=EB;
 C^.Alpha:=Alpha; C^.Fin:=Fin; C^.Next:=Nil;
 If ColTail=Nil Then ColHead:=C Else ColTail^.Next:=C;
 ColTail:=C;
 Inc(NCol);
End;

Procedure AddC(Code:LongInt;Const Nm:String;R,G,B:Byte;Tr:Boolean);
Begin
 If Tr Then AddColor(Code,Fx(Nm),R,G,B,R Div 2,G Div 2,B Div 2,128,0)
 Else AddColor(Code,Fx(Nm),R,G,B,R Div 2,G Div 2,B Div 2,255,0);
End;

{ Nom francais des couleurs de base (les autres gardent le nom de LDCONFIG) }
Function FrColName(Code:LongInt):String;
Begin
 Case Code Of
  0:FrColName:=Fx('Noir');
  1:FrColName:=Fx('Bleu');
  2:FrColName:=Fx('Vert');
  3:FrColName:=Fx('Turquoise fonc\e');
  4:FrColName:=Fx('Rouge');
  5:FrColName:=Fx('Rose fonc\e');
  6:FrColName:=Fx('Brun');
  7:FrColName:=Fx('Gris clair');
  8:FrColName:=Fx('Gris fonc\e');
  9:FrColName:=Fx('Bleu clair');
  10:FrColName:=Fx('Vert vif');
  11:FrColName:=Fx('Turquoise');
  12:FrColName:=Fx('Saumon');
  13:FrColName:=Fx('Rose');
  14:FrColName:=Fx('Jaune');
  15:FrColName:=Fx('Blanc');
  19:FrColName:=Fx('Beige');
  25:FrColName:=Fx('Orange');
  26:FrColName:=Fx('Magenta');
  27:FrColName:=Fx('Citron vert');
  28:FrColName:=Fx('Beige fonc\e');
  70:FrColName:=Fx('Brun rouge');
  71:FrColName:=Fx('Gris bleu clair');
  72:FrColName:=Fx('Gris bleu fonc\e');
  84:FrColName:=Fx('Chair');
  272:FrColName:=Fx('Bleu fonc\e');
  288:FrColName:=Fx('Vert fonc\e');
  320:FrColName:=Fx('Rouge fonc\e');
  484:FrColName:=Fx('Orange fonc\e');
  33:FrColName:=Fx('Bleu transp.');
  34:FrColName:=Fx('Vert transp.');
  36:FrColName:=Fx('Rouge transp.');
  43:FrColName:=Fx('Bleu clair transp.');
  46:FrColName:=Fx('Jaune transp.');
  47:FrColName:=Fx('Transparent');
 Else FrColName:='';
 End;
End;

Procedure InitColors;
Begin
 ColFree;
 AddC(0,'Noir',27,42,52,False);
 AddC(1,'Bleu',30,90,168,False);
 AddC(2,'Vert',0,133,43,False);
 AddC(3,'Turquoise fonc\e',0,143,155,False);
 AddC(4,'Rouge',196,40,27,False);
 AddC(5,'Rose fonc\e',200,112,160,False);
 AddC(6,'Brun',95,49,9,False);
 AddC(7,'Gris clair',155,161,157,False);
 AddC(8,'Gris fonc\e',109,110,92,False);
 AddC(9,'Bleu clair',180,210,228,False);
 AddC(10,'Vert vif',75,159,74,False);
 AddC(11,'Turquoise',85,165,175,False);
 AddC(12,'Saumon',242,112,94,False);
 AddC(13,'Rose',252,151,172,False);
 AddC(14,'Jaune',245,205,47,False);
 AddC(15,'Blanc',244,244,244,False);
 AddC(19,'Beige',228,205,158,False);
 AddC(25,'Orange',254,138,24,False);
 AddC(26,'Magenta',144,31,118,False);
 AddC(27,'Citron vert',187,233,11,False);
 AddC(28,'Beige fonc\e',149,138,115,False);
 AddC(70,'Brun rouge',105,64,39,False);
 AddC(71,'Gris bleu clair',163,162,164,False);
 AddC(72,'Gris bleu fonc\e',99,95,98,False);
 AddC(84,'Chair',170,125,85,False);
 AddC(272,'Bleu fonc\e',10,52,99,False);
 AddC(288,'Vert fonc\e',24,70,50,False);
 AddC(320,'Rouge fonc\e',123,46,47,False);
 AddC(484,'Orange fonc\e',160,95,52,False);
 AddC(33,'Bleu transp.',0,32,160,True);
 AddC(34,'Vert transp.',35,120,65,True);
 AddC(36,'Rouge transp.',201,26,9,True);
 AddC(43,'Bleu clair transp.',193,223,240,True);
 AddC(46,'Jaune transp.',245,205,47,True);
 AddC(47,'Transparent',252,252,252,True);
End;

Function HexVal(C:Char):Integer;
Begin
 If(C>='0')And(C<='9')Then HexVal:=Ord(C)-48
 Else If(C>='A')And(C<='F')Then HexVal:=Ord(C)-55
 Else If(C>='a')And(C<='f')Then HexVal:=Ord(C)-87
 Else HexVal:=0;
End;

Function ParseRGB(Const S:String;Var R,G,B:Byte):Boolean;
Begin
 ParseRGB:=False;
 If(Length(S)<7)Or(S[1]<>'#')Then Exit;
 R:=HexVal(S[2])*16+HexVal(S[3]);
 G:=HexVal(S[4])*16+HexVal(S[5]);
 B:=HexVal(S[6])*16+HexVal(S[7]);
 ParseRGB:=True;
End;

Function FindColor(Code:LongInt):PColor;
Var C:PColor; H:Integer;
Begin
 H:=Code And 255;
 C:=ColCache[H];
 If(C<>Nil)And(C^.Code=Code)Then Begin FindColor:=C; Exit; End;
 C:=ColHead;
 While C<>Nil Do Begin
  If C^.Code=Code Then Begin ColCache[H]:=C; FindColor:=C; Exit; End;
  C:=C^.Next;
 End;
 FindColor:=Nil;
End;

Function ColNameOf(Code:LongInt):String;
Var C:PColor;
Begin
 If Code=16 Then Begin ColNameOf:=Fx('Principale'); Exit; End;
 If Code=24 Then Begin ColNameOf:=Fx('Bord'); Exit; End;
 C:=FindColor(Code);
 If C<>Nil Then ColNameOf:=C^.Name Else ColNameOf:='#'+IntStr(Code);
End;

Function ColByIndex(I:Integer):PColor;
Var C:PColor;
Begin
 C:=ColHead;
 While(C<>Nil)And(I>0)Do Begin C:=C^.Next; Dec(I); End;
 ColByIndex:=C;
End;

{ Lecture de LDConfig.ldr : 0 !COLOUR nom CODE n VALUE #RRGGBB EDGE #RRGGBB [ALPHA n] [CHROME ...] }
Function LoadLDConfig(Const Path:String):Boolean;
Var F:Text; L,T,Nm:String; Code:LongInt; R,G,B,ER,EG,EB,Al,Fin:Byte; V:Real; Cd:Integer; N:Integer;
Begin
 LoadLDConfig:=False;
 {$I-}
 Assign(F,Path); Reset(F);
 
 If IOResult<>0 Then Exit;
 ColFree;
 While Not Eof(F) Do Begin
  {$I-}ReadLn(F,L);
  If IOResult<>0 Then L:='';
  L:=TrimStr(L);
  If Copy(L,1,1)='0' Then Begin
   Tok(L);
   T:=Tok(L);
   If UpStr(T)='!COLOUR' Then Begin
    Nm:=Tok(L);
    Code:=-1; R:=128; G:=128; B:=128; ER:=0; EG:=0; EB:=0; Al:=255; Fin:=0;
    Repeat
     T:=UpStr(Tok(L));
     If T='CODE' Then Begin NumTok(L,V); Code:=Round(V); End
     Else If T='VALUE' Then ParseRGB(Tok(L),R,G,B)
     Else If T='EDGE' Then ParseRGB(Tok(L),ER,EG,EB)
     Else If T='ALPHA' Then Begin NumTok(L,V); Al:=Round(V); End
     Else If T='CHROME' Then Fin:=Fin Or FN_CHROME
     Else If T='PEARLESCENT' Then Fin:=Fin Or FN_PEARL
     Else If T='RUBBER' Then Fin:=Fin Or FN_RUBBER
     Else If T='MATTE_METALLIC' Then Fin:=Fin Or FN_MATTE
     Else If T='METAL' Then Fin:=Fin Or FN_METAL;
    Until T='';
    If Code>=0 Then Begin
     For N:=1 To Length(Nm) Do If Nm[N]='_' Then Nm[N]:=' ';
     If FrColName(Code)<>'' Then Nm:=FrColName(Code);
     AddColor(Code,Nm,R,G,B,ER,EG,EB,Al,Fin);
    End;
   End;
  End;
 End;
 Close(F);
 LoadLDConfig:=NCol>0;
 If NCol=0 Then InitColors;
End;

{ Couleur d'un code LDraw (table, ou couleur directe 0x2RRGGBB) }
Procedure ColInfo(Code:LongInt;Var R,G,B:Byte;Var Tr:Boolean;Var Fin:Byte);
Var C:PColor; V:LongInt;
Begin
 Tr:=False; Fin:=0;
 If Code>=$2000000 Then Begin
  V:=Code And $FFFFFF;
  If Code>=$3000000 Then Begin
   R:=((V Shr 20) And 15)*17; G:=((V Shr 16) And 15)*17; B:=((V Shr 12) And 15)*17;
  End
   Else Begin
    R:=(V Shr 16) And 255; G:=(V Shr 8) And 255; B:=V And 255;
   End;
  Exit;
 End;
 C:=FindColor(Code);
 If C=Nil Then Begin R:=155; G:=161; B:=157; Exit; End;
 R:=C^.R; G:=C^.G; B:=C^.B; Tr:=C^.Alpha<255; Fin:=C^.Fin;
End;

Procedure InitVga;
Const
 R:Array[0..15] Of Byte=(0,0,0,0,170,170,170,170,85,85,85,85,255,255,255,255);
 G:Array[0..15] Of Byte=(0,0,170,170,0,0,85,170,85,85,255,255,85,85,255,255);
 B:Array[0..15] Of Byte=(0,170,0,170,0,170,0,170,85,255,85,255,85,255,85,255);
Var I:Integer;
Begin
 For I:=0 To 15 Do Begin VgaR[I]:=R[I]; VgaG[I]:=G[I]; VgaB[I]:=B[I]; End;
End;

Function NearVga(R,G,B:Integer):Integer;
Var I,Best:Integer; D,BD:LongInt;
Begin
 Best:=0; BD:=2000000000;
 For I:=0 To 15 Do Begin
  D:=Sqr(LongInt(R)-VgaR[I])*3+Sqr(LongInt(G)-VgaG[I])*4+Sqr(LongInt(B)-VgaB[I])*2;
  If D<BD Then Begin BD:=D; Best:=I; End;
 End;
 NearVga:=Best;
End;

{ Palette dynamique : chaque couleur (RVB + finition) utilisee dans une scene
  recoit 6 entrees (nuances) parmi 32 groupes ; au-dela, le groupe le plus proche. }
Procedure SlotReset;
Var I:Integer;
Begin
 GrpN:=0;
 For I:=0 To 255 Do Begin CGCode[I]:=-1; CGGrp[I]:=0; CGTr[I]:=False; End;
End;

Procedure SetPal(Idx,R,G,B:Integer);
Begin
 If R>255 Then R:=255; If G>255 Then G:=255; If B>255 Then B:=255;
 If R<0 Then R:=0; If G<0 Then G:=0; If B<0 Then B:=0;
 PalR[Idx]:=R; PalG[Idx]:=G; PalB[Idx]:=B;
 If Palette256 Then SetRGBPalette(Idx,R,G,B);
End;

Function GroupFor(R,G,B,Fin:Integer):Integer;
Const
 SFN:Array[0..NSHADE-1] Of Real=(0.40,0.56,0.72,0.87,1.0,1.16);
 SFM:Array[0..NSHADE-1] Of Real=(0.22,0.45,0.72,1.0,1.28,1.6);
 SFP:Array[0..NSHADE-1] Of Real=(0.50,0.65,0.80,0.95,1.1,1.32);
 SFR:Array[0..NSHADE-1] Of Real=(0.58,0.68,0.80,0.90,1.0,1.08);
Var K:LongInt; I,G2,S:Integer; D,BD:LongInt; F:Real;
Begin
 K:=(LongInt(Fin) Shl 24) Or (LongInt(R) Shl 16) Or (LongInt(G) Shl 8) Or B;
 For I:=0 To GrpN-1 Do If GrpKey[I]=K Then Begin GroupFor:=I; Exit; End;
 If GrpN>=GRP_MAX Then Begin
  G2:=0; BD:=2000000000;
  For I:=0 To GrpN-1 Do Begin
   D:=Sqr(LongInt(R)-GrpR[I])+Sqr(LongInt(G)-GrpG[I])+Sqr(LongInt(B)-GrpB[I]);
   If D<BD Then Begin BD:=D; G2:=I; End;
  End;
  GroupFor:=G2;
  Exit;
 End;
 G2:=GrpN; Inc(GrpN);
 GrpKey[G2]:=K; GrpR[G2]:=R; GrpG[G2]:=G; GrpB[G2]:=B;
 For S:=0 To NSHADE-1 Do Begin
  If(Fin And(FN_CHROME Or FN_METAL))<>0 Then F:=SFM[S]
  Else If(Fin And(FN_PEARL Or FN_MATTE))<>0 Then F:=SFP[S]
  Else If(Fin And FN_RUBBER)<>0 Then F:=SFR[S]
  Else F:=SFN[S];
  If Palette256 Then Begin
   SetPal(16+G2*NSHADE+S,Round(R*F),Round(G*F),Round(B*F));
   GrpIdx[G2,S]:=16+G2*NSHADE+S;
  End
   Else GrpIdx[G2,S]:=NearVga(Round(R*F),Round(G*F),Round(B*F));
 End;
 GroupFor:=G2;
End;

{ Groupe de nuances d'un code couleur (avec cache) ; Tr = translucide }
Function ColGroup(Code:LongInt;Var Tr:Boolean):Integer;
Var H,G:Integer; R,Gc,B,Fin:Byte; T:Boolean;
Begin
 H:=Code And 255;
 If CGCode[H]=Code Then Begin Tr:=CGTr[H]; ColGroup:=CGGrp[H]; Exit; End;
 ColInfo(Code,R,Gc,B,T,Fin);
 G:=GroupFor(R,Gc,B,Fin);
 CGCode[H]:=Code; CGGrp[H]:=G; CGTr[H]:=T;
 Tr:=T; ColGroup:=G;
End;

{ Entree de palette d'interface (apercus de couleurs) }
Function UIColor(Slot,R,G,B:Integer):Integer;
Begin
 If Palette256 Then Begin
  If Slot>=UI_SLOTS Then Slot:=UI_SLOTS-1;
  SetPal(UI_BASE+Slot,R,G,B);
  UIColor:=UI_BASE+Slot;
 End
  Else UIColor:=NearVga(R,G,B);
End;

{ Couleur d'apercu d'un code LDraw (nuance 1.0) dans l'entree d'interface Slot }
Function UICode(Slot:Integer;Code:LongInt):Integer;
Var R,G,B,Fin:Byte; Tr:Boolean;
Begin
 If Code=16 Then Begin R:=170; G:=170; B:=170; End
 Else ColInfo(Code,R,G,B,Tr,Fin);
 UICode:=UIColor(Slot,R,G,B);
End;

Procedure SetupPalette;
Var C:Integer;
Begin
 InitVga;
 { gris d'OS/2 pour le fond de l'interface (7) et les ombres (8) }
 VgaR[7]:=204; VgaG[7]:=204; VgaB[7]:=204;
 VgaR[8]:=128; VgaG[8]:=128; VgaB[8]:=128;
 For C:=0 To 15 Do SetPal(C,VgaR[C],VgaG[C],VgaB[C]);
 SlotReset;
End;

{ ====================================================================== }
{ Primitives d'interface                                                 }
{ ====================================================================== }

Procedure Box(X1,Y1,X2,Y2,C:Integer);
Begin
 SetFillStyle(SolidFill,C);
 Bar(X1,Y1,X2,Y2);
End;

Procedure TxtOut(X,Y:Integer;Const S:String;C:Integer);
Begin
 SetColor(C);
 OutTextXY(X,Y,S);
End;

Procedure TxtF(X,Y:Integer;Const S:String;C:Integer);
Begin
 SetColor(C);
 OutTextXY(X,Y,Fx(S));
End;

Procedure Bevel(X1,Y1,X2,Y2:Integer;Raised:Boolean);
Var A,B:Integer;
Begin
 If Raised Then Begin A:=UI_HI; B:=UI_SH; End Else Begin A:=UI_SH; B:=UI_HI; End;
 SetColor(A);
 Line(X1,Y1,X2-1,Y1); Line(X1,Y1,X1,Y2-1);
 SetColor(B);
 Line(X2,Y1,X2,Y2); Line(X1,Y2,X2,Y2);
End;

Procedure Raised(X1,Y1,X2,Y2:Integer);
Begin
 Box(X1,Y1,X2,Y2,UI_BG);
 Bevel(X1,Y1,X2,Y2,True);
End;

Procedure Sunken(X1,Y1,X2,Y2,C:Integer);
Begin
 Box(X1,Y1,X2,Y2,C);
 Bevel(X1,Y1,X2,Y2,False);
End;

Procedure DrawBtn(X,Y,W,H:Integer;Const Cap:String;Down:Boolean);
Var S:String; TX:Integer;
Begin
 Box(X,Y,X+W-1,Y+H-1,UI_BG);
 Bevel(X,Y,X+W-1,Y+H-1,Not Down);
 S:=Fx(Cap);
 TX:=X+(W-TextWidth(S)) Div 2;
 If Down Then Begin Inc(TX); End;
 TxtOut(TX,Y+(H-8) Div 2+Ord(Down),S,UI_DK);
End;

Procedure DrawWin(X,Y,W,H:Integer;Const Title:String);
Begin
 Box(X,Y,X+W-1,Y+H-1,UI_BG);
 Bevel(X,Y,X+W-1,Y+H-1,True);
 Bevel(X+1,Y+1,X+W-2,Y+H-2,True);
 Box(X+3,Y+3,X+W-4,Y+16,UI_SEL);
 TxtOut(X+8,Y+6,Fx(Title),15);
End;

Function InRect(PX,PY,X,Y,W,H:Integer):Boolean;
Begin
 InRect:=(PX>=X)And(PX<X+W)And(PY>=Y)And(PY<Y+H);
End;

{ Barre de defilement verticale (largeur 12) }
Procedure DrawVScroll(X,Y,H,Top,Count,Vis:Integer);
Var TH,TY,Rng:Integer;
Begin
 Box(X,Y,X+11,Y+H-1,UI_BG);
 Box(X,Y+12,X+11,Y+H-13,8);
 Raised(X,Y,X+11,Y+11);
 Raised(X,Y+H-12,X+11,Y+H-1);
 SetColor(UI_DK);
 Line(X+3,Y+7,X+8,Y+7); Line(X+4,Y+6,X+7,Y+6); Line(X+5,Y+5,X+6,Y+5);
 Line(X+3,Y+H-8,X+8,Y+H-8); Line(X+4,Y+H-7,X+7,Y+H-7); Line(X+5,Y+H-6,X+6,Y+H-6);
 If Count>Vis Then Begin
  Rng:=H-24;
  TH:=LongInt(Rng)*Vis Div Count; If TH<8 Then TH:=8;
  TY:=Y+12+LongInt(Rng-TH)*Top Div (Count-Vis);
  Raised(X,TY,X+11,TY+TH-1);
 End;
End;

{ Retourne le nouveau Top apres un clic en (PY) sur la barre }
Function VScrollClick(Y,H,Top,Count,Vis,PY:Integer):Integer;
Var N:Integer;
Begin
 N:=Top;
 If PY<Y+12 Then Dec(N)
 Else If PY>=Y+H-12 Then Inc(N)
 Else Begin
  If Count>Vis Then Begin
   N:=LongInt(PY-Y-12)*(Count-Vis) Div Max(1,H-24);
  End;
 End;
 If N>Count-Vis Then N:=Count-Vis;
 If N<0 Then N:=0;
 VScrollClick:=N;
End;

{ Sauvegarde / restauration de zone ecran }
Type
 TSave=Record
  P:Pointer;
  Sz:LongInt;
  X1,Y1,X2,Y2:Integer;
 End;

Procedure SaveRect(Var S:TSave;X1,Y1,X2,Y2:Integer);
Var Sz:LongInt;
Begin
 S.P:=Nil; S.Sz:=0;
 If X1<0 Then X1:=0; If Y1<0 Then Y1:=0;
 If X2>ScreenW-1 Then X2:=ScreenW-1;
 If Y2>ScreenH-1 Then Y2:=ScreenH-1;
 S.X1:=X1; S.Y1:=Y1; S.X2:=X2; S.Y2:=Y2;
 Sz:=ImageSize(X1,Y1,X2,Y2);
 If Sz<=0 Then Exit;
 If MaxAvail<Sz+8192 Then Exit;
 GetMem(S.P,Sz);
 S.Sz:=Sz;
 GetImage(X1,Y1,X2,Y2,S.P^);
End;

{ Retourne False si la zone n'etait pas sauvegardee (redessin complet requis) }
Function RestoreRect(Var S:TSave):Boolean;
Begin
 RestoreRect:=False;
 If S.P=Nil Then Exit;
 PutImage(S.X1,S.Y1,S.P^,NormalPut);
 FreeMem(S.P,S.Sz);
 S.P:=Nil;
 RestoreRect:=True;
End;

{ ====================================================================== }
{ Bibliotheque de pieces : lecture des fichiers LDraw (.DAT)             }
{ ====================================================================== }

Procedure FreePrims(Q:PPrim);
Var N:PPrim;
Begin
 While Q<>Nil Do Begin N:=Q^.Next; Dispose(Q); Q:=N; End;
End;

Procedure FlushCache;
Var P,N:PPart;
Begin
 P:=Cache;
 While P<>Nil Do Begin
  N:=P^.Next;
  FreePrims(P^.Prims);
  FreePrims(P^.Flat);
  Dispose(P);
  P:=N;
 End;
 Cache:=Nil;
 CacheCount:=0;
 Inc(Epoch);
End;

{ Dispositions acceptees : racine a plat, parts\, p\, p\48\, p\8\, parts\s\
  (bibliotheque LDraw officielle) ; AltLibDir = autre racine LDraw (LDRAWDIR). }
Type
 TRootDirs=Record
  Root,Parts,P,S,Models:String;
 End;

Var
 RootDirs:Array[0..1] Of TRootDirs;

{ Sous-dossier existant sans tenir compte de la casse ('' s'il n'existe pas) }
Function SubDirCI(Const Root,Nm:String):String;
Begin
 SubDirCI:='';
 If DirOK(Root+Nm)Then SubDirCI:=Root+Nm+PathSep
 Else If DirOK(Root+LoStr(Nm))Then SubDirCI:=Root+LoStr(Nm)+PathSep
 Else If DirOK(Root+UpStr(Nm))Then SubDirCI:=Root+UpStr(Nm)+PathSep;
End;

Procedure ResolveRoot(I:Integer;Const Root:String);
Var P:String;
Begin
 RootDirs[I].Root:=Root;
 RootDirs[I].Parts:=''; RootDirs[I].P:=''; RootDirs[I].S:=''; RootDirs[I].Models:='';
 If Root='' Then Exit;
 RootDirs[I].Parts:=SubDirCI(Root,'PARTS');
 RootDirs[I].P:=SubDirCI(Root,'P');
 RootDirs[I].Models:=SubDirCI(Root,'MODELS');
 RootDirs[I].S:=SubDirCI(Root,'S');
 If(RootDirs[I].S='')And(RootDirs[I].Parts<>'')Then RootDirs[I].S:=SubDirCI(RootDirs[I].Parts,'S');
End;

Function FindUnder(I:Integer;Const N:String;Var Res:String):Boolean;
Begin
 FindUnder:=True;
 If FindCI(RootDirs[I].Root,N,Res)Then Exit;
 If(RootDirs[I].Parts<>'')And FindCI(RootDirs[I].Parts,N,Res)Then Exit;
 If(RootDirs[I].P<>'')And FindCI(RootDirs[I].P,N,Res)Then Exit;
 If(RootDirs[I].Models<>'')And FindCI(RootDirs[I].Models,N,Res)Then Exit;
 If(RootDirs[I].S<>'')And(Length(N)>2)And(UpCase(N[1])='S')And(N[2]=PathSep)Then
  If FindCI(RootDirs[I].S,Copy(N,3,255),Res)Then Exit;
 FindUnder:=False;
End;

Function FindPartFile(Const Name:String;Var Res:String):Boolean;
Var N:String;
Begin
 N:=ToSep(Name);
 FindPartFile:=True;
 If FindUnder(0,N,Res)Then Exit;
 If(AltLibDir<>'')And FindUnder(1,N,Res)Then Exit;
 If(ExtraDir<>'')And FindCI(ExtraDir,N,Res)Then Exit;
 FindPartFile:=False;
End;

Function GetPart(Const Name:String;Depth:Integer):PPart; Forward;

Function NewPrim(P:PPart;Kind:Byte):PPrim;
Var Q:PPrim;
Begin
 New(Q);
 FillChar(Q^,SizeOf(TPrim),0);
 Q^.Kind:=Kind;
 If P^.Tail=Nil Then P^.Prims:=Q Else P^.Tail^.Next:=Q;
 P^.Tail:=Q;
 NewPrim:=Q;
End;

Procedure ParseLine(P:PPart;Line:String;Var Cert,CW,InvNext:Boolean;Depth:Integer);
Var
 T,F:String;
 Typ,I:Integer;
 Q:PPrim;
 Col:Real;
 N:Integer;
 Ok:Boolean;
 Pt:Array[0..3] Of TVec;
 Cl:Byte;
Begin
 Line:=TrimStr(Line);
 If Line='' Then Exit;
 T:=Tok(Line);
 If Length(T)<>1 Then Exit;
 Typ:=Ord(T[1])-48;
 If Typ=0 Then Begin
  T:=UpStr(Tok(Line));
  If T='BFC' Then Begin
   Repeat
    T:=UpStr(Tok(Line));
    If T='CERTIFY' Then Cert:=True
    Else If T='NOCERTIFY' Then Cert:=False
    Else If T='CCW' Then CW:=False
    Else If T='CW' Then CW:=True
    Else If T='INVERTNEXT' Then InvNext:=True;
   Until T='';
  End;
  Exit;
 End;
 If(Typ<1)Or(Typ>5)Then Exit;
 If Cert Then Begin If CW Then Cl:=2 Else Cl:=1; End Else Cl:=0;
 If Not NumTok(Line,Col)Then Exit;
 Case Typ Of
  1:Begin
   Q:=NewPrim(P,PK_REF);
   Q^.Col:=Round(Col);
   If Not NumTok(Line,Q^.M.T.X)Then Begin Q^.Kind:=0; Exit; End;
   NumTok(Line,Q^.M.T.Y); NumTok(Line,Q^.M.T.Z);
   For I:=0 To 2 Do Begin
    NumTok(Line,Q^.M.R[I,0]); NumTok(Line,Q^.M.R[I,1]); NumTok(Line,Q^.M.R[I,2]);
   End;
   F:=UpStr(TrimStr(Line));
   Q^.Inv:=InvNext; InvNext:=False;
   If MatDet(Q^.M)<0 Then Q^.Cull:=1;
   If F='STUD.DAT' Then Q^.Kind:=PK_STUD
   Else Begin
    Q^.Ref:=GetPart(F,Depth+1);
    If Q^.Ref=Nil Then Q^.Kind:=0;
   End;
  End;
  2,3,4,5:Begin
   N:=Typ;
   If Typ=5 Then N:=4;
   Ok:=True;
   For I:=0 To N-1 Do Begin
    Ok:=Ok And NumTok(Line,Pt[I].X) And NumTok(Line,Pt[I].Y) And NumTok(Line,Pt[I].Z);
   End;
   If Not Ok Then Exit;
   If Typ=5 Then Q:=NewPrim(P,PK_OPT) Else Q:=NewPrim(P,Typ);
   Q^.Col:=Round(Col);
   Q^.Cull:=Cl;
   For I:=0 To N-1 Do Q^.P[I]:=Pt[I];
  End;
 End;
 If Typ<>1 Then InvNext:=False;
End;

{ Fusionne un point dans une boite }
Procedure BoxAdd(Var Mn,Mx:TVec;Const V:TVec);
Begin
 If V.X<Mn.X Then Mn.X:=V.X; If V.X>Mx.X Then Mx.X:=V.X;
 If V.Y<Mn.Y Then Mn.Y:=V.Y; If V.Y>Mx.Y Then Mx.Y:=V.Y;
 If V.Z<Mn.Z Then Mn.Z:=V.Z; If V.Z>Mx.Z Then Mx.Z:=V.Z;
End;

Procedure BoxEmpty(Var Mn,Mx:TVec);
Begin
 VSet(Mn,1E9,1E9,1E9); VSet(Mx,-1E9,-1E9,-1E9);
End;

Function BoxIsEmpty(Const Mn,Mx:TVec):Boolean;
Begin
 BoxIsEmpty:=Mn.X>Mx.X;
End;

{ Ajoute les 8 coins de la boite (Mn,Mx) transformes par M }
Procedure BoxAddXf(Var Mn,Mx:TVec;Const M:TMat;Const A,B:TVec);
Var I:Integer; V,O:TVec;
Begin
 If BoxIsEmpty(A,B)Then Exit;
 For I:=0 To 7 Do Begin
  If I And 1=0 Then V.X:=A.X Else V.X:=B.X;
  If I And 2=0 Then V.Y:=A.Y Else V.Y:=B.Y;
  If I And 4=0 Then V.Z:=A.Z Else V.Z:=B.Z;
  MatApply(M,V,O);
  BoxAdd(Mn,Mx,O);
 End;
End;

Procedure CalcBBox(P:PPart);
Var Q:PPrim; I,N:Integer; A,B:TVec;
Begin
 If P^.BBox Then Exit;
 P^.BBox:=True;
 BoxEmpty(P^.AMin,P^.AMax);
 BoxEmpty(P^.BMin,P^.BMax);
 Q:=P^.Prims;
 While Q<>Nil Do Begin
  Case Q^.Kind Of
   PK_LINE,PK_TRI,PK_QUAD,PK_OPT:Begin
    N:=Q^.Kind; If(N=PK_LINE)Or(N=PK_OPT)Then N:=2;
    For I:=0 To N-1 Do Begin
     BoxAdd(P^.AMin,P^.AMax,Q^.P[I]);
     If(Q^.Kind=PK_TRI)Or(Q^.Kind=PK_QUAD)Then BoxAdd(P^.BMin,P^.BMax,Q^.P[I]);
    End;
   End;
   PK_REF:If Q^.Ref<>Nil Then Begin
    CalcBBox(Q^.Ref);
    BoxAddXf(P^.AMin,P^.AMax,Q^.M,Q^.Ref^.AMin,Q^.Ref^.AMax);
    If Not BoxIsEmpty(Q^.Ref^.BMin,Q^.Ref^.BMax)Then
     BoxAddXf(P^.BMin,P^.BMax,Q^.M,Q^.Ref^.BMin,Q^.Ref^.BMax);
   End;
   PK_STUD:Begin
    VSet(A,-6,-4,-6); VSet(B,6,0,6);
    BoxAddXf(P^.AMin,P^.AMax,Q^.M,A,B);
   End;
  End;
  Q:=Q^.Next;
 End;
 If BoxIsEmpty(P^.AMin,P^.AMax)Then Begin
  VSet(P^.AMin,0,0,0); VSet(P^.AMax,0,0,0);
 End;
 If BoxIsEmpty(P^.BMin,P^.BMax)Then Begin
  P^.BMin:=P^.AMin; P^.BMax:=P^.AMax;
 End;
End;

Function GetPart(Const Name:String;Depth:Integer):PPart;
Var
 P:PPart;
 N,Path,Line:String;
 F:Text;
 Cert,CW,InvNext:Boolean;
Begin
 GetPart:=Nil;
 N:=UpStr(ToSep(TrimStr(Name)));
 If N='' Then Exit;
 P:=Cache;
 While P<>Nil Do Begin
  If P^.Name=N Then Begin
   If P^.Found Then GetPart:=P;
   Exit;
  End;
  P:=P^.Next;
 End;
 If Depth>24 Then Exit;
 New(P);
 FillChar(P^,SizeOf(TPart),0);
 P^.Name:=Copy(N,1,40);
 P^.Next:=Cache; Cache:=P; Inc(CacheCount);
 If Not FindPartFile(N,Path)Then Exit;
 {$I-}
 Assign(F,Path);
 Reset(F);
 
 If IOResult<>0 Then Exit;
 P^.Found:=True;
 Cert:=False; CW:=False; InvNext:=False;
 While Not Eof(F) Do Begin
  {$I-}ReadLn(F,Line);
  If IOResult<>0 Then Line:='';
  ParseLine(P,Line,Cert,CW,InvNext,Depth);
 End;
 Close(F);
 GetPart:=P;
End;

{ Aplatit la piece : copie toute la geometrie des sous-fichiers dans P^.Flat,
  transformee, avec couleur heritee et sens d'enroulement corriges.
  Le rendu ne parcourt plus que cette liste (aucune recursion). }
Procedure FlatAppend(P:PPart;G:PPrim);
Begin
 G^.Next:=Nil;
 If P^.FlatTail=Nil Then P^.Flat:=G Else P^.FlatTail^.Next:=G;
 P^.FlatTail:=G;
End;

Procedure FlattenPart(P:PPart);
Var Q,F,G:PPrim; Flip:Boolean; I,N:Integer;
Begin
 If P^.Flattened Then Exit;
 P^.Flattened:=True;
 Q:=P^.Prims;
 While Q<>Nil Do Begin
  Case Q^.Kind Of
   PK_LINE,PK_TRI,PK_QUAD,PK_OPT,PK_STUD:Begin
    New(G); G^:=Q^;
    If Q^.Kind=PK_STUD Then Begin
     G^.Cull:=Ord((Q^.Cull=1)<>Q^.Inv); G^.Inv:=False;
    End;
    FlatAppend(P,G);
   End;
   PK_REF:If Q^.Ref<>Nil Then Begin
    FlattenPart(Q^.Ref);
    Flip:=(Q^.Cull=1)<>Q^.Inv;
    F:=Q^.Ref^.Flat;
    While F<>Nil Do Begin
     New(G); G^:=F^;
     If F^.Kind=PK_STUD Then Begin
      MatMul(Q^.M,F^.M,G^.M);
      G^.Cull:=Ord((F^.Cull=1)<>Flip);
      G^.Inv:=False;
     End
      Else Begin
       N:=4;
       If F^.Kind=PK_LINE Then N:=2 Else If F^.Kind=PK_TRI Then N:=3;
       For I:=0 To N-1 Do MatApply(Q^.M,F^.P[I],G^.P[I]);
       If Flip Then Begin
        If F^.Cull=1 Then G^.Cull:=2 Else If F^.Cull=2 Then G^.Cull:=1;
       End;
      End;
     If F^.Col=16 Then G^.Col:=Q^.Col;
     FlatAppend(P,G);
     F:=F^.Next;
    End;
   End;
  End;
  Q:=Q^.Next;
 End;
End;

{ ====================================================================== }
{ Catalogue des pieces (listes chainees)                                 }
{ ====================================================================== }

Procedure FreeFiltered;
Var F,N:PFil;
Begin
 F:=FilHead;
 While F<>Nil Do Begin N:=F^.Next; Dispose(F); F:=N; End;
 FilHead:=Nil; FilTail:=Nil; FilN:=0;
End;

Procedure FreeCategories;
Var C,N:PCategory;
Begin
 C:=CatList;
 While C<>Nil Do Begin N:=C^.Next; Dispose(C); C:=N; End;
 CatList:=Nil; CatListTail:=Nil; CatN:=0;
End;

Procedure FreeCatalog;
Var C,N:PCat;
Begin
 FreeFiltered;
 C:=CatHead;
 While C<>Nil Do Begin N:=C^.Next; Dispose(C); C:=N; End;
 CatHead:=Nil; CatTail:=Nil; CatCount:=0;
End;

Procedure AddCatalog(Const Fn,Desc,Cat,Keys:String);
Var C:PCat;
Begin
 New(C);
 C^.FileN:=Copy(Fn,1,20);
 C^.Desc:=Copy(TrimStr(Desc),1,60);
 C^.Keys:=Copy(Cat+' '+Keys,1,48);
 C^.CatI:=0;
 C^.Next:=Nil;
 If CatTail=Nil Then CatHead:=C Else CatTail^.Next:=C;
 CatTail:=C;
 Inc(CatCount);
End;

Function FirstWord(Const D:String):String;
Var I:Integer; S:String;
Begin
 I:=1;
 While(I<=Length(D))And(D[I] In ['~','_','=','|',' '])Do Inc(I);
 S:='';
 While(I<=Length(D))And(D[I]<>' ')Do Begin S:=S+D[I]; Inc(I); End;
 If S='' Then S:='Divers';
 FirstWord:=Copy(S,1,24);
End;

{ Tri fusion d'une liste chainee de pieces (ordre des descriptions) }
Function MergeCat(A,B:PCat):PCat;
Var H,T:PCat;
Begin
 H:=Nil; T:=Nil;
 While(A<>Nil)And(B<>Nil)Do Begin
  If A^.Desc<=B^.Desc Then Begin
   If T=Nil Then H:=A Else T^.Next:=A;
   T:=A; A:=A^.Next;
  End
   Else Begin
    If T=Nil Then H:=B Else T^.Next:=B;
    T:=B; B:=B^.Next;
   End;
 End;
 If A<>Nil Then Begin If T=Nil Then H:=A Else T^.Next:=A; End
 Else If B<>Nil Then Begin If T=Nil Then H:=B Else T^.Next:=B; End;
 MergeCat:=H;
End;

Function SortCatList(L:PCat):PCat;
Var Slow,Fast,B:PCat;
Begin
 If(L=Nil)Or(L^.Next=Nil)Then Begin SortCatList:=L; Exit; End;
 Slow:=L; Fast:=L^.Next;
 While(Fast<>Nil)And(Fast^.Next<>Nil)Do Begin Slow:=Slow^.Next; Fast:=Fast^.Next^.Next; End;
 B:=Slow^.Next; Slow^.Next:=Nil;
 SortCatList:=MergeCat(SortCatList(L),SortCatList(B));
End;

Procedure SortCatalog;
Var C:PCat;
Begin
 CatHead:=SortCatList(CatHead);
 CatTail:=CatHead;
 While(CatTail<>Nil)And(CatTail^.Next<>Nil)Do CatTail:=CatTail^.Next;
End;

Function CatNameAt(I:Integer):String;
Var C:PCategory;
Begin
 C:=CatList;
 While(C<>Nil)And(I>0)Do Begin C:=C^.Next; Dec(I); End;
 If C=Nil Then CatNameAt:='' Else CatNameAt:=C^.Name;
End;

Function CatIndexOf(Const N:String):Integer;
Var C:PCategory; I:Integer;
Begin
 C:=CatList; I:=0;
 While C<>Nil Do Begin
  If C^.Name=N Then Begin CatIndexOf:=I; Exit; End;
  C:=C^.Next; Inc(I);
 End;
 CatIndexOf:=-1;
End;

Procedure AddCategory(Const N:String);
Var C,P,Q:PCategory;
Begin
 New(C); C^.Name:=Copy(N,1,24); C^.Next:=Nil;
 { insertion triee (la categorie 0 reste en tete) }
 P:=CatList;
 If P=Nil Then Begin CatList:=C; CatListTail:=C; Inc(CatN); Exit; End;
 Q:=P;
 While(Q^.Next<>Nil)And(Q^.Next^.Name<C^.Name)Do Q:=Q^.Next;
 C^.Next:=Q^.Next; Q^.Next:=C;
 Inc(CatN);
End;

{ Categories : 0 !CATEGORY du fichier, sinon premier mot de la description }
Procedure BuildCategories;
Var C:PCat; W:String;
Begin
 FreeCategories;
 AddCategory(Fx('Toutes les pi\gces'));
 C:=CatHead;
 While C<>Nil Do Begin
  W:=Copy(C^.Keys,1,Pos(' ',C^.Keys+' ')-1);
  If W='' Then W:=FirstWord(C^.Desc);
  If CatIndexOf(W)<0 Then AddCategory(W);
  C:=C^.Next;
 End;
 C:=CatHead;
 While C<>Nil Do Begin
  W:=Copy(C^.Keys,1,Pos(' ',C^.Keys+' ')-1);
  If W='' Then W:=FirstWord(C^.Desc);
  C^.CatI:=CatIndexOf(W);
  If C^.CatI<0 Then C^.CatI:=0;
  C:=C^.Next;
 End;
End;

Procedure RefilterParts;
Var C:PCat; S,D:String; Ok:Boolean; F:PFil;
Begin
 FreeFiltered;
 S:=UpStr(SearchStr);
 C:=CatHead;
 While C<>Nil Do Begin
  Ok:=True;
  If(CatSel<>0)And(C^.CatI<>CatSel)Then Ok:=False;
  If Ok And(S<>'')Then Begin
   D:=UpStr(C^.Desc+' '+C^.FileN+' '+C^.Keys);
   If Pos(S,D)=0 Then Ok:=False;
  End;
  If Ok Then Begin
   New(F); F^.C:=C; F^.Next:=Nil;
   If FilTail=Nil Then FilHead:=F Else FilTail^.Next:=F;
   FilTail:=F; Inc(FilN);
  End;
  C:=C^.Next;
 End;
 PartTop:=0;
 PartSel:=-1;
End;

Function FilAt(I:Integer):PCat;
Var F:PFil;
Begin
 F:=FilHead;
 While(F<>Nil)And(I>0)Do Begin F:=F^.Next; Dec(I); End;
 If F=Nil Then FilAt:=Nil Else FilAt:=F^.C;
End;

{ Lit l'en-tete d'un fichier .DAT : description, categorie, mots-cles.
  Retourne False si c'est une sous-piece / primitive / piece obsolete. }
Function ReadHeader(Const Path:String;Var Desc,Cat,Keys:String):Boolean;
Var F:Text; L,T:String; N:Integer; Org:String;
Begin
 ReadHeader:=False;
 Desc:=''; Cat:=''; Keys:=''; Org:='';
 {$I-}
 Assign(F,Path); Reset(F);
 
 If IOResult<>0 Then Exit;
 N:=0;
 While(Not Eof(F))And(N<30)Do Begin
  {$I-}ReadLn(F,L);
  If IOResult<>0 Then L:='';
  L:=TrimStr(L); Inc(N);
  If(L<>'')And(L[1]<>'0')Then N:=99;
  If(Length(L)>=1)And(L[1]='0')Then Begin
   Tok(L);
   T:=Tok(L);
   If(Desc='')And(T<>'')And(T[1]<>'!')And(UpStr(T)<>'BFC')And(UpStr(T)<>'NAME:')Then
    Desc:=TrimStr(T+' '+L)
   Else If UpStr(T)='!CATEGORY' Then Cat:=TrimStr(L)
   Else If UpStr(T)='!KEYWORDS' Then Keys:=TrimStr(L)
   Else If UpStr(T)='!LDRAW_ORG' Then Org:=UpStr(TrimStr(L));
  End;
 End;
 Close(F);
 If Desc='' Then Exit;
 If(Desc[1]='~')Or(Desc[1]='=')Or(Desc[1]='_')Then Exit;
 If(Pos('SUBPART',Org)>0)Or(Pos('PRIMITIVE',Org)>0)Then Exit;
 If Cat<>'' Then Cat:=Copy(Cat,1,Pos(' ',Cat+' ')-1);
 ReadHeader:=True;
End;

Procedure SaveCatalog(Const Dir:String;From:PCat);
Var F:Text; C:PCat;
Begin
 {$I-}
 Assign(F,Dir+'PARTS.LST'); Rewrite(F);
 
 If IOResult<>0 Then Exit;
 C:=From;
 While C<>Nil Do Begin
  WriteLn(F,C^.FileN,'|',C^.Desc,'|',C^.Keys);
  C:=C^.Next;
 End;
 Close(F);
End;

{ Parcourt un repertoire de pieces (dossier PARTS s'il existe) }
Procedure ScanDirParts(Const Root:String);
Var SR:SearchRec; D,Cat,Keys,Dir:String; Pass:Integer; Start:Integer;
Begin
 Start:=CatCount;
 Dir:=SubDirCI(Root,'PARTS');
 If Dir='' Then Dir:=Root;
 For Pass:=0 To 1 Do Begin
  {$IFDEF FPC}
  If Pass=0 Then FindFirst(Dir+'*.DAT',AnyFile,SR) Else FindFirst(Dir+'*.dat',AnyFile,SR);
  {$ELSE}
  If Pass=0 Then FindFirst(Dir+'*.DAT',AnyFile,SR) Else DosError:=18;
  {$ENDIF}
  If(Pass=1)And(CatCount>Start)Then DosError:=18;
  While DosError=0 Do Begin
   If(SR.Attr And Directory)=0 Then
    If ReadHeader(Dir+SR.Name,D,Cat,Keys)Then AddCatalog(UpStr(SR.Name),D,Cat,Keys);
   FindNext(SR);
  End;
  FindClose(SR);
 End;
End;

{ Charge le catalogue d'une racine : index PARTS.LST ou parcours }
Procedure LoadCatalogFrom(Const Root:String);
Var F:Text; L,A,B,C:String; P:Integer; Before:Integer; Last,NewH:PCat;
Begin
 Before:=CatCount;
 Last:=CatTail;
 {$I-}
 Assign(F,Root+'PARTS.LST'); Reset(F);
 
 If IOResult=0 Then Begin
  While Not Eof(F) Do Begin
   {$I-}ReadLn(F,L);
   If IOResult<>0 Then L:='';
   P:=Pos('|',L);
   If P>1 Then Begin
    A:=Copy(L,1,P-1); L:=Copy(L,P+1,255);
    P:=Pos('|',L);
    If P>0 Then Begin B:=Copy(L,1,P-1); C:=Copy(L,P+1,255); End
    Else Begin B:=L; C:=''; End;
    AddCatalog(A,B,'',C);
    If(Length(C)>0)And(CatTail<>Nil)Then CatTail^.Keys:=Copy(C,1,48);
   End;
  End;
  Close(F);
 End;
 If CatCount=Before Then Begin
  { les pieces de cette racine sont triees et enregistrees a part }
  If Last=Nil Then Begin NewH:=Nil; End
  Else Begin NewH:=Last^.Next; End;
  ScanDirParts(Root);
  If Last=Nil Then Begin NewH:=CatHead; CatHead:=Nil; CatTail:=Nil; End
  Else Begin NewH:=Last^.Next; Last^.Next:=Nil; CatTail:=Last; End;
  CatCount:=Before;
  NewH:=SortCatList(NewH);
  SaveCatalog(Root,NewH);
  { rattache la liste triee }
  While NewH<>Nil Do Begin
   If CatTail=Nil Then CatHead:=NewH Else CatTail^.Next:=NewH;
   CatTail:=NewH; NewH:=NewH^.Next; CatTail^.Next:=Nil; Inc(CatCount);
  End;
 End;
End;

{ Reconstruit les index PARTS.LST (parcours de tous les fichiers .DAT) }
Procedure RescanLibrary;
Begin
 FreeCatalog;
 ScanDirParts(LibDir); SortCatalog; SaveCatalog(LibDir,CatHead);
 If AltLibDir<>'' Then Begin
  FreeCatalog;
  ScanDirParts(AltLibDir); SortCatalog; SaveCatalog(AltLibDir,CatHead);
 End;
End;

Procedure LoadCatalog;
Begin
 FreeCatalog;
 LoadCatalogFrom(LibDir);
 If AltLibDir<>'' Then LoadCatalogFrom(AltLibDir);
 BuildCategories;
 CatSel:=0; CatTop:=0; SearchStr:='';
 RefilterParts;
End;

{ ====================================================================== }
{ Modeles, pieces, groupes, cameras                                      }
{ ====================================================================== }

Function FindModel(Const N:String):Integer;
Var I:Integer; U:String;
Begin
 U:=UpStr(N);
 For I:=0 To ModelCount-1 Do
  If(Length(Models[I].Name)=Length(U))And(UpStr(Models[I].Name)=U)Then Begin FindModel:=I; Exit; End;
 FindModel:=-1;
End;

{ Sous-modele reference par une piece (resultat memorise) ; -1 si c'est une piece }
Function PieceSub(Q:PPiece):Integer;
Begin
 If Q^.SubEpoch<>ModEpoch Then Begin
  Q^.SubIdx:=FindModel(Q^.Name);
  Q^.SubEpoch:=ModEpoch;
 End;
 PieceSub:=Q^.SubIdx;
End;

Procedure FreeList(Q:PPiece);
Var N:PPiece;
Begin
 While Q<>Nil Do Begin N:=Q^.Next; Dispose(Q); Q:=N; End;
End;

Procedure FreeGroups;
Var G,N:PGroup;
Begin
 G:=GroupHead;
 While G<>Nil Do Begin N:=G^.Next; Dispose(G); G:=N; End;
 GroupHead:=Nil; NextGroupId:=1;
End;

Procedure FreeCameras;
Var C,N:PCamera; K,KN:PKey;
Begin
 C:=CamHead;
 While C<>Nil Do Begin N:=C^.Next; Dispose(C); C:=N; End;
 CamHead:=Nil;
 K:=KeyHead;
 While K<>Nil Do Begin KN:=K^.Next; Dispose(K); K:=KN; End;
 KeyHead:=Nil;
End;

Function NewGroupId(Const Nm:String):LongInt;
Var G:PGroup; T:PGroup;
Begin
 New(G);
 G^.Id:=NextGroupId; Inc(NextGroupId);
 G^.Name:=Copy(Nm,1,40); G^.Next:=Nil;
 If GroupHead=Nil Then GroupHead:=G
 Else Begin T:=GroupHead; While T^.Next<>Nil Do T:=T^.Next; T^.Next:=G; End;
 NewGroupId:=G^.Id;
End;

Function GroupIdByName(Const Nm:String):LongInt;
Var G:PGroup;
Begin
 G:=GroupHead;
 While G<>Nil Do Begin
  If G^.Name=Nm Then Begin GroupIdByName:=G^.Id; Exit; End;
  G:=G^.Next;
 End;
 GroupIdByName:=0;
End;

Function GroupName(Id:LongInt):String;
Var G:PGroup;
Begin
 G:=GroupHead;
 While G<>Nil Do Begin
  If G^.Id=Id Then Begin GroupName:=G^.Name; Exit; End;
  G:=G^.Next;
 End;
 GroupName:='Groupe '+IntStr(Id);
End;

Procedure ClearAllModels;
Var I:Integer;
Begin
 For I:=0 To MAXMOD-1 Do Begin
  FreeList(Models[I].First);
  Models[I].First:=Nil; Models[I].Last:=Nil; Models[I].Count:=0;
  Models[I].Used:=False; Models[I].Name:=''; Models[I].CurStep:=1;
 End;
 ModelCount:=0; CurModel:=0;
 Inc(ModEpoch);
End;

Function NewModel(Const N:String):Integer;
Begin
 NewModel:=-1;
 If ModelCount>=MAXMOD Then Exit;
 Models[ModelCount].Used:=True;
 Models[ModelCount].Name:=Copy(N,1,40);
 Models[ModelCount].First:=Nil; Models[ModelCount].Last:=Nil;
 Models[ModelCount].Count:=0; Models[ModelCount].CurStep:=1;
 NewModel:=ModelCount;
 Inc(ModelCount);
 Inc(ModEpoch);
End;

Function AddPiece(M:Integer;Const Name:String;Col:LongInt;Const Mt:TMat;Step:Integer):PPiece;
Var Q:PPiece;
Begin
 New(Q);
 FillChar(Q^,SizeOf(TPiece),0);
 Q^.Name:=Copy(Name,1,40);
 Q^.Col:=Col; Q^.M:=Mt; Q^.Step:=Step;
 Q^.SubEpoch:=-1; Q^.Epoch:=-1;
 Q^.Prev:=Models[M].Last;
 If Models[M].Last<>Nil Then Models[M].Last^.Next:=Q Else Models[M].First:=Q;
 Models[M].Last:=Q;
 Inc(Models[M].Count);
 AddPiece:=Q;
End;

Procedure RemovePiece(M:Integer;Q:PPiece);
Begin
 If Q^.Prev<>Nil Then Q^.Prev^.Next:=Q^.Next Else Models[M].First:=Q^.Next;
 If Q^.Next<>Nil Then Q^.Next^.Prev:=Q^.Prev Else Models[M].Last:=Q^.Prev;
 Dec(Models[M].Count);
 Dispose(Q);
End;

Function MaxStep(M:Integer):Integer;
Var Q:PPiece; S:Integer;
Begin
 S:=1;
 Q:=Models[M].First;
 While Q<>Nil Do Begin If Q^.Step>S Then S:=Q^.Step; Q:=Q^.Next; End;
 MaxStep:=S;
End;

Function PiecePart(Q:PPiece):PPart;
Begin
 If(Q^.Part=Nil)Or(Q^.Epoch<>Epoch)Then Begin
  Q^.Part:=GetPart(Q^.Name,0);
  Q^.Epoch:=Epoch;
 End;
 PiecePart:=Q^.Part;
End;

Function PieceVisible(Q:PPiece):Boolean;
Begin
 PieceVisible:=(Q^.Step<=Models[CurModel].CurStep)And(Not Q^.Hidden)
   And((Q^.HideStep=0)Or(Models[CurModel].CurStep<Q^.HideStep));
End;

{ Boite englobante d'un modele transforme par Xf }
Procedure ModelBounds(M:Integer;Const Xf:TMat;Body,AllSteps:Boolean;Var Mn,Mx:TVec;Depth:Integer);
Var Q:PPiece; T:TMat; S:Integer; P:PPart;
Begin
 If Depth>6 Then Exit;
 Q:=Models[M].First;
 While Q<>Nil Do Begin
  If AllSteps Or((Q^.Step<=Models[M].CurStep)And(Not Q^.Hidden)
    And((Q^.HideStep=0)Or(Models[M].CurStep<Q^.HideStep)))Then Begin
   MatMul(Xf,Q^.M,T);
   S:=PieceSub(Q);
   If S>=0 Then ModelBounds(S,T,Body,True,Mn,Mx,Depth+1)
   Else Begin
    P:=PiecePart(Q);
    If P<>Nil Then Begin
     CalcBBox(P);
     If Body Then BoxAddXf(Mn,Mx,T,P^.BMin,P^.BMax)
     Else BoxAddXf(Mn,Mx,T,P^.AMin,P^.AMax);
    End;
   End;
  End;
  Q:=Q^.Next;
 End;
End;

Procedure PieceBounds(Q:PPiece;Body:Boolean;Var Mn,Mx:TVec);
Var S:Integer; P:PPart;
Begin
 BoxEmpty(Mn,Mx);
 S:=PieceSub(Q);
 If S>=0 Then ModelBounds(S,Q^.M,Body,True,Mn,Mx,1)
 Else Begin
  P:=PiecePart(Q);
  If P<>Nil Then Begin
   CalcBBox(P);
   If Body Then BoxAddXf(Mn,Mx,Q^.M,P^.BMin,P^.BMax)
   Else BoxAddXf(Mn,Mx,Q^.M,P^.AMin,P^.AMax);
  End;
 End;
 If BoxIsEmpty(Mn,Mx)Then Begin
  Mn:=Q^.M.T; Mx:=Q^.M.T;
 End;
End;

Function SelCount:Integer;
Var Q:PPiece; N:Integer;
Begin
 N:=0;
 Q:=Models[CurModel].First;
 While Q<>Nil Do Begin If Q^.Sel Then Inc(N); Q:=Q^.Next; End;
 SelCount:=N;
End;

Function FirstSel:PPiece;
Var Q:PPiece;
Begin
 Q:=Models[CurModel].First;
 While(Q<>Nil)And(Not Q^.Sel)Do Q:=Q^.Next;
 FirstSel:=Q;
End;

Procedure ClearSel;
Var Q:PPiece;
Begin
 Q:=Models[CurModel].First;
 While Q<>Nil Do Begin Q^.Sel:=False; Q:=Q^.Next; End;
End;

Function PartDescByName(Const Nm:String):String;
Var C:PCat; U:String;
Begin
 PartDescByName:=Nm;
 U:=UpStr(Nm);
 C:=CatHead;
 While C<>Nil Do Begin
  If C^.FileN=U Then Begin PartDescByName:=C^.Desc; Exit; End;
  C:=C^.Next;
 End;
End;

Function PieceDesc(Q:PPiece):String;
Begin
 If PieceSub(Q)>=0 Then PieceDesc:=Q^.Name
 Else PieceDesc:=PartDescByName(Q^.Name);
End;

{ ====================================================================== }
{ Annuler / retablir (piles chainees)                                    }
{ ====================================================================== }

Function CopyPiece(Q:PPiece):PPiece;
Var N:PPiece;
Begin
 New(N);
 N^:=Q^;
 N^.Next:=Nil; N^.Prev:=Nil; N^.Part:=Nil; N^.Epoch:=-1; N^.SubEpoch:=-1;
 CopyPiece:=N;
End;

Function CopyList(Q:PPiece):PPiece;
Var H,T,N:PPiece;
Begin
 H:=Nil; T:=Nil;
 While Q<>Nil Do Begin
  N:=CopyPiece(Q);
  N^.Prev:=T;
  If T<>Nil Then T^.Next:=N Else H:=N;
  T:=N;
  Q:=Q^.Next;
 End;
 CopyList:=H;
End;

Function MakeSnap:PSnap;
Var S:PSnap; I:Integer; M,T:PSnapMod;
Begin
 MakeSnap:=Nil;
 If MaxAvail<LongInt(SizeOf(TSnap))+30000 Then Exit;
 New(S);
 S^.NMod:=ModelCount; S^.Cur:=CurModel; S^.Col:=CurColor; S^.Next:=Nil; S^.Mods:=Nil;
 T:=Nil;
 For I:=0 To ModelCount-1 Do Begin
  New(M);
  M^.Name:=Models[I].Name; M^.Step:=Models[I].CurStep;
  M^.List:=CopyList(Models[I].First); M^.Next:=Nil;
  If T=Nil Then S^.Mods:=M Else T^.Next:=M;
  T:=M;
 End;
 MakeSnap:=S;
End;

Procedure FreeSnap(S:PSnap);
Var M,N:PSnapMod;
Begin
 If S=Nil Then Exit;
 M:=S^.Mods;
 While M<>Nil Do Begin N:=M^.Next; FreeList(M^.List); Dispose(M); M:=N; End;
 Dispose(S);
End;

Procedure ApplySnap(S:PSnap);
Var I:Integer; Q:PPiece; M,N:PSnapMod;
Begin
 ClearAllModels;
 ModelCount:=S^.NMod; CurModel:=S^.Cur;
 If CurModel>=ModelCount Then CurModel:=0;
 M:=S^.Mods; I:=0;
 While(M<>Nil)And(I<ModelCount)Do Begin
  N:=M^.Next;
  Models[I].Used:=True;
  Models[I].Name:=M^.Name;
  Models[I].First:=M^.List;
  Models[I].CurStep:=M^.Step;
  Models[I].Count:=0;
  Models[I].Last:=Nil;
  Q:=M^.List;
  While Q<>Nil Do Begin Inc(Models[I].Count); Models[I].Last:=Q; Q:=Q^.Next; End;
  Dispose(M);
  M:=N; Inc(I);
 End;
 Dispose(S);
 Inc(ModEpoch);
End;

Procedure TrimStack(Var Top:PSnap;Var N:Integer);
Var P,Q:PSnap;
Begin
 While N>UNDO_MAX Do Begin
  P:=Top;
  If(P=Nil)Or(P^.Next=Nil)Then Begin N:=UNDO_MAX; Exit; End;
  While P^.Next^.Next<>Nil Do P:=P^.Next;
  Q:=P^.Next; P^.Next:=Nil;
  FreeSnap(Q);
  Dec(N);
 End;
End;

Procedure ClearRedo;
Var S,N:PSnap;
Begin
 S:=RedoTop;
 While S<>Nil Do Begin N:=S^.Next; FreeSnap(S); S:=N; End;
 RedoTop:=Nil; RedoN:=0;
End;

Procedure PushUndo;
Var S:PSnap;
Begin
 S:=MakeSnap;
 If S=Nil Then Exit;
 S^.Next:=UndoTop; UndoTop:=S; Inc(UndoN);
 TrimStack(UndoTop,UndoN);
 ClearRedo;
 Modified:=True;
End;

Procedure DoUndo;
Var S,C:PSnap;
Begin
 If UndoTop=Nil Then Exit;
 C:=MakeSnap;
 If C<>Nil Then Begin C^.Next:=RedoTop; RedoTop:=C; Inc(RedoN); TrimStack(RedoTop,RedoN); End;
 S:=UndoTop; UndoTop:=S^.Next; Dec(UndoN);
 S^.Next:=Nil;
 ApplySnap(S);
 Modified:=True;
End;

Procedure DoRedo;
Var S,C:PSnap;
Begin
 If RedoTop=Nil Then Exit;
 C:=MakeSnap;
 If C<>Nil Then Begin C^.Next:=UndoTop; UndoTop:=C; Inc(UndoN); TrimStack(UndoTop,UndoN); End;
 S:=RedoTop; RedoTop:=S^.Next; Dec(RedoN);
 S^.Next:=Nil;
 ApplySnap(S);
 Modified:=True;
End;

Procedure ClearHistory;
Var S,N:PSnap;
Begin
 S:=UndoTop;
 While S<>Nil Do Begin N:=S^.Next; FreeSnap(S); S:=N; End;
 UndoTop:=Nil; UndoN:=0;
 ClearRedo;
End;

{ ====================================================================== }
{ Fichiers LDraw (.LDR, .MPD)                                            }
{ ====================================================================== }

Procedure NewDocument;
Var I:Integer;
Begin
 ClearHistory;
 ClearAllModels;
 FreeGroups;
 FreeCameras;
 I:=NewModel('MODELE.LDR');
 CurModel:=0;
 DocFile:='';
 Modified:=False;
End;

Function PieceLine(Q:PPiece):String;
Var S:String; I:Integer;
Begin
 S:='1 '+IntStr(Q^.Col)+' '+FmtNum(Q^.M.T.X)+' '+FmtNum(Q^.M.T.Y)+' '+FmtNum(Q^.M.T.Z);
 For I:=0 To 2 Do
  S:=S+' '+FmtNum(Q^.M.R[I,0])+' '+FmtNum(Q^.M.R[I,1])+' '+FmtNum(Q^.M.R[I,2]);
 PieceLine:=S+' '+Q^.Name;
End;

{ Convertit position / cible / vecteur haut en angles de vue }
Procedure CameraFromLook(Const Pos,Tgt:TVec;Var Yaw,Pitch,Dist:Real);
Var D:TVec;
Begin
 D.X:=Pos.X-Tgt.X; D.Y:=Pos.Y-Tgt.Y; D.Z:=Pos.Z-Tgt.Z;
 Dist:=Sqrt(D.X*D.X+D.Y*D.Y+D.Z*D.Z);
 If Dist<1 Then Dist:=1;
 Pitch:=ArcSin(-D.Y/Dist)*180/Pi;
 Yaw:=ATan2(D.X,D.Z)*180/Pi;
 If Yaw<0 Then Yaw:=Yaw+360;
End;

Procedure LookFromCamera(Yaw,Pitch,Dist:Real;Const Tgt:TVec;Var Pos:TVec);
Var Y,P:Real;
Begin
 Y:=Yaw*Pi/180; P:=Pitch*Pi/180;
 Pos.X:=Tgt.X+Cos(P)*Sin(Y)*Dist; Pos.Y:=Tgt.Y-Sin(P)*Dist; Pos.Z:=Tgt.Z+Cos(P)*Cos(Y)*Dist;
End;

{ Note : sous OS2PC, une procedure imbriquee n'ecrit pas dans le fichier
  texte de la procedure englobante ; le fichier est donc passe en parametre. }
Procedure PieceMeta(Var F:Text;P:PPiece);
Begin
 If P^.Hidden Then WriteLn(F,'0 !LEOCAD PIECE HIDDEN');
 If P^.HideStep>0 Then WriteLn(F,'0 !LEOCAD PIECE STEP_HIDE ',P^.HideStep);
 If P^.Locked Then WriteLn(F,'0 !LEOCAD PIECE LOCKED');
 WriteLn(F,PieceLine(P));
End;

Function SaveDoc(Const Path:String):Boolean;
Var F:Text; I,S,MS:Integer; Q,R:PPiece; Multi:Boolean; C:PCamera; K:PKey; Pos:TVec;
Begin
 SaveDoc:=False;
 {$I-}
 Assign(F,Path); Rewrite(F);
 
 If IOResult<>0 Then Exit;
 Multi:=(ExtOf(Path)='.MPD')Or(ModelCount>1);
 For I:=0 To ModelCount-1 Do Begin
  If(I=0)And(Not Multi)Then WriteLn(F,'0 ',BaseOf(Path))
  Else WriteLn(F,'0 FILE ',Models[I].Name);
  WriteLn(F,'0 Name: ',Models[I].Name);
  WriteLn(F,'0 Author: Cadre de Bloc');
  If I=0 Then Begin
   C:=CamHead;
   While C<>Nil Do Begin
    LookFromCamera(C^.Yaw,C^.Pitch,C^.Dist,C^.Tgt,Pos);
    Write(F,'0 !LEOCAD CAMERA FOV ',FmtNum(C^.Fov),' ZNEAR 25 ZFAR 50000 POSITION ',FmtNum(Pos.X),' ',FmtNum(Pos.Y),' ',FmtNum(Pos.Z),
     ' TARGET_POSITION ',FmtNum(C^.Tgt.X),' ',FmtNum(C^.Tgt.Y),' ',FmtNum(C^.Tgt.Z),' UP_VECTOR 0 -1 0');
    If Not C^.Persp Then Write(F,' ORTHOGRAPHIC ZOOM ',FmtNum(C^.Zoom*1000));
    WriteLn(F,' NAME ',C^.Name);
    C:=C^.Next;
   End;
   K:=KeyHead;
   While K<>Nil Do Begin
    WriteLn(F,'0 !LEOCAD ANIMATION KEY ',K^.Time,' ',FmtNum(K^.Yaw),' ',FmtNum(K^.Pitch),' ',FmtNum(K^.Dist),' ',
     FmtNum(K^.Zoom*1000),' ',FmtNum(K^.Fov),' ',Ord(K^.Persp),' ',K^.Step,' ',FmtNum(K^.Tgt.X),' ',FmtNum(K^.Tgt.Y),' ',FmtNum(K^.Tgt.Z));
    K:=K^.Next;
   End;
  End;
  MS:=MaxStep(I);
  For S:=1 To MS Do Begin
   Q:=Models[I].First;
   While Q<>Nil Do Begin Q^.Mark:=False; Q:=Q^.Next; End;
   Q:=Models[I].First;
   While Q<>Nil Do Begin
    If(Q^.Step=S)And(Q^.Group=0)Then PieceMeta(F,Q);
    Q:=Q^.Next;
   End;
   Q:=Models[I].First;
   While Q<>Nil Do Begin
    If(Q^.Step=S)And(Q^.Group<>0)And(Not Q^.Mark)Then Begin
     WriteLn(F,'0 !LEOCAD GROUP BEGIN ',GroupName(Q^.Group));
     R:=Q;
     While R<>Nil Do Begin
      If(R^.Step=S)And(R^.Group=Q^.Group)Then Begin PieceMeta(F,R); R^.Mark:=True; End;
      R:=R^.Next;
     End;
     WriteLn(F,'0 !LEOCAD GROUP END');
    End;
    Q:=Q^.Next;
   End;
   WriteLn(F,'0 STEP');
  End;
  If Multi Then WriteLn(F,'0 NOFILE');
 End;
 Close(F);
 SaveDoc:=IOResult=0;
End;

Function LoadDoc(Const Path:String):Boolean;
Var
 F:Text;
 Line,T,T2,Nm:String;
 M,Step,I:Integer;
 Mt:TMat;
 V,Cl:Real;
 Seen,Ok:Boolean;
 CurGroup:LongInt;
 PHidden,PLocked:Boolean; PHide:Integer;
 Cam:PCamera; Key:PKey; Pos,Up:TVec; Orth:Boolean; Q:PPiece;
 Function RN:Real;
 Var X:Real;
 Begin
  If NumTok(Line,X)Then RN:=X Else RN:=0;
 End;
Begin
 LoadDoc:=False;
 {$I-}
 Assign(F,Path); Reset(F);
 
 If IOResult<>0 Then Exit;
 ClearHistory;
 ClearAllModels;
 FreeGroups;
 FreeCameras;
 M:=NewModel(BaseOf(Path));
 Step:=1; Seen:=False; CurGroup:=0; PHidden:=False; PLocked:=False; PHide:=0;
 While Not Eof(F) Do Begin
  {$I-}ReadLn(F,Line);
  If IOResult<>0 Then Line:='';
  Line:=TrimStr(Line);
  If Line<>'' Then Begin
   T:=Tok(Line);
   If T='0' Then Begin
    T2:=UpStr(Tok(Line));
    If T2='FILE' Then Begin
     Nm:=TrimStr(Line);
     If(Not Seen)And(Models[M].Count=0)Then Begin Models[M].Name:=Copy(Nm,1,40); Inc(ModEpoch); End
     Else Begin
      I:=NewModel(Nm);
      If I>=0 Then M:=I;
     End;
     Seen:=True; Step:=1;
    End
     Else If T2='STEP' Then Inc(Step)
     Else If T2='!LEOCAD' Then Begin
      T2:=UpStr(Tok(Line));
      If T2='GROUP' Then Begin
       T2:=UpStr(Tok(Line));
       If T2='BEGIN' Then Begin
        Nm:=TrimStr(Line);
        CurGroup:=GroupIdByName(Nm);
        If CurGroup=0 Then CurGroup:=NewGroupId(Nm);
       End
        Else If T2='END' Then CurGroup:=0;
      End
       Else If T2='PIECE' Then Begin
        T2:=UpStr(Tok(Line));
        If T2='HIDDEN' Then PHidden:=True
        Else If T2='LOCKED' Then PLocked:=True
        Else If T2='STEP_HIDE' Then PHide:=Round(RN);
       End
       Else If T2='CAMERA' Then Begin
        New(Cam);
        FillChar(Cam^,SizeOf(TCamera),0);
        Cam^.Persp:=True; Cam^.Fov:=30; Cam^.Zoom:=1; Cam^.Name:='Camera';
        VSet(Pos,0,-100,-100); VSet(Cam^.Tgt,0,0,0); VSet(Up,0,-1,0);
        Orth:=False;
        Repeat
         T2:=UpStr(Tok(Line));
         If T2='FOV' Then Cam^.Fov:=RN
         Else If T2='POSITION' Then Begin Pos.X:=RN; Pos.Y:=RN; Pos.Z:=RN; End
         Else If T2='TARGET_POSITION' Then Begin Cam^.Tgt.X:=RN; Cam^.Tgt.Y:=RN; Cam^.Tgt.Z:=RN; End
         Else If T2='UP_VECTOR' Then Begin Up.X:=RN; Up.Y:=RN; Up.Z:=RN; End
         Else If T2='ZOOM' Then Cam^.Zoom:=RN/1000
         Else If T2='ORTHOGRAPHIC' Then Cam^.Persp:=False
         Else If T2='NAME' Then Begin Cam^.Name:=Copy(TrimStr(Line),1,30); Line:=''; End;
        Until T2='';
        CameraFromLook(Pos,Cam^.Tgt,Cam^.Yaw,Cam^.Pitch,Cam^.Dist);
        If Cam^.Zoom<=0 Then Cam^.Zoom:=1;
        If Cam^.Fov<5 Then Cam^.Fov:=30;
        Cam^.Next:=Nil;
        If CamHead=Nil Then CamHead:=Cam
        Else Begin
         Q:=Nil;
         Cam^.Next:=CamHead; CamHead:=Cam;
        End;
       End
       Else If T2='ANIMATION' Then Begin
        T2:=UpStr(Tok(Line));
        If T2='KEY' Then Begin
         New(Key);
         FillChar(Key^,SizeOf(TKey),0);
         Key^.Time:=Round(RN); Key^.Yaw:=RN; Key^.Pitch:=RN; Key^.Dist:=RN; Key^.Zoom:=RN/1000;
         Key^.Fov:=RN; Key^.Persp:=RN>0; Key^.Step:=Round(RN);
         Key^.Tgt.X:=RN; Key^.Tgt.Y:=RN; Key^.Tgt.Z:=RN;
         Key^.Next:=KeyHead; KeyHead:=Key;
        End;
       End;
     End;
   End
    Else If T='1' Then Begin
     Ok:=NumTok(Line,Cl);
     Ok:=Ok And NumTok(Line,Mt.T.X) And NumTok(Line,Mt.T.Y) And NumTok(Line,Mt.T.Z);
     For I:=0 To 2 Do
      Ok:=Ok And NumTok(Line,Mt.R[I,0]) And NumTok(Line,Mt.R[I,1]) And NumTok(Line,Mt.R[I,2]);
     Nm:=TrimStr(Line);
     If Ok And(Nm<>'')Then Begin
      Q:=AddPiece(M,Nm,Round(Cl),Mt,Step);
      Q^.Group:=CurGroup; Q^.Hidden:=PHidden; Q^.Locked:=PLocked; Q^.HideStep:=PHide;
     End;
     PHidden:=False; PLocked:=False; PHide:=0;
    End;
  End;
 End;
 Close(F);
 For I:=0 To ModelCount-1 Do Models[I].CurStep:=MaxStep(I);
 CurModel:=0;
 DocFile:=Path;
 Modified:=False;
 LoadDoc:=True;
End;

{ ====================================================================== }
{ Rendu 3D logiciel                                                      }
{ ====================================================================== }

Const
 NEARZ=4;
 LX=-0.30; LY=0.72; LZ=-0.62;      { lumiere principale (espace vue) }
 L2X=0.62; L2Y=0.28; L2Z=-0.73;    { lumiere d'appoint }

Type
 PHQ=^THQ;
 THQ=Record
  Kind,N,Alpha,R,G,B:Byte;       { Kind : 0 face, 1 ligne, 2 ombre, 3 sol }
  V:Array[0..3] Of TVec;
  Next:PHQ;
 End;

Var
 HQMode:Boolean;                   { capture haute qualite (export d'images) }
 HQHead,HQTail:PHQ;
 HQN:LongInt;
 FP:Array[0..3] Of TVec;           { sommets en espace vue de la face courante }
 StudCos,StudSin:Array[0..7] Of Real;
 GhostPiece:PPiece;
 PolyOverflow:Boolean;
 GroundY:Real;
 PolyTail:PPoly;

{ La liste des polygones est recyclee : reservoir PolyPool }
Procedure PolyReset;
Begin
 If PolyHead<>Nil Then Begin
  PolyTail:=PolyHead;
  While PolyTail^.Next<>Nil Do PolyTail:=PolyTail^.Next;
  PolyTail^.Next:=PolyPool;
  PolyPool:=PolyHead;
  PolyHead:=Nil;
 End;
 PolyTail:=Nil;
 PolyN:=0;
End;

Function NewPoly:PPoly;
Var P:PPoly;
Begin
 NewPoly:=Nil;
 If PolyN>=PolyMax Then Begin PolyOverflow:=True; Exit; End;
 If PolyPool<>Nil Then Begin P:=PolyPool; PolyPool:=P^.Next; End
 Else Begin
  If MaxAvail<LongInt(SizeOf(TPoly))+20000 Then Begin
   PolyMax:=PolyN; PolyOverflow:=True; Exit;
  End;
  New(P);
 End;
 P^.Next:=Nil;
 If PolyTail=Nil Then PolyHead:=P Else PolyTail^.Next:=P;
 PolyTail:=P;
 Inc(PolyN);
 NewPoly:=P;
End;

Procedure FreePolyBlocks;
Var P,N:PPoly;
Begin
 PolyReset;
 P:=PolyPool;
 While P<>Nil Do Begin N:=P^.Next; Dispose(P); P:=N; End;
 PolyPool:=Nil;
End;

Procedure SetupCamera(Var V:TView);
Var Dir,F,U,R,Up:TVec; PY,YW,D,T:Real; W,H:Integer;
Begin
 W:=V.X2-V.X1+1; H:=V.Y2-V.Y1+1;
 YW:=V.Yaw*Pi/180; PY:=V.Pitch*Pi/180;
 VSet(Dir,Cos(PY)*Sin(YW),-Sin(PY),Cos(PY)*Cos(YW));
 D:=V.Dist;
 If Not V.Persp Then D:=4000;
 CamPos.X:=V.Tgt.X+Dir.X*D; CamPos.Y:=V.Tgt.Y+Dir.Y*D; CamPos.Z:=V.Tgt.Z+Dir.Z*D;
 VSet(F,-Dir.X,-Dir.Y,-Dir.Z);
 VSet(Up,0,-1,0);
 VCross(F,Up,R); VNorm(R);
 VCross(R,F,U); VNorm(U);
 CamM.R[0,0]:=R.X; CamM.R[0,1]:=R.Y; CamM.R[0,2]:=R.Z;
 CamM.R[1,0]:=U.X; CamM.R[1,1]:=U.Y; CamM.R[1,2]:=U.Z;
 CamM.R[2,0]:=F.X; CamM.R[2,1]:=F.Y; CamM.R[2,2]:=F.Z;
 CamM.T.X:=-VDot(R,CamPos); CamM.T.Y:=-VDot(U,CamPos); CamM.T.Z:=-VDot(F,CamPos);
 CamPersp:=V.Persp;
 T:=Sin(V.Fov*Pi/360)/Cos(V.Fov*Pi/360);
 If T<0.05 Then T:=0.05;
 CamFocal:=(H/2)/T;
 CamOrtho:=V.Zoom;
 CamCX:=W/2; CamCY:=H/2;
End;

Procedure Proj(Const V:TVec;Var SX,SY:Integer);
Var X,Y,K:Real;
Begin
 If CamPersp Then Begin
  If V.Z<0.5 Then K:=CamFocal/0.5 Else K:=CamFocal/V.Z;
  X:=CamCX+V.X*K; Y:=CamCY-V.Y*K;
 End
  Else Begin
   X:=CamCX+V.X*CamOrtho; Y:=CamCY-V.Y*CamOrtho;
  End;
 If X>30000 Then X:=30000; If X<-30000 Then X:=-30000;
 If Y>30000 Then Y:=30000; If Y<-30000 Then Y:=-30000;
 SX:=Round(X); SY:=Round(Y);
End;

Function EdgeColor(Code:LongInt;Sel:Boolean):Integer;
Var Tr:Boolean;
Begin
 If Sel Then Begin EdgeColor:=12; Exit; End;
 If(Code=24)Or(Code=16)Then Begin
  EdgeColor:=0;
 End
  Else EdgeColor:=GrpIdx[ColGroup(Code,Tr),1];
End;

Function Clamp8(X:Real):Byte;
Begin
 If X<0 Then Clamp8:=0 Else If X>255 Then Clamp8:=255 Else Clamp8:=Round(X);
End;

Procedure ClipNear(Var PA,PB:TVec;Var Ok:Boolean);
Var T:Real;
Begin
 Ok:=True;
 If CamPersp Then Begin
  If(PA.Z<NEARZ)And(PB.Z<NEARZ)Then Begin Ok:=False; Exit; End;
  If PA.Z<NEARZ Then Begin
   T:=(NEARZ-PA.Z)/(PB.Z-PA.Z);
   PA.X:=PA.X+(PB.X-PA.X)*T; PA.Y:=PA.Y+(PB.Y-PA.Y)*T; PA.Z:=NEARZ;
  End
  Else If PB.Z<NEARZ Then Begin
   T:=(NEARZ-PB.Z)/(PA.Z-PB.Z);
   PB.X:=PB.X+(PA.X-PB.X)*T; PB.Y:=PB.Y+(PA.Y-PB.Y)*T; PB.Z:=NEARZ;
  End;
 End;
End;

Function HQNew(Kind,N:Byte):PHQ;
Var H:PHQ;
Begin
 New(H);
 H^.Kind:=Kind; H^.N:=N; H^.Alpha:=255; H^.Next:=Nil;
 If HQTail=Nil Then HQHead:=H Else HQTail^.Next:=H;
 HQTail:=H; Inc(HQN);
 HQNew:=H;
End;

Procedure HQFree;
Var H,N:PHQ;
Begin
 H:=HQHead;
 While H<>Nil Do Begin N:=H^.Next; Dispose(H); H:=N; End;
 HQHead:=Nil; HQTail:=Nil; HQN:=0;
End;

Procedure AddLine(Const A,B:TVec;Code:LongInt;Sel:Boolean;Owner:Integer);
Var Pl:PPoly; PA,PB:TVec; Z:Real; Ok:Boolean; H:PHQ;
Begin
 PA:=A; PB:=B;
 ClipNear(PA,PB,Ok);
 If Not Ok Then Exit;
 If HQMode Then Begin
  H:=HQNew(1,2);
  H^.V[0]:=PA; H^.V[1]:=PB;
  H^.R:=30; H^.G:=32; H^.B:=38;
  Exit;
 End;
 Pl:=NewPoly;
 If Pl=Nil Then Exit;
 Proj(PA,Pl^.X[0],Pl^.Y[0]);
 Proj(PB,Pl^.X[1],Pl^.Y[1]);
 If PA.Z>PB.Z Then Z:=PA.Z Else Z:=PB.Z;
 Pl^.Z:=Round(Z*4)-14;
 Pl^.Col:=EdgeColor(Code,Sel);
 Pl^.N:=2; Pl^.Fl:=0; Pl^.Owner:=Owner;
 If Sel Then Pl^.Z:=Pl^.Z-6;
End;

{ Ligne optionnelle (type 5) : tracee seulement si les deux points de controle
  sont du meme cote de la ligne a l'ecran }
Procedure AddOptLine(Const P:Array Of TVec;Code:LongInt;Sel:Boolean;Owner:Integer);
Var X:Array[0..3] Of Integer; Y:Array[0..3] Of Integer; I:Integer; S1,S2:LongInt; A,B:TVec; Ok:Boolean;
Begin
 If CamPersp Then
  For I:=0 To 3 Do If P[I].Z<NEARZ Then Exit;
 For I:=0 To 3 Do Proj(P[I],X[I],Y[I]);
 S1:=LongInt(X[1]-X[0])*(Y[2]-Y[0])-LongInt(Y[1]-Y[0])*(X[2]-X[0]);
 S2:=LongInt(X[1]-X[0])*(Y[3]-Y[0])-LongInt(Y[1]-Y[0])*(X[3]-X[0]);
 If(S1>0)And(S2>0)Or(S1<0)And(S2<0)Then Begin
  A:=P[0]; B:=P[1];
  AddLine(A,B,Code,Sel,Owner);
 End;
End;

{ Ajoute la face FP[0..N-1] (espace vue) }
Procedure AddFace(N:Integer;Cull:Byte;Sg:Integer;Code:LongInt;Owner:Integer);
Var
 I,S,G,Sh:Integer;
 NX,NY,NZ,EX,EY,EZ,GX,GY,GZ,D,L,Lm,Lm2,ZM,F,Sp:Real;
 Pl:PPoly; Tr:Boolean; CR,CG,CB,Fin:Byte; H:PHQ; CC:PColor;
Begin
 If CamPersp Then
  For I:=0 To N-1 Do If FP[I].Z<NEARZ Then Exit;
 EX:=FP[1].X-FP[0].X; EY:=FP[1].Y-FP[0].Y; EZ:=FP[1].Z-FP[0].Z;
 GX:=FP[2].X-FP[0].X; GY:=FP[2].Y-FP[0].Y; GZ:=FP[2].Z-FP[0].Z;
 NX:=EY*GZ-EZ*GY; NY:=EZ*GX-EX*GZ; NZ:=EX*GY-EY*GX;
 S:=Sg;
 If Cull=2 Then S:=-S;
 If Cull<>0 Then Begin
  If CamPersp Then D:=S*(NX*FP[0].X+NY*FP[0].Y+NZ*FP[0].Z) Else D:=S*NZ;
  If D>=0 Then Exit;
 End
  Else Begin
   If CamPersp Then D:=NX*FP[0].X+NY*FP[0].Y+NZ*FP[0].Z Else D:=NZ;
   If D<0 Then S:=1 Else S:=-1;
  End;
 L:=Sqrt(NX*NX+NY*NY+NZ*NZ);
 If L<EPS Then Exit;
 Lm:=S*(NX*LX+NY*LY+NZ*LZ)/L;
 If Lm<0 Then Lm:=0;
 Lm2:=S*(NX*L2X+NY*L2Y+NZ*L2Z)/L;
 If Lm2<0 Then Lm2:=0;
 Lm:=0.68*Lm+0.32*Lm2;
 If Lm>1 Then Lm:=1;
 If HQMode Then Begin
  ColInfo(Code,CR,CG,CB,Tr,Fin);
  F:=0.42+0.62*Lm; Sp:=0;
  If(Fin And(FN_CHROME Or FN_METAL))<>0 Then Begin F:=0.22+0.95*Lm; Sp:=Lm*Lm*Lm*Lm*0.6; End
  Else If(Fin And(FN_PEARL Or FN_MATTE))<>0 Then Begin F:=0.5+0.6*Lm; Sp:=Lm*Lm*Lm*0.25; End
  Else If(Fin And FN_RUBBER)<>0 Then F:=0.55+0.42*Lm;
  H:=HQNew(0,N);
  For I:=0 To N-1 Do H^.V[I]:=FP[I];
  H^.R:=Clamp8(CR*F+255*Sp); H^.G:=Clamp8(CG*F+255*Sp); H^.B:=Clamp8(CB*F+255*Sp);
  If Tr Then Begin
   CC:=FindColor(Code);
   If CC<>Nil Then H^.Alpha:=CC^.Alpha Else H^.Alpha:=128;
  End;
  Exit;
 End;
 G:=ColGroup(Code,Tr);
 Sh:=Trunc((0.10+0.90*Lm)*NSHADE*0.999);
 If Sh<0 Then Sh:=0; If Sh>=NSHADE Then Sh:=NSHADE-1;
 Pl:=NewPoly;
 If Pl=Nil Then Exit;
 ZM:=FP[0].Z;
 For I:=0 To N-1 Do Begin
  Proj(FP[I],Pl^.X[I],Pl^.Y[I]);
  If FP[I].Z>ZM Then ZM:=FP[I].Z;
 End;
 Pl^.Z:=Round(ZM*4);
 Pl^.Col:=GrpIdx[G,Sh];
 Pl^.N:=N;
 Pl^.Fl:=0;
 If Tr Then Pl^.Fl:=1;
 If WireOn Then Pl^.Fl:=Pl^.Fl Or 4;
 Pl^.Owner:=Owner;
End;

Procedure DrawStud(Const M:TMat;Const Q:PPrim;Code:LongInt;Sg:Integer;Owner:Integer;Sel:Boolean);
Var X:TMat; I,J:Integer; T,B:Array[0..7] Of TVec; V:TVec;
Begin
 MatMul(M,Q^.M,X);
 If Q^.Cull=1 Then Sg:=-Sg;
 If StudEff=2 Then Begin
  VSet(V,-5,-4,-5); MatApply(X,V,FP[0]);
  VSet(V,5,-4,-5); MatApply(X,V,FP[1]);
  VSet(V,5,-4,5); MatApply(X,V,FP[2]);
  VSet(V,-5,-4,5); MatApply(X,V,FP[3]);
  AddFace(4,1,Sg,Code,Owner);
  Exit;
 End;
 For I:=0 To 7 Do Begin
  VSet(V,StudCos[I],-4,StudSin[I]); MatApply(X,V,T[I]);
  VSet(V,StudCos[I],0,StudSin[I]); MatApply(X,V,B[I]);
 End;
 For I:=0 To 7 Do Begin
  J:=(I+1) And 7;
  FP[0]:=T[I]; FP[1]:=B[I]; FP[2]:=B[J]; FP[3]:=T[J];
  AddFace(4,1,Sg,Code,Owner);
 End;
 VSet(V,0,-4,0); MatApply(X,V,FP[0]);
 I:=0;
 While I<8 Do Begin
  FP[1]:=T[I]; FP[2]:=T[(I+1) And 7]; FP[3]:=T[(I+2) And 7];
  AddFace(4,1,Sg,Code,Owner);
  Inc(I,2);
 End;
 If EdgesOn Then
  For I:=0 To 7 Do AddLine(T[I],T[(I+1) And 7],24,Sel,Owner);
End;

{ Rendu d'une piece aplatie : plus aucune recursion de sous-fichiers }
Procedure RenderPart(P:PPart;Const M:TMat;Code:LongInt;Sg:Integer;Owner:Integer;Sel:Boolean);
Var Q:PPrim; C2:LongInt; I,N,PN:Integer; A,B:TVec; O:Array[0..3] Of TVec;
Begin
 If Not P^.Flattened Then FlattenPart(P);
 Q:=P^.Flat;
 While Q<>Nil Do Begin
  C2:=Q^.Col; If C2=16 Then C2:=Code;
  Case Q^.Kind Of
   PK_STUD:If StudEff<3 Then DrawStud(M,Q,C2,Sg,Owner,Sel);
   PK_LINE:If EdgesOn Then Begin
    MatApply(M,Q^.P[0],A); MatApply(M,Q^.P[1],B);
    AddLine(A,B,C2,Sel,Owner);
   End;
   PK_OPT:If EdgesOn Then Begin
    For I:=0 To 3 Do MatApply(M,Q^.P[I],O[I]);
    AddOptLine(O,C2,Sel,Owner);
   End;
   PK_TRI,PK_QUAD:Begin
    N:=Q^.Kind;
    For I:=0 To N-1 Do MatApply(M,Q^.P[I],FP[I]);
    PN:=PolyN;
    AddFace(N,Q^.Cull,Sg,C2,Owner);
    If(Q^.Col<>16)And(PolyN>PN)And(PolyTail<>Nil)Then PolyTail^.Z:=PolyTail^.Z-10;
   End;
  End;
  Q:=Q^.Next;
 End;
End;

Procedure RenderPiece(Q:PPiece;Const Parent:TMat;Sg0:Integer;PCode:LongInt;Owner:Integer;Sel:Boolean;Depth:Integer);
Var T:TMat; Sg,S:Integer; C:LongInt; P:PPart; Q2:PPiece;
Begin
 MatMul(Parent,Q^.M,T);
 Sg:=Sg0;
 If MatDet(Q^.M)<0 Then Sg:=-Sg;
 C:=Q^.Col; If(C=16)Or(C=24)Then C:=PCode;
 S:=PieceSub(Q);
 If S>=0 Then Begin
  If Depth<12 Then Begin
   Q2:=Models[S].First;
   While Q2<>Nil Do Begin
    RenderPiece(Q2,T,Sg,C,Owner,Sel,Depth+1);
    Q2:=Q2^.Next;
   End;
  End;
 End
  Else Begin
   P:=PiecePart(Q);
   If P<>Nil Then RenderPart(P,T,C,Sg,Owner,Sel);
  End;
End;

Procedure BuildScene(WithGhost:Boolean);
Var Q:PPiece; I,N:Integer;
Begin
 PolyReset;
 PolyOverflow:=False; PolyMax:=MAXPOLY;
 N:=0;
 Q:=Models[CurModel].First;
 While Q<>Nil Do Begin If PieceVisible(Q)Then Inc(N); Q:=Q^.Next; End;
 Case StudMode Of
  0:If N<=120 Then StudEff:=1 Else If N<=700 Then StudEff:=2 Else StudEff:=3;
  1:StudEff:=1;
  2:StudEff:=2;
 Else StudEff:=3;
 End;
 If HQMode And(N<=2500)Then StudEff:=1;
 I:=0;
 Q:=Models[CurModel].First;
 While Q<>Nil Do Begin
  Inc(I);
  If PieceVisible(Q)Then RenderPiece(Q,CamM,-1,7,I,Q^.Sel And(Not HQMode),0);
  Q:=Q^.Next;
 End;
 If WithGhost And(GhostPiece<>Nil)Then RenderPiece(GhostPiece,CamM,-1,7,0,False,0);
End;

{ Tri fusion de la liste des polygones : lointain d'abord (Z decroissant) }
Function MergePoly(A,B:PPoly):PPoly;
Var H,T:PPoly;
Begin
 H:=Nil; T:=Nil;
 While(A<>Nil)And(B<>Nil)Do Begin
  If A^.Z>=B^.Z Then Begin
   If T=Nil Then H:=A Else T^.Next:=A;
   T:=A; A:=A^.Next;
  End
   Else Begin
    If T=Nil Then H:=B Else T^.Next:=B;
    T:=B; B:=B^.Next;
   End;
 End;
 If A<>Nil Then Begin If T=Nil Then H:=A Else T^.Next:=A; End
 Else If B<>Nil Then Begin If T=Nil Then H:=B Else T^.Next:=B; End;
 MergePoly:=H;
End;

Function SortPolyList(L:PPoly):PPoly;
Var Slow,Fast,B:PPoly;
Begin
 If(L=Nil)Or(L^.Next=Nil)Then Begin SortPolyList:=L; Exit; End;
 Slow:=L; Fast:=L^.Next;
 While(Fast<>Nil)And(Fast^.Next<>Nil)Do Begin Slow:=Slow^.Next; Fast:=Fast^.Next^.Next; End;
 B:=Slow^.Next; Slow^.Next:=Nil;
 SortPolyList:=MergePoly(SortPolyList(L),SortPolyList(B));
End;

Procedure SortScene;
Begin
 PolyHead:=SortPolyList(PolyHead);
 PolyTail:=PolyHead;
 While(PolyTail<>Nil)And(PolyTail^.Next<>Nil)Do PolyTail:=PolyTail^.Next;
End;

{ Remplissage tramme (translucidite) d'un polygone convexe }
Procedure StipplePoly(Pl:PPoly;W,H:Integer);
Var
 I,J,Y,Y1,Y2,X,XL,XR,N:Integer;
 XA,YA,XB,YB:LongInt;
 T:LongInt;
Begin
 N:=Pl^.N;
 Y1:=Pl^.Y[0]; Y2:=Y1;
 For I:=1 To N-1 Do Begin
  If Pl^.Y[I]<Y1 Then Y1:=Pl^.Y[I];
  If Pl^.Y[I]>Y2 Then Y2:=Pl^.Y[I];
 End;
 If Y1<0 Then Y1:=0; If Y2>H-1 Then Y2:=H-1;
 For Y:=Y1 To Y2 Do Begin
  XL:=32000; XR:=-32000;
  For I:=0 To N-1 Do Begin
   J:=(I+1) Mod N;
   XA:=Pl^.X[I]; YA:=Pl^.Y[I]; XB:=Pl^.X[J]; YB:=Pl^.Y[J];
   If((YA<=Y)And(YB>=Y))Or((YB<=Y)And(YA>=Y))Then Begin
    If YA=YB Then Begin
     If XA<XL Then XL:=XA; If XB<XL Then XL:=XB;
     If XA>XR Then XR:=XA; If XB>XR Then XR:=XB;
    End
     Else Begin
      T:=XA+(XB-XA)*(Y-YA) Div (YB-YA);
      If T<XL Then XL:=T; If T>XR Then XR:=T;
     End;
   End;
  End;
  If XL<0 Then XL:=0; If XR>W-1 Then XR:=W-1;
  X:=XL;
  If((X+Y) And 1)<>0 Then Inc(X);
  While X<=XR Do Begin
   PutPixel(X,Y,Pl^.Col);
   Inc(X,2);
  End;
 End;
End;

Procedure PaintScene(W,H:Integer);
Var K,I,LastCol:Integer; Pl:PPoly; Pts:Array[0..3] Of PointType;
Begin
 LastCol:=-1; K:=0;
 Pl:=PolyHead;
 While Pl<>Nil Do Begin
  Inc(K);
  If K And 255=0 Then LatchMouse;
  If Pl^.N=2 Then Begin
   SetColor(Pl^.Col);
   Line(Pl^.X[0],Pl^.Y[0],Pl^.X[1],Pl^.Y[1]);
  End
   Else Begin
    For I:=0 To Pl^.N-1 Do Begin Pts[I].X:=Pl^.X[I]; Pts[I].Y:=Pl^.Y[I]; End;
    If(Pl^.Fl And 4)<>0 Then Begin
     SetColor(Pl^.Col);
     For I:=0 To Pl^.N-1 Do
      Line(Pts[I].X,Pts[I].Y,Pts[(I+1) Mod Pl^.N].X,Pts[(I+1) Mod Pl^.N].Y);
    End
     Else If(Pl^.Fl And 1)<>0 Then Begin
      StipplePoly(Pl,W,H);
      SetColor(Pl^.Col);
      For I:=0 To Pl^.N-1 Do
       Line(Pts[I].X,Pts[I].Y,Pts[(I+1) Mod Pl^.N].X,Pts[(I+1) Mod Pl^.N].Y);
     End
     Else Begin
      If LastCol<>Pl^.Col Then Begin
       SetFillStyle(SolidFill,Pl^.Col);
       SetColor(Pl^.Col);
       LastCol:=Pl^.Col;
      End;
      FillPoly(Pl^.N,Pts);
     End;
   End;
  Pl:=Pl^.Next;
 End;
End;

{ Trait 3D (espace monde) }
Procedure Line3(Const A,B:TVec;Col:Integer);
Var VA,VB:TVec; X1,Y1,X2,Y2:Integer; T:Real;
Begin
 MatApply(CamM,A,VA); MatApply(CamM,B,VB);
 If CamPersp Then Begin
  If(VA.Z<NEARZ)And(VB.Z<NEARZ)Then Exit;
  If VA.Z<NEARZ Then Begin
   T:=(NEARZ-VA.Z)/(VB.Z-VA.Z);
   VA.X:=VA.X+(VB.X-VA.X)*T; VA.Y:=VA.Y+(VB.Y-VA.Y)*T; VA.Z:=NEARZ;
  End
  Else If VB.Z<NEARZ Then Begin
   T:=(NEARZ-VB.Z)/(VA.Z-VB.Z);
   VB.X:=VB.X+(VA.X-VB.X)*T; VB.Y:=VB.Y+(VA.Y-VB.Y)*T; VB.Z:=NEARZ;
  End;
 End;
 Proj(VA,X1,Y1); Proj(VB,X2,Y2);
 SetColor(Col);
 Line(X1,Y1,X2,Y2);
End;

Procedure ComputeGround;
Var Mn,Mx:TVec; I:TMat;
Begin
 MatIdent(I);
 BoxEmpty(Mn,Mx);
 ModelBounds(CurModel,I,True,False,Mn,Mx,0);
 If BoxIsEmpty(Mn,Mx)Then GroundY:=0 Else GroundY:=Mx.Y;
End;

Procedure GridCol(K:Integer;Var C:Integer);
Begin
 Case BgIdx Of
  1:If K Mod 200=0 Then C:=0 Else C:=8;
  2:If K Mod 200=0 Then C:=15 Else C:=7;
  3:If K Mod 200=0 Then C:=7 Else C:=8;
 Else If K Mod 200=0 Then C:=8 Else C:=7;
 End;
End;

Procedure DrawGrid;
Var Mn,Mx:TVec; I:TMat; X0,X1,Z0,Z1,K:Integer; A,B:TVec; C:Integer;
Begin
 MatIdent(I);
 BoxEmpty(Mn,Mx);
 ModelBounds(CurModel,I,True,False,Mn,Mx,0);
 If BoxIsEmpty(Mn,Mx)Then Begin VSet(Mn,0,0,0); VSet(Mx,0,0,0); End;
 If Mn.X>-160 Then Mn.X:=-160; If Mx.X<160 Then Mx.X:=160;
 If Mn.Z>-160 Then Mn.Z:=-160; If Mx.Z<160 Then Mx.Z:=160;
 X0:=Trunc((Mn.X-60)/20)*20; X1:=Trunc((Mx.X+60)/20)*20;
 Z0:=Trunc((Mn.Z-60)/20)*20; Z1:=Trunc((Mx.Z+60)/20)*20;
 If X1-X0>1600 Then Begin X0:=-800; X1:=800; End;
 If Z1-Z0>1600 Then Begin Z0:=-800; Z1:=800; End;
 If GroundY=0 Then GroundY:=0;
 K:=X0;
 While K<=X1 Do Begin
  VSet(A,K,GroundY,Z0); VSet(B,K,GroundY,Z1);
  GridCol(K,C);
  Line3(A,B,C);
  Inc(K,20);
 End;
 K:=Z0;
 While K<=Z1 Do Begin
  VSet(A,X0,GroundY,K); VSet(B,X1,GroundY,K);
  GridCol(K,C);
  Line3(A,B,C);
  Inc(K,20);
 End;
End;

{ Boite orientee de la piece (contour de selection) }
Procedure DrawPieceBox(Q:PPiece;Col:Integer);
Var P:PPart; A,B,V:TVec; C:Array[0..7] Of TVec; I:Integer; Mn,Mx:TVec;
Begin
 If FindModel(Q^.Name)>=0 Then Begin
  PieceBounds(Q,False,Mn,Mx);
  A:=Mn; B:=Mx;
  For I:=0 To 7 Do Begin
   If I And 1=0 Then V.X:=A.X Else V.X:=B.X;
   If I And 2=0 Then V.Y:=A.Y Else V.Y:=B.Y;
   If I And 4=0 Then V.Z:=A.Z Else V.Z:=B.Z;
   C[I]:=V;
  End;
 End
  Else Begin
   P:=PiecePart(Q);
   If P=Nil Then Exit;
   CalcBBox(P);
   A:=P^.AMin; B:=P^.AMax;
   For I:=0 To 7 Do Begin
    If I And 1=0 Then V.X:=A.X Else V.X:=B.X;
    If I And 2=0 Then V.Y:=A.Y Else V.Y:=B.Y;
    If I And 4=0 Then V.Z:=A.Z Else V.Z:=B.Z;
    MatApply(Q^.M,V,C[I]);
   End;
  End;
 For I:=0 To 3 Do Begin
  Line3(C[I*2],C[I*2+1],Col);
 End;
 Line3(C[0],C[2],Col); Line3(C[1],C[3],Col); Line3(C[4],C[6],Col); Line3(C[5],C[7],Col);
 Line3(C[0],C[4],Col); Line3(C[1],C[5],Col); Line3(C[2],C[6],Col); Line3(C[3],C[7],Col);
End;

Procedure DrawGizmo(Var V:TView);
Var OX,OY,I:Integer; Ax:TVec; D:Array[0..2] Of TVec; Cols:Array[0..2] Of Integer; Lb:Array[0..2] Of Char;
Begin
 OX:=34; OY:=V.Y2-V.Y1-30;
 Cols[0]:=12; Cols[1]:=10; Cols[2]:=9;
 Lb[0]:='X'; Lb[1]:='Y'; Lb[2]:='Z';
 For I:=0 To 2 Do Begin
  VSet(Ax,0,0,0);
  If I=0 Then Ax.X:=1 Else If I=1 Then Ax.Y:=1 Else Ax.Z:=1;
  SetColor(Cols[I]);
  Line(OX,OY,OX+Round(CamM.R[0,0]*Ax.X*24+CamM.R[0,1]*Ax.Y*24+CamM.R[0,2]*Ax.Z*24),
             OY-Round(CamM.R[1,0]*Ax.X*24+CamM.R[1,1]*Ax.Y*24+CamM.R[1,2]*Ax.Z*24));
  OutTextXY(OX+Round(CamM.R[0,0]*Ax.X*30+CamM.R[0,1]*Ax.Y*30+CamM.R[0,2]*Ax.Z*30)-3,
            OY-Round(CamM.R[1,0]*Ax.X*30+CamM.R[1,1]*Ax.Y*30+CamM.R[1,2]*Ax.Z*30)-4,Lb[I]);
 End;
End;

Procedure ViewSelectionBoxes;
Var Q:PPiece;
Begin
 Q:=Models[CurModel].First;
 While Q<>Nil Do Begin
  If Q^.Sel And PieceVisible(Q)Then Begin
   If Q^.Locked Then DrawPieceBox(Q,9) Else DrawPieceBox(Q,12);
  End;
  Q:=Q^.Next;
 End;
End;

Procedure DrawEditGizmo(Var V:TView); Forward;

Function BgColSel:Integer;
Begin
 Case BgIdx Of 1:BgColSel:=7; 2:BgColSel:=8; 3:BgColSel:=0; Else BgColSel:=15; End;
End;

{ Dessine une vue (rectangle ecran de la vue) }
Procedure RenderView(Var V:TView;Active:Boolean;WithGhost:Boolean);
Var W,H:Integer;
Begin
 W:=V.X2-V.X1+1; H:=V.Y2-V.Y1+1;
 If(W<8)Or(H<8)Then Exit;
 If CacheCount>CACHE_MAX Then FlushCache;
 SetViewPort(V.X1,V.Y1,V.X2,V.Y2,True);
 SetFillStyle(SolidFill,BgColSel);
 Bar(0,0,W-1,H-1);
 SetupCamera(V);
 ComputeGround;
 If GridOn Then DrawGrid;
 BuildScene(WithGhost);
 SortScene;
 PaintScene(W,H);
 ViewSelectionBoxes;
 If Active And(Tool=TL_SELECT)Then DrawEditGizmo(V);
 DrawGizmo(V);
 SetColor(8);
 OutTextXY(4,4,Fx(V.Name));
 If PolyOverflow Then Begin SetColor(4); OutTextXY(4,14,Fx('M\emoire gr.')); End;
 SetViewPort(0,0,ScreenW-1,ScreenH-1,False);
 If Active And(ViewCount>1)Then Begin
  SetColor(UI_SEL);
  Rectangle(V.X1,V.Y1,V.X2,V.Y2);
  Rectangle(V.X1+1,V.Y1+1,V.X2-1,V.Y2-1);
 End
  Else Begin
   SetColor(UI_SH);
   Rectangle(V.X1,V.Y1,V.X2,V.Y2);
  End;
End;

{ Point dans polygone (coordonnees entieres) }
Function PolyHit(Pl:PPoly;PX,PY:Integer):Boolean;
Var I,J:Integer; C:Boolean; XI,YI,XJ,YJ:LongInt;
Begin
 C:=False;
 J:=Pl^.N-1;
 For I:=0 To Pl^.N-1 Do Begin
  XI:=Pl^.X[I]; YI:=Pl^.Y[I]; XJ:=Pl^.X[J]; YJ:=Pl^.Y[J];
  If((YI>PY)<>(YJ>PY))Then
   If PX<(XJ-XI)*(PY-YI) Div (YJ-YI)+XI Then C:=Not C;
  J:=I;
 End;
 PolyHit:=C;
End;

{ Piece sous le pointeur (coordonnees relatives a la vue) ; 0 si aucune }
Function PickPiece(Var V:TView;PX,PY:Integer):Integer;
Var Pl:PPoly; R:Integer;
Begin
 PickPiece:=0;
 SetupCamera(V);
 BuildScene(False);
 SortScene;
 R:=0;
 { ordre de peintre : le dernier polygone touche est le plus proche }
 Pl:=PolyHead;
 While Pl<>Nil Do Begin
  If(Pl^.N>=3)And(Pl^.Owner>0)Then
   If PolyHit(Pl,PX,PY)Then R:=Pl^.Owner;
  Pl:=Pl^.Next;
 End;
 PickPiece:=R;
End;

Function PieceByIndex(N:Integer):PPiece;
Var Q:PPiece; I:Integer;
Begin
 Q:=Models[CurModel].First; I:=1;
 While(Q<>Nil)And(I<N)Do Begin Q:=Q^.Next; Inc(I); End;
 PieceByIndex:=Q;
End;

{ Rayon ecran -> monde }
Procedure ScreenRay(Var V:TView;PX,PY:Integer;Var O,D:TVec);
Var R,U,F:TVec; DX,DY:Real;
Begin
 SetupCamera(V);
 VSet(R,CamM.R[0,0],CamM.R[0,1],CamM.R[0,2]);
 VSet(U,CamM.R[1,0],CamM.R[1,1],CamM.R[1,2]);
 VSet(F,CamM.R[2,0],CamM.R[2,1],CamM.R[2,2]);
 DX:=PX-CamCX; DY:=-(PY-CamCY);
 If CamPersp Then Begin
  O:=CamPos;
  D.X:=F.X+R.X*DX/CamFocal+U.X*DY/CamFocal;
  D.Y:=F.Y+R.Y*DX/CamFocal+U.Y*DY/CamFocal;
  D.Z:=F.Z+R.Z*DX/CamFocal+U.Z*DY/CamFocal;
  VNorm(D);
 End
  Else Begin
   O.X:=CamPos.X+(R.X*DX+U.X*DY)/CamOrtho;
   O.Y:=CamPos.Y+(R.Y*DX+U.Y*DY)/CamOrtho;
   O.Z:=CamPos.Z+(R.Z*DX+U.Z*DY)/CamOrtho;
   D:=F;
  End;
End;

{ Intersection du rayon avec le plan horizontal Y=Y0 }
Function RayPlaneY(Const O,D:TVec;Y0:Real;Var X,Z:Real):Boolean;
Var T:Real;
Begin
 RayPlaneY:=False;
 If Abs(D.Y)<0.0001 Then Exit;
 T:=(Y0-O.Y)/D.Y;
 If(T<0)And CamPersp Then Exit;
 X:=O.X+D.X*T; Z:=O.Z+D.Z*T;
 RayPlaneY:=True;
End;

{ Position ecran d'un point monde (vue deja configuree) }
Procedure WorldToScreen(Const P:TVec;Var SX,SY:Integer;Var Vis:Boolean);
Var O:TVec;
Begin
 MatApply(CamM,P,O);
 Vis:=(Not CamPersp)Or(O.Z>=NEARZ);
 Proj(O,SX,SY);
End;

{ ====================================================================== }
{ Vues et camera                                                         }
{ ====================================================================== }

Var
 VX1,VY1,VX2,VY2:Integer;     { zone des vues }
 DockX,PanY1,PanY2,TabY,ColY,ColY2:Integer;
 FullRedraw:Boolean;

Procedure ViewPreset(Var V:TView;K:Integer);
Begin
 Case K Of
  0:Begin V.Persp:=True; V.Yaw:=140; V.Pitch:=28; V.Name:='Vue 3D'; End;
  1:Begin V.Persp:=False; V.Yaw:=180; V.Pitch:=0; V.Name:='Avant'; End;
  2:Begin V.Persp:=False; V.Yaw:=0; V.Pitch:=0; V.Name:=Fx('Arri\gre'); End;
  3:Begin V.Persp:=False; V.Yaw:=-90; V.Pitch:=0; V.Name:='Gauche'; End;
  4:Begin V.Persp:=False; V.Yaw:=90; V.Pitch:=0; V.Name:='Droite'; End;
  5:Begin V.Persp:=False; V.Yaw:=180; V.Pitch:=89.5; V.Name:='Dessus'; End;
  6:Begin V.Persp:=False; V.Yaw:=180; V.Pitch:=-89.5; V.Name:='Dessous'; End;
 End;
End;

Procedure LayoutScreen;
Begin
 VX1:=0; VY1:=MENU_H+TB_H+TAB_H;
 VX2:=ScreenW-DOCK_W-4; VY2:=ScreenH-ST_H-1;
 DockX:=ScreenW-DOCK_W;
 PanY1:=VY1; PanY2:=VY1+232;
 TabY:=PanY2+2;
 ColY:=TabY+19; ColY2:=VY2;
End;

Procedure LayoutViews;
Var I,W,H,MX2,MY2:Integer;
Begin
 If ViewCount=1 Then Begin
  Views[ActiveView].X1:=VX1; Views[ActiveView].Y1:=VY1;
  Views[ActiveView].X2:=VX2; Views[ActiveView].Y2:=VY2;
 End
  Else Begin
   MX2:=(VX1+VX2) Div 2; MY2:=(VY1+VY2) Div 2;
   Views[0].X1:=VX1; Views[0].Y1:=VY1; Views[0].X2:=MX2-1; Views[0].Y2:=MY2-1;
   Views[1].X1:=MX2; Views[1].Y1:=VY1; Views[1].X2:=VX2; Views[1].Y2:=MY2-1;
   Views[2].X1:=VX1; Views[2].Y1:=MY2; Views[2].X2:=MX2-1; Views[2].Y2:=VY2;
   Views[3].X1:=MX2; Views[3].Y1:=MY2; Views[3].X2:=VX2; Views[3].Y2:=VY2;
  End;
End;

Procedure ZoomFit(Var V:TView);
Var Mn,Mx:TVec; I:TMat; R:Real; W,H:Integer;
Begin
 MatIdent(I);
 BoxEmpty(Mn,Mx);
 ModelBounds(CurModel,I,False,False,Mn,Mx,0);
 If BoxIsEmpty(Mn,Mx)Then Begin
  VSet(V.Tgt,0,-40,0); R:=260;
 End
  Else Begin
   VSet(V.Tgt,(Mn.X+Mx.X)/2,(Mn.Y+Mx.Y)/2,(Mn.Z+Mx.Z)/2);
   R:=Sqrt(Sqr(Mx.X-Mn.X)+Sqr(Mx.Y-Mn.Y)+Sqr(Mx.Z-Mn.Z))/2;
   If R<60 Then R:=60;
  End;
 W:=V.X2-V.X1+1; H:=V.Y2-V.Y1+1;
 V.Dist:=R/Sin(V.Fov*Pi/360)*1.08;
 If W<H Then V.Dist:=V.Dist*H/W;
 If Min(W,H)>0 Then V.Zoom:=(Min(W,H)/2)/R*0.92 Else V.Zoom:=1;
End;

Procedure InitViews;
Var I:Integer;
Begin
 For I:=0 To MAXVIEW-1 Do Begin
  Views[I].Dist:=800; Views[I].Zoom:=1; Views[I].Fov:=30; VSet(Views[I].Tgt,0,-40,0);
  Views[I].X1:=0; Views[I].Y1:=0; Views[I].X2:=100; Views[I].Y2:=100;
 End;
 ViewPreset(Views[0],0);
 ViewPreset(Views[1],5);
 ViewPreset(Views[2],4);
 ViewPreset(Views[3],1);
 ViewCount:=1; ActiveView:=0;
 LayoutViews;
 For I:=0 To MAXVIEW-1 Do ZoomFit(Views[I]);
End;

Procedure FitAllViews;
Var I:Integer;
Begin
 LayoutViews;
 For I:=0 To MAXVIEW-1 Do Begin
  If ViewCount=1 Then Begin
   If I<>ActiveView Then Begin
    Views[I].X1:=VX1; Views[I].Y1:=VY1; Views[I].X2:=VX2; Views[I].Y2:=VY2;
   End;
  End;
  ZoomFit(Views[I]);
 End;
End;

Procedure PanView(Var V:TView;DX,DY:Integer);
Var S:Real; H:Integer;
Begin
 SetupCamera(V);
 H:=V.Y2-V.Y1+1;
 If V.Persp Then S:=2*V.Dist*Sin(V.Fov*Pi/360)/Cos(V.Fov*Pi/360)/H Else S:=1/V.Zoom;
 V.Tgt.X:=V.Tgt.X-CamM.R[0,0]*DX*S+CamM.R[1,0]*DY*S;
 V.Tgt.Y:=V.Tgt.Y-CamM.R[0,1]*DX*S+CamM.R[1,1]*DY*S;
 V.Tgt.Z:=V.Tgt.Z-CamM.R[0,2]*DX*S+CamM.R[1,2]*DY*S;
End;

Procedure ZoomView(Var V:TView;F:Real);
Begin
 If V.Persp Then Begin
  V.Dist:=V.Dist*F;
  If V.Dist<40 Then V.Dist:=40; If V.Dist>60000 Then V.Dist:=60000;
 End
  Else Begin
   V.Zoom:=V.Zoom/F;
   If V.Zoom<0.02 Then V.Zoom:=0.02; If V.Zoom>40 Then V.Zoom:=40;
  End;
End;

Procedure OrbitView(Var V:TView;DX,DY:Integer);
Begin
 V.Yaw:=V.Yaw-DX*0.6;
 V.Pitch:=V.Pitch+DY*0.6;
 If V.Pitch>89.5 Then V.Pitch:=89.5;
 If V.Pitch<-89.5 Then V.Pitch:=-89.5;
 While V.Yaw>=360 Do V.Yaw:=V.Yaw-360;
 While V.Yaw<0 Do V.Yaw:=V.Yaw+360;
 If(V.Name='Avant')Or(V.Name='Droite')Or(V.Name='Gauche')Or(V.Name='Dessus')Or(V.Name='Dessous')Then V.Name:='Vue 3D';
End;

{ ====================================================================== }
{ Raccourcis clavier (liste chainee) et menus                           }
{ ====================================================================== }

Procedure BindClear;
Var B,N:PBind;
Begin
 B:=BindHead;
 While B<>Nil Do Begin N:=B^.Next; Dispose(B); B:=N; End;
 BindHead:=Nil;
End;

Procedure BindAdd(Key,Cmd:Integer);
Var B,T:PBind;
Begin
 New(B); B^.Key:=Key; B^.Cmd:=Cmd; B^.Next:=Nil;
 If BindHead=Nil Then BindHead:=B
 Else Begin T:=BindHead; While T^.Next<>Nil Do T:=T^.Next; T^.Next:=B; End;
End;

Function BindCmd(Key:Integer):Integer;
Var B:PBind;
Begin
 B:=BindHead;
 While B<>Nil Do Begin
  If B^.Key=Key Then Begin BindCmd:=B^.Cmd; Exit; End;
  B:=B^.Next;
 End;
 BindCmd:=0;
End;

Function BindKeyOf(Cmd:Integer):Integer;
Var B:PBind;
Begin
 B:=BindHead;
 While B<>Nil Do Begin
  If B^.Cmd=Cmd Then Begin BindKeyOf:=B^.Key; Exit; End;
  B:=B^.Next;
 End;
 BindKeyOf:=-1;
End;

{ Remplace (ou ajoute) la touche d'une commande ; la touche est retiree d'une autre commande }
Procedure BindSet(Key,Cmd:Integer);
Var B:PBind;
Begin
 B:=BindHead;
 While B<>Nil Do Begin
  If B^.Key=Key Then B^.Cmd:=0;
  B:=B^.Next;
 End;
 B:=BindHead;
 While B<>Nil Do Begin
  If B^.Cmd=Cmd Then Begin B^.Key:=Key; Exit; End;
  B:=B^.Next;
 End;
 BindAdd(Key,Cmd);
End;

Function KeyName(Key:Integer):String;
Begin
 If Key<0 Then Begin KeyName:=''; Exit; End;
 If Key>=256 Then Begin
  Case Key-256 Of
   59..68:KeyName:='F'+IntStr(Key-256-58);
   71:KeyName:='Debut'; 72:KeyName:='Haut'; 73:KeyName:='PgHaut'; 75:KeyName:='Gauche';
   77:KeyName:='Droite'; 79:KeyName:='Fin'; 80:KeyName:='Bas'; 81:KeyName:='PgBas';
   82:KeyName:='Inser'; 83:KeyName:='Suppr'; 146:KeyName:='Ctrl+Ins'; 107:KeyName:='Alt+F4';
   33:KeyName:='Alt+F'; 18:KeyName:='Alt+E'; 30:KeyName:='Alt+A'; 25:KeyName:='Alt+P';
   20:KeyName:='Alt+T'; 31:KeyName:='Alt+S'; 35:KeyName:='Alt+H';
  Else KeyName:='#'+IntStr(Key-256);
  End;
  Exit;
 End;
 Case Key Of
  1..26:If Key=9 Then KeyName:='Tab' Else If Key=13 Then KeyName:='Entree' Else KeyName:='Ctrl+'+Chr(Key+64);
  27:KeyName:='Echap';
  Else KeyName:=Chr(Key);
 End;
End;

Procedure InitKeys;
Begin
 BindClear;
 BindAdd(14,CM_NEW); BindAdd(15,CM_OPEN); BindAdd(19,CM_SAVE); BindAdd(256+107,CM_QUIT);
 BindAdd(3,CM_QUIT);
 BindAdd(26,CM_UNDO); BindAdd(25,CM_REDO); BindAdd(24,CM_CUT); BindAdd(256+146,CM_COPY);
 BindAdd(22,CM_PASTE); BindAdd(256+83,CM_DELETE); BindAdd(1,CM_SELALL); BindAdd(4,CM_SELNONE);
 BindAdd(Ord('a'),CM_ADDMODE);
 BindAdd(Ord('v'),CM_VIEWS); BindAdd(Ord('p'),CM_PERSP);
 BindAdd(Ord('0'),CM_V_HOME); BindAdd(Ord('1'),CM_V_FRONT); BindAdd(Ord('2'),CM_V_BACK);
 BindAdd(Ord('3'),CM_V_LEFT); BindAdd(Ord('4'),CM_V_RIGHT); BindAdd(Ord('5'),CM_V_TOP);
 BindAdd(Ord('6'),CM_V_BOTTOM); BindAdd(Ord('+'),CM_ZOOMIN); BindAdd(Ord('-'),CM_ZOOMOUT);
 BindAdd(Ord('f'),CM_FIT); BindAdd(Ord('g'),CM_GRID); BindAdd(Ord('e'),CM_EDGES);
 BindAdd(Ord('w'),CM_WIRE); BindAdd(Ord('t'),CM_STUDS);
 BindAdd(256+60,CM_PN_PARTS); BindAdd(256+61,CM_PN_PROPS); BindAdd(256+62,CM_PN_TIME);
 BindAdd(9,CM_NEXTVIEW);
 BindAdd(256+82,CM_INSERT); BindAdd(2,CM_DUP); BindAdd(Ord('b'),CM_DUP);
 BindAdd(256+73,CM_UP8); BindAdd(256+81,CM_DN8); BindAdd(256+71,CM_UP24); BindAdd(256+79,CM_DN24);
 BindAdd(Ord('x'),CM_RXP); BindAdd(Ord('X'),CM_RXM); BindAdd(Ord('y'),CM_RYP);
 BindAdd(Ord('Y'),CM_RYM); BindAdd(Ord('z'),CM_RZP); BindAdd(Ord('Z'),CM_RZM);
 BindAdd(Ord('h'),CM_HIDE); BindAdd(7,CM_GROUP); BindAdd(21,CM_UNGROUP);
 BindAdd(12,CM_LOCK); BindAdd(11,CM_UNLOCK); BindAdd(27,CM_SELTOOL);
 BindAdd(Ord('.'),CM_STEP_NEXT); BindAdd(Ord(','),CM_STEP_PREV); BindAdd(Ord('['),CM_STEP_FIRST);
 BindAdd(Ord(']'),CM_STEP_LAST); BindAdd(Ord('m'),CM_SUB_MAIN);
 BindAdd(Ord('k'),CM_KEY_ADD); BindAdd(Ord('l'),CM_KEY_PLAY);
 BindAdd(256+59,CM_HELP); BindAdd(256+64,CM_NEXTDOC);
End;

Procedure MC(M,I,Cmd:Integer;Const Cap:String);
Begin
 Menus[M].Items[I].Caption:=Fx(Cap);
 Menus[M].Items[I].Cmd:=Cmd;
 Menus[M].Items[I].Shortcut:='';
 Menus[M].Items[I].Enabled:=True;
 Menus[M].Items[I].Checked:=False;
 Menus[M].Items[I].Separator:=(Cap='-');
 If I>=Menus[M].ItemCount Then Menus[M].ItemCount:=I+1;
End;

Procedure UpdateShortcuts;
Var M,I,K:Integer;
Begin
 For M:=0 To MENU_COUNT-1 Do
  For I:=0 To Menus[M].ItemCount-1 Do
   If Menus[M].Items[I].Cmd<>0 Then Begin
    K:=BindKeyOf(Menus[M].Items[I].Cmd);
    Menus[M].Items[I].Shortcut:=Copy(KeyName(K),1,12);
   End;
End;

Procedure InitMenus;
Var I,J:Integer;
Begin
 For I:=0 To MENU_COUNT-1 Do Begin
  Menus[I].ItemCount:=0;
  For J:=0 To 23 Do Begin
   Menus[I].Items[J].Caption:=''; Menus[I].Items[J].Shortcut:=''; Menus[I].Items[J].Cmd:=0;
   Menus[I].Items[J].Enabled:=True; Menus[I].Items[J].Checked:=False;
   Menus[I].Items[J].Separator:=False;
  End;
 End;
 Menus[M_FILE].Title:=Fx('Fichier');
 MC(M_FILE,0,CM_NEW,'Nouveau');
 MC(M_FILE,1,CM_OPEN,'Ouvrir...');
 MC(M_FILE,2,CM_SAVE,'Enregistrer');
 MC(M_FILE,3,CM_SAVEAS,'Enregistrer sous...');
 MC(M_FILE,4,0,'-');
 MC(M_FILE,5,CM_EXP_IMG,'Exporter l''image...');
 MC(M_FILE,6,CM_EXP_HTML,'Exporter instructions HTML...');
 MC(M_FILE,7,CM_EXP_POV,'Exporter POV-Ray...');
 MC(M_FILE,8,CM_EXP_OBJ,'Exporter Wavefront OBJ...');
 MC(M_FILE,9,CM_EXP_3DS,'Exporter 3D Studio...');
 MC(M_FILE,10,CM_EXP_BL,'Exporter BrickLink XML...');
 MC(M_FILE,11,CM_EXP_LIST,'Exporter liste des pi\gces...');
 MC(M_FILE,12,CM_IMP_BL,'Importer BrickLink XML...');
 MC(M_FILE,13,0,'-');
 MC(M_FILE,14,CM_PARTSUSED,'Pi\gces utilis\ees...');
 MC(M_FILE,15,CM_INFO,'Informations du mod\gle...');
 MC(M_FILE,16,CM_PREFS,'Pr\ef\erences...');
 MC(M_FILE,17,CM_REINDEX,'R\eindexer la biblioth\gque');
 MC(M_FILE,18,0,'-');
 MC(M_FILE,19,CM_DOCS,'Documents ouverts...');
 MC(M_FILE,20,CM_CLOSEDOC,'Fermer le document');
 MC(M_FILE,21,CM_QUIT,'Quitter');

 Menus[M_EDIT].Title:=Fx('\Edition');
 MC(M_EDIT,0,CM_UNDO,'Annuler');
 MC(M_EDIT,1,CM_REDO,'R\etablir');
 MC(M_EDIT,2,0,'-');
 MC(M_EDIT,3,CM_CUT,'Couper');
 MC(M_EDIT,4,CM_COPY,'Copier');
 MC(M_EDIT,5,CM_PASTE,'Coller');
 MC(M_EDIT,6,CM_DELETE,'Supprimer');
 MC(M_EDIT,7,0,'-');
 MC(M_EDIT,8,CM_SELALL,'Tout s\electionner');
 MC(M_EDIT,9,CM_SELNONE,'Aucune s\election');
 MC(M_EDIT,10,CM_SELINV,'Inverser la s\election');
 MC(M_EDIT,11,CM_SELCOL,'M\eme couleur');
 MC(M_EDIT,12,CM_SELPART,'M\eme pi\gce');
 MC(M_EDIT,13,CM_ADDMODE,'Mode ajout \a la s\election');

 Menus[M_VIEW].Title:=Fx('Affichage');
 MC(M_VIEW,0,CM_VIEWS,'Une vue / quatre vues');
 MC(M_VIEW,1,CM_PERSP,'Perspective / ortho');
 MC(M_VIEW,2,0,'-');
 MC(M_VIEW,3,CM_V_HOME,'Vue 3D');
 MC(M_VIEW,4,CM_V_FRONT,'Avant');
 MC(M_VIEW,5,CM_V_BACK,'Arri\gre');
 MC(M_VIEW,6,CM_V_LEFT,'Gauche');
 MC(M_VIEW,7,CM_V_RIGHT,'Droite');
 MC(M_VIEW,8,CM_V_TOP,'Dessus');
 MC(M_VIEW,9,CM_V_BOTTOM,'Dessous');
 MC(M_VIEW,10,0,'-');
 MC(M_VIEW,11,CM_ZOOMIN,'Zoom avant');
 MC(M_VIEW,12,CM_ZOOMOUT,'Zoom arri\gre');
 MC(M_VIEW,13,CM_FIT,'Ajuster \a la fen\hetre');
 MC(M_VIEW,14,0,'-');
 MC(M_VIEW,15,CM_GRID,'Grille');
 MC(M_VIEW,16,CM_EDGES,'Ar\etes');
 MC(M_VIEW,17,CM_WIRE,'Mode filaire');
 MC(M_VIEW,18,CM_STUDS,'D\etail des tenons');
 MC(M_VIEW,19,0,'-');
 MC(M_VIEW,20,CM_PN_PARTS,'Panneau Pi\gces');
 MC(M_VIEW,21,CM_PN_PROPS,'Panneau Propri\et\es');
 MC(M_VIEW,22,CM_PN_TIME,'Panneau Chronologie');

 Menus[M_PIECE].Title:=Fx('Pi\gce');
 MC(M_PIECE,0,CM_INSERT,'Ins\erer la pi\gce choisie');
 MC(M_PIECE,1,CM_DUP,'Dupliquer');
 MC(M_PIECE,2,0,'-');
 MC(M_PIECE,3,CM_UP8,'Monter d''une plaque');
 MC(M_PIECE,4,CM_DN8,'Descendre d''une plaque');
 MC(M_PIECE,5,CM_UP24,'Monter d''une brique');
 MC(M_PIECE,6,CM_DN24,'Descendre d''une brique');
 MC(M_PIECE,7,0,'-');
 MC(M_PIECE,8,CM_RXP,'Pivoter X +90');
 MC(M_PIECE,9,CM_RXM,'Pivoter X -90');
 MC(M_PIECE,10,CM_RYP,'Pivoter Y +90');
 MC(M_PIECE,11,CM_RYM,'Pivoter Y -90');
 MC(M_PIECE,12,CM_RZP,'Pivoter Z +90');
 MC(M_PIECE,13,CM_RZM,'Pivoter Z -90');
 MC(M_PIECE,14,0,'-');
 MC(M_PIECE,15,CM_APPLYCOL,'Appliquer la couleur courante');
 MC(M_PIECE,16,CM_HIDE,'Masquer la s\election');
 MC(M_PIECE,17,CM_SHOWALL,'Tout afficher');
 MC(M_PIECE,18,0,'-');
 MC(M_PIECE,19,CM_GROUP,'Grouper');
 MC(M_PIECE,20,CM_UNGROUP,'Dissocier');
 MC(M_PIECE,21,CM_LOCK,'Verrouiller');
 MC(M_PIECE,22,CM_UNLOCK,'D\everrouiller');

 Menus[M_XFORM].Title:=Fx('Transf.');
 MC(M_XFORM,0,CM_AL_L,'Aligner \a gauche');
 MC(M_XFORM,1,CM_AL_R,'Aligner \a droite');
 MC(M_XFORM,2,CM_AL_F,'Aligner devant');
 MC(M_XFORM,3,CM_AL_B,'Aligner derri\gre');
 MC(M_XFORM,4,CM_AL_T,'Aligner en haut');
 MC(M_XFORM,5,CM_AL_D,'Aligner en bas');
 MC(M_XFORM,6,CM_CEN_X,'Centrer en X');
 MC(M_XFORM,7,CM_CEN_Z,'Centrer en Z');
 MC(M_XFORM,8,0,'-');
 MC(M_XFORM,9,CM_DIST_X,'R\epartir en X');
 MC(M_XFORM,10,CM_DIST_Y,'R\epartir en Y');
 MC(M_XFORM,11,CM_DIST_Z,'R\epartir en Z');
 MC(M_XFORM,12,0,'-');
 MC(M_XFORM,13,CM_MIR_X,'Miroir X');
 MC(M_XFORM,14,CM_MIR_Y,'Miroir Y');
 MC(M_XFORM,15,CM_MIR_Z,'Miroir Z');
 MC(M_XFORM,16,0,'-');
 MC(M_XFORM,17,CM_ARRAY,'Tableau (copies)...');
 MC(M_XFORM,18,CM_NUMXF,'Transformation num\erique...');
 MC(M_XFORM,19,CM_PIVOT,'Pivot : centre / pi\gce / origine');

 Menus[M_STEP].Title:=Fx('\Etapes');
 MC(M_STEP,0,CM_STEP_NEXT,'\Etape suivante');
 MC(M_STEP,1,CM_STEP_PREV,'\Etape pr\ec\edente');
 MC(M_STEP,2,CM_STEP_FIRST,'Premi\gre \etape');
 MC(M_STEP,3,CM_STEP_LAST,'Derni\gre \etape');
 MC(M_STEP,4,0,'-');
 MC(M_STEP,5,CM_STEP_INS,'Ins\erer une \etape');
 MC(M_STEP,6,CM_STEP_DEL,'Supprimer l''\etape');
 MC(M_STEP,7,CM_STEP_SEL,'S\election vers \etape courante');

 Menus[M_SUB].Title:=Fx('Sous-mod.');
 MC(M_SUB,0,CM_SUB_NEW,'Nouveau sous-mod\gle...');
 MC(M_SUB,1,CM_SUB_FROMSEL,'Cr\eer depuis la s\election...');
 MC(M_SUB,2,CM_SUB_INS,'Ins\erer un sous-mod\gle...');
 MC(M_SUB,3,0,'-');
 MC(M_SUB,4,CM_SUB_EDIT,'Modifier un sous-mod\gle...');
 MC(M_SUB,5,CM_SUB_MAIN,'Mod\gle principal');
 MC(M_SUB,6,CM_SUB_DEL,'Supprimer le sous-mod\gle');

 Menus[M_CAM].Title:=Fx('Cam\era');
 MC(M_CAM,0,CM_CAM_NEW,'Enregistrer la vue comme cam\era...');
 MC(M_CAM,1,CM_CAM_GO,'Aller \a une cam\era...');
 MC(M_CAM,2,CM_CAM_DEL,'Supprimer une cam\era...');
 MC(M_CAM,3,CM_FOV,'Champ de vision...');
 MC(M_CAM,4,0,'-');
 MC(M_CAM,5,CM_KEY_ADD,'Ajouter une image cl\e');
 MC(M_CAM,6,CM_KEY_DEL,'Supprimer les images cl\es');
 MC(M_CAM,7,CM_KEY_PLAY,'Lire l''animation');
 MC(M_CAM,8,CM_STEPS_PLAY,'Lire les \etapes');
 MC(M_CAM,9,CM_ANIM_EXP,'Exporter l''animation...');

 Menus[M_HELP].Title:=Fx('Aide');
 MC(M_HELP,0,CM_HELP,'Utilisation');
 MC(M_HELP,1,CM_KEYS,'Personnaliser les raccourcis...');
 MC(M_HELP,2,0,'-');
 MC(M_HELP,3,CM_ABOUT,'A propos de Cadre de Bloc');
 For I:=0 To MENU_COUNT-1 Do Menus[I].Width:=220;
 Menus[M_FILE].Width:=252;
 Menus[M_VIEW].Width:=236;
 Menus[M_PIECE].Width:=252;
 Menus[M_XFORM].Width:=268;
 Menus[M_STEP].Width:=244;
 Menus[M_SUB].Width:=252;
 Menus[M_CAM].Width:=292;
 Menus[M_HELP].Width:=268;
 UpdateShortcuts;
End;

Procedure UpdateMenuChecks;
Var M,I:Integer;
 Procedure Chk(Cmd:Integer;V:Boolean);
 Var K,J:Integer;
 Begin
  For K:=0 To MENU_COUNT-1 Do
   For J:=0 To Menus[K].ItemCount-1 Do
    If Menus[K].Items[J].Cmd=Cmd Then Menus[K].Items[J].Checked:=V;
 End;
 Procedure Ena(Cmd:Integer;V:Boolean);
 Var K,J:Integer;
 Begin
  For K:=0 To MENU_COUNT-1 Do
   For J:=0 To Menus[K].ItemCount-1 Do
    If Menus[K].Items[J].Cmd=Cmd Then Menus[K].Items[J].Enabled:=V;
 End;
Begin
 Chk(CM_VIEWS,ViewCount=4);
 Chk(CM_PERSP,Views[ActiveView].Persp);
 Chk(CM_GRID,GridOn); Chk(CM_EDGES,EdgesOn); Chk(CM_WIRE,WireOn); Chk(CM_STUDS,StudMode<>0);
 Chk(CM_PN_PARTS,PanelSel=PN_PARTS); Chk(CM_PN_PROPS,PanelSel=PN_PROPS); Chk(CM_PN_TIME,PanelSel=PN_TIME);
 Chk(CM_ADDMODE,AddMode);
 Ena(CM_UNDO,UndoN>0); Ena(CM_REDO,RedoN>0); Ena(CM_PASTE,ClipN>0);
 Ena(CM_SUB_MAIN,CurModel<>0); Ena(CM_SUB_DEL,CurModel<>0);
 Ena(CM_SUB_EDIT,ModelCount>1); Ena(CM_SUB_INS,ModelCount>1);
 Ena(CM_CAM_GO,CamHead<>Nil); Ena(CM_CAM_DEL,CamHead<>Nil);
 Ena(CM_KEY_PLAY,KeyHead<>Nil); Ena(CM_KEY_DEL,KeyHead<>Nil);
End;

{ La barre de menus est celle de PM : les menus dessines de la version DOS
  ne servent plus ; leur table (Menus) sert a construire le gabarit. }
Procedure DrawMenuBar;
Begin
End;

Function MenuH(M:Integer):Integer;
Begin
 MenuH:=Menus[M].ItemCount*16+6;
End;

Var MenuLeftX:Integer;

Procedure CalcMenuLeft(M:Integer);
Begin
 MenuLeftX:=0;
End;

Procedure DrawMenu(M:Integer);
Begin
End;

Function MenuBarHit(PX,PY:Integer):Integer;
Begin
 MenuBarHit:=-1;
End;

Function MenuItemHit(PX,PY,M:Integer):Integer;
Begin
 MenuItemHit:=-1;
End;

{ --- gabarit de menu de PM (MENUTEMPLATE) --- }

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

Procedure BuildPmMenu;
Const
 Titles:Array[0..MENU_COUNT-1] Of String[16]=('~Fichier',#144'~dition','~Affichage','~Pi'#138'ce',
  '~Transformer',#144'tap~es','~Sous-mod'#138'les','~Cam'#130'ra','A~ide');
Var M,I,H0,H1,N:LongInt; S,Used:String;
Begin
 MenuLen:=0;
 H0:=MSubBegin;
 For M:=0 To MENU_COUNT-1 Do Begin
  MAdd(MIS_TEXT Or MIS_SUBMENU,ID_SUBMENU+M,Titles[M]);
  H1:=MSubBegin; N:=0; Used:='';
  For I:=0 To Menus[M].ItemCount-1 Do Begin
   If Menus[M].Items[I].Separator Then MAdd(MIS_SEPARATOR,0,'')
   Else Begin
    S:=Mnemo(Menus[M].Items[I].Caption,Used);
    If Menus[M].Items[I].Shortcut<>'' Then S:=S+#9+Menus[M].Items[I].Shortcut;
    MAdd(MIS_TEXT,Menus[M].Items[I].Cmd,S);
   End;
   Inc(N);
  End;
  MSubEnd(H1,N);
 End;
 MSubEnd(H0,MENU_COUNT);
 If MenuHw<>0 Then Dummy:=WinDestroyWindow(MenuHw);
 MenuHw:=WinCreateMenu(Frame,LongInt(@MenuT));
End;

{ coches et articles grises de la barre de menus de PM }
Procedure ApplyMenuAttrs;
Var M,I,A:LongInt;
Begin
 If MenuHw=0 Then Exit;
 UpdateMenuChecks;
 For M:=0 To MENU_COUNT-1 Do
  For I:=0 To Menus[M].ItemCount-1 Do
   If(Not Menus[M].Items[I].Separator)And(Menus[M].Items[I].Cmd<>0)Then Begin
    A:=0;
    If Menus[M].Items[I].Checked Then A:=A Or MIA_CHECKED;
    If Not Menus[M].Items[I].Enabled Then A:=A Or MIA_DISABLED;
    Dummy:=WinSendMsg(MenuHw,MM_SETITEMATTR,Menus[M].Items[I].Cmd Or $10000,
                      (MIA_CHECKED Or MIA_DISABLED) Or(A Shl 16));
   End;
End;

{ ====================================================================== }
{ Barre d'outils, onglets, barre d'etat                                  }
{ ====================================================================== }

Const
 TBN=18;

Function TBX(I:Integer):Integer;
Var X:Integer;
Begin
 X:=4+I*25;
 If I>=3 Then Inc(X,6);
 If I>=5 Then Inc(X,6);
 If I>=10 Then Inc(X,6);
 If I>=14 Then Inc(X,6);
 TBX:=X;
End;

Function TBHit(PX,PY:Integer):Integer;
Var I:Integer;
Begin
 TBHit:=-1;
 If(PY<MENU_H)Or(PY>=MENU_H+TB_H)Then Exit;
 For I:=0 To TBN-1 Do
  If(PX>=TBX(I))And(PX<TBX(I)+24)Then Begin TBHit:=I; Exit; End;
End;

Function TBHint(I:Integer):String;
Begin
 Case I Of
  0:TBHint:='Nouveau mod\gle';
  1:TBHint:='Ouvrir un fichier LDR / MPD';
  2:TBHint:='Enregistrer le mod\gle';
  3:TBHint:='Annuler';
  4:TBHint:='R\etablir';
  5:TBHint:='Outil de s\election et d\eplacement';
  6:TBHint:='Ins\erer la pi\gce choisie';
  7:TBHint:='Orbite (rotation de la cam\era)';
  8:TBHint:='Panoramique';
  9:TBHint:='Zoom (glisser verticalement)';
  10:TBHint:='Afficher la grille';
  11:TBHint:='Mode filaire / ombr\e';
  12:TBHint:='Une vue / quatre vues';
  13:TBHint:='Ajuster le zoom \a la fen\hetre';
  14:TBHint:='Premi\gre \etape';
  15:TBHint:='\Etape pr\ec\edente';
  16:TBHint:='\Etape suivante';
  17:TBHint:='Derni\gre \etape';
 Else TBHint:='';
 End;
End;

Procedure DrawIcon(Id,X,Y:Integer);
Var Pt:Array[0..7] Of PointType; I:Integer;
 Procedure Tri(X1,Y1,X2,Y2,X3,Y3,C:Integer);
 Begin
  Pt[0].X:=X+X1; Pt[0].Y:=Y+Y1; Pt[1].X:=X+X2; Pt[1].Y:=Y+Y2; Pt[2].X:=X+X3; Pt[2].Y:=Y+Y3;
  Pt[3]:=Pt[0];
  SetFillStyle(SolidFill,C); SetColor(C);
  FillPoly(3,Pt);
 End;
Begin
 Case Id Of
  0:Begin
   Box(X+5,Y+3,X+17,Y+20,15); SetColor(UI_DK); Rectangle(X+5,Y+3,X+17,Y+20);
   Box(X+13,Y+3,X+17,Y+7,UI_BG); Line(X+13,Y+3,X+17,Y+7); Line(X+13,Y+7,X+17,Y+7); Line(X+13,Y+3,X+13,Y+7);
  End;
  1:Begin
   Box(X+3,Y+8,X+20,Y+19,14); SetColor(UI_DK); Rectangle(X+3,Y+8,X+20,Y+19);
   Box(X+3,Y+5,X+10,Y+8,14); Rectangle(X+3,Y+5,X+10,Y+8);
   SetColor(6); Line(X+5,Y+11,X+19,Y+11);
  End;
  2:Begin
   Box(X+4,Y+4,X+19,Y+19,1); SetColor(UI_DK); Rectangle(X+4,Y+4,X+19,Y+19);
   Box(X+7,Y+4,X+16,Y+9,7); Box(X+8,Y+13,X+15,Y+19,15);
  End;
  3:Begin
   SetColor(UI_SEL); SetLineStyle(0,0,3);
   Arc(X+13,Y+13,20,170,6);
   SetLineStyle(0,0,1);
   Tri(3,12,10,12,6,6,UI_SEL);
  End;
  4:Begin
   SetColor(UI_SH); SetLineStyle(0,0,3);
   Arc(X+10,Y+13,10,160,6);
   SetLineStyle(0,0,1);
   Tri(21,12,14,12,18,6,UI_SH);
  End;
  5:Begin
   Pt[0].X:=X+7; Pt[0].Y:=Y+3; Pt[1].X:=X+7; Pt[1].Y:=Y+18; Pt[2].X:=X+11; Pt[2].Y:=Y+14;
   Pt[3].X:=X+15; Pt[3].Y:=Y+20; Pt[4].X:=X+17; Pt[4].Y:=Y+19; Pt[5].X:=X+13; Pt[5].Y:=Y+13;
   Pt[6].X:=X+18; Pt[6].Y:=Y+13; Pt[7]:=Pt[0];
   SetFillStyle(SolidFill,UI_DK); SetColor(UI_HI); FillPoly(7,Pt);
  End;
  6:Begin
   Box(X+4,Y+11,X+17,Y+19,4); SetColor(UI_DK); Rectangle(X+4,Y+11,X+17,Y+19);
   Box(X+6,Y+8,X+9,Y+11,4); Box(X+12,Y+8,X+15,Y+11,4);
   SetColor(2); SetLineStyle(0,0,3); Line(X+17,Y+3,X+17,Y+9); Line(X+14,Y+6,X+20,Y+6); SetLineStyle(0,0,1);
  End;
  7:Begin
   SetColor(UI_SEL); Ellipse(X+12,Y+12,0,360,8,4);
   SetColor(UI_DK); Circle(X+12,Y+12,3);
   Tri(17,7,21,9,17,11,UI_SEL);
  End;
  8:Begin
   SetColor(UI_DK);
   Line(X+12,Y+4,X+12,Y+20); Line(X+4,Y+12,X+20,Y+12);
   Tri(12,2,9,6,15,6,UI_DK); Tri(12,22,9,18,15,18,UI_DK);
   Tri(2,12,6,9,6,15,UI_DK); Tri(22,12,18,9,18,15,UI_DK);
  End;
  9:Begin
   SetColor(UI_DK); SetLineStyle(0,0,2);
   Circle(X+10,Y+10,5); Line(X+14,Y+14,X+19,Y+19);
   SetLineStyle(0,0,1);
  End;
  10:Begin
   SetColor(UI_DK);
   For I:=0 To 3 Do Begin
    Line(X+4+I*5,Y+4,X+4+I*5,Y+19); Line(X+4,Y+4+I*5,X+19,Y+4+I*5);
   End;
  End;
  11:Begin
   SetColor(UI_DK);
   Rectangle(X+4,Y+8,X+15,Y+19); Line(X+4,Y+8,X+9,Y+4); Line(X+15,Y+8,X+20,Y+4);
   Line(X+9,Y+4,X+20,Y+4); Line(X+20,Y+4,X+20,Y+15); Line(X+15,Y+19,X+20,Y+15);
  End;
  12:Begin
   SetColor(UI_DK); Rectangle(X+4,Y+4,X+19,Y+19);
   Line(X+11,Y+4,X+11,Y+19); Line(X+4,Y+11,X+19,Y+11);
  End;
  13:Begin
   SetColor(UI_DK); SetLineStyle(0,0,2);
   Line(X+4,Y+4,X+9,Y+4); Line(X+4,Y+4,X+4,Y+9);
   Line(X+19,Y+4,X+14,Y+4); Line(X+19,Y+4,X+19,Y+9);
   Line(X+4,Y+19,X+9,Y+19); Line(X+4,Y+19,X+4,Y+14);
   Line(X+19,Y+19,X+14,Y+19); Line(X+19,Y+19,X+19,Y+14);
   SetLineStyle(0,0,1);
  End;
  14:Begin Box(X+5,Y+5,X+7,Y+18,UI_SEL); Tri(18,5,18,18,8,11,UI_SEL); End;
  15:Begin Tri(11,5,11,18,3,11,UI_SEL); Tri(20,5,20,18,12,11,UI_SEL); End;
  16:Begin Tri(3,5,3,18,11,11,UI_SEL); Tri(12,5,12,18,20,11,UI_SEL); End;
  17:Begin Box(X+16,Y+5,X+18,Y+18,UI_SEL); Tri(5,5,5,18,15,11,UI_SEL); End;
 End;
End;

Function TBDown(I:Integer):Boolean;
Begin
 Case I Of
  5..9:TBDown:=Tool=I-5;
  10:TBDown:=GridOn;
  11:TBDown:=WireOn;
  12:TBDown:=ViewCount=4;
 Else TBDown:=False;
 End;
End;

Procedure DrawToolbar;
Var I:Integer;
Begin
 Box(0,MENU_H,ScreenW-1,MENU_H+TB_H-1,UI_BG);
 SetColor(UI_SH); Line(0,MENU_H+TB_H-1,ScreenW-1,MENU_H+TB_H-1);
 For I:=0 To TBN-1 Do Begin
  Box(TBX(I),MENU_H+2,TBX(I)+23,MENU_H+25,UI_BG);
  If TBDown(I)Then Bevel(TBX(I),MENU_H+2,TBX(I)+23,MENU_H+25,False)
  Else Begin
   SetColor(UI_BG); Rectangle(TBX(I),MENU_H+2,TBX(I)+23,MENU_H+25);
  End;
  DrawIcon(I,TBX(I)+Ord(TBDown(I)),MENU_H+2+Ord(TBDown(I)));
 End;
End;

{ Onglets des modeles (fichier principal et sous-modeles) }
Function TabW(I:Integer):Integer;
Var W:Integer;
Begin
 W:=TextWidth(Models[I].Name)+18;
 If W>150 Then W:=150;
 TabW:=W;
End;

Function TabHit(PX,PY:Integer):Integer;
Var I,X:Integer;
Begin
 TabHit:=-1;
 If(PY<MENU_H+TB_H)Or(PY>=MENU_H+TB_H+TAB_H)Then Exit;
 X:=2;
 For I:=0 To ModelCount-1 Do Begin
  If(PX>=X)And(PX<X+TabW(I))Then Begin TabHit:=I; Exit; End;
  Inc(X,TabW(I)+2);
 End;
End;

Procedure DrawTabs;
Var I,X,Y,W:Integer; S:String;
Begin
 Y:=MENU_H+TB_H;
 Box(0,Y,ScreenW-1,Y+TAB_H-1,UI_BG);
 SetColor(UI_SH); Line(0,Y+TAB_H-1,ScreenW-1,Y+TAB_H-1);
 X:=2;
 For I:=0 To ModelCount-1 Do Begin
  W:=TabW(I);
  S:=Models[I].Name;
  If TextWidth(S)>W-14 Then S:=Copy(S,1,(W-14) Div 8);
  If I=CurModel Then Begin
   Box(X,Y+1,X+W-1,Y+TAB_H-1,15);
   SetColor(UI_HI); Line(X,Y+1,X,Y+TAB_H-1); Line(X,Y+1,X+W-1,Y+1);
   SetColor(UI_SH); Line(X+W-1,Y+1,X+W-1,Y+TAB_H-1);
   TxtOut(X+7,Y+6,S,UI_DK);
  End
   Else Begin
    Box(X,Y+3,X+W-1,Y+TAB_H-1,UI_BG);
    Bevel(X,Y+3,X+W-1,Y+TAB_H,True);
    TxtOut(X+7,Y+7,S,UI_DK);
   End;
  Inc(X,W+2);
 End;
End;

{ Supprime les espaces doubles des descriptions LDraw }
Function Compact(Const S:String):String;
Var I:Integer; R:String;
Begin
 R:='';
 For I:=1 To Length(S) Do
  If Not((S[I]=' ')And(Length(R)>0)And(R[Length(R)]=' '))Then R:=R+S[I];
 Compact:=R;
End;

Procedure DrawStatus;
Var Y,Q,N:Integer; P:PPiece; S,T:String; Mn,Mx:TVec;
Begin
 Y:=ScreenH-ST_H;
 Box(0,Y,ScreenW-1,ScreenH-1,UI_BG);
 Sunken(2,Y+1,(LongInt(ScreenW)*47 Div 100),ScreenH-2,UI_BG);
 Sunken((LongInt(ScreenW)*47 Div 100)+2,Y+1,(LongInt(ScreenW)*72 Div 100),ScreenH-2,UI_BG);
 Sunken((LongInt(ScreenW)*72 Div 100)+2,Y+1,ScreenW-3,ScreenH-2,UI_BG);
 S:=StatusMsg;
 If S='' Then Begin
  Case Tool Of
   TL_SELECT:S:='S\election : clic, glisser = d\eplacer';
   TL_INSERT:S:='Poser : '+Copy(Compact(CurPartDesc),1,24);
   TL_ORBIT:S:='Orbite : glisser = tourner';
   TL_PAN:S:='Panoramique : glisser';
   TL_ZOOM:S:='Zoom : glisser haut / bas';
  End;
 End;
 TxtOut(6,Y+5,Copy(Fx(S),1,(LongInt(ScreenW)*47 Div 800)-1),UI_DK);
 P:=FirstSel;
 If P<>Nil Then T:='X:'+FmtNum(P^.M.T.X)+' Y:'+FmtNum(P^.M.T.Y)+' Z:'+FmtNum(P^.M.T.Z)
 Else T:='X:'+FmtNum(InsX)+' Y:'+FmtNum(InsY)+' Z:'+FmtNum(InsZ);
 TxtOut((LongInt(ScreenW)*47 Div 100)+6,Y+5,Copy(T,1,(LongInt(ScreenW)*25 Div 800)),UI_DK);
 N:=Models[CurModel].Count;
 T:=Fx('\Etape ')+IntStr(Models[CurModel].CurStep)+'/'+IntStr(MaxStep(CurModel))+' '+IntStr(N)+Fx(' pi\gces');
 If Modified Then T:=T+' *';
 TxtOut((LongInt(ScreenW)*72 Div 100)+6,Y+5,Copy(T,1,(LongInt(ScreenW)*28 Div 800)-1),UI_DK);
End;

{ ====================================================================== }
{ Panneau Pieces                                                         }
{ ====================================================================== }

Const
 CAT_ROWS=5;

Type
 PThumb=^TThumb;
 TThumb=Record
  Name:String[20];
  Col:LongInt;
  Img:Pointer;
  Sz:LongInt;
  Next:PThumb;
 End;

Var
 ThumbHead:PThumb;
 ThumbN:Integer;

Function PRows:Integer;
Begin
 If ListThumbs Then PRows:=4 Else PRows:=7;
End;

Function PRowH:Integer;
Begin
 If ListThumbs Then PRowH:=22 Else PRowH:=12;
End;

Procedure FlushThumbs;
Var T,N:PThumb;
Begin
 T:=ThumbHead;
 While T<>Nil Do Begin N:=T^.Next; If T^.Img<>Nil Then FreeMem(T^.Img,T^.Sz); Dispose(T); T:=N; End;
 ThumbHead:=Nil; ThumbN:=0;
End;

Function CatY:Integer;
Begin
 CatY:=PanY1+3;
End;

Function SearchY:Integer;
Begin
 SearchY:=PanY1+66;
End;

Function ListY:Integer;
Begin
 ListY:=PanY1+83;
End;

Function PrevY:Integer;
Begin
 PrevY:=PanY1+170;
End;

Procedure DrawThumb(X1,Y1,X2,Y2:Integer;Const Nm:String;Code:LongInt);
Var Tmp:PPiece; V:TView; Mn,Mx:TVec; R:Real; Mt:TMat; W,H:Integer; P:PPart; SaveStud:Integer;
Begin
 Box(X1,Y1,X2,Y2,15);
 W:=X2-X1+1; H:=Y2-Y1+1;
 If CacheCount>CACHE_MAX Then FlushCache;
 If FindModel(Nm)>=0 Then Begin
  Bevel(X1,Y1,X2,Y2,False); Exit;
 End;
 P:=GetPart(Nm,0);
 If P<>Nil Then Begin
  CalcBBox(P);
  MatIdent(Mt);
  New(Tmp);
  FillChar(Tmp^,SizeOf(TPiece),0);
  Tmp^.Name:=Nm; Tmp^.Col:=Code; Tmp^.M:=Mt; Tmp^.Part:=P; Tmp^.Epoch:=Epoch;
  Mn:=P^.AMin; Mx:=P^.AMax;
  V.Persp:=True; V.Fov:=30; V.Yaw:=145; V.Pitch:=30; V.X1:=X1; V.Y1:=Y1; V.X2:=X2; V.Y2:=Y2;
  VSet(V.Tgt,(Mn.X+Mx.X)/2,(Mn.Y+Mx.Y)/2,(Mn.Z+Mx.Z)/2);
  R:=Sqrt(Sqr(Mx.X-Mn.X)+Sqr(Mx.Y-Mn.Y)+Sqr(Mx.Z-Mn.Z))/2;
  If R<12 Then R:=12;
  V.Dist:=R/0.2588*1.1; V.Zoom:=1;
  SetViewPort(X1,Y1,X2,Y2,True);
  SetupCamera(V);
  PolyReset; PolyMax:=3000; PolyOverflow:=False;
  SaveStud:=StudEff; StudEff:=2;
  RenderPiece(Tmp,CamM,-1,7,0,False,0);
  StudEff:=SaveStud;
  SortScene;
  PaintScene(W,H);
  SetViewPort(0,0,ScreenW-1,ScreenH-1,False);
  Dispose(Tmp);
 End;
 Bevel(X1,Y1,X2,Y2,False);
End;

{ Miniature mise en cache (GetImage) : evite de rendre la piece a chaque affichage }
Procedure DrawThumbCached(X,Y:Integer;Const Nm:String;Col:LongInt);
Var T,P:PThumb; Sz:LongInt; U:String;
Begin
 U:=UpStr(Nm);
 T:=ThumbHead;
 While T<>Nil Do Begin
  If(T^.Col=Col)And(T^.Name=U)Then Begin
   If T^.Img<>Nil Then PutImage(X,Y,T^.Img^,NormalPut);
   Exit;
  End;
  T:=T^.Next;
 End;
 DrawThumb(X,Y,X+29,Y+19,Nm,Col);
 Sz:=ImageSize(X,Y,X+29,Y+19);
 If(Sz<=0)Or(MaxAvail<Sz+30000)Then Exit;
 If ThumbN>=70 Then Begin
  { retire la plus ancienne (fin de liste) }
  P:=ThumbHead;
  If P<>Nil Then Begin
   If P^.Next=Nil Then Begin FreeMem(P^.Img,P^.Sz); Dispose(P); ThumbHead:=Nil; End
   Else Begin
    While P^.Next^.Next<>Nil Do P:=P^.Next;
    FreeMem(P^.Next^.Img,P^.Next^.Sz); Dispose(P^.Next); P^.Next:=Nil;
   End;
   Dec(ThumbN);
  End;
 End;
 New(T); T^.Name:=U; T^.Col:=Col; T^.Sz:=Sz; GetMem(T^.Img,Sz);
 GetImage(X,Y,X+29,Y+19,T^.Img^);
 T^.Next:=ThumbHead; ThumbHead:=T; Inc(ThumbN);
End;

Procedure DrawPartsPanel;
Var I,Y,K,X0,X1:Integer; S:String; C:PCat; F:PFil;
Begin
 X0:=DockX+3; X1:=ScreenW-4;
 { categories }
 Sunken(X0,CatY,X1-12,CatY+CAT_ROWS*12+1,15);
 For I:=0 To CAT_ROWS-1 Do Begin
  K:=CatTop+I;
  If K<CatN Then Begin
   Y:=CatY+1+I*12;
   S:=Copy(CatNameAt(K),1,21);
   If K=CatSel Then Begin Box(X0+1,Y,X1-13,Y+11,UI_SEL); TxtOut(X0+4,Y+2,S,15); End
   Else TxtOut(X0+4,Y+2,S,UI_DK);
  End;
 End;
 DrawVScroll(X1-11,CatY,CAT_ROWS*12+2,CatTop,CatN,CAT_ROWS);
 { recherche }
 TxtF(X0+1,SearchY+3,'Rech.',UI_DK);
 Sunken(X0+44,SearchY,X1,SearchY+13,15);
 S:=SearchStr;
 If SearchEdit Then S:=S+'_';
 TxtOut(X0+48,SearchY+3,Copy(S,1,18),UI_DK);
 { liste des pieces : parcours de la liste chainee }
 Sunken(X0,ListY,X1-12,ListY+PRows*PRowH+1,15);
 F:=FilHead;
 K:=PartTop;
 While(F<>Nil)And(K>0)Do Begin F:=F^.Next; Dec(K); End;
 For I:=0 To PRows-1 Do Begin
  If F<>Nil Then Begin
   K:=PartTop+I;
   Y:=ListY+1+I*PRowH;
   S:=Compact(F^.C^.Desc);
   If ListThumbs Then Begin
    If K=PartSel Then Box(X0+1,Y,X1-13,Y+PRowH-1,UI_SEL) Else Box(X0+1,Y,X1-13,Y+PRowH-1,15);
    DrawThumbCached(X0+2,Y+1,F^.C^.FileN,CurColor);
    If K=PartSel Then Begin TxtOut(X0+36,Y+3,Copy(S,1,17),15); TxtOut(X0+36,Y+13,Copy(F^.C^.FileN,1,17),15); End
    Else Begin TxtOut(X0+36,Y+3,Copy(S,1,17),UI_DK); TxtOut(X0+36,Y+13,Copy(F^.C^.FileN,1,17),UI_SH); End;
   End
    Else Begin
     S:=Copy(S,1,21);
     If K=PartSel Then Begin Box(X0+1,Y,X1-13,Y+11,UI_SEL); TxtOut(X0+4,Y+2,S,15); End
     Else TxtOut(X0+4,Y+2,S,UI_DK);
    End;
   F:=F^.Next;
  End;
 End;
 DrawVScroll(X1-11,ListY,PRows*PRowH+2,PartTop,FilN,PRows);
 { apercu }
 If CurPart<>'' Then Begin
  DrawThumb(X0,PrevY,X0+66,PanY2-3,CurPart,CurColor);
  TxtOut(X0+70,PrevY+2,Copy(UpStr(CurPart),1,15),UI_DK);
  TxtOut(X0+70,PrevY+14,Copy(Compact(CurPartDesc),1,15),UI_SH);
  TxtOut(X0+70,PrevY+24,Copy(Compact(CurPartDesc),16,15),UI_SH);
  TxtOut(X0+70,PrevY+34,Copy(Compact(CurPartDesc),31,15),UI_SH);
 End
  Else Begin
   Sunken(X0,PrevY,X0+66,PanY2-3,15);
   TxtF(X0+70,PrevY+2,'Choisir une',UI_SH);
   TxtF(X0+70,PrevY+14,'pi\gce',UI_SH);
  End;
 TxtOut(X0+70,PrevY+46,IntStr(FilN)+' / '+IntStr(CatCount),UI_SH);
End;

{ ====================================================================== }
{ Panneau Proprietes                                                     }
{ ====================================================================== }

Function PropRow(F:Integer):Integer;
Const R:Array[0..9] Of Integer=(1,2,3,5,6,7,9,10,12,13);
Begin
 PropRow:=R[F];
End;

Function PropValue(F:Integer;Q:PPiece):String;
Var RX,RY,RZ:Real;
Begin
 PropValue:='';
 If Q=Nil Then Exit;
 EulerFromMat(Q^.M,RX,RY,RZ);
 Case F Of
  0:PropValue:=FmtNum(Q^.M.T.X);
  1:PropValue:=FmtNum(Q^.M.T.Y);
  2:PropValue:=FmtNum(Q^.M.T.Z);
  3:PropValue:=FmtNum(Round(RX));
  4:PropValue:=FmtNum(Round(RY));
  5:PropValue:=FmtNum(Round(RZ));
  6:PropValue:=IntStr(Q^.Step);
  7:If Q^.HideStep=0 Then PropValue:='0' Else PropValue:=IntStr(Q^.HideStep);
  8:PropValue:=ColNameOf(Q^.Col);
  9:PropValue:=UpStr(Q^.Name);
 End;
End;

Procedure DrawPropsPanel;
Var Q:PPiece; I,Y,R:Integer; S:String;
 Procedure Head(R:Integer;Const T:String);
 Begin
  TxtF(DockX+6,PanY1+4+R*12,T,UI_SEL);
  SetColor(UI_SH); Line(DockX+6+TextWidth(Fx(T))+4,PanY1+8+R*12,ScreenW-6,PanY1+8+R*12);
 End;
Begin
 Q:=FirstSel;
 Head(0,'Position'); Head(4,'Rotation'); Head(8,'\Etapes visibles'); Head(11,'Apparence'); Head(14,'Matrice');
 For I:=0 To 9 Do Begin
  Y:=PanY1+2+PropRow(I)*12;
  Case I Of
   0,3:TxtOut(DockX+14,Y+3,'X',UI_DK);
   1,4:TxtOut(DockX+14,Y+3,'Y',UI_DK);
   2,5:TxtOut(DockX+14,Y+3,'Z',UI_DK);
   6:TxtF(DockX+14,Y+3,'Afficher',UI_DK);
   7:TxtF(DockX+14,Y+3,'Masquer',UI_DK);
   8:TxtF(DockX+14,Y+3,'Couleur',UI_DK);
   9:TxtF(DockX+14,Y+3,'Pi\gce',UI_DK);
  End;
  Sunken(DockX+76,Y,ScreenW-6,Y+11,15);
  If(I=PropField)Then S:=PropText+'_' Else S:=PropValue(I,Q);
  If I=8 Then Begin
   If Q<>Nil Then Box(DockX+79,Y+2,DockX+87,Y+8,UICode(UI_SLOTS-1,Q^.Col));
   TxtOut(DockX+92,Y+2,Copy(S,1,14),UI_DK);
  End
   Else TxtOut(DockX+80,Y+2,Copy(S,1,15),UI_DK);
 End;
 If Q<>Nil Then
  For R:=0 To 2 Do Begin
   Y:=PanY1+2+(15+R)*12;
   S:=RStr(Q^.M.R[R,0],2)+' '+RStr(Q^.M.R[R,1],2)+' '+RStr(Q^.M.R[R,2],2);
   TxtOut(DockX+10,Y+2,Copy(S,1,23),UI_SH);
  End;
 If Q=Nil Then TxtF(DockX+8,PanY1+2+18*12+2,'(aucune s\election)',UI_SH)
 Else Begin
  If SelCount>1 Then TxtOut(DockX+8,PanY1+2+18*12+2,IntStr(SelCount)+Fx(' pi\gces s\electionn\ees'),UI_SH);
  If Q^.Group<>0 Then TxtOut(DockX+8,PanY1+2+19*12+2,Copy(GroupName(Q^.Group),1,22),UI_SH);
  If Q^.Locked Then TxtF(DockX+8,PanY1+2+20*12+2,'(verrouill\e)',UI_SH);
 End;
End;

{ ====================================================================== }
{ Panneau Chronologie                                                    }
{ ====================================================================== }

Const TIME_ROWS=16;

Function TimeSteps:Integer;
Var S:Integer;
Begin
 S:=MaxStep(CurModel);
 If Models[CurModel].CurStep>S Then S:=Models[CurModel].CurStep;
 TimeSteps:=S;
End;

Function TimeRowCount:Integer;
Begin
 TimeRowCount:=TimeSteps+Models[CurModel].Count;
End;

Procedure TimeRowAt(K:Integer;Var Hdr:Boolean;Var Step:Integer;Var Q:PPiece);
Var S,MS,Cnt:Integer; P:PPiece;
Begin
 Hdr:=False; Step:=0; Q:=Nil;
 MS:=TimeSteps;
 For S:=1 To MS Do Begin
  If K=0 Then Begin Hdr:=True; Step:=S; Exit; End;
  Dec(K);
  P:=Models[CurModel].First;
  While P<>Nil Do Begin
   If P^.Step=S Then Begin
    If K=0 Then Begin Step:=S; Q:=P; Exit; End;
    Dec(K);
   End;
   P:=P^.Next;
  End;
 End;
End;

Procedure DrawTimePanel;
Var I,Y,K,N,X0,X1,C:Integer; Hdr:Boolean; S:Integer; Q:PPiece; T:String; Trn:Boolean;
Begin
 X0:=DockX+3; X1:=ScreenW-4;
 Sunken(X0,PanY1+2,X1-12,PanY2-2,15);
 N:=TimeRowCount;
 For I:=0 To TIME_ROWS-1 Do Begin
  K:=TimeTop+I;
  If K<N Then Begin
   Y:=PanY1+4+I*13;
   TimeRowAt(K,Hdr,S,Q);
   If Hdr Then Begin
    If S=Models[CurModel].CurStep Then Begin
     Box(X0+1,Y-1,X1-13,Y+11,UI_SEL); TxtF(X0+14,Y+2,'\Etape '+IntStr(S),15);
    End
     Else TxtF(X0+14,Y+2,'\Etape '+IntStr(S),UI_DK);
    SetColor(UI_SH);
    Line(X0+6,Y+3,X0+10,Y+3); Line(X0+7,Y+4,X0+9,Y+4);
   End
    Else If Q<>Nil Then Begin
     C:=GrpIdx[ColGroup(Q^.Col,Trn),4];
     If Q^.Sel Then Box(X0+1,Y-1,X1-13,Y+11,UI_SEL);
     SetFillStyle(SolidFill,C); SetColor(UI_DK);
     FillEllipse(X0+22,Y+5,4,4);
     T:=Copy(Compact(PieceDesc(Q)),1,19);
     If Q^.Sel Then TxtOut(X0+31,Y+2,T,15)
     Else If Q^.Step>Models[CurModel].CurStep Then TxtOut(X0+31,Y+2,T,UI_SH)
     Else TxtOut(X0+31,Y+2,T,UI_DK);
    End;
  End;
 End;
 DrawVScroll(X1-11,PanY1+2,PanY2-PanY1-3,TimeTop,N,TIME_ROWS);
End;

{ ====================================================================== }
{ Palette de couleurs (liste chainee, defilement)                        }
{ ====================================================================== }

Const COL_COLS=10; COL_ROWS=4;

Procedure ColCell(K:Integer;Var X,Y:Integer);
Begin
 X:=DockX+4+(K Mod COL_COLS)*17;
 Y:=ColY+18+(K Div COL_COLS)*16;
End;

Function ColRowsTotal:Integer;
Begin
 ColRowsTotal:=(NCol+COL_COLS-1) Div COL_COLS;
End;

Function ColHit(PX,PY:Integer):Integer;
Var K,X,Y:Integer;
Begin
 ColHit:=-1;
 For K:=0 To COL_COLS*COL_ROWS-1 Do Begin
  ColCell(K,X,Y);
  If InRect(PX,PY,X,Y,16,15)Then Begin
   If(ColTop*COL_COLS+K)<NCol Then ColHit:=ColTop*COL_COLS+K;
   Exit;
  End;
 End;
End;

Procedure DrawColors;
Var K,X,Y,C:Integer; P:PColor; R,G,B,Fin:Byte; Tr:Boolean;
Begin
 Raised(DockX,ColY,ScreenW-1,ColY2);
 If CurColor=16 Then Begin R:=170; G:=170; B:=170; End Else ColInfo(CurColor,R,G,B,Tr,Fin);
 TxtF(DockX+6,ColY+4,'Couleur :',UI_DK);
 Box(DockX+80,ColY+2,DockX+92,ColY+12,UIColor(UI_SLOTS-2,R,G,B));
 SetColor(UI_DK); Rectangle(DockX+80,ColY+2,DockX+92,ColY+12);
 TxtOut(DockX+96,ColY+4,Copy(ColNameOf(CurColor),1,12),UI_DK);
 P:=ColByIndex(ColTop*COL_COLS);
 For K:=0 To COL_COLS*COL_ROWS-1 Do Begin
  If P=Nil Then Begin
   ColCell(K,X,Y);
   Box(X,Y,X+15,Y+14,UI_BG);
  End
   Else Begin
    ColCell(K,X,Y);
    Box(X,Y,X+15,Y+14,UIColor(K,P^.R,P^.G,P^.B));
    If P^.Alpha<255 Then Begin
     SetColor(15);
     Line(X+2,Y+2,X+13,Y+13); Line(X+13,Y+2,X+2,Y+13);
    End;
    If P^.Code=CurColor Then Begin
     SetColor(UI_DK); Rectangle(X-1,Y-1,X+16,Y+15);
     SetColor(15); Rectangle(X,Y,X+15,Y+14);
    End
     Else Begin
      SetColor(UI_SH); Rectangle(X,Y,X+15,Y+14);
     End;
    P:=P^.Next;
   End;
 End;
 DrawVScroll(ScreenW-15,ColY+16,COL_ROWS*16+4,ColTop,ColRowsTotal,COL_ROWS);
 TxtOut(DockX+6,ColY+18+COL_ROWS*16+6,IntStr(NCol)+Fx(' couleurs'),UI_SH);
End;

{ ====================================================================== }
{ Dock                                                                   }
{ ====================================================================== }

Function DockTabHit(PX,PY:Integer):Integer;
Var K:Integer;
Begin
 DockTabHit:=-1;
 If(PY<TabY)Or(PY>=TabY+17)Or(PX<DockX)Then Exit;
 K:=(PX-DockX) Div (DOCK_W Div 3);
 If K>2 Then K:=2;
 DockTabHit:=K;
End;

Procedure DrawDockTabs;
Var I,X,W:Integer; Names:Array[0..2] Of String[12];
Begin
 Names[0]:=Fx('Pi\gces'); Names[1]:='Propr.'; Names[2]:='Chrono.';
 W:=DOCK_W Div 3;
 Box(DockX,TabY,ScreenW-1,TabY+17,UI_BG);
 For I:=0 To 2 Do Begin
  X:=DockX+I*W;
  If I=PanelSel Then Begin
   Box(X,TabY,X+W-1,TabY+17,15);
   SetColor(UI_SH); Line(X+W-1,TabY,X+W-1,TabY+17); Line(X,TabY+17,X+W-1,TabY+17);
   TxtOut(X+(W-TextWidth(Names[I])) Div 2,TabY+5,Names[I],UI_DK);
  End
   Else Begin
    Bevel(X,TabY,X+W-1,TabY+17,True);
    TxtOut(X+(W-TextWidth(Names[I])) Div 2,TabY+6,Names[I],UI_DK);
   End;
 End;
End;

Procedure DrawDock;
Begin
 Raised(DockX,PanY1,ScreenW-1,PanY2);
 Case PanelSel Of
  PN_PARTS:DrawPartsPanel;
  PN_PROPS:DrawPropsPanel;
  PN_TIME:DrawTimePanel;
 End;
 DrawDockTabs;
 DrawColors;
End;

Procedure DrawViews;
Var I:Integer;
Begin
 LayoutViews;
 If ViewCount=1 Then RenderView(Views[ActiveView],True,Tool=TL_INSERT)
 Else For I:=0 To 3 Do RenderView(Views[I],I=ActiveView,(Tool=TL_INSERT)And(I=ActiveView));
End;

Procedure RedrawAll;
Begin
 MouseOff;
 UpdateMenuChecks;
 Box(0,0,ScreenW-1,ScreenH-1,UI_BG);
 DrawMenuBar;
 DrawToolbar;
 DrawTabs;
 DrawViews;
 DrawDock;
 DrawStatus;
 NeedViews:=False; NeedDock:=False; NeedStatus:=False; NeedTools:=False;
 MouseOn;
End;

{ ====================================================================== }
{ Boites de dialogue                                                     }
{ ====================================================================== }

Function Ticks:LongInt;
Var H,M,S,C:Word;
Begin
 GetTime(H,M,S,C);
 Ticks:=LongInt(H)*360000+LongInt(M)*6000+LongInt(S)*100+C;
End;

Procedure WaitMouseUp;
Begin
 Repeat
  PollMouse;
  If MB<>0 Then Delay(10);
 Until MB=0;
 OldMB:=0;
 ClearLatch;
End;

Function ReadKeyEx(Var Ext:Boolean):Char;
Var C:Char;
Begin
 C:=ReadKey;
 Ext:=False;
 If C=#0 Then Begin
  Ext:=True;
  C:=ReadKey;
 End;
 ReadKeyEx:=C;
End;

Procedure SplitLines(Const S:String;Var Ln:Array Of String;Var N:Integer);
Var I:Integer; T:String;
Begin
 N:=0; T:='';
 For I:=1 To Length(S) Do Begin
  If S[I]='|' Then Begin
   If N<=High(Ln) Then Begin Ln[N]:=T; Inc(N); End;
   T:='';
  End
   Else T:=T+S[I];
 End;
 If N<=High(Ln) Then Begin Ln[N]:=T; Inc(N); End;
End;

{ ---------------------------------------------------------------------- }
{ Boites de dialogue de Presentation Manager : fenetres grises modales    }
{ (cadre de dialogue, controles de PM, texte dessine par WinDrawText).    }
{ ---------------------------------------------------------------------- }

Const
 DK_INPUT=1; DK_LIST=2; DK_FILE=3; DK_INFO=4; DK_PREFS=5; DK_KEYS=6; DK_USED=7;
 DLG_MAXT=40;
 ID_DLGLIST=101; ID_DLGEDIT=102; ID_DLGTYPE=103;
 ID_KSET=110; ID_KDEL=111; ID_KDEF=112;

Var
 DlgFr,DlgCl,DlgKind,DlgDone,DlgOk,DlgW,DlgH:LongInt;
 DlgTN:Integer;
 DlgTX,DlgTY,DlgTC:Array[0..DLG_MAXT-1] Of LongInt;
 DlgT:Array[0..DLG_MAXT-1] Of String[100];
 DlgEf,DlgLb,DlgCb:LongInt;
 DlgChk:Array[0..7] Of LongInt;
 DlgCapture:Boolean;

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

Procedure Gray(H:LongInt);
Var C:LongInt;
Begin
 C:=CLR_PALEGRAY;
 Dummy:=WinSetPresParam(H,4,4,LongInt(@C));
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
 Dummy:=WinSendMsg(E,EM_SETTEXTLIMIT,Lim,0);
 Dummy:=WinSetWindowText(E,OsZ(V));
 Dummy:=WinSendMsg(E,EM_SETSEL,Length(V) Shl 16,0);
 MkEf:=E;
End;

Function MkBtn(Par:LongInt;T:String;X,Y,W,Id:LongInt;Def:Boolean):LongInt;
Var St:LongInt;
Begin
 St:=WS_TABSTOP Or WS_GROUP Or BS_PUSHBUTTON;
 If Def Then St:=St Or BS_DEFAULT;
 MkBtn:=MkCtl(Par,WC_BUTTON,T,St,X,Y,W,26,Id);
End;

Function MkChk(Par:LongInt;T:String;X,Y,W,Id:LongInt;On:Boolean):LongInt;
Var H:LongInt;
Begin
 H:=MkCtl(Par,WC_BUTTON,T,WS_TABSTOP Or WS_GROUP Or BS_AUTOCHECKBOX,X,Y,W,20,Id);
 Gray(H);
 Dummy:=WinSendMsg(H,BM_SETCHECK,Ord(On),0);
 MkChk:=H;
End;

Function MkCombo(Par,X,Y,W,Id:LongInt;Const Items:String;Sel:LongInt):LongInt;
Var H,I,N:LongInt; T:String;
Begin
 H:=MkCtl(Par,WC_COMBOBOX,'',WS_TABSTOP Or WS_GROUP Or CBS_DROPDOWNLIST,X,Y,W,22,Id);
 T:=''; N:=0;
 For I:=1 To Length(Items)+1 Do
  If(I>Length(Items))Or(Items[I]='|')Then Begin
   Dummy:=WinSendMsg(H,LM_INSERTITEM,-1,OsZ(T)); T:=''; Inc(N);
  End
   Else T:=T+Items[I];
 If Sel>=N Then Sel:=N-1;
 If Sel<0 Then Sel:=0;
 Dummy:=WinSendMsg(H,LM_SELECTITEM,Sel,1);
 MkCombo:=H;
End;

Procedure LbAdd(H:LongInt;Const S:String);
Begin
 Dummy:=WinSendMsg(H,LM_INSERTITEM,-1,OsZ(S));
End;

{ cadre de dialogue centre sur l'ecran, zone client de W x H }
Function DlgFrame(Kind:LongInt;Title:String;W,H:LongInt):LongInt;
Var Fl,Fr,Sw,Sh,Fw,Fh:LongInt; Rc:Array[0..3] Of LongInt;
Begin
 Fl:=FCF_TITLEBAR Or FCF_SYSMENU Or FCF_DLGBORDER;
 DlgCl:=0; DlgKind:=Kind; DlgW:=W; DlgH:=H; DlgDone:=0; DlgOk:=0; DlgCapture:=False;
 Fr:=WinCreateStdWindow(HWND_DESKTOP,0,LongInt(@Fl),OsZ('CBDLG'),OsZ2(Fx(Title)),0,0,0,LongInt(@DlgCl));
 If Fr<>0 Then Begin
  Rc[0]:=0; Rc[1]:=0; Rc[2]:=W; Rc[3]:=H;
  Dummy:=WinCalcFrameRect(Fr,LongInt(@Rc),0);
  Fw:=Rc[2]-Rc[0]; Fh:=Rc[3]-Rc[1];
  If(Fw<W)Or(Fw>W+40)Then Fw:=W+8;
  If(Fh<H)Or(Fh>H+60)Then Fh:=H+30;
  Sw:=WinQuerySysValue(HWND_DESKTOP,20); Sh:=WinQuerySysValue(HWND_DESKTOP,21);
  Dummy:=WinSetWindowPos(Fr,HWND_TOP,GMaxL(0,(Sw-Fw) Div 2),GMaxL(0,(Sh-Fh) Div 2),Fw,Fh,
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
 Dummy:=WinEnableWindow(Frame,0);
 InModal:=True;
 Dummy:=WinSetActiveWindow(HWND_DESKTOP,DlgFr);
 If Focus<>0 Then Dummy:=WinSetFocus(HWND_DESKTOP,Focus);
 While DlgDone=0 Do Begin
  If WinGetMsg(Hab,LongInt(@Q),0,0,0)=0 Then Begin
   DlgDone:=1; CmdPush(-1);
  End
   Else Dummy:=WinDispatchMsg(Hab,LongInt(@Q));
 End;
 InModal:=False;
 Dummy:=WinEnableWindow(Frame,1);
 Dummy:=WinDestroyWindow(DlgFr);
 DlgFr:=0; DlgCl:=0;
 Dummy:=WinSetActiveWindow(HWND_DESKTOP,Frame);
 Dummy:=WinSetFocus(HWND_DESKTOP,Client);
 { le clic qui a ferme la boite ne doit pas agir dans la fenetre }
 EvMB:=0; MLatch:=0; MB:=0; OldMB:=0; ClearLatch;
End;

Procedure DlgFinish(Ok:Boolean); Forward;
Procedure DlgCommand(Id:LongInt); Forward;
Procedure DlgListEnter; Forward;
Procedure DlgKeyCapture(K:LongInt); Forward;

Function DlgProc(H,Msg,Mp1,Mp2:LongInt):LongInt;
Var Fl,Vk,Ps,K:LongInt; Rc:Array[0..3] Of LongInt;
Begin
 DlgProc:=0;
 Case Msg Of
  WM_PAINT:Begin
   Ps:=WinBeginPaint(H,0,0);
   Dummy:=WinQueryWindowRect(H,LongInt(@Rc));
   Dummy:=WinFillRect(Ps,LongInt(@Rc),CLR_PALEGRAY);
   For K:=0 To DlgTN-1 Do
    If DlgT[K]<>'' Then Begin
     PutZ(LongInt(@TxtBuf),DlgT[K]);
     Rc[0]:=DlgTX[K]; Rc[1]:=DlgH-DlgTY[K]-16; Rc[2]:=DlgTX[K]+Length(DlgT[K])*8; Rc[3]:=DlgH-DlgTY[K];
     Dummy:=WinDrawText(Ps,Length(DlgT[K]),LongInt(@TxtBuf),LongInt(@Rc),DlgTC[K],CLR_PALEGRAY,0);
    End;
   Dummy:=WinEndPaint(Ps);
  End;
  WM_ERASEBACKGROUND:DlgProc:=0;
  WM_COMMAND:Begin
   K:=Lo16(Mp1);
   If K=ID_OK Then DlgFinish(True)
   Else If K=ID_CANCEL Then DlgFinish(False)
   Else DlgCommand(K);
  End;
  WM_CONTROL:
   If(Lo16(Mp1)=ID_DLGLIST)And(Hi16(Mp1)=LN_ENTER)Then DlgListEnter
   Else If(Lo16(Mp1)=ID_DLGLIST)And(Hi16(Mp1)=LN_SELECT)Then DlgCommand(-1)
   Else If(Lo16(Mp1)=ID_DLGTYPE)And(Hi16(Mp1)=LN_SELECT)Then DlgCommand(-2);
  WM_CHAR:Begin
   Fl:=Lo16(Mp1); Vk:=Hi16(Mp2);
   If DlgCapture Then Begin
    K:=KeyCode(Mp1,Mp2);
    If K>=0 Then DlgKeyCapture(K);
    DlgProc:=1;
   End
    Else If((Fl And KC_KEYUP)=0)And((Fl And KC_VIRTUALKEY)<>0)And((Vk=VK_ENTER)Or(Vk=VK_NEWLINE))Then Begin
     If(DlgKind=DK_FILE)Then DlgCommand(ID_OK) Else DlgFinish(True);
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

{ preparation commune : aucun controle ni texte }
Procedure DlgBegin;
Begin
 DlgTN:=0; DlgEf:=0; DlgLb:=0; DlgCb:=0;
End;

{ ---- messages ---- }

{ Boite de message. Kind : 0 OK, 1 Oui/Non, 2 Oui/Non/Annuler.
  Retour : 1 oui/ok, 0 non, -1 annuler }
Function AskBox(Const Title,Msg:String;Kind:Integer):Integer;
Var S:String; I,Fl,R:LongInt;
Begin
 S:=Fx(Msg);
 For I:=1 To Length(S) Do If S[I]='|' Then S[I]:=#10;
 Case Kind Of
  0:Fl:=MB_OK Or MB_INFORMATION;
  1:Fl:=MB_YESNO Or MB_QUERY;
 Else Fl:=MB_YESNOCANCEL Or MB_QUERY;
 End;
 If TestMode Then Begin LogCom('CADBLOC : message : '+S); AskBox:=1; Exit; End;
 FlushScreen;
 InModal:=True;
 R:=WinMessageBox(HWND_DESKTOP,Frame,OsZ(S),OsZ2(Fx(Title)),0,Fl Or MB_MOVEABLE);
 InModal:=False;
 Dummy:=WinSetFocus(HWND_DESKTOP,Client);
 EvMB:=0; MLatch:=0; MB:=0; OldMB:=0; ClearLatch;
 Case R Of
  MBID_OK,MBID_YES:AskBox:=1;
  MBID_NO:AskBox:=0;
 Else If Kind=2 Then AskBox:=-1 Else AskBox:=0;
 End;
End;

{ ---- saisie d'une ligne ---- }

Var
 InpRes:String;

Function InputBox(Const Title,Prompt:String;Var S:String;MaxLen:Integer):Boolean;
Var W,H:LongInt; P:String;
Begin
 InputBox:=False;
 If TestMode Then Exit;
 DlgBegin;
 P:=Fx(Prompt);
 W:=GMaxL(360,Length(P)*8+28); H:=104;
 If W>600 Then W:=600;
 DlgText(12,10,P,CLR_BLACK);
 If DlgFrame(DK_INPUT,Title,W,H)=0 Then Exit;
 DlgEf:=MkEf(DlgCl,12,H-62,W-24,ID_DLGEDIT,MaxLen,S);
 Dummy:=MkBtn(DlgCl,'OK',12,8,96,ID_OK,True);
 Dummy:=MkBtn(DlgCl,'Annuler',116,8,96,ID_CANCEL,False);
 DlgRun(DlgEf);
 If DlgOk<>0 Then Begin S:=InpRes; InputBox:=True; End;
End;

{ ---- choix dans une liste (ListItems[0..N-1]) ---- }

Var
 ListItems:Array[0..MAXMOD-1] Of String[40];
 ListRes:LongInt;

Function ListDialog(Const Title:String;N:Integer;Var Sel:Integer):Boolean;
Var W,H,I:LongInt;
Begin
 ListDialog:=False;
 If TestMode Or(N<=0)Then Exit;
 DlgBegin;
 W:=360; H:=GMinL(N,12)*16+90;
 If H<170 Then H:=170;
 If DlgFrame(DK_LIST,Title,W,H)=0 Then Exit;
 DlgLb:=MkCtl(DlgCl,WC_LISTBOX,'',WS_TABSTOP Or WS_GROUP,12,46,W-24,H-58,ID_DLGLIST);
 For I:=0 To N-1 Do LbAdd(DlgLb,ListItems[I]);
 If(Sel<0)Or(Sel>=N)Then Sel:=0;
 Dummy:=WinSendMsg(DlgLb,LM_SELECTITEM,Sel,1);
 Dummy:=MkBtn(DlgCl,'OK',12,8,96,ID_OK,True);
 Dummy:=MkBtn(DlgCl,'Annuler',116,8,96,ID_CANCEL,False);
 ListRes:=Sel;
 DlgRun(DlgLb);
 If(DlgOk<>0)And(ListRes>=0)And(ListRes<N)Then Begin Sel:=ListRes; ListDialog:=True; End;
End;

{ ---- choix d'un fichier (WinFileDlg ne rend rien dans OS2-Zero : boite
  faite de controles de PM, comme le Carnet d'adresses) ---- }

Const
 FBMAX=600;

Var
 FbDir,FbRes:String;
 FbMode,FbN,FbTyp,FbNTyp:LongInt;
 FbItem:Array[0..FBMAX-1] Of String[40];
 FbExtL:Array[0..3] Of String[4];
 DlgExt:String[4];          { extension par defaut des exportations (mode 3) }
 DlgTtl:String[60];         { titre de la boite des exportations (mode 3) }

Function FbShow(Const N:String):Boolean;
Var E:String;
Begin
 E:=ExtOf(N);
 If FbExtL[FbTyp]='*' Then FbShow:=True
 Else If FbExtL[FbTyp]='LDRM' Then FbShow:=(E='.LDR')Or(E='.MPD')
 Else FbShow:=E='.'+FbExtL[FbTyp];
End;

Procedure FbAdd(Const S:String);
Begin
 If FbN>=FBMAX Then Exit;
 FbItem[FbN]:=S;
 Inc(FbN);
 LbAdd(DlgLb,S);
End;

Procedure FbFill;
Var SR:SearchRec; Pass,K:Integer; Dsk,Map:LongInt;
Begin
 Dummy:=WinSendMsg(DlgLb,LM_DELETEALL,0,0);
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
 If DlgCl<>0 Then Dummy:=WinInvalidateRect(DlgCl,0,0);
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
  Dummy:=WinSendMsg(DlgCb,LM_SELECTITEM,FbTyp,1);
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
 If E='' Then Begin
  Case FbMode Of
   0:If(Not FileOK(S))And FileOK(S+'.LDR')Then S:=S+'.LDR'
     Else If(Not FileOK(S))And FileOK(S+'.MPD')Then S:=S+'.MPD';
   1:If FbExtL[FbTyp]='MPD' Then S:=S+'.MPD' Else S:=S+'.LDR';
   2:If FbExtL[FbTyp]='*' Then S:=S+'.PNG' Else S:=S+'.'+FbExtL[FbTyp];
  Else S:=S+DlgExt;
  End;
 End;
 If FbMode=0 Then Begin
  If Not FileOK(S)Then Begin
   Dummy:=WinMessageBox(HWND_DESKTOP,DlgFr,OsZ(Fx('Fichier introuvable :')+#10+S),OsZ2('Cadre de Bloc'),0,
                        MB_OK Or MB_WARNING Or MB_MOVEABLE);
   Exit;
  End;
 End
  Else If FileOK(S)Then Begin
   If WinMessageBox(HWND_DESKTOP,DlgFr,OsZ(S+#10+Fx('Le fichier existe d\ej\a. Le remplacer ?')),
                    OsZ2('Remplacer'),0,MB_YESNO Or MB_QUERY Or MB_MOVEABLE)<>MBID_YES Then Exit;
  End;
 FbRes:=S;
 FbChoose:=True;
End;

{ Mode : 0 ouvrir, 1 enregistrer, 2 exporter une image, 3 exporter (DlgExt) }
Function FileDialog(Mode:Integer;Var Name:String):Boolean;
Var Ttl,Typ,Fld:String; I:Integer; W,H:LongInt;
Begin
 FileDialog:=False;
 If TestMode Then Exit;
 FbMode:=Mode; FbTyp:=0;
 Case Mode Of
  0:Begin
   Ttl:='Ouvrir un mod\gle'; FbNTyp:=3;
   FbExtL[0]:='LDRM'; FbExtL[1]:='DAT'; FbExtL[2]:='*';
   Typ:='Mod'#138'les (*.LDR, *.MPD)|Pi'#138'ces (*.DAT)|Tous les fichiers (*.*)';
  End;
  1:Begin
   Ttl:='Enregistrer le mod\gle sous'; FbNTyp:=2;
   FbExtL[0]:='LDR'; FbExtL[1]:='MPD';
   Typ:='Mod'#138'le LDraw (*.LDR)|Mod'#138'le multipartie (*.MPD)';
   If ExtOf(DocFile)='.MPD' Then FbTyp:=1;
  End;
  2:Begin
   Ttl:='Exporter l''image'; FbNTyp:=4;
   FbExtL[0]:='PNG'; FbExtL[1]:='BMP'; FbExtL[2]:='GIF'; FbExtL[3]:='*';
   Typ:='Image PNG (*.PNG)|Image BMP (*.BMP)|Image GIF (*.GIF)|Tous les fichiers (*.*)';
  End;
 Else Begin
  Ttl:='Exporter '+DlgTtl; FbNTyp:=2;
  If DlgExt='' Then DlgExt:='.TXT';
  FbExtL[0]:=Copy(DlgExt,2,3); FbExtL[1]:='*';
  Typ:='Fichiers *'+DlgExt+'|Tous les fichiers (*.*)';
 End;
 End;
 { nom propose }
 Fld:='';
 If Mode<>0 Then Begin
  Fld:=BaseOf(Name);
  If Fld='' Then Fld:=BaseOf(DocFile);
  If Fld='' Then Fld:='MODELE';
  I:=Length(Fld); While(I>0)And(Fld[I]<>'.')Do Dec(I);
  If I>0 Then Fld:=Copy(Fld,1,I-1);
 End;
 { repertoire de depart }
 FbDir:='';
 If(Mode<>0)And(DocFile<>'')Then Begin
  FbDir:=DirOf(DocFile);
  If(FbDir<>'')And Not DirWritable(FbDir)Then FbDir:=SaveDir;
 End
  Else If Mode<>0 Then FbDir:=SaveDir;
 If FbDir='' Then FbDir:=LastOpenDir;
 If FbDir='' Then FbDir:=PlanDir;
 If(FbDir<>'')And(FbDir[Length(FbDir)]<>'\')Then FbDir:=FbDir+'\';
 If Not DirOK(FbDir)Then FbDir:='C:\';
 DlgBegin;
 W:=480; H:=360;
 DlgText(12,8,'',CLR_DARKBLUE);
 DlgText(12,H-120,'Nom du fichier :',CLR_BLACK);
 DlgText(12,H-72,'Type :',CLR_BLACK);
 If DlgFrame(DK_FILE,Ttl,W,H)=0 Then Exit;
 DlgLb:=MkCtl(DlgCl,WC_LISTBOX,'',WS_TABSTOP Or WS_GROUP,12,124,W-24,H-152,ID_DLGLIST);
 DlgEf:=MkEf(DlgCl,140,92,W-152,ID_DLGEDIT,250,Fld);
 DlgCb:=MkCombo(DlgCl,140,50,W-152,ID_DLGTYPE,Typ,FbTyp);
 If Mode=0 Then Ttl:='Ouvrir' Else If Mode=1 Then Ttl:='Enregistrer' Else Ttl:='Exporter';
 Dummy:=MkBtn(DlgCl,Ttl,12,8,110,ID_OK,True);
 Dummy:=MkBtn(DlgCl,'Annuler',130,8,96,ID_CANCEL,False);
 FbFill;
 DlgRun(DlgEf);
 If(DlgOk<>0)And(FbRes<>'')Then Begin
  Name:=FbRes;
  LastOpenDir:=DirOf(FbRes);
  FileDialog:=True;
 End;
End;

{ ---- texte d'information (aide, A propos) ---- }

Procedure InfoDialog(Const Title:String;N:Integer;Var Ln:Array Of String);
Var W,H,I:LongInt;
Begin
 If TestMode Then Exit;
 DlgBegin;
 W:=300;
 For I:=0 To N-1 Do If Length(Ln[I])*8+28>W Then W:=Length(Ln[I])*8+28;
 If W>628 Then W:=628;
 H:=N*16+60;
 For I:=0 To N-1 Do Begin
  If(I=0)Then DlgText(14,10+I*16,Ln[I],CLR_DARKBLUE)
  Else DlgText(14,10+I*16,Ln[I],CLR_BLACK);
 End;
 If DlgFrame(DK_INFO,Title,W,H)=0 Then Exit;
 Dummy:=MkBtn(DlgCl,'OK',(W-96) Div 2,8,96,ID_OK,True);
 DlgRun(0);
End;

Procedure HelpDialog;
Var Ln:Array[0..23] Of String; N:Integer;
Begin
 Ln[0]:=Fx('Cadre de Bloc : assembler des briques en 3D (fichiers LDraw)');
 Ln[1]:=Fx('Panneau Pi\gces : choisir une pi\gce, puis cliquer dans une vue');
 Ln[2]:=Fx('Souris : clic gauche = s\electionner / d\eplacer / poser une pi\gce');
 Ln[3]:=Fx('Glisser bouton droit = orbite  -  bouton milieu = panoramique');
 Ln[4]:=Fx('Fl\gches : d\eplacer la s\election (grille de 20)');
 Ln[5]:=Fx('PgHaut / PgBas : monter / descendre de 8 (plaque)');
 Ln[6]:=Fx('D\ebut / Fin : monter / descendre de 24 (brique)');
 Ln[7]:=Fx('x X y Y z Z : pivoter de 90 degr\es   -   Suppr : supprimer');
 Ln[8]:=Fx('Ctrl+Inser / X / V : copier, couper, coller   -   B : dupliquer');
 Ln[9]:=Fx('Ctrl+Z / Y : annuler, r\etablir   -   Ctrl+A : tout   -   Ctrl+D : rien');
 Ln[10]:=Fx('+ - : zoom   F : ajuster   0..6 : vues   Tab : vue suivante');
 Ln[11]:=Fx('V : 1/4 vues   P : perspective   G : grille   E : ar\etes');
 Ln[12]:=Fx('W : filaire   T : tenons   H : masquer   M : mod\gle principal');
 Ln[13]:=Fx(', . : \etape pr\ec\edente / suivante   [ ] : premi\gre / derni\gre');
 Ln[14]:=Fx('F2 F3 F4 : panneaux   Inser : poser la pi\gce   Echap : s\election');
 Ln[15]:=Fx('A : mode ajout   Ctrl+G / U : grouper   Ctrl+L / K : verrouiller');
 Ln[16]:=Fx('F6 : document suivant   Alt+F4 : quitter');
 Ln[17]:=Fx('Poign\ees : fl\gche = d\eplacer, carr\e = pivoter (15 degr\es)');
 Ln[18]:=Fx('Biblioth\gque et plans d''exemple : ')+LibDir;
 N:=19;
 InfoDialog('Utilisation de Cadre de Bloc',N,Ln);
End;

Procedure AboutDialog;
Var Ln:Array[0..7] Of String;
Begin
 Ln[0]:='Cadre de Bloc 1.00 pour OS2-Zero';
 Ln[1]:=Fx('Conception assist\ee par ordinateur de mod\gles');
 Ln[2]:=Fx('en briques de construction 3D (fichiers LDraw .LDR / .MPD)');
 Ln[3]:='';
 Ln[4]:=Fx('D''apr\gs le d\ep\ot CloneDRAW (Sylvain Maltais),');
 Ln[5]:=Fx('port\e sur Presentation Manager (OS2PC).');
 Ln[6]:='https://www.gladir.com/os2-0';
 Ln[7]:=Fx('Biblioth\gque : ')+IntStr(CatCount)+Fx(' pi\gces, ')+IntStr(NCol)+' couleurs';
 InfoDialog('A propos de Cadre de Bloc',8,Ln);
End;

{ ====================================================================== }
{ Edition des pieces                                                     }
{ ====================================================================== }

Procedure Touch;
Begin
 NeedViews:=True; NeedDock:=True; NeedStatus:=True;
End;

Procedure SetMsg(Const S:String);
Begin
 StatusMsg:=S;
 NeedStatus:=True;
End;

Procedure SnapRot(Var M:TMat);
Var I,J:Integer;
Begin
 For I:=0 To 2 Do For J:=0 To 2 Do Begin
  If Abs(M.R[I,J])<0.00001 Then M.R[I,J]:=0;
  If Abs(M.R[I,J]-1)<0.00001 Then M.R[I,J]:=1;
  If Abs(M.R[I,J]+1)<0.00001 Then M.R[I,J]:=-1;
 End;
End;

{ Pas d'aimantation selon la parite du nombre de tenons }
Function SnapAxis(V:Real;Size:Integer):Real;
Begin
 If Odd(Size)Then SnapAxis:=Round((V-10)/20)*20+10
 Else SnapAxis:=Round(V/20)*20;
End;

{ Taille du corps (en tenons) et fond, pour la matrice de rotation M }
Procedure BodyInfo(Const Nm:String;Const R:TMat;Var SX,SZ:Integer;Var MinY,MaxY,HX,HZ:Real);
Var Q:PPiece; Mn,Mx:TVec; Rot:TMat;
Begin
 New(Q);
 FillChar(Q^,SizeOf(TPiece),0);
 Q^.Name:=Nm; Q^.M:=R; Q^.M.T.X:=0; Q^.M.T.Y:=0; Q^.M.T.Z:=0;
 PieceBounds(Q,True,Mn,Mx);
 Dispose(Q);
 SX:=Round((Mx.X-Mn.X)/20); SZ:=Round((Mx.Z-Mn.Z)/20);
 If SX<1 Then SX:=1; If SZ<1 Then SZ:=1;
 MinY:=Mn.Y; MaxY:=Mx.Y;
 HX:=(Mx.X-Mn.X)/2; HZ:=(Mx.Z-Mn.Z)/2;
End;

{ Position relative (rotation seule) du premier tenon d'une piece ; False si aucun }
Function FirstStud(Const Nm:String;Const R:TMat;Var GX,GZ:Real):Boolean;
Var P:PPart; Q:PPrim; V,O:TVec; Z:TMat;
Begin
 FirstStud:=False;
 If FindModel(Nm)>=0 Then Exit;
 P:=GetPart(Nm,0);
 If P=Nil Then Exit;
 FlattenPart(P);
 Q:=P^.Flat;
 While(Q<>Nil)And(Q^.Kind<>PK_STUD)Do Q:=Q^.Next;
 If Q=Nil Then Exit;
 Z:=R; Z.T.X:=0; Z.T.Y:=0; Z.T.Z:=0;
 V:=Q^.M.T;
 MatApply(Z,V,O);
 GX:=O.X; GZ:=O.Z;
 FirstStud:=True;
End;

{ Calcule la position d'insertion (InsX,InsY,InsZ) pour le point monde (X,Z).
  Ref = piece sous le curseur : le tenon de la piece posee s'aligne sur son reseau. }
Procedure ComputeInsert(WX,WZ:Real;Ref:PPiece);
Var
 SX,SZ:Integer; MinY,MaxY,HX,HZ,Top,CX,CZ,GX,GZ,RX,RZ:Real;
 Q:PPiece; Mn,Mx:TVec; Q2:PPiece;
Begin
 BodyInfo(CurPart,InsM,SX,SZ,MinY,MaxY,HX,HZ);
 InsX:=SnapAxis(WX,SX); InsZ:=SnapAxis(WZ,SZ);
 If(Ref<>Nil)And(PieceSub(Ref)<0)And FirstStud(CurPart,InsM,GX,GZ)And FirstStud(Ref^.Name,Ref^.M,RX,RZ)Then Begin
  RX:=RX+Ref^.M.T.X; RZ:=RZ+Ref^.M.T.Z;
  InsX:=RX-GX+20*Round((WX-(RX-GX))/20);
  InsZ:=RZ-GZ+20*Round((WZ-(RZ-GZ))/20);
 End;
 { centre du corps : approximation par l'origine de la piece }
 Top:=GroundY;
 Q:=Models[CurModel].First;
 While Q<>Nil Do Begin
  If PieceVisible(Q)Then Begin
   PieceBounds(Q,True,Mn,Mx);
   If(Mn.X<InsX+HX-0.5)And(Mx.X>InsX-HX+0.5)And(Mn.Z<InsZ+HZ-0.5)And(Mx.Z>InsZ-HZ+0.5)Then
    If Mn.Y<Top Then Top:=Mn.Y;
  End;
  Q:=Q^.Next;
 End;
 InsY:=Top-MaxY;
End;

Procedure UpdateGhost;
Begin
 If GhostPiece=Nil Then Begin
  New(GhostPiece);
  FillChar(GhostPiece^,SizeOf(TPiece),0);
 End;
 GhostPiece^.Name:=CurPart; GhostPiece^.Col:=CurColor;
 GhostPiece^.M:=InsM;
 GhostPiece^.M.T.X:=InsX; GhostPiece^.M.T.Y:=InsY; GhostPiece^.M.T.Z:=InsZ;
 GhostPiece^.Part:=Nil; GhostPiece^.Epoch:=-1;
 GhostPiece^.Step:=1;
End;

Procedure DoInsert;
Var Q:PPiece; Mt:TMat;
Begin
 If CurPart='' Then Exit;
 PushUndo;
 ClearSel;
 Mt:=InsM;
 Mt.T.X:=InsX; Mt.T.Y:=InsY; Mt.T.Z:=InsZ;
 If FindModel(CurPart)>=0 Then Q:=AddPiece(CurModel,CurPart,16,Mt,Models[CurModel].CurStep)
 Else Q:=AddPiece(CurModel,LoStr(CurPart),CurColor,Mt,Models[CurModel].CurStep);
 Q^.Sel:=True;
 ComputeGround;
 Touch;
End;

Procedure MoveSel(DX,DY,DZ:Real);
Var Q:PPiece;
Begin
 Q:=Models[CurModel].First;
 While Q<>Nil Do Begin
  If Q^.Sel And(Not Q^.Locked)Then Begin
   Q^.M.T.X:=Q^.M.T.X+DX; Q^.M.T.Y:=Q^.M.T.Y+DY; Q^.M.T.Z:=Q^.M.T.Z+DZ;
  End;
  Q:=Q^.Next;
 End;
End;

Procedure RotateSelCore(Axis:Integer;Deg:Real);
Var Q:PPiece; Rt:TMat; P:TVec; N:Integer; Cx,Cy,Cz:Real; T:TVec;
Begin
 N:=SelCount;
 If N=0 Then Exit;
 Cx:=0; Cy:=0; Cz:=0;
 Q:=Models[CurModel].First;
 While Q<>Nil Do Begin
  If Q^.Sel Then Begin Cx:=Cx+Q^.M.T.X; Cy:=Cy+Q^.M.T.Y; Cz:=Cz+Q^.M.T.Z; End;
  Q:=Q^.Next;
 End;
 If Abs(Deg-Round(Deg/90)*90)<0.01 Then VSet(P,Round(Cx/N/10)*10,Round(Cy/N/4)*4,Round(Cz/N/10)*10)
 Else VSet(P,Cx/N,Cy/N,Cz/N);
 If N=1 Then Begin Q:=FirstSel; P:=Q^.M.T; End;
 If PivotMode=2 Then VSet(P,0,0,0);
 MatRotAxis(Axis,Deg,Rt);
 Q:=Models[CurModel].First;
 While Q<>Nil Do Begin
  If Q^.Sel And(Not Q^.Locked)Then Begin
   If PivotMode=1 Then P:=Q^.M.T;
   T.X:=Q^.M.T.X-P.X; T.Y:=Q^.M.T.Y-P.Y; T.Z:=Q^.M.T.Z-P.Z;
   MatApply(Rt,T,T);
   Q^.M.T.X:=Round((T.X+P.X)*1000)/1000; Q^.M.T.Y:=Round((T.Y+P.Y)*1000)/1000;
   Q^.M.T.Z:=Round((T.Z+P.Z)*1000)/1000;
   MatMul(Rt,Q^.M,Q^.M);
   { MatMul a aussi transforme la translation : on la restaure }
   Q^.M.T.X:=Round((T.X+P.X)*1000)/1000; Q^.M.T.Y:=Round((T.Y+P.Y)*1000)/1000;
   Q^.M.T.Z:=Round((T.Z+P.Z)*1000)/1000;
   SnapRot(Q^.M);
  End;
  Q:=Q^.Next;
 End;
End;

Procedure RotateSel(Axis:Integer;Deg:Real);
Var Rt:TMat;
Begin
 If Tool=TL_INSERT Then Begin
  MatRotAxis(Axis,Deg,Rt);
  MatMul(Rt,InsM,InsM); SnapRot(InsM);
  InsM.T.X:=0; InsM.T.Y:=0; InsM.T.Z:=0;
  Touch;
  Exit;
 End;
 If SelCount=0 Then Exit;
 PushUndo;
 RotateSelCore(Axis,Deg);
 Touch;
End;

Procedure DeleteSel;
Var Q,N:PPiece;
Begin
 If SelCount=0 Then Exit;
 PushUndo;
 Q:=Models[CurModel].First;
 While Q<>Nil Do Begin
  N:=Q^.Next;
  If Q^.Sel And(Not Q^.Locked)Then RemovePiece(CurModel,Q);
  Q:=N;
 End;
 Touch;
End;

Procedure ClearClip;
Begin
 FreeList(Clip); Clip:=Nil; ClipN:=0;
End;

Procedure CopySel;
Var Q,N,T:PPiece;
Begin
 If SelCount=0 Then Exit;
 ClearClip;
 T:=Nil;
 Q:=Models[CurModel].First;
 While Q<>Nil Do Begin
  If Q^.Sel Then Begin
   N:=CopyPiece(Q);
   N^.Prev:=T;
   If T<>Nil Then T^.Next:=N Else Clip:=N;
   T:=N; Inc(ClipN);
  End;
  Q:=Q^.Next;
 End;
 SetMsg(IntStr(ClipN)+Fx(' pi\gce(s) copi\ee(s)'));
End;

Procedure PasteClip(DX,DZ:Real);
Var Q,N:PPiece;
Begin
 If ClipN=0 Then Exit;
 PushUndo;
 ClearSel;
 Q:=Clip;
 While Q<>Nil Do Begin
  N:=AddPiece(CurModel,Q^.Name,Q^.Col,Q^.M,Models[CurModel].CurStep);
  N^.M.T.X:=N^.M.T.X+DX; N^.M.T.Z:=N^.M.T.Z+DZ;
  N^.Sel:=True;
  Q:=Q^.Next;
 End;
 Touch;
End;

Procedure SelectAll;
Var Q:PPiece;
Begin
 Q:=Models[CurModel].First;
 While Q<>Nil Do Begin Q^.Sel:=PieceVisible(Q); Q:=Q^.Next; End;
 Touch;
End;

Procedure SelectInvert;
Var Q:PPiece;
Begin
 Q:=Models[CurModel].First;
 While Q<>Nil Do Begin
  If PieceVisible(Q)Then Q^.Sel:=Not Q^.Sel Else Q^.Sel:=False;
  Q:=Q^.Next;
 End;
 Touch;
End;

Procedure SelectSame(ByColor:Boolean);
Var Q,F:PPiece;
Begin
 F:=FirstSel;
 If F=Nil Then Exit;
 Q:=Models[CurModel].First;
 While Q<>Nil Do Begin
  If PieceVisible(Q)Then Begin
   If ByColor Then Begin If Q^.Col=F^.Col Then Q^.Sel:=True; End
   Else If UpStr(Q^.Name)=UpStr(F^.Name)Then Q^.Sel:=True;
  End;
  Q:=Q^.Next;
 End;
 Touch;
End;

Procedure ApplyColorSel(Code:LongInt);
Var Q:PPiece;
Begin
 If SelCount=0 Then Exit;
 PushUndo;
 Q:=Models[CurModel].First;
 While Q<>Nil Do Begin
  If Q^.Sel And(PieceSub(Q)<0)Then Q^.Col:=Code;
  Q:=Q^.Next;
 End;
 Touch;
End;

Procedure HideSel;
Var Q:PPiece;
Begin
 If SelCount=0 Then Exit;
 PushUndo;
 Q:=Models[CurModel].First;
 While Q<>Nil Do Begin
  If Q^.Sel Then Begin Q^.Hidden:=True; Q^.Sel:=False; End;
  Q:=Q^.Next;
 End;
 Touch;
End;

Procedure ShowAllPieces;
Var Q:PPiece;
Begin
 PushUndo;
 Q:=Models[CurModel].First;
 While Q<>Nil Do Begin Q^.Hidden:=False; Q:=Q^.Next; End;
 Touch;
End;

{ ---------------------------- Etapes ------------------------------- }

Procedure SetStep(S:Integer);
Var Mx:Integer;
Begin
 Mx:=MaxStep(CurModel)+1;
 If S>Mx Then S:=Mx;
 If S<1 Then S:=1;
 Models[CurModel].CurStep:=S;
 { deselectionne ce qui devient invisible }
 Touch;
End;

Procedure InsertStep;
Var Q:PPiece;
Begin
 PushUndo;
 Q:=Models[CurModel].First;
 While Q<>Nil Do Begin
  If Q^.Step>Models[CurModel].CurStep Then Inc(Q^.Step);
  Q:=Q^.Next;
 End;
 Inc(Models[CurModel].CurStep);
 Touch;
End;

Procedure DeleteStep;
Var Q:PPiece; C:Integer;
Begin
 C:=Models[CurModel].CurStep;
 If MaxStep(CurModel)<=1 Then Exit;
 PushUndo;
 Q:=Models[CurModel].First;
 While Q<>Nil Do Begin
  If Q^.Step>C Then Dec(Q^.Step);
  Q:=Q^.Next;
 End;
 If C>MaxStep(CurModel)Then Models[CurModel].CurStep:=MaxStep(CurModel);
 Touch;
End;

Procedure SelToStep;
Var Q:PPiece;
Begin
 If SelCount=0 Then Exit;
 PushUndo;
 Q:=Models[CurModel].First;
 While Q<>Nil Do Begin
  If Q^.Sel Then Q^.Step:=Models[CurModel].CurStep;
  Q:=Q^.Next;
 End;
 Touch;
End;

{ ---------------------------- Sous-modeles ------------------------- }

Procedure SwitchModel(I:Integer);
Begin
 If(I<0)Or(I>=ModelCount)Or(I=CurModel)Then Exit;
 ClearSel;
 CurModel:=I;
 If Models[I].CurStep<1 Then Models[I].CurStep:=1;
 FitAllViews;
 PartSel:=PartSel;
 Touch;
 NeedTools:=True;
End;

Function UniqueModelName(Const S:String):String;
Var N:String; K:Integer;
Begin
 N:=S;
 If ExtOf(N)='' Then N:=N+'.LDR';
 K:=1;
 While FindModel(N)>=0 Do Begin
  Inc(K);
  N:=ForceExt(S,'')+IntStr(K)+'.LDR';
 End;
 UniqueModelName:=Copy(N,1,40);
End;

Procedure NewSubModel(FromSel:Boolean);
Var Nm:String; I,N:Integer; Q,P,Nx,R:PPiece; Mt:TMat; MnStep:Integer;
Begin
 If ModelCount>=MAXMOD Then Begin AskBox('Sous-mod\gle','Nombre maximal de mod\gles atteint.',0); Exit; End;
 If FromSel And(SelCount=0)Then Begin
  AskBox('Sous-mod\gle','S\electionner d''abord des pi\gces.',0); Exit;
 End;
 Nm:='SOUSMOD'+IntStr(ModelCount);
 If Not InputBox('Nouveau sous-mod\gle','Nom du sous-mod\gle :',Nm,30)Then Exit;
 If TrimStr(Nm)='' Then Exit;
 Nm:=UniqueModelName(TrimStr(Nm));
 PushUndo;
 I:=NewModel(Nm);
 If I<0 Then Exit;
 If FromSel Then Begin
  MnStep:=9999;
  Q:=Models[CurModel].First;
  While Q<>Nil Do Begin
   Nx:=Q^.Next;
   If Q^.Sel Then Begin
    If Q^.Step<MnStep Then MnStep:=Q^.Step;
    P:=AddPiece(I,Q^.Name,Q^.Col,Q^.M,Q^.Step);
    RemovePiece(CurModel,Q);
   End;
   Q:=Nx;
  End;
  MatIdent(Mt);
  R:=AddPiece(CurModel,Nm,16,Mt,MnStep);
  R^.Sel:=True;
  Models[I].CurStep:=MaxStep(I);
  Touch;
 End
  Else Begin
   SwitchModel(I);
  End;
 NeedTools:=True;
End;

Procedure InsertSubModel;
Var I,K,Sel:Integer;
Begin
 K:=0; Sel:=0;
 For I:=0 To ModelCount-1 Do
  If I<>CurModel Then Begin ListItems[K]:=Models[I].Name; Inc(K); End;
 If K=0 Then Begin AskBox('Sous-mod\gle','Aucun autre mod\gle disponible.',0); Exit; End;
 If Not ListDialog('Ins\erer un sous-mod\gle',K,Sel)Then Exit;
 CurPart:=ListItems[Sel];
 CurPartDesc:=Copy(Fx('Sous-mod\gle'),1,44);
 Tool:=TL_INSERT;
 NeedTools:=True; Touch;
End;

Procedure EditSubModel;
Var I,Sel:Integer;
Begin
 For I:=0 To ModelCount-1 Do ListItems[I]:=Models[I].Name;
 Sel:=CurModel;
 If ListDialog('Modifier un mod\gle',ModelCount,Sel)Then SwitchModel(Sel);
End;

Procedure DeleteSubModel;
Var I,J:Integer; Q,N:PPiece; Nm:String;
Begin
 If CurModel=0 Then Exit;
 If AskBox('Supprimer','Supprimer le sous-mod\gle '+Models[CurModel].Name+' ?',1)<>1 Then Exit;
 PushUndo;
 Nm:=Models[CurModel].Name;
 For I:=0 To ModelCount-1 Do If I<>CurModel Then Begin
  Q:=Models[I].First;
  While Q<>Nil Do Begin
   N:=Q^.Next;
   If UpStr(Q^.Name)=UpStr(Nm)Then RemovePiece(I,Q);
   Q:=N;
  End;
 End;
 FreeList(Models[CurModel].First);
 For J:=CurModel To ModelCount-2 Do Models[J]:=Models[J+1];
 Models[ModelCount-1].Used:=False; Models[ModelCount-1].First:=Nil; Models[ModelCount-1].Last:=Nil;
 Models[ModelCount-1].Count:=0; Models[ModelCount-1].Name:='';
 Dec(ModelCount);
 CurModel:=0;
 ClearSel;
 FitAllViews;
 Touch; NeedTools:=True;
End;


{ ====================================================================== }
{ Groupes, verrouillage, alignement, miroir, tableau, pivot             }
{ ====================================================================== }

Procedure GroupSel;
Var Q:PPiece; Id:LongInt; N:Integer;
Begin
 N:=SelCount;
 If N<2 Then Begin SetMsg('S\electionner au moins deux pi\gces.'); Exit; End;
 PushUndo;
 Id:=NewGroupId('Groupe '+IntStr(NextGroupId));
 Q:=Models[CurModel].First;
 While Q<>Nil Do Begin If Q^.Sel Then Q^.Group:=Id; Q:=Q^.Next; End;
 SetMsg(Fx('Groupe cr\e\e'));
 Touch;
End;

Procedure UngroupSel;
Var Q:PPiece;
Begin
 PushUndo;
 Q:=Models[CurModel].First;
 While Q<>Nil Do Begin If Q^.Sel Then Q^.Group:=0; Q:=Q^.Next; End;
 Touch;
End;

Procedure LockSel(V:Boolean);
Var Q:PPiece;
Begin
 If SelCount=0 Then Exit;
 PushUndo;
 Q:=Models[CurModel].First;
 While Q<>Nil Do Begin If Q^.Sel Then Q^.Locked:=V; Q:=Q^.Next; End;
 Touch;
End;

{ Selectionne toutes les pieces du groupe de Q }
Procedure SelectGroupOf(Q:PPiece;V:Boolean);
Var P:PPiece;
Begin
 Q^.Sel:=V;
 If Q^.Group=0 Then Exit;
 P:=Models[CurModel].First;
 While P<>Nil Do Begin
  If P^.Group=Q^.Group Then P^.Sel:=V;
  P:=P^.Next;
 End;
End;

{ Boite englobante des pieces selectionnees }
Function SelBounds(Var Mn,Mx:TVec):Boolean;
Var Q:PPiece; A,B:TVec;
Begin
 BoxEmpty(Mn,Mx);
 Q:=Models[CurModel].First;
 While Q<>Nil Do Begin
  If Q^.Sel Then Begin
   PieceBounds(Q,False,A,B);
   BoxAdd(Mn,Mx,A); BoxAdd(Mn,Mx,B);
  End;
  Q:=Q^.Next;
 End;
 SelBounds:=Not BoxIsEmpty(Mn,Mx);
End;

{ Kind : 0 gauche (X min) 1 droite 2 devant (Z min) 3 derriere 4 haut (Y min) 5 bas 6 centre X 7 centre Z }
Procedure AlignSel(Kind:Integer);
Var Q:PPiece; SA,SB,A,B:TVec; D:Real; N:Integer;
Begin
 If SelCount<2 Then Exit;
 If Not SelBounds(SA,SB)Then Exit;
 PushUndo;
 Q:=Models[CurModel].First;
 While Q<>Nil Do Begin
  If Q^.Sel And(Not Q^.Locked)Then Begin
   PieceBounds(Q,False,A,B);
   Case Kind Of
    0:Q^.M.T.X:=Q^.M.T.X+SA.X-A.X;
    1:Q^.M.T.X:=Q^.M.T.X+SB.X-B.X;
    2:Q^.M.T.Z:=Q^.M.T.Z+SA.Z-A.Z;
    3:Q^.M.T.Z:=Q^.M.T.Z+SB.Z-B.Z;
    4:Q^.M.T.Y:=Q^.M.T.Y+SA.Y-A.Y;
    5:Q^.M.T.Y:=Q^.M.T.Y+SB.Y-B.Y;
    6:Q^.M.T.X:=Q^.M.T.X+(SA.X+SB.X)/2-(A.X+B.X)/2;
    7:Q^.M.T.Z:=Q^.M.T.Z+(SA.Z+SB.Z)/2-(A.Z+B.Z)/2;
   End;
  End;
  Q:=Q^.Next;
 End;
 Touch;
End;

Type
 PSNode=^TSNode;
 TSNode=Record Q:PPiece; K:Real; Next:PSNode; End;

{ Repartit les pieces selectionnees regulierement entre la premiere et la derniere (axe 0 X, 1 Y, 2 Z) }
Procedure DistSel(Axis:Integer);
Var Q:PPiece; L,N,P:PSNode; I,Cnt:Integer; A,B:TVec; K0,K1,Step,Cur,C:Real;
Begin
 Cnt:=SelCount;
 If Cnt<3 Then Begin SetMsg('Au moins trois pi\gces.'); Exit; End;
 L:=Nil;
 Q:=Models[CurModel].First;
 While Q<>Nil Do Begin
  If Q^.Sel Then Begin
   PieceBounds(Q,False,A,B);
   Case Axis Of 0:C:=(A.X+B.X)/2; 1:C:=(A.Y+B.Y)/2; Else C:=(A.Z+B.Z)/2; End;
   New(N); N^.Q:=Q; N^.K:=C; N^.Next:=Nil;
   If(L=Nil)Or(C<L^.K)Then Begin N^.Next:=L; L:=N; End
   Else Begin
    P:=L;
    While(P^.Next<>Nil)And(P^.Next^.K<=C)Do P:=P^.Next;
    N^.Next:=P^.Next; P^.Next:=N;
   End;
  End;
  Q:=Q^.Next;
 End;
 PushUndo;
 K0:=L^.K;
 P:=L; While P^.Next<>Nil Do P:=P^.Next;
 K1:=P^.K;
 Step:=(K1-K0)/(Cnt-1);
 N:=L; I:=0;
 While N<>Nil Do Begin
  Cur:=K0+Step*I;
  If Not N^.Q^.Locked Then
   Case Axis Of
    0:N^.Q^.M.T.X:=N^.Q^.M.T.X+Cur-N^.K;
    1:N^.Q^.M.T.Y:=N^.Q^.M.T.Y+Cur-N^.K;
   Else N^.Q^.M.T.Z:=N^.Q^.M.T.Z+Cur-N^.K;
   End;
  Inc(I);
  P:=N^.Next; Dispose(N); N:=P;
 End;
 Touch;
End;

Procedure MirrorSel(Axis:Integer);
Var Q:PPiece; Mn,Mx:TVec; C:TVec; I:Integer;
Begin
 If SelCount=0 Then Exit;
 If Not SelBounds(Mn,Mx)Then Exit;
 C.X:=Round((Mn.X+Mx.X)/40)*20; C.Y:=Round((Mn.Y+Mx.Y)/16)*8; C.Z:=Round((Mn.Z+Mx.Z)/40)*20;
 PushUndo;
 Q:=Models[CurModel].First;
 While Q<>Nil Do Begin
  If Q^.Sel And(Not Q^.Locked)Then Begin
   Case Axis Of
    0:Begin Q^.M.T.X:=2*C.X-Q^.M.T.X; For I:=0 To 2 Do Q^.M.R[0,I]:=-Q^.M.R[0,I]; End;
    1:Begin Q^.M.T.Y:=2*C.Y-Q^.M.T.Y; For I:=0 To 2 Do Q^.M.R[1,I]:=-Q^.M.R[1,I]; End;
   Else Begin Q^.M.T.Z:=2*C.Z-Q^.M.T.Z; For I:=0 To 2 Do Q^.M.R[2,I]:=-Q^.M.R[2,I]; End;
   End;
  End;
  Q:=Q^.Next;
 End;
 Touch;
End;

{ Analyse "a b c ..." : nombres separes par des espaces ou des virgules }
Function ParseNums(S:String;Var V:Array Of Real;Max:Integer):Integer;
Var I,N:Integer; T:String;
Begin
 For I:=1 To Length(S) Do If S[I]=',' Then S[I]:=' ';
 N:=0;
 While(N<Max)And(TrimStr(S)<>'')Do Begin
  If Not NumTok(S,V[N])Then Begin ParseNums:=N; Exit; End;
  Inc(N);
 End;
 ParseNums:=N;
End;

{ Tableau : "n dx dy dz [ry]" copies de la selection decalees (et pivotees autour de Y) }
Procedure ArraySel;
Var S:String; V:Array[0..4] Of Real; N,I,K:Integer; Q,C,Last:PPiece; Rt:TMat; T:TVec; Pv:TVec; Mn,Mx:TVec;
Begin
 If SelCount=0 Then Exit;
 S:='3 40 0 0';
 If Not InputBox('Tableau','Copies, dx, dy, dz [rotation Y] :',S,40)Then Exit;
 N:=ParseNums(S,V,5);
 If N<4 Then Begin AskBox('Tableau','Format : n dx dy dz [ry]',0); Exit; End;
 If(V[0]<2)Or(V[0]>200)Then Exit;
 PushUndo;
 If SelBounds(Mn,Mx)Then Begin Pv.X:=Round((Mn.X+Mx.X)/40)*20; Pv.Y:=0; Pv.Z:=Round((Mn.Z+Mx.Z)/40)*20; End
 Else VSet(Pv,0,0,0);
 Last:=Models[CurModel].Last;
 For K:=1 To Round(V[0])-1 Do Begin
  Q:=Models[CurModel].First;
  While Q<>Nil Do Begin
   If Q^.Sel Then Begin
    C:=AddPiece(CurModel,Q^.Name,Q^.Col,Q^.M,Q^.Step);
    C^.Group:=0; C^.Locked:=False;
    C^.M.T.X:=C^.M.T.X+V[1]*K; C^.M.T.Y:=C^.M.T.Y+V[2]*K; C^.M.T.Z:=C^.M.T.Z+V[3]*K;
    If(N>=5)And(Abs(V[4])>0.001)Then Begin
     MatRotAxis(1,V[4]*K,Rt);
     T.X:=C^.M.T.X-Pv.X; T.Y:=C^.M.T.Y-Pv.Y; T.Z:=C^.M.T.Z-Pv.Z;
     MatApply(Rt,T,T);
     MatMul(Rt,C^.M,C^.M);
     C^.M.T.X:=Round((T.X+Pv.X)*100)/100; C^.M.T.Y:=T.Y+Pv.Y; C^.M.T.Z:=Round((T.Z+Pv.Z)*100)/100;
     SnapRot(C^.M);
    End;
    C^.Sel:=False;
   End;
   If Q=Last Then Q:=Nil Else Q:=Q^.Next;
  End;
 End;
 Touch;
End;

{ Transformation numerique : "dx dy dz rx ry rz" (rotations autour du pivot) }
Procedure NumXform;
Var S:String; V:Array[0..5] Of Real; N:Integer;
Begin
 If SelCount=0 Then Exit;
 S:='0 0 0 0 0 0';
 If Not InputBox('Transformation','dx dy dz rx ry rz (LDU, degres) :',S,50)Then Exit;
 N:=ParseNums(S,V,6);
 If N<3 Then Exit;
 PushUndo;
 MoveSel(V[0],V[1],V[2]);
 If(N>=4)And(Abs(V[3])>0.001)Then RotateSelCore(0,V[3]);
 If(N>=5)And(Abs(V[4])>0.001)Then RotateSelCore(1,V[4]);
 If(N>=6)And(Abs(V[5])>0.001)Then RotateSelCore(2,V[5]);
 Touch;
End;

Procedure CyclePivot;
Begin
 PivotMode:=(PivotMode+1) Mod 3;
 Case PivotMode Of
  0:SetMsg('Pivot : centre de la s\election');
  1:SetMsg('Pivot : origine de chaque pi\gce');
  2:SetMsg('Pivot : origine du mod\gle');
 End;
End;

{ ====================================================================== }
{ Poignees de transformation (gizmo)                                     }
{ ====================================================================== }

Type
 TGizHandle=Record
  Ok:Boolean;
  TX,TY,RX,RY:Integer;     { pointe de translation, poignee de rotation (relatif a la vue) }
  UX,UY:Real;              { direction ecran unitaire de l'axe }
  PxPerLDU:Real;
 End;

Var
 Giz:Array[0..2] Of TGizHandle;
 GizOX,GizOY:Integer;
 GizOk:Boolean;
 GizCenter:TVec;

Procedure ComputeGizmo(Var V:TView);
Var Mn,Mx:TVec; A:Integer; E,P0,P1,O0,O1:TVec; X0,Y0,X1,Y1:Integer; DX,DY,L,Sc:Real;
Begin
 GizOk:=False;
 If Not SelBounds(Mn,Mx)Then Exit;
 GizCenter.X:=(Mn.X+Mx.X)/2; GizCenter.Y:=(Mn.Y+Mx.Y)/2; GizCenter.Z:=(Mn.Z+Mx.Z)/2;
 SetupCamera(V);
 MatApply(CamM,GizCenter,O0);
 If CamPersp And(O0.Z<NEARZ)Then Exit;
 Proj(O0,X0,Y0);
 GizOX:=X0; GizOY:=Y0;
 For A:=0 To 2 Do Begin
  VSet(E,0,0,0);
  If A=0 Then E.X:=10 Else If A=1 Then E.Y:=10 Else E.Z:=10;
  P1.X:=GizCenter.X+E.X; P1.Y:=GizCenter.Y+E.Y; P1.Z:=GizCenter.Z+E.Z;
  MatApply(CamM,P1,O1);
  Proj(O1,X1,Y1);
  DX:=X1-X0; DY:=Y1-Y0;
  L:=Sqrt(DX*DX+DY*DY);
  Giz[A].Ok:=L>1.5;
  If Giz[A].Ok Then Begin
   Giz[A].UX:=DX/L; Giz[A].UY:=DY/L;
   Giz[A].PxPerLDU:=L/10;
   Giz[A].TX:=X0+Round(Giz[A].UX*46); Giz[A].TY:=Y0+Round(Giz[A].UY*46);
   Giz[A].RX:=X0+Round(Giz[A].UX*26-Giz[A].UY*12); Giz[A].RY:=Y0+Round(Giz[A].UY*26+Giz[A].UX*12);
  End;
 End;
 GizOk:=True;
End;

Procedure DrawEditGizmo(Var V:TView);
Var A,Col:Integer;
Begin
 ComputeGizmo(V);
 If Not GizOk Then Exit;
 For A:=0 To 2 Do
  If Giz[A].Ok Then Begin
   Case A Of 0:Col:=12; 1:Col:=10; Else Col:=9; End;
   SetColor(Col);
   SetLineStyle(0,0,3);
   Line(GizOX,GizOY,Giz[A].TX,Giz[A].TY);
   SetLineStyle(0,0,1);
   SetFillStyle(SolidFill,Col);
   FillEllipse(Giz[A].TX,Giz[A].TY,4,4);
   SetColor(UI_DK);
   Rectangle(Giz[A].RX-4,Giz[A].RY-4,Giz[A].RX+4,Giz[A].RY+4);
   SetFillStyle(SolidFill,Col);
   Bar(Giz[A].RX-3,Giz[A].RY-3,Giz[A].RX+3,Giz[A].RY+3);
  End;
 SetColor(UI_DK);
 Circle(GizOX,GizOY,3);
End;

{ Retourne l'axe touche (0..2) et IsRot ; -1 si rien }
Function GizmoHit(Var V:TView;PX,PY:Integer;Var IsRot:Boolean):Integer;
Var A:Integer;
Begin
 GizmoHit:=-1;
 ComputeGizmo(V);
 If Not GizOk Then Exit;
 For A:=0 To 2 Do
  If Giz[A].Ok Then Begin
   If(Abs(PX-Giz[A].TX)<=6)And(Abs(PY-Giz[A].TY)<=6)Then Begin GizmoHit:=A; IsRot:=False; Exit; End;
   If(Abs(PX-Giz[A].RX)<=6)And(Abs(PY-Giz[A].RY)<=6)Then Begin GizmoHit:=A; IsRot:=True; Exit; End;
  End;
End;
{ ---------------------------- Documents ---------------------------- }

Procedure ResetEditState;
Begin
 SlotReset;
 ClearSel;
 ClearClip;
 PropField:=-1; TimeTop:=0; SearchEdit:=False;
 InsValid:=False;
 FlushCache;
End;

Procedure DoNew;
Begin
 NewDocument;
 ResetEditState;
 FitAllViews;
 StatusMsg:='';
 Touch; NeedTools:=True;
End;

Procedure ExportBMP(Const Path:String);
Var
 F:File;
 V:TView;
 W,H,X,Y,Pad,C:Integer;
 Row:Array[0..2047] Of Byte;
 Hd:Array[0..53] Of Byte;
 Sz:LongInt;
 I:Integer;
Begin
 V:=Views[ActiveView];
 W:=V.X2-V.X1-1; H:=V.Y2-V.Y1-1;
 If W>680 Then W:=680;
 Pad:=(4-(W*3) Mod 4) Mod 4;
 Sz:=54+LongInt(W*3+Pad)*H;
 FillChar(Hd,SizeOf(Hd),0);
 Hd[0]:=Ord('B'); Hd[1]:=Ord('M');
 Move(Sz,Hd[2],4);
 Hd[10]:=54; Hd[14]:=40;
 Sz:=W; Move(Sz,Hd[18],4);
 Sz:=H; Move(Sz,Hd[22],4);
 Hd[26]:=1; Hd[28]:=24;
 {$I-}
 Assign(F,Path); Rewrite(F,1);
 
 If IOResult<>0 Then Begin AskBox('Exporter','Impossible de cr\eer le fichier.',0); Exit; End;
 BlockWrite(F,Hd,54);
 MouseOff;
 For Y:=H-1 DownTo 0 Do Begin
  For X:=0 To W-1 Do Begin
   C:=GetPixel(V.X1+1+X,V.Y1+1+Y);
   If C>255 Then C:=0;
   Row[X*3]:=PalB[C]; Row[X*3+1]:=PalG[C]; Row[X*3+2]:=PalR[C];
  End;
  For I:=0 To Pad-1 Do Row[W*3+I]:=0;
  BlockWrite(F,Row,W*3+Pad);
 End;
 MouseOn;
 Close(F);
 SetMsg('Image enregistr\ee : '+BaseOf(Path));
End;

Type
 PAgg=^TAgg;
 TAgg=Record
  N:String[40];
  C:LongInt;
  Q:Integer;
  Next:PAgg;
 End;

Var
 Agg:PAgg;
 AggN:Integer;

Procedure FreeAgg;
Var A,N:PAgg;
Begin
 A:=Agg;
 While A<>Nil Do Begin N:=A^.Next; Dispose(A); A:=N; End;
 Agg:=Nil; AggN:=0;
End;

Procedure AggAdd(Const Nm:String;Col:LongInt;Mult:Integer);
Var A,T:PAgg; U:String;
Begin
 U:=UpStr(Nm);
 A:=Agg; T:=Nil;
 While A<>Nil Do Begin
  If(A^.C=Col)And(UpStr(A^.N)=U)Then Begin Inc(A^.Q,Mult); Exit; End;
  T:=A; A:=A^.Next;
 End;
 New(A); A^.N:=Copy(Nm,1,40); A^.C:=Col; A^.Q:=Mult; A^.Next:=Nil;
 If T=Nil Then Agg:=A Else T^.Next:=A;
 Inc(AggN);
End;

Procedure AggModel(M:Integer;Mult,Depth:Integer);
Var Q:PPiece; S:Integer;
Begin
 If Depth>12 Then Exit;
 Q:=Models[M].First;
 While Q<>Nil Do Begin
  S:=PieceSub(Q);
  If S>=0 Then AggModel(S,Mult,Depth+1) Else AggAdd(Q^.Name,Q^.Col,Mult);
  Q:=Q^.Next;
 End;
End;

{ Texte sans accents pour les fichiers d'export }
Function Plain(Const S:String):String;
Var I:Integer; R:String;
Begin
 R:=S;
 For I:=1 To Length(R) Do
  Case R[I] Of
   #130,#138,#136:R[I]:='e';
   #133:R[I]:='a';
   #135:R[I]:='c';
   #147:R[I]:='o';
   #151:R[I]:='u';
   #140:R[I]:='i';
   #144:R[I]:='E';
  End;
 Plain:=R;
End;

Procedure ExportParts(Const Path:String);
Var F:Text; A:PAgg; Tot:LongInt;
Begin
 FreeAgg;
 AggModel(0,1,0);
 {$I-}
 Assign(F,Path); Rewrite(F);
 
 If IOResult<>0 Then Begin FreeAgg; AskBox('Exporter','Impossible de cr\eer le fichier.',0); Exit; End;
 WriteLn(F,'LISTE DES PIECES - ',BaseOf(DocFile));
 WriteLn(F,'Qte  Couleur                 Piece         Description');
 WriteLn(F,'---------------------------------------------------------------');
 Tot:=0;
 A:=Agg;
 While A<>Nil Do Begin
  WriteLn(F,PadR(IntStr(A^.Q),5),PadR(Plain(ColNameOf(A^.C)),23),' ',
          PadR(UpStr(A^.N),13),' ',PartDescByName(A^.N));
  Inc(Tot,A^.Q);
  A:=A^.Next;
 End;
 WriteLn(F,'---------------------------------------------------------------');
 WriteLn(F,'Total : ',Tot,' pieces, ',AggN,' references');
 Close(F);
 FreeAgg;
 SetMsg('Liste enregistr\ee : '+BaseOf(Path));
End;

Function DoSaveAs:Boolean;
Var Nm:String;
Begin
 DoSaveAs:=False;
 Nm:=DocFile;
 If Not FileDialog(1,Nm)Then Exit;
 If(ModelCount>1)And(ExtOf(Nm)<>'.MPD')Then Begin
  Nm:=ForceExt(Nm,'.MPD');
  AskBox('Enregistrer','Le mod\gle contient des sous-mod\gles :|enregistrement au format MPD.',0);
 End;
 If ModelCount=1 Then Models[0].Name:=Copy(BaseOf(Nm),1,40);
 If SaveDoc(Nm)Then Begin
  DocFile:=Nm;
  Modified:=False;
  DoSaveAs:=True;
  SetMsg('Enregistr\e : '+BaseOf(Nm));
 End
  Else AskBox('Enregistrer','Erreur d''\ecriture du fichier.',0);
 NeedTools:=True;
End;

Function DoSave:Boolean;
Begin
 If(DocFile='')Or(ExtOf(DocFile)='.DAT')Or((ModelCount>1)And(ExtOf(DocFile)<>'.MPD'))Then DoSave:=DoSaveAs
 Else If SaveDoc(DocFile)Then Begin
  Modified:=False;
  SetMsg('Enregistr\e : '+BaseOf(DocFile));
  NeedTools:=True;
  DoSave:=True;
 End
  Else Begin
   AskBox('Enregistrer','Erreur d''\ecriture du fichier.',0);
   DoSave:=False;
  End;
End;

Function ConfirmDiscard:Boolean;
Var R:Integer;
Begin
 ConfirmDiscard:=True;
 If Not Modified Then Exit;
 R:=AskBox('Cadre de Bloc','Le mod\gle a \et\e modifi\e.|Enregistrer les changements ?',2);
 If R=0 Then Exit;
 If R=-1 Then Begin ConfirmDiscard:=False; Exit; End;
 ConfirmDiscard:=DoSave;
End;

{ Ouvre un modele ; un fichier .DAT s'ouvre comme un modele d'une seule piece }
Procedure OpenPath(Const Nm:String);
Var Mt:TMat; Q:PPiece;
Begin
 ExtraDir:=DirOf(FExpand(Nm));
 If ExtOf(Nm)='.DAT' Then Begin
  ClearHistory;
  NewDocument;
  ResetEditState;
  MatIdent(Mt);
  Q:=AddPiece(0,LoStr(BaseOf(Nm)),CurColor,Mt,1);
  Models[0].Name:=Copy(UpStr(BaseOf(Nm)),1,36)+'.LDR';
  Inc(ModEpoch);
  FitAllViews;
  StatusMsg:='';
  Touch; NeedTools:=True;
  Exit;
 End;
 If LoadDoc(Nm)Then Begin
  ResetEditState;
  FitAllViews;
  StatusMsg:='';
  Touch; NeedTools:=True;
 End
  Else AskBox('Ouvrir','Impossible de lire le fichier :|'+BaseOf(Nm),0);
End;

Procedure DoOpen;
Var Nm:String;
Begin
 If Not ConfirmDiscard Then Exit;
 Nm:='';
 If FileDialog(0,Nm)Then OpenPath(Nm);
End;

Procedure DoInfo;
Var Q:PPiece; I,Tot,N:Integer; S:String;
Begin
 Tot:=0;
 For I:=0 To ModelCount-1 Do Inc(Tot,Models[I].Count);
 S:='Fichier : '+BaseOf(DocFile)+'|Mod\gles : '+IntStr(ModelCount)+'|Pi\gces (tous mod\gles) : '+IntStr(Tot)+
    '|\Etapes : '+IntStr(MaxStep(CurModel))+'|Pi\gces du mod\gle : '+IntStr(Models[CurModel].Count)+
    '|Biblioth\gque : '+IntStr(CatCount)+' pi\gces|Polygones : '+IntStr(PolyN)+
    '|M\emoire libre : '+IntStr(MemAvail Div 1024)+' Ko';
 AskBox('Informations',S,0);
End;

Procedure DoReindex;
Begin
 If AskBox('Biblioth\gque','Reconstruire l''index de la biblioth\gque ?|(lecture de tous les fichiers .DAT)',1)<>1 Then Exit;
 MouseOff;
 RescanLibrary;
 LoadCatalog;
 MouseOn;
 AskBox('Biblioth\gque',IntStr(CatCount)+' pi\gces index\ees.',0);
 Touch;
End;

Procedure DoQuit;
Begin
 If ConfirmDiscard Then Running:=False;
End;

{ ---------------------------- Vues --------------------------------- }

Procedure ToggleViews;
Begin
 If ViewCount=1 Then ViewCount:=4 Else ViewCount:=1;
 FitAllViews;
 NeedViews:=True; NeedTools:=True;
End;

Procedure SetPreset(K:Integer);
Begin
 ViewPreset(Views[ActiveView],K);
 ZoomFit(Views[ActiveView]);
 NeedViews:=True;
End;

Procedure CycleStuds;
Begin
 StudMode:=(StudMode+1) Mod 4;
 Case StudMode Of
  0:SetMsg('Tenons : automatique');
  1:SetMsg('Tenons : complets');
  2:SetMsg('Tenons : simplifi\es');
  3:SetMsg('Tenons : masqu\es');
 End;
 NeedViews:=True;
End;

Procedure SetPanel(P:Integer);
Begin
 PanelSel:=P;
 PropField:=-1; SearchEdit:=False;
 NeedDock:=True;
End;


{ ====================================================================== }
{ Rendu haute qualite hors ecran : tampon de profondeur, translucidite   }
{ reelle, ombres au sol, antialiasing ; images en lignes sur le tas      }
{ ====================================================================== }

Type
 PRowTab=^TRowTab;
 TRowTab=Array[0..4095] Of Pointer;
 PByteRow=^TByteRow;
 TByteRow=Array[0..65519] Of Byte;
 PZRow=^TZRow;
 TZRow=Array[0..16383] Of LongInt;
 TImg=Record
  W,H:Integer;
  Rows:PRowTab;
 End;

Const
 ZS_PERSP=67108864.0;
 ZS_ORTHO=4096.0;

Var
 HQZS:Real;
 HQBg:Array[0..2] Of Byte;

Function ImgNew(Var I:TImg;W,H:Integer;R,G,B:Byte):Boolean;
Var Y,X:Integer; P:PByteRow;
Begin
 ImgNew:=False;
 I.W:=W; I.H:=H; I.Rows:=Nil;
 If(W<1)Or(H<1)Or(W>4095)Or(H>4095)Then Exit;
 If MaxAvail<LongInt(W)*3*H+200000 Then Exit;
 GetMem(I.Rows,SizeOf(TRowTab));
 FillChar(I.Rows^,SizeOf(TRowTab),0);
 For Y:=0 To H-1 Do Begin
  GetMem(I.Rows^[Y],W*3);
  P:=I.Rows^[Y];
  For X:=0 To W-1 Do Begin P^[X*3]:=R; P^[X*3+1]:=G; P^[X*3+2]:=B; End;
 End;
 ImgNew:=True;
End;

Procedure ImgFree(Var I:TImg);
Var Y:Integer;
Begin
 If I.Rows=Nil Then Exit;
 For Y:=0 To I.H-1 Do If I.Rows^[Y]<>Nil Then FreeMem(I.Rows^[Y],I.W*3);
 FreeMem(I.Rows,SizeOf(TRowTab));
 I.Rows:=Nil;
End;

{ Remplissage d'un triangle avec tampon de profondeur.  Z0..Z2 : profondeur
  (plus grand = plus proche).  Alpha < 255 : melange ; WZ : ecrit la profondeur }
Procedure HQTri(Var B:TImg;ZR:PRowTab;X0,Y0,Z0,X1,Y1,Z1,X2,Y2,Z2:Real;R,G,Bl:Byte;Alpha:Integer;WZ:Boolean;Bias:Real);
Var
 Den,DZX,DZY,Mn,Mx,XL,XR,T,XA,YA,XB,YB:Real;
 YS,YE,XS,XE,Y,X,I,J:Integer;
 PX:Array[0..2] Of Real; PY:Array[0..2] Of Real;
 Px8:PByteRow; ZRw:PZRow; ZK,BK:LongInt; Zv,Inv:Real;
Begin
 Den:=(X1-X0)*(Y2-Y0)-(X2-X0)*(Y1-Y0);
 If Abs(Den)<0.0000001 Then Exit;
 DZX:=((Z1-Z0)*(Y2-Y0)-(Z2-Z0)*(Y1-Y0))/Den;
 DZY:=((Z2-Z0)*(X1-X0)-(Z1-Z0)*(X2-X0))/Den;
 PX[0]:=X0; PX[1]:=X1; PX[2]:=X2; PY[0]:=Y0; PY[1]:=Y1; PY[2]:=Y2;
 Mn:=Y0; Mx:=Y0;
 If Y1<Mn Then Mn:=Y1; If Y2<Mn Then Mn:=Y2;
 If Y1>Mx Then Mx:=Y1; If Y2>Mx Then Mx:=Y2;
 YS:=Trunc(Mn-0.5)+1; If YS<0 Then YS:=0;
 YE:=Trunc(Mx-0.5); If YE>B.H-1 Then YE:=B.H-1;
 BK:=Round(Bias*HQZS*(Z0+Z1+Z2)/3);
 Inv:=Alpha/255;
 For Y:=YS To YE Do Begin
  T:=Y+0.5;
  XL:=1E9; XR:=-1E9;
  For I:=0 To 2 Do Begin
   J:=(I+1) Mod 3;
   XA:=PX[I]; YA:=PY[I]; XB:=PX[J]; YB:=PY[J];
   If((YA<=T)And(YB>T))Or((YB<=T)And(YA>T))Then Begin
    Mn:=XA+(XB-XA)*(T-YA)/(YB-YA);
    If Mn<XL Then XL:=Mn; If Mn>XR Then XR:=Mn;
   End;
  End;
  If XL<=XR Then Begin
  XS:=Trunc(XL-0.5)+1; If XS<0 Then XS:=0;
  XE:=Trunc(XR-0.5); If XE>B.W-1 Then XE:=B.W-1;
  Px8:=B.Rows^[Y]; ZRw:=ZR^[Y];
  For X:=XS To XE Do Begin
   Zv:=Z0+DZX*(X+0.5-X0)+DZY*(T-Y0);
   ZK:=Round(Zv*HQZS)+BK;
   If ZK>ZRw^[X] Then Begin
    If Alpha>=255 Then Begin
     Px8^[X*3]:=R; Px8^[X*3+1]:=G; Px8^[X*3+2]:=Bl;
    End
     Else Begin
      Px8^[X*3]:=Round(Px8^[X*3]*(1-Inv)+R*Inv);
      Px8^[X*3+1]:=Round(Px8^[X*3+1]*(1-Inv)+G*Inv);
      Px8^[X*3+2]:=Round(Px8^[X*3+2]*(1-Inv)+Bl*Inv);
     End;
    If WZ Then ZRw^[X]:=ZK;
   End;
  End;
  End;
 End;
End;

Procedure HQLine(Var B:TImg;ZR:PRowTab;X0,Y0,Z0,X1,Y1,Z1:Real;R,G,Bl:Byte;Thick:Integer);
Var N,I,PX,PY,A,C:Integer; DX,DY,DZ,X,Y,Z:Real; ZRw:PZRow; Px8:PByteRow; ZK:LongInt;
Begin
 DX:=X1-X0; DY:=Y1-Y0;
 N:=Round(Sqrt(DX*DX+DY*DY))+1;
 If N>20000 Then N:=20000;
 DZ:=Z1-Z0;
 For I:=0 To N Do Begin
  X:=X0+DX*I/N; Y:=Y0+DY*I/N; Z:=Z0+DZ*I/N;
  ZK:=Round(Z*HQZS*1.0025);
  PX:=Round(X-0.5); PY:=Round(Y-0.5);
  For A:=0 To Thick-1 Do
   For C:=0 To Thick-1 Do Begin
    If(PX+A>=0)And(PX+A<B.W)And(PY+C>=0)And(PY+C<B.H)Then Begin
     ZRw:=ZR^[PY+C];
     If ZK>=ZRw^[PX+A] Then Begin
      Px8:=B.Rows^[PY+C];
      Px8^[(PX+A)*3]:=R; Px8^[(PX+A)*3+1]:=G; Px8^[(PX+A)*3+2]:=Bl;
     End;
    End;
   End;
 End;
End;

Procedure HQProj(Const V:TVec;Var X,Y,Z:Real);
Begin
 If CamPersp Then Begin
  X:=CamCX+V.X*CamFocal/V.Z; Y:=CamCY-V.Y*CamFocal/V.Z; Z:=1/V.Z;
 End
  Else Begin
   X:=CamCX+V.X*CamOrtho; Y:=CamCY-V.Y*CamOrtho; Z:=(8000-V.Z)/1000;
  End;
End;

{ Ajoute les faces du sol (damier de tenons) et les ombres portees }
Procedure HQFloorShadows(Floor,Shadow:Boolean);
Var
 Mn,Mx,A,B:TVec; I:TMat; Q:PPiece; X0,X1,Z0,Z1,Y:Real; K,L,J,M,N:Integer;
 Pts:Array[0..7] Of TVec; Hx:Array[0..15] Of Integer; Hn:Integer; H:PHQ;
 Cx:Array[0..7] Of Real; Cz:Array[0..7] Of Real; Used:Array[0..7] Of Boolean;
 Lx,Ly,Lz,T:Real; V:TVec; O:TVec; Ok:Boolean; Fx0,Fz0:Integer;
 Procedure Tri(Kind:Byte;Alpha,R,G,Bl:Byte;Const P0,P1,P2:TVec);
 Var Hh:PHQ; Q0,Q1,Q2:TVec;
 Begin
  MatApply(CamM,P0,Q0); MatApply(CamM,P1,Q1); MatApply(CamM,P2,Q2);
  If CamPersp And((Q0.Z<NEARZ)Or(Q1.Z<NEARZ)Or(Q2.Z<NEARZ))Then Exit;
  Hh:=HQNew(Kind,3);
  Hh^.V[0]:=Q0; Hh^.V[1]:=Q1; Hh^.V[2]:=Q2;
  Hh^.R:=R; Hh^.G:=G; Hh^.B:=Bl; Hh^.Alpha:=Alpha;
 End;
Begin
 MatIdent(I);
 BoxEmpty(Mn,Mx);
 ModelBounds(CurModel,I,False,False,Mn,Mx,0);
 If BoxIsEmpty(Mn,Mx)Then Exit;
 Y:=GroundY;
 X0:=Trunc((Mn.X-160)/20)*20; X1:=Trunc((Mx.X+160)/20)*20;
 Z0:=Trunc((Mn.Z-160)/20)*20; Z1:=Trunc((Mx.Z+160)/20)*20;
 If Floor Then Begin
  VSet(A,X0,Y,Z0); VSet(B,X1,Y,Z0);
  Pts[0]:=A; Pts[1]:=B; VSet(Pts[2],X1,Y,Z1); VSet(Pts[3],X0,Y,Z1);
  Tri(3,255,232,234,238,Pts[0],Pts[1],Pts[2]);
  Tri(3,255,232,234,238,Pts[0],Pts[2],Pts[3]);
  { tenons du sol }
  Fx0:=Round(X0); Fz0:=Round(Z0);
  K:=Fx0+10;
  M:=0;
  While(K<X1)And(M<70)Do Begin
   L:=Fz0+10; N:=0;
   While(L<Z1)And(N<70)Do Begin
    For J:=0 To 7 Do Begin
     VSet(V,K,Y-0.4,L);
     VSet(A,K+6.2*Cos(J*Pi/4),Y-0.4,L+6.2*Sin(J*Pi/4));
     VSet(B,K+6.2*Cos((J+1)*Pi/4),Y-0.4,L+6.2*Sin((J+1)*Pi/4));
     Tri(3,255,218,221,227,V,B,A);
    End;
    Inc(L,20); Inc(N);
   End;
   Inc(K,20); Inc(M);
  End;
 End;
 If Shadow Then Begin
  Lx:=0.40; Ly:=1; Lz:=0.32;
  Q:=Models[CurModel].First;
  While Q<>Nil Do Begin
   If PieceVisible(Q)Then Begin
    PieceBounds(Q,False,A,B);
    For K:=0 To 7 Do Begin
     If K And 1=0 Then V.X:=A.X Else V.X:=B.X;
     If K And 2=0 Then V.Y:=A.Y Else V.Y:=B.Y;
     If K And 4=0 Then V.Z:=A.Z Else V.Z:=B.Z;
     T:=(Y-V.Y)/Ly;
     Cx[K]:=V.X+Lx*T; Cz[K]:=V.Z+Lz*T;
    End;
    { enveloppe convexe (Jarvis) des 8 points }
    Hn:=0;
    M:=0;
    For K:=1 To 7 Do If(Cx[K]<Cx[M])Or((Cx[K]=Cx[M])And(Cz[K]<Cz[M]))Then M:=K;
    K:=M;
    Repeat
     Hx[Hn]:=K; Inc(Hn);
     L:=(K+1) Mod 8;
     For J:=0 To 7 Do Begin
      If(Cx[L]-Cx[K])*(Cz[J]-Cz[K])-(Cz[L]-Cz[K])*(Cx[J]-Cx[K])<-0.001 Then L:=J;
     End;
     K:=L;
    Until(K=M)Or(Hn>=14);
    For K:=1 To Hn-2 Do Begin
     VSet(Pts[0],Cx[Hx[0]],Y-0.2,Cz[Hx[0]]);
     VSet(Pts[1],Cx[Hx[K]],Y-0.2,Cz[Hx[K]]);
     VSet(Pts[2],Cx[Hx[K+1]],Y-0.2,Cz[Hx[K+1]]);
     Tri(2,34,20,20,40,Pts[0],Pts[1],Pts[2]);
    End;
   End;
   Q:=Q^.Next;
  End;
 End;
End;

{ Rend la vue V en W x H pixels (AA x AA sur-echantillons) dans Out }
Function RenderToImg(Var V:TView;W,H,AA:Integer;Floor,Shadow:Boolean;Var Out:TImg):Boolean;
Var
 VV:TView; BW,BH,X,Y,I,J,A,C,SR,SG,SB:Integer;
 Buf:TImg; ZR:PRowTab; Z:PZRow; P:PHQ; X0,Y0,Z0,X1,Y1,Z1,X2,Y2,Z2,X3,Y3,Z3:Real;
 Th:Integer; Pass:Integer; PS,PD:PByteRow; N:Integer; BgV:Byte;
Begin
 RenderToImg:=False;
 If AA<1 Then AA:=1; If AA>4 Then AA:=4;
 While(W*AA>4090)Or(H*AA>4090)Do Dec(AA);
 If AA<1 Then Exit;
 BW:=W*AA; BH:=H*AA;
 Case BgIdx Of 1:BgV:=170; 2:BgV:=85; 3:BgV:=0; Else BgV:=255; End;
 If Not ImgNew(Buf,BW,BH,BgV,BgV,BgV)Then Exit;
 Out.Rows:=Nil;
 If Not ImgNew(Out,W,H,BgV,BgV,BgV)Then Begin ImgFree(Buf); Exit; End;
 GetMem(ZR,SizeOf(TRowTab));
 FillChar(ZR^,SizeOf(TRowTab),0);
 For Y:=0 To BH-1 Do Begin
  GetMem(ZR^[Y],BW*4);
  Z:=ZR^[Y];
  For X:=0 To BW-1 Do Z^[X]:=-2147483647;
 End;
 VV:=V; VV.X1:=0; VV.Y1:=0; VV.X2:=BW-1; VV.Y2:=BH-1;
 If Not V.Persp Then VV.Zoom:=V.Zoom*BH/(V.Y2-V.Y1+1);
 SetupCamera(VV);
 If CamPersp Then HQZS:=ZS_PERSP Else HQZS:=ZS_ORTHO;
 If CacheCount>CACHE_MAX Then FlushCache;
 ComputeGround;
 HQMode:=True; HQFree;
 BuildScene(False);
 HQFloorShadows(Floor,Shadow);
 HQMode:=False;
 Th:=AA;
 For Pass:=0 To 3 Do Begin
  P:=HQHead; N:=0;
  While P<>Nil Do Begin
   Inc(N); If N And 1023=0 Then LatchMouse;
   If((Pass=0)And(((P^.Kind=0)And(P^.Alpha=255))Or(P^.Kind=3)))
    Or((Pass=1)And(P^.Kind=2))
    Or((Pass=2)And(P^.Kind=0)And(P^.Alpha<255))Then Begin
    HQProj(P^.V[0],X0,Y0,Z0); HQProj(P^.V[1],X1,Y1,Z1); HQProj(P^.V[2],X2,Y2,Z2);
    If Pass=1 Then Begin
     HQTri(Buf,ZR,X0,Y0,Z0,X1,Y1,Z1,X2,Y2,Z2,P^.R,P^.G,P^.B,P^.Alpha,False,0.0015);
    End
     Else HQTri(Buf,ZR,X0,Y0,Z0,X1,Y1,Z1,X2,Y2,Z2,P^.R,P^.G,P^.B,P^.Alpha,Pass=0,0);
    If P^.N=4 Then Begin
     HQProj(P^.V[3],X3,Y3,Z3);
     HQTri(Buf,ZR,X0,Y0,Z0,X2,Y2,Z2,X3,Y3,Z3,P^.R,P^.G,P^.B,P^.Alpha,Pass=0,0);
    End;
   End
    Else If(Pass=3)And(P^.Kind=1)Then Begin
     HQProj(P^.V[0],X0,Y0,Z0); HQProj(P^.V[1],X1,Y1,Z1);
     HQLine(Buf,ZR,X0,Y0,Z0,X1,Y1,Z1,P^.R,P^.G,P^.B,Th);
    End;
   P:=P^.Next;
  End;
 End;
 HQFree;
 { reduction : moyenne des AA x AA sur-echantillons }
 For Y:=0 To H-1 Do Begin
  PD:=Out.Rows^[Y];
  For X:=0 To W-1 Do Begin
   SR:=0; SG:=0; SB:=0;
   For A:=0 To AA-1 Do Begin
    PS:=Buf.Rows^[Y*AA+A];
    For C:=0 To AA-1 Do Begin
     Inc(SR,PS^[(X*AA+C)*3]); Inc(SG,PS^[(X*AA+C)*3+1]); Inc(SB,PS^[(X*AA+C)*3+2]);
    End;
   End;
   PD^[X*3]:=SR Div(AA*AA); PD^[X*3+1]:=SG Div(AA*AA); PD^[X*3+2]:=SB Div(AA*AA);
  End;
 End;
 For Y:=0 To BH-1 Do FreeMem(ZR^[Y],BW*4);
 FreeMem(ZR,SizeOf(TRowTab));
 ImgFree(Buf);
 RenderToImg:=True;
End;

{ ---------------------------- Ecriture d'images -------------------------- }

Procedure PutLong(Var F:File;V:LongInt);
Begin BlockWrite(F,V,4); End;

Procedure PutWord(Var F:File;V:Word);
Begin BlockWrite(F,V,2); End;

Function WriteBMP24(Const Path:String;Const I:TImg):Boolean;
Var F:File; Hd:Array[0..53] Of Byte; Sz:LongInt; Pad,X,Y:Integer; Row:PByteRow; Z:Array[0..3] Of Byte;
Begin
 WriteBMP24:=False;
 Pad:=(4-(I.W*3) Mod 4) Mod 4;
 Sz:=54+LongInt(I.W*3+Pad)*I.H;
 FillChar(Hd,SizeOf(Hd),0);
 Hd[0]:=Ord('B'); Hd[1]:=Ord('M');
 Move(Sz,Hd[2],4); Hd[10]:=54; Hd[14]:=40;
 Sz:=I.W; Move(Sz,Hd[18],4); Sz:=I.H; Move(Sz,Hd[22],4);
 Hd[26]:=1; Hd[28]:=24;
 {$I-}
 Assign(F,Path); Rewrite(F,1);
 
 If IOResult<>0 Then Exit;
 BlockWrite(F,Hd,54);
 FillChar(Z,4,0);
 GetMem(Row,I.W*3+4);
 For Y:=I.H-1 DownTo 0 Do Begin
  For X:=0 To I.W-1 Do Begin
   Row^[X*3]:=PByteRow(I.Rows^[Y])^[X*3+2];
   Row^[X*3+1]:=PByteRow(I.Rows^[Y])^[X*3+1];
   Row^[X*3+2]:=PByteRow(I.Rows^[Y])^[X*3];
  End;
  BlockWrite(F,Row^,I.W*3);
  If Pad>0 Then BlockWrite(F,Z,Pad);
 End;
 FreeMem(Row,I.W*3+4);
 Close(F);
 WriteBMP24:=True;
End;

{ PNG : flux zlib en blocs "stockes" (sans compression) }
Var CrcTab:Array[0..255] Of LongInt; CrcReady:Boolean;

Procedure CrcInit;
Var N,K:Integer; C:LongInt;
Begin
 For N:=0 To 255 Do Begin
  C:=N;
  For K:=0 To 7 Do
   If(C And 1)<>0 Then C:=LongInt($EDB88320) Xor((C Shr 1) And $7FFFFFFF) Else C:=(C Shr 1) And $7FFFFFFF;
  CrcTab[N]:=C;
 End;
 CrcReady:=True;
End;

Function CrcUpd(Crc:LongInt;Var Buf;Len:Integer):LongInt;
Var I:Integer; P:PByteRow;
Begin
 P:=@Buf;
 For I:=0 To Len-1 Do Crc:=CrcTab[(Crc Xor P^[I]) And 255] Xor((Crc Shr 8) And $FFFFFF);
 CrcUpd:=Crc;
End;

Procedure BE32(Var A:Array Of Byte;Pos:Integer;V:LongInt);
Begin
 A[Pos]:=(V Shr 24) And 255; A[Pos+1]:=(V Shr 16) And 255; A[Pos+2]:=(V Shr 8) And 255; A[Pos+3]:=V And 255;
End;

Procedure PngChunk(Var F:File;Const Tp:String;Var Data;Len:Integer);
Var Hd:Array[0..7] Of Byte; Cr:LongInt; Tl:Array[0..3] Of Byte; I:Integer;
Begin
 BE32(Hd,0,Len);
 For I:=0 To 3 Do Hd[4+I]:=Ord(Tp[I+1]);
 BlockWrite(F,Hd,8);
 If Len>0 Then BlockWrite(F,Data,Len);
 Cr:=CrcUpd(LongInt($FFFFFFFF),Hd[4],4);
 If Len>0 Then Cr:=CrcUpd(Cr,Data,Len);
 Cr:=Cr Xor LongInt($FFFFFFFF);
 BE32(Tl,0,Cr);
 BlockWrite(F,Tl,4);
End;

Function WritePNG(Const Path:String;Const I:TImg):Boolean;
Var
 F:File; Hd:Array[0..12] Of Byte; Sig:Array[0..7] Of Byte; Raw,Total,Rem:LongInt; Blocks:LongInt;
 Y,X:Integer; Buf:PByteRow; Fill:Integer; Cr,Ad1,Ad2:LongInt; Lb:Array[0..7] Of Byte; Tl:Array[0..3] Of Byte;
 Idat:Array[0..7] Of Byte; Row:PByteRow; Pos:Integer; Done:Boolean;
 Procedure Emit(Var Data;Len:Integer);
 Begin
  BlockWrite(F,Data,Len);
  Cr:=CrcUpd(Cr,Data,Len);
 End;
 Procedure Adler(Var Data;Len:Integer);
 Var K:Integer; P:PByteRow;
 Begin
  P:=@Data;
  For K:=0 To Len-1 Do Begin
   Ad1:=(Ad1+P^[K]) Mod 65521;
   Ad2:=(Ad2+Ad1) Mod 65521;
  End;
 End;
 Procedure FlushBlock(Last:Boolean);
 Var Hb:Array[0..4] Of Byte;
 Begin
  If Fill=0 Then Exit;
  If Last Then Hb[0]:=1 Else Hb[0]:=0;
  Hb[1]:=Fill And 255; Hb[2]:=(Fill Shr 8) And 255;
  Hb[3]:=(Not Fill) And 255; Hb[4]:=((Not Fill) Shr 8) And 255;
  Emit(Hb,5);
  Emit(Buf^,Fill);
  Adler(Buf^,Fill);
  Fill:=0;
 End;
 Procedure PutB(B:Byte);
 Begin
  Buf^[Fill]:=B; Inc(Fill);
  Dec(Rem);
  If Fill=30000 Then FlushBlock(Rem=0);
 End;
Begin
 WritePNG:=False;
 If Not CrcReady Then CrcInit;
 {$I-}
 Assign(F,Path); Rewrite(F,1);
 
 If IOResult<>0 Then Exit;
 Sig[0]:=137; Sig[1]:=80; Sig[2]:=78; Sig[3]:=71; Sig[4]:=13; Sig[5]:=10; Sig[6]:=26; Sig[7]:=10;
 BlockWrite(F,Sig,8);
 FillChar(Hd,SizeOf(Hd),0);
 BE32(Hd,0,I.W); BE32(Hd,4,I.H); Hd[8]:=8; Hd[9]:=2;
 PngChunk(F,'IHDR',Hd,13);
 Raw:=LongInt(I.H)*(I.W*3+1);
 Blocks:=(Raw+29999) Div 30000;
 Total:=2+Raw+5*Blocks+4;
 BE32(Lb,0,Total);
 { chunk IDAT : en-tete puis flux }
 BlockWrite(F,Lb,4);
 Idat[0]:=Ord('I'); Idat[1]:=Ord('D'); Idat[2]:=Ord('A'); Idat[3]:=Ord('T');
 Cr:=LongInt($FFFFFFFF);
 Emit(Idat,4);
 Idat[0]:=$78; Idat[1]:=$01;
 Emit(Idat,2);
 GetMem(Buf,30100);
 Fill:=0; Rem:=Raw; Ad1:=1; Ad2:=0;
 For Y:=0 To I.H-1 Do Begin
  PutB(0);
  Row:=I.Rows^[Y];
  For X:=0 To I.W*3-1 Do PutB(Row^[X]);
 End;
 FlushBlock(True);
 FreeMem(Buf,30100);
 BE32(Idat,0,(Ad2 Shl 16) Or Ad1);
 Emit(Idat,4);
 Cr:=Cr Xor LongInt($FFFFFFFF);
 BE32(Tl,0,Cr);
 BlockWrite(F,Tl,4);
 PngChunk(F,'IEND',Idat,0);
 Close(F);
 WritePNG:=True;
End;

{ GIF : palette 6x6x6 + tramage ordonne ; LZW sans compression (code vidage periodique) }
Const Bayer:Array[0..15] Of Integer=(0,8,2,10,12,4,14,6,3,11,1,9,15,7,13,5);

Procedure GifPalette(Var F:File);
Var I,R,G,B:Integer; P:Array[0..767] Of Byte;
Begin
 FillChar(P,SizeOf(P),0);
 For I:=0 To 215 Do Begin
  R:=I Div 36; G:=(I Div 6) Mod 6; B:=I Mod 6;
  P[I*3]:=R*51; P[I*3+1]:=G*51; P[I*3+2]:=B*51;
 End;
 BlockWrite(F,P,768);
End;

Procedure GifFrame(Var F:File;Const I:TImg;Delay:Integer;First,Anim:Boolean);
Var
 Hd:Array[0..12] Of Byte; Gc:Array[0..7] Of Byte; Id:Array[0..9] Of Byte;
 X,Y,R,G,B,T,Cnt:Integer; Row:PByteRow;
 Acc,NBits:LongInt; Blk:Array[0..255] Of Byte; BL:Integer; Zero:Byte;
 Procedure PutCode(C:Integer);
 Begin
  Acc:=Acc Or(LongInt(C) Shl NBits);
  Inc(NBits,9);
  While NBits>=8 Do Begin
   Blk[BL+1]:=Acc And 255; Inc(BL);
   Acc:=(Acc Shr 8) And $FFFFFF; Dec(NBits,8);
   If BL=255 Then Begin Blk[0]:=255; BlockWrite(F,Blk,256); BL:=0; End;
  End;
 End;
 Function Qz(V:Integer;Bay:Integer):Integer;
 Var A,K:Integer;
 Begin
  A:=V+(Bay-8)*3;
  If A<0 Then A:=0; If A>255 Then A:=255;
  K:=(A+25) Div 51;
  If K>5 Then K:=5;
  Qz:=K;
 End;
Begin
 If First Then Begin
  Hd[0]:=Ord('G'); Hd[1]:=Ord('I'); Hd[2]:=Ord('F'); Hd[3]:=Ord('8'); Hd[4]:=Ord('9'); Hd[5]:=Ord('a');
  Hd[6]:=I.W And 255; Hd[7]:=I.W Shr 8; Hd[8]:=I.H And 255; Hd[9]:=I.H Shr 8;
  Hd[10]:=$F7; Hd[11]:=0; Hd[12]:=0;
  BlockWrite(F,Hd,13);
  GifPalette(F);
  If Anim Then Begin
   Blk[0]:=$21; Blk[1]:=$FF; Blk[2]:=11;
   Move('NETSCAPE2.0',Blk[3],11);
   Blk[14]:=3; Blk[15]:=1; Blk[16]:=0; Blk[17]:=0; Blk[18]:=0;
   BlockWrite(F,Blk,19);
  End;
 End;
 Gc[0]:=$21; Gc[1]:=$F9; Gc[2]:=4; Gc[3]:=0; Gc[4]:=Delay And 255; Gc[5]:=Delay Shr 8; Gc[6]:=0; Gc[7]:=0;
 BlockWrite(F,Gc,8);
 Id[0]:=$2C; Id[1]:=0; Id[2]:=0; Id[3]:=0; Id[4]:=0;
 Id[5]:=I.W And 255; Id[6]:=I.W Shr 8; Id[7]:=I.H And 255; Id[8]:=I.H Shr 8; Id[9]:=0;
 BlockWrite(F,Id,10);
 Zero:=8;
 BlockWrite(F,Zero,1);
 Acc:=0; NBits:=0; BL:=0; Cnt:=0;
 PutCode(256);
 For Y:=0 To I.H-1 Do Begin
  Row:=I.Rows^[Y];
  For X:=0 To I.W-1 Do Begin
   T:=Bayer[(Y And 3)*4+(X And 3)];
   R:=Qz(Row^[X*3],T); G:=Qz(Row^[X*3+1],T); B:=Qz(Row^[X*3+2],T);
   PutCode(R*36+G*6+B);
   Inc(Cnt);
   If Cnt>=250 Then Begin PutCode(256); Cnt:=0; End;
  End;
 End;
 PutCode(257);
 If NBits>0 Then Begin Blk[BL+1]:=Acc And 255; Inc(BL); End;
 If BL>0 Then Begin Blk[0]:=BL; BlockWrite(F,Blk,BL+1); End;
 Zero:=0;
 BlockWrite(F,Zero,1);
End;

Procedure GifEnd(Var F:File);
Var T:Byte;
Begin
 T:=$3B;
 BlockWrite(F,T,1);
End;

Function WriteGIF(Const Path:String;Const I:TImg):Boolean;
Var F:File;
Begin
 WriteGIF:=False;
 {$I-}
 Assign(F,Path); Rewrite(F,1);
 
 If IOResult<>0 Then Exit;
 GifFrame(F,I,0,True,False);
 GifEnd(F);
 Close(F);
 WriteGIF:=True;
End;

{ Ecrit l'image selon l'extension (.PNG .BMP .GIF) }
Function WriteImage(Const Path:String;Const I:TImg):Boolean;
Var E:String;
Begin
 E:=ExtOf(Path);
 If E='.BMP' Then WriteImage:=WriteBMP24(Path,I)
 Else If E='.GIF' Then WriteImage:=WriteGIF(Path,I)
 Else WriteImage:=WritePNG(Path,I);
End;

Procedure ExportImageCmd;
Var Nm,S:String; V:Array[0..3] Of Real; N:Integer; Img:TImg; W,H,AA:Integer; Vw:TView;
Begin
 Nm:=BaseOf(DocFile);
 If Not FileDialog(2,Nm)Then Exit;
 If ExtOf(Nm)='' Then Nm:=Nm+'.PNG';
 S:='800 600 2';
 If Not InputBox('Image','Largeur hauteur antialiasing (1-4) :',S,24)Then Exit;
 N:=ParseNums(S,V,3);
 If N<2 Then Begin AskBox('Image','Format : largeur hauteur [aa]',0); Exit; End;
 W:=Round(V[0]); H:=Round(V[1]);
 If N>=3 Then AA:=Round(V[2]) Else AA:=2;
 If(W<16)Or(H<16)Or(W>2000)Or(H>2000)Then Begin AskBox('Image','Dimensions : 16 a 2000 pixels.',0); Exit; End;
 If FullRedraw Then Begin RedrawAll; FullRedraw:=False; End;
 SetMsg('Rendu en cours...');
 DrawStatus; FlushScreen;
 Vw:=Views[ActiveView];
 If RenderToImg(Vw,W,H,AA,True,True,Img)Then Begin
  If WriteImage(Nm,Img)Then SetMsg('Image enregistr\ee : '+BaseOf(Nm))
  Else AskBox('Image','Erreur d''\ecriture.',0);
  ImgFree(Img);
 End
  Else AskBox('Image','M\emoire insuffisante pour ce rendu.',0);
End;

{ ====================================================================== }
{ Geometrie monde : POV-Ray, Wavefront OBJ, 3D Studio                    }
{ ====================================================================== }

Type
 TFace=Array[0..3] Of TVec;
 TGeoProc=Procedure(N:Integer;Var P:TFace;Code:LongInt);

Var
 GeoProc:TGeoProc;

Procedure GeoEmit(N,Cull:Integer;Flip:Boolean;Var P:TFace;Code:LongInt);
Var T:TVec; Rev:Boolean;
Begin
 Rev:=(Cull=2)<>Flip;
 If Rev Then Begin
  If N=3 Then Begin T:=P[0]; P[0]:=P[2]; P[2]:=T; End
  Else Begin T:=P[0]; P[0]:=P[3]; P[3]:=T; T:=P[1]; P[1]:=P[2]; P[2]:=T; End;
 End;
 GeoProc(N,P,Code);
End;

Procedure GeoStud(Const M:TMat;Code:LongInt;Flip:Boolean);
Var I,J:Integer; T,B:Array[0..7] Of TVec; V,C:TVec; F:TFace;
Begin
 For I:=0 To 7 Do Begin
  VSet(V,StudCos[I],-4,StudSin[I]); MatApply(M,V,T[I]);
  VSet(V,StudCos[I],0,StudSin[I]); MatApply(M,V,B[I]);
 End;
 VSet(V,0,-4,0); MatApply(M,V,C);
 For I:=0 To 7 Do Begin
  J:=(I+1) And 7;
  F[0]:=T[I]; F[1]:=B[I]; F[2]:=B[J]; F[3]:=T[J];
  GeoEmit(4,1,Flip,F,Code);
 End;
 I:=0;
 While I<8 Do Begin
  F[0]:=C; F[1]:=T[I]; F[2]:=T[(I+1) And 7]; F[3]:=T[(I+2) And 7];
  GeoEmit(4,1,Flip,F,Code);
  Inc(I,2);
 End;
End;

Procedure GeoPart(P:PPart;Const M:TMat;Code:LongInt);
Var Q:PPrim; C2:LongInt; I,N:Integer; F:TFace; Flip:Boolean; X:TMat;
Begin
 If Not P^.Flattened Then FlattenPart(P);
 Flip:=MatDet(M)<0;
 Q:=P^.Flat;
 While Q<>Nil Do Begin
  C2:=Q^.Col; If(C2=16)Or(C2=24)Then C2:=Code;
  Case Q^.Kind Of
   PK_STUD:Begin
    MatMul(M,Q^.M,X);
    GeoStud(X,C2,Flip<>(Q^.Cull=1));
   End;
   PK_TRI,PK_QUAD:Begin
    N:=Q^.Kind;
    For I:=0 To N-1 Do MatApply(M,Q^.P[I],F[I]);
    GeoEmit(N,Q^.Cull,Flip,F,C2);
   End;
  End;
  Q:=Q^.Next;
 End;
End;

Procedure GeoPiece(Q:PPiece;Const Parent:TMat;PCode:LongInt;Depth:Integer);
Var T:TMat; C:LongInt; S:Integer; P:PPart; Q2:PPiece;
Begin
 MatMul(Parent,Q^.M,T);
 C:=Q^.Col; If(C=16)Or(C=24)Then C:=PCode;
 S:=PieceSub(Q);
 If S>=0 Then Begin
  If Depth<12 Then Begin
   Q2:=Models[S].First;
   While Q2<>Nil Do Begin GeoPiece(Q2,T,C,Depth+1); Q2:=Q2^.Next; End;
  End;
 End
  Else Begin
   P:=PiecePart(Q);
   If P<>Nil Then GeoPart(P,T,C);
  End;
End;

Procedure GeoWalk(Proc:TGeoProc);
Var Q:PPiece; I:TMat;
Begin
 GeoProc:=Proc;
 MatIdent(I);
 Q:=Models[CurModel].First;
 While Q<>Nil Do Begin
  If PieceVisible(Q)Then GeoPiece(Q,I,7,0);
  Q:=Q^.Next;
 End;
End;

Function ExportFile(Const Title:String;Const Ext:String;Var Nm:String):Boolean;
Begin
 ExportFile:=False;
 Nm:=BaseOf(DocFile);
 DlgExt:=Ext; DlgTtl:='- '+Title;
 If Not FileDialog(3,Nm)Then Exit;
 If ExtOf(Nm)='' Then Nm:=Nm+Ext;
 If FullRedraw Then Begin RedrawAll; FullRedraw:=False; End;
 ExportFile:=True;
End;

{ ---------------------------- POV-Ray ------------------------------------ }

Var
 GF:Text;
 GCount:LongInt;
 GColors:PAgg;

Procedure PovFace(N:Integer;Var P:TFace;Code:LongInt);
 Function V(I:Integer):String;
 Begin
  V:='<'+RStr(P[I].X,2)+','+RStr(-P[I].Y,2)+','+RStr(P[I].Z,2)+'>';
 End;
Begin
 WriteLn(GF,'triangle{',V(0),',',V(1),',',V(2),' texture{M',Code,'}}');
 If N=4 Then WriteLn(GF,'triangle{',V(0),',',V(2),',',V(3),' texture{M',Code,'}}');
 Inc(GCount);
End;

Procedure PovColors(N:Integer;Var P:TFace;Code:LongInt);
Var A,T:PAgg;
Begin
 A:=Agg; T:=Nil;
 While A<>Nil Do Begin If A^.C=Code Then Exit; T:=A; A:=A^.Next; End;
 New(A); A^.C:=Code; A^.Q:=0; A^.N:=''; A^.Next:=Nil;
 If T=Nil Then Agg:=A Else T^.Next:=A;
End;

Procedure ExportPOVCmd;
Var Nm:String; V:TView; C:PAgg; R,G,B,Fin:Byte; Tr:Boolean; Pos:TVec; Ar:Real; CC:PColor;
Begin
 If Not ExportFile('POV-Ray','.POV',Nm)Then Exit;
 FreeAgg;
 GeoWalk(PovColors);
 {$I-}
 Assign(GF,Nm); Rewrite(GF);
 
 If IOResult<>0 Then Begin FreeAgg; AskBox('POV-Ray','Impossible de cr\eer le fichier.',0); Exit; End;
 V:=Views[ActiveView];
 LookFromCamera(V.Yaw,V.Pitch,V.Dist,V.Tgt,Pos);
 Ar:=(V.X2-V.X1+1)/(V.Y2-V.Y1+1);
 WriteLn(GF,'// Genere par Cadre de Bloc (OS2-Zero)');
 WriteLn(GF,'#version 3.6;');
 WriteLn(GF,'global_settings{assumed_gamma 1.0 max_trace_level 12}');
 WriteLn(GF,'background{color rgb<1,1,1>}');
 WriteLn(GF,'camera{location<',RStr(Pos.X,2),',',RStr(-Pos.Y,2),',',RStr(Pos.Z,2),'> look_at<',
  RStr(V.Tgt.X,2),',',RStr(-V.Tgt.Y,2),',',RStr(V.Tgt.Z,2),'> right x*',RStr(Ar,3),
  ' angle ',RStr(2*ArcTan(Sin(V.Fov*Pi/360)/Cos(V.Fov*Pi/360)*Ar)*180/Pi,2),'}');
 WriteLn(GF,'light_source{<',RStr(Pos.X+300,1),',',RStr(-Pos.Y+900,1),',',RStr(Pos.Z-300,1),'> color rgb 1.0}');
 WriteLn(GF,'light_source{<',RStr(Pos.X-600,1),',',RStr(-Pos.Y+500,1),',',RStr(Pos.Z+400,1),'> color rgb 0.35 shadowless}');
 ComputeGround;
 WriteLn(GF,'plane{y,',RStr(-GroundY,2),' pigment{color rgb<0.92,0.93,0.95>} finish{ambient 0.4 diffuse 0.6}}');
 C:=Agg;
 While C<>Nil Do Begin
  ColInfo(C^.C,R,G,B,Tr,Fin);
  Write(GF,'#declare M',C^.C,'=texture{pigment{rgb<',RStr(R/255,3),',',RStr(G/255,3),',',RStr(B/255,3));
  If Tr Then Write(GF,' transmit 0.55');
  Write(GF,'>}finish{phong 0.55 phong_size 40 ambient 0.25 diffuse 0.8');
  If(Fin And(FN_CHROME Or FN_METAL))<>0 Then Write(GF,' metallic reflection 0.25');
  WriteLn(GF,'}};');
  C:=C^.Next;
 End;
 GCount:=0;
 WriteLn(GF,'union{');
 GeoWalk(PovFace);
 WriteLn(GF,'}');
 Close(GF);
 FreeAgg;
 SetMsg('POV-Ray : '+IntStr(GCount)+' faces');
End;

{ ---------------------------- Wavefront OBJ ------------------------------ }

Var
 ObjV:LongInt; ObjLast:LongInt; MF:Text;

Procedure ObjFace(N:Integer;Var P:TFace;Code:LongInt);
Var I:Integer;
Begin
 If Code<>ObjLast Then Begin WriteLn(GF,'usemtl M',Code); ObjLast:=Code; End;
 For I:=0 To N-1 Do WriteLn(GF,'v ',RStr(P[I].X,3),' ',RStr(-P[I].Y,3),' ',RStr(-P[I].Z,3));
 Write(GF,'f');
 For I:=0 To N-1 Do Write(GF,' ',ObjV+I);
 WriteLn(GF);
 Inc(ObjV,N);
End;

Procedure ExportOBJCmd;
Var Nm,Mn:String; C:PAgg; R,G,B,Fin:Byte; Tr:Boolean;
Begin
 If Not ExportFile('Wavefront OBJ','.OBJ',Nm)Then Exit;
 FreeAgg;
 GeoWalk(PovColors);
 Mn:=ForceExt(Nm,'.MTL');
 {$I-}
 Assign(MF,Mn); Rewrite(MF);
 
 If IOResult<>0 Then Begin FreeAgg; AskBox('OBJ','Impossible de cr\eer le fichier.',0); Exit; End;
 C:=Agg;
 While C<>Nil Do Begin
  ColInfo(C^.C,R,G,B,Tr,Fin);
  WriteLn(MF,'newmtl M',C^.C);
  WriteLn(MF,'Kd ',RStr(R/255,3),' ',RStr(G/255,3),' ',RStr(B/255,3));
  WriteLn(MF,'Ka 0.15 0.15 0.15');
  WriteLn(MF,'Ks 0.30 0.30 0.30');
  If Tr Then WriteLn(MF,'d 0.5') Else WriteLn(MF,'d 1.0');
  C:=C^.Next;
 End;
 Close(MF);
 {$I-}
 Assign(GF,Nm); Rewrite(GF);
 
 If IOResult<>0 Then Begin FreeAgg; Exit; End;
 WriteLn(GF,'# Genere par Cadre de Bloc (OS2-Zero)');
 WriteLn(GF,'mtllib ',BaseOf(Mn));
 ObjV:=1; ObjLast:=-1;
 GeoWalk(ObjFace);
 Close(GF);
 FreeAgg;
 SetMsg('OBJ : '+IntStr(ObjV-1)+' sommets');
End;

{ ---------------------------- 3D Studio ---------------------------------- }

Var
 DF:File;
 SelCode:LongInt;
 PartSkip,PartLeft:LongInt;
 TriCnt:LongInt;
 Pass3:Integer;
 VBuf:PByteRow;
 VN:LongInt;
 TmpV:Array[0..2] Of TVec;

Procedure W16(V:LongInt);
Var W:Word;
Begin
 W:=V;
 BlockWrite(DF,W,2);
End;

Procedure W32(V:LongInt);
Begin
 BlockWrite(DF,V,4);
End;

Procedure WF(V:Real);
Var S:Single;
Begin
 S:=V;
 BlockWrite(DF,S,4);
End;

Function BeginChunk(Id:LongInt):LongInt;
Begin
 BeginChunk:=FilePos(DF);
 W16(Id);
 W32(0);
End;

Procedure EndChunk(Pos:LongInt);
Var E:LongInt;
Begin
 E:=FilePos(DF);
 Seek(DF,Pos+2);
 W32(E-Pos);
 Seek(DF,E);
End;

Procedure WriteAsciiz(Const S:String);
Var Z:Byte;
Begin
 If Length(S)>0 Then BlockWrite(DF,S[1],Length(S));
 Z:=0; BlockWrite(DF,Z,1);
End;

{ Passe 1 : compte les triangles par couleur ; passe 2 : ecrit les sommets ; passe 3 : les faces }
Procedure TriFace(N:Integer;Var P:TFace;Code:LongInt);
Var K,I:Integer; A:PAgg; Idx:Array[0..2] Of Integer;
 Procedure Tri(I0,I1,I2:Integer);
 Var J:Integer;
 Begin
  Case Pass3 Of
   0:Begin
    A:=Agg;
    While(A<>Nil)And(A^.C<>Code)Do A:=A^.Next;
    If A<>Nil Then Inc(A^.Q);
   End;
   1:If Code=SelCode Then Begin
    If PartSkip>0 Then Dec(PartSkip)
    Else If PartLeft>0 Then Begin
     Dec(PartLeft);
     Idx[0]:=I0; Idx[1]:=I1; Idx[2]:=I2;
     For J:=0 To 2 Do Begin WF(P[Idx[J]].X); WF(P[Idx[J]].Z); WF(-P[Idx[J]].Y); End;
     Inc(VN,3);
    End;
   End;
   2:If Code=SelCode Then Begin
    If PartSkip>0 Then Dec(PartSkip)
    Else If PartLeft>0 Then Begin
     Dec(PartLeft);
     W16(VN); W16(VN+1); W16(VN+2); W16(7);
     Inc(VN,3);
    End;
   End;
  End;
 End;
Begin
 Tri(0,1,2);
 If N=4 Then Tri(0,2,3);
End;

Procedure Export3DSCmd;
Var Nm:String; Main,Md,M3,Ob,Tr1,Vl,Fl,Mg,Ma,Sub:LongInt; C:PAgg; R,G,B,Fin:Byte; Tr:Boolean; Parts,PI,T0,Cnt,K:LongInt;
 PName:String; Z:Byte;
Begin
 If Not ExportFile('3D Studio','.3DS',Nm)Then Exit;
 FreeAgg;
 GeoWalk(PovColors);
 Pass3:=0;
 GeoWalk(TriFace);
 {$I-}
 Assign(DF,Nm); Rewrite(DF,1);
 
 If IOResult<>0 Then Begin FreeAgg; AskBox('3DS','Impossible de cr\eer le fichier.',0); Exit; End;
 Main:=BeginChunk($4D4D);
 Sub:=BeginChunk($0002); W32(3); EndChunk(Sub);
 M3:=BeginChunk($3D3D);
 Sub:=BeginChunk($3D3E); W32(3); EndChunk(Sub);
 C:=Agg;
 While C<>Nil Do Begin
  ColInfo(C^.C,R,G,B,Tr,Fin);
  Ma:=BeginChunk($AFFF);
  Sub:=BeginChunk($A000); WriteAsciiz('M'+IntStr(C^.C)); EndChunk(Sub);
  Sub:=BeginChunk($A020);
  Md:=BeginChunk($0011); Z:=R; BlockWrite(DF,Z,1); Z:=G; BlockWrite(DF,Z,1); Z:=B; BlockWrite(DF,Z,1); EndChunk(Md);
  EndChunk(Sub);
  If Tr Then Begin
   Sub:=BeginChunk($A050); Md:=BeginChunk($0030); W16(50); EndChunk(Md); EndChunk(Sub);
  End;
  EndChunk(Ma);
  C:=C^.Next;
 End;
 C:=Agg;
 While C<>Nil Do Begin
  Parts:=(C^.Q+21844) Div 21845;
  For PI:=0 To Parts-1 Do Begin
   T0:=PI*21845;
   Cnt:=C^.Q-T0; If Cnt>21845 Then Cnt:=21845;
   PName:='O'+IntStr(C^.C)+'_'+IntStr(PI);
   Ob:=BeginChunk($4000);
   WriteAsciiz(PName);
   Tr1:=BeginChunk($4100);
   Vl:=BeginChunk($4110);
   W16(Cnt*3);
   SelCode:=C^.C; PartSkip:=T0; PartLeft:=Cnt; VN:=0; Pass3:=1;
   GeoWalk(TriFace);
   EndChunk(Vl);
   Fl:=BeginChunk($4120);
   W16(Cnt);
   SelCode:=C^.C; PartSkip:=T0; PartLeft:=Cnt; VN:=0; Pass3:=2;
   GeoWalk(TriFace);
   Mg:=BeginChunk($4130);
   WriteAsciiz('M'+IntStr(C^.C));
   W16(Cnt);
   For K:=0 To Cnt-1 Do W16(K);
   EndChunk(Mg);
   EndChunk(Fl);
   EndChunk(Tr1);
   EndChunk(Ob);
  End;
  C:=C^.Next;
 End;
 EndChunk(M3);
 EndChunk(Main);
 Close(DF);
 FreeAgg;
 SetMsg('3DS enregistr\e : '+BaseOf(Nm));
End;

{ ====================================================================== }
{ BrickLink XML, instructions HTML, liste des pieces                     }
{ ====================================================================== }

Function BLColor(Code:LongInt):Integer;
Begin
 Case Code Of
  0:BLColor:=11; 1:BLColor:=7; 2:BLColor:=6; 3:BLColor:=39; 4:BLColor:=5; 5:BLColor:=47;
  6:BLColor:=8; 7:BLColor:=9; 8:BLColor:=10; 9:BLColor:=62; 10:BLColor:=36; 11:BLColor:=40;
  12:BLColor:=26; 13:BLColor:=23; 14:BLColor:=3; 15:BLColor:=1; 19:BLColor:=2; 25:BLColor:=4;
  26:BLColor:=71; 27:BLColor:=34; 28:BLColor:=69; 33:BLColor:=14; 34:BLColor:=20; 36:BLColor:=17;
  43:BLColor:=15; 46:BLColor:=19; 47:BLColor:=12; 70:BLColor:=88; 71:BLColor:=86; 72:BLColor:=85;
  84:BLColor:=150; 272:BLColor:=63; 288:BLColor:=80; 320:BLColor:=59; 484:BLColor:=68;
 Else BLColor:=0;
 End;
End;

Function BLToLDraw(Col:Integer):LongInt;
Var C:LongInt;
Begin
 For C:=0 To 484 Do If BLColor(C)=Col Then Begin BLToLDraw:=C; Exit; End;
 BLToLDraw:=7;
End;

Function ItemId(Const Nm:String):String;
Var S:String; I:Integer;
Begin
 S:=UpStr(BaseOf(Nm));
 I:=Pos('.',S);
 If I>0 Then S:=Copy(S,1,I-1);
 ItemId:=S;
End;

Procedure ExportBLCmd;
Var Nm:String; F:Text; A:PAgg;
Begin
 If Not ExportFile('BrickLink','.XML',Nm)Then Exit;
 FreeAgg;
 AggModel(0,1,0);
 {$I-}
 Assign(F,Nm); Rewrite(F);
 
 If IOResult<>0 Then Begin FreeAgg; Exit; End;
 WriteLn(F,'<INVENTORY>');
 A:=Agg;
 While A<>Nil Do Begin
  WriteLn(F,' <ITEM>');
  WriteLn(F,'  <ITEMTYPE>P</ITEMTYPE>');
  WriteLn(F,'  <ITEMID>',ItemId(A^.N),'</ITEMID>');
  WriteLn(F,'  <COLOR>',BLColor(A^.C),'</COLOR>');
  WriteLn(F,'  <MINQTY>',A^.Q,'</MINQTY>');
  WriteLn(F,' </ITEM>');
  A:=A^.Next;
 End;
 WriteLn(F,'</INVENTORY>');
 Close(F);
 FreeAgg;
 SetMsg('BrickLink : '+BaseOf(Nm));
End;

{ Valeur entre <TAG> et </TAG> dans la ligne }
Function XmlTag(Const L,Tg:String):String;
Var A,B:Integer;
Begin
 A:=Pos('<'+Tg+'>',L); B:=Pos('</'+Tg+'>',L);
 If(A>0)And(B>A)Then XmlTag:=Copy(L,A+Length(Tg)+2,B-A-Length(Tg)-2) Else XmlTag:='';
End;

{ Importe une liste BrickLink : les pieces sont rangees en grille sur le sol }
Procedure ImportBLCmd;
Var Nm,L,Id,CS,QS:String; F:Text; Mt:TMat; N,Q,Col,Err,I,X,Z,Row:Integer; Pr:PPart; Mn,Mx:TVec; W:Real; Cnt:Integer; Cx,Cz,Rw:Real;
Begin
 Nm:='';
 If Not FileDialog(0,Nm)Then Exit;
 {$I-}
 Assign(F,Nm); Reset(F);
 
 If IOResult<>0 Then Begin AskBox('BrickLink','Impossible de lire le fichier.',0); Exit; End;
 PushUndo;
 MatIdent(Mt);
 Id:=''; CS:=''; QS:='';
 Cx:=0; Cz:=0; Rw:=0; Cnt:=0;
 While Not Eof(F) Do Begin
  {$I-}ReadLn(F,L);
  If IOResult<>0 Then L:='';
  If XmlTag(L,'ITEMID')<>'' Then Id:=XmlTag(L,'ITEMID');
  If XmlTag(L,'COLOR')<>'' Then CS:=XmlTag(L,'COLOR');
  If XmlTag(L,'MINQTY')<>'' Then QS:=XmlTag(L,'MINQTY');
  If Pos('</ITEM>',L)>0 Then Begin
   Val(QS,Q,Err); If(Err<>0)Or(Q<1)Then Q:=1;
   Val(CS,Col,Err); If Err<>0 Then Col:=0;
   If Q>50 Then Q:=50;
   Pr:=GetPart(LoStr(Id)+'.dat',0);
   If Pr<>Nil Then Begin
    CalcBBox(Pr);
    W:=Pr^.BMax.X-Pr^.BMin.X+20;
    For I:=1 To Q Do Begin
     If Cx+W>800 Then Begin Cx:=0; Cz:=Cz+Rw+20; Rw:=0; End;
     Mt.T.X:=Cx+W/2; Mt.T.Z:=Cz+(Pr^.BMax.Z-Pr^.BMin.Z)/2; Mt.T.Y:=-Pr^.BMax.Y;
     Mt.T.X:=Round(Mt.T.X/10)*10; Mt.T.Z:=Round(Mt.T.Z/10)*10;
     AddPiece(CurModel,LoStr(Id)+'.dat',BLToLDraw(Col),Mt,Models[CurModel].CurStep);
     Cx:=Cx+W;
     If Pr^.BMax.Z-Pr^.BMin.Z>Rw Then Rw:=Pr^.BMax.Z-Pr^.BMin.Z;
     Inc(Cnt);
    End;
   End;
   Id:=''; CS:=''; QS:='';
  End;
 End;
 Close(F);
 FitAllViews;
 Touch;
 SetMsg(IntStr(Cnt)+Fx(' pi\gces import\ees'));
End;

Procedure FreeAggList(Var L:PAgg);
Var A,N:PAgg;
Begin
 A:=L;
 While A<>Nil Do Begin N:=A^.Next; Dispose(A); A:=N; End;
 L:=Nil;
End;

{ Pieces d'une etape (modele principal, sous-modeles developpes) }
Procedure AggStep(M,Step,Depth:Integer);
Var Q:PPiece; S:Integer;
Begin
 If Depth>8 Then Exit;
 Q:=Models[M].First;
 While Q<>Nil Do Begin
  If(Depth>0)Or(Q^.Step=Step)Then Begin
   S:=PieceSub(Q);
   If S>=0 Then AggStep(S,Step,Depth+1) Else AggAdd(Q^.Name,Q^.Col,1);
  End;
  Q:=Q^.Next;
 End;
End;

Function Hex2(V:Integer):String;
Const H:String='0123456789ABCDEF';
Begin
 Hex2:=H[(V Shr 4)+1]+H[(V And 15)+1];
End;

Procedure ExportHTMLCmd;
Var
 Nm,Dir,Base,ImgName:String; F:Text; S,MS,Save,I:Integer; V:TView; Img:TImg; A:PAgg; R,G,B,Fin:Byte; Tr:Boolean; Total:LongInt;
Begin
 If Not ExportFile('Instructions','.HTM',Nm)Then Exit;
 Dir:=DirOf(Nm); Base:=BaseOf(ForceExt(Nm,''));
 {$I-}
 Assign(F,Nm); Rewrite(F);
 
 If IOResult<>0 Then Begin AskBox('Instructions','Impossible de cr\eer le fichier.',0); Exit; End;
 MS:=MaxStep(0);
 Save:=Models[0].CurStep;
 If CurModel<>0 Then Begin AskBox('Instructions','Utiliser le mod\gle principal.',0); Close(F); Exit; End;
 WriteLn(F,'<!DOCTYPE html><html><head><meta charset="utf-8"><title>',BaseOf(DocFile),'</title>');
 WriteLn(F,'<style>body{font-family:sans-serif;margin:20px}div.st{border:1px solid #888;margin:12px 0;padding:8px;display:flex;gap:16px}');
 WriteLn(F,'td{padding:2px 8px}.sw{display:inline-block;width:14px;height:14px;border:1px solid #444}</style></head><body>');
 WriteLn(F,'<h1>',BaseOf(DocFile),'</h1><p>',MS,' etapes</p>');
 V:=Views[0];
 Models[0].CurStep:=MS;
 V.X1:=0; V.Y1:=0; V.X2:=639; V.Y2:=479;
 ZoomFit(V);
 For S:=1 To MS Do Begin
  Models[0].CurStep:=S;
  SetMsg('\Etape '+IntStr(S)+' / '+IntStr(MS));
  DrawStatus; FlushScreen;
  ImgName:=Base+'_'+IntStr(S)+'.PNG';
  If RenderToImg(V,640,480,2,True,True,Img)Then Begin
   WritePNG(Dir+ImgName,Img);
   ImgFree(Img);
  End;
  WriteLn(F,'<div class="st"><div><h2>Etape ',S,'</h2><img src="',ImgName,'" width="480"></div><div><table>');
  FreeAgg;
  AggStep(0,S,0);
  A:=Agg;
  While A<>Nil Do Begin
   ColInfo(A^.C,R,G,B,Tr,Fin);
   WriteLn(F,'<tr><td>',A^.Q,' x</td><td><span class="sw" style="background:#',Hex2(R),Hex2(G),Hex2(B),'"></span></td><td>',
    Plain(ColNameOf(A^.C)),'</td><td>',UpStr(ItemId(A^.N)),'</td><td>',Plain(Compact(PartDescByName(A^.N))),'</td></tr>');
   A:=A^.Next;
  End;
  FreeAgg;
  WriteLn(F,'</table></div></div>');
 End;
 Models[0].CurStep:=Save;
 FreeAgg;
 AggModel(0,1,0);
 WriteLn(F,'<h2>Liste complete des pieces</h2><table>');
 Total:=0;
 A:=Agg;
 While A<>Nil Do Begin
  WriteLn(F,'<tr><td>',A^.Q,' x</td><td>',Plain(ColNameOf(A^.C)),'</td><td>',UpStr(ItemId(A^.N)),'</td><td>',Plain(Compact(PartDescByName(A^.N))),'</td></tr>');
  Inc(Total,A^.Q);
  A:=A^.Next;
 End;
 WriteLn(F,'</table><p>Total : ',Total,' pieces</p></body></html>');
 FreeAgg;
 Close(F);
 SetMsg('Instructions : '+BaseOf(Nm));
 NeedViews:=True;
End;

{ Dialogue : pieces utilisees (quantite, couleur, piece, description) }
{ ====================================================================== }
{ Cameras et animation                                                    }
{ ====================================================================== }

Procedure CamNewCmd;
Var S:String; C,T:PCamera; V:TView;
Begin
 S:='Camera '+IntStr(1);
 T:=CamHead; While T<>Nil Do Begin S:='Camera '+IntStr(Length(S)+Ord(S[Length(S)])-48+1); T:=T^.Next; End;
 If Not InputBox('Cam\era','Nom de la cam\era :',S,28)Then Exit;
 If TrimStr(S)='' Then Exit;
 V:=Views[ActiveView];
 New(C);
 C^.Name:=Copy(TrimStr(S),1,30); C^.Persp:=V.Persp; C^.Yaw:=V.Yaw; C^.Pitch:=V.Pitch;
 C^.Dist:=V.Dist; C^.Zoom:=V.Zoom; C^.Fov:=V.Fov; C^.Tgt:=V.Tgt; C^.Next:=Nil;
 If CamHead=Nil Then CamHead:=C Else Begin T:=CamHead; While T^.Next<>Nil Do T:=T^.Next; T^.Next:=C; End;
 Modified:=True;
 SetMsg('Cam\era enregistr\ee');
End;

Function PickCamera(Const Title:String):PCamera;
Var C:PCamera; N,Sel:Integer;
Begin
 PickCamera:=Nil;
 N:=0; C:=CamHead;
 While(C<>Nil)And(N<MAXMOD)Do Begin ListItems[N]:=C^.Name; Inc(N); C:=C^.Next; End;
 If N=0 Then Exit;
 Sel:=0;
 If Not ListDialog(Title,N,Sel)Then Exit;
 C:=CamHead;
 While(C<>Nil)And(Sel>0)Do Begin C:=C^.Next; Dec(Sel); End;
 PickCamera:=C;
End;

Procedure CamGoCmd;
Var C:PCamera;
Begin
 C:=PickCamera('Aller \a une cam\era');
 If C=Nil Then Exit;
 With Views[ActiveView] Do Begin
  Persp:=C^.Persp; Yaw:=C^.Yaw; Pitch:=C^.Pitch; Dist:=C^.Dist; Zoom:=C^.Zoom; Fov:=C^.Fov; Tgt:=C^.Tgt;
  Name:=Copy(C^.Name,1,12);
 End;
 NeedViews:=True;
End;

Procedure CamDelCmd;
Var C,P:PCamera;
Begin
 C:=PickCamera('Supprimer une cam\era');
 If C=Nil Then Exit;
 If C=CamHead Then CamHead:=C^.Next
 Else Begin P:=CamHead; While P^.Next<>C Do P:=P^.Next; P^.Next:=C^.Next; End;
 Dispose(C);
 Modified:=True;
End;

Procedure FovCmd;
Var S:String; V:Real; Err:Integer;
Begin
 S:=FmtNum(Views[ActiveView].Fov);
 If Not InputBox('Champ de vision','Angle (5 \a 120 degr\es) :',S,6)Then Exit;
 Val(S,V,Err);
 If(Err<>0)Or(V<5)Or(V>120)Then Exit;
 Views[ActiveView].Fov:=V;
 NeedViews:=True;
End;

Procedure KeyAddCmd;
Var S:String; K,P,T:PKey; Tm,Err:Integer; V:TView; Last:Integer;
Begin
 Last:=0; T:=KeyHead;
 While T<>Nil Do Begin If T^.Time>=Last Then Last:=T^.Time+30; T:=T^.Next; End;
 S:=IntStr(Last);
 If Not InputBox('Image cl\e','Num\ero d''image (25 images = 1 s) :',S,6)Then Exit;
 Val(S,Tm,Err);
 If(Err<>0)Or(Tm<0)Or(Tm>5000)Then Exit;
 V:=Views[ActiveView];
 { remplace une image cle existante au meme temps }
 K:=KeyHead;
 While(K<>Nil)And(K^.Time<>Tm)Do K:=K^.Next;
 If K=Nil Then Begin
  New(K); K^.Next:=Nil;
  If(KeyHead=Nil)Or(Tm<KeyHead^.Time)Then Begin K^.Next:=KeyHead; KeyHead:=K; End
  Else Begin
   P:=KeyHead;
   While(P^.Next<>Nil)And(P^.Next^.Time<Tm)Do P:=P^.Next;
   K^.Next:=P^.Next; P^.Next:=K;
  End;
 End;
 K^.Time:=Tm; K^.Persp:=V.Persp; K^.Yaw:=V.Yaw; K^.Pitch:=V.Pitch; K^.Dist:=V.Dist;
 K^.Zoom:=V.Zoom; K^.Fov:=V.Fov; K^.Tgt:=V.Tgt; K^.Step:=Models[CurModel].CurStep;
 Modified:=True;
 SetMsg('Image cl\e '+IntStr(Tm)+' enregistr\ee');
End;

Procedure KeyDelCmd;
Var K,N:PKey;
Begin
 If AskBox('Animation','Supprimer toutes les images cl\es ?',1)<>1 Then Exit;
 K:=KeyHead;
 While K<>Nil Do Begin N:=K^.Next; Dispose(K); K:=N; End;
 KeyHead:=Nil;
 Modified:=True;
End;

Function AnimLast:Integer;
Var K:PKey;
Begin
 K:=KeyHead;
 If K=Nil Then Begin AnimLast:=0; Exit; End;
 While K^.Next<>Nil Do K:=K^.Next;
 AnimLast:=K^.Time;
End;

{ Etat interpole de la camera au temps T }
Procedure AnimAt(T:Integer;Var V:TView;Var Step:Integer);
Var K,A,B:PKey; F,D:Real;
Begin
 A:=Nil; B:=Nil; K:=KeyHead;
 While K<>Nil Do Begin
  If K^.Time<=T Then A:=K;
  If(K^.Time>=T)And(B=Nil)Then B:=K;
  K:=K^.Next;
 End;
 If A=Nil Then A:=B;
 If B=Nil Then B:=A;
 If A=Nil Then Exit;
 If B^.Time=A^.Time Then F:=0 Else F:=(T-A^.Time)/(B^.Time-A^.Time);
 V.Persp:=A^.Persp;
 D:=B^.Yaw-A^.Yaw;
 While D>180 Do D:=D-360;
 While D<-180 Do D:=D+360;
 V.Yaw:=A^.Yaw+D*F;
 V.Pitch:=A^.Pitch+(B^.Pitch-A^.Pitch)*F;
 V.Dist:=A^.Dist+(B^.Dist-A^.Dist)*F;
 V.Zoom:=A^.Zoom+(B^.Zoom-A^.Zoom)*F;
 V.Fov:=A^.Fov+(B^.Fov-A^.Fov)*F;
 V.Tgt.X:=A^.Tgt.X+(B^.Tgt.X-A^.Tgt.X)*F;
 V.Tgt.Y:=A^.Tgt.Y+(B^.Tgt.Y-A^.Tgt.Y)*F;
 V.Tgt.Z:=A^.Tgt.Z+(B^.Tgt.Z-A^.Tgt.Z)*F;
 Step:=A^.Step;
End;

Procedure KeyPlayCmd;
Var T,Last,Step,SaveStep:Integer; Save:TView; Stop:Boolean;
Begin
 If KeyHead=Nil Then Exit;
 Last:=AnimLast;
 Save:=Views[ActiveView];
 SaveStep:=Models[CurModel].CurStep;
 WaitMouseUp;
 Stop:=False; T:=0;
 While(T<=Last)And Not Stop Do Begin
  AnimAt(T,Views[ActiveView],Step);
  If(Step>=1)Then Models[CurModel].CurStep:=Step;
  MouseOff; DrawViews; MouseOn;
  SetMsg('Image '+IntStr(T)+' / '+IntStr(Last));
  MouseOff; DrawStatus; MouseOn;
  Delay(35);
  PollMouse;
  If KeyPressed Then Begin ReadKey; Stop:=True; End;
  If(MB And 1)<>0 Then Stop:=True;
  If CmdH<>CmdT Then Stop:=True;
  Inc(T);
 End;
 Views[ActiveView]:=Save;
 Models[CurModel].CurStep:=SaveStep;
 WaitMouseUp;
 Touch;
End;

Procedure StepsPlayCmd;
Var S,MS,Save,K:Integer; Stop:Boolean;
Begin
 MS:=MaxStep(CurModel);
 Save:=Models[CurModel].CurStep;
 WaitMouseUp;
 Stop:=False;
 S:=1;
 While(S<=MS)And Not Stop Do Begin
  Models[CurModel].CurStep:=S;
  MouseOff; DrawViews; MouseOn;
  SetMsg('\Etape '+IntStr(S)+' / '+IntStr(MS));
  MouseOff; DrawStatus; MouseOn;
  For K:=1 To 40 Do Begin
   Delay(25);
   PollMouse;
   If KeyPressed Then Begin ReadKey; Stop:=True; End;
   If(MB And 1)<>0 Then Stop:=True;
   If CmdH<>CmdT Then Stop:=True;
   If Stop Then K:=40;
  End;
  Inc(S);
 End;
 Models[CurModel].CurStep:=Save;
 WaitMouseUp;
 Touch;
End;

{ Exporte l'animation : GIF anime ou suite d'images numerotees }
Procedure AnimExportCmd;
Var
 Nm,S,Pre,Ext:String; V:Array[0..3] Of Real; N,W,H,Fps,T,Last,Step,Fr,SaveStep:Integer; F:File; Img:TImg; Vw:TView; Save:TView; First:Boolean; Gif:Boolean;
Begin
 Nm:=BaseOf(DocFile);
 If Not FileDialog(2,Nm)Then Exit;
 Ext:=ExtOf(Nm);
 If Ext='' Then Begin Nm:=Nm+'.GIF'; Ext:='.GIF'; End;
 Gif:=Ext='.GIF';
 S:='320 240 12';
 If Not InputBox('Animation','Largeur hauteur images/seconde :',S,24)Then Exit;
 N:=ParseNums(S,V,3);
 If N<3 Then Exit;
 W:=Round(V[0]); H:=Round(V[1]); Fps:=Round(V[2]);
 If(W<16)Or(H<16)Or(W>1000)Or(H>1000)Or(Fps<1)Or(Fps>50)Then Exit;
 If FullRedraw Then Begin RedrawAll; FullRedraw:=False; End;
 Save:=Views[ActiveView]; SaveStep:=Models[CurModel].CurStep;
 If KeyHead<>Nil Then Last:=AnimLast Else Last:=MaxStep(CurModel)*Fps-1;
 If Last>600 Then Last:=600;
 If Gif Then Begin
  {$I-}
  Assign(F,Nm); Rewrite(F,1);
  
  If IOResult<>0 Then Exit;
 End;
 First:=True; Fr:=0;
 Pre:=Copy(Nm,1,Length(Nm)-Length(Ext));
 For T:=0 To Last Do Begin
  Vw:=Save;
  If KeyHead<>Nil Then Begin
   AnimAt(T,Vw,Step);
   If Step>=1 Then Models[CurModel].CurStep:=Step;
  End
   Else Models[CurModel].CurStep:=1+T Div Fps;
  SetMsg('Image '+IntStr(T+1)+' / '+IntStr(Last+1));
  DrawStatus; FlushScreen;
  If RenderToImg(Vw,W,H,1,True,True,Img)Then Begin
   If Gif Then Begin
    GifFrame(F,Img,100 Div Fps,First,True); First:=False;
   End
    Else Begin
     Inc(Fr);
     S:=IntStr(10000+Fr);
     WriteImage(Pre+Copy(S,2,4)+Ext,Img);
    End;
   ImgFree(Img);
  End;
 End;
 If Gif Then Begin GifEnd(F); Close(F); End;
 Views[ActiveView]:=Save;
 Models[CurModel].CurStep:=SaveStep;
 SetMsg('Animation enregistr\ee');
 Touch;
End;

{ ====================================================================== }
{ Preferences (CADBLOC.INI), raccourcis (CADBLOC.KEY), sauvegarde auto,  }
{ documents multiples                                                     }
{ ====================================================================== }

Procedure FreeLang;
Var P,N:PLng;
Begin
 P:=LngHead;
 While P<>Nil Do Begin N:=P^.Next; Dispose(P); P:=N; End;
 LngHead:=Nil;
End;

{ Charge le dictionnaire francais -> anglais, trie par longueur de cle decroissante }
Procedure LoadLang;
Var F:Text; L,Pth:String; P,I:Integer; E,T,Q:PLng;
Begin
 FreeLang;
 If Lang<>1 Then Exit;
 Pth:=LibDir+'EN.LNG';
 If Not FileOK(Pth)Then Pth:=BaseDir+'EN.LNG';
 {$I-}
 Assign(F,Pth); Reset(F);
 
 If IOResult<>0 Then Exit;
 While Not Eof(F) Do Begin
  {$I-}ReadLn(F,L);
  If IOResult<>0 Then L:='';
  While(Length(L)>0)And((L[Length(L)]=#13)Or(L[Length(L)]=#10))Do Delete(L,Length(L),1);
  P:=Pos('~~',L);
  If P>1 Then Begin
   New(E); E^.K:=Copy(L,1,P-1); E^.V:=Copy(L,P+2,100); E^.Next:=Nil;
   If(LngHead=Nil)Or(Length(E^.K)>Length(LngHead^.K))Then Begin E^.Next:=LngHead; LngHead:=E; End
   Else Begin
    Q:=LngHead;
    While(Q^.Next<>Nil)And(Length(Q^.Next^.K)>=Length(E^.K))Do Q:=Q^.Next;
    E^.Next:=Q^.Next; Q^.Next:=E;
   End;
  End;
 End;
 Close(F);
End;

Function BgCol:Integer;
Begin
 Case BgIdx Of 1:BgCol:=7; 2:BgCol:=8; 3:BgCol:=0; Else BgCol:=15; End;
End;

Procedure SavePrefs;
Var F:Text;
Begin
 {$I-}
 Assign(F,BaseDir+'CADBLOC.INI'); Rewrite(F);
 
 If IOResult<>0 Then Exit;
 WriteLn(F,'Grid=',Ord(GridOn));
 WriteLn(F,'Edges=',Ord(EdgesOn));
 WriteLn(F,'Studs=',StudMode);
 WriteLn(F,'Background=',BgIdx);
 WriteLn(F,'Thumbs=',Ord(ListThumbs));
 WriteLn(F,'AutoSave=',AutoMin);
 WriteLn(F,'Language=',Lang);
 WriteLn(F,'Library=',PrefLib);
 Close(F);
End;

Procedure LoadPrefs;
Var F:Text; L,K,V:String; P,N,C:Integer;
Begin
 {$I-}
 Assign(F,BaseDir+'CADBLOC.INI'); Reset(F);
 
 If IOResult<>0 Then Exit;
 While Not Eof(F) Do Begin
  {$I-}ReadLn(F,L);
  If IOResult<>0 Then L:='';
  P:=Pos('=',L);
  If P>1 Then Begin
   K:=UpStr(TrimStr(Copy(L,1,P-1))); V:=TrimStr(Copy(L,P+1,255));
   Val(V,N,C);
   If K='GRID' Then GridOn:=N<>0
   Else If K='EDGES' Then EdgesOn:=N<>0
   Else If K='STUDS' Then StudMode:=N Mod 4
   Else If K='BACKGROUND' Then BgIdx:=N Mod 4
   Else If K='THUMBS' Then ListThumbs:=N<>0
   Else If K='AUTOSAVE' Then AutoMin:=N
   Else If K='LANGUAGE' Then Lang:=N Mod 2
   Else If K='LIBRARY' Then PrefLib:=V;
  End;
 End;
 Close(F);
End;

Procedure SaveKeys;
Var F:Text; B:PBind;
Begin
 {$I-}
 Assign(F,BaseDir+'CADBLOC.KEY'); Rewrite(F);
 
 If IOResult<>0 Then Exit;
 B:=BindHead;
 While B<>Nil Do Begin WriteLn(F,B^.Key,'=',B^.Cmd); B:=B^.Next; End;
 Close(F);
End;

Procedure LoadKeys;
Var F:Text; L:String; P,K,C,E1,E2:Integer;
Begin
 {$I-}
 Assign(F,BaseDir+'CADBLOC.KEY'); Reset(F);
 
 If IOResult<>0 Then Exit;
 BindClear;
 While Not Eof(F) Do Begin
  {$I-}ReadLn(F,L);
  If IOResult<>0 Then L:='';
  P:=Pos('=',L);
  If P>1 Then Begin
   Val(Copy(L,1,P-1),K,E1); Val(TrimStr(Copy(L,P+1,20)),C,E2);
   If(E1=0)And(E2=0)And(C<>0)Then BindAdd(K,C);
  End;
 End;
 Close(F);
End;

{ ---------------------------- Preferences --------------------------------- }

Var
 PrefChkV:Array[0..2] Of Boolean;
 PrefSelV:Array[0..2] Of LongInt;
 PrefLibV:String;

Procedure PrefsDialog;
Var W,H,Au:LongInt;
Begin
 If TestMode Then Exit;
 DlgBegin;
 W:=470; H:=300;
 Case AutoMin Of 0:Au:=0; 1:Au:=1; 2:Au:=2; 5:Au:=3; Else Au:=4; End;
 DlgText(14,92,Fx('D\etail des tenons :'),CLR_BLACK);
 DlgText(14,124,'Couleur de fond :',CLR_BLACK);
 DlgText(14,156,'Sauvegarde automatique :',CLR_BLACK);
 DlgText(14,190,Fx('Biblioth\gque LDraw (dossier racine, vide = d\efaut) :'),CLR_BLACK);
 If DlgFrame(DK_PREFS,'Pr\ef\erences',W,H)=0 Then Exit;
 DlgChk[0]:=MkChk(DlgCl,'Afficher la grille',14,H-34,W-28,120,GridOn);
 DlgChk[1]:=MkChk(DlgCl,Fx('Afficher les ar\etes'),14,H-56,W-28,121,EdgesOn);
 DlgChk[2]:=MkChk(DlgCl,Fx('Miniatures dans la liste des pi\gces'),14,H-78,W-28,122,ListThumbs);
 DlgChk[3]:=MkCombo(DlgCl,230,H-110,W-244,123,Fx('Automatique|Complets|Simplifi\es|Masqu\es'),StudMode);
 DlgChk[4]:=MkCombo(DlgCl,230,H-142,W-244,124,Fx('Blanc|Gris clair|Gris fonc\e|Noir'),BgIdx);
 DlgChk[5]:=MkCombo(DlgCl,230,H-174,W-244,125,'Aucune|1 min|2 min|5 min|10 min',Au);
 DlgEf:=MkEf(DlgCl,14,H-232,W-28,ID_DLGEDIT,60,PrefLib);
 Dummy:=MkBtn(DlgCl,'OK',14,8,96,ID_OK,True);
 Dummy:=MkBtn(DlgCl,'Annuler',118,8,96,ID_CANCEL,False);
 DlgRun(DlgChk[0]);
 If DlgOk=0 Then Exit;
 GridOn:=PrefChkV[0]; EdgesOn:=PrefChkV[1]; ListThumbs:=PrefChkV[2];
 StudMode:=PrefSelV[0]; BgIdx:=PrefSelV[1];
 Case PrefSelV[2] Of 0:AutoMin:=0; 1:AutoMin:=1; 2:AutoMin:=2; 3:AutoMin:=5; Else AutoMin:=10; End;
 PrefLib:=PrefLibV;
 SavePrefs;
 FlushThumbs;
 FullRedraw:=True;
End;

{ ---------------------------- Raccourcis ---------------------------------- }

Function CmdRow(N:Integer;Var Cmd:Integer;Var Cap:String):Boolean;
Var M,I:Integer;
Begin
 CmdRow:=False;
 For M:=0 To MENU_COUNT-1 Do
  For I:=0 To Menus[M].ItemCount-1 Do
   If Menus[M].Items[I].Cmd<>0 Then Begin
    If N=0 Then Begin
     Cmd:=Menus[M].Items[I].Cmd;
     Cap:=Copy(Menus[M].Title+' > '+Menus[M].Items[I].Caption,1,40);
     CmdRow:=True;
     Exit;
    End;
    Dec(N);
   End;
End;

Function CmdCount:Integer;
Var M,I,N:Integer;
Begin
 N:=0;
 For M:=0 To MENU_COUNT-1 Do
  For I:=0 To Menus[M].ItemCount-1 Do If Menus[M].Items[I].Cmd<>0 Then Inc(N);
 CmdCount:=N;
End;

Procedure KeysFill(Sel:LongInt);
Var N,R:Integer; Cmd:Integer; Cap:String;
Begin
 Dummy:=WinSendMsg(DlgLb,LM_DELETEALL,0,0);
 N:=CmdCount;
 For R:=0 To N-1 Do
  If CmdRow(R,Cmd,Cap)Then LbAdd(DlgLb,PadR(Cap,42)+KeyName(BindKeyOf(Cmd)));
 If Sel>=N Then Sel:=N-1;
 If Sel<0 Then Sel:=0;
 Dummy:=WinSendMsg(DlgLb,LM_SELECTITEM,Sel,1);
 Dummy:=WinSendMsg(DlgLb,LM_SETTOPINDEX,GMaxL(0,Sel-8),0);
End;

Procedure KeysMsg(Const S:String);
Begin
 DlgT[0]:=S;
 If DlgCl<>0 Then Dummy:=WinInvalidateRect(DlgCl,0,0);
End;

Procedure KeysDialog;
Var W,H:LongInt;
Begin
 If TestMode Then Exit;
 DlgBegin;
 W:=560; H:=380;
 DlgText(12,8,Fx('Choisir une commande puis D\efinir la touche (ou Entr\ee).'),CLR_DARKBLUE);
 If DlgFrame(DK_KEYS,'Raccourcis clavier',W,H)=0 Then Exit;
 DlgLb:=MkCtl(DlgCl,WC_LISTBOX,'',WS_TABSTOP Or WS_GROUP,12,44,W-24,H-76,ID_DLGLIST);
 KeysFill(0);
 Dummy:=MkBtn(DlgCl,Fx('D\efinir la touche'),12,8,150,ID_KSET,False);
 Dummy:=MkBtn(DlgCl,'Retirer',170,8,96,ID_KDEL,False);
 Dummy:=MkBtn(DlgCl,Fx('Par d\efaut'),274,8,110,ID_KDEF,False);
 Dummy:=MkBtn(DlgCl,'Fermer',W-108,8,96,ID_OK,True);
 DlgRun(DlgLb);
 UpdateShortcuts;
 BuildPmMenu;
End;

{ ---------------------------- Pieces utilisees ---------------------------- }

Procedure PartsUsedDialog;
Var W,H,N:LongInt; P:PAgg;
Begin
 If TestMode Then Exit;
 FreeAgg;
 AggModel(0,1,0);
 N:=AggN;
 DlgBegin;
 W:=620; H:=380;
 DlgText(12,8,PadR('Qt'#130,6)+PadR('Couleur',22)+PadR(Fx('Pi\gce'),12)+'Description',CLR_DARKBLUE);
 If DlgFrame(DK_USED,'Pi\gces utilis\ees',W,H)=0 Then Begin FreeAgg; Exit; End;
 DlgLb:=MkCtl(DlgCl,WC_LISTBOX,'',WS_TABSTOP Or WS_GROUP,12,44,W-24,H-76,ID_DLGLIST);
 P:=Agg;
 While P<>Nil Do Begin
  LbAdd(DlgLb,PadR(IntStr(P^.Q),6)+PadR(Copy(ColNameOf(P^.C),1,20),22)+PadR(Copy(UpStr(ItemId(P^.N)),1,10),12)+
        Copy(Compact(PartDescByName(P^.N)),1,32));
  P:=P^.Next;
 End;
 DlgText(12,H-28,IntStr(N)+Fx(' lignes, ')+IntStr(Models[CurModel].Count)+Fx(' pi\gces dans le mod\gle'),CLR_BLACK);
 Dummy:=MkBtn(DlgCl,'Fermer',W-108,8,96,ID_OK,True);
 DlgRun(DlgLb);
 FreeAgg;
End;

{ ---------------------------- Actions des boites --------------------------- }

Procedure DlgFinish(Ok:Boolean);
Var I:Integer;
Begin
 If Ok Then Begin
  Case DlgKind Of
   DK_INPUT:InpRes:=WinText(DlgEf);
   DK_LIST:ListRes:=LbSel(DlgLb);
   DK_FILE:Begin
    DlgCommand(ID_OK);
    Exit;
   End;
   DK_PREFS:Begin
    For I:=0 To 2 Do PrefChkV[I]:=WinSendMsg(DlgChk[I],BM_QUERYCHECK,0,0)<>0;
    For I:=0 To 2 Do PrefSelV[I]:=GMaxL(0,LbSel(DlgChk[3+I]));
    PrefLibV:=CtlText(DlgEf);
   End;
  End;
  DlgOk:=1;
 End;
 DlgDone:=1;
End;

Procedure DlgListEnter;
Begin
 Case DlgKind Of
  DK_LIST:DlgFinish(True);
  DK_FILE:DlgCommand(ID_OK);
  DK_KEYS:DlgCommand(ID_KSET);
 End;
End;

Procedure DlgKeyCapture(K:LongInt);
Var Cmd,Sel:Integer; Cap:String;
Begin
 DlgCapture:=False;
 Sel:=LbSel(DlgLb);
 If(K<>27)And CmdRow(Sel,Cmd,Cap)Then Begin
  BindSet(K,Cmd);
  UpdateShortcuts;
  SaveKeys;
 End;
 KeysMsg(Fx('Choisir une commande puis D\efinir la touche (ou Entr\ee).'));
 KeysFill(Sel);
 Dummy:=WinSetFocus(HWND_DESKTOP,DlgLb);
End;

Procedure DlgCommand(Id:LongInt);
Var I,Sel:LongInt; Cmd:Integer; Cap:String;
Begin
 Case DlgKind Of
  DK_FILE:
   If Id=ID_OK Then Begin
    If CtlText(DlgEf)<>'' Then Begin
     If FbChoose(CtlText(DlgEf))Then Begin DlgOk:=1; DlgDone:=1; End
     Else If(FbMode=0)Or(Pos('*',CtlText(DlgEf))>0)Then Dummy:=WinSetWindowText(DlgEf,OsZ(''));
    End
     Else Begin
      I:=LbSel(DlgLb);
      If(I>=0)And(I<FbN)Then
       If FbChoose(FbItem[I])Then Begin DlgOk:=1; DlgDone:=1; End;
     End;
   End
    Else If Id=-1 Then Begin
     I:=LbSel(DlgLb);
     If(I>=0)And(I<FbN)And(FbItem[I][1]<>'[')Then Dummy:=WinSetWindowText(DlgEf,OsZ(FbItem[I]));
    End
    Else If Id=-2 Then Begin
     I:=LbSel(DlgCb);
     If(I>=0)And(I<FbNTyp)And(I<>FbTyp)Then Begin FbTyp:=I; FbFill; End;
    End;
  DK_KEYS:
   Case Id Of
    ID_KSET:Begin
     DlgCapture:=True;
     KeysMsg(Fx('Appuyer sur la nouvelle touche (Echap = annuler)...'));
     Dummy:=WinSetFocus(HWND_DESKTOP,DlgCl);
    End;
    ID_KDEL:Begin
     Sel:=LbSel(DlgLb);
     If CmdRow(Sel,Cmd,Cap)Then Begin
      I:=BindKeyOf(Cmd);
      If I>=0 Then BindSet(I,0);
      UpdateShortcuts; SaveKeys; KeysFill(Sel);
     End;
    End;
    ID_KDEF:Begin
     Sel:=LbSel(DlgLb);
     InitKeys; UpdateShortcuts; SaveKeys; KeysFill(Sel);
    End;
   End;
 End;
End;

{ ---------------------------- Sauvegarde automatique ---------------------- }

Function AutoName:String;
Begin
 AutoName:=BaseDir+'CADBLOC.AUT';
End;

Procedure AutoSaveTick;
Var Now,D:LongInt;
Begin
 If(AutoMin<=0)Or Not Modified Then Exit;
 Now:=Ticks;
 D:=Now-LastAuto;
 If D<0 Then D:=D+8640000;
 If D>=LongInt(AutoMin)*6000 Then Begin
  LastAuto:=Now;
  SaveDoc(AutoName);
  SetMsg('Sauvegarde automatique');
 End;
End;

Procedure AutoClear;
Var F:File;
Begin
 {$I-}
 Assign(F,AutoName); Erase(F);
 
 If IOResult<>0 Then ;
End;

{ ---------------------------- Documents multiples ------------------------- }

Type
 PDoc=^TDoc;
 TDoc=Record
  Models:TModelArr;
  ModelCount,CurModel:Integer;
  DocFile:String;
  Modified:Boolean;
  UndoTop,RedoTop:PSnap;
  UndoN,RedoN:Integer;
  GroupHead:PGroup;
  NextGroupId:LongInt;
  CamHead:PCamera;
  KeyHead:PKey;
  Views:TViewArr;
  ViewCount,ActiveView:Integer;
  Next:PDoc;
 End;

Procedure StoreDoc(D:PDoc);
Begin
 D^.Models:=Models; D^.ModelCount:=ModelCount; D^.CurModel:=CurModel;
 D^.DocFile:=DocFile; D^.Modified:=Modified;
 D^.UndoTop:=UndoTop; D^.RedoTop:=RedoTop; D^.UndoN:=UndoN; D^.RedoN:=RedoN;
 D^.GroupHead:=GroupHead; D^.NextGroupId:=NextGroupId; D^.CamHead:=CamHead; D^.KeyHead:=KeyHead;
 D^.Views:=Views; D^.ViewCount:=ViewCount; D^.ActiveView:=ActiveView;
End;

Procedure RestoreDoc(D:PDoc);
Begin
 Models:=D^.Models; ModelCount:=D^.ModelCount; CurModel:=D^.CurModel;
 DocFile:=D^.DocFile; Modified:=D^.Modified;
 UndoTop:=D^.UndoTop; RedoTop:=D^.RedoTop; UndoN:=D^.UndoN; RedoN:=D^.RedoN;
 GroupHead:=D^.GroupHead; NextGroupId:=D^.NextGroupId; CamHead:=D^.CamHead; KeyHead:=D^.KeyHead;
 Views:=D^.Views; ViewCount:=D^.ViewCount; ActiveView:=D^.ActiveView;
 Inc(ModEpoch);
End;

{ Vide les variables globales sans liberer (le document est range dans son enregistrement) }
Procedure DetachGlobals;
Var I:Integer;
Begin
 For I:=0 To MAXMOD-1 Do Begin
  Models[I].First:=Nil; Models[I].Last:=Nil; Models[I].Count:=0; Models[I].Used:=False; Models[I].Name:='';
 End;
 ModelCount:=0; CurModel:=0; UndoTop:=Nil; RedoTop:=Nil; UndoN:=0; RedoN:=0;
 GroupHead:=Nil; NextGroupId:=1; CamHead:=Nil; KeyHead:=Nil;
End;

Function DocCount:Integer;
Var D:PDoc; N:Integer;
Begin
 N:=0; D:=PDoc(DocList);
 While D<>Nil Do Begin Inc(N); D:=D^.Next; End;
 DocCount:=N;
End;

Procedure InitDocs;
Var D:PDoc;
Begin
 New(D); D^.Next:=Nil; DocList:=D; CurDoc:=D;
End;

Procedure SwitchDoc(D:PDoc);
Begin
 If(D=Nil)Or(D=PDoc(CurDoc))Then Exit;
 StoreDoc(PDoc(CurDoc));
 CurDoc:=D;
 RestoreDoc(D);
 ClearSel;
 FitAllViews;
 Touch; NeedTools:=True;
End;

Procedure NewDocWindow;
Var D,T:PDoc;
Begin
 StoreDoc(PDoc(CurDoc));
 New(D); D^.Next:=Nil;
 T:=PDoc(DocList); While T^.Next<>Nil Do T:=T^.Next; T^.Next:=D;
 CurDoc:=D;
 DetachGlobals;
 NewDocument;
 InitViews;
 ResetEditState;
 FitAllViews;
 Touch; NeedTools:=True;
End;

Procedure DocsDialog;
Var N,Sel,I:Integer; D:PDoc; Nm:String;
Begin
 StoreDoc(PDoc(CurDoc));
 N:=0; D:=PDoc(DocList);
 While(D<>Nil)And(N<MAXMOD-1)Do Begin
  Nm:=BaseOf(D^.DocFile);
  If Nm='' Then Nm:='(sans titre)';
  If D^.Modified Then Nm:=Nm+' *';
  If D=PDoc(CurDoc)Then Nm:='> '+Nm;
  ListItems[N]:=Copy(Nm,1,40); Inc(N); D:=D^.Next;
 End;
 ListItems[N]:='+ Nouveau document'; Inc(N);
 Sel:=0;
 If Not ListDialog('Documents ouverts',N,Sel)Then Exit;
 If Sel=N-1 Then Begin NewDocWindow; Exit; End;
 D:=PDoc(DocList); I:=Sel;
 While(D<>Nil)And(I>0)Do Begin D:=D^.Next; Dec(I); End;
 SwitchDoc(D);
End;

Procedure NextDocCmd;
Var D:PDoc;
Begin
 D:=PDoc(CurDoc)^.Next;
 If D=Nil Then D:=PDoc(DocList);
 SwitchDoc(D);
End;

Procedure CloseDocCmd;
Var D,P:PDoc;
Begin
 If Not ConfirmDiscard Then Exit;
 ClearHistory; ClearAllModels; FreeGroups; FreeCameras;
 If DocCount<=1 Then Begin
  NewDocument; ResetEditState; InitViews; FitAllViews; Touch; NeedTools:=True; Exit;
 End;
 D:=PDoc(CurDoc);
 If D=PDoc(DocList)Then DocList:=D^.Next
 Else Begin P:=PDoc(DocList); While P^.Next<>D Do P:=P^.Next; P^.Next:=D^.Next; End;
 P:=D^.Next; If P=Nil Then P:=PDoc(DocList);
 Dispose(D);
 CurDoc:=P;
 RestoreDoc(P);
 ClearSel; FitAllViews; Touch; NeedTools:=True;
End;

{ ====================================================================== }
{ Fonctions avancees (cameras, animation, exports, preferences...)      }
{ ====================================================================== }

Procedure NotYet(Const S:String);
Begin
 AskBox(S,'Cette fonction n''est pas encore disponible.',0);
End;

Procedure NextViewCmd;
Begin
 If ViewCount=1 Then Begin
  ActiveView:=(ActiveView+1) Mod 4;
  LayoutViews;
  ZoomFit(Views[ActiveView]);
 End
  Else ActiveView:=(ActiveView+1) Mod 4;
 NeedViews:=True; NeedTools:=True;
End;


{ ---------------------------- Commandes ----------------------------- }

Procedure DoCmd(Cmd:Integer);
Var Nm:String;
Begin
 Case Cmd Of
  CM_NEW:If ConfirmDiscard Then DoNew;
  CM_OPEN:DoOpen;
  CM_SAVE:DoSave;
  CM_SAVEAS:DoSaveAs;
  CM_EXP_IMG:ExportImageCmd;
  CM_EXP_HTML:ExportHTMLCmd;
  CM_EXP_POV:ExportPOVCmd;
  CM_EXP_OBJ:ExportOBJCmd;
  CM_EXP_3DS:Export3DSCmd;
  CM_EXP_BL:ExportBLCmd;
  CM_EXP_LIST:Begin Nm:=''; DlgExt:='.TXT'; DlgTtl:='la liste des pi\gces'; If FileDialog(3,Nm)Then ExportParts(Nm); End;
  CM_IMP_BL:ImportBLCmd;
  CM_PARTSUSED:PartsUsedDialog;
  CM_INFO:DoInfo;
  CM_PREFS:PrefsDialog;
  CM_REINDEX:DoReindex;
  CM_DOCS:DocsDialog;
  CM_QUIT:DoQuit;
  CM_CLOSEDOC:CloseDocCmd;
  CM_NEXTDOC:NextDocCmd;
  CM_UNDO:Begin DoUndo; ClearSel; Touch; NeedTools:=True; End;
  CM_REDO:Begin DoRedo; ClearSel; Touch; NeedTools:=True; End;
  CM_CUT:Begin CopySel; DeleteSel; End;
  CM_COPY:CopySel;
  CM_PASTE:PasteClip(20,20);
  CM_DELETE:DeleteSel;
  CM_SELALL:SelectAll;
  CM_SELNONE:Begin ClearSel; Touch; End;
  CM_SELINV:SelectInvert;
  CM_SELCOL:SelectSame(True);
  CM_SELPART:SelectSame(False);
  CM_ADDMODE:Begin
   AddMode:=Not AddMode;
   If AddMode Then SetMsg('Mode ajout \a la s\election : actif') Else SetMsg('Mode ajout \a la s\election : inactif');
  End;
  CM_VIEWS:ToggleViews;
  CM_PERSP:Begin Views[ActiveView].Persp:=Not Views[ActiveView].Persp; ZoomFit(Views[ActiveView]); NeedViews:=True; End;
  CM_V_HOME:SetPreset(0);
  CM_V_FRONT:SetPreset(1);
  CM_V_BACK:SetPreset(2);
  CM_V_LEFT:SetPreset(3);
  CM_V_RIGHT:SetPreset(4);
  CM_V_TOP:SetPreset(5);
  CM_V_BOTTOM:SetPreset(6);
  CM_ZOOMIN:Begin ZoomView(Views[ActiveView],0.8); NeedViews:=True; End;
  CM_ZOOMOUT:Begin ZoomView(Views[ActiveView],1.25); NeedViews:=True; End;
  CM_FIT:Begin ZoomFit(Views[ActiveView]); NeedViews:=True; End;
  CM_GRID:Begin GridOn:=Not GridOn; NeedViews:=True; NeedTools:=True; End;
  CM_EDGES:Begin EdgesOn:=Not EdgesOn; NeedViews:=True; End;
  CM_WIRE:Begin WireOn:=Not WireOn; NeedViews:=True; NeedTools:=True; End;
  CM_STUDS:CycleStuds;
  CM_PN_PARTS:SetPanel(PN_PARTS);
  CM_PN_PROPS:SetPanel(PN_PROPS);
  CM_PN_TIME:SetPanel(PN_TIME);
  CM_NEXTVIEW:NextViewCmd;
  CM_INSERT:Begin If CurPart<>'' Then Begin Tool:=TL_INSERT; NeedTools:=True; Touch; End Else SetMsg('Choisir d''abord une pi\gce.'); End;
  CM_DUP:Begin CopySel; PasteClip(20,20); End;
  CM_UP8:Begin If SelCount>0 Then Begin PushUndo; MoveSel(0,-8,0); Touch; End; End;
  CM_DN8:Begin If SelCount>0 Then Begin PushUndo; MoveSel(0,8,0); Touch; End; End;
  CM_UP24:Begin If SelCount>0 Then Begin PushUndo; MoveSel(0,-24,0); Touch; End; End;
  CM_DN24:Begin If SelCount>0 Then Begin PushUndo; MoveSel(0,24,0); Touch; End; End;
  CM_RXP:RotateSel(0,90);
  CM_RXM:RotateSel(0,-90);
  CM_RYP:RotateSel(1,90);
  CM_RYM:RotateSel(1,-90);
  CM_RZP:RotateSel(2,90);
  CM_RZM:RotateSel(2,-90);
  CM_APPLYCOL:ApplyColorSel(CurColor);
  CM_HIDE:HideSel;
  CM_SHOWALL:ShowAllPieces;
  CM_GROUP:GroupSel;
  CM_UNGROUP:UngroupSel;
  CM_LOCK:LockSel(True);
  CM_UNLOCK:LockSel(False);
  CM_SELTOOL:Begin
   If Tool<>TL_SELECT Then Begin Tool:=TL_SELECT; NeedTools:=True; NeedViews:=True; End
   Else Begin ClearSel; Touch; End;
  End;
  CM_AL_L:AlignSel(0);
  CM_AL_R:AlignSel(1);
  CM_AL_F:AlignSel(2);
  CM_AL_B:AlignSel(3);
  CM_AL_T:AlignSel(4);
  CM_AL_D:AlignSel(5);
  CM_CEN_X:AlignSel(6);
  CM_CEN_Z:AlignSel(7);
  CM_DIST_X:DistSel(0);
  CM_DIST_Y:DistSel(1);
  CM_DIST_Z:DistSel(2);
  CM_MIR_X:MirrorSel(0);
  CM_MIR_Y:MirrorSel(1);
  CM_MIR_Z:MirrorSel(2);
  CM_ARRAY:ArraySel;
  CM_NUMXF:NumXform;
  CM_PIVOT:CyclePivot;
  CM_STEP_NEXT:SetStep(Models[CurModel].CurStep+1);
  CM_STEP_PREV:SetStep(Models[CurModel].CurStep-1);
  CM_STEP_FIRST:SetStep(1);
  CM_STEP_LAST:SetStep(MaxStep(CurModel));
  CM_STEP_INS:InsertStep;
  CM_STEP_DEL:DeleteStep;
  CM_STEP_SEL:SelToStep;
  CM_SUB_NEW:NewSubModel(False);
  CM_SUB_FROMSEL:NewSubModel(True);
  CM_SUB_INS:InsertSubModel;
  CM_SUB_EDIT:EditSubModel;
  CM_SUB_MAIN:SwitchModel(0);
  CM_SUB_DEL:DeleteSubModel;
  CM_CAM_NEW:CamNewCmd;
  CM_CAM_GO:CamGoCmd;
  CM_CAM_DEL:CamDelCmd;
  CM_FOV:FovCmd;
  CM_KEY_ADD:KeyAddCmd;
  CM_KEY_DEL:KeyDelCmd;
  CM_KEY_PLAY:KeyPlayCmd;
  CM_STEPS_PLAY:StepsPlayCmd;
  CM_ANIM_EXP:AnimExportCmd;
  CM_HELP:HelpDialog;
  CM_KEYS:KeysDialog;
  CM_ABOUT:AboutDialog;
  CM_TOOL_SEL:Begin Tool:=TL_SELECT; NeedTools:=True; NeedViews:=True; End;
  CM_TOOL_ORB:Begin Tool:=TL_ORBIT; NeedTools:=True; NeedViews:=True; End;
  CM_TOOL_PAN:Begin Tool:=TL_PAN; NeedTools:=True; NeedViews:=True; End;
  CM_TOOL_ZOOM:Begin Tool:=TL_ZOOM; NeedTools:=True; NeedViews:=True; End;
 End;
 If FullRedraw Then Begin RedrawAll; FullRedraw:=False; End;
 NeedStatus:=True;
End;

Procedure ToolbarClick(I:Integer);
Begin
 Case I Of
  0:DoCmd(CM_NEW);
  1:DoCmd(CM_OPEN);
  2:DoCmd(CM_SAVE);
  3:DoCmd(CM_UNDO);
  4:DoCmd(CM_REDO);
  5:DoCmd(CM_TOOL_SEL);
  6:DoCmd(CM_INSERT);
  7:DoCmd(CM_TOOL_ORB);
  8:DoCmd(CM_TOOL_PAN);
  9:DoCmd(CM_TOOL_ZOOM);
  10:DoCmd(CM_GRID);
  11:DoCmd(CM_WIRE);
  12:DoCmd(CM_VIEWS);
  13:DoCmd(CM_FIT);
  14:DoCmd(CM_STEP_FIRST);
  15:DoCmd(CM_STEP_PREV);
  16:DoCmd(CM_STEP_NEXT);
  17:DoCmd(CM_STEP_LAST);
 End;
 NeedTools:=True;
End;

{ ====================================================================== }
{ Evenements : menus                                                     }
{ ====================================================================== }

Var
 MenuSv:TSave;
 DragMode,DragView,DragX,DragY,DragScroll:Integer;
 MoveAppX,MoveAppZ,MoveStartX,MoveStartZ,MovePlaneY:Real;
 MoveBegun:Boolean;
 HoverTB:Integer;
 OldMX,OldMY:Integer;
 RubOn:Boolean;
 TTShown:Boolean;
 TTSv:TSave;
 TTStart:LongInt;
 GizAxis,GizStartX,GizStartY:Integer;
 GizApplied,GizUX,GizUY,GizPx:Real;
 RubX1,RubY1,RubX2,RubY2:Integer;

Procedure CloseMenu;
Begin
 If Not MenuActive Then Exit;
 MouseOff;
 If Not RestoreRect(MenuSv)Then FullRedraw:=True;
 MenuActive:=False;
 DrawMenuBar;
 MouseOn;
End;

Procedure OpenMenu(I:Integer);
Begin
 { la barre de menus est celle de PM }
 MenuActive:=False;
 Exit;
 If MenuActive Then CloseMenu;
 UpdateMenuChecks;
 ActiveMenu:=I; ActiveMenuItem:=-1;
 MenuActive:=True;
 CalcMenuLeft(I);
 MouseOff;
 DrawMenuBar;
 SaveRect(MenuSv,MenuLeftX,MENU_H,MenuLeftX+Menus[I].Width+2,MENU_H+MenuH(I)+2);
 DrawMenu(I);
 MouseOn;
End;

Procedure MenuStep(Step:Integer);
Var N,K:Integer;
Begin
 N:=Menus[ActiveMenu].ItemCount;
 If ActiveMenuItem<0 Then Begin If Step>0 Then ActiveMenuItem:=-1 Else ActiveMenuItem:=N; End;
 For K:=1 To N Do Begin
  ActiveMenuItem:=ActiveMenuItem+Step;
  If ActiveMenuItem<0 Then ActiveMenuItem:=N-1;
  If ActiveMenuItem>=N Then ActiveMenuItem:=0;
  If(Not Menus[ActiveMenu].Items[ActiveMenuItem].Separator)And Menus[ActiveMenu].Items[ActiveMenuItem].Enabled Then Exit;
 End;
End;

Procedure RunMenuItem(M,I:Integer);
Begin
 CloseMenu;
 If FullRedraw Then Begin RedrawAll; FullRedraw:=False; End;
 If Menus[M].Items[I].Enabled Then DoCmd(Menus[M].Items[I].Cmd);
End;

{ ====================================================================== }
{ Evenements : vues                                                      }
{ ====================================================================== }

Function ViewAt(PX,PY:Integer):Integer;
Var I,N:Integer;
Begin
 ViewAt:=-1;
 If ViewCount=1 Then Begin
  If InRect(PX,PY,Views[ActiveView].X1,Views[ActiveView].Y1,Views[ActiveView].X2-Views[ActiveView].X1+1,
     Views[ActiveView].Y2-Views[ActiveView].Y1+1)Then ViewAt:=ActiveView;
 End
  Else
   For I:=0 To 3 Do
    If InRect(PX,PY,Views[I].X1,Views[I].Y1,Views[I].X2-Views[I].X1+1,Views[I].Y2-Views[I].Y1+1)Then ViewAt:=I;
End;

Procedure RubberXor;
Begin
 SetWriteMode(XORPut);
 SetColor(15);
 Rectangle(RubX1,RubY1,RubX2,RubY2);
 SetWriteMode(CopyPut);
End;

{ Met a jour la piece fantome pour la position ecran (vue V) }
Procedure UpdateInsert(V:Integer;PX,PY:Integer);
Var O,D:TVec; X,Z,Y0:Real; Own:Integer; Q:PPiece; Mn,Mx:TVec; RX,RY:Integer; Ok:Boolean; RefQ:PPiece;
Begin
 InsValid:=False; RefQ:=Nil;
 If(CurPart='')Or(V<0)Then Exit;
 RX:=PX-Views[V].X1; RY:=PY-Views[V].Y1;
 ComputeGround;
 Y0:=GroundY;
 If Models[CurModel].Count<=600 Then Begin
  Own:=PickPiece(Views[V],RX,RY);
  If Own>0 Then Begin
   Q:=PieceByIndex(Own);
   If Q<>Nil Then Begin PieceBounds(Q,True,Mn,Mx); Y0:=Mn.Y; RefQ:=Q; End;
  End;
 End;
 ScreenRay(Views[V],RX,RY,O,D);
 Ok:=RayPlaneY(O,D,Y0,X,Z);
 If Not Ok Then Exit;
 ComputeInsert(X,Z,RefQ);
 UpdateGhost;
 InsValid:=True;
End;

Procedure ViewPress(V,Btn:Integer);
Var RX,RY,Own:Integer; Q:PPiece; O,D:TVec; X,Z:Real; IsRot:Boolean;
Begin
 If V<>ActiveView Then Begin ActiveView:=V; NeedViews:=True; NeedTools:=True; End;
 RX:=MX-Views[V].X1; RY:=MY-Views[V].Y1;
 DragView:=V; DragX:=MX; DragY:=MY;
 StatusMsg:='';
 If Btn=2 Then Begin DragMode:=1; Exit; End;
 If Btn=4 Then Begin DragMode:=2; Exit; End;
 Case Tool Of
  TL_ORBIT:DragMode:=1;
  TL_PAN:DragMode:=2;
  TL_ZOOM:DragMode:=3;
  TL_INSERT:Begin
   UpdateInsert(V,MX,MY);
   If InsValid Then DoInsert;
  End;
 Else Begin
  If SelCount>0 Then Begin
   GizAxis:=GizmoHit(Views[V],RX,RY,IsRot);
   If GizAxis>=0 Then Begin
    GizStartX:=MX; GizStartY:=MY; GizApplied:=0; MoveBegun:=False;
    GizUX:=Giz[GizAxis].UX; GizUY:=Giz[GizAxis].UY; GizPx:=Giz[GizAxis].PxPerLDU;
    If IsRot Then DragMode:=8 Else DragMode:=7;
    Exit;
   End;
  End;
  Own:=PickPiece(Views[V],RX,RY);
  If Own>0 Then Begin
   Q:=PieceByIndex(Own);
   If(Q<>Nil)And AddMode Then Begin
    SelectGroupOf(Q,Not Q^.Sel);
    Touch;
    Exit;
   End;
   If Q<>Nil Then Begin
    If Not Q^.Sel Then Begin ClearSel; SelectGroupOf(Q,True); End;
    DragMode:=4; MoveBegun:=False; MoveAppX:=0; MoveAppZ:=0;
    MovePlaneY:=Q^.M.T.Y;
    ScreenRay(Views[V],RX,RY,O,D);
    If RayPlaneY(O,D,MovePlaneY,X,Z)Then Begin MoveStartX:=X; MoveStartZ:=Z; End
    Else DragMode:=0;
    Touch;
   End;
  End
   Else Begin
    If Not AddMode Then ClearSel;
    DragMode:=5; RubOn:=False;
    RubX1:=MX; RubY1:=MY; RubX2:=MX; RubY2:=MY;
    Touch;
   End;
 End;
 End;
End;

Procedure ViewDrag;
Var DX,DY,RX,RY:Integer; O,D:TVec; X,Z:Real; TX,TZ:Real;
Begin
 If DragView<0 Then Exit;
 DX:=MX-DragX; DY:=MY-DragY;
 If(DX=0)And(DY=0)Then Exit;
 Case DragMode Of
  1:Begin OrbitView(Views[DragView],DX,DY); NeedViews:=True; End;
  2:Begin PanView(Views[DragView],DX,DY); NeedViews:=True; End;
  3:Begin ZoomView(Views[DragView],1+DY*0.01); NeedViews:=True; End;
  4:Begin
   RX:=MX-Views[DragView].X1; RY:=MY-Views[DragView].Y1;
   ScreenRay(Views[DragView],RX,RY,O,D);
   If RayPlaneY(O,D,MovePlaneY,X,Z)Then Begin
    TX:=Round((X-MoveStartX)/20)*20; TZ:=Round((Z-MoveStartZ)/20)*20;
    If(TX<>MoveAppX)Or(TZ<>MoveAppZ)Then Begin
     If Not MoveBegun Then Begin PushUndo; MoveBegun:=True; End;
     MoveSel(TX-MoveAppX,0,TZ-MoveAppZ);
     MoveAppX:=TX; MoveAppZ:=TZ;
     NeedViews:=True; NeedStatus:=True;
    End;
   End;
  End;
  7:Begin
   TX:=((MX-GizStartX)*GizUX+(MY-GizStartY)*GizUY)/GizPx;
   If GizAxis=1 Then TZ:=8 Else TZ:=20;
   TX:=Round(TX/TZ)*TZ;
   If TX<>GizApplied Then Begin
    If Not MoveBegun Then Begin PushUndo; MoveBegun:=True; End;
    Case GizAxis Of
     0:MoveSel(TX-GizApplied,0,0);
     1:MoveSel(0,TX-GizApplied,0);
    Else MoveSel(0,0,TX-GizApplied);
    End;
    GizApplied:=TX;
    NeedViews:=True; NeedStatus:=True;
   End;
  End;
  8:Begin
   TX:=Round(((MX-GizStartX)*0.6)/15)*15;
   If TX<>GizApplied Then Begin
    If Not MoveBegun Then Begin PushUndo; MoveBegun:=True; End;
    RotateSelCore(GizAxis,TX-GizApplied);
    GizApplied:=TX;
    NeedViews:=True; NeedStatus:=True;
   End;
  End;
  5:Begin
   MouseOff;
   If RubOn Then RubberXor;
   RubX2:=MX; RubY2:=MY;
   RubberXor; RubOn:=True;
   MouseOn;
  End;
 End;
 DragX:=MX; DragY:=MY;
End;

Procedure ViewRelease;
Var Q:PPiece; BN,BX:TVec; SX,SY:Integer; Vis:Boolean; X1,Y1,X2,Y2,T,RX,RY:Integer; V:Integer;
Begin
 If DragMode=5 Then Begin
  MouseOff;
  If RubOn Then RubberXor;
  MouseOn;
  RubOn:=False;
  X1:=RubX1; X2:=RubX2; Y1:=RubY1; Y2:=RubY2;
  If X1>X2 Then Begin T:=X1; X1:=X2; X2:=T; End;
  If Y1>Y2 Then Begin T:=Y1; Y1:=Y2; Y2:=T; End;
  If(X2-X1>3)Or(Y2-Y1>3)Then Begin
   V:=DragView;
   SetupCamera(Views[V]);
   Q:=Models[CurModel].First;
   While Q<>Nil Do Begin
    If PieceVisible(Q)Then Begin
     WorldToScreen(Q^.M.T,SX,SY,Vis);
     SX:=SX+Views[V].X1; SY:=SY+Views[V].Y1;
     If Vis And(SX>=X1)And(SX<=X2)And(SY>=Y1)And(SY<=Y2)Then SelectGroupOf(Q,True);
    End;
    Q:=Q^.Next;
   End;
  End;
  Touch;
 End;
 If((DragMode=4)Or(DragMode=7)Or(DragMode=8))And MoveBegun Then Begin Touch; NeedTools:=True; End;
 DragMode:=0; DragView:=-1;
End;

{ ====================================================================== }
{ Evenements : panneaux                                                  }
{ ====================================================================== }

Procedure SelectPart(K:Integer);
Var E:PCat;
Begin
 If(K<0)Or(K>=FilN)Then Exit;
 E:=FilAt(K);
 If E=Nil Then Exit;
 PartSel:=K;
 CurPart:=LoStr(E^.FileN);
 CurPartDesc:=E^.Desc;
 Tool:=TL_INSERT;
 StatusMsg:='';
 NeedTools:=True; Touch;
End;

Procedure ApplyProp;
Var V,RX,RY,RZ:Real; Code:Integer; Q:PPiece; Sv:TMat;
Begin
 Q:=FirstSel;
 If(Q=Nil)Or(PropField<0)Then Begin PropField:=-1; Exit; End;
 Val(PropText,V,Code);
 If(Code<>0)Or(PropText='')Then Begin PropField:=-1; NeedDock:=True; Exit; End;
 PushUndo;
 Q:=FirstSel;
 Case PropField Of
  0:MoveSel(V-Q^.M.T.X,0,0);
  1:MoveSel(0,V-Q^.M.T.Y,0);
  2:MoveSel(0,0,V-Q^.M.T.Z);
  3,4,5:Begin
   EulerFromMat(Q^.M,RX,RY,RZ);
   RX:=Round(RX); RY:=Round(RY); RZ:=Round(RZ);
   If PropField=3 Then RX:=V Else If PropField=4 Then RY:=V Else RZ:=V;
   Sv:=Q^.M;
   MatFromEuler(RX,RY,RZ,Q^.M);
   SnapRot(Q^.M);
   Q^.M.T:=Sv.T;
  End;
  6:Begin
   Q:=Models[CurModel].First;
   While Q<>Nil Do Begin
    If Q^.Sel Then Begin Q^.Step:=Round(V); If Q^.Step<1 Then Q^.Step:=1; End;
    Q:=Q^.Next;
   End;
  End;
  7:Begin
   Q:=Models[CurModel].First;
   While Q<>Nil Do Begin
    If Q^.Sel Then Begin Q^.HideStep:=Round(V); If Q^.HideStep<0 Then Q^.HideStep:=0; End;
    Q:=Q^.Next;
   End;
  End;
 End;
 PropField:=-1;
 Touch;
End;

Procedure PanelPress(PX,PY:Integer);
Var X0,X1,K,F,N:Integer; Hdr:Boolean; S:Integer; Q:PPiece;
Begin
 X0:=DockX+3; X1:=ScreenW-4;
 Case PanelSel Of
  PN_PARTS:Begin
   SearchEdit:=False;
   If InRect(PX,PY,X0,CatY,X1-X0-12,CAT_ROWS*12+2)Then Begin
    K:=CatTop+(PY-CatY-1) Div 12;
    If K<CatN Then Begin CatSel:=K; RefilterParts; End;
    NeedDock:=True;
   End
    Else If InRect(PX,PY,X1-11,CatY,12,CAT_ROWS*12+2)Then Begin
     CatTop:=VScrollClick(CatY,CAT_ROWS*12+2,CatTop,CatN,CAT_ROWS,PY);
     DragScroll:=1; NeedDock:=True;
    End
    Else If InRect(PX,PY,X0+44,SearchY,X1-X0-44,14)Then Begin SearchEdit:=True; NeedDock:=True; End
    Else If InRect(PX,PY,X0,ListY,X1-X0-12,PRows*PRowH+2)Then Begin
     K:=PartTop+(PY-ListY-1) Div PRowH;
     SelectPart(K);
    End
    Else If InRect(PX,PY,X1-11,ListY,12,PRows*PRowH+2)Then Begin
     PartTop:=VScrollClick(ListY,PRows*PRowH+2,PartTop,FilN,PRows,PY);
     DragScroll:=2; NeedDock:=True;
    End;
  End;
  PN_PROPS:Begin
   PropField:=-1;
   For F:=0 To 7 Do
    If InRect(PX,PY,DockX+76,PanY1+2+PropRow(F)*12,ScreenW-6-DockX-76,12)Then
     If FirstSel<>Nil Then Begin PropField:=F; PropText:=PropValue(F,FirstSel); PropFresh:=True; End;
   NeedDock:=True;
  End;
  PN_TIME:Begin
   N:=TimeRowCount;
   If InRect(PX,PY,X1-11,PanY1+2,12,PanY2-PanY1-3)Then Begin
    TimeTop:=VScrollClick(PanY1+2,PanY2-PanY1-3,TimeTop,N,TIME_ROWS,PY);
    DragScroll:=3; NeedDock:=True;
   End
    Else If InRect(PX,PY,X0,PanY1+3,X1-X0-12,TIME_ROWS*13)Then Begin
     K:=TimeTop+(PY-PanY1-4) Div 13;
     If K<N Then Begin
      TimeRowAt(K,Hdr,S,Q);
      If Hdr Then SetStep(S)
      Else If Q<>Nil Then Begin
       ClearSel; Q^.Sel:=True;
       If Q^.Step>Models[CurModel].CurStep Then Models[CurModel].CurStep:=Q^.Step;
       Touch;
      End;
     End;
    End;
  End;
 End;
End;

Procedure DragScrollMove;
Var PY,N:Integer;
Begin
 PY:=MY;
 Case DragScroll Of
  1:Begin
   If PY<CatY+12 Then PY:=CatY+12; If PY>CatY+CAT_ROWS*12+2-13 Then PY:=CatY+CAT_ROWS*12+2-13;
   N:=VScrollClick(CatY,CAT_ROWS*12+2,CatTop,CatN,CAT_ROWS,PY);
   If N<>CatTop Then Begin CatTop:=N; NeedDock:=True; End;
  End;
  2:Begin
   If PY<ListY+12 Then PY:=ListY+12; If PY>ListY+PRows*PRowH+2-13 Then PY:=ListY+PRows*PRowH+2-13;
   N:=VScrollClick(ListY,PRows*PRowH+2,PartTop,FilN,PRows,PY);
   If N<>PartTop Then Begin PartTop:=N; NeedDock:=True; End;
  End;
  4:Begin
   If PY<ColY+28 Then PY:=ColY+28; If PY>ColY+16+COL_ROWS*16+4-13 Then PY:=ColY+16+COL_ROWS*16+4-13;
   N:=VScrollClick(ColY+16,COL_ROWS*16+4,ColTop,ColRowsTotal,COL_ROWS,PY);
   If N<>ColTop Then Begin ColTop:=N; NeedDock:=True; End;
  End;
  3:Begin
   If PY<PanY1+14 Then PY:=PanY1+14; If PY>PanY2-14 Then PY:=PanY2-14;
   N:=VScrollClick(PanY1+2,PanY2-PanY1-3,TimeTop,TimeRowCount,TIME_ROWS,PY);
   If N<>TimeTop Then Begin TimeTop:=N; NeedDock:=True; End;
  End;
 End;
End;

{ ====================================================================== }
{ Evenements : souris                                                    }
{ ====================================================================== }

Procedure HideTip;
Begin
 If TTShown Then Begin
  MouseOff;
  If Not RestoreRect(TTSv)Then FullRedraw:=True;
  MouseOn;
  TTShown:=False;
 End;
End;

Procedure ShowTip(I:Integer);
Var S:String; W,X,Y:Integer;
Begin
 S:=Fx(TBHint(I));
 W:=Length(S)*8+8;
 X:=TBX(I);
 If X+W>ScreenW-2 Then X:=ScreenW-W-2;
 Y:=MENU_H+TB_H+3;
 MouseOff;
 SaveRect(TTSv,X,Y,X+W,Y+14);
 Box(X,Y,X+W,Y+13,14);
 SetColor(UI_DK); Rectangle(X,Y,X+W,Y+13);
 TxtOut(X+4,Y+3,S,UI_DK);
 MouseOn;
 TTShown:=True;
End;

{ Molette (pilote CuteMouse sous Turbo Pascal) : zoom ou defilement }
Procedure HandleWheel;
Var V:Integer; F:Real;
Begin
 If WheelDelta=0 Then Exit;
 V:=ViewAt(MX,MY);
 If V>=0 Then Begin
  F:=1-0.15*WheelDelta;
  If F<0.5 Then F:=0.5; If F>1.6 Then F:=1.6;
  ZoomView(Views[V],F);
  NeedViews:=True;
 End
  Else If(PanelSel=PN_PARTS)And InRect(MX,MY,DockX,ListY,ScreenW-DockX,PRows*PRowH+2)Then Begin
   PartTop:=PartTop-WheelDelta*3;
   If PartTop>FilN-PRows Then PartTop:=FilN-PRows;
   If PartTop<0 Then PartTop:=0;
   NeedDock:=True;
  End
  Else If(PanelSel=PN_TIME)And InRect(MX,MY,DockX,PanY1,ScreenW-DockX,PanY2-PanY1)Then Begin
   TimeTop:=TimeTop-WheelDelta*3;
   If TimeTop>TimeRowCount-TIME_ROWS Then TimeTop:=TimeRowCount-TIME_ROWS;
   If TimeTop<0 Then TimeTop:=0;
   NeedDock:=True;
  End;
 WheelDelta:=0;
End;

Procedure HandleMouse;
Var LP,RP,MP,LR:Boolean; V,B,I:Integer; HB:Integer;
Begin
 PollMouse;
 If WheelDelta<>0 Then HandleWheel;
 LP:=(((MB And 1)<>0)And((OldMB And 1)=0))Or LatchL;
 RP:=(((MB And 2)<>0)And((OldMB And 2)=0))Or LatchR;
 MP:=(((MB And 4)<>0)And((OldMB And 4)=0))Or LatchM;
 LR:=(((MB And 7)=0)And((OldMB And 7)<>0))Or LatchRel;
 { clic bref survenu pendant un rendu : position memorisee a l'appui }
 If(LP Or RP Or MP)And((MB And 7)=0)Then Begin MX:=LatchX; MY:=LatchY; End;
 ClearLatch;

 { menus ouverts }
 If MenuActive Then Begin
  If(MX<>OldMX)Or(MY<>OldMY)Then Begin
   B:=MenuBarHit(MX,MY);
   If(B>=0)And(B<>ActiveMenu)Then OpenMenu(B)
   Else Begin
    I:=MenuItemHit(MX,MY,ActiveMenu);
    If I<>ActiveMenuItem Then Begin
     ActiveMenuItem:=I;
     MouseOff; DrawMenu(ActiveMenu); MouseOn;
    End;
   End;
  End;
  If LP Then Begin
   B:=MenuBarHit(MX,MY);
   If B>=0 Then Begin
    If B=ActiveMenu Then Begin CloseMenu; If FullRedraw Then Begin RedrawAll; FullRedraw:=False; End; End;
   End
    Else Begin
     I:=MenuItemHit(MX,MY,ActiveMenu);
     If I>=0 Then Begin
      If Not Menus[ActiveMenu].Items[I].Separator Then RunMenuItem(ActiveMenu,I);
     End
      Else Begin
       CloseMenu;
       If FullRedraw Then Begin RedrawAll; FullRedraw:=False; End;
       WaitMouseUp;
      End;
    End;
  End;
  OldMX:=MX; OldMY:=MY; OldMB:=MB;
  Exit;
 End;

 { glisser en cours }
 If DragScroll>0 Then Begin
  If(MB And 1)<>0 Then DragScrollMove Else DragScroll:=0;
 End
  Else If DragMode<>0 Then Begin
   If(MB And 7)<>0 Then ViewDrag;
   If LR Then ViewRelease;
  End
  Else Begin
   { survol }
   HB:=TBHit(MX,MY);
   If HB<>HoverTB Then Begin
    HideTip;
    HoverTB:=HB;
    TTStart:=Ticks;
    If HB>=0 Then StatusMsg:=TBHint(HB) Else StatusMsg:='';
    NeedStatus:=True;
   End
    Else If(HB>=0)And Not TTShown And(MB=0)And(Abs(Ticks-TTStart)>50)Then ShowTip(HB);
   If(Tool=TL_INSERT)And((MX<>OldMX)Or(MY<>OldMY))And((MB And 7)=0)Then Begin
    V:=ViewAt(MX,MY);
    If V>=0 Then Begin
     UpdateInsert(V,MX,MY);
     NeedViews:=True; NeedStatus:=True;
    End;
   End;
   If LP Or RP Or MP Then Begin
    HideTip;
    If MY<MENU_H Then Begin
     B:=MenuBarHit(MX,MY);
     If B>=0 Then OpenMenu(B);
    End
     Else If MY<MENU_H+TB_H Then Begin
      B:=TBHit(MX,MY);
      If B>=0 Then Begin
       MouseOff; DrawIcon(B,TBX(B)+1,MENU_H+3); MouseOn;
       WaitMouseUp;
       ToolbarClick(B);
       If FullRedraw Then Begin RedrawAll; FullRedraw:=False; End;
      End;
     End
     Else If MY<MENU_H+TB_H+TAB_H Then Begin
      B:=TabHit(MX,MY);
      If B>=0 Then SwitchModel(B);
     End
     Else Begin
      V:=ViewAt(MX,MY);
      If V>=0 Then Begin
       If LP Then ViewPress(V,1) Else If RP Then ViewPress(V,2) Else ViewPress(V,4);
      End
       Else If LP Then Begin
        If InRect(MX,MY,DockX,PanY1,ScreenW-DockX,PanY2-PanY1+1)Then Begin
         If PropField>=0 Then Begin ApplyProp; End;
         PanelPress(MX,MY);
        End
         Else If DockTabHit(MX,MY)>=0 Then SetPanel(DockTabHit(MX,MY))
         Else If InRect(MX,MY,ScreenW-15,ColY+16,12,COL_ROWS*16+4)Then Begin
          ColTop:=VScrollClick(ColY+16,COL_ROWS*16+4,ColTop,ColRowsTotal,COL_ROWS,MY);
          DragScroll:=4; NeedDock:=True;
         End
         Else If InRect(MX,MY,DockX,ColY,ScreenW-DockX,ColY2-ColY+1)Then Begin
          B:=ColHit(MX,MY);
          If B>=0 Then Begin
           CurColor:=ColByIndex(B)^.Code;
           FlushThumbs;
           ApplyColorSel(CurColor);
           NeedDock:=True; NeedViews:=True;
          End;
         End;
       End;
     End;
   End;
  End;
 If(DragMode<>0)And((MB And 7)=0)And(LR Or LP Or RP Or MP)Then ViewRelease;
 OldMX:=MX; OldMY:=MY; OldMB:=MB;
End;

{ ====================================================================== }
{ Evenements : clavier                                                   }
{ ====================================================================== }

{ Deplacement par les fleches : direction ecran -> axe monde }
Procedure ArrowMove(Dir:Integer);
Var V:Integer; RX,RZ,FX,FZ:Real; AX,AZ:Real;
Begin
 V:=ActiveView;
 SetupCamera(Views[V]);
 RX:=CamM.R[0,0]; RZ:=CamM.R[0,2];
 FX:=CamM.R[2,0]; FZ:=CamM.R[2,2];
 AX:=0; AZ:=0;
 Case Dir Of
  0:If Abs(FX)>=Abs(FZ)Then AX:=Sgn(FX)*20 Else AZ:=Sgn(FZ)*20;
  1:If Abs(FX)>=Abs(FZ)Then AX:=-Sgn(FX)*20 Else AZ:=-Sgn(FZ)*20;
  2:If Abs(RX)>=Abs(RZ)Then AX:=-Sgn(RX)*20 Else AZ:=-Sgn(RZ)*20;
  3:If Abs(RX)>=Abs(RZ)Then AX:=Sgn(RX)*20 Else AZ:=Sgn(RZ)*20;
 End;
 If SelCount>0 Then Begin
  PushUndo; MoveSel(AX,0,AZ); Touch;
 End
  Else Begin
   Case Dir Of
    0:PanView(Views[V],0,-24);
    1:PanView(Views[V],0,24);
    2:PanView(Views[V],-24,0);
    3:PanView(Views[V],24,0);
   End;
   NeedViews:=True;
  End;
End;

Procedure HandleKey;
Var K:Char; Ext:Boolean; Key,Cmd:Integer;
Begin
 K:=ReadKeyEx(Ext);
 StatusMsg:='';
 If Ext Then Begin
  If MenuActive Then Begin
   Case K Of
    #72:Begin MenuStep(-1); MouseOff; DrawMenu(ActiveMenu); MouseOn; Exit; End;
    #80:Begin MenuStep(1); MouseOff; DrawMenu(ActiveMenu); MouseOn; Exit; End;
    #75:Begin OpenMenu((ActiveMenu+MENU_COUNT-1) Mod MENU_COUNT); Exit; End;
    #77:Begin OpenMenu((ActiveMenu+1) Mod MENU_COUNT); Exit; End;
   End;
  End;
  Cmd:=BindCmd(256+Ord(K));
  If Cmd<>0 Then DoCmd(Cmd)
  Else Case K Of
   #72:ArrowMove(0);
   #80:ArrowMove(1);
   #75:ArrowMove(2);
   #77:ArrowMove(3);
  End;
  If FullRedraw Then Begin RedrawAll; FullRedraw:=False; End;
  Exit;
 End;
 { menu ouvert : Entree / Echap }
 If MenuActive Then Begin
  If K=#13 Then Begin
   If(ActiveMenuItem>=0)And(Not Menus[ActiveMenu].Items[ActiveMenuItem].Separator)Then RunMenuItem(ActiveMenu,ActiveMenuItem);
  End
   Else If K=#27 Then Begin CloseMenu; If FullRedraw Then Begin RedrawAll; FullRedraw:=False; End; End;
  Exit;
 End;
 { edition d'un champ de proprietes }
 If PropField>=0 Then Begin
  If K=#13 Then ApplyProp
  Else If K=#27 Then Begin PropField:=-1; NeedDock:=True; End
  Else If K=#8 Then Begin If Length(PropText)>0 Then Delete(PropText,Length(PropText),1); PropFresh:=False; NeedDock:=True; End
  Else If K In ['0'..'9','-','.'] Then Begin
   If PropFresh Then PropText:='';
   PropFresh:=False;
   If Length(PropText)<12 Then PropText:=PropText+K;
   NeedDock:=True;
  End;
  Exit;
 End;
 { saisie de recherche }
 If SearchEdit Then Begin
  If(K=#13)Or(K=#27)Then Begin SearchEdit:=False; NeedDock:=True; End
  Else If K=#8 Then Begin
   If Length(SearchStr)>0 Then Delete(SearchStr,Length(SearchStr),1);
   RefilterParts; NeedDock:=True;
  End
  Else If(K>=' ')And(Length(SearchStr)<18)Then Begin
   SearchStr:=SearchStr+K; RefilterParts; NeedDock:=True;
  End;
  Exit;
 End;
 Key:=Ord(K);
 Cmd:=BindCmd(Key);
 If(Cmd=0)And(K='=')Then Cmd:=CM_ZOOMIN;
 If(Cmd=0)And(K='_')Then Cmd:=CM_ZOOMOUT;
 If(Cmd=0)And(K>='A')And(K<='Z')And(K<>'X')And(K<>'Y')And(K<>'Z')Then Cmd:=BindCmd(Key+32);
 If Cmd<>0 Then DoCmd(Cmd);
 If FullRedraw Then Begin RedrawAll; FullRedraw:=False; End;
End;

{ ====================================================================== }
{ Initialisation                                                         }
{ ====================================================================== }

{ Repertoires : la bibliotheque et les plans sont dans <programme>\CADBLOC
  (C:\CADBLOC sur le CD) ; les fichiers du programme (CADBLOC.INI, .KEY,
  .AUT) dans le repertoire du programme, ou D:\ s'il est en lecture seule ;
  les enregistrements vont par defaut dans D:\ quand le systeme a demarre
  du CD-ROM. }
Procedure InitDirs;
Var S:String; I:Integer; Dsk,Map:LongInt;
Begin
 PathSep:='\';
 S:=ParamStr(0);
 I:=Length(S);
 While(I>0)And(S[I]<>'\')Do Dec(I);
 ExeDir:=Copy(S,1,I);
 If ExeDir='' Then Begin GetDir(0,S); ExeDir:=S; If ExeDir[Length(ExeDir)]<>'\' Then ExeDir:=ExeDir+'\'; End;
 LibDir:=ExeDir+'CADBLOC\';
 If Not DirOK(LibDir)Then
  If DirOK('C:\CADBLOC\')Then LibDir:='C:\CADBLOC\';
 PlanDir:=LibDir;
 CfgDir:=ExeDir;
 SaveDir:=PlanDir;
 Map:=DriveMap;
 If(KDisk(12,0,0)=2)And((Map And 8)<>0)Then Begin
  { demarrage du CD-ROM : C: est en lecture seule }
  CfgDir:='D:\'; SaveDir:='D:\';
 End
  Else If Not DirWritable(ExeDir)And((Map And 8)<>0)Then Begin
   CfgDir:='D:\'; SaveDir:='D:\';
  End;
 BaseDir:=CfgDir;
End;

Procedure InitGlobals;
Var I:Integer;
Begin
 For I:=0 To 7 Do Begin
  StudCos[I]:=6*Cos(2*Pi*I/8); StudSin[I]:=6*Sin(2*Pi*I/8);
 End;
 For I:=0 To MAXMOD-1 Do Begin
  Models[I].First:=Nil; Models[I].Last:=Nil; Models[I].Count:=0; Models[I].Used:=False;
 End;
 CatHead:=Nil; CatTail:=Nil; CatList:=Nil; CatListTail:=Nil; FilHead:=Nil; FilTail:=Nil;
 ColHead:=Nil; ColTail:=Nil; NCol:=0; ColTop:=0;
 PolyHead:=Nil; PolyPool:=Nil; PolyN:=0;
 UndoTop:=Nil; RedoTop:=Nil;
 GroupHead:=Nil; NextGroupId:=1; CamHead:=Nil; KeyHead:=Nil; ModEpoch:=1;
 ExtraDir:=''; AltLibDir:=GetEnv('LDRAWDIR');
 If(AltLibDir<>'')And(AltLibDir[Length(AltLibDir)]<>#92)And(AltLibDir[Length(AltLibDir)]<>'/')Then AltLibDir:=AltLibDir+PathSep;
 If Not DirOK(AltLibDir)Then AltLibDir:='';
 ClearLatch; PrevPoll:=0; LatchX:=0; LatchY:=0;
 CatCount:=0; FilN:=0; CatN:=1; CatSel:=0; CatTop:=0; PartTop:=0; PartSel:=-1;
 SearchStr:=''; SearchEdit:=False;
 CurPart:=''; CurPartDesc:='';
 Cache:=Nil; CacheCount:=0; Epoch:=1;
 Clip:=Nil; ClipN:=0; UndoN:=0; RedoN:=0;
 GhostPiece:=Nil;
 CurColor:=4;
 Tool:=TL_SELECT; PanelSel:=PN_PARTS;
 GridOn:=True; EdgesOn:=True; WireOn:=False; StudMode:=0;
 AutoMin:=0; BgIdx:=0; Lang:=0; LngHead:=Nil; ListThumbs:=True; PrefLib:=''; LastAuto:=0; DocList:=Nil; CurDoc:=Nil; WheelDelta:=0;
 BindHead:=Nil; AddMode:=False; PivotMode:=0; ThumbHead:=Nil; ThumbN:=0;
 MenuActive:=False; ActiveMenu:=0; ActiveMenuItem:=-1;
 StatusMsg:=''; PropField:=-1; TimeTop:=0;
 DragMode:=0; DragView:=-1; DragScroll:=0; HoverTB:=-1; TTShown:=False;
 MHid:=0; OldMB:=0; OldMX:=0; OldMY:=0;
 MatIdent(InsM); InsValid:=False; InsX:=0; InsY:=0; InsZ:=0;
 Modified:=False; DocFile:=''; FullRedraw:=False;
 NeedViews:=False; NeedDock:=False; NeedStatus:=False; NeedTools:=False;
 ModelCount:=0; CurModel:=0;
End;

Procedure Cleanup;
Begin
 AutoClear;
 FreePolyBlocks;
 FlushCache;
 ClearHistory;
 ClearAllModels;
 CloseGraph;
End;

{ ====================================================================== }
{ Fenetre de Presentation Manager                                        }
{ ====================================================================== }

Var
 LastTitle:String;

{ titre de la fenetre : "Cadre de Bloc - fichier" (* si modifie) }
Procedure SetTitle;
Var S:String;
Begin
 If Frame=0 Then Exit;
 If DocFile='' Then S:='Cadre de Bloc - Sans titre' Else S:='Cadre de Bloc - '+UpStr(BaseOf(DocFile));
 If Modified Then S:=S+' *';
 If S=LastTitle Then Exit;
 LastTitle:=S;
 Dummy:=WinSetWindowText(Frame,OsZ(S));
End;

{ nouvelle taille de la zone client : nouvelle disposition }
Procedure DoResize;
Var Rc:Array[0..3] Of LongInt;
Begin
 SizePending:=False;
 If Client=0 Then Exit;
 Dummy:=WinQueryWindowRect(Client,LongInt(@Rc));
 If(Rc[2]<=0)Or(Rc[3]<=0)Then Exit;
 FbW:=GMinL(Rc[2],FbMaxW); FbH:=GMinL(Rc[3],FbMaxH);
 TargetMain;
 ScreenW:=GMaxL(FbW,480); ScreenH:=GMaxL(FbH,340);
 LayoutScreen;
 LayoutViews;
 FlushThumbs;
 FullRedraw:=True;
End;

Function ClientProc(H,Msg,Mp1,Mp2:LongInt):LongInt;
Var Hps,K:LongInt;
Begin
 ClientProc:=0;
 Case Msg Of
  WM_PAINT:Begin
   Hps:=WinBeginPaint(H,0,0);
   BlitFb(Hps,0,0,FbW-1,FbH-1);
   Dummy:=WinEndPaint(Hps);
  End;
  WM_ERASEBACKGROUND:ClientProc:=1;
  WM_SIZE:SizePending:=True;
  WM_MOUSEMOVE:Begin
   EvMX:=S16(Lo16(Mp1)); EvMY:=FbH-1-S16(Hi16(Mp1));
   ClientProc:=WinDefWindowProc(H,Msg,Mp1,Mp2);
  End;
  WM_BUTTON1DOWN,WM_BUTTON1DBLCLK,WM_BUTTON2DOWN,WM_BUTTON2DBLCLK,WM_BUTTON3DOWN,WM_BUTTON3DBLCLK:Begin
   EvMX:=S16(Lo16(Mp1)); EvMY:=FbH-1-S16(Hi16(Mp1));
   If(Msg=WM_BUTTON1DOWN)Or(Msg=WM_BUTTON1DBLCLK)Then K:=1
   Else If(Msg=WM_BUTTON2DOWN)Or(Msg=WM_BUTTON2DBLCLK)Then K:=2 Else K:=4;
   EvMB:=EvMB Or K; MLatch:=MLatch Or K;
   Dummy:=WinSetFocus(HWND_DESKTOP,H);
   Dummy:=WinSetCapture(HWND_DESKTOP,H);
   ClientProc:=1;
  End;
  WM_BUTTON1UP,WM_BUTTON2UP,WM_BUTTON3UP:Begin
   EvMX:=S16(Lo16(Mp1)); EvMY:=FbH-1-S16(Hi16(Mp1));
   If Msg=WM_BUTTON1UP Then EvMB:=EvMB And 6
   Else If Msg=WM_BUTTON2UP Then EvMB:=EvMB And 5 Else EvMB:=EvMB And 3;
   If EvMB=0 Then Dummy:=WinSetCapture(HWND_DESKTOP,0);
   ClientProc:=1;
  End;
  WM_CHAR:Begin
   K:=KeyCode(Mp1,Mp2);
   If K>=0 Then Begin KeyPush(K); ClientProc:=1; End
   Else ClientProc:=WinDefWindowProc(H,Msg,Mp1,Mp2);
  End;
  WM_COMMAND:Begin
   K:=Lo16(Mp1);
   If(K>0)And(K<ID_SUBMENU)Then CmdPush(K);
  End;
  WM_INITMENU:ApplyMenuAttrs;
  WM_CLOSE:CmdPush(CM_QUIT);
 Else
  ClientProc:=WinDefWindowProc(H,Msg,Mp1,Mp2);
 End;
End;

Procedure MainLoop;
Var C:LongInt;
Begin
 While Running Do Begin
  If SizePending Then DoResize;
  { commandes des menus de PM }
  While Running And CmdPop(C) Do Begin
   If C<0 Then Running:=False
   Else Begin
    HideTip;
    StatusMsg:='';
    DoCmd(C);
    If FullRedraw Then Begin RedrawAll; FullRedraw:=False; End;
   End;
  End;
  If Not Running Then Exit;
  PointerCheck;
  HandleMouse;
  If KeyPressed Then HandleKey;
  If FullRedraw Then Begin RedrawAll; FullRedraw:=False; End;
  If TTShown And(NeedTools Or NeedViews Or NeedDock Or MenuActive Or KeyPressed)Then HideTip;
  If NeedTools Then Begin
   MouseOff; UpdateMenuChecks; DrawToolbar; DrawTabs; MouseOn;
   NeedTools:=False; NeedStatus:=True;
  End;
  If NeedViews Then Begin
   NeedViews:=False;
   MouseOff; DrawViews; MouseOn;
  End;
  If NeedDock Then Begin
   NeedDock:=False;
   MouseOff; DrawDock; MouseOn;
  End;
  If NeedStatus Then Begin
   NeedStatus:=False;
   MouseOff; DrawStatus; MouseOn;
  End;
  AutoSaveTick;
  SetTitle;
  FlushScreen;
  { la main est rendue a PM : rien ne bloque le bureau }
  If(EvMB=0)And(KeyH=KeyT)And(CmdH=CmdT)Then Delay(20) Else Delay(1);
 End;
End;

{ ====================================================================== }
{ Essais (/TEST) : resultats sur COM1                                    }
{ ====================================================================== }

Var
 TTot,TPass:LongInt;

Procedure TCheck(Ok:Boolean;Const S:String);
Begin
 Inc(TTot);
 If Ok Then Begin Inc(TPass); LogCom('CADBLOC : OK     '+S); End
 Else LogCom('CADBLOC : ECHEC  '+S);
End;

Function TotalPieces:LongInt;
Var I:Integer; N:LongInt;
Begin
 N:=0;
 For I:=0 To ModelCount-1 Do N:=N+Models[I].Count;
 TotalPieces:=N;
End;

Procedure RunTests;
Var
 SR:SearchRec; Nm,S,Path:String; N,I,Np,Nm2,Tri,Ln:LongInt; Mn,Mx:TVec; Mt,A,B,C:TMat;
 RX,RY,RZ:Real; Ok:Boolean; Img:TImg; Vw:TView; Pl:PPoly; F:File; Sz:LongInt;
 Names:Array[0..19] Of String[12];
Begin
 TTot:=0; TPass:=0;
 LogCom('CADBLOC : essais (bibliotheque '+LibDir+')');
 LogCom('CADBLOC : CD='+IntStr(KDisk(12,0,0))+' lecteurs='+IntStr(DriveMap)+' config='+CfgDir+' sauvegarde='+SaveDir);
 TCheck(DirOK(LibDir),'repertoire de la bibliotheque : '+LibDir);
 TCheck(NCol>=30,'couleurs (LDCONFIG.LDR et table) : '+IntStr(NCol));
 TCheck(FindColor(4)<>Nil,'couleur 4 : '+ColNameOf(4));
 TCheck(CatCount>=500,'catalogue PARTS.LST : '+IntStr(CatCount)+' pieces, '+IntStr(CatN)+' categories');
 { matrices }
 MatFromEuler(30,45,60,Mt);
 EulerFromMat(Mt,RX,RY,RZ);
 TCheck((Abs(RX-30)<0.01)And(Abs(RY-45)<0.01)And(Abs(RZ-60)<0.01),
        'Euler -> matrice -> Euler : '+RStr(RX,2)+' '+RStr(RY,2)+' '+RStr(RZ,2));
 TCheck(Abs(MatDet(Mt)-1)<0.000001,'determinant d''une rotation : '+RStr(MatDet(Mt),6));
 MatRotAxis(1,90,A); MatRotAxis(1,-90,B); MatMul(A,B,C);
 MatIdent(Mt);
 Ok:=True;
 For I:=0 To 8 Do If Abs(C.R[I Div 3,I Mod 3]-Mt.R[I Div 3,I Mod 3])>0.000001 Then Ok:=False;
 TCheck(Ok,'rotation Y +90 puis -90 = identite');
 { plans d'exemple }
 N:=0;
 FindFirst(PlanDir+'*.*',AnyFile,SR);
 While(DosError=0)And(N<20)Do Begin
  S:=ExtOf(SR.Name);
  If((S='.LDR')Or(S='.MPD'))And(UpStr(SR.Name)<>'LDCONFIG.LDR')Then Begin Names[N]:=SR.Name; Inc(N); End;
  FindNext(SR);
 End;
 FindClose(SR);
 TCheck(N>=9,'plans d''exemple : '+IntStr(N));
 For I:=0 To N-1 Do Begin
  Nm:=PlanDir+Names[I];
  Ok:=LoadDoc(Nm);
  If Ok Then Begin
   ResetEditState;
   FitAllViews;
   Np:=TotalPieces;
   MatIdent(Mt);
   BoxEmpty(Mn,Mx);
   ModelBounds(0,Mt,False,True,Mn,Mx,0);
   { scene de la vue 3D : nombre de polygones et de triangles }
   SetupCamera(Views[0]);
   BuildScene(False);
   Tri:=0; Ln:=0;
   Pl:=PolyHead;
   While Pl<>Nil Do Begin
    If Pl^.N=3 Then Inc(Tri) Else If Pl^.N=4 Then Tri:=Tri+2 Else Inc(Ln);
    Pl:=Pl^.Next;
   End;
   TCheck(Np>0,Names[I]+' : '+IntStr(ModelCount)+' modele(s), '+IntStr(Np)+' pieces, '+IntStr(MaxStep(0))+
          ' etapes, '+IntStr(Tri)+' triangles, '+IntStr(Ln)+' traits, boite '+RStr(Mx.X-Mn.X,0)+' x '+
          RStr(Mx.Y-Mn.Y,0)+' x '+RStr(Mx.Z-Mn.Z,0));
  End
   Else TCheck(False,Names[I]+' : lecture impossible');
 End;
 { ecriture puis relecture du plan a sous-modeles }
 If LoadDoc(PlanDir+'VOITURE.MPD')Then Begin
  Np:=TotalPieces; Nm2:=ModelCount;
  Path:=SaveDir+'CBTEST.MPD';
  Ok:=SaveDoc(Path);
  If Not Ok Then Begin Path:='D:\CBTEST.MPD'; Ok:=SaveDoc(Path); End;
  TCheck(Ok,'ecriture de '+Path);
  NewDocument;
  Ok:=LoadDoc(Path);
  TCheck(Ok And(TotalPieces=Np)And(ModelCount=Nm2),'relecture : '+IntStr(ModelCount)+' modeles, '+IntStr(TotalPieces)+
         ' pieces (attendu '+IntStr(Nm2)+', '+IntStr(Np)+')');
  Assign(F,Path); Erase(F); If IOResult<>0 Then ;
 End
  Else TCheck(False,'lecture de VOITURE.MPD');
 { image de qualite (PNG) de la maison }
 If LoadDoc(PlanDir+'MAISON.LDR')Then Begin
  ResetEditState;
  FitAllViews;
  Vw:=Views[0];
  If RenderToImg(Vw,160,120,1,True,True,Img)Then Begin
   Path:=SaveDir+'CBTEST.PNG';
   Ok:=WritePNG(Path,Img);
   If Not Ok Then Begin Path:='D:\CBTEST.PNG'; Ok:=WritePNG(Path,Img); End;
   ImgFree(Img);
   Sz:=-1;
   Assign(F,Path); Reset(F,1);
   If IOResult=0 Then Begin Sz:=FileSize(F); Close(F); End;
   TCheck(Ok And(Sz>1000),'rendu de qualite 160 x 120 en PNG : '+IntStr(Sz)+' octets');
   Erase(F); If IOResult<>0 Then ;
  End
   Else TCheck(False,'rendu de qualite');
 End;
 LogCom('CADBLOC : '+IntStr(TPass)+'/'+IntStr(TTot)+' essais reussis');
End;

{ ====================================================================== }
{ Programme principal                                                    }
{ ====================================================================== }

Var
 FrFl,Sw,Sh:LongInt;

BEGIN
 Force16:=False; MaxScreen:=False; ArgFile:=''; TestMode:=False;
 For I0:=1 To ParamCount Do
  If UpStr(ParamStr(I0))='/TEST' Then TestMode:=True
  Else If(ParamStr(I0)<>'')And(ParamStr(I0)[1]<>'/')And(ArgFile='')Then ArgFile:=ParamStr(I0);
 Hab:=0; Hmq:=0; Frame:=0; Client:=0; MenuHw:=0; InModal:=False; PalDirty:=False; SizePending:=False;
 KeyH:=0; KeyT:=0; PendScan:=0; CmdH:=0; CmdT:=0; EvMX:=0; EvMY:=0; EvMB:=0; MLatch:=0;
 DlgFr:=0; DlgCl:=0; DlgExt:='.TXT'; DlgTtl:=''; LastTitle:='';
 GColor:=15; GFillColor:=15; GFillStyle:=SolidFill; GLineStyle:=0; GLinePat:=$FFFF; GThick:=1;
 GWrite:=CopyPut; GTextDir:=HorizDir; GBkColor:=0; DirtyX1:=-1;
 { image de la zone client : taille de l'ecran }
 If TestMode Then Begin FbMaxW:=640; FbMaxH:=480; End
 Else Begin
  Hab:=WinInitialize(0);
  Hmq:=WinCreateMsgQueue(Hab,64);
  FbMaxW:=WinQuerySysValue(HWND_DESKTOP,20); FbMaxH:=WinQuerySysValue(HWND_DESKTOP,21);
  If(FbMaxW<640)Or(FbMaxW>4096)Then FbMaxW:=640;
  If(FbMaxH<480)Or(FbMaxH>4096)Then FbMaxH:=480;
 End;
 GetMem(Fb,FbMaxW*FbMaxH);
 FillChar(Fb^,FbMaxW*FbMaxH,7);
 InitBmi;
 FbW:=GMinL(FbMaxW,640); FbH:=GMinL(FbMaxH,440);
 TargetMain;
 ScreenW:=FbW; ScreenH:=FbH;
 Palette256:=True;
 InitDirs;
 InitGlobals;
 LoadPrefs;
 If(AltLibDir='')And(PrefLib<>'')And DirOK(PrefLib)Then Begin
  AltLibDir:=PrefLib;
  If(AltLibDir[Length(AltLibDir)]<>#92)And(AltLibDir[Length(AltLibDir)]<>'/')Then AltLibDir:=AltLibDir+PathSep;
 End;
 ResolveRoot(0,LibDir); ResolveRoot(1,AltLibDir);
 LoadLang;
 InitColors;
 If Not LoadLDConfig(LibDir+'LDCONFIG.LDR')Then
  If Not LoadLDConfig(LibDir+'..'+PathSep+'LDCONFIG.LDR')Then
   If(AltLibDir<>'')And Not LoadLDConfig(AltLibDir+'LDConfig.ldr')Then;
 SetupPalette;
 MouseDriverFound;
 LayoutScreen;
 InitKeys;
 LoadKeys;
 InitMenus;
 LoadCatalog;
 If AltLibDir<>'' Then StatusMsg:=Copy('LDraw : '+AltLibDir,1,60);
 NewDocument;
 InitViews;
 InitDocs;
 LastOpenDir:=PlanDir;
 If TestMode Then Begin
  RunTests;
  Halt(0);
 End;
 { fenetre de PM }
 Dummy:=WinRegisterClass(Hab,OsZ('CADBLOC'),LongInt(@ClientProc),0,0);
 Dummy:=WinRegisterClass(Hab,OsZ('CBDLG'),LongInt(@DlgProc),0,0);
 FrFl:=FCF_TITLEBAR Or FCF_SYSMENU Or FCF_SIZEBORDER Or FCF_MINBUTTON Or FCF_MAXBUTTON Or FCF_TASKLIST;
 Frame:=WinCreateStdWindow(HWND_DESKTOP,0,LongInt(@FrFl),OsZ('CADBLOC'),OsZ2('Cadre de Bloc'),0,0,0,
                           LongInt(@Client));
 BuildPmMenu;
 SetTitle;
 Sw:=WinQuerySysValue(HWND_DESKTOP,20); Sh:=WinQuerySysValue(HWND_DESKTOP,21);
 { position normale (bouton Restaurer), puis fenetre agrandie a tout l'ecran }
 Dummy:=WinSetWindowPos(Frame,HWND_TOP,GMinL(40,Sw Div 16),GMinL(30,Sh Div 16),
                        Sw-2*GMinL(40,Sw Div 16),Sh-2*GMinL(30,Sh Div 16),SWP_SIZE Or SWP_MOVE);
 Dummy:=WinSetWindowPos(Frame,HWND_TOP,0,0,Sw,Sh,SWP_SIZE Or SWP_MOVE Or SWP_ZORDER Or SWP_SHOW Or
                        SWP_ACTIVATE Or SWP_MAXIMIZE);
 Dummy:=WinSetFocus(HWND_DESKTOP,Client);
 PumpMessages;
 DoResize;
 Running:=True;
 RedrawAll; FullRedraw:=False;
 FlushScreen;
 If ArgFile<>'' Then Begin
  If(Pos('\',ArgFile)=0)And(Pos(':',ArgFile)=0)And Not FileOK(ArgFile)And FileOK(PlanDir+ArgFile)Then
   ArgFile:=PlanDir+ArgFile;
  OpenPath(ArgFile);
 End
 Else If FileOK(AutoName)Then Begin
  If AskBox('R\ecup\eration','Un mod\gle non enregistr\e a \et\e trouv\e.|Le r\ecup\erer ?',1)=1 Then Begin
   OpenPath(AutoName); DocFile:=''; Modified:=True;
  End
  Else AutoClear;
 End;
 If FullRedraw Then Begin RedrawAll; FullRedraw:=False; End;
 LastAuto:=Ticks;
 MainLoop;
 Cleanup;
 Dummy:=WinDestroyWindow(Frame);
END.
