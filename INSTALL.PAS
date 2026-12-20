{ @author: Sylvain Maltais (support@gladir.com)
  @created: 2026
  @website(https://www.gladir.com/os2-0)
  @abstract(Target: OS2PC -COS2)
  @description: INSTALL - programme d'installation graphique d'OS/2-0 sur
                un disque dur (CD-ROM d'installation IMAGE/OS2INST.ISO).
}

Program INSTALL;

{$R-,S-,I-}

{ Compilation : OS2PC INSTALL.PAS   (produit INSTALL.EXE)

  INSTALL.EXE est le processeur de commandes (PROTSHELL) du CD-ROM
  d'installation IMAGE/OS2INST.ISO : OS/2-0 demarre directement dans ce
  programme de Presentation Manager, a l'apparence de l'installation
  d'OS/2 Warp 3 (fenetres sur fond turquoise). Etapes :

    1. Bienvenue : installation facile (disque entier, choix par defaut)
       ou avancee ;
    2. Configuration du systeme (le tableau de bord de Warp 3) : pays,
       clavier, LANGUE (nouveau : francais par defaut, anglais, allemand,
       espagnol, italien, albanais, portugais, suedois, danois, japonais,
       chinois, coreen ; CONFIG.SYS recoit SET LANGUAGE=FR, EN, GR, SP,
       IT, ALB, PT, SE, DK, JP, CN ou KR ; l'assistant change aussitot de
       langue (le portugais, le suedois et le danois, d'abord affiches en
       anglais, ont maintenant leurs textes dans CjkText, en page 850) ;
       le japonais, le chinois et le coreen s'affichent dans
       leur ecriture : l'assistant passe a la page de codes 932, 1381 ou
       949 (DosSetProcessCp, WinSetCp) et PMWIN dessine les caracteres a
       double octet avec DBCSJPN.DLL, DBCSCHS.DLL ou DBCSKOR.DLL ; leurs
       textes sont dans CjkText, ecrite par TOOLS/MKCJKTX.PY, et
       CONFIG.SYS recoit CODEPAGE=850,932 (ou 1381, 949) ; nouveau : russe
       (RU, page 866, cyrillique) et arabe (AR, page 864, formes de
       presentation en ordre visuel, lignes alignees a droite), avec les
       pays 007 et 785 ; leurs polices sont dans PMWIN et PMGPI
       (TOOLS/MKSBCS.PY), CONFIG.SYS recoit CODEPAGE=850,866 ou 850,864 ;
       nouveau : roumain (RO, page 852, pays 040, CODEPAGE=850,852)),
       souris, port serie,
       affichage principal (VGA ou mode VESA :
       SET PMRESOLUTION=), affichage secondaire, gestion de
       l'alimentation, PCMCIA, CD-ROM, imprimante, multimedia, SCSI ;
       cliquer sur l'icone d'un choix ouvre la liste des valeurs, les
       champs a fleches changent de valeur ;
    3. Partitionnement du disque dur (comme FDISK) : disques IDE,
       partitions principales et espace libre, creation d'une partition
       HPFS (taille en Mo), suppression, choix de la partition ;
    4. Formatage : HPFS (par defaut ; FS_FSCTL 8000h de HPFS.IFS, par le
       noyau : KrnDiskCtl 5) ou NTFS (NTFS.IFS : KrnDiskCtl 11), nom du
       volume, ou conservation des fichiers d'une partition HPFS ou NTFS
       existante ; FAT32 (FAT32.IFS : KrnDiskCtl 11, partition retypee
       en 0Ch, ou 0Eh si le pilote a choisi FAT16 pour une petite
       partition ; une partition 0Bh, 0Ch, 06h ou 0Eh peut aussi etre
       choisie dans l'installation avancee) ;
    5. Composants : bureau et LaunchPad, utilitaires, programmes
       d'essai, disque virtuel, jeux et loisirs (Solitaire - Klondike,
       Echecs, Mahjongg, Sudoku... : dossier Jeux du bureau ; Astromancie
       et Onirologie : dossier Loisirs du bureau), multimedia (Audio
       numerique, Lecteur MP3, MDM.DLL, pilotes des cartes son, sons), reseau TCP/IP
       (TCPIP32.DLL, pilotes E1000, PCNET, ENA et XENNET, IFCONFIG, IPCONFIG, PING,
       HOST, WGET, CURL, messagerie Outlink) ;
    6. Transfert des fichiers (barre de progression aux logos OS/2) :
       copie des fichiers du CD-ROM, CONFIG.SYS du disque dur, zone
       d'amorcage (secteurs 1 et suivants du disque : repertoire
       'OS20BOOT', OS2LDR, OS2KRNL, HPFS.IFS, NTFS.IFS ou FAT32.IFS) et secteur d'amorce
       principal (KERNEL/HDBOOT.ASM : tableau MbrCode) avec la partition
       active ;
    7. Fin : retirer le CD-ROM et redemarrer ; OS/2-0 demarre alors du
       disque dur (C: = la partition HPFS, NTFS ou FAT32).

  Parametres : /AUTO (installation facile sans question, pour les
  essais), /NTFS (formater en NTFS plutot qu'en HPFS, avec /AUTO ou
  comme choix initial ; aussi SET INSTALL_FS=NTFS dans CONFIG.SYS),
  /FAT32 (de meme pour FAT32 ; SET INSTALL_FS=FAT32),
  /LANG:xx (langue de l'assistant). }

Const
  { messages }
  WM_CREATE = $0001; WM_SIZE = $0007; WM_COMMAND = $0020; WM_PAINT = $0023; WM_TIMER = $0024;
  WM_CLOSE = $0029; WM_CONTROL = $0030; WM_ACTIVATE = $000D; WM_BUTTON1DOWN = $0071; WM_CHAR = $007A; WM_USER = $1000;
  WM_DOFORMAT = $1001; WM_DOAUTO = $1002; WM_OPENCHOICE = $1003; WM_DRAWITEM = $0037; LS_OWNERDRAW = 2;
  { styles et fenetres }
  WS_VISIBLE = $80000000; WS_GROUP = $00010000; WS_TABSTOP = $00020000;
  FCF_TITLEBAR = 1; FCF_SYSMENU = 2; FCF_DLGBORDER = $200;
  HWND_DESKTOP = 1; HWND_TOP = 3; HWND_BOTTOM = 4;
  SWP_SIZE = 1; SWP_MOVE = 2; SWP_ZORDER = 4; SWP_SHOW = 8; SWP_ACTIVATE = $80;
  WC_BUTTON = $FFFF0003; WC_ENTRYFIELD = $FFFF0006; WC_LISTBOX = $FFFF0007;
  BS_PUSHBUTTON = 0; BS_AUTOCHECKBOX = 2; BS_AUTORADIOBUTTON = 4; BS_DEFAULT = $0400;
  ES_AUTOSCROLL = 4; ES_MARGIN = 8;
  BM_QUERYCHECK = $0124; BM_SETCHECK = $0125;
  LM_INSERTITEM = $0161; LM_SELECTITEM = $0164; LM_QUERYSELECTION = $0165; LM_DELETEALL = $016E;
  LN_SELECT = 1; LN_ENTER = 5;
  MB_OK = 0; MB_YESNO = 4; MB_INFORMATION = $30; MB_WARNING = $20; MB_ERROR = $40; MB_MOVEABLE = $4000;
  MBID_YES = 6;
  KC_VIRTUALKEY = 2; KC_SHIFT = 8; KC_KEYUP = $40; VK_TAB = 6; VK_BACKTAB = 7; VK_UP = $16; VK_DOWN = $18;
  VK_ESC = $0F; VK_F1 = $20;
  { couleurs }
  CLR_WHITE = -2; CLR_BLACK = -1; CLR_BLUE = 1; CLR_RED = 2; CLR_PINK = 3; CLR_GREEN = 4; CLR_CYAN = 5;
  CLR_YELLOW = 6; CLR_DARKGRAY = 8; CLR_DARKBLUE = 9; CLR_DARKRED = 10; CLR_DARKGREEN = 12;
  CLR_DARKCYAN = 13; CLR_BROWN = 14; CLR_PALEGRAY = 15;
  DRO_FILL = 1; DRO_OUTLINE = 2;
  { pages de l'assistant }
  PG_WELCOME = 0; PG_CONFIG = 1; PG_DISK = 2; PG_FORMAT = 3; PG_COMP = 4; PG_COPY = 5; PG_DONE = 6;
  { commandes }
  ID_EASY = 101; ID_ADV = 102; ID_QUIT = 103; ID_OK = 110; ID_HELP = 111; ID_BACK = 112;
  ID_PLIST = 200; ID_PSIZE = 201; ID_PCREATE = 202; ID_PDELETE = 203; ID_PINSTALL = 205; ID_PPREV = 207;
  ID_PNEXT = 208;
  ID_FHPFS = 300; ID_FNTFS = 301; ID_FKEEP = 302; ID_FLABEL = 303; ID_FGO = 310; ID_FFAT = 304;
  ID_CBASE = 400; ID_CDESK = 401; ID_CUTIL = 402; ID_CTEST = 403; ID_CRAM = 404; ID_CGAMES = 405; ID_CMM = 406; ID_CNET = 407; ID_CGO = 410;
  ID_REBOOT = 600;
  ID_CHLIST = 700; ID_CHOK = 701; ID_CHCANCEL = 702;
  { configuration du systeme : choix }
  CF_COUNTRY = 0; CF_KBD = 1; CF_LANG = 2; CF_MOUSE = 3; CF_SERIAL = 4; CF_DISP = 5; CF_DISP2 = 6;
  CF_APM = 7; CF_PCMCIA = 8; CF_CDROM = 9; CF_PRINTER = 10; CF_MMEDIA = 11; CF_SCSI = 12;
  NCfg = 13;
  { disque : zone d'amorcage (secteurs 1 a 8191), premiere partition creee }
  FirstLba = 8192;
  MinFree = 4096;
  { etapes du transfert }
  CS_LIST = 0; CS_FILE = 1; CS_DIRS = 2; CS_BOOT = 3; CS_MBR = 4; CS_END = 5;
  MaxFiles = 1024;            { fichiers de la racine du CD-ROM (plus de 200 depuis 2026 : WEBSRV.EXE et les suivants manquaient) }
  ChunkSize = 32768;

  { secteur d'amorce principal : code de KERNEL/HDBOOT.ASM (446 octets) }
  MbrCode : Array[0..445] Of Byte = (
    $FA, $31, $C0, $8E, $D8, $8E, $C0, $8E, $D0, $BC, $00, $7C, $FB, $FC, $88, $16, $93, $7D, $BE, $31,
    $7D, $E8, $04, $01, $BE, $BE, $7D, $B9, $04, $00, $F6, $04, $80, $75, $0B, $83, $C6, $10, $E2, $F6,
    $BE, $39, $7D, $E9, $FD, $00, $66, $8B, $44, $08, $66, $A3, $38, $05, $66, $8B, $44, $0C, $66, $A3,
    $3C, $05, $B4, $41, $BB, $AA, $55, $8A, $16, $93, $7D, $CD, $13, $72, $06, $81, $FB, $55, $AA, $74,
    $06, $BE, $51, $7D, $E9, $D4, $00, $C7, $06, $96, $7D, $01, $00, $C7, $06, $98, $7D, $00, $00, $C7,
    $06, $9A, $7D, $00, $10, $66, $C7, $06, $9C, $7D, $01, $00, $00, $00, $E8, $94, $00, $1E, $B8, $00,
    $10, $8E, $D8, $66, $81, $3E, $00, $00, $4F, $53, $32, $30, $75, $7D, $66, $81, $3E, $04, $00, $42,
    $4F, $4F, $54, $75, $72, $66, $A1, $20, $00, $66, $8B, $1E, $24, $00, $1F, $66, $A3, $0C, $05, $66,
    $89, $1E, $10, $05, $66, $A3, $9C, $7D, $66, $81, $C3, $FF, $01, $00, $00, $66, $C1, $EB, $09, $66,
    $83, $FB, $7F, $76, $03, $BB, $7F, $00, $89, $1E, $96, $7D, $C7, $06, $98, $7D, $00, $00, $C7, $06,
    $9A, $7D, $00, $20, $E8, $3A, $00, $C7, $06, $00, $05, $4F, $42, $A0, $93, $7D, $A2, $02, $05, $C6,
    $06, $03, $05, $00, $66, $C7, $06, $04, $05, $01, $00, $00, $00, $66, $C7, $06, $08, $05, $00, $02,
    $00, $00, $C7, $06, $34, $05, $48, $44, $8A, $16, $93, $7D, $30, $F6, $EA, $00, $00, $00, $20, $1F,
    $BE, $69, $7D, $EB, $22, $BE, $94, $7D, $8A, $16, $93, $7D, $B4, $42, $CD, $13, $72, $01, $C3, $BE,
    $81, $7D, $EB, $0F, $AC, $08, $C0, $74, $09, $B4, $0E, $BB, $07, $00, $CD, $10, $EB, $F2, $C3, $E8,
    $EE, $FF, $F4, $EB, $FD, $4F, $53, $2F, $32, $2D, $30, $20, $00, $50, $61, $73, $20, $64, $65, $20,
    $70, $61, $72, $74, $69, $74, $69, $6F, $6E, $20, $61, $63, $74, $69, $76, $65, $00, $49, $4E, $54,
    $20, $31, $33, $68, $20, $65, $74, $65, $6E, $64, $75, $65, $20, $61, $62, $73, $65, $6E, $74, $65,
    $00, $5A, $6F, $6E, $65, $20, $64, $27, $61, $6D, $6F, $72, $63, $61, $67, $65, $20, $61, $62, $73,
    $65, $6E, $74, $65, $00, $45, $72, $72, $65, $75, $72, $20, $64, $65, $20, $6C, $65, $63, $74, $75,
    $72, $65, $00, $00, $10, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00,
    $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00,
    $00, $00, $00, $00, $00, $00);

Var
  Hab, Hmq, Frame, Client, BgWin, ChFrame, ChClient, ChList, Dummy : LongInt;
  CW, CH, ScrW, ScrH : LongInt;
  Page, Lang, Advanced, AutoMode : LongInt;
  NameZ, NameZ2 : Array[0..511] Of Byte;
  TxtBuf : Array[0..511] Of Byte;
  Qmsg : Array[0..7] Of LongInt;
  { controles de la page }
  Ctl : Array[0..39] Of LongInt;
  NCtl : LongInt;
  { configuration du systeme }
  CfgVal, CfgCnt : Array[0..NCfg - 1] Of LongInt;
  CfgX, CfgY : Array[0..NCfg - 1] Of LongInt;      { icone (haut gauche, depuis le haut) }
  CfgSpin : Array[0..NCfg - 1] Of Boolean;
  ChItem : LongInt;                                { choix en cours de modification (-1) }
  DispW, DispH, DispB : Array[0..31] Of LongInt;   { modes d'affichage proposes }
  NDisp : LongInt;
  { disques et partitions }
  NDiskT, DiskCur : LongInt;
  DiskSec : Array[0..3] Of LongInt;
  DiskModel : Array[0..3] Of String[40];
  Mbr : Array[0..511] Of Byte;
  PType, PStart, PCount, PFlag : Array[0..3] Of LongInt;
  RowKind, RowA, RowB : Array[0..15] Of LongInt;   { 0 partition (RowA = entree), 1 espace libre (A..B) }
  NRow, SelRow : LongInt;
  TgtEntry, TgtDrive, TgtStart, TgtCount, Formatted : LongInt;
  StatusMsg : String;
  { composants }
  OptDesk, OptUtil, OptTest, OptRam, OptGames, OptMM, OptNet : LongInt;
  { transfert }
  FName : Array[0..MaxFiles - 1] Of String[24];   { NOM.EXT, ou REPERT\NOM.EXT (exemples) }
  FSize : Array[0..MaxFiles - 1] Of LongInt;
  NFiles, CurF, HSrc, HDst, CopyStep, TotBytes, DoneBytes, CopiedFiles : LongInt;
  CurName, CopyErr, ShownName : String;
  LastDir : String;              { dernier sous-repertoire cree sur la cible }
  ShownFill : LongInt;
  CopyBuf : Array[0..ChunkSize - 1] Of Byte;
  Prm : Array[0..4] Of LongInt;
  TgtNtfs : Boolean;             { partition cible en NTFS (sinon HPFS) }
  TgtFat : Boolean;              { partition cible en FAT32 (FAT32.IFS) }
  BootLbaT, BootSizeT : Array[0..2] Of LongInt;

{ --- DOSCALLS.DLL et noyau --- }
Function DosFindFirst(PSpec, PHDir, Attr, PBuf, CbBuf, PCount, Level : LongInt) : LongInt; External 'DOSCALLS';
Function DosFindNext(HDir, PBuf, CbBuf, PCount : LongInt) : LongInt; External 'DOSCALLS';
Function DosFindClose(HDir : LongInt) : LongInt; External 'DOSCALLS';
Function DosOpen(PName, PHf, PAct, Cb, Attr, Fl, Mode, PEa : LongInt) : LongInt; External 'DOSCALLS';
Function DosRead(H, B, Cb, PA : LongInt) : LongInt; External 'DOSCALLS';
Function DosWrite(H, B, Cb, PA : LongInt) : LongInt; External 'DOSCALLS';
Function DosClose(H : LongInt) : LongInt; External 'DOSCALLS';
Function DosCreateDir(PName, PEa : LongInt) : LongInt; External 'DOSCALLS';
Function DosQueryFSInfo(Disk, Level, PBuf, Cb : LongInt) : LongInt; External 'DOSCALLS';
Function DosScanEnv(PName, PPValue : LongInt) : LongInt; External 'DOSCALLS';
Function KDisk(Op, P1, P2 : LongInt) : LongInt; External 'DOSCALLS' Name 'KrnDiskCtl';
Function KSetEnv(PName, PValue : LongInt) : LongInt; External 'DOSCALLS' Name 'SetEnvironmentVariableA';

{ --- PMWIN.DLL --- }
Function WinInitialize(Fl : LongInt) : LongInt; External 'PMWIN';
Function WinCreateMsgQueue(Hab, N : LongInt) : LongInt; External 'PMWIN';
Function WinSetCp(Hmq, Cp : LongInt) : LongInt; External 'PMWIN';
Function DosSetProcessCp(Cp : LongInt) : LongInt; External 'DOSCALLS';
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
Function WinUpdateWindow(H : LongInt) : LongInt; External 'PMWIN';
Function WinQueryWindowRect(H, P : LongInt) : LongInt; External 'PMWIN';
Function WinSetWindowPos(H, HB, X, Y, Cx, Cy, Fl : LongInt) : LongInt; External 'PMWIN';
Function WinSetFocus(HDesk, H : LongInt) : LongInt; External 'PMWIN';
Function WinSetWindowText(H, P : LongInt) : LongInt; External 'PMWIN';
Function WinQueryWindowText(H, Cch, P : LongInt) : LongInt; External 'PMWIN';
Function WinMessageBox(HPar, HOwn, PText, PCap, Id, Fl : LongInt) : LongInt; External 'PMWIN';
Function WinSendMsg(H, Msg, Mp1, Mp2 : LongInt) : LongInt; External 'PMWIN';
Function WinPostMsg(H, Msg, Mp1, Mp2 : LongInt) : LongInt; External 'PMWIN';
Function WinQuerySysValue(HD, Ix : LongInt) : LongInt; External 'PMWIN';
Function WinEnableWindow(H, En : LongInt) : LongInt; External 'PMWIN';
Function WinIsWindowEnabled(H : LongInt) : LongInt; External 'PMWIN';
Function WinQueryFocus(HDesk : LongInt) : LongInt; External 'PMWIN';
Function WinStartTimer(Hab, H, Id, Dt : LongInt) : LongInt; External 'PMWIN';
Function WinStopTimer(Hab, H, Id : LongInt) : LongInt; External 'PMWIN';
Function VioQueryModes(I, P : LongInt) : LongInt; External 'VIOCALLS' Name 'VIOQUERYMODES';

{ --- PMGPI.DLL --- }
Function GpiSetColor(Hps, C : LongInt) : LongInt; External 'PMGPI';
Function GpiMove(Hps, P : LongInt) : LongInt; External 'PMGPI';
Function GpiBox(Hps, Fl, P, H, V : LongInt) : LongInt; External 'PMGPI';
Function GpiLine(Hps, P : LongInt) : LongInt; External 'PMGPI';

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

Function Mb(Sectors : LongInt) : LongInt;
Begin
  Mb := Sectors Div 2048;
End;

{ ==================================================================== }
{ Langue : francais (defaut), anglais, allemand, espagnol, italien,    }
{ albanais                                                              }
{ ==================================================================== }

{ --- debut des textes CJK (TOOLS/MKCJKTX.PY) --- }
{ texte japonais (Lg 9, page 932), chinois (10, page 1381), coreen
  (11, page 949), russe (12, page 866), arabe (13, page 864, ordre
  visuel), roumain (14, page 852), portugais (6), suedois (7) ou
  danois (8) (page 850) du texte anglais E ; faux s'il
  n'y en a pas. Un % de E est
  une partie variable, recopiee a la place du % de la traduction.
  ECRIT PAR TOOLS/MKCJKTX.PY : modifier les textes dans cet outil. }
Function CjkPick(Lg : LongInt; Var R : String; A, B, C, D, E, F, G, H, I : String) : Boolean;
Begin
  If Lg = 9 Then R := A Else If Lg = 10 Then R := B Else If Lg = 11 Then R := C
  Else If Lg = 12 Then R := D Else If Lg = 13 Then R := E Else If Lg = 14 Then R := F
  Else If Lg = 6 Then R := G Else If Lg = 7 Then R := H Else R := I;
  CjkPick := True;
End;

Function CjkText(Lg : LongInt; E : String; Var R : String) : Boolean;
Var V : String; P : LongInt;
Begin
  CjkText := False;
  V := '';
  If E = 'Country' Then
  Begin
    CjkText := CjkPick(Lg, R,
      #$8D#$91,
      #$B9#$FA#$BC#$D2,
      #$B1#$B9#$B0#$A1,
      #$91#$E2#$E0#$A0#$AD#$A0,
      #$CF#$E4#$C8#$E4#$C7,
      #$DD'ar'#$C7,
      'Pa'#$A1's',
      'Land',
      'Land');
    Exit;
  End;
  If E = 'Keyboard' Then
  Begin
    CjkText := CjkPick(Lg, R,
      #$83'L'#$81'['#$83'{'#$81'['#$83'h',
      #$BC#$FC#$C5#$CC,
      #$C5#$B0#$BA#$B8#$B5#$E5,
      #$8A#$AB#$A0#$A2#$A8#$A0#$E2#$E3#$E0#$A0,
      #$AE#$EA#$CA#$A8#$E1#$E5#$E4#$C7' '#$C9#$CD#$E8#$E4,
      'Tastatur'#$C7,
      'Teclado',
      'Tangentbord',
      'Tastatur');
    Exit;
  End;
  If E = 'Language' Then
  Begin
    CjkText := CjkPick(Lg, R,
      #$8C#$BE#$8C#$EA,
      #$D3#$EF#$D1#$D4,
      #$BE#$F0#$BE#$EE,
      #$9F#$A7#$EB#$AA,
      #$C9#$F7#$E4#$E4#$C7,
      'Limb'#$C7,
      'Idioma',
      'Spr'#$86'k',
      'Sprog');
    Exit;
  End;
  If E = 'Mouse' Then
  Begin
    CjkText := CjkPick(Lg, R,
      #$83'}'#$83'E'#$83'X',
      #$CA#$F3#$B1#$EA,
      #$B8#$B6#$BF#$EC#$BD#$BA,
      #$8C#$EB#$E8#$EC,
      #$C9#$D1#$A5#$E1#$E4#$C7,
      'Mouse',
      'Rato',
      'Mus',
      'Mus');
    Exit;
  End;
  If E = 'Serial Device Support' Then
  Begin
    CjkText := CjkPick(Lg, R,
      #$83'V'#$83#$8A#$83'A'#$83#$8B#$91#$95#$92'u'#$83'T'#$83'|'#$81'['#$83'g',
      #$B4#$AE#$D0#$D0#$C9#$E8#$B1#$B8#$D6#$A7#$B3#$D6,
      #$C1#$F7#$B7#$C4' '#$C0#$E5#$C4#$A1' '#$C1#$F6#$BF#$F8,
      #$8F#$AE#$A4#$A4#$A5#$E0#$A6#$AA#$A0' '#$AF#$AE#$E1#$AB#$A5#$A4#$AE#$A2
      + #$A0#$E2#$A5#$AB#$EC#$AD#$EB#$E5' '#$E3#$E1#$E2#$E0#$AE#$A9#$E1#$E2#$A2,
      #$C9#$EA#$E4#$D3#$E4#$D3#$CA#$E4#$C7' '#$C9#$D2#$F4#$CC#$99#$C7' '#$EF#$D9
      + #$CF,
      'Suport dispozitive seriale',
      'Suporte de dispositivos s'#$82'rie',
      'St'#$94'd f'#$94'r serieenheter',
      'Serielle enheder');
    Exit;
  End;
  If E = 'Primary Display' Then
  Begin
    CjkText := CjkPick(Lg, R,
      '1'#$8E#$9F#$83'f'#$83'B'#$83'X'#$83'v'#$83#$8C#$83'C',
      #$D6#$F7#$CF#$D4#$CA#$BE#$C6#$F7,
      #$B1#$E2#$BA#$BB' '#$B5#$F0#$BD#$BA#$C7#$C3#$B7#$B9#$C0#$CC,
      #$8E#$E1#$AD#$AE#$A2#$AD#$AE#$A9' '#$A4#$A8#$E1#$AF#$AB#$A5#$A9,
      #$C9#$EA#$D3#$A8#$D3#$99#$C7' '#$C9#$D4#$A8#$D4#$E4#$C7,
      'Ecran principal',
      'Ecr'#$C6' principal',
      'Prim'#$84'r bildsk'#$84'rm',
      'Prim'#$91'r sk'#$91'rm');
    Exit;
  End;
  If E = 'Secondary Display' Then
  Begin
    CjkText := CjkPick(Lg, R,
      '2'#$8E#$9F#$83'f'#$83'B'#$83'X'#$83'v'#$83#$8C#$83'C',
      #$B8#$A8#$D6#$FA#$CF#$D4#$CA#$BE#$C6#$F7,
      #$BA#$B8#$C1#$B6' '#$B5#$F0#$BD#$BA#$C7#$C3#$B7#$B9#$C0#$CC,
      #$84#$AE#$AF#$AE#$AB#$AD#$A8#$E2#$A5#$AB#$EC#$AD#$EB#$A9' '#$A4#$A8#$E1
      + #$AF#$AB#$A5#$A9,
      #$C9#$EA#$E8#$E6#$A8#$CB#$E4#$C7' '#$C9#$D4#$A8#$D4#$E4#$C7,
      'Ecran secundar',
      'Ecr'#$C6' secund'#$A0'rio',
      'Sekund'#$84'r bildsk'#$84'rm',
      'Sekund'#$91'r sk'#$91'rm');
    Exit;
  End;
  If E = 'Advanced Power Management' Then
  Begin
    CjkText := CjkPick(Lg, R,
      #$8A'g'#$92#$A3#$93'd'#$8C#$B9#$8A#$C7#$97#$9D' (APM)',
      #$B8#$DF#$BC#$B6#$B5#$E7#$D4#$B4#$B9#$DC#$C0#$ED' (APM)',
      #$B0#$ED#$B1#$DE' '#$C0#$FC#$BF#$F8' '#$B0#$FC#$B8#$AE' (APM)',
      #$93#$AF#$E0#$A0#$A2#$AB#$A5#$AD#$A8#$A5' '#$AF#$A8#$E2#$A0#$AD#$A8#$A5
      + #$AC' APM',
      #$C9#$E5#$CF#$E2#$CA#$E5#$E4#$C7' '#$C9#$E2#$A8#$D7#$E4#$C7' '#$C9#$D1#$C7
      + #$CF#$C7,
      'Gestionare avansat'#$C7' a energiei',
      'Gest'#$C6'o avan'#$87'ada de energia',
      'Avancerad energisparfunktion',
      'Avanceret str'#$9B'mstyring');
    Exit;
  End;
  If E = 'PCMCIA Support' Then
  Begin
    CjkText := CjkPick(Lg, R,
      'PCMCIA '#$83'T'#$83'|'#$81'['#$83'g',
      'PCMCIA '#$D6#$A7#$B3#$D6,
      'PCMCIA '#$C1#$F6#$BF#$F8,
      #$8F#$AE#$A4#$A4#$A5#$E0#$A6#$AA#$A0' PCMCIA',
      'PCMCIA '#$EF#$D9#$CF,
      'Suport PCMCIA',
      'Suporte PCMCIA',
      'St'#$94'd f'#$94'r PCMCIA',
      'Underst'#$9B'ttelse af PCMCIA');
    Exit;
  End;
  If E = 'CD-ROM Device Support' Then
  Begin
    CjkText := CjkPick(Lg, R,
      'CD-ROM '#$91#$95#$92'u'#$83'T'#$83'|'#$81'['#$83'g',
      'CD-ROM '#$C9#$E8#$B1#$B8#$D6#$A7#$B3#$D6,
      'CD-ROM '#$C0#$E5#$C4#$A1' '#$C1#$F6#$BF#$F8,
      #$8F#$AE#$A4#$A4#$A5#$E0#$A6#$AA#$A0' '#$E3#$E1#$E2#$E0#$AE#$A9#$E1#$E2
      + #$A2' CD-ROM',
      'CD-ROM '#$C9#$D2#$F4#$CC#$C3' '#$EF#$D9#$CF,
      'Suport dispozitive CD-ROM',
      'Suporte de unidades CD-ROM',
      'St'#$94'd f'#$94'r CD-ROM-enheter',
      'Underst'#$9B'ttelse af cd-rom-drev');
    Exit;
  End;
  If E = 'Printer' Then
  Begin
    CjkText := CjkPick(Lg, R,
      #$83'v'#$83#$8A#$83#$93#$83'^'#$81'[',
      #$B4#$F2#$D3#$A1#$BB#$FA,
      #$C7#$C1#$B8#$B0#$C5#$CD,
      #$8F#$E0#$A8#$AD#$E2#$A5#$E0,
      #$C9#$EC#$C8#$A8#$D7#$E4#$C7,
      'Imprimant'#$C7,
      'Impressora',
      'Skrivare',
      'Printer');
    Exit;
  End;
  If E = 'Multimedia Device Support' Then
  Begin
    CjkText := CjkPick(Lg, R,
      #$83'}'#$83#$8B#$83'`'#$83#$81#$83'f'#$83'B'#$83'A'#$91#$95#$92'u'#$83'T'#$83
      + '|'#$81'['#$83'g',
      #$B6#$E0#$C3#$BD#$CC#$E5#$C9#$E8#$B1#$B8#$D6#$A7#$B3#$D6,
      #$B8#$D6#$C6#$BC#$B9#$CC#$B5#$F0#$BE#$EE' '#$C0#$E5#$C4#$A1' '#$C1#$F6#$BF
      + #$F8,
      #$8F#$AE#$A4#$A4#$A5#$E0#$A6#$AA#$A0' '#$AC#$E3#$AB#$EC#$E2#$A8#$AC#$A5
      + #$A4#$A8#$A0'-'#$E3#$E1#$E2#$E0#$AE#$A9#$E1#$E2#$A2,
      #$C9#$CF#$CF#$EC#$CA#$E5#$E4#$C7' '#$D7#$C6#$A8#$D3#$E8#$E4#$C7' '#$C9#$D2
      + #$F4#$CC#$C3' '#$EF#$D9#$CF,
      'Suport dispozitive multimedia',
      'Suporte multim'#$82'dia',
      'St'#$94'd f'#$94'r multimediaenheter',
      'Multimedieenheder');
    Exit;
  End;
  If E = 'SCSI Adapter Support' Then
  Begin
    CjkText := CjkPick(Lg, R,
      'SCSI '#$83'A'#$83'_'#$83'v'#$83'^'#$81'['#$81'E'#$83'T'#$83'|'#$81'['#$83
      + 'g',
      'SCSI '#$CA#$CA#$C5#$E4#$C6#$F7#$D6#$A7#$B3#$D6,
      'SCSI '#$BE#$EE#$B4#$F0#$C5#$CD' '#$C1#$F6#$BF#$F8,
      #$8F#$AE#$A4#$A4#$A5#$E0#$A6#$AA#$A0' '#$A0#$A4#$A0#$AF#$E2#$A5#$E0#$AE
      + #$A2' SCSI',
      'SCSI '#$AA#$9D#$E8#$CD#$E5' '#$EF#$D9#$CF,
      'Suport adaptor SCSI',
      'Suporte de adaptadores SCSI',
      'St'#$94'd f'#$94'r SCSI-kort',
      'Underst'#$9B'ttelse af SCSI-kort');
    Exit;
  End;
  If E = 'No Support Installed' Then
  Begin
    CjkText := CjkPick(Lg, R,
      #$83'T'#$83'|'#$81'['#$83'g'#$82#$C8#$82#$B5,
      #$CE#$B4#$B0#$B2#$D7#$B0#$D6#$A7#$B3#$D6,
      #$C1#$F6#$BF#$F8' '#$BC#$B3#$C4#$A1' '#$BE#$C8' '#$B5#$CA,
      #$8F#$AE#$A4#$A4#$A5#$E0#$A6#$AA#$A0' '#$AD#$A5' '#$E3#$E1#$E2#$A0#$AD#$AE
      + #$A2#$AB#$A5#$AD#$A0,
      #$EF#$D9#$CF#$E4#$C7' '#$AA#$EA#$C8#$CB#$CA' '#$EF#$CA#$EA' '#$EF#$E4,
      'F'#$C7'r'#$C7' suport instalat',
      'Sem suporte instalado',
      'Inget st'#$94'd installerat',
      'Ingen underst'#$9B'ttelse');
    Exit;
  End;
  If E = 'PS/2 (tm) Style Pointing Device' Then
  Begin
    CjkText := CjkPick(Lg, R,
      'PS/2 (tm) '#$8C'^'#$83'}'#$83'E'#$83'X',
      'PS/2 (tm) '#$D0#$CD#$D6#$B8#$B5#$E3#$C9#$E8#$B1#$B8,
      'PS/2 (tm) '#$C7#$FC' '#$C6#$F7#$C0#$CE#$C6#$C3' '#$C0#$E5#$C4#$A1,
      #$93#$AA#$A0#$A7#$EB#$A2#$A0#$EE#$E9#$A5#$A5' '#$E3#$E1#$E2#$E0#$AE#$A9
      + #$E1#$E2#$A2#$AE' '#$E2#$A8#$AF#$A0' PS/2 (tm)',
      '(PS/2 (tm '#$DF#$E8#$E6' '#$F2#$E5' '#$D1#$EA#$D4#$A5#$CA' '#$D2#$A8#$F4
      + #$CC,
      'Mouse PS/2 (tm)',
      'Rato PS/2 (tm)',
      'Mus av PS/2 (tm)-typ',
      'Mus af PS/2 (tm)-typen');
    Exit;
  End;
  If E = 'No Mouse' Then
  Begin
    CjkText := CjkPick(Lg, R,
      #$83'}'#$83'E'#$83'X'#$82#$C8#$82#$B5,
      #$CE#$DE#$CA#$F3#$B1#$EA,
      #$B8#$B6#$BF#$EC#$BD#$BA' '#$BE#$F8#$C0#$BD,
      #$81#$A5#$A7' '#$AC#$EB#$E8#$A8,
      #$C9#$D1#$A5#$E1' '#$F2#$E8#$CF#$C8,
      'F'#$C7'r'#$C7' mouse',
      'Sem rato',
      'Ingen mus',
      'Ingen mus');
    Exit;
  End;
  If E = 'colors' Then
  Begin
    CjkText := CjkPick(Lg, R,
      #$90'F',
      #$C9#$AB,
      #$BB#$F6,
      #$E6#$A2#$A5#$E2#$AE#$A2,
      #$F2#$E8#$E4,
      'culori',
      'cores',
      'f'#$84'rger',
      'farver');
    Exit;
  End;
  If E = 'None' Then
  Begin
    CjkText := CjkPick(Lg, R,
      #$82#$C8#$82#$B5,
      #$CE#$DE,
      #$BE#$F8#$C0#$BD,
      #$8D#$A5#$E2,
      #$C1#$F6#$D4' '#$9D,
      'Niciunul',
      'Nenhum',
      'Ingen',
      'Ingen');
    Exit;
  End;
  If E = 'Support Installed' Then
  Begin
    CjkText := CjkPick(Lg, R,
      #$83'T'#$83'|'#$81'['#$83'g'#$82#$A0#$82#$E8,
      #$D2#$D1#$B0#$B2#$D7#$B0#$D6#$A7#$B3#$D6,
      #$C1#$F6#$BF#$F8' '#$BC#$B3#$C4#$A1#$B5#$CA,
      #$8F#$AE#$A4#$A4#$A5#$E0#$A6#$AA#$A0' '#$E3#$E1#$E2#$A0#$AD#$AE#$A2#$AB
      + #$A5#$AD#$A0,
      #$EF#$D9#$CF#$E4#$C7' '#$AA#$EA#$C8#$CB#$CA' '#$EF#$CA,
      'Suport instalat',
      'Suporte instalado',
      'St'#$94'd installerat',
      'Underst'#$9B'ttelse installeret');
    Exit;
  End;
  If E = 'Other' Then
  Begin
    CjkText := CjkPick(Lg, R,
      #$82#$BB#$82#$CC#$91#$BC,
      #$C6#$E4#$CB#$FB,
      #$B1#$E2#$C5#$B8,
      #$84#$E0#$E3#$A3#$AE#$A5,
      #$E9#$D1#$CE#$C3,
      'Altul',
      'Outro',
      'Annan',
      'Anden');
    Exit;
  End;
  If E = 'No printers attached' Then
  Begin
    CjkText := CjkPick(Lg, R,
      #$83'v'#$83#$8A#$83#$93#$83'^'#$81'['#$82#$C8#$82#$B5,
      #$CE#$B4#$C1#$AC#$BD#$D3#$B4#$F2#$D3#$A1#$BB#$FA,
      #$BF#$AC#$B0#$E1#$B5#$C8' '#$C7#$C1#$B8#$B0#$C5#$CD' '#$BE#$F8#$C0#$BD,
      #$8F#$E0#$A8#$AD#$E2#$A5#$E0#$EB' '#$AD#$A5' '#$AF#$AE#$A4#$AA#$AB#$EE#$E7
      + #$A5#$AD#$EB,
      #$C9#$E4#$D5#$CA#$E5' '#$AA#$A8#$EC#$C8#$A8#$D7' '#$CF#$CC#$E8#$CA' '#$9D,
      'F'#$C7'r'#$C7' imprimant'#$C7,
      'Sem impressora',
      'Ingen skrivare',
      'Ingen printer');
    Exit;
  End;
  If E = 'Automatic detection' Then
  Begin
    CjkText := CjkPick(Lg, R,
      #$8E#$A9#$93#$AE#$8C#$9F#$8F'o',
      #$D7#$D4#$B6#$AF#$BC#$EC#$B2#$E2,
      #$C0#$DA#$B5#$BF' '#$B0#$A8#$C1#$F6,
      #$80#$A2#$E2#$AE#$AC#$A0#$E2#$A8#$E7#$A5#$E1#$AA#$AE#$A5' '#$AE#$AF#$E0
      + #$A5#$A4#$A5#$AB#$A5#$AD#$A8#$A5,
      #$F6#$C6#$A8#$E2#$E4#$CA#$E4#$C7' '#$BA#$D4#$E3#$E4#$C7,
      'Detectare automat'#$C7,
      'Dete'#$87#$C6'o autom'#$A0'tica',
      'Hitta automatiskt',
      'Find automatisk');
    Exit;
  End;
  If E = 'OS/2-0 Installation' Then
  Begin
    CjkText := CjkPick(Lg, R,
      'OS/2-0 '#$83'C'#$83#$93#$83'X'#$83'g'#$81'['#$83#$8B,
      'OS/2-0 '#$B0#$B2#$D7#$B0,
      'OS/2-0 '#$BC#$B3#$C4#$A1,
      #$93#$E1#$E2#$A0#$AD#$AE#$A2#$AA#$A0' OS/2-0',
      'OS/2-0 '#$AA#$EA#$C8#$CB#$CA,
      'Instalare OS/2-0',
      'Instala'#$87#$C6'o do OS/2-0',
      'Installation av OS/2-0',
      'Installation af OS/2-0');
    Exit;
  End;
  If E = 'Back' Then
  Begin
    CjkText := CjkPick(Lg, R,
      #$96#$DF#$82#$E9,
      #$C9#$CF#$D2#$BB#$B2#$BD,
      #$B5#$DA#$B7#$CE,
      #$8D#$A0#$A7#$A0#$A4,
      #$DF#$E8#$CC#$D1,
      #$D7'napoi',
      'Anterior',
      'Bak'#$86't',
      'Tilbage');
    Exit;
  End;
  If E = 'Help' Then
  Begin
    CjkText := CjkPick(Lg, R,
      #$83'w'#$83#$8B#$83'v',
      #$B0#$EF#$D6#$FA,
      #$B5#$B5#$BF#$F2#$B8#$BB,
      #$91#$AF#$E0#$A0#$A2#$AA#$A0,
      #$AA#$A8#$E5#$EA#$E4#$EC#$CA,
      'Ajutor',
      'Ajuda',
      'Hj'#$84'lp',
      'Hj'#$91'lp');
    Exit;
  End;
  If E = 'Extended' Then
  Begin
    CjkText := CjkPick(Lg, R,
      #$8A'g'#$92#$A3,
      #$C0#$A9#$D5#$B9,
      #$C8#$AE#$C0#$E5,
      #$90#$A0#$E1#$E8#$A8#$E0#$A5#$AD#$AD#$EB#$A9,
      #$CF#$CA#$E5#$E5,
      'Extins'#$C7,
      'Estendida',
      'Ut'#$94'kad',
      'Udvidet');
    Exit;
  End;
  If E = 'Free space' Then
  Begin
    CjkText := CjkPick(Lg, R,
      #$8B#$F3#$82#$AB#$97#$CC#$88#$E6,
      #$BF#$C9#$D3#$C3#$BF#$D5#$BC#$E4,
      #$BA#$F3' '#$B0#$F8#$B0#$A3,
      #$91#$A2#$AE#$A1#$AE#$A4#$AD#$AE#$A5' '#$AC#$A5#$E1#$E2#$AE,
      #$C9#$D1#$CD' '#$C9#$CD#$A8#$D3#$E5,
      'Spa'#$EE'iu liber',
      'Espa'#$87'o livre',
      'Ledigt utrymme',
      'Ledig plads');
    Exit;
  End;
  If E = 'startable' Then
  Begin
    CjkText := CjkPick(Lg, R,
      #$8B'N'#$93#$AE#$89#$C2#$94'\',
      #$BF#$C9#$C6#$F4#$B6#$AF,
      #$BD#$C3#$B5#$BF' '#$B0#$A1#$B4#$C9,
      #$A7#$A0#$A3#$E0#$E3#$A7#$AE#$E7#$AD#$EB#$A9,
      #$FB#$EA#$F7#$D4#$CA#$E4#$E4' '#$FB#$C8#$A8#$E2,
      'bootabil'#$C7,
      'arranc'#$A0'vel',
      'startbar',
      'startbar');
    Exit;
  End;
  If E = 'Cancel' Then
  Begin
    CjkText := CjkPick(Lg, R,
      #$8E#$E6#$8F#$C1,
      #$C8#$A1#$CF#$FB,
      #$C3#$EB#$BC#$D2,
      #$8E#$E2#$AC#$A5#$AD#$A0,
      #$C1#$A8#$F7#$E4#$C7,
      'Anulare',
      'Cancelar',
      'Avbryt',
      'Annuller');
    Exit;
  End;
  If E = 'Welcome' Then
  Begin
    CjkText := CjkPick(Lg, R,
      #$82#$E6#$82#$A4#$82#$B1#$82#$BB,
      #$BB#$B6#$D3#$AD,
      #$C8#$AF#$BF#$B5#$C7#$D5#$B4#$CF#$B4#$D9,
      #$84#$AE#$A1#$E0#$AE' '#$AF#$AE#$A6#$A0#$AB#$AE#$A2#$A0#$E2#$EC,
      #$A8#$C8#$CD#$D1#$E5,
      'Bun venit',
      'Bem-vindo',
      'V'#$84'lkommen',
      'Velkommen');
    Exit;
  End;
  If E = 'System Configuration' Then
  Begin
    CjkText := CjkPick(Lg, R,
      #$83'V'#$83'X'#$83'e'#$83#$80#$8D'\'#$90#$AC,
      #$CF#$B5#$CD#$B3#$C5#$E4#$D6#$C3,
      #$BD#$C3#$BD#$BA#$C5#$DB' '#$B1#$B8#$BC#$BA,
      #$8A#$AE#$AD#$E4#$A8#$A3#$E3#$E0#$A0#$E6#$A8#$EF' '#$E1#$A8#$E1#$E2#$A5
      + #$AC#$EB,
      #$EF#$A8#$D8#$E6#$E4#$C7' '#$F2#$EA#$E8#$E3#$CA,
      'Configurare sistem',
      'Configura'#$87#$C6'o do sistema',
      'Systemkonfiguration',
      'Systemkonfiguration');
    Exit;
  End;
  If E = 'Hard Disk Partitioning' Then
  Begin
    CjkText := CjkPick(Lg, R,
      #$83'n'#$81'['#$83'h'#$83'f'#$83'B'#$83'X'#$83'N'#$82#$CC#$8B#$E6#$89#$E6
      + #$95#$AA#$82#$AF,
      #$D3#$B2#$C5#$CC#$B7#$D6#$C7#$F8,
      #$C7#$CF#$B5#$E5' '#$B5#$F0#$BD#$BA#$C5#$A9' '#$BA#$D0#$C7#$D2,
      #$90#$A0#$A7#$A1#$A8#$A5#$AD#$A8#$A5' '#$A6#$A5#$E1#$E2#$AA#$AE#$A3#$AE
      + ' '#$A4#$A8#$E1#$AA#$A0,
      #$A9#$E4#$D5#$E4#$C7' '#$BE#$D1#$E2#$E4#$C7' '#$EF#$EA#$D3#$E2#$CA,
      'Parti'#$EE'ionarea discului',
      'Parti'#$87#$C6'o do disco r'#$A1'gido',
      'Partitionering av h'#$86'rddisken',
      'Partitionering af harddisken');
    Exit;
  End;
  If E = 'Formatting' Then
  Begin
    CjkText := CjkPick(Lg, R,
      #$83't'#$83'H'#$81'['#$83'}'#$83'b'#$83'g',
      #$B8#$F1#$CA#$BD#$BB#$AF,
      #$C6#$F7#$B8#$CB,
      #$94#$AE#$E0#$AC#$A0#$E2#$A8#$E0#$AE#$A2#$A0#$AD#$A8#$A5,
      #$C9#$C6#$EA#$F4#$CA#$E4#$C7,
      'Formatare',
      'Formata'#$87#$C6'o',
      'Formatering',
      'Formatering');
    Exit;
  End;
  If E = 'Select Components' Then
  Begin
    CjkText := CjkPick(Lg, R,
      #$83'R'#$83#$93#$83'|'#$81'['#$83'l'#$83#$93#$83'g'#$82#$CC#$91'I'#$91#$F0,
      #$D1#$A1#$D4#$F1#$D7#$E9#$BC#$FE,
      #$B1#$B8#$BC#$BA' '#$BF#$E4#$BC#$D2' '#$BC#$B1#$C5#$C3,
      #$82#$EB#$A1#$AE#$E0' '#$AA#$AE#$AC#$AF#$AE#$AD#$A5#$AD#$E2#$AE#$A2,
      #$AA#$A8#$E6#$E8#$E3#$E5#$E4#$C7' '#$CF#$EA#$CF#$CD#$CA,
      'Selectare componente',
      'Selecionar componentes',
      'V'#$84'lj komponenter',
      'V'#$91'lg komponenter');
    Exit;
  End;
  If E = 'Transferring Files' Then
  Begin
    CjkText := CjkPick(Lg, R,
      #$83't'#$83'@'#$83'C'#$83#$8B#$82#$CC#$93']'#$91#$97,
      #$B4#$AB#$CB#$CD#$CE#$C4#$BC#$FE,
      #$C6#$C4#$C0#$CF' '#$C0#$FC#$BC#$DB,
      #$8A#$AE#$AF#$A8#$E0#$AE#$A2#$A0#$AD#$A8#$A5' '#$E4#$A0#$A9#$AB#$AE#$A2,
      #$AA#$A8#$E1#$E4#$E5#$E4#$C7' '#$FB#$E2#$E6,
      'Transfer de fi'#$AD'iere',
      'Transfer'#$88'ncia de ficheiros',
      #$99'verf'#$94'ring av filer',
      'Overf'#$9B'rsel af filer');
    Exit;
  End;
  If E = 'Installation Complete' Then
  Begin
    CjkText := CjkPick(Lg, R,
      #$83'C'#$83#$93#$83'X'#$83'g'#$81'['#$83#$8B#$8A#$AE#$97#$B9,
      #$B0#$B2#$D7#$B0#$CD#$EA#$B3#$C9,
      #$BC#$B3#$C4#$A1' '#$BF#$CF#$B7#$E1,
      #$93#$E1#$E2#$A0#$AD#$AE#$A2#$AA#$A0' '#$A7#$A0#$A2#$A5#$E0#$E8#$A5#$AD
      + #$A0,
      #$AA#$EA#$C8#$CB#$CA#$E4#$C7' '#$FB#$E5#$CA#$E3#$C7,
      'Instalare terminat'#$C7,
      'Instala'#$87#$C6'o conclu'#$A1'da',
      'Installationen '#$84'r klar',
      'Installationen er fuldf'#$9B'rt');
    Exit;
  End;
  If E = 'Easy Installation' Then
  Begin
    CjkText := CjkPick(Lg, R,
      #$8A#$C8#$88#$D5#$83'C'#$83#$93#$83'X'#$83'g'#$81'['#$83#$8B,
      #$BC#$F2#$D2#$D7#$B0#$B2#$D7#$B0,
      #$B0#$A3#$C6#$ED' '#$BC#$B3#$C4#$A1,
      #$8F#$E0#$AE#$E1#$E2#$A0#$EF' '#$E3#$E1#$E2#$A0#$AD#$AE#$A2#$AA#$A0,
      #$FB#$F4#$D3#$E4#$C7' '#$AA#$EA#$C8#$CB#$CA#$E4#$C7,
      'Instalare u'#$AD'oar'#$C7,
      'Instala'#$87#$C6'o f'#$A0'cil',
      'Enkel installation',
      'Nem installation');
    Exit;
  End;
  If E = 'Advanced Installation' Then
  Begin
    CjkText := CjkPick(Lg, R,
      #$8A'g'#$92#$A3#$83'C'#$83#$93#$83'X'#$83'g'#$81'['#$83#$8B,
      #$B8#$DF#$BC#$B6#$B0#$B2#$D7#$B0,
      #$B0#$ED#$B1#$DE' '#$BC#$B3#$C4#$A1,
      #$90#$A0#$E1#$E8#$A8#$E0#$A5#$AD#$AD#$A0#$EF' '#$E3#$E1#$E2#$A0#$AD#$AE
      + #$A2#$AA#$A0,
      #$EF#$CF#$E2#$CA#$E5#$E4#$C7' '#$AA#$EA#$C8#$CB#$CA#$E4#$C7,
      'Instalare avansat'#$C7,
      'Instala'#$87#$C6'o avan'#$87'ada',
      'Avancerad installation',
      'Avanceret installation');
    Exit;
  End;
  If E = 'Exit' Then
  Begin
    CjkText := CjkPick(Lg, R,
      #$8F'I'#$97#$B9,
      #$CD#$CB#$B3#$F6,
      #$C1#$BE#$B7#$E1,
      #$82#$EB#$E5#$AE#$A4,
      #$AD#$E8#$D1#$CE,
      'Ie'#$AD'ire',
      'Sair',
      'Avsluta',
      'Afslut');
    Exit;
  End;
  If E = 'Create' Then
  Begin
    CjkText := CjkPick(Lg, R,
      #$8D#$EC#$90#$AC,
      #$B4#$B4#$BD#$A8,
      #$B8#$B8#$B5#$E9#$B1#$E2,
      #$91#$AE#$A7#$A4#$A0#$E2#$EC,
      #$C1#$A8#$D4#$E6#$C7,
      'Creeaz'#$C7,
      'Criar',
      'Skapa',
      'Opret');
    Exit;
  End;
  If E = 'Delete' Then
  Begin
    CjkText := CjkPick(Lg, R,
      #$8D#$ED#$8F#$9C,
      #$C9#$BE#$B3#$FD,
      #$BB#$E8#$C1#$A6,
      #$93#$A4#$A0#$AB#$A8#$E2#$EC,
      #$BA#$D0#$CD,
      #$B8'terge',
      'Eliminar',
      'Ta bort',
      'Slet');
    Exit;
  End;
  If E = 'Install on this partition' Then
  Begin
    CjkText := CjkPick(Lg, R,
      #$82#$B1#$82#$CC#$8B#$E6#$89#$E6#$82#$C9#$83'C'#$83#$93#$83'X'#$83'g'#$81
      + '['#$83#$8B,
      #$B0#$B2#$D7#$B0#$B5#$BD#$B4#$CB#$B7#$D6#$C7#$F8,
      #$C0#$CC' '#$C6#$C4#$C6#$BC#$BC#$C7#$BF#$A1' '#$BC#$B3#$C4#$A1,
      #$93#$E1#$E2#$A0#$AD#$AE#$A2#$A8#$E2#$EC' '#$A2' '#$ED#$E2#$AE#$E2' '#$E0
      + #$A0#$A7#$A4#$A5#$AB,
      #$EF#$D3#$E2#$E4#$C7' '#$C7#$D0#$E7' '#$F5#$E4#$D9' '#$AA#$EA#$C8#$CB#$CA
      + #$E4#$C7,
      'Instaleaz'#$C7' pe aceast'#$C7' parti'#$EE'ie',
      'Instalar nesta parti'#$87#$C6'o',
      'Installera p'#$86' denna partition',
      'Installer p'#$86' denne partition');
    Exit;
  End;
  If E = 'Next disk' Then
  Begin
    CjkText := CjkPick(Lg, R,
      #$8E#$9F#$82#$CC#$83'f'#$83'B'#$83'X'#$83'N',
      #$CF#$C2#$D2#$BB#$B8#$F6#$B4#$C5#$C5#$CC,
      #$B4#$D9#$C0#$BD' '#$B5#$F0#$BD#$BA#$C5#$A9,
      #$91#$AB#$A5#$A4#$E3#$EE#$E9#$A8#$A9' '#$A4#$A8#$E1#$AA,
      #$F6#$E4#$A8#$CA#$E4#$C7' '#$BE#$D1#$E2#$E4#$C7,
      'Disc urm'#$C7'tor',
      'Disco seguinte',
      'N'#$84'sta disk',
      'N'#$91'ste disk');
    Exit;
  End;
  If E = 'HPFS - High Performance File System (recommended)' Then
  Begin
    CjkText := CjkPick(Lg, R,
      'HPFS - '#$8D#$82#$90#$AB#$94'\'#$83't'#$83'@'#$83'C'#$83#$8B#$81'E'#$83
      + 'V'#$83'X'#$83'e'#$83#$80' ('#$90#$84#$8F#$A7')',
      'HPFS - '#$B8#$DF#$D0#$D4#$C4#$DC#$CE#$C4#$BC#$FE#$CF#$B5#$CD#$B3' ('#$CD
      + #$C6#$BC#$F6')',
      'HPFS - '#$B0#$ED#$BC#$BA#$B4#$C9' '#$C6#$C4#$C0#$CF' '#$BD#$C3#$BD#$BA
      + #$C5#$DB' ('#$B1#$C7#$C0#$E5')',
      'HPFS - '#$A2#$EB#$E1#$AE#$AA#$AE#$AF#$E0#$AE#$A8#$A7#$A2#$AE#$A4#$A8#$E2
      + #$A5#$AB#$EC#$AD#$A0#$EF' '#$E4#$A0#$A9#$AB#$AE#$A2#$A0#$EF' '#$E1#$A8#$E1
      + #$E2#$A5#$AC#$A0' ('#$E0#$A5#$AA#$AE#$AC#$A5#$AD#$A4#$E3#$A5#$E2#$E1#$EF
      + ')',
      '('#$F3#$C8' '#$F5#$D5#$E8#$E5') '#$C1#$C7#$CF#$99#$C7' '#$F6#$E4#$A8#$D9
      + ' '#$AA#$A8#$E1#$E4#$E5' '#$EF#$A8#$D8#$E6' - HPFS',
      'HPFS - High Performance File System (recomandat)',
      'HPFS - Sistema de ficheiros de alto desempenho (recomendado)',
      'HPFS - H'#$94'gpresterande filsystem (rekommenderas)',
      'HPFS - H'#$9B'jtydende filsystem (anbefales)');
    Exit;
  End;
  If E = 'NTFS - shared with Windows and Linux (NTFS.IFS)' Then
  Begin
    CjkText := CjkPick(Lg, R,
      'NTFS - Windows '#$82#$E2' Linux '#$82#$C6#$8B#$A4#$97'p (NTFS.IFS)',
      'NTFS - '#$D3#$EB' Windows '#$BA#$CD' Linux '#$B9#$B2#$CF#$ED' (NTFS.IFS)',
      'NTFS - Windows, Linux '#$BF#$CD' '#$B0#$F8#$C0#$AF' (NTFS.IFS)',
      'NTFS - '#$AE#$A1#$E9#$A0#$EF' '#$E1' Windows '#$A8' Linux (NTFS.IFS)',
      '(Linux (NTFS.IFS '#$E8' Windows '#$C5#$E5' '#$FC#$D1#$CA#$D4#$E5' - NTFS',
      'NTFS - partajat cu Windows '#$AD'i Linux (NTFS.IFS)',
      'NTFS - partilhado com Windows e Linux (NTFS.IFS)',
      'NTFS - delas med Windows och Linux (NTFS.IFS)',
      'NTFS - deles med Windows og Linux (NTFS.IFS)');
    Exit;
  End;
  If E = 'FAT32 - readable everywhere: DOS, Windows, Linux (FAT32.IFS)' Then
  Begin
    CjkText := CjkPick(Lg, R,
      'FAT32 - DOS, Windows, Linux '#$82#$C5#$93#$C7#$82#$DF#$82#$E9' (FAT32.IFS)',
      'FAT32 - DOS, Windows, Linux '#$BE#$F9#$BF#$C9#$B6#$C1#$C8#$A1' (FAT32.IFS)',
      'FAT32 - DOS, Windows, Linux '#$BF#$A1#$BC#$AD' '#$C0#$D0#$B1#$E2' '#$B0
      + #$A1#$B4#$C9' (FAT32.IFS)',
      'FAT32 - '#$E7#$A8#$E2#$A0#$A5#$E2#$E1#$EF' '#$A2#$A5#$A7#$A4#$A5': DOS, Windows, Linux (FAT32.IFS)',
      '(Linux (FAT32.IFS '#$E8' Windows '#$E8' DOS :'#$F2#$A8#$E3#$E5' '#$FB#$E3
      + ' '#$F6#$E1' '#$C1#$E8#$D1#$E2#$E5' - FAT32',
      'FAT32 - lizibil peste tot: DOS, Windows, Linux (FAT32.IFS)',
      'FAT32 - leg'#$A1'vel em todo o lado: DOS, Windows, Linux (FAT32.IFS)',
      'FAT32 - l'#$84'sbart '#$94'verallt: DOS, Windows, Linux (FAT32.IFS)',
      'FAT32 - kan l'#$91'ses overalt: DOS, Windows, Linux (FAT32.IFS)');
    Exit;
  End;
  If E = 'Do not format: keep the existing files (HPFS, NTFS, FAT32)' Then
  Begin
    CjkText := CjkPick(Lg, R,
      #$83't'#$83'H'#$81'['#$83'}'#$83'b'#$83'g'#$82#$B5#$82#$C8#$82#$A2': '#$8A
      + #$F9#$91#$B6#$82#$CC#$83't'#$83'@'#$83'C'#$83#$8B#$82#$F0#$8E'c'#$82#$B7
      + ' (HPFS, NTFS, FAT32)',
      #$B2#$BB#$B8#$F1#$CA#$BD#$BB#$AF': '#$B1#$A3#$C1#$F4#$CF#$D6#$D3#$D0#$CE
      + #$C4#$BC#$FE' (HPFS, NTFS, FAT32)',
      #$C6#$F7#$B8#$CB#$C7#$CF#$C1#$F6' '#$BE#$CA#$C0#$BD': '#$B1#$E2#$C1#$B8
      + ' '#$C6#$C4#$C0#$CF' '#$C0#$AF#$C1#$F6' (HPFS, NTFS, FAT32)',
      #$8D#$A5' '#$E4#$AE#$E0#$AC#$A0#$E2#$A8#$E0#$AE#$A2#$A0#$E2#$EC': '#$E1
      + #$AE#$E5#$E0#$A0#$AD#$A8#$E2#$EC' '#$E4#$A0#$A9#$AB#$EB' (HPFS, NTFS, FAT32)',
      '(FAT32 '#$AC'NTFS '#$AC'HPFS) '#$C9#$CF#$E8#$CC#$E8#$E5#$E4#$C7' '#$AA
      + #$A8#$E1#$E4#$E5#$E4#$C7' '#$F5#$E4#$D9' '#$C1#$A8#$E2#$C8#$9D#$C7' :'#$C9
      + #$C6#$EA#$F4#$CA' '#$F2#$E8#$CF#$C8,
      'F'#$C7'r'#$C7' formatare: p'#$C7'streaz'#$C7' fi'#$AD'ierele existente (HPFS, NTFS, FAT32)',
      'N'#$C6'o formatar: manter os ficheiros existentes (HPFS, NTFS, FAT32)',
      'Formatera inte: beh'#$86'll befintliga filer (HPFS, NTFS, FAT32)',
      'Formater ikke: behold de eksisterende filer (HPFS, NTFS, FAT32)');
    Exit;
  End;
  If E = 'Format' Then
  Begin
    CjkText := CjkPick(Lg, R,
      #$83't'#$83'H'#$81'['#$83'}'#$83'b'#$83'g',
      #$B8#$F1#$CA#$BD#$BB#$AF,
      #$C6#$F7#$B8#$CB,
      #$94#$AE#$E0#$AC#$A0#$E2#$A8#$E0#$AE#$A2#$A0#$E2#$EC,
      #$C9#$C6#$EA#$F4#$CA,
      'Formateaz'#$C7,
      'Formatar',
      'Formatera',
      'Formater');
    Exit;
  End;
  If E = 'Base system and Presentation Manager' Then
  Begin
    CjkText := CjkPick(Lg, R,
      #$8A#$EE#$96'{'#$83'V'#$83'X'#$83'e'#$83#$80#$82#$C6' Presentation Manager',
      #$BB#$F9#$B1#$BE#$CF#$B5#$CD#$B3#$BA#$CD' Presentation Manager',
      #$B1#$E2#$BA#$BB' '#$BD#$C3#$BD#$BA#$C5#$DB#$B0#$FA' Presentation Manager',
      #$81#$A0#$A7#$AE#$A2#$A0#$EF' '#$E1#$A8#$E1#$E2#$A5#$AC#$A0' '#$A8' Presentation Manager',
      'Presentation Manager '#$E8' '#$F6#$D3#$A8#$D3#$99#$C7' '#$EF#$A8#$D8#$E6
      + #$E4#$C7,
      'Sistemul de baz'#$C7' '#$AD'i Presentation Manager',
      'Sistema base e Presentation Manager',
      'Bassystem och Presentation Manager',
      'Basissystem og Presentation Manager');
    Exit;
  End;
  If E = 'Desktop (Workplace Shell) and LaunchPad' Then
  Begin
    CjkText := CjkPick(Lg, R,
      #$83'f'#$83'X'#$83'N'#$83'g'#$83'b'#$83'v (Workplace Shell) '#$82#$C6' LaunchPad',
      #$D7#$C0#$C3#$E6' (Workplace Shell) '#$BA#$CD' LaunchPad',
      #$B9#$D9#$C5#$C1' '#$C8#$AD#$B8#$E9' (Workplace Shell) '#$B0#$FA' LaunchPad',
      #$90#$A0#$A1#$AE#$E7#$A8#$A9' '#$E1#$E2#$AE#$AB' (Workplace Shell) '#$A8
      + ' LaunchPad',
      'LaunchPad '#$E8' (Workplace Shell) '#$A9#$CA#$E3#$E5#$E4#$C7' '#$AE#$D7
      + #$D3,
      'Desktop (Workplace Shell) '#$AD'i LaunchPad',
      'Ambiente de trabalho (Workplace Shell) e LaunchPad',
      'Skrivbord (Workplace Shell) och LaunchPad',
      'Skrivebord (Workplace Shell) og LaunchPad');
    Exit;
  End;
  If E = 'Utilities (ATTRIB, XCOPY, EDLIN...)' Then
  Begin
    CjkText := CjkPick(Lg, R,
      #$83#$86#$81'['#$83'e'#$83'B'#$83#$8A#$83'e'#$83'B'#$81'[ (ATTRIB, XCOPY, EDLIN...)',
      #$CA#$B5#$D3#$C3#$B3#$CC#$D0#$F2' (ATTRIB, XCOPY, EDLIN...)',
      #$C0#$AF#$C6#$BF#$B8#$AE#$C6#$BC' (ATTRIB, XCOPY, EDLIN...)',
      #$93#$E2#$A8#$AB#$A8#$E2#$EB' (ATTRIB, XCOPY, EDLIN...)',
      '(...EDLIN '#$AC'XCOPY '#$AC'ATTRIB) '#$C9#$CF#$D9#$A8#$D3#$E5#$E4#$C7' '#$AA
      + #$C7#$E8#$CF#$99#$C7,
      'Utilitare (ATTRIB, XCOPY, EDLIN...)',
      'Utilit'#$A0'rios (ATTRIB, XCOPY, EDLIN...)',
      'Verktyg (ATTRIB, XCOPY, EDLIN...)',
      'Hj'#$91'lpeprogrammer (ATTRIB, XCOPY, EDLIN...)');
    Exit;
  End;
  If E = 'Library test programs (TEST*.EXE)' Then
  Begin
    CjkText := CjkPick(Lg, R,
      #$83#$89#$83'C'#$83'u'#$83#$89#$83#$8A#$81'['#$82#$CC#$83'e'#$83'X'#$83
      + 'g'#$81'E'#$83'v'#$83#$8D#$83'O'#$83#$89#$83#$80' (TEST*.EXE)',
      #$BF#$E2#$B2#$E2#$CA#$D4#$B3#$CC#$D0#$F2' (TEST*.EXE)',
      #$B6#$F3#$C0#$CC#$BA#$EA#$B7#$AF#$B8#$AE' '#$BD#$C3#$C7#$E8' '#$C7#$C1#$B7
      + #$CE#$B1#$D7#$B7#$A5' (TEST*.EXE)',
      #$92#$A5#$E1#$E2#$AE#$A2#$EB#$A5' '#$AF#$E0#$AE#$A3#$E0#$A0#$AC#$AC#$EB
      + ' '#$A1#$A8#$A1#$AB#$A8#$AE#$E2#$A5#$AA' (TEST*.EXE)',
      '(TEST*.EXE) '#$AA#$A8#$C8#$CA#$E3#$E5#$E4#$C7' '#$D1#$A8#$C8#$CA#$CE#$C7
      + ' '#$AD#$E5#$C7#$D1#$C8,
      'Programe de test ale bibliotecilor (TEST*.EXE)',
      'Programas de teste das bibliotecas (TEST*.EXE)',
      'Testprogram f'#$94'r biblioteken (TEST*.EXE)',
      'Testprogrammer til bibliotekerne (TEST*.EXE)');
    Exit;
  End;
  If E = 'Virtual disk in memory (4 MB)' Then
  Begin
    CjkText := CjkPick(Lg, R,
      #$83#$81#$83#$82#$83#$8A#$81'['#$8F#$E3#$82#$CC#$89#$BC#$91'z'#$83'f'#$83
      + 'B'#$83'X'#$83'N (4 MB)',
      #$C4#$DA#$B4#$E6#$D0#$E9#$C4#$E2#$B4#$C5#$C5#$CC' (4 MB)',
      #$B8#$DE#$B8#$F0#$B8#$AE' '#$B0#$A1#$BB#$F3' '#$B5#$F0#$BD#$BA#$C5#$A9' (4 MB)',
      #$82#$A8#$E0#$E2#$E3#$A0#$AB#$EC#$AD#$EB#$A9' '#$A4#$A8#$E1#$AA' '#$A2' '#$AF
      + #$A0#$AC#$EF#$E2#$A8' (4 '#$8C#$81')',
      '(4 MB) '#$C9#$D1#$E3#$C7#$D0#$E4#$C7' '#$F6#$E1' '#$F6#$D6#$C7#$D1#$CA
      + #$E1#$C7' '#$BE#$D1#$E2,
      'Disc virtual '#$8C'n memorie (4 MB)',
      'Disco virtual em mem'#$A2'ria (4 MB)',
      'Virtuell disk i minnet (4 MB)',
      'Virtuel disk i hukommelsen (4 MB)');
    Exit;
  End;
  If E = 'Games and leisure (Klondike, Chess, Astromancie, Onirologie...)' Then
  Begin
    CjkText := CjkPick(Lg, R,
      #$83'Q'#$81'['#$83#$80#$82#$C6#$83#$8C#$83'W'#$83#$83#$81'[ (Klondike, Chess, Astromancie...)',
      #$D3#$CE#$CF#$B7#$BA#$CD#$D0#$DD#$CF#$D0' (Klondike, Chess, Astromancie...)',
      #$B0#$D4#$C0#$D3#$B0#$FA' '#$BF#$A9#$B0#$A1' (Klondike, Chess, Astromancie...)',
      #$88#$A3#$E0#$EB' '#$A8' '#$A4#$AE#$E1#$E3#$A3' ('#$8A#$AB#$AE#$AD#$A4#$A0
      + #$A9#$AA', '#$98#$A0#$E5#$AC#$A0#$E2#$EB', '#$80#$E1#$E2#$E0#$AE#$AC#$A0
      + #$AD#$E2#$A8#$EF', '#$8E#$AD#$A8#$E0#$AE#$AB#$AE#$A3#$A8#$EF'...)',
      '(...'#$EF#$9E#$CD#$99#$C7' '#$D1#$EA#$D3#$E1#$CA' '#$AC#$EF#$EA#$CC#$E6
      + #$CA#$E4#$C7' '#$AC#$AD#$E6#$D1#$D7#$D4#$E4#$C7' '#$AC#$FC#$EA#$C7#$CF#$E6
      + #$E8#$E4#$E3') '#$C9#$EA#$E4#$D3#$CA#$E4#$C7#$E8' '#$A9#$A8#$EC#$E4#$99
      + #$C7,
      'Jocuri '#$AD'i timp liber (Klondike, '#$B8'ah, Astromancie, Onirologie...)',
      'Jogos e lazer (Klondike, Xadrez, Astromancie, Onirologie...)',
      'Spel och fritid (Klondike, Schack, Astromancie, Onirologie...)',
      'Spil og fritid (Klondike, Skak, Astromancie, Onirologie...)');
    Exit;
  End;
  If E = 'Multimedia (Digital Audio, MP3 Player, Notator, sound cards)' Then
  Begin
    CjkText := CjkPick(Lg, R,
      #$83'}'#$83#$8B#$83'`'#$83#$81#$83'f'#$83'B'#$83'A (Digital Audio, MP3, Notator, '#$83
      + 'T'#$83'E'#$83#$93#$83'h'#$81'E'#$83'J'#$81'['#$83'h)',
      #$B6#$E0#$C3#$BD#$CC#$E5' (Digital Audio, MP3, Notator, '#$C9#$F9#$BF#$A8
      + ')',
      #$B8#$D6#$C6#$BC#$B9#$CC#$B5#$F0#$BE#$EE' (Digital Audio, MP3, Notator, '#$BB
      + #$E7#$BF#$EE#$B5#$E5' '#$C4#$AB#$B5#$E5')',
      #$8C#$E3#$AB#$EC#$E2#$A8#$AC#$A5#$A4#$A8#$A0' ('#$96#$A8#$E4#$E0#$AE#$A2
      + #$AE#$A5' '#$A0#$E3#$A4#$A8#$AE', MP3-'#$AF#$AB#$A5#$A5#$E0', Notator, '#$A7
      + #$A2#$E3#$AA#$AE#$A2#$EB#$A5' '#$AA#$A0#$E0#$E2#$EB')',
      '('#$AA#$E8#$D5#$E4#$C7' '#$AA#$A8#$E2#$A8#$D7#$C8' '#$AC'Notator '#$AC
      + 'MP3 '#$FB#$F7#$D4#$E5' '#$AC#$F6#$E5#$E2#$D1#$E4#$C7' '#$AA#$E8#$D5#$E4
      + #$C7') '#$C9#$CF#$CF#$EC#$CA#$E5#$E4#$C7' '#$D7#$C6#$A8#$D3#$E8#$E4#$C7,
      'Multimedia (Audio digital, Player MP3, Notator, pl'#$C7'ci de sunet)',
      'Multim'#$82'dia (Digital Audio, leitor MP3, Notator, placas de som)',
      'Multimedia (Digital Audio, MP3-spelare, Notator, ljudkort)',
      'Multimedier (Digital Audio, MP3-afspiller, Notator, lydkort)');
    Exit;
  End;
  If E = 'TCP/IP networking (PRO/1000, PCnet ; Outlink, SMB network drives, PING)' Then
  Begin
    CjkText := CjkPick(Lg, R,
      'TCP/IP '#$83'l'#$83'b'#$83'g'#$83#$8F#$81'['#$83'N (PRO/1000, PCnet ; Outlink, SMB, PING)',
      'TCP/IP '#$CD#$F8#$C2#$E7' (PRO/1000, PCnet ; Outlink, SMB, PING)',
      'TCP/IP '#$B3#$D7#$C6#$AE#$BF#$F6#$C5#$A9' (PRO/1000, PCnet ; Outlink, SMB, PING)',
      #$91#$A5#$E2#$EC' TCP/IP (PRO/1000, PCnet; Outlink, '#$E1#$A5#$E2#$A5#$A2
      + #$EB#$A5' '#$A4#$A8#$E1#$AA#$A8' SMB, PING)',
      '(PING '#$AC'SMB '#$C9#$E3#$C8#$D4' '#$BE#$C7#$D1#$E2#$C3' '#$AA#$A8#$E3
      + #$D1#$CD#$E5' '#$AC'Outlink '#$AC'PCnet '#$AC'TCP/IP (PRO/1000 '#$C9#$E3
      + #$C8#$D4,
      'Re'#$EE'ea TCP/IP (PRO/1000, PCnet ; Outlink, unit'#$C7#$EE'i de re'#$EE
      + 'ea SMB, PING)',
      'Rede TCP/IP (PRO/1000, PCnet ; Outlink, unidades de rede SMB, PING)',
      'TCP/IP-n'#$84'tverk (PRO/1000, PCnet ; Outlink, SMB-n'#$84'tverksenheter, PING)',
      'TCP/IP-netv'#$91'rk (PRO/1000, PCnet ; Outlink, SMB-netv'#$91'rksdrev, PING)');
    Exit;
  End;
  If E = 'Install' Then
  Begin
    CjkText := CjkPick(Lg, R,
      #$83'C'#$83#$93#$83'X'#$83'g'#$81'['#$83#$8B,
      #$B0#$B2#$D7#$B0,
      #$BC#$B3#$C4#$A1,
      #$93#$E1#$E2#$A0#$AD#$AE#$A2#$A8#$E2#$EC,
      #$AA#$EA#$C8#$CB#$CA,
      'Instaleaz'#$C7,
      'Instalar',
      'Installera',
      'Installer');
    Exit;
  End;
  If E = 'Restart' Then
  Begin
    CjkText := CjkPick(Lg, R,
      #$8D#$C4#$8E'n'#$93#$AE,
      #$D6#$D8#$D0#$C2#$C6#$F4#$B6#$AF,
      #$B4#$D9#$BD#$C3' '#$BD#$C3#$C0#$DB,
      #$8F#$A5#$E0#$A5#$A7#$A0#$A3#$E0#$E3#$A7#$A8#$E2#$EC,
      #$FB#$EA#$F7#$D4#$CA#$E4#$C7' '#$C9#$CF#$A8#$D9#$C7,
      'Reporne'#$AD'te',
      'Reiniciar',
      'Starta om',
      'Genstart');
    Exit;
  End;
  If E = 'Welcome to OS/2-0' Then
  Begin
    CjkText := CjkPick(Lg, R,
      'OS/2-0 '#$82#$D6#$82#$E6#$82#$A4#$82#$B1#$82#$BB,
      #$BB#$B6#$D3#$AD#$CA#$B9#$D3#$C3' OS/2-0',
      'OS/2-0 '#$BF#$A1' '#$BF#$C0#$BD#$C5' '#$B0#$CD#$C0#$BB' '#$C8#$AF#$BF#$B5
      + #$C7#$D5#$B4#$CF#$B4#$D9,
      #$84#$AE#$A1#$E0#$AE' '#$AF#$AE#$A6#$A0#$AB#$AE#$A2#$A0#$E2#$EC' '#$A2' OS/2-0',
      'OS/2-0 '#$F6#$E1' '#$FC#$C8' '#$A8#$C8#$CD#$D1#$E5,
      'Bun venit '#$8C'n OS/2-0',
      'Bem-vindo ao OS/2-0',
      'V'#$84'lkommen till OS/2-0',
      'Velkommen til OS/2-0');
    Exit;
  End;
  If E = 'This program installs OS/2-0 on a hard disk of your computer. OS/2-0 will then start from the hard disk, without the CD-ROM.' Then
  Begin
    CjkText := CjkPick(Lg, R,
      #$82#$B1#$82#$CC#$83'v'#$83#$8D#$83'O'#$83#$89#$83#$80#$82#$CD' OS/2-0 '#$82
      + #$F0#$83'R'#$83#$93#$83's'#$83#$85#$81'['#$83'^'#$81'['#$82#$CC#$83'n'#$81
      + '['#$83'h'#$83'f'#$83'B'#$83'X'#$83'N'#$82#$C9#$83'C'#$83#$93#$83'X'#$83
      + 'g'#$81'['#$83#$8B#$82#$B5#$82#$DC#$82#$B7#$81'B'#$82#$BB#$82#$CC#$8C#$E3
      + ' OS/2-0 '#$82#$CD' CD-ROM '#$82#$C8#$82#$B5#$82#$C5#$83'n'#$81'['#$83'h'#$83
      + 'f'#$83'B'#$83'X'#$83'N'#$82#$A9#$82#$E7#$8B'N'#$93#$AE#$82#$B5#$82#$DC
      + #$82#$B7#$81'B',
      #$B1#$BE#$B3#$CC#$D0#$F2#$BD#$AB' OS/2-0 '#$B0#$B2#$D7#$B0#$B5#$BD#$BC#$C6
      + #$CB#$E3#$BB#$FA#$B5#$C4#$D3#$B2#$C5#$CC#$C9#$CF#$A1#$A3#$D6#$AE#$BA#$F3
      + ' OS/2-0 '#$BD#$AB#$B4#$D3#$D3#$B2#$C5#$CC#$C6#$F4#$B6#$AF#$A3#$AC#$B2#$BB
      + #$D4#$D9#$D0#$E8#$D2#$AA' CD-ROM'#$A1#$A3,
      #$C0#$CC' '#$C7#$C1#$B7#$CE#$B1#$D7#$B7#$A5#$C0#$BA' OS/2-0 '#$C0#$BB' '#$C4
      + #$C4#$C7#$BB#$C5#$CD#$C0#$C7' '#$C7#$CF#$B5#$E5' '#$B5#$F0#$BD#$BA#$C5#$A9
      + #$BF#$A1' '#$BC#$B3#$C4#$A1#$C7#$D5#$B4#$CF#$B4#$D9'. '#$B1#$D7' '#$C8#$C4
      + ' OS/2-0 '#$C0#$BA' CD-ROM '#$BE#$F8#$C0#$CC' '#$C7#$CF#$B5#$E5' '#$B5#$F0
      + #$BD#$BA#$C5#$A9#$BF#$A1#$BC#$AD' '#$BD#$C3#$B5#$BF#$B5#$CB#$B4#$CF#$B4
      + #$D9'.',
      #$9D#$E2#$A0' '#$AF#$E0#$AE#$A3#$E0#$A0#$AC#$AC#$A0' '#$E3#$E1#$E2#$A0#$AD
      + #$A0#$A2#$AB#$A8#$A2#$A0#$A5#$E2' OS/2-0 '#$AD#$A0' '#$A6#$A5#$E1#$E2#$AA
      + #$A8#$A9' '#$A4#$A8#$E1#$AA' '#$A2#$A0#$E8#$A5#$A3#$AE' '#$AA#$AE#$AC#$AF
      + #$EC#$EE#$E2#$A5#$E0#$A0'. '#$87#$A0#$E2#$A5#$AC' OS/2-0 '#$A1#$E3#$A4#$A5
      + #$E2' '#$A7#$A0#$AF#$E3#$E1#$AA#$A0#$E2#$EC#$E1#$EF' '#$E1' '#$A6#$A5#$E1
      + #$E2#$AA#$AE#$A3#$AE' '#$A4#$A8#$E1#$AA#$A0', '#$A1#$A5#$A7' '#$AA#$AE#$AC
      + #$AF#$A0#$AA#$E2'-'#$A4#$A8#$E1#$AA#$A0'.',
      '.'#$D7#$E8#$F7#$D6#$E5#$E4#$C7' '#$BE#$D1#$E2#$E4#$C7' '#$F2#$E8#$CF' '#$A9
      + #$E4#$D5#$E4#$C7' '#$BE#$D1#$E2#$E4#$C7' '#$F2#$E5' OS/2-0 '#$C3#$CF#$C8
      + #$EA' '#$FC#$E4#$D0' '#$CF#$EC#$C8#$E8' .'#$FC#$C8#$E8#$D3#$A8#$CD' '#$F6
      + #$E1' '#$A9#$E4#$D5' '#$BE#$D1#$E2' '#$F5#$E4#$D9' OS/2-0 '#$AA#$EA#$C8
      + #$CB#$CA#$C8' '#$AD#$E5#$A8#$E6#$D1#$C8#$E4#$C7' '#$C7#$D0#$E7' '#$EF#$E8
      + #$E2#$EA,
      'Acest program instaleaz'#$C7' OS/2-0 pe un disc dur al computerului. OS/2-0 va porni apoi de pe discul dur, f'#$C7
      + 'r'#$C7' CD-ROM.',
      'Este programa instala o OS/2-0 num disco r'#$A1'gido do seu computador. O OS/2-0 arrancar'#$A0
      + ' depois a partir do disco r'#$A1'gido, sem o CD-ROM.',
      'Detta program installerar OS/2-0 p'#$86' en h'#$86'rddisk i datorn. OS/2-0 startar sedan fr'#$86
      + 'n h'#$86'rddisken, utan cd-skivan.',
      'Dette program installerer OS/2-0 p'#$86' en harddisk i computeren. OS/2-0 starter derefter fra harddisken, uden cd-rom'#39
      + 'en.');
    Exit;
  End;
  If E = 'Easy Installation: OS/2-0 uses the first hard disk (existing HPFS partition or all the free space) and the default choices. Advanced Installation: you partition the disk and choose the formatting and the components.' Then
  Begin
    CjkText := CjkPick(Lg, R,
      #$8A#$C8#$88#$D5#$83'C'#$83#$93#$83'X'#$83'g'#$81'['#$83#$8B': '#$8D#$C5
      + #$8F#$89#$82#$CC#$83'n'#$81'['#$83'h'#$83'f'#$83'B'#$83'X'#$83'N ('#$8A
      + #$F9#$91#$B6#$82#$CC' HPFS '#$8B#$E6#$89#$E6#$82#$A9#$8B#$F3#$82#$AB#$97
      + #$CC#$88#$E6#$91'S'#$91#$CC') '#$82#$C6#$8F#$C8#$97#$AA#$8E#$9E#$82#$CC
      + #$91'I'#$91#$F0#$82#$F0#$8E'g'#$82#$A2#$82#$DC#$82#$B7#$81'B'#$8A'g'#$92
      + #$A3#$83'C'#$83#$93#$83'X'#$83'g'#$81'['#$83#$8B': '#$8B#$E6#$89#$E6#$95
      + #$AA#$82#$AF#$81'A'#$83't'#$83'H'#$81'['#$83'}'#$83'b'#$83'g'#$81'A'#$83
      + 'R'#$83#$93#$83'|'#$81'['#$83'l'#$83#$93#$83'g'#$82#$F0#$8E#$A9#$95#$AA
      + #$82#$C5#$91'I'#$82#$D1#$82#$DC#$82#$B7#$81'B',
      #$BC#$F2#$D2#$D7#$B0#$B2#$D7#$B0': '#$CA#$B9#$D3#$C3#$B5#$DA#$D2#$BB#$B8
      + #$F6#$D3#$B2#$C5#$CC' ('#$CF#$D6#$D3#$D0' HPFS '#$B7#$D6#$C7#$F8#$BB#$F2
      + #$C8#$AB#$B2#$BF#$BF#$C9#$D3#$C3#$BF#$D5#$BC#$E4') '#$BA#$CD#$C4#$AC#$C8
      + #$CF#$D1#$A1#$CF#$EE#$A1#$A3#$B8#$DF#$BC#$B6#$B0#$B2#$D7#$B0': '#$D3#$C9
      + #$C4#$FA#$B7#$D6#$C7#$F8#$B2#$A2#$D1#$A1#$D4#$F1#$B8#$F1#$CA#$BD#$BB#$AF
      + #$B7#$BD#$CA#$BD#$BA#$CD#$D7#$E9#$BC#$FE#$A1#$A3,
      #$B0#$A3#$C6#$ED' '#$BC#$B3#$C4#$A1': '#$C3#$B9' '#$B9#$F8#$C2#$B0' '#$C7
      + #$CF#$B5#$E5' '#$B5#$F0#$BD#$BA#$C5#$A9' ('#$B1#$E2#$C1#$B8' HPFS '#$C6
      + #$C4#$C6#$BC#$BC#$C7' '#$B6#$C7#$B4#$C2' '#$B8#$F0#$B5#$E7' '#$BA#$F3' '#$B0
      + #$F8#$B0#$A3') '#$BF#$CD' '#$B1#$E2#$BA#$BB' '#$BC#$B1#$C5#$C3#$C0#$BB' '#$BB
      + #$E7#$BF#$EB#$C7#$D5#$B4#$CF#$B4#$D9'. '#$B0#$ED#$B1#$DE' '#$BC#$B3#$C4
      + #$A1': '#$B5#$F0#$BD#$BA#$C5#$A9#$B8#$A6' '#$C1#$F7#$C1#$A2' '#$BA#$D0#$C7
      + #$D2#$C7#$CF#$B0#$ED' '#$C6#$F7#$B8#$CB#$B0#$FA' '#$B1#$B8#$BC#$BA' '#$BF
      + #$E4#$BC#$D2#$B8#$A6' '#$BC#$B1#$C5#$C3#$C7#$D5#$B4#$CF#$B4#$D9'.',
      #$8F#$E0#$AE#$E1#$E2#$A0#$EF' '#$E3#$E1#$E2#$A0#$AD#$AE#$A2#$AA#$A0': OS/2-0 '#$A8
      + #$E1#$AF#$AE#$AB#$EC#$A7#$E3#$A5#$E2' '#$AF#$A5#$E0#$A2#$EB#$A9' '#$A6#$A5
      + #$E1#$E2#$AA#$A8#$A9' '#$A4#$A8#$E1#$AA' ('#$A8#$AC#$A5#$EE#$E9#$A8#$A9
      + #$E1#$EF' '#$E0#$A0#$A7#$A4#$A5#$AB' HPFS '#$A8#$AB#$A8' '#$A2#$E1#$A5' '#$E1
      + #$A2#$AE#$A1#$AE#$A4#$AD#$AE#$A5' '#$AC#$A5#$E1#$E2#$AE') '#$A8' '#$E1#$E2
      + #$A0#$AD#$A4#$A0#$E0#$E2#$AD#$EB#$A5' '#$AF#$A0#$E0#$A0#$AC#$A5#$E2#$E0
      + #$EB'. '#$90#$A0#$E1#$E8#$A8#$E0#$A5#$AD#$AD#$A0#$EF' '#$E3#$E1#$E2#$A0
      + #$AD#$AE#$A2#$AA#$A0': '#$A2#$EB' '#$E1#$A0#$AC#$A8' '#$E0#$A0#$A7#$A1#$A8
      + #$A2#$A0#$A5#$E2#$A5' '#$A4#$A8#$E1#$AA' '#$A8' '#$A2#$EB#$A1#$A8#$E0#$A0
      + #$A5#$E2#$A5' '#$E4#$AE#$E0#$AC#$A0#$E2#$A8#$E0#$AE#$A2#$A0#$AD#$A8#$A5
      + ' '#$A8' '#$AA#$AE#$AC#$AF#$AE#$AD#$A5#$AD#$E2#$EB'.',
      '.'#$AA#$A8#$E6#$E8#$E3#$E5#$E4#$C7#$E8' '#$C9#$C6#$EA#$F4#$CA#$E4#$C7' '#$D1
      + #$A8#$EA#$CA#$CE#$C7#$E8' '#$BE#$D1#$E2#$E4#$C7' '#$EF#$EA#$D3#$E2#$CA#$C8
      + ' '#$EF#$E8#$E2#$CA' :'#$EF#$CF#$E2#$CA#$E5#$E4#$C7' '#$AA#$EA#$C8#$CB#$CA
      + #$E4#$C7' .'#$C9#$EA#$D6#$C7#$D1#$CA#$E1#$9D#$C7' '#$AA#$C7#$D1#$A8#$EA
      + #$CE#$E4#$C7#$E8' ('#$C9#$D1#$CD#$E4#$C7' '#$C9#$CD#$A8#$D3#$E5#$E4#$C7
      + ' '#$FB#$E3' '#$E8#$C3' '#$CF#$E8#$CC#$E8#$E5' HPFS '#$EF#$D3#$E2') '#$FB
      + #$E8#$99#$C7' '#$A9#$E4#$D5#$E4#$C7' '#$BE#$D1#$E2#$E4#$C7' OS/2-0 '#$EF
      + #$CF#$CE#$CA#$D3#$EA' :'#$FB#$F4#$D3#$E4#$C7' '#$AA#$EA#$C8#$CB#$CA#$E4
      + #$C7,
      'Instalare u'#$AD'oar'#$C7': OS/2-0 folose'#$AD'te primul disc dur (parti'#$EE
      + 'ia HPFS existent'#$C7' sau tot spa'#$EE'iul liber) '#$AD'i op'#$EE'iunile implicite. Instalare avansat'#$C7
      + ': parti'#$EE'iona'#$EE'i discul '#$AD'i alege'#$EE'i formatarea '#$AD'i componentele.',
      'Instala'#$87#$C6'o f'#$A0'cil: o OS/2-0 usa o primeiro disco r'#$A1'gido (parti'#$87
      + #$C6'o HPFS existente ou todo o espa'#$87'o livre) e as op'#$87#$E4'es predefinidas. Instala'#$87
      + #$C6'o avan'#$87'ada: particiona o disco e escolhe a formata'#$87#$C6'o e os componentes.',
      'Enkel installation: OS/2-0 anv'#$84'nder den f'#$94'rsta h'#$86'rddisken (befintlig HPFS-partition eller allt ledigt utrymme) och standardvalen. Avancerad installation: du partitionerar disken och v'#$84
      + 'ljer formatering och komponenter.',
      'Nem installation: OS/2-0 bruger den f'#$9B'rste harddisk (eksisterende HPFS-partition eller al ledig plads) og standardvalgene. Avanceret installation: du partitionerer disken og v'#$91
      + 'lger formatering og komponenter.');
    Exit;
  End;
  If E = 'No IDE or SATA hard disk was found.' Then
  Begin
    CjkText := CjkPick(Lg, R,
      'IDE '#$82#$DC#$82#$BD#$82#$CD' SATA '#$82#$CC#$83'n'#$81'['#$83'h'#$83
      + 'f'#$83'B'#$83'X'#$83'N'#$82#$AA#$8C#$A9#$82#$C2#$82#$A9#$82#$E8#$82#$DC
      + #$82#$B9#$82#$F1#$81'B',
      #$CE#$B4#$D5#$D2#$B5#$BD' IDE '#$BB#$F2' SATA '#$D3#$B2#$C5#$CC#$A1#$A3,
      'IDE '#$B6#$C7#$B4#$C2' SATA '#$C7#$CF#$B5#$E5' '#$B5#$F0#$BD#$BA#$C5#$A9
      + #$B8#$A6' '#$C3#$A3#$C0#$BB' '#$BC#$F6' '#$BE#$F8#$BD#$C0#$B4#$CF#$B4#$D9
      + '.',
      #$86#$A5#$E1#$E2#$AA#$A8#$A9' '#$A4#$A8#$E1#$AA' IDE '#$A8#$AB#$A8' SATA '#$AD
      + #$A5' '#$AD#$A0#$A9#$A4#$A5#$AD'.',
      '.SATA '#$E8#$C3' IDE '#$A9#$E4#$D5' '#$BE#$D1#$E2' '#$F5#$E4#$D9' '#$D1
      + #$E8#$CB#$EC#$E4#$C7' '#$EF#$CA#$EA' '#$EF#$E4,
      'Nu a fost g'#$C7'sit niciun disc dur IDE sau SATA.',
      'N'#$C6'o foi encontrado nenhum disco r'#$A1'gido IDE ou SATA.',
      'Ingen IDE- eller SATA-h'#$86'rddisk hittades.',
      'Der blev ikke fundet nogen IDE- eller SATA-harddisk.');
    Exit;
  End;
  If E = 'If the following hardware and country choices are correct, select OK. To change a choice, select the icon next to it.' Then
  Begin
    CjkText := CjkPick(Lg, R,
      #$88#$C8#$89#$BA#$82#$CC#$83'n'#$81'['#$83'h'#$83'E'#$83'F'#$83'A'#$82#$C6
      + #$8D#$91#$82#$CC#$91'I'#$91#$F0#$82#$AA#$90#$B3#$82#$B5#$82#$AF#$82#$EA
      + #$82#$CE' OK '#$82#$F0#$91'I'#$91#$F0#$82#$B5#$82#$C4#$82#$AD#$82#$BE#$82
      + #$B3#$82#$A2#$81'B'#$95#$CF#$8D'X'#$82#$B7#$82#$E9#$82#$C9#$82#$CD#$81'A'#$82
      + #$BB#$82#$CC#$89#$A1#$82#$CC#$83'A'#$83'C'#$83'R'#$83#$93#$82#$F0#$91'I'#$91
      + #$F0#$82#$B5#$82#$DC#$82#$B7#$81'B',
      #$C8#$E7#$B9#$FB#$D2#$D4#$CF#$C2#$D3#$B2#$BC#$FE#$BA#$CD#$B9#$FA#$BC#$D2
      + #$D1#$A1#$CF#$EE#$D5#$FD#$C8#$B7#$A3#$AC#$C7#$EB#$D1#$A1#$D4#$F1' OK'#$A1
      + #$A3#$D2#$AA#$B8#$FC#$B8#$C4#$D1#$A1#$CF#$EE#$A3#$AC#$C7#$EB#$D1#$A1#$D4
      + #$F1#$C5#$D4#$B1#$DF#$B5#$C4#$CD#$BC#$B1#$EA#$A1#$A3,
      #$BE#$C6#$B7#$A1#$C0#$C7' '#$C7#$CF#$B5#$E5#$BF#$FE#$BE#$EE#$BF#$CD' '#$B1
      + #$B9#$B0#$A1' '#$BC#$B1#$C5#$C3#$C0#$CC' '#$B8#$C2#$C0#$B8#$B8#$E9' OK '#$B8
      + #$A6' '#$BC#$B1#$C5#$C3#$C7#$CF#$BD#$CA#$BD#$C3#$BF#$C0'. '#$B9#$D9#$B2
      + #$D9#$B7#$C1#$B8#$E9' '#$BF#$B7#$C0#$C7' '#$BE#$C6#$C0#$CC#$C4#$DC#$C0#$BB
      + ' '#$BC#$B1#$C5#$C3#$C7#$CF#$BD#$CA#$BD#$C3#$BF#$C0'.',
      #$85#$E1#$AB#$A8' '#$E3#$AA#$A0#$A7#$A0#$AD#$AD#$EB#$A5' '#$AD#$A8#$A6#$A5
      + ' '#$AE#$A1#$AE#$E0#$E3#$A4#$AE#$A2#$A0#$AD#$A8#$A5' '#$A8' '#$E1#$E2#$E0
      + #$A0#$AD#$A0' '#$A2#$A5#$E0#$AD#$EB', '#$A2#$EB#$A1#$A5#$E0#$A8#$E2#$A5
      + ' OK. '#$97#$E2#$AE#$A1#$EB' '#$A8#$A7#$AC#$A5#$AD#$A8#$E2#$EC' '#$AF#$A0
      + #$E0#$A0#$AC#$A5#$E2#$E0', '#$A2#$EB#$A1#$A5#$E0#$A8#$E2#$A5' '#$A7#$AD
      + #$A0#$E7#$AE#$AA' '#$E0#$EF#$A4#$AE#$AC' '#$E1' '#$AD#$A8#$AC'.',
      '.'#$F3#$E4' '#$D1#$E8#$A8#$CC#$E5#$E4#$C7' '#$D2#$E5#$D1#$E4#$C7' '#$D1
      + #$CA#$CE#$C7' '#$AC#$D1#$A8#$EA#$CE' '#$D1#$EA#$EA#$F7#$CA#$E4' .OK '#$D1
      + #$CA#$CE#$A8#$E1' '#$AC#$C9#$CD#$EA#$CD#$D5' '#$C9#$EA#$E4#$A8#$CA#$E4#$C7
      + ' '#$CF#$E4#$C8#$E4#$C7#$E8' '#$C9#$D2#$F4#$CC#$99#$C7' '#$AA#$C7#$D1#$A8
      + #$EA#$CE' '#$AA#$E6#$A8#$E3' '#$C7#$D0#$C7,
      'Dac'#$C7' op'#$EE'iunile de hardware '#$AD'i '#$EE'ar'#$C7' de mai jos sunt corecte, selecta'#$EE
      + 'i OK. Pentru a modifica o op'#$EE'iune, selecta'#$EE'i pictograma de l'#$83
      + 'ng'#$C7' ea.',
      'Se as seguintes op'#$87#$E4'es de hardware e de pa'#$A1's estiverem corretas, selecione OK. Para alterar uma op'#$87
      + #$C6'o, selecione o '#$A1'cone ao lado.',
      'Om f'#$94'ljande val av maskinvara och land '#$84'r riktiga v'#$84'ljer du OK. '#$8E
      + 'ndra ett val genom att v'#$84'lja ikonen bredvid det.',
      'Hvis de f'#$9B'lgende valg af hardware og land er korrekte, skal du v'#$91
      + 'lge OK. V'#$91'lg ikonet ved siden af et valg for at '#$91'ndre det.');
    Exit;
  End;
  If E = 'Locale' Then
  Begin
    CjkText := CjkPick(Lg, R,
      #$92'n'#$88#$E6,
      #$C7#$F8#$D3#$F2,
      #$C1#$F6#$BF#$AA,
      #$90#$A5#$A3#$A8#$AE#$AD#$A0#$AB#$EC#$AD#$EB#$A5' '#$AF#$A0#$E0#$A0#$AC
      + #$A5#$E2#$E0#$EB,
      #$C9#$EA#$E4#$CD#$E5#$E4#$C7' '#$AA#$C7#$CF#$C7#$CF#$D9#$9D#$C7,
      'Localizare',
      'Regi'#$C6'o',
      'Nationella inst'#$84'llningar',
      'Landestandard');
    Exit;
  End;
  If E = 'System' Then
  Begin
    CjkText := CjkPick(Lg, R,
      #$83'V'#$83'X'#$83'e'#$83#$80,
      #$CF#$B5#$CD#$B3,
      #$BD#$C3#$BD#$BA#$C5#$DB,
      #$91#$A8#$E1#$E2#$A5#$AC#$A0,
      #$EF#$A8#$D8#$E6#$E4#$C7,
      'Sistem',
      'Sistema',
      'System',
      'System');
    Exit;
  End;
  If E = 'Currently Installed Peripherals' Then
  Begin
    CjkText := CjkPick(Lg, R,
      #$8C#$BB#$8D#$DD#$82#$CC#$8E#$FC#$95#$D3#$91#$95#$92'u',
      #$B5#$B1#$C7#$B0#$B0#$B2#$D7#$B0#$B5#$C4#$CD#$E2#$CE#$A7#$C9#$E8#$B1#$B8,
      #$C7#$F6#$C0#$E7' '#$BC#$B3#$C4#$A1#$B5#$C8' '#$C1#$D6#$BA#$AF' '#$C0#$E5
      + #$C4#$A1,
      #$93#$E1#$E2#$A0#$AD#$AE#$A2#$AB#$A5#$AD#$AD#$EB#$A5' '#$AF#$A5#$E0#$A8
      + #$E4#$A5#$E0#$A8#$A9#$AD#$EB#$A5' '#$E3#$E1#$E2#$E0#$AE#$A9#$E1#$E2#$A2
      + #$A0,
      #$A8#$EA#$E4#$A8#$CD' '#$C9#$CA#$C8#$CB#$E5#$E4#$C7' '#$C9#$EA#$E1#$D1#$D7
      + #$E4#$C7' '#$C9#$D2#$F4#$CC#$99#$C7,
      'Periferice instalate '#$8C'n prezent',
      'Perif'#$82'ricos instalados',
      'Installerade enheter',
      'Installerede enheder');
    Exit;
  End;
  If E = 'Select the partition where OS/2-0 is to be installed. To create an HPFS partition, select a free space, enter its size in MB and select Create.' Then
  Begin
    CjkText := CjkPick(Lg, R,
      'OS/2-0 '#$82#$F0#$83'C'#$83#$93#$83'X'#$83'g'#$81'['#$83#$8B#$82#$B7#$82
      + #$E9#$8B#$E6#$89#$E6#$82#$F0#$91'I'#$91#$F0#$82#$B5#$82#$C4#$82#$AD#$82
      + #$BE#$82#$B3#$82#$A2#$81'BHPFS '#$8B#$E6#$89#$E6#$82#$F0#$8D#$EC#$82#$E9
      + #$82#$C9#$82#$CD#$81'A'#$8B#$F3#$82#$AB#$97#$CC#$88#$E6#$82#$F0#$91'I'#$82
      + #$D1#$81'A'#$83'T'#$83'C'#$83'Y (MB) '#$82#$F0#$93#$FC#$97#$CD#$82#$B5#$82
      + #$C4#$81'u'#$8D#$EC#$90#$AC#$81'v'#$82#$F0#$91'I'#$91#$F0#$82#$B5#$82#$DC
      + #$82#$B7#$81'B',
      #$C7#$EB#$D1#$A1#$D4#$F1#$D2#$AA#$B0#$B2#$D7#$B0' OS/2-0 '#$B5#$C4#$B7#$D6
      + #$C7#$F8#$A1#$A3#$D2#$AA#$B4#$B4#$BD#$A8' HPFS '#$B7#$D6#$C7#$F8#$A3#$AC
      + #$C7#$EB#$D1#$A1#$D4#$F1#$BF#$C9#$D3#$C3#$BF#$D5#$BC#$E4#$A3#$AC#$CA#$E4
      + #$C8#$EB#$B4#$F3#$D0#$A1' (MB) '#$B2#$A2#$D1#$A1#$D4#$F1#$A1#$B0#$B4#$B4
      + #$BD#$A8#$A1#$B1#$A1#$A3,
      'OS/2-0 '#$C0#$BB' '#$BC#$B3#$C4#$A1#$C7#$D2' '#$C6#$C4#$C6#$BC#$BC#$C7
      + #$C0#$BB' '#$BC#$B1#$C5#$C3#$C7#$CF#$BD#$CA#$BD#$C3#$BF#$C0'. HPFS '#$C6
      + #$C4#$C6#$BC#$BC#$C7#$C0#$BB' '#$B8#$B8#$B5#$E9#$B7#$C1#$B8#$E9' '#$BA#$F3
      + ' '#$B0#$F8#$B0#$A3#$C0#$BB' '#$B0#$ED#$B8#$A3#$B0#$ED' '#$C5#$A9#$B1#$E2
      + ' (MB) '#$B8#$A6' '#$C0#$D4#$B7#$C2#$C7#$D1' '#$B5#$DA' '#$B8#$B8#$B5#$E9
      + #$B1#$E2#$B8#$A6' '#$BC#$B1#$C5#$C3#$C7#$CF#$BD#$CA#$BD#$C3#$BF#$C0'.',
      #$82#$EB#$A1#$A5#$E0#$A8#$E2#$A5' '#$E0#$A0#$A7#$A4#$A5#$AB' '#$A4#$AB#$EF
      + ' '#$E3#$E1#$E2#$A0#$AD#$AE#$A2#$AA#$A8' OS/2-0. '#$97#$E2#$AE#$A1#$EB' '#$E1
      + #$AE#$A7#$A4#$A0#$E2#$EC' '#$E0#$A0#$A7#$A4#$A5#$AB' HPFS, '#$A2#$EB#$A1
      + #$A5#$E0#$A8#$E2#$A5' '#$E1#$A2#$AE#$A1#$AE#$A4#$AD#$AE#$A5' '#$AC#$A5#$E1
      + #$E2#$AE', '#$A2#$A2#$A5#$A4#$A8#$E2#$A5' '#$A5#$A3#$AE' '#$E0#$A0#$A7#$AC
      + #$A5#$E0' '#$A2' '#$8C#$81' '#$A8' '#$A2#$EB#$A1#$A5#$E0#$A8#$E2#$A5' '#$91
      + #$AE#$A7#$A4#$A0#$E2#$EC'.',
      '.'#$C1#$A8#$D4#$E6#$C7' '#$D1#$CA#$CE#$C7' '#$EF#$CB' '#$AA#$EA#$A8#$C8
      + #$A8#$F7#$EA#$E5#$E4#$A8#$C8' '#$A8#$F4#$E5#$CC#$CD' '#$FB#$CE#$CF#$C3#$E8
      + ' '#$C9#$D1#$CD' '#$C9#$CD#$A8#$D3#$E5' '#$D1#$CA#$CE#$C7' '#$AC'HPFS '#$EF
      + #$D3#$E2' '#$C1#$A8#$D4#$E6#$9D' .OS/2-0 '#$F3#$EA#$E4#$D9' '#$AA#$C8#$CB
      + #$EA#$D3' '#$FD#$D0#$E4#$C7' '#$EF#$D3#$E2#$E4#$C7' '#$D1#$CA#$CE#$C7,
      'Selecta'#$EE'i parti'#$EE'ia '#$8C'n care va fi instalat OS/2-0. Pentru a crea o parti'#$EE
      + 'ie HPFS, selecta'#$EE'i un spa'#$EE'iu liber, introduce'#$EE'i dimensiunea '#$8C
      + 'n MB '#$AD'i selecta'#$EE'i Creeaz'#$C7'.',
      'Selecione a parti'#$87#$C6'o onde o OS/2-0 ser'#$A0' instalado. Para criar uma parti'#$87
      + #$C6'o HPFS, selecione um espa'#$87'o livre, indique o tamanho em MB e selecione Criar.',
      'V'#$84'lj den partition d'#$84'r OS/2-0 ska installeras. Skapa en HPFS-partition genom att v'#$84
      + 'lja ett ledigt utrymme, ange storleken i MB och v'#$84'lja Skapa.',
      'V'#$91'lg den partition, hvor OS/2-0 skal installeres. Opret en HPFS-partition ved at v'#$91
      + 'lge ledig plads, angive st'#$9B'rrelsen i MB og v'#$91'lge Opret.');
    Exit;
  End;
  If E = 'No IDE or SATA hard disk.' Then
  Begin
    CjkText := CjkPick(Lg, R,
      'IDE/SATA '#$83'n'#$81'['#$83'h'#$83'f'#$83'B'#$83'X'#$83'N'#$82#$C8#$82
      + #$B5#$81'B',
      #$C3#$BB#$D3#$D0' IDE '#$BB#$F2' SATA '#$D3#$B2#$C5#$CC#$A1#$A3,
      'IDE/SATA '#$C7#$CF#$B5#$E5' '#$B5#$F0#$BD#$BA#$C5#$A9' '#$BE#$F8#$C0#$BD
      + '.',
      #$8D#$A5#$E2' '#$A6#$A5#$E1#$E2#$AA#$AE#$A3#$AE' '#$A4#$A8#$E1#$AA#$A0' IDE '#$A8
      + #$AB#$A8' SATA.',
      '.SATA '#$E8#$C3' IDE '#$A9#$E4#$D5' '#$BE#$D1#$E2' '#$CF#$CC#$E8#$EA' '#$9D,
      'Niciun disc dur IDE sau SATA.',
      'Nenhum disco r'#$A1'gido IDE ou SATA.',
      'Ingen IDE- eller SATA-h'#$86'rddisk.',
      'Ingen IDE- eller SATA-harddisk.');
    Exit;
  End;
  If E = 'Disk ' Then
  Begin
    CjkText := CjkPick(Lg, R,
      #$83'f'#$83'B'#$83'X'#$83'N ',
      #$B4#$C5#$C5#$CC' ',
      #$B5#$F0#$BD#$BA#$C5#$A9' ',
      #$84#$A8#$E1#$AA' ',
      ' '#$BE#$D1#$E2#$E4#$C7,
      'Discul ',
      'Disco ',
      'Disk ',
      'Disk ');
    Exit;
  End;
  If E = 'Partition / type / drive / size' Then
  Begin
    CjkText := CjkPick(Lg, R,
      #$8B#$E6#$89#$E6' / '#$8E#$ED#$97#$DE' / '#$83'h'#$83#$89#$83'C'#$83'u / '#$83
      + 'T'#$83'C'#$83'Y',
      #$B7#$D6#$C7#$F8' / '#$C0#$E0#$D0#$CD' / '#$C7#$FD#$B6#$AF#$C6#$F7' / '#$B4
      + #$F3#$D0#$A1,
      #$C6#$C4#$C6#$BC#$BC#$C7' / '#$C1#$BE#$B7#$F9' / '#$B5#$E5#$B6#$F3#$C0#$CC
      + #$BA#$EA' / '#$C5#$A9#$B1#$E2,
      #$90#$A0#$A7#$A4#$A5#$AB' / '#$E2#$A8#$AF' / '#$A4#$A8#$E1#$AA' / '#$E0
      + #$A0#$A7#$AC#$A5#$E0,
      #$EF#$CC#$CD#$E4#$C7' / '#$FC#$D1#$CD#$E5#$E4#$C7' / '#$DF#$E8#$E6#$E4#$C7
      + ' / '#$EF#$D3#$E2#$E4#$C7,
      'Parti'#$EE'ie / tip / unitate / dimensiune',
      'Parti'#$87#$C6'o / tipo / unidade / tamanho',
      'Partition / typ / enhet / storlek',
      'Partition / type / drev / st'#$9B'rrelse');
    Exit;
  End;
  If E = 'Size (MB):' Then
  Begin
    CjkText := CjkPick(Lg, R,
      #$83'T'#$83'C'#$83'Y (MB):',
      #$B4#$F3#$D0#$A1' (MB):',
      #$C5#$A9#$B1#$E2' (MB):',
      #$90#$A0#$A7#$AC#$A5#$E0' ('#$8C#$81'):',
      ':(MB) '#$EF#$CC#$CD#$E4#$C7,
      'M'#$C7'rime (MB):',
      'Tamanho (MB):',
      'Storlek (MB):',
      'St'#$9B'rrelse (MB):');
    Exit;
  End;
  If E = 'Selected partition: ' Then
  Begin
    CjkText := CjkPick(Lg, R,
      #$91'I'#$91#$F0#$82#$B3#$82#$EA#$82#$BD#$8B#$E6#$89#$E6': ',
      #$CB#$F9#$D1#$A1#$B7#$D6#$C7#$F8': ',
      #$BC#$B1#$C5#$C3#$C7#$D1' '#$C6#$C4#$C6#$BC#$BC#$C7': ',
      #$82#$EB#$A1#$E0#$A0#$AD#$AD#$EB#$A9' '#$E0#$A0#$A7#$A4#$A5#$AB': ',
      ' :'#$CF#$CF#$CD#$E5#$E4#$C7' '#$EF#$D3#$E2#$E4#$C7,
      'Parti'#$EE'ia selectat'#$C7': ',
      'Parti'#$87#$C6'o selecionada: ',
      'Vald partition: ',
      'Valgt partition: ');
    Exit;
  End;
  If E = 'disk ' Then
  Begin
    CjkText := CjkPick(Lg, R,
      #$83'f'#$83'B'#$83'X'#$83'N ',
      #$B4#$C5#$C5#$CC' ',
      #$B5#$F0#$BD#$BA#$C5#$A9' ',
      #$A4#$A8#$E1#$AA' ',
      ' '#$BE#$D1#$E2#$E4#$C7,
      'discul ',
      'disco ',
      'disk ',
      'disk ');
    Exit;
  End;
  If E = 'File system:' Then
  Begin
    CjkText := CjkPick(Lg, R,
      #$83't'#$83'@'#$83'C'#$83#$8B#$81'E'#$83'V'#$83'X'#$83'e'#$83#$80':',
      #$CE#$C4#$BC#$FE#$CF#$B5#$CD#$B3':',
      #$C6#$C4#$C0#$CF' '#$BD#$C3#$BD#$BA#$C5#$DB':',
      #$94#$A0#$A9#$AB#$AE#$A2#$A0#$EF' '#$E1#$A8#$E1#$E2#$A5#$AC#$A0':',
      ':'#$AA#$A8#$E1#$E4#$E5#$E4#$C7' '#$EF#$A8#$D8#$E6,
      'Sistem fi'#$AD'iere:',
      'Sistema de ficheiros:',
      'Filsystem:',
      'Filsystem:');
    Exit;
  End;
  If E = 'Volume label:' Then
  Begin
    CjkText := CjkPick(Lg, R,
      #$83'{'#$83#$8A#$83#$85#$81'['#$83#$80#$81'E'#$83#$89#$83'x'#$83#$8B':',
      #$BE#$ED#$B1#$EA':',
      #$BA#$BC#$B7#$FD' '#$B7#$B9#$C0#$CC#$BA#$ED':',
      #$8C#$A5#$E2#$AA#$A0' '#$E2#$AE#$AC#$A0':',
      ':'#$F2#$EA#$D2#$CE#$CA#$E4#$C7' '#$C9#$CF#$CD#$E8' '#$C9#$EA#$E5#$D3#$CA,
      'Etichet'#$C7' volum:',
      'Nome do volume:',
      'Volymetikett:',
      'Diskenhedsnavn:');
    Exit;
  End;
  If E = 'Warning: formatting erases all the data on the partition.' Then
  Begin
    CjkText := CjkPick(Lg, R,
      #$8C'x'#$8D#$90': '#$83't'#$83'H'#$81'['#$83'}'#$83'b'#$83'g'#$82#$B7#$82
      + #$E9#$82#$C6#$8B#$E6#$89#$E6#$82#$CC#$83'f'#$81'['#$83'^'#$82#$CD#$82#$B7
      + #$82#$D7#$82#$C4#$8F#$C1#$8B#$8E#$82#$B3#$82#$EA#$82#$DC#$82#$B7#$81'B',
      #$BE#$AF#$B8#$E6': '#$B8#$F1#$CA#$BD#$BB#$AF#$BD#$AB#$C7#$E5#$B3#$FD#$B7
      + #$D6#$C7#$F8#$C9#$CF#$B5#$C4#$CB#$F9#$D3#$D0#$CA#$FD#$BE#$DD#$A1#$A3,
      #$B0#$E6#$B0#$ED': '#$C6#$F7#$B8#$CB#$C7#$CF#$B8#$E9' '#$C6#$C4#$C6#$BC
      + #$BC#$C7#$C0#$C7' '#$B8#$F0#$B5#$E7' '#$B5#$A5#$C0#$CC#$C5#$CD#$B0#$A1' '#$C1
      + #$F6#$BF#$F6#$C1#$FD#$B4#$CF#$B4#$D9'.',
      #$82#$AD#$A8#$AC#$A0#$AD#$A8#$A5': '#$E4#$AE#$E0#$AC#$A0#$E2#$A8#$E0#$AE
      + #$A2#$A0#$AD#$A8#$A5' '#$E1#$E2#$A8#$E0#$A0#$A5#$E2' '#$A2#$E1#$A5' '#$A4
      + #$A0#$AD#$AD#$EB#$A5' '#$E0#$A0#$A7#$A4#$A5#$AB#$A0'.',
      '.'#$EF#$D3#$E2#$E4#$C7' '#$F5#$E4#$D9' '#$C9#$CF#$E8#$CC#$E8#$E5#$E4#$C7
      + ' '#$AA#$A8#$E6#$A8#$EA#$C8#$E4#$C7' '#$FB#$E3' '#$E8#$CD#$E5#$CA' '#$C9
      + #$C6#$EA#$F4#$CA#$E4#$C7' :'#$D1#$EA#$D0#$CD#$CA,
      'Aten'#$EE'ie: formatarea '#$AD'terge toate datele de pe parti'#$EE'ie.',
      'Aten'#$87#$C6'o: a formata'#$87#$C6'o apaga todos os dados da parti'#$87
      + #$C6'o.',
      'Varning! Formateringen raderar alla data p'#$86' partitionen.',
      'Advarsel: formateringen sletter alle data p'#$86' partitionen.');
    Exit;
  End;
  If E = 'Select the OS/2-0 components to install on drive ' Then
  Begin
    CjkText := CjkPick(Lg, R,
      #$83'C'#$83#$93#$83'X'#$83'g'#$81'['#$83#$8B#$82#$B7#$82#$E9' OS/2-0 '#$83
      + 'R'#$83#$93#$83'|'#$81'['#$83'l'#$83#$93#$83'g'#$82#$F0#$91'I'#$91#$F0' - '#$83
      + 'h'#$83#$89#$83'C'#$83'u ',
      #$D1#$A1#$D4#$F1#$D2#$AA#$B0#$B2#$D7#$B0#$B5#$C4' OS/2-0 '#$D7#$E9#$BC#$FE
      + ' - '#$C7#$FD#$B6#$AF#$C6#$F7' ',
      #$BC#$B3#$C4#$A1#$C7#$D2' OS/2-0 '#$B1#$B8#$BC#$BA' '#$BF#$E4#$BC#$D2' '#$BC
      + #$B1#$C5#$C3' - '#$B5#$E5#$B6#$F3#$C0#$CC#$BA#$EA' ',
      #$82#$EB#$A1#$A5#$E0#$A8#$E2#$A5' '#$AA#$AE#$AC#$AF#$AE#$AD#$A5#$AD#$E2
      + #$EB' OS/2-0 '#$A4#$AB#$EF' '#$E3#$E1#$E2#$A0#$AD#$AE#$A2#$AA#$A8' '#$AD
      + #$A0' '#$A4#$A8#$E1#$AA' ',
      ' '#$FC#$D1#$CD#$E5#$E4#$C7' '#$F5#$E4#$D9' '#$A8#$F4#$CA#$EA#$C8#$CB#$CA
      + ' '#$CF#$C7#$D1#$E5#$E4#$C7' OS/2-0 '#$AA#$A8#$E6#$E8#$E3#$E5' '#$D1#$CA
      + #$CE#$C7,
      'Selecta'#$EE'i componentele OS/2-0 de instalat pe unitatea ',
      'Selecione os componentes do OS/2-0 a instalar na unidade ',
      'V'#$84'lj de OS/2-0-komponenter som ska installeras p'#$86' enhet ',
      'V'#$91'lg de OS/2-0-komponenter, der skal installeres p'#$86' drev ');
    Exit;
  End;
  If E = 'Space needed: ' Then
  Begin
    CjkText := CjkPick(Lg, R,
      #$95'K'#$97'v'#$82#$C8#$97'e'#$97#$CA': ',
      #$CB#$F9#$D0#$E8#$BF#$D5#$BC#$E4': ',
      #$C7#$CA#$BF#$E4#$C7#$D1' '#$B0#$F8#$B0#$A3': ',
      #$92#$E0#$A5#$A1#$E3#$A5#$E2#$E1#$EF' '#$AC#$A5#$E1#$E2#$A0': ',
      ' :'#$C9#$C8#$E8#$E4#$D7#$E5#$E4#$C7' '#$C9#$CD#$A8#$D3#$E5#$E4#$C7,
      'Spa'#$EE'iu necesar: ',
      'Espa'#$87'o necess'#$A0'rio: ',
      'Utrymme som beh'#$94'vs: ',
      'N'#$9B'dvendig plads: ');
    Exit;
  End;
  If E = 'Space available: ' Then
  Begin
    CjkText := CjkPick(Lg, R,
      #$8B#$F3#$82#$AB#$97'e'#$97#$CA': ',
      #$BF#$C9#$D3#$C3#$BF#$D5#$BC#$E4': ',
      #$BB#$E7#$BF#$EB' '#$B0#$A1#$B4#$C9#$C7#$D1' '#$B0#$F8#$B0#$A3': ',
      #$91#$A2#$AE#$A1#$AE#$A4#$AD#$AE' '#$AC#$A5#$E1#$E2#$A0': ',
      ' :'#$C9#$CD#$A8#$CA#$E5#$E4#$C7' '#$C9#$CD#$A8#$D3#$E5#$E4#$C7,
      'Spa'#$EE'iu disponibil: ',
      'Espa'#$87'o dispon'#$A1'vel: ',
      'Tillg'#$84'ngligt utrymme: ',
      'Ledig plads: ');
    Exit;
  End;
  If E = 'Transferring files to your hard disk.' Then
  Begin
    CjkText := CjkPick(Lg, R,
      #$83'n'#$81'['#$83'h'#$83'f'#$83'B'#$83'X'#$83'N'#$82#$C9#$83't'#$83'@'#$83
      + 'C'#$83#$8B#$82#$F0#$93']'#$91#$97#$82#$B5#$82#$C4#$82#$A2#$82#$DC#$82#$B7
      + #$81'B',
      #$D5#$FD#$D4#$DA#$BD#$AB#$CE#$C4#$BC#$FE#$B4#$AB#$CB#$CD#$B5#$BD#$D3#$B2
      + #$C5#$CC#$A1#$A3,
      #$C7#$CF#$B5#$E5' '#$B5#$F0#$BD#$BA#$C5#$A9#$B7#$CE' '#$C6#$C4#$C0#$CF#$C0
      + #$BB' '#$C0#$FC#$BC#$DB#$C7#$CF#$B0#$ED' '#$C0#$D6#$BD#$C0#$B4#$CF#$B4#$D9
      + '.',
      #$8A#$AE#$AF#$A8#$E0#$AE#$A2#$A0#$AD#$A8#$A5' '#$E4#$A0#$A9#$AB#$AE#$A2
      + ' '#$AD#$A0' '#$A6#$A5#$E1#$E2#$AA#$A8#$A9' '#$A4#$A8#$E1#$AA'.',
      '.'#$A9#$E4#$D5#$E4#$C7' '#$BE#$D1#$E2#$E4#$C7' '#$F5#$E4#$C7' '#$AA#$A8
      + #$E1#$E4#$E5#$E4#$C7' '#$FB#$E2#$E6' '#$D1#$A8#$CC,
      'Se transfer'#$C7' fi'#$AD'ierele pe discul dur.',
      'A transferir os ficheiros para o disco r'#$A1'gido.',
      'Filerna '#$94'verf'#$94'rs till h'#$86'rddisken.',
      'Filerne overf'#$9B'res til harddisken.');
    Exit;
  End;
  If E = 'Please wait...' Then
  Begin
    CjkText := CjkPick(Lg, R,
      #$82#$A8#$91#$D2#$82#$BF#$82#$AD#$82#$BE#$82#$B3#$82#$A2'...',
      #$C7#$EB#$C9#$D4#$BA#$F2'...',
      #$C0#$E1#$BD#$C3' '#$B1#$E2#$B4#$D9#$B8#$AE#$BD#$CA#$BD#$C3#$BF#$C0'...',
      #$8F#$AE#$A4#$AE#$A6#$A4#$A8#$E2#$A5'...',
      '...'#$D1#$A8#$D8#$CA#$E6#$9D#$C7' '#$F5#$CC#$D1#$EA,
      'A'#$AD'tepta'#$EE'i...',
      'Aguarde...',
      'V'#$84'nta...',
      'Vent...');
    Exit;
  End;
  If E = 'Current File:' Then
  Begin
    CjkText := CjkPick(Lg, R,
      #$8C#$BB#$8D#$DD#$82#$CC#$83't'#$83'@'#$83'C'#$83#$8B':',
      #$B5#$B1#$C7#$B0#$CE#$C4#$BC#$FE':',
      #$C7#$F6#$C0#$E7' '#$C6#$C4#$C0#$CF':',
      #$92#$A5#$AA#$E3#$E9#$A8#$A9' '#$E4#$A0#$A9#$AB':',
      ':'#$F6#$E4#$A8#$CD#$E4#$C7' '#$BA#$E4#$E5#$E4#$C7,
      'Fi'#$AD'ier curent:',
      'Ficheiro atual:',
      'Aktuell fil:',
      'Aktuel fil:');
    Exit;
  End;
  If E = 'The installation failed.' Then
  Begin
    CjkText := CjkPick(Lg, R,
      #$83'C'#$83#$93#$83'X'#$83'g'#$81'['#$83#$8B#$82#$C9#$8E#$B8#$94's'#$82
      + #$B5#$82#$DC#$82#$B5#$82#$BD#$81'B',
      #$B0#$B2#$D7#$B0#$CA#$A7#$B0#$DC#$A1#$A3,
      #$BC#$B3#$C4#$A1#$BF#$A1' '#$BD#$C7#$C6#$D0#$C7#$DF#$BD#$C0#$B4#$CF#$B4
      + #$D9'.',
      #$8E#$E8#$A8#$A1#$AA#$A0' '#$E3#$E1#$E2#$A0#$AD#$AE#$A2#$AA#$A8'.',
      '.'#$AA#$EA#$C8#$CB#$CA#$E4#$C7' '#$FB#$D4#$E1,
      'Instalarea a e'#$AD'uat.',
      'A instala'#$87#$C6'o falhou.',
      'Installationen misslyckades.',
      'Installationen mislykkedes.');
    Exit;
  End;
  If E = 'The installation of OS/2-0 is complete.' Then
  Begin
    CjkText := CjkPick(Lg, R,
      'OS/2-0 '#$82#$CC#$83'C'#$83#$93#$83'X'#$83'g'#$81'['#$83#$8B#$82#$AA#$8A
      + #$AE#$97#$B9#$82#$B5#$82#$DC#$82#$B5#$82#$BD#$81'B',
      'OS/2-0 '#$B0#$B2#$D7#$B0#$CD#$EA#$B3#$C9#$A1#$A3,
      'OS/2-0 '#$BC#$B3#$C4#$A1#$B0#$A1' '#$B3#$A1#$B3#$B5#$BD#$C0#$B4#$CF#$B4
      + #$D9'.',
      #$93#$E1#$E2#$A0#$AD#$AE#$A2#$AA#$A0' OS/2-0 '#$A7#$A0#$A2#$A5#$E0#$E8#$A5
      + #$AD#$A0'.',
      '.OS/2-0 '#$AA#$EA#$C8#$CB#$CA' '#$FB#$E5#$CA#$E3#$C7,
      'Instalarea OS/2-0 s-a '#$8C'ncheiat.',
      'A instala'#$87#$C6'o do OS/2-0 est'#$A0' conclu'#$A1'da.',
      'Installationen av OS/2-0 '#$84'r klar.',
      'Installationen af OS/2-0 er fuldf'#$9B'rt.');
    Exit;
  End;
  If E = ' files copied (' Then
  Begin
    CjkText := CjkPick(Lg, R,
      ' '#$8C#$C2#$82#$CC#$83't'#$83'@'#$83'C'#$83#$8B#$82#$F0#$83'R'#$83's'#$81
      + '[ (',
      ' '#$B8#$F6#$CE#$C4#$BC#$FE#$D2#$D1#$B8#$B4#$D6#$C6' (',
      ' '#$B0#$B3' '#$C6#$C4#$C0#$CF' '#$BA#$B9#$BB#$E7#$B5#$CA' (',
      ' '#$E4#$A0#$A9#$AB#$AE#$A2' '#$E1#$AA#$AE#$AF#$A8#$E0#$AE#$A2#$A0#$AD#$AE
      + ' (',
      ') '#$F3#$CE#$D3#$E6' '#$EF#$CA' '#$BA#$E4#$E5' ',
      ' fi'#$AD'iere copiate (',
      ' ficheiros copiados (',
      ' filer kopierade (',
      ' filer kopieret (');
    Exit;
  End;
  If E = 'The partition table is full.' Then
  Begin
    CjkText := CjkPick(Lg, R,
      #$8B#$E6#$89#$E6#$83'e'#$81'['#$83'u'#$83#$8B#$82#$AA#$82#$A2#$82#$C1#$82
      + #$CF#$82#$A2#$82#$C5#$82#$B7#$81'B',
      #$B7#$D6#$C7#$F8#$B1#$ED#$D2#$D1#$C2#$FA#$A1#$A3,
      #$C6#$C4#$C6#$BC#$BC#$C7' '#$C7#$A5#$B0#$A1' '#$B2#$CB' '#$C3#$A1#$BD#$C0
      + #$B4#$CF#$B4#$D9'.',
      #$92#$A0#$A1#$AB#$A8#$E6#$A0' '#$E0#$A0#$A7#$A4#$A5#$AB#$AE#$A2' '#$A7#$A0
      + #$AF#$AE#$AB#$AD#$A5#$AD#$A0'.',
      '.'#$C6#$E4#$CA#$E5#$E5' '#$EF#$A8#$D3#$E2#$99#$C7' '#$FB#$E8#$CF#$CC,
      'Tabela de parti'#$EE'ii este plin'#$C7'.',
      'A tabela de parti'#$87#$E4'es est'#$A0' cheia.',
      'Partitionstabellen '#$84'r full.',
      'Partitionstabellen er fuld.');
    Exit;
  End;
  If E = 'A partition needs at least 16 MB.' Then
  Begin
    CjkText := CjkPick(Lg, R,
      #$8B#$E6#$89#$E6#$82#$C9#$82#$CD' 16 MB '#$88#$C8#$8F#$E3#$95'K'#$97'v'#$82
      + #$C5#$82#$B7#$81'B',
      #$B7#$D6#$C7#$F8#$D6#$C1#$C9#$D9#$D0#$E8#$D2#$AA' 16 MB'#$A1#$A3,
      #$C6#$C4#$C6#$BC#$BC#$C7#$C0#$BA' 16 MB '#$C0#$CC#$BB#$F3#$C0#$CC#$BE#$EE
      + #$BE#$DF' '#$C7#$D5#$B4#$CF#$B4#$D9'.',
      #$90#$A0#$A7#$A4#$A5#$AB' '#$A4#$AE#$AB#$A6#$A5#$AD' '#$A1#$EB#$E2#$EC' '#$AD
      + #$A5' '#$AC#$A5#$AD#$A5#$A5' 16 '#$8C#$81'.',
      '.'#$FB#$E2#$99#$C7' '#$F5#$E4#$D9' 16 MB '#$F5#$E4#$C7' '#$EF#$D3#$E2#$E4
      + #$C7' '#$AD#$A8#$CA#$CD#$EA,
      'O parti'#$EE'ie necesit'#$C7' cel pu'#$EE'in 16 MB.',
      'Uma parti'#$87#$C6'o precisa de pelo menos 16 MB.',
      'En partition beh'#$94'ver minst 16 MB.',
      'En partition skal v'#$91're mindst 16 MB.');
    Exit;
  End;
  If E = 'Disk write error.' Then
  Begin
    CjkText := CjkPick(Lg, R,
      #$83'f'#$83'B'#$83'X'#$83'N'#$8F#$91#$82#$AB#$8D#$9E#$82#$DD#$83'G'#$83
      + #$89#$81'['#$81'B',
      #$B4#$C5#$C5#$CC#$D0#$B4#$C8#$EB#$B4#$ED#$CE#$F3#$A1#$A3,
      #$B5#$F0#$BD#$BA#$C5#$A9' '#$BE#$B2#$B1#$E2' '#$BF#$C0#$B7#$F9'.',
      #$8E#$E8#$A8#$A1#$AA#$A0' '#$A7#$A0#$AF#$A8#$E1#$A8' '#$AD#$A0' '#$A4#$A8
      + #$E1#$AA'.',
      '.'#$BE#$D1#$E2#$E4#$C7' '#$F5#$E4#$D9' '#$C9#$C8#$A8#$CA#$E3#$E4#$C7' '#$F6
      + #$E1' '#$A5#$D7#$CE,
      'Eroare scriere disc.',
      'Erro de escrita no disco.',
      'Fel vid skrivning till disken.',
      'Fejl ved skrivning til disken.');
    Exit;
  End;
  If E = 'Select a free space first.' Then
  Begin
    CjkText := CjkPick(Lg, R,
      #$90#$E6#$82#$C9#$8B#$F3#$82#$AB#$97#$CC#$88#$E6#$82#$F0#$91'I'#$91#$F0
      + #$82#$B5#$82#$C4#$82#$AD#$82#$BE#$82#$B3#$82#$A2#$81'B',
      #$C7#$EB#$CF#$C8#$D1#$A1#$D4#$F1#$BF#$C9#$D3#$C3#$BF#$D5#$BC#$E4#$A1#$A3,
      #$B8#$D5#$C0#$FA' '#$BA#$F3' '#$B0#$F8#$B0#$A3#$C0#$BB' '#$BC#$B1#$C5#$C3
      + #$C7#$CF#$BD#$CA#$BD#$C3#$BF#$C0'.',
      #$91#$AD#$A0#$E7#$A0#$AB#$A0' '#$A2#$EB#$A1#$A5#$E0#$A8#$E2#$A5' '#$E1#$A2
      + #$AE#$A1#$AE#$A4#$AD#$AE#$A5' '#$AC#$A5#$E1#$E2#$AE'.',
      '.'#$9D#$E8#$C3' '#$C9#$D1#$CD' '#$C9#$CD#$A8#$D3#$E5' '#$D1#$CA#$CE#$C7,
      'Selecta'#$EE'i mai '#$8C'nt'#$83'i un spa'#$EE'iu liber.',
      'Selecione primeiro um espa'#$87'o livre.',
      'V'#$84'lj f'#$94'rst ett ledigt utrymme.',
      'V'#$91'lg f'#$9B'rst en ledig plads.');
    Exit;
  End;
  If E = 'Delete partition ' Then
  Begin
    CjkText := CjkPick(Lg, R,
      #$8B#$E6#$89#$E6#$82#$F0#$8D#$ED#$8F#$9C': ',
      #$C9#$BE#$B3#$FD#$B7#$D6#$C7#$F8' ',
      #$C6#$C4#$C6#$BC#$BC#$C7' '#$BB#$E8#$C1#$A6': ',
      #$93#$A4#$A0#$AB#$A8#$E2#$EC' '#$E0#$A0#$A7#$A4#$A5#$AB' ',
      ' '#$EF#$D3#$E2#$E4#$C7' '#$BA#$D0#$CD,
      #$B8'terge'#$EE'i parti'#$EE'ia ',
      'Eliminar a parti'#$87#$C6'o ',
      'Ta bort partitionen ',
      'Slet partitionen ');
    Exit;
  End;
  If E = 'All its data will be lost.' Then
  Begin
    CjkText := CjkPick(Lg, R,
      #$83'f'#$81'['#$83'^'#$82#$CD#$82#$B7#$82#$D7#$82#$C4#$8E#$B8#$82#$ED#$82
      + #$EA#$82#$DC#$82#$B7#$81'B',
      #$C6#$E4#$D6#$D0#$CB#$F9#$D3#$D0#$CA#$FD#$BE#$DD#$B6#$BC#$BD#$AB#$B6#$AA
      + #$CA#$A7#$A1#$A3,
      #$B8#$F0#$B5#$E7' '#$B5#$A5#$C0#$CC#$C5#$CD#$B0#$A1' '#$BE#$F8#$BE#$EE#$C1
      + #$FD#$B4#$CF#$B4#$D9'.',
      #$82#$E1#$A5' '#$A5#$A3#$AE' '#$A4#$A0#$AD#$AD#$EB#$A5' '#$A1#$E3#$A4#$E3
      + #$E2' '#$AF#$AE#$E2#$A5#$E0#$EF#$AD#$EB'.',
      '.'#$F3#$CA#$A8#$E6#$A8#$EA#$C8' '#$FB#$E3' '#$CF#$E2#$E1#$CA#$D3,
      'Toate datele ei se vor pierde.',
      'Todos os seus dados ser'#$C6'o perdidos.',
      'Alla dess data g'#$86'r f'#$94'rlorade.',
      'Alle dens data g'#$86'r tabt.');
    Exit;
  End;
  If E = 'The start of the disk must be free (2 MB) for the OS/2-0 boot area: delete and create the partitions again.' Then
  Begin
    CjkText := CjkPick(Lg, R,
      'OS/2-0 '#$82#$CC#$83'u'#$81'['#$83'g'#$97#$CC#$88#$E6#$82#$CC#$82#$BD#$82
      + #$DF#$83'f'#$83'B'#$83'X'#$83'N'#$82#$CC#$90#$E6#$93#$AA' (2 MB) '#$82#$F0
      + #$8B#$F3#$82#$AF#$82#$E9#$95'K'#$97'v'#$82#$AA#$82#$A0#$82#$E8#$82#$DC#$82
      + #$B7#$81'B'#$8B#$E6#$89#$E6#$82#$F0#$8D#$ED#$8F#$9C#$82#$B5#$82#$C4#$8D
      + #$EC#$82#$E8#$92#$BC#$82#$B5#$82#$C4#$82#$AD#$82#$BE#$82#$B3#$82#$A2#$81
      + 'B',
      #$B4#$C5#$C5#$CC#$BF#$AA#$CD#$B7' (2 MB) '#$B1#$D8#$D0#$EB#$C1#$F4#$B8#$F8
      + ' OS/2-0 '#$D2#$FD#$B5#$BC#$C7#$F8': '#$C7#$EB#$C9#$BE#$B3#$FD#$B2#$A2#$D6
      + #$D8#$D0#$C2#$B4#$B4#$BD#$A8#$B7#$D6#$C7#$F8#$A1#$A3,
      'OS/2-0 '#$BA#$CE#$C6#$AE' '#$BF#$B5#$BF#$AA#$C0#$BB' '#$C0#$A7#$C7#$D8
      + ' '#$B5#$F0#$BD#$BA#$C5#$A9' '#$BE#$D5#$BA#$CE#$BA#$D0' (2 MB) '#$C0#$CC
      + ' '#$BA#$F1#$BE#$EE' '#$C0#$D6#$BE#$EE#$BE#$DF' '#$C7#$D5#$B4#$CF#$B4#$D9
      + '. '#$C6#$C4#$C6#$BC#$BC#$C7#$C0#$BB' '#$C1#$F6#$BF#$EC#$B0#$ED' '#$B4#$D9
      + #$BD#$C3' '#$B8#$B8#$B5#$E5#$BD#$CA#$BD#$C3#$BF#$C0'.',
      #$8D#$A0#$E7#$A0#$AB#$AE' '#$A4#$A8#$E1#$AA#$A0' (2 '#$8C#$81') '#$A4#$AE
      + #$AB#$A6#$AD#$AE' '#$A1#$EB#$E2#$EC' '#$E1#$A2#$AE#$A1#$AE#$A4#$AD#$AE' '#$A4
      + #$AB#$EF' '#$A7#$A0#$A3#$E0#$E3#$A7#$AE#$E7#$AD#$AE#$A9' '#$AE#$A1#$AB#$A0
      + #$E1#$E2#$A8' OS/2-0: '#$E3#$A4#$A0#$AB#$A8#$E2#$A5' '#$A8' '#$A7#$A0#$AD
      + #$AE#$A2#$AE' '#$E1#$AE#$A7#$A4#$A0#$A9#$E2#$A5' '#$E0#$A0#$A7#$A4#$A5#$AB
      + #$EB'.',
      '.'#$CF#$EA#$CF#$CC' '#$F2#$E5' '#$A8#$F4#$C6#$D4#$E6#$C3#$E8' '#$EF#$A8
      + #$D3#$E2#$99#$C7' '#$BA#$D0#$CD#$C7' :OS/2-0 '#$DF#$9E#$E2#$C7' '#$C9#$E2
      + #$D7#$E6#$E5#$E4' (2 MB) '#$C9#$D1#$CD' '#$BE#$D1#$E2#$E4#$C7' '#$C9#$EA
      + #$C7#$CF#$C8' '#$F2#$E8#$E3#$CA' '#$F2#$C3' '#$A9#$CC#$EA,
      #$D7'nceputul discului trebuie s'#$C7' fie liber (2 MB) pentru zona de pornire OS/2-0: '#$AD
      + 'terge'#$EE'i '#$AD'i crea'#$EE'i din nou parti'#$EE'iile.',
      'O in'#$A1'cio do disco tem de estar livre (2 MB) para a '#$A0'rea de arranque do OS/2-0: elimine e crie de novo as parti'#$87
      + #$E4'es.',
      'Diskens b'#$94'rjan m'#$86'ste vara ledig (2 MB) f'#$94'r startomr'#$86
      + 'det f'#$94'r OS/2-0: ta bort och skapa partitionerna igen.',
      'Diskens begyndelse skal v'#$91're ledig (2 MB) til startomr'#$86'det for OS/2-0: slet partitionerne, og opret dem igen.');
    Exit;
  End;
  If E = 'Select an HPFS (07h) partition, or create one in a free space.' Then
  Begin
    CjkText := CjkPick(Lg, R,
      'HPFS (07h) '#$8B#$E6#$89#$E6#$82#$F0#$91'I'#$91#$F0#$82#$B7#$82#$E9#$82
      + #$A9#$81'A'#$8B#$F3#$82#$AB#$97#$CC#$88#$E6#$82#$C9#$8D#$EC#$90#$AC#$82
      + #$B5#$82#$C4#$82#$AD#$82#$BE#$82#$B3#$82#$A2#$81'B',
      #$C7#$EB#$D1#$A1#$D4#$F1' HPFS (07h) '#$B7#$D6#$C7#$F8#$A3#$AC#$BB#$F2#$D4
      + #$DA#$BF#$C9#$D3#$C3#$BF#$D5#$BC#$E4#$D6#$D0#$B4#$B4#$BD#$A8#$D2#$BB#$B8
      + #$F6#$A1#$A3,
      'HPFS (07h) '#$C6#$C4#$C6#$BC#$BC#$C7#$C0#$BB' '#$BC#$B1#$C5#$C3#$C7#$CF
      + #$B0#$C5#$B3#$AA' '#$BA#$F3' '#$B0#$F8#$B0#$A3#$BF#$A1' '#$B8#$B8#$B5#$E5
      + #$BD#$CA#$BD#$C3#$BF#$C0'.',
      #$82#$EB#$A1#$A5#$E0#$A8#$E2#$A5' '#$E0#$A0#$A7#$A4#$A5#$AB' HPFS (07h) '#$A8
      + #$AB#$A8' '#$E1#$AE#$A7#$A4#$A0#$A9#$E2#$A5' '#$A5#$A3#$AE' '#$AD#$A0' '#$E1
      + #$A2#$AE#$A1#$AE#$A4#$AD#$AE#$AC' '#$AC#$A5#$E1#$E2#$A5'.',
      '.'#$C9#$D1#$CD' '#$C9#$CD#$A8#$D3#$E5' '#$F6#$E1' '#$A8#$E5#$D3#$E2' '#$C6
      + #$D4#$E6#$C3' '#$E8#$C3' '#$AC'(HPFS (07h '#$EF#$D3#$E2' '#$D1#$CA#$CE#$C7,
      'Selecta'#$EE'i o parti'#$EE'ie HPFS (07h) sau crea'#$EE'i una '#$8C'ntr-un spa'#$EE
      + 'iu liber.',
      'Selecione uma parti'#$87#$C6'o HPFS (07h) ou crie uma num espa'#$87'o livre.',
      'V'#$84'lj en HPFS-partition (07h) eller skapa en i ett ledigt utrymme.',
      'V'#$91'lg en HPFS-partition (07h), eller opret en p'#$86' ledig plads.');
    Exit;
  End;
  If E = 'Formatting failed (error ' Then
  Begin
    CjkText := CjkPick(Lg, R,
      #$83't'#$83'H'#$81'['#$83'}'#$83'b'#$83'g'#$82#$C9#$8E#$B8#$94's'#$82#$B5
      + #$82#$DC#$82#$B5#$82#$BD' ('#$83'G'#$83#$89#$81'[ ',
      #$B8#$F1#$CA#$BD#$BB#$AF#$CA#$A7#$B0#$DC' ('#$B4#$ED#$CE#$F3' ',
      #$C6#$F7#$B8#$CB' '#$BD#$C7#$C6#$D0' ('#$BF#$C0#$B7#$F9' ',
      #$94#$AE#$E0#$AC#$A0#$E2#$A8#$E0#$AE#$A2#$A0#$AD#$A8#$A5' '#$AD#$A5' '#$E3
      + #$A4#$A0#$AB#$AE#$E1#$EC' ('#$AE#$E8#$A8#$A1#$AA#$A0' ',
      ' '#$A5#$D7#$CE#$E4#$C7') '#$C9#$C6#$EA#$F4#$CA#$E4#$C7' '#$AA#$E4#$D4#$E1,
      'Formatarea a e'#$AD'uat (eroare ',
      'A formata'#$87#$C6'o falhou (erro ',
      'Formateringen misslyckades (fel ',
      'Formateringen mislykkedes (fejl ');
    Exit;
  End;
  If E = 'No free space on the first hard disk: use the Advanced Installation.' Then
  Begin
    CjkText := CjkPick(Lg, R,
      #$8D#$C5#$8F#$89#$82#$CC#$83'n'#$81'['#$83'h'#$83'f'#$83'B'#$83'X'#$83'N'#$82
      + #$C9#$8B#$F3#$82#$AB#$97#$CC#$88#$E6#$82#$AA#$82#$A0#$82#$E8#$82#$DC#$82
      + #$B9#$82#$F1#$81'B'#$8A'g'#$92#$A3#$83'C'#$83#$93#$83'X'#$83'g'#$81'['#$83
      + #$8B#$82#$F0#$8E'g'#$82#$C1#$82#$C4#$82#$AD#$82#$BE#$82#$B3#$82#$A2#$81
      + 'B',
      #$B5#$DA#$D2#$BB#$B8#$F6#$D3#$B2#$C5#$CC#$C3#$BB#$D3#$D0#$BF#$C9#$D3#$C3
      + #$BF#$D5#$BC#$E4': '#$C7#$EB#$CA#$B9#$D3#$C3#$B8#$DF#$BC#$B6#$B0#$B2#$D7
      + #$B0#$A1#$A3,
      #$C3#$B9' '#$B9#$F8#$C2#$B0' '#$C7#$CF#$B5#$E5' '#$B5#$F0#$BD#$BA#$C5#$A9
      + #$BF#$A1' '#$BA#$F3' '#$B0#$F8#$B0#$A3#$C0#$CC' '#$BE#$F8#$BD#$C0#$B4#$CF
      + #$B4#$D9'. '#$B0#$ED#$B1#$DE' '#$BC#$B3#$C4#$A1#$B8#$A6' '#$BB#$E7#$BF#$EB
      + #$C7#$CF#$BD#$CA#$BD#$C3#$BF#$C0'.',
      #$8D#$A5#$E2' '#$E1#$A2#$AE#$A1#$AE#$A4#$AD#$AE#$A3#$AE' '#$AC#$A5#$E1#$E2
      + #$A0' '#$AD#$A0' '#$AF#$A5#$E0#$A2#$AE#$AC' '#$A6#$A5#$E1#$E2#$AA#$AE#$AC
      + ' '#$A4#$A8#$E1#$AA#$A5': '#$A8#$E1#$AF#$AE#$AB#$EC#$A7#$E3#$A9#$E2#$A5
      + ' '#$E0#$A0#$E1#$E8#$A8#$E0#$A5#$AD#$AD#$E3#$EE' '#$E3#$E1#$E2#$A0#$AD#$AE
      + #$A2#$AA#$E3'.',
      '.'#$EF#$CF#$E2#$CA#$E5#$E4#$C7' '#$AA#$EA#$C8#$CB#$CA#$E4#$C7' '#$EF#$CF
      + #$CE#$CA#$D3#$C7' :'#$FB#$E8#$99#$C7' '#$A9#$E4#$D5#$E4#$C7' '#$BE#$D1#$E2
      + #$E4#$C7' '#$F5#$E4#$D9' '#$C9#$D1#$CD' '#$C9#$CD#$A8#$D3#$E5' '#$CF#$CC
      + #$E8#$CA' '#$9D,
      'Niciun spa'#$EE'iu liber pe primul disc dur: folosi'#$EE'i Instalarea avansat'#$C7
      + '.',
      'N'#$C6'o h'#$A0' espa'#$87'o livre no primeiro disco r'#$A1'gido: use a Instala'#$87
      + #$C6'o avan'#$87'ada.',
      'Inget ledigt utrymme p'#$86' den f'#$94'rsta h'#$86'rddisken: anv'#$84
      + 'nd Avancerad installation.',
      'Ingen ledig plads p'#$86' den f'#$9B'rste harddisk: brug Avanceret installation.');
    Exit;
  End;
  If E = ' not found on the CD-ROM.' Then
  Begin
    CjkText := CjkPick(Lg, R,
      ' '#$82#$AA' CD-ROM '#$82#$C9#$82#$A0#$82#$E8#$82#$DC#$82#$B9#$82#$F1#$81
      + 'B',
      ' '#$D4#$DA' CD-ROM '#$C9#$CF#$D5#$D2#$B2#$BB#$B5#$BD#$A1#$A3,
      ' '#$C0#$CC'('#$B0#$A1') CD-ROM '#$BF#$A1' '#$BE#$F8#$BD#$C0#$B4#$CF#$B4
      + #$D9'.',
      ' '#$AD#$A5' '#$AD#$A0#$A9#$A4#$A5#$AD' '#$AD#$A0' '#$AA#$AE#$AC#$AF#$A0
      + #$AA#$E2'-'#$A4#$A8#$E1#$AA#$A5'.',
      '.'#$D7#$E8#$F7#$D6#$E5#$E4#$C7' '#$BE#$D1#$E2#$E4#$C7' '#$F5#$E4#$D9' '#$CF
      + #$E8#$CC#$E8#$E5' '#$D1#$EA#$DA' ',
      ' nu a fost g'#$C7'sit pe CD-ROM.',
      ' n'#$C6'o encontrado no CD-ROM.',
      ' hittades inte p'#$86' cd-skivan.',
      ' blev ikke fundet p'#$86' cd-rom'#39'en.');
    Exit;
  End;
  If E = 'The boot area (start of the disk) is too small.' Then
  Begin
    CjkText := CjkPick(Lg, R,
      #$83'u'#$81'['#$83'g'#$97#$CC#$88#$E6' ('#$83'f'#$83'B'#$83'X'#$83'N'#$82
      + #$CC#$90#$E6#$93#$AA') '#$82#$AA#$8F#$AC#$82#$B3#$82#$B7#$82#$AC#$82#$DC
      + #$82#$B7#$81'B',
      #$D2#$FD#$B5#$BC#$C7#$F8' ('#$B4#$C5#$C5#$CC#$BF#$AA#$CD#$B7') '#$CC#$AB
      + #$D0#$A1#$A1#$A3,
      #$BA#$CE#$C6#$AE' '#$BF#$B5#$BF#$AA' ('#$B5#$F0#$BD#$BA#$C5#$A9' '#$BE#$D5
      + #$BA#$CE#$BA#$D0') '#$C0#$CC' '#$B3#$CA#$B9#$AB' '#$C0#$DB#$BD#$C0#$B4#$CF
      + #$B4#$D9'.',
      #$87#$A0#$A3#$E0#$E3#$A7#$AE#$E7#$AD#$A0#$EF' '#$AE#$A1#$AB#$A0#$E1#$E2
      + #$EC' ('#$AD#$A0#$E7#$A0#$AB#$AE' '#$A4#$A8#$E1#$AA#$A0') '#$E1#$AB#$A8
      + #$E8#$AA#$AE#$AC' '#$AC#$A0#$AB#$A0'.',
      '.'#$C7#$CF#$CC' '#$C9#$D1#$EA#$F7#$D5' ('#$BE#$D1#$E2#$E4#$C7' '#$C9#$EA
      + #$C7#$CF#$C8') '#$DF#$9E#$E2#$9D#$C7' '#$C9#$E2#$D7#$E6#$E5,
      'Zona de pornire ('#$8C'nceputul discului) este prea mic'#$C7'.',
      'A '#$A0'rea de arranque (in'#$A1'cio do disco) '#$82' demasiado pequena.',
      'Startomr'#$86'det (diskens b'#$94'rjan) '#$84'r f'#$94'r litet.',
      'Startomr'#$86'det (diskens begyndelse) er for lille.');
    Exit;
  End;
  If E = ' cannot be read.' Then
  Begin
    CjkText := CjkPick(Lg, R,
      ' '#$82#$F0#$93#$C7#$82#$DD#$8E#$E6#$82#$EA#$82#$DC#$82#$B9#$82#$F1#$81
      + 'B',
      ' '#$CE#$DE#$B7#$A8#$B6#$C1#$C8#$A1#$A1#$A3,
      ' '#$C0#$BB'('#$B8#$A6') '#$C0#$D0#$C0#$BB' '#$BC#$F6' '#$BE#$F8#$BD#$C0
      + #$B4#$CF#$B4#$D9'.',
      ' '#$AD#$A5' '#$E3#$A4#$A0#$A5#$E2#$E1#$EF' '#$AF#$E0#$AE#$E7#$A8#$E2#$A0
      + #$E2#$EC'.',
      '.'#$F3#$CA#$C1#$C7#$D1#$E2' '#$D1#$D0#$EC#$CA#$CA' ',
      ' nu poate fi citit.',
      ' n'#$C6'o pode ser lido.',
      ' kan inte l'#$84'sas.',
      ' kan ikke l'#$91'ses.');
    Exit;
  End;
  If E = 'Cannot copy ' Then
  Begin
    CjkText := CjkPick(Lg, R,
      #$83'R'#$83's'#$81'['#$82#$C5#$82#$AB#$82#$DC#$82#$B9#$82#$F1': ',
      #$CE#$DE#$B7#$A8#$B8#$B4#$D6#$C6' ',
      #$BA#$B9#$BB#$E7#$C7#$D2' '#$BC#$F6' '#$BE#$F8#$C0#$BD': ',
      #$8D#$A5' '#$E3#$A4#$A0#$A5#$E2#$E1#$EF' '#$E1#$AA#$AE#$AF#$A8#$E0#$AE#$A2
      + #$A0#$E2#$EC' ',
      ' '#$AF#$D3#$E6' '#$D1#$D0#$EC#$CA,
      'Nu se poate copia ',
      'N'#$C6'o '#$82' poss'#$A1'vel copiar ',
      'Det g'#$86'r inte att kopiera ',
      'Kan ikke kopiere ');
    Exit;
  End;
  If E = 'The disk is full or cannot be written: ' Then
  Begin
    CjkText := CjkPick(Lg, R,
      #$83'f'#$83'B'#$83'X'#$83'N'#$82#$AA#$82#$A2#$82#$C1#$82#$CF#$82#$A2#$82
      + #$A9#$8F#$91#$82#$AB#$8D#$9E#$82#$DF#$82#$DC#$82#$B9#$82#$F1': ',
      #$B4#$C5#$C5#$CC#$D2#$D1#$C2#$FA#$BB#$F2#$CE#$DE#$B7#$A8#$D0#$B4#$C8#$EB
      + ': ',
      #$B5#$F0#$BD#$BA#$C5#$A9#$B0#$A1' '#$B2#$CB' '#$C3#$A1#$B0#$C5#$B3#$AA' '#$BE
      + #$B5' '#$BC#$F6' '#$BE#$F8#$BD#$C0#$B4#$CF#$B4#$D9': ',
      #$84#$A8#$E1#$AA' '#$A7#$A0#$AF#$AE#$AB#$AD#$A5#$AD' '#$A8#$AB#$A8' '#$A7
      + #$A0#$E9#$A8#$E9#$A5#$AD' '#$AE#$E2' '#$A7#$A0#$AF#$A8#$E1#$A8': ',
      ' :'#$F3#$EA#$E4#$D9' '#$C9#$C8#$A8#$CA#$E3#$E4#$C7' '#$F2#$E3#$E5#$EA' '#$9D
      + ' '#$E8#$C3' '#$C6#$E4#$CA#$E5#$E5' '#$BE#$D1#$E2#$E4#$C7,
      'Discul este plin sau nu poate fi scris: ',
      'O disco est'#$A0' cheio ou n'#$C6'o pode ser escrito: ',
      'Disken '#$84'r full eller kan inte skrivas: ',
      'Disken er fuld eller kan ikke skrives: ');
    Exit;
  End;
  If E = 'Cannot write CONFIG.SYS.' Then
  Begin
    CjkText := CjkPick(Lg, R,
      'CONFIG.SYS '#$82#$F0#$8F#$91#$82#$AB#$8D#$9E#$82#$DF#$82#$DC#$82#$B9#$82
      + #$F1#$81'B',
      #$CE#$DE#$B7#$A8#$D0#$B4#$C8#$EB' CONFIG.SYS'#$A1#$A3,
      'CONFIG.SYS '#$B8#$A6' '#$BE#$B5' '#$BC#$F6' '#$BE#$F8#$BD#$C0#$B4#$CF#$B4
      + #$D9'.',
      #$8D#$A5' '#$E3#$A4#$A0#$A5#$E2#$E1#$EF' '#$A7#$A0#$AF#$A8#$E1#$A0#$E2#$EC
      + ' CONFIG.SYS.',
      '.CONFIG.SYS '#$C9#$C8#$A8#$CA#$E3' '#$AA#$D1#$D0#$EC#$CA,
      'Nu se poate scrie CONFIG.SYS.',
      'N'#$C6'o '#$82' poss'#$A1'vel escrever o CONFIG.SYS.',
      'Det g'#$86'r inte att skriva CONFIG.SYS.',
      'Kan ikke skrive CONFIG.SYS.');
    Exit;
  End;
  If E = 'Disk boot area' Then
  Begin
    CjkText := CjkPick(Lg, R,
      #$83'f'#$83'B'#$83'X'#$83'N'#$82#$CC#$83'u'#$81'['#$83'g'#$97#$CC#$88#$E6,
      #$B4#$C5#$C5#$CC#$D2#$FD#$B5#$BC#$C7#$F8,
      #$B5#$F0#$BD#$BA#$C5#$A9' '#$BA#$CE#$C6#$AE' '#$BF#$B5#$BF#$AA,
      #$87#$A0#$A3#$E0#$E3#$A7#$AE#$E7#$AD#$A0#$EF' '#$AE#$A1#$AB#$A0#$E1#$E2
      + #$EC' '#$A4#$A8#$E1#$AA#$A0,
      #$BE#$D1#$E2#$E4#$C7' '#$DF#$9E#$E2#$C7' '#$C9#$E2#$D7#$E6#$E5,
      'Zona de pornire disc',
      #$B5'rea de arranque do disco',
      'Diskens startomr'#$86'de',
      'Diskens startomr'#$86'de');
    Exit;
  End;
  If E = 'Select the icon or the title of a choice to see its values; the fields with arrows change with the arrows. The language becomes SET LANGUAGE= in CONFIG.SYS.' Then
  Begin
    CjkText := CjkPick(Lg, R,
      #$83'A'#$83'C'#$83'R'#$83#$93#$82#$A9#$8C#$A9#$8F'o'#$82#$B5#$82#$F0#$91
      + 'I'#$82#$D4#$82#$C6#$92'l'#$82#$AA#$95'\'#$8E#$A6#$82#$B3#$82#$EA#$82#$DC
      + #$82#$B7#$81'B'#$96#$EE#$88#$F3#$82#$CC#$82#$A0#$82#$E9#$97#$93#$82#$CD
      + #$96#$EE#$88#$F3#$82#$C5#$95#$CF#$82#$ED#$82#$E8#$82#$DC#$82#$B7#$81'B'#$8C
      + #$BE#$8C#$EA#$82#$CD' CONFIG.SYS '#$82#$CC' SET LANGUAGE= '#$82#$C9#$82
      + #$C8#$82#$E8#$82#$DC#$82#$B7#$81'B',
      #$D1#$A1#$D4#$F1#$CD#$BC#$B1#$EA#$BB#$F2#$B1#$EA#$CC#$E2#$BF#$C9#$B2#$E9
      + #$BF#$B4#$C6#$E4#$D6#$B5'; '#$B4#$F8#$BC#$FD#$CD#$B7#$B5#$C4#$C0#$B8#$D3
      + #$C3#$BC#$FD#$CD#$B7#$B8#$FC#$B8#$C4#$A1#$A3#$D3#$EF#$D1#$D4#$BD#$AB#$D0
      + #$B4#$C8#$EB' CONFIG.SYS '#$B5#$C4' SET LANGUAGE='#$A1#$A3,
      #$BE#$C6#$C0#$CC#$C4#$DC#$C0#$CC#$B3#$AA' '#$C1#$A6#$B8#$F1#$C0#$BB' '#$B0
      + #$ED#$B8#$A3#$B8#$E9' '#$B0#$AA#$C0#$CC' '#$BA#$B8#$C0#$D4#$B4#$CF#$B4#$D9
      + '. '#$C8#$AD#$BB#$EC#$C7#$A5#$B0#$A1' '#$C0#$D6#$B4#$C2' '#$C4#$AD#$C0#$BA
      + ' '#$C8#$AD#$BB#$EC#$C7#$A5#$B7#$CE' '#$B9#$D9#$B2#$DF#$B4#$CF#$B4#$D9'. '#$BE
      + #$F0#$BE#$EE#$B4#$C2' CONFIG.SYS '#$C0#$C7' SET LANGUAGE= '#$B0#$A1' '#$B5
      + #$CB#$B4#$CF#$B4#$D9'.',
      #$82#$EB#$A1#$A5#$E0#$A8#$E2#$A5' '#$A7#$AD#$A0#$E7#$AE#$AA' '#$A8#$AB#$A8
      + ' '#$AD#$A0#$A7#$A2#$A0#$AD#$A8#$A5' '#$AF#$A0#$E0#$A0#$AC#$A5#$E2#$E0#$A0
      + ', '#$E7#$E2#$AE#$A1#$EB' '#$E3#$A2#$A8#$A4#$A5#$E2#$EC' '#$A5#$A3#$AE' '#$A7
      + #$AD#$A0#$E7#$A5#$AD#$A8#$EF'; '#$AF#$AE#$AB#$EF' '#$E1#$AE' '#$E1#$E2#$E0
      + #$A5#$AB#$AA#$A0#$AC#$A8' '#$AC#$A5#$AD#$EF#$EE#$E2#$E1#$EF' '#$E1#$E2#$E0
      + #$A5#$AB#$AA#$A0#$AC#$A8'. '#$9F#$A7#$EB#$AA' '#$A7#$A0#$AF#$A8#$E1#$EB
      + #$A2#$A0#$A5#$E2#$E1#$EF' '#$AA#$A0#$AA' SET LANGUAGE= '#$A2' CONFIG.SYS.',
      '.CONFIG.SYS '#$F6#$E1' =SET LANGUAGE '#$C9#$F7#$E4#$E4#$C7' '#$AE#$C8#$D5
      + #$CA' .'#$EF#$F4#$D3#$99#$A8#$C8' '#$EF#$F4#$D3#$99#$C7' '#$AA#$C7#$D0' '#$FB
      + #$E8#$E2#$CD#$E4#$C7' '#$D1#$EA#$F7#$CA#$CA#$E8' '#$AC#$F3#$E5#$EA#$E2' '#$C9
      + #$EA#$C4#$D1#$E4' '#$F3#$E6#$C7#$E8#$E6#$D9' '#$E8#$C3' '#$D1#$A8#$EA#$CE
      + #$E4#$C7' '#$D2#$E5#$D1' '#$D1#$CA#$CE#$C7,
      'Selecta'#$EE'i pictograma sau titlul unei op'#$EE'iuni pentru a vedea valorile ei; c'#$83
      + 'mpurile cu s'#$C7'ge'#$EE'i se schimb'#$C7' cu s'#$C7'ge'#$EE'ile. Limba devine SET LANGUAGE= '#$8C
      + 'n CONFIG.SYS.',
      'Selecione o '#$A1'cone ou o t'#$A1'tulo de uma op'#$87#$C6'o para ver os seus valores; os campos com setas mudam com as setas. O idioma passa a SET LANGUAGE= no CONFIG.SYS.',
      'V'#$84'lj ikonen eller rubriken f'#$94'r ett val f'#$94'r att se dess v'#$84
      + 'rden; f'#$84'lten med pilar '#$84'ndras med pilarna. Spr'#$86'ket blir SET LANGUAGE= i CONFIG.SYS.',
      'V'#$91'lg ikonet eller titlen p'#$86' et valg for at se dets v'#$91'rdier; felterne med pile '#$91
      + 'ndres med pilene. Sproget bliver til SET LANGUAGE= i CONFIG.SYS.');
    Exit;
  End;
  If E = 'OS/2-0 is installed on an HPFS (07h) primary partition. The first 4 MB of the disk stay free for the boot area (OS2LDR, OS2KRNL, HPFS.IFS).' Then
  Begin
    CjkText := CjkPick(Lg, R,
      'OS/2-0 '#$82#$CD' HPFS (07h) '#$8A#$EE#$96'{'#$8B#$E6#$89#$E6#$82#$C9#$83
      + 'C'#$83#$93#$83'X'#$83'g'#$81'['#$83#$8B#$82#$B3#$82#$EA#$82#$DC#$82#$B7
      + #$81'B'#$83'f'#$83'B'#$83'X'#$83'N'#$82#$CC#$90#$E6#$93#$AA' 4 MB '#$82
      + #$CD#$83'u'#$81'['#$83'g'#$97#$CC#$88#$E6' (OS2LDR, OS2KRNL, HPFS.IFS) '#$97
      + 'p'#$82#$C9#$8B#$F3#$82#$AF#$82#$C4#$82#$A8#$82#$AB#$82#$DC#$82#$B7#$81
      + 'B',
      'OS/2-0 '#$B0#$B2#$D7#$B0#$D4#$DA' HPFS (07h) '#$D6#$F7#$B7#$D6#$C7#$F8
      + #$C9#$CF#$A1#$A3#$B4#$C5#$C5#$CC#$BF#$AA#$CD#$B7' 4 MB '#$C1#$F4#$D7#$F7
      + #$D2#$FD#$B5#$BC#$C7#$F8' (OS2LDR, OS2KRNL, HPFS.IFS)'#$A1#$A3,
      'OS/2-0 '#$C0#$BA' HPFS (07h) '#$B1#$E2#$BA#$BB' '#$C6#$C4#$C6#$BC#$BC#$C7
      + #$BF#$A1' '#$BC#$B3#$C4#$A1#$B5#$CB#$B4#$CF#$B4#$D9'. '#$B5#$F0#$BD#$BA
      + #$C5#$A9' '#$BE#$D5' 4 MB '#$B4#$C2' '#$BA#$CE#$C6#$AE' '#$BF#$B5#$BF#$AA
      + ' (OS2LDR, OS2KRNL, HPFS.IFS) '#$C0#$B8#$B7#$CE' '#$BA#$F1#$BF#$F6' '#$B5
      + #$D3#$B4#$CF#$B4#$D9'.',
      'OS/2-0 '#$E3#$E1#$E2#$A0#$AD#$A0#$A2#$AB#$A8#$A2#$A0#$A5#$E2#$E1#$EF' '#$A2
      + ' '#$AE#$E1#$AD#$AE#$A2#$AD#$AE#$A9' '#$E0#$A0#$A7#$A4#$A5#$AB' HPFS (07h). '#$8F
      + #$A5#$E0#$A2#$EB#$A5' 4 '#$8C#$81' '#$A4#$A8#$E1#$AA#$A0' '#$AE#$E1#$E2
      + #$A0#$EE#$E2#$E1#$EF' '#$E1#$A2#$AE#$A1#$AE#$A4#$AD#$EB#$AC#$A8' '#$A4#$AB
      + #$EF' '#$A7#$A0#$A3#$E0#$E3#$A7#$AE#$E7#$AD#$AE#$A9' '#$AE#$A1#$AB#$A0#$E1
      + #$E2#$A8' (OS2LDR, OS2KRNL, HPFS.IFS).',
      '.(HPFS.IFS '#$AC'OS2KRNL '#$AC'OS2LDR) '#$DF#$9E#$E2#$9D#$C7' '#$C9#$E2
      + #$D7#$E6#$E5#$E4' '#$C9#$D1#$CD' '#$BE#$D1#$E2#$E4#$C7' '#$F2#$E5' 4 MB '#$FB
      + #$E8#$C3' '#$F5#$E2#$C8#$CA' .(HPFS (07h '#$F6#$D3#$A8#$D3#$C3' '#$EF#$D3
      + #$E2' '#$F5#$E4#$D9' OS/2-0 '#$AA#$C8#$CB#$EA,
      'OS/2-0 se instaleaz'#$C7' pe o parti'#$EE'ie primar'#$C7' HPFS (07h). Primii 4 MB ai discului r'#$C7
      + 'm'#$83'n liberi pentru zona de pornire (OS2LDR, OS2KRNL, HPFS.IFS).',
      'O OS/2-0 '#$82' instalado numa parti'#$87#$C6'o prim'#$A0'ria HPFS (07h). Os primeiros 4 MB do disco ficam livres para a '#$A0
      + 'rea de arranque (OS2LDR, OS2KRNL, HPFS.IFS).',
      'OS/2-0 installeras p'#$86' en prim'#$84'r HPFS-partition (07h). De f'#$94
      + 'rsta 4 MB av disken f'#$94'rblir lediga f'#$94'r startomr'#$86'det (OS2LDR, OS2KRNL, HPFS.IFS).',
      'OS/2-0 installeres p'#$86' en prim'#$91'r HPFS-partition (07h). De f'#$9B
      + 'rste 4 MB af disken forbliver ledige til startomr'#$86'det (OS2LDR, OS2KRNL, HPFS.IFS).');
    Exit;
  End;
  If E = 'HPFS, the OS/2 file system, is the default. NTFS makes it easier to share files with Windows and Linux; OS/2-0 starts from either. Do not format: reinstall and keep the files.' Then
  Begin
    CjkText := CjkPick(Lg, R,
      #$8F#$C8#$97#$AA#$8E#$9E#$82#$CD' OS/2 '#$82#$CC#$83't'#$83'@'#$83'C'#$83
      + #$8B#$81'E'#$83'V'#$83'X'#$83'e'#$83#$80' HPFS '#$82#$C5#$82#$B7#$81'BNTFS '#$82
      + #$CD' Windows '#$82#$E2' Linux '#$82#$C6#$83't'#$83'@'#$83'C'#$83#$8B#$82
      + #$F0#$8B#$A4#$97'p'#$82#$B5#$82#$E2#$82#$B7#$82#$AD#$82#$C8#$82#$E8#$82
      + #$DC#$82#$B7#$81'B'#$82#$C7#$82#$BF#$82#$E7#$82#$A9#$82#$E7#$82#$C5#$82
      + #$E0#$8B'N'#$93#$AE#$82#$C5#$82#$AB#$82#$DC#$82#$B7#$81'B'#$83't'#$83'H'#$81
      + '['#$83'}'#$83'b'#$83'g'#$82#$B5#$82#$C8#$82#$A2': '#$83't'#$83'@'#$83'C'#$83
      + #$8B#$82#$F0#$8E'c'#$82#$B5#$82#$C4#$8D#$C4#$83'C'#$83#$93#$83'X'#$83'g'#$81
      + '['#$83#$8B#$81'B',
      #$C4#$AC#$C8#$CF#$CA#$B9#$D3#$C3' OS/2 '#$CE#$C4#$BC#$FE#$CF#$B5#$CD#$B3
      + ' HPFS'#$A1#$A3'NTFS '#$B1#$E3#$D3#$DA#$D3#$EB' Windows '#$BA#$CD' Linux '#$B9
      + #$B2#$CF#$ED#$CE#$C4#$BC#$FE'; '#$C1#$BD#$D5#$DF#$B6#$BC#$BF#$C9#$C6#$F4
      + #$B6#$AF' OS/2-0'#$A1#$A3#$B2#$BB#$B8#$F1#$CA#$BD#$BB#$AF': '#$D6#$D8#$D0
      + #$C2#$B0#$B2#$D7#$B0#$B2#$A2#$B1#$A3#$C1#$F4#$CE#$C4#$BC#$FE#$A1#$A3,
      #$B1#$E2#$BA#$BB#$C0#$BA' OS/2 '#$C6#$C4#$C0#$CF' '#$BD#$C3#$BD#$BA#$C5
      + #$DB#$C0#$CE' HPFS '#$C0#$D4#$B4#$CF#$B4#$D9'. NTFS '#$B4#$C2' Windows, Linux '#$BF
      + #$CD' '#$C6#$C4#$C0#$CF#$C0#$BB' '#$B3#$AA#$B4#$A9#$B1#$E2' '#$BD#$B1#$BD
      + #$C0#$B4#$CF#$B4#$D9'. '#$B5#$D1' '#$B4#$D9' '#$BD#$C3#$B5#$BF#$B5#$CB#$B4
      + #$CF#$B4#$D9'. '#$C6#$F7#$B8#$CB#$C7#$CF#$C1#$F6' '#$BE#$CA#$C0#$BD': '#$C6
      + #$C4#$C0#$CF#$C0#$BB' '#$B5#$CE#$B0#$ED' '#$B4#$D9#$BD#$C3' '#$BC#$B3#$C4
      + #$A1'.',
      #$8F#$AE' '#$E3#$AC#$AE#$AB#$E7#$A0#$AD#$A8#$EE' '#$A8#$E1#$AF#$AE#$AB#$EC
      + #$A7#$E3#$A5#$E2#$E1#$EF' HPFS, '#$E4#$A0#$A9#$AB#$AE#$A2#$A0#$EF' '#$E1
      + #$A8#$E1#$E2#$A5#$AC#$A0' OS/2. NTFS '#$E3#$AF#$E0#$AE#$E9#$A0#$A5#$E2' '#$AE
      + #$A1#$AC#$A5#$AD' '#$E4#$A0#$A9#$AB#$A0#$AC#$A8' '#$E1' Windows '#$A8' Linux; OS/2-0 '#$A7
      + #$A0#$AF#$E3#$E1#$AA#$A0#$A5#$E2#$E1#$EF' '#$E1' '#$AE#$A1#$A5#$A8#$E5'. '#$8D
      + #$A5' '#$E4#$AE#$E0#$AC#$A0#$E2#$A8#$E0#$AE#$A2#$A0#$E2#$EC': '#$AF#$A5
      + #$E0#$A5#$E3#$E1#$E2#$A0#$AD#$AE#$A2#$AA#$A0' '#$E1' '#$E1#$AE#$E5#$E0#$A0
      + #$AD#$A5#$AD#$A8#$A5#$AC' '#$E4#$A0#$A9#$AB#$AE#$A2'.',
      '.'#$AA#$A8#$E1#$E4#$E5#$E4#$C7' '#$F5#$E4#$D9' '#$C1#$A8#$E2#$C8#$9D#$C7
      + ' '#$C5#$E5' '#$AA#$EA#$C8#$CB#$CA#$E4#$C7' '#$C9#$CF#$A8#$D9#$C7' :'#$C9
      + #$C6#$EA#$F4#$CA' '#$F2#$E8#$CF#$C8' .'#$A8#$E5#$F4#$E6#$E5' '#$FD#$C3' '#$F2
      + #$E5' OS/2-0 '#$C3#$CF#$C8#$EA#$E8' '#$AC'Linux '#$E8' Windows '#$C5#$E5
      + ' '#$AA#$A8#$E1#$E4#$E5#$E4#$C7' '#$C9#$E3#$D1#$A8#$D4#$E5' NTFS '#$FB#$F4
      + #$D3#$EA' .'#$F6#$D6#$C7#$D1#$CA#$E1#$9D#$C7' '#$E8#$E7' '#$AC'OS/2 '#$AA
      + #$A8#$E1#$E4#$E5' '#$EF#$A8#$D8#$E6' '#$AC'HPFS',
      'HPFS, sistemul de fi'#$AD'iere OS/2, este implicit. NTFS u'#$AD'ureaz'#$C7
      + ' partajarea fi'#$AD'ierelor cu Windows '#$AD'i Linux; OS/2-0 porne'#$AD
      + 'te de pe oricare. F'#$C7'r'#$C7' formatare: reinstalare cu p'#$C7'strarea fi'#$AD
      + 'ierelor.',
      'O HPFS, o sistema de ficheiros do OS/2, '#$82' a op'#$87#$C6'o predefinida. O NTFS facilita a partilha de ficheiros com Windows e Linux; o OS/2-0 arranca de ambos. N'#$C6
      + 'o formatar: reinstalar e manter os ficheiros.',
      'HPFS, filsystemet i OS/2, '#$84'r standard. NTFS g'#$94'r det l'#$84'ttare att dela filer med Windows och Linux; OS/2-0 startar fr'#$86
      + 'n b'#$86'da. Formatera inte: installera om och beh'#$86'll filerna.',
      'HPFS, filsystemet i OS/2, er standard. NTFS g'#$9B'r det lettere at dele filer med Windows og Linux; OS/2-0 starter fra begge. Formater ikke: geninstaller, og behold filerne.');
    Exit;
  End;
  If E = 'Use the mouse, or Tab and Enter.' Then
  Begin
    CjkText := CjkPick(Lg, R,
      #$83'}'#$83'E'#$83'X'#$81'A'#$82#$DC#$82#$BD#$82#$CD' Tab '#$82#$C6' Enter '#$82
      + #$F0#$8E'g'#$82#$C1#$82#$C4#$82#$AD#$82#$BE#$82#$B3#$82#$A2#$81'B',
      #$C7#$EB#$CA#$B9#$D3#$C3#$CA#$F3#$B1#$EA#$A3#$AC#$BB#$F2' Tab '#$BA#$CD
      + ' Enter '#$BC#$FC#$A1#$A3,
      #$B8#$B6#$BF#$EC#$BD#$BA#$B3#$AA' Tab '#$B0#$FA' Enter '#$B8#$A6' '#$BB
      + #$E7#$BF#$EB#$C7#$CF#$BD#$CA#$BD#$C3#$BF#$C0'.',
      #$88#$E1#$AF#$AE#$AB#$EC#$A7#$E3#$A9#$E2#$A5' '#$AC#$EB#$E8#$EC' '#$A8#$AB
      + #$A8' Tab '#$A8' Enter.',
      '.Enter '#$E8' Tab '#$E8#$C3' '#$AC#$C9#$D1#$A5#$E1#$E4#$C7' '#$EF#$CF#$CE
      + #$CA#$D3#$C7,
      'Folosi'#$EE'i mouse-ul sau Tab '#$AD'i Enter.',
      'Utilize o rato, ou Tab e Enter.',
      'Anv'#$84'nd musen eller Tabb och Retur.',
      'Brug musen eller Tab og Enter.');
    Exit;
  End;
  If E = 'Exit the installation and restart the computer?' Then
  Begin
    CjkText := CjkPick(Lg, R,
      #$83'C'#$83#$93#$83'X'#$83'g'#$81'['#$83#$8B#$82#$F0#$8F'I'#$97#$B9#$82
      + #$B5#$82#$C4#$83'R'#$83#$93#$83's'#$83#$85#$81'['#$83'^'#$81'['#$82#$F0
      + #$8D#$C4#$8E'n'#$93#$AE#$82#$B5#$82#$DC#$82#$B7#$82#$A9'?',
      #$CD#$CB#$B3#$F6#$B0#$B2#$D7#$B0#$B2#$A2#$D6#$D8#$D0#$C2#$C6#$F4#$B6#$AF
      + #$BC#$C6#$CB#$E3#$BB#$FA#$C2#$F0'?',
      #$BC#$B3#$C4#$A1#$B8#$A6' '#$B3#$A1#$B3#$BB#$B0#$ED' '#$C4#$C4#$C7#$BB#$C5
      + #$CD#$B8#$A6' '#$B4#$D9#$BD#$C3' '#$BD#$C3#$C0#$DB#$C7#$CF#$BD#$C3#$B0#$DA
      + #$BD#$C0#$B4#$CF#$B1#$EE'?',
      #$8F#$E0#$A5#$E0#$A2#$A0#$E2#$EC' '#$E3#$E1#$E2#$A0#$AD#$AE#$A2#$AA#$E3
      + ' '#$A8' '#$AF#$A5#$E0#$A5#$A7#$A0#$A3#$E0#$E3#$A7#$A8#$E2#$EC' '#$AA#$AE
      + #$AC#$AF#$EC#$EE#$E2#$A5#$E0'?',
      #$BF#$A9#$E8#$D3#$A8#$CD#$E4#$C7' '#$FB#$EA#$F7#$D4#$CA' '#$C9#$CF#$A8#$D9
      + #$C7#$E8' '#$AA#$EA#$C8#$CB#$CA#$E4#$C7' '#$F2#$E5' '#$AD#$E8#$D1#$CE#$E4
      + #$C7' '#$CF#$EA#$D1#$CA' '#$FB#$E7,
      'Ie'#$AD'i'#$EE'i din instalare '#$AD'i reporni'#$EE'i computerul?',
      'Sair da instala'#$87#$C6'o e reiniciar o computador?',
      'Avsluta installationen och starta om datorn?',
      'Afslut installationen, og genstart computeren?');
    Exit;
  End;
  If E = 'Format the partition? All its data will be lost.' Then
  Begin
    CjkText := CjkPick(Lg, R,
      #$8B#$E6#$89#$E6#$82#$F0#$83't'#$83'H'#$81'['#$83'}'#$83'b'#$83'g'#$82#$B5
      + #$82#$DC#$82#$B7#$82#$A9'? '#$83'f'#$81'['#$83'^'#$82#$CD#$82#$B7#$82#$D7
      + #$82#$C4#$8E#$B8#$82#$ED#$82#$EA#$82#$DC#$82#$B7#$81'B',
      #$B8#$F1#$CA#$BD#$BB#$AF#$B4#$CB#$B7#$D6#$C7#$F8#$C2#$F0'? '#$C6#$E4#$D6
      + #$D0#$CB#$F9#$D3#$D0#$CA#$FD#$BE#$DD#$B6#$BC#$BD#$AB#$B6#$AA#$CA#$A7#$A1
      + #$A3,
      #$C6#$C4#$C6#$BC#$BC#$C7#$C0#$BB' '#$C6#$F7#$B8#$CB#$C7#$CF#$BD#$C3#$B0
      + #$DA#$BD#$C0#$B4#$CF#$B1#$EE'? '#$B8#$F0#$B5#$E7' '#$B5#$A5#$C0#$CC#$C5
      + #$CD#$B0#$A1' '#$BE#$F8#$BE#$EE#$C1#$FD#$B4#$CF#$B4#$D9'.',
      #$94#$AE#$E0#$AC#$A0#$E2#$A8#$E0#$AE#$A2#$A0#$E2#$EC' '#$E0#$A0#$A7#$A4
      + #$A5#$AB'? '#$82#$E1#$A5' '#$A5#$A3#$AE' '#$A4#$A0#$AD#$AD#$EB#$A5' '#$A1
      + #$E3#$A4#$E3#$E2' '#$AF#$AE#$E2#$A5#$E0#$EF#$AD#$EB'.',
      '.'#$F3#$CA#$A8#$E6#$A8#$EA#$C8' '#$FB#$E3' '#$CF#$E2#$E1#$CA#$D3' '#$BF
      + #$EF#$D3#$E2#$E4#$C7' '#$C9#$C6#$EA#$F4#$CA' '#$CF#$EA#$D1#$CA' '#$FB#$E7,
      'Formata'#$EE'i parti'#$EE'ia? Toate datele ei se vor pierde.',
      'Formatar a parti'#$87#$C6'o? Todos os seus dados ser'#$C6'o perdidos.',
      'Formatera partitionen? Alla dess data g'#$86'r f'#$94'rlorade.',
      'Formater partitionen? Alle dens data g'#$86'r tabt.');
    Exit;
  End;
  If E = 'Formatting, please wait...' Then
  Begin
    CjkText := CjkPick(Lg, R,
      #$83't'#$83'H'#$81'['#$83'}'#$83'b'#$83'g'#$92#$86#$82#$C5#$82#$B7#$81'B'#$82
      + #$A8#$91#$D2#$82#$BF#$82#$AD#$82#$BE#$82#$B3#$82#$A2'...',
      #$D5#$FD#$D4#$DA#$B8#$F1#$CA#$BD#$BB#$AF#$A3#$AC#$C7#$EB#$C9#$D4#$BA#$F2
      + '...',
      #$C6#$F7#$B8#$CB' '#$C1#$DF#$C0#$D4#$B4#$CF#$B4#$D9'. '#$C0#$E1#$BD#$C3
      + ' '#$B1#$E2#$B4#$D9#$B8#$AE#$BD#$CA#$BD#$C3#$BF#$C0'...',
      #$94#$AE#$E0#$AC#$A0#$E2#$A8#$E0#$AE#$A2#$A0#$AD#$A8#$A5', '#$AF#$AE#$A4
      + #$AE#$A6#$A4#$A8#$E2#$A5'...',
      '...'#$D1#$A8#$D8#$CA#$E6#$9D#$C7' '#$F5#$CC#$D1#$EA' '#$AC#$C9#$C6#$EA
      + #$F4#$CA#$E4#$C7' '#$D1#$A8#$CC,
      'Formatare, a'#$AD'tepta'#$EE'i...',
      'A formatar, aguarde...',
      'Formaterar, v'#$84'nta...',
      'Formaterer, vent...');
    Exit;
  End;
  If (Length(E) > 65) And (Copy(E, 1, 37) = 'The hard disk now starts OS/2-0: the ') And (Copy(E, Length(E) - 27, 28) = ' partition will be drive C:.') Then
  Begin
    V := Copy(E, 38, Length(E) - 65);
    CjkText := CjkPick(Lg, R,
      #$82#$B1#$82#$EA#$82#$C5#$83'n'#$81'['#$83'h'#$83'f'#$83'B'#$83'X'#$83'N'#$82
      + #$A9#$82#$E7' OS/2-0 '#$82#$AA#$8B'N'#$93#$AE#$82#$B5#$82#$DC#$82#$B7#$81
      + 'B% '#$8B#$E6#$89#$E6#$82#$AA#$83'h'#$83#$89#$83'C'#$83'u C: '#$82#$C9#$82
      + #$C8#$82#$E8#$82#$DC#$82#$B7#$81'B',
      #$CF#$D6#$D4#$DA#$D3#$B2#$C5#$CC#$BD#$AB#$C6#$F4#$B6#$AF' OS/2-0: % '#$B7
      + #$D6#$C7#$F8#$BD#$AB#$B3#$C9#$CE#$AA#$C7#$FD#$B6#$AF#$C6#$F7' C:'#$A1#$A3,
      #$C0#$CC#$C1#$A6' '#$C7#$CF#$B5#$E5' '#$B5#$F0#$BD#$BA#$C5#$A9#$BF#$A1#$BC
      + #$AD' OS/2-0 '#$C0#$CC' '#$BD#$C3#$B5#$BF#$B5#$CB#$B4#$CF#$B4#$D9'. % '#$C6
      + #$C4#$C6#$BC#$BC#$C7#$C0#$CC' '#$B5#$E5#$B6#$F3#$C0#$CC#$BA#$EA' C: '#$B0
      + #$A1' '#$B5#$CB#$B4#$CF#$B4#$D9'.',
      #$92#$A5#$AF#$A5#$E0#$EC' OS/2-0 '#$A7#$A0#$AF#$E3#$E1#$AA#$A0#$A5#$E2#$E1
      + #$EF' '#$E1' '#$A6#$A5#$E1#$E2#$AA#$AE#$A3#$AE' '#$A4#$A8#$E1#$AA#$A0': '#$E0
      + #$A0#$A7#$A4#$A5#$AB' % '#$E1#$E2#$A0#$AD#$A5#$E2' '#$A4#$A8#$E1#$AA#$AE
      + #$AC' C:.',
      '.:C '#$FC#$D1#$CD#$E5#$E4#$C7' % '#$EF#$D3#$E2#$E4#$C7' '#$AE#$C8#$D5#$EA
      + #$D3' :'#$A9#$E4#$D5#$E4#$C7' '#$BE#$D1#$E2#$E4#$C7' '#$F2#$E5' '#$F2#$F9
      + #$C7' OS/2-0 '#$C3#$CF#$C8#$EA,
      'Discul dur porne'#$AD'te acum OS/2-0: parti'#$EE'ia % va fi unitatea C:.',
      'O disco r'#$A1'gido arranca agora o OS/2-0: a parti'#$87#$C6'o % ser'#$A0
      + ' a unidade C:.',
      'H'#$86'rddisken startar nu OS/2-0: partitionen % blir enhet C:.',
      'Harddisken starter nu OS/2-0: partitionen % bliver drev C:.');
    P := Pos('%', R);
    If P > 0 Then R := Copy(R, 1, P - 1) + V + Copy(R, P + 1, 255);
    Exit;
  End;
  If (Length(E) > 131) And (Copy(E, 1, 69) = 'Remove the CD-ROM from the drive, then select Restart. The language (') And (Copy(E, Length(E) - 61, 62) = ') and the other settings can be changed later in System Setup.') Then
  Begin
    V := Copy(E, 70, Length(E) - 131);
    CjkText := CjkPick(Lg, R,
      'CD-ROM '#$82#$F0#$8E#$E6#$82#$E8#$8F'o'#$82#$B5#$82#$C4#$82#$A9#$82#$E7
      + #$81'u'#$8D#$C4#$8E'n'#$93#$AE#$81'v'#$82#$F0#$91'I'#$91#$F0#$82#$B5#$82
      + #$C4#$82#$AD#$82#$BE#$82#$B3#$82#$A2#$81'B'#$8C#$BE#$8C#$EA' (%) '#$82#$C8
      + #$82#$C7#$82#$CC#$90#$DD#$92#$E8#$82#$CD#$8C#$E3#$82#$C5#$83'V'#$83'X'#$83
      + 'e'#$83#$80#$90#$DD#$92#$E8#$82#$C5#$95#$CF#$8D'X'#$82#$C5#$82#$AB#$82#$DC
      + #$82#$B7#$81'B',
      #$C7#$EB#$C8#$A1#$B3#$F6' CD-ROM'#$A3#$AC#$C8#$BB#$BA#$F3#$D1#$A1#$D4#$F1
      + #$A1#$B0#$D6#$D8#$D0#$C2#$C6#$F4#$B6#$AF#$A1#$B1#$A1#$A3#$D3#$EF#$D1#$D4
      + ' (%) '#$BA#$CD#$C6#$E4#$CB#$FB#$C9#$E8#$D6#$C3#$D2#$D4#$BA#$F3#$BF#$C9
      + #$D4#$DA#$CF#$B5#$CD#$B3#$C9#$E8#$D6#$C3#$D6#$D0#$B8#$FC#$B8#$C4#$A1#$A3,
      'CD-ROM '#$C0#$BB' '#$B2#$A8#$B3#$BD' '#$B5#$DA' '#$B4#$D9#$BD#$C3' '#$BD
      + #$C3#$C0#$DB#$C0#$BB' '#$BC#$B1#$C5#$C3#$C7#$CF#$BD#$CA#$BD#$C3#$BF#$C0
      + '. '#$BE#$F0#$BE#$EE' (%) '#$BF#$CD' '#$B4#$D9#$B8#$A5' '#$BC#$B3#$C1#$A4
      + #$C0#$BA' '#$B3#$AA#$C1#$DF#$BF#$A1' '#$BD#$C3#$BD#$BA#$C5#$DB' '#$BC#$B3
      + #$C1#$A4#$BF#$A1#$BC#$AD' '#$B9#$D9#$B2#$DC' '#$BC#$F6' '#$C0#$D6#$BD#$C0
      + #$B4#$CF#$B4#$D9'.',
      #$88#$A7#$A2#$AB#$A5#$AA#$A8#$E2#$A5' '#$AA#$AE#$AC#$AF#$A0#$AA#$E2'-'#$A4
      + #$A8#$E1#$AA' '#$A8#$A7' '#$A4#$A8#$E1#$AA#$AE#$A2#$AE#$A4#$A0' '#$A8' '#$A2
      + #$EB#$A1#$A5#$E0#$A8#$E2#$A5' '#$8F#$A5#$E0#$A5#$A7#$A0#$A3#$E0#$E3#$A7
      + #$A8#$E2#$EC'. '#$9F#$A7#$EB#$AA' (%) '#$A8' '#$A4#$E0#$E3#$A3#$A8#$A5' '#$AF
      + #$A0#$E0#$A0#$AC#$A5#$E2#$E0#$EB' '#$AC#$AE#$A6#$AD#$AE' '#$A8#$A7#$AC#$A5
      + #$AD#$A8#$E2#$EC' '#$AF#$AE#$A7#$A6#$A5' '#$A2' '#$8D#$A0#$E1#$E2#$E0#$AE
      + #$A9#$AA#$A5' '#$E1#$A8#$E1#$E2#$A5#$AC#$EB'.',
      '.'#$EF#$A8#$D8#$E6#$E4#$C7' '#$F2#$EA#$E8#$E3#$CA' '#$F6#$E1' '#$A8#$E2
      + #$CD#$9D' '#$E9#$D1#$CE#$99#$C7' '#$AA#$C7#$CF#$C7#$CF#$D9#$9D#$C7#$E8' (%) '#$C9
      + #$F7#$E4#$E4#$C7' '#$D1#$EA#$EA#$F7#$CA' '#$F2#$E3#$E5#$EA' .'#$FB#$EA#$F7
      + #$D4#$CA#$E4#$C7' '#$C9#$CF#$A8#$D9#$C7' '#$D1#$CA#$CE#$C7' '#$EF#$CB' '#$FC
      + #$D1#$CD#$E5#$E4#$C7' '#$F2#$E5' '#$D7#$E8#$F7#$D6#$E5#$E4#$C7' '#$BE#$D1
      + #$E2#$E4#$C7' '#$AD#$D1#$CE#$C3,
      'Scoate'#$EE'i CD-ROM-ul din unitate, apoi selecta'#$EE'i Reporne'#$AD'te. Limba (%) '#$AD
      + 'i celelalte set'#$C7'ri pot fi modificate ulterior '#$8C'n Configurare sistem.',
      'Retire o CD-ROM da unidade e selecione Reiniciar. O idioma (%) e as outras defini'#$87
      + #$E4'es podem ser alterados mais tarde na Configura'#$87#$C6'o do sistema.',
      'Ta ut cd-skivan ur enheten och v'#$84'lj Starta om. Spr'#$86'ket (%) och de andra inst'#$84
      + 'llningarna kan '#$84'ndras senare i Systeminst'#$84'llningar.',
      'Tag cd-rom'#39'en ud af drevet, og v'#$91'lg Genstart. Sproget (%) og de andre indstillinger kan '#$91
      + 'ndres senere i Systemops'#$91'tning.');
    P := Pos('%', R);
    If P > 0 Then R := Copy(R, 1, P - 1) + V + Copy(R, P + 1, 255);
    Exit;
  End;
End;
{ --- fin des textes CJK --- }

{ texte de l'assistant : francais, anglais, allemand, espagnol, italien,
  albanais ; portugais, suedois, danois, japonais, chinois, coreen, russe,
  arabe et roumain (CjkText, a partir du texte anglais) }
Function L(F, E, G, S, I, A : String) : String;
Var R : String;
Begin
  Case Lang Of
    0 : L := F;
    2 : L := G;
    3 : L := S;
    4 : L := I;
    5 : L := A;
    { portugais, suedois, danois (page 850) et langues de CjkText : par le
      texte anglais (TOOLS/MKCJKTX.PY) }
    6, 7, 8, 9, 10, 11, 12, 13, 14 : If CjkText(Lang, E, R) Then L := R Else L := E;
  Else
    L := E;
  End;
End;

{ page de codes de l'affichage : 932 japonais, 1381 chinois, 949 coreen,
  866 russe (cyrillique), 864 arabe, 852 roumain, sinon 850 }
Function LangCp(N : LongInt) : LongInt;
Begin
  Case N Of
    9 : LangCp := 932;
    10 : LangCp := 1381;
    11 : LangCp := 949;
    12 : LangCp := 866;
    13 : LangCp := 864;
    14 : LangCp := 852;
  Else
    LangCp := 850;
  End;
End;

{ premier octet d'un caractere a double octet dans la langue affichee }
Function DbLead(B : LongInt) : Boolean;
Begin
  If Lang = 9 Then DbLead := ((B >= $81) And (B <= $9F)) Or ((B >= $E0) And (B <= $FC))
  Else If (Lang = 10) Or (Lang = 11) Then DbLead := (B >= $A1) And (B <= $FE)
  Else DbLead := False;
End;

{ ponctuation qui ne commence pas une ligne (regle japonaise et chinoise
  du kinsoku) : le caractere qui la precede passe avec elle a la ligne
  suivante. B1, B2 : octets du caractere (B2 = 0 : un octet) }
Function NoStart(B1, B2 : LongInt) : Boolean;
Var C : LongInt;
Begin
  If B2 = 0 Then
  Begin
    NoStart := (B1 = Ord('.')) Or (B1 = Ord(',')) Or (B1 = Ord(')')) Or (B1 = Ord(':')) Or
               (B1 = Ord(';')) Or (B1 = Ord('!')) Or (B1 = Ord('?'));
    Exit;
  End;
  C := B1 * 256 + B2;
  If Lang = 9 Then
    Case C Of
      $8141, $8142, $8143, $8144, $8146, $8147, $8148, $8149, $815B, $816A, $8176, $8178,
      $829F, $82A1, $82A3, $82A5, $82A7, $82C1, $82E1, $82E3, $82E5, $8340, $8342, $8344,
      $8346, $8348, $8362, $8383, $8385, $8387 : NoStart := True;
    Else
      NoStart := False;
    End
  Else If Lang = 10 Then
    Case C Of
      $A1A2, $A1A3, $A1B1, $A1B9, $A1BB, $A3A1, $A3A9, $A3AC, $A3AE, $A3BA, $A3BB, $A3BF : NoStart := True;
    Else
      NoStart := False;
    End
  Else NoStart := False;
End;

{ texte de la page 850 affiche en page a double octet : lettres
  accentuees remplacees par leur lettre de base (sinon prises pour des
  premiers octets) }
Function Dsp(S : String) : String;
Var J, C : LongInt;
Begin
  If Lang < 9 Then
  Begin
    Dsp := S;
    Exit;
  End;
  For J := 1 To Length(S) Do
  Begin
    C := Ord(S[J]);
    If C >= 128 Then
    Begin
      Case C Of
        $80, $87 : C := Ord('c');
        $81, $96, $97, $A3, $9A : C := Ord('u');
        $82, $88, $89, $8A, $90, $D2, $D3, $D4 : C := Ord('e');
        $83, $84, $85, $86, $A0, $8E, $8F, $B5, $B6, $B7, $C6, $C7 : C := Ord('a');
        $8B, $8C, $8D, $A1, $D6, $D7, $D8, $DE : C := Ord('i');
        $93, $94, $95, $A2, $99, $E0, $E2, $E3, $E4, $E5, $9B, $9D : C := Ord('o');
        $A4, $A5 : C := Ord('n');
        $E1 : C := Ord('s');
      Else
        C := Ord('?');
      End;
      S[J] := Chr(C);
    End;
  End;
  Dsp := S;
End;

{ valeur de LANGUAGE (CONFIG.SYS) : FR (defaut), EN, GR, SP, IT, ALB,
  PT, SE, DK, JP, CN, KR, RU, AR, RO ; sont aussi reconnus ES, DE, SQ,
  PRT, SWE, DNK, JPN, JA, ZH, CHN, ZHO, KO, KOR, RUS, ARA, ROU, RUM }
Function LangCode(N : LongInt) : String;
Begin
  Case N Of
    1 : LangCode := 'EN';
    2 : LangCode := 'GR';
    3 : LangCode := 'SP';
    4 : LangCode := 'IT';
    5 : LangCode := 'ALB';
    6 : LangCode := 'PT';
    7 : LangCode := 'SE';
    8 : LangCode := 'DK';
    9 : LangCode := 'JP';
    10 : LangCode := 'CN';
    11 : LangCode := 'KR';
    12 : LangCode := 'RU';
    13 : LangCode := 'AR';
    14 : LangCode := 'RO';
  Else
    LangCode := 'FR';
  End;
End;

Function LangOfCode(S : String) : LongInt;
Var K : LongInt;
Begin
  LangOfCode := 0;
  S := UpStr(S);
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
  For K := 0 To NLang - 1 Do
    If LangCode(K) = S Then LangOfCode := K;
End;

{ nom des trois langues asiatiques dans l'ecriture de la langue affichee
  (une seule page a double octet a la fois) : japonais, chinois, coreen }
Function CjkName(N : LongInt) : String;
Begin
  Case Lang * 16 + N Of
    9 * 16 + 9 : CjkName := #$93#$FA#$96#$7B#$8C#$EA;            { nihongo }
    9 * 16 + 10 : CjkName := #$92#$86#$8D#$91#$8C#$EA;           { chugokugo }
    9 * 16 + 11 : CjkName := #$8A#$D8#$8D#$91#$8C#$EA;           { kankokugo }
    10 * 16 + 9 : CjkName := #$C8#$D5#$D3#$EF;                   { riyu }
    10 * 16 + 10 : CjkName := #$D6#$D0#$CE#$C4;                  { zhongwen }
    10 * 16 + 11 : CjkName := #$BA#$AB#$D3#$EF;                  { hanyu }
    11 * 16 + 9 : CjkName := #$C0#$CF#$BA#$BB#$BE#$EE;           { ilboneo }
    11 * 16 + 10 : CjkName := #$C1#$DF#$B1#$B9#$BE#$EE;          { junggugeo }
    11 * 16 + 11 : CjkName := #$C7#$D1#$B1#$B9#$BE#$EE;          { hangugeo }
  Else
    CjkName := '';
  End;
End;

Function LangName(N : LongInt) : String;
Var R : String;
Begin
  { russe (page 866) et arabe (page 864, ordre visuel) dans leur ecriture
    quand la langue affichee est la leur }
  If (Lang = 12) And (N = 12) Then
  Begin
    LangName := #$90#$E3#$E1#$E1#$AA#$A8#$A9' (RU)';
    Exit;
  End;
  If (Lang = 13) And (N = 13) Then
  Begin
    LangName := '(AR) '#$C9#$EA#$C8#$D1#$EC#$E4#$C7;
    Exit;
  End;
  { roumain (page 852 : a circonflexe 83h, a breve C7h) }
  If (Lang = 14) And (N = 14) Then
  Begin
    LangName := 'Rom'#$83'n'#$C7' (RO)';
    Exit;
  End;
  If (Lang >= 9) And (Lang <= 11) And (N >= 9) And (N <= 11) Then
  Begin
    LangName := CjkName(N) + ' (' + LangCode(N) + ')';
    Exit;
  End;
  If Lang >= 9 Then
  Begin
    { noms latins sans accents (page a double octet) }
    Case N Of
      0 : R := 'Francais (FR)';
      3 : R := 'Espanol (SP)';
      6 : R := 'Portugues (PT)';
    Else
      R := '';
    End;
    LangName := R;
    If R <> '' Then Exit;
  End;
  Case N Of
    1 : LangName := 'English (EN)';
    2 : LangName := 'Deutsch (GR)';
    3 : LangName := 'Espa'#164'ol (SP)';
    4 : LangName := 'Italiano (IT)';
    5 : LangName := 'Shqip (ALB)';
    6 : LangName := 'Portugu'#136's (PT)';
    7 : LangName := 'Svenska (SE)';
    8 : LangName := 'Dansk (DK)';
    9 : LangName := 'Nihongo (JP)';
    10 : LangName := 'Zhongwen (CN)';
    11 : LangName := 'Hangugeo (KR)';
    12 : LangName := 'Russkiy (RU)';
    13 : LangName := 'Arabiya (AR)';
    14 : LangName := 'Romana (RO)';
  Else
    LangName := 'Fran'#135'ais (FR)';
  End;
End;

{ pays (code de pays de CONFIG.SYS) et clavier (disposition) par defaut
  de chaque langue : France, Etats-Unis, Allemagne, Espagne, Italie,
  Albanie }
Const
  NLang = 15;
  NCountry = 19;
  { Russie (007), pays arabes (785) et Roumanie (040) : clavier US English,
    KEYB n'a pas encore de disposition cyrillique, arabe ni roumaine }
  CountryName : Array[0..NCountry - 1] Of String[24] = ('France', 'United States', 'Deutschland', 'Espa'#164'a',
    'Italia', 'Shqip'#137'ria', 'Canada', 'Belgique', 'Suisse', 'United Kingdom', 'Portugal', 'Sverige', 'Danmark',
    'Nippon', 'Zhongguo', 'Hanguk', 'Rossiya', 'Al-Arabiya', 'Romania');
  CountryCode : Array[0..NCountry - 1] Of String[3] = ('033', '001', '049', '034', '039', '355', '002', '032',
    '041', '044', '351', '046', '045', '081', '086', '082', '007', '785', '040');
  KbdName : Array[0..NCountry - 1] Of String[24] = ('Fran'#135'ais', 'US English', 'Deutsch', 'Espa'#164'ol',
    'Italiano', 'Shqip', 'Canadien fran'#135'ais', 'Belge', 'Suisse romand', 'UK English', 'Portugu'#136's', 'Svenska',
    'Dansk', 'Nihongo', 'US English', 'US English', 'US English', 'US English', 'US English');
  KbdCode : Array[0..NCountry - 1] Of String[4] = ('FR', 'US', 'GR', 'SP', 'IT', 'AL', 'CF', 'BE', 'SF', 'UK', 'PO',
    'SV', 'DK', 'JP', 'US', 'US', 'US', 'US', 'US');
  KbdLayout : Array[0..NCountry - 1] Of String[4] = ('189', '103', '129', '172', '141', '452', '058', '120',
    '150f', '166', '163', '153', '159', '106', '103', '103', '103', '103', '103');
  DefCountry : Array[0..NLang - 1] Of LongInt = (0, 1, 2, 3, 4, 5, 10, 11, 12, 13, 14, 15, 16, 17, 18);
  { drapeaux des pays de la liste (16 x 11 points, une ligne par chaine,
    meme ordre que CountryName ; dessins de PMSHELL, carnet Pays) : K noir,
    W blanc, R rouge fonce, B bleu, b bleu fonce, Y jaune, G vert, g vert
    fonce, - transparent }
  FlagPix : Array[0..NCountry * 11 - 1] Of String[16] = (
    { FR } 'bbbbbWWWWWWRRRRR', 'bbbbbWWWWWWRRRRR', 'bbbbbWWWWWWRRRRR', 'bbbbbWWWWWWRRRRR', 'bbbbbWWWWWWRRRRR', 'bbbbbWWWWWWRRRRR', 'bbbbbWWWWWWRRRRR', 'bbbbbWWWWWWRRRRR', 'bbbbbWWWWWWRRRRR', 'bbbbbWWWWWWRRRRR', 'bbbbbWWWWWWRRRRR',
    { US } 'bbbbbbbRRRRRRRRR', 'bWbWbWbWWWWWWWWW', 'bbWbWbbRRRRRRRRR', 'bWbWbWbWWWWWWWWW', 'bbWbWbbRRRRRRRRR', 'bbbbbbbWWWWWWWWW', 'RRRRRRRRRRRRRRRR', 'WWWWWWWWWWWWWWWW', 'RRRRRRRRRRRRRRRR', 'WWWWWWWWWWWWWWWW', 'RRRRRRRRRRRRRRRR',
    { DE } 'KKKKKKKKKKKKKKKK', 'KKKKKKKKKKKKKKKK', 'KKKKKKKKKKKKKKKK', 'KKKKKKKKKKKKKKKK', 'RRRRRRRRRRRRRRRR', 'RRRRRRRRRRRRRRRR', 'RRRRRRRRRRRRRRRR', 'YYYYYYYYYYYYYYYY', 'YYYYYYYYYYYYYYYY', 'YYYYYYYYYYYYYYYY', 'YYYYYYYYYYYYYYYY',
    { ES } 'RRRRRRRRRRRRRRRR', 'RRRRRRRRRRRRRRRR', 'RRRRRRRRRRRRRRRR', 'YYYYYYYYYYYYYYYY', 'YYYYYYYYYYYYYYYY', 'YYYYYYYYYYYYYYYY', 'YYYYYYYYYYYYYYYY', 'YYYYYYYYYYYYYYYY', 'RRRRRRRRRRRRRRRR', 'RRRRRRRRRRRRRRRR', 'RRRRRRRRRRRRRRRR',
    { IT } 'gggggWWWWWWRRRRR', 'gggggWWWWWWRRRRR', 'gggggWWWWWWRRRRR', 'gggggWWWWWWRRRRR', 'gggggWWWWWWRRRRR', 'gggggWWWWWWRRRRR', 'gggggWWWWWWRRRRR', 'gggggWWWWWWRRRRR', 'gggggWWWWWWRRRRR', 'gggggWWWWWWRRRRR', 'gggggWWWWWWRRRRR',
    { AL } 'RRRRRRRRRRRRRRRR', 'RRRRRKRRRRKRRRRR', 'RRRRKKRRRRKKRRRR', 'RKRRRKKKKKKRRRKR', 'RKKRKKKKKKKKRKKR', 'RRKKKKKKKKKKKKRR', 'RRRKKKKKKKKKKRRR', 'RRRRRKKKKKKRRRRR', 'RRRRRRKKKKRRRRRR', 'RRRRRKKRRKKRRRRR', 'RRRRRRRRRRRRRRRR',
    { CA } 'RRRRWWWWWWWWRRRR', 'RRRRWWWRRWWWRRRR', 'RRRRWRWRRWRWRRRR', 'RRRRWRRRRRRWRRRR', 'RRRRRRRRRRRRRRRR', 'RRRRWRRRRRRWRRRR', 'RRRRWWRRRRWWRRRR', 'RRRRWRRRRRRWRRRR', 'RRRRWWWRRWWWRRRR', 'RRRRWWWRRWWWRRRR', 'RRRRWWWWWWWWRRRR',
    { BE } 'KKKKKYYYYYYRRRRR', 'KKKKKYYYYYYRRRRR', 'KKKKKYYYYYYRRRRR', 'KKKKKYYYYYYRRRRR', 'KKKKKYYYYYYRRRRR', 'KKKKKYYYYYYRRRRR', 'KKKKKYYYYYYRRRRR', 'KKKKKYYYYYYRRRRR', 'KKKKKYYYYYYRRRRR', 'KKKKKYYYYYYRRRRR', 'KKKKKYYYYYYRRRRR',
    { CH } 'RRRRRRRRRRRRRRRR', 'RRRRRRRRRRRRRRRR', 'RRRRRRWWWWRRRRRR', 'RRRRRRWWWWRRRRRR', 'RRRWWWWWWWWWWRRR', 'RRRWWWWWWWWWWRRR', 'RRRWWWWWWWWWWRRR', 'RRRRRRWWWWRRRRRR', 'RRRRRRWWWWRRRRRR', 'RRRRRRRRRRRRRRRR', 'RRRRRRRRRRRRRRRR',
    { UK } 'WWbbbbWRRWbbbbWW', 'bWWbbbWRRWbbbWWb', 'bbWWbbWRRWbbWWbb', 'bbbWWbWRRWbWWbbb', 'WWWWWWWRRWWWWWWW', 'RRRRRRRRRRRRRRRR', 'WWWWWWWRRWWWWWWW', 'bbbWWbWRRWbWWbbb', 'bbWWbbWRRWbbWWbb', 'bWWbbbWRRWbbbWWb', 'WWbbbbWRRWbbbbWW',
    { PT } 'ggggggRRRRRRRRRR', 'ggggggRRRRRRRRRR', 'ggggggRRRRRRRRRR', 'ggggYYYYYRRRRRRR', 'ggggYWWWYRRRRRRR', 'ggggYWBWYRRRRRRR', 'ggggYWWWYRRRRRRR', 'ggggYYYYYRRRRRRR', 'ggggggRRRRRRRRRR', 'ggggggRRRRRRRRRR', 'ggggggRRRRRRRRRR',
    { SE } 'BBBBYYYBBBBBBBBB', 'BBBBYYYBBBBBBBBB', 'BBBBYYYBBBBBBBBB', 'BBBBYYYBBBBBBBBB', 'YYYYYYYYYYYYYYYY', 'YYYYYYYYYYYYYYYY', 'YYYYYYYYYYYYYYYY', 'BBBBYYYBBBBBBBBB', 'BBBBYYYBBBBBBBBB', 'BBBBYYYBBBBBBBBB', 'BBBBYYYBBBBBBBBB',
    { DK } 'RRRRWWWRRRRRRRRR', 'RRRRWWWRRRRRRRRR', 'RRRRWWWRRRRRRRRR', 'RRRRWWWRRRRRRRRR', 'WWWWWWWWWWWWWWWW', 'WWWWWWWWWWWWWWWW', 'WWWWWWWWWWWWWWWW', 'RRRRWWWRRRRRRRRR', 'RRRRWWWRRRRRRRRR', 'RRRRWWWRRRRRRRRR', 'RRRRWWWRRRRRRRRR',
    { JP } 'WWWWWWWWWWWWWWWW', 'WWWWWWWWWWWWWWWW', 'WWWWWWRRRRWWWWWW', 'WWWWWRRRRRRWWWWW', 'WWWWRRRRRRRRWWWW', 'WWWWRRRRRRRRWWWW', 'WWWWRRRRRRRRWWWW', 'WWWWWRRRRRRWWWWW', 'WWWWWWRRRRWWWWWW', 'WWWWWWWWWWWWWWWW', 'WWWWWWWWWWWWWWWW',
    { CN } 'RRRRRRRRRRRRRRRR', 'RRYRRYRRRRRRRRRR', 'RYYYRRRRRRRRRRRR', 'RRYRRRYRRRRRRRRR', 'RRRRRYRRRRRRRRRR', 'RRRRRRRRRRRRRRRR', 'RRRRRRRRRRRRRRRR', 'RRRRRRRRRRRRRRRR', 'RRRRRRRRRRRRRRRR', 'RRRRRRRRRRRRRRRR', 'RRRRRRRRRRRRRRRR',
    { KR } 'WWWWWWWWWWWWWWWW', 'WKWWWWWWWWWWWKWW', 'WWKWWWRRRRWWKWWW', 'WWWWWRRRRRRWWWWW', 'WWWWWRRRRRRWWWWW', 'WWWWWRRRBBBWWWWW', 'WWWWWBBBBBBWWWWW', 'WWWWWBBBBBBWWWWW', 'WWKWWWBBBBWWKWWW', 'WKWWWWWWWWWWWKWW', 'WWWWWWWWWWWWWWWW',
    { RU } 'WWWWWWWWWWWWWWWW', 'WWWWWWWWWWWWWWWW', 'WWWWWWWWWWWWWWWW', 'WWWWWWWWWWWWWWWW', 'BBBBBBBBBBBBBBBB', 'BBBBBBBBBBBBBBBB', 'BBBBBBBBBBBBBBBB', 'RRRRRRRRRRRRRRRR', 'RRRRRRRRRRRRRRRR', 'RRRRRRRRRRRRRRRR', 'RRRRRRRRRRRRRRRR',
    { AR } 'gggggggggggggggg', 'gggggggggggggggg', 'ggggggWWWWgggggg', 'gggggWWggggggggg', 'ggggWWgggWgggggg', 'ggggWWggWWWggggg', 'ggggWWgggWgggggg', 'gggggWWggggggggg', 'ggggggWWWWgggggg', 'gggggggggggggggg', 'gggggggggggggggg',
    { RO } 'bbbbbYYYYYYRRRRR', 'bbbbbYYYYYYRRRRR', 'bbbbbYYYYYYRRRRR', 'bbbbbYYYYYYRRRRR', 'bbbbbYYYYYYRRRRR', 'bbbbbYYYYYYRRRRR', 'bbbbbYYYYYYRRRRR', 'bbbbbYYYYYYRRRRR', 'bbbbbYYYYYYRRRRR', 'bbbbbYYYYYYRRRRR', 'bbbbbYYYYYYRRRRR');

Function CfgTitle(I : LongInt) : String;
Begin
  Case I Of
    CF_COUNTRY : CfgTitle := L('Pays', 'Country', 'Land', 'Pa'#161's', 'Paese', 'Shteti');
    CF_KBD : CfgTitle := L('Clavier', 'Keyboard', 'Tastatur', 'Teclado', 'Tastiera', 'Tastiera');
    CF_LANG : CfgTitle := L('Langue', 'Language', 'Sprache', 'Idioma', 'Lingua', 'Gjuha');
    CF_MOUSE : CfgTitle := L('Souris', 'Mouse', 'Maus', 'Rat'#162'n', 'Mouse', 'Miu');
    CF_SERIAL : CfgTitle := L('Ports s'#130'rie', 'Serial Device Support', 'Serielle Anschl'#129'sse',
                              'Puertos serie', 'Porte seriali', 'Portat seriale');
    CF_DISP : CfgTitle := L('Affichage principal', 'Primary Display', 'Prim'#132're Anzeige', 'Pantalla principal',
                            'Schermo principale', 'Ekrani kryesor');
    CF_DISP2 : CfgTitle := L('Affichage secondaire', 'Secondary Display', 'Sekund'#132're Anzeige',
                             'Pantalla secundaria', 'Schermo secondario', 'Ekrani dyt'#137'sor');
    CF_APM : CfgTitle := L('Gestion de l''alimentation', 'Advanced Power Management', 'Energieverwaltung (APM)',
                           'Gesti'#162'n de energ'#161'a', 'Gestione energia', 'Menaxhimi i energjis'#137);
    CF_PCMCIA : CfgTitle := L('Cartes PCMCIA', 'PCMCIA Support', 'PCMCIA-Unterst'#129'tzung', 'Soporte PCMCIA',
                              'Supporto PCMCIA', 'Mb'#137'shtetja PCMCIA');
    CF_CDROM : CfgTitle := L('Lecteur de CD-ROM', 'CD-ROM Device Support', 'CD-ROM-Laufwerk', 'Unidad de CD-ROM',
                             'Unit'#133' CD-ROM', 'Nj'#137'sia CD-ROM');
    CF_PRINTER : CfgTitle := L('Imprimante', 'Printer', 'Drucker', 'Impresora', 'Stampante', 'Printeri');
    CF_MMEDIA : CfgTitle := L('Multim'#130'dia', 'Multimedia Device Support', 'Multimedia', 'Multimedia',
                              'Multimedia', 'Multimedia');
  Else
    CfgTitle := L('Adaptateur SCSI', 'SCSI Adapter Support', 'SCSI-Adapter', 'Adaptador SCSI', 'Adattatore SCSI',
                  'P'#137'rshtat'#137'si SCSI');
  End;
End;

Function TxtNone : String;
Begin
  TxtNone := L('Aucun pilote install'#130, 'No Support Installed', 'Keine Unterst'#129'tzung installiert',
               'Sin controlador instalado', 'Nessun driver installato', 'Asnj'#137' drejtues i instaluar');
End;

Function CfgText(I, V : LongInt) : String;
Var S : String;
Begin
  S := '';
  Case I Of
    CF_COUNTRY : S := Dsp(CountryName[V]) + ' (' + CountryCode[V] + ')';
    CF_KBD : S := Dsp(KbdName[V]) + ' (' + KbdLayout[V] + ')';
    CF_LANG : S := LangName(V);
    CF_MOUSE : If V = 0 Then S := L('Souris PS/2', 'PS/2 (tm) Style Pointing Device', 'PS/2-Maus', 'Rat'#162'n PS/2',
                                    'Mouse PS/2', 'Miu PS/2')
               Else S := L('Aucune souris', 'No Mouse', 'Keine Maus', 'Sin rat'#162'n', 'Nessun mouse', 'Pa mi');
    CF_SERIAL : If V = 0 Then S := TxtNone Else S := 'COM1, COM2';
    CF_DISP :
      If V = 0 Then S := 'VGA 640 x 480 (16 ' + L('couleurs', 'colors', 'Farben', 'colores', 'colori', 'ngjyra') + ')'
      Else S := 'VESA ' + IStr(DispW[V]) + ' x ' + IStr(DispH[V]) + ' x ' + IStr(DispB[V]) + ' bits';
    CF_DISP2 : S := L('Aucun', 'None', 'Keine', 'Ninguna', 'Nessuno', 'Asnj'#137);
    CF_APM : If V = 0 Then S := L('Pilote install'#130, 'Support Installed', 'Installiert', 'Instalado',
                                  'Installato', 'I instaluar')
             Else S := TxtNone;
    CF_PCMCIA : S := TxtNone;
    CF_CDROM :
      Case V Of
        0 : S := 'IDE/SATA (ATAPI)';
        1 : S := L('Autre', 'Other', 'Andere', 'Otro', 'Altro', 'Tjet'#137'r');
      Else
        S := L('Aucun', 'None', 'Keines', 'Ninguno', 'Nessuno', 'Asnj'#137);
      End;
    CF_PRINTER : If V = 0 Then S := L('Aucune imprimante', 'No printers attached', 'Kein Drucker',
                                      'Sin impresora', 'Nessuna stampante', 'Asnj'#137' printer')
                 Else S := 'IBM Null (LPT1)';
    CF_MMEDIA :
      Case V Of
        0 : S := L('D'#130'tection automatique', 'Automatic detection', 'Automatische Erkennung',
                   'Detecci'#162'n autom'#160'tica', 'Rilevamento automatico', 'Zbulim automatik');
        1 : S := 'Sound Blaster 16';
        2 : S := 'Intel AC''97 (ICH)';
        3 : S := 'Ensoniq AudioPCI';
      Else
        S := L('Aucun', 'None', 'Keine', 'Ninguno', 'Nessuno', 'Asnj'#137);
      End;
    CF_SCSI : If V = 0 Then S := L('Aucun', 'None', 'Keiner', 'Ninguno', 'Nessuno', 'Asnj'#137)
              Else S := L('Autre', 'Other', 'Andere', 'Otro', 'Altro', 'Tjet'#137'r');
  End;
  CfgText := S;
End;

Function TxtSetup : String;
Begin
  TxtSetup := L('Installation d''OS/2-0', 'OS/2-0 Installation', 'OS/2-0-Installation', 'Instalaci'#162'n de OS/2-0',
                'Installazione di OS/2-0', 'Instalimi i OS/2-0');
End;

Function TxtPrev : String;
Begin
  TxtPrev := L('Pr'#130'c'#130'dent', 'Back', 'Zur'#129'ck', 'Atr'#160's', 'Indietro', 'Prapa');
End;

Function TxtHelp : String;
Begin
  TxtHelp := L('Aide', 'Help', 'Hilfe', 'Ayuda', 'Aiuto', 'Ndihm'#137);
End;

{ ==================================================================== }
{ Dessin                                                                }
{ ==================================================================== }

Procedure GBox(Hps, X1, Y1, X2, Y2, C, Fl, R : LongInt);
Var P : Array[0..1] Of LongInt;
Begin
  Dummy := GpiSetColor(Hps, C);
  P[0] := X1; P[1] := Y1;
  Dummy := GpiMove(Hps, LongInt(@P));
  P[0] := X2; P[1] := Y2;
  Dummy := GpiBox(Hps, Fl, LongInt(@P), R, R);
End;

Procedure FBox(Hps, X1, Y1, X2, Y2, Fill, Edge : LongInt);
Begin
  GBox(Hps, X1, Y1, X2, Y2, Fill, DRO_FILL, 0);
  If Edge <> Fill Then GBox(Hps, X1, Y1, X2, Y2, Edge, DRO_OUTLINE, 0);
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

{ texte a la position (X, haut YT) de la zone client }
Procedure TextAt(Hps, X, YT : LongInt; S : String; Fg, Bg : LongInt);
Var Rc : Array[0..3] Of LongInt;
Begin
  If S = '' Then Exit;
  PutZ(LongInt(@TxtBuf), S);
  Rc[0] := X; Rc[1] := CH - YT - 16; Rc[2] := X + Length(S) * 8; Rc[3] := CH - YT;
  Dummy := WinDrawText(Hps, Length(S), LongInt(@TxtBuf), LongInt(@Rc), Fg, Bg, 0);
End;

Procedure TextCenter(Hps, YT : LongInt; S : String; Fg : LongInt);
Begin
  TextAt(Hps, (CW - Length(S) * 8) Div 2, YT, S, Fg, CLR_PALEGRAY);
End;

{ texte coupe en lignes de W caracteres au plus ; rend la hauteur }
Function WrapAt(Hps, X, YT, W : LongInt; S : String; Fg : LongInt) : LongInt;
Var P, N, J, Q : LongInt; T : String;
Begin
  N := 0;
  While S <> '' Do
  Begin
    If Length(S) <= W Then
    Begin
      T := S; S := '';
    End
    Else If Lang = 13 Then
    Begin
      { arabe : le texte est en ordre visuel (debut de la phrase a
        droite) ; la ligne prend les mots de la fin de la chaine }
      P := Length(S) - W;
      While (P <= Length(S)) And (S[P] <> ' ') Do Inc(P);
      If P > Length(S) Then
      Begin
        T := Copy(S, Length(S) - W + 1, W);
        S := Copy(S, 1, Length(S) - W);
      End
      Else
      Begin
        T := Copy(S, P + 1, 255);
        S := Copy(S, 1, P - 1);
      End;
      While (S <> '') And (S[Length(S)] = ' ') Do S := Copy(S, 1, Length(S) - 1);
    End
    Else If (Lang >= 9) And (Lang <= 11) Then
    Begin
      { japonais, chinois, coreen : coupure a une espace ou entre deux
        caracteres a double octet, jamais au milieu d'un caractere }
      J := 1; P := 0; Q := 0;
      While J <= W Do
      Begin
        If S[J] = ' ' Then
        Begin
          P := J; Q := J;
        End
        Else If DbLead(Ord(S[J])) And (J < Length(S)) Then
        Begin
          If J + 1 > W Then J := W + 1
          Else
          Begin
            { coupure possible apres ce caractere, sauf devant une
              ponctuation fermante }
            If J + 2 > Length(S) Then P := -(J + 1)
            Else If DbLead(Ord(S[J + 2])) And (J + 3 <= Length(S)) Then
            Begin
              If Not NoStart(Ord(S[J + 2]), Ord(S[J + 3])) Then P := -(J + 1);
            End
            Else If Not NoStart(Ord(S[J + 2]), 0) Then P := -(J + 1);
            Inc(J);
          End;
        End;
        Inc(J);
      End;
      If (W + 1 <= Length(S)) And (S[W + 1] = ' ') And (J = W + 1) Then
      Begin
        P := W + 1; Q := W + 1;
      End;
      { le coreen separe ses mots par des espaces : coupure a la derniere }
      If (Lang = 11) And (Q > 0) Then P := Q;
      If P > 0 Then
      Begin
        T := Copy(S, 1, P - 1);
        S := Copy(S, P + 1, 255);
      End
      Else If P < 0 Then
      Begin
        { apres le dernier caractere a double octet qui tient }
        T := Copy(S, 1, -P);
        S := Copy(S, -P + 1, 255);
        While (S <> '') And (S[1] = ' ') Do S := Copy(S, 2, 255);
      End
      Else
      Begin
        T := Copy(S, 1, W);
        S := Copy(S, W + 1, 255);
      End;
    End
    Else
    Begin
      P := W + 1;
      While (P > 1) And (S[P] <> ' ') Do Dec(P);
      If P <= 1 Then P := W;
      T := Copy(S, 1, P - 1);
      S := Copy(S, P + 1, 255);
    End;
    If Hps <> 0 Then
    Begin
      { arabe : lignes alignees a droite }
      If (Lang = 13) And (Length(T) < W) Then TextAt(Hps, X + (W - Length(T)) * 8, YT + N * 16, T, Fg, CLR_PALEGRAY)
      Else TextAt(Hps, X, YT + N * 16, T, Fg, CLR_PALEGRAY);
    End;
    Inc(N);
  End;
  WrapAt := N * 16;
End;

{ cadre de groupe (titre en bleu fonce) : haut YT, hauteur H }
Procedure Group(Hps, X, YT, W, H : LongInt; S : String);
Var Y1, Y2 : LongInt;
Begin
  Y2 := CH - YT - 8; Y1 := CH - YT - H;
  GLn(Hps, X, Y2, X + W, Y2, CLR_DARKGRAY);
  GLn(Hps, X, Y1, X + W, Y1, CLR_WHITE);
  GLn(Hps, X, Y1, X, Y2, CLR_DARKGRAY);
  GLn(Hps, X + W, Y1, X + W, Y2, CLR_WHITE);
  TextAt(Hps, X + 4, YT, S, CLR_DARKBLUE, CLR_PALEGRAY);
End;

{ --- icones (28 x 28, coin haut gauche X, YT) --- }
Procedure IcoBase(Hps, X, YT : LongInt; Var B : LongInt);
Begin
  B := CH - YT - 28;
  FBox(Hps, X, B, X + 27, B + 27, CLR_PALEGRAY, CLR_DARKGRAY);
  GLn(Hps, X, B + 27, X + 27, B + 27, CLR_WHITE);
  GLn(Hps, X, B, X, B + 27, CLR_WHITE);
End;

Procedure IcoMonitor(Hps, X, B, Scr : LongInt);
Begin
  FBox(Hps, X + 4, B + 9, X + 23, B + 24, CLR_DARKGRAY, CLR_BLACK);
  FBox(Hps, X + 6, B + 11, X + 21, B + 22, Scr, Scr);
  FBox(Hps, X + 10, B + 5, X + 17, B + 8, CLR_DARKGRAY, CLR_BLACK);
End;

Procedure DrawIcon(Hps, I, X, YT : LongInt);
Var B, K : LongInt;
Begin
  IcoBase(Hps, X, YT, B);
  Case I Of
    CF_COUNTRY :
      Begin
        GBox(Hps, X + 4, B + 4, X + 23, B + 23, CLR_BLUE, DRO_FILL, 20);
        FBox(Hps, X + 8, B + 12, X + 13, B + 19, CLR_GREEN, CLR_GREEN);
        FBox(Hps, X + 15, B + 7, X + 20, B + 13, CLR_GREEN, CLR_GREEN);
      End;
    CF_KBD :
      Begin
        FBox(Hps, X + 2, B + 8, X + 25, B + 19, CLR_WHITE, CLR_BLACK);
        For K := 0 To 4 Do GLn(Hps, X + 4 + K * 4, B + 15, X + 6 + K * 4, B + 15, CLR_DARKGRAY);
        GLn(Hps, X + 7, B + 11, X + 20, B + 11, CLR_DARKGRAY);
      End;
    CF_LANG :
      Begin
        FBox(Hps, X + 3, B + 10, X + 15, B + 24, CLR_WHITE, CLR_DARKBLUE);
        TextAt(Hps, X + 5, YT + 6, 'A', CLR_DARKBLUE, CLR_WHITE);
        FBox(Hps, X + 12, B + 3, X + 24, B + 17, CLR_YELLOW, CLR_DARKRED);
        TextAt(Hps, X + 14, YT + 12, 'z', CLR_DARKRED, CLR_YELLOW);
      End;
    CF_MOUSE :
      Begin
        GBox(Hps, X + 7, B + 3, X + 20, B + 22, CLR_WHITE, DRO_FILL, 10);
        GBox(Hps, X + 7, B + 3, X + 20, B + 22, CLR_BLACK, DRO_OUTLINE, 10);
        GLn(Hps, X + 7, B + 15, X + 20, B + 15, CLR_BLACK);
        GLn(Hps, X + 13, B + 15, X + 13, B + 22, CLR_BLACK);
        GLn(Hps, X + 13, B + 22, X + 13, B + 26, CLR_BLACK);
      End;
    CF_SERIAL :
      Begin
        FBox(Hps, X + 5, B + 9, X + 22, B + 18, CLR_PALEGRAY, CLR_BLACK);
        For K := 0 To 3 Do FBox(Hps, X + 7 + K * 4, B + 13, X + 8 + K * 4, B + 14, CLR_BLACK, CLR_BLACK);
        FBox(Hps, X + 11, B + 18, X + 16, B + 25, CLR_DARKGRAY, CLR_BLACK);
      End;
    CF_DISP : IcoMonitor(Hps, X, B, CLR_CYAN);
    CF_DISP2 : IcoMonitor(Hps, X, B, CLR_DARKCYAN);
    CF_APM :
      Begin
        FBox(Hps, X + 9, B + 4, X + 18, B + 22, CLR_GREEN, CLR_BLACK);
        FBox(Hps, X + 12, B + 22, X + 15, B + 25, CLR_DARKGRAY, CLR_BLACK);
        FBox(Hps, X + 9, B + 4, X + 18, B + 10, CLR_DARKGREEN, CLR_BLACK);
      End;
    CF_PCMCIA :
      Begin
        FBox(Hps, X + 5, B + 4, X + 22, B + 23, CLR_DARKGRAY, CLR_BLACK);
        FBox(Hps, X + 8, B + 12, X + 19, B + 20, CLR_YELLOW, CLR_BLACK);
      End;
    CF_CDROM :
      Begin
        GBox(Hps, X + 3, B + 3, X + 24, B + 24, CLR_WHITE, DRO_FILL, 22);
        GBox(Hps, X + 3, B + 3, X + 24, B + 24, CLR_DARKGRAY, DRO_OUTLINE, 22);
        GBox(Hps, X + 11, B + 11, X + 16, B + 16, CLR_PALEGRAY, DRO_FILL, 6);
        GBox(Hps, X + 11, B + 11, X + 16, B + 16, CLR_DARKGRAY, DRO_OUTLINE, 6);
      End;
    CF_PRINTER :
      Begin
        FBox(Hps, X + 8, B + 14, X + 19, B + 24, CLR_WHITE, CLR_BLACK);
        FBox(Hps, X + 3, B + 6, X + 24, B + 15, CLR_PALEGRAY, CLR_BLACK);
        FBox(Hps, X + 8, B + 3, X + 19, B + 8, CLR_WHITE, CLR_BLACK);
      End;
    CF_MMEDIA :
      Begin
        GBox(Hps, X + 5, B + 4, X + 12, B + 10, CLR_DARKBLUE, DRO_FILL, 6);
        GBox(Hps, X + 15, B + 7, X + 22, B + 13, CLR_DARKBLUE, DRO_FILL, 6);
        GLn(Hps, X + 11, B + 7, X + 11, B + 22, CLR_DARKBLUE);
        GLn(Hps, X + 21, B + 10, X + 21, B + 24, CLR_DARKBLUE);
        GLn(Hps, X + 11, B + 22, X + 21, B + 24, CLR_DARKBLUE);
      End;
  Else
    Begin
      FBox(Hps, X + 7, B + 7, X + 20, B + 20, CLR_DARKGRAY, CLR_BLACK);
      For K := 0 To 3 Do
      Begin
        GLn(Hps, X + 9 + K * 3, B + 3, X + 9 + K * 3, B + 7, CLR_BLACK);
        GLn(Hps, X + 9 + K * 3, B + 20, X + 9 + K * 3, B + 24, CLR_BLACK);
      End;
    End;
  End;
End;

{ logo OS/2 de la barre de progression : anneau de couleur }
Procedure Ring(Hps, X, Y, C : LongInt);
Begin
  GBox(Hps, X, Y, X + 21, Y + 21, C, DRO_OUTLINE, 22);
  GBox(Hps, X + 1, Y + 1, X + 20, Y + 20, C, DRO_OUTLINE, 20);
  GLn(Hps, X + 7, Y + 11, X + 14, Y + 11, C);
End;

{ ==================================================================== }
{ Controles de la page                                                  }
{ ==================================================================== }

Procedure ClearCtls;
Var K : LongInt;
Begin
  For K := 0 To NCtl - 1 Do Dummy := WinDestroyWindow(Ctl[K]);
  NCtl := 0;
End;

Function AddCtl(Cls, Style, X, YT, W, H, Id : LongInt; Text : String) : LongInt;
Var Hw : LongInt;
Begin
  Hw := WinCreateWindow(Client, Cls, Z(Text), WS_VISIBLE Or Style, X, CH - YT - H, W, H, Client, HWND_BOTTOM, Id,
                        0, 0);
  If NCtl < 40 Then
  Begin
    Ctl[NCtl] := Hw;
    Inc(NCtl);
  End;
  AddCtl := Hw;
End;

Function Button(X, YT, W, Id : LongInt; Text : String) : LongInt;
Begin
  If W = 0 Then W := Length(Text) * 8 + 24;
  Button := AddCtl(WC_BUTTON, BS_PUSHBUTTON Or WS_TABSTOP, X, YT, W, 24, Id, Text);
End;

Function Check(X, YT, Id : LongInt; Text : String; On : Boolean; Style : LongInt) : LongInt;
Var Hw : LongInt;
Begin
  Hw := AddCtl(WC_BUTTON, Style Or WS_TABSTOP, X, YT, Length(Text) * 8 + 28, 20, Id, Text);
  If On Then Dummy := WinSendMsg(Hw, BM_SETCHECK, 1, 0);
  Check := Hw;
End;

Function Checked(Hw : LongInt) : Boolean;
Begin
  Checked := WinSendMsg(Hw, BM_QUERYCHECK, 0, 0) <> 0;
End;

Procedure ShowMsg(Text, Cap : String; Style : LongInt);
Begin
  Dummy := WinMessageBox(HWND_DESKTOP, Frame, Z(Text), Z2(Cap), 0, Style Or MB_MOVEABLE);
End;

Function AskYes(Text : String) : Boolean;
Begin
  AskYes := WinMessageBox(HWND_DESKTOP, Frame, Z(Text), Z2(TxtSetup), 0, MB_YESNO Or MB_WARNING Or MB_MOVEABLE) = MBID_YES;
End;

{ ==================================================================== }
{ Disques et partitions (KrnDiskCtl du noyau)                          }
{ ==================================================================== }

Function DiskRW(D, Lba, N, Addr : LongInt; Wr : Boolean) : LongInt;
Begin
  Prm[0] := Lba; Prm[1] := N; Prm[2] := Addr;
  If Wr Then DiskRW := KDisk(3, D, LongInt(@Prm)) Else DiskRW := KDisk(2, D, LongInt(@Prm));
End;

Procedure ScanDisks;
Var K : LongInt; Info : Array[0..15] Of LongInt;
Begin
  NDiskT := MinI(KDisk(0, 0, 0), 4);
  For K := 0 To NDiskT - 1 Do
  Begin
    FillChar(Info, SizeOf(Info), 0);
    Dummy := KDisk(1, K, LongInt(@Info));
    DiskSec[K] := Info[0];
    DiskModel[K] := GetZ(LongInt(@Info) + 12);
  End;
  If DiskCur >= NDiskT Then DiskCur := 0;
End;

{ table des partitions du disque D (secteur 0) }
Procedure ReadTable(D : LongInt);
Var K, E : LongInt;
Begin
  FillChar(Mbr, 512, 0);
  If (D < 0) Or (D >= NDiskT) Then Exit;
  If DiskRW(D, 0, 1, LongInt(@Mbr), False) <> 0 Then FillChar(Mbr, 512, 0);
  If (Mbr[510] <> $55) Or (Mbr[511] <> $AA) Then FillChar(Mbr, 512, 0);
  For K := 0 To 3 Do
  Begin
    E := 446 + K * 16;
    PFlag[K] := Mbr[E]; PType[K] := Mbr[E + 4];
    PStart[K] := RdL(LongInt(@Mbr) + E + 8); PCount[K] := RdL(LongInt(@Mbr) + E + 12);
    If (PType[K] = 0) Or (PCount[K] <= 0) Then
    Begin
      PType[K] := 0; PStart[K] := 0; PCount[K] := 0; PFlag[K] := 0;
    End;
  End;
End;

{ CHS d'un secteur (255 tetes, 63 secteurs ; FEh FFh FFh au-dela) }
Procedure PutChs(A, Lba : LongInt);
Var C, H, S : LongInt;
Begin
  C := Lba Div (255 * 63);
  If C > 1023 Then
  Begin
    WrB(A, $FE); WrB(A + 1, $FF); WrB(A + 2, $FF);
  End
  Else
  Begin
    H := (Lba Div 63) Mod 255; S := (Lba Mod 63) + 1;
    WrB(A, H); WrB(A + 1, S Or ((C Shr 2) And $C0)); WrB(A + 2, C And $FF);
  End;
End;

{ ecrire la table (et le code d'amorce d'OS/2-0) au secteur 0 du disque }
Function WriteTable(D : LongInt; WithCode : Boolean) : Boolean;
Var K, E : LongInt;
Begin
  If WithCode Or ((Mbr[0] = 0) And (Mbr[1] = 0)) Then
    For K := 0 To 445 Do Mbr[K] := MbrCode[K];
  For K := 0 To 3 Do
  Begin
    E := 446 + K * 16;
    FillChar(Mbr[E], 16, 0);
    If PType[K] <> 0 Then
    Begin
      Mbr[E] := PFlag[K]; Mbr[E + 4] := PType[K];
      PutChs(LongInt(@Mbr) + E + 1, PStart[K]);
      PutChs(LongInt(@Mbr) + E + 5, PStart[K] + PCount[K] - 1);
      WrL(LongInt(@Mbr) + E + 8, PStart[K]); WrL(LongInt(@Mbr) + E + 12, PCount[K]);
    End;
  End;
  Mbr[510] := $55; Mbr[511] := $AA;
  WriteTable := DiskRW(D, 0, 1, LongInt(@Mbr), True) = 0;
End;

{ partition ou OS/2-0 peut s'installer : 07h (HPFS, NTFS), 0Bh et 0Ch
  (FAT32), 06h et 0Eh (FAT16 de plus de 32 Mo), reformatees au choix }
Function PartUsable(T : LongInt) : Boolean;
Begin
  PartUsable := (T = 7) Or (T = $0B) Or (T = $0C) Or (T = 6) Or (T = $0E);
End;

Function PartTypeName(T : LongInt) : String;
Begin
  Case T Of
    $01 : PartTypeName := 'FAT12';
    $04, $06, $0E : PartTypeName := 'FAT16';
    $05, $0F : PartTypeName := L('Etendue', 'Extended', 'Erweitert', 'Extendida', 'Estesa', 'E zgjeruar');
    $07 : PartTypeName := 'HPFS/NTFS (07h)';
    $0B, $0C : PartTypeName := 'FAT32';
    $0A : PartTypeName := 'Boot Manager';
    $82 : PartTypeName := 'Linux swap';
    $83 : PartTypeName := 'Linux';
  Else
    PartTypeName := 'Type ' + IStr(T);
  End;
End;

{ premier secteur occupe par une partition (fin de la zone d'amorcage) }
Function FirstUsed : LongInt;
Var K, R : LongInt;
Begin
  R := DiskSec[DiskCur];
  For K := 0 To 3 Do
    If PType[K] <> 0 Then R := MinI(R, PStart[K]);
  FirstUsed := R;
End;

{ lignes de la liste : partitions dans l'ordre du disque et espaces libres }
Procedure BuildRows;
Var Ord4 : Array[0..3] Of LongInt; N, K, J, T, Pos0 : LongInt;
Begin
  NRow := 0;
  N := 0;
  For K := 0 To 3 Do
    If PType[K] <> 0 Then
    Begin
      Ord4[N] := K;
      Inc(N);
    End;
  For K := 1 To N - 1 Do
  Begin
    T := Ord4[K]; J := K - 1;
    While (J >= 0) And (PStart[Ord4[J]] > PStart[T]) Do
    Begin
      Ord4[J + 1] := Ord4[J];
      Dec(J);
    End;
    Ord4[J + 1] := T;
  End;
  Pos0 := FirstLba;
  For K := 0 To N Do
  Begin
    If K < N Then T := PStart[Ord4[K]] Else T := DiskSec[DiskCur];
    If T - Pos0 >= 2048 Then
    Begin
      RowKind[NRow] := 1; RowA[NRow] := Pos0; RowB[NRow] := T;
      Inc(NRow);
    End;
    If K < N Then
    Begin
      RowKind[NRow] := 0; RowA[NRow] := Ord4[K]; RowB[NRow] := 0;
      Inc(NRow);
      Pos0 := MaxI(Pos0, PStart[Ord4[K]] + PCount[Ord4[K]]);
    End;
  End;
End;

Function RowText(R : LongInt) : String;
Var S, T : String; E, D : LongInt;
Begin
  If RowKind[R] = 1 Then
  Begin
    S := '   ' + L('Espace libre', 'Free space', 'Freier Speicher', 'Espacio libre', 'Spazio libero',
                     'Hap'#137'sir'#137' e lir'#137);
    While Length(S) < 30 Do S := S + ' ';
    S := S + IStr(Mb(RowB[R] - RowA[R])) + ' Mo';
  End
  Else
  Begin
    E := RowA[R];
    S := IStr(E + 1) + '  ' + PartTypeName(PType[E]);
    While Length(S) < 22 Do S := S + ' ';
    D := KDisk(4, DiskCur, PStart[E]);
    If D >= 2 Then S := S + Chr(65 + D) + ':' Else S := S + '  ';
    T := IStr(Mb(PCount[E])) + ' Mo';
    While Length(T) < 10 Do T := ' ' + T;
    S := S + '  ' + T;
    If (PFlag[E] And $80) <> 0 Then S := S + '  ' + L('amor'#135'able', 'startable', 'startbar', 'de arranque',
                                                      'avviabile', 'nisese');
  End;
  RowText := S;
End;

{ ==================================================================== }
{ Choix d'une valeur (liste, comme les dialogues de Warp)               }
{ ==================================================================== }

Function CfgNames(I, V : LongInt) : String;
Begin
  CfgNames := CfgText(I, V);
End;

{ page de codes de l'assistant (PMWIN dessine les caracteres a double
  octet du japonais, du chinois et du coreen dans leur page) }
Procedure LangSetCp;
Begin
  Dummy := DosSetProcessCp(LangCp(Lang));
  If Hmq <> 0 Then Dummy := WinSetCp(Hmq, LangCp(Lang));
End;

Procedure ApplyLang(N : LongInt);
Begin
  Lang := N;
  LangSetCp;
  CfgVal[CF_LANG] := N;
  CfgVal[CF_COUNTRY] := DefCountry[N];
  CfgVal[CF_KBD] := DefCountry[N];
  { l'environnement du systeme suit (programmes lances ensuite) }
  PutZ(LongInt(@TxtBuf), LangCode(N));
  Dummy := KSetEnv(Z2('LANGUAGE'), LongInt(@TxtBuf));
End;

{ Pays choisi : le clavier suit (meme indice dans KbdName). Canada (6) :
  clavier Canadien francais quand la langue est le francais, US English
  pour les autres langues. L'utilisateur peut ensuite changer le clavier
  (ligne Clavier), ce choix n'est pas modifie tant que le pays ne change
  pas. }
Procedure CountryKbd;
Var C : LongInt;
Begin
  C := CfgVal[CF_COUNTRY];
  If (C < 0) Or (C >= NCountry) Then Exit;
  If (C = 6) And (Lang <> 0) Then CfgVal[CF_KBD] := 1
  Else CfgVal[CF_KBD] := C;
End;

Procedure BuildPage; Forward;

Procedure CloseChoice;
Begin
  If ChFrame <> 0 Then Dummy := WinDestroyWindow(ChFrame);
  ChFrame := 0; ChClient := 0; ChList := 0; ChItem := -1;
  Dummy := WinSetFocus(HWND_DESKTOP, Client);
End;

Procedure ChoiceDone;
Var V, It : LongInt;
Begin
  It := ChItem;
  If (ChList <> 0) And (ChItem >= 0) Then
  Begin
    V := WinSendMsg(ChList, LM_QUERYSELECTION, -1, 0);
    If (V >= 0) And (V < CfgCnt[ChItem]) Then
    Begin
      If ChItem = CF_LANG Then ApplyLang(V) Else CfgVal[ChItem] := V;
      If ChItem = CF_COUNTRY Then CountryKbd;
    End;
  End;
  CloseChoice;
  { nouvelle langue : boutons et titre recrees }
  If It = CF_LANG Then BuildPage Else Dummy := WinInvalidateRect(Client, 0, 1);
End;

Function FlagClr(Ch : Char) : LongInt;
Begin
  Case Ch Of
    'K' : FlagClr := CLR_BLACK;
    'W' : FlagClr := CLR_WHITE;
    'R' : FlagClr := CLR_DARKRED;
    'B' : FlagClr := CLR_BLUE;
    'b' : FlagClr := CLR_DARKBLUE;
    'Y' : FlagClr := CLR_YELLOW;
    'G' : FlagClr := CLR_GREEN;
    'g' : FlagClr := CLR_DARKGREEN;
  Else
    FlagClr := -99;
  End;
End;

{ drapeau du pays C (18 x 13 points avec le cadre) en X, Y (coin bas gauche) }
Procedure DrawFlag(Hps, X, Y, C : LongInt);
Var R, Col, Run, Cur, Cl, Yy : LongInt; S : String[16];
Begin
  If (C < 0) Or (C >= NCountry) Then Exit;
  S := FlagPix[C * 11];
  If S[1] <> '-' Then GBox(Hps, X, Y, X + 17, Y + 12, CLR_DARKGRAY, DRO_OUTLINE, 0);
  For R := 0 To 10 Do
  Begin
    S := FlagPix[C * 11 + R];
    Yy := Y + 11 - R;
    Cur := -99; Run := 0;
    For Col := 0 To 16 Do
    Begin
      If Col < 16 Then Cl := FlagClr(S[Col + 1]) Else Cl := -99;
      If Cl <> Cur Then
      Begin
        If Cur <> -99 Then GLn(Hps, X + 1 + Run, Yy, X + Col, Yy, Cur);
        Cur := Cl; Run := Col;
      End;
    End;
  End;
End;

Function ChoiceProc(H, Msg, Mp1, Mp2 : LongInt) : LongInt;
Var Rc : Array[0..3] Of LongInt; Hps : LongInt;
Begin
  ChoiceProc := 0;
  Case Msg Of
    WM_PAINT :
      Begin
        Hps := WinBeginPaint(H, 0, 0);
        Dummy := WinQueryWindowRect(H, LongInt(@Rc));
        Dummy := WinFillRect(Hps, LongInt(@Rc), CLR_PALEGRAY);
        Dummy := WinEndPaint(Hps);
      End;
    WM_COMMAND :
      If Lo16(Mp1) = ID_CHOK Then ChoiceDone Else CloseChoice;
    WM_CONTROL :
      If (Lo16(Mp1) = ID_CHLIST) And (Hi16(Mp1) = LN_ENTER) Then ChoiceDone;
    WM_CLOSE : CloseChoice;
    WM_DRAWITEM :
      { liste des pays : drapeau devant le nom (OWNERITEM : hps en +4,
        rclItem en +24, idItem en +40) ; PMWIN ecrit le texte apres le
        drapeau (xLeft avance) parce qu'on rend FALSE }
      If (Lo16(Mp1) = ID_CHLIST) And (ChItem = CF_COUNTRY) Then
      Begin
        DrawFlag(RdL(Mp2 + 4), RdL(Mp2 + 24) + 4, RdL(Mp2 + 28) + 2, RdL(Mp2 + 40));
        WrL(Mp2 + 24, RdL(Mp2 + 24) + 28);
      End;
  Else
    ChoiceProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
  End;
End;

{ liste des valeurs du choix I (clic sur son icone ou son titre) }
Procedure OpenChoice(I : LongInt);
Var Fl, K, W, Hh, Hw : LongInt;
Begin
  If ChFrame <> 0 Then CloseChoice;
  ChItem := I;
  Fl := FCF_TITLEBAR Or FCF_DLGBORDER;
  ChClient := 0;
  ChFrame := WinCreateStdWindow(HWND_DESKTOP, 0, LongInt(@Fl), Z('INSTCHOICE'), Z2(CfgTitle(I)), 0, 0, 0,
                                LongInt(@ChClient));
  If (ChFrame = 0) Or (ChClient = 0) Then Exit;
  W := 360; Hh := 270;
  Dummy := WinSetWindowPos(ChFrame, HWND_TOP, (ScrW - W) Div 2, (ScrH - Hh) Div 2, W, Hh,
                           SWP_SIZE Or SWP_MOVE Or SWP_ZORDER Or SWP_SHOW Or SWP_ACTIVATE);
  { pays : liste dessinee par son proprietaire (un drapeau devant chaque
    pays, WM_DRAWITEM de ChoiceProc) }
  If I = CF_COUNTRY Then K := LS_OWNERDRAW Else K := 0;
  ChList := WinCreateWindow(ChClient, WC_LISTBOX, Z(''), WS_VISIBLE Or WS_TABSTOP Or K, 10, 44, W - 28, Hh - 84,
                            ChClient, HWND_BOTTOM, ID_CHLIST, 0, 0);
  For K := 0 To CfgCnt[I] - 1 Do Dummy := WinSendMsg(ChList, LM_INSERTITEM, -1, Z(CfgNames(I, K)));
  Dummy := WinSendMsg(ChList, LM_SELECTITEM, CfgVal[I], 1);
  Hw := WinCreateWindow(ChClient, WC_BUTTON, Z('OK'), WS_VISIBLE Or WS_TABSTOP Or BS_DEFAULT, 10, 8, 90, 26,
                        ChClient, HWND_BOTTOM, ID_CHOK, 0, 0);
  Hw := WinCreateWindow(ChClient, WC_BUTTON, Z(L('Annuler', 'Cancel', 'Abbrechen', 'Cancelar', 'Annulla', 'Anulo')),
                        WS_VISIBLE Or WS_TABSTOP, 110, 8, 100, 26, ChClient, HWND_BOTTOM, ID_CHCANCEL, 0, 0);
  Dummy := WinSetFocus(HWND_DESKTOP, ChList);
End;

{ ==================================================================== }
{ Pages                                                                 }
{ ==================================================================== }

Function PageTitle(P : LongInt) : String;
Begin
  Case P Of
    PG_WELCOME : PageTitle := L('Bienvenue', 'Welcome', 'Willkommen', 'Bienvenido', 'Benvenuto', 'Mir'#137' se vini');
    PG_CONFIG : PageTitle := L('Configuration du syst'#138'me', 'System Configuration', 'Systemkonfiguration',
                               'Configuraci'#162'n del sistema', 'Configurazione del sistema', 'Konfigurimi i sistemit');
    PG_DISK : PageTitle := L('Partitionnement du disque dur', 'Hard Disk Partitioning', 'Festplatte partitionieren',
                             'Particiones del disco duro', 'Partizioni del disco fisso', 'Ndarja e diskut');
    PG_FORMAT : PageTitle := L('Formatage', 'Formatting', 'Formatieren', 'Formateo', 'Formattazione', 'Formatimi');
    PG_COMP : PageTitle := L('Choix des composants', 'Select Components', 'Komponenten', 'Componentes',
                             'Componenti', 'Zgjedhja e p'#137'rb'#137'r'#137'sve');
    PG_COPY : PageTitle := L('Transfert des fichiers', 'Transferring Files', 'Dateien werden kopiert',
                             'Transfiriendo archivos', 'Trasferimento dei file', 'Transferimi i skedar'#137've');
  Else
    PageTitle := L('Installation termin'#130'e', 'Installation Complete', 'Installation abgeschlossen',
                   'Instalaci'#162'n terminada', 'Installazione completata', 'Instalimi p'#137'rfundoi');
  End;
End;

Procedure FillPartList;
Var Lb, K : LongInt;
Begin
  ReadTable(DiskCur);
  BuildRows;
  Lb := Ctl[0];
  Dummy := WinSendMsg(Lb, LM_DELETEALL, 0, 0);
  For K := 0 To NRow - 1 Do Dummy := WinSendMsg(Lb, LM_INSERTITEM, -1, Z(RowText(K)));
  If SelRow >= NRow Then SelRow := NRow - 1;
  If SelRow >= 0 Then Dummy := WinSendMsg(Lb, LM_SELECTITEM, SelRow, 1);
End;

{ espace necessaire (octets) selon les composants choisis }
Function Wanted(N : String) : Boolean;
Var U : String;
Begin
  U := UpStr(N);
  Wanted := True;
  If (U = 'CONFIG.SYS') Or (U = 'OS2BOOT') Or (U = 'INSTALL.EXE') Then Wanted := False
  Else If Copy(U, 1, 4) = 'TEST' Then Wanted := OptTest <> 0
  Else If (U = 'PMSHELL.EXE') Or (U = 'LAUNCHPD.EXE') Then Wanted := OptDesk <> 0
  Else If (U = 'KLONDIKE.EXE') Or (U = 'ECHECS.EXE') Or (U = 'MAHJONGG.EXE') Or (U = 'SUDOKU.EXE') Or
          (U = 'OTHELLO.EXE') Or (U = 'TILEMAN.EXE') Or (U = 'HEX2048.EXE') Or (U = 'BACKGAM.EXE') Or
          (U = 'POKER.EXE') Or (U = 'BILLARD.EXE') Or (U = 'CHECKERS.EXE') Or (U = 'YATHZEE.EXE') Or
          (U = 'BATTLE.EXE') Or (U = 'POWER4.EXE') Or (U = 'SOKOBAN.EXE') Or (U = 'BACCARAT.EXE') Or
          (U = 'HANOIS.EXE') Or (U = 'BABY.EXE') Or (U = '421.EXE') Or (U = 'CENTIPED.EXE') Or
          (U = 'ASTEROID.EXE') Or (U = 'BADUGI.EXE') Or (U = 'TTT.EXE') Or (U = 'BASEBALL.EXE') Or
          (U = 'EXCAVAT.EXE') Or (U = 'PINBALL.EXE') Or (U = 'BARBU.EXE') Or
          (U = 'BREAKOUT.EXE') Or (U = 'BATAILLE.EXE') Or (U = 'INVADERS.EXE') Or
          (U = 'FREECELL.EXE') Or (U = 'MISSILE.EXE') Or (U = 'L25.EXE') Or (U = 'BUBBLE.EXE') Or
          (U = 'BLACKJAK.EXE') Or (U = 'BLOX.EXE') Or (U = 'GOLF.EXE') Or (U = 'FROGGER.EXE') Or (U = 'HANGMAN.EXE') Or
          (U = 'LIGHTS.EXE') Or
          (U = 'LUNAR.EXE') Or (U = 'BOSTON.EXE') Or (U = 'CANNONBA.EXE') Or (U = 'BINGO.EXE') Or (U = 'CRAPS.EXE') Or
          (U = 'ROULETTE.EXE') Or (U = 'XIANGQI.EXE') Or (U = 'TTT3D.EXE') Or (U = 'PATIENCE.EXE') Or (U = 'PLOMBIER.EXE') Or (U = 'SOCCER.EXE') Or (U = 'HOCKEY.EXE') Or (U = '747.EXE') Or (U = 'ANAGRAM.EXE') Or (U = '1942.EXE') Or (U = 'KENO.EXE') Or (U = 'LODERUNN.EXE') Or (U = 'ARRAYP.EXE') Or (U = 'MARSIEN.EXE') Or
          { Globule blanc, Statistiques de jeu et GAMERS.DLL (statistiques et
            trophees du joueur, banderole du dossier Jeux) }
          (U = 'GLOBULE.EXE') Or (U = 'GAMESTAT.EXE') Or (U = 'GAMERS.DLL') Or
          { Maitre des mots (grille de mots croises a completer lettre par
            lettre) }
          (U = 'MAITMOTS.EXE') Or
          { Bataille de chars (chars vus de dessus, manette, jeu en ligne) }
          (U = 'CHARS.EXE') Or
          { Croque-Bonbons (labyrinthe), Dominos, Quilles, Maitre du code,
            Trappe de souris et Immopolis (proprietes immobilieres) }
          (U = 'PCMAN.EXE') Or (U = 'DOMINO.EXE') Or (U = 'BOWLING.EXE') Or (U = 'MASTERMD.EXE') Or
          (U = 'MOUSETRP.EXE') Or (U = 'MONOPOLY.EXE') Or (U = 'FERME.EXE') Or (U = 'ZOO.EXE') Or (U = 'SMILINGS.EXE') Or (U = 'IMPERIUM.EXE') Or (U = 'WINTER.EXE') Or (U = 'VIVEO.EXE') Or (U = 'LORENZO.EXE') Or (U = 'SPACE.EXE') Or (U = 'APOCAL.EXE') Or
          (U = 'ASTROMAN.EXE') Or (U = 'REVES.EXE') Or (U = 'CROSSGEN.EXE') Or (U = 'GSODOKU.EXE') Or (U = 'MAKEMAZE.EXE') Or (U = 'FRACTAL.EXE') Or
          { Test de conduite (simulateur de conduite, dossier Loisirs) }
          (U = 'VOITURE.EXE') Or
          { Flight (simulateur de vol du depot AVIONIX, dossier Loisirs) et
            ses fiches d'avions .FLT (C:\FLIGHT) ; les modeles 3D sont les
            .VSP de C:\OPENVSP }
          (U = 'FLIGHT.EXE') Or (Copy(U, Length(U) - 3, 4) = '.FLT') Then
    Wanted := OptGames <> 0
  Else If (U = 'DIGAUDIO.EXE') Or (U = 'GLTEST.EXE') Or (U = 'MDM.DLL') Or (U = 'SBAUDIO.DLL') Or (U = 'ICHAUDIO.DLL') Or
          (U = 'ESAUDIO.DLL') Or (Pos('.WAV', U) > 0) Or (U = 'NOTATOR.EXE') Or (U = 'NOTATOR.TXT') Or
          (Pos('.SON', U) > 0) Or (Pos('.MID', U) > 0) Or (U = 'MP3PLAY.EXE') Or
          { Manette de jeu (MANETTE.PAS) ; son pilote GAMEPAD.DLL est dans la
            base, car le Casse-Brique s'en sert aussi }
          (U = 'MANETTE.EXE') Or
          { Camera (WEBCAM.PAS) et son pilote UVC CAMERA.DLL (sur GAMEPAD.DLL) }
          (U = 'WEBCAM.EXE') Or (U = 'CAMERA.DLL') Or
          { Convertisseur de format video (ANYMP4.PAS du depot FFMPEG-0) ;
            ses exemples sont dans C:\ANYMP4 }
          (U = 'ANYMP4.EXE') Or
          { Compteur de decibels (DBMETER.PAS) : micro, entree ligne et
            fichiers son }
          (U = 'DBMETER.EXE') Or
          { Graveur CD/DVD (GRAVEUR.PAS) : images ISO, BIN/CUE et gravure }
          (U = 'GRAVEUR.EXE') Or
          { Visionneuse video (VIDPLAY.PAS) ; ses exemples sont dans C:\VIDPLAY }
          (U = 'VIDPLAY.EXE') Or
          (Pos('.MP3', U) > 0) Then Wanted := OptMM <> 0
  Else If (U = 'TCPIP32.DLL') Or (U = 'E1000.DLL') Or (U = 'PCNET.DLL') Or (U = 'ENA.DLL') Or (U = 'XENNET.DLL') Or (U = 'IFCONFIG.EXE') Or (U = 'PING.EXE') Or
          (U = 'HOST.EXE') Or (U = 'WGET.EXE') Or (U = 'IPCONFIG.EXE') Or (U = 'CURL.EXE') Or (U = 'OUTLINK.EXE') Or (U = 'SMB.IFS') Or (U = 'NET.EXE') Or
          (U = 'FTPCLI.EXE') Or (U = 'SSHCLI.EXE') Or (U = 'MSTSC.EXE') Or (U = 'SVNCLI.EXE') Or
          (U = 'GITCLI.EXE') Or (U = 'WEBSRV.EXE') Or (U = 'RDPSRV.EXE') Or (U = 'SSHSRV.EXE') Or
          { UniPascal Administration et l'archive d'UniPascal (CRM en PSP) }
          (U = 'UPADMIN.EXE') Or (U = 'UNIPASCL.PAK') Or
          { Client IRC (Internet Relay Chat) }
          (U = 'IRCCLI.EXE') Or
          { Client Usenet (NNTP) }
          (U = 'NNTPCLI.EXE') Or
          { Client Gopher }
          (U = 'GOPHERCL.EXE') Or
          { Client Torrent (BitTorrent) }
          (U = 'TORRENT.EXE') Or
          { Messagerie Telegram (MTProto 2.0) et Configuration TCP/IP }
          (U = 'TELEGRAM.EXE') Or (U = 'TCPCFG.EXE') Or
          { Serveur de jeux (GNP/1) et GAMENET.DLL, son client pour les jeux en ligne }
          (U = 'GAMESRV.EXE') Or (U = 'GAMENET.DLL') Then
    Wanted := OptNet <> 0
  Else If (U = 'DEVMGR.EXE') Or (U = 'TASKMGR.EXE') Or (U = 'BROWSER.EXE') Or (U = 'VIRTUAL.EXE') Or (U = 'NC.EXE') Or
          { dossier Systeme OS2-Zero : Outil de migration (image de disque, AWS, OCI) }
          (U = 'MIGTOOLS.EXE') Or
          { dossier Systeme OS2-Zero : Architecture (schemas techniques) }
          (U = 'ARCHITEC.EXE') Or
          { dossier Systeme OS2-Zero : ScanDisk (verification des disques) }
          (U = 'SCANDISK.EXE') Or
          { dossier Systeme OS2-Zero : Formatage et Copie de disque }
          (U = 'FORMATER.EXE') Or (U = 'COPYDISK.EXE') Or
          { dossier Systeme OS2-Zero : Partitionnement des disques (FDISKPM) ;
            Developer Kit : Test de charge (PMETER de DEV-COOLS) }
          (U = 'FDISKPM.EXE') Or (U = 'PMETER.EXE') Or
          (U = 'PASDEV.EXE') Or (U = 'OS2PC.EXE') Or (U = 'GETSRC.EXE') Or (U = 'CALC.EXE') Or (U = 'EXPLORER.EXE') Or
          (U = 'PAINT.EXE') Or (U = 'WORDIUM.EXE') Or (U = 'EXCELSIO.EXE') Or
          { dossier Science du bureau, et donnees de l'Anatomie 3D }
          (U = 'ASTRO.EXE') Or (U = 'SIMUPLAN.EXE') Or (U = 'CS3DA.EXE') Or (U = 'ELEMENTS.EXE') Or
          (U = 'CHEMDRAW.EXE') Or (U = 'HUMAN.C3D') Or (U = 'PHYSIO.CFG') Or
          { dossier Science : Histoire (donnees dans l'executable) }
          (U = 'HISTORY.EXE') Or
          { dossier Science : Math (MATHEMATICA.PAS de MATHIX) et ses carnets
            d'exemple }
          (U = 'MATH.EXE') Or (U = 'CALCUL.M') Or (U = 'ALGEBRE.M') Or (U = 'GRAPHES.NB') Or
          { dossier Science : StormView (radar meteo, STORMVIEW.PAS de
            METEOPOLIS) et ses echantillons (C:\STORMVW), Statistiques de
            temperature (TEMP.PAS, donnees dans l'executable) }
          (U = 'STORMVW.EXE') Or (U = 'TEMP.EXE') Or (U = 'QC_ASC.LST') Or
          ((Copy(U, 1, 3) = 'QC_') And (Copy(U, Length(U) - 3, 4) = '.ASC')) Or
          (U = 'OKLAHOMA.SVR') Or (U = 'KTLX.SVR') Or (U = 'TEXAS.SVR') Or (U = 'FLORIDE.SVR') Or
          (U = 'GRDLACS.SVR') Or (U = 'QUEBEC.SVR') Or
          { dossier Productivite : Maximilien CRM, Sample Accounting,
            Acrodoc, News Master et PresentPoint (depot OFFICE-0), Bloc-notes ;
            dossier Developer Kit : OS2-Zero Debugger, Web Developer,
            SQL Developer et sa commande SQLCMD (bases .MDF), PascalFlow,
            Visual Pascal (qui compile avec OS2PC.EXE) ; Traducteur de
            langue (ARGOS-TRANSLATE du depot VIE) }
          (U = 'TRANSLAT.EXE') Or (U = 'MAXIMIZE.EXE') Or (U = 'SIMPLY.EXE') Or (U = 'ACROBAT.EXE') Or (U = 'CORELDRW.EXE') Or (U = 'PSP.EXE') Or (U = 'NEWS.EXE') Or
          (U = 'POWERPNT.EXE') Or (U = 'NOTEPAD.EXE') Or (U = 'OS2DBG.EXE') Or (U = 'WEBDEV.EXE') Or
          (U = 'SQLDEV.EXE') Or (U = 'SQLCMD.EXE') Or (U = 'PF.EXE') Or
          { dossier Outils IA : Python 3 (DEV-COOLS), Sumy (OCR-0) et
            l'Agent conversationnel (LLAMA-CLI du depot VIE) }
          (U = 'PYTHON3.EXE') Or (U = 'SUMY.EXE') Or (U = 'AGENTIA.EXE') Or
          { dossier Technologie : Soufflerie (AVIONIX) et ses profils d'aile
            .PRO, VCCTL (CIMENT-0) et ses projets .VCT }
          (U = 'SOUFFLE.EXE') Or (Pos('.PRO', U) > 0) Or (U = 'VCCTL.EXE') Or (Pos('.VCT', U) > 0) Or
          { dossier Technologie : CHAIRGUN (profils .CHG) et COMSOL (modeles
            .CSM, PARAMS.TXT) de BALLISTICS-0, OpenVSP (avions .VSP) d'AVIONIX,
            CEMGEMS (recettes .CGM) de CIMENT-0 }
          (U = 'CHAIRGUN.EXE') Or (Pos('.CHG', U) > 0) Or (U = 'COMSOL.EXE') Or (Pos('.CSM', U) > 0) Or
          (U = 'PARAMS.TXT') Or (U = 'OPENVSP.EXE') Or (Pos('.VSP', U) > 0) Or
          (U = 'CEMGEMS.EXE') Or (Pos('.CGM', U) > 0) Or
          { dossier Developer Kit : GW-BASIC (depot GWBASIC-0) et ses
            programmes d'exemple .BAS (C:\GWBASIC) }
          (U = 'GWBASIC.EXE') Or (Copy(U, Length(U) - 3, 4) = '.BAS') Or
          { dossier Developer Kit : MASM (DEV-COOLS) et ses exemples .ASM
            (C:\MASM) }
          (U = 'MASM.EXE') Or (Copy(U, Length(U) - 3, 4) = '.ASM') Or
          { dossier Developer Kit : compilateur Pascal/4, ses exemples .P4 et
            ODBC.INI (C:\PASCAL4) }
          (U = 'PASCAL4.EXE') Or (Copy(U, Length(U) - 2, 3) = '.P4') Or (U = 'ODBC.INI') Or
          { dossier Developer Kit : Pascal/4 Developer (EDI de PASCAL4) et
            l'exemple ABAP/4 a importer (C:\PASCAL4\*.ABP) }
          (U = 'P4DEV.EXE') Or (Copy(U, Length(U) - 3, 4) = '.ABP') Or
          { dossier Developer Kit : SolderRun-BPM (diagrammes de flux de
            donnees, SR.PAS de CloneDRAW) }
          (U = 'SOLDERUN.EXE') Or
          { commandes d'OS/2 du systeme de base : MAKEINI (et INI.RC,
            INISYS.RC), MEM, MODE, PATCH ; dossier Productivite : PICVIEW
            (metafichiers, exemples C:\PICVIEW) ; Developer Kit : PMREXX
            (REXX sous Presentation Manager, exemples C:\PMREXX) }
          (U = 'MAKEINI.EXE') Or (U = 'INI.RC') Or (U = 'INISYS.RC') Or (U = 'MEM.EXE') Or
          (U = 'MODE.EXE') Or (U = 'PATCH.EXE') Or (U = 'PICVIEW.EXE') Or (U = 'PMREXX.EXE') Or
          { commandes d'OS/2 du systeme de base : SETVER, SHARE, SUBST,
            UNDELETE, UNPACK, VMDISK, XDFCOPY ; dossier Systeme OS2-Zero :
            TRACEFMT (tampon de tracage), VIEW (livres .INF, dont
            CMDREF.INF) ; Developer Kit : QBASIC (exemples C:\QBASIC) }
          (U = 'SETVER.EXE') Or (U = 'SHARE.EXE') Or (U = 'SUBST.EXE') Or (U = 'UNDELETE.EXE') Or
          (U = 'UNPACK.EXE') Or (U = 'VMDISK.EXE') Or (U = 'XDFCOPY.EXE') Or (U = 'TRACEFMT.EXE') Or
          (U = 'VIEW.EXE') Or (Copy(U, Length(U) - 3, 4) = '.INF') Or (U = 'QBASIC.EXE') Or
          { dossier Developer Kit : compilateur Zero C# (CSC), son EDI Zero C#
            Developer (CSDEV) et les exemples .CS (C:\CSHARP) }
          (U = 'CSC.EXE') Or (U = 'CSDEV.EXE') Or (Copy(U, Length(U) - 2, 3) = '.CS') Or
          { dossier Developer Kit : Zero Node.js (NODE, NPM, NPX) et son EDI
            Zero Node.js Developer (NODEDEV), exemples .JS dans C:\NODEJS }
          (U = 'NODE.EXE') Or (U = 'NPM.EXE') Or (U = 'NPX.EXE') Or (U = 'NODEDEV.EXE') Or
          { commandes du systeme de base portees du depot corail : archives
            (ARJ, LHICE, UNZIP), images de disquette (DISKPC, UNDISKPC), WC }
          (U = 'ARJ.EXE') Or (U = 'LHICE.EXE') Or (U = 'UNZIP.EXE') Or (U = 'DISKPC.EXE') Or
          (U = 'UNDISKPC.EXE') Or (U = 'WC.EXE') Or
          { commande GREP (portee de LINUX-0 : motifs dans les fichiers ou
            l'entree standard, a droite d'un tube) }
          (U = 'GREP.EXE') Or
          { dossier Systeme OS2-Zero : Bash plein ecran et Bash en fenetre
            (BASH.PAS, interpreteur bash) }
          (U = 'BASH.EXE') Or
          { dossier Systeme OS2-Zero : Zero PowerSheller plein ecran et en
            fenetre (ZPSHELL.PAS, interpreteur de commandes a objets) }
          (U = 'ZPSHELL.EXE') Or
          { dossier Systeme OS2-Zero : Grep pour OS2Zero (recherche de texte
            dans les fichiers, ouvert aussi par l'Explorateur) }
          (U = 'ZGREP.EXE') Or
          { dossier Productivite : Calendrier et Horloge ; dossier Systeme
            OS2-Zero : Editeur Hex (ouvert aussi par l'Explorateur) ;
            commande LINK (editeur de liens de DEV-COOLS, objets de MASM) }
          (U = 'CALENDAR.EXE') Or (U = 'HORLOGE.EXE') Or (U = 'HEXEDIT.EXE') Or (U = 'LINK.EXE') Or
          (U = 'ARCHIVE.EXE') Or
          { dossier Systeme OS2-Zero : Cleorium (gestionnaire de mots de
            passe, bases KeePass ; exemple C:\CLEORIUM\EXEMPLE.KDB) et
            Emulateur NES (ROM de demonstration C:\NES\OS2DEMO.NES ; les
            fichiers des sous-repertoires sont toujours copies) }
          (U = 'CLEORIUM.EXE') Or (U = 'NES.EXE') Or
          { commande git (Zero Git, GIT.PAS) }
          (U = 'GIT.EXE') Or
          { dossier Systeme OS2-Zero : WIN-OS/2 plein ecran et en fenetre
            (WINOS2.EXE, programmes Windows 3.x) }
          (U = 'WINOS2.EXE') Or
          { dossier Systeme OS2-Zero : Emulateur PS1 (demonstration
            C:\PS1\OS2DEMO.EXE et OS2DEMO.ISO) }
          (U = 'PS1.EXE') Or
          (U = 'VP.EXE') Then Wanted := True
  Else If (Pos('.EXE', U) > 0) And (U <> 'CMD.EXE') Then Wanted := OptUtil <> 0;
End;

{ systeme de fichiers de la partition cible (textes) }
Function FsTxt : String;
Begin
  If TgtFat Then FsTxt := 'FAT32' Else If TgtNtfs Then FsTxt := 'NTFS' Else FsTxt := 'HPFS';
End;

{ fichiers de C:\Pfx (Pfx = '' pour la racine du CD-ROM, ou 'NOM\' pour un
  sous-repertoire) ; les fichiers de la racine passent par Wanted (composants),
  ceux d'un sous-repertoire sont les exemples d'une application et sont
  toujours copies, dans le meme sous-repertoire de la cible }
Procedure AddFiles(Pfx : String);
Var H, N, Rc, Off, A, K : LongInt; S : String; Fb : Array[0..4095] Of Byte;
Begin
  H := -1; N := 1;
  Rc := DosFindFirst(Z('C:\' + Pfx + '*.*'), LongInt(@H), $27, LongInt(@Fb), 4096, LongInt(@N), 1);
  While (Rc = 0) And (N > 0) Do
  Begin
    Off := 0;
    While N > 0 Do
    Begin
      A := RdL(LongInt(@Fb) + Off + 24);
      S := '';
      For K := 0 To RdB(LongInt(@Fb) + Off + 28) - 1 Do S := S + Chr(RdB(LongInt(@Fb) + Off + 29 + K));
      If ((A And $10) = 0) And (NFiles < MaxFiles) And (Length(Pfx + S) <= 24) And
         ((Pfx <> '') Or ((Length(S) <= 16) And Wanted(S))) Then
      Begin
        FName[NFiles] := UpStr(Pfx + S);
        FSize[NFiles] := RdL(LongInt(@Fb) + Off + 16);
        TotBytes := TotBytes + FSize[NFiles];
        Inc(NFiles);
      End;
      Dec(N);
      If RdL(LongInt(@Fb) + Off) = 0 Then N := 0 Else Off := Off + RdL(LongInt(@Fb) + Off);
    End;
    N := 1;
    Rc := DosFindNext(H, LongInt(@Fb), 4096, LongInt(@N));
  End;
  If H <> -1 Then Dummy := DosFindClose(H);
End;

Procedure ListFiles;
Var H, N, Rc, Off, A, K, ND : LongInt; S : String; Fb : Array[0..4095] Of Byte;
    Dirs : Array[0..31] Of String[12];
Begin
  NFiles := 0; TotBytes := 0;
  AddFiles('');
  { sous-repertoires de la racine du CD-ROM : exemples des applications
    (C:\OPENVSP, C:\SOUFFLE, C:\VCCTL, C:\CHAIRGUN, C:\COMSOL, C:\CEMGEMS,
    C:\MATH...) ; la liste est lue avant de les parcourir }
  ND := 0;
  H := -1; N := 1;
  Rc := DosFindFirst(Z('C:\*.*'), LongInt(@H), $37, LongInt(@Fb), 4096, LongInt(@N), 1);
  While (Rc = 0) And (N > 0) Do
  Begin
    Off := 0;
    While N > 0 Do
    Begin
      A := RdL(LongInt(@Fb) + Off + 24);
      S := '';
      For K := 0 To RdB(LongInt(@Fb) + Off + 28) - 1 Do S := S + Chr(RdB(LongInt(@Fb) + Off + 29 + K));
      If ((A And $10) <> 0) And (S <> '.') And (S <> '..') And (Length(S) <= 12) And (ND < 32) Then
      Begin
        Dirs[ND] := UpStr(S);
        Inc(ND);
      End;
      Dec(N);
      If RdL(LongInt(@Fb) + Off) = 0 Then N := 0 Else Off := Off + RdL(LongInt(@Fb) + Off);
    End;
    N := 1;
    Rc := DosFindNext(H, LongInt(@Fb), 4096, LongInt(@N));
  End;
  If H <> -1 Then Dummy := DosFindClose(H);
  For K := 0 To ND - 1 Do AddFiles(Dirs[K] + '\');
End;

Function FreeKb(D : LongInt) : LongInt;
Var Fs : Array[0..5] Of LongInt;
Begin
  FreeKb := 0;
  If DosQueryFSInfo(D + 1, 1, LongInt(@Fs), 18) = 0 Then
    FreeKb := (RdL(LongInt(@Fs) + 12) * MaxI(1, RdL(LongInt(@Fs) + 4)) Div 2) * ((RdL(LongInt(@Fs) + 16) And $FFFF) Div 512);
End;

Procedure BuildPage;
Var Y, K, Hw : LongInt;
Begin
  ClearCtls;
  Dummy := WinSetWindowText(Frame, Z(TxtSetup + ' - ' + PageTitle(Page)));
  Case Page Of
    PG_WELCOME :
      Begin
        Hw := Button(40, CH - 50, 180, ID_EASY, L('Installation facile', 'Easy Installation', 'Einfache Installation',
                     'Instalaci'#162'n f'#160'cil', 'Installazione facile', 'Instalim i thjesht'#137));
        Dummy := WinSetFocus(HWND_DESKTOP, Hw);
        Hw := Button(236, CH - 50, 196, ID_ADV, L('Installation avanc'#130'e', 'Advanced Installation',
                     'Erweiterte Installation', 'Instalaci'#162'n avanzada', 'Installazione avanzata',
                     'Instalim i avancuar'));
        Hw := Button(CW - 140, CH - 50, 100, ID_QUIT, L('Quitter', 'Exit', 'Beenden', 'Salir', 'Esci', 'Dil'));
      End;
    PG_CONFIG :
      Begin
        Hw := Button(40, CH - 40, 90, ID_OK, 'OK');
        Dummy := WinSetFocus(HWND_DESKTOP, Hw);
        Hw := Button(150, CH - 40, 0, ID_BACK, TxtPrev);
        Hw := Button(CW - 130, CH - 40, 90, ID_HELP, TxtHelp);
      End;
    PG_DISK :
      Begin
        ScanDisks;
        Hw := AddCtl(WC_LISTBOX, WS_TABSTOP, 16, 92, CW - 32, 150, ID_PLIST, '');
        Hw := AddCtl(WC_ENTRYFIELD, WS_TABSTOP Or ES_AUTOSCROLL Or ES_MARGIN, 16 + 15 * 8, 254, 80, 22, ID_PSIZE, '');
        Hw := Button(240, 252, 0, ID_PCREATE, L('Cr'#130'er', 'Create', 'Erstellen', 'Crear', 'Crea', 'Krijo'));
        Hw := Button(360, 252, 0, ID_PDELETE, L('Supprimer', 'Delete', 'L'#148'schen', 'Eliminar', 'Elimina', 'Fshi'));
        Hw := Button(40, CH - 40, 0, ID_PINSTALL, L('Installer sur cette partition', 'Install on this partition',
                     'Auf dieser Partition installieren', 'Instalar en esta partici'#162'n', 'Installa su questa partizione',
                     'Instalo n'#137' k'#137't'#137' ndarje'));
        Hw := Button(320, CH - 40, 0, ID_PPREV, TxtPrev);
        Hw := Button(CW - 110, CH - 40, 80, ID_HELP, TxtHelp);
        If NDiskT > 1 Then Hw := Button(CW - 120, 52, 100, ID_PNEXT, L('Disque suivant', 'Next disk', 'N'#132'chste',
                                        'Siguiente', 'Successivo', 'Tjetri'));
        If NDiskT > 0 Then FillPartList;
        Dummy := WinSetFocus(HWND_DESKTOP, Ctl[0]);
      End;
    PG_FORMAT :
      Begin
        Hw := Check(30, 110, ID_FHPFS, L('HPFS - syst'#138'me de fichiers haute performance (recommand'#130')',
                    'HPFS - High Performance File System (recommended)', 'HPFS - High Performance File System (empfohlen)',
                    'HPFS - sistema de archivos de alto rendimiento', 'HPFS - file system ad alte prestazioni',
                    'HPFS - sistem skedar'#137'sh me performanc'#137' t'#137' lart'#137), Not TgtNtfs And Not TgtFat,
                    BS_AUTORADIOBUTTON Or WS_GROUP);
        Hw := Check(30, 134, ID_FNTFS, L('NTFS - partage avec Windows et Linux (NTFS.IFS)',
                    'NTFS - shared with Windows and Linux (NTFS.IFS)', 'NTFS - mit Windows und Linux teilbar (NTFS.IFS)',
                    'NTFS - compartido con Windows y Linux (NTFS.IFS)', 'NTFS - condiviso con Windows e Linux (NTFS.IFS)',
                    'NTFS - i ndar'#137' me Windows dhe Linux (NTFS.IFS)'), TgtNtfs And Not TgtFat, BS_AUTORADIOBUTTON);
        Hw := Check(30, 158, ID_FFAT, L('FAT32 - lisible partout : DOS, Windows, Linux (FAT32.IFS)',
                    'FAT32 - readable everywhere: DOS, Windows, Linux (FAT32.IFS)',
                    'FAT32 - '#129'berall lesbar: DOS, Windows, Linux (FAT32.IFS)',
                    'FAT32 - legible en DOS, Windows y Linux (FAT32.IFS)', 'FAT32 - leggibile da DOS, Windows e Linux (FAT32.IFS)',
                    'FAT32 - lexohet nga DOS, Windows, Linux (FAT32.IFS)'), TgtFat, BS_AUTORADIOBUTTON);
        Hw := Check(30, 190, ID_FKEEP, L('Ne pas formater : garder les fichiers existants (HPFS, NTFS, FAT32)',
                    'Do not format: keep the existing files (HPFS, NTFS, FAT32)', 'Nicht formatieren: Dateien behalten',
                    'No formatear: conservar los archivos', 'Non formattare: conservare i file',
                    'Mos e formato: ruaj skedar'#137't'), False, BS_AUTOCHECKBOX);
        If TgtDrive < 2 Then Dummy := WinEnableWindow(Hw, 0);
        Hw := AddCtl(WC_ENTRYFIELD, WS_TABSTOP Or ES_AUTOSCROLL Or ES_MARGIN, 30 + 20 * 8, 226, 140, 22, ID_FLABEL,
                     'OS2-0');
        Hw := Button(40, CH - 40, 0, ID_FGO, L('Formater', 'Format', 'Formatieren', 'Formatear', 'Formatta', 'Formato'));
        Dummy := WinSetFocus(HWND_DESKTOP, Hw);
        Hw := Button(220, CH - 40, 0, ID_BACK, TxtPrev);
        Hw := Button(CW - 110, CH - 40, 80, ID_HELP, TxtHelp);
      End;
    PG_COMP :
      Begin
        Y := 90;
        Hw := Check(30, Y, ID_CBASE, L('Syst'#138'me de base et Presentation Manager', 'Base system and Presentation Manager',
                    'Basissystem und Presentation Manager', 'Sistema base y Presentation Manager',
                    'Sistema di base e Presentation Manager', 'Sistemi baz'#137' dhe Presentation Manager'), True,
                    BS_AUTOCHECKBOX);
        Dummy := WinEnableWindow(Hw, 0);
        Hw := Check(30, Y + 26, ID_CDESK, L('Bureau (Workplace Shell) et LaunchPad', 'Desktop (Workplace Shell) and LaunchPad',
                    'Arbeitsoberfl'#132'che und LaunchPad', 'Escritorio y LaunchPad', 'Scrivania e LaunchPad',
                    'Desktopi dhe LaunchPad'), OptDesk <> 0, BS_AUTOCHECKBOX);
        Hw := Check(30, Y + 52, ID_CUTIL, L('Utilitaires (ATTRIB, XCOPY, EDLIN...)', 'Utilities (ATTRIB, XCOPY, EDLIN...)',
                    'Dienstprogramme (ATTRIB, XCOPY...)', 'Utilidades (ATTRIB, XCOPY...)', 'Utilit'#133' (ATTRIB, XCOPY...)',
                    'Mjete (ATTRIB, XCOPY...)'), OptUtil <> 0, BS_AUTOCHECKBOX);
        Hw := Check(30, Y + 78, ID_CTEST, L('Programmes d''essai des biblioth'#138'ques (TEST*.EXE)',
                    'Library test programs (TEST*.EXE)', 'Testprogramme (TEST*.EXE)', 'Programas de prueba (TEST*.EXE)',
                    'Programmi di prova (TEST*.EXE)', 'Programe prove (TEST*.EXE)'), OptTest <> 0, BS_AUTOCHECKBOX);
        Hw := Check(30, Y + 104, ID_CRAM, L('Disque virtuel en m'#130'moire de 4 Mo', 'Virtual disk in memory (4 MB)',
                    'Virtuelle Platte im Speicher (4 MB)', 'Disco virtual en memoria (4 MB)',
                    'Disco virtuale in memoria (4 MB)', 'Disk virtual n'#137' kujtes'#137' (4 MB)'), OptRam <> 0,
                    BS_AUTOCHECKBOX);
        Hw := Check(30, Y + 130, ID_CGAMES, L('Jeux et loisirs (Klondike, Echecs, Astromancie, Onirologie...)',
                    'Games and leisure (Klondike, Chess, Astromancie, Onirologie...)',
                    'Spiele und Freizeit (Klondike, Schach, Astromancie...)',
                    'Juegos y ocio (Klondike, Ajedrez, Astromancie...)',
                    'Giochi e svago (Klondike, Scacchi, Astromancie...)',
                    'Loj'#137'ra dhe kalim kohe (Klondike, Shah...)'), OptGames <> 0, BS_AUTOCHECKBOX);
        Hw := Check(30, Y + 156, ID_CMM, L('Multim'#130'dia (Audio num'#130'rique, Lecteur MP3, Notator, cartes son)',
                    'Multimedia (Digital Audio, MP3 Player, Notator, sound cards)',
                    'Multimedia (Digital Audio, MP3-Player, Notator, Soundkarten)',
                    'Multimedia (Audio digital, Reproductor MP3, Notator, sonido)',
                    'Multimedia (Audio digitale, Lettore MP3, Notator, schede audio)',
                    'Multimedia (Audio dixhital, Lexuesi MP3, Notator, kartat e z'#137'rit)'), OptMM <> 0, BS_AUTOCHECKBOX);
        Hw := Check(30, Y + 182, ID_CNET, L('R'#130'seau TCP/IP (PRO/1000, PCnet ; Outlink, lecteurs r'#130'seau SMB, PING)',
                    'TCP/IP networking (PRO/1000, PCnet ; Outlink, SMB network drives, PING)',
                    'TCP/IP-Netzwerk (PRO/1000, PCnet ; Outlink)', 'Red TCP/IP (PRO/1000, PCnet ; Outlink)',
                    'Rete TCP/IP (PRO/1000, PCnet ; Outlink)', 'Rrjeti TCP/IP (PRO/1000, PCnet ; Outlink)'), OptNet <> 0,
                    BS_AUTOCHECKBOX);
        Hw := Button(40, CH - 40, 0, ID_CGO, L('Installer', 'Install', 'Installieren', 'Instalar', 'Installa', 'Instalo'));
        Dummy := WinSetFocus(HWND_DESKTOP, Hw);
        Hw := Button(220, CH - 40, 0, ID_BACK, TxtPrev);
        Hw := Button(CW - 110, CH - 40, 80, ID_HELP, TxtHelp);
      End;
    PG_DONE :
      Begin
        Hw := Button((CW - 180) Div 2, CH - 50, 180, ID_REBOOT, L('Red'#130'marrer', 'Restart', 'Neu starten',
                     'Reiniciar', 'Riavvia', 'Rinis'));
        Dummy := WinSetFocus(HWND_DESKTOP, Hw);
      End;
  End;
  Dummy := WinInvalidateRect(Client, 0, 1);
End;

Procedure GoPage(P : LongInt);
Begin
  Page := P;
  StatusMsg := '';
  BuildPage;
End;

{ ==================================================================== }
{ Dessin des pages                                                      }
{ ==================================================================== }

Procedure PaintWelcome(Hps : LongInt);
Var K, H : LongInt;
Begin
  For K := 0 To 4 Do
  Begin
    Case K Of
      0 : H := CLR_RED;
      1 : H := CLR_YELLOW;
      2 : H := CLR_CYAN;
      3 : H := CLR_GREEN;
    Else
      H := CLR_DARKBLUE;
    End;
    Ring(Hps, CW Div 2 - 70 + K * 26, CH - 70 + (K Mod 2) * 10, H);
  End;
  TextCenter(Hps, 80, L('Bienvenue dans OS/2-0', 'Welcome to OS/2-0', 'Willkommen bei OS/2-0', 'Bienvenido a OS/2-0',
             'Benvenuto in OS/2-0', 'Mir'#137' se vini n'#137' OS/2-0'), CLR_DARKBLUE);
  H := WrapAt(Hps, 30, 116, (CW - 60) Div 8, L(
    'Ce programme installe OS/2-0 sur un disque dur de votre ordinateur. OS/2-0 d'#130'marrera ensuite du disque dur, '
    + 'sans le CD-ROM.',
    'This program installs OS/2-0 on a hard disk of your computer. OS/2-0 will then start from the hard disk, '
    + 'without the CD-ROM.',
    'Dieses Programm installiert OS/2-0 auf einer Festplatte. OS/2-0 startet danach von der Festplatte, ohne CD-ROM.',
    'Este programa instala OS/2-0 en un disco duro. OS/2-0 arrancar'#160' despu'#130's desde el disco duro, sin el CD-ROM.',
    'Questo programma installa OS/2-0 su un disco fisso. OS/2-0 si avvier'#133' poi dal disco fisso, senza CD-ROM.',
    'Ky program instalon OS/2-0 n'#137' nj'#137' disk t'#137' kompjuterit. M'#137' pas OS/2-0 do t'#137' niset nga disku, pa CD-ROM.'),
    CLR_BLACK);
  H := WrapAt(Hps, 30, 116 + H + 12, (CW - 60) Div 8, L(
    'Installation facile : OS/2-0 utilise le premier disque dur (partition HPFS existante ou tout l''espace libre) et '
    + 'les choix par d'#130'faut. Installation avanc'#130'e : vous partitionnez le disque, choisissez le formatage et les '
    + 'composants.',
    'Easy Installation: OS/2-0 uses the first hard disk (existing HPFS partition or all the free space) and the default '
    + 'choices. Advanced Installation: you partition the disk and choose the formatting and the components.',
    'Einfache Installation: erste Festplatte und Standardwerte. Erweiterte Installation: Sie partitionieren die '
    + 'Festplatte und w'#132'hlen Formatierung und Komponenten.',
    'Instalaci'#162'n f'#160'cil: primer disco duro y valores por defecto. Instalaci'#162'n avanzada: usted crea las '
    + 'particiones y elige el formateo y los componentes.',
    'Installazione facile: primo disco fisso e scelte predefinite. Installazione avanzata: si creano le partizioni e '
    + 'si scelgono formattazione e componenti.',
    'Instalim i thjesht'#137': disku i par'#137' dhe zgjedhjet e paracaktuara. Instalim i avancuar: ju ndani diskun '
    + 'dhe zgjidhni formatimin dhe p'#137'rb'#137'r'#137'sit.'), CLR_BLACK);
  If NDiskT = 0 Then
    H := WrapAt(Hps, 30, CH - 110, (CW - 60) Div 8, L('Aucun disque dur IDE ou SATA n''a '#130't'#130' trouv'#130'.',
         'No IDE or SATA hard disk was found.', 'Keine IDE- oder SATA-Festplatte gefunden.', 'No se encontr'#162' ning'#163'n disco duro IDE o SATA.',
         'Nessun disco fisso IDE o SATA trovato.', 'Nuk u gjet asnj'#137' disk IDE ose SATA.'), CLR_DARKRED);
End;

Procedure PaintConfig(Hps : LongInt);
Var I, X, Y, H, B : LongInt;
Begin
  H := WrapAt(Hps, 12, 4, (CW - 24) Div 8, L(
    'Si les choix suivants sont corrects, s'#130'lectionnez OK. Pour modifier un choix, s'#130'lectionnez l''ic'#147'ne '
    + 'qui le pr'#130'c'#138'de.',
    'If the following hardware and country choices are correct, select OK. To change a choice, select the icon next to it.',
    'Wenn die folgenden Angaben stimmen, w'#132'hlen Sie OK. Zum '#142'ndern das Symbol daneben ausw'#132'hlen.',
    'Si las opciones siguientes son correctas, seleccione OK. Para cambiar una opci'#162'n, seleccione su icono.',
    'Se le scelte seguenti sono corrette, selezionare OK. Per cambiarne una, selezionare la sua icona.',
    'N'#137'se zgjedhjet e m'#137'poshtme jan'#137' t'#137' sakta, zgjidhni OK. P'#137'r t'#137' ndryshuar nj'#137' '
    + 'zgjedhje, zgjidhni ikon'#137'n e saj.'), CLR_DARKBLUE);
  Group(Hps, 8, 40, CW - 16, 84, L('Param'#138'tres r'#130'gionaux', 'Locale', 'Gebietsschema', 'Configuraci'#162'n regional',
        'Impostazioni locali', 'Cil'#137'simet vendore'));
  Group(Hps, 8, 128, CW - 16, 84, L('Syst'#138'me', 'System', 'System', 'Sistema', 'Sistema', 'Sistemi'));
  Group(Hps, 8, 216, CW - 16, 124, L('P'#130'riph'#130'riques install'#130's', 'Currently Installed Peripherals',
        'Installierte Peripherieger'#132'te', 'Perif'#130'ricos instalados', 'Periferiche installate',
        'Pajisjet e instaluara'));
  For I := 0 To NCfg - 1 Do
  Begin
    X := CfgX[I]; Y := CfgY[I];
    DrawIcon(Hps, I, X, Y);
    TextAt(Hps, X + 36, Y - 2, CfgTitle(I), CLR_DARKBLUE, CLR_PALEGRAY);
    If CfgSpin[I] Then
    Begin
      { champ a fleches (comme les champs de Warp) }
      B := CH - Y - 34;
      FBox(Hps, X + 36, B, X + 36 + 200, B + 18, CLR_WHITE, CLR_DARKGRAY);
      TextAt(Hps, X + 40, Y + 16, Copy(CfgText(I, CfgVal[I]), 1, 22), CLR_BLACK, CLR_WHITE);
      FBox(Hps, X + 238, B + 9, X + 250, B + 18, CLR_PALEGRAY, CLR_DARKGRAY);
      FBox(Hps, X + 238, B, X + 250, B + 8, CLR_PALEGRAY, CLR_DARKGRAY);
      GLn(Hps, X + 241, B + 11, X + 244, B + 16, CLR_BLACK); GLn(Hps, X + 244, B + 16, X + 247, B + 11, CLR_BLACK);
      GLn(Hps, X + 241, B + 7, X + 244, B + 2, CLR_BLACK); GLn(Hps, X + 244, B + 2, X + 247, B + 7, CLR_BLACK);
    End
    Else TextAt(Hps, X + 36, Y + 14, Copy(CfgText(I, CfgVal[I]), 1, 30), CLR_BLACK, CLR_PALEGRAY);
  End;
End;

Procedure PaintDisk(Hps : LongInt);
Var S : String; H : LongInt;
Begin
  H := WrapAt(Hps, 16, 4, (CW - 32) Div 8, L(
    'Choisissez la partition o'#151' installer OS/2-0. Pour cr'#130'er une partition HPFS, choisissez un espace libre, '
    + 'indiquez sa taille en Mo et s'#130'lectionnez Cr'#130'er.',
    'Select the partition where OS/2-0 is to be installed. To create an HPFS partition, select a free space, enter its '
    + 'size in MB and select Create.',
    'W'#132'hlen Sie die Partition f'#129'r OS/2-0. Zum Erstellen einer HPFS-Partition freien Speicher w'#132'hlen, '
    + 'Gr'#148#225'e in MB eingeben und Erstellen w'#132'hlen.',
    'Elija la partici'#162'n donde instalar OS/2-0. Para crear una partici'#162'n HPFS, elija un espacio libre, indique '
    + 'su tama'#164'o en MB y seleccione Crear.',
    'Scegliere la partizione dove installare OS/2-0. Per creare una partizione HPFS, scegliere uno spazio libero, '
    + 'indicarne la dimensione in MB e selezionare Crea.',
    'Zgjidhni ndarjen ku do t'#137' instalohet OS/2-0. P'#137'r t'#137' krijuar nj'#137' ndarje HPFS, zgjidhni nj'#137' '
    + 'hap'#137'sir'#137' t'#137' lir'#137', shkruani madh'#137'sin'#137' n'#137' MB dhe zgjidhni Krijo.'), CLR_DARKBLUE);
  If NDiskT = 0 Then
  Begin
    TextAt(Hps, 16, 60, L('Aucun disque dur IDE ou SATA.', 'No IDE or SATA hard disk.', 'Keine IDE- oder SATA-Festplatte.', 'Ning'#163'n disco duro IDE o SATA.',
           'Nessun disco fisso IDE o SATA.', 'Asnj'#137' disk IDE ose SATA.'), CLR_DARKRED, CLR_PALEGRAY);
    Exit;
  End;
  S := L('Disque ', 'Disk ', 'Platte ', 'Disco ', 'Disco ', 'Disku ') + IStr(DiskCur + 1) + ' / ' + IStr(NDiskT) + ' : ' +
       DiskModel[DiskCur] + ', ' + IStr(Mb(DiskSec[DiskCur])) + ' Mo';
  TextAt(Hps, 16, 56, Copy(S, 1, 60), CLR_BLACK, CLR_PALEGRAY);
  TextAt(Hps, 16, 74, L('Partition / type / unit'#130' / taille', 'Partition / type / drive / size',
         'Partition / Typ / Laufwerk / Gr'#148#225'e', 'Partici'#162'n / tipo / unidad / tama'#164'o',
         'Partizione / tipo / unit'#133' / dimensione', 'Ndarja / lloji / nj'#137'sia / madh'#137'sia'), CLR_DARKGRAY,
         CLR_PALEGRAY);
  TextAt(Hps, 16, 257, L('Taille (Mo) :', 'Size (MB):', 'Gr'#148#225'e (MB):', 'Tama'#164'o (MB):', 'Dimensione (MB):',
         'Madh'#137'sia (MB):'), CLR_BLACK, CLR_PALEGRAY);
  If StatusMsg <> '' Then H := WrapAt(Hps, 16, 290, (CW - 32) Div 8, StatusMsg, CLR_DARKRED);
End;

Procedure PaintFormat(Hps : LongInt);
Var S : String; H : LongInt;
Begin
  S := L('Partition choisie : ', 'Selected partition: ', 'Gew'#132'hlte Partition: ', 'Partici'#162'n elegida: ',
         'Partizione scelta: ', 'Ndarja e zgjedhur: ') + L('disque ', 'disk ', 'Platte ', 'disco ', 'disco ', 'disku ') +
       IStr(DiskCur + 1) + ', ' + IStr(Mb(TgtCount)) + ' Mo';
  If TgtDrive >= 2 Then S := S + ' (' + Chr(65 + TgtDrive) + ':)';
  TextAt(Hps, 30, 20, S, CLR_BLACK, CLR_PALEGRAY);
  TextAt(Hps, 30, 80, L('Syst'#138'me de fichiers :', 'File system:', 'Dateisystem:', 'Sistema de archivos:',
         'File system:', 'Sistemi i skedar'#137've:'), CLR_DARKBLUE, CLR_PALEGRAY);
  TextAt(Hps, 30, 229, L('Nom du volume :', 'Volume label:', 'Datentr'#132'gername:', 'Etiqueta:', 'Etichetta:',
         'Emri i v'#137'llimit:'), CLR_BLACK, CLR_PALEGRAY);
  H := WrapAt(Hps, 30, 262, (CW - 60) Div 8, L(
    'Attention : le formatage efface toutes les donn'#130'es de la partition.',
    'Warning: formatting erases all the data on the partition.',
    'Achtung: Formatieren l'#148'scht alle Daten der Partition.',
    'Atenci'#162'n: el formateo borra todos los datos de la partici'#162'n.',
    'Attenzione: la formattazione cancella tutti i dati della partizione.',
    'Kujdes: formatimi fshin t'#137' gjitha t'#137' dh'#137'nat e ndarjes.'), CLR_DARKRED);
  If StatusMsg <> '' Then H := WrapAt(Hps, 30, 300, (CW - 60) Div 8, StatusMsg, CLR_DARKBLUE);
End;

Procedure PaintComp(Hps : LongInt);
Var H, Need, K : LongInt;
Begin
  H := WrapAt(Hps, 30, 20, (CW - 60) Div 8, L(
    'Choisissez les composants d''OS/2-0 '#133' installer sur l''unit'#130' ',
    'Select the OS/2-0 components to install on drive ', 'W'#132'hlen Sie die Komponenten f'#129'r Laufwerk ',
    'Elija los componentes a instalar en la unidad ', 'Scegliere i componenti da installare sull''unit'#133' ',
    'Zgjidhni p'#137'rb'#137'r'#137'sit p'#137'r nj'#137'sin'#137' ') + Chr(65 + TgtDrive) + ':.', CLR_DARKBLUE);
  ListFiles;
  Need := TotBytes Div 1024;
  TextAt(Hps, 30, 314, L('Espace n'#130'cessaire : ', 'Space needed: ', 'Ben'#148'tigter Platz: ', 'Espacio necesario: ',
         'Spazio necessario: ', 'Hap'#137'sira e nevojshme: ') + IStr(Need) + ' Ko', CLR_BLACK, CLR_PALEGRAY);
  K := FreeKb(TgtDrive);
  TextAt(Hps, 30, 332, L('Espace disponible : ', 'Space available: ', 'Verf'#129'gbarer Platz: ', 'Espacio disponible: ',
         'Spazio disponibile: ', 'Hap'#137'sira e lir'#137': ') + IStr(K) + ' Ko', CLR_BLACK, CLR_PALEGRAY);
End;

{ largeur remplie de la barre de progression (pels) }
Function BarFill : LongInt;
Var Wd : LongInt;
Begin
  Wd := CW - 64;
  If CopyStep >= CS_DIRS Then BarFill := Wd
  Else If TotBytes > 0 Then BarFill := (Wd * (DoneBytes Div 1024)) Div MaxI(1, TotBytes Div 1024)
  Else BarFill := 0;
End;

Procedure PaintCopy(Hps : LongInt);
Var X1, X2, Y1, Y2, Fill, X, Y, K, C : LongInt;
Begin
  { imprimante et disque (icone de Warp) }
  FBox(Hps, CW Div 2 - 14, CH - 52, CW Div 2 + 14, CH - 34, CLR_PALEGRAY, CLR_BLACK);
  FBox(Hps, CW Div 2 - 8, CH - 34, CW Div 2 + 8, CH - 24, CLR_WHITE, CLR_BLACK);
  GLn(Hps, CW Div 2 - 10, CH - 44, CW Div 2 + 10, CH - 44, CLR_DARKGRAY);
  TextCenter(Hps, 70, L('Transfert des fichiers sur votre disque dur.', 'Transferring files to your hard disk.',
             'Dateien werden auf die Festplatte kopiert.', 'Transfiriendo archivos a su disco duro.',
             'Trasferimento dei file sul disco fisso.', 'Skedar'#137't po transferohen n'#137' diskun tuaj.'),
             CLR_DARKBLUE);
  TextCenter(Hps, 90, L('Veuillez patienter...', 'Please wait...', 'Bitte warten...', 'Espere por favor...',
             'Attendere prego...', 'Ju lutemi prisni...'), CLR_DARKBLUE);
  TextAt(Hps, 30, 140, L('Fichier courant :', 'Current File:', 'Aktuelle Datei:', 'Archivo actual:', 'File corrente:',
         'Skedari aktual:'), CLR_DARKBLUE, CLR_PALEGRAY);
  TextAt(Hps, 30, 158, CurName, CLR_DARKBLUE, CLR_PALEGRAY);
  { barre de progression : logos OS/2 sur fond noir }
  X1 := 30; X2 := CW - 30; Y2 := CH - 200; Y1 := Y2 - 64;
  FBox(Hps, X1, Y1, X2, Y2, CLR_BLACK, CLR_DARKCYAN);
  FBox(Hps, X1 + 2, Y2 - 12, X2 - 2, Y2 - 2, CLR_PALEGRAY, CLR_PALEGRAY);
  Fill := BarFill;
  ShownFill := Fill Div 14; ShownName := CurName;
  X := X1 + 4; K := 0;
  While X + 22 <= X1 + 2 + Fill Do
  Begin
    Case K Mod 5 Of
      0 : C := CLR_RED;
      1 : C := CLR_YELLOW;
      2 : C := CLR_CYAN;
      3 : C := CLR_GREEN;
    Else
      C := CLR_WHITE;
    End;
    If Odd(K) Then Y := Y1 + 4 Else Y := Y1 + 20;
    Ring(Hps, X, Y, C);
    X := X + 14; Inc(K);
  End;
  TextAt(Hps, X1, CH - Y1 + 2, '0%', CLR_BLACK, CLR_PALEGRAY);
  TextAt(Hps, (X1 + X2) Div 2 - 12, CH - Y1 + 2, '50%', CLR_BLACK, CLR_PALEGRAY);
  TextAt(Hps, X2 - 32, CH - Y1 + 2, '100%', CLR_BLACK, CLR_PALEGRAY);
End;

Procedure PaintDone(Hps : LongInt);
Var H : LongInt;
Begin
  If CopyErr <> '' Then
  Begin
    TextCenter(Hps, 40, L('L''installation a '#130'chou'#130'.', 'The installation failed.', 'Die Installation ist fehlgeschlagen.',
               'La instalaci'#162'n ha fallado.', 'L''installazione non '#138' riuscita.', 'Instalimi d'#137'shtoi.'),
               CLR_DARKRED);
    H := WrapAt(Hps, 30, 80, (CW - 60) Div 8, CopyErr, CLR_BLACK);
    Exit;
  End;
  TextCenter(Hps, 40, L('L''installation d''OS/2-0 est termin'#130'e.', 'The installation of OS/2-0 is complete.',
             'Die Installation von OS/2-0 ist abgeschlossen.', 'La instalaci'#162'n de OS/2-0 ha terminado.',
             'L''installazione di OS/2-0 '#138' completata.', 'Instalimi i OS/2-0 p'#137'rfundoi.'), CLR_DARKBLUE);
  H := WrapAt(Hps, 30, 80, (CW - 60) Div 8, IStr(CopiedFiles) + L(' fichiers copi'#130's (', ' files copied (',
       ' Dateien kopiert (', ' archivos copiados (', ' file copiati (', ' skedar'#137' u kopjuan (') + IStr(TotBytes Div 1024) +
       ' Ko). ' + L('Le disque dur d'#130'marre maintenant OS/2-0 : la partition ' + FsTxt + ' sera l''unit'#130' C:.',
       'The hard disk now starts OS/2-0: the ' + FsTxt + ' partition will be drive C:.',
       'Die Festplatte startet jetzt OS/2-0: die ' + FsTxt + '-Partition wird Laufwerk C:.',
       'El disco duro arranca ahora OS/2-0: la partici'#162'n ' + FsTxt + ' ser'#160' la unidad C:.',
       'Il disco fisso avvia ora OS/2-0: la partizione ' + FsTxt + ' sar'#133' l''unit'#133' C:.',
       'Disku nis tani OS/2-0: ndarja ' + FsTxt + ' do t'#137' jet'#137' nj'#137'sia C:.'), CLR_BLACK);
  H := WrapAt(Hps, 30, 170, (CW - 60) Div 8, L(
    'Retirez le CD-ROM du lecteur, puis s'#130'lectionnez Red'#130'marrer. La langue (' + LangName(Lang) + ') et les '
    + 'autres r'#130'glages pourront '#136'tre modifi'#130's dans la Configuration du syst'#138'me.',
    'Remove the CD-ROM from the drive, then select Restart. The language (' + LangName(Lang) + ') and the other '
    + 'settings can be changed later in System Setup.',
    'Entnehmen Sie die CD-ROM und w'#132'hlen Sie Neu starten. Die Sprache (' + LangName(Lang) + ') kann sp'#132'ter in '
    + 'der Systemkonfiguration ge'#132'ndert werden.',
    'Retire el CD-ROM y seleccione Reiniciar. El idioma (' + LangName(Lang) + ') se puede cambiar despu'#130's en la '
    + 'Configuraci'#162'n del sistema.',
    'Rimuovere il CD-ROM e selezionare Riavvia. La lingua (' + LangName(Lang) + ') si potr'#133' cambiare nella '
    + 'Configurazione del sistema.',
    'Hiqni CD-ROM dhe zgjidhni Rinis. Gjuha (' + LangName(Lang) + ') mund t'#137' ndryshohet m'#137' von'#137' n'#137' '
    + 'Konfigurimin e sistemit.'), CLR_BLACK);
End;

Procedure PaintPage(H : LongInt);
Var Hps : LongInt; Rc : Array[0..3] Of LongInt;
Begin
  Hps := WinBeginPaint(H, 0, 0);
  If Hps = 0 Then Exit;
  Dummy := WinQueryWindowRect(H, LongInt(@Rc));
  Dummy := WinFillRect(Hps, LongInt(@Rc), CLR_PALEGRAY);
  Case Page Of
    PG_WELCOME : PaintWelcome(Hps);
    PG_CONFIG : PaintConfig(Hps);
    PG_DISK : PaintDisk(Hps);
    PG_FORMAT : PaintFormat(Hps);
    PG_COMP : PaintComp(Hps);
    PG_COPY : PaintCopy(Hps);
    PG_DONE : PaintDone(Hps);
  End;
  Dummy := WinEndPaint(Hps);
End;

{ ==================================================================== }
{ Configuration du systeme                                              }
{ ==================================================================== }

Procedure InitConfig;
Var K, N, M : LongInt; Q : Array[0..7] Of LongInt; Dup : Boolean;
Begin
  For K := 0 To NCfg - 1 Do
  Begin
    CfgVal[K] := 0; CfgCnt[K] := 1; CfgSpin[K] := False;
  End;
  CfgCnt[CF_COUNTRY] := NCountry; CfgCnt[CF_KBD] := NCountry; CfgCnt[CF_LANG] := NLang;
  CfgCnt[CF_MOUSE] := 2; CfgCnt[CF_SERIAL] := 2; CfgCnt[CF_APM] := 2; CfgCnt[CF_CDROM] := 3;
  CfgCnt[CF_PRINTER] := 2; CfgCnt[CF_MMEDIA] := 5; CfgCnt[CF_SCSI] := 2;
  CfgSpin[CF_CDROM] := True; CfgSpin[CF_PRINTER] := True; CfgSpin[CF_MMEDIA] := True; CfgSpin[CF_SCSI] := True;
  CfgVal[CF_LANG] := Lang; CfgVal[CF_COUNTRY] := DefCountry[Lang]; CfgVal[CF_KBD] := DefCountry[Lang];
  { affichage : VGA, puis les modes VESA de 800 x 600 au moins (256
    couleurs et plus) }
  NDisp := 1; DispW[0] := 640; DispH[0] := 480; DispB[0] := 4;
  K := 1;
  M := 0;
  While (K <= 200) And (NDisp < 32) And (M = 0) Do
  Begin
    FillChar(Q, SizeOf(Q), 0);
    If VioQueryModes(K, LongInt(@Q)) = 0 Then M := 1
    Else
    Begin
      Dup := False;
      For N := 0 To NDisp - 1 Do
        If (DispW[N] = Q[0]) And (DispH[N] = Q[1]) And (DispB[N] = Q[2]) Then Dup := True;
      If (Not Dup) And (Q[0] >= 800) And (Q[0] <= 1280) And ((Q[2] = 8) Or (Q[2] = 16) Or (Q[2] = 32)) Then
      Begin
        DispW[NDisp] := Q[0]; DispH[NDisp] := Q[1]; DispB[NDisp] := Q[2];
        Inc(NDisp);
      End;
    End;
    Inc(K);
  End;
  CfgCnt[CF_DISP] := NDisp;
  { positions : deux colonnes ; parametres regionaux, systeme, peripheriques }
  CfgX[CF_COUNTRY] := 16; CfgY[CF_COUNTRY] := 58;
  CfgX[CF_KBD] := 300; CfgY[CF_KBD] := 58;
  CfgX[CF_LANG] := 16; CfgY[CF_LANG] := 92;
  CfgX[CF_MOUSE] := 16; CfgY[CF_MOUSE] := 146;
  CfgX[CF_DISP] := 300; CfgY[CF_DISP] := 146;
  CfgX[CF_SERIAL] := 16; CfgY[CF_SERIAL] := 180;
  CfgX[CF_DISP2] := 300; CfgY[CF_DISP2] := 180;
  CfgX[CF_APM] := 16; CfgY[CF_APM] := 234;
  CfgX[CF_PCMCIA] := 300; CfgY[CF_PCMCIA] := 234;
  CfgX[CF_CDROM] := 16; CfgY[CF_CDROM] := 268;
  CfgX[CF_PRINTER] := 300; CfgY[CF_PRINTER] := 268;
  CfgX[CF_MMEDIA] := 16; CfgY[CF_MMEDIA] := 302;
  CfgX[CF_SCSI] := 300; CfgY[CF_SCSI] := 302;
End;

{ clic dans la page de configuration : icone ou titre -> liste ; fleches }
Procedure ConfigClick(X, Y : LongInt);
Var I, T : LongInt;
Begin
  T := CH - Y;          { distance depuis le haut }
  For I := 0 To NCfg - 1 Do
  Begin
    If (X >= CfgX[I]) And (X < CfgX[I] + 28) And (T >= CfgY[I]) And (T < CfgY[I] + 28) Then
    Begin
      If CfgCnt[I] > 1 Then Dummy := WinPostMsg(Client, WM_OPENCHOICE, I, 0);
      Exit;
    End;
    If (X >= CfgX[I] + 36) And (X < CfgX[I] + 36 + Length(CfgTitle(I)) * 8) And (T >= CfgY[I] - 2) And
       (T < CfgY[I] + 14) Then
    Begin
      If CfgCnt[I] > 1 Then Dummy := WinPostMsg(Client, WM_OPENCHOICE, I, 0);
      Exit;
    End;
    If CfgSpin[I] And (X >= CfgX[I] + 238) And (X <= CfgX[I] + 250) And (T >= CfgY[I] + 16) And (T <= CfgY[I] + 34) Then
    Begin
      If T < CfgY[I] + 25 Then CfgVal[I] := (CfgVal[I] + 1) Mod CfgCnt[I]
      Else CfgVal[I] := (CfgVal[I] + CfgCnt[I] - 1) Mod CfgCnt[I];
      If I = CF_COUNTRY Then CountryKbd;
      Dummy := WinInvalidateRect(Client, 0, 1);
      Exit;
    End;
  End;
End;

{ ==================================================================== }
{ Partition cible : choix, creation, formatage                          }
{ ==================================================================== }

Procedure SetStatus(S : String);
Begin
  StatusMsg := S;
  Dummy := WinInvalidateRect(Client, 0, 1);
End;

Function SelectedRow : LongInt;
Begin
  SelectedRow := -1;
  If (Page = PG_DISK) And (NCtl > 0) Then SelectedRow := WinSendMsg(Ctl[0], LM_QUERYSELECTION, -1, 0);
End;

{ creer une partition HPFS (07h) dans l'espace libre A..B ; Mo = taille }
Function CreatePart(A, B, MbW : LongInt) : LongInt;
Var K, E, N : LongInt;
Begin
  CreatePart := -1;
  E := -1;
  For K := 3 DownTo 0 Do
    If PType[K] = 0 Then E := K;
  If E < 0 Then
  Begin
    SetStatus(L('La table des partitions est pleine (4 partitions principales).', 'The partition table is full.',
              'Die Partitionstabelle ist voll.', 'La tabla de particiones est'#160' llena.',
              'La tabella delle partizioni '#138' piena.', 'Tabela e ndarjeve '#137'sht'#137' plot'#137'.'));
    Exit;
  End;
  A := MaxI(A, FirstLba);
  A := ((A + 2047) Div 2048) * 2048;
  N := MbW * 2048;
  If (N <= 0) Or (A + N > B) Then N := B - A;
  N := (N Div 2048) * 2048;
  If N < 16 * 2048 Then
  Begin
    SetStatus(L('Une partition doit avoir au moins 16 Mo.', 'A partition needs at least 16 MB.',
              'Eine Partition braucht mindestens 16 MB.', 'Una partici'#162'n necesita al menos 16 MB.',
              'Una partizione richiede almeno 16 MB.', 'Nj'#137' ndarje do t'#137' ket'#137' t'#137' pakt'#137'n 16 MB.'));
    Exit;
  End;
  PType[E] := 7; PStart[E] := A; PCount[E] := N; PFlag[E] := 0;
  If Not WriteTable(DiskCur, False) Then
  Begin
    SetStatus(L('Erreur d''ecriture du disque.', 'Disk write error.', 'Schreibfehler.', 'Error de escritura.',
              'Errore di scrittura.', 'Gabim n'#137' shkrim.'));
    Exit;
  End;
  CreatePart := E;
End;

Procedure DiskCommand(Id : LongInt);
Var R, E, MbW, K, Hw : LongInt; S : String;
Begin
  R := SelectedRow;
  Case Id Of
    ID_PNEXT :
      Begin
        DiskCur := (DiskCur + 1) Mod MaxI(1, NDiskT);
        SelRow := 0;
        FillPartList;
        Dummy := WinInvalidateRect(Client, 0, 1);
      End;
    ID_PCREATE :
      If (R >= 0) And (R < NRow) And (RowKind[R] = 1) Then
      Begin
        Dummy := WinQueryWindowText(Ctl[1], 16, LongInt(@TxtBuf));
        S := GetZ(LongInt(@TxtBuf));
        Val(S, MbW, K);
        If (K <> 0) Or (S = '') Then MbW := 0;
        E := CreatePart(RowA[R], RowB[R], MbW);
        If E >= 0 Then
        Begin
          SelRow := R;
          StatusMsg := '';
          FillPartList;
          { la nouvelle partition est a la place de l'espace libre }
          For K := 0 To NRow - 1 Do
            If (RowKind[K] = 0) And (RowA[K] = E) Then SelRow := K;
          Dummy := WinSendMsg(Ctl[0], LM_SELECTITEM, SelRow, 1);
          Dummy := WinInvalidateRect(Client, 0, 1);
        End;
      End
      Else SetStatus(L('Choisissez d''abord un espace libre.', 'Select a free space first.', 'Zuerst freien Speicher w'#132'hlen.',
                       'Elija primero un espacio libre.', 'Scegliere prima uno spazio libero.',
                       'Zgjidhni s'#137' pari nj'#137' hap'#137'sir'#137' t'#137' lir'#137'.'));
    ID_PDELETE :
      If (R >= 0) And (R < NRow) And (RowKind[R] = 0) Then
      Begin
        E := RowA[R];
        If AskYes(L('Supprimer la partition ', 'Delete partition ', 'Partition l'#148'schen: ', 'Eliminar la partici'#162'n ',
                    'Eliminare la partizione ', 'Fshi ndarjen ') + IStr(E + 1) + ' (' + IStr(Mb(PCount[E])) + ' Mo) ? ' +
                  L('Toutes ses donn'#130'es seront perdues.', 'All its data will be lost.', 'Alle Daten gehen verloren.',
                    'Se perder'#160'n todos sus datos.', 'Tutti i dati andranno persi.', 'T'#137' gjitha t'#137' dh'#137'nat do t'#137' humbasin.')) Then
        Begin
          Dummy := KDisk(6, DiskCur, PStart[E]);
          PType[E] := 0; PStart[E] := 0; PCount[E] := 0; PFlag[E] := 0;
          If Not WriteTable(DiskCur, False) Then SetStatus('Erreur d''ecriture du disque.');
          StatusMsg := '';
          FillPartList;
          Dummy := WinInvalidateRect(Client, 0, 1);
        End;
      End;
    ID_PINSTALL :
      If (R >= 0) And (R < NRow) And (RowKind[R] = 0) And PartUsable(PType[RowA[R]]) Then
      Begin
        E := RowA[R];
        If FirstUsed < MinFree Then
          SetStatus(L('Le d'#130'but du disque doit '#136'tre libre (2 Mo) pour la zone d''amor'#135'age d''OS/2-0 : '
                      + 'supprimez et recr'#130'ez les partitions.',
                      'The start of the disk must be free (2 MB) for the OS/2-0 boot area: delete and create the partitions again.',
                      'Der Anfang der Platte (2 MB) muss frei sein: Partitionen neu erstellen.',
                      'El principio del disco (2 MB) debe estar libre: vuelva a crear las particiones.',
                      'L''inizio del disco (2 MB) deve essere libero: ricreare le partizioni.',
                      'Fillimi i diskut (2 MB) duhet t'#137' jet'#137' i lir'#137': krijoni p'#137'rs'#137'ri ndarjet.'))
        Else
        Begin
          TgtEntry := E; TgtStart := PStart[E]; TgtCount := PCount[E];
          TgtDrive := KDisk(4, DiskCur, TgtStart);
          SelRow := R;
          GoPage(PG_FORMAT);
        End;
      End
      Else SetStatus(L('Choisissez une partition HPFS (07h), ou cr'#130'ez-en une dans un espace libre.',
                       'Select an HPFS (07h) partition, or create one in a free space.',
                       'W'#132'hlen Sie eine HPFS-Partition (07h) oder erstellen Sie eine.',
                       'Elija una partici'#162'n HPFS (07h) o cree una.', 'Scegliere una partizione HPFS (07h) o crearne una.',
                       'Zgjidhni nj'#137' ndarje HPFS (07h) ose krijoni nj'#137'.'));
    ID_PPREV : GoPage(PG_CONFIG);
  End;
End;

{ formatage (ou montage si les fichiers sont conserves) de la partition }
Function DoFormat(Keep : Boolean; Lbl : String) : Boolean;
Var R, T : LongInt; Fs : Array[0..7] Of Byte;
Begin
  DoFormat := False;
  If Keep And (TgtDrive >= 2) Then
  Begin
    { fichiers conserves : le systeme de fichiers est celui de la
      partition (signature "NTFS    " du secteur d'amorce) }
    TgtNtfs := False;
    TgtFat := False;
    If DiskRW(DiskCur, TgtStart, 1, LongInt(@CopyBuf), False) = 0 Then
    Begin
      TgtNtfs := (CopyBuf[3] = Ord('N')) And (CopyBuf[4] = Ord('T')) And (CopyBuf[5] = Ord('F')) And
                 (CopyBuf[6] = Ord('S'));
      { FAT : "FAT" a l'octet 82 (FAT32) ou 54 (FAT12/16) du BPB }
      TgtFat := ((CopyBuf[82] = Ord('F')) And (CopyBuf[83] = Ord('A')) And (CopyBuf[84] = Ord('T'))) Or
                ((CopyBuf[54] = Ord('F')) And (CopyBuf[55] = Ord('A')) And (CopyBuf[56] = Ord('T')));
      If TgtFat Then TgtNtfs := False;
    End;
    DoFormat := True;
    Exit;
  End;
  PutZ(LongInt(@TxtBuf), Copy(Lbl, 1, 11));
  Prm[0] := TgtStart; Prm[1] := TgtCount; Prm[2] := LongInt(@TxtBuf); Prm[3] := -1; Prm[4] := 0;
  If TgtNtfs Then
  Begin
    { KrnDiskCtl 11 : formatage par le pilote dont le FS_NAME est NTFS }
    Fs[0] := Ord('N'); Fs[1] := Ord('T'); Fs[2] := Ord('F'); Fs[3] := Ord('S'); Fs[4] := 0;
    Prm[4] := LongInt(@Fs);
    R := KDisk(11, DiskCur, LongInt(@Prm));
  End
  Else If TgtFat Then
  Begin
    { formatage par FAT32.IFS (FAT32, ou FAT16 sous 33 Mo environ) }
    Fs[0] := Ord('F'); Fs[1] := Ord('A'); Fs[2] := Ord('T'); Fs[3] := Ord('3'); Fs[4] := Ord('2'); Fs[5] := 0;
    Prm[4] := LongInt(@Fs);
    R := KDisk(11, DiskCur, LongInt(@Prm));
  End
  Else R := KDisk(5, DiskCur, LongInt(@Prm));
  If (R = 0) And (Prm[3] >= 3) Then
  Begin
    TgtDrive := Prm[3];
    Formatted := 1;
    DoFormat := True;
    { type de la partition : 07h (HPFS, NTFS), 0Ch (FAT32 LBA) ou 0Eh
      (FAT16 LBA), d'apres le secteur d'amorce ecrit par le pilote }
    If (TgtEntry >= 0) And (TgtEntry <= 3) Then
    Begin
      ReadTable(DiskCur);
      T := 7;
      If TgtFat Then
      Begin
        T := $0C;
        If DiskRW(DiskCur, TgtStart, 1, LongInt(@CopyBuf), False) = 0 Then
          If (CopyBuf[82] <> Ord('F')) Or (CopyBuf[86] <> Ord('2')) Then T := $0E;
      End;
      If (PStart[TgtEntry] = TgtStart) And (PType[TgtEntry] <> T) Then
      Begin
        PType[TgtEntry] := T;
        If Not WriteTable(DiskCur, False) Then;
      End;
    End;
  End
  Else CopyErr := L('Le formatage a '#130'chou'#130' (erreur ', 'Formatting failed (error ', 'Formatieren fehlgeschlagen (Fehler ',
                    'Error al formatear (error ', 'Formattazione non riuscita (errore ', 'Formatimi d'#137'shtoi (gabim ') +
                  IStr(R) + ').';
End;

{ installation facile : premier disque, partition HPFS existante (la plus
  grande) ou tout l'espace libre }
Function EasyDisk : Boolean;
Var K, E, Best : LongInt;
Begin
  EasyDisk := False;
  ScanDisks;
  If NDiskT = 0 Then
  Begin
    CopyErr := L('Aucun disque dur IDE ou SATA n''a '#130't'#130' trouv'#130'.', 'No IDE or SATA hard disk was found.',
                 'Keine IDE- oder SATA-Festplatte gefunden.', 'No se encontr'#162' ning'#163'n disco duro IDE o SATA.',
                 'Nessun disco fisso IDE o SATA trovato.', 'Nuk u gjet asnj'#137' disk IDE ose SATA.');
    Exit;
  End;
  DiskCur := 0;
  ReadTable(0);
  E := -1;
  If FirstUsed >= MinFree Then
    For K := 0 To 3 Do
      If PType[K] = 7 Then
        If (E < 0) Or (PCount[K] > PCount[E]) Then E := K;
  If E < 0 Then
  Begin
    BuildRows;
    Best := -1;
    For K := 0 To NRow - 1 Do
      If RowKind[K] = 1 Then
        If (Best < 0) Or (RowB[K] - RowA[K] > RowB[Best] - RowA[Best]) Then Best := K;
    If (Best >= 0) And (FirstUsed >= MinFree) Then E := CreatePart(RowA[Best], RowB[Best], 0);
  End;
  If E < 0 Then
  Begin
    CopyErr := L('Pas d''espace libre sur le premier disque dur : utilisez l''installation avanc'#130'e.',
                 'No free space on the first hard disk: use the Advanced Installation.',
                 'Kein freier Speicher: verwenden Sie die erweiterte Installation.',
                 'No hay espacio libre: utilice la instalaci'#162'n avanzada.',
                 'Nessuno spazio libero: usare l''installazione avanzata.',
                 'Nuk ka hap'#137'sir'#137' t'#137' lir'#137': p'#137'rdorni instalimin e avancuar.');
    Exit;
  End;
  TgtEntry := E; TgtStart := PStart[E]; TgtCount := PCount[E];
  TgtDrive := KDisk(4, 0, TgtStart);
  EasyDisk := DoFormat(False, 'OS2-0');
End;

{ ==================================================================== }
{ Transfert des fichiers, CONFIG.SYS, zone d'amorcage, MBR             }
{ ==================================================================== }

Function Dst(N : String) : String;
Begin
  Dst := Chr(65 + TgtDrive) + ':\' + N;
End;

Procedure Fail(S : String);
Begin
  If CopyErr = '' Then CopyErr := S;
  CopyStep := CS_END;
End;

Function OpenRead(N : String) : LongInt;
Var H, A : LongInt;
Begin
  H := 0; A := 0;
  If DosOpen(Z(N), LongInt(@H), LongInt(@A), 0, 0, 1, $40, 0) <> 0 Then H := 0;
  OpenRead := H;
End;

Function OpenWrite(N : String) : LongInt;
Var H, A : LongInt;
Begin
  H := 0; A := 0;
  If DosOpen(Z(N), LongInt(@H), LongInt(@A), 0, 0, $12, $41, 0) <> 0 Then H := 0;
  OpenWrite := H;
End;

Procedure WLine(H : LongInt; S : String);
Var W : LongInt;
Begin
  S := S + #13#10;
  PutZ(LongInt(@TxtBuf), S);
  Dummy := DosWrite(H, LongInt(@TxtBuf), Length(S), LongInt(@W));
End;

{ CONFIG.SYS du disque dur }
Function WriteConfig : Boolean;
Var H : LongInt; S : String;
Begin
  WriteConfig := False;
  H := OpenWrite(Dst('CONFIG.SYS'));
  If H = 0 Then Exit;
  WLine(H, 'REM CONFIG.SYS de OS/2-0 (installe sur le disque dur par INSTALL.EXE)');
  If OptDesk <> 0 Then WLine(H, 'PROTSHELL=C:\PMSHELL.EXE') Else WLine(H, 'PROTSHELL=C:\CMD.EXE');
  WLine(H, 'LIBPATH=.;C:\;');
  { pilote de C: en premier (/AUTOCHECK:C), puis l'autre : HPFS.IFS et
    NTFS.IFS lisent et ecrivent les partitions 07h de l'un et l'autre
    systeme ; le disque virtuel est en HPFS }
  If TgtFat Then
  Begin
    WLine(H, 'IFS=C:\FAT32.IFS /CACHE:64 /AUTOCHECK:C');
    S := 'IFS=C:\HPFS.IFS /CACHE:64';
  End
  Else If TgtNtfs Then
  Begin
    WLine(H, 'IFS=C:\NTFS.IFS /AUTOCHECK:C');
    S := 'IFS=C:\HPFS.IFS /CACHE:64';
  End
  Else S := 'IFS=C:\HPFS.IFS /CACHE:64 /AUTOCHECK:C';
  If OptRam <> 0 Then S := S + ' /RAMDISK:4096';
  WLine(H, S);
  If Not TgtNtfs Then WLine(H, 'IFS=C:\NTFS.IFS');
  { FAT32.IFS : partitions FAT12, FAT16 et FAT32 des autres systemes }
  If Not TgtFat Then WLine(H, 'IFS=C:\FAT32.IFS /CACHE:64');
  WLine(H, 'SET COMSPEC=C:\CMD.EXE');
  { C:\NPM : prefixe global de npm (npm install -g : commandes des paquets) }
  WLine(H, 'SET PATH=C:\;C:\NPM;');
  WLine(H, 'SET LANGUAGE=' + LangCode(Lang));
  WLine(H, 'SET HELP=C:\AIDE;');
  WLine(H, 'SET OS2_SHELL=C:\CMD.EXE');
  If OptDesk <> 0 Then WLine(H, 'SET RUNWORKPLACE=C:\PMSHELL.EXE');
  If OptMM <> 0 Then
  Begin
    WLine(H, 'REM Son : SET AUDIODRIVER=SBAUDIO, ICHAUDIO, ESAUDIO ou NONE (sans elle : detection)');
    { carte choisie a la page Configuration du systeme (Multimedia) }
    Case CfgVal[CF_MMEDIA] Of
      1 :
        Begin
          WLine(H, 'SET AUDIODRIVER=SBAUDIO');
          WLine(H, 'SET BLASTER=A220 I5 D1 H5 T6');
        End;
      2 :
        Begin
          WLine(H, 'SET AUDIODRIVER=ICHAUDIO');
          WLine(H, 'REM SET BLASTER=A220 I5 D1 H5 T6');
        End;
      3 :
        Begin
          WLine(H, 'SET AUDIODRIVER=ESAUDIO');
          WLine(H, 'REM SET BLASTER=A220 I5 D1 H5 T6');
        End;
      4 : WLine(H, 'SET AUDIODRIVER=NONE');
    Else
      WLine(H, 'REM SET BLASTER=A220 I5 D1 H5 T6');
    End;
  End;
  If OptNet <> 0 Then
  Begin
    WLine(H, 'REM Reseau : SET NETDRIVER=E1000, PCNET, ENA, XENNET ou NONE (sans elle : detection) ;');
    WLine(H, 'REM adresse par DHCP, ou SET IP_ADDRESS=, IP_NETMASK=, IP_GATEWAY=, IP_DNS=');
  End;
  If CfgVal[CF_DISP] > 0 Then
    WLine(H, 'SET PMRESOLUTION=' + IStr(DispW[CfgVal[CF_DISP]]) + 'x' + IStr(DispH[CfgVal[CF_DISP]]) + 'x' +
          IStr(DispB[CfgVal[CF_DISP]]));
  WLine(H, 'COUNTRY=' + CountryCode[CfgVal[CF_COUNTRY]] + ',C:\COUNTRY.SYS');
  { japonais, chinois, coreen (et russe, arabe, roumain) : la page de la
    langue est preparee en seconde position ;
    japonais, chinois, coreen : la page a double octet est preparee (les
    programmes qui parlent la langue y passent), le bureau reste en 850 }
  If Lang >= 9 Then WLine(H, 'CODEPAGE=850,' + IStr(LangCp(Lang)))
  Else WLine(H, 'CODEPAGE=850,437');
  WLine(H, 'DEVINFO=KBD,' + KbdCode[CfgVal[CF_KBD]] + ',C:\KEYBOARD.DCP');
  If CfgVal[CF_MOUSE] = 0 Then WLine(H, 'DEVICE=C:\MOUSE.SYS TYPE=PS2$');
  If CfgVal[CF_SERIAL] = 1 Then WLine(H, 'DEVICE=C:\COM.SYS');
  If CfgVal[CF_APM] = 0 Then WLine(H, 'DEVICE=C:\APM.SYS');
  If CfgVal[CF_CDROM] = 0 Then WLine(H, 'BASEDEV=IBMIDECD.FLT');
  If CfgVal[CF_PRINTER] = 1 Then WLine(H, 'REM Imprimante : IBM Null sur LPT1 (file LPT1Q de PMSPL.DLL)');
  Dummy := DosClose(H);
  WriteConfig := True;
End;

{ zone d'amorcage : repertoire au secteur 1, puis OS2LDR, OS2KRNL et
  HPFS.IFS (secteurs de 512 octets) }
Function WriteBootArea : Boolean;
Var K, Lba, N, Got, H, Sec, J : LongInt; Nm : String;
Begin
  WriteBootArea := False;
  Lba := 2;
  For K := 0 To 2 Do
  Begin
    Case K Of
      0 : Nm := 'OS2LDR';
      1 : Nm := 'OS2KRNL';
    Else
      If TgtFat Then Nm := 'FAT32.IFS' Else If TgtNtfs Then Nm := 'NTFS.IFS' Else Nm := 'HPFS.IFS';
    End;
    BootSizeT[K] := -1;
    For J := 0 To NFiles - 1 Do
      If FName[J] = Nm Then BootSizeT[K] := FSize[J];
    If BootSizeT[K] < 0 Then
    Begin
      Fail(Nm + L(' introuvable sur le CD-ROM.', ' not found on the CD-ROM.', ' fehlt auf der CD-ROM.',
                  ' no se encuentra en el CD-ROM.', ' non trovato sul CD-ROM.', ' nuk gjendet n'#137' CD-ROM.'));
      Exit;
    End;
    BootLbaT[K] := Lba;
    Lba := Lba + (BootSizeT[K] + 511) Div 512;
  End;
  If Lba > FirstUsed Then
  Begin
    Fail(L('La zone d''amor'#135'age (d'#130'but du disque) est trop petite.', 'The boot area (start of the disk) is too small.',
           'Der Startbereich ist zu klein.', 'El '#160'rea de arranque es demasiado peque'#164'a.',
           'L''area di avvio '#138' troppo piccola.', 'Zona e nisjes '#137'sht'#137' shum'#137' e vog'#137'l.'));
    Exit;
  End;
  { repertoire }
  FillChar(CopyBuf, 512, 0);
  PutZ(LongInt(@CopyBuf), 'OS20BOOT');
  WrL(LongInt(@CopyBuf) + 8, 3);
  For K := 0 To 2 Do
  Begin
    Case K Of
      0 : Nm := 'OS2LDR';
      1 : Nm := 'OS2KRNL';
    Else
      If TgtFat Then Nm := 'FAT32.IFS' Else If TgtNtfs Then Nm := 'NTFS.IFS' Else Nm := 'HPFS.IFS';
    End;
    PutZ(LongInt(@CopyBuf) + 16 + K * 32, Nm);
    WrL(LongInt(@CopyBuf) + 16 + K * 32 + 16, BootLbaT[K]);
    WrL(LongInt(@CopyBuf) + 16 + K * 32 + 20, BootSizeT[K]);
  End;
  If DiskRW(DiskCur, 1, 1, LongInt(@CopyBuf), True) <> 0 Then
  Begin
    Fail('Erreur d''ecriture du disque (zone d''amorcage).');
    Exit;
  End;
  { fichiers }
  For K := 0 To 2 Do
  Begin
    Case K Of
      0 : Nm := 'OS2LDR';
      1 : Nm := 'OS2KRNL';
    Else
      If TgtFat Then Nm := 'FAT32.IFS' Else If TgtNtfs Then Nm := 'NTFS.IFS' Else Nm := 'HPFS.IFS';
    End;
    H := OpenRead('C:\' + Nm);
    If H = 0 Then
    Begin
      Fail(Nm + L(' illisible.', ' cannot be read.', ' nicht lesbar.', ' ilegible.', ' illeggibile.', ' nuk lexohet.'));
      Exit;
    End;
    Sec := BootLbaT[K];
    Repeat
      FillChar(CopyBuf, ChunkSize, 0);
      Got := 0;
      Dummy := DosRead(H, LongInt(@CopyBuf), ChunkSize, LongInt(@Got));
      If Got > 0 Then
      Begin
        N := (Got + 511) Div 512;
        If DiskRW(DiskCur, Sec, N, LongInt(@CopyBuf), True) <> 0 Then
        Begin
          Dummy := DosClose(H);
          Fail('Erreur d''ecriture du disque (zone d''amorcage).');
          Exit;
        End;
        Sec := Sec + N;
      End;
    Until Got < ChunkSize;
    Dummy := DosClose(H);
  End;
  WriteBootArea := True;
End;

{ secteur 0 : code d'amorce d'OS/2-0 et partition active }
Function WriteMbr : Boolean;
Var K : LongInt;
Begin
  ReadTable(DiskCur);
  For K := 0 To 3 Do
    If (PType[K] <> 0) And (PStart[K] = TgtStart) Then PFlag[K] := $80 Else PFlag[K] := 0;
  WriteMbr := WriteTable(DiskCur, True);
End;

Procedure StartCopy;
Begin
  CopyErr := ''; CurName := ''; DoneBytes := 0; CopiedFiles := 0; CurF := 0; HSrc := 0; HDst := 0;
  LastDir := '';
  CopyStep := CS_LIST; ShownName := ''; ShownFill := 0;
  GoPage(PG_COPY);
  Dummy := WinStartTimer(Hab, Client, 1, 20);
End;

{ une etape du transfert (minuterie) : 256 Ko au plus }
Procedure CopyTick;
Var Budget, Got, W : LongInt; Rc : Array[0..3] Of LongInt;
Begin
  Budget := 8;
  While (Budget > 0) And (CopyStep <> CS_END) Do
  Begin
    Dec(Budget);
    Case CopyStep Of
      CS_LIST :
        Begin
          ListFiles;
          If NFiles = 0 Then Fail('Aucun fichier sur le CD-ROM.') Else CopyStep := CS_FILE;
        End;
      CS_FILE :
        If CurF >= NFiles Then CopyStep := CS_DIRS
        Else
        Begin
          If HSrc = 0 Then
          Begin
            CurName := 'C:\' + FName[CurF];
            { exemple d'une application : creer d'abord son sous-repertoire }
            If Pos('\', FName[CurF]) > 0 Then
              If Copy(FName[CurF], 1, Pos('\', FName[CurF]) - 1) <> LastDir Then
              Begin
                LastDir := Copy(FName[CurF], 1, Pos('\', FName[CurF]) - 1);
                Dummy := DosCreateDir(Z(Dst(LastDir)), 0);
              End;
            HSrc := OpenRead('C:\' + FName[CurF]);
            HDst := OpenWrite(Dst(FName[CurF]));
            If (HSrc = 0) Or (HDst = 0) Then
            Begin
              If HSrc <> 0 Then Dummy := DosClose(HSrc);
              If HDst <> 0 Then Dummy := DosClose(HDst);
              HSrc := 0; HDst := 0;
              Fail(L('Impossible de copier ', 'Cannot copy ', 'Kopieren unm'#148'glich: ', 'No se puede copiar ',
                     'Impossibile copiare ', 'Nuk kopjohet ') + FName[CurF] + '.');
            End;
            Budget := 0;
          End
          Else
          Begin
            Got := 0;
            Dummy := DosRead(HSrc, LongInt(@CopyBuf), ChunkSize, LongInt(@Got));
            If Got > 0 Then
            Begin
              W := 0;
              If (DosWrite(HDst, LongInt(@CopyBuf), Got, LongInt(@W)) <> 0) Or (W <> Got) Then
              Begin
                Fail(L('Le disque est plein ou illisible : ', 'The disk is full or cannot be written: ',
                       'Platte voll oder nicht beschreibbar: ', 'Disco lleno o ilegible: ', 'Disco pieno o non scrivibile: ',
                       'Disku '#137'sht'#137' plot ose nuk shkruhet: ') + FName[CurF]);
                Got := 0;
              End;
              DoneBytes := DoneBytes + Got;
            End;
            If Got < ChunkSize Then
            Begin
              Dummy := DosClose(HSrc); Dummy := DosClose(HDst);
              HSrc := 0; HDst := 0;
              Inc(CopiedFiles);
              Inc(CurF);
              Budget := 0;
            End;
          End;
        End;
      CS_DIRS :
        Begin
          Dummy := DosCreateDir(Z(Dst('DESKTOP')), 0);
          Dummy := DosCreateDir(Z(Dst('AIDE')), 0);
          If WriteConfig Then CopyStep := CS_BOOT
          Else Fail(L('Impossible d''ecrire CONFIG.SYS.', 'Cannot write CONFIG.SYS.', 'CONFIG.SYS nicht schreibbar.',
                      'No se puede escribir CONFIG.SYS.', 'Impossibile scrivere CONFIG.SYS.', 'Nuk shkruhet CONFIG.SYS.'));
          CurName := Chr(65 + TgtDrive) + ':\CONFIG.SYS';
          Budget := 0;
        End;
      CS_BOOT :
        Begin
          CurName := L('Zone d''amor'#135'age du disque', 'Disk boot area', 'Startbereich der Platte', ''#181'rea de arranque',
                       'Area di avvio', 'Zona e nisjes');
          If WriteBootArea Then CopyStep := CS_MBR;
          Budget := 0;
        End;
      CS_MBR :
        Begin
          If WriteMbr Then
          Begin
            Dummy := KDisk(8, 0, 0);
            CopyStep := CS_END;
          End
          Else Fail('Erreur d''ecriture du secteur d''amorce.');
        End;
    End;
  End;
  { seules les zones qui changent sont redessinees }
  If CurName <> ShownName Then
  Begin
    Rc[0] := 30; Rc[1] := CH - 176; Rc[2] := CW - 30; Rc[3] := CH - 156;
    Dummy := WinInvalidateRect(Client, LongInt(@Rc), 1);
  End;
  If BarFill Div 14 <> ShownFill Then
  Begin
    Rc[0] := 30; Rc[1] := CH - 264; Rc[2] := CW - 30; Rc[3] := CH - 200;
    Dummy := WinInvalidateRect(Client, LongInt(@Rc), 1);
  End;
  If CopyStep = CS_END Then
  Begin
    Dummy := WinStopTimer(Hab, Client, 1);
    If HSrc <> 0 Then Dummy := DosClose(HSrc);
    If HDst <> 0 Then Dummy := DosClose(HDst);
    HSrc := 0; HDst := 0;
    Dummy := KDisk(8, 0, 0);
    GoPage(PG_DONE);
  End;
End;

{ ==================================================================== }
{ Fenetres                                                              }
{ ==================================================================== }

Procedure HelpPage;
Var S : String;
Begin
  Case Page Of
    PG_CONFIG : S := L('Cliquez sur l''ic'#147'ne ou le titre d''un choix pour voir la liste des valeurs ; les champs a '
                       + 'fl'#138'ches changent avec les fl'#138'ches. La langue choisie devient SET LANGUAGE= dans CONFIG.SYS.',
                       'Select the icon or the title of a choice to see its values; the fields with arrows change with '
                       + 'the arrows. The language becomes SET LANGUAGE= in CONFIG.SYS.',
                       'Symbol oder Titel w'#132'hlen, um die Werte zu sehen. Die Sprache wird SET LANGUAGE= in CONFIG.SYS.',
                       'Seleccione el icono o el t'#161'tulo para ver los valores. El idioma se escribe en CONFIG.SYS.',
                       'Selezionare l''icona o il titolo per vedere i valori. La lingua viene scritta in CONFIG.SYS.',
                       'Zgjidhni ikon'#137'n ose titullin p'#137'r t'#137' par'#137' vlerat. Gjuha shkruhet n'#137' CONFIG.SYS.');
    PG_DISK : S := L('OS/2-0 s''installe sur une partition principale HPFS (07h). Les 4 premiers Mo du disque restent '
                     + 'libres : ils recoivent la zone d''amor'#135'age (OS2LDR, OS2KRNL, HPFS.IFS).',
                     'OS/2-0 is installed on an HPFS (07h) primary partition. The first 4 MB of the disk stay free for the '
                     + 'boot area (OS2LDR, OS2KRNL, HPFS.IFS).',
                     'OS/2-0 wird auf einer primaeren HPFS-Partition installiert. Die ersten 4 MB bleiben frei (Startbereich).',
                     'OS/2-0 se instala en una partici'#162'n primaria HPFS. Los primeros 4 MB quedan libres (arranque).',
                     'OS/2-0 si installa su una partizione primaria HPFS. I primi 4 MB restano liberi (avvio).',
                     'OS/2-0 instalohet n'#137' nj'#137' ndarje kryesore HPFS. 4 MB e para mbeten t'#137' lira (nisja).');
    PG_FORMAT : S := L('HPFS, le syst'#138'me de fichiers d''OS/2, est le choix par d'#130'faut. NTFS facilite le partage '
                       + 'des fichiers avec Windows et Linux ; OS/2-0 d'#130'marre de l''un comme de l''autre. Ne pas '
                       + 'formater : r'#130'installer en gardant les fichiers.',
                       'HPFS, the OS/2 file system, is the default. NTFS makes it easier to share files with Windows and '
                       + 'Linux; OS/2-0 starts from either. Do not format: reinstall and keep the files.', 'HPFS.IFS formatiert die Partition.', 'HPFS.IFS formatea la partici'#162'n.',
                       'HPFS.IFS formatta la partizione.', 'HPFS.IFS formaton ndarjen.');
  Else
    S := L('Utilisez la souris ou la touche Tab et Entr'#130'e pour choisir.', 'Use the mouse, or Tab and Enter.',
           'Maus oder Tabulator und Eingabe verwenden.', 'Use el rat'#162'n, o Tab y Intro.', 'Usare il mouse, o Tab e Invio.',
           'P'#137'rdorni miun, ose Tab dhe Enter.');
  End;
  ShowMsg(S, TxtHelp, MB_OK Or MB_INFORMATION);
End;

Procedure Command(Id : LongInt);
Var Keep : Boolean; K : LongInt;
Begin
  If ChFrame <> 0 Then Exit;
  Case Id Of
    ID_EASY :
      Begin
        Advanced := 0;
        GoPage(PG_CONFIG);
      End;
    ID_ADV :
      Begin
        Advanced := 1;
        GoPage(PG_CONFIG);
      End;
    ID_QUIT :
      If AskYes(L('Quitter l''installation et red'#130'marrer l''ordinateur ?', 'Exit the installation and restart the computer?',
                  'Installation beenden und neu starten?', ''#168'Salir de la instalaci'#162'n y reiniciar?',
                  'Uscire dall''installazione e riavviare?', 'T'#137' dilet nga instalimi dhe t'#137' riniset kompjuteri?')) Then
        Dummy := KDisk(9, 0, 0);
    ID_BACK :
      Case Page Of
        PG_CONFIG : GoPage(PG_WELCOME);
        PG_FORMAT : GoPage(PG_DISK);
        PG_COMP : If Advanced <> 0 Then GoPage(PG_FORMAT) Else GoPage(PG_CONFIG);
      End;
    ID_HELP : HelpPage;
    ID_OK :
      If Page = PG_CONFIG Then
      Begin
        If Advanced <> 0 Then GoPage(PG_DISK)
        Else
        Begin
          SetStatus('');
          If EasyDisk Then
          Begin
            CopyErr := '';
            StartCopy;
          End
          Else
          Begin
            ShowMsg(CopyErr, TxtSetup, MB_OK Or MB_ERROR);
            CopyErr := '';
          End;
        End;
      End;
    ID_PCREATE, ID_PDELETE, ID_PINSTALL, ID_PPREV, ID_PNEXT : DiskCommand(Id);
    ID_FGO :
      Begin
        Keep := False;
        For K := 0 To NCtl - 1 Do
          If (K = 3) And Checked(Ctl[K]) Then Keep := True;
        { HPFS (par defaut), NTFS ou FAT32 }
        TgtNtfs := Checked(Ctl[1]);
        TgtFat := Checked(Ctl[2]);
        If TgtFat Then TgtNtfs := False;
        If Not Keep Then
          If Not AskYes(L('Formater la partition ? Toutes ses donn'#130'es seront perdues.',
                          'Format the partition? All its data will be lost.', 'Partition formatieren? Alle Daten gehen verloren.',
                          ''#168'Formatear la partici'#162'n? Se perder'#160'n todos los datos.',
                          'Formattare la partizione? Tutti i dati andranno persi.',
                          'T'#137' formatohet ndarja? T'#137' gjitha dh'#137'nat do t'#137' humbasin.')) Then Exit;
        Dummy := WinQueryWindowText(Ctl[4], 12, LongInt(@NameZ2));
        StatusMsg := L('Formatage en cours, veuillez patienter...', 'Formatting, please wait...',
                       'Formatierung l'#132'uft, bitte warten...', 'Formateando, espere por favor...',
                       'Formattazione in corso, attendere...', 'Po formatohet, ju lutemi prisni...');
        Dummy := WinInvalidateRect(Client, 0, 1);
        If Keep Then Dummy := WinPostMsg(Client, WM_DOFORMAT, 1, 0) Else Dummy := WinPostMsg(Client, WM_DOFORMAT, 0, 0);
      End;
    ID_CGO :
      Begin
        For K := 0 To NCtl - 1 Do
        Begin
          If K = 1 Then OptDesk := Ord(Checked(Ctl[K]));
          If K = 2 Then OptUtil := Ord(Checked(Ctl[K]));
          If K = 3 Then OptTest := Ord(Checked(Ctl[K]));
          If K = 4 Then OptRam := Ord(Checked(Ctl[K]));
          If K = 5 Then OptGames := Ord(Checked(Ctl[K]));
          If K = 6 Then OptMM := Ord(Checked(Ctl[K]));
          If K = 7 Then OptNet := Ord(Checked(Ctl[K]));
        End;
        StartCopy;
      End;
    ID_REBOOT : Dummy := KDisk(9, 0, 0);
  End;
End;

{ Tab, Maj+Tab : controle suivant ou precedent de la page }
Procedure TabFocus(Back : Boolean);
Var F, K, I, N : LongInt;
Begin
  If NCtl = 0 Then Exit;
  F := WinQueryFocus(HWND_DESKTOP);
  I := -1;
  For K := 0 To NCtl - 1 Do
    If Ctl[K] = F Then I := K;
  N := 0;
  Repeat
    If Back Then I := (I + NCtl - 1) Mod NCtl Else I := (I + 1) Mod NCtl;
    If I < 0 Then I := 0;
    Inc(N);
  Until (WinIsWindowEnabled(Ctl[I]) <> 0) Or (N > NCtl);
  Dummy := WinSetFocus(HWND_DESKTOP, Ctl[I]);
End;

Function MainProc(H, Msg, Mp1, Mp2 : LongInt) : LongInt;
Var Lbl : String; Ok : Boolean;
Begin
  MainProc := 0;
  Case Msg Of
    WM_PAINT : PaintPage(H);
    WM_COMMAND : Command(Lo16(Mp1));
    WM_CONTROL :
      If (Page = PG_COMP) And (Lo16(Mp1) >= ID_CDESK) And (Lo16(Mp1) <= ID_CNET) Then
      Begin
        OptDesk := Ord(Checked(Ctl[1])); OptUtil := Ord(Checked(Ctl[2]));
        OptTest := Ord(Checked(Ctl[3])); OptRam := Ord(Checked(Ctl[4])); OptGames := Ord(Checked(Ctl[5])); OptMM := Ord(Checked(Ctl[6])); OptNet := Ord(Checked(Ctl[7]));
        Dummy := WinInvalidateRect(Client, 0, 1);
      End
      Else If (Page = PG_DISK) And (Lo16(Mp1) = ID_PLIST) Then
      Begin
        If Hi16(Mp1) = LN_ENTER Then DiskCommand(ID_PINSTALL)
        Else If Hi16(Mp1) = LN_SELECT Then
        Begin
          SelRow := SelectedRow;
          If (SelRow >= 0) And (SelRow < NRow) And (RowKind[SelRow] = 1) Then
          Begin
            PutZ(LongInt(@TxtBuf), IStr(Mb(RowB[SelRow] - MaxI(RowA[SelRow], FirstLba))));
            Dummy := WinSetWindowText(Ctl[1], LongInt(@TxtBuf));
          End;
        End;
      End;
    WM_BUTTON1DOWN :
      Begin
        If (Page = PG_CONFIG) And (ChFrame = 0) Then ConfigClick(S16(Mp1), S16(Mp1 Shr 16));
        MainProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
      End;
    WM_TIMER : If (Page = PG_COPY) And (Lo16(Mp1) = 1) Then CopyTick;
    WM_OPENCHOICE : If (Page = PG_CONFIG) And (ChFrame = 0) Then OpenChoice(Mp1);
    WM_DOFORMAT :
      Begin
        Lbl := GetZ(LongInt(@NameZ2));
        If Lbl = '' Then Lbl := 'OS2-0';
        CopyErr := '';
        Ok := DoFormat(Mp1 <> 0, Lbl);
        StatusMsg := '';
        If Ok Then GoPage(PG_COMP)
        Else
        Begin
          ShowMsg(CopyErr, TxtSetup, MB_OK Or MB_ERROR);
          CopyErr := '';
          Dummy := WinInvalidateRect(Client, 0, 1);
        End;
      End;
    WM_DOAUTO :
      Begin
        If EasyDisk Then StartCopy
        Else
        Begin
          CopyStep := CS_END;
          GoPage(PG_DONE);
        End;
      End;
    WM_CLOSE : Command(ID_QUIT);
    WM_CHAR :
      If ((Lo16(Mp1) And KC_KEYUP) = 0) And ((Lo16(Mp1) And KC_VIRTUALKEY) <> 0) And
         ((Hi16(Mp2) = VK_TAB) Or (Hi16(Mp2) = VK_BACKTAB)) Then
      Begin
        TabFocus((Hi16(Mp2) = VK_BACKTAB) Or ((Lo16(Mp1) And KC_SHIFT) <> 0));
        MainProc := 1;
      End
      Else If ((Lo16(Mp1) And KC_KEYUP) = 0) And ((Lo16(Mp1) And KC_VIRTUALKEY) <> 0) And (Hi16(Mp2) = VK_F1) Then
        HelpPage
      Else MainProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
  Else
    MainProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
  End;
End;

{ fond de l'ecran (turquoise, comme l'installation de Warp 3) }
Function BgProc(H, Msg, Mp1, Mp2 : LongInt) : LongInt;
Var Hps : LongInt; Rc : Array[0..3] Of LongInt;
Begin
  BgProc := 0;
  If Msg = WM_ACTIVATE Then
  Begin
    If Mp1 <> 0 Then Dummy := WinSetWindowPos(H, HWND_BOTTOM, 0, 0, 0, 0, SWP_ZORDER);
    BgProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
  End
  Else If Msg = WM_PAINT Then
  Begin
    Hps := WinBeginPaint(H, 0, 0);
    Dummy := WinQueryWindowRect(H, LongInt(@Rc));
    Dummy := WinFillRect(Hps, LongInt(@Rc), CLR_DARKCYAN);
    PutZ(LongInt(@TxtBuf), 'OS/2-0');
    Rc[0] := Rc[2] - 64; Rc[1] := 4; Rc[3] := 20;
    Dummy := WinDrawText(Hps, 6, LongInt(@TxtBuf), LongInt(@Rc), CLR_WHITE, CLR_DARKCYAN, 0);
    Dummy := WinEndPaint(Hps);
  End
  Else BgProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
End;

Var
  Fl, I : LongInt;
  Rc0 : Array[0..3] Of LongInt;
  P : String;

BEGIN
  Lang := 0; AutoMode := 0; Advanced := 0; Page := PG_WELCOME;
  NCtl := 0; ChFrame := 0; ChClient := 0; ChList := 0; ChItem := -1;
  DiskCur := 0; SelRow := 0; TgtDrive := -1; Formatted := 0;
  OptDesk := 1; OptUtil := 1; OptTest := 0; OptRam := 0; OptGames := 1; OptMM := 1; OptNet := 1;
  CopyErr := ''; StatusMsg := ''; CurName := ''; CopyStep := CS_LIST; TotBytes := 0; DoneBytes := 0;
  { langue de l'environnement (CONFIG.SYS du CD-ROM), puis parametres }
  I := 0;
  If DosScanEnv(Z('LANGUAGE'), LongInt(@I)) = 0 Then Lang := LangOfCode(GetZ(I));
  For I := 1 To ParamCount Do
  Begin
    P := UpStr(ParamStr(I));
    If P = '/AUTO' Then AutoMode := 1;
    If P = '/NTFS' Then TgtNtfs := True;
    If P = '/FAT32' Then TgtFat := True;
    If Copy(P, 1, 6) = '/LANG:' Then Lang := LangOfCode(Copy(P, 7, 5));
  End;
  { SET INSTALL_FS=NTFS dans CONFIG.SYS (le PROTSHELL ne recoit pas de
    parametres) : NTFS par defaut }
  I := 0;
  If DosScanEnv(Z('INSTALL_FS'), LongInt(@I)) = 0 Then
    If UpStr(GetZ(I)) = 'NTFS' Then TgtNtfs := True
    Else If UpStr(GetZ(I)) = 'FAT32' Then TgtFat := True;
  InitConfig;
  ScanDisks;
  Hab := WinInitialize(0);
  Hmq := WinCreateMsgQueue(Hab, 64);
  { japonais, chinois, coreen (LANGUAGE= ou /LANG:) : page a double octet }
  LangSetCp;
  Dummy := WinRegisterClass(Hab, Z('INSTALL'), LongInt(@MainProc), 0, 0);
  Dummy := WinRegisterClass(Hab, Z('INSTBG'), LongInt(@BgProc), 0, 0);
  Dummy := WinRegisterClass(Hab, Z('INSTCHOICE'), LongInt(@ChoiceProc), 0, 0);
  ScrW := WinQuerySysValue(HWND_DESKTOP, 20); ScrH := WinQuerySysValue(HWND_DESKTOP, 21);
  BgWin := WinCreateWindow(HWND_DESKTOP, Z('INSTBG'), Z(''), WS_VISIBLE, 0, 0, ScrW, ScrH, 0, HWND_BOTTOM, 1, 0, 0);
  Fl := FCF_TITLEBAR Or FCF_SYSMENU Or FCF_DLGBORDER;
  Client := 0;
  Frame := WinCreateStdWindow(HWND_DESKTOP, 0, LongInt(@Fl), Z('INSTALL'), Z2(TxtSetup), 0, 0, 0, LongInt(@Client));
  Dummy := WinSetWindowPos(Frame, HWND_TOP, (ScrW - 600) Div 2, (ScrH - 440) Div 2, 600, 440,
                           SWP_SIZE Or SWP_MOVE Or SWP_ZORDER Or SWP_SHOW Or SWP_ACTIVATE);
  Dummy := WinQueryWindowRect(Client, LongInt(@Rc0));
  CW := Rc0[2]; CH := Rc0[3];
  BuildPage;
  If AutoMode <> 0 Then Dummy := WinPostMsg(Client, WM_DOAUTO, 0, 0);
  While WinGetMsg(Hab, LongInt(@Qmsg), 0, 0, 0) <> 0 Do Dummy := WinDispatchMsg(Hab, LongInt(@Qmsg));
END.
