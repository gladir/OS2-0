{ @author: Sylvain Maltais (support@gladir.com)
  @created: 2026
  @website(https://www.gladir.com/clonedraw)
  @website(https://www.gladir.com/os2-0)
  @abstract(Target: OS2PC -COS2)
  @description: PSP - PhotoEditor, logiciel de retouche d'images (clone
                simplifie d'Adobe Photoshop) pour le Presentation Manager
                d'OS2-Zero (dossier Productivite du bureau).
}

{ Portage vers OS2-Zero (OS2PC -COS2) de PSP.PAS du depot CloneDRAW : tout
  le traitement d'image est conserve (calques, outils de dessin, selection,
  trace vectoriel, annuler, filtres, rotation et taille de l'image, flou
  directionnel, nettete, toutes les fonctions 3D : calques 3D OBJ/STL,
  extrusions, maillages, groupes, sol, peinture de textures, UV, coupe,
  simplification, rendu, impression 3D, panorama) ainsi que les formats de
  fichiers (BMP, DIB, GIF, JPEG, PNG/APNG, PCX, PSD, TGA, PPM, BGX, ARW,
  CR2, CUR ; ecriture BMP, PSD, TGA, PPM). Pour OS/2, l'interface dessinee
  par la version DOS est remplacee par les composants de Presentation
  Manager :
   - fenetre de PM avec barre de titre, bordure de redimensionnement et la
     barre de menus de PM (Fichier, Edition, Image, Calque, Selection,
     Filtre, 3D, Affichage, Fenetre, Aide), menu contextuel de PM sur
     l'image ;
   - boite a outils de 24 boutons poussoirs de PM (icones de la version
     DOS), barre d'options avec des champs de saisie (taille du pinceau,
     zoom) et des boutons, panneau Calques (liste de PM, case Visible,
     boutons), nuancier, barre d'etat ;
   - boites communes de PM : messages et questions (WinMessageBox), saisie,
     information sur le fichier, ouvrir et enregistrer sous (liste des
     repertoires et des fichiers, types de fichier), A propos ;
   - les boites specialisees (rotation, taille de l'image, flou, nettete et
     les boites 3D) s'ouvrent dans un cadre de PM ; leurs boutons, cases a
     cocher et champs de saisie sont des controles de PM (voir la couche
     "boite hote" plus bas).
  L'image et les apercus sont dessines par le code de la version DOS dans
  des images en memoire, montrees par GpiDrawBits.

  Parametres : PSP [image]        ouvre une image au demarrage
               PSP /TEST          essais automatiques (resultats sur COM1)
               PSP /TEST2         essais des boites specialisees dans PM (COM1)
               PSP /?             aide

  En-tete de la version d'origine : }


{ @author: Sylvain Maltais (support@gladir.com)
  @created: 2026
  @version: 1.00
  @website(https://www.gladir.com/clonedraw)
  @abstract(Target: Turbo Pascal 7, Free Pascal)
  @description(Clone simplifie d'Adobe Photoshop, inspire de PAINT.PAS.
   Interface signature de Photoshop : fond gris fonce, barre d'outils
   verticale a gauche, panneau Calques a droite, barre d'options sous
   le menu, canvas central avec damier de transparence.
   Outils : Deplacement, Rectangle de selection, Lasso, Baguette magique,
   Recadrage, Pipette, Pinceau, Tampon, Pinceau historique, Gomme,
   Degrade, Pot de peinture, Flou, Densite-, Plume, Texte, Selection
   tracee, Forme, Main, Loupe. Save/Load BMP. Calques en memoire
   (jusqu'a 8). Undo/Redo simplifies. Filtres : Inverser, Niveaux de
   gris, Lumiere+, Lumiere-, Flou simple, Nettete.)
}

Program PSP;

{$R-,S-,I-}
{$A-}
{$IFDEF FPC}
 {$MODE TP}
 {$Q-}
 {$R-}
{$ENDIF}

Var
 MaxColors: Boolean;      { -maxcolors : nombre maximal de couleurs (Free Pascal seulement) }
 TrueMode: Boolean;       { Mode graphique en couleurs directes (RGB) }
 UiRGB: Array[0..15] Of LongInt;

Const
 UiPal: Array[0..15, 0..2] Of Byte = (
  (0,0,0), (0,0,170), (0,170,0), (0,170,170),
  (170,0,0), (170,0,170), (170,85,0), (170,170,170),
  (85,85,85), (85,85,255), (85,255,85), (85,255,255),
  (255,85,85), (255,85,255), (255,255,85), (255,255,255));


{ API HTTPS declaree localement, sans unite Windows. }
{ OS2-Zero : pas d'envoi natif vers Sketchfab (WinINet de Windows) }
{$IFDEF SKETCH_NATIVE}
{$PUSH}{$PACKRECORDS C}
Type TSketchInternetBuffer=Record
 Size:LongWord;Next:Pointer;Header:PChar;HeaderLength,HeaderTotal:LongWord;
 Buffer:Pointer;BufferLength,BufferTotal,OffsetLow,OffsetHigh:LongWord;
End;
{$POP}
Function SFInternetOpen(Agent:PChar;Access:LongWord;Proxy,Bypass:PChar;
 Flags:LongWord):Pointer;StdCall;External 'wininet.dll' Name 'InternetOpenA';
Function SFInternetConnect(H:Pointer;Host:PChar;Port:Word;User,Pass:PChar;
 Service,Flags:LongWord;Context:PtrUInt):Pointer;StdCall;
 External 'wininet.dll' Name 'InternetConnectA';
Function SFHttpOpen(H:Pointer;Verb,Path,Version,Referer:PChar;
 Accept:Pointer;Flags:LongWord;Context:PtrUInt):Pointer;StdCall;
 External 'wininet.dll' Name 'HttpOpenRequestA';
Function SFSetOption(H:Pointer;Option:LongWord;Data:Pointer;
 Size:LongWord):LongBool;StdCall;
 External 'wininet.dll' Name 'InternetSetOptionA';
Function SFSend(H:Pointer;Input,Output:Pointer;Flags:LongWord;
 Context:PtrUInt):LongBool;StdCall;
 External 'wininet.dll' Name 'HttpSendRequestExA';
Function SFWrite(H:Pointer;Data:Pointer;Size:LongWord;
 Var Written:LongWord):LongBool;StdCall;
 External 'wininet.dll' Name 'InternetWriteFile';
Function SFEnd(H:Pointer;Output:Pointer;Flags:LongWord;
 Context:PtrUInt):LongBool;StdCall;
 External 'wininet.dll' Name 'HttpEndRequestA';
Function SFQuery(H:Pointer;Info:LongWord;Data:Pointer;
 Var Size,Index:LongWord):LongBool;StdCall;
 External 'wininet.dll' Name 'HttpQueryInfoA';
Function SFRead(H:Pointer;Data:Pointer;Size:LongWord;
 Var Count:LongWord):LongBool;StdCall;
 External 'wininet.dll' Name 'InternetReadFile';
Function SFClose(H:Pointer):LongBool;StdCall;
 External 'wininet.dll' Name 'InternetCloseHandle';
Function SFLastError:LongWord;StdCall;
 External 'kernel32.dll' Name 'GetLastError';
Function SFOpenURL(Window:Pointer;Operation,FileName,Parameters,
 Directory:PChar;Show:LongInt):PtrInt;StdCall;
 External 'shell32.dll' Name 'ShellExecuteA';
{$ENDIF}

Const
 VERSION_MAJOR = 1;
 VERSION_MINOR = 0;
 PROGRAM_NAME = 'PSP - PhotoEditor';

 MENUBAR_HEIGHT  = 16;
 OPTIONSBAR_H    = 22;
 TOOLBAR_WIDTH   = 56;
 LAYERS_WIDTH    = 110;
 SWATCHES_HEIGHT = 24;
 LAYER_FOOTER_H  = 18;
 STATUSBAR_HEIGHT= 16;

 UI_BG_DARK   = 8;
 UI_BG_PANEL  = 7;
 UI_HILITE    = 15;
 UI_SHADOW    = 0;
 UI_TEXT      = 0;
 UI_TEXT_LITE = 15;
 UI_ACCENT    = 9;
 UI_ICON      = 0;

 MAX_TOOLS    = 24;
 TOOL_MOVE     = 0;
 TOOL_MARQUEE  = 1;
 TOOL_LASSO    = 2;
 TOOL_WAND     = 3;
 TOOL_CROP     = 4;
 TOOL_PICKER   = 5;
 TOOL_BRUSH    = 6;
 TOOL_STAMP    = 7;
 TOOL_HISTBR   = 8;
 TOOL_ERASER   = 9;
 TOOL_GRAD     = 10;
 TOOL_FILL     = 11;
 TOOL_BLUR     = 12;
 TOOL_BURN     = 13;
 TOOL_PEN      = 14;
 TOOL_TEXT     = 15;
 TOOL_PATHSEL  = 16;
 TOOL_SHAPE    = 17;
 TOOL_HAND     = 18;
 TOOL_ZOOM     = 19;
 TOOL_PENCIL   = 20;
 TOOL_LINE     = 21;
 TOOL_RECT     = 22;
 TOOL_ELLIPSE  = 23;

 MENU_FILE    = 0;
 MENU_EDIT    = 1;
 MENU_IMAGE   = 2;
 MENU_LAYER   = 3;
 MENU_SELECT  = 4;
 MENU_FILTER  = 5;
 MENU_3D      = 6;
 MENU_VIEW    = 7;
 MENU_WINDOW  = 8;
 MENU_HELP    = 9;
 NUM_MENUS    = 10;

 MAX_LAYERS   = 8;
 MAX_UNDO_LEVELS = 4;
 BMP_SIGNATURE = $4D42;

 VGA_R: Array[0..15] of Byte =
   (  0,   0,   0,   0, 168, 168, 168, 168,  84,  84,  84,  84, 252, 252, 252, 252);
 VGA_G: Array[0..15] of Byte =
   (  0,   0, 168, 168,   0,   0,  84, 168,  84,  84, 252, 252,  84,  84, 252, 252);
 VGA_B: Array[0..15] of Byte =
   (  0, 168,   0, 168,   0, 168,   0, 168,  84, 252,  84, 252,  84, 252,  84, 252);

Type
 TPoint = Record X, Y: Integer; End;
 TRect  = Record L, T, R, B: Integer; End;

 TBMPFileHeader = Packed Record
  bfType: Word;
  bfSize: LongInt;
  bfReserved1, bfReserved2: Word;
  bfOffBits: LongInt;
 End;

 TBMPInfoHeader = Packed Record
  biSize: LongInt;
  biWidth, biHeight: LongInt;
  biPlanes, biBitCount: Word;
  biCompression, biSizeImage: LongInt;
  biXPelsPerMeter, biYPelsPerMeter: LongInt;
  biClrUsed, biClrImportant: LongInt;
 End;

 TRGBQuad = Packed Record Blue, Green, Red, Reserved: Byte; End;

 PByteArr = ^TByteArr;
 TByteArr = Array[0..16777215] of Byte;

 { Geometrie 3D immutable partagee par les calques et l'historique. }
 TMeshVector=Record X,Y,Z:Single;End;
 TMeshTriangle=Record A,B,C:LongInt;End;
 TMeshVertices=Array[0..119999] Of TMeshVector;
 TMeshTriangles=Array[0..39999] Of TMeshTriangle;
 PMeshVertices=^TMeshVertices;PMeshTriangles=^TMeshTriangles;
 TMeshOptions=Record
  RX,RY,RZ,Scale,OffsetX,OffsetY,Mode,Color:Integer;
  FaceFilter,Lighting:Byte;
  FaceFirst,FaceLast,FaceTotal:LongInt;
  Perspective,Cull,Dither:Boolean;
 End;
 TUVPoint=Record U,V:Single;End;
 TUVMap=Array[0..119999] Of TUVPoint;
 PUVMap=^TUVMap;
 TMesh=Record
  References,VertexCount,TriangleCount,SourceSize,Groups,Materials:LongInt;
  Vertices:PMeshVertices;Triangles:PMeshTriangles;
  UV:PUVMap;
  Minimum,Maximum:TMeshVector;
  Source:String;Format:String[16];
 End;
 PMesh=^TMesh;
 TPaintFalloff=Record
  Configured,Smooth:Boolean;
  LowAngle,HighAngle,Opacity,Ink:Byte;
 End;
 TLayer = Record
  Falloff:TPaintFalloff;
  Mesh:PMesh;
  MeshOptions:TMeshOptions;
  Group3D:Byte;
  Group3DName:String[20];
  Name: String[20];
  Visible: Boolean;
  Opacity: Byte;
  Pixels: PByteArr;
  Used: Boolean;
 End;

 TVectorPoint=Record X,Y:Double;End;
 TVectorPath=Record
  Count:Integer;Closed:Boolean;Points:Array[0..127] Of TVectorPoint;
 End;
 TRotationUndo = Record
  Path:TVectorPath;PathPoint:Integer;
  Saved:Array[0..MAX_LAYERS-1] Of TLayer;
  Width,Height,Count,Active:Integer;
  Modified,Selection:Boolean;
  DPI:Double;Brush:Byte;
  Rect:TRect;
 End;
 PRotationUndo=^TRotationUndo;

 TMenuItem = Record
  Caption: String[28];
  Shortcut: String[16];
  Separator: Boolean;
 End;

 TMenu = Record
  Title: String[12];
  X, Width: Integer;
  ItemCount: Byte;
  Items: Array[0..47] of TMenuItem;
 End;

 TToolDef = Record
  Name: String[20];
  Hint: String[28];
 End;

Var
 GraphDriver, GraphMode: Integer;
 MaxScreen: Boolean;
 ScreenWidth, ScreenHeight: Integer;
 Running: Boolean;
 FD_ModelMode:Boolean;

 MouseX, MouseY, MouseButtons: Integer;
 OldMouseX, OldMouseY, OldMouseButtons: Integer;
 MouseVisible: Boolean;

 CurrentTool: Byte;
 BrushSize: Byte;
 FgColor, BgColor: Byte;
 Tools: Array[0..MAX_TOOLS-1] of TToolDef;
 ToolTipVisible:Boolean;
 ToolTipCandidate,ToolTipX,ToolTipY:Integer;
 ToolTipStarted:LongInt;
 ToolTipPixels:Array[0..32767] Of Byte;

 Menus: Array[0..NUM_MENUS-1] of TMenu;
 MenuActive: Boolean;
 ActiveMenu, ActiveMenuItem: Integer;

 ImgW, ImgH: Integer;
 ImageDPI:Double;
 CanvasX, CanvasY: Integer;
 CanvasW, CanvasH: Integer;
 ZoomLevel: Integer;
 ImageModified: Boolean;
 CurrentFileName: String;

 Layers: Array[0..MAX_LAYERS-1] of TLayer;
 WorkingPath:TVectorPath;WorkingPathSelected:Integer;
 LayerCount: Integer;
 ActiveLayer: Integer;

 SelectionActive: Boolean;
 SelectionRect: TRect;

 Drawing: Boolean;
 StartX, StartY, EndX, EndY: Integer;

 PreviewActive: Boolean;
 PrevX1, PrevY1, PrevX2, PrevY2: Integer;
 PrevTool: Integer;

 BatchDrawing: Boolean;

 UndoBuffers: Array[0..MAX_UNDO_LEVELS-1] of PByteArr;
 UndoCount: Integer;
 UndoSizes:Array[0..MAX_UNDO_LEVELS-1] Of LongInt;
 UndoLayer:Array[0..MAX_UNDO_LEVELS-1] Of Integer;
 RotationUndo:Array[0..MAX_UNDO_LEVELS-1] Of PRotationUndo;

 Swatches: Array[0..15] of Byte;

{ ============================================================
   Utilitaires
  ============================================================ }

Function Min(A, B: Integer): Integer;
Begin If A<B Then Min:=A Else Min:=B; End;

Function Max(A, B: Integer): Integer;
Begin If A>B Then Max:=A Else Max:=B; End;

Function IntToStr(N: LongInt): String;
Var S: String; Begin Str(N, S); IntToStr:=S; End;

Function UpperStr(S: String): String;
Var I: Integer;
Begin
 For I:=1 To Length(S) Do
  If (S[I]>='a') And (S[I]<='z') Then S[I]:=Chr(Ord(S[I])-32);
 UpperStr:=S;
End;

Function ExtractExt(FN: String): String;
Var I: Integer; E: String;
Begin
 E:='';
 For I:=Length(FN) DownTo 1 Do
  If FN[I]='.' Then Begin E:=Copy(FN, I, 255); Break; End;
 ExtractExt:=UpperStr(E);
End;

{ ============================================================
   Souris
  ============================================================ }

{ ------------------------------------------------------------------ }
{ OS2-Zero : Graph, Crt et souris sur Presentation Manager            }
{ ------------------------------------------------------------------ }
{ La version DOS dessine toute son interface avec l'unite Graph et lit
  la souris et le clavier dans ses propres boucles. Pour OS2-Zero :
   - la zone de travail (l'image et son fond) est une fenetre enfant de
     PM qui montre une image en memoire (un octet par point, les seize
     couleurs de PhotoEditor) ; les routines de Graph utilisees par le
     programme (Line, Rectangle, Bar, Ellipse, Circle, FillEllipse,
     PutPixel, OutTextXY, styles de trait, mode XOR, SetViewPort) sont
     ecrites ici et dessinent dans cette image ; seules les zones
     modifiees sont recopiees par GpiDrawBits ;
   - une image auxiliaire (AuxB) sert aux icones des boutons de PM, a la
     palette de couleurs et aux illustrations des boites ;
   - les boites specialisees de la version DOS (rotation, taille de
     l'image, flou, nettete et toutes les boites 3D) gardent leur logique
     et leur dessin, mais s'ouvrent dans une vraie fenetre de dialogue de
     PM (cadre, barre de titre avec le titre de la boite, menu systeme) :
     c'est la "boite hote". Les boutons, cases a cocher et champs de
     saisie que la version DOS dessinait sont remplaces, au meme endroit,
     par des boutons poussoirs, des cases a cocher et des champs de
     saisie de PM ; un clic sur l'un d'eux est transmis a la boite comme
     le clic de souris qu'elle attend, et la frappe dans un champ de
     saisie lui est transmise comme les touches qu'elle lit ;
   - la souris (WM_MOUSEMOVE, WM_BUTTON*) et le clavier (WM_CHAR, traduit
     en codes de Crt.ReadKey) remplissent l'etat lu par
     GetMouseStateLocal, KeyPressed et ReadKey ; les commandes des menus
     et des boutons passent par une file de commandes.
  Le programme reste en un seul fichier : cette couche remplace les unites
  Graph, Crt et PtcMouse de la version Free Pascal. }

Const
 { constantes du BGI utilisees par le programme }
 EmptyFill=0; SolidFill=1;
 SolidLn=0; DottedLn=1; CenterLn=2; DashedLn=3; UserBitLn=4;
 NormWidth=1; ThickWidth=3;
 CopyPut=0; NormalPut=0; XORPut=1;
 DefaultFont=0; HorizDir=0; VertDir=1;
 grOk=0;

 { Presentation Manager }
 WM_CREATE=$0001; WM_SIZE=$0007; WM_COMMAND=$0020; WM_SYSCOMMAND=$0021; WM_PAINT=$0023;
 WM_TIMER=$0024; WM_CLOSE=$0029; WM_QUIT=$002A; WM_CONTROL=$0030; WM_VSCROLL=$0031;
 WM_HSCROLL=$0032; WM_INITMENU=$0033; WM_MENUEND=$0035; WM_MOUSEMOVE=$0070;
 WM_BUTTON1DOWN=$0071; WM_BUTTON1UP=$0072; WM_BUTTON1DBLCLK=$0073;
 WM_BUTTON2DOWN=$0074; WM_BUTTON2UP=$0075; WM_BUTTON2DBLCLK=$0076; WM_CHAR=$007A;
 FCF_TITLEBAR=1; FCF_SYSMENU=2; FCF_SIZEBORDER=8; FCF_MINBUTTON=$10; FCF_MAXBUTTON=$20;
 FCF_DLGBORDER=$100; FCF_TASKLIST=$800;
 HWND_DESKTOP=1; HWND_TOP=3;
 SWP_SIZE=1; SWP_MOVE=2; SWP_ZORDER=4; SWP_SHOW=8; SWP_HIDE=$10; SWP_ACTIVATE=$80;
 MIS_TEXT=1; MIS_SEPARATOR=4; MIS_SUBMENU=$10; MIA_CHECKED=$2000; MIA_DISABLED=$4000;
 MM_SETITEMATTR=$0192;
 MB_OK=0; MB_YESNO=4; MB_YESNOCANCEL=5; MB_ICONQUESTION=$10; MB_ICONEXCLAMATION=$20;
 MB_INFORMATION=$30; MB_MOVEABLE=$4000;
 MBID_CANCEL=2; MBID_YES=6; MBID_NO=7;
 KC_CHAR=1; KC_VIRTUALKEY=2; KC_SHIFT=8; KC_CTRL=$10; KC_ALT=$20; KC_KEYUP=$40;
 VK_BACKSPACE=$05; VK_TAB=$06; VK_BACKTAB=$07; VK_NEWLINE=$08; VK_ESC=$0F;
 VK_PAGEUP=$11; VK_PAGEDOWN=$12; VK_END=$13; VK_HOME=$14; VK_LEFT=$15; VK_UP=$16;
 VK_RIGHT=$17; VK_DOWN=$18; VK_INSERT=$1A; VK_DELETE=$1B; VK_ENTER=$1E; VK_F1=$20;
 PM_REMOVE=1;
 WC_BUTTON=$FFFF0003; WC_STATIC=$FFFF0005; WC_ENTRYFIELD=$FFFF0006; WC_LISTBOX=$FFFF0007;
 WC_SCROLLBAR=$FFFF0008;
 WS_VISIBLE=$80000000; WS_TABSTOP=$00020000; WS_GROUP=$00010000;
 BS_PUSHBUTTON=0; BS_CHECKBOX=1; BS_AUTOCHECKBOX=2; BS_DEFAULT=$0400;
 SS_TEXT=1;
 ES_AUTOSCROLL=4; ES_MARGIN=8; ES_READONLY=$40;
 EM_SETSEL=$0142; EM_SETTEXTLIMIT=$0143;
 BM_QUERYCHECK=$0124; BM_SETCHECK=$0125; BM_SETHILITE=$0123; BM_QUERYHILITE=$0122;
 BN_CLICKED=1;
 LM_INSERTITEM=$0161; LM_SETTOPINDEX=$0162; LM_SELECTITEM=$0164; LM_QUERYSELECTION=$0165;
 LM_DELETEALL=$016E;
 LN_SELECT=1; LN_ENTER=5;
 CLR_WHITE=-2; CLR_BLACK=-1; CLR_DARKGRAY=8; CLR_PALEGRAY=15; CLR_DARKBLUE=9;
 FID_MENU=$8005;
 { image auxiliaire (icones, palette, illustrations) }
 AUX_W=640; AUX_H=200;
 { boites hotes : image de chaque niveau (640 x 480) et partie montree }
 HOST_MAX=4; HB_W=640; HB_H=480; HB_L=3; HB_T=28; HB_R=3; HB_B=3; HC_MAX=64;
 HK_BTN=1; HK_CHK=2; HK_EF=3;
 ID_HCANV=90; ID_HC0=100;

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
Function WinSetPresParam(H,Id,Cb,P:LongInt):LongInt; External 'PMWIN';
Function GpiDrawBits(Hps,PBits,Pbmi,N,P,Rop,Fl:LongInt):LongInt; External 'PMGPI';
Function DosSleep(Ms:LongInt):LongInt; External 'DOSCALLS';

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
 Hab,Hmq,Frame,Client,Canv,PalWin,Dummy:LongInt;
 { image de la zone de travail : FbMaxW x FbMaxH allouee (taille de l'ecran),
   FbW x FbH visible (taille de la fenetre) ; lignes de bas en haut }
 Fb:PFbBuf;
 FbMaxW,FbMaxH,FbW,FbH:LongInt;
 AuxB:Array[0..AUX_W*AUX_H-1] of Byte;
 Bmi,BmiA,BmiH:Array[0..16+256*4-1] of Byte;
 { cible courante de Graph : 0 zone de travail, 1..HOST_MAX boite hote,
   -1 image auxiliaire }
 GBuf:PFbBuf;
 GStride,GRows,GW,GHt,GTgt,GBaseX,GBaseY:LongInt;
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
 TestMode:Boolean;
 { boites hotes }
 HostDepth,HostClsDone:LongInt;
 HFr,HCl,HCv,HX,HY,HW,HH,HCvW,HCvH,HMX,HMY,HMB,HLatch:Array[1..HOST_MAX] of LongInt;
 HDx1,HDy1,HDx2,HDy2,HPass,HGen,HPx1,HPy1,HPx2,HPy2,HcN:Array[1..HOST_MAX] of LongInt;
 HBuf:Array[1..HOST_MAX] of PFbBuf;
 HTitle:Array[1..HOST_MAX] of String[100];
 { controles de PM des boites hotes : niveau L, controle I -> L*HC_MAX+I }
 HcH,HcK,HcX1,HcY1,HcX2,HcY2,HcGen,HcVis,HcSt:Array[0..(HOST_MAX+1)*HC_MAX-1] of LongInt;
 HcCap:Array[0..(HOST_MAX+1)*HC_MAX-1] of String[80];
 { fonds blancs candidats a un champ de saisie (passe de dessin courante) }
 HEfN:LongInt;
 HEfX1,HEfY1,HEfX2,HEfY2:Array[0..15] of LongInt;

{ --- memoire et chaines a zero final --- }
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

{ fond gris (celui des boites) d'une case a cocher de PM }
Procedure GrayBg(H:LongInt);
Var C:LongInt;
Begin
 C:=$AAAAAA;
 If H<>0 Then Dummy:=WinSetPresParam(H,3,4,LongInt(@C));
End;

{ --- images et palette --- }

{ texte d'une ligne (Y depuis le haut) dans une zone de hauteur Hh }
Procedure PmText(Hps,Hh,X,Y:LongInt;S:String;Fg,Bg:LongInt);
Var Rc:Array[0..3] of LongInt;
Begin
 If S='' Then Exit;
 PutZ(LongInt(@TxtBuf),S);
 Rc[0]:=X; Rc[1]:=Hh-Y-16; Rc[2]:=X+Length(S)*8; Rc[3]:=Hh-Y;
 Dummy:=WinDrawText(Hps,Length(S),LongInt(@TxtBuf),LongInt(@Rc),Fg,Bg,0);
End;

{ --- images et palette (les seize couleurs de la version DOS, qui sont
  aussi celles de PM : le gris clair des boites est celui de PM) --- }

Procedure BmiHead(Var B;W,H:LongInt);
Begin
 FillChar(B,16,0);
 MemWrL(LongInt(@B),16); MemWrL(LongInt(@B)+4,W); MemWrL(LongInt(@B)+8,H);
 MemWrW(LongInt(@B)+12,1); MemWrW(LongInt(@B)+14,8);
End;

Procedure SetRGBPalette(I,R,G,B:LongInt);
Var A:LongInt;
Begin
 If(I<0)or(I>255)Then Exit;
 A:=16+I*4;
 Bmi[A]:=B And 255; Bmi[A+1]:=G And 255; Bmi[A+2]:=R And 255; Bmi[A+3]:=0;
 BmiA[A]:=B And 255; BmiA[A+1]:=G And 255; BmiA[A+2]:=R And 255; BmiA[A+3]:=0;
 BmiH[A]:=B And 255; BmiH[A+1]:=G And 255; BmiH[A+2]:=R And 255; BmiH[A+3]:=0;
End;

Procedure InitBmi;
Var I:LongInt;
Begin
 FillChar(Bmi,SizeOf(Bmi),0); FillChar(BmiA,SizeOf(BmiA),0); FillChar(BmiH,SizeOf(BmiH),0);
 BmiHead(Bmi,FbMaxW,FbMaxH);
 BmiHead(BmiA,AUX_W,AUX_H);
 BmiHead(BmiH,HB_W,HB_H);
 For I:=0 To 15 Do SetRGBPalette(I,UiPal[I,0],UiPal[I,1],UiPal[I,2]);
 For I:=16 To 255 Do SetRGBPalette(I,UiPal[7,0],UiPal[7,1],UiPal[7,2]);
End;

{ --- cible de Graph --- }

Procedure TargetMain;
Begin
 GBuf:=Fb; GStride:=FbMaxW; GRows:=FbMaxH; GW:=FbW; GHt:=FbH; GMain:=True; GTgt:=0;
 GBaseX:=0; GBaseY:=0;
 VOX:=0; VOY:=0; ClipX1:=0; ClipY1:=0; ClipX2:=GW-1; ClipY2:=GHt-1;
End;

Procedure TargetAux(W,H:LongInt);
Begin
 If W>AUX_W Then W:=AUX_W;
 If H>AUX_H Then H:=AUX_H;
 GBuf:=PFbBuf(@AuxB); GStride:=AUX_W; GRows:=AUX_H; GW:=W; GHt:=H; GMain:=False; GTgt:=-1;
 GBaseX:=0; GBaseY:=0;
 VOX:=0; VOY:=0; ClipX1:=0; ClipY1:=0; ClipX2:=W-1; ClipY2:=H-1;
End;

{ boite hote L : les coordonnees de l'ecran de la version DOS (640 x 480)
  sont ramenees au coin de la boite (HX, HY) }
Procedure TargetHost(L:LongInt);
Begin
 GBuf:=HBuf[L]; GStride:=HB_W; GRows:=HB_H; GW:=HW[L]+1; GHt:=HH[L]+1; GMain:=False; GTgt:=L;
 If GW>HB_W Then GW:=HB_W;
 If GHt>HB_H Then GHt:=HB_H;
 GBaseX:=HX[L]; GBaseY:=HY[L];
 VOX:=-GBaseX; VOY:=-GBaseY; ClipX1:=0; ClipY1:=0; ClipX2:=GW-1; ClipY2:=GHt-1;
End;

{ cible normale : la boite hote du dessus, sinon la zone de travail }
Procedure TargetCur;
Begin
 If HostDepth>0 Then TargetHost(HostDepth) Else TargetMain;
End;

Procedure GTouch(X1,Y1,X2,Y2:LongInt);
Var L:LongInt;
Begin
 If GTgt<0 Then Exit;
 If X1<0 Then X1:=0;
 If Y1<0 Then Y1:=0;
 If X2>GW-1 Then X2:=GW-1;
 If Y2>GHt-1 Then Y2:=GHt-1;
 If(X2<X1)or(Y2<Y1)Then Exit;
 If GTgt=0 Then Begin
  If DirtyX1<0 Then Begin
   DirtyX1:=X1; DirtyY1:=Y1; DirtyX2:=X2; DirtyY2:=Y2;
  End
   Else Begin
    If X1<DirtyX1 Then DirtyX1:=X1;
    If Y1<DirtyY1 Then DirtyY1:=Y1;
    If X2>DirtyX2 Then DirtyX2:=X2;
    If Y2>DirtyY2 Then DirtyY2:=Y2;
   End;
  Exit;
 End;
 L:=GTgt;
 If HDx1[L]<0 Then Begin
  HDx1[L]:=X1; HDy1[L]:=Y1; HDx2[L]:=X2; HDy2[L]:=Y2;
 End
  Else Begin
   If X1<HDx1[L] Then HDx1[L]:=X1;
   If Y1<HDy1[L] Then HDy1[L]:=Y1;
   If X2>HDx2[L] Then HDx2[L]:=X2;
   If Y2>HDy2[L] Then HDy2[L]:=Y2;
  End;
 { rectangle redessine pendant la passe de dessin en cours }
 If HPass[L]>0 Then Begin
  If HPx1[L]<0 Then Begin
   HPx1[L]:=X1; HPy1[L]:=Y1; HPx2[L]:=X2; HPy2[L]:=Y2;
  End
   Else Begin
    If X1<HPx1[L] Then HPx1[L]:=X1;
    If Y1<HPy1[L] Then HPy1[L]:=Y1;
    If X2>HPx2[L] Then HPx2[L]:=X2;
    If Y2>HPy2[L] Then HPy2[L]:=Y2;
   End;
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

{ copie de l'image de la zone de travail (rectangle X1..X2, Y1..Y2 compte
  depuis le haut) dans sa fenetre }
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
Procedure BlitAux(Hps,WinH,DX,DY,W,H,SX,SY:LongInt);
Var P:Array[0..7] of LongInt;
Begin
 If(W<=0)or(H<=0)Then Exit;
 P[0]:=DX; P[1]:=WinH-DY-H; P[2]:=DX+W; P[3]:=WinH-DY;
 P[4]:=SX; P[5]:=AUX_H-SY-H; P[6]:=SX+W; P[7]:=AUX_H-SY;
 Dummy:=GpiDrawBits(Hps,LongInt(@AuxB),LongInt(@BmiA),4,LongInt(@P),$CC,0);
End;

{ copie de l'image de la boite hote L dans sa fenetre (rectangle de la
  fenetre X1..X2, Y1..Y2 compte depuis le haut) }
Procedure BlitHost(Hps,L,X1,Y1,X2,Y2:LongInt);
Var P:Array[0..7] of LongInt;
Begin
 If X1<0 Then X1:=0;
 If Y1<0 Then Y1:=0;
 If X2>HCvW[L]-1 Then X2:=HCvW[L]-1;
 If Y2>HCvH[L]-1 Then Y2:=HCvH[L]-1;
 If(X2<X1)or(Y2<Y1)Then Exit;
 P[0]:=X1; P[1]:=HCvH[L]-1-Y2; P[2]:=X2+1; P[3]:=HCvH[L]-Y1;
 P[4]:=X1+HB_L; P[5]:=HB_H-1-(Y2+HB_T); P[6]:=X2+1+HB_L; P[7]:=HB_H-(Y1+HB_T);
 Dummy:=GpiDrawBits(Hps,LongInt(HBuf[L]),LongInt(@BmiH),4,LongInt(@P),$CC,0);
End;

{ fait paraitre ce qui a ete dessine : la zone de travail est recopiee
  tout de suite ; la boite hote est invalidee (PM la redessine, puis ses
  boutons et ses champs qui sont par-dessus) }
Procedure FlushScreen;
Var Hps,L,Y1,Y2:LongInt;
    Rc:Array[0..3] of LongInt;
Begin
 If(DirtyX1>=0)and(Canv<>0)Then Begin
  Hps:=WinGetPS(Canv);
  If Hps<>0 Then Begin
   BlitFb(Hps,DirtyX1,DirtyY1,DirtyX2,DirtyY2);
   Dummy:=WinReleasePS(Hps);
  End;
  DirtyX1:=-1;
 End;
 For L:=1 To HostDepth Do
  If(HDx1[L]>=0)and(HCv[L]<>0)Then Begin
   Y1:=HDy1[L]-HB_T; Y2:=HDy2[L]-HB_T;
   Rc[0]:=HDx1[L]-HB_L; Rc[2]:=HDx2[L]-HB_L+1;
   Rc[1]:=HCvH[L]-1-Y2; Rc[3]:=HCvH[L]-Y1;
   If(Rc[2]>0)and(Rc[3]>0)Then Dummy:=WinInvalidateRect(HCv[L],LongInt(@Rc),0);
   HDx1[L]:=-1;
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
 X1:=X1-GBaseX; Y1:=Y1-GBaseY; X2:=X2-GBaseX; Y2:=Y2-GBaseY;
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
 GTouch(Min(X1,X2)-1,Min(Y1,Y2)-1,Max(X1,X2)+1,Max(Y1,Y2)+1);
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
 { boite hote : un fond blanc de la hauteur d'une ligne de saisie peut
   etre un champ de saisie (si un texte y est ecrit) }
 If(GTgt>0)and(GFillStyle<>EmptyFill)and(GFillColor=15)and(X2-X1>=24)and
   (Y2-Y1>=14)and(Y2-Y1<=26)Then Begin
  T:=0;
  While(T<HEfN)and Not((HEfX1[T]=X1)and(HEfY1[T]=Y1))Do Inc(T);
  If T=HEfN Then Begin
   If HEfN<16 Then Inc(HEfN) Else T:=15;
  End;
  HEfX1[T]:=X1; HEfY1[T]:=Y1; HEfX2[T]:=X2; HEfY2[T]:=Y2;
 End;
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

Procedure HostText(X,Y:LongInt;S:String); Forward;

Procedure OutTextXY(X,Y:LongInt;S:String);
Var I,R,K,B,Cx,Cy,N:LongInt;
Begin
 X:=X+VOX; Y:=Y+VOY;
 If(GTgt>0)and(GTextDir<>VertDir)Then Begin
  HostText(X,Y,S);
  If Y<HB_T Then Exit;
 End;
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

Function TextHeight(S:String):LongInt;
Begin
 TextHeight:=8;
End;


{ --- Crt emule : clavier --- }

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
   VK_BACKTAB:K:=256+15;
   VK_UP:K:=256+72;
   VK_DOWN:K:=256+80;
   VK_LEFT:K:=256+75;
   VK_RIGHT:K:=256+77;
   VK_HOME:K:=256+71;
   VK_END:K:=256+79;
   VK_PAGEUP:K:=256+73;
   VK_PAGEDOWN:K:=256+81;
   VK_INSERT:K:=256+82;
   VK_DELETE:K:=256+83;
  End;
  { F1 a F9 (F10 reste a PM : barre de menus), F12 }
  If(Vk>=VK_F1)and(Vk<=VK_F1+8)and((Fl And(KC_ALT Or KC_CTRL Or KC_SHIFT))=0)Then
   K:=256+59+Vk-VK_F1;
  If(Vk=VK_F1+11)and((Fl And(KC_ALT Or KC_CTRL Or KC_SHIFT))=0)Then K:=256+134;
 End;
 If(K<0)and((Fl And KC_ALT)=0)and((Fl And KC_CHAR)<>0)and(Ch>0)and(Ch<256)Then Begin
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
 If PendScan=0 Then Begin
  FlushScreen;
  PumpMessages;
 End;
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

{ fenetre de la zone de travail : l'image, la souris et le clavier }
Function CanvasProc(H,Msg,Mp1,Mp2:LongInt):LongInt;
Var Hps:LongInt;
    K:LongInt;
Begin
 CanvasProc:=0;
 Case Msg Of
  WM_PAINT:Begin
   Hps:=WinBeginPaint(H,0,0);
   BlitFb(Hps,0,0,FbW-1,FbH-1);
   Dummy:=WinEndPaint(Hps);
  End;
  WM_MOUSEMOVE:Begin
   EvMX:=S16(Lo16(Mp1)); EvMY:=FbH-1-S16(Hi16(Mp1));
   CanvasProc:=WinDefWindowProc(H,Msg,Mp1,Mp2);
  End;
  WM_BUTTON1DOWN,WM_BUTTON1DBLCLK,WM_BUTTON2DOWN,WM_BUTTON2DBLCLK:Begin
   EvMX:=S16(Lo16(Mp1)); EvMY:=FbH-1-S16(Hi16(Mp1));
   If(Msg=WM_BUTTON1DOWN)or(Msg=WM_BUTTON1DBLCLK)Then K:=1 Else K:=2;
   EvMB:=EvMB Or K; MLatch:=MLatch Or K;
   Dummy:=WinSetFocus(HWND_DESKTOP,H);
   Dummy:=WinSetCapture(HWND_DESKTOP,H);
   CanvasProc:=1;
  End;
  WM_BUTTON1UP,WM_BUTTON2UP:Begin
   EvMX:=S16(Lo16(Mp1)); EvMY:=FbH-1-S16(Hi16(Mp1));
   If Msg=WM_BUTTON1UP Then EvMB:=EvMB And 2 Else EvMB:=EvMB And 1;
   If EvMB=0 Then Dummy:=WinSetCapture(HWND_DESKTOP,0);
   CanvasProc:=1;
  End;
  WM_CHAR:Begin
   K:=KeyCode(Mp1,Mp2);
   If K>=0 Then Begin
    KeyPush(K);
    CanvasProc:=1;
   End
    Else CanvasProc:=WinDefWindowProc(H,Msg,Mp1,Mp2);
  End;
 Else
  CanvasProc:=WinDefWindowProc(H,Msg,Mp1,Mp2);
 End;
End;

{ ------------------------------------------------------------------ }
{ Boites hotes : les boites de la version DOS dans un cadre de PM      }
{ ------------------------------------------------------------------ }
{ HostOpen(X, Y, W, H) est appele par chaque boite specialisee apres le
  calcul de sa position (X, Y) sur l'ecran de 640 x 480 de la version
  DOS : la boite est dessinee dans une image a elle (HBuf), dont la
  partie interieure (sans le bandeau de titre ni le relief dessines par
  la version DOS) est montree dans une fenetre de PM ; le texte blanc du
  bandeau devient le titre du cadre. HostClose detruit le cadre. Les
  boites peuvent s'imbriquer (une boite ouverte depuis une autre).

  Chaque passe de dessin de la boite est encadree par HideMouseCursor et
  ShowMouseCursor : les boutons, cases et champs dessines pendant la
  passe sont crees (ou mis a jour) comme controles de PM ; ceux qui ne
  sont plus dessines dans la partie redessinee sont caches (une liste
  deroulante dessinee par-dessus, par exemple). }

Function HostLevelOf(H:LongInt):LongInt;
Var L:LongInt;
Begin
 HostLevelOf:=0;
 For L:=1 To HostDepth Do
  If(HCl[L]=H)or(HCv[L]=H)Then Begin HostLevelOf:=L; Exit; End;
End;

Function HcLevelOf(H:LongInt;Var I:LongInt):LongInt;
Var L,K:LongInt;
Begin
 HcLevelOf:=0;
 For L:=1 To HostDepth Do
  For K:=0 To HcN[L]-1 Do
   If HcH[L*HC_MAX+K]=H Then Begin I:=K; HcLevelOf:=L; Exit; End;
End;

{ clic de souris transmis a la boite L au point (X, Y) de l'ecran DOS }
Procedure HostClick(L,X,Y:LongInt);
Begin
 HMX[L]:=X; HMY[L]:=Y; HLatch[L]:=1;
End;

{ clic au centre du controle I de la boite L }
Procedure HcClick(L,I:LongInt);
Var J:LongInt;
Begin
 J:=L*HC_MAX+I;
 If HcK[J]=HK_CHK Then HostClick(L,HX[L]+HcX1[J]+6,HY[L]+HcY1[J]+6)
  Else HostClick(L,HX[L]+(HcX1[J]+HcX2[J]) Div 2,HY[L]+(HcY1[J]+HcY2[J]) Div 2);
End;

Function HostCanvasProc(H,Msg,Mp1,Mp2:LongInt):LongInt;
Var Hps,L,K,X,Y:LongInt;
    Rc:Array[0..3] of LongInt;
Begin
 HostCanvasProc:=0;
 L:=HostLevelOf(H);
 If L=0 Then Begin
  HostCanvasProc:=WinDefWindowProc(H,Msg,Mp1,Mp2);
  Exit;
 End;
 Case Msg Of
  WM_PAINT:Begin
   Rc[0]:=0; Rc[1]:=0; Rc[2]:=0; Rc[3]:=0;
   Hps:=WinBeginPaint(H,0,LongInt(@Rc));
   If(Rc[2]>Rc[0])and(Rc[3]>Rc[1])Then
    BlitHost(Hps,L,Rc[0],HCvH[L]-Rc[3],Rc[2]-1,HCvH[L]-1-Rc[1])
   Else BlitHost(Hps,L,0,0,HCvW[L]-1,HCvH[L]-1);
   Dummy:=WinEndPaint(Hps);
  End;
  WM_MOUSEMOVE,WM_BUTTON1DOWN,WM_BUTTON1DBLCLK,WM_BUTTON2DOWN,WM_BUTTON2DBLCLK,
  WM_BUTTON1UP,WM_BUTTON2UP:Begin
   X:=S16(Lo16(Mp1)); Y:=HCvH[L]-1-S16(Hi16(Mp1));
   HMX[L]:=HX[L]+HB_L+X; HMY[L]:=HY[L]+HB_T+Y;
   Case Msg Of
    WM_MOUSEMOVE:HostCanvasProc:=WinDefWindowProc(H,Msg,Mp1,Mp2);
    WM_BUTTON1DOWN,WM_BUTTON1DBLCLK,WM_BUTTON2DOWN,WM_BUTTON2DBLCLK:Begin
     If(Msg=WM_BUTTON1DOWN)or(Msg=WM_BUTTON1DBLCLK)Then K:=1 Else K:=2;
     HMB[L]:=HMB[L] Or K; HLatch[L]:=HLatch[L] Or K;
     Dummy:=WinSetFocus(HWND_DESKTOP,H);
     Dummy:=WinSetCapture(HWND_DESKTOP,H);
     HostCanvasProc:=1;
    End;
   Else Begin
    If Msg=WM_BUTTON1UP Then HMB[L]:=HMB[L] And 2 Else HMB[L]:=HMB[L] And 1;
    If HMB[L]=0 Then Dummy:=WinSetCapture(HWND_DESKTOP,0);
    HostCanvasProc:=1;
   End;
   End;
  End;
  WM_CHAR:Begin
   K:=KeyCode(Mp1,Mp2);
   If K>=0 Then Begin KeyPush(K); HostCanvasProc:=1; End
    Else HostCanvasProc:=WinDefWindowProc(H,Msg,Mp1,Mp2);
  End;
 Else
  HostCanvasProc:=WinDefWindowProc(H,Msg,Mp1,Mp2);
 End;
End;

{ zone client du cadre : recoit les boutons et les cases de la boite }
Function HostClientProc(H,Msg,Mp1,Mp2:LongInt):LongInt;
Var L,I,K:LongInt;
    Rc:Array[0..3] of LongInt;
    Hps:LongInt;
Begin
 HostClientProc:=0;
 L:=HostLevelOf(H);
 Case Msg Of
  WM_PAINT:Begin
   Hps:=WinBeginPaint(H,0,0);
   Dummy:=WinQueryWindowRect(H,LongInt(@Rc));
   Dummy:=WinFillRect(Hps,LongInt(@Rc),CLR_PALEGRAY);
   Dummy:=WinEndPaint(Hps);
  End;
  WM_COMMAND,WM_CONTROL:Begin
   I:=Lo16(Mp1)-ID_HC0;
   If(L>0)and(I>=0)and(I<HcN[L])Then
    If(Msg=WM_COMMAND)or(Hi16(Mp1)=BN_CLICKED)Then Begin
     HcClick(L,I);
     If HcK[L*HC_MAX+I]<>HK_EF Then Dummy:=WinSetFocus(HWND_DESKTOP,HCv[L]);
    End;
  End;
  WM_CHAR:Begin
   K:=KeyCode(Mp1,Mp2);
   If K>=0 Then Begin KeyPush(K); HostClientProc:=1; End
    Else HostClientProc:=WinDefWindowProc(H,Msg,Mp1,Mp2);
  End;
  WM_CLOSE:KeyPush(27);
 Else
  HostClientProc:=WinDefWindowProc(H,Msg,Mp1,Mp2);
 End;
End;

{ champ de saisie d'une boite hote : la frappe va a la boite (qui
  redessine le champ), le clic choisit le champ dans la boite }
Function HostEfProc(H,Msg,Mp1,Mp2:LongInt):LongInt;
Var L,I,K:LongInt;
Begin
 L:=HcLevelOf(H,I);
 If L>0 Then Begin
  If Msg=WM_CHAR Then Begin
   K:=KeyCode(Mp1,Mp2);
   If K>=0 Then KeyPush(K);
   HostEfProc:=1;
   Exit;
  End;
  If(Msg=WM_BUTTON1DOWN)or(Msg=WM_BUTTON1DBLCLK)Then HcClick(L,I);
 End;
 HostEfProc:=WinSysClassProc(H,Msg,Mp1,Mp2);
End;

{ cree ou met a jour un controle de la boite du dessus ; X1..Y2 en
  coordonnees de l'image de la boite }
Procedure HostCtl(K,X1,Y1,X2,Y2:LongInt;Cap:String;St:LongInt);
Var L,I,J,Hw,PX,PY,PW,PH,Sty,Cls:LongInt;
Begin
 L:=HostDepth;
 If L=0 Then Exit;
 I:=0;
 While(I<HcN[L])and Not((HcK[L*HC_MAX+I]=K)and(HcX1[L*HC_MAX+I]=X1)and(HcY1[L*HC_MAX+I]=Y1))Do Inc(I);
 J:=L*HC_MAX+I;
 { position dans la zone client (la fenetre de l'image commence au point
   (HB_L, HB_T) de la boite) }
 PX:=X1-HB_L; PW:=X2-X1+1; PH:=Y2-Y1+1;
 If K=HK_CHK Then Begin
  PX:=X1-HB_L-1; PW:=22+Length(Cap)*8; PH:=16;
  If PX+PW>HCvW[L] Then PW:=HCvW[L]-PX;
  PY:=HCvH[L]-(Y1-2-HB_T)-PH;
 End
  Else PY:=HCvH[L]-(Y1-HB_T)-PH;
 If I=HcN[L] Then Begin
  If I>=HC_MAX Then Exit;
  Case K Of
   HK_BTN:Begin Cls:=WC_BUTTON; Sty:=BS_PUSHBUTTON; End;
   HK_CHK:Begin Cls:=WC_BUTTON; Sty:=BS_CHECKBOX; End;
  Else Begin Cls:=WC_ENTRYFIELD; Sty:=ES_AUTOSCROLL Or ES_MARGIN; End;
  End;
  Hw:=WinCreateWindow(HCl[L],Cls,OsZ(Cap),WS_VISIBLE Or Sty,PX,PY,PW,PH,HCl[L],HWND_TOP,ID_HC0+I,0,0);
  If Hw=0 Then Exit;
  Inc(HcN[L]);
  HcH[J]:=Hw; HcK[J]:=K; HcX1[J]:=X1; HcY1[J]:=Y1; HcCap[J]:=Cap; HcVis[J]:=1; HcSt[J]:=0;
  If K=HK_CHK Then GrayBg(Hw);
  If K=HK_EF Then Begin
   Dummy:=WinSendMsg(Hw,EM_SETTEXTLIMIT,250,0);
   Dummy:=WinSubclassWindow(Hw,LongInt(@HostEfProc));
  End;
 End
  Else Begin
   Hw:=HcH[J];
   If HcCap[J]<>Cap Then Begin
    HcCap[J]:=Cap;
    Dummy:=WinSetWindowText(Hw,OsZ(Cap));
   End;
   If(HcX2[J]<>X2)or(HcY2[J]<>Y2)or(HcVis[J]=0)Then
    Dummy:=WinSetWindowPos(Hw,0,PX,PY,PW,PH,SWP_SIZE Or SWP_MOVE Or SWP_SHOW);
   HcVis[J]:=1;
  End;
 HcX2[J]:=X2; HcY2[J]:=Y2;
 HcGen[J]:=HGen[L];
 If K=HK_CHK Then Begin
  If HcSt[J]<>St Then Dummy:=WinSendMsg(Hw,BM_SETCHECK,St,0);
 End
  Else If K=HK_BTN Then Begin
   If(WinSendMsg(Hw,BM_QUERYHILITE,0,0)<>0)<>(St<>0)Then Dummy:=WinSendMsg(Hw,BM_SETHILITE,St,0);
  End;
 HcSt[J]:=St;
End;

{ bouton de la version DOS : rectangle X1..Y2 (ecran DOS) }
Procedure HostButton(X1,Y1,X2,Y2:LongInt;Const Cap:String;On:Boolean);
Begin
 If HostDepth=0 Then Exit;
 HostCtl(HK_BTN,X1-HX[HostDepth],Y1-HY[HostDepth],X2-HX[HostDepth],Y2-HY[HostDepth],Cap,Ord(On));
End;

{ case a cocher : case de 12 x 12 au point (X, Y) de l'ecran DOS }
Procedure HostCheck(X,Y:LongInt;Const Cap:String;On:Boolean);
Begin
 If HostDepth=0 Then Exit;
 HostCtl(HK_CHK,X-HX[HostDepth],Y-HY[HostDepth],X-HX[HostDepth]+12,Y-HY[HostDepth]+12,Cap,Ord(On));
End;

{ texte ecrit dans la boite hote (X, Y dans l'image de la boite) : titre
  du bandeau ou texte d'un champ de saisie }
Procedure HostText(X,Y:LongInt;S:String);
Var L,T:LongInt;
Begin
 L:=GTgt;
 If(L<1)or(L<>HostDepth)Then Exit;
 If(Y<HB_T)and(Y>=3)and(GColor=15)and(X<40)Then Begin
  If(S<>'')and(S<>HTitle[L])Then Begin
   HTitle[L]:=S;
   Dummy:=WinSetWindowText(HFr[L],OsZ(S));
  End;
  Exit;
 End;
 For T:=HEfN-1 DownTo 0 Do
  If(X>=HEfX1[T])and(X<=HEfX2[T])and(Y>=HEfY1[T])and(Y<=HEfY2[T])Then Begin
   HostCtl(HK_EF,HEfX1[T],HEfY1[T],HEfX2[T],HEfY2[T],S,0);
   Exit;
  End;
End;

{ debut et fin d'une passe de dessin de la boite du dessus }
Procedure HostPassBegin;
Var L:LongInt;
Begin
 L:=HostDepth;
 If L=0 Then Exit;
 Inc(HPass[L]);
 If HPass[L]=1 Then Begin
  Inc(HGen[L]);
  HPx1[L]:=-1;
  HEfN:=0;
 End;
End;

Procedure HostPassEnd;
Var L,I,J:LongInt;
Begin
 L:=HostDepth;
 If(L=0)or(HPass[L]=0)Then Exit;
 Dec(HPass[L]);
 If HPass[L]>0 Then Exit;
 If HPx1[L]>=0 Then
  For I:=0 To HcN[L]-1 Do Begin
   J:=L*HC_MAX+I;
   If(HcGen[J]<>HGen[L])and(HcVis[J]<>0)and(HcX1[J]<=HPx2[L])and(HcX2[J]>=HPx1[L])and
     (HcY1[J]<=HPy2[L])and(HcY2[J]>=HPy1[L])Then Begin
    HcVis[J]:=0;
    Dummy:=WinSetWindowPos(HcH[J],0,0,0,0,0,SWP_HIDE);
   End;
  End;
 HEfN:=0;
 FlushScreen;
End;

Function HostRegister:LongInt;
Begin
 If HostClsDone=0 Then Begin
  HostClsDone:=1;
  Dummy:=WinRegisterClass(Hab,OsZ('PSPHOST'),LongInt(@HostClientProc),0,0);
  Dummy:=WinRegisterClass(Hab,OsZ('PSPHCANV'),LongInt(@HostCanvasProc),0,0);
 End;
 HostRegister:=1;
End;

Procedure HostOpen(X,Y,W,H:LongInt);
Var L,Fl,Fr,Cl,Sw,Sh,FX,FY,FW,FH:LongInt;
    Rc:Array[0..3] of LongInt;
Begin
 If(Hab=0)or(HostDepth>=HOST_MAX)Then Exit;
 Dummy:=HostRegister;
 L:=HostDepth+1;
 If W>HB_W-1 Then W:=HB_W-1;
 If H>HB_H-1 Then H:=HB_H-1;
 If HBuf[L]=Nil Then GetMem(HBuf[L],HB_W*HB_H);
 FillChar(HBuf[L]^,HB_W*HB_H,7);
 HX[L]:=X; HY[L]:=Y; HW[L]:=W; HH[L]:=H;
 HCvW[L]:=W-HB_L-HB_R+1; HCvH[L]:=H-HB_T-HB_B+1;
 HMX[L]:=-1; HMY[L]:=-1; HMB[L]:=0; HLatch[L]:=0;
 HDx1[L]:=-1; HPass[L]:=0; HGen[L]:=0; HcN[L]:=0; HPx1[L]:=-1;
 HTitle[L]:='PhotoEditor';
 Fl:=FCF_TITLEBAR Or FCF_SYSMENU Or FCF_DLGBORDER;
 Cl:=0;
 Fr:=WinCreateStdWindow(HWND_DESKTOP,0,LongInt(@Fl),OsZ('PSPHOST'),OsZ2(HTitle[L]),0,0,0,LongInt(@Cl));
 If Fr=0 Then Exit;
 HFr[L]:=Fr; HCl[L]:=Cl; HCv[L]:=0;
 HostDepth:=L;
 Rc[0]:=0; Rc[1]:=0; Rc[2]:=HCvW[L]; Rc[3]:=HCvH[L];
 Dummy:=WinCalcFrameRect(Fr,LongInt(@Rc),0);
 FW:=Rc[2]-Rc[0]; FH:=Rc[3]-Rc[1];
 Sw:=WinQuerySysValue(HWND_DESKTOP,20); Sh:=WinQuerySysValue(HWND_DESKTOP,21);
 FX:=(Sw-FW) Div 2; FY:=(Sh-FH) Div 2;
 If FX<0 Then FX:=0;
 If FY<0 Then FY:=0;
 HCv[L]:=WinCreateWindow(Cl,OsZ('PSPHCANV'),0,WS_VISIBLE,0,0,HCvW[L],HCvH[L],Cl,HWND_TOP,ID_HCANV,0,0);
 If L>1 Then Dummy:=WinEnableWindow(HFr[L-1],0)
  Else If Frame<>0 Then Dummy:=WinEnableWindow(Frame,0);
 Dummy:=WinSetWindowPos(Fr,HWND_TOP,FX,FY,FW,FH,SWP_SIZE Or SWP_MOVE Or SWP_ZORDER Or SWP_SHOW Or SWP_ACTIVATE);
 Dummy:=WinSetActiveWindow(HWND_DESKTOP,Fr);
 Dummy:=WinSetFocus(HWND_DESKTOP,HCv[L]);
 Dummy:=WinSetCapture(HWND_DESKTOP,0);
 EvMB:=0; MLatch:=0;
 If Not TestMode Then Begin KeyH:=KeyT; PendScan:=0; End;
 TargetHost(L);
End;

Procedure HostClose;
Var L:LongInt;
Begin
 L:=HostDepth;
 If L=0 Then Exit;
 Dummy:=WinSetCapture(HWND_DESKTOP,0);
 HDx1[L]:=-1;
 HostDepth:=L-1;
 If L>1 Then Begin
  Dummy:=WinEnableWindow(HFr[L-1],1);
  Dummy:=WinSetActiveWindow(HWND_DESKTOP,HFr[L-1]);
  Dummy:=WinSetFocus(HWND_DESKTOP,HCv[L-1]);
  HMB[L-1]:=0; HLatch[L-1]:=0;
 End
  Else If Frame<>0 Then Begin
   Dummy:=WinEnableWindow(Frame,1);
   Dummy:=WinSetActiveWindow(HWND_DESKTOP,Frame);
   If Canv<>0 Then Dummy:=WinSetFocus(HWND_DESKTOP,Canv);
  End;
 Dummy:=WinDestroyWindow(HFr[L]);
 HFr[L]:=0; HCl[L]:=0; HCv[L]:=0; HcN[L]:=0;
 EvMB:=0; MLatch:=0;
 TargetCur;
End;

{ --- souris de la version DOS --- }

Procedure InitMouseDriver;
Begin
 MouseVisible:=True;
End;

Procedure HideMouseCursor;
Begin
 HostPassBegin;
End;

Procedure ShowMouseCursor;
Begin
 HostPassEnd;
End;

{ position (ecran de la version DOS, ou zone de travail) et boutons }
Procedure GetMouseStateLocal(Var X,Y,B:Integer);
Var L:LongInt;
Begin
 FlushScreen;
 PumpMessages;
 L:=HostDepth;
 If L>0 Then Begin
  X:=HMX[L]; Y:=HMY[L]; B:=HMB[L] Or HLatch[L];
  HLatch[L]:=0;
 End
  Else Begin
   X:=EvMX; Y:=EvMY; B:=EvMB Or MLatch;
   MLatch:=0;
  End;
End;



{ ============================================================
   Calques
  ============================================================ }

Function PixelOffset(X, Y: Integer): LongInt;
Begin PixelOffset := LongInt(Y) * ImgW + X; End;

Procedure ClearLayer(LIdx: Integer; Color: Byte);
Var Sz, I: LongInt;
Begin
 If (LIdx<0) Or (LIdx>=MAX_LAYERS) Then Exit;
 If Layers[LIdx].Pixels=Nil Then Exit;
 Sz := LongInt(ImgW) * ImgH;
 For I:=0 To Sz-1 Do Layers[LIdx].Pixels^[I] := Color;
End;

Procedure RetainMesh(M:PMesh);
Begin If M<>Nil Then Inc(M^.References);End;
Procedure ReleaseMesh(Var M:PMesh);
Begin
 If M=Nil Then Exit;Dec(M^.References);
 If M^.References=0 Then Begin
  If M^.Vertices<>Nil Then FreeMem(M^.Vertices,SizeOf(TMeshVertices));
  If M^.Triangles<>Nil Then FreeMem(M^.Triangles,SizeOf(TMeshTriangles));
  If M^.UV<>Nil Then FreeMem(M^.UV,SizeOf(TUVMap));
  FreeMem(M,SizeOf(TMesh));
 End;
 M:=Nil;
End;

Procedure AllocLayer(LIdx: Integer; Const Nm: String; Transparent: Boolean);
Var Sz: LongInt;
Begin
 If (LIdx<0) Or (LIdx>=MAX_LAYERS) Then Exit;
 Sz := LongInt(ImgW) * ImgH;
 GetMem(Layers[LIdx].Pixels, Sz);
 Layers[LIdx].Mesh:=Nil; FillChar(Layers[LIdx].MeshOptions,
 SizeOf(TMeshOptions), 0);
 FillChar(Layers[LIdx].Falloff,SizeOf(TPaintFalloff),0);
 Layers[LIdx].Group3D:=0;Layers[LIdx].Group3DName:='';
 Layers[LIdx].Name := Nm;
 Layers[LIdx].Visible := True;
 Layers[LIdx].Opacity := 100;
 Layers[LIdx].Used := True;
 If Transparent Then ClearLayer(LIdx, 255) Else ClearLayer(LIdx, White);
End;

Procedure FreeLayer(LIdx: Integer);
Var Sz: LongInt;
Begin
 If (LIdx<0) Or (LIdx>=MAX_LAYERS) Then Exit;
 If Layers[LIdx].Pixels<>Nil Then Begin
  Sz := LongInt(ImgW) * ImgH;
  FreeMem(Layers[LIdx].Pixels, Sz);
  Layers[LIdx].Pixels := Nil;
 End;
 ReleaseMesh(Layers[LIdx].Mesh);
 Layers[LIdx].Used := False;
End;

Procedure SetLayerPixel(LIdx, X, Y: Integer; Color: Byte);
Var Off: LongInt;
Begin
 If (LIdx<0) Or (LIdx>=MAX_LAYERS) Then Exit;
 If Layers[LIdx].Pixels=Nil Then Exit;
 If (X<0) Or (Y<0) Or (X>=ImgW) Or (Y>=ImgH) Then Exit;
 Off := PixelOffset(X, Y);
 Layers[LIdx].Pixels^[Off] := Color;
End;

Function GetLayerPixel(LIdx, X, Y: Integer): Byte;
Var Off: LongInt;
Begin
 GetLayerPixel := 255;
 If (LIdx<0) Or (LIdx>=MAX_LAYERS) Then Exit;
 If Layers[LIdx].Pixels=Nil Then Exit;
 If (X<0) Or (Y<0) Or (X>=ImgW) Or (Y>=ImgH) Then Exit;
 Off := PixelOffset(X, Y);
 GetLayerPixel := Layers[LIdx].Pixels^[Off];
End;

Function Composite(X, Y: Integer): Byte;
Var I: Integer; V: Byte;
Begin
 Composite := 255;
 For I:=LayerCount-1 DownTo 0 Do Begin
  If Not Layers[I].Used Then Continue;
  If Not Layers[I].Visible Then Continue;
  V := GetLayerPixel(I, X, Y);
  If V<>255 Then Begin Composite := V; Exit; End;
 End;
End;

{ ============================================================
   Undo simplifie
  ============================================================ }

Function RotationAllocate(Size:LongInt):Pointer;
Var P:Pointer;
Begin
 RotationAllocate:=Nil;If Size<=0 Then Exit;
 GetMem(P,Size);RotationAllocate:=P;
End;
Procedure ReleaseUndoSlot(Index:Integer);
Var I:Integer;R:PRotationUndo;
Begin
 If UndoBuffers[Index]<>Nil Then
  FreeMem(UndoBuffers[Index],UndoSizes[Index]);
 UndoBuffers[Index]:=Nil;R:=RotationUndo[Index];
 If R<>Nil Then Begin
  For I:=0 To MAX_LAYERS-1 Do Begin
   If R^.Saved[I].Pixels<>Nil Then
    FreeMem(R^.Saved[I].Pixels,LongInt(R^.Width)*R^.Height);
   ReleaseMesh(R^.Saved[I].Mesh);
  End;
  FreeMem(R,SizeOf(TRotationUndo));
 End;
 RotationUndo[Index]:=Nil;
End;
Procedure ClearUndoHistory;
Var I:Integer;
Begin
 For I:=0 To MAX_UNDO_LEVELS-1 Do ReleaseUndoSlot(I);UndoCount:=0;
End;
Procedure MakeUndoRoom;
Var I:Integer;
Begin
 If UndoCount<MAX_UNDO_LEVELS Then Exit;ReleaseUndoSlot(0);
 For I:=0 To MAX_UNDO_LEVELS-2 Do Begin
  UndoBuffers[I]:=UndoBuffers[I+1];UndoSizes[I]:=UndoSizes[I+1];
  UndoLayer[I]:=UndoLayer[I+1];RotationUndo[I]:=RotationUndo[I+1];
 End;
 Dec(UndoCount);UndoBuffers[UndoCount]:=Nil;
 RotationUndo[UndoCount]:=Nil;
End;
Procedure PushUndo;
Var Size:LongInt;P:PByteArr;
Begin
 If (ActiveLayer<0) Or (ActiveLayer>=MAX_LAYERS) Then Exit;
 If Not Layers[ActiveLayer].Used Then Exit;
 Size:=LongInt(ImgW)*ImgH;P:=PByteArr(RotationAllocate(Size));
 If P=Nil Then Exit;Move(Layers[ActiveLayer].Pixels^,P^,Size);
 MakeUndoRoom;UndoBuffers[UndoCount]:=P;UndoSizes[UndoCount]:=Size;
 UndoLayer[UndoCount]:=ActiveLayer;RotationUndo[UndoCount]:=Nil;
 Inc(UndoCount);
End;
Procedure DoUndo;
Var I:Integer;R:PRotationUndo;
Begin
 If UndoCount<=0 Then Exit;Dec(UndoCount);R:=RotationUndo[UndoCount];
 If R<>Nil Then Begin
  For I:=0 To MAX_LAYERS-1 Do FreeLayer(I);
  ImgW:=R^.Width;ImgH:=R^.Height;LayerCount:=R^.Count;
  ActiveLayer:=R^.Active;ImageModified:=R^.Modified;
  ImageDPI:=R^.DPI;BrushSize:=R^.Brush;
  SelectionActive:=R^.Selection;SelectionRect:=R^.Rect;
  WorkingPath:=R^.Path;WorkingPathSelected:=R^.PathPoint;
  For I:=0 To MAX_LAYERS-1 Do Begin
   Layers[I]:=R^.Saved[I];R^.Saved[I].Pixels:=Nil;R^.Saved[I].Mesh:=Nil;
  End;
 End Else Begin
  I:=UndoLayer[UndoCount];
  If (I>=0) And (I<MAX_LAYERS) Then
   If Layers[I].Used And (LongInt(ImgW)*ImgH=UndoSizes[UndoCount]) Then
    Begin
     Move(UndoBuffers[UndoCount]^,Layers[I].Pixels^,UndoSizes[UndoCount]);
     ImageModified:=True;
    End;
 End;
 ReleaseUndoSlot(UndoCount);
End;

{ ============================================================
   Menus
  ============================================================ }

Procedure SetMenuItem(MIdx, IIdx: Integer; Const Cap, Sc: String; Sep: Boolean);
Begin
 Menus[MIdx].Items[IIdx].Caption := Cap;
 Menus[MIdx].Items[IIdx].Shortcut := Sc;
 Menus[MIdx].Items[IIdx].Separator := Sep;
End;

Procedure InitMenus;
Var I, X: Integer;
Begin
 Menus[MENU_FILE].Title    := 'Fichier';
 Menus[MENU_EDIT].Title    := 'Edition';
 Menus[MENU_IMAGE].Title   := 'Image';
 Menus[MENU_LAYER].Title   := 'Calque';
 Menus[MENU_SELECT].Title  := 'S'+#130+'lection';
 Menus[MENU_FILTER].Title  := 'Filtre';
 Menus[MENU_3D].Title      := '3D';
 Menus[MENU_VIEW].Title    := 'Affichage';
 Menus[MENU_WINDOW].Title  := 'Fen'+#136+'tre';
 Menus[MENU_HELP].Title    := 'Aide';

 Menus[MENU_FILE].ItemCount := 24;
 SetMenuItem(MENU_FILE, 0,  'Nouveau...',         'Ctrl+N',         False);
 SetMenuItem(MENU_FILE, 1,  'Ouvrir...',          'Ctrl+O',         False);
 SetMenuItem(MENU_FILE, 2,  'Ouvrir sous...',     'Alt+Ctrl+O',     False);
 SetMenuItem(MENU_FILE, 3,  'Ouvrir recent',      '',               False);
 SetMenuItem(MENU_FILE, 4,  '-',                  '',               True);
 SetMenuItem(MENU_FILE, 5,  'Fermer',             'Ctrl+W',         False);
 SetMenuItem(MENU_FILE, 6,  'Fermer tout',        'Alt+Ctrl+W',     False);
 SetMenuItem(MENU_FILE, 7,  'Revenir',            'F12',            False);
 SetMenuItem(MENU_FILE, 8,  '-',                  '',               True);
 SetMenuItem(MENU_FILE, 9,  'Enregistrer',        'Ctrl+S',         False);
 SetMenuItem(MENU_FILE, 10, 'Enregistrer sous...','Shift+Ctrl+S',     False);
 SetMenuItem(MENU_FILE, 11, '-',                  '',               True);
 SetMenuItem(MENU_FILE, 12, 'Importer',           '',               False);
 SetMenuItem(MENU_FILE, 13, 'Exporter',           '',               False);
 SetMenuItem(MENU_FILE, 14, 'G'+#130+'n'+#130+'rer',            '',
  False);
 SetMenuItem(MENU_FILE, 15, 'Scripts',            '',               False);
 SetMenuItem(MENU_FILE, 16, 'Automatiser',        '',               False);
 SetMenuItem(MENU_FILE, 17, '-',                  '',               True);
 SetMenuItem(MENU_FILE, 18, 'Information fichier...',    'Alt+Shift+Ctrl+I',
  False);
 SetMenuItem(MENU_FILE, 19, '-',                  '',               True);
 SetMenuItem(MENU_FILE, 20, 'Imprimer...',        'Ctrl+P',         False);
 SetMenuItem(MENU_FILE, 21, 'Imprimer une copie', 'Alt+Shift+Ctrl+P', False);
 SetMenuItem(MENU_FILE, 22, '-',                  '',               True);
 SetMenuItem(MENU_FILE, 23, 'Quitter',            'Ctrl+Q',         False);

 Menus[MENU_EDIT].ItemCount := 7;
 SetMenuItem(MENU_EDIT, 0, 'Annuler',          'Ctrl+Z', False);
 SetMenuItem(MENU_EDIT, 1, 'R'+#130+'tablir',         'Ctrl+Y', False);
 SetMenuItem(MENU_EDIT, 2, '-',                '',       True);
 SetMenuItem(MENU_EDIT, 3, 'Couper',           'Ctrl+X', False);
 SetMenuItem(MENU_EDIT, 4, 'Copier',           'Ctrl+C', False);
 SetMenuItem(MENU_EDIT, 5, 'Coller',           'Ctrl+V', False);
 SetMenuItem(MENU_EDIT, 6, 'Effacer',          'Del',    False);

 Menus[MENU_IMAGE].ItemCount := 6;
 SetMenuItem(MENU_IMAGE, 0, 'Taille image...', '',       False);
 SetMenuItem(MENU_IMAGE, 1, 'Rotation 90 H',   '',       False);
 SetMenuItem(MENU_IMAGE, 2, 'Rotation 90 AH',  '',       False);
 SetMenuItem(MENU_IMAGE, 3, 'Sym'+#130+'trie horizontale',     '',       False);
 SetMenuItem(MENU_IMAGE, 4, 'Sym'+#130+'trie verticale',      '',       False);
 SetMenuItem(MENU_IMAGE, 5, 'Rotation...', '', False);

 Menus[MENU_LAYER].ItemCount := 5;
 SetMenuItem(MENU_LAYER, 0, 'Nouveau calque',  'Ctrl+N', False);
 SetMenuItem(MENU_LAYER, 1, 'Dupliquer',       '',       False);
 SetMenuItem(MENU_LAYER, 2, 'Supprimer',       '',       False);
 SetMenuItem(MENU_LAYER, 3, '-',               '',       True);
 SetMenuItem(MENU_LAYER, 4, 'Aplatir',         '',       False);

 Menus[MENU_SELECT].ItemCount := 4;
 SetMenuItem(MENU_SELECT, 0, 'Tout',           'Ctrl+A', False);
 SetMenuItem(MENU_SELECT, 1, 'Des'+#130+'lection',      'Ctrl+D', False);
 SetMenuItem(MENU_SELECT, 2, 'Inverser',       '',       False);
 SetMenuItem(MENU_SELECT, 3, 'Recadrer',       '',       False);

 Menus[MENU_FILTER].ItemCount := 6;
 SetMenuItem(MENU_FILTER, 0, 'Inverser',       '',       False);
 SetMenuItem(MENU_FILTER, 1, 'Niveaux gris',   '',       False);
 SetMenuItem(MENU_FILTER, 2, 'Lumi'+#138+'re +',      '',       False);
 SetMenuItem(MENU_FILTER, 3, 'Lumi'+#138+'re -',      '',       False);
 SetMenuItem(MENU_FILTER, 4, 'Flou...',           '',       False);
 SetMenuItem(MENU_FILTER, 5, 'Nettet'+#130+'...',        '',       False);

 Menus[MENU_3D].ItemCount := 39;
 SetMenuItem(MENU_3D, 0,  'Nouveau calque 3D du fichier', '', False);
 SetMenuItem(MENU_3D, 1,  'Fusionner les calques 3D',   '', False);
 SetMenuItem(MENU_3D, 2,  'Exporter calque 3D...',      '', False);
 SetMenuItem(MENU_3D, 3,  'Panorama sph'+#130+'rique',         '', False);
 SetMenuItem(MENU_3D, 4,  'Partager sur Sketchfab...',  '', False);
 SetMenuItem(MENU_3D, 5,  '-',                          '', True);
 SetMenuItem(MENU_3D, 6,  'Obtenir plus de contenu...', '', False);
 SetMenuItem(MENU_3D, 7,  '-',                          '', True);
 SetMenuItem(MENU_3D, 8,  'Extrusion 3D du calque',     '', False);
 SetMenuItem(MENU_3D, 9,  'Extrusion 3D du trace',      '', False);
 SetMenuItem(MENU_3D, 10, 'Extrusion 3D s'+#130+'lection',     '', False);
 SetMenuItem(MENU_3D, 11, 'Maillage depuis calque',     '', False);
 SetMenuItem(MENU_3D, 12, '-',                          '', True);
 SetMenuItem(MENU_3D, 13, 'Grouper objets',             '', False);
 SetMenuItem(MENU_3D, 14, 'Grouper toute la sc'+#138+'ne',     '', False);
 SetMenuItem(MENU_3D, 15, 'Placer sur le sol',          '', False);
 SetMenuItem(MENU_3D, 16, 'Tasser objets au sol',       '', False);
 SetMenuItem(MENU_3D, 17, '-',                          '', True);
 SetMenuItem(MENU_3D, 18, 'Peinture mosaique calque',   '', False);
 SetMenuItem(MENU_3D, 19, 'G'+#130+'n'+#130+'rer UV...',              '',
  False);
 SetMenuItem(MENU_3D, 20, 'Att'+#130+'nuation peinture...',    '', False);
 SetMenuItem(MENU_3D, 21, 'Syst'+#138+'me de peinture',        '', False);
 SetMenuItem(MENU_3D, 22, 'Peindre sur texture cible',  '', False);
 SetMenuItem(MENU_3D, 23, 'S'+#130+'lection zones peignables', '', False);
 SetMenuItem(MENU_3D, 24, 'Calque de peinture',         '', False);
 SetMenuItem(MENU_3D, 25, '-',                          '', True);
 SetMenuItem(MENU_3D, 26, 'Diviser extrusion',          '', False);
 SetMenuItem(MENU_3D, 27, 'Coupe sur la scene',         '', False);
 SetMenuItem(MENU_3D, 28, 'Unifier pour impression',    '', False);
 SetMenuItem(MENU_3D, 29, 'Simplifier maillage...',     '', False);
 SetMenuItem(MENU_3D, 30, 'Affiche/Masque polygones',   '', False);
 SetMenuItem(MENU_3D, 31, 'Trace depuis calque 3D',     '', False);
 SetMenuItem(MENU_3D, 32, '-',                          '', True);
 SetMenuItem(MENU_3D, 33, 'Rendu du calque 3D',         '', False);
 SetMenuItem(MENU_3D, 34, 'Rendu vers fichier...',      '', False);
 SetMenuItem(MENU_3D, 35, 'Esquisse au pinceau',        '', False);
 SetMenuItem(MENU_3D, 36, '-',                          '', True);
 SetMenuItem(MENU_3D, 37, 'Config. impression 3D...',   '', False);
 SetMenuItem(MENU_3D, 38, 'Imprimer en 3D...',          '', False);

 Menus[MENU_VIEW].ItemCount := 4;
 SetMenuItem(MENU_VIEW, 0, 'Zoom +',           'Ctrl++', False);
 SetMenuItem(MENU_VIEW, 1, 'Zoom -',           'Ctrl+-', False);
 SetMenuItem(MENU_VIEW, 2, '100%',             '',       False);
 SetMenuItem(MENU_VIEW, 3, 'Plein ecran',      '',       False);

 Menus[MENU_WINDOW].ItemCount := 3;
 SetMenuItem(MENU_WINDOW, 0, 'Outils',         '',       False);
 SetMenuItem(MENU_WINDOW, 1, 'Calques',        'F7',     False);
 SetMenuItem(MENU_WINDOW, 2, 'Couleurs',       '',       False);

 Menus[MENU_HELP].ItemCount := 2;
 SetMenuItem(MENU_HELP, 0, 'A propos...',      '',       False);
 SetMenuItem(MENU_HELP, 1, 'Raccourcis',       'F1',     False);

 X := 4;
 For I:=0 To NUM_MENUS-1 Do Begin
  Menus[I].X := X;
  Menus[I].Width := Length(Menus[I].Title) * 8 + 12;
  X := X + Menus[I].Width;
 End;
End;

Procedure InitTools;
Begin
 Tools[TOOL_MOVE].Name    := 'Deplacement';   Tools[TOOL_MOVE].Hint    := 'V - Deplacer';
 Tools[TOOL_MARQUEE].Name := 'Rect.Selection';Tools[TOOL_MARQUEE].Hint := 'M - Selection rect.';
 Tools[TOOL_LASSO].Name   := 'Lasso';         Tools[TOOL_LASSO].Hint   := 'L - Lasso libre';
 Tools[TOOL_WAND].Name    := 'Baguette';      Tools[TOOL_WAND].Hint    := 'W - Baguette magique';
 Tools[TOOL_CROP].Name    := 'Recadrage';     Tools[TOOL_CROP].Hint    := 'C - Recadrer';
 Tools[TOOL_PICKER].Name  := 'Pipette';       Tools[TOOL_PICKER].Hint  := 'I - Pipette';
 Tools[TOOL_BRUSH].Name   := 'Pinceau';       Tools[TOOL_BRUSH].Hint   := 'B - Pinceau';
 Tools[TOOL_STAMP].Name   := 'Tampon';        Tools[TOOL_STAMP].Hint   := 'S - Tampon';
 Tools[TOOL_HISTBR].Name  := 'Pinc.Hist.';    Tools[TOOL_HISTBR].Hint  := 'Y - Pinc.historique';
 Tools[TOOL_ERASER].Name  := 'Gomme';         Tools[TOOL_ERASER].Hint  := 'E - Gomme';
 Tools[TOOL_GRAD].Name    := 'Degrade';       Tools[TOOL_GRAD].Hint    := 'G - Degrade';
 Tools[TOOL_FILL].Name    := 'Pot peinture';  Tools[TOOL_FILL].Hint    := 'K - Pot de peinture';
 Tools[TOOL_BLUR].Name    := 'Flou';          Tools[TOOL_BLUR].Hint    := 'R - Flou';
 Tools[TOOL_BURN].Name    := 'Densite-';      Tools[TOOL_BURN].Hint    := 'O - Densite -';
 Tools[TOOL_PEN].Name     := 'Plume';         Tools[TOOL_PEN].Hint     := 'P - Plume';
 Tools[TOOL_TEXT].Name    := 'Texte';         Tools[TOOL_TEXT].Hint    := 'T - Texte';
 Tools[TOOL_PATHSEL].Name := 'Sel.Trace';     Tools[TOOL_PATHSEL].Hint := 'A - Selection trace';
 Tools[TOOL_SHAPE].Name   := 'Forme';         Tools[TOOL_SHAPE].Hint   := 'U - Forme';
 Tools[TOOL_HAND].Name    := 'Main';          Tools[TOOL_HAND].Hint    := 'H - Main';
 Tools[TOOL_ZOOM].Name    := 'Loupe';         Tools[TOOL_ZOOM].Hint    := 'Z - Loupe';
 Tools[TOOL_PENCIL].Name  := 'Crayon';        Tools[TOOL_PENCIL].Hint  := 'N - Crayon';
 Tools[TOOL_LINE].Name    := 'Ligne';         Tools[TOOL_LINE].Hint    := 'Ligne droite';
 Tools[TOOL_RECT].Name    := 'Rectangle';     Tools[TOOL_RECT].Hint    := 'Rectangle';
 Tools[TOOL_ELLIPSE].Name := 'Ellipse';       Tools[TOOL_ELLIPSE].Hint := 'Ellipse';
End;

Procedure InitSwatches;
Begin
 Swatches[0]  := Black;
 Swatches[1]  := DarkGray;
 Swatches[2]  := LightGray;
 Swatches[3]  := White;
 Swatches[4]  := Red;
 Swatches[5]  := LightRed;
 Swatches[6]  := Brown;
 Swatches[7]  := Yellow;
 Swatches[8]  := Green;
 Swatches[9]  := LightGreen;
 Swatches[10] := Cyan;
 Swatches[11] := LightCyan;
 Swatches[12] := Blue;
 Swatches[13] := LightBlue;
 Swatches[14] := Magenta;
 Swatches[15] := LightMagenta;
End;

{ ============================================================
   Dessin de l'interface
  ============================================================ }

Procedure DrawBevel(X1, Y1, X2, Y2: Integer; Up: Boolean);
Var HC, SC: Byte;
Begin
 If Up Then Begin HC:=UI_HILITE; SC:=UI_SHADOW; End
       Else Begin HC:=UI_SHADOW; SC:=UI_HILITE; End;
 SetColor(HC);
 Line(X1, Y1, X2, Y1);
 Line(X1, Y1, X1, Y2);
 SetColor(SC);
 Line(X1, Y2, X2, Y2);
 Line(X2, Y1, X2, Y2);
End;

Procedure FillRect(X1, Y1, X2, Y2: Integer; Color: Byte);
Begin
 SetFillStyle(SolidFill, Color);
 Bar(X1, Y1, X2, Y2);
End;

Procedure DrawToolButton(IX, IY: Integer; ToolIdx: Byte; Selected: Boolean);
Var CX, CY: Integer;
Begin
 If Selected Then FillRect(IX, IY, IX+23, IY+23, UI_ACCENT)
             Else FillRect(IX, IY, IX+23, IY+23, UI_BG_PANEL);
 DrawBevel(IX, IY, IX+23, IY+23, Not Selected);
 CX := IX+12; CY := IY+12;
 SetColor(UI_ICON);
 Case ToolIdx Of
  TOOL_MOVE: Begin
   Line(CX-7, CY, CX+7, CY); Line(CX, CY-7, CX, CY+7);
   Line(CX-5, CY-2, CX-7, CY); Line(CX-5, CY+2, CX-7, CY);
   Line(CX+5, CY-2, CX+7, CY); Line(CX+5, CY+2, CX+7, CY);
   Line(CX-2, CY-5, CX, CY-7); Line(CX+2, CY-5, CX, CY-7);
   Line(CX-2, CY+5, CX, CY+7); Line(CX+2, CY+5, CX, CY+7);
  End;
  TOOL_MARQUEE: Rectangle(CX-7, CY-5, CX+7, CY+5);
  TOOL_LASSO: Begin
   Ellipse(CX, CY-2, 0, 360, 6, 4);
   Line(CX-2, CY+2, CX-4, CY+7);
  End;
  TOOL_WAND: Begin
   Line(CX-7, CY+7, CX+3, CY-3);
   Line(CX+3, CY-7, CX+5, CY-5);
   Line(CX+7, CY-3, CX+5, CY-5);
   Line(CX+5, CY-3, CX+5, CY-7);
   Line(CX+3, CY-5, CX+7, CY-5);
  End;
  TOOL_CROP: Begin
   Line(CX-7, CY-3, CX-7, CY+7); Line(CX-7, CY+7, CX+3, CY+7);
   Line(CX-3, CY-7, CX+7, CY-7); Line(CX+7, CY-7, CX+7, CY+3);
  End;
  TOOL_PICKER: Begin
   Line(CX-7, CY+7, CX-2, CY+2);
   Line(CX-2, CY+2, CX+3, CY-3);
   Line(CX+3, CY-3, CX+6, CY+0);
   Line(CX+6, CY+0, CX+2, CY+4);
   Line(CX+3, CY-3, CX+6, CY-6);
  End;
  TOOL_BRUSH: Begin
   Line(CX-7, CY+7, CX+2, CY-2);
   Line(CX+2, CY-2, CX+5, CY-5);
   Line(CX+5, CY-5, CX+7, CY-3);
   Line(CX+7, CY-3, CX+4, CY+0);
   Line(CX+4, CY+0, CX-5, CY+7);
  End;
  TOOL_STAMP: Begin
   Ellipse(CX, CY+5, 0, 360, 7, 2);
   Line(CX-3, CY+3, CX-3, CY-3); Line(CX+3, CY+3, CX+3, CY-3);
   Line(CX-3, CY-3, CX+3, CY-3);
   Line(CX, CY-3, CX, CY-7);
  End;
  TOOL_HISTBR: Begin
   Line(CX-7, CY+7, CX+5, CY-5);
   Line(CX+5, CY-5, CX+7, CY-3);
   Line(CX-5, CY-5, CX-3, CY-5);
   Line(CX-5, CY-5, CX-5, CY-3);
  End;
  TOOL_ERASER: Begin
   Rectangle(CX-7, CY+0, CX+1, CY+7);
   Line(CX-7, CY, CX-3, CY-4); Line(CX-3, CY-4, CX+5, CY-4);
   Line(CX+5, CY-4, CX+1, CY);
   Line(CX+1, CY+7, CX+5, CY+3); Line(CX+5, CY-4, CX+5, CY+3);
  End;
  TOOL_GRAD: Begin
   Rectangle(CX-7, CY-5, CX+7, CY+5);
   Line(CX-5, CY-3, CX-5, CY+3);
   Line(CX-2, CY-3, CX-2, CY+3);
   Line(CX+2, CY-3, CX+2, CY+3);
   Line(CX+5, CY-3, CX+5, CY+3);
  End;
  TOOL_FILL: Begin
   Line(CX-6, CY-2, CX-2, CY-6); Line(CX-2, CY-6, CX+4, CY+0);
   Line(CX+4, CY+0, CX+0, CY+4); Line(CX+0, CY+4, CX-6, CY-2);
   Line(CX+4, CY+0, CX+6, CY+3);
   Line(CX+6, CY+3, CX+6, CY+6);
  End;
  TOOL_BLUR: Begin
   Ellipse(CX, CY+1, 0, 360, 4, 5);
   Line(CX, CY-4, CX-2, CY-7);
   Line(CX, CY-4, CX+2, CY-7);
  End;
  TOOL_BURN: Begin
   Circle(CX, CY, 6);
   PutPixel(CX-2, CY-2, UI_ICON);
   PutPixel(CX+2, CY-2, UI_ICON);
  End;
  TOOL_PEN: Begin
   Line(CX-7, CY+7, CX+3, CY-3);
   Line(CX+3, CY-3, CX+7, CY-7);
   Line(CX-7, CY+7, CX-3, CY+5);
   Line(CX+3, CY-3, CX+5, CY+1);
  End;
  TOOL_TEXT: Begin
   Line(CX-6, CY-6, CX+6, CY-6);
   Line(CX, CY-6, CX, CY+7);
  End;
  TOOL_PATHSEL: Begin
   Line(CX-5, CY-6, CX-5, CY+5);
   Line(CX-5, CY-6, CX+3, CY+2);
   Line(CX-5, CY+5, CX-1, CY+1);
   Line(CX-1, CY+1, CX+3, CY+2);
  End;
  TOOL_SHAPE: Rectangle(CX-6, CY-5, CX+6, CY+5);
  TOOL_HAND: Begin
   Rectangle(CX-5, CY-2, CX+5, CY+6);
   Line(CX-5, CY-2, CX-5, CY-6);
   Line(CX-2, CY-2, CX-2, CY-7);
   Line(CX+1, CY-2, CX+1, CY-7);
   Line(CX+5, CY-2, CX+5, CY-5);
  End;
  TOOL_ZOOM: Begin
   Circle(CX-1, CY-1, 5);
   Line(CX+3, CY+3, CX+7, CY+7);
  End;
  TOOL_PENCIL: Begin
   Line(CX-7, CY+7, CX+4, CY-4);
   Line(CX+4, CY-4, CX+6, CY-2);
   Line(CX+6, CY-2, CX-5, CY+7);
  End;
  TOOL_LINE: Line(CX-7, CY+7, CX+7, CY-7);
  TOOL_RECT: Rectangle(CX-7, CY-5, CX+7, CY+5);
  TOOL_ELLIPSE: Ellipse(CX, CY, 0, 360, 7, 5);
 End;
End;

{ ------------------------------------------------------------------ }
{ OS2-Zero : fenetre principale et controles de PM                    }
{ ------------------------------------------------------------------ }
{ Disposition de la zone client :
   - en haut, la barre d'options : l'outil courant et son aide, la taille
     du pinceau et le zoom dans des champs de saisie de PM (Entree
     applique) avec leurs boutons - et +, le bouton 100 % ;
   - a gauche, la boite a outils : 24 boutons poussoirs de PM dont
     l'icone est dessinee par la routine de la version DOS (l'outil
     courant reste enfonce, BM_SETHILITE), puis les couleurs de premier
     plan et d'arriere-plan avec les boutons X (permuter) et D (defaut) ;
   - au centre, la zone de travail (l'image sur fond gris fonce) ;
   - a droite, le panneau Calques : liste de PM (double clic : afficher
     ou masquer), case Visible, boutons Nouveau, Dupliquer, Supprimer,
     Aplatir et Renommer, puis le nuancier (clic : premier plan, clic
     droit : arriere-plan) ;
   - en bas, la barre d'etat.
  La barre de menus est celle de PM, construite a partir des tables de
  menus de la version DOS ; les choix sans effet sont grises, les
  panneaux du menu Fenetre sont coches. Le clic droit sur l'image ouvre
  un menu contextuel de PM. }

Const
 ID_TOOL0=2100; ID_SZDN=2200; ID_SZUP=2201; ID_ZMDN=2202; ID_ZMUP=2203; ID_Z100=2204;
 ID_EF0=2210; ID_LAYLB=2220; ID_LNEW=2221; ID_LDUP=2222; ID_LDEL=2223; ID_LFLAT=2224;
 ID_LREN=2225; ID_LVIS=2226; ID_SWAP=2227; ID_DEFC=2228;
 ID_CANV=2400; ID_PALW=2401;
 BK_TEXT=0; BK_TOOL=2;
 MAXBTN=48;
 BAR_H=30; TOOLS_W=54; LAYERS_W=156; STATBAR_H=24;
 CMD_TOOL0=3000; CMD_EF0=3100; CMD_SZDN=3200; CMD_SZUP=3201; CMD_ZMDN=3202; CMD_ZMUP=3203;
 CMD_Z100=3204; CMD_LNEW=3210; CMD_LDUP=3211; CMD_LDEL=3212; CMD_LFLAT=3213; CMD_LREN=3214;
 CMD_LVIS=3215; CMD_SWAP=3216; CMD_DEFC=3217;
 CMD_LAYSEL=3300; CMD_LAYTOG=3320; CMD_FG=3400; CMD_BG=3420;
 CMD_MENU0=5000;

Var
 BtnN:Integer;
 BtnH,BtnId,BtnKind,BtnArg:Array[0..MAXBTN-1] of LongInt;
 EfH:Array[0..1] of LongInt;
 EfShown:Array[0..1] of String[20];
 LayLb,LayVis:LongInt;
 LayShown:String;
 CW,CH:LongInt;
 LastTitle,StatusMsg:String;
 PopMenu:LongInt;
 MnStk,MnCnt:Array[0..7] of LongInt;
 MnDepth:LongInt;
 ShowTools,ShowLayers,ShowColors:Boolean;
 NeedLayout:Boolean;
 { etat de Graph mis de cote pendant le dessin d'une icone }
 SvBuf:PFbBuf;
 SvStride,SvRows,SvW,SvH,SvVOX,SvVOY,SvC1,SvC2,SvC3,SvC4,SvTgt,SvBX,SvBY:LongInt;
 SvColor,SvFillC,SvFillS,SvLineS,SvLineP,SvThick,SvWrite,SvDir:LongInt;
 SvMain:Boolean;

Procedure GxSave;
Begin
 SvBuf:=GBuf; SvStride:=GStride; SvRows:=GRows; SvW:=GW; SvH:=GHt; SvMain:=GMain;
 SvTgt:=GTgt; SvBX:=GBaseX; SvBY:=GBaseY;
 SvVOX:=VOX; SvVOY:=VOY; SvC1:=ClipX1; SvC2:=ClipY1; SvC3:=ClipX2; SvC4:=ClipY2;
 SvColor:=GColor; SvFillC:=GFillColor; SvFillS:=GFillStyle; SvLineS:=GLineStyle;
 SvLineP:=GLinePat; SvThick:=GThick; SvWrite:=GWrite; SvDir:=GTextDir;
 GWrite:=CopyPut;
End;

Procedure GxRestore;
Begin
 GBuf:=SvBuf; GStride:=SvStride; GRows:=SvRows; GW:=SvW; GHt:=SvH; GMain:=SvMain;
 GTgt:=SvTgt; GBaseX:=SvBX; GBaseY:=SvBY;
 VOX:=SvVOX; VOY:=SvVOY; ClipX1:=SvC1; ClipY1:=SvC2; ClipX2:=SvC3; ClipY2:=SvC4;
 GColor:=SvColor; GFillColor:=SvFillC; GFillStyle:=SvFillS; GLineStyle:=SvLineS;
 GLinePat:=SvLineP; GThick:=SvThick; GWrite:=SvWrite; GTextDir:=SvDir;
End;

{ les infobulles dessinees de la version DOS ne sont pas reprises : l'aide
  de l'outil courant est dans la barre d'options }
Function ToolTipClock:LongInt;
Var H,M,S,HS:Word;
Begin
 GetTime(H,M,S,HS);
 ToolTipClock:=((LongInt(H)*60+M)*60+S)*100+HS;
End;

Procedure HideToolTip;
Begin
 ToolTipVisible:=False;
End;

Procedure ResetToolTip;
Begin
 ToolTipVisible:=False; ToolTipCandidate:=-1;
End;

{ --- boutons a icone --- }

Function BtnFind(H:LongInt):Integer;
Var I:Integer;
Begin
 BtnFind:=-1;
 For I:=0 To BtnN-1 Do If BtnH[I]=H Then Begin BtnFind:=I; Exit; End;
End;

Function BtnOfId(Id:LongInt):Integer;
Var I:Integer;
Begin
 BtnOfId:=-1;
 For I:=0 To BtnN-1 Do If BtnId[I]=Id Then Begin BtnOfId:=I; Exit; End;
End;

Function BtnHw(Id:LongInt):LongInt;
Var I:Integer;
Begin
 I:=BtnOfId(Id);
 If I<0 Then BtnHw:=0 Else BtnHw:=BtnH[I];
End;

{ le bouton se dessine (relief, enfonce), puis l'icone de l'outil, dessinee
  par DrawToolButton de la version DOS, est posee au centre }
Function BtnProc(H,Msg,Mp1,Mp2:LongInt):LongInt;
Var I:Integer;
    Hps,Off:LongInt;
    Rc:Array[0..3] of LongInt;
Begin
 BtnProc:=WinSysClassProc(H,Msg,Mp1,Mp2);
 If Msg<>WM_PAINT Then Exit;
 I:=BtnFind(H);
 If(I<0)or(BtnKind[I]<>BK_TOOL)Then Exit;
 Dummy:=WinQueryWindowRect(H,LongInt(@Rc));
 Off:=0;
 If WinSendMsg(H,BM_QUERYHILITE,0,0)<>0 Then Off:=1;
 GxSave;
 TargetAux(18,18);
 DrawToolButton(-3,-3,BtnArg[I],False);
 GxRestore;
 Hps:=WinGetPS(H);
 If Hps<>0 Then Begin
  BlitAux(Hps,Rc[3],(Rc[2]-18) Div 2+Off,(Rc[3]-18) Div 2+Off,18,18,0,0);
  Dummy:=WinReleasePS(Hps);
 End;
End;

Function MkButton(Id,Kind,Arg:LongInt;Cap:String):LongInt;
Var H:LongInt;
Begin
 H:=WinCreateWindow(Client,WC_BUTTON,OsZ(Cap),WS_VISIBLE Or BS_PUSHBUTTON,0,0,0,0,Client,HWND_TOP,Id,0,0);
 If BtnN<MAXBTN Then Begin
  BtnH[BtnN]:=H; BtnId[BtnN]:=Id; BtnKind[BtnN]:=Kind; BtnArg[BtnN]:=Arg;
  Inc(BtnN);
 End;
 If Kind<>BK_TEXT Then Dummy:=WinSubclassWindow(H,LongInt(@BtnProc));
 MkButton:=H;
End;

{ placement d'un controle : (X, Y) depuis le coin haut-gauche de la zone
  client ; Show = False le cache }
Procedure PlaceS(H,X,Y,W,Ht:LongInt;Show:Boolean);
Begin
 If H=0 Then Exit;
 If Show Then Dummy:=WinSetWindowPos(H,0,X,CH-Y-Ht,W,Ht,SWP_SIZE Or SWP_MOVE Or SWP_SHOW)
  Else Dummy:=WinSetWindowPos(H,0,0,0,0,0,SWP_HIDE);
End;

Procedure Place(H,X,Y,W,Ht:LongInt);
Begin
 PlaceS(H,X,Y,W,Ht,True);
End;

{ --- champs de saisie : Entree applique la valeur --- }

Function EfFind(H:LongInt):Integer;
Var I:Integer;
Begin
 EfFind:=-1;
 For I:=0 To 1 Do If EfH[I]=H Then Begin EfFind:=I; Exit; End;
End;

Function EfProc(H,Msg,Mp1,Mp2:LongInt):LongInt;
Var I,Fl,Vk:LongInt;
Begin
 If Msg=WM_CHAR Then Begin
  Fl:=Lo16(Mp1); Vk:=Hi16(Mp2);
  If((Fl And KC_KEYUP)=0)and((Fl And KC_VIRTUALKEY)<>0)Then Begin
   I:=EfFind(H);
   If(Vk=VK_ENTER)or(Vk=VK_NEWLINE)Then Begin
    If I>=0 Then CmdPush(CMD_EF0+I);
    Dummy:=WinSetFocus(HWND_DESKTOP,Canv);
    EfProc:=1;
    Exit;
   End;
   If Vk=VK_ESC Then Begin
    If I>=0 Then EfShown[I]:='?';
    CmdPush(CMD_EF0+9);
    Dummy:=WinSetFocus(HWND_DESKTOP,Canv);
    EfProc:=1;
    Exit;
   End;
  End;
 End;
 EfProc:=WinSysClassProc(H,Msg,Mp1,Mp2);
End;

Function MkField(I:Integer):LongInt;
Var H:LongInt;
Begin
 H:=WinCreateWindow(Client,WC_ENTRYFIELD,0,WS_VISIBLE Or WS_TABSTOP Or ES_AUTOSCROLL Or ES_MARGIN,
   0,0,0,0,Client,HWND_TOP,ID_EF0+I,0,0);
 Dummy:=WinSendMsg(H,EM_SETTEXTLIMIT,5,0);
 Dummy:=WinSubclassWindow(H,LongInt(@EfProc));
 EfH[I]:=H;
 EfShown[I]:='?';
 MkField:=H;
End;

Procedure SetField(I:Integer;S:String);
Begin
 If EfH[I]=0 Then Exit;
 If WinQueryFocus(HWND_DESKTOP)=EfH[I] Then Exit;
 If EfShown[I]=S Then Exit;
 EfShown[I]:=S;
 Dummy:=WinSetWindowText(EfH[I],OsZ(S));
End;

{ --- nuancier : 16 couleurs sur deux rangees de 8 --- }

Const SW_S=17;

Function PalProc(H,Msg,Mp1,Mp2:LongInt):LongInt;
Var Hps,I,X,Y,C,W,Hh:LongInt;
    Rc:Array[0..3] of LongInt;
Begin
 PalProc:=0;
 Case Msg Of
  WM_PAINT:Begin
   Hps:=WinBeginPaint(H,0,0);
   Dummy:=WinQueryWindowRect(H,LongInt(@Rc));
   W:=Rc[2]; Hh:=Rc[3];
   If W>AUX_W Then W:=AUX_W;
   If Hh>AUX_H Then Hh:=AUX_H;
   GxSave;
   TargetAux(W,Hh);
   SetFillStyle(SolidFill,7);
   Bar(0,0,W-1,Hh-1);
   For I:=0 To 15 Do Begin
    X:=1+(I Mod 8)*SW_S; Y:=1+(I Div 8)*SW_S;
    SetFillStyle(SolidFill,Swatches[I]);
    Bar(X+1,Y+1,X+SW_S-3,Y+SW_S-3);
    SetColor(0);
    Rectangle(X,Y,X+SW_S-2,Y+SW_S-2);
    If Swatches[I]=FgColor Then Begin
     SetColor(15); Rectangle(X+1,Y+1,X+SW_S-3,Y+SW_S-3);
    End;
   End;
   GxRestore;
   BlitAux(Hps,Rc[3],0,0,W,Hh,0,0);
   Dummy:=WinEndPaint(Hps);
  End;
  WM_BUTTON1DOWN,WM_BUTTON2DOWN,WM_BUTTON1DBLCLK:Begin
   Dummy:=WinQueryWindowRect(H,LongInt(@Rc));
   X:=S16(Lo16(Mp1))-1; Y:=Rc[3]-1-S16(Hi16(Mp1))-1;
   If(X>=0)and(Y>=0)and(X<8*SW_S)and(Y<2*SW_S)Then Begin
    C:=(Y Div SW_S)*8+(X Div SW_S);
    If Msg=WM_BUTTON2DOWN Then CmdPush(CMD_BG+C) Else CmdPush(CMD_FG+C);
   End;
   PalProc:=1;
  End;
 Else
  PalProc:=WinDefWindowProc(H,Msg,Mp1,Mp2);
 End;
End;

{ --- barre d'etat et zone client --- }

Procedure Sunken(Hps,X1,Y1,X2,Y2:LongInt);
Var Rc:Array[0..3] of LongInt;
Begin
 { Y compte depuis le haut de la zone client }
 Rc[0]:=X1; Rc[2]:=X2+1; Rc[1]:=CH-1-Y1; Rc[3]:=CH-Y1;
 Dummy:=WinFillRect(Hps,LongInt(@Rc),CLR_DARKGRAY);
 Rc[0]:=X1; Rc[2]:=X1+1; Rc[1]:=CH-1-Y2; Rc[3]:=CH-Y1;
 Dummy:=WinFillRect(Hps,LongInt(@Rc),CLR_DARKGRAY);
 Rc[0]:=X1; Rc[2]:=X2+1; Rc[1]:=CH-1-Y2; Rc[3]:=CH-Y2;
 Dummy:=WinFillRect(Hps,LongInt(@Rc),CLR_WHITE);
 Rc[0]:=X2; Rc[2]:=X2+1; Rc[1]:=CH-1-Y2; Rc[3]:=CH-Y1;
 Dummy:=WinFillRect(Hps,LongInt(@Rc),CLR_WHITE);
End;

Procedure GrayRect(Hps,X1,Y1,X2,Y2:LongInt);
Var Rc:Array[0..3] of LongInt;
Begin
 Rc[0]:=X1; Rc[2]:=X2+1; Rc[1]:=CH-1-Y2; Rc[3]:=CH-Y1;
 Dummy:=WinFillRect(Hps,LongInt(@Rc),CLR_PALEGRAY);
End;

Function StatField(I:Integer):String;
Var S:String;
    IX,IY:LongInt;
Begin
 Case I Of
  0:S:=IntToStr(ImgW)+' x '+IntToStr(ImgH)+'  Zoom : '+IntToStr(ZoomLevel)+'%';
  1:Begin
   S:='';
   If(MouseX>=CanvasX)and(MouseY>=CanvasY)and(ZoomLevel>0)Then Begin
    IX:=LongInt(MouseX-CanvasX)*100 Div ZoomLevel;
    IY:=LongInt(MouseY-CanvasY)*100 Div ZoomLevel;
    If(IX<ImgW)and(IY<ImgH)and(MouseX<CanvasX+CanvasW)and(MouseY<CanvasY+CanvasH)Then
     S:='X : '+IntToStr(IX)+'  Y : '+IntToStr(IY);
   End;
  End;
  2:If(ActiveLayer>=0)and(ActiveLayer<LayerCount)Then S:='Calque : '+Layers[ActiveLayer].Name
     Else S:='';
  3:If StatusMsg<>'' Then S:=StatusMsg
     Else If ImageModified Then S:='* Modifi'#130 Else S:='';
 Else S:='';
 End;
 StatField:=S;
End;

Procedure PaintStatus(Hps:LongInt);
Var Y,I,X1,X2:LongInt;
    S:String;
Begin
 Y:=CH-STATBAR_H;
 GrayRect(Hps,0,Y,CW-1,CH-1);
 X1:=2;
 For I:=0 To 3 Do Begin
  Case I Of
   0:X2:=X1+184;
   1:X2:=X1+150;
   2:X2:=X1+170;
  Else X2:=CW-3;
  End;
  If X2>CW-3 Then X2:=CW-3;
  If X2>X1+8 Then Begin
   Sunken(Hps,X1,Y+2,X2,CH-3);
   S:=StatField(I);
   If Length(S)>(X2-X1-8) Div 8 Then S:=Copy(S,1,(X2-X1-8) Div 8);
   PmText(Hps,CH,X1+4,Y+4,S,CLR_BLACK,CLR_PALEGRAY);
  End;
  X1:=X2+4;
 End;
End;

Procedure UpdateStatus;
Var Hps:LongInt;
Begin
 If(Client=0)or(CH<=0)Then Exit;
 Hps:=WinGetPS(Client);
 If Hps<>0 Then Begin
  PaintStatus(Hps);
  Dummy:=WinReleasePS(Hps);
 End;
End;

{ couleurs de premier plan et d'arriere-plan (sous la boite a outils) }
Procedure PaintColors(Hps:LongInt);
Var Y:LongInt;
Begin
 If Not ShowTools Then Exit;
 Y:=BAR_H+4+12*23+4;
 GxSave;
 TargetAux(44,34);
 SetFillStyle(SolidFill,7); Bar(0,0,43,33);
 SetFillStyle(SolidFill,BgColor); Bar(16,12,37,33);
 SetColor(0); Rectangle(16,12,37,33);
 SetFillStyle(SolidFill,FgColor); Bar(4,1,25,22);
 SetColor(0); Rectangle(4,1,25,22);
 SetColor(15); Rectangle(5,2,24,21);
 GxRestore;
 BlitAux(Hps,CH,4,Y,44,34,0,0);
End;

{ texte de la barre d'options (les etiquettes fixes sont dessinees par
  WM_PAINT ; ici seulement le nom et l'aide de l'outil, sans toucher aux
  champs ni aux boutons) }
Procedure PaintOptions(Hps:LongInt;Labels:Boolean);
Var S:String;
Begin
 If Labels Then Begin
  GrayRect(Hps,0,0,CW-1,BAR_H-3);
  PmText(Hps,CH,6,6,'Outil :',CLR_BLACK,CLR_PALEGRAY);
  PmText(Hps,CH,178,6,'Taille :',CLR_BLACK,CLR_PALEGRAY);
  PmText(Hps,CH,336,6,'Zoom :',CLR_BLACK,CLR_PALEGRAY);
 End
  Else Begin
   GrayRect(Hps,62,2,176,BAR_H-4);
   If CW>540 Then GrayRect(Hps,540,2,CW-1,BAR_H-4);
  End;
 If CurrentTool<MAX_TOOLS Then
  PmText(Hps,CH,62,6,Copy(Tools[CurrentTool].Name,1,14),CLR_DARKBLUE,CLR_PALEGRAY);
 If(CurrentTool<MAX_TOOLS)and(CW>580)Then Begin
  S:=Tools[CurrentTool].Hint;
  If Length(S)>(CW-542) Div 8 Then S:=Copy(S,1,(CW-542) Div 8);
  PmText(Hps,CH,540,6,S,CLR_DARKGRAY,CLR_PALEGRAY);
 End;
End;

Var OptShown:LongInt;

Procedure UpdateOptions;
Var Hps,Sig:LongInt;
Begin
 If(Client=0)or(CH<=0)Then Exit;
 Sig:=CurrentTool+LongInt(FgColor)*256+LongInt(BgColor)*65536;
 If Sig=OptShown Then Exit;
 OptShown:=Sig;
 Hps:=WinGetPS(Client);
 If Hps<>0 Then Begin
  PaintOptions(Hps,False);
  PaintColors(Hps);
  Dummy:=WinReleasePS(Hps);
 End;
End;

Procedure PaintClient(Hps:LongInt);
Var Rc:Array[0..3] of LongInt;
    X:LongInt;
Begin
 Rc[0]:=0; Rc[1]:=STATBAR_H; Rc[2]:=CW; Rc[3]:=CH;
 Dummy:=WinFillRect(Hps,LongInt(@Rc),CLR_PALEGRAY);
 { separateur sous la barre d'options }
 Rc[0]:=0; Rc[2]:=CW; Rc[1]:=CH-BAR_H+1; Rc[3]:=Rc[1]+1;
 Dummy:=WinFillRect(Hps,LongInt(@Rc),CLR_DARKGRAY);
 Rc[1]:=Rc[1]-1; Rc[3]:=Rc[1]+1;
 Dummy:=WinFillRect(Hps,LongInt(@Rc),CLR_WHITE);
 PaintOptions(Hps,True);
 PaintColors(Hps);
 OptShown:=-1;
 If ShowLayers Or ShowColors Then Begin
  X:=CW-LAYERS_W+6;
  If ShowLayers Then PmText(Hps,CH,X,BAR_H+2,'Calques',CLR_BLACK,CLR_PALEGRAY);
  If ShowColors Then PmText(Hps,CH,X,CH-STATBAR_H-66,'Nuancier',CLR_BLACK,CLR_PALEGRAY);
 End;
 PaintStatus(Hps);
End;

{ --- disposition --- }

Procedure Layout;
Var I,T,Top,Bot,L,R,X,Cw2,Ch2,Y_Lay:LongInt;
Begin
 Top:=BAR_H;
 Bot:=CH-STATBAR_H;
 { barre d'options }
 Place(EfH[0],244,4,36,22);
 Place(BtnHw(ID_SZDN),282,3,22,24);
 Place(BtnHw(ID_SZUP),306,3,22,24);
 Place(EfH[1],386,4,44,22);
 Place(BtnHw(ID_ZMDN),432,3,22,24);
 Place(BtnHw(ID_ZMUP),456,3,22,24);
 Place(BtnHw(ID_Z100),482,3,50,24);
 { boite a outils }
 For T:=0 To MAX_TOOLS-1 Do
  PlaceS(BtnHw(ID_TOOL0+T),3+(T Mod 2)*24,Top+4+(T Div 2)*23,23,22,ShowTools);
 PlaceS(BtnHw(ID_SWAP),3,Top+4+12*23+42,23,22,ShowTools);
 PlaceS(BtnHw(ID_DEFC),27,Top+4+12*23+42,23,22,ShowTools);
 { panneau des calques et nuancier }
 X:=CW-LAYERS_W+4;
 PlaceS(LayLb,X,Top+20,LAYERS_W-8,8*16+6,ShowLayers);
 Y_Lay:=Top+20+8*16+10;
 PlaceS(LayVis,X,Y_Lay,LAYERS_W-8,18,ShowLayers);
 PlaceS(BtnHw(ID_LNEW),X,Y_Lay+22,72,24,ShowLayers);
 PlaceS(BtnHw(ID_LDUP),X+76,Y_Lay+22,72,24,ShowLayers);
 PlaceS(BtnHw(ID_LDEL),X,Y_Lay+48,72,24,ShowLayers);
 PlaceS(BtnHw(ID_LFLAT),X+76,Y_Lay+48,72,24,ShowLayers);
 PlaceS(BtnHw(ID_LREN),X,Y_Lay+74,148,24,ShowLayers);
 PlaceS(PalWin,X,Bot-46,8*SW_S+2,2*SW_S+2,ShowColors);
 { zone de travail }
 L:=0; R:=CW;
 If ShowTools Then L:=TOOLS_W;
 If ShowLayers Or ShowColors Then R:=CW-LAYERS_W;
 Cw2:=R-L; Ch2:=Bot-Top;
 If Cw2<32 Then Cw2:=32;
 If Ch2<32 Then Ch2:=32;
 If Cw2>FbMaxW Then Cw2:=FbMaxW;
 If Ch2>FbMaxH Then Ch2:=FbMaxH;
 Place(Canv,L,Top,Cw2,Ch2);
 FbW:=Cw2; FbH:=Ch2;
 CanvasX:=4; CanvasY:=4;
 CanvasW:=FbW-8; CanvasH:=FbH-8;
 If GTgt=0 Then TargetMain;
 For I:=0 To 1 Do EfShown[I]:='?';
 LayShown:='?';
 InvalidateAll;
 Dummy:=WinInvalidateRect(Client,0,0);
End;

Procedure CreateControls;
Var I:Integer;
Begin
 BtnN:=0;
 Canv:=WinCreateWindow(Client,OsZ('PSPCANV'),0,WS_VISIBLE,0,0,0,0,Client,HWND_TOP,ID_CANV,0,0);
 Dummy:=MkField(0);
 Dummy:=MkButton(ID_SZDN,BK_TEXT,0,'-');
 Dummy:=MkButton(ID_SZUP,BK_TEXT,0,'+');
 Dummy:=MkField(1);
 Dummy:=MkButton(ID_ZMDN,BK_TEXT,0,'-');
 Dummy:=MkButton(ID_ZMUP,BK_TEXT,0,'+');
 Dummy:=MkButton(ID_Z100,BK_TEXT,0,'100%');
 For I:=0 To MAX_TOOLS-1 Do Dummy:=MkButton(ID_TOOL0+I,BK_TOOL,I,'');
 Dummy:=MkButton(ID_SWAP,BK_TEXT,0,'X');
 Dummy:=MkButton(ID_DEFC,BK_TEXT,0,'D');
 LayLb:=WinCreateWindow(Client,WC_LISTBOX,0,WS_VISIBLE Or WS_TABSTOP,0,0,0,0,Client,HWND_TOP,ID_LAYLB,0,0);
 LayVis:=WinCreateWindow(Client,WC_BUTTON,OsZ('Calque visible'),WS_VISIBLE Or BS_CHECKBOX,0,0,0,0,
   Client,HWND_TOP,ID_LVIS,0,0);
 GrayBg(LayVis);
 Dummy:=MkButton(ID_LNEW,BK_TEXT,0,'Nouveau');
 Dummy:=MkButton(ID_LDUP,BK_TEXT,0,'Dupliquer');
 Dummy:=MkButton(ID_LDEL,BK_TEXT,0,'Supprimer');
 Dummy:=MkButton(ID_LFLAT,BK_TEXT,0,'Aplatir');
 Dummy:=MkButton(ID_LREN,BK_TEXT,0,'Renommer...');
 PalWin:=WinCreateWindow(Client,OsZ('PSPPAL'),0,WS_VISIBLE,0,0,0,0,Client,HWND_TOP,ID_PALW,0,0);
End;

{ --- mise a jour des controles d'apres l'etat de l'image --- }

Procedure SetHilite(Id:LongInt;On:Boolean);
Var H:LongInt;
    Cur:Boolean;
Begin
 H:=BtnHw(Id);
 If H=0 Then Exit;
 Cur:=WinSendMsg(H,BM_QUERYHILITE,0,0)<>0;
 If Cur<>On Then Dummy:=WinSendMsg(H,BM_SETHILITE,Ord(On),0);
End;

Function LayerLine(I:Integer):String;
Var S:String;
Begin
 If Layers[I].Visible Then S:='[x] ' Else S:='[ ] ';
 If(Layers[I].Mesh<>Nil)and(Layers[I].Group3D<>0)Then S:=S+Chr(Ord('0')+Layers[I].Group3D)+' ';
 If Layers[I].Mesh<>Nil Then S:=S+'3D ';
 LayerLine:=S+Layers[I].Name;
End;

Procedure RefreshLayers;
Var I:Integer;
    Sig:String;
Begin
 If LayLb=0 Then Exit;
 Sig:=IntToStr(LayerCount)+':'+IntToStr(ActiveLayer);
 For I:=0 To LayerCount-1 Do Sig:=Copy(Sig+'|'+LayerLine(I),1,250);
 If Sig<>LayShown Then Begin
  LayShown:=Sig;
  Dummy:=WinSendMsg(LayLb,LM_DELETEALL,0,0);
  For I:=LayerCount-1 DownTo 0 Do Dummy:=WinSendMsg(LayLb,LM_INSERTITEM,-1,OsZ(LayerLine(I)));
  If(ActiveLayer>=0)and(ActiveLayer<LayerCount)Then
   Dummy:=WinSendMsg(LayLb,LM_SELECTITEM,LayerCount-1-ActiveLayer,1);
 End;
 If(ActiveLayer>=0)and(ActiveLayer<LayerCount)Then
  Dummy:=WinSendMsg(LayVis,BM_SETCHECK,Ord(Layers[ActiveLayer].Visible),0);
End;

Procedure RefreshControls;
Var I:Integer;
    S:String;
Begin
 If Client=0 Then Exit;
 For I:=0 To MAX_TOOLS-1 Do SetHilite(ID_TOOL0+I,I=CurrentTool);
 SetField(0,IntToStr(BrushSize));
 SetField(1,IntToStr(ZoomLevel));
 RefreshLayers;
 If CurrentFileName='' Then S:='PhotoEditor - (sans titre)'
  Else S:='PhotoEditor - '+CurrentFileName;
 If ImageModified Then S:=S+' *';
 If S<>LastTitle Then Begin
  LastTitle:=S;
  Dummy:=WinSetWindowText(Frame,OsZ(S));
 End;
 If PalWin<>0 Then Dummy:=WinInvalidateRect(PalWin,0,0);
 UpdateOptions;
 UpdateStatus;
End;

{ noms de la version DOS : chaque partie de l'interface se met a jour }
Procedure DrawMenuBar;
Begin
End;

Procedure DrawOptionsBar;
Begin
 RefreshControls;
End;

Procedure DrawToolbar;
Begin
 RefreshControls;
End;

Procedure DrawColorSwatchBox;
Begin
 RefreshControls;
End;

Procedure DrawLayersPanel;
Begin
 RefreshControls;
End;

Procedure DrawSwatchesBar;
Begin
 If PalWin<>0 Then Dummy:=WinInvalidateRect(PalWin,0,0);
End;

Procedure DrawStatusBar;
Begin
 UpdateStatus;
End;

{ --- menus de PM construits a partir des tables de la version DOS --- }

Procedure MnB(V:LongInt);
Begin
 MenuT[MenuLen]:=V And 255;
 Inc(MenuLen);
End;

Procedure MnW(V:LongInt);
Begin
 MnB(V And 255); MnB((V Shr 8) And 255);
End;

Procedure MnOpen;
Begin
 MnStk[MnDepth]:=MenuLen; MnCnt[MnDepth]:=0;
 Inc(MnDepth);
 MnW(0); MnW(0); MnW(0);
End;

Procedure MnClose;
Var H:LongInt;
Begin
 Dec(MnDepth);
 H:=MnStk[MnDepth];
 MemWrW(LongInt(@MenuT)+H,MenuLen-H);
 MemWrW(LongInt(@MenuT)+H+4,MnCnt[MnDepth]);
End;

Procedure MnItem(Style,Attr,Id:LongInt;S:String);
Var K:LongInt;
Begin
 If MnDepth>0 Then Inc(MnCnt[MnDepth-1]);
 MnW(Style); MnW(Attr); MnW(Id);
 If(Style And MIS_SEPARATOR)=0 Then Begin
  For K:=1 To Length(S) Do MnB(Ord(S[K]));
  MnB(0);
 End;
End;

{ lettre soulignee (~) : l'initiale d'un mot encore libre, sinon une
  autre lettre libre }
Function Mnemo(S:String;Var Used:String):String;
Var I:Integer;
    C:Char;
Begin
 Mnemo:=S;
 For I:=1 To Length(S) Do
  If(I=1)or(S[I-1]=' ')Then Begin
   C:=UpCase(S[I]);
   If(C>='A')and(C<='Z')and(Pos(C,Used)=0)Then Begin
    Used:=Used+C;
    Mnemo:=Copy(S,1,I-1)+'~'+Copy(S,I,255);
    Exit;
   End;
  End;
 For I:=1 To Length(S) Do Begin
  C:=UpCase(S[I]);
  If(C>='A')and(C<='Z')and(Pos(C,Used)=0)Then Begin
   Used:=Used+C;
   Mnemo:=Copy(S,1,I-1)+'~'+Copy(S,I,255);
   Exit;
  End;
 End;
End;

{ choix qui ont un effet dans HandleMenuClick }
Function MenuEnabled(M,I:Integer):Boolean;
Begin
 MenuEnabled:=True;
 Case M Of
  MENU_EDIT:Case I Of
   0:MenuEnabled:=UndoCount>0;
   3,4,5:MenuEnabled:=False;
  End;
  MENU_SELECT:If I>=2 Then MenuEnabled:=False;
 End;
End;

Function MenuChecked(M,I:Integer):Boolean;
Begin
 MenuChecked:=False;
 If M=MENU_WINDOW Then Case I Of
  0:MenuChecked:=ShowTools;
  1:MenuChecked:=ShowLayers;
  2:MenuChecked:=ShowColors;
 End;
 If(M=MENU_VIEW)and(I=3)Then MenuChecked:=Not(ShowTools Or ShowLayers Or ShowColors);
End;

Function MenuAttr(M,I:Integer):LongInt;
Var A:LongInt;
Begin
 A:=0;
 If MenuChecked(M,I)Then A:=A Or MIA_CHECKED;
 If Not MenuEnabled(M,I)Then A:=A Or MIA_DISABLED;
 MenuAttr:=A;
End;

Procedure MenuItems(M:Integer;Attrs:Boolean);
Var J:Integer;
    A:LongInt;
    Used,S:String;
Begin
 Used:='';
 For J:=0 To Menus[M].ItemCount-1 Do
  If Menus[M].Items[J].Separator Then MnItem(MIS_SEPARATOR,0,0,'')
   Else Begin
    S:=Mnemo(Menus[M].Items[J].Caption,Used);
    If Menus[M].Items[J].Shortcut<>'' Then S:=S+#9+Menus[M].Items[J].Shortcut;
    A:=0;
    If Attrs Then A:=MenuAttr(M,J);
    MnItem(MIS_TEXT,A,CMD_MENU0+M*100+J,S);
   End;
End;

Procedure BuildMenuBar;
Var M:Integer;
    Used,S:String;
Begin
 MenuLen:=0; MnDepth:=0;
 Used:='';
 MnOpen;
 For M:=0 To NUM_MENUS-1 Do Begin
  S:=Menus[M].Title;
  If M=MENU_EDIT Then S:=#144'dition';
  MnItem(MIS_TEXT Or MIS_SUBMENU,0,1000+M,Mnemo(S,Used));
  MnOpen;
  MenuItems(M,True);
  MnClose;
 End;
 MnClose;
End;

{ coches et choix grises, a l'ouverture d'un menu }
Procedure UpdateMenuAttrs;
Var M,J:Integer;
    H:LongInt;
Begin
 H:=WinWindowFromID(Frame,FID_MENU);
 If H=0 Then Exit;
 For M:=0 To NUM_MENUS-1 Do
  For J:=0 To Menus[M].ItemCount-1 Do
   If Not Menus[M].Items[J].Separator Then
    Dummy:=WinSendMsg(H,MM_SETITEMATTR,(CMD_MENU0+M*100+J) Or $10000,
      (MIA_CHECKED Or MIA_DISABLED) Or(MenuAttr(M,J) Shl 16));
End;

{ menu contextuel de l'image au point (SX, SY) de la zone de travail }
Procedure ShowPopup(SX,SY:Integer);
Procedure PopItem(M,I:Integer);
 Var S:String;
 Begin
  S:=Menus[M].Items[I].Caption;
  If Menus[M].Items[I].Shortcut<>'' Then S:=S+#9+Menus[M].Items[I].Shortcut;
  MnItem(MIS_TEXT,MenuAttr(M,I),CMD_MENU0+M*100+I,S);
 End;
Begin
 MenuLen:=0; MnDepth:=0;
 MnOpen;
 PopItem(MENU_EDIT,0);
 MnItem(MIS_SEPARATOR,0,0,'');
 PopItem(MENU_SELECT,0); PopItem(MENU_SELECT,1);
 MnItem(MIS_SEPARATOR,0,0,'');
 PopItem(MENU_LAYER,0); PopItem(MENU_LAYER,1);
 MnItem(MIS_SEPARATOR,0,0,'');
 PopItem(MENU_VIEW,0); PopItem(MENU_VIEW,1); PopItem(MENU_VIEW,2);
 MnItem(MIS_SEPARATOR,0,0,'');
 PopItem(MENU_IMAGE,0); PopItem(MENU_IMAGE,5);
 MnClose;
 If PopMenu<>0 Then Dummy:=WinDestroyWindow(PopMenu);
 PopMenu:=WinCreateMenu(HWND_DESKTOP,LongInt(@MenuT));
 If PopMenu<>0 Then Dummy:=WinPopupMenu(Canv,Client,PopMenu,SX,FbH-1-SY,0,0);
End;

{ --- procedure de la zone client --- }

Function ClientProc(H,Msg,Mp1,Mp2:LongInt):LongInt;
Var Hps,Id,I,K:LongInt;
    Rc:Array[0..3] of LongInt;
Begin
 ClientProc:=0;
 Case Msg Of
  WM_SIZE:Begin
   Dummy:=WinQueryWindowRect(H,LongInt(@Rc));
   CW:=Rc[2]; CH:=Rc[3];
   If Canv<>0 Then Begin Layout; NeedLayout:=True; End;
  End;
  WM_PAINT:Begin
   Hps:=WinBeginPaint(H,0,0);
   PaintClient(Hps);
   Dummy:=WinEndPaint(Hps);
  End;
  WM_COMMAND:Begin
   Id:=Lo16(Mp1);
   If(Id>=ID_TOOL0)and(Id<ID_TOOL0+MAX_TOOLS)Then CmdPush(CMD_TOOL0+Id-ID_TOOL0)
    Else Case Id Of
     ID_SZDN:CmdPush(CMD_SZDN);
     ID_SZUP:CmdPush(CMD_SZUP);
     ID_ZMDN:CmdPush(CMD_ZMDN);
     ID_ZMUP:CmdPush(CMD_ZMUP);
     ID_Z100:CmdPush(CMD_Z100);
     ID_LNEW:CmdPush(CMD_LNEW);
     ID_LDUP:CmdPush(CMD_LDUP);
     ID_LDEL:CmdPush(CMD_LDEL);
     ID_LFLAT:CmdPush(CMD_LFLAT);
     ID_LREN:CmdPush(CMD_LREN);
     ID_SWAP:CmdPush(CMD_SWAP);
     ID_DEFC:CmdPush(CMD_DEFC);
    Else
     If(Id>=CMD_MENU0)and(Id<CMD_MENU0+NUM_MENUS*100)Then CmdPush(Id);
    End;
   If(Id>=ID_TOOL0)and(Id<ID_EF0)and(Canv<>0)Then Dummy:=WinSetFocus(HWND_DESKTOP,Canv);
  End;
  WM_CONTROL:Begin
   Id:=Lo16(Mp1); K:=Hi16(Mp1);
   If(Id=ID_LVIS)and(K=BN_CLICKED)Then CmdPush(CMD_LVIS)
    Else If Id=ID_LAYLB Then Begin
     I:=WinSendMsg(LayLb,LM_QUERYSELECTION,-1,0);
     If(I>=0)and(I<LayerCount)Then Begin
      If K=LN_SELECT Then CmdPush(CMD_LAYSEL+LayerCount-1-I)
       Else If K=LN_ENTER Then CmdPush(CMD_LAYTOG+LayerCount-1-I);
     End;
    End;
  End;
  WM_INITMENU:UpdateMenuAttrs;
  WM_CHAR:Begin
   K:=KeyCode(Mp1,Mp2);
   If K>=0 Then Begin KeyPush(K); ClientProc:=1; End
    Else ClientProc:=WinDefWindowProc(H,Msg,Mp1,Mp2);
  End;
  WM_CLOSE:CmdPush(CMD_MENU0+MENU_FILE*100+23);
 Else
  ClientProc:=WinDefWindowProc(H,Msg,Mp1,Mp2);
 End;
End;

Function PathCross(Const A,B,C:TVectorPoint):Double;
Begin PathCross:=(B.X-A.X)*(C.Y-A.Y)-(B.Y-A.Y)*(C.X-A.X);End;
Procedure VectorPathPreset(Var P:TVectorPath;Kind:Integer);
Var I,N:Integer;A,R:Double;
Begin
 FillChar(P,SizeOf(P),0);P.Closed:=True;
 If Kind=0 Then Begin
  P.Count:=4;P.Points[0].X:=0.2;P.Points[0].Y:=0.2;
  P.Points[1].X:=0.8;P.Points[1].Y:=0.2;
  P.Points[2].X:=0.8;P.Points[2].Y:=0.8;
  P.Points[3].X:=0.2;P.Points[3].Y:=0.8;
 End Else Begin
  N:=32;If Kind=2 Then N:=10;P.Count:=N;
  For I:=0 To N-1 Do Begin
   A:=I*2*3.141592653589793/N-3.141592653589793/2;R:=0.4;
   If (Kind=2) And (I Mod 2=1) Then R:=0.18;
   P.Points[I].X:=0.5+Cos(A)*R;P.Points[I].Y:=0.5+Sin(A)*R;
  End;
 End;
End;

Procedure DrawWorkingPath;
Var I,J,X,Y,XX,YY:Integer;
Begin
 If Not (CurrentTool In [TOOL_PEN,TOOL_PATHSEL]) Or
  (WorkingPath.Count<1) Then Exit;
 SetViewPort(CanvasX,CanvasY,CanvasX+CanvasW-1,CanvasY+CanvasH-1,True);
 SetColor(Yellow);
 For I:=0 To WorkingPath.Count-1 Do Begin
  X:=Round(WorkingPath.Points[I].X*ImgW*ZoomLevel/100);
  Y:=Round(WorkingPath.Points[I].Y*ImgH*ZoomLevel/100);
  J:=(I+1) Mod WorkingPath.Count;
  If (I<WorkingPath.Count-1) Or WorkingPath.Closed Then Begin
   XX:=Round(WorkingPath.Points[J].X*ImgW*ZoomLevel/100);
   YY:=Round(WorkingPath.Points[J].Y*ImgH*ZoomLevel/100);Line(X,Y,XX,YY);
  End;
  Rectangle(X-2,Y-2,X+2,Y+2);
 End;
 SetViewPort(0,0,ScreenWidth-1,ScreenHeight-1,True);
End;
Function NearestWorkingPoint(IX,IY:Integer):Integer;
Var I:Integer;D,Best:Double;
Begin
 NearestWorkingPoint:=-1;Best:=Sqr(800.0/ZoomLevel);
 For I:=0 To WorkingPath.Count-1 Do Begin
  D:=Sqr(WorkingPath.Points[I].X*ImgW-IX)+
   Sqr(WorkingPath.Points[I].Y*ImgH-IY);
  If D<Best Then Begin Best:=D;NearestWorkingPoint:=I;End;
 End;
End;

{ OS2-Zero : la zone de travail est l'image de la fenetre enfant (sans les
  barres de la version DOS) ; elle est ecrite ligne par ligne dans
  l'image en memoire puis recopiee par GpiDrawBits. }
Procedure DrawCanvasArea;
Var X,Y,IX,IY,A,X2,Y2,EW,EH:LongInt;
    V:Byte;
Begin
 GxSave;
 TargetMain;
 CanvasX:=4; CanvasY:=4;
 CanvasW:=FbW-8; CanvasH:=FbH-8;
 If CanvasW<1 Then CanvasW:=1;
 If CanvasH<1 Then CanvasH:=1;
 If ZoomLevel<1 Then ZoomLevel:=100;
 { partie de la zone occupee par l'image }
 EW:=LongInt(ImgW)*ZoomLevel Div 100; EH:=LongInt(ImgH)*ZoomLevel Div 100;
 If EW>CanvasW Then EW:=CanvasW;
 If EH>CanvasH Then EH:=CanvasH;
 X2:=CanvasX+EW-1; Y2:=CanvasY+EH-1;
 For Y:=0 To FbH-1 Do Begin
  A:=(FbMaxH-1-Y)*FbMaxW;
  If(Y<CanvasY)or(Y>Y2)Then FillChar(Fb^[A],FbW,UI_BG_DARK)
   Else Begin
    FillChar(Fb^[A],FbW,UI_BG_DARK);
    IY:=LongInt(Y-CanvasY)*100 Div ZoomLevel;
    For X:=CanvasX To X2 Do Begin
     IX:=LongInt(X-CanvasX)*100 Div ZoomLevel;
     If(IX<ImgW)and(IY<ImgH)Then Begin
      V:=Composite(IX,IY);
      If V=255 Then Begin
       If(((IX Div 8)+(IY Div 8)) And 1)=0 Then V:=LightGray Else V:=White;
      End;
      Fb^[A+X]:=V;
     End;
    End;
   End;
 End;
 { cadre noir autour de l'image }
 SetColor(UI_SHADOW);
 Rectangle(CanvasX-1,CanvasY-1,X2+1,Y2+1);
 GTouch(0,0,FbW-1,FbH-1);
 DrawWorkingPath;
 GxRestore;
End;

Procedure DrawFullUI;
Begin
 ResetToolTip;
 { pendant une boite hote, la fenetre principale est redessinee a sa
   fermeture }
 If HostDepth>0 Then Exit;
 DrawCanvasArea;
 RefreshControls;
End;

Procedure RefreshCanvas;
Begin
 If HostDepth>0 Then Exit;
 DrawCanvasArea;
 UpdateStatus;
End;

{ ============================================================
   Conversion ecran <-> image
  ============================================================ }

Function ScreenToImg(SX, SY: Integer; Var IX, IY: Integer): Boolean;
Begin
 ScreenToImg := False;
 If (SX<CanvasX) Or (SY<CanvasY) Then Exit;
 If (SX>=CanvasX+CanvasW) Or (SY>=CanvasY+CanvasH) Then Exit;
 IX := LongInt(SX - CanvasX) * 100 Div ZoomLevel;
 IY := LongInt(SY - CanvasY) * 100 Div ZoomLevel;
 If (IX<0) Or (IX>=ImgW) Or (IY<0) Or (IY>=ImgH) Then Exit;
 ScreenToImg := True;
End;

Procedure ImgToScreen(IX, IY: Integer; Var SX, SY: Integer);
Begin
 SX := CanvasX + LongInt(IX) * ZoomLevel Div 100;
 SY := CanvasY + LongInt(IY) * ZoomLevel Div 100;
End;

Procedure DrawImgPixel(IX, IY: Integer; Color: Byte);
Var SX, SY, Z, DX, DY: Integer;
Begin
 If (IX<0) Or (IY<0) Or (IX>=ImgW) Or (IY>=ImgH) Then Exit;
 SetLayerPixel(ActiveLayer, IX, IY, Color);
 ImageModified := True;
 ImgToScreen(IX, IY, SX, SY);
 Z := ZoomLevel Div 100;
 If Z<1 Then Z:=1;
 If Not BatchDrawing Then HideMouseCursor;
 If Z=1 Then Begin
  If Color=255 Then PutPixel(SX, SY, White) Else PutPixel(SX, SY, Color);
 End Else Begin
  For DY:=0 To Z-1 Do
   For DX:=0 To Z-1 Do
    If Color=255 Then PutPixel(SX+DX, SY+DY, White)
                 Else PutPixel(SX+DX, SY+DY, Color);
 End;
 If Not BatchDrawing Then ShowMouseCursor;
End;

{ ============================================================
   Algorithmes de dessin
  ============================================================ }

Procedure ImgLine(X1, Y1, X2, Y2: Integer; Color: Byte);
Var DX, DY, SX, SY, Err, E2: Integer;
Begin
 DX := Abs(X2-X1); DY := Abs(Y2-Y1);
 If X1<X2 Then SX:=1 Else SX:=-1;
 If Y1<Y2 Then SY:=1 Else SY:=-1;
 Err := DX - DY;
 Repeat
  DrawImgPixel(X1, Y1, Color);
  If (X1=X2) And (Y1=Y2) Then Break;
  E2 := 2*Err;
  If E2 > -DY Then Begin Err:=Err-DY; X1:=X1+SX; End;
  If E2 <  DX Then Begin Err:=Err+DX; Y1:=Y1+SY; End;
 Until False;
End;

Procedure ImgRect(X1, Y1, X2, Y2: Integer; Color: Byte; Filled: Boolean);
Var X, Y, T: Integer;
Begin
 If X1>X2 Then Begin T:=X1; X1:=X2; X2:=T; End;
 If Y1>Y2 Then Begin T:=Y1; Y1:=Y2; Y2:=T; End;
 If Filled Then Begin
  For Y:=Y1 To Y2 Do
   For X:=X1 To X2 Do DrawImgPixel(X, Y, Color);
 End Else Begin
  ImgLine(X1, Y1, X2, Y1, Color);
  ImgLine(X1, Y2, X2, Y2, Color);
  ImgLine(X1, Y1, X1, Y2, Color);
  ImgLine(X2, Y1, X2, Y2, Color);
 End;
End;

Procedure ImgEllipse(CX, CY, RX, RY: Integer; Color: Byte);
Var
 X, Y: Integer;
 D1, D2, DX, DY: LongInt;
 RX2, RY2: LongInt;
Begin
 If (RX<=0) Or (RY<=0) Then Exit;
 RX2 := LongInt(RX)*RX;
 RY2 := LongInt(RY)*RY;
 X := 0; Y := RY;
 D1 := RY2 - RX2*RY + (RX2 Div 4);
 DX := 2*RY2*X;
 DY := 2*RX2*Y;
 While DX < DY Do Begin
  DrawImgPixel(CX+X, CY+Y, Color);
  DrawImgPixel(CX-X, CY+Y, Color);
  DrawImgPixel(CX+X, CY-Y, Color);
  DrawImgPixel(CX-X, CY-Y, Color);
  If D1 < 0 Then Begin
   Inc(X); DX:=DX + 2*RY2; D1:=D1 + DX + RY2;
  End Else Begin
   Inc(X); Dec(Y); DX:=DX + 2*RY2; DY:=DY - 2*RX2;
   D1:=D1 + DX - DY + RY2;
  End;
 End;
 D2 := Round(RY2*(X+0.5)*(X+0.5) + RX2*LongInt(Y-1)*(Y-1) - RX2*RY2);
 While Y >= 0 Do Begin
  DrawImgPixel(CX+X, CY+Y, Color);
  DrawImgPixel(CX-X, CY+Y, Color);
  DrawImgPixel(CX+X, CY-Y, Color);
  DrawImgPixel(CX-X, CY-Y, Color);
  If D2 > 0 Then Begin
   Dec(Y); DY:=DY - 2*RX2; D2:=D2 + RX2 - DY;
  End Else Begin
   Dec(Y); Inc(X); DX:=DX + 2*RY2; DY:=DY - 2*RX2;
   D2:=D2 + DX - DY + RX2;
  End;
 End;
End;

Procedure FloodFill(X, Y: Integer; NewColor: Byte);
Const STACK_MAX = 4096;
Var
 StackX, StackY: Array[0..STACK_MAX-1] of Integer;
 Top: Integer;
 TargetColor: Byte;
 CX, CY: Integer;

 Procedure Push(PX, PY: Integer);
 Begin
  If Top<STACK_MAX Then Begin
   StackX[Top]:=PX; StackY[Top]:=PY; Inc(Top);
  End;
 End;

Begin
 If (X<0) Or (Y<0) Or (X>=ImgW) Or (Y>=ImgH) Then Exit;
 TargetColor := GetLayerPixel(ActiveLayer, X, Y);
 If TargetColor=NewColor Then Exit;
 Top := 0;
 Push(X, Y);
 While Top>0 Do Begin
  Dec(Top);
  CX := StackX[Top]; CY := StackY[Top];
  If (CX<0) Or (CY<0) Or (CX>=ImgW) Or (CY>=ImgH) Then Continue;
  If GetLayerPixel(ActiveLayer, CX, CY)<>TargetColor Then Continue;
  DrawImgPixel(CX, CY, NewColor);
  Push(CX+1, CY); Push(CX-1, CY);
  Push(CX, CY+1); Push(CX, CY-1);
 End;
End;

Procedure DrawWithBrush(IX, IY: Integer; Color: Byte);
Var DX, DY, R: Integer;
Begin
 R := BrushSize Div 2;
 If R<1 Then R:=1;
 For DY:=-R To R Do
  For DX:=-R To R Do
   If DX*DX + DY*DY <= R*R Then
    DrawImgPixel(IX+DX, IY+DY, Color);
End;

Procedure DrawWithPencil(IX, IY: Integer; Color: Byte);
Begin DrawImgPixel(IX, IY, Color); End;

Procedure EraseAt(IX, IY: Integer);
Var DX, DY, R: Integer;
Begin
 R := BrushSize Div 2;
 If R<1 Then R:=1;
 For DY:=-R To R Do
  For DX:=-R To R Do
   If DX*DX + DY*DY <= R*R Then
    DrawImgPixel(IX+DX, IY+DY, 255);
End;

{ ============================================================
   Filtres
  ============================================================ }

Procedure FilterInvert;
Var X, Y: Integer; V, NV: Byte;
Begin
 PushUndo;
 For Y:=0 To ImgH-1 Do
  For X:=0 To ImgW-1 Do Begin
   V := GetLayerPixel(ActiveLayer, X, Y);
   If V=255 Then Continue;
   If V>15 Then NV := 15 Else NV := Byte(15 - V);
   SetLayerPixel(ActiveLayer, X, Y, NV);
  End;
 ImageModified := True;
End;

Procedure FilterGray;
Var X, Y: Integer; V: Byte;
Begin
 PushUndo;
 For Y:=0 To ImgH-1 Do
  For X:=0 To ImgW-1 Do Begin
   V := GetLayerPixel(ActiveLayer, X, Y);
   If V=255 Then Continue;
   Case V Of
    Black, Blue, Green, Cyan, Red, Magenta, Brown, DarkGray:
     SetLayerPixel(ActiveLayer, X, Y, DarkGray);
    LightGray, LightBlue, LightGreen, LightCyan, LightRed, LightMagenta, Yellow:
     SetLayerPixel(ActiveLayer, X, Y, LightGray);
    White: SetLayerPixel(ActiveLayer, X, Y, White);
   End;
  End;
 ImageModified := True;
End;

Procedure FilterBrighter;
Var X, Y: Integer; V: Byte;
Begin
 PushUndo;
 For Y:=0 To ImgH-1 Do
  For X:=0 To ImgW-1 Do Begin
   V := GetLayerPixel(ActiveLayer, X, Y);
   If V=255 Then Continue;
   If (V<8) Then SetLayerPixel(ActiveLayer, X, Y, V + 8);
  End;
 ImageModified := True;
End;

Procedure FilterDarker;
Var X, Y: Integer; V: Byte;
Begin
 PushUndo;
 For Y:=0 To ImgH-1 Do
  For X:=0 To ImgW-1 Do Begin
   V := GetLayerPixel(ActiveLayer, X, Y);
   If V=255 Then Continue;
   If (V>=8) And (V<=15) Then SetLayerPixel(ActiveLayer, X, Y, V - 8);
  End;
 ImageModified := True;
End;

Procedure FilterBlur;
Var
 X, Y, DX, DY: Integer;
 Sum, Cnt: Integer;
 V: Byte;
 Tmp: PByteArr;
 Sz: LongInt;
Begin
 PushUndo;
 Sz := LongInt(ImgW) * ImgH;
 GetMem(Tmp, Sz);
 Move(Layers[ActiveLayer].Pixels^, Tmp^, Sz);
 For Y:=0 To ImgH-1 Do
  For X:=0 To ImgW-1 Do Begin
   Sum:=0; Cnt:=0;
   For DY:=-1 To 1 Do
    For DX:=-1 To 1 Do Begin
     If (X+DX<0) Or (X+DX>=ImgW) Or (Y+DY<0) Or (Y+DY>=ImgH) Then Continue;
     V := Tmp^[LongInt(Y+DY)*ImgW + (X+DX)];
     If V=255 Then Continue;
     Sum:=Sum + V;
     Inc(Cnt);
    End;
   If Cnt>0 Then SetLayerPixel(ActiveLayer, X, Y, Byte(Sum Div Cnt));
  End;
 FreeMem(Tmp, Sz);
 ImageModified := True;
End;

Procedure FilterSharpen;
Var
 X, Y: Integer;
 Val: Integer;
 C: Byte;
 Tmp: PByteArr;
 Sz: LongInt;
Begin
 PushUndo;
 Sz := LongInt(ImgW) * ImgH;
 GetMem(Tmp, Sz);
 Move(Layers[ActiveLayer].Pixels^, Tmp^, Sz);
 For Y:=1 To ImgH-2 Do
  For X:=1 To ImgW-2 Do Begin
   C := Tmp^[LongInt(Y)*ImgW + X];
   If C=255 Then Continue;
   Val := 5*C
         - Tmp^[LongInt(Y-1)*ImgW + X]
         - Tmp^[LongInt(Y+1)*ImgW + X]
         - Tmp^[LongInt(Y)*ImgW + (X-1)]
         - Tmp^[LongInt(Y)*ImgW + (X+1)];
   If Val<0 Then Val:=0;
   If Val>15 Then Val:=15;
   SetLayerPixel(ActiveLayer, X, Y, Byte(Val));
  End;
 FreeMem(Tmp, Sz);
 ImageModified := True;
End;

{ ============================================================
   Rotation / Symetrie
  ============================================================ }

{ Angles en dixiemes de degre, sens horaire dans les coordonnees ecran. }
Procedure RotationBasis(Angle:Integer;Clockwise:Boolean;Var C,S:Double);
Var A:Integer;R:Double;
Begin
 A:=Angle Mod 3600;If Not Clockwise Then A:=(3600-A) Mod 3600;
 Case A Of
  0:Begin C:=1;S:=0;End;900:Begin C:=0;S:=1;End;
  1800:Begin C:=-1;S:=0;End;2700:Begin C:=0;S:=-1;End;
  Else Begin R:=A*Pi/1800;C:=Cos(R);S:=Sin(R);End;
 End;
End;
Procedure RotationSize(Angle:Integer;Clockwise,Expand:Boolean;
 Var W,H:Integer);
Var C,S,V:Double;N:LongInt;
Begin
 W:=ImgW;H:=ImgH;If Not Expand Then Exit;
 RotationBasis(Angle,Clockwise,C,S);
 V:=Abs(ImgW*C)+Abs(ImgH*S);N:=Trunc(V);
 If V-N>0.000001 Then Inc(N);W:=N;
 V:=Abs(ImgW*S)+Abs(ImgH*C);N:=Trunc(V);
 If V-N>0.000001 Then Inc(N);H:=N;
End;
Procedure RotationSource(X,Y,W,H:Integer;C,S:Double;Var SX,SY:Integer);
Var DX,DY:Double;
Begin
 DX:=X-(W-1)/2;DY:=Y-(H-1)/2;
 SX:=Trunc(C*DX+S*DY+(ImgW-1)/2+0.5+65536)-65536;
 SY:=Trunc(-S*DX+C*DY+(ImgH-1)/2+0.5+65536)-65536;
End;
Function ApplyRotation(Angle:Integer;Clockwise,Expand,AllLayers,
 Transparent:Boolean):Boolean;
Var W,H,I,X,Y,SX,SY:Integer;Size:LongInt;C,S:Double;
 R:PRotationUndo;NewPixels:Array[0..MAX_LAYERS-1] Of PByteArr;
 Fill:Byte;Failed:Boolean;
Begin
 ApplyRotation:=False;
 If (Angle<0) Or (Angle>3600) Then Exit;
 If Angle Mod 3600=0 Then Begin ApplyRotation:=True;Exit;End;
 RotationSize(Angle,Clockwise,Expand,W,H);
 If (W<1) Or (H<1) Or (W>4096) Or (H>4096) Then Exit;
 If (ActiveLayer<0) Or (ActiveLayer>=LayerCount) Then Exit;
 FillChar(NewPixels,SizeOf(NewPixels),0);Size:=LongInt(W)*H;
 R:=PRotationUndo(RotationAllocate(SizeOf(TRotationUndo)));
 If R=Nil Then Exit;Failed:=False;RotationBasis(Angle,Clockwise,C,S);
 For I:=0 To MAX_LAYERS-1 Do If Layers[I].Used Then Begin
  NewPixels[I]:=PByteArr(RotationAllocate(Size));
  If NewPixels[I]=Nil Then Begin Failed:=True;Break;End;
  Fill:=BgColor;If Transparent Then Fill:=255;
  FillChar(NewPixels[I]^,Size,Fill);
  For Y:=0 To H-1 Do For X:=0 To W-1 Do Begin
   If AllLayers Or (I=ActiveLayer) Then
    RotationSource(X,Y,W,H,C,S,SX,SY)
   Else Begin SX:=X-(W-ImgW) Div 2;SY:=Y-(H-ImgH) Div 2;End;
   If (SX>=0) And (SY>=0) And (SX<ImgW) And (SY<ImgH) Then
    NewPixels[I]^[LongInt(Y)*W+X]:=
     Layers[I].Pixels^[LongInt(SY)*ImgW+SX];
  End;
 End;
 If Failed Then Begin
  For I:=0 To MAX_LAYERS-1 Do If NewPixels[I]<>Nil Then
   FreeMem(NewPixels[I],Size);
  FreeMem(R,SizeOf(TRotationUndo));Exit;
 End;
 R^.Width:=ImgW;R^.Height:=ImgH;R^.Count:=LayerCount;
 R^.Active:=ActiveLayer;R^.Modified:=ImageModified;
 R^.Selection:=SelectionActive;R^.Rect:=SelectionRect;
 R^.Path:=WorkingPath;R^.PathPoint:=WorkingPathSelected;
 R^.DPI:=ImageDPI;R^.Brush:=BrushSize;
 For I:=0 To MAX_LAYERS-1 Do Begin
  R^.Saved[I]:=Layers[I];RetainMesh(R^.Saved[I].Mesh);
 End;
 MakeUndoRoom;RotationUndo[UndoCount]:=R;
 UndoBuffers[UndoCount]:=Nil;Inc(UndoCount);
 For I:=0 To MAX_LAYERS-1 Do Layers[I].Pixels:=NewPixels[I];
 ImgW:=W;ImgH:=H;SelectionActive:=False;ImageModified:=True;
 ApplyRotation:=True;
End;
{ Reechantillonnage en RGB, transparence premultipliee, retour palette VGA. }
Function ResizeWeight(T:Double;Method:Integer):Double;
Var A:Double;
Begin
 T:=Abs(T);ResizeWeight:=0;
 If Method=3 Then Begin
  If T<1 Then ResizeWeight:=(4-6*T*T+3*T*T*T)/6
   Else If T<2 Then ResizeWeight:=(2-T)*(2-T)*(2-T)/6;
 End Else Begin
  A:=-0.5;If Method=4 Then A:=-0.75;
  If T<1 Then ResizeWeight:=(A+2)*T*T*T-(A+3)*T*T+1
  Else If T<2 Then ResizeWeight:=A*T*T*T-5*A*T*T+8*A*T-4*A;
 End;
End;
Function ResizeSample(Layer:Integer;X,Y:Double;Method:Integer):Byte;
Var IX,IY,J,K,Color,Best:Integer;
 R,G,B,Alpha,Weight,WX,WY,DX,DY,Dist,BestDist:Double;
 Function Pixel(PX,PY:Integer):Byte;
 Begin
  PX:=Max(0,Min(ImgW-1,PX));PY:=Max(0,Min(ImgH-1,PY));
  If Layer<0 Then Pixel:=Composite(PX,PY)
   Else Pixel:=GetLayerPixel(Layer,PX,PY);
 End;
 Procedure Accumulate(PX,PY:Integer;Value:Double);
 Var V:Byte;
 Begin
  V:=Pixel(PX,PY);If V=255 Then Exit;V:=V And 15;
  Alpha:=Alpha+Value;R:=R+VGA_R[V]*Value;
  G:=G+VGA_G[V]*Value;B:=B+VGA_B[V]*Value;
 End;
Begin
 If Method=0 Then Begin
  ResizeSample:=Pixel(Trunc(X+0.5+65536)-65536,
   Trunc(Y+0.5+65536)-65536);Exit;
 End;
 IX:=Trunc(X+65536)-65536;IY:=Trunc(Y+65536)-65536;
 DX:=X-IX;DY:=Y-IY;R:=0;G:=0;B:=0;Alpha:=0;
 If Method=1 Then Begin
  For J:=0 To 1 Do For K:=0 To 1 Do Begin
   WX:=1-DX;If K=1 Then WX:=DX;
   WY:=1-DY;If J=1 Then WY:=DY;Accumulate(IX+K,IY+J,WX*WY);
  End;
 End Else For J:=-1 To 2 Do For K:=-1 To 2 Do Begin
  Weight:=ResizeWeight(K-DX,Method)*ResizeWeight(J-DY,Method);
  If Weight<>0 Then Accumulate(IX+K,IY+J,Weight);
 End;
 ResizeSample:=255;If Alpha<0.5 Then Exit;
 R:=R/Alpha;G:=G/Alpha;B:=B/Alpha;
 If R<0 Then R:=0 Else If R>255 Then R:=255;
 If G<0 Then G:=0 Else If G>255 Then G:=255;
 If B<0 Then B:=0 Else If B>255 Then B:=255;
 Best:=0;BestDist:=1E30;
 For Color:=0 To 15 Do Begin
  Dist:=Sqr(R-VGA_R[Color])+Sqr(G-VGA_G[Color])+Sqr(B-VGA_B[Color]);
  If Dist<BestDist Then Begin BestDist:=Dist;Best:=Color;End;
 End;
 ResizeSample:=Best;
End;
Function ApplyImageSize(W,H:Integer;DPI:Double;Method:Integer;
 ScaleBrush:Boolean):Boolean;
Var I,X,Y:Integer;Size:LongInt;R:PRotationUndo;Failed:Boolean;
 NewPixels:Array[0..MAX_LAYERS-1] Of PByteArr;SX,SY,Scale:Double;
Begin
 ApplyImageSize:=False;
 If (W<1) Or (H<1) Or (W>4096) Or (H>4096) Or
    (DPI<1) Or (DPI>9600) Or (Method<0) Or (Method>4) Then Exit;
 If (W=ImgW) And (H=ImgH) And (Abs(DPI-ImageDPI)<0.0001) Then Begin
  ApplyImageSize:=True;Exit;
 End;
 FillChar(NewPixels,SizeOf(NewPixels),0);Size:=LongInt(W)*H;
 R:=PRotationUndo(RotationAllocate(SizeOf(TRotationUndo)));
 If R=Nil Then Exit;Failed:=False;
 For I:=0 To MAX_LAYERS-1 Do If Layers[I].Used Then Begin
  NewPixels[I]:=PByteArr(RotationAllocate(Size));
  If NewPixels[I]=Nil Then Begin Failed:=True;Break;End;
  If (W=ImgW) And (H=ImgH) Then Move(Layers[I].Pixels^,NewPixels[I]^,Size)
  Else For Y:=0 To H-1 Do Begin
   SY:=(Y+0.5)*ImgH/H-0.5;
   For X:=0 To W-1 Do Begin
    SX:=(X+0.5)*ImgW/W-0.5;
    NewPixels[I]^[LongInt(Y)*W+X]:=ResizeSample(I,SX,SY,Method);
   End;
  End;
 End;
 If Failed Then Begin
  For I:=0 To MAX_LAYERS-1 Do If NewPixels[I]<>Nil Then
   FreeMem(NewPixels[I],Size);
  FreeMem(R,SizeOf(TRotationUndo));Exit;
 End;
 R^.Width:=ImgW;R^.Height:=ImgH;R^.Count:=LayerCount;
 R^.Active:=ActiveLayer;R^.Modified:=ImageModified;
 R^.Selection:=SelectionActive;R^.Rect:=SelectionRect;
 R^.Path:=WorkingPath;R^.PathPoint:=WorkingPathSelected;
 R^.DPI:=ImageDPI;R^.Brush:=BrushSize;
 For I:=0 To MAX_LAYERS-1 Do Begin
  R^.Saved[I]:=Layers[I];RetainMesh(R^.Saved[I].Mesh);
 End;
 MakeUndoRoom;RotationUndo[UndoCount]:=R;UndoBuffers[UndoCount]:=Nil;
 Inc(UndoCount);
 Scale:=Sqrt((W/ImgW)*(H/ImgH));
 If ScaleBrush Then BrushSize:=Max(1,Min(255,Round(BrushSize*Scale)));
 For I:=0 To MAX_LAYERS-1 Do Layers[I].Pixels:=NewPixels[I];
 ImgW:=W;ImgH:=H;ImageDPI:=DPI;ImageModified:=True;
 SelectionActive:=False;ApplyImageSize:=True;
End;

Type TBlurPixels=Array[0..MAX_LAYERS-1] Of PByteArr;
 TBlurOptions=Record
  Angle,Distance,Amount,Passes,Samples,Edges:Integer;
  AllLayers,Dither:Boolean;
 End;
Function BlurPalette(R,G,B:Double;X,Y:Integer;Dither:Boolean):Byte;
Const Bayer:Array[0..15] Of Byte=(0,8,2,10,12,4,14,6,3,11,1,9,15,7,13,5);
Var I,First,Second:Integer;D,D1,D2,T,Den,DR,DG,DB:Double;
Begin
 First:=0;Second:=0;D1:=1E30;D2:=1E30;
 For I:=0 To 15 Do Begin
  D:=Sqr(R-VGA_R[I])+Sqr(G-VGA_G[I])+Sqr(B-VGA_B[I]);
  If D<D1 Then Begin D2:=D1;Second:=First;D1:=D;First:=I;End
  Else If D<D2 Then Begin D2:=D;Second:=I;End;
 End;
 BlurPalette:=First;If Not Dither Or (D1<0.000001) Then Exit;
 DR:=VGA_R[Second]-VGA_R[First];DG:=VGA_G[Second]-VGA_G[First];
 DB:=VGA_B[Second]-VGA_B[First];Den:=DR*DR+DG*DG+DB*DB;
 If Den=0 Then Exit;
 T:=((R-VGA_R[First])*DR+(G-VGA_G[First])*DG+
  (B-VGA_B[First])*DB)/Den;
 If T>(Bayer[(Y And 3)*4+(X And 3)]+0.5)/16 Then BlurPalette:=Second;
End;
Function BlurCoordinate(V,Size,Edge:Integer):Integer;
Begin
 If Edge=0 Then V:=Max(0,Min(Size-1,V))
 Else If Edge=1 Then Begin
  If Size=1 Then V:=0
  Else Begin
   V:=V Mod (Size*2);If V<0 Then Inc(V,Size*2);
   If V>=Size Then V:=Size*2-1-V;
  End;
 End;
 BlurCoordinate:=V;
End;
Function BlurPixel(Source:PByteArr;X,Y:Integer;Const O:TBlurOptions;
 C,S:Double):Byte;
Var I,SX,SY,Value:Integer;T,R,G,B,A,Weight,OriginWeight:Double;
 Procedure Accumulate(PX,PY:Integer;W:Double);
 Var V:Byte;
 Begin
  PX:=BlurCoordinate(PX,ImgW,O.Edges);PY:=BlurCoordinate(PY,ImgH,O.Edges);
  If (PX<0) Or (PY<0) Or (PX>=ImgW) Or (PY>=ImgH) Then Exit;
  V:=Source^[LongInt(PY)*ImgW+PX];If V=255 Then Exit;
  V:=V And 15;A:=A+W;R:=R+VGA_R[V]*W;
  G:=G+VGA_G[V]*W;B:=B+VGA_B[V]*W;
 End;
Begin
 If (O.Distance=0) Or (O.Amount=0) Then Begin
  BlurPixel:=Source^[LongInt(Y)*ImgW+X];Exit;
 End;
 R:=0;G:=0;B:=0;A:=0;Weight:=O.Amount/(100.0*O.Samples);
 For I:=0 To O.Samples-1 Do Begin
  T:=(I/(O.Samples-1)-0.5)*O.Distance;
  SX:=Trunc(X+C*T+0.5+65536)-65536;
  SY:=Trunc(Y+S*T+0.5+65536)-65536;Accumulate(SX,SY,Weight);
 End;
 OriginWeight:=1-O.Amount/100.0;Accumulate(X,Y,OriginWeight);
 BlurPixel:=255;If A<0.5 Then Exit;
 BlurPixel:=BlurPalette(R/A,G/A,B/A,X,Y,O.Dither);
End;
Function BlurOptionsValid(Const O:TBlurOptions):Boolean;
Begin
 BlurOptionsValid:=(O.Angle>=0) And (O.Angle<=3600) And
  (O.Distance>=0) And (O.Distance<=512) And (O.Amount>=0) And
  (O.Amount<=100) And (O.Passes>=1) And (O.Passes<=8) And
  (O.Samples>=3) And (O.Samples<=1025) And (O.Edges>=0) And (O.Edges<=2);
End;
Function BuildBlurLayer(Source:PByteArr;Const O:TBlurOptions;
 Progress:Boolean;Var Output:PByteArr):Boolean;
Var A,B,Tmp:PByteArr;Size:LongInt;X,Y,Pass:Integer;C,S:Double;K:Char;
 Failed:Boolean;
Begin
 BuildBlurLayer:=False;Output:=Nil;Size:=LongInt(ImgW)*ImgH;
 A:=PByteArr(RotationAllocate(Size));B:=PByteArr(RotationAllocate(Size));
 If (A=Nil) Or (B=Nil) Then Begin
  If A<>Nil Then FreeMem(A,Size);If B<>Nil Then FreeMem(B,Size);Exit;
 End;
 Move(Source^,A^,Size);RotationBasis(O.Angle,True,C,S);Failed:=False;
 For Pass:=1 To O.Passes Do Begin
  For Y:=0 To ImgH-1 Do Begin
   If Progress And (Y Mod 16=0) Then Begin
    HideMouseCursor;
    FillRect(20,ScreenHeight-45,ScreenWidth-20,ScreenHeight-23,LightGray);
    SetColor(Black);OutTextXY(28,ScreenHeight-38,
     'Calcul du flou - passe '+IntToStr(Pass)+'/'+IntToStr(O.Passes)+
     ' - '+IntToStr(LongInt(Y)*100 Div ImgH)+'% - Echap : annuler');
    ShowMouseCursor;
   End;
   If Progress Then If KeyPressed Then Begin
    K:=ReadKey;If K=#27 Then Failed:=True;
   End;
   If Failed Then Break;
   For X:=0 To ImgW-1 Do B^[LongInt(Y)*ImgW+X]:=BlurPixel(A,X,Y,O,C,S);
  End;
  If Failed Then Break;Tmp:=A;A:=B;B:=Tmp;
 End;
 FreeMem(B,Size);
 If Failed Then FreeMem(A,Size)
 Else Begin Output:=A;BuildBlurLayer:=True;End;
End;
Procedure FreeBlurPixels(Var Pixels:TBlurPixels);
Var I:Integer;
Begin
 For I:=0 To MAX_LAYERS-1 Do If Pixels[I]<>Nil Then Begin
  FreeMem(Pixels[I],LongInt(ImgW)*ImgH);Pixels[I]:=Nil;
 End;
End;
Function BuildBlurPixels(Const O:TBlurOptions;Progress:Boolean;
 Var Pixels:TBlurPixels):Boolean;
Var I:Integer;Size:LongInt;OK:Boolean;
Begin
 BuildBlurPixels:=False;FillChar(Pixels,SizeOf(Pixels),0);
 If Not BlurOptionsValid(O) Or (ImgW<1) Or (ImgH<1) Or
  (ImgW>4096) Or (ImgH>4096) Then Exit;
 Size:=LongInt(ImgW)*ImgH;
 For I:=0 To MAX_LAYERS-1 Do If Layers[I].Used Then Begin
  If O.AllLayers Or (I=ActiveLayer) Then
   OK:=BuildBlurLayer(Layers[I].Pixels,O,Progress,Pixels[I])
  Else Begin
   Pixels[I]:=PByteArr(RotationAllocate(Size));OK:=Pixels[I]<>Nil;
   If OK Then Move(Layers[I].Pixels^,Pixels[I]^,Size);
  End;
  If Not OK Then Begin FreeBlurPixels(Pixels);Exit;End;
 End;
 BuildBlurPixels:=True;
End;
Function ApplyMotionBlur(Const O:TBlurOptions;Progress:Boolean):Boolean;
Var Pixels:TBlurPixels;R:PRotationUndo;I:Integer;
Begin
 ApplyMotionBlur:=False;If Not BlurOptionsValid(O) Then Exit;
 If (O.Amount=0) Or (O.Distance=0) Then Begin ApplyMotionBlur:=True;Exit;End;
 R:=PRotationUndo(RotationAllocate(SizeOf(TRotationUndo)));
 If R=Nil Then Exit;
 If Not BuildBlurPixels(O,Progress,Pixels) Then Begin
  FreeMem(R,SizeOf(TRotationUndo));Exit;
 End;
 R^.Width:=ImgW;R^.Height:=ImgH;R^.Count:=LayerCount;
 R^.Active:=ActiveLayer;R^.Modified:=ImageModified;
 R^.Selection:=SelectionActive;R^.Rect:=SelectionRect;
 R^.Path:=WorkingPath;R^.PathPoint:=WorkingPathSelected;
 R^.DPI:=ImageDPI;R^.Brush:=BrushSize;
 For I:=0 To MAX_LAYERS-1 Do Begin
  R^.Saved[I]:=Layers[I];RetainMesh(R^.Saved[I].Mesh);
 End;
 MakeUndoRoom;RotationUndo[UndoCount]:=R;UndoBuffers[UndoCount]:=Nil;
 Inc(UndoCount);
 For I:=0 To MAX_LAYERS-1 Do Layers[I].Pixels:=Pixels[I];
 ImageModified:=True;ApplyMotionBlur:=True;
End;

Type TSharpenOptions=Record
 Amount,Radius,Threshold,Halo:Integer;
 Luminance,AllLayers,Dither:Boolean;
 End;
 TSharpValue=Record R,G,B,A:Single;End;
 TSharpValues=Array[0..16777215] Of TSharpValue;
 PSharpValues=^TSharpValues;
Function SharpOptionsValid(Const O:TSharpenOptions):Boolean;
Begin
 SharpOptionsValid:=(O.Amount>=0) And (O.Amount<=500) And
  (O.Radius>=0) And (O.Radius<=200) And (O.Threshold>=0) And
  (O.Threshold<=255) And (O.Halo>=0) And (O.Halo<=100);
End;
Function SharpProgress(Const Phase:String;Row:Integer;Progress:Boolean):Boolean;
Var K:Char;
Begin
 SharpProgress:=True;If Not Progress Then Exit;
 If Row Mod 16=0 Then Begin
  HideMouseCursor;
  FillRect(20,ScreenHeight-45,ScreenWidth-20,ScreenHeight-23,LightGray);
  SetColor(Black);OutTextXY(28,ScreenHeight-38,
   'Nettete - '+Phase+' '+IntToStr(LongInt(Row)*100 Div ImgH)+
   '% - Echap : annuler');ShowMouseCursor;
 End;
 If KeyPressed Then Begin K:=ReadKey;SharpProgress:=K<>#27;End;
End;
Function BuildSharpLayer(Source:PByteArr;Const O:TSharpenOptions;
 Progress:Boolean;Var Output:PByteArr):Boolean;
Var Temp:PSharpValues;Size,TempSize,Index:LongInt;
 X,Y,J,R,XX,YY,Color:Integer;Kernel:Array[-60..60] Of Double;
 Sigma,Sum,W,Red,Green,Blue,Alpha,SR,SG,SB,DR,DG,DB,DY,
 Magnitude,Gain,V:Double;Failed:Boolean;
 Function Clamp(Value:Double):Double;
 Begin
  If Value<0 Then Value:=0 Else If Value>255 Then Value:=255;
  Clamp:=Value;
 End;
Begin
 BuildSharpLayer:=False;Output:=Nil;Size:=LongInt(ImgW)*ImgH;
 If (O.Amount=0) Or (O.Radius=0) Then Begin
  Output:=PByteArr(RotationAllocate(Size));If Output=Nil Then Exit;
  Move(Source^,Output^,Size);BuildSharpLayer:=True;Exit;
 End;
 TempSize:=Size*SizeOf(TSharpValue);
 Temp:=PSharpValues(RotationAllocate(TempSize));
 Output:=PByteArr(RotationAllocate(Size));
 If (Temp=Nil) Or (Output=Nil) Then Begin
  If Temp<>Nil Then FreeMem(Temp,TempSize);
  If Output<>Nil Then FreeMem(Output,Size);Output:=Nil;Exit;
 End;
 Sigma:=O.Radius/10.0;R:=Trunc(Sigma*3);
 If R<Sigma*3 Then Inc(R);R:=Min(60,Max(1,R));Sum:=0;
 For J:=-R To R Do Begin
  Kernel[J]:=Exp(-(J*1.0*J)/(2*Sigma*Sigma));Sum:=Sum+Kernel[J];
 End;
 For J:=-R To R Do Kernel[J]:=Kernel[J]/Sum;
 Failed:=False;
 For Y:=0 To ImgH-1 Do Begin
  If Not SharpProgress('horizontal',Y,Progress) Then Begin
  Failed:=True;Break;End;
  For X:=0 To ImgW-1 Do Begin
   Red:=0;Green:=0;Blue:=0;Alpha:=0;
   For J:=-R To R Do Begin
    XX:=Max(0,Min(ImgW-1,X+J));Color:=Source^[LongInt(Y)*ImgW+XX];
    If Color<>255 Then Begin
     Color:=Color And 15;W:=Kernel[J];Alpha:=Alpha+W;
     Red:=Red+VGA_R[Color]*W;Green:=Green+VGA_G[Color]*W;
     Blue:=Blue+VGA_B[Color]*W;
    End;
   End;
   Index:=LongInt(Y)*ImgW+X;Temp^[Index].R:=Red;Temp^[Index].G:=Green;
   Temp^[Index].B:=Blue;Temp^[Index].A:=Alpha;
  End;
 End;
 If Not Failed Then For Y:=0 To ImgH-1 Do Begin
  If Not SharpProgress('vertical',Y,Progress) Then Begin Failed:=True;Break;End;
  For X:=0 To ImgW-1 Do Begin
   Index:=LongInt(Y)*ImgW+X;Color:=Source^[Index];Output^[Index]:=Color;
   If Color=255 Then Continue;
   Red:=0;Green:=0;Blue:=0;Alpha:=0;
   For J:=-R To R Do Begin
    YY:=Max(0,Min(ImgH-1,Y+J));Index:=LongInt(YY)*ImgW+X;W:=Kernel[J];
    Red:=Red+Temp^[Index].R*W;Green:=Green+Temp^[Index].G*W;
    Blue:=Blue+Temp^[Index].B*W;Alpha:=Alpha+Temp^[Index].A*W;
   End;
   If Alpha<0.000001 Then Continue;
   Color:=Color And 15;SR:=VGA_R[Color];SG:=VGA_G[Color];SB:=VGA_B[Color];
   DR:=SR-Red/Alpha;DG:=SG-Green/Alpha;DB:=SB-Blue/Alpha;
   DY:=0.299*DR+0.587*DG+0.114*DB;
   If O.Luminance Then Magnitude:=Abs(DY)
   Else Begin
    Magnitude:=Abs(DR);If Abs(DG)>Magnitude Then Magnitude:=Abs(DG);
    If Abs(DB)>Magnitude Then Magnitude:=Abs(DB);
   End;
   If Magnitude<=O.Threshold Then Continue;
   V:=Magnitude/64;If V>1 Then V:=1;
   Gain:=O.Amount/100.0*(1-O.Halo/100.0*V);
   If O.Luminance Then Begin DR:=DY;DG:=DY;DB:=DY;End;
   Output^[LongInt(Y)*ImgW+X]:=BlurPalette(Clamp(SR+Gain*DR),
    Clamp(SG+Gain*DG),Clamp(SB+Gain*DB),X,Y,O.Dither);
  End;
 End;
 FreeMem(Temp,TempSize);
 If Failed Then Begin FreeMem(Output,Size);Output:=Nil;End
 Else BuildSharpLayer:=True;
End;
Function BuildSharpPixels(Const O:TSharpenOptions;Progress:Boolean;
 Var Pixels:TBlurPixels):Boolean;
Var I:Integer;Size:LongInt;OK:Boolean;
Begin
 BuildSharpPixels:=False;FillChar(Pixels,SizeOf(Pixels),0);
 If Not SharpOptionsValid(O) Or (ImgW<1) Or (ImgH<1) Or
  (ImgW>4096) Or (ImgH>4096) Then Exit;
 Size:=LongInt(ImgW)*ImgH;
 For I:=0 To MAX_LAYERS-1 Do If Layers[I].Used Then Begin
  If O.AllLayers Or (I=ActiveLayer) Then
   OK:=BuildSharpLayer(Layers[I].Pixels,O,Progress,Pixels[I])
  Else Begin
   Pixels[I]:=PByteArr(RotationAllocate(Size));OK:=Pixels[I]<>Nil;
   If OK Then Move(Layers[I].Pixels^,Pixels[I]^,Size);
  End;
  If Not OK Then Begin FreeBlurPixels(Pixels);Exit;End;
 End;
 BuildSharpPixels:=True;
End;
Function ApplySharpen(Const O:TSharpenOptions;Progress:Boolean):Boolean;
Var Pixels:TBlurPixels;R:PRotationUndo;I:Integer;
Begin
 ApplySharpen:=False;If Not SharpOptionsValid(O) Then Exit;
 If (O.Amount=0) Or (O.Radius=0) Then Begin ApplySharpen:=True;Exit;End;
 R:=PRotationUndo(RotationAllocate(SizeOf(TRotationUndo)));
 If R=Nil Then Exit;
 If Not BuildSharpPixels(O,Progress,Pixels) Then Begin
  FreeMem(R,SizeOf(TRotationUndo));Exit;
 End;
 R^.Width:=ImgW;R^.Height:=ImgH;R^.Count:=LayerCount;
 R^.Active:=ActiveLayer;R^.Modified:=ImageModified;
 R^.Selection:=SelectionActive;R^.Rect:=SelectionRect;
 R^.Path:=WorkingPath;R^.PathPoint:=WorkingPathSelected;
 R^.DPI:=ImageDPI;R^.Brush:=BrushSize;
 For I:=0 To MAX_LAYERS-1 Do Begin
  R^.Saved[I]:=Layers[I];RetainMesh(R^.Saved[I].Mesh);
 End;
 MakeUndoRoom;RotationUndo[UndoCount]:=R;UndoBuffers[UndoCount]:=Nil;
 Inc(UndoCount);
 For I:=0 To MAX_LAYERS-1 Do Layers[I].Pixels:=Pixels[I];
 ImageModified:=True;ApplySharpen:=True;
End;

Type TMeshBytes=Array[0..33554431] Of Byte;PMeshBytes=^TMeshBytes;
Function MeshNumber(Const Text:String;Var Value:Double):Boolean;
Var I,Code:Integer;
Begin
 MeshNumber:=False;If Text='' Then Exit;
 For I:=1 To Length(Text) Do
  If Not (Text[I] In ['0'..'9','+','-','.','e','E']) Then Exit;
 Val(Text,Value,Code);If Code<>0 Then Exit;
 MeshNumber:=(Value>=-1E12) And (Value<=1E12) And
  ((Value=0) Or (Abs(Value)>=1E-30));
End;
Function MeshToken(Var Line:String):String;
Var I:Integer;
Begin
 While Length(Line)>0 Do Begin
  If Ord(Line[1])>32 Then Break;Delete(Line,1,1);
 End;
 I:=1;While I<=Length(Line) Do Begin If Ord(Line[I])<=32 Then Break;Inc(I);End;
 MeshToken:=Copy(Line,1,I-1);Delete(Line,1,I);
End;
Function MeshVertex(M:PMesh;X,Y,Z:Double):Boolean;
Var I:LongInt;
Begin
 MeshVertex:=False;If M^.VertexCount>=120000 Then Exit;
 I:=M^.VertexCount;M^.Vertices^[I].X:=X;M^.Vertices^[I].Y:=Y;
 M^.Vertices^[I].Z:=Z;
 If I=0 Then Begin M^.Minimum:=M^.Vertices^[I];M^.Maximum:=M^.Vertices^[I];End
 Else Begin
  If X<M^.Minimum.X Then M^.Minimum.X:=X;
  If Y<M^.Minimum.Y Then M^.Minimum.Y:=Y;
  If Z<M^.Minimum.Z Then M^.Minimum.Z:=Z;
  If X>M^.Maximum.X Then M^.Maximum.X:=X;
  If Y>M^.Maximum.Y Then M^.Maximum.Y:=Y;
  If Z>M^.Maximum.Z Then M^.Maximum.Z:=Z;
 End;
 Inc(M^.VertexCount);MeshVertex:=True;
End;
Function MeshFace(M:PMesh;A,B,C:LongInt):Boolean;
Var I:LongInt;
Begin
 MeshFace:=False;
 If (M^.TriangleCount>=40000) Or (A<0) Or (B<0) Or (C<0) Or
  (A>=M^.VertexCount) Or (B>=M^.VertexCount) Or (C>=M^.VertexCount) Then Exit;
 I:=M^.TriangleCount;M^.Triangles^[I].A:=A;M^.Triangles^[I].B:=B;
 M^.Triangles^[I].C:=C;Inc(M^.TriangleCount);MeshFace:=True;
End;
Function MeshLong(Data:PMeshBytes;P:LongInt):LongWord;
Begin
 MeshLong:=LongWord(Data^[P]) Or (LongWord(Data^[P+1]) Shl 8) Or
  (LongWord(Data^[P+2]) Shl 16) Or (LongWord(Data^[P+3]) Shl 24);
End;
Function MeshFloat(Data:PMeshBytes;P:LongInt;Var Value:Double):Boolean;
Var Bits:LongWord;S:Single;
Begin
 MeshFloat:=False;Bits:=MeshLong(Data,P);
 If Bits And $7F800000=$7F800000 Then Exit;
 If (Bits And $7F800000=0) And (Bits And $007FFFFF<>0) Then Exit;
 Move(Bits,S,4);Value:=S;MeshFloat:=(Value>=-1E12) And (Value<=1E12) And
  ((Value=0) Or (Abs(Value)>=1E-30));
End;
Function ReadMesh(Const Name:String;Var Model:PMesh;Var Error:String):Boolean;
Var F:File;Data:PMeshBytes;Size,Bytes,P,Start,N,FaceIndex,First,Last,
 Index:LongInt;OldMode:Byte;M:PMesh;Failed,Binary,OBJ,LongLine:Boolean;
 Line,Key,Token:String;X,Y,Z:Double;I,J,Code,VerticesInFace:Integer;
 Function Number:Double;
 Var V:Double;
 Begin
  Token:=MeshToken(Line);V:=0;
  If Not MeshNumber(Token,V) Then Failed:=True;Number:=V;
 End;
Begin
 ReadMesh:=False;Model:=Nil;Data:=Nil;Error:='';M:=Nil;
 OBJ:=ExtractExt(Name)='.OBJ';
 If Not OBJ And (ExtractExt(Name)<>'.STL') Then Begin
  Error:='Formats acceptes : OBJ et STL.';Exit;
 End;
 Assign(F,Name);OldMode:=FileMode;FileMode:=0;
 {$I-}Reset(F,1);{$I+}FileMode:=OldMode;
 If IOResult<>0 Then Begin Error:='Fichier inaccessible.';Exit;End;
 {$I-}Size:=FileSize(F);{$I+}Failed:=IOResult<>0;
 If (Size<1) Or (Size>33554432) Then Failed:=True;
 If Not Failed Then Begin
  Data:=PMeshBytes(RotationAllocate(Size));If Data=Nil Then Failed:=True;
  If Not Failed Then Begin
   {$I-}BlockRead(F,Data^,Size,Bytes);{$I+}
   Failed:=(IOResult<>0) Or (Bytes<>Size);
  End;
 End;
 {$I-}Close(F);{$I+}If IOResult<>0 Then Failed:=True;
 If Not Failed Then Begin
  M:=PMesh(RotationAllocate(SizeOf(TMesh)));
  If M<>Nil Then Begin
   FillChar(M^,SizeOf(M^),0);M^.References:=1;M^.Source:=Name;
   M^.SourceSize:=Size;
   M^.Vertices:=PMeshVertices(RotationAllocate(SizeOf(TMeshVertices)));
   M^.Triangles:=PMeshTriangles(RotationAllocate(SizeOf(TMeshTriangles)));
   Failed:=(M^.Vertices=Nil) Or (M^.Triangles=Nil);
  End Else Failed:=True;
 End;
 If Not Failed Then Begin
  Binary:=False;N:=0;
  If Not OBJ And (Size>=84) Then Begin
   N:=MeshLong(Data,80);
   If (N>0) And (N<=40000) Then Binary:=Size=84+N*50;
  End;
  If Binary Then Begin
   M^.Format:='STL binaire';P:=84;
   For FaceIndex:=0 To N-1 Do Begin
    First:=M^.VertexCount;Inc(P,12);
    For J:=0 To 2 Do Begin
     If Not MeshFloat(Data,P,X) Then Failed:=True;
     If Not MeshFloat(Data,P+4,Y) Then Failed:=True;
     If Not MeshFloat(Data,P+8,Z) Then Failed:=True;Inc(P,12);
     If Not Failed Then If Not MeshVertex(M,X,Y,Z) Then Failed:=True;
    End;
    If Failed Then Break;
    If Not MeshFace(M,First,First+1,First+2) Then Begin Failed:=True;Break;End;
    Inc(P,2);
   End;
  End Else Begin
   If OBJ Then M^.Format:='Wavefront OBJ' Else M^.Format:='STL ASCII';
   P:=0;VerticesInFace:=0;First:=0;
   If Size>=3 Then If (Data^[0]=239) And (Data^[1]=187) And
    (Data^[2]=191) Then P:=3;
   While (P<Size) And Not Failed Do Begin
    Line:='';LongLine:=False;
    While P<Size Do Begin
     I:=Data^[P];Inc(P);If I In [10,13] Then Break;
     If Length(Line)<255 Then Line:=Line+Chr(I) Else LongLine:=True;
    End;
    I:=Pos('#',Line);If I>0 Then Delete(Line,I,255);
    Key:=UpperStr(MeshToken(Line));If Key='' Then Continue;
    If LongLine Then Begin Error:='Ligne geometrique trop longue (255).';
    Failed:=True; Break; End;
    If (OBJ And (Key='V')) Or (Not OBJ And (Key='VERTEX')) Then Begin
     X:=Number;Y:=Number;Z:=Number;
     If Not Failed Then If Not MeshVertex(M,X,Y,Z) Then Failed:=True;
     If Not OBJ Then Begin
      Inc(VerticesInFace);
      If VerticesInFace=3 Then Begin
       First:=M^.VertexCount-3;
       If Not MeshFace(M,First,First+1,First+2) Then Failed:=True;
       VerticesInFace:=0;
      End;
     End;
    End Else If OBJ And (Key='F') Then Begin
     I:=0;First:=-1;Last:=-1;
     Repeat
      Token:=MeshToken(Line);If Token='' Then Break;
      J:=Pos('/',Token);If J>0 Then Delete(Token,J,255);
      Val(Token,Index,Code);
      If (Code<>0) Or (Index=0) Then Begin Failed:=True;Break;End;
      If Index<0 Then Index:=M^.VertexCount+Index Else Dec(Index);
      If (Index<0) Or (Index>=M^.VertexCount) Then Begin Failed:=True;Break;End;
      If I=0 Then First:=Index Else If I>1 Then
       If Not MeshFace(M,First,Last,Index) Then Failed:=True;
      Last:=Index;Inc(I);
     Until Failed;
     If I<3 Then Failed:=True;
    End Else If OBJ Then Begin
     If (Key='O') Or (Key='G') Then Inc(M^.Groups);
     If Key='USEMTL' Then Inc(M^.Materials);
    End;
   End;
   If Not OBJ And (VerticesInFace<>0) Then Failed:=True;
  End;
  If (M^.TriangleCount=0) Or (M^.VertexCount<3) Then Failed:=True;
  If Not Failed Then If (M^.Minimum.X=M^.Maximum.X) And
   (M^.Minimum.Y=M^.Maximum.Y) And (M^.Minimum.Z=M^.Maximum.Z) Then
   Failed:=True;
 End;
 If Data<>Nil Then FreeMem(Data,Size);
 If Failed Then Begin
  ReleaseMesh(M);If Error='' Then
   Error:='Modele invalide ou limite : 120000 sommets / 40000 triangles.';
 End Else Begin Model:=M;ReadMesh:=True;End;
End;

Type TMeshProjected=Record X,Y,Z,WX,WY,WZ:Single;End;
 TMeshProjection=Array[0..119999] Of TMeshProjected;
 PMeshProjection=^TMeshProjection;
 TMeshDepth=Array[0..16777215] Of Single;PMeshDepth=^TMeshDepth;
Function MeshMin(A,B:Double):Double;
Begin If A<B Then MeshMin:=A Else MeshMin:=B;End;
Function MeshMax(A,B:Double):Double;
Begin If A>B Then MeshMax:=A Else MeshMax:=B;End;
Function MeshOptionsValid(Const O:TMeshOptions):Boolean;
Begin
 MeshOptionsValid:=(O.RX>=-3600) And (O.RX<=3600) And
  (O.RY>=-3600) And (O.RY<=3600) And (O.RZ>=-3600) And (O.RZ<=3600)
  And (O.Scale>=10) And (O.Scale<=400) And
  (O.OffsetX>=-100) And (O.OffsetX<=100) And
  (O.OffsetY>=-100) And (O.OffsetY<=100) And
  (O.Mode>=0) And (O.Mode<=2) And (O.Color>=0) And (O.Color<=15);
End;
Procedure DefaultMeshOptions(Var O:TMeshOptions);
Begin
 FillChar(O,SizeOf(O),0);O.RX:=200;O.RY:=-300;O.Scale:=100;
 O.Color:=7;O.Mode:=2;O.Perspective:=True;O.Dither:=True;
End;
Function PaintWeight(Angle:Double;Const F:TPaintFalloff):Double;
Var T:Double;
Begin
 T:=0;
 If Angle<=F.LowAngle Then T:=1
 Else If Angle<F.HighAngle Then
  T:=(F.HighAngle-Angle)/(F.HighAngle-F.LowAngle);
 If F.Smooth Then T:=T*T*(3-2*T);
 PaintWeight:=T*F.Opacity/100;
End;

Type TPaintHits=Array[0..65535] Of LongInt;
 PPaintHits=^TPaintHits;

Function MeshFaceVisible(Const O:TMeshOptions;Index,Count:LongInt):Boolean;
Var InRange:Boolean;
Begin
 MeshFaceVisible:=True;
 If (O.FaceFilter=0) Or (Count<>O.FaceTotal) Then Exit;
 InRange:=(Index>=O.FaceFirst) And (Index<=O.FaceLast);
 If O.FaceFilter=1 Then MeshFaceVisible:=InRange
 Else If O.FaceFilter=2 Then MeshFaceVisible:=Not InRange;
End;

Function RenderMeshSurface(M:PMesh;Const O:TMeshOptions;W,H:Integer;
 Progress:Boolean;Var Pixels:PByteArr;PaintMode:Integer;
 Const Falloff:TPaintFalloff;Texture:PByteArr;Hits:PPaintHits;
 Unlit:Boolean):Boolean;
Var Paint,Dot,Dist,EyeX,EyeY,EyeZ,RR,GG,BB,U,V,QA,QB,QC:Double;
 Texel,Slot:LongInt;Ink:Byte;
 P:PMeshProjection;Depth:PMeshDepth;Size,I,J:LongInt;
 C1,S1,C2,S2,C3,S3,Extent,CX,CY,CZ,VX,VY,VZ,T,Scale,F,
 NX,NY,NZ,Len,Light,Den,A,B,C,Z,XX,YY,MinX,MaxX,MinY,MaxY:Double;
 AIndex,BIndex,CIndex:LongInt;PA,PB,PC:TMeshProjected;
 X,Y,X1,Y1,X2,Y2:Integer;Failed:Boolean;K:Char;
 Procedure Pixel(PX,PY:Integer;Distance:Double;Color:Byte);
 Var Offset:LongInt;
 Begin
  If (PX<0) Or (PY<0) Or (PX>=W) Or (PY>=H) Then Exit;
  Offset:=LongInt(PY)*W+PX;
  If Distance>=Depth^[Offset]-0.000001 Then Begin
   Depth^[Offset]:=Distance;Pixels^[Offset]:=Color;
  End;
 End;
 Procedure Edge(Const A,B:TMeshProjected;Color:Byte);
 Var Steps,J,PX,PY:Integer;T:Double;
 Begin
  Steps:=Trunc(MeshMax(Abs(B.X-A.X),Abs(B.Y-A.Y)))+1;
  For J:=0 To Steps Do Begin
   T:=J/Steps;PX:=Round(A.X+(B.X-A.X)*T);PY:=Round(A.Y+(B.Y-A.Y)*T);
   Pixel(PX,PY,A.Z+(B.Z-A.Z)*T+0.000002,Color);
  End;
 End;
Begin
 RenderMeshSurface:=False;Pixels:=Nil;
 If (M=Nil) Or Not MeshOptionsValid(O) Or (W<1) Or (H<1) Or
  (W>4096) Or (H>4096) Then Exit;
 Size:=LongInt(W)*H;
 Pixels:=PByteArr(RotationAllocate(Size));
 Depth:=PMeshDepth(RotationAllocate(Size*4));
 P:=PMeshProjection(RotationAllocate(SizeOf(TMeshProjection)));
 If (Pixels=Nil) Or (Depth=Nil) Or (P=Nil) Then Begin
  If Pixels<>Nil Then FreeMem(Pixels,Size);Pixels:=Nil;
  If Depth<>Nil Then FreeMem(Depth,Size*4);
  If P<>Nil Then FreeMem(P,SizeOf(TMeshProjection));Exit;
 End;
 FillChar(Pixels^,Size,255);For I:=0 To Size-1 Do Depth^[I]:=-1E30;
 CX:=(M^.Minimum.X+M^.Maximum.X)/2;CY:=(M^.Minimum.Y+M^.Maximum.Y)/2;
 CZ:=(M^.Minimum.Z+M^.Maximum.Z)/2;
 Extent:=MeshMax(M^.Maximum.X-M^.Minimum.X,M^.Maximum.Y-M^.Minimum.Y);
 Extent:=MeshMax(Extent,M^.Maximum.Z-M^.Minimum.Z);
 If Extent<=0 Then Extent:=1;
 RotationBasis(O.RX,True,C1,S1);RotationBasis(O.RY,True,C2,S2);
 RotationBasis(O.RZ,True,C3,S3);Scale:=Min(W,H)*0.75*O.Scale/100;
 MinX:=1E30;MinY:=1E30;MaxX:=-1E30;MaxY:=-1E30;
 For I:=0 To M^.VertexCount-1 Do Begin
  VX:=(M^.Vertices^[I].X-CX)/Extent;
  VY:=(M^.Vertices^[I].Y-CY)/Extent;VZ:=(M^.Vertices^[I].Z-CZ)/Extent;
  T:=VY*C1-VZ*S1;VZ:=VY*S1+VZ*C1;VY:=T;
  T:=VX*C2+VZ*S2;VZ:=-VX*S2+VZ*C2;VX:=T;
  T:=VX*C3-VY*S3;VY:=VX*S3+VY*C3;VX:=T;
  P^[I].WX:=VX;P^[I].WY:=VY;P^[I].WZ:=VZ;
  F:=1;P^[I].Z:=VZ;
  If O.Perspective Then Begin F:=3/(3-VZ);P^[I].Z:=1/(3-VZ);End;
  P^[I].X:=VX*F;P^[I].Y:=-VY*F;
  MinX:=MeshMin(MinX,P^[I].X);MaxX:=MeshMax(MaxX,P^[I].X);
  MinY:=MeshMin(MinY,P^[I].Y);MaxY:=MeshMax(MaxY,P^[I].Y);
 End;
 Scale:=0.9*MeshMin((W-1)/MeshMax(0.000001,MaxX-MinX),
  (H-1)/MeshMax(0.000001,MaxY-MinY))*O.Scale/100;
 For I:=0 To M^.VertexCount-1 Do Begin
  P^[I].X:=(W-1)/2+(P^[I].X-(MinX+MaxX)/2)*Scale+O.OffsetX*W/100;
  P^[I].Y:=(H-1)/2+(P^[I].Y-(MinY+MaxY)/2)*Scale+O.OffsetY*H/100;
 End;
 If Hits<>Nil Then FillChar(Hits^,SizeOf(TPaintHits),255);
 Failed:=False;
 For I:=0 To M^.TriangleCount-1 Do Begin
  If Progress And (I Mod 64=0) Then Begin
   HideMouseCursor;
   FillRect(20,ScreenHeight-45,ScreenWidth-20,ScreenHeight-23,LightGray);
   SetColor(Black);OutTextXY(28,ScreenHeight-38,
    'Rendu 3D : '+IntToStr(I*100 Div M^.TriangleCount)+'% - Echap : annuler');
   ShowMouseCursor;
   If KeyPressed Then Begin K:=ReadKey; If K=#27 Then Begin Failed:=True; Break;
   End; End;
  End;
  If Not MeshFaceVisible(O,I,M^.TriangleCount) Then Continue;
  AIndex:=M^.Triangles^[I].A;BIndex:=M^.Triangles^[I].B;
  CIndex:=M^.Triangles^[I].C;PA:=P^[AIndex];PB:=P^[BIndex];PC:=P^[CIndex];
  NX:=(PB.WY-PA.WY)*(PC.WZ-PA.WZ)-(PB.WZ-PA.WZ)*(PC.WY-PA.WY);
  NY:=(PB.WZ-PA.WZ)*(PC.WX-PA.WX)-(PB.WX-PA.WX)*(PC.WZ-PA.WZ);
  NZ:=(PB.WX-PA.WX)*(PC.WY-PA.WY)-(PB.WY-PA.WY)*(PC.WX-PA.WX);
  Len:=Sqrt(NX*NX+NY*NY+NZ*NZ);If Len<1E-12 Then Continue;
  If O.Cull And (NX*(-PA.WX)+NY*(-PA.WY)+NZ*(3-PA.WZ)<=0) Then Continue;
  Case O.Lighting Of
   1:Light:=0.25+0.75*Abs(NZ)/Len;
   2:Light:=0.15+0.85*Abs((NX+0.3*NY+0.3*NZ)/(Len*Sqrt(1.18)));
   3:Light:=1;
   Else Light:=0.2+0.8*Abs((-0.4*NX+0.7*NY+NZ)/(Len*Sqrt(1.65)));
  End;
  RR:=VGA_R[O.Color]*Light;GG:=VGA_G[O.Color]*Light;
  BB:=VGA_B[O.Color]*Light;
  Paint:=1;
  If ((PaintMode>0) And (PaintMode<4)) Or
   ((Texture<>Nil) And (Hits<>Nil) And Falloff.Configured) Then Begin
   EyeX:=0;EyeY:=0;EyeZ:=1;
   If O.Perspective Then Begin
    EyeX:=-(PA.WX+PB.WX+PC.WX)/3;
    EyeY:=-(PA.WY+PB.WY+PC.WY)/3;
    EyeZ:=3-(PA.WZ+PB.WZ+PC.WZ)/3;
   End;
   Dist:=Sqrt(EyeX*EyeX+EyeY*EyeY+EyeZ*EyeZ);
   Dot:=(NX*EyeX+NY*EyeY+NZ*EyeZ)/(Len*Dist);
   Paint:=0;
   If Dot>0 Then Begin
    Dot:=MeshMin(1,Dot);
    If Dot=1 Then Paint:=PaintWeight(0,Falloff)
    Else Paint:=PaintWeight(ArcTan(Sqrt(1-Dot*Dot)/Dot)*180/Pi,Falloff);
   End;
   If PaintMode=1 Then Begin
    RR:=252*Paint;GG:=RR;BB:=RR;
   End Else If PaintMode=2 Then Begin
    RR:=RR*(1-Paint)+VGA_R[Falloff.Ink]*Paint;
    GG:=GG*(1-Paint)+VGA_G[Falloff.Ink]*Paint;
    BB:=BB*(1-Paint)+VGA_B[Falloff.Ink]*Paint;
   End;
  End;
  Den:=(PB.Y-PC.Y)*(PA.X-PC.X)+(PC.X-PB.X)*(PA.Y-PC.Y);
  If Abs(Den)<1E-10 Then Begin
   If O.Mode<>0 Then Begin
    Edge(PA,PB,Black);Edge(PB,PC,Black);Edge(PC,PA,Black);
   End;
   Continue;
  End;
  If O.Mode<>1 Then Begin
   X1:=Max(0,Trunc(MeshMin(PA.X,MeshMin(PB.X,PC.X))));
   Y1:=Max(0,Trunc(MeshMin(PA.Y,MeshMin(PB.Y,PC.Y))));
   X2:=Min(W-1,Trunc(MeshMax(PA.X,MeshMax(PB.X,PC.X)))+1);
   Y2:=Min(H-1,Trunc(MeshMax(PA.Y,MeshMax(PB.Y,PC.Y)))+1);
   For Y:=Y1 To Y2 Do For X:=X1 To X2 Do Begin
    XX:=X+0.5;YY:=Y+0.5;
    A:=((PB.Y-PC.Y)*(XX-PC.X)+(PC.X-PB.X)*(YY-PC.Y))/Den;
    B:=((PC.Y-PA.Y)*(XX-PC.X)+(PA.X-PC.X)*(YY-PC.Y))/Den;C:=1-A-B;
    If (A>=-0.000001) And (B>=-0.000001) And (C>=-0.000001) Then Begin
     Z:=A*PA.Z+B*PB.Z+C*PC.Z;
     If PaintMode=4 Then Begin
      Slot:=LongInt(Y)*W+X;
      If Z>Depth^[Slot] Then Hits^[Slot]:=I;
      Pixel(X,Y,Z,BlurPalette(RR,GG,BB,X,Y,O.Dither));
     End Else If PaintMode=3 Then Pixel(X,Y,Z,Round(Paint*100))
     Else If Texture=Nil Then
      Pixel(X,Y,Z,BlurPalette(RR,GG,BB,X,Y,O.Dither))
     Else Begin
      Slot:=LongInt(Y)*W+X;
      If Z>Depth^[Slot] Then Begin
       QA:=A;QB:=B;QC:=C;
       If O.Perspective Then Begin QA:=A*PA.Z/Z;QB:=B*PB.Z/Z;
        QC:=C*PC.Z/Z;End;
       Texel:=I*3;
       U:=QA*M^.UV^[Texel].U+QB*M^.UV^[Texel+1].U+
        QC*M^.UV^[Texel+2].U;
       V:=QA*M^.UV^[Texel].V+QB*M^.UV^[Texel+1].V+
        QC*M^.UV^[Texel+2].V;
       Texel:=LongInt(Max(0,Min(255,Trunc((1-V)*256))))*256+
        Max(0,Min(255,Trunc(U*256)));
       If Hits<>Nil Then Hits^[Slot]:=Texel+65536*LongInt(Round(Paint*100));
       Ink:=Texture^[Texel];
       If Ink=255 Then Ink:=O.Color;
       If Unlit Then Pixel(X,Y,Z,Ink)
       Else Pixel(X,Y,Z,BlurPalette(VGA_R[Ink]*Light,VGA_G[Ink]*Light,
        VGA_B[Ink]*Light,X,Y,O.Dither));
      End;
     End;
    End;
   End;
  End;
  If O.Mode<>0 Then Begin
   J:=Black;If O.Color=Black Then J:=White;
   Edge(PA,PB,J);Edge(PB,PC,J);Edge(PC,PA,J);
  End;
 End;
 FreeMem(Depth,Size*4);FreeMem(P,SizeOf(TMeshProjection));
 If Failed Then Begin FreeMem(Pixels,Size);Pixels:=Nil;End
 Else RenderMeshSurface:=True;
End;
Function RenderMeshPaint(M:PMesh;Const O:TMeshOptions;W,H:Integer;
 Progress:Boolean;Var Pixels:PByteArr;PaintMode:Integer;
 Const Falloff:TPaintFalloff):Boolean;
Begin
 RenderMeshPaint:=RenderMeshSurface(M,O,W,H,Progress,Pixels,PaintMode,
  Falloff,Nil,Nil,False);
End;
Function RenderMesh(M:PMesh;Const O:TMeshOptions;W,H:Integer;
 Progress:Boolean;Var Pixels:PByteArr):Boolean;
Var F:TPaintFalloff;
Begin
 FillChar(F,SizeOf(F),0);
 RenderMesh:=RenderMeshPaint(M,O,W,H,Progress,Pixels,0,F);
End;
Function MeshUndoCopy:PRotationUndo;
Var R:PRotationUndo;I:Integer;Size:LongInt;Failed:Boolean;
Begin
 MeshUndoCopy:=Nil;R:=PRotationUndo(RotationAllocate(SizeOf(TRotationUndo)));
 If R=Nil Then Exit;FillChar(R^,SizeOf(R^),0);
 R^.Width:=ImgW;R^.Height:=ImgH;R^.Count:=LayerCount;
 R^.Active:=ActiveLayer; R^.Modified:=ImageModified;
 R^.Selection:=SelectionActive;
 R^.Rect:=SelectionRect;
 R^.Path:=WorkingPath;R^.PathPoint:=WorkingPathSelected;
 R^.DPI:=ImageDPI;R^.Brush:=BrushSize;
 Size:=LongInt(ImgW)*ImgH;Failed:=False;
 For I:=0 To MAX_LAYERS-1 Do Begin
  R^.Saved[I]:=Layers[I];R^.Saved[I].Pixels:=Nil;RetainMesh(R^.Saved[I].Mesh);
  If Layers[I].Pixels<>Nil Then Begin
   R^.Saved[I].Pixels:=PByteArr(RotationAllocate(Size));
   If R^.Saved[I].Pixels=Nil Then Begin Failed:=True;Break;End;
   Move(Layers[I].Pixels^,R^.Saved[I].Pixels^,Size);
  End;
 End;
 If Failed Then Begin
  For I:=0 To MAX_LAYERS-1 Do Begin
   If R^.Saved[I].Pixels<>Nil Then FreeMem(R^.Saved[I].Pixels,Size);
   ReleaseMesh(R^.Saved[I].Mesh);
  End;
  FreeMem(R,SizeOf(TRotationUndo));Exit;
 End;
 MeshUndoCopy:=R;
End;
Function ImportMeshLayer(M:PMesh;Const O:TMeshOptions;Target:Integer):Boolean;
Var Pixels:PByteArr;R:PRotationUndo;Name:String;I:Integer;
Begin
 ImportMeshLayer:=False;
 If (Target<0) And (LayerCount>=MAX_LAYERS) Then Exit;
 If Target>=LayerCount Then Exit;
 If Not RenderMesh(M,O,ImgW,ImgH,True,Pixels) Then Exit;
 R:=MeshUndoCopy;
 If R=Nil Then Begin FreeMem(Pixels,LongInt(ImgW)*ImgH);Exit;End;
 MakeUndoRoom; RotationUndo[UndoCount]:=R; UndoBuffers[UndoCount]:=Nil;
 Inc(UndoCount);
 If Target<0 Then Begin
  Target:=LayerCount;Inc(LayerCount);FillChar(Layers[Target],SizeOf(TLayer),0);
  Layers[Target].Used:=True; Layers[Target].Visible:=True;
  Layers[Target].Opacity:=100;
  Name:=M^.Source;
  For I:=Length(Name) DownTo 1 Do If Name[I] In ['\','/'] Then Begin
   Delete(Name,1,I);Break;
  End;
  Layers[Target].Name:='3D '+Copy(Name,1,17);
 End Else Begin
  If Layers[Target].Pixels<>Nil Then FreeMem(Layers[Target].Pixels,
  LongInt(ImgW)*ImgH);
  ReleaseMesh(Layers[Target].Mesh);
 End;
 Layers[Target].Pixels:=Pixels;Layers[Target].Mesh:=M;RetainMesh(M);
 Layers[Target].MeshOptions:=O;ActiveLayer:=Target;
 SelectionActive:=False;ImageModified:=True;ImportMeshLayer:=True;
End;

Type TMeshSelection=Array[0..MAX_LAYERS-1] Of Boolean;

{ Assemblage geometrique, sans soudure ni operation booleenne. }
Function BuildMergedMesh(Const Selected:TMeshSelection;
 Transform,Spread:Boolean;Var M:PMesh;Var Error:String):Boolean;
Var I,N:Integer;J,Base,VCount,TCount:LongInt;S:PMesh;O:TMeshOptions;
 VX,VY,VZ,T,CX,CY,CZ,Extent,C1,S1,C2,S2,C3,S3,Shift,ObjectMin,ObjectMax:Double;
Begin
 BuildMergedMesh:=False;M:=Nil;Error:='';N:=0;VCount:=0;TCount:=0;
 For I:=0 To LayerCount-1 Do If Selected[I] Then Begin
  S:=Layers[I].Mesh;
  If (S=Nil) Or Not Layers[I].Used Then Begin
   Error:='La selection contient un calque sans geometrie.';Exit;
  End;
  Inc(N);Inc(VCount,S^.VertexCount);Inc(TCount,S^.TriangleCount);
 End;
 If N<2 Then Begin Error:='Selectionnez au moins deux calques 3D.';
  Exit;End;
 If (VCount>120000) Or (TCount>40000) Then Begin
  Error:='Limite : 120000 sommets et 40000 triangles.';Exit;
 End;
 M:=PMesh(RotationAllocate(SizeOf(TMesh)));
 If M=Nil Then Begin Error:='Memoire insuffisante.';Exit;End;
 FillChar(M^,SizeOf(TMesh),0);M^.References:=1;
 M^.Vertices:=PMeshVertices(RotationAllocate(SizeOf(TMeshVertices)));
 M^.Triangles:=PMeshTriangles(RotationAllocate(SizeOf(TMeshTriangles)));
 If (M^.Vertices=Nil) Or (M^.Triangles=Nil) Then Begin
  ReleaseMesh(M);Error:='Memoire insuffisante.';Exit;
 End;
 M^.Source:='Fusion 3D';M^.Format:='Scene fusionnee';
 M^.Minimum.X:=1E30;M^.Minimum.Y:=1E30;M^.Minimum.Z:=1E30;
 M^.Maximum.X:=-1E30;M^.Maximum.Y:=-1E30;M^.Maximum.Z:=-1E30;N:=0;
 For I:=0 To LayerCount-1 Do If Selected[I] Then Begin
  S:=Layers[I].Mesh;O:=Layers[I].MeshOptions;Base:=M^.VertexCount;
  CX:=(S^.Minimum.X+S^.Maximum.X)/2;
  CY:=(S^.Minimum.Y+S^.Maximum.Y)/2;
  CZ:=(S^.Minimum.Z+S^.Maximum.Z)/2;
  Extent:=MeshMax(S^.Maximum.X-S^.Minimum.X,
   MeshMax(S^.Maximum.Y-S^.Minimum.Y,S^.Maximum.Z-S^.Minimum.Z));
  If Extent<=0 Then Extent:=1;
  ObjectMin:=1E30;ObjectMax:=-1E30;
  RotationBasis(O.RX,True,C1,S1);RotationBasis(O.RY,True,C2,S2);
  RotationBasis(O.RZ,True,C3,S3);
  For J:=0 To S^.VertexCount-1 Do Begin
   VX:=S^.Vertices^[J].X;VY:=S^.Vertices^[J].Y;VZ:=S^.Vertices^[J].Z;
   If Transform Then Begin
    VX:=(VX-CX)/Extent;VY:=(VY-CY)/Extent;VZ:=(VZ-CZ)/Extent;
    T:=VY*C1-VZ*S1;VZ:=VY*S1+VZ*C1;VY:=T;
    T:=VX*C2+VZ*S2;VZ:=-VX*S2+VZ*C2;VX:=T;
    T:=VX*C3-VY*S3;VY:=VX*S3+VY*C3;VX:=T;
    VX:=VX*O.Scale/100+O.OffsetX/100;
    VY:=VY*O.Scale/100-O.OffsetY/100;VZ:=VZ*O.Scale/100;
   End;
   ObjectMin:=MeshMin(ObjectMin,VX);
   ObjectMax:=MeshMax(ObjectMax,VX);
   M^.Vertices^[M^.VertexCount].X:=VX;
   M^.Vertices^[M^.VertexCount].Y:=VY;
   M^.Vertices^[M^.VertexCount].Z:=VZ;Inc(M^.VertexCount);
   M^.Minimum.Y:=MeshMin(M^.Minimum.Y,VY);
   M^.Minimum.Z:=MeshMin(M^.Minimum.Z,VZ);
   M^.Maximum.Y:=MeshMax(M^.Maximum.Y,VY);
   M^.Maximum.Z:=MeshMax(M^.Maximum.Z,VZ);
  End;
  Shift:=0;
  If Spread And (N>0) Then
   Shift:=M^.Maximum.X-ObjectMin+
    MeshMax(0.05,(ObjectMax-ObjectMin)*0.15);
  For J:=Base To M^.VertexCount-1 Do
   M^.Vertices^[J].X:=M^.Vertices^[J].X+Shift;
  M^.Minimum.X:=MeshMin(M^.Minimum.X,ObjectMin+Shift);
  M^.Maximum.X:=MeshMax(M^.Maximum.X,ObjectMax+Shift);
  For J:=0 To S^.TriangleCount-1 Do Begin
   M^.Triangles^[M^.TriangleCount].A:=S^.Triangles^[J].A+Base;
   M^.Triangles^[M^.TriangleCount].B:=S^.Triangles^[J].B+Base;
   M^.Triangles^[M^.TriangleCount].C:=S^.Triangles^[J].C+Base;
   Inc(M^.TriangleCount);
  End;
  Inc(M^.SourceSize,S^.SourceSize);Inc(M^.Groups,S^.Groups);Inc(N);
 End;
 M^.Materials:=1;BuildMergedMesh:=True;
End;

Function CommitMergedMesh(M:PMesh;Const Selected:TMeshSelection;
 Const O:TMeshOptions;Keep:Boolean;Const Name:String):Boolean;
Var Pixels:PByteArr;R:PRotationUndo;I,J,N:Integer;
Begin
 CommitMergedMesh:=False;N:=0;
 For I:=0 To LayerCount-1 Do If Selected[I] Then Begin
  If Layers[I].Mesh=Nil Then Exit;Inc(N);
 End;
 If (M=Nil) Or (N<2) Then Exit;
 If Keep And (LayerCount>=MAX_LAYERS) Then Exit;
 If Not RenderMesh(M,O,ImgW,ImgH,True,Pixels) Then Exit;
 R:=MeshUndoCopy;
 If R=Nil Then Begin FreeMem(Pixels,LongInt(ImgW)*ImgH);Exit;End;
 MakeUndoRoom;RotationUndo[UndoCount]:=R;UndoBuffers[UndoCount]:=Nil;
 Inc(UndoCount);
 If Not Keep Then Begin
  J:=0;
  For I:=0 To LayerCount-1 Do Begin
   If Selected[I] Then FreeLayer(I)
   Else Begin
    If I<>J Then Begin
     Layers[J]:=Layers[I];FillChar(Layers[I],SizeOf(TLayer),0);
    End;
    Inc(J);
   End;
  End;
  LayerCount:=J;
 End;
 I:=LayerCount;Inc(LayerCount);FillChar(Layers[I],SizeOf(TLayer),0);
 Layers[I].Used:=True;Layers[I].Visible:=True;Layers[I].Opacity:=100;
 Layers[I].Name:=Copy(Name,1,20);Layers[I].Pixels:=Pixels;
 Layers[I].Mesh:=M;RetainMesh(M);Layers[I].MeshOptions:=O;
 ActiveLayer:=I;ImageModified:=True;SelectionActive:=False;
 CommitMergedMesh:=True;
End;

{ Panorama : source equirectangulaire, longitude horizontale et latitude. }
Type TPanoramaOptions=Record
 Yaw,Pitch,Roll,FOV,Mode,Method:Integer;
 CompositeSource,Wrap,Dither,NewLayer:Boolean;
End;
Procedure DefaultPanoramaOptions(Var O:TPanoramaOptions);
Begin
 FillChar(O,SizeOf(O),0);O.FOV:=900;O.Method:=1;
 O.Wrap:=True;O.Dither:=True;O.NewLayer:=True;
End;
Function PanoramaOptionsValid(Const O:TPanoramaOptions):Boolean;
Begin
 PanoramaOptionsValid:=(O.Yaw>=-1800) And (O.Yaw<=1800) And
  (O.Pitch>=-900) And (O.Pitch<=900) And
  (O.Roll>=-1800) And (O.Roll<=1800) And
  (O.Mode>=0) And (O.Mode<=2) And (O.Method>=0) And (O.Method<=2) And
  (O.FOV>=100) And (O.FOV<=3300) And
  ((O.Mode<>0) Or (O.FOV<=1500));
End;
Function PanoramaAtan2(Y,X:Double):Double;
Const PI_VALUE=3.141592653589793;
Begin
 If Abs(X)<1E-30 Then Begin
  If Y>0 Then PanoramaAtan2:=PI_VALUE/2
  Else If Y<0 Then PanoramaAtan2:=-PI_VALUE/2
  Else PanoramaAtan2:=0;
 End Else Begin
  PanoramaAtan2:=ArcTan(Y/X);
  If X<0 Then Begin
   If Y>=0 Then PanoramaAtan2:=ArcTan(Y/X)+PI_VALUE
   Else PanoramaAtan2:=ArcTan(Y/X)-PI_VALUE;
  End;
 End;
End;
Procedure PanoramaCoordinates(Const O:TPanoramaOptions;X,Y:Double;
 W,H:Integer;Var SX,SY:Double);
Const PI_VALUE=3.141592653589793;
Var VX,VY,VZ,T,R,A,C,S,Longitude,Latitude:Double;
Begin
 VX:=2*(X+0.5)/W-1;VY:=(1-2*(Y+0.5)/H)*H/W;
 If O.Mode=1 Then Begin
  Longitude:=VX*PI_VALUE;Latitude:=(0.5-(Y+0.5)/H)*PI_VALUE;
  VX:=Sin(Longitude)*Cos(Latitude);VY:=Sin(Latitude);
  VZ:=Cos(Longitude)*Cos(Latitude);
 End Else Begin
  A:=O.FOV*PI_VALUE/3600;
  If O.Mode=2 Then A:=A/2;
  T:=Sin(A)/Cos(A);VX:=VX*T;VY:=VY*T;VZ:=1;
  If O.Mode=2 Then Begin
   R:=Sqrt(VX*VX+VY*VY);A:=2*ArcTan(R);VZ:=Cos(A);
   If R>1E-30 Then Begin T:=Sin(A)/R;VX:=VX*T;VY:=VY*T;End;
  End;
 End;
 { Roulis dans le plan de la camera, puis latitude et longitude. }
 A:=O.Roll*PI_VALUE/1800;C:=Cos(A);S:=Sin(A);
 T:=VX*C-VY*S;VY:=VX*S+VY*C;VX:=T;
 A:=O.Pitch*PI_VALUE/1800;C:=Cos(A);S:=Sin(A);
 T:=VY*C+VZ*S;VZ:=-VY*S+VZ*C;VY:=T;
 A:=O.Yaw*PI_VALUE/1800;C:=Cos(A);S:=Sin(A);
 T:=VX*C+VZ*S;VZ:=-VX*S+VZ*C;VX:=T;
 Longitude:=PanoramaAtan2(VX,VZ);
 Latitude:=PanoramaAtan2(VY,Sqrt(VX*VX+VZ*VZ));
 SX:=(Longitude/(2*PI_VALUE)+0.5)*ImgW-0.5;
 SY:=(0.5-Latitude/PI_VALUE)*ImgH-0.5;
End;
Function PanoramaSample(Const O:TPanoramaOptions;SX,SY:Double;
 DX,DY:Integer):Byte;
Var IX,IY,J,K:Integer;FX,FY,WX,WY,Weight,Alpha,R,G,B:Double;
 Function Pixel(X,Y:Integer):Byte;
 Begin
  If O.Wrap Then Begin X:=X Mod ImgW;If X<0 Then Inc(X,ImgW);End
  Else X:=Max(0,Min(ImgW-1,X));Y:=Max(0,Min(ImgH-1,Y));
  If O.CompositeSource Then Pixel:=Composite(X,Y)
  Else Pixel:=GetLayerPixel(ActiveLayer,X,Y);
 End;
 Procedure Add(X,Y:Integer;Weight:Double);
 Var V:Byte;
 Begin
  V:=Pixel(X,Y);If V=255 Then Exit;V:=V And 15;
  Alpha:=Alpha+Weight;R:=R+VGA_R[V]*Weight;
  G:=G+VGA_G[V]*Weight;B:=B+VGA_B[V]*Weight;
 End;
Begin
 If O.Method=0 Then Begin
  PanoramaSample:=Pixel(Trunc(SX+65536.5)-65536,
   Trunc(SY+65536.5)-65536);Exit;
 End;
 IX:=Trunc(SX+65536)-65536;IY:=Trunc(SY+65536)-65536;
 FX:=SX-IX;FY:=SY-IY;Alpha:=0;R:=0;G:=0;B:=0;
 If O.Method=1 Then Begin
  For J:=0 To 1 Do For K:=0 To 1 Do Begin
   WX:=1-FX;If K=1 Then WX:=FX;WY:=1-FY;If J=1 Then WY:=FY;
   Add(IX+K,IY+J,WX*WY);
  End;
 End Else For J:=-1 To 2 Do For K:=-1 To 2 Do Begin
  Weight:=ResizeWeight(K-FX,2)*ResizeWeight(J-FY,2);
  Add(IX+K,IY+J,Weight);
 End;
 PanoramaSample:=255;If Alpha<0.5 Then Exit;
 R:=MeshMax(0,MeshMin(255,R/Alpha));
 G:=MeshMax(0,MeshMin(255,G/Alpha));
 B:=MeshMax(0,MeshMin(255,B/Alpha));
 PanoramaSample:=BlurPalette(R,G,B,DX,DY,O.Dither);
End;
{ L'apercu echantillonne les memes pixels que le rendu final. }
Function BuildPanorama(Const O:TPanoramaOptions;W,H:Integer;
 Progress:Boolean;Var Pixels:PByteArr):Boolean;
Var X,Y,DX,DY:Integer;SX,SY:Double;K:Char;Failed:Boolean;
Begin
 BuildPanorama:=False;Pixels:=Nil;
 If Not PanoramaOptionsValid(O) Or (W<1) Or (H<1) Or (W>4096) Or
  (H>4096) Or (ImgW<1) Or (ImgH<1) Or (ImgW>4096) Or (ImgH>4096)
  Then Exit;
 Pixels:=PByteArr(RotationAllocate(LongInt(W)*H));If Pixels=Nil Then Exit;
 Failed:=False;
 For Y:=0 To H-1 Do Begin
  If Progress And (Y Mod 16=0) Then Begin
   HideMouseCursor;
   FillRect(20,ScreenHeight-45,ScreenWidth-20,ScreenHeight-23,LightGray);
   SetColor(Black);OutTextXY(28,ScreenHeight-38,
    'Panorama : '+IntToStr(LongInt(Y)*100 Div H)+'% - Echap : annuler');
   ShowMouseCursor;
   If KeyPressed Then Begin K:=ReadKey;If K=#27 Then Failed:=True;End;
   If Failed Then Break;
  End;
  DY:=Min(ImgH-1,Trunc((Y+0.5)*ImgH/H));
  For X:=0 To W-1 Do Begin
   DX:=Min(ImgW-1,Trunc((X+0.5)*ImgW/W));
   PanoramaCoordinates(O,DX,DY,ImgW,ImgH,SX,SY);
   Pixels^[LongInt(Y)*W+X]:=PanoramaSample(O,SX,SY,DX,DY);
  End;
 End;
 If Failed Then Begin FreeMem(Pixels,LongInt(W)*H);Pixels:=Nil;End
 Else BuildPanorama:=True;
End;
Function ApplyPanorama(Const O:TPanoramaOptions):Boolean;
Var Pixels:PByteArr;R:PRotationUndo;Target:Integer;
Begin
 ApplyPanorama:=False;
 If O.NewLayer And (LayerCount>=MAX_LAYERS) Then Exit;
 If Not BuildPanorama(O,ImgW,ImgH,True,Pixels) Then Exit;
 R:=MeshUndoCopy;
 If R=Nil Then Begin FreeMem(Pixels,LongInt(ImgW)*ImgH);Exit;End;
 MakeUndoRoom;RotationUndo[UndoCount]:=R;UndoBuffers[UndoCount]:=Nil;
 Inc(UndoCount);Target:=ActiveLayer;
 If O.NewLayer Then Begin
  Target:=LayerCount;Inc(LayerCount);FillChar(Layers[Target],
   SizeOf(TLayer),0);Layers[Target].Used:=True;
  Layers[Target].Visible:=True;Layers[Target].Opacity:=100;
  Layers[Target].Name:='Panorama spherique';
 End Else Begin
  If Layers[Target].Pixels<>Nil Then FreeMem(Layers[Target].Pixels,
   LongInt(ImgW)*ImgH);
  ReleaseMesh(Layers[Target].Mesh);
  FillChar(Layers[Target].MeshOptions,SizeOf(TMeshOptions),0);
 End;
 Layers[Target].Pixels:=Pixels;ActiveLayer:=Target;
 SelectionActive:=False;ImageModified:=True;ApplyPanorama:=True;
End;

Type TExtrudeOptions=Record
 Depth,Resolution,Segments,Taper,Twist,Mode,Threshold,Coverage:Integer;
 CompositeSource,SelectionOnly,Invert,Caps,NewLayer:Boolean;
End;
 TExtrudeStats=Record
 Width,Height,Cells,Edges,Groups:Integer;
 Vertices,Triangles:LongInt;
 Mask:Array[0..4095] Of Byte;
End;
 TExtrudeWork=Record
 Parent:Array[0..16383] Of Integer;
 Index:Array[0..16383] Of LongInt;
 Visited:Array[0..4095] Of Byte;
 Queue:Array[0..4095] Of Integer;
End;
 PExtrudeWork=^TExtrudeWork;
Procedure DefaultExtrudeOptions(Var E:TExtrudeOptions);
Begin
 FillChar(E,SizeOf(E),0);E.Depth:=250;E.Resolution:=32;E.Segments:=1;
 E.Threshold:=128;E.Coverage:=50;E.Caps:=True;E.NewLayer:=True;
End;
Function ExtrudeOptionsValid(Const E:TExtrudeOptions):Boolean;
Begin
 ExtrudeOptionsValid:=(E.Depth>=1) And (E.Depth<=10000) And
  (E.Resolution>=8) And (E.Resolution<=64) And
  (E.Segments>=1) And (E.Segments<=8) And
  (E.Taper>=-80) And (E.Taper<=200) And
  (E.Twist>=-1800) And (E.Twist<=1800) And
  (Abs(E.Twist)<=E.Segments*450) And (E.Mode>=0) And (E.Mode<=3) And
  (E.Threshold>=0) And (E.Threshold<=255) And
  (E.Coverage>=1) And (E.Coverage<=100);
End;
Function BuildExtrusionBounds(Const E:TExtrudeOptions;Progress:Boolean;
 UseBounds:Boolean;Const Bounds:TRect;
 Var M:PMesh;Var Stats:TExtrudeStats;Var Error:String):Boolean;
Const CX:Array[0..3] Of Integer=(0,1,1,0);
 CY:Array[0..3] Of Integer=(0,0,1,1);
Var Work:PExtrudeWork;L,T,R,B,SW,SH,GW,GH,X,Y,SX,SY,I,J,N,
 Matches,RootCount,Head,Tail,Cell,NX,NY,DX,DY:Integer;
 A0,A1,B0,B1:LongInt;Scale:Double;
 Color:Byte;Lum:LongInt;Failed:Boolean;Key:Char;
 Function Solid(X,Y:Integer):Boolean;
 Begin
  Solid:=False;If (X<0) Or (Y<0) Or (X>=GW) Or (Y>=GH) Then Exit;
  Solid:=Stats.Mask[Y*GW+X]<>0;
 End;
 Function Root(Node:Integer):Integer;
 Begin
  While Work^.Parent[Node]<>Node Do Begin
   Work^.Parent[Node]:=Work^.Parent[Work^.Parent[Node]];
   Node:=Work^.Parent[Node];
  End;Root:=Node;
 End;
 Procedure Join(A,B:Integer);
 Begin A:=Root(A);B:=Root(B);If A<>B Then Work^.Parent[B]:=A;End;
 Function Cancelled:Boolean;
 Begin
  Cancelled:=False;
  If Progress And KeyPressed Then Begin Key:=ReadKey;
   Cancelled:=Key=#27;End;
 End;
 Function Vertex(Cell,Corner:Integer):LongInt;
 Var N,J,GX,GY:Integer;Base:LongInt;U,V,Q,A,C,S:Double;
 Begin
  N:=Root(Cell*4+Corner);Base:=Work^.Index[N];
  If Base<0 Then Begin
   Base:=M^.VertexCount;Work^.Index[N]:=Base;
   GX:=Cell Mod GW+CX[Corner];GY:=Cell Div GW+CY[Corner];
   U:=(GX/GW-0.5)*SW/Max(SW,SH);
   V:=(0.5-GY/GH)*SH/Max(SW,SH);
   For J:=0 To E.Segments Do Begin
    Q:=J/E.Segments;A:=E.Twist*3.141592653589793/1800*Q;
    C:=Cos(A);S:=Sin(A);Scale:=1+E.Taper/100.0*Q;
    If Not MeshVertex(M,(U*C-V*S)*Scale,(U*S+V*C)*Scale,
     E.Depth/1000.0*(0.5-Q)) Then Failed:=True;
   End;
  End;Vertex:=Base;
 End;
 Procedure Triangle(A,B,C:LongInt);
 Begin If Not MeshFace(M,A,B,C) Then Failed:=True;End;
 Procedure Enqueue(X,Y:Integer);
 Var N:Integer;
 Begin
  If Not Solid(X,Y) Then Exit;N:=Y*GW+X;
  If Work^.Visited[N]<>0 Then Exit;
  Work^.Visited[N]:=1;Work^.Queue[Tail]:=N;Inc(Tail);
 End;
Begin
 BuildExtrusionBounds:=False;M:=Nil;Work:=Nil;Error:='';
 FillChar(Stats,SizeOf(Stats),0);
 If Not ExtrudeOptionsValid(E) Then Begin
  Error:='Parametres invalides (torsion : 45 deg maximum par segment).';Exit;
 End;
 If (ImgW<1) Or (ImgH<1) Or (ImgW>4096) Or (ImgH>4096) Then Begin
  Error:='Dimensions de source invalides.';Exit;End;
 L:=0;T:=0;R:=ImgW-1;B:=ImgH-1;
 If UseBounds Then Begin
  L:=Max(0,Min(Bounds.L,Bounds.R));T:=Max(0,Min(Bounds.T,Bounds.B));
  R:=Min(ImgW-1,Max(Bounds.L,Bounds.R));
  B:=Min(ImgH-1,Max(Bounds.T,Bounds.B));
  If (L>R) Or (T>B) Then Begin Error:='Zone hors de l''image.';Exit;End;
 End Else If E.SelectionOnly Then Begin
  If Not SelectionActive Then Begin Error:='Aucune selection active.';
   Exit;End;
  L:=Max(0,Min(SelectionRect.L,SelectionRect.R));
  T:=Max(0,Min(SelectionRect.T,SelectionRect.B));
  R:=Min(ImgW-1,Max(SelectionRect.L,SelectionRect.R));
  B:=Min(ImgH-1,Max(SelectionRect.T,SelectionRect.B));
  If (L>R) Or (T>B) Then Begin Error:='Selection hors de l''image.';Exit;End;
 End;
 SW:=R-L+1;SH:=B-T+1;
 GW:=E.Resolution;GH:=Max(1,Round(E.Resolution*1.0*SH/SW));
 If SH>SW Then Begin GH:=E.Resolution;
  GW:=Max(1,Round(E.Resolution*1.0*SW/SH));End;
 Stats.Width:=GW;Stats.Height:=GH;
 Work:=PExtrudeWork(RotationAllocate(SizeOf(TExtrudeWork)));
 If Work=Nil Then Begin Error:='Memoire insuffisante.';Exit;End;
 FillChar(Work^,SizeOf(Work^),0);
 For I:=0 To GW*GH*4-1 Do Begin Work^.Parent[I]:=I;
  Work^.Index[I]:=-1;End;
 Failed:=False;
 For Y:=0 To GH-1 Do Begin
  If Cancelled Then Begin Failed:=True;Break;End;
  For X:=0 To GW-1 Do Begin
   Matches:=0;
   For SY:=0 To 2 Do For SX:=0 To 2 Do Begin
    I:=L+Min(SW-1,Trunc((X+(SX+0.5)/3)*SW/GW));
    J:=T+Min(SH-1,Trunc((Y+(SY+0.5)/3)*SH/GH));
    If E.CompositeSource Then Color:=Composite(I,J)
    Else Color:=GetLayerPixel(ActiveLayer,I,J);
    If Color<>255 Then Begin
     Color:=Color And 15;
     Lum:=LongInt(VGA_R[Color])*299+LongInt(VGA_G[Color])*587+
      LongInt(VGA_B[Color])*114;
     If (E.Mode=0) Or ((E.Mode=1) And
      (Lum>=LongInt(E.Threshold)*1000)) Or ((E.Mode=2) And
      (Lum<=LongInt(E.Threshold)*1000)) Or
      ((E.Mode=3) And (Color=(FgColor And 15))) Then Inc(Matches);
    End;
   End;
   If E.Invert Then Matches:=9-Matches;
   If Matches*100>=E.Coverage*9 Then Begin
    Stats.Mask[Y*GW+X]:=1;Inc(Stats.Cells);
   End;
  End;
 End;
 If Not Failed And (Stats.Cells=0) Then Begin
  Error:='Masque vide : modifier source, seuil ou inversion.';Failed:=True;
 End;
 RootCount:=0;
 If Not Failed Then For Y:=0 To GH-1 Do For X:=0 To GW-1 Do
  If Solid(X,Y) Then Begin
   Cell:=Y*GW+X;
   If Solid(X+1,Y) Then Begin
    Join(Cell*4+1,(Cell+1)*4);Join(Cell*4+2,(Cell+1)*4+3);
   End;
   If Solid(X,Y+1) Then Begin
    Join(Cell*4+3,(Cell+GW)*4);Join(Cell*4+2,(Cell+GW)*4+1);
   End;
   If Not Solid(X,Y-1) Then Inc(Stats.Edges);
   If Not Solid(X+1,Y) Then Inc(Stats.Edges);
   If Not Solid(X,Y+1) Then Inc(Stats.Edges);
   If Not Solid(X-1,Y) Then Inc(Stats.Edges);
   If Work^.Visited[Cell]=0 Then Begin
    Inc(Stats.Groups);Head:=0;Tail:=0;Enqueue(X,Y);
    While Head<Tail Do Begin
     N:=Work^.Queue[Head];Inc(Head);NX:=N Mod GW;NY:=N Div GW;
     Enqueue(NX-1,NY);Enqueue(NX+1,NY);Enqueue(NX,NY-1);Enqueue(NX,NY+1);
    End;
   End;
  End;
 If Not Failed Then Begin
  { Compter les racines sans fusionner les contacts diagonaux. }
  For I:=0 To GW*GH-1 Do If Stats.Mask[I]<>0 Then
   For J:=0 To 3 Do Begin N:=Root(I*4+J);
    If Work^.Index[N]<0 Then Begin Inc(RootCount);Work^.Index[N]:=0;End;
   End;
  For I:=0 To GW*GH*4-1 Do Work^.Index[I]:=-1;
  Stats.Vertices:=LongInt(RootCount)*(E.Segments+1);
  Stats.Triangles:=LongInt(Stats.Edges)*E.Segments*2;
  If E.Caps Then Inc(Stats.Triangles,LongInt(Stats.Cells)*4);
  If (Stats.Vertices>120000) Or (Stats.Triangles>40000) Then Begin
   Error:='Maillage trop dense : reduire precision ou segments.';Failed:=True;
  End;
 End;
 If Not Failed Then Begin
  M:=PMesh(RotationAllocate(SizeOf(TMesh)));
  If M=Nil Then Failed:=True
  Else Begin
   FillChar(M^,SizeOf(TMesh),0);M^.References:=1;
   M^.Vertices:=PMeshVertices(RotationAllocate(SizeOf(TMeshVertices)));
   M^.Triangles:=PMeshTriangles(RotationAllocate(SizeOf(TMeshTriangles)));
   If (M^.Vertices=Nil) Or (M^.Triangles=Nil) Then Failed:=True;
  End;
 End;
 If Not Failed Then For Y:=0 To GH-1 Do Begin
  If Cancelled Then Begin Failed:=True;Break;End;
  For X:=0 To GW-1 Do If Solid(X,Y) Then Begin
   Cell:=Y*GW+X;
   If E.Caps Then Begin
    A0:=Vertex(Cell,0);A1:=Vertex(Cell,1);
    B0:=Vertex(Cell,2);B1:=Vertex(Cell,3);
    Triangle(A0,B1,B0);Triangle(A0,B0,A1);
    Triangle(A0+E.Segments,A1+E.Segments,B0+E.Segments);
    Triangle(A0+E.Segments,B0+E.Segments,B1+E.Segments);
   End;
   For I:=0 To 3 Do Begin
    DX:=0;DY:=0;
    Case I Of 0:DY:=-1;1:DX:=1;2:DY:=1;3:DX:=-1;End;
    If Not Solid(X+DX,Y+DY) Then Begin
     A0:=Vertex(Cell,I);A1:=Vertex(Cell,(I+1) Mod 4);
     For J:=0 To E.Segments-1 Do Begin
      Triangle(A0+J,A1+J,A1+J+1);Triangle(A0+J,A1+J+1,A0+J+1);
     End;
    End;
   End;
  End;
 End;
 FreeMem(Work,SizeOf(TExtrudeWork));
 If Failed Then Begin
  ReleaseMesh(M);
  If Error='' Then Error:='Generation annulee ou memoire faible.';
  Exit;
 End;
 M^.Source:='Extrusion '+Layers[ActiveLayer].Name;
 M^.Format:='Extrusion solide';M^.Groups:=Stats.Groups;M^.Materials:=1;
 Stats.Vertices:=M^.VertexCount;Stats.Triangles:=M^.TriangleCount;
 BuildExtrusionBounds:=True;
End;
Function BuildExtrusion(Const E:TExtrudeOptions;Progress:Boolean;
 Var M:PMesh;Var Stats:TExtrudeStats;Var Error:String):Boolean;
Begin
 BuildExtrusion:=BuildExtrusionBounds(E,Progress,False,SelectionRect,
  M,Stats,Error);
End;

Function BuildPathExtrusion(Const Path:TVectorPath;
 Const E:TExtrudeOptions;Var M:PMesh;Var Stats:TExtrudeStats;
 Var Error:String):Boolean;
Const EPS=1E-10;
Var P:Array[0..127] Of TVectorPoint;Order:Array[0..127] Of Integer;
 N,I,J,K,A,B,C,Prev,Next,Remaining,RemoveAt:Integer;
 Area,MinX,MaxX,MinY,MaxY,Extent,U,V,T,Scale,Angle,CosA,SinA:Double;
 Temp:TVectorPoint;Failed,Found:Boolean;
 Function OnLine(Const A,B,C:TVectorPoint):Boolean;
 Begin OnLine:=(Abs(PathCross(A,B,C))<EPS) And
  (C.X>=MeshMin(A.X,B.X)-EPS) And (C.X<=MeshMax(A.X,B.X)+EPS) And
  (C.Y>=MeshMin(A.Y,B.Y)-EPS) And (C.Y<=MeshMax(A.Y,B.Y)+EPS);End;
 Function Intersects(Const A,B,C,D:TVectorPoint):Boolean;
 Var X,Y,Z,W:Double;Hit:Boolean;
 Begin
  X:=PathCross(A,B,C);Y:=PathCross(A,B,D);
  Z:=PathCross(C,D,A);W:=PathCross(C,D,B);
  Hit:=(((X>EPS) And (Y<-EPS)) Or ((X<-EPS) And (Y>EPS))) And
   (((Z>EPS) And (W<-EPS)) Or ((Z<-EPS) And (W>EPS)));
  Intersects:=Hit Or OnLine(A,B,C) Or OnLine(A,B,D) Or
   OnLine(C,D,A) Or OnLine(C,D,B);
 End;
 Procedure Face(A,B,C:LongInt);
 Begin If Not MeshFace(M,A,B,C) Then Failed:=True;End;
 Procedure Cap(A,B,C:Integer);
 Var S:LongInt;
 Begin
  If Not E.Caps Then Exit;S:=E.Segments+1;
  Face(A*S,B*S,C*S);
  Face(A*S+E.Segments,C*S+E.Segments,B*S+E.Segments);
 End;
Begin
 BuildPathExtrusion:=False;M:=Nil;Error:='';
 FillChar(Stats,SizeOf(Stats),0);N:=Path.Count;
 If (ImgW<1) Or (ImgH<1) Or (ImgW>4096) Or (ImgH>4096) Then Begin
  Error:='Dimensions du document invalides.';Exit;End;
 If Not ExtrudeOptionsValid(E) Then Begin
  Error:='Parametres invalides (torsion : 45 deg par segment).';Exit;End;
 If (N<3) Or (N>128) Or Not Path.Closed Then Begin
  Error:='Un trace ferme de 3 a 128 points est necessaire.';Exit;End;
 MinX:=1E30;MinY:=1E30;MaxX:=-1E30;MaxY:=-1E30;
 For I:=0 To N-1 Do Begin
  If Not ((Path.Points[I].X>=0) And (Path.Points[I].X<=1) And
   (Path.Points[I].Y>=0) And (Path.Points[I].Y<=1)) Then Begin
   Error:='Point hors du document.';Exit;
  End;
  P[I].X:=Path.Points[I].X*ImgW;P[I].Y:=-Path.Points[I].Y*ImgH;
  MinX:=MeshMin(MinX,P[I].X);MaxX:=MeshMax(MaxX,P[I].X);
  MinY:=MeshMin(MinY,P[I].Y);MaxY:=MeshMax(MaxY,P[I].Y);
 End;
 Extent:=MeshMax(MaxX-MinX,MaxY-MinY);
 If Extent<0.000001 Then Begin Error:='Trace trop petit.';Exit;End;
 For I:=0 To N-1 Do Begin
  P[I].X:=(P[I].X-(MinX+MaxX)/2)/Extent;
  P[I].Y:=(P[I].Y-(MinY+MaxY)/2)/Extent;
 End;
 For I:=0 To N-1 Do Begin
  J:=(I+1) Mod N;
  If Sqr(P[I].X-P[J].X)+Sqr(P[I].Y-P[J].Y)<EPS*EPS Then Begin
   Error:='Deux points consecutifs sont identiques.';Exit;End;
 End;
 For I:=0 To N-1 Do For J:=I+1 To N-1 Do
  If (J<>((I+1) Mod N)) And (I<>((J+1) Mod N)) Then
   If Intersects(P[I],P[(I+1) Mod N],P[J],P[(J+1) Mod N]) Then Begin
    Error:='Le trace se croise ou se touche lui-meme.';Exit;
   End;
 { Supprimer les points alignes sans changer le trace de travail. }
 Repeat
  RemoveAt:=-1;
  For I:=0 To N-1 Do Begin
   Prev:=(I+N-1) Mod N;Next:=(I+1) Mod N;
   If Abs(PathCross(P[Prev],P[I],P[Next]))<EPS Then Begin
    If (P[Prev].X-P[I].X)*(P[Next].X-P[I].X)+
     (P[Prev].Y-P[I].Y)*(P[Next].Y-P[I].Y)>=0 Then Begin
     Error:='Le trace revient sur un segment.';Exit;
    End;
    RemoveAt:=I;Break;
   End;
  End;
  If RemoveAt>=0 Then Begin
   For I:=RemoveAt To N-2 Do P[I]:=P[I+1];Dec(N);
  End;
 Until (RemoveAt<0) Or (N<3);
 If N<3 Then Begin Error:='Trace aligne : aucune surface.';Exit;End;
 Area:=0;For I:=0 To N-1 Do Begin J:=(I+1) Mod N;
  Area:=Area+P[I].X*P[J].Y-P[J].X*P[I].Y;End;
 If Abs(Area)<EPS Then Begin Error:='Surface du trace nulle.';Exit;End;
 If Area<0 Then For I:=0 To N Div 2-1 Do Begin
  Temp:=P[I];P[I]:=P[N-1-I];P[N-1-I]:=Temp;End;
 M:=PMesh(RotationAllocate(SizeOf(TMesh)));
 If M=Nil Then Begin Error:='Memoire insuffisante.';Exit;End;
 FillChar(M^,SizeOf(TMesh),0);M^.References:=1;
 M^.Vertices:=PMeshVertices(RotationAllocate(SizeOf(TMeshVertices)));
 M^.Triangles:=PMeshTriangles(RotationAllocate(SizeOf(TMeshTriangles)));
 If (M^.Vertices=Nil) Or (M^.Triangles=Nil) Then Begin
  ReleaseMesh(M);Error:='Memoire insuffisante.';Exit;End;
 Failed:=False;
 For I:=0 To N-1 Do For J:=0 To E.Segments Do Begin
  T:=J/E.Segments;Scale:=1+E.Taper/100.0*T;
  Angle:=E.Twist*3.141592653589793/1800*T;
  CosA:=Cos(Angle);SinA:=Sin(Angle);U:=P[I].X;V:=P[I].Y;
  If Not MeshVertex(M,(U*CosA-V*SinA)*Scale,(U*SinA+V*CosA)*Scale,
   E.Depth/1000.0*(0.5-T)) Then Failed:=True;
 End;
 For I:=0 To N-1 Do Order[I]:=I;Remaining:=N;
 While Remaining>3 Do Begin
  Found:=False;
  For I:=0 To Remaining-1 Do Begin
   A:=Order[(I+Remaining-1) Mod Remaining];B:=Order[I];
   C:=Order[(I+1) Mod Remaining];
   If PathCross(P[A],P[B],P[C])>EPS Then Begin
    Found:=True;
    For J:=0 To Remaining-1 Do Begin
     K:=Order[J];If (K=A) Or (K=B) Or (K=C) Then Continue;
     If (PathCross(P[A],P[B],P[K])>=-EPS) And
      (PathCross(P[B],P[C],P[K])>=-EPS) And
      (PathCross(P[C],P[A],P[K])>=-EPS) Then Found:=False;
    End;
    If Found Then Begin
     Cap(A,B,C);For J:=I To Remaining-2 Do Order[J]:=Order[J+1];
     Dec(Remaining);Break;
    End;
   End;
  End;
  If Not Found Then Begin Failed:=True;Break;End;
 End;
 If Not Failed Then Cap(Order[0],Order[1],Order[2]);
 For I:=0 To N-1 Do For J:=0 To E.Segments-1 Do Begin
  A:=I*(E.Segments+1)+J;B:=((I+1) Mod N)*(E.Segments+1)+J;
  Face(A,B+1,B);Face(A,A+1,B+1);
 End;
 If Failed Then Begin ReleaseMesh(M);
  Error:='Impossible de trianguler ce contour.';Exit;End;
 M^.Source:='Extrusion trace';M^.Format:='Trace vectoriel';
 M^.Groups:=1;M^.Materials:=1;Stats.Cells:=N;Stats.Groups:=1;Stats.Edges:=N;
 Stats.Vertices:=M^.VertexCount;Stats.Triangles:=M^.TriangleCount;
 BuildPathExtrusion:=True;
End;

{ Zone d'extrusion locale : aucune modification de la selection du document. }
Type TSelectionExtrude=Record
 Bounds:TRect;Shape,Radius,Border:Integer;
End;
Function SelectionExtrudeValid(Const R:TSelectionExtrude):Boolean;
Begin
 SelectionExtrudeValid:=(R.Bounds.L>=0) And (R.Bounds.T>=0) And
  (R.Bounds.R>=R.Bounds.L) And (R.Bounds.B>=R.Bounds.T) And
  (R.Bounds.R<ImgW) And (R.Bounds.B<ImgH) And
  (R.Shape>=0) And (R.Shape<=4) And (R.Radius>=1) And
  (R.Radius<=49) And (R.Border>=1) And (R.Border<=49);
End;
Procedure DefaultSelectionExtrude(Var R:TSelectionExtrude);
Begin
 FillChar(R,SizeOf(R),0);R.Radius:=20;R.Border:=15;
 R.Bounds.L:=0;R.Bounds.T:=0;R.Bounds.R:=ImgW-1;R.Bounds.B:=ImgH-1;
 If SelectionActive Then Begin
  R.Bounds.L:=Max(0,Min(SelectionRect.L,SelectionRect.R));
  R.Bounds.T:=Max(0,Min(SelectionRect.T,SelectionRect.B));
  R.Bounds.R:=Min(ImgW-1,Max(SelectionRect.L,SelectionRect.R));
  R.Bounds.B:=Min(ImgH-1,Max(SelectionRect.T,SelectionRect.B));
 End;
 If Not SelectionExtrudeValid(R) Then Begin
  R.Bounds.L:=0;R.Bounds.T:=0;R.Bounds.R:=ImgW-1;R.Bounds.B:=ImgH-1;
 End;
End;
Procedure SelectionExtrudePath(Const R:TSelectionExtrude;Precision:Integer;
 Var P:TVectorPath);
Var I,J,N,Corner,Steps:Integer;L,T,W,H,Radius,A,CX,CY:Double;
Begin
 FillChar(P,SizeOf(P),0);P.Closed:=True;
 If Not SelectionExtrudeValid(R) Then Exit;
 L:=R.Bounds.L;T:=R.Bounds.T;W:=R.Bounds.R-L+1;H:=R.Bounds.B-T+1;
 If R.Shape=1 Then Begin
  N:=Max(8,Min(64,Precision));P.Count:=N;
  For I:=0 To N-1 Do Begin
   A:=I*2*3.141592653589793/N;
   P.Points[I].X:=(L+W/2+Cos(A)*W/2)/ImgW;
   P.Points[I].Y:=(T+H/2+Sin(A)*H/2)/ImgH;
  End;
 End Else If R.Shape=2 Then Begin
  Steps:=Max(2,Min(16,Precision Div 4));Radius:=Min(Round(W),Round(H))*
   R.Radius/100.0;N:=0;
  For Corner:=0 To 3 Do Begin
   Case Corner Of
    0:Begin CX:=L+W-Radius;CY:=T+Radius;End;
    1:Begin CX:=L+W-Radius;CY:=T+H-Radius;End;
    2:Begin CX:=L+Radius;CY:=T+H-Radius;End;
    3:Begin CX:=L+Radius;CY:=T+Radius;End;
   End;
   For J:=0 To Steps Do Begin
    A:=(-90+Corner*90+J*90.0/Steps)*3.141592653589793/180;
    P.Points[N].X:=(CX+Radius*Cos(A))/ImgW;
    P.Points[N].Y:=(CY+Radius*Sin(A))/ImgH;Inc(N);
   End;
  End;P.Count:=N;
 End Else Begin
  P.Count:=4;
  P.Points[0].X:=L/ImgW;P.Points[0].Y:=T/ImgH;
  P.Points[1].X:=(L+W)/ImgW;P.Points[1].Y:=T/ImgH;
  P.Points[2].X:=(L+W)/ImgW;P.Points[2].Y:=(T+H)/ImgH;
  P.Points[3].X:=L/ImgW;P.Points[3].Y:=(T+H)/ImgH;
 End;
 For I:=0 To P.Count-1 Do Begin
  P.Points[I].X:=MeshMax(0,MeshMin(1,P.Points[I].X));
  P.Points[I].Y:=MeshMax(0,MeshMin(1,P.Points[I].Y));
 End;
End;
Function BuildSelectionExtrusion(Const R:TSelectionExtrude;
 Const E:TExtrudeOptions;Progress:Boolean;Var M:PMesh;
 Var Stats:TExtrudeStats;Var Error:String):Boolean;
Var P:TVectorPath;I,J,K,N,GW,GH,X,Y:Integer;
 A,B,C,D:LongInt;U,V,W,H,S,T,Angle,Scale,XX,YY,Inset:Double;
 Good,Inside:Boolean;Options:TExtrudeOptions;
 Procedure Face(A,B,C:LongInt);
 Begin If Not MeshFace(M,A,B,C) Then Good:=False;End;
 Function Node(Point,Ring:Integer):LongInt;
 Begin Node:=LongInt(Point)*(E.Segments+1)+Ring;End;
Begin
 BuildSelectionExtrusion:=False;M:=Nil;Error:='';
 FillChar(Stats,SizeOf(Stats),0);
 If Not SelectionExtrudeValid(R) Or Not ExtrudeOptionsValid(E) Then Begin
  Error:='Zone ou parametres d''extrusion invalides.';Exit;End;
 If R.Shape=4 Then Begin
  Options:=E;Options.SelectionOnly:=False;
  BuildSelectionExtrusion:=BuildExtrusionBounds(Options,Progress,True,
   R.Bounds,M,Stats,Error);
  If M<>Nil Then Begin M^.Source:='Extrusion selection';
   M^.Format:='Selection 3D';End;Exit;
 End;
 SelectionExtrudePath(R,E.Resolution,P);
 If R.Shape<>3 Then Begin
  If Not BuildPathExtrusion(P,E,M,Stats,Error) Then Exit;
 End Else Begin
  W:=R.Bounds.R-R.Bounds.L+1;H:=R.Bounds.B-R.Bounds.T+1;
  S:=MeshMax(W,H);Inset:=MeshMin(W,H)*R.Border/100.0;
  P.Count:=8;
  P.Points[4].X:=(R.Bounds.L+Inset)/ImgW;
  P.Points[4].Y:=(R.Bounds.T+Inset)/ImgH;
  P.Points[5].X:=(R.Bounds.R+1-Inset)/ImgW;
  P.Points[5].Y:=(R.Bounds.T+Inset)/ImgH;
  P.Points[6].X:=(R.Bounds.R+1-Inset)/ImgW;
  P.Points[6].Y:=(R.Bounds.B+1-Inset)/ImgH;
  P.Points[7].X:=(R.Bounds.L+Inset)/ImgW;
  P.Points[7].Y:=(R.Bounds.B+1-Inset)/ImgH;
  M:=PMesh(RotationAllocate(SizeOf(TMesh)));
  If M=Nil Then Begin Error:='Memoire insuffisante.';Exit;End;
  FillChar(M^,SizeOf(TMesh),0);M^.References:=1;
  M^.Vertices:=PMeshVertices(RotationAllocate(SizeOf(TMeshVertices)));
  M^.Triangles:=PMeshTriangles(RotationAllocate(SizeOf(TMeshTriangles)));
  If (M^.Vertices=Nil) Or (M^.Triangles=Nil) Then Begin
   ReleaseMesh(M);Error:='Memoire insuffisante.';Exit;End;
  Good:=True;
  For I:=0 To 7 Do For J:=0 To E.Segments Do Begin
   U:=(P.Points[I].X*ImgW-(R.Bounds.L+W/2))/S;
   V:=((R.Bounds.T+H/2)-P.Points[I].Y*ImgH)/S;
   T:=J/E.Segments;Scale:=1+E.Taper/100.0*T;
   Angle:=E.Twist*3.141592653589793/1800*T;
   XX:=(U*Cos(Angle)-V*Sin(Angle))*Scale;
   YY:=(U*Sin(Angle)+V*Cos(Angle))*Scale;
   If Not MeshVertex(M,XX,YY,E.Depth/1000.0*(0.5-T)) Then Good:=False;
  End;
  For I:=0 To 3 Do Begin
   J:=(I+1) Mod 4;
   If E.Caps Then Begin
    A:=Node(I,0);B:=Node(I+4,0);C:=Node(J+4,0);D:=Node(J,0);
    Face(A,B,C);Face(A,C,D);
    A:=Node(I,E.Segments);B:=Node(I+4,E.Segments);
    C:=Node(J+4,E.Segments);D:=Node(J,E.Segments);
    Face(A,C,B);Face(A,D,C);
   End;
   For K:=0 To E.Segments-1 Do Begin
    A:=Node(I,K);B:=Node(J,K);Face(A,B,B+1);Face(A,B+1,A+1);
    A:=Node(I+4,K);B:=Node(J+4,K);Face(A,B+1,B);Face(A,A+1,B+1);
   End;
  End;
  If Not Good Then Begin ReleaseMesh(M);
   Error:='Impossible de construire le cadre.';Exit;End;
  Stats.Cells:=8;Stats.Groups:=1;Stats.Edges:=8;
 End;
 M^.Source:='Extrusion selection';M^.Format:='Selection 3D';
 M^.Groups:=1;M^.Materials:=1;Stats.Vertices:=M^.VertexCount;
 Stats.Triangles:=M^.TriangleCount;
 { Masque de controle seulement : la geometrie reste vectorielle. }
 W:=R.Bounds.R-R.Bounds.L+1;H:=R.Bounds.B-R.Bounds.T+1;
 GW:=E.Resolution;GH:=Max(1,Round(E.Resolution*1.0*H/W));
 If H>W Then Begin GH:=E.Resolution;
  GW:=Max(1,Round(E.Resolution*1.0*W/H));End;
 Stats.Width:=GW;Stats.Height:=GH;
 For Y:=0 To GH-1 Do For X:=0 To GW-1 Do Begin
  U:=(R.Bounds.L+(X+0.5)*W/GW)/ImgW;
  V:=(R.Bounds.T+(Y+0.5)*H/GH)/ImgH;Inside:=False;
  N:=P.Count;If R.Shape=3 Then N:=4;
  J:=N-1;
  For I:=0 To N-1 Do Begin
   If (P.Points[I].Y>V)<>(P.Points[J].Y>V) Then
    If U<(P.Points[J].X-P.Points[I].X)*(V-P.Points[I].Y)/
     (P.Points[J].Y-P.Points[I].Y)+P.Points[I].X Then Inside:=Not Inside;
   J:=I;
  End;
  If R.Shape=3 Then Begin
   XX:=U*ImgW-R.Bounds.L;YY:=V*ImgH-R.Bounds.T;
   If (XX>Inset) And (XX<W-Inset) And (YY>Inset) And (YY<H-Inset)
    Then Inside:=False;
  End;
  If Inside Then Stats.Mask[Y*GW+X]:=1;
 End;
 BuildSelectionExtrusion:=True;
End;

Type TLayerMeshOptions=Record
 Shape,UCount,VCount,Amount,ZeroLevel,LowLevel,HighLevel,Gamma,
 Smooth,YScale,Base,Channel:Integer;
 CompositeSource,SelectionOnly,Invert,Closed,Holes,Alternate,NewLayer:Boolean;
End;
 TLayerMeshStats=Record
 Bounds:TRect;Vertices,Triangles,Missing,Clamped:LongInt;
 MinHeight,MaxHeight:Double;Closed:Boolean;
End;
 TLayerMeshMask=Array[0..16640] Of Byte;PLayerMeshMask=^TLayerMeshMask;
Procedure DefaultLayerMeshOptions(Var O:TLayerMeshOptions);
Begin
 FillChar(O,SizeOf(O),0);O.UCount:=32;O.VCount:=24;O.Amount:=50;
 O.ZeroLevel:=128;O.HighLevel:=255;O.Gamma:=100;O.YScale:=100;O.Base:=10;
 O.Closed:=True;O.Alternate:=True;O.NewLayer:=True;
End;
Function LayerMeshOptionsValid(Const O:TLayerMeshOptions):Boolean;
Begin
 LayerMeshOptionsValid:=(O.Shape>=0) And (O.Shape<=3) And
  (O.UCount>=8) And (O.UCount<=128) And (O.VCount>=4) And
  (O.VCount<=128) And (O.Amount>=0) And (O.Amount<=200) And
  (O.ZeroLevel>=0) And (O.ZeroLevel<=255) And
  (O.LowLevel>=0) And (O.LowLevel<O.HighLevel) And (O.HighLevel<=255) And
  (O.Gamma>=25) And (O.Gamma<=400) And (O.Smooth>=0) And (O.Smooth<=8) And
  (O.Channel>=0) And (O.Channel<=4) And
  (O.YScale>=10) And (O.YScale<=400) And (O.Base>=1) And (O.Base<=100) And
  (Not O.Holes Or ((O.Shape=0) And Not O.Closed));
End;
Function LayerMeshBounds(Const O:TLayerMeshOptions;Var Bounds:TRect):Boolean;
Begin
 Bounds.L:=0;Bounds.T:=0;Bounds.R:=ImgW-1;Bounds.B:=ImgH-1;
 LayerMeshBounds:=False;
 If (ImgW<1) Or (ImgH<1) Or (ImgW>4096) Or (ImgH>4096) Then Exit;
 If O.SelectionOnly Then Begin
  If Not SelectionActive Then Exit;
  Bounds.L:=Max(0,Min(SelectionRect.L,SelectionRect.R));
  Bounds.T:=Max(0,Min(SelectionRect.T,SelectionRect.B));
  Bounds.R:=Min(ImgW-1,Max(SelectionRect.L,SelectionRect.R));
  Bounds.B:=Min(ImgH-1,Max(SelectionRect.T,SelectionRect.B));
 End;
 LayerMeshBounds:=(Bounds.L<=Bounds.R) And (Bounds.T<=Bounds.B);
End;
{ Echantillonnage bilineaire, bouclage adapte a la primitive. }
Procedure LayerMeshSample(Const O:TLayerMeshOptions;Const Bounds:TRect;
 U,V:Double;Var Value,Alpha:Double);
Var SW,SH,IX,IY,X,Y,J,K,N,DX,DY,Samples:Integer;SX,SY,FX,FY,WX,WY,W,
 Sum,A,Total,LocalValue:Double;Color:Byte;Lum:LongInt;
Begin
 SW:=Bounds.R-Bounds.L+1;SH:=Bounds.B-Bounds.T+1;
 Sum:=0;Total:=0;A:=0;Samples:=1;If O.Smooth>0 Then Samples:=9;
 For N:=0 To Samples-1 Do Begin
  DX:=0;DY:=0;If Samples>1 Then Begin
   DX:=(N Mod 3-1)*O.Smooth;DY:=(N Div 3-1)*O.Smooth;End;
  SX:=U*SW-0.5+DX;SY:=V*SH-0.5+DY;
  IX:=Trunc(SX+65536)-65536;IY:=Trunc(SY+65536)-65536;
  FX:=SX-IX;FY:=SY-IY;
  For J:=0 To 1 Do For K:=0 To 1 Do Begin
   X:=IX+K;Y:=IY+J;
   If O.Shape<>0 Then Begin X:=X Mod SW;If X<0 Then Inc(X,SW);End
   Else X:=Max(0,Min(SW-1,X));
   If O.Shape=3 Then Begin Y:=Y Mod SH;If Y<0 Then Inc(Y,SH);End
   Else Y:=Max(0,Min(SH-1,Y));
   WX:=1-FX;If K=1 Then WX:=FX;WY:=1-FY;If J=1 Then WY:=FY;W:=WX*WY;
   If O.CompositeSource Then Color:=Composite(Bounds.L+X,Bounds.T+Y)
   Else Color:=GetLayerPixel(ActiveLayer,Bounds.L+X,Bounds.T+Y);
   Total:=Total+W;
   If Color<>255 Then Begin
    Color:=Color And 15;A:=A+W;
    Case O.Channel Of
     1:LocalValue:=VGA_R[Color]/255.0;
     2:LocalValue:=VGA_G[Color]/255.0;
     3:LocalValue:=VGA_B[Color]/255.0;
     Else Begin
      Lum:=LongInt(VGA_R[Color])*299+LongInt(VGA_G[Color])*587+
       LongInt(VGA_B[Color])*114;LocalValue:=Lum/255000.0;
     End;
    End;Sum:=Sum+LocalValue*W;
   End;
  End;
 End;
 Alpha:=0;If Total>0 Then Alpha:=A/Total;
 Value:=O.ZeroLevel/255.0;
 If A>0.000001 Then Value:=Sum/A;
 If O.Channel=4 Then Value:=Alpha;
End;
Procedure LayerMeshHeight(Const O:TLayerMeshOptions;Const Bounds:TRect;
 U,V:Double;Var Height,Alpha:Double);
Var Value:Double;
Begin
 LayerMeshSample(O,Bounds,U,V,Value,Alpha);Height:=0;
 If (Alpha<0.000001) And (O.Channel<>4) Then Exit;
 Value:=MeshMax(0,MeshMin(1,(Value*255-O.LowLevel)/
  (O.HighLevel-O.LowLevel)));
 If O.Invert Then Value:=1-Value;
 If Value>0 Then Value:=Exp(Ln(Value)*O.Gamma/100.0);
 Height:=(Value-O.ZeroLevel/255.0)*O.Amount/100.0;
End;
Function BuildLayerMesh(Const O:TLayerMeshOptions;Progress:Boolean;
 Var M:PMesh;Var Stats:TLayerMeshStats;Var Error:String):Boolean;
Const PI_VALUE=3.141592653589793;
Var Mask:PLayerMeshMask;I,J,K,NU,NV,Rows:Integer;
 A,B,C,D,Count,TopCount,TopPole,BottomPole:LongInt;
 SW,SH,U,V,H,Alpha,Radius,Theta,Phi,X,Y,Z,BaseLevel,Sum:Double;
 Failed:Boolean;Key:Char;
 Function Sample(U,V:Double):Double;
 Var H,Alpha:Double;
 Begin
  LayerMeshHeight(O,Stats.Bounds,U,V,H,Alpha);Sample:=H;
  If Alpha<0.5 Then Inc(Stats.Missing);
  Stats.MinHeight:=MeshMin(Stats.MinHeight,H);
  Stats.MaxHeight:=MeshMax(Stats.MaxHeight,H);
 End;
 Function BoundRadius(R,Minimum,Maximum:Double):Double;
 Begin
  If (R<Minimum) Or (R>Maximum) Then Inc(Stats.Clamped);
  BoundRadius:=MeshMax(Minimum,MeshMin(Maximum,R));
 End;
 Function Node(I,J:Integer):LongInt;
 Begin
  If O.Shape=0 Then Node:=LongInt(J)*(NU+1)+I
  Else Begin
   I:=I Mod NU;If O.Shape=3 Then J:=J Mod NV;
   Node:=LongInt(J)*NU+I;
  End;
 End;
 Procedure Vertex(X,Y,Z:Double);
 Begin If Not MeshVertex(M,X,Y,Z) Then Failed:=True;End;
 Procedure Face(A,B,C:LongInt);
 Begin
  If Mask<>Nil Then If (Mask^[A]=0) Or (Mask^[B]=0) Or (Mask^[C]=0)
   Then Exit;
  If Not MeshFace(M,A,B,C) Then Failed:=True;
 End;
 Procedure Quad(A,B,C,D:LongInt;Flip,OtherDiagonal:Boolean);
 Begin
  If Flip Then Begin
   If OtherDiagonal Then Begin Face(A,D,B);Face(B,D,C);End
   Else Begin Face(A,D,C);Face(A,C,B);End;
  End Else Begin
   If OtherDiagonal Then Begin Face(A,B,D);Face(B,C,D);End
   Else Begin Face(A,B,C);Face(A,C,D);End;
  End;
 End;
 Procedure Side(A,B:LongInt);
 Begin Face(A,B,B+TopCount);Face(A,B+TopCount,A+TopCount);End;
 Function Cancelled(Row,Total:Integer):Boolean;
 Begin
  Cancelled:=False;If Not Progress Or (Row Mod 8<>0) Then Exit;
  HideMouseCursor;
  FillRect(20,ScreenHeight-45,ScreenWidth-20,ScreenHeight-23,LightGray);
  SetColor(Black);OutTextXY(28,ScreenHeight-38,
   'Maillage : '+IntToStr(LongInt(Row)*100 Div Total)+'% - Echap : annuler');
  ShowMouseCursor;
  If KeyPressed Then Begin Key:=ReadKey;Cancelled:=Key=#27;End;
 End;
Begin
 BuildLayerMesh:=False;M:=Nil;Mask:=Nil;Error:='';
 FillChar(Stats,SizeOf(Stats),0);
 If Not LayerMeshOptionsValid(O) Then Begin
  Error:='Parametres invalides ou socle incompatible avec les trous.';Exit;
 End;
 If Not LayerMeshBounds(O,Stats.Bounds) Then Begin
  Error:='Source invalide ou aucune selection active.';Exit;End;
 NU:=O.UCount;NV:=O.VCount;
 Case O.Shape Of
  0:Begin Stats.Vertices:=LongInt(NU+1)*(NV+1);
   Stats.Triangles:=LongInt(NU)*NV*2;
   If O.Closed Then Begin Stats.Vertices:=Stats.Vertices*2;
    Stats.Triangles:=Stats.Triangles*2+LongInt(NU+NV)*4;End;
   Stats.Closed:=O.Closed;
  End;
  1:Begin Stats.Vertices:=LongInt(NU)*(NV+1);
   Stats.Triangles:=LongInt(NU)*NV*2;
   If O.Closed Then Begin Inc(Stats.Vertices,2);
    Inc(Stats.Triangles,LongInt(NU)*2);End;Stats.Closed:=O.Closed;
  End;
  2:Begin Stats.Vertices:=LongInt(NU)*(NV-1)+2;
   Stats.Triangles:=LongInt(NU)*(NV-1)*2;Stats.Closed:=True;End;
  3:Begin Stats.Vertices:=LongInt(NU)*NV;
   Stats.Triangles:=LongInt(NU)*NV*2;Stats.Closed:=True;End;
 End;
 If (Stats.Vertices>120000) Or (Stats.Triangles>40000) Then Begin
  Error:='Maillage trop dense : reduire la grille U ou V.';Exit;
 End;
 M:=PMesh(RotationAllocate(SizeOf(TMesh)));
 If M=Nil Then Begin Error:='Memoire insuffisante.';Exit;End;
 FillChar(M^,SizeOf(TMesh),0);M^.References:=1;
 M^.Vertices:=PMeshVertices(RotationAllocate(SizeOf(TMeshVertices)));
 M^.Triangles:=PMeshTriangles(RotationAllocate(SizeOf(TMeshTriangles)));
 If (O.Shape=0) And O.Holes Then
  Mask:=PLayerMeshMask(RotationAllocate(SizeOf(TLayerMeshMask)));
 Failed:=(M^.Vertices=Nil) Or (M^.Triangles=Nil) Or
  (((O.Shape=0) And O.Holes) And (Mask=Nil));
 Stats.MinHeight:=1E30;Stats.MaxHeight:=-1E30;
 SW:=Stats.Bounds.R-Stats.Bounds.L+1;SH:=Stats.Bounds.B-Stats.Bounds.T+1;
 Rows:=NV+1;If O.Shape=2 Then Rows:=NV-1;
 If O.Shape=3 Then Rows:=NV;
 If Not Failed Then For J:=0 To Rows-1 Do Begin
  If Cancelled(J,Rows) Then Begin Failed:=True;Break;End;
  V:=J/NV;If O.Shape=2 Then V:=(J+1)/NV;
  Count:=NU;If O.Shape=0 Then Inc(Count);
  For I:=0 To Count-1 Do Begin
   U:=I/NU;H:=Sample(U,V);Theta:=U*2*PI_VALUE;
   Case O.Shape Of
    0:Begin
     X:=(U-0.5)*SW/MeshMax(SW,SH);
     Y:=(0.5-V)*SH/MeshMax(SW,SH)*O.YScale/100.0;Z:=H;
     If Mask<>Nil Then Begin
      LayerMeshSample(O,Stats.Bounds,U,V,Sum,Alpha);
      Mask^[M^.VertexCount]:=Ord(Alpha>=0.5);
     End;
    End;
    1:Begin Radius:=BoundRadius(0.5+H*0.25,0.02,1.0);
     X:=Sin(Theta)*Radius;Z:=Cos(Theta)*Radius;
     Y:=(0.5-V)*SH/SW*O.YScale/100.0;
    End;
    2:Begin Radius:=BoundRadius(0.5+H*0.25,0.02,1.0);Phi:=V*PI_VALUE;
     X:=Sin(Theta)*Sin(Phi)*Radius;Z:=Cos(Theta)*Sin(Phi)*Radius;
     Y:=Cos(Phi)*Radius*O.YScale/100.0;
    End;
    3:Begin Radius:=BoundRadius(0.15+H*0.15,0.015,0.315);
     Phi:=V*2*PI_VALUE;X:=(0.35+Radius*Cos(Phi))*Sin(Theta);
     Z:=(0.35+Radius*Cos(Phi))*Cos(Theta);
     Y:=Radius*Sin(Phi)*O.YScale/100.0;
    End;
   End;Vertex(X,Y,Z);
  End;
 End;
 If Not Failed Then Begin
  If O.Shape=2 Then Begin
   Sum:=0;For I:=0 To NU-1 Do Sum:=Sum+Sample(I/NU,0);
   Radius:=BoundRadius(0.5+Sum/NU*0.25,0.02,1.0);
   TopPole:=M^.VertexCount;Vertex(0,Radius*O.YScale/100.0,0);
   Sum:=0;For I:=0 To NU-1 Do Sum:=Sum+Sample(I/NU,1);
   Radius:=BoundRadius(0.5+Sum/NU*0.25,0.02,1.0);
   BottomPole:=M^.VertexCount;Vertex(0,-Radius*O.YScale/100.0,0);
  End;
  K:=NV;If O.Shape=2 Then K:=NV-2;
  For J:=0 To K-1 Do For I:=0 To NU-1 Do Begin
   A:=Node(I,J);B:=Node(I+1,J);C:=Node(I+1,J+1);D:=Node(I,J+1);
   Quad(A,B,C,D,O.Shape<>3,O.Alternate And ((I+J) Mod 2=1));
  End;
  If O.Shape=2 Then For I:=0 To NU-1 Do Begin
   Face(TopPole,Node(I,0),Node(I+1,0));
   Face(BottomPole,Node(I+1,NV-2),Node(I,NV-2));
  End;
  If (O.Shape=1) And O.Closed Then Begin
   TopPole:=M^.VertexCount;Vertex(0,SH/SW*O.YScale/200.0,0);
   BottomPole:=M^.VertexCount;Vertex(0,-SH/SW*O.YScale/200.0,0);
   For I:=0 To NU-1 Do Begin
    Face(TopPole,Node(I,0),Node(I+1,0));
    Face(BottomPole,Node(I+1,NV),Node(I,NV));
   End;
  End;
  If (O.Shape=0) And O.Closed Then Begin
   TopCount:=M^.VertexCount;BaseLevel:=M^.Minimum.Z-O.Base/100.0;
   For A:=0 To TopCount-1 Do
    Vertex(M^.Vertices^[A].X,M^.Vertices^[A].Y,BaseLevel);
   For J:=0 To NV-1 Do For I:=0 To NU-1 Do
    Quad(Node(I,J)+TopCount,Node(I+1,J)+TopCount,
     Node(I+1,J+1)+TopCount,Node(I,J+1)+TopCount,False,
     O.Alternate And ((I+J) Mod 2=1));
   For I:=0 To NU-1 Do Begin
    Side(Node(I,0),Node(I+1,0));Side(Node(I+1,NV),Node(I,NV));End;
   For J:=0 To NV-1 Do Begin
    Side(Node(NU,J),Node(NU,J+1));Side(Node(0,J+1),Node(0,J));End;
  End;
 End;
 If Mask<>Nil Then FreeMem(Mask,SizeOf(TLayerMeshMask));
 If Failed Or (M^.TriangleCount=0) Then Begin
  ReleaseMesh(M);Error:='Generation annulee, masque vide ou memoire faible.';
  Exit;
 End;
 M^.Source:='Maillage '+Layers[ActiveLayer].Name;M^.Format:='Carte de hauteur';
 M^.Groups:=1;M^.Materials:=1;Stats.Vertices:=M^.VertexCount;
 Stats.Triangles:=M^.TriangleCount;BuildLayerMesh:=True;
End;

Function ApplyExtrusion(const E:TExtrudeOptions;Const View:TMeshOptions;
 Var Error:String):Boolean;
Var M:PMesh;Stats:TExtrudeStats;Target:Integer;Success:Boolean;
Begin
 ApplyExtrusion:=False;
 If E.NewLayer And (LayerCount>=MAX_LAYERS) Then Begin
  Error:='Huit calques maximum : choisir Remplacer le calque.';Exit;
 End;
 If Not BuildExtrusion(E,True,M,Stats,Error) Then Exit;
 Target:=ActiveLayer;If E.NewLayer Then Target:=-1;
 Success:=ImportMeshLayer(M,View,Target);ReleaseMesh(M);
 ApplyExtrusion:=Success;
 If Not Success Then Error:='Operation annulee ou memoire faible.';
End;

Procedure RotateLayer90(Clockwise:Boolean);
Begin
 If ApplyRotation(900,Clockwise,True,True,True) Then;
End;

Procedure FlipH;
Var X, Y, T: Integer; V1, V2: Byte;
Begin
 PushUndo;
 For Y:=0 To ImgH-1 Do
  For X:=0 To (ImgW Div 2)-1 Do Begin
   T := ImgW-1-X;
   V1 := GetLayerPixel(ActiveLayer, X, Y);
   V2 := GetLayerPixel(ActiveLayer, T, Y);
   SetLayerPixel(ActiveLayer, X, Y, V2);
   SetLayerPixel(ActiveLayer, T, Y, V1);
  End;
 ImageModified := True;
End;

Procedure FlipV;
Var X, Y, T: Integer; V1, V2: Byte;
Begin
 PushUndo;
 For X:=0 To ImgW-1 Do
  For Y:=0 To (ImgH Div 2)-1 Do Begin
   T := ImgH-1-Y;
   V1 := GetLayerPixel(ActiveLayer, X, Y);
   V2 := GetLayerPixel(ActiveLayer, X, T);
   SetLayerPixel(ActiveLayer, X, Y, V2);
   SetLayerPixel(ActiveLayer, X, T, V1);
  End;
 ImageModified := True;
End;

{ ============================================================
   BMP Save / Load
  ============================================================ }

Function SaveBMP24(Const FileName: String): Boolean;
Var
 F: File;
 FH: TBMPFileHeader;
 IH: TBMPInfoHeader;
 RowSize, Pad, X, Y: Integer;
 V: Byte;
 RowBuf: Array[0..4095] of Byte;
Begin
 SaveBMP24 := False;
 RowSize := ((LongInt(ImgW) * 24 + 31) Div 32) * 4;
 Pad := RowSize - ImgW*3;

 Assign(F, FileName);
 {$I-} Rewrite(F, 1); {$I+}
 If IOResult<>0 Then Exit;

 FillChar(FH, SizeOf(FH), 0);
 FH.bfType := BMP_SIGNATURE;
 FH.bfOffBits := SizeOf(FH) + SizeOf(IH);
 FH.bfSize := FH.bfOffBits + LongInt(RowSize)*ImgH;

 FillChar(IH, SizeOf(IH), 0);
 IH.biSize := SizeOf(IH);
 IH.biWidth := ImgW;
 IH.biHeight := ImgH;
 IH.biPlanes := 1;
 IH.biBitCount := 24;
 IH.biCompression := 0;
 IH.biSizeImage := LongInt(RowSize)*ImgH;
 IH.biXPelsPerMeter:=Round(ImageDPI/0.0254);
 IH.biYPelsPerMeter:=IH.biXPelsPerMeter;

 BlockWrite(F, FH, SizeOf(FH));
 BlockWrite(F, IH, SizeOf(IH));

 For Y:=ImgH-1 DownTo 0 Do Begin
  For X:=0 To ImgW-1 Do Begin
   V := Composite(X, Y);
   If V=255 Then V:=15;  { transparent -> blanc a l'export }
   If V>15 Then V:=0;
   RowBuf[X*3]   := VGA_B[V];
   RowBuf[X*3+1] := VGA_G[V];
   RowBuf[X*3+2] := VGA_R[V];
  End;
  For X:=0 To Pad-1 Do RowBuf[ImgW*3 + X] := 0;
  BlockWrite(F, RowBuf, RowSize);
 End;

 Close(F);
 SaveBMP24 := True;
End;

{ ============================================================
   PSD Save (Adobe Photoshop, Mode 3 RGB, 8 bits, no compression)
  ============================================================ }

Function SavePSD(Const FileName: String): Boolean;
Var
 F: File;
 Hdr: Array[0..25] of Byte;
 Sect: Array[0..3] of Byte;
 Comp: Array[0..1] of Byte;
 RowBuf: Array[0..4095] of Byte;
 X, Y, Ch: Integer;
 V: Byte;
Begin
 SavePSD := False;
 If (ImgW < 1) Or (ImgH < 1) Or (ImgW > 4096) Then Exit;

 Assign(F, FileName);
 {$I-} Rewrite(F, 1); {$I+}
 If IOResult <> 0 Then Exit;

 FillChar(Hdr, SizeOf(Hdr), 0);
 { '8BPS' }
 Hdr[0]:=$38; Hdr[1]:=$42; Hdr[2]:=$50; Hdr[3]:=$53;
 { Version BE16 = 1 }
 Hdr[4]:=0; Hdr[5]:=1;
 { Reserved 6 zeros : Hdr[6..11] }
 { NumChans BE16 = 3 }
 Hdr[12]:=0; Hdr[13]:=3;
 { Height BE32 }
 Hdr[14] := Byte((LongInt(ImgH) Shr 24) And $FF);
 Hdr[15] := Byte((LongInt(ImgH) Shr 16) And $FF);
 Hdr[16] := Byte((LongInt(ImgH) Shr 8) And $FF);
 Hdr[17] := Byte(LongInt(ImgH) And $FF);
 { Width BE32 }
 Hdr[18] := Byte((LongInt(ImgW) Shr 24) And $FF);
 Hdr[19] := Byte((LongInt(ImgW) Shr 16) And $FF);
 Hdr[20] := Byte((LongInt(ImgW) Shr 8) And $FF);
 Hdr[21] := Byte(LongInt(ImgW) And $FF);
 { Depth BE16 = 8 }
 Hdr[22]:=0; Hdr[23]:=8;
 { ColorMode BE16 = 3 (RGB) }
 Hdr[24]:=0; Hdr[25]:=3;
 BlockWrite(F, Hdr, 26);

 { Color Mode Data : longueur 0 }
 FillChar(Sect, 4, 0); BlockWrite(F, Sect, 4);
 { Image Resources : longueur 0 }
 BlockWrite(F, Sect, 4);
 { Layer and Mask Info : longueur 0 }
 BlockWrite(F, Sect, 4);

 { Compression BE16 = 0 (raw) }
 Comp[0]:=0; Comp[1]:=0;
 BlockWrite(F, Comp, 2);

 { Donnees planaires : R complet, puis G complet, puis B complet }
 For Ch := 0 To 2 Do
  For Y := 0 To ImgH-1 Do Begin
   For X := 0 To ImgW-1 Do Begin
    V := Composite(X, Y);
    If V=255 Then V:=15;
    If V>15 Then V:=0;
    Case Ch Of
     0: RowBuf[X] := VGA_R[V];
     1: RowBuf[X] := VGA_G[V];
     2: RowBuf[X] := VGA_B[V];
    End;
   End;
   BlockWrite(F, RowBuf, ImgW);
  End;

 Close(F);
 SavePSD := True;
End;

{ ============================================================
   TGA Save (Targa, 24-bit BGR, uncompressed, top-down)
  ============================================================ }

Function SaveTGA24(Const FileName: String): Boolean;
Var
 F: File;
 Hdr: Array[0..17] of Byte;
 RowBuf: Array[0..4095] of Byte;
 X, Y: Integer;
 V: Byte;
Begin
 SaveTGA24 := False;
 If (ImgW < 1) Or (ImgH < 1) Or (ImgW > 4096) Then Exit;

 Assign(F, FileName);
 {$I-} Rewrite(F, 1); {$I+}
 If IOResult <> 0 Then Exit;

 FillChar(Hdr, SizeOf(Hdr), 0);
 Hdr[2] := 2;                        { Uncompressed truecolor }
 Hdr[12] := Byte(ImgW And $FF);
 Hdr[13] := Byte((ImgW Shr 8) And $FF);
 Hdr[14] := Byte(ImgH And $FF);
 Hdr[15] := Byte((ImgH Shr 8) And $FF);
 Hdr[16] := 24;                      { Pixel depth }
 Hdr[17] := $20;                     { Top-down, no alpha bits }
 BlockWrite(F, Hdr, 18);

 For Y := 0 To ImgH-1 Do Begin
  For X := 0 To ImgW-1 Do Begin
   V := Composite(X, Y);
   If V=255 Then V:=15;
   If V>15 Then V:=0;
   RowBuf[X*3]   := VGA_B[V];
   RowBuf[X*3+1] := VGA_G[V];
   RowBuf[X*3+2] := VGA_R[V];
  End;
  BlockWrite(F, RowBuf, ImgW*3);
 End;

 Close(F);
 SaveTGA24 := True;
End;

{ ============================================================
   PPM Save (Portable Pixmap, P6 binary RGB)
  ============================================================ }

Function SavePPM(Const FileName: String): Boolean;
Var
 F: File;
 RowBuf: Array[0..4095] of Byte;
 Header: String;
 SW, SH: String;
 X, Y: Integer;
 V: Byte;
Begin
 SavePPM := False;
 If (ImgW < 1) Or (ImgH < 1) Or (ImgW > 4096) Then Exit;

 Assign(F, FileName);
 {$I-} Rewrite(F, 1); {$I+}
 If IOResult <> 0 Then Exit;

 Str(ImgW, SW);
 Str(ImgH, SH);
 Header := 'P6'+#10+SW+' '+SH+#10+'255'+#10;
 BlockWrite(F, Header[1], Length(Header));

 For Y := 0 To ImgH-1 Do Begin
  For X := 0 To ImgW-1 Do Begin
   V := Composite(X, Y);
   If V=255 Then V:=15;
   If V>15 Then V:=0;
   RowBuf[X*3]   := VGA_R[V];
   RowBuf[X*3+1] := VGA_G[V];
   RowBuf[X*3+2] := VGA_B[V];
  End;
  BlockWrite(F, RowBuf, ImgW*3);
 End;

 Close(F);
 SavePPM := True;
End;

Function LoadBMP(Const FileName: String): Boolean;
Var
 F: File;
 FH: TBMPFileHeader;
 IH: TBMPInfoHeader;
 BytesRead: Word;
 RowSize, X, Y, SrcY, I, Best: Integer;
 RowBuf: Array[0..4095] of Byte;
 R, G, B: Byte;
 DR, DG, DB, Dist, BestDist: LongInt;
 BMPPal: Array[0..255] of TRGBQuad;
 PalRemap: Array[0..255] of Byte;
 PaletteEntries: Integer;
 V: Byte;
 BitPos: Integer;
 ByteVal: Byte;
Begin
 LoadBMP := False;
 Assign(F, FileName);
 {$I-} Reset(F, 1); {$I+}
 If IOResult<>0 Then Exit;
 BlockRead(F, FH, SizeOf(FH), BytesRead);
 If (BytesRead<>SizeOf(FH)) Or (FH.bfType<>BMP_SIGNATURE) Then Begin Close(F); Exit; End;
 BlockRead(F, IH, SizeOf(IH), BytesRead);
 If BytesRead<>SizeOf(IH) Then Begin Close(F); Exit; End;

 If (IH.biWidth<>ImgW) Or (Abs(IH.biHeight)<>ImgH) Then Begin
  For I:=0 To MAX_LAYERS-1 Do If Layers[I].Used Then FreeLayer(I);
  ImgW := IH.biWidth;
  ImgH := Abs(IH.biHeight);
  If ImgW>1024 Then ImgW:=1024;
  If ImgH>1024 Then ImgH:=1024;
  AllocLayer(0, 'Arriere-plan', False);
  LayerCount := 1;
  ActiveLayer := 0;
 End;

 RowSize := ((LongInt(IH.biWidth) * IH.biBitCount + 31) Div 32) * 4;

 If IH.biBitCount<=8 Then Begin
  If IH.biClrUsed>0 Then PaletteEntries := IH.biClrUsed
                    Else PaletteEntries := 1 Shl IH.biBitCount;
  BlockRead(F, BMPPal, PaletteEntries*4, BytesRead);
  For X:=0 To PaletteEntries-1 Do Begin
   Best := 0; BestDist := MaxLongInt;
   For I:=0 To 15 Do Begin
    DR := LongInt(BMPPal[X].Red) - VGA_R[I];
    DG := LongInt(BMPPal[X].Green) - VGA_G[I];
    DB := LongInt(BMPPal[X].Blue) - VGA_B[I];
    Dist := DR*DR + DG*DG + DB*DB;
    If Dist<BestDist Then Begin BestDist:=Dist; Best:=I; End;
   End;
   PalRemap[X] := Byte(Best);
  End;
  For X:=PaletteEntries To 255 Do PalRemap[X]:=0;
 End;

 Seek(F, FH.bfOffBits);

 For Y:=0 To ImgH-1 Do Begin
  If IH.biHeight<0 Then SrcY := Y Else SrcY := ImgH-1-Y;
  BlockRead(F, RowBuf, RowSize, BytesRead);
  For X:=0 To ImgW-1 Do Begin
   V := 0;
   Case IH.biBitCount Of
    1: Begin
     ByteVal := RowBuf[X Div 8];
     BitPos := 7 - (X Mod 8);
     V := PalRemap[(ByteVal Shr BitPos) And 1];
    End;
    4: Begin
     ByteVal := RowBuf[X Div 2];
     If (X And 1)=0 Then V := PalRemap[(ByteVal Shr 4) And 15]
                    Else V := PalRemap[ByteVal And 15];
    End;
    8: V := PalRemap[RowBuf[X]];
    24: Begin
     B := RowBuf[X*3]; G := RowBuf[X*3+1]; R := RowBuf[X*3+2];
     Best := 0; BestDist := MaxLongInt;
     For I:=0 To 15 Do Begin
      DR := LongInt(R) - VGA_R[I];
      DG := LongInt(G) - VGA_G[I];
      DB := LongInt(B) - VGA_B[I];
      Dist := DR*DR + DG*DG + DB*DB;
      If Dist<BestDist Then Begin BestDist:=Dist; Best:=I; End;
     End;
     V := Byte(Best);
    End;
   End;
   SetLayerPixel(ActiveLayer, X, SrcY, V);
  End;
 End;

 Close(F);
 CurrentFileName := FileName;
 ImageDPI:=72;
 If (IH.biXPelsPerMeter>=39) And (IH.biXPelsPerMeter<=377953) Then
  ImageDPI:=IH.biXPelsPerMeter*0.0254;
 ImageModified := False;
 LoadBMP := True;
End;

{ ============================================================
   Decodeur GIF (LZW complet, GIF87a/GIF89a, 1ere frame)
  ============================================================ }

Function LoadGIF(Const FileName: String): Boolean;
Var
 F: File;
 BytesRead: Word;
 Hdr: Packed Record
  Sig: Array[0..5] of Char;
  ScrW, ScrH: Word;
  Flags: Byte;
  BgColor: Byte;
  Aspect: Byte;
 End;
 GP: Array[0..255, 0..2] of Byte;
 LP: Array[0..255, 0..2] of Byte;
 PalSize, LocalPalSize: Integer;
 PalRemap: Array[0..255] of Byte;
 I, X, Best: Integer;
 DR, DG, DB, Dist, BestDist: LongInt;
 BlockType, ExtLabel, SubSize: Byte;
 ImgL, ImgT, ImgWid, ImgHei: Word;
 ImgFlags, LZWMin, B: Byte;
 HasLocalPal, Interlaced: Boolean;

 SubBuf: Array[0..255] of Byte;
 SubLen, SubPos: Integer;
 EOFData: Boolean;
 BitBuf: LongInt;
 BitCnt: Integer;
 ClearCode, EOICode: Integer;
 CodeSize, NextCode, PrevCode: Integer;
 PrefixTab: Array[0..4095] of Integer;
 SuffixTab: Array[0..4095] of Byte;
 Stack: Array[0..4095] of Byte;
 SP: Integer;
 OutX, OutY, ImgRow, InterlacePass: Integer;
 Code, IncomingCode, FirstChar: Integer;
 BrTmp: Word;
 Tmp16: Word;

 Function NextDataByte(Var Bv: Byte): Boolean;
 Var Br: Word; H: Byte;
 Begin
  NextDataByte := False;
  If EOFData Then Exit;
  If SubPos >= SubLen Then Begin
   BlockRead(F, H, 1, Br);
   If Br <> 1 Then Begin EOFData := True; Exit; End;
   If H = 0 Then Begin EOFData := True; Exit; End;
   SubLen := H;
   BlockRead(F, SubBuf, SubLen, Br);
   If Br <> Word(SubLen) Then Begin EOFData := True; Exit; End;
   SubPos := 0;
  End;
  Bv := SubBuf[SubPos];
  Inc(SubPos);
  NextDataByte := True;
 End;

 Function NextCodeF: Integer;
 Var Bv: Byte;
 Begin
  While BitCnt < CodeSize Do Begin
   If Not NextDataByte(Bv) Then Begin NextCodeF := -1; Exit; End;
   BitBuf := BitBuf Or (LongInt(Bv) Shl BitCnt);
   Inc(BitCnt, 8);
  End;
  NextCodeF := Integer(BitBuf And ((LongInt(1) Shl CodeSize) - 1));
  BitBuf := BitBuf Shr CodeSize;
  Dec(BitCnt, CodeSize);
 End;

 Procedure NextInterlaceRow;
 Begin
  Case InterlacePass Of
   1: Begin Inc(ImgRow, 8);
       If ImgRow >= ImgHei Then Begin InterlacePass := 2; ImgRow := 4; End; End;
   2: Begin Inc(ImgRow, 8);
       If ImgRow >= ImgHei Then Begin InterlacePass := 3; ImgRow := 2; End; End;
   3: Begin Inc(ImgRow, 4);
       If ImgRow >= ImgHei Then Begin InterlacePass := 4; ImgRow := 1; End; End;
   4: Inc(ImgRow, 2);
  End;
 End;

 Procedure EmitPixel(PixIdx: Byte);
 Var DstX, DstY: Integer;
 Begin
  DstX := ImgL + OutX;
  If Interlaced Then DstY := ImgT + ImgRow Else DstY := ImgT + OutY;
  If (DstX >= 0) And (DstX < ImgW) And (DstY >= 0) And (DstY < ImgH) Then
   SetLayerPixel(ActiveLayer, DstX, DstY, PalRemap[PixIdx]);
  Inc(OutX);
  If OutX >= ImgWid Then Begin
   OutX := 0;
   If Interlaced Then NextInterlaceRow Else Inc(OutY);
  End;
 End;

 Procedure BuildRemapFrom(Var PP: Array of Byte; N: Integer);
 Var II, BB, K: Integer; DDR, DDG, DDB, DD, BD: LongInt;
 Begin
  For K := 0 To N-1 Do Begin
   BB := 0; BD := MaxLongInt;
   For II := 0 To 15 Do Begin
    DDR := LongInt(PP[K*3])   - VGA_R[II];
    DDG := LongInt(PP[K*3+1]) - VGA_G[II];
    DDB := LongInt(PP[K*3+2]) - VGA_B[II];
    DD := DDR*DDR + DDG*DDG + DDB*DDB;
    If DD < BD Then Begin BD := DD; BB := II; End;
   End;
   PalRemap[K] := Byte(BB);
  End;
  For K := N To 255 Do PalRemap[K] := 0;
 End;

Begin
 LoadGIF := False;
 Assign(F, FileName);
 {$I-} Reset(F, 1); {$I+}
 If IOResult <> 0 Then Exit;
 BlockRead(F, Hdr, SizeOf(Hdr), BytesRead);
 If BytesRead <> SizeOf(Hdr) Then Begin Close(F); Exit; End;
 If (Hdr.Sig[0]<>'G') Or (Hdr.Sig[1]<>'I') Or (Hdr.Sig[2]<>'F') Then
  Begin Close(F); Exit; End;

 If (Hdr.ScrW <> ImgW) Or (Hdr.ScrH <> ImgH) Then Begin
  For I:=0 To MAX_LAYERS-1 Do If Layers[I].Used Then FreeLayer(I);
  ImgW := Hdr.ScrW; ImgH := Hdr.ScrH;
  If ImgW > 1024 Then ImgW := 1024;
  If ImgH > 1024 Then ImgH := 1024;
  AllocLayer(0, 'Arriere-plan', False);
  LayerCount := 1;
  ActiveLayer := 0;
 End Else Begin
  For X := 0 To ImgW-1 Do
   For I := 0 To ImgH-1 Do
    SetLayerPixel(ActiveLayer, X, I, 0);
 End;

 PalSize := 0;
 If (Hdr.Flags And $80) <> 0 Then Begin
  PalSize := 1 Shl ((Hdr.Flags And 7) + 1);
  BlockRead(F, GP, PalSize*3, BytesRead);
  If BytesRead <> Word(PalSize*3) Then Begin Close(F); Exit; End;
  BuildRemapFrom(GP[0,0], PalSize);
 End Else
  For I := 0 To 255 Do PalRemap[I] := Byte(I And 15);

 Repeat
  BlockRead(F, BlockType, 1, BrTmp);
  If BrTmp <> 1 Then Begin Close(F); Exit; End;
  If BlockType = $3B Then Break;
  If BlockType = $21 Then Begin
   BlockRead(F, ExtLabel, 1, BrTmp);
   Repeat
    BlockRead(F, SubSize, 1, BrTmp);
    If SubSize > 0 Then Seek(F, FilePos(F) + SubSize);
   Until SubSize = 0;
  End Else If BlockType = $2C Then Begin
   BlockRead(F, Tmp16, 2, BrTmp); ImgL := Tmp16;
   BlockRead(F, Tmp16, 2, BrTmp); ImgT := Tmp16;
   BlockRead(F, Tmp16, 2, BrTmp); ImgWid := Tmp16;
   BlockRead(F, Tmp16, 2, BrTmp); ImgHei := Tmp16;
   BlockRead(F, ImgFlags, 1, BrTmp);
   HasLocalPal := (ImgFlags And $80) <> 0;
   Interlaced  := (ImgFlags And $40) <> 0;
   If HasLocalPal Then Begin
    LocalPalSize := 1 Shl ((ImgFlags And 7) + 1);
    BlockRead(F, LP, LocalPalSize*3, BrTmp);
    BuildRemapFrom(LP[0,0], LocalPalSize);
   End;
   BlockRead(F, LZWMin, 1, BrTmp);

   ClearCode := 1 Shl LZWMin;
   EOICode := ClearCode + 1;
   CodeSize := LZWMin + 1;
   NextCode := EOICode + 1;
   PrevCode := -1;
   BitBuf := 0; BitCnt := 0;
   SubLen := 0; SubPos := 0; EOFData := False;
   For I := 0 To ClearCode - 1 Do Begin
    PrefixTab[I] := -1;
    SuffixTab[I] := Byte(I);
   End;
   SP := 0;
   OutX := 0; OutY := 0; ImgRow := 0; InterlacePass := 1;
   FirstChar := 0;

   Repeat
    Code := NextCodeF;
    If Code < 0 Then Break;
    If Code = EOICode Then Break;
    If Code = ClearCode Then Begin
     CodeSize := LZWMin + 1;
     NextCode := EOICode + 1;
     PrevCode := -1;
    End Else Begin
     IncomingCode := Code;
     If Code >= NextCode Then Begin
      If PrevCode < 0 Then Break;
      Stack[SP] := Byte(FirstChar); Inc(SP);
      Code := PrevCode;
     End;
     While Code >= ClearCode Do Begin
      Stack[SP] := SuffixTab[Code]; Inc(SP);
      Code := PrefixTab[Code];
      If Code < 0 Then Break;
     End;
     If Code >= 0 Then Begin
      Stack[SP] := SuffixTab[Code]; Inc(SP);
      FirstChar := SuffixTab[Code];
     End;
     While SP > 0 Do Begin
      Dec(SP);
      EmitPixel(Stack[SP]);
     End;
     If (PrevCode >= 0) And (NextCode < 4096) Then Begin
      PrefixTab[NextCode] := PrevCode;
      SuffixTab[NextCode] := Byte(FirstChar);
      Inc(NextCode);
      If (NextCode = (1 Shl CodeSize)) And (CodeSize < 12) Then Inc(CodeSize);
     End;
     PrevCode := IncomingCode;
    End;
   Until False;

   While Not EOFData Do
    If Not NextDataByte(B) Then EOFData := True;
   Break;
  End Else Break;
 Until False;

 Close(F);
 CurrentFileName := FileName;
 ImageModified := False;
 LoadGIF := True;
End;

{ ------------------------------------------------------------
   LoadJPEG : decodeur baseline (SOF0) Huffman + IDCT
  ------------------------------------------------------------ }

Function LoadJPEG(Const FileName: String): Boolean;
Type
 THTbl = Record
  MinC, MaxC: Array[1..16] of LongInt;
  ValPtr: Array[1..16] of Integer;
  Vals: Array[0..255] of Byte;
  Defined: Boolean;
 End;
Const
 ZZ: Array[0..63] of Byte = (
   0, 1, 8,16, 9, 2, 3,10, 17,24,32,25,18,11, 4, 5,
  12,19,26,33,40,48,41,34, 27,20,13, 6, 7,14,21,28,
  35,42,49,56,57,50,43,36, 29,22,15,23,30,37,44,51,
  58,59,52,45,38,31,39,46, 53,60,61,54,47,55,62,63);
 SQRT_HALF = 0.70710678118654752;
Var
 F: File;
 InBuf: Array[0..16383] of Byte;
 InLen, InPos: Integer;
 InEOF: Boolean;
 PendingMk: Integer;     { marker byte awaiting service (0 = none) }
 JW, JH, Prec, NComp: Integer;
 CID, CH, CV, CTq, CTd, CTa: Array[0..3] of Integer;
 MaxH, MaxV, MCUW, MCUH, NMCUx, NMCUy: Integer;
 QT: Array[0..3, 0..63] of LongInt;
 HDC, HAC: Array[0..3] of THTbl;
 RestartInt: Integer;
 RstCount: Integer;
 PrevDC: Array[0..3] of LongInt;
 BBuf: LongInt; BCnt: Integer;
 EntEOF: Boolean;
 CompPix: Array[0..2, 0..15, 0..15] of Integer;
 BlkDeq: Array[0..63] of LongInt;
 BlkOut: Array[0..63] of Integer;
 CosT: Array[0..7, 0..7] of Double;
 K, K2, K3: Integer;
 OK: Boolean;
 Got: Word;

 Function R1: Integer;
 Begin
  If InPos >= InLen Then Begin
   If InEOF Then Begin R1 := -1; Exit; End;
   BlockRead(F, InBuf, 16384, Got);
   InLen := Got; InPos := 0;
   If Got = 0 Then Begin InEOF := True; R1 := -1; Exit; End;
  End;
  R1 := InBuf[InPos]; Inc(InPos);
 End;

 Function R2: Integer;
 Var A, B: Integer;
 Begin
  A := R1; B := R1;
  R2 := (A Shl 8) Or (B And $FF);
 End;

 Function NextEntByte: Integer;
 Var B, B2: Integer;
 Begin
  If EntEOF Then Begin NextEntByte := -1; Exit; End;
  B := R1;
  If B < 0 Then Begin EntEOF := True; NextEntByte := -1; Exit; End;
  If B = $FF Then Begin
   B2 := R1;
   While B2 = $FF Do B2 := R1;     { fill bytes }
   If B2 = 0 Then NextEntByte := $FF
   Else Begin
    PendingMk := B2;
    EntEOF := True;
    NextEntByte := -1;
   End;
  End Else NextEntByte := B;
 End;

 Function GetBit: Integer;
 Var B: Integer;
 Begin
  If BCnt = 0 Then Begin
   B := NextEntByte;
   If B < 0 Then Begin GetBit := 0; Exit; End;
   BBuf := B; BCnt := 8;
  End;
  Dec(BCnt);
  GetBit := Integer((BBuf Shr BCnt) And 1);
 End;

 Function GetBits(N: Integer): LongInt;
 Var V: LongInt; I: Integer;
 Begin
  V := 0;
  For I := 0 To N-1 Do V := (V Shl 1) Or GetBit;
  GetBits := V;
 End;

 Function Extend(V: LongInt; N: Integer): LongInt;
 Var Vt: LongInt;
 Begin
  If N = 0 Then Begin Extend := 0; Exit; End;
  Vt := LongInt(1) Shl (N-1);
  If V < Vt Then Extend := V + ((LongInt(-1) Shl N) + 1)
  Else Extend := V;
 End;

 Function HuffDec(Var T: THTbl): Integer;
 Var I: Integer; Code: LongInt;
 Begin
  Code := GetBit;
  I := 1;
  While Code > T.MaxC[I] Do Begin
   Code := (Code Shl 1) Or GetBit;
   Inc(I);
   If I > 16 Then Begin HuffDec := -1; Exit; End;
  End;
  HuffDec := T.Vals[T.ValPtr[I] + Integer(Code - T.MinC[I])];
 End;

 Procedure BuildHuff(Var T: THTbl; Const Bits: Array of Byte; Const HV: Array of Byte; NV: Integer);
 Var I, J, P, SI: Integer; Code: LongInt;
     HSize: Array[0..256] of Integer;
     HCode: Array[0..256] of LongInt;
 Begin
  P := 0;
  For I := 1 To 16 Do
   For J := 1 To Bits[I-1] Do Begin HSize[P] := I; Inc(P); End;
  HSize[P] := 0;
  SI := P;
  Code := 0; J := HSize[0]; P := 0;
  While HSize[P] <> 0 Do Begin
   While (HSize[P] = J) And (HSize[P] <> 0) Do Begin
    HCode[P] := Code; Inc(Code); Inc(P);
   End;
   If HSize[P] = 0 Then Break;
   While HSize[P] <> J Do Begin Code := Code Shl 1; Inc(J); End;
  End;
  P := 0;
  For I := 1 To 16 Do Begin
   If Bits[I-1] = 0 Then Begin
    T.MaxC[I] := -1;
   End Else Begin
    T.ValPtr[I] := P;
    T.MinC[I]  := HCode[P];
    Inc(P, Bits[I-1]);
    T.MaxC[I]  := HCode[P-1];
   End;
  End;
  For I := 0 To NV-1 Do T.Vals[I] := HV[I];
  T.Defined := True;
 End;

 Procedure ResetEntropy;
 Var I: Integer;
 Begin
  BBuf := 0; BCnt := 0; EntEOF := False;
  For I := 0 To 3 Do PrevDC[I] := 0;
  RstCount := RestartInt;
 End;

 Procedure IDCT;
 Var X, Y, U, V: Integer; S, Cu, Cv: Double; G: Array[0..7,0..7] of Double;
 Begin
  For Y := 0 To 7 Do
   For U := 0 To 7 Do Begin
    S := 0;
    For V := 0 To 7 Do Begin
     If V = 0 Then Cv := SQRT_HALF Else Cv := 1.0;
     S := S + Cv * BlkDeq[V*8+U] * CosT[Y, V];
    End;
    G[Y, U] := S;
   End;
  For Y := 0 To 7 Do
   For X := 0 To 7 Do Begin
    S := 0;
    For U := 0 To 7 Do Begin
     If U = 0 Then Cu := SQRT_HALF Else Cu := 1.0;
     S := S + Cu * G[Y, U] * CosT[X, U];
    End;
    BlkOut[Y*8+X] := Round(S / 4.0) + 128;
   End;
 End;

 Function DecodeBlock(Ci: Integer): Boolean;
 Var I, S, R, RS, Cat: Integer; DCDiff, V: LongInt;
 Begin
  DecodeBlock := False;
  For I := 0 To 63 Do BlkDeq[I] := 0;
  Cat := HuffDec(HDC[CTd[Ci]]);
  If Cat < 0 Then Exit;
  If Cat > 0 Then DCDiff := Extend(GetBits(Cat), Cat) Else DCDiff := 0;
  PrevDC[Ci] := PrevDC[Ci] + DCDiff;
  BlkDeq[0] := PrevDC[Ci] * QT[CTq[Ci], 0];
  I := 1;
  While I < 64 Do Begin
   RS := HuffDec(HAC[CTa[Ci]]);
   If RS < 0 Then Exit;
   S := RS And 15; R := (RS Shr 4) And 15;
   If S = 0 Then Begin
    If R = 15 Then Inc(I, 16)         { ZRL }
    Else Break;                       { EOB }
   End Else Begin
    Inc(I, R);
    If I >= 64 Then Break;
    V := Extend(GetBits(S), S);
    BlkDeq[ZZ[I]] := V * QT[CTq[Ci], ZZ[I]];
    Inc(I);
   End;
  End;
  IDCT;
  DecodeBlock := True;
 End;

 Procedure YCbCr2RGB(Y, Cb, Cr: Integer; Var R, G, B: Integer);
 Var Cr2, Cb2: Integer;
 Begin
  Cr2 := Cr - 128; Cb2 := Cb - 128;
  R := Y + ((LongInt(91881) * Cr2 + 32768) Shr 16);
  G := Y - ((LongInt(22554) * Cb2 + LongInt(46802) * Cr2 + 32768) Shr 16);
  B := Y + ((LongInt(116130) * Cb2 + 32768) Shr 16);
  If R < 0 Then R := 0 Else If R > 255 Then R := 255;
  If G < 0 Then G := 0 Else If G > 255 Then G := 255;
  If B < 0 Then B := 0 Else If B > 255 Then B := 255;
 End;

 Function NearestVGA16(R, G, B: Integer): Byte;
 Var II, Best: Integer; D, BD, DR, DG, DB: LongInt;
 Begin
  Best := 0; BD := MaxLongInt;
  For II := 0 To 15 Do Begin
   DR := LongInt(R) - VGA_R[II];
   DG := LongInt(G) - VGA_G[II];
   DB := LongInt(B) - VGA_B[II];
   D := DR*DR + DG*DG + DB*DB;
   If D < BD Then Begin BD := D; Best := II; End;
  End;
  NearestVGA16 := Byte(Best);
 End;

 Function DecodeScan: Boolean;
 Var MX, MY, Ci, BlV, BlH, PX, PY, I, J: Integer;
     Gx, Gy, SX, SY: Integer;
     Yv, Cbv, Crv, Rv, Gv, Bv: Integer;
 Begin
  DecodeScan := False;
  ResetEntropy;
  For MY := 0 To NMCUy-1 Do
   For MX := 0 To NMCUx-1 Do Begin
    For Ci := 0 To NComp-1 Do
     For BlV := 0 To CV[Ci]-1 Do
      For BlH := 0 To CH[Ci]-1 Do Begin
       If Not DecodeBlock(Ci) Then Exit;
       For PY := 0 To 7 Do
        For PX := 0 To 7 Do
         CompPix[Ci, BlV*8+PY, BlH*8+PX] := BlkOut[PY*8+PX];
      End;
    { ecrire les pixels de cette MCU dans le calque }
    For PY := 0 To MCUH-1 Do Begin
     Gy := MY*MCUH + PY;
     If Gy >= JH Then Continue;
     For PX := 0 To MCUW-1 Do Begin
      Gx := MX*MCUW + PX;
      If Gx >= JW Then Continue;
      If NComp = 1 Then Begin
       SX := PX*CH[0] Div MaxH;
       SY := PY*CV[0] Div MaxV;
       Yv := CompPix[0, SY, SX];
       If Yv < 0 Then Yv := 0 Else If Yv > 255 Then Yv := 255;
       Rv := Yv; Gv := Yv; Bv := Yv;
      End Else Begin
       SX := PX*CH[0] Div MaxH; SY := PY*CV[0] Div MaxV;
       Yv := CompPix[0, SY, SX];
       SX := PX*CH[1] Div MaxH; SY := PY*CV[1] Div MaxV;
       Cbv := CompPix[1, SY, SX];
       SX := PX*CH[2] Div MaxH; SY := PY*CV[2] Div MaxV;
       Crv := CompPix[2, SY, SX];
       YCbCr2RGB(Yv, Cbv, Crv, Rv, Gv, Bv);
      End;
      If (Gx < ImgW) And (Gy < ImgH) Then
       SetLayerPixel(ActiveLayer, Gx, Gy, NearestVGA16(Rv, Gv, Bv));
     End;
    End;
    { restart marker ? }
    If RestartInt > 0 Then Begin
     Dec(RstCount);
     If RstCount = 0 Then Begin
      { aligner sur octet, consommer le marqueur RSTn }
      BCnt := 0; BBuf := 0;
      If PendingMk = 0 Then NextEntByte;   { force lecture de l'octet de marqueur }
      I := PendingMk; PendingMk := 0;
      If (I < $D0) Or (I > $D7) Then Begin
       { pas de RST trouve ; tolere }
      End;
      EntEOF := False;
      For J := 0 To 3 Do PrevDC[J] := 0;
      RstCount := RestartInt;
     End;
    End;
   End;
  DecodeScan := True;
 End;

 Function ParseDQT(Len: Integer): Boolean;
 Var Pq, Tq, I, B: Integer;
 Begin
  ParseDQT := False;
  Dec(Len, 2);
  While Len > 0 Do Begin
   B := R1; Dec(Len);
   If B < 0 Then Exit;
   Pq := (B Shr 4) And 15; Tq := B And 15;
   If (Tq > 3) Or (Pq > 1) Then Exit;
   For I := 0 To 63 Do Begin
    If Pq = 0 Then Begin
     B := R1; Dec(Len);
    End Else Begin
     B := R2; Dec(Len, 2);
    End;
    If B < 0 Then Exit;
    QT[Tq, ZZ[I]] := B;
   End;
  End;
  ParseDQT := True;
 End;

 Function ParseDHT(Len: Integer): Boolean;
 Var TcTh, Tc, Th, I, NV, B: Integer;
     Bits: Array[0..15] of Byte;
     Vals: Array[0..255] of Byte;
 Begin
  ParseDHT := False;
  Dec(Len, 2);
  While Len > 0 Do Begin
   B := R1; Dec(Len);
   If B < 0 Then Exit;
   TcTh := B; Tc := (TcTh Shr 4) And 15; Th := TcTh And 15;
   If (Tc > 1) Or (Th > 3) Then Exit;
   NV := 0;
   For I := 0 To 15 Do Begin
    B := R1; Dec(Len);
    If B < 0 Then Exit;
    Bits[I] := B; Inc(NV, B);
   End;
   If NV > 256 Then Exit;
   For I := 0 To NV-1 Do Begin
    B := R1; Dec(Len);
    If B < 0 Then Exit;
    Vals[I] := B;
   End;
   If Tc = 0 Then BuildHuff(HDC[Th], Bits, Vals, NV)
   Else            BuildHuff(HAC[Th], Bits, Vals, NV);
  End;
  ParseDHT := True;
 End;

 Function ParseSOF0(Len: Integer): Boolean;
 Var I, B, HV: Integer;
 Begin
  ParseSOF0 := False;
  Prec := R1;
  JH := R2; JW := R2;
  NComp := R1;
  If (Prec <> 8) Or (NComp < 1) Or (NComp > 3) Then Exit;
  If (JW <= 0) Or (JH <= 0) Then Exit;
  For I := 0 To NComp-1 Do Begin
   CID[I] := R1;
   HV := R1;
   CH[I] := (HV Shr 4) And 15;
   CV[I] := HV And 15;
   CTq[I] := R1;
   If (CH[I] < 1) Or (CH[I] > 4) Or (CV[I] < 1) Or (CV[I] > 4) Then Exit;
   If CTq[I] > 3 Then Exit;
  End;
  MaxH := CH[0]; MaxV := CV[0];
  For I := 1 To NComp-1 Do Begin
   If CH[I] > MaxH Then MaxH := CH[I];
   If CV[I] > MaxV Then MaxV := CV[I];
  End;
  MCUW := MaxH * 8; MCUH := MaxV * 8;
  NMCUx := (JW + MCUW - 1) Div MCUW;
  NMCUy := (JH + MCUH - 1) Div MCUH;
  ParseSOF0 := True;
 End;

 Function ParseSOS(Len: Integer): Boolean;
 Var Ns, I, J, CS, TT: Integer;
 Begin
  ParseSOS := False;
  Ns := R1;
  If Ns <> NComp Then Exit;
  For I := 0 To Ns-1 Do Begin
   CS := R1; TT := R1;
   For J := 0 To NComp-1 Do
    If CID[J] = CS Then Begin
     CTd[J] := (TT Shr 4) And 15;
     CTa[J] := TT And 15;
    End;
  End;
  R1; R1; R1;   { Ss, Se, Ah|Al }
  ParseSOS := True;
 End;

Begin
 LoadJPEG := False;
 InLen := 0; InPos := 0; InEOF := False; PendingMk := 0;
 RestartInt := 0;
 For K := 0 To 3 Do Begin
  HDC[K].Defined := False; HAC[K].Defined := False;
  For K2 := 0 To 63 Do QT[K, K2] := 1;
 End;

 { precompute cosines }
 For K := 0 To 7 Do
  For K2 := 0 To 7 Do
   CosT[K, K2] := Cos((2.0*K + 1.0) * K2 * PI / 16.0);

 Assign(F, FileName);
 {$I-} Reset(F, 1); {$I+}
 If IOResult <> 0 Then Exit;

 { signature SOI = FFD8 }
 K  := R1; K2 := R1;
 If (K <> $FF) Or (K2 <> $D8) Then Begin Close(F); Exit; End;

 OK := False;
 { boucle marqueurs jusqu'a SOS }
 Repeat
  K := R1;
  If K < 0 Then Begin Close(F); Exit; End;
  If K <> $FF Then Begin Close(F); Exit; End;
  While K = $FF Do K := R1;
  Case K Of
   $C0: Begin
         K2 := R2;
         If Not ParseSOF0(K2) Then Begin Close(F); Exit; End;
        End;
   $C4: Begin
         K2 := R2;
         If Not ParseDHT(K2) Then Begin Close(F); Exit; End;
        End;
   $DB: Begin
         K2 := R2;
         If Not ParseDQT(K2) Then Begin Close(F); Exit; End;
        End;
   $DD: Begin
         K2 := R2;
         RestartInt := R2;
        End;
   $DA: Begin
         K2 := R2;
         If Not ParseSOS(K2) Then Begin Close(F); Exit; End;
         OK := True;
        End;
   $D9: Begin Close(F); Exit; End;
   { SOF1..SOF15 sauf SOF4 = non-baseline non gere }
   $C1, $C2, $C3, $C5, $C6, $C7, $C9, $CA, $CB, $CD, $CE, $CF:
        Begin Close(F); Exit; End;
   Else Begin
    { tout autre marqueur avec longueur : on saute }
    K2 := R2;
    For K3 := 1 To K2-2 Do R1;
   End;
  End;
 Until OK;

 { redimensionner le calque si necessaire }
 If (JW <> ImgW) Or (JH <> ImgH) Then Begin
  For K := 0 To MAX_LAYERS-1 Do If Layers[K].Used Then FreeLayer(K);
  ImgW := JW; ImgH := JH;
  If ImgW > 1024 Then ImgW := 1024;
  If ImgH > 1024 Then ImgH := 1024;
  AllocLayer(0, 'Arriere-plan', False);
  LayerCount := 1;
  ActiveLayer := 0;
 End Else Begin
  For K := 0 To ImgW-1 Do
   For K2 := 0 To ImgH-1 Do
    SetLayerPixel(ActiveLayer, K, K2, 0);
 End;

 If Not DecodeScan Then Begin Close(F); Exit; End;

 Close(F);
 CurrentFileName := FileName;
 ImageModified := False;
 LoadJPEG := True;
End;

{ ------------------------------------------------------------
   LoadPNG : signature + chunks + DEFLATE + filtres
  ------------------------------------------------------------ }

Function LoadPNGImage(Const FileName:String;Animated:Boolean;
 Start,ResourceSize:LongInt):Boolean;
Type
 PByteArr = ^TByteArr;
 TByteArr = Array[0..0] of Byte;
 THuf = Record
  Counts: Array[0..15] of Integer;
  Symbols: Array[0..287] of Integer;
 End;
Const
 PngSig: Array[0..7] of Byte = ($89,$50,$4E,$47,$0D,$0A,$1A,$0A);
 LenBaseT: Array[0..28] of Integer =
   (3,4,5,6,7,8,9,10,11,13,15,17,19,23,27,31,
    35,43,51,59,67,83,99,115,131,163,195,227,258);
 LenExtT: Array[0..28] of Integer =
   (0,0,0,0,0,0,0,0,1,1,1,1,2,2,2,2,3,3,3,3,4,4,4,4,5,5,5,5,0);
 DistBaseT: Array[0..29] of LongInt =
   (1,2,3,4,5,7,9,13,17,25,33,49,65,97,129,193,257,385,513,769,
    1025,1537,2049,3073,4097,6145,8193,12289,16385,24577);
 DistExtT: Array[0..29] of Integer =
   (0,0,0,0,1,1,2,2,3,3,4,4,5,5,6,6,7,7,8,8,9,9,10,10,11,11,12,12,13,13);
 ClenOrd: Array[0..18] of Byte =
   (16,17,18,0,8,7,9,6,10,5,11,4,12,3,13,2,14,1,15);
Var
 F: File;
 FBuf: Array[0..16383] of Byte;
 FLen, FPos: Integer;
 FEOF: Boolean;
 Got: Word;
 Sig: Array[0..7] of Byte;
 PngW,PngH,CanvasW,CanvasH,FrameW,FrameH,FrameX,FrameY:LongInt;
 FW,FH,FX,FY,Sequence,Frames,Expected,FileBytes,DataStart:LongInt;
 HaveHeader,HaveControl,HaveIDAT,FrameData,DefaultFrame:Boolean;
 FirstDefault,CopyData,Valid:Boolean;
 AlphaTable:Array[0..255] Of Byte;
 Depth, ColorT, IntlcM: Integer;
 Channels, BPP: Integer;
 BytesPerScan: LongInt;
 PalR, PalG, PalB: Array[0..255] of Byte;
 PalCount: Integer;
 HasPal: Boolean;
 PalRemap: Array[0..255] of Byte;
 IDATTotal, IDATIdx: LongInt;
 IDATBuf: PByteArr;
 DecBuf: PByteArr;
 DecSize, DecWP: LongInt;
 BBuf: LongInt;
 BCnt: Integer;
 EndStream: Boolean;
 HLitTab, HDistTab: THuf;
 ChunkLen: LongInt;
 ChunkType: Array[0..3] of Char;
 K, K2: LongInt;
 OkSig: Boolean;
 FilePtr: LongInt;
 SeekOrigPos: LongInt;

 Function R1: Integer;
 Var Wanted:LongInt;
 Begin
  If FPos >= FLen Then Begin
   If FEOF Then Begin R1 := -1; Exit; End;
   Wanted:=FileBytes-FilePos(F);
   If Wanted<=0 Then Begin FEOF:=True;R1:=-1;Exit;End;
   If Wanted>16384 Then Wanted:=16384;
   {$I-}BlockRead(F,FBuf,Wanted,Got);{$I+}
   If IOResult<>0 Then Got:=0;
   FLen := Got; FPos := 0;
   If Got = 0 Then Begin FEOF := True; R1 := -1; Exit; End;
  End;
  R1 := FBuf[FPos]; Inc(FPos);
 End;

 Function R4: LongInt;
 Var A, B, C, D: Integer;
 Begin
  A := R1; B := R1; C := R1; D := R1;
  R4 := (LongInt(A And $FF) Shl 24)
     Or (LongInt(B And $FF) Shl 16)
     Or (LongInt(C And $FF) Shl 8)
     Or  LongInt(D And $FF);
 End;

 Function ReadChunkHdr: Boolean;
 Var I: Integer;
 Begin
  ChunkLen := R4;
  For I := 0 To 3 Do ChunkType[I] := Chr(R1 And $FF);
  DataStart:=FilePos(F)-(FLen-FPos);
  ReadChunkHdr:=Not FEOF And (ChunkLen>=0) And
   (ChunkLen<=FileBytes-DataStart-4);
 End;

 Function CT(A, B, C, D: Char): Boolean;
 Begin
  CT := (ChunkType[0]=A) And (ChunkType[1]=B)
    And (ChunkType[2]=C) And (ChunkType[3]=D);
 End;

 Procedure SkipChunkData;
 Var I: LongInt;
 Begin
  For I := 1 To ChunkLen Do R1;
  R4;   { CRC }
 End;

 Function NextRawByte: Integer;
 Begin
  If IDATIdx >= IDATTotal Then Begin NextRawByte := -1; Exit; End;
  NextRawByte := IDATBuf^[IDATIdx]; Inc(IDATIdx);
 End;

 Function GetBit: Integer;
 Var B: Integer;
 Begin
  If BCnt = 0 Then Begin
   B := NextRawByte;
   If B < 0 Then Begin EndStream := True; GetBit := 0; Exit; End;
   BBuf := B; BCnt := 8;
  End;
  GetBit := Integer(BBuf And 1);
  BBuf := BBuf Shr 1;
  Dec(BCnt);
 End;

 Function GetBits(N: Integer): LongInt;
 Var V: LongInt; I: Integer;
 Begin
  V := 0;
  For I := 0 To N-1 Do V := V Or (LongInt(GetBit) Shl I);
  GetBits := V;
 End;

 Procedure BuildHuf(Var H: THuf; Const Lens: Array of Integer; N: Integer);
 Var I, J: Integer; Offs: Array[0..16] of Integer;
 Begin
  For I := 0 To 15 Do H.Counts[I] := 0;
  For I := 0 To N-1 Do
   If (Lens[I] >= 0) And (Lens[I] <= 15) Then Inc(H.Counts[Lens[I]]);
  H.Counts[0] := 0;
  Offs[1] := 0;
  For I := 1 To 15 Do Offs[I+1] := Offs[I] + H.Counts[I];
  For I := 0 To N-1 Do
   If (Lens[I] > 0) And (Lens[I] <= 15) Then Begin
    H.Symbols[Offs[Lens[I]]] := I;
    Inc(Offs[Lens[I]]);
   End;
 End;

 Function DecSym(Var H: THuf): Integer;
 Var Code, First, Idx, Count, Len: Integer;
 Begin
  Code := 0; First := 0; Idx := 0;
  For Len := 1 To 15 Do Begin
   Code := (Code Shl 1) Or GetBit;
   Count := H.Counts[Len];
   If Code - Count < First Then Begin
    DecSym := H.Symbols[Idx + (Code - First)];
    Exit;
   End;
   Inc(Idx, Count);
   First := (First + Count) Shl 1;
  End;
  DecSym := -1;
 End;

 Procedure EmitDec(B: Byte);
 Begin
  If DecWP < DecSize Then DecBuf^[DecWP] := B;
  Inc(DecWP);
 End;

 Procedure BuildFixed;
 Var L: Array[0..287] of Integer; LD: Array[0..29] of Integer; I: Integer;
 Begin
  For I := 0   To 143 Do L[I] := 8;
  For I := 144 To 255 Do L[I] := 9;
  For I := 256 To 279 Do L[I] := 7;
  For I := 280 To 287 Do L[I] := 8;
  BuildHuf(HLitTab, L, 288);
  For I := 0 To 29 Do LD[I] := 5;
  BuildHuf(HDistTab, LD, 30);
 End;

 Function ReadDynamic: Boolean;
 Var HLit, HDistN, HCLen: Integer;
     CLens: Array[0..18] of Integer;
     HClenTab: THuf;
     LitDistLens: Array[0..319] of Integer;
     I, N, Sym, Rep, Prev: Integer;
 Begin
  ReadDynamic := False;
  HLit  := Integer(GetBits(5)) + 257;
  HDistN:= Integer(GetBits(5)) + 1;
  HCLen := Integer(GetBits(4)) + 4;
  For I := 0 To 18 Do CLens[I] := 0;
  For I := 0 To HCLen-1 Do CLens[ClenOrd[I]] := Integer(GetBits(3));
  BuildHuf(HClenTab, CLens, 19);
  N := 0;
  While N < HLit + HDistN Do Begin
   Sym := DecSym(HClenTab);
   If Sym < 0 Then Exit;
   If Sym < 16 Then Begin
    LitDistLens[N] := Sym; Inc(N);
   End Else If Sym = 16 Then Begin
    If N = 0 Then Exit;
    Prev := LitDistLens[N-1];
    Rep := Integer(GetBits(2)) + 3;
    While (Rep > 0) And (N < HLit + HDistN) Do Begin
     LitDistLens[N] := Prev; Inc(N); Dec(Rep);
    End;
   End Else If Sym = 17 Then Begin
    Rep := Integer(GetBits(3)) + 3;
    While (Rep > 0) And (N < HLit + HDistN) Do Begin
     LitDistLens[N] := 0; Inc(N); Dec(Rep);
    End;
   End Else If Sym = 18 Then Begin
    Rep := Integer(GetBits(7)) + 11;
    While (Rep > 0) And (N < HLit + HDistN) Do Begin
     LitDistLens[N] := 0; Inc(N); Dec(Rep);
    End;
   End Else Exit;
  End;
  BuildHuf(HLitTab, LitDistLens, HLit);
  { decales pour la table distance }
  For I := 0 To HDistN-1 Do LitDistLens[I] := LitDistLens[HLit + I];
  BuildHuf(HDistTab, LitDistLens, HDistN);
  ReadDynamic := True;
 End;

 Function DecodeData: Boolean;
 Var Sym, LIdx, DSym: Integer; L: LongInt; D: LongInt; I: LongInt;
 Begin
  DecodeData := False;
  Repeat
   Sym := DecSym(HLitTab);
   If Sym < 0 Then Exit;
   If Sym < 256 Then EmitDec(Byte(Sym))
   Else If Sym = 256 Then Begin DecodeData := True; Exit; End
   Else Begin
    LIdx := Sym - 257;
    If LIdx > 28 Then Exit;
    L := LenBaseT[LIdx] + GetBits(LenExtT[LIdx]);
    DSym := DecSym(HDistTab);
    If (DSym < 0) Or (DSym > 29) Then Exit;
    D := DistBaseT[DSym] + GetBits(DistExtT[DSym]);
    If D > DecWP Then Exit;
    For I := 1 To L Do
     If DecWP < DecSize Then Begin
      DecBuf^[DecWP] := DecBuf^[DecWP - D];
      Inc(DecWP);
     End Else Inc(DecWP);
   End;
  Until False;
 End;

 Function Inflate: Boolean;
 Var BFINAL, BTYPE: Integer; LEN, NLEN, I, B: LongInt;
 Begin
  Inflate := False;
  BBuf := 0; BCnt := 0; EndStream := False;
  { zlib header CMF, FLG }
  NextRawByte; NextRawByte;
  Repeat
   BFINAL := GetBit;
   BTYPE  := Integer(GetBits(2));
   Case BTYPE Of
    0: Begin
        BCnt := 0; BBuf := 0;
        LEN  := NextRawByte; LEN  := LEN  Or (LongInt(NextRawByte) Shl 8);
        NLEN := NextRawByte; NLEN := NLEN Or (LongInt(NextRawByte) Shl 8);
        For I := 1 To LEN Do Begin
         B := NextRawByte;
         If B < 0 Then Exit;
         EmitDec(Byte(B));
        End;
       End;
    1: Begin
        BuildFixed;
        If Not DecodeData Then Exit;
       End;
    2: Begin
        If Not ReadDynamic Then Exit;
        If Not DecodeData Then Exit;
       End;
    Else Exit;
   End;
  Until BFINAL = 1;
  Inflate := True;
 End;

 Function PaethPred(A, B, C: Integer): Integer;
 Var P, PA, PB, PC: Integer;
 Begin
  P := A + B - C;
  PA := P - A; If PA < 0 Then PA := -PA;
  PB := P - B; If PB < 0 Then PB := -PB;
  PC := P - C; If PC < 0 Then PC := -PC;
  If (PA <= PB) And (PA <= PC) Then PaethPred := A
  Else If PB <= PC Then PaethPred := B
  Else PaethPred := C;
 End;

 Procedure UnfilterAll;
 Var Y, X: LongInt; FT: Integer; RowOff, PrevOff: LongInt;
     A, B, C, Recon: Integer;
 Begin
  For Y := 0 To PngH-1 Do Begin
   RowOff := Y * (BytesPerScan + 1);
   If RowOff >= DecSize Then Break;
   FT := DecBuf^[RowOff];
   If Y = 0 Then PrevOff := -1 Else PrevOff := (Y-1) * (BytesPerScan + 1) + 1;
   For X := 0 To BytesPerScan-1 Do Begin
    If X >= BPP Then A := DecBuf^[RowOff + 1 + X - BPP] Else A := 0;
    If PrevOff >= 0 Then B := DecBuf^[PrevOff + X] Else B := 0;
    If (PrevOff >= 0) And (X >= BPP) Then C := DecBuf^[PrevOff + X - BPP] Else C := 0;
    Case FT Of
     0: Recon := DecBuf^[RowOff + 1 + X];
     1: Recon := (DecBuf^[RowOff + 1 + X] + A) And $FF;
     2: Recon := (DecBuf^[RowOff + 1 + X] + B) And $FF;
     3: Recon := (DecBuf^[RowOff + 1 + X] + ((A + B) Div 2)) And $FF;
     4: Recon := (DecBuf^[RowOff + 1 + X] + PaethPred(A, B, C)) And $FF;
     Else Recon := DecBuf^[RowOff + 1 + X];
    End;
    DecBuf^[RowOff + 1 + X] := Byte(Recon);
   End;
  End;
 End;

 Function GetSample(RowOff: LongInt; X: LongInt): Integer;
 Var ByteOff, BitOff, V: LongInt;
 Begin
  GetSample := 0;
  Case Depth Of
   1: Begin
       ByteOff := X Shr 3; BitOff := 7 - (X And 7);
       V := DecBuf^[RowOff + 1 + ByteOff];
       GetSample := Integer((V Shr BitOff) And 1);
      End;
   2: Begin
       ByteOff := X Shr 2; BitOff := 6 - 2*(X And 3);
       V := DecBuf^[RowOff + 1 + ByteOff];
       GetSample := Integer((V Shr BitOff) And 3);
      End;
   4: Begin
       ByteOff := X Shr 1; BitOff := 4 - 4*(X And 1);
       V := DecBuf^[RowOff + 1 + ByteOff];
       GetSample := Integer((V Shr BitOff) And 15);
      End;
   8: GetSample := DecBuf^[RowOff + 1 + X];
   16: GetSample := DecBuf^[RowOff + 1 + X*2];     { MSB }
  End;
 End;

 Function NearestVGA(R, G, B: Integer): Byte;
 Var II, Best: Integer; D, BD, DR, DG, DB: LongInt;
 Begin
  Best := 0; BD := MaxLongInt;
  For II := 0 To 15 Do Begin
   DR := LongInt(R) - VGA_R[II];
   DG := LongInt(G) - VGA_G[II];
   DB := LongInt(B) - VGA_B[II];
   D := DR*DR + DG*DG + DB*DB;
   If D < BD Then Begin BD := D; Best := II; End;
  End;
  NearestVGA := Byte(Best);
 End;

 Procedure EmitPixels;
 Var Y, X: LongInt; RowOff: LongInt;
     R, G, B, Idx, Sv: Integer;
     Alpha:Integer;ByteOff:LongInt;
     PixIdx: Byte;
 Begin
  For Y := 0 To PngH-1 Do Begin
   If Y+FrameY>=ImgH Then Break;
   RowOff := Y * (BytesPerScan + 1);
   If RowOff >= DecSize Then Break;
   For X := 0 To PngW-1 Do Begin
    If X+FrameX>=ImgW Then Break;
    Alpha:=255;
    Case ColorT Of
     0: Begin
         Sv := GetSample(RowOff, X);
         Case Depth Of
          1: Sv := Sv * 255;
          2: Sv := Sv * 85;
          4: Sv := Sv * 17;
         End;
         R := Sv; G := Sv; B := Sv;
         PixIdx := NearestVGA(R, G, B);
        End;
     2: Begin
         If Depth = 8 Then Begin
          ByteOff := RowOff + 1 + X*3;
          R := DecBuf^[ByteOff];
          G := DecBuf^[ByteOff+1];
          B := DecBuf^[ByteOff+2];
         End Else Begin   { 16-bit }
          ByteOff := RowOff + 1 + X*6;
          R := DecBuf^[ByteOff];
          G := DecBuf^[ByteOff+2];
          B := DecBuf^[ByteOff+4];
         End;
         PixIdx := NearestVGA(R, G, B);
        End;
     3: Begin
         Idx := GetSample(RowOff, X);
         If Idx >= PalCount Then Idx := 0;
         PixIdx := PalRemap[Idx];
         If (Animated Or (Start>0)) And (Idx<PalCount) Then Begin
          Alpha:=AlphaTable[Idx];R:=PalR[Idx];G:=PalG[Idx];B:=PalB[Idx];
         End;
        End;
     4: Begin
         If Depth = 8 Then Begin
          ByteOff := RowOff + 1 + X*2;
          Sv := DecBuf^[ByteOff];Alpha:=DecBuf^[ByteOff+1];
         End Else Begin
          ByteOff := RowOff + 1 + X*4;
          Sv := DecBuf^[ByteOff];Alpha:=DecBuf^[ByteOff+2];
         End;
         R := Sv; G := Sv; B := Sv;
         PixIdx := NearestVGA(R, G, B);
        End;
     6: Begin
         If Depth = 8 Then Begin
          ByteOff := RowOff + 1 + X*4;
          R := DecBuf^[ByteOff];
          G := DecBuf^[ByteOff+1];
          B := DecBuf^[ByteOff+2];Alpha:=DecBuf^[ByteOff+3];
         End Else Begin
          ByteOff := RowOff + 1 + X*8;
          R := DecBuf^[ByteOff];
          G := DecBuf^[ByteOff+2];
          B := DecBuf^[ByteOff+4];Alpha:=DecBuf^[ByteOff+6];
         End;
         PixIdx := NearestVGA(R, G, B);
        End;
     Else PixIdx := 0;
    End;
    If (Animated Or (Start>0)) And (Alpha<255) Then
     PixIdx:=NearestVGA((LongInt(R)*Alpha+255*(255-LongInt(Alpha))) Div 255,
      (LongInt(G)*Alpha+255*(255-LongInt(Alpha))) Div 255,
      (LongInt(B)*Alpha+255*(255-LongInt(Alpha))) Div 255);
    SetLayerPixel(ActiveLayer,X+FrameX,Y+FrameY,PixIdx);
   End;
  End;
 End;

 Procedure BuildPalRemap;
 Var K3: Integer; DR, DG, DB, D, BD: LongInt; Best, II: Integer;
 Begin
  For K3 := 0 To PalCount-1 Do Begin
   Best := 0; BD := MaxLongInt;
   For II := 0 To 15 Do Begin
    DR := LongInt(PalR[K3]) - VGA_R[II];
    DG := LongInt(PalG[K3]) - VGA_G[II];
    DB := LongInt(PalB[K3]) - VGA_B[II];
    D := DR*DR + DG*DG + DB*DB;
    If D < BD Then Begin BD := D; Best := II; End;
   End;
   PalRemap[K3] := Byte(Best);
  End;
  For K3 := PalCount To 255 Do PalRemap[K3] := 0;
 End;

Begin
 LoadPNGImage := False;
 IDATBuf := Nil; DecBuf := Nil;
 FLen := 0; FPos := 0; FEOF := False;
 IDATTotal:=0;PalCount:=0;HasPal:=False;
 HaveHeader:=False;HaveControl:=False;HaveIDAT:=False;FrameData:=False;
 DefaultFrame:=False;FirstDefault:=False;Frames:=0;Expected:=0;Sequence:=0;
 FrameX:=0;FrameY:=0;FrameW:=0;FrameH:=0;
 FillChar(AlphaTable,SizeOf(AlphaTable),255);

 Assign(F, FileName);
 {$I-} Reset(F, 1); {$I+}
 If IOResult <> 0 Then Exit;

 {$I-}FileBytes:=FileSize(F);{$I+}
 If IOResult<>0 Then Begin Close(F);Exit;End;
 If Start>0 Then Begin
  If (Start>FileBytes) Or (ResourceSize>FileBytes-Start) Then
   Begin Close(F);Exit;End;
  FileBytes:=Start+ResourceSize;
  {$I-}Seek(F,Start);{$I+}
  If IOResult<>0 Then Begin Close(F);Exit;End;
 End;
 { lire signature }
 For K := 0 To 7 Do Sig[K] := R1 And $FF;
 OkSig := True;
 For K := 0 To 7 Do If Sig[K] <> PngSig[K] Then OkSig := False;
 If Not OkSig Then Begin Close(F); Exit; End;

 { Pass 1 : parser IHDR/PLTE, accumuler taille IDAT }
 SeekOrigPos := FilePos(F) - (FLen - FPos);
 Repeat
  If Not ReadChunkHdr Then Begin Close(F); Exit; End;
  If CT('I','H','D','R') Then Begin
   If HaveHeader Or (ChunkLen<>13) Then Begin Close(F);Exit;End;
   HaveHeader:=True;
   PngW := R4; PngH := R4;
   Depth := R1; ColorT := R1;
   R1; { compression method, doit etre 0 }
   R1; { filter method, doit etre 0 }
   IntlcM := R1;
   For K := 14 To ChunkLen Do R1;
   R4; { CRC }
   If (PngW<1) Or (PngH<1) Or (PngW>4096) Or (PngH>4096) Then Begin
    Close(F);Exit;
   End;
   CanvasW:=PngW;CanvasH:=PngH;
   If IntlcM <> 0 Then Begin Close(F); Exit; End;     { Adam7 non gere }
  End Else If CT('P','L','T','E') Then Begin
   PalCount := Integer(ChunkLen Div 3);
   If PalCount > 256 Then PalCount := 256;
   For K := 0 To PalCount-1 Do Begin
    PalR[K] := R1; PalG[K] := R1; PalB[K] := R1;
   End;
   For K := LongInt(PalCount)*3 To ChunkLen-1 Do R1;
   R4;
   HasPal := True;
  End Else If (Animated Or (Start>0)) And CT('t','R','N','S') And (ColorT=3) Then Begin
   If ChunkLen>256 Then Begin Close(F);Exit;End;
   For K:=0 To ChunkLen-1 Do AlphaTable[K]:=R1;
   R4;
  End Else If Animated And CT('a','c','T','L') Then Begin
   If Not HaveHeader Or HaveControl Or HaveIDAT Or (ChunkLen<>8) Then
    Begin Close(F);Exit;End;
   Expected:=R4;R4;R4;
   If (Expected<1) Or (Expected>10000) Then Begin Close(F);Exit;End;
   HaveControl:=True;
  End Else If Animated And CT('f','c','T','L') Then Begin
   If Not HaveControl Or (ChunkLen<>26) Or
    ((Frames>0) And Not FrameData) Then Begin Close(F);Exit;End;
   If R4<>Sequence Then Begin Close(F);Exit;End;
   Inc(Sequence);FW:=R4;FH:=R4;FX:=R4;FY:=R4;
   R4;K:=R1;K2:=R1;R4;
   If (FW<1) Or (FH<1) Or (FW>CanvasW) Or (FH>CanvasH) Or
    (FX<0) Or (FY<0) Or (FX>CanvasW-FW) Or (FY>CanvasH-FH) Or
    (K>2) Or (K2>1) Then Begin Close(F);Exit;End;
   Inc(Frames);DefaultFrame:=Not HaveIDAT;FrameData:=False;
   If (Frames>Expected) Or (DefaultFrame And
    ((Frames<>1) Or (FW<>CanvasW) Or (FH<>CanvasH))) Then Begin
    Close(F);Exit;
   End;
   If Frames=1 Then Begin
    FirstDefault:=DefaultFrame;FrameW:=FW;FrameH:=FH;
    FrameX:=FX;FrameY:=FY;
   End;
  End Else If Animated And CT('f','d','A','T') Then Begin
   If Not HaveControl Or Not HaveIDAT Or DefaultFrame Or
    (Frames=0) Or (ChunkLen<4) Then Begin Close(F);Exit;End;
   If R4<>Sequence Then Begin Close(F);Exit;End;
   Inc(Sequence);Dec(ChunkLen,4);
   If ChunkLen>0 Then FrameData:=True;
   If Frames=1 Then Begin
    If ChunkLen>16777216-IDATTotal Then Begin Close(F);Exit;End;
    Inc(IDATTotal,ChunkLen);
   End;
   SkipChunkData;
  End Else If CT('I','D','A','T') Then Begin
   If Not HaveHeader Or (Animated And (Frames>0) And Not DefaultFrame)
    Then Begin Close(F);Exit;End;
   HaveIDAT:=True;
   If DefaultFrame And (ChunkLen>0) Then FrameData:=True;
   If Not Animated Or DefaultFrame Then Begin
    If ChunkLen>16777216-IDATTotal Then Begin Close(F);Exit;End;
    Inc(IDATTotal,ChunkLen);
   End;
   SkipChunkData;
  End Else If CT('I','E','N','D') Then Begin
   SkipChunkData;
   Break;
  End Else SkipChunkData;
 Until False;

 If Not HaveHeader Or Not HaveIDAT Then Begin Close(F);Exit;End;
 If Animated Then Begin
  If Not HaveControl Or (Frames<>Expected) Or Not FrameData Then Begin
   Close(F);Exit;
  End;
  PngW:=FrameW;PngH:=FrameH;
 End;
 { valider color type / depth }
 Case ColorT Of
  0: Channels := 1;
  2: Channels := 3;
  3: Channels := 1;
  4: Channels := 2;
  6: Channels := 4;
  Else Begin Close(F); Exit; End;
 End;
 Case Depth Of
  1, 2, 4: If (ColorT <> 0) And (ColorT <> 3) Then Begin Close(F); Exit; End;
  8, 16  : ;
  Else Begin Close(F); Exit; End;
 End;
 If (ColorT = 3) And (Depth = 16) Then Begin Close(F); Exit; End;

 BPP := (Channels * Depth + 7) Div 8;
 BytesPerScan := (PngW * Channels * Depth + 7) Div 8;
 DecSize := PngH * (BytesPerScan + 1);
 If IDATTotal <= 0 Then Begin Close(F); Exit; End;
 If DecSize > 16777216 Then Begin Close(F); Exit; End;     { > 16 MB : refus }
 If IDATTotal > 16777216 Then Begin Close(F); Exit; End;

 IDATBuf:=PByteArr(RotationAllocate(IDATTotal));
 DecBuf:=PByteArr(RotationAllocate(DecSize));
 If (IDATBuf = Nil) Or (DecBuf = Nil) Then Begin
  If IDATBuf <> Nil Then FreeMem(IDATBuf, IDATTotal);
  If DecBuf  <> Nil Then FreeMem(DecBuf, DecSize);
  Close(F); Exit;
 End;

 { Pass 2 : relire le fichier pour copier les IDAT }
 Close(F);
 Assign(F, FileName);
 {$I-} Reset(F, 1); {$I+}
 If IOResult <> 0 Then Begin FreeMem(IDATBuf, IDATTotal); FreeMem(DecBuf, DecSize); Exit; End;
 {$I-}Seek(F,Start);{$I+}
 If IOResult<>0 Then Begin
  Close(F);FreeMem(IDATBuf,IDATTotal);FreeMem(DecBuf,DecSize);Exit;
 End;
 FLen := 0; FPos := 0; FEOF := False;
 For K := 0 To 7 Do R1;     { signature }

 IDATIdx:=0;Frames:=0;
 Repeat
  If Not ReadChunkHdr Then Break;
  If Animated And CT('f','c','T','L') Then Inc(Frames);
  CopyData:=CT('I','D','A','T') And (Not Animated Or FirstDefault);
  If Animated And Not FirstDefault And (Frames=1) And
   CT('f','d','A','T') And (ChunkLen>=4) Then Begin
   R4;Dec(ChunkLen,4);CopyData:=True;
  End;
  If CopyData Then Begin
   For K := 1 To ChunkLen Do Begin
    K2 := R1;
    If (IDATIdx < IDATTotal) And (K2 >= 0) Then Begin
     IDATBuf^[IDATIdx] := Byte(K2); Inc(IDATIdx);
    End;
   End;
   R4;     { CRC }
  End Else If CT('I','E','N','D') Then Begin
   SkipChunkData; Break;
  End Else SkipChunkData;
 Until False;
 Close(F);

 Valid:=IDATIdx=IDATTotal;
 IDATIdx:=0;DecWP:=0;
 If Valid Then Valid:=Inflate And (DecWP=DecSize);
 If Not Valid Then Begin
  FreeMem(IDATBuf,IDATTotal);FreeMem(DecBuf,DecSize);Exit;
 End;
 UnfilterAll;

 If ColorT = 3 Then Begin
  If Not HasPal Then PalCount := 0;
  BuildPalRemap;
 End;

 If Animated Or (Start>0) Then Begin
  ClearUndoHistory;
  For K:=0 To MAX_LAYERS-1 Do FreeLayer(K);
  ImgW:=CanvasW;ImgH:=CanvasH;
  AllocLayer(0,'Arriere-plan',False);
  LayerCount:=1;ActiveLayer:=0;SelectionActive:=False;ZoomLevel:=100;
 End Else If (PngW<>ImgW) Or (PngH<>ImgH) Then Begin
  For K:=0 To MAX_LAYERS-1 Do If Layers[K].Used Then FreeLayer(K);
  ImgW:=Min(1024,PngW);ImgH:=Min(1024,PngH);
  AllocLayer(0,'Arriere-plan',False);LayerCount:=1;ActiveLayer:=0;
 End;
 EmitPixels;

 FreeMem(IDATBuf, IDATTotal);
 FreeMem(DecBuf, DecSize);

 CurrentFileName := FileName;
 ImageModified := False;
 LoadPNGImage := True;
End;

Function LoadPNG(Const FileName:String):Boolean;
Begin LoadPNG:=LoadPNGImage(FileName,False,0,0);End;

Function LoadAPNG(Const FileName:String):Boolean;
Begin LoadAPNG:=LoadPNGImage(FileName,True,0,0);End;

{ ------------------------------------------------------------
   LoadPCX : PCX ZSoft, RLE par plan
  ------------------------------------------------------------ }

Function LoadPCX(Const FileName: String): Boolean;
Type
 TPCXHdr = Packed Record
  Manuf, Ver, Enc, BPP: Byte;
  Xmin, Ymin, Xmax, Ymax: Word;
  HDpi, VDpi: Word;
  EgaPal: Array[0..47] of Byte;
  Reserved: Byte;
  NPlanes: Byte;
  BytesPerLine: Word;
  PalInfo: Word;
  HScrSize, VScrSize: Word;
  Filler: Array[0..53] of Byte;
 End;
Var
 F: File;
 H: TPCXHdr;
 Got: Word;
 FBuf: Array[0..16383] of Byte;
 FLen, FPos: Integer;
 FEOFf: Boolean;
 PcxW, PcxH: LongInt;
 ScanBytes: LongInt;
 Scan: Array[0..16383] of Byte;
 PalR, PalG, PalB: Array[0..255] of Byte;
 PalRemap: Array[0..255] of Byte;
 PalCount: Integer;
 HasPal8: Boolean;
 K, K2: LongInt;
 FSize: LongInt;
 TailByte: Byte;
 TailBuf: Array[0..768] of Byte;
 X, Y, I, II, Best: LongInt;
 R, G, B: Integer;
 BitIdx, ByteOff: LongInt;
 Plane, Bit: Integer;
 Idx: Integer;
 DR, DG, DB, Dist, BD: LongInt;
 BR: Word;

 Function R1: Integer;
 Begin
  If FPos >= FLen Then Begin
   If FEOFf Then Begin R1 := -1; Exit; End;
   BlockRead(F, FBuf, 16384, Got);
   FLen := Got; FPos := 0;
   If Got = 0 Then Begin FEOFf := True; R1 := -1; Exit; End;
  End;
  R1 := FBuf[FPos]; Inc(FPos);
 End;

 Function ReadScanline: Boolean;
 Var Cnt, Val, J: Integer; P: LongInt;
 Begin
  ReadScanline := False;
  P := 0;
  While P < ScanBytes Do Begin
   Val := R1;
   If Val < 0 Then Exit;
   If (Val And $C0) = $C0 Then Begin
    Cnt := Val And $3F;
    Val := R1;
    If Val < 0 Then Exit;
    For J := 1 To Cnt Do Begin
     If P < ScanBytes Then Scan[P] := Byte(Val);
     Inc(P);
    End;
   End Else Begin
    Scan[P] := Byte(Val); Inc(P);
   End;
  End;
  ReadScanline := True;
 End;

 Function NearestVGA(Rv, Gv, Bv: Integer): Byte;
 Var Jj, Bb: Integer; D, BBd, Dd1, Dd2, Dd3: LongInt;
 Begin
  Bb := 0; BBd := MaxLongInt;
  For Jj := 0 To 15 Do Begin
   Dd1 := LongInt(Rv) - VGA_R[Jj];
   Dd2 := LongInt(Gv) - VGA_G[Jj];
   Dd3 := LongInt(Bv) - VGA_B[Jj];
   D := Dd1*Dd1 + Dd2*Dd2 + Dd3*Dd3;
   If D < BBd Then Begin BBd := D; Bb := Jj; End;
  End;
  NearestVGA := Byte(Bb);
 End;

Begin
 LoadPCX := False;
 FLen := 0; FPos := 0; FEOFf := False;
 Assign(F, FileName);
 {$I-} Reset(F, 1); {$I+}
 If IOResult <> 0 Then Exit;

 BlockRead(F, H, SizeOf(H), Got);
 If Got <> SizeOf(H) Then Begin Close(F); Exit; End;
 If H.Manuf <> $0A Then Begin Close(F); Exit; End;
 If H.Enc <> 1 Then Begin Close(F); Exit; End;
 If (H.BPP <> 1) And (H.BPP <> 2) And (H.BPP <> 4) And (H.BPP <> 8) Then Begin Close(F); Exit; End;
 If (H.NPlanes < 1) Or (H.NPlanes > 4) Then Begin Close(F); Exit; End;

 PcxW := LongInt(H.Xmax) - H.Xmin + 1;
 PcxH := LongInt(H.Ymax) - H.Ymin + 1;
 If (PcxW <= 0) Or (PcxH <= 0) Then Begin Close(F); Exit; End;
 If (PcxW > 1024) Or (PcxH > 1024) Then Begin Close(F); Exit; End;

 ScanBytes := LongInt(H.BytesPerLine) * H.NPlanes;
 If ScanBytes <= 0 Then Begin Close(F); Exit; End;
 If ScanBytes > 16384 Then Begin Close(F); Exit; End;

 { palette : pour 8bpp 1 plan, regarder la queue du fichier }
 HasPal8 := False; PalCount := 0;
 If (H.BPP = 8) And (H.NPlanes = 1) Then Begin
  FSize := FileSize(F);
  If FSize >= 769 Then Begin
   Seek(F, FSize - 769);
   FLen := 0; FPos := 0; FEOFf := False;
   BlockRead(F, TailBuf, 769, BR);
   If (BR = 769) And (TailBuf[0] = $0C) Then Begin
    HasPal8 := True; PalCount := 256;
    For K := 0 To 255 Do Begin
     PalR[K] := TailBuf[1 + K*3];
     PalG[K] := TailBuf[1 + K*3 + 1];
     PalB[K] := TailBuf[1 + K*3 + 2];
    End;
   End;
  End;
  { revenir apres l'en-tete }
  Seek(F, 128);
  FLen := 0; FPos := 0; FEOFf := False;
 End;

 { palette EGA 16 couleurs depuis en-tete (pour 1bpp x 1..4 planes, ou 4bpp 1 plane) }
 If (Not HasPal8) Then Begin
  PalCount := 16;
  For K := 0 To 15 Do Begin
   PalR[K] := H.EgaPal[K*3];
   PalG[K] := H.EgaPal[K*3 + 1];
   PalB[K] := H.EgaPal[K*3 + 2];
  End;
  { cas monochrome (1 plan, 1 bpp) : noir/blanc force }
  If (H.NPlanes = 1) And (H.BPP = 1) Then Begin
   PalR[0]:=0; PalG[0]:=0; PalB[0]:=0;
   PalR[1]:=255; PalG[1]:=255; PalB[1]:=255;
  End;
 End;

 { construire PalRemap (sauf pour mode 24-bit) }
 If Not ((H.NPlanes = 3) And (H.BPP = 8)) Then Begin
  For I := 0 To PalCount-1 Do Begin
   Best := 0; BD := MaxLongInt;
   For II := 0 To 15 Do Begin
    DR := LongInt(PalR[I]) - VGA_R[II];
    DG := LongInt(PalG[I]) - VGA_G[II];
    DB := LongInt(PalB[I]) - VGA_B[II];
    Dist := DR*DR + DG*DG + DB*DB;
    If Dist < BD Then Begin BD := Dist; Best := II; End;
   End;
   PalRemap[I] := Byte(Best);
  End;
  For I := PalCount To 255 Do PalRemap[I] := 0;
 End;

 { redimensionner le calque }
 If (PcxW <> ImgW) Or (PcxH <> ImgH) Then Begin
  For K := 0 To MAX_LAYERS-1 Do If Layers[K].Used Then FreeLayer(K);
  ImgW := PcxW; ImgH := PcxH;
  AllocLayer(0, 'Arriere-plan', False);
  LayerCount := 1;
  ActiveLayer := 0;
 End Else Begin
  For K := 0 To ImgW-1 Do
   For K2 := 0 To ImgH-1 Do
    SetLayerPixel(ActiveLayer, K, K2, 0);
 End;

 { decodage RLE ligne par ligne }
 For Y := 0 To PcxH-1 Do Begin
  If Not ReadScanline Then Begin Close(F); Exit; End;
  If Y >= ImgH Then Continue;
  For X := 0 To PcxW-1 Do Begin
   If X >= ImgW Then Break;
   If (H.NPlanes = 1) And (H.BPP = 8) Then Begin
    Idx := Scan[X];
    SetLayerPixel(ActiveLayer, X, Y, PalRemap[Idx]);
   End
   Else If (H.NPlanes = 3) And (H.BPP = 8) Then Begin
    R := Scan[X];
    G := Scan[H.BytesPerLine + X];
    B := Scan[2*H.BytesPerLine + X];
    SetLayerPixel(ActiveLayer, X, Y, NearestVGA(R, G, B));
   End
   Else If (H.NPlanes = 1) And (H.BPP = 1) Then Begin
    ByteOff := X Shr 3; BitIdx := 7 - (X And 7);
    Idx := (Scan[ByteOff] Shr BitIdx) And 1;
    SetLayerPixel(ActiveLayer, X, Y, PalRemap[Idx]);
   End
   Else If (H.NPlanes = 1) And (H.BPP = 4) Then Begin
    ByteOff := X Shr 1;
    If (X And 1) = 0 Then Idx := (Scan[ByteOff] Shr 4) And 15
    Else                  Idx := Scan[ByteOff] And 15;
    SetLayerPixel(ActiveLayer, X, Y, PalRemap[Idx]);
   End
   Else If (H.NPlanes = 1) And (H.BPP = 2) Then Begin
    ByteOff := X Shr 2;
    Bit := 6 - 2*(X And 3);
    Idx := (Scan[ByteOff] Shr Bit) And 3;
    SetLayerPixel(ActiveLayer, X, Y, PalRemap[Idx]);
   End
   Else If (H.BPP = 1) And (H.NPlanes >= 2) And (H.NPlanes <= 4) Then Begin
    { plans bit : combiner les bits a la meme position }
    ByteOff := X Shr 3; BitIdx := 7 - (X And 7);
    Idx := 0;
    For Plane := 0 To H.NPlanes-1 Do
     If ((Scan[Plane*H.BytesPerLine + ByteOff] Shr BitIdx) And 1) <> 0 Then
      Idx := Idx Or (1 Shl Plane);
    SetLayerPixel(ActiveLayer, X, Y, PalRemap[Idx]);
   End;
  End;
 End;

 Close(F);
 CurrentFileName := FileName;
 ImageModified := False;
 LoadPCX := True;
End;

{ ------------------------------------------------------------
   LoadPSD : Adobe Photoshop natif
   - Signature "8BPS", version 1
   - Profondeur 8 bits
   - Modes : 1=Grayscale, 2=Indexed (palette 768o), 3=RGB
   - Compression : 0=brut, 1=PackBits RLE
   - Image composite seulement (layers ignores)
  ------------------------------------------------------------ }

{$PUSH}{$R-}
Function LoadPSD(Const FileName: String): Boolean;
Type
 PByteArr = ^TByteArr;
 TByteArr = Array[0..1048575] of Byte;
Var
 F: File;
 BytesRead: Word;
 Sig: Array[0..3] of Byte;
 Buf2: Array[0..1] of Byte;
 Buf4: Array[0..3] of Byte;
 Skip6: Array[0..5] of Byte;
 Version, NumChanFile, Depth, ColorMode, Compression: Word;
 PW, PH: LongInt;
 SectLen: LongInt;
 PSDPal: Array[0..767] of Byte;
 HasPal: Boolean;
 ChanBuf: Array[0..2] of PByteArr;
 ChanNeed: Integer;
 X, Y, I, C, Best: Integer;
 R, G, B, Vidx, PalIdx: Byte;
 DR, DG, DB, Dist, BestDist: LongInt;
 PalRemap: Array[0..255] of Byte;
 RowCountsPtr: PByteArr;
 RowCountBytes: LongInt;
 RowIdx, ChannelIdx: Integer;
 EncLen: Word;
 PixOff: LongInt;
 LineBuf: PByteArr;
 ChanBytes: LongInt;

 Function ReadBE16: Word;
 Begin
  BlockRead(F, Buf2, 2, BytesRead);
  ReadBE16 := (Word(Buf2[0]) Shl 8) Or Word(Buf2[1]);
 End;

 Function ReadBE32: LongInt;
 Begin
  BlockRead(F, Buf4, 4, BytesRead);
  ReadBE32 := (LongInt(Buf4[0]) Shl 24) Or (LongInt(Buf4[1]) Shl 16) Or
              (LongInt(Buf4[2]) Shl 8) Or LongInt(Buf4[3]);
 End;

 Procedure DecodeRLERow(ByteCount: Word; Dest: PByteArr; OutW: LongInt);
 Var RP: LongInt; OutPos: LongInt; N, J: Integer; RH, Bv: Byte;
 Begin
  RP := 0; OutPos := 0;
  While (RP < ByteCount) And (OutPos < OutW) Do Begin
   BlockRead(F, RH, 1, BytesRead); Inc(RP);
   If RH < 128 Then Begin
    N := Integer(RH) + 1;
    For J := 0 To N-1 Do Begin
     BlockRead(F, Bv, 1, BytesRead); Inc(RP);
     If OutPos < OutW Then Begin Dest^[OutPos] := Bv; Inc(OutPos); End;
    End;
   End Else If RH > 128 Then Begin
    N := 257 - Integer(RH);
    BlockRead(F, Bv, 1, BytesRead); Inc(RP);
    For J := 0 To N-1 Do Begin
     If OutPos < OutW Then Begin Dest^[OutPos] := Bv; Inc(OutPos); End;
    End;
   End;
   { RH = 128 : no-op selon spec PackBits }
  End;
 End;

Begin
 LoadPSD := False;
 ChanBuf[0] := Nil; ChanBuf[1] := Nil; ChanBuf[2] := Nil;
 RowCountsPtr := Nil; LineBuf := Nil; ChanBytes := 0;
 RowCountBytes := 0;
 Assign(F, FileName);
 {$I-} Reset(F, 1); {$I+}
 If IOResult <> 0 Then Exit;

 BlockRead(F, Sig, 4, BytesRead);
 If (BytesRead<>4) Or (Sig[0]<>$38) Or (Sig[1]<>$42) Or
    (Sig[2]<>$50) Or (Sig[3]<>$53) Then Begin Close(F); Exit; End;

 Version := ReadBE16;
 If Version <> 1 Then Begin Close(F); Exit; End;

 BlockRead(F, Skip6, 6, BytesRead);
 NumChanFile := ReadBE16;
 PH := ReadBE32;
 PW := ReadBE32;
 Depth := ReadBE16;
 ColorMode := ReadBE16;

 If Depth <> 8 Then Begin Close(F); Exit; End;
 If (ColorMode <> 1) And (ColorMode <> 2) And (ColorMode <> 3) Then Begin Close(F); Exit; End;
 If (PW < 1) Or (PH < 1) Or (NumChanFile < 1) Or (NumChanFile > 56) Then Begin Close(F); Exit; End;

 { Color Mode Data }
 SectLen := ReadBE32;
 HasPal := False;
 If (ColorMode = 2) And (SectLen = 768) Then Begin
  BlockRead(F, PSDPal, 768, BytesRead);
  HasPal := True;
 End Else If SectLen > 0 Then
  Seek(F, FilePos(F) + SectLen);

 { Image Resources }
 SectLen := ReadBE32;
 If SectLen > 0 Then Seek(F, FilePos(F) + SectLen);

 { Layer and Mask Information }
 SectLen := ReadBE32;
 If SectLen > 0 Then Seek(F, FilePos(F) + SectLen);

 { Image Data : composite global }
 Compression := ReadBE16;
 If (Compression <> 0) And (Compression <> 1) Then Begin Close(F); Exit; End;

 If PW > 1024 Then PW := 1024;
 If PH > 1024 Then PH := 1024;

 If ColorMode = 3 Then ChanNeed := 3 Else ChanNeed := 1;
 If NumChanFile < ChanNeed Then Begin Close(F); Exit; End;

 GetMem(LineBuf, PW + 16);
 ChanBytes := PW * PH;
 For I := 0 To ChanNeed-1 Do GetMem(ChanBuf[I], ChanBytes);

 If Compression = 1 Then Begin
  RowCountBytes := LongInt(PH) * NumChanFile * 2;
  GetMem(RowCountsPtr, RowCountBytes);
  BlockRead(F, RowCountsPtr^, RowCountBytes, BytesRead);
 End;

 For ChannelIdx := 0 To NumChanFile - 1 Do
  For RowIdx := 0 To PH - 1 Do Begin
   If Compression = 0 Then Begin
    BlockRead(F, LineBuf^, PW, BytesRead);
   End Else Begin
    PixOff := (LongInt(ChannelIdx) * PH + RowIdx) * 2;
    EncLen := (Word(RowCountsPtr^[PixOff]) Shl 8) Or Word(RowCountsPtr^[PixOff+1]);
    DecodeRLERow(EncLen, LineBuf, PW);
   End;
   If ChannelIdx < ChanNeed Then
    Move(LineBuf^, ChanBuf[ChannelIdx]^[LongInt(RowIdx) * PW], PW);
  End;

 Close(F);

 { Palette indexed (PSD : 256 R puis 256 G puis 256 B) }
 If (ColorMode = 2) And HasPal Then Begin
  For I := 0 To 255 Do Begin
   R := PSDPal[I]; G := PSDPal[256+I]; B := PSDPal[512+I];
   Best := 0; BestDist := MaxLongInt;
   For C := 0 To 15 Do Begin
    DR := LongInt(R) - VGA_R[C];
    DG := LongInt(G) - VGA_G[C];
    DB := LongInt(B) - VGA_B[C];
    Dist := DR*DR + DG*DG + DB*DB;
    If Dist < BestDist Then Begin BestDist := Dist; Best := C; End;
   End;
   PalRemap[I] := Byte(Best);
  End;
 End;

 { Redimensionner si necessaire }
 If (PW <> ImgW) Or (PH <> ImgH) Then Begin
  For I := 0 To MAX_LAYERS-1 Do If Layers[I].Used Then FreeLayer(I);
  ImgW := PW; ImgH := PH;
  AllocLayer(0, 'Arriere-plan', False);
  LayerCount := 1; ActiveLayer := 0;
 End;

 For Y := 0 To PH - 1 Do
  For X := 0 To PW - 1 Do Begin
   Vidx := 0;
   Case ColorMode Of
    1: Begin
     R := ChanBuf[0]^[LongInt(Y)*PW + X]; G := R; B := R;
     Best := 0; BestDist := MaxLongInt;
     For C := 0 To 15 Do Begin
      DR := LongInt(R) - VGA_R[C];
      DG := LongInt(G) - VGA_G[C];
      DB := LongInt(B) - VGA_B[C];
      Dist := DR*DR + DG*DG + DB*DB;
      If Dist < BestDist Then Begin BestDist := Dist; Best := C; End;
     End;
     Vidx := Byte(Best);
    End;
    2: Begin
     PalIdx := ChanBuf[0]^[LongInt(Y)*PW + X];
     If HasPal Then Vidx := PalRemap[PalIdx] Else Vidx := PalIdx And 15;
    End;
    3: Begin
     R := ChanBuf[0]^[LongInt(Y)*PW + X];
     G := ChanBuf[1]^[LongInt(Y)*PW + X];
     B := ChanBuf[2]^[LongInt(Y)*PW + X];
     Best := 0; BestDist := MaxLongInt;
     For C := 0 To 15 Do Begin
      DR := LongInt(R) - VGA_R[C];
      DG := LongInt(G) - VGA_G[C];
      DB := LongInt(B) - VGA_B[C];
      Dist := DR*DR + DG*DG + DB*DB;
      If Dist < BestDist Then Begin BestDist := Dist; Best := C; End;
     End;
     Vidx := Byte(Best);
    End;
   End;
   SetLayerPixel(ActiveLayer, X, Y, Vidx);
  End;

 For I := 0 To ChanNeed-1 Do
  If ChanBuf[I] <> Nil Then FreeMem(ChanBuf[I], ChanBytes);
 If LineBuf <> Nil Then FreeMem(LineBuf, PW + 16);
 If RowCountsPtr <> Nil Then FreeMem(RowCountsPtr, RowCountBytes);

 CurrentFileName := FileName;
 ImageModified := False;
 LoadPSD := True;
End;
{$POP}

{ ============================================================
   Dialogues
  ============================================================ }

{ OS2-Zero : les boites communes (message, saisie, Oui/Non, information
  sur le fichier, ouvrir, enregistrer sous) sont des boites de PM, ecrites
  plus bas (apres le selecteur de fichiers dont elles utilisent les
  donnees). }
Procedure ShowDialog(Const Title, Msg: String); Forward;
Function PromptStr(Const Title, Prompt: String; Var Value: String): Boolean; Forward;
Function YesNoDialog(Const Title, Msg: String): Boolean; Forward;
Function FI_Run: Boolean; Forward;
Function FD_Open(Const Title: String; Var FN: String): Boolean; Forward;
Function FD_Save(Const Title: String; Var FN: String; Var SaveExt: String): Boolean; Forward;

{ illustration de la boite A propos (de la version DOS) }
Procedure AboutArt(CX, TopY: Integer);
Var AX, AY: Integer;

 Procedure Photo(PX, PY: Integer; Sky, Ground: Byte);
 Begin
  FillRect(PX+2, PY+2, PX+47, PY+33, DarkGray);
  FillRect(PX, PY, PX+45, PY+31, White);
  FillRect(PX+3, PY+3, PX+42, PY+23, Sky);
  FillRect(PX+3, PY+17, PX+42, PY+23, Ground);
  SetColor(Yellow);
  Circle(PX+33, PY+8, 3);
  SetColor(Ground);
  Line(PX+5, PY+17, PX+15, PY+9);
  Line(PX+15, PY+9, PX+25, PY+17);
 End;

Begin
 AX := CX-110;
 AY := TopY;
 { Six small prints surround the camera. }
 Photo(AX+4, AY+4, LightBlue, Green);
 Photo(AX+86, AY, LightCyan, Brown);
 Photo(AX+169, AY+7, LightBlue, Green);
 Photo(AX, AY+51, LightCyan, Green);
 Photo(AX+88, AY+59, LightBlue, Brown);
 Photo(AX+174, AY+52, LightCyan, Green);
 { Camera body, viewfinder, flash and shutter button. }
 FillRect(CX-43, AY+29, CX+46, AY+73, Black);
 FillRect(CX-45, AY+26, CX+43, AY+70, DarkGray);
 DrawBevel(CX-45, AY+26, CX+43, AY+70, True);
 FillRect(CX-23, AY+18, CX+10, AY+27, Black);
 FillRect(CX-16, AY+21, CX+3, AY+26, LightBlue);
 FillRect(CX+23, AY+22, CX+35, AY+25, LightRed);
 FillRect(CX-37, AY+33, CX-23, AY+41, White);
 FillRect(CX+27, AY+44, CX+36, AY+63, Black);
 SetFillStyle(SolidFill, Black);
 FillEllipse(CX, AY+49, 20, 20);
 SetColor(LightGray);
 Circle(CX, AY+49, 19);
 SetFillStyle(SolidFill, Blue);
 FillEllipse(CX, AY+49, 14, 14);
 SetColor(LightCyan);
 Circle(CX, AY+49, 12);
 SetFillStyle(SolidFill, White);
 FillEllipse(CX-5, AY+44, 4, 3);
End;

{ ============================================================
   Info fichier - dialogue type Adobe Photoshop
   ============================================================
   Composition :
   - Liste de categories a gauche (Basique, Donnees camera,
     Origine, IPTC, GPS, Audio, Video, Photoshop, DICOM,
     Donnees brutes).
   - Panneau de champs editables (saisie clavier) ou en lecture
     seule (auto-renseignes : nom, format, dimensions, taille,
     date du fichier...).
   - Boutons OK / Annuler.
   - Navigation clavier : Tab/Maj+Tab entre champs editables,
     fleches haut/bas pour changer de categorie, Suppr pour vider
     un champ, Enter=OK, Esc=Annuler.
   - Souris : clic categorie a gauche, clic champ a droite,
     clic boutons en bas.
  ============================================================ }

Const
 FI_DLG_W        = 600;
 FI_DLG_H        = 430;
 FI_LIST_W       = 134;
 FI_ROW_H        = 22;
 FI_FIELDLABEL_W = 132;
 FI_CAT_COUNT    = 10;
 FI_MAX_FIELDS   = 16;
 FI_VALUE_MAX    = 80;

Type
 TFI_Field = Record
  Lbl     : String[28];
  Value   : String[FI_VALUE_MAX];
  Editable: Boolean;
 End;

 TFI_Category = Record
  Name  : String[24];
  Count : Byte;
  Fields: Array[0..FI_MAX_FIELDS-1] of TFI_Field;
 End;

Var
 FICats   : Array[0..FI_CAT_COUNT-1] of TFI_Category;
 FICurCat : Integer;
 FIFocus  : Integer;
 FIScroll : Integer;
 FIDirty  : Boolean;
 FIInit   : Boolean;
 FIX1, FIY1, FIX2, FIY2     : Integer;
 FILX1, FILY1, FILX2, FILY2 : Integer;
 FIRX1, FIRY1, FIRX2, FIRY2 : Integer;
 FIOKx1, FIOKy1, FIOKx2, FIOKy2 : Integer;
 FICX1, FICY1, FICX2, FICY2     : Integer;

Procedure FI_AddField(Cat: Integer; Const L, V: String; Edit: Boolean);
Var N: Integer;
Begin
 N := FICats[Cat].Count;
 If N >= FI_MAX_FIELDS Then Exit;
 FICats[Cat].Fields[N].Lbl := L;
 FICats[Cat].Fields[N].Value := V;
 FICats[Cat].Fields[N].Editable := Edit;
 FICats[Cat].Count := N + 1;
End;

Procedure FI_ResetCategories;
Var I: Integer;
Begin
 For I := 0 To FI_CAT_COUNT-1 Do FICats[I].Count := 0;
End;

Function FI_FileSizeStr(Sz: LongInt): String;
Var Frac: LongInt;
Begin
 If Sz < 1024 Then
  FI_FileSizeStr := IntToStr(Sz) + ' octets'
 Else If Sz < 1048576 Then Begin
  Frac := (Sz * 10) Div 1024;
  FI_FileSizeStr := IntToStr(Frac Div 10) + ',' + IntToStr(Frac Mod 10) + ' Ko';
 End Else Begin
  Frac := (Sz Div 1024 * 10) Div 1024;
  FI_FileSizeStr := IntToStr(Frac Div 10) + ',' + IntToStr(Frac Mod 10) + ' Mo';
 End;
End;

Function FI_TwoDig(N: Integer): String;
Var S: String;
Begin
 S := IntToStr(N);
 If Length(S) < 2 Then S := '0' + S;
 FI_TwoDig := S;
End;

Function FI_UpperExt(Const Fn: String): String;
Var I, DotPos: Integer; E: String;
Begin
 DotPos := 0;
 For I := Length(Fn) DownTo 1 Do
  If Fn[I] = '.' Then Begin DotPos := I; Break; End;
 If DotPos = 0 Then Begin FI_UpperExt := ''; Exit; End;
 E := Copy(Fn, DotPos + 1, 8);
 For I := 1 To Length(E) Do E[I] := UpCase(E[I]);
 FI_UpperExt := E;
End;

Function FI_FormatName(Const Ext: String): String;
Begin
 If (Ext = 'JPG') Or (Ext = 'JPEG') Then
  FI_FormatName := 'JPEG (Joint Photographic Experts Group)'
 Else If Ext = 'PNG' Then
  FI_FormatName := 'PNG (Portable Network Graphics)'
 Else If Ext = 'GIF' Then
  FI_FormatName := 'GIF (Graphics Interchange Format)'
 Else If (Ext = 'BMP') Or (Ext = 'DIB') Then
  FI_FormatName := 'Windows Bitmap'
 Else If Ext = 'PCX' Then
  FI_FormatName := 'ZSoft PCX'
 Else If Ext = 'TGA' Then
  FI_FormatName := 'Truevision Targa'
 Else If (Ext = 'TIF') Or (Ext = 'TIFF') Then
  FI_FormatName := 'Tagged Image File Format'
 Else If Ext = 'PSD' Then
  FI_FormatName := 'Adobe Photoshop Document'
 Else If Ext = '' Then
  FI_FormatName := '(aucun)'
 Else
  FI_FormatName := Ext;
End;

Procedure FI_InitDefaults;
Begin
 { 0 : General }
 FICats[0].Name := 'General';
 FI_AddField(0, 'Titre du document',     '',         True);
 FI_AddField(0, 'Auteur',                '',         True);
 FI_AddField(0, 'Titre auteur',          '',         True);
 FI_AddField(0, 'Description',           '',         True);
 FI_AddField(0, 'Mots-cles',             '',         True);
 FI_AddField(0, 'Note',                  '0',        True);
 FI_AddField(0, 'Redacteur description', '',         True);
 FI_AddField(0, 'Statut copyright',      'Inconnu',  True);
 FI_AddField(0, 'Avis copyright',        '',         True);
 FI_AddField(0, 'URL copyright',         '',         True);

 { 1 : Donnees camera }
 FICats[1].Name := 'Donnees camera';
 FI_AddField(1, 'Marque',                '',         True);
 FI_AddField(1, 'Modele',                '',         True);
 FI_AddField(1, 'Date/heure prise',      '',         True);
 FI_AddField(1, 'Vitesse obturation',    '',         True);
 FI_AddField(1, 'Ouverture',             '',         True);
 FI_AddField(1, 'ISO',                   '',         True);
 FI_AddField(1, 'Distance focale',       '',         True);
 FI_AddField(1, 'Flash',                 'Non',      True);
 FI_AddField(1, 'Mode mesure',           '',         True);
 FI_AddField(1, 'Balance des blancs',    'Auto',     True);
 FI_AddField(1, 'Compensation expo',     '0 EV',     True);

 { 2 : Origine }
 FICats[2].Name := 'Origine';
 FI_AddField(2, 'Date de creation',      '',         True);
 FI_AddField(2, 'Ville',                 '',         True);
 FI_AddField(2, 'Etat/Province',         '',         True);
 FI_AddField(2, 'Pays',                  '',         True);
 FI_AddField(2, 'Code postal',           '',         True);
 FI_AddField(2, 'Source',                '',         True);
 FI_AddField(2, 'Titre du travail',      '',         True);
 FI_AddField(2, 'Instructions',          '',         True);
 FI_AddField(2, 'Credit',                '',         True);

 { 3 : IPTC }
 FICats[3].Name := 'IPTC';
 FI_AddField(3, 'Createur',              '',         True);
 FI_AddField(3, 'Adresse createur',      '',         True);
 FI_AddField(3, 'Ville createur',        '',         True);
 FI_AddField(3, 'Etat/Province',         '',         True);
 FI_AddField(3, 'Code postal',           '',         True);
 FI_AddField(3, 'Pays',                  '',         True);
 FI_AddField(3, 'Telephone',             '',         True);
 FI_AddField(3, 'Courriel',              '',         True);
 FI_AddField(3, 'Site web',              '',         True);
 FI_AddField(3, 'Titre du poste',        '',         True);

 { 4 : Donnees GPS }
 FICats[4].Name := 'Donnees GPS';
 FI_AddField(4, 'Latitude',              '',         True);
 FI_AddField(4, 'Longitude',             '',         True);
 FI_AddField(4, 'Altitude',              '',         True);
 FI_AddField(4, 'Direction',             '',         True);
 FI_AddField(4, 'Vitesse',               '',         True);
 FI_AddField(4, 'Date/heure UTC',        '',         True);

 { 5 : Donnees audio }
 FICats[5].Name := 'Donnees audio';
 FI_AddField(5, 'Artiste',               '',         True);
 FI_AddField(5, 'Album',                 '',         True);
 FI_AddField(5, 'Piste',                 '',         True);
 FI_AddField(5, 'Genre',                 '',         True);
 FI_AddField(5, 'Annee',                 '',         True);
 FI_AddField(5, 'Compositeur',           '',         True);

 { 6 : Donnees video }
 FICats[6].Name := 'Donnees video';
 FI_AddField(6, 'Codec',                 '',         True);
 FI_AddField(6, 'Frequence images',      '',         True);
 FI_AddField(6, 'Duree',                 '',         True);
 FI_AddField(6, 'Realisateur',           '',         True);
 FI_AddField(6, 'Camera',                '',         True);

 { 7 : Photoshop }
 FICats[7].Name := 'Photoshop';
 FI_AddField(7, 'Categorie',             '',         True);
 FI_AddField(7, 'Mots-cles supp.',       '',         True);
 FI_AddField(7, 'Urgence',               '0',        True);
 FI_AddField(7, 'Instructions',          '',         True);

 { 8 : DICOM }
 FICats[8].Name := 'DICOM';
 FI_AddField(8, 'Patient ID',            '',         True);
 FI_AddField(8, 'Nom patient',           '',         True);
 FI_AddField(8, 'Sexe',                  '',         True);
 FI_AddField(8, 'Date naissance',        '',         True);
 FI_AddField(8, 'Description etude',     '',         True);
 FI_AddField(8, 'Description serie',     '',         True);
End;

Procedure FI_ResetMetadata;
Begin
 FI_ResetCategories;
 FIInit := False;
End;

Function FI_SidecarName(Const Fn: String): String;
Begin
 If Fn = '' Then FI_SidecarName := '' Else FI_SidecarName := Fn + '.meta';
End;

Procedure FI_SaveSidecar(Const Fn: String);
Var Tf: Text; SF: String; C, Fld: Integer;
    AnyVal: Boolean;
Begin
 SF := FI_SidecarName(Fn);
 If SF = '' Then Exit;
 If Not FIInit Then Exit;
 AnyVal := False;
 For C := 0 To FI_CAT_COUNT - 2 Do
  For Fld := 0 To FICats[C].Count - 1 Do
   If FICats[C].Fields[Fld].Editable Then
    If FICats[C].Fields[Fld].Value <> '' Then Begin AnyVal := True; Break; End;
 If Not AnyVal Then Exit;
 Assign(Tf, SF);
 {$I-} Rewrite(Tf); {$I+}
 If IOResult <> 0 Then Exit;
 Writeln(Tf, '# PSP metadata sidecar v1');
 For C := 0 To FI_CAT_COUNT - 2 Do
  For Fld := 0 To FICats[C].Count - 1 Do
   If FICats[C].Fields[Fld].Editable Then
    If FICats[C].Fields[Fld].Value <> '' Then
     Writeln(Tf, IntToStr(C), '|', IntToStr(Fld), '=',
             FICats[C].Fields[Fld].Value);
 Close(Tf);
End;

Procedure FI_LoadSidecar(Const Fn: String);
Var Tf: Text; SF, Line, NumStr, ValStr: String;
    C, Fld, P, Q, Code: Integer;
Begin
 SF := FI_SidecarName(Fn);
 If SF = '' Then Exit;
 Assign(Tf, SF);
 {$I-} Reset(Tf); {$I+}
 If IOResult <> 0 Then Exit;
 If Not FIInit Then Begin
  FI_ResetCategories;
  FI_InitDefaults;
  FIInit := True;
 End;
 While Not Eof(Tf) Do Begin
  {$I-} Readln(Tf, Line); {$I+}
  If IOResult <> 0 Then Break;
  If Line = '' Then Continue;
  If Line[1] = '#' Then Continue;
  P := Pos('|', Line);
  Q := Pos('=', Line);
  If (P = 0) Or (Q = 0) Or (P > Q) Then Continue;
  NumStr := Copy(Line, 1, P - 1);
  Val(NumStr, C, Code); If Code <> 0 Then Continue;
  NumStr := Copy(Line, P + 1, Q - P - 1);
  Val(NumStr, Fld, Code); If Code <> 0 Then Continue;
  ValStr := Copy(Line, Q + 1, FI_VALUE_MAX);
  If (C < 0) Or (C >= FI_CAT_COUNT - 1) Then Continue;
  If (Fld < 0) Or (Fld >= FICats[C].Count) Then Continue;
  If Not FICats[C].Fields[Fld].Editable Then Continue;
  FICats[C].Fields[Fld].Value := ValStr;
 End;
 Close(Tf);
End;

Procedure FI_GatherInfo;
Var SR: SearchRec; DT: DateTime;
    FSize: LongInt;
    FYr, FMo, FDy, FHr, FMn: Integer;
    Ext: String;
    Has: Boolean;
Begin
 If Not FIInit Then Begin
  FI_ResetCategories;
  FI_InitDefaults;
  FIInit := True;
 End;

 { 9 : Donnees brutes (auto, lecture seule) - toujours regenere }
 FICats[9].Count := 0;
 FICats[9].Name := 'Donnees brutes';
 If CurrentFileName = '' Then
  FI_AddField(9, 'Nom du fichier',  '(sans titre)',   False)
 Else
  FI_AddField(9, 'Nom du fichier',  CurrentFileName,  False);

 Ext := FI_UpperExt(CurrentFileName);
 FI_AddField(9, 'Format',           FI_FormatName(Ext),  False);
 FI_AddField(9, 'Largeur',          IntToStr(ImgW) + ' pixels', False);
 FI_AddField(9, 'Hauteur',          IntToStr(ImgH) + ' pixels', False);
 FI_AddField(9, 'Mode couleur',     'Indexe 16 (VGA)',          False);
 FI_AddField(9, 'Profondeur',       '4 bits/pixel',             False);
 FI_AddField(9, 'Calques',          IntToStr(LayerCount),       False);
 FI_AddField(9, 'Resolution', IntToStr(Round(ImageDPI))+' dpi', False);

 Has := False;
 FSize := 0; FYr := 0; FMo := 0; FDy := 0; FHr := 0; FMn := 0;
 If CurrentFileName <> '' Then Begin
  FindFirst(CurrentFileName, AnyFile, SR);
  If DosError = 0 Then Begin
   FSize := SR.Size;
   UnpackTime(SR.Time, DT);
   FYr := DT.Year; FMo := DT.Month; FDy := DT.Day;
   FHr := DT.Hour; FMn := DT.Min;
   Has := True;
  End;
  FindClose(SR);
 End;
 If Has Then Begin
  FI_AddField(9, 'Taille fichier', FI_FileSizeStr(FSize), False);
  FI_AddField(9, 'Date modif.',
   FI_TwoDig(FYr Mod 100) + '/' + FI_TwoDig(FMo) + '/' +
   FI_TwoDig(FDy) + ' ' + FI_TwoDig(FHr) + ':' + FI_TwoDig(FMn), False);
 End Else Begin
  FI_AddField(9, 'Taille fichier', 'N/A', False);
  FI_AddField(9, 'Date modif.',    'N/A', False);
 End;

 FIFocus := -1;
 FIScroll := 0;
 FIDirty := False;
End;

{ ============================================================
   Gestion calques
  ============================================================ }

Procedure NewLayerAction;
Var N: String;
Begin
 If LayerCount>=MAX_LAYERS Then Begin
  ShowDialog('Calques', 'Nombre maximum de calques atteint.');
  Exit;
 End;
 N := 'Calque ' + IntToStr(LayerCount+1);
 AllocLayer(LayerCount, N, True);
 ActiveLayer := LayerCount;
 Inc(LayerCount);
 ImageModified := True;
End;

Procedure DuplicateLayerAction;
Var Sz: LongInt;
Begin
 If LayerCount>=MAX_LAYERS Then Begin
  ShowDialog('Calques', 'Nombre maximum de calques atteint.');
  Exit;
 End;
 AllocLayer(LayerCount, 'Copie ' + Layers[ActiveLayer].Name, True);
 Sz := LongInt(ImgW) * ImgH;
 Move(Layers[ActiveLayer].Pixels^, Layers[LayerCount].Pixels^, Sz);
 Layers[LayerCount].Mesh:=Layers[ActiveLayer].Mesh;
 RetainMesh(Layers[LayerCount].Mesh);
 Layers[LayerCount].MeshOptions:=Layers[ActiveLayer].MeshOptions;
 ActiveLayer := LayerCount;
 Inc(LayerCount);
 ImageModified := True;
End;

Procedure DeleteLayerAction;
Var I: Integer;
Begin
 If LayerCount<=1 Then Begin
  ShowDialog('Calques', 'Au moins un calque doit rester.');
  Exit;
 End;
 FreeLayer(ActiveLayer);
 For I:=ActiveLayer To LayerCount-2 Do Layers[I] := Layers[I+1];
 Layers[LayerCount-1].Used := False;
 Layers[LayerCount-1].Pixels := Nil;
 Layers[LayerCount-1].Mesh:=Nil;
 Dec(LayerCount);
 If ActiveLayer>=LayerCount Then ActiveLayer := LayerCount-1;
 ImageModified := True;
End;

Procedure FlattenLayers;
Var X, Y, I: Integer; V: Byte;
Begin
 If LayerCount<=1 Then Exit;
 PushUndo;
 For Y:=0 To ImgH-1 Do
  For X:=0 To ImgW-1 Do Begin
   V := Composite(X, Y);
   If V=255 Then V := White;
   SetLayerPixel(0, X, Y, V);
  End;
 For I:=1 To LayerCount-1 Do FreeLayer(I);
 LayerCount := 1;
 ActiveLayer := 0;
 Layers[0].Name := 'Arriere-plan';
 ImageModified := True;
End;

{ ============================================================
   Actions de menu
  ============================================================ }

Procedure NewImage;
Var I: Integer;
Begin
 For I:=0 To MAX_LAYERS-1 Do If Layers[I].Used Then FreeLayer(I);
 WorkingPath.Count:=0;WorkingPath.Closed:=False;
 ImgW := 400; ImgH := 300;ImageDPI:=72;
 AllocLayer(0, 'Arriere-plan', False);
 LayerCount := 1;
 ActiveLayer := 0;
 CurrentFileName := '';
 ImageModified := False;
 ClearUndoHistory;
 ZoomLevel := 100;
 FI_ResetMetadata;
 FICurCat := 0;
End;

{ ============================================================
   Selecteur de fichiers style Photoshop
  ============================================================ }

Const
 FD_MAXENT = 256;
 FD_ROWH   = 10;
 FD_NUM_FILTERS = 16;
 FD_FILTER_LABELS: Array[0..FD_NUM_FILTERS-1] of String[36] = (
  'Tous formats images',
  'APNG (*.APNG)',
  'ARW Bayer (*.ARW)',
  'BGX MonsterBook (*.BGX)',
  'BMP (*.BMP;*.DIB)',
  'CR2 Bayer (*.CR2)',
  'CUR Curseur Windows (*.CUR)',
  'GIF (*.GIF)',
  'JPEG (*.JPG;*.JPEG)',
  'PCX (*.PCX)',
  'PNG (*.PNG)',
  'PPM Portable Pixmap (*.PPM)',
  'PSD (*.PSD)',
  'TGA (*.TGA)',
  'TIFF (*.TIF;*.TIFF)',
  'Tous fichiers (*.*)' );

Type
 TFDEntry = Record
  Name: String[60];
  IsDir: Boolean;
  Size: LongInt;
  Yr, Mo, Dy: Word;
 End;

Var
 FD_Dirs:  Array[0..FD_MAXENT-1] of TFDEntry;
 FD_Files: Array[0..FD_MAXENT-1] of TFDEntry;
 FD_NDirs, FD_NFiles: Integer;
 FD_SelDir, FD_SelFile: Integer;
 FD_TopDir, FD_TopFile: Integer;
 FD_Focus: Integer;
 FD_NameBuf: String;
 FD_FilterIdx: Integer;
 FD_CurDir: String;

Function FD_FilterLabel: String;
Begin
 If FD_ModelMode Then FD_FilterLabel:='Modeles OBJ / STL'
 Else FD_FilterLabel:=FD_FILTER_LABELS[FD_FilterIdx];
End;

Function FD_ExtMatches(Const Nm: String): Boolean;
Var E: String;
Begin
 E := ExtractExt(Nm);
 If FD_ModelMode Then Begin
  FD_ExtMatches:=(E='.OBJ') Or (E='.STL');Exit;
 End;
 Case FD_FilterIdx Of
  0: FD_ExtMatches := (E='.BMP') Or (E='.DIB') Or (E='.GIF') Or (E='.PNG') Or
                      (E='.JPG') Or (E='.JPEG') Or (E='.PCX') Or (E='.TGA') Or
                      (E='.TIF') Or (E='.TIFF') Or (E='.PSD') Or
                      (E='.PPM') Or (E='.BGX') Or (E='.APNG') Or (E='.ARW') Or
                      (E='.CR2') Or (E='.CUR');
  1: FD_ExtMatches := E='.APNG';
  2: FD_ExtMatches := E='.ARW';
  3: FD_ExtMatches := E='.BGX';
  4: FD_ExtMatches := (E='.BMP') Or (E='.DIB');
  5: FD_ExtMatches := E='.CR2';
  6: FD_ExtMatches := E='.CUR';
  7: FD_ExtMatches := E='.GIF';
  8: FD_ExtMatches := (E='.JPG') Or (E='.JPEG');
  9: FD_ExtMatches := E='.PCX';
  10: FD_ExtMatches := E='.PNG';
  11: FD_ExtMatches := E='.PPM';
  12: FD_ExtMatches := E='.PSD';
  13: FD_ExtMatches := E='.TGA';
  14: FD_ExtMatches := (E='.TIF') Or (E='.TIFF');
  15: FD_ExtMatches := True;
 Else FD_ExtMatches := False; End;
End;

Procedure FD_Pad2(Var S: String);
Begin While Length(S)<2 Do S:='0'+S; End;

Function FD_FmtDate(Const E: TFDEntry): String;
Var S, T: String;
Begin
 Str(E.Yr, S); Str(E.Mo, T); FD_Pad2(T); S:=S+'-'+T;
 Str(E.Dy, T); FD_Pad2(T); FD_FmtDate := S+'-'+T;
End;

Function FD_FmtSize(Sz: LongInt): String;
Var S: String;
Begin
 Str(Sz, S);
 While Length(S)<8 Do S:=' '+S;
 FD_FmtSize := S;
End;

Procedure FD_SortArr(Var A: Array of TFDEntry; N: Integer);
Var I, J: Integer; T: TFDEntry;
Begin
 For I:=0 To N-2 Do
  For J:=0 To N-2-I Do
   If UpperStr(A[J].Name) > UpperStr(A[J+1].Name) Then Begin
    T:=A[J]; A[J]:=A[J+1]; A[J+1]:=T;
   End;
End;

Procedure FD_Scan;
Var SR: SearchRec; DT: DateTime; E: TFDEntry;
Begin
 FD_NDirs:=0; FD_NFiles:=0;
 GetDir(0, FD_CurDir);
 FindFirst('*.*', Directory, SR);
 While DosError = 0 Do Begin
  If (SR.Attr And Directory) <> 0 Then
   If (SR.Name <> '.') And (FD_NDirs < FD_MAXENT) Then Begin
    E.Name := SR.Name; E.IsDir := True; E.Size := 0;
    UnpackTime(SR.Time, DT);
    E.Yr := DT.Year; E.Mo := DT.Month; E.Dy := DT.Day;
    FD_Dirs[FD_NDirs] := E; Inc(FD_NDirs);
   End;
  FindNext(SR);
 End;
 FindClose(SR);
 FindFirst('*.*', AnyFile, SR);
 While DosError = 0 Do Begin
  If ((SR.Attr And Directory) = 0) And ((SR.Attr And VolumeID) = 0) Then
   If FD_ExtMatches(SR.Name) And (FD_NFiles < FD_MAXENT) Then Begin
    E.Name := SR.Name; E.IsDir := False; E.Size := SR.Size;
    UnpackTime(SR.Time, DT);
    E.Yr := DT.Year; E.Mo := DT.Month; E.Dy := DT.Day;
    FD_Files[FD_NFiles] := E; Inc(FD_NFiles);
   End;
  FindNext(SR);
 End;
 FindClose(SR);
 FD_SortArr(FD_Dirs, FD_NDirs);
 FD_SortArr(FD_Files, FD_NFiles);
 If FD_SelDir >= FD_NDirs Then FD_SelDir := 0;
 If FD_SelFile >= FD_NFiles Then FD_SelFile := 0;
 FD_TopDir := 0; FD_TopFile := 0;
End;

Function FileExistsLocal(Const FN: String): Boolean;
Var F: File;
Begin
 Assign(F, FN);
 {$I-} Reset(F, 1); {$I+}
 If IOResult = 0 Then Begin Close(F); FileExistsLocal := True; End
 Else FileExistsLocal := False;
End;

{ ============================================================
   Selecteur de fichiers : dialogue "Enregistrer sous"
  ============================================================ }

Const
 FD_SAVE_NUM = 4;
 FD_SAVE_LABELS: Array[0..FD_SAVE_NUM-1] of String[24] = (
  'BMP (*.BMP)',
  'Photoshop PSD (*.PSD)',
  'Targa TGA (*.TGA)',
  'Portable Pixmap (*.PPM)' );
 FD_SAVE_EXT: Array[0..FD_SAVE_NUM-1] of String[4] = (
  '.BMP', '.PSD', '.TGA', '.PPM' );
 FD_SAVE_FILTERMAP: Array[0..FD_SAVE_NUM-1] of Integer = (4, 12, 13, 11);

Var
 FD_SaveFilterIdx: Integer;
 FD_MeshExportFormat:Integer;

{ ------------------------------------------------------------------ }
{ OS2-Zero : boites de dialogue de Presentation Manager               }
{ ------------------------------------------------------------------ }
{ La version DOS dessinait elle-meme ses boites communes (message,
  saisie, Oui/Non, information sur le fichier, ouvrir, enregistrer sous)
  et les gerait dans sa propre boucle. Ici ce sont de vraies fenetres de
  PM, modales (la fenetre principale, ou la boite hote ouverte, est
  desactivee et les messages sont distribues par WinGetMsg) :
   - ShowDialog et YesNoDialog : WinMessageBox (A propos : boite avec
     l'illustration de la version DOS) ;
   - PromptStr : champ de saisie (WC_ENTRYFIELD), boutons OK et Annuler ;
   - FI_Run : liste des categories (WC_LISTBOX) et un champ de saisie par
     donnee (en lecture seule pour les donnees calculees) ;
   - FD_Open et FD_Save : nom du fichier (champ de saisie), liste des
     repertoires et des fichiers, liste des types, Ouvrir/Enregistrer,
     Annuler. }

Const
 DK_INPUT=1; DK_TEXT=2; DK_FILE=3; DK_INFO=4;
 ID_POK=1; ID_PCANCEL=2; ID_PEF=20; ID_PLIST=21; ID_PTYPES=22; ID_PDIR=23; ID_PCAT=24;
 ID_FIEF0=40;

Var
 PmLevel:Integer;
 PmEnd:Array[0..7] of Integer;
 DlgCl,DlgK,DlgH,DlgFr:Array[0..7] of LongInt;
 DlgClsDone:Boolean;
 InP1,InP2,InVal:String;
 InEf:LongInt;
 TxL:Array[0..39] of String[80];
 TxCnt,TxBan:Integer;
 FdEf,FdLb,FdTy,FdDl:LongInt;
 FdSave:Boolean;
 FdMsg,FdRes,FdResExt:String;
 FdN:Integer;
 FdItem:Array[0..2*FD_MAXENT+1] of String[64];
 FiLb:LongInt;
 FiEf:Array[0..FI_MAX_FIELDS-1] of LongInt;
 FiCat:Integer;

Function PmLevelOf(H:LongInt):Integer;
Var L:Integer;
Begin
 PmLevelOf:=0;
 For L:=PmLevel DownTo 1 Do
  If DlgCl[L]=H Then Begin PmLevelOf:=L; Exit; End;
End;

Procedure PmDone(V:Integer);
Begin
 If PmLevel>0 Then PmEnd[PmLevel]:=V;
End;

Function DlgProc(H,Msg,Mp1,Mp2:LongInt):LongInt; Forward;

{ fenetre qui recoit la boite : la boite hote du dessus, sinon la fenetre
  principale }
Function PmOwner:LongInt;
Begin
 If PmLevel>0 Then PmOwner:=DlgFr[PmLevel]
  Else If HostDepth>0 Then PmOwner:=HFr[HostDepth]
  Else PmOwner:=Frame;
End;

Procedure PmFocusBack;
Begin
 If PmLevel>0 Then Exit;
 If HostDepth>0 Then Dummy:=WinSetFocus(HWND_DESKTOP,HCv[HostDepth])
  Else If Canv<>0 Then Dummy:=WinSetFocus(HWND_DESKTOP,Canv);
End;

{ cadre de boite de dialogue (zone client W x H), centre sur l'ecran }
Function PmOpenBox(Kind:Integer;Title:String;W,H:LongInt;Var Cl:LongInt):LongInt;
Var Fl,Fr,Sw,Sh,X,Y:LongInt;
    Rc:Array[0..3] of LongInt;
Begin
 If Not DlgClsDone Then Begin
  DlgClsDone:=True;
  Dummy:=WinRegisterClass(Hab,OsZ('PSPDLG'),LongInt(@DlgProc),0,0);
 End;
 Fl:=FCF_TITLEBAR Or FCF_SYSMENU Or FCF_DLGBORDER;
 Cl:=0;
 Fr:=WinCreateStdWindow(HWND_DESKTOP,0,LongInt(@Fl),OsZ('PSPDLG'),OsZ2(Title),0,0,0,LongInt(@Cl));
 If Fr<>0 Then Begin
  DlgCl[PmLevel+1]:=Cl; DlgK[PmLevel+1]:=Kind; DlgH[PmLevel+1]:=H; DlgFr[PmLevel+1]:=Fr;
  Rc[0]:=0; Rc[1]:=0; Rc[2]:=W; Rc[3]:=H;
  Dummy:=WinCalcFrameRect(Fr,LongInt(@Rc),0);
  W:=Rc[2]-Rc[0]; H:=Rc[3]-Rc[1];
  Sw:=WinQuerySysValue(HWND_DESKTOP,20); Sh:=WinQuerySysValue(HWND_DESKTOP,21);
  X:=(Sw-W) Div 2; Y:=(Sh-H) Div 2;
  If X<0 Then X:=0;
  If Y<0 Then Y:=0;
  Dummy:=WinSetWindowPos(Fr,HWND_TOP,X,Y,W,H,SWP_SIZE Or SWP_MOVE Or SWP_ZORDER Or SWP_SHOW Or SWP_ACTIVATE);
  Dummy:=WinSetActiveWindow(HWND_DESKTOP,Fr);
 End;
 PmOpenBox:=Fr;
End;

{ boucle modale : la boite Fr recoit la saisie jusqu'a PmEnd[niveau] ;
  Ef : champ de saisie dont le texte est garde dans InVal }
Function PmModal(Fr,Focus,Ef:LongInt):Integer;
Var Lv:Integer;
    Own:LongInt;
Begin
 FlushScreen;
 Own:=PmOwner;
 Inc(PmLevel);
 Lv:=PmLevel;
 PmEnd[Lv]:=0;
 Dummy:=WinSetCapture(HWND_DESKTOP,0);
 EvMB:=0; MLatch:=0;
 If HostDepth>0 Then Begin HMB[HostDepth]:=0; HLatch[HostDepth]:=0; End;
 If Own<>0 Then Dummy:=WinEnableWindow(Own,0);
 If Focus<>0 Then Dummy:=WinSetFocus(HWND_DESKTOP,Focus);
 While PmEnd[Lv]=0 Do Begin
  If WinGetMsg(Hab,LongInt(@Qmsg),0,0,0)=0 Then Begin
   CmdPush(-1);
   PmEnd[Lv]:=2;
  End
   Else Dummy:=WinDispatchMsg(Hab,LongInt(@Qmsg));
 End;
 PmModal:=PmEnd[Lv];
 If(Ef<>0)and(PmEnd[Lv]=1)Then InVal:=WinText(Ef);
 Dec(PmLevel);
 If Own<>0 Then Begin
  Dummy:=WinEnableWindow(Own,1);
  Dummy:=WinSetActiveWindow(HWND_DESKTOP,Own);
 End;
 Dummy:=WinDestroyWindow(Fr);
 PmFocusBack;
 KeyH:=KeyT; PendScan:=0;
End;

Function PmButton(Cl:LongInt;Cap:String;X,Y,W,Id:LongInt;Def:Boolean):LongInt;
Var St:LongInt;
Begin
 St:=WS_VISIBLE Or WS_TABSTOP Or BS_PUSHBUTTON;
 If Def Then St:=St Or BS_DEFAULT;
 PmButton:=WinCreateWindow(Cl,WC_BUTTON,OsZ(Cap),St,X,Y,W,26,Cl,HWND_TOP,Id,0,0);
End;

{ --- texte coupe en lignes (paragraphes separes par #13#10 ou #10) --- }

Procedure TxAdd(S:String);
Begin
 If TxCnt<40 Then Begin TxL[TxCnt]:=S; Inc(TxCnt); End;
End;

Procedure TxWrapPara(P:String;Max:Integer);
Var K:Integer;
Begin
 If P='' Then Begin TxAdd(''); Exit; End;
 While Length(P)>Max Do Begin
  K:=Max;
  While(K>1)and(P[K]<>' ')Do Dec(K);
  If K<=1 Then K:=Max;
  TxAdd(Copy(P,1,K));
  P:=Copy(P,K+1,255);
  While(P<>'')and(P[1]=' ')Do Delete(P,1,1);
 End;
 If P<>'' Then TxAdd(P);
End;

Procedure TxWrap(Const Msg:String;Max:Integer);
Var I,St:Integer;
Begin
 TxCnt:=0;
 St:=1; I:=1;
 While I<=Length(Msg) Do Begin
  If(Msg[I]=#13)or(Msg[I]=#10)Then Begin
   TxWrapPara(Copy(Msg,St,I-St),Max);
   If(Msg[I]=#13)and(I<Length(Msg))and(Msg[I+1]=#10)Then Inc(I);
   St:=I+1;
  End;
  Inc(I);
 End;
 If St<=Length(Msg) Then TxWrapPara(Copy(Msg,St,255),Max);
 If TxCnt=0 Then TxAdd('');
End;

{ --- messages --- }

Procedure ShowDialog(Const Title, Msg: String);
Var Fr,Cl,W,H,I,Mx,A,K:LongInt;
Begin
 If TestMode Then Begin LogCom('  message : '+Title+' : '+Copy(Msg,1,60)); Exit; End;
 If Title='A propos' Then Begin
  { boite A propos : l'illustration de la version DOS et le texte }
  TxWrap(Msg,60);
  Mx:=34;
  For I:=0 To TxCnt-1 Do If Length(TxL[I])>Mx Then Mx:=Length(TxL[I]);
  W:=Mx*8+40;
  TxBan:=112;
  H:=TxBan+TxCnt*16+56;
  Fr:=PmOpenBox(DK_TEXT,'A propos de PhotoEditor',W,H,Cl);
  If Fr=0 Then Exit;
  Dummy:=PmButton(Cl,'OK',(W-88) Div 2,10,88,ID_POK,True);
  Dummy:=PmModal(Fr,WinWindowFromID(Cl,ID_POK),0);
  Exit;
 End;
 TxWrap(Msg,60);
 A:=LongInt(@TxtBuf);
 For I:=0 To TxCnt-1 Do Begin
  For K:=1 To Length(TxL[I]) Do Begin MemWrB(A,Ord(TxL[I][K])); Inc(A); End;
  If I<TxCnt-1 Then Begin MemWrB(A,10); Inc(A); End;
 End;
 MemWrB(A,0);
 Dummy:=WinMessageBox(HWND_DESKTOP,PmOwner,LongInt(@TxtBuf),OsZ(Title),0,
   MB_OK Or MB_INFORMATION Or MB_MOVEABLE);
 PmFocusBack;
 KeyH:=KeyT; PendScan:=0;
End;

Function YesNoDialog(Const Title, Msg: String): Boolean;
Var R:LongInt;
Begin
 YesNoDialog:=False;
 If TestMode Then Begin LogCom('  question : '+Title); Exit; End;
 PutZ(LongInt(@TxtBuf),Msg);
 R:=WinMessageBox(HWND_DESKTOP,PmOwner,LongInt(@TxtBuf),OsZ(Title),0,
   MB_YESNO Or MB_ICONQUESTION Or MB_MOVEABLE);
 YesNoDialog:=R=MBID_YES;
 PmFocusBack;
 KeyH:=KeyT; PendScan:=0;
End;

{ --- saisie --- }

Function PromptStr(Const Title, Prompt: String; Var Value: String): Boolean;
Var Fr,Cl,W,H,K:LongInt;
Begin
 PromptStr:=False;
 If TestMode Then Begin LogCom('  saisie : '+Title); Exit; End;
 InP1:=Prompt; InP2:='';
 If Length(InP1)>52 Then Begin
  K:=52;
  While(K>1)and(InP1[K]<>' ')Do Dec(K);
  InP2:=Copy(InP1,K+1,255);
  InP1:=Copy(InP1,1,K);
 End;
 W:=440; H:=118;
 If InP2<>'' Then H:=H+16;
 Fr:=PmOpenBox(DK_INPUT,Title,W,H,Cl);
 If Fr=0 Then Begin PromptStr:=False; Exit; End;
 InEf:=WinCreateWindow(Cl,WC_ENTRYFIELD,0,WS_VISIBLE Or WS_TABSTOP Or ES_AUTOSCROLL Or ES_MARGIN,
   12,44,W-24,20,Cl,HWND_TOP,ID_PEF,0,0);
 Dummy:=WinSendMsg(InEf,EM_SETTEXTLIMIT,60,0);
 Dummy:=WinSetWindowText(InEf,OsZ(Value));
 Dummy:=WinSendMsg(InEf,EM_SETSEL,Length(Value) Shl 16,0);
 Dummy:=PmButton(Cl,'OK',W-196,8,88,ID_POK,True);
 Dummy:=PmButton(Cl,'Annuler',W-100,8,88,ID_PCANCEL,False);
 InVal:=Value;
 If PmModal(Fr,InEf,InEf)=1 Then Begin
  Value:=Copy(InVal,1,60);
  PromptStr:=True;
 End
  Else PromptStr:=False;
End;

{ --- information sur le fichier : categories et donnees --- }

Procedure FiSave;
Var I:Integer;
    S:String;
Begin
 For I:=0 To FICats[FiCat].Count-1 Do
  If FICats[FiCat].Fields[I].Editable Then Begin
   S:=Copy(WinText(FiEf[I]),1,FI_VALUE_MAX);
   If S<>FICats[FiCat].Fields[I].Value Then Begin
    FICats[FiCat].Fields[I].Value:=S;
    FIDirty:=True;
   End;
  End;
End;

Procedure FiShow;
Var I:Integer;
Begin
 For I:=0 To FI_MAX_FIELDS-1 Do
  If I<FICats[FiCat].Count Then Begin
   Dummy:=WinSetWindowText(FiEf[I],OsZ(FICats[FiCat].Fields[I].Value));
   Dummy:=WinEnableWindow(FiEf[I],Ord(FICats[FiCat].Fields[I].Editable));
   Dummy:=WinSetWindowPos(FiEf[I],0,0,0,0,0,SWP_SHOW);
  End
   Else Dummy:=WinSetWindowPos(FiEf[I],0,0,0,0,0,SWP_HIDE);
 If PmLevel>0 Then Dummy:=WinInvalidateRect(DlgCl[PmLevel],0,0);
End;

Function FI_Run: Boolean;
Var Fr,Cl,W,H,I:LongInt;
Begin
 FI_Run:=False;
 If TestMode Then Exit;
 FI_GatherInfo;
 If(FICurCat<0)or(FICurCat>=FI_CAT_COUNT)Then FICurCat:=0;
 FiCat:=FICurCat;
 W:=600; H:=FI_MAX_FIELDS*22+56;
 Fr:=PmOpenBox(DK_INFO,'Information sur le fichier',W,H,Cl);
 If Fr=0 Then Begin FI_Run:=False; Exit; End;
 FiLb:=WinCreateWindow(Cl,WC_LISTBOX,0,WS_VISIBLE Or WS_TABSTOP,8,48,FI_LIST_W,H-56,Cl,HWND_TOP,ID_PCAT,0,0);
 For I:=0 To FI_CAT_COUNT-1 Do Dummy:=WinSendMsg(FiLb,LM_INSERTITEM,-1,OsZ(FICats[I].Name));
 For I:=0 To FI_MAX_FIELDS-1 Do
  FiEf[I]:=WinCreateWindow(Cl,WC_ENTRYFIELD,0,WS_VISIBLE Or WS_TABSTOP Or ES_AUTOSCROLL Or ES_MARGIN,
    FI_LIST_W+16+FI_FIELDLABEL_W,H-8-(I+1)*22+2,W-(FI_LIST_W+16+FI_FIELDLABEL_W)-10,20,Cl,HWND_TOP,ID_FIEF0+I,0,0);
 For I:=0 To FI_MAX_FIELDS-1 Do Dummy:=WinSendMsg(FiEf[I],EM_SETTEXTLIMIT,FI_VALUE_MAX,0);
 Dummy:=PmButton(Cl,'OK',W-196,10,88,ID_POK,True);
 Dummy:=PmButton(Cl,'Annuler',W-100,10,88,ID_PCANCEL,False);
 FiShow;
 Dummy:=WinSendMsg(FiLb,LM_SELECTITEM,FiCat,1);
 FIDirty:=False;
 If PmModal(Fr,FiLb,0)=1 Then FI_Run:=True
  Else Begin FI_Run:=False; FIDirty:=False; End;
 FICurCat:=FiCat;
End;

{ --- fichiers : ouvrir et enregistrer sous --- }

Procedure FdFill;
Var I:Integer;
    S:String;
Begin
 If FdSave Then FD_FilterIdx:=FD_SAVE_FILTERMAP[FD_SaveFilterIdx];
 FD_Scan;
 Dummy:=WinSendMsg(FdLb,LM_DELETEALL,0,0);
 FdN:=0;
 For I:=0 To FD_NDirs-1 Do Begin
  FdItem[FdN]:='['+FD_Dirs[I].Name+']'; Inc(FdN);
 End;
 For I:=0 To FD_NFiles-1 Do Begin
  FdItem[FdN]:=FD_Files[I].Name; Inc(FdN);
 End;
 For I:=0 To FdN-1 Do Begin
  S:=FdItem[I];
  If I>=FD_NDirs Then Begin
   While Length(S)<24 Do S:=S+' ';
   S:=S+FD_FmtSize(FD_Files[I-FD_NDirs].Size)+'  '+FD_FmtDate(FD_Files[I-FD_NDirs]);
  End;
  Dummy:=WinSendMsg(FdLb,LM_INSERTITEM,-1,OsZ(S));
 End;
 S:=FD_CurDir;
 If Length(S)>58 Then S:='...'+Copy(S,Length(S)-54,55);
 Dummy:=WinSetWindowText(FdDl,OsZ(S));
End;

Function FdTryDir(S:String):Boolean;
Begin
 FdTryDir:=False;
 If S='' Then Exit;
 If(Length(S)>3)and(S[Length(S)]='\')Then Delete(S,Length(S),1);
 {$I-} ChDir(S); {$I+}
 If IOResult=0 Then Begin
  FdTryDir:=True;
  FdMsg:='';
  FdFill;
  Dummy:=WinSetWindowText(FdEf,OsZ(''));
 End;
End;

Procedure FdStripExt(Var S:String);
Var E:String;
Begin
 E:=ExtractExt(S);
 If(E='.BMP')or(E='.DIB')or(E='.PSD')or(E='.GIF')or(E='.PNG')or
   (E='.JPG')or(E='.JPEG')or(E='.PCX')or(E='.TGA')or(E='.TIF')or(E='.TIFF')or
   (E='.PPM')Then
  S:=Copy(S,1,Length(S)-Length(E));
End;

{ choix du nom Sel : True si la boite est finie }
Function FdChoose(Sel:String):Boolean;
Var I:Integer;
    Cand,Ext,Curr:String;
Begin
 FdChoose:=False;
 While(Sel<>'')and(Sel[1]=' ')Do Delete(Sel,1,1);
 While(Sel<>'')and(Sel[Length(Sel)]=' ')Do Delete(Sel,Length(Sel),1);
 If Sel='' Then Exit;
 If(Sel[1]='[')and(Sel[Length(Sel)]=']')Then Begin
  If FdTryDir(Copy(Sel,2,Length(Sel)-2))Then ;
  Exit;
 End;
 For I:=0 To FD_NDirs-1 Do
  If UpperStr(FD_Dirs[I].Name)=UpperStr(Sel)Then
   If FdTryDir(Sel)Then Exit;
 If(Sel[Length(Sel)]='\')or(Sel[Length(Sel)]=':')Then Begin
  If Not FdTryDir(Sel)Then Begin
   FdMsg:='R'#130'pertoire introuvable : '+Sel;
   If PmLevel>0 Then Dummy:=WinInvalidateRect(DlgCl[PmLevel],0,0);
  End;
  Exit;
 End;
 Ext:='';
 If FdSave Then Begin
  Ext:=FD_SAVE_EXT[FD_SaveFilterIdx];
  If FD_MeshExportFormat>0 Then Begin
   Case FD_MeshExportFormat Of
    1:Ext:='.OBJ'; 2,3:Ext:='.STL'; 4:Ext:='.BMP'; 5:Ext:='.TGA'; 6:Ext:='.PPM';
   End;
   Curr:=ExtractExt(Sel);
   If Curr<>'' Then Delete(Sel,Length(Sel)-Length(Curr)+1,Length(Curr));
  End;
  Curr:=ExtractExt(Sel);
  If Curr='' Then Sel:=Sel+Ext
   Else If(Curr<>'.BMP')and(Curr<>'.DIB')and(Curr<>'.PSD')and(Curr<>'.TGA')and(Curr<>'.PPM')Then Begin
    FdStripExt(Sel);
    Sel:=Sel+Ext;
   End
   Else Ext:=Curr;
 End;
 If(Length(Sel)>=2)and(Sel[2]=':')Then Cand:=Sel
  Else If Sel[1]='\' Then Cand:=Sel
  Else Begin
   Cand:=FD_CurDir;
   If(Cand<>'')and(Cand[Length(Cand)]<>'\')Then Cand:=Cand+'\';
   Cand:=Cand+Sel;
  End;
 If FdSave Then Begin
  If((FD_MeshExportFormat=0)or(FD_MeshExportFormat>=4))and FileExistsLocal(Cand)Then
   If Not YesNoDialog('Confirmation','Le fichier existe d'#130'j'#133'. L'''#130'craser ?')Then Exit;
 End
  Else If Not FileExistsLocal(Cand)Then Begin
   FdMsg:='Fichier introuvable : '+Sel;
   If PmLevel>0 Then Dummy:=WinInvalidateRect(DlgCl[PmLevel],0,0);
   Exit;
  End;
 FdRes:=Cand;
 FdResExt:=Ext;
 FdChoose:=True;
End;

Function FdRun(Const Title:String;Save:Boolean;Var FN:String):Boolean;
Var Fr,Cl,W,H,I,N:LongInt;
    S,Bt:String;
Begin
 FdRun:=False;
 If TestMode Then Begin LogCom('  fichier : '+Title); Exit; End;
 FdSave:=Save;
 FdMsg:=''; FdRes:=''; FdResExt:='';
 W:=560; H:=340;
 Fr:=PmOpenBox(DK_FILE,Title,W,H,Cl);
 If Fr=0 Then Begin FdRun:=False; Exit; End;
 FdEf:=WinCreateWindow(Cl,WC_ENTRYFIELD,0,WS_VISIBLE Or WS_TABSTOP Or ES_AUTOSCROLL Or ES_MARGIN,
   12,H-50,W-24,20,Cl,HWND_TOP,ID_PEF,0,0);
 Dummy:=WinSendMsg(FdEf,EM_SETTEXTLIMIT,250,0);
 FdDl:=WinCreateWindow(Cl,WC_STATIC,0,WS_VISIBLE Or SS_TEXT,110,H-76,W-120,16,Cl,HWND_TOP,ID_PDIR,0,0);
 FdLb:=WinCreateWindow(Cl,WC_LISTBOX,0,WS_VISIBLE Or WS_TABSTOP,12,46,340,H-46-84,Cl,HWND_TOP,ID_PLIST,0,0);
 FdTy:=WinCreateWindow(Cl,WC_LISTBOX,0,WS_VISIBLE Or WS_TABSTOP,362,46,W-374,H-46-84,Cl,HWND_TOP,ID_PTYPES,0,0);
 If Save Then Begin
  If FD_MeshExportFormat>0 Then Begin
   Case FD_MeshExportFormat Of
    1:S:='OBJ Wavefront'; 4:S:='BMP 24 bits'; 5:S:='TGA 24 / 32 bits'; 6:S:='PPM RGB';
   Else S:='STL 3D';
   End;
   Dummy:=WinSendMsg(FdTy,LM_INSERTITEM,-1,OsZ(S));
   N:=1;
  End
   Else Begin
    For I:=0 To FD_SAVE_NUM-1 Do Dummy:=WinSendMsg(FdTy,LM_INSERTITEM,-1,OsZ(FD_SAVE_LABELS[I]));
    N:=FD_SAVE_NUM;
   End;
  Bt:='Enregistrer';
 End
  Else Begin
   If FD_ModelMode Then Begin
    Dummy:=WinSendMsg(FdTy,LM_INSERTITEM,-1,OsZ('Mod'#138'les OBJ / STL'));
    N:=1;
   End
    Else Begin
     For I:=0 To FD_NUM_FILTERS-1 Do Dummy:=WinSendMsg(FdTy,LM_INSERTITEM,-1,OsZ(FD_FILTER_LABELS[I]));
     N:=FD_NUM_FILTERS;
    End;
   Bt:='Ouvrir';
  End;
 Dummy:=PmButton(Cl,Bt,W-216,10,100,ID_POK,True);
 Dummy:=PmButton(Cl,'Annuler',W-108,10,96,ID_PCANCEL,False);
 FdFill;
 If Save And(FD_MeshExportFormat=0)Then I:=FD_SaveFilterIdx
  Else If Not Save And Not FD_ModelMode Then I:=FD_FilterIdx Else I:=0;
 If(I<0)or(I>=N)Then I:=0;
 Dummy:=WinSendMsg(FdTy,LM_SELECTITEM,I,1);
 S:='';
 If Save Then S:=FD_NameBuf;
 Dummy:=WinSetWindowText(FdEf,OsZ(S));
 Dummy:=WinSendMsg(FdEf,EM_SETSEL,Length(S) Shl 16,0);
 If(PmModal(Fr,FdEf,0)=1)and(FdRes<>'')Then Begin
  FN:=FdRes;
  FdRun:=True;
 End
  Else FdRun:=False;
End;

Function FD_Open(Const Title: String; Var FN: String): Boolean;
Begin
 FD_FilterIdx:=0;
 FD_NameBuf:='';
 FD_SelDir:=0; FD_SelFile:=0;
 FD_Open:=FdRun(Title,False,FN);
 MouseButtons:=0; OldMouseButtons:=0;
 DrawFullUI;
End;

Function FD_Save(Const Title: String; Var FN: String; Var SaveExt: String): Boolean;
Var Nm,E:String;
    Idx:Integer;
Begin
 SaveExt:='';
 FD_NameBuf:='';
 If FN<>'' Then Begin
  Nm:=FN;
  Idx:=Length(Nm);
  While(Idx>0)and(Nm[Idx]<>'\')and(Nm[Idx]<>'/')and(Nm[Idx]<>':')Do Dec(Idx);
  FD_NameBuf:=Copy(Nm,Idx+1,255);
 End;
 E:=ExtractExt(FD_NameBuf);
 If E='.PSD' Then FD_SaveFilterIdx:=1
  Else If E='.TGA' Then FD_SaveFilterIdx:=2
  Else If E='.PPM' Then FD_SaveFilterIdx:=3
  Else If(E='.BMP')or(E='.DIB')Then FD_SaveFilterIdx:=0;
 If(FD_SaveFilterIdx<0)or(FD_SaveFilterIdx>=FD_SAVE_NUM)Then FD_SaveFilterIdx:=0;
 FD_SelDir:=0; FD_SelFile:=0;
 If FdRun(Title,True,FN)Then Begin
  SaveExt:=FdResExt;
  FD_Save:=True;
 End
  Else FD_Save:=False;
 MouseButtons:=0; OldMouseButtons:=0;
 DrawFullUI;
End;

{ --- procedure commune des boites --- }

Function DlgProc(H,Msg,Mp1,Mp2:LongInt):LongInt;
Var Hps,L,K,I,Fl,Vk:LongInt;
    Rc:Array[0..3] of LongInt;
Begin
 DlgProc:=0;
 L:=PmLevelOf(H);
 If L=0 Then L:=PmLevel+1;
 K:=DlgK[L];
 Case Msg Of
  WM_PAINT:Begin
   Hps:=WinBeginPaint(H,0,0);
   Dummy:=WinQueryWindowRect(H,LongInt(@Rc));
   Dummy:=WinFillRect(Hps,LongInt(@Rc),CLR_PALEGRAY);
   Case K Of
    DK_INPUT:Begin
     PmText(Hps,Rc[3],12,8,InP1,CLR_BLACK,CLR_PALEGRAY);
     If InP2<>'' Then PmText(Hps,Rc[3],12,24,InP2,CLR_BLACK,CLR_PALEGRAY);
    End;
    DK_TEXT:Begin
     If TxBan>0 Then Begin
      GxSave;
      TargetAux(Rc[2],TxBan);
      SetFillStyle(SolidFill,7); Bar(0,0,Rc[2]-1,TxBan-1);
      AboutArt(Rc[2] Div 2,6);
      GxRestore;
      BlitAux(Hps,Rc[3],0,0,Rc[2],TxBan,0,0);
     End;
     For I:=0 To TxCnt-1 Do PmText(Hps,Rc[3],20,TxBan+4+I*16,TxL[I],CLR_BLACK,CLR_PALEGRAY);
    End;
    DK_FILE:Begin
     PmText(Hps,Rc[3],12,8,'Nom du fichier :',CLR_BLACK,CLR_PALEGRAY);
     PmText(Hps,Rc[3],12,60,'R'#130'pertoire :',CLR_BLACK,CLR_PALEGRAY);
     PmText(Hps,Rc[3],362,60,'Type de fichier :',CLR_BLACK,CLR_PALEGRAY);
     If FdMsg<>'' Then PmText(Hps,Rc[3],12,Rc[3]-34,FdMsg,CLR_BLACK,CLR_PALEGRAY);
    End;
    DK_INFO:Begin
     PmText(Hps,Rc[3],8,8,'Cat'#130'gories',CLR_BLACK,CLR_PALEGRAY);
     For I:=0 To FICats[FiCat].Count-1 Do
      PmText(Hps,Rc[3],FI_LIST_W+16,8+I*22+2,Copy(FICats[FiCat].Fields[I].Lbl,1,16),CLR_BLACK,CLR_PALEGRAY);
    End;
   End;
   Dummy:=WinEndPaint(Hps);
  End;
  WM_CONTROL:Begin
   I:=Lo16(Mp1);
   If(K=DK_FILE)and(I=ID_PLIST)Then Begin
    I:=WinSendMsg(FdLb,LM_QUERYSELECTION,-1,0);
    If(I>=0)and(I<FdN)Then Begin
     If Hi16(Mp1)=LN_ENTER Then Begin
      If FdChoose(FdItem[I])Then PmDone(1);
     End
      Else If(Hi16(Mp1)=LN_SELECT)and(FdItem[I][1]<>'[')Then
       Dummy:=WinSetWindowText(FdEf,OsZ(FdItem[I]));
    End;
   End
    Else If(K=DK_FILE)and(I=ID_PTYPES)and(Hi16(Mp1)=LN_SELECT)Then Begin
     I:=WinSendMsg(FdTy,LM_QUERYSELECTION,-1,0);
     If FdSave Then Begin
      If(FD_MeshExportFormat=0)and(I>=0)and(I<FD_SAVE_NUM)and(I<>FD_SaveFilterIdx)Then Begin
       FD_SaveFilterIdx:=I; FdFill;
      End;
     End
      Else If Not FD_ModelMode and(I>=0)and(I<FD_NUM_FILTERS)and(I<>FD_FilterIdx)Then Begin
       FD_FilterIdx:=I; FdFill;
      End;
    End
    Else If(K=DK_INFO)and(I=ID_PCAT)and(Hi16(Mp1)=LN_SELECT)Then Begin
     I:=WinSendMsg(FiLb,LM_QUERYSELECTION,-1,0);
     If(I>=0)and(I<FI_CAT_COUNT)and(I<>FiCat)Then Begin
      FiSave;
      FiCat:=I;
      FiShow;
     End;
    End;
  End;
  WM_COMMAND:Begin
   I:=Lo16(Mp1);
   If I=ID_PCANCEL Then PmDone(2)
    Else If I=ID_POK Then Begin
     Case K Of
      DK_FILE:If FdChoose(WinText(FdEf))Then PmDone(1);
      DK_INFO:Begin FiSave; PmDone(1); End;
     Else PmDone(1);
     End;
    End;
  End;
  WM_CHAR:Begin
   Fl:=Lo16(Mp1); Vk:=Hi16(Mp2);
   DlgProc:=1;
   If((Fl And KC_KEYUP)=0)and((Fl And KC_VIRTUALKEY)<>0)and((Vk=VK_ENTER)or(Vk=VK_NEWLINE))Then Begin
    Case K Of
     DK_FILE:Begin
      If WinQueryFocus(HWND_DESKTOP)=FdLb Then Begin
       I:=WinSendMsg(FdLb,LM_QUERYSELECTION,-1,0);
       If(I>=0)and(I<FdN)Then
        If FdChoose(FdItem[I])Then PmDone(1);
      End
       Else If FdChoose(WinText(FdEf))Then PmDone(1);
     End;
     DK_INFO:Begin FiSave; PmDone(1); End;
    Else PmDone(1);
    End;
   End
    Else If((Fl And KC_KEYUP)=0)and((Fl And KC_VIRTUALKEY)<>0)and(Vk=VK_ESC)Then PmDone(2)
    Else DlgProc:=WinDefWindowProc(H,Msg,Mp1,Mp2);
  End;
  WM_CLOSE:PmDone(2);
 Else
  DlgProc:=WinDefWindowProc(H,Msg,Mp1,Mp2);
 End;
End;

{ BGX1 MonsterBook : lignes descendantes, sans palette ni bourrage.
  Meme ordre RGB que PAINT.PAS. Le quatrieme octet est reserve. }
Function LoadBGX(Const Name:String):Boolean;
Var F:File;Header:Array[0..8] Of Byte;Row,Pixels:PByteArr;
 W,H,Bits,X,Y,I,Shift,R,G,B:Integer;V:Word;OldMode:Byte;
 RowSize,Size,Expected,Got,Offset,BitPos:LongInt;OK:Boolean;
Begin
 LoadBGX:=False;Row:=Nil;Pixels:=Nil;
 Assign(F,Name);OldMode:=FileMode;FileMode:=0;
 {$I-}Reset(F,1);{$I+}FileMode:=OldMode;
 If IOResult<>0 Then Exit;
 {$I-}BlockRead(F,Header,SizeOf(Header),Got);{$I+}
 OK:=(IOResult=0) And (Got=SizeOf(Header));
 If OK Then OK:=(Header[0]=Ord('B')) And (Header[1]=Ord('G')) And
  (Header[2]=Ord('X')) And (Header[3]=Ord('1'));
 If OK Then Begin
  Expected:=LongInt(Header[4])+LongInt(Header[5])*256;
  Size:=LongInt(Header[6])+LongInt(Header[7])*256;
  OK:=(Expected>=1) And (Expected<=4096) And (Size>=1) And (Size<=4096);
  If OK Then Begin W:=Expected;H:=Size;End;
 End;
 If OK Then Begin
  Bits:=Header[8];RowSize:=0;
  Case Bits Of
   1,2,4,8:RowSize:=(LongInt(W)*Bits+7) Div 8;
   15,16:RowSize:=LongInt(W)*2;
   24,32:RowSize:=LongInt(W)*(Bits Div 8);
  End;
  {$I-}Expected:=FileSize(F);{$I+}
  OK:=(IOResult=0) And (RowSize>0) And (Expected=9+RowSize*H);
 End;
 If OK Then Begin
  Size:=LongInt(W)*H;Row:=PByteArr(RotationAllocate(RowSize));
  Pixels:=PByteArr(RotationAllocate(Size));
  OK:=(Row<>Nil) And (Pixels<>Nil);
 End;
 If OK Then For Y:=0 To H-1 Do Begin
  {$I-}BlockRead(F,Row^,RowSize,Got);{$I+}
  OK:=(IOResult=0) And (Got=RowSize);
  If Not OK Then Break;
  For X:=0 To W-1 Do Begin
   Offset:=LongInt(Y)*W+X;
   Case Bits Of
    1,2,4,8:Begin
     BitPos:=LongInt(X)*Bits;Shift:=8-Bits-(BitPos And 7);
     I:=(Row^[BitPos Div 8] Shr Shift) And ((1 Shl Bits)-1);
     If Bits=1 Then Begin
      If I=1 Then I:=White Else I:=Black;
     End Else If I>=16 Then I:=BlurPalette(I,I,I,X,Y,False);
     Pixels^[Offset]:=I;
    End;
    15,16:Begin
     V:=Word(Row^[X*2]) Or (Word(Row^[X*2+1]) Shl 8);
     If Bits=15 Then Begin
      R:=((V Shr 10) And 31)*255 Div 31;
      G:=((V Shr 5) And 31)*255 Div 31;
     End Else Begin
      R:=((V Shr 11) And 31)*255 Div 31;
      G:=((V Shr 5) And 63)*255 Div 63;
     End;
     B:=(V And 31)*255 Div 31;
     Pixels^[Offset]:=BlurPalette(R,G,B,X,Y,False);
    End;
    24,32:Begin
     I:=X*(Bits Div 8);
     Pixels^[Offset]:=BlurPalette(Row^[I],Row^[I+1],Row^[I+2],X,Y,False);
    End;
   End;
  End;
 End;
 {$I-}Close(F);{$I+}If IOResult<>0 Then OK:=False;
 If Row<>Nil Then FreeMem(Row,RowSize);
 If Not OK Then Begin If Pixels<>Nil Then FreeMem(Pixels,Size);Exit;End;
 ClearUndoHistory;
 For I:=0 To MAX_LAYERS-1 Do FreeLayer(I);
 ImgW:=W;ImgH:=H;LayerCount:=1;ActiveLayer:=0;
 FillChar(Layers[0],SizeOf(TLayer),0);
 Layers[0].Used:=True;Layers[0].Visible:=True;Layers[0].Opacity:=100;
 Layers[0].Name:='Arriere-plan';Layers[0].Pixels:=Pixels;
 CurrentFileName:=Name;ImageModified:=False;SelectionActive:=False;
 ZoomLevel:=100;LoadBGX:=True;
End;

{ ARW TIFF CFA Bayer 2 x 2, bandes 8/16 bits non compressees. }
Type
 TARBytes=Array[0..134217727] Of Byte;
 PARBytes=^TARBytes;
 TDNEntry = Record Tag,Kind: Word; Count,Offset: LongInt; End;
 TDNState = Record
  Data,Raw,RGB: PARBytes;
  Size,RawSize,RGBSize,IFD: LongInt;
  Width,Height,OutWidth,OutHeight,Bits,Orientation,EntryCount: Integer;
  Little,Bad,CR2:Boolean;
  Black,White: Double;
  Pattern: Array[0..3] Of Byte;
  Neutral: Array[0..2] Of Double;
  Entries: Array[0..255] Of TDNEntry;
 End;
 PDNState = ^TDNState;

Function DNWord(Var D: TDNState; P: LongInt): Word;
Begin
 DNWord:=0; If D.Bad Then Exit;
 If (P<0) Or (P>D.Size-2) Then Begin D.Bad:=True; Exit; End;
 If D.Little Then DNWord:=Word(D.Data^[P]) Or (Word(D.Data^[P+1]) Shl 8)
 Else DNWord:=(Word(D.Data^[P]) Shl 8) Or D.Data^[P+1];
End;

Function DNLong(Var D: TDNState; P: LongInt): LongWord;
Var A,B: LongWord;
Begin
 A:=DNWord(D,P); B:=DNWord(D,P+2);
 If D.Little Then DNLong:=A Or (B Shl 16) Else DNLong:=(A Shl 16) Or B;
End;

Function DNFind(Var D: TDNState; Tag: Word): Integer;
Var I: Integer;
Begin
 DNFind:=-1; For I:=0 To D.EntryCount-1 Do If D.Entries[I].Tag=Tag Then Begin
   DNFind:=I; Exit; End;
End;

Function DNValue(Var D: TDNState; E: Integer; Index: LongInt): Double;
Var P,Step: LongInt; A,B: LongWord;
Begin
 DNValue:=0;
 If (E<0) Or (E>=D.EntryCount) Then Begin D.Bad:=True; Exit; End;
 With D.Entries[E] Do Begin
  If (Index<0) Or (Index>=Count) Then Begin D.Bad:=True; Exit; End;
  Case Kind Of 1,2,6,7: Step:=1; 3,8: Step:=2; 4,9,11: Step:=4; 5,10,12:
   Step:=8;
  Else Begin D.Bad:=True; Exit; End; End;
  P:=Offset+Index*Step;
  Case Kind Of
   1,2,7: DNValue:=D.Data^[P];
   3: DNValue:=DNWord(D,P);
   4: DNValue:=DNLong(D,P);
   5,10: Begin
    A:=DNLong(D,P); B:=DNLong(D,P+4);
    If B=0 Then Begin D.Bad:=True; Exit; End;
    If Kind=10 Then DNValue:=LongInt(A)/(LongInt(B)*1.0) Else
   DNValue:=A/(B*1.0);
   End;
  Else D.Bad:=True;
  End;
 End;
End;

Function DNScalar(Var D: TDNState; Tag: Word; Default: Double): Double;
Var E: Integer;
Begin
 E:=DNFind(D,Tag); DNScalar:=Default;
 If E>=0 Then Begin
  If D.Entries[E].Count<>1 Then D.Bad:=True Else DNScalar:=DNValue(D,E,0);
 End;
End;

Function DNDirectory(Var D: TDNState): Boolean;
Var N,I,J,K,Step: Integer; P,Bytes: LongInt; V: LongWord;
Begin
 DNDirectory:=False;
 If D.Size<8 Then Exit;
 D.Little:=(D.Data^[0]=73) And (D.Data^[1]=73);
 If Not D.Little And Not ((D.Data^[0]=77) And (D.Data^[1]=77)) Then Exit;
 If DNWord(D,2)<>42 Then Exit;
 V:=DNLong(D,4); If V>LongWord(D.Size-2) Then Exit; D.IFD:=V;
 If D.CR2 Then Begin
  If (D.Size<16) Or (D.IFD<16) Then Exit;
  If (D.Data^[8]<>Ord('C')) Or (D.Data^[9]<>Ord('R')) Or
   (D.Data^[10]<>2) Or (D.Data^[11]<>0) Then Exit;
  V:=DNLong(D,12);
  If (V<>0) And (V<>LongWord(D.IFD)) Then Exit;
 End;
 N:=DNWord(D,D.IFD);
 If (N<1) Or (N>256) Or (LongInt(N)*12+6>D.Size-D.IFD) Then Exit;
 If DNLong(D,D.IFD+2+LongInt(N)*12)<>0 Then Exit;
 D.EntryCount:=N;
 For I:=0 To N-1 Do Begin
  P:=D.IFD+2+LongInt(I)*12;
  With D.Entries[I] Do Begin
   Tag:=DNWord(D,P); Kind:=DNWord(D,P+2); V:=DNLong(D,P+4);
   If (V=0) Or (V>LongWord(D.Size)) Then Exit; Count:=V;
   For J:=0 To I-1 Do If D.Entries[J].Tag=Tag Then Exit;
   Case Kind Of 1,2,6,7: Step:=1; 3,8: Step:=2; 4,9,11,13: Step:=4; 5,10,12:
   Step:=8;
   Else Exit; End;
   If Count>D.Size Div Step Then Exit; Bytes:=Count*Step;
   If Bytes<=4 Then Offset:=P+8 Else Begin
    V:=DNLong(D,P+8); If V>LongWord(D.Size) Then Exit; Offset:=LongInt(V);
   End;
   If (Offset<0) Or (Offset>D.Size-Bytes) Then Exit;
  End;
 End;
 If Not D.CR2 Then Begin
  K:=DNFind(D,50706);If K<0 Then Exit;
  If (D.Entries[K].Kind<>1) Or (D.Entries[K].Count<>4) Or
   (DNValue(D,K,0)<>1) Then Exit;
 End;
 DNDirectory:=Not D.Bad;
End;

{ BMP2ARW.PAS choisit la couleur CFA avec l'indice de ligne BMP,
  dont la parite est opposee a la ligne de sortie lorsque la hauteur est paire.
  Ne corriger que le producteur identifie ; respecter les tags des autres TIFF.
   }
Function DNCloneRaw(Var D: TDNState; Const Producer: String): Boolean;
Var E,I: Integer; S: String;
Begin
 DNCloneRaw:=False; E:=DNFind(D,305); If E<0 Then Exit;
 If (D.Entries[E].Kind<>2) Or (D.Entries[E].Count<>18) Then Exit;
 S:=''; For I:=0 To 17 Do S:=S+Chr(D.Data^[D.Entries[E].Offset+I]);
 DNCloneRaw:=S='CloneDRAW '+Producer+#0;
End;

Function DNDecode(Var D: TDNState): Boolean;
Var E,F,I,J,X,Y,C,DX,DY,N,XX,YY,OX,OY,W,H,Value,Orientation: Integer;
    Rows,StripCount,Strip,Offset,Count,Needed,Pixel,P,Sum: LongInt;
    V,A: Double;
Begin
 DNDecode:=False;
 V:=DNScalar(D,256,0); If (V<1) Or (V>4096) Then Exit; D.Width:=Round(V);
 V:=DNScalar(D,257,0); If (V<1) Or (V>4096) Then Exit; D.Height:=Round(V);
 V:=DNScalar(D,258,0); If (V<>8) And (V<>16) Then Exit; D.Bits:=Round(V);
 If (DNScalar(D,259,1)<>1) Or (DNScalar(D,262,0)<>32803) Or
    (DNScalar(D,277,1)<>1) Or (DNScalar(D,284,1)<>1) Or
    (DNScalar(D,339,1)<>1) Or (DNScalar(D,50711,1)<>1) Or
    (DNScalar(D,266,1)<>1) Then Exit;
 V:=DNScalar(D,274,1); If (V<1) Or (V>8) Then Exit; D.Orientation:=Round(V);
 E:=DNFind(D,33421); If (E<0) Then Exit;
 If (D.Entries[E].Count<>2) Or (DNValue(D,E,0)<>2) Or (DNValue(D,E,1)<>2) Then
   Exit;
 E:=DNFind(D,33422); If E<0 Then Exit; If D.Entries[E].Count<>4 Then Exit;
 For I:=0 To 3 Do Begin V:=DNValue(D,E,I); If (V<0) Or (V>2) Then Exit;
   D.Pattern[I]:=Round(V); End;
 { Les quatre motifs Bayer RGB : rouge/bleu opposes et deux verts. }
 For C:=0 To 2 Do Begin
  N:=0; For I:=0 To 3 Do If D.Pattern[I]=C Then Inc(N);
  If ((C=1) And (N<>2)) Or ((C<>1) And (N<>1)) Then Exit;
 End;
 If D.Pattern[0]=1 Then Begin If D.Pattern[3]<>1 Then Exit; End
 Else If (D.Pattern[3]=1) Or (D.Pattern[0]=D.Pattern[3]) Then Exit;
 If ((D.Height And 1)=0) And
    ((D.CR2 And DNCloneRaw(D,'BMP2CR2')) Or
     (Not D.CR2 And DNCloneRaw(D,'BMP2ARW'))) Then Begin
  I:=D.Pattern[0]; D.Pattern[0]:=D.Pattern[2]; D.Pattern[2]:=I;
  I:=D.Pattern[1]; D.Pattern[1]:=D.Pattern[3]; D.Pattern[3]:=I;
 End;
 E:=DNFind(D,50710); If E>=0 Then Begin
  If D.Entries[E].Count<>3 Then Exit;
  For I:=0 To 2 Do If DNValue(D,E,I)<>I Then Exit;
 End;
 E:=DNFind(D,50721); If E>=0 Then Begin
  If D.Entries[E].Count<>9 Then Exit;
  For I:=0 To 8 Do Begin V:=DNValue(D,E,I); If I Mod 4=0 Then A:=1 Else A:=0; If
   Abs(V-A)>0.000001 Then Exit; End;
 End;
 For I:=0 To 2 Do D.Neutral[I]:=1;
 E:=DNFind(D,50728); If E>=0 Then Begin
  If D.Entries[E].Count<>3 Then Exit;
  For I:=0 To 2 Do Begin V:=DNValue(D,E,I); If (V<0.000001) Or (V>1000000) Then
   Exit; D.Neutral[I]:=V; End;
 End;
 D.Black:=DNScalar(D,50714,0); If D.Bits=8 Then V:=255 Else V:=65535;
 D.White:=DNScalar(D,50717,V);
 If (D.Black<0) Or (D.White>V) Or (D.White<=D.Black) Then Exit;
 V:=DNScalar(D,278,D.Height); If (V<1) Or (V>2147483647.0) Then Exit;
   Rows:=Round(V);
 StripCount:=(D.Height-1) Div Rows+1;
 E:=DNFind(D,273); F:=DNFind(D,279); If (E<0) Or (F<0) Then Exit;
 If (D.Entries[E].Count<>StripCount) Or (D.Entries[F].Count<>StripCount) Or
   D.Bad Then Exit;
 D.RawSize:=LongInt(D.Width)*D.Height*2;
   D.Raw:=PARBytes(RotationAllocate(D.RawSize)); If D.Raw=Nil Then Exit;
 For Strip:=0 To StripCount-1 Do Begin
  V:=DNValue(D,E,Strip); If (V<0) Or (V>D.Size) Then Exit; Offset:=Round(V);
  V:=DNValue(D,F,Strip); If (V<0) Or (V>D.Size-Offset) Then Exit;
   Count:=Round(V);
  Needed:=Rows; If Needed>D.Height-Strip*Rows Then Needed:=D.Height-Strip*Rows;
  Needed:=Needed*D.Width*(D.Bits Div 8); If Count<>Needed Then Exit;
  For Pixel:=0 To Needed Div (D.Bits Div 8)-1 Do Begin
   P:=Offset+Pixel*(D.Bits Div 8);
   If D.Bits=8 Then Value:=D.Data^[P] Else Begin
    { Word peut depasser Integer (mode TP). Copier les octets directement. }
    If D.Little Then Begin D.Raw^[(Strip*Rows*D.Width+Pixel)*2]:=D.Data^[P];
   D.Raw^[(Strip*Rows*D.Width+Pixel)*2+1]:=D.Data^[P+1]; End
    Else Begin D.Raw^[(Strip*Rows*D.Width+Pixel)*2]:=D.Data^[P+1];
   D.Raw^[(Strip*Rows*D.Width+Pixel)*2+1]:=D.Data^[P]; End;
   End;
   If D.Bits=8 Then Begin D.Raw^[(Strip*Rows*D.Width+Pixel)*2]:=Value;
   D.Raw^[(Strip*Rows*D.Width+Pixel)*2+1]:=0; End;
  End;
 End;
 W:=D.Width; H:=D.Height; Orientation:=D.Orientation;
 D.OutWidth:=W; D.OutHeight:=H; If Orientation>=5 Then Begin D.OutWidth:=H;
   D.OutHeight:=W; End;
 D.RGBSize:=LongInt(W)*H*3; D.RGB:=PARBytes(RotationAllocate(D.RGBSize)); If
   D.RGB=Nil Then Exit;
 For Y:=0 To H-1 Do For X:=0 To W-1 Do Begin
  OX:=X; OY:=Y;
  Case Orientation Of
   2: OX:=W-1-X; 3: Begin OX:=W-1-X; OY:=H-1-Y; End; 4: OY:=H-1-Y;
   5: Begin OX:=Y; OY:=X; End; 6: Begin OX:=H-1-Y; OY:=X; End;
   7: Begin OX:=H-1-Y; OY:=W-1-X; End; 8: Begin OX:=Y; OY:=W-1-X; End;
  End;
  For C:=0 To 2 Do Begin
   Sum:=0; N:=0;
   If D.Pattern[(Y And 1)*2+(X And 1)]=C Then Begin
    P:=(LongInt(Y)*W+X)*2; Sum:=LongInt(D.Raw^[P])+LongInt(D.Raw^[P+1])*256;
   N:=1;
   End Else For DY:=-1 To 1 Do For DX:=-1 To 1 Do Begin
    XX:=X+DX; YY:=Y+DY;
    If (XX>=0) And (XX<W) And (YY>=0) And (YY<H) Then
     If D.Pattern[(YY And 1)*2+(XX And 1)]=C Then Begin
      P:=(LongInt(YY)*W+XX)*2;
   Inc(Sum,LongInt(D.Raw^[P])+LongInt(D.Raw^[P+1])*256); Inc(N);
     End;
   End;
   V:=0; If N>0 Then V:=(Sum/(N*1.0)-D.Black)/(D.White-D.Black)/D.Neutral[C];
   If V<0 Then V:=0; If V>1 Then V:=1;
   D.RGB^[(LongInt(OY)*D.OutWidth+OX)*3+C]:=Round(V*255);
  End;
 End;
 DNDecode:=Not D.Bad;
End;

Function DNReadDirectory(Const Name: String; Var D: TDNState): Boolean;
Var F: File; OldMode: Byte; Bytes: LongInt; Failed: Boolean;
Begin
 DNReadDirectory:=False; Assign(F,Name); OldMode:=FileMode; FileMode:=0;
 {$I-}Reset(F,1);{$I+}FileMode:=OldMode; If IOResult<>0 Then Exit;
 {$I-}D.Size:=FileSize(F);{$I+}Failed:=IOResult<>0;
 If Not Failed And (D.Size>=8) And (D.Size<=134217728) Then Begin
  D.Data:=PARBytes(RotationAllocate(D.Size));
  If D.Data<>Nil Then Begin
   {$I-}BlockRead(F,D.Data^,D.Size,Bytes);{$I+}Failed:=(IOResult<>0) Or
   (Bytes<>D.Size); End Else Failed:=True;
 End Else Failed:=True;
 {$I-}Close(F);{$I+}If IOResult<>0 Then Failed:=True;
 If Failed Then Exit;
 DNReadDirectory:=DNDirectory(D);
End;

Function DNRead(Const Name: String; Var D: TDNState): Boolean;
Begin
 DNRead:=False;
 If DNReadDirectory(Name,D) Then DNRead:=DNDecode(D);
End;


Function LoadBayerRAW(Const Name:String;CR2:Boolean):Boolean;
Var D:PDNState;Pixels:PByteArr;Size,I,J:LongInt;K:Integer;
Begin
 LoadBayerRAW:=False;Pixels:=Nil;
 D:=PDNState(RotationAllocate(SizeOf(TDNState)));If D=Nil Then Exit;
 FillChar(D^,SizeOf(TDNState),0);D^.CR2:=CR2;
 If DNRead(Name,D^) Then Begin
  Size:=LongInt(D^.OutWidth)*D^.OutHeight;
  Pixels:=PByteArr(RotationAllocate(Size));
  If Pixels<>Nil Then Begin
   For I:=0 To Size-1 Do Begin
    J:=I*3;
    Pixels^[I]:=BlurPalette(D^.RGB^[J],D^.RGB^[J+1],D^.RGB^[J+2],
     0,0,False);
   End;
   ClearUndoHistory;
   For K:=0 To MAX_LAYERS-1 Do FreeLayer(K);
   ImgW:=D^.OutWidth;ImgH:=D^.OutHeight;LayerCount:=1;ActiveLayer:=0;
   FillChar(Layers[0],SizeOf(TLayer),0);
   Layers[0].Used:=True;Layers[0].Visible:=True;Layers[0].Opacity:=100;
   Layers[0].Name:='Arriere-plan';Layers[0].Pixels:=Pixels;
   CurrentFileName:=Name;ImageModified:=False;SelectionActive:=False;
   ZoomLevel:=100;LoadBayerRAW:=True;
  End;
 End;
 If D^.RGB<>Nil Then FreeMem(D^.RGB,D^.RGBSize);
 If D^.Raw<>Nil Then FreeMem(D^.Raw,D^.RawSize);
 If D^.Data<>Nil Then FreeMem(D^.Data,D^.Size);
 FreeMem(D,SizeOf(TDNState));
End;

Type
 TIBState = Record
  Data,RGB: PARBytes;
  Size,RGBSize,Position,Limit,RowSize,PixelStart: LongInt;
  Width,Height,Bits,Compression,PaletteCount: Integer;
  Palette:Array[0..255] Of Record R,G,B:Byte;End;
  Masks,Maximum: Array[0..3] Of LongWord;
  Shifts: Array[0..3] Of Integer;
  TopDown,Bad: Boolean;
 End;
 PIBState = ^TIBState;

Function IBWord(Var D: TIBState; P: LongInt): Word;
Begin
 IBWord:=0; If D.Bad Then Exit;
 If (P<0) Or (P>D.Size-2) Then Begin D.Bad:=True; Exit; End;
 IBWord:=Word(D.Data^[P]) Or (Word(D.Data^[P+1]) Shl 8);
End;

Function IBLong(Var D: TIBState; P: LongInt): LongWord;
Var A,B: LongWord;
Begin
 A:=IBWord(D,P); B:=IBWord(D,P+2); IBLong:=A Or (B Shl 16);
End;

Function IBByte(Var D: TIBState): Integer;
Begin
 IBByte:=0; If D.Bad Then Exit;
 If D.Position>=D.Limit Then Begin D.Bad:=True; Exit; End;
 IBByte:=D.Data^[D.Position]; Inc(D.Position);
End;

Procedure IBIndex(Var D: TIBState; X,Y,Index: Integer);
Var P: LongInt;
Begin
 If D.Bad Then Exit;
 If (X<0) Or (X>=D.Width) Or (Y<0) Or (Y>=D.Height) Or
    (Index<0) Or (Index>=D.PaletteCount) Then Begin
  D.Bad:=True; Exit;
 End;
 If Not D.TopDown Then Y:=D.Height-1-Y;
 P:=(LongInt(Y)*D.Width+X)*3;
 D.RGB^[P]:=D.Palette[Index].R;
 D.RGB^[P+1]:=D.Palette[Index].G;
 D.RGB^[P+2]:=D.Palette[Index].B;
End;

Function IBHeader(Var D: TIBState): Boolean;
Var Base,H,P,Offset,ImageSize,Height: LongInt;
    V,Mask,Used: LongWord; I,J,EntrySize: Integer; Wrapped: Boolean;
Begin
 IBHeader:=False; Base:=0; Offset:=0; Wrapped:=False;
 If D.Size<12 Then Exit;
 If IBWord(D,0)=$4D42 Then Begin
  If D.Size<26 Then Exit;
  Wrapped:=True; Base:=14; V:=IBLong(D,10);
  If V>LongWord(D.Size) Then Exit; Offset:=V;
 End;
 V:=IBLong(D,Base);
 If Not (V In [12,40,52,56,108,124]) Then Exit; H:=V;
 If H>D.Size-Base Then Exit;
 EntrySize:=4; ImageSize:=0;
 If H=12 Then Begin
  D.Width:=0; V:=IBWord(D,Base+4); If (V=0) Or (V>4096) Then Exit;
  D.Width:=V; V:=IBWord(D,Base+6); If (V=0) Or (V>4096) Then Exit;
  D.Height:=V; If IBWord(D,Base+8)<>1 Then Exit;
  D.Bits:=IBWord(D,Base+10); EntrySize:=3;
 End Else Begin
  V:=IBLong(D,Base+4); If (V=0) Or (V>4096) Then Exit;
  D.Width:=V; Height:=LongInt(IBLong(D,Base+8));
  If (Height=0) Or (Height< -4096) Or (Height>4096) Then Exit;
  D.TopDown:=Height<0; D.Height:=Abs(Height);
  If IBWord(D,Base+12)<>1 Then Exit;
  V:=IBWord(D,Base+14); If V>32 Then Exit; D.Bits:=V;
  V:=IBLong(D,Base+16); If V>6 Then Exit; D.Compression:=V;
  V:=IBLong(D,Base+20); If V>LongWord(D.Size) Then Exit;
  ImageSize:=V;
  If H=124 Then
   If (IBLong(D,Base+112)<>0) Or (IBLong(D,Base+116)<>0) Then Exit;
 End;
 If Not (D.Bits In [1,4,8,16,24,32]) Then Exit;
 Case D.Compression Of
  0: ;
  1: If (D.Bits<>8) Or D.TopDown Then Exit;
  2: If (D.Bits<>4) Or D.TopDown Then Exit;
  3,6: If Not (D.Bits In [16,32]) Then Exit;
 Else Exit; End;
 P:=Base+H;
 If D.Bits>=16 Then Begin
  If D.Bits=16 Then Begin
   D.Masks[0]:=$7C00; D.Masks[1]:=$03E0; D.Masks[2]:=$001F;
  End Else Begin
   D.Masks[0]:=$FF0000; D.Masks[1]:=$00FF00; D.Masks[2]:=$0000FF;
  End;
  If D.Compression In [3,6] Then Begin
   If H=40 Then Begin
    J:=3; If D.Compression=6 Then J:=4;
    If D.Size-P<J*4 Then Exit;
    For I:=0 To J-1 Do D.Masks[I]:=IBLong(D,P+I*4);
    Inc(P,J*4);
   End Else Begin
    For I:=0 To 2 Do D.Masks[I]:=IBLong(D,Base+40+I*4);
    If H>=56 Then D.Masks[3]:=IBLong(D,Base+52);
   End;
  End;
  If (D.Compression=6) And (D.Masks[3]=0) Then Exit;
  Used:=0;
  For I:=0 To 3 Do Begin
   Mask:=D.Masks[I]; If (I<3) And (Mask=0) Then Exit;
   If (D.Bits<32) And ((Mask Shr D.Bits)<>0) Then Exit;
   If (Used And Mask)<>0 Then Exit; Used:=Used Or Mask;
   If Mask<>0 Then Begin
    While (Mask And 1)=0 Do Begin
     Mask:=Mask Shr 1; Inc(D.Shifts[I]);
    End;
    D.Maximum[I]:=Mask;
    While (Mask And 1)<>0 Do Mask:=Mask Shr 1;
    If Mask<>0 Then Exit;
   End;
  End;
 End;
 If D.Bits<=8 Then Begin
  V:=0; If H<>12 Then V:=IBLong(D,Base+32);
  If V=0 Then V:=LongWord(1) Shl D.Bits;
  If V>LongWord(1 Shl D.Bits) Then Exit; D.PaletteCount:=V;
  If D.Size-P<D.PaletteCount*EntrySize Then Exit;
  For I:=0 To D.PaletteCount-1 Do Begin
   D.Palette[I].B:=D.Data^[P]; D.Palette[I].G:=D.Data^[P+1];
   D.Palette[I].R:=D.Data^[P+2]; Inc(P,EntrySize);
  End;
 End Else If H<>12 Then Begin
  V:=IBLong(D,Base+32); If V>256 Then Exit;
  If V>LongWord((D.Size-P) Div 4) Then Exit; Inc(P,LongInt(V)*4);
 End;
 If Wrapped Then Begin If Offset<P Then Exit; P:=Offset; End;
 D.PixelStart:=P; D.Position:=P; D.Limit:=D.Size;
 If ImageSize>0 Then Begin
  If ImageSize>D.Size-P Then Exit; D.Limit:=P+ImageSize;
 End;
 D.RowSize:=((LongInt(D.Width)*D.Bits+31) Div 32)*4;
 If D.Compression In [0,3,6] Then
  If D.RowSize>(D.Limit-P) Div D.Height Then Exit;
 If D.Bad Then Exit;
 D.RGBSize:=LongInt(D.Width)*D.Height*3;
 D.RGB:=PARBytes(RotationAllocate(D.RGBSize)); IBHeader:=D.RGB<>Nil;
End;

Function IBRLE(Var D: TIBState): Boolean;
Var X,Y,N,V,I,Index,Count,DX,DY: Integer; P: LongInt;
Begin
 IBRLE:=False; X:=0; Y:=0;
 For P:=0 To LongInt(D.Width)*D.Height-1 Do Begin
  D.RGB^[P*3]:=D.Palette[0].R;
  D.RGB^[P*3+1]:=D.Palette[0].G;
  D.RGB^[P*3+2]:=D.Palette[0].B;
 End;
 While Not D.Bad Do Begin
  N:=IBByte(D); V:=IBByte(D); If D.Bad Then Exit;
  If N>0 Then Begin
   If N>D.Width-X Then Exit;
   For I:=0 To N-1 Do Begin
    Index:=V;
    If D.Bits=4 Then Index:=(V Shr (4-((I And 1)*4))) And 15;
    IBIndex(D,X,Y,Index); Inc(X);
   End;
  End Else Case V Of
   0: Begin X:=0; Inc(Y); If Y>D.Height Then Exit; End;
   1: Begin IBRLE:=Not D.Bad; Exit; End;
   2: Begin
    DX:=IBByte(D); DY:=IBByte(D);
    If (DX>=D.Width-X) Or (DY>=D.Height-Y) Then Exit;
    Inc(X,DX); Inc(Y,DY);
   End;
  Else
   N:=V; If N>D.Width-X Then Exit;
   Count:=N; If D.Bits=4 Then Count:=(N+1) Div 2;
   For I:=0 To N-1 Do Begin
    If (D.Bits=8) Or ((I And 1)=0) Then V:=IBByte(D);
    Index:=V;
    If D.Bits=4 Then Index:=(V Shr (4-((I And 1)*4))) And 15;
    IBIndex(D,X,Y,Index); Inc(X);
   End;
   If Odd(Count) Then IBByte(D);
  End;
 End;
End;

Function IBRaster(Var D: TIBState): Boolean;
Var P,N,Dest: LongInt; X,Y,YY,I,Index,A: Integer; V: LongWord;
    Color: Array[0..2] Of Integer;
Begin
 IBRaster:=False;
 If D.Compression In [1,2] Then Begin IBRaster:=IBRLE(D); Exit; End;
 For Y:=0 To D.Height-1 Do For X:=0 To D.Width-1 Do Begin
  P:=D.PixelStart+LongInt(Y)*D.RowSize;
  If D.Bits<=8 Then Begin
   If D.Bits=8 Then Index:=D.Data^[P+X]
   Else Index:=(D.Data^[P+(LongInt(X)*D.Bits) Div 8] Shr
    (8-D.Bits-((X*D.Bits) And 7))) And ((1 Shl D.Bits)-1);
   IBIndex(D,X,Y,Index); If D.Bad Then Exit;
  End Else Begin
   Inc(P,LongInt(X)*(D.Bits Div 8)); V:=0;
   For I:=0 To D.Bits Div 8-1 Do
    V:=V Or (LongWord(D.Data^[P+I]) Shl (I*8));
   For I:=0 To 2 Do
    Color[I]:=Round(((V And D.Masks[I]) Shr D.Shifts[I])/
     (D.Maximum[I]*1.0)*255);
   A:=255;
   If D.Masks[3]<>0 Then
    A:=Round(((V And D.Masks[3]) Shr D.Shifts[3])/
     (D.Maximum[3]*1.0)*255);
   YY:=Y; If Not D.TopDown Then YY:=D.Height-1-Y;
   Dest:=(LongInt(YY)*D.Width+X)*3;
   For I:=0 To 2 Do Begin
    N:=LongInt(Color[I])*A+LongInt(255)*(255-A)+127;
    D.RGB^[Dest+I]:=N Div 255;
   End;
  End;
 End;
 IBRaster:=Not D.Bad;
End;

Type
 TCUState = Record
  Data,RGB: PARBytes;
  Size,RGBSize: LongInt;
  Width,Height,Bits,HotX,HotY,Count: Integer;
  Transparent,Icon,PNG:Boolean;
  Offset,ResourceSize:LongInt;
 End;
 PCUState = ^TCUState;

Function CUWord(Const D: TCUState; P: LongInt): Word;
Begin
 CUWord:=Word(D.Data^[P]) Or (Word(D.Data^[P+1]) Shl 8);
End;

Function CULong(Const D: TCUState; P: LongInt): LongWord;
Begin
 CULong:=LongWord(CUWord(D,P)) Or (LongWord(CUWord(D,P+2)) Shl 16);
End;

Function CUDIB(Var D: TCUState; Offset,Size: LongInt): Boolean;
Var B: PIBState; H,MaskStart,MaskRow,P,Dest: LongInt;
    X,Y,YY,I: Integer; Alpha,HaveMask: Boolean;
Begin
 CUDIB:=False; B:=PIBState(RotationAllocate(SizeOf(TIBState)));
 If B=Nil Then Exit; FillChar(B^,SizeOf(B^),0);
 B^.Size:=Size; B^.Data:=PARBytes(RotationAllocate(Size));
 If B^.Data<>Nil Then Begin
  Move(D.Data^[Offset],B^.Data^,Size); H:=IBLong(B^,0);
  If H=12 Then Begin
   B^.Data^[6]:=(D.Height And 255);
   B^.Data^[7]:=(D.Height Shr 8);
  End Else Begin
   H:=LongInt(IBLong(B^,8));
   If H<0 Then H:=-D.Height Else H:=D.Height;
   Move(H,B^.Data^[8],4);
   H:=0; Move(H,B^.Data^[20],4);
  End;
  If IBHeader(B^) Then Begin
   MaskStart:=B^.PixelStart+B^.RowSize*B^.Height;
   MaskRow:=((LongInt(D.Width)+31) Div 32)*4;
   HaveMask:=MaskRow*D.Height<=Size-MaskStart;
   Alpha:=B^.Masks[3]<>0;
   If (B^.Bits=32) And (B^.Compression=0) Then Begin
    For Y:=0 To D.Height-1 Do For X:=0 To D.Width-1 Do
     If B^.Data^[B^.PixelStart+LongInt(Y)*B^.RowSize+X*4+3]<>0
      Then Alpha:=True;
    If Not HaveMask Then Alpha:=True;
    If Alpha Then Begin
     B^.Masks[3]:=$FF000000; B^.Shifts[3]:=24;
     B^.Maximum[3]:=255;
    End;
   End;
   If (HaveMask Or Alpha) And (HaveMask Or (Size=MaskStart)) And
      IBRaster(B^) Then Begin
    D.Transparent:=False;
    If Alpha Then Begin
     For Y:=0 To D.Height-1 Do For X:=0 To D.Width-1 Do Begin
      P:=B^.PixelStart+LongInt(Y)*B^.RowSize+
       LongInt(X)*(B^.Bits Div 8); H:=0;
      For I:=0 To B^.Bits Div 8-1 Do
       H:=H Or (LongInt(B^.Data^[P+I]) Shl (I*8));
      If (LongWord(H) And B^.Masks[3])<>B^.Masks[3] Then
       D.Transparent:=True;
     End;
    End Else For Y:=0 To D.Height-1 Do For X:=0 To D.Width-1 Do
     If ((B^.Data^[MaskStart+LongInt(Y)*MaskRow+X Div 8] Shr
         (7-(X And 7))) And 1)<>0 Then Begin
      YY:=Y; If Not B^.TopDown Then YY:=D.Height-1-Y;
      Dest:=(LongInt(YY)*D.Width+X)*3;
      For I:=0 To 2 Do
       If D.Icon Then B^.RGB^[Dest+I]:=255
       Else B^.RGB^[Dest+I]:=255-B^.RGB^[Dest+I];
      D.Transparent:=True;
     End;
    D.RGB:=B^.RGB; D.RGBSize:=B^.RGBSize; B^.RGB:=Nil;
    CUDIB:=True;
   End;
  End;
 End;
 If B^.RGB<>Nil Then FreeMem(B^.RGB,B^.RGBSize);
 If B^.Data<>Nil Then FreeMem(B^.Data,B^.Size);
 FreeMem(B,SizeOf(TIBState));
End;

Function CUBE(Const D:TCUState;P:LongInt):LongWord;
Var I:Integer;V:LongWord;
Begin
 V:=0;For I:=0 To 3 Do V:=(V Shl 8) Or D.Data^[P+I];CUBE:=V;
End;

Function CUContainer(Const Name: String; Var D: TCUState;
                     Icon: Boolean): Boolean;
Const PNG_SIGNATURE:Array[0..7] Of Byte=($89,$50,$4E,$47,$0D,$0A,$1A,$0A);
Var F: File; OldMode: Byte; Bytes,P,Offset,Size,BestOffset,BestSize: LongInt;
    W,H,Bits,HX,HY,I,J: Integer; V,Header,Area,BestArea: LongWord;
    Failed,PNG,BestPNG,Usable: Boolean;
Begin
 CUContainer:=False; D.Icon:=Icon; Assign(F,Name); OldMode:=FileMode;
 FileMode:=0;
 {$I-}Reset(F,1);{$I+}FileMode:=OldMode; If IOResult<>0 Then Exit;
 {$I-}D.Size:=FileSize(F);{$I+}Failed:=IOResult<>0;
 If Not Failed And (D.Size>=22) And (D.Size<=134217728) Then Begin
  D.Data:=PARBytes(RotationAllocate(D.Size));
  If D.Data<>Nil Then Begin
   {$I-}BlockRead(F,D.Data^,D.Size,Bytes);{$I+}
   Failed:=(IOResult<>0) Or (Bytes<>D.Size);
  End Else Failed:=True;
 End Else Failed:=True;
 {$I-}Close(F);{$I+}If IOResult<>0 Then Failed:=True;
 If Failed Then Exit;
 If CUWord(D,0)<>0 Then Exit;
 If Icon Then Begin If CUWord(D,2)<>1 Then Exit; End
 Else If CUWord(D,2)<>2 Then Exit;
 D.Count:=CUWord(D,4);
 If (D.Count<1) Or (D.Count>256) Then Exit;
 If LongInt(D.Count)*16>D.Size-6 Then Exit;
 BestOffset:=0; BestSize:=0; BestArea:=0; BestPNG:=False;
 For I:=0 To D.Count-1 Do Begin
  P:=6+LongInt(I)*16; If D.Data^[P+3]<>0 Then Exit;
  HX:=0; HY:=0;
  If Icon Then Begin
   If CUWord(D,P+4)>1 Then Exit;
   V:=CUWord(D,P+6);
   If Not (V In [0,1,4,8,16,24,32]) Then Exit;
  End Else Begin
   V:=CUWord(D,P+4); If V>4095 Then Exit; HX:=V;
   V:=CUWord(D,P+6); If V>4095 Then Exit; HY:=V;
  End;
  V:=CULong(D,P+8); If (V<12) Or (V>LongWord(D.Size)) Then Exit;
  Size:=V; V:=CULong(D,P+12);
  If (V<LongWord(6+D.Count*16)) Or
     (V>LongWord(D.Size-Size)) Then Exit; Offset:=V;
  PNG:=True;
  For J:=0 To 7 Do If D.Data^[Offset+J]<>PNG_SIGNATURE[J]
   Then PNG:=False;
  Usable:=True; Bits:=0; W:=0; H:=0;
  If PNG Then Begin
   If (Size<33) Or (CUBE(D,Offset+12)<>$49484452) Then Exit;
   V:=CUBE(D,Offset+16); If (V=0) Or (V>4096) Then Exit;
   W:=V; V:=CUBE(D,Offset+20);
   If (V=0) Or (V>4096) Then Exit; H:=V; Bits:=32;
  End Else Begin
   Header:=CULong(D,Offset);
   If Header=12 Then Begin
    W:=CUWord(D,Offset+4); V:=CUWord(D,Offset+6);
    Bits:=CUWord(D,Offset+10);
   End Else If Header In [40,52,56,108,124] Then Begin
    If Header>LongWord(Size) Then Exit;
    V:=CULong(D,Offset+4); If (V=0) Or (V>4096) Then Exit;
    W:=V; Bits:=CUWord(D,Offset+14);
    Usable:=CULong(D,Offset+16) In [0,3,6];
    V:=CULong(D,Offset+8);
    If LongInt(V)<0 Then V:=LongWord(-LongInt(V));
   End Else Begin Usable:=False; V:=0; End;
   If Usable Then Begin
    If (W<1) Or (W>4096) Or (V=0) Or (V>8192) Or
       ((V And 1)<>0) Then Exit; H:=V Div 2;
    If Not (Bits In [1,4,8,16,24,32]) Then Usable:=False;
   End;
  End;
  If Usable Then Begin
   If (D.Data^[P]<>0) And (D.Data^[P]<>W) Then Exit;
   If (D.Data^[P+1]<>0) And (D.Data^[P+1]<>H) Then Exit;
   If ((D.Data^[P]=0) And (W<256)) Or
      ((D.Data^[P+1]=0) And (H<256)) Then Exit;
   If (HX>=W) Or (HY>=H) Then Exit;
   Area:=LongWord(W)*H;
   If (Area>BestArea) Or ((Area=BestArea) And (Bits>D.Bits)) Then
   Begin
    BestArea:=Area; BestOffset:=Offset; BestSize:=Size; BestPNG:=PNG;
    D.Width:=W; D.Height:=H; D.Bits:=Bits; D.HotX:=HX; D.HotY:=HY;
   End;
  End;
 End;
 If BestOffset=0 Then Exit;
 D.PNG:=BestPNG;D.Offset:=BestOffset;D.ResourceSize:=BestSize;
 If BestPNG Then CUContainer:=True
 Else CUContainer:=CUDIB(D,BestOffset,BestSize);
End;

Function LoadCUR(Const Name:String):Boolean;
Var D:PCUState;Pixels:PByteArr;Size,I,J:LongInt;K:Integer;
Begin
 LoadCUR:=False;Pixels:=Nil;
 D:=PCUState(RotationAllocate(SizeOf(TCUState)));If D=Nil Then Exit;
 FillChar(D^,SizeOf(TCUState),0);
 If CUContainer(Name,D^,False) Then Begin
  If D^.PNG Then LoadCUR:=LoadPNGImage(Name,False,D^.Offset,D^.ResourceSize)
  Else Begin
  Size:=LongInt(D^.Width)*D^.Height;
  Pixels:=PByteArr(RotationAllocate(Size));
  If Pixels<>Nil Then Begin
   For I:=0 To Size-1 Do Begin
    J:=I*3;
    Pixels^[I]:=BlurPalette(D^.RGB^[J],D^.RGB^[J+1],D^.RGB^[J+2],
     0,0,False);
   End;
   ClearUndoHistory;
   For K:=0 To MAX_LAYERS-1 Do FreeLayer(K);
   ImgW:=D^.Width;ImgH:=D^.Height;LayerCount:=1;ActiveLayer:=0;
   FillChar(Layers[0],SizeOf(TLayer),0);
   Layers[0].Used:=True;Layers[0].Visible:=True;Layers[0].Opacity:=100;
   Layers[0].Name:='Arriere-plan';Layers[0].Pixels:=Pixels;
   CurrentFileName:=Name;ImageModified:=False;SelectionActive:=False;
   ZoomLevel:=100;LoadCUR:=True;
  End;
 End;
 End;
 If D^.RGB<>Nil Then FreeMem(D^.RGB,D^.RGBSize);
 If D^.Data<>Nil Then FreeMem(D^.Data,D^.Size);
 FreeMem(D,SizeOf(TCUState));
End;


Function LoadFileByExt(Const FN: String; Var ErrMsg: String): Boolean;
Var Ext: String;Loaded:Boolean;
Begin
 Loaded := False;
 Loaded:=False;ErrMsg := '';
 Ext := ExtractExt(FN);
 If (Ext='.BMP') Or (Ext='.DIB') Then Loaded := LoadBMP(FN)
 Else If Ext='.GIF' Then Loaded := LoadGIF(FN)
 Else If (Ext='.JPG') Or (Ext='.JPEG') Then Loaded := LoadJPEG(FN)
 Else If Ext='.PNG' Then Loaded := LoadPNG(FN)
 Else If Ext='.APNG' Then Loaded := LoadAPNG(FN)
 Else If Ext='.ARW' Then Loaded:=LoadBayerRAW(FN,False)
 Else If Ext='.CR2' Then Loaded:=LoadBayerRAW(FN,True)
 Else If Ext='.CUR' Then Loaded:=LoadCUR(FN)
 Else If Ext='.BGX' Then Loaded := LoadBGX(FN)
 Else If Ext='.PCX' Then Loaded := LoadPCX(FN)
 Else If Ext='.PSD' Then Loaded := LoadPSD(FN)
 Else If (Ext='.TGA') Or (Ext='.TIF') Or (Ext='.TIFF') Then
  ErrMsg := 'Le decodage '+Ext+' n est pas encore implemente.'
 Else
  ErrMsg := 'Extension '+Ext+' non reconnue.';
 If Loaded And (Ext<>'.BMP') And (Ext<>'.DIB') Then ImageDPI:=72;
 If Loaded Then Begin WorkingPath.Count:=0;WorkingPath.Closed:=False;End;
 LoadFileByExt:=Loaded;
End;

Procedure OpenFileAction;
Var FN, ErrMsg: String; Loaded: Boolean;
Begin
 FN := '';
 If FD_Open('Ouvrir un fichier', FN) Then Begin
  Loaded := LoadFileByExt(FN, ErrMsg);
  If Loaded Then Begin
   FI_ResetMetadata;
   FI_LoadSidecar(FN);
  End Else If ErrMsg<>'' Then
   ShowDialog('Format', ErrMsg)
  Else
   ShowDialog('Erreur', 'Impossible de charger : '+FN);
 End;
End;

Function ImportBMPAsLayer(Const FileName: String): Boolean;
Var
 F: File;
 FH: TBMPFileHeader;
 IH: TBMPInfoHeader;
 BytesRead: Word;
 RowSize, X, Y, SrcY, DstY, I, Best, NewIdx: Integer;
 SrcW, SrcH: Integer;
 RowBuf: Array[0..4095] of Byte;
 R, G, B: Byte;
 DR, DG, DB, Dist, BestDist: LongInt;
 BMPPal: Array[0..255] of TRGBQuad;
 PalRemap: Array[0..255] of Byte;
 PaletteEntries: Integer;
 V: Byte;
 BitPos: Integer;
 ByteVal: Byte;
 LayerName: String;
Begin
 ImportBMPAsLayer := False;
 If LayerCount>=MAX_LAYERS Then Begin
  ShowDialog('Importer', 'Nombre maximum de calques atteint.');
  Exit;
 End;
 Assign(F, FileName);
 {$I-} Reset(F, 1); {$I+}
 If IOResult<>0 Then Exit;
 BlockRead(F, FH, SizeOf(FH), BytesRead);
 If (BytesRead<>SizeOf(FH)) Or (FH.bfType<>BMP_SIGNATURE) Then Begin Close(F); Exit; End;
 BlockRead(F, IH, SizeOf(IH), BytesRead);
 If BytesRead<>SizeOf(IH) Then Begin Close(F); Exit; End;

 SrcW := IH.biWidth;
 SrcH := Abs(IH.biHeight);
 RowSize := ((LongInt(SrcW) * IH.biBitCount + 31) Div 32) * 4;

 If IH.biBitCount<=8 Then Begin
  If IH.biClrUsed>0 Then PaletteEntries := IH.biClrUsed
                    Else PaletteEntries := 1 Shl IH.biBitCount;
  BlockRead(F, BMPPal, PaletteEntries*4, BytesRead);
  For X:=0 To PaletteEntries-1 Do Begin
   Best := 0; BestDist := MaxLongInt;
   For I:=0 To 15 Do Begin
    DR := LongInt(BMPPal[X].Red) - VGA_R[I];
    DG := LongInt(BMPPal[X].Green) - VGA_G[I];
    DB := LongInt(BMPPal[X].Blue) - VGA_B[I];
    Dist := DR*DR + DG*DG + DB*DB;
    If Dist<BestDist Then Begin BestDist:=Dist; Best:=I; End;
   End;
   PalRemap[X] := Byte(Best);
  End;
  For X:=PaletteEntries To 255 Do PalRemap[X]:=0;
 End;

 Seek(F, FH.bfOffBits);

 NewIdx := LayerCount;
 LayerName := 'Import';
 AllocLayer(NewIdx, LayerName, True);
 Inc(LayerCount);
 ActiveLayer := NewIdx;

 For Y:=0 To SrcH-1 Do Begin
  If IH.biHeight<0 Then SrcY := Y Else SrcY := SrcH-1-Y;
  BlockRead(F, RowBuf, RowSize, BytesRead);
  If BytesRead<>RowSize Then Break;
  DstY := SrcY;
  If (DstY<0) Or (DstY>=ImgH) Then Continue;
  For X:=0 To SrcW-1 Do Begin
   If X>=ImgW Then Break;
   V := 0;
   Case IH.biBitCount Of
    1: Begin
     ByteVal := RowBuf[X Div 8];
     BitPos := 7 - (X Mod 8);
     V := PalRemap[(ByteVal Shr BitPos) And 1];
    End;
    4: Begin
     ByteVal := RowBuf[X Div 2];
     If (X And 1)=0 Then V := PalRemap[(ByteVal Shr 4) And 15]
                    Else V := PalRemap[ByteVal And 15];
    End;
    8: V := PalRemap[RowBuf[X]];
    24: Begin
     B := RowBuf[X*3]; G := RowBuf[X*3+1]; R := RowBuf[X*3+2];
     Best := 0; BestDist := MaxLongInt;
     For I:=0 To 15 Do Begin
      DR := LongInt(R) - VGA_R[I];
      DG := LongInt(G) - VGA_G[I];
      DB := LongInt(B) - VGA_B[I];
      Dist := DR*DR + DG*DG + DB*DB;
      If Dist<BestDist Then Begin BestDist:=Dist; Best:=I; End;
     End;
     V := Byte(Best);
    End;
   End;
   SetLayerPixel(NewIdx, X, DstY, V);
  End;
 End;

 Close(F);
 ImageModified := True;
 ImportBMPAsLayer := True;
End;

Procedure ImportAction;
Var FN: String;
Begin
 FN := '';
 If FD_Open('Importer un fichier', FN) Then Begin
  If Not ImportBMPAsLayer(FN) Then
   ShowDialog('Erreur', 'Echec de l import : '+FN);
 End;
End;

Function SaveByExt(Const FN: String): Boolean;
Var Ext: String;
Begin
 Ext := ExtractExt(FN);
 If Ext = '.PSD' Then SaveByExt := SavePSD(FN)
 Else If Ext = '.TGA' Then SaveByExt := SaveTGA24(FN)
 Else If Ext = '.PPM' Then SaveByExt := SavePPM(FN)
 Else SaveByExt := SaveBMP24(FN);
End;

Procedure SaveAsAction;
Var FN, SaveExt: String;
Begin
 FN := CurrentFileName;
 If FN='' Then FN := 'image.bmp';
 If FD_Save('Enregistrer sous', FN, SaveExt) Then Begin
  If SaveByExt(FN) Then Begin
   CurrentFileName := FN;
   ImageModified := False;
   FI_SaveSidecar(FN);
  End Else
   ShowDialog('Erreur', 'Echec de sauvegarde.');
 End;
End;

Procedure SaveAction;
Begin
 If CurrentFileName='' Then SaveAsAction
 Else If SaveByExt(CurrentFileName) Then Begin
  ImageModified := False;
  FI_SaveSidecar(CurrentFileName);
 End
 Else ShowDialog('Erreur', 'Echec de sauvegarde.');
End;

Procedure SelectAll;
Begin
 SelectionActive := True;
 SelectionRect.L := 0; SelectionRect.T := 0;
 SelectionRect.R := ImgW-1; SelectionRect.B := ImgH-1;
End;

Procedure Deselect;
Begin SelectionActive := False; End;

Procedure CloseAction;
Var K: Integer;
Begin
 If ImageModified Then
  ShowDialog('Fermer', 'Document modifie - changements perdus.');
 For K := 0 To MAX_LAYERS-1 Do
  If Layers[K].Used Then FreeLayer(K);
 LayerCount := 0; ActiveLayer := 0;
 ImgW := 800; ImgH := 600;
 AllocLayer(0, 'Arriere-plan', False);
 LayerCount := 1; ActiveLayer := 0;
 CurrentFileName := '';
 ImageModified := False;
End;

Procedure CloseAllAction;
Begin
 CloseAction;
End;

Procedure RevertAction;
Begin
 If CurrentFileName='' Then Begin
  ShowDialog('Revenir', 'Aucun fichier de reference.'); Exit;
 End;
 ShowDialog('Revenir', 'Rechargement depuis : '+CurrentFileName);
End;

Procedure OpenAsAction;
Begin
 OpenFileAction;
End;

Procedure OpenRecentAction;
Begin
 If CurrentFileName='' Then
  ShowDialog('Ouvrir recent', 'Aucun fichier recent.')
 Else
  ShowDialog('Ouvrir recent', CurrentFileName);
End;

Procedure ExportAction;
Var FN, SaveExt, BaseName: String;
    DotPos, I: Integer;
Begin
 { Pre-fill the export name from current document, swapping to .PNG-like
   suggestion is overkill; reuse current name with .TGA as a Photoshop-ish
   default for "Export As". The format dropdown lets the user pick BMP,
   PSD, TGA or PPM. }
 FN := CurrentFileName;
 If FN = '' Then BaseName := 'image'
 Else Begin
  BaseName := FN;
  DotPos := 0;
  For I := Length(BaseName) DownTo 1 Do
   If BaseName[I] = '.' Then Begin DotPos := I; Break; End
   Else If (BaseName[I] = '\') Or (BaseName[I] = '/') Or (BaseName[I] = ':') Then Break;
  If DotPos > 0 Then BaseName := Copy(BaseName, 1, DotPos-1);
 End;
 FN := BaseName + '.TGA';
 FD_SaveFilterIdx := 2;  { default to TGA in the export dialog }
 If FD_Save('Exporter sous', FN, SaveExt) Then Begin
  If SaveByExt(FN) Then
   ShowDialog('Exporter', 'Image exportee : '+FN)
  Else
   ShowDialog('Erreur', 'Echec de l export : '+FN);
 End;
 { Restore default save filter to BMP so Save As is unaffected }
 FD_SaveFilterIdx := 0;
End;

Procedure GenerateAction;
Var I, J, Count, Failed, DotPos: Integer;
    SavedVis: Array[0..MAX_LAYERS-1] of Boolean;
    Ext, LayerName, OutDir, OutPath, BaseDir, DocBase, Msg, NumStr: String;
Begin
 { Photoshop "Image Assets" generator : tout calque dont le nom se termine
   par une extension d'image reconnue (.BMP/.DIB/.PSD/.TGA/.PPM) est
   exporte comme actif individuel dans <document>-assets\. }

 If CurrentFileName <> '' Then Begin
  BaseDir := '';
  DocBase := CurrentFileName;
  For J := Length(DocBase) DownTo 1 Do
   If (DocBase[J]='\') Or (DocBase[J]='/') Or (DocBase[J]=':') Then Begin
    BaseDir := Copy(DocBase, 1, J);
    DocBase := Copy(DocBase, J+1, 255);
    Break;
   End;
  DotPos := 0;
  For J := Length(DocBase) DownTo 1 Do
   If DocBase[J] = '.' Then Begin DotPos := J; Break; End;
  If DotPos > 0 Then DocBase := Copy(DocBase, 1, DotPos-1);
  If DocBase = '' Then DocBase := 'image';
  OutDir := BaseDir + DocBase + '-assets';
 End Else
  OutDir := 'image-assets';

 {$I-} MkDir(OutDir); {$I+}
 If IOResult <> 0 Then ;  { ignore : repertoire deja existant }

 For I := 0 To MAX_LAYERS-1 Do SavedVis[I] := Layers[I].Visible;

 Count := 0;
 Failed := 0;
 For I := 0 To LayerCount-1 Do Begin
  If Not Layers[I].Used Then Continue;
  LayerName := Layers[I].Name;
  Ext := ExtractExt(LayerName);
  If (Ext='.BMP') Or (Ext='.DIB') Or (Ext='.PSD') Or
     (Ext='.TGA') Or (Ext='.PPM') Then Begin
   For J := 0 To MAX_LAYERS-1 Do Layers[J].Visible := False;
   Layers[I].Visible := True;
   OutPath := OutDir + '\' + LayerName;
   If SaveByExt(OutPath) Then Inc(Count) Else Inc(Failed);
  End;
 End;

 For I := 0 To MAX_LAYERS-1 Do Layers[I].Visible := SavedVis[I];

 If (Count = 0) And (Failed = 0) Then
  Msg := 'Aucun calque ne porte un nom se terminant par une extension '+
         'd image reconnue. Renommez vos calques avec un suffixe '+
         '.BMP, .PSD, .TGA, .PPM ou .DIB pour generer des actifs.'
 Else Begin
  Str(Count, NumStr);
  Msg := NumStr + ' actif(s) genere(s) dans ' + OutDir;
  If Failed > 0 Then Begin
   Str(Failed, NumStr);
   Msg := Msg + #13#10 + NumStr + ' echec(s) d ecriture.';
  End;
 End;

 ShowDialog('Generer', Msg);
End;

Procedure ScriptsAction;
Const
 MAX_ERRS = 8;
Var
 ScriptFN, Line, Verb, Arg, ErrMsg, Summary, NumStr: String;
 F: Text;
 LineNo, Executed, Errs, I, V, NewIdx, NumCol: Integer;
 ErrLines: Array[0..MAX_ERRS-1] of Integer;
 Ok: Boolean;

 Procedure NoteError(Ln: Integer);
 Begin
  If Errs < MAX_ERRS Then ErrLines[Errs] := Ln;
  Inc(Errs);
 End;

 Function UpCaseStr(Const S: String): String;
 Var II: Integer; T: String;
 Begin
  T := S;
  For II := 1 To Length(T) Do
   If (T[II]>='a') And (T[II]<='z') Then T[II] := Chr(Ord(T[II]) - 32);
  UpCaseStr := T;
 End;

 Procedure SplitVerbArg(Const Src: String; Var Vrb, A: String);
 Var P, II: Integer;
 Begin
  Vrb := ''; A := '';
  II := 1;
  While (II <= Length(Src)) And ((Src[II]=' ') Or (Src[II]=#9)) Do Inc(II);
  P := II;
  While (P <= Length(Src)) And (Src[P]<>' ') And (Src[P]<>#9) Do Inc(P);
  Vrb := UpCaseStr(Copy(Src, II, P-II));
  While (P <= Length(Src)) And ((Src[P]=' ') Or (Src[P]=#9)) Do Inc(P);
  A := Copy(Src, P, Length(Src) - P + 1);
  { trim trailing whitespace }
  While (Length(A) > 0) And ((A[Length(A)]=' ') Or (A[Length(A)]=#9) Or
        (A[Length(A)]=#13) Or (A[Length(A)]=#10)) Do
   A := Copy(A, 1, Length(A)-1);
 End;

 Function ParseInt(Const S: String; Var N: Integer): Boolean;
 Var Code: Integer;
 Begin
  Val(S, N, Code);
  ParseInt := Code = 0;
 End;

Begin
 ScriptFN := '';
 If Not FD_Open('Executer un script (.PSP)', ScriptFN) Then Exit;

 Assign(F, ScriptFN);
 {$I-} Reset(F); {$I+}
 If IOResult <> 0 Then Begin
  ShowDialog('Scripts', 'Impossible d ouvrir le script : '+ScriptFN);
  Exit;
 End;

 LineNo := 0;
 Executed := 0;
 Errs := 0;

 While Not Eof(F) Do Begin
  ReadLn(F, Line);
  Inc(LineNo);
  { trim leading whitespace }
  While (Length(Line)>0) And ((Line[1]=' ') Or (Line[1]=#9)) Do Line := Copy(Line, 2, 255);
  If Line = '' Then Continue;
  If (Line[1] = '#') Or (Line[1] = ';') Then Continue;
  If (Length(Line) >= 2) And (Line[1]='/') And (Line[2]='/') Then Continue;

  SplitVerbArg(Line, Verb, Arg);
  If Verb = '' Then Continue;

  Ok := True;
  If Verb = 'OPEN' Then Begin
   Ok := LoadFileByExt(Arg, ErrMsg);
  End
  Else If Verb = 'SAVE' Then Begin
   If Arg = '' Then Begin
    If CurrentFileName = '' Then Ok := False
    Else Ok := SaveByExt(CurrentFileName);
   End Else Begin
    Ok := SaveByExt(Arg);
    If Ok Then Begin CurrentFileName := Arg; ImageModified := False; End;
   End;
  End
  Else If Verb = 'EXPORT' Then Begin
   If Arg = '' Then Ok := False Else Ok := SaveByExt(Arg);
  End
  Else If Verb = 'NEW' Then Begin
   NewImage;
  End
  Else If Verb = 'FILL' Then Begin
   If Not ParseInt(Arg, V) Then Ok := False
   Else If (V<0) Or (V>15) Then Ok := False
   Else Begin
    PushUndo;
    For NumCol := 0 To ImgH-1 Do
     For I := 0 To ImgW-1 Do
      SetLayerPixel(ActiveLayer, I, NumCol, Byte(V));
    ImageModified := True;
   End;
  End
  Else If Verb = 'FLIPH' Then FlipH
  Else If Verb = 'FLIPV' Then FlipV
  Else If Verb = 'ROTATE' Then Begin
   If UpCaseStr(Arg) = 'CW' Then RotateLayer90(True)
   Else If UpCaseStr(Arg) = 'CCW' Then RotateLayer90(False)
   Else Ok := False;
  End
  Else If Verb = 'INVERT'   Then FilterInvert
  Else If Verb = 'GRAY'     Then FilterGray
  Else If Verb = 'BLUR'     Then FilterBlur
  Else If Verb = 'SHARPEN'  Then FilterSharpen
  Else If Verb = 'BRIGHTER' Then FilterBrighter
  Else If Verb = 'DARKER'   Then FilterDarker
  Else If Verb = 'LAYER' Then Begin
   If LayerCount >= MAX_LAYERS Then Ok := False
   Else Begin
    NewIdx := LayerCount;
    If Arg = '' Then Arg := 'Calque';
    AllocLayer(NewIdx, Arg, True);
    Inc(LayerCount);
    ActiveLayer := NewIdx;
   End;
  End
  Else If Verb = 'ACTIVE' Then Begin
   If Not ParseInt(Arg, V) Then Ok := False
   Else If (V<0) Or (V>=LayerCount) Or (Not Layers[V].Used) Then Ok := False
   Else ActiveLayer := V;
  End
  Else If Verb = 'VISIBLE' Then Begin
   If Not ParseInt(Arg, V) Then Ok := False
   Else If (ActiveLayer<0) Or (Not Layers[ActiveLayer].Used) Then Ok := False
   Else Layers[ActiveLayer].Visible := V <> 0;
  End
  Else If Verb = 'ECHO' Then Begin
   ShowDialog('Script', Arg);
  End
  Else Ok := False;

  If Ok Then Inc(Executed) Else NoteError(LineNo);
 End;
 Close(F);

 Str(Executed, NumStr);
 Summary := NumStr + ' commande(s) executee(s)';
 If Errs > 0 Then Begin
  Str(Errs, NumStr);
  Summary := Summary + ', ' + NumStr + ' erreur(s)';
  Summary := Summary + ' (lignes:';
  For I := 0 To Errs-1 Do Begin
   If I >= MAX_ERRS Then Break;
   Str(ErrLines[I], NumStr);
   Summary := Summary + ' ' + NumStr;
  End;
  If Errs > MAX_ERRS Then Summary := Summary + ' ...';
  Summary := Summary + ').';
 End Else
  Summary := Summary + '.';

 ShowDialog('Scripts', Summary);
End;

Procedure AutomateAction;
Begin
 ShowDialog('Automatiser', 'Automatisation non implementee.');
End;

Procedure FileInfoAction;
Begin
 If FI_Run Then
  If FIDirty Then ImageModified := True;
End;

Procedure PrintAction;
Begin
 ShowDialog('Imprimer', 'Impression non implementee.');
End;

Procedure PrintOneCopyAction;
Begin
 ShowDialog('Imprimer une copie', 'Impression non implementee.');
End;

Procedure RotationDialog;
Var X,Y,W,H,Angle,NW,NH,MX,MY,MB,Previous,I,Code:Integer;
 Clockwise,Expand,AllLayers,Transparent,Dirty,Done,Drag,ReplaceText:Boolean;
 Edit,Message:String;K,E:Char;C,S,V,DX,DY,A:Double;
 Procedure SetAngle(Value:Integer);
 Var T:String;
 Begin
  Angle:=Max(0,Min(3600,Value));Str(Angle/10:0:1,T);Edit:=T;
  ReplaceText:=True;Message:='';Dirty:=True;
 End;
 Procedure ResetSettings;
 Begin
  Clockwise:=True;Expand:=True;AllLayers:=True;Transparent:=True;
  SetAngle(0);
 End;
 Function ValidAngle:Boolean;
 Var T:String;J:Integer;
 Begin
  T:=Edit;For J:=1 To Length(T) Do If T[J]=',' Then T[J]:='.';
  Val(T,V,Code);ValidAngle:=(Code=0) And (V>=0) And (V<=360);
  If (Code=0) And (V>=0) And (V<=360) Then Angle:=Round(V*10);
 End;
 Function Hit(L,T,R,B:Integer):Boolean;
 Begin Hit:=(MX>=X+L) And (MX<=X+R) And (MY>=Y+T) And (MY<=Y+B);End;
 Procedure Button(L,T,BW:Integer;Const Text:String);
 Begin
  HostButton(X+L,Y+T,X+L+BW,Y+T+24,Text,False);
 End;
 Procedure Option(L,T:Integer;Checked:Boolean;Const Text:String);
 Begin
  HostCheck(X+L,Y+T,Text,Checked);
 End;
 Procedure Draw;
 Var J,PX,PY,SX,SY,CX,CY,TX,TY,Radius:Integer;
     Scale:Double;Color:Byte;Text:String;
 Begin
  HideMouseCursor;FillRect(X,Y,X+W,Y+H,LightGray);
  DrawBevel(X,Y,X+W,Y+H,True);
  FillRect(X+3,Y+3,X+W-3,Y+26,Blue);SetColor(White);
  OutTextXY(X+12,Y+10,'Rotation de l''image - angle precis');
  SetColor(Black);
  CX:=X+126;CY:=Y+139;Radius:=72;
  SetFillStyle(SolidFill,White);FillEllipse(CX,CY,Radius,Radius);
  SetColor(DarkGray);Circle(CX,CY,Radius);
  For J:=0 To 71 Do Begin
   A:=J*Pi/36;
   TX:=Round(Sin(A)*(Radius+4));TY:=Round(-Cos(A)*(Radius+4));
   PX:=Round(Sin(A)*(Radius+8));PY:=Round(-Cos(A)*(Radius+8));
   If J Mod 3=0 Then Begin PX:=Round(Sin(A)*(Radius+13));
    PY:=Round(-Cos(A)*(Radius+13));End;
   Line(CX+TX,CY+TY,CX+PX,CY+PY);
  End;
  OutTextXY(CX-4,CY-101,'0');OutTextXY(CX+93,CY-3,'90');
  OutTextXY(CX-12,CY+94,'180');OutTextXY(CX-111,CY-3,'270');
  A:=Angle*Pi/1800;PX:=CX+Round(Sin(A)*60);PY:=CY-Round(Cos(A)*60);
  SetColor(Blue);SetLineStyle(SolidLn,0,ThickWidth);Line(CX,CY,PX,PY);
  SetLineStyle(SolidLn,0,NormWidth);SetFillStyle(SolidFill,Blue);
  FillEllipse(PX,PY,6,6);SetColor(Black);
  OutTextXY(CX-24,CY+20,Edit+' deg');
  Button(20,244,32,'-');Button(213,244,32,'+');
  FillRect(X+62,Y+244,X+203,Y+268,White);
  Rectangle(X+62,Y+244,X+203,Y+268);
  OutTextXY(X+70,Y+252,Edit+' deg');
  For J:=0 To 3 Do Button(20+J*58,278,52,IntToStr(J*90));
  RotationSize(Angle,Clockwise,Expand,NW,NH);
  RotationBasis(Angle,Clockwise,C,S);
  Scale:=Min(280000 Div Max(1,NW),184000 Div Max(1,NH))/1000;
  If Scale<=0 Then Scale:=0.001;
  For PY:=0 To 199 Do For PX:=0 To 299 Do Begin
   TX:=Trunc((PX-149.5)/Scale+(NW-1)/2+0.5+65536)-65536;
   TY:=Trunc((PY-99.5)/Scale+(NH-1)/2+0.5+65536)-65536;
   Color:=LightGray;If ((PX Div 8+PY Div 8) And 1)=0 Then Color:=White;
   If (TX>=0) And (TY>=0) And (TX<NW) And (TY<NH) Then Begin
    RotationSource(TX,TY,NW,NH,C,S,SX,SY);
    If (SX>=0) And (SY>=0) And (SX<ImgW) And (SY<ImgH) Then Begin
     If AllLayers Then Color:=Composite(SX,SY)
      Else Color:=GetLayerPixel(ActiveLayer,SX,SY);
     If Color=255 Then Begin
      Color:=LightGray;
      If ((PX Div 8+PY Div 8) And 1)=0 Then Color:=White;
     End;
    End Else If Not Transparent Then Color:=BgColor;
   End;
   PutPixel(X+290+PX,Y+58+PY,Color);
  End;
  SetColor(Black);Rectangle(X+289,Y+57,X+590,Y+258);
  OutTextXY(X+290,Y+39,'Apercu - pixels au plus proche');
  If Clockwise Then Option(290,278,True,'Sens horaire (S)')
   Else Option(290,278,False,'Sens antihoraire (S)');
  Option(290,300,Expand,'Agrandir le cadre (F)');
  If AllLayers Then Option(290,322,True,'Tous les calques (L)')
   Else Option(290,322,False,'Calque actif uniquement (L)');
  If Transparent Then Option(290,344,True,'Fond transparent (T)')
   Else Option(290,344,False,'Couleur de fond (T)');
  OutTextXY(X+20,Y+315,'Source : '+IntToStr(ImgW)+' x '+IntToStr(ImgH));
  OutTextXY(X+20,Y+333,'Sortie : '+IntToStr(NW)+' x '+IntToStr(NH));
  Str(LongInt(NW)*NH/1024:0:1,Text);
  OutTextXY(X+20,Y+351,Text+' Ko par calque');
  If (NW>4096) Or (NH>4096) Then Message:='Limite : 4096 pixels par axe.';
  If Message<>'' Then SetColor(Red);
  If Message<>'' Then OutTextXY(X+20,Y+374,Message)
  Else OutTextXY(X+20,Y+374,
   'Fleches : 1 deg. Haut/Bas : 0.1 deg. Entree : appliquer.');
  Button(20,394,120,'Reinitialiser');Button(350,394,110,'Annuler');
  Button(480,394,110,'Appliquer');
  ShowMouseCursor;Dirty:=False;
 End;
 Procedure Apply;
 Begin
  If Not ValidAngle Then Begin
   Message:='Angle attendu : 0 a 360 degres.';Dirty:=True;Exit;
  End;
  If ApplyRotation(Angle,Clockwise,Expand,AllLayers,Transparent) Then
   Done:=True
  Else Begin
  Message:='Rotation impossible : taille ou memoire.';Dirty:=True;End;
 End;
 Procedure Dial;
 Begin
  DX:=MX-(X+126);DY:=MY-(Y+139);
  If Abs(DX)+Abs(DY)<4 Then Exit;
  If DY=0 Then Begin If DX>0 Then A:=90 Else A:=270;End
  Else Begin
   A:=ArcTan(DX/-DY)*180/Pi;
   If DY>0 Then A:=A+180;If A<0 Then A:=A+360;
  End;
  SetAngle(Round(A*10));
 End;
Begin
 ResetToolTip;MenuActive:=False;W:=620;H:=428;
 X:=(ScreenWidth-W) Div 2;Y:=(ScreenHeight-H) Div 2;HostOpen(X,Y,W,H);
 Angle:=0;Edit:='0.0';Message:='';Clockwise:=True;Expand:=True;
 AllLayers:=True;Transparent:=True;Dirty:=True;Done:=False;
 ReplaceText:=True;Drag:=False;GetMouseStateLocal(MX,MY,Previous);
 Repeat
  If Dirty Then Draw;
  GetMouseStateLocal(MX,MY,MB);
  If ((MB And 1)<>0) And ((Previous And 1)=0) Then Begin
   If Hit(35,48,216,230) Then Begin Drag:=True;Dial;End
   Else If Hit(62,244,203,268) Then ReplaceText:=True
   Else If Hit(20,244,52,268) Then SetAngle(Angle-10)
   Else If Hit(213,244,245,268) Then SetAngle(Angle+10)
   Else If Hit(20,278,245,302) Then Begin
    I:=(MX-X-20) Div 58;If I<=3 Then SetAngle(I*900);
   End Else If Hit(290,278,600,290) Then Begin
    Clockwise:=Not Clockwise;Dirty:=True;
   End Else If Hit(290,300,600,312) Then Begin
    Expand:=Not Expand;Message:='';Dirty:=True;
   End Else If Hit(290,322,600,334) Then Begin
    AllLayers:=Not AllLayers;Dirty:=True;
   End Else If Hit(290,344,600,356) Then Begin
    Transparent:=Not Transparent;Dirty:=True;
   End Else If Hit(20,394,140,418) Then ResetSettings
   Else If Hit(350,394,460,418) Then Done:=True
   Else If Hit(480,394,590,418) Then Apply;
  End;
  If Drag And ((MB And 1)<>0) Then Dial;
  If (MB And 1)=0 Then Drag:=False;Previous:=MB;
  If KeyPressed Then Begin
   K:=ReadKey;
   If K=#0 Then Begin
    E:=ReadKey;
    Case E Of
     #75:SetAngle(Angle-10);#77:SetAngle(Angle+10);
     #72:SetAngle(Angle+1);#80:SetAngle(Angle-1);
     #71:SetAngle(0);#79:SetAngle(3600);
     #73:SetAngle(Angle+900);#81:SetAngle(Angle-900);
    End;
   End Else Case K Of
    #27:Done:=True;#13:Apply;
    #8:Begin
     If ReplaceText Then Edit:='' Else Delete(Edit,Length(Edit),1);
     ReplaceText:=False;Dirty:=True;
    End;
    '0'..'9','.',',':Begin
     If ReplaceText Then Edit:='';ReplaceText:=False;
     If Length(Edit)<8 Then Edit:=Edit+K;
     If ValidAngle Then Message:='' Else Message:='Angle invalide (0..360).';
     Dirty:=True;
    End;
    'r','R':ResetSettings;
    's','S':Begin Clockwise:=Not Clockwise;Dirty:=True;End;
    'f','F':Begin Expand:=Not Expand;Message:='';Dirty:=True;End;
    'l','L':Begin AllLayers:=Not AllLayers;Dirty:=True;End;
    't','T':Begin Transparent:=Not Transparent;Dirty:=True;End;
   End;
  End;
  Delay(10);
 Until Done;
 GetMouseStateLocal(MouseX,MouseY,MouseButtons);
 OldMouseButtons:=MouseButtons;Drawing:=False;HostClose;DrawFullUI;
End;

Procedure ImageSizeDialog;
Var X,Y,W,H,NW,NH,Field,PixelUnit,DocUnit,Method,MX,MY,MB,Previous,
 I,Code,BaseW,BaseH:Integer;DPI,BaseDPI,V,TW,TH,TD:Double;
 LockRatio,Resample,ScaleBrush,Dirty,Done,ReplaceText,Before,Valid:Boolean;
 Texts:Array[0..4] Of String;Message:String;K,E:Char;
 Function Decimal(Value:Double):String;
 Var T:String;
 Begin Str(Value:0:2,T);Decimal:=T;End;
 Function UnitFactor:Double;
 Begin
  Case DocUnit Of 0:UnitFactor:=2.54;1:UnitFactor:=25.4;
   Else UnitFactor:=1;End;
 End;
 Function UnitName:String;
 Begin Case DocUnit Of 0:UnitName:='cm';1:UnitName:='mm';Else
 UnitName:='pouces';End;End;
 Procedure Sync(Keep:Integer);
 Begin
  If PixelUnit=0 Then Begin
   If Keep<>0 Then Texts[0]:=IntToStr(NW);
   If Keep<>1 Then Texts[1]:=IntToStr(NH);
  End Else Begin
   If Keep<>0 Then Texts[0]:=Decimal(NW*100.0/ImgW);
   If Keep<>1 Then Texts[1]:=Decimal(NH*100.0/ImgH);
  End;
  If Keep<>2 Then Texts[2]:=Decimal(DPI);
  If Keep<>3 Then Texts[3]:=Decimal(NW/DPI*UnitFactor);
  If Keep<>4 Then Texts[4]:=Decimal(NH/DPI*UnitFactor);
  Dirty:=True;
 End;
 Procedure Focus(N:Integer);
 Begin
  Field:=N;ReplaceText:=True;BaseW:=NW;BaseH:=NH;BaseDPI:=DPI;
 End;
 Procedure Reset;
 Begin
  NW:=ImgW;NH:=ImgH;DPI:=ImageDPI;LockRatio:=True;Resample:=True;
  ScaleBrush:=False;Method:=2;PixelUnit:=0;DocUnit:=0;
  Before:=False;Message:='';Valid:=True;Sync(-1);Focus(0);
 End;
 Procedure Change;
 Var T:String;J:Integer;
 Begin
  T:=Texts[Field];For J:=1 To Length(T) Do If T[J]=',' Then T[J]:='.';
  Val(T,V,Code);Valid:=(Code=0) And (V>0);Dirty:=True;
  If Not Valid Then Begin Message:='Valeur positive attendue.';Exit;End;
  TW:=NW;TH:=NH;TD:=DPI;
  Case Field Of
   0,1:Begin
    If Not Resample Then Begin
    Valid:=False;Message:='Pixels verrouilles.';Exit;End;
    If Field=0 Then Begin
     TW:=V;If PixelUnit=1 Then TW:=ImgW*V/100;
     If LockRatio Then TH:=TW*ImgH/ImgW;
    End Else Begin
     TH:=V;If PixelUnit=1 Then TH:=ImgH*V/100;
     If LockRatio Then TW:=TH*ImgW/ImgH;
    End;
   End;
   2:Begin
    TD:=V;
    If Resample Then Begin TW:=BaseW*TD/BaseDPI;TH:=BaseH*TD/BaseDPI;End;
   End;
   3,4:Begin
    If Resample Then Begin
     If Field=3 Then Begin
      TW:=V/UnitFactor*DPI;If LockRatio Then TH:=TW*ImgH/ImgW;
     End Else Begin
      TH:=V/UnitFactor*DPI;If LockRatio Then TW:=TH*ImgW/ImgH;
     End;
    End Else If Field=3 Then TD:=ImgW*UnitFactor/V
     Else TD:=ImgH*UnitFactor/V;
   End;
  End;
  Valid:=(TW>=0.5) And (TH>=0.5) And (TW<4096.5) And (TH<4096.5)
   And (TD>=1) And (TD<=9600);
  If Not Valid Then Begin
   Message:='Pixels : 1..4096, ppp : 1..9600.';Exit;
  End;
  NW:=Max(1,Round(TW));NH:=Max(1,Round(TH));DPI:=TD;
  Message:='';Sync(Field);
 End;
 Function Hit(L,T,R,B:Integer):Boolean;
 Begin Hit:=(MX>=X+L) And (MX<=X+R) And (MY>=Y+T) And (MY<=Y+B);End;
 Procedure Button(L,T,BW:Integer;Const Caption:String);
 Begin
  HostButton(X+L,Y+T,X+L+BW,Y+T+24,Caption,False);
 End;
 Procedure Option(T:Integer;Checked:Boolean;Const Caption:String);
 Begin
  HostCheck(X+302,Y+T,Caption,Checked);
 End;
 Function MethodName:String;
 Begin
  Case Method Of
   0:MethodName:='Au plus proche';1:MethodName:='Bilineaire';
   2:MethodName:='Bicubique';3:MethodName:='Bicubique plus lisse';
   Else MethodName:='Bicubique plus net';
  End;
 End;
 Procedure Draw;
 Var J,T,PX,PY,OX,OY,PW,PH,LCount:Integer;Scale,SX,SY:Double;
     Color:Byte;S:String;
 Begin
  HideMouseCursor;FillRect(X,Y,X+W,Y+H,LightGray);
  DrawBevel(X,Y,X+W,Y+H,True);
  FillRect(X+3,Y+3,X+W-3,Y+26,Blue);SetColor(White);
  OutTextXY(X+12,Y+10,'Taille de l''image - dimensions et impression');
  SetColor(Black);OutTextXY(X+20,Y+40,'Apercu - palette VGA 16 couleurs');
  PW:=NW;PH:=NH;If Before Then Begin PW:=ImgW;PH:=ImgH;End;
  Scale:=Min(242000 Div PW,200000 Div PH)/1000;
  If Scale<=0 Then Scale:=0.001;
  For PY:=0 To 211 Do For PX:=0 To 259 Do Begin
   OX:=Trunc((PX-129.5)/Scale+(PW-1)/2+0.5+65536)-65536;
   OY:=Trunc((PY-105.5)/Scale+(PH-1)/2+0.5+65536)-65536;
   Color:=LightGray;If ((PX Div 8+PY Div 8) And 1)=0 Then Color:=White;
   If (OX>=0) And (OY>=0) And (OX<PW) And (OY<PH) Then Begin
    If Before Or ((NW=ImgW) And (NH=ImgH)) Then
     Color:=Composite(OX,OY)
    Else Begin
     SX:=(OX+0.5)*ImgW/NW-0.5;SY:=(OY+0.5)*ImgH/NH-0.5;
     Color:=ResizeSample(-1,SX,SY,Method);
    End;
    If Color=255 Then Begin Color:=LightGray;
     If ((PX Div 8+PY Div 8) And 1)=0 Then Color:=White;End;
   End;
   PutPixel(X+20+PX,Y+59+PY,Color);
  End;
  SetColor(Black);Rectangle(X+19,Y+58,X+280,Y+271);
  If Before Then S:='AVANT' Else S:='APRES';
  OutTextXY(X+28,Y+65,S);Button(20,279,115,'Avant / Apres');
  Button(148,279,132,'Unite : '+UnitName);
  OutTextXY(X+302,Y+40,'Dimensions des pixels');
  For J:=0 To 4 Do Begin
   Case J Of
    0:Begin T:=64;S:='Largeur';End;
    1:Begin T:=98;S:='Hauteur';End;
    2:Begin T:=132;S:='Resolution';End;
    3:Begin T:=204;S:='Largeur';End;
    4:Begin T:=238;S:='Hauteur';End;
   End;
   SetColor(Black);OutTextXY(X+302,Y+T+8,S);
   Color:=White;If (J<2) And Not Resample Then Color:=LightGray;
   FillRect(X+392,Y+T,X+494,Y+T+23,Color);
   If J=Field Then SetColor(Blue) Else SetColor(DarkGray);
   Rectangle(X+392,Y+T,X+494,Y+T+23);SetColor(Black);
   OutTextXY(X+399,Y+T+8,Texts[J]);
   If J<2 Then Begin
    S:='pixels';If PixelUnit=1 Then S:='%';Button(505,T,90,S+' v');
   End Else If J=2 Then OutTextXY(X+507,Y+T+8,'px/pouce')
    Else OutTextXY(X+507,Y+T+8,UnitName);
  End;
  SetColor(Black);OutTextXY(X+302,Y+182,'Taille d''impression');
  Option(277,LockRatio,'Conserver les proportions');
  Option(299,Resample,'Reechantillonnage');
  Option(321,ScaleBrush,'Pinceau a l''echelle');
  Button(302,343,293,MethodName+' v');
  SetColor(Black);
  OutTextXY(X+20,Y+318,'Avant : '+IntToStr(ImgW)+' x '+IntToStr(ImgH));
  OutTextXY(X+20,Y+334,'Apres : '+IntToStr(NW)+' x '+IntToStr(NH));
  LCount:=0;For J:=0 To MAX_LAYERS-1 Do If Layers[J].Used Then Inc(LCount);
  S:=Decimal(LongInt(NW)*NH*(LCount*1.0)/1048576);
  OutTextXY(X+20,Y+350,'Calques : '+S+' Mo ('+IntToStr(LCount)+')');
  S:=Decimal(LongInt(NW)*NH*3/1048576);
  OutTextXY(X+20,Y+366,'RGB24 estime : '+S+' Mo');
  If Message<>'' Then Begin SetColor(Red);OutTextXY(X+302,Y+374,Message);End;
  Button(20,396,105,'Reinitialiser');Button(136,396,55,'50%');
  Button(202,396,60,'200%');Button(380,396,96,'Annuler');
  Button(490,396,105,'Appliquer');ShowMouseCursor;Dirty:=False;
 End;
 Procedure Choose(Kind:Integer);
 Var Items:Array[0..4] Of String;Count,Sel,L,T,BW,J,OldB,B,XM,YM:Integer;
     Finish,Accept:Boolean;Ch,Ext:Char;
 Begin
  L:=302;T:=233;BW:=293;Count:=5;Sel:=Method;
  If Kind=0 Then Begin
   Items[0]:='pixels';Items[1]:='%';Count:=2;Sel:=PixelUnit;
   L:=505;T:=166;BW:=90;
  End Else If Kind=1 Then Begin
   Items[0]:='cm';Items[1]:='mm';Items[2]:='pouces';
   Count:=3;Sel:=DocUnit;L:=148;T:=303;BW:=132;
  End Else Begin
   Items[0]:='Au plus proche';Items[1]:='Bilineaire';
   Items[2]:='Bicubique';Items[3]:='Bicubique plus lisse';
   Items[4]:='Bicubique plus net';
  End;
  Finish:=False;Accept:=False;OldB:=MB;
  Repeat
   HideMouseCursor;FillRect(X+L,Y+T,X+L+BW,Y+T+Count*22,White);
   For J:=0 To Count-1 Do Begin
    If J=Sel Then Begin
     FillRect(X+L+1,Y+T+J*22+1,X+L+BW-1,Y+T+(J+1)*22,Blue);
     SetColor(White);
    End Else SetColor(Black);
    OutTextXY(X+L+6,Y+T+J*22+7,Items[J]);
   End;
   SetColor(Black);Rectangle(X+L,Y+T,X+L+BW,Y+T+Count*22);
   ShowMouseCursor;
   Repeat
    GetMouseStateLocal(XM,YM,B);
    If ((B And 1)<>0) And ((OldB And 1)=0) Then Begin
     If (XM>=X+L) And (XM<=X+L+BW) And
        (YM>=Y+T) And (YM<Y+T+Count*22) Then Begin
      Sel:=(YM-Y-T) Div 22;Accept:=True;
     End;
     Finish:=True;
    End;
    OldB:=B;
    If KeyPressed Then Begin
     Ch:=ReadKey;
     If Ch=#0 Then Begin
      Ext:=ReadKey;
      If Ext=#72 Then Begin Sel:=(Sel+Count-1) Mod Count;Break;End;
      If Ext=#80 Then Begin Sel:=(Sel+1) Mod Count;Break;End;
     End Else If Ch=#27 Then Finish:=True
      Else If Ch=#13 Then Begin Finish:=True;Accept:=True;End;
    End;
    Delay(10);
   Until Finish;
  Until Finish;
  If Accept Then Begin
   Valid:=True;Message:='';
   If Kind=0 Then PixelUnit:=Sel
    Else If Kind=1 Then DocUnit:=Sel Else Method:=Sel;
   Sync(-1);
   If Kind=0 Then Begin
    If Resample Then Focus(0) Else Focus(2);
   End Else If Kind=1 Then Focus(3);
  End;
  GetMouseStateLocal(MX,MY,MB);Dirty:=True;
 End;
 Procedure Apply;
 Begin
  If Not Valid Then Begin Dirty:=True;Exit;End;
  If ApplyImageSize(NW,NH,DPI,Method,ScaleBrush And Resample) Then Done:=True
   Else Begin Message:='Echec : dimensions ou memoire.';Dirty:=True;End;
 End;
 Procedure Preset(Percent:Integer);
 Begin
  If Not Resample Then Exit;
  TW:=ImgW*Percent/100;TH:=ImgH*Percent/100;
  If (TW>4096) Or (TH>4096) Then Begin
   Message:='Le preset depasse 4096 pixels.';Dirty:=True;Exit;
  End;
  NW:=Max(1,Round(TW));NH:=Max(1,Round(TH));Valid:=True;
  Message:='';Sync(-1);Focus(0);
 End;
Begin
 ResetToolTip;MenuActive:=False;W:=620;H:=430;
 X:=(ScreenWidth-W) Div 2;Y:=(ScreenHeight-H) Div 2;HostOpen(X,Y,W,H);
 Done:=False;Reset;GetMouseStateLocal(MX,MY,Previous);
 Repeat
  If Dirty Then Draw;GetMouseStateLocal(MX,MY,MB);
  If ((MB And 1)<>0) And ((Previous And 1)=0) Then Begin
   If Hit(392,64,494,87) And Resample Then Focus(0)
   Else If Hit(392,98,494,121) And Resample Then Focus(1)
   Else If Hit(392,132,494,155) Then Focus(2)
   Else If Hit(392,204,494,227) Then Focus(3)
   Else If Hit(392,238,494,261) Then Focus(4)
   Else If Hit(505,64,595,121) Then Begin
    Choose(0);
   End Else If Hit(148,279,280,303) Then Begin
    Choose(1);
   End Else If Hit(20,279,135,303) Then Begin Before:=Not Before;Dirty:=True;End
   Else If Hit(302,277,600,289) And Resample Then Begin
    LockRatio:=Not LockRatio;Dirty:=True;
   End Else If Hit(302,299,600,311) Then Begin
    Resample:=Not Resample;
    If Not Resample Then Begin NW:=ImgW;NH:=ImgH;LockRatio:=True;End;
    Valid:=True;Message:='';Sync(-1);Focus(2);
   End Else If Hit(302,321,600,333) And Resample Then Begin
    ScaleBrush:=Not ScaleBrush;Dirty:=True;
   End Else If Hit(302,343,595,367) Then Begin
    Choose(2);
   End Else If Hit(20,396,125,420) Then Reset
   Else If Hit(136,396,191,420) Then Preset(50)
   Else If Hit(202,396,262,420) Then Preset(200)
   Else If Hit(380,396,476,420) Then Done:=True
   Else If Hit(490,396,595,420) Then Apply;
  End;
  Previous:=MB;
  If KeyPressed Then Begin
   K:=ReadKey;
   If K=#0 Then Begin
    E:=ReadKey;
    If E In [#72,#80] Then Begin
     Val(Texts[Field],V,Code);If Code=0 Then Begin
      If E=#72 Then V:=V+1 Else V:=V-1;
      Texts[Field]:=Decimal(V);Change;ReplaceText:=True;
     End;
    End;
   End Else Case K Of
    #27:Done:=True;#13:Apply;#9:Begin
     I:=(Field+1) Mod 5;If Not Resample And (I<2) Then I:=2;Focus(I);
    End;
    #8:Begin
     If ReplaceText Then Texts[Field]:=''
      Else Delete(Texts[Field],Length(Texts[Field]),1);
     ReplaceText:=False;Change;
    End;
    '0'..'9','.',',':Begin
     If ReplaceText Then Texts[Field]:='';ReplaceText:=False;
     If Length(Texts[Field])<9 Then Texts[Field]:=Texts[Field]+K;Change;
    End;
    'r','R':Reset;'v','V':Begin Before:=Not Before;Dirty:=True;End;
   End;
  End;
  Delay(10);
 Until Done;
 GetMouseStateLocal(MouseX,MouseY,MouseButtons);
 OldMouseButtons:=MouseButtons;Drawing:=False;HostClose;DrawFullUI;
End;

Procedure MotionBlurDialog;
Var O:TBlurOptions;Cache:TBlurPixels;CacheDirty,CacheReady,Before,
 AutoPreview,Dirty,Done,ReplaceText,Valid:Boolean;
 X,Y,W,H,Field,Quality,MX,MY,MB,Previous,I,Code,Drag:Integer;
 Texts:Array[0..3] Of String;Message:String;LastChange:LongInt;
 K,E:Char;V,A,DX,DY:Double;
 Procedure Sync;
 Var T:String;
 Begin
  Str(O.Angle/10:0:1,T);Texts[0]:=T;
  Texts[1]:=IntToStr(O.Distance);Texts[2]:=IntToStr(O.Amount);
  Texts[3]:=IntToStr(O.Passes);
 End;
 Procedure Changed;
 Begin
  CacheDirty:=True;Dirty:=True;LastChange:=ToolTipClock;Message:='';
  Case Quality Of 0:O.Samples:=17;1:O.Samples:=33;2:O.Samples:=65;
   3:O.Samples:=129;4:O.Samples:=Min(1025,Max(3,O.Distance*2+1));End;
 End;
 Procedure Reset;
 Begin
  O.Angle:=0;O.Distance:=10;O.Amount:=100;O.Passes:=1;O.Edges:=0;
  O.AllLayers:=False;O.Dither:=True;Quality:=0;
  Before:=False;AutoPreview:=True;Field:=0;ReplaceText:=True;Valid:=True;
  Sync;Changed;
 End;
 Procedure Change;
 Var T:String;J:Integer;
 Begin
  T:=Texts[Field];For J:=1 To Length(T) Do If T[J]=',' Then T[J]:='.';
  Val(T,V,Code);Valid:=(Code=0);Dirty:=True;
  If Valid Then Case Field Of
   0:Valid:=(V>=0) And (V<=360);
   1:Valid:=(V>=0) And (V<=512) And (V=Trunc(V));
   2:Valid:=(V>=0) And (V<=100) And (V=Trunc(V));
   3:Valid:=(V>=1) And (V<=8) And (V=Trunc(V));
  End;
  If Not Valid Then Begin Message:='Valeur hors limites.';Exit;End;
  Case Field Of 0:O.Angle:=Round(V*10);1:O.Distance:=Round(V);
   2:O.Amount:=Round(V);3:O.Passes:=Round(V);End;
  Changed;
 End;
 Function Hit(L,T,R,B:Integer):Boolean;
 Begin Hit:=(MX>=X+L) And (MX<=X+R) And (MY>=Y+T) And (MY<=Y+B);End;
 Procedure Button(L,T,BW:Integer;Const Caption:String);
 Begin
  HostButton(X+L,Y+T,X+L+BW,Y+T+24,Caption,False);
 End;
 Procedure Option(T:Integer;Checked:Boolean;Const Caption:String);
 Begin
  HostCheck(X+20,Y+T,Caption,Checked);
 End;
 Function QualityName:String;
 Begin QualityName:=IntToStr(O.Samples)+' echantillons';End;
 Function EdgeName:String;
 Begin Case O.Edges Of 0:EdgeName:='Repeter';1:EdgeName:='Miroir';
   Else EdgeName:='Transparent';End;End;
 Procedure RefreshPreview;
 Begin
  If Not Valid Then Exit;FreeBlurPixels(Cache);CacheReady:=False;
  CacheReady:=BuildBlurPixels(O,True,Cache);CacheDirty:=False;
  If Not CacheReady Then Message:='Apercu annule ou memoire insuffisante.';
  Dirty:=True;
 End;
 Procedure Draw;
 Var PX,PY,SX,SY,J,CX,CY,R,TX,TY,T:Integer;Scale:Double;
     Color:Byte;Caption:String;
 Begin
  HideMouseCursor;FillRect(X,Y,X+W,Y+H,LightGray);
  DrawBevel(X,Y,X+W,Y+H,True);
  FillRect(X+3,Y+3,X+W-3,Y+26,Blue);SetColor(White);
  OutTextXY(X+12,Y+10,'Flou directionnel - angle, distance et passes');
  SetColor(Black);OutTextXY(X+20,Y+40,'Apercu - palette VGA 16 couleurs');
  Scale:=Min(244000 Div ImgW,182000 Div ImgH)/1000;
  If Scale<=0 Then Scale:=0.001;
  For PY:=0 To 193 Do For PX:=0 To 259 Do Begin
   SX:=Trunc((PX-129.5)/Scale+(ImgW-1)/2+0.5+65536)-65536;
   SY:=Trunc((PY-96.5)/Scale+(ImgH-1)/2+0.5+65536)-65536;
   Color:=255;
   If (SX>=0) And (SY>=0) And (SX<ImgW) And (SY<ImgH) Then Begin
    If Before Or Not CacheReady Then Color:=Composite(SX,SY)
    Else For J:=LayerCount-1 DownTo 0 Do
     If Layers[J].Used And Layers[J].Visible Then Begin
      Color:=Cache[J]^[LongInt(SY)*ImgW+SX];If Color<>255 Then Break;
     End;
   End;
   If Color=255 Then Begin Color:=LightGray;
    If ((PX Div 8+PY Div 8) And 1)=0 Then Color:=White;End;
   PutPixel(X+20+PX,Y+54+PY,Color);
  End;
  SetColor(Black);Rectangle(X+19,Y+53,X+280,Y+248);
  If Before Then Caption:='AVANT' Else If CacheDirty Then
  Caption:='A ACTUALISER'
   Else Caption:='APRES';OutTextXY(X+28,Y+61,Caption);
  Button(20,254,115,'Avant / Apres');Button(148,254,132,'Actualiser (P)');
  Option(286,O.AllLayers,'Tous les calques');
  Option(308,O.Dither,'Tramage des couleurs');
  Option(330,AutoPreview,'Apercu automatique');
  Button(20,354,260,'Bords : '+EdgeName+' >');
  CX:=X+450;CY:=Y+126;R:=62;
  SetFillStyle(SolidFill,White);FillEllipse(CX,CY,R,R);
  SetColor(DarkGray);Circle(CX,CY,R);
  For J:=0 To 35 Do Begin
   A:=J*Pi/18;Line(CX+Round(Cos(A)*66),CY+Round(Sin(A)*66),
    CX+Round(Cos(A)*71),CY+Round(Sin(A)*71));
  End;
  SetColor(Black);OutTextXY(CX+78,CY-3,'0');
  OutTextXY(CX-8,CY+79,'90');OutTextXY(CX-104,CY-3,'180');
  OutTextXY(CX-12,CY-87,'270');
  A:=O.Angle*Pi/1800;TX:=Round(Cos(A)*52);TY:=Round(Sin(A)*52);
  SetColor(Blue);SetLineStyle(SolidLn,0,ThickWidth);
  Line(CX-TX,CY-TY,CX+TX,CY+TY);SetLineStyle(SolidLn,0,NormWidth);
  SetFillStyle(SolidFill,Blue);FillEllipse(CX+TX,CY+TY,5,5);
  For J:=0 To 3 Do Begin
   T:=228+J*32;SetColor(Black);
   Case J Of 0:Caption:='Angle (deg)';1:Caption:='Distance';
    2:Caption:='Force (%)';3:Caption:='Passes';End;
   OutTextXY(X+302,Y+T+8,Caption);
   FillRect(X+393,Y+T,X+497,Y+T+23,White);
   If J=Field Then SetColor(Blue) Else SetColor(DarkGray);
   Rectangle(X+393,Y+T,X+497,Y+T+23);SetColor(Black);
   OutTextXY(X+400,Y+T+8,Texts[J]);
   Button(506,T,32,'-');Button(550,T,36,'+');
  End;
  SetColor(DarkGray);Line(X+302,Y+287,X+594,Y+287);
  SetFillStyle(SolidFill,Blue);
  FillEllipse(X+302+Round(O.Distance*292.0/512),Y+287,4,4);
  Button(302,356,292,'Qualite : '+QualityName+' >');
  SetColor(Black);Caption:=Message;
  If Caption='' Then
  Caption:='Distance : 0..512 px. Passes : 1..8. Echap annule.';
  OutTextXY(X+20,Y+383,Caption);
  Button(20,400,105,'Reinitialiser');Button(136,400,55,'0 deg');
  Button(202,400,65,'90 deg');Button(380,400,96,'Annuler');
  Button(490,400,105,'Appliquer');ShowMouseCursor;Dirty:=False;
 End;
 Procedure Adjust(Delta:Integer);
 Begin
  Case Field Of
   0:O.Angle:=Max(0,Min(3600,O.Angle+Delta));
   1:O.Distance:=Max(0,Min(512,O.Distance+Delta));
   2:O.Amount:=Max(0,Min(100,O.Amount+Delta));
   3:O.Passes:=Max(1,Min(8,O.Passes+Delta));
  End;
  Valid:=True;Sync;Changed;ReplaceText:=True;
 End;
 Procedure Dial;
 Begin
  DX:=MX-(X+450);DY:=MY-(Y+126);If Abs(DX)+Abs(DY)<4 Then Exit;
  If DX=0 Then Begin If DY>=0 Then A:=90 Else A:=270;End
  Else Begin A:=ArcTan(DY/DX)*180/Pi;
   If DX<0 Then A:=A+180;If A<0 Then A:=A+360;End;
  O.Angle:=Round(A*10);Valid:=True;Sync;Changed;
 End;
 Procedure Slider;
 Begin
  O.Distance:=Max(0,Min(512,Round((MX-X-302)*512.0/292)));
  Valid:=True;Sync;Changed;
 End;
 Procedure Apply;
 Begin
  If Not Valid Then Exit;
  If ApplyMotionBlur(O,True) Then Done:=True
   Else Begin Message:='Calcul annule ou memoire insuffisante.';Dirty:=True;End;
 End;
Begin
 ResetToolTip;MenuActive:=False;FillChar(Cache,SizeOf(Cache),0);
 CacheReady:=False;W:=620;H:=430;X:=(ScreenWidth-W) Div 2;
 Y:=(ScreenHeight-H) Div 2;HostOpen(X,Y,W,H);Done:=False;Drag:=0;Reset;
 GetMouseStateLocal(MX,MY,Previous);
 Repeat
  If AutoPreview And CacheDirty And Valid And Not Before And
   ((Previous And 1)=0) Then Begin
   I:=0;V:=ToolTipClock-LastChange;If V<0 Then V:=V+8640000;
   If V>=30 Then I:=1;
   If I=1 Then RefreshPreview;
  End;
  If Dirty Then Draw;GetMouseStateLocal(MX,MY,MB);
  If ((MB And 1)<>0) And ((Previous And 1)=0) Then Begin
   If Hit(373,49,527,204) Then Begin Drag:=1;Dial;End
   Else If Hit(302,282,595,291) Then Begin Drag:=2;Slider;End
   Else If Hit(393,228,497,347) Then Begin
    Field:=(MY-Y-228) Div 32;Field:=Min(3,Field);ReplaceText:=True;
    Dirty:=True;
   End Else If Hit(506,228,586,347) Then Begin
    Field:=Min(3,(MY-Y-228) Div 32);
    I:=1;If MX<X+542 Then I:=-1;
    If Field=0 Then I:=I*10;Adjust(I);
   End Else If Hit(20,254,135,278) Then Begin Before:=Not Before;Dirty:=True;End
   Else If Hit(148,254,280,278) Then RefreshPreview
   Else If Hit(20,286,280,298) Then Begin O.AllLayers:=Not
   O.AllLayers;Changed;End
   Else If Hit(20,308,280,320) Then Begin O.Dither:=Not O.Dither;Changed;End
   Else If Hit(20,330,280,342) Then Begin AutoPreview:=Not
   AutoPreview;Dirty:=True;End
   Else If Hit(20,354,280,378) Then Begin O.Edges:=(O.Edges+1) Mod 3;Changed;End
   Else If Hit(302,356,594,380) Then Begin Quality:=(Quality+1) Mod
   5;Changed;End
   Else If Hit(20,400,125,424) Then Reset
   Else If Hit(136,400,191,424) Then Begin O.Angle:=0;Sync;Changed;End
   Else If Hit(202,400,267,424) Then Begin O.Angle:=900;Sync;Changed;End
   Else If Hit(380,400,476,424) Then Done:=True
   Else If Hit(490,400,595,424) Then Apply;
  End;
  If (MB And 1)<>0 Then Begin
   If Drag=1 Then Dial Else If Drag=2 Then Slider;
  End;
  If (MB And 1)=0 Then Drag:=0;Previous:=MB;
  If KeyPressed Then Begin
   K:=ReadKey;
   If K=#0 Then Begin E:=ReadKey;
    If E=#72 Then Adjust(1) Else If E=#80 Then Adjust(-1);
    If E=#75 Then Begin Field:=0;Adjust(-10);End;
    If E=#77 Then Begin Field:=0;Adjust(10);End;
   End Else Case K Of
    #27:Done:=True;#13:Apply;#9:Begin Field:=(Field+1) Mod
    4;ReplaceText:=True;Dirty:=True;End;
    #8:Begin
     If ReplaceText Then Texts[Field]:=''
      Else Delete(Texts[Field],Length(Texts[Field]),1);
     ReplaceText:=False;Change;
    End;
    '0'..'9','.',',':Begin
     If ReplaceText Then Texts[Field]:='';ReplaceText:=False;
     If Length(Texts[Field])<8 Then Texts[Field]:=Texts[Field]+K;Change;
    End;
    'r','R':Reset;'p','P':RefreshPreview;
    'v','V':Begin Before:=Not Before;Dirty:=True;End;
   End;
  End;
  Delay(10);
 Until Done;
 FreeBlurPixels(Cache);GetMouseStateLocal(MouseX,MouseY,MouseButtons);
 OldMouseButtons:=MouseButtons;Drawing:=False;HostClose;DrawFullUI;
End;

Procedure SharpenDialog;
Var O:TSharpenOptions;Cache:TBlurPixels;CacheDirty,CacheReady,Before,
 AutoPreview,Dirty,Done,Drag,ReplaceText,Valid:Boolean;
 X,Y,W,H,Field,Preset,MX,MY,MB,Previous,I,Code:Integer;
 Texts:Array[0..3] Of String;Message:String;LastChange:LongInt;
 K,E:Char;V:Double;
 Procedure Sync;
 Var T:String;
 Begin
  Texts[0]:=IntToStr(O.Amount);Str(O.Radius/10:0:1,T);Texts[1]:=T;
  Texts[2]:=IntToStr(O.Threshold);Texts[3]:=IntToStr(O.Halo);
 End;
 Procedure Changed;
 Begin
  CacheDirty:=True;Dirty:=True;LastChange:=ToolTipClock;Message:='';Preset:=-1;
 End;
 Procedure SetPreset(Value:Integer);
 Begin
  O.Luminance:=True;
  Case Value Of
   0:Begin O.Amount:=100;O.Radius:=10;O.Threshold:=3;O.Halo:=25;End;
   1:Begin O.Amount:=60;O.Radius:=8;O.Threshold:=2;O.Halo:=35;End;
   2:Begin O.Amount:=180;O.Radius:=15;O.Threshold:=5;O.Halo:=15;End;
   3:Begin O.Amount:=70;O.Radius:=12;O.Threshold:=8;O.Halo:=50;End;
   4:Begin O.Amount:=160;O.Radius:=5;O.Threshold:=1;O.Halo:=20;End;
  End;
  Valid:=True;ReplaceText:=True;Sync;Changed;Preset:=Value;
 End;
 Procedure Reset;
 Begin
  O.AllLayers:=False;O.Dither:=True;Before:=False;AutoPreview:=True;
  Field:=0;SetPreset(0);
 End;
 Procedure Change;
 Var T:String;J:Integer;
 Begin
  T:=Texts[Field];For J:=1 To Length(T) Do If T[J]=',' Then T[J]:='.';
  Val(T,V,Code);Valid:=(Code=0);Dirty:=True;
  If Valid Then Case Field Of
   0:Valid:=(V>=0) And (V<=500) And (V=Trunc(V));
   1:Valid:=(V>=0) And (V<=20);
   2:Valid:=(V>=0) And (V<=255) And (V=Trunc(V));
   3:Valid:=(V>=0) And (V<=100) And (V=Trunc(V));
  End;
  If Not Valid Then Begin Message:='Valeur hors limites.';Exit;End;
  Case Field Of 0:O.Amount:=Round(V);1:O.Radius:=Round(V*10);
   2:O.Threshold:=Round(V);3:O.Halo:=Round(V);End;
  Changed;
 End;
 Function Hit(L,T,R,B:Integer):Boolean;
 Begin Hit:=(MX>=X+L) And (MX<=X+R) And (MY>=Y+T) And (MY<=Y+B);End;
 Procedure Button(L,T,BW:Integer;Const Caption:String);
 Begin
  HostButton(X+L,Y+T,X+L+BW,Y+T+24,Caption,False);
 End;
 Procedure Option(T:Integer;Checked:Boolean;Const Caption:String);
 Begin
  HostCheck(X+20,Y+T,Caption,Checked);
 End;
 Function PresetName:String;
 Begin
  Case Preset Of 0:PresetName:='Standard';1:PresetName:='Doux';
   2:PresetName:='Fort';3:PresetName:='Portrait';4:PresetName:='Details';
   Else PresetName:='Personnalise';End;
 End;
 Procedure RefreshPreview;
 Begin
  If Not Valid Then Exit;FreeBlurPixels(Cache);CacheReady:=False;
  CacheReady:=BuildSharpPixels(O,True,Cache);CacheDirty:=False;
  If Not CacheReady Then Message:='Apercu annule ou memoire insuffisante.';
  Dirty:=True;
 End;
 Procedure Draw;
 Var PX,PY,SX,SY,J,T:Integer;Scale:Double;
     Color:Byte;Caption:String;
 Begin
  HideMouseCursor;FillRect(X,Y,X+W,Y+H,LightGray);
  DrawBevel(X,Y,X+W,Y+H,True);
  FillRect(X+3,Y+3,X+W-3,Y+26,Blue);SetColor(White);
  OutTextXY(X+12,Y+10,'Nettete - quantite, rayon et seuil');
  SetColor(Black);OutTextXY(X+20,Y+40,'Apercu - palette VGA 16 couleurs');
  Scale:=Min(244000 Div ImgW,182000 Div ImgH)/1000;
  If Scale<=0 Then Scale:=0.001;
  For PY:=0 To 193 Do For PX:=0 To 259 Do Begin
   SX:=Trunc((PX-129.5)/Scale+(ImgW-1)/2+0.5+65536)-65536;
   SY:=Trunc((PY-96.5)/Scale+(ImgH-1)/2+0.5+65536)-65536;
   Color:=255;
   If (SX>=0) And (SY>=0) And (SX<ImgW) And (SY<ImgH) Then Begin
    If Before Or Not CacheReady Then Color:=Composite(SX,SY)
    Else For J:=LayerCount-1 DownTo 0 Do
     If Layers[J].Used And Layers[J].Visible Then Begin
      Color:=Cache[J]^[LongInt(SY)*ImgW+SX];If Color<>255 Then Break;
     End;
   End;
   If Color=255 Then Begin Color:=LightGray;
    If ((PX Div 8+PY Div 8) And 1)=0 Then Color:=White;End;
   PutPixel(X+20+PX,Y+54+PY,Color);
  End;
  SetColor(Black);Rectangle(X+19,Y+53,X+280,Y+248);
  If Before Then Caption:='AVANT' Else If CacheDirty Then
  Caption:='A ACTUALISER'
   Else Caption:='APRES';OutTextXY(X+28,Y+61,Caption);
  Button(20,254,115,'Avant / Apres');Button(148,254,132,'Actualiser (P)');
  Option(286,O.AllLayers,'Tous les calques');
  Option(308,O.Dither,'Tramage des couleurs');
  Option(330,AutoPreview,'Apercu automatique');
  SetColor(Black);OutTextXY(X+302,Y+40,'Masque flou gaussien');
  For J:=0 To 3 Do Begin
   T:=64+J*38;SetColor(Black);
   Case J Of 0:Caption:='Gain (%)';1:Caption:='Rayon (px)';
    2:Caption:='Seuil';3:Caption:='Anti-halos';End;
   OutTextXY(X+302,Y+T+8,Caption);
   FillRect(X+393,Y+T,X+497,Y+T+23,White);
   If J=Field Then SetColor(Blue) Else SetColor(DarkGray);
   Rectangle(X+393,Y+T,X+497,Y+T+23);SetColor(Black);
   OutTextXY(X+400,Y+T+8,Texts[J]);
   Button(506,T,32,'-');Button(550,T,36,'+');
  End;
  SetColor(Black);OutTextXY(X+302,Y+212,'Gain');
  SetColor(DarkGray);Line(X+393,Y+216,X+594,Y+216);
  SetFillStyle(SolidFill,Blue);
  FillEllipse(X+393+Round(O.Amount*201.0/500),Y+216,4,4);
  Button(302,232,292,'Prereglage : '+PresetName+' >');
  SetColor(Black);Rectangle(X+302,Y+274,X+314,Y+286);
  If O.Luminance Then Begin
   Line(X+304,Y+280,X+307,Y+284);Line(X+307,Y+284,X+313,Y+276);
  End;
  OutTextXY(X+322,Y+277,'Luminance uniquement');
  OutTextXY(X+302,Y+304,'Transparence preservee');
  OutTextXY(X+302,Y+325,'Rayon : 0..20 pixels');
  OutTextXY(X+302,Y+346,'Seuil : 0..255, halos : 0..100');
  Str(LongInt(ImgW)*ImgH*16.0/1048576:0:2,Caption);
  OutTextXY(X+302,Y+367,'Tampon : '+Caption+' Mo / calque');
  SetColor(Black);Caption:=Message;
  If Caption='' Then
  Caption:='Le seuil protege les details faibles. Echap annule le calcul.';
  OutTextXY(X+20,Y+383,Caption);
  Button(20,400,105,'Reinitialiser');Button(136,400,55,'Doux');
  Button(202,400,65,'Fort');Button(380,400,96,'Annuler');
  Button(490,400,105,'Appliquer');ShowMouseCursor;Dirty:=False;
 End;
 Procedure Adjust(Delta:Integer);
 Begin
  Case Field Of
   0:O.Amount:=Max(0,Min(500,O.Amount+Delta));
   1:O.Radius:=Max(0,Min(200,O.Radius+Delta));
   2:O.Threshold:=Max(0,Min(255,O.Threshold+Delta));
   3:O.Halo:=Max(0,Min(100,O.Halo+Delta));
  End;
  Valid:=True;Sync;Changed;ReplaceText:=True;
 End;
 Procedure Slider;
 Begin
  O.Amount:=Max(0,Min(500,Round((MX-X-393)*500.0/201)));
  Valid:=True;Sync;Changed;
 End;
 Procedure Apply;
 Begin
  If Not Valid Then Exit;
  If ApplySharpen(O,True) Then Done:=True
   Else Begin Message:='Calcul annule ou memoire insuffisante.';Dirty:=True;End;
 End;
Begin
 ResetToolTip;MenuActive:=False;FillChar(Cache,SizeOf(Cache),0);
 CacheReady:=False;W:=620;H:=430;X:=(ScreenWidth-W) Div 2;
 Y:=(ScreenHeight-H) Div 2;HostOpen(X,Y,W,H);Done:=False;Drag:=False;Reset;
 GetMouseStateLocal(MX,MY,Previous);
 Repeat
  If AutoPreview And CacheDirty And Valid And Not Before And
   ((Previous And 1)=0) Then Begin
   I:=0;V:=ToolTipClock-LastChange;If V<0 Then V:=V+8640000;
   If V>=30 Then I:=1;
   If I=1 Then RefreshPreview;
  End;
  If Dirty Then Draw;GetMouseStateLocal(MX,MY,MB);
  If ((MB And 1)<>0) And ((Previous And 1)=0) Then Begin
   If Hit(393,211,595,222) Then Begin Drag:=True;Field:=0;Slider;End
   Else If Hit(393,64,497,201) Then Begin
    Field:=Min(3,(MY-Y-64) Div 38);ReplaceText:=True;Dirty:=True;
   End Else If Hit(506,64,586,201) Then Begin
    Field:=Min(3,(MY-Y-64) Div 38);I:=1;If MX<X+542 Then I:=-1;
    If Field=0 Then I:=I*10;Adjust(I);
   End Else If Hit(302,232,594,256) Then SetPreset((Preset+1) Mod 5)
   Else If Hit(302,274,600,286) Then Begin
    O.Luminance:=Not O.Luminance;Changed;
   End
Else If Hit(20,254,135,278) Then Begin Before:=Not Before;Dirty:=True;End
   Else If Hit(148,254,280,278) Then RefreshPreview
   Else If Hit(20,286,280,298) Then Begin O.AllLayers:=Not
   O.AllLayers;Changed;End
   Else If Hit(20,308,280,320) Then Begin O.Dither:=Not O.Dither;Changed;End
   Else If Hit(20,330,280,342) Then Begin AutoPreview:=Not
   AutoPreview;Dirty:=True;End
   Else If Hit(20,400,125,424) Then Reset
   Else If Hit(136,400,191,424) Then SetPreset(1)
   Else If Hit(202,400,267,424) Then SetPreset(2)
   Else If Hit(380,400,476,424) Then Done:=True
   Else If Hit(490,400,595,424) Then Apply;
  End;
  If Drag And ((MB And 1)<>0) Then Slider;
  If (MB And 1)=0 Then Drag:=False;Previous:=MB;
  If KeyPressed Then Begin
   K:=ReadKey;
   If K=#0 Then Begin E:=ReadKey;
    If E=#72 Then Adjust(1) Else If E=#80 Then Adjust(-1);
    If E=#75 Then Adjust(-1);
    If E=#77 Then Adjust(1);
   End Else Case K Of
    #27:Done:=True;#13:Apply;#9:Begin Field:=(Field+1) Mod
    4;ReplaceText:=True;Dirty:=True;End;
    #8:Begin
     If ReplaceText Then Texts[Field]:=''
      Else Delete(Texts[Field],Length(Texts[Field]),1);
     ReplaceText:=False;Change;
    End;
    '0'..'9','.',',':Begin
     If ReplaceText Then Texts[Field]:='';ReplaceText:=False;
     If Length(Texts[Field])<8 Then Texts[Field]:=Texts[Field]+K;Change;
    End;
    'r','R':Reset;'p','P':RefreshPreview;
    'v','V':Begin Before:=Not Before;Dirty:=True;End;
   End;
  End;
  Delay(10);
 Until Done;
 FreeBlurPixels(Cache);GetMouseStateLocal(MouseX,MouseY,MouseButtons);
 OldMouseButtons:=MouseButtons;Drawing:=False;HostClose;DrawFullUI;
End;

Function MeshExportExists(Const Name:String):Boolean;
Var SR:SearchRec;
Begin
 FindFirst(Name,AnyFile,SR);MeshExportExists:=DosError=0;
 {$IFDEF FPC}FindClose(SR);{$ENDIF}
End;

{ Export de geometrie autonome : les cameras restent dans le document. }
Function PrepareMeshExport(Source:PMesh;Const O:TMeshOptions;
 Transform,Center,SwapAxes,Reverse:Boolean;Factor:Double;
 Var M:PMesh;Var Error:String):Boolean;
Var I:LongInt;A:LongInt;VX,VY,VZ,T,CX,CY,CZ,Extent:Double;
 C1,S1,C2,S2,C3,S3:Double;
Begin
 PrepareMeshExport:=False;M:=Nil;Error:='';
 If (Source=Nil) Or (Factor<0.000001) Or (Factor>1000000) Then Begin
  Error:='Echelle entre 0.000001 et 1000000.';Exit;
 End;
 M:=PMesh(RotationAllocate(SizeOf(TMesh)));
 If M=Nil Then Begin Error:='Memoire insuffisante.';Exit;End;
 FillChar(M^,SizeOf(TMesh),0);M^.References:=1;
 M^.Vertices:=PMeshVertices(RotationAllocate(SizeOf(TMeshVertices)));
 M^.Triangles:=PMeshTriangles(RotationAllocate(SizeOf(TMeshTriangles)));
 If (M^.Vertices=Nil) Or (M^.Triangles=Nil) Then Begin
  ReleaseMesh(M);Error:='Memoire insuffisante.';Exit;
 End;
 CX:=(Source^.Minimum.X+Source^.Maximum.X)/2;
 CY:=(Source^.Minimum.Y+Source^.Maximum.Y)/2;
 CZ:=(Source^.Minimum.Z+Source^.Maximum.Z)/2;
 Extent:=MeshMax(Source^.Maximum.X-Source^.Minimum.X,
  MeshMax(Source^.Maximum.Y-Source^.Minimum.Y,
   Source^.Maximum.Z-Source^.Minimum.Z));
 If Extent<=0 Then Extent:=1;
 RotationBasis(O.RX,True,C1,S1);RotationBasis(O.RY,True,C2,S2);
 RotationBasis(O.RZ,True,C3,S3);
 For I:=0 To Source^.VertexCount-1 Do Begin
  VX:=Source^.Vertices^[I].X;VY:=Source^.Vertices^[I].Y;
  VZ:=Source^.Vertices^[I].Z;
  If Center Or Transform Then Begin VX:=VX-CX;VY:=VY-CY;VZ:=VZ-CZ;End;
  If Transform Then Begin
   VX:=VX/Extent;VY:=VY/Extent;VZ:=VZ/Extent;
   T:=VY*C1-VZ*S1;VZ:=VY*S1+VZ*C1;VY:=T;
   T:=VX*C2+VZ*S2;VZ:=-VX*S2+VZ*C2;VX:=T;
   T:=VX*C3-VY*S3;VY:=VX*S3+VY*C3;VX:=T;
   VX:=VX*O.Scale/100+O.OffsetX/100;
   VY:=VY*O.Scale/100-O.OffsetY/100;VZ:=VZ*O.Scale/100;
  End;
  If SwapAxes Then Begin T:=VY;VY:=VZ;VZ:=T;End;
  VX:=VX*Factor;VY:=VY*Factor;VZ:=VZ*Factor;
  If (Abs(VX)>1E12) Or (Abs(VY)>1E12) Or (Abs(VZ)>1E12) Or
   ((VX<>0) And (Abs(VX)<1E-30)) Or
   ((VY<>0) And (Abs(VY)<1E-30)) Or
   ((VZ<>0) And (Abs(VZ)<1E-30)) Then Begin
   ReleaseMesh(M);Error:='Coordonnees hors limites apres conversion.';Exit;
  End;
  MeshVertex(M,VX,VY,VZ);
 End;
 M^.TriangleCount:=Source^.TriangleCount;
 For I:=0 To M^.TriangleCount-1 Do Begin
  M^.Triangles^[I]:=Source^.Triangles^[I];
  { L'echange Y/Z change la parite du repere : corriger les faces. }
  If SwapAxes<>Reverse Then Begin
   A:=M^.Triangles^[I].B;M^.Triangles^[I].B:=M^.Triangles^[I].C;
   M^.Triangles^[I].C:=A;
  End;
 End;
 If Source^.UV<>Nil Then Begin
  M^.UV:=PUVMap(RotationAllocate(SizeOf(TUVMap)));
  If M^.UV=Nil Then Begin
   ReleaseMesh(M);Error:='Memoire insuffisante pour les UV.';Exit;
  End;
  For I:=0 To M^.TriangleCount-1 Do Begin
   A:=I*3;M^.UV^[A]:=Source^.UV^[A];
   If SwapAxes<>Reverse Then Begin
    M^.UV^[A+1]:=Source^.UV^[A+2];M^.UV^[A+2]:=Source^.UV^[A+1];
   End Else Begin
    M^.UV^[A+1]:=Source^.UV^[A+1];M^.UV^[A+2]:=Source^.UV^[A+2];
   End;
  End;
 End;
 M^.Source:=Source^.Source;M^.Format:=Source^.Format;
 M^.Groups:=Source^.Groups;M^.Materials:=0;
 { Centrage final aussi apres application des decalages du calque. }
 If Center And Transform Then Begin
  CX:=(M^.Minimum.X+M^.Maximum.X)/2;
  CY:=(M^.Minimum.Y+M^.Maximum.Y)/2;
  CZ:=(M^.Minimum.Z+M^.Maximum.Z)/2;
  For I:=0 To M^.VertexCount-1 Do Begin
   M^.Vertices^[I].X:=M^.Vertices^[I].X-CX;
   M^.Vertices^[I].Y:=M^.Vertices^[I].Y-CY;
   M^.Vertices^[I].Z:=M^.Vertices^[I].Z-CZ;
  End;
  M^.Minimum.X:=M^.Minimum.X-CX;M^.Maximum.X:=M^.Maximum.X-CX;
  M^.Minimum.Y:=M^.Minimum.Y-CY;M^.Maximum.Y:=M^.Maximum.Y-CY;
  M^.Minimum.Z:=M^.Minimum.Z-CZ;M^.Maximum.Z:=M^.Maximum.Z-CZ;
 End;
 PrepareMeshExport:=True;
End;

Function MeshExportNumber(V:Double):String;
Var S:String;
Begin
 Str(V:24,S);While (Length(S)>0) And (S[1]=' ') Do Delete(S,1,1);
 MeshExportNumber:=S;
End;
Procedure MeshExportNormal(M:PMesh;I:LongInt;Var N:TMeshVector);
Var A,B,C:TMeshVector;X,Y,Z,L:Double;
Begin
 A:=M^.Vertices^[M^.Triangles^[I].A];
 B:=M^.Vertices^[M^.Triangles^[I].B];
 C:=M^.Vertices^[M^.Triangles^[I].C];
 X:=(Double(B.Y)-A.Y)*(Double(C.Z)-A.Z)-(Double(B.Z)-A.Z)*(Double(C.Y)-A.Y);
 Y:=(Double(B.Z)-A.Z)*(Double(C.X)-A.X)-(Double(B.X)-A.X)*(Double(C.Z)-A.Z);
 Z:=(Double(B.X)-A.X)*(Double(C.Y)-A.Y)-(Double(B.Y)-A.Y)*(Double(C.X)-A.X);
 L:=Sqrt(X*X+Y*Y+Z*Z);If L=0 Then L:=1;
 N.X:=X/L;N.Y:=Y/L;N.Z:=Z/L;
End;
{ Meme encodeur pour mesurer exactement et pour ecrire. }
Function MeshExportStream(M:PMesh;Format:Integer;Normals,Writing,
 Progress:Boolean;Var F:File;Var Bytes:LongInt):Boolean;
Var Failed:Boolean;I,J,Index:LongInt;N,V:TMeshVector;
 Header:Array[0..83] Of Byte;RecordData:Array[0..49] Of Byte;
 S:String;K:Char;
 Procedure Emit(Var Data;Size:LongInt);
 Var Written:LongInt;
 Begin
  If Failed Then Exit;
  If Writing Then Begin
   {$I-}BlockWrite(F,Data,Size,Written);{$I+}
   Failed:=(IOResult<>0) Or (Written<>Size);
  End;
  Inc(Bytes,Size);
 End;
 Procedure Line(S:String);
 Begin S:=S+#13#10;Emit(S[1],Length(S));End;
 Function VectorText(Const V:TMeshVector):String;
 Begin VectorText:=MeshExportNumber(V.X)+' '+MeshExportNumber(V.Y)+
  ' '+MeshExportNumber(V.Z);End;
 Procedure PutLong(Var Data;Position:Integer;Value:LongWord);
 Var P:^Byte;J:Integer;
 Begin
  P:=@Data;Inc(P,Position);
  For J:=0 To 3 Do Begin P^:=Value And 255;Value:=Value Shr 8;Inc(P);End;
 End;
 Procedure PutFloat(Position:Integer;Value:Single);
 Var Bits:LongWord;
 Begin Move(Value,Bits,4);PutLong(RecordData,Position,Bits);End;
Begin
 MeshExportStream:=False;Bytes:=0;Failed:=False;
 If (M=Nil) Or (Format<0) Or (Format>2) Then Exit;
 If Format=0 Then Begin
  Line('# CloneDRAW PSP');Line('o CloneDRAW');
  For I:=0 To M^.VertexCount-1 Do Line('v '+VectorText(M^.Vertices^[I]));
  If M^.UV<>Nil Then For I:=0 To M^.TriangleCount*3-1 Do
   Line('vt '+MeshExportNumber(M^.UV^[I].U)+' '+
    MeshExportNumber(M^.UV^[I].V));
 End Else If Format=1 Then Line('solid CloneDRAW')
 Else Begin
  FillChar(Header,SizeOf(Header),0);S:='CloneDRAW PSP binary STL';
  Move(S[1],Header[0],Length(S));
  PutLong(Header,80,M^.TriangleCount);Emit(Header,SizeOf(Header));
 End;
 For I:=0 To M^.TriangleCount-1 Do Begin
  If Writing And Progress And (I Mod 128=0) Then Begin
   HideMouseCursor;
   FillRect(20,ScreenHeight-45,ScreenWidth-20,ScreenHeight-23,LightGray);
   SetColor(Black);OutTextXY(28,ScreenHeight-38,
    'Export 3D : '+IntToStr(I*100 Div M^.TriangleCount)+'% - Echap : annuler');
   ShowMouseCursor;
   If KeyPressed Then Begin K:=ReadKey;If K=#27 Then Failed:=True;End;
  End;
  If Failed Then Break;MeshExportNormal(M,I,N);
  If Format=0 Then Begin
   If Normals Then Line('vn '+VectorText(N));S:='f';
   For J:=0 To 2 Do Begin
    Case J Of 0:Index:=M^.Triangles^[I].A;1:Index:=M^.Triangles^[I].B;
     2:Index:=M^.Triangles^[I].C;End;
    S:=S+' '+IntToStr(Index+1);
    If M^.UV<>Nil Then S:=S+'/'+IntToStr(I*3+J+1)
    Else If Normals Then S:=S+'/';
    If Normals Then S:=S+'/'+IntToStr(I+1);
   End;
   Line(S);
  End Else Begin
   If Format=1 Then Begin Line(' facet normal '+VectorText(N));
    Line('  outer loop');End
   Else Begin FillChar(RecordData,SizeOf(RecordData),0);
    PutFloat(0,N.X);PutFloat(4,N.Y);PutFloat(8,N.Z);End;
   For J:=0 To 2 Do Begin
    Case J Of 0:Index:=M^.Triangles^[I].A;1:Index:=M^.Triangles^[I].B;
     2:Index:=M^.Triangles^[I].C;End;
    V:=M^.Vertices^[Index];
    If Format=1 Then Line('   vertex '+VectorText(V))
    Else Begin PutFloat(12+J*12,V.X);PutFloat(16+J*12,V.Y);
     PutFloat(20+J*12,V.Z);End;
   End;
   If Format=1 Then Begin Line('  endloop');Line(' endfacet');End
   Else Emit(RecordData,SizeOf(RecordData));
  End;
 End;
 If Format=1 Then Line('endsolid CloneDRAW');
 MeshExportStream:=Not Failed;
End;

Function RenderImageRow(W,Format,Bg:Integer):LongInt;
Begin
 Case Format Of
  0:RenderImageRow:=(LongInt(W)*3+3) And Not LongInt(3);
  1:If Bg<0 Then RenderImageRow:=LongInt(W)*4
    Else RenderImageRow:=LongInt(W)*3;
  2:RenderImageRow:=LongInt(W)*3;
 End;
End;

Function RenderImageStream(Var F:File;Pixels:PByteArr;
 W,H,Format,Bg:Integer):Boolean;
Var FH:TBMPFileHeader;IH:TBMPInfoHeader;
 Header:Array[0..17] Of Byte;Row:PByteArr;S:String;
 RowSize,Offset,Written:LongInt;X,Y,PY,Stride:Integer;
 C,Alpha:Byte;OK:Boolean;
 Procedure Emit(Var Data;Count:LongInt);
 Begin
  If Not OK Then Exit;
  {$I-}BlockWrite(F,Data,Count,Written);{$I+}
  OK:=(IOResult=0) And (Written=Count);
 End;
Begin
 RenderImageStream:=False;
 If (Pixels=Nil) Or (W<1) Or (W>4096) Or (H<1) Or (H>4096) Or
  (Format<0) Or (Format>2) Then Exit;
 RowSize:=RenderImageRow(W,Format,Bg);
 Stride:=3;If (Format=1) And (Bg<0) Then Stride:=4;
 Row:=PByteArr(RotationAllocate(RowSize));If Row=Nil Then Exit;
 OK:=True;FillChar(Row^,RowSize,0);
 Case Format Of
  0:Begin
   FillChar(FH,SizeOf(FH),0);FillChar(IH,SizeOf(IH),0);
   FH.bfType:=BMP_SIGNATURE;FH.bfOffBits:=SizeOf(FH)+SizeOf(IH);
   FH.bfSize:=FH.bfOffBits+RowSize*H;
   IH.biSize:=SizeOf(IH);IH.biWidth:=W;IH.biHeight:=H;
   IH.biPlanes:=1;IH.biBitCount:=24;IH.biSizeImage:=RowSize*H;
   IH.biXPelsPerMeter:=Round(ImageDPI/0.0254);
   IH.biYPelsPerMeter:=IH.biXPelsPerMeter;
   Emit(FH,SizeOf(FH));Emit(IH,SizeOf(IH));
  End;
  1:Begin
   FillChar(Header,SizeOf(Header),0);Header[2]:=2;
   Header[12]:=W And 255;Header[13]:=W Shr 8;
   Header[14]:=H And 255;Header[15]:=H Shr 8;
   Header[16]:=Stride*8;Header[17]:=$20;
   If Stride=4 Then Header[17]:=$28;
   Emit(Header,SizeOf(Header));
  End;
  2:Begin
   S:='P6'+#10+IntToStr(W)+' '+IntToStr(H)+#10+'255'+#10;
   Emit(S[1],Length(S));
  End;
 End;
 For Y:=0 To H-1 Do Begin
  If Not OK Then Break;
  PY:=Y;If Format=0 Then PY:=H-1-Y;
  For X:=0 To W-1 Do Begin
   C:=Pixels^[LongInt(PY)*W+X];Alpha:=255;
   If C>15 Then Begin
    If Bg<0 Then Begin Alpha:=0;C:=Black;End Else C:=Bg;
   End;
   Offset:=LongInt(X)*Stride;
   Row^[Offset+1]:=VGA_G[C];
   If Format=2 Then Begin
    Row^[Offset]:=VGA_R[C];Row^[Offset+2]:=VGA_B[C];
   End Else Begin
    Row^[Offset]:=VGA_B[C];Row^[Offset+2]:=VGA_R[C];
   End;
   If Stride=4 Then Row^[Offset+3]:=Alpha;
  End;
  Emit(Row^,RowSize);
 End;
 FreeMem(Row,RowSize);RenderImageStream:=OK;
End;


Function WriteRenderExport(M:PMesh;Const Name:String;Format:Integer;
 Normals,Progress:Boolean;Pixels:PByteArr;W,H,Bg:Integer;
 Var Error:String):Boolean;
Var F,B:File;SR:SearchRec;Temp,Backup:String;I,Code:Integer;Bytes:LongInt;
 Good,HadOld:Boolean;
 Procedure RemoveTemp;
 Begin Assign(F,Temp);{$I-}Erase(F);{$I+}Code:=IOResult;End;
Begin
 WriteRenderExport:=False;Error:='';
 If ((M=Nil) And (Pixels=Nil)) Or (Name='') Or (Length(Name)>230) Then Begin
  Error:='Nom vide, trop long ou geometrie absente.';Exit;
 End;
 If (Format<0) Or (Format>2) Then Begin Error:='Format invalide.';Exit;End;
 FindFirst(Name,AnyFile,SR);Good:=DosError=0;
 If Good Then Good:=(SR.Attr And Directory)<>0;
 {$IFDEF FPC}FindClose(SR);{$ENDIF}
 If Good Then Begin Error:='La destination est un dossier.';Exit;End;
 I:=0;
 Repeat
  Temp:=Name+'.~3d'+IntToStr(I);Backup:=Temp+'.bak';Inc(I);
 Until (Not MeshExportExists(Temp) And Not MeshExportExists(Backup)) Or
  (I=1000);
 If I=1000 Then Begin Error:='Impossible de creer un fichier temporaire.';
  Exit;End;
 Assign(F,Temp);{$I-}Rewrite(F,1);{$I+}
 If IOResult<>0 Then Begin Error:='Dossier inaccessible en ecriture.';Exit;End;
 If Pixels=Nil Then
  Good:=MeshExportStream(M,Format,Normals,True,Progress,F,Bytes)
 Else Good:=RenderImageStream(F,Pixels,W,H,Format,Bg);
 {$I-}Close(F);{$I+}If IOResult<>0 Then Good:=False;
 If Not Good Then Begin RemoveTemp;
  Error:='Export annule ou erreur disque. Original conserve.';Exit;End;
 HadOld:=MeshExportExists(Name);
 If HadOld Then Begin
  Assign(B,Name);{$I-}Rename(B,Backup);{$I+}
  If IOResult<>0 Then Begin RemoveTemp;
   Error:='Fichier destination verrouille. Original conserve.';Exit;End;
 End;
 Assign(F,Temp);{$I-}Rename(F,Name);{$I+}
 If IOResult<>0 Then Begin
  If HadOld Then Begin Assign(B,Backup);{$I-}Rename(B,Name);{$I+}
   If IOResult<>0 Then Begin
    Error:='Original preserve dans : '+Backup;RemoveTemp;Exit;
   End;
  End;
  RemoveTemp;Error:='Impossible de finaliser le fichier.';Exit;
 End;
 If HadOld Then Begin Assign(B,Backup);{$I-}Erase(B);{$I+}
  If IOResult<>0 Then Error:='Export termine. Ancien fichier : '+Backup;
 End;
 WriteRenderExport:=True;
End;

Function WriteMeshExport(M:PMesh;Const Name:String;Format:Integer;
 Normals,Progress:Boolean;Var Error:String):Boolean;
Begin
 WriteMeshExport:=WriteRenderExport(M,Name,Format,Normals,Progress,
  Nil,0,0,0,Error);
End;

Type TSketchMetadata=Record
 Title:String[48];Description:Array[0..3] Of String;Tags:String;
 PrivateModel,Published,AgeRestricted:Boolean;Password:String[64];
End;
 TSketchBuffer=Record Data:Array[0..8191] Of Byte;Count:Integer;End;
 TSketchResponse=Record Data:Array[0..16383] Of Char;Count:Integer;End;
Procedure ClearSketchSecrets(Var Token:String;Var D:TSketchMetadata);
Begin
 FillChar(Token[1],Length(Token),0);Token:='';
 FillChar(D.Password,SizeOf(D.Password),0);
End;
Function SketchTokenValid(Const Token:String):Boolean;
Var I:Integer;
Begin
 SketchTokenValid:=False;If (Length(Token)<8) Or (Length(Token)>128)
  Then Exit;
 For I:=1 To Length(Token) Do If Not (Token[I] In
  ['0'..'9','a'..'z','A'..'Z']) Then Exit;
 SketchTokenValid:=True;
End;
Function SketchUIDValid(Const UID:String):Boolean;
Var I:Integer;
Begin
 SketchUIDValid:=False;If Length(UID)<>32 Then Exit;
 For I:=1 To Length(UID) Do If Not (UID[I] In ['0'..'9','a'..'f']) Then Exit;
 SketchUIDValid:=True;
End;
Function SketchMetadataValid(Const D:TSketchMetadata;
 Var Error:String):Boolean;
Var I,J,N,L:Integer;S:String;NonBlank:Boolean;
Begin
 SketchMetadataValid:=False;Error:='';NonBlank:=False;
 For I:=1 To Length(D.Title) Do If D.Title[I]>' ' Then NonBlank:=True;
 If Not NonBlank Then Begin Error:='Le titre est obligatoire (48 maximum).';
  Exit;End;
 If (D.Password<>'') And Not D.PrivateModel Then Begin
  Error:='Le mot de passe necessite le mode prive.';Exit;
 End;
 N:=0;L:=0;
 For I:=1 To Length(D.Tags)+1 Do Begin
  If I<=Length(D.Tags) Then S:=D.Tags[I] Else S:=' ';
  If S=' ' Then Begin
   If L>0 Then Inc(N);L:=0;
  End Else Begin
   If Not (S[1] In ['a'..'z','A'..'Z','0'..'9','-','_']) Then Begin
    Error:='Tags : lettres, chiffres, tirets et espaces.';Exit;
   End;
   Inc(L);If L>48 Then Begin Error:='Un tag depasse 48 caracteres.';Exit;End;
  End;
 End;
 If N>42 Then Begin Error:='42 tags maximum.';Exit;End;
 For J:=-2 To 4 Do Begin
  If J=-2 Then S:=D.Title Else If J=-1 Then S:=D.Tags
  Else If J=4 Then S:=D.Password Else S:=D.Description[J];
  For I:=1 To Length(S) Do If Ord(S[I])<32 Then Begin
   Error:='Les champs contiennent un caractere de controle.';Exit;
  End;
 End;
 SketchMetadataValid:=True;
End;
Function SketchBoundary(Const D:TSketchMetadata):String;
Var H,M,S,C:Word;B:String;I,N:Integer;Collision:Boolean;
Begin
 GetTime(H,M,S,C);N:=0;
 Repeat
  B:='----CloneDRAWPSP'+IntToStr(H)+IntToStr(M)+IntToStr(S)+
   IntToStr(C)+'x'+IntToStr(N);Inc(N);
  Collision:=(Pos(B,D.Title)>0) Or (Pos(B,D.Tags)>0) Or
   (Pos(B,D.Password)>0);
  For I:=0 To 3 Do Collision:=Collision Or (Pos(B,D.Description[I])>0);
 Until Not Collision;SketchBoundary:=B;
End;
Function BuildSketchMultipart(Const D:TSketchMetadata;Const Boundary:String;
 Format:Integer;Var Prefix,Suffix:TSketchBuffer):Boolean;
Var Good:Boolean;I:Integer;Dummy:String;
 Procedure Add(Var B:TSketchBuffer;Const S:String);
 Var I:Integer;
 Begin
  If B.Count+Length(S)>SizeOf(B.Data) Then Begin Good:=False;Exit;End;
  For I:=1 To Length(S) Do Begin B.Data[B.Count]:=Ord(S[I]);Inc(B.Count);End;
 End;
 Procedure Field(Const Name,Value:String);
 Begin
  Add(Prefix,'--'+Boundary+#13#10);
  Add(Prefix,'Content-Disposition: form-data; name="'+Name+'"'+#13#10);
  Add(Prefix,#13#10);Add(Prefix,Value);Add(Prefix,#13#10);
 End;
 Function Bool(B:Boolean):String;
 Begin If B Then Bool:='true' Else Bool:='false';End;
Begin
 Prefix.Count:=0;Suffix.Count:=0;Good:=True;BuildSketchMultipart:=False;
 If Not SketchMetadataValid(D,Dummy) Or (Length(Boundary)<8) Or
  (Length(Boundary)>70) Or (Format<0) Or (Format>2) Then Exit;
 For I:=1 To Length(Boundary) Do If Not (Boundary[I] In
  ['a'..'z','A'..'Z','0'..'9','-']) Then Exit;
 Field('name',D.Title);Field('tags',D.Tags);
 Field('private',Bool(D.PrivateModel));Field('isPublished',Bool(D.Published));
 Field('isAgeRestricted',Bool(D.AgeRestricted));
 If D.PrivateModel And (D.Password<>'') Then Field('password',D.Password);
 Add(Prefix,'--'+Boundary+#13#10);
 Add(Prefix,'Content-Disposition: form-data; name="description"'+#13#10);
 Add(Prefix,#13#10);
 For I:=0 To 3 Do Begin
  Add(Prefix,D.Description[I]);If I<3 Then Add(Prefix,#10);
 End;
 Add(Prefix,#13#10+'--'+Boundary+#13#10);
 Dummy:='model.obj';If Format>0 Then Dummy:='model.stl';
 Add(Prefix,'Content-Disposition: form-data; name="modelFile"; filename="');
 Add(Prefix,Dummy+'"'+#13#10+'Content-Type: application/octet-stream');
 Add(Prefix,#13#10+#13#10);Add(Suffix,#13#10+'--'+Boundary+'--'+#13#10);
 BuildSketchMultipart:=Good;
End;
{ Extraction JSON bornee. Aucun texte serveur n'est affiche comme secret. }
Function SketchJSON(const R:TSketchResponse;Const Key:String):String;
Var P,Depth:Integer;Name,Value:String;Escaped:Boolean;
 Function ReadString:String;
 Var S:String;C:Char;Closed:Boolean;
 Begin
  S:='';Inc(P);Escaped:=False;Closed:=False;
  While P<R.Count Do Begin
   C:=R.Data[P];Inc(P);
   If Escaped Then Begin
    If C In ['"','\','/'] Then S:=S+C Else S:=S+'?';Escaped:=False;
   End Else If C='\' Then Escaped:=True
   Else If C='"' Then Begin Closed:=True;Break;End
   Else If Length(S)<255 Then S:=S+C;
  End;If Not Closed Then S:='';ReadString:=S;
 End;
Begin
 SketchJSON:='';P:=0;Depth:=0;
 While P<R.Count Do Begin
  If R.Data[P]='"' Then Begin
   Name:=ReadString;
   While (P<R.Count) And (R.Data[P]<=' ') Do Inc(P);
   If (Name=Key) And ((Key<>'uid') Or (Depth=1)) And
    (P<R.Count) And (R.Data[P]=':') Then Begin
    Inc(P);While (P<R.Count) And (R.Data[P]<=' ') Do Inc(P);
    If (P<R.Count) And (R.Data[P]='"') Then SketchJSON:=ReadString;
    Exit;
   End;
  End Else Begin
   If R.Data[P] In ['{','['] Then Inc(Depth);
   If R.Data[P] In ['}',']'] Then Dec(Depth);Inc(P);
  End;
 End;
End;
Function SketchLocationUID(Location:String):String;
Begin
 SketchLocationUID:='';
 While (Length(Location)>0) And (Location[Length(Location)]='/') Do
  Delete(Location,Length(Location),1);
 If Copy(Location,1,36)='https://api.sketchfab.com/v3/models/' Then
  Delete(Location,1,36)
 Else If Copy(Location,1,11)='/v3/models/' Then Delete(Location,1,11)
 Else Exit;
 If SketchUIDValid(Location) Then SketchLocationUID:=Location;
End;
Function SketchHTTPError(Code:LongWord):String;
Begin
 Case Code Of
  400:SketchHTTPError:='Champs refuses par Sketchfab. Verifier les options.';
  401:SketchHTTPError:='Cle API invalide ou expiree.';
  403:SketchHTTPError:='Acces refuse. Verifier droits et offre du compte.';
  404:SketchHTTPError:='Modele ou ressource introuvable.';
  413:SketchHTTPError:='Fichier trop volumineux pour ce compte.';
  429:SketchHTTPError:='Limite API atteinte. Attendre avant de reessayer.';
  300..399:SketchHTTPError:=
   'Redirection refusee. Verifier le service officiel.';
  500..599:SketchHTTPError:=
   'Service Sketchfab indisponible. Reessayer plus tard.';
  Else SketchHTTPError:='Reponse Sketchfab inattendue : HTTP '+IntToStr(Code);
 End;
End;
Function SketchRequest(Const Token,Verb,Path,ModelPath,Boundary:String;
 Const Prefix,Suffix:TSketchBuffer;Var Code:LongWord;
 Var Response:TSketchResponse;Var Error:String):Boolean;
Var ValidateI:Integer;
{$IFDEF SKETCH_NATIVE}
 Session,Connection,Request:Pointer;Input:TSketchInternetBuffer;
 F:File;Opened,Good,Cancelled:Boolean;Target:String;
 Headers:AnsiString;OldMode:Byte;
 Count,Written,Size,Index,Timeout,Flags:LongWord;Total,Sent:LongInt;
 Chunk:Array[0..8191] Of Byte;ReadCount:LongInt;K:Char;
 Location:Array[0..511] Of Char;LocationText,FoundUID:String;
 Procedure CloseAll;
 Begin
  If Opened Then Begin {$I-}Close(F);{$I+}ReadCount:=IOResult;End;
  If Request<>Nil Then SFClose(Request);
  If Connection<>Nil Then SFClose(Connection);
  If Session<>Nil Then SFClose(Session);
  If Length(Headers)>0 Then FillChar(Headers[1],Length(Headers),0);
  Headers:='';
 End;
 Procedure Send(Data:Pointer;Length:LongWord);
 Var P:^Byte;N:LongWord;
 Begin
  P:=Data;
  While Good And (Length>0) Do Begin
   N:=0;Good:=SFWrite(Request,P,Length,N) And (N>0) And (N<=Length);
   If Good Then Begin Inc(P,N);Dec(Length,N);Inc(Sent,N);End;
  End;
 End;
{$ENDIF}
Begin
 SketchRequest:=False;Code:=0;Response.Count:=0;Error:='';
 If Not SketchTokenValid(Token) Then Begin Error:='Cle API invalide.';Exit;End;
 If Verb='POST' Then Begin
  If (Prefix.Count<1) Or (Prefix.Count>SizeOf(Prefix.Data)) Or
   (Suffix.Count<4) Or (Suffix.Count>SizeOf(Suffix.Data)) Or
   (Length(Boundary)<8) Or (Length(Boundary)>70) Then Begin
   Error:='Donnees multipart invalides.';Exit;
  End;
  For ValidateI:=1 To Length(Boundary) Do If Not (Boundary[ValidateI] In
   ['a'..'z','A'..'Z','0'..'9','-']) Then Begin
   Error:='Separateur multipart invalide.';Exit;
  End;
 End;
 If (Verb<>'GET') And (Verb<>'POST') Then Begin Error:='Methode invalide.';
  Exit;End;
 If (Path<>'/v3/me') And (Path<>'/v3/models') And
  (Copy(Path,1,11)<>'/v3/models/') Then Begin
  Error:='Adresse API non autorisee.';Exit;
 End;
 If (Copy(Path,1,11)='/v3/models/') And
  Not SketchUIDValid(Copy(Path,12,255)) Then Begin
  Error:='Identifiant de modele invalide.';Exit;
 End;
{$IFDEF SKETCH_NATIVE}
 Session:=Nil;Connection:=Nil;Request:=Nil;Opened:=False;
 Good:=True;Cancelled:=False;Sent:=0;Total:=0;
 If Verb='POST' Then Begin
  Assign(F,ModelPath);OldMode:=FileMode;FileMode:=0;{$I-}Reset(F,1);{$I+}
  FileMode:=OldMode;If IOResult<>0 Then Begin
   Error:='Fichier prepare inaccessible.';Exit;End;Opened:=True;
  {$I-}Total:=FileSize(F);{$I+}
  If (IOResult<>0) Or (Total<1) Or (Total>33554432) Then Begin
   Error:='Taille du modele invalide.';CloseAll;Exit;
  End;
  Inc(Total,Prefix.Count+Suffix.Count);
 End;
 Session:=SFInternetOpen('CloneDRAW-PSP/1.0',0,Nil,Nil,0);
 Timeout:=15000;
 If Session<>Nil Then Begin
  SFSetOption(Session,2,@Timeout,4);SFSetOption(Session,5,@Timeout,4);
  SFSetOption(Session,6,@Timeout,4);
  Connection:=SFInternetConnect(Session,'api.sketchfab.com',443,
   Nil,Nil,3,0,0);
 End;
 { TLS valide, sans cookies, ni redirection, ni authentification implicite. }
 Flags:=$80000000 Or $00800000 Or $00200000 Or $04000000 Or
  $00080000 Or $00040000 Or $00000200;
 Target:=Path+#0;
 If Connection<>Nil Then Begin
  Headers:=Verb+#0;
  Request:=SFHttpOpen(Connection,@Headers[1],@Target[1],Nil,Nil,Nil,Flags,0);
 End;
 If Request=Nil Then Begin Error:='Connexion HTTPS impossible.';
  CloseAll;Exit;End;
 Headers:='Authorization: Token '+Token+#13#10+'Accept: application/json';
 If Verb='POST' Then Headers:=Headers+#13#10+
  'Content-Type: multipart/form-data; boundary='+Boundary;
 Headers:=Headers+#13#10+#0;
 FillChar(Input,SizeOf(Input),0);Input.Size:=SizeOf(Input);
 Input.Header:=@Headers[1];Input.HeaderLength:=Length(Headers)-1;
 Input.HeaderTotal:=Input.HeaderLength;Input.BufferTotal:=Total;
 Good:=SFSend(Request,@Input,Nil,0,0);
 If Good And (Verb='POST') Then Begin
  Send(@Prefix.Data[0],Prefix.Count);
  Repeat
   {$I-}BlockRead(F,Chunk,SizeOf(Chunk),ReadCount);{$I+}
   Good:=Good And (IOResult=0);
   If Good And (ReadCount>0) Then Send(@Chunk[0],ReadCount);
   HideMouseCursor;
   FillRect(20,ScreenHeight-45,ScreenWidth-20,ScreenHeight-23,LightGray);
   SetColor(Black);OutTextXY(28,ScreenHeight-38,
    'Sketchfab : '+IntToStr(Round(Sent*100.0/Total))+'% - Echap : interrompre');
   ShowMouseCursor;
   If KeyPressed Then Begin K:=ReadKey;If K=#27 Then Begin
    Cancelled:=True;Good:=False;End;End;
  Until Not Good Or (ReadCount=0);
  If Good Then Send(@Suffix.Data[0],Suffix.Count);
 End;
 If Good Then Good:=SFEnd(Request,Nil,0,0);
 If Good Then Begin
  Size:=4;Index:=0;Good:=SFQuery(Request,19 Or $20000000,@Code,Size,Index);
 End;
 If Good Then Repeat
  Count:=0;Size:=SizeOf(Response.Data)-Response.Count;
  If Size=0 Then Break;
  Good:=SFRead(Request,@Response.Data[Response.Count],Size,Count);
  If Count>Size Then Good:=False Else Inc(Response.Count,Count);
 Until Not Good Or (Count=0);
 If Good And (Code=201) And (Verb='POST') And
  Not SketchUIDValid(SketchJSON(Response,'uid')) Then Begin
  Size:=SizeOf(Location);Index:=0;
  If SFQuery(Request,33,@Location[0],Size,Index) And
   (Size>0) And (Size<SizeOf(Location)) Then Begin
   LocationText:='';
   For ValidateI:=0 To Min(254,Size-1) Do
    LocationText:=LocationText+Location[ValidateI];
   FoundUID:=SketchLocationUID(LocationText);
   If FoundUID<>'' Then Begin
    LocationText:='{"uid":"'+FoundUID+'"}';
    Response.Count:=Length(LocationText);
    Move(LocationText[1],Response.Data[0],Response.Count);
   End;
  End;
 End;
 CloseAll;
 If Cancelled Then
  Error:='Envoi interrompu. Verifier le compte avant de renvoyer.'
 Else If Not Good Then
  Error:='Erreur HTTPS. Envoi incertain : verifier le compte avant renvoi.'
 Else If (Code<200) Or (Code>=300) Then Error:=SketchHTTPError(Code)
 Else SketchRequest:=True;
{$ELSE}
 Error:='Envoi HTTPS disponible sous Windows avec Free Pascal.';
{$ENDIF}
End;

Procedure MeshImportDialog(Target:Integer);
Var M,Loaded:PMesh;O:TMeshOptions;Preview:PByteArr;
 X,Y,W,H,MX,MY,MB,Previous,Field,I,Code,OldX,OldY,PreviewW,PreviewH:Integer;
 Dirty,Done,Drag,ReplaceText,Valid,Info,PreviewDirty:Boolean;
 Before,CopyLayer:Boolean;
 Name,Message,Error:String;Texts:Array[0..5] Of String;
 K,E:Char;V:Double;
 Function Decimal(Value:Double):String;
 Var T:String;
 Begin Str(Value:0:2,T);Decimal:=T;End;
 Procedure Sync;
 Begin
  Texts[0]:=Decimal(O.RX/10);Texts[1]:=Decimal(O.RY/10);
  Texts[2]:=Decimal(O.RZ/10);Texts[3]:=IntToStr(O.Scale);
  Texts[4]:=IntToStr(O.OffsetX);Texts[5]:=IntToStr(O.OffsetY);
 End;
 Procedure Changed;
 Begin Dirty:=True;PreviewDirty:=True;Message:='';Valid:=True;End;
 Procedure Load;
 Begin
  If ReadMesh(Name,Loaded,Error) Then Begin
   ReleaseMesh(M);M:=Loaded;DefaultMeshOptions(O);Sync;Changed;
   Message:='Geometrie chargee. Textures non importees.';Info:=False;
  End Else Begin Message:=Error;Dirty:=True;End;
 End;
 Procedure Browse;
 Begin
  If Target>=0 Then Exit;
  FD_ModelMode:=True;
  If FD_Open('Modele 3D - OBJ / STL',Name) Then Load;
  FD_ModelMode:=False;Dirty:=True;
  GetMouseStateLocal(MX,MY,Previous);
 End;
 Function Hit(L,T,R,B:Integer):Boolean;
 Begin Hit:=(MX>=X+L) And (MX<=X+R) And (MY>=Y+T) And (MY<=Y+B);End;
 Procedure Button(L,T,BW:Integer;Const Caption:String);
 Begin
  HostButton(X+L,Y+T,X+L+BW,Y+T+24,Caption,False);
 End;
 Procedure Option(T:Integer;Checked:Boolean;Const Caption:String);
 Begin
  HostCheck(X+320,Y+T,Caption,Checked);
 End;
 Procedure Change;
 Var T:String;J,N:Integer;
 Begin
  T:=Texts[Field-1];For J:=1 To Length(T) Do If T[J]=',' Then T[J]:='.';
  Val(T,V,Code);Valid:=Code=0;Dirty:=True;
  If Valid Then Case Field Of
   1..3:Valid:=(V>=-360) And (V<=360);
   4:Valid:=(V>=10) And (V<=400);
   5,6:Valid:=(V>=-100) And (V<=100);
  End;
  If Not Valid Then Begin Message:='Valeur hors limites.';Exit;End;
  N:=Round(V);If Field<=3 Then N:=Round(V*10);
  Case Field Of 1:O.RX:=N;2:O.RY:=N;3:O.RZ:=N;4:O.Scale:=N;
   5:O.OffsetX:=N;6:O.OffsetY:=N;End;Changed;
 End;
 Procedure Draw;
 Var PX,PY,T,I,OX,OY:Integer;Color,OldColor:Byte;S:String;
 Begin
  If PreviewDirty And (M<>Nil) And Valid Then Begin
   If Preview<>Nil Then FreeMem(Preview,LongInt(PreviewW)*PreviewH);
   Preview:=Nil;
   If LongInt(ImgW)*214>LongInt(ImgH)*280 Then Begin
    PreviewW:=280;PreviewH:=Max(1,Round(ImgH*280.0/ImgW));
   End Else Begin
    PreviewH:=214;PreviewW:=Max(1,Round(ImgW*214.0/ImgH));
   End;
   If Not RenderMesh(M,O,PreviewW,PreviewH,True,Preview) Then
    Message:='Apercu annule ou memoire insuffisante.';
   PreviewDirty:=False;
  End;
  HideMouseCursor;FillRect(X,Y,X+W,Y+H,LightGray);DrawBevel(X,Y,X+W,Y+H,True);
  FillRect(X+3,Y+3,X+W-3,Y+26,Blue);SetColor(White);
  If Target>=0 Then S:='Rendu du calque 3D - camera et eclairage'
  Else S:='Calque 3D - importer et placer une geometrie';
  OutTextXY(X+12,Y+10,S);
  If Target>=0 Then Begin
   SetColor(Black);
   OutTextXY(X+20,Y+48,'Calque : '+Layers[Target].Name);
   If Before Then S:='Voir le rendu' Else S:='Voir l''original';
   Button(320,40,152,S);
   Button(490,40,105,'Eclairage >');
  End Else Begin
  FillRect(X+20,Y+40,X+472,Y+64,White);
  If Field=0 Then SetColor(Blue) Else SetColor(DarkGray);
  Rectangle(X+20,Y+40,X+472,Y+64);SetColor(Black);S:=Name;
  If Length(S)>54 Then S:='...'+Copy(S,Length(S)-50,51);
   OutTextXY(X+26,Y+48,S);Button(490,40,105,'Choisir...');
  End;
  For PY:=0 To 213 Do For PX:=0 To 279 Do Begin
   Color:=LightGray;If ((PX Div 10+PY Div 10) And 1)=0 Then Color:=White;
   OX:=PX-(280-PreviewW) Div 2;OY:=PY-(214-PreviewH) Div 2;
   If Not Info And (OX>=0) And (OY>=0) And
    (OX<PreviewW) And (OY<PreviewH) Then Begin
    OldColor:=255;
    If (Target>=0) And Before Then
     OldColor:=GetLayerPixel(Target,LongInt(OX)*ImgW Div PreviewW,
      LongInt(OY)*ImgH Div PreviewH)
    Else If Preview<>Nil Then OldColor:=Preview^[LongInt(OY)*PreviewW+OX];
    If OldColor<>255 Then Color:=OldColor;
   End;
   PutPixel(X+20+PX,Y+82+PY,Color);
  End;
  SetColor(Black);Rectangle(X+19,Y+81,X+300,Y+296);
  If Info And (M<>Nil) Then Begin
   FillRect(X+21,Y+83,X+298,Y+294,White);SetColor(Black);
   OutTextXY(X+28,Y+94,'Format : '+M^.Format);
   OutTextXY(X+28,Y+116,'Sommets : '+IntToStr(M^.VertexCount));
   OutTextXY(X+28,Y+138,'Triangles : '+IntToStr(M^.TriangleCount));
   OutTextXY(X+28,Y+160,'Taille : '+IntToStr(M^.SourceSize)+' octets');
   OutTextXY(X+28,Y+182,'X : '+Decimal(M^.Maximum.X-M^.Minimum.X));
   OutTextXY(X+28,Y+202,'Y : '+Decimal(M^.Maximum.Y-M^.Minimum.Y));
   OutTextXY(X+28,Y+222,'Z : '+Decimal(M^.Maximum.Z-M^.Minimum.Z));
   OutTextXY(X+28,Y+244,'Groupes : '+IntToStr(M^.Groups)+
    ' Mat : '+IntToStr(M^.Materials));
   If Target>=0 Then Begin
    OutTextXY(X+28,Y+266,IntToStr(ImgW)+' x '+IntToStr(ImgH)+' px');
    OutTextXY(X+28,Y+282,'Buffers : '+
     IntToStr(LongInt(ImgW)*ImgH*5+SizeOf(TMeshProjection))+' o');
   End Else OutTextXY(X+28,Y+266,'Unites : celles du fichier');
  End Else If M=Nil Then Begin
   OutTextXY(X+35,Y+160,'Choisir un modele OBJ ou STL');
  End;
  For I:=0 To 5 Do Begin
   T:=82+I*33;
   Case I Of 0:S:='Rotation X';1:S:='Rotation Y';2:S:='Rotation Z';
    3:S:='Echelle %';4:S:='Decal. X %';5:S:='Decal. Y %';End;
   SetColor(Black);OutTextXY(X+320,Y+T+8,S);
   FillRect(X+420,Y+T,X+592,Y+T+23,White);
   If Field=I+1 Then SetColor(Blue) Else SetColor(DarkGray);
   Rectangle(X+420,Y+T,X+592,Y+T+23);SetColor(Black);
   OutTextXY(X+428,Y+T+8,Texts[I]);
  End;
  S:='Orthographique';If O.Perspective Then S:='Perspective';
  Button(20,307,135,S);
  Case O.Mode Of 0:S:='Solide';1:S:='Fil de fer';2:S:='Solide + fil';End;
  Button(165, 307, 135, S+' >'); Button(20, 339, 135,
  'Matiere : '+IntToStr(O.Color)+' >');
  Button(165,339,135,'Informations');
  Option(287, O.Cull, 'Cacher faces arriere'); Option(310, O.Dither,
  'Tramage des couleurs');
  If Target>=0 Then Begin
   Case O.Lighting Of
    1:S:='Frontal';2:S:='Lateral';3:S:='Sans ombrage';
    Else S:='Studio';
   End;
   OutTextXY(X+320,Y+338,'Eclairage : '+S);
   Option(351,CopyLayer,'Rendre dans un nouveau calque');
  End Else Begin
   OutTextXY(X+320,Y+338,'Glisser l''apercu : orbite');
   OutTextXY(X+320,Y+356,'Geometrie en memoire');
  End;
  SetColor(Black);S:=Message;
  If S='' Then Begin
   If Target>=0 Then Begin
    If Info Then S:='Informations du modele et memoire estimee.'
    Else If Before Then S:='Original : image actuelle du calque.'
    Else S:='Rendu : glissez pour pivoter. Fond transparent.';
   End Else S:='OBJ/STL sans textures. Rendu sur calque transparent.';
  End;
  If Length(S)>73 Then S:=Copy(S,1,73);OutTextXY(X+20,Y+378,S);
  Button(20,399,110,'Reinitialiser');Button(142,399,65,'Face');
  Button(219,399,81,'Iso 3D');Button(380,399,96,'Annuler');
  S:='Importer';If Target>=0 Then S:='Appliquer';Button(490,399,105,S);
  ShowMouseCursor;Dirty:=False;
 End;
 Procedure Apply;
 Var Destination:Integer;
 Begin
  If Not Valid Then Exit;
  If Target>=0 Then Begin
   Destination:=Target;If CopyLayer Then Destination:=-1;
   If CopyLayer And (LayerCount>=MAX_LAYERS) Then
    Message:='Huit calques maximum. Decochez le nouveau calque.'
   Else If ImportMeshLayer(M,O,Destination) Then Begin
    If CopyLayer Then Begin
     Layers[ActiveLayer].Name:=Copy(Layers[Target].Name,1,14)+' rendu';
     Layers[ActiveLayer].Falloff:=Layers[Target].Falloff;
    End;
    Done:=True;
   End Else Message:='Rendu annule ou memoire insuffisante.';
   Dirty:=True;Exit;
  End;
  If M=Nil Then Load Else If Name<>M^.Source Then Load;
  If M=Nil Then Begin Dirty:=True;Exit;End;
  If Name<>M^.Source Then Begin Dirty:=True;Exit;End;
  If ImportMeshLayer(M,O,Target) Then Done:=True
   Else Begin Message:='Import annule, memoire ou limite de calques.';
   Dirty:=True; End;
 End;
Begin
 ResetToolTip;MenuActive:=False;M:=Nil;Preview:=Nil;
 PreviewW:=0;PreviewH:=0;Name:='';Message:='';Before:=False;CopyLayer:=False;
 If (Target>=0) And (Target<LayerCount) Then Begin
  M:=Layers[Target].Mesh;RetainMesh(M);
  If M<>Nil Then Begin Name:=M^.Source;O:=Layers[Target].MeshOptions;End;
 End;
 If (Target>=0) And (M=Nil) Then Begin
  ShowDialog('Rendu du calque 3D','Selectionnez un calque 3D.');Exit;
 End;
 If M=Nil Then DefaultMeshOptions(O);
 W:=620;H:=430;X:=(ScreenWidth-W) Div 2;Y:=(ScreenHeight-H) Div 2;HostOpen(X,Y,W,H);
 Field:=0;Info:=False;Done:=False;Dirty:=True;Valid:=True;
 Drag:=False;ReplaceText:=True;PreviewDirty:=True;Sync;
 GetMouseStateLocal(MX,MY,Previous);
 Repeat
  If Dirty Then Draw;GetMouseStateLocal(MX,MY,MB);
  If ((MB And 1)<>0) And ((Previous And 1)=0) Then Begin
   If Hit(490,40,595,64) Then Begin
    If Target<0 Then Browse
    Else Begin O.Lighting:=(O.Lighting+1) Mod 4;Changed;End;
   End Else If (Target>=0) And Hit(320,40,472,64) Then Begin
    Before:=Not Before;Info:=False;Dirty:=True;
   End Else If (Target<0) And Hit(20,40,472,64) Then Begin
    Field:=0;ReplaceText:=True;
   Dirty:=True; End
   Else If Hit(420,82,592,270) Then Begin
    Field:=Min(6,1+(MY-Y-82) Div 33);ReplaceText:=True;Dirty:=True;
   End Else If Hit(20,82,300,296) And Not Info And Not Before Then Begin
    Drag:=True;OldX:=MX;OldY:=MY;
   End Else If Hit(20, 307, 155, 331) Then Begin O.Perspective:=Not
   O.Perspective; Changed; End
   Else If Hit(165,307,300,331) Then Begin O.Mode:=(O.Mode+1) Mod 3;Changed;End
   Else If Hit(20, 339, 155, 363) Then Begin O.Color:=(O.Color+1) Mod 16;
   Changed; End
   Else If Hit(165,339,300,363) Then Begin Info:=Not Info;Dirty:=True;End
   Else If Hit(320,287,600,299) Then Begin O.Cull:=Not O.Cull;Changed;End
   Else If Hit(320,310,600,322) Then Begin O.Dither:=Not O.Dither;Changed;End
   Else If (Target>=0) And Hit(320,351,600,365) Then Begin
    CopyLayer:=Not CopyLayer;Dirty:=True;
   End
   Else If Hit(20,399,130,423) Or Hit(219,399,300,423) Then Begin
    DefaultMeshOptions(O);
    If Target>=0 Then Begin
     O.FaceFilter:=Layers[Target].MeshOptions.FaceFilter;
     O.FaceFirst:=Layers[Target].MeshOptions.FaceFirst;
     O.FaceLast:=Layers[Target].MeshOptions.FaceLast;
     O.FaceTotal:=Layers[Target].MeshOptions.FaceTotal;
    End;
    Sync;Changed;
   End Else If Hit(142,399,207,423) Then Begin
    O.RX:=0;O.RY:=0;O.RZ:=0;Sync;Changed;
   End Else If Hit(380,399,476,423) Then Done:=True
   Else If Hit(490,399,595,423) Then Apply;
  End;
  If Drag And ((MB And 1)<>0) And
   ((MX<>OldX) Or (MY<>OldY)) Then Begin
   O.RY:=Max(-3600,Min(3600,O.RY+(MX-OldX)*5));
   O.RX:=Max(-3600,Min(3600,O.RX+(MY-OldY)*5));
   OldX:=MX;OldY:=MY;Sync;Changed;
  End;
  If (MB And 1)=0 Then Drag:=False;Previous:=MB;
  If KeyPressed Then Begin
   K:=ReadKey;
   If K=#0 Then Begin
    E:=ReadKey;
    If Field>0 Then Begin
     Val(Texts[Field-1],V,Code);
     If Code=0 Then Begin
      If E=#72 Then V:=V+1 Else If E=#80 Then V:=V-1;
      Texts[Field-1]:=Decimal(V);Change;ReplaceText:=True;
     End;
    End;
   End Else Case K Of
    #27:Done:=True; #15:Browse; #9:Begin Field:=(Field+1) Mod 7;
    ReplaceText:=True; Dirty:=True; End;
    #13:If (Target<0) And (Field=0) Then Load Else Apply;
    #1:ReplaceText:=True;
    #8:Begin
     If Field=0 Then Begin
      If Target<0 Then Begin
       If ReplaceText Then Name:='' Else Delete(Name,Length(Name),1);
       Dirty:=True;
      End;
     End Else Begin
      If ReplaceText Then Texts[Field-1]:=''
       Else Delete(Texts[Field-1],Length(Texts[Field-1]),1);Change;
     End;
     ReplaceText:=False;
    End;
    Else If K>=' ' Then Begin
     If Field=0 Then Begin
      If Target<0 Then Begin
       If ReplaceText Then Name:='';
       If Length(Name)<255 Then Name:=Name+K;
       Dirty:=True;
      End;
     End Else If K In ['0'..'9','+','-','.',','] Then Begin
      If ReplaceText Then Texts[Field-1]:='';
      If Length(Texts[Field-1])<9 Then Texts[Field-1]:=Texts[Field-1]+K;Change;
     End;
     ReplaceText:=False;
    End;
   End;
  End;
  Delay(10);
 Until Done;
 If Preview<>Nil Then FreeMem(Preview,LongInt(PreviewW)*PreviewH);
 ReleaseMesh(M);
 GetMouseStateLocal(MouseX,MouseY,MouseButtons);
 OldMouseButtons:=MouseButtons;Drawing:=False;HostClose;DrawFullUI;
End;

{ Groupes logiques : chaque membre conserve son calque et sa geometrie. }
Function CommitMeshGroup(Const Selected:TMeshSelection;
 Remove:Boolean;Const Name:String):Boolean;
Var I,N,G:Integer;Used:Array[1..MAX_LAYERS] Of Boolean;
 R:PRotationUndo;
Begin
 CommitMeshGroup:=False;N:=0;
 FillChar(Used,SizeOf(Used),0);
 For I:=0 To LayerCount-1 Do If Layers[I].Mesh<>Nil Then Begin
  G:=Layers[I].Group3D;
  If Selected[I] Then Begin
   If Not Remove Or (G<>0) Then Inc(N);
  End Else If G<>0 Then Used[G]:=True;
 End;
 If Remove Then Begin
  If N=0 Then Exit;
  G:=0;
 End Else Begin
  If (N<2) Or (Name='') Then Exit;
  G:=1;
  While (G<MAX_LAYERS) And Used[G] Do Inc(G);
 End;
 R:=MeshUndoCopy;
 If R=Nil Then Exit;
 MakeUndoRoom;RotationUndo[UndoCount]:=R;UndoBuffers[UndoCount]:=Nil;
 Inc(UndoCount);
 For I:=0 To LayerCount-1 Do If Layers[I].Mesh<>Nil Then Begin
  If Selected[I] Then Begin
   Layers[I].Group3D:=G;
   Layers[I].Group3DName:='';
   If G<>0 Then Layers[I].Group3DName:=Copy(Name,1,20);
  End;
 End;
 ImageModified:=True;CommitMeshGroup:=True;
End;

Procedure MeshMergeDialog(GroupMode,WholeScene:Boolean);
Var Selected:TMeshSelection;M:PMesh;O:TMeshOptions;Preview:PByteArr;
 X,Y,MX,MY,MB,Previous,I,J,PW,PH,OX,OY,Focus,Count:Integer;
 OldX,OldY:Integer;VC,TC,Bytes:LongInt;Color:Byte;K,E:Char;
 Dirty,Rebuild,Done,Keep,Transform,Spread,Drag,ReplaceText,Info:Boolean;
 Name,Message,Error,S:String;
 SceneView,HiddenCount,GroupCount:Integer;
 GroupsSeen:Array[1..MAX_LAYERS] Of Boolean;
 Function Decimal(V:Double):String;
 Var T:String;
 Begin Str(V:0:3,T);Decimal:=T;End;
 Function Hit(L,T,R,B:Integer):Boolean;
 Begin Hit:=(MX>=X+L) And (MX<=X+R) And (MY>=Y+T) And (MY<=Y+B);End;
 Procedure Changed(Geometry:Boolean);
 Begin Rebuild:=Rebuild Or Geometry;Dirty:=True;Message:='';End;
 Procedure Button(L,T,BW:Integer;Const Caption:String);
 Begin
  HostButton(X+L,Y+T,X+L+BW,Y+T+23,Caption,False);
 End;
 Procedure Check(L,T:Integer;Value:Boolean;Const Caption:String);
 Begin
  HostCheck(X+L,Y+T,Caption,Value);
 End;
 Procedure Draw;
 Var PX,PY,I,G,OutputCount:Integer;
 Begin
  If Rebuild Then Begin
   ReleaseMesh(M);BuildMergedMesh(Selected,Transform,Spread,M,Error);
   Message:=Error;Rebuild:=False;
  End;
  If Preview<>Nil Then FreeMem(Preview,LongInt(PW)*PH);Preview:=Nil;
  If (Not WholeScene Or (SceneView=0)) And (M<>Nil) Then
   If Not RenderMesh(M,O,PW,PH,True,Preview) Then
   Message:='Apercu annule ou memoire insuffisante.';
  Count:=0;VC:=0;TC:=0;HiddenCount:=0;GroupCount:=0;
  FillChar(GroupsSeen,SizeOf(GroupsSeen),0);
  For I:=0 To LayerCount-1 Do If Selected[I] Then Begin
   Inc(Count);Inc(VC,Layers[I].Mesh^.VertexCount);
   If Not Layers[I].Visible Then Inc(HiddenCount);
   G:=Layers[I].Group3D;
   If G<>0 Then If Not GroupsSeen[G] Then Begin
    GroupsSeen[G]:=True;Inc(GroupCount);
   End;
   Inc(TC,Layers[I].Mesh^.TriangleCount);
  End;
  Bytes:=VC*SizeOf(TMeshVector)+TC*SizeOf(TMeshTriangle);
  HideMouseCursor;FillRect(X,Y,X+620,Y+440,LightGray);
  DrawBevel(X,Y,X+620,Y+440,True);
  FillRect(X+3,Y+3,X+617,Y+26,Blue);SetColor(White);
  If WholeScene Then S:='Grouper toute la sc'+#138+'ne 3D'
  Else If GroupMode Then S:='Grouper objets 3D - organisation des calques'
  Else S:='Fusionner les calques 3D - assemblage de scene';
  OutTextXY(X+12,Y+10,S);
  S:='Sources 3D (Espace : choisir)';
  If WholeScene Then S:='Tous les objets 3D, m'+#136+'me masqu'+#130+'s';
  SetColor(Black);OutTextXY(X+16,Y+39,S);
  For I:=0 To MAX_LAYERS-1 Do Begin
   FillRect(X+14,Y+57+I*22,X+302,Y+77+I*22,White);
   If I<LayerCount Then Begin
    If Focus=I Then Begin SetColor(Blue);
     Rectangle(X+14,Y+57+I*22,X+302,Y+77+I*22);End;
    If Layers[I].Mesh<>Nil Then Begin
     S:=Copy(Layers[I].Name,1,20);
     If Layers[I].Group3D<>0 Then
      S:=S+' [G'+IntToStr(Layers[I].Group3D)+']';
     If Not Layers[I].Visible Then S:=S+' (M)';
     Check(20,61+I*22,Selected[I],S);
    End Else Begin SetColor(DarkGray);
     OutTextXY(X+22,Y+64+I*22,Copy(Layers[I].Name,1,20)+' [2D]');End;
   End;
  End;
  If WholeScene Then Begin
   Button(14,239,88,'Vue 3D');
   Button(110,239,88,'Document');
   Button(206,239,96,'Bilan');
   SetColor(Blue);
   Rectangle(X+14+SceneView*96,Y+239,X+102+SceneView*96,Y+262);
  End Else Begin
   Button(14,239,88,'Tous 3D');Button(110,239,88,'Visibles');
   Button(206,239,96,'Aucun');
  End;
  For PY:=0 To 169 Do For PX:=0 To 279 Do Begin
   Color:=White;If ((PX Div 10+PY Div 10) And 1)=0 Then Color:=LightGray;
   OX:=PX-(280-PW) Div 2;OY:=PY-(170-PH) Div 2;
   If (Preview<>Nil) And (OX>=0) And (OY>=0) And (OX<PW) And
    (OY<PH) Then If Preview^[LongInt(OY)*PW+OX]<>255 Then
     Color:=Preview^[LongInt(OY)*PW+OX];
   If WholeScene And (SceneView=1) And (OX>=0) And (OY>=0) And
    (OX<PW) And (OY<PH) Then
    Color:=Composite(LongInt(OX)*ImgW Div PW,LongInt(OY)*ImgH Div PH);
   PutPixel(X+320+PX,Y+57+PY,Color);
  End;
  SetColor(Black);Rectangle(X+319,Y+56,X+600,Y+227);
  S:='Apercu / infos (I) - glisser';
  If WholeScene Then Case SceneView Of
   0:S:='Apercu 3D - glisser pour pivoter';
   1:S:='Image composee - calques visibles';
   2:S:='Bilan de la scene';
  End;
  OutTextXY(X+320,Y+39,S);
  If WholeScene And (SceneView=2) Then Begin
   FillRect(X+321,Y+58,X+599,Y+225,White);SetColor(Black);
   OutTextXY(X+328,Y+68,'Objets visibles : '+IntToStr(Count-HiddenCount));
   OutTextXY(X+328,Y+86,'Objets masques : '+IntToStr(HiddenCount));
   OutTextXY(X+328,Y+104,'Calques 2D hors groupe : '+
    IntToStr(LayerCount-Count));
   OutTextXY(X+328,Y+122,'Groupes 3D remplaces : '+IntToStr(GroupCount));
   OutTextXY(X+328,Y+140,'Image : '+IntToStr(ImgW)+' x '+IntToStr(ImgH));
   If M<>Nil Then Begin
    OutTextXY(X+328,Y+158,'Etendue de la vue 3D (unites)');
    OutTextXY(X+328,Y+176,'X : '+Decimal(M^.Maximum.X-M^.Minimum.X));
    OutTextXY(X+328,Y+194,'Y : '+Decimal(M^.Maximum.Y-M^.Minimum.Y));
    OutTextXY(X+328,Y+212,'Z : '+Decimal(M^.Maximum.Z-M^.Minimum.Z));
   End;
  End Else If Info And Not WholeScene Then Begin
   FillRect(X+321,Y+58,X+599,Y+225,White);SetColor(Black);
   If GroupMode And (Focus<LayerCount) Then Begin
    OutTextXY(X+328,Y+68,'Calque : '+Layers[Focus].Name);
    S:=Layers[Focus].Group3DName;
    If S='' Then S:='Aucun';
    OutTextXY(X+328,Y+88,'Groupe : '+S);
    If Layers[Focus].Mesh<>Nil Then Begin
     OutTextXY(X+328,Y+108,'Source : '+
      Copy(Layers[Focus].Mesh^.Source,1,23));
     OutTextXY(X+328,Y+128,'Sommets : '+
      IntToStr(Layers[Focus].Mesh^.VertexCount));
     OutTextXY(X+328,Y+148,'Triangles : '+
      IntToStr(Layers[Focus].Mesh^.TriangleCount));
    End;
    OutTextXY(X+328,Y+168,'Opacite : '+
     IntToStr(Layers[Focus].Opacity)+' %');
   End Else If M<>Nil Then Begin
   OutTextXY(X+328,Y+68,'Etendue de la scene (unites)');
   OutTextXY(X+328,Y+88,'X : '+Decimal(M^.Maximum.X-M^.Minimum.X));
   OutTextXY(X+328,Y+106,'Y : '+Decimal(M^.Maximum.Y-M^.Minimum.Y));
   OutTextXY(X+328,Y+124,'Z : '+Decimal(M^.Maximum.Z-M^.Minimum.Z));
   OutTextXY(X+328,Y+144,'Groupes source : '+IntToStr(M^.Groups));
   OutTextXY(X+328,Y+162,'Image : '+IntToStr(ImgW)+' x '+IntToStr(ImgH));
   OutTextXY(X+328,Y+180,'Rendu indexe : '+
    IntToStr(LongInt(ImgW)*ImgH)+' o');
   OutTextXY(X+328,Y+198,'Maillage alloue : '+
    IntToStr(SizeOf(TMeshVertices)+SizeOf(TMeshTriangles))+' o');
   If Not GroupMode Then
    OutTextXY(X+328,Y+214,'Sortie visible / opacite 100%');
   End;
  End;
  OutputCount:=LayerCount-Count+1;
  If Keep Then OutputCount:=LayerCount+1;
  If GroupMode Then OutputCount:=LayerCount;
  OutTextXY(X+320,Y+240,'Sources : '+IntToStr(Count)+' / sortie : '+
   IntToStr(OutputCount)+' calques');
  OutTextXY(X+320,Y+256,IntToStr(VC)+' sommets / '+
   IntToStr(TC)+' triangles');
  OutTextXY(X+320,Y+272,'Geometrie utile : '+IntToStr(Bytes)+' o');
  If WholeScene Then Begin
   OutTextXY(X+16,Y+278,'Sortie : un groupe, objets independants');
   Check(16,300,Transform,'Apercu : poses des calques');
   Check(16,322,Spread,'Apercu : cote a cote');
  End Else If GroupMode Then Begin
   Button(14,272,132,'Degrouper');
   Button(158,272,144,'Groupe actif');
   Check(16,300,Transform,'Apercu : poses des calques');
   Check(16,322,Spread,'Apercu : cote a cote');
  End Else Begin
   Check(16,278,Keep,'Conserver les sources');
   Check(16,300,Transform,'Appliquer les transformations');
   Check(16,322,Spread,'Disposer cote a cote');
  End;
  Check(320,294,O.Cull,'Masquer faces arriere');
  Check(320,316,O.Dither,'Tramage des couleurs');
  S:='Orthographique';If O.Perspective Then S:='Perspective';
  Button(14,349,140,S);
  Case O.Mode Of 0:S:='Solide';1:S:='Fil de fer';2:S:='Solide + fil';End;
  Button(162,349,140,S);
  Button(320,349,140,'Couleur : '+IntToStr(O.Color));
  Button(468,349,132,'Vue initiale');
  SetColor(Black);OutTextXY(X+16,Y+385,'Nom :');
  FillRect(X+64,Y+379,X+302,Y+400,White);
  If Focus=MAX_LAYERS Then SetColor(Blue) Else SetColor(DarkGray);
  Rectangle(X+64,Y+379,X+302,Y+400);SetColor(Black);
  OutTextXY(X+70,Y+386,Name);
  Button(320,379,132,'Annuler');
  If GroupMode Then Begin
   Button(468,379,132,'Grouper');
   SetColor(Black);OutTextXY(X+16,Y+409,
    'Objets independants. Groupe en memoire, reperable dans Calques.');
  End Else Begin
   Button(468,379,132,'Fusionner');
   SetColor(Black);OutTextXY(X+16,Y+409,
    'Camera/couleur communes. Sans soudure. Geometrie en memoire.');
  End;
  If Message<>'' Then Begin SetColor(Red);
   OutTextXY(X+16,Y+425,Copy(Message,1,74));End;
  ShowMouseCursor;Dirty:=False;
 End;
 Procedure Apply;
 Begin
  If GroupMode Then Begin
   If WholeScene And (Count<2) Then
    Message:='La scene doit contenir au moins deux objets 3D.'
   Else If Count<2 Then Message:='Cochez au moins deux objets 3D.'
   Else If Name='' Then Message:='Saisissez un nom de groupe.'
   Else If CommitMeshGroup(Selected,False,Name) Then Done:=True
   Else Message:='Memoire insuffisante pour enregistrer le groupe.';
   Dirty:=True;Exit;
  End;
  If Rebuild Then Draw;
  If M=Nil Then Begin Dirty:=True;Exit;End;
  If Name='' Then Begin Message:='Saisissez un nom de calque.';
   Dirty:=True;Exit;End;
  If Keep And (LayerCount>=MAX_LAYERS) Then Begin
   Message:='Huit calques maximum : decochez Conserver les sources.';
   Dirty:=True;Exit;
  End;
  If CommitMergedMesh(M,Selected,O,Keep,Name) Then Done:=True
  Else Begin Message:='Fusion annulee ou memoire insuffisante.';
   Dirty:=True;End;
 End;
 Procedure SelectActiveGroup;
 Var I,G:Integer;
 Begin
  G:=Layers[ActiveLayer].Group3D;
  If G=0 Then Begin
   Message:='Le calque actif ne fait partie d''aucun groupe.';
   Dirty:=True;Exit;
  End;
  For I:=0 To LayerCount-1 Do
   Selected[I]:=(Layers[I].Mesh<>Nil) And (Layers[I].Group3D=G);
  Name:=Layers[ActiveLayer].Group3DName;Changed(True);
 End;
Begin
 ResetToolTip;MenuActive:=False;FillChar(Selected,SizeOf(Selected),0);
 Count:=0;
 For I:=0 To LayerCount-1 Do If Layers[I].Mesh<>Nil Then Begin
  Inc(Count);Selected[I]:=WholeScene Or Layers[I].Visible;
 End;
 If WholeScene And (Count<2) Then Begin
  ShowDialog('Grouper toute la scene','Importez au moins deux objets 3D.');
  Exit;
 End;
 If GroupMode And (Count=0) Then Begin
  ShowDialog('Grouper objets','Importez des objets dans des calques 3D.');
  Exit;
 End;
 If (Count<2) And Not GroupMode Then Begin
  ShowDialog('Fusion 3D','Importez au moins deux calques 3D.');Exit;
 End;
 M:=Nil;Preview:=Nil;DefaultMeshOptions(O);O.RX:=0;O.RY:=0;
 O.Perspective:=False;Name:='Scene 3D fusionnee';Message:='';
 Keep:=False;Transform:=True;Spread:=False;Rebuild:=True;Info:=False;
 X:=(ScreenWidth-620) Div 2;Y:=(ScreenHeight-440) Div 2;HostOpen(X,Y,620,440);
 If LongInt(ImgW)*170>LongInt(ImgH)*280 Then Begin
  PW:=280;PH:=Max(1,Round(ImgH*280.0/ImgW));
 End Else Begin PH:=170;PW:=Max(1,Round(ImgW*170.0/ImgH));End;
 Focus:=0;SceneView:=0;
 If GroupMode Then Begin
  Focus:=ActiveLayer;Name:='Groupe 3D';Spread:=True;
  If WholeScene Then Name:='Scene 3D'
  Else If Layers[ActiveLayer].Group3D<>0 Then SelectActiveGroup;
 End;
 ReplaceText:=True;Done:=False;Dirty:=True;Drag:=False;
 GetMouseStateLocal(MX,MY,Previous);
 Repeat
  If Dirty Then Draw;GetMouseStateLocal(MX,MY,MB);
  If ((MB And 1)<>0) And ((Previous And 1)=0) Then Begin
   If Hit(14,57,302,232) Then Begin
    J:=(MY-Y-57) Div 22;Focus:=J;
    Dirty:=True;
    If Not WholeScene And (J<LayerCount) And
     (Layers[J].Mesh<>Nil) Then Begin
     Selected[J]:=Not Selected[J];Changed(True);
    End;
   End Else If WholeScene And Hit(14,239,302,262) Then Begin
    SceneView:=Min(2,(MX-X-14) Div 96);Dirty:=True;
   End Else If Hit(14,239,302,262) Then Begin
    For J:=0 To LayerCount-1 Do
     Selected[J]:=(Layers[J].Mesh<>Nil) And (MX<X+206) And
      ((MX<X+110) Or Layers[J].Visible);
    Changed(True);
   End Else If GroupMode And Not WholeScene And Hit(14,272,146,295) Then Begin
    If CommitMeshGroup(Selected,True,'') Then Done:=True
    Else Begin
     Message:='Cochez des membres de groupe ou verifiez la memoire.';
     Dirty:=True;
    End;
   End Else If GroupMode And Not WholeScene And Hit(158,272,302,295) Then
    SelectActiveGroup
   Else If Not GroupMode And Hit(16,278,302,292) Then Begin
    Keep:=Not Keep;Changed(False);
   End Else If Hit(16,300,302,314) Then Begin
    Transform:=Not Transform;Changed(True);
   End Else If Hit(16,322,302,336) Then Begin
    Spread:=Not Spread;Changed(True);
   End Else If Hit(320,294,600,308) Then Begin
    O.Cull:=Not O.Cull;Changed(False);
   End Else If Hit(320,316,600,330) Then Begin
    O.Dither:=Not O.Dither;Changed(False);
   End Else If Hit(14,349,154,372) Then Begin
    O.Perspective:=Not O.Perspective;Changed(False);
   End Else If Hit(162,349,302,372) Then Begin
    O.Mode:=(O.Mode+1) Mod 3;Changed(False);
   End Else If Hit(320,349,460,372) Then Begin
    O.Color:=(O.Color+1) Mod 16;Changed(False);
   End Else If Hit(468,349,600,372) Then Begin
    O.RX:=0;O.RY:=0;O.RZ:=0;Changed(False);
   End Else If Hit(64,379,302,400) Then Begin
    Focus:=MAX_LAYERS;ReplaceText:=True;Dirty:=True;
   End Else If Hit(320,379,452,402) Then Done:=True
   Else If Hit(468,379,600,402) Then Apply
   Else If Hit(320,32,600,51) Then Begin
    If WholeScene Then SceneView:=(SceneView+1) Mod 3
    Else Info:=Not Info;
    Dirty:=True;
   End Else If Hit(320,57,600,227) And Not Info And
    (Not WholeScene Or (SceneView=0)) Then Begin
    Drag:=True;OldX:=MX;OldY:=MY;
   End;
  End;
  If Drag And ((MB And 1)<>0) And
   ((MX<>OldX) Or (MY<>OldY)) Then Begin
   O.RY:=Max(-3600,Min(3600,O.RY+(MX-OldX)*5));
   O.RX:=Max(-3600,Min(3600,O.RX+(MY-OldY)*5));
   OldX:=MX;OldY:=MY;Changed(False);
  End;
  If (MB And 1)=0 Then Drag:=False;Previous:=MB;
  If KeyPressed Then Begin
   K:=ReadKey;
   If K=#0 Then Begin
    E:=ReadKey;
    If E=#72 Then Focus:=(Focus+MAX_LAYERS) Mod (MAX_LAYERS+1);
    If E=#80 Then Focus:=(Focus+1) Mod (MAX_LAYERS+1);
    Dirty:=True;
   End Else Case K Of
    #27:Done:=True;
    #13:Apply;
    #9:Begin Focus:=(Focus+1) Mod (MAX_LAYERS+1);
     ReplaceText:=True;Dirty:=True;End;
    #1:ReplaceText:=True;
    'i','I':If Focus<>MAX_LAYERS Then Begin
     If WholeScene Then SceneView:=(SceneView+1) Mod 3
    Else Info:=Not Info;
    Dirty:=True;
    End Else Begin
     If ReplaceText Then Name:='';If Length(Name)<20 Then Name:=Name+K;
     ReplaceText:=False;Dirty:=True;
    End;
    #8:If Focus=MAX_LAYERS Then Begin
     If ReplaceText Then Name:='' Else Delete(Name,Length(Name),1);
     ReplaceText:=False;Dirty:=True;
    End;
    Else If Focus=MAX_LAYERS Then Begin
     If K>=' ' Then Begin
      If ReplaceText Then Name:='';If Length(Name)<20 Then Name:=Name+K;
      ReplaceText:=False;Dirty:=True;
     End;
    End Else If Not WholeScene And (K=' ') And (Focus<LayerCount) Then
     If Layers[Focus].Mesh<>Nil Then Begin
      Selected[Focus]:=Not Selected[Focus];Changed(True);
     End;
   End;
  End;
  Delay(10);
 Until Done;
 If Preview<>Nil Then FreeMem(Preview,LongInt(PW)*PH);ReleaseMesh(M);
 GetMouseStateLocal(MouseX,MouseY,MouseButtons);
 OldMouseButtons:=MouseButtons;Drawing:=False;HostClose;DrawFullUI;
End;

Type TGroundShifts=Array[0..MAX_LAYERS-1] Of Double;
 TGroundMeshes=Array[0..MAX_LAYERS-1] Of PMesh;

Procedure PlanGround(Scope:Integer;FloorY:Double;Together:Boolean;
 Var Selected:TMeshSelection;Var Shift:TGroundShifts);
Var I,G:Integer;Bottom:Double;
Begin
 G:=Layers[ActiveLayer].Group3D;Bottom:=1E30;
 For I:=0 To MAX_LAYERS-1 Do Begin
  Selected[I]:=False;Shift[I]:=0;
  If I<LayerCount Then If Layers[I].Mesh<>Nil Then Begin
   Case Scope Of
    0:Selected[I]:=I=ActiveLayer;
    1:Selected[I]:=(G<>0) And (Layers[I].Group3D=G);
    2:Selected[I]:=Layers[I].Visible;
    3:Selected[I]:=True;
   End;
   If Selected[I] Then Bottom:=MeshMin(Bottom,Layers[I].Mesh^.Minimum.Y);
  End;
 End;
 For I:=0 To LayerCount-1 Do If Selected[I] Then Begin
  If Together Then Shift[I]:=FloorY-Bottom
  Else Shift[I]:=FloorY-Layers[I].Mesh^.Minimum.Y;
 End;
End;

{ Tester toutes les longueurs de rangee. Le calque le plus bas
  dans la pile est place en premier, sans rotation ni mise a l'echelle. }
Procedure PlanGroundPacking(Const Selected:TMeshSelection;Gap:Double;
 RowOnly:Boolean;Var DX,DZ:TGroundShifts;Var Width,Depth:Double);
Var I,N,Cols,Col,Last:Integer;M:PMesh;
 OriginX,OriginZ,X,Z,W,D,RowDepth,TotalW,TotalD,Score,Best:Double;
 TrialX,TrialZ:TGroundShifts;
Begin
 FillChar(DX,SizeOf(DX),0);FillChar(DZ,SizeOf(DZ),0);
 FillChar(TrialX,SizeOf(TrialX),0);FillChar(TrialZ,SizeOf(TrialZ),0);
 Width:=0;Depth:=0;N:=0;OriginX:=1E30;OriginZ:=1E30;
 For I:=0 To LayerCount-1 Do If Selected[I] Then Begin
  M:=Layers[I].Mesh;Inc(N);
  OriginX:=MeshMin(OriginX,M^.Minimum.X);
  OriginZ:=MeshMin(OriginZ,M^.Minimum.Z);
 End;
 If N=0 Then Exit;
 Last:=1;If RowOnly Then Last:=N;
 Best:=1E100;
 For Cols:=Last To N Do Begin
  X:=0;Z:=0;RowDepth:=0;TotalW:=0;Col:=0;
  For I:=0 To LayerCount-1 Do If Selected[I] Then Begin
   M:=Layers[I].Mesh;
   If Col=Cols Then Begin
    X:=0;Z:=Z+RowDepth+Gap;RowDepth:=0;Col:=0;
   End;
   W:=Double(M^.Maximum.X)-M^.Minimum.X;
   D:=Double(M^.Maximum.Z)-M^.Minimum.Z;
   TrialX[I]:=OriginX+X-M^.Minimum.X;
   TrialZ[I]:=OriginZ+Z-M^.Minimum.Z;
   TotalW:=MeshMax(TotalW,X+W);RowDepth:=MeshMax(RowDepth,D);
   X:=X+W+Gap;Inc(Col);
  End;
  TotalD:=Z+RowDepth;
  Score:=MeshMax(TotalW,TotalD)+0.01*MeshMin(TotalW,TotalD);
  If Score<Best Then Begin
   Best:=Score;Width:=TotalW;Depth:=TotalD;DX:=TrialX;DZ:=TrialZ;
  End;
 End;
End;

Function CommitGroundTranslation(Const Selected:TMeshSelection;
 Const DX,Shift,DZ:TGroundShifts;Var Error:String):Boolean;
Var Pending:TGroundMeshes;S,M:PMesh;R:PRotationUndo;
 I:Integer;J:LongInt;TX,DY,TZ:Double;Changed:Boolean;
Begin
 CommitGroundTranslation:=False;Error:='';Changed:=False;
 FillChar(Pending,SizeOf(Pending),0);
 For I:=0 To LayerCount-1 Do If Selected[I] And
  ((DX[I]<>0) Or (Shift[I]<>0) Or (DZ[I]<>0)) Then Begin
  S:=Layers[I].Mesh;TX:=DX[I];DY:=Shift[I];TZ:=DZ[I];
  If (Abs(S^.Minimum.X+TX)>1E12) Or (Abs(S^.Maximum.X+TX)>1E12) Or
   (Abs(S^.Minimum.Y+DY)>1E12) Or (Abs(S^.Maximum.Y+DY)>1E12) Or
   (Abs(S^.Minimum.Z+TZ)>1E12) Or (Abs(S^.Maximum.Z+TZ)>1E12) Then Begin
   Error:='Coordonnees hors limites.';Break;
  End;
  M:=PMesh(RotationAllocate(SizeOf(TMesh)));
  If M<>Nil Then Begin
   M^:=S^;M^.References:=1;M^.UV:=Nil;Pending[I]:=M;
   M^.Vertices:=PMeshVertices(RotationAllocate(SizeOf(TMeshVertices)));
   M^.Triangles:=PMeshTriangles(RotationAllocate(SizeOf(TMeshTriangles)));
  End;
  If M=Nil Then Error:='Memoire insuffisante.'
  Else If (M^.Vertices=Nil) Or (M^.Triangles=Nil) Then
   Error:='Memoire insuffisante.';
  If Error<>'' Then Break;
  If S^.UV<>Nil Then Begin
   M^.UV:=PUVMap(RotationAllocate(SizeOf(TUVMap)));
   If M^.UV=Nil Then Begin Error:='Memoire insuffisante.';Break;End;
   Move(S^.UV^,M^.UV^,S^.TriangleCount*3*SizeOf(TUVPoint));
  End;
  Move(S^.Vertices^,M^.Vertices^,S^.VertexCount*SizeOf(TMeshVector));
  Move(S^.Triangles^,M^.Triangles^,S^.TriangleCount*SizeOf(TMeshTriangle));
  For J:=0 To S^.VertexCount-1 Do Begin
   M^.Vertices^[J].X:=S^.Vertices^[J].X+TX;
   M^.Vertices^[J].Y:=S^.Vertices^[J].Y+DY;
   M^.Vertices^[J].Z:=S^.Vertices^[J].Z+TZ;
  End;
  M^.Minimum.X:=S^.Minimum.X+TX;M^.Maximum.X:=S^.Maximum.X+TX;
  M^.Minimum.Y:=S^.Minimum.Y+DY;M^.Maximum.Y:=S^.Maximum.Y+DY;
  M^.Minimum.Z:=S^.Minimum.Z+TZ;M^.Maximum.Z:=S^.Maximum.Z+TZ;
  Changed:=True;
 End;
 If (Error='') And Changed Then Begin
  R:=MeshUndoCopy;
  If R=Nil Then Error:='Memoire insuffisante pour annuler.'
  Else Begin
   MakeUndoRoom;RotationUndo[UndoCount]:=R;UndoBuffers[UndoCount]:=Nil;
   Inc(UndoCount);
   For I:=0 To LayerCount-1 Do If Pending[I]<>Nil Then Begin
    ReleaseMesh(Layers[I].Mesh);Layers[I].Mesh:=Pending[I];Pending[I]:=Nil;
   End;
   ImageModified:=True;
  End;
 End;
 For I:=0 To MAX_LAYERS-1 Do ReleaseMesh(Pending[I]);
 CommitGroundTranslation:=Error='';
End;

Procedure GroundDialog(Packing:Boolean);
Const ScopeNames:Array[0..3] Of String[14]=
 ('Calque actif','Groupe actif','3D visibles','Tous les 3D');
Var X,Y,MX,MY,MB,Prev,Scope,View,Count,Focus,Code:Integer;
 Selected:TMeshSelection;Shift,DX,DZ:TGroundShifts;
 FloorY,Gap,PackedW,PackedD:Double;
 Together,Valid,Done,Dirty,Editing,EditGap,ReplaceText:Boolean;
 K:Char;Input,GapText,Error,S:String;
 Function Num(V:Double):String;
 Var T:String;
 Begin Str(V:0:4,T);Num:=T;End;
 Function Hit(L,T,R,B:Integer):Boolean;
 Begin Hit:=(MX>=X+L) And (MX<=X+R) And (MY>=Y+T) And (MY<=Y+B);End;
 Procedure Button(L,T,W:Integer;Const Caption:String;On:Boolean);
 Begin
  HostButton(X+L,Y+T,X+L+W,Y+T+22,Caption,On);
 End;
 Procedure Preview;
 Var L,PX,PY,I,C,Base,BottomLine,PW,PH:Integer;
  J,Step:LongInt;M:PMesh;A:TMeshTriangle;
  Lo,Hi,MinY,MaxY,Scale,CX,CY,DY,TX:Double;
  Function Vertical(Const V:TMeshVector):Double;
  Begin If View=3 Then Vertical:=V.Z Else Vertical:=V.Y;End;
  Function Horizontal(Const V:TMeshVector):Double;
  Begin If View=1 Then Horizontal:=V.Z Else Horizontal:=V.X;End;
  Procedure Edge(U,V:LongInt);
  Var A,B:TMeshVector;
  Begin
   A:=M^.Vertices^[U];B:=M^.Vertices^[V];
   Line(Base+Round((Horizontal(A)+TX-CX)*Scale),
    Y+202-Round((Vertical(A)+DY-CY)*Scale),
    Base+Round((Horizontal(B)+TX-CX)*Scale),
    Y+202-Round((Vertical(B)+DY-CY)*Scale));
  End;
 Begin
  If View=2 Then Begin
   Scale:=MeshMin(586.0/ImgW,160.0/ImgH);
   PW:=Max(1,Round(ImgW*Scale));PH:=Max(1,Round(ImgH*Scale));
   For PY:=0 To PH-1 Do For PX:=0 To PW-1 Do Begin
    C:=Composite(LongInt(PX)*ImgW Div PW,LongInt(PY)*ImgH Div PH);
    If C=255 Then C:=LightGray;
    PutPixel(X+17+(586-PW) Div 2+PX,Y+122+(160-PH) Div 2+PY,C);
   End;
   Exit;
  End;
  Lo:=1E30;Hi:=-1E30;MinY:=FloorY;MaxY:=FloorY;
  If View=3 Then Begin MinY:=1E30;MaxY:=-1E30;End;
  For I:=0 To LayerCount-1 Do If Selected[I] Then Begin
   M:=Layers[I].Mesh;
   TX:=DX[I];If View=1 Then TX:=DZ[I];
   DY:=Shift[I];If View=3 Then DY:=DZ[I];
   Lo:=MeshMin(Lo,Horizontal(M^.Minimum)+MeshMin(0,TX));
   Hi:=MeshMax(Hi,Horizontal(M^.Maximum)+MeshMax(0,TX));
   MinY:=MeshMin(MinY,Vertical(M^.Minimum)+MeshMin(0,DY));
   MaxY:=MeshMax(MaxY,Vertical(M^.Maximum)+MeshMax(0,DY));
  End;
  If Count=0 Then Exit;
  CX:=(Lo+Hi)/2;CY:=(MinY+MaxY)/2;
  Scale:=MeshMin(274/MeshMax(Hi-Lo,1E-12),
   142/MeshMax(MaxY-MinY,1E-12));
  BottomLine:=0;
  If View<>3 Then BottomLine:=Y+202-Round((FloorY-CY)*Scale);
  For L:=0 To 1 Do Begin
   Base:=X+160+L*300;
   SetColor(Blue);
   If View<>3 Then Line(Base-142,BottomLine,Base+142,BottomLine);
   For I:=0 To LayerCount-1 Do If Selected[I] Then Begin
    M:=Layers[I].Mesh;DY:=0;TX:=0;
    If L=1 Then Begin
     TX:=DX[I];If View=1 Then TX:=DZ[I];
     DY:=Shift[I];If View=3 Then DY:=DZ[I];
    End;
    SetColor(1+(I*3) Mod 14);
    If View=3 Then Rectangle(
     Base+Round((M^.Minimum.X+TX-CX)*Scale),
     Y+202-Round((M^.Maximum.Z+DY-CY)*Scale),
     Base+Round((M^.Maximum.X+TX-CX)*Scale),
     Y+202-Round((M^.Minimum.Z+DY-CY)*Scale));
    Step:=1+M^.TriangleCount Div 1800;J:=0;
    While J<M^.TriangleCount Do Begin
     A:=M^.Triangles^[J];Edge(A.A,A.B);Edge(A.B,A.C);Edge(A.C,A.A);
     Inc(J,Step);
    End;
   End;
  End;
 End;
 Procedure Draw;
 Var I,C:Integer;VC,TC:LongInt;
 Begin
  Val(Input,FloorY,Code);Valid:=Code=0;
  If Valid Then Valid:=(FloorY>=-1E9) And (FloorY<=1E9);
  If Not Valid Then FloorY:=0;
  Gap:=0;
  If Packing Then Begin
   Val(GapText,Gap,Code);
   If (Code<>0) Or (Gap<0) Or (Gap>1E9) Then Begin
    Gap:=0;Valid:=False;
   End;
  End;
  PlanGround(Scope,FloorY,Together And Not Packing,Selected,Shift);
  If Packing Then
   PlanGroundPacking(Selected,Gap,Together,DX,DZ,PackedW,PackedD);
  Count:=0;VC:=0;TC:=0;
  For I:=0 To LayerCount-1 Do If Selected[I] Then Begin
   Inc(Count);Inc(VC,Layers[I].Mesh^.VertexCount);
   Inc(TC,Layers[I].Mesh^.TriangleCount);
  End;
  HideMouseCursor;FillRect(X,Y,X+620,Y+440,LightGray);
  DrawBevel(X,Y,X+620,Y+440,True);
  FillRect(X+3,Y+3,X+617,Y+26,Blue);SetColor(White);
  If Packing Then S:='Tasser objets au sol - rangement sur le plan X/Z'
  Else S:='Placer sur le sol - plan horizontal Y';
  OutTextXY(X+12,Y+10,S);
  For I:=0 To 3 Do Button(16+I*150,36,142,ScopeNames[I],I=Scope);
  If Packing Then Begin
   Button(16,67,142,'Dessus (X/Z)',View=3);
   Button(166,67,142,'Face (X/Y)',View=0);
   If Together Then S:='Une rangee' Else S:='Bloc compact';
  End Else Begin
   Button(16,67,142,'Face (X/Y)',View=0);
   Button(166,67,142,'Profil (Z/Y)',View=1);
   If Together Then S:='Bloc solidaire' Else S:='Objet par objet';
  End;
  Button(316,67,142,'Document',View=2);
  Button(466,67,142,S,Together);
  SetColor(Black);
  If View=2 Then S:='Image du document - cadrage actuel des calques'
  Else S:='Avant                                 Apres';
  OutTextXY(X+18,Y+105,S);
  FillRect(X+16,Y+121,X+603,Y+282,White);
  SetColor(DarkGray);Rectangle(X+16,Y+121,X+603,Y+282);
  If View<>2 Then Line(X+310,Y+121,X+310,Y+282);
  Preview;
  SetColor(Black);
  OutTextXY(X+16,Y+293,'Sol Y :');
  FillRect(X+80,Y+287,X+222,Y+306,White);
  If Editing And Not EditGap Then SetColor(Blue)
  Else SetColor(Black);
  Rectangle(X+80,Y+287,X+222,Y+306);
  OutTextXY(X+85,Y+293,Input);
  SetColor(Black);
  If Packing Then Begin
   OutTextXY(X+238,Y+293,'Ecart X/Z :');
   FillRect(X+329,Y+287,X+470,Y+306,White);
   If Editing And EditGap Then SetColor(Blue) Else SetColor(Black);
   Rectangle(X+329,Y+287,X+470,Y+306);
   OutTextXY(X+334,Y+293,GapText);
   SetColor(Black);OutTextXY(X+485,Y+293,IntToStr(Count)+' objets');
  End Else
   OutTextXY(X+240,Y+293,IntToStr(Count)+' objets / '+IntToStr(VC)+
    ' sommets / '+IntToStr(TC)+' triangles');
  For I:=0 To MAX_LAYERS-1 Do If Selected[I] Then Begin
   C:=I Mod 4;SetColor(1+(I*3) Mod 14);
   S:=Copy(Layers[I].Name,1,15)+'  dY '+Num(Shift[I]);
   If Packing And (View=3) Then S:=Copy(Layers[I].Name,1,10)+
    ' X '+Num(DX[I])+' Z '+Num(DZ[I]);
   OutTextXY(X+16+(I Div 4)*300,Y+318+C*15,Copy(S,1,36));
  End;
  If (Focus>=0) And Selected[Focus] Then Begin
   SetColor(Black);
   OutTextXY(X+16,Y+382,'Y min '+Num(Layers[Focus].Mesh^.Minimum.Y)+
    ' -> '+Num(Layers[Focus].Mesh^.Minimum.Y+Shift[Focus]));
  End Else Begin
   SetColor(Black);
   If Packing Then
    OutTextXY(X+16,Y+382,'Emprise X/Z : '+Num(PackedW)+' x '+Num(PackedD))
   Else OutTextXY(X+16,Y+382,'Y positif vers le haut. Apercu filaire.');
  End;
  Button(326,373,132,'Annuler',False);
  Button(470,373,132,'Appliquer',False);
  SetColor(Black);
  If Packing Then
   S:='Emprises des objets choisis, sans rotation. Camera conservee.'
  Else S:='Translation Y de la geometrie. Camera conservee.';
  OutTextXY(X+16,Y+404,S);
  If Not Valid Then S:='Sol : -1e9 a 1e9. Ecart : 0 a 1e9.'
  Else If Count=0 Then S:='Aucun objet 3D dans cette portee.'
  Else S:=Error;
  SetColor(Red);OutTextXY(X+16,Y+422,Copy(S,1,73));
  ShowMouseCursor;Dirty:=False;
 End;
 Procedure Apply;
 Begin
  If Valid And (Count>0) Then
   Done:=CommitGroundTranslation(Selected,DX,Shift,DZ,Error);
  Dirty:=True;
 End;
Begin
 ResetToolTip;MenuActive:=False;
 X:=(ScreenWidth-620) Div 2;Y:=(ScreenHeight-440) Div 2;HostOpen(X,Y,620,440);
 Scope:=0;If Layers[ActiveLayer].Mesh=Nil Then Scope:=2;
 View:=0;Input:='0';GapText:='0';Error:='';Focus:=-1;EditGap:=False;
 FillChar(DX,SizeOf(DX),0);FillChar(DZ,SizeOf(DZ),0);
 If Packing Then Begin View:=3;Scope:=3;End;
 Together:=False;Done:=False;Dirty:=True;Editing:=False;ReplaceText:=True;
 GetMouseStateLocal(MX,MY,Prev);
 Repeat
  If Dirty Then Draw;
  GetMouseStateLocal(MX,MY,MB);
  If ((MB And 1)<>0) And ((Prev And 1)=0) Then Begin
   If Hit(16,36,608,58) Then Scope:=Min(3,(MX-X-16) Div 150)
   Else If Hit(16,67,458,89) Then Begin
    View:=Min(2,(MX-X-16) Div 150);
    If Packing Then Case View Of 0:View:=3;1:View:=0;End;
   End
   Else If Hit(466,67,608,89) Then Together:=Not Together
   Else If Hit(80,287,222,306) Then Begin
    Editing:=True;EditGap:=False;ReplaceText:=True;
   End Else If Packing And Hit(329,287,470,306) Then Begin
    Editing:=True;EditGap:=True;ReplaceText:=True;
   End Else If Hit(16,316,608,372) Then Begin
    Focus:=Min(3,(MY-Y-316) Div 15);
    If MX>=X+316 Then Inc(Focus,4);
   End Else If Hit(326,373,458,395) Then Done:=True
   Else If Hit(470,373,602,395) Then Apply;
   Dirty:=True;
  End;
  Prev:=MB;
  If Not Done And KeyPressed Then Begin
   K:=ReadKey;
   If EditGap Then S:=GapText Else S:=Input;
   Case K Of
    #0:Begin K:=ReadKey;K:=#0;End;
    #27:Done:=True;
    #13:Begin If Dirty Then Draw;Apply;End;
    #9:Begin
     If Packing And Editing Then EditGap:=Not EditGap
     Else Editing:=Not Editing;
     ReplaceText:=True;
    End;
    #8:If Editing Then Begin
     If ReplaceText Then S:='' Else Delete(S,Length(S),1);
     ReplaceText:=False;
    End;
    '0'..'9','+','-','.',',','e','E':If Editing Then Begin
     If ReplaceText Then S:='';
     If K=',' Then K:='.';
     If Length(S)<16 Then S:=S+K;
     ReplaceText:=False;
    End;
   End;
   If (K=#8) Or (K In ['0'..'9','+','-','.',',','e','E']) Then
    If Editing Then Begin
     If EditGap Then GapText:=S Else Input:=S;
    End;
   Dirty:=True;
  End;
  Delay(10);
 Until Done;
 GetMouseStateLocal(MouseX,MouseY,MouseButtons);
 OldMouseButtons:=MouseButtons;Drawing:=False;HostClose;DrawFullUI;
End;


Function TileWrap(V,N:LongInt):LongInt;
Begin
 V:=V Mod N;If V<0 Then Inc(V,N);TileWrap:=V;
End;

Procedure TileBrush(P:PByteArr;W,H,X,Y,Radius:Integer;Color:Byte);
Var I,J:Integer;Row:LongInt;
Begin
 For J:=-Radius To Radius Do Begin
  Row:=TileWrap(LongInt(Y)+J,H)*W;
  For I:=-Radius To Radius Do If I*I+J*J<=Radius*Radius Then
   P^[Row+TileWrap(LongInt(X)+I,W)]:=Color;
 End;
End;

Function CommitTile(P:PByteArr;W,H,NX,NY,OffsetX,OffsetY:Integer;
 SingleTile:Boolean;Var Error:String):Boolean;
Var Q:PByteArr;R:PRotationUndo;I,X,Y,U,V:Integer;Size:LongInt;
Begin
 CommitTile:=False;
 If LayerCount>=MAX_LAYERS Then Begin Error:='Huit calques maximum.';Exit;End;
 Size:=LongInt(ImgW)*ImgH;Q:=PByteArr(RotationAllocate(Size));
 If Q=Nil Then Begin Error:='Memoire insuffisante.';Exit;End;
 R:=MeshUndoCopy;
 If R=Nil Then Begin
  FreeMem(Q,Size);Error:='Memoire insuffisante pour annuler.';Exit;
 End;
 If SingleTile Then Begin NX:=1;NY:=1;OffsetX:=0;OffsetY:=0;End;
 For Y:=0 To ImgH-1 Do Begin
  V:=TileWrap(Trunc(Y*1.0*NY*H/ImgH)+OffsetY,H);
  For X:=0 To ImgW-1 Do Begin
   U:=TileWrap(Trunc(X*1.0*NX*W/ImgW)+OffsetX,W);
   Q^[LongInt(Y)*ImgW+X]:=P^[LongInt(V)*W+U];
  End;
 End;
 MakeUndoRoom;RotationUndo[UndoCount]:=R;UndoBuffers[UndoCount]:=Nil;
 Inc(UndoCount);
 I:=LayerCount;Inc(LayerCount);FillChar(Layers[I],SizeOf(TLayer),0);
 Layers[I].Used:=True;Layers[I].Visible:=True;Layers[I].Opacity:=100;
 Layers[I].Pixels:=Q;Layers[I].Name:='Mosaique';
 If SingleTile Then Layers[I].Name:='Tuile unique';
 ActiveLayer:=I;SelectionActive:=False;ImageModified:=True;
 CommitTile:=True;
End;

Procedure TilePaintingDialog;
Var P,Backup:PByteArr;Bounds:TRect;Size:LongInt;
 W,H,X,Y,PW,PH,Left,Top,MX,MY,MB,Prev,NX,NY,OX,OY:Integer;
 U,V,LastU,LastV,Steps,Step:LongInt;
 Radius,Focus,Source:Integer;
 SingleView,SingleOutput,Grid,Seams,Dirty,Done,Drag,Edited:Boolean;
 Ink:Byte;K:Char;Message,S:String;
 Function Hit(L,T,R,B:Integer):Boolean;
 Begin Hit:=(MX>=X+L) And (MX<=X+R) And (MY>=Y+T) And (MY<=Y+B);End;
 Procedure Button(L,T,BW:Integer;Const Caption:String;On:Boolean);
 Begin
  HostButton(X+L,Y+T,X+L+BW,Y+T+22,Caption,On);
 End;
 Procedure LoadSource;
 Var I,J:Integer;C:Byte;
 Begin
  For J:=0 To H-1 Do For I:=0 To W-1 Do Begin
   If Source=0 Then C:=GetLayerPixel(ActiveLayer,Bounds.L+I,Bounds.T+J)
   Else C:=Composite(Bounds.L+I,Bounds.T+J);
   P^[LongInt(J)*W+I]:=C;
  End;
  Edited:=False;
 End;
 Procedure MapPreview(PX,PY:Integer;Var A,B:LongInt);
 Var RX,RY:Integer;
 Begin
  RX:=NX;RY:=NY;If SingleView Then Begin RX:=1;RY:=1;End;
  A:=LongInt(PX)*RX*W Div PW+OX;
  B:=LongInt(PY)*RY*H Div PH+OY;
 End;
 Procedure Draw;
 Var I,J,RX,RY:Integer;A,B:LongInt;C:Byte;
 Begin
  OX:=0;OY:=0;If Seams Then Begin OX:=W Div 2;OY:=H Div 2;End;
  RX:=NX;RY:=NY;If SingleView Then Begin RX:=1;RY:=1;End;
  HideMouseCursor;FillRect(X,Y,X+620,Y+440,LightGray);
  DrawBevel(X,Y,X+620,Y+440,True);
  FillRect(X+3,Y+3,X+617,Y+26,Blue);SetColor(White);
  OutTextXY(X+12,Y+10,'Peinture mosa'+#139+'que - atelier de texture');
  Button(15,36,115,'Mosaique',Not SingleView);
  Button(137,36,115,'Tuile seule',SingleView);
  Button(259,36,115,'Grille',Grid);
  Button(381,36,115,'Centrer joints',Seams);
  Button(503,36,100,'Undo trait',Edited);
  FillRect(X+15,Y+67,X+410,Y+344,DarkGray);
  For J:=0 To PH-1 Do For I:=0 To PW-1 Do Begin
   MapPreview(I,J,A,B);
   C:=P^[TileWrap(B,H)*W+TileWrap(A,W)];
   If C=255 Then Begin
    C:=White;If ((I Div 8+J Div 8) And 1)<>0 Then C:=LightGray;
   End;
   PutPixel(X+Left+I,Y+Top+J,C);
  End;
  If Grid Then Begin
   SetColor(DarkGray);
   For I:=1 To RX-1 Do
    Line(X+Left+I*PW Div RX,Y+Top,
     X+Left+I*PW Div RX,Y+Top+PH-1);
   For J:=1 To RY-1 Do
    Line(X+Left,Y+Top+J*PH Div RY,
     X+Left+PW-1,Y+Top+J*PH Div RY);
  End;
  SetColor(Black);
  OutTextXY(X+425,Y+73,'Repetitions');
  Button(425,88,84,'X '+IntToStr(NX),Focus=0);
  Button(518,88,84,'Y '+IntToStr(NY),Focus=1);
  Button(425,117,84,'- Moins',False);
  Button(518,117,84,'+ Plus',False);
  Button(425,148,177,'Rayon : '+IntToStr(Radius)+' px',Focus=2);
  Button(425,178,177,'Gomme transparente',Ink=255);
  For I:=0 To 15 Do Begin
   A:=425+(I Mod 8)*22;B:=210+(I Div 8)*22;
   FillRect(X+A,Y+B,X+A+17,Y+B+17,I);
   If Ink=I Then Begin
    SetColor(White);Rectangle(X+A,Y+B,X+A+17,Y+B+17);
   End;
  End;
  S:='Source : calque';If Source=1 Then S:='Source : visible';
  Button(425,260,177,S,False);
  Button(425,289,177,'Recharger source',False);
  S:='Sortie : mosaique';If SingleOutput Then S:='Sortie : tuile';
  Button(425,319,177,S,SingleOutput);
  SetColor(Black);
  OutTextXY(X+15,Y+357,'Tuile source '+IntToStr(W)+' x '+IntToStr(H)+
   ' px / '+IntToStr(Size)+' octets');
  OutTextXY(X+15,Y+373,'Sortie '+IntToStr(ImgW)+' x '+IntToStr(ImgH)+
   ' px / '+IntToStr(LongInt(ImgW)*ImgH)+' octets');
  OutTextXY(X+15,Y+389,'Peindre sur une tuile met a jour toutes ses copies.');
  Button(326,403,132,'Annuler',False);
  Button(470,403,132,'Creer calque',False);
  SetColor(Red);OutTextXY(X+15,Y+421,Copy(Message,1,37));
  ShowMouseCursor;Dirty:=False;
 End;
 Procedure Adjust(D:Integer);
 Begin
  Case Focus Of
   0:NX:=Max(1,Min(8,NX+D));
   1:NY:=Max(1,Min(8,NY+D));
   2:Radius:=Max(0,Min(16,Radius+D));
  End;
 End;
 Procedure Apply;
 Begin Done:=CommitTile(P,W,H,NX,NY,OX,OY,SingleOutput,Message);End;
Begin
 ResetToolTip;MenuActive:=False;
 Bounds.L:=0;Bounds.T:=0;Bounds.R:=ImgW-1;Bounds.B:=ImgH-1;
 If SelectionActive Then Begin
  Bounds.L:=Max(0,SelectionRect.L);Bounds.T:=Max(0,SelectionRect.T);
  Bounds.R:=Min(ImgW-1,SelectionRect.R);
  Bounds.B:=Min(ImgH-1,SelectionRect.B);
 End;
 W:=Bounds.R-Bounds.L+1;H:=Bounds.B-Bounds.T+1;
 If (W<1) Or (H<1) Then Exit;
 Size:=LongInt(W)*H;
 P:=PByteArr(RotationAllocate(Size));
 Backup:=PByteArr(RotationAllocate(Size));
 If (P=Nil) Or (Backup=Nil) Then Begin
  If P<>Nil Then FreeMem(P,Size);
  If Backup<>Nil Then FreeMem(Backup,Size);
  ShowDialog('Peinture mosaique','Memoire insuffisante.');Exit;
 End;
 X:=(ScreenWidth-620) Div 2;Y:=(ScreenHeight-440) Div 2;HostOpen(X,Y,620,440);
 If LongInt(W)*276>=LongInt(H)*394 Then Begin
  PW:=394;PH:=Max(1,Round(394.0*H/W));
 End Else Begin PH:=276;PW:=Max(1,Round(276.0*W/H));End;
 Left:=16+(394-PW) Div 2;Top:=68+(276-PH) Div 2;
 NX:=3;NY:=3;Radius:=1;Ink:=FgColor;Focus:=0;Source:=0;
 SingleView:=False;SingleOutput:=False;Grid:=True;Seams:=False;
 Done:=False;Dirty:=True;Drag:=False;Message:='';LoadSource;
 GetMouseStateLocal(MX,MY,Prev);
 Repeat
  If Dirty Then Draw;
  GetMouseStateLocal(MX,MY,MB);
  If ((MB And 1)<>0) And ((Prev And 1)=0) Then Begin
   If Hit(Left,Top,Left+PW-1,Top+PH-1) Then Begin
    Move(P^,Backup^,Size);Edited:=True;Drag:=True;
    MapPreview(MX-X-Left,MY-Y-Top,LastU,LastV);
    TileBrush(P,W,H,TileWrap(LastU,W),TileWrap(LastV,H),Radius,Ink);
   End Else If Hit(15,36,130,58) Then SingleView:=False
   Else If Hit(137,36,252,58) Then SingleView:=True
   Else If Hit(259,36,374,58) Then Grid:=Not Grid
   Else If Hit(381,36,496,58) Then Seams:=Not Seams
   Else If Hit(503,36,603,58) And Edited Then Begin
    Move(Backup^,P^,Size);Edited:=False;
   End Else If Hit(425,88,509,110) Then Focus:=0
   Else If Hit(518,88,602,110) Then Focus:=1
   Else If Hit(425,117,509,139) Then Adjust(-1)
   Else If Hit(518,117,602,139) Then Adjust(1)
   Else If Hit(425,148,602,170) Then Focus:=2
   Else If Hit(425,178,602,200) Then Ink:=255
   Else If Hit(425,210,600,253) Then
    Ink:=(MX-X-425) Div 22+8*((MY-Y-210) Div 22)
   Else If Hit(425,260,602,282) Then Source:=1-Source
   Else If Hit(425,289,602,311) Then LoadSource
   Else If Hit(425,319,602,341) Then SingleOutput:=Not SingleOutput
   Else If Hit(326,403,458,425) Then Done:=True
   Else If Hit(470,403,602,425) Then Apply;
   Dirty:=True;
  End;
  If (MB And 1)=0 Then Drag:=False;
  If Drag And Hit(Left,Top,Left+PW-1,Top+PH-1) Then Begin
   MapPreview(MX-X-Left,MY-Y-Top,U,V);
   If (U<>LastU) Or (V<>LastV) Then Begin
    Steps:=Abs(U-LastU);
    If Abs(V-LastV)>Steps Then Steps:=Abs(V-LastV);
    For Step:=1 To Steps Do
     TileBrush(P,W,H,TileWrap(LastU+Round((U-LastU)*1.0*Step/Steps),W),
      TileWrap(LastV+Round((V-LastV)*1.0*Step/Steps),H),Radius,Ink);
    Dirty:=True;LastU:=U;LastV:=V;
   End;
  End;
  Prev:=MB;
  If Not Done And KeyPressed Then Begin
   K:=ReadKey;
   Case K Of
    #0:K:=ReadKey;
    #27:Done:=True;
    #13:Apply;
    #9:Focus:=(Focus+1) Mod 3;
    '+':Adjust(1);
    '-':Adjust(-1);
    #26:If Edited Then Begin Move(Backup^,P^,Size);Edited:=False;End;
   End;
   Dirty:=True;
  End;
  Delay(10);
 Until Done;
 FreeMem(Backup,Size);FreeMem(P,Size);
 GetMouseStateLocal(MouseX,MouseY,MouseButtons);
 OldMouseButtons:=MouseButtons;Drawing:=False;HostClose;DrawFullUI;
End;


Procedure GenerateUV(M:PMesh;Mode,Margin:Integer;Map:PUVMap;
 Var Cells:Integer;Var Flat:LongInt;Var Coverage:Double);
Var I,J,K:LongInt;T:TMeshTriangle;P: Array[0..2] Of TMeshVector;
 U,V:Array[0..2] Of Double;
 A,B,C,D,E,F,Len,MinU,MinV,Scale,X,Y,W,H,Pad,Area:Double;
 Procedure Project(Const P:TMeshVector;Var U,V:Double);
 Begin
  Case Mode Of
   1:Begin U:=P.X;V:=P.Y;End;
   2:Begin U:=P.X;V:=P.Z;End;
   3:Begin U:=P.Z;V:=P.Y;End;
  End;
 End;
Begin
 Cells:=1;Flat:=0;Coverage:=0;Pad:=Margin/100;
 MinU:=0;MinV:=0;Scale:=0;W:=0;H:=0;
 If Mode=0 Then Begin
  While LongInt(Cells)*Cells<M^.TriangleCount Do Inc(Cells);
 End Else Begin
  Project(M^.Minimum,MinU,MinV);Project(M^.Maximum,W,H);
  W:=W-MinU;H:=H-MinV;
  Scale:=(1-2*Pad)/MeshMax(1E-30,MeshMax(W,H));
 End;
 For I:=0 To M^.TriangleCount-1 Do Begin
  T:=M^.Triangles^[I];P[0]:=M^.Vertices^[T.A];
  P[1]:=M^.Vertices^[T.B];P[2]:=M^.Vertices^[T.C];
  If Mode=0 Then Begin
   A:=Double(P[1].X)-P[0].X;B:=Double(P[1].Y)-P[0].Y;
   C:=Double(P[1].Z)-P[0].Z;
   D:=Double(P[2].X)-P[0].X;E:=Double(P[2].Y)-P[0].Y;
   F:=Double(P[2].Z)-P[0].Z;
   Len:=Sqrt(A*A+B*B+C*C);U[0]:=0;V[0]:=0;U[1]:=Len;V[1]:=0;
   U[2]:=0;V[2]:=0;
   If Len>0 Then Begin
    U[2]:=(A*D+B*E+C*F)/Len;
    V[2]:=Sqrt(Sqr(B*F-C*E)+Sqr(C*D-A*F)+Sqr(A*E-B*D))/Len;
   End;
   MinU:=MeshMin(0,U[2]);W:=MeshMax(Len,U[2])-MinU;H:=V[2];
   Scale:=(1-2*Pad)/MeshMax(1E-30,MeshMax(W,H));
   X:=I Mod Cells;Y:=I Div Cells;
   For J:=0 To 2 Do Begin
    U[J]:=(X+0.5+(U[J]-MinU-W/2)*Scale)/Cells;
    V[J]:=(Y+0.5+(V[J]-H/2)*Scale)/Cells;
   End;
  End Else For J:=0 To 2 Do Begin
   Project(P[J],X,Y);
   U[J]:=0.5+(X-MinU-W/2)*Scale;
   V[J]:=0.5+(Y-MinV-H/2)*Scale;
  End;
  Area:=Abs((U[1]-U[0])*(V[2]-V[0])-(U[2]-U[0])*(V[1]-V[0]))/2;
  If Area<=1E-15 Then Inc(Flat);
  Coverage:=Coverage+Area;
  For J:=0 To 2 Do Begin
   K:=I*3+J;Map^[K].U:=U[J];Map^[K].V:=V[J];
  End;
 End;
End;

Function ApplyUV(Index:Integer;Map:PUVMap):Boolean;
Var S,M:PMesh;R:PRotationUndo;O:TMeshOptions;Error:String;
Begin
 ApplyUV:=False;S:=Layers[Index].Mesh;DefaultMeshOptions(O);
 If Not PrepareMeshExport(S,O,False,False,False,False,1,M,Error) Then
  Exit;
 If M^.UV<>Nil Then FreeMem(M^.UV,SizeOf(TUVMap));
 M^.UV:=Map;M^.SourceSize:=S^.SourceSize;M^.Materials:=S^.Materials;
 R:=MeshUndoCopy;
 If R=Nil Then Begin M^.UV:=Nil;ReleaseMesh(M);Exit;End;
 MakeUndoRoom;RotationUndo[UndoCount]:=R;UndoBuffers[UndoCount]:=Nil;
 Inc(UndoCount);ReleaseMesh(Layers[Index].Mesh);Layers[Index].Mesh:=M;
 ImageModified:=True;ApplyUV:=True;
End;

Procedure UVDialog;
Const Modes:Array[0..3] Of String[16]=
 ('Atlas par face','Plan X/Y','Plan X/Z','Plan Z/Y');
Var M:PMesh;Map:PUVMap;Pixels:PByteArr;O:TMeshOptions;
 X,Y,MX,MY,MB,Prev,Mode,Margin,View,Cells,OldX,OldY:Integer;
 Flat:LongInt;Coverage:Double;K:Char;
 Dirty,Done,Rebuild,Drag:Boolean;S,Message:String;
 Function Hit(L,T,R,B:Integer):Boolean;
 Begin Hit:=(MX>=X+L) And (MX<=X+R) And (MY>=Y+T) And (MY<=Y+B);End;
 Procedure Button(L,T,W:Integer;Const Caption:String;On:Boolean);
 Begin
  HostButton(X+L,Y+T,X+L+W,Y+T+23,Caption,On);
 End;
 Procedure UVEdge(A,B:LongInt);
 Begin
  Line(X+16+Round(Map^[A].U*319),Y+389-Round(Map^[A].V*319),
   X+16+Round(Map^[B].U*319),Y+389-Round(Map^[B].V*319));
 End;
 Procedure Draw;
 Var PX,PY,I:Integer;J:LongInt;C:Byte;
 Begin
  If Rebuild Then Begin
   GenerateUV(M,Mode,Margin,Map,Cells,Flat,Coverage);Rebuild:=False;
  End;
  Pixels:=Nil;
  If View=2 Then RenderMesh(M,O,320,320,False,Pixels);
  HideMouseCursor;FillRect(X,Y,X+620,Y+440,LightGray);
  DrawBevel(X,Y,X+620,Y+440,True);
  FillRect(X+3,Y+3,X+617,Y+26,Blue);SetColor(White);
  OutTextXY(X+12,Y+10,'G'+#130+'n'+#130+'rer UV - carte de texture');
  Button(16,36,100,'Carte UV',View=0);
  Button(125,36,100,'Sur image',View=1);
  Button(234,36,101,'Modele 3D',View=2);
  For PY:=0 To 319 Do For PX:=0 To 319 Do Begin
   C:=White;If ((PX Div 20+PY Div 20) And 1)<>0 Then C:=LightGray;
   If View=1 Then Begin
    I:=Composite(LongInt(PX)*ImgW Div 320,LongInt(PY)*ImgH Div 320);
    If I<>255 Then C:=I;
   End;
   If Pixels<>Nil Then If Pixels^[LongInt(PY)*320+PX]<>255 Then
    C:=Pixels^[LongInt(PY)*320+PX];
   PutPixel(X+16+PX,Y+70+PY,C);
  End;
  If Pixels<>Nil Then FreeMem(Pixels,LongInt(320)*320);
  If View<>2 Then Begin
   J:=0;
   While J<M^.TriangleCount Do Begin
    If View=1 Then SetColor(Yellow) Else SetColor(Blue);
    UVEdge(J*3,J*3+1);UVEdge(J*3+1,J*3+2);UVEdge(J*3+2,J*3);
    Inc(J);
   End;
  End;
  SetColor(Black);Rectangle(X+15,Y+69,X+336,Y+390);
  OutTextXY(X+353,Y+41,'Calque : '+Copy(Layers[ActiveLayer].Name,1,22));
  For I:=0 To 3 Do Button(352,65+I*28,250,Modes[I],Mode=I);
  Button(352,181,62,'- Marge',False);Button(539,181,63,'+ Marge',False);
  SetColor(Black);OutTextXY(X+428,Y+189,IntToStr(Margin)+' %');
  OutTextXY(X+353,Y+218,IntToStr(M^.VertexCount)+' sommets');
  OutTextXY(X+353,Y+235,IntToStr(M^.TriangleCount)+' triangles');
  OutTextXY(X+353,Y+252,IntToStr(M^.TriangleCount*3)+' coordonnees UV');
  OutTextXY(X+353,Y+269,IntToStr(Flat)+' faces aplaties');
  If Mode=0 Then S:='Atlas : '+IntToStr(Cells)+' x '+IntToStr(Cells)
  Else S:='Chevauchements possibles';
  OutTextXY(X+353,Y+286,S);
  Str(Coverage*100:0:1,S);
  OutTextXY(X+353,Y+303,'Aire UV cumulee : '+S+' %');
  OutTextXY(X+353,Y+320,'Memoire : '+IntToStr(SizeOf(TUVMap))+' o');
  S:='UV existants : aucun';If M^.UV<>Nil Then S:='UV existants : remplaces';
  OutTextXY(X+353,Y+337,S);
  OutTextXY(X+353,Y+355,'OBJ : exporte les UV');
  If View=2 Then S:='Glisser pour pivoter le modele'
  Else S:='U vers la droite, V vers le haut';
  OutTextXY(X+16,Y+401,S);
  Button(352,380,115,'Annuler',False);
  Button(478,380,124,'Appliquer',False);
  SetColor(Red);OutTextXY(X+16,Y+421,Message);
  ShowMouseCursor;Dirty:=False;
 End;
 Procedure Apply;
 Begin
  If Rebuild Then Draw;
  If ApplyUV(ActiveLayer,Map) Then Begin Map:=Nil;Done:=True;End
  Else Begin Message:='Impossible de conserver les UV en memoire.';
   Dirty:=True;End;
 End;
Begin
 ResetToolTip;MenuActive:=False;M:=Layers[ActiveLayer].Mesh;
 If M=Nil Then Begin
  ShowDialog('Generer UV','Selectionnez un calque contenant un modele 3D.');
  Exit;
 End;
 Map:=PUVMap(RotationAllocate(SizeOf(TUVMap)));
 If Map=Nil Then Begin
  ShowDialog('Generer UV','Memoire insuffisante.');Exit;
 End;
 O:=Layers[ActiveLayer].MeshOptions;
 X:=(ScreenWidth-620) Div 2;Y:=(ScreenHeight-440) Div 2;HostOpen(X,Y,620,440);
 Mode:=0;Margin:=5;View:=0;Done:=False;Dirty:=True;Rebuild:=True;
 Drag:=False;Message:='';GetMouseStateLocal(MX,MY,Prev);
 Repeat
  If Dirty Then Draw;
  GetMouseStateLocal(MX,MY,MB);
  If ((MB And 1)<>0) And ((Prev And 1)=0) Then Begin
   If Hit(16,36,335,59) Then View:=Min(2,(MX-X-16) Div 109)
   Else If Hit(352,65,602,172) Then Begin
    Mode:=(MY-Y-65) Div 28;Rebuild:=True;
   End Else If Hit(352,181,414,204) Then Begin
    Margin:=Max(0,Margin-1);Rebuild:=True;
   End Else If Hit(539,181,602,204) Then Begin
    Margin:=Min(25,Margin+1);Rebuild:=True;
   End Else If Hit(352,380,467,403) Then Done:=True
   Else If Hit(478,380,602,403) Then Apply
   Else If (View=2) And Hit(16,70,335,389) Then Begin
    Drag:=True;OldX:=MX;OldY:=MY;
   End;
   Dirty:=True;
  End;
  If (MB And 1)=0 Then Drag:=False;
  If Drag And ((MX<>OldX) Or (MY<>OldY)) Then Begin
   O.RY:=Max(-3600,Min(3600,O.RY+(MX-OldX)*5));
   O.RX:=Max(-3600,Min(3600,O.RX+(MY-OldY)*5));
   OldX:=MX;OldY:=MY;Dirty:=True;
  End;
  Prev:=MB;
  If Not Done And KeyPressed Then Begin
   K:=ReadKey;
   Case K Of
    #0:K:=ReadKey;
    #27:Done:=True;
    #13:Apply;
    #9:Begin View:=(View+1) Mod 3;Dirty:=True;End;
   End;
  End;
  Delay(10);
 Until Done;
 If Map<>Nil Then FreeMem(Map,SizeOf(TUVMap));
 GetMouseStateLocal(MouseX,MouseY,MouseButtons);
 OldMouseButtons:=MouseButtons;Drawing:=False;HostClose;DrawFullUI;
End;


Function CommitPaintFalloff(Const F:TPaintFalloff;
 Const Camera:TMeshOptions;Bake:Integer):Boolean;
Var R:PRotationUndo;P:PByteArr;O:TMeshOptions;I,Source:Integer;
Begin
 CommitPaintFalloff:=False;P:=Nil;Source:=ActiveLayer;
 If Bake<>0 Then Begin
  If LayerCount>=MAX_LAYERS Then Exit;
  O:=Camera;O.Mode:=0;O.Cull:=False;
  If Not RenderMeshPaint(Layers[Source].Mesh,O,ImgW,ImgH,True,
   P,Bake,F) Then Exit;
 End;
 R:=MeshUndoCopy;
 If R=Nil Then Begin
  If P<>Nil Then FreeMem(P,LongInt(ImgW)*ImgH);
  Exit;
 End;
 MakeUndoRoom;RotationUndo[UndoCount]:=R;UndoBuffers[UndoCount]:=Nil;
 Inc(UndoCount);Layers[Source].Falloff:=F;
 If P<>Nil Then Begin
  I:=LayerCount;Inc(LayerCount);FillChar(Layers[I],SizeOf(TLayer),0);
  Layers[I].Used:=True;Layers[I].Visible:=True;Layers[I].Opacity:=100;
  Layers[I].Pixels:=P;Layers[I].Name:='Projection peinture';
  If Bake=1 Then Layers[I].Name:='Masque peinture';
  ActiveLayer:=I;SelectionActive:=False;
 End;
 ImageModified:=True;CommitPaintFalloff:=True;
End;

Procedure PaintFalloffDialog;
Const Fields:Array[0..2] Of String[16]=
 ('Angle initial','Angle limite','Opacite max.');
Var M:PMesh;P:PByteArr;O,Camera:TMeshOptions;F:TPaintFalloff;
 X,Y,MX,MY,MB,Prev,View,Output,Field,Slider,OldX,OldY:Integer;
 PW,PH,L,T:Integer;
 Dirty,Done,Orbit:Boolean;K:Char;Message,S:String;
 Function Hit(L,T,R,B:Integer):Boolean;
 Begin Hit:=(MX>=X+L) And (MX<=X+R) And (MY>=Y+T) And (MY<=Y+B);End;
 Procedure Button(L,T,W:Integer;Const Caption:String;On:Boolean);
 Begin
  HostButton(X+L,Y+T,X+L+W,Y+T+22,Caption,On);
 End;
 Function Value(I:Integer):Integer;
 Begin
  Case I Of 0:Value:=F.LowAngle;1:Value:=F.HighAngle;2:Value:=F.Opacity;End;
 End;
 Procedure SetValue(I,V:Integer);
 Var Limit:Integer;
 Begin
  Limit:=90;If I=2 Then Limit:=100;
  V:=Max(0,Min(Limit,V));
  If V=Value(I) Then Exit;
  Case I Of
   0:Begin F.LowAngle:=V;
    If F.LowAngle>F.HighAngle Then F.HighAngle:=F.LowAngle;End;
   1:Begin F.HighAngle:=V;
    If F.HighAngle<F.LowAngle Then F.LowAngle:=F.HighAngle;End;
   2:F.Opacity:=V;
  End;
  Dirty:=True;
 End;
 Procedure Preset(A,B:Byte);
 Begin F.LowAngle:=A;F.HighAngle:=B;Dirty:=True;End;
 Procedure Draw;
 Var I,J,V,Limit,PX,PY,Last:Integer;C:Byte;LabelText:String;
 Begin
  P:=Nil;RenderMeshPaint(M,O,PW,PH,False,P,View,F);
  HideMouseCursor;FillRect(X,Y,X+620,Y+440,LightGray);
  DrawBevel(X,Y,X+620,Y+440,True);
  FillRect(X+3,Y+3,X+617,Y+26,Blue);SetColor(White);
  OutTextXY(X+12,Y+10,'Att'+#130+'nuation peinture - incidence 3D');
  Button(16,36,96,'Original',View=0);
  Button(120,36,96,'Masque',View=1);
  Button(224,36,106,'Projection',View=2);
  FillRect(X+16,Y+66,X+330,Y+317,DarkGray);
  For PY:=0 To PH-1 Do For PX:=0 To PW-1 Do Begin
   C:=White;If ((PX Div 12+PY Div 12) And 1)<>0 Then C:=LightGray;
   If P<>Nil Then If P^[LongInt(PY)*PW+PX]<>255 Then
    C:=P^[LongInt(PY)*PW+PX];
   PutPixel(X+L+PX,Y+T+PY,C);
  End;
  If P<>Nil Then FreeMem(P,LongInt(PW)*PH);
  SetColor(Black);
  OutTextXY(X+16,Y+324,'Glisser : orbite de l''apercu');
  OutTextXY(X+16,Y+340,'Blanc : opacite max. / noir : aucune');
  OutTextXY(X+16,Y+356,'Incidence calculee par face');
  For I:=0 To 2 Do Begin
   J:=67+I*41;V:=Value(I);Limit:=90;If I=2 Then Limit:=100;
   If I=Field Then SetColor(Blue) Else SetColor(Black);
   LabelText:=' deg';If I=2 Then LabelText:=' %';
   OutTextXY(X+351,Y+J,Fields[I]+'  '+IntToStr(V)+LabelText);
   Line(X+353,Y+J+19,X+600,Y+J+19);
   PX:=353+Round(V*247.0/Limit);
   FillRect(X+PX-3,Y+J+14,X+PX+3,Y+J+24,Blue);
  End;
  Button(351,189,79,'30 / 45',False);
  Button(437,189,79,'45 / 75',False);
  Button(523,189,79,'60 / 90',False);
  LabelText:='Courbe lineaire';If F.Smooth Then LabelText:='Courbe douce';
  Button(351,219,145,LabelText,F.Smooth);
  Button(503,219,99,'Vue initiale',False);
  FillRect(X+353,Y+256,X+601,Y+309,White);
  SetColor(Black);Rectangle(X+353,Y+256,X+601,Y+309);
  Last:=308-Round(PaintWeight(0,F)*51);
  For I:=1 To 247 Do Begin
   J:=308-Round(PaintWeight(I*90.0/247,F)*51);
   SetColor(Blue);Line(X+352+I,Y+Last,X+353+I,Y+J);Last:=J;
  End;
  SetColor(Black);OutTextXY(X+353,Y+313,'0 deg                       90 deg');
  For I:=0 To 15 Do Begin
   J:=351+I*15;
   FillRect(X+J,Y+331,X+J+13,Y+344,I);
   If F.Ink=I Then Begin SetColor(Black);
    Rectangle(X+J-1,Y+330,X+J+14,Y+345);
   End;
  End;
  Case Output Of
   0:LabelText:='Sortie : reglages du calque';
   1:LabelText:='Sortie : nouveau masque';
   2:LabelText:='Sortie : nouveau calque peint';
  End;
  Button(351,353,251,LabelText,False);
  SetColor(Black);
  OutTextXY(X+16,Y+378,'Tab : curseur, +/- : 1 unite');
  OutTextXY(X+16,Y+398,Copy(Layers[ActiveLayer].Name,1,20)+' / '+
   IntToStr(M^.TriangleCount)+' faces');
  Button(351,385,115,'Annuler',False);
  Button(478,385,124,'Appliquer',False);
  SetColor(Red);OutTextXY(X+16,Y+421,Message);
  ShowMouseCursor;Dirty:=False;
 End;
 Procedure Apply;
 Begin
  If (Output<>0) And (LayerCount>=MAX_LAYERS) Then
   Message:='Huit calques maximum. Choisissez la sortie Reglages.'
  Else If CommitPaintFalloff(F,O,Output) Then Done:=True
  Else Message:='Application annulee ou memoire insuffisante.';
  Dirty:=True;
 End;
Begin
 ResetToolTip;MenuActive:=False;M:=Layers[ActiveLayer].Mesh;
 If M=Nil Then Begin
  ShowDialog('Attenuation peinture','Selectionnez un calque 3D.');Exit;
 End;
 F:=Layers[ActiveLayer].Falloff;
 If Not F.Configured Then Begin
  F.Configured:=True;F.LowAngle:=30;F.HighAngle:=60;
  F.Opacity:=100;F.Ink:=FgColor;F.Smooth:=False;
 End;
 Camera:=Layers[ActiveLayer].MeshOptions;Camera.Mode:=0;Camera.Cull:=False;
 O:=Camera;X:=(ScreenWidth-620) Div 2;Y:=(ScreenHeight-440) Div 2;HostOpen(X,Y,620,440);
 If LongInt(ImgW)*250>=LongInt(ImgH)*314 Then Begin
  PW:=314;PH:=Max(1,Round(314.0*ImgH/ImgW));
 End Else Begin PH:=250;PW:=Max(1,Round(250.0*ImgW/ImgH));End;
 L:=17+(314-PW) Div 2;T:=67+(250-PH) Div 2;
 View:=1;Output:=0;Field:=0;Slider:=-1;
 Done:=False;Dirty:=True;Orbit:=False;Message:='';
 GetMouseStateLocal(MX,MY,Prev);
 Repeat
  If Dirty Then Draw;
  GetMouseStateLocal(MX,MY,MB);
  If ((MB And 1)<>0) And ((Prev And 1)=0) Then Begin
   If Hit(16,36,330,58) Then View:=Min(2,(MX-X-16) Div 104)
   Else If Hit(16,66,330,317) Then Begin
    Orbit:=True;OldX:=MX;OldY:=MY;
   End Else If Hit(351,67,602,174) Then Begin
    Slider:=(MY-Y-67) Div 41;Field:=Slider;
   End Else If Hit(351,189,430,211) Then Preset(30,45)
   Else If Hit(437,189,516,211) Then Preset(45,75)
   Else If Hit(523,189,602,211) Then Preset(60,90)
   Else If Hit(351,219,496,241) Then F.Smooth:=Not F.Smooth
   Else If Hit(503,219,602,241) Then O:=Camera
   Else If Hit(351,331,590,344) Then F.Ink:=(MX-X-351) Div 15
   Else If Hit(351,353,602,375) Then Output:=(Output+1) Mod 3
   Else If Hit(351,385,466,407) Then Done:=True
   Else If Hit(478,385,602,407) Then Apply;
   Dirty:=True;
  End;
  If (MB And 1)=0 Then Begin Orbit:=False;Slider:=-1;End;
  If Slider>=0 Then Begin
   If Slider=2 Then SetValue(Slider,Round((MX-X-353)*100.0/247))
   Else SetValue(Slider,Round((MX-X-353)*90.0/247));
  End;
  If Orbit And ((MX<>OldX) Or (MY<>OldY)) Then Begin
   O.RY:=Max(-3600,Min(3600,O.RY+(MX-OldX)*5));
   O.RX:=Max(-3600,Min(3600,O.RX+(MY-OldY)*5));
   OldX:=MX;OldY:=MY;Dirty:=True;
  End;
  Prev:=MB;
  If Not Done And KeyPressed Then Begin
   K:=ReadKey;
   Case K Of
    #0:K:=ReadKey;
    #27:Done:=True;
    #13:Apply;
    #9:Field:=(Field+1) Mod 3;
    '+':SetValue(Field,Value(Field)+1);
    '-':SetValue(Field,Value(Field)-1);
   End;
   Dirty:=True;
  End;
  Delay(10);
 Until Done;
 GetMouseStateLocal(MouseX,MouseY,MouseButtons);
 OldMouseButtons:=MouseButtons;Drawing:=False;HostClose;DrawFullUI;
End;


Function CommitPaintSurface(Texture:PByteArr;Const Camera:TMeshOptions;
 Rendered,Unlit:Boolean):Boolean;
Var R:PRotationUndo;P:PByteArr;F:TPaintFalloff;I,X,Y:Integer;
 Size:LongInt;
Begin
 CommitPaintSurface:=False;
 If LayerCount>=MAX_LAYERS Then Exit;
 Size:=LongInt(ImgW)*ImgH;
 If Rendered Then Begin
  F:=Layers[ActiveLayer].Falloff;
  If Not RenderMeshSurface(Layers[ActiveLayer].Mesh,Camera,ImgW,ImgH,
   True,P,0,F,Texture,Nil,Unlit) Then Exit;
 End Else Begin
  P:=PByteArr(RotationAllocate(Size));If P=Nil Then Exit;
  For Y:=0 To ImgH-1 Do For X:=0 To ImgW-1 Do
   P^[LongInt(Y)*ImgW+X]:=Texture^[
    (LongInt(Y)*256 Div ImgH)*256+LongInt(X)*256 Div ImgW];
 End;
 R:=MeshUndoCopy;
 If R=Nil Then Begin FreeMem(P,Size);Exit;End;
 MakeUndoRoom;RotationUndo[UndoCount]:=R;UndoBuffers[UndoCount]:=Nil;
 Inc(UndoCount);
 I:=LayerCount;Inc(LayerCount);FillChar(Layers[I],SizeOf(TLayer),0);
 Layers[I].Used:=True;Layers[I].Visible:=True;Layers[I].Opacity:=100;
 Layers[I].Pixels:=P;Layers[I].Name:='Texture UV';
 If Rendered Then Layers[I].Name:='Peinture 3D';
 ActiveLayer:=I;SelectionActive:=False;ImageModified:=True;
 CommitPaintSurface:=True;
End;

Function CommitPaintTarget(Target:Integer;Texture,Base:PByteArr):Boolean;
Var R:PRotationUndo;X,Y:Integer;U,Row,Index,Offset:LongInt;
Begin
 CommitPaintTarget:=False;
 If (Target<0) Or (Target>=LayerCount) Then Exit;
 If (Layers[Target].Mesh<>Nil) Or (Layers[Target].Pixels=Nil) Then Exit;
 R:=MeshUndoCopy;If R=Nil Then Exit;
 MakeUndoRoom;RotationUndo[UndoCount]:=R;UndoBuffers[UndoCount]:=Nil;
 Inc(UndoCount);
 For Y:=0 To ImgH-1 Do Begin
  Row:=(LongInt(Y)*256 Div ImgH)*256;Offset:=LongInt(Y)*ImgW;
  For X:=0 To ImgW-1 Do Begin
   U:=LongInt(X)*256 Div ImgW;Index:=Row+U;
   If Texture^[Index]<>Base^[Index] Then
    Layers[Target].Pixels^[Offset+X]:=Texture^[Index];
  End;
 End;
 ImageModified:=True;CommitPaintTarget:=True;
End;

Function ProjectPaintLayer(Source,W,H,Opacity:Integer;Hits:PPaintHits;
 Texture:PByteArr):LongInt;
Var X,Y,SX,SY,Amount,U,V:Integer;Entry,Index,N:LongInt;
 Ink,Previous:Byte;A:Double;
Begin
 N:=0;
 For Y:=0 To H-1 Do Begin
  SY:=LongInt(Y)*ImgH Div H;
  For X:=0 To W-1 Do Begin
   Entry:=Hits^[LongInt(Y)*W+X];
   If Entry<0 Then Continue;
   Amount:=(Entry Shr 16)*Opacity Div 100;
   If Amount=0 Then Continue;
   SX:=LongInt(X)*ImgW Div W;
   Ink:=GetLayerPixel(Source,SX,SY);If Ink=255 Then Continue;
   Index:=Entry And 65535;Previous:=Texture^[Index];
   U:=Index And 255;V:=Index Shr 8;
   If Amount=100 Then Texture^[Index]:=Ink
   Else If Previous=255 Then Begin
    If Amount*16>100*((U Mod 4)*4+(V Mod 4)) Then Texture^[Index]:=Ink;
   End Else Begin
    A:=Amount/100;
    Texture^[Index]:=BlurPalette(
     VGA_R[Previous]*(1-A)+VGA_R[Ink]*A,
     VGA_G[Previous]*(1-A)+VGA_G[Ink]*A,
     VGA_B[Previous]*(1-A)+VGA_B[Ink]*A,U,V,False);
   End;
   If Previous<>Texture^[Index] Then Inc(N);
  End;
 End;
 ProjectPaintLayer:=N;
End;

Procedure PaintSystemDialog(TargetMode,ProjectionMode:Boolean);
Var M:PMesh;P,Texture,Backup,Base,Shown:PByteArr;Hits:PPaintHits;
 Camera,Original:TMeshOptions;F:TPaintFalloff;
 X,Y,MX,MY,MB,Prev,LastX,LastY,DX,DY,I,Radius,Opacity:Integer;
 L,T,PW,PH,SizeChoice,Step,Target:Integer;
 Changes,Projected:LongInt;Compare,SourceView:Boolean;
 Ink:Byte;K:Char;Dirty,Done,Drag,Orbit,Unlit,Rendered,Edited:Boolean;
 UseFalloff,HasPreview:Boolean;Message,S:String;
 Function Hit(L,T,R,B:Integer):Boolean;
 Begin Hit:=(MX>=X+L) And (MX<=X+R) And (MY>=Y+T) And (MY<=Y+B);End;
 Procedure Button(L,T,W:Integer;Const Caption:String;On:Boolean);
 Begin
  HostButton(X+L,Y+T,X+L+W,Y+T+22,Caption,On);
 End;
 Procedure Source(CompositeSource:Boolean);
 Var I,J:Integer;
 Begin
  For J:=0 To 255 Do For I:=0 To 255 Do
   If CompositeSource Then Texture^[LongInt(J)*256+I]:=
    Composite(LongInt(I)*ImgW Div 256,LongInt(J)*ImgH Div 256)
   Else Texture^[LongInt(J)*256+I]:=255;
 End;
 Procedure LoadTarget;
 Var U,V:Integer;
 Begin
  For V:=0 To 255 Do For U:=0 To 255 Do
   Base^[LongInt(V)*256+U]:=GetLayerPixel(Target,
    Min(ImgW-1,(LongInt(U)*ImgW+255) Div 256),
    Min(ImgH-1,(LongInt(V)*ImgH+255) Div 256));
  Move(Base^,Texture^,65536);Edited:=False;Compare:=False;
 End;
 Procedure NextTarget(Direction:Integer);
 Var I,N:Integer;
 Begin
  If Changes<>0 Then Begin
   Message:='Retablissez la cible avant de changer de calque.';Exit;
  End;
  N:=Target;
  For I:=1 To LayerCount Do Begin
   N:=(N+Direction+LayerCount) Mod LayerCount;
   If (Layers[N].Mesh=Nil) And (Layers[N].Pixels<>Nil) Then Begin
    Target:=N;
    If TargetMode Then LoadTarget;
    Message:='';Exit;
   End;
  End;
 End;
 Procedure SaveStroke;
 Begin Move(Texture^,Backup^,65536);Edited:=True;End;
 Procedure Stamp(PX,PY:Integer);
 Var U,V,I,J,Weight,Amount:Integer;Entry,Index:LongInt;
  Old:Byte;A:Double;
 Begin
  If Compare Or SourceView Then Exit;
  Weight:=100;
  If (PX>=350) And (PX<606) And (PY>=68) And (PY<324) Then Begin
   U:=PX-350;V:=PY-68;
  End Else If HasPreview And (PX>=L) And (PX<L+PW) And
   (PY>=T) And (PY<T+PH) Then Begin
   Entry:=Hits^[LongInt(PY-T)*PW+PX-L];If Entry<0 Then Exit;
   Weight:=Entry Shr 16;U:=Entry And 255;V:=(Entry Shr 8) And 255;
  End Else Exit;
  Amount:=Weight*Opacity Div 100;
  If Amount=0 Then Exit;
  A:=Amount/100;
  For J:=Max(0,V-Radius) To Min(255,V+Radius) Do
   For I:=Max(0,U-Radius) To Min(255,U+Radius) Do
    If Sqr(I-U)+Sqr(J-V)<=Sqr(Radius) Then Begin
     Index:=LongInt(J)*256+I;Old:=Texture^[Index];
     If Amount=100 Then Texture^[Index]:=Ink
     Else If Old=255 Then Begin
      If Amount*16>100*((I Mod 4)*4+(J Mod 4)) Then
       Texture^[Index]:=Ink;
     End Else Texture^[Index]:=BlurPalette(
      VGA_R[Old]*(1-A)+VGA_R[Ink]*A,VGA_G[Old]*(1-A)+VGA_G[Ink]*A,
      VGA_B[Old]*(1-A)+VGA_B[Ink]*A,I,J,False);
    End;
  Dirty:=True;
 End;
 Procedure Draw;
 Var I,J,C,B:Integer;N:LongInt;
 Begin
  F:=Layers[ActiveLayer].Falloff;
  F.Configured:=F.Configured And UseFalloff;
  Shown:=Texture;Changes:=0;
  If TargetMode Then Begin
   For N:=0 To 65535 Do If Base^[N]<>Texture^[N] Then Inc(Changes);
   If Compare Then Shown:=Base;
  End;
  HasPreview:=RenderMeshSurface(M,Camera,PW,PH,False,P,0,F,Shown,
   Hits,Unlit);
  HideMouseCursor;FillRect(X,Y,X+620,Y+440,LightGray);
  DrawBevel(X,Y,X+620,Y+440,True);
  FillRect(X+3,Y+3,X+617,Y+26,Blue);SetColor(White);
  If ProjectionMode Then S:='Calque de peinture - projection vers les UV'
  Else If TargetMode Then S:='Peindre sur texture cible - modele et carte UV'
  Else S:='Syst'+#138+'me de peinture - modele et texture UV';
  OutTextXY(X+12,Y+10,S);
  Button(16,35,111,'Sans lumiere',Unlit);
  Button(135,35,105,'Vue initiale',False);
  Button(248,35,94,'Attenuation',UseFalloff);
  If TargetMode Or ProjectionMode Then Begin
   Button(350,35,35,'<',False);Button(570,35,35,'>',False);
   Button(393,35,169,Copy(Layers[Target].Name,1,19),
    TargetMode Or SourceView);
  End Else Begin
   Button(350,35,122,'Image source',False);
   Button(480,35,125,'Vider texture',False);
  End;
  FillRect(X+16,Y+68,X+271,Y+323,DarkGray);
  For J:=0 To 255 Do For I:=0 To 255 Do Begin
   B:=White;If ((I Div 12+J Div 12) And 1)<>0 Then B:=LightGray;
   If SourceView Then C:=GetLayerPixel(Target,
    LongInt(I)*ImgW Div 256,LongInt(J)*ImgH Div 256)
   Else C:=Shown^[LongInt(J)*256+I];
   If C=255 Then C:=B;
   PutPixel(X+350+I,Y+68+J,C);
  End;
  If HasPreview Then Begin
   For J:=0 To PH-1 Do For I:=0 To PW-1 Do Begin
    C:=P^[LongInt(J)*PW+I];
    If C=255 Then Begin C:=White;
     If ((I Div 12+J Div 12) And 1)<>0 Then C:=LightGray;End;
    PutPixel(X+L+I,Y+T+J,C);
   End;
   FreeMem(P,LongInt(PW)*PH);
  End;
  For I:=0 To 15 Do Begin
   J:=285+(I Mod 4)*14;B:=81+(I Div 4)*17;
   FillRect(X+J,Y+B,X+J+11,Y+B+12,I);
   If Ink=I Then Begin SetColor(Black);
    Rectangle(X+J-1,Y+B-1,X+J+12,Y+B+13);End;
  End;
  Button(279,159,65,'Undo',Edited);
  Button(279,187,65,'Rayon',SizeChoice=0);
  Button(279,215,65,'Opac.',SizeChoice=1);
  Button(279,243,30,'-',False);Button(314,243,30,'+',False);
  SetColor(Black);
  OutTextXY(X+280,Y+277,IntToStr(Radius)+' px');
  OutTextXY(X+280,Y+294,IntToStr(Opacity)+' %');
  OutTextXY(X+16,Y+332,'Modele : bouton droit pour pivoter');
  S:='Texture diffuse : 256 x 256';
  If SourceView Then S:='Image source : '+IntToStr(ImgW)+' x '+IntToStr(ImgH);
  OutTextXY(X+350,Y+332,S);
  OutTextXY(X+16,Y+350,'Bouton gauche : peindre dans les deux vues');
  OutTextXY(X+16,Y+367,IntToStr(M^.TriangleCount)+' faces / 64 Kio UV');
  If TargetMode Then Begin
   S:='Comparer : apres';If Compare Then S:='Comparer : avant';
   Button(350,351,145,S,Compare);
   Button(503,351,102,'Retablir',False);
   SetColor(Black);OutTextXY(X+16,Y+385,
    IntToStr(Changes)+' texels modifies / cible '+IntToStr(ImgW)+' x '+
    IntToStr(ImgH));
  End Else Begin
   S:='Sortie : texture UV';If Rendered Then S:='Sortie : rendu 3D';
   If ProjectionMode Then Begin
    If Rendered Then S:='Sortie : rendu 3D' Else S:='Sortie : UV';
    Button(350,351,120,S,Rendered);
    Button(480,351,125,'Projeter source',False);
    SetColor(Black);OutTextXY(X+16,Y+385,
     IntToStr(Projected)+' ecritures UV lors de la projection');
   End Else Button(350,351,255,S,Rendered);
  End;
  Button(350,385,119,'Annuler',False);
  S:='Creer calque';If TargetMode Then S:='Appliquer';
  Button(480,385,125,S,False);
  SetColor(Red);OutTextXY(X+16,Y+421,Message);
  ShowMouseCursor;Dirty:=False;
 End;
 Procedure Adjust(D:Integer);
 Begin
  If SizeChoice=0 Then Radius:=Max(0,Min(16,Radius+D))
  Else Opacity:=Max(0,Min(100,Opacity+D*5));
 End;
 Procedure UndoStroke;
 Begin
  If Edited Then Begin Move(Backup^,Texture^,65536);Edited:=False;End;
 End;
 Procedure ProjectSource;
 Begin
  If Not HasPreview Then Begin Message:='Apercu 3D indisponible.';Exit;End;
  SaveStroke;
  Projected:=ProjectPaintLayer(Target,PW,PH,Opacity,Hits,Texture);
  SourceView:=False;Message:='';
  If Projected=0 Then Message:='Aucun changement sur les zones visibles.';
 End;
 Procedure Apply;
 Begin
  If TargetMode Then Begin
   If Changes=0 Then Done:=True
   Else If CommitPaintTarget(Target,Texture,Base) Then Done:=True
   Else Message:='Impossible de modifier la cible.';
   Exit;
  End;
  If CommitPaintSurface(Texture,Camera,Rendered,Unlit) Then Done:=True
  Else If LayerCount>=MAX_LAYERS Then Message:='Huit calques maximum.'
  Else Message:='Operation annulee ou memoire insuffisante.';
 End;
Begin
 ResetToolTip;MenuActive:=False;M:=Layers[ActiveLayer].Mesh;
 If (M=Nil) Or (M^.UV=Nil) Then Begin
  ShowDialog('Systeme de peinture','Choisissez un calque 3D avec des UV.');
  Exit;
 End;
 Target:=-1;Base:=Nil;Changes:=0;Compare:=False;
 Projected:=0;SourceView:=False;
 If TargetMode Or ProjectionMode Then Begin
  For I:=LayerCount-1 DownTo 0 Do
   If (Layers[I].Mesh=Nil) And (Layers[I].Pixels<>Nil) Then Begin
    Target:=I;Break;
   End;
  If Target<0 Then Begin
   ShowDialog('Texture cible','Ajoutez un calque raster pour la texture.');
   Exit;
  End;
  If TargetMode Then Base:=PByteArr(RotationAllocate(65536));
 End;
 Texture:=PByteArr(RotationAllocate(65536));
 Backup:=PByteArr(RotationAllocate(65536));
 Hits:=PPaintHits(RotationAllocate(SizeOf(TPaintHits)));
 If (Texture=Nil) Or (Backup=Nil) Or (Hits=Nil) Or
  (TargetMode And (Base=Nil)) Then Begin
  If Base<>Nil Then FreeMem(Base,65536);
  If Texture<>Nil Then FreeMem(Texture,65536);
  If Backup<>Nil Then FreeMem(Backup,65536);
  If Hits<>Nil Then FreeMem(Hits,SizeOf(TPaintHits));
  ShowDialog('Systeme de peinture','Memoire insuffisante.');Exit;
 End;
 If TargetMode Then LoadTarget Else Source(False);
 Original:=Layers[ActiveLayer].MeshOptions;
 Original.Mode:=0;Camera:=Original;
 If ImgW>=ImgH Then Begin PW:=256;PH:=Max(1,Round(256.0*ImgH/ImgW));End
 Else Begin PH:=256;PW:=Max(1,Round(256.0*ImgW/ImgH));End;
 L:=16+(256-PW) Div 2;T:=68+(256-PH) Div 2;
 X:=(ScreenWidth-620) Div 2;Y:=(ScreenHeight-440) Div 2;HostOpen(X,Y,620,440);
 Ink:=FgColor;Radius:=2;Opacity:=100;SizeChoice:=0;Message:='';
 Done:=False;Dirty:=True;Drag:=False;Orbit:=False;Edited:=False;
 Unlit:=False;Rendered:=True;UseFalloff:=Layers[ActiveLayer].Falloff.Configured;
 GetMouseStateLocal(MX,MY,Prev);
 Repeat
  If Dirty Then Draw;
  GetMouseStateLocal(MX,MY,MB);
  If ((MB And 2)<>0) And ((Prev And 2)=0) And
   Hit(16,68,271,323) Then Begin Orbit:=True;LastX:=MX;LastY:=MY;End;
  If (MB And 2)=0 Then Orbit:=False;
  If Orbit And ((LastX<>MX) Or (LastY<>MY)) Then Begin
   Camera.RY:=Max(-3600,Min(3600,Camera.RY+(MX-LastX)*5));
   Camera.RX:=Max(-3600,Min(3600,Camera.RX+(MY-LastY)*5));
   LastX:=MX;LastY:=MY;Dirty:=True;
  End;
  If ((MB And 1)<>0) And ((Prev And 1)=0) And Not Orbit Then Begin
   If Not Compare And Not SourceView And
    (Hit(16,68,271,323) Or Hit(350,68,605,323)) Then Begin
    SaveStroke;Drag:=True;LastX:=MX;LastY:=MY;Stamp(MX-X,MY-Y);
   End Else If Hit(16,35,127,57) Then Unlit:=Not Unlit
   Else If Hit(135,35,240,57) Then Camera:=Original
   Else If Hit(248,35,342,57) Then Begin
    If Layers[ActiveLayer].Falloff.Configured Then UseFalloff:=Not UseFalloff
    Else Message:='Reglez d''abord Attenuation peinture.';
   End Else If (TargetMode Or ProjectionMode) And
    Hit(350,35,385,57) Then NextTarget(-1)
   Else If (TargetMode Or ProjectionMode) And
    Hit(570,35,605,57) Then NextTarget(1)
   Else If ProjectionMode And Hit(393,35,562,57) Then
    SourceView:=Not SourceView
   Else If Not (TargetMode Or ProjectionMode) And
    Hit(350,35,472,57) Then Begin
    SaveStroke;Source(True);
   End Else If Not (TargetMode Or ProjectionMode) And
    Hit(480,35,605,57) Then Begin
    SaveStroke;Source(False);
   End
   Else If Hit(285,81,340,147) Then
    Ink:=Min(15,(MX-X-285) Div 14+4*((MY-Y-81) Div 17))
   Else If Hit(279,159,344,181) Then UndoStroke
   Else If Hit(279,187,344,209) Then SizeChoice:=0
   Else If Hit(279,215,344,237) Then SizeChoice:=1
   Else If Hit(279,243,309,265) Then Adjust(-1)
   Else If Hit(314,243,344,265) Then Adjust(1)
   Else If TargetMode And Hit(350,351,495,373) Then Compare:=Not Compare
   Else If TargetMode And Hit(503,351,605,373) Then Begin
    SaveStroke;Move(Base^,Texture^,65536);Compare:=False;Message:='';
   End Else If ProjectionMode And Hit(480,351,605,373) Then
    ProjectSource
   Else If Not TargetMode And Hit(350,351,605,373) Then
    Rendered:=Not Rendered
   Else If Hit(350,385,469,407) Then Done:=True
   Else If Hit(480,385,605,407) Then Apply;
   Dirty:=True;
  End;
  If ((MB And 1)=0) Or Orbit Then Drag:=False;
  If Drag And ((MX<>LastX) Or (MY<>LastY)) Then Begin
   DX:=MX-LastX;DY:=MY-LastY;I:=Max(Abs(DX),Abs(DY));
   For Step:=1 To I Do
    Stamp(LastX-X+Round(DX*1.0*Step/I),
     LastY-Y+Round(DY*1.0*Step/I));
   LastX:=MX;LastY:=MY;
  End;
  Prev:=MB;
  If Not Done And KeyPressed Then Begin
   K:=ReadKey;
   Case K Of
    #0:K:=ReadKey;
    #27:Done:=True;
    #13:Apply;
    #26:UndoStroke;
    '+':Adjust(1);
    '-':Adjust(-1);
   End;
   Dirty:=True;
  End;
  Delay(10);
 Until Done;
 FreeMem(Hits,SizeOf(TPaintHits));FreeMem(Backup,65536);
 FreeMem(Texture,65536);If Base<>Nil Then FreeMem(Base,65536);
 GetMouseStateLocal(MouseX,MouseY,MouseButtons);
 OldMouseButtons:=MouseButtons;Drawing:=False;HostClose;DrawFullUI;
End;



Function IsPaintable(Value:Byte;Threshold:Integer):Boolean;
Begin IsPaintable:=(Value<>255) And (Value>0) And (Value>=Threshold);End;

Procedure PaintableBounds(P:PByteArr;W,H,Threshold:Integer;
 Var Bounds:TRect;Var Visible,Selected:LongInt);
Var X,Y:Integer;C:Byte;
Begin
 Bounds.L:=W;Bounds.T:=H;Bounds.R:=-1;Bounds.B:=-1;
 Visible:=0;Selected:=0;
 For Y:=0 To H-1 Do For X:=0 To W-1 Do Begin
  C:=P^[LongInt(Y)*W+X];
  If C<>255 Then Inc(Visible);
  If IsPaintable(C,Threshold) Then Begin
   Inc(Selected);
   Bounds.L:=Min(Bounds.L,X);Bounds.R:=Max(Bounds.R,X);
   Bounds.T:=Min(Bounds.T,Y);Bounds.B:=Max(Bounds.B,Y);
  End;
 End;
End;

Function CommitPaintable(P:PByteArr;Threshold:Integer;
 Mask,SelectBounds:Boolean;Const Bounds:TRect):Boolean;
Var R:PRotationUndo;I:Integer;J,Size:LongInt;Q:PByteArr;
Begin
 CommitPaintable:=False;Q:=Nil;Size:=LongInt(ImgW)*ImgH;
 If Mask Then Begin
  If LayerCount>=MAX_LAYERS Then Exit;
  Q:=PByteArr(RotationAllocate(Size));If Q=Nil Then Exit;
  For J:=0 To Size-1 Do Begin
   Q^[J]:=Black;If IsPaintable(P^[J],Threshold) Then Q^[J]:=White;
  End;
 End;
 R:=MeshUndoCopy;
 If R=Nil Then Begin If Q<>Nil Then FreeMem(Q,Size);Exit;End;
 MakeUndoRoom;RotationUndo[UndoCount]:=R;UndoBuffers[UndoCount]:=Nil;
 Inc(UndoCount);
 If Mask Then Begin
  I:=LayerCount;Inc(LayerCount);FillChar(Layers[I],SizeOf(TLayer),0);
  Layers[I].Used:=True;Layers[I].Visible:=True;Layers[I].Opacity:=100;
  Layers[I].Pixels:=Q;Layers[I].Name:='Zones peignables';
  ImageModified:=True;
 End;
 If SelectBounds Then Begin SelectionActive:=True;SelectionRect:=Bounds;End;
 CommitPaintable:=True;
End;

Procedure PaintableDialog;
Var M:PMesh;O:TMeshOptions;F:TPaintFalloff;P,Full:PByteArr;Bounds:TRect;
 X,Y,MX,MY,MB,Prev,PW,PH,L,T,View,Threshold,OldX,OldY:Integer;
 Visible,Selected:LongInt;K:Char;
 Dirty,Rebuild,Done,Drag,Mask,SelectBounds:Boolean;S,Message:String;
 Function Hit(L,T,R,B:Integer):Boolean;
 Begin Hit:=(MX>=X+L) And (MX<=X+R) And (MY>=Y+T) And (MY<=Y+B);End;
 Procedure Button(L,T,W:Integer;Const Caption:String;On:Boolean);
 Begin
  HostButton(X+L,Y+T,X+L+W,Y+T+22,Caption,On);
 End;
 Procedure Draw;
 Var I,J,Pct:Integer;C,V:Byte;
 Begin
  If Rebuild Then Begin
   If P<>Nil Then FreeMem(P,LongInt(PW)*PH);
   If Not RenderMeshPaint(M,O,PW,PH,False,P,3,F) Then
    Message:='Apercu indisponible.';
   Rebuild:=False;
  End;
  Visible:=0;Selected:=0;
  If P<>Nil Then PaintableBounds(P,PW,PH,Threshold,Bounds,Visible,Selected);
  HideMouseCursor;FillRect(X,Y,X+620,Y+440,LightGray);
  DrawBevel(X,Y,X+620,Y+440,True);
  FillRect(X+3,Y+3,X+617,Y+26,Blue);SetColor(White);
  OutTextXY(X+12,Y+10,'S'+#130+'lection zones peignables - analyse 3D');
  Button(16,36,110,'Superposition',View=0);
  Button(135,36,110,'Masque',View=1);
  Button(254,36,110,'Incidence',View=2);
  FillRect(X+16,Y+67,X+364,Y+343,DarkGray);
  If P<>Nil Then For J:=0 To PH-1 Do For I:=0 To PW-1 Do Begin
   V:=P^[LongInt(J)*PW+I];C:=Black;
   Case View Of
    0:Begin
     C:=Composite(LongInt(I)*ImgW Div PW,LongInt(J)*ImgH Div PH);
     If C=255 Then C:=LightGray;
     If IsPaintable(V,Threshold) And ((I+J) Mod 4<2) Then C:=LightGreen;
    End;
    1:If IsPaintable(V,Threshold) Then C:=White;
    2:If V<>255 Then Begin
     C:=Red;
     If V>0 Then C:=Yellow;
     If IsPaintable(V,Threshold) Then C:=Green;
    End;
   End;
   PutPixel(X+L+I,Y+T+J,C);
  End;
  SetColor(Black);
  OutTextXY(X+380,Y+43,'Seuil : '+IntToStr(Threshold)+' %');
  Button(380,63,64,'- 1',False);Button(451,63,64,'+ 1',False);
  Button(522,63,82,'50 %',Threshold=50);
  OutTextXY(X+380,Y+100,'Angles : '+IntToStr(F.LowAngle)+' / '+
   IntToStr(F.HighAngle)+' deg');
  OutTextXY(X+380,Y+118,'Opacite max. : '+IntToStr(F.Opacity)+' %');
  S:='Lineaire';If F.Smooth Then S:='Adoucie';
  OutTextXY(X+380,Y+136,'Courbe : '+S);
  OutTextXY(X+380,Y+163,'Pixels visibles : '+IntToStr(Visible));
  OutTextXY(X+380,Y+181,'Peignables : '+IntToStr(Selected));
  Pct:=0;If Visible>0 Then Pct:=Round(Selected*100.0/Visible);
  OutTextXY(X+380,Y+199,'Couverture : '+IntToStr(Pct)+' %');
  OutTextXY(X+380,Y+224,'Bilan sur l''apercu');
  Button(380,249,224,'Creer le masque exact',Mask);
  Button(380,279,224,'Selection rectangulaire',SelectBounds);
  OutTextXY(X+380,Y+315,'Les faces cachees sont exclues.');
  OutTextXY(X+16,Y+353,'Glisser : pivoter la vue d''analyse');
  OutTextXY(X+16,Y+371,'Incidence : vert admis, jaune faible, rouge nul.');
  OutTextXY(X+16,Y+405,'Le rectangle englobe les pixels blancs du masque.');
  Button(380,376,103,'Annuler',False);
  Button(491,376,113,'Appliquer',False);
  SetColor(Red);OutTextXY(X+16,Y+420,Copy(Message,1,73));
  ShowMouseCursor;Dirty:=False;
 End;
 Procedure Apply;
 Begin
  If Not (Mask Or SelectBounds) Then Message:='Choisissez une sortie.'
  Else If Mask And (LayerCount>=MAX_LAYERS) Then
   Message:='Huit calques maximum. Decochez le masque.'
  Else If RenderMeshPaint(M,O,ImgW,ImgH,True,Full,3,F) Then Begin
   PaintableBounds(Full,ImgW,ImgH,Threshold,Bounds,Visible,Selected);
   If Selected=0 Then Message:='Aucun pixel peignable pour ce seuil.'
   Else If CommitPaintable(Full,Threshold,Mask,SelectBounds,Bounds) Then
    Done:=True
   Else Message:='Memoire insuffisante pour appliquer la sortie.';
   FreeMem(Full,LongInt(ImgW)*ImgH);
  End Else Message:='Calcul annule ou memoire insuffisante.';
  Dirty:=True;
 End;
Begin
 ResetToolTip;MenuActive:=False;M:=Layers[ActiveLayer].Mesh;
 If M=Nil Then Begin
  ShowDialog('Zones peignables','Selectionnez un calque 3D.');Exit;
 End;
 O:=Layers[ActiveLayer].MeshOptions;O.Mode:=0;O.Cull:=False;
 F:=Layers[ActiveLayer].Falloff;
 If Not F.Configured Then Begin
  F.LowAngle:=30;F.HighAngle:=60;F.Opacity:=100;F.Smooth:=False;
 End;
 If LongInt(ImgW)*275>=LongInt(ImgH)*347 Then Begin
  PW:=347;PH:=Max(1,Round(347.0*ImgH/ImgW));
 End Else Begin PH:=275;PW:=Max(1,Round(275.0*ImgW/ImgH));End;
 L:=17+(347-PW) Div 2;T:=68+(275-PH) Div 2;
 X:=(ScreenWidth-620) Div 2;Y:=(ScreenHeight-440) Div 2;HostOpen(X,Y,620,440);
 P:=Nil;View:=0;Threshold:=50;Message:='';
 Dirty:=True;Rebuild:=True;Done:=False;Drag:=False;
 Mask:=LayerCount<MAX_LAYERS;SelectBounds:=True;
 GetMouseStateLocal(MX,MY,Prev);
 Repeat
  If Dirty Then Draw;
  GetMouseStateLocal(MX,MY,MB);
  If ((MB And 1)<>0) And ((Prev And 1)=0) Then Begin
   If Hit(16,36,364,58) Then View:=Min(2,(MX-X-16) Div 119)
   Else If Hit(16,67,364,343) Then Begin Drag:=True;OldX:=MX;OldY:=MY;End
   Else If Hit(380,63,444,85) Then Threshold:=Max(1,Threshold-1)
   Else If Hit(451,63,515,85) Then Threshold:=Min(100,Threshold+1)
   Else If Hit(522,63,604,85) Then Threshold:=50
   Else If Hit(380,249,604,271) Then Mask:=Not Mask
   Else If Hit(380,279,604,301) Then SelectBounds:=Not SelectBounds
   Else If Hit(380,376,483,398) Then Done:=True
   Else If Hit(491,376,604,398) Then Apply;
   Dirty:=True;
  End;
  If (MB And 1)=0 Then Drag:=False;
  If Drag And ((MX<>OldX) Or (MY<>OldY)) Then Begin
   O.RY:=Max(-3600,Min(3600,O.RY+(MX-OldX)*5));
   O.RX:=Max(-3600,Min(3600,O.RX+(MY-OldY)*5));
   OldX:=MX;OldY:=MY;Dirty:=True;Rebuild:=True;
  End;
  Prev:=MB;
  If Not Done And KeyPressed Then Begin
   K:=ReadKey;
   Case K Of
    #0:K:=ReadKey;
    #27:Done:=True;
    #13:Apply;
    #9:View:=(View+1) Mod 3;
    '+':Threshold:=Min(100,Threshold+1);
    '-':Threshold:=Max(1,Threshold-1);
   End;
   Dirty:=True;
  End;
  Delay(10);
 Until Done;
 If P<>Nil Then FreeMem(P,LongInt(PW)*PH);
 GetMouseStateLocal(MouseX,MouseY,MouseButtons);
 OldMouseButtons:=MouseButtons;Drawing:=False;HostClose;DrawFullUI;
End;


Type TSplitIndex=Array[0..119999] Of LongInt;
 PSplitIndex=^TSplitIndex;
 TSplitMeshes=Array[0..MAX_LAYERS-1] Of PMesh;
 TSplitPixels=Array[0..MAX_LAYERS-1] Of PByteArr;

Function LabelMeshParts(M:PMesh;Labels:PSplitIndex):LongInt;
Var Parent,Ids:PSplitIndex;I,J,R,A:LongInt;T:TMeshTriangle;
 Function Root(V:LongInt):LongInt;
 Begin
  While Parent^[V]<>V Do Begin
   Parent^[V]:=Parent^[Parent^[V]];V:=Parent^[V];
  End;
  Root:=V;
 End;
Begin
 LabelMeshParts:=-1;
 Parent:=PSplitIndex(RotationAllocate(SizeOf(TSplitIndex)));
 Ids:=PSplitIndex(RotationAllocate(SizeOf(TSplitIndex)));
 If (Parent<>Nil) And (Ids<>Nil) Then Begin
  FillChar(Ids^,SizeOf(TSplitIndex),255);
  For I:=0 To M^.VertexCount-1 Do Parent^[I]:=I;
  For I:=0 To M^.TriangleCount-1 Do Begin
   T:=M^.Triangles^[I];A:=Root(T.A);R:=Root(T.B);Parent^[R]:=A;
   R:=Root(T.C);Parent^[R]:=A;
  End;
  J:=0;
  For I:=0 To M^.TriangleCount-1 Do Begin
   R:=Root(M^.Triangles^[I].A);
   If Ids^[R]<0 Then Begin Ids^[R]:=J;Inc(J);End;
   Labels^[I]:=Ids^[R];
  End;
  LabelMeshParts:=J;
 End;
 If Parent<>Nil Then FreeMem(Parent,SizeOf(TSplitIndex));
 If Ids<>Nil Then FreeMem(Ids,SizeOf(TSplitIndex));
End;

Function BuildMeshPart(S:PMesh;Labels:PSplitIndex;Part:LongInt;
 Var M:PMesh):Boolean;
Var Map:PSplitIndex;I,J,V:LongInt;
 T:TMeshTriangle;Name:String;
 Function Vertex(Index:LongInt):LongInt;
 Var V:TMeshVector;
 Begin
  If Map^[Index]<0 Then Begin
   V:=S^.Vertices^[Index];Map^[Index]:=M^.VertexCount;
   MeshVertex(M,V.X,V.Y,V.Z);
  End;
  Vertex:=Map^[Index];
 End;
Begin
 BuildMeshPart:=False;M:=PMesh(RotationAllocate(SizeOf(TMesh)));
 If M=Nil Then Exit;
 FillChar(M^,SizeOf(TMesh),0);M^.References:=1;
 M^.Vertices:=PMeshVertices(RotationAllocate(SizeOf(TMeshVertices)));
 M^.Triangles:=PMeshTriangles(RotationAllocate(SizeOf(TMeshTriangles)));
 If S^.UV<>Nil Then M^.UV:=PUVMap(RotationAllocate(SizeOf(TUVMap)));
 Map:=PSplitIndex(RotationAllocate(SizeOf(TSplitIndex)));
 If (Map<>Nil) And (M^.Vertices<>Nil) And (M^.Triangles<>Nil) And
  ((S^.UV=Nil) Or (M^.UV<>Nil)) Then Begin
  FillChar(Map^,SizeOf(TSplitIndex),255);
  For I:=0 To S^.TriangleCount-1 Do If Labels^[I]=Part Then Begin
   T:=S^.Triangles^[I];J:=M^.TriangleCount;
   T.A:=Vertex(T.A);T.B:=Vertex(T.B);T.C:=Vertex(T.C);
   M^.Triangles^[J]:=T;Inc(M^.TriangleCount);
   If M^.UV<>Nil Then For V:=0 To 2 Do M^.UV^[J*3+V]:=S^.UV^[I*3+V];
  End;
  Name:=IntToStr(Part+1);M^.Source:='Partie '+Name;
  M^.Format:=S^.Format;M^.Groups:=1;M^.Materials:=S^.Materials;
  BuildMeshPart:=M^.TriangleCount>0;
 End;
 If Map<>Nil Then FreeMem(Map,SizeOf(TSplitIndex));
 If M^.TriangleCount=0 Then ReleaseMesh(M);
End;

Function CommitMeshSplit(Labels:PSplitIndex;First:LongInt;Count:Integer;
 Keep:Boolean):Boolean;
Var Parts:TSplitMeshes;Pixels:TSplitPixels;O:TMeshOptions;F:TPaintFalloff;
 R:PRotationUndo;S:PMesh;I,Target,Source:Integer;OK,Visible:Boolean;
 Opacity:Byte;
Begin
 CommitMeshSplit:=False;Source:=ActiveLayer;S:=Layers[Source].Mesh;
 If (Count<1) Or (Count>MAX_LAYERS) Then Exit;
 Target:=LayerCount+Count;If Not Keep Then Dec(Target);
 If Target>MAX_LAYERS Then Exit;
 FillChar(Parts,SizeOf(Parts),0);FillChar(Pixels,SizeOf(Pixels),0);
 O:=Layers[Source].MeshOptions;F:=Layers[Source].Falloff;
 Visible:=Layers[Source].Visible;Opacity:=Layers[Source].Opacity;
 OK:=True;
 For I:=0 To Count-1 Do Begin
  OK:=BuildMeshPart(S,Labels,First+I,Parts[I]);
  If OK Then OK:=RenderMesh(Parts[I],O,ImgW,ImgH,True,Pixels[I]);
  If Not OK Then Break;
 End;
 If OK Then Begin
  R:=MeshUndoCopy;OK:=R<>Nil;
  If OK Then Begin
   MakeUndoRoom;RotationUndo[UndoCount]:=R;UndoBuffers[UndoCount]:=Nil;
   Inc(UndoCount);
   For I:=0 To Count-1 Do Begin
    If (I=0) And Not Keep Then Begin Target:=Source;FreeLayer(Target);End
    Else Begin Target:=LayerCount;Inc(LayerCount);End;
    FillChar(Layers[Target],SizeOf(TLayer),0);
    Layers[Target].Used:=True;Layers[Target].Visible:=Visible;
    Layers[Target].Opacity:=Opacity;Layers[Target].Falloff:=F;
    Layers[Target].Name:=Parts[I]^.Source;
    Layers[Target].Mesh:=Parts[I];Parts[I]:=Nil;
    Layers[Target].Pixels:=Pixels[I];Pixels[I]:=Nil;
    Layers[Target].MeshOptions:=O;
    If I=0 Then ActiveLayer:=Target;
   End;
   SelectionActive:=False;ImageModified:=True;CommitMeshSplit:=True;
  End;
 End;
 For I:=0 To Count-1 Do Begin
  ReleaseMesh(Parts[I]);
  If Pixels[I]<>Nil Then FreeMem(Pixels[I],LongInt(ImgW)*ImgH);
 End;
End;

Procedure SplitExtrusionDialog;
Var Labels:PSplitIndex;Source,M:PMesh;O,Camera:TMeshOptions;P:PByteArr;
 X,Y,MX,MY,MB,Prev,OldX,OldY,Slots:Integer;Part,Total:LongInt;
 Dirty,Done,Rebuild,AllParts,Keep,Whole,Drag:Boolean;
 K:Char;S,Message:String;
 Function Hit(L,T,R,B:Integer):Boolean;
 Begin Hit:=(MX>=X+L) And (MX<=X+R) And (MY>=Y+T) And (MY<=Y+B);End;
 Procedure Button(L,T,W:Integer;Const Caption:String;On:Boolean);
 Begin
  HostButton(X+L,Y+T,X+L+W,Y+T+23,Caption,On);
 End;
 Function Number(V:Double):String;
 Var T:String;
 Begin Str(V:0:3,T);Number:=T;End;
 Procedure Draw;
 Var I,J:Integer;C:Byte;Shown:PMesh;
 Begin
  If Rebuild Then Begin
   ReleaseMesh(M);
   If Not BuildMeshPart(Source,Labels,Part,M) Then
    Message:='Apercu de la partie indisponible.';
   Rebuild:=False;
  End;
  Shown:=M;If Whole Then Shown:=Source;
  P:=Nil;
  If Shown<>Nil Then RenderMesh(Shown,O,340,280,False,P);
  HideMouseCursor;FillRect(X,Y,X+620,Y+440,LightGray);
  DrawBevel(X,Y,X+620,Y+440,True);
  FillRect(X+3,Y+3,X+617,Y+26,Blue);SetColor(White);
  OutTextXY(X+12,Y+10,'Diviser extrusion - composantes du maillage');
  Button(16,36,162,'Partie isolee',Not Whole);
  Button(194,36,162,'Objet source',Whole);
  For J:=0 To 279 Do For I:=0 To 339 Do Begin
   C:=White;If ((I Div 12+J Div 12) And 1)<>0 Then C:=LightGray;
   If P<>Nil Then If P^[LongInt(J)*340+I]<>255 Then
    C:=P^[LongInt(J)*340+I];
   PutPixel(X+16+I,Y+69+J,C);
  End;
  If P<>Nil Then FreeMem(P,LongInt(340)*280);
  SetColor(Black);
  OutTextXY(X+372,Y+40,'Calque : '+Copy(Layers[ActiveLayer].Name,1,18));
  OutTextXY(X+372,Y+60,IntToStr(Total)+' parties connexes');
  Button(372,78,36,'<',False);Button(566,78,36,'>',False);
  SetColor(Black);
  OutTextXY(X+417,Y+86,IntToStr(Part+1)+' / '+IntToStr(Total));
  If M<>Nil Then Begin
   OutTextXY(X+372,Y+116,IntToStr(M^.VertexCount)+' sommets');
   OutTextXY(X+372,Y+134,IntToStr(M^.TriangleCount)+' triangles');
   OutTextXY(X+372,Y+154,'X : '+Number(M^.Maximum.X-M^.Minimum.X));
   OutTextXY(X+372,Y+172,'Y : '+Number(M^.Maximum.Y-M^.Minimum.Y));
   OutTextXY(X+372,Y+190,'Z : '+Number(M^.Maximum.Z-M^.Minimum.Z));
   S:='Carte UV : aucune';If M^.UV<>Nil Then S:='Carte UV : conservee';
   OutTextXY(X+372,Y+210,S);
  End;
  S:='Extraire la partie affichee';
  If AllParts Then S:='Extraire toutes les parties';
  Button(372,233,230,S,AllParts);
  S:='Conserver le calque source';
  If Not AllParts Then S:='Source conservee';
  Button(372,264,230,S,Keep);
  Slots:=MAX_LAYERS-LayerCount;If Not Keep Then Inc(Slots);
  SetColor(Black);
  OutTextXY(X+372,Y+299,IntToStr(Slots)+' emplacements disponibles');
  Button(372,319,111,'Vue initiale',False);
  Button(490,319,112,'Mode filaire',O.Mode=1);
  OutTextXY(X+16,Y+360,'Glisser : pivoter. Fleches : choisir une partie.');
  OutTextXY(X+16,Y+378,'Parties liees par les indices de sommets.');
  OutTextXY(X+16,Y+396,'Chaque calque recadre son rendu.');
  Button(372,376,111,'Annuler',False);
  Button(490,376,112,'Extraire',False);
  SetColor(Red);OutTextXY(X+16,Y+421,Copy(Message,1,73));
  ShowMouseCursor;Dirty:=False;
 End;
 Procedure Change(D:Integer);
 Begin
  Part:=(Part+D+Total) Mod Total;Rebuild:=True;Dirty:=True;
 End;
 Procedure Apply;
 Var First:LongInt;N:Integer;
 Begin
  First:=Part;N:=1;
  If AllParts And (Total>Slots) Then
   Message:='Place insuffisante. Extrayez une partie a la fois.'
  Else If Slots<1 Then Message:='Decochez Conserver le calque source.'
  Else Begin
   If AllParts Then Begin N:=Total;First:=0;End;
   If CommitMeshSplit(Labels,First,N,Keep) Then Done:=True
   Else Message:='Extraction annulee ou memoire insuffisante.';
  End;
  Dirty:=True;
 End;
Begin
 ResetToolTip;MenuActive:=False;Source:=Layers[ActiveLayer].Mesh;
 If Source=Nil Then Begin
  ShowDialog('Diviser extrusion','Selectionnez un calque 3D.');Exit;
 End;
 Labels:=PSplitIndex(RotationAllocate(SizeOf(TSplitIndex)));Total:=-1;
 If Labels<>Nil Then Total:=LabelMeshParts(Source,Labels);
 If Total<2 Then Begin
  If Labels<>Nil Then FreeMem(Labels,SizeOf(TSplitIndex));
  If Total<0 Then S:='Memoire insuffisante pour analyser le maillage.'
  Else S:='Le maillage contient une seule partie connexe.';
  ShowDialog('Diviser extrusion',S);Exit;
 End;
 X:=(ScreenWidth-620) Div 2;Y:=(ScreenHeight-440) Div 2;HostOpen(X,Y,620,440);
 Camera:=Layers[ActiveLayer].MeshOptions;O:=Camera;M:=Nil;
 Part:=0;Message:='';Dirty:=True;Rebuild:=True;Done:=False;
 AllParts:=True;Keep:=True;Whole:=False;Drag:=False;
 GetMouseStateLocal(MX,MY,Prev);
 Repeat
  If Dirty Then Draw;
  GetMouseStateLocal(MX,MY,MB);
  If ((MB And 1)<>0) And ((Prev And 1)=0) Then Begin
   If Hit(16,36,178,59) Then Whole:=False
   Else If Hit(194,36,356,59) Then Whole:=True
   Else If Hit(372,78,408,101) Then Change(-1)
   Else If Hit(566,78,602,101) Then Change(1)
   Else If Hit(372,233,602,256) Then Begin
    AllParts:=Not AllParts;If Not AllParts Then Keep:=True;
   End Else If AllParts And Hit(372,264,602,287) Then Keep:=Not Keep
   Else If Hit(372,319,483,342) Then O:=Camera
   Else If Hit(490,319,602,342) Then Begin
    If O.Mode=1 Then O.Mode:=0 Else O.Mode:=1;
   End Else If Hit(372,376,483,399) Then Done:=True
   Else If Hit(490,376,602,399) Then Apply
   Else If Hit(16,69,355,348) Then Begin Drag:=True;OldX:=MX;OldY:=MY;End;
   Dirty:=True;
  End;
  If (MB And 1)=0 Then Drag:=False;
  If Drag And ((MX<>OldX) Or (MY<>OldY)) Then Begin
   O.RY:=Max(-3600,Min(3600,O.RY+(MX-OldX)*5));
   O.RX:=Max(-3600,Min(3600,O.RX+(MY-OldY)*5));
   OldX:=MX;OldY:=MY;Dirty:=True;
  End;
  Prev:=MB;
  If Not Done And KeyPressed Then Begin
   K:=ReadKey;
   Case K Of
    #0:Begin K:=ReadKey;If K=#75 Then Change(-1);
     If K=#77 Then Change(1);End;
    #27:Done:=True;
    #13:Apply;
    #9:Begin Whole:=Not Whole;Dirty:=True;End;
   End;
  End;
  Delay(10);
 Until Done;
 ReleaseMesh(M);FreeMem(Labels,SizeOf(TSplitIndex));
 GetMouseStateLocal(MouseX,MouseY,MouseButtons);
 OldMouseButtons:=MouseButtons;Drawing:=False;HostClose;DrawFullUI;
End;


Type TCutEdge=Record A,B,Index:LongInt;End;
 TCutEdges=Array[0..262143] Of TCutEdge;PCutEdges=^TCutEdges;
 TCutCorner=Record P:TMeshVector;UV:TUVPoint;A,B:LongInt;End;

Function CutCoordinate(Const P:TMeshVector;Axis:Integer):Double;
Begin
 Case Axis Of
  0:CutCoordinate:=P.X;
  1:CutCoordinate:=P.Y;
  2:CutCoordinate:=P.Z;
 End;
End;

Function BuildSceneCut(S:PMesh;Axis:Integer;Plane:Single;
 Positive:Boolean;Var M:PMesh;Var Crossed:LongInt;Var Error:String):Boolean;
Var Edges:PCutEdges;InFace,Poly:Array[0..3] Of TCutCorner;
 D:Array[0..2] Of Double;Ids:Array[0..3] Of LongInt;
 I,J,K,N,Base:LongInt;A,B:Integer;T:Double;
 Face:TMeshTriangle;C:TCutCorner;Failed:Boolean;
 Function IndexOf(Const C:TCutCorner):LongInt;
 Var H:LongInt;
 Begin
  H:=(C.A*131+C.B*257) And 262143;
  While Edges^[H].Index>=0 Do Begin
   If (Edges^[H].A=C.A) And (Edges^[H].B=C.B) Then Begin
    IndexOf:=Edges^[H].Index;Exit;
   End;
   H:=(H+1) And 262143;
  End;
  IndexOf:=-1;
  If MeshVertex(M,C.P.X,C.P.Y,C.P.Z) Then Begin
   Edges^[H].A:=C.A;Edges^[H].B:=C.B;
   Edges^[H].Index:=M^.VertexCount-1;IndexOf:=Edges^[H].Index;
  End;
 End;
Begin
 BuildSceneCut:=False;Crossed:=0;Error:='';M:=Nil;
 M:=PMesh(RotationAllocate(SizeOf(TMesh)));
 If M=Nil Then Begin Error:='Memoire insuffisante.';Exit;End;
 FillChar(M^,SizeOf(TMesh),0);M^.References:=1;
 M^.Vertices:=PMeshVertices(RotationAllocate(SizeOf(TMeshVertices)));
 M^.Triangles:=PMeshTriangles(RotationAllocate(SizeOf(TMeshTriangles)));
 If S^.UV<>Nil Then M^.UV:=PUVMap(RotationAllocate(SizeOf(TUVMap)));
 Edges:=PCutEdges(RotationAllocate(SizeOf(TCutEdges)));
 Failed:=(Edges=Nil) Or (M^.Vertices=Nil) Or (M^.Triangles=Nil) Or
  ((S^.UV<>Nil) And (M^.UV=Nil));
 If Failed Then Error:='Memoire insuffisante.'
 Else Begin
  FillChar(Edges^,SizeOf(TCutEdges),255);
  For I:=0 To S^.TriangleCount-1 Do Begin
   Face:=S^.Triangles^[I];
   InFace[0].A:=Face.A;InFace[1].A:=Face.B;InFace[2].A:=Face.C;
   For J:=0 To 2 Do Begin
    InFace[J].B:=InFace[J].A;InFace[J].P:=S^.Vertices^[InFace[J].A];
    InFace[J].UV.U:=0;InFace[J].UV.V:=0;
    If S^.UV<>Nil Then InFace[J].UV:=S^.UV^[I*3+J];
    D[J]:=CutCoordinate(InFace[J].P,Axis)-Plane;
    If Not Positive Then D[J]:=-D[J];
   End;
   N:=0;
   For A:=0 To 2 Do Begin
    B:=(A+1) Mod 3;
    If D[A]>=0 Then Begin Poly[N]:=InFace[A];Inc(N);End;
    If ((D[A]>0) And (D[B]<0)) Or ((D[A]<0) And (D[B]>0)) Then Begin
     T:=D[A]/(D[A]-D[B]);
     C.P.X:=InFace[A].P.X+T*(Double(InFace[B].P.X)-InFace[A].P.X);
     C.P.Y:=InFace[A].P.Y+T*(Double(InFace[B].P.Y)-InFace[A].P.Y);
     C.P.Z:=InFace[A].P.Z+T*(Double(InFace[B].P.Z)-InFace[A].P.Z);
     Case Axis Of 0:C.P.X:=Plane;1:C.P.Y:=Plane;2:C.P.Z:=Plane;End;
     C.UV.U:=InFace[A].UV.U+T*(InFace[B].UV.U-InFace[A].UV.U);
     C.UV.V:=InFace[A].UV.V+T*(InFace[B].UV.V-InFace[A].UV.V);
     C.A:=InFace[A].A;C.B:=InFace[B].A;
     If C.A>C.B Then Begin K:=C.A;C.A:=C.B;C.B:=K;End;
     Poly[N]:=C;Inc(N);
    End;
   End;
   If N<3 Then Continue;
   If (D[0]<0) Or (D[1]<0) Or (D[2]<0) Then Inc(Crossed);
   For J:=0 To N-1 Do Ids[J]:=IndexOf(Poly[J]);
   For J:=1 To N-2 Do Begin
    Base:=M^.TriangleCount*3;
    If Not MeshFace(M,Ids[0],Ids[J],Ids[J+1]) Then Begin
     Failed:=True;Break;
    End;
    If M^.UV<>Nil Then Begin
     M^.UV^[Base]:=Poly[0].UV;M^.UV^[Base+1]:=Poly[J].UV;
     M^.UV^[Base+2]:=Poly[J+1].UV;
    End;
   End;
   If Failed Then Break;
  End;
  If Failed Then Error:='Limite de 120000 sommets ou 40000 triangles.'
  Else If M^.TriangleCount=0 Then Error:='Aucune face du cote choisi.';
 End;
 If Edges<>Nil Then FreeMem(Edges,SizeOf(TCutEdges));
 If Error<>'' Then ReleaseMesh(M)
 Else Begin
  M^.Source:='Coupe 3D';M^.Format:='Section ouverte';
  M^.Materials:=S^.Materials;M^.Groups:=S^.Groups;BuildSceneCut:=True;
 End;
End;

Procedure SceneCutDialog;
Var Source,Scene,ResultMesh,Shown:PMesh;Selected:TMeshSelection;
 Camera,O:TMeshOptions;P:PByteArr;
 X,Y,MX,MY,MB,Prev,Axis,Position,OldX,OldY,I,N:Integer;
 Crossed:LongInt;Plane:Single;Lo,Hi:Double;
 Whole,Positive,Before,Rebuild,Dirty,Done,Drag,Sliding:Boolean;
 K:Char;S,Error,Message:String;
 Function Hit(L,T,R,B:Integer):Boolean;
 Begin Hit:=(MX>=X+L) And (MX<=X+R) And (MY>=Y+T) And (MY<=Y+B);End;
 Procedure Button(L,T,W:Integer;Const Caption:String;On:Boolean);
 Begin
  HostButton(X+L,Y+T,X+L+W,Y+T+23,Caption,On);
 End;
 Procedure Recalculate;
 Begin
  ReleaseMesh(ResultMesh);Source:=Layers[ActiveLayer].Mesh;
  If Whole Then Source:=Scene;
  Crossed:=0;
  If Source=Nil Then Message:='Selectionnez un calque 3D ou la scene.'
  Else Begin
   Lo:=CutCoordinate(Source^.Minimum,Axis);
   Hi:=CutCoordinate(Source^.Maximum,Axis);
   Plane:=Lo+(Hi-Lo)*Position/100;
   BuildSceneCut(Source,Axis,Plane,Positive,ResultMesh,Crossed,Message);
  End;
  Rebuild:=False;
 End;
 Procedure Draw;
 Var I,J:Integer;C:Byte;
 Begin
  If Rebuild Then Recalculate;
  Shown:=ResultMesh;If Before Then Shown:=Source;
  P:=Nil;If Shown<>Nil Then RenderMesh(Shown,O,340,276,False,P);
  HideMouseCursor;FillRect(X,Y,X+620,Y+440,LightGray);
  DrawBevel(X,Y,X+620,Y+440,True);
  FillRect(X+3,Y+3,X+617,Y+26,Blue);SetColor(White);
  OutTextXY(X+12,Y+10,'Coupe sur la sc'+#138+'ne - plan de section');
  Button(16,36,164,'Objet avant coupe',Before);
  Button(192,36,164,'Resultat de coupe',Not Before);
  For J:=0 To 275 Do For I:=0 To 339 Do Begin
   C:=White;If ((I Div 12+J Div 12) And 1)<>0 Then C:=LightGray;
   If P<>Nil Then If P^[LongInt(J)*340+I]<>255 Then
    C:=P^[LongInt(J)*340+I];
   PutPixel(X+16+I,Y+69+J,C);
  End;
  If P<>Nil Then FreeMem(P,LongInt(340)*276);
  Button(371,36,112,'Calque actif',Not Whole);
  Button(490,36,112,'Scene 3D',Whole);
  For I:=0 To 2 Do Button(371+I*79,68,73,'Axe '+Chr(Ord('X')+I),I=Axis);
  Button(371,100,112,'Cote -',Not Positive);
  Button(490,100,112,'Cote +',Positive);
  SetColor(Black);
  OutTextXY(X+371,Y+138,'Position : '+IntToStr(Position)+' %');
  Line(X+372,Y+160,X+600,Y+160);
  I:=372+Round(Position*2.28);
  FillRect(X+I-3,Y+154,X+I+3,Y+166,Blue);
  SetColor(Black);Str(Plane:0:4,S);
  If Source<>Nil Then Begin
   OutTextXY(X+371,Y+178,'Plan : '+Chr(Ord('X')+Axis)+' = '+S);
   OutTextXY(X+371,Y+201,'Source : '+IntToStr(Source^.TriangleCount)+' faces');
  End;
  If ResultMesh<>Nil Then Begin
   OutTextXY(X+371,Y+221,'Resultat : '+IntToStr(ResultMesh^.TriangleCount)+
    ' faces');
   OutTextXY(X+371,Y+241,IntToStr(Crossed)+' triangles tronques');
   OutTextXY(X+371,Y+261,IntToStr(ResultMesh^.VertexCount)+' sommets');
   S:='UV : aucun';
   If ResultMesh^.UV<>Nil Then S:='UV : interpoles';
   OutTextXY(X+371,Y+281,S);
  End;
  Button(371,307,112,'Vue initiale',False);
  Button(490,307,112,'Filaire',O.Mode=1);
  SetColor(Black);
  OutTextXY(X+16,Y+358,'Glisser : pivoter. +/- : deplacer le plan.');
  OutTextXY(X+16,Y+376,'Section ouverte. La scene utilise les coordonnees 3D.');
  OutTextXY(X+16,Y+394,'Sortie : nouveau calque 3D.');
  Button(371,386,112,'Annuler',False);
  Button(490,386,112,'Creer',False);
  SetColor(Red);OutTextXY(X+16,Y+421,Copy(Message,1,73));
  ShowMouseCursor;Dirty:=False;
 End;
 Procedure Change(V:Integer);
 Begin
  V:=Max(0,Min(100,V));
  If V<>Position Then Begin Position:=V;Rebuild:=True;Dirty:=True;End;
 End;
 Procedure Apply;
 Begin
  If Rebuild Then Recalculate;
  If ResultMesh=Nil Then Exit;
  If LayerCount>=MAX_LAYERS Then Message:='Huit calques maximum.'
  Else If ImportMeshLayer(ResultMesh,O,-1) Then Done:=True
  Else Message:='Creation annulee ou memoire insuffisante.';
  Dirty:=True;
 End;
Begin
 ResetToolTip;MenuActive:=False;Scene:=Nil;ResultMesh:=Nil;N:=0;
 For I:=0 To MAX_LAYERS-1 Do Begin
  Selected[I]:=False;
  If I<LayerCount Then If Layers[I].Mesh<>Nil Then Begin
   Selected[I]:=True;Inc(N);
  End;
 End;
 If N=0 Then Begin ShowDialog('Coupe 3D','Ajoutez un calque 3D.');Exit;End;
 Error:='La scene doit contenir deux objets 3D ou plus.';
 If N>1 Then BuildMergedMesh(Selected,False,False,Scene,Error);
 Whole:=(Layers[ActiveLayer].Mesh=Nil) And (Scene<>Nil);
 If Layers[ActiveLayer].Mesh<>Nil Then Camera:=Layers[ActiveLayer].MeshOptions
 Else DefaultMeshOptions(Camera);
 O:=Camera;X:=(ScreenWidth-620) Div 2;Y:=(ScreenHeight-440) Div 2;HostOpen(X,Y,620,440);
 Axis:=0;Position:=50;Plane:=0;Positive:=True;Before:=False;Message:='';
 Rebuild:=True;Dirty:=True;Done:=False;Drag:=False;Sliding:=False;
 GetMouseStateLocal(MX,MY,Prev);
 Repeat
  If Dirty Then Draw;
  GetMouseStateLocal(MX,MY,MB);
  If ((MB And 1)<>0) And ((Prev And 1)=0) Then Begin
   If Hit(16,36,180,59) Then Before:=True
   Else If Hit(192,36,356,59) Then Before:=False
   Else If Hit(371,36,483,59) Then Begin Whole:=False;Rebuild:=True;End
   Else If Hit(490,36,602,59) Then Begin
    If Scene<>Nil Then Begin Whole:=True;Rebuild:=True;End
    Else Message:=Error;
   End Else If Hit(371,68,602,91) Then Begin
    Axis:=(MX-X-371) Div 79;Rebuild:=True;
   End Else If Hit(371,100,602,123) Then Begin
    Positive:=MX>=X+490;Rebuild:=True;
   End Else If Hit(371,148,602,170) Then Sliding:=True
   Else If Hit(371,307,483,330) Then O:=Camera
   Else If Hit(490,307,602,330) Then Begin
    If O.Mode=1 Then O.Mode:=0 Else O.Mode:=1;
   End Else If Hit(371,386,483,409) Then Done:=True
   Else If Hit(490,386,602,409) Then Apply
   Else If Hit(16,69,355,344) Then Begin Drag:=True;OldX:=MX;OldY:=MY;End;
   Dirty:=True;
  End;
  If (MB And 1)=0 Then Begin Drag:=False;Sliding:=False;End;
  If Sliding Then Change(Round((MX-X-372)/2.28));
  If Drag And ((MX<>OldX) Or (MY<>OldY)) Then Begin
   O.RY:=Max(-3600,Min(3600,O.RY+(MX-OldX)*5));
   O.RX:=Max(-3600,Min(3600,O.RX+(MY-OldY)*5));
   OldX:=MX;OldY:=MY;Dirty:=True;
  End;
  Prev:=MB;
  If Not Done And KeyPressed Then Begin
   K:=ReadKey;
   Case K Of
    #0:K:=ReadKey;
    #27:Done:=True;
    #13:Apply;
    #9:Begin Before:=Not Before;Dirty:=True;End;
    '+':Change(Position+1);
    '-':Change(Position-1);
   End;
  End;
  Delay(10);
 Until Done;
 ReleaseMesh(ResultMesh);ReleaseMesh(Scene);
 GetMouseStateLocal(MouseX,MouseY,MouseButtons);
 OldMouseButtons:=MouseButtons;Drawing:=False;HostClose;DrawFullUI;
End;


Type TPrintGrid=Array[0..117648] Of Byte;
 PPrintGrid=^TPrintGrid;
 TPrintNodes=Array[0..117648] Of LongInt;
 PPrintNodes=^TPrintNodes;
 TPrintEdge=Record A,B,Count:LongInt;End;
 TPrintEdges=Array[0..131071] Of TPrintEdge;
 PPrintEdges=^TPrintEdges;
 TPrintStats=Record
  NX,NY,NZ:Integer;
  Cells,OddRays,BadEdges:LongInt;
  Pitch:Double;
 End;

Function PrintEdgeDefects(M:PMesh):LongInt;
Var E:PPrintEdges;I,J,A,B,H,T,N:LongInt;F:TMeshTriangle;
Begin
 PrintEdgeDefects:=-1;
 E:=PPrintEdges(RotationAllocate(SizeOf(TPrintEdges)));If E=Nil Then Exit;
 FillChar(E^,SizeOf(TPrintEdges),0);
 For I:=0 To M^.TriangleCount-1 Do Begin
  F:=M^.Triangles^[I];
  For J:=0 To 2 Do Begin
   Case J Of
    0:Begin A:=F.A;B:=F.B;End;
    1:Begin A:=F.B;B:=F.C;End;
    2:Begin A:=F.C;B:=F.A;End;
   End;
   If A>B Then Begin T:=A;A:=B;B:=T;End;
   H:=(A*131+B*257) And 131071;
   While E^[H].Count<>0 Do Begin
    If (E^[H].A=A) And (E^[H].B=B) Then Break;
    H:=(H+1) And 131071;
   End;
   E^[H].A:=A;E^[H].B:=B;Inc(E^[H].Count);
  End;
 End;
 N:=0;
 For I:=0 To 131071 Do If (E^[I].Count<>0) And (E^[I].Count<>2) Then
  Inc(N);
 FreeMem(E,SizeOf(TPrintEdges));PrintEdgeDefects:=N;
End;

Function BuildPrintUnion(Const Selected:TMeshSelection;Resolution:Integer;
 Var M:PMesh;Var Stats:TPrintStats;Var Error:String):Boolean;
Const CornerX:Array[0..7] Of Integer=(0,1,1,0,0,1,1,0);
 CornerY:Array[0..7] Of Integer=(0,0,1,1,0,0,1,1);
 CornerZ:Array[0..7] Of Integer=(0,0,0,0,1,1,1,1);
 FaceCorners:Array[0..5,0..3] Of Integer=
  ((0,4,7,3),(1,2,6,5),(0,1,5,4),(3,7,6,2),(0,3,2,1),(4,5,6,7));
 DX:Array[0..5] Of Integer=(-1,1,0,0,0,0);
 DY:Array[0..5] Of Integer=(0,0,-1,1,0,0);
 DZ:Array[0..5] Of Integer=(0,0,0,0,-1,1);
Var Solid,Rays:PPrintGrid;Nodes:PPrintNodes;S:PMesh;
 Lo,Hi,A,B,C:TMeshVector;F:TMeshTriangle;
 I,X,Y,Z,Y0,Y1,Z0,Z1,Side,J,K,NX,NY,NZ:Integer;
 Ids:Array[0..3] Of LongInt;Face,Slot:LongInt;
 Step,PY,PZ,U,V,Den,CrossX:Double;Inside,Failed:Boolean;
 Function Cell(X,Y,Z:Integer):LongInt;
 Begin Cell:=(LongInt(Z)*49+Y)*49+X;End;
 Function Filled(X,Y,Z:Integer):Boolean;
 Begin
  Filled:=False;
  If (X>=0) And (X<NX) And (Y>=0) And (Y<NY) And (Z>=0) And (Z<NZ)
  Then Filled:=Solid^[Cell(X,Y,Z)]<>0;
 End;
 Function Node(X,Y,Z:Integer):LongInt;
 Var N:LongInt;
 Begin
  N:=Cell(X,Y,Z);Node:=-1;
  If Nodes^[N]<0 Then Begin
   If Not MeshVertex(M,Lo.X+X*Step,Lo.Y+Y*Step,Lo.Z+Z*Step) Then Exit;
   Nodes^[N]:=M^.VertexCount-1;
  End;
  Node:=Nodes^[N];
 End;
Begin
 BuildPrintUnion:=False;M:=Nil;Error:='';
 FillChar(Stats,SizeOf(Stats),0);
 Lo.X:=1E30;Lo.Y:=1E30;Lo.Z:=1E30;
 Hi.X:=-1E30;Hi.Y:=-1E30;Hi.Z:=-1E30;
 For I:=0 To LayerCount-1 Do If Selected[I] Then Begin
  S:=Layers[I].Mesh;
  Lo.X:=MeshMin(Lo.X,S^.Minimum.X);Hi.X:=MeshMax(Hi.X,S^.Maximum.X);
  Lo.Y:=MeshMin(Lo.Y,S^.Minimum.Y);Hi.Y:=MeshMax(Hi.Y,S^.Maximum.Y);
  Lo.Z:=MeshMin(Lo.Z,S^.Minimum.Z);Hi.Z:=MeshMax(Hi.Z,S^.Maximum.Z);
 End;
 Step:=MeshMax(Hi.X-Lo.X,MeshMax(Hi.Y-Lo.Y,Hi.Z-Lo.Z))/Resolution;
 If Step<=0 Then Begin Error:='Aucun volume dans cette portee.';Exit;End;
 NX:=Min(Resolution,Max(1,Trunc((Hi.X-Lo.X)/Step+0.999999)));
 NY:=Min(Resolution,Max(1,Trunc((Hi.Y-Lo.Y)/Step+0.999999)));
 NZ:=Min(Resolution,Max(1,Trunc((Hi.Z-Lo.Z)/Step+0.999999)));
 Stats.NX:=NX;Stats.NY:=NY;Stats.NZ:=NZ;Stats.Pitch:=Step;
 Solid:=PPrintGrid(RotationAllocate(SizeOf(TPrintGrid)));
 Rays:=PPrintGrid(RotationAllocate(SizeOf(TPrintGrid)));
 Nodes:=PPrintNodes(RotationAllocate(SizeOf(TPrintNodes)));
 If (Solid=Nil) Or (Rays=Nil) Or (Nodes=Nil) Then
  Error:='Memoire insuffisante.'
 Else Begin
  FillChar(Solid^,SizeOf(TPrintGrid),0);
  For I:=0 To LayerCount-1 Do If Selected[I] Then Begin
   S:=Layers[I].Mesh;FillChar(Rays^,SizeOf(TPrintGrid),0);
   For Face:=0 To S^.TriangleCount-1 Do Begin
    F:=S^.Triangles^[Face];A:=S^.Vertices^[F.A];
    B:=S^.Vertices^[F.B];C:=S^.Vertices^[F.C];
    Den:=(B.Y-A.Y)*(C.Z-A.Z)-(B.Z-A.Z)*(C.Y-A.Y);
    If Den=0 Then Continue;
    Y0:=Max(0,Trunc((MeshMin(A.Y,MeshMin(B.Y,C.Y))-Lo.Y)/Step));
    Z0:=Max(0,Trunc((MeshMin(A.Z,MeshMin(B.Z,C.Z))-Lo.Z)/Step));
    Y1:=Min(NY-1,Trunc((MeshMax(A.Y,MeshMax(B.Y,C.Y))-Lo.Y)/Step));
    Z1:=Min(NZ-1,Trunc((MeshMax(A.Z,MeshMax(B.Z,C.Z))-Lo.Z)/Step));
    For Z:=Z0 To Z1 Do For Y:=Y0 To Y1 Do Begin
     PY:=Lo.Y+(Y+0.500173)*Step-A.Y;
     PZ:=Lo.Z+(Z+0.500391)*Step-A.Z;
     U:=(PY*(C.Z-A.Z)-PZ*(C.Y-A.Y))/Den;
     V:=((B.Y-A.Y)*PZ-(B.Z-A.Z)*PY)/Den;
     If (U>=0) And (V>=0) And (U+V<=1) Then Begin
      CrossX:=(A.X+U*(B.X-A.X)+V*(C.X-A.X)-Lo.X)/Step;
      X:=Max(0,Min(NX,Trunc(CrossX+0.5)));
      Slot:=Cell(X,Y,Z);Rays^[Slot]:=Rays^[Slot] Xor 1;
     End;
    End;
   End;
   For Z:=0 To NZ-1 Do For Y:=0 To NY-1 Do Begin
    Inside:=False;
    For X:=0 To NX Do If Rays^[Cell(X,Y,Z)]<>0 Then Inside:=Not Inside;
    If Inside Then Inc(Stats.OddRays)
    Else For X:=0 To NX-1 Do Begin
     Slot:=Cell(X,Y,Z);
     If Rays^[Slot]<>0 Then Inside:=Not Inside;
     If Inside Then Solid^[Slot]:=1;
    End;
   End;
  End;
  M:=PMesh(RotationAllocate(SizeOf(TMesh)));
  If M<>Nil Then Begin
   FillChar(M^,SizeOf(TMesh),0);M^.References:=1;
   M^.Vertices:=PMeshVertices(RotationAllocate(SizeOf(TMeshVertices)));
   M^.Triangles:=PMeshTriangles(RotationAllocate(SizeOf(TMeshTriangles)));
  End;
  If (M=Nil) Or (M^.Vertices=Nil) Or (M^.Triangles=Nil) Then
   Error:='Memoire insuffisante.'
  Else Begin
   FillChar(Nodes^,SizeOf(TPrintNodes),255);Failed:=False;
   For Z:=0 To NZ-1 Do For Y:=0 To NY-1 Do For X:=0 To NX-1 Do
    If Filled(X,Y,Z) Then Begin
     Inc(Stats.Cells);
     If Not Failed Then For Side:=0 To 5 Do
      If Not Filled(X+DX[Side],Y+DY[Side],Z+DZ[Side]) Then Begin
       For J:=0 To 3 Do Begin
        K:=FaceCorners[Side,J];
        Ids[J]:=Node(X+CornerX[K],Y+CornerY[K],Z+CornerZ[K]);
       End;
       If Not MeshFace(M,Ids[0],Ids[1],Ids[2]) Or
        Not MeshFace(M,Ids[0],Ids[2],Ids[3]) Then Begin
        Failed:=True;Break;
       End;
      End;
    End;
   If Failed Then Error:='Limite du maillage. Reduisez la resolution.'
   Else If Stats.Cells=0 Then Error:='Aucun volume ferme echantillonne.'
   Else Begin
    Stats.BadEdges:=PrintEdgeDefects(M);
    M^.Source:='Union impression';M^.Format:='Volume voxels';
    M^.Materials:=1;BuildPrintUnion:=True;
   End;
  End;
 End;
 If Solid<>Nil Then FreeMem(Solid,SizeOf(TPrintGrid));
 If Rays<>Nil Then FreeMem(Rays,SizeOf(TPrintGrid));
 If Nodes<>Nil Then FreeMem(Nodes,SizeOf(TPrintNodes));
 If Error<>'' Then ReleaseMesh(M);
End;

Procedure PrintUnionDialog;
Var M,Source,Shown:PMesh;O:TMeshOptions;P:PByteArr;Stats:TPrintStats;
 Selected:TMeshSelection;X,Y,MX,MY,MB,Prev,Count,Res,OldX,OldY:Integer;
 Whole,Before,Dirty,Rebuild,Done,Drag:Boolean;K:Char;Message,Error:String;
 Function Hit(L,T,R,B:Integer):Boolean;
 Begin Hit:=(MX>=X+L) And (MX<=X+R) And (MY>=Y+T) And (MY<=Y+B);End;
 Procedure Button(L,T,W:Integer;Const Caption:String;On:Boolean);
 Begin
  HostButton(X+L,Y+T,X+L+W,Y+T+23,Caption,On);
 End;
 Procedure Calculate;
 Var I:Integer;
 Begin
  ReleaseMesh(M);ReleaseMesh(Source);Count:=0;
  For I:=0 To MAX_LAYERS-1 Do Begin
   Selected[I]:=False;
   If I<LayerCount Then
    Selected[I]:=(Layers[I].Mesh<>Nil) And (Whole Or (I=ActiveLayer));
   If Selected[I] Then Inc(Count);
  End;
  If Count=1 Then For I:=0 To LayerCount-1 Do If Selected[I] Then Begin
   Source:=Layers[I].Mesh;RetainMesh(Source);
  End;
  If Count>1 Then BuildMergedMesh(Selected,False,False,Source,Error);
  BuildPrintUnion(Selected,Res,M,Stats,Message);Rebuild:=False;
 End;
 Procedure Draw;
 Var I,J:Integer;C:Byte;S:String;
 Begin
  If Rebuild Then Calculate;
  Shown:=M;If Before Then Shown:=Source;
  P:=Nil;If Shown<>Nil Then RenderMesh(Shown,O,340,276,False,P);
  HideMouseCursor;FillRect(X,Y,X+620,Y+440,LightGray);
  DrawBevel(X,Y,X+620,Y+440,True);
  FillRect(X+3,Y+3,X+617,Y+26,Blue);SetColor(White);
  OutTextXY(X+12,Y+10,'Unifier pour impression - reconstruction du volume');
  Button(16,36,164,'Geometrie source',Before);
  Button(192,36,164,'Volume unifie',Not Before);
  For J:=0 To 275 Do For I:=0 To 339 Do Begin
   C:=White;If ((I Div 12+J Div 12) And 1)<>0 Then C:=LightGray;
   If P<>Nil Then If P^[LongInt(J)*340+I]<>255 Then
    C:=P^[LongInt(J)*340+I];
   PutPixel(X+16+I,Y+69+J,C);
  End;
  If P<>Nil Then FreeMem(P,LongInt(340)*276);
  Button(371,36,112,'Calque actif',Not Whole);
  Button(490,36,112,'Toute scene',Whole);
  Button(371,70,70,'16',Res=16);Button(452,70,70,'32',Res=32);
  Button(532,70,70,'48',Res=48);
  SetColor(Black);
  OutTextXY(X+371,Y+107,IntToStr(Count)+' objets source');
  OutTextXY(X+371,Y+128,'Grille : '+IntToStr(Stats.NX)+' x '+
   IntToStr(Stats.NY)+' x '+IntToStr(Stats.NZ));
  Str(Stats.Pitch:0:5,S);
  OutTextXY(X+371,Y+149,'Pas : '+S+' unites');
  OutTextXY(X+371,Y+170,'Cellules pleines : '+IntToStr(Stats.Cells));
  OutTextXY(X+371,Y+191,'Rayons rejetes : '+IntToStr(Stats.OddRays));
  If M<>Nil Then Begin
   OutTextXY(X+371,Y+212,'Triangles : '+IntToStr(M^.TriangleCount));
   If Stats.BadEdges>=0 Then
    S:='Aretes anormales : '+IntToStr(Stats.BadEdges)
   Else S:='Controle aretes indisponible';
   OutTextXY(X+371,Y+233,S);
  End;
  Button(371,273,112,'Filaire',O.Mode=1);
  Button(490,273,112,'Vue initiale',False);
  SetColor(Black);
  OutTextXY(X+16,Y+357,'Glisser : pivoter. La resolution regle la finesse.');
  OutTextXY(X+16,Y+375,'Les details fins peuvent disparaitre a ce pas.');
  OutTextXY(X+16,Y+393,'Nouveau calque 3D. Export STL via le menu 3D.');
  Button(371,385,112,'Annuler',False);Button(490,385,112,'Creer',False);
  SetColor(Red);OutTextXY(X+16,Y+420,Copy(Message,1,73));
  ShowMouseCursor;Dirty:=False;
 End;
 Procedure Apply;
 Begin
  If Rebuild Then Calculate;
  If M=Nil Then Exit;
  If LayerCount>=MAX_LAYERS Then Message:='Huit calques maximum.'
  Else If Stats.BadEdges<>0 Then
   Message:='Aretes non conformes ou non verifiees. Changez la resolution.'
  Else If ImportMeshLayer(M,O,-1) Then Done:=True
  Else Message:='Creation annulee ou memoire insuffisante.';
  Dirty:=True;
 End;
Begin
 ResetToolTip;MenuActive:=False;M:=Nil;Source:=Nil;
 Whole:=True;Before:=False;Res:=32;DefaultMeshOptions(O);O.Mode:=0;
 X:=(ScreenWidth-620) Div 2;Y:=(ScreenHeight-440) Div 2;HostOpen(X,Y,620,440);
 Dirty:=True;Rebuild:=True;Done:=False;Drag:=False;Message:='';
 GetMouseStateLocal(MX,MY,Prev);
 Repeat
  If Dirty Then Draw;
  GetMouseStateLocal(MX,MY,MB);
  If ((MB And 1)<>0) And ((Prev And 1)=0) Then Begin
   If Hit(16,36,180,59) Then Before:=True
   Else If Hit(192,36,356,59) Then Before:=False
   Else If Hit(371,36,602,59) Then Begin
    Whole:=MX>=X+490;Rebuild:=True;
   End Else If Hit(371,70,602,93) Then Begin
    Res:=16*(1+Min(2,(MX-X-371) Div 80));Rebuild:=True;
   End Else If Hit(371,273,483,296) Then O.Mode:=1-O.Mode
   Else If Hit(490,273,602,296) Then Begin
    DefaultMeshOptions(O);O.Mode:=0;
   End Else If Hit(371,385,483,408) Then Done:=True
   Else If Hit(490,385,602,408) Then Apply
   Else If Hit(16,69,355,344) Then Begin Drag:=True;OldX:=MX;OldY:=MY;End;
   Dirty:=True;
  End;
  If (MB And 1)=0 Then Drag:=False;
  If Drag And ((MX<>OldX) Or (MY<>OldY)) Then Begin
   O.RY:=Max(-3600,Min(3600,O.RY+(MX-OldX)*5));
   O.RX:=Max(-3600,Min(3600,O.RX+(MY-OldY)*5));
   OldX:=MX;OldY:=MY;Dirty:=True;
  End;
  Prev:=MB;
  If Not Done And KeyPressed Then Begin
   K:=ReadKey;
   Case K Of
    #0:K:=ReadKey;
    #27:Done:=True;
    #13:Apply;
    #9:Begin Before:=Not Before;Dirty:=True;End;
   End;
  End;
  Delay(10);
 Until Done;
 ReleaseMesh(Source);ReleaseMesh(M);
 GetMouseStateLocal(MouseX,MouseY,MouseButtons);
 OldMouseButtons:=MouseButtons;Drawing:=False;HostClose;DrawFullUI;
End;


Type TSimplifyCell=Record
 Key,Index,Count:LongInt;
 X,Y,Z:Double;
 End;
 TSimplifyCells=Array[0..262143] Of TSimplifyCell;
 PSimplifyCells=^TSimplifyCells;
 TSimplifyStats=Record
  Collapsed,Duplicates,Protected:LongInt;
  Pitch,MaxMove:Double;
 End;

Function BuildSimplifiedMesh(S:PMesh;Resolution:Integer;Protect:Boolean;
 Var M:PMesh;Var Stats:TSimplifyStats;Var Error:String):Boolean;
Var Grid:PSimplifyCells;Map:PSplitIndex;Edges:PPrintEdges;Seen:PCutEdges;
 I,J,K,H,A,B,C,T,Key,Base:LongInt;F,OutFace:TMeshTriangle;
 V,W:TMeshVector;X,Y,Z,D,Extent:Double;Failed:Boolean;
 Function HashEdge(A,B:LongInt):LongInt;
 Var H,T:LongInt;
 Begin
  If A>B Then Begin T:=A;A:=B;B:=T;End;
  H:=(A*131+B*257) And 131071;
  While Edges^[H].Count<>0 Do Begin
   If (Edges^[H].A=A) And (Edges^[H].B=B) Then Break;
   H:=(H+1) And 131071;
  End;
  Edges^[H].A:=A;Edges^[H].B:=B;HashEdge:=H;
 End;
Begin
 BuildSimplifiedMesh:=False;M:=Nil;Error:='';
 FillChar(Stats,SizeOf(Stats),0);
 Extent:=MeshMax(S^.Maximum.X-S^.Minimum.X,
  MeshMax(S^.Maximum.Y-S^.Minimum.Y,S^.Maximum.Z-S^.Minimum.Z));
 If Extent<=0 Then Begin Error:='Maillage sans etendue.';Exit;End;
 Stats.Pitch:=Extent/Resolution;
 Grid:=PSimplifyCells(RotationAllocate(SizeOf(TSimplifyCells)));
 Map:=PSplitIndex(RotationAllocate(SizeOf(TSplitIndex)));
 Seen:=PCutEdges(RotationAllocate(SizeOf(TCutEdges)));
 Edges:=Nil;
 If Protect Then Edges:=PPrintEdges(RotationAllocate(SizeOf(TPrintEdges)));
 M:=PMesh(RotationAllocate(SizeOf(TMesh)));
 If M<>Nil Then Begin
  FillChar(M^,SizeOf(TMesh),0);M^.References:=1;
  M^.Vertices:=PMeshVertices(RotationAllocate(SizeOf(TMeshVertices)));
  M^.Triangles:=PMeshTriangles(RotationAllocate(SizeOf(TMeshTriangles)));
  If S^.UV<>Nil Then M^.UV:=PUVMap(RotationAllocate(SizeOf(TUVMap)));
 End;
 Failed:=(Grid=Nil) Or (Map=Nil) Or (Seen=Nil) Or
  (Protect And (Edges=Nil)) Or (M=Nil);
 If Not Failed Then Failed:=(M^.Vertices=Nil) Or (M^.Triangles=Nil) Or
  ((S^.UV<>Nil) And (M^.UV=Nil));
 If Failed Then Error:='Memoire insuffisante.'
 Else Begin
  FillChar(Grid^,SizeOf(TSimplifyCells),0);
  FillChar(Map^,SizeOf(TSplitIndex),0);
  FillChar(Seen^,SizeOf(TCutEdges),255);
  If Protect Then Begin
   FillChar(Edges^,SizeOf(TPrintEdges),0);
   For I:=0 To S^.TriangleCount-1 Do Begin
    F:=S^.Triangles^[I];
    H:=HashEdge(F.A,F.B);Inc(Edges^[H].Count);
    H:=HashEdge(F.B,F.C);Inc(Edges^[H].Count);
    H:=HashEdge(F.C,F.A);Inc(Edges^[H].Count);
   End;
   For I:=0 To 131071 Do
    If (Edges^[I].Count<>0) And (Edges^[I].Count<>2) Then Begin
     Map^[Edges^[I].A]:=-1;Map^[Edges^[I].B]:=-1;
    End;
  End;
  For I:=0 To S^.VertexCount-1 Do Begin
   V:=S^.Vertices^[I];
   If Map^[I]<0 Then Begin Key:=-I-1;Inc(Stats.Protected);End
   Else Begin
    A:=Trunc((Double(V.X)-S^.Minimum.X)/Stats.Pitch);
    B:=Trunc((Double(V.Y)-S^.Minimum.Y)/Stats.Pitch);
    C:=Trunc((Double(V.Z)-S^.Minimum.Z)/Stats.Pitch);
    Key:=(A*257+B)*257+C;
   End;
   H:=((Key Xor (Key Shr 11))*LongInt(31)) And 262143;
   While Grid^[H].Count<>0 Do Begin
    If Grid^[H].Key=Key Then Break;
    H:=(H+1) And 262143;
   End;
   Grid^[H].Key:=Key;Inc(Grid^[H].Count);
   Grid^[H].X:=Grid^[H].X+V.X;Grid^[H].Y:=Grid^[H].Y+V.Y;
   Grid^[H].Z:=Grid^[H].Z+V.Z;Grid^[H].Index:=-1;Map^[I]:=H;
  End;
  For I:=0 To S^.TriangleCount-1 Do Begin
   F:=S^.Triangles^[I];
   A:=Map^[F.A];B:=Map^[F.B];C:=Map^[F.C];
   If (A=B) Or (B=C) Or (C=A) Then Begin Inc(Stats.Collapsed);Continue;End;
   If A>B Then Begin T:=A;A:=B;B:=T;End;
   If B>C Then Begin T:=B;B:=C;C:=T;End;
   If A>B Then Begin T:=A;A:=B;B:=T;End;
   H:=(A*131+B*257+C*31) And 262143;
   While Seen^[H].Index>=0 Do Begin
    If (Seen^[H].A=A) And (Seen^[H].B=B) And (Seen^[H].Index=C) Then Break;
    H:=(H+1) And 262143;
   End;
   If Seen^[H].Index>=0 Then Begin Inc(Stats.Duplicates);Continue;End;
   Seen^[H].A:=A;Seen^[H].B:=B;Seen^[H].Index:=C;
   For J:=0 To 2 Do Begin
    Case J Of 0:K:=Map^[F.A];1:K:=Map^[F.B];2:K:=Map^[F.C];End;
    If Grid^[K].Index<0 Then Begin
     D:=Grid^[K].Count;Grid^[K].Index:=M^.VertexCount;
     MeshVertex(M,Grid^[K].X/D,Grid^[K].Y/D,Grid^[K].Z/D);
    End;
    Case J Of
     0:OutFace.A:=Grid^[K].Index;
     1:OutFace.B:=Grid^[K].Index;
     2:OutFace.C:=Grid^[K].Index;
    End;
   End;
   Base:=M^.TriangleCount*3;
   MeshFace(M,OutFace.A,OutFace.B,OutFace.C);
   If M^.UV<>Nil Then For J:=0 To 2 Do M^.UV^[Base+J]:=S^.UV^[I*3+J];
  End;
  For I:=0 To S^.VertexCount-1 Do Begin
   K:=Grid^[Map^[I]].Index;
   If K>=0 Then Begin
    V:=S^.Vertices^[I];W:=M^.Vertices^[K];
    X:=Double(V.X)-W.X;Y:=Double(V.Y)-W.Y;Z:=Double(V.Z)-W.Z;
    Stats.MaxMove:=MeshMax(Stats.MaxMove,Sqrt(X*X+Y*Y+Z*Z));
   End;
  End;
  If M^.TriangleCount=0 Then Error:='Toutes les faces ont disparu.'
  Else Begin
   M^.Source:='Maillage simplifie';M^.Format:=S^.Format;
   M^.Groups:=S^.Groups;M^.Materials:=S^.Materials;
   BuildSimplifiedMesh:=True;
  End;
 End;
 If Grid<>Nil Then FreeMem(Grid,SizeOf(TSimplifyCells));
 If Map<>Nil Then FreeMem(Map,SizeOf(TSplitIndex));
 If Seen<>Nil Then FreeMem(Seen,SizeOf(TCutEdges));
 If Edges<>Nil Then FreeMem(Edges,SizeOf(TPrintEdges));
 If Error<>'' Then ReleaseMesh(M);
End;

Procedure SimplifyMeshDialog;
Var S,M,Shown:PMesh;O,Camera:TMeshOptions;P:PByteArr;Stats:TSimplifyStats;
 X,Y,MX,MY,MB,Prev,Res,OldX,OldY,Target:Integer;
 Before,Protect,ReplaceLayer,Dirty,Rebuild,Done,Drag:Boolean;
 K:Char;Text,Message:String;
 Function Hit(L,T,R,B:Integer):Boolean;
 Begin Hit:=(MX>=X+L) And (MX<=X+R) And (MY>=Y+T) And (MY<=Y+B);End;
 Procedure Button(L,T,W:Integer;Const Caption:String;On:Boolean);
 Begin
  HostButton(X+L,Y+T,X+L+W,Y+T+23,Caption,On);
 End;
 Procedure Draw;
 Var I,J:Integer;C:Byte;
 Begin
  If Rebuild Then Begin
   ReleaseMesh(M);BuildSimplifiedMesh(S,Res,Protect,M,Stats,Message);
   Rebuild:=False;
  End;
  Shown:=M;If Before Then Shown:=S;
  P:=Nil;If Shown<>Nil Then RenderMesh(Shown,O,340,275,False,P);
  HideMouseCursor;FillRect(X,Y,X+620,Y+440,LightGray);
  DrawBevel(X,Y,X+620,Y+440,True);
  FillRect(X+3,Y+3,X+617,Y+26,Blue);SetColor(White);
  OutTextXY(X+12,Y+10,'Simplifier maillage - regroupement des sommets');
  Button(16,36,164,'Source',Before);
  Button(192,36,164,'Maillage simplifie',Not Before);
  For J:=0 To 274 Do For I:=0 To 339 Do Begin
   C:=White;If ((I Div 12+J Div 12) And 1)<>0 Then C:=LightGray;
   If P<>Nil Then If P^[LongInt(J)*340+I]<>255 Then
    C:=P^[LongInt(J)*340+I];
   PutPixel(X+16+I,Y+69+J,C);
  End;
  If P<>Nil Then FreeMem(P,LongInt(340)*275);
  Button(371,36,42,'-',False);Button(558,36,44,'+',False);
  SetColor(Black);
  OutTextXY(X+422,Y+44,IntToStr(Res)+' divisions');
  Button(371,68,72,'8',Res=8);Button(450,68,72,'32',Res=32);
  Button(529,68,73,'128',Res=128);
  Button(371,101,231,'Proteger bords ouverts',Protect);
  SetColor(Black);
  Str(Stats.Pitch:0:5,Text);
  OutTextXY(X+371,Y+135,'Pas de la grille : '+Text);
  OutTextXY(X+371,Y+153,'Proteges : '+IntToStr(Stats.Protected));
  If M<>Nil Then Begin
   OutTextXY(X+371,Y+174,'Sommets : '+IntToStr(S^.VertexCount)+' > '+
    IntToStr(M^.VertexCount));
   OutTextXY(X+371,Y+193,'Faces : '+IntToStr(S^.TriangleCount)+' > '+
    IntToStr(M^.TriangleCount));
   OutTextXY(X+371,Y+212,'Reduction : '+
    IntToStr(100-(M^.TriangleCount*100 Div S^.TriangleCount))+' %');
   OutTextXY(X+371,Y+231,'Effondrees : '+IntToStr(Stats.Collapsed));
   OutTextXY(X+371,Y+250,'Doublons : '+IntToStr(Stats.Duplicates));
   Str(Stats.MaxMove:0:5,Text);
   OutTextXY(X+371,Y+269,'Deplacement max. : '+Text);
  End;
  Button(371,291,109,'Filaire',O.Mode=1);
  Button(490,291,112,'Vue initiale',False);
  Text:='Sortie : nouveau calque';
  If ReplaceLayer Then Text:='Sortie : remplacer le calque';
  Button(371,323,231,Text,ReplaceLayer);
  SetColor(Black);
  OutTextXY(X+16,Y+359,'Glisser : pivoter. +/- : finesse de la grille.');
  OutTextXY(X+16,Y+378,'Les UV des faces conservees restent disponibles.');
  OutTextXY(X+16,Y+396,'La simplification peut modifier la topologie.');
  Button(371,383,109,'Annuler',False);Button(490,383,112,'Appliquer',False);
  SetColor(Red);OutTextXY(X+16,Y+421,Copy(Message,1,73));
  ShowMouseCursor;Dirty:=False;
 End;
 Procedure Change(N:Integer);
 Begin Res:=Max(2,Min(256,N));Rebuild:=True;Dirty:=True;End;
 Procedure Apply;
 Begin
  If Rebuild Then Draw;
  If M=Nil Then Exit;
  Target:=-1;If ReplaceLayer Then Target:=ActiveLayer;
  If (Target<0) And (LayerCount>=MAX_LAYERS) Then
   Message:='Huit calques maximum. Choisissez Remplacer.'
  Else If ImportMeshLayer(M,Camera,Target) Then Done:=True
  Else Message:='Application annulee ou memoire insuffisante.';
  Dirty:=True;
 End;
Begin
 ResetToolTip;MenuActive:=False;S:=Layers[ActiveLayer].Mesh;
 If S=Nil Then Begin
  ShowDialog('Simplifier maillage','Selectionnez un calque 3D.');Exit;
 End;
 M:=Nil;Camera:=Layers[ActiveLayer].MeshOptions;O:=Camera;
 X:=(ScreenWidth-620) Div 2;Y:=(ScreenHeight-440) Div 2;HostOpen(X,Y,620,440);
 Res:=32;Protect:=True;ReplaceLayer:=False;Before:=False;
 Dirty:=True;Rebuild:=True;Done:=False;Drag:=False;Message:='';
 GetMouseStateLocal(MX,MY,Prev);
 Repeat
  If Dirty Then Draw;
  GetMouseStateLocal(MX,MY,MB);
  If ((MB And 1)<>0) And ((Prev And 1)=0) Then Begin
   If Hit(16,36,180,59) Then Before:=True
   Else If Hit(192,36,356,59) Then Before:=False
   Else If Hit(371,36,413,59) Then Change(Res-1)
   Else If Hit(558,36,602,59) Then Change(Res+1)
   Else If Hit(371,68,443,91) Then Change(8)
   Else If Hit(450,68,522,91) Then Change(32)
   Else If Hit(529,68,602,91) Then Change(128)
   Else If Hit(371,101,602,124) Then Begin
    Protect:=Not Protect;Rebuild:=True;
   End Else If Hit(371,291,480,314) Then Begin
    If O.Mode=1 Then O.Mode:=0 Else O.Mode:=1;
   End Else If Hit(490,291,602,314) Then O:=Camera
   Else If Hit(371,323,602,346) Then ReplaceLayer:=Not ReplaceLayer
   Else If Hit(371,383,480,406) Then Done:=True
   Else If Hit(490,383,602,406) Then Apply
   Else If Hit(16,69,355,343) Then Begin Drag:=True;OldX:=MX;OldY:=MY;End;
   Dirty:=True;
  End;
  If (MB And 1)=0 Then Drag:=False;
  If Drag And ((MX<>OldX) Or (MY<>OldY)) Then Begin
   O.RY:=Max(-3600,Min(3600,O.RY+(MX-OldX)*5));
   O.RX:=Max(-3600,Min(3600,O.RX+(MY-OldY)*5));
   OldX:=MX;OldY:=MY;Dirty:=True;
  End;
  Prev:=MB;
  If Not Done And KeyPressed Then Begin
   K:=ReadKey;
   Case K Of
    #0:K:=ReadKey;
    #27:Done:=True;
    #13:Apply;
    #9:Begin Before:=Not Before;Dirty:=True;End;
    '+':Change(Res+1);
    '-':Change(Res-1);
   End;
  End;
  Delay(10);
 Until Done;
 ReleaseMesh(M);
 GetMouseStateLocal(MouseX,MouseY,MouseButtons);
 OldMouseButtons:=MouseButtons;Drawing:=False;HostClose;DrawFullUI;
End;


Procedure MeshFaceDialog;
Var M:PMesh;O,Camera,Preview:TMeshOptions;P:PByteArr;Hits:PPaintHits;
 F:TPaintFalloff;
 X,Y,MX,MY,MB,Prev,OldX,OldY,Field,PW,PH,L,T,Code:Integer;
 N,Picked,A,B,Visible:LongInt;
 Before,Dirty,Done,Drag,Wire,Valid,ReplaceText,HasPreview:Boolean;
 K:Char;FirstText,LastText,S,Message:String;
 Function Hit(L,T,R,B:Integer):Boolean;
 Begin Hit:=(MX>=X+L) And (MX<=X+R) And (MY>=Y+T) And (MY<=Y+B);End;
 Procedure Button(L,T,W:Integer;Const Caption:String;On:Boolean);
 Begin
  HostButton(X+L,Y+T,X+L+W,Y+T+23,Caption,On);
 End;
 Procedure ReadRange;
 Begin
  Val(FirstText,A,Code);Valid:=Code=0;
  Val(LastText,B,Code);
  Valid:=Valid And (Code=0) And (A>=1) And (B>=A) And (B<=N);
  If Valid Then Begin O.FaceFirst:=A-1;O.FaceLast:=B-1;End;
 End;
 Procedure Draw;
 Var I,J:Integer;Index:LongInt;C:Byte;
 Begin
  ReadRange;Preview:=O;Preview.Mode:=0;
  If Before Or Not Valid Then Preview.FaceFilter:=0;
  If Wire Then Preview.Mode:=2;
  HasPreview:=RenderMeshSurface(M,Preview,PW,PH,False,P,4,F,Nil,
   Hits,False);
  Visible:=N;
  If Valid Then Case O.FaceFilter Of
   1:Visible:=B-A+1;
   2:Visible:=N-(B-A+1);
  End;
  HideMouseCursor;FillRect(X,Y,X+620,Y+440,LightGray);
  DrawBevel(X,Y,X+620,Y+440,True);
  FillRect(X+3,Y+3,X+617,Y+26,Blue);SetColor(White);
  OutTextXY(X+12,Y+10,'Affichage / Masque polygones');
  Button(16,36,162,'Toutes les faces',Before);
  Button(193,36,163,'Apercu filtre',Not Before);
  FillRect(X+16,Y+68,X+356,Y+325,DarkGray);
  If HasPreview Then Begin
   For J:=0 To PH-1 Do For I:=0 To PW-1 Do Begin
    Index:=LongInt(J)*PW+I;C:=P^[Index];
    If C=255 Then Begin
     C:=White;If ((I Div 10+J Div 10) And 1)<>0 Then C:=LightGray;
    End Else If (Picked>=0) And (Hits^[Index]=Picked) And
     ((I+J) Mod 4<2) Then C:=LightGreen;
    PutPixel(X+L+I,Y+T+J,C);
   End;
   FreeMem(P,LongInt(PW)*PH);
  End;
  Button(371,36,231,'Afficher tout',O.FaceFilter=0);
  Button(371,68,231,'Isoler la plage',O.FaceFilter=1);
  Button(371,100,231,'Masquer la plage',O.FaceFilter=2);
  SetColor(Black);
  OutTextXY(X+371,Y+140,'Indices de faces (1 a '+IntToStr(N)+')');
  Button(371,157,110,'Debut '+FirstText,Field=0);
  Button(491,157,111,'Fin '+LastText,Field=1);
  Button(371,190,231,'Toute la plage',False);
  SetColor(Black);
  S:='Face pointee : aucune';
  If Picked>=0 Then S:='Face pointee : '+IntToStr(Picked+1);
  OutTextXY(X+371,Y+225,S);
  OutTextXY(X+371,Y+245,'Admises : '+IntToStr(Visible));
  OutTextXY(X+371,Y+265,'Masquees : '+IntToStr(N-Visible));
  Button(371,288,110,'Filaire',Wire);
  Button(491,288,111,'Vue initiale',False);
  SetColor(Black);
  OutTextXY(X+16,Y+340,'Clic gauche : definir la borne active.');
  OutTextXY(X+16,Y+358,'Clic droit : pivoter. Tab : changer de borne.');
  OutTextXY(X+16,Y+376,'Le maillage entier reste disponible a l''export.');
  Button(371,389,110,'Annuler',False);
  Button(491,389,111,'Appliquer',False);
  S:=Message;
  If Not Valid Then S:='Saisissez une plage valide.';
  SetColor(Red);OutTextXY(X+16,Y+421,Copy(S,1,73));
  ShowMouseCursor;Dirty:=False;
 End;
 Procedure Apply;
 Begin
  ReadRange;
  If (O.FaceFilter<>0) And Not Valid Then Exit;
  Camera.FaceFilter:=O.FaceFilter;Camera.FaceFirst:=O.FaceFirst;
  Camera.FaceLast:=O.FaceLast;Camera.FaceTotal:=N;
  If ImportMeshLayer(M,Camera,ActiveLayer) Then Done:=True
  Else Message:='Application annulee ou memoire insuffisante.';
  Dirty:=True;
 End;
Begin
 ResetToolTip;MenuActive:=False;M:=Layers[ActiveLayer].Mesh;
 If M=Nil Then Begin
  ShowDialog('Masque polygones','Selectionnez un calque 3D.');Exit;
 End;
 Hits:=PPaintHits(RotationAllocate(SizeOf(TPaintHits)));
 If Hits=Nil Then Begin
  ShowDialog('Masque polygones','Memoire insuffisante.');Exit;
 End;
 Camera:=Layers[ActiveLayer].MeshOptions;O:=Camera;N:=M^.TriangleCount;
 If O.FaceTotal<>N Then O.FaceFilter:=0;
 O.FaceTotal:=N;
 FirstText:='1';LastText:=IntToStr(N);
 If O.FaceFilter<>0 Then Begin
  FirstText:=IntToStr(O.FaceFirst+1);LastText:=IntToStr(O.FaceLast+1);
 End;
 FillChar(F,SizeOf(F),0);
 If ImgW>=ImgH Then Begin PW:=256;PH:=Max(1,Round(256.0*ImgH/ImgW));End
 Else Begin PH:=256;PW:=Max(1,Round(256.0*ImgW/ImgH));End;
 L:=16+(340-PW) Div 2;T:=68+(256-PH) Div 2;
 X:=(ScreenWidth-620) Div 2;Y:=(ScreenHeight-440) Div 2;HostOpen(X,Y,620,440);
 Picked:=-1;Field:=0;Before:=False;Wire:=False;Drag:=False;
 Done:=False;Dirty:=True;ReplaceText:=True;Message:='';
 GetMouseStateLocal(MX,MY,Prev);
 Repeat
  If Dirty Then Draw;
  GetMouseStateLocal(MX,MY,MB);
  If ((MB And 2)<>0) And ((Prev And 2)=0) And
   Hit(16,68,356,325) Then Begin Drag:=True;OldX:=MX;OldY:=MY;End;
  If (MB And 2)=0 Then Drag:=False;
  If Drag And ((MX<>OldX) Or (MY<>OldY)) Then Begin
   O.RY:=Max(-3600,Min(3600,O.RY+(MX-OldX)*5));
   O.RX:=Max(-3600,Min(3600,O.RX+(MY-OldY)*5));
   OldX:=MX;OldY:=MY;Dirty:=True;
  End;
  If ((MB And 1)<>0) And ((Prev And 1)=0) And Not Drag Then Begin
   If Hit(16,36,178,59) Then Before:=True
   Else If Hit(193,36,356,59) Then Before:=False
   Else If HasPreview And Hit(L,T,L+PW-1,T+PH-1) Then Begin
    Picked:=Hits^[LongInt(MY-Y-T)*PW+MX-X-L];
    If Picked>=0 Then Begin
     S:=IntToStr(Picked+1);
     If Field=0 Then FirstText:=S Else LastText:=S;
     ReplaceText:=True;
    End;
   End Else If Hit(371,36,602,59) Then O.FaceFilter:=0
   Else If Hit(371,68,602,91) Then O.FaceFilter:=1
   Else If Hit(371,100,602,123) Then O.FaceFilter:=2
   Else If Hit(371,157,481,180) Then Begin Field:=0;ReplaceText:=True;End
   Else If Hit(491,157,602,180) Then Begin Field:=1;ReplaceText:=True;End
   Else If Hit(371,190,602,213) Then Begin
    FirstText:='1';LastText:=IntToStr(N);ReplaceText:=True;
   End Else If Hit(371,288,481,311) Then Wire:=Not Wire
   Else If Hit(491,288,602,311) Then Begin
    O.RX:=Camera.RX;O.RY:=Camera.RY;O.RZ:=Camera.RZ;
   End Else If Hit(371,389,481,412) Then Done:=True
   Else If Hit(491,389,602,412) Then Apply;
   Dirty:=True;
  End;
  Prev:=MB;
  If Not Done And KeyPressed Then Begin
   K:=ReadKey;
   If Field=0 Then S:=FirstText Else S:=LastText;
   Case K Of
    #0:Begin K:=ReadKey;K:=#0;End;
    #27:Done:=True;
    #13:Apply;
    #9:Begin Field:=1-Field;ReplaceText:=True;End;
    #8:Begin Delete(S,Length(S),1);ReplaceText:=False;End;
    '0'..'9':Begin
     If ReplaceText Then S:='';
     If Length(S)<5 Then S:=S+K;
     ReplaceText:=False;
    End;
   End;
   If (K=#8) Or (K In ['0'..'9']) Then
    If Field=0 Then FirstText:=S Else LastText:=S;
   Dirty:=True;
  End;
  Delay(10);
 Until Done;
 FreeMem(Hits,SizeOf(TPaintHits));
 GetMouseStateLocal(MouseX,MouseY,MouseButtons);
 OldMouseButtons:=MouseButtons;Drawing:=False;HostClose;DrawFullUI;
End;




Type TTracePixel=Record X,Y:Integer;End;
 TTraceLoop=Array[0..262143] Of TTracePixel;
 PTraceLoop=^TTraceLoop;

Function TraceMeshSilhouette(P:PByteArr;W,H,Budget:Integer;
 Tolerance:Double;Var Path:TVectorPath;Var Loops:LongInt;
 Var Area:Double):Boolean;
Const DX:Array[0..3] Of Integer=(1,0,-1,0);
 DY:Array[0..3] Of Integer=(0,1,0,-1);
 SX:Array[0..3] Of Integer=(0,1,1,0);
 SY:Array[0..3] Of Integer=(0,0,1,1);
Var Seen:PByteArr;Run,Best:PTraceLoop;
 X,Y,D,CX,CY,CD,NX,NY,ND,K:Integer;
 N,BestN,I,J,Prev,Next,Offset:LongInt;Bit:Byte;
 A,Cross,Len2,AX,AY,BX,BY:Double;
 Found,Closed,Reduced:Boolean;
 Function Solid(X,Y:Integer):Boolean;
 Begin
  Solid:=False;
  If (X>=0) And (X<W) And (Y>=0) And (Y<H) Then
   Solid:=P^[LongInt(Y)*W+X]<>255;
 End;
 Function Boundary(X,Y,D:Integer;Var Index:LongInt;Var Bit:Byte):Boolean;
 Var U,V:Integer;
 Begin
  U:=X-SX[D];V:=Y-SY[D];Boundary:=False;
  If Not Solid(U,V) Then Exit;
  If Solid(U+DY[D],V-DX[D]) Then Exit;
  Index:=LongInt(V)*W+U;Bit:=1 Shl D;
  Boundary:=True;
 End;
Begin
 TraceMeshSilhouette:=False;Path.Count:=0;Path.Closed:=False;
 Loops:=0;Area:=0;BestN:=0;
 Seen:=PByteArr(RotationAllocate(LongInt(W)*H));
 Run:=PTraceLoop(RotationAllocate(SizeOf(TTraceLoop)));
 Best:=PTraceLoop(RotationAllocate(SizeOf(TTraceLoop)));
 If (Seen<>Nil) And (Run<>Nil) And (Best<>Nil) Then Begin
  FillChar(Seen^,LongInt(W)*H,0);
  For Y:=0 To H-1 Do For X:=0 To W-1 Do If Solid(X,Y) Then
   For D:=0 To 3 Do Begin
    CX:=X+SX[D];CY:=Y+SY[D];CD:=D;
    If Not Boundary(CX,CY,CD,Offset,Bit) Then Continue;
    If (Seen^[Offset] And Bit)<>0 Then Continue;
    A:=0;N:=0;Closed:=False;
    Repeat
     If Not Boundary(CX,CY,CD,Offset,Bit) Then Break;
     If (Seen^[Offset] And Bit)<>0 Then Break;
     Seen^[Offset]:=Seen^[Offset] Or Bit;
     Run^[N].X:=CX;Run^[N].Y:=CY;Inc(N);
     NX:=CX+DX[CD];NY:=CY+DY[CD];
     A:=A+LongInt(CX)*NY-LongInt(NX)*CY;
     Found:=False;
     For K:=1 DownTo -1 Do Begin
      ND:=(CD+K+4) Mod 4;
      If Boundary(NX,NY,ND,Offset,Bit) Then Begin Found:=True;Break;End;
     End;
     If Not Found Then Break;
     CX:=NX;CY:=NY;CD:=ND;
     Closed:=(CX=X+SX[D]) And (CY=Y+SY[D]) And (CD=D);
    Until Closed Or (N>=262144);
    If Closed And (N>=3) Then Begin
     Inc(Loops);
     If A>Area Then Begin
      Area:=A;BestN:=N;Move(Run^,Best^,N*SizeOf(TTracePixel));
     End;
    End;
   End;
  If BestN>=3 Then Begin
   Area:=Area/2;
   Repeat
    Reduced:=False;J:=0;
    For I:=0 To BestN-1 Do Begin
     Prev:=(I+BestN-1) Mod BestN;Next:=(I+1) Mod BestN;
     AX:=Best^[Next].X-Best^[Prev].X;
     AY:=Best^[Next].Y-Best^[Prev].Y;
     BX:=Best^[I].X-Best^[Prev].X;BY:=Best^[I].Y-Best^[Prev].Y;
     Cross:=AX*BY-AY*BX;Len2:=AX*AX+AY*AY;
     If ((I And 1)<>0) And (BestN>3) And (Len2>0) And
      (Cross*Cross<=Tolerance*Tolerance*Len2) Then Reduced:=True
     Else Begin Run^[J]:=Best^[I];Inc(J);End;
    End;
    If J<3 Then Break;
    BestN:=J;Move(Run^,Best^,J*SizeOf(TTracePixel));
   Until Not Reduced;
   Path.Count:=Budget;If BestN<Budget Then Path.Count:=BestN;
   For I:=0 To Path.Count-1 Do Begin
    J:=I*BestN Div Path.Count;
    Path.Points[I].X:=Best^[J].X/W;Path.Points[I].Y:=Best^[J].Y/H;
   End;
   Path.Closed:=True;TraceMeshSilhouette:=True;
  End;
 End;
 If Seen<>Nil Then FreeMem(Seen,LongInt(W)*H);
 If Run<>Nil Then FreeMem(Run,SizeOf(TTraceLoop));
 If Best<>Nil Then FreeMem(Best,SizeOf(TTraceLoop));
End;

Procedure TraceMeshDialog;
Var M:PMesh;O,Camera:TMeshOptions;P:PByteArr;Path:TVectorPath;
 X,Y,MX,MY,MB,Prev,PW,PH,L,T,OldX,OldY,Budget,View,Detail:Integer;
 Loops:LongInt;Area:Double;Dirty,Rebuild,Reproject,Done,Drag:Boolean;
 K:Char;S,Message:String;
 Function Hit(L,T,R,B:Integer):Boolean;
 Begin Hit:=(MX>=X+L) And (MX<=X+R) And (MY>=Y+T) And (MY<=Y+B);End;
 Procedure Button(L,T,W:Integer;Const Caption:String;On:Boolean);
 Begin
  HostButton(X+L,Y+T,X+L+W,Y+T+23,Caption,On);
 End;
 Procedure Calculate;
 Begin
  If Reproject Then Begin
   If P<>Nil Then FreeMem(P,LongInt(PW)*PH);
   RenderMesh(M,O,PW,PH,False,P);Reproject:=False;
  End;
  Path.Count:=0;Loops:=0;Area:=0;Message:='';
  If P=nil Then Message:='Rendu indisponible.'
  Else If Not TraceMeshSilhouette(P,PW,PH,Budget,Detail/4,
   Path,Loops,Area) Then Message:='Aucun contour exploitable.';
  Rebuild:=False;
 End;
 Procedure Draw;
 Var I,J,A,B:Integer;C:Byte;
 Begin
  If Rebuild Then Calculate;
  HideMouseCursor;FillRect(X,Y,X+620,Y+440,LightGray);
  DrawBevel(X,Y,X+620,Y+440,True);
  FillRect(X+3,Y+3,X+617,Y+26,Blue);SetColor(White);
  OutTextXY(X+12,Y+10,'Trace depuis calque 3D - contour editable');
  Button(16,36,103,'Modele',View=0);
  Button(133,36,103,'Contour seul',View=1);
  Button(250,36,106,'Silhouette',View=2);
  FillRect(X+16,Y+67,X+356,Y+336,DarkGray);
  For J:=0 To PH-1 Do For I:=0 To PW-1 Do Begin
   C:=White;
   If (View<>1) And (P<>Nil) Then Begin
    C:=P^[LongInt(J)*PW+I];
    If C=255 Then C:=White Else If View=2 Then C:=Black;
   End;
   PutPixel(X+L+I,Y+T+J,C);
  End;
  For I:=0 To Path.Count-1 Do Begin
   J:=(I+1) Mod Path.Count;
   A:=X+L+Round(Path.Points[I].X*PW);
   B:=Y+T+Round(Path.Points[I].Y*PH);
   SetColor(LightRed);Line(A,B,X+L+Round(Path.Points[J].X*PW),
    Y+T+Round(Path.Points[J].Y*PH));
   SetColor(Blue);PutPixel(A,B,Blue);
  End;
  SetColor(Black);
  OutTextXY(X+373,Y+43,'Budget de points');
  Button(372,61,70,'32',Budget=32);Button(450,61,70,'64',Budget=64);
  Button(528,61,74,'128',Budget=128);
  Button(372,102,44,'-',False);Button(558,102,44,'+',False);
  SetColor(Black);Str(Detail/4:0:2,S);
  OutTextXY(X+427,Y+110,S+' px');
  OutTextXY(X+373,Y+139,'Tolerance de simplification');
  OutTextXY(X+373,Y+166,'Boucles detectees : '+IntToStr(Loops));
  OutTextXY(X+373,Y+186,'Points retenus : '+IntToStr(Path.Count));
  OutTextXY(X+373,Y+206,'Surface : '+IntToStr(Round(Area))+' px');
  OutTextXY(X+373,Y+226,'Analyse : '+IntToStr(PW)+' x '+IntToStr(PH));
  Button(372,250,230,'Revenir a la vue du calque',False);
  If WorkingPath.Count>0 Then Begin
   SetColor(Red);OutTextXY(X+373,Y+286,'Remplace le trace de travail.');
  End;
  SetColor(Black);
  OutTextXY(X+16,Y+354,'Glisser : pivoter. La vue choisie determine la forme.');
  OutTextXY(X+16,Y+373,'Seul le plus grand contour exterieur est conserve.');
  OutTextXY(X+16,Y+392,'Le trace se modifie avec Plume / Selection de trace.');
  Button(372,384,107,'Annuler',False);Button(490,384,112,'Creer trace',False);
  SetColor(Red);OutTextXY(X+16,Y+420,Copy(Message,1,73));
  ShowMouseCursor;Dirty:=False;
 End;
 Procedure Apply;
 Var R:PRotationUndo;
 Begin
  If Rebuild Then Calculate;
  If Path.Count<3 Then Exit;
  R:=MeshUndoCopy;
  If R=Nil Then Begin Message:='Memoire insuffisante.';Dirty:=True;Exit;End;
  MakeUndoRoom;RotationUndo[UndoCount]:=R;UndoBuffers[UndoCount]:=Nil;
  Inc(UndoCount);WorkingPath:=Path;WorkingPathSelected:=-1;
  CurrentTool:=TOOL_PATHSEL;Done:=True;
 End;
Begin
 ResetToolTip;MenuActive:=False;M:=Layers[ActiveLayer].Mesh;
 If M=Nil Then Begin ShowDialog('Trace 3D','Selectionnez un calque 3D.');
  Exit;End;
 Camera:=Layers[ActiveLayer].MeshOptions;Camera.Mode:=0;O:=Camera;
 If ImgW>=ImgH Then Begin PW:=256;PH:=Max(1,Round(256.0*ImgH/ImgW));End
 Else Begin PH:=256;PW:=Max(1,Round(256.0*ImgW/ImgH));End;
 L:=17+(338-PW) Div 2;T:=68+(267-PH) Div 2;
 X:=(ScreenWidth-620) Div 2;Y:=(ScreenHeight-440) Div 2;HostOpen(X,Y,620,440);
 P:=Nil;Budget:=128;Detail:=2;View:=0;Message:='';
 Dirty:=True;Rebuild:=True;Reproject:=True;Done:=False;Drag:=False;
 GetMouseStateLocal(MX,MY,Prev);
 Repeat
  If Dirty Then Draw;
  GetMouseStateLocal(MX,MY,MB);
  If ((MB And 1)<>0) And ((Prev And 1)=0) Then Begin
   If Hit(16,36,356,59) Then View:=Min(2,(MX-X-16) Div 117)
   Else If Hit(372,61,602,84) Then Begin
    Case (MX-X-372) Div 78 Of 0:Budget:=32;1:Budget:=64;2:Budget:=128;End;
    Rebuild:=True;
   End Else If Hit(372,102,416,125) Then Begin
    Detail:=Max(0,Detail-1);Rebuild:=True;
   End Else If Hit(558,102,602,125) Then Begin
    Detail:=Min(16,Detail+1);Rebuild:=True;
   End Else If Hit(372,250,602,273) Then Begin
    O:=Camera;Rebuild:=True;Reproject:=True;
   End Else If Hit(372,384,479,407) Then Done:=True
   Else If Hit(490,384,602,407) Then Apply
   Else If Hit(16,67,356,336) Then Begin Drag:=True;OldX:=MX;OldY:=MY;End;
   Dirty:=True;
  End;
  If (MB And 1)=0 Then Drag:=False;
  If Drag And ((MX<>OldX) Or (MY<>OldY)) Then Begin
   O.RY:=Max(-3600,Min(3600,O.RY+(MX-OldX)*5));
   O.RX:=Max(-3600,Min(3600,O.RX+(MY-OldY)*5));
   OldX:=MX;OldY:=MY;Dirty:=True;Rebuild:=True;Reproject:=True;
  End;
  Prev:=MB;
  If Not Done And KeyPressed Then Begin
   K:=ReadKey;
   Case K Of
    #0:K:=ReadKey;
    #27:Done:=True;
    #13:Apply;
    #9:Begin View:=(View+1) Mod 3;Dirty:=True;End;
   End;
  End;
  Delay(10);
 Until Done;
 If P<>Nil Then FreeMem(P,LongInt(PW)*PH);
 GetMouseStateLocal(MouseX,MouseY,MouseButtons);
 OldMouseButtons:=MouseButtons;Drawing:=False;HostClose;DrawFullUI;
End;



Procedure RenderFileDialog;
Var M:PMesh;O,Camera:TMeshOptions;P,Full:PByteArr;
 X,Y,MX,MY,MB,Prev,W,H,PW,PH,L,T,Format,Bg,Field,Code,OldX,OldY:Integer;
 Valid,Dirty,Rebuild,Done,Drag,ReplaceText,Link:Boolean;
 K:Char;WT,HT,Name,Ext,Message,S:String;
 Function Hit(L,T,R,B:Integer):Boolean;
 Begin Hit:=(MX>=X+L) And (MX<=X+R) And (MY>=Y+T) And (MY<=Y+B);End;
 Procedure Button(L,T,W:Integer;Const Caption:String;On:Boolean);
 Begin
  HostButton(X+L,Y+T,X+L+W,Y+T+23,Caption,On);
 End;
 Procedure Parse;
 Var A,B:LongInt;
 Begin
  Val(WT,A,Code);Valid:=Code=0;
  Val(HT,B,Code);
  Valid:=Valid And (Code=0) And (A>=1) And (A<=4096) And
   (B>=1) And (B<=4096);
  If Valid Then Begin W:=A;H:=B;End;
 End;
 Procedure SetDimensions(A,B:Integer);
 Begin
  WT:=IntToStr(A);HT:=IntToStr(B);Rebuild:=True;Dirty:=True;
 End;
 Procedure Draw;
 Var I,J:Integer;C:Byte;Bytes:LongInt;Caption:String;
 Begin
  Parse;
  If Rebuild And Valid Then Begin
   If P<>Nil Then FreeMem(P,LongInt(PW)*PH);
   If LongInt(W)*268>=LongInt(H)*340 Then Begin
    PW:=340;PH:=Max(1,Round(340.0*H/W));
   End Else Begin PH:=268;PW:=Max(1,Round(268.0*W/H));End;
   L:=16+(340-PW) Div 2;T:=68+(268-PH) Div 2;
   If Not RenderMesh(M,O,PW,PH,False,P) Then
    Message:='Apercu indisponible.';
   Rebuild:=False;
  End;
  HideMouseCursor;FillRect(X,Y,X+620,Y+440,LightGray);
  DrawBevel(X,Y,X+620,Y+440,True);
  FillRect(X+3,Y+3,X+617,Y+26,Blue);SetColor(White);
  OutTextXY(X+12,Y+10,'Rendu vers fichier - export image 3D');
  SetColor(Black);
  OutTextXY(X+16,Y+43,'Calque : '+Layers[ActiveLayer].Name);
  FillRect(X+16,Y+68,X+355,Y+335,DarkGray);
  If P<>Nil Then For J:=0 To PH-1 Do For I:=0 To PW-1 Do Begin
   C:=P^[LongInt(J)*PW+I];
   If C=255 Then Begin
    If Bg>=0 Then C:=Bg Else Begin C:=White;
     If ((I Div 12+J Div 12) And 1)<>0 Then C:=LightGray;End;
   End;
   PutPixel(X+L+I,Y+T+J,C);
  End;
  Button(370,36,71,'BMP',Format=0);
  Button(450,36,71,'TGA',Format=1);
  Button(530,36,72,'PPM',Format=2);
  Button(370,68,112,'L '+WT+' px',Field=0);
  Button(490,68,112,'H '+HT+' px',Field=1);
  Button(370,101,112,'Document',False);
  Button(490,101,112,'Proportions',Link);
  Button(370,133,112,'1024 x 1024',False);
  Button(490,133,112,'1920 x 1080',False);
  Caption:='Fond blanc';If Bg=Black Then Caption:='Fond noir';
  If Bg<0 Then Caption:='Fond transparent';
  Button(370,165,232,Caption,False);
  Case O.Mode Of 0:Caption:='Solide';1:Caption:='Filaire';
   2:Caption:='Solide + fil';End;
  Button(370,197,112,Caption,False);
  Caption:='Ortho.';If O.Perspective Then Caption:='Perspective';
  Button(490,197,112,Caption,False);
  Button(370,229,112,'Vue initiale',False);
  Button(490,229,112,'Tramage',O.Dither);
  SetColor(Black);
  If Valid Then Begin
   Bytes:=RenderImageRow(W,Format,Bg)*H;
   Case Format Of
    0:Inc(Bytes,SizeOf(TBMPFileHeader)+SizeOf(TBMPInfoHeader));
    1:Inc(Bytes,18);
    2:Inc(Bytes,9+Length(IntToStr(W))+Length(IntToStr(H)));
   End;
   OutTextXY(X+370,Y+271,'Fichier : '+IntToStr(Bytes)+' octets');
   OutTextXY(X+370,Y+291,'Rendu : '+IntToStr(LongInt(W)*H)+' pixels');
   OutTextXY(X+370,Y+311,'Memoire : '+
    IntToStr(LongInt(W)*H*5+SizeOf(TMeshProjection))+' o');
  End;
  OutTextXY(X+16,Y+351,'Glisser : pivoter. Tab : largeur / hauteur.');
  OutTextXY(X+16,Y+370,'La sortie reprend le cadrage et les faces visibles.');
  OutTextXY(X+16,Y+389,'TGA 32 bits pour un fond transparent.');
  Button(370,381,112,'Annuler',False);
  Button(490,381,112,'Enregistrer',False);
  S:=Message;If Not Valid Then S:='Dimensions : de 1 a 4096 pixels.';
  SetColor(Red);OutTextXY(X+16,Y+420,Copy(S,1,73));
  ShowMouseCursor;Dirty:=False;
 End;
 Procedure Apply;
 Var PreviousFormat:Integer;Chosen:Boolean;Error:String;
 Begin
  Parse;If Not Valid Then Exit;
  PreviousFormat:=FD_MeshExportFormat;FD_MeshExportFormat:=Format+4;
  Chosen:=FD_Save('Enregistrer le rendu 3D',Name,Ext);
  FD_MeshExportFormat:=PreviousFormat;
  GetMouseStateLocal(MX,MY,MB);
  If Chosen Then Begin
   If RenderMesh(M,O,W,H,True,Full) Then Begin
    If WriteRenderExport(Nil,Name,Format,False,False,Full,W,H,Bg,Error)
     Then Begin
      If Error='' Then Error:='Image enregistree : '+Name;
      ShowDialog('Rendu vers fichier',Error);Done:=True;
     End Else Message:=Error;
    FreeMem(Full,LongInt(W)*H);
   End Else Message:='Rendu annule ou memoire insuffisante.';
  End;
  Dirty:=True;
 End;
 Procedure EditSize;
 Var V:LongInt;
 Begin
  If Field=0 Then WT:=S Else HT:=S;
  If Link Then Begin
   Val(S,V,Code);
   If (Code=0) And (V>=1) And (V<=4096) Then Begin
    If Field=0 Then HT:=IntToStr(Max(1,Round(V*1.0*ImgH/ImgW)))
    Else WT:=IntToStr(Max(1,Round(V*1.0*ImgW/ImgH)));
   End;
  End;
  Rebuild:=True;
 End;
Begin
 ResetToolTip;MenuActive:=False;M:=Layers[ActiveLayer].Mesh;
 If M=Nil Then Begin
  ShowDialog('Rendu vers fichier','Selectionnez un calque 3D.');Exit;
 End;
 Camera:=Layers[ActiveLayer].MeshOptions;O:=Camera;P:=Nil;
 X:=(ScreenWidth-620) Div 2;Y:=(ScreenHeight-440) Div 2;HostOpen(X,Y,620,440);
 SetDimensions(ImgW,ImgH);
 Format:=1;Bg:=-1;Field:=0;Link:=True;
 Name:='rendu.tga';Message:='';Done:=False;Drag:=False;ReplaceText:=True;
 GetMouseStateLocal(MX,MY,Prev);
 Repeat
  If Dirty Then Draw;
  GetMouseStateLocal(MX,MY,MB);
  If ((MB And 1)<>0) And ((Prev And 1)=0) Then Begin
   If Hit(370,36,602,59) Then Begin
    Format:=Min(2,(MX-X-370) Div 80);
    If (Format<>1) And (Bg<0) Then Bg:=White;
   End Else If Hit(370,68,602,91) Then Begin
    Field:=Ord(MX>=X+490);ReplaceText:=True;
   End Else If Hit(370,101,482,124) Then SetDimensions(ImgW,ImgH)
   Else If Hit(490,101,602,124) Then Link:=Not Link
   Else If Hit(370,133,482,156) Then SetDimensions(1024,1024)
   Else If Hit(490,133,602,156) Then SetDimensions(1920,1080)
   Else If Hit(370,165,602,188) Then Begin
    If Bg<0 Then Bg:=White Else If Bg=White Then Bg:=Black
    Else If Format=1 Then Bg:=-1 Else Bg:=White;
   End Else If Hit(370,197,482,220) Then Begin
    O.Mode:=(O.Mode+1) Mod 3;Rebuild:=True;
   End Else If Hit(490,197,602,220) Then Begin
    O.Perspective:=Not O.Perspective;Rebuild:=True;
   End Else If Hit(370,229,482,252) Then Begin O:=Camera;Rebuild:=True;End
   Else If Hit(490,229,602,252) Then Begin
    O.Dither:=Not O.Dither;Rebuild:=True;
   End Else If Hit(370,381,482,404) Then Done:=True
   Else If Hit(490,381,602,404) Then Apply
   Else If Hit(16,68,355,335) Then Begin Drag:=True;OldX:=MX;OldY:=MY;End;
   Dirty:=True;
  End;
  If (MB And 1)=0 Then Drag:=False;
  If Drag And ((MX<>OldX) Or (MY<>OldY)) Then Begin
   O.RY:=Max(-3600,Min(3600,O.RY+(MX-OldX)*5));
   O.RX:=Max(-3600,Min(3600,O.RX+(MY-OldY)*5));
   OldX:=MX;OldY:=MY;Dirty:=True;Rebuild:=True;
  End;
  Prev:=MB;
  If Not Done And KeyPressed Then Begin
   K:=ReadKey;
   If Field=0 Then S:=WT Else S:=HT;
   Case K Of
    #0:K:=ReadKey;
    #27:Done:=True;
    #13:Apply;
    #9:Begin Field:=1-Field;ReplaceText:=True;End;
    #8:Begin Delete(S,Length(S),1);ReplaceText:=False;EditSize;End;
    '0'..'9':Begin
     If ReplaceText Then S:='';
     If Length(S)<4 Then S:=S+K;
     ReplaceText:=False;EditSize;
    End;
   End;
   Dirty:=True;
  End;
  Delay(10);
 Until Done;
 If P<>Nil Then FreeMem(P,LongInt(PW)*PH);
 GetMouseStateLocal(MouseX,MouseY,MouseButtons);
 OldMouseButtons:=MouseButtons;Drawing:=False;HostClose;DrawFullUI;
End;


Type TSketchOptions=Record
 Style,Width,Spacing,Strength,Direction,Ink,Paper:Integer;
 End;

Function SketchMeshPixels(Source:PByteArr;W,H,ReferenceW:Integer;
 Const E:TSketchOptions;Var P:PByteArr;Var Marks:LongInt):Boolean;
Var X,Y,TX,TY,R,Gap,Tone,A,B,Phase,Limit,Grain:Integer;
 I,Size:LongInt;C:Byte;Edge,Mark:Boolean;
 Function At(X,Y:Integer):Byte;
 Begin
  At:=255;
  If (X>=0) And (X<W) And (Y>=0) And (Y<H) Then
   At:=Source^[LongInt(Y)*W+X];
 End;
 Function Shade(C:Byte):Integer;
 Begin
  Shade:=(VGA_R[C]*3+VGA_G[C]*6+VGA_B[C]) Div 10;
 End;
Begin
 Marks:=0;Size:=LongInt(W)*H;P:=PByteArr(RotationAllocate(Size));
 SketchMeshPixels:=P<>Nil;If P=Nil Then Exit;
 R:=Max(1,Round(E.Width*1.0*W/ReferenceW));
 Gap:=Max(2,Round(E.Spacing*1.0*W/ReferenceW));
 If E.Paper<0 Then FillChar(P^,Size,255)
 Else FillChar(P^,Size,E.Paper);
 For Y:=0 To H-1 Do For X:=0 To W-1 Do Begin
  I:=LongInt(Y)*W+X;C:=Source^[I];If C>15 Then Continue;
  Tone:=Shade(C);Limit:=(255-Tone)*E.Strength Div 100;
  Edge:=False;
  For B:=-1 To 1 Do For A:=-1 To 1 Do If Abs(A)+Abs(B)=1 Then Begin
   C:=At(X+A*R,Y+B*R);
   If C=255 Then Edge:=True
   Else If (E.Strength>0) And (Abs(Shade(C)-Tone)>80-E.Strength Div 2)
    Then Edge:=True;
  End;
  Mark:=Edge;
  If Not Mark Then Case E.Style Of
   1,2:Begin
    Case E.Direction Of
     0:Begin TX:=X+Y;TY:=X-Y;End;
     1:Begin TX:=X-Y;TY:=X+Y;End;
     2:Begin TX:=Y;TY:=X;End;
     3:Begin TX:=X;TY:=Y;End;
    End;
    Phase:=TileWrap(TX,Gap);
    Mark:=(Limit>=55) And (Phase<R);
    If (E.Style=2) And (Limit>=110) Then
     Mark:=Mark Or (TileWrap(TY,Gap)<R);
   End;
   3:Begin
    Grain:=(LongInt(X)*53+LongInt(Y)*97+
     (LongInt(X)*Y Mod 251)*19) And 255;
    Mark:=(Grain<Limit Div 2);
   End;
  End;
  If Mark Then Begin P^[I]:=E.Ink;Inc(Marks);End;
 End;
End;

Function CommitSketch(P:PByteArr):Boolean;
Var R:PRotationUndo;I:Integer;
Begin
 CommitSketch:=False;
 If (P=Nil) Or (LayerCount>=MAX_LAYERS) Then Exit;
 R:=MeshUndoCopy;If R=Nil Then Exit;
 MakeUndoRoom;RotationUndo[UndoCount]:=R;UndoBuffers[UndoCount]:=Nil;
 Inc(UndoCount);
 I:=LayerCount;Inc(LayerCount);FillChar(Layers[I],SizeOf(TLayer),0);
 Layers[I].Used:=True;Layers[I].Visible:=True;Layers[I].Opacity:=100;
 Layers[I].Pixels:=P;Layers[I].Name:='Esquisse 3D';
 ActiveLayer:=I;SelectionActive:=False;ImageModified:=True;
 CommitSketch:=True;
End;

Procedure SketchBrushDialog;
Const Styles:Array[0..3] Of String[17]=
 ('Contour','Hachures','Hachures croisees','Pointille');
 Directions:Array[0..3] Of String[10]=
 ('Diagonale','Inverse','Horizontal','Vertical');
Var M:PMesh;O,Camera:TMeshOptions;Src,P,Full,Q:PByteArr;E:TSketchOptions;
 X,Y,MX,MY,MB,Prev,PW,PH,L,T,Field,OldX,OldY:Integer;
 Marks:LongInt;
 Dirty,Rebuild,Reproject,Done,Before,Drag:Boolean;K:Char;Message,S:String;
 Function Hit(L,T,R,B:Integer):Boolean;
 Begin Hit:=(MX>=X+L) And (MX<=X+R) And (MY>=Y+T) And (MY<=Y+B);End;
 Procedure Button(L,T,W:Integer;Const Caption:String;On:Boolean);
 Begin
  HostButton(X+L,Y+T,X+L+W,Y+T+23,Caption,On);
 End;
 Procedure Adjust(D:Integer);
 Begin
  Case Field Of
   0:E.Width:=Max(1,Min(12,E.Width+D));
   1:E.Spacing:=Max(2,Min(48,E.Spacing+D));
   2:E.Strength:=Max(0,Min(100,E.Strength+D*5));
  End;
  Rebuild:=True;Dirty:=True;
 End;
 Procedure Draw;
 Var I,J,A,B:Integer;C:Byte;Shown:PByteArr;
 Begin
  If Reproject Then Begin
   If Src<>Nil Then FreeMem(Src,LongInt(PW)*PH);
   RenderMesh(M,O,PW,PH,False,Src);
   Rebuild:=True;Reproject:=False;
  End;
  If Rebuild Then Begin
   If P<>Nil Then FreeMem(P,LongInt(PW)*PH);P:=Nil;
   Marks:=0;If Src<>Nil Then SketchMeshPixels(Src,PW,PH,ImgW,E,P,Marks);
   If P=Nil Then Message:='Apercu indisponible.';
   Rebuild:=False;
  End;
  Shown:=P;If Before Then Shown:=Src;
  HideMouseCursor;FillRect(X,Y,X+620,Y+440,LightGray);
  DrawBevel(X,Y,X+620,Y+440,True);
  FillRect(X+3,Y+3,X+617,Y+26,Blue);SetColor(White);
  OutTextXY(X+12,Y+10,'Esquisse au pinceau - rendu graphique 3D');
  Button(16,36,162,'Modele',Before);
  Button(194,36,162,'Esquisse',Not Before);
  FillRect(X+16,Y+68,X+355,Y+335,DarkGray);
  For J:=0 To PH-1 Do For I:=0 To PW-1 Do Begin
   C:=255;
   If Shown<>Nil Then C:=Shown^[LongInt(J)*PW+I];
   If C=255 Then Begin C:=White;
    If ((I Div 12+J Div 12) And 1)<>0 Then C:=LightGray;End;
   PutPixel(X+L+I,Y+T+J,C);
  End;
  For I:=0 To 3 Do Button(371,36+I*27,231,Styles[I],E.Style=I);
  Button(371,148,155,'Trait : '+IntToStr(E.Width)+' px',Field=0);
  Button(371,176,155,'Pas : '+IntToStr(E.Spacing)+' px',Field=1);
  Button(371,204,155,'Tons : '+IntToStr(E.Strength)+' %',Field=2);
  Button(534,176,30,'-',False);Button(572,176,30,'+',False);
  Button(371,233,231,'Direction : '+Directions[E.Direction],False);
  S:='Papier transparent';If E.Paper=White Then S:='Papier blanc';
  If E.Paper=Yellow Then S:='Papier jaune';
  Button(371,262,231,S,False);
  For I:=0 To 15 Do Begin
   A:=371+I*14;B:=298;
   FillRect(X+A,Y+B,X+A+11,Y+B+14,I);
   If E.Ink=I Then Begin SetColor(Blue);
    Rectangle(X+A-1,Y+B-1,X+A+12,Y+B+15);End;
  End;
  SetColor(Black);
  OutTextXY(X+371,Y+324,IntToStr(Marks)+' pixels d''encre (apercu)');
  OutTextXY(X+371,Y+342,IntToStr(ImgW)+' x '+IntToStr(ImgH)+' px');
  OutTextXY(X+16,Y+351,'Glisser : pivoter. Tab : choisir le reglage.');
  OutTextXY(X+16,Y+370,'Le trait et le pas sont exprimes en pixels de sortie.');
  OutTextXY(X+16,Y+389,'Sortie : nouveau calque raster.');
  Button(371,381,109,'Annuler',False);
  Button(490,381,112,'Creer calque',False);
  SetColor(Red);OutTextXY(X+16,Y+420,Copy(Message,1,73));
  ShowMouseCursor;Dirty:=False;
 End;
 Procedure Apply;
 Var N:LongInt;
 Begin
  If LayerCount>=MAX_LAYERS Then Message:='Huit calques maximum.'
  Else If RenderMesh(M,O,ImgW,ImgH,True,Full) Then Begin
   If SketchMeshPixels(Full,ImgW,ImgH,ImgW,E,Q,N) Then Begin
    If CommitSketch(Q) Then Done:=True
    Else FreeMem(Q,LongInt(ImgW)*ImgH);
   End;
   FreeMem(Full,LongInt(ImgW)*ImgH);
   If Not Done Then Message:='Memoire insuffisante.';
  End Else Message:='Rendu annule ou memoire insuffisante.';
  Dirty:=True;
 End;
Begin
 ResetToolTip;MenuActive:=False;M:=Layers[ActiveLayer].Mesh;
 If M=Nil Then Begin
  ShowDialog('Esquisse au pinceau','Selectionnez un calque 3D.');Exit;
 End;
 Camera:=Layers[ActiveLayer].MeshOptions;
 Camera.Mode:=0;Camera.Color:=White;Camera.Dither:=False;Camera.Lighting:=0;
 O:=Camera;
 If LongInt(ImgW)*268>=LongInt(ImgH)*340 Then Begin
  PW:=340;PH:=Max(1,Round(340.0*ImgH/ImgW));
 End Else Begin PH:=268;PW:=Max(1,Round(268.0*ImgW/ImgH));End;
 L:=16+(340-PW) Div 2;T:=68+(268-PH) Div 2;
 X:=(ScreenWidth-620) Div 2;Y:=(ScreenHeight-440) Div 2;HostOpen(X,Y,620,440);
 E.Style:=2;E.Width:=1;E.Spacing:=8;E.Strength:=100;E.Direction:=0;
 E.Ink:=Black;E.Paper:=-1;Field:=0;
 P:=Nil;Src:=Nil;Message:='';Before:=False;
 Dirty:=True;Rebuild:=True;Reproject:=True;Done:=False;Drag:=False;
 GetMouseStateLocal(MX,MY,Prev);
 Repeat
  If Dirty Then Draw;
  GetMouseStateLocal(MX,MY,MB);
  If ((MB And 1)<>0) And ((Prev And 1)=0) Then Begin
   If Hit(16,36,178,59) Then Before:=True
   Else If Hit(194,36,356,59) Then Before:=False
   Else If Hit(371,36,602,140) Then Begin
    E.Style:=(MY-Y-36) Div 27;Rebuild:=True;
   End Else If Hit(371,148,526,227) Then Field:=(MY-Y-148) Div 28
   Else If Hit(534,176,564,199) Then Adjust(-1)
   Else If Hit(572,176,602,199) Then Adjust(1)
   Else If Hit(371,233,602,256) Then Begin
    E.Direction:=(E.Direction+1) Mod 4;Rebuild:=True;
   End Else If Hit(371,262,602,285) Then Begin
    If E.Paper<0 Then E.Paper:=White
    Else If E.Paper=White Then E.Paper:=Yellow Else E.Paper:=-1;
    Rebuild:=True;
   End Else If Hit(371,298,592,312) Then Begin
    E.Ink:=(MX-X-371) Div 14;Rebuild:=True;
   End Else If Hit(371,381,480,404) Then Done:=True
   Else If Hit(490,381,602,404) Then Apply
   Else If Hit(16,68,355,335) Then Begin Drag:=True;OldX:=MX;OldY:=MY;End;
   Dirty:=True;
  End;
  If (MB And 1)=0 Then Drag:=False;
  If Drag And ((MX<>OldX) Or (MY<>OldY)) Then Begin
   O.RY:=Max(-3600,Min(3600,O.RY+(MX-OldX)*5));
   O.RX:=Max(-3600,Min(3600,O.RX+(MY-OldY)*5));
   OldX:=MX;OldY:=MY;Dirty:=True;Reproject:=True;
  End;
  Prev:=MB;
  If Not Done And KeyPressed Then Begin
   K:=ReadKey;
   Case K Of
    #0:K:=ReadKey;
    #27:Done:=True;
    #13:Apply;
    #9:Field:=(Field+1) Mod 3;
    '+':Adjust(1);
    '-':Adjust(-1);
    '0':Begin O:=Camera;Reproject:=True;End;
   End;
   Dirty:=True;
  End;
  Delay(10);
 Until Done;
 If Src<>Nil Then FreeMem(Src,LongInt(PW)*PH);
 If P<>Nil Then FreeMem(P,LongInt(PW)*PH);
 GetMouseStateLocal(MouseX,MouseY,MouseButtons);
 OldMouseButtons:=MouseButtons;Drawing:=False;HostClose;DrawFullUI;
End;


Type TPrintProfile=Record
 Width,Depth,Height,Margin,Up:Integer;
 Scale:Double;
 End;
 TPrintLayout=Record
 W,D,H,X,Y:Double;
 Fits:Boolean;
 End;
Var PrintProfile:TPrintProfile;

Procedure LayoutPrintModel(M:PMesh;Const C:TPrintProfile;Var A:TPrintLayout);
Begin
 FillChar(A,SizeOf(A),0);If M=Nil Then Exit;
 A.W:=(Double(M^.Maximum.X)-M^.Minimum.X)*C.Scale;
 If C.Up=0 Then Begin
  A.D:=(Double(M^.Maximum.Z)-M^.Minimum.Z)*C.Scale;
  A.H:=(Double(M^.Maximum.Y)-M^.Minimum.Y)*C.Scale;
 End Else Begin
  A.D:=(Double(M^.Maximum.Y)-M^.Minimum.Y)*C.Scale;
  A.H:=(Double(M^.Maximum.Z)-M^.Minimum.Z)*C.Scale;
 End;
 A.X:=(C.Width-A.W)/2;A.Y:=(C.Depth-A.D)/2;
 A.Fits:=(A.X>=C.Margin) And (A.Y>=C.Margin) And (A.H<=C.Height);
End;

Function PreparePrintSTL(S:PMesh;Const C:TPrintProfile;
 Const A:TPrintLayout;Var M:PMesh;Var Error:String):Boolean;
Var O:TMeshOptions;I:LongInt;DX,DY,DZ:Double;
Begin
 DefaultMeshOptions(O);
 PreparePrintSTL:=PrepareMeshExport(S,O,False,False,C.Up=0,False,
  C.Scale,M,Error);
 If M=Nil Then Exit;
 DX:=A.X-M^.Minimum.X;DY:=A.Y-M^.Minimum.Y;DZ:=-M^.Minimum.Z;
 For I:=0 To M^.VertexCount-1 Do Begin
  M^.Vertices^[I].X:=M^.Vertices^[I].X+DX;
  M^.Vertices^[I].Y:=M^.Vertices^[I].Y+DY;
  M^.Vertices^[I].Z:=M^.Vertices^[I].Z+DZ;
 End;
 M^.Minimum.X:=A.X;M^.Minimum.Y:=A.Y;M^.Minimum.Z:=0;
 M^.Maximum.X:=A.X+A.W;M^.Maximum.Y:=A.Y+A.D;M^.Maximum.Z:=A.H;
End;

Procedure PrintMeshReport(M:PMesh;Var Surface:Double;
 Var Degenerate:LongInt);
Var I:LongInt;T:TMeshTriangle;A,B,C:TMeshVector;
 UX,UY,UZ,VX,VY,VZ,X,Y,Z,D:Double;
Begin
 Surface:=0;Degenerate:=0;
 If M=Nil Then Exit;
 For I:=0 To M^.TriangleCount-1 Do Begin
  T:=M^.Triangles^[I];A:=M^.Vertices^[T.A];
  B:=M^.Vertices^[T.B];C:=M^.Vertices^[T.C];
  UX:=Double(B.X)-A.X;UY:=Double(B.Y)-A.Y;UZ:=Double(B.Z)-A.Z;
  VX:=Double(C.X)-A.X;VY:=Double(C.Y)-A.Y;VZ:=Double(C.Z)-A.Z;
  X:=UY*VZ-UZ*VY;Y:=UZ*VX-UX*VZ;Z:=UX*VY-UY*VX;
  D:=X*X+Y*Y+Z*Z;
  If D=0 Then Inc(Degenerate) Else Surface:=Surface+Sqrt(D)/2;
 End;
End;

Function OpenPreparedSTL(Const Name:String):Boolean;
{$IFDEF SKETCH_NATIVE}
Var Path:String;
{$ENDIF}
Begin
 {$IFDEF SKETCH_NATIVE}
 Path:=Name+#0;
 OpenPreparedSTL:=SFOpenURL(Nil,'open',@Path[1],Nil,Nil,1)>32;
 {$ELSE}
 OpenPreparedSTL:=False;
 {$ENDIF}
End;

Procedure PrintConfigDialog(PrintJob:Boolean);
Const Labels:Array[0..4] Of String[14]=
 ('Largeur mm','Profondeur mm','Hauteur mm','Marge mm','mm par unite');
Var M,Output:PMesh;C:TPrintProfile;A:TPrintLayout;O:TMeshOptions;
 P:PByteArr;X,Y,MX,MY,MB,Prev,Field,View,Code,OldX,OldY:Integer;
 Defects,Degenerate:LongInt;Surface:Double;
 Dirty,Done,Valid,ReplaceText,Drag,Choose,Report:Boolean;K:Char;
 Texts:Array[0..4] Of String;S,Message,Name,Ext,Error,LastSTL:String;
 Function Hit(L,T,R,B:Integer):Boolean;
 Begin Hit:=(MX>=X+L) And (MX<=X+R) And (MY>=Y+T) And (MY<=Y+B);End;
 Procedure Button(L,T,W:Integer;Const Caption:String;On:Boolean);
 Begin
  HostButton(X+L,Y+T,X+L+W,Y+T+23,Caption,On);
 End;
 Function Dec(V:Double):String;
 Var T:String;
 Begin Str(V:0:3,T);Dec:=T;End;
 Procedure Sync;
 Begin
  Texts[0]:=IntToStr(C.Width);Texts[1]:=IntToStr(C.Depth);
  Texts[2]:=IntToStr(C.Height);Texts[3]:=IntToStr(C.Margin);
  Str(C.Scale:0:6,Texts[4]);Dirty:=True;
 End;
 Procedure Parse;
 Var I:Integer;N:Array[0..3] Of LongInt;Scale:Double;
 Begin
  Valid:=False;
  For I:=0 To 3 Do Begin
   Val(Texts[I],N[I],Code);If Code<>0 Then Exit;
   If (N[I]<0) Or (N[I]>2000) Then Exit;
   If (I<3) And (N[I]<1) Then Exit;
  End;
  Val(Texts[4],Scale,Code);If Code<>0 Then Exit;
  If (Scale<0.000001) Or (Scale>1000000) Then Exit;
  If (2*N[3]>=N[0]) Or (2*N[3]>=N[1]) Then Exit;
  C.Width:=N[0];C.Depth:=N[1];C.Height:=N[2];C.Margin:=N[3];
  C.Scale:=Scale;Valid:=True;LayoutPrintModel(M,C,A);
 End;
 Procedure Bed;
 Var SX,SY,I,J,OX,OY,BW,BH:Integer;Scale,Depth,MX,MY,MW,MH:Double;
 Begin
  Depth:=C.Depth;If View=1 Then Depth:=C.Height;
  Scale:=MeshMin(310.0/C.Width,240.0/Depth);
  BW:=Round(C.Width*Scale);BH:=Round(Depth*Scale);
  OX:=X+186-BW Div 2;OY:=Y+195+BH Div 2;
  FillRect(OX,OY-BH,OX+BW,OY,White);
  SetColor(LightGray);
  For I:=1 To 9 Do Begin
   SX:=OX+I*BW Div 10;SY:=OY-I*BH Div 10;
   Line(SX,OY-BH,SX,OY);Line(OX,SY,OX+BW,SY);
  End;
  SetColor(Blue);Rectangle(OX,OY-BH,OX+BW,OY);
  I:=Round(C.Margin*Scale);
  If View=0 Then J:=I Else J:=0;
  SetColor(DarkGray);Rectangle(OX+I,OY-BH+J,OX+BW-I,OY-J);
  If (M<>Nil) And Valid Then Begin
   MX:=A.X;MY:=A.Y;MW:=A.W;MH:=A.D;
   If View=1 Then Begin MY:=0;MH:=A.H;End;
   SX:=OX+Round(MeshMax(0,MX)*Scale);
   SY:=OY-Round(MeshMin(Depth,MY+MH)*Scale);
   I:=OX+Round(MeshMin(C.Width,MX+MW)*Scale);
   J:=OY-Round(MeshMax(0,MY)*Scale);
   If A.Fits Then SetColor(Green) Else SetColor(Red);
   Rectangle(SX,SY,I,J);
   Line(SX,SY,I,J);Line(SX,J,I,SY);
  End;
 End;
 Procedure Draw;
 Var I,J:Integer;D:Byte;
 Begin
  Parse;P:=Nil;
  If Not Report And (View=2) And (M<>Nil) Then
   RenderMesh(M,O,340,254,False,P);
  HideMouseCursor;FillRect(X,Y,X+620,Y+440,LightGray);
  DrawBevel(X,Y,X+620,Y+440,True);
  FillRect(X+3,Y+3,X+617,Y+26,Blue);SetColor(White);
  If PrintJob Then S:='Imprimer en 3D - preparation du fichier'
  Else S:='Config. impression 3D - plateau et echelle';
  OutTextXY(X+12,Y+10,S);
  Button(16,36,105,'Dessus',View=0);
  Button(133,36,105,'Face',View=1);
  Button(250,36,105,'Modele 3D',View=2);
  FillRect(X+16,Y+68,X+355,Y+321,DarkGray);
  If Report Then Begin
   FillRect(X+17,Y+69,X+354,Y+320,White);SetColor(Black);
   OutTextXY(X+26,Y+82,'Bilan du modele a imprimer');
   OutTextXY(X+26,Y+104,'Sommets : '+IntToStr(M^.VertexCount));
   OutTextXY(X+26,Y+124,'Triangles : '+IntToStr(M^.TriangleCount));
   OutTextXY(X+26,Y+144,'Faces sans aire : '+IntToStr(Degenerate));
   S:=IntToStr(Defects);If Defects<0 Then S:='indisponible';
   OutTextXY(X+26,Y+164,'Aretes indexees anormales : '+S);
   OutTextXY(X+26,Y+184,'Aire : '+Dec(Surface*C.Scale*C.Scale)+' mm2');
   OutTextXY(X+26,Y+204,'STL binaire : '+
    IntToStr(84+M^.TriangleCount*50)+' octets');
   OutTextXY(X+26,Y+224,'X / Y : '+Dec(A.X)+' / '+Dec(A.Y)+' mm');
   OutTextXY(X+26,Y+244,'Z de depart : 0 mm');
   OutTextXY(X+26,Y+269,'Un STL peut dupliquer ses sommets.');
   OutTextXY(X+26,Y+289,'Verifiez le resultat dans le trancheur.');
  End Else If View<>2 Then Bed
  Else If P<>Nil Then Begin
   For J:=0 To 253 Do For I:=0 To 339 Do Begin
    D:=P^[LongInt(J)*340+I];
    If D=255 Then Begin D:=White;
     If ((I Div 12+J Div 12) And 1)<>0 Then D:=LightGray;End;
    PutPixel(X+16+I,Y+68+J,D);
   End;
   FreeMem(P,LongInt(340)*254);
  End;
  For I:=0 To 4 Do Begin
   SetColor(Black);OutTextXY(X+373,Y+45+I*29,Labels[I]);
   Button(490,36+I*29,112,Texts[I],Field=I);
  End;
  Button(371,185,112,'200 cube',False);
  Button(490,185,112,'220/220/250',False);
  S:='Axe haut : Y';If C.Up=1 Then S:='Axe haut : Z';
  Button(371,215,112,S,C.Up=1);
  Button(490,215,112,'Ajuster',False);
  SetColor(Black);
  If M<>Nil Then Begin
   OutTextXY(X+371,Y+249,Copy(Layers[ActiveLayer].Name,1,24));
   OutTextXY(X+371,Y+268,'X : '+Dec(A.W)+' mm');
   OutTextXY(X+371,Y+286,'Y : '+Dec(A.D)+' mm');
   OutTextXY(X+371,Y+304,'Z : '+Dec(A.H)+' mm');
   S:='Aretes indexees : '+IntToStr(Defects);
   If Defects<0 Then S:='Controle indisponible';
   OutTextXY(X+371,Y+322,S);
   If A.Fits Then Begin SetColor(Green);S:='Entre dans le volume';End
   Else Begin SetColor(Red);S:='Depasse le volume utile';End;
   OutTextXY(X+371,Y+342,S);
  End Else OutTextXY(X+371,Y+268,'Aucun modele actif.');
  SetColor(Black);
  OutTextXY(X+16,Y+338,'Plateau : emprise centree et posee a Z = 0.');
  If PrintJob Then
   OutTextXY(X+16,Y+356,'Le trancheur genere les couches et le G-code.')
  Else OutTextXY(X+16,Y+356,'Tab : champ suivant. Vue 3D : glisser.');
  OutTextXY(X+16,Y+374,'Le STL est prepare en millimetres, axe Z haut.');
  Button(16,391,148,'Exporter STL',False);
  If PrintJob Then Begin
   Button(174,391,146,'Ouvrir le STL',LastSTL<>'');
   Button(371,391,112,'Bilan',Report);
   Button(490,391,112,'Fermer',False);
  End Else Begin
   Button(371,391,112,'Annuler',False);
   Button(490,391,112,'Conserver',False);
  End;
  S:=Message;
  If Not Valid Then S:='Dimensions, marge ou facteur invalides.';
  SetColor(Red);OutTextXY(X+16,Y+422,Copy(S,1,73));
  ShowMouseCursor;Dirty:=False;
 End;
 Procedure Fit;
 Var Factor:Double;
 Begin
  Parse;If Not Valid Or (M=Nil) Then Exit;
  Factor:=MeshMin((C.Width-2*C.Margin)/MeshMax(A.W,1E-30),
   (C.Depth-2*C.Margin)/MeshMax(A.D,1E-30));
  Factor:=MeshMin(Factor,C.Height/MeshMax(A.H,1E-30));
  C.Scale:=MeshMin(1000000,C.Scale*Factor*0.999);
  C.Scale:=Trunc(C.Scale*1000000)/1000000;
  Sync;
 End;
 Procedure ExportSTL;
 Var PreviousFormat:Integer;
 Begin
  Parse;If Not Valid Then Exit;
  If M=Nil Then Message:='Selectionnez un calque 3D pour exporter.'
  Else If Not A.Fits Then Message:='Le modele depasse le volume utile.'
  Else If PrintJob And (Degenerate>0) And
   Not YesNoDialog('Controle du modele','Faces sans aire. Continuer ?')
   Then Message:='Export annule.'
  Else Begin
   PreviousFormat:=FD_MeshExportFormat;FD_MeshExportFormat:=3;
   Choose:=FD_Save('Exporter le modele prepare',Name,Ext);
   FD_MeshExportFormat:=PreviousFormat;
   GetMouseStateLocal(MX,MY,MB);
   If Choose Then Begin
    If MeshExportExists(Name) Then
     Choose:=YesNoDialog('Confirmation','Remplacer le fichier STL ?');
    If Choose Then Begin
     If PreparePrintSTL(M,C,A,Output,Error) Then Begin
      If WriteMeshExport(Output,Name,2,True,True,Error) Then Begin
       LastSTL:=Name;
       If Error='' Then Error:='STL enregistre : '+Name;
       ShowDialog('Impression 3D',Error);
      End;
      ReleaseMesh(Output);
     End;
     Message:=Error;
    End;
   End;
  End;
  Dirty:=True;
 End;
Begin
 ResetToolTip;MenuActive:=False;M:=Layers[ActiveLayer].Mesh;
 If PrintJob And (M=Nil) Then Begin
  ShowDialog('Imprimer en 3D','Selectionnez un calque 3D.');Exit;
 End;
 C:=PrintProfile;
 If C.Width=0 Then Begin
  C.Width:=220;C.Depth:=220;C.Height:=250;C.Margin:=5;C.Scale:=1;C.Up:=0;
 End;
 DefaultMeshOptions(O);O.Mode:=0;Defects:=-1;
 If M<>Nil Then Begin
  O:=Layers[ActiveLayer].MeshOptions;Defects:=PrintEdgeDefects(M);
  If PrintJob Then O.FaceFilter:=0;
 End;
 PrintMeshReport(M,Surface,Degenerate);
 Report:=False;LastSTL:='';
 FillChar(A,SizeOf(A),0);Sync;
 X:=(ScreenWidth-620) Div 2;Y:=(ScreenHeight-440) Div 2;HostOpen(X,Y,620,440);
 View:=0;If PrintJob Then View:=2;
 Field:=0;Done:=False;Drag:=False;ReplaceText:=True;
 Message:='';Name:='impression.stl';GetMouseStateLocal(MX,MY,Prev);
 Repeat
  If Dirty Then Draw;
  GetMouseStateLocal(MX,MY,MB);
  If ((MB And 1)<>0) And ((Prev And 1)=0) Then Begin
   If Hit(16,36,355,59) Then Begin
    View:=Min(2,(MX-X-16) Div 117);Report:=False;
   End
   Else If Hit(490,36,602,175) Then Begin
    Field:=Min(4,(MY-Y-36) Div 29);ReplaceText:=True;
   End Else If Hit(371,185,483,208) Then Begin
    C.Width:=200;C.Depth:=200;C.Height:=200;Sync;
   End Else If Hit(490,185,602,208) Then Begin
    C.Width:=220;C.Depth:=220;C.Height:=250;Sync;
   End Else If Hit(371,215,483,238) Then C.Up:=1-C.Up
   Else If Hit(490,215,602,238) Then Fit
   Else If Hit(16,391,164,414) Then ExportSTL
   Else If PrintJob And Hit(174,391,320,414) Then Begin
    If LastSTL='' Then Message:='Exportez d''abord le STL.'
    Else If OpenPreparedSTL(LastSTL) Then Message:='Fichier ouvert.'
    Else Message:='Ouvrez le STL manuellement dans votre trancheur.';
   End Else If Hit(371,391,483,414) Then Begin
    If PrintJob Then Report:=Not Report Else Done:=True;
   End Else If Hit(490,391,602,414) Then Begin
    If PrintJob Then Done:=True
    Else Begin Parse;If Valid Then Begin PrintProfile:=C;Done:=True;End;End;
   End Else If Not Report And (View=2) And Hit(16,68,355,321) Then Begin
    Drag:=True;OldX:=MX;OldY:=MY;
   End;
   Dirty:=True;
  End;
  If (MB And 1)=0 Then Drag:=False;
  If Drag And ((MX<>OldX) Or (MY<>OldY)) Then Begin
   O.RY:=Max(-3600,Min(3600,O.RY+(MX-OldX)*5));
   O.RX:=Max(-3600,Min(3600,O.RX+(MY-OldY)*5));
   OldX:=MX;OldY:=MY;Dirty:=True;
  End;
  Prev:=MB;
  If Not Done And KeyPressed Then Begin
   K:=ReadKey;
   Case K Of
    #0:K:=ReadKey;
    #27:Done:=True;
    #13:If PrintJob Then ExportSTL Else Begin
     Parse;If Valid Then Begin PrintProfile:=C;Done:=True;End;
    End;
    #9:Begin Field:=(Field+1) Mod 5;ReplaceText:=True;End;
    #8:Begin Delete(Texts[Field],Length(Texts[Field]),1);
     ReplaceText:=False;End;
    '0'..'9','.',',':Begin
     If (Field=4) Or (K In ['0'..'9']) Then Begin
      If ReplaceText Then Texts[Field]:='';
      If K=',' Then K:='.';
      If Length(Texts[Field])<13 Then Texts[Field]:=Texts[Field]+K;
      ReplaceText:=False;
     End;
    End;
   End;
   Dirty:=True;
  End;
  Delay(10);
 Until Done;
 GetMouseStateLocal(MouseX,MouseY,MouseButtons);
 OldMouseButtons:=MouseButtons;Drawing:=False;HostClose;DrawFullUI;
End;


Procedure MeshExportDialog;
Var M:PMesh;View:TMeshOptions;Preview:PByteArr;F:File;
 X,Y,MX,MY,MB,Previous,Source,Format,Field,PW,PH,I,J,Code:Integer;
 OldX,OldY:Integer;Bytes:LongInt;Factor:Double;
 Transform,Center,SwapAxes,Reverse,Normals,Info,Dirty,Rebuild,
 PreviewDirty,Done,Drag,ReplaceText,Valid:Boolean;
 Name,ScaleText,Message,Error,S:String;K,E:Char;
 Function Hit(L,T,R,B:Integer):Boolean;
 Begin Hit:=(MX>=X+L) And (MX<=X+R) And (MY>=Y+T) And (MY<=Y+B);End;
 Function Decimal(V:Double):String;
 Var T:String;
 Begin
  If ((V<>0) And (Abs(V)<0.001)) Or (Abs(V)>=1E9) Then
   T:=MeshExportNumber(V) Else Str(V:0:3,T);
  Decimal:=T;
 End;
 Function Extension:String;
 Begin If Format=0 Then Extension:='.obj' Else Extension:='.stl';End;
 Procedure FixExtension;
 Var Ext:String;
 Begin
  Ext:=ExtractExt(Name);
  If Ext<>'' Then Delete(Name,Length(Name)-Length(Ext)+1,Length(Ext));
  Name:=Name+Extension;
 End;
 Procedure Changed(Geometry:Boolean);
 Begin Rebuild:=Rebuild Or Geometry;PreviewDirty:=True;Dirty:=True;
  Message:='';End;
 Procedure Button(L,T,BW:Integer;Const Caption:String);
 Begin
  HostButton(X+L,Y+T,X+L+BW,Y+T+23,Caption,False);
 End;
 Procedure Check(T:Integer;Value:Boolean;Const Caption:String);
 Begin
  HostCheck(X+320,Y+T,Caption,Value);
 End;
 Procedure Browse;
 Var Ext:String;OldFilter,OldSave:Integer;OldModel:Boolean;
 Begin
  OldFilter:=FD_FilterIdx;OldSave:=FD_SaveFilterIdx;
  OldModel:=FD_ModelMode;FD_ModelMode:=True;
  FD_MeshExportFormat:=Format+1;
  FD_Save('Destination du modele 3D',Name,Ext);
  FD_MeshExportFormat:=0;FD_ModelMode:=OldModel;
  FD_FilterIdx:=OldFilter;FD_SaveFilterIdx:=OldSave;Dirty:=True;
  GetMouseStateLocal(MX,MY,Previous);
 End;
 Procedure Draw;
 Var PX,PY,OX,OY,J:Integer;Color:Byte;
 Begin
  If Rebuild Then Begin
   ReleaseMesh(M);Valid:=MeshNumber(ScaleText,Factor) And
    (Factor>=0.000001) And (Factor<=1000000);
   If Valid Then Begin
    Valid:=PrepareMeshExport(Layers[Source].Mesh,
     Layers[Source].MeshOptions,Transform,Center,SwapAxes,Reverse,
     Factor,M,Error);If Not Valid Then Message:=Error;
   End Else Message:='Echelle entre 0.000001 et 1000000.';
   Rebuild:=False;
  End;
  If PreviewDirty Then Begin
   If Preview<>Nil Then FreeMem(Preview,LongInt(PW)*PH);Preview:=Nil;
   If M<>Nil Then Begin
    If Not RenderMesh(M,View,PW,PH,True,Preview) Then
     Message:='Apercu annule ou memoire insuffisante.';
    MeshExportStream(M,Format,Normals,False,False,F,Bytes);
   End Else Bytes:=0;
   PreviewDirty:=False;
  End;
  HideMouseCursor;FillRect(X,Y,X+620,Y+440,LightGray);
  DrawBevel(X,Y,X+620,Y+440,True);
  FillRect(X+3,Y+3,X+617,Y+26,Blue);SetColor(White);
  OutTextXY(X+12,Y+10,'Exporter un calque 3D - geometrie OBJ / STL');
  FillRect(X+20,Y+40,X+472,Y+64,White);
  If Field=0 Then SetColor(Blue) Else SetColor(DarkGray);
  Rectangle(X+20,Y+40,X+472,Y+64);SetColor(Black);S:=Name;
  If Length(S)>54 Then S:='...'+Copy(S,Length(S)-50,51);
  OutTextXY(X+26,Y+48,S);Button(490,40,110,'Parcourir');
  For PY:=0 To 195 Do For PX:=0 To 279 Do Begin
   Color:=White;If ((PX Div 10+PY Div 10) And 1)=0 Then Color:=LightGray;
   OX:=PX-(280-PW) Div 2;OY:=PY-(196-PH) Div 2;
   If (Preview<>Nil) And (OX>=0) And (OY>=0) And (OX<PW) And
    (OY<PH) Then If Preview^[LongInt(OY)*PW+OX]<>255 Then
     Color:=Preview^[LongInt(OY)*PW+OX];
   PutPixel(X+20+PX,Y+82+PY,Color);
  End;
  SetColor(Black);Rectangle(X+19,Y+81,X+300,Y+278);
  If Info And (M<>Nil) Then Begin
   FillRect(X+21,Y+83,X+299,Y+276,White);SetColor(Black);
   OutTextXY(X+28,Y+94,'Coordonnees de sortie');
   OutTextXY(X+28,Y+116,'Largeur X : '+
    Decimal(M^.Maximum.X-M^.Minimum.X));
   OutTextXY(X+28,Y+138,'Hauteur Y : '+
    Decimal(M^.Maximum.Y-M^.Minimum.Y));
   OutTextXY(X+28,Y+160,'Profondeur Z : '+
    Decimal(M^.Maximum.Z-M^.Minimum.Z));
   OutTextXY(X+28,Y+186,'Memoire geometrie : '+
    IntToStr(SizeOf(TMeshVertices)+SizeOf(TMeshTriangles))+' o');
   OutTextXY(X+28,Y+208,'Faces triangulees uniquement');
   OutTextXY(X+28,Y+230,'Normales par face, recalculees');
   OutTextXY(X+28,Y+252,'Camera d''apercu non exportee');
  End;
  Button(320,82,280,'Calque : '+Copy(Layers[Source].Name,1,22));
  For J:=0 To 2 Do Begin
   SetColor(Black);Circle(X+326,Y+126+J*22,6);
   If J=Format Then Begin SetFillStyle(SolidFill,Black);
    FillEllipse(X+326,Y+126+J*22,3,3);End;
   Case J Of 0:S:='OBJ Wavefront';1:S:='STL ASCII';2:S:='STL binaire';End;
   OutTextXY(X+340,Y+123+J*22,S);
  End;
  Check(200,Transform,'Appliquer transformations');
  Check(222,Center,'Centrer la geometrie');
  Check(244,SwapAxes,'Echanger les axes Y / Z');
  Check(266,Reverse,'Inverser les faces');
  Check(288,Normals,'Normales OBJ (STL : oui)');
  SetColor(Black);
  If M<>Nil Then Begin
   OutTextXY(X+20,Y+291,IntToStr(M^.VertexCount)+' sommets / '+
    IntToStr(M^.TriangleCount)+' triangles');
   OutTextXY(X+20,Y+309,'Taille exacte : '+IntToStr(Bytes)+' o');
  End Else OutTextXY(X+20,Y+291,'Parametres invalides');
  OutTextXY(X+20,Y+331,'Echelle des coordonnees :');
  FillRect(X+20,Y+348,X+160,Y+371,White);
  If Field=1 Then SetColor(Blue) Else SetColor(DarkGray);
  Rectangle(X+20,Y+348,X+160,Y+371);SetColor(Black);
  OutTextXY(X+26,Y+356,ScaleText);Button(170,348,130,'x1 / x0.001');
  S:='Orthographique';If View.Perspective Then S:='Perspective';
  Button(320,318,140,S);Button(468,318,132,'Solide / fil');
  Button(20,379,130,'Informations');Button(170,379,130,'Vue initiale');
  Button(320,379,132,'Annuler');Button(468,379,132,'Exporter');
  OutTextXY(X+20,Y+409,
   'Geometrie seule : sans textures/couleurs. Glisser : vue 3D.');
  If Message<>'' Then Begin SetColor(Red);
   OutTextXY(X+20,Y+425,Copy(Message,1,73));End;
  ShowMouseCursor;Dirty:=False;
 End;
 Procedure Apply;
 Begin
  If Rebuild Then Draw;
  If Not Valid Or (M=Nil) Then Exit;
  If Name='' Then Begin Message:='Choisissez le fichier destination.';
   Dirty:=True;Exit;End;
  FixExtension;
  If MeshExportExists(Name) Then
   If Not YesNoDialog('Export 3D','Remplacer le fichier existant ?') Then
    Begin Dirty:=True;Exit;End;
  If WriteMeshExport(M,Name,Format,Normals,True,Error) Then Begin
   If Error<>'' Then ShowDialog('Export 3D',Error)
   Else ShowDialog('Export 3D','Modele 3D exporte avec succes.');
   Done:=True;
  End Else Begin Message:=Error;Dirty:=True;End;
 End;
Begin
 ResetToolTip;MenuActive:=False;Source:=ActiveLayer;
 If Layers[Source].Mesh=Nil Then Begin
  Source:=-1;For I:=0 To LayerCount-1 Do
   If (Source<0) And (Layers[I].Mesh<>Nil) Then Source:=I;
 End;
 If Source<0 Then Begin
  ShowDialog('Export 3D','Aucun calque ne contient de geometrie 3D.');Exit;
 End;
 M:=Nil;Preview:=Nil;Format:=0;Bytes:=0;DefaultMeshOptions(View);
 Transform:=False;Center:=False;SwapAxes:=False;Reverse:=False;
 Normals:=True;Info:=False;ScaleText:='1';Factor:=1;
 Name:=Layers[Source].Mesh^.Source;
 If (Name='') Or (ExtractExt(Name)='') Then Name:='modele';
 S:=ExtractExt(Name);
 If S<>'' Then Delete(Name,Length(Name)-Length(S)+1,Length(S));
 Name:=Name+'-export.obj';Message:='';Field:=0;ReplaceText:=True;
 X:=(ScreenWidth-620) Div 2;Y:=(ScreenHeight-440) Div 2;HostOpen(X,Y,620,440);
 If LongInt(ImgW)*196>LongInt(ImgH)*280 Then Begin
  PW:=280;PH:=Max(1,Round(ImgH*280.0/ImgW));
 End Else Begin PH:=196;PW:=Max(1,Round(ImgW*196.0/ImgH));End;
 Dirty:=True;Rebuild:=True;PreviewDirty:=True;Done:=False;Drag:=False;
 GetMouseStateLocal(MX,MY,Previous);
 Repeat
  If Dirty Then Draw;GetMouseStateLocal(MX,MY,MB);
  If ((MB And 1)<>0) And ((Previous And 1)=0) Then Begin
   If Hit(490,40,600,64) Then Browse
   Else If Hit(20,40,472,64) Or Hit(20,348,160,371) Then Begin
    Field:=0;If MY>Y+300 Then Field:=1;ReplaceText:=True;Dirty:=True;
   End Else If Hit(320,82,600,105) Then Begin
    Repeat Source:=(Source+1) Mod LayerCount;
    Until Layers[Source].Mesh<>Nil;Changed(True);
   End Else If Hit(320,118,600,180) Then Begin
    Format:=Min(2,(MY-Y-118) Div 22);FixExtension;Changed(False);
   End Else If Hit(320,200,600,212) Then Begin
    Transform:=Not Transform;Changed(True);
   End Else If Hit(320,222,600,234) Then Begin
    Center:=Not Center;Changed(True);
   End Else If Hit(320,244,600,256) Then Begin
    SwapAxes:=Not SwapAxes;Changed(True);
   End Else If Hit(320,266,600,278) Then Begin
    Reverse:=Not Reverse;Changed(True);
   End Else If Hit(320,288,600,300) Then Begin
    Normals:=Not Normals;Changed(False);
   End Else If Hit(320,318,460,341) Then Begin
    View.Perspective:=Not View.Perspective;Changed(False);
   End Else If Hit(468,318,600,341) Then Begin
    View.Mode:=(View.Mode+1) Mod 3;Changed(False);
   End Else If Hit(170,348,300,371) Then Begin
    If ScaleText='1' Then ScaleText:='0.001' Else ScaleText:='1';
    Changed(True);
   End Else If Hit(20,379,150,402) Then Begin Info:=Not Info;Dirty:=True;
   End Else If Hit(170,379,300,402) Then Begin
    DefaultMeshOptions(View);Changed(False);
   End Else If Hit(320,379,452,402) Then Done:=True
   Else If Hit(468,379,600,402) Then Apply
   Else If Hit(20,82,300,278) And Not Info Then Begin
    Drag:=True;OldX:=MX;OldY:=MY;
   End;
  End;
  If Drag And ((MB And 1)<>0) And
   ((MX<>OldX) Or (MY<>OldY)) Then Begin
   View.RY:=Max(-3600,Min(3600,View.RY+(MX-OldX)*5));
   View.RX:=Max(-3600,Min(3600,View.RX+(MY-OldY)*5));
   OldX:=MX;OldY:=MY;Changed(False);
  End;
  If (MB And 1)=0 Then Drag:=False;Previous:=MB;
  If KeyPressed Then Begin
   K:=ReadKey;
   If K=#0 Then E:=ReadKey Else Case K Of
    #27:Done:=True;#15:Browse;#13:Apply;
    #9:Begin Field:=1-Field;ReplaceText:=True;Dirty:=True;End;
    #1:ReplaceText:=True;
    #8:Begin
     If Field=0 Then Begin
      If ReplaceText Then Name:='' Else Delete(Name,Length(Name),1);
     End Else Begin
      If ReplaceText Then ScaleText:=''
      Else Delete(ScaleText,Length(ScaleText),1);Changed(True);
     End;
     ReplaceText:=False;Dirty:=True;
    End;
    Else If K>=' ' Then Begin
     If Field=0 Then Begin
      If ReplaceText Then Name:='';If Length(Name)<230 Then Name:=Name+K;
     End Else If K In ['0'..'9','e','E','+','-','.',','] Then Begin
      If ReplaceText Then ScaleText:='';If K=',' Then K:='.';
      If Length(ScaleText)<16 Then ScaleText:=ScaleText+K;Changed(True);
     End;
     ReplaceText:=False;Dirty:=True;
    End;
   End;
  End;
  Delay(10);
 Until Done;
 If Preview<>Nil Then FreeMem(Preview,LongInt(PW)*PH);ReleaseMesh(M);
 GetMouseStateLocal(MouseX,MouseY,MouseButtons);
 OldMouseButtons:=MouseButtons;Drawing:=False;HostClose;DrawFullUI;
End;

Procedure PanoramaDialog;
Var O,Original:TPanoramaOptions;Preview:PByteArr;Texts:Array[0..3] Of String;
 X,Y,MX,MY,MB,Previous,Field,PW,PH,I,Code,OldX,OldY:Integer;
 Dirty,PreviewDirty,Done,Drag,Dial,ReplaceText,Valid,Info,Before,
 Guides:Boolean;Message,S,T:String;K,E:Char;V:Double;A:Double;
 Function Hit(L,T,R,B:Integer):Boolean;
 Begin Hit:=(MX>=X+L) And (MX<=X+R) And (MY>=Y+T) And (MY<=Y+B);End;
 Function Decimal(V:Double):String;
 Var S:String;
 Begin Str(V:0:1,S);Decimal:=S;End;
 Procedure Sync;
 Begin
  Texts[0]:=Decimal(O.Yaw/10);Texts[1]:=Decimal(O.Pitch/10);
  Texts[2]:=Decimal(O.Roll/10);Texts[3]:=Decimal(O.FOV/10);
 End;
 Procedure Changed;
 Begin Dirty:=True;PreviewDirty:=True;Message:='';Valid:=True;End;
 Procedure Button(L,T,BW:Integer;Const Caption:String);
 Begin
  HostButton(X+L,Y+T,X+L+BW,Y+T+23,Caption,False);
 End;
 Procedure Check(T:Integer;Value:Boolean;Const Caption:String);
 Begin
  HostCheck(X+320,Y+T,Caption,Value);
 End;
 Procedure ChangeField;
 Var I,J:Integer;
 Begin
  Valid:=True;
  For J:=0 To 3 Do Begin
   T:=Texts[J];For I:=1 To Length(T) Do If T[I]=',' Then T[I]:='.';
   Val(T,V,Code);
   If Code<>0 Then Valid:=False Else Begin
    If J=1 Then Begin If (V<-90) Or (V>90) Then Valid:=False;End
    Else If J=3 Then Begin
     If (V<10) Or (V>330) Or ((O.Mode=0) And (V>150)) Then Valid:=False;
    End Else If (V<-180) Or (V>180) Then Valid:=False;
   End;
  End;
  Dirty:=True;
  If Not Valid Then Begin
   Message:='Angles invalides. Vue : 10-150 deg, planete : 10-330 deg.';
   Exit;
  End;
  For J:=0 To 3 Do Begin
   T:=Texts[J];For I:=1 To Length(T) Do If T[I]=',' Then T[I]:='.';
   Val(T,V,Code);
   Case J Of 0:O.Yaw:=Round(V*10);1:O.Pitch:=Round(V*10);
    2:O.Roll:=Round(V*10);3:O.FOV:=Round(V*10);End;
  End;
  Changed;
 End;
 Procedure Draw;
 Var PX,PY,OX,OY,J,N:Integer;Color:Byte;Size,UndoSize:LongInt;
 Begin
  If PreviewDirty And Valid Then Begin
   If Preview<>Nil Then FreeMem(Preview,LongInt(PW)*PH);Preview:=Nil;
   Original:=O;
   If Before Then Begin Original.Mode:=1;Original.Yaw:=0;
    Original.Pitch:=0;Original.Roll:=0;End;
   If Not BuildPanorama(Original,PW,PH,True,Preview) Then
    Message:='Apercu annule ou memoire insuffisante.';
   PreviewDirty:=False;
  End;
  HideMouseCursor;FillRect(X,Y,X+620,Y+440,LightGray);
  DrawBevel(X,Y,X+620,Y+440,True);
  FillRect(X+3,Y+3,X+617,Y+26,Blue);SetColor(White);
  OutTextXY(X+12,Y+10,'Panorama spherique - explorer et reprojeter');
  S:='Source : calque actif';If O.CompositeSource Then
   S:='Source : calques visibles';Button(20,40,280,S);
  S:='Voir avant';If Before Then S:='Voir apres';Button(320,40,132,S);
  Button(468,40,132,'Informations');
  For PY:=0 To 195 Do For PX:=0 To 279 Do Begin
   Color:=White;If ((PX Div 10+PY Div 10) And 1)=0 Then Color:=LightGray;
   OX:=PX-(280-PW) Div 2;OY:=PY-(196-PH) Div 2;
   If (Preview<>Nil) And (OX>=0) And (OY>=0) And (OX<PW) And
    (OY<PH) Then If Preview^[LongInt(OY)*PW+OX]<>255 Then
     Color:=Preview^[LongInt(OY)*PW+OX];
   PutPixel(X+20+PX,Y+82+PY,Color);
  End;
  SetColor(Black);Rectangle(X+19,Y+81,X+300,Y+278);
  If Guides And Not Info Then Begin
   SetColor(Yellow);Line(X+155,Y+180,X+165,Y+180);
   Line(X+160,Y+175,X+160,Y+185);
   SetLineStyle(DottedLn,0,NormWidth);
   Line(X+113,Y+83,X+113,Y+276);Line(X+206,Y+83,X+206,Y+276);
   Line(X+21,Y+147,X+298,Y+147);Line(X+21,Y+212,X+298,Y+212);
   SetLineStyle(SolidLn,0,NormWidth);
  End;
  Size:=LongInt(ImgW)*ImgH;N:=0;
  For J:=0 To MAX_LAYERS-1 Do If Layers[J].Pixels<>Nil Then Inc(N);
  UndoSize:=Size*N+SizeOf(TRotationUndo);
  If Info Then Begin
   FillRect(X+21,Y+83,X+299,Y+276,White);SetColor(Black);
   OutTextXY(X+28,Y+94,'Source equirectangulaire');
   OutTextXY(X+28,Y+116,'Couverture : 360 x 180 deg');
   OutTextXY(X+28,Y+138,'Image : '+IntToStr(ImgW)+' x '+IntToStr(ImgH));
   OutTextXY(X+28,Y+160,'Sortie indexee : '+IntToStr(Size)+' o');
   OutTextXY(X+28,Y+182,'Copie annulation : '+IntToStr(UndoSize)+' o');
   OutTextXY(X+28,Y+204,'Allocation : '+IntToStr(UndoSize+Size)+' o');
   S:='Horizontal : raccord 360 deg';
   If Not O.Wrap Then S:='Horizontal : bords limites';
   OutTextXY(X+28,Y+226,S);
   OutTextXY(X+28,Y+248,'Vertical : poles limites');
  End;
  For J:=0 To 3 Do Begin
   Case J Of 0:S:='Longitude';1:S:='Latitude';2:S:='Roulis';3:S:='Champ H';End;
   SetColor(Black);OutTextXY(X+320,Y+90+J*33,S+' deg');
   FillRect(X+440,Y+82+J*33,X+600,Y+105+J*33,White);
   If Field=J Then SetColor(Blue) Else SetColor(DarkGray);
   Rectangle(X+440,Y+82+J*33,X+600,Y+105+J*33);SetColor(Black);
   S:=Texts[J];If (O.Mode=1) And (J=3) Then S:='360 (fixe)';
   OutTextXY(X+448,Y+90+J*33,S);
  End;
  Check(225,O.Wrap,'Raccord 360 deg');Check(247,O.Dither,'Tramage VGA');
  Check(269,Guides,'Guides apercu');
  SetColor(Black);Circle(X+558,Y+255,28);
  OutTextXY(X+554,Y+216,'N');OutTextXY(X+554,Y+289,'S');
  OutTextXY(X+594,Y+251,'E');OutTextXY(X+514,Y+251,'O');
  A:=O.Yaw*3.141592653589793/1800;
  Line(X+558,Y+255,X+558+Round(Sin(A)*24),Y+255-Round(Cos(A)*24));
  Case O.Mode Of 0:S:='Vue perspective';1:S:='Sphere 360 x 180';
   2:S:='Petite planete';End;
  Button(20,287,280,'Projection : '+S);
  Case O.Method Of 0:S:='Au plus proche';1:S:='Bilineaire';2:S:='Bicubique';End;
  Button(20,318,280,'Filtre : '+S);
  S:='Remplacer calque actif';If O.NewLayer Then S:='Nouveau calque';
  Button(320,318,280,S);
  Button(20,349,88,'Face');Button(116,349,88,'Droite');
  Button(212,349,88,'Arriere');Button(320,349,88,'Zenith');
  Button(416,349,88,'Nadir');Button(512,349,88,'Reset');
  Button(20,379,88,'Zoom +');Button(116,379,88,'Zoom -');
  Button(212,379,88,'Aide');Button(320,379,132,'Annuler');
  Button(468,379,132,'Appliquer');
  SetColor(Black);
  If ImgW=LongInt(ImgH)*2 Then S:='Source 2:1. Glisser : orientation.'
  Else S:='Source non 2:1 : elle est interpretee sur 360 x 180 deg.';
  OutTextXY(X+20,Y+409,S);
  If Message<>'' Then Begin SetColor(Red);
   OutTextXY(X+20,Y+425,Copy(Message,1,73));End;
  ShowMouseCursor;Dirty:=False;
 End;
 Procedure Apply;
 Begin
  ChangeField;If Not Valid Then Exit;
  If O.NewLayer And (LayerCount>=MAX_LAYERS) Then Begin
   Message:='Huit calques maximum : choisissez Remplacer calque actif.';
   Dirty:=True;Exit;
  End;
  If ApplyPanorama(O) Then Done:=True
  Else Begin Message:='Operation annulee ou memoire insuffisante.';
   Dirty:=True;End;
 End;
 Procedure Zoom(Delta:Integer);
 Begin
  If O.Mode=1 Then Begin
   Message:='La projection spherique couvre toujours 360 x 180 deg.';
   Dirty:=True;Exit;
  End;
  O.FOV:=Max(100,Min(3300,O.FOV+Delta));
  If O.Mode=0 Then O.FOV:=Min(1500,O.FOV);Sync;Changed;
 End;
Begin
 ResetToolTip;MenuActive:=False;DefaultPanoramaOptions(O);Sync;
 X:=(ScreenWidth-620) Div 2;Y:=(ScreenHeight-440) Div 2;HostOpen(X,Y,620,440);
 If LongInt(ImgW)*196>LongInt(ImgH)*280 Then Begin
  PW:=280;PH:=Max(1,Round(ImgH*280.0/ImgW));
 End Else Begin PH:=196;PW:=Max(1,Round(ImgW*196.0/ImgH));End;
 Preview:=Nil;Field:=0;ReplaceText:=True;Info:=False;Before:=False;
 Guides:=False;Done:=False;Dirty:=True;PreviewDirty:=True;Valid:=True;
 Drag:=False;Dial:=False;Message:='';
 GetMouseStateLocal(MX,MY,Previous);
 Repeat
  If Dirty Then Draw;GetMouseStateLocal(MX,MY,MB);
  If ((MB And 1)<>0) And ((Previous And 1)=0) Then Begin
   If Hit(20,40,300,63) Then Begin
    O.CompositeSource:=Not O.CompositeSource;Changed;
   End Else If Hit(320,40,452,63) Then Begin Before:=Not Before;Changed;
   End Else If Hit(468,40,600,63) Then Begin Info:=Not Info;Dirty:=True;
   End Else If Hit(440,82,600,204) Then Begin
    Field:=Min(3,(MY-Y-82) Div 33);
    If (O.Mode=1) And (Field=3) Then Field:=0;
    ReplaceText:=True;Dirty:=True;
   End Else If Hit(320,225,505,237) Then Begin O.Wrap:=Not O.Wrap;Changed;
   End Else If Hit(320,247,505,259) Then Begin O.Dither:=Not O.Dither;Changed;
   End Else If Hit(320,269,505,281) Then Begin
    Guides:=Not Guides;Dirty:=True;
   End Else If Hit(525,223,590,286) Then Dial:=True
   Else If Hit(20,287,300,310) Then Begin
    O.Mode:=(O.Mode+1) Mod 3;
    If O.Mode=0 Then O.FOV:=900;
    If O.Mode=2 Then Begin O.Pitch:=-900;O.FOV:=2500;End;
    If (O.Mode=1) And (Field=3) Then Field:=0;
    Sync;Changed;
   End Else If Hit(20,318,300,341) Then Begin
    O.Method:=(O.Method+1) Mod 3;Changed;
   End Else If Hit(320,318,600,341) Then Begin
    O.NewLayer:=Not O.NewLayer;Dirty:=True;
   End Else If Hit(20,349,600,372) Then Begin
    If MX<X+110 Then Begin O.Yaw:=0;O.Pitch:=0;O.Roll:=0;End
    Else If MX<X+206 Then Begin O.Yaw:=900;O.Pitch:=0;O.Roll:=0;End
    Else If MX<X+310 Then Begin O.Yaw:=1800;O.Pitch:=0;O.Roll:=0;End
    Else If MX<X+410 Then O.Pitch:=900
    Else If MX<X+506 Then O.Pitch:=-900
    Else DefaultPanoramaOptions(O);Sync;Changed;
   End Else If Hit(20,379,108,402) Then Zoom(-100)
   Else If Hit(116,379,204,402) Then Zoom(100)
   Else If Hit(212,379,300,402) Then Begin
    ShowDialog('Panorama spherique',
     'Ouvrir une image 360x180. Glisser : vue. Fleches : 1 deg.');
    Dirty:=True;GetMouseStateLocal(MX,MY,Previous);
   End Else If Hit(320,379,452,402) Then Done:=True
   Else If Hit(468,379,600,402) Then Apply
   Else If Hit(20,82,300,278) And Not Info Then Begin
    Drag:=True;OldX:=MX;OldY:=MY;Before:=False;
   End;
  End;
  If Drag And ((MB And 1)<>0) And
   ((MX<>OldX) Or (MY<>OldY)) Then Begin
   O.Yaw:=O.Yaw-(MX-OldX)*5;
   While O.Yaw>1800 Do Dec(O.Yaw,3600);
   While O.Yaw<-1800 Do Inc(O.Yaw,3600);
   O.Pitch:=Max(-900,Min(900,O.Pitch+(MY-OldY)*5));
   OldX:=MX;OldY:=MY;Sync;Changed;
  End;
  If Dial And ((MB And 1)<>0) Then Begin
   I:=Round(PanoramaAtan2(MX-X-558,Y+255-MY)*1800/3.141592653589793);
   If I<>O.Yaw Then Begin O.Yaw:=I;Sync;Changed;End;
  End;
  If (MB And 1)=0 Then Begin Drag:=False;Dial:=False;End;Previous:=MB;
  If KeyPressed Then Begin
   K:=ReadKey;
   If K=#0 Then Begin
    E:=ReadKey;
    If E=#75 Then O.Yaw:=Max(-1800,O.Yaw-10);
    If E=#77 Then O.Yaw:=Min(1800,O.Yaw+10);
    If E=#72 Then O.Pitch:=Min(900,O.Pitch+10);
    If E=#80 Then O.Pitch:=Max(-900,O.Pitch-10);Sync;Changed;
   End Else Case K Of
    #27:Done:=True;#13:Apply;
    #9:Begin Field:=(Field+1) Mod 4;
     If (O.Mode=1) And (Field=3) Then Field:=0;
     ReplaceText:=True;Dirty:=True;End;
    #1:ReplaceText:=True;
    #8:Begin
     If ReplaceText Then Texts[Field]:=''
     Else Delete(Texts[Field],Length(Texts[Field]),1);
     ReplaceText:=False;ChangeField;
    End;
    Else If K In ['0'..'9','-','+','.',','] Then Begin
     If ReplaceText Then Texts[Field]:='';
     If Length(Texts[Field])<8 Then Texts[Field]:=Texts[Field]+K;
     ReplaceText:=False;ChangeField;
    End;
   End;
  End;
  Delay(10);
 Until Done;
 If Preview<>Nil Then FreeMem(Preview,LongInt(PW)*PH);
 GetMouseStateLocal(MouseX,MouseY,MouseButtons);
 OldMouseButtons:=MouseButtons;Drawing:=False;HostClose;DrawFullUI;
End;

Function SketchTempName(Var Name:String):Boolean;
Var I:Integer;H,M,S,C:Word;Base:String;
Begin
 SketchTempName:=False;Base:=GetEnv('TEMP');If Base='' Then Base:='.';
 If Base[Length(Base)]<>'\' Then Base:=Base+'\';
 GetTime(H,M,S,C);Base:=Base+'psp-sketch-'+IntToStr(H)+IntToStr(M)+
  IntToStr(S)+IntToStr(C)+'-';
 For I:=0 To 999 Do Begin
  Name:=Base+IntToStr(I)+'.obj';
  If (Length(Name)<=230) And Not MeshExportExists(Name) Then Begin
   SketchTempName:=True;Exit;
  End;
 End;
End;
Procedure RemoveSketchTemp(Const Name:String);
Var F:File;Code:Integer;
Begin
 If Name='' Then Exit;Assign(F,Name);{$I-}Erase(F);{$I+}Code:=IOResult;
End;
Function SketchOpenPage(Const UID:String;Page:Integer):Boolean;
Var URL:String;
Begin
 SketchOpenPage:=False;
 If Page=0 Then URL:='https://sketchfab.com/settings/password'
 Else If Page=1 Then URL:='https://sketchfab.com/models'
 Else Begin
  If Not SketchUIDValid(UID) Then Exit;
  URL:='https://sketchfab.com/3d-models/'+UID;
 End;
 {$IFDEF SKETCH_NATIVE}
 URL:=URL+#0;
 SketchOpenPage:=SFOpenURL(Nil,'open',@URL[1],Nil,Nil,1)>32;
 {$ENDIF}
End;

Procedure SketchfabDialog;
Var D:TSketchMetadata;M:PMesh;O:TMeshOptions;
 Prefix,Suffix:TSketchBuffer;Response:TSketchResponse;F:File;
 Preview:PByteArr;Token,UID,Status,Message,Error,Name,Boundary,S,T:String;
 X,Y,MX,MY,MB,Previous,Source,Tab,Field,PW,PH,I,J,OldX,OldY:Integer;
 Code:LongWord;Bytes,LastPoll:LongInt;
 Dirty,Rebuild,PreviewDirty,Done,Drag,ReplaceText,Info,Transform,
 Center,SwapAxes,Uncertain,ShowToken:Boolean;
 K,E:Char;
 Function Hit(L,T,R,B:Integer):Boolean;
 Begin Hit:=(MX>=X+L) And (MX<=X+R) And (MY>=Y+T) And (MY<=Y+B);End;
 Procedure Changed(Geometry:Boolean);
 Begin Rebuild:=Rebuild Or Geometry;PreviewDirty:=True;Dirty:=True;End;
 Procedure Button(L,T,BW:Integer;Const Caption:String);
 Begin
  HostButton(X+L,Y+T,X+L+BW,Y+T+23,Caption,False);
 End;
 Procedure Check(L,T:Integer;Value:Boolean;Const Caption:String);
 Begin
  HostCheck(X+L,Y+T,Caption,Value);
 End;
 Function FieldText(N:Integer):String;
 Begin
  Case N Of 0:FieldText:=D.Title;1:FieldText:=D.Tags;
   2..5:FieldText:=D.Description[N-2];6:FieldText:=Token;
   7:FieldText:=D.Password;Else FieldText:='';End;
 End;
 Procedure SetField(N:Integer;Const T:String);
 Begin
  Case N Of 0:D.Title:=Copy(T,1,48);1:D.Tags:=T;
   2..5:D.Description[N-2]:=T;6:Token:=Copy(T,1,128);
   7:D.Password:=Copy(T,1,64);End;
 End;
 Procedure Edit(N,L,T,BW:Integer;Masked:Boolean);
 Var Text:String;J,Limit:Integer;
 Begin
  Text:=FieldText(N);
  If Masked Then For J:=1 To Length(Text) Do Text[J]:='*';
  Limit:=(BW-12) Div 8;
  If Length(Text)>Limit Then Text:=Copy(Text,Length(Text)-Limit+1,Limit);
  FillRect(X+L,Y+T,X+L+BW,Y+T+21,White);
  If Field=N Then SetColor(Blue) Else SetColor(DarkGray);
  Rectangle(X+L,Y+T,X+L+BW,Y+T+21);SetColor(Black);
  OutTextXY(X+L+6,Y+T+7,Text);
 End;
 Procedure Draw;
 Var PX,PY,OX,OY,J:Integer;Color:Byte;
 Begin
  If Rebuild Then Begin
   ReleaseMesh(M);
   If Not PrepareMeshExport(Layers[Source].Mesh,Layers[Source].MeshOptions,
    Transform,Center,SwapAxes,False,1,M,Error) Then Message:=Error;
   Rebuild:=False;
  End;
  If PreviewDirty Then Begin
   If Preview<>Nil Then FreeMem(Preview,LongInt(PW)*PH);Preview:=Nil;
   If M<>Nil Then Begin
    If Not RenderMesh(M,O,PW,PH,True,Preview) Then
     Message:='Apercu annule ou memoire insuffisante.';
    MeshExportStream(M,0,True,False,False,F,Bytes);
   End;
   PreviewDirty:=False;
  End;
  HideMouseCursor;FillRect(X,Y,X+620,Y+440,LightGray);
  DrawBevel(X,Y,X+620,Y+440,True);
  FillRect(X+3,Y+3,X+617,Y+26,Blue);SetColor(White);
  OutTextXY(X+12,Y+10,'Partager sur Sketchfab - modele et publication');
  Button(20,40,180,'1. Modele');Button(210,40,180,'2. Publication');
  Button(400,40,200,'3. Connexion / suivi');
  SetColor(Blue);Line(X+20+Tab*190,Y+65,X+195+Tab*190,Y+65);
  For PY:=0 To 195 Do For PX:=0 To 279 Do Begin
   Color:=White;If ((PX Div 10+PY Div 10) And 1)=0 Then Color:=LightGray;
   OX:=PX-(280-PW) Div 2;OY:=PY-(196-PH) Div 2;
   If (Preview<>Nil) And (OX>=0) And (OY>=0) And (OX<PW) And
    (OY<PH) Then If Preview^[LongInt(OY)*PW+OX]<>255 Then
     Color:=Preview^[LongInt(OY)*PW+OX];
   PutPixel(X+20+PX,Y+82+PY,Color);
  End;
  SetColor(Black);Rectangle(X+19,Y+81,X+300,Y+278);
  If Info And (M<>Nil) Then Begin
   FillRect(X+21,Y+83,X+299,Y+276,White);SetColor(Black);
   OutTextXY(X+28,Y+98,'Geometrie OBJ triangulee');
   OutTextXY(X+28,Y+126,IntToStr(M^.VertexCount)+' sommets');
   OutTextXY(X+28,Y+150,IntToStr(M^.TriangleCount)+' triangles');
   OutTextXY(X+28,Y+174,'Poids OBJ : '+IntToStr(Bytes)+' o');
   OutTextXY(X+28,Y+198,'Normales par face exportees');
   OutTextXY(X+28,Y+222,'Sans textures ni couleurs');
   OutTextXY(X+28,Y+246,'Camera locale non envoyee');
  End;
  SetColor(Black);
  If M<>Nil Then OutTextXY(X+20,Y+292,IntToStr(M^.TriangleCount)+
   ' triangles / '+IntToStr(Bytes)+' octets');
  Button(20,312,132,'Informations');Button(168,312,132,'Vue initiale');
  S:='Orthographique';If O.Perspective Then S:='Perspective';
  Button(20,343,132,S);Button(168,343,132,'Solide / fil');
  If Tab=0 Then Begin
   Button(320,82,280,'Calque : '+Layers[Source].Name);
   Check(320,125,Transform,'Appliquer transformations');
   Check(320,150,Center,'Centrer le modele');
   Check(320,175,SwapAxes,'Echanger Y / Z');
   SetColor(Black);OutTextXY(X+320,Y+210,'Format : OBJ + normales');
   OutTextXY(X+320,Y+234,'Geometrie seule. Pas de textures.');
   OutTextXY(X+320,Y+258,'Glisser l''apercu pour tourner.');
   OutTextXY(X+320,Y+282,'La vue locale n''est pas publiee.');
   OutTextXY(X+320,Y+316,'Destination : api.sketchfab.com');
   OutTextXY(X+320,Y+340,'TLS et proxy du systeme Windows');
  End Else If Tab=1 Then Begin
   OutTextXY(X+320,Y+82,'Titre (48)');Edit(0,320,98,280,False);
   OutTextXY(X+320,Y+126,'Tags (espaces)');Edit(1,320,142,280,False);
   OutTextXY(X+320,Y+170,'Description (4 lignes, 1023 max)');
   For J:=0 To 3 Do Edit(2+J,320,188+J*25,280,False);
   Check(320,300,D.PrivateModel,'Prive (offre compatible)');
   Check(320,323,D.Published,'Publier apres traitement');
   Check(320,346,D.AgeRestricted,'Contenu reserve aux adultes');
  End Else Begin
   OutTextXY(X+320,Y+82,'Cle API (non enregistree)');
   Edit(6,320,98,280,Not ShowToken);
   Check(320,132,ShowToken,'Afficher la cle');
   Button(320,157,132,'Obtenir cle');Button(468,157,132,'Tester compte');
   SetColor(Black);OutTextXY(X+320,Y+197,'Mot de passe modele prive');
   Edit(7,320,214,280,True);
   OutTextXY(X+320,Y+251,'Etat : '+Copy(Status,1,25));
   OutTextXY(X+320,Y+274,'UID : '+Copy(UID,1,16));
   OutTextXY(X+368,Y+288,Copy(UID,17,16));
   Button(320,300,132,'Verifier etat');Button(468,300,132,'Voir modele');
   Button(320,335,280,'Ouvrir Sketchfab / mes modeles');
  End;
  Button(20,385,180,'Aide');S:='Annuler';If UID<>'' Then S:='Fermer';
  Button(320,385,132,S);S:='Envoyer';If UID<>'' Then S:='Envoye';
  Button(468,385,132,S);SetColor(Black);
  S:='Brouillon';If D.Published Then S:='Publication demandee';
  If D.PrivateModel Then S:=S+' / prive' Else S:=S+' / non prive';
  OutTextXY(X+20,Y+413,S);
  If Message<>'' Then OutTextXY(X+20,Y+429,Copy(Message,1,73));
  ShowMouseCursor;Dirty:=False;
 End;
 Procedure CheckAccount;
 Begin
  Prefix.Count:=0;Suffix.Count:=0;
  If SketchRequest(Token,'GET','/v3/me','','',Prefix,Suffix,
   Code,Response,Error) Then Begin
   S:=SketchJSON(Response,'username');
   If S='' Then S:='Compte authentifie';Message:='Compte : '+S;
  End Else Message:=Error;Dirty:=True;
 End;
 Procedure CheckStatus;
 Var H,Mn,Sec,Hund:Word;NowValue,Delta:LongInt;
 Begin
  GetTime(H,Mn,Sec,Hund);NowValue:=LongInt(H)*3600+Mn*60+Sec;
  Delta:=NowValue-LastPoll;If Delta<0 Then Inc(Delta,86400);
  If (LastPoll>=0) And (Delta<5) Then Begin
   Message:='Attendre cinq secondes avant une nouvelle verification.';
   Dirty:=True;Exit;
  End;
  LastPoll:=NowValue;
  If Not SketchUIDValid(UID) Then Begin Message:='Aucun modele envoye.';
   Dirty:=True;Exit;End;
  Prefix.Count:=0;Suffix.Count:=0;
  If SketchRequest(Token,'GET','/v3/models/'+UID,'','',Prefix,Suffix,
   Code,Response,Error) Then Begin
   S:=UpperStr(SketchJSON(Response,'processing'));
   If S='' Then S:=UpperStr(SketchJSON(Response,'processingStatus'));
   If S='SUCCEEDED' Then Status:='Traitement termine'
   Else If S='FAILED' Then Status:='Traitement echoue'
   Else If S='PENDING' Then Status:='En attente'
   Else If S='PROCESSING' Then Status:='Traitement en cours'
   Else Status:='Etat non disponible';Message:=Status;
  End Else Message:=Error;Dirty:=True;
 End;
 Procedure Share;
 Begin
  If Rebuild Then Draw;
  If UID<>'' Then Begin Message:='Modele deja envoye. Utiliser Verifier etat.';
   Tab:=2;Dirty:=True;Exit;End;
  If Not SketchMetadataValid(D,Error) Then Begin
   Message:=Error;Tab:=1;Dirty:=True;Exit;End;
  If Not SketchTokenValid(Token) Then Begin
   Message:='Saisir une cle API valide.';Tab:=2;Field:=6;
   Dirty:=True;Exit;End;
  If M=Nil Then Begin Message:='Geometrie indisponible.';Dirty:=True;Exit;End;
  If Uncertain Then
   If Not YesNoDialog('Envoi precedent incertain',
    'Risque de doublon. Renvoyer quand meme ?') Then
    Begin Dirty:=True;Exit;End;
  Boundary:=SketchBoundary(D);
  If Not BuildSketchMultipart(D,Boundary,0,Prefix,Suffix) Then Begin
   Message:='Impossible de preparer les informations.';Dirty:=True;Exit;End;
  If Not SketchTempName(Name) Then Begin
   Message:='Dossier temporaire indisponible.';Dirty:=True;Exit;End;
  If Not WriteMeshExport(M,Name,0,True,True,Error) Then Begin
   Message:=Error;Dirty:=True;Exit;End;
  S:='Envoyer en brouillon';If D.Published Then S:='Publier apres traitement';
  If D.PrivateModel Then S:=S+' (prive)' Else S:=S+' (non prive)';
  If Not YesNoDialog(S,
   'Envoyer modele + infos a Sketchfab ?') Then
   Begin RemoveSketchTemp(Name);Name:='';Dirty:=True;Exit;End;
  If SketchRequest(Token,'POST','/v3/models',Name,Boundary,Prefix,Suffix,
   Code,Response,Error) Then Begin
   UID:=SketchJSON(Response,'uid');
   If SketchUIDValid(UID) Then Begin
    Status:='Envoi accepte';Message:='Verifier ensuite le traitement.';
    Uncertain:=False;
   End Else Begin UID:='';Uncertain:=True;
    Message:='Envoi accepte sans UID lisible. Verifier le compte.';End;
  End Else Begin
   Uncertain:=(Code=0) Or (Code>=500) Or
    ((Code>=200) And (Code<300));Message:=Error;
  End;
  RemoveSketchTemp(Name);Name:='';FillChar(Prefix,SizeOf(Prefix),0);
  FillChar(Suffix,SizeOf(Suffix),0);Tab:=2;Dirty:=True;
  GetMouseStateLocal(MX,MY,Previous);
 End;
Begin
 ResetToolTip;MenuActive:=False;Source:=ActiveLayer;
 If Layers[Source].Mesh=Nil Then Begin
  Source:=-1;For I:=0 To LayerCount-1 Do
   If (Source<0) And (Layers[I].Mesh<>Nil) Then Source:=I;
 End;
 If Source<0 Then Begin
  ShowDialog('Sketchfab','Importez un modele 3D avant de le partager.');Exit;
 End;
 FillChar(D,SizeOf(D),0);D.Title:=Layers[Source].Name;
 Token:='';UID:='';Status:='Non envoye';Message:='';Name:='';LastPoll:=-1;
 M:=Nil;Preview:=Nil;Bytes:=0;DefaultMeshOptions(O);
 Transform:=False;Center:=False;SwapAxes:=False;Uncertain:=False;
 ShowToken:=False;Info:=False;Tab:=0;Field:=0;ReplaceText:=True;
 X:=(ScreenWidth-620) Div 2;Y:=(ScreenHeight-440) Div 2;HostOpen(X,Y,620,440);
 If LongInt(ImgW)*196>LongInt(ImgH)*280 Then Begin
  PW:=280;PH:=Max(1,Round(ImgH*280.0/ImgW));
 End Else Begin PH:=196;PW:=Max(1,Round(ImgW*196.0/ImgH));End;
 Done:=False;Dirty:=True;Rebuild:=True;PreviewDirty:=True;Drag:=False;
 GetMouseStateLocal(MX,MY,Previous);
 Repeat
  If Dirty Then Draw;GetMouseStateLocal(MX,MY,MB);
  If ((MB And 1)<>0) And ((Previous And 1)=0) Then Begin
   If Hit(20,40,600,63) Then Begin
    Tab:=Min(2,(MX-X-20) Div 190);Field:=0;
    If Tab=2 Then Field:=6;ReplaceText:=True;Dirty:=True;
   End Else If Hit(20,312,152,335) Then Begin Info:=Not Info;Dirty:=True;
   End Else If Hit(168,312,300,335) Then Begin
    DefaultMeshOptions(O);Changed(False);
   End Else If Hit(20,343,152,366) Then Begin
    O.Perspective:=Not O.Perspective;Changed(False);
   End Else If Hit(168,343,300,366) Then Begin
    O.Mode:=(O.Mode+1) Mod 3;Changed(False);
   End Else If Hit(20,385,200,408) Then Begin
    ShowDialog('Partager sur Sketchfab',
     'Brouillon par defaut. Prive/mot de passe selon votre offre Sketchfab.');
    Dirty:=True;GetMouseStateLocal(MX,MY,Previous);
   End Else If Hit(320,385,452,408) Then Done:=True
   Else If Hit(468,385,600,408) Then Share
   Else If Hit(20,82,300,278) And Not Info Then Begin
    Drag:=True;OldX:=MX;OldY:=MY;
   End Else If Tab=0 Then Begin
    If Hit(320,82,600,105) And (UID='') Then Begin
     Repeat Source:=(Source+1) Mod LayerCount;
     Until Layers[Source].Mesh<>Nil;Changed(True);
    End Else If Hit(320,125,600,137) Then Begin
     Transform:=Not Transform;Changed(True);
    End Else If Hit(320,150,600,162) Then Begin
     Center:=Not Center;Changed(True);
    End Else If Hit(320,175,600,187) Then Begin
     SwapAxes:=Not SwapAxes;Changed(True);
    End;
   End Else If Tab=1 Then Begin
    If Hit(320,98,600,119) Then Field:=0
    Else If Hit(320,142,600,163) Then Field:=1
    Else If Hit(320,188,600,284) Then
     Field:=2+Min(3,(MY-Y-188) Div 25)
    Else If Hit(320,300,600,312) Then D.PrivateModel:=Not D.PrivateModel
    Else If Hit(320,323,600,335) Then D.Published:=Not D.Published
    Else If Hit(320,346,600,358) Then D.AgeRestricted:=Not D.AgeRestricted;
    ReplaceText:=True;Dirty:=True;
   End Else Begin
    If Hit(320,98,600,119) Then Begin Field:=6;ReplaceText:=True;End
    Else If Hit(320,214,600,235) Then Begin Field:=7;ReplaceText:=True;End
    Else If Hit(320,132,600,144) Then ShowToken:=Not ShowToken
    Else If Hit(320,157,452,180) Then SketchOpenPage('',0)
    Else If Hit(468,157,600,180) Then CheckAccount
    Else If Hit(320,300,452,323) Then CheckStatus
    Else If Hit(468,300,600,323) Then Begin
     If Not SketchOpenPage(UID,2) Then Message:='Aucun lien de modele valide.';
    End Else If Hit(320,335,600,358) Then SketchOpenPage('',1);
    Dirty:=True;GetMouseStateLocal(MX,MY,Previous);
   End;
  End;
  If Drag And ((MB And 1)<>0) And
   ((MX<>OldX) Or (MY<>OldY)) Then Begin
   O.RY:=Max(-3600,Min(3600,O.RY+(MX-OldX)*5));
   O.RX:=Max(-3600,Min(3600,O.RX+(MY-OldY)*5));
   OldX:=MX;OldY:=MY;Changed(False);
  End;
  If (MB And 1)=0 Then Drag:=False;Previous:=MB;
  If KeyPressed Then Begin
   K:=ReadKey;
   If K=#0 Then E:=ReadKey Else Case K Of
    #27:Done:=True;
    #13:If Tab=1 Then Begin
     If Field<2 Then Inc(Field) Else Field:=2+(Field-1) Mod 4;
     ReplaceText:=True;Dirty:=True;End;
    #9:Begin
     If Tab=1 Then Field:=(Field+1) Mod 6
     Else If Tab=2 Then Field:=6+(Field+1) Mod 2;
     ReplaceText:=True;Dirty:=True;
    End;
    #1:ReplaceText:=True;
    #8:If Tab>0 Then Begin
     S:=FieldText(Field);If ReplaceText Then S:=''
     Else Delete(S,Length(S),1);SetField(Field,S);
     ReplaceText:=False;Dirty:=True;
    End;
    Else If (K>=' ') And (Tab>0) Then Begin
     S:=FieldText(Field);If ReplaceText Then S:='';
     If Length(S)<255 Then S:=S+K;SetField(Field,S);
     ReplaceText:=False;Dirty:=True;
    End;
   End;
  End;
  Delay(10);
 Until Done;
 If Preview<>Nil Then FreeMem(Preview,LongInt(PW)*PH);ReleaseMesh(M);
 ClearSketchSecrets(Token,D);FillChar(Prefix,SizeOf(Prefix),0);
 FillChar(Response,SizeOf(Response),0);
 FillChar(S,SizeOf(S),0);FillChar(T,SizeOf(T),0);
 GetMouseStateLocal(MouseX,MouseY,MouseButtons);
 OldMouseButtons:=MouseButtons;Drawing:=False;HostClose;DrawFullUI;
End;

Function EditVectorPath(Var Path:TVectorPath):Boolean;
Var P,Undo:TVectorPath;X,Y,W,H,OX,OY,MX,MY,MB,Previous,I,J,Selected,
 Field,Code:Integer;Dirty,Done,Accepted,Drag,ReplaceText:Boolean;
 TextDirty,TextValid:Boolean;
 XS,YS,S,Message:String;K:Char;Value,Distance,Best:Double;
 Function Hit(L,T,R,B:Integer):Boolean;
 Begin Hit:=(MX>=X+L) And (MX<=X+R) And (MY>=Y+T) And (MY<=Y+B);End;
 Procedure Sync;
 Begin
  TextDirty:=False;TextValid:=True;
  XS:='';YS:='';If (Selected<0) Or (Selected>=P.Count) Then Exit;
  Str(P.Points[Selected].X*ImgW:0:3,XS);
  Str(P.Points[Selected].Y*ImgH:0:3,YS);
 End;
 Procedure SaveUndo;
 Begin Undo:=P;End;
 Procedure Button(L,T,BW:Integer;Const Text:String);
 Begin
  HostButton(X+L,Y+T,X+L+BW,Y+T+23,Text,False);
 End;
 Procedure MovePoint;
 Begin
  If Selected<0 Then Exit;
  P.Points[Selected].X:=MeshMax(0,MeshMin(1,(MX-X-OX)/W));
  P.Points[Selected].Y:=MeshMax(0,MeshMin(1,(MY-Y-OY)/H));
  Sync;Dirty:=True;
 End;
 Procedure Parse;
 Var TX,TY:Double;I:Integer;T:String;
 Begin
  TextValid:=False;
  If Selected<0 Then Begin Message:='Selectionner un point.';Exit;End;
  T:=XS;
  For I:=1 To Length(T) Do If T[I]=',' Then T[I]:='.';
  Val(T,TX,Code);If Code<>0 Then Begin Message:='Coordonnee X invalide.';
   Dirty:=True;Exit;End;
  T:=YS;For I:=1 To Length(T) Do If T[I]=',' Then T[I]:='.';
  Val(T,TY,Code);
  If (Code<>0) Or (TX<0) Or (TX>ImgW) Or (TY<0) Or (TY>ImgH) Then Begin
   Message:='Coordonnees hors du document.';Dirty:=True;Exit;
  End;
  SaveUndo;P.Points[Selected].X:=TX/ImgW;P.Points[Selected].Y:=TY/ImgH;
  Message:='';TextDirty:=False;TextValid:=True;Dirty:=True;
 End;
 Procedure Draw;
 Var I,J,PX,PY,QX,QY:Integer;
 Begin
  HideMouseCursor;FillRect(X,Y,X+620,Y+440,LightGray);
  DrawBevel(X,Y,X+620,Y+440,True);
  FillRect(X+3,Y+3,X+617,Y+26,Blue);SetColor(White);
  OutTextXY(X+12,Y+10,
   'Trace vectoriel - ajouter, deplacer et regler les points');
  FillRect(X+20,Y+45,X+410,Y+345,DarkGray);
  FillRect(X+OX,Y+OY,X+OX+W,Y+OY+H,White);
  SetColor(LightGray);
  For I:=1 To 9 Do Begin
   Line(X+OX+W*I Div 10,Y+OY,X+OX+W*I Div 10,Y+OY+H);
   Line(X+OX,Y+OY+H*I Div 10,X+OX+W,Y+OY+H*I Div 10);
  End;
  For I:=0 To P.Count-1 Do Begin
   PX:=X+OX+Round(P.Points[I].X*W);PY:=Y+OY+Round(P.Points[I].Y*H);
   J:=I+1;If J=P.Count Then J:=0;
   If (I<P.Count-1) Or P.Closed Then Begin
    QX:=X+OX+Round(P.Points[J].X*W);QY:=Y+OY+Round(P.Points[J].Y*H);
    SetColor(Blue);Line(PX,PY,QX,QY);
   End;
   SetColor(Blue);If I=Selected Then SetColor(Red);
   Rectangle(PX-3,PY-3,PX+3,PY+3);
  End;
  SetColor(Black);OutTextXY(X+430,Y+48,IntToStr(P.Count)+' / 128 points');
  Button(430,76,170,'Rectangle');Button(430,107,170,'Ellipse 32 points');
  Button(430,138,170,'Etoile');Button(430,169,170,'Nouveau trace');
  S:='Fermer le contour';If P.Closed Then S:='Ouvrir le contour';
  Button(430,200,170,S);Button(430,231,170,'Supprimer point');
  OutTextXY(X+430,Y+270,'X en pixels');
  FillRect(X+430,Y+285,X+600,Y+308,White);
  If Field=0 Then SetColor(Blue) Else SetColor(DarkGray);
  Rectangle(X+430,Y+285,X+600,Y+308);SetColor(Black);
  OutTextXY(X+436,Y+293,XS);
  OutTextXY(X+430,Y+320,'Y en pixels');
  FillRect(X+430,Y+335,X+600,Y+358,White);
  If Field=1 Then SetColor(Blue) Else SetColor(DarkGray);
  Rectangle(X+430,Y+335,X+600,Y+358);SetColor(Black);
  OutTextXY(X+436,Y+343,YS);
  Button(20,367,120,'Annuler point');Button(150,367,120,'Inserer apres');
  Button(280,367,130,'Appliquer X/Y');Button(430,367,170,'Sens inverse');
  Button(320,400,132,'Annuler');Button(468,400,132,'Utiliser');
  OutTextXY(X+20,Y+407,'Clic : ajouter ou glisser.');
  If Message<>'' Then Begin SetColor(Red);
   OutTextXY(X+20,Y+430,Copy(Message,1,73));End;
  ShowMouseCursor;Dirty:=False;
 End;
Begin
 EditVectorPath:=False;P:=Path;Undo:=P;Selected:=-1;
 X:=(ScreenWidth-620) Div 2;Y:=(ScreenHeight-440) Div 2;HostOpen(X,Y,620,440);
 W:=390;H:=Max(1,Round(ImgH*390.0/ImgW));
 If H>300 Then Begin H:=300;W:=Max(1,Round(ImgW*300.0/ImgH));End;
 OX:=20+(390-W) Div 2;OY:=45+(300-H) Div 2;
 Field:=0;ReplaceText:=True;Message:='';XS:='';YS:='';
 TextDirty:=False;TextValid:=True;
 Dirty:=True;Done:=False;Accepted:=False;Drag:=False;
 GetMouseStateLocal(MX,MY,Previous);
 Repeat
  If Dirty Then Draw;GetMouseStateLocal(MX,MY,MB);
  If ((MB And 1)<>0) And ((Previous And 1)=0) Then Begin
   If Hit(OX,OY,OX+W,OY+H) Then Begin
    Selected:=-1;Best:=64;
    For I:=0 To P.Count-1 Do Begin
     Distance:=Sqr(MX-X-OX-P.Points[I].X*W)+
      Sqr(MY-Y-OY-P.Points[I].Y*H);
     If Distance<Best Then Begin Best:=Distance;Selected:=I;End;
    End;
    SaveUndo;
    If (Selected<0) And (P.Count<128) Then Begin
     Selected:=P.Count;Inc(P.Count);MovePoint;
    End;
    Drag:=Selected>=0;Sync;Dirty:=True;
   End Else If Hit(430,76,600,161) Then Begin
    SaveUndo;I:=Min(2,(MY-Y-76) Div 31);VectorPathPreset(P,I);
    Selected:=0;Sync;Dirty:=True;
   End Else If Hit(430,169,600,192) Then Begin
    SaveUndo;P.Count:=0;P.Closed:=False;Selected:=-1;Sync;Dirty:=True;
   End Else If Hit(430,200,600,223) Then Begin
    SaveUndo;P.Closed:=Not P.Closed;Dirty:=True;
   End Else If Hit(430,231,600,254) Then Begin
    If Selected>=0 Then Begin SaveUndo;
     For I:=Selected To P.Count-2 Do P.Points[I]:=P.Points[I+1];
     Dec(P.Count);Selected:=Min(Selected,P.Count-1);Sync;Dirty:=True;End;
   End Else If Hit(430,285,600,308) Or Hit(430,335,600,358) Then Begin
    Field:=0;If MY>Y+320 Then Field:=1;ReplaceText:=True;Dirty:=True;
   End Else If Hit(20,367,140,390) Then Begin
    P:=Undo;Selected:=-1;Sync;Dirty:=True;
   End Else If Hit(150,367,270,390) Then Begin
    If (Selected>=0) And (P.Count<128) Then Begin
     SaveUndo;J:=(Selected+1) Mod P.Count;
     For I:=P.Count DownTo Selected+2 Do P.Points[I]:=P.Points[I-1];
     P.Points[Selected+1].X:=(P.Points[Selected].X+P.Points[J].X)/2;
     P.Points[Selected+1].Y:=(P.Points[Selected].Y+P.Points[J].Y)/2;
     Inc(P.Count);Inc(Selected);Sync;Dirty:=True;
    End;
   End Else If Hit(280,367,410,390) Then Parse
   Else If Hit(430,367,600,390) Then Begin
    SaveUndo;For I:=0 To P.Count Div 2-1 Do Begin
     Value:=P.Points[I].X;P.Points[I].X:=P.Points[P.Count-1-I].X;
     P.Points[P.Count-1-I].X:=Value;
     Value:=P.Points[I].Y;P.Points[I].Y:=P.Points[P.Count-1-I].Y;
     P.Points[P.Count-1-I].Y:=Value;
    End;Selected:=-1;Sync;Dirty:=True;
   End Else If Hit(320,400,452,423) Then Done:=True
   Else If Hit(468,400,600,423) Then Begin
    If TextDirty Then Parse;
    If Not TextValid Then Dirty:=True
    Else If P.Count<3 Then Begin
     Message:='Trois points minimum.';Dirty:=True;End
    Else If Not P.Closed Then Begin
     Message:='Fermer le contour avant de l''utiliser.';Dirty:=True;End
    Else Begin Accepted:=True;Done:=True;End;
   End;
  End;
  If Drag And ((MB And 1)<>0) Then MovePoint;
  If (MB And 1)=0 Then Drag:=False;Previous:=MB;
  If KeyPressed Then Begin
   K:=ReadKey;
   Case K Of
    #27:Done:=True;#13:Parse;#9:Begin Field:=1-Field;
     ReplaceText:=True;Dirty:=True;End;
    #1:ReplaceText:=True;
    #0:K:=ReadKey;
    Else If (K=#8) Or (K In ['0'..'9','.','-',',']) Then Begin
     S:=XS;If Field=1 Then S:=YS;
     If ReplaceText Then S:='';
     If K=#8 Then Delete(S,Length(S),1)
     Else If Length(S)<15 Then S:=S+K;
     If Field=0 Then XS:=S Else YS:=S;
     ReplaceText:=False;TextDirty:=True;Dirty:=True;
    End;
   End;
  End;
  Delay(10);
 Until Done;
 HostClose;
 If Accepted Then Begin Path:=P;EditVectorPath:=True;End;
End;

Procedure ExtrudeDialogFor(PathMode,SelectionMode:Boolean);
Var LocalPath:TVectorPath;E:TExtrudeOptions;View:TMeshOptions;
 Stats:TExtrudeStats;Region,CapturedRegion:TSelectionExtrude;
 M:PMesh;Preview:PByteArr;Texts:Array[0..15] Of String;
 X,Y,MX,MY,MB,Previous,Field,Tab,PW,PH,Display,Code,OldX,OldY:Integer;
 Target:Integer;V:Double;Message,Error,S,T:String;K,Key:Char;
 Dirty,Rebuild,PreviewDirty,Done,Drag,ReplaceText,Valid:Boolean;
 Function Hit(L,T,R,B:Integer):Boolean;
 Begin Hit:=(MX>=X+L) And (MX<=X+R) And (MY>=Y+T) And (MY<=Y+B);End;
 Function Decimal(V:Double):String;
 Var T:String;
 Begin Str(V:0:1,T);Decimal:=T;End;
 Function Memory(N:LongInt):String;
 Var T:String;
 Begin
  If N>=1048576 Then Begin Str(N/1048576.0:0:2,T);T:=T+' Mo';End
  Else If N>=1024 Then Begin Str(N/1024.0:0:1,T);T:=T+' Ko';End
  Else T:=IntToStr(N)+' o';Memory:=T;
 End;
 Procedure Sync;
 Begin
  Texts[0]:=Decimal(E.Depth/10);Texts[1]:=IntToStr(E.Resolution);
  Texts[2]:=IntToStr(E.Segments);Texts[3]:=IntToStr(E.Taper);
  Texts[4]:=Decimal(E.Twist/10);Texts[5]:=IntToStr(E.Threshold);
  Texts[6]:=IntToStr(E.Coverage);Texts[7]:=Decimal(View.RX/10);
  Texts[8]:=Decimal(View.RY/10);Texts[9]:=Decimal(View.RZ/10);
  Texts[10]:=IntToStr(Region.Bounds.L);Texts[11]:=IntToStr(Region.Bounds.T);
  Texts[12]:=IntToStr(Region.Bounds.R-Region.Bounds.L+1);
  Texts[13]:=IntToStr(Region.Bounds.B-Region.Bounds.T+1);
  Texts[14]:=IntToStr(Region.Radius);Texts[15]:=IntToStr(Region.Border);
 End;
 Procedure Changed(Geometry:Boolean);
 Begin Rebuild:=Rebuild Or Geometry;PreviewDirty:=True;Dirty:=True;
  Message:='';Valid:=True;End;
 Procedure Parse;
 Var I,J,Minimum,Maximum:Integer;Values:Array[0..15] Of Double;
 Begin
  Valid:=False;Dirty:=True;
  For J:=0 To 15 Do Begin
   T:=Texts[J];For I:=1 To Length(T) Do If T[I]=',' Then T[I]:='.';
   Val(T,V,Code);
   Case J Of 0:Begin Minimum:=0;Maximum:=1000;End;
    1:Begin Minimum:=8;Maximum:=64;End;
    2:Begin Minimum:=1;Maximum:=8;End;
    3:Begin Minimum:=-80;Maximum:=200;End;
    4:Begin Minimum:=-180;Maximum:=180;End;
    5:Begin Minimum:=0;Maximum:=255;End;
    6:Begin Minimum:=1;Maximum:=100;End;
    10:Begin Minimum:=0;Maximum:=ImgW-1;End;
    11:Begin Minimum:=0;Maximum:=ImgH-1;End;
    12:Begin Minimum:=1;Maximum:=ImgW;End;
    13:Begin Minimum:=1;Maximum:=ImgH;End;
    14,15:Begin Minimum:=1;Maximum:=49;End;
    Else Begin Minimum:=-360;Maximum:=360;End;
   End;
   If (Code<>0) Or (V<Minimum) Or (V>Maximum) Or
    ((J=0) And (V<0.1)) Then Begin
    Message:='Champ invalide : verifier les valeurs et les limites.';Exit;
   End;
   If (J In [1,2,3,5,6,10..15]) And (Abs(V-Round(V))>0.000001) Then Begin
    Message:='Precision, segments, effilement et seuils : nombres entiers.';
    Exit;
   End;
   Values[J]:=V;
  End;
  If Abs(Values[4])>Values[2]*45 Then Begin
   Message:='Torsion : ajouter des segments (45 deg maximum par segment).';
   Exit;
  End;
  If (Values[10]+Values[12]>ImgW) Or
   (Values[11]+Values[13]>ImgH) Then Begin
   Message:='La zone depasse le document.';Exit;
  End;
  Region.Bounds.L:=Round(Values[10]);Region.Bounds.T:=Round(Values[11]);
  Region.Bounds.R:=Region.Bounds.L+Round(Values[12])-1;
  Region.Bounds.B:=Region.Bounds.T+Round(Values[13])-1;
  Region.Radius:=Round(Values[14]);Region.Border:=Round(Values[15]);
  E.Depth:=Round(Values[0]*10);E.Resolution:=Round(Values[1]);
  E.Segments:=Round(Values[2]);E.Taper:=Round(Values[3]);
  E.Twist:=Round(Values[4]*10);E.Threshold:=Round(Values[5]);
  E.Coverage:=Round(Values[6]);View.RX:=Round(Values[7]*10);
  View.RY:=Round(Values[8]*10);View.RZ:=Round(Values[9]*10);
  Changed((Field<7) Or (Field>=10));
 End;
 Procedure Button(L,T,BW:Integer;Const Caption:String);
 Begin
  HostButton(X+L,Y+T,X+L+BW,Y+T+23,Caption,False);
 End;
 Procedure Check(L,T:Integer;Value:Boolean;Const Caption:String);
 Begin
  HostCheck(X+L,Y+T,Caption,Value);
 End;
 Procedure Edit(N,T:Integer;Const LabelText:String);
 Begin
  SetColor(Black);OutTextXY(X+320,Y+T+8,LabelText);
  FillRect(X+460,Y+T,X+600,Y+T+22,White);
  If Field=N Then SetColor(Blue) Else SetColor(DarkGray);
  Rectangle(X+460,Y+T,X+600,Y+T+22);SetColor(Black);
  OutTextXY(X+468,Y+T+8,Texts[N]);
 End;
 Procedure Draw;
 Var PX,PY,OX,OY,MW,MH,GX,GY,Shown:Integer;Color:Byte;
 Begin
  Shown:=Display;
  If SelectionMode Then Case Display Of
   1:Shown:=3;2:Shown:=1;3:Shown:=2;End;
  If Rebuild And Valid Then Begin
   ReleaseMesh(M);
   If SelectionMode Then Begin
    If Not BuildSelectionExtrusion(Region,E,True,M,Stats,Error) Then
     Message:=Error;
   End Else If PathMode Then Begin
    If Not BuildPathExtrusion(LocalPath,E,M,Stats,Error) Then Message:=Error;
   End Else If Not BuildExtrusion(E,True,M,Stats,Error) Then Message:=Error;
   Rebuild:=False;
  End;
  If PreviewDirty And Valid Then Begin
   If Preview<>Nil Then FreeMem(Preview,LongInt(PW)*PH);Preview:=Nil;
   If M<>Nil Then If Not RenderMesh(M,View,PW,PH,True,Preview) Then
    Message:='Apercu annule ou memoire insuffisante.';
   PreviewDirty:=False;
  End;
  HideMouseCursor;FillRect(X,Y,X+620,Y+440,LightGray);
  DrawBevel(X,Y,X+620,Y+440,True);
  FillRect(X+3,Y+3,X+617,Y+26,Blue);SetColor(White);
  S:='Extrusion 3D du calque - silhouette et volume';
  If PathMode Then S:='Extrusion 3D du trace - contour vectoriel';
  If SelectionMode Then S:='Extrusion 3D selection - zone et volume';
  OutTextXY(X+12,Y+10,S);
  Button(20,40,180,'1. Geometrie');S:='2. Contour';
  If PathMode Then S:='2. Trace';
  If SelectionMode Then S:='2. Zone';Button(210,40,180,S);
  Button(400,40,200,'3. Rendu');SetColor(Blue);
  Line(X+20+Tab*190,Y+65,X+195+Tab*190,Y+65);
  MW:=0;MH:=0;
  If (Stats.Width>0) And (Stats.Height>0) Then Begin
   If LongInt(Stats.Width)*196>LongInt(Stats.Height)*280 Then Begin
    MW:=280;MH:=Max(1,Round(Stats.Height*280.0/Stats.Width));
   End Else Begin MH:=196;
    MW:=Max(1,Round(Stats.Width*196.0/Stats.Height));End;
  End;
  For PY:=0 To 195 Do For PX:=0 To 279 Do Begin
   Color:=White;If ((PX Div 10+PY Div 10) And 1)=0 Then Color:=LightGray;
   OX:=PX-(280-PW) Div 2;OY:=PY-(196-PH) Div 2;
   If (Shown=0) And (Preview<>Nil) And (OX>=0) And (OY>=0) And
    (OX<PW) And (OY<PH) Then
    If Preview^[LongInt(OY)*PW+OX]<>255 Then
     Color:=Preview^[LongInt(OY)*PW+OX];
   If (Shown=3) And (OX>=0) And (OY>=0) And (OX<PW) And (OY<PH) Then
   Begin
    GX:=Min(ImgW-1,Trunc((OX+0.5)*ImgW/PW));
    GY:=Min(ImgH-1,Trunc((OY+0.5)*ImgH/PH));
    If E.CompositeSource Then Color:=Composite(GX,GY)
    Else Color:=GetLayerPixel(ActiveLayer,GX,GY);
    If Color=255 Then Begin Color:=White;
     If ((PX Div 10+PY Div 10) And 1)=0 Then Color:=LightGray;End;
   End;
   OX:=PX-(280-MW) Div 2;OY:=PY-(196-MH) Div 2;
   If Not PathMode And (Shown=1) And (OX>=0) And (OY>=0) And (OX<MW) And
    (OY<MH) Then Begin
    GX:=OX*Stats.Width Div MW;GY:=OY*Stats.Height Div MH;
    If Stats.Mask[GY*Stats.Width+GX]<>0 Then Color:=Blue;
   End;
   PutPixel(X+20+PX,Y+82+PY,Color);
  End;
  If PathMode And (Shown=1) Then Begin
   SetColor(Blue);
   For GX:=0 To LocalPath.Count-1 Do Begin
    GY:=(GX+1) Mod LocalPath.Count;
    If (GX<LocalPath.Count-1) Or LocalPath.Closed Then
     Line(X+20+(280-PW) Div 2+Round(LocalPath.Points[GX].X*PW),
      Y+82+(196-PH) Div 2+Round(LocalPath.Points[GX].Y*PH),
      X+20+(280-PW) Div 2+Round(LocalPath.Points[GY].X*PW),
      Y+82+(196-PH) Div 2+Round(LocalPath.Points[GY].Y*PH));
   End;
  End;
  If Shown=3 Then Begin
   SetColor(Yellow);
   Rectangle(X+20+(280-PW) Div 2+Round(Region.Bounds.L*1.0*PW/ImgW),
    Y+82+(196-PH) Div 2+Round(Region.Bounds.T*1.0*PH/ImgH),
    X+20+(280-PW) Div 2+Round((Region.Bounds.R+1.0)*PW/ImgW),
    Y+82+(196-PH) Div 2+Round((Region.Bounds.B+1.0)*PH/ImgH));
  End;
  SetColor(Black);Rectangle(X+19,Y+81,X+300,Y+278);
  If Shown=2 Then Begin
   FillRect(X+21,Y+83,X+299,Y+276,White);SetColor(Black);
   If SelectionMode Then Begin
    OutTextXY(X+28,Y+94,'Zone : '+IntToStr(Region.Bounds.L)+', '+
     IntToStr(Region.Bounds.T));
    OutTextXY(X+28,Y+116,'Dimensions : '+Texts[12]+' x '+Texts[13]);
   End Else If PathMode Then Begin
    OutTextXY(X+28,Y+94,'Contour vectoriel exact');
    OutTextXY(X+28,Y+116,'Points utiles : '+IntToStr(Stats.Cells));
   End Else Begin
    OutTextXY(X+28,Y+94,'Grille : '+IntToStr(Stats.Width)+' x '+
     IntToStr(Stats.Height));
    OutTextXY(X+28,Y+116,'Cellules : '+IntToStr(Stats.Cells));End;
   OutTextXY(X+28,Y+138,'Objets : '+IntToStr(Stats.Groups));
   OutTextXY(X+28,Y+160,'Sommets : '+IntToStr(Stats.Vertices));
   OutTextXY(X+28,Y+182,'Triangles : '+IntToStr(Stats.Triangles));
   OutTextXY(X+28,Y+204,'Donnees : '+Memory((Stats.Vertices+
    Stats.Triangles)*12));
   OutTextXY(X+28,Y+226,'Maillage alloue : '+Memory(
    SizeOf(TMeshVertices)+SizeOf(TMeshTriangles)+SizeOf(TMesh)));
   S:='Avant et arriere fermes';If Not E.Caps Then S:='Maillage ouvert';
   OutTextXY(X+28,Y+248,S);
  End;
  SetColor(Black);OutTextXY(X+20,Y+292,IntToStr(Stats.Triangles)+
   ' triangles / '+IntToStr(Stats.Groups)+' objets');
  Case Display Of 0:S:='Vue 3D';1:S:='Masque';2:S:='Informations';End;
  If PathMode And (Shown=1) Then S:='Trace 2D';
  If SelectionMode Then Case Display Of 1:S:='Source et zone';
   2:S:='Masque de controle';3:S:='Informations';End;
  Button(20,312,280,'Apercu : '+S+' >');
  Button(20,343,132,'Vue de face');Button(168,343,132,'Vue isometrique');
  If (Tab=0) And PathMode Then Begin
   Edit(0,82,'Profondeur %');Edit(2,115,'Segments 1-8');
   Edit(3,148,'Effilement %');Edit(4,181,'Torsion deg');
   Check(320,225,E.Caps,'Fermer avant / arriere');
   SetColor(Black);OutTextXY(X+320,Y+266,'Profondeur / taille du trace');
   OutTextXY(X+320,Y+290,'Torsion : 45 deg par segment');
   OutTextXY(X+320,Y+314,'Triangulation des concavites');
  End Else If Tab=0 Then Begin
   Edit(0,82,'Profondeur %');Edit(1,115,'Precision 8-64');
   Edit(2,148,'Segments 1-8');Edit(3,181,'Effilement %');
   Edit(4,214,'Torsion deg');
   Check(320,253,E.Caps,'Fermer avant / arriere');
   SetColor(Black);OutTextXY(X+320,Y+286,'Profondeur : 0.1 a 1000 %');
   OutTextXY(X+320,Y+309,'Effilement : -80 a +200 %');
   OutTextXY(X+320,Y+330,'45 deg max par segment');
   If SelectionMode Then Begin
    If Region.Shape=4 Then Begin
     Case E.Mode Of 0:S:='Opaques';1:S:='Clairs';2:S:='Sombres';
      3:S:='Premier plan';End;
     Button(320,282,280,'Contenu : '+S+' >');Edit(5,313,'Seuil 0-255');
    End Else Begin
     FillRect(X+318,Y+280,X+602,Y+344,LightGray);SetColor(Black);
     OutTextXY(X+320,Y+286,'Selection pleine : pixels ignores.');
     OutTextXY(X+320,Y+312,'Profondeur / taille de la zone');
    End;
   End;
  End Else If (Tab=1) And PathMode Then Begin
   Button(320,82,280,'Modifier le trace...');
   Button(320,115,280,'Rectangle');Button(320,148,280,'Ellipse');
   Button(320,181,280,'Etoile');Button(320,214,280,'Reprendre trace Plume');
   SetColor(Black);OutTextXY(X+320,Y+258,
    IntToStr(LocalPath.Count)+' points (128 maximum)');
   OutTextXY(X+320,Y+282,'Un seul contour ferme.');
   OutTextXY(X+320,Y+306,'Croisements et contacts refuses.');
   OutTextXY(X+320,Y+330,'Trace de travail garde en memoire.');
  End Else If (Tab=1) And SelectionMode Then Begin
   Case Region.Shape Of 0:S:='Selection pleine';1:S:='Ellipse';
    2:S:='Rectangle arrondi';3:S:='Cadre';4:S:='Contenu de la zone';End;
   Button(320,82,280,S+' >');Edit(10,115,'X en pixels');
   Edit(11,148,'Y en pixels');Edit(12,181,'Largeur px');
   Edit(13,214,'Hauteur px');Button(320,247,132,'Selection');
   Button(468,247,132,'Image entiere');
   If Region.Shape=2 Then Edit(14,280,'Rayon %')
   Else If Region.Shape=3 Then Edit(15,280,'Epaisseur %')
   Else If Region.Shape=1 Then Edit(1,280,'Facettes 8-64')
   Else If Region.Shape=4 Then Edit(6,280,'Couverture %')
   Else Begin SetColor(Black);
    OutTextXY(X+320,Y+288,'Rectangle vectoriel exact.');End;
   Check(320,318,E.CompositeSource,'Source : calques visibles');
  End Else If Tab=1 Then Begin
   Case E.Mode Of 0:S:='Pixels opaques';1:S:='Pixels clairs';
    2:S:='Pixels sombres';3:S:='Couleur premier plan';End;
   Button(320,82,280,S+' >');Edit(5,124,'Seuil 0-255');
   Edit(6,167,'Couverture %');
   Check(320,212,E.SelectionOnly,'Limiter a la selection');
   Check(320,237,E.CompositeSource,'Calques visibles');
   Check(320,262,E.Invert,'Inverser le masque');
   SetColor(Black);OutTextXY(X+320,Y+292,'9 echantillons par cellule.');
   OutTextXY(X+320,Y+312,'Fond opaque : masque rectangulaire.');
   OutTextXY(X+320,Y+332,'Pour decouper : transparence/seuil.');
  End Else Begin
   Edit(7,82,'Rotation X deg');Edit(8,115,'Rotation Y deg');
   Edit(9,148,'Rotation Z deg');
   Button(320,192,280,'Matiere VGA : '+IntToStr(View.Color)+' >');
   S:='Orthographique';If View.Perspective Then S:='Perspective';
   Button(320,225,280,S+' >');
   Case View.Mode Of 0:S:='Solide';1:S:='Fil de fer';2:S:='Solide + fil';End;
   Button(320,258,280,S+' >');
   Check(320,295,View.Cull,'Masquer faces arriere');
   Check(320,320,View.Dither,'Tramage des couleurs');
  End;
  S:='Remplacer calque actif';If E.NewLayer Then S:='Nouveau calque 3D';
  Button(320,349,280,S);
  Button(20,379,132,'Reinitialiser');Button(168,379,132,'Aide');
  Button(320,379,132,'Annuler');Button(468,379,132,'Creer');
  SetColor(Black);S:=
   'Contour approche par grille. Trous conserves. Matiere uniforme.';
  If PathMode Then S:=
   'Contour vectoriel simple, ferme. Sans trous. Matiere uniforme.';
  If SelectionMode Then S:=
   'Selection rectangulaire ou forme derivee. Matiere uniforme.';
  OutTextXY(X+20,Y+413,S);
  If Message<>'' Then Begin SetColor(Red);
   OutTextXY(X+20,Y+429,Copy(Message,1,73));End;
  ShowMouseCursor;Dirty:=False;
 End;
 Procedure Apply;
 Begin
  Parse;If Not Valid Then Exit;
  If E.NewLayer And (LayerCount>=MAX_LAYERS) Then Begin
   Message:='Huit calques maximum : choisir Remplacer calque actif.';
   Dirty:=True;Exit;
  End;
  If Rebuild Then Draw;
  If M=Nil Then Exit;
  Target:=ActiveLayer;If E.NewLayer Then Target:=-1;
  If ImportMeshLayer(M,View,Target) Then Begin
   If PathMode Then WorkingPath:=LocalPath;Done:=True;End
  Else Begin Message:='Operation annulee ou memoire insuffisante.';
   Dirty:=True;End;
 End;
Begin
 ResetToolTip;MenuActive:=False;LocalPath:=WorkingPath;
 DefaultExtrudeOptions(E);DefaultSelectionExtrude(Region);
 DefaultMeshOptions(View);View.Mode:=0;Sync;FillChar(Stats,SizeOf(Stats),0);
 M:=Nil;Preview:=Nil;Field:=0;Tab:=0;Display:=0;Message:='';
 If PathMode And (LocalPath.Count<3) Then Begin Tab:=1;Display:=1;End;
 If SelectionMode And Not SelectionActive Then
  Message:='Aucune selection : image entiere proposee, zone modifiable.';
 X:=(ScreenWidth-620) Div 2;Y:=(ScreenHeight-440) Div 2;HostOpen(X,Y,620,440);
 If LongInt(ImgW)*196>LongInt(ImgH)*280 Then Begin
  PW:=280;PH:=Max(1,Round(ImgH*280.0/ImgW));
 End Else Begin PH:=196;PW:=Max(1,Round(ImgW*196.0/ImgH));End;
 Dirty:=True;Rebuild:=True;PreviewDirty:=True;Done:=False;
 Drag:=False;ReplaceText:=True;Valid:=True;
 GetMouseStateLocal(MX,MY,Previous);
 Repeat
  If Dirty Then Draw;GetMouseStateLocal(MX,MY,MB);
  If ((MB And 1)<>0) And ((Previous And 1)=0) Then Begin
   If Hit(20,40,600,63) Then Begin
    Tab:=Min(2,(MX-X-20) Div 190);
    Case Tab Of 0:Field:=0;1:Field:=5;2:Field:=7;End;
    If SelectionMode And (Tab=1) Then Field:=10;
    ReplaceText:=True;Dirty:=True;
   End Else If Hit(20,312,300,335) Then Begin
    If SelectionMode Then Display:=(Display+1) Mod 4
    Else Display:=(Display+1) Mod 3;Dirty:=True;
   End Else If Hit(20,343,152,366) Then Begin
    View.RX:=0;View.RY:=0;View.RZ:=0;Sync;Changed(False);
   End Else If Hit(168,343,300,366) Then Begin
    View.RX:=200;View.RY:=-300;View.RZ:=0;Sync;Changed(False);
   End Else If Hit(320,349,600,372) Then Begin
    E.NewLayer:=Not E.NewLayer;Dirty:=True;
   End Else If Hit(20,379,152,402) Then Begin
    DefaultExtrudeOptions(E);DefaultMeshOptions(View);View.Mode:=0;
    DefaultSelectionExtrude(Region);
    Sync;Changed(True);
   End Else If Hit(168,379,300,402) Then Begin
    ShowDialog('Extrusion du calque',
     'Transparence ou seuil pour le contour. Export OBJ/STL apres creation.');
    Dirty:=True;GetMouseStateLocal(MX,MY,Previous);
   End Else If Hit(320,379,452,402) Then Done:=True
   Else If Hit(468,379,600,402) Then Apply
   Else If Hit(20,82,300,278) And (Display=0) Then Begin
    Drag:=True;OldX:=MX;OldY:=MY;
   End Else If (Tab=0) And PathMode Then Begin
    If Hit(460,82,600,203) Then Begin
     Field:=Min(3,(MY-Y-82) Div 33);
     If Field>0 Then Inc(Field);ReplaceText:=True;Dirty:=True;
    End Else If Hit(320,225,600,237) Then Begin
     E.Caps:=Not E.Caps;Changed(True);
    End;
   End Else If (Tab=1) And PathMode Then Begin
    If Hit(320,82,600,105) Then Begin
     If EditVectorPath(LocalPath) Then Changed(True);
     Dirty:=True;GetMouseStateLocal(MX,MY,Previous);
    End Else If Hit(320,115,600,204) Then Begin
     Target:=Min(2,(MY-Y-115) Div 33);
     VectorPathPreset(LocalPath,Target);Changed(True);
    End Else If Hit(320,214,600,237) Then Begin
     LocalPath:=WorkingPath;Changed(True);
    End;
   End Else If (Tab=1) And SelectionMode Then Begin
    If Hit(320,82,600,105) Then Begin
     Region.Shape:=(Region.Shape+1) Mod 5;Changed(True);
    End Else If Hit(460,115,600,236) Then Begin
     Field:=10+Min(3,(MY-Y-115) Div 33);ReplaceText:=True;Dirty:=True;
    End Else If Hit(320,247,452,270) Then Begin
     If SelectionActive Then Begin
      DefaultSelectionExtrude(CapturedRegion);
      Region.Bounds:=CapturedRegion.Bounds;
      Sync;Changed(True);End
     Else Begin Message:='Aucune selection active.';Dirty:=True;End;
    End Else If Hit(468,247,600,270) Then Begin
     Region.Bounds.L:=0;Region.Bounds.T:=0;
     Region.Bounds.R:=ImgW-1;Region.Bounds.B:=ImgH-1;
     Sync;Changed(True);
    End Else If (Region.Shape<>0) And Hit(460,280,600,302) Then Begin
     Field:=6;If Region.Shape=1 Then Field:=1;If Region.Shape=2 Then Field:=14;
     If Region.Shape=3 Then Field:=15;ReplaceText:=True;Dirty:=True;
    End Else If Hit(320,318,600,330) Then Begin
     E.CompositeSource:=Not E.CompositeSource;Changed(True);
    End;
   End Else If Tab=0 Then Begin
    If SelectionMode And (Region.Shape=4) And Hit(320,282,600,305) Then
    Begin E.Mode:=(E.Mode+1) Mod 4;Changed(True);End
    Else If SelectionMode And (Region.Shape=4) And
     Hit(460,313,600,335) Then Begin
     Field:=5;ReplaceText:=True;Dirty:=True;
    End Else If Hit(460,82,600,236) Then Begin
     Field:=Min(4,(MY-Y-82) Div 33);ReplaceText:=True;Dirty:=True;
    End Else If Hit(320,253,600,265) Then Begin
     E.Caps:=Not E.Caps;Changed(True);
    End;
   End Else If Tab=1 Then Begin
    If Hit(320,82,600,105) Then Begin E.Mode:=(E.Mode+1) Mod 4;
     Sync;Changed(True);
    End Else If Hit(460,124,600,146) Then Begin
     Field:=5;ReplaceText:=True;Dirty:=True;
    End Else If Hit(460,167,600,189) Then Begin
     Field:=6;ReplaceText:=True;Dirty:=True;
    End Else If Hit(320,212,600,224) Then Begin
     E.SelectionOnly:=Not E.SelectionOnly;Changed(True);
    End Else If Hit(320,237,600,249) Then Begin
     E.CompositeSource:=Not E.CompositeSource;Changed(True);
    End Else If Hit(320,262,600,274) Then Begin
     E.Invert:=Not E.Invert;Changed(True);
    End;
   End Else Begin
    If Hit(460,82,600,170) Then Begin
     Field:=7+Min(2,(MY-Y-82) Div 33);ReplaceText:=True;Dirty:=True;
    End Else If Hit(320,192,600,215) Then Begin
     View.Color:=(View.Color+1) Mod 16;Changed(False);
    End Else If Hit(320,225,600,248) Then Begin
     View.Perspective:=Not View.Perspective;Changed(False);
    End Else If Hit(320,258,600,281) Then Begin
     View.Mode:=(View.Mode+1) Mod 3;Changed(False);
    End Else If Hit(320,295,600,307) Then Begin
     View.Cull:=Not View.Cull;Changed(False);
    End Else If Hit(320,320,600,332) Then Begin
     View.Dither:=Not View.Dither;Changed(False);
    End;
   End;
  End;
  If Drag And ((MB And 1)<>0) And
   ((MX<>OldX) Or (MY<>OldY)) Then Begin
   View.RY:=Max(-3600,Min(3600,View.RY+(MX-OldX)*5));
   View.RX:=Max(-3600,Min(3600,View.RX+(MY-OldY)*5));
   OldX:=MX;OldY:=MY;Sync;Changed(False);
  End;
  If (MB And 1)=0 Then Drag:=False;Previous:=MB;
  If KeyPressed Then Begin
   K:=ReadKey;
   If K=#0 Then Begin
    Key:=ReadKey;Val(Texts[Field],V,Code);
    If Code=0 Then Begin
     If Key=#72 Then V:=V+1 Else If Key=#80 Then V:=V-1;
     Texts[Field]:=Decimal(V);Parse;ReplaceText:=True;
    End;
   End Else Case K Of
    #27:Done:=True;#13:Apply;
    #9:Begin
     Case Tab Of 0:Begin Field:=(Field+1) Mod 5;
      If PathMode And (Field=1) Then Field:=2;End;1:Begin
       If SelectionMode Then Begin Field:=Field+1;
        If Field>13 Then Begin Field:=6;
         If Region.Shape=0 Then Field:=10;
         If Region.Shape=1 Then Field:=1;
         If Region.Shape=2 Then Field:=14;
         If Region.Shape=3 Then Field:=15;End
        Else If Field<10 Then Field:=10;
       End Else Field:=5+(Field+1) Mod 2;
      End;
      2:Field:=7+(Field-6) Mod 3;End;
     ReplaceText:=True;Dirty:=True;
    End;
    #1:ReplaceText:=True;
    #8:If Not (PathMode And (Tab=1)) Then Begin
     If ReplaceText Then Texts[Field]:=''
     Else Delete(Texts[Field],Length(Texts[Field]),1);
     ReplaceText:=False;Parse;
    End;
    Else If (K In ['0'..'9','-','+','.',',']) And
     Not (PathMode And (Tab=1)) Then Begin
     If ReplaceText Then Texts[Field]:='';
     If Length(Texts[Field])<8 Then Texts[Field]:=Texts[Field]+K;
     ReplaceText:=False;Parse;
    End;
   End;
  End;
  Delay(10);
 Until Done;
 If Preview<>Nil Then FreeMem(Preview,LongInt(PW)*PH);ReleaseMesh(M);
 GetMouseStateLocal(MouseX,MouseY,MouseButtons);
 OldMouseButtons:=MouseButtons;Drawing:=False;HostClose;DrawFullUI;
End;

Procedure ExtrudeDialog;
Begin ExtrudeDialogFor(False,False);End;
Procedure ExtrudePathDialog;
Begin ExtrudeDialogFor(True,False);End;

Procedure ExtrudeSelectionDialog;
Begin ExtrudeDialogFor(False,True);End;

Procedure LayerMeshDialog;
Var O:TLayerMeshOptions;View:TMeshOptions;Stats:TLayerMeshStats;
 M:PMesh;Preview,Image:PByteArr;Texts:Array[0..12] Of String;
 X,Y,MX,MY,MB,Previous,Tab,Field,Display,PW,PH,IW,IH,OldX,OldY,
 Code,Target:Integer;Dirty,GeometryDirty,ViewDirty,ImageDirty,
 Done,Drag,ReplaceText,Valid:Boolean;
 Message,Error,S,T:String;K,Key:Char;Value:Double;
 Function Hit(L,T,R,B:Integer):Boolean;
 Begin Hit:=(MX>=X+L) And (MX<=X+R) And (MY>=Y+T) And (MY<=Y+B);End;
 Function Decimal(V:Double):String;
 Var T:String;
 Begin Str(V:0:3,T);Decimal:=T;End;
 Function Memory(N:LongInt):String;
 Var T:String;
 Begin
  If N>=1048576 Then Begin Str(N/1048576.0:0:2,T);T:=T+' Mo';End
  Else If N>=1024 Then Begin Str(N/1024.0:0:1,T);T:=T+' Ko';End
  Else T:=IntToStr(N)+' o';Memory:=T;
 End;
 Procedure Sync;
 Begin
  Texts[0]:=IntToStr(O.UCount);Texts[1]:=IntToStr(O.VCount);
  Texts[2]:=IntToStr(O.Amount);Texts[3]:=IntToStr(O.ZeroLevel);
  Texts[4]:=IntToStr(O.LowLevel);Texts[5]:=IntToStr(O.HighLevel);
  Texts[6]:=IntToStr(O.Gamma);Texts[7]:=IntToStr(O.Smooth);
  Texts[8]:=IntToStr(O.YScale);Texts[9]:=IntToStr(O.Base);
  Texts[10]:=Decimal(View.RX/10);Texts[11]:=Decimal(View.RY/10);
  Texts[12]:=Decimal(View.RZ/10);
 End;
 Procedure Changed(Geometry:Boolean);
 Begin
  GeometryDirty:=GeometryDirty Or Geometry;ImageDirty:=ImageDirty Or Geometry;
  ViewDirty:=True;Dirty:=True;Valid:=True;Message:='';
 End;
 Procedure Parse;
 Var Values:Array[0..12] Of Double;I,J,Minimum,Maximum:Integer;
 Begin
  Valid:=False;Dirty:=True;
  For J:=0 To 12 Do Begin
   T:=Texts[J];For I:=1 To Length(T) Do If T[I]=',' Then T[I]:='.';
   Val(T,Value,Code);
   Case J Of
    0:Begin Minimum:=8;Maximum:=128;End;
    1:Begin Minimum:=4;Maximum:=128;End;
    2:Begin Minimum:=0;Maximum:=200;End;
    3:Begin Minimum:=0;Maximum:=255;End;
    4:Begin Minimum:=0;Maximum:=254;End;
    5:Begin Minimum:=1;Maximum:=255;End;
    6:Begin Minimum:=25;Maximum:=400;End;
    7:Begin Minimum:=0;Maximum:=8;End;
    8:Begin Minimum:=10;Maximum:=400;End;
    9:Begin Minimum:=1;Maximum:=100;End;
    Else Begin Minimum:=-360;Maximum:=360;End;
   End;
   If (Code<>0) Or (Value<Minimum) Or (Value>Maximum) Or
    ((J<10) And (Abs(Value-Round(Value))>0.000001)) Then Begin
    Message:='Valeur hors limites ou nombre entier attendu.';Exit;
   End;Values[J]:=Value;
  End;
  If Values[4]>=Values[5] Then Begin
   Message:='Le niveau noir doit etre inferieur au niveau blanc.';Exit;End;
  O.UCount:=Round(Values[0]);O.VCount:=Round(Values[1]);
  O.Amount:=Round(Values[2]);O.ZeroLevel:=Round(Values[3]);
  O.LowLevel:=Round(Values[4]);O.HighLevel:=Round(Values[5]);
  O.Gamma:=Round(Values[6]);O.Smooth:=Round(Values[7]);
  O.YScale:=Round(Values[8]);O.Base:=Round(Values[9]);
  View.RX:=Round(Values[10]*10);View.RY:=Round(Values[11]*10);
  View.RZ:=Round(Values[12]*10);Changed(Field<10);
 End;
 Procedure Button(L,T,BW:Integer;Const Caption:String);
 Begin
  HostButton(X+L,Y+T,X+L+BW,Y+T+23,Caption,False);
 End;
 Procedure Check(T:Integer;Value:Boolean;Const Caption:String);
 Begin
  HostCheck(X+320,Y+T,Caption,Value);
 End;
 Procedure Edit(N,T:Integer;Const Caption:String);
 Begin
  SetColor(Black);OutTextXY(X+320,Y+T+8,Caption);
  FillRect(X+460,Y+T,X+600,Y+T+22,White);
  If Field=N Then SetColor(Blue) Else SetColor(DarkGray);
  Rectangle(X+460,Y+T,X+600,Y+T+22);SetColor(Black);
  OutTextXY(X+468,Y+T+8,Texts[N]);
 End;
 Procedure Draw;
 Var PX,PY,OX,OY,GX,GY,SW,SH:Integer;Color:Byte;H,A,Gray:Double;
 Begin
  If GeometryDirty And Valid Then Begin
   ReleaseMesh(M);
   If Not BuildLayerMesh(O,True,M,Stats,Error) Then Message:=Error;
   GeometryDirty:=False;
  End;
  If ViewDirty And Valid Then Begin
   If Preview<>Nil Then FreeMem(Preview,LongInt(PW)*PH);Preview:=Nil;
   If M<>Nil Then If Not RenderMesh(M,View,PW,PH,True,Preview) Then
    Message:='Apercu annule ou memoire insuffisante.';
   ViewDirty:=False;
  End;
  If ImageDirty And Valid And ((Display=1) Or (Display=2)) Then Begin
   If Image<>Nil Then FreeMem(Image,LongInt(IW)*IH);Image:=Nil;
   If (M<>Nil) Then Begin
    SW:=Stats.Bounds.R-Stats.Bounds.L+1;SH:=Stats.Bounds.B-Stats.Bounds.T+1;
    If LongInt(SW)*196>LongInt(SH)*280 Then Begin
     IW:=280;IH:=Max(1,Round(SH*280.0/SW));
    End Else Begin IH:=196;IW:=Max(1,Round(SW*196.0/SH));End;
    Image:=PByteArr(RotationAllocate(LongInt(IW)*IH));
    If Image<>Nil Then For PY:=0 To IH-1 Do For PX:=0 To IW-1 Do Begin
     GX:=Stats.Bounds.L+Min(SW-1,Trunc((PX+0.5)*SW/IW));
     GY:=Stats.Bounds.T+Min(SH-1,Trunc((PY+0.5)*SH/IH));
     If O.CompositeSource Then Color:=Composite(GX,GY)
     Else Color:=GetLayerPixel(ActiveLayer,GX,GY);
     If Display=2 Then Begin
      LayerMeshHeight(O,Stats.Bounds,(PX+0.5)/IW,(PY+0.5)/IH,H,A);
      Gray:=O.ZeroLevel/255.0;
      If O.Amount>0 Then Gray:=H*100/O.Amount+O.ZeroLevel/255.0;
      Gray:=MeshMax(0,MeshMin(1,Gray))*255;
      Color:=255;If A>=0.5 Then Color:=BlurPalette(Gray,Gray,Gray,
       PX,PY,View.Dither);
     End;Image^[LongInt(PY)*IW+PX]:=Color;
    End;
   End;
   ImageDirty:=False;
  End;
  HideMouseCursor;FillRect(X,Y,X+620,Y+440,LightGray);
  DrawBevel(X,Y,X+620,Y+440,True);
  FillRect(X+3,Y+3,X+617,Y+26,Blue);SetColor(White);
  OutTextXY(X+12,Y+10,'Maillage depuis calque - forme et carte de hauteur');
  Button(20,40,180,'1. Forme');Button(210,40,180,'2. Relief');
  Button(400,40,200,'3. Rendu');SetColor(Blue);
  Line(X+20+Tab*190,Y+65,X+195+Tab*190,Y+65);
  For PY:=0 To 195 Do For PX:=0 To 279 Do Begin
   Color:=White;If ((PX Div 10+PY Div 10) And 1)=0 Then Color:=LightGray;
   OX:=PX-(280-PW) Div 2;OY:=PY-(196-PH) Div 2;
   If (Display=0) And (Preview<>Nil) And (OX>=0) And (OY>=0) And
    (OX<PW) And (OY<PH) Then If Preview^[LongInt(OY)*PW+OX]<>255 Then
     Color:=Preview^[LongInt(OY)*PW+OX];
   OX:=PX-(280-IW) Div 2;OY:=PY-(196-IH) Div 2;
   If ((Display=1) Or (Display=2)) And (Image<>Nil) And (OX>=0) And
    (OY>=0) And (OX<IW) And (OY<IH) Then
     If Image^[LongInt(OY)*IW+OX]<>255 Then Color:=Image^[LongInt(OY)*IW+OX];
   PutPixel(X+20+PX,Y+82+PY,Color);
  End;
  SetColor(Black);Rectangle(X+19,Y+81,X+300,Y+278);
  If Display=3 Then Begin
   FillRect(X+21,Y+83,X+299,Y+276,White);SetColor(Black);
   OutTextXY(X+28,Y+94,'Source : '+
    IntToStr(Stats.Bounds.R-Stats.Bounds.L+1)+' x '+
    IntToStr(Stats.Bounds.B-Stats.Bounds.T+1));
   OutTextXY(X+28,Y+116,'Grille : '+Texts[0]+' x '+Texts[1]);
   OutTextXY(X+28,Y+138,'Sommets : '+IntToStr(Stats.Vertices));
   OutTextXY(X+28,Y+160,'Triangles : '+IntToStr(Stats.Triangles));
   OutTextXY(X+28,Y+182,'Relief : '+Decimal(Stats.MinHeight)+' / '+
    Decimal(Stats.MaxHeight));
   OutTextXY(X+28,Y+204,'Rayons limites : '+IntToStr(Stats.Clamped));
   S:='Surface ouverte';If Stats.Closed Then S:='Surface fermee';
   OutTextXY(X+28,Y+226,S);
   OutTextXY(X+28,Y+248,'Memoire : '+
    Memory((Stats.Vertices+Stats.Triangles)*12)+' / '+
    Memory(SizeOf(TMeshVertices)+SizeOf(TMeshTriangles)+SizeOf(TMesh)));
  End;
  SetColor(Black);OutTextXY(X+20,Y+292,IntToStr(Stats.Triangles)+
   ' triangles / '+IntToStr(Stats.Vertices)+' sommets');
  Case Display Of 0:S:='Vue 3D';1:S:='Image source';2:S:='Carte des hauteurs';
   3:S:='Informations';End;
  Button(20,312,280,'Apercu : '+S+' >');
  Button(20,343,132,'Vue de face');Button(168,343,132,'Vue adaptee');
  If Tab=0 Then Begin
   Case O.Shape Of 0:S:='Relief plan';1:S:='Cylindre';2:S:='Sphere';
    3:S:='Tore';End;Button(320,82,280,S+' >');
   Edit(0,115,'Grille U 8-128');Edit(1,148,'Grille V 4-128');
   Edit(8,181,'Echelle Y %');
   If (O.Shape=0) And O.Closed Then Edit(9,214,'Socle %');
   If O.Shape=0 Then Check(253,O.Closed,'Fermer avec un socle')
   Else If O.Shape=1 Then Check(253,O.Closed,'Fermer les extremites')
   Else Begin SetColor(Black);
    OutTextXY(X+320,Y+257,'Surface fermee automatiquement');End;
   If O.Shape=0 Then Check(278,O.Holes,'Decouper transparence')
   Else Begin SetColor(Black);
    OutTextXY(X+320,Y+282,'Rayons positifs et bornes');End;
   Check(303,O.SelectionOnly,'Limiter a la selection');
   Check(328,O.CompositeSource,'Source : calques visibles');
  End Else If Tab=1 Then Begin
   Edit(2,82,'Relief %');Edit(3,115,'Niveau zero');
   Edit(4,148,'Niveau noir');Edit(5,181,'Niveau blanc');
   Edit(6,214,'Gamma %');Edit(7,247,'Lissage px');
   Case O.Channel Of 0:S:='Luminosite';1:S:='Rouge';2:S:='Vert';
    3:S:='Bleu';4:S:='Transparence';End;
   Button(320,282,280,'Canal : '+S+' >');Check(319,O.Invert,'Inverser relief');
  End Else Begin
   Edit(10,82,'Rotation X deg');Edit(11,115,'Rotation Y deg');
   Edit(12,148,'Rotation Z deg');
   Button(320,192,280,'Matiere VGA : '+IntToStr(View.Color)+' >');
   S:='Orthographique';If View.Perspective Then S:='Perspective';
   Button(320,225,280,S+' >');
   Case View.Mode Of 0:S:='Solide';1:S:='Fil de fer';2:S:='Solide + fil';End;
   Button(320,258,280,S+' >');
   Check(295,View.Cull,'Masquer faces arriere');Check(320,View.Dither,
    'Tramage des couleurs');
  End;
  S:='Remplacer calque actif';If O.NewLayer Then S:='Nouveau calque 3D';
  Button(320,349,280,S);Button(20,379,132,'Reinitialiser');
  Button(168,379,132,'Aide');Button(320,379,132,'Annuler');
  Button(468,379,132,'Creer');SetColor(Black);
  OutTextXY(X+20,Y+413,'Geometrie en memoire. Matiere uniforme, sans texture.');
  If Message<>'' Then Begin SetColor(Red);
   OutTextXY(X+20,Y+429,Copy(Message,1,73));End;
  ShowMouseCursor;Dirty:=False;
 End;
 Procedure Apply;
 Begin
  Parse;If Not Valid Then Exit;
  If O.NewLayer And (LayerCount>=MAX_LAYERS) Then Begin
   Message:='Huit calques maximum : choisir Remplacer calque actif.';
   Dirty:=True;Exit;End;
  If GeometryDirty Then Draw;
  If M=Nil Then Exit;Target:=ActiveLayer;If O.NewLayer Then Target:=-1;
  If ImportMeshLayer(M,View,Target) Then Done:=True
  Else Begin Message:='Operation annulee ou memoire insuffisante.';
   Dirty:=True;End;
 End;
Begin
 ResetToolTip;MenuActive:=False;DefaultLayerMeshOptions(O);
 DefaultMeshOptions(View);View.Mode:=0;Sync;FillChar(Stats,SizeOf(Stats),0);
 M:=Nil;Preview:=Nil;Image:=Nil;IW:=0;IH:=0;
 X:=(ScreenWidth-620) Div 2;Y:=(ScreenHeight-440) Div 2;HostOpen(X,Y,620,440);
 If LongInt(ImgW)*196>LongInt(ImgH)*280 Then Begin
  PW:=280;PH:=Max(1,Round(ImgH*280.0/ImgW));
 End Else Begin PH:=196;PW:=Max(1,Round(ImgW*196.0/ImgH));End;
 Tab:=0;Field:=0;Display:=0;Message:='';ReplaceText:=True;
 Done:=False;Dirty:=True;GeometryDirty:=True;ViewDirty:=True;
 ImageDirty:=True;Drag:=False;Valid:=True;
 GetMouseStateLocal(MX,MY,Previous);
 Repeat
  If Dirty Then Draw;GetMouseStateLocal(MX,MY,MB);
  If ((MB And 1)<>0) And ((Previous And 1)=0) Then Begin
   If Hit(20,40,600,63) Then Begin
    Tab:=Min(2,(MX-X-20) Div 190);
    Case Tab Of 0:Field:=0;1:Field:=2;2:Field:=10;End;
    ReplaceText:=True;Dirty:=True;
   End Else If Hit(20,312,300,335) Then Begin
    Display:=(Display+1) Mod 4;ImageDirty:=True;Dirty:=True;
   End Else If Hit(20,343,152,366) Then Begin
    View.RX:=0;View.RY:=0;View.RZ:=0;Sync;Changed(False);
   End Else If Hit(168,343,300,366) Then Begin
    View.RX:=200;If O.Shape=3 Then View.RX:=600;
    View.RY:=-300;View.RZ:=0;Sync;Changed(False);
   End Else If Hit(320,349,600,372) Then Begin
    O.NewLayer:=Not O.NewLayer;Dirty:=True;
   End Else If Hit(20,379,152,402) Then Begin
    DefaultLayerMeshOptions(O);DefaultMeshOptions(View);View.Mode:=0;
    Sync;Changed(True);
   End Else If Hit(168,379,300,402) Then Begin
    ShowDialog('Maillage depuis calque',
     'Luminosite ou canal pour le relief. Socle et trous sont exclusifs.');
    Dirty:=True;GetMouseStateLocal(MX,MY,Previous);
   End Else If Hit(320,379,452,402) Then Done:=True
   Else If Hit(468,379,600,402) Then Apply
   Else If Hit(20,82,300,278) And (Display=0) Then Begin
    Drag:=True;OldX:=MX;OldY:=MY;
   End Else If Tab=0 Then Begin
    If Hit(320,82,600,105) Then Begin
     O.Shape:=(O.Shape+1) Mod 4;If O.Shape<>0 Then O.Holes:=False;
     View.RX:=200;If O.Shape=3 Then View.RX:=600;
     Sync;Changed(True);
    End Else If Hit(460,115,600,203) Then Begin
     Field:=Min(2,(MY-Y-115) Div 33);If Field=2 Then Field:=8;
     ReplaceText:=True;Dirty:=True;
    End Else If Hit(460,214,600,236) And (O.Shape=0) And O.Closed Then Begin
     Field:=9;ReplaceText:=True;Dirty:=True;
    End Else If Hit(320,253,600,265) And (O.Shape<2) Then Begin
     O.Closed:=Not O.Closed;If O.Closed Then O.Holes:=False;Changed(True);
    End Else If Hit(320,278,600,290) And (O.Shape=0) Then Begin
     O.Holes:=Not O.Holes;If O.Holes Then O.Closed:=False;Changed(True);
    End Else If Hit(320,303,600,315) Then Begin
     O.SelectionOnly:=Not O.SelectionOnly;Changed(True);
    End Else If Hit(320,328,600,340) Then Begin
     O.CompositeSource:=Not O.CompositeSource;Changed(True);
    End;
   End Else If Tab=1 Then Begin
    If Hit(460,82,600,269) Then Begin
     Field:=2+Min(5,(MY-Y-82) Div 33);ReplaceText:=True;Dirty:=True;
    End Else If Hit(320,282,600,305) Then Begin
     O.Channel:=(O.Channel+1) Mod 5;Changed(True);
    End Else If Hit(320,319,600,331) Then Begin
     O.Invert:=Not O.Invert;Changed(True);
    End;
   End Else Begin
    If Hit(460,82,600,170) Then Begin
     Field:=10+Min(2,(MY-Y-82) Div 33);ReplaceText:=True;Dirty:=True;
    End Else If Hit(320,192,600,215) Then Begin
     View.Color:=(View.Color+1) Mod 16;ImageDirty:=True;Changed(False);
    End Else If Hit(320,225,600,248) Then Begin
     View.Perspective:=Not View.Perspective;Changed(False);
    End Else If Hit(320,258,600,281) Then Begin
     View.Mode:=(View.Mode+1) Mod 3;Changed(False);
    End Else If Hit(320,295,600,307) Then Begin
     View.Cull:=Not View.Cull;Changed(False);
    End Else If Hit(320,320,600,332) Then Begin
     View.Dither:=Not View.Dither;ImageDirty:=True;Changed(False);
    End;
   End;
  End;
  If Drag And ((MB And 1)<>0) And
   ((MX<>OldX) Or (MY<>OldY)) Then Begin
   View.RY:=Max(-3600,Min(3600,View.RY+(MX-OldX)*5));
   View.RX:=Max(-3600,Min(3600,View.RX+(MY-OldY)*5));
   OldX:=MX;OldY:=MY;Sync;Changed(False);
  End;
  If (MB And 1)=0 Then Drag:=False;Previous:=MB;
  If KeyPressed Then Begin
   K:=ReadKey;
   If K=#0 Then Begin
    Key:=ReadKey;Val(Texts[Field],Value,Code);
    If Code=0 Then Begin
     If Key=#72 Then Value:=Value+1 Else If Key=#80 Then Value:=Value-1;
     If Field<10 Then Texts[Field]:=IntToStr(Round(Value))
     Else Texts[Field]:=Decimal(Value);Parse;ReplaceText:=True;
    End;
   End Else Case K Of
    #27:Done:=True;#13:Apply;
    #9:Begin
     Case Tab Of
      0:Case Field Of 0:Field:=1;1:Field:=8;
       8:If (O.Shape=0) And O.Closed Then Field:=9 Else Field:=0;
       Else Field:=0;End;
      1:Field:=2+(Field-1) Mod 6;
      2:Field:=10+(Field-9) Mod 3;
     End;ReplaceText:=True;Dirty:=True;
    End;
    #1:ReplaceText:=True;
    #8:Begin
     If ReplaceText Then Texts[Field]:=''
     Else Delete(Texts[Field],Length(Texts[Field]),1);
     ReplaceText:=False;Parse;
    End;
    Else If K In ['0'..'9','-','+','.',','] Then Begin
     If ReplaceText Then Texts[Field]:='';
     If Length(Texts[Field])<8 Then Texts[Field]:=Texts[Field]+K;
     ReplaceText:=False;Parse;
    End;
   End;
  End;
  Delay(10);
 Until Done;
 If Preview<>Nil Then FreeMem(Preview,LongInt(PW)*PH);
 If Image<>Nil Then FreeMem(Image,LongInt(IW)*IH);ReleaseMesh(M);
 GetMouseStateLocal(MouseX,MouseY,MouseButtons);
 OldMouseButtons:=MouseButtons;Drawing:=False;HostClose;DrawFullUI;
End;

{ OS2-Zero : Quitter demande confirmation si l'image a ete modifiee ;
  le menu Fenetre montre ou cache les panneaux (outils, calques,
  nuancier) et Affichage > Plein ecran les cache tous. }
Procedure QuitRequest;
Begin
 If ImageModified And Not TestMode Then
  If Not YesNoDialog('Quitter','L''image a '#130't'#130' modifi'#130'e. Quitter sans enregistrer ?')Then Exit;
 Running:=False;
End;

Procedure TogglePanels(K:Integer);
Begin
 Case K Of
  0:If ShowTools Or ShowLayers Or ShowColors Then Begin
     ShowTools:=False; ShowLayers:=False; ShowColors:=False;
    End
     Else Begin ShowTools:=True; ShowLayers:=True; ShowColors:=True; End;
  1:ShowTools:=Not ShowTools;
  2:ShowLayers:=Not ShowLayers;
  3:ShowColors:=Not ShowColors;
 End;
 If Client<>0 Then Layout;
End;


Procedure HandleMenuClick(MIdx, IIdx: Integer);
Begin
 MenuActive := False;
 DrawFullUI;
 Case MIdx Of
  MENU_FILE: Case IIdx Of
   0:  Begin NewImage; DrawFullUI; End;
   1:  Begin OpenFileAction; DrawFullUI; End;
   2:  Begin OpenAsAction; DrawFullUI; End;
   3:  Begin OpenRecentAction; DrawFullUI; End;
   5:  Begin CloseAction; DrawFullUI; End;
   6:  Begin CloseAllAction; DrawFullUI; End;
   7:  Begin RevertAction; DrawFullUI; End;
   9:  Begin SaveAction; DrawFullUI; End;
   10: Begin SaveAsAction; DrawFullUI; End;
   12: Begin ImportAction; DrawFullUI; End;
   13: Begin ExportAction; DrawFullUI; End;
   14: Begin GenerateAction; DrawFullUI; End;
   15: Begin ScriptsAction; DrawFullUI; End;
   16: Begin AutomateAction; DrawFullUI; End;
   18: Begin FileInfoAction; DrawFullUI; End;
   20: Begin PrintAction; DrawFullUI; End;
   21: Begin PrintOneCopyAction; DrawFullUI; End;
   23: QuitRequest;
  End;
  MENU_EDIT: Case IIdx Of
   0: Begin DoUndo; DrawFullUI; End;
   1: ShowDialog('Retablir', 'Refaire non implemente.');
   6: Begin ClearLayer(ActiveLayer, 255); ImageModified:=True; DrawFullUI; End;
  End;
  MENU_IMAGE: Case IIdx Of
   0: ImageSizeDialog;
   1: Begin RotateLayer90(True); DrawFullUI; End;
   2: Begin RotateLayer90(False); DrawFullUI; End;
   3: Begin FlipH; DrawFullUI; End;
   4: Begin FlipV; DrawFullUI; End;
   5: RotationDialog;
  End;
  MENU_LAYER: Case IIdx Of
   0: Begin NewLayerAction; DrawFullUI; End;
   1: Begin DuplicateLayerAction; DrawFullUI; End;
   2: Begin DeleteLayerAction; DrawFullUI; End;
   4: Begin FlattenLayers; DrawFullUI; End;
  End;
  MENU_SELECT: Case IIdx Of
   0: Begin SelectAll; DrawFullUI; End;
   1: Begin Deselect; DrawFullUI; End;
  End;
  MENU_FILTER: Case IIdx Of
   0: Begin FilterInvert; DrawFullUI; End;
   1: Begin FilterGray; DrawFullUI; End;
   2: Begin FilterBrighter; DrawFullUI; End;
   3: Begin FilterDarker; DrawFullUI; End;
   4: MotionBlurDialog;
   5: SharpenDialog;
  End;
  MENU_3D: Case IIdx Of
   0:MeshImportDialog(-1);
   1:MeshMergeDialog(False,False);
   2:MeshExportDialog;
   3:PanoramaDialog;
   4:SketchfabDialog;
   8:ExtrudeDialog;
   9:ExtrudePathDialog;
   10:ExtrudeSelectionDialog;
   11:LayerMeshDialog;
   13:MeshMergeDialog(True,False);
   14:MeshMergeDialog(True,True);
   15:GroundDialog(False);
   16:GroundDialog(True);
   18:TilePaintingDialog;
   19:UVDialog;
   20:PaintFalloffDialog;
   21:PaintSystemDialog(False,False);
   22:PaintSystemDialog(True,False);
   23:PaintableDialog;
   24:PaintSystemDialog(False,True);
   26:SplitExtrusionDialog;
   27:SceneCutDialog;
   28:PrintUnionDialog;
   29:SimplifyMeshDialog;
   30:MeshFaceDialog;
   31:TraceMeshDialog;
   34:RenderFileDialog;
   35:SketchBrushDialog;
   37:PrintConfigDialog(False);
   38:PrintConfigDialog(True);
   33:If Layers[ActiveLayer].Mesh<>Nil Then MeshImportDialog(ActiveLayer)
    Else ShowDialog('3D','Le calque actif ne contient pas de geometrie 3D.');
   Else ShowDialog('3D','Cette autre commande 3D n''est pas implementee.');
  End;
  MENU_VIEW: Case IIdx Of
   0: Begin If ZoomLevel<400 Then ZoomLevel := ZoomLevel + 50; DrawFullUI; End;
   1: Begin If ZoomLevel>50 Then ZoomLevel := ZoomLevel - 50; DrawFullUI; End;
   2: Begin ZoomLevel := 100; DrawFullUI; End;
   3: TogglePanels(0);
  End;
  MENU_WINDOW: TogglePanels(IIdx+1);
  MENU_HELP: Case IIdx Of
   0: ShowDialog('A propos', PROGRAM_NAME + ' pour OS2-Zero' + #13#10 +
       'D''apr'#138's PSP.PAS du d'#130'p'#147't CloneDRAW' + #13#10 +
       'Auteur : Sylvain Maltais' + #13#10 +
       'Licence : MIT' + #13#10 +
       'Version : 1.0' + #13#10 +
       'Date de conception : 2026');
   1: ShowDialog('Raccourcis', 'V/M/B/E/G/K/T/Z - Outils. Ctrl+S/O/N/Z.');
  End;
 End;
End;

{ ============================================================
   Gestion souris : clic/drag/release
  ============================================================ }

Procedure RubberBandDraw(X1, Y1, X2, Y2, ToolKind: Integer);
Var L, T, R, B, CX, CY, RX, RY: Integer;
Begin
 SetWriteMode(XORPut);
 SetLineStyle(DottedLn, 0, NormWidth);
 SetColor(White);
 Case ToolKind Of
  TOOL_LINE: Line(X1, Y1, X2, Y2);
  TOOL_RECT, TOOL_SHAPE, TOOL_MARQUEE: Begin
   L := Min(X1, X2); T := Min(Y1, Y2);
   R := Max(X1, X2); B := Max(Y1, Y2);
   Rectangle(L, T, R, B);
  End;
  TOOL_ELLIPSE: Begin
   CX := (X1 + X2) Div 2; CY := (Y1 + Y2) Div 2;
   RX := Abs(X2 - X1) Div 2; RY := Abs(Y2 - Y1) Div 2;
   If RX < 1 Then RX := 1;
   If RY < 1 Then RY := 1;
   Ellipse(CX, CY, 0, 360, RX, RY);
  End;
 End;
 SetWriteMode(NormalPut);
 SetLineStyle(SolidLn, 0, NormWidth);
End;

Procedure ClearRubberBand;
Begin
 If Not PreviewActive Then Exit;
 HideMouseCursor;
 RubberBandDraw(PrevX1, PrevY1, PrevX2, PrevY2, PrevTool);
 ShowMouseCursor;
 PreviewActive := False;
End;

Procedure HandleCanvasPress(SX, SY: Integer);
Var IX,IY,N:Integer;
Begin
 If Not ScreenToImg(SX, SY, IX, IY) Then Exit;
 StartX := IX; StartY := IY;
 EndX := IX; EndY := IY;
 Drawing := True;
 Case CurrentTool Of
  TOOL_PEN:Begin
   Drawing:=False;
   If Not WorkingPath.Closed Then Begin
    N:=NearestWorkingPoint(IX,IY);
    If (N=0) And (WorkingPath.Count>=3) Then WorkingPath.Closed:=True
    Else If WorkingPath.Count<128 Then Begin
     N:=WorkingPath.Count;Inc(WorkingPath.Count);
     WorkingPath.Points[N].X:=IX/ImgW;
     WorkingPath.Points[N].Y:=IY/ImgH;
    End;
   End;
   RefreshCanvas;
  End;
  TOOL_PATHSEL:Begin
   WorkingPathSelected:=NearestWorkingPoint(IX,IY);
   Drawing:=WorkingPathSelected>=0;
  End;
  TOOL_PENCIL: Begin PushUndo; DrawWithPencil(IX, IY, FgColor); End;
  TOOL_BRUSH: Begin PushUndo; DrawWithBrush(IX, IY, FgColor); End;
  TOOL_ERASER: Begin PushUndo; EraseAt(IX, IY); End;
  TOOL_FILL: Begin PushUndo; FloodFill(IX, IY, FgColor); RefreshCanvas; End;
  TOOL_PICKER: Begin
   FgColor := Composite(IX, IY);
   If FgColor=255 Then FgColor := White;
   DrawColorSwatchBox; DrawOptionsBar;
   Drawing := False;
  End;
  TOOL_ZOOM: Begin
   If ZoomLevel<400 Then ZoomLevel := ZoomLevel + 50;
   DrawFullUI;
   Drawing := False;
  End;
  TOOL_LINE, TOOL_RECT, TOOL_ELLIPSE, TOOL_SHAPE, TOOL_MARQUEE: Begin
   PushUndo;
   PreviewActive := False;
  End;
 End;
End;

Procedure HandleCanvasDrag(SX, SY: Integer);
Var IX, IY, SX1, SY1, SX2, SY2: Integer;
Begin
 If Not Drawing Then Exit;
 If Not ScreenToImg(SX, SY, IX, IY) Then Exit;
 EndX := IX; EndY := IY;
 HideMouseCursor;
 BatchDrawing := True;
 Case CurrentTool Of
  TOOL_PATHSEL:If (WorkingPathSelected>=0) And
   (WorkingPathSelected<WorkingPath.Count) Then Begin
   WorkingPath.Points[WorkingPathSelected].X:=IX/ImgW;
   WorkingPath.Points[WorkingPathSelected].Y:=IY/ImgH;DrawCanvasArea;
  End;
  TOOL_PENCIL: Begin
   ImgLine(StartX, StartY, IX, IY, FgColor);
   StartX := IX; StartY := IY;
  End;
  TOOL_BRUSH: Begin
   DrawWithBrush(IX, IY, FgColor);
   ImgLine(StartX, StartY, IX, IY, FgColor);
   StartX := IX; StartY := IY;
  End;
  TOOL_ERASER: Begin
   EraseAt(IX, IY);
   StartX := IX; StartY := IY;
  End;
  TOOL_LINE, TOOL_RECT, TOOL_ELLIPSE, TOOL_SHAPE, TOOL_MARQUEE: Begin
   If PreviewActive Then
    RubberBandDraw(PrevX1, PrevY1, PrevX2, PrevY2, PrevTool);
   ImgToScreen(StartX, StartY, SX1, SY1);
   ImgToScreen(IX, IY, SX2, SY2);
   RubberBandDraw(SX1, SY1, SX2, SY2, CurrentTool);
   PrevX1 := SX1; PrevY1 := SY1;
   PrevX2 := SX2; PrevY2 := SY2;
   PrevTool := CurrentTool;
   PreviewActive := True;
  End;
 End;
 BatchDrawing := False;
 ShowMouseCursor;
 DrawStatusBar;
End;

Procedure HandleCanvasRelease(SX, SY: Integer);
Var IX, IY: Integer;
Begin
 If Not Drawing Then Exit;
 If ScreenToImg(SX, SY, IX, IY) Then Begin EndX := IX; EndY := IY; End;
 ClearRubberBand;
 HideMouseCursor;
 BatchDrawing := True;
 Case CurrentTool Of
  TOOL_LINE: ImgLine(StartX, StartY, EndX, EndY, FgColor);
  TOOL_RECT: ImgRect(StartX, StartY, EndX, EndY, FgColor, False);
  TOOL_SHAPE: ImgRect(StartX, StartY, EndX, EndY, FgColor, True);
  TOOL_ELLIPSE: ImgEllipse((StartX+EndX) Div 2, (StartY+EndY) Div 2,
                            Abs(EndX-StartX) Div 2, Abs(EndY-StartY) Div 2, FgColor);
  TOOL_MARQUEE: Begin
   SelectionActive := True;
   SelectionRect.L := Min(StartX, EndX);
   SelectionRect.T := Min(StartY, EndY);
   SelectionRect.R := Max(StartX, EndX);
   SelectionRect.B := Max(StartY, EndY);
  End;
 End;
 BatchDrawing := False;
 ShowMouseCursor;
 Drawing := False;
 DrawStatusBar;
End;

{ OS2-Zero : la barre de menus, la boite a outils, le panneau des calques
  et le nuancier sont des controles de PM ; un clic dans la fenetre de
  la zone de travail ne concerne que l'image. Le clic droit ouvre le menu
  contextuel de PM. }
Procedure HandleClick(MX, MY: Integer);
Begin
 StatusMsg:='';
 If (MX>=CanvasX) And (MY>=CanvasY) And
    (MX<CanvasX+CanvasW) And (MY<CanvasY+CanvasH) Then
  HandleCanvasPress(MX, MY);
End;

Procedure HandleMouseEvent;
Var LB,OldLB,RB,OldRB:Boolean;
Begin
 OldMouseX := MouseX;
 OldMouseY := MouseY;
 OldMouseButtons := MouseButtons;
 GetMouseStateLocal(MouseX, MouseY, MouseButtons);
 LB := (MouseButtons And 1)<>0;
 OldLB := (OldMouseButtons And 1)<>0;
 RB := (MouseButtons And 2)<>0;
 OldRB := (OldMouseButtons And 2)<>0;
 If LB And Not OldLB Then HandleClick(MouseX, MouseY)
 Else If LB And OldLB Then HandleCanvasDrag(MouseX, MouseY)
 Else If OldLB And Not LB Then HandleCanvasRelease(MouseX, MouseY);
 If RB And Not OldRB And Not LB And Not Drawing Then ShowPopup(MouseX, MouseY);
 If (MouseX<>OldMouseX) Or (MouseY<>OldMouseY) Then DrawStatusBar;
End;


{ ============================================================
   Clavier
  ============================================================ }

Procedure HandleKey(Ch: Char);
Var Tmp:Byte;OldTool:Integer;
Begin
 OldTool:=CurrentTool;
 Case UpCase(Ch) Of
  'V': Begin CurrentTool := TOOL_MOVE;    DrawToolbar; DrawOptionsBar; End;
  'M': Begin CurrentTool := TOOL_MARQUEE; DrawToolbar; DrawOptionsBar; End;
  'L': Begin CurrentTool := TOOL_LASSO;   DrawToolbar; DrawOptionsBar; End;
  'W': Begin CurrentTool := TOOL_WAND;    DrawToolbar; DrawOptionsBar; End;
  'C': Begin CurrentTool := TOOL_CROP;    DrawToolbar; DrawOptionsBar; End;
  'I': Begin CurrentTool := TOOL_PICKER;  DrawToolbar; DrawOptionsBar; End;
  'B': Begin CurrentTool := TOOL_BRUSH;   DrawToolbar; DrawOptionsBar; End;
  'S': Begin CurrentTool := TOOL_STAMP;   DrawToolbar; DrawOptionsBar; End;
  'Y': Begin CurrentTool := TOOL_HISTBR;  DrawToolbar; DrawOptionsBar; End;
  'E': Begin CurrentTool := TOOL_ERASER;  DrawToolbar; DrawOptionsBar; End;
  'G': Begin CurrentTool := TOOL_GRAD;    DrawToolbar; DrawOptionsBar; End;
  'K': Begin CurrentTool := TOOL_FILL;    DrawToolbar; DrawOptionsBar; End;
  'R': Begin CurrentTool := TOOL_BLUR;    DrawToolbar; DrawOptionsBar; End;
  'O': Begin CurrentTool := TOOL_BURN;    DrawToolbar; DrawOptionsBar; End;
  'P': Begin CurrentTool := TOOL_PEN;     DrawToolbar; DrawOptionsBar; End;
  'T': Begin CurrentTool := TOOL_TEXT;    DrawToolbar; DrawOptionsBar; End;
  'A': Begin CurrentTool := TOOL_PATHSEL; DrawToolbar; DrawOptionsBar; End;
  'U': Begin CurrentTool := TOOL_SHAPE;   DrawToolbar; DrawOptionsBar; End;
  'H': Begin CurrentTool := TOOL_HAND;    DrawToolbar; DrawOptionsBar; End;
  'Z': Begin CurrentTool := TOOL_ZOOM;    DrawToolbar; DrawOptionsBar; End;
  'N': Begin CurrentTool := TOOL_PENCIL;  DrawToolbar; DrawOptionsBar; End;
  '[': Begin If BrushSize>1  Then Dec(BrushSize); DrawOptionsBar; End;
  ']': Begin If BrushSize<32 Then Inc(BrushSize); DrawOptionsBar; End;
  '+', '=': Begin If ZoomLevel<400 Then Begin ZoomLevel:=ZoomLevel+50; DrawFullUI; End; End;
  '-': Begin If ZoomLevel>50 Then Begin ZoomLevel:=ZoomLevel-50; DrawFullUI; End; End;
  'X': Begin Tmp := FgColor; FgColor := BgColor; BgColor := Tmp; DrawColorSwatchBox; End;
  'D': Begin FgColor := Black; BgColor := White; DrawColorSwatchBox; End;
 End;
 If (OldTool<>CurrentTool) And
  ((OldTool In [TOOL_PEN,TOOL_PATHSEL]) Or
   (CurrentTool In [TOOL_PEN,TOOL_PATHSEL])) Then RefreshCanvas;
End;

{ OS2-Zero : les touches de la version DOS, sans sa barre de menus
  dessinee (F10 et Alt ouvrent la barre de menus de PM) ; Echap ne quitte
  plus le programme (menu Fichier > Quitter, Ctrl+Q). }
Procedure HandleKeyboardEvent;
Var Ch, Ch2: Char;
Begin
 If Not KeyPressed Then Exit;
 Ch := ReadKey;
 If Ch=#0 Then Begin
  Ch2 := ReadKey;
  Case Ch2 Of
   #59: ShowDialog('Aide', 'V/M/B/E/G/K - Outils. [ ] - Taille pinceau. + - Zoom.');
   #134: Begin RevertAction; DrawFullUI; End;              { F12 }
  End;
  Exit;
 End;
 Case Ch Of
  #27: StatusMsg:='';
  #8:If CurrentTool In [TOOL_PEN,TOOL_PATHSEL] Then Begin
   If WorkingPath.Count>0 Then Dec(WorkingPath.Count);
   WorkingPath.Closed:=False;RefreshCanvas;
  End;
  #13: Begin
   If (CurrentTool=TOOL_PEN) And (WorkingPath.Count>=3) Then Begin
    WorkingPath.Closed:=True;RefreshCanvas;
   End;
  End;
  #14: Begin NewImage; DrawFullUI; End;                    { Ctrl+N }
  #15: Begin OpenFileAction; DrawFullUI; End;              { Ctrl+O }
  #19: Begin SaveAction; DrawFullUI; End;                  { Ctrl+S }
  #23: Begin CloseAction; DrawFullUI; End;                 { Ctrl+W }
  #16: Begin PrintAction; DrawFullUI; End;                 { Ctrl+P }
  #17: QuitRequest;                                        { Ctrl+Q }
  #26: Begin DoUndo; DrawFullUI; End;                      { Ctrl+Z }
  #25: ShowDialog('R'#130'tablir', 'Refaire non impl'#130'ment'#130'.');  { Ctrl+Y }
  #24: ShowDialog('Couper', 'Couper non impl'#130'ment'#130'.');     { Ctrl+X }
  #3:  ShowDialog('Copier', 'Copier non impl'#130'ment'#130'.');     { Ctrl+C }
  #22: ShowDialog('Coller', 'Coller non impl'#130'ment'#130'.');     { Ctrl+V }
  #1:  Begin SelectAll; DrawFullUI; End;                   { Ctrl+A }
  #4:  Begin Deselect; DrawFullUI; End;                    { Ctrl+D }
  Else HandleKey(Ch);
 End;
End;

{ ------------------------------------------------------------------ }
{ OS2-Zero : commandes de la file (menus, boutons, liste des calques)  }
{ ------------------------------------------------------------------ }

Procedure ChooseTool(T:Integer);
Var OldTool:Integer;
Begin
 If(T<0)or(T>=MAX_TOOLS)Then Exit;
 OldTool:=CurrentTool;
 CurrentTool:=T;
 If(OldTool In [TOOL_PEN,TOOL_PATHSEL])Or(CurrentTool In [TOOL_PEN,TOOL_PATHSEL])Then RefreshCanvas;
 RefreshControls;
End;

{ champ 0 : taille du pinceau (1 a 32) ; champ 1 : zoom (25 a 800 %) }
Procedure ApplyField(I:Integer);
Var S:String;
    V,C:Integer;
Begin
 If(I<0)or(I>1)Then Begin RefreshControls; Exit; End;
 S:=WinText(EfH[I]);
 While(S<>'')and(S[1]=' ')Do Delete(S,1,1);
 While(S<>'')and((S[Length(S)]=' ')or(S[Length(S)]='%'))Do Delete(S,Length(S),1);
 EfShown[I]:='?';
 Val(S,V,C);
 If C<>0 Then Begin
  StatusMsg:='Valeur incorrecte : '+S;
  RefreshControls;
  Exit;
 End;
 If I=0 Then Begin
  If V<1 Then V:=1;
  If V>32 Then V:=32;
  BrushSize:=V;
  RefreshControls;
 End
  Else Begin
   If V<25 Then V:=25;
   If V>800 Then V:=800;
   ZoomLevel:=V;
   DrawFullUI;
  End;
End;

Procedure RenameLayer;
Var S:String;
Begin
 If(ActiveLayer<0)or(ActiveLayer>=LayerCount)Then Exit;
 S:=Layers[ActiveLayer].Name;
 If PromptStr('Renommer le calque','Nom du calque (20 caract'#138'res au plus) :',S)Then
  If S<>'' Then Begin
   Layers[ActiveLayer].Name:=Copy(S,1,20);
   ImageModified:=True;
  End;
 DrawFullUI;
End;

Procedure RunCmd(C:LongInt);
Var T:Byte;
Begin
 If C=-1 Then Begin Running:=False; Exit; End;
 If(C>=CMD_MENU0)and(C<CMD_MENU0+NUM_MENUS*100)Then Begin
  C:=C-CMD_MENU0;
  If Not MenuEnabled(C Div 100,C Mod 100)Then Exit;
  HandleMenuClick(C Div 100,C Mod 100);
  RefreshControls;
  Exit;
 End;
 If(C>=CMD_TOOL0)and(C<CMD_TOOL0+MAX_TOOLS)Then Begin ChooseTool(C-CMD_TOOL0); Exit; End;
 If(C>=CMD_EF0)and(C<CMD_EF0+10)Then Begin ApplyField(C-CMD_EF0); Exit; End;
 If(C>=CMD_LAYSEL)and(C<CMD_LAYSEL+MAX_LAYERS)Then Begin
  C:=C-CMD_LAYSEL;
  If(C<LayerCount)and(C<>ActiveLayer)Then Begin ActiveLayer:=C; RefreshControls; End;
  Exit;
 End;
 If(C>=CMD_LAYTOG)and(C<CMD_LAYTOG+MAX_LAYERS)Then Begin
  C:=C-CMD_LAYTOG;
  If C<LayerCount Then Begin
   Layers[C].Visible:=Not Layers[C].Visible;
   ImageModified:=True;
   DrawFullUI;
  End;
  Exit;
 End;
 If(C>=CMD_FG)and(C<CMD_FG+16)Then Begin FgColor:=Swatches[C-CMD_FG]; RefreshControls; Exit; End;
 If(C>=CMD_BG)and(C<CMD_BG+16)Then Begin BgColor:=Swatches[C-CMD_BG]; RefreshControls; Exit; End;
 Case C Of
  CMD_SZDN:Begin If BrushSize>1 Then Dec(BrushSize); RefreshControls; End;
  CMD_SZUP:Begin If BrushSize<32 Then Inc(BrushSize); RefreshControls; End;
  CMD_ZMDN:HandleMenuClick(MENU_VIEW,1);
  CMD_ZMUP:HandleMenuClick(MENU_VIEW,0);
  CMD_Z100:HandleMenuClick(MENU_VIEW,2);
  CMD_LNEW:HandleMenuClick(MENU_LAYER,0);
  CMD_LDUP:HandleMenuClick(MENU_LAYER,1);
  CMD_LDEL:HandleMenuClick(MENU_LAYER,2);
  CMD_LFLAT:HandleMenuClick(MENU_LAYER,4);
  CMD_LREN:RenameLayer;
  CMD_LVIS:If(ActiveLayer>=0)and(ActiveLayer<LayerCount)Then Begin
   Layers[ActiveLayer].Visible:=Not Layers[ActiveLayer].Visible;
   ImageModified:=True;
   DrawFullUI;
  End;
  CMD_SWAP:Begin T:=FgColor; FgColor:=BgColor; BgColor:=T; RefreshControls; End;
  CMD_DEFC:Begin FgColor:=Black; BgColor:=White; RefreshControls; End;
 End;
 RefreshControls;
End;

{ ============================================================
   Initialisation / Main loop
  ============================================================ }

Procedure InitState;
Var I: Integer;
Begin
 InitMenus;
 InitTools;
 ToolTipVisible:=False;ToolTipCandidate:=-1;ToolTipStarted:=0;
 InitSwatches;
 For I:=0 To MAX_LAYERS-1 Do Begin
  Layers[I].Used := False;
  Layers[I].Pixels := Nil;
 End;
 For I:=0 To MAX_UNDO_LEVELS-1 Do Begin
  UndoBuffers[I]:=Nil;RotationUndo[I]:=Nil;UndoSizes[I]:=0;
 End;
 UndoCount := 0;
 ImgW := 400; ImgH := 300;ImageDPI:=72;
 AllocLayer(0, 'Arriere-plan', False);
 LayerCount := 1;
 ActiveLayer := 0;
 ZoomLevel := 100;
 CurrentTool := TOOL_BRUSH;
 BrushSize := 4;
 FgColor := Black;
 BgColor := White;
 ImageModified := False;
 CurrentFileName := '';
 Running := True;
 MenuActive := False;
 ActiveMenu := -1;
 ActiveMenuItem := -1;
 SelectionActive := False;
 Drawing := False;
 MouseX := 0; MouseY := 0; MouseButtons := 0;
 OldMouseX := 0; OldMouseY := 0; OldMouseButtons := 0;
 ShowTools:=True; ShowLayers:=True; ShowColors:=True;
 StatusMsg:='';
End;

{ image en memoire de la taille de l'ecran (aussi sans PM, pour /TEST) }
Procedure InitBuffers(Sw,Sh:LongInt);
Begin
 If Sw<640 Then Sw:=640;
 If Sh<480 Then Sh:=480;
 FbMaxW:=Sw; FbMaxH:=Sh;
 GetMem(Fb,FbMaxW*FbMaxH);
 FillChar(Fb^,FbMaxW*FbMaxH,UI_BG_DARK);
 FbW:=FbMaxW; FbH:=FbMaxH;
 ScreenWidth:=640; ScreenHeight:=480;
 InitBmi;
 TargetMain;
 SetLineStyle(SolidLn,0,NormWidth);
 SetWriteMode(CopyPut);
 SetTextStyle(DefaultFont,HorizDir,1);
 DirtyX1:=-1;
 CanvasX:=4; CanvasY:=4; CanvasW:=FbW-8; CanvasH:=FbH-8;
End;

Procedure Initialize;
Var Fl,Sw,Sh:LongInt;
    Rc:Array[0..3] of LongInt;
Begin
 Hab:=WinInitialize(0);
 Hmq:=WinCreateMsgQueue(Hab,256);
 Sw:=WinQuerySysValue(HWND_DESKTOP,20);
 Sh:=WinQuerySysValue(HWND_DESKTOP,21);
 InitBuffers(Sw,Sh);
 InitMouseDriver;
 InitState;
 Dummy:=WinRegisterClass(Hab,OsZ('PSPMAIN'),LongInt(@ClientProc),0,0);
 Dummy:=WinRegisterClass(Hab,OsZ('PSPCANV'),LongInt(@CanvasProc),0,0);
 Dummy:=WinRegisterClass(Hab,OsZ('PSPPAL'),LongInt(@PalProc),0,0);
 Fl:=FCF_TITLEBAR Or FCF_SYSMENU Or FCF_SIZEBORDER Or FCF_MINBUTTON Or FCF_MAXBUTTON Or FCF_TASKLIST;
 Client:=0;
 Frame:=WinCreateStdWindow(HWND_DESKTOP,0,LongInt(@Fl),OsZ('PSPMAIN'),OsZ2('PhotoEditor'),0,0,0,
   LongInt(@Client));
 BuildMenuBar;
 Dummy:=WinCreateMenu(Frame,LongInt(@MenuT));
 CreateControls;
 Dummy:=WinSetWindowPos(Frame,HWND_TOP,0,0,Sw,Sh,SWP_SIZE Or SWP_MOVE Or SWP_ZORDER Or SWP_SHOW Or SWP_ACTIVATE);
 Dummy:=WinQueryWindowRect(Client,LongInt(@Rc));
 CW:=Rc[2]; CH:=Rc[3];
 Layout;
 Dummy:=WinSetFocus(HWND_DESKTOP,Canv);
 DrawFullUI;
End;

Procedure Cleanup;
Var I: Integer;
Begin
 While HostDepth>0 Do HostClose;
 For I:=0 To MAX_LAYERS-1 Do If Layers[I].Used Then FreeLayer(I);
 ClearUndoHistory;
 If Frame<>0 Then Dummy:=WinDestroyWindow(Frame);
End;

Procedure MainLoop;
Var C:LongInt;
Begin
 While Running Do Begin
  { une boite hote restee ouverte (sortie anticipee) est fermee ici }
  If HostDepth>0 Then Begin
   While HostDepth>0 Do HostClose;
   DrawFullUI;
  End;
  HandleMouseEvent;
  While KeyPressed And Running Do HandleKeyboardEvent;
  While Running And Not Drawing And CmdPop(C) Do RunCmd(C);
  FlushScreen;
  If(MouseButtons=0)and(CmdH=CmdT)and(KeyH=KeyT)Then Dummy:=DosSleep(8);
 End;
End;


{ ------------------------------------------------------------------ }
{ Essais (/TEST, resultats sur le port serie COM1)                    }
{ ------------------------------------------------------------------ }

Var
 TOk:Integer;
 TDir:String;

Procedure TCheck(N:Integer;Const Name:String;Ok:Boolean;Const Info:String);
Begin
 If Ok Then Begin
  Inc(TOk);
  LogCom('TEST'+IntToStr(N)+' '+Name+' : OK '+Info);
 End
  Else LogCom('TEST'+IntToStr(N)+' '+Name+' : ECHEC '+Info);
End;

Function TFileSize(Const N:String):LongInt;
Var F:File;
Begin
 TFileSize:=-1;
 Assign(F,N);
 {$I-}Reset(F,1);{$I+}
 If IOResult<>0 Then Exit;
 TFileSize:=FileSize(F);
 Close(F);
End;

Procedure TErase(Const N:String);
Var F:File;
Begin
 Assign(F,N);
 {$I-}Erase(F);{$I+}
 If IOResult<>0 Then ;
End;

{ image d'essai : fond blanc, rectangle rouge plein, ligne bleue, ellipse
  verte, zone fermee remplie en jaune }
Procedure TPaint;
Begin
 ClearLayer(0,White);
 ImgRect(20,20,120,90,Red,True);
 ImgLine(0,150,199,150,Blue);
 ImgEllipse(150,60,30,20,Green);
 ImgRect(30,110,90,140,Black,False);
 FloodFill(60,125,Yellow);
End;

Procedure RunTests;
Var F:File;
    S,Err:String;
    I,N,X,Y,W0,H0,LC:Integer;
    Ok:Boolean;
    V:Byte;
    Sum:LongInt;
    O:TBlurOptions;
    P:TSharpenOptions;
    E:TExtrudeOptions;
    MV:TMeshOptions;
Begin
 TestMode:=True;
 TOk:=0;
 LogCom('PSP /TEST : PhotoEditor');
 { repertoire d'essai : le disque virtuel D: s'il existe, sinon le repertoire courant }
 TDir:='D:\';
 Assign(F,TDir+'PSPTEST.TMP');
 {$I-}Rewrite(F,1);{$I+}
 If IOResult=0 Then Begin Close(F); TErase(TDir+'PSPTEST.TMP'); End
  Else TDir:='';
 InitBuffers(640,480);
 FbW:=480; FbH:=400;
 TargetMain;
 InitState;
 ImgW:=200; ImgH:=160;
 FreeLayer(0);
 AllocLayer(0,'Arriere-plan',False);

 { TEST1 : outils de dessin (rectangle, ligne, ellipse, pot de peinture) }
 TPaint;
 Ok:=(GetLayerPixel(0,50,50)=Red)and(GetLayerPixel(0,100,150)=Blue)and
     (GetLayerPixel(0,60,125)=Yellow)and(GetLayerPixel(0,30,125)=Black)and
     (GetLayerPixel(0,180,10)=White);
 N:=0;
 For Y:=0 To ImgH-1 Do For X:=0 To ImgW-1 Do If GetLayerPixel(0,X,Y)=Green Then Inc(N);
 Ok:=Ok and(N>100);
 TCheck(1,'dessin',Ok,IntToStr(N)+' points de l''ellipse');

 { TEST2 : calques (nouveau, dupliquer, composition, aplatir, supprimer) }
 NewLayerAction;
 SetLayerPixel(ActiveLayer,5,5,Magenta);
 DuplicateLayerAction;
 LC:=LayerCount;
 Ok:=(LC=3)and(Composite(5,5)=Magenta)and(Composite(50,50)=Red)and(Composite(6,6)=White);
 Layers[2].Visible:=False; Layers[1].Visible:=False;
 Ok:=Ok and(Composite(5,5)=White);
 Layers[1].Visible:=True;
 DeleteLayerAction;
 Ok:=Ok and(LayerCount=2);
 FlattenLayers;
 Ok:=Ok and(LayerCount=1)and(GetLayerPixel(0,5,5)=Magenta)and(GetLayerPixel(0,50,50)=Red);
 TCheck(2,'calques',Ok,IntToStr(LC)+' calques puis 1');

 { TEST3 : fichiers (BMP, PSD, TGA, PPM ecrits ; BMP et PSD relus) }
 TPaint;
 Ok:=SaveBMP24(TDir+'PSPT.BMP')and SavePSD(TDir+'PSPT.PSD')and
     SaveTGA24(TDir+'PSPT.TGA')and SavePPM(TDir+'PSPT.PPM');
 S:=IntToStr(TFileSize(TDir+'PSPT.BMP'))+' '+IntToStr(TFileSize(TDir+'PSPT.PSD'))+' '+
    IntToStr(TFileSize(TDir+'PSPT.TGA'))+' '+IntToStr(TFileSize(TDir+'PSPT.PPM'));
 Ok:=Ok and(TFileSize(TDir+'PSPT.TGA')>=200*160*3)and(TFileSize(TDir+'PSPT.PPM')>=200*160*3);
 ClearLayer(0,White);
 Ok:=Ok and LoadFileByExt(TDir+'PSPT.BMP',Err);
 Ok:=Ok and(ImgW=200)and(ImgH=160)and(GetLayerPixel(0,50,50)=Red)and(GetLayerPixel(0,60,125)=Yellow);
 Ok:=Ok and LoadFileByExt(TDir+'PSPT.PSD',Err);
 Ok:=Ok and(ImgW=200)and(ImgH=160)and(Composite(50,50)=Red)and(Composite(100,150)=Blue);
 TErase(TDir+'PSPT.BMP'); TErase(TDir+'PSPT.PSD'); TErase(TDir+'PSPT.TGA'); TErase(TDir+'PSPT.PPM');
 TCheck(3,'fichiers',Ok,S+' '+Err);

 { TEST4 : rotation, taille de l'image, symetries, filtres }
 ImgW:=200; ImgH:=160;
 For I:=0 To MAX_LAYERS-1 Do If Layers[I].Used Then FreeLayer(I);
 AllocLayer(0,'Arriere-plan',False); LayerCount:=1; ActiveLayer:=0;
 TPaint;
 W0:=ImgW; H0:=ImgH;
 Ok:=ApplyRotation(900,True,True,True,True)and(ImgW=H0)and(ImgH=W0);
 Ok:=Ok and ApplyRotation(2700,True,True,True,True)and(ImgW=W0)and(ImgH=H0)and(GetLayerPixel(0,50,50)=Red);
 FlipH; FlipH;
 Ok:=Ok and(GetLayerPixel(0,50,50)=Red)and(GetLayerPixel(0,180,10)=White);
 FilterInvert;
 V:=GetLayerPixel(0,180,10);
 FilterInvert;
 Ok:=Ok and(V<>White)and(GetLayerPixel(0,180,10)=White);
 Ok:=Ok and ApplyImageSize(100,80,72,0,False)and(ImgW=100)and(ImgH=80)and(GetLayerPixel(0,25,25)=Red);
 TCheck(4,'transformations',Ok,IntToStr(ImgW)+' x '+IntToStr(ImgH));

 { TEST5 : flou directionnel et nettete }
 ImgW:=200; ImgH:=160;
 For I:=0 To MAX_LAYERS-1 Do If Layers[I].Used Then FreeLayer(I);
 AllocLayer(0,'Arriere-plan',False); LayerCount:=1; ActiveLayer:=0;
 TPaint;
 Sum:=0;
 O.Angle:=0; O.Distance:=10; O.Amount:=100; O.Passes:=1; O.Samples:=17; O.Edges:=0;
 O.AllLayers:=False; O.Dither:=True;
 Ok:=ApplyMotionBlur(O,False);
 For X:=110 To 130 Do If GetLayerPixel(0,X,50)<>White Then Inc(Sum);
 P.Amount:=100; P.Radius:=10; P.Threshold:=3; P.Halo:=25; P.Luminance:=True;
 P.AllLayers:=False; P.Dither:=True;
 Ok:=Ok and ApplySharpen(P,False)and(Sum>0);
 TCheck(5,'flou et nettete',Ok,IntToStr(Sum)+' points flous');

 { TEST6 : 3D (extrusion du calque, calque 3D, export OBJ) et rendu de
   la zone de travail }
 ImgW:=200; ImgH:=160;
 For I:=0 To MAX_LAYERS-1 Do If Layers[I].Used Then FreeLayer(I);
 AllocLayer(0,'Arriere-plan',True); LayerCount:=1; ActiveLayer:=0;
 ImgRect(60,40,140,120,Red,True);
 DefaultExtrudeOptions(E);
 DefaultMeshOptions(MV);
 Err:='';
 Ok:=ApplyExtrusion(E,MV,Err);
 N:=-1;
 For I:=0 To LayerCount-1 Do If Layers[I].Mesh<>Nil Then N:=I;
 Ok:=Ok and(N>=0);
 S:='';
 If N>=0 Then Begin
  S:=IntToStr(Layers[N].Mesh^.VertexCount)+' sommets, '+IntToStr(Layers[N].Mesh^.TriangleCount)+' triangles';
  Ok:=Ok and(Layers[N].Mesh^.TriangleCount>0);
  Ok:=Ok and WriteMeshExport(Layers[N].Mesh,TDir+'PSPT.OBJ',1,False,False,Err)and(TFileSize(TDir+'PSPT.OBJ')>100);
  TErase(TDir+'PSPT.OBJ');
 End;
 ZoomLevel:=100;
 DrawCanvasArea;
 Ok:=Ok and(Fb^[(FbMaxH-1-(CanvasY+80))*FbMaxW+CanvasX+100]=Composite(100,80))and
     (Fb^[(FbMaxH-1-(CanvasY+300))*FbMaxW+CanvasX+300]=UI_BG_DARK);
 TCheck(6,'3D et rendu',Ok,S+' '+Err);

 { TEST7 : grande image (560 x 370) : rotation de 90 degres, rendu }
 ImgW:=560; ImgH:=370;
 For I:=0 To MAX_LAYERS-1 Do If Layers[I].Used Then FreeLayer(I);
 AllocLayer(0,'Arriere-plan',False); LayerCount:=1; ActiveLayer:=0;
 If FileExistsLocal('PAYSAGE.BMP')Then Ok:=LoadFileByExt('PAYSAGE.BMP',Err)
  Else Begin TPaint; Ok:=True; End;
 W0:=ImgW; H0:=ImgH;
 LogCom('  image '+IntToStr(W0)+' x '+IntToStr(H0));
 Ok:=Ok and ApplyRotation(900,True,True,True,True)and(ImgW=H0)and(ImgH=W0);
 LogCom('  rotation '+IntToStr(ImgW)+' x '+IntToStr(ImgH));
 ZoomLevel:=70;
 DrawCanvasArea;
 LogCom('  rendu');
 Ok:=Ok and ApplyImageSize(W0,H0,72,2,False)and(ImgW=W0);
 LogCom('  taille');
 TCheck(7,'grande image',Ok,IntToStr(ImgW)+' x '+IntToStr(ImgH));

 LogCom('PSP /TEST : '+IntToStr(TOk)+'/7');
End;

{ /TEST2 : chaque boite specialisee est ouverte dans sa boite hote de PM
  (image d'essai et calque 3D), puis appliquee (Entree) ou annulee
  (Echap) par le clavier ; resultats sur COM1 }
Procedure TPrep;
Var I:Integer;
    E:TExtrudeOptions;
    MV:TMeshOptions;
    Err:String;
Begin
 For I:=0 To MAX_LAYERS-1 Do If Layers[I].Used Then FreeLayer(I);
 ClearUndoHistory;
 ImgW:=200; ImgH:=160;
 AllocLayer(0,'Arriere-plan',False); LayerCount:=1; ActiveLayer:=0;
 TPaint;
 DefaultExtrudeOptions(E);
 DefaultMeshOptions(MV);
 Err:='';
 If ApplyExtrusion(E,MV,Err)Then ;
 For I:=0 To LayerCount-1 Do If Layers[I].Mesh<>Nil Then ActiveLayer:=I;
 ZoomLevel:=100;
End;

Procedure RunDialogTests;
Const NT=37;
      TM:Array[0..NT-1] of Byte=(2,2,5,5, 6,6,6,6,6,6,6,6,6,6,6,6,6,6,6,6,6,6,6,6,6,6,6,6,6,6,6,6,6,6,6, 2,5);
      TI:Array[0..NT-1] of Byte=(0,5,4,5, 0,1,2,3,4,8,9,10,11,13,14,15,16,18,19,20,21,22,23,24,26,27,28,29,30,31,33,34,35,37,38, 5,4);
Var K,Ok,Tot,Pass:Integer;
Begin
 TestMode:=True;
 LogCom('PSP /TEST2 : boites specialisees');
 Initialize;
 Ok:=0; Tot:=0;
 For Pass:=0 To 1 Do
  For K:=0 To NT-1 Do Begin
   TPrep;
   DrawFullUI;
   LogCom('DLG '+IntToStr(TM[K])+'.'+IntToStr(TI[K])+' '+Menus[TM[K]].Items[TI[K]].Caption+
     ' ('+IntToStr(Pass)+')');
   KeyH:=KeyT; PendScan:=0;
   { passe 0 : Echap ; passe 1 : Entree (appliquer) puis Echap }
   If Pass=1 Then KeyPush(13);
   KeyPush(27); KeyPush(27);
   HandleMenuClick(TM[K],TI[K]);
   While HostDepth>0 Do HostClose;
   KeyH:=KeyT; PendScan:=0;
   Inc(Tot); Inc(Ok);
   LogCom('  ok : '+IntToStr(ImgW)+' x '+IntToStr(ImgH)+', '+IntToStr(LayerCount)+' calques');
  End;
 LogCom('PSP /TEST2 : '+IntToStr(Ok)+'/'+IntToStr(Tot));
 Cleanup;
End;

Function CommandLineHelpRequested:Boolean;
Var I:Integer;Arg:String;
Begin
 CommandLineHelpRequested:=False;
 For I:=1 To ParamCount Do Begin
  Arg:=UpperStr(ParamStr(I));
  If (Arg='/?') Or (Arg='-?') Or (Arg='-H') Or (Arg='--HELP') Or
   (Arg='/H') Or (Arg='/HELP') Then Begin
   CommandLineHelpRequested:=True;Exit;
  End;
 End;
End;
Procedure ShowCommandLineHelp;
Begin
 {$IFNDEF OS2PC}
 Assign(Output,'');Rewrite(Output); { OS2PC : Output est deja la console }
 {$ENDIF}
 WriteLn(Output,'PSP - Cette commande permet de lancer PhotoEditor.');
 WriteLn(Output);
 WriteLn(Output,'Syntaxe : PSP [-maxscreen] [-maxcolors] [image]');
 WriteLn(Output,'          PSP /?');
 WriteLn(Output);
 WriteLn(Output,'  image    Ouvre une image au demarrage.');
 WriteLn(Output,'  -maxscreen           Utilise la resolution maximale disponible.');
 WriteLn(Output,'  -maxcolors           Utilise le nombre maximal de couleurs (couleurs vraies).');
 WriteLn(Output,'  /?       Affiche cette aide et quitte.');
 WriteLn(Output,'  -?, -h, --help, /h, /help : autres formes de l''aide.');
 WriteLn(Output);
 WriteLn(Output,'L''aide s''affiche sans ouvrir la fenetre graphique.');
 WriteLn(Output,'Sans argument, PSP ouvre un nouveau document.');
 WriteLn(Output,'Formats : BMP, DIB, GIF, JPG/JPEG, PNG, PCX, PSD.');
 WriteLn(Output,'Mettre entre guillemets les noms contenant des espaces.');
 WriteLn(Output);
 WriteLn(Output,'Exemples :');
 WriteLn(Output,'  PSP dessin.bmp');
 WriteLn(Output,'  PSP "C:\Images\mon dessin.png"');
 WriteLn(Output,'  PSP /?');
End;

{ Option -maxscreen (sans effet sous Turbo Pascal) }
Procedure ParseCommandLine;
Var I: Integer; Arg: String;
Begin
 MaxScreen := False;
 MaxColors := False;
 For I:=1 To ParamCount Do Begin
  Arg:=UpperStr(ParamStr(I));
  If (Arg='-MAXSCREEN') Or (Arg='/MAXSCREEN') Then MaxScreen:=True
  Else If (Arg='-MAXCOLORS') Or (Arg='/MAXCOLORS') Then MaxColors:=True;
 End;
End;

{ Premier argument qui n'est pas une option : le fichier a ouvrir }
Function ImageArgument: String;
Var I: Integer; Arg: String;
Begin
 ImageArgument:='';
 For I:=1 To ParamCount Do Begin
  Arg:=ParamStr(I);
  If (Arg<>'') And (Arg[1]<>'-') And (Arg[1]<>'/') Then Begin
   ImageArgument:=Arg;Exit;
  End;
 End;
End;

Procedure HandleCmdLine;
Var FN, ErrMsg: String;
Begin
 FN := ImageArgument;
 If FN = '' Then Exit;
 If LoadFileByExt(FN, ErrMsg) Then Begin
  FI_ResetMetadata;
  FI_LoadSidecar(FN);
  DrawFullUI;
 End Else If ErrMsg<>'' Then
  ShowDialog('Format', ErrMsg)
 Else
  ShowDialog('Erreur', 'Impossible de charger : '+FN);
End;

BEGIN
 If CommandLineHelpRequested Then Begin ShowCommandLineHelp;Halt(0);End;
 ParseCommandLine;
 If UpperStr(ParamStr(1))='/TEST' Then Begin
  RunTests;
  Halt(0);
 End;
 If UpperStr(ParamStr(1))='/TEST2' Then Begin
  RunDialogTests;
  Halt(0);
 End;
 Initialize;
 HandleCmdLine;
 MainLoop;
 Cleanup;
END.
