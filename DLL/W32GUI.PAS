{ @author: Sylvain Maltais (support@gladir.com)
  @created: 2026
  @website(https://www.gladir.com/os2-0)
  @abstract(Target: OS2PC -COS2)
  @description: W32GUI.DLL - fenetre et dessin de l'unite Graph (BGI) des
                programmes compiles par OS2PC, sur Presentation Manager.
}

Library W32GUI;

{$IMAGEBASE $00800000}
{$R-,S-,I-}

{ Compilation : OS2PC W32GUI.PAS   (produit W32GUI.DLL)

  Le runtime de l'unite Graph d'OS2PC (Uses Graph, Graph3, MSGraph) a ete
  ecrit pour Windows : InitGraph cree une fenetre Win32 (RegisterClassA,
  CreateWindowExA, GetDC) puis Line, Circle, OutTextXY... appellent les
  fonctions de GDI (MoveToEx, LineTo, Ellipse, TextOutA...) ; ReadKey et
  KeyPressed pompent les messages (GetMessageA, PeekMessageA,
  DispatchMessageA). Le noyau d'OS2-Zero n'a pas ces fonctions. Quand un
  programme utilise Graph, OS2PC (BcApiToDll) les importe de cette DLL au
  lieu de DOSCALLS.DLL ; les autres programmes ne la chargent jamais.

  Fonctionnement
  --------------
  1. Les fonctions exportees ont les noms et la convention des API Win32
     (stdcall : arguments de droite a gauche, l'appele depile) : elles
     sont declarees Stdcall et OS2PC les exporte par un simple saut.
  2. Une fenetre Graph = un "poste" (8 au plus, un par processus) : image
     en memoire de 640 x 480 octets (DosAllocMem, rangees de bas en haut
     comme les bitmaps de PM), une couleur par octet (indice de la palette
     commune Pal, 256 couleurs : les 16 couleurs EGA puis les couleurs
     demandees par les programmes, au plus proche quand elle est pleine).
  3. CreateWindowExA cree un fil (DosCreateThread) qui fait seul tout le
     travail de Presentation Manager : WinInitialize, WinCreateMsgQueue,
     fenetre standard (titre, menu systeme, bouton Reduire, bordure de
     dialogue) dont la zone client fait 640 x 480, boucle WinGetMsg. Le
     fil du programme ne touche jamais PMWIN : il dessine dans l'image et
     etend le rectangle modifie ; une minuterie de 30 ms du fil des
     fenetres invalide ce rectangle et WM_PAINT le recopie (GpiDrawBits,
     image 8 bits, chemin rapide de PMGPI).
  4. Un programme de PM n'est pas preempte (WinCreateMsgQueue le marque
     pour tout le processus) : CreateWindowExA rend donc le fil du
     programme preemptible (KrnTaskCtl 37), comme le fil de calcul
     d'ANYMP4. Une longue boucle de dessin ne bloque pas le bureau ; le
     code des DLL n'etant jamais preempte, chaque fonction de dessin
     s'execute d'un bloc (pas de verrou entre les deux fils).
  5. Clavier : WM_CHAR de PM -> file d'evenements du poste ; une touche
     de caractere donne WM_CHAR (code), une touche speciale deux WM_CHAR
     0 puis le code de balayage du DOS (fleches, F1-F12, Origine, Fin...),
     ce que ReadKey rend comme Turbo Pascal. WM_CLOSE (fermeture par le
     menu systeme) devient WM_CLOSE pour la procedure de fenetre Win32 du
     programme, qui appelle DestroyWindow : WM_DESTROY, PostQuitMessage
     puis WM_QUIT (GetMessageA rend 0). GetMessageA attend (DosSleep) ;
     PeekMessageA cede le processeur (DosSleep(0)) quand la file est vide.
  6. Objets GDI : stylos (CreatePen : couleur, epaisseur, PS_NULL),
     brosses (CreateSolidBrush, NULL_BRUSH...), polices (police 8 x 8 du
     BGI, page de codes 437) ; SelectObject rend l'objet precedent du meme
     genre. Primitives en logiciel : SetPixel, GetPixel, MoveToEx, LineTo,
     Rectangle, Ellipse, Arc, Pie, Polyline, Polygon (remplissage pair-
     impair), FloodFill (bordure), FillRect, PatBlt, TextOutA (fond
     transparent ou opaque), GetTextExtentPoint32A. Les coordonnees de
     Rectangle et Ellipse sont inclusives, comme dans le BGI.
}

Const
  MaxSlots = 8;
  GW = 640; GH = 480;
  EvMax = 256;
  ObjMax = 512;
  StkMax = 32768;
  { messages Win32 vus par le programme }
  W_DESTROY = $0002; W_CLOSE = $0010; W_QUIT = $0012; W_CHAR = $0102;
  { Presentation Manager }
  WM_PAINT = $0023; WM_TIMER = $0024; WM_CLOSE = $0029; WM_QUIT = $002A; WM_CHAR = $007A;
  FCF_TITLEBAR = 1; FCF_SYSMENU = 2; FCF_MINBUTTON = $10; FCF_DLGBORDER = $200; FCF_TASKLIST = $800;
  HWND_DESKTOP = 1; HWND_TOP = 3;
  SWP_SIZE = 1; SWP_MOVE = 2; SWP_ZORDER = 4; SWP_SHOW = 8; SWP_ACTIVATE = $80;
  KC_CHAR = 1; KC_VIRTUALKEY = 2; KC_CTRL = $10; KC_ALT = $20; KC_KEYUP = $40;
  VK_BACKSPACE = $05; VK_TAB = $06; VK_BACKTAB = $07; VK_NEWLINE = $08; VK_ESC = $0F; VK_SPACE = $10;
  VK_PAGEUP = $11; VK_PAGEDOWN = $12; VK_END = $13; VK_HOME = $14; VK_LEFT = $15; VK_UP = $16;
  VK_RIGHT = $17; VK_DOWN = $18; VK_INSERT = $1A; VK_DELETE = $1B; VK_ENTER = $1E;
  VK_F1 = $20; VK_F10 = $29; VK_F11 = $2A; VK_F12 = $2B;
  { objets GDI }
  OB_PEN = 1; OB_BRUSH = 2; OB_FONT = 3;
  H_OBJ = $4F000000;        { objet cree : H_OBJ + rang }
  H_STOCK = $4F100000;      { objet de base : H_STOCK + numero }
  H_WND = $4E000000;        { fenetre : H_WND + poste }
  H_DC = $4D000000;         { contexte : H_DC + poste }
  EgaPal : Array[0..15] Of LongInt = (
    $000000, $AA0000, $00AA00, $AAAA00, $0000AA, $AA00AA, $0055AA, $AAAAAA,
    $555555, $FF5555, $55FF55, $FFFF55, $5555FF, $FF55FF, $55FFFF, $FFFFFF);
  { police 8 x 8 (256 caracteres, page de codes 437) : celle du BGI,
    reprise de NOTATOR.PAS (Win16_Font8 de DEVENV.PAS, depot dev-cools) }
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
  PByte = ^Byte;
  PLong = ^LongInt;
  TW32Proc = Function(H, M, W, L : LongInt) : LongInt; Stdcall;

Function WinInitialize(Fl : LongInt) : LongInt; External 'PMWIN';
Function WinCreateMsgQueue(Hab, N : LongInt) : LongInt; External 'PMWIN';
Function WinDestroyMsgQueue(Hmq : LongInt) : LongInt; External 'PMWIN';
Function WinGetMsg(Hab, P, HF, First, Last : LongInt) : LongInt; External 'PMWIN';
Function WinDispatchMsg(Hab, P : LongInt) : LongInt; External 'PMWIN';
Function WinRegisterClass(Hab, PName, Proc, Style, Cb : LongInt) : LongInt; External 'PMWIN';
Function WinCreateStdWindow(HPar, Style, PFl, PCls, PTitle, CStyle, Hmod, Id, PClient : LongInt) : LongInt; External 'PMWIN';
Function WinDestroyWindow(H : LongInt) : LongInt; External 'PMWIN';
Function WinDefWindowProc(H, Msg, Mp1, Mp2 : LongInt) : LongInt; External 'PMWIN';
Function WinBeginPaint(H, Hps, P : LongInt) : LongInt; External 'PMWIN';
Function WinEndPaint(Hps : LongInt) : LongInt; External 'PMWIN';
Function WinInvalidateRect(H, P, Inc : LongInt) : LongInt; External 'PMWIN';
Function WinSetWindowPos(H, HB, X, Y, Cx, Cy, Fl : LongInt) : LongInt; External 'PMWIN';
Function WinPostMsg(H, Msg, Mp1, Mp2 : LongInt) : LongInt; External 'PMWIN';
Function WinQuerySysValue(HD, Ix : LongInt) : LongInt; External 'PMWIN';
Function WinStartTimer(Hab, H, Id, Dt : LongInt) : LongInt; External 'PMWIN';
Function WinStopTimer(Hab, H, Id : LongInt) : LongInt; External 'PMWIN';
Function WinSetFocus(HD, H : LongInt) : LongInt; External 'PMWIN';
Function WinCalcFrameRect(H, P, FClient : LongInt) : LongInt; External 'PMWIN';
Function GpiDrawBits(Hps, PBits, Pbmi, N, P, Rop, Fl : LongInt) : LongInt; External 'PMGPI';
Function DosCreateThread(PTid, PFn, Param, Flags, CbStack : LongInt) : LongInt; External 'DOSCALLS';
Function DosSleep(Ms : LongInt) : LongInt; External 'DOSCALLS';
Function DosAllocMem(PPb, Cb, Flag : LongInt) : LongInt; External 'DOSCALLS';
Function KrnTaskCtl(Op, P1, P2, P3 : LongInt) : LongInt; External 'DOSCALLS' Name 'KrnTaskCtl';
Function GetCurrentProcessId : LongInt; External 'DOSCALLS';
Function GetModuleFileNameA(HMod, PBuf, Cb : LongInt) : LongInt; External 'DOSCALLS';

Var
  { postes (une fenetre Graph par processus) }
  SPid, SProc, SFb, SFrame, SClient, SHab, SReady, SClose, SAge : Array[0..MaxSlots - 1] Of LongInt;
  SEvHead, SEvTail : Array[0..MaxSlots - 1] Of LongInt;
  SEvMsg, SEvW : Array[0..MaxSlots * EvMax - 1] Of LongInt;
  SPen, SBrush, SFont, STextC, SBkC, SBkMode, SCx, SCy : Array[0..MaxSlots - 1] Of LongInt;
  SDx1, SDy1, SDx2, SDy2 : Array[0..MaxSlots - 1] Of LongInt;
  STitle : Array[0..MaxSlots - 1] Of String[95];
  PendProc : Array[0..MaxSlots - 1] Of LongInt;   { RegisterClassA avant CreateWindowExA }
  PendPid : Array[0..MaxSlots - 1] Of LongInt;
  AgeCnt : LongInt;
  { objets GDI }
  OKind, OColor, OStyle, OWidth : Array[1..ObjMax] Of LongInt;
  { palette commune : COLORREF ($00BBGGRR) de chaque indice }
  Pal : Array[0..255] Of LongInt;
  NPal : LongInt;
  Bmi : Array[0..16 + 256 * 4 - 1] Of Byte;
  { remplissages (FloodFill, Polygon) : la DLL n'est jamais preemptee }
  StkX, StkY : Array[0..StkMax - 1] Of LongInt;
  XsBuf : Array[0..255] Of LongInt;
  Inited : LongInt;
  Dummy : LongInt;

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

Function Z(Var S : String) : LongInt;
Begin
  S[Length(S) + 1] := #0;
  Z := LongInt(@S[1]);
End;

{ ------------------------------------------------------------------ }
{ Palette                                                             }
{ ------------------------------------------------------------------ }

Procedure SetBmiPal(I, C : LongInt);
Var A : LongInt;
Begin
  { COLORREF $00BBGGRR -> entree RGB2 de PM : bleu, vert, rouge }
  A := LongInt(@Bmi) + 16 + I * 4;
  WrB(A, (C Shr 16) And 255); WrB(A + 1, (C Shr 8) And 255); WrB(A + 2, C And 255); WrB(A + 3, 0);
End;

Procedure InitOnce;
Var I : LongInt;
Begin
  If Inited <> 0 Then Exit;
  Inited := 1;
  FillChar(Bmi, SizeOf(Bmi), 0);
  WrL(LongInt(@Bmi), 16);
  WrL(LongInt(@Bmi) + 4, GW);
  WrL(LongInt(@Bmi) + 8, GH);
  WrB(LongInt(@Bmi) + 12, 1);
  WrB(LongInt(@Bmi) + 14, 8);
  For I := 0 To 15 Do
  Begin
    Pal[I] := EgaPal[I];
    SetBmiPal(I, EgaPal[I]);
  End;
  NPal := 16;
  For I := 0 To MaxSlots - 1 Do SPid[I] := 0;
  For I := 1 To ObjMax Do OKind[I] := 0;
End;

{ indice de palette d'une couleur (ajoutee si la palette n'est pas pleine) }
Function ColIdx(C : LongInt) : LongInt;
Var I, Best, D, Dr, Dg, Db, BestD : LongInt;
Begin
  C := C And $FFFFFF;
  For I := 0 To NPal - 1 Do
    If Pal[I] = C Then
    Begin
      ColIdx := I;
      Exit;
    End;
  If NPal < 256 Then
  Begin
    Pal[NPal] := C;
    SetBmiPal(NPal, C);
    ColIdx := NPal;
    Inc(NPal);
    Exit;
  End;
  Best := 0; BestD := $7FFFFFFF;
  For I := 0 To NPal - 1 Do
  Begin
    Dr := (C And 255) - (Pal[I] And 255);
    Dg := ((C Shr 8) And 255) - ((Pal[I] Shr 8) And 255);
    Db := ((C Shr 16) And 255) - ((Pal[I] Shr 16) And 255);
    D := Dr * Dr + Dg * Dg + Db * Db;
    If D < BestD Then Begin BestD := D; Best := I; End;
  End;
  ColIdx := Best;
End;

{ ------------------------------------------------------------------ }
{ Postes                                                              }
{ ------------------------------------------------------------------ }

Function SlotOfPid : LongInt;
Var I, P : LongInt;
Begin
  SlotOfPid := -1;
  P := GetCurrentProcessId;
  For I := 0 To MaxSlots - 1 Do
    If (SPid[I] = P) And (P <> 0) Then
    Begin
      SlotOfPid := I;
      Exit;
    End;
End;

Function SlotOfH(H, Base : LongInt) : LongInt;
Var S : LongInt;
Begin
  S := H - Base;
  If (S >= 0) And (S < MaxSlots) And (SPid[S] <> 0) And (SFb[S] <> 0) Then SlotOfH := S
  Else SlotOfH := SlotOfPid;
End;

Function SlotOfClient(H : LongInt) : LongInt;
Var I : LongInt;
Begin
  SlotOfClient := -1;
  For I := 0 To MaxSlots - 1 Do
    If (SPid[I] <> 0) And (SClient[I] = H) Then
    Begin
      SlotOfClient := I;
      Exit;
    End;
End;

{ nouveau poste : libre, sinon le plus ancien (processus termine sans
  CloseGraph : son poste n'est jamais rendu) }
Function NewSlot : LongInt;
Var I, Best : LongInt;
Begin
  Best := -1;
  For I := 0 To MaxSlots - 1 Do
    If (SPid[I] = 0) And (Best < 0) Then Best := I;
  For I := 0 To MaxSlots - 1 Do
    If (SClose[I] <> 0) And (SReady[I] = 2) And (Best < 0) Then Best := I;
  If Best < 0 Then
  Begin
    Best := 0;
    For I := 1 To MaxSlots - 1 Do
      If SAge[I] < SAge[Best] Then Best := I;
  End;
  Inc(AgeCnt);
  SAge[Best] := AgeCnt;
  NewSlot := Best;
End;

Procedure PushEv(S, M, W : LongInt);
Var N : LongInt;
Begin
  N := (SEvTail[S] + 1) Mod EvMax;
  If N = SEvHead[S] Then Exit;                { file pleine : evenement perdu }
  SEvMsg[S * EvMax + SEvTail[S]] := M;
  SEvW[S * EvMax + SEvTail[S]] := W;
  SEvTail[S] := N;
End;

Procedure Mark(S, X1, Y1, X2, Y2 : LongInt);
Var T : LongInt;
Begin
  If X1 > X2 Then Begin T := X1; X1 := X2; X2 := T; End;
  If Y1 > Y2 Then Begin T := Y1; Y1 := Y2; Y2 := T; End;
  If X1 < 0 Then X1 := 0;
  If Y1 < 0 Then Y1 := 0;
  If X2 > GW - 1 Then X2 := GW - 1;
  If Y2 > GH - 1 Then Y2 := GH - 1;
  If (X1 > X2) Or (Y1 > Y2) Then Exit;
  If SDx1[S] > SDx2[S] Then
  Begin
    SDx1[S] := X1; SDy1[S] := Y1; SDx2[S] := X2; SDy2[S] := Y2;
  End
  Else
  Begin
    If X1 < SDx1[S] Then SDx1[S] := X1;
    If Y1 < SDy1[S] Then SDy1[S] := Y1;
    If X2 > SDx2[S] Then SDx2[S] := X2;
    If Y2 > SDy2[S] Then SDy2[S] := Y2;
  End;
End;

{ ------------------------------------------------------------------ }
{ Objets GDI                                                          }
{ ------------------------------------------------------------------ }

Function NewObj(K, C, St, W : LongInt) : LongInt;
Var I : LongInt;
Begin
  NewObj := 0;
  InitOnce;
  For I := 1 To ObjMax Do
    If OKind[I] = 0 Then
    Begin
      OKind[I] := K; OColor[I] := C And $FFFFFF; OStyle[I] := St; OWidth[I] := W;
      NewObj := H_OBJ + I;
      Exit;
    End;
End;

{ genre, couleur, style (PS_NULL / brosse vide = 5) et epaisseur d'un objet }
Function ObjKind(H : LongInt; Var C, St, W : LongInt) : LongInt;
Var N : LongInt;
Begin
  ObjKind := 0; C := 0; St := 0; W := 1;
  If (H > H_STOCK) And (H <= H_STOCK + 20) Then
  Begin
    N := H - H_STOCK - 1;
    Case N Of
      0 : Begin ObjKind := OB_BRUSH; C := $FFFFFF; End;
      1 : Begin ObjKind := OB_BRUSH; C := $C0C0C0; End;
      2 : Begin ObjKind := OB_BRUSH; C := $808080; End;
      3 : Begin ObjKind := OB_BRUSH; C := $404040; End;
      4 : Begin ObjKind := OB_BRUSH; C := 0; End;
      5 : Begin ObjKind := OB_BRUSH; St := 5; End;
      6 : Begin ObjKind := OB_PEN; C := $FFFFFF; End;
      7 : Begin ObjKind := OB_PEN; C := 0; End;
      8 : Begin ObjKind := OB_PEN; St := 5; End;
    Else ObjKind := OB_FONT;
    End;
    Exit;
  End;
  N := H - H_OBJ;
  If (N >= 1) And (N <= ObjMax) Then
  Begin
    ObjKind := OKind[N]; C := OColor[N]; St := OStyle[N]; W := OWidth[N];
  End;
End;

{ ------------------------------------------------------------------ }
{ Primitives sur l'image (indices de palette)                          }
{ ------------------------------------------------------------------ }

Procedure Plot(S, X, Y, Ci : LongInt);
Begin
  If (X < 0) Or (Y < 0) Or (X >= GW) Or (Y >= GH) Then Exit;
  WrB(SFb[S] + (GH - 1 - Y) * GW + X, Ci);
End;

Function Peek(S, X, Y : LongInt) : LongInt;
Begin
  If (X < 0) Or (Y < 0) Or (X >= GW) Or (Y >= GH) Then Peek := -1
  Else Peek := RdB(SFb[S] + (GH - 1 - Y) * GW + X);
End;

Procedure HLine(S, X1, X2, Y, Ci : LongInt);
Var T, A : LongInt;
Begin
  If X1 > X2 Then Begin T := X1; X1 := X2; X2 := T; End;
  If (Y < 0) Or (Y >= GH) Or (X2 < 0) Or (X1 >= GW) Then Exit;
  If X1 < 0 Then X1 := 0;
  If X2 > GW - 1 Then X2 := GW - 1;
  A := SFb[S] + (GH - 1 - Y) * GW;
  FillChar(Pointer(A + X1)^, X2 - X1 + 1, Ci);
End;

Procedure PenDot(S, X, Y, Ci, W : LongInt);
Var I, H : LongInt;
Begin
  If W <= 1 Then Plot(S, X, Y, Ci)
  Else
  Begin
    H := W Div 2;
    For I := 0 To W - 1 Do HLine(S, X - H, X - H + W - 1, Y - H + I, Ci);
  End;
End;

Procedure DrawLine(S, X1, Y1, X2, Y2, Ci, W : LongInt);
Var Dx, Dy, Sx, Sy, E, E2 : LongInt;
Begin
  Dx := Abs(X2 - X1); Dy := -Abs(Y2 - Y1);
  If X1 < X2 Then Sx := 1 Else Sx := -1;
  If Y1 < Y2 Then Sy := 1 Else Sy := -1;
  E := Dx + Dy;
  While True Do
  Begin
    PenDot(S, X1, Y1, Ci, W);
    If (X1 = X2) And (Y1 = Y2) Then Break;
    E2 := 2 * E;
    If E2 >= Dy Then Begin E := E + Dy; X1 := X1 + Sx; End;
    If E2 <= Dx Then Begin E := E + Dx; Y1 := Y1 + Sy; End;
  End;
  Mark(S, X1 - W, Y1 - W, X2 + W, Y2 + W);
End;

{ stylo courant : indice de couleur, epaisseur ; False si PS_NULL }
Function CurPen(S : LongInt; Var Ci, W : LongInt) : Boolean;
Var C, St : LongInt;
Begin
  If ObjKind(SPen[S], C, St, W) <> OB_PEN Then Begin C := $FFFFFF; St := 0; W := 1; End;
  CurPen := St <> 5;
  If W < 1 Then W := 1;
  Ci := ColIdx(C);
End;

Function CurBrush(S : LongInt; Var Ci : LongInt) : Boolean;
Var C, St, W : LongInt;
Begin
  If ObjKind(SBrush[S], C, St, W) <> OB_BRUSH Then Begin C := 0; St := 5; End;
  CurBrush := St <> 5;
  Ci := ColIdx(C);
End;

Function RoundF(R : Real) : LongInt;
Begin
  If R > 100000.0 Then R := 100000.0;
  If R < -100000.0 Then R := -100000.0;
  RoundF := Round(R);
End;

Function Atan2(Y, X : Real) : Real;
Var R : Real;
Begin
  If (X = 0.0) And (Y = 0.0) Then
  Begin
    Atan2 := 0.0;
    Exit;
  End;
  If Abs(X) >= Abs(Y) Then
  Begin
    R := ArcTan(Y / X);
    If X < 0.0 Then
    Begin
      If Y >= 0.0 Then R := R + Pi Else R := R - Pi;
    End;
  End
  Else
  Begin
    R := Pi / 2.0 - ArcTan(X / Y);
    If Y < 0.0 Then R := R - Pi;
  End;
  Atan2 := R;
End;

{ ellipse inscrite dans (L,T)-(R,B) inclus : remplissage puis contour }
Procedure DrawEllipse(S, L, T, R, B : LongInt; Fill : Boolean; Fi : LongInt; Edge : Boolean; Ei, W : LongInt);
Var Y, Xl, Xr, Pl, Pr, Tmp : LongInt; Cx, Cy, A, Bb, Dy, F : Real; First : Boolean;
Begin
  If L > R Then Begin Tmp := L; L := R; R := Tmp; End;
  If T > B Then Begin Tmp := T; T := B; B := Tmp; End;
  Cx := (L + R) / 2.0; Cy := (T + B) / 2.0;
  A := (R - L) / 2.0; Bb := (B - T) / 2.0;
  First := True; Pl := 0; Pr := 0;
  For Y := T To B Do
  Begin
    If Bb > 0.0 Then
    Begin
      Dy := (Y - Cy) / Bb;
      F := 1.0 - Dy * Dy;
      If F < 0.0 Then F := 0.0;
      F := A * Sqrt(F);
    End
    Else F := A;
    Xl := RoundF(Cx - F); Xr := RoundF(Cx + F);
    If Fill Then HLine(S, Xl, Xr, Y, Fi);
    If Edge Then
    Begin
      If First Or (Y = B) Then HLine(S, Xl, Xr, Y, Ei);
      If Not First Then
      Begin
        { relier au rang precedent (bords presque horizontaux) }
        If Xl < Pl Then HLine(S, Xl, Pl - 1, Y, Ei) Else If Xl > Pl Then HLine(S, Pl + 1, Xl, Y - 1, Ei);
        If Xr > Pr Then HLine(S, Pr + 1, Xr, Y, Ei) Else If Xr < Pr Then HLine(S, Xr, Pr - 1, Y - 1, Ei);
      End;
      PenDot(S, Xl, Y, Ei, W); PenDot(S, Xr, Y, Ei, W);
    End;
    Pl := Xl; Pr := Xr;
    First := False;
  End;
  Mark(S, L - W, T - W, R + W, B + W);
End;

{ remplissage pair-impair d'un polygone (points Win32 : X, Y en LongInt) }
Procedure FillPoly(S, PPts, N, Ci : LongInt);
Var Y, I, J, K, Cnt, Y0, Y1, X0, X1, Ymin, Ymax, T : LongInt; Yc : Real;
Begin
  If N < 3 Then Exit;
  Ymin := RdL(PPts + 4); Ymax := Ymin;
  For I := 1 To N - 1 Do
  Begin
    Y := RdL(PPts + I * 8 + 4);
    If Y < Ymin Then Ymin := Y;
    If Y > Ymax Then Ymax := Y;
  End;
  If Ymin < 0 Then Ymin := 0;
  If Ymax > GH - 1 Then Ymax := GH - 1;
  For Y := Ymin To Ymax Do
  Begin
    Cnt := 0;
    Yc := Y + 0.5;
    For I := 0 To N - 1 Do
    Begin
      J := (I + 1) Mod N;
      X0 := RdL(PPts + I * 8); Y0 := RdL(PPts + I * 8 + 4);
      X1 := RdL(PPts + J * 8); Y1 := RdL(PPts + J * 8 + 4);
      If ((Y0 <= Yc) And (Y1 > Yc)) Or ((Y1 <= Yc) And (Y0 > Yc)) Then
        If Cnt < 256 Then
        Begin
          XsBuf[Cnt] := RoundF(X0 + (Yc - Y0) * (X1 - X0) / (Y1 - Y0));
          Inc(Cnt);
        End;
    End;
    { tri par insertion }
    For I := 1 To Cnt - 1 Do
    Begin
      T := XsBuf[I]; K := I - 1;
      While (K >= 0) And (XsBuf[K] > T) Do Begin XsBuf[K + 1] := XsBuf[K]; Dec(K); End;
      XsBuf[K + 1] := T;
    End;
    I := 0;
    While I + 1 < Cnt Do
    Begin
      HLine(S, XsBuf[I], XsBuf[I + 1], Y, Ci);
      I := I + 2;
    End;
  End;
End;

{ arc (sens trigonometrique de Win32) de (Xs,Ys) a (Xe,Ye) ; Pie : secteur
  rempli avec la brosse courante, puis ses deux rayons. Les points de
  l'arc sont d'abord ranges dans StkX (paires X, Y) : ce tableau sert
  aussi de polygone a FillPoly. }
Procedure DrawArc(S, L, T, R, B, Xs, Ys, Xe, Ye : LongInt; Pie : Boolean);
Var Ci, Fi, W, N, I, Np, Buf, Cxi, Cyi : LongInt; Cx, Cy, A, Bb, A0, A1, An : Real; Pen : Boolean;
Begin
  Pen := CurPen(S, Ci, W);
  Cx := (L + R) / 2.0; Cy := (T + B) / 2.0;
  A := Abs(R - L) / 2.0; Bb := Abs(B - T) / 2.0;
  A0 := Atan2(Cy - Ys, Xs - Cx);
  A1 := Atan2(Cy - Ye, Xe - Cx);
  If A1 <= A0 Then A1 := A1 + 2.0 * Pi;
  N := RoundF((A + Bb) * (A1 - A0)) + 8;
  If N > 4000 Then N := 4000;
  Cxi := RoundF(Cx); Cyi := RoundF(Cy);
  Buf := LongInt(@StkX[0]);
  For I := 0 To N Do
  Begin
    An := A0 + (A1 - A0) * I / N;
    WrL(Buf + I * 8, RoundF(Cx + A * Cos(An)));
    WrL(Buf + I * 8 + 4, RoundF(Cy - Bb * Sin(An)));
  End;
  Np := N + 1;
  If Pie Then
  Begin
    WrL(Buf + Np * 8, Cxi); WrL(Buf + Np * 8 + 4, Cyi);
    Inc(Np);
    If CurBrush(S, Fi) Then FillPoly(S, Buf, Np, Fi);
  End;
  If Pen Then
  Begin
    For I := 0 To N - 1 Do
      DrawLine(S, RdL(Buf + I * 8), RdL(Buf + I * 8 + 4), RdL(Buf + I * 8 + 8), RdL(Buf + I * 8 + 12), Ci, W);
    If Pie Then
    Begin
      DrawLine(S, Cxi, Cyi, RdL(Buf), RdL(Buf + 4), Ci, W);
      DrawLine(S, RdL(Buf + N * 8), RdL(Buf + N * 8 + 4), Cxi, Cyi, Ci, W);
    End;
  End;
  Mark(S, L - W - 1, T - W - 1, R + W + 1, B + W + 1);
End;

Procedure PolyBox(S, PPts, N : LongInt);
Var I, X, Y, X1, Y1, X2, Y2 : LongInt;
Begin
  If N < 1 Then Exit;
  X1 := RdL(PPts); Y1 := RdL(PPts + 4); X2 := X1; Y2 := Y1;
  For I := 1 To N - 1 Do
  Begin
    X := RdL(PPts + I * 8); Y := RdL(PPts + I * 8 + 4);
    If X < X1 Then X1 := X;
    If X > X2 Then X2 := X;
    If Y < Y1 Then Y1 := Y;
    If Y > Y2 Then Y2 := Y;
  End;
  Mark(S, X1 - 4, Y1 - 4, X2 + 4, Y2 + 4);
End;

{ ------------------------------------------------------------------ }
{ Fil des fenetres (Presentation Manager)                              }
{ ------------------------------------------------------------------ }

Function DosScan(Vk : LongInt) : LongInt;
Begin
  Case Vk Of
    VK_UP : DosScan := 72;
    VK_DOWN : DosScan := 80;
    VK_LEFT : DosScan := 75;
    VK_RIGHT : DosScan := 77;
    VK_HOME : DosScan := 71;
    VK_END : DosScan := 79;
    VK_PAGEUP : DosScan := 73;
    VK_PAGEDOWN : DosScan := 81;
    VK_INSERT : DosScan := 82;
    VK_DELETE : DosScan := 83;
    VK_BACKTAB : DosScan := 15;
    VK_F11 : DosScan := 133;
    VK_F12 : DosScan := 134;
  Else
    If (Vk >= VK_F1) And (Vk <= VK_F10) Then DosScan := 59 + Vk - VK_F1
    Else DosScan := 0;
  End;
End;

Procedure KeyIn(S, Mp1, Mp2 : LongInt);
Var Fl, Ch, Vk, Sc : LongInt;
Begin
  Fl := Mp1 And $FFFF; Ch := Mp2 And 255; Vk := (Mp2 Shr 16) And $FFFF;
  If (Fl And KC_KEYUP) <> 0 Then Exit;
  If ((Fl And KC_CHAR) <> 0) And (Ch <> 0) And (Ch <> $E0) Then
  Begin
    PushEv(S, W_CHAR, Ch);
    Exit;
  End;
  If (Fl And KC_VIRTUALKEY) = 0 Then Exit;
  Case Vk Of
    VK_NEWLINE, VK_ENTER : PushEv(S, W_CHAR, 13);
    VK_ESC : PushEv(S, W_CHAR, 27);
    VK_BACKSPACE : PushEv(S, W_CHAR, 8);
    VK_TAB : PushEv(S, W_CHAR, 9);
    VK_SPACE : PushEv(S, W_CHAR, 32);
  Else
    Sc := DosScan(Vk);
    If Sc <> 0 Then
    Begin
      PushEv(S, W_CHAR, 0);
      PushEv(S, W_CHAR, Sc);
    End;
  End;
End;

Function ClientProc(H, Msg, Mp1, Mp2 : LongInt) : LongInt; CDecl;
Var S, Hps, X1, Y1, X2, Y2 : LongInt; Rc : Array[0..3] Of LongInt; P : Array[0..7] Of LongInt;
Begin
  ClientProc := 0;
  S := SlotOfClient(H);
  If S < 0 Then
  Begin
    ClientProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
    Exit;
  End;
  Case Msg Of
    WM_PAINT :
      Begin
        Rc[0] := 0; Rc[1] := 0; Rc[2] := GW; Rc[3] := GH;
        Hps := WinBeginPaint(H, 0, LongInt(@Rc));
        X1 := Rc[0]; Y1 := Rc[1]; X2 := Rc[2]; Y2 := Rc[3];
        If X1 < 0 Then X1 := 0;
        If Y1 < 0 Then Y1 := 0;
        If X2 > GW Then X2 := GW;
        If Y2 > GH Then Y2 := GH;
        If (X2 > X1) And (Y2 > Y1) And (SFb[S] <> 0) Then
        Begin
          P[0] := X1; P[1] := Y1; P[2] := X2; P[3] := Y2;
          P[4] := X1; P[5] := Y1; P[6] := X2; P[7] := Y2;
          Dummy := GpiDrawBits(Hps, SFb[S], LongInt(@Bmi), 4, LongInt(@P), $CC, 0);
        End;
        Dummy := WinEndPaint(Hps);
      End;
    WM_TIMER :
      Begin
        If SClose[S] <> 0 Then
        Begin
          Dummy := WinPostMsg(H, WM_QUIT, 0, 0);
          Exit;
        End;
        If SDx1[S] <= SDx2[S] Then
        Begin
          { image : y vers le bas ; PM : y vers le haut, bornes superieures exclues }
          Rc[0] := SDx1[S]; Rc[2] := SDx2[S] + 1;
          Rc[1] := GH - 1 - SDy2[S]; Rc[3] := GH - SDy1[S];
          SDx1[S] := 1; SDx2[S] := 0;
          Dummy := WinInvalidateRect(H, LongInt(@Rc), 0);
        End;
      End;
    WM_CHAR :
      Begin
        If (Mp1 And (KC_CTRL Or KC_ALT)) <> 0 Then
          If ((Mp1 And KC_CHAR) = 0) Or ((Mp2 And 255) = 0) Then
          Begin
            ClientProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
            Exit;
          End;
        KeyIn(S, Mp1, Mp2);
        ClientProc := 1;
      End;
    WM_CLOSE : PushEv(S, W_CLOSE, 0);
  Else
    ClientProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
  End;
End;

Function GuiThread(S : LongInt) : LongInt; CDecl;
Var Hab, Hmq, Flg, Fw, Fh, Sw, Sh, X, Y : LongInt;
    Rc : Array[0..3] Of LongInt; Qmsg : Array[0..11] Of LongInt; Cls : String[15];
Begin
  GuiThread := 0;
  Hab := WinInitialize(0);
  Hmq := WinCreateMsgQueue(Hab, 64);
  If Hmq = 0 Then
  Begin
    SReady[S] := -1;
    Exit;
  End;
  SHab[S] := Hab;
  Cls := 'W32GUI';
  Dummy := WinRegisterClass(Hab, Z(Cls), LongInt(@ClientProc), 0, 0);
  Flg := FCF_TITLEBAR Or FCF_SYSMENU Or FCF_MINBUTTON Or FCF_DLGBORDER Or FCF_TASKLIST;
  SClient[S] := 0;
  SFrame[S] := WinCreateStdWindow(HWND_DESKTOP, 0, LongInt(@Flg), Z(Cls), Z(STitle[S]), 0, 0, 0,
                                  LongInt(@SClient[S]));
  If SFrame[S] = 0 Then
  Begin
    SReady[S] := -1;
    Dummy := WinDestroyMsgQueue(Hmq);
    Exit;
  End;
  Rc[0] := 0; Rc[1] := 0; Rc[2] := GW; Rc[3] := GH;
  Dummy := WinCalcFrameRect(SFrame[S], LongInt(@Rc), 0);
  Fw := Rc[2] - Rc[0]; Fh := Rc[3] - Rc[1];
  Sw := WinQuerySysValue(HWND_DESKTOP, 20); Sh := WinQuerySysValue(HWND_DESKTOP, 21);
  X := (Sw - Fw) Div 2; Y := (Sh - Fh) Div 2;
  If X < 0 Then X := 0;
  If Y < 0 Then Y := Sh - Fh;
  Dummy := WinSetWindowPos(SFrame[S], HWND_TOP, X, Y, Fw, Fh,
                           SWP_SIZE Or SWP_MOVE Or SWP_ZORDER Or SWP_SHOW Or SWP_ACTIVATE);
  Dummy := WinSetFocus(HWND_DESKTOP, SClient[S]);
  Dummy := WinStartTimer(Hab, SClient[S], 1, 30);
  SReady[S] := 1;
  While WinGetMsg(Hab, LongInt(@Qmsg), 0, 0, 0) <> 0 Do Dummy := WinDispatchMsg(Hab, LongInt(@Qmsg));
  Dummy := WinStopTimer(Hab, SClient[S], 1);
  Dummy := WinDestroyWindow(SFrame[S]);
  SFrame[S] := 0; SClient[S] := 0;
  Dummy := WinDestroyMsgQueue(Hmq);
  SReady[S] := 2;
End;

{ ------------------------------------------------------------------ }
{ API Win32 de fenetre (fil du programme)                               }
{ ------------------------------------------------------------------ }

Function XRegisterClassA(PCls : LongInt) : LongInt; Stdcall;
Var I, P, Free : LongInt;
Begin
  InitOnce;
  P := GetCurrentProcessId;
  Free := -1;
  For I := 0 To MaxSlots - 1 Do
  Begin
    If PendPid[I] = P Then Free := I;
    If (Free < 0) And (PendPid[I] = 0) Then Free := I;
  End;
  If Free < 0 Then Free := P Mod MaxSlots;
  PendPid[Free] := P;
  PendProc[Free] := RdL(PCls + 4);              { WNDCLASS.lpfnWndProc }
  XRegisterClassA := $C001;
End;

Function XCreateWindowExA(ExSt, PCls, PTitle, St, X, Y, W, H, Par, Menu, Inst, Param : LongInt) : LongInt; Stdcall;
Var S, I, P, A, K, N, Tid : LongInt; Nm : String[95];
Begin
  XCreateWindowExA := 0;
  InitOnce;
  P := GetCurrentProcessId;
  S := SlotOfPid;
  If S >= 0 Then
  Begin
    { nouvel InitGraph apres CloseGraph : attendre la fin de l'ancien fil }
    I := 0;
    While (SClose[S] <> 0) And (SReady[S] = 1) And (I < 300) Do
    Begin
      Dummy := DosSleep(10);
      Inc(I);
    End;
  End
  Else S := NewSlot;
  SPid[S] := P;
  SProc[S] := 0;
  For I := 0 To MaxSlots - 1 Do
    If PendPid[I] = P Then
    Begin
      SProc[S] := PendProc[I];
      PendPid[I] := 0;
    End;
  If SFb[S] = 0 Then
  Begin
    A := 0;
    If DosAllocMem(LongInt(@A), GW * GH, $13) <> 0 Then A := 0;
    If A = 0 Then
    Begin
      SPid[S] := 0;
      Exit;
    End;
    SFb[S] := A;
  End;
  FillChar(Pointer(SFb[S])^, GW * GH, 0);
  SEvHead[S] := 0; SEvTail[S] := 0; SClose[S] := 0; SReady[S] := 0;
  SPen[S] := H_STOCK + 7; SBrush[S] := H_STOCK + 1; SFont[S] := H_STOCK + 14;
  STextC[S] := 0; SBkC[S] := $FFFFFF; SBkMode[S] := 2; SCx[S] := 0; SCy[S] := 0;
  SDx1[S] := 0; SDy1[S] := 0; SDx2[S] := GW - 1; SDy2[S] := GH - 1;
  { titre : nom du programme, puis le titre demande }
  Nm := '';
  K := 0;
  For I := 0 To 79 Do
    If K = 0 Then
    Begin
      If (PTitle = 0) Then K := 1
      Else If RdB(PTitle + I) = 0 Then K := 1
      Else Nm := Nm + Chr(RdB(PTitle + I));
    End;
  STitle[S] := Nm;
  N := GetModuleFileNameA(0, LongInt(@StkX[0]), 260);
  If (N > 0) And (N < 260) Then
  Begin
    A := LongInt(@StkX[0]);
    K := 0;
    For I := 0 To N - 1 Do
      If (RdB(A + I) = Ord('\')) Or (RdB(A + I) = Ord(':')) Then K := I + 1;
    Nm := '';
    For I := K To N - 1 Do
      If Length(Nm) < 40 Then Nm := Nm + Chr(RdB(A + I));
    If STitle[S] = 'Turbo Pascal Graphics' Then STitle[S] := 'Graph';
    STitle[S] := Nm + ' - ' + STitle[S];
  End;
  Tid := 0;
  If DosCreateThread(LongInt(@Tid), LongInt(@GuiThread), S, 0, 65536) <> 0 Then
  Begin
    SPid[S] := 0;
    Exit;
  End;
  I := 0;
  While (SReady[S] = 0) And (I < 1000) Do
  Begin
    Dummy := DosSleep(10);
    Inc(I);
  End;
  If SReady[S] <> 1 Then
  Begin
    SPid[S] := 0;
    Exit;
  End;
  { le processus est devenu un programme de PM (non preempte) : le fil du
    programme, qui ne touche pas aux fenetres, reste preemptible }
  Dummy := KrnTaskCtl(37, 1, 0, 0);
  XCreateWindowExA := H_WND + S;
End;

Function XShowWindow(H, N : LongInt) : LongInt; Stdcall;
Begin
  XShowWindow := 1;
End;

Function XUpdateWindow(H : LongInt) : LongInt; Stdcall;
Begin
  XUpdateWindow := 1;
End;

Function XGetDC(H : LongInt) : LongInt; Stdcall;
Var S : LongInt;
Begin
  S := SlotOfH(H, H_WND);
  If S < 0 Then XGetDC := 0 Else XGetDC := H_DC + S;
End;

Function XReleaseDC(H, Dc : LongInt) : LongInt; Stdcall;
Begin
  XReleaseDC := 1;
End;

Function CallProc(S, H, M, W, L : LongInt) : LongInt;
Var F : TW32Proc;
Begin
  CallProc := 0;
  If SProc[S] = 0 Then Exit;
  F := TW32Proc(SProc[S]);
  CallProc := F(H, M, W, L);
End;

Function XDestroyWindow(H : LongInt) : LongInt; Stdcall;
Var S : LongInt;
Begin
  XDestroyWindow := 0;
  S := SlotOfH(H, H_WND);
  If S < 0 Then Exit;
  If SClose[S] <> 0 Then Exit;
  SClose[S] := 1;                          { la minuterie du fil PM ferme la fenetre }
  Dummy := CallProc(S, H_WND + S, W_DESTROY, 0, 0);
  XDestroyWindow := 1;
End;

Function XDefWindowProcA(H, M, W, L : LongInt) : LongInt; Stdcall;
Begin
  XDefWindowProcA := 0;
End;

Function XPostQuitMessage(Code : LongInt) : LongInt; Stdcall;
Var S : LongInt;
Begin
  XPostQuitMessage := 0;
  S := SlotOfPid;
  If S >= 0 Then PushEv(S, W_QUIT, Code);
End;

Function XLoadCursorA(Inst, Id : LongInt) : LongInt; Stdcall;
Begin
  XLoadCursorA := 1;
End;

Function XGetClientRect(H, PRc : LongInt) : LongInt; Stdcall;
Begin
  WrL(PRc, 0); WrL(PRc + 4, 0); WrL(PRc + 8, GW); WrL(PRc + 12, GH);
  XGetClientRect := 1;
End;

Function XInvalidateRect(H, PRc, Er : LongInt) : LongInt; Stdcall;
Var S : LongInt;
Begin
  S := SlotOfH(H, H_WND);
  If S >= 0 Then Mark(S, 0, 0, GW - 1, GH - 1);
  XInvalidateRect := 1;
End;

{ evenement suivant du poste (False : file vide) ; WM_QUIT est retire }
Function NextEv(PMsg : LongInt; Remove : Boolean) : Boolean;
Var S, I : LongInt;
Begin
  NextEv := False;
  S := SlotOfPid;
  If S < 0 Then Exit;
  If SEvHead[S] = SEvTail[S] Then Exit;
  I := S * EvMax + SEvHead[S];
  WrL(PMsg, H_WND + S);
  WrL(PMsg + 4, SEvMsg[I]);
  WrL(PMsg + 8, SEvW[I]);
  WrL(PMsg + 12, 0);
  WrL(PMsg + 16, 0);
  WrL(PMsg + 20, 0);
  WrL(PMsg + 24, 0);
  If Remove Then SEvHead[S] := (SEvHead[S] + 1) Mod EvMax;
  NextEv := True;
End;

Function XGetMessageA(PMsg, H, Mn, Mx : LongInt) : LongInt; Stdcall;
Var N, S : LongInt;
Begin
  N := 0;
  While Not NextEv(PMsg, True) Do
  Begin
    { plus de fenetre et rien a lire : WM_QUIT (pas d'attente sans fin) }
    S := SlotOfPid;
    If (N > 200) And ((S < 0) Or (SClose[S] <> 0)) Then
    Begin
      WrL(PMsg + 4, W_QUIT);
      XGetMessageA := 0;
      Exit;
    End;
    Dummy := DosSleep(10);
    Inc(N);
  End;
  If RdL(PMsg + 4) = W_QUIT Then XGetMessageA := 0 Else XGetMessageA := 1;
End;

Function XPeekMessageA(PMsg, H, Mn, Mx, Rm : LongInt) : LongInt; Stdcall;
Begin
  If NextEv(PMsg, (Rm And 1) <> 0) Then XPeekMessageA := 1
  Else
  Begin
    Dummy := DosSleep(0);
    XPeekMessageA := 0;
  End;
End;

Function XTranslateMessage(PMsg : LongInt) : LongInt; Stdcall;
Begin
  XTranslateMessage := 0;
End;

Function XDispatchMessageA(PMsg : LongInt) : LongInt; Stdcall;
Var S, M : LongInt;
Begin
  XDispatchMessageA := 0;
  M := RdL(PMsg + 4);
  If M = W_QUIT Then Exit;
  S := RdL(PMsg) - H_WND;
  If (S < 0) Or (S >= MaxSlots) Then Exit;
  XDispatchMessageA := CallProc(S, RdL(PMsg), M, RdL(PMsg + 8), RdL(PMsg + 12));
End;

{ ------------------------------------------------------------------ }
{ API Win32 de dessin (GDI)                                            }
{ ------------------------------------------------------------------ }

Function XGetStockObject(N : LongInt) : LongInt; Stdcall;
Begin
  XGetStockObject := H_STOCK + N + 1;
End;

Function XCreatePen(St, W, C : LongInt) : LongInt; Stdcall;
Begin
  XCreatePen := NewObj(OB_PEN, C, St, W);
End;

Function XCreateSolidBrush(C : LongInt) : LongInt; Stdcall;
Begin
  XCreateSolidBrush := NewObj(OB_BRUSH, C, 0, 1);
End;

Function XCreateFontA(H, W, Esc, Ori, Wt, It, Ul, So, Cs, Op, Cp, Q, Pf, PFace : LongInt) : LongInt; Stdcall;
Begin
  XCreateFontA := NewObj(OB_FONT, 0, 0, H);
End;

Function XSelectObject(Dc, H : LongInt) : LongInt; Stdcall;
Var S, K, C, St, W : LongInt;
Begin
  XSelectObject := 0;
  S := SlotOfH(Dc, H_DC);
  If S < 0 Then Exit;
  K := ObjKind(H, C, St, W);
  Case K Of
    OB_PEN : Begin XSelectObject := SPen[S]; SPen[S] := H; End;
    OB_BRUSH : Begin XSelectObject := SBrush[S]; SBrush[S] := H; End;
    OB_FONT : Begin XSelectObject := SFont[S]; SFont[S] := H; End;
  End;
End;

Function XDeleteObject(H : LongInt) : LongInt; Stdcall;
Var N : LongInt;
Begin
  XDeleteObject := 0;
  N := H - H_OBJ;
  If (N >= 1) And (N <= ObjMax) Then
  Begin
    OKind[N] := 0;
    XDeleteObject := 1;
  End;
End;

Function XSetBkMode(Dc, M : LongInt) : LongInt; Stdcall;
Var S : LongInt;
Begin
  XSetBkMode := 0;
  S := SlotOfH(Dc, H_DC);
  If S < 0 Then Exit;
  XSetBkMode := SBkMode[S];
  SBkMode[S] := M;
End;

Function XSetTextColor(Dc, C : LongInt) : LongInt; Stdcall;
Var S : LongInt;
Begin
  XSetTextColor := 0;
  S := SlotOfH(Dc, H_DC);
  If S < 0 Then Exit;
  XSetTextColor := STextC[S];
  STextC[S] := C And $FFFFFF;
End;

Function XSetBkColor(Dc, C : LongInt) : LongInt; Stdcall;
Var S : LongInt;
Begin
  XSetBkColor := 0;
  S := SlotOfH(Dc, H_DC);
  If S < 0 Then Exit;
  XSetBkColor := SBkC[S];
  SBkC[S] := C And $FFFFFF;
End;

Function XSetPixel(Dc, X, Y, C : LongInt) : LongInt; Stdcall;
Var S, Ci : LongInt;
Begin
  XSetPixel := -1;
  S := SlotOfH(Dc, H_DC);
  If S < 0 Then Exit;
  Ci := ColIdx(C);
  Plot(S, X, Y, Ci);
  Mark(S, X, Y, X, Y);
  XSetPixel := Pal[Ci];
End;

Function XGetPixel(Dc, X, Y : LongInt) : LongInt; Stdcall;
Var S, Ci : LongInt;
Begin
  XGetPixel := -1;
  S := SlotOfH(Dc, H_DC);
  If S < 0 Then Exit;
  Ci := Peek(S, X, Y);
  If Ci >= 0 Then XGetPixel := Pal[Ci];
End;

Function XMoveToEx(Dc, X, Y, POld : LongInt) : LongInt; Stdcall;
Var S : LongInt;
Begin
  XMoveToEx := 0;
  S := SlotOfH(Dc, H_DC);
  If S < 0 Then Exit;
  If POld <> 0 Then Begin WrL(POld, SCx[S]); WrL(POld + 4, SCy[S]); End;
  SCx[S] := X; SCy[S] := Y;
  XMoveToEx := 1;
End;

Function XLineTo(Dc, X, Y : LongInt) : LongInt; Stdcall;
Var S, Ci, W : LongInt;
Begin
  XLineTo := 0;
  S := SlotOfH(Dc, H_DC);
  If S < 0 Then Exit;
  If CurPen(S, Ci, W) Then DrawLine(S, SCx[S], SCy[S], X, Y, Ci, W);
  SCx[S] := X; SCy[S] := Y;
  XLineTo := 1;
End;

Function XRectangle(Dc, L, T, R, B : LongInt) : LongInt; Stdcall;
Var S, Ci, W, Y, Tmp : LongInt;
Begin
  XRectangle := 0;
  S := SlotOfH(Dc, H_DC);
  If S < 0 Then Exit;
  If L > R Then Begin Tmp := L; L := R; R := Tmp; End;
  If T > B Then Begin Tmp := T; T := B; B := Tmp; End;
  If CurBrush(S, Ci) Then
    For Y := T To B Do HLine(S, L, R, Y, Ci);
  If CurPen(S, Ci, W) Then
  Begin
    DrawLine(S, L, T, R, T, Ci, W);
    DrawLine(S, R, T, R, B, Ci, W);
    DrawLine(S, R, B, L, B, Ci, W);
    DrawLine(S, L, B, L, T, Ci, W);
  End;
  Mark(S, L - 4, T - 4, R + 4, B + 4);
  XRectangle := 1;
End;

Function XEllipse(Dc, L, T, R, B : LongInt) : LongInt; Stdcall;
Var S, Fi, Ei, W : LongInt; F, E : Boolean;
Begin
  XEllipse := 0;
  S := SlotOfH(Dc, H_DC);
  If S < 0 Then Exit;
  F := CurBrush(S, Fi);
  E := CurPen(S, Ei, W);
  DrawEllipse(S, L, T, R, B, F, Fi, E, Ei, W);
  XEllipse := 1;
End;

Function XArc(Dc, L, T, R, B, Xs, Ys, Xe, Ye : LongInt) : LongInt; Stdcall;
Var S : LongInt;
Begin
  XArc := 0;
  S := SlotOfH(Dc, H_DC);
  If S < 0 Then Exit;
  DrawArc(S, L, T, R, B, Xs, Ys, Xe, Ye, False);
  XArc := 1;
End;

Function XPie(Dc, L, T, R, B, Xs, Ys, Xe, Ye : LongInt) : LongInt; Stdcall;
Var S : LongInt;
Begin
  XPie := 0;
  S := SlotOfH(Dc, H_DC);
  If S < 0 Then Exit;
  DrawArc(S, L, T, R, B, Xs, Ys, Xe, Ye, True);
  XPie := 1;
End;

Function XPolyline(Dc, PPts, N : LongInt) : LongInt; Stdcall;
Var S, Ci, W, I : LongInt;
Begin
  XPolyline := 0;
  S := SlotOfH(Dc, H_DC);
  If S < 0 Then Exit;
  If CurPen(S, Ci, W) Then
    For I := 0 To N - 2 Do
      DrawLine(S, RdL(PPts + I * 8), RdL(PPts + I * 8 + 4), RdL(PPts + I * 8 + 8), RdL(PPts + I * 8 + 12), Ci, W);
  PolyBox(S, PPts, N);
  XPolyline := 1;
End;

Function XPolygon(Dc, PPts, N : LongInt) : LongInt; Stdcall;
Var S, Ci, W, I, J : LongInt;
Begin
  XPolygon := 0;
  S := SlotOfH(Dc, H_DC);
  If S < 0 Then Exit;
  If CurBrush(S, Ci) Then FillPoly(S, PPts, N, Ci);
  If CurPen(S, Ci, W) Then
    For I := 0 To N - 1 Do
    Begin
      J := (I + 1) Mod N;
      DrawLine(S, RdL(PPts + I * 8), RdL(PPts + I * 8 + 4), RdL(PPts + J * 8), RdL(PPts + J * 8 + 4), Ci, W);
    End;
  PolyBox(S, PPts, N);
  XPolygon := 1;
End;

{ remplissage jusqu'a la couleur de bordure, par segments horizontaux }
Function XFloodFill(Dc, X, Y, C : LongInt) : LongInt; Stdcall;
Var S, Bi, Fi, Sp, Xl, Xr, Cx, Cy, V, I, X1, Y1, X2, Y2 : LongInt; Up, Dn : Boolean;
Begin
  XFloodFill := 0;
  S := SlotOfH(Dc, H_DC);
  If S < 0 Then Exit;
  If Not CurBrush(S, Fi) Then Exit;
  Bi := ColIdx(C);
  V := Peek(S, X, Y);
  If (V < 0) Or (V = Bi) Or (V = Fi) Then Exit;
  X1 := X; Y1 := Y; X2 := X; Y2 := Y;
  Sp := 0;
  StkX[0] := X; StkY[0] := Y; Sp := 1;
  While Sp > 0 Do
  Begin
    Dec(Sp);
    Cx := StkX[Sp]; Cy := StkY[Sp];
    V := Peek(S, Cx, Cy);
    If (V < 0) Or (V = Bi) Or (V = Fi) Then Continue;
    Xl := Cx;
    While True Do
    Begin
      V := Peek(S, Xl - 1, Cy);
      If (V < 0) Or (V = Bi) Or (V = Fi) Then Break;
      Dec(Xl);
    End;
    Xr := Cx;
    While True Do
    Begin
      V := Peek(S, Xr + 1, Cy);
      If (V < 0) Or (V = Bi) Or (V = Fi) Then Break;
      Inc(Xr);
    End;
    HLine(S, Xl, Xr, Cy, Fi);
    If Xl < X1 Then X1 := Xl;
    If Xr > X2 Then X2 := Xr;
    If Cy < Y1 Then Y1 := Cy;
    If Cy > Y2 Then Y2 := Cy;
    Up := False; Dn := False;
    For I := Xl To Xr Do
    Begin
      V := Peek(S, I, Cy - 1);
      If (V >= 0) And (V <> Bi) And (V <> Fi) Then
      Begin
        If Not Up Then
          If Sp < StkMax Then Begin StkX[Sp] := I; StkY[Sp] := Cy - 1; Inc(Sp); End;
        Up := True;
      End
      Else Up := False;
      V := Peek(S, I, Cy + 1);
      If (V >= 0) And (V <> Bi) And (V <> Fi) Then
      Begin
        If Not Dn Then
          If Sp < StkMax Then Begin StkX[Sp] := I; StkY[Sp] := Cy + 1; Inc(Sp); End;
        Dn := True;
      End
      Else Dn := False;
    End;
  End;
  Mark(S, X1, Y1, X2, Y2);
  XFloodFill := 1;
End;

Function XFillRect(Dc, PRc, Hb : LongInt) : LongInt; Stdcall;
Var S, K, C, St, W, Ci, Y, L, T, R, B : LongInt;
Begin
  XFillRect := 0;
  S := SlotOfH(Dc, H_DC);
  If S < 0 Then Exit;
  K := ObjKind(Hb, C, St, W);
  If (K <> OB_BRUSH) Or (St = 5) Then Exit;
  Ci := ColIdx(C);
  L := RdL(PRc); T := RdL(PRc + 4); R := RdL(PRc + 8); B := RdL(PRc + 12);
  For Y := T To B - 1 Do HLine(S, L, R - 1, Y, Ci);
  Mark(S, L, T, R - 1, B - 1);
  XFillRect := 1;
End;

Function XPatBlt(Dc, X, Y, W, H, Rop : LongInt) : LongInt; Stdcall;
Var S, Ci, I, J, V : LongInt;
Begin
  XPatBlt := 0;
  S := SlotOfH(Dc, H_DC);
  If S < 0 Then Exit;
  If (W <= 0) Or (H <= 0) Then Exit;
  If Rop = $00550009 Then
  Begin
    { DSTINVERT : inverse de la couleur EGA (indice) }
    For J := Y To Y + H - 1 Do
      For I := X To X + W - 1 Do
      Begin
        V := Peek(S, I, J);
        If V >= 0 Then Plot(S, I, J, ColIdx(Pal[V] Xor $FFFFFF));
      End;
  End
  Else
  Begin
    If Rop = $00000042 Then Ci := 0
    Else If Rop = $00FF0062 Then Ci := 15
    Else If Not CurBrush(S, Ci) Then Exit;
    For J := Y To Y + H - 1 Do HLine(S, X, X + W - 1, J, Ci);
  End;
  Mark(S, X, Y, X + W - 1, Y + H - 1);
  XPatBlt := 1;
End;

Function XTextOutA(Dc, X, Y, PStr, N : LongInt) : LongInt; Stdcall;
Var S, I, R, Cc, B, Fc, Bc, Xc : LongInt; Op : Boolean;
Begin
  XTextOutA := 0;
  S := SlotOfH(Dc, H_DC);
  If S < 0 Then Exit;
  If N <= 0 Then Begin XTextOutA := 1; Exit; End;
  Fc := ColIdx(STextC[S]);
  Bc := ColIdx(SBkC[S]);
  Op := SBkMode[S] = 2;
  For I := 0 To N - 1 Do
  Begin
    Cc := RdB(PStr + I);
    Xc := X + I * 8;
    For R := 0 To 7 Do
    Begin
      B := Font8[Cc * 8 + R];
      If (B And $80) <> 0 Then Plot(S, Xc, Y + R, Fc) Else If Op Then Plot(S, Xc, Y + R, Bc);
      If (B And $40) <> 0 Then Plot(S, Xc + 1, Y + R, Fc) Else If Op Then Plot(S, Xc + 1, Y + R, Bc);
      If (B And $20) <> 0 Then Plot(S, Xc + 2, Y + R, Fc) Else If Op Then Plot(S, Xc + 2, Y + R, Bc);
      If (B And $10) <> 0 Then Plot(S, Xc + 3, Y + R, Fc) Else If Op Then Plot(S, Xc + 3, Y + R, Bc);
      If (B And $08) <> 0 Then Plot(S, Xc + 4, Y + R, Fc) Else If Op Then Plot(S, Xc + 4, Y + R, Bc);
      If (B And $04) <> 0 Then Plot(S, Xc + 5, Y + R, Fc) Else If Op Then Plot(S, Xc + 5, Y + R, Bc);
      If (B And $02) <> 0 Then Plot(S, Xc + 6, Y + R, Fc) Else If Op Then Plot(S, Xc + 6, Y + R, Bc);
      If (B And $01) <> 0 Then Plot(S, Xc + 7, Y + R, Fc) Else If Op Then Plot(S, Xc + 7, Y + R, Bc);
    End;
  End;
  Mark(S, X, Y, X + N * 8 - 1, Y + 7);
  XTextOutA := 1;
End;

Function XGetTextExtentPoint32A(Dc, PStr, N, PSize : LongInt) : LongInt; Stdcall;
Begin
  If N < 0 Then N := 0;
  WrL(PSize, N * 8);
  WrL(PSize + 4, 8);
  XGetTextExtentPoint32A := 1;
End;

Exports
  XRegisterClassA Index 1 Name 'RegisterClassA',
  XCreateWindowExA Index 2 Name 'CreateWindowExA',
  XDestroyWindow Index 3 Name 'DestroyWindow',
  XShowWindow Index 4 Name 'ShowWindow',
  XUpdateWindow Index 5 Name 'UpdateWindow',
  XGetDC Index 6 Name 'GetDC',
  XReleaseDC Index 7 Name 'ReleaseDC',
  XDefWindowProcA Index 8 Name 'DefWindowProcA',
  XGetClientRect Index 9 Name 'GetClientRect',
  XInvalidateRect Index 10 Name 'InvalidateRect',
  XPeekMessageA Index 11 Name 'PeekMessageA',
  XGetMessageA Index 12 Name 'GetMessageA',
  XDispatchMessageA Index 13 Name 'DispatchMessageA',
  XTranslateMessage Index 14 Name 'TranslateMessage',
  XPostQuitMessage Index 15 Name 'PostQuitMessage',
  XLoadCursorA Index 16 Name 'LoadCursorA',
  XFillRect Index 17 Name 'FillRect',
  XSetPixel Index 18 Name 'SetPixel',
  XGetPixel Index 19 Name 'GetPixel',
  XMoveToEx Index 20 Name 'MoveToEx',
  XLineTo Index 21 Name 'LineTo',
  XRectangle Index 22 Name 'Rectangle',
  XEllipse Index 23 Name 'Ellipse',
  XArc Index 24 Name 'Arc',
  XPie Index 25 Name 'Pie',
  XCreatePen Index 26 Name 'CreatePen',
  XCreateSolidBrush Index 27 Name 'CreateSolidBrush',
  XSelectObject Index 28 Name 'SelectObject',
  XDeleteObject Index 29 Name 'DeleteObject',
  XTextOutA Index 30 Name 'TextOutA',
  XCreateFontA Index 31 Name 'CreateFontA',
  XSetBkMode Index 32 Name 'SetBkMode',
  XSetTextColor Index 33 Name 'SetTextColor',
  XSetBkColor Index 34 Name 'SetBkColor',
  XGetTextExtentPoint32A Index 35 Name 'GetTextExtentPoint32A',
  XFloodFill Index 36 Name 'FloodFill',
  XGetStockObject Index 37 Name 'GetStockObject',
  XPatBlt Index 38 Name 'PatBlt',
  XPolyline Index 39 Name 'Polyline',
  XPolygon Index 40 Name 'Polygon';

Begin
  Inited := 0;
End.
