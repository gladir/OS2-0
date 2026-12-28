{ @author: Sylvain Maltais (support@gladir.com)
  @created: 2026
  @website(https://www.gladir.com/os2-0)
  @abstract(Target: OS2PC -COS2)
  @description: LAUNCHPD.EXE de OS/2-0 : le LaunchPad du Workplace Shell
                d'OS/2 Warp 3, lance par PMSHELL au demarrage du bureau.
}

Program LAUNCHPAD;

{$R-,S-,I-}

{ Compilation : OS2PC LAUNCHPAD.PAS LAUNCHPD.EXE   (nom 8.3 du CD-ROM)

  Le LaunchPad est la barre de lancement d'OS/2 Warp 3 : une petite
  fenetre toujours visible au-dessus du bureau qui donne acces en un
  clic aux actions et aux objets les plus utilises. PMSHELL.EXE le lance
  au demarrage (dans la session de Presentation Manager ; les deux
  programmes s'executent en meme temps).

  Actions (petits boutons de gauche) :
    Verrouiller        : verrouille l'ecran (OS2.INI, LAUNCHPAD, MOTDEPASSE :
                         mot de passe a taper pour deverrouiller ; sans
                         mot de passe, Entree deverrouille) ;
    Rechercher         : recherche de fichiers sur toutes les unites
                         (masque avec * et ?), en arriere-plan ;
                         double clic ou Entree sur un resultat : l'ouvrir ;
    Arret              : arret du systeme (demande au bureau) ;
    Liste des fenetres : liste des fenetres et des sessions (bureau).
  Objets (grands boutons) : Lecteur C:, Invite de commandes OS/2, Aide,
  Imprimante (file d'attente du spouleur PMSPL : travaux, annulation,
  impression d'un fichier). Chaque objet a un tiroir (fleche au-dessus
  du bouton) qui contient d'autres objets : les autres unites et le
  dossier Lecteurs, le dossier Systeme OS2-Zero, les Modeles, les
  informations sur le systeme (et C:\LISEZMOI.TXT s'il existe),
  l'impression d'un fichier...

  Il n'y a pas de limite au nombre d'objets : on en ajoute en deposant un
  objet du bureau ou d'un dossier sur le LaunchPad (glisser-deposer avec
  le bouton 2 de la souris ; deposer sur un bouton qui a un tiroir le
  range dans ce tiroir) ou par le menu contextuel (bouton 2 : Ajouter un
  programme ou un dossier..., Retirer cet objet, Mot de passe de
  verrouillage..., Fermer le LaunchPad). Les objets et la position de la
  barre sont gardes dans OS2.INI (application LAUNCHPAD).

  Souris : clic sur un bouton : action ; clic sur la fleche d'un tiroir :
  ouvrir ou fermer le tiroir ; glisser le fond de la barre : la deplacer ;
  la souris immobile sur un bouton affiche son nom (bulle d'aide).
  Clavier (barre active) : fleches gauche et droite : bouton suivant ;
  Entree ou espace : action ; fleche haut : ouvrir le tiroir ; Echap :
  fermer le tiroir.

  Les dossiers, les programmes et les fichiers sont ouverts par le
  bureau : le LaunchPad ecrit la demande dans OS2.INI (PMSHELL, REQn) et
  envoie le message WM_USER + 1 a la fenetre du bureau (PMSHELL, HWND).

  Objet Imprimante du dossier Configuration du systeme (demande 336) : le
  bureau lance LAUNCHPD /IMPRIMANTE. Si la barre du LaunchPad tourne deja
  (OS2.INI : LAUNCHPAD, HWND ; la fenetre doit encore exister et etre de
  la classe LPBar, sinon la poignee est perimee), ce second LaunchPad lui
  envoie WM_USER + 4 (WM_PRINTER : ouvrir la fenetre Imprimante - file
  d'attente) et se termine ; sinon il ouvre lui-meme cette fenetre, sans
  barre, et se termine quand elle est fermee. }

Const
  WM_CREATE = $0001; WM_DESTROY = $0002; WM_SIZE = $0007; WM_TIMER = $0024; WM_SETFOCUS = $000F;
  WM_COMMAND = $0020; WM_PAINT = $0023; WM_CLOSE = $0029; WM_CONTROL = $0030;
  WM_MOUSEMOVE = $0070; WM_BUTTON1DOWN = $0071; WM_BUTTON1UP = $0072; WM_BUTTON1DBLCLK = $0073;
  WM_BUTTON2DOWN = $0074; WM_BUTTON2UP = $0075; WM_CHAR = $007A; WM_USER = $1000;
  WS_VISIBLE = $80000000; WS_TABSTOP = $00020000;
  FCF_TITLEBAR = 1; FCF_SYSMENU = 2; FCF_SIZEBORDER = 8; FCF_MINBUTTON = $10; FCF_DLGBORDER = $200;
  HWND_DESKTOP = 1; HWND_TOP = 3;
  SWP_SIZE = 1; SWP_MOVE = 2; SWP_ZORDER = 4; SWP_SHOW = 8; SWP_HIDE = $10; SWP_ACTIVATE = $80;
  WC_BUTTON = $FFFF0003; WC_STATIC = $FFFF0005; WC_ENTRYFIELD = $FFFF0006; WC_LISTBOX = $FFFF0007;
  BS_PUSHBUTTON = 0; BS_DEFAULT = $0400; SS_TEXT = 1; ES_AUTOSCROLL = 4; ES_MARGIN = 8;
  EM_SETTEXTLIMIT = $0143;
  LM_QUERYITEMCOUNT = $0160; LM_INSERTITEM = $0161; LM_SELECTITEM = $0164; LM_QUERYSELECTION = $0165;
  LM_DELETEALL = $016E;
  LN_ENTER = 5;
  MB_OK = 0; MB_YESNO = 4; MB_INFORMATION = $30; MB_ERROR = $40; MB_WARNING = $20; MB_QUERY = $10;
  MB_MOVEABLE = $4000; MBID_YES = 6;
  KC_CHAR = 1; KC_VIRTUALKEY = 2; KC_KEYUP = $40;
  VK_BACKSPACE = 5; VK_TAB = 6; VK_NEWLINE = 8; VK_ESC = $0F; VK_SPACE = $10; VK_LEFT = $15; VK_UP = $16;
  VK_RIGHT = $17; VK_DOWN = $18; VK_ENTER = $1E;
  CLR_WHITE = -2; CLR_BLACK = -1; CLR_BLUE = 1; CLR_RED = 2; CLR_GREEN = 4; CLR_CYAN = 5;
  CLR_YELLOW = 6; CLR_DARKGRAY = 8; CLR_DARKBLUE = 9; CLR_DARKRED = 10; CLR_DARKGREEN = 12;
  CLR_DARKCYAN = 13; CLR_BROWN = 14; CLR_PALEGRAY = 15;
  DRO_FILL = 1; DRO_OUTLINE = 2;
  WM_REQUEST = WM_USER + 1;      { demande au bureau / objet depose (PMSHELL) }
  WM_LANGUAGE = WM_USER + 3;     { le bureau change de langue (mp1 : langue) }
  WM_PRINTER = WM_USER + 4;      { ouvrir la fenetre Imprimante (LAUNCHPD /IMPRIMANTE) }

  { genres d'objets }
  K_FOLDER = 1; K_DRIVES = 2; K_CMD = 3; K_HELP = 4; K_PRINTER = 5; K_PROG = 6; K_BATCH = 7;
  K_FILE = 8; K_SYS = 9; K_INFO = 10; K_TEMPL = 11; K_PRINTFILE = 12; K_SHUT = 13; K_WINLIST = 14;
  K_LOCK = 15; K_FIND = 16;

  { geometrie de la barre }
  BtnW = 44; BtnH = 46; ArrH = 10; Pad = 4; SmW = 22; SmH = 23; ObjX0 = 56;
  DrwRowH = 36; DrwW = 190;

  { commandes des menus et des boutons }
  CM_ADD = 200; CM_REMOVE = 201; CM_PASSWORD = 202; CM_QUIT = 203;
  ID_OK = 1; ID_CANCEL = 2; ID_EF = 10; ID_GO = 11; ID_LIST = 12; ID_STAT = 13;
  ID_PRINT = 20; ID_CANJOB = 21; ID_REFR = 22; ID_DRIVER = 23; ID_DRVLIST = 24; ID_DRVPORT = 25;
  { modeles d'imprimante (demande 321) : nom et pilote "PILOTE.Modele" de
    PMSPL.DLL et PMPIC.DLL (memes listes qu'INSTALL.PAS) }
  NDrvModel = 12; NDrvPort = 6;
  DrvModel : Array[0..NDrvModel - 1] Of String[40] = ('IBM Null - texte brut', 'Epson FX-80 - ESC/P 9',
    'Star NL-10 - ESC/P 9', 'Epson LQ-570 - ESC/P 24', 'Epson LQ-850 - ESC/P 24', 'IBM Proprinter II - IBM 9',
    'Okidata ML-320 - IBM 9', 'HP LaserJet III - PCL 5', 'HP LaserJet 4 - PCL 5', 'HP DeskJet 500 - PCL 3',
    'IBM 4019 - PostScript', 'Apple LaserWriter II NT - PostScript');
  DrvName : Array[0..NDrvModel - 1] Of String[40] = ('IBMNULL', 'EPSON.Epson FX-80', 'EPSON.Star NL-10',
    'EPSONLQ.Epson LQ-570', 'EPSONLQ.Epson LQ-850', 'IBM42XX.IBM Proprinter II', 'IBM42XX.Okidata ML-320',
    'LASERJET.HP LaserJet III', 'LASERJET.HP LaserJet 4', 'DESKJET.HP DeskJet 500', 'PSCRIPT.IBM 4019 PostScript',
    'PSCRIPT.Apple LaserWriter II NT');
  DrvPort : Array[0..NDrvPort - 1] Of String[16] = ('LPT1', 'LPT2', 'LPT3', 'COM1', 'COM2', 'C:\IMPRIM.PRN');
  IN_ADD = 1; IN_PASSWORD = 2; IN_PRINT = 3;

Type
  TObj = Record
    Use, Kind, Parent : LongInt;
    Name : String[47];
    Path : String[127];
  End;
  PObj = ^TObj;
  TPath = String[127];
  PPath = ^TPath;

Var
  Hab, Hmq, BarW, BarH, BarX, BarY, ScrW, ScrH, Dummy, I : LongInt;
  BarHw, DrwHw, DrwOf, TipHw, LockHw, Focus, Pressed, PressArr, Hover, HoverTicks, TipShown : LongInt;
  Dragging, DragX0, DragY0, DragBX, DragBY, Moved, MenuH, MenuAt : LongInt;
  ObjBuf, ObjCap : LongInt;
  { recherche }
  FindFr, FindCl, FindEf, FindLb, FindSt, FindGo, FindLbl, Searching, Found, Scanned : LongInt;
  StkBuf, StkCap, StkN, ResBuf, ResCap, ResN : LongInt;
  Mask : String;
  { imprimante }
  PrnFr, PrnCl, PrnLb, PrnStat : LongInt;
  DrvFr, DrvCl, DrvLb, DrvPt : LongInt;
  CurPort, CurDrv, CurName : String;
  JobIds : Array[0..255] Of LongInt;
  JobN : LongInt;
  { saisie }
  InFr, InCl, InEf, InMode, InParent : LongInt;
  InPrompt, InTitle : String;
  { verrouillage }
  LockPw, LockTyped : String;
  LockTick, LockX, LockY, LockBad : LongInt;
  { tampons }
  NameZ, NameZ2, ArgBuf : Array[0..511] Of Byte;
  MenuTpl : Array[0..1023] Of Byte;
  MenuLen, MenuCnt : LongInt;
  FindBuf : Array[0..4095] Of Byte;
  InfoBuf : Array[0..8191] Of Byte;
  Qmsg : Array[0..7] Of LongInt;

{ --- DOSCALLS.DLL --- }
Function DosFindFirst(PSpec, PHDir, Attr, PBuf, CbBuf, PCount, Level : LongInt) : LongInt; External 'DOSCALLS';
Function DosFindNext(HDir, PBuf, CbBuf, PCount : LongInt) : LongInt; External 'DOSCALLS';
Function DosFindClose(HDir : LongInt) : LongInt; External 'DOSCALLS';
Function DosQueryCurrentDisk(PDisk, PLogical : LongInt) : LongInt; External 'DOSCALLS';
Function DosQueryPathInfo(PName, Level, PInfo, Cb : LongInt) : LongInt; External 'DOSCALLS';

{ --- PMWIN.DLL --- }
Function WinInitialize(Fl : LongInt) : LongInt; External 'PMWIN';
Function WinCreateMsgQueue(Hab, N : LongInt) : LongInt; External 'PMWIN';
Function WinSetCp(Hmq, Cp : LongInt) : LongInt; External 'PMWIN';
Function KGetEnv(PName, PBuf, Cb : LongInt) : LongInt; External 'DOSCALLS' Name 'GetEnvironmentVariableA';
Function WinGetMsg(Hab, P, HF, First, Last : LongInt) : LongInt; External 'PMWIN';
Function WinDispatchMsg(Hab, P : LongInt) : LongInt; External 'PMWIN';
Function WinRegisterClass(Hab, PName, Proc, Style, Cb : LongInt) : LongInt; External 'PMWIN';
Function WinCreateWindow(HPar, PCls, PName, Style, X, Y, Cx, Cy, HOwn, HBehind, Id, PCtl, PPres : LongInt) : LongInt; External 'PMWIN';
Function WinCreateStdWindow(HPar, Style, PFl, PCls, PTitle, CStyle, Hmod, Id, PClient : LongInt) : LongInt; External 'PMWIN';
Function WinDestroyWindow(H : LongInt) : LongInt; External 'PMWIN';
Function WinDefWindowProc(H, Msg, Mp1, Mp2 : LongInt) : LongInt; External 'PMWIN';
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
Function WinSetSysModalWindow(HDesk, H : LongInt) : LongInt; External 'PMWIN';
Function WinMessageBox(HPar, HOwn, PText, PCap, Id, Fl : LongInt) : LongInt; External 'PMWIN';
Function WinCreateMenu(HPar, P : LongInt) : LongInt; External 'PMWIN';
Function WinPopupMenu(HPar, HOwn, HMenu, X, Y, Id, Fs : LongInt) : LongInt; External 'PMWIN';
Function WinSendMsg(H, Msg, Mp1, Mp2 : LongInt) : LongInt; External 'PMWIN';
Function WinPostMsg(H, Msg, Mp1, Mp2 : LongInt) : LongInt; External 'PMWIN';
Function WinQueryClassName(H, Cch, P : LongInt) : LongInt; External 'PMWIN';
Function WinMapWindowPoints(HFrom, HTo, P, N : LongInt) : LongInt; External 'PMWIN';
Function WinQuerySysValue(HD, Ix : LongInt) : LongInt; External 'PMWIN';
Function WinStartTimer(Hab, H, Id, Dt : LongInt) : LongInt; External 'PMWIN';
Function WinStopTimer(Hab, H, Id : LongInt) : LongInt; External 'PMWIN';
Function WinQueryWindowText(H, Cch, P : LongInt) : LongInt; External 'PMWIN';
Function WinSetWindowText(H, P : LongInt) : LongInt; External 'PMWIN';
Function WinIsWindow(Hab, H : LongInt) : LongInt; External 'PMWIN';
Function WinQueryPointerPos(HD, P : LongInt) : LongInt; External 'PMWIN';
Function WinWindowFromPoint(HPar, PPtl, Children : LongInt) : LongInt; External 'PMWIN';
Function WinAlarm(HD, T : LongInt) : LongInt; External 'PMWIN';
{ largeur (pels) d'un texte d'une page a ecriture complexe (thai,
  vietnamien, Inde ; -1 : page simple, 8 points par octet) }
Function WinCxWidth(Cp, PS : LongInt) : LongInt; External 'PMWIN' Name 'WINCXWIDTH';

{ --- PMGPI.DLL --- }
Function GpiSetColor(Hps, C : LongInt) : LongInt; External 'PMGPI';
Function GpiMove(Hps, P : LongInt) : LongInt; External 'PMGPI';
Function GpiBox(Hps, Fl, P, H, V : LongInt) : LongInt; External 'PMGPI';
Function GpiLine(Hps, P : LongInt) : LongInt; External 'PMGPI';

{ --- PMMERGE.DLL (profil de l'utilisateur) --- }
Function PrfQueryProfileString(H, A, K, Df, B, M : LongInt) : LongInt; External 'PMMERGE';
Function PrfWriteProfileString(H, A, K, D : LongInt) : LongInt; External 'PMMERGE';

{ --- PMSPL.DLL (file d'attente de l'imprimante) --- }
Function SplQmListJobs(PQ, Lv, PBuf, Cb, PcRet, PcTot, PcbNeed : LongInt) : LongInt; External 'PMSPL';
Function SplQmCancelJob(PQ, Id : LongInt) : LongInt; External 'PMSPL';
Function SplQmWriteFile(PQ, PFile, PDoc, PJob : LongInt) : LongInt; External 'PMSPL';
Function SplQmListAvailQueues(PBuf, Cb, PcRet : LongInt) : LongInt; External 'PMSPL';
Function SplQmQueryPInfo(PPrn, Lv, PBuf, Cb, PcbNeed : LongInt) : LongInt; External 'PMSPL';
Function SplSetDevice(PComp, PPrn, Lvl, PBuf, Cb, Parm : LongInt) : LongInt; External 'PMSPL';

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

Procedure PutZ(A : LongInt; S : String);
Var K : LongInt;
Begin
  For K := 1 To Length(S) Do WrB(A + K - 1, Ord(S[K]));
  WrB(A + Length(S), 0);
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

Function IStr(V : LongInt) : String;
Var S : String;
Begin
  Str(V, S);
  IStr := S;
End;

Function UpStr(S : String) : String;
Var K : LongInt;
Begin
  For K := 1 To Length(S) Do
    If (S[K] >= 'a') And (S[K] <= 'z') Then S[K] := Chr(Ord(S[K]) - 32);
  UpStr := S;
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

Function AbsI(A : LongInt) : LongInt;
Begin
  If A < 0 Then AbsI := -A Else AbsI := A;
End;

Function FileExists(S : String) : Boolean;
Var Info : Array[0..63] Of Byte;
Begin
  FileExists := DosQueryPathInfo(Z(S), 1, LongInt(@Info), 64) = 0;
End;

Function ExtOf(S : String) : String;
Var K : LongInt;
Begin
  K := Length(S);
  While (K > 0) And (S[K] <> '.') And (S[K] <> '\') Do Dec(K);
  If (K > 0) And (S[K] = '.') Then ExtOf := UpStr(Copy(S, K + 1, 255)) Else ExtOf := '';
End;

Function BaseName(S : String) : String;
Var K : LongInt;
Begin
  If (Length(S) > 3) And (S[Length(S)] = '\') Then S := Copy(S, 1, Length(S) - 1);
  K := Length(S);
  While (K > 0) And (S[K] <> '\') Do Dec(K);
  BaseName := Copy(S, K + 1, 255);
End;

{ ==================================================================== }
{ Langue du LaunchPad                                                   }
{ ==================================================================== }
{ Comme le bureau (PMSHELL.PAS), le LaunchPad garde ses textes en
  francais et les traduit a l'affichage (Tr) dans la langue LangTr :
  1 anglais, 2 allemand, 3 espagnol, 4 italien, 5 albanais, 6 portugais,
  7 suedois, 8 danois, 9 japonais, 10 chinois, 11 coreen, 12 russe,
  13 arabe. La langue est celle de SET LANGUAGE= au demarrage ; le bureau
  envoie WM_LANGUAGE (mp1 : langue) quand elle change dans le carnet
  Systeme - Parametres. Les traductions sont ecrites par
  TOOLS/MKSHELTX.PY. }
Var
  LangTr : LongInt;

{ --- debut des traductions du bureau (TOOLS/MKSHELTX.PY) --- }
{ ECRIT PAR TOOLS/MKSHELTX.PY : modifier les textes dans cet outil.
  TrIdx : numero du texte francais S (-1 : sans traduction), par le
  hachage H = (H * 31 + octet) And $FFFF, Mod 512 ; TrGet : texte K
  dans la langue Lg (1 a 14, voir LangTr). }
Function TrIdx(S : String) : LongInt;
Var H, J : LongInt;
Begin
  TrIdx := -1;
  H := 0;
  For J := 1 To Length(S) Do H := (H * 31 + Ord(S[J])) And $FFFF;
  Case H Mod 512 Of
    5 :
      If S = 'Actualiser' Then TrIdx := 6;
    12 :
      If S = 'Syst'#$8A'me OS2-Zero' Then TrIdx := 5;
    31 :
      If S = 'Le bureau (PMSHELL) ne r'#$82'pond pas.' Then TrIdx := 21;
    51 :
      If S = 'Verrouillage sans mot de passe.' Then TrIdx := 35;
    72 :
      If S = 'Imprimante' Then TrIdx := 17;
    91 :
      If S = 'C>' Then TrIdx := 1;
    94 :
      If S = 'Fichier '#$85' imprimer :' Then TrIdx := 16;
    97 :
      If S = 'Mot de passe de verrouillage...' Then TrIdx := 25;
    98 :
      If S = 'Ajouter au LaunchPad' Then TrIdx := 7;
    103 :
      If S = 'Entr'#$82'e : d'#$82'verrouiller' Then TrIdx := 13;
    107 :
      If S = 'Verrouillage' Then TrIdx := 34;
    144 :
      If S = 'Imprimer un fichier' Then TrIdx := 19;
    185 :
      If S = 'Ajouter au tiroir' Then TrIdx := 8;
    201 :
      If S = 'Aide' Then TrIdx := 0;
    223 :
      If S = 'Imprimante - file d'#39'attente' Then TrIdx := 18;
    228 :
      If S = 'Rechercher des objets' Then TrIdx := 32;
    247 :
      If S = 'Imprimer...' Then TrIdx := 20;
    259 :
      If S = 'Aucun travail en attente.' Then TrIdx := 12;
    277 :
      If S = 'Ajouter au tiroir...' Then TrIdx := 9;
    298 :
      If S = 'Programme, fichier ou dossier (chemin complet) :' Then TrIdx := 30;
    306 :
      If S = 'Mod'#$8A'les' Then TrIdx := 4;
    318 :
      If S = 'Mot de passe, puis Entr'#$82'e :' Then TrIdx := 27;
    328 :
      If S = 'Mot de passe incorrect' Then TrIdx := 26;
    335 :
      If S = 'Retirer cet objet' Then TrIdx := 33;
    364 :
      If S = 'Mot de passe de verrouillage enregistr'#$82'.' Then TrIdx := 24;
    397 :
      If S = 'Ajouter un programme ou un dossier...' Then TrIdx := 10;
    406 :
      If S = 'Invite de commandes OS/2' Then TrIdx := 2;
    415 :
      If S = 'OS/2 - syst'#$8A'me verrouill'#$82 Then TrIdx := 29;
    418 :
      If S = 'Mot de passe (vide : aucun) :' Then TrIdx := 23;
    443 :
      If S = 'Lecteurs' Then TrIdx := 3;
    453 :
      If S = 'Annuler le travail' Then TrIdx := 11;
    454 :
      If S = 'Nom :' Then TrIdx := 28;
    466 :
      If S = 'Fermer le LaunchPad' Then TrIdx := 14;
    475 :
      If S = 'Masque : * et ? (exemple : *.CMD)' Then TrIdx := 22;
    503 :
      If S = 'Rechercher' Then TrIdx := 31;
    507 :
      If S = 'Fermer le LaunchPad ? (il revient au prochain d'#$82'marrage)' Then TrIdx := 15;
  End;
End;

Function TrGet(K, Lg : LongInt) : String;
Var R : String;
Begin
  R := '';
  Case K Of
    0 :
      Case Lg Of
        1 : R := 'Help';
        2 : R := 'Hilfe';
        3 : R := 'Ayuda';
        4 : R := 'Aiuto';
        5 : R := 'Ndihm'#$89;
        6 : R := 'Ajuda';
        7 : R := 'Hj'#$84'lp';
        8 : R := 'Hj'#$91'lp';
        9 : R := #$83'w'#$83#$8B#$83'v';
        10 : R := #$B0#$EF#$D6#$FA;
        11 : R := #$B5#$B5#$BF#$F2#$B8#$BB;
        12 : R := #$91#$AF#$E0#$A0#$A2#$AA#$A0;
        13 : R := #$AA#$A8#$E5#$EA#$E4#$EC#$CA;
        14 : R := 'Ajutor';
      End;
    1 :
      Case Lg Of
        1 : R := 'C>';
        2 : R := 'C>';
        3 : R := 'C>';
        4 : R := 'C>';
        5 : R := 'C>';
        6 : R := 'C>';
        7 : R := 'C>';
        8 : R := 'C>';
        9 : R := 'C>';
        10 : R := 'C>';
        11 : R := 'C>';
        12 : R := 'C>';
        13 : R := '<C';
        14 : R := 'C>';
      End;
    2 :
      Case Lg Of
        1 : R := 'OS/2 Command Prompt';
        2 : R := 'OS/2-Eingabeaufforderung';
        3 : R := 'Indicador de comandos OS/2';
        4 : R := 'Prompt dei comandi OS/2';
        5 : R := 'Rreshti i komandave OS/2';
        6 : R := 'Linha de comandos OS/2';
        7 : R := 'OS/2-kommandotolk';
        8 : R := 'OS/2-kommandoprompt';
        9 : R := 'OS/2 '#$83'R'#$83'}'#$83#$93#$83'h'#$81'E'#$83'v'#$83#$8D#$83#$93#$83'v'#$83
        + 'g';
        10 : R := 'OS/2 '#$C3#$FC#$C1#$EE#$CC#$E1#$CA#$BE#$B7#$FB;
        11 : R := 'OS/2 '#$B8#$ED#$B7#$C9' '#$C7#$C1#$B7#$D2#$C7#$C1#$C6#$AE;
        12 : R := #$8A#$AE#$AC#$A0#$AD#$A4#$AD#$A0#$EF' '#$E1#$E2#$E0#$AE#$AA#$A0' OS/2';
        13 : R := 'OS/2 '#$D1#$E5#$C7#$E8#$C3' '#$F3#$CC#$E8#$E5;
        14 : R := 'Prompt de comand'#$C7' OS/2';
      End;
    3 :
      Case Lg Of
        1 : R := 'Drives';
        2 : R := 'Laufwerke';
        3 : R := 'Unidades';
        4 : R := 'Unit'#$85;
        5 : R := 'Disqet';
        6 : R := 'Unidades';
        7 : R := 'Enheter';
        8 : R := 'Drev';
        9 : R := #$83'h'#$83#$89#$83'C'#$83'u';
        10 : R := #$C7#$FD#$B6#$AF#$C6#$F7;
        11 : R := #$B5#$E5#$B6#$F3#$C0#$CC#$BA#$EA;
        12 : R := #$84#$A8#$E1#$AA#$A8;
        13 : R := #$BE#$C7#$D1#$E2#$99#$C7' '#$AA#$A8#$E3#$D1#$CD#$E5;
        14 : R := 'Unit'#$C7#$EE'i';
      End;
    4 :
      Case Lg Of
        1 : R := 'Templates';
        2 : R := 'Schablonen';
        3 : R := 'Plantillas';
        4 : R := 'Modelli';
        5 : R := 'Shabllonet';
        6 : R := 'Modelos';
        7 : R := 'Mallar';
        8 : R := 'Skabeloner';
        9 : R := #$83'e'#$83#$93#$83'v'#$83#$8C#$81'['#$83'g';
        10 : R := #$C4#$A3#$B0#$E5;
        11 : R := #$C5#$DB#$C7#$C3#$B8#$B4;
        12 : R := #$98#$A0#$A1#$AB#$AE#$AD#$EB;
        13 : R := #$A9#$E4#$C7#$E8#$E2#$E4#$C7;
        14 : R := #$B8'abloane';
      End;
    5 :
      Case Lg Of
        1 : R := 'OS2-Zero System';
        2 : R := 'OS2-Zero-System';
        3 : R := 'Sistema OS2-Zero';
        4 : R := 'Sistema OS2-Zero';
        5 : R := 'Sistemi OS2-Zero';
        6 : R := 'Sistema OS2-Zero';
        7 : R := 'OS2-Zero System';
        8 : R := 'OS2-Zero System';
        9 : R := 'OS2-Zero '#$83'V'#$83'X'#$83'e'#$83#$80;
        10 : R := 'OS2-Zero '#$CF#$B5#$CD#$B3;
        11 : R := 'OS2-Zero '#$BD#$C3#$BD#$BA#$C5#$DB;
        12 : R := #$91#$A8#$E1#$E2#$A5#$AC#$A0' OS2-Zero';
        13 : R := 'OS2-Zero '#$EF#$A8#$D8#$E6;
        14 : R := 'Sistem OS2-Zero';
      End;
    6 :
      Case Lg Of
        1 : R := 'Refresh';
        2 : R := 'Aktualisieren';
        3 : R := 'Actualizar';
        4 : R := 'Aggiorna';
        5 : R := 'Rifresko';
        6 : R := 'Atualizar';
        7 : R := 'Uppdatera';
        8 : R := 'Opdater';
        9 : R := #$8D#$C5#$90'V'#$95'\'#$8E#$A6;
        10 : R := #$CB#$A2#$D0#$C2;
        11 : R := #$BB#$F5#$B7#$CE' '#$B0#$ED#$C4#$A7;
        12 : R := #$8E#$A1#$AD#$AE#$A2#$A8#$E2#$EC;
        13 : R := #$AB#$EA#$CF#$CD#$CA;
        14 : R := 'Actualizeaz'#$C7;
      End;
    7 :
      Case Lg Of
        1 : R := 'Add to LaunchPad';
        2 : R := 'Zum LaunchPad hinzuf'#$81'gen';
        3 : R := 'A'#$A4'adir al LaunchPad';
        4 : R := 'Aggiungi al LaunchPad';
        5 : R := 'Shto te LaunchPad';
        6 : R := 'Adicionar ao LaunchPad';
        7 : R := 'L'#$84'gg till i LaunchPad';
        8 : R := 'F'#$9B'j til LaunchPad';
        9 : R := 'LaunchPad '#$82#$C9#$92#$C7#$89#$C1;
        10 : R := #$CC#$ED#$BC#$D3#$B5#$BD' LaunchPad';
        11 : R := 'LaunchPad'#$BF#$A1' '#$C3#$DF#$B0#$A1;
        12 : R := #$84#$AE#$A1#$A0#$A2#$A8#$E2#$EC' '#$A2' LaunchPad';
        13 : R := 'LaunchPad '#$F5#$E4#$C7' '#$C9#$E1#$A8#$D6#$C7;
        14 : R := 'Adaug'#$C7' '#$8C'n LaunchPad';
      End;
    8 :
      Case Lg Of
        1 : R := 'Add to drawer';
        2 : R := 'Zur Schublade hinzuf'#$81'gen';
        3 : R := 'A'#$A4'adir al caj'#$A2'n';
        4 : R := 'Aggiungi al cassetto';
        5 : R := 'Shto te sirtari';
        6 : R := 'Adicionar '#$85' gaveta';
        7 : R := 'L'#$84'gg till i l'#$86'dan';
        8 : R := 'F'#$9B'j til skuffen';
        9 : R := #$83'h'#$83#$8D#$83#$8F#$81'['#$82#$C9#$92#$C7#$89#$C1;
        10 : R := #$CC#$ED#$BC#$D3#$B5#$BD#$B3#$E9#$CC#$EB;
        11 : R := #$BC#$AD#$B6#$F8#$BF#$A1' '#$C3#$DF#$B0#$A1;
        12 : R := #$84#$AE#$A1#$A0#$A2#$A8#$E2#$EC' '#$A2' '#$EF#$E9#$A8#$AA;
        13 : R := #$AD#$D1#$CF#$E4#$C7' '#$F5#$E4#$C7' '#$C9#$E1#$A8#$D6#$C7;
        14 : R := 'Adaug'#$C7' '#$8C'n sertar';
      End;
    9 :
      Case Lg Of
        1 : R := 'Add to drawer...';
        2 : R := 'Zur Schublade hinzuf'#$81'gen...';
        3 : R := 'A'#$A4'adir al caj'#$A2'n...';
        4 : R := 'Aggiungi al cassetto...';
        5 : R := 'Shto te sirtari...';
        6 : R := 'Adicionar '#$85' gaveta...';
        7 : R := 'L'#$84'gg till i l'#$86'dan...';
        8 : R := 'F'#$9B'j til skuffen...';
        9 : R := #$83'h'#$83#$8D#$83#$8F#$81'['#$82#$C9#$92#$C7#$89#$C1'...';
        10 : R := #$CC#$ED#$BC#$D3#$B5#$BD#$B3#$E9#$CC#$EB'...';
        11 : R := #$BC#$AD#$B6#$F8#$BF#$A1' '#$C3#$DF#$B0#$A1'...';
        12 : R := #$84#$AE#$A1#$A0#$A2#$A8#$E2#$EC' '#$A2' '#$EF#$E9#$A8#$AA'...';
        13 : R := '...'#$AD#$D1#$CF#$E4#$C7' '#$F5#$E4#$C7' '#$C9#$E1#$A8#$D6#$C7;
        14 : R := 'Adaug'#$C7' '#$8C'n sertar...';
      End;
    10 :
      Case Lg Of
        1 : R := 'Add a program or folder...';
        2 : R := 'Programm oder Ordner hinzuf'#$81'gen...';
        3 : R := 'A'#$A4'adir un programa o carpeta...';
        4 : R := 'Aggiungi un programma o una cartella...';
        5 : R := 'Shto nj'#$89' program ose dosje...';
        6 : R := 'Adicionar um programa ou pasta...';
        7 : R := 'L'#$84'gg till program eller mapp...';
        8 : R := 'F'#$9B'j et program eller en mappe til...';
        9 : R := #$83'v'#$83#$8D#$83'O'#$83#$89#$83#$80#$82#$DC#$82#$BD#$82#$CD#$83't'#$83
        + 'H'#$83#$8B#$83'_'#$81'['#$82#$CC#$92#$C7#$89#$C1'...';
        10 : R := #$CC#$ED#$BC#$D3#$B3#$CC#$D0#$F2#$BB#$F2#$CE#$C4#$BC#$FE#$BC#$D0'...';
        11 : R := #$C7#$C1#$B7#$CE#$B1#$D7#$B7#$A5' '#$B6#$C7#$B4#$C2' '#$C6#$FA#$B4#$F5' '#$C3
        + #$DF#$B0#$A1'...';
        12 : R := #$84#$AE#$A1#$A0#$A2#$A8#$E2#$EC' '#$AF#$E0#$AE#$A3#$E0#$A0#$AC#$AC#$E3
        + ' '#$A8#$AB#$A8' '#$AF#$A0#$AF#$AA#$E3'...';
        13 : R := '...'#$CF#$E4#$CC#$E5' '#$E8#$C3' '#$AD#$E5#$A8#$E6#$D1#$C8' '#$C9#$E1#$A8
        + #$D6#$C7;
        14 : R := 'Adaug'#$C7' un program sau un dosar...';
      End;
    11 :
      Case Lg Of
        1 : R := 'Cancel job';
        2 : R := 'Auftrag abbrechen';
        3 : R := 'Cancelar trabajo';
        4 : R := 'Annulla lavoro';
        5 : R := 'Anulo pun'#$89'n';
        6 : R := 'Cancelar trabalho';
        7 : R := 'Avbryt utskrift';
        8 : R := 'Annuller job';
        9 : R := #$83'W'#$83#$87#$83'u'#$82#$CC#$83'L'#$83#$83#$83#$93#$83'Z'#$83#$8B;
        10 : R := #$C8#$A1#$CF#$FB#$D7#$F7#$D2#$B5;
        11 : R := #$C0#$DB#$BE#$F7' '#$C3#$EB#$BC#$D2;
        12 : R := #$8E#$E2#$AC#$A5#$AD#$A8#$E2#$EC' '#$A7#$A0#$A4#$A0#$AD#$A8#$A5;
        13 : R := #$C9#$E5#$F4#$E5#$E4#$C7' '#$C1#$A8#$F7#$E4#$C7;
        14 : R := 'Anulare lucrare';
      End;
    12 :
      Case Lg Of
        1 : R := 'No jobs waiting.';
        2 : R := 'Keine Auftr'#$84'ge in der Warteschlange.';
        3 : R := 'No hay trabajos en espera.';
        4 : R := 'Nessun lavoro in attesa.';
        5 : R := 'Asnj'#$89' pun'#$89' n'#$89' pritje.';
        6 : R := 'Nenhum trabalho em espera.';
        7 : R := 'Inga utskrifter i k'#$94'.';
        8 : R := 'Ingen job i k'#$9B'.';
        9 : R := #$91#$D2#$8B'@'#$92#$86#$82#$CC#$83'W'#$83#$87#$83'u'#$82#$CD#$82#$A0#$82
        + #$E8#$82#$DC#$82#$B9#$82#$F1#$81'B';
        10 : R := #$C3#$BB#$D3#$D0#$B5#$C8#$B4#$FD#$B5#$C4#$D7#$F7#$D2#$B5#$A1#$A3;
        11 : R := #$B4#$EB#$B1#$E2' '#$C1#$DF#$C0#$CE' '#$C0#$DB#$BE#$F7#$C0#$CC' '#$BE#$F8
        + #$BD#$C0#$B4#$CF#$B4#$D9'.';
        12 : R := #$8D#$A5#$E2' '#$A7#$A0#$A4#$A0#$AD#$A8#$A9' '#$A2' '#$AE#$E7#$A5#$E0#$A5
        + #$A4#$A8'.';
        13 : R := '.'#$D1#$A8#$D8#$CA#$E6#$9D#$C7' '#$F6#$E1' '#$EF#$A8#$F4#$E5' '#$CF#$CC
        + #$E8#$CA' '#$9D;
        14 : R := 'Nicio lucrare '#$8C'n coad'#$C7'.';
      End;
    13 :
      Case Lg Of
        1 : R := 'Enter: unlock';
        2 : R := 'Eingabe: entsperren';
        3 : R := 'Intro: desbloquear';
        4 : R := 'Invio: sblocca';
        5 : R := 'Enter: zhblloko';
        6 : R := 'Enter: desbloquear';
        7 : R := 'Enter: l'#$86's upp';
        8 : R := 'Enter: l'#$86's op';
        9 : R := 'Enter: '#$83#$8D#$83'b'#$83'N'#$89#$F0#$8F#$9C;
        10 : R := 'Enter: '#$BD#$E2#$B3#$FD#$CB#$F8#$B6#$A8;
        11 : R := 'Enter: '#$C0#$E1#$B1#$DD' '#$C7#$D8#$C1#$A6;
        12 : R := 'Enter: '#$E0#$A0#$A7#$A1#$AB#$AE#$AA#$A8#$E0#$AE#$A2#$A0#$E2#$EC;
        13 : R := #$FB#$E1#$E2#$E4#$C7' '#$C1#$A8#$F7#$E4#$C7' :Enter';
        14 : R := 'Enter: deblocare';
      End;
    14 :
      Case Lg Of
        1 : R := 'Close LaunchPad';
        2 : R := 'LaunchPad schlie'#$E1'en';
        3 : R := 'Cerrar LaunchPad';
        4 : R := 'Chiudi LaunchPad';
        5 : R := 'Mbyll LaunchPad';
        6 : R := 'Fechar o LaunchPad';
        7 : R := 'St'#$84'ng LaunchPad';
        8 : R := 'Luk LaunchPad';
        9 : R := 'LaunchPad '#$82#$F0#$95#$C2#$82#$B6#$82#$E9;
        10 : R := #$B9#$D8#$B1#$D5' LaunchPad';
        11 : R := 'LaunchPad '#$B4#$DD#$B1#$E2;
        12 : R := #$87#$A0#$AA#$E0#$EB#$E2#$EC' LaunchPad';
        13 : R := 'LaunchPad '#$F8#$9E#$DA#$C7;
        14 : R := #$D7'nchide LaunchPad';
      End;
    15 :
      Case Lg Of
        1 : R := 'Close the LaunchPad? (it returns at next startup)';
        2 : R := 'LaunchPad schlie'#$E1'en? (beim n'#$84'chsten Start wieder da)';
        3 : R := #$A8'Cerrar el LaunchPad? (vuelve en el pr'#$A2'ximo inicio)';
        4 : R := 'Chiudere il LaunchPad? (torna al prossimo avvio)';
        5 : R := 'T'#$89' mbyllet LaunchPad? (kthehet n'#$89' nisjen tjet'#$89'r)';
        6 : R := 'Fechar o LaunchPad? (volta no pr'#$A2'ximo arranque)';
        7 : R := 'St'#$84'nga LaunchPad? (kommer tillbaka vid n'#$84'sta start)';
        8 : R := 'Lukke LaunchPad? (den vender tilbage ved n'#$91'ste start)';
        9 : R := 'LaunchPad '#$82#$F0#$95#$C2#$82#$B6#$82#$DC#$82#$B7#$82#$A9'? ('#$8E#$9F
        + #$89#$F1#$82#$CC#$8B'N'#$93#$AE#$8E#$9E#$82#$C9#$96#$DF#$82#$E8#$82#$DC
        + #$82#$B7')';
        10 : R := #$B9#$D8#$B1#$D5' LaunchPad? ('#$CF#$C2#$B4#$CE#$C6#$F4#$B6#$AF#$CA#$B1
        + #$BB#$D6#$B8#$B4')';
        11 : R := 'LaunchPad'#$B8#$A6' '#$B4#$DD#$C0#$B8#$BD#$C3#$B0#$DA#$BD#$C0#$B4#$CF#$B1
        + #$EE'? ('#$B4#$D9#$C0#$BD' '#$BD#$C3#$C0#$DB' '#$BD#$C3' '#$BA#$B9#$BF#$F8
        + ')';
        12 : R := #$87#$A0#$AA#$E0#$EB#$E2#$EC' LaunchPad? ('#$AE#$AD' '#$A2#$A5#$E0#$AD#$A5
        + #$E2#$E1#$EF' '#$AF#$E0#$A8' '#$E1#$AB#$A5#$A4#$E3#$EE#$E9#$A5#$AC' '#$A7
        + #$A0#$AF#$E3#$E1#$AA#$A5')';
        13 : R := '('#$F6#$E4#$A8#$CA#$E4#$C7' '#$FB#$EA#$F7#$D4#$CA#$E4#$C7' '#$CF#$E6#$D9
        + ' '#$CF#$E8#$EC#$EA') '#$BF'LaunchPad '#$F8#$9E#$DA#$C7;
        14 : R := #$D7'nchide'#$EE'i LaunchPad? (revine la urm'#$C7'toarea pornire)';
      End;
    16 :
      Case Lg Of
        1 : R := 'File to print:';
        2 : R := 'Zu druckende Datei:';
        3 : R := 'Archivo a imprimir:';
        4 : R := 'File da stampare:';
        5 : R := 'Skedari p'#$89'r shtyp:';
        6 : R := 'Ficheiro a imprimir:';
        7 : R := 'Fil att skriva ut:';
        8 : R := 'Fil, der skal udskrives:';
        9 : R := #$88#$F3#$8D#$FC#$82#$B7#$82#$E9#$83't'#$83'@'#$83'C'#$83#$8B':';
        10 : R := #$D2#$AA#$B4#$F2#$D3#$A1#$B5#$C4#$CE#$C4#$BC#$FE':';
        11 : R := #$C0#$CE#$BC#$E2#$C7#$D2' '#$C6#$C4#$C0#$CF':';
        12 : R := #$94#$A0#$A9#$AB' '#$A4#$AB#$EF' '#$AF#$A5#$E7#$A0#$E2#$A8':';
        13 : R := ':'#$F3#$CA#$D9#$A8#$C8#$D7' '#$CF#$C7#$D1#$E5#$E4#$C7' '#$BA#$E4#$E5#$E4
        + #$C7;
        14 : R := 'Fi'#$AD'ier de tip'#$C7'rit:';
      End;
    17 :
      Case Lg Of
        1 : R := 'Printer';
        2 : R := 'Drucker';
        3 : R := 'Impresora';
        4 : R := 'Stampante';
        5 : R := 'Printeri';
        6 : R := 'Impressora';
        7 : R := 'Skrivare';
        8 : R := 'Printer';
        9 : R := #$83'v'#$83#$8A#$83#$93#$83'^'#$81'[';
        10 : R := #$B4#$F2#$D3#$A1#$BB#$FA;
        11 : R := #$C7#$C1#$B8#$B0#$C5#$CD;
        12 : R := #$8F#$E0#$A8#$AD#$E2#$A5#$E0;
        13 : R := #$C9#$EC#$C8#$A8#$D7#$E4#$C7;
        14 : R := 'Imprimant'#$C7;
      End;
    18 :
      Case Lg Of
        1 : R := 'Printer - job queue';
        2 : R := 'Drucker - Warteschlange';
        3 : R := 'Impresora - cola de impresi'#$A2'n';
        4 : R := 'Stampante - coda di stampa';
        5 : R := 'Printeri - radha e pritjes';
        6 : R := 'Impressora - fila de espera';
        7 : R := 'Skrivare - utskriftsk'#$94;
        8 : R := 'Printer - udskriftsk'#$9B;
        9 : R := #$83'v'#$83#$8A#$83#$93#$83'^'#$81'[ - '#$83'W'#$83#$87#$83'u'#$91#$D2#$82
        + #$BF#$8D's'#$97#$F1;
        10 : R := #$B4#$F2#$D3#$A1#$BB#$FA' - '#$D7#$F7#$D2#$B5#$B6#$D3#$C1#$D0;
        11 : R := #$C7#$C1#$B8#$B0#$C5#$CD' - '#$C0#$DB#$BE#$F7' '#$B4#$EB#$B1#$E2#$BF#$AD;
        12 : R := #$8F#$E0#$A8#$AD#$E2#$A5#$E0' - '#$AE#$E7#$A5#$E0#$A5#$A4#$EC' '#$A7#$A0
        + #$A4#$A0#$AD#$A8#$A9;
        13 : R := #$D1#$A8#$D8#$CA#$E6#$9D#$C7' '#$C9#$E5#$C6#$A8#$E2' - '#$C9#$EC#$C8#$A8
        + #$D7#$E4#$C7;
        14 : R := 'Imprimant'#$C7' - lucr'#$C7'ri';
      End;
    19 :
      Case Lg Of
        1 : R := 'Print a file';
        2 : R := 'Datei drucken';
        3 : R := 'Imprimir un archivo';
        4 : R := 'Stampa un file';
        5 : R := 'Shtyp nj'#$89' skedar';
        6 : R := 'Imprimir um ficheiro';
        7 : R := 'Skriv ut en fil';
        8 : R := 'Udskriv en fil';
        9 : R := #$83't'#$83'@'#$83'C'#$83#$8B#$82#$CC#$88#$F3#$8D#$FC;
        10 : R := #$B4#$F2#$D3#$A1#$CE#$C4#$BC#$FE;
        11 : R := #$C6#$C4#$C0#$CF' '#$C0#$CE#$BC#$E2;
        12 : R := #$8F#$A5#$E7#$A0#$E2#$EC' '#$E4#$A0#$A9#$AB#$A0;
        13 : R := #$BA#$E4#$E5' '#$C9#$D9#$A8#$C8#$D7;
        14 : R := 'Tip'#$C7'rire fi'#$AD'ier';
      End;
    20 :
      Case Lg Of
        1 : R := 'Print...';
        2 : R := 'Drucken...';
        3 : R := 'Imprimir...';
        4 : R := 'Stampa...';
        5 : R := 'Shtyp...';
        6 : R := 'Imprimir...';
        7 : R := 'Skriv ut...';
        8 : R := 'Udskriv...';
        9 : R := #$88#$F3#$8D#$FC'...';
        10 : R := #$B4#$F2#$D3#$A1'...';
        11 : R := #$C0#$CE#$BC#$E2'...';
        12 : R := #$8F#$A5#$E7#$A0#$E2#$EC'...';
        13 : R := '...'#$C9#$D9#$A8#$C8#$D7;
        14 : R := 'Tip'#$C7'rire...';
      End;
    21 :
      Case Lg Of
        1 : R := 'The desktop (PMSHELL) is not responding.';
        2 : R := 'Die Arbeitsoberfl'#$84'che (PMSHELL) reagiert nicht.';
        3 : R := 'El escritorio (PMSHELL) no responde.';
        4 : R := 'La scrivania (PMSHELL) non risponde.';
        5 : R := 'Desktopi (PMSHELL) nuk p'#$89'rgjigjet.';
        6 : R := 'A '#$A0'rea de trabalho (PMSHELL) n'#$C6'o responde.';
        7 : R := 'Skrivbordet (PMSHELL) svarar inte.';
        8 : R := 'Skrivebordet (PMSHELL) svarer ikke.';
        9 : R := #$83'f'#$83'X'#$83'N'#$83'g'#$83'b'#$83'v (PMSHELL) '#$82#$AA#$89#$9E#$93
        + #$9A#$82#$B5#$82#$DC#$82#$B9#$82#$F1#$81'B';
        10 : R := #$D7#$C0#$C3#$E6' (PMSHELL) '#$C3#$BB#$D3#$D0#$CF#$EC#$D3#$A6#$A1#$A3;
        11 : R := #$B9#$D9#$C5#$C1' '#$C8#$AD#$B8#$E9'(PMSHELL)'#$C0#$CC' '#$C0#$C0#$B4#$E4
        + #$C7#$CF#$C1#$F6' '#$BE#$CA#$BD#$C0#$B4#$CF#$B4#$D9'.';
        12 : R := #$90#$A0#$A1#$AE#$E7#$A8#$A9' '#$E1#$E2#$AE#$AB' (PMSHELL) '#$AD#$A5' '#$AE
        + #$E2#$A2#$A5#$E7#$A0#$A5#$E2'.';
        13 : R := '.'#$A9#$EA#$CC#$CA#$D3#$EA' '#$9D' (PMSHELL) '#$A9#$CA#$E3#$E5#$E4#$C7
        + ' '#$AE#$D7#$D3;
        14 : R := 'Desktopul (PMSHELL) nu r'#$C7'spunde.';
      End;
    22 :
      Case Lg Of
        1 : R := 'Mask: * and ? (example: *.CMD)';
        2 : R := 'Maske: * und ? (Beispiel: *.CMD)';
        3 : R := 'M'#$A0'scara: * y ? (ejemplo: *.CMD)';
        4 : R := 'Maschera: * e ? (esempio: *.CMD)';
        5 : R := 'Maska: * dhe ? (shembull: *.CMD)';
        6 : R := 'M'#$A0'scara: * e ? (exemplo: *.CMD)';
        7 : R := 'M'#$94'nster: * och ? (exempel: *.CMD)';
        8 : R := 'Maske: * og ? (eksempel: *.CMD)';
        9 : R := #$83'}'#$83'X'#$83'N: * '#$82#$C6' ? ('#$97#$E1': *.CMD)';
        10 : R := #$D1#$DA#$C2#$EB': * '#$BA#$CD' ? ('#$C0#$FD#$C8#$E7': *.CMD)';
        11 : R := #$B8#$B6#$BD#$BA#$C5#$A9': * '#$B9#$D7' ? ('#$BF#$B9': *.CMD)';
        12 : R := #$8C#$A0#$E1#$AA#$A0': * '#$A8' ? ('#$AF#$E0#$A8#$AC#$A5#$E0': *.CMD)';
        13 : R := '(CMD.* :'#$FB#$A8#$CB#$E5') ? '#$E8' * :'#$DF#$A8#$E6#$E2#$E4#$C7;
        14 : R := 'Masc'#$C7': * '#$AD'i ? (exemplu: *.CMD)';
      End;
    23 :
      Case Lg Of
        1 : R := 'Password (empty: none):';
        2 : R := 'Kennwort (leer: keines):';
        3 : R := 'Contrase'#$A4'a (vac'#$A1'a: ninguna):';
        4 : R := 'Password (vuota: nessuna):';
        5 : R := 'Fjal'#$89'kalimi (bosh: asnj'#$89'):';
        6 : R := 'Palavra-passe (vazia: nenhuma):';
        7 : R := 'L'#$94'senord (tomt: inget):';
        8 : R := 'Adgangskode (tom: ingen):';
        9 : R := #$83'p'#$83'X'#$83#$8F#$81'['#$83'h ('#$8B#$F3': '#$82#$C8#$82#$B5'):';
        10 : R := #$C3#$DC#$C2#$EB' ('#$BF#$D5': '#$CE#$DE'):';
        11 : R := #$BE#$CF#$C8#$A3'('#$BA#$F1#$BF#$EC#$B8#$E9' '#$BE#$F8#$C0#$BD'):';
        12 : R := #$8F#$A0#$E0#$AE#$AB#$EC' ('#$AF#$E3#$E1#$E2#$AE': '#$AD#$A5#$E2'):';
        13 : R := ':('#$F2#$E8#$CF#$C8' :'#$C9#$DA#$D1#$A8#$E1') '#$D1#$E8#$D1#$E5#$E4#$C7
        + ' '#$C9#$E5#$E4#$E3;
        14 : R := 'Parol'#$C7' (goal'#$C7': niciuna):';
      End;
    24 :
      Case Lg Of
        1 : R := 'Lock password saved.';
        2 : R := 'Sperrkennwort gespeichert.';
        3 : R := 'Contrase'#$A4'a de bloqueo guardada.';
        4 : R := 'Password di blocco salvata.';
        5 : R := 'Fjal'#$89'kalimi i ky'#$87'jes u ruajt.';
        6 : R := 'Palavra-passe de bloqueio guardada.';
        7 : R := 'L'#$86'sl'#$94'senordet har sparats.';
        8 : R := 'L'#$86'seadgangskoden er gemt.';
        9 : R := #$83#$8D#$83'b'#$83'N'#$82#$CC#$83'p'#$83'X'#$83#$8F#$81'['#$83'h'#$82#$F0
        + #$95#$DB#$91#$B6#$82#$B5#$82#$DC#$82#$B5#$82#$BD#$81'B';
        10 : R := #$CB#$F8#$B6#$A8#$C3#$DC#$C2#$EB#$D2#$D1#$B1#$A3#$B4#$E6#$A1#$A3;
        11 : R := #$C0#$E1#$B1#$DD' '#$BE#$CF#$C8#$A3#$B0#$A1' '#$C0#$FA#$C0#$E5#$B5#$C7#$BE
        + #$FA#$BD#$C0#$B4#$CF#$B4#$D9'.';
        12 : R := #$8F#$A0#$E0#$AE#$AB#$EC' '#$A1#$AB#$AE#$AA#$A8#$E0#$AE#$A2#$AA#$A8' '#$E1
        + #$AE#$E5#$E0#$A0#$AD#$A5#$AD'.';
        13 : R := '.'#$FB#$E1#$E2#$E4#$C7' '#$D1#$E8#$D1#$E5' '#$C9#$E5#$E4#$E3' '#$D8#$E1
        + #$CD' '#$EF#$CA;
        14 : R := 'Parol'#$C7' de blocare salvat'#$C7'.';
      End;
    25 :
      Case Lg Of
        1 : R := 'Lock password...';
        2 : R := 'Sperrkennwort...';
        3 : R := 'Contrase'#$A4'a de bloqueo...';
        4 : R := 'Password di blocco...';
        5 : R := 'Fjal'#$89'kalimi i ky'#$87'jes...';
        6 : R := 'Palavra-passe de bloqueio...';
        7 : R := 'L'#$86'sl'#$94'senord...';
        8 : R := 'L'#$86'seadgangskode...';
        9 : R := #$83#$8D#$83'b'#$83'N'#$82#$CC#$83'p'#$83'X'#$83#$8F#$81'['#$83'h...';
        10 : R := #$CB#$F8#$B6#$A8#$C3#$DC#$C2#$EB'...';
        11 : R := #$C0#$E1#$B1#$DD' '#$BE#$CF#$C8#$A3'...';
        12 : R := #$8F#$A0#$E0#$AE#$AB#$EC' '#$A1#$AB#$AE#$AA#$A8#$E0#$AE#$A2#$AA#$A8'...';
        13 : R := '...'#$FB#$E1#$E2#$E4#$C7' '#$D1#$E8#$D1#$E5' '#$C9#$E5#$E4#$E3;
        14 : R := 'Parol'#$C7' de blocare...';
      End;
    26 :
      Case Lg Of
        1 : R := 'Incorrect password';
        2 : R := 'Falsches Kennwort';
        3 : R := 'Contrase'#$A4'a incorrecta';
        4 : R := 'Password errata';
        5 : R := 'Fjal'#$89'kalim i pasakt'#$89;
        6 : R := 'Palavra-passe incorreta';
        7 : R := 'Fel l'#$94'senord';
        8 : R := 'Forkert adgangskode';
        9 : R := #$83'p'#$83'X'#$83#$8F#$81'['#$83'h'#$82#$AA#$88#$E1#$82#$A2#$82#$DC#$82
        + #$B7;
        10 : R := #$C3#$DC#$C2#$EB#$B2#$BB#$D5#$FD#$C8#$B7;
        11 : R := #$BE#$CF#$C8#$A3#$B0#$A1' '#$C6#$B2#$B8#$B3#$B4#$CF#$B4#$D9;
        12 : R := #$8D#$A5#$A2#$A5#$E0#$AD#$EB#$A9' '#$AF#$A0#$E0#$AE#$AB#$EC;
        13 : R := #$C9#$C6#$D7#$A8#$CE' '#$D1#$E8#$D1#$E5' '#$C9#$E5#$E4#$E3;
        14 : R := 'Parol'#$C7' incorect'#$C7;
      End;
    27 :
      Case Lg Of
        1 : R := 'Password, then Enter:';
        2 : R := 'Kennwort, dann Eingabe:';
        3 : R := 'Contrase'#$A4'a y luego Intro:';
        4 : R := 'Password, poi Invio:';
        5 : R := 'Fjal'#$89'kalimi, pastaj Enter:';
        6 : R := 'Palavra-passe e Enter:';
        7 : R := 'L'#$94'senord, sedan Enter:';
        8 : R := 'Adgangskode, s'#$86' Enter:';
        9 : R := #$83'p'#$83'X'#$83#$8F#$81'['#$83'h, Enter:';
        10 : R := #$C3#$DC#$C2#$EB', '#$C8#$BB#$BA#$F3#$B0#$B4' Enter:';
        11 : R := #$BE#$CF#$C8#$A3' '#$C0#$D4#$B7#$C2' '#$C8#$C4' Enter:';
        12 : R := #$8F#$A0#$E0#$AE#$AB#$EC', '#$A7#$A0#$E2#$A5#$AC' Enter:';
        13 : R := ':Enter '#$EF#$CB' '#$D1#$E8#$D1#$E5#$E4#$C7' '#$C9#$E5#$E4#$E3;
        14 : R := 'Parola, apoi Enter:';
      End;
    28 :
      Case Lg Of
        1 : R := 'Name:';
        2 : R := 'Name:';
        3 : R := 'Nombre:';
        4 : R := 'Nome:';
        5 : R := 'Emri:';
        6 : R := 'Nome:';
        7 : R := 'Namn:';
        8 : R := 'Navn:';
        9 : R := #$96#$BC#$91'O:';
        10 : R := #$C3#$FB#$B3#$C6':';
        11 : R := #$C0#$CC#$B8#$A7':';
        12 : R := #$88#$AC#$EF':';
        13 : R := ':'#$EF#$D3#$9D#$C7;
        14 : R := 'Nume:';
      End;
    29 :
      Case Lg Of
        1 : R := 'OS/2 - system locked';
        2 : R := 'OS/2 - System gesperrt';
        3 : R := 'OS/2 - sistema bloqueado';
        4 : R := 'OS/2 - sistema bloccato';
        5 : R := 'OS/2 - sistemi i ky'#$87'ur';
        6 : R := 'OS/2 - sistema bloqueado';
        7 : R := 'OS/2 - systemet '#$84'r l'#$86'st';
        8 : R := 'OS/2 - systemet er l'#$86'st';
        9 : R := 'OS/2 - '#$83'V'#$83'X'#$83'e'#$83#$80#$82#$CC#$83#$8D#$83'b'#$83'N';
        10 : R := 'OS/2 - '#$CF#$B5#$CD#$B3#$D2#$D1#$CB#$F8#$B6#$A8;
        11 : R := 'OS/2 - '#$BD#$C3#$BD#$BA#$C5#$DB' '#$C0#$E1#$B1#$E8;
        12 : R := 'OS/2 - '#$E1#$A8#$E1#$E2#$A5#$AC#$A0' '#$A7#$A0#$A1#$AB#$AE#$AA#$A8#$E0
        + #$AE#$A2#$A0#$AD#$A0;
        13 : R := #$FB#$E1#$E2#$E5' '#$EF#$A8#$D8#$E6#$E4#$C7' - OS/2';
        14 : R := 'OS/2 - sistem blocat';
      End;
    30 :
      Case Lg Of
        1 : R := 'Program, file or folder (full path):';
        2 : R := 'Programm, Datei oder Ordner (vollst'#$84'ndiger Pfad):';
        3 : R := 'Programa, archivo o carpeta (ruta completa):';
        4 : R := 'Programma, file o cartella (percorso completo):';
        5 : R := 'Program, skedar ose dosje (shtegu i plot'#$89'):';
        6 : R := 'Programa, ficheiro ou pasta (caminho completo):';
        7 : R := 'Program, fil eller mapp (fullst'#$84'ndig s'#$94'kv'#$84'g):';
        8 : R := 'Program, fil eller mappe (fuld sti):';
        9 : R := #$83'v'#$83#$8D#$83'O'#$83#$89#$83#$80#$81'A'#$83't'#$83'@'#$83'C'#$83#$8B
        + #$82#$DC#$82#$BD#$82#$CD#$83't'#$83'H'#$83#$8B#$83'_'#$81'[ ('#$83't'#$83
        + #$8B#$83'p'#$83'X):';
        10 : R := #$B3#$CC#$D0#$F2#$A1#$A2#$CE#$C4#$BC#$FE#$BB#$F2#$CE#$C4#$BC#$FE#$BC#$D0
        + ' ('#$CD#$EA#$D5#$FB#$C2#$B7#$BE#$B6'):';
        11 : R := #$C7#$C1#$B7#$CE#$B1#$D7#$B7#$A5', '#$C6#$C4#$C0#$CF' '#$B6#$C7#$B4#$C2
        + ' '#$C6#$FA#$B4#$F5'('#$C0#$FC#$C3#$BC' '#$B0#$E6#$B7#$CE'):';
        12 : R := #$8F#$E0#$AE#$A3#$E0#$A0#$AC#$AC#$A0', '#$E4#$A0#$A9#$AB' '#$A8#$AB#$A8
        + ' '#$AF#$A0#$AF#$AA#$A0' ('#$AF#$AE#$AB#$AD#$EB#$A9' '#$AF#$E3#$E2#$EC'):';
        13 : R := ':('#$FB#$E5#$A8#$E3#$E4#$C7' '#$D1#$A8#$D3#$E5#$E4#$C7') '#$CF#$E4#$CC
        + #$E5' '#$E8#$C3' '#$BA#$E4#$E5' '#$E8#$C3' '#$AD#$E5#$A8#$E6#$D1#$C8;
        14 : R := 'Program, fi'#$AD'ier sau dosar (cale complet'#$C7'):';
      End;
    31 :
      Case Lg Of
        1 : R := 'Find';
        2 : R := 'Suchen';
        3 : R := 'Buscar';
        4 : R := 'Trova';
        5 : R := 'K'#$89'rko';
        6 : R := 'Procurar';
        7 : R := 'S'#$94'k';
        8 : R := 'S'#$9B'g';
        9 : R := #$8C#$9F#$8D#$F5;
        10 : R := #$B2#$E9#$D5#$D2;
        11 : R := #$C3#$A3#$B1#$E2;
        12 : R := #$8F#$AE#$A8#$E1#$AA;
        13 : R := #$AB#$CD#$C8;
        14 : R := 'Caut'#$C7;
      End;
    32 :
      Case Lg Of
        1 : R := 'Find Objects';
        2 : R := 'Objekte suchen';
        3 : R := 'Buscar objetos';
        4 : R := 'Trova oggetti';
        5 : R := 'K'#$89'rko objekte';
        6 : R := 'Procurar objetos';
        7 : R := 'S'#$94'k objekt';
        8 : R := 'S'#$9B'g efter objekter';
        9 : R := #$83'I'#$83'u'#$83'W'#$83'F'#$83'N'#$83'g'#$82#$CC#$8C#$9F#$8D#$F5;
        10 : R := #$B2#$E9#$D5#$D2#$B6#$D4#$CF#$F3;
        11 : R := #$B0#$B3#$C3#$BC' '#$C3#$A3#$B1#$E2;
        12 : R := #$8F#$AE#$A8#$E1#$AA' '#$AE#$A1#$EA#$A5#$AA#$E2#$AE#$A2;
        13 : R := #$AA#$A8#$E6#$C6#$A8#$E3' '#$F2#$D9' '#$AB#$CD#$C8#$E4#$C7;
        14 : R := 'Caut'#$C7' obiecte';
      End;
    33 :
      Case Lg Of
        1 : R := 'Remove this object';
        2 : R := 'Dieses Objekt entfernen';
        3 : R := 'Quitar este objeto';
        4 : R := 'Rimuovi questo oggetto';
        5 : R := 'Hiq k'#$89't'#$89' objekt';
        6 : R := 'Remover este objeto';
        7 : R := 'Ta bort det h'#$84'r objektet';
        8 : R := 'Fjern dette objekt';
        9 : R := #$82#$B1#$82#$CC#$83'I'#$83'u'#$83'W'#$83'F'#$83'N'#$83'g'#$82#$F0#$8D#$ED
        + #$8F#$9C;
        10 : R := #$C9#$BE#$B3#$FD#$B4#$CB#$B6#$D4#$CF#$F3;
        11 : R := #$C0#$CC' '#$B0#$B3#$C3#$BC' '#$C1#$A6#$B0#$C5;
        12 : R := #$93#$A1#$E0#$A0#$E2#$EC' '#$ED#$E2#$AE#$E2' '#$AE#$A1#$EA#$A5#$AA#$E2;
        13 : R := #$F2#$C6#$A8#$E3#$E4#$C7' '#$C7#$D0#$E7' '#$C9#$E4#$C7#$D2#$C7;
        14 : R := 'Elimin'#$C7' acest obiect';
      End;
    34 :
      Case Lg Of
        1 : R := 'Lockup';
        2 : R := 'Sperren';
        3 : R := 'Bloqueo';
        4 : R := 'Blocco';
        5 : R := 'Ky'#$87'ja';
        6 : R := 'Bloqueio';
        7 : R := 'L'#$86's';
        8 : R := 'L'#$86's';
        9 : R := #$83#$8D#$83'b'#$83'N';
        10 : R := #$CB#$F8#$B6#$A8;
        11 : R := #$C0#$E1#$B1#$DD;
        12 : R := #$81#$AB#$AE#$AA#$A8#$E0#$AE#$A2#$AA#$A0;
        13 : R := #$FB#$E1#$E2#$E4#$C7;
        14 : R := 'Blocare';
      End;
    35 :
      Case Lg Of
        1 : R := 'Lock without password.';
        2 : R := 'Sperre ohne Kennwort.';
        3 : R := 'Bloqueo sin contrase'#$A4'a.';
        4 : R := 'Blocco senza password.';
        5 : R := 'Ky'#$87'je pa fjal'#$89'kalim.';
        6 : R := 'Bloqueio sem palavra-passe.';
        7 : R := 'L'#$86's utan l'#$94'senord.';
        8 : R := 'L'#$86'sning uden adgangskode.';
        9 : R := #$83'p'#$83'X'#$83#$8F#$81'['#$83'h'#$82#$C8#$82#$B5#$82#$C5#$83#$8D#$83
        + 'b'#$83'N'#$82#$B5#$82#$DC#$82#$B7#$81'B';
        10 : R := #$CE#$DE#$C3#$DC#$C2#$EB#$CB#$F8#$B6#$A8#$A1#$A3;
        11 : R := #$BE#$CF#$C8#$A3' '#$BE#$F8#$C0#$CC' '#$C0#$E1#$B1#$DE#$B4#$CF#$B4#$D9'.';
        12 : R := #$81#$AB#$AE#$AA#$A8#$E0#$AE#$A2#$AA#$A0' '#$A1#$A5#$A7' '#$AF#$A0#$E0#$AE
        + #$AB#$EF'.';
        13 : R := '.'#$D1#$E8#$D1#$E5' '#$C9#$E5#$E4#$E3' '#$F2#$E8#$CF#$C8' '#$FB#$E1#$E2;
        14 : R := 'Blocare f'#$C7'r'#$C7' parol'#$C7'.';
      End;
  End;
  TrGet := R;
End;
{ --- fin des traductions du bureau --- }

{ --- debut des trente-deux langues (TOOLS/MKLANGS.PY) --- }
{ ECRIT PAR TOOLS/MKLANGS.PY (donnees de TOOLS/LANGUES.PY et
  TOOLS/TRAD/*.TXT) : ne pas modifier a la main.
  Les 49 langues : LxCode (SET LANGUAGE=), LxCp (page de codes de
  l'affichage), LxCtry (pays, code de COUNTRY=), LxRtl (1 : ecriture
  de droite a gauche, texte en ordre visuel), LxLatin (nom en lettres
  latines), LxNative (nom dans sa propre ecriture, octets de la page
  LxCp), LxOrder (ordre de la liste des langues : ecritures latines,
  grec, cyrillique, hebreu, arabe, Inde, thai, Asie de l'Est). }
Const
  LxN = 49;
  LxCode : Array[0..48] Of String[4] = (
    'FR', 'EN', 'GR', 'SP', 'IT', 'ALB', 'PT', 'SE', 'DK', 'JP', 'CN', 'KR', 'RU', 'AR', 'RO', 'BN', 'BG', 'CA', 'HR', 'FI', 'EL', 'GU', 'HE', 'HI', 'HU', 'ID', 'KN', 'KK', 'LT', 'MS', 'ML', 'MR', 'NL', 'NO', 'OR', 'UR', 'PA', 'PL', 'SK', 'SL', 'TA', 'CS', 'TE', 'TH', 'TR', 'UA', 'VI', 'GA', 'MT');
  LxCp : Array[0..48] Of LongInt = (
    850, 850, 850, 850, 850, 850, 850, 850, 850, 932, 1381, 949, 866, 864, 852, 57003, 866, 850, 852, 850, 869, 57010, 862, 57002, 852, 850, 57008, 1048, 921, 850, 57009, 57002, 850, 850, 57007, 1006, 57011, 852, 852, 852, 57004, 852, 57005, 874, 857, 1125, 1258, 850, 853);
  LxCtry : Array[0..48] Of LongInt = (
    33, 1, 49, 34, 39, 355, 351, 46, 45, 81, 86, 82, 7, 785, 40, 880, 359, 34, 385, 358, 30, 91, 972, 91, 36, 62, 91, 997, 370, 60, 91, 91, 31, 47, 91, 92, 91, 48, 422, 386, 91, 421, 91, 66, 90, 380, 84, 353, 356);
  LxRtl : Array[0..48] Of Byte = (
    0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0);
  LxOrder : Array[0..48] Of Byte = (
    25, 29, 17, 41, 8, 2, 1, 3, 0, 47, 18, 4, 28, 24, 48, 32, 33, 37, 6, 14, 5, 38, 39, 19, 7, 46, 44, 20, 16, 27, 12, 45, 22, 13, 35, 15, 21, 23, 26, 30, 31, 34, 36, 40, 42, 43, 11, 9, 10);
  LxLatin : Array[0..48] Of String[20] = (
    'Francais',
    'English',
    'Deutsch',
    'Espanol',
    'Italiano',
    'Shqip',
    'Portugues',
    'Svenska',
    'Dansk',
    'Nihongo',
    'Zhongwen',
    'Hangugeo',
    'Russkiy',
    'Arabiya',
    'Romana',
    'Bangla',
    'Balgarski',
    'Catala',
    'Hrvatski',
    'Suomi',
    'Ellinika',
    'Gujarati',
    'Ivrit',
    'Hindi',
    'Magyar',
    'Bahasa Indonesia',
    'Kannada',
    'Qazaq tili',
    'Lietuviu',
    'Bahasa Melayu',
    'Malayalam',
    'Marathi',
    'Nederlands',
    'Norsk',
    'Odia',
    'Urdu',
    'Panjabi',
    'Polski',
    'Slovencina',
    'Slovenscina',
    'Tamil',
    'Cestina',
    'Telugu',
    'Thai',
    'Turkce',
    'Ukrainska',
    'Tieng Viet',
    'Gaeilge',
    'Malti');
  LxNative : Array[0..48] Of String[40] = (
    'Fran'#$87'ais',   { FR }
    'English',   { EN }
    'Deutsch',   { GR }
    'Espa'#$A4'ol',   { SP }
    'Italiano',   { IT }
    'Shqip',   { ALB }
    'Portugu'#$88's',   { PT }
    'Svenska',   { SE }
    'Dansk',   { DK }
    #$93#$FA#$96'{'#$8C#$EA,   { JP }
    #$D6#$D0#$CE#$C4,   { CN }
    #$C7#$D1#$B1#$B9#$BE#$EE,   { KR }
    #$90#$E3#$E1#$E1#$AA#$A8#$A9,   { RU }
    #$C9#$EA#$C8#$D1#$EC#$E4#$C7,   { AR }
    'Rom'#$83'n'#$C7,   { RO }
    #$CA#$DA#$A2#$D1#$DA,   { BN }
    #$81#$EA#$AB#$A3#$A0#$E0#$E1#$AA#$A8,   { BG }
    'Catal'#$85,   { CA }
    'Hrvatski',   { HR }
    'Suomi',   { FI }
    #$A8#$E5#$E5#$E1#$E7#$E3#$E4#$9B,   { EL }
    #$B5#$DD#$BA#$CF#$DA#$C2#$DC,   { GU }
    #$9A#$89#$98#$81#$92,   { HE }
    #$D8#$DB#$C6#$E8#$C4#$DC,   { HI }
    'Magyar',   { HU }
    'Bahasa Indonesia',   { ID }
    #$B3#$C6#$E8#$C6#$BF,   { KN }
    #$8D#$E0#$E7#$E0#$9D' '#$F2#$B3#$EB#$B3,   { KK }
    'Lietuvi'#$F8,   { LT }
    'Bahasa Melayu',   { MS }
    #$CC#$D1#$CD#$DA#$D2#$A2,   { ML }
    #$CC#$CF#$DA#$BE#$DC,   { MR }
    'Nederlands',   { NL }
    'Norsk',   { NO }
    #$B0#$BF#$E9#$DB#$A5,   { OR }
    #$F0#$C6#$C9#$B0,   { UR }
    #$C8#$80#$BA#$DA#$CA#$DC,   { PA }
    'Polski',   { PL }
    'Sloven'#$9F'ina',   { SK }
    'Sloven'#$E7#$9F'ina',   { SL }
    #$C2#$CC#$DB#$D3#$E8,   { TA }
    #$AC'e'#$E7'tina',   { CS }
    #$C2#$E0#$D1#$DD#$B5#$DD,   { TE }
    #$E4#$B7#$C2,   { TH }
    'T'#$81'rk'#$87'e',   { TR }
    #$93#$AA#$E0#$A0#$F9#$AD#$E1#$EC#$AA#$A0,   { UA }
    'Ti'#$EA#$EC'ng Vi'#$EA#$F2't',   { VI }
    'Gaeilge',   { GA }
    'Malti');   { MT }

{ numero de la langue du code S (en majuscules) de SET LANGUAGE=, ou
  d'un code aussi reconnu ; -1 s'il est inconnu }
Function LxOfCode(S : String) : LongInt;
Var K : LongInt;
Begin
  LxOfCode := -1;
  If S = 'DE' Then S := 'GR';
  If S = 'ES' Then S := 'SP';
  If S = 'SQ' Then S := 'ALB';
  If S = 'PRT' Then S := 'PT';
  If S = 'SWE' Then S := 'SE';
  If S = 'DNK' Then S := 'DK';
  If S = 'JPN' Then S := 'JP';
  If S = 'JA' Then S := 'JP';
  If S = 'ZH' Then S := 'CN';
  If S = 'CHN' Then S := 'CN';
  If S = 'ZHO' Then S := 'CN';
  If S = 'KO' Then S := 'KR';
  If S = 'KOR' Then S := 'KR';
  If S = 'RUS' Then S := 'RU';
  If S = 'ARA' Then S := 'AR';
  If S = 'ROU' Then S := 'RO';
  If S = 'RUM' Then S := 'RO';
  If S = 'BEN' Then S := 'BN';
  If S = 'BUL' Then S := 'BG';
  If S = 'CAT' Then S := 'CA';
  If S = 'HRV' Then S := 'HR';
  If S = 'CRO' Then S := 'HR';
  If S = 'FIN' Then S := 'FI';
  If S = 'ELL' Then S := 'EL';
  If S = 'GRE' Then S := 'EL';
  If S = 'GUJ' Then S := 'GU';
  If S = 'HEB' Then S := 'HE';
  If S = 'IW' Then S := 'HE';
  If S = 'HIN' Then S := 'HI';
  If S = 'HUN' Then S := 'HU';
  If S = 'IND' Then S := 'ID';
  If S = 'KAN' Then S := 'KN';
  If S = 'KAZ' Then S := 'KK';
  If S = 'KZ' Then S := 'KK';
  If S = 'LIT' Then S := 'LT';
  If S = 'MSA' Then S := 'MS';
  If S = 'MAY' Then S := 'MS';
  If S = 'MAL' Then S := 'ML';
  If S = 'MAR' Then S := 'MR';
  If S = 'NLD' Then S := 'NL';
  If S = 'DUT' Then S := 'NL';
  If S = 'NOR' Then S := 'NO';
  If S = 'NB' Then S := 'NO';
  If S = 'ORI' Then S := 'OR';
  If S = 'ORY' Then S := 'OR';
  If S = 'URD' Then S := 'UR';
  If S = 'PAN' Then S := 'PA';
  If S = 'PUN' Then S := 'PA';
  If S = 'POL' Then S := 'PL';
  If S = 'SLK' Then S := 'SK';
  If S = 'SLO' Then S := 'SK';
  If S = 'SLV' Then S := 'SL';
  If S = 'TAM' Then S := 'TA';
  If S = 'CZ' Then S := 'CS';
  If S = 'CES' Then S := 'CS';
  If S = 'CZE' Then S := 'CS';
  If S = 'TEL' Then S := 'TE';
  If S = 'THA' Then S := 'TH';
  If S = 'TUR' Then S := 'TR';
  If S = 'UKR' Then S := 'UA';
  If S = 'VIE' Then S := 'VI';
  If S = 'VN' Then S := 'VI';
  If S = 'GLE' Then S := 'GA';
  If S = 'MLT' Then S := 'MT';
  For K := 0 To LxN - 1 Do
    If LxCode[K] = S Then LxOfCode := K;
End;

{ textes du bureau dans les langues 15 a 48 : NtOfs[(langue - 15) * NtN
  + K] (K : numero de TrIdx ; -1 : pas de traduction, texte anglais) }
Const
  NtN = 36;
  NtBlob : Array[0..90] Of String[254] = (
    #$07#$D7#$DA#$D8#$DA#$CD#$E8#$CD#$13'OS/2 '#$B3#$CC#$DA#$C6#$E8#$BF' '#$C8
    + #$E8#$CF#$CC#$E8#$C8#$BD#$06#$BF#$E8#$CF#$DA#$A6#$CB#$04#$B9#$DA#$A1#$B8
    + #$10'OS2-Zero '#$D7#$DB#$D7#$E8#$BD#$E1#$CC#$07#$CF#$DB#$C9#$E8#$CF#$E1
    + #$D5#$14'LaunchPad '#$AC' '#$CD#$E5#$B5' '#$B3#$CF#$DD#$C6#$11#$BF#$E8#$CF
    + #$CD#$E9#$DA#$CF#$E1' '#$CD#$E5#$B5' '#$B3#$CF#$DD#$C6#$14#$BF#$E8#$CF#$CD
    + #$E9#$DA#$CF#$E1' '#$CD#$E5#$B5' '#$B3#$CF#$DD#$C6'... '#$C8#$E8#$CF#$E5
    + #$B5#$E8#$CF#$DA#$CC' '#$CA#$DA' '#$C9#$E5#$D1#$E8#$BF#$DA#$CF' '#$CD#$E5
    + #$B5' '#$B3#$CF#$DD#$C6'...'#$09#$B3#$DA#$BA' '#$CA#$DA#$C2#$DB#$D1#$14
    + #$D7#$DA#$CF#$DB#$C2#$E1' '#$B3#$E5#$C6#$E5' '#$B3#$DA#$BA' '#$C6#$E1#$A6
    + #$EA#$11'Enter: '#$C2#$DA#$D1#$DA' '#$B4#$DD#$D1#$DD#$C6#$13'LaunchPad '#$CA
    + #$C6#$E8#$C5' '#$B3#$CF#$DD#$C6'/LaunchPad '#$CA#$C6#$E8#$C5' '#$B3#$CF
    + #$CA#$E1#$C6'? ('#$C8#$CF#$E1,
    #$CF' '#$CA#$DA#$CF' '#$B8#$DA#$D1#$DD' '#$D8#$D1#$E1' '#$C9#$DB#$CF#$CA
    + #$E1')'#$0B#$B9#$DA#$C8#$DA#$CF' '#$C9#$DA#$A6#$D1':'#$09#$C8#$E8#$CF#$DB
    + #$C6#$E8#$BD#$DA#$CF#$10#$C8#$E8#$CF#$DB#$C6#$E8#$BD#$DA#$CF' - '#$D7#$DA
    + #$CF#$DB#$0A#$C9#$DA#$A6#$D1' '#$B9#$DA#$C8#$DD#$C6#$08#$B9#$DA#$C8#$DD
    + #$C6'..."'#$BF#$E1#$D7#$E8#$B3#$BD#$C8' (PMSHELL) '#$D7#$DA#$BF#$E9#$DA
    + ' '#$C4#$DB#$B8#$E8#$B9#$E1' '#$C6#$DA#$EA#$1C#$CC#$DD#$B4#$E5#$D5': * '#$B0
    + ' ? ('#$A8#$C4#$DA#$D8#$CF#$C1': *.CMD)'#$17#$C8#$DA#$D7#$B0#$CD#$E9#$DA
    + #$CF#$E8#$BF' ('#$B4#$DA#$D1#$DB': '#$C6#$E1#$A6'):'#$1A#$C2#$DA#$D1#$DA
    + #$CF' '#$C8#$DA#$D7#$B0#$CD#$E9#$DA#$CF#$E8#$BF' '#$D7#$A2#$CF#$B3#$E8#$D6
    + #$DB#$C2#$EA#$13#$C2#$DA#$D1#$DA#$CF' '#$C8#$DA#$D7#$B0#$CD#$E9#$DA#$CF
    + #$E8#$BF'...'#$0E#$CB#$DD#$D1' '#$C8#$DA#$D7#$B0#$CD#$E9#$DA#$CF#$E8#$BF
    + #$18#$C8#$DA#$D7#$B0#$CD#$E9#$DA#$CF#$E8#$BF', '#$C2#$DA#$CF#$C8#$CF' Enter',
    ':'#$04#$C6#$DA#$CC':'#$17'OS/2 - '#$D7#$DB#$D7#$E8#$BD#$E1#$CC' '#$C2#$DA
    + #$D1#$DA#$CA#$C4#$E8#$C5'&'#$C8#$E8#$CF#$E5#$B5#$E8#$CF#$DA#$CC', '#$C9
    + #$DA#$A6#$D1' '#$CA#$DA' '#$C9#$E5#$D1#$E8#$BF#$DA#$CF' ('#$C8#$DE#$CF#$E8
    + #$C1' '#$C8#$C3'):'#$06#$B4#$DD#$A1#$BA#$DD#$C6#$0C#$CA#$D7#$E8#$C2#$DD
    + ' '#$B4#$DD#$A1#$BA#$DD#$C6#$0D#$AC#$A6' '#$CA#$D7#$E8#$C2#$DD' '#$D7#$CF
    + #$DA#$C6#$04#$C2#$DA#$D1#$DA#$16#$C8#$DA#$D7#$B0#$CD#$E9#$DA#$CF#$E8#$BF
    + ' '#$B9#$DA#$BF#$E9#$DA' '#$C2#$DA#$D1#$DA#$EA#$05#$8F#$AE#$AC#$AE#$E9#$11
    + #$8A#$AE#$AC#$A0#$AD#$A4#$A5#$AD' '#$E0#$A5#$A4' OS/2'#$0A#$93#$E1#$E2#$E0
    + #$AE#$A9#$E1#$E2#$A2#$A0#$07#$98#$A0#$A1#$AB#$AE#$AD#$A8#$10#$91#$A8#$E1
    + #$E2#$A5#$AC#$A0' OS2-Zero'#$06#$8E#$A1#$AD#$AE#$A2#$A8#$12#$84#$AE#$A1
    + #$A0#$A2#$A8' '#$A2' LaunchPad'#$13#$84#$AE#$A1#$A0#$A2#$A8' '#$A2' '#$E7
    + #$A5#$AA#$AC#$A5#$A4#$A6#$A5#$E2#$AE#$16#$84#$AE#$A1#$A0#$A2#$A8' '#$A2
    + ' '#$E7#$A5#$AA#$AC#$A5#$A4#$A6,
    #$A5#$E2#$AE'...'#$1C#$84#$AE#$A1#$A0#$A2#$A8' '#$AF#$E0#$AE#$A3#$E0#$A0
    + #$AC#$A0' '#$A8#$AB#$A8' '#$AF#$A0#$AF#$AA#$A0'...'#$10#$8E#$E2#$AC#$A5
    + #$AD#$A8' '#$A7#$A0#$A4#$A0#$AD#$A8#$A5#$E2#$AE#$18#$8D#$EF#$AC#$A0' '#$A7
    + #$A0#$A4#$A0#$AD#$A8#$EF' '#$A2' '#$AE#$AF#$A0#$E8#$AA#$A0#$E2#$A0'.'#$11
    + 'Enter: '#$AE#$E2#$AA#$AB#$EE#$E7#$A2#$A0#$AD#$A5#$11#$87#$A0#$E2#$A2#$AE
    + #$E0#$A8' LaunchPad@'#$84#$A0' '#$E1#$A5' '#$A7#$A0#$E2#$A2#$AE#$E0#$A8
    + ' '#$AB#$A8' LaunchPad? ('#$A2#$E0#$EA#$E9#$A0' '#$E1#$A5' '#$AF#$E0#$A8
    + ' '#$E1#$AB#$A5#$A4#$A2#$A0#$E9#$AE#$E2#$AE' '#$E1#$E2#$A0#$E0#$E2#$A8#$E0
    + #$A0#$AD#$A5')'#$0E#$94#$A0#$A9#$AB' '#$A7#$A0' '#$AF#$A5#$E7#$A0#$E2':'#$07
    + #$8F#$E0#$A8#$AD#$E2#$A5#$E0#$10#$8F#$E0#$A8#$AD#$E2#$A5#$E0' - '#$AE#$AF
    + #$A0#$E8#$AA#$A0#$0D#$8F#$A5#$E7#$A0#$E2' '#$AD#$A0' '#$E4#$A0#$A9#$AB#$08
    + #$8F#$A5#$E7#$A0#$E2'...%'#$90#$A0#$A1#$AE#$E2#$AD#$A8#$EF#$E2' '#$AF#$AB,
    #$AE#$E2' (PMSHELL) '#$AD#$A5' '#$AE#$E2#$A3#$AE#$A2#$A0#$E0#$EF'.'#$1C
    + #$8C#$A0#$E1#$AA#$A0': * '#$A8' ? ('#$AF#$E0#$A8#$AC#$A5#$E0': *.CMD)'#$16
    + #$8F#$A0#$E0#$AE#$AB#$A0' ('#$AF#$E0#$A0#$A7#$AD#$AE': '#$AD#$EF#$AC#$A0
    + '):"'#$8F#$A0#$E0#$AE#$AB#$A0#$E2#$A0' '#$A7#$A0' '#$A7#$A0#$AA#$AB#$EE
    + #$E7#$A2#$A0#$AD#$A5' '#$A5' '#$A7#$A0#$AF#$A8#$E1#$A0#$AD#$A0'.'#$17#$8F
    + #$A0#$E0#$AE#$AB#$A0' '#$A7#$A0' '#$A7#$A0#$AA#$AB#$EE#$E7#$A2#$A0#$AD#$A5
    + '...'#$0D#$83#$E0#$A5#$E8#$AD#$A0' '#$AF#$A0#$E0#$AE#$AB#$A0#$14#$8F#$A0
    + #$E0#$AE#$AB#$A0', '#$AF#$AE#$E1#$AB#$A5' Enter:'#$04#$88#$AC#$A5':'#$1C
    + 'OS/2 - '#$E1#$A8#$E1#$E2#$A5#$AC#$A0#$E2#$A0' '#$A5' '#$A7#$A0#$AA#$AB
    + #$EE#$E7#$A5#$AD#$A0'%'#$8F#$E0#$AE#$A3#$E0#$A0#$AC#$A0', '#$E4#$A0#$A9
    + #$AB' '#$A8#$AB#$A8' '#$AF#$A0#$AF#$AA#$A0' ('#$AF#$EA#$AB#$A5#$AD' '#$AF
    + #$EA#$E2'):'#$07#$92#$EA#$E0#$E1#$A5#$AD#$A5#$11#$92#$EA,
    #$E0#$E1#$A5#$AD#$A5' '#$AD#$A0' '#$AE#$A1#$A5#$AA#$E2#$A8#$13#$8F#$E0#$A5
    + #$AC#$A0#$E5#$AD#$A8' '#$E2#$AE#$A7#$A8' '#$AE#$A1#$A5#$AA#$E2#$0A#$87#$A0
    + #$AA#$AB#$EE#$E7#$A2#$A0#$AD#$A5#$16#$87#$A0#$AA#$AB#$EE#$E7#$A2#$A0#$AD
    + #$A5' '#$A1#$A5#$A7' '#$AF#$A0#$E0#$AE#$AB#$A0'.'#$05'Ajuda'#$17'Indicador d'#39
    + 'ordres OS/2'#$07'Unitats'#$0A'Plantilles'#$10'Sistema OS2-Zero'#$0A'Actualitza'#$14
    + 'Afegeix al LaunchPad'#$11'Afegeix al calaix'#$14'Afegeix al calaix...$Afegeix un programa o una carpeta...'#$14
    + 'Cancel'#$FA'la ',
    'el treball'#$1F'No hi ha cap treball en espera.'#$13'Retorn: desbloqueja'#$12
    + 'Tanca el LaunchPad/Tancar el LaunchPad? (torna en el proper inici)'#$14
    + 'Fitxer per imprimir:'#$0A'Impressora'#$1C'Impressora - cua de treballs'#$13
    + 'Imprimeix un fitxer'#$0C'Imprimeix...!L'#39'escriptori (PMSHELL) no resp',
    'on.'#$1F'M'#$85'scara: * i ? (exemple: *.CMD)'#$19'Contrasenya (buida: cap):&S'#39
    + 'ha desat la contrasenya de bloqueig.'#$1A'Contrasenya de bloqueig...'#$16
    + 'Contrasenya incorrecta'#$1D'Contrasenya i despr'#$82's Retorn:'#$04'Nom:'#$18
    + 'OS/2 - sistema bloquejat*Programa, fitxer o carpeta (cam'#$A1' complet):'#$05,
    'Cerca'#$0E'Cerca objectes'#$13'Treu aquest objecte'#$08'Bloqueig'#$1B'Bloqueig sense contrasenya.'#$05
    + 'Pomo'#$86#$14'OS/2 naredbeni redak'#$06'Pogoni'#$09'Predlo'#$E7'ci'#$0F
    + 'Sustav OS2-Zero'#$07'Osvje'#$A7'i'#$11'Dodaj u LaunchPad'#$0E'Dodaj u ladicu'#$11
    + 'Dodaj u ladicu...'#$19'Dodaj program ili mapu...'#$0C'Otka'#$A7'i posao'#$18
    + 'Nema poslova na '#$9F'e',
    'kanju.'#$10'Enter: otklju'#$9F'aj'#$11'Zatvori LaunchPad8Zatvoriti LaunchPad? (vra'#$86
    + 'a se pri sljede'#$86'em pokretanju)'#$12'Datoteka za ispis:'#$05'Pisa'#$9F
    + #$13'Pisa'#$9F' - red '#$9F'ekanja'#$0F'Ispi'#$E7'i datoteku'#$09'Ispi'#$E7
    + 'i...$Radna povr'#$E7'ina (PMSHELL) ne reagira.'#$1D'Maska: * i ? (primjer: *.CMD)'#$17
    + 'Lozinka (prazno: ',
    'nema):$Lozinka za zaklju'#$9F'avanje spremljena.'#$1B'Lozinka za zaklju'#$9F
    + 'avanje...'#$0F'Neto'#$9F'na lozinka'#$15'Lozinka, zatim Enter:'#$06'Naziv:'#$17
    + 'OS/2 - sustav zaklju'#$9F'an*Program, datoteka ili mapa (puna putanja):'#$05
    + 'Tra'#$A7'i'#$0D'Tra'#$A7'i objekte'#$12'Ukloni ovaj objekt'#$0D'Zaklju'#$9F
    + 'avanje'#$1A'Zaklju'#$9F'avanje bez',
    ' lozinke.'#$04'Ohje'#$12'OS/2-komentokehote'#$06'Asemat'#$06'Mallit'#$14
    + 'OS2-Zero-j'#$84'rjestelm'#$84#$07'P'#$84'ivit'#$84#$12'Lis'#$84#$84' LaunchPadiin'#$10
    + 'Lis'#$84#$84' laatikkoon'#$13'Lis'#$84#$84' laatikkoon...'#$1B'Lis'#$84
    + #$84' ohjelma tai kansio...'#$0B'Peruuta ty'#$94#$13'Ei odottavia t'#$94
    + 'it'#$84'.'#$13'Enter: avaa lukitus'#$0F'Sulje LaunchPad:Suljetaanko LaunchPad? (p',
    'alaa seuraavassa k'#$84'ynnistyksess'#$84')'#$16'Tulostettava tiedosto:'#$08
    + 'Tulostin'#$12'Tulostin - ty'#$94'jono'#$10'Tulosta tiedosto'#$0A'Tulosta...'#$1D
    + 'Ty'#$94'p'#$94'yt'#$84' (PMSHELL) ei vastaa. Peite: * ja ? (esimerkki: *.CMD)'#$1C
    + 'Salasana (tyhj'#$84': ei mit'#$84#$84'n):'#$1C'Lukitussalasana tallennettu.'#$12
    + 'Lukitussalasana...'#$0E'V',
    #$84#$84'r'#$84' salasana'#$17'Salasana, sitten Enter:'#$05'Nimi:'#$1A'OS/2 - j'#$84
    + 'rjestelm'#$84' lukittu*Ohjelma, tiedosto tai kansio (koko polku):'#$04
    + 'Etsi'#$0E'Etsi objekteja'#$13'Poista t'#$84'm'#$84' objekti'#$07'Lukitus'#$18
    + 'Lukitus ilman salasanaa.'#$07#$A5#$E9#$9E#$E2#$DE#$E3#$D6#$13#$A6#$EB#$D6
    + #$E6#$E6#$9E' '#$DE#$E7#$EE#$E9#$E5#$FD#$E7' OS/2'#$07#$B7#$E9#$E7#$9B#$DD
    + #$DE#$ED#$07#$C6#$EB#$A2#$EE#$F2#$EA#$D6#$10#$CF#$A3#$EC#$EE#$E1#$E6#$D6
    + ' OS2-Zero'#$08#$A4#$E7#$D6#$E7#$9D#$FA,
    #$EC#$E1#$16#$C6#$EB#$E9#$EC#$E2#$9E#$E4#$E1' '#$EC#$EE#$E9' LaunchPad'#$14
    + #$C6#$EB#$E9#$EC#$E2#$9E#$E4#$E1' '#$EC#$EE#$E9' '#$EC#$F2#$EB#$EE#$9B#$EB
    + #$E3#$17#$C6#$EB#$E9#$EC#$E2#$9E#$E4#$E1' '#$EC#$EE#$E9' '#$EC#$F2#$EB#$EE
    + #$9B#$EB#$E3'..."'#$C6#$EB#$E9#$EC#$E2#$9E#$E4#$E1' '#$EA#$EB#$E9#$D8#$EB
    + #$9B#$E6#$E6#$D6#$EE#$E9#$ED' '#$9E' '#$F3#$D6#$E4#$9D#$E5#$E9#$F2'...'#$10
    + #$A4#$E4#$A3#$EB#$FA#$EC#$E1' '#$DE#$EB#$D8#$D6#$EC#$9F#$D6#$ED#$19#$B5
    + #$D6#$E6#$9F#$D6' '#$DE#$EB#$D8#$D6#$EC#$9F#$D6' '#$EC#$DE' '#$D6#$E7#$D6
    + #$E6#$E9#$E7#$9E'.'#$11'Enter: '#$E8#$DE#$E4#$E5#$DE#$9F#$DD#$FA#$E6#$D6
    + #$12#$B5#$E5#$DE#$9F#$EC#$E3#$E6#$E9' LaunchPad:'#$B5#$E5#$DE#$9F#$EC#$E3
    + #$E6#$E9' '#$EE#$E9#$F2' LaunchPad; ('#$DE#$EA#$E3#$EC#$EE#$EB#$9D#$F3#$DE
    + #$E3' '#$EC#$EE#$E1#$E7' '#$DE#$EA#$A2#$E6#$DE#$E7#$E1' '#$DE#$E4#$E4#$9F
    + #$E7#$E1#$EC#$E1')'#$14#$A4#$EB#$F4#$DE#$9F#$E9' '#$D8#$E3,
    #$D6' '#$DE#$E4#$EE#$A3#$EA#$FA#$EC#$E1':'#$09#$A8#$E4#$EE#$F2#$EA#$FA#$EE
    + #$9E#$ED#$10#$A8#$E4#$EE#$F2#$EA#$FA#$EE#$9E#$ED' - '#$E9#$F2#$EB#$9B#$10
    + #$A8#$E4#$EE#$A3#$EA#$FA#$EC#$E1' '#$D6#$EB#$F4#$DE#$9F#$E9#$F2#$0B#$A8
    + #$E4#$EE#$A3#$EA#$FA#$EC#$E1'.../'#$AA' '#$DE#$EA#$E3#$F3#$9B#$E7#$DE#$E3
    + #$D6' '#$DE#$EB#$D8#$D6#$EC#$9F#$D6#$ED' (PMSHELL) '#$DD#$DE#$E7' '#$D6
    + #$EA#$E9#$E4#$EB#$9F#$E7#$DE#$EE#$D6#$E3'."'#$B7#$9B#$EC#$E4#$D6': * '#$E4
    + #$D6#$E3' ? ('#$EA#$D6#$EB#$9B#$DD#$DE#$E3#$D8#$E6#$D6': *.CMD)'#$18#$B5
    + #$FA#$DD#$E3#$E4#$A2#$ED' ('#$E4#$DE#$E7#$A2': '#$E4#$D6#$E7#$9D#$E7#$D6
    + #$ED'):#'#$BE' '#$E4#$FA#$DD#$E3#$E4#$A2#$ED' '#$E4#$E5#$DE#$E3#$DD#$FD
    + #$E6#$D6#$EE#$E9#$ED' '#$D6#$EA#$E9#$E2#$E1#$E4#$DE#$A3#$EE#$E1#$E4#$DE
    + '.'#$16#$B5#$FA#$DD#$E3#$E4#$A2#$ED' '#$E4#$E5#$DE#$E3#$DD#$FD#$E6#$D6#$EE
    + #$E9#$ED'...'#$0D#$B6#$9B#$E2#$E9#$ED' '#$E4#$FA#$DD#$E3#$E4#$A2#$ED#$14
    + #$B5#$FA#$DD#$E3#$E4,
    #$A2#$ED', '#$E6#$DE#$EE#$9B' Enter:'#$06#$92#$E7#$E9#$E6#$D6':'#$19'OS/2 - '#$EC
    + #$A3#$EC#$EE#$E1#$E6#$D6' '#$E4#$E5#$DE#$E3#$DD#$FA#$E6#$9D#$E7#$E9'.'#$C6
    + #$EB#$A2#$D8#$EB#$D6#$E6#$E6#$D6', '#$D6#$EB#$F4#$DE#$9F#$E9' '#$9E' '#$F3
    + #$9B#$E4#$DE#$E5#$E9#$ED' ('#$EA#$E5#$9E#$EB#$E1#$ED' '#$DD#$E3#$D6#$DD
    + #$EB#$E9#$E6#$9E'):'#$09#$A4#$E7#$D6#$E0#$9E#$EE#$E1#$EC#$E1#$16#$A4#$E7
    + #$D6#$E0#$9E#$EE#$E1#$EC#$E1' '#$D6#$E7#$EE#$E3#$E4#$DE#$E3#$E6#$9D#$E7
    + #$FA#$E7#$1F#$A4#$F3#$D6#$9F#$EB#$DE#$EC#$E1' '#$D6#$F2#$EE#$E9#$A3' '#$EE
    + #$E9#$F2' '#$D6#$E7#$EE#$E3#$E4#$DE#$E3#$E6#$9D#$E7#$E9#$F2#$08#$B5#$E5
    + #$DE#$9F#$DD#$FA#$E6#$D6#$16#$B5#$E5#$DE#$9F#$DD#$FA#$E6#$D6' '#$F4#$FA
    + #$EB#$9F#$ED' '#$E4#$FA#$DD#$E3#$E4#$A2'.'#$03#$CC#$C4#$C4#$13'OS/2 '#$A5
    + #$C4#$E1#$D5' '#$C8#$E8#$CF#$E5#$CC#$E8#$C8#$E8#$BD#$06#$BF#$E8#$CF#$DA
    + #$A6#$D4#$05#$C0#$DA#$A2#$B8#$DA#$0F'OS2-Zero '#$D7#$DB#$D7#$E8#$BD#$CC
    + #$09#$C2#$DA#$BA#$DD#$A2' '#$B3#$CF,
    #$E5#$13'LaunchPad '#$CC#$DA#$A2' '#$A8#$CC#$E1#$CF#$E5#$0D#$B4#$DA#$C6
    + #$DA#$CC#$DA#$A2' '#$A8#$CC#$E1#$CF#$E5#$10#$B4#$DA#$C6#$DA#$CC#$DA#$A2
    + ' '#$A8#$CC#$E1#$CF#$E5'...'#$1C#$C8#$E8#$CF#$E5#$B5#$E8#$CF#$DA#$CC' '#$B3
    + #$E1' '#$C9#$E5#$D1#$E8#$BF#$CF' '#$A8#$CC#$E1#$CF#$E5'...'#$0A#$B3#$DA
    + #$CC' '#$CF#$C4' '#$B3#$CF#$E5#$14#$B3#$C2#$DA#$CF#$CC#$DA#$A2' '#$B3#$E5
    + #$A7' '#$B3#$DA#$CC' '#$C6#$C3#$DC'.'#$11'Enter: '#$C2#$DA#$D2#$DD#$A2' '#$B4
    + #$E5#$D1#$E5#$11'LaunchPad '#$CA#$A2#$C5' '#$B3#$CF#$E5'4LaunchPad '#$CA
    + #$A2#$C5' '#$B3#$CF#$D4#$DD#$A2'? ('#$A5#$B5#$D1#$DC' '#$D4#$B4#$C2#$E1
    + ' '#$D5#$CF#$DE' '#$C3#$C2#$DA#$A2' '#$C8#$DA#$B9#$DD#$A2' '#$A5#$D4#$D5
    + #$E1')'#$0D#$B9#$DA#$C8#$D4#$DA#$C6#$DC' '#$C9#$DA#$A6#$D1':'#$08#$C8#$E8
    + #$CF#$DB#$C6#$E8#$BD#$CF#$0F#$C8#$E8#$CF#$DB#$C6#$E8#$BD#$CF' - '#$B3#$C2
    + #$DA#$CF#$09#$C9#$DA#$A6#$D1' '#$B9#$DA#$C8#$E5#$07#$B9#$DA,
    #$C8#$E5'...&'#$BF#$E1#$D7#$E8#$B3#$BD#$E5#$C8' (PMSHELL) '#$C8#$E8#$CF
    + #$C2#$DB#$D7#$DA#$C4' '#$A5#$C8#$C2#$DD#$A2' '#$C6#$C3#$DC'.'#$1F#$CC#$D8
    + #$E5#$CF#$DD#$A2': * '#$A4#$C6#$E1' ? ('#$A8#$C4#$DA#$D8#$CF#$C1': *.CMD)'#$15
    + #$C8#$DA#$D7#$D4#$CF#$E8#$BF' ('#$B4#$DA#$D1#$DC': '#$C6#$D8#$DC#$A2'):'#$17
    + #$C2#$DA#$D2#$DA#$C6#$E5' '#$C8#$DA#$D7#$D4#$CF#$E8#$BF' '#$D7#$DA#$B8#$D4
    + #$E8#$CD#$E5'.'#$11#$C2#$DA#$D2#$DA#$C6#$E5' '#$C8#$DA#$D7#$D4#$CF#$E8#$BF
    + '...'#$0C#$B4#$E5#$BD#$E5' '#$C8#$DA#$D7#$D4#$CF#$E8#$BF#$13#$C8#$DA#$D7
    + #$D4#$CF#$E8#$BF', '#$C8#$B9#$DC' Enter:'#$04#$C6#$DA#$CC':'#$15'OS/2 - '#$D7
    + #$DB#$D7#$E8#$BD#$CC' '#$C2#$DA#$D2#$DA#$CA#$A2#$C5#39#$C8#$E8#$CF#$E5#$B5
    + #$E8#$CF#$DA#$CC', '#$C9#$DA#$A6#$D1' '#$B3#$E1' '#$C9#$E5#$D1#$E8#$BF#$CF
    + ' ('#$C8#$DE#$CF#$E5' '#$CC#$DA#$CF#$E8#$B5'):'#$04#$D5#$E5#$C5#$E5#$0B
    + #$D4#$D7#$E8#$C2#$DD#$B0' '#$D5,
    #$E5#$C5#$E5#$0D#$A5' '#$D4#$D7#$E8#$C2#$DD' '#$D8#$BD#$DA#$D4#$E5#$05#$C2
    + #$DA#$D2#$DD#$A2#$15#$C8#$DA#$D7#$D4#$CF#$E8#$BF' '#$D4#$B5#$CF#$C6#$DD
    + #$A2' '#$C2#$DA#$D2#$DD#$A2'.'#$04#$84#$98#$86#$92#$12'OS/2 '#$8C#$99' '#$84
    + #$83#$85#$97#$94' '#$9A#$98#$85#$99#$06#$8D#$89#$90#$90#$85#$8B#$06#$9A
    + #$85#$89#$90#$81#$9A#$0E'OS2-Zero '#$9A#$8B#$98#$92#$8E#$05#$8F#$85#$90
    + #$92#$98#$11'LaunchPad-'#$8C' '#$84#$94#$91#$85#$84#$0C#$84#$98#$89#$82
    + #$8E#$8C' '#$84#$94#$91#$85#$84#$0F'...'#$84#$98#$89#$82#$8E#$8C' '#$84
    + #$94#$91#$85#$84#$19'...'#$84#$89#$89#$97#$89#$9A' '#$85#$80' '#$9A#$89
    + #$90#$8B#$85#$9A' '#$9A#$94#$91#$85#$84#$0C#$84#$83#$85#$81#$92#$84' '#$8C
    + #$85#$88#$89#$81#$10'.'#$98#$85#$9A#$81' '#$9A#$85#$83#$85#$81#$92' '#$8F
    + #$89#$80#$12#$84#$8C#$89#$92#$90' '#$8C#$85#$88#$89#$81' :Enter'#$0F'LaunchPad '#$9A
    + #$98#$89#$82#$91#39'('#$84#$80#$81#$84' '#$84#$8C#$92#$94#$84,
    #$81' '#$98#$85#$86#$87#$89') ?LaunchPad '#$9A#$80' '#$98#$85#$82#$91#$8C
    + #$0C':'#$84#$91#$94#$83#$84#$8C' '#$95#$81#$85#$97#$05#$9A#$91#$94#$83#$8E
    + #$0B#$98#$85#$9A' - '#$9A#$91#$94#$83#$8E#$0A#$95#$81#$85#$97' '#$9A#$91
    + #$94#$83#$84#$08'...'#$84#$91#$94#$83#$84'!.'#$81#$89#$82#$8E' '#$85#$90
    + #$89#$80' (PMSHELL) '#$84#$83#$85#$81#$92#$84' '#$8F#$87#$8C#$85#$99#$1A
    + '(CMD.* :'#$84#$8E#$82#$85#$83') ?-'#$85' * :'#$84#$8B#$91#$8E#$11':('#$80
    + #$8C#$8C' :'#$97#$89#$98') '#$84#$8E#$91#$89#$91#$13'.'#$84#$98#$8E#$99
    + #$90' '#$84#$8C#$89#$92#$90#$84' '#$9A#$8E#$91#$89#$91#$0E'...'#$84#$8C
    + #$89#$92#$90' '#$9A#$8E#$91#$89#$91#$0B#$84#$89#$85#$82#$99' '#$84#$8E#$91
    + #$89#$91#$11':Enter '#$86#$80#$85' ,'#$84#$8E#$91#$89#$91#$03':'#$8D#$99
    + #$13#$84#$8C#$85#$92#$90' '#$9A#$8B#$98#$92#$8E#$84' - OS/2":('#$80#$8C
    + #$8E' ',
    #$81#$89#$9A#$90') '#$84#$89#$89#$97#$89#$9A' '#$85#$80' '#$95#$81#$85#$97
    + ' ,'#$9A#$89#$90#$8B#$85#$9A#$05#$99#$85#$94#$89#$87#$0B#$8D#$89#$8E#$96
    + #$92' '#$99#$85#$94#$89#$87#$0B#$84#$86' '#$8D#$96#$92' '#$9A#$98#$91#$84
    + #$05#$84#$8C#$89#$92#$90#$10'.'#$84#$8E#$91#$89#$91' '#$80#$8C#$8C' '#$84
    + #$8C#$89#$92#$90#$06#$D7#$D8#$DA#$CD#$C2#$DA#$14'OS/2 '#$B3#$CC#$DA#$A2
    + #$BF' '#$C8#$E8#$CF#$E7#$CC#$E8#$C8#$E8#$BD#$06#$BF#$E8#$CF#$DA#$A6#$D4
    + #$05#$D7#$DA#$A1#$B8#$E1#$0F'OS2-Zero '#$D7#$DB#$D7#$E8#$BD#$CC#$0A#$C2
    + #$DA#$BA#$E9#$DA' '#$B3#$CF#$E1#$A2#$14'LaunchPad '#$CC#$E1#$A2' '#$BA#$E5
    + #$BF#$E9#$E1#$A2#$10#$C4#$CF#$DA#$BA#$E9' '#$CC#$E1#$A2' '#$BA#$E5#$BF#$E9
    + #$E1#$A2#$13#$C4#$CF#$DA#$BA#$E9' '#$CC#$E1#$A2' '#$BA#$E5#$BF#$E9#$E1#$A2
    + '...'#$1E#$C8#$E8#$CF#$E5#$B5#$E8#$CF#$DA#$CC' '#$CD#$DA' '#$C9#$E9#$E5
    + #$D1#$E8#$BF#$CF' '#$BA#$E5#$BF#$E9#$E1#$A2'...'#$0F#$B3#$DA#$CF#$E8#$CD
    + ' '#$CF#$C4#$E8#$C4' '#$B3#$CF#$E1#$A2,
    #$18#$B3#$C2#$DA#$CF' '#$CC#$E1#$A2' '#$B3#$E5#$A7' '#$B3#$DA#$CF#$E8#$CD
    + ' '#$C6#$D8#$DC#$A2#$EA#$0C'Enter: '#$A4#$C6#$D1#$E7#$B3#$12'LaunchPad '#$CA
    + #$A2#$C4' '#$B3#$CF#$E1#$A2'2LaunchPad '#$CA#$A2#$C4' '#$B3#$CF#$E1#$A2
    + '? ('#$A4#$B5#$D1#$DC' '#$CA#$DA#$CF' '#$D5#$DD#$CF#$DE' '#$D8#$E5#$C6#$E1
    + ' '#$C8#$CF' '#$D1#$E6#$BD#$E1#$B5#$DA')'#$0F#$B9#$DA#$C8#$C6#$E1' '#$B3
    + #$DC' '#$C9#$E9#$DA#$A6#$D1':'#$07#$C8#$E8#$CF#$DB#$A2#$BD#$CF#$0E#$C8#$E8
    + #$CF#$DB#$A2#$BD#$CF' - '#$B3#$C2#$DA#$CF#$0B#$C9#$E9#$DA#$A6#$D1' '#$B9
    + #$DA#$C8#$E1#$A2#$08#$B9#$DA#$C8#$E1#$A2'...$'#$BF#$E1#$D7#$E8#$B3#$BD#$E7
    + #$C8' (PMSHELL) '#$BA#$D4#$DA#$CA' '#$C6#$D8#$DC#$A2' '#$C4#$E1' '#$CF#$D8
    + #$DA#$EA#$1D#$CC#$DA#$D7#$E8#$B3': * '#$B1#$CF' ? ('#$A8#$C4#$DA#$D8#$CF
    + #$C1': *.CMD)'#$19#$C8#$DA#$D7#$D4#$CF#$E8#$BF' ('#$B4#$DA#$D1#$DC': '#$B3
    + #$E5#$A7,
    ' '#$C6#$D8#$DC#$A2'):'#$16#$D1#$E7#$B3' '#$C8#$DA#$D7#$D4#$CF#$E8#$BF' '#$D7
    + #$D8#$E1#$BA#$DA' '#$B5#$CD#$DA#$EA#$0E#$D1#$E7#$B3' '#$C8#$DA#$D7#$D4#$CF
    + #$E8#$BF'...'#$0B#$B5#$D1#$C2' '#$C8#$DA#$D7#$D4#$CF#$E8#$BF#$13#$C8#$DA
    + #$D7#$D4#$CF#$E8#$BF', '#$C9#$DB#$CF' Enter:'#$04#$C6#$DA#$CC':'#$14'OS/2 - '#$D7
    + #$DB#$D7#$E8#$BD#$CC' '#$D1#$E7#$B3' '#$D8#$E2'&'#$C8#$E8#$CF#$E5#$B5#$E8
    + #$CF#$DA#$CC', '#$C9#$E9#$DA#$A6#$D1' '#$CD#$DA' '#$C9#$E9#$E5#$D1#$E8#$BF
    + #$CF' ('#$C8#$DE#$CF#$DA' '#$C8#$C3'):'#$05#$B4#$E5#$BA#$E1#$A2#$0D#$D4
    + #$D7#$E8#$C2#$DD#$AC#$A1' '#$B4#$E5#$BA#$E1#$A2#$0E#$CD#$D8' '#$D4#$D7#$E8
    + #$C2#$DD' '#$D8#$BD#$DA#$AC#$A1#$03#$D1#$E7#$B3#$14#$CA#$DB#$C6#$DA' '#$C8
    + #$DA#$D7#$D4#$CF#$E8#$BF' '#$B3#$DA' '#$D1#$E7#$B3#$EA#$04'S'#$A3'g'#$A2
    + #$0F'OS/2 parancssor'#$09'Meghajt'#$A2'k'#$08'Sablonok'#$11'OS2-Zero re',
    'ndszer'#$09'Friss'#$A1't'#$82's'#$18'Hozz'#$A0'ad'#$A0's a LaunchPadhez'#$13
    + 'Hozz'#$A0'ad'#$A0's a fi'#$A2'khoz'#$16'Hozz'#$A0'ad'#$A0's a fi'#$A2'khoz... Program vagy mappa hozz'#$A0
    + 'ad'#$A0'sa...'#$14'Feladat megszak'#$A1't'#$A0'sa'#$17'Nincs v'#$A0'rakoz'#$A2
    + ' feladat.'#$0F'Enter: felold'#$A0's'#$12'LaunchPad bez'#$A0'r'#$A0'sa9Bez'#$A0
    + 'rja a LaunchPadet? (a k'#$94'vetkez'#$8B' ind'#$A1't'#$A0'skor visszat'#$82
    + 'r',
    ')'#$11'Nyomtatand'#$A2' f'#$A0'jl:'#$08'Nyomtat'#$A2#$0E'Nyomtat'#$A2' - sor'#$0F
    + 'F'#$A0'jl nyomtat'#$A0'sa'#$0C'Nyomtat'#$A0's...!Az asztal (PMSHELL) nem v'#$A0
    + 'laszol.'#$1C'Maszk: * '#$82's ? (p'#$82'lda: *.CMD)'#$15'Jelsz'#$A2' ('#$81
    + 'res: nincs):'#$19'A z'#$A0'rol'#$A0'si jelsz'#$A2' mentve.'#$12'Z'#$A0
    + 'rol'#$A0'si jelsz'#$A2'...'#$0C'Hib'#$A0's jelsz'#$A2#$13'Jelsz'#$A2', majd Enter:'#$04
    + 'N'#$82'v:'#$19'OS/2 - a rend',
    'szer z'#$A0'rolva-Program, f'#$A0'jl vagy mappa (teljes el'#$82'r'#$82
    + 'si '#$A3't):'#$07'Keres'#$82's'#$13'Objektumok keres'#$82'se'#$15'Objektum elt'#$A0
    + 'vol'#$A1't'#$A0'sa'#$07'Z'#$A0'rol'#$A0's'#$16'Z'#$A0'rol'#$A0's jelsz'#$A2
    + ' n'#$82'lk'#$81'l.'#$07'Bantuan'#$14'Prompt perintah OS/2'#$05'Drive'#$07
    + 'Templat'#$0F'Sistem OS2-Zero'#$08'Segarkan'#$16'Tambahkan ke LaunchPad'#$11
    + 'Tambahkan ke laci'#$14'Tamba',
    'hkan ke laci... Tambahkan program atau folder...'#$12'Batalkan pekerjaan'#$1D
    + 'Tidak ada pekerjaan menunggu.'#$11'Enter: buka kunci'#$0F'Tutup LaunchPad>Tutup LaunchPad? (akan muncul lagi saat dinyalakan berikutnya)'#$14
    + 'Berkas yang dicetak:'#$08'Pencetak'#$12'Pencetak - antrean'#$0C'Cetak berk',
    'as'#$08'Cetak..."Desktop (PMSHELL) tidak merespons.'#$1F'Masker: * dan ? (contoh: *.CMD)'#$1F
    + 'Kata sandi (kosong: tidak ada):'#$1A'Kata sandi kunci disimpan.'#$13'Kata sandi kunci...'#$10
    + 'Kata sandi salah'#$17'Kata sandi, lalu Enter:'#$05'Nama:'#$16'OS/2 - sistem terkunci-Program, berkas, atau fold',
    'er (jalur lengkap):'#$04'Cari'#$0A'Cari objek'#$0F'Hapus objek ini'#$05
    + 'Kunci'#$17'Kunci tanpa kata sandi.'#$04#$D7#$D8#$DA#$CD#$0F'OS/2 '#$A5
    + #$BA#$E8#$BC#$DA' '#$D7#$DA#$D1#$DD#$0A#$BF#$E8#$CF#$E2#$D4#$E8#$E8#$B5
    + #$D2#$DD#$08#$C6#$CC#$DE#$C6#$E0#$B5#$D2#$DD#$11'OS2-Zero '#$D4#$E8#$CD
    + #$D4#$D7#$E8#$C3#$E0#$08#$C6#$D4#$DC#$B3#$CF#$DB#$D7#$DD#$13'LaunchPad '#$B5
    + #$E0' '#$D7#$E1#$CF#$DB#$D7#$DD#$11#$BF#$E8#$CF#$DA#$CD#$CF#$E8#$E8#$B5
    + #$E0' '#$D7#$E1#$CF#$DB#$D7#$DD#$14#$BF#$E8#$CF#$DA#$CD#$CF#$E8#$E8#$B5
    + #$E0' '#$D7#$E1#$CF#$DB#$D7#$DD'...'#$1F#$C8#$E8#$CF#$E5#$B5#$E8#$CF#$DA
    + #$A2' '#$A4#$C3#$D4#$DA' '#$B3#$BF#$C2#$B3#$E5#$D5' '#$D7#$E1#$CF#$DB#$D7
    + #$DD'...'#$0A#$B3#$E0#$D1#$D7' '#$CF#$C4#$E8#$C4#$DD#$14#$D7#$CF,
    #$C2#$DB#$CD#$D1#$E8#$D1#$DB' '#$B3#$E0#$D1#$D7' '#$A6#$D1#$E8#$D1'.'#$0F
    + 'Enter: '#$CA#$DC#$B5' '#$C2#$E0#$CF#$E0#$10'LaunchPad '#$CC#$DD#$B8#$E8
    + #$B8#$DD'4LaunchPad '#$CC#$DD#$B8#$E8#$B8#$CA#$E1#$B3#$E0'? ('#$CC#$DD#$A2
    + #$C4#$DB#$C6' '#$C8#$E8#$CF#$DA#$CF#$A2#$CB#$C4#$D1#$E8#$D1#$DB' '#$CC#$CF
    + #$D2#$DD#$C2#$E8#$C2#$C4#$E0')'#$0E#$CC#$DD#$C4#$E8#$CF#$DB#$D7#$DD#$D4
    + ' '#$B3#$BF#$C2':'#$06#$CC#$DD#$C4#$E8#$CF#$B3#$0D#$CC#$DD#$C4#$E8#$CF#$B3
    + ' - '#$D7#$CF#$C2#$DB#$0C#$B3#$BF#$C2' '#$CC#$DD#$C4#$E8#$CF#$DB#$D7#$DD
    + #$0B#$CC#$DD#$C4#$E8#$CF#$DB#$D7#$DD'...&'#$BF#$E0#$D7#$E8#$B3#$E8#$E8#$BD
    + #$DA#$C8#$E8' (PMSHELL) '#$D7#$E8#$C8#$A2#$C4#$DB#$D7#$DD#$C2#$E8#$C2#$DB
    + #$D1#$E8#$D1'.'#$1E#$CC#$DD#$B4#$D4#$DA#$BF': * '#$CC#$C2#$E8#$C2#$DD' ? ('#$A8
    + #$C4#$DA': *.CMD)'#$15#$B5#$DD#$C8#$E8#$C2#$C8#$C4' ('#$B4#$DA#$D1#$DB': '#$A6
    + #$D1#$E8,
    #$D1'):'#$18#$CA#$DC#$B5#$C4' '#$B5#$DD#$C8#$E8#$C2#$C8#$C4' '#$A8#$D2#$DB
    + #$D7#$D1#$DA#$B5#$DB#$C4#$E0'.'#$0F#$CA#$DC#$B5#$C4' '#$B5#$DD#$C8#$E8#$C2
    + #$C8#$C4'...'#$0D#$C2#$C8#$E8#$C8#$DD' '#$B5#$DD#$C8#$E8#$C2#$C8#$C4#$14
    + #$B5#$DD#$C8#$E8#$C2#$C8#$C4', '#$C6#$A2#$C2#$CF' Enter:'#$06#$D8#$E0#$D7
    + #$CF#$DD':'#$15'OS/2 - '#$D4#$E8#$CD#$D4#$D7#$E8#$C3#$E0#$B5#$E0' '#$CA
    + #$DC#$B5'('#$C8#$E8#$CF#$E5#$B5#$E8#$CF#$DA#$A2', '#$B3#$BF#$C2' '#$A4#$C3
    + #$D4#$DA' '#$B3#$BF#$C2#$B3#$E5#$D5' ('#$C8#$DE#$CF#$E8#$C1' '#$C4#$DA#$CF
    + #$DB'):'#$06#$D8#$DD#$BF#$DD#$B3#$DD#$12#$D4#$D7#$E8#$C2#$DD#$B5#$D2#$C6
    + #$E8#$C6#$DD' '#$D8#$DD#$BF#$DD#$B3#$DD#$0C#$A7' '#$D4#$D7#$E8#$C2#$DD' '#$C2
    + #$E0#$B5#$E0#$03#$CA#$DC#$B5#$12#$B5#$DD#$C8#$E8#$C2#$C8#$C4#$D4#$DB#$D1
    + #$E8#$D1#$C4' '#$CA#$DC#$B5'.'#$08#$C0#$ED#$FB#$9D#$F2#$E0#$EC#$E0#$14'OS/2 '#$EA
    + #$EE#$EC#$E0#$ED#$E4#$E0#$EB#$FB#$9D' '#$E6#$EE#$EB#$FB#$08#$C4#$E8#$F1
    + #$EA#$B3#$EB#$E5#$F0#$07#$AF#$EB#$E3,
    #$B3#$EB#$E5#$F0#$0F'OS2-Zero '#$E6#$BF#$E9#$E5#$F1#$B3#$07#$C6#$E0#$BE
    + #$E0#$F0#$F2#$F3#$11'LaunchPad-'#$9D#$E0' '#$9D#$EE#$F1#$F3#$0D#$D2#$E0
    + #$F0#$F2#$EF#$E0#$BA#$E0' '#$9D#$EE#$F1#$F3#$10#$D2#$E0#$F0#$F2#$EF#$E0
    + #$BA#$E0' '#$9D#$EE#$F1#$F3'...'#$1A#$C1#$E0#$BA#$E4#$E0#$F0#$EB#$E0#$EC
    + #$E0' '#$ED#$E5' '#$E1#$F3#$EC#$E0' '#$9D#$EE#$F1#$F3'...'#$15#$D2#$E0#$EF
    + #$F1#$FB#$F0#$EC#$E0#$E4#$E0#$ED' '#$E1#$E0#$F1' '#$F2#$E0#$F0#$F2#$F3#$15
    + #$CA#$E5#$E7#$E5#$EA#$F2#$E5' '#$F2#$E0#$EF#$F1#$FB#$F0#$EC#$E0' '#$E6#$EE
    + #$9D'.'#$12'Enter: '#$9D#$A2#$EB#$FB#$EF#$F2#$FB' '#$E0#$F8#$F3#$0E'LaunchPad '#$E6
    + #$E0#$E1#$F3'3LaunchPad '#$E6#$E0#$E1#$FB#$EB#$F1#$FB#$ED' '#$E1#$E0'? ('#$EA
    + #$E5#$EB#$E5#$F1#$B3' '#$B3#$F1#$EA#$E5' '#$9D#$EE#$F1#$F3#$E4#$E0' '#$EE
    + #$F0#$E0#$EB#$E0#$E4#$FB')'#$15#$C1#$E0#$F1#$FB#$EF' '#$F8#$FB#$BA#$E0#$F0
    + #$E0#$F2#$FB#$ED' '#$F4#$E0#$E9,
    #$EB':'#$07#$CF#$F0#$E8#$ED#$F2#$E5#$F0#$0F#$CF#$F0#$E8#$ED#$F2#$E5#$F0
    + ' - '#$EA#$E5#$E7#$E5#$EA#$13#$D4#$E0#$E9#$EB#$E4#$FB' '#$E1#$E0#$F1#$FB
    + #$EF' '#$F8#$FB#$BA#$E0#$F0#$F3#$0F#$C1#$E0#$F1#$FB#$EF' '#$F8#$FB#$BA#$E0
    + #$F0#$F3'...&'#$C6#$A2#$EC#$FB#$F1' '#$BF#$F1#$F2#$E5#$EB#$B3' (PMSHELL) '#$E6
    + #$E0#$F3#$E0#$EF' '#$E1#$E5#$F0#$EC#$E5#$E9#$E4#$B3'.'#$1E#$CC#$E0#$F1#$EA
    + #$E0': * '#$E6#$BC#$ED#$E5' ? ('#$EC#$FB#$F1#$E0#$EB': *.CMD)'#$14#$8D#$A2
    + #$EF#$E8#$FF#$F1#$B4#$E7' ('#$E1#$EE#$F1': '#$E6#$EE#$9D'):'#$19#$8D#$A2
    + #$EB#$FB#$EF' '#$9D#$A2#$EF#$E8#$FF#$F1#$B4#$E7#$B3' '#$F1#$E0#$9D#$F2#$E0
    + #$EB#$E4#$FB'.'#$12#$8D#$A2#$EB#$FB#$EF' '#$9D#$A2#$EF#$E8#$FF#$F1#$B4#$E7
    + #$B3'...'#$0D#$8D#$A2#$EF#$E8#$FF#$F1#$B4#$E7' '#$9D#$E0#$F2#$E5#$1C#$8D
    + #$A2#$EF#$E8#$FF#$F1#$B4#$E7', '#$F1#$EE#$E4#$E0#$ED' '#$EA#$E5#$E9#$B3
    + #$ED' Enter:'#$06#$C0#$F2#$E0#$F3#$FB':'#$17'OS/2 ',
    '- '#$E6#$BF#$E9#$E5' '#$9D#$A2#$EB#$FB#$EF#$F2#$E0#$EB#$BA#$E0#$ED'%'#$C1
    + #$E0#$BA#$E4#$E0#$F0#$EB#$E0#$EC#$E0', '#$F4#$E0#$E9#$EB' '#$ED#$E5' '#$E1
    + #$F3#$EC#$E0' ('#$F2#$EE#$EB#$FB#$9D' '#$E6#$EE#$EB'):'#$05#$B2#$E7#$E4
    + #$E5#$F3#$10#$CD#$FB#$F1#$E0#$ED#$E4#$E0#$F0#$E4#$FB' '#$B3#$E7#$E4#$E5
    + #$F3#$17#$C1#$A2#$EB' '#$ED#$FB#$F1#$E0#$ED#$E4#$FB' '#$E0#$EB#$FB#$EF' '#$F2
    + #$E0#$F1#$F2#$E0#$F3#$05#$8D#$A2#$EB#$FB#$EF#$12#$8D#$A2#$EF#$E8#$FF#$F1
    + #$B4#$E7#$F1#$B3#$E7' '#$9D#$A2#$EB#$FB#$EF'.'#$07#$DE'inynas'#$13'OS/2 komand'#$F8
    + ' eilut'#$EB#$06'Diskai'#$08#$D0'ablonai'#$10'OS2-Zero sistema'#$0A'Atnaujinti'#$14
    + #$C1'traukti '#$E1' LaunchPad'#$12#$C1'traukti '#$E1' stal'#$E8'i'#$F8#$15
    + #$C1'traukti '#$E1' st',
    'al'#$E8'i'#$F8'...'#$1F#$C1'traukti program'#$E0' ar aplank'#$E0'...'#$10
    + 'At'#$F0'aukti u'#$FE'duot'#$E1#$15'Eil'#$EB'je u'#$FE'duo'#$E8'i'#$F8' n'#$EB
    + 'ra.'#$10'Enter: atrakinti'#$11'U'#$FE'verti LaunchPad-U'#$FE'verti LaunchPad? (gr'#$E1
    + #$F0' kito paleidimo metu)'#$14'Spausdinamas failas:'#$0D'Spausdintuvas'#$14
    + 'Spausdintuvas - eil'#$EB#$10'Spausdinti fail'#$E0#$0D'Spausdinti...'#$1F
    + 'Darbal',
    'aukis (PMSHELL) neatsako.'#$1F'Kauk'#$EB': * ir ? (pavyzdys: *.CMD)'#$1C
    + 'Slapta'#$FE'odis (tu'#$F0#$E8'ias: n'#$EB'ra):'#$1D'U'#$FE'rakto slapta'#$FE
    + 'odis '#$E1'ra'#$F0'ytas.'#$16'U'#$FE'rakto slapta'#$FE'odis...'#$17'Neteisingas slapta'#$FE
    + 'odis'#$18'Slapta'#$FE'odis, tada Enter:'#$0C'Pavadinimas:'#$18'OS/2 - sistema u'#$FE
    + 'rakinta,Programa, failas ar aplanka',
    's (visas kelias):'#$07'Ie'#$F0'koti'#$0F'Ie'#$F0'koti objekt'#$F8#$14'Pa'#$F0
    + 'alinti '#$F0#$E1' objekt'#$E0#$08'U'#$FE'raktas'#$19'U'#$FE'raktas be slapta'#$FE
    + 'od'#$FE'io.'#$07'Bantuan'#$14'Prompt perintah OS/2'#$06'Pemacu'#$07'Templat'#$0F
    + 'Sistem OS2-Zero'#$0C'Segar semula'#$16'Tambahkan ke LaunchPad'#$11'Tambahkan ke laci'#$14
    + 'Tambahkan ke laci... Tambahkan program ata',
    'u folder...'#$12'Batalkan pekerjaan'#$19'Tiada pekerjaan menunggu.'#$11
    + 'Enter: buka kunci'#$0F'Tutup LaunchPad@Tutup LaunchPad? (akan muncul lagi semasa dinyalakan berikutnya)'#$12
    + 'Fail yang dicetak:'#$08'Pencetak'#$12'Pencetak - antrean'#$0A'Cetak fail'#$08
    + 'Cetak..."Desktop (PMSHELL) tidak merespo',
    'ns.'#$1F'Masker: * dan ? (contoh: *.CMD)'#$1C'Kata laluan (kosong: tiada):'#$1B
    + 'Kata laluan kunci disimpan.'#$14'Kata laluan kunci...'#$11'Kata laluan salah'#$18
    + 'Kata laluan, lalu Enter:'#$05'Nama:'#$16'OS/2 - sistem terkunci+Program, fail, atau folder (jalur lengkap):'#$04
    + 'Cari'#$0A'Cari objek'#$0F'Padam ob',
    'jek ini'#$05'Kunci'#$18'Kunci tanpa kata laluan.'#$05#$D7#$D8#$DA#$CD#$A2
    + #$0F'OS/2 '#$B3#$CC#$DA#$81#$BF#$E8' '#$D1#$E2#$81#$08#$BF#$E8#$CF#$E2#$D4
    + #$DD#$B3#$84#$07#$CC#$DA#$C2#$DF#$B3#$B3#$84#$11'OS2-Zero '#$D7#$DB#$D7
    + #$E8#$D0#$E8#$D0#$A2#$09#$C8#$DD#$C2#$DD#$B3#$E8#$B3#$DD#$B3#$14'LaunchPad '#$83
    + ' '#$B8#$E1#$82#$B3#$E8#$B3#$DD#$B3#$11#$BF#$E8#$CF#$E5#$CD#$D0#$DB#$83
    + ' '#$B8#$E1#$82#$B3#$E8#$B3#$DD#$B3#$14#$BF#$E8#$CF#$E5#$CD#$D0#$DB#$83
    + ' '#$B8#$E1#$82#$B3#$E8#$B3#$DD#$B3'...&'#$C8#$E8#$CF#$E5#$B5#$E8#$CF#$DA
    + #$A2' '#$A4#$D1#$E8#$D1#$E0#$B7#$E8#$B3#$DB#$83' '#$C9#$E5#$84#$BF#$82' '#$B8
    + #$E1#$82#$B3#$E8#$B3#$DD#$B3'...'#$0F#$BA#$E5#$D1#$DB' '#$D0#$C4#$E8#$C4
    + #$DA#$B3#$E8#$B3#$DD#$B3#$12#$C6#$DB#$CF#$CD#$DB#$83' '#$BA#$E5#$D1#$DB
    + #$B3#$D2#$DB#$D1#$E8#$D1'.'#$16'Enter: '#$C8#$DE#$BD#$E8#$BD#$E8' ',
    #$C2#$DD#$D0#$B3#$E8#$B3#$DD#$B3#$13'LaunchPad '#$A4#$BD#$CD#$E8#$B3#$E8
    + #$B3#$DD#$B3'3LaunchPad '#$A4#$BD#$CD#$E8#$B3#$E8#$B3#$C1#$E5'? ('#$A4#$BD
    + #$DD#$C2#$E8#$C2' '#$A5#$CF#$A2#$CB#$C2#$E8#$C2#$DB#$83' '#$C2#$DB#$CF#$DB
    + #$B3#$E0' '#$D4#$CF#$DD#$A2')'#$14#$A4#$B8#$E8#$B8#$BD#$DB#$B3#$E8#$B3#$DA
    + #$C6#$DD#$D2#$E8#$D2' '#$C9#$CD#$83':'#$08#$C8#$E8#$CF#$DB#$C6#$E8#$D0#$82
    + #$0E#$C8#$E8#$CF#$DB#$C6#$E8#$D0#$82' - '#$C6#$DB#$CF#$0F#$C9#$CD#$83' '#$A4
    + #$B8#$E8#$B8#$BD#$DB#$B3#$E8#$B3#$DD#$B3#$0E#$A4#$B8#$E8#$B8#$BD#$DB#$B3
    + #$E8#$B3#$DD#$B3'...+'#$BF#$E0#$D7#$E8#$B3#$E8#$BD#$E5#$C8#$E8#$C8#$E8' (PMSHELL) '#$C8
    + #$E8#$CF#$C2#$DB#$B3#$CF#$DB#$B3#$E8#$B3#$DD#$C6#$E8#$C6#$DB#$D1#$E8#$D1
    + '.'#$1E#$CC#$DA#$D7#$E8#$B3#$E8': * '#$A8#$A2' ? '#$A8#$A2' ('#$A8#$C4#$DA
    + ': *.CMD)'#$19#$C8#$DA#$D7#$E8#$E8#$D4#$E1#$BF#$E8' ('#$D5#$DE#$C6#$E8#$CD
    + #$A2': '#$A6#$D1#$E8,
    #$D1'):!'#$C8#$DE#$BD#$E8#$BD#$DB#$C6#$E8#$D0#$E0' '#$C8#$DA#$D7#$E8#$E8
    + #$D4#$E1#$BF#$E8' '#$D7#$A2#$CF#$B3#$E8#$D6#$DB#$B8#$E8#$B8#$DD'.'#$17#$C8
    + #$DE#$BD#$E8#$BD#$DB#$C6#$E8#$D0#$E0' '#$C8#$DA#$D7#$E8#$E8#$D4#$E1#$BF
    + #$E8'...'#$11#$C2#$E0#$D0#$E8#$D0#$DA#$CD' '#$C8#$DA#$D7#$E8#$E8#$D4#$E1
    + #$BF#$E8#$18#$C8#$DA#$D7#$E8#$E8#$D4#$E1#$BF#$E8', '#$C8#$DB#$C6#$E8#$C6
    + #$E0' Enter:'#$05#$C8#$E1#$CF#$E8':'#$16'OS/2 - '#$D7#$DB#$D7#$E8#$D0#$E8
    + #$D0#$A2' '#$C8#$DE#$BD#$E8#$BD#$E8'-'#$C8#$E8#$CF#$E5#$B5#$E8#$CF#$DA#$A2
    + ', '#$C9#$CD#$83' '#$A4#$D1#$E8#$D1#$E0#$B7#$E8#$B3#$DB#$83' '#$C9#$E5#$84
    + #$BF#$82' ('#$C8#$DE#$82#$C1#$E8#$C1' '#$C8#$DA#$C2'):'#$06#$C2#$DB#$CF
    + #$CD#$DD#$B3#$10#$D4#$D7#$E8#$C2#$DD#$B3#$E8#$B3#$84' '#$C2#$DB#$CF#$CD
    + #$DD#$B3#$0F#$A7' '#$D4#$D7#$E8#$C2#$DD' '#$C6#$DC#$B3#$E8#$B3#$DD#$B3#$06
    + #$C8#$DE#$BD#$E8#$BD#$E8#$18#$C8#$DA#$D7#$E8#$E8#$D4#$E1#$BF#$DB#$D1#$E8
    + #$D1#$DA#$C2#$E8#$C2' '#$C8#$DE#$BD#$E8#$BD#$E8'.'#$03#$CC#$C4,
    #$C2#$0D'OS/2 '#$A5#$BA#$E8#$BC#$DA' '#$B0#$D2#$08#$BF#$E8#$CF#$DA#$A6#$D4
    + #$E8#$D8#$04#$D7#$DA#$B8#$E1#$10'OS2-Zero '#$C8#$E8#$CF#$C1#$DA#$D1#$DC
    + #$0B#$CF#$DB#$C9#$E8#$CF#$E1#$D5' '#$B3#$CF#$DA#$14'LaunchPad '#$CC#$C5
    + #$E8#$CD#$E1' '#$BA#$E5#$BF#$DA#$0D#$B3#$C8#$E8#$C8#$E8#$CD#$DA#$C2' '#$BA
    + #$E5#$BF#$DA#$10#$B3#$C8#$E8#$C8#$E8#$CD#$DA#$C2' '#$BA#$E5#$BF#$DA'...'#$1E
    + #$C8#$E8#$CF#$E5#$B5#$E8#$CF#$DA#$CC' '#$B3#$DB#$A2#$D4#$DA' '#$C9#$E5#$D1
    + #$E8#$BF#$CF' '#$BA#$E5#$BF#$DA'...'#$0C#$B3#$DA#$CC' '#$CF#$C4#$E8#$C4
    + ' '#$B3#$CF#$DA#$18#$CF#$DA#$A2#$B5#$E1#$C2' '#$B3#$E5#$C1#$C2#$E1#$D8#$DC
    + ' '#$B3#$DA#$CC' '#$C6#$DA#$D8#$DC'.'#$11'Enter: '#$B3#$DD#$D1#$DE#$C8' '#$A8
    + #$B6#$BF#$DA#$11'LaunchPad '#$CA#$A2#$C4' '#$B3#$CF#$DA'3LaunchPad '#$CA
    + #$A2#$C4' '#$B3#$CF#$DA#$CD#$B8#$DA'? ('#$C8#$DD#$C0#$B8#$E8#$CD#$DA' '#$D7
    + #$DD#$CF#$DD#$D4#$DA#$C2,
    #$DC#$D1#$DA' '#$C8#$CF#$C2' '#$CD#$E1#$A7#$D1')'#$0D#$B9#$DA#$C8#$DA#$CD
    + #$B8#$DC' '#$C9#$DA#$A6#$D1':'#$07#$C8#$E8#$CF#$DB#$A2#$BD#$CF#$0E#$C8#$E8
    + #$CF#$DB#$A2#$BD#$CF' - '#$CF#$DA#$A2#$B5#$09#$C9#$DA#$A6#$D1' '#$B9#$DA
    + #$C8#$DA#$07#$B9#$DA#$C8#$DA'...%'#$BF#$E1#$D7#$E8#$B3#$BD#$E7#$C8' (PMSHELL) '#$C8
    + #$E8#$CF#$C2#$DB#$D7#$DA#$C4' '#$C4#$E1#$C2' '#$C6#$DA#$D8#$DC'.'#$1F#$CC
    + #$DD#$B4#$D4#$BD#$DA': * '#$A5#$C1#$DB' ? ('#$A8#$C4#$DA#$D8#$CF#$C1': *.CMD)'#$17
    + #$C8#$DA#$D7#$D4#$CF#$E8#$BF' ('#$CF#$DB#$B3#$DA#$CC#$DA': '#$C6#$DA#$D8
    + #$DC'):'#$17#$B3#$DD#$D1#$DE#$C8' '#$C8#$DA#$D7#$D4#$CF#$E8#$BF' '#$BA#$C2
    + #$C6' '#$B3#$E1#$D1#$DA'.'#$10#$B3#$DD#$D1#$DE#$C8' '#$C8#$DA#$D7#$D4#$CF
    + #$E8#$BF'...'#$0E#$B8#$DD#$B3#$DC#$B8#$DA' '#$C8#$DA#$D7#$D4#$CF#$E8#$BF
    + #$12#$C8#$DA#$D7#$D4#$CF#$E8#$BF', '#$CC#$B5' Enter:'#$04#$C6#$DA#$D4':'#$17
    + 'OS/2 - '#$C8#$E8#$CF#$C1,
    #$DA#$D1#$DC' '#$B3#$DD#$D1#$DE#$C8#$CA#$A2#$C4'+'#$C8#$E8#$CF#$E5#$B5#$E8
    + #$CF#$DA#$CC', '#$C9#$DA#$A6#$D1' '#$B3#$DB#$A2#$D4#$DA' '#$C9#$E5#$D1#$E8
    + #$BF#$CF' ('#$C8#$DE#$CF#$E8#$C1' '#$CC#$DA#$CF#$E8#$B5'):'#$04#$D5#$E5
    + #$C5#$DA#$0A#$D4#$D7#$E8#$C2#$DE' '#$D5#$E5#$C5#$DA#$0D#$D8#$DC' '#$D4#$D7
    + #$E8#$C2#$DE' '#$B3#$DA#$C0#$DA#$05#$B3#$DD#$D1#$DE#$C8#$12#$C8#$DA#$D7
    + #$D4#$CF#$E8#$BF#$D4#$DB#$C6#$DA' '#$B3#$DD#$D1#$DE#$C8'.'#$04'Help'#$13
    + 'OS/2-opdrachtprompt'#$08'Stations'#$09'Sjablonen'#$10'OS2-Zero-systeem'#$0A
    + 'Vernieuwen'#$17'Toevoegen aan LaunchPad'#$12'Toevoegen aan lade'#$15'Toevoegen aan lade...'#$1D
    + 'Progr',
    'amma of map toevoegen...'#$0E'Taak annuleren'#$15'Geen wachtende taken.'#$13
    + 'Enter: ontgrendelen'#$11'LaunchPad sluiten5LaunchPad sluiten? (komt terug bij de volgende start)'#$16
    + 'Af te drukken bestand:'#$07'Printer'#$12'Printer - wachtrij'#$15'Een bestand afdrukken'#$0C
    + 'Afdrukken...'#39'Het bureaublad ',
    '(PMSHELL) reageert niet.!Masker: * en ? (voorbeeld: *.CMD)'#$18'Wachtwoord (leeg: geen):$Vergrendelingswachtwoord opgeslagen.'#$1B
    + 'Vergrendelingswachtwoord...'#$12'Onjuist wachtwoord'#$16'Wachtwoord, dan Enter:'#$05
    + 'Naam:'#$1A'OS/2 - systeem vergrendeld)Programma, bestand of map (vol',
    'ledig pad):'#$06'Zoeken'#$0F'Objecten zoeken'#$16'Dit object verwijderen'#$0C
    + 'Vergrendelen'#$1F'Vergrendelen zonder wachtwoord.'#$05'Hjelp'#$0E'OS/2-ledetekst'#$09
    + 'Stasjoner'#$05'Maler'#$0F'OS2-Zero-system'#$08'Oppdater'#$14'Legg til i LaunchPad'#$12
    + 'Legg til i skuffen'#$15'Legg til i skuffen...%Legg til et program eller e',
    'n mappe...'#$0B'Avbryt jobb'#$16'Ingen ventende jobber.'#$0E'Enter: l'#$86
    + 's opp'#$0E'Lukk LaunchPad8Lukke LaunchPad? (den kommer tilbake ved neste oppstart)'#$18
    + 'Fil som skal skrives ut:'#$07'Skriver'#$15'Skriver - utskriftsk'#$9B#$0F
    + 'Skriv ut en fil'#$0B'Skriv ut...#Skrivebordet (PMSHELL) svarer ikke.'#$1F
    + 'Ma',
    'ske: * og ? (eksempel: *.CMD)'#$16'Passord (tomt: ingen):'#$18'L'#$86'sepassordet er lagret.'#$0E
    + 'L'#$86'sepassord...'#$0C'Feil passord'#$18'Passord, deretter Enter:'#$05
    + 'Navn:'#$17'OS/2 - systemet er l'#$86'st%Program, fil eller mappe (full bane):'#$03
    + 'S'#$9B'k'#$12'S'#$9B'k etter objekter'#$14'Fjern dette objektet'#$03'L'#$86
    + 's'#$11'L'#$86's ute',
    'n passord.'#$07#$D7#$DA#$D8#$DA#$CD#$E8#$CE#$14'OS/2 '#$C6#$DB#$CF#$E8
    + #$C4#$E8#$C4#$E1#$D5' '#$C5#$DA#$BF#$E9#$DB#$06#$BF#$E8#$CF#$DA#$A6#$CB
    + #$05#$C6#$CC#$DD#$C6#$DA#$0F'OS2-Zero '#$D7#$DB#$D6#$E8#$BD#$CC#$04#$D7
    + #$C2#$E1#$BA#$15'LaunchPad '#$CF#$E1' '#$CD#$E5#$BF#$E9#$C6#$E8#$C2#$DD
    + #$11#$BF#$E8#$CF#$CE#$DA#$CF#$CF#$E1' '#$CD#$E5#$BF#$E9#$C6#$E8#$C2#$DD
    + #$14#$BF#$E8#$CF#$CE#$DA#$CF#$CF#$E1' '#$CD#$E5#$BF#$E9#$C6#$E8#$C2#$DD
    + '...'#$1F#$C8#$E8#$CF#$E5#$B5#$E8#$CF#$DA#$CC' '#$CA#$DA' '#$C9#$E5#$D1
    + #$E8#$BF#$CF' '#$CD#$E5#$BF#$E9#$C6#$E8#$C2#$DD'...'#$09#$B3#$DA#$CC' '#$CA
    + #$DA#$C2#$DB#$D1#$12#$C5#$DA#$BF#$E9#$DB#$CF#$E1' '#$B3#$DA#$CC' '#$C6#$DA
    + #$D8#$DB#$A1#$EA#$13'Enter: '#$C2#$DA#$D1#$DA' '#$B4#$E5#$D1#$C6#$E8#$C2
    + #$DD#$0E'LaunchPad '#$CA#$C6#$E8#$C4'/LaunchPad '#$CA#$C6#$E8#$C4' '#$B3
    + #$CF#$DB#$CA#$E1'? (',
    #$C8#$CF#$CA#$CF#$E8#$C2#$E8#$C2#$DC' '#$A5#$CF#$CC#$E8#$CB#$CF#$E1' '#$C9
    + #$E1#$CF#$DB#$CA')'#$11#$CC#$DD#$C4#$E8#$CF#$C1' '#$C8#$DA#$A6#$A1' '#$C9
    + #$DA#$A6#$D1':'#$06#$CC#$DD#$C4#$E8#$CF#$B3#$0E#$CC#$DD#$C4#$E8#$CF#$B3
    + ' - '#$C5#$DA#$BF#$E9#$DB#$0B#$C9#$DA#$A6#$D1' '#$CC#$DD#$C4#$E8#$CF#$C1
    + #$09#$CC#$DD#$C4#$E8#$CF#$C1'...!'#$BF#$E1#$D7#$E8#$B3#$BD#$C8' (PMSHELL) '#$A8
    + #$C2#$E8#$C2#$CF' '#$C4#$E1#$A8#$C6#$DA#$D8#$DB#$A1#$EA#$19#$CC#$DA#$D7
    + #$E8#$B3': * '#$B0' ? ('#$CD#$C3#$DA': *.CMD)'#$17#$C8#$DA#$D7#$80#$DA#$CF
    + #$E8#$BF' ('#$B4#$DA#$D1#$DB': '#$C6#$DA#$D8#$DB#$A1'):'#$18#$C2#$DA#$D1
    + #$DA#$CF' '#$C8#$DA#$D7#$80#$DA#$CF#$E8#$BF' '#$D7#$A2#$CF#$B3#$E8#$D6#$DB
    + #$C2#$EA#$11#$C2#$DA#$D1#$DA#$CF' '#$C8#$DA#$D7#$80#$DA#$CF#$E8#$BF'...'#$0C
    + #$CB#$DD#$D1' '#$C8#$DA#$D7#$80#$DA#$CF#$E8#$BF#$17#$C8#$DA#$D7#$80#$DA
    + #$CF#$E8#$BF', '#$C2#$DA' '#$C8#$CF#$E1' Enter:'#$04#$C6#$DA#$CC,
    ':'#$12'OS/2 - '#$D7#$DB#$D6#$E8#$BD#$CC' '#$C2#$DA#$D1#$DA#39#$C8#$E8#$CF
    + #$E5#$B5#$E8#$CF#$DA#$CC', '#$C9#$DA#$A6#$D1' '#$CA#$DA' '#$C9#$E5#$D1#$E8
    + #$BF#$CF' ('#$C8#$DE#$CF#$E8#$C1#$E8#$C1' '#$C8#$C3'):'#$07#$B4#$E5#$BA
    + #$C6#$E8#$C2#$DD#$0D#$CA#$D7#$E8#$C2#$DD' '#$B4#$E5#$BA#$C6#$E8#$C2#$DD
    + #$11#$AC#$D8#$DB' '#$CA#$D7#$E8#$C2#$DD' '#$D8#$BD#$DA#$C6#$E8#$C2#$DD#$04
    + #$C2#$DA#$D1#$DA#$13#$C8#$DA#$D7#$80#$DA#$CF#$E8#$BF' '#$CA#$DB#$C6#$DA
    + ' '#$C2#$DA#$D1#$DA#$EA#$03#$C6#$C6#$EB#$11#$BA#$B6#$EB#$B0#$C9#$B6' '#$C7
    + #$EE#$B2#$EB#$E4' OS/2'#$07#$CB#$F0#$FB#$F8#$B0#$C9#$C7#$05#$FD#$C1#$EE
    + #$B2#$CE#$0D#$EA#$B2#$D6#$EE' OS2-Zero'#$09#$EC#$FB#$C9#$E4' '#$F1#$CB#$B2
    + #$B9#$17#$EC#$FB#$C9#$E4' '#$E7#$EB#$B2#$D0' '#$EC#$FB#$EB' LaunchPad'#$12
    + #$EC#$FB#$C9#$E4' '#$E7#$EB#$B2#$D0' '#$EC#$FB#$EB' '#$CB#$B0#$C9#$C6#$15
    + '...'#$EC#$FB#$C9#$E4' '#$E7#$EB#$B2#$D0' '#$EC#$FB#$EB' '#$CB#$B0#$C9#$C6
    + #$1D'...',
    #$EC#$FB#$C9#$E4' '#$E7#$EB#$B2#$D0' '#$C9#$C7#$E8#$F0#$E0' '#$B2#$FB' '#$EA
    + #$B0#$C9#$E6#$F0#$C9#$B6#$0E#$EC#$FB#$C9#$E4' '#$C4#$F0#$CE#$EE#$EB' '#$EA
    + #$B2#$E4#$17'.'#$EC#$FB#$F3#$EE' '#$EA#$B2#$E4' '#$FA#$F8#$F0#$E4' '#$EC
    + #$FB#$EB' '#$C9#$B2#$D5#$E2#$0D#$EC#$FB#$E8#$F0#$F4#$E4' :Enter'#$12#$EC
    + #$FB#$C9#$E4' '#$C6#$EE#$B4' LaunchPad.('#$B2#$E6' '#$FD#$F8#$AF' '#$CD
    + #$B6#$B0#$F0' '#$C9#$B6' '#$CB#$B2#$DD#$AF' '#$FD#$E9#$E6#$B0') '#$AE#$EC
    + #$FB#$C9#$E4' '#$C6#$EE#$B4' LaunchPad'#$0F':'#$E7#$F8#$B2#$E0' '#$FA#$E4
    + ' '#$FD#$EE#$B6#$B2#$F4#$C1#$05#$C9#$BB#$EE#$C9#$B6#$0C#$C9#$B2#$D5#$E2
    + ' - '#$C9#$BB#$EE#$C9#$B6#$0B#$EC#$FB#$B6#$B2#$F4#$C1' '#$E7#$F8#$B2#$E0
    + #$09'...'#$EC#$FB#$B6#$B2#$F4#$C1'$.'#$B2#$F2#$C9' '#$FD#$C6' '#$EC#$FB
    + #$F3#$EE' '#$B3#$B0#$F0#$BF' (PMSHELL) '#$B5#$B2#$BB' '#$E3#$CE#$FB#$C7
    + #$1B'(CMD.* :'#$E7#$B2#$BD#$EB') ',
    '? '#$C9#$F0#$B0' * :'#$E3#$CE#$B2#$EB#$1A':('#$EC#$FB#$F3#$EE' '#$FA#$F8
    + #$F0#$E4' :'#$FA#$E8#$B2#$C5') '#$C7#$C9#$F0' '#$CD#$B2#$B6#$1B'.'#$B2#$FB
    + #$E6#$F0#$F2' '#$D6#$F0#$E0#$C3#$EB' '#$C7#$C9#$F0' '#$CD#$B2#$B6' '#$B2
    + #$E4' '#$E7#$E0#$E2#$11'...'#$C7#$C9#$F0' '#$CD#$B2#$B6' '#$B2#$E4' '#$E7
    + #$E0#$E2#$0B#$C7#$C9#$F0' '#$CD#$B2#$B6' '#$D5#$E9#$DD#$13':Enter '#$C9
    + #$F4#$B6' '#$AB#$C7#$C9#$F0' '#$CD#$B2#$B6#$04':'#$EA#$B2#$EE#$10#$E7#$E0
    + #$E2#$EB' '#$EA#$B2#$D6#$EE' - OS/2$:('#$F1#$B9#$CE#$B0#$C9' '#$E7#$EB#$E4
    + #$EB') '#$C9#$C7#$E8#$F0#$E0' '#$B2#$FB' '#$E7#$F8#$B2#$E0' '#$AB#$EA#$B0
    + #$C9#$E6#$F0#$C9#$B6#$04#$CF#$B2#$E9#$B9#$0E#$EC#$FB#$C9#$E4' '#$CF#$B2
    + #$E9#$B9' '#$B2#$FB#$D0#$B0#$0C#$EC#$FB#$F8#$B2#$BB#$F2' '#$FD#$D0' '#$F1
    + #$FB#$03#$E7#$E0#$E2#$14'.'#$E7#$E0#$E2' '#$C9#$FB#$DE#$B4' '#$FD#$E4' '#$C7
    + #$C9#$F0' '#$CD#$B2#$B6#$03#$CC#$C4#$C4#$12'OS/2 '#$B3#$CC#$DA#$A2#$BF' '#$C8
    + #$E8#$CF,
    #$E5#$A2#$C8#$BD#$07#$BF#$CF#$DA#$A7#$D4#$DA#$A2#$05#$C6#$CC#$DE#$C6#$E1
    + #$0E'OS2-Zero '#$D7#$DB#$D7#$BD#$CC#$09#$C2#$DA#$BA#$E9#$DA' '#$B3#$CF#$E5
    + #$13'LaunchPad '#$D4#$DB#$81#$B8' '#$BA#$E5#$82#$E5#$0F#$C4#$CF#$DA#$BA
    + #$E9' '#$D4#$DB#$81#$B8' '#$BA#$E5#$82#$E5#$12#$C4#$CF#$DA#$BA#$E9' '#$D4
    + #$DB#$81#$B8' '#$BA#$E5#$82#$E5'...'#$1A#$C8#$E8#$CF#$E5#$B5#$CF#$DA#$CC
    + ' '#$BA#$DA#$A2' '#$C9#$E5#$D1#$BF#$CF' '#$BA#$E5#$82#$E5'...'#$0B#$B3#$80
    + #$CC' '#$CF#$81#$C4' '#$B3#$CF#$E5#$17#$B3#$C2#$DA#$CF' '#$D4#$DB#$81#$B8
    + ' '#$B3#$E5#$A7' '#$B3#$80#$CC' '#$C6#$D8#$DC#$A2#$EA#$12'Enter: '#$C2#$DA
    + #$D1#$DA' '#$B4#$E5#$D1#$E8#$D8#$E5#$11'LaunchPad '#$CA#$80#$C4' '#$B3#$CF
    + #$E5'7LaunchPad '#$CA#$80#$C4' '#$B3#$CF#$C6#$DA' '#$D8#$E2'? ('#$A4#$B5
    + #$D1#$DC' '#$D4#$DA#$CF' '#$B8#$DA#$D1#$DE' '#$D8#$E5#$C1' '#$C2#$E1' '#$CC
    + #$DD#$82' '#$A5#$D4#$E1#$B5#$DA')',
    #$0F#$B9#$DA#$C8#$C1' '#$D4#$DA#$D1#$DC' '#$C9#$DA#$A7#$D1':'#$07#$C8#$E8
    + #$CF#$DB#$80#$BD#$CF#$0E#$C8#$E8#$CF#$DB#$80#$BD#$CF' - '#$B3#$C2#$DA#$CF
    + #$09#$C9#$DA#$A7#$D1' '#$B9#$DA#$C8#$E5#$07#$B9#$DA#$C8#$E5'...$'#$BF#$E2
    + #$D7#$B3#$BD#$DA#$C8' (PMSHELL) '#$BA#$D4#$DA#$CA' '#$C6#$D8#$DC#$A2' '#$C4
    + #$E1' '#$CF#$DB#$D8#$DA#$EA#$1D#$CC#$DA#$D7#$B3': * '#$A4#$C2#$E1' ? ('#$A8
    + #$C4#$DA#$D8#$CF#$C6': *.CMD)'#$18#$C8#$DA#$D7#$D4#$CF#$BF' ('#$B4#$DA#$D1
    + #$DC': '#$B3#$E5#$A7' '#$C6#$D8#$DC#$A2'):'#$1A#$C2#$DA#$D1#$E1' '#$C4#$DA
    + ' '#$C8#$DA#$D7#$D4#$CF#$BF' '#$D7#$DA#$A2#$CB#$DB#$A5' '#$B5#$DB#$A5#$EA
    + #$11#$C2#$DA#$D1#$E1' '#$C4#$DA' '#$C8#$DA#$D7#$D4#$CF#$BF'...'#$0A#$B5
    + #$D1#$C2' '#$C8#$DA#$D7#$D4#$CF#$BF#$12#$C8#$DA#$D7#$D4#$CF#$BF', '#$C9
    + #$DB#$CF' Enter:'#$04#$C6#$DA#$A2':'#$14'OS/2 - '#$D7#$DB#$D7#$BD#$CC' '#$C2
    + #$DA#$D1#$DA#$CA#$80#$C4'%'#$C8#$E8#$CF,
    #$E5#$B5#$CF#$DA#$CC', '#$C9#$DA#$A7#$D1' '#$BA#$DA#$A2' '#$C9#$E5#$D1#$BF
    + #$CF' ('#$C8#$DE#$CF#$DA' '#$CF#$D7#$C2#$DA'):'#$04#$B4#$E5#$BA#$E5#$0B
    + #$D4#$D7#$C2#$DE#$A5#$A2' '#$B4#$E5#$BA#$E5#$0C#$A6#$D8' '#$D4#$D7#$C2#$DE
    + ' '#$D8#$BD#$DA#$B0#$04#$C2#$DA#$D1#$DA#$12#$C8#$DA#$D7#$D4#$CF#$BF' '#$CA
    + #$DB#$C6#$DA#$A2' '#$C2#$DA#$D1#$DA#$EA#$05'Pomoc'#$13'Wiersz polece'#$E4
    + ' OS/2'#$06'Nap'#$A9'dy'#$08'Szablony'#$0F'System OS2-Zero'#$07'Od'#$98
    + 'wie'#$BE#$13'Dodaj do LaunchPada'#$11'Dodaj do szuflady'#$14'Dodaj do szuflady...'#$1B
    + 'Dodaj program lub folder...'#$0E'Anuluj zadan',
    'ie'#$15'Brak zada'#$E4' w kolejce.'#$0F'Enter: odblokuj'#$11'Zamknij LaunchPad6Zamkn'#$A5
    + #$86' LaunchPad? (wr'#$A2'ci przy nast'#$A9'pnym uruchomieniu)'#$15'Plik do wydrukowania:'#$08
    + 'Drukarka'#$12'Drukarka - kolejka'#$0B'Drukuj plik'#$09'Drukuj...'#$1F'Pulpit (PMSHELL) nie odpowiada.'#$1E
    + 'Maska: * i ? (przyk'#$88'ad: *.CMD)'#$14'Has'#$88'o',
    ' (puste: brak):'#$17'Has'#$88'o blokady zapisane.'#$10'Has'#$88'o blokady...'#$13
    + 'Nieprawid'#$88'owe has'#$88'o'#$15'Has'#$88'o, a potem Enter:'#$06'Nazwa:'#$19
    + 'OS/2 - system zablokowany)Program, plik lub folder (pe'#$88'na '#$98'cie'#$BE
    + 'ka):'#$06'Szukaj'#$0F'Szukaj obiekt'#$A2'w'#$0F'Usu'#$E4' ten obiekt'#$07
    + 'Blokada'#$12'Blokada bez has'#$88'a.'#$08'Pomocn'#$A1'k'#$15'Pr'#$A1'ka',
    'zov'#$EC' riadok OS/2'#$08'Jednotky'#$07#$E6'abl'#$A2'ny'#$0F'Syst'#$82
    + 'm OS2-Zero'#$07'Obnovi'#$9C#$14'Prida'#$9C' do LaunchPadu'#$11'Prida'#$9C
    + ' do z'#$A0'suvky'#$14'Prida'#$9C' do z'#$A0'suvky...!Prida'#$9C' program alebo prie'#$9F
    + 'inok...'#$0C'Zru'#$E7'i'#$9C' '#$A3'lohu'#$14#$A6'iadne '#$A3'lohy v rade.'#$0F
    + 'Enter: odomkn'#$A3#$9C#$12'Zatvori'#$9C' LaunchPad2Zatvori'#$9C' LaunchPad? (vr'#$A0
    + 'ti sa pri',
    ' '#$D4'al'#$E7'om spusten'#$A1')'#$0E'S'#$A3'bor na tla'#$9F':'#$09'Tla'#$9F
    + 'iare'#$E5#$0F'Tla'#$9F'iare'#$E5' - rad'#$0B'Tla'#$9F' s'#$A3'boru'#$09
    + 'Tla'#$9F'i'#$9C'...'#$1C'Plocha (PMSHELL) neodpoved'#$A0'.'#$1D'Maska: * a ? (pr'#$A1
    + 'klad: *.CMD)'#$18'Heslo (pr'#$A0'zdne: '#$A7'iadne):'#$14'Heslo z'#$A0
    + 'mku ulo'#$A7'en'#$82'.'#$0E'Heslo z'#$A0'mku...'#$0F'Nespr'#$A0'vne heslo'#$13
    + 'Heslo, potom Enter:'#$06'N'#$A0'zov:'#$16'OS/2 - sys',
    't'#$82'm zamknut'#$EC'-Program, s'#$A3'bor alebo prie'#$9F'inok ('#$A3
    + 'pln'#$A0' cesta):'#$06'H'#$96'ada'#$9C#$0E'H'#$96'ada'#$9C' objekty'#$14
    + 'Odobra'#$9C' tento objekt'#$05'Z'#$A0'mok'#$10'Z'#$A0'mok bez hesla.'#$05
    + 'Pomo'#$9F#$13'Ukazna vrstica OS/2'#$06'Pogoni'#$08'Predloge'#$0F'Sistem OS2-Zero'#$06
    + 'Osve'#$A7'i'#$11'Dodaj v LaunchPad'#$0E'Dodaj v predal'#$11'Dodaj v predal...'#$19
    + 'Dodaj program',
    ' ali mapo...'#$0E'Prekli'#$9F'i posel'#$1A'Ni poslov v '#$9F'akalni vrsti.'#$0E
    + 'Enter: odkleni'#$0F'Zapri LaunchPad1Zapreti LaunchPad? (vrne se ob naslednjem zagonu)'#$15
    + 'Datoteka za tiskanje:'#$09'Tiskalnik'#$19'Tiskalnik - '#$9F'akalna vrsta'#$10
    + 'Natisni datoteko'#$0A'Natisni...'#$1F'Namizje (PMSHELL) se ne odziva.'#$1D,
    'Maska: * in ? (primer: *.CMD)'#$15'Geslo (prazno: brez):'#$1E'Geslo za zaklepanje shranjeno.'#$16
    + 'Geslo za zaklepanje...'#$0D'Napa'#$9F'no geslo'#$12'Geslo, nato Enter:'#$04
    + 'Ime:'#$17'OS/2 - sistem zaklenjen'#39'Program, datoteka ali mapa (polna pot):'#$04
    + 'I'#$E7#$9F'i'#$0D'I'#$E7#$9F'i predmete'#$13'Odstrani ta predmet'#$0A'Zaklepa',
    'nje'#$16'Zaklepanje brez gesla.'#$04#$A8#$C2#$D4#$DB#$0F'OS/2 '#$B3#$BD
    + #$E8#$BD#$D2#$E2' '#$D4#$CF#$DB#$0B#$A6#$CD#$B3#$E8#$B3#$B3#$B7#$E8#$B3
    + #$D2#$E8#$0F#$D4#$DA#$CF#$E8#$C8#$E8#$C8#$DD#$CF#$DD#$B3#$E8#$B3#$D2#$E8
    + #$0E'OS2-Zero '#$B3#$C1#$DB#$C7#$DB#$08#$C8#$DD#$C2#$DD#$C8#$E8#$C8#$DB
    + #$12'LaunchPad '#$A6#$D1#$E8' '#$B8#$E1#$CF#$E8#$11#$A6#$D3#$DD#$C8#$E8
    + #$C8#$D0#$E2#$CD#$DB#$D1#$E8' '#$B8#$E1#$CF#$E8#$14#$A6#$D3#$DD#$C8#$E8
    + #$C8#$D0#$E2#$CD#$DB#$D1#$E8' '#$B8#$E1#$CF#$E8'...'#$1D#$C6#$DB#$CF#$D1
    + #$E8' '#$A4#$D1#$E8#$D1#$C2#$DD' '#$B3#$E5#$C8#$E8#$C8#$DD#$D0#$E2' '#$B8
    + #$E1#$CF#$E8'...'#$0F#$C8#$C1#$DB#$CD#$E2' '#$CF#$C2#$E8#$C2#$DD#$B8#$E0
    + #$CD#$E8#$14#$D4#$CF#$DB#$B8#$E2#$CD#$DB#$D1#$E8' '#$C8#$C1#$DB' '#$A6#$D1
    + #$E8#$D1#$E2'.'#$0A'Enter: '#$C2#$DB#$D0#$10'LaunchPad '#$AD' '#$CC#$DE
    + #$BD#$DD'3L',
    'aunchPad '#$AD' '#$CC#$DE#$BD#$D4#$DA'? ('#$A4#$BD#$DD#$C2#$E8#$C2' '#$C2
    + #$E4#$BD#$B3#$E8#$B3#$C2#$E8#$C2#$DB#$D1#$E8' '#$C2#$DB#$CF#$DD#$CC#$E8
    + #$C8#$DD#$CC#$E8')'#$16#$A4#$B8#$E8#$B8#$DB#$BD' '#$D4#$E1#$C1#$E8#$BD#$DB
    + #$CD' '#$B3#$E5#$C8#$E8#$C8#$DD':'#$0B#$A4#$B8#$E8#$B8#$DD#$C8#$E8#$C8#$E4
    + #$D0#$DB#$13#$A4#$B8#$E8#$B8#$DD#$C8#$E8#$C8#$E4#$D0#$DB' - '#$D4#$CF#$DB
    + #$B8#$E2#$0E#$B3#$E5#$C8#$E8#$C8#$E2' '#$A4#$B8#$E8#$B8#$DB#$BD#$DD#$0A
    + #$A4#$B8#$E8#$B8#$DB#$BD#$DD'...%'#$CC#$E1#$B8#$E2#$C2#$E8#$C2#$D2#$CC#$E8
    + ' (PMSHELL) '#$C8#$C2#$DB#$D1#$D2#$DB#$B3#$E8#$B3#$D4#$DB#$D1#$E8#$D1#$E2
    + '.$'#$D4#$BD#$DB#$B3#$BD#$E8#$BD#$DB': * '#$CC#$D0#$E8#$D0#$DD#$CC#$E8' ? ('#$AB
    + '.'#$B3#$DA'.: *.CMD)'#$19#$B3#$BD#$D4#$DD#$B8#$E8#$B8#$E4#$D1#$E8' ('#$B3
    + #$DA#$D1#$DB': '#$A6#$D1#$E8#$D1#$E2'):$'#$C8#$DE#$BD#$E8#$BD#$DD#$B3#$E8
    + ' '#$B3#$BD#$D4#$DD#$B8#$E8#$B8#$E4#$D1#$E8' '#$B8,
    #$E1#$CC#$DB#$B3#$E8#$B3#$C8#$E8#$C8#$BD#$E8#$BD#$C2#$DD'.'#$16#$C8#$DE
    + #$BD#$E8#$BD#$DD#$B3#$E8' '#$B3#$BD#$D4#$DD#$B8#$E8#$B8#$E4#$D1#$E8'...'#$10
    + #$C2#$D4#$D0#$DA#$C7' '#$B3#$BD#$D4#$DD#$B8#$E8#$B8#$E4#$D1#$E8#$18#$B3
    + #$BD#$D4#$DD#$B8#$E8#$B8#$E4#$D1#$E8', '#$C8#$DB#$D0#$B3#$DD' Enter:'#$06
    + #$C8#$E0#$CD#$CF#$E8':'#$1A'OS/2 - '#$B3#$C1#$DB#$C7#$DB' '#$C8#$DE#$BD
    + #$E8#$BD#$C8#$E8#$C8#$BD#$E8#$BD#$C2#$DD','#$C6#$DB#$CF#$D1#$E8', '#$B3
    + #$E5#$C8#$E8#$C8#$DD' '#$A4#$D1#$E8#$D1#$C2#$DD' '#$B3#$E5#$C8#$E8#$C8#$DD
    + #$D0#$E2' ('#$CC#$DD#$D3#$DD#$C8#$E8' '#$C8#$DA#$C2#$E2'):'#$04#$C2#$E1
    + #$BD#$DD#$10#$C8#$E4#$CF#$DD#$D2#$E8#$B3#$D2#$E2#$C2#$E8' '#$C2#$E1#$BD
    + #$DD#$14#$A6#$C6#$E8#$C2#$C8#$E8' '#$C8#$E4#$CF#$DD#$D2#$E2' '#$A4#$B3#$D0
    + #$E8#$D0#$DD#$06#$C8#$DE#$BD#$E8#$BD#$DD#$19#$B3#$BD#$D4#$DD#$B8#$E8#$B8
    + #$E4#$D1#$E8' '#$A6#$D1#$E8#$D1#$DA#$C2' '#$C8#$DE#$BD#$E8#$BD#$DD'.'#$08
    + 'N'#$A0'pov'#$D8'da'#$14'P'#$FD#$A1'kazov'#$EC,
    ' '#$FD#$A0'dek OS/2'#$08'Jednotky'#$07#$E6'ablony'#$0F'Syst'#$82'm OS2-Zero'#$0C
    + 'Aktualizovat'#$14'P'#$FD'idat do LaunchPadu'#$11'P'#$FD'idat do z'#$A0
    + 'suvky'#$14'P'#$FD'idat do z'#$A0'suvky...'#$1D'P'#$FD'idat program nebo slo'#$A7
    + 'ku...'#$0C'Zru'#$E7'it '#$A3'lohu'#$16#$A6#$A0'dn'#$82' '#$A3'lohy ve front'#$D8
    + '.'#$10'Enter: odemknout'#$10'Zav'#$FD#$A1't LaunchPad1Zav'#$FD#$A1't LaunchPad? (vr'#$A0
    + 't'#$A1' se p'#$FD'i p'#$FD#$A1#$E7,
    't'#$A1'm spu'#$E7't'#$D8'n'#$A1')'#$0F'Soubor k tisku:'#$08'Tisk'#$A0'rna'#$11
    + 'Tisk'#$A0'rna - fronta'#$0C'Tisk souboru'#$07'Tisk...'#$1C'Plocha (PMSHELL) neodpov'#$A1
    + 'd'#$A0'.'#$1D'Maska: * a ? (p'#$FD#$A1'klad: *.CMD)'#$17'Heslo (pr'#$A0
    + 'zdn'#$82': '#$A7#$A0'dn'#$82'):'#$14'Heslo z'#$A0'mku ulo'#$A7'eno.'#$0E
    + 'Heslo z'#$A0'mku...'#$0F'Nespr'#$A0'vn'#$82' heslo'#$13'Heslo, potom Enter:'#$06
    + 'N'#$A0'zev:'#$14'OS/2 - syst'#$82'm ',
    'zam'#$9F'en*Program, soubor nebo slo'#$A7'ka ('#$A3'pln'#$A0' cesta):'#$06
    + 'Hledat'#$0E'Hledat objekty'#$14'Odebrat tento objekt'#$05'Z'#$A0'mek'#$10
    + 'Z'#$A0'mek bez hesla.'#$05#$D7#$D8#$DA#$CD#$A2#$10'OS/2 '#$A5#$C4#$E1#$D5
    + ' '#$C8#$A2#$B3#$E8#$C2#$DB#$09#$BF#$E8#$CF#$E2#$D4#$E8#$E8#$D1#$DD#$05
    + #$CC#$DE#$D7#$D1#$DD#$10'OS2-Zero '#$D4#$E8#$CD#$D4#$D7#$E8#$C3#$08#$CF
    + #$DB#$C9#$E8#$CF#$E0#$D6#$E8#$14'LaunchPad '#$B3#$DD' '#$BA#$E5#$BF#$DB
    + #$A2#$B8#$DD#$10#$D7#$E4#$CF#$DD#$B5#$DD#$B3#$DD' '#$BA#$E5#$BF#$DB#$A2
    + #$B8#$DD#$13#$D7#$E4#$CF#$DD#$B5#$DD#$B3#$DD' '#$BA#$E5#$BF#$DB#$A2#$B8
    + #$DD'..."'#$C8#$E8#$CF#$E5#$B5#$E8#$CF#$DA#$CC#$E8' '#$D1#$E1#$C4#$DA,
    ' '#$C9#$E5#$D1#$E8#$BF#$CF#$E8' '#$BA#$E5#$BF#$DB#$A2#$B8#$DD'...'#$09
    + #$C8#$C6#$DB' '#$CF#$C4#$E8#$C4#$DD#$12#$D4#$CF#$DD#$D7#$D1#$E5' '#$C8#$C6
    + #$DD#$D1#$DD' '#$D1#$E1#$D4#$DD'.'#$10'Enter: '#$C2#$DA#$D2#$A2' '#$C2#$DC
    + #$CD#$DB#$12'LaunchPad '#$CC#$DE#$D7#$DB#$D4#$E1#$CD#$DB'9LaunchPad '#$CC
    + #$DE#$D7#$DB#$D4#$E1#$CD#$DA#$D1#$DA'? ('#$C2#$C4#$DD#$C8#$CF#$DB' '#$C8
    + #$E8#$CF#$DA#$CF#$A2#$CB#$A2#$D1#$E5' '#$C2#$DB#$CF#$DB#$B5#$DB' '#$D4#$D7
    + #$E8#$C2#$DD#$A2#$C4#$DB')'#$13#$CC#$DD#$C4#$E8#$CF#$DB#$A2#$B8#$D4#$D1
    + #$D7#$DB#$C6' '#$C9#$E2#$D1#$E8':'#$08#$C8#$E8#$CF#$DB#$A2#$BD#$CF#$E8#$0F
    + #$C8#$E8#$CF#$DB#$A2#$BD#$CF#$E8' - '#$D4#$CF#$DD#$D7#$0E#$C9#$E2#$D1#$E8
    + ' '#$CC#$DD#$C4#$E8#$CF#$DB#$A2#$B8#$DD#$0C#$CC#$DD#$C4#$E8#$CF#$DB#$A2
    + #$B8#$DD'...&'#$BF#$E0#$D7#$E8#$B3#$E8#$E8#$BD#$DA#$C8#$E8' (PMSHELL) '#$D7
    + #$E8#$C8#$A2#$C4#$DB#$A2#$B8#$BF#$A2' '#$D1#$E1#$C4#$DD'.',
    #$1E#$CC#$DD#$D7#$DD#$B5#$DD': * '#$CC#$CF#$DB#$CD#$DD' ? ('#$A8#$C4#$DA
    + ': *.CMD)'#$16#$D7#$A2#$B3#$E1#$C2#$C8#$C4#$A2' ('#$B4#$DA#$D2#$DC': '#$D1
    + #$E1#$C4#$DD'):'#$1C#$C2#$DA#$D2#$A2' '#$D7#$A2#$B3#$E1#$C2#$C8#$C4#$A2
    + ' '#$CB#$C4#$E8#$CF#$C8#$CF#$B8#$CA#$BF#$DB#$A2#$C4#$DB'.'#$10#$C2#$DA#$D2
    + #$A2' '#$D7#$A2#$B3#$E1#$C2#$C8#$C4#$A2'...'#$0E#$C2#$C8#$E8#$C8#$DD' '#$D7
    + #$A2#$B3#$E1#$C2#$C8#$C4#$A2#$17#$D7#$A2#$B3#$E1#$C2#$C8#$C4#$A2', '#$C2
    + #$CF#$E8#$D4#$DA#$C2' Enter:'#$05#$C8#$E1#$CF#$DD':'#$15'OS/2 - '#$D4#$E8
    + #$CD#$D4#$D7#$E8#$C3#$B3#$DD' '#$C2#$DA#$D2#$A2'.'#$C8#$E8#$CF#$E5#$B5#$E8
    + #$CF#$DA#$CC#$E8', '#$C9#$E2#$D1#$E8' '#$D1#$E1#$C4#$DA' '#$C9#$E5#$D1#$E8
    + #$BF#$CF#$E8' ('#$C8#$DE#$CF#$E8#$C2#$DB' '#$CC#$DA#$CF#$E8#$B5#$A2'):'#$06
    + #$D4#$E0#$C2#$DD#$B3#$DD#$10#$D4#$D7#$E8#$C2#$DD#$D4#$DD#$D1#$DD' '#$D4
    + #$E0#$C2#$DD#$B3#$DD#$12#$A7' '#$D4#$D7#$E8#$C2#$DD#$D4#$DD' '#$C2#$DC#$D7
    + #$DB#$D4,
    #$E1#$CD#$DB#$04#$C2#$DA#$D2#$A2#$13#$D7#$A2#$B3#$E1#$C2#$C8#$C4#$A2' '#$D1
    + #$E1#$C6#$DB' '#$C2#$DA#$D2#$A2'.'#$07#$C7#$D4#$B8#$D5#$E3#$AA#$E9#$11#$BE
    + #$C3#$CD#$C1#$B5#$EC#$A4#$D3#$CA#$D1#$E8#$A7' OS/2'#$05#$E4#$B4#$C3#$BF
    + #$EC#$06#$E1#$C1#$E8#$E1#$BA#$BA#$0D#$C3#$D0#$BA#$BA' OS2-Zero'#$06#$C3
    + #$D5#$E0#$BF#$C3#$AA#$13#$E0#$BE#$D4#$E8#$C1#$C5#$A7#$E3#$B9' LaunchPad'#$10
    + #$E0#$BE#$D4#$E8#$C1#$C5#$A7#$E3#$B9#$C5#$D4#$E9#$B9#$AA#$D1#$A1#$13#$E0
    + #$BE#$D4#$E8#$C1#$C5#$A7#$E3#$B9#$C5#$D4#$E9#$B9#$AA#$D1#$A1'...'#$1B#$E0
    + #$BE#$D4#$E8#$C1#$E2#$BB#$C3#$E1#$A1#$C3#$C1#$CB#$C3#$D7#$CD#$E2#$BF#$C5
    + #$E0#$B4#$CD#$C3#$EC'...'#$09#$C2#$A1#$E0#$C5#$D4#$A1#$A7#$D2#$B9#$0D#$E4
    + #$C1#$E8#$C1#$D5#$A7#$D2#$B9#$E3#$B9#$A4#$D4#$C7#$0E'Enter: '#$BB#$C5#$B4
    + #$C5#$E7#$CD#$A1#$0D#$BB#$D4#$B4' LaunchPad4'#$BB#$D4#$B4' LaunchPad '#$CB
    + #$C3#$D7#$CD#$E4#$C1#$E8'? ('#$A8#$D0#$A1,
    #$C5#$D1#$BA#$C1#$D2#$E0#$C1#$D7#$E8#$CD#$E0#$C3#$D4#$E8#$C1#$A4#$C3#$D1
    + #$E9#$A7#$CB#$B9#$E9#$D2')'#$0F#$E1#$BF#$E9#$C1#$B7#$D5#$E8#$A8#$D0#$BE
    + #$D4#$C1#$BE#$EC':'#$0C#$E0#$A4#$C3#$D7#$E8#$CD#$A7#$BE#$D4#$C1#$BE#$EC
    + #$12#$E0#$A4#$C3#$D7#$E8#$CD#$A7#$BE#$D4#$C1#$BE#$EC' - '#$A4#$D4#$C7#$09
    + #$BE#$D4#$C1#$BE#$EC#$E1#$BF#$E9#$C1#$08#$BE#$D4#$C1#$BE#$EC'...'#$1E#$E0
    + #$B4#$CA#$A1#$EC#$B7#$E7#$CD#$BB' (PMSHELL) '#$E4#$C1#$E8#$B5#$CD#$BA#$CA
    + #$B9#$CD#$A7'!'#$C3#$D9#$BB#$E1#$BA#$BA': * '#$E1#$C5#$D0' ? ('#$B5#$D1
    + #$C7#$CD#$C2#$E8#$D2#$A7': *.CMD)'#$17#$C3#$CB#$D1#$CA#$BC#$E8#$D2#$B9' ('#$C7
    + #$E8#$D2#$A7': '#$E4#$C1#$E8#$C1#$D5'):'#$16#$BA#$D1#$B9#$B7#$D6#$A1#$C3
    + #$CB#$D1#$CA#$BC#$E8#$D2#$B9#$C5#$E7#$CD#$A1#$E1#$C5#$E9#$C7#$0F#$C3#$CB
    + #$D1#$CA#$BC#$E8#$D2#$B9#$C5#$E7#$CD#$A1'...'#$12#$C3#$CB#$D1#$CA#$BC#$E8
    + #$D2#$B9#$E4#$C1#$E8#$B6#$D9#$A1#$B5#$E9#$CD#$A7#$16#$C3#$CB#$D1#$CA#$BC
    + #$E8#$D2#$B9' '#$E1#$C5#$E9#$C7#$A1,
    #$B4' Enter:'#$05#$AA#$D7#$E8#$CD':'#$12'OS/2 - '#$C3#$D0#$BA#$BA#$B6#$D9
    + #$A1#$C5#$E7#$CD#$A1'('#$E2#$BB#$C3#$E1#$A1#$C3#$C1' '#$E1#$BF#$E9#$C1' '#$CB
    + #$C3#$D7#$CD#$E2#$BF#$C5#$E0#$B4#$CD#$C3#$EC' ('#$E0#$CA#$E9#$B9#$B7#$D2
    + #$A7#$E0#$B5#$E7#$C1'):'#$05#$A4#$E9#$B9#$CB#$D2#$0A#$A4#$E9#$B9#$CB#$D2
    + #$C7#$D1#$B5#$B6#$D8#$0E#$E0#$CD#$D2#$C7#$D1#$B5#$B6#$D8#$B9#$D5#$E9#$CD
    + #$CD#$A1#$04#$C5#$E7#$CD#$A1#$14#$C5#$E7#$CD#$A1#$E2#$B4#$C2#$E4#$C1#$E8
    + #$C1#$D5#$C3#$CB#$D1#$CA#$BC#$E8#$D2#$B9#$06'Yard'#$8D'm'#$11'OS/2 komut istemi'#$09
    + 'S'#$81'r'#$81'c'#$81'ler'#$09#$9E'ablonlar'#$10'OS2-Zero Sistemi'#$06'Yenile'#$10
    + 'LaunchPad'#39'e ekle'#$0E#$80'ekmeceye ekle'#$11#$80'ekmeceye ekle...'#$1B
    + 'Pr',
    'ogram veya klas'#$94'r ekle...'#$0C#$98#$9F'i iptal et'#$10'Kuyrukta i'#$9F
    + ' yok.'#$10'Enter: kilidi a'#$87#$11'LaunchPad'#39'i kapat8LaunchPad kapat'#$8D
    + 'ls'#$8D'n m'#$8D'? (sonraki ba'#$9F'latmada geri gelir)'#$13'Yazd'#$8D
    + 'r'#$8D'lacak dosya:'#$06'Yaz'#$8D'c'#$8D#$0F'Yaz'#$8D'c'#$8D' - kuyruk'#$0C
    + 'Dosya yazd'#$8D'r'#$09'Yazd'#$8D'r..."Masa'#$81'st'#$81' (PMSHELL) yan'#$8D
    + 't vermiyor.'#$1C'Maske',
    ': * ve ? ('#$94'rnek: *.CMD)'#$12'Parola (bo'#$9F': yok):'#$1A'Kilit parolas'#$8D
    + ' kaydedildi.'#$11'Kilit parolas'#$8D'...'#$0D'Yanl'#$8D#$9F' parola'#$14
    + 'Parola, sonra Enter:'#$03'Ad:'#$15'OS/2 - sistem kilitli%Program, dosya veya klas'#$94
    + 'r (tam yol):'#$03'Ara'#$09'Nesne ara'#$11'Bu nesneyi kald'#$8D'r'#$05'Kilit'#$10
    + 'Parolas'#$8D'z kilit.'#$07#$84#$AE#$A2#$F7#$A4#$AA#$A0#$14#$8A#$AE#$AC
    + #$A0,
    #$AD#$A4#$AD#$A8#$A9' '#$E0#$EF#$A4#$AE#$AA' OS/2'#$05#$84#$A8#$E1#$AA#$A8
    + #$07#$98#$A0#$A1#$AB#$AE#$AD#$A8#$10#$91#$A8#$E1#$E2#$A5#$AC#$A0' OS2-Zero'#$07
    + #$8E#$AD#$AE#$A2#$A8#$E2#$A8#$13#$84#$AE#$A4#$A0#$E2#$A8' '#$A4#$AE' LaunchPad'#$11
    + #$84#$AE#$A4#$A0#$E2#$A8' '#$A4#$AE' '#$E8#$E3#$E5#$AB#$EF#$A4#$A8#$14#$84
    + #$AE#$A4#$A0#$E2#$A8' '#$A4#$AE' '#$E8#$E3#$E5#$AB#$EF#$A4#$A8'...'#$1A
    + #$84#$AE#$A4#$A0#$E2#$A8' '#$AF#$E0#$AE#$A3#$E0#$A0#$AC#$E3' '#$E7#$A8' '#$E2
    + #$A5#$AA#$E3'...'#$12#$91#$AA#$A0#$E1#$E3#$A2#$A0#$E2#$A8' '#$A7#$A0#$A2
    + #$A4#$A0#$AD#$AD#$EF#$16#$8D#$A5#$AC#$A0#$F5' '#$A7#$A0#$A2#$A4#$A0#$AD
    + #$EC' '#$E3' '#$E7#$A5#$E0#$A7#$F7'.'#$13'Enter: '#$E0#$AE#$A7#$A1#$AB#$AE
    + #$AA#$E3#$A2#$A0#$E2#$A8#$11#$87#$A0#$AA#$E0#$A8#$E2#$A8' LaunchPad;'#$87
    + #$A0#$AA#$E0#$A8#$E2#$A8' LaunchPad? ('#$AF#$AE#$A2#$A5#$E0#$AD#$A5#$E2
    + #$EC#$E1#$EF' ',
    #$AF#$F7#$A4' '#$E7#$A0#$E1' '#$AD#$A0#$E1#$E2#$E3#$AF#$AD#$AE#$A3#$AE' '#$A7
    + #$A0#$AF#$E3#$E1#$AA#$E3')'#$0F#$94#$A0#$A9#$AB' '#$A4#$AB#$EF' '#$A4#$E0
    + #$E3#$AA#$E3':'#$07#$8F#$E0#$A8#$AD#$E2#$A5#$E0#$0F#$8F#$E0#$A8#$AD#$E2
    + #$A5#$E0' - '#$E7#$A5#$E0#$A3#$A0#$0A#$84#$E0#$E3#$AA' '#$E4#$A0#$A9#$AB
    + #$E3#$07#$84#$E0#$E3#$AA'...%'#$90#$AE#$A1#$AE#$E7#$A8#$A9' '#$E1#$E2#$F7
    + #$AB' (PMSHELL) '#$AD#$A5' '#$A2#$F7#$A4#$AF#$AE#$A2#$F7#$A4#$A0#$F5'.'#$1D
    + #$8C#$A0#$E1#$AA#$A0': * '#$F7' ? ('#$AF#$E0#$A8#$AA#$AB#$A0#$A4': *.CMD)'#$19
    + #$8F#$A0#$E0#$AE#$AB#$EC' ('#$AF#$AE#$E0#$AE#$A6#$AD#$F7#$A9': '#$AD#$A5
    + #$AC#$A0#$F5'):'#$1C#$8F#$A0#$E0#$AE#$AB#$EC' '#$A1#$AB#$AE#$AA#$E3#$A2
    + #$A0#$AD#$AD#$EF' '#$A7#$A1#$A5#$E0#$A5#$A6#$A5#$AD#$AE'.'#$14#$8F#$A0#$E0
    + #$AE#$AB#$EC' '#$A1#$AB#$AE#$AA#$E3#$A2#$A0#$AD#$AD#$EF'...'#$13#$8D#$A5
    + #$AF#$E0#$A0#$A2#$A8#$AB#$EC#$AD#$A8#$A9' '#$AF#$A0#$E0#$AE#$AB#$EC#$14
    + #$8F#$A0#$E0,
    #$AE#$AB#$EC', '#$AF#$AE#$E2#$F7#$AC' Enter:'#$06#$8D#$A0#$A7#$A2#$A0':'#$1A
    + 'OS/2 - '#$E1#$A8#$E1#$E2#$A5#$AC#$E3' '#$A7#$A0#$A1#$AB#$AE#$AA#$AE#$A2
    + #$A0#$AD#$AE'%'#$8F#$E0#$AE#$A3#$E0#$A0#$AC#$A0', '#$E4#$A0#$A9#$AB' '#$E7
    + #$A8' '#$E2#$A5#$AA#$A0' ('#$AF#$AE#$A2#$AD#$A8#$A9' '#$E8#$AB#$EF#$E5'):'#$05
    + #$8F#$AE#$E8#$E3#$AA#$0E#$8F#$AE#$E8#$E3#$AA' '#$AE#$A1#39#$F5#$AA#$E2#$F7
    + #$A2#$13#$8F#$E0#$A8#$A1#$E0#$A0#$E2#$A8' '#$E6#$A5#$A9' '#$AE#$A1#39#$F5
    + #$AA#$E2#$0A#$81#$AB#$AE#$AA#$E3#$A2#$A0#$AD#$AD#$EF#$16#$81#$AB#$AE#$AA
    + #$E3#$A2#$A0#$AD#$AD#$EF' '#$A1#$A5#$A7' '#$AF#$A0#$E0#$AE#$AB#$EF'.'#$09
    + 'Tr'#$F5#$F2' gi'#$FA'p'#$15'D'#$E2#$EC'u nh'#$E3#$EC'c l'#$EA#$F2'nh OS/2'#$07
    + #$D4#$D2' '#$F0'i'#$DE'a'#$04'M'#$E2#$DE'u'#$13'H'#$EA#$F2' th'#$F4#$EC
    + 'ng OS2-Zero'#$08'L'#$E0'm t'#$FD#$F5'i'#$12'Th'#$EA'm v'#$E0'o Launch',
    'Pad'#$11'Th'#$EA'm v'#$E0'o ng'#$E3'n k'#$E9'o'#$14'Th'#$EA'm v'#$E0'o ng'#$E3
    + 'n k'#$E9'o...$Th'#$EA'm ch'#$FD#$F5'ng tri'#$CC'nh ho'#$E3#$F2'c th'#$FD
    + ' mu'#$F2'c...'#$0F'Hu'#$D2'y c'#$F4'ng vi'#$EA#$F2'c"Kh'#$F4'ng c'#$F3
    + ' c'#$F4'ng vi'#$EA#$F2'c n'#$E0'o '#$F0'ang ch'#$F5#$CC'.'#$0F'Enter: m'#$F5
    + #$D2' kh'#$F3'a'#$0E#$D0#$F3'ng LaunchPad4'#$D0#$F3'ng LaunchPad? (se'#$DE
    + ' tr'#$F5#$D2' la'#$F2'i l'#$E2#$CC'n kh'#$F5#$D2'i '#$F0#$F4#$F2'ng sau)'#$0D
    + 'T'#$EA#$F2'p c'#$E2#$CC'n in:'#$06'M'#$E1'y in'#$12'M'#$E1'y in - h'#$E0
    + 'ng '#$F0#$F5#$F2'i',
    #$07'In t'#$EA#$F2'p'#$05'In...*M'#$E0'n hi'#$CC'nh n'#$EA#$CC'n (PMSHELL) kh'#$F4
    + 'ng pha'#$D2'n h'#$F4#$CC'i. M'#$E3#$F2't na'#$F2': * v'#$E0' ? (v'#$ED
    + ' du'#$F2': *.CMD)"M'#$E2#$F2't kh'#$E2#$D2'u ('#$F0#$EA#$D2' tr'#$F4#$EC
    + 'ng: kh'#$F4'ng c'#$F3'):'#$18#$D0'a'#$DE' l'#$FD'u m'#$E2#$F2't kh'#$E2
    + #$D2'u kh'#$F3'a.'#$12'M'#$E2#$F2't kh'#$E2#$D2'u kh'#$F3'a...'#$0E'M'#$E2
    + #$F2't kh'#$E2#$D2'u sai'#$17'M'#$E2#$F2't kh'#$E2#$D2'u, r'#$F4#$CC'i Enter:'#$04
    + 'T'#$EA'n:'#$1A'OS/2 - h'#$EA#$F2' th'#$F4#$EC'ng '#$F0'a'#$DE' kh'#$F3
    + 'a:Ch'#$FD#$F5'ng tri'#$CC'nh',
    ', t'#$EA#$F2'p ho'#$E3#$F2'c th'#$FD' mu'#$F2'c ('#$F0#$FD#$F5#$CC'ng d'#$E2
    + #$DE'n '#$F0#$E2#$CC'y '#$F0'u'#$D2'):'#$04'Ti'#$CC'm'#$10'Ti'#$CC'm '#$F0
    + #$F4#$EC'i t'#$FD#$F5#$F2'ng'#$13'G'#$F5#$DE' '#$F0#$F4#$EC'i t'#$FD#$F5
    + #$F2'ng n'#$E0'y'#$04'Kh'#$F3'a'#$16'Kh'#$F3'a kh'#$F4'ng m'#$E2#$F2't kh'#$E2
    + #$D2'u.'#$07'Cabhair'#$12'Leid Ordaithe OS/2'#$0A'Tiom'#$A0'nt'#$A0'in'#$09
    + 'Teimpl'#$82'id'#$0E'C'#$A2'ras OS2-Zero'#$09'Athnuaigh'#$16'Cuir leis an LaunchPad'#$17
    + 'Cuir leis an tarraice'#$A0'n'#$1A'Cuir leis an tarra',
    'ice'#$A0'n...#Cuir r'#$A1'omhchl'#$A0'r n'#$A2' fillte'#$A0'n leis...'#$0F
    + 'Cealaigh an jab'#$17'N'#$A1'l aon jab ag fanacht.'#$11'Enter: d'#$A1'ghlas'#$A0
    + 'il'#$10'D'#$A3'n an LaunchPad;An LaunchPad a dh'#$A3'nadh? (fillfidh s'#$82
    + ' ag an gc'#$82'ad tos'#$A3' eile)'#$14'Comhad le priont'#$A0'il:'#$08'Print'#$82
    + 'ir'#$1A'Print'#$82'ir - scuaine jabanna'#$10'Priont'#$A0'il comhad'#$0C,
    'Priont'#$A0'il...$N'#$A1'l an deasc (PMSHELL) ag freagairt.'#$1E'Masc: * agus ? (sampla: *.CMD)'#$19
    + 'Pasfhocal (folamh: dada):'#$1E'Pasfhocal an ghlais s'#$A0'bh'#$A0'ilte.'#$16
    + 'Pasfhocal an ghlais...'#$12'Pasfhocal m'#$A1'cheart'#$17'Pasfhocal, ansin Enter:'#$05
    + 'Ainm:'#$17'OS/2 - c'#$A2'ras faoi ghlas/R'#$A1'omhchl'#$A0'r, comhad n',
    #$A2' fillte'#$A0'n (conair ioml'#$A0'n):'#$07'Aimsigh'#$0D'Aimsigh R'#$82
    + 'ada'#$10'Bain an r'#$82'ad seo'#$07'Glas'#$A0'il'#$17'Glas'#$A0'il gan phasfhocal.'#$08
    + 'G'#$E8'ajnuna'#$16'Prompt tal-Kmandi OS/2'#$06'Drajvs'#$07'Mudelli'#$10
    + 'Sistema OS2-Zero'#$07'A'#$E5#$E5'orna'#$11#$BD'id mal-LaunchPad'#$0E#$BD
    + 'id mal-kexxun'#$11#$BD'id mal-kexxun...'#$1A#$BD'id programm jew folder...'#$13
    + 'Ikkan',
    #$91'ella x-xog'#$E8'ol'#$1E'L-ebda xog'#$E8'ol ma qed jistenna.'#$0C'Enter: ifta'#$E8
    + #$13'Ag'#$E8'laq il-LaunchPad7Tag'#$E8'laq il-LaunchPad? (jer'#$E5'a'#39
    + ' jidher fil-bidu li jmiss)'#$18'Fajl li se ji'#$E5'i stampat:'#$07'Printer'#$1C
    + 'Printer - kju tax-xog'#$E8'lijiet'#$0B'Stampa fajl'#$09'Stampa...&Id-desktop (PMSHELL) mhux qed iwie'#$E5,
    'eb.'#$1E'Maskra: * u ? (e'#$BE'empju: *.CMD)'#$16'Password (vojt: xejn):&Il-password tal-issakkar '#$E5
    + 'iet salvata.'#$18'Password tal-issakkar...'#$0F'Password '#$E8'a'#$BE'ina'#$19
    + 'Password, imbag'#$E8'ad Enter:'#$05'Isem:'#$16'OS/2 - sistema msakkra&Programm, fajl jew folder (path s'#$E8
    + 'i'#$E8'):'#$06'Fittex'#$0E'Fittex O'#$E5#$E5'etti'#$12,
    'Ne'#$E8#$E8'i dan l-o'#$E5#$E5'ett'#$06'Sakkar'#$1B'Issakkar ming'#$E8
    + 'ajr password.');
  NtOfs : Array[0..1223] Of LongInt = (
    0, -1, 8, 28, 35, 40, 57, 65, 86, 104, 125, 158,
    168, 189, 207, 227, 275, 287, 297, 314, 325, 334, 369, 398,
    422, 449, 469, 484, 509, 514, 538, 577, 584, 597, 611, 616,
    639, -1, 645, 663, 674, 682, 699, 706, 725, 745, 768, 797,
    814, 839, 857, 875, 940, 955, 963, 980, 994, 1003, 1041, 1070,
    1093, 1128, 1152, 1166, 1187, 1192, 1221, 1259, 1267, 1285, 1305, 1316,
    1339, -1, 1345, 1369, 1377, 1388, 1405, 1416, 1437, 1455, 1476, 1513,
    1534, 1566, 1586, 1605, 1653, 1674, 1685, 1714, 1734, 1747, 1781, 1813,
    1839, 1878, 1905, 1928, 1958, 1963, 1988, 2031, 2037, 2052, 2072, 2081,
    2109, -1, 2115, 2136, 2143, 2153, 2169, 2177, 2195, 2210, 2228, 2254,
    2267, 2292, 2309, 2327, 2384, 2403, 2409, 2429, 2445, 2455, 2492, 2522,
    2546, 2583, 2611, 2627, 2649, 2656, 2680, 2723, 2729, 2743, 2762, 2776,
    2803, -1, 2808, 2827, 2834, 2841, 2862, 2870, 2889, 2906, 2926, 2954,
    2966, 2986, 3006, 3022, 3081, 3104, 3113, 3132, 3149, 3160, 3190, 3223,
    3252, 3281, 3300, 3315, 3339, 3345, 3372, 3415, 3420, 3435, 3455, 3463,
    3488, -1, 3496, 3516, 3524, 3532, 3549, 3558, 3581, 3602, 3626, 3661,
    3678, 3704, 3722, 3741, 3800, 3821, 3831, 3848, 3865, 3877, 3925, 3960,
    3985, 4021, 4044, 4058, 4079, 4086, 4112, 4159, 4169, 4192, 4224, 4233,
    4256, -1, 4260, 4280, 4287, 4293, 4309, 4319, 4339, 4353, 4370, 4399,
    4410, 4431, 4449, 4467, 4520, 4534, 4543, 4559, 4569, 4577, 4616, 4648,
    4670, 4694, 4712, 4725, 4745, 4750, 4772, 4812, 4817, 4829, 4843, 4849,
    4871, -1, 4876, 4895, 4902, 4909, 4924, 4930, 4948, 4961, 4977, 5003,
    5016, 5033, 5052, 5068, 5108, 5121, 5127, 5139, 5150, 5159, 5193, 5220,
    5238, 5258, 5273, 5285, 5303, 5307, 5327, 5362, 5368, 5380, 5392, 5398,
    5415, -1, 5422, 5443, 5450, 5456, 5472, 5483, 5504, 5521, 5541, 5572,
    5588, 5613, 5626, 5645, 5696, 5712, 5720, 5735, 5747, 5756, 5793, 5823,
    5849, 5872, 5887, 5899, 5919, 5924, 5945, 5984, 5990, 6004, 6019, 6023,
    6044, -1, 6049, 6065, 6075, 6084, 6102, 6112, 6137, 6157, 6180, 6213,
    6234, 6258, 6274, 6293, 6351, 6369, 6378, 6393, 6409, 6422, 6456, 6485,
    6507, 6533, 6552, 6565, 6585, 6590, 6616, 6662, 6670, 6690, 6712, 6720,
    6743, -1, 6751, 6772, 6778, 6786, 6802, 6811, 6834, 6852, 6873, 6906,
    6925, 6955, 6973, 6989, 7052, 7073, 7082, 7101, 7114, 7123, 7158, 7190,
    7222, 7249, 7269, 7286, 7310, 7316, 7339, 7385, 7390, 7401, 7417, 7423,
    7447, -1, 7452, 7468, 7479, 7488, 7506, 7515, 7535, 7553, 7574, 7606,
    7617, 7638, 7654, 7671, 7724, 7739, 7746, 7760, 7773, 7785, 7824, 7855,
    7877, 7902, 7918, 7932, 7953, 7960, 7982, 8023, 8030, 8049, 8062, 8066,
    8085, -1, 8094, 8115, 8124, 8132, 8148, 8156, 8174, 8188, 8205, 8232,
    8254, 8276, 8295, 8310, 8362, 8384, 8392, 8408, 8428, 8444, 8483, 8514,
    8535, 8561, 8580, 8594, 8623, 8630, 8654, 8692, 8698, 8715, 8739, 8745,
    8764, -1, 8772, 8792, 8799, 8808, 8825, 8836, 8857, 8876, 8898, 8930,
    8947, 8969, 8986, 9004, 9050, 9071, 9085, 9106, 9123, 9137, 9169, 9201,
    9230, 9260, 9283, 9307, 9332, 9345, 9370, 9415, 9423, 9439, 9460, 9469,
    9495, -1, 9503, 9524, 9531, 9539, 9555, 9568, 9591, 9609, 9630, 9663,
    9682, 9708, 9726, 9742, 9807, 9826, 9835, 9854, 9865, 9874, 9909, 9941,
    9970, 9998, 10019, 10037, 10062, 10068, 10091, 10135, 10140, 10151, 10167, 10173,
    10198, -1, 10204, 10220, 10229, 10237, 10255, 10265, 10286, 10304, 10325, 10364,
    10380, 10399, 10422, 10442, 10494, 10515, 10524, 10539, 10555, 10570, 10614, 10645,
    10671, 10705, 10729, 10747, 10772, 10778, 10801, 10847, 10854, 10871, 10887, 10894,
    10919, -1, 10923, 10937, 10946, 10951, 10968, 10980, 11001, 11015, 11032, 11063,
    11076, 11101, 11119, 11137, 11189, 11203, 11211, 11226, 11236, 11244, 11282, 11314,
    11338, 11362, 11379, 11394, 11413, 11418, 11442, 11486, 11491, 11502, 11516, 11522,
    11541, -1, 11546, 11566, 11575, 11585, 11602, 11613, 11637, 11656, 11678, 11708,
    11723, 11745, 11765, 11783, 11837, 11860, 11868, 11887, 11909, 11922, 11962, 11996,
    12021, 12058, 12086, 12105, 12128, 12134, 12161, 12203, 12210, 12226, 12249, 12262,
    12294, -1, 12300, 12315, 12325, 12331, 12347, 12356, 12377, 12396, 12418, 12456,
    12468, 12491, 12506, 12521, 12578, 12603, 12611, 12633, 12649, 12661, 12697, 12729,
    12752, 12777, 12792, 12805, 12830, 12836, 12860, 12898, 12902, 12921, 12942, 12946,
    12964, -1, 12972, 12993, 13000, 13006, 13022, 13027, 13049, 13067, 13088, 13120,
    13130, 13149, 13169, 13184, 13232, 13250, 13257, 13272, 13284, 13294, 13328, 13354,
    13378, 13403, 13421, 13434, 13458, 13463, 13482, 13522, 13530, 13544, 13562, 13567,
    13587, -1, 13591, 13609, 13617, 13623, 13637, 13647, 13671, 13690, 13712, 13742,
    13757, 13781, 13795, 13814, 13861, 13877, 13883, 13896, 13908, 13918, 13955, 13983,
    14010, 14038, 14056, 14068, 14088, 14093, 14110, 14147, 14152, 14167, 14180, 14184,
    14205, -1, 14209, 14228, 14236, 14242, 14257, 14267, 14287, 14303, 14322, 14349,
    14361, 14385, 14404, 14422, 14478, 14494, 14502, 14517, 14527, 14535, 14572, 14602,
    14627, 14654, 14672, 14683, 14702, 14707, 14728, 14766, 14771, 14783, 14796, 14801,
    14820, -1, 14826, 14846, 14853, 14862, 14878, 14886, 14906, 14924, 14945, 14973,
    14988, 15010, 15026, 15044, 15099, 15121, 15130, 15149, 15161, 15171, 15203, 15234,
    15255, 15279, 15296, 15316, 15338, 15345, 15371, 15413, 15420, 15436, 15452, 15460,
    15479, -1, 15488, 15510, 15519, 15527, 15543, 15551, 15572, 15590, 15611, 15645,
    15658, 15679, 15695, 15714, 15765, 15780, 15790, 15806, 15818, 15828, 15857, 15887,
    15912, 15933, 15948, 15964, 15984, 15991, 16014, 16060, 16067, 16082, 16103, 16109,
    16126, -1, 16132, 16152, 16159, 16168, 16184, 16191, 16209, 16224, 16242, 16268,
    16283, 16310, 16325, 16341, 16391, 16413, 16423, 16449, 16466, 16477, 16509, 16539,
    16561, 16592, 16615, 16629, 16648, 16653, 16677, 16717, 16722, 16736, 16756, 16767,
    16790, -1, 16795, 16811, 16823, 16839, 16854, 16863, 16882, 16900, 16921, 16951,
    16967, 16988, 16999, 17016, 17068, 17091, 17103, 17123, 17138, 17149, 17187, 17224,
    17250, 17287, 17310, 17327, 17352, 17359, 17386, 17431, 17436, 17453, 17474, 17481,
    17507, -1, 17516, 17537, 17546, 17554, 17570, 17583, 17604, 17622, 17643, 17673,
    17686, 17709, 17726, 17743, 17793, 17809, 17818, 17836, 17849, 17857, 17886, 17916,
    17940, 17961, 17976, 17992, 18012, 18019, 18040, 18083, 18090, 18105, 18126, 18132,
    18149, -1, 18155, 18172, 18182, 18188, 18205, 18214, 18235, 18252, 18272, 18307,
    18317, 18336, 18353, 18372, 18430, 18450, 18459, 18475, 18490, 18503, 18542, 18573,
    18596, 18625, 18642, 18657, 18681, 18687, 18709, 18756, 18763, 18780, 18799, 18804,
    18824, -1, 18832, 18850, 18856, 18863, 18877, 18884, 18904, 18921, 18941, 18969,
    18979, 18993, 19008, 19022, 19075, 19091, 19104, 19123, 19133, 19142, 19173, 19207,
    19231, 19254, 19270, 19289, 19312, 19318, 19337, 19378, 19384, 19395, 19410, 19415,
    19436, -1, 19443, 19461, 19471, 19481, 19498, 19505, 19522, 19537, 19555, 19583,
    19596, 19613, 19630, 19648, 19705, 19725, 19732, 19748, 19761, 19771, 19806, 19835,
    19854, 19881, 19899, 19913, 19934, 19938, 19960, 19998, 20002, 20012, 20030, 20036,
    20053, -1, 20061, 20082, 20088, 20096, 20113, 20121, 20141, 20159, 20180, 20207,
    20226, 20249, 20269, 20287, 20347, 20363, 20371, 20387, 20398, 20406, 20444, 20474,
    20500, 20529, 20550, 20570, 20591, 20598, 20625, 20663, 20669, 20684, 20704, 20715,
    20738, -1, 20748, 20770, 20778, 20783, 20803, 20812, 20831, 20849, 20870, 20907,
    20923, 20958, 20974, 20989, 21042, 21056, 21063, 21082, 21090, 21096, 21139, 21172,
    21207, 21232, 21251, 21266, 21290, 21295, 21322, 21381, 21386, 21403, 21423, 21428,
    21451, -1, 21459, 21478, 21489, 21499, 21514, 21524, 21547, 21571, 21598, 21634,
    21650, 21674, 21692, 21709, 21769, 21790, 21799, 21826, 21843, 21856, 21893, 21924,
    21950, 21981, 22004, 22023, 22047, 22053, 22077, 22125, 22133, 22147, 22164, 22172,
    22196, -1, 22205, 22228, 22235, 22243, 22260, 22268, 22286, 22301, 22319, 22346,
    22366, 22397, 22410, 22430, 22486, 22511, 22519, 22548, 22560, 22570, 22609, 22640,
    22663, 22702, 22727, 22743, 22769, 22775, 22798, 22837, 22844, 22859, 22878, 22885);

{ texte qui commence a l'octet O de NtBlob (longueur, puis octets) }
Function NtGet(O : LongInt) : String;
Var R : String; N, J : LongInt;
Begin
  N := Ord(NtBlob[O Div 254][O Mod 254 + 1]);
  R := '';
  For J := 1 To N Do R := R + NtBlob[(O + J) Div 254][(O + J) Mod 254 + 1];
  NtGet := R;
End;

{ texte K (numero de TrIdx) dans la langue Lg (15 a 48) ; '' sans
  traduction }
Function NtText(K, Lg : LongInt) : String;
Begin
  NtText := '';
  If (Lg < 15) Or (Lg >= LxN) Or (K < 0) Or (K >= NtN) Then Exit;
  If NtOfs[(Lg - 15) * NtN + K] >= 0 Then NtText := NtGet(NtOfs[(Lg - 15) * NtN + K]);
End;
{ --- fin des trente-deux langues --- }

Function Tr(S : String) : String;
Var K : LongInt;
Begin
  Tr := S;
  If (LangTr <= 0) Or (S = '') Then Exit;
  K := TrIdx(S);
  { trente-deux langues ajoutees (NtText, TOOLS/MKLANGS.PY) : sans
    traduction, le texte anglais }
  If (K >= 0) And (LangTr >= 15) Then
  Begin
    Tr := NtText(K, LangTr);
    If NtText(K, LangTr) = '' Then Tr := TrGet(K, 1);
  End
  Else If K >= 0 Then Tr := TrGet(K, LangTr);
End;

{ langue (variable LANGUAGE de l'environnement du systeme) }
Function LangOfEnv : LongInt;
Var B : Array[0..15] Of Byte; S : String; N, K : LongInt;
Begin
  LangOfEnv := 0;
  N := KGetEnv(Z('LANGUAGE'), LongInt(@B), 16);
  If (N <= 0) Or (N >= 16) Then Exit;
  S := '';
  For K := 0 To 15 Do
    If (B[K] <> 0) And (Length(S) = K) Then S := S + UpCase(Chr(B[K]));
  { 49 langues (dont GA irlandais et MT maltais, demande 162) et leurs
    codes aussi reconnus (LxOfCode, TOOLS/MKLANGS.PY) }
  LangOfEnv := LxOfCode(S);
  If LxOfCode(S) < 0 Then LangOfEnv := 0;
End;

{ langue N : page de codes de la file de messages (932 japonais, 1381
  chinois, 949 coreen, 866 russe, 864 arabe, 852 roumain, sinon 850) }
Procedure LangApply(N : LongInt);
Var Cp : LongInt;
Begin
  If (N < 0) Or (N >= LxN) Then N := 0;
  LangTr := N;
  { page de codes de la langue : table LxCp (TOOLS/MKLANGS.PY) }
  Cp := LxCp[N];
  If Hmq <> 0 Then Dummy := WinSetCp(Hmq, Cp);
End;

Procedure ShowMsg(Text, Cap : String; Style : LongInt);
Begin
  Dummy := WinMessageBox(HWND_DESKTOP, HWND_DESKTOP, Z(Tr(Text)), Z2(Tr(Cap)), 0, Style Or MB_MOVEABLE);
End;

Function PrfGet(App, Key : String) : String;
Var B : Array[0..299] Of Byte;
Begin
  B[0] := 0;
  Dummy := PrfQueryProfileString(-1, Z(App), Z2(Key), 0, LongInt(@B), 290);
  PrfGet := GetZ(LongInt(@B));
End;

Procedure PrfPut(App, Key, Value : String);
Var B : Array[0..299] Of Byte;
Begin
  PutZ(LongInt(@B), Value);
  Dummy := PrfWriteProfileString(-1, Z(App), Z2(Key), LongInt(@B));
End;

Procedure PrfDel(App, Key : String);
Begin
  Dummy := PrfWriteProfileString(-1, Z(App), Z2(Key), 0);
End;

Function ValI(S : String; Df : LongInt) : LongInt;
Var V, C : LongInt;
Begin
  Val(S, V, C);
  If C <> 0 Then V := Df;
  ValI := V;
End;

{ table qui double quand elle est pleine (pas de limite fixe) }
Procedure Grow(Var Buf, Cap : LongInt; Sz : LongInt);
Var N, P, K : LongInt;
Begin
  If Cap = 0 Then N := 16 Else N := Cap * 2;
  GetMem(Pointer(P), N * Sz);
  For K := 0 To N * Sz - 1 Do WrB(P + K, 0);
  If Cap > 0 Then
  Begin
    For K := 0 To Cap * Sz - 1 Do WrB(P + K, RdB(Buf + K));
    FreeMem(Pointer(Buf), Cap * Sz);
  End;
  Buf := P; Cap := N;
End;

Function Ob(K : LongInt) : PObj;
Begin
  Ob := Pointer(ObjBuf + K * SizeOf(TObj));
End;

Function StkAt(K : LongInt) : PPath;
Begin
  StkAt := Pointer(StkBuf + K * SizeOf(TPath));
End;

Function ResAt(K : LongInt) : PPath;
Begin
  ResAt := Pointer(ResBuf + K * SizeOf(TPath));
End;

{ ==================================================================== }
{ Objets du LaunchPad                                                   }
{ ==================================================================== }

Function NewObj(Kind, Parent : LongInt; Name, Path : String) : LongInt;
Var K, R : LongInt;
Begin
  R := -1;
  For K := 0 To ObjCap - 1 Do
    If (R < 0) And (Ob(K)^.Use = 0) Then R := K;
  If R < 0 Then
  Begin
    R := ObjCap;
    Grow(ObjBuf, ObjCap, SizeOf(TObj));
  End;
  Ob(R)^.Use := 1; Ob(R)^.Kind := Kind; Ob(R)^.Parent := Parent;
  Ob(R)^.Name := Name; Ob(R)^.Path := Path;
  NewObj := R;
End;

{ objets de la barre, dans l'ordre (rang -> indice) }
Function BarCount : LongInt;
Var K, N : LongInt;
Begin
  N := 0;
  For K := 0 To ObjCap - 1 Do
    If (Ob(K)^.Use <> 0) And (Ob(K)^.Parent < 0) Then Inc(N);
  BarCount := N;
End;

Function BarObj(R : LongInt) : LongInt;
Var K, N, Res : LongInt;
Begin
  N := 0; Res := -1;
  For K := 0 To ObjCap - 1 Do
    If (Res < 0) And (Ob(K)^.Use <> 0) And (Ob(K)^.Parent < 0) Then
    Begin
      If N = R Then Res := K;
      Inc(N);
    End;
  BarObj := Res;
End;

Function DrwCount(P : LongInt) : LongInt;
Var K, N : LongInt;
Begin
  N := 0;
  For K := 0 To ObjCap - 1 Do
    If (Ob(K)^.Use <> 0) And (Ob(K)^.Parent = P) Then Inc(N);
  DrwCount := N;
End;

Function DrwObj(P, R : LongInt) : LongInt;
Var K, N, Res : LongInt;
Begin
  N := 0; Res := -1;
  For K := 0 To ObjCap - 1 Do
    If (Res < 0) And (Ob(K)^.Use <> 0) And (Ob(K)^.Parent = P) Then
    Begin
      If N = R Then Res := K;
      Inc(N);
    End;
  DrwObj := Res;
End;

Function KindName(K : LongInt) : String;
Begin
  KindName := IStr(K);
End;

{ OS2.INI : NOMBRE, puis OBJn = "genre,parent,nom,chemin" }
Procedure SaveObjs;
Var K, N, R, J : LongInt;
Begin
  N := 0;
  For K := 0 To ObjCap - 1 Do
    If Ob(K)^.Use <> 0 Then
    Begin
      { parent : rang du parent parmi les objets gardes }
      R := -1;
      If Ob(K)^.Parent >= 0 Then
      Begin
        R := 0;
        For J := 0 To Ob(K)^.Parent - 1 Do
          If Ob(J)^.Use <> 0 Then Inc(R);
      End;
      PrfPut('LAUNCHPAD', 'OBJ' + IStr(N), KindName(Ob(K)^.Kind) + ',' + IStr(R) + ',' + Ob(K)^.Name + ',' +
             Ob(K)^.Path);
      Inc(N);
    End;
  K := ValI(PrfGet('LAUNCHPAD', 'NOMBRE'), 0);
  While K > N Do
  Begin
    Dec(K);
    PrfDel('LAUNCHPAD', 'OBJ' + IStr(K));
  End;
  PrfPut('LAUNCHPAD', 'NOMBRE', IStr(N));
End;

Function Field(Var S : String) : String;
Var P : LongInt;
Begin
  P := Pos(',', S);
  If P = 0 Then
  Begin
    Field := S;
    S := '';
  End
  Else
  Begin
    Field := Copy(S, 1, P - 1);
    S := Copy(S, P + 1, 255);
  End;
End;

Procedure DefaultObjs;
Var K, D, L, Drv : LongInt;
Begin
  D := 0; L := 0;
  Dummy := DosQueryCurrentDisk(LongInt(@D), LongInt(@L));
  K := NewObj(K_FOLDER, -1, 'Lecteur C:', 'C:\');
  Dummy := NewObj(K_DRIVES, K, 'Lecteurs', '');
  For Drv := 3 To 25 Do
    If (Drv <> 2) And ((L Shr Drv) And 1 <> 0) Then
      Dummy := NewObj(K_FOLDER, K, 'Lecteur ' + Chr(65 + Drv) + ':', Chr(65 + Drv) + ':\');
  K := NewObj(K_CMD, -1, 'Invite de commandes OS/2', '');
  Dummy := NewObj(K_SYS, K, 'Syst'#138'me OS2-Zero', '');
  Dummy := NewObj(K_TEMPL, K, 'Mod'#138'les', '');
  K := NewObj(K_HELP, -1, 'Aide', '');
  Dummy := NewObj(K_INFO, K, 'Informations sur le syst'#138'me', '');
  If FileExists('C:\LISEZMOI.TXT') Then Dummy := NewObj(K_FILE, K, 'Lisez-moi', 'C:\LISEZMOI.TXT');
  If FileExists('C:\README.TXT') Then Dummy := NewObj(K_FILE, K, 'Readme', 'C:\README.TXT');
  K := NewObj(K_PRINTER, -1, 'Imprimante', '');
  Dummy := NewObj(K_PRINTFILE, K, 'Imprimer un fichier...', '');
  { Volume : petite fenetre du volume general (objet Son, demande 174) }
  If FileExists('C:\SOUND.EXE') Then Dummy := NewObj(K_PROG, -1, 'Volume', 'C:\SOUND.EXE /VOLUME');
End;

Procedure LoadObjs;
Var N, K, Kind, Par, J : LongInt; S, Nm : String;
Begin
  N := ValI(PrfGet('LAUNCHPAD', 'NOMBRE'), -1);
  If N < 0 Then
  Begin
    DefaultObjs;
    SaveObjs;
    Exit;
  End;
  { les objets sont relus dans l'ordre : le rang du parent est l'indice }
  For K := 0 To N - 1 Do
  Begin
    S := PrfGet('LAUNCHPAD', 'OBJ' + IStr(K));
    Kind := ValI(Field(S), 0);
    Par := ValI(Field(S), -1);
    Nm := Field(S);
    J := NewObj(Kind, Par, Nm, S);
    If (Kind <= 0) Or (Kind > K_FIND) Then Ob(J)^.Use := 0;
  End;
End;

{ genre d'un objet depose (chemin, ou *n : objet du systeme n de PMSHELL) }
Function KindOfTarget(T : String) : LongInt;
Var E : String; N : LongInt;
Begin
  KindOfTarget := 0;
  If T = '' Then Exit;
  If T[1] = '*' Then
  Begin
    N := ValI(Copy(T, 2, 10), 0);
    Case N Of
      1 : KindOfTarget := K_SYS;
      2 : KindOfTarget := K_DRIVES;
      3 : KindOfTarget := K_CMD;
      4 : KindOfTarget := K_SHUT;
      5 : KindOfTarget := K_WINLIST;
      6 : KindOfTarget := K_INFO;
      7 : KindOfTarget := K_HELP;
      12 : KindOfTarget := K_TEMPL;
    End;
    Exit;
  End;
  If T[Length(T)] = '\' Then
  Begin
    KindOfTarget := K_FOLDER;
    Exit;
  End;
  E := ExtOf(T);
  If (E = 'EXE') Or (E = 'COM') Then KindOfTarget := K_PROG
  Else If (E = 'CMD') Or (E = 'BAT') Then KindOfTarget := K_BATCH
  Else KindOfTarget := K_FILE;
End;

{ ==================================================================== }
{ Dessin                                                                }
{ ==================================================================== }

Procedure GBox(Hps, X1, Y1, X2, Y2, C, Fl : LongInt);
Var P : Array[0..1] Of LongInt;
Begin
  Dummy := GpiSetColor(Hps, C);
  P[0] := X1; P[1] := Y1;
  Dummy := GpiMove(Hps, LongInt(@P));
  P[0] := X2; P[1] := Y2;
  Dummy := GpiBox(Hps, Fl, LongInt(@P), 0, 0);
End;

Procedure FBox(Hps, X1, Y1, X2, Y2, Fill, Edge : LongInt);
Begin
  GBox(Hps, X1, Y1, X2, Y2, Fill, DRO_FILL);
  If Edge <> Fill Then GBox(Hps, X1, Y1, X2, Y2, Edge, DRO_OUTLINE);
End;

Procedure GLn(Hps, X1, Y1, X2, Y2, C : LongInt);
Var P : Array[0..1] Of LongInt;
Begin
  Dummy := GpiSetColor(Hps, C);
  P[0] := X1; P[1] := Y1;
  Dummy := GpiMove(Hps, LongInt(@P));
  P[0] := X2; P[1] := Y2;
  Dummy := GpiLine(Hps, LongInt(@P));
End;

Procedure GText(Hps, X, Y : LongInt; S : String; Fg, Bg : LongInt);
Var Rc : Array[0..3] Of LongInt; B : Array[0..63] Of Byte; W : LongInt;
Begin
  S := Tr(S);
  If Length(S) > 60 Then S := Copy(S, 1, 60);
  PutZ(LongInt(@B), S);
  { les glyphes de l'Inde font jusqu'a 16 points : le rectangle prend la
    largeur calculee par PMWIN quand elle depasse 8 points par octet }
  W := WinCxWidth(0, LongInt(@S));
  If W < Length(S) * 8 Then W := Length(S) * 8;
  Rc[0] := X; Rc[1] := Y; Rc[2] := X + W; Rc[3] := Y + 16;
  Dummy := WinDrawText(Hps, Length(S), LongInt(@B), LongInt(@Rc), Fg, Bg, 0);
End;

{ relief : enfonce (Down) ou en saillie }
Procedure Bevel(Hps, X1, Y1, X2, Y2 : LongInt; Down : Boolean);
Var CHi, CLo : LongInt;
Begin
  If Down Then
  Begin
    CHi := CLR_DARKGRAY; CLo := CLR_WHITE;
  End
  Else
  Begin
    CHi := CLR_WHITE; CLo := CLR_DARKGRAY;
  End;
  GLn(Hps, X1, Y1, X1, Y2, CHi);
  GLn(Hps, X1, Y2, X2, Y2, CHi);
  GLn(Hps, X2, Y2, X2, Y1, CLo);
  GLn(Hps, X2, Y1, X1, Y1, CLo);
End;

{ grande icone (32 x 32) d'un objet }
Procedure BigIcon(Hps, Kind : LongInt; Path : String; X, Y : LongInt);
Var K : LongInt;
Begin
  Case Kind Of
    K_FOLDER :
      If Length(Path) = 3 Then
      Begin
        { unite }
        FBox(Hps, X + 1, Y + 9, X + 30, Y + 22, CLR_PALEGRAY, CLR_BLACK);
        GLn(Hps, X + 5, Y + 16, X + 21, Y + 16, CLR_BLACK);
        GBox(Hps, X + 24, Y + 12, X + 27, Y + 13, CLR_GREEN, DRO_FILL);
        GText(Hps, X + 4, Y - 6, Copy(Path, 1, 2), CLR_BLACK, CLR_PALEGRAY);
      End
      Else
      Begin
        FBox(Hps, X + 2, Y + 22, X + 13, Y + 26, CLR_YELLOW, CLR_BROWN);
        FBox(Hps, X + 1, Y + 4, X + 30, Y + 23, CLR_YELLOW, CLR_BROWN);
      End;
    K_DRIVES, K_SYS, K_TEMPL :
      Begin
        FBox(Hps, X + 2, Y + 22, X + 13, Y + 26, CLR_YELLOW, CLR_BROWN);
        FBox(Hps, X + 1, Y + 4, X + 30, Y + 23, CLR_YELLOW, CLR_BROWN);
        If Kind = K_DRIVES Then FBox(Hps, X + 7, Y + 8, X + 24, Y + 15, CLR_PALEGRAY, CLR_BLACK)
        Else If Kind = K_SYS Then
        Begin
          FBox(Hps, X + 9, Y + 8, X + 22, Y + 18, CLR_DARKBLUE, CLR_BLACK);
          GText(Hps, X + 12, Y + 5, '2', CLR_WHITE, CLR_DARKBLUE);
        End
        Else FBox(Hps, X + 8, Y + 6, X + 23, Y + 19, CLR_WHITE, CLR_DARKGRAY);
      End;
    K_CMD :
      Begin
        FBox(Hps, X + 1, Y + 4, X + 30, Y + 28, CLR_BLACK, CLR_PALEGRAY);
        FBox(Hps, X + 1, Y + 24, X + 30, Y + 28, CLR_DARKBLUE, CLR_PALEGRAY);
        GText(Hps, X + 2, Y + 6, 'OS/2', CLR_WHITE, CLR_BLACK);
      End;
    K_PROG :
      If Pos('SOUND.EXE', UpStr(Path)) > 0 Then
      Begin
        { Volume (SOUND.EXE /VOLUME, demande 174) : haut-parleur gris et
          ondes bleues, comme l'objet Son du bureau }
        FBox(Hps, X + 2, Y + 11, X + 8, Y + 20, CLR_DARKGRAY, CLR_BLACK);
        For K := 0 To 7 Do
          GLn(Hps, X + 9 + K, Y + 11 - K, X + 9 + K, Y + 20 + K, CLR_PALEGRAY);
        GLn(Hps, X + 9, Y + 11, X + 16, Y + 4, CLR_BLACK);
        GLn(Hps, X + 9, Y + 20, X + 16, Y + 27, CLR_BLACK);
        GLn(Hps, X + 16, Y + 4, X + 16, Y + 27, CLR_BLACK);
        For K := 0 To 1 Do
        Begin
          GLn(Hps, X + 19 + K, Y + 13, X + 19 + K, Y + 18, CLR_BLUE);
          GLn(Hps, X + 23 + K, Y + 10, X + 23 + K, Y + 21, CLR_BLUE);
          GLn(Hps, X + 27 + K, Y + 7, X + 27 + K, Y + 24, CLR_BLUE);
        End;
      End
      Else
      Begin
        FBox(Hps, X + 2, Y + 4, X + 29, Y + 28, CLR_PALEGRAY, CLR_BLACK);
        FBox(Hps, X + 3, Y + 23, X + 28, Y + 27, CLR_DARKBLUE, CLR_DARKBLUE);
        FBox(Hps, X + 4, Y + 6, X + 27, Y + 21, CLR_WHITE, CLR_DARKGRAY);
      End;
    K_BATCH, K_FILE, K_PRINTFILE :
      Begin
        FBox(Hps, X + 6, Y + 2, X + 25, Y + 29, CLR_WHITE, CLR_BLACK);
        GLn(Hps, X + 9, Y + 22, X + 22, Y + 22, CLR_DARKGRAY);
        GLn(Hps, X + 9, Y + 18, X + 22, Y + 18, CLR_DARKGRAY);
        GLn(Hps, X + 9, Y + 14, X + 22, Y + 14, CLR_DARKGRAY);
        If Kind = K_BATCH Then
        Begin
          FBox(Hps, X + 1, Y + 1, X + 17, Y + 12, CLR_BLACK, CLR_BLACK);
          GText(Hps, X + 2, Y - 2, 'C>', CLR_WHITE, CLR_BLACK);
        End
        Else If Kind = K_PRINTFILE Then
        Begin
          FBox(Hps, X + 14, Y + 1, X + 31, Y + 10, CLR_PALEGRAY, CLR_BLACK);
          GBox(Hps, X + 26, Y + 3, X + 28, Y + 4, CLR_GREEN, DRO_FILL);
        End;
      End;
    K_HELP, K_INFO :
      Begin
        FBox(Hps, X + 4, Y + 4, X + 27, Y + 27, CLR_BLUE, CLR_DARKBLUE);
        If Kind = K_HELP Then GText(Hps, X + 12, Y + 8, '?', CLR_WHITE, CLR_BLUE)
        Else GText(Hps, X + 12, Y + 8, 'i', CLR_WHITE, CLR_BLUE);
      End;
    K_PRINTER :
      Begin
        FBox(Hps, X + 9, Y + 20, X + 22, Y + 29, CLR_WHITE, CLR_BLACK);
        FBox(Hps, X + 2, Y + 8, X + 29, Y + 20, CLR_PALEGRAY, CLR_BLACK);
        FBox(Hps, X + 7, Y + 2, X + 24, Y + 9, CLR_WHITE, CLR_BLACK);
        GBox(Hps, X + 24, Y + 15, X + 26, Y + 16, CLR_GREEN, DRO_FILL);
      End;
    K_SHUT :
      Begin
        FBox(Hps, X + 6, Y + 4, X + 25, Y + 27, CLR_RED, CLR_DARKRED);
        GBox(Hps, X + 14, Y + 13, X + 17, Y + 24, CLR_WHITE, DRO_FILL);
      End;
    K_WINLIST :
      Begin
        FBox(Hps, X + 1, Y + 12, X + 20, Y + 29, CLR_PALEGRAY, CLR_BLACK);
        FBox(Hps, X + 11, Y + 2, X + 30, Y + 19, CLR_PALEGRAY, CLR_BLACK);
        FBox(Hps, X + 12, Y + 16, X + 29, Y + 18, CLR_DARKBLUE, CLR_DARKBLUE);
      End;
  End;
End;

{ petite icone (16 x 16) d'une action }
Procedure SmallIcon(Hps, Kind, X, Y : LongInt);
Begin
  Case Kind Of
    K_LOCK :
      Begin
        { cadenas }
        GBox(Hps, X + 5, Y + 9, X + 10, Y + 14, CLR_DARKGRAY, DRO_OUTLINE);
        FBox(Hps, X + 3, Y + 2, X + 12, Y + 9, CLR_YELLOW, CLR_BROWN);
        GBox(Hps, X + 7, Y + 4, X + 8, Y + 6, CLR_BLACK, DRO_FILL);
      End;
    K_FIND :
      Begin
        { loupe }
        FBox(Hps, X + 2, Y + 7, X + 10, Y + 14, CLR_CYAN, CLR_BLACK);
        GLn(Hps, X + 10, Y + 7, X + 14, Y + 2, CLR_BLACK);
        GLn(Hps, X + 11, Y + 7, X + 15, Y + 2, CLR_BLACK);
      End;
    K_SHUT :
      Begin
        FBox(Hps, X + 2, Y + 2, X + 13, Y + 13, CLR_RED, CLR_DARKRED);
        GBox(Hps, X + 7, Y + 6, X + 8, Y + 12, CLR_WHITE, DRO_FILL);
      End;
    K_WINLIST :
      Begin
        FBox(Hps, X + 1, Y + 6, X + 9, Y + 14, CLR_PALEGRAY, CLR_BLACK);
        FBox(Hps, X + 6, Y + 1, X + 14, Y + 9, CLR_WHITE, CLR_BLACK);
        GLn(Hps, X + 7, Y + 8, X + 13, Y + 8, CLR_DARKBLUE);
      End;
  End;
End;

Function SmallKind(K : LongInt) : LongInt;
Begin
  Case K Of
    0 : SmallKind := K_LOCK;
    1 : SmallKind := K_FIND;
    2 : SmallKind := K_SHUT;
  Else
    SmallKind := K_WINLIST;
  End;
End;

Function SmallName(K : LongInt) : String;
Begin
  Case K Of
    0 : SmallName := 'Verrouiller';
    1 : SmallName := 'Rechercher';
    2 : SmallName := 'Arr'#136't';
  Else
    SmallName := 'Liste des fen'#136'tres';
  End;
End;

{ boutons de la barre : 0..3 actions ; 100 + r : objet r ; 200 + r : tiroir r }
Procedure SmallRect(K : LongInt; Var X1, Y1, X2, Y2 : LongInt);
Begin
  X1 := Pad + (K Mod 2) * (SmW + 1);
  If K < 2 Then Y1 := Pad + SmH + 1 Else Y1 := Pad;
  X2 := X1 + SmW - 1; Y2 := Y1 + SmH - 1;
End;

Procedure ObjRect(R : LongInt; Var X1, Y1, X2, Y2 : LongInt);
Begin
  X1 := ObjX0 + R * (BtnW + 4);
  Y1 := Pad; X2 := X1 + BtnW - 1; Y2 := Y1 + BtnH - 1;
End;

Procedure ArrRect(R : LongInt; Var X1, Y1, X2, Y2 : LongInt);
Begin
  ObjRect(R, X1, Y1, X2, Y2);
  Y1 := Pad + BtnH + 1; Y2 := Y1 + ArrH - 1;
End;

Function HitBar(X, Y : LongInt) : LongInt;
Var K, X1, Y1, X2, Y2, R : LongInt;
Begin
  R := -1;
  For K := 0 To 3 Do
  Begin
    SmallRect(K, X1, Y1, X2, Y2);
    If (X >= X1) And (X <= X2) And (Y >= Y1) And (Y <= Y2) Then R := K;
  End;
  For K := 0 To BarCount - 1 Do
  Begin
    ObjRect(K, X1, Y1, X2, Y2);
    If (X >= X1) And (X <= X2) And (Y >= Y1) And (Y <= Y2) Then R := 100 + K;
    ArrRect(K, X1, Y1, X2, Y2);
    { la fleche s'etend jusqu'au bord de la barre }
    If (X >= X1) And (X <= X2) And (Y >= Y1) And (Y <= Y2 + Pad) Then R := 200 + K;
  End;
  HitBar := R;
End;

Procedure PaintBar(H : LongInt);
Var Hps, K, X1, Y1, X2, Y2, O, N, Cx : LongInt; Rc : Array[0..3] Of LongInt; Dn : Boolean;
Begin
  Hps := WinBeginPaint(H, 0, LongInt(@Rc));
  Dummy := WinQueryWindowRect(H, LongInt(@Rc));
  Dummy := WinFillRect(Hps, LongInt(@Rc), CLR_PALEGRAY);
  Bevel(Hps, 0, 0, Rc[2] - 1, Rc[3] - 1, False);
  Bevel(Hps, 1, 1, Rc[2] - 2, Rc[3] - 2, False);
  For K := 0 To 3 Do
  Begin
    SmallRect(K, X1, Y1, X2, Y2);
    Dn := (Pressed = K) And (PressArr = 0);
    Bevel(Hps, X1, Y1, X2, Y2, Dn);
    If Focus = K Then GBox(Hps, X1 + 1, Y1 + 1, X2 - 1, Y2 - 1, CLR_DARKBLUE, DRO_OUTLINE);
    SmallIcon(Hps, SmallKind(K), X1 + 3, Y1 + 3);
  End;
  GLn(Hps, ObjX0 - 5, Pad, ObjX0 - 5, Rc[3] - Pad - 1, CLR_DARKGRAY);
  GLn(Hps, ObjX0 - 4, Pad, ObjX0 - 4, Rc[3] - Pad - 1, CLR_WHITE);
  N := BarCount;
  For K := 0 To N - 1 Do
  Begin
    O := BarObj(K);
    ObjRect(K, X1, Y1, X2, Y2);
    Bevel(Hps, X1, Y1, X2, Y2, Pressed = 100 + K);
    If Focus = 100 + K Then GBox(Hps, X1 + 1, Y1 + 1, X2 - 1, Y2 - 1, CLR_DARKBLUE, DRO_OUTLINE);
    BigIcon(Hps, Ob(O)^.Kind, Ob(O)^.Path, X1 + 6, Y1 + 8);
    { tiroir : fleche vers le haut (vers le bas s'il est ouvert) }
    ArrRect(K, X1, Y1, X2, Y2);
    Bevel(Hps, X1, Y1, X2, Y2, (Pressed = 200 + K) Or (DrwOf = O));
    Cx := (X1 + X2) Div 2;
    If DrwCount(O) > 0 Then
    Begin
      If DrwOf = O Then
      Begin
        GLn(Hps, Cx - 4, Y1 + 6, Cx + 4, Y1 + 6, CLR_BLACK);
        GLn(Hps, Cx - 3, Y1 + 5, Cx + 3, Y1 + 5, CLR_BLACK);
        GLn(Hps, Cx - 2, Y1 + 4, Cx + 2, Y1 + 4, CLR_BLACK);
        GLn(Hps, Cx - 1, Y1 + 3, Cx + 1, Y1 + 3, CLR_BLACK);
      End
      Else
      Begin
        GLn(Hps, Cx - 4, Y1 + 3, Cx + 4, Y1 + 3, CLR_BLACK);
        GLn(Hps, Cx - 3, Y1 + 4, Cx + 3, Y1 + 4, CLR_BLACK);
        GLn(Hps, Cx - 2, Y1 + 5, Cx + 2, Y1 + 5, CLR_BLACK);
        GLn(Hps, Cx - 1, Y1 + 6, Cx + 1, Y1 + 6, CLR_BLACK);
      End;
    End;
  End;
  Dummy := WinEndPaint(Hps);
End;

{ ==================================================================== }
{ Demandes au bureau (PMSHELL)                                          }
{ ==================================================================== }

Procedure Request(S : String);
Var Hd, N : LongInt;
Begin
  Hd := ValI(PrfGet('PMSHELL', 'HWND'), 0);
  N := ValI(PrfGet('PMSHELL', 'REQSEQ'), 0) + 1;
  If N > 9999 Then N := 1;
  PrfPut('PMSHELL', 'REQSEQ', IStr(N));
  PrfPut('PMSHELL', 'REQ' + IStr(N), S);
  If (Hd = 0) Or (WinPostMsg(Hd, WM_REQUEST, N, 0) = 0) Then
  Begin
    PrfDel('PMSHELL', 'REQ' + IStr(N));
    ShowMsg('Le bureau (PMSHELL) ne r'#130'pond pas.', 'LaunchPad', MB_OK Or MB_ERROR);
  End;
End;

{ ==================================================================== }
{ Bulle d'aide                                                          }
{ ==================================================================== }

Function HoverName(Hv : LongInt) : String;
Begin
  If Hv < 0 Then HoverName := ''
  Else If Hv < 4 Then HoverName := SmallName(Hv)
  Else If (Hv >= 100) And (Hv < 200) And (BarObj(Hv - 100) >= 0) Then HoverName := Ob(BarObj(Hv - 100))^.Name
  Else If (Hv >= 200) And (BarObj(Hv - 200) >= 0) And (DrwCount(BarObj(Hv - 200)) > 0) Then
    HoverName := 'Tiroir : ' + Ob(BarObj(Hv - 200))^.Name
  Else HoverName := '';
End;

Procedure HideTip;
Begin
  If TipShown <> 0 Then Dummy := WinSetWindowPos(TipHw, 0, 0, 0, 0, 0, SWP_HIDE);
  TipShown := 0;
End;

Procedure ShowTip;
Var S : String; X1, Y1, X2, Y2, W, X, Y : LongInt;
Begin
  S := HoverName(Hover);
  If S = '' Then Exit;
  If Hover < 4 Then SmallRect(Hover, X1, Y1, X2, Y2)
  Else If Hover < 200 Then ObjRect(Hover - 100, X1, Y1, X2, Y2)
  Else ArrRect(Hover - 200, X1, Y1, X2, Y2);
  W := Length(S) * 8 + 8;
  X := MaxI(0, MinI(ScrW - W, BarX + X1));
  Y := BarY + BarH + 2;
  If Y + 20 > ScrH Then Y := BarY - 22;
  Dummy := WinSetWindowText(TipHw, Z(S));
  Dummy := WinSetWindowPos(TipHw, HWND_TOP, X, Y, W, 20, SWP_MOVE Or SWP_SIZE Or SWP_SHOW Or SWP_ZORDER);
  Dummy := WinInvalidateRect(TipHw, 0, 1);
  TipShown := 1;
End;

Function TipProc(H, Msg, Mp1, Mp2 : LongInt) : LongInt;
Var Hps : LongInt; Rc : Array[0..3] Of LongInt; B : Array[0..127] Of Byte;
Begin
  TipProc := 0;
  If Msg = WM_PAINT Then
  Begin
    Hps := WinBeginPaint(H, 0, LongInt(@Rc));
    Dummy := WinQueryWindowRect(H, LongInt(@Rc));
    Dummy := WinFillRect(Hps, LongInt(@Rc), CLR_YELLOW);
    GBox(Hps, 0, 0, Rc[2] - 1, Rc[3] - 1, CLR_BLACK, DRO_OUTLINE);
    B[0] := 0;
    Dummy := WinQueryWindowText(H, 120, LongInt(@B));
    GText(Hps, 4, 2, GetZ(LongInt(@B)), CLR_BLACK, CLR_YELLOW);
    Dummy := WinEndPaint(Hps);
  End
  Else TipProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
End;

{ ==================================================================== }
{ Tiroirs                                                               }
{ ==================================================================== }

Procedure CloseDrawer;
Begin
  If DrwHw <> 0 Then
  Begin
    Dummy := WinDestroyWindow(DrwHw);
    DrwHw := 0;
  End;
  DrwOf := -1;
  Dummy := WinInvalidateRect(BarHw, 0, 1);
End;

Procedure OpenDrawer(R : LongInt);
Var O, N, X1, Y1, X2, Y2, X, Y, Hh : LongInt;
Begin
  O := BarObj(R);
  If O < 0 Then Exit;
  If DrwOf = O Then
  Begin
    CloseDrawer;
    Exit;
  End;
  CloseDrawer;
  N := DrwCount(O);
  If N = 0 Then Exit;
  HideTip;
  ArrRect(R, X1, Y1, X2, Y2);
  Hh := N * DrwRowH + 6;
  X := MaxI(0, MinI(ScrW - DrwW, BarX + X1));
  Y := BarY + BarH;
  If Y + Hh > ScrH Then Y := MaxI(0, BarY - Hh);
  DrwOf := O;
  DrwHw := WinCreateWindow(HWND_DESKTOP, Z('LPDrawer'), Z2(Ob(O)^.Name), WS_VISIBLE, X, Y, DrwW, Hh, 0, HWND_TOP, 2, 0, 0);
  Dummy := WinInvalidateRect(BarHw, 0, 1);
End;

{ rang d'un objet du tiroir sous le point }
Function HitDrawer(Y : LongInt) : LongInt;
Var N, R : LongInt;
Begin
  N := DrwCount(DrwOf);
  R := (N * DrwRowH + 3 - Y) Div DrwRowH;
  If (Y < 3) Or (R < 0) Or (R >= N) Then R := -1;
  HitDrawer := R;
End;

Procedure RunObj(O : LongInt); Forward;

Function DrawerProc(H, Msg, Mp1, Mp2 : LongInt) : LongInt;
Var Hps, K, N, O, Y, R : LongInt; Rc : Array[0..3] Of LongInt;
Begin
  DrawerProc := 0;
  Case Msg Of
    WM_PAINT :
      Begin
        Hps := WinBeginPaint(H, 0, LongInt(@Rc));
        Dummy := WinQueryWindowRect(H, LongInt(@Rc));
        Dummy := WinFillRect(Hps, LongInt(@Rc), CLR_PALEGRAY);
        Bevel(Hps, 0, 0, Rc[2] - 1, Rc[3] - 1, False);
        If DrwOf >= 0 Then
        Begin
          N := DrwCount(DrwOf);
          For K := 0 To N - 1 Do
          Begin
            O := DrwObj(DrwOf, K);
            Y := Rc[3] - 3 - (K + 1) * DrwRowH;
            If Pressed = 300 + K Then Bevel(Hps, 2, Y, Rc[2] - 3, Y + DrwRowH - 1, True);
            BigIcon(Hps, Ob(O)^.Kind, Ob(O)^.Path, 4, Y + 2);
            GText(Hps, 40, Y + 10, Copy(Tr(Ob(O)^.Name), 1, 18), CLR_BLACK, CLR_PALEGRAY);
          End;
        End;
        Dummy := WinEndPaint(Hps);
      End;
    WM_BUTTON1DOWN :
      Begin
        Pressed := 300 + HitDrawer(S16(Mp1 Shr 16));
        Dummy := WinInvalidateRect(H, 0, 1);
        DrawerProc := 1;
      End;
    WM_BUTTON1UP :
      Begin
        R := HitDrawer(S16(Mp1 Shr 16));
        K := Pressed;
        Pressed := -1;
        Dummy := WinInvalidateRect(H, 0, 1);
        If (R >= 0) And (K = 300 + R) And (DrwOf >= 0) Then
        Begin
          O := DrwObj(DrwOf, R);
          CloseDrawer;
          RunObj(O);
        End;
        DrawerProc := 1;
      End;
    WM_BUTTON2DOWN : DrawerProc := 1;
    WM_BUTTON2UP :
      Begin
        { retirer un objet du tiroir }
        R := HitDrawer(S16(Mp1 Shr 16));
        If (R >= 0) And (DrwOf >= 0) Then
        Begin
          O := DrwObj(DrwOf, R);
          If WinMessageBox(HWND_DESKTOP, HWND_DESKTOP, Z('Retirer "' + Ob(O)^.Name + '" du tiroir ?'),
                           Z2('LaunchPad'), 0, MB_YESNO Or MB_QUERY Or MB_MOVEABLE) = MBID_YES Then
          Begin
            Ob(O)^.Use := 0;
            SaveObjs;
            CloseDrawer;
          End;
        End;
        DrawerProc := 1;
      End;
    WM_CHAR :
      If ((Lo16(Mp1) And KC_KEYUP) = 0) And ((Lo16(Mp1) And KC_VIRTUALKEY) <> 0) And (Hi16(Mp2) = VK_ESC) Then
        CloseDrawer
      Else DrawerProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
  Else
    DrawerProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
  End;
End;

{ ==================================================================== }
{ Verrouillage de l'ecran                                               }
{ ==================================================================== }

Procedure Unlock;
Begin
  Dummy := WinStopTimer(Hab, LockHw, 2);
  Dummy := WinSetSysModalWindow(HWND_DESKTOP, 0);
  Dummy := WinSetCapture(HWND_DESKTOP, 0);
  Dummy := WinDestroyWindow(LockHw);
  LockHw := 0;
  Dummy := WinInvalidateRect(HWND_DESKTOP, 0, 1);
End;

Procedure Lockup;
Begin
  If LockHw <> 0 Then Exit;
  CloseDrawer;
  HideTip;
  LockPw := PrfGet('LAUNCHPAD', 'MOTDEPASSE');
  LockTyped := ''; LockTick := 0; LockBad := 0;
  LockX := (ScrW - 256) Div 2; LockY := (ScrH - 96) Div 2;
  LockHw := WinCreateWindow(HWND_DESKTOP, Z('LPLock'), Z2(Tr('Verrouillage')), WS_VISIBLE, 0, 0, ScrW, ScrH, 0, HWND_TOP,
                            3, 0, 0);
  If LockHw = 0 Then Exit;
  Dummy := WinSetActiveWindow(HWND_DESKTOP, LockHw);
  Dummy := WinSetFocus(HWND_DESKTOP, LockHw);
  Dummy := WinSetCapture(HWND_DESKTOP, LockHw);
  Dummy := WinSetSysModalWindow(HWND_DESKTOP, LockHw);
  Dummy := WinStartTimer(Hab, LockHw, 2, 250);
End;

Function LockProc(H, Msg, Mp1, Mp2 : LongInt) : LongInt;
Var Hps, Fl, Ch, Vk, K : LongInt; Rc : Array[0..3] Of LongInt; S : String;
Begin
  LockProc := 0;
  Case Msg Of
    WM_PAINT :
      Begin
        Hps := WinBeginPaint(H, 0, LongInt(@Rc));
        Dummy := WinQueryWindowRect(H, LongInt(@Rc));
        Dummy := WinFillRect(Hps, LongInt(@Rc), CLR_BLACK);
        FBox(Hps, LockX, LockY, LockX + 255, LockY + 95, CLR_DARKBLUE, CLR_WHITE);
        GText(Hps, LockX + 16, LockY + 70, 'OS/2 - syst'#138'me verrouill'#130, CLR_WHITE, CLR_DARKBLUE);
        If LockPw = '' Then GText(Hps, LockX + 16, LockY + 40, 'Entr'#130'e : d'#130'verrouiller', CLR_YELLOW, CLR_DARKBLUE)
        Else
        Begin
          GText(Hps, LockX + 16, LockY + 44, 'Mot de passe, puis Entr'#130'e :', CLR_YELLOW, CLR_DARKBLUE);
          S := '';
          For K := 1 To MinI(Length(LockTyped), 26) Do S := S + '*';
          FBox(Hps, LockX + 16, LockY + 22, LockX + 239, LockY + 39, CLR_WHITE, CLR_BLACK);
          GText(Hps, LockX + 20, LockY + 23, S, CLR_BLACK, CLR_WHITE);
        End;
        If LockBad <> 0 Then GText(Hps, LockX + 16, LockY + 4, 'Mot de passe incorrect', CLR_RED, CLR_DARKBLUE);
        Dummy := WinEndPaint(Hps);
      End;
    WM_TIMER :
      Begin
        { le verrouillage garde le focus ; le cadre se deplace (economiseur) }
        Inc(LockTick);
        If WinQueryFocus(HWND_DESKTOP) <> H Then Dummy := WinSetFocus(HWND_DESKTOP, H);
        If LockTick Mod 40 = 0 Then
        Begin
          LockX := (LockX * 7 + 61) Mod MaxI(1, ScrW - 256);
          LockY := (LockY * 5 + 37) Mod MaxI(1, ScrH - 96);
          Dummy := WinInvalidateRect(H, 0, 1);
        End;
      End;
    WM_CHAR :
      Begin
        Fl := Lo16(Mp1); Ch := Lo16(Mp2); Vk := Hi16(Mp2);
        LockProc := 1;
        If (Fl And KC_KEYUP) <> 0 Then Exit;
        If ((Fl And KC_VIRTUALKEY) <> 0) And ((Vk = VK_ENTER) Or (Vk = VK_NEWLINE)) Then
        Begin
          If (LockPw = '') Or (LockTyped = LockPw) Then Unlock
          Else
          Begin
            LockBad := 1; LockTyped := '';
            Dummy := WinAlarm(HWND_DESKTOP, 2);
            Dummy := WinInvalidateRect(H, 0, 1);
          End;
        End
        Else If ((Fl And KC_VIRTUALKEY) <> 0) And (Vk = VK_BACKSPACE) Then
        Begin
          If LockTyped <> '' Then LockTyped := Copy(LockTyped, 1, Length(LockTyped) - 1);
          Dummy := WinInvalidateRect(H, 0, 1);
        End
        Else If ((Fl And KC_CHAR) <> 0) And (Ch >= 32) And (Ch < 256) And (Length(LockTyped) < 60) Then
        Begin
          LockTyped := LockTyped + Chr(Ch);
          LockBad := 0;
          Dummy := WinInvalidateRect(H, 0, 1);
        End;
      End;
    WM_BUTTON1DOWN, WM_BUTTON1UP, WM_BUTTON2DOWN, WM_BUTTON2UP, WM_BUTTON1DBLCLK : LockProc := 1;
    WM_CLOSE : LockProc := 0;
  Else
    LockProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
  End;
End;

{ ==================================================================== }
{ Recherche de fichiers                                                 }
{ ==================================================================== }

{ masque avec * et ? (majuscules) }
Function Match(P, S : String) : Boolean;
Var Ip, Si, Star, Mark : LongInt;
Begin
  Ip := 1; Si := 1; Star := 0; Mark := 0;
  While Si <= Length(S) Do
  Begin
    If (Ip <= Length(P)) And ((P[Ip] = '?') Or (P[Ip] = S[Si])) Then
    Begin
      Inc(Ip); Inc(Si);
    End
    Else If (Ip <= Length(P)) And (P[Ip] = '*') Then
    Begin
      Star := Ip; Mark := Si; Inc(Ip);
    End
    Else If Star > 0 Then
    Begin
      Ip := Star + 1; Inc(Mark); Si := Mark;
    End
    Else
    Begin
      Match := False;
      Exit;
    End;
  End;
  While (Ip <= Length(P)) And (P[Ip] = '*') Do Inc(Ip);
  Match := Ip > Length(P);
End;

Procedure SetStatus(S : String);
Begin
  If FindSt <> 0 Then Dummy := WinSetWindowText(FindSt, Z(S));
End;

Procedure PushDir(S : String);
Begin
  If StkN >= StkCap Then Grow(StkBuf, StkCap, SizeOf(TPath));
  StkAt(StkN)^ := S;
  Inc(StkN);
End;

Procedure AddResult(S : String);
Var B : Array[0..259] Of Byte;
Begin
  If ResN >= ResCap Then Grow(ResBuf, ResCap, SizeOf(TPath));
  ResAt(ResN)^ := S;
  Inc(ResN);
  PutZ(LongInt(@B), S);
  Dummy := WinSendMsg(FindLb, LM_INSERTITEM, -1, LongInt(@B));
End;

Procedure StopSearch;
Begin
  If Searching <> 0 Then Dummy := WinStopTimer(Hab, FindCl, 3);
  Searching := 0;
  SetStatus(IStr(ResN) + ' objet(s) trouve(s) (' + IStr(Scanned) + ' r'#130'pertoire(s) parcouru(s)).');
End;

Procedure StartSearch;
Var B : Array[0..259] Of Byte; D, L, Drv : LongInt;
Begin
  B[0] := 0;
  Dummy := WinQueryWindowText(FindEf, 250, LongInt(@B));
  Mask := UpStr(GetZ(LongInt(@B)));
  If Mask = '' Then Mask := '*';
  If (Pos('*', Mask) = 0) And (Pos('?', Mask) = 0) Then Mask := '*' + Mask + '*';
  Dummy := WinSendMsg(FindLb, LM_DELETEALL, 0, 0);
  StkN := 0; ResN := 0; Scanned := 0;
  D := 0; L := 0;
  Dummy := DosQueryCurrentDisk(LongInt(@D), LongInt(@L));
  If L = 0 Then L := 4;
  For Drv := 25 DownTo 2 Do
    If (L Shr Drv) And 1 <> 0 Then PushDir(Chr(65 + Drv) + ':\');
  Searching := 1;
  SetStatus('Recherche de ' + Mask + '...');
  Dummy := WinStartTimer(Hab, FindCl, 3, 30);
End;

{ un repertoire de la pile }
Procedure SearchStep;
Var H, N, A, Rc, K, Off : LongInt; Dir, S : String;
Begin
  If StkN = 0 Then
  Begin
    StopSearch;
    Exit;
  End;
  Dec(StkN);
  Dir := StkAt(StkN)^;
  Inc(Scanned);
  H := -1; N := 1;
  Rc := DosFindFirst(Z(Dir + '*.*'), LongInt(@H), $37, LongInt(@FindBuf), 4096, LongInt(@N), 1);
  While (Rc = 0) And (N > 0) Do
  Begin
    Off := 0;
    While N > 0 Do
    Begin
      A := RdL(LongInt(@FindBuf) + Off + 24);
      S := '';
      For K := 0 To RdB(LongInt(@FindBuf) + Off + 28) - 1 Do S := S + Chr(RdB(LongInt(@FindBuf) + Off + 29 + K));
      If (S <> '.') And (S <> '..') Then
      Begin
        If Match(Mask, UpStr(S)) Then
        Begin
          If (A And $10) <> 0 Then AddResult(Dir + S + '\') Else AddResult(Dir + S);
        End;
        If ((A And $10) <> 0) And (Length(Dir) + Length(S) < 120) Then PushDir(Dir + S + '\');
      End;
      Dec(N);
      If RdL(LongInt(@FindBuf) + Off) = 0 Then N := 0
      Else Off := Off + RdL(LongInt(@FindBuf) + Off);
    End;
    N := 1;
    Rc := DosFindNext(H, LongInt(@FindBuf), 4096, LongInt(@N));
  End;
  If H <> -1 Then Dummy := DosFindClose(H);
  SetStatus('Recherche : ' + Dir + ' (' + IStr(ResN) + ')');
End;

Procedure OpenResult;
Var Sel, K : LongInt; S : String;
Begin
  Sel := WinSendMsg(FindLb, LM_QUERYSELECTION, -1, 0);
  If (Sel < 0) Or (Sel >= ResN) Then Exit;
  S := ResAt(Sel)^;
  K := KindOfTarget(S);
  Case K Of
    K_FOLDER : Request('OPEN ' + S);
    K_PROG : Request('RUN ' + S);
    K_BATCH : Request('BATCH ' + S);
  Else
    Request('VIEW ' + S);
  End;
End;

Procedure OpenFind;
Var Fl : LongInt;
Begin
  If FindFr <> 0 Then
  Begin
    Dummy := WinSetWindowPos(FindFr, HWND_TOP, 0, 0, 0, 0, SWP_ZORDER Or SWP_SHOW Or SWP_ACTIVATE);
    Dummy := WinSetFocus(HWND_DESKTOP, FindEf);
    Exit;
  End;
  Fl := FCF_TITLEBAR Or FCF_SYSMENU Or FCF_SIZEBORDER;
  FindCl := 0;
  FindFr := WinCreateStdWindow(HWND_DESKTOP, 0, LongInt(@Fl), Z('LPFind'), Z2(Tr('Rechercher des objets')), 0, 0, 0,
                               LongInt(@FindCl));
  If FindFr = 0 Then Exit;
  Dummy := WinSetWindowPos(FindFr, HWND_TOP, (ScrW - 420) Div 2, (ScrH - 300) Div 2 + 40, 420, 300,
                           SWP_SIZE Or SWP_MOVE Or SWP_SHOW Or SWP_ZORDER Or SWP_ACTIVATE);
  Dummy := WinSetActiveWindow(HWND_DESKTOP, FindFr);
  Dummy := WinSetFocus(HWND_DESKTOP, FindEf);
End;

Procedure FindLayout(Cx, Cy : LongInt);
Begin
  If FindLbl <> 0 Then Dummy := WinSetWindowPos(FindLbl, 0, 8, Cy - 24, 52, 18, SWP_MOVE Or SWP_SIZE);
  Dummy := WinSetWindowPos(FindEf, 0, 64, Cy - 24, MaxI(40, Cx - 176), 18, SWP_MOVE Or SWP_SIZE);
  Dummy := WinSetWindowPos(FindGo, 0, Cx - 104, Cy - 26, 96, 22, SWP_MOVE Or SWP_SIZE);
  Dummy := WinSetWindowPos(FindLb, 0, 8, 26, MaxI(40, Cx - 16), MaxI(20, Cy - 58), SWP_MOVE Or SWP_SIZE);
  Dummy := WinSetWindowPos(FindSt, 0, 8, 4, MaxI(40, Cx - 16), 18, SWP_MOVE Or SWP_SIZE);
End;

Function FindProc(H, Msg, Mp1, Mp2 : LongInt) : LongInt;
Var Fl, Vk : LongInt;
Begin
  FindProc := 0;
  Case Msg Of
    WM_CREATE :
      Begin
        FindCl := H;
        FindLbl := WinCreateWindow(H, WC_STATIC, Z(Tr('Nom :')), WS_VISIBLE Or SS_TEXT, 8, 200, 52, 18, H, HWND_TOP, 14, 0, 0);
        FindEf := WinCreateWindow(H, WC_ENTRYFIELD, Z('*.EXE'), WS_VISIBLE Or WS_TABSTOP Or ES_AUTOSCROLL Or ES_MARGIN,
                                  64, 200, 200, 18, H, HWND_TOP, ID_EF, 0, 0);
        Dummy := WinSendMsg(FindEf, EM_SETTEXTLIMIT, 120, 0);
        FindGo := WinCreateWindow(H, WC_BUTTON, Z(Tr('Rechercher')), WS_VISIBLE Or WS_TABSTOP Or BS_PUSHBUTTON Or BS_DEFAULT,
                                  300, 200, 96, 22, H, HWND_TOP, ID_GO, 0, 0);
        FindLb := WinCreateWindow(H, WC_LISTBOX, 0, WS_VISIBLE Or WS_TABSTOP, 8, 26, 380, 160, H, HWND_TOP, ID_LIST, 0, 0);
        FindSt := WinCreateWindow(H, WC_STATIC, Z(Tr('Masque : * et ? (exemple : *.CMD)')), WS_VISIBLE Or SS_TEXT,
                                  8, 4, 380, 18, H, HWND_TOP, ID_STAT, 0, 0);
      End;
    WM_SIZE : FindLayout(Lo16(Mp2), Hi16(Mp2));
    WM_COMMAND :
      If Lo16(Mp1) = ID_GO Then
      Begin
        If Searching <> 0 Then StopSearch Else StartSearch;
      End;
    WM_CONTROL :
      If (Lo16(Mp1) = ID_LIST) And (Hi16(Mp1) = LN_ENTER) Then OpenResult;
    WM_TIMER :
      If (Lo16(Mp1) = 3) And (Searching <> 0) Then
      Begin
        SearchStep;
        If Searching <> 0 Then SearchStep;
      End;
    WM_CHAR :
      Begin
        Fl := Lo16(Mp1); Vk := Hi16(Mp2);
        If ((Fl And KC_KEYUP) = 0) And ((Fl And KC_VIRTUALKEY) <> 0) And ((Vk = VK_ENTER) Or (Vk = VK_NEWLINE)) Then
          StartSearch
        Else If ((Fl And KC_KEYUP) = 0) And ((Fl And KC_VIRTUALKEY) <> 0) And (Vk = VK_ESC) Then
          Dummy := WinPostMsg(H, WM_CLOSE, 0, 0)
        Else FindProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
      End;
    WM_CLOSE :
      Begin
        If Searching <> 0 Then StopSearch;
        Dummy := WinDestroyWindow(FindFr);
        FindFr := 0; FindCl := 0; FindEf := 0; FindLb := 0; FindSt := 0; FindGo := 0; FindLbl := 0;
      End;
  Else
    FindProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
  End;
End;

{ ==================================================================== }
{ Saisie d'un texte (ajout d'un objet, mot de passe, impression)        }
{ ==================================================================== }

Procedure AskText(Mode, Parent : LongInt; Title, Prompt, Default : String);
Var Fl : LongInt;
Begin
  If InFr <> 0 Then Dummy := WinDestroyWindow(InFr);
  InMode := Mode; InParent := Parent; InTitle := Title; InPrompt := Prompt;
  Title := Tr(Title);
  Fl := FCF_TITLEBAR Or FCF_SYSMENU Or FCF_DLGBORDER;
  InCl := 0;
  InFr := WinCreateStdWindow(HWND_DESKTOP, 0, LongInt(@Fl), Z('LPInput'), Z2(Title), 0, 0, 0, LongInt(@InCl));
  If InFr = 0 Then Exit;
  Dummy := WinSetWindowText(InEf, Z(Default));
  Dummy := WinSetWindowPos(InFr, HWND_TOP, (ScrW - 400) Div 2, (ScrH - 120) Div 2, 400, 120,
                           SWP_SIZE Or SWP_MOVE Or SWP_SHOW Or SWP_ZORDER Or SWP_ACTIVATE);
  Dummy := WinSetActiveWindow(HWND_DESKTOP, InFr);
  Dummy := WinSetFocus(HWND_DESKTOP, InEf);
End;

Procedure CloseInput;
Begin
  If InFr <> 0 Then Dummy := WinDestroyWindow(InFr);
  InFr := 0; InCl := 0; InEf := 0;
End;

Procedure RefreshJobs; Forward;

Procedure InputDone;
Var B : Array[0..259] Of Byte; S : String; K, Rc, Id : LongInt;
Begin
  B[0] := 0;
  Dummy := WinQueryWindowText(InEf, 250, LongInt(@B));
  S := GetZ(LongInt(@B));
  K := InMode;
  CloseInput;
  Case K Of
    IN_ADD :
      If S <> '' Then
      Begin
        S := UpStr(S);
        If (Length(S) >= 2) And (S[2] = ':') And (Length(S) = 2) Then S := S + '\';
        If (S[Length(S)] <> '\') And (DosQueryPathInfo(Z(S), 1, LongInt(@InfoBuf), 64) = 0) And
           ((RdL(LongInt(@InfoBuf) + 20) And $10) <> 0) Then S := S + '\';
        If Not FileExists(S) And Not ((Length(S) = 3) And (S[2] = ':')) Then
          ShowMsg('SYS0002: Le fichier ' + S + ' est introuvable.', 'LaunchPad', MB_OK Or MB_ERROR)
        Else
        Begin
          Dummy := NewObj(KindOfTarget(S), InParent, BaseName(S), S);
          If BaseName(S) = '' Then Ob(ObjCap - 1)^.Name := S;
          SaveObjs;
          CloseDrawer;
          Dummy := WinSendMsg(BarHw, WM_USER + 2, 0, 0);
        End;
      End;
    IN_PASSWORD :
      Begin
        If S = '' Then PrfDel('LAUNCHPAD', 'MOTDEPASSE') Else PrfPut('LAUNCHPAD', 'MOTDEPASSE', S);
        If S = '' Then ShowMsg('Verrouillage sans mot de passe.', 'LaunchPad', MB_OK Or MB_INFORMATION)
        Else ShowMsg('Mot de passe de verrouillage enregistr'#130'.', 'LaunchPad', MB_OK Or MB_INFORMATION);
      End;
    IN_PRINT :
      If S <> '' Then
      Begin
        Id := 0;
        PutZ(LongInt(@B), S);
        Rc := SplQmWriteFile(Z(''), LongInt(@B), 0, LongInt(@Id));
        If Rc <> 0 Then ShowMsg('Impression de ' + S + ' impossible (erreur ' + IStr(Rc) + ').', 'Imprimante',
                                MB_OK Or MB_ERROR)
        Else ShowMsg(S + ' : travail ' + IStr(Id) + ' envoye a l''imprimante.', 'Imprimante', MB_OK Or MB_INFORMATION);
        RefreshJobs;
      End;
  End;
End;

Function InputProc(H, Msg, Mp1, Mp2 : LongInt) : LongInt;
Var Fl, Vk, Hps : LongInt; Rc : Array[0..3] Of LongInt;
Begin
  InputProc := 0;
  Case Msg Of
    WM_CREATE :
      Begin
        InCl := H;
        InEf := WinCreateWindow(H, WC_ENTRYFIELD, 0, WS_VISIBLE Or WS_TABSTOP Or ES_AUTOSCROLL Or ES_MARGIN,
                                8, 40, 376, 18, H, HWND_TOP, ID_EF, 0, 0);
        Dummy := WinSendMsg(InEf, EM_SETTEXTLIMIT, 120, 0);
        Dummy := WinCreateWindow(H, WC_BUTTON, Z('OK'), WS_VISIBLE Or WS_TABSTOP Or BS_PUSHBUTTON Or BS_DEFAULT,
                                 8, 6, 80, 22, H, HWND_TOP, ID_OK, 0, 0);
        Dummy := WinCreateWindow(H, WC_BUTTON, Z(Tr('Annuler')), WS_VISIBLE Or WS_TABSTOP Or BS_PUSHBUTTON,
                                 96, 6, 80, 22, H, HWND_TOP, ID_CANCEL, 0, 0);
      End;
    WM_PAINT :
      Begin
        Hps := WinBeginPaint(H, 0, LongInt(@Rc));
        Dummy := WinQueryWindowRect(H, LongInt(@Rc));
        Dummy := WinFillRect(Hps, LongInt(@Rc), CLR_PALEGRAY);
        GText(Hps, 8, Rc[3] - 22, InPrompt, CLR_BLACK, CLR_PALEGRAY);
        Dummy := WinEndPaint(Hps);
      End;
    WM_COMMAND :
      If Lo16(Mp1) = ID_OK Then InputDone
      Else If Lo16(Mp1) = ID_CANCEL Then CloseInput;
    WM_CHAR :
      Begin
        Fl := Lo16(Mp1); Vk := Hi16(Mp2);
        If ((Fl And KC_KEYUP) = 0) And ((Fl And KC_VIRTUALKEY) <> 0) And ((Vk = VK_ENTER) Or (Vk = VK_NEWLINE)) Then
          InputDone
        Else If ((Fl And KC_KEYUP) = 0) And ((Fl And KC_VIRTUALKEY) <> 0) And (Vk = VK_ESC) Then CloseInput
        Else InputProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
      End;
    WM_CLOSE : CloseInput;
  Else
    InputProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
  End;
End;

{ ==================================================================== }
{ Imprimante : file d'attente du spouleur (PMSPL.DLL)                   }
{ ==================================================================== }

{ francais, sinon anglais (textes de la demande 321, sans traduction) }
Function FrEn(F, E : String) : String;
Begin
  If LangTr <= 0 Then FrEn := F Else FrEn := E;
End;

{ imprimante par defaut (PMSPL : SplQmQueryPInfo niveau 3, PRDINFO3) :
  CurName (commentaire, nom du modele), CurPort, CurDrv }
Procedure QueryPrinter;
Var Need : LongInt;
Begin
  CurName := ''; CurPort := ''; CurDrv := '';
  Need := 0;
  If SplQmQueryPInfo(0, 3, LongInt(@InfoBuf), SizeOf(InfoBuf), LongInt(@Need)) = 0 Then
  Begin
    CurPort := GetZ(RdL(LongInt(@InfoBuf) + 8));
    CurName := GetZ(RdL(LongInt(@InfoBuf) + 20));
    CurDrv := GetZ(RdL(LongInt(@InfoBuf) + 24));
  End;
End;

Procedure RefreshJobs;
Var Ret, Tot, Need, K, Rc, St, A : LongInt; B : Array[0..259] Of Byte; S, D : String;
Begin
  If PrnFr = 0 Then Exit;
  Dummy := WinSendMsg(PrnLb, LM_DELETEALL, 0, 0);
  Ret := 0; Tot := 0; Need := 0;
  Rc := SplQmListJobs(0, 2, LongInt(@InfoBuf), SizeOf(InfoBuf), LongInt(@Ret), LongInt(@Tot), LongInt(@Need));
  JobN := 0;
  If (Rc = 0) Or (Ret > 0) Then
    For K := 0 To Ret - 1 Do
      If JobN < 256 Then
      Begin
        A := LongInt(@InfoBuf) + K * 28;
        JobIds[JobN] := RdW(A);
        St := RdW(A + 10);
        D := GetZ(RdL(A + 24));
        If D = '' Then D := '(sans nom)';
        S := IStr(RdW(A)) + '  ' + D + '  ' + IStr(RdL(A + 16)) + ' octets';
        If (St And 3) = 1 Then S := S + '  (suspendu)'
        Else If (St And 3) = 2 Then S := S + '  (impression)';
        PutZ(LongInt(@B), S);
        Dummy := WinSendMsg(PrnLb, LM_INSERTITEM, -1, LongInt(@B));
        Inc(JobN);
      End;
  QueryPrinter;
  If JobN = 0 Then S := Tr('Aucun travail en attente.')
  Else S := IStr(JobN) + ' travail(aux) dans la file d''attente.';
  { modele de l'imprimante : nom du pilote apres le point ("EPSON.Epson
    FX-80" -> Epson FX-80), IBM Null pour IBMNULL }
  D := CurDrv;
  If Pos('.', D) > 0 Then D := Copy(D, Pos('.', D) + 1, 79)
  Else If UpStr(D) = 'IBMNULL' Then D := 'IBM Null';
  If D <> '' Then S := D + ' (' + CurPort + ') - ' + S;
  Dummy := WinSetWindowText(PrnStat, Z(S));
End;

Procedure OpenPrinter;
Var Fl : LongInt;
Begin
  If PrnFr <> 0 Then
  Begin
    Dummy := WinSetWindowPos(PrnFr, HWND_TOP, 0, 0, 0, 0, SWP_ZORDER Or SWP_SHOW Or SWP_ACTIVATE);
    RefreshJobs;
    Exit;
  End;
  Fl := FCF_TITLEBAR Or FCF_SYSMENU Or FCF_SIZEBORDER;
  PrnCl := 0;
  PrnFr := WinCreateStdWindow(HWND_DESKTOP, 0, LongInt(@Fl), Z('LPPrinter'), Z2(Tr('Imprimante - file d''attente')), 0, 0, 0,
                              LongInt(@PrnCl));
  If PrnFr = 0 Then Exit;
  Dummy := WinSetWindowPos(PrnFr, HWND_TOP, (ScrW - 520) Div 2, (ScrH - 260) Div 2 + 30, 520, 260,
                           SWP_SIZE Or SWP_MOVE Or SWP_SHOW Or SWP_ZORDER Or SWP_ACTIVATE);
  Dummy := WinSetActiveWindow(HWND_DESKTOP, PrnFr);
  RefreshJobs;
  Dummy := WinStartTimer(Hab, PrnCl, 4, 2000);
End;

{ ---- choix du modele (pilote) et du port de l'imprimante (demande 321) ---- }

Procedure CloseDriver;
Begin
  If DrvFr <> 0 Then Dummy := WinDestroyWindow(DrvFr);
  DrvFr := 0; DrvCl := 0; DrvLb := 0; DrvPt := 0;
End;

Procedure OpenDriver;
Var Fl : LongInt;
Begin
  If DrvFr <> 0 Then
  Begin
    Dummy := WinSetWindowPos(DrvFr, HWND_TOP, 0, 0, 0, 0, SWP_ZORDER Or SWP_SHOW Or SWP_ACTIVATE);
    Exit;
  End;
  Fl := FCF_TITLEBAR Or FCF_SYSMENU Or FCF_DLGBORDER;
  DrvCl := 0;
  DrvFr := WinCreateStdWindow(HWND_DESKTOP, 0, LongInt(@Fl), Z('LPPrnDrv'),
                              Z2(FrEn('Imprimante - pilote et port', 'Printer - driver and port')), 0, 0, 0, LongInt(@DrvCl));
  If DrvFr = 0 Then Exit;
  Dummy := WinSetWindowPos(DrvFr, HWND_TOP, (ScrW - 480) Div 2, (ScrH - 270) Div 2, 480, 270,
                           SWP_SIZE Or SWP_MOVE Or SWP_SHOW Or SWP_ZORDER Or SWP_ACTIVATE);
  Dummy := WinSetActiveWindow(HWND_DESKTOP, DrvFr);
End;

Procedure DriverDone;
Var M, P, Rc : LongInt; Inf : Array[0..7] Of LongInt; Bp, Bc, Bd : Array[0..63] Of Byte;
Begin
  M := WinSendMsg(DrvLb, LM_QUERYSELECTION, -1, 0);
  P := WinSendMsg(DrvPt, LM_QUERYSELECTION, -1, 0);
  If (M < 0) Or (M >= NDrvModel) Then
  Begin
    CloseDriver;
    Exit;
  End;
  { PRDINFO3 : pszLogAddr (+8), pszComment (+20), pszDrivers (+24) ; un
    pointeur nul garde la valeur }
  FillChar(Inf, SizeOf(Inf), 0);
  If (P >= 0) And (P < NDrvPort) Then
  Begin
    PutZ(LongInt(@Bp), DrvPort[P]);
    Inf[2] := LongInt(@Bp);
  End;
  PutZ(LongInt(@Bc), Copy(DrvName[M], Pos('.', DrvName[M]) + 1, 40));
  If M = 0 Then PutZ(LongInt(@Bc), 'IBM Null');
  PutZ(LongInt(@Bd), DrvName[M]);
  Inf[5] := LongInt(@Bc); Inf[6] := LongInt(@Bd);
  Rc := SplSetDevice(0, 0, 3, LongInt(@Inf), 32, 0);
  CloseDriver;
  If Rc <> 0 Then ShowMsg(FrEn('Changement d''imprimante impossible (erreur ', 'Cannot change the printer (error ') +
                          IStr(Rc) + ').', 'Imprimante', MB_OK Or MB_ERROR);
  RefreshJobs;
End;

Function DriverProc(H, Msg, Mp1, Mp2 : LongInt) : LongInt;
Var K, Hps : LongInt; Rc : Array[0..3] Of LongInt;
Begin
  DriverProc := 0;
  Case Msg Of
    WM_CREATE :
      Begin
        DrvCl := H;
        DrvLb := WinCreateWindow(H, WC_LISTBOX, 0, WS_VISIBLE Or WS_TABSTOP, 8, 40, 330, 170, H, HWND_TOP, ID_DRVLIST, 0, 0);
        DrvPt := WinCreateWindow(H, WC_LISTBOX, 0, WS_VISIBLE Or WS_TABSTOP, 346, 40, 120, 170, H, HWND_TOP, ID_DRVPORT, 0, 0);
        QueryPrinter;
        For K := 0 To NDrvModel - 1 Do
        Begin
          Dummy := WinSendMsg(DrvLb, LM_INSERTITEM, -1, Z(DrvModel[K]));
          If UpStr(DrvName[K]) = UpStr(CurDrv) Then Dummy := WinSendMsg(DrvLb, LM_SELECTITEM, K, 1);
        End;
        For K := 0 To NDrvPort - 1 Do
        Begin
          Dummy := WinSendMsg(DrvPt, LM_INSERTITEM, -1, Z(DrvPort[K]));
          If UpStr(DrvPort[K]) = UpStr(CurPort) Then Dummy := WinSendMsg(DrvPt, LM_SELECTITEM, K, 1);
        End;
        Dummy := WinCreateWindow(H, WC_BUTTON, Z('OK'), WS_VISIBLE Or WS_TABSTOP Or BS_PUSHBUTTON Or BS_DEFAULT,
                                 8, 6, 80, 22, H, HWND_TOP, ID_OK, 0, 0);
        Dummy := WinCreateWindow(H, WC_BUTTON, Z(Tr('Annuler')), WS_VISIBLE Or WS_TABSTOP Or BS_PUSHBUTTON,
                                 96, 6, 80, 22, H, HWND_TOP, ID_CANCEL, 0, 0);
      End;
    WM_PAINT :
      Begin
        Hps := WinBeginPaint(H, 0, LongInt(@Rc));
        Dummy := WinQueryWindowRect(H, LongInt(@Rc));
        Dummy := WinFillRect(Hps, LongInt(@Rc), CLR_PALEGRAY);
        GText(Hps, 8, Rc[3] - 22, FrEn('Mod'#138'le (pilote)', 'Model (driver)'), CLR_BLACK, CLR_PALEGRAY);
        GText(Hps, 346, Rc[3] - 22, 'Port', CLR_BLACK, CLR_PALEGRAY);
        Dummy := WinEndPaint(Hps);
      End;
    WM_COMMAND :
      If Lo16(Mp1) = ID_OK Then DriverDone
      Else If Lo16(Mp1) = ID_CANCEL Then CloseDriver;
    WM_CONTROL :
      If (Lo16(Mp1) = ID_DRVLIST) And (Hi16(Mp1) = LN_ENTER) Then DriverDone;
    WM_CLOSE : CloseDriver;
  Else
    DriverProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
  End;
End;

Procedure ClosePrinter;
Begin
  If PrnFr = 0 Then Exit;
  Dummy := WinStopTimer(Hab, PrnCl, 4);
  Dummy := WinDestroyWindow(PrnFr);
  PrnFr := 0; PrnCl := 0; PrnLb := 0; PrnStat := 0;
End;

Function PrinterProc(H, Msg, Mp1, Mp2 : LongInt) : LongInt;
Var Sel, Cx, Cy, Rc : LongInt;
Begin
  PrinterProc := 0;
  Case Msg Of
    WM_CREATE :
      Begin
        PrnCl := H;
        PrnLb := WinCreateWindow(H, WC_LISTBOX, 0, WS_VISIBLE Or WS_TABSTOP, 8, 54, 400, 120, H, HWND_TOP, ID_LIST, 0, 0);
        PrnStat := WinCreateWindow(H, WC_STATIC, 0, WS_VISIBLE Or SS_TEXT, 8, 32, 400, 18, H, HWND_TOP, ID_STAT, 0, 0);
        Dummy := WinCreateWindow(H, WC_BUTTON, Z(Tr('Imprimer...')), WS_VISIBLE Or WS_TABSTOP Or BS_PUSHBUTTON,
                                 8, 6, 112, 22, H, HWND_TOP, ID_PRINT, 0, 0);
        Dummy := WinCreateWindow(H, WC_BUTTON, Z(Tr('Annuler le travail')), WS_VISIBLE Or WS_TABSTOP Or BS_PUSHBUTTON,
                                 128, 6, 152, 22, H, HWND_TOP, ID_CANJOB, 0, 0);
        Dummy := WinCreateWindow(H, WC_BUTTON, Z(Tr('Actualiser')), WS_VISIBLE Or WS_TABSTOP Or BS_PUSHBUTTON,
                                 288, 6, 96, 22, H, HWND_TOP, ID_REFR, 0, 0);
        Dummy := WinCreateWindow(H, WC_BUTTON, Z(FrEn('Pilote...', 'Driver...')), WS_VISIBLE Or WS_TABSTOP Or BS_PUSHBUTTON,
                                 392, 6, 104, 22, H, HWND_TOP, ID_DRIVER, 0, 0);
      End;
    WM_SIZE :
      Begin
        Cx := Lo16(Mp2); Cy := Hi16(Mp2);
        If PrnLb <> 0 Then Dummy := WinSetWindowPos(PrnLb, 0, 8, 54, MaxI(40, Cx - 16), MaxI(20, Cy - 62), SWP_MOVE Or SWP_SIZE);
        If PrnStat <> 0 Then Dummy := WinSetWindowPos(PrnStat, 0, 8, 32, MaxI(40, Cx - 16), 18, SWP_MOVE Or SWP_SIZE);
      End;
    WM_COMMAND :
      Case Lo16(Mp1) Of
        ID_PRINT : AskText(IN_PRINT, -1, 'Imprimer un fichier', 'Fichier '#133' imprimer :', 'C:\CONFIG.SYS');
        ID_REFR : RefreshJobs;
        ID_DRIVER : OpenDriver;
        ID_CANJOB :
          Begin
            Sel := WinSendMsg(PrnLb, LM_QUERYSELECTION, -1, 0);
            If (Sel >= 0) And (Sel < JobN) Then
            Begin
              Rc := SplQmCancelJob(0, JobIds[Sel]);
              If Rc <> 0 Then ShowMsg('Annulation impossible (erreur ' + IStr(Rc) + ').', 'Imprimante', MB_OK Or MB_ERROR);
              RefreshJobs;
            End;
          End;
      End;
    WM_TIMER : If Lo16(Mp1) = 4 Then RefreshJobs;
    WM_CLOSE : ClosePrinter;
  Else
    PrinterProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
  End;
End;

{ ==================================================================== }
{ Actions et objets                                                     }
{ ==================================================================== }

Procedure RunObj(O : LongInt);
Begin
  If (O < 0) Or (Ob(O)^.Use = 0) Then Exit;
  HideTip;
  Case Ob(O)^.Kind Of
    K_FOLDER : Request('OPEN ' + Ob(O)^.Path);
    K_DRIVES : Request('DRIVES');
    K_CMD : Request('CMD');
    K_HELP : Request('HELP');
    K_SYS : Request('SYS');
    K_INFO : Request('INFO');
    K_TEMPL : Request('TEMPL');
    K_PROG : Request('RUN ' + Ob(O)^.Path);
    K_BATCH : Request('BATCH ' + Ob(O)^.Path);
    K_FILE : Request('VIEW ' + Ob(O)^.Path);
    K_SHUT : Request('SHUTDOWN');
    K_WINLIST : Request('WINLIST');
    K_LOCK : Lockup;
    K_FIND : OpenFind;
    K_PRINTER : OpenPrinter;
    K_PRINTFILE : AskText(IN_PRINT, -1, 'Imprimer un fichier', 'Fichier '#133' imprimer :', 'C:\CONFIG.SYS');
  End;
End;

Procedure RunSmall(K : LongInt);
Begin
  HideTip;
  CloseDrawer;
  Case K Of
    0 : Lockup;
    1 : OpenFind;
    2 : Request('SHUTDOWN');
    3 : Request('WINLIST');
  End;
End;

{ taille de la barre selon le nombre d'objets }
Procedure SizeBar;
Var N : LongInt;
Begin
  N := BarCount;
  BarW := ObjX0 + N * (BtnW + 4) + Pad;
  BarH := Pad + BtnH + 1 + ArrH + Pad;
  If BarW > ScrW Then BarW := ScrW;
  BarX := MaxI(0, MinI(ScrW - BarW, BarX));
  BarY := MaxI(0, MinI(ScrH - BarH, BarY));
  If BarHw <> 0 Then
  Begin
    Dummy := WinSetWindowPos(BarHw, HWND_TOP, BarX, BarY, BarW, BarH, SWP_MOVE Or SWP_SIZE Or SWP_ZORDER);
    Dummy := WinInvalidateRect(BarHw, 0, 1);
  End;
End;

Procedure SaveBarPos;
Begin
  PrfPut('LAUNCHPAD', 'POS', IStr(BarX) + ',' + IStr(BarY));
End;

{ menus contextuels }
Procedure MenuStart;
Begin
  MenuLen := 6; MenuCnt := 0;
End;

Procedure MenuAdd(Id : LongInt; S : String);
Begin
  If Id = 0 Then WrW(LongInt(@MenuTpl) + MenuLen, 4) Else WrW(LongInt(@MenuTpl) + MenuLen, 1);
  WrW(LongInt(@MenuTpl) + MenuLen + 2, 0);
  WrW(LongInt(@MenuTpl) + MenuLen + 4, Id);
  MenuLen := MenuLen + 6;
  If Id <> 0 Then
  Begin
    S := Tr(S);
    PutZ(LongInt(@MenuTpl) + MenuLen, S);
    MenuLen := MenuLen + Length(S) + 1;
  End;
  Inc(MenuCnt);
End;

Procedure BarMenu(X, Y : LongInt);
Begin
  MenuAt := HitBar(X, Y);
  MenuStart;
  If (MenuAt >= 100) And (MenuAt < 300) Then
  Begin
    MenuAdd(CM_ADD, 'Ajouter au tiroir...');
    MenuAdd(CM_REMOVE, 'Retirer cet objet');
  End
  Else MenuAdd(CM_ADD, 'Ajouter un programme ou un dossier...');
  MenuAdd(0, '');
  MenuAdd(CM_PASSWORD, 'Mot de passe de verrouillage...');
  MenuAdd(CM_QUIT, 'Fermer le LaunchPad');
  WrW(LongInt(@MenuTpl), MenuLen); WrW(LongInt(@MenuTpl) + 2, 0); WrW(LongInt(@MenuTpl) + 4, MenuCnt);
  If MenuH <> 0 Then Dummy := WinDestroyWindow(MenuH);
  MenuH := WinCreateMenu(HWND_DESKTOP, LongInt(@MenuTpl));
  If MenuH <> 0 Then Dummy := WinPopupMenu(BarHw, BarHw, MenuH, X, Y, CM_ADD, 0);
End;

Procedure BarCommand(Cmd : LongInt);
Var O, R : LongInt;
Begin
  R := MenuAt;
  O := -1;
  If (R >= 100) And (R < 200) Then O := BarObj(R - 100)
  Else If (R >= 200) And (R < 300) Then O := BarObj(R - 200);
  Case Cmd Of
    CM_ADD :
      If O >= 0 Then AskText(IN_ADD, O, 'Ajouter au tiroir', 'Programme, fichier ou dossier (chemin complet) :', 'C:\')
      Else AskText(IN_ADD, -1, 'Ajouter au LaunchPad', 'Programme, fichier ou dossier (chemin complet) :', 'C:\');
    CM_REMOVE :
      If O >= 0 Then
        If WinMessageBox(HWND_DESKTOP, HWND_DESKTOP, Z('Retirer "' + Ob(O)^.Name + '" (et son tiroir) du LaunchPad ?'),
                         Z2('LaunchPad'), 0, MB_YESNO Or MB_QUERY Or MB_MOVEABLE) = MBID_YES Then
        Begin
          CloseDrawer;
          For R := 0 To ObjCap - 1 Do
            If (Ob(R)^.Use <> 0) And (Ob(R)^.Parent = O) Then Ob(R)^.Use := 0;
          Ob(O)^.Use := 0;
          SaveObjs;
          SizeBar;
        End;
    CM_PASSWORD : AskText(IN_PASSWORD, -1, 'Verrouillage', 'Mot de passe (vide : aucun) :', '');
    CM_QUIT :
      If WinMessageBox(HWND_DESKTOP, HWND_DESKTOP, Z(Tr('Fermer le LaunchPad ? (il revient au prochain d'#130'marrage)')),
                       Z2('LaunchPad'), 0, MB_YESNO Or MB_QUERY Or MB_MOVEABLE) = MBID_YES Then
      Begin
        SaveBarPos;
        Halt(0);
      End;
  End;
End;

{ objet depose depuis le bureau (PMSHELL : LAUNCHPAD, DEPOT = cible,
  mp1/mp2 : point du depot sur l'ecran) }
Procedure Dropped(Sx, Sy : LongInt);
Var T, Nm : String; K, Hv, Par, O : LongInt;
Begin
  T := PrfGet('LAUNCHPAD', 'DEPOT');
  Nm := PrfGet('LAUNCHPAD', 'DEPOTNOM');
  PrfDel('LAUNCHPAD', 'DEPOT'); PrfDel('LAUNCHPAD', 'DEPOTNOM');
  K := KindOfTarget(T);
  If K = 0 Then
  Begin
    Dummy := WinAlarm(HWND_DESKTOP, 2);
    Exit;
  End;
  If Nm = '' Then Nm := BaseName(T);
  If Nm = '' Then Nm := T;
  Par := -1;
  Hv := HitBar(Sx - BarX, Sy - BarY);
  If (Hv >= 100) And (Hv < 300) Then
  Begin
    O := BarObj((Hv Mod 100));
    If O >= 0 Then Par := O;
  End;
  If T[1] = '*' Then T := '';
  Dummy := NewObj(K, Par, Nm, T);
  SaveObjs;
  CloseDrawer;
  SizeBar;
  If Par >= 0 Then OpenDrawer(Hv Mod 100);
End;

Procedure Activate(Hv : LongInt);
Begin
  If Hv < 0 Then Exit;
  If Hv < 4 Then RunSmall(Hv)
  Else If (Hv >= 100) And (Hv < 200) Then
  Begin
    CloseDrawer;
    RunObj(BarObj(Hv - 100));
  End
  Else If Hv >= 200 Then OpenDrawer(Hv - 200);
End;

Function NextFocus(F, D : LongInt) : LongInt;
Var Ord1, N : LongInt;
Begin
  N := BarCount;
  If F < 4 Then Ord1 := F Else Ord1 := 4 + (F Mod 100);
  Ord1 := Ord1 + D;
  If Ord1 < 0 Then Ord1 := 3 + N;
  If Ord1 > 3 + N Then Ord1 := 0;
  If Ord1 < 4 Then NextFocus := Ord1 Else NextFocus := 100 + Ord1 - 4;
End;

Function BarProc(H, Msg, Mp1, Mp2 : LongInt) : LongInt;
Var X, Y, Hv, Fl, Vk, Ch, K : LongInt; Pt : Array[0..1] Of LongInt;
Begin
  BarProc := 0;
  Case Msg Of
    WM_PAINT : PaintBar(H);
    WM_BUTTON1DOWN :
      Begin
        Dummy := WinSetFocus(HWND_DESKTOP, H);
        HideTip;
        X := S16(Mp1); Y := S16(Mp1 Shr 16);
        Hv := HitBar(X, Y);
        Pressed := Hv; PressArr := 0;
        If Hv < 0 Then
        Begin
          { glisser le fond : deplacer la barre }
          Pt[0] := X; Pt[1] := Y;
          Dummy := WinMapWindowPoints(H, HWND_DESKTOP, LongInt(@Pt), 1);
          Dragging := 1; Moved := 0; DragX0 := Pt[0]; DragY0 := Pt[1]; DragBX := BarX; DragBY := BarY;
        End;
        Dummy := WinSetCapture(HWND_DESKTOP, H);
        Dummy := WinInvalidateRect(H, 0, 1);
        BarProc := 1;
      End;
    WM_MOUSEMOVE :
      Begin
        X := S16(Mp1); Y := S16(Mp1 Shr 16);
        If Dragging <> 0 Then
        Begin
          Pt[0] := X; Pt[1] := Y;
          Dummy := WinMapWindowPoints(H, HWND_DESKTOP, LongInt(@Pt), 1);
          If AbsI(Pt[0] - DragX0) + AbsI(Pt[1] - DragY0) > 2 Then Moved := 1;
          If Moved <> 0 Then
          Begin
            BarX := MaxI(0, MinI(ScrW - BarW, DragBX + Pt[0] - DragX0));
            BarY := MaxI(0, MinI(ScrH - BarH, DragBY + Pt[1] - DragY0));
            Dummy := WinSetWindowPos(H, 0, BarX, BarY, 0, 0, SWP_MOVE);
          End;
        End
        Else
        Begin
          Hv := HitBar(X, Y);
          If Hv <> Hover Then
          Begin
            Hover := Hv; HoverTicks := 0;
            HideTip;
          End;
        End;
        BarProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
      End;
    WM_BUTTON1UP :
      Begin
        Dummy := WinSetCapture(HWND_DESKTOP, 0);
        X := S16(Mp1); Y := S16(Mp1 Shr 16);
        If Dragging <> 0 Then
        Begin
          Dragging := 0;
          If Moved <> 0 Then
          Begin
            SaveBarPos;
            CloseDrawer;
          End;
        End
        Else
        Begin
          Hv := HitBar(X, Y);
          K := Pressed;
          Pressed := -1;
          Dummy := WinInvalidateRect(H, 0, 1);
          If (Hv >= 0) And (Hv = K) Then Activate(Hv);
        End;
        Pressed := -1;
        BarProc := 1;
      End;
    WM_BUTTON2DOWN : BarProc := 1;
    WM_BUTTON2UP :
      Begin
        HideTip;
        BarMenu(S16(Mp1), S16(Mp1 Shr 16));
        BarProc := 1;
      End;
    WM_COMMAND : BarCommand(Lo16(Mp1));
    WM_TIMER :
      If Lo16(Mp1) = 1 Then
      Begin
        { resolution de l'ecran changee (carnet Systeme - Parametres) :
          la barre reste en bas au centre, ou dans l'ecran }
        X := WinQuerySysValue(HWND_DESKTOP, 20); Y := WinQuerySysValue(HWND_DESKTOP, 21);
        If (X > 0) And (Y > 0) And ((X <> ScrW) Or (Y <> ScrH)) Then
        Begin
          CloseDrawer;
          HideTip;
          If BarY <= 8 Then BarX := (X - BarW) Div 2;
          ScrW := X; ScrH := Y;
          SizeBar;
          SaveBarPos;
        End;
        { bulle d'aide : la souris reste sur le meme bouton }
        Pt[0] := 0; Pt[1] := 0;
        Dummy := WinQueryPointerPos(HWND_DESKTOP, LongInt(@Pt));
        X := Pt[0] - BarX; Y := Pt[1] - BarY;
        { pas de bulle quand une autre fenetre recouvre le LaunchPad }
        K := WinWindowFromPoint(HWND_DESKTOP, LongInt(@Pt), 0);
        If (K <> BarHw) And (K <> TipHw) Then X := -1;
        If (X < 0) Or (Y < 0) Or (X >= BarW) Or (Y >= BarH) Or (Dragging <> 0) Or (Pressed >= 0) Or (LockHw <> 0) Then
        Begin
          Hover := -1;
          HideTip;
        End
        Else
        Begin
          Hv := HitBar(X, Y);
          If Hv <> Hover Then
          Begin
            Hover := Hv; HoverTicks := 0;
            HideTip;
          End
          Else
          Begin
            Inc(HoverTicks);
            If (HoverTicks = 2) And (TipShown = 0) And (DrwHw = 0) Then ShowTip;
          End;
        End;
      End;
    WM_CHAR :
      Begin
        Fl := Lo16(Mp1); Ch := Lo16(Mp2); Vk := Hi16(Mp2);
        BarProc := 1;
        If (Fl And KC_KEYUP) <> 0 Then Exit;
        If (Fl And KC_VIRTUALKEY) <> 0 Then
          Case Vk Of
            VK_LEFT : Focus := NextFocus(Focus, -1);
            VK_RIGHT, VK_TAB : Focus := NextFocus(Focus, 1);
            VK_UP : If Focus >= 100 Then OpenDrawer(Focus - 100);
            VK_DOWN, VK_ESC : CloseDrawer;
            VK_ENTER, VK_NEWLINE, VK_SPACE : Activate(Focus);
          Else
            BarProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
          End
        Else BarProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
        Dummy := WinInvalidateRect(H, 0, 1);
      End;
    WM_REQUEST : Dropped(Mp1, Mp2);
    WM_USER + 2 : SizeBar;
    WM_PRINTER : OpenPrinter;
    WM_LANGUAGE :
      Begin
        { nouvelle langue choisie dans le carnet du bureau }
        LangApply(Mp1);
        Dummy := WinInvalidateRect(H, 0, 1);
        If DrwHw <> 0 Then Dummy := WinInvalidateRect(DrwHw, 0, 1);
      End;
  Else
    BarProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
  End;
End;

{ ==================================================================== }
{ Programme principal                                                   }
{ ==================================================================== }

Var S0 : String; P0 : LongInt; PrnOnly : Boolean; Cn : Array[0..31] Of Byte;

BEGIN
  ObjBuf := 0; ObjCap := 0; StkBuf := 0; StkCap := 0; ResBuf := 0; ResCap := 0;
  BarHw := 0; DrwHw := 0; DrwOf := -1; TipHw := 0; LockHw := 0; Focus := 100; Pressed := -1; Hover := -1;
  TipShown := 0; Dragging := 0; MenuH := 0; MenuAt := -1;
  FindFr := 0; PrnFr := 0; InFr := 0; DrvFr := 0; Searching := 0; FindLbl := 0;
  Hab := WinInitialize(0);
  Hmq := WinCreateMsgQueue(Hab, 64);
  If Hmq = 0 Then
  Begin
    WriteLn('LAUNCHPAD : Presentation Manager (PMWIN.DLL) ne peut pas d'#130'marrer.');
    Halt(1);
  End;
  LangApply(LangOfEnv);
  ScrW := WinQuerySysValue(HWND_DESKTOP, 20); ScrH := WinQuerySysValue(HWND_DESKTOP, 21);
  If ScrW <= 0 Then ScrW := 640;
  If ScrH <= 0 Then ScrH := 480;
  Dummy := WinRegisterClass(Hab, Z('LPBar'), LongInt(@BarProc), 0, 0);
  Dummy := WinRegisterClass(Hab, Z('LPDrawer'), LongInt(@DrawerProc), 0, 0);
  Dummy := WinRegisterClass(Hab, Z('LPTip'), LongInt(@TipProc), 0, 0);
  Dummy := WinRegisterClass(Hab, Z('LPLock'), LongInt(@LockProc), 0, 0);
  Dummy := WinRegisterClass(Hab, Z('LPFind'), LongInt(@FindProc), 0, 0);
  Dummy := WinRegisterClass(Hab, Z('LPPrinter'), LongInt(@PrinterProc), 0, 0);
  Dummy := WinRegisterClass(Hab, Z('LPPrnDrv'), LongInt(@DriverProc), 0, 0);
  Dummy := WinRegisterClass(Hab, Z('LPInput'), LongInt(@InputProc), 0, 0);
  { LAUNCHPD /IMPRIMANTE (objet Imprimante de Configuration du systeme) :
    la barre deja lancee ouvre sa fenetre Imprimante ; sinon cette
    fenetre seule, sans barre, jusqu'a sa fermeture }
  PrnOnly := UpStr(ParamStr(1)) = '/IMPRIMANTE';
  If PrnOnly Then
  Begin
    P0 := ValI(PrfGet('LAUNCHPAD', 'HWND'), 0);
    Cn[0] := 0;
    If (P0 <> 0) And (WinIsWindow(Hab, P0) <> 0) Then Dummy := WinQueryClassName(P0, 32, LongInt(@Cn));
    If (GetZ(LongInt(@Cn)) = 'LPBar') And (WinPostMsg(P0, WM_PRINTER, 0, 0) <> 0) Then Halt(0);
    OpenPrinter;
    While PrnFr <> 0 Do
      If WinGetMsg(Hab, LongInt(@Qmsg), 0, 0, 0) <> 0 Then Dummy := WinDispatchMsg(Hab, LongInt(@Qmsg));
    Halt(0);
  End;
  LoadObjs;
  { position : OS2.INI, sinon en bas au centre }
  BarX := -1; BarY := -1;
  S0 := PrfGet('LAUNCHPAD', 'POS');
  P0 := Pos(',', S0);
  If P0 > 1 Then
  Begin
    BarX := ValI(Copy(S0, 1, P0 - 1), -1);
    BarY := ValI(Copy(S0, P0 + 1, 20), -1);
  End;
  BarX := MaxI(0, BarX); BarY := MaxI(0, BarY);
  SizeBar;
  If PrfGet('LAUNCHPAD', 'POS') = '' Then
  Begin
    BarX := (ScrW - BarW) Div 2; BarY := 8;
  End;
  TipHw := WinCreateWindow(HWND_DESKTOP, Z('LPTip'), 0, 0, 0, 0, 10, 10, 0, HWND_TOP, 4, 0, 0);
  BarHw := WinCreateWindow(HWND_DESKTOP, Z('LPBar'), Z2('LaunchPad'), WS_VISIBLE, BarX, BarY, BarW, BarH, 0, HWND_TOP,
                           1, 0, 0);
  If BarHw = 0 Then Halt(1);
  { le bureau trouve la barre (objets deposes) }
  PrfPut('LAUNCHPAD', 'HWND', IStr(BarHw));
  Dummy := WinStartTimer(Hab, BarHw, 1, 400);
  Repeat
    If WinGetMsg(Hab, LongInt(@Qmsg), 0, 0, 0) <> 0 Then Dummy := WinDispatchMsg(Hab, LongInt(@Qmsg));
  Until False;
END.
