{ @author: Sylvain Maltais (support@gladir.com)
  @created: 2026
  @website(https://www.gladir.com/os2-0)
  @abstract(Target: OS2PC -COS2)
  @description: Bibliotheque OS/2 PMVIOP.DLL de OS/2-0 (soutien VIO de
                Presentation Manager : "bouclier VIO", fenetres OS/2).
}

Library PMVIOP;

{$IMAGEBASE $00800000}
{$R-,S-,I-}

{ Compilation : OS2PC PMVIOP.PAS   (produit PMVIOP.DLL)

  PMVIOP.DLL est le "bouclier VIO" (VIO Shield) de Presentation Manager :
  il montre un ecran de caracteres (cellules caractere + attribut, comme
  le tampon video du mode texte) dans une fenetre de PM. Les fenetres OS/2
  (et, sous le vrai OS/2, les fenetres DOS et WIN-OS/2) reposent sur lui.

  Console : une fenetre (cadre a titre, menu systeme et bouton de
  reduction ; zone client de la classe PMVIOP_SHIELD, procedure
  VioShieldWindowProc, cadre sous-classe par ShieldFrameProc) qui montre
  soit son propre tampon de cellules (rempli par WinSyncWithPS a partir
  d'un espace de presentation AVIO de VIOCALLS.DLL), soit l'ecran d'une
  session plein ecran du noyau (WinCreateConsole avec CON_SESSION, ou
  ScreenGroupToFPConsole) : le tampon video logique de la session est
  relu toutes les 120 ms (KrnSesCtl 18) et les lignes changees sont
  redessinees, avec le curseur ; les touches frappees dans la fenetre
  vont au clavier de la session (KrnSesCtl 19). C'est une "fenetre
  OS/2" : CMD.EXE et les programmes en mode texte s'y executent pendant
  que le bureau reste visible. Fermer la fenetre termine les programmes
  de la session (apres confirmation ; KrnSesCtl 20).

  Bouton 2 de la souris dans la fenetre : menu Marquer, Copier, Tout
  copier, Coller, Plein ecran, Fermer. Marquer : glisser avec le bouton
  1 choisit un rectangle de cellules (MarkingWindowProc), copie dans le
  presse-papiers de PM (texte) ; Coller envoie le texte du presse-papiers
  au programme, quelques caracteres a la fois (GetPasteChar), 8 Ko au
  plus. Au clavier : Maj+Inser colle, Ctrl+Inser copie le rectangle marque
  (tout l'ecran s'il n'y en a pas). Le presse-papiers de PM est celui du
  systeme (noyau) et celui de l'hote VirtualBox : voir PMWIN.

  Souris du programme (WinConsoleAttachMouseUser, puis
  WinConsoleReadPointerEvent) : evenements MOUEVENTINFO comme ceux de
  MOUCALLS en plein ecran (demande 207) : enfoncement (4, 10h, 40h),
  deplacement sans bouton (1) ou bouton tenu (2, 8, 20h), relachement
  (0 : plus aucun bouton ; jamais filtre), molette (100h, 200h : le
  WM_VSCROLL sans barre de PMWIN, sauf pendant la lecture de
  l'historique). Pendant un glisser la fenetre retient la souris
  (WinSetCapture) : hors de la zone client la position est ramenee au
  bord, et le relachement arrive toujours. Deux deplacements de suite
  de meme nature sont fondus en un seul dans la file (32 evenements).

  Handle de console : 56430001h + rang (16 consoles au plus). Codes
  d'erreur : 0, 6 (handle), 50 (non pris en charge : sessions WIN-OS/2
  "seamless" absentes), 87 (parametre), 170 (focus du clavier pris par un
  autre processus), 232 (pas d'evenement), 640 (delai depasse).

  Points d'entree : les 73 ordinaux de la liste d'OS/2, noms en
  majuscules comme dans le PMVIOP.DLL d'origine (module LX surtout en 16
  bits : 64 entrees, sans 44, 45, 50, 51 et 55, ajoutees par une version
  plus recente ; ses entrees 102, 104, 107, 108 et 110 a 121 sont des
  variables de son segment de donnees) :
     1 WinCreateConsole(hwndOwner, pszTitre, fl, phcon) : fl 1 visible,
       2 session (numero dans les bits 8 a 15), 4 clavier ouvert
     2 WinDestroyConsole(hcon)        3 WinSyncWithPS(hcon, hvps)
     4 WinConsoleOpenKbd(hcon)        5 WinConsoleCloseKbd(hcon)
     6 WinConsoleSetStatus(hcon, fl)  7 WinConsoleGetStatus(hcon, pfl) :
       1 gelee, 2 marquage, 4 selection faite
     8 WinConsoleSetCP(hcon, cp)     10 WinConsoleGetCP(hcon, pcp)
    11 WinConsoleKbdXlate(hcon, pKbdKeyInfo) : table de traduction
    12 WinConsoleSetCustXt(hcon, pTable256)
    13 WinConsoleGetFocus(hcon)      14 WinConsoleFreeFocus(hcon)
    15 WinConsoleReadKeyEvent(hcon, pKbdKeyInfo, fWait)
    16 WinConsoleFlushKeyEvents(hcon)
    17 WinConsoleQueuedPointerEvents(hcon) : nombre
    18 WinConsoleReadPointerEvent(hcon, pMouEventInfo, fWait)
    19 WinConsoleFlushPointerEvents(hcon)
    20 WinConsoleGetPointerFilterMask(hcon, pfl)
    21 WinConsoleSetPointerFilterMask(hcon, fl) : evenements ignores
    22 WinConsoleGetPtrPos(hcon, pPos) 23 WinConsoleSetPtrPos(hcon, pPos)
    24 WinShieldAbort(hcon)          25 ShieldFrameProc (procedure)
    26 VioShieldWindowProc           27 LockVioPS(hcon) 28 UnlockVioPS
    29 MarkingWindowProc             30 WinDefAVioWindowProc (WM_SIZE :
       taille de la fenetre gardee dans ses PS AVIO ; ne remplace pas
       WinDefWindowProc)
    31 WinConsoleGetKbdHandle(hcon, phkbd)
    32 WinConsoleAttachMouseUser(hcon) 33 WinConsoleDetachMouseUser
    34 TaskMgrSubClassProc (procedure)  35 WinShieldPreThaw(hcon)
    36 WinInitShield(hab, hmqTaches)  37 Mortician(pid)
    39 UnlockSemaphores               40 ClearData(hcon)
    41 QueryConsole(hcon, pInfo)      42 MakeVisible(hcon)
    43 GetPasteChar(hcon)             44 SeamlessCommonVDM
    45 SeamlessControlProc            46 TerminateClipDDE
    47 VDMClipDDENotify(fmt)          49 PM32ClipDDENotify(fmt)
    50 Seamless32RegisterObject(hwnd, obj)
    51 Seamless32ActivateWindow(hwnd) 52 NotifyAllVDMs(msg, mp1, mp2)
    53 VDMSwapButtonNotify(fSwap)     54 Get32DisplayType
    55 Seamless32RegisterAssocObj(hwnd, obj)
    56 VdmRegisterHook(pfn)           57 VdmDeregisterHook(pfn)
   Donnees de l'original, rendues ici par des fonctions (OS2PC n'exporte
   que des constantes) :
   101 ScreenGroupToFPConsole(sg)    102 APFNVDMServ (table de services)
   103 GetSelAccess(sel)             104 NPSZStrings (chaines)
   105 KeyboardEvent(hcon, car, code, etat)
   106 EstablishKbdEnvironment(hcon) 107 HMyModuleHandle
   108 FSeamlessCaptured             110 HMQTaskmgr
   111 PCharXlateTblDefault          112, 114, 116 HAPPSeamlessCommonVDM*
   117 FKbdHook                      118 FMouHook
   119 SelCommonList                 120 usCommonSegSize
   121 HMODSeamless                  122 HFrameWindowFromConsole(hcon) }

Const
  NO_ERROR = 0; ERROR_INVALID_HANDLE = 6; ERROR_NOT_SUPPORTED = 50; ERROR_INVALID_PARAMETER = 87;
  ERROR_BUSY = 170; ERROR_NO_DATA = 232; ERROR_TIMEOUT = 640;
  { PasteMax : texte colle (Coller, Maj+Inser) par console }
  PasteMax = 8192;
  MaxCon = 16; MaxRows = 25; MaxCols = 80; ConCells = 4000; HconBase = $56430001;
  CON_VISIBLE = 1; CON_SESSION = 2; CON_KBD = 4;
  CS_FROZEN = 1; CS_MARKING = 2; CS_SELECTED = 4;
  WM_CREATE = $0001; WM_DESTROY = $0002; WM_SIZE = $0007; WM_SETFOCUS = $000F; WM_COMMAND = $0020;
  WM_PAINT = $0023; WM_TIMER = $0024; WM_CLOSE = $0029; WM_MOUSEMOVE = $0070; WM_BUTTON1DOWN = $0071;
  WM_BUTTON1UP = $0072; WM_BUTTON1DBLCLK = $0073; WM_BUTTON2DOWN = $0074; WM_BUTTON2UP = $0075;
  WM_BUTTON3DOWN = $0077; WM_BUTTON3UP = $0078; WM_CHAR = $007A;
  WM_BUTTON2DBLCLK = $0076; WM_BUTTON3DBLCLK = $0079; WM_BUTTON2CLICK = $0416; WM_CONTEXTMENU = $0424;
  KC_CHAR = 1; KC_VIRTUALKEY = 2; KC_SHIFT = 8; KC_CTRL = $10; KC_ALT = $20; KC_KEYUP = $40;
  VK_INSERT = $1A;
  VK_BACKSPACE = 5; VK_TAB = 6; VK_BACKTAB = 7; VK_NEWLINE = 8; VK_ESC = $0F; VK_ENTER = $1E;
  HWND_DESKTOP = 1; HWND_TOP = 3;
  SWP_SIZE = 1; SWP_MOVE = 2; SWP_ZORDER = 4; SWP_SHOW = 8; SWP_ACTIVATE = $80; SWP_RESTORE = $1000;
  FCF_TITLEBAR = 1; FCF_SYSMENU = 2; FCF_MINBUTTON = $10; FCF_DLGBORDER = $200;
  MB_YESNO = 4; MB_WARNING = $20; MB_MOVEABLE = $4000; MBID_YES = 6;
  CF_TEXT = 1; CFI_POINTER = $400;
  { menu de la fenetre }
  CM_MARK = 1; CM_COPY = 2; CM_COPYALL = 3; CM_PASTE = 4; CM_FULL = 5; CM_CLOSE = 6; CM_PARAMS = 7;
  { historique (barre de defilement) et boite Parametres }
  WM_VSCROLL = $0031; FCF_VERTSCROLL = $40; FID_SYSMENU = $8002; FID_VERTSCROLL = $8006; SC_SYSMENU = $8007;
  { demande 148 : F10 et Alt seul au programme, Alt+Espace : menu systeme }
  WM_SYSCOMMAND = $0021; SC_APPMENU = $8006; CMDSRC_ACCELERATOR = 3; VK_SPACE = $10;
  MM_INSERTITEM = $0180; MM_QUERYITEM = $0182; MIS_TEXT = 1; MIS_SEPARATOR = 4;
  SBM_SETSCROLLBAR = $01A0; SBM_SETTHUMBSIZE = $01A6;
  SB_LINEUP = 1; SB_LINEDOWN = 2; SB_PAGEUP = 3; SB_PAGEDOWN = 4; SB_SLIDERTRACK = 5; SB_SLIDERPOSITION = 6;
  VK_PAGEUP = $11; VK_PAGEDOWN = $12; VK_END = $13; VK_HOME = $14; VK_UP = $16; VK_DOWN = $18;
  WC_BUTTON = $FFFF0003; WC_STATIC = $FFFF0005; WC_ENTRYFIELD = $FFFF0006;
  WS_VISIBLE = $80000000; WS_TABSTOP = $00020000; BS_DEFAULT = $0400; SS_TEXT = 1; ES_AUTOSCROLL = 4;
  ES_MARGIN = 8; EM_SETTEXTLIMIT = $0143; MB_OK = 0; MB_ERROR = $40; MB_INFORMATION = $30;
  HistMax = 10000;
  { couleurs du VGA -> couleurs de PM }
  VgaClr : Array[0..15] Of LongInt = (-1, 9, 12, 13, 10, 11, 14, 15, 8, 1, 4, 5, 2, 3, 6, -2);

Var
  CUse, CPid, CFrame, CClient, CSess, CRows, CCols, CCurR, CCurC, CStatus, CCp, CKbd, CFocus : Array[0..MaxCon - 1] Of LongInt;
  CLock, CMou, CFilter, CPtrR, CPtrC, CXlt, CKH, CKT, CPH, CPT, CMark, CMR1, CMC1, CMR2, CMC2 : Array[0..MaxCon - 1] Of LongInt;
  CBtn : Array[0..MaxCon - 1] Of LongInt;   { boutons (fenetre DOS) }
  { boutons logiques tenus (1, 2, 4 : boutons 1 a 3 d'OS/2) et souris
    retenue (WinSetCapture) pendant un glisser, pour la file des
    evenements de la souris du programme (demande 207) }
  CPB, CCapt : Array[0..MaxCon - 1] Of LongInt;
  CPLen, CPPos, COldFrame, CSnapR, CSnapC, CFull, CVisR, CVisC, COrgR, COrgC : Array[0..MaxCon - 1] Of LongInt;
  { curseur de la session cache par son programme (VioSetCurType, attribut
    FFFFh ; KrnSesCtl 18, 7e valeur ; demande 279) : 1 cache, 0 visible }
  CCurHid : Array[0..MaxCon - 1] Of LongInt;
  { hauteur de la bande libre sous le texte quand la zone client est plus
    haute que les lignes visibles (fenetre agrandie) : le texte reste en
    haut, comme sous OS/2, et la bande est peinte en noir }
  CYOff : Array[0..MaxCon - 1] Of LongInt;
  CCw : Array[0..MaxCon - 1] Of LongInt;    { largeur d'une cellule : 8 points, 7 si l'ecran est etroit }
  CAltN : Array[0..MaxCon - 1] Of LongInt;  { Alt seul : compteur du noyau deja vu (KrnKbdCtl 12) }
  CKV, CKX, CKTm : Array[0..MaxCon * 32 - 1] Of LongInt;      { evenements du clavier }
  CPF, CPTm, CPR, CPC : Array[0..MaxCon * 32 - 1] Of LongInt; { evenements de la souris }
  CBuf, CSnap : Array[0..MaxCon * ConCells - 1] Of Byte;      { cellules, image affichee }
  CPaste : Array[0..MaxCon * PasteMax - 1] Of Byte;
  CTitle : Array[0..MaxCon - 1] Of String[60];
  { historique : lignes remontees (0 : ecran de la session), lignes
    gardees par le noyau, lignes poussees vues, lignes ecrites dans le
    fichier ; lignes de l'historique montrees dans la fenetre }
  CBack, CHCnt, CHTot, CFTot : Array[0..MaxCon - 1] Of LongInt;
  CView : Array[0..MaxCon * ConCells - 1] Of Byte;
  HistLines : LongInt;           { Parametres : lignes gardees }
  HistFile : String;             { fichier d'historique ('' : aucun) }
  ParFrame, ParClient, ParCon, ParClassOk : LongInt;
  Creating, ClassesOk, ShieldHab, TaskHmq, SwapBtn, ClipDirty, MenuH, MenuCon, Dummy, InitI : LongInt;
  HookFn, HookPid : Array[0..7] Of LongInt;
  SeamH, SeamObj, SeamAssoc : Array[0..15] Of LongInt;
  VdmSvc : Array[0..7] Of LongInt;
  CommonList : Array[0..MaxCon - 1] Of LongInt;
  DefXlt : Array[0..255] Of Byte;
  Strs : Array[0..255] Of Byte;
  NameZ, NameZ2 : Array[0..127] Of Byte;
  MenuTpl : Array[0..511] Of Byte;
  MenuLen, MenuCnt : LongInt;
  TextBuf : Array[0..4095] Of Byte;
  Qd : Array[0..7] Of LongInt;

{ --- DOSCALLS.DLL et noyau --- }
Function DosSleep(Ms : LongInt) : LongInt; External 'DOSCALLS';
Function DosQueryModuleHandle(PName, PH : LongInt) : LongInt; External 'DOSCALLS';
Function DosQueryProcAddr(H, Ord, PName, PPfn : LongInt) : LongInt; External 'DOSCALLS';
Function KSes(Op, P1, P2 : LongInt) : LongInt; External 'DOSCALLS' Name 'KrnSesCtl';
Function KKbdCtl(Op, V : LongInt) : LongInt; External 'DOSCALLS' Name 'KrnKbdCtl';
Function KGetTickCount : LongInt; External 'DOSCALLS' Name 'GetTickCount';
Function KGetCurrentProcessId : LongInt; External 'DOSCALLS' Name 'GetCurrentProcessId';
Function KrnMonIo(Dev, Op, P : LongInt) : LongInt; External 'DOSCALLS' Name 'KrnMonIo';

{ --- PMWIN.DLL --- }
Function WinRegisterClass(Hab, PName, Proc, Style, Cb : LongInt) : LongInt; External 'PMWIN';
Function WinCreateStdWindow(HPar, Style, PFl, PCls, PTitle, CStyle, Hmod, Id, PClient : LongInt) : LongInt; External 'PMWIN';
Function WinDestroyWindow(H : LongInt) : LongInt; External 'PMWIN';
Function WinDefWindowProc(H, Msg, Mp1, Mp2 : LongInt) : LongInt; External 'PMWIN';
Function WinSysClassProc(H, Msg, Mp1, Mp2 : LongInt) : LongInt; External 'PMWIN' Name 'WINSYSCLASSPROC';
Function WinBeginPaint(H, Hps, P : LongInt) : LongInt; External 'PMWIN';
Function WinEndPaint(Hps : LongInt) : LongInt; External 'PMWIN';
Function WinFillRect(Hps, P, C : LongInt) : LongInt; External 'PMWIN';
Function WinDrawText(Hps, Cch, P, PR, Fg, Bg, Fl : LongInt) : LongInt; External 'PMWIN';
Function WinInvalidateRect(H, P, Inc : LongInt) : LongInt; External 'PMWIN';
Function WinQueryWindowRect(H, P : LongInt) : LongInt; External 'PMWIN';
Function WinSetWindowPos(H, HB, X, Y, Cx, Cy, Fl : LongInt) : LongInt; External 'PMWIN';
Function WinSetFocus(HDesk, H : LongInt) : LongInt; External 'PMWIN';
Function WinQueryFocus(HDesk : LongInt) : LongInt; External 'PMWIN';
Function WinSetActiveWindow(HDesk, H : LongInt) : LongInt; External 'PMWIN';
Function WinSetCapture(HDesk, H : LongInt) : LongInt; External 'PMWIN';
Function WinStartTimer(Hab, H, Id, Dt : LongInt) : LongInt; External 'PMWIN';
Function WinStopTimer(Hab, H, Id : LongInt) : LongInt; External 'PMWIN';
Function WinPostMsg(H, Msg, Mp1, Mp2 : LongInt) : LongInt; External 'PMWIN';
Function WinSubclassWindow(H, Proc : LongInt) : LongInt; External 'PMWIN';
Function WinIsWindow(Hab, H : LongInt) : LongInt; External 'PMWIN';
Function WinMessageBox(HPar, HOwn, PText, PCap, Id, Fl : LongInt) : LongInt; External 'PMWIN';
Function WinCreateMenu(HPar, P : LongInt) : LongInt; External 'PMWIN';
Function WinPopupMenu(HPar, HOwn, HMenu, X, Y, Id, Fs : LongInt) : LongInt; External 'PMWIN';
Function WinOpenClipbrd(Hab : LongInt) : LongInt; External 'PMWIN';
Function WinCloseClipbrd(Hab : LongInt) : LongInt; External 'PMWIN';
Function WinEmptyClipbrd(Hab : LongInt) : LongInt; External 'PMWIN';
Function WinSetClipbrdData(Hab, Data, Fmt, Info : LongInt) : LongInt; External 'PMWIN';
Function WinQueryClipbrdData(Hab, Fmt : LongInt) : LongInt; External 'PMWIN';
Function WinQuerySysValue(HD, Ix : LongInt) : LongInt; External 'PMWIN';
Function WinQueryWindowDC(H : LongInt) : LongInt; External 'PMWIN';

{ --- VIOCALLS.DLL --- }
Function VioGetPSAddress(PPBuf, Hvps : LongInt) : LongInt; External 'VIOCALLS';
Function WinCreateWindow(HPar, PCls, PName, Style, X, Y, Cx, Cy, HOwn, HBehind, Id, PCtl, PPres : LongInt) : LongInt; External 'PMWIN';
Function WinSendMsg(H, Msg, Mp1, Mp2 : LongInt) : LongInt; External 'PMWIN';
Function WinWindowFromID(H, Id : LongInt) : LongInt; External 'PMWIN';
Function WinQueryWindowText(H, Cch, P : LongInt) : LongInt; External 'PMWIN';
Function PrfQueryProfileString(H, A, K, Df, B, M : LongInt) : LongInt; External 'PMMERGE';
Function PrfWriteProfileString(H, A, K, D : LongInt) : LongInt; External 'PMMERGE';
Function DosOpen(PName, PHf, PAct, Cb, Attr, Fl, Mode, PEa : LongInt) : LongInt; External 'DOSCALLS';
Function DosWrite(H, B, Cb, PA : LongInt) : LongInt; External 'DOSCALLS';
Function DosClose(H : LongInt) : LongInt; External 'DOSCALLS';
Function DosSetFilePtr(H, Ib, Method, PActual : LongInt) : LongInt; External 'DOSCALLS';
Function VioQueryVbe(P : LongInt) : LongInt; External 'VIOCALLS' Name 'VIOQUERYVBE';
Function VioGetMode(PMode, Hvio : LongInt) : LongInt; External 'VIOCALLS';
Function VioAvioSize(Hdc, Cx, Cy : LongInt) : LongInt; External 'VIOCALLS' Name 'VIOAVIOSIZE';

{ ==================================================================== }
{ Utilitaires                                                           }
{ ==================================================================== }

Function RdL(A : LongInt) : LongInt;
Type PLong = ^LongInt;
Var Q : PLong;
Begin
  Q := Pointer(A);
  RdL := Q^;
End;

Procedure WrL(A, V : LongInt);
Type PLong = ^LongInt;
Var Q : PLong;
Begin
  Q := Pointer(A);
  Q^ := V;
End;

Function RdB(A : LongInt) : LongInt;
Type PByte = ^Byte;
Var Q : PByte;
Begin
  Q := Pointer(A);
  RdB := Q^;
End;

Procedure WrB(A, V : LongInt);
Type PByte = ^Byte;
Var Q : PByte;
Begin
  Q := Pointer(A);
  Q^ := V;
End;

Procedure WrW(A, V : LongInt);
Begin
  WrB(A, V And 255);
  WrB(A + 1, (V Shr 8) And 255);
End;

Function RdW(A : LongInt) : LongInt;
Begin
  RdW := RdB(A) Or (RdB(A + 1) Shl 8);
End;

Procedure PutZ(A : LongInt; S : String);
Var K : LongInt;
Begin
  For K := 1 To Length(S) Do WrB(A + K - 1, Ord(S[K]));
  WrB(A + Length(S), 0);
End;

Function GetZ(A : LongInt) : String;
Var S : String; K : LongInt;
Begin
  S := ''; K := 0;
  If A <> 0 Then
    While (K < 255) And (RdB(A + K) <> 0) Do
    Begin
      S := S + Chr(RdB(A + K));
      Inc(K);
    End;
  GetZ := S;
End;

Function Z(S : String) : LongInt;
Begin
  PutZ(LongInt(@NameZ), S);
  Z := LongInt(@NameZ);
End;

Function Z2(S : String) : LongInt;
Begin
  PutZ(LongInt(@NameZ2), S);
  Z2 := LongInt(@NameZ2);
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

Function MinI(A, B : LongInt) : LongInt;
Begin
  If A < B Then MinI := A Else MinI := B;
End;

Function MaxI(A, B : LongInt) : LongInt;
Begin
  If A > B Then MaxI := A Else MaxI := B;
End;

Function MyPid : LongInt;
Begin
  MyPid := KGetCurrentProcessId;
End;

{ adresse exportee (convention _System, celle qu'attend PMWIN pour une
  procedure de DLL) du point d'entree d'ordinal N de PMVIOP }
Function ExpAddr(N : LongInt) : LongInt;
Var H, P : LongInt;
Begin
  H := 0; P := 0;
  If DosQueryModuleHandle(Z2('PMVIOP'), LongInt(@H)) = 0 Then
    If DosQueryProcAddr(H, N, 0, LongInt(@P)) <> 0 Then P := 0;
  ExpAddr := P;
End;

Function Alive(Pid : LongInt) : Boolean;
Begin
  Alive := (Pid = 0) Or (Pid = MyPid) Or (KrnMonIo(0, 4, Pid) <> 0);
End;

{ rang de la console du handle H (-1 : invalide) }
Function ConIdx(H : LongInt) : LongInt;
Var I : LongInt;
Begin
  I := H - HconBase;
  If (I < 0) Or (I >= MaxCon) Then I := -1
  Else If CUse[I] = 0 Then I := -1;
  ConIdx := I;
End;

Function ConOfClient(H : LongInt) : LongInt;
Var I, R : LongInt;
Begin
  R := -1;
  For I := 0 To MaxCon - 1 Do
    If (CUse[I] <> 0) And (CClient[I] = H) And (H <> 0) Then R := I;
  ConOfClient := R;
End;

Function ConOfFrame(H : LongInt) : LongInt;
Var I, R : LongInt;
Begin
  R := -1;
  For I := 0 To MaxCon - 1 Do
    If (CUse[I] <> 0) And (CFrame[I] = H) And (H <> 0) Then R := I;
  ConOfFrame := R;
End;

{ adresse des cellules affichees : tampon de la session, ou propre tampon }
Function SrcOf(I : LongInt) : LongInt;
Var Inf : Array[0..7] Of LongInt;
Begin
  SrcOf := LongInt(@CBuf) + I * ConCells;
  If CSess[I] >= 0 Then
    If KSes(18, CSess[I], LongInt(@Inf)) <> 0 Then SrcOf := Inf[0];
End;

{ zone visible : la fenetre (bornee par l'ecran) montre CVisR x CVisC
  cellules a partir de la ligne COrgR et de la colonne COrgC ; la
  cellule (R, C) est en (XOf, YOf) dans la zone client. Une cellule a
  CCw points de large : 8, ou 7 quand les 80 colonnes ne tiendraient pas
  sur l'ecran (640 x 480 : 80 x 8 + cadre + barre de defilement > 640) ;
  le glyphe 8 x 16 perd alors sa derniere colonne, presque toujours vide
  (les caracteres semi-graphiques restent jointifs) }
Function XOf(I, C : LongInt) : LongInt;
Begin
  XOf := (C - COrgC[I]) * CCw[I];
End;

Function YOf(I, R : LongInt) : LongInt;
Begin
  YOf := CYOff[I] + (CVisR[I] - 1 - (R - COrgR[I])) * 16;
End;

{ cellule sous le point (x, y) de la zone client }
Function CellC(I, X : LongInt) : LongInt;
Begin
  CellC := MaxI(0, MinI(CCols[I] - 1, COrgC[I] + S16(X) Div CCw[I]));
End;

Function CellR(I, Y : LongInt) : LongInt;
Begin
  Y := S16(Y) - CYOff[I];
  If Y < 0 Then Y := -16;
  CellR := MaxI(0, MinI(CRows[I] - 1, COrgR[I] + CVisR[I] - 1 - Y Div 16));
End;

Procedure InvalCell(I, R, C : LongInt);
Var Rc : Array[0..3] Of LongInt;
Begin
  If CClient[I] = 0 Then Exit;
  Rc[0] := XOf(I, C); Rc[2] := Rc[0] + CCw[I];
  Rc[1] := YOf(I, R); Rc[3] := Rc[1] + 16;
  Dummy := WinInvalidateRect(CClient[I], LongInt(@Rc), 0);
End;

Procedure InvalRow(I, R : LongInt);
Var Rc : Array[0..3] Of LongInt;
Begin
  If CClient[I] = 0 Then Exit;
  Rc[0] := 0; Rc[2] := CVisC[I] * CCw[I];
  Rc[1] := YOf(I, R); Rc[3] := Rc[1] + 16;
  Dummy := WinInvalidateRect(CClient[I], LongInt(@Rc), 0);
End;

{ la zone visible suit le curseur de la session }
Procedure Follow(I, R, C : LongInt);
Var R0, C0 : LongInt;
Begin
  R0 := COrgR[I]; C0 := COrgC[I];
  If R < COrgR[I] Then COrgR[I] := R;
  If R >= COrgR[I] + CVisR[I] Then COrgR[I] := R - CVisR[I] + 1;
  If C < COrgC[I] Then COrgC[I] := C;
  If C >= COrgC[I] + CVisC[I] Then COrgC[I] := C - CVisC[I] + 1;
  COrgR[I] := MaxI(0, MinI(COrgR[I], CRows[I] - CVisR[I]));
  COrgC[I] := MaxI(0, MinI(COrgC[I], CCols[I] - CVisC[I]));
  If ((R0 <> COrgR[I]) Or (C0 <> COrgC[I])) And (CClient[I] <> 0) Then
    Dummy := WinInvalidateRect(CClient[I], 0, 0);
End;

{ nouvelle taille de la zone client (WM_SIZE) : cellules visibles }
Procedure ConSize(I, Cx, Cy : LongInt);
Begin
  If (Cx <= 0) Or (Cy <= 0) Then Exit;
  CVisC[I] := MaxI(1, MinI(CCols[I], Cx Div CCw[I])); CVisR[I] := MaxI(1, MinI(CRows[I], Cy Div 16));
  CYOff[I] := MaxI(0, Cy - CVisR[I] * 16);
  COrgR[I] := MaxI(0, MinI(COrgR[I], CRows[I] - CVisR[I]));
  COrgC[I] := MaxI(0, MinI(COrgC[I], CCols[I] - CVisC[I]));
  If CSnapR[I] >= 0 Then Follow(I, CSnapR[I], CSnapC[I]);
  If CClient[I] <> 0 Then Dummy := WinInvalidateRect(CClient[I], 0, 0);
End;

{ ==================================================================== }
{ Historique : lignes sorties en haut de l'ecran de la session          }
{ ==================================================================== }
{ Le noyau garde les lignes qui quittent l'ecran de la session dans un  }
{ tampon circulaire (KrnSesCtl 22 : taille ; 23 : lecture). La barre de }
{ defilement verticale, Maj+Pg.prec./Pg.suiv. et Maj+fleches remontent }
{ dans cet historique ; une touche frappee ramene a l'ecran. Parametres }
{ (menu systeme ou bouton 2) : nombre de lignes gardees et fichier ou   }
{ elles sont aussi ecrites (OS2.INI, application PMVIOP).               }

Function IStr(V : LongInt) : String;
Var S : String;
Begin
  Str(V, S);
  IStr := S;
End;

Procedure LoadPrefs;
Var B : Array[0..299] Of Byte; S : String; V, E : LongInt;
Begin
  HistLines := 1000; HistFile := '';
  B[0] := 0;
  Dummy := PrfQueryProfileString(-1, Z('PMVIOP'), Z2('LIGNES'), 0, LongInt(@B), 32);
  S := GetZ(LongInt(@B));
  If S <> '' Then
  Begin
    Val(S, V, E);
    If (E = 0) And (V >= 0) And (V <= HistMax) Then HistLines := V;
  End;
  B[0] := 0;
  Dummy := PrfQueryProfileString(-1, Z('PMVIOP'), Z2('FICHIER'), 0, LongInt(@B), 260);
  HistFile := GetZ(LongInt(@B));
End;

Procedure SavePrefs;
Begin
  PutZ(LongInt(@TextBuf), IStr(HistLines));
  Dummy := PrfWriteProfileString(-1, Z('PMVIOP'), Z2('LIGNES'), LongInt(@TextBuf));
  PutZ(LongInt(@TextBuf), HistFile);
  Dummy := PrfWriteProfileString(-1, Z('PMVIOP'), Z2('FICHIER'), LongInt(@TextBuf));
End;

{ historique de la session : lignes gardees, lignes poussees (Tot) ;
  N lignes a partir de First copiees en Dst }
Function HistRead(I, First, N, Dst : LongInt; Var Tot : LongInt) : LongInt;
Var Blk : Array[0..4] Of LongInt;
Begin
  Blk[0] := First; Blk[1] := N; Blk[2] := Dst; Blk[3] := 0; Blk[4] := 0;
  HistRead := 0; Tot := 0;
  If CSess[I] < 0 Then Exit;
  HistRead := KSes(23, CSess[I], LongInt(@Blk));
  Tot := Blk[3];
End;

{ adresse de la ligne R (0 a CRows-1) de la vue : historique ou ecran }
Function RowAddr(I, R, Src : LongInt) : LongInt;
Var Idx : LongInt;
Begin
  If CBack[I] <= 0 Then RowAddr := Src + R * CCols[I] * 2
  Else
  Begin
    Idx := CHCnt[I] - CBack[I] + R;
    If Idx >= CHCnt[I] Then RowAddr := Src + (Idx - CHCnt[I]) * CCols[I] * 2
    Else RowAddr := LongInt(@CView) + I * ConCells + R * CCols[I] * 2;
  End;
End;

{ lignes de l'historique visibles dans la vue }
Procedure LoadView(I : LongInt);
Var Top, N, Tot : LongInt;
Begin
  If CBack[I] <= 0 Then Exit;
  Top := CHCnt[I] - CBack[I];
  N := MinI(CRows[I], CHCnt[I] - Top);
  If N > 0 Then Dummy := HistRead(I, Top, N, LongInt(@CView) + I * ConCells, Tot);
End;

Procedure UpdScroll(I : LongInt);
Var Sb : LongInt;
Begin
  If CFrame[I] = 0 Then Exit;
  Sb := WinWindowFromID(CFrame[I], FID_VERTSCROLL);
  If Sb = 0 Then Exit;
  Dummy := WinSendMsg(Sb, SBM_SETSCROLLBAR, CHCnt[I] - CBack[I], (CHCnt[I] Shl 16) And $FFFF0000);
  Dummy := WinSendMsg(Sb, SBM_SETTHUMBSIZE, (CRows[I] And $FFFF) Or ((CHCnt[I] + CRows[I]) Shl 16), 0);
End;

{ remonter de B lignes dans l'historique (0 : ecran de la session) }
Procedure ScrollBack(I, B : LongInt);
Begin
  If B > CHCnt[I] Then B := CHCnt[I];
  If B < 0 Then B := 0;
  If B = CBack[I] Then Exit;
  CBack[I] := B;
  LoadView(I);
  UpdScroll(I);
  If CClient[I] <> 0 Then Dummy := WinInvalidateRect(CClient[I], 0, 0);
End;

{ ligne de cellules -> texte (espaces de fin retires), CR LF ; ajoute
  en Buf a partir de N }
Procedure CellLine(A, Cols : LongInt; Var N : LongInt);
Var C, L, Ch : LongInt;
Begin
  L := N;
  For C := 0 To Cols - 1 Do
  Begin
    Ch := RdB(A + C * 2);
    If Ch = 0 Then Ch := 32;
    TextBuf[N] := Ch;
    Inc(N);
    If Ch <> 32 Then L := N;
  End;
  N := L;
  TextBuf[N] := 13; TextBuf[N + 1] := 10; N := N + 2;
End;

{ ajouter TextBuf[0..N-1] au fichier d'historique }
Procedure FileAppend(N : LongInt);
Var H, A : LongInt;
Begin
  If (HistFile = '') Or (N <= 0) Then Exit;
  H := 0; A := 0;
  { ouvrir ou creer, ecriture seule, refus d'ecriture aux autres }
  If DosOpen(Z(HistFile), LongInt(@H), LongInt(@A), 0, 0, $11, $21, 0) <> 0 Then Exit;
  Dummy := DosSetFilePtr(H, 0, 2, LongInt(@A));
  Dummy := DosWrite(H, LongInt(@TextBuf), N, LongInt(@A));
  Dummy := DosClose(H);
End;

{ nouvelles lignes de l'historique vers le fichier (par groupes) }
Procedure HistToFile(I : LongInt);
Var New, First, K, N, Tot : LongInt; Line : Array[0..319] Of Byte;
Begin
  New := CHTot[I] - CFTot[I];
  CFTot[I] := CHTot[I];
  If (HistFile = '') Or (New <= 0) Then Exit;
  If New > CHCnt[I] Then New := CHCnt[I];
  First := CHCnt[I] - New;
  N := 0;
  For K := 0 To New - 1 Do
  Begin
    If HistRead(I, First + K, 1, LongInt(@Line), Tot) > 0 Then CellLine(LongInt(@Line), CCols[I], N);
    If N > 3600 Then
    Begin
      FileAppend(N);
      N := 0;
    End;
  End;
  FileAppend(N);
End;

{ fermeture : l'ecran (jusqu'a la ligne du curseur) va aussi au fichier }
Procedure ScreenToFile(I : LongInt);
Var R, N, Src, Last : LongInt;
Begin
  If (HistFile = '') Or (CSess[I] < 0) Then Exit;
  HistToFile(I);
  Src := SrcOf(I);
  Last := CSnapR[I];
  If (Last < 0) Or (Last >= CRows[I]) Then Last := CRows[I] - 1;
  N := 0;
  For R := 0 To Last Do CellLine(Src + R * CCols[I] * 2, CCols[I], N);
  FileAppend(N);
End;

{ nouvel historique (taille des Parametres) pour la console I }
Procedure HistSetup(I : LongInt);
Begin
  CBack[I] := 0; CHCnt[I] := 0; CHTot[I] := 0; CFTot[I] := 0;
  If CSess[I] >= 0 Then Dummy := KSes(22, CSess[I], HistLines);
  UpdScroll(I);
End;

{ ==================================================================== }
{ Evenements du clavier et de la souris                                 }
{ ==================================================================== }

Procedure KeyQueue(I, V, Xt : LongInt);
Var N : LongInt;
Begin
  N := (CKH[I] + 1) And 31;
  If N = CKT[I] Then Exit;
  CKV[I * 32 + CKH[I]] := V; CKX[I * 32 + CKH[I]] := Xt; CKTm[I * 32 + CKH[I]] := KGetTickCount;
  CKH[I] := N;
End;

{ evenement de la souris pour le programme (MOUEVENTINFO d'OS/2) : fs
  1 deplacement sans bouton, 2, 8, 20h deplacement bouton 1, 2, 3 tenu,
  4, 10h, 40h bouton 1, 2, 3 enfonce (sans deplacement), 0 relachement
  (plus aucun bouton), 100h et 200h molette vers le haut, vers le bas.
  Le relachement (0) n'est jamais filtre. Deux deplacements de suite de
  meme nature n'en font qu'un (la position du dernier) : la file de 32
  evenements ne se remplit pas pendant un glisser et le relachement
  n'est pas perdu. }
Procedure PtrQueue(I, Fs : LongInt);
Var N, L : LongInt;
Begin
  If (CMou[I] = 0) Or ((Fs <> 0) And ((Fs And CFilter[I]) = Fs)) Then Exit;
  If ((Fs And $2B) <> 0) And ((Fs And Not $2B) = 0) And (CPH[I] <> CPT[I]) Then
  Begin
    L := I * 32 + ((CPH[I] + 31) And 31);
    If CPF[L] = Fs Then
    Begin
      CPTm[L] := KGetTickCount; CPR[L] := CPtrR[I]; CPC[L] := CPtrC[I];
      Exit;
    End;
  End;
  N := (CPH[I] + 1) And 31;
  If N = CPT[I] Then Exit;
  CPF[I * 32 + CPH[I]] := Fs; CPTm[I * 32 + CPH[I]] := KGetTickCount;
  CPR[I * 32 + CPH[I]] := CPtrR[I]; CPC[I * 32 + CPH[I]] := CPtrC[I];
  CPH[I] := N;
End;

{ code etendu du BIOS d'une touche sans caractere (celui du WM_CHAR de
  PM : Ctrl+fleches 73h, 74h, 8Dh, 91h, Ctrl+Debut 77h, Ctrl+Fin 75h,
  Ctrl+Pg.prec. 84h, Ctrl+Pg.suiv. 76h, Ctrl+Inser 92h, Ctrl+Suppr 93h,
  Ctrl+Tab 94h, Alt+touches de deplacement 97h-A3h, Maj/Ctrl/Alt+F1..F10
  54h-71h, F11/F12 avec Maj, Ctrl ou Alt 85h-8Ch) -> code de balayage
  de la touche : la file du clavier de la session attend le code de la
  touche, que KBDCALLS traduit avec l'etat des touches (Ctrl, Alt, Maj) ;
  un code etendu y etait pris pour une touche inconnue et perdu }
Function RawScan(Sc : LongInt) : LongInt;
Var R : LongInt;
Begin
  R := Sc;
  Case Sc Of
    $73 : R := $4B;
    $74 : R := $4D;
    $75 : R := $4F;
    $76 : R := $51;
    $77 : R := $47;
    $84 : R := $49;
    $8D : R := $48;
    $91 : R := $50;
    $92 : R := $52;
    $93 : R := $53;
    $94 : R := $0F;
    $97..$A3 : R := Sc - $50;
    $54..$5D : R := Sc - $19;
    $5E..$67 : R := Sc - $23;
    $68..$71 : R := Sc - $2D;
    $85, $87, $89, $8B : R := $57;
    $86, $88, $8A, $8C : R := $58;
  End;
  RawScan := R;
End;

{ touche (caractere + code Shl 8, etat) : a la session, et aux lecteurs
  de la console (WinConsoleReadKeyEvent) }
Procedure KeyTo(I, V, Xt : LongInt);
Var Kv : Array[0..1] Of LongInt;
Begin
  If CSess[I] >= 0 Then
  Begin
    Kv[0] := V; Kv[1] := Xt;
    Dummy := KSes(19, CSess[I], LongInt(@Kv));
  End;
  If CKbd[I] <> 0 Then KeyQueue(I, V, Xt);
End;

{ demande 148 : Alt seul dans la fenetre (enfonce puis relache sans autre
  touche, compte par le noyau : KrnKbdCtl 12) : comme en plein ecran, il va
  au programme : rapports d'etat d'Alt (enfonce $40000, relache $60000)
  dans la file de la session (lus en mode de rapport, KrnKbdCtl 2 ; les
  autres lecteurs les sautent) ; dans la file de la console
  (WinConsoleReadKeyEvent), un evenement code 38h sans caractere ni Alt }
Procedure AltAlone(I : LongInt);
Var Kv : Array[0..1] Of LongInt;
Begin
  If CSess[I] >= 0 Then
  Begin
    Kv[0] := $3800; Kv[1] := $40008;
    Dummy := KSes(19, CSess[I], LongInt(@Kv));
    Kv[0] := $3800; Kv[1] := $60000;
    Dummy := KSes(19, CSess[I], LongInt(@Kv));
  End;
  If CKbd[I] <> 0 Then KeyQueue(I, $3800, $60000);
End;

{ ==================================================================== }
{ Dessin de la console                                                  }
{ ==================================================================== }

Function InSel(I, R, C : LongInt) : Boolean;
Begin
  InSel := (CMark[I] <> 0) And (R >= MinI(CMR1[I], CMR2[I])) And (R <= MaxI(CMR1[I], CMR2[I])) And
           (C >= MinI(CMC1[I], CMC2[I])) And (C <= MaxI(CMC1[I], CMC2[I]));
End;

Procedure PaintCon(I, H : LongInt);
Var Hps, R, C, C0, A, A0, Src, N, Fg, Bg, Ch, RE, CE, K : LongInt; Rc, Rp : Array[0..3] Of LongInt; B : Array[0..95] Of Byte;
    S0, S : Boolean;
Begin
  Hps := WinBeginPaint(H, 0, LongInt(@Rp));
  If Hps = 0 Then Exit;
  Dummy := WinQueryWindowRect(H, LongInt(@Rc));
  Src := SrcOf(I);
  RE := MinI(CRows[I], COrgR[I] + CVisR[I]); CE := MinI(CCols[I], COrgC[I] + CVisC[I]);
  { fenetre plus grande que le texte (agrandie) : bandes libres a droite
    et en bas peintes en noir, au lieu du fond blanc de la zone client }
  If (Rc[2] > CVisC[I] * CCw[I]) Or (CYOff[I] > 0) Then
  Begin
    If Rc[2] > CVisC[I] * CCw[I] Then
    Begin
      Rc[0] := CVisC[I] * CCw[I]; Rc[1] := 0;
      Dummy := WinFillRect(Hps, LongInt(@Rc), VgaClr[0]);
    End;
    If CYOff[I] > 0 Then
    Begin
      Rc[0] := 0; Rc[1] := 0; Rc[3] := CYOff[I];
      Dummy := WinFillRect(Hps, LongInt(@Rc), VgaClr[0]);
    End;
  End;
  For R := COrgR[I] To RE - 1 Do
  Begin
    C := COrgC[I];
    While C < CE Do
    Begin
      C0 := C; A0 := RdB(RowAddr(I, R, Src) + C * 2 + 1); S0 := InSel(I, R, C);
      N := 0;
      While C < CE Do
      Begin
        A := RdB(RowAddr(I, R, Src) + C * 2 + 1); S := InSel(I, R, C);
        If (A <> A0) Or (S <> S0) Then Break;
        Ch := RdB(RowAddr(I, R, Src) + C * 2);
        If Ch = 0 Then Ch := 32;
        B[N] := Ch;
        Inc(N); Inc(C);
      End;
      Fg := VgaClr[A0 And 15]; Bg := VgaClr[(A0 Shr 4) And 7];
      If S0 Then
      Begin
        A := Fg; Fg := Bg; Bg := A;
      End;
      Rc[1] := YOf(I, R); Rc[3] := Rc[1] + 16;
      If CCw[I] = 8 Then
      Begin
        Rc[0] := XOf(I, C0); Rc[2] := XOf(I, C);
        Dummy := WinDrawText(Hps, N, LongInt(@B), LongInt(@Rc), Fg, Bg, 0);
      End
      Else
        { cellules de 7 points : un caractere a la fois, de gauche a
          droite ; le suivant recouvre la 8e colonne du precedent }
        For K := 0 To N - 1 Do
        Begin
          Rc[0] := XOf(I, C0 + K); Rc[2] := Rc[0] + 8;
          Dummy := WinDrawText(Hps, 1, LongInt(@B[K]), LongInt(@Rc), Fg, Bg, 0);
        End;
    End;
  End;
  { curseur (session) : trait sous la cellule, sauf s'il est cache }
  If (CSess[I] >= 0) And (CBack[I] = 0) And (CCurHid[I] = 0) And (CSnapR[I] >= COrgR[I]) And (CSnapR[I] < RE) And (CSnapC[I] >= COrgC[I]) And
     (CSnapC[I] < CE) Then
  Begin
    Rc[0] := XOf(I, CSnapC[I]); Rc[2] := Rc[0] + CCw[I]; Rc[1] := YOf(I, CSnapR[I]) + 1; Rc[3] := Rc[1] + 2;
    Dummy := WinFillRect(Hps, LongInt(@Rc), -2);
  End;
  Dummy := WinEndPaint(Hps);
End;

{ session : lignes changees et curseur redessines ; fermeture quand la
  session n'existe plus (programme termine) }
Procedure RefreshCon(I : LongInt);
Var Inf : Array[0..7] Of LongInt; R, K, Src, Base, Cnt, Tot : LongInt; Diff : Boolean; Kv : Array[0..1] Of LongInt;
Begin
  If CSess[I] < 0 Then Exit;
  Inf[6] := 0;
  If KSes(18, CSess[I], LongInt(@Inf)) = 0 Then
  Begin
    { la session n'existe plus }
    Dummy := WinPostMsg(CFrame[I], WM_CLOSE, 0, 1);
    Exit;
  End;
  { Alt seul pendant que la fenetre a le focus (demande 148) }
  K := KKbdCtl(12, 0);
  If K <> CAltN[I] Then
  Begin
    If (CClient[I] <> 0) And (WinQueryFocus(HWND_DESKTOP) = CClient[I]) Then AltAlone(I);
    CAltN[I] := K;
  End;
  { texte colle : envoye au programme quelques caracteres a la fois }
  K := 0;
  While (CPPos[I] < CPLen[I]) And (K < 6) Do
  Begin
    Kv[0] := CPaste[I * PasteMax + CPPos[I]]; Kv[1] := 0;
    If KSes(19, CSess[I], LongInt(@Kv)) = 0 Then K := 99
    Else
    Begin
      Inc(CPPos[I]); Inc(K);
    End;
  End;
  If (CStatus[I] And CS_FROZEN) <> 0 Then Exit;
  If CLock[I] > 0 Then Exit;
  { historique : nouvelles lignes (la vue remontee reste sur les memes
    lignes ; fichier d'historique) }
  Cnt := HistRead(I, 0, 0, 0, Tot);
  If (Tot <> CHTot[I]) Or (Cnt <> CHCnt[I]) Then
  Begin
    If CBack[I] > 0 Then CBack[I] := MinI(Cnt, CBack[I] + (Tot - CHTot[I]));
    CHCnt[I] := Cnt; CHTot[I] := Tot;
    HistToFile(I);
    LoadView(I);
    UpdScroll(I);
    If CBack[I] > 0 Then Dummy := WinInvalidateRect(CClient[I], 0, 0);
  End;
  Src := Inf[0]; Base := I * ConCells;
  For R := 0 To CRows[I] - 1 Do
  Begin
    Diff := CFull[I] <> 0;
    K := 0;
    While (Not Diff) And (K < CCols[I] * 2) Do
    Begin
      If RdB(Src + R * CCols[I] * 2 + K) <> CSnap[Base + R * CCols[I] * 2 + K] Then Diff := True;
      Inc(K);
    End;
    If Diff Then
    Begin
      For K := 0 To CCols[I] * 2 - 1 Do CSnap[Base + R * CCols[I] * 2 + K] := RdB(Src + R * CCols[I] * 2 + K);
      { vue remontee : la ligne R de l'ecran est plus bas dans la fenetre }
      If CBack[I] = 0 Then InvalRow(I, R)
      Else If R + CBack[I] < CRows[I] Then InvalRow(I, R + CBack[I]);
    End;
  End;
  CFull[I] := 0;
  { curseur cache ou montre par le programme (demande 279) : avant, la
    fenetre le dessinait toujours }
  If (Inf[6] And 1) <> CCurHid[I] Then
  Begin
    CCurHid[I] := Inf[6] And 1;
    If CSnapR[I] >= 0 Then InvalCell(I, CSnapR[I], CSnapC[I]);
  End;
  If (Inf[1] <> CSnapR[I]) Or (Inf[2] <> CSnapC[I]) Then
  Begin
    If CSnapR[I] >= 0 Then InvalCell(I, CSnapR[I], CSnapC[I]);
    CSnapR[I] := Inf[1]; CSnapC[I] := Inf[2];
    InvalCell(I, CSnapR[I], CSnapC[I]);
    Follow(I, CSnapR[I], CSnapC[I]);
  End;
End;

{ ==================================================================== }
{ Presse-papiers : copier, coller                                       }
{ ==================================================================== }

Procedure CopyCells(I : LongInt; All : Boolean);
Var R, C, R1, R2, C1, C2, N, L, Src, Ch : LongInt;
Begin
  Src := SrcOf(I);
  If All Or (CMark[I] = 0) Then
  Begin
    R1 := 0; R2 := CRows[I] - 1; C1 := 0; C2 := CCols[I] - 1;
  End
  Else
  Begin
    R1 := MinI(CMR1[I], CMR2[I]); R2 := MaxI(CMR1[I], CMR2[I]);
    C1 := MinI(CMC1[I], CMC2[I]); C2 := MaxI(CMC1[I], CMC2[I]);
  End;
  N := 0;
  For R := R1 To R2 Do
  Begin
    L := N;
    For C := C1 To C2 Do
    Begin
      Ch := RdB(RowAddr(I, R, Src) + C * 2);
      If Ch = 0 Then Ch := 32;
      TextBuf[N] := Ch;
      Inc(N);
      If Ch <> 32 Then L := N;
    End;
    N := L;
    If R < R2 Then
    Begin
      TextBuf[N] := 13; TextBuf[N + 1] := 10; N := N + 2;
    End;
  End;
  TextBuf[N] := 0;
  If WinOpenClipbrd(ShieldHab) <> 0 Then
  Begin
    Dummy := WinEmptyClipbrd(ShieldHab);
    Dummy := WinSetClipbrdData(ShieldHab, LongInt(@TextBuf), CF_TEXT, CFI_POINTER);
    Dummy := WinCloseClipbrd(ShieldHab);
  End;
End;

Procedure PasteText(I : LongInt);
Var P, K, N, Ch : LongInt;
Begin
  If WinOpenClipbrd(ShieldHab) = 0 Then Exit;
  P := WinQueryClipbrdData(ShieldHab, CF_TEXT);
  N := 0;
  If P <> 0 Then
  Begin
    K := 0;
    While (RdB(P + K) <> 0) And (N < PasteMax) Do
    Begin
      Ch := RdB(P + K);
      If Ch <> 10 Then
      Begin
        CPaste[I * PasteMax + N] := Ch;
        Inc(N);
      End;
      Inc(K);
    End;
  End;
  Dummy := WinCloseClipbrd(ShieldHab);
  CPLen[I] := N; CPPos[I] := 0;
End;

{ ==================================================================== }
{ Procedures de fenetre                                                 }
{ ==================================================================== }

Procedure MenuAdd(Id : LongInt; S : String);
Begin
  If Id = 0 Then WrW(LongInt(@MenuTpl) + MenuLen, 4) Else WrW(LongInt(@MenuTpl) + MenuLen, 1);
  WrW(LongInt(@MenuTpl) + MenuLen + 2, 0);
  WrW(LongInt(@MenuTpl) + MenuLen + 4, Id);
  MenuLen := MenuLen + 6;
  If Id <> 0 Then
  Begin
    PutZ(LongInt(@MenuTpl) + MenuLen, S);
    MenuLen := MenuLen + Length(S) + 1;
  End;
  Inc(MenuCnt);
End;

Procedure ConMenu(I, X, Y : LongInt);
Begin
  MenuLen := 6; MenuCnt := 0;
  MenuAdd(CM_MARK, '~Marquer');
  MenuAdd(CM_COPY, '~Copier'#9'Ctrl+Inser');
  MenuAdd(CM_COPYALL, '~Tout copier');
  MenuAdd(CM_PASTE, 'C~oller'#9'Maj+Inser');
  MenuAdd(0, '');
  If CSess[I] >= 0 Then MenuAdd(CM_FULL, '~Plein ecran');
  If CSess[I] >= 0 Then MenuAdd(CM_PARAMS, 'P~aram'#138'tres...');
  MenuAdd(CM_CLOSE, '~Fermer');
  WrW(LongInt(@MenuTpl), MenuLen); WrW(LongInt(@MenuTpl) + 2, 0); WrW(LongInt(@MenuTpl) + 4, MenuCnt);
  If MenuH <> 0 Then Dummy := WinDestroyWindow(MenuH);
  MenuH := WinCreateMenu(HWND_DESKTOP, LongInt(@MenuTpl));
  MenuCon := I;
  If MenuH <> 0 Then Dummy := WinPopupMenu(CClient[I], CClient[I], MenuH, X, Y, CM_MARK, 0);
End;

Procedure DestroyCon(I : LongInt);
Var F : LongInt;
Begin
  If (I < 0) Or (I >= MaxCon) Or (CUse[I] = 0) Then Exit;
  F := CFrame[I];
  ScreenToFile(I);
  CUse[I] := 0;
  If ParCon = I Then ParCon := -1;
  If CClient[I] <> 0 Then Dummy := WinStopTimer(ShieldHab, CClient[I], 1);
  CClient[I] := 0; CFrame[I] := 0;
  CommonList[I] := 0;
  If F <> 0 Then Dummy := WinDestroyWindow(F);
End;

{ fermer : avec un programme en cours dans la session, confirmation puis
  fin des processus de la session }
Procedure CloseCon(I : LongInt; Ask : Boolean);
Var Inf : Array[0..7] Of LongInt;
Begin
  If (CSess[I] >= 0) And (KSes(18, CSess[I], LongInt(@Inf)) <> 0) And (Inf[5] > 0) Then
  Begin
    If Ask Then
      If WinMessageBox(HWND_DESKTOP, CFrame[I], Z('Fermer cette fenetre met fin au programme qui s''y execute. ' +
                       'Continuer ?'), Z2(CTitle[I]), 0, MB_YESNO Or MB_WARNING Or MB_MOVEABLE) <> MBID_YES Then Exit;
    Dummy := KSes(20, CSess[I], 0);
  End;
  DestroyCon(I);
End;

{ ==================================================================== }
{ Parametres de la fenetre OS/2 : historique                            }
{ ==================================================================== }

{ article Parametres... a la fin du menu systeme du cadre }
Procedure SysMenuAdd(I : LongInt);
Var Sm, Sub : LongInt; Mi : Array[0..3] Of LongInt;
Begin
  Sm := WinWindowFromID(CFrame[I], FID_SYSMENU);
  If Sm = 0 Then Exit;
  Mi[0] := 0; Mi[1] := 0; Mi[2] := 0; Mi[3] := 0;
  If WinSendMsg(Sm, MM_QUERYITEM, SC_SYSMENU, LongInt(@Mi)) = 0 Then Exit;
  Sub := Mi[2];
  If Sub = 0 Then Exit;
  Mi[0] := $FFFF Or (MIS_SEPARATOR Shl 16); Mi[1] := 0; Mi[2] := 0; Mi[3] := 0;
  Dummy := WinSendMsg(Sub, MM_INSERTITEM, LongInt(@Mi), Z(''));
  Mi[0] := $FFFF Or (MIS_TEXT Shl 16); Mi[1] := CM_PARAMS Shl 16; Mi[2] := 0; Mi[3] := 0;
  Dummy := WinSendMsg(Sub, MM_INSERTITEM, LongInt(@Mi), Z('~Param'#138'tres...'));
End;

Function ParCtl(Cls, Text, Style, X, Y, Cx, Cy, Id : LongInt) : LongInt;
Begin
  ParCtl := WinCreateWindow(ParClient, Cls, Text, Style Or WS_VISIBLE, X, Y, Cx, Cy, ParClient, HWND_TOP, Id, 0, 0);
End;

{ boite Parametres (une a la fois) pour la console I }
Procedure OpenParams(I : LongInt);
Var Fl, Cl, Sw, Sh, E : LongInt;
Begin
  If ParFrame <> 0 Then
  Begin
    Dummy := WinSetActiveWindow(HWND_DESKTOP, ParFrame);
    Exit;
  End;
  LoadPrefs;
  If ParClassOk = 0 Then
  Begin
    Dummy := WinRegisterClass(ShieldHab, Z('PMVIOP_PARAMS'), ExpAddr(200), 0, 0);
    ParClassOk := 1;
  End;
  ParCon := I;
  Fl := FCF_TITLEBAR Or FCF_SYSMENU Or FCF_DLGBORDER;
  Cl := 0;
  ParFrame := WinCreateStdWindow(HWND_DESKTOP, 0, LongInt(@Fl), Z('PMVIOP_PARAMS'),
                                 Z2('Param'#138'tres - ' + CTitle[I]), 0, 0, 0, LongInt(@Cl));
  If ParFrame = 0 Then Exit;
  ParClient := Cl;
  Sw := WinQuerySysValue(HWND_DESKTOP, 20); Sh := WinQuerySysValue(HWND_DESKTOP, 21);
  Dummy := WinSetWindowPos(ParFrame, HWND_TOP, MaxI(0, (Sw - 440) Div 2), MaxI(0, (Sh - 200) Div 2), 440, 200,
                           SWP_SIZE Or SWP_MOVE);
  E := ParCtl(WC_ENTRYFIELD, Z(IStr(HistLines)), ES_MARGIN Or ES_AUTOSCROLL Or WS_TABSTOP, 352, 126, 64, 20, 11);
  Dummy := WinSendMsg(E, EM_SETTEXTLIMIT, 5, 0);
  E := ParCtl(WC_ENTRYFIELD, Z(HistFile), ES_MARGIN Or ES_AUTOSCROLL Or WS_TABSTOP, 12, 74, 404, 20, 13);
  Dummy := WinSendMsg(E, EM_SETTEXTLIMIT, 250, 0);
  Dummy := ParCtl(WC_BUTTON, Z('OK'), BS_DEFAULT Or WS_TABSTOP, 110, 10, 96, 28, 1);
  Dummy := ParCtl(WC_BUTTON, Z('Annuler'), WS_TABSTOP, 230, 10, 96, 28, 2);
  Dummy := WinSetWindowPos(ParFrame, HWND_TOP, 0, 0, 0, 0, SWP_SHOW Or SWP_ZORDER Or SWP_ACTIVATE);
  Dummy := WinSetFocus(HWND_DESKTOP, WinWindowFromID(ParClient, 11));
End;

Procedure CloseParams;
Var F : LongInt;
Begin
  F := ParFrame;
  ParFrame := 0; ParClient := 0;
  If F <> 0 Then Dummy := WinDestroyWindow(F);
  If (ParCon >= 0) And (ParCon < MaxCon) And (CUse[ParCon] <> 0) And (CClient[ParCon] <> 0) Then
    Dummy := WinSetFocus(HWND_DESKTOP, CClient[ParCon]);
End;

{ OK : nombre de lignes et fichier retenus (OS2.INI) ; l'historique de
  la console est refait a la nouvelle taille }
Procedure ApplyParams;
Var B : Array[0..299] Of Byte; S : String; V, E, K, Old : LongInt; F : String;
Begin
  B[0] := 0;
  Dummy := WinQueryWindowText(WinWindowFromID(ParClient, 11), 16, LongInt(@B));
  S := GetZ(LongInt(@B));
  While (S <> '') And (S[1] = ' ') Do Delete(S, 1, 1);
  While (S <> '') And (S[Length(S)] = ' ') Do Delete(S, Length(S), 1);
  Val(S, V, E);
  If (E <> 0) Or (V < 0) Or (V > HistMax) Then
  Begin
    Dummy := WinMessageBox(HWND_DESKTOP, ParFrame, Z('Le nombre de lignes doit '#136'tre compris entre 0 et 10000.'),
                           Z2('Param'#138'tres'), 0, MB_OK Or MB_ERROR Or MB_MOVEABLE);
    Exit;
  End;
  B[0] := 0;
  Dummy := WinQueryWindowText(WinWindowFromID(ParClient, 13), 255, LongInt(@B));
  F := GetZ(LongInt(@B));
  While (F <> '') And (F[1] = ' ') Do Delete(F, 1, 1);
  While (F <> '') And (F[Length(F)] = ' ') Do Delete(F, Length(F), 1);
  Old := HistLines;
  HistLines := V; HistFile := F;
  SavePrefs;
  { nouvelle taille : l'historique des fenetres OS/2 ouvertes est refait }
  If V <> Old Then
    For K := 0 To MaxCon - 1 Do
      If (CUse[K] <> 0) And (CSess[K] >= 0) Then
      Begin
        HistSetup(K);
        If CClient[K] <> 0 Then Dummy := WinInvalidateRect(CClient[K], 0, 0);
      End;
  { le fichier recoit les lignes a partir de maintenant }
  For K := 0 To MaxCon - 1 Do
    If (CUse[K] <> 0) And (CSess[K] >= 0) Then CFTot[K] := CHTot[K];
  CloseParams;
End;

{ texte de la boite sur son fond gris (sans controle statique) }
Procedure ParText(Hps, X, Y : LongInt; S : String);
Var Rc : Array[0..3] Of LongInt;
Begin
  PutZ(LongInt(@TextBuf), S);
  Rc[0] := X; Rc[1] := Y; Rc[2] := X + Length(S) * 8; Rc[3] := Y + 16;
  Dummy := WinDrawText(Hps, Length(S), LongInt(@TextBuf), LongInt(@Rc), -1, 15, 0);
End;

{ Tab, Maj+Tab : controle suivant ou precedent (lignes, fichier, OK,
  Annuler) }
Procedure ParTab(Back : Boolean);
Var Ids : Array[0..3] Of LongInt; F, K, N : LongInt;
Begin
  Ids[0] := 11; Ids[1] := 13; Ids[2] := 1; Ids[3] := 2;
  F := WinQueryFocus(HWND_DESKTOP);
  N := 0;
  For K := 0 To 3 Do
    If WinWindowFromID(ParClient, Ids[K]) = F Then N := K;
  If Back Then N := (N + 3) Mod 4 Else N := (N + 1) Mod 4;
  Dummy := WinSetFocus(HWND_DESKTOP, WinWindowFromID(ParClient, Ids[N]));
End;

Function ParamsWindowProc(H, Msg, Mp1, Mp2 : LongInt) : LongInt;
Var Hps : LongInt; Rc : Array[0..3] Of LongInt;
Begin
  ParamsWindowProc := 0;
  Case Msg Of
    WM_PAINT :
      Begin
        Hps := WinBeginPaint(H, 0, 0);
        Dummy := WinQueryWindowRect(H, LongInt(@Rc));
        Dummy := WinFillRect(Hps, LongInt(@Rc), 15);
        ParText(Hps, 12, 128, 'Historique : lignes gard'#130'es (0 '#133' 10000) :');
        ParText(Hps, 12, 98, 'Fichier o'#151' conserver l''historique (facultatif) :');
        ParText(Hps, 12, 52, '(exemple : C:\HISTO.TXT ; vide : aucun fichier)');
        Dummy := WinEndPaint(Hps);
      End;
    WM_COMMAND :
      Case Lo16(Mp1) Of
        1 : ApplyParams;
        2 : CloseParams;
      End;
    WM_CHAR :
      If ((Lo16(Mp1) And KC_KEYUP) = 0) And ((Lo16(Mp1) And KC_VIRTUALKEY) <> 0) And
         ((Hi16(Mp2) = VK_TAB) Or (Hi16(Mp2) = VK_BACKTAB)) Then ParTab(Hi16(Mp2) = VK_BACKTAB)
      Else If ((Lo16(Mp1) And KC_KEYUP) = 0) And ((Lo16(Mp1) And KC_VIRTUALKEY) <> 0) And
         ((Hi16(Mp2) = VK_NEWLINE) Or (Hi16(Mp2) = VK_ENTER)) Then ApplyParams
      Else If ((Lo16(Mp1) And KC_KEYUP) = 0) And ((Lo16(Mp1) And KC_VIRTUALKEY) <> 0) And (Hi16(Mp2) = VK_ESC) Then
        CloseParams
      Else ParamsWindowProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
    WM_CLOSE : CloseParams;
  Else
    ParamsWindowProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
  End;
End;

Function VioShieldWindowProc(H, Msg, Mp1, Mp2 : LongInt) : LongInt; Forward;
Function WinDefAVioWindowProc(H, Msg, Mp1, Mp2 : LongInt) : LongInt; Forward;

{ marquage : glisser avec le bouton 1 choisit un rectangle de cellules }
Function MarkingWindowProc(H, Msg, Mp1, Mp2 : LongInt) : LongInt;
Var I, R, C : LongInt;
Begin
  MarkingWindowProc := 1;
  I := ConOfClient(H);
  If I < 0 Then
  Begin
    MarkingWindowProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
    Exit;
  End;
  C := CellC(I, Mp1); R := CellR(I, Mp1 Shr 16);
  Case Msg Of
    WM_BUTTON1DOWN :
      Begin
        CMark[I] := 1; CMR1[I] := R; CMC1[I] := C; CMR2[I] := R; CMC2[I] := C;
        Dummy := WinSetCapture(HWND_DESKTOP, H);
        Dummy := WinInvalidateRect(H, 0, 0);
      End;
    WM_MOUSEMOVE :
      Begin
        If CMark[I] = 1 Then
          If (R <> CMR2[I]) Or (C <> CMC2[I]) Then
          Begin
            CMR2[I] := R; CMC2[I] := C;
            Dummy := WinInvalidateRect(H, 0, 0);
          End;
        MarkingWindowProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
      End;
    WM_BUTTON1UP :
      If CMark[I] = 1 Then
      Begin
        Dummy := WinSetCapture(HWND_DESKTOP, 0);
        CMark[I] := 2; CMR2[I] := R; CMC2[I] := C;
        CStatus[I] := (CStatus[I] And Not CS_MARKING) Or CS_SELECTED;
        Dummy := WinInvalidateRect(H, 0, 0);
      End;
  Else
    MarkingWindowProc := VioShieldWindowProc(H, Msg, Mp1, Mp2);
  End;
End;

Function VioShieldWindowProc(H, Msg, Mp1, Mp2 : LongInt) : LongInt;
Var I, Fl, Ch, Sc, Vk, Xt, Fs, B : LongInt; Mv : Array[0..2] Of LongInt;
Begin
  VioShieldWindowProc := 0;
  I := ConOfClient(H);
  If (I < 0) And (Msg = WM_CREATE) And (Creating >= 0) Then
  Begin
    CClient[Creating] := H;
    Exit;
  End;
  If I < 0 Then
  Begin
    VioShieldWindowProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
    Exit;
  End;
  { second appui d'un double clic : PMWIN envoie WM_BUTTONxDBLCLK a la
    place de WM_BUTTONxDOWN ; c'est un appui pour le programme de la
    session, la machine DOS et le marquage (il etait perdu, et le
    relachement suivant arrivait sans appui ; demande 207) }
  Case Msg Of
    WM_BUTTON1DBLCLK : Msg := WM_BUTTON1DOWN;
    WM_BUTTON2DBLCLK : Msg := WM_BUTTON2DOWN;
    WM_BUTTON3DBLCLK : Msg := WM_BUTTON3DOWN;
  End;
  { marquage en cours : souris a MarkingWindowProc }
  If ((CStatus[I] And CS_MARKING) <> 0) And ((Msg = WM_BUTTON1DOWN) Or (Msg = WM_BUTTON1UP) Or (Msg = WM_MOUSEMOVE)) Then
  Begin
    VioShieldWindowProc := MarkingWindowProc(H, Msg, Mp1, Mp2);
    Exit;
  End;
  If CMark[I] = 1 Then
  Begin
    If (Msg = WM_MOUSEMOVE) Or (Msg = WM_BUTTON1UP) Then
    Begin
      VioShieldWindowProc := MarkingWindowProc(H, Msg, Mp1, Mp2);
      Exit;
    End;
  End;
  Case Msg Of
    WM_PAINT : PaintCon(I, H);
    WM_SIZE : VioShieldWindowProc := WinDefAVioWindowProc(H, Msg, Mp1, Mp2);
    WM_TIMER : If Lo16(Mp1) = 1 Then RefreshCon(I);
    WM_CHAR :
      Begin
        Fl := Lo16(Mp1);
        VioShieldWindowProc := 1;
        If (Fl And KC_KEYUP) <> 0 Then Exit;
        Sc := (Mp1 Shr 24) And 255; Ch := Lo16(Mp2) And 255; Vk := Hi16(Mp2);
        If (Fl And KC_CHAR) = 0 Then Ch := 0;
        { Alt+Espace : menu systeme de la fenetre (F10 et Alt seul vont au
          programme, demande 148) }
        If ((Fl And KC_ALT) <> 0) And ((Fl And (KC_CTRL Or KC_SHIFT)) = 0) And
           ((((Fl And KC_VIRTUALKEY) <> 0) And (Vk = VK_SPACE)) Or (Ch = 32)) Then
        Begin
          Dummy := WinPostMsg(CFrame[I], WM_SYSCOMMAND, SC_SYSMENU, CMDSRC_ACCELERATOR Or $10000);
          Exit;
        End;
        { Maj+Pg.prec., Pg.suiv., fleches, Debut, Fin : historique ; Alt+Maj
          et Ctrl+Maj+fleche vont au programme (bloc et deplacement de
          lignes d'EDIT, demandes 280 et 291) }
        If ((Fl And KC_SHIFT) <> 0) And ((Fl And KC_VIRTUALKEY) <> 0) And (CSess[I] >= 0) And
           ((Fl And KC_ALT) = 0) And
           ((Vk = VK_PAGEUP) Or (Vk = VK_PAGEDOWN) Or
            (((Vk = VK_UP) Or (Vk = VK_DOWN)) And ((Fl And KC_CTRL) = 0)) Or
            (((Vk = VK_HOME) Or (Vk = VK_END)) And ((Fl And KC_CTRL) <> 0))) Then
        Begin
          Case Vk Of
            VK_PAGEUP : ScrollBack(I, CBack[I] + CRows[I] - 1);
            VK_PAGEDOWN : ScrollBack(I, CBack[I] - CRows[I] + 1);
            VK_UP : ScrollBack(I, CBack[I] + 1);
            VK_DOWN : ScrollBack(I, CBack[I] - 1);
            VK_HOME : ScrollBack(I, CHCnt[I]);
            VK_END : ScrollBack(I, 0);
          End;
          Exit;
        End;
        { Maj+Inser : coller ; Ctrl+Inser : copier le rectangle marque (tout
          l'ecran s'il n'y en a pas) ; comme dans les fenetres de PM }
        If ((Fl And KC_VIRTUALKEY) <> 0) And (Vk = VK_INSERT) And ((Fl And KC_ALT) = 0) And
           ((Fl And (KC_SHIFT Or KC_CTRL)) <> 0) Then
        Begin
          If (Fl And KC_CTRL) <> 0 Then
          Begin
            CopyCells(I, CMark[I] = 0);
            If CMark[I] <> 0 Then
            Begin
              CMark[I] := 0; CStatus[I] := CStatus[I] And Not (CS_SELECTED Or CS_MARKING);
              Dummy := WinInvalidateRect(H, 0, 0);
            End;
          End
          Else
          Begin
            If CBack[I] > 0 Then ScrollBack(I, 0);
            PasteText(I);
          End;
          Exit;
        End;
        { une touche pour le programme ramene a l'ecran de la session }
        If (CBack[I] > 0) And (((Fl And KC_CHAR) <> 0) Or ((Fl And KC_VIRTUALKEY) <> 0)) And
           ((Fl And KC_SHIFT) = 0) Or ((Ch <> 0) And (CBack[I] > 0)) Then ScrollBack(I, 0);
        If (Fl And KC_VIRTUALKEY) <> 0 Then
          Case Vk Of
            VK_NEWLINE, VK_ENTER : Ch := 13;
            VK_BACKSPACE : Ch := 8;
            VK_TAB : Ch := 9;
            VK_ESC : Ch := 27;
          End;
        If ((Fl And KC_CTRL) <> 0) And (((Ch >= 65) And (Ch <= 90)) Or ((Ch >= 97) And (Ch <= 122))) Then
          Ch := Ch And $1F;
        If (Fl And KC_ALT) <> 0 Then Ch := 0;
        { traduction de la console (WinConsoleSetCustXt) }
        If CXlt[I] <> 0 Then Ch := RdB(CXlt[I] + Ch);
        Xt := 0;
        If (Fl And KC_SHIFT) <> 0 Then Xt := Xt Or 2;
        If (Fl And KC_CTRL) <> 0 Then Xt := Xt Or 4;
        If (Fl And KC_ALT) <> 0 Then Xt := Xt Or 8;
        If Ch = 0 Then Sc := RawScan(Sc);
        If (Ch = 0) And (Sc >= $47) And (Sc <= $53) Then Xt := Xt Or $10000;
        If CMark[I] <> 0 Then
        Begin
          CMark[I] := 0; CStatus[I] := CStatus[I] And Not (CS_SELECTED Or CS_MARKING);
          Dummy := WinInvalidateRect(H, 0, 0);
        End;
        KeyTo(I, (Sc Shl 8) Or Ch, Xt);
      End;
    WM_MOUSEMOVE, WM_BUTTON1DOWN, WM_BUTTON1UP, WM_BUTTON2DOWN, WM_BUTTON2UP, WM_BUTTON3DOWN, WM_BUTTON3UP :
      Begin
        CPtrC[I] := CellC(I, Mp1); CPtrR[I] := CellR(I, Mp1 Shr 16);
        { boutons logiques tenus (bouton 1 et 2 inverses par SwapBtn) }
        B := 0;
        Case Msg Of
          WM_BUTTON1DOWN, WM_BUTTON1UP : If SwapBtn <> 0 Then B := 2 Else B := 1;
          WM_BUTTON2DOWN, WM_BUTTON2UP : If SwapBtn <> 0 Then B := 1 Else B := 2;
          WM_BUTTON3DOWN, WM_BUTTON3UP : B := 4;
        End;
        Fs := -1;
        Case Msg Of
          WM_MOUSEMOVE :
            Begin
              Fs := 0;
              If (CPB[I] And 1) <> 0 Then Fs := Fs Or 2;
              If (CPB[I] And 2) <> 0 Then Fs := Fs Or 8;
              If (CPB[I] And 4) <> 0 Then Fs := Fs Or 32;
              If Fs = 0 Then Fs := 1;
            End;
          WM_BUTTON1DOWN, WM_BUTTON2DOWN, WM_BUTTON3DOWN :
            Begin
              CPB[I] := CPB[I] Or B;
              If B = 1 Then Fs := 4 Else If B = 2 Then Fs := 16 Else Fs := 64;
            End;
          WM_BUTTON1UP, WM_BUTTON2UP, WM_BUTTON3UP :
            If (CPB[I] And B) <> 0 Then
            Begin
              CPB[I] := CPB[I] And Not B;
              { boutons encore tenus (enfonces, sans deplacement), 0 : aucun }
              Fs := 0;
              If (CPB[I] And 1) <> 0 Then Fs := Fs Or 4;
              If (CPB[I] And 2) <> 0 Then Fs := Fs Or 16;
              If (CPB[I] And 4) <> 0 Then Fs := Fs Or 64;
            End;
        End;
        If Fs >= 0 Then PtrQueue(I, Fs);
        { glisser : la souris reste a la fenetre hors de la zone client
          (position ramenee au bord), jusqu'au relachement }
        If CMou[I] > 0 Then
        Begin
          If (CPB[I] <> 0) And (CCapt[I] = 0) Then
          Begin
            Dummy := WinSetCapture(HWND_DESKTOP, H);
            CCapt[I] := 1;
          End;
        End;
        If (CPB[I] = 0) And (CCapt[I] <> 0) Then
        Begin
          Dummy := WinSetCapture(HWND_DESKTOP, 0);
          CCapt[I] := 0;
        End;
        { session DOS (machine virtuelle) : position et boutons au pilote
          de souris de la machine (INT 33h) }
        If CSess[I] >= 0 Then
        Begin
          Case Msg Of
            WM_BUTTON1DOWN : CBtn[I] := CBtn[I] Or 1;
            WM_BUTTON1UP : CBtn[I] := CBtn[I] And Not 1;
            WM_BUTTON2DOWN : CBtn[I] := CBtn[I] Or 2;
            WM_BUTTON2UP : CBtn[I] := CBtn[I] And Not 2;
            WM_BUTTON3DOWN : CBtn[I] := CBtn[I] Or 4;
            WM_BUTTON3UP : CBtn[I] := CBtn[I] And Not 4;
          End;
          Mv[0] := CPtrR[I]; Mv[1] := CPtrC[I]; Mv[2] := CBtn[I];
          Dummy := KSes(21, CSess[I], LongInt(@Mv));
        End;
        If Msg = WM_BUTTON1DOWN Then
        Begin
          Dummy := WinSetFocus(HWND_DESKTOP, H);
          If CMark[I] <> 0 Then
          Begin
            CMark[I] := 0; CStatus[I] := CStatus[I] And Not CS_SELECTED;
            Dummy := WinInvalidateRect(H, 0, 0);
          End;
        End;
        If Msg = WM_MOUSEMOVE Then VioShieldWindowProc := WinDefWindowProc(H, Msg, Mp1, Mp2)
        Else VioShieldWindowProc := 1;
      End;
    WM_BUTTON2CLICK :
      Begin
        ConMenu(I, S16(Mp1), S16(Mp1 Shr 16));
        VioShieldWindowProc := 1;
      End;
    WM_CONTEXTMENU :
      Begin
        ConMenu(I, CVisC[I] * CCw[I] Div 2, CYOff[I] + CVisR[I] * 8);
        VioShieldWindowProc := 1;
      End;
    WM_VSCROLL :
      Begin
        { molette (mp1 = 0 : pas la barre de defilement) : au programme qui
          lit la souris de la console (evenements 100h et 200h), sauf
          pendant la lecture de l'historique }
        If (Lo16(Mp1) = 0) And (CMou[I] > 0) And (CBack[I] = 0) And
           ((Hi16(Mp2) = SB_LINEUP) Or (Hi16(Mp2) = SB_LINEDOWN)) Then
        Begin
          If Hi16(Mp2) = SB_LINEUP Then PtrQueue(I, $100) Else PtrQueue(I, $200);
          VioShieldWindowProc := 1;
          Exit;
        End;
        Case Hi16(Mp2) Of
          SB_LINEUP : ScrollBack(I, CBack[I] + 1);
          SB_LINEDOWN : ScrollBack(I, CBack[I] - 1);
          SB_PAGEUP : ScrollBack(I, CBack[I] + CRows[I] - 1);
          SB_PAGEDOWN : ScrollBack(I, CBack[I] - CRows[I] + 1);
          SB_SLIDERTRACK, SB_SLIDERPOSITION : ScrollBack(I, CHCnt[I] - S16(Mp2));
        End;
        VioShieldWindowProc := 1;
      End;
    WM_COMMAND :
      Case Lo16(Mp1) Of
        CM_PARAMS : OpenParams(I);
        CM_MARK : CStatus[I] := CStatus[I] Or CS_MARKING;
        CM_COPY : CopyCells(I, False);
        CM_COPYALL : CopyCells(I, True);
        CM_PASTE : PasteText(I);
        CM_FULL : If CSess[I] >= 0 Then Dummy := KSes(3, CSess[I], 0);
        CM_CLOSE : CloseCon(I, True);
      End;
    WM_CLOSE : CloseCon(I, Mp2 = 0);
    WM_DESTROY :
      Begin
        If CUse[I] <> 0 Then
        Begin
          CUse[I] := 0; CommonList[I] := 0; CClient[I] := 0; CFrame[I] := 0;
        End;
      End;
  Else
    VioShieldWindowProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
  End;
End;

{ cadre de la console : fermeture (confirmation si un programme tourne),
  le reste au cadre de PMWIN }
Function ShieldFrameProc(H, Msg, Mp1, Mp2 : LongInt) : LongInt;
Var I : LongInt;
Begin
  I := ConOfFrame(H);
  If (I >= 0) And (Msg = WM_CLOSE) Then
  Begin
    CloseCon(I, Mp2 = 0);
    ShieldFrameProc := 0;
    Exit;
  End;
  { demande 148 : F10 (accelerateur du systeme SC_APPMENU) va au programme
    en mode texte, comme dans une session plein ecran ; le menu systeme
    reste a la souris et a Alt+Espace }
  If (I >= 0) And (Msg = WM_SYSCOMMAND) And (Lo16(Mp1) = SC_APPMENU) And (Lo16(Mp2) = CMDSRC_ACCELERATOR) Then
  Begin
    If CBack[I] > 0 Then ScrollBack(I, 0);
    KeyTo(I, $4400, 0);
    ShieldFrameProc := 0;
    Exit;
  End;
  { Parametres... du menu systeme (icone de la fenetre) }
  If (I >= 0) And (Msg = WM_COMMAND) And (Lo16(Mp1) = CM_PARAMS) Then
  Begin
    OpenParams(I);
    ShieldFrameProc := 0;
    Exit;
  End;
  ShieldFrameProc := WinSysClassProc(H, Msg, Mp1, Mp2);
End;

{ classes de PMVIOP (une fois par systeme : PMVIOP.DLL est partagee) }
Procedure InitClasses(Hab : LongInt);
Begin
  If ClassesOk <> 0 Then Exit;
  Dummy := WinRegisterClass(Hab, Z('PMVIOP_SHIELD'), ExpAddr(26), $10, 8);
  Dummy := WinRegisterClass(Hab, Z('PMVIOP_MARKING'), ExpAddr(29), $10, 8);
  ClassesOk := 1;
End;

{ ==================================================================== }
{ Points d'entree                                                       }
{ ==================================================================== }

Function WinCreateConsole(HwndOwner, PTitle, Fl, PHcon : LongInt) : LongInt;
Var I, K, F, Flags, Cl, S, W, Hh, X, Y, Vc : LongInt; Inf : Array[0..7] Of LongInt;
Begin
  WinCreateConsole := ERROR_INVALID_PARAMETER;
  If PHcon = 0 Then Exit;
  S := -1;
  If (Fl And CON_SESSION) <> 0 Then
  Begin
    S := (Fl Shr 8) And 255;
    If KSes(18, S, LongInt(@Inf)) = 0 Then Exit;
  End;
  F := -1;
  For I := MaxCon - 1 DownTo 0 Do
    If CUse[I] = 0 Then F := I;
  If F < 0 Then
  Begin
    WinCreateConsole := ERROR_NOT_SUPPORTED;
    Exit;
  End;
  InitClasses(ShieldHab);
  CUse[F] := 1; CPid[F] := MyPid; CSess[F] := S; CRows[F] := MaxRows; CCols[F] := MaxCols;
  CCw[F] := 8;
  If S >= 0 Then
  Begin
    CRows[F] := MinI(MaxRows, Inf[3]); CCols[F] := MinI(MaxCols, Inf[4]);
  End;
  CCurR[F] := 0; CCurC[F] := 0; CStatus[F] := 0; CCp[F] := 850; CKbd[F] := 0; CFocus[F] := 0; CLock[F] := 0;
  CMou[F] := 0; CFilter[F] := 0; CPtrR[F] := 0; CPtrC[F] := 0; CBtn[F] := 0; CPB[F] := 0; CCapt[F] := 0; CXlt[F] := 0; CKH[F] := 0; CKT[F] := 0;
  CPH[F] := 0; CPT[F] := 0; CMark[F] := 0; CPLen[F] := 0; CPPos[F] := 0; CSnapR[F] := -1; CSnapC[F] := 0; CCurHid[F] := 0;
  CFull[F] := 1;
  If (Fl And CON_KBD) <> 0 Then CKbd[F] := 1;
  For K := 0 To ConCells - 1 Do
    If (K And 1) = 0 Then CBuf[F * ConCells + K] := 32 Else CBuf[F * ConCells + K] := 7;
  If PTitle <> 0 Then CTitle[F] := GetZ(PTitle) Else CTitle[F] := 'Fenetre OS/2';
  Flags := FCF_TITLEBAR Or FCF_SYSMENU Or FCF_MINBUTTON Or FCF_DLGBORDER;
  { session : barre de defilement de l'historique }
  If S >= 0 Then Flags := Flags Or FCF_VERTSCROLL;
  CBack[F] := 0; CHCnt[F] := 0; CHTot[F] := 0; CFTot[F] := 0;
  Cl := 0;
  Creating := F;
  CFrame[F] := WinCreateStdWindow(HWND_DESKTOP, 0, LongInt(@Flags), Z('PMVIOP_SHIELD'), Z2(CTitle[F]), 0, 0, 0,
                                  LongInt(@Cl));
  Creating := -1;
  If (CFrame[F] = 0) Or (Cl = 0) Then
  Begin
    CUse[F] := 0;
    WinCreateConsole := ERROR_NOT_SUPPORTED;
    Exit;
  End;
  CClient[F] := Cl;
  CAltN[F] := KKbdCtl(12, 0);
  COldFrame[F] := WinSubclassWindow(CFrame[F], ExpAddr(25));
  { fenetre bornee par l'ecran (640 x 480 : les 80 colonnes en cellules
    de 7 points ; si elles ne tiennent toujours pas, la zone visible suit
    le curseur) }
  { cellules de 7 points si les colonnes (avec le cadre et la barre de
    defilement d'une session) ne tiennent pas en 8 points : les 80
    colonnes restent visibles sur un ecran de 640 points }
  CCw[F] := 8;
  If S >= 0 Then K := 24 Else K := 0;
  If CCols[F] * 8 + 8 + K > WinQuerySysValue(HWND_DESKTOP, 20) Then CCw[F] := 7;
  W := MinI(CCols[F] * CCw[F] + 8, WinQuerySysValue(HWND_DESKTOP, 20));
  Hh := MinI(CRows[F] * 16 + 28, WinQuerySysValue(HWND_DESKTOP, 21) - 16);
  CVisC[F] := MinI(CCols[F], (W - 8) Div CCw[F]); CVisR[F] := MinI(CRows[F], (Hh - 28) Div 16);
  W := CVisC[F] * CCw[F] + 8; Hh := CVisR[F] * 16 + 28; CYOff[F] := 0;
  COrgR[F] := 0; COrgC[F] := 0;
  X := MaxI(0, MinI(WinQuerySysValue(HWND_DESKTOP, 20) - W, 24 + F * 20));
  Y := MaxI(0, WinQuerySysValue(HWND_DESKTOP, 21) - Hh - 24 - F * 20);
  If S >= 0 Then
  Begin
    { largeur de la barre de defilement : la zone client garde ses
      colonnes (Vc : colonnes voulues, car le WM_SIZE de WinSetWindowPos
      recalcule CVisC d'apres la zone client reduite) }
    Vc := CVisC[F];
    Dummy := WinSetWindowPos(CFrame[F], HWND_TOP, X, Y, W, Hh, SWP_SIZE Or SWP_MOVE);
    Dummy := WinQueryWindowRect(Cl, LongInt(@Inf));
    CVisC[F] := Vc;
    If (Inf[2] > 0) And (Inf[2] < Vc * CCw[F]) Then
    Begin
      W := W + Vc * CCw[F] - Inf[2];
      If W > WinQuerySysValue(HWND_DESKTOP, 20) Then
      Begin
        W := WinQuerySysValue(HWND_DESKTOP, 20);
        CVisC[F] := MaxI(1, Vc - (Vc * CCw[F] - Inf[2]) Div CCw[F] - 1);
      End;
      X := MaxI(0, MinI(WinQuerySysValue(HWND_DESKTOP, 20) - W, X));
    End;
    { Parametres... dans le menu systeme }
    SysMenuAdd(F);
    LoadPrefs;
    HistSetup(F);
  End;
  If (Fl And CON_VISIBLE) <> 0 Then
    Dummy := WinSetWindowPos(CFrame[F], HWND_TOP, X, Y, W, Hh, SWP_SIZE Or SWP_MOVE Or SWP_ZORDER Or SWP_SHOW Or SWP_ACTIVATE)
  Else Dummy := WinSetWindowPos(CFrame[F], HWND_TOP, X, Y, W, Hh, SWP_SIZE Or SWP_MOVE);
  Dummy := WinStartTimer(ShieldHab, Cl, 1, 120);
  If (Fl And CON_VISIBLE) <> 0 Then Dummy := WinSetFocus(HWND_DESKTOP, Cl);
  CommonList[F] := HconBase + F;
  WrL(PHcon, HconBase + F);
  WinCreateConsole := NO_ERROR;
End;

Function WinDestroyConsole(Hcon : LongInt) : LongInt;
Var I : LongInt;
Begin
  I := ConIdx(Hcon);
  If I < 0 Then
  Begin
    WinDestroyConsole := ERROR_INVALID_HANDLE;
    Exit;
  End;
  DestroyCon(I);
  WinDestroyConsole := NO_ERROR;
End;

{ cellules (2 octets : caractere, attribut) d'un espace AVIO de VIOCALLS
  vers le tampon de la console (sans session) }
Function WinSyncWithPS(Hcon, Hvps : LongInt) : LongInt;
Var I, P, K, R, C, Pc, Pr, Cs : LongInt; Md : Array[0..9] Of LongInt;
Begin
  WinSyncWithPS := ERROR_INVALID_HANDLE;
  I := ConIdx(Hcon);
  If I < 0 Then Exit;
  If CSess[I] >= 0 Then
  Begin
    WinSyncWithPS := ERROR_INVALID_PARAMETER;
    Exit;
  End;
  P := 0;
  If (VioGetPSAddress(LongInt(@P), Hvps) <> 0) Or (P = 0) Then
  Begin
    WinSyncWithPS := ERROR_INVALID_PARAMETER;
    Exit;
  End;
  { dimensions et format du PS : VIOMODEINFO (colonnes, lignes, taille
    du tampon -> 2 ou 4 octets par cellule) }
  WrW(LongInt(@Md), 34);
  If VioGetMode(LongInt(@Md), Hvps) <> 0 Then
  Begin
    WinSyncWithPS := ERROR_INVALID_PARAMETER;
    Exit;
  End;
  Pc := RdW(LongInt(@Md) + 4); Pr := RdW(LongInt(@Md) + 6);
  Cs := 2;
  If (Pc > 0) And (Pr > 0) Then
    If RdL(LongInt(@Md) + 18) >= Pc * Pr * 4 Then Cs := 4;
  For R := 0 To CRows[I] - 1 Do
    For C := 0 To CCols[I] - 1 Do
    Begin
      K := I * ConCells + (R * CCols[I] + C) * 2;
      If (R < Pr) And (C < Pc) Then
      Begin
        CBuf[K] := RdB(P + (R * Pc + C) * Cs); CBuf[K + 1] := RdB(P + (R * Pc + C) * Cs + 1);
      End
      Else
      Begin
        CBuf[K] := 32; CBuf[K + 1] := 7;
      End;
    End;
  If CClient[I] <> 0 Then Dummy := WinInvalidateRect(CClient[I], 0, 0);
  WinSyncWithPS := NO_ERROR;
End;

Function WinConsoleOpenKbd(Hcon : LongInt) : LongInt;
Var I : LongInt;
Begin
  I := ConIdx(Hcon);
  If I < 0 Then WinConsoleOpenKbd := ERROR_INVALID_HANDLE
  Else
  Begin
    CKbd[I] := 1;
    WinConsoleOpenKbd := NO_ERROR;
  End;
End;

Function WinConsoleCloseKbd(Hcon : LongInt) : LongInt;
Var I : LongInt;
Begin
  I := ConIdx(Hcon);
  If I < 0 Then WinConsoleCloseKbd := ERROR_INVALID_HANDLE
  Else
  Begin
    CKbd[I] := 0; CKH[I] := 0; CKT[I] := 0;
    WinConsoleCloseKbd := NO_ERROR;
  End;
End;

Function WinConsoleSetStatus(Hcon, Fl : LongInt) : LongInt;
Var I : LongInt;
Begin
  I := ConIdx(Hcon);
  If I < 0 Then
  Begin
    WinConsoleSetStatus := ERROR_INVALID_HANDLE;
    Exit;
  End;
  If ((CStatus[I] And CS_FROZEN) <> 0) And ((Fl And CS_FROZEN) = 0) Then CFull[I] := 1;
  If (Fl And (CS_MARKING Or CS_SELECTED)) = 0 Then CMark[I] := 0;
  CStatus[I] := Fl And 7;
  If CClient[I] <> 0 Then Dummy := WinInvalidateRect(CClient[I], 0, 0);
  WinConsoleSetStatus := NO_ERROR;
End;

Function WinConsoleGetStatus(Hcon, PFl : LongInt) : LongInt;
Var I : LongInt;
Begin
  I := ConIdx(Hcon);
  If I < 0 Then WinConsoleGetStatus := ERROR_INVALID_HANDLE
  Else If PFl = 0 Then WinConsoleGetStatus := ERROR_INVALID_PARAMETER
  Else
  Begin
    WrL(PFl, CStatus[I]);
    WinConsoleGetStatus := NO_ERROR;
  End;
End;

Function WinConsoleSetCP(Hcon, Cp : LongInt) : LongInt;
Var I : LongInt;
Begin
  I := ConIdx(Hcon);
  If I < 0 Then WinConsoleSetCP := ERROR_INVALID_HANDLE
  Else If (Cp <> 437) And (Cp <> 850) And (Cp <> 852) And (Cp <> 857) And (Cp <> 860) And (Cp <> 861) And
          (Cp <> 863) And (Cp <> 865) And (Cp <> 866) And (Cp <> 869) Then WinConsoleSetCP := ERROR_INVALID_PARAMETER
  Else
  Begin
    CCp[I] := Cp;
    WinConsoleSetCP := NO_ERROR;
  End;
End;

Function WinConsoleGetCP(Hcon, PCp : LongInt) : LongInt;
Var I : LongInt;
Begin
  I := ConIdx(Hcon);
  If I < 0 Then WinConsoleGetCP := ERROR_INVALID_HANDLE
  Else If PCp = 0 Then WinConsoleGetCP := ERROR_INVALID_PARAMETER
  Else
  Begin
    WrL(PCp, CCp[I]);
    WinConsoleGetCP := NO_ERROR;
  End;
End;

{ KBDKEYINFO : chChar, chScan, fbStatus, bNlsShift, fsState (2), time (4) ;
  le caractere passe par la table de la console (ou la table identite) }
Function WinConsoleKbdXlate(Hcon, PKey : LongInt) : LongInt;
Var I, Ch : LongInt;
Begin
  I := ConIdx(Hcon);
  If I < 0 Then
  Begin
    WinConsoleKbdXlate := ERROR_INVALID_HANDLE;
    Exit;
  End;
  If PKey = 0 Then
  Begin
    WinConsoleKbdXlate := ERROR_INVALID_PARAMETER;
    Exit;
  End;
  Ch := RdB(PKey);
  If CXlt[I] <> 0 Then Ch := RdB(CXlt[I] + Ch) Else Ch := DefXlt[Ch];
  WrB(PKey, Ch);
  WrB(PKey + 2, RdB(PKey + 2) Or $40);      { traduction terminee }
  WinConsoleKbdXlate := NO_ERROR;
End;

Function WinConsoleSetCustXt(Hcon, PTable : LongInt) : LongInt;
Var I : LongInt;
Begin
  I := ConIdx(Hcon);
  If I < 0 Then WinConsoleSetCustXt := ERROR_INVALID_HANDLE
  Else
  Begin
    CXlt[I] := PTable;
    WinConsoleSetCustXt := NO_ERROR;
  End;
End;

Function WinConsoleGetFocus(Hcon : LongInt) : LongInt;
Var I : LongInt;
Begin
  I := ConIdx(Hcon);
  If I < 0 Then WinConsoleGetFocus := ERROR_INVALID_HANDLE
  Else If (CFocus[I] <> 0) And (CFocus[I] <> MyPid) And Alive(CFocus[I]) Then WinConsoleGetFocus := ERROR_BUSY
  Else
  Begin
    CFocus[I] := MyPid;
    WinConsoleGetFocus := NO_ERROR;
  End;
End;

Function WinConsoleFreeFocus(Hcon : LongInt) : LongInt;
Var I : LongInt;
Begin
  I := ConIdx(Hcon);
  If I < 0 Then WinConsoleFreeFocus := ERROR_INVALID_HANDLE
  Else If (CFocus[I] <> 0) And (CFocus[I] <> MyPid) And Alive(CFocus[I]) Then WinConsoleFreeFocus := ERROR_BUSY
  Else
  Begin
    CFocus[I] := 0;
    WinConsoleFreeFocus := NO_ERROR;
  End;
End;

Function WinConsoleReadKeyEvent(Hcon, PKey, Wait : LongInt) : LongInt;
Var I, K, T0, V : LongInt;
Begin
  WinConsoleReadKeyEvent := ERROR_INVALID_HANDLE;
  I := ConIdx(Hcon);
  If I < 0 Then Exit;
  If PKey = 0 Then
  Begin
    WinConsoleReadKeyEvent := ERROR_INVALID_PARAMETER;
    Exit;
  End;
  If (CFocus[I] <> 0) And (CFocus[I] <> MyPid) And Alive(CFocus[I]) Then
  Begin
    WinConsoleReadKeyEvent := ERROR_BUSY;
    Exit;
  End;
  T0 := KGetTickCount;
  While (CKH[I] = CKT[I]) And (Wait <> 0) And (CUse[I] <> 0) And (KGetTickCount - T0 < 30000) Do
    Dummy := DosSleep(20);
  If CUse[I] = 0 Then Exit;
  If CKH[I] = CKT[I] Then
  Begin
    If Wait <> 0 Then WinConsoleReadKeyEvent := ERROR_TIMEOUT Else WinConsoleReadKeyEvent := ERROR_NO_DATA;
    Exit;
  End;
  K := I * 32 + CKT[I];
  V := CKV[K];
  WrB(PKey, V And 255); WrB(PKey + 1, (V Shr 8) And 255); WrB(PKey + 2, $40); WrB(PKey + 3, 0);
  WrW(PKey + 4, CKX[K] And $FFFF); WrL(PKey + 6, CKTm[K]);
  CKT[I] := (CKT[I] + 1) And 31;
  WinConsoleReadKeyEvent := NO_ERROR;
End;

Function WinConsoleFlushKeyEvents(Hcon : LongInt) : LongInt;
Var I : LongInt;
Begin
  I := ConIdx(Hcon);
  If I < 0 Then WinConsoleFlushKeyEvents := ERROR_INVALID_HANDLE
  Else
  Begin
    CKT[I] := CKH[I];
    WinConsoleFlushKeyEvents := NO_ERROR;
  End;
End;

Function WinConsoleQueuedPointerEvents(Hcon : LongInt) : LongInt;
Var I : LongInt;
Begin
  I := ConIdx(Hcon);
  If I < 0 Then WinConsoleQueuedPointerEvents := 0
  Else WinConsoleQueuedPointerEvents := (CPH[I] - CPT[I]) And 31;
End;

{ MOUEVENTINFO : fs (2), time (4), row (2), col (2) }
Function WinConsoleReadPointerEvent(Hcon, PEv, Wait : LongInt) : LongInt;
Var I, K, T0 : LongInt;
Begin
  WinConsoleReadPointerEvent := ERROR_INVALID_HANDLE;
  I := ConIdx(Hcon);
  If I < 0 Then Exit;
  If PEv = 0 Then
  Begin
    WinConsoleReadPointerEvent := ERROR_INVALID_PARAMETER;
    Exit;
  End;
  T0 := KGetTickCount;
  While (CPH[I] = CPT[I]) And (Wait <> 0) And (CUse[I] <> 0) And (KGetTickCount - T0 < 30000) Do
    Dummy := DosSleep(20);
  If CUse[I] = 0 Then Exit;
  If CPH[I] = CPT[I] Then
  Begin
    If Wait <> 0 Then WinConsoleReadPointerEvent := ERROR_TIMEOUT Else WinConsoleReadPointerEvent := ERROR_NO_DATA;
    Exit;
  End;
  K := I * 32 + CPT[I];
  WrW(PEv, CPF[K]); WrL(PEv + 2, CPTm[K]); WrW(PEv + 6, CPR[K]); WrW(PEv + 8, CPC[K]);
  CPT[I] := (CPT[I] + 1) And 31;
  WinConsoleReadPointerEvent := NO_ERROR;
End;

Function WinConsoleFlushPointerEvents(Hcon : LongInt) : LongInt;
Var I : LongInt;
Begin
  I := ConIdx(Hcon);
  If I < 0 Then WinConsoleFlushPointerEvents := ERROR_INVALID_HANDLE
  Else
  Begin
    CPT[I] := CPH[I];
    WinConsoleFlushPointerEvents := NO_ERROR;
  End;
End;

Function WinConsoleGetPointerFilterMask(Hcon, PFl : LongInt) : LongInt;
Var I : LongInt;
Begin
  I := ConIdx(Hcon);
  If I < 0 Then WinConsoleGetPointerFilterMask := ERROR_INVALID_HANDLE
  Else If PFl = 0 Then WinConsoleGetPointerFilterMask := ERROR_INVALID_PARAMETER
  Else
  Begin
    WrL(PFl, CFilter[I]);
    WinConsoleGetPointerFilterMask := NO_ERROR;
  End;
End;

Function WinConsoleSetPointerFilterMask(Hcon, Fl : LongInt) : LongInt;
Var I : LongInt;
Begin
  I := ConIdx(Hcon);
  If I < 0 Then WinConsoleSetPointerFilterMask := ERROR_INVALID_HANDLE
  Else
  Begin
    CFilter[I] := Fl And $7F;
    WinConsoleSetPointerFilterMask := NO_ERROR;
  End;
End;

{ position du pointeur en cellules : ligne (2), colonne (2) }
Function WinConsoleGetPtrPos(Hcon, PPos : LongInt) : LongInt;
Var I : LongInt;
Begin
  I := ConIdx(Hcon);
  If I < 0 Then WinConsoleGetPtrPos := ERROR_INVALID_HANDLE
  Else If PPos = 0 Then WinConsoleGetPtrPos := ERROR_INVALID_PARAMETER
  Else
  Begin
    WrW(PPos, CPtrR[I]); WrW(PPos + 2, CPtrC[I]);
    WinConsoleGetPtrPos := NO_ERROR;
  End;
End;

Function WinConsoleSetPtrPos(Hcon, PPos : LongInt) : LongInt;
Var I, R, C : LongInt;
Begin
  WinConsoleSetPtrPos := ERROR_INVALID_HANDLE;
  I := ConIdx(Hcon);
  If I < 0 Then Exit;
  If PPos = 0 Then
  Begin
    WinConsoleSetPtrPos := ERROR_INVALID_PARAMETER;
    Exit;
  End;
  R := RdW(PPos); C := RdW(PPos + 2);
  If (R >= CRows[I]) Or (C >= CCols[I]) Then
  Begin
    WinConsoleSetPtrPos := ERROR_INVALID_PARAMETER;
    Exit;
  End;
  CPtrR[I] := R; CPtrC[I] := C;
  WinConsoleSetPtrPos := NO_ERROR;
End;

{ abandon : fin des programmes de la session, console detruite }
Function WinShieldAbort(Hcon : LongInt) : LongInt;
Var I : LongInt;
Begin
  I := ConIdx(Hcon);
  If I < 0 Then
  Begin
    WinShieldAbort := ERROR_INVALID_HANDLE;
    Exit;
  End;
  CloseCon(I, False);
  WinShieldAbort := NO_ERROR;
End;

Function LockVioPS(Hcon : LongInt) : LongInt;
Var I : LongInt;
Begin
  I := ConIdx(Hcon);
  If I < 0 Then LockVioPS := ERROR_INVALID_HANDLE
  Else
  Begin
    Inc(CLock[I]);
    LockVioPS := NO_ERROR;
  End;
End;

Function UnlockVioPS(Hcon : LongInt) : LongInt;
Var I : LongInt;
Begin
  I := ConIdx(Hcon);
  If I < 0 Then
  Begin
    UnlockVioPS := ERROR_INVALID_HANDLE;
    Exit;
  End;
  If CLock[I] > 0 Then Dec(CLock[I]);
  If (CLock[I] = 0) And (CClient[I] <> 0) Then
  Begin
    CFull[I] := 1;
    Dummy := WinInvalidateRect(CClient[I], 0, 0);
  End;
  UnlockVioPS := NO_ERROR;
End;

{ WinDefAVioWindowProc(hwnd, msg, mp1, mp2) : procedure AVIO par defaut.
  Une application AVIO lui passe tous les WM_SIZE de la fenetre a
  laquelle son espace de presentation AVIO est associe (VioAssociate
  avec le DC de la fenetre, WinOpenWindowDC), avec les parametres recus :
  la taille de la fenetre (mp2 : cx, cy) est gardee dans les PS associes
  (VIOCALLS, VIOAVIOSIZE), qui sont redessines ; pour une console de
  PMVIOP, les cellules visibles sont recalculees. Ce n'est pas un
  remplacement de WinDefWindowProc, que l'application appelle comme
  d'habitude : les autres messages ne sont pas traites (rend 0). }
Function WinDefAVioWindowProc(H, Msg, Mp1, Mp2 : LongInt) : LongInt;
Var I, Hdc : LongInt;
Begin
  WinDefAVioWindowProc := 0;
  If Msg <> WM_SIZE Then Exit;
  Hdc := WinQueryWindowDC(H);
  If Hdc <> 0 Then Dummy := VioAvioSize(Hdc, Lo16(Mp2), Hi16(Mp2));
  I := ConOfClient(H);
  If I >= 0 Then ConSize(I, Lo16(Mp2), Hi16(Mp2));
End;

Function WinConsoleGetKbdHandle(Hcon, PHkbd : LongInt) : LongInt;
Var I : LongInt;
Begin
  I := ConIdx(Hcon);
  If I < 0 Then WinConsoleGetKbdHandle := ERROR_INVALID_HANDLE
  Else If PHkbd = 0 Then WinConsoleGetKbdHandle := ERROR_INVALID_PARAMETER
  Else
  Begin
    WrL(PHkbd, $4B00 + I);
    WinConsoleGetKbdHandle := NO_ERROR;
  End;
End;

Function WinConsoleAttachMouseUser(Hcon : LongInt) : LongInt;
Var I : LongInt;
Begin
  I := ConIdx(Hcon);
  If I < 0 Then WinConsoleAttachMouseUser := ERROR_INVALID_HANDLE
  Else
  Begin
    Inc(CMou[I]);
    WinConsoleAttachMouseUser := NO_ERROR;
  End;
End;

Function WinConsoleDetachMouseUser(Hcon : LongInt) : LongInt;
Var I : LongInt;
Begin
  I := ConIdx(Hcon);
  If I < 0 Then WinConsoleDetachMouseUser := ERROR_INVALID_HANDLE
  Else
  Begin
    If CMou[I] > 0 Then Dec(CMou[I]);
    If CMou[I] = 0 Then CPT[I] := CPH[I];
    WinConsoleDetachMouseUser := NO_ERROR;
  End;
End;

{ sous-classe de la liste des taches : commande 1F00h + rang = montrer la
  console }
Function TaskMgrSubClassProc(H, Msg, Mp1, Mp2 : LongInt) : LongInt;
Var I : LongInt;
Begin
  If (Msg = WM_COMMAND) And (Lo16(Mp1) >= $1F00) And (Lo16(Mp1) < $1F00 + MaxCon) Then
  Begin
    I := Lo16(Mp1) - $1F00;
    If CUse[I] <> 0 Then
      Dummy := WinSetWindowPos(CFrame[I], HWND_TOP, 0, 0, 0, 0, SWP_ZORDER Or SWP_SHOW Or SWP_ACTIVATE Or SWP_RESTORE);
    TaskMgrSubClassProc := 1;
  End
  Else TaskMgrSubClassProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
End;

{ avant le degel : l'ecran est redessine en entier }
Function WinShieldPreThaw(Hcon : LongInt) : LongInt;
Var I : LongInt;
Begin
  I := ConIdx(Hcon);
  If I < 0 Then
  Begin
    WinShieldPreThaw := ERROR_INVALID_HANDLE;
    Exit;
  End;
  CStatus[I] := CStatus[I] And Not CS_FROZEN;
  CFull[I] := 1;
  If CClient[I] <> 0 Then Dummy := WinInvalidateRect(CClient[I], 0, 0);
  WinShieldPreThaw := NO_ERROR;
End;

Function WinInitShield(Hab, Hmq : LongInt) : LongInt;
Begin
  ShieldHab := Hab;
  If Hmq <> 0 Then TaskHmq := Hmq;
  InitClasses(Hab);
  WinInitShield := 1;
End;

{ consoles d'un processus termine (pid, 0 : tous les morts) }
Function Mortician(Pid : LongInt) : LongInt;
Var I, N : LongInt;
Begin
  N := 0;
  For I := 0 To MaxCon - 1 Do
    If (CUse[I] <> 0) And (((Pid <> 0) And (CPid[I] = Pid)) Or ((Pid = 0) And Not Alive(CPid[I]))) Then
    Begin
      DestroyCon(I);
      Inc(N);
    End;
  Mortician := N;
End;

Function UnlockSemaphores : LongInt;
Var I, N : LongInt;
Begin
  N := 0;
  For I := 0 To MaxCon - 1 Do
    If (CUse[I] <> 0) And (CLock[I] > 0) Then
    Begin
      CLock[I] := 0;
      CFull[I] := 1;
      Inc(N);
    End;
  UnlockSemaphores := N;
End;

{ tampon de la console vide, marquage et texte colle oublies }
Function ClearData(Hcon : LongInt) : LongInt;
Var I, K : LongInt;
Begin
  I := ConIdx(Hcon);
  If I < 0 Then
  Begin
    ClearData := ERROR_INVALID_HANDLE;
    Exit;
  End;
  For K := 0 To ConCells - 1 Do
    If (K And 1) = 0 Then CBuf[I * ConCells + K] := 32 Else CBuf[I * ConCells + K] := 7;
  CMark[I] := 0; CPLen[I] := 0; CPPos[I] := 0;
  CStatus[I] := CStatus[I] And Not (CS_MARKING Or CS_SELECTED);
  If CClient[I] <> 0 Then Dummy := WinInvalidateRect(CClient[I], 0, 0);
  ClearData := NO_ERROR;
End;

{ description : lignes, colonnes, ligne et colonne du curseur, etat,
  session (-1), cadre, client, page de codes, lignes et colonnes
  visibles (11 x 4 octets) }
Function QueryConsole(Hcon, PInfo : LongInt) : LongInt;
Var I : LongInt; Inf : Array[0..7] Of LongInt;
Begin
  I := ConIdx(Hcon);
  If I < 0 Then QueryConsole := ERROR_INVALID_HANDLE
  Else If PInfo = 0 Then QueryConsole := ERROR_INVALID_PARAMETER
  Else
  Begin
    If (CSess[I] >= 0) And (KSes(18, CSess[I], LongInt(@Inf)) <> 0) Then
    Begin
      CCurR[I] := Inf[1]; CCurC[I] := Inf[2];
    End;
    WrL(PInfo, CRows[I]); WrL(PInfo + 4, CCols[I]); WrL(PInfo + 8, CCurR[I]); WrL(PInfo + 12, CCurC[I]);
    WrL(PInfo + 16, CStatus[I]); WrL(PInfo + 20, CSess[I]); WrL(PInfo + 24, CFrame[I]); WrL(PInfo + 28, CClient[I]);
    WrL(PInfo + 32, CCp[I]); WrL(PInfo + 36, CVisR[I]); WrL(PInfo + 40, CVisC[I]);
    QueryConsole := NO_ERROR;
  End;
End;

Function MakeVisible(Hcon : LongInt) : LongInt;
Var I : LongInt;
Begin
  I := ConIdx(Hcon);
  If I < 0 Then
  Begin
    MakeVisible := ERROR_INVALID_HANDLE;
    Exit;
  End;
  Dummy := WinSetWindowPos(CFrame[I], HWND_TOP, 0, 0, 0, 0, SWP_ZORDER Or SWP_SHOW Or SWP_ACTIVATE Or SWP_RESTORE);
  Dummy := WinSetActiveWindow(HWND_DESKTOP, CFrame[I]);
  Dummy := WinSetFocus(HWND_DESKTOP, CClient[I]);
  MakeVisible := NO_ERROR;
End;

{ caractere suivant du texte colle (-1 : aucun) }
Function GetPasteChar(Hcon : LongInt) : LongInt;
Var I : LongInt;
Begin
  GetPasteChar := -1;
  I := ConIdx(Hcon);
  If I < 0 Then Exit;
  If CPPos[I] < CPLen[I] Then
  Begin
    GetPasteChar := CPaste[I * PasteMax + CPPos[I]];
    Inc(CPPos[I]);
  End;
End;

{ sessions WIN-OS/2 "seamless" : pas de WIN-OS/2 dans OS/2-0 }
Function SeamlessCommonVDM(P1, P2 : LongInt) : LongInt;
Begin
  SeamlessCommonVDM := ERROR_NOT_SUPPORTED;
End;

Function SeamlessControlProc(H, Msg, Mp1, Mp2 : LongInt) : LongInt;
Begin
  SeamlessControlProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
End;

{ presse-papiers des VDM : changement note, consoles prevenues }
Function TerminateClipDDE : LongInt;
Begin
  ClipDirty := 0;
  TerminateClipDDE := 1;
End;

Function VDMClipDDENotify(Fmt : LongInt) : LongInt;
Begin
  ClipDirty := Fmt Or 1;
  VDMClipDDENotify := 1;
End;

Function PM32ClipDDENotify(Fmt : LongInt) : LongInt;
Begin
  ClipDirty := Fmt Or 1;
  PM32ClipDDENotify := 1;
End;

{ table des objets "seamless" (fenetre, objet, objet associe) }
Function SeamSlot(H : LongInt) : LongInt;
Var I, R : LongInt;
Begin
  R := -1;
  For I := 15 DownTo 0 Do
    If SeamH[I] = H Then R := I;
  SeamSlot := R;
End;

Function Seamless32RegisterObject(H, Obj : LongInt) : LongInt;
Var I : LongInt;
Begin
  Seamless32RegisterObject := 0;
  If H = 0 Then Exit;
  I := SeamSlot(H);
  If I < 0 Then I := SeamSlot(0);
  If I < 0 Then Exit;
  SeamH[I] := H; SeamObj[I] := Obj;
  Seamless32RegisterObject := I + 1;
End;

Function Seamless32RegisterAssocObj(H, Obj : LongInt) : LongInt;
Var I : LongInt;
Begin
  Seamless32RegisterAssocObj := 0;
  I := SeamSlot(H);
  If (H = 0) Or (I < 0) Then Exit;
  SeamAssoc[I] := Obj;
  Seamless32RegisterAssocObj := 1;
End;

Function Seamless32ActivateWindow(H : LongInt) : LongInt;
Begin
  Seamless32ActivateWindow := 0;
  If (H = 0) Or (SeamSlot(H) < 0) Then Exit;
  Seamless32ActivateWindow := WinSetActiveWindow(HWND_DESKTOP, H);
End;

{ message poste a toutes les consoles ; rend leur nombre }
Function NotifyAllVDMs(Msg, Mp1, Mp2 : LongInt) : LongInt;
Var I, N : LongInt;
Begin
  N := 0;
  For I := 0 To MaxCon - 1 Do
    If (CUse[I] <> 0) And (CClient[I] <> 0) Then
      If WinPostMsg(CClient[I], Msg, Mp1, Mp2) <> 0 Then Inc(N);
  NotifyAllVDMs := N;
End;

Function VDMSwapButtonNotify(Swap : LongInt) : LongInt;
Begin
  If Swap <> 0 Then SwapBtn := 1 Else SwapBtn := 0;
  VDMSwapButtonNotify := 1;
End;

{ genre de l'ecran : 3 VGA, 8 VGA avec BIOS VESA (SVGA) }
Function Get32DisplayType : LongInt;
Var Vb : Array[0..31] Of LongInt;
Begin
  Vb[0] := 0;
  If VioQueryVbe(LongInt(@Vb)) <> 0 Then Get32DisplayType := 8 Else Get32DisplayType := 3;
End;

Function VdmRegisterHook(Pfn : LongInt) : LongInt;
Var I, F : LongInt;
Begin
  VdmRegisterHook := 0;
  If Pfn = 0 Then Exit;
  F := -1;
  For I := 7 DownTo 0 Do
    If (HookFn[I] = 0) Or ((HookFn[I] = Pfn) And (HookPid[I] = MyPid)) Then F := I;
  If F < 0 Then Exit;
  HookFn[F] := Pfn; HookPid[F] := MyPid;
  VdmRegisterHook := 1;
End;

Function VdmDeregisterHook(Pfn : LongInt) : LongInt;
Var I, R : LongInt;
Begin
  R := 0;
  For I := 0 To 7 Do
    If (HookFn[I] = Pfn) And (Pfn <> 0) Then
    Begin
      HookFn[I] := 0; HookPid[I] := 0;
      R := 1;
    End;
  VdmDeregisterHook := R;
End;

{ --- 101 a 122 : donnees de l'original, rendues par des fonctions --- }
Function ScreenGroupToFPConsole(Sg : LongInt) : LongInt;
Var I, R : LongInt;
Begin
  R := 0;
  For I := MaxCon - 1 DownTo 0 Do
    If (CUse[I] <> 0) And (CSess[I] = Sg) Then R := HconBase + I;
  ScreenGroupToFPConsole := R;
End;

Function APFNVDMServ : LongInt;
Begin
  If VdmSvc[0] = 0 Then
  Begin
    VdmSvc[0] := ExpAddr(101); VdmSvc[1] := ExpAddr(105); VdmSvc[2] := ExpAddr(43); VdmSvc[3] := ExpAddr(42);
    VdmSvc[4] := ExpAddr(1); VdmSvc[5] := ExpAddr(2); VdmSvc[6] := ExpAddr(41); VdmSvc[7] := 0;
  End;
  APFNVDMServ := LongInt(@VdmSvc);
End;

{ droits d'acces (modele plat : 3 lecture et ecriture, 0 nul) }
Function GetSelAccess(Sel : LongInt) : LongInt;
Begin
  If Sel = 0 Then GetSelAccess := 0 Else GetSelAccess := 3;
End;

Function NPSZStrings : LongInt;
Begin
  NPSZStrings := LongInt(@Strs);
End;

{ touche envoyee a la console (comme une frappe dans la fenetre) }
Function KeyboardEvent(Hcon, Ch, Scan, State : LongInt) : LongInt;
Var I : LongInt;
Begin
  I := ConIdx(Hcon);
  If I < 0 Then
  Begin
    KeyboardEvent := ERROR_INVALID_HANDLE;
    Exit;
  End;
  KeyTo(I, ((Scan And 255) Shl 8) Or (Ch And 255), State);
  KeyboardEvent := NO_ERROR;
End;

Function EstablishKbdEnvironment(Hcon : LongInt) : LongInt;
Var I : LongInt;
Begin
  I := ConIdx(Hcon);
  If I < 0 Then
  Begin
    EstablishKbdEnvironment := ERROR_INVALID_HANDLE;
    Exit;
  End;
  CKbd[I] := 1;
  EstablishKbdEnvironment := WinConsoleGetFocus(Hcon);
End;

Function HMyModuleHandle : LongInt;
Var H : LongInt;
Begin
  H := 0;
  If DosQueryModuleHandle(Z('PMVIOP'), LongInt(@H)) <> 0 Then H := 0;
  HMyModuleHandle := H;
End;

Function FSeamlessCaptured : LongInt;
Begin
  FSeamlessCaptured := 0;
End;

Function HMQTaskmgr : LongInt;
Begin
  HMQTaskmgr := TaskHmq;
End;

Function PCharXlateTblDefault : LongInt;
Begin
  PCharXlateTblDefault := LongInt(@DefXlt);
End;

Function HAPPSeamlessCommonVDM : LongInt;
Begin
  HAPPSeamlessCommonVDM := 0;
End;

Function HAPPSeamlessCommonVDM31 : LongInt;
Begin
  HAPPSeamlessCommonVDM31 := 0;
End;

Function HAPPSeamlessCommonVDM31Enh : LongInt;
Begin
  HAPPSeamlessCommonVDM31Enh := 0;
End;

Function FKbdHook : LongInt;
Var I, N : LongInt;
Begin
  N := 0;
  For I := 0 To 7 Do
    If HookFn[I] <> 0 Then Inc(N);
  FKbdHook := N;
End;

Function FMouHook : LongInt;
Var I, N : LongInt;
Begin
  N := 0;
  For I := 0 To MaxCon - 1 Do
    If (CUse[I] <> 0) And (CMou[I] > 0) Then Inc(N);
  FMouHook := N;
End;

Function SelCommonList : LongInt;
Begin
  SelCommonList := LongInt(@CommonList);
End;

Function usCommonSegSize : LongInt;
Begin
  usCommonSegSize := SizeOf(CommonList);
End;

Function HMODSeamless : LongInt;
Begin
  HMODSeamless := 0;
End;

Function HFrameWindowFromConsole(Hcon : LongInt) : LongInt;
Var I : LongInt;
Begin
  I := ConIdx(Hcon);
  If I < 0 Then HFrameWindowFromConsole := 0 Else HFrameWindowFromConsole := CFrame[I];
End;

Exports
  WinCreateConsole Index 1 Name 'WINCREATECONSOLE',
  WinDestroyConsole Index 2 Name 'WINDESTROYCONSOLE',
  WinSyncWithPS Index 3 Name 'WINSYNCWITHPS',
  WinConsoleOpenKbd Index 4 Name 'WINCONSOLEOPENKBD',
  WinConsoleCloseKbd Index 5 Name 'WINCONSOLECLOSEKBD',
  WinConsoleSetStatus Index 6 Name 'WINCONSOLESETSTATUS',
  WinConsoleGetStatus Index 7 Name 'WINCONSOLEGETSTATUS',
  WinConsoleSetCP Index 8 Name 'WINCONSOLESETCP',
  WinConsoleGetCP Index 10 Name 'WINCONSOLEGETCP',
  WinConsoleKbdXlate Index 11 Name 'WINCONSOLEKBDXLATE',
  WinConsoleSetCustXt Index 12 Name 'WINCONSOLESETCUSTXT',
  WinConsoleGetFocus Index 13 Name 'WINCONSOLEGETFOCUS',
  WinConsoleFreeFocus Index 14 Name 'WINCONSOLEFREEFOCUS',
  WinConsoleReadKeyEvent Index 15 Name 'WINCONSOLEREADKEYEVENT',
  WinConsoleFlushKeyEvents Index 16 Name 'WINCONSOLEFLUSHKEYEVENTS',
  WinConsoleQueuedPointerEvents Index 17 Name 'WINCONSOLEQUEUEDPOINTEREVENTS',
  WinConsoleReadPointerEvent Index 18 Name 'WINCONSOLEREADPOINTEREVENT',
  WinConsoleFlushPointerEvents Index 19 Name 'WINCONSOLEFLUSHPOINTEREVENTS',
  WinConsoleGetPointerFilterMask Index 20 Name 'WINCONSOLEGETPOINTERFILTERMASK',
  WinConsoleSetPointerFilterMask Index 21 Name 'WINCONSOLESETPOINTERFILTERMASK',
  WinConsoleGetPtrPos Index 22 Name 'WINCONSOLEGETPTRPOS',
  WinConsoleSetPtrPos Index 23 Name 'WINCONSOLESETPTRPOS',
  WinShieldAbort Index 24 Name 'WINSHIELDABORT',
  ShieldFrameProc Index 25 Name 'SHIELDFRAMEPROC',
  VioShieldWindowProc Index 26 Name 'VIOSHIELDWINDOWPROC',
  LockVioPS Index 27 Name 'LOCKVIOPS',
  UnlockVioPS Index 28 Name 'UNLOCKVIOPS',
  MarkingWindowProc Index 29 Name 'MARKINGWINDOWPROC',
  WinDefAVioWindowProc Index 30 Name 'WINDEFAVIOWINDOWPROC',
  WinConsoleGetKbdHandle Index 31 Name 'WINCONSOLEGETKBDHANDLE',
  WinConsoleAttachMouseUser Index 32 Name 'WINCONSOLEATTACHMOUSEUSER',
  WinConsoleDetachMouseUser Index 33 Name 'WINCONSOLEDETACHMOUSEUSER',
  TaskMgrSubClassProc Index 34 Name 'TASKMGRSUBCLASSPROC',
  WinShieldPreThaw Index 35 Name 'WINSHIELDPRETHAW',
  WinInitShield Index 36 Name 'WININITSHIELD',
  Mortician Index 37 Name 'MORTICIAN',
  UnlockSemaphores Index 39 Name 'UNLOCKSEMAPHORES',
  ClearData Index 40 Name 'CLEARDATA',
  QueryConsole Index 41 Name 'QUERYCONSOLE',
  MakeVisible Index 42 Name 'MAKEVISIBLE',
  GetPasteChar Index 43 Name 'GETPASTECHAR',
  SeamlessCommonVDM Index 44 Name 'SEAMLESSCOMMONVDM',
  SeamlessControlProc Index 45 Name 'SEAMLESSCONTROLPROC',
  TerminateClipDDE Index 46 Name 'TERMINATECLIPDDE',
  VDMClipDDENotify Index 47 Name 'VDMCLIPDDENOTIFY',
  PM32ClipDDENotify Index 49 Name 'PM32CLIPDDENOTIFY',
  Seamless32RegisterObject Index 50 Name 'SEAMLESS32REGISTEROBJECT',
  Seamless32ActivateWindow Index 51 Name 'SEAMLESS32ACTIVATEWINDOW',
  NotifyAllVDMs Index 52 Name 'NOTIFYALLVDMS',
  VDMSwapButtonNotify Index 53 Name 'VDMSWAPBUTTONNOTIFY',
  Get32DisplayType Index 54 Name 'GET32DISPLAYTYPE',
  Seamless32RegisterAssocObj Index 55 Name 'SEAMLESS32REGISTERASSOCOBJ',
  VdmRegisterHook Index 56 Name 'VDMREGISTERHOOK',
  VdmDeregisterHook Index 57 Name 'VDMDEREGISTERHOOK',
  ScreenGroupToFPConsole Index 101 Name 'SCREENGROUPTOFPCONSOLE',
  APFNVDMServ Index 102 Name 'APFNVDMSERV',
  GetSelAccess Index 103 Name 'GETSELACCESS',
  NPSZStrings Index 104 Name 'NPSZSTRINGS',
  KeyboardEvent Index 105 Name 'KEYBOARDEVENT',
  EstablishKbdEnvironment Index 106 Name 'ESTABLISHKBDENVIRONMENT',
  HMyModuleHandle Index 107 Name 'HMYMODULEHANDLE',
  FSeamlessCaptured Index 108 Name 'FSEAMLESSCAPTURED',
  HMQTaskmgr Index 110 Name 'HMQTASKMGR',
  PCharXlateTblDefault Index 111 Name 'PCHARXLATETBLDEFAULT',
  HAPPSeamlessCommonVDM Index 112 Name 'HAPPSEAMLESSCOMMONVDM',
  HAPPSeamlessCommonVDM31 Index 114 Name 'HAPPSEAMLESSCOMMONVDM31',
  HAPPSeamlessCommonVDM31Enh Index 116 Name 'HAPPSEAMLESSCOMMONVDM31ENH',
  FKbdHook Index 117 Name 'FKBDHOOK',
  FMouHook Index 118 Name 'FMOUHOOK',
  SelCommonList Index 119 Name 'SELCOMMONLIST',
  usCommonSegSize Index 120 Name 'USCOMMONSEGSIZE',
  HMODSeamless Index 121 Name 'HMODSEAMLESS',
  HFrameWindowFromConsole Index 122 Name 'HFRAMEWINDOWFROMCONSOLE',
  ParamsWindowProc Index 200 Name 'PARAMSWINDOWPROC';

Var
  SK : LongInt;
  S0 : String;

BEGIN
  Creating := -1; ClassesOk := 0; ShieldHab := 0; TaskHmq := 0; SwapBtn := 0; ClipDirty := 0; MenuH := 0;
  ParFrame := 0; ParClient := 0; ParCon := -1; ParClassOk := 0; HistLines := 1000; HistFile := '';
  For InitI := 0 To MaxCon - 1 Do
  Begin
    CUse[InitI] := 0; CommonList[InitI] := 0;
  End;
  For InitI := 0 To 7 Do
  Begin
    HookFn[InitI] := 0; HookPid[InitI] := 0;
  End;
  For InitI := 0 To 15 Do
  Begin
    SeamH[InitI] := 0; SeamObj[InitI] := 0; SeamAssoc[InitI] := 0;
  End;
  For InitI := 0 To 255 Do DefXlt[InitI] := InitI;
  { services offerts aux VDM (APFNVDMServ) }
  VdmSvc[0] := 0;
  { chaines (NPSZStrings) : classes et titres, ASCIIZ a la suite }
  S0 := 'PMVIOP_SHIELD|PMVIOP_MARKING|Fenetre OS/2|Fenetre DOS||';
  For SK := 1 To Length(S0) Do
    If S0[SK] = '|' Then Strs[SK - 1] := 0 Else Strs[SK - 1] := Ord(S0[SK]);
END.
