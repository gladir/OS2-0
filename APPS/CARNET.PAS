{ @author: Sylvain Maltais (support@gladir.com)
  @created: 2026
  @website(https://www.gladir.com/os2-0)
  @abstract(Target: OS2PC -COS2)
  @description: CARNET - Carnet d'adresses d'OS2-Zero (contacts, adresses
  de messagerie, telephones ; importation et exportation CSV et vCard),
  application de Presentation Manager du dossier Productivite. Portage du
  Carnet d'adresses de Pasdows 95 (depot gladir/Pasdows95, APPS/WAB.PAS).
}

Program CARNET;

{$R-,S-,I-}

{ Compilation : OS2PC APPS\CARNET.PAS CARNET.EXE

  Bureau, dossier Productivite, Carnet d'adresses.

  Origine : le Carnet d'adresses de Pasdows 95 (APPS/WAB.PAS du depot
  gladir/Pasdows95), ecrit pour Win32 (user32, gdi32, comdlg32) ; il est
  repris ici pour Presentation Manager, avec les menus, les boites de
  dialogue grises et les boutons d'OS/2 Warp 3. Ce qui vient de
  l'original :
  - la liste des contacts : colonnes Nom (prenom et nom), Adresse de
    messagerie, Tel. bureau et Tel. domicile ; triee par nom, par prenom
    ou par adresse de messagerie ; la zone "Tapez le nom ou
    selectionnez-le dans la liste" choisit le premier contact dont le
    nom, le nom de famille ou l'adresse commence par le texte tape ;
  - les boutons Nouveau contact, Proprietes, Supprimer et Rechercher ;
  - la fiche du contact (Nouveau contact, Proprietes : double clic ou
    Entree) : Prenom, Nom, Messagerie, Tel. domicile, Tel. bureau,
    Tel. mobile, Societe, Adresse, Ville, Code postal, Pays, Fonction et
    Remarques, boutons OK et Annuler ; la barre d'etat "N contacts" ;
  - Fichier, Importer et Exporter : fichier texte CSV (separateur
    virgule ou point-virgule, ligne d'entete, guillemets), comme
    l'Assistant Exportation de Windows ; Edition, Copier : la fiche en
    texte dans le presse-papiers ;
  - le carnet est garde dans CARNET.WAB, le format de l'original : une
    ligne d'entete "PASDOWS-WAB 1", puis un contact par ligne, les 13
    champs separes par des tabulations, texte ANSI (Windows-1252) : un
    carnet de Pasdows 95 se lit donc tel quel, et inversement.

  Ajouts d'OS2-Zero :
  - tri par n'importe quelle colonne (clic sur l'entete de la colonne ;
    un second clic inverse l'ordre), aussi par societe et par
    telephone, menu Affichage ;
  - Rechercher (Ctrl+F) : texte cherche dans tous les champs (sans
    tenir compte des majuscules ni des accents), Rechercher le suivant
    (Ctrl+G) ; une lettre tapee dans la liste passe dans la zone
    "Tapez le nom" ;
  - importation et exportation de cartes de visite vCard (.VCF,
    versions 2.1, 3.0 et 4.0 a la lecture, 3.0 en UTF-8 a l'ecriture) :
    tout le carnet ou la seule fiche choisie (menu contextuel) ;
  - CSV et vCard importes : codage reconnu (UTF-8, Windows-1252 ou page
    850), entetes en francais ou en anglais (Windows, Outlook, Outlink)
    ;
  - menu contextuel (bouton 2) sur la liste : Nouveau contact,
    Proprietes, Supprimer, Copier, Exporter la fiche en vCard ;
  - Imprimer : la fiche choisie, la liste des contacts ou toutes les
    fiches, en texte sur l'imprimante (PRN) ;
  - Aide : utilisation et touches du clavier, A propos.

  Emplacement du carnet : %HOME%\CARNET.WAB si la variable HOME est
  definie, sinon C:\CARNET.WAB ; un autre carnet peut etre donne sur la
  ligne de commande (CARNET D:\AMIS.WAB). Le carnet est enregistre a
  chaque changement (fiche validee, contact supprime, importation).

  API d'OS/2 utilisees :
  - PMWIN : WinCreateStdWindow, WinCreateWindow (WC_BUTTON, WC_STATIC,
    WC_ENTRYFIELD, WC_LISTBOX, WC_SCROLLBAR), WinCreateMenu (gabarit en
    memoire), WinPopupMenu, MM_SETITEMATTR, WinMessageBox,
    presse-papiers (CF_TEXT) ;
  - PMGPI : GpiCreateLogColorTable (couleurs RVB), GpiBox, GpiLine,
    GpiCharStringAt (police 8 x 16) ;
  - DOSCALLS : DosOpen / DosRead / DosWrite / DosClose, DosFindFirst
    (boite de choix d'un fichier), DosQueryPathInfo, DosScanEnv. }

Const
  { messages de PM }
  WM_CREATE = $0001; WM_DESTROY = $0002; WM_SIZE = $0007; WM_SETFOCUS = $000F;
  WM_COMMAND = $0020; WM_PAINT = $0023; WM_TIMER = $0024; WM_CLOSE = $0029;
  WM_QUIT = $002A; WM_CONTROL = $0030; WM_VSCROLL = $0031;
  WM_ERASEBACKGROUND = $004F;
  WM_MOUSEMOVE = $0070; WM_BUTTON1DOWN = $0071; WM_BUTTON1UP = $0072;
  WM_BUTTON1DBLCLK = $0073; WM_BUTTON2DOWN = $0074; WM_BUTTON2UP = $0075;
  WM_CHAR = $007A;
  { fenetres }
  FCF_TITLEBAR = 1; FCF_SYSMENU = 2; FCF_SIZEBORDER = 8; FCF_MINBUTTON = $10;
  FCF_MAXBUTTON = $20; FCF_DLGBORDER = $100; FCF_TASKLIST = $800;
  HWND_DESKTOP = 1; HWND_TOP = 3;
  SWP_SIZE = 1; SWP_MOVE = 2; SWP_ZORDER = 4; SWP_SHOW = 8; SWP_HIDE = $10;
  SWP_ACTIVATE = $80;
  WS_VISIBLE = $80000000; WS_CLIPCHILDREN = $20000000; WS_GROUP = $00010000;
  WS_TABSTOP = $00020000;
  WC_BUTTON = $FFFF0003; WC_STATIC = $FFFF0005; WC_ENTRYFIELD = $FFFF0006;
  WC_LISTBOX = $FFFF0007; WC_SCROLLBAR = $FFFF0008;
  BS_PUSHBUTTON = 0; BS_AUTOCHECKBOX = 2; BS_AUTORADIOBUTTON = 4; BS_DEFAULT = $0400;
  SS_TEXT = 1; DT_VCENTER = $0400;
  ES_AUTOSCROLL = 4; ES_MARGIN = 8;
  EN_SETFOCUS = 1; EN_CHANGE = 4;
  SBS_VERT = 1;
  EM_SETSEL = $0142; EM_SETTEXTLIMIT = $0143;
  BM_QUERYCHECK = $0124; BM_SETCHECK = $0125;
  LM_INSERTITEM = $0161; LM_QUERYSELECTION = $0165; LM_DELETEALL = $016E;
  LN_SELECT = 1; LN_ENTER = 5;
  SBM_SETSCROLLBAR = $01A0; SBM_SETPOS = $01A1; SBM_SETTHUMBSIZE = $01A6;
  SB_LINEUP = 1; SB_LINEDOWN = 2; SB_PAGEUP = 3; SB_PAGEDOWN = 4;
  SB_SLIDERTRACK = 5; SB_SLIDERPOSITION = 6;
  MIS_TEXT = 1; MIS_SEPARATOR = 4; MIS_SUBMENU = $10;
  MIA_CHECKED = $2000; MIA_DISABLED = $4000;
  MM_QUERYITEM = $0182; MM_SETITEMATTR = $0192;
  SV_CXSCREEN = 20; SV_CYSCREEN = 21;
  { boites de message }
  MB_OK = 0; MB_OKCANCEL = 1; MB_YESNO = 4;
  MB_ICONQUESTION = $10; MB_ICONWARNING = $20; MB_ICONINFO = $30;
  MB_ICONERROR = $40; MB_MOVEABLE = $4000;
  MBID_OK = 1; MBID_CANCEL = 2; MBID_YES = 6; MBID_NO = 7;
  { clavier }
  KC_CHAR = 1; KC_VIRTUALKEY = 2; KC_SCANCODE = 4; KC_SHIFT = 8; KC_CTRL = $10;
  KC_ALT = $20; KC_KEYUP = $40;
  PVK_BACKSPACE = $05; PVK_TAB = $06; PVK_BACKTAB = $07; PVK_NEWLINE = $08;
  PVK_ESC = $0F; PVK_SPACE = $10; PVK_PAGEUP = $11; PVK_PAGEDOWN = $12; PVK_END = $13;
  PVK_HOME = $14; PVK_LEFT = $15; PVK_UP = $16; PVK_RIGHT = $17;
  PVK_DOWN = $18; PVK_INSERT = $1A; PVK_DELETE = $1B; PVK_ENTER = $1E;
  PVK_F1 = $20; PVK_F3 = $22;
  { couleurs (RVB) }
  ClrFace = $CCCCCC; ClrShadow = $808080; ClrHi = $FFFFFF; ClrDark = 0;
  ClrNavy = $000080; ClrWhite = $FFFFFF; ClrGray = $808080;
  { commandes des menus (Fichier 100, Edition 120, Affichage 140, Aide 300) }
  CM_NEW = 101; CM_PROPS = 102; CM_DELETE = 103; CM_IMPCSV = 104; CM_IMPVCF = 105;
  CM_EXPCSV = 106; CM_EXPVCF = 107; CM_PRINT = 108; CM_QUIT = 109; CM_EXPONE = 110;
  CM_COPY = 121; CM_FIND = 122; CM_FINDNEXT = 123; CM_TYPENAME = 124;
  CM_SORT0 = 140;                      { 140 a 145 : cles de tri }
  CM_SORTDESC = 147;
  CM_HELPUSE = 300; CM_HELPKEYS = 301; CM_ABOUT = 302;
  SM_FILE = 900; SM_EDIT = 901; SM_VIEW = 902; SM_HELP = 903;
  ID_SEARCH = 10; ID_SB = 11;
  AppName = 'Carnet d''adresses';
  AppVer = 'Carnet d''adresses d''OS2-Zero 1.0';
  { contacts }
  NFld = 13;
  MaxCon = 2000;
  NSort = 6;
  { dessin }
  SbW = 16; ChW = 8; ChH = 16;
  TbH = 36; RowH = 18; HdrH = 20; StH = 22;

Type
  PByt = ^Byte;
  PLng = ^LongInt;
  TContact = Array[0..NFld - 1] Of String[79];
  PContact = ^TContact;
  TKeys = Array[0..MaxCon - 1] Of String[80];
  PKeys = ^TKeys;

{ ---- DOSCALLS ---- }
Function DosAllocMem(PPb, Cb, Flag : LongInt) : LongInt; External 'DOSCALLS';
Function DosFreeMem(P : LongInt) : LongInt; External 'DOSCALLS';
Function DosGetDateTime(P : LongInt) : LongInt; External 'DOSCALLS';
Function DosOpen(PName, PHf, PAct, Cb, Attr, Fl, Mode, PEa : LongInt) : LongInt; External 'DOSCALLS';
Function DosRead(H, B, Cb, PA : LongInt) : LongInt; External 'DOSCALLS';
Function DosWrite(H, B, Cb, PA : LongInt) : LongInt; External 'DOSCALLS';
Function DosClose(H : LongInt) : LongInt; External 'DOSCALLS';
Function DosFindFirst(PSpec, PHDir, Attr, PBuf, CbBuf, PCount, Level : LongInt) : LongInt; External 'DOSCALLS';
Function DosFindNext(HDir, PBuf, CbBuf, PCount : LongInt) : LongInt; External 'DOSCALLS';
Function DosFindClose(HDir : LongInt) : LongInt; External 'DOSCALLS';
Function DosQueryPathInfo(PName, Level, PInfo, Cb : LongInt) : LongInt; External 'DOSCALLS';
Function DosQueryCurrentDisk(PDisk, PMap : LongInt) : LongInt; External 'DOSCALLS';
Function DosScanEnv(PName, PVal : LongInt) : LongInt; External 'DOSCALLS';
Function DosExit(Act, Code : LongInt) : LongInt; External 'DOSCALLS';
{ ---- PMWIN ---- }
Function WinInitialize(Fl : LongInt) : LongInt; External 'PMWIN';
Function WinTerminate(Hab : LongInt) : LongInt; External 'PMWIN';
Function WinCreateMsgQueue(Hab, N : LongInt) : LongInt; External 'PMWIN';
Function WinDestroyMsgQueue(Hmq : LongInt) : LongInt; External 'PMWIN';
Function WinGetMsg(Hab, P, HF, First, Last : LongInt) : LongInt; External 'PMWIN';
Function WinDispatchMsg(Hab, P : LongInt) : LongInt; External 'PMWIN';
Function WinRegisterClass(Hab, PName, Proc, Style, Cb : LongInt) : LongInt; External 'PMWIN';
Function WinCreateStdWindow(HPar, Style, PFl, PCls, PTitle, CStyle, Hmod, Id, PClient : LongInt) : LongInt; External 'PMWIN';
Function WinCreateWindow(HPar, PCls, PName, Style, X, Y, Cx, Cy, HOwn, HBehind, Id, PCtl, PPres : LongInt) : LongInt; External 'PMWIN';
Function WinDestroyWindow(H : LongInt) : LongInt; External 'PMWIN';
Function WinDefWindowProc(H, Msg, Mp1, Mp2 : LongInt) : LongInt; External 'PMWIN';
Function WinBeginPaint(H, Hps, P : LongInt) : LongInt; External 'PMWIN';
Function WinEndPaint(Hps : LongInt) : LongInt; External 'PMWIN';
Function WinInvalidateRect(H, P, Inc : LongInt) : LongInt; External 'PMWIN';
Function WinQueryWindowRect(H, P : LongInt) : LongInt; External 'PMWIN';
Function WinSetWindowPos(H, HB, X, Y, Cx, Cy, Fl : LongInt) : LongInt; External 'PMWIN';
Function WinSetWindowText(H, P : LongInt) : LongInt; External 'PMWIN';
Function WinQueryWindowText(H, Cch, P : LongInt) : LongInt; External 'PMWIN';
Function WinMessageBox(HPar, HOwn, PText, PCap, Id, Fl : LongInt) : LongInt; External 'PMWIN';
Function WinSendMsg(H, Msg, Mp1, Mp2 : LongInt) : LongInt; External 'PMWIN';
Function WinPostMsg(H, Msg, Mp1, Mp2 : LongInt) : LongInt; External 'PMWIN';
Function WinCreateMenu(HPar, P : LongInt) : LongInt; External 'PMWIN';
Function WinPopupMenu(HPar, HOwn, HMenu, X, Y, Id, Fs : LongInt) : LongInt; External 'PMWIN';
Function WinQuerySysValue(HD, Ix : LongInt) : LongInt; External 'PMWIN';
Function WinSetFocus(HD, H : LongInt) : LongInt; External 'PMWIN';
Function WinQueryFocus(HD : LongInt) : LongInt; External 'PMWIN';
Function WinSetActiveWindow(HD, H : LongInt) : LongInt; External 'PMWIN';
Function WinEnableWindow(H, En : LongInt) : LongInt; External 'PMWIN';
Function WinCalcFrameRect(H, P, FClient : LongInt) : LongInt; External 'PMWIN';
Function WinSetPresParam(H, Id, Cb, P : LongInt) : LongInt; External 'PMWIN';
Function WinAlarm(HD, Typ : LongInt) : LongInt; External 'PMWIN';
Function WinMapWindowPoints(HFrom, HTo, P, N : LongInt) : LongInt; External 'PMWIN';
Function WinOpenClipbrd(Hab : LongInt) : LongInt; External 'PMWIN';
Function WinEmptyClipbrd(Hab : LongInt) : LongInt; External 'PMWIN';
Function WinSetClipbrdData(Hab, Data, Fmt, Info : LongInt) : LongInt; External 'PMWIN';
Function WinCloseClipbrd(Hab : LongInt) : LongInt; External 'PMWIN';
{ ---- PMGPI ---- }
Function GpiCreateLogColorTable(Hps, Opt, Fmt, St, N, P : LongInt) : LongInt; External 'PMGPI';
Function GpiSetColor(Hps, C : LongInt) : LongInt; External 'PMGPI';
Function GpiMove(Hps, P : LongInt) : LongInt; External 'PMGPI';
Function GpiLine(Hps, P : LongInt) : LongInt; External 'PMGPI';
Function GpiBox(Hps, Fl, P, H, V : LongInt) : LongInt; External 'PMGPI';
Function GpiCharStringAt(Hps, PPt, N, P : LongInt) : LongInt; External 'PMGPI';

Var
  Hab, Hmq, Dummy : LongInt;
  NameZ, NameZ2, TxtBuf : Array[0..1023] Of Byte;
  Qmsg : Array[0..7] Of LongInt;
  Frame, MainWnd, VSb, SrchEf : LongInt;
  BtnH : Array[0..3] Of LongInt;

{ ==================================================================== }
{ Utilitaires                                                           }
{ ==================================================================== }

Procedure PutZ(A : LongInt; S : String);
Var K : LongInt;
Begin
  For K := 1 To Length(S) Do PByt(A + K - 1)^ := Ord(S[K]);
  PByt(A + Length(S))^ := 0;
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

Function GetZ(A : LongInt) : String;
Var S : String; P : PByt;
Begin
  S := '';
  P := PByt(A);
  While (P^ <> 0) And (Length(S) < 255) Do
  Begin
    S := S + Chr(P^);
    P := PByt(LongInt(P) + 1);
  End;
  GetZ := S;
End;

Function IStr(V : LongInt) : String;
Var S : String;
Begin
  Str(V, S);
  IStr := S;
End;

Function MinI(A, B : LongInt) : LongInt;
Begin
  If A < B Then MinI := A Else MinI := B;
End;

Function MaxI(A, B : LongInt) : LongInt;
Begin
  If A > B Then MaxI := A Else MaxI := B;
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

Function Mk2(A, B : LongInt) : LongInt;
Begin
  Mk2 := (A And $FFFF) Or ((B And $FFFF) Shl 16);
End;

Function UpS(S : String) : String;
Var K : LongInt;
Begin
  For K := 1 To Length(S) Do S[K] := UpCase(S[K]);
  UpS := S;
End;

Function TrimS(S : String) : String;
Begin
  While (S <> '') And (S[1] <= ' ') Do Delete(S, 1, 1);
  While (S <> '') And (S[Length(S)] <= ' ') Do Delete(S, Length(S), 1);
  TrimS := S;
End;

Function Two(V : LongInt) : String;
Begin
  Two := Chr(48 + (V Div 10) Mod 10) + Chr(48 + V Mod 10);
End;

Procedure MoveB(Src, Dst, N : LongInt);
Begin
  If N <= 0 Then Exit;
  asm
    push esi
    push edi
    mov esi,Src
    mov edi,Dst
    mov ecx,N
    cld
    rep movsb
    pop edi
    pop esi
  end;
End;

Procedure ZeroB(A, N : LongInt);
Begin
  If N <= 0 Then Exit;
  asm
    push edi
    mov edi,A
    mov ecx,N
    xor eax,eax
    cld
    rep stosb
    pop edi
  end;
End;

{ memoire neuve (pages a zero) : PAG_COMMIT Or PAG_READ Or PAG_WRITE }
Function NewMem(N : LongInt) : LongInt;
Var P : LongInt;
Begin
  P := 0;
  If DosAllocMem(LongInt(@P), N, $13) <> 0 Then P := 0;
  NewMem := P;
End;

{ lettre de la page 850 sans accent, en majuscule (tri et recherche) }
Function FoldC(C : LongInt) : LongInt;
Begin
  Case C Of
    97..122 : FoldC := C - 32;
    128, 135 : FoldC := 67;                              { C }
    129, 150, 151, 154, 163, 233, 234, 235 : FoldC := 85; { U }
    130, 136, 137, 138, 144, 210, 211, 212 : FoldC := 69; { E }
    131, 132, 133, 134, 142, 143, 160, 181, 182, 183, 198, 199 : FoldC := 65; { A }
    139, 140, 141, 161, 214, 215, 216, 222 : FoldC := 73; { I }
    147, 148, 149, 153, 162, 224, 226, 227, 228, 229 : FoldC := 79; { O }
    152, 236, 237 : FoldC := 89;                         { Y }
    164, 165 : FoldC := 78;                              { N }
    145, 146 : FoldC := 65;                              { ae }
  Else
    FoldC := C;
  End;
End;

Function FoldS(S : String) : String;
Var K : LongInt;
Begin
  For K := 1 To Length(S) Do S[K] := Chr(FoldC(Ord(S[K])));
  FoldS := S;
End;

{ ==================================================================== }
{ Codage des caracteres : page 850 (interne), Windows-1252, UTF-8       }
{ ==================================================================== }

Const
  { page 850 (80h a FFh) -> Unicode }
  U850 : Array[128..255] Of Word = (
    $00C7, $00FC, $00E9, $00E2, $00E4, $00E0, $00E5, $00E7, $00EA, $00EB, $00E8, $00EF, $00EE, $00EC,
    $00C4, $00C5, $00C9, $00E6, $00C6, $00F4, $00F6, $00F2, $00FB, $00F9, $00FF, $00D6, $00DC, $00F8,
    $00A3, $00D8, $00D7, $0192, $00E1, $00ED, $00F3, $00FA, $00F1, $00D1, $00AA, $00BA, $00BF, $00AE,
    $00AC, $00BD, $00BC, $00A1, $00AB, $00BB, $2591, $2592, $2593, $2502, $2524, $00C1, $00C2, $00C0,
    $00A9, $2563, $2551, $2557, $255D, $00A2, $00A5, $2510, $2514, $2534, $252C, $251C, $2500, $253C,
    $00E3, $00C3, $255A, $2554, $2569, $2566, $2560, $2550, $256C, $00A4, $00F0, $00D0, $00CA, $00CB,
    $00C8, $0131, $00CD, $00CE, $00CF, $2518, $250C, $2588, $2584, $00A6, $00CC, $2580, $00D3, $00DF,
    $00D4, $00D2, $00F5, $00D5, $00B5, $00FE, $00DE, $00DA, $00DB, $00D9, $00FD, $00DD, $00AF, $00B4,
    $00AD, $00B1, $2017, $00BE, $00B6, $00A7, $00F7, $00B8, $00B0, $00A8, $00B7, $00B9, $00B3, $00B2,
    $25A0, $00A0);
  { Latin-1 (A0h a FFh) -> page 850 }
  L850 : Array[160..255] Of Byte = (
    255, 173, 189, 156, 207, 190, 221, 245, 249, 184, 166, 174, 170, 240, 169, 238, 248, 241, 253,
    252, 239, 230, 244, 250, 247, 251, 167, 175, 172, 171, 243, 168, 183, 181, 182, 199, 142, 143,
    146, 128, 212, 144, 210, 211, 222, 214, 215, 216, 209, 165, 227, 224, 226, 229, 153, 158, 157,
    235, 233, 234, 154, 237, 232, 225, 133, 160, 131, 198, 132, 134, 145, 135, 138, 130, 136, 137,
    141, 161, 140, 139, 208, 164, 149, 162, 147, 228, 148, 246, 155, 151, 163, 150, 129, 236, 231,
    152);

{ point de code Unicode -> caractere de la page 850 (63 '?' s'il manque,
  -1 : caractere invisible a omettre) }
Function UniTo850(U : LongInt) : LongInt;
Var K, R : LongInt;
Begin
  R := 63;
  If U < 128 Then R := U
  Else If (U >= 160) And (U <= 255) Then R := L850[U]
  Else
    Case U Of
      $2018, $2019, $201A, $2032 : R := 39;
      $201C, $201D, $201E, $2033 : R := 34;
      $2010, $2011, $2012, $2013, $2014, $2015, $2212 : R := 45;
      $2022 : R := 250;
      $2026 : R := 46;
      $20AC : R := 69;
      $2002, $2003, $2009, $200A, $202F : R := 32;
      $200B, $200C, $200D, $FEFF, $FE0F : R := -1;
      $0152 : R := 79;
      $0153 : R := 111;
      $0178 : R := 89;
    Else
      For K := 176 To 223 Do
        If U850[K] = U Then R := K;
    End;
  UniTo850 := R;
End;

{ Windows-1252 -> page 850 }
Function AnsiTo850(B : LongInt) : LongInt;
Var R : LongInt;
Begin
  If B < 128 Then R := B
  Else If B >= 160 Then R := L850[B]
  Else
    Case B Of
      $91, $92, $82 : R := 39;
      $93, $94, $84 : R := 34;
      $96, $97 : R := 45;
      $85 : R := 46;
      $80 : R := 69;
      $8C : R := 79;
      $9C : R := 111;
      $95 : R := 250;
    Else
      R := 63;
    End;
  AnsiTo850 := R;
End;

{ page 850 -> Windows-1252 }
Function C850ToAnsi(C : LongInt) : LongInt;
Var K, R : LongInt;
Begin
  If C < 128 Then R := C
  Else
  Begin
    R := 63;
    For K := 160 To 255 Do
      If L850[K] = C Then R := K;
  End;
  C850ToAnsi := R;
End;

Function ToAnsi(S : String) : String;
Var K : LongInt;
Begin
  For K := 1 To Length(S) Do
    If Ord(S[K]) >= 128 Then S[K] := Chr(C850ToAnsi(Ord(S[K])));
  ToAnsi := S;
End;

{ texte de la page 850 -> UTF-8 }
Function ToUtf8(S : String) : String;
Var K, U : LongInt; R : String;
Begin
  R := '';
  For K := 1 To Length(S) Do
  Begin
    If Ord(S[K]) < 128 Then R := R + S[K]
    Else
    Begin
      U := U850[Ord(S[K])];
      If U < $800 Then R := R + Chr($C0 Or (U Shr 6)) + Chr($80 Or (U And $3F))
      Else R := R + Chr($E0 Or (U Shr 12)) + Chr($80 Or ((U Shr 6) And $3F)) + Chr($80 Or (U And $3F));
    End;
  End;
  ToUtf8 := R;
End;

{ octets A (N) d'un fichier -> page 850 ; Cs : 0 page 850 (tel quel),
  1 UTF-8, 2 Windows-1252 }
Function DecodeStr(A, N, Cs : LongInt) : String;
Var I, B, U, Need, C : LongInt; R : String;
Begin
  R := '';
  I := 0;
  While (I < N) And (Length(R) < 255) Do
  Begin
    B := PByt(A + I)^;
    Inc(I);
    If (B < 128) Or (Cs = 0) Then C := B
    Else If Cs = 2 Then C := AnsiTo850(B)
    Else If (B And $C0) = $80 Then C := 63
    Else
    Begin
      If (B And $E0) = $C0 Then
      Begin
        U := B And $1F; Need := 1;
      End
      Else If (B And $F0) = $E0 Then
      Begin
        U := B And $0F; Need := 2;
      End
      Else
      Begin
        U := B And $07; Need := 3;
      End;
      While (Need > 0) And (I < N) Do
      Begin
        U := (U Shl 6) Or (PByt(A + I)^ And $3F);
        Inc(I); Dec(Need);
      End;
      C := UniTo850(U);
    End;
    If C >= 0 Then R := R + Chr(C);
  End;
  DecodeStr := R;
End;

Function DecodeS(S : String; Cs : LongInt) : String;
Var R : String;
Begin
  R := '';
  If S <> '' Then R := DecodeStr(LongInt(@S[1]), Length(S), Cs);
  DecodeS := R;
End;

{ codage d'un fichier en memoire : 1 UTF-8 (valide, avec des octets hauts),
  0 page 850 (plus d'octets 80h-A5h que C0h-FFh), sinon 2 Windows-1252 }
Function GuessCs(A, N : LongInt) : LongInt;
Var I, B, Need, Hi, Lo850, LoAnsi : LongInt; Ok : Boolean;
Begin
  Ok := True; Hi := 0; Lo850 := 0; LoAnsi := 0;
  I := 0;
  While I < N Do
  Begin
    B := PByt(A + I)^;
    Inc(I);
    If B >= 128 Then
    Begin
      Inc(Hi);
      If B <= $A5 Then Inc(Lo850);
      If B >= $C0 Then Inc(LoAnsi);
    End;
    If Ok Then
    Begin
      If B < $80 Then Need := 0
      Else If (B And $E0) = $C0 Then Need := 1
      Else If (B And $F0) = $E0 Then Need := 2
      Else If (B And $F8) = $F0 Then Need := 3
      Else
      Begin
        Ok := False; Need := 0;
      End;
      While Ok And (Need > 0) Do
      Begin
        If (I >= N) Or ((PByt(A + I)^ And $C0) <> $80) Then Ok := False
        Else Inc(I);
        Dec(Need);
      End;
    End;
  End;
  If Hi = 0 Then GuessCs := 2
  Else If Ok Then GuessCs := 1
  Else If Lo850 > LoAnsi Then GuessCs := 0
  Else GuessCs := 2;
End;

{ la police de PM suit la page 437 : les lettres propres a la page 850
  sont montrees sans accent }
Function PmChar(C : LongInt) : LongInt;
Begin
  Case C Of
    $B5, $B6, $B7, $C7 : PmChar := 65;
    $C6 : PmChar := 97;
    $D2, $D3, $D4 : PmChar := 69;
    $D5 : PmChar := 105;
    $D6, $D7, $D8, $DE : PmChar := 73;
    $E0, $E2, $E3, $E5, $9D : PmChar := 79;
    $E4, $9B : PmChar := 111;
    $E9, $EA, $EB : PmChar := 85;
    $EC : PmChar := 121;
    $ED : PmChar := 89;
    $9E : PmChar := 120;
    $B8, $BD : PmChar := 99;
    $CF : PmChar := 36;
  Else
    PmChar := C;
  End;
End;

{ ==================================================================== }
{ Contacts                                                              }
{ Champs : 0 Prenom, 1 Nom, 2 Messagerie, 3 Tel. domicile, 4 Tel.       }
{ bureau, 5 Tel. mobile, 6 Adresse, 7 Ville, 8 Code postal, 9 Pays,     }
{ 10 Societe, 11 Fonction, 12 Remarques (l'ordre de CARNET.WAB).        }
{ ==================================================================== }

Var
  Con : Array[0..MaxCon - 1] Of PContact;
  Keys : PKeys;
  NCon, Sel, Top, SortBy : LongInt;
  SortDesc, Dirty : Boolean;
  DataPath, Activity, FindStr, LastDir : String;

Function FldName(F : LongInt) : String;
Var S : String;
Begin
  Case F Of
    0 : S := 'Pr'#130'nom';
    1 : S := 'Nom';
    2 : S := 'Adresse de messagerie';
    3 : S := 'T'#130'l'#130'phone (domicile)';
    4 : S := 'T'#130'l'#130'phone (bureau)';
    5 : S := 'T'#130'l'#130'phone mobile';
    6 : S := 'Adresse';
    7 : S := 'Ville';
    8 : S := 'Code postal';
    9 : S := 'Pays';
    10 : S := 'Soci'#130't'#130;
    11 : S := 'Fonction';
  Else
    S := 'Remarques';
  End;
  FldName := S;
End;

{ etiquette du champ dans la fiche }
Function CardLbl(F : LongInt) : String;
Var S : String;
Begin
  Case F Of
    2 : S := 'Messagerie';
    3 : S := 'T'#130'l. domicile';
    4 : S := 'T'#130'l. bureau';
    5 : S := 'T'#130'l. mobile';
  Else
    S := FldName(F);
  End;
  CardLbl := S;
End;

Function FullName(I : LongInt) : String;
Var S : String;
Begin
  S := TrimS(Con[I]^[0] + ' ' + Con[I]^[1]);
  If S = '' Then S := Con[I]^[2];
  If S = '' Then S := Con[I]^[10];
  If S = '' Then S := '(sans nom)';
  FullName := S;
End;

Function SortName(K : LongInt) : String;
Var S : String;
Begin
  Case K Of
    0 : S := 'nom';
    1 : S := 'pr'#130'nom';
    2 : S := 'adresse de messagerie';
    3 : S := 't'#130'l'#130'phone au bureau';
    4 : S := 't'#130'l'#130'phone au domicile';
  Else
    S := 'soci'#130't'#130;
  End;
  SortName := S;
End;

Function SortKey(I : LongInt) : String;
Var S : String;
Begin
  Case SortBy Of
    1 : S := Con[I]^[0] + ' ' + Con[I]^[1];
    2 : S := Con[I]^[2];
    3 : S := Con[I]^[4];
    4 : S := Con[I]^[3];
    5 : S := Con[I]^[10] + ' ' + Con[I]^[1] + ' ' + Con[I]^[0];
  Else
    S := Con[I]^[1] + ' ' + Con[I]^[0];
  End;
  S := TrimS(S);
  { les fiches sans cette cle vont a la fin }
  If S = '' Then S := #255 + FullName(I);
  SortKey := Copy(FoldS(S), 1, 80);
End;

{ tri par insertion (stable), la fiche choisie reste choisie }
Procedure SortList;
Var I, J : LongInt; P, SelP : PContact; K : String;
Begin
  If NCon <= 0 Then Exit;
  SelP := Nil;
  If (Sel >= 0) And (Sel < NCon) Then SelP := Con[Sel];
  For I := 0 To NCon - 1 Do Keys^[I] := SortKey(I);
  For I := 1 To NCon - 1 Do
  Begin
    P := Con[I]; K := Keys^[I];
    J := I - 1;
    While (J >= 0) And (((Not SortDesc) And (Keys^[J] > K)) Or (SortDesc And (Keys^[J] < K))) Do
    Begin
      Con[J + 1] := Con[J];
      Keys^[J + 1] := Keys^[J];
      Dec(J);
    End;
    Con[J + 1] := P;
    Keys^[J + 1] := K;
  End;
  If SelP <> Nil Then
    For I := 0 To NCon - 1 Do
      If Con[I] = SelP Then Sel := I;
End;

Function NewContact : LongInt;
Var P : PContact; F : LongInt;
Begin
  NewContact := -1;
  If NCon >= MaxCon Then Exit;
  GetMem(P, SizeOf(TContact));
  If P = Nil Then Exit;
  For F := 0 To NFld - 1 Do P^[F] := '';
  Con[NCon] := P;
  NewContact := NCon;
  Inc(NCon);
End;

Procedure DropContact(I : LongInt);
Var K : LongInt;
Begin
  If (I < 0) Or (I >= NCon) Then Exit;
  FreeMem(Con[I], SizeOf(TContact));
  For K := I To NCon - 2 Do Con[K] := Con[K + 1];
  Dec(NCon);
End;

Function IsEmpty(I : LongInt) : Boolean;
Var F : LongInt; E : Boolean;
Begin
  E := True;
  For F := 0 To NFld - 1 Do
    If TrimS(Con[I]^[F]) <> '' Then E := False;
  IsEmpty := E;
End;

{ ==================================================================== }
{ Fichiers                                                              }
{ ==================================================================== }

Var
  FMem, FLen, FPos : LongInt;          { fichier lu en memoire }
  LnA, LnN : LongInt;                  { ligne courante (adresse, longueur) }
  WrH, WrLen : LongInt;
  WrOk : Boolean;
  WrBuf : Array[0..8191] Of Byte;

{ taille d'un fichier, -1 s'il n'existe pas, -2 pour un repertoire }
Function PathSize(Name : String) : LongInt;
Var B : Array[0..63] Of Byte;
Begin
  While (Length(Name) > 3) And (Name[Length(Name)] = '\') Do Delete(Name, Length(Name), 1);
  ZeroB(LongInt(@B), 64);
  If DosQueryPathInfo(Z(Name), 1, LongInt(@B), 24) <> 0 Then PathSize := -1
  Else If (B[20] And $10) <> 0 Then PathSize := -2
  Else PathSize := B[12] + B[13] * 256 + B[14] * 65536 + B[15] * 16777216;
End;

Procedure FileFree;
Begin
  If FMem <> 0 Then Dummy := DosFreeMem(FMem);
  FMem := 0; FLen := 0; FPos := 0;
End;

{ lit tout le fichier en memoire (4 Mo au plus) }
Function FileLoad(P : String) : Boolean;
Var H, A, N, Sz : LongInt;
Begin
  FileLoad := False;
  FileFree;
  Sz := PathSize(P);
  If Sz < 0 Then Exit;
  If Sz > 4194304 Then Sz := 4194304;
  FMem := NewMem(Sz + 16);
  If FMem = 0 Then Exit;
  H := 0; A := 0;
  If DosOpen(Z(P), LongInt(@H), LongInt(@A), 0, 0, 1, $40, 0) <> 0 Then
  Begin
    FileFree;
    Exit;
  End;
  N := 0;
  If Sz > 0 Then Dummy := DosRead(H, FMem, Sz, LongInt(@N));
  Dummy := DosClose(H);
  FLen := MaxI(0, MinI(N, Sz));
  FPos := 0;
  { marque d'ordre UTF-8 }
  If (FLen >= 3) And (PByt(FMem)^ = $EF) And (PByt(FMem + 1)^ = $BB) And (PByt(FMem + 2)^ = $BF) Then FPos := 3;
  FileLoad := True;
End;

{ ligne suivante du fichier en memoire (sans CR LF) : LnA, LnN }
Function NextLine : Boolean;
Var B : LongInt;
Begin
  NextLine := False;
  If FPos >= FLen Then Exit;
  LnA := FMem + FPos; LnN := 0;
  While FPos < FLen Do
  Begin
    B := PByt(FMem + FPos)^;
    Inc(FPos);
    If B = 10 Then Break;
    Inc(LnN);
  End;
  If (LnN > 0) And (PByt(LnA + LnN - 1)^ = 13) Then Dec(LnN);
  NextLine := True;
End;

Function WrOpen(P : String) : Boolean;
Var A : LongInt;
Begin
  WrH := 0; A := 0; WrLen := 0;
  WrOk := DosOpen(Z(P), LongInt(@WrH), LongInt(@A), 0, 0, $12, $41, 0) = 0;
  WrOpen := WrOk;
End;

Procedure WrFlush;
Var W : LongInt;
Begin
  If WrLen > 0 Then
  Begin
    W := 0;
    Dummy := DosWrite(WrH, LongInt(@WrBuf), WrLen, LongInt(@W));
    If W <> WrLen Then WrOk := False;
  End;
  WrLen := 0;
End;

Procedure WStr(S : String);
Var K : LongInt;
Begin
  If WrLen + Length(S) > SizeOf(WrBuf) Then WrFlush;
  For K := 1 To Length(S) Do
  Begin
    WrBuf[WrLen] := Ord(S[K]);
    Inc(WrLen);
  End;
End;

Function WrClose : Boolean;
Begin
  WrFlush;
  Dummy := DosClose(WrH);
  WrClose := WrOk;
End;

{ ---------------------------------------------------- CARNET.WAB ---- }

Procedure LoadBook;
Var I, F, K, St, Cs : LongInt; S : String;
Begin
  NCon := 0;
  If Not FileLoad(DataPath) Then Exit;
  Cs := GuessCs(FMem + FPos, FLen - FPos);
  While NextLine Do
  Begin
    If LnN = 0 Then Continue;
    S := DecodeStr(LnA, MinI(LnN, 20), 0);
    If Copy(S, 1, 7) = 'PASDOWS' Then Continue;
    I := NewContact;
    If I < 0 Then Break;
    F := 0; St := 0;
    For K := 0 To LnN Do
      If (K = LnN) Or (PByt(LnA + K)^ = 9) Then
      Begin
        If F < NFld Then Con[I]^[F] := Copy(DecodeStr(LnA + St, K - St, Cs), 1, 79);
        Inc(F);
        St := K + 1;
      End;
    If IsEmpty(I) Then DropContact(I);
  End;
  FileFree;
  SortList;
End;

Function SaveBook : Boolean;
Var I, F : LongInt; S : String;
Begin
  SaveBook := False;
  If Not WrOpen(DataPath) Then Exit;
  WStr('PASDOWS-WAB 1'#13#10);
  For I := 0 To NCon - 1 Do
  Begin
    For F := 0 To NFld - 1 Do
    Begin
      If F > 0 Then WStr(#9);
      S := Con[I]^[F];
      { pas de tabulation dans un champ }
      While Pos(#9, S) > 0 Do S[Pos(#9, S)] := ' ';
      WStr(ToAnsi(S));
    End;
    WStr(#13#10);
  End;
  If WrClose Then
  Begin
    Dirty := False;
    SaveBook := True;
  End;
End;

{ ----------------------------------------------------------- CSV ---- }

Function CsvField(S : String) : String;
Var K : LongInt; R : String;
Begin
  If (Pos(',', S) = 0) And (Pos('"', S) = 0) And (Pos(';', S) = 0) Then R := S
  Else
  Begin
    R := '"';
    For K := 1 To Length(S) Do
      If S[K] = '"' Then R := R + '""' Else R := R + S[K];
    R := R + '"';
  End;
  CsvField := R;
End;

Function ExportCsv(P : String) : Boolean;
Var I, F : LongInt;
Begin
  ExportCsv := False;
  If Not WrOpen(P) Then Exit;
  For F := 0 To NFld - 1 Do
  Begin
    If F > 0 Then WStr(',');
    WStr(ToAnsi(CsvField(FldName(F))));
  End;
  WStr(#13#10);
  For I := 0 To NCon - 1 Do
  Begin
    For F := 0 To NFld - 1 Do
    Begin
      If F > 0 Then WStr(',');
      WStr(ToAnsi(CsvField(Con[I]^[F])));
    End;
    WStr(#13#10);
  End;
  ExportCsv := WrClose;
End;

{ nom de colonne ramene a ses lettres et chiffres, en majuscules }
Function HdrKey(S : String) : String;
Var K : LongInt; R : String;
Begin
  S := FoldS(S);
  R := '';
  For K := 1 To Length(S) Do
    If S[K] In ['A'..'Z', '0'..'9'] Then R := R + S[K];
  HdrKey := R;
End;

{ autres noms d'une colonne (Windows, Outlook, Outlink...) }
Function CsvAlias(F : LongInt) : String;
Var S : String;
Begin
  Case F Of
    0 : S := '|PRENOM|FIRSTNAME|GIVENNAME|';
    1 : S := '|NOM|LASTNAME|SURNAME|FAMILYNAME|NOMDEFAMILLE|';
    2 : S := '|ADRESSEDEMESSAGERIE|MESSAGERIE|EMAIL|EMAILADDRESS|COURRIEL|ADRESSEEMAIL|ADRESSEDECOURRIEL|' +
             'EMAIL1|EMAIL1ADDRESS|ADRESSEDEMESSAGERIE1|MAIL|';
    3 : S := '|TELEPHONEDOMICILE|TELDOMICILE|HOMEPHONE|PHONE|TELEPHONE|TELEPHONEPERSONNEL|';
    4 : S := '|TELEPHONEBUREAU|TELBUREAU|BUSINESSPHONE|WORKPHONE|PHONEWORK|TELEPHONETRAVAIL|' +
             'TELEPHONEPROFESSIONNEL|';
    5 : S := '|TELEPHONEMOBILE|TELMOBILE|MOBILEPHONE|PHONEMOBILE|MOBILE|CELLULAIRE|PORTABLE|TELEPHONEPORTABLE|';
    6 : S := '|ADRESSE|ADDRESS|RUE|STREET|HOMESTREET|BUSINESSSTREET|RUEDOMICILE|RUEBUREAU|';
    7 : S := '|VILLE|CITY|HOMECITY|BUSINESSCITY|VILLEDOMICILE|VILLEBUREAU|';
    8 : S := '|CODEPOSTAL|POSTALCODE|ZIP|ZIPCODE|HOMEPOSTALCODE|BUSINESSPOSTALCODE|CODEPOSTALDOMICILE|' +
             'CODEPOSTALBUREAU|';
    9 : S := '|PAYS|COUNTRY|PAYSREGION|COUNTRYREGION|HOMECOUNTRY|BUSINESSCOUNTRY|';
    10 : S := '|SOCIETE|COMPANY|ENTREPRISE|ORGANISATION|ORGANIZATION|';
    11 : S := '|FONCTION|JOBTITLE|TITRE|TITLE|POSTE|';
  Else
    S := '|REMARQUES|NOTES|NOTE|COMMENTAIRES|COMMENTAIRE|';
  End;
  CsvAlias := S;
End;

{ importe un fichier CSV ; rend le nombre de contacts ajoutes }
Function ImportCsv(P : String) : LongInt;
Var V, Hk : String; K, F, I, N, Sep, Cs, B : LongInt; Q, Hdr : Boolean; Map : Array[0..63] Of LongInt;
Begin
  ImportCsv := 0;
  If Not FileLoad(P) Then Exit;
  Cs := GuessCs(FMem + FPos, FLen - FPos);
  N := 0; Hdr := True; Sep := Ord(',');
  For K := 0 To 63 Do Map[K] := -1;
  While NextLine Do
  Begin
    If LnN = 0 Then Continue;
    If Hdr Then
    Begin
      { separateur : virgule, point-virgule (Excel en francais) ou tabulation }
      Sep := Ord(',');
      I := 0; F := 0; B := 0;
      For K := 0 To LnN - 1 Do
        Case PByt(LnA + K)^ Of
          44 : Inc(I);
          59 : Inc(F);
          9 : Inc(B);
        End;
      If (F > I) And (F >= B) Then Sep := Ord(';')
      Else If (B > I) And (B > F) Then Sep := 9;
      I := -1;
    End
    Else
    Begin
      I := NewContact;
      If I < 0 Then Break;
    End;
    F := 0; V := ''; Q := False; K := 0;
    While K <= LnN Do
    Begin
      If K < LnN Then B := PByt(LnA + K)^ Else B := -1;
      If (B >= 0) And Q Then
      Begin
        If B = 34 Then
        Begin
          If (K + 1 < LnN) And (PByt(LnA + K + 1)^ = 34) Then
          Begin
            If Length(V) < 255 Then V := V + '"';
            Inc(K);
          End
          Else Q := False;
        End
        Else If Length(V) < 255 Then V := V + Chr(B);
      End
      Else If B = 34 Then Q := True
      Else If (B < 0) Or (B = Sep) Then
      Begin
        If F <= 63 Then
        Begin
          V := TrimS(DecodeS(V, Cs));
          If Hdr Then
          Begin
            Hk := '|' + HdrKey(V) + '|';
            For B := NFld - 1 DownTo 0 Do
              If Pos(Hk, CsvAlias(B)) > 0 Then Map[F] := B;
          End
          Else If Map[F] >= 0 Then
            If Con[I]^[Map[F]] = '' Then Con[I]^[Map[F]] := Copy(V, 1, 79);
        End;
        Inc(F); V := '';
      End
      Else If Length(V) < 255 Then V := V + Chr(B);
      Inc(K);
    End;
    If Hdr Then
    Begin
      Hdr := False;
      { sans entete reconnue : l'ordre du carnet, la ligne est un contact }
      B := 0;
      For K := 0 To 63 Do If Map[K] >= 0 Then Inc(B);
      If B = 0 Then
      Begin
        For K := 0 To NFld - 1 Do Map[K] := K;
        FPos := LnA - FMem;
      End;
    End
    Else If IsEmpty(I) Then DropContact(I)
    Else Inc(N);
  End;
  FileFree;
  SortList;
  ImportCsv := N;
End;

{ --------------------------------------------------------- vCard ---- }

{ echappement d'une valeur vCard (\ , ; et fin de ligne) }
Function VEsc(S : String) : String;
Var K : LongInt; R : String;
Begin
  R := '';
  For K := 1 To Length(S) Do
    If S[K] In ['\', ',', ';'] Then R := R + '\' + S[K] Else R := R + S[K];
  VEsc := R;
End;

Function VUnEsc(S : String) : String;
Var K : LongInt; R : String;
Begin
  R := ''; K := 1;
  While K <= Length(S) Do
  Begin
    If (S[K] = '\') And (K < Length(S)) Then
    Begin
      Inc(K);
      If (S[K] = 'n') Or (S[K] = 'N') Then R := R + ' ' Else R := R + S[K];
    End
    Else R := R + S[K];
    Inc(K);
  End;
  VUnEsc := R;
End;

{ composante K (a partir de 0) d'une valeur structuree (separateur ;) }
Function VPart(S : String; K : LongInt) : String;
Var I, N, St : LongInt; R : String;
Begin
  R := ''; N := 0; St := 1; I := 1;
  While I <= Length(S) + 1 Do
  Begin
    If (I > Length(S)) Or (S[I] = ';') Then
    Begin
      If N = K Then R := Copy(S, St, I - St);
      Inc(N);
      St := I + 1;
    End
    Else If S[I] = '\' Then Inc(I);
    Inc(I);
  End;
  VPart := TrimS(VUnEsc(R));
End;

Procedure VLine(S : String);
Begin
  WStr(S + #13#10);
End;

Procedure VCardOut(I : LongInt);
Var Fn : String;
Begin
  VLine('BEGIN:VCARD');
  VLine('VERSION:3.0');
  VLine('N:' + ToUtf8(VEsc(Con[I]^[1])) + ';' + ToUtf8(VEsc(Con[I]^[0])) + ';;;');
  Fn := TrimS(Con[I]^[0] + ' ' + Con[I]^[1]);
  If Fn = '' Then Fn := Con[I]^[10];
  If Fn = '' Then Fn := Con[I]^[2];
  VLine('FN:' + ToUtf8(VEsc(Fn)));
  If Con[I]^[2] <> '' Then VLine('EMAIL;TYPE=INTERNET:' + ToUtf8(Con[I]^[2]));
  If Con[I]^[3] <> '' Then VLine('TEL;TYPE=HOME,VOICE:' + ToUtf8(Con[I]^[3]));
  If Con[I]^[4] <> '' Then VLine('TEL;TYPE=WORK,VOICE:' + ToUtf8(Con[I]^[4]));
  If Con[I]^[5] <> '' Then VLine('TEL;TYPE=CELL:' + ToUtf8(Con[I]^[5]));
  If (Con[I]^[6] <> '') Or (Con[I]^[7] <> '') Or (Con[I]^[8] <> '') Or (Con[I]^[9] <> '') Then
    VLine('ADR;TYPE=HOME:;;' + ToUtf8(VEsc(Con[I]^[6])) + ';' + ToUtf8(VEsc(Con[I]^[7])) + ';;' +
          ToUtf8(VEsc(Con[I]^[8])) + ';' + ToUtf8(VEsc(Con[I]^[9])));
  If Con[I]^[10] <> '' Then VLine('ORG:' + ToUtf8(VEsc(Con[I]^[10])));
  If Con[I]^[11] <> '' Then VLine('TITLE:' + ToUtf8(VEsc(Con[I]^[11])));
  If Con[I]^[12] <> '' Then VLine('NOTE:' + ToUtf8(VEsc(Con[I]^[12])));
  VLine('END:VCARD');
End;

{ One : -1 tout le carnet, sinon le contact One }
Function ExportVcf(P : String; One : LongInt) : Boolean;
Var I : LongInt;
Begin
  ExportVcf := False;
  If Not WrOpen(P) Then Exit;
  If One >= 0 Then VCardOut(One)
  Else For I := 0 To NCon - 1 Do VCardOut(I);
  ExportVcf := WrClose;
End;

Var
  VBuf : Array[0..4095] Of Byte;       { ligne logique (lignes repliees jointes) }
  VLen : LongInt;

Function HexV(B : LongInt) : LongInt;
Begin
  Case B Of
    48..57 : HexV := B - 48;
    65..70 : HexV := B - 55;
    97..102 : HexV := B - 87;
  Else
    HexV := -1;
  End;
End;

{ propriete vCard (VBuf, VLen) appliquee au contact I }
Procedure VProp(I, Cs : LongInt);
Var K, C, St, N, A, B : LongInt; Nm, V, S : String; Qp : Boolean;
Begin
  { nom et parametres : avant le premier ':' }
  C := -1;
  For K := VLen - 1 DownTo 0 Do
    If VBuf[K] = 58 Then C := K;
  If C <= 0 Then Exit;
  Nm := UpS(DecodeStr(LongInt(@VBuf), MinI(C, 255), 0));
  { groupe (item1.EMAIL) }
  K := Pos('.', Nm);
  If (K > 0) And (K < Pos(';', Nm + ';')) Then Delete(Nm, 1, K);
  Qp := Pos('QUOTED-PRINTABLE', Nm) > 0;
  If Pos('CHARSET=UTF-8', Nm) > 0 Then Cs := 1
  Else If Pos('CHARSET=', Nm) > 0 Then Cs := 2;
  { valeur : decodage quoted-printable (vCard 2.1) puis du codage }
  St := C + 1; N := 0;
  K := St;
  While K < VLen Do
  Begin
    B := VBuf[K];
    If Qp And (B = 61) And (K + 2 < VLen) And (HexV(VBuf[K + 1]) >= 0) And (HexV(VBuf[K + 2]) >= 0) Then
    Begin
      B := HexV(VBuf[K + 1]) * 16 + HexV(VBuf[K + 2]);
      K := K + 2;
    End;
    VBuf[St + N] := B;
    Inc(N);
    Inc(K);
  End;
  V := DecodeStr(LongInt(@VBuf) + St, N, Cs);
  K := Pos(';', Nm);
  If K > 0 Then
  Begin
    S := Copy(Nm, K, 255);
    Nm := Copy(Nm, 1, K - 1);
  End
  Else S := '';
  If Nm = 'N' Then
  Begin
    If Con[I]^[1] = '' Then Con[I]^[1] := Copy(VPart(V, 0), 1, 79);
    If Con[I]^[0] = '' Then Con[I]^[0] := Copy(TrimS(VPart(V, 1) + ' ' + VPart(V, 2)), 1, 79);
  End
  Else If Nm = 'FN' Then
  Begin
    { nom complet : utilise seulement sans N (voir VDone) }
    Keys^[MaxCon - 1] := Copy(VUnEsc(V), 1, 80);
  End
  Else If Nm = 'EMAIL' Then
  Begin
    If Con[I]^[2] = '' Then Con[I]^[2] := Copy(TrimS(VUnEsc(V)), 1, 79);
  End
  Else If Nm = 'TEL' Then
  Begin
    V := Copy(TrimS(VUnEsc(V)), 1, 79);
    If Copy(V, 1, 4) = 'tel:' Then Delete(V, 1, 4);
    If (Pos('CELL', S) > 0) Or (Pos('MOBILE', S) > 0) Then A := 5
    Else If Pos('WORK', S) > 0 Then A := 4
    Else If Pos('HOME', S) > 0 Then A := 3
    Else If Pos('FAX', S) > 0 Then A := -1
    Else If Con[I]^[3] = '' Then A := 3
    Else A := 4;
    If A >= 0 Then
      If Con[I]^[A] = '' Then Con[I]^[A] := V;
  End
  Else If Nm = 'ADR' Then
  Begin
    If (Con[I]^[6] = '') And (Con[I]^[7] = '') Then
    Begin
      Con[I]^[6] := Copy(TrimS(VPart(V, 2) + ' ' + VPart(V, 1)), 1, 79);
      Con[I]^[7] := Copy(VPart(V, 3), 1, 79);
      Con[I]^[8] := Copy(VPart(V, 5), 1, 79);
      Con[I]^[9] := Copy(VPart(V, 6), 1, 79);
      If Con[I]^[8] = '' Then Con[I]^[8] := Copy(VPart(V, 4), 1, 79);
    End;
  End
  Else If Nm = 'ORG' Then Con[I]^[10] := Copy(VPart(V, 0), 1, 79)
  Else If Nm = 'TITLE' Then Con[I]^[11] := Copy(TrimS(VUnEsc(V)), 1, 79)
  Else If Nm = 'NOTE' Then Con[I]^[12] := Copy(TrimS(VUnEsc(V)), 1, 79);
End;

{ fin d'une carte : sans N, le nom vient de FN (dernier mot = nom) }
Procedure VDone(I : LongInt);
Var S : String; K : LongInt;
Begin
  If (Con[I]^[0] = '') And (Con[I]^[1] = '') Then
  Begin
    S := TrimS(Keys^[MaxCon - 1]);
    K := Length(S);
    While (K > 0) And (S[K] <> ' ') Do Dec(K);
    If K = 0 Then Con[I]^[1] := Copy(S, 1, 79)
    Else
    Begin
      Con[I]^[0] := Copy(TrimS(Copy(S, 1, K - 1)), 1, 79);
      Con[I]^[1] := Copy(S, K + 1, 79);
    End;
  End;
End;

Function ImportVcf(P : String) : LongInt;
Var I, N, Cs, K : LongInt; More : Boolean; S : String;

  Procedure Flush;
  Begin
    If VLen = 0 Then Exit;
    S := UpS(TrimS(DecodeStr(LongInt(@VBuf), MinI(VLen, 40), 0)));
    If S = 'BEGIN:VCARD' Then
    Begin
      If I >= 0 Then
      Begin
        If IsEmpty(I) Then DropContact(I) Else Inc(N);
      End;
      I := NewContact;
      Keys^[MaxCon - 1] := '';
    End
    Else If S = 'END:VCARD' Then
    Begin
      If I >= 0 Then
      Begin
        VDone(I);
        If IsEmpty(I) Then DropContact(I) Else Inc(N);
      End;
      I := -1;
    End
    Else If I >= 0 Then VProp(I, Cs);
    VLen := 0;
  End;

Begin
  ImportVcf := 0;
  If Not FileLoad(P) Then Exit;
  Cs := GuessCs(FMem + FPos, FLen - FPos);
  I := -1; N := 0; VLen := 0;
  Repeat
    More := NextLine;
    If More And (LnN > 0) And ((PByt(LnA)^ = 32) Or (PByt(LnA)^ = 9)) And (VLen > 0) Then
    Begin
      { ligne repliee : suite de la precedente }
      For K := 1 To LnN - 1 Do
        If VLen < SizeOf(VBuf) Then
        Begin
          VBuf[VLen] := PByt(LnA + K)^;
          Inc(VLen);
        End;
    End
    Else
    Begin
      { quoted-printable : '=' en fin de ligne joint la ligne suivante }
      If (VLen > 0) And (VBuf[VLen - 1] = 61) And More Then
      Begin
        Dec(VLen);
        For K := 0 To LnN - 1 Do
          If VLen < SizeOf(VBuf) Then
          Begin
            VBuf[VLen] := PByt(LnA + K)^;
            Inc(VLen);
          End;
      End
      Else
      Begin
        Flush;
        If More Then
          For K := 0 To LnN - 1 Do
            If VLen < SizeOf(VBuf) Then
            Begin
              VBuf[VLen] := PByt(LnA + K)^;
              Inc(VLen);
            End;
      End;
    End;
  Until Not More;
  Flush;
  If I >= 0 Then
  Begin
    VDone(I);
    If IsEmpty(I) Then DropContact(I) Else Inc(N);
  End;
  FileFree;
  SortList;
  ImportVcf := N;
End;

{ ==================================================================== }
{ Dessin : primitives (coordonnees vers le bas depuis le haut)          }
{ ==================================================================== }

Var
  PaintH, CW, CH, ListY, NRowsV : LongInt;

Procedure Bar(Hps, X1, Y1, X2, Y2, C : LongInt);
Var P : Array[0..1] Of LongInt;
Begin
  If (X2 <= X1) Or (Y2 <= Y1) Then Exit;
  Dummy := GpiSetColor(Hps, C);
  P[0] := X1; P[1] := PaintH - Y2;
  Dummy := GpiMove(Hps, LongInt(@P[0]));
  P[0] := X2 - 1; P[1] := PaintH - Y1 - 1;
  Dummy := GpiBox(Hps, 3, LongInt(@P[0]), 0, 0);
End;

Procedure Line(Hps, X1, Y1, X2, Y2, C : LongInt);
Var P : Array[0..1] Of LongInt;
Begin
  Dummy := GpiSetColor(Hps, C);
  P[0] := X1; P[1] := PaintH - 1 - Y1;
  Dummy := GpiMove(Hps, LongInt(@P[0]));
  P[0] := X2; P[1] := PaintH - 1 - Y2;
  Dummy := GpiLine(Hps, LongInt(@P[0]));
End;

{ cadre en relief (Up) ou en creux }
Procedure Bevel(Hps, X1, Y1, X2, Y2 : LongInt; Up : Boolean);
Var A, B : LongInt;
Begin
  If Up Then
  Begin
    A := ClrHi; B := ClrShadow;
  End
  Else
  Begin
    A := ClrShadow; B := ClrHi;
  End;
  Line(Hps, X1, Y1, X2 - 1, Y1, A);
  Line(Hps, X1, Y1, X1, Y2 - 1, A);
  Line(Hps, X1, Y2 - 1, X2 - 1, Y2 - 1, B);
  Line(Hps, X2 - 1, Y1, X2 - 1, Y2 - 1, B);
End;

Procedure Txt(Hps, X, Y : LongInt; S : String; C : LongInt);
Var P : Array[0..1] Of LongInt; K : LongInt;
Begin
  If S = '' Then Exit;
  For K := 1 To Length(S) Do
    If Ord(S[K]) >= 128 Then S[K] := Chr(PmChar(Ord(S[K])));
  PutZ(LongInt(@TxtBuf), S);
  Dummy := GpiSetColor(Hps, C);
  P[0] := X; P[1] := PaintH - Y - 12;
  Dummy := GpiCharStringAt(Hps, LongInt(@P[0]), Length(S), LongInt(@TxtBuf));
End;

{ texte coupe a W points (..) }
Function Fit(S : String; W : LongInt) : String;
Var N : LongInt;
Begin
  N := W Div ChW;
  If N < 1 Then N := 0;
  If Length(S) > N Then
  Begin
    If N > 3 Then S := Copy(S, 1, N - 2) + '..' Else S := Copy(S, 1, N);
  End;
  Fit := S;
End;

{ ==================================================================== }
{ Liste des contacts                                                    }
{ ==================================================================== }

{ debut de la colonne K (0 a 3), 4 : fin de la liste }
Function ColX(K : LongInt) : LongInt;
Var W, X : LongInt;
Begin
  W := CW - SbW - 8;
  Case K Of
    0 : X := 6;
    1 : X := 6 + (W * 30) Div 100;
    2 : X := 6 + (W * 64) Div 100;
    3 : X := 6 + (W * 82) Div 100;
  Else
    X := CW - SbW - 2;
  End;
  ColX := X;
End;

{ cle de tri d'une colonne }
Function ColSort(K : LongInt) : LongInt;
Begin
  Case K Of
    0 : ColSort := 0;
    1 : ColSort := 2;
    2 : ColSort := 3;
  Else
    ColSort := 4;
  End;
End;

Function ColTitle(K : LongInt) : String;
Var S : String;
Begin
  Case K Of
    0 : S := 'Nom';
    1 : S := 'Adresse de messagerie';
    2 : S := 'T'#130'l. bureau';
  Else
    S := 'T'#130'l. domicile';
  End;
  ColTitle := S;
End;

Procedure Layout;
Var Rc : Array[0..3] Of LongInt; K, X, W : LongInt;
Begin
  Rc[2] := 0; Rc[3] := 0;
  Dummy := WinQueryWindowRect(MainWnd, LongInt(@Rc));
  CW := Rc[2]; CH := Rc[3];
  ListY := TbH + 52;
  NRowsV := MaxI(1, (CH - StH - ListY - HdrH - 4) Div RowH);
  { boutons de la barre d'outils (coordonnees de PM : origine en bas) }
  X := 6;
  For K := 0 To 3 Do
    If BtnH[K] <> 0 Then
    Begin
      Case K Of
        0 : W := 15;
        1 : W := 11;
        2 : W := 9;
      Else
        W := 10;
      End;
      W := W * ChW + 20;
      Dummy := WinSetWindowPos(BtnH[K], HWND_TOP, X, CH - 4 - 28, W, 28, SWP_MOVE Or SWP_SIZE Or SWP_SHOW);
      X := X + W + 6;
    End;
  Dummy := WinSetWindowPos(SrchEf, HWND_TOP, 8, CH - TbH - 46, MinI(300, CW - 20), 20,
                           SWP_MOVE Or SWP_SIZE Or SWP_SHOW);
  Dummy := WinSetWindowPos(VSb, HWND_TOP, CW - SbW - 2, StH + 2, SbW, MaxI(10, CH - StH - ListY - 3),
                           SWP_MOVE Or SWP_SIZE Or SWP_SHOW);
End;

Procedure Invalidate;
Begin
  If MainWnd <> 0 Then Dummy := WinInvalidateRect(MainWnd, 0, 0);
End;

Procedure SyncScroll;
Var N : LongInt;
Begin
  If VSb = 0 Then Exit;
  N := MaxI(0, NCon - NRowsV);
  If Top > N Then Top := N;
  If Top < 0 Then Top := 0;
  Dummy := WinSendMsg(VSb, SBM_SETSCROLLBAR, Top, Mk2(0, N));
  Dummy := WinSendMsg(VSb, SBM_SETTHUMBSIZE, Mk2(MinI(NRowsV, MaxI(1, NCon)), MaxI(1, NCon)), 0);
End;

Procedure UpdateMenus; Forward;

{ la fiche choisie est visible ; barre de defilement, menus, dessin }
Procedure Refresh;
Begin
  If Sel >= NCon Then Sel := NCon - 1;
  If (Sel < 0) And (NCon > 0) Then Sel := 0;
  If (Sel >= 0) And (Sel < Top) Then Top := Sel;
  If Sel >= Top + NRowsV Then Top := Sel - NRowsV + 1;
  SyncScroll;
  UpdateMenus;
  Invalidate;
End;

Procedure PaintAll(H : LongInt);
Var Hps, I, R, Y, K, X1, X2, Fg, Bg, C : LongInt; Rc : Array[0..3] Of LongInt; S : String;
Begin
  Rc[0] := 0; Rc[1] := 0; Rc[2] := CW; Rc[3] := CH;
  Hps := WinBeginPaint(H, 0, LongInt(@Rc));
  If Hps = 0 Then Exit;
  PaintH := CH;
  Dummy := GpiCreateLogColorTable(Hps, 0, 3, 0, 0, 0);
  { fond, barre d'outils }
  Bar(Hps, 0, 0, CW, ListY - 2, ClrFace);
  Line(Hps, 0, TbH, CW - 1, TbH, ClrShadow);
  Line(Hps, 0, TbH + 1, CW - 1, TbH + 1, ClrHi);
  Txt(Hps, 8, TbH + 8, 'Tapez le nom ou s'#130'lectionnez-le dans la liste :', ClrDark);
  { liste : cadre en creux, entete des colonnes }
  Bar(Hps, 0, ListY - 2, 2, CH - StH, ClrFace);
  Bar(Hps, CW - SbW - 2, ListY - 2, CW, CH - StH, ClrFace);
  Bevel(Hps, 1, ListY - 1, CW - SbW - 1, CH - StH - 1, False);
  Y := ListY;
  For K := 0 To 3 Do
  Begin
    X1 := ColX(K); X2 := ColX(K + 1);
    If K = 0 Then X1 := 2;
    Bar(Hps, X1, Y, X2, Y + HdrH, ClrFace);
    Bevel(Hps, X1, Y, X2, Y + HdrH, True);
    S := Fit(ColTitle(K), X2 - X1 - 18);
    Txt(Hps, MaxI(X1 + 4, ColX(K)), Y + 2, S, ClrDark);
    { triangle de la colonne de tri }
    If ColSort(K) = SortBy Then
    Begin
      C := X2 - 12;
      For I := 0 To 3 Do
        If SortDesc Then Line(Hps, C - I, Y + 13 - I, C + I, Y + 13 - I, ClrDark)
        Else Line(Hps, C - I, Y + 7 + I, C + I, Y + 7 + I, ClrDark);
    End;
  End;
  Y := ListY + HdrH;
  Bar(Hps, 2, Y, CW - SbW - 2, CH - StH - 2, ClrWhite);
  For R := 0 To NRowsV - 1 Do
  Begin
    I := Top + R;
    If I >= NCon Then Break;
    Y := ListY + HdrH + 1 + R * RowH;
    If I = Sel Then
    Begin
      Bg := ClrNavy; Fg := ClrWhite;
    End
    Else
    Begin
      Bg := ClrWhite; Fg := ClrDark;
    End;
    If I = Sel Then Bar(Hps, 2, Y, CW - SbW - 2, Y + RowH, Bg);
    Txt(Hps, ColX(0), Y + 1, Fit(FullName(I), ColX(1) - ColX(0) - 4), Fg);
    Txt(Hps, ColX(1), Y + 1, Fit(Con[I]^[2], ColX(2) - ColX(1) - 4), Fg);
    Txt(Hps, ColX(2), Y + 1, Fit(Con[I]^[4], ColX(3) - ColX(2) - 4), Fg);
    Txt(Hps, ColX(3), Y + 1, Fit(Con[I]^[3], ColX(4) - ColX(3) - 4), Fg);
  End;
  { barre d'etat : deux cases en creux }
  Y := CH - StH;
  Bar(Hps, 0, Y, CW, CH, ClrFace);
  X1 := MinI(200, CW Div 3);
  Bevel(Hps, 2, Y + 2, X1, CH - 2, False);
  Bevel(Hps, X1 + 4, Y + 2, CW - 2, CH - 2, False);
  If NCon = 1 Then S := '1 contact' Else S := IStr(NCon) + ' contacts';
  Txt(Hps, 8, Y + 4, S, ClrDark);
  If Activity <> '' Then S := Activity Else S := DataPath;
  Txt(Hps, X1 + 10, Y + 4, Fit(S, CW - X1 - 18), ClrDark);
  Dummy := WinEndPaint(Hps);
End;

Function RowAt(Y : LongInt) : LongInt;
Var R : LongInt;
Begin
  R := -1;
  If Y >= ListY + HdrH + 1 Then
  Begin
    R := (Y - ListY - HdrH - 1) Div RowH;
    If R >= NRowsV Then R := -1 Else R := Top + R;
    If R >= NCon Then R := -1;
  End;
  RowAt := R;
End;

{ ==================================================================== }
{ Menus                                                                 }
{ ==================================================================== }

Var
  MnTpl : Array[0..8191] Of Byte;
  MnLen, MnCnt, MnDepth : LongInt;
  MnHdr, MnOuter : Array[0..3] Of LongInt;
  MenuBar, PopH : LongInt;
  SubH : Array[0..7] Of LongInt;

Procedure PutW(A, V : LongInt);
Begin
  PByt(A)^ := V And 255; PByt(A + 1)^ := (V Shr 8) And 255;
End;

Procedure MStart;
Begin
  MnLen := 6; MnCnt := 0; MnDepth := 0;
End;

Procedure MItemA(Id : LongInt; S : String; Attr : LongInt);
Begin
  If MnLen > 8000 Then Exit;
  If Id = 0 Then PutW(LongInt(@MnTpl) + MnLen, MIS_SEPARATOR) Else PutW(LongInt(@MnTpl) + MnLen, MIS_TEXT);
  PutW(LongInt(@MnTpl) + MnLen + 2, Attr);
  PutW(LongInt(@MnTpl) + MnLen + 4, Id);
  MnLen := MnLen + 6;
  If Id <> 0 Then
  Begin
    PutZ(LongInt(@MnTpl) + MnLen, S);
    MnLen := MnLen + Length(S) + 1;
  End;
  Inc(MnCnt);
End;

Procedure MItem(Id : LongInt; S : String);
Begin
  MItemA(Id, S, 0);
End;

Procedure MSep;
Begin
  MItemA(0, '', 0);
End;

Procedure MSubBegin(Id : LongInt; S : String);
Begin
  PutW(LongInt(@MnTpl) + MnLen, MIS_TEXT Or MIS_SUBMENU);
  PutW(LongInt(@MnTpl) + MnLen + 2, 0);
  PutW(LongInt(@MnTpl) + MnLen + 4, Id);
  MnLen := MnLen + 6;
  PutZ(LongInt(@MnTpl) + MnLen, S);
  MnLen := MnLen + Length(S) + 1;
  MnOuter[MnDepth] := MnCnt + 1;
  MnHdr[MnDepth] := MnLen;
  Inc(MnDepth);
  MnLen := MnLen + 6;
  MnCnt := 0;
End;

Procedure MSubEnd;
Begin
  Dec(MnDepth);
  PutW(LongInt(@MnTpl) + MnHdr[MnDepth], MnLen - MnHdr[MnDepth]);
  PutW(LongInt(@MnTpl) + MnHdr[MnDepth] + 2, 0);
  PutW(LongInt(@MnTpl) + MnHdr[MnDepth] + 4, MnCnt);
  MnCnt := MnOuter[MnDepth];
End;

Function MDone(Owner : LongInt) : LongInt;
Begin
  PutW(LongInt(@MnTpl), MnLen); PutW(LongInt(@MnTpl) + 2, 0); PutW(LongInt(@MnTpl) + 4, MnCnt);
  MDone := WinCreateMenu(Owner, LongInt(@MnTpl));
End;

Procedure BuildMenuBar;
Var K : LongInt; It : Array[0..3] Of LongInt;
Begin
  MStart;
  MSubBegin(SM_FILE, '~Fichier');
  MItem(CM_NEW, '~Nouveau contact...'#9'Ctrl+N');
  MItem(CM_PROPS, '~Propri'#130't'#130's...'#9'Entr'#130'e');
  MItem(CM_DELETE, '~Supprimer'#9'Suppr');
  MSep;
  MItem(CM_IMPCSV, '~Importer un fichier CSV...');
  MItem(CM_IMPVCF, 'Importer des cartes ~vCard...');
  MItem(CM_EXPCSV, '~Exporter en CSV...');
  MItem(CM_EXPVCF, 'Exporter en v~Card...');
  MSep;
  MItem(CM_PRINT, 'Imp~rimer...'#9'Ctrl+P');
  MSep;
  MItem(CM_QUIT, '~Quitter'#9'F3');
  MSubEnd;
  MSubBegin(SM_EDIT, '~'#144'dition');
  MItem(CM_COPY, '~Copier la fiche'#9'Ctrl+C');
  MSep;
  MItem(CM_FIND, '~Rechercher...'#9'Ctrl+F');
  MItem(CM_FINDNEXT, 'Rechercher le ~suivant'#9'Ctrl+G');
  MItem(CM_TYPENAME, '~Taper le nom'#9'Ctrl+T');
  MSubEnd;
  MSubBegin(SM_VIEW, '~Affichage');
  For K := 0 To NSort - 1 Do
    Case K Of
      0 : MItem(CM_SORT0, 'Trier par ~nom');
      1 : MItem(CM_SORT0 + 1, 'Trier par ~pr'#130'nom');
      2 : MItem(CM_SORT0 + 2, 'Trier par ~adresse de messagerie');
      3 : MItem(CM_SORT0 + 3, 'Trier par t'#130'l'#130'phone au ~bureau');
      4 : MItem(CM_SORT0 + 4, 'Trier par t'#130'l'#130'phone au ~domicile');
      5 : MItem(CM_SORT0 + 5, 'Trier par ~soci'#130't'#130);
    End;
  MSep;
  MItem(CM_SORTDESC, 'Ordre ~d'#130'croissant');
  MSubEnd;
  MSubBegin(SM_HELP, 'Ai~de');
  MItem(CM_HELPUSE, '~Utilisation'#9'F1');
  MItem(CM_HELPKEYS, '~Touches du clavier');
  MSep;
  MItem(CM_ABOUT, '~A propos du Carnet d''adresses');
  MSubEnd;
  MenuBar := MDone(Frame);
  For K := 0 To 3 Do
  Begin
    It[0] := 0; It[1] := 0; It[2] := 0; It[3] := 0;
    SubH[K] := 0;
    If WinSendMsg(MenuBar, MM_QUERYITEM, Mk2(SM_FILE + K, 1), LongInt(@It[0])) <> 0 Then SubH[K] := It[2];
  End;
End;

Function SubOf(Id : LongInt) : LongInt;
Begin
  If Id < 120 Then SubOf := SubH[0]
  Else If Id < 140 Then SubOf := SubH[1]
  Else If Id < 300 Then SubOf := SubH[2]
  Else SubOf := SubH[3];
End;

Procedure MAttr(Id, Mask : LongInt; On : Boolean);
Var H, V : LongInt;
Begin
  H := SubOf(Id);
  If H = 0 Then Exit;
  If On Then V := Mask Else V := 0;
  Dummy := WinSendMsg(H, MM_SETITEMATTR, Id, Mask Or (V Shl 16));
End;

Procedure MEnable(Id : LongInt; On : Boolean);
Begin
  MAttr(Id, MIA_DISABLED, Not On);
End;

Procedure MCheck(Id : LongInt; On : Boolean);
Begin
  MAttr(Id, MIA_CHECKED, On);
End;

Function HasSel : Boolean;
Begin
  HasSel := (Sel >= 0) And (Sel < NCon);
End;

Procedure UpdateMenus;
Var K : LongInt;
Begin
  If MenuBar <> 0 Then
  Begin
    MEnable(CM_PROPS, HasSel);
    MEnable(CM_DELETE, HasSel);
    MEnable(CM_COPY, HasSel);
    MEnable(CM_EXPCSV, NCon > 0);
    MEnable(CM_EXPVCF, NCon > 0);
    MEnable(CM_PRINT, NCon > 0);
    MEnable(CM_FIND, NCon > 0);
    MEnable(CM_FINDNEXT, (NCon > 0) And (FindStr <> ''));
    For K := 0 To NSort - 1 Do MCheck(CM_SORT0 + K, SortBy = K);
    MCheck(CM_SORTDESC, SortDesc);
  End;
  If BtnH[1] <> 0 Then Dummy := WinEnableWindow(BtnH[1], Ord(HasSel));
  If BtnH[2] <> 0 Then Dummy := WinEnableWindow(BtnH[2], Ord(HasSel));
End;

Procedure Popup(X, Y : LongInt);
Var P : Array[0..1] Of LongInt;
Begin
  If PopH <> 0 Then Dummy := WinDestroyWindow(PopH);
  PopH := MDone(HWND_DESKTOP);
  P[0] := X; P[1] := CH - 1 - Y;
  Dummy := WinMapWindowPoints(MainWnd, HWND_DESKTOP, LongInt(@P[0]), 1);
  If PopH <> 0 Then Dummy := WinPopupMenu(HWND_DESKTOP, MainWnd, PopH, P[0], P[1], 0, 0);
End;

{ ==================================================================== }
{ Boites de dialogue (cadre de boite, controles de PM)                  }
{ ==================================================================== }

Const
  MaxD = 24;

Var
  DlgFrm, DlgWnd, DlgRes, DlgW, DlgH : LongInt;
  DlgDone : Boolean;
  DCtl : Array[0..MaxD - 1] Of LongInt;
  DVal : Array[0..MaxD - 1] Of String;
  DChk : Array[0..MaxD - 1] Of Boolean;
  DKind : Array[0..MaxD - 1] Of LongInt; { 1 saisie, 2 case a cocher ou bouton radio }
  DFirst, ModalDepth : LongInt;

Procedure Gray(H : LongInt);
Var C : LongInt;
Begin
  C := 15;
  Dummy := WinSetPresParam(H, 4, 4, LongInt(@C));
End;

Function CtlText(H : LongInt) : String;
Begin
  ZeroB(LongInt(@TxtBuf), 260);
  Dummy := WinQueryWindowText(H, 255, LongInt(@TxtBuf));
  CtlText := GetZ(LongInt(@TxtBuf));
End;

Procedure SetText(H : LongInt; S : String);
Begin
  Dummy := WinSetWindowText(H, Z(S));
End;

Function DlgCreate(Title : String; W, H : LongInt) : Boolean;
Var Rc : Array[0..3] Of LongInt; Fl, Fw, Fh, K : LongInt;
Begin
  DlgDone := False; DlgRes := 2;
  DlgW := W; DlgH := H; DFirst := -1;
  For K := 0 To MaxD - 1 Do
  Begin
    DCtl[K] := 0; DVal[K] := ''; DChk[K] := False; DKind[K] := 0;
  End;
  Fl := FCF_TITLEBAR Or FCF_SYSMENU Or FCF_DLGBORDER;
  DlgWnd := 0;
  PutZ(LongInt(@NameZ2), 'CarDlg');
  DlgFrm := WinCreateStdWindow(HWND_DESKTOP, 0, LongInt(@Fl), LongInt(@NameZ2), Z(Title), 0, 0, 0,
                               LongInt(@DlgWnd));
  DlgCreate := DlgFrm <> 0;
  If DlgFrm = 0 Then Exit;
  Rc[0] := 0; Rc[1] := 0; Rc[2] := W; Rc[3] := H;
  Dummy := WinCalcFrameRect(DlgFrm, LongInt(@Rc), 0);
  Fw := Rc[2] - Rc[0]; Fh := Rc[3] - Rc[1];
  Dummy := WinSetWindowPos(DlgFrm, HWND_TOP,
                           MaxI(0, (WinQuerySysValue(HWND_DESKTOP, SV_CXSCREEN) - Fw) Div 2),
                           MaxI(0, (WinQuerySysValue(HWND_DESKTOP, SV_CYSCREEN) - Fh) Div 2),
                           Fw, Fh, SWP_SIZE Or SWP_MOVE Or SWP_ZORDER Or SWP_SHOW Or SWP_ACTIVATE);
End;

{ controle a X, Y (Y vers le bas depuis le haut de la boite) }
Function DMake(Cls : LongInt; T : String; Style, X, Y, W, H, Id : LongInt) : LongInt;
Begin
  DMake := WinCreateWindow(DlgWnd, Cls, Z(T), WS_VISIBLE Or Style, X, DlgH - Y - H, W, H, DlgWnd, HWND_TOP,
                           Id, 0, 0);
End;

Procedure DLabel(T : String; X, Y, W : LongInt);
Begin
  Gray(DMake(WC_STATIC, T, SS_TEXT Or DT_VCENTER, X, Y, W, 22, 0));
End;

Procedure DEdit(Ix : LongInt; T : String; X, Y, W, Lim : LongInt);
Begin
  DCtl[Ix] := DMake(WC_ENTRYFIELD, '', ES_AUTOSCROLL Or ES_MARGIN Or WS_TABSTOP, X, Y, W, 22, 100 + Ix);
  Dummy := WinSendMsg(DCtl[Ix], EM_SETTEXTLIMIT, Lim, 0);
  SetText(DCtl[Ix], T);
  DKind[Ix] := 1;
  If DFirst < 0 Then DFirst := Ix;
End;

Procedure DCheck(Ix : LongInt; T : String; X, Y, W : LongInt; On : Boolean);
Begin
  DCtl[Ix] := DMake(WC_BUTTON, T, BS_AUTOCHECKBOX Or WS_TABSTOP, X, Y, W, 20, 100 + Ix);
  Gray(DCtl[Ix]);
  Dummy := WinSendMsg(DCtl[Ix], BM_SETCHECK, Ord(On), 0);
  DKind[Ix] := 2;
End;

{ Grp : WS_GROUP ; les controles crees avec HWND_TOP sont empiles a
  l'envers : c'est le DERNIER bouton radio du groupe qui le porte }
Procedure DRadio(Ix : LongInt; T : String; X, Y, W : LongInt; On, Grp : Boolean);
Var St : LongInt;
Begin
  St := BS_AUTORADIOBUTTON Or WS_TABSTOP;
  If Grp Then St := St Or WS_GROUP;
  DCtl[Ix] := DMake(WC_BUTTON, T, St, X, Y, W, 20, 100 + Ix);
  Gray(DCtl[Ix]);
  Dummy := WinSendMsg(DCtl[Ix], BM_SETCHECK, Ord(On), 0);
  DKind[Ix] := 2;
  If (DFirst < 0) And On Then DFirst := Ix;
End;

{ boutons au bas de la boite, a gauche (comme dans OS/2) }
Procedure DButtons(OkText : String; Cancel : Boolean);
Var W : LongInt;
Begin
  W := MaxI(90, Length(OkText) * ChW + 24);
  Dummy := DMake(WC_BUTTON, OkText, BS_PUSHBUTTON Or BS_DEFAULT Or WS_TABSTOP, 10, DlgH - 38, W, 28, 1);
  If Cancel Then
    Dummy := DMake(WC_BUTTON, 'Annuler', BS_PUSHBUTTON Or WS_TABSTOP, 18 + W, DlgH - 38, 90, 28, 2);
End;

Procedure DlgCollect;
Var K : LongInt;
Begin
  For K := 0 To MaxD - 1 Do
    If DCtl[K] <> 0 Then
    Begin
      If DKind[K] = 1 Then DVal[K] := CtlText(DCtl[K])
      Else If DKind[K] = 2 Then DChk[K] := WinSendMsg(DCtl[K], BM_QUERYCHECK, 0, 0) <> 0;
    End;
End;

Procedure ModalLoop;
Var Q : Boolean;
Begin
  Inc(ModalDepth);
  Dummy := WinEnableWindow(Frame, 0);
  Q := False;
  If (DFirst >= 0) And (DCtl[DFirst] <> 0) Then
  Begin
    Dummy := WinSetFocus(HWND_DESKTOP, DCtl[DFirst]);
    If DKind[DFirst] = 1 Then Dummy := WinSendMsg(DCtl[DFirst], EM_SETSEL, Mk2(0, 255), 0);
  End;
  While Not DlgDone Do
  Begin
    If WinGetMsg(Hab, LongInt(@Qmsg), 0, 0, 0) = 0 Then
    Begin
      Q := True;
      Break;
    End;
    Dummy := WinDispatchMsg(Hab, LongInt(@Qmsg));
  End;
  Dummy := WinEnableWindow(Frame, 1);
  If DlgFrm <> 0 Then Dummy := WinDestroyWindow(DlgFrm);
  DlgFrm := 0; DlgWnd := 0;
  Dummy := WinSetActiveWindow(HWND_DESKTOP, Frame);
  Dummy := WinSetFocus(HWND_DESKTOP, MainWnd);
  Dec(ModalDepth);
  If Q Then Dummy := WinPostMsg(0, WM_QUIT, 0, 0);
End;

Function DlgProc(H, Msg, Mp1, Mp2 : LongInt) : LongInt;
Var Hps, Fl, Vk : LongInt; Rc : Array[0..3] Of LongInt;
Begin
  DlgProc := 0;
  Case Msg Of
    WM_PAINT :
      Begin
        Hps := WinBeginPaint(H, 0, 0);
        If Hps <> 0 Then
        Begin
          Rc[2] := 0; Rc[3] := 0;
          Dummy := WinQueryWindowRect(H, LongInt(@Rc));
          PaintH := Rc[3];
          Dummy := GpiCreateLogColorTable(Hps, 0, 3, 0, 0, 0);
          Bar(Hps, 0, 0, Rc[2], Rc[3], ClrFace);
          Line(Hps, 8, Rc[3] - 48, Rc[2] - 9, Rc[3] - 48, ClrShadow);
          Line(Hps, 8, Rc[3] - 47, Rc[2] - 9, Rc[3] - 47, ClrHi);
          Dummy := WinEndPaint(Hps);
          PaintH := CH;
        End;
      End;
    WM_ERASEBACKGROUND : DlgProc := 0;
    WM_COMMAND :
      Case Lo16(Mp1) Of
        1 :
          Begin
            DlgCollect;
            DlgRes := 1; DlgDone := True;
          End;
        2 :
          Begin
            DlgRes := 2; DlgDone := True;
          End;
      End;
    WM_CONTROL :
      { liste de l'aide : double clic ou Entree ferment la boite }
      If Hi16(Mp1) = LN_ENTER Then Dummy := WinPostMsg(H, WM_COMMAND, 1, 0);
    WM_CHAR :
      Begin
        Fl := Lo16(Mp1); Vk := Hi16(Mp2);
        DlgProc := 1;
        If ((Fl And KC_KEYUP) <> 0) Or ((Fl And KC_VIRTUALKEY) = 0) Then
          DlgProc := WinDefWindowProc(H, Msg, Mp1, Mp2)
        Else If (Vk = PVK_NEWLINE) Or (Vk = PVK_ENTER) Then Dummy := WinPostMsg(H, WM_COMMAND, 1, 0)
        Else If Vk = PVK_ESC Then Dummy := WinPostMsg(H, WM_COMMAND, 2, 0)
        Else DlgProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
      End;
    WM_CLOSE :
      Begin
        DlgRes := 2; DlgDone := True;
      End;
  Else
    DlgProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
  End;
End;

Function Ask(Text, Cap : String; Fl : LongInt) : LongInt;
Begin
  Ask := WinMessageBox(HWND_DESKTOP, Frame, Z(Text), Z2(Cap), 0, Fl Or MB_MOVEABLE);
End;

{ saisie d'une ligne : rend False si Annuler }
Function InputBox(Title, Prompt : String; Var S : String) : Boolean;
Begin
  InputBox := False;
  If Not DlgCreate(Title, 420, 124) Then Exit;
  DLabel(Prompt, 12, 10, 396);
  DEdit(0, S, 12, 38, 396, 79);
  DButtons('OK', True);
  ModalLoop;
  If DlgRes = 1 Then
  Begin
    S := DVal[0];
    InputBox := True;
  End;
End;

{ ==================================================================== }
{ Fiche du contact (Nouveau contact, Proprietes)                        }
{ ==================================================================== }

Const
  CardW = 600; CardH = 306;

{ place de chaque champ : etiquette en LX, zone de saisie en EX (largeur
  W), ligne Y ; la disposition de la fiche de Pasdows 95 }
Procedure CardPos(F : LongInt; Var LX, Y, EX, W : LongInt);
Var R, C : LongInt;
Begin
  Case F Of
    0 : Begin R := 0; C := 0; End;
    1 : Begin R := 0; C := 1; End;
    2 : Begin R := 1; C := 2; End;
    3 : Begin R := 2; C := 0; End;
    4 : Begin R := 2; C := 1; End;
    5 : Begin R := 3; C := 0; End;
    10 : Begin R := 3; C := 1; End;
    6 : Begin R := 4; C := 2; End;
    7 : Begin R := 5; C := 0; End;
    8 : Begin R := 5; C := 1; End;
    9 : Begin R := 6; C := 0; End;
    11 : Begin R := 6; C := 1; End;
  Else
    Begin R := 7; C := 2; End;
  End;
  Y := 12 + R * 30;
  If C = 1 Then
  Begin
    LX := 310; EX := 422; W := 168;
  End
  Else
  Begin
    LX := 10; EX := 134;
    If C = 2 Then W := 456 Else W := 160;
  End;
End;

{ ordre de passage (Tab) : celui de la fiche, ligne par ligne }
Function TabOrd(K : LongInt) : LongInt;
Begin
  Case K Of
    0 : TabOrd := 0; 1 : TabOrd := 1; 2 : TabOrd := 2; 3 : TabOrd := 3; 4 : TabOrd := 4;
    5 : TabOrd := 5; 6 : TabOrd := 10; 7 : TabOrd := 6; 8 : TabOrd := 7; 9 : TabOrd := 8;
    10 : TabOrd := 9; 11 : TabOrd := 11;
  Else
    TabOrd := 12;
  End;
End;

{ I : contact a modifier, -1 : nouveau }
Procedure OpenCard(I : LongInt);
Var F, K, X, Y, W, EX, J : LongInt; T : String; P : PContact;
Begin
  If ModalDepth > 0 Then Exit;
  If I < 0 Then T := 'Nouveau contact' Else T := 'Propri'#130't'#130's de ' + FullName(I);
  If Not DlgCreate(Copy(T, 1, 70), CardW, CardH) Then Exit;
  For K := 0 To NFld - 1 Do
  Begin
    F := TabOrd(K);
    CardPos(F, X, Y, EX, W);
    DLabel(CardLbl(F) + ' :', X, Y, EX - X - 4);
    If I >= 0 Then DEdit(F, Con[I]^[F], EX, Y, W, 79) Else DEdit(F, '', EX, Y, W, 79);
  End;
  DFirst := 0;
  DButtons('OK', True);
  ModalLoop;
  If DlgRes <> 1 Then Exit;
  J := I;
  If J < 0 Then
  Begin
    { fiche vide : rien a ajouter }
    W := 0;
    For F := 0 To NFld - 1 Do If TrimS(DVal[F]) <> '' Then W := 1;
    If W = 0 Then Exit;
    J := NewContact;
    If J < 0 Then
    Begin
      Dummy := Ask('Le carnet est plein (' + IStr(MaxCon) + ' contacts).', AppName, MB_OK Or MB_ICONWARNING);
      Exit;
    End;
  End;
  For F := 0 To NFld - 1 Do Con[J]^[F] := Copy(TrimS(DVal[F]), 1, 79);
  P := Con[J];
  Sel := J;
  SortList;
  For F := 0 To NCon - 1 Do If Con[F] = P Then Sel := F;
  Dirty := True;
  If SaveBook Then
  Begin
    If I < 0 Then Activity := 'Contact ajout'#130' : ' + FullName(Sel)
    Else Activity := 'Fiche modifi'#130'e : ' + FullName(Sel);
  End
  Else Activity := 'Impossible d'''#130'crire ' + DataPath;
  Refresh;
End;

{ ==================================================================== }
{ Boite de choix d'un fichier (controles de PM, car WinFileDlg ne rend  }
{ que DID_CANCEL dans OS2-Zero ; reprise du Client BitTorrent)           }
{ ==================================================================== }

Const
  FbW = 460; FbH = 340;

Var
  FbFrame, FbClient, FbName, FbList, FbChkH : LongInt;
  FbDone, FbOk, FbFilt, FbSave : Boolean;
  FbDir, FbMask, FbExt, FbRes : String;
  FbN : LongInt;
  FbItem : Array[0..499] Of String[80];
  FbBuf : Array[0..4095] Of Byte;

Function FbMatch(N, M : String) : Boolean;
Var I, J, SI, SJ : LongInt; R, Done : Boolean;
Begin
  N := UpS(N); M := UpS(M);
  I := 1; J := 1; SI := 0; SJ := 0; R := True; Done := False;
  While (I <= Length(N)) And Not Done Do
  Begin
    If (J <= Length(M)) And ((M[J] = '?') Or (M[J] = N[I])) Then
    Begin
      Inc(I); Inc(J);
    End
    Else If (J <= Length(M)) And (M[J] = '*') Then
    Begin
      SJ := J; SI := I; Inc(J);
    End
    Else If SJ > 0 Then
    Begin
      J := SJ + 1; Inc(SI); I := SI;
    End
    Else
    Begin
      R := False; Done := True;
    End;
  End;
  If R Then
  Begin
    While (J <= Length(M)) And (M[J] = '*') Do Inc(J);
    R := J > Length(M);
  End;
  FbMatch := R;
End;

Function FbShow(N : String) : Boolean;
Begin
  If FbFilt Then FbShow := FbMatch(N, '*.' + FbExt)
  Else FbShow := (FbMask = '*.*') Or (FbMask = '*') Or FbMatch(N, FbMask);
End;

Procedure FbAdd(S : String);
Begin
  If FbN > 499 Then Exit;
  FbItem[FbN] := S;
  Inc(FbN);
  Dummy := WinSendMsg(FbList, LM_INSERTITEM, -1, Z(S));
End;

Procedure FbFill;
Var H, N, Rc, Off, A, K, Pass, Dsk, Map : LongInt; S : String;
Begin
  Dummy := WinSendMsg(FbList, LM_DELETEALL, 0, 0);
  FbN := 0;
  If Length(FbDir) > 3 Then FbAdd('[..]');
  For Pass := 1 To 2 Do
  Begin
    H := -1; N := 1;
    Rc := DosFindFirst(Z(FbDir + '*.*'), LongInt(@H), $37, LongInt(@FbBuf), SizeOf(FbBuf), LongInt(@N), 1);
    While (Rc = 0) And (N > 0) Do
    Begin
      Off := 0;
      While N > 0 Do
      Begin
        A := FbBuf[Off + 24];
        S := '';
        For K := 0 To FbBuf[Off + 28] - 1 Do
          If K < 78 Then S := S + Chr(FbBuf[Off + 29 + K]);
        If (S <> '.') And (S <> '..') Then
        Begin
          If Pass = 1 Then
          Begin
            If (A And $10) <> 0 Then FbAdd('[' + S + ']');
          End
          Else If ((A And $10) = 0) And FbShow(S) Then FbAdd(S);
        End;
        Dec(N);
        K := FbBuf[Off] Or (FbBuf[Off + 1] Shl 8);
        If K = 0 Then N := 0 Else Off := Off + K;
      End;
      N := 1;
      Rc := DosFindNext(H, LongInt(@FbBuf), SizeOf(FbBuf), LongInt(@N));
    End;
    If H <> -1 Then Dummy := DosFindClose(H);
  End;
  Dsk := 0; Map := 0;
  If DosQueryCurrentDisk(LongInt(@Dsk), LongInt(@Map)) = 0 Then
    For K := 0 To 25 Do
      If ((Map Shr K) And 1) <> 0 Then FbAdd('[-' + Chr(65 + K) + '-]');
  If FbClient <> 0 Then Dummy := WinInvalidateRect(FbClient, 0, 0);
End;

Procedure FbEnter(D : String);
Var K : LongInt;
Begin
  If D = '..' Then
  Begin
    K := Length(FbDir) - 1;
    While (K > 0) And (FbDir[K] <> '\') Do Dec(K);
    If K > 0 Then FbDir := Copy(FbDir, 1, K);
  End
  Else FbDir := FbDir + D + '\';
  FbFill;
End;

Function FbChoose(S : String) : Boolean;
Var Sz : LongInt; R : Boolean;
Begin
  R := False;
  S := TrimS(S);
  If S = '' Then
  Else If (Length(S) = 5) And (Copy(S, 1, 2) = '[-') And (Copy(S, 4, 2) = '-]') Then
  Begin
    FbDir := S[3] + ':\'; FbFill;
  End
  Else If (S[1] = '[') And (S[Length(S)] = ']') Then FbEnter(Copy(S, 2, Length(S) - 2))
  Else If (Pos('*', S) > 0) Or (Pos('?', S) > 0) Then
  Begin
    FbMask := S; FbFilt := False;
    If FbChkH <> 0 Then Dummy := WinSendMsg(FbChkH, BM_SETCHECK, 0, 0);
    FbFill;
  End
  Else
  Begin
    If (Length(S) = 2) And (S[2] = ':') Then S := S + '\';
    If (Pos(':', S) = 0) And (S[1] <> '\') Then S := FbDir + S
    Else If S[1] = '\' Then S := Copy(FbDir, 1, 2) + S;
    If S[Length(S)] = '\' Then
    Begin
      FbDir := S; FbFill;
    End
    Else
    Begin
      Sz := PathSize(S);
      If Sz = -2 Then
      Begin
        FbDir := S + '\'; FbFill;
      End
      Else If (Not FbSave) And (Sz < 0) Then
        Dummy := WinMessageBox(HWND_DESKTOP, FbFrame, Z('Fichier introuvable : ' + S), Z2(AppName), 0,
                               MB_OK Or MB_ICONWARNING Or MB_MOVEABLE)
      Else
      Begin
        { enregistrement sans extension : celle du format }
        If FbSave And (Pos('.', Copy(S, Length(S) - 4, 5)) = 0) Then S := S + '.' + FbExt;
        FbRes := S;
        R := True;
      End;
    End;
  End;
  FbChoose := R;
End;

Function FbProc(H, Msg, Mp1, Mp2 : LongInt) : LongInt;
Var P, Fl, Vk, I, K : LongInt; Rc : Array[0..3] Of LongInt; S : String;
Begin
  FbProc := 0;
  Case Msg Of
    WM_PAINT :
      Begin
        P := WinBeginPaint(H, 0, 0);
        If P <> 0 Then
        Begin
          Rc[2] := FbW; Rc[3] := FbH;
          Dummy := WinQueryWindowRect(H, LongInt(@Rc));
          PaintH := Rc[3];
          Dummy := GpiCreateLogColorTable(P, 0, 3, 0, 0, 0);
          Bar(P, 0, 0, Rc[2], Rc[3], ClrFace);
          Txt(P, 10, 6, 'Nom du fichier :', ClrDark);
          S := 'Dossier : ' + FbDir;
          If FbFilt Then S := S + '*.' + FbExt Else S := S + FbMask;
          Txt(P, 10, 56, Fit(S, FbW - 20), ClrNavy);
          Dummy := WinEndPaint(P);
          PaintH := CH;
        End;
      End;
    WM_ERASEBACKGROUND : FbProc := 0;
    WM_CONTROL :
      Begin
        K := Hi16(Mp1);
        If Lo16(Mp1) = 102 Then
        Begin
          I := WinSendMsg(FbList, LM_QUERYSELECTION, -1, 0);
          If (I >= 0) And (I < FbN) Then
          Begin
            If K = LN_ENTER Then
            Begin
              If FbChoose(FbItem[I]) Then
              Begin
                FbOk := True; FbDone := True;
              End;
            End
            Else If (K = LN_SELECT) And (FbItem[I][1] <> '[') Then SetText(FbName, FbItem[I]);
          End;
        End
        Else If Lo16(Mp1) = 103 Then
        Begin
          FbFilt := WinSendMsg(FbChkH, BM_QUERYCHECK, 0, 0) = 1;
          If FbFilt Then FbMask := '*.*';
          FbFill;
        End;
      End;
    WM_COMMAND :
      Case Lo16(Mp1) Of
        1 :
          If TrimS(CtlText(FbName)) <> '' Then
          Begin
            If FbChoose(CtlText(FbName)) Then
            Begin
              FbOk := True; FbDone := True;
            End;
          End
          Else
          Begin
            I := WinSendMsg(FbList, LM_QUERYSELECTION, -1, 0);
            If (I >= 0) And (I < FbN) Then
              If FbChoose(FbItem[I]) Then
              Begin
                FbOk := True; FbDone := True;
              End;
          End;
      Else
        FbDone := True;
      End;
    WM_CHAR :
      Begin
        Fl := Lo16(Mp1); Vk := Hi16(Mp2);
        If ((Fl And KC_KEYUP) = 0) And ((Fl And KC_VIRTUALKEY) <> 0) And ((Vk = PVK_ENTER) Or (Vk = PVK_NEWLINE)) Then
          Dummy := WinPostMsg(H, WM_COMMAND, 1, 0)
        Else If ((Fl And KC_KEYUP) = 0) And ((Fl And KC_VIRTUALKEY) <> 0) And (Vk = PVK_ESC) Then FbDone := True
        Else FbProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
      End;
    WM_CLOSE : FbDone := True;
  Else
    FbProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
  End;
End;

{ Save : enregistrer (sinon ouvrir) ; Ext : CSV ou VCF ; Path : nom
  propose, puis choisi }
Function FileBox(Title, Ext : String; Save : Boolean; Var Path : String) : Boolean;
Var Fl, I, Fw, Fh, Sw, Sh : LongInt; S : String; Rc : Array[0..3] Of LongInt; Q : Array[0..7] Of LongInt;
Begin
  FileBox := False;
  FbSave := Save; FbExt := Ext;
  Path := TrimS(Path);
  I := Length(Path);
  While (I > 0) And (Path[I] <> '\') Do Dec(I);
  FbDir := Copy(Path, 1, I);
  If (Length(FbDir) < 3) Or (FbDir[2] <> ':') Then FbDir := LastDir;
  If (Length(FbDir) < 3) Or (FbDir[2] <> ':') Then FbDir := 'C:\';
  If PathSize(Copy(FbDir, 1, MaxI(3, Length(FbDir) - 1))) <> -2 Then FbDir := Copy(FbDir, 1, 3);
  S := Copy(Path, I + 1, 255);
  FbMask := '*.*';
  FbFilt := True;
  Fl := FCF_TITLEBAR Or FCF_SYSMENU Or FCF_DLGBORDER;
  FbClient := 0;
  FbFrame := WinCreateStdWindow(HWND_DESKTOP, 0, LongInt(@Fl), Z('CarFDlg'), Z2(Title), 0, 0, 0, LongInt(@FbClient));
  If FbFrame = 0 Then Exit;
  FbName := WinCreateWindow(FbClient, WC_ENTRYFIELD, Z(S), WS_VISIBLE Or WS_TABSTOP Or ES_AUTOSCROLL Or ES_MARGIN,
                            10, FbH - 50, FbW - 20, 20, FbClient, HWND_TOP, 101, 0, 0);
  Dummy := WinSendMsg(FbName, EM_SETTEXTLIMIT, 250, 0);
  FbList := WinCreateWindow(FbClient, WC_LISTBOX, Z(''), WS_VISIBLE Or WS_TABSTOP, 10, 76, FbW - 20, FbH - 160,
                            FbClient, HWND_TOP, 102, 0, 0);
  FbChkH := WinCreateWindow(FbClient, WC_BUTTON, Z('Seulement les fichiers *.' + Ext),
                            WS_VISIBLE Or WS_TABSTOP Or BS_AUTOCHECKBOX, 10, 46, FbW - 20, 20, FbClient, HWND_TOP,
                            103, 0, 0);
  Gray(FbChkH);
  Dummy := WinSendMsg(FbChkH, BM_SETCHECK, 1, 0);
  If Save Then S := 'Enregistrer' Else S := 'Ouvrir';
  Dummy := WinCreateWindow(FbClient, WC_BUTTON, Z(S), WS_VISIBLE Or WS_TABSTOP Or BS_PUSHBUTTON Or BS_DEFAULT,
                           10, 10, 110, 26, FbClient, HWND_TOP, 1, 0, 0);
  Dummy := WinCreateWindow(FbClient, WC_BUTTON, Z('Annuler'), WS_VISIBLE Or WS_TABSTOP Or BS_PUSHBUTTON,
                           128, 10, 90, 26, FbClient, HWND_TOP, 2, 0, 0);
  FbFill;
  Rc[0] := 0; Rc[1] := 0; Rc[2] := FbW; Rc[3] := FbH;
  Dummy := WinCalcFrameRect(FbFrame, LongInt(@Rc), 0);
  Fw := Rc[2] - Rc[0]; Fh := Rc[3] - Rc[1];
  Sw := WinQuerySysValue(HWND_DESKTOP, SV_CXSCREEN); Sh := WinQuerySysValue(HWND_DESKTOP, SV_CYSCREEN);
  Dummy := WinSetWindowPos(FbFrame, HWND_TOP, MaxI(0, (Sw - Fw) Div 2), MaxI(0, (Sh - Fh) Div 2), Fw, Fh,
                           SWP_SIZE Or SWP_MOVE Or SWP_ZORDER Or SWP_SHOW Or SWP_ACTIVATE);
  Dummy := WinSetActiveWindow(HWND_DESKTOP, FbFrame);
  If Save Then
  Begin
    Dummy := WinSetFocus(HWND_DESKTOP, FbName);
    Dummy := WinSendMsg(FbName, EM_SETSEL, Mk2(0, 255), 0);
  End
  Else Dummy := WinSetFocus(HWND_DESKTOP, FbList);
  Dummy := WinEnableWindow(Frame, 0);
  Inc(ModalDepth);
  FbDone := False; FbOk := False; FbRes := '';
  While Not FbDone Do
  Begin
    If WinGetMsg(Hab, LongInt(@Q), 0, 0, 0) = 0 Then
    Begin
      FbDone := True;
      Dummy := WinPostMsg(MainWnd, WM_CLOSE, 0, 0);
    End
    Else Dummy := WinDispatchMsg(Hab, LongInt(@Q));
  End;
  Dec(ModalDepth);
  Dummy := WinEnableWindow(Frame, 1);
  Dummy := WinDestroyWindow(FbFrame);
  FbFrame := 0; FbClient := 0;
  Dummy := WinSetActiveWindow(HWND_DESKTOP, Frame);
  Dummy := WinSetFocus(HWND_DESKTOP, MainWnd);
  If FbOk And (FbRes <> '') Then
  Begin
    Path := FbRes;
    I := Length(FbRes);
    While (I > 0) And (FbRes[I] <> '\') Do Dec(I);
    LastDir := Copy(FbRes, 1, I);
    FileBox := True;
  End;
End;

{ ==================================================================== }
{ Aide : texte dans une liste                                           }
{ ==================================================================== }

Var
  HlN : LongInt;
  HlLines : Array[0..79] Of String[72];

Procedure HL(S : String);
Begin
  If HlN > 79 Then Exit;
  HlLines[HlN] := S;
  Inc(HlN);
End;

Procedure ShowHelpBox(Title : String);
Var K, L : LongInt;
Begin
  If Not DlgCreate(Title, 600, 380) Then Exit;
  L := DMake(WC_LISTBOX, '', WS_TABSTOP, 10, 10, 580, 320, 100);
  For K := 0 To HlN - 1 Do Dummy := WinSendMsg(L, LM_INSERTITEM, -1, Z(HlLines[K]));
  DCtl[0] := L; DKind[0] := 0; DFirst := 0;
  DButtons('OK', False);
  ModalLoop;
End;

Procedure HelpUse;
Begin
  HlN := 0;
  HL('Le Carnet d''adresses garde vos contacts : nom, adresse');
  HL('de messagerie, t'#130'l'#130'phones, adresse postale, soci'#130't'#130',');
  HL('fonction et remarques.');
  HL('');
  HL('Nouveau contact (Ctrl+N) : fiche vide ; OK l''ajoute.');
  HL('Propri'#130't'#130's (Entr'#130'e, double clic) : modifie la fiche.');
  HL('Supprimer (Suppr) : retire le contact choisi, apr'#138's');
  HL('confirmation.');
  HL('');
  HL('Zone "Tapez le nom" : choisit le premier contact dont le');
  HL('pr'#130'nom, le nom ou l''adresse de messagerie commence par');
  HL('le texte tap'#130'.');
  HL('Rechercher (Ctrl+F) : texte cherch'#130' dans tous les champs,');
  HL('sans tenir compte des majuscules ni des accents ;');
  HL('Ctrl+G : le contact suivant.');
  HL('');
  HL('Tri : clic sur l''ent'#136'te d''une colonne (un second clic');
  HL('inverse l''ordre) ou menu Affichage (nom, pr'#130'nom,');
  HL('messagerie, t'#130'l'#130'phones, soci'#130't'#130').');
  HL('Bouton 2 de la souris sur la liste : menu du contact.');
  HL('');
  HL('Fichier, Importer et Exporter :');
  HL('- CSV : texte s'#130'par'#130' par des virgules (ou des');
  HL('  points-virgules) avec une ligne d''ent'#136'te, comme');
  HL('  l''Assistant Exportation de Windows ; ent'#136'tes en');
  HL('  fran'#135'ais ou en anglais (Windows, Outlook, Outlink).');
  HL('- vCard (.VCF) : cartes de visite 2.1, 3.0 et 4.0 ;');
  HL('  l''exportation '#130'crit la version 3.0 en UTF-8.');
  HL('Imprimer (Ctrl+P) : la fiche, la liste ou toutes les');
  HL('fiches, sur l''imprimante (PRN).');
  HL('');
  HL('Le carnet est enregistr'#130' '#133' chaque changement dans');
  HL('CARNET.WAB : %HOME%\CARNET.WAB si HOME est d'#130'fini,');
  HL('sinon C:\CARNET.WAB. C''est le format du Carnet');
  HL('d''adresses de Pasdows 95 : un contact par ligne, les');
  HL('champs s'#130'par'#130's par des tabulations.');
  HL('Autre carnet : CARNET D:\AMIS.WAB');
  ShowHelpBox('Aide - Utilisation');
End;

Procedure HelpKeys;
Begin
  HlN := 0;
  HL('Ctrl+N        Nouveau contact');
  HL('Entr'#130'e        Propri'#130't'#130's du contact choisi');
  HL('Suppr         Supprimer le contact choisi');
  HL('Ctrl+C        Copier la fiche dans le presse-papiers');
  HL('Ctrl+F        Rechercher');
  HL('Ctrl+G        Rechercher le suivant');
  HL('Ctrl+T        Aller dans la zone "Tapez le nom"');
  HL('Ctrl+P        Imprimer');
  HL('Haut, Bas     Contact pr'#130'c'#130'dent, suivant');
  HL('Pg.Pr'#130'c.,     Page pr'#130'c'#130'dente, suivante');
  HL('  Pg.Suiv.');
  HL('D'#130'but, Fin    Premier, dernier contact');
  HL('Une lettre    Passe dans la zone "Tapez le nom"');
  HL('F1            Aide');
  HL('F3            Quitter');
  HL('');
  HL('Dans la fiche : Tab et Maj+Tab passent d''un champ '#133' l''autre,');
  HL('Entr'#130'e valide (OK), Echap abandonne (Annuler).');
  ShowHelpBox('Aide - Touches du clavier');
End;

{ ==================================================================== }
{ Commandes                                                             }
{ ==================================================================== }

Procedure DeleteSel;
Begin
  If Not HasSel Then Exit;
  If Ask('Supprimer ' + FullName(Sel) + ' du carnet d''adresses ?', AppName,
         MB_YESNO Or MB_ICONQUESTION) <> MBID_YES Then Exit;
  Activity := 'Contact supprim'#130' : ' + FullName(Sel);
  DropContact(Sel);
  Dirty := True;
  If Not SaveBook Then Activity := 'Impossible d'''#130'crire ' + DataPath;
  Refresh;
End;

{ la fiche en texte dans le presse-papiers }
Procedure CopySel;
Var S : String; F, N, M : LongInt;
Begin
  If Not HasSel Then Exit;
  M := NewMem(4096);
  If M = 0 Then Exit;
  N := 0;
  For F := 0 To NFld - 1 Do
    If Con[Sel]^[F] <> '' Then
    Begin
      S := FldName(F) + ' : ' + Con[Sel]^[F] + #13#10;
      MoveB(LongInt(@S[1]), M + N, Length(S));
      N := N + Length(S);
    End;
  PByt(M + N)^ := 0;
  If WinOpenClipbrd(Hab) <> 0 Then
  Begin
    Dummy := WinEmptyClipbrd(Hab);
    Dummy := WinSetClipbrdData(Hab, M, 1, $400);
    Dummy := WinCloseClipbrd(Hab);
  End;
  Activity := 'Fiche copi'#130'e dans le presse-papiers';
  Invalidate;
End;

{ zone "Tapez le nom" : premier contact qui commence par ce texte }
Procedure SearchName;
Var S : String; I, Found : LongInt;
Begin
  S := FoldS(TrimS(CtlText(SrchEf)));
  If S = '' Then Exit;
  Found := -1;
  For I := 0 To NCon - 1 Do
    If Found < 0 Then
      If (Copy(FoldS(FullName(I)), 1, Length(S)) = S) Or (Copy(FoldS(Con[I]^[1]), 1, Length(S)) = S) Or
         (Copy(FoldS(Con[I]^[2]), 1, Length(S)) = S) Then Found := I;
  If Found >= 0 Then
  Begin
    Sel := Found;
    Refresh;
  End;
End;

Function Matches(I : LongInt; S : String) : Boolean;
Var F : LongInt; R : Boolean;
Begin
  R := False;
  For F := 0 To NFld - 1 Do
    If Not R Then
      If Pos(S, FoldS(Con[I]^[F])) > 0 Then R := True;
  Matches := R;
End;

{ contact suivant (apres la fiche choisie, en boucle) qui contient FindStr }
Procedure FindNext(First : Boolean);
Var S : String; I, K, St, Found, N : LongInt;
Begin
  If (FindStr = '') Or (NCon = 0) Then Exit;
  S := FoldS(FindStr);
  N := 0;
  For I := 0 To NCon - 1 Do If Matches(I, S) Then Inc(N);
  If First Then St := 0 Else St := Sel + 1;
  Found := -1;
  For K := 0 To NCon - 1 Do
    If Found < 0 Then
    Begin
      I := (St + K) Mod NCon;
      If Matches(I, S) Then Found := I;
    End;
  If Found < 0 Then
  Begin
    Activity := 'Introuvable : ' + FindStr;
    Invalidate;
    Dummy := Ask('Aucun contact ne contient "' + FindStr + '".', 'Rechercher', MB_OK Or MB_ICONINFO);
  End
  Else
  Begin
    Sel := Found;
    If N = 1 Then Activity := '1 contact contient "' + FindStr + '"'
    Else Activity := IStr(N) + ' contacts contiennent "' + FindStr + '" (Ctrl+G : le suivant)';
    Refresh;
  End;
End;

Procedure FindDialog;
Var S : String;
Begin
  S := FindStr;
  If Not InputBox('Rechercher', 'Texte '#133' chercher dans les fiches :', S) Then Exit;
  S := TrimS(S);
  If S = '' Then Exit;
  FindStr := S;
  FindNext(True);
End;

Procedure SortBy2(K : LongInt; Desc : Boolean);
Begin
  SortBy := K; SortDesc := Desc;
  SortList;
  If SortDesc Then Activity := 'Tri'#130' par ' + SortName(SortBy) + ' (ordre d'#130'croissant)'
  Else Activity := 'Tri'#130' par ' + SortName(SortBy);
  Refresh;
End;

Function DefName(Ext : String) : String;
Begin
  If LastDir <> '' Then DefName := LastDir + 'CARNET.' + Ext Else DefName := 'C:\CARNET.' + Ext;
End;

Procedure DoImport(Vcf : Boolean);
Var P, Ext : String; N, Old : LongInt;
Begin
  If Vcf Then Ext := 'VCF' Else Ext := 'CSV';
  P := '';
  If Vcf Then
  Begin
    If Not FileBox('Importer des cartes vCard', Ext, False, P) Then Exit;
  End
  Else If Not FileBox('Importer un fichier CSV', Ext, False, P) Then Exit;
  Old := NCon;
  If Vcf Then N := ImportVcf(P) Else N := ImportCsv(P);
  If NCon <> Old Then Dirty := True;
  If Dirty Then Dummy := SaveBook;
  If N = 1 Then Activity := '1 contact import'#130 Else Activity := IStr(N) + ' contacts import'#130's';
  Refresh;
  Dummy := Ask(Activity + ' de ' + P + '.', AppName, MB_OK Or MB_ICONINFO);
End;

{ One : -1 tout le carnet, sinon la fiche One (vCard) }
Procedure DoExport(Vcf : Boolean; One : LongInt);
Var P, Ext, T : String; Ok : Boolean; N : LongInt;
Begin
  If Vcf Then Ext := 'VCF' Else Ext := 'CSV';
  P := DefName(Ext);
  If Vcf And (One >= 0) Then
  Begin
    T := '';
    For N := 1 To Length(Con[One]^[1]) Do
      If UpCase(Con[One]^[1][N]) In ['A'..'Z', '0'..'9'] Then T := T + UpCase(Con[One]^[1][N]);
    If T = '' Then T := 'CONTACT';
    P := Copy(P, 1, Length(P) - 10) + Copy(T, 1, 8) + '.VCF';
  End;
  If Vcf Then T := 'Exporter en vCard' Else T := 'Exporter en CSV';
  If Not FileBox(T, Ext, True, P) Then Exit;
  If PathSize(P) >= 0 Then
    If Ask(P + ' existe d'#130'j'#133'. Le remplacer ?', T, MB_YESNO Or MB_ICONQUESTION) <> MBID_YES Then Exit;
  If Vcf Then Ok := ExportVcf(P, One) Else Ok := ExportCsv(P);
  If One >= 0 Then N := 1 Else N := NCon;
  If Ok Then
  Begin
    If N = 1 Then Activity := '1 contact export'#130 Else Activity := IStr(N) + ' contacts export'#130's';
    Activity := Activity + ' dans ' + P;
    Invalidate;
    Dummy := Ask(Activity + '.', AppName, MB_OK Or MB_ICONINFO);
  End
  Else Dummy := Ask('Impossible d'''#130'crire ' + P + '.', AppName, MB_OK Or MB_ICONERROR);
End;

{ ---------------------------------------------------- impression ---- }

Var
  PrH : LongInt;

Procedure PrLine(S : String);
Var N : LongInt;
Begin
  S := S + #13#10;
  N := 0;
  Dummy := DosWrite(PrH, LongInt(@S[1]), Length(S), LongInt(@N));
End;

Function PadR(S : String; N : LongInt) : String;
Begin
  S := Copy(S, 1, N);
  While Length(S) < N Do S := S + ' ';
  PadR := S;
End;

Procedure PrCard(I : LongInt);
Var F : LongInt;
Begin
  PrLine(FullName(I));
  PrLine('------------------------------------------------------------');
  For F := 0 To NFld - 1 Do
    If Con[I]^[F] <> '' Then PrLine(PadR(FldName(F), 22) + ': ' + Con[I]^[F]);
  PrLine('');
End;

Procedure DoPrint;
Var Mode, A, I : LongInt; D : Array[0..15] Of Byte;
Begin
  If NCon = 0 Then Exit;
  If Not DlgCreate('Imprimer', 500, 152) Then Exit;
  DLabel('Imprimer sur l''imprimante (PRN) :', 12, 8, 470);
  DRadio(0, 'La ~fiche du contact choisi', 24, 34, 460, HasSel, False);
  DRadio(1, 'La ~liste des contacts (nom, messagerie, t'#130'l'#130'phones)', 24, 56, 460, Not HasSel, False);
  DRadio(2, '~Toutes les fiches', 24, 78, 460, False, True);
  If Not HasSel Then Dummy := WinEnableWindow(DCtl[0], 0);
  DButtons('Imprimer', True);
  ModalLoop;
  If DlgRes <> 1 Then Exit;
  Mode := 1;
  If DChk[0] And HasSel Then Mode := 0;
  If DChk[2] Then Mode := 2;
  PrH := 0; A := 0;
  If DosOpen(Z('PRN'), LongInt(@PrH), LongInt(@A), 0, 0, $12, $41, 0) <> 0 Then
  Begin
    Dummy := Ask('L''imprimante (PRN) ne r'#130'pond pas.', 'Imprimer', MB_OK Or MB_ICONERROR);
    Exit;
  End;
  ZeroB(LongInt(@D), 16);
  Dummy := DosGetDateTime(LongInt(@D));
  PrLine('Carnet d''adresses - ' + DataPath + ' - ' + Two(D[4]) + '/' + Two(D[5]) + '/' +
         IStr(D[6] Or (D[7] Shl 8)));
  PrLine('');
  Case Mode Of
    0 : PrCard(Sel);
    1 :
      Begin
        PrLine(PadR('Nom', 26) + PadR('Adresse de messagerie', 30) + PadR('T'#130'l. bureau', 16) + 'T'#130'l. domicile');
        PrLine('------------------------------------------------------------------------------');
        For I := 0 To NCon - 1 Do
          PrLine(PadR(FullName(I), 25) + ' ' + PadR(Con[I]^[2], 29) + ' ' + PadR(Con[I]^[4], 15) + ' ' +
                 Copy(Con[I]^[3], 1, 15));
        PrLine('');
        If NCon = 1 Then PrLine('1 contact') Else PrLine(IStr(NCon) + ' contacts');
      End;
  Else
    For I := 0 To NCon - 1 Do PrCard(I);
  End;
  PrLine(#12);
  Dummy := DosClose(PrH);
  Activity := 'Impression envoy'#130'e (PRN)';
  Invalidate;
End;

Procedure DoMenu(Id : LongInt);
Begin
  If ModalDepth > 0 Then Exit;
  Case Id Of
    CM_NEW : OpenCard(-1);
    CM_PROPS : If HasSel Then OpenCard(Sel);
    CM_DELETE : DeleteSel;
    CM_IMPCSV : DoImport(False);
    CM_IMPVCF : DoImport(True);
    CM_EXPCSV : If NCon > 0 Then DoExport(False, -1);
    CM_EXPVCF : If NCon > 0 Then DoExport(True, -1);
    CM_EXPONE : If HasSel Then DoExport(True, Sel);
    CM_PRINT : DoPrint;
    CM_QUIT : Dummy := WinPostMsg(MainWnd, WM_CLOSE, 0, 0);
    CM_COPY : CopySel;
    CM_FIND : DoMenu(0);
    CM_FINDNEXT : If FindStr = '' Then FindDialog Else FindNext(False);
    CM_TYPENAME :
      Begin
        Dummy := WinSetFocus(HWND_DESKTOP, SrchEf);
        Dummy := WinSendMsg(SrchEf, EM_SETSEL, Mk2(0, 255), 0);
      End;
    CM_SORTDESC : SortBy2(SortBy, Not SortDesc);
    CM_HELPUSE : HelpUse;
    CM_HELPKEYS : HelpKeys;
    CM_ABOUT :
      Dummy := Ask(AppVer + #10#10'Contacts, adresses de messagerie et t'#130'l'#130'phones ; importation et ' +
                   'exportation CSV et vCard.'#10#10'Portage du Carnet d''adresses de Pasdows 95, '#130'crit en ' +
                   'Pascal et compil'#130' par OS2PC.'#10'Carnet : ' + DataPath,
                   'A propos du Carnet d''adresses', MB_OK Or MB_ICONINFO);
    0 : FindDialog;
  Else
    If (Id >= CM_SORT0) And (Id < CM_SORT0 + NSort) Then SortBy2(Id - CM_SORT0, SortDesc);
  End;
  If ModalDepth = 0 Then Dummy := WinSetFocus(HWND_DESKTOP, MainWnd);
  UpdateMenus;
End;

{ ==================================================================== }
{ Souris et clavier                                                     }
{ ==================================================================== }

Procedure MouseDown(X, Y, Btn : LongInt; Dbl : Boolean);
Var R, K : LongInt;
Begin
  Dummy := WinSetFocus(HWND_DESKTOP, MainWnd);
  { entete : tri par la colonne }
  If (Btn = 1) And (Y >= ListY) And (Y < ListY + HdrH) And (X < CW - SbW - 2) Then
  Begin
    For K := 0 To 3 Do
      If (X >= ColX(K)) And (X < ColX(K + 1)) Then
      Begin
        If ColSort(K) = SortBy Then SortBy2(SortBy, Not SortDesc) Else SortBy2(ColSort(K), False);
      End;
    Exit;
  End;
  R := RowAt(Y);
  If (R >= 0) And (X < CW - SbW - 2) Then
  Begin
    Sel := R;
    Refresh;
    If Dbl And (Btn = 1) Then DoMenu(CM_PROPS);
  End;
  If (Btn = 2) And (Y >= ListY + HdrH) Then
  Begin
    MStart;
    MItem(CM_NEW, '~Nouveau contact...');
    If R >= 0 Then
    Begin
      MItem(CM_PROPS, '~Propri'#130't'#130's...');
      MItem(CM_DELETE, '~Supprimer');
      MSep;
      MItem(CM_COPY, '~Copier la fiche');
      MItem(CM_EXPONE, '~Exporter la fiche en vCard...');
    End;
    MSep;
    MItem(CM_FIND, '~Rechercher...');
    Popup(X, Y);
  End;
End;

Procedure MoveSel(D : LongInt);
Begin
  If NCon = 0 Then Exit;
  Sel := Sel + D;
  If Sel < 0 Then Sel := 0;
  If Sel >= NCon Then Sel := NCon - 1;
  Refresh;
End;

Function KeyDown(Fl, Ch, Vk : LongInt; InEf : Boolean) : Boolean;
Var Ctrl : Boolean; C : Char; S : String;
Begin
  KeyDown := True;
  Ctrl := (Fl And KC_CTRL) <> 0;
  If (Fl And KC_VIRTUALKEY) <> 0 Then
  Begin
    Case Vk Of
      PVK_F1 : DoMenu(CM_HELPUSE);
      PVK_F3 : DoMenu(CM_QUIT);
      PVK_UP : MoveSel(-1);
      PVK_DOWN : MoveSel(1);
      PVK_PAGEUP : MoveSel(-(NRowsV - 1));
      PVK_PAGEDOWN : MoveSel(NRowsV - 1);
      PVK_NEWLINE, PVK_ENTER : DoMenu(CM_PROPS);
    Else
      KeyDown := False;
      If Not InEf Then
        Case Vk Of
          PVK_HOME : Begin KeyDown := True; MoveSel(-NCon); End;
          PVK_END : Begin KeyDown := True; MoveSel(NCon); End;
          PVK_DELETE : Begin KeyDown := True; DoMenu(CM_DELETE); End;
        End;
    End;
    If KeyDown Or ((Fl And KC_CHAR) = 0) Then Exit;
    KeyDown := True;
  End;
  If Ctrl And (Ch > 0) Then
  Begin
    C := Chr(Ch Or $20);
    Case C Of
      'n' : DoMenu(CM_NEW);
      'c' : If InEf Then KeyDown := False Else DoMenu(CM_COPY);
      'f' : DoMenu(CM_FIND);
      'g' : DoMenu(CM_FINDNEXT);
      't' : DoMenu(CM_TYPENAME);
      'p' : DoMenu(CM_PRINT);
    Else
      KeyDown := False;
    End;
  End
  Else If (Not InEf) And ((Fl And KC_CHAR) <> 0) And (Ch > 32) And (Ch < 256) And ((Fl And KC_ALT) = 0) Then
  Begin
    { une lettre tapee dans la liste : dans la zone "Tapez le nom" }
    S := Chr(Ch);
    SetText(SrchEf, S);
    Dummy := WinSetFocus(HWND_DESKTOP, SrchEf);
    Dummy := WinSendMsg(SrchEf, EM_SETSEL, Mk2(1, 1), 0);
    SearchName;
  End
  Else KeyDown := False;
End;

Function MainProc(H, Msg, Mp1, Mp2 : LongInt) : LongInt;
Var X, Y, Cmd, Fl, Vk : LongInt; InEf : Boolean;
Begin
  MainProc := 0;
  Case Msg Of
    WM_PAINT : PaintAll(H);
    WM_ERASEBACKGROUND : MainProc := 0;
    WM_SIZE :
      If VSb <> 0 Then
      Begin
        Layout;
        Refresh;
      End;
    WM_COMMAND : DoMenu(Lo16(Mp1));
    WM_CONTROL :
      If (Lo16(Mp1) = ID_SEARCH) And (Hi16(Mp1) = EN_CHANGE) Then SearchName;
    WM_VSCROLL :
      Begin
        Cmd := Hi16(Mp2);
        Case Cmd Of
          SB_LINEUP : Dec(Top);
          SB_LINEDOWN : Inc(Top);
          SB_PAGEUP : Top := Top - (NRowsV - 1);
          SB_PAGEDOWN : Top := Top + (NRowsV - 1);
          SB_SLIDERTRACK, SB_SLIDERPOSITION : Top := S16(Mp2);
        End;
        SyncScroll;
        Invalidate;
      End;
    WM_BUTTON1DOWN, WM_BUTTON2DOWN, WM_BUTTON1DBLCLK :
      Begin
        X := S16(Mp1); Y := CH - 1 - S16(Mp1 Shr 16);
        If ModalDepth = 0 Then
        Begin
          If Msg = WM_BUTTON2DOWN Then MouseDown(X, Y, 2, False)
          Else MouseDown(X, Y, 1, Msg = WM_BUTTON1DBLCLK);
        End;
        MainProc := 1;
      End;
    WM_CHAR :
      Begin
        Fl := Lo16(Mp1); Vk := Hi16(Mp2);
        InEf := WinQueryFocus(HWND_DESKTOP) = SrchEf;
        If ((Fl And KC_KEYUP) = 0) And (ModalDepth = 0) And KeyDown(Fl, Lo16(Mp2), Vk, InEf) Then
          MainProc := 1
        Else MainProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
      End;
    WM_CLOSE :
      Begin
        If Dirty Then Dummy := SaveBook;
        Dummy := WinPostMsg(H, WM_QUIT, 0, 0);
      End;
  Else
    MainProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
  End;
End;

{ ==================================================================== }
{ Programme principal                                                   }
{ ==================================================================== }

Var
  Fl, Sw, Sh, Fw, Fh, K, Pv : LongInt;
  S : String;

BEGIN
  Hab := WinInitialize(0);
  Hmq := WinCreateMsgQueue(Hab, 0);
  Frame := 0; MainWnd := 0; MenuBar := 0; PopH := 0; VSb := 0; SrchEf := 0;
  For K := 0 To 3 Do BtnH[K] := 0;
  NCon := 0; Sel := -1; Top := 0; SortBy := 0; SortDesc := False; Dirty := False;
  ModalDepth := 0; FMem := 0; FLen := 0; FPos := 0;
  Activity := ''; FindStr := ''; LastDir := '';
  CW := 600; CH := 380; ListY := TbH + 52; NRowsV := 10; PaintH := CH;
  GetMem(Keys, SizeOf(TKeys));
  { emplacement du carnet : argument, %HOME%\CARNET.WAB ou C:\CARNET.WAB }
  DataPath := '';
  If ParamCount > 0 Then DataPath := TrimS(ParamStr(1));
  If DataPath = '' Then
  Begin
    Pv := 0;
    If DosScanEnv(Z('HOME'), LongInt(@Pv)) = 0 Then
      If Pv <> 0 Then
      Begin
        S := TrimS(GetZ(Pv));
        If (S <> '') And (PathSize(S) = -2) Then
        Begin
          If S[Length(S)] <> '\' Then S := S + '\';
          DataPath := S + 'CARNET.WAB';
        End;
      End;
  End;
  If DataPath = '' Then DataPath := 'C:\CARNET.WAB';
  DataPath := UpS(DataPath);
  K := Length(DataPath);
  While (K > 0) And (DataPath[K] <> '\') Do Dec(K);
  LastDir := Copy(DataPath, 1, K);
  LoadBook;
  If NCon > 0 Then Sel := 0;
  { CS_SIZEREDRAW (4) : tout redessiner quand la taille change }
  Dummy := WinRegisterClass(Hab, Z('CarMain'), LongInt(@MainProc), 4, 0);
  Dummy := WinRegisterClass(Hab, Z('CarDlg'), LongInt(@DlgProc), 0, 0);
  Dummy := WinRegisterClass(Hab, Z('CarFDlg'), LongInt(@FbProc), 0, 0);
  Fl := FCF_TITLEBAR Or FCF_SYSMENU Or FCF_SIZEBORDER Or FCF_MINBUTTON Or FCF_MAXBUTTON Or FCF_TASKLIST;
  PutZ(LongInt(@NameZ2), 'CarMain');
  Frame := WinCreateStdWindow(HWND_DESKTOP, 0, LongInt(@Fl), LongInt(@NameZ2), Z(AppName), WS_CLIPCHILDREN,
                              0, 0, LongInt(@MainWnd));
  If Frame = 0 Then Dummy := DosExit(1, 1);
  For K := 0 To 3 Do
  Begin
    Case K Of
      0 : Begin S := 'Nouveau contact'; Fl := CM_NEW; End;
      1 : Begin S := 'Propri'#130't'#130's'; Fl := CM_PROPS; End;
      2 : Begin S := 'Supprimer'; Fl := CM_DELETE; End;
    Else
      Begin S := 'Rechercher'; Fl := CM_FIND; End;
    End;
    BtnH[K] := WinCreateWindow(MainWnd, WC_BUTTON, Z(S), WS_VISIBLE Or BS_PUSHBUTTON, 0, 0, 100, 28,
                               MainWnd, HWND_TOP, Fl, 0, 0);
  End;
  VSb := WinCreateWindow(MainWnd, WC_SCROLLBAR, 0, WS_VISIBLE Or SBS_VERT, 0, 0, SbW, 100, MainWnd, HWND_TOP,
                         ID_SB, 0, 0);
  SrchEf := WinCreateWindow(MainWnd, WC_ENTRYFIELD, 0, WS_VISIBLE Or WS_TABSTOP Or ES_AUTOSCROLL Or ES_MARGIN,
                            0, 0, 100, 20, MainWnd, HWND_TOP, ID_SEARCH, 0, 0);
  Dummy := WinSendMsg(SrchEf, EM_SETTEXTLIMIT, 79, 0);
  BuildMenuBar;
  Sw := WinQuerySysValue(HWND_DESKTOP, SV_CXSCREEN); Sh := WinQuerySysValue(HWND_DESKTOP, SV_CYSCREEN);
  Fw := MinI(Sw, 620); Fh := MinI(Sh - 20, 440);
  Dummy := WinSetWindowPos(Frame, HWND_TOP, (Sw - Fw) Div 2, MaxI(0, (Sh - Fh) Div 2), Fw, Fh,
                           SWP_SIZE Or SWP_MOVE Or SWP_ZORDER Or SWP_SHOW Or SWP_ACTIVATE);
  Layout;
  Refresh;
  Dummy := WinSetFocus(HWND_DESKTOP, MainWnd);
  While WinGetMsg(Hab, LongInt(@Qmsg), 0, 0, 0) <> 0 Do Dummy := WinDispatchMsg(Hab, LongInt(@Qmsg));
  If Dirty Then Dummy := SaveBook;
  Dummy := WinDestroyWindow(Frame);
  Dummy := WinDestroyMsgQueue(Hmq);
  Dummy := WinTerminate(Hab);
  Dummy := DosExit(1, 0);
END.
