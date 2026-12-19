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
  envoie le message WM_USER + 1 a la fenetre du bureau (PMSHELL, HWND). }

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
  ID_PRINT = 20; ID_CANJOB = 21; ID_REFR = 22;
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
      If S = 'Actualiser' Then TrIdx := 3;
    31 :
      If S = 'Le bureau (PMSHELL) ne r'#$82'pond pas.' Then TrIdx := 18;
    51 :
      If S = 'Verrouillage sans mot de passe.' Then TrIdx := 32;
    72 :
      If S = 'Imprimante' Then TrIdx := 14;
    94 :
      If S = 'Fichier '#$85' imprimer :' Then TrIdx := 13;
    97 :
      If S = 'Mot de passe de verrouillage...' Then TrIdx := 22;
    98 :
      If S = 'Ajouter au LaunchPad' Then TrIdx := 4;
    103 :
      If S = 'Entr'#$82'e : d'#$82'verrouiller' Then TrIdx := 10;
    107 :
      If S = 'Verrouillage' Then TrIdx := 31;
    108 :
      If S = 'Liste des fen'#$88'tres' Then TrIdx := 2;
    144 :
      If S = 'Imprimer un fichier' Then TrIdx := 16;
    185 :
      If S = 'Ajouter au tiroir' Then TrIdx := 5;
    197 :
      If S = 'Annuler' Then TrIdx := 0;
    223 :
      If S = 'Imprimante - file d'#39'attente' Then TrIdx := 15;
    228 :
      If S = 'Rechercher des objets' Then TrIdx := 29;
    237 :
      If S = 'Arr'#$88't' Then TrIdx := 1;
    247 :
      If S = 'Imprimer...' Then TrIdx := 17;
    259 :
      If S = 'Aucun travail en attente.' Then TrIdx := 9;
    277 :
      If S = 'Ajouter au tiroir...' Then TrIdx := 6;
    298 :
      If S = 'Programme, fichier ou dossier (chemin complet) :' Then TrIdx := 27;
    318 :
      If S = 'Mot de passe, puis Entr'#$82'e :' Then TrIdx := 24;
    328 :
      If S = 'Mot de passe incorrect' Then TrIdx := 23;
    335 :
      If S = 'Retirer cet objet' Then TrIdx := 30;
    364 :
      If S = 'Mot de passe de verrouillage enregistr'#$82'.' Then TrIdx := 21;
    397 :
      If S = 'Ajouter un programme ou un dossier...' Then TrIdx := 7;
    415 :
      If S = 'OS/2 - syst'#$8A'me verrouill'#$82 Then TrIdx := 26;
    418 :
      If S = 'Mot de passe (vide : aucun) :' Then TrIdx := 20;
    453 :
      If S = 'Annuler le travail' Then TrIdx := 8;
    454 :
      If S = 'Nom :' Then TrIdx := 25;
    466 :
      If S = 'Fermer le LaunchPad' Then TrIdx := 11;
    475 :
      If S = 'Masque : * et ? (exemple : *.CMD)' Then TrIdx := 19;
    503 :
      If S = 'Rechercher' Then TrIdx := 28;
    507 :
      If S = 'Fermer le LaunchPad ? (il revient au prochain d'#$82'marrage)' Then TrIdx := 12;
  End;
End;

Function TrGet(K, Lg : LongInt) : String;
Var R : String;
Begin
  R := '';
  Case K Of
    0 :
      Case Lg Of
        1 : R := 'Cancel';
        2 : R := 'Abbrechen';
        3 : R := 'Cancelar';
        4 : R := 'Annulla';
        5 : R := 'Anulo';
        6 : R := 'Cancelar';
        7 : R := 'Avbryt';
        8 : R := 'Annuller';
        9 : R := #$83'L'#$83#$83#$83#$93#$83'Z'#$83#$8B;
        10 : R := #$C8#$A1#$CF#$FB;
        11 : R := #$C3#$EB#$BC#$D2;
        12 : R := #$8E#$E2#$AC#$A5#$AD#$A0;
        13 : R := #$C1#$A8#$F7#$E4#$C7;
        14 : R := 'Anulare';
      End;
    1 :
      Case Lg Of
        1 : R := 'Shut down';
        2 : R := 'Herunterfahren';
        3 : R := 'Apagar';
        4 : R := 'Arresto';
        5 : R := 'Fikja';
        6 : R := 'Encerrar';
        7 : R := 'St'#$84'ng av';
        8 : R := 'Luk ned';
        9 : R := #$83'V'#$83#$83#$83'b'#$83'g'#$83'_'#$83'E'#$83#$93;
        10 : R := #$B9#$D8#$BB#$FA;
        11 : R := #$BD#$C3#$BD#$BA#$C5#$DB' '#$C1#$BE#$B7#$E1;
        12 : R := #$87#$A0#$A2#$A5#$E0#$E8#$A5#$AD#$A8#$A5' '#$E0#$A0#$A1#$AE#$E2#$EB;
        13 : R := #$FB#$EA#$F7#$D4#$CA#$E4#$C7' '#$BA#$A8#$E2#$EA#$C7;
        14 : R := 'Oprire';
      End;
    2 :
      Case Lg Of
        1 : R := 'Window List';
        2 : R := 'Fensterliste';
        3 : R := 'Lista de ventanas';
        4 : R := 'Elenco finestre';
        5 : R := 'Lista e dritareve';
        6 : R := 'Lista de janelas';
        7 : R := 'F'#$94'nsterlista';
        8 : R := 'Vinduesliste';
        9 : R := #$83'E'#$83'B'#$83#$93#$83'h'#$83'E'#$81'E'#$83#$8A#$83'X'#$83'g';
        10 : R := #$B4#$B0#$BF#$DA#$C1#$D0#$B1#$ED;
        11 : R := #$C3#$A2' '#$B8#$F1#$B7#$CF;
        12 : R := #$91#$AF#$A8#$E1#$AE#$AA' '#$AE#$AA#$AE#$AD;
        13 : R := #$D0#$E1#$C7#$E8#$E6#$E4#$C7' '#$C9#$E5#$C6#$A8#$E2;
        14 : R := 'List'#$C7' ferestre';
      End;
    3 :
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
    4 :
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
    5 :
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
    6 :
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
    7 :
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
    8 :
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
    9 :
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
    10 :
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
    11 :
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
    12 :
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
    13 :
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
    14 :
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
    15 :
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
    16 :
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
    17 :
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
    18 :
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
    19 :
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
    20 :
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
    21 :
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
    22 :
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
    23 :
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
    24 :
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
    25 :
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
    26 :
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
    27 :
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
    28 :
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
    29 :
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
    30 :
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
    31 :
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
    32 :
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

Function Tr(S : String) : String;
Var K : LongInt;
Begin
  Tr := S;
  If (LangTr <= 0) Or (S = '') Then Exit;
  K := TrIdx(S);
  If K >= 0 Then Tr := TrGet(K, LangTr);
End;

{ langue (variable LANGUAGE de l'environnement du systeme) }
Function LangOfEnv : LongInt;
Const Codes : Array[0..14] Of String[3] = ('FR', 'EN', 'GR', 'SP', 'IT', 'ALB', 'PT', 'SE', 'DK', 'JP', 'CN', 'KR', 'RU',
                                           'AR', 'RO');
Var B : Array[0..15] Of Byte; S : String; N, K : LongInt;
Begin
  LangOfEnv := 0;
  N := KGetEnv(Z('LANGUAGE'), LongInt(@B), 16);
  If (N <= 0) Or (N >= 16) Then Exit;
  S := '';
  For K := 0 To 15 Do
    If (B[K] <> 0) And (Length(S) = K) Then S := S + UpCase(Chr(B[K]));
  If S = 'ES' Then S := 'SP';
  If S = 'DE' Then S := 'GR';
  If S = 'SQ' Then S := 'ALB';
  If S = 'PRT' Then S := 'PT';
  If S = 'SWE' Then S := 'SE';
  If S = 'DNK' Then S := 'DK';
  If (S = 'JPN') Or (S = 'JA') Then S := 'JP';
  If (S = 'ZH') Or (S = 'CHN') Or (S = 'ZHO') Then S := 'CN';
  If (S = 'KO') Or (S = 'KOR') Then S := 'KR';
  If S = 'RUS' Then S := 'RU';
  If S = 'ARA' Then S := 'AR';
  If (S = 'ROU') Or (S = 'RUM') Then S := 'RO';
  For K := 0 To 14 Do
    If Codes[K] = S Then LangOfEnv := K;
End;

{ langue N : page de codes de la file de messages (932 japonais, 1381
  chinois, 949 coreen, 866 russe, 864 arabe, 852 roumain, sinon 850) }
Procedure LangApply(N : LongInt);
Var Cp : LongInt;
Begin
  If (N < 0) Or (N > 14) Then N := 0;
  LangTr := N;
  Case N Of
    9 : Cp := 932;
    10 : Cp := 1381;
    11 : Cp := 949;
    12 : Cp := 866;
    13 : Cp := 864;
    14 : Cp := 852;
  Else
    Cp := 850;
  End;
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
Var Rc : Array[0..3] Of LongInt; B : Array[0..63] Of Byte;
Begin
  S := Tr(S);
  If Length(S) > 60 Then S := Copy(S, 1, 60);
  PutZ(LongInt(@B), S);
  Rc[0] := X; Rc[1] := Y; Rc[2] := X + Length(S) * 8; Rc[3] := Y + 16;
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
  If JobN = 0 Then Dummy := WinSetWindowText(PrnStat, Z('Aucun travail en attente.'))
  Else Dummy := WinSetWindowText(PrnStat, Z(IStr(JobN) + ' travail(aux) dans la file d''attente.'));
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
  Dummy := WinSetWindowPos(PrnFr, HWND_TOP, (ScrW - 440) Div 2, (ScrH - 260) Div 2 + 30, 440, 260,
                           SWP_SIZE Or SWP_MOVE Or SWP_SHOW Or SWP_ZORDER Or SWP_ACTIVATE);
  Dummy := WinSetActiveWindow(HWND_DESKTOP, PrnFr);
  RefreshJobs;
  Dummy := WinStartTimer(Hab, PrnCl, 4, 2000);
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

Var S0 : String; P0 : LongInt;

BEGIN
  ObjBuf := 0; ObjCap := 0; StkBuf := 0; StkCap := 0; ResBuf := 0; ResCap := 0;
  BarHw := 0; DrwHw := 0; DrwOf := -1; TipHw := 0; LockHw := 0; Focus := 100; Pressed := -1; Hover := -1;
  TipShown := 0; Dragging := 0; MenuH := 0; MenuAt := -1;
  FindFr := 0; PrnFr := 0; InFr := 0; Searching := 0; FindLbl := 0;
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
  Dummy := WinRegisterClass(Hab, Z('LPInput'), LongInt(@InputProc), 0, 0);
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
