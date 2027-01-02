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
  /LANG:xx (langue de l'assistant).

  Nouveau : trente-deux langues de plus (47 en tout), dans la liste des
  langues (dessinee par l'assistant : nom dans sa propre ecriture et nom
  latin, ordre : ecritures latines, grec, cyrillique, hebreu, arabe, Inde,
  thai, Asie de l'Est ; barre de defilement) et par /LANG:xx : BN
  bengali, BG bulgare, CA catalan, HR croate, FI finnois, EL grec, GU
  gujarati, HE hebreu, HI hindi, HU hongrois, ID indonesien, KN kannada,
  KK kazakh, LT lituanien, MS malais, ML malayalam, MR marathi, NL
  neerlandais, NO norvegien, OR odia, UR ourdou, PA pendjabi, PL
  polonais, SK slovaque, SL slovene, TA tamoul, CS tcheque, TE telougou,
  TH thai, TR turc, UA ukrainien, VI vietnamien (codes aussi reconnus :
  BEN, BUL, CAT, HRV, FIN, ELL, HEB, HIN, POL, TUR, UKR, VIE...). Les
  111 textes de l'assistant sont traduits (NxText, partie ecrite par
  TOOLS/MKLANGS.PY depuis TOOLS/TRAD/*.TXT) ; l'assistant passe a la
  page de la langue (852, 857, 866, 869, 862, 874, 921, 1006, 1048,
  1125, 1258 ou ISCII 57002 a 57011 : DosSetProcessCp, WinSetCp) et
  CONFIG.SYS recoit SET LANGUAGE=, COUNTRY= (pays de la langue),
  CODEPAGE=850,<page> et DEVINFO=KBD (clavier du pays quand KEYBOARD.DCP
  l'a, sinon US). L'hebreu et l'ourdou s'ecrivent de droite a gauche
  (ordre visuel, lignes alignees a droite).

  Nouveau (demande 162) : deux langues de plus (49 en tout), GA
  irlandais (Gaeilge, page 850, pays 353 Eire) et MT maltais (Malti,
  pays 356 Malta), codes aussi reconnus GLE et MLT. Le maltais a besoin
  de c, g, z pointes et de h barre, absents de la page 850 : l'assistant
  passe a la page 853 d'IBM (Latin-3), dont PMWIN et PMGPI ont la police
  (TOOLS/MKSBCS.PY, TOOLS/CP853.PY), et CONFIG.SYS recoit
  CODEPAGE=850,853. Clavier : UK English (166) pour les deux pays (KEYB
  n'a pas de disposition irlandaise ni maltaise). }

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
  ID_CHLIST = 700; ID_CHOK = 701; ID_CHCANCEL = 702; ID_CHPORT = 703;
  { imprimantes (demande 321) : modeles proposes (0 : aucune) et ports }
  NPrn = 13; NPrnPort = 6;
  PrnModel : Array[0..NPrn - 1] Of String[24] = ('', 'IBM Null', 'Epson FX-80', 'Star NL-10', 'Epson LQ-570',
    'Epson LQ-850', 'IBM Proprinter II', 'Okidata ML-320', 'HP LaserJet III', 'HP LaserJet 4', 'HP DeskJet 500',
    'IBM 4019 PostScript', 'LaserWriter II NT');
  { pilote ecrit dans le profil (PILOTE.Modele, lu par PMSPL.DLL et PMPIC.DLL) }
  PrnDriver : Array[0..NPrn - 1] Of String[40] = ('', 'IBMNULL', 'EPSON.Epson FX-80', 'EPSON.Star NL-10',
    'EPSONLQ.Epson LQ-570', 'EPSONLQ.Epson LQ-850', 'IBM42XX.IBM Proprinter II', 'IBM42XX.Okidata ML-320',
    'LASERJET.HP LaserJet III', 'LASERJET.HP LaserJet 4', 'DESKJET.HP DeskJet 500', 'PSCRIPT.IBM 4019 PostScript',
    'PSCRIPT.Apple LaserWriter II NT');
  { famille : 0 texte, 1 ESC/P 9 aiguilles, 2 ESC/P 24 aiguilles, 3 IBM Proprinter (9 aiguilles), 4 PCL 5, 5 PCL 3,
    6 PostScript }
  PrnFamily : Array[0..NPrn - 1] Of Byte = (0, 0, 1, 1, 2, 2, 3, 3, 4, 4, 5, 6, 6);
  PrnPortName : Array[0..NPrnPort - 1] Of String[16] = ('LPT1', 'LPT2', 'LPT3', 'COM1', 'COM2', 'C:\IMPRIM.PRN');
  { configuration du systeme : choix }
  CF_COUNTRY = 0; CF_KBD = 1; CF_LANG = 2; CF_MOUSE = 3; CF_SERIAL = 4; CF_DISP = 5; CF_DISP2 = 6;
  CF_APM = 7; CF_PCMCIA = 8; CF_CDROM = 9; CF_PRINTER = 10; CF_MMEDIA = 11; CF_SCSI = 12;
  NCfg = 13;
  { disque : zone d'amorcage (secteurs 1 a 8191), premiere partition creee }
  FirstLba = 8192;
  MinFree = 4096;
  { etapes du transfert }
  { CS_PAK : depliage de CARTOGRA.PAK (cartes de Cartographium) dans
    C:\CARTOGRA de la cible, apres la copie des fichiers }
  CS_LIST = 0; CS_FILE = 1; CS_PAK = 2; CS_DIRS = 3; CS_BOOT = 4; CS_MBR = 5; CS_END = 6;
  MaxFiles = 4096;            { fichiers du CD-ROM, racine et repertoires des exemples (plus de 200 depuis 2026 : WEBSRV.EXE et les suivants manquaient ; plus de 1024 ensuite : les derniers exemples manquaient ; 4096 depuis les pieces de Cadre de Bloc, C:\CADBLOC) }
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
  ChPort, PrnPort : LongInt;                       { liste des ports ; port de l'imprimante (PrnPortName) }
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
  { CARTOGRA.PAK (cartes de Cartographium, CD d'installation seulement) :
    PakState 0 pas encore cherche, 1 present, 2 absent ; PakTotal octets
    une fois deplie ; PakH fichier ouvert ; tampons DosAllocMem des
    donnees compressees (PakCBuf) et depliees (PakOBuf) }
  PakState, PakTotal, PakFiles, PakH : LongInt;
  PakCBuf, PakCCap, PakOBuf, PakOCap : LongInt;

{ --- DOSCALLS.DLL et noyau --- }
Function DosFindFirst(PSpec, PHDir, Attr, PBuf, CbBuf, PCount, Level : LongInt) : LongInt; External 'DOSCALLS';
Function DosFindNext(HDir, PBuf, CbBuf, PCount : LongInt) : LongInt; External 'DOSCALLS';
Function DosFindClose(HDir : LongInt) : LongInt; External 'DOSCALLS';
Function DosOpen(PName, PHf, PAct, Cb, Attr, Fl, Mode, PEa : LongInt) : LongInt; External 'DOSCALLS';
Function DosRead(H, B, Cb, PA : LongInt) : LongInt; External 'DOSCALLS';
Function DosWrite(H, B, Cb, PA : LongInt) : LongInt; External 'DOSCALLS';
Function DosClose(H : LongInt) : LongInt; External 'DOSCALLS';
Function DosCreateDir(PName, PEa : LongInt) : LongInt; External 'DOSCALLS';
Function DosSetFilePtr(H, Ib, Method, PActual : LongInt) : LongInt; External 'DOSCALLS';
Function DosAllocMem(PPb, Cb, Flag : LongInt) : LongInt; External 'DOSCALLS';
Function DosFreeMem(P : LongInt) : LongInt; External 'DOSCALLS';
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
Function WinGetPS(H : LongInt) : LongInt; External 'PMWIN';
Function WinReleasePS(Hps : LongInt) : LongInt; External 'PMWIN';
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
{ profil du systeme du disque installe (imprimante, demande 321) }
Function PrfOpenProfile(Hab, PName : LongInt) : LongInt; External 'PMMERGE';
Function PrfCloseProfile(Hini : LongInt) : LongInt; External 'PMMERGE';
Function PrfWriteProfileString(Hini, PApp, PKey, PData : LongInt) : LongInt; External 'PMMERGE';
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

{ textes de l'assistant dans les langues 15 a 48 : NxOfs[(langue - 15)
  * NxN + numero] (-1 : pas de traduction, le texte reste en anglais) }
Const
  NxN = 111;
  NxBlob : Array[0..509] Of String[254] = (
    #$03#$C4#$E1#$D5#$07#$B3#$DC#$CA#$E5#$CF#$E8#$BF#$04#$CB#$DA#$D6#$DA#$04
    + #$CC#$DA#$A8#$D7#$18#$D7#$DB#$CF#$DB#$CD#$E9#$DA#$D1' '#$CD#$C6#$E8#$C2
    + #$E8#$CF#$E1#$CF' '#$D7#$CC#$CF#$E8#$C3#$C6#$0C#$C8#$E8#$CF#$C5#$DA#$C6
    + ' '#$C8#$CF#$E8#$C4#$DA#$0E#$C4#$E8#$CA#$DB#$C2#$DC#$CD#$E9' '#$C8#$CF#$E8
    + #$C4#$DA#$17#$A8#$C6#$E8#$C6#$C2' '#$D5#$B3#$E8#$C2#$DB' '#$CA#$E8#$CD#$CA
    + #$D7#$E8#$C3#$DA#$C8#$C6#$DA#$0D'PCMCIA '#$D7#$CC#$CF#$E8#$C3#$C6#$0D'CD-ROM '#$D7
    + #$CC#$CF#$E8#$C3#$C6#$09#$C8#$E8#$CF#$DB#$C6#$E8#$BD#$DA#$CF#$1D#$CC#$DA
    + #$D1#$E8#$BD#$DB#$CC#$DB#$BF#$DB#$CD#$E9#$DA' '#$CD#$C6#$E8#$C2#$E8#$CF
    + #$E1#$CF' '#$D7#$CC#$CF#$E8#$C3#$C6#$17'SCSI '#$A4#$E8#$CD#$DA#$BF#$DA#$C8
    + #$E8#$BD#$DA#$CF' '#$D7#$CC#$CF#$E8#$C3#$C6#$15#$D7#$CC#$CF#$E8#$C3#$C6
    + ' '#$A6#$C6#$D7#$E8#$BD#$D1' '#$B3#$CF#$DA' '#$C6#$E1#$A6#$14'PS/2 '#$C6
    + #$DB#$CF#$E8#$C4#$E1#$D5#$B3' '#$CD#$C6#$E8#$C2#$E8#$CF#$08#$CC#$DA#$A8
    + #$D7' '#$C6#$E1#$A6#$04#$CF#$B7#$DB#$C6#$08#$B3#$DB#$B9#$DD' ',
    #$C6#$E1#$A6#$15#$D7#$CC#$CF#$E8#$C3#$C6' '#$A6#$C6#$D7#$E8#$BD#$D1' '#$B3
    + #$CF#$DA' '#$A5#$B9#$E1#$08#$A4#$C6#$E8#$CD#$DA#$C6#$E8#$CD#$18#$B3#$E5
    + #$C6#$E5' '#$C8#$E8#$CF#$DB#$C6#$E8#$BD#$DA#$CF' '#$CD#$DD#$B3#$E8#$C2' '#$C6
    + #$E1#$A6#$16#$D7#$E8#$CA#$CD#$E9#$A2#$B3#$E8#$CF#$DB#$CD#$E9' '#$D5#$C6
    + #$DA#$B3#$E8#$C2#$B3#$CF#$C1#$10'OS/2-0 '#$A6#$C6#$D7#$E8#$BD#$D1#$E1#$D5
    + #$C6#$05#$C8#$E1#$B9#$C6#$E1#$07#$D7#$DA#$D8#$DA#$CD#$E8#$CD#$06#$CA#$CF
    + #$E8#$C5#$DB#$C2#$0B#$B4#$DA#$D1#$DB' '#$BA#$DA#$CD#$E9#$B5#$DA#$08#$CA
    + #$DD#$BD#$CD#$E5#$B5#$E8#$CD#$05#$CA#$DA#$C2#$DB#$D1#$07#$D7#$E8#$CA#$DA
    + #$B5#$C2#$CC#$0F#$D7#$DB#$D7#$E8#$BD#$E1#$CC' '#$CA#$DB#$C6#$E8#$CD#$DA
    + #$D7#$12#$D8#$DA#$CF#$E8#$BF' '#$BF#$DB#$D7#$E8#$B3' '#$CA#$DB#$CB#$DA#$BA
    + #$C6#$07#$C9#$CF#$CC#$E8#$CD#$DA#$BD#$0F#$A8#$C8#$DA#$C4#$DA#$C6' '#$C6
    + #$DB#$CF#$E8#$CA#$DA#$B8#$C6#$0F#$C9#$DA#$A6#$D1' '#$D7#$E8#$C3#$DA#$C6
    + #$DA#$C6#$E8#$C2#$CF#$12#$A6#$C6#$D7#$E8#$BD#$D1#$E1#$D5#$C6' '#$D7#$CC
    + #$E8#$C8#$DE#$CF#$E8#$C1#$0D#$D7#$D8#$BA' ',
    #$A6#$C6#$D7#$E8#$BD#$D1#$E1#$D5#$C6#$0F#$A8#$C6#$E8#$C6#$C2' '#$A6#$C6
    + #$D7#$E8#$BD#$D1#$E1#$D5#$C6#$08#$C8#$E8#$CF#$D7#$E8#$C3#$DA#$C6#$09#$C2
    + #$E2#$CF#$DB' '#$B3#$CF#$DD#$C6#$05#$CC#$DD#$B9#$DD#$C6#$16#$AC#$A6' '#$CA
    + #$DB#$CB#$DA#$BA#$C6#$E1' '#$A6#$C6#$D7#$E8#$BD#$D1' '#$B3#$CF#$DD#$C6#$0A
    + #$C8#$CF#$E1#$CF' '#$BF#$DB#$D7#$E8#$B3'-HPFS - '#$A8#$B8#$E8#$B8' '#$B3
    + #$E8#$D6#$CC#$C2#$DA#$CF' '#$C9#$DA#$A6#$D1' '#$D7#$DB#$D7#$E8#$BD#$E1#$CC
    + ' ('#$C8#$E8#$CF#$D7#$E8#$C2#$DA#$CA#$DB#$C2')1NTFS - Windows '#$B0' Linux '#$AC
    + #$CF' '#$D7#$DA#$C3#$E1' '#$CB#$DA#$B5' '#$B3#$CF#$DA' (NTFS.IFS)>FAT32 - '#$D7
    + #$CA' '#$BA#$DA#$CD#$E9#$B5#$DA#$CD#$E9' '#$C8#$BF#$E9#$DA' '#$CD#$DA#$CD
    + #$E9': DOS, Windows, Linux (FAT32.IFS)3'#$C9#$CF#$CC#$E8#$CD#$DA#$BD' '#$C6
    + #$CD,
    #$E9': '#$CA#$CF#$E8#$C2#$CC#$DA#$C6' '#$C9#$DA#$A6#$D1' '#$CF#$DA#$B4#$DD
    + #$C6' (HPFS, NTFS, FAT32)'#$0C#$C9#$CF#$CC#$E8#$CD#$DA#$BD' '#$B3#$CF#$DD
    + #$C6'"'#$CC#$DE#$D1' '#$D7#$DB#$D7#$E8#$BD#$E1#$CC' '#$B0' Presentation Manager%'#$BF
    + #$E1#$D7#$E8#$B3#$BD#$C8' (Workplace Shell) '#$B0' LaunchPad"'#$A6#$A8#$BD
    + #$DB#$D1#$DB#$BD#$DB' (ATTRIB, XCOPY, EDLIN...)('#$D1#$DA#$A6#$CA#$E8#$CF
    + #$E1#$CF#$DB' '#$C8#$CF#$DC#$B3#$E8#$D6#$DA#$CF' '#$C8#$E8#$CF#$E5#$B5#$E8
    + #$CF#$DA#$CC' (TEST*.EXE)'#$1F#$CC#$E1#$CC#$CF#$DB#$C2#$E1' '#$CB#$DA#$CF
    + #$E8#$B8#$DD#$CD#$E9#$DA#$D1' '#$BF#$DB#$D7#$E8#$B3' (4 MB):'#$B4#$E1#$D1
    + #$DA' '#$B0' '#$CA#$DB#$C6#$E5#$C4#$C6' (Klo',
    'ndike, '#$C4#$DA#$CA#$DA', Astromancie, Onirologie...)A'#$CC#$DA#$D1#$E8
    + #$BD#$DB#$CC#$DB#$BF#$DB#$CD#$E9#$DA' ('#$BF#$DB#$BA#$DB#$BD#$DA#$D1' '#$D5
    + #$CA#$E8#$C4', MP3 '#$C8#$E8#$D1#$E1#$CD#$E9#$DA#$CF', Notator, '#$D7#$DA
    + #$A8#$C6#$E8#$BF' '#$B3#$DA#$CF#$E8#$BF')JTCP/IP '#$C6#$E1#$BD#$B0#$CD#$E9
    + #$DA#$CF#$E8#$B3' (PRO/1000, PCnet ; Outlink, SMB '#$C6#$E1#$BD#$B0#$CD
    + #$E9#$DA#$CF#$E8#$B3' '#$BF#$E8#$CF#$DA#$A6#$CB', PING)'#$0B#$A6#$C6#$D7
    + #$E8#$BD#$D1' '#$B3#$CF#$DD#$C6#$0E#$A5#$CA#$DA#$CF' '#$B8#$DA#$D1#$DD' '#$B3
    + #$CF#$DD#$C6#$11'OS/2-0 '#$C2#$E1' '#$D7#$E8#$CA#$DA#$B5#$C2#$CC'p'#$AC
    + #$A6' '#$C8#$E8#$CF#$E5#$B5#$E8#$CF#$DA#$CC' OS/2-0 '#$B3#$E1' '#$B3#$CC
    + #$E8#$C8,
    #$DB#$A8#$BD#$DA#$CF#$E1#$CF' '#$D8#$DA#$CF#$E8#$BF' '#$BF#$DB#$D7#$E8#$B3
    + #$E1' '#$A6#$C6#$D7#$E8#$BD#$D1' '#$B3#$CF#$E1#$EA' '#$AC#$CF#$C8#$CF' OS/2-0 CD-ROM '#$B9
    + #$DA#$BF#$E9#$DA#$A6' '#$D8#$DA#$CF#$E8#$BF' '#$BF#$DB#$D7#$E8#$B3' '#$C3
    + #$E1#$B3#$E1' '#$B8#$DA#$D1#$DD' '#$D8#$CA#$E1#$EA#$AF#$D7#$D8#$BA' '#$A6
    + #$C6#$D7#$E8#$BD#$D1#$E1#$D5#$C6': OS/2-0 '#$C8#$E8#$CF#$C3#$CC' '#$D8#$DA
    + #$CF#$E8#$BF' '#$BF#$DB#$D7#$E8#$B3' ('#$CA#$CF#$E8#$C2#$CC#$DA#$C6' HPFS '#$CA
    + #$DB#$CB#$DA#$BA#$C6' '#$CA#$DA' '#$D7#$CA' '#$B4#$DA#$D1#$DB' '#$BA#$DA
    + #$CD#$E9#$B5#$DA') '#$B0' '#$BF#$DB#$C9#$D1#$E8#$BD' '#$C8#$B9#$C6#$E8#$C4
    + ' '#$CA#$E8#$CD#$CA#$D8#$DA#$CF' '#$B3#$CF#$E1#$EA' '#$A8#$C6#$E8#$C6#$C2
    + ' '#$A6#$C6#$D7#$E8#$BD#$D1#$E1#$D5#$C6': '#$A5#$C8#$C6#$DB' '#$BF#$DB#$D7
    + #$E8#$B3' '#$CB#$DA#$B5' '#$B3#$CF#$E1#$C6' '#$AC#$CA#$A2' '#$C9#$CF#$CC
    + #$E8#$CD#$DA#$BD' '#$B0' '#$A8#$C8#$DA#$C4#$DA#$C6' '#$CA#$E1,
    #$B9#$E1' '#$C6#$E1#$C6#$EA'+'#$B3#$E5#$C6#$E5' IDE '#$CA#$DA' SATA '#$D8
    + #$DA#$CF#$E8#$BF' '#$BF#$DB#$D7#$E8#$B3' '#$C8#$DA#$B0#$CD#$E9#$DA' '#$CD
    + #$DA#$CD#$E9#$C6#$DB#$EA'b'#$C6#$DB#$B8#$E1#$CF' '#$D8#$DA#$CF#$E8#$BF#$B0
    + #$CD#$E9#$E8#$CD#$DA#$CF' '#$B0' '#$C4#$E1#$D5#$E1#$CF' '#$C8#$B9#$C6#$E8
    + #$C4' '#$BE#$DB#$B3' '#$C3#$DA#$B3#$D1#$E1' OK '#$CA#$E1#$B9#$E1' '#$C6
    + #$DB#$C6#$EA' '#$B3#$E5#$C6#$E5' '#$C8#$B9#$C6#$E8#$C4' '#$CA#$C4#$D1#$DA
    + #$C2#$E1' '#$C2#$DA#$CF' '#$C8#$DA#$D5#$E1#$CF' '#$A5#$A6#$B3#$C6' '#$CA
    + #$E1#$B9#$E1' '#$C6#$DB#$C6#$EA#$0E#$A5#$BC#$E8#$B8#$D1#$DB#$B3' '#$D7#$E1
    + #$BD#$DB#$A2#$D7#$07#$D7#$DB#$D7#$E8#$BD#$E1#$CC#$1A#$CA#$CF#$E8#$C2#$CC
    + #$DA#$C6#$E1' '#$A6#$C6#$D7#$E8#$BD#$D1' '#$B3#$CF#$DA' '#$CD#$C6#$E8#$C2
    + #$E8#$CF'~'#$CD#$E1' '#$CA#$DB#$CB#$DA#$BA#$C6#$E1' OS/2-0 '#$A6#$C6#$D7
    + #$E8#$BD#$D1' '#$D8#$CA#$E1' '#$C2#$DA' '#$CA#$E1#$B9#$E1' '#$C6#$DB#$C6
    + #$EA' HPFS '#$CA#$DB#$CB#$DA#$BA#$C6,
    ' '#$C2#$E2#$CF#$DB' '#$B3#$CF#$C2#$E1' '#$B4#$DA#$D1#$DB' '#$BA#$DA#$CD
    + #$E9#$B5#$DA' '#$CA#$E1#$B9#$E1' '#$C6#$DB#$C6', '#$A5#$B3#$DA#$CF' MB '#$C2
    + #$E1' '#$D1#$DB#$B4#$DD#$C6' '#$AC#$CA#$A2' '#$C2#$E2#$CF#$DB' '#$B3#$CF
    + #$DD#$C6' '#$CA#$E1#$B9#$E1' '#$C6#$DB#$C6#$EA'!'#$B3#$E5#$C6#$E5' IDE '#$CA
    + #$DA' SATA '#$D8#$DA#$CF#$E8#$BF' '#$BF#$DB#$D7#$E8#$B3' '#$C6#$E1#$A6#$EA
    + #$06#$BF#$DB#$D7#$E8#$B3' '#$1C#$CA#$DB#$CB#$DA#$BA#$C6' / '#$C5#$CF#$C6
    + ' / '#$BF#$E8#$CF#$DA#$A6#$CB' / '#$A5#$B3#$DA#$CF#$0A#$A5#$B3#$DA#$CF' (MB):'#$12
    + #$C6#$DB#$CF#$E8#$CA#$DA#$B8#$DB#$C2' '#$CA#$DB#$CB#$DA#$BA#$C6': '#$06
    + #$BF#$DB#$D7#$E8#$B3' '#$0D#$C9#$DA#$A6#$D1' '#$D7#$DB#$D7#$E8#$BD#$E1#$CC
    + ':'#$0C#$CB#$D1#$DB#$A8#$CC' '#$D1#$E1#$CA#$E1#$D1':1'#$D7#$C2#$CF#$E8#$B3
    + #$C2#$DA': '#$C9#$CF#$CC#$E8#$CD#$DA#$BD' '#$B3#$CF#$D1#$E1' '#$CA#$DB#$CB
    + #$DA#$BA#$C6#$E1#$CF' '#$D7#$CA' '#$C2#$C3#$E8#$CD' '#$CC#$DD#$B9#$E1' '#$CD
    + #$DA,
    #$CD#$E9#$EA'4'#$AC#$A6' '#$BF#$E8#$CF#$DA#$A6#$CB#$E1' '#$A6#$C6#$D7#$E8
    + #$BD#$D1#$E1#$CF' '#$BA#$C6#$E8#$CD' OS/2-0 '#$AC#$CF' '#$A8#$C8#$DA#$C4
    + #$DA#$C6' '#$CA#$E1#$B9#$E1' '#$C6#$DB#$C6': '#$14#$C8#$E8#$CF#$CD#$E9#$E5
    + #$BA#$C6#$DC#$CD#$E9' '#$BA#$DA#$CD#$E9#$B5#$DA': '#$0F#$A8#$C8#$D1#$CA
    + #$E8#$C5' '#$BA#$DA#$CD#$E9#$B5#$DA': #'#$C9#$DA#$A6#$D1' '#$D8#$DA#$CF
    + #$E8#$BF' '#$BF#$DB#$D7#$E8#$B3#$E1' '#$D7#$E8#$C3#$DA#$C6#$DA#$C6#$E8#$C2
    + #$CF' '#$D8#$B8#$E8#$B9#$E1#$EA#$1B#$A4#$C6#$DD#$B5#$E8#$CF#$D8' '#$B3#$CF
    + #$E1' '#$A4#$C8#$E1#$B3#$E8#$D6#$DA' '#$B3#$CF#$DD#$C6'...'#$0D#$CA#$CF
    + #$E8#$C2#$CC#$DA#$C6' '#$C9#$DA#$A6#$D1':'#$18#$A6#$C6#$D7#$E8#$BD#$D1#$E1
    + #$D5#$C6' '#$CA#$E8#$CD#$CF#$E8#$C3' '#$D8#$CD#$E9#$E1#$B9#$E1#$EA'$OS/2-0 '#$AC
    + #$CF' '#$A6#$C6#$D7#$E8#$BD#$D1#$E1#$D5#$C6' '#$D7#$CC#$E8#$C8#$DE#$CF#$E8
    + #$C1' '#$D8#$CD#$E9#$E1#$B9#$E1#$EA#$15' '#$BD#$DB' '#$C9#$DA#$A6#$D1' '#$B3
    + #$C8#$DB' '#$D8#$CD#$E9#$E1#$B9#$E1' ',
    '(8'#$D8#$DA#$CF#$E8#$BF' '#$BF#$DB#$D7#$E8#$B3' '#$AC#$B4#$C6' OS/2-0 '#$B8
    + #$DA#$D1#$DD' '#$B3#$CF#$E1': '#$CA#$DB#$CB#$DA#$BA#$C6' % '#$D8#$CA#$E1
    + ' '#$BF#$E8#$CF#$DA#$A6#$CB' C:'#$EA'o'#$BF#$E8#$CF#$DA#$A6#$CB' '#$C3#$E1
    + #$B3#$E1' CD-ROM '#$CA#$E1#$CF' '#$B3#$CF#$E1' '#$A5#$CA#$DA#$CF' '#$B8
    + #$DA#$D1#$DD' '#$B3#$CF#$DD#$C6' '#$CA#$E1#$B9#$E1' '#$C6#$DB#$C6#$EA' '#$CB
    + #$DA#$D6#$DA' (%) '#$B0' '#$A4#$C6#$E8#$CD#$DA#$C6#$E8#$CD' '#$D7#$E1#$BD
    + #$DB#$A2#$D7' '#$C8#$CF#$E1' '#$D7#$DB#$D7#$E8#$BD#$E1#$CC' '#$D7#$E1#$BD
    + #$DB#$A2#$D7#$E1' '#$CA#$C4#$D1#$DA#$C6#$E5' '#$CD#$DA#$CD#$E9#$EA#$13#$CA
    + #$DB#$CB#$DA#$BA#$C6' '#$D7#$DA#$CF#$C1#$DB' '#$C8#$DE#$CF#$E8#$C1#$EA#$1E
    + #$AC#$B3#$BD#$DB' '#$CA#$DB#$CB#$DA#$BA#$C6#$E1' '#$A4#$C6#$E8#$C2#$C2' 16 MB '#$D1
    + #$DA#$B5#$E1#$EA#$14#$BF#$DB#$D7#$E8#$B3#$E1' '#$D1#$E1#$B4#$DA#$CF' '#$C2
    + #$E8#$CF#$DD#$BD#$DB#$EA#$19#$A5#$B5#$E1' '#$B4#$DA#$D1#$DB' '#$BA#$DA,
    #$CD#$E9#$B5#$DA' '#$CA#$E1#$B9#$E1' '#$C6#$DB#$C6#$EA#$0F#$CA#$DB#$CB#$DA
    + #$BA#$C6' '#$CC#$DD#$B9#$CA#$E1#$C6': '#$18#$AC#$CF' '#$D7#$CA' '#$C2#$C3
    + #$E8#$CD' '#$D8#$DA#$CF#$DB#$CD#$E9#$E1' '#$CD#$DA#$CA#$E1#$EA']OS/2-0 '#$AC
    + #$CF' '#$CA#$DD#$BD' '#$AC#$D1#$DA#$B3#$DA#$CF' '#$BA#$C6#$E8#$CD' '#$BF
    + #$DB#$D7#$E8#$B3#$E1#$CF' '#$D5#$DD#$CF#$DD' (2 MB) '#$B4#$DA#$D1#$DB' '#$C3
    + #$DA#$B3#$C2#$E1' '#$D8#$CA#$E1': '#$CA#$DB#$CB#$DA#$BA#$C6#$B5#$DD#$D1
    + #$DB' '#$CC#$DD#$B9#$E1' '#$A5#$CA#$DA#$CF' '#$C2#$E2#$CF#$DB' '#$B3#$CF
    + #$DD#$C6#$EA';'#$AC#$B3#$BD#$DB' HPFS '#$CA#$DB#$CB#$DA#$BA#$C6' (07h) '#$CA
    + #$E1#$B9#$E1' '#$C6#$DB#$C6' '#$CA#$DA' '#$B4#$DA#$D1#$DB' '#$BA#$DA#$CD
    + #$E9#$B5#$DA#$CD#$E9' '#$C2#$E2#$CF#$DB' '#$B3#$CF#$DD#$C6#$EA#$1E#$C9#$CF
    + #$CC#$E8#$CD#$DA#$BD' '#$CA#$E8#$CD#$CF#$E8#$C3' '#$D8#$CD#$E9#$E1#$B9#$E1
    + ' ('#$C2#$E8#$CF#$DD#$BD#$DB' A'#$C8#$E8#$CF#$C3#$CC' '#$D8#$DA#$CF#$E8
    + #$BF' '#$BF,
    #$DB#$D7#$E8#$B3#$E1' '#$B4#$DA#$D1#$DB' '#$BA#$DA#$CD#$E9#$B5#$DA' '#$C6
    + #$E1#$A6': '#$A8#$C6#$E8#$C6#$C2' '#$A6#$C6#$D7#$E8#$BD#$D1#$E1#$D5#$C6
    + ' '#$CA#$E8#$CD#$CA#$D8#$DA#$CF' '#$B3#$CF#$DD#$C6#$EA#$18' CD-ROM '#$AC
    + ' '#$C8#$DA#$B0#$CD#$E9#$DA' '#$CD#$DA#$CD#$E9#$C6#$DB#$EA'!'#$CA#$DD#$BD
    + ' '#$AC#$D1#$DA#$B3#$DA' ('#$BF#$DB#$D7#$E8#$B3#$E1#$CF' '#$D5#$DD#$CF#$DD
    + ') '#$B4#$DD#$CA' '#$B9#$E5#$BD#$EA#$10' '#$C8#$BF#$E9#$DA' '#$CD#$DA#$B8
    + #$E8#$B9#$E1' '#$C6#$DA#$EA#$10#$B3#$C8#$DB' '#$B3#$CF#$DA' '#$CD#$DA#$CD
    + #$E9#$C6#$DB': '#$1E#$BF#$DB#$D7#$E8#$B3' '#$C8#$DE#$CF#$E8#$C1' '#$CA#$DA
    + ' '#$D1#$E1#$B4#$DA'-'#$D7#$DD#$CF#$B3#$E8#$D6#$DB#$C2': '#$17'CONFIG.SYS '#$D1
    + #$E1#$B4#$DA' '#$CD#$DA#$CD#$E9#$C6#$DB#$EA#$11#$BF#$DB#$D7#$E8#$B3#$E1
    + #$CF' '#$CA#$DD#$BD' '#$AC#$D1#$DA#$B3#$DA'v'#$CC#$DA#$C6' '#$C4#$E1#$B4
    + #$C2#$E1' '#$B3#$E5#$C6#$E5' '#$C8#$B9#$C6#$E8#$C4#$E1#$CF' '#$A5#$A6#$B3
    + #$C6' '#$CA#$DA' '#$D5#$DB#$CF#$E5,
    #$C6#$DA#$CC' '#$CA#$E1#$B9#$E1' '#$C6#$DB#$C6'; '#$C2#$DC#$CF#$CD#$DD#$B3
    + #$E8#$C2' '#$B6#$CF' '#$C2#$DC#$CF' '#$B3#$DC' '#$C4#$DB#$CD#$E9#$E1' '#$CA
    + #$C4#$D1#$DA#$CD#$E9#$EA' '#$CB#$DA#$D6#$DA' CONFIG.SYS '#$AC' SET LANGUAGE= '#$D8
    + #$CD#$E9#$EA'}OS/2-0 '#$AC#$B3#$BD#$DB' '#$C8#$E8#$CF#$DA#$C3#$CC#$DB#$B3
    + ' HPFS '#$CA#$DB#$CB#$DA#$BA#$C6#$E1' (07h) '#$A6#$C6#$D7#$E8#$BD#$D1' '#$D8
    + #$CD#$E9#$EA' '#$BF#$DB#$D7#$E8#$B3#$E1#$CF' '#$C8#$E8#$CF#$C3#$CC' 4 MB '#$CA
    + #$DD#$BD' '#$AC#$D1#$DA#$B3#$DA#$CF' '#$BA#$C6#$E8#$CD' '#$B4#$DA#$D1#$DB
    + ' '#$C3#$DA#$B3#$E1' (OS2LDR, OS2KRNL, HPFS.IFS)'#$EA#$9B#$BF#$DB#$C9#$D1
    + #$E8#$BD' '#$D8#$D1#$E5' HPFS, OS/2 '#$AC#$CF' '#$C9#$DA#$A6#$D1' '#$D7
    + #$DB#$D7#$E8#$BD#$E1#$CC#$EA' NTFS ',
    #$C4#$DB#$CD#$E9#$E1' Windows '#$B0' Linux '#$AC#$CF' '#$D7#$DA#$C3#$E1
    + ' '#$C9#$DA#$A6#$D1' '#$CB#$DA#$B5' '#$B3#$CF#$DA' '#$D7#$D8#$BA'; OS/2-0 '#$C4
    + #$DD#$BD#$E5' '#$C3#$E1#$B3#$E1#$A6' '#$B8#$DA#$D1#$DD' '#$D8#$CD#$E9#$EA
    + ' '#$C9#$CF#$CC#$E8#$CD#$DA#$BD' '#$C6#$CD#$E9': '#$C9#$DA#$A6#$D1' '#$CF
    + #$E1#$B4#$E1' '#$A5#$CA#$DA#$CF' '#$A6#$C6#$D7#$E8#$BD#$D1#$EA'$'#$CC#$DA
    + #$A8#$D7' '#$CA#$DA' Tab '#$B0' Enter '#$B3#$DC' '#$CA#$E8#$CD#$CA#$D8#$DA
    + #$CF' '#$B3#$CF#$DD#$C6#$EA'1'#$A6#$C6#$D7#$E8#$BD#$D1#$E1#$D5#$C6' '#$C3
    + #$E1#$B3#$E1' '#$CA#$E1#$CF#$DB#$CD#$E9#$E1' '#$B3#$CC#$E8#$C8#$DB#$A8#$BD
    + #$DA#$CF' '#$A5#$CA#$DA#$CF' '#$B8#$DA#$D1#$DD' '#$B3#$CF#$CA#$E1#$C6'?.'#$CA
    + #$DB#$CB#$DA#$BA#$C6' '#$C9#$CF#$CC#$E8#$CD#$DA#$BD' '#$B3#$CF#$CA#$E1#$C6
    + '? '#$AC#$CF' '#$D7#$CA' '#$C2#$C3#$E8#$CD' '#$D8#$DA#$CF#$DB#$CD#$E9#$E1
    + ' '#$CD#$DA#$CA#$E1#$EA#$1E#$C9#$CF#$CC#$E8#$CD#$DA#$BD' ',
    #$D8#$B8#$E8#$B9#$E1', '#$A4#$C8#$E1#$B3#$E8#$D6#$DA' '#$B3#$CF#$DD#$C6
    + '...'#$07#$84#$EA#$E0#$A6#$A0#$A2#$A0#$0A#$8A#$AB#$A0#$A2#$A8#$A0#$E2#$E3
    + #$E0#$A0#$04#$85#$A7#$A8#$AA#$05#$8C#$A8#$E8#$AA#$A0#$1F#$8F#$AE#$A4#$A4
    + #$E0#$EA#$A6#$AA#$A0' '#$AD#$A0' '#$E1#$A5#$E0#$A8#$A9#$AD#$A8' '#$E3#$E1
    + #$E2#$E0#$AE#$A9#$E1#$E2#$A2#$A0#$0D#$8E#$E1#$AD#$AE#$A2#$A5#$AD' '#$A5
    + #$AA#$E0#$A0#$AD#$12#$84#$AE#$AF#$EA#$AB#$AD#$A8#$E2#$A5#$AB#$A5#$AD' '#$A5
    + #$AA#$E0#$A0#$AD'$'#$90#$A0#$A7#$E8#$A8#$E0#$A5#$AD#$AE' '#$E3#$AF#$E0#$A0
    + #$A2#$AB#$A5#$AD#$A8#$A5' '#$AD#$A0' '#$A7#$A0#$E5#$E0#$A0#$AD#$A2#$A0#$AD
    + #$A5#$E2#$AE#$13#$8F#$AE#$A4#$A4#$E0#$EA#$A6#$AA#$A0' '#$AD#$A0' PCMCIA'#$13
    + #$8F#$AE#$A4#$A4#$E0#$EA#$A6#$AA#$A0' '#$AD#$A0' CD-ROM'#$07#$8F#$E0#$A8
    + #$AD#$E2#$A5#$E0'$'#$8F#$AE#$A4#$A4#$E0#$EA#$A6#$AA#$A0' '#$AD#$A0' '#$AC
    + #$E3#$AB#$E2#$A8#$AC#$A5#$A4#$A8#$A9#$AD#$A8' '#$E3#$E1#$E2#$E0#$AE#$A9
    + #$E1#$E2#$A2#$A0#$1A#$8F#$AE#$A4#$A4#$E0#$EA#$A6#$AA#$A0' '#$AD#$A0' S',
    'CSI '#$A0#$A4#$A0#$AF#$E2#$A5#$E0#$A8#$1C#$8F#$AE#$A4#$A4#$E0#$EA#$A6#$AA
    + #$A0#$E2#$A0' '#$AD#$A5' '#$A5' '#$A8#$AD#$E1#$E2#$A0#$AB#$A8#$E0#$A0#$AD
    + #$A0#$19#$8F#$AE#$E1#$AE#$E7#$A2#$A0#$E9#$AE' '#$E3#$E1#$E2#$E0#$AE#$A9
    + #$E1#$E2#$A2#$AE' PS/2'#$09#$81#$A5#$A7' '#$AC#$A8#$E8#$AA#$A0#$06#$E6#$A2
    + #$A5#$E2#$A5#$AD#$04#$8D#$EF#$AC#$A0#$19#$8F#$AE#$A4#$A4#$E0#$EA#$A6#$AA
    + #$A0#$E2#$A0' '#$A5' '#$A8#$AD#$E1#$E2#$A0#$AB#$A8#$E0#$A0#$AD#$A0#$05#$84
    + #$E0#$E3#$A3#$AE#$16#$8D#$EF#$AC#$A0' '#$E1#$A2#$EA#$E0#$A7#$A0#$AD#$A8
    + ' '#$AF#$E0#$A8#$AD#$E2#$A5#$E0#$A8#$15#$80#$A2#$E2#$AE#$AC#$A0#$E2#$A8
    + #$E7#$AD#$AE' '#$AE#$E2#$AA#$E0#$A8#$A2#$A0#$AD#$A5#$15#$88#$AD#$E1#$E2
    + #$A0#$AB#$A8#$E0#$A0#$AD#$A5' '#$AD#$A0' OS/2-0'#$05#$8D#$A0#$A7#$A0#$A4
    + #$05#$8F#$AE#$AC#$AE#$E9#$08#$90#$A0#$A7#$E8#$A8#$E0#$A5#$AD#$0E#$91#$A2
    + #$AE#$A1#$AE#$A4#$AD#$AE' '#$AC#$EF#$E1#$E2#$AE#$08#$A7#$A0#$E0#$A5#$A6
    + #$A4#$A0#$E9#$05#$8E#$E2#$AA#$A0#$A7#$0B#$84#$AE#$A1#$E0#$A5' '#$A4#$AE
    + #$E8#$AB#$A8#$19#$8A#$AE,
    #$AD#$E4#$A8#$A3#$E3#$E0#$A0#$E6#$A8#$EF' '#$AD#$A0' '#$E1#$A8#$E1#$E2#$A5
    + #$AC#$A0#$E2#$A0#$19#$90#$A0#$A7#$A4#$A5#$AB#$EF#$AD#$A5' '#$AD#$A0' '#$E2
    + #$A2#$EA#$E0#$A4#$A8#$EF' '#$A4#$A8#$E1#$AA#$0B#$94#$AE#$E0#$AC#$A0#$E2
    + #$A8#$E0#$A0#$AD#$A5#$13#$88#$A7#$A1#$AE#$E0' '#$AD#$A0' '#$AA#$AE#$AC#$AF
    + #$AE#$AD#$A5#$AD#$E2#$A8#$16#$8F#$E0#$A5#$E5#$A2#$EA#$E0#$AB#$EF#$AD#$A5
    + ' '#$AD#$A0' '#$E4#$A0#$A9#$AB#$AE#$A2#$A5#$15#$88#$AD#$E1#$E2#$A0#$AB#$A8
    + #$E0#$A0#$AD#$A5#$E2#$AE' '#$A7#$A0#$A2#$EA#$E0#$E8#$A8#$11#$8B#$A5#$E1
    + #$AD#$AE' '#$A8#$AD#$E1#$E2#$A0#$AB#$A8#$E0#$A0#$AD#$A5#$15#$90#$A0#$A7
    + #$E8#$A8#$E0#$A5#$AD#$AE' '#$A8#$AD#$E1#$E2#$A0#$AB#$A8#$E0#$A0#$AD#$A5
    + #$05#$88#$A7#$E5#$AE#$A4#$06#$91#$EA#$A7#$A4#$A0#$A9#$06#$88#$A7#$E2#$E0
    + #$A8#$A9#$15#$88#$AD#$E1#$E2#$A0#$AB#$A8#$E0#$A0#$A9' '#$A2' '#$E2#$AE#$A7
    + #$A8' '#$A4#$EF#$AB#$0C#$91#$AB#$A5#$A4#$A2#$A0#$E9' '#$A4#$A8#$E1#$AA';HPFS - '#$A2
    + #$A8#$E1#$AE#$AA#$AE#$AF#$E0#$AE#$A8#$A7#$A2#$AE#$A4#$A8#$E2#$A5#$AB#$AD
    + #$A0' '#$E4#$A0#$A9#$AB,
    #$AE#$A2#$A0' '#$E1#$A8#$E1#$E2#$A5#$AC#$A0' ('#$AF#$E0#$A5#$AF#$AE#$E0
    + #$EA#$E7#$A2#$A0' '#$E1#$A5')-NTFS - '#$E1#$AF#$AE#$A4#$A5#$AB#$A5#$AD#$A0
    + ' '#$E1' Windows '#$A8' Linux (NTFS.IFS):FAT32 - '#$E7#$A5#$E2#$A5' '#$E1
    + #$A5' '#$AD#$A0#$A2#$E1#$EF#$AA#$EA#$A4#$A5': DOS, Windows, Linux (FAT32.IFS);'#$81
    + #$A5#$A7' '#$E4#$AE#$E0#$AC#$A0#$E2#$A8#$E0#$A0#$AD#$A5': '#$A7#$A0#$AF
    + #$A0#$A7#$A2#$A0#$AD#$A5' '#$AD#$A0' '#$E4#$A0#$A9#$AB#$AE#$A2#$A5#$E2#$A5
    + ' (HPFS, NTFS, FAT32)'#$0A#$94#$AE#$E0#$AC#$A0#$E2#$A8#$E0#$A0#$A9'&'#$8E
    + #$E1#$AD#$AE#$A2#$AD#$A0' '#$E1#$A8#$E1#$E2#$A5#$AC#$A0' '#$A8' Presentation Manager*'#$90
    + #$A0#$A1#$AE#$E2#$A5#$AD' '#$AF#$AB#$AE,
    #$E2' (Workplace Shell) '#$A8' LaunchPad*'#$8F#$AE#$AC#$AE#$E9#$AD#$A8' '#$AF
    + #$E0#$AE#$A3#$E0#$A0#$AC#$A8' (ATTRIB, XCOPY, EDLIN...)0'#$8F#$E0#$AE#$A3
    + #$E0#$A0#$AC#$A8' '#$A7#$A0' '#$AF#$E0#$AE#$A2#$A5#$E0#$AA#$A0' '#$AD#$A0
    + ' '#$A1#$A8#$A1#$AB#$A8#$AE#$E2#$A5#$AA#$A8#$E2#$A5' (TEST*.EXE)'#$1F#$82
    + #$A8#$E0#$E2#$E3#$A0#$AB#$A5#$AD' '#$A4#$A8#$E1#$AA' '#$A2' '#$AF#$A0#$AC
    + #$A5#$E2#$E2#$A0' (4 MB)='#$88#$A3#$E0#$A8' '#$A8' '#$A7#$A0#$A1#$A0#$A2
    + #$AB#$A5#$AD#$A8#$EF' (Klondike, '#$98#$A0#$E5', Astromancie, Onirologie...)<'#$8C
    + #$E3#$AB#$E2#$A8#$AC#$A5#$A4#$A8#$EF' ('#$96#$A8#$E4#$E0#$AE#$A2' '#$A7
    + #$A2#$E3#$AA', MP3 '#$AF#$AB#$A5#$A9#$EA#$E0',',
    ' Notator, '#$A7#$A2#$E3#$AA#$AE#$A2#$A8' '#$AA#$A0#$E0#$E2#$A8')F'#$8C
    + #$E0#$A5#$A6#$A0' TCP/IP (PRO/1000, PCnet ; Outlink, '#$AC#$E0#$A5#$A6#$AE
    + #$A2#$A8' '#$E3#$E1#$E2#$E0#$AE#$A9#$E1#$E2#$A2#$A0' SMB, PING)'#$0A#$88
    + #$AD#$E1#$E2#$A0#$AB#$A8#$E0#$A0#$A9#$0B#$90#$A5#$E1#$E2#$A0#$E0#$E2#$A8
    + #$E0#$A0#$A9#$14#$84#$AE#$A1#$E0#$A5' '#$A4#$AE#$E8#$AB#$A8' '#$A2' OS/2-0v'#$92
    + #$A0#$A7#$A8' '#$AF#$E0#$AE#$A3#$E0#$A0#$AC#$A0' '#$A8#$AD#$E1#$E2#$A0#$AB
    + #$A8#$E0#$A0' OS/2-0 '#$AD#$A0' '#$E2#$A2#$EA#$E0#$A4#$A8#$EF' '#$A4#$A8
    + #$E1#$AA' '#$AD#$A0' '#$AA#$AE#$AC#$AF#$EE#$E2#$EA#$E0#$A0'. '#$91#$AB#$A5
    + #$A4' '#$E2#$AE#$A2#$A0' OS/2-0 '#$E9#$A5' '#$E1#$E2#$A0#$E0#$E2#$A8#$E0
    + #$A0' '#$AE#$E2' '#$E2#$A2#$EA#$E0#$A4#$A8#$EF' '#$A4#$A8#$E1#$AA', '#$A1
    + #$A5#$A7' CD-',
    'ROM.'#$D0#$8B#$A5#$E1#$AD#$AE' '#$A8#$AD#$E1#$E2#$A0#$AB#$A8#$E0#$A0#$AD
    + #$A5': OS/2-0 '#$A8#$A7#$AF#$AE#$AB#$A7#$A2#$A0' '#$AF#$EA#$E0#$A2#$A8#$EF
    + ' '#$E2#$A2#$EA#$E0#$A4' '#$A4#$A8#$E1#$AA' ('#$E1#$EA#$E9#$A5#$E1#$E2#$A2
    + #$E3#$A2#$A0#$E9' '#$A4#$EF#$AB' HPFS '#$A8#$AB#$A8' '#$E6#$EF#$AB#$AE#$E2
    + #$AE' '#$E1#$A2#$AE#$A1#$AE#$A4#$AD#$AE' '#$AC#$EF#$E1#$E2#$AE') '#$A8' '#$E1
    + #$E2#$A0#$AD#$A4#$A0#$E0#$E2#$AD#$A8#$E2#$A5' '#$A8#$A7#$A1#$AE#$E0#$A8
    + '. '#$90#$A0#$A7#$E8#$A8#$E0#$A5#$AD#$AE' '#$A8#$AD#$E1#$E2#$A0#$AB#$A8
    + #$E0#$A0#$AD#$A5': '#$A2#$A8#$A5' '#$E0#$A0#$A7#$A4#$A5#$AB#$EF#$E2#$A5
    + ' '#$A4#$A8#$E1#$AA#$A0' '#$A8' '#$A8#$A7#$A1#$A8#$E0#$A0#$E2#$A5' '#$E4
    + #$AE#$E0#$AC#$A0#$E2#$A8#$E0#$A0#$AD#$A5#$E2#$AE' '#$A8' '#$AA#$AE#$AC#$AF
    + #$AE#$AD#$A5#$AD#$E2#$A8#$E2#$A5'.$'#$8D#$A5' '#$A5' '#$AE#$E2#$AA#$E0#$A8
    + #$E2' '#$E2#$A2#$EA#$E0#$A4' '#$A4#$A8#$E1#$AA' IDE '#$A8#$AB#$A8' SATA.t'#$80
    + #$AA#$AE,
    ' '#$A8#$A7#$A1#$AE#$E0#$A8#$E2#$A5' '#$A7#$A0' '#$E5#$A0#$E0#$A4#$E3#$A5
    + #$E0' '#$A8' '#$A4#$EA#$E0#$A6#$A0#$A2#$A0' '#$AF#$AE'-'#$A4#$AE#$AB#$E3
    + ' '#$E1#$A0' '#$AF#$E0#$A0#$A2#$A8#$AB#$AD#$A8', '#$A8#$A7#$A1#$A5#$E0#$A5
    + #$E2#$A5' OK. '#$87#$A0' '#$A4#$A0' '#$AF#$E0#$AE#$AC#$A5#$AD#$A8#$E2#$A5
    + ' '#$A8#$A7#$A1#$AE#$E0', '#$A8#$A7#$A1#$A5#$E0#$A5#$E2#$A5' '#$A8#$AA#$AE
    + #$AD#$A0#$E2#$A0' '#$A4#$AE' '#$AD#$A5#$A3#$AE'.'#$14#$90#$A5#$A3#$A8#$AE
    + #$AD#$A0#$AB#$AD#$A8' '#$AD#$A0#$E1#$E2#$E0#$AE#$A9#$AA#$A8#$07#$91#$A8
    + #$E1#$E2#$A5#$AC#$A0' '#$88#$AD#$E1#$E2#$A0#$AB#$A8#$E0#$A0#$AD#$A8' '#$A2
    + ' '#$AC#$AE#$AC#$A5#$AD#$E2#$A0' '#$E3#$E1#$E2#$E0#$AE#$A9#$E1#$E2#$A2#$A0
    + #$8A#$88#$A7#$A1#$A5#$E0#$A5#$E2#$A5' '#$A4#$EF#$AB#$A0', '#$A2' '#$AA#$AE
    + #$A9#$E2#$AE' '#$E9#$A5' '#$E1#$A5' '#$A8#$AD#$E1#$E2#$A0#$AB#$A8#$E0#$A0
    + ' OS/2-0. '#$87#$A0' '#$A4#$A0' '#$E1#$EA#$A7#$A4#$A0#$A4#$A5#$E2#$A5' '#$A4
    + #$EF#$AB' HPFS, '#$A8#$A7#$A1#$A5#$E0,
    #$A5#$E2#$A5' '#$E1#$A2#$AE#$A1#$AE#$A4#$AD#$AE' '#$AC#$EF#$E1#$E2#$AE', '#$A2
    + #$EA#$A2#$A5#$A4#$A5#$E2#$A5' '#$E0#$A0#$A7#$AC#$A5#$E0#$A0' '#$A2' MB '#$A8
    + ' '#$A8#$A7#$A1#$A5#$E0#$A5#$E2#$A5' '#$91#$EA#$A7#$A4#$A0#$A9'.'#$1D#$8D
    + #$EF#$AC#$A0' '#$E2#$A2#$EA#$E0#$A4' '#$A4#$A8#$E1#$AA' IDE '#$A8#$AB#$A8
    + ' SATA.'#$05#$84#$A8#$E1#$AA' '#$1F#$84#$EF#$AB' / '#$E2#$A8#$AF' / '#$E3
    + #$E1#$E2#$E0#$AE#$A9#$E1#$E2#$A2#$AE' / '#$E0#$A0#$A7#$AC#$A5#$E0#$0C#$90
    + #$A0#$A7#$AC#$A5#$E0' (MB):'#$0C#$88#$A7#$A1#$E0#$A0#$AD' '#$A4#$EF#$AB
    + ': '#$05#$A4#$A8#$E1#$AA' '#$10#$94#$A0#$A9#$AB#$AE#$A2#$A0' '#$E1#$A8#$E1
    + #$E2#$A5#$AC#$A0':'#$0F#$85#$E2#$A8#$AA#$A5#$E2' '#$AD#$A0' '#$E2#$AE#$AC
    + #$A0':4'#$82#$AD#$A8#$AC#$A0#$AD#$A8#$A5': '#$E4#$AE#$E0#$AC#$A0#$E2#$A8
    + #$E0#$A0#$AD#$A5#$E2#$AE' '#$A8#$A7#$E2#$E0#$A8#$A2#$A0' '#$A2#$E1#$A8#$E7
    + #$AA#$A8' '#$A4#$A0#$AD#$AD#$A8' '#$A2' '#$A4#$EF#$AB#$A0'.='#$88#$A7#$A1
    + #$A5#$E0#$A5#$E2,
    #$A5' '#$AA#$AE#$AC#$AF#$AE#$AD#$A5#$AD#$E2#$A8#$E2#$A5' '#$AD#$A0' OS/2-0 '#$A7
    + #$A0' '#$A8#$AD#$E1#$E2#$A0#$AB#$A8#$E0#$A0#$AD#$A5' '#$AD#$A0' '#$E3#$E1
    + #$E2#$E0#$AE#$A9#$E1#$E2#$A2#$AE' '#$12#$8D#$A5#$AE#$A1#$E5#$AE#$A4#$A8
    + #$AC#$AE' '#$AC#$EF#$E1#$E2#$AE': '#$0F#$8D#$A0#$AB#$A8#$E7#$AD#$AE' '#$AC
    + #$EF#$E1#$E2#$AE': )'#$8F#$E0#$A5#$E5#$A2#$EA#$E0#$AB#$EF#$AD#$A5' '#$AD
    + #$A0' '#$E4#$A0#$A9#$AB#$AE#$A2#$A5#$E2#$A5' '#$AD#$A0' '#$E2#$A2#$EA#$E0
    + #$A4#$A8#$EF' '#$A4#$A8#$E1#$AA'.'#$12#$8C#$AE#$AB#$EF', '#$A8#$A7#$E7#$A0
    + #$AA#$A0#$A9#$E2#$A5'...'#$0B#$92#$A5#$AA#$E3#$E9' '#$E4#$A0#$A9#$AB':'#$1D
    + #$88#$AD#$E1#$E2#$A0#$AB#$A8#$E0#$A0#$AD#$A5#$E2#$AE' '#$A1#$A5#$E8#$A5
    + ' '#$AD#$A5#$E3#$E1#$AF#$A5#$E8#$AD#$AE'. '#$88#$AD#$E1#$E2#$A0#$AB#$A8
    + #$E0#$A0#$AD#$A5#$E2#$AE' '#$AD#$A0' OS/2-0 '#$A7#$A0#$A2#$EA#$E0#$E8#$A8
    + '.'#$11' '#$E4#$A0#$A9#$AB#$A0' '#$AA#$AE#$AF#$A8#$E0#$A0#$AD#$A8' (B'#$92
    + #$A2#$EA#$E0#$A4#$A8#$EF#$E2' '#$A4,
    #$A8#$E1#$AA' '#$A2#$A5#$E7#$A5' '#$E1#$E2#$A0#$E0#$E2#$A8#$E0#$A0' OS/2-0: '#$A4
    + #$EF#$AB#$EA#$E2' % '#$E9#$A5' '#$A1#$EA#$A4#$A5' '#$E3#$E1#$E2#$E0#$AE
    + #$A9#$E1#$E2#$A2#$AE' C:.'#$8E#$88#$A7#$A2#$A0#$A4#$A5#$E2#$A5' CD-ROM '#$AE
    + #$E2' '#$E3#$E1#$E2#$E0#$AE#$A9#$E1#$E2#$A2#$AE#$E2#$AE' '#$A8' '#$A8#$A7
    + #$A1#$A5#$E0#$A5#$E2#$A5' '#$90#$A5#$E1#$E2#$A0#$E0#$E2#$A8#$E0#$A0#$A9
    + '. '#$85#$A7#$A8#$AA#$EA#$E2' (%) '#$A8' '#$A4#$E0#$E3#$A3#$A8#$E2#$A5' '#$AD
    + #$A0#$E1#$E2#$E0#$AE#$A9#$AA#$A8' '#$AC#$AE#$A3#$A0#$E2' '#$A4#$A0' '#$E1
    + #$A5' '#$AF#$E0#$AE#$AC#$A5#$AD#$EF#$E2' '#$AF#$AE'-'#$AA#$EA#$E1#$AD#$AE
    + ' '#$A2' '#$8D#$A0#$E1#$E2#$E0#$AE#$A9#$AA#$A8' '#$AD#$A0' '#$E1#$A8#$E1
    + #$E2#$A5#$AC#$A0#$E2#$A0'.'#$1E#$92#$A0#$A1#$AB#$A8#$E6#$A0#$E2#$A0' '#$AD
    + #$A0' '#$A4#$EF#$AB#$AE#$A2#$A5#$E2#$A5' '#$A5' '#$AF#$EA#$AB#$AD#$A0'.'#$1C
    + #$85#$A4#$A8#$AD' '#$A4#$EF#$AB' '#$A8#$A7#$A8#$E1#$AA#$A2#$A0' '#$AF#$AE
    + #$AD#$A5' 1',
    '6 MB.'#$1A#$83#$E0#$A5#$E8#$AA#$A0' '#$AF#$E0#$A8' '#$A7#$A0#$AF#$A8#$E1
    + ' '#$AD#$A0' '#$A4#$A8#$E1#$AA#$A0'.'#$1E#$8F#$EA#$E0#$A2#$AE' '#$A8#$A7
    + #$A1#$A5#$E0#$A5#$E2#$A5' '#$E1#$A2#$AE#$A1#$AE#$A4#$AD#$AE' '#$AC#$EF#$E1
    + #$E2#$AE'.'#$16#$84#$A0' '#$E1#$A5' '#$A8#$A7#$E2#$E0#$A8#$A5' '#$AB#$A8
    + ' '#$A4#$EF#$AB#$EA#$E2' $'#$82#$E1#$A8#$E7#$AA#$A8#$E2#$A5' '#$AC#$E3' '#$A4
    + #$A0#$AD#$AD#$A8' '#$E9#$A5' '#$A1#$EA#$A4#$A0#$E2' '#$A7#$A0#$A3#$E3#$A1
    + #$A5#$AD#$A8'.s'#$8D#$A0#$E7#$A0#$AB#$AE#$E2#$AE' '#$AD#$A0' '#$A4#$A8#$E1
    + #$AA#$A0' '#$E2#$E0#$EF#$A1#$A2#$A0' '#$A4#$A0' '#$A5' '#$E1#$A2#$AE#$A1
    + #$AE#$A4#$AD#$AE' (2 MB) '#$A7#$A0' '#$A7#$A0#$E0#$A5#$A6#$A4#$A0#$E9#$A0
    + #$E2#$A0' '#$AE#$A1#$AB#$A0#$E1#$E2' '#$AD#$A0' OS/2-0: '#$A8#$A7#$E2#$E0
    + #$A8#$A9#$E2#$A5' '#$A8' '#$E1#$EA#$A7#$A4#$A0#$A9#$E2#$A5' '#$AE#$E2#$AD
    + #$AE#$A2#$AE' '#$A4#$EF#$AB#$AE#$A2#$A5#$E2#$A5'.;'#$88#$A7#$A1#$A5#$E0
    + #$A5#$E2#$A5' '#$A4#$EF#$AB' H',
    'PFS (07h) '#$A8#$AB#$A8' '#$A3#$AE' '#$E1#$EA#$A7#$A4#$A0#$A9#$E2#$A5' '#$A2
    + ' '#$E1#$A2#$AE#$A1#$AE#$A4#$AD#$AE#$E2#$AE' '#$AC#$EF#$E1#$E2#$AE'.%'#$94
    + #$AE#$E0#$AC#$A0#$E2#$A8#$E0#$A0#$AD#$A5#$E2#$AE' '#$A1#$A5#$E8#$A5' '#$AD
    + #$A5#$E3#$E1#$AF#$A5#$E8#$AD#$AE' ('#$A3#$E0#$A5#$E8#$AA#$A0' L'#$8D#$EF
    + #$AC#$A0' '#$E1#$A2#$AE#$A1#$AE#$A4#$AD#$AE' '#$AC#$EF#$E1#$E2#$AE' '#$AD
    + #$A0' '#$AF#$EA#$E0#$A2#$A8#$EF' '#$E2#$A2#$EA#$E0#$A4' '#$A4#$A8#$E1#$AA
    + ': '#$A8#$A7#$AF#$AE#$AB#$A7#$A2#$A0#$A9#$E2#$A5' '#$E0#$A0#$A7#$E8#$A8
    + #$E0#$A5#$AD#$AE' '#$A8#$AD#$E1#$E2#$A0#$AB#$A8#$E0#$A0#$AD#$A5'.'#$18' '#$AD
    + #$A5' '#$A5' '#$AD#$A0#$AC#$A5#$E0#$A5#$AD' '#$AD#$A0' CD-ROM.6'#$87#$A0
    + #$E0#$A5#$A6#$A4#$A0#$E9#$A0#$E2#$A0' '#$AE#$A1#$AB#$A0#$E1#$E2' ('#$AD
    + #$A0#$E7#$A0#$AB#$AE#$E2#$AE' '#$AD#$A0' '#$A4#$A8#$E1#$AA#$A0') '#$A5' '#$E2
    + #$A2#$EA#$E0#$A4#$A5' '#$AC#$A0#$AB#$AA#$A0'.'#$17' '#$AD#$A5' '#$AC#$AE
    + #$A6#$A5' '#$A4#$A0' '#$E1,
    #$A5' '#$AF#$E0#$AE#$E7#$A5#$E2#$A5'.'#$15#$8D#$A5' '#$AC#$AE#$A6#$A5' '#$A4
    + #$A0' '#$E1#$A5' '#$AA#$AE#$AF#$A8#$E0#$A0' %'#$84#$A8#$E1#$AA#$EA#$E2' '#$A5
    + ' '#$AF#$EA#$AB#$A5#$AD' '#$A8#$AB#$A8' '#$A7#$A0#$E9#$A8#$E2#$A5#$AD' '#$AE
    + #$E2' '#$A7#$A0#$AF#$A8#$E1':  CONFIG.SYS '#$AD#$A5' '#$AC#$AE#$A6#$A5' '#$A4
    + #$A0' '#$E1#$A5' '#$A7#$A0#$AF#$A8#$E8#$A5'.'#$19#$87#$A0#$E0#$A5#$A6#$A4
    + #$A0#$E9#$A0' '#$AE#$A1#$AB#$A0#$E1#$E2' '#$AD#$A0' '#$A4#$A8#$E1#$AA#$A0
    + #$A4#$88#$A7#$A1#$A5#$E0#$A5#$E2#$A5' '#$A8#$AA#$AE#$AD#$A0#$E2#$A0' '#$A8
    + #$AB#$A8' '#$A7#$A0#$A3#$AB#$A0#$A2#$A8#$A5#$E2#$AE' '#$AD#$A0' '#$A8#$A7
    + #$A1#$AE#$E0', '#$A7#$A0' '#$A4#$A0' '#$A2#$A8#$A4#$A8#$E2#$A5' '#$E1#$E2
    + #$AE#$A9#$AD#$AE#$E1#$E2#$A8#$E2#$A5'; '#$AF#$AE#$AB#$A5#$E2#$A0#$E2#$A0
    + ' '#$E1#$EA#$E1' '#$E1#$E2#$E0#$A5#$AB#$AA#$A8' '#$E1#$A5' '#$AF#$E0#$AE
    + #$AC#$A5#$AD#$EF#$E2' '#$E1#$EA#$E1' '#$E1#$E2#$E0#$A5#$AB#$AA#$A8#$E2#$A5
    + '. '#$85#$A7#$A8#$AA#$EA#$E2' '#$E1,
    #$E2#$A0#$A2#$A0' SET LANGUAGE= '#$A2#$EA#$A2' '#$E4#$A0#$A9#$AB#$A0' CONFIG.SYS.'#$88
    + 'OS/2-0 '#$E1#$A5' '#$A8#$AD#$E1#$E2#$A0#$AB#$A8#$E0#$A0' '#$A2' '#$AF#$EA
    + #$E0#$A2#$A8#$E7#$A5#$AD' '#$A4#$EF#$AB' HPFS (07h). '#$8F#$EA#$E0#$A2#$A8
    + #$E2#$A5' 4 MB '#$AD#$A0' '#$A4#$A8#$E1#$AA#$A0' '#$AE#$E1#$E2#$A0#$A2#$A0
    + #$E2' '#$E1#$A2#$AE#$A1#$AE#$A4#$AD#$A8' '#$A7#$A0' '#$A7#$A0#$E0#$A5#$A6
    + #$A4#$A0#$E9#$A0#$E2#$A0' '#$AE#$A1#$AB#$A0#$E1#$E2' (OS2LDR, OS2KRNL, HPFS.IFS).'#$BD
    + #$8F#$AE' '#$AF#$AE#$A4#$E0#$A0#$A7#$A1#$A8#$E0#$A0#$AD#$A5' '#$A5' HPFS, '#$E4
    + #$A0#$A9#$AB#$AE#$A2#$A0#$E2#$A0' '#$E1#$A8#$E1#$E2#$A5#$AC#$A0' '#$AD#$A0
    + ' OS/2. NTFS '#$E3#$AB#$A5#$E1#$AD#$EF#$A2#$A0' '#$AE#$A1#$AC#$A5#$AD#$A0
    + ' '#$AD#$A0' '#$E4,
    #$A0#$A9#$AB#$AE#$A2#$A5' '#$E1' Windows '#$A8' Linux; OS/2-0 '#$E1#$E2
    + #$A0#$E0#$E2#$A8#$E0#$A0' '#$A8' '#$AE#$E2' '#$A4#$A2#$A5#$E2#$A5'. '#$81
    + #$A5#$A7' '#$E4#$AE#$E0#$AC#$A0#$E2#$A8#$E0#$A0#$AD#$A5': '#$AF#$E0#$A5
    + #$A8#$AD#$E1#$E2#$A0#$AB#$A8#$E0#$A0#$AD#$A5' '#$E1#$EA#$E1' '#$A7#$A0#$AF
    + #$A0#$A7#$A2#$A0#$AD#$A5' '#$AD#$A0' '#$E4#$A0#$A9#$AB#$AE#$A2#$A5#$E2#$A5
    + '..'#$88#$A7#$AF#$AE#$AB#$A7#$A2#$A0#$A9#$E2#$A5' '#$AC#$A8#$E8#$AA#$A0
    + #$E2#$A0' '#$A8#$AB#$A8' '#$AA#$AB#$A0#$A2#$A8#$E8#$A8#$E2#$A5' Tab '#$A8
    + ' Enter.3'#$88#$A7#$E5#$AE#$A4' '#$AE#$E2' '#$A8#$AD#$E1#$E2#$A0#$AB#$A8
    + #$E0#$A0#$AD#$A5#$E2#$AE' '#$A8' '#$E0#$A5#$E1#$E2#$A0#$E0#$E2#$A8#$E0#$A0
    + #$AD#$A5' '#$AD#$A0' '#$AA#$AE#$AC#$AF#$EE#$E2#$EA#$E0#$A0'?>'#$84#$A0' '#$E1
    + #$A5' '#$E4#$AE#$E0#$AC#$A0#$E2#$A8#$E0#$A0' '#$AB#$A8' '#$A4#$EF#$AB#$EA
    + #$E2'? '#$82#$E1#$A8#$E7#$AA#$A8#$E2#$A5' '#$AC#$E3' '#$A4#$A0#$AD,
    #$AD#$A8' '#$E9#$A5' '#$A1#$EA#$A4#$A0#$E2' '#$A7#$A0#$A3#$E3#$A1#$A5#$AD
    + #$A8'.'#$1F#$94#$AE#$E0#$AC#$A0#$E2#$A8#$E0#$A0#$AD#$A5', '#$AC#$AE#$AB
    + #$EF', '#$A8#$A7#$E7#$A0#$AA#$A0#$A9#$E2#$A5'...'#$04'Pa'#$A1's'#$06'Teclat'#$06
    + 'Idioma'#$06'Ratol'#$A1#$1B'Suport de dispositius s'#$8A'rie'#$12'Pantalla principal'#$13
    + 'Pantalla secund'#$85'ria'#$19'Gesti'#$A2' avan'#$87'ada d'#39'energia'#$0D
    + 'Suport PCMCIA'#$10'Suport de CD-ROM'#$0A'Impressora'#$11'Suport multim'#$8A
    + 'dia'#$18'Suport d'#39'adaptadors S',
    'CSI'#$1C'Sense controlador instal'#$FA'lat'#$0B'Ratol'#$A1' PS/2'#$0C'Sense ratol'#$A1
    + #$06'colors'#$03'Cap'#$11'Suport instal'#$FA'lat'#$06'Altres'#$19'Cap impressora connectada'#$13
    + 'Detecci'#$A2' autom'#$85'tica'#$15'Instal'#$FA'laci'#$A2' d'#39'OS/2-0'#$06
    + 'Enrere'#$05'Ajuda'#$06'Estesa'#$0C'Espai lliure'#$0A'arrencable'#$09'Cancel'#$FA
    + 'la'#$0A'Benvinguda'#$18'Configuraci'#$A2' del sistema'#$17'Pa',
    'rticions del disc dur'#$0A'Formataci'#$A2#$16'Selecci'#$A2' de components'#$18
    + 'Transfer'#$8A'ncia de fitxers'#$14'Instal'#$FA'laci'#$A2' acabada'#$12
    + 'Instal'#$FA'laci'#$A2' f'#$85'cil'#$15'Instal'#$FA'laci'#$A2' avan'#$87
    + 'ada'#$04'Surt'#$04'Crea'#$09'Suprimeix'#$1D'Instal'#$FA'la en aquesta partici'#$A2
    + #$0C'Disc seg'#$81'ent5HPFS - sistema de fitxers d'#39'alt rendiment (recom',
    'anat)/NTFS - compartit amb Windows i Linux (NTFS.IFS)7FAT32 - llegible arreu: DOS, Windows, Linux (FAT32.IFS)?No formatis: conserva els fitxers existents (HPFS, NTFS, FAT32)'#$07
    + 'Formata&Sistema de base i Presentation Manager(Escriptori (Workplace Shell) i La',
    'unchPad#Utilitats (ATTRIB, XCOPY, EDLIN...)2Programes de prova de les biblioteques (TEST*.EXE)'#$1E
    + 'Disc virtual en mem'#$95'ria (4 MB)<Jocs i lleure (Klondike, Escacs, Astromancie, Onirologie...)DMultim'#$8A
    + 'dia ('#$B7'udio digital, Reproductor MP3, Notator, targetes de so',
    ')DXarxa TCP/IP (PRO/1000, PCnet ; Outlink, unitats de xarxa SMB, PING)'#$09
    + 'Instal'#$FA'la'#$08'Reinicia'#$12'Benvingut a OS/2-0|Aquest programa instal'#$FA
    + 'la OS/2-0 en un disc dur de l'#39'ordinador. Despr'#$82's, OS/2-0 arrencar'#$85
    + ' des del disc dur, sense el CD-ROM.'#$D2'Instal'#$FA'laci'#$A2' f'#$85
    + 'cil: ',
    'OS/2-0 fa servir el primer disc dur (partici'#$A2' HPFS existent o tot l'#39
    + 'espai lliure) i les opcions per defecte. Instal'#$FA'laci'#$A2' avan'#$87
    + 'ada: v'#$A2's feu les particions i trieu el format i els components.(No s'#39
    + 'ha trobat cap disc dur IDE ni SATA.'#$8A'Si les opcions de maqu',
    'inari i de pa'#$A1's seg'#$81'ents s'#$A2'n correctes, seleccioneu D'#39
    + 'acord. Per canviar una opci'#$A2', seleccioneu la icona del costat.'#$15
    + 'Configuraci'#$A2' regional'#$07'Sistema!Perif'#$8A'rics instal'#$FA'lats actualment'#$98
    + 'Seleccioneu la partici'#$A2' on s'#39'instal'#$FA'lar'#$85' OS/2-0. Per crear una partici'#$A2
    + ' H',
    'PFS, seleccioneu un espai lliure, escriviu-ne la mida en MB i seleccioneu Crea.'#$19
    + 'Cap disc dur IDE ni SATA.'#$05'Disc  Partici'#$A2' / tipus / unitat / mida'#$0A
    + 'Mida (MB):'#$17'Partici'#$A2' seleccionada: '#$05'disc '#$13'Sistema de fitxers:'#$13
    + 'Etiqueta del volum:>Atenci'#$A2': la formataci'#$A2' esbor',
    'ra totes les dades de la partici'#$A2'.CSeleccioneu els components d'#39
    + 'OS/2-0 que s'#39'instal'#$FA'laran a la unitat '#$11'Espai necessari: '#$12
    + 'Espai disponible: ,S'#39'estan transferint els fitxers al disc dur.'#$0A
    + 'Espereu...'#$0E'Fitxer actual:'#$1A'La instal'#$FA'laci'#$A2' ha fallat.#La instal'#$FA
    + 'laci'#$A2' ',
    'd'#39'OS/2-0 ha acabat.'#$12' fitxers copiats (@Ara el disc dur arrenca OS/2-0: la partici'#$A2
    + ' % ser'#$85' la unitat C:.'#$8F'Traieu el CD-ROM de la unitat i seleccioneu Reinicia. L'#39
    + 'idioma (%) i els altres par'#$85'metres es poden canviar despr'#$82's a Configuraci'#$A2
    + ' del sistema. La tau',
    'la de particions '#$82's plena.%Una partici'#$A2' necessita almenys 16 MB.'#$1B
    + 'Error d'#39'escriptura al disc.#Primer seleccioneu un espai lliure.'#$15
    + 'Suprimir la partici'#$A2' '#$1D'Se'#39'n perdran totes les dades.xL'#39
    + 'inici del disc ha de quedar lliure (2 MB) per a l'#39#$85'rea d'#39'arrencada d'#39
    + 'OS',
    '/2-0: suprimiu i torneu a crear les particions.FSeleccioneu una partici'#$A2
    + ' HPFS (07h) o creeu-ne una en un espai lliure.'#$1F'La formataci'#$A2' ha fallat (error NNo hi ha espai lliure al primer disc dur: feu servir la Instal'#$FA
    + 'laci'#$A2' avan'#$87'ada.'#$11' no '#$82's al CD-ROM.4L'#39#$85'rea',
    ' d'#39'arrencada (inici del disc) '#$82's massa petita.'#$12' no es pot llegir.'#$11
    + 'No es pot copiar '#39'El disc '#$82's ple o no s'#39'hi pot escriure: '#$1E
    + 'No es pot escriure CONFIG.SYS.'#$19#$B7'rea d'#39'arrencada del disc'#$9E
    + 'Seleccioneu la icona o el t'#$A1'tol d'#39'una opci'#$A2' per veure'#39
    + 'n els valors; els c',
    'amps amb fletxes canvien amb les fletxes. L'#39'idioma esdev'#$82' SET LANGUAGE= a CONFIG.SYS.'#$96
    + 'OS/2-0 s'#39'instal'#$FA'la en una partici'#$A2' prim'#$85'ria HPFS (07h). Els primers 4 MB del disc queden lliures per a l'#39
    + #$85'rea d'#39'arrencada (OS2LDR, OS2KRNL, HPFS.IFS).'#$BE'HPFS, el sistema ',
    'de fitxers d'#39'OS/2, '#$82's el predeterminat. NTFS facilita compartir fitxers amb Windows i Linux; OS/2-0 arrenca des de tots dos. No formatis: reinstal'#$FA
    + 'la i conserva els fitxers.%Feu servir el ratol'#$A1', o Tab i Retorn.8Voleu sortir de la instal'#$FA
    + 'laci'#$A2' i reinicia',
    'r l'#39'ordinador?9Voleu formatar la partici'#$A2'? Se'#39'n perdran totes les dades.'#$1C
    + 'S'#39'est'#$85' formatant, espereu...'#$06'Dr'#$A7'ava'#$0A'Tipkovnica'#$05
    + 'Jezik'#$03'Mi'#$E7#$1B'Podr'#$E7'ka za serijske ure'#$D0'aje'#$0D'Glavni zaslon'#$0E
    + 'Dodatni zaslon'#$1F'Napredno upravljanje napajanjem'#$11'Podr'#$E7'ka za PCMCIA'#$11
    + 'Podr'#$E7'ka za CD-ROM',
    #$05'Pisa'#$9F' Podr'#$E7'ka za multimedijske ure'#$D0'aje'#$1C'Podr'#$E7
    + 'ka za SCSI prilagodnike'#$18'Podr'#$E7'ka nije instalirana'#$17'PS/2 pokaziva'#$9F
    + 'ki ure'#$D0'aj'#$08'Bez mi'#$E7'a'#$04'boja'#$05'Ni'#$E7'ta'#$13'Podr'#$E7
    + 'ka instalirana'#$06'Ostalo'#$18'Nema priklju'#$9F'enih pisa'#$9F'a'#$15
    + 'Automatsko otkrivanje'#$1A'Instalacija sustava OS/2-0'#$06'Natrag'#$05
    + 'Pomo'#$86#$09'Pr',
    'o'#$E7'irena'#$10'Slobodan prostor'#$0B'pokretljiva'#$08'Odustani'#$0B
    + 'Dobro do'#$E7'li'#$15'Konfiguracija sustava'#$1C'Particioniranje tvrdog diska'#$0C
    + 'Formatiranje'#$11'Odabir komponenti'#$11'Prijenos datoteka'#$14'Instalacija dovr'#$E7
    + 'ena'#$17'Jednostavna instalacija'#$14'Napredna instalacija'#$05'Izlaz'#$06
    + 'Stvori'#$07'Izbri'#$E7'i'#$1B'Instalira',
    'j na ovu particiju'#$0D'Sljede'#$86'i disk9HPFS - datote'#$9F'ni sustav visokih performansi (preporu'#$9F
    + 'eno)0NTFS - dijeljen s Windowsom i Linuxom (NTFS.IFS)8FAT32 - '#$9F'itljiv svugdje: DOS, Windows, Linux (FAT32.IFS)<Ne formatiraj: zadr'#$A7
    + 'i postoje'#$86'e datoteke (HPFS, NTFS, FAT',
    '32)'#$0A'Formatiraj%Osnovni sustav i Presentation Manager,Radna povr'#$E7
    + 'ina (Workplace Shell) i LaunchPad*Uslu'#$A7'ni programi (ATTRIB, XCOPY, EDLIN...).Programi za ispitivanje biblioteka (TEST*.EXE) Virtualni disk u memoriji (4 MB);Igre i razonoda (Klondike, '#$E6
    + 'ah, A',
    'stromancie, Onirologie...)AMultimedija (Digitalni zvuk, MP3 svira'#$9F
    + ', Notator, zvu'#$9F'ne kartice)ATCP/IP mre'#$A7'a (PRO/1000, PCnet ; Outlink, SMB mre'#$A7
    + 'ni pogoni, PING)'#$0A'Instaliraj'#$0F'Ponovno pokreni'#$14'Dobro do'#$E7
    + 'li u OS/2-0vOvaj program instalira OS/2-0 na tvrdi disk va'#$E7,
    'eg ra'#$9F'unala. OS/2-0 '#$86'e se zatim pokretati s tvrdog diska, bez CD-ROM-a.'#$CE
    + 'Jednostavna instalacija: OS/2-0 koristi prvi tvrdi disk (postoje'#$86'u HPFS particiju ili sav slobodan prostor) i zadane odabire. Napredna instalacija: vi particionirate disk i birate fo',
    'rmatiranje i komponente.%Nije prona'#$D0'en IDE ni SATA tvrdi disk.wAko su sljede'#$86
    + 'i odabiri hardvera i dr'#$A7'ave ispravni, odaberite U redu. Za promjenu odabira odaberite ikonu pokraj njega.'#$13
    + 'Regionalne postavke'#$06'Sustav'#$1E'Trenuta'#$9F'no instalirani ure'#$D0
    + 'aji'#$97'Odaberite par',
    'ticiju na koju '#$86'e se instalirati OS/2-0. Za stvaranje HPFS particije odaberite slobodan prostor, upi'#$E7
    + 'ite veli'#$9F'inu u MB i odaberite Stvori.'#$1E'Nema IDE ni SATA tvrdog diska.'#$05
    + 'Disk $Particija / vrsta / pogon / veli'#$9F'ina'#$0E'Veli'#$9F'ina (MB):'#$14
    + 'Odabrana particija: '#$05'disk ',
    #$11'Datote'#$9F'ni sustav:'#$10'Oznaka volumena:8Upozorenje: formatiranje bri'#$E7
    + 'e sve podatke na particiji.4Odaberite komponente OS/2-0 za instalaciju na pogon '#$12
    + 'Potreban prostor: '#$12'Dostupan prostor:  Prijenos datoteka na tvrdi disk.'#$0D
    + 'Pri'#$9F'ekajte...'#$14'Trenuta'#$9F'na datoteka:'#$19'In',
    'stalacija nije uspjela.'#39'Instalacija sustava OS/2-0 je dovr'#$E7'ena.'#$14
    + ' datoteka kopirano (<Tvrdi disk sada pokre'#$86'e OS/2-0: particija % bit '#$86
    + 'e pogon C:.'#$84'Izvadite CD-ROM iz pogona i odaberite Ponovno pokreni. Jezik (%) i ostale postavke mogu se kasnije promijeni',
    'ti u Postavkama sustava.'#$1A'Tablica particija je puna.'#$1F'Particiji treba najmanje 16 MB.'#$1D
    + 'Pogre'#$E7'ka pri pisanju na disk.$Najprije odaberite slobodan prostor.'#$14
    + 'Izbrisati particiju %Svi njezini podaci bit '#$86'e izgubljeni.vPo'#$9F
    + 'etak diska mora biti slobodan (2 MB) za p',
    'odru'#$9F'je pokretanja sustava OS/2-0: izbri'#$E7'ite i ponovno stvorite particije.DOdaberite HPFS particiju (07h) ili je stvorite u slobodnom prostoru.$Formatiranje nije uspjelo (pogre'#$E7
    + 'ka NNa prvom tvrdom disku nema slobodnog prostora: koristite naprednu instala',
    'ciju.'#$1C' nije prona'#$D0'eno na CD-ROM-u./Podru'#$9F'je pokretanja (po'#$9F
    + 'etak diska) je premalo.'#$17' nije mogu'#$86'e pro'#$9F'itati.'#$15'Nije mogu'#$86
    + 'e kopirati ,Disk je pun ili se na njega ne mo'#$A7'e pisati:  Nije mogu'#$86
    + 'e zapisati CONFIG.SYS.'#$19'Podru'#$9F'je pokretanja diska'#$A0'Odaberite ikonu ili n',
    'aslov odabira da biste vidjeli vrijednosti; polja sa strelicama mijenjaju se strelicama. Jezik postaje SET LANGUAGE= u datoteci CONFIG.SYS.'#$89
    + 'OS/2-0 se instalira na primarnu HPFS particiju (07h). Prva 4 MB diska ostaju slobodna za podru'#$9F
    + 'je pokretanja (OS2L',
    'DR, OS2KRNL, HPFS.IFS).'#$B5'HPFS, datote'#$9F'ni sustav OS/2, zadani je. NTFS olak'#$E7
    + 'ava dijeljenje datoteka s Windowsom i Linuxom; OS/2-0 se pokre'#$86'e s oba. Ne formatiraj: ponovna instalacija uz zadr'#$A7
    + 'avanje datoteka.'#$1E'Koristite mi'#$E7' ili Tab i Enter.2Iza'#$86'i iz instalac',
    'ije i ponovno pokrenuti ra'#$9F'unalo?<Formatirati particiju? Svi njezini podaci bit '#$86
    + 'e izgubljeni.'#$1B'Formatiranje, pri'#$9F'ekajte...'#$03'Maa'#$0B'N'#$84
    + 'pp'#$84'imist'#$94#$05'Kieli'#$05'Hiiri'#$14'Sarjalaitteiden tuki'#$13
    + 'Ensisijainen n'#$84'ytt'#$94#$13'Toissijainen n'#$84'ytt'#$94#$18'Edistynyt virranhallinta'#$0B
    + 'PCMCIA-tuki'#$16'CD-RO',
    'M-laitteiden tuki'#$08'Tulostin'#$19'Multimedialaitteiden tuki'#$15'SCSI-sovittimien tuki'#$13
    + 'Ei asennettua tukea'#$11'PS/2-osoitinlaite'#$09'Ei hiirt'#$84#$05'v'#$84
    + 'ri'#$84#$09'Ei mit'#$84#$84'n'#$0E'Tuki asennettu'#$03'Muu'#$18'Ei liitettyj'#$84
    + ' tulostimia'#$17'Automaattinen tunnistus'#$10'OS/2-0:n asennus'#$09'Edellinen'#$04
    + 'Ohje'#$0B'Laajennettu'#$0A'Vap',
    'aa tila'#$0E'k'#$84'ynnistett'#$84'v'#$84#$07'Peruuta'#$0A'Tervetuloa'#$17
    + 'J'#$84'rjestelm'#$84'n kokoonpano'#$14'Kiintolevyn osiointi'#$07'Alustus'#$0D
    + 'Osien valinta'#$12'Tiedostojen siirto'#$0E'Asennus valmis'#$0E'Helppo asennus'#$11
    + 'Edistynyt asennus'#$06'Lopeta'#$03'Luo'#$06'Poista'#$13'Asenna t'#$84'h'#$84
    + 'n osioon'#$0D'Seuraava levy-HPFS - tehokas tiedostoj'#$84'r',
    'jestelm'#$84' (suositus)6NTFS - yhteinen Windowsin ja Linuxin kanssa (NTFS.IFS)?FAT32 - luettavissa kaikkialla: DOS, Windows, Linux (FAT32.IFS)A'#$8E
    + 'l'#$84' alusta: s'#$84'ilyt'#$84' olemassa olevat tiedostot (HPFS, NTFS, FAT32)'#$06
    + 'Alusta(Perusj'#$84'rjestelm'#$84' ja Presentation Manager'#39'T',
    'y'#$94'p'#$94'yt'#$84' (Workplace Shell) ja LaunchPad%Apuohjelmat (ATTRIB, XCOPY, EDLIN...)%Kirjastojen testiohjelmat (TEST*.EXE)'#$1E
    + 'Virtuaalilevy muistissa (4 Mt)BPelit ja vapaa-aika (Klondike, Shakki, Astromancie, Onirologie...)?Multimedia (Digitaalinen '#$84
    + #$84'ni, MP3-soitin',
    ', Notator, '#$84#$84'nikortit)ATCP/IP-verkko (PRO/1000, PCnet ; Outlink, SMB-verkkoasemat, PING)'#$06
    + 'Asenna'#$13'K'#$84'ynnist'#$84' uudelleen'#$15'Tervetuloa OS/2-0:aanxT'#$84
    + 'm'#$84' ohjelma asentaa OS/2-0:n tietokoneen kiintolevylle. Sen j'#$84
    + 'lkeen OS/2-0 k'#$84'ynnistyy kiintolevylt'#$84' ilman CD-ROM-le',
    'vy'#$84'.'#$BE'Helppo asennus: OS/2-0 k'#$84'ytt'#$84#$84' ensimm'#$84
    + 'ist'#$84' kiintolevy'#$84' (olemassa oleva HPFS-osio tai koko vapaa tila) ja oletusvalintoja. Edistynyt asennus: osioit levyn ja valitset alustuksen ja osat itse.&IDE- tai SATA-kiintolevy'#$84
    + ' ei l'#$94'ytynyt.'#$83'Jos seuraavat laitt',
    'eisto- ja maavalinnat ovat oikein, valitse OK. Voit muuttaa valintaa valitsemalla sen vieress'#$84
    + ' olevan kuvakkeen.'#$04'Alue'#$0B'J'#$84'rjestelm'#$84#$17'Asennetut oheislaitteet'#$8C
    + 'Valitse osio, johon OS/2-0 asennetaan. Voit luoda HPFS-osion valitsemalla vapaan tilan, kirjoittamal',
    'la koon megatavuina ja valitsemalla Luo.'#$1D'Ei IDE- tai SATA-kiintolevy'#$84
    + '.'#$05'Levy '#$1C'Osio / tyyppi / asema / koko'#$0A'Koko (Mt):'#$0E'Valittu osio: '#$05
    + 'levy '#$14'Tiedostoj'#$84'rjestelm'#$84':'#$0D'Taltion nimi:.Varoitus: alustus poistaa kaikki osion tiedot.-Valitse asemalle asennettavat OS/2',
    '-0:n osat: '#$11'Tarvittava tila: '#$0F'K'#$84'ytett'#$84'viss'#$84': $Tiedostoja siirret'#$84
    + #$84'n kiintolevylle.'#$08'Odota...'#$12'Nykyinen tiedosto:'#$14'Asennus ep'#$84
    + 'onnistui.'#$1B'OS/2-0:n asennus on valmis.'#$15' tiedostoa kopioitu (7Kiintolevy k'#$84
    + 'ynnist'#$84#$84' nyt OS/2-0:n: osio % on asema C:.'#$88'Poista CD-ROM-le',
    'vy asemasta ja valitse K'#$84'ynnist'#$84' uudelleen. Kielen (%) ja muut asetukset voi muuttaa my'#$94
    + 'hemmin J'#$84'rjestelm'#$84'n asetuksissa.'#$14'Osiotaulu on t'#$84'ynn'#$84
    + '.'#$1F'Osio tarvitsee v'#$84'hint'#$84#$84'n 16 Mt.'#$15'Levyn kirjoitusvirhe.'#$19
    + 'Valitse ensin vapaa tila.'#$12'Poistetaanko osio '#$1D'Kaikki sen ti',
    'edot menetet'#$84#$84'n.fLevyn alun on oltava vapaa (2 Mt) OS/2-0:n k'#$84
    + 'ynnistysaluetta varten: poista osiot ja luo ne uudelleen.;Valitse HPFS-osio (07h) tai luo sellainen vapaaseen tilaan.'#$1B
    + 'Alustus ep'#$84'onnistui (virhe NEnsimm'#$84'isell'#$84' kiintolevyll'#$84
    + ' ei ole vapaata til',
    'aa: k'#$84'yt'#$84' edistynytt'#$84' asennusta.'#$19' ei l'#$94'ydy CD-ROM-levylt'#$84
    + '.+K'#$84'ynnistysalue (levyn alku) on liian pieni.'#$0E' ei voi lukea.'#$11
    + 'Ei voi kopioida: -Levy on t'#$84'ynn'#$84' tai siihen ei voi kirjoittaa: '#39
    + 'CONFIG.SYS-tiedostoa ei voi kirjoittaa.'#$14'Levyn k'#$84'ynnistysalue'#$9C
    + 'Valitse val',
    'innan kuvake tai otsikko n'#$84'hd'#$84'ksesi sen arvot; nuolilla varustetut kent'#$84
    + 't vaihtuvat nuolilla. Kielest'#$84' tulee SET LANGUAGE= CONFIG.SYS-tiedostoon.'#$85
    + 'OS/2-0 asennetaan HPFS-ensisijaisosioon (07h). Levyn ensimm'#$84'iset 4 Mt j'#$84
    + #$84'v'#$84't vapaiksi k'#$84'ynnistysalueelle (OS',
    '2LDR, OS2KRNL, HPFS.IFS).'#$C5'HPFS, OS/2:n tiedostoj'#$84'rjestelm'#$84
    + ', on oletus. NTFS helpottaa tiedostojen jakamista Windowsin ja Linuxin kanssa; OS/2-0 k'#$84
    + 'ynnistyy kummasta tahansa. '#$8E'l'#$84' alusta: asenna uudelleen ja s'#$84
    + 'ilyt'#$84' tiedostot.&K'#$84'yt'#$84' hiirt'#$84' tai Sarkainta ja ',
    'Enteri'#$84'.<Lopetetaanko asennus ja k'#$84'ynnistet'#$84#$84'nk'#$94
    + ' tietokone uudelleen?0Alustetaanko osio? Kaikki sen tiedot menetet'#$84
    + #$84'n.'#$14'Alustetaan, odota...'#$04#$D3#$FD#$EB#$D6#$0C#$C6#$E5#$E1#$E4
    + #$EE#$EB#$E9#$E5#$A2#$D8#$E3#$E9#$06#$A6#$E5#$FD#$EC#$EC#$D6#$07#$C6#$E9
    + #$E7#$EE#$9F#$E4#$E3#$1D#$D1#$EA#$E9#$EC#$EE#$9E#$EB#$E3#$E8#$E1' '#$EC
    + #$DE#$E3#$EB#$E3#$D6#$E4#$FD#$E7' '#$EC#$F2#$EC#$E4#$DE#$F2#$FD#$E7#$0B
    + #$B5#$A3#$EB#$E3#$D6' '#$E9#$E2#$A2#$E7#$E1#$12#$A7#$DE#$F2#$EE#$DE#$EB
    + #$DE#$A3#$E9#$F2#$EC#$D6' '#$E9#$E2#$A2#$E7#$E1#$1E#$C6#$EB#$E9#$E1#$D8
    + #$E6#$9D#$E7#$E1' '#$DD#$E3#$D6#$F4#$DE#$9F#$EB#$E3#$EC#$E1,
    ' '#$DE#$E7#$9D#$EB#$D8#$DE#$E3#$D6#$ED#$11#$D1#$EA#$E9#$EC#$EE#$9E#$EB
    + #$E3#$E8#$E1' PCMCIA'#$11#$D1#$EA#$E9#$EC#$EE#$9E#$EB#$E3#$E8#$E1' CD-ROM'#$09
    + #$A8#$E4#$EE#$F2#$EA#$FA#$EE#$9E#$ED#$1D#$D1#$EA#$E9#$EC#$EE#$9E#$EB#$E3
    + #$E8#$E1' '#$EC#$F2#$EC#$E4#$DE#$F2#$FD#$E7' '#$EA#$E9#$E5#$F2#$E6#$9D#$EC
    + #$FA#$E7#$1C#$D1#$EA#$E9#$EC#$EE#$9E#$EB#$E3#$E8#$E1' '#$EA#$EB#$E9#$EC
    + #$D6#$EB#$E6#$E9#$D8#$9D#$FA#$E7' SCSI"'#$AA' '#$F2#$EA#$E9#$EC#$EE#$9E
    + #$EB#$E3#$E8#$E1' '#$DD#$DE#$E7' '#$9D#$F4#$DE#$E3' '#$DE#$D8#$E4#$D6#$EE
    + #$D6#$EC#$EE#$D6#$E2#$DE#$9F#$17#$CF#$F2#$EC#$E4#$DE#$F2#$9E' '#$E4#$D6
    + #$EE#$9B#$DD#$DE#$E3#$E8#$E1#$ED' PS/2'#$0D#$D3#$FA#$EB#$9F#$ED' '#$EA#$E9
    + #$E7#$EE#$9F#$E4#$E3#$07#$9D#$D8#$F4#$EB#$FA#$E6#$E1#$06#$B5#$D6#$E7#$9D
    + #$E7#$D6#$1A#$AA' '#$F2#$EA#$E9#$EC#$EE#$9E#$EB#$E3#$E8#$E1' '#$DE#$D8#$E4
    + #$D6#$EE#$D6#$EC#$EE#$9B#$E2#$E1#$E4#$DE#$04#$86#$E5#$E5#$E9'#'#$A7#$DE
    + #$E7' '#$F2#$EA#$9B#$EB#$F4#$E9#$F2#$E7' '#$EC#$F2#$E7#$DD#$DE,
    #$DD#$DE#$E6#$9D#$E7#$E9#$E3' '#$DE#$E4#$EE#$F2#$EA#$FA#$EE#$9D#$ED#$14
    + #$A4#$F2#$EE#$A2#$E6#$D6#$EE#$E9#$ED' '#$DE#$E7#$EE#$E9#$EA#$E3#$EC#$E6
    + #$A2#$ED#$16#$A8#$D8#$E4#$D6#$EE#$9B#$EC#$EE#$D6#$EC#$E1' '#$EE#$E9#$F2
    + ' OS/2-0'#$04#$C6#$9F#$EC#$FA#$07#$A5#$E9#$9E#$E2#$DE#$E3#$D6#$0A#$A8#$E4
    + #$EE#$DE#$EE#$D6#$E6#$9D#$E7#$E9#$0F#$A8#$E5#$DE#$A3#$E2#$DE#$EB#$E9#$ED
    + ' '#$F4#$FD#$EB#$E9#$ED#$0A#$DE#$E4#$E4#$E3#$E7#$9E#$EC#$E3#$E6#$E9#$05
    + #$86#$E4#$F2#$EB#$E9#$0C#$B5#$D6#$E5#$FD#$ED' '#$9E#$EB#$E2#$D6#$EE#$DE
    + #$15#$A7#$E3#$D6#$E6#$A2#$EB#$F3#$FA#$EC#$E1' '#$EC#$F2#$EC#$EE#$9E#$E6
    + #$D6#$EE#$E9#$ED#$1A#$A7#$E3#$D6#$E6#$DE#$EB#$E3#$EC#$E6#$A2#$ED' '#$EC
    + #$E4#$E5#$E1#$EB#$E9#$A3' '#$DD#$9F#$EC#$E4#$E9#$F2#$0B#$B7#$E9#$EB#$F3
    + #$E9#$EA#$E9#$9F#$E1#$EC#$E1#$11#$A8#$EA#$E3#$E5#$E9#$D8#$9E' '#$EC#$EE
    + #$E9#$E3#$F4#$DE#$9F#$FA#$E7#$10#$B7#$DE#$EE#$D6#$F3#$E9#$EB#$9B' '#$D6
    + #$EB#$F4#$DE#$9F#$FA#$E7#$1A#$AA' '#$DE#$D8#$E4#$D6#$EE#$9B#$EC#$EE#$D6
    + #$EC#$E1' '#$E9#$E5#$E9#$E4#$E5#$E1#$EB#$FD#$E2#$E1#$E4#$DE,
    #$12#$A8#$A3#$E4#$E9#$E5#$E1' '#$DE#$D8#$E4#$D6#$EE#$9B#$EC#$EE#$D6#$EC
    + #$E1#$15#$C6#$EB#$E9#$E1#$D8#$E6#$9D#$E7#$E1' '#$DE#$D8#$E4#$D6#$EE#$9B
    + #$EC#$EE#$D6#$EC#$E1#$06#$8D#$E8#$E9#$DD#$E9#$ED#$0A#$A7#$E1#$E6#$E3#$E9
    + #$F2#$EB#$D8#$9F#$D6#$08#$A7#$E3#$D6#$D8#$EB#$D6#$F3#$9E'!'#$A8#$D8#$E4
    + #$D6#$EE#$9B#$EC#$EE#$D6#$EC#$E1' '#$EC#$DE' '#$D6#$F2#$EE#$A2' '#$EE#$E9
    + ' '#$DD#$E3#$D6#$E6#$9D#$EB#$E3#$EC#$E6#$D6#$0F#$A8#$EA#$A2#$E6#$DE#$E7
    + #$E9#$ED' '#$DD#$9F#$EC#$E4#$E9#$ED'4HPFS - '#$EC#$A3#$EC#$EE#$E1#$E6#$D6
    + ' '#$D6#$EB#$F4#$DE#$9F#$FA#$E7' '#$F2#$F6#$E1#$E5#$FD#$E7' '#$DE#$EA#$E3
    + #$DD#$A2#$EC#$DE#$FA#$E7' ('#$EC#$F2#$E7#$E3#$EC#$EE#$9B#$EE#$D6#$E3'),NTFS - '#$E4
    + #$E9#$E3#$E7#$A2' '#$E6#$DE' Windows '#$E4#$D6#$E3' Linux (NTFS.IFS):FAT32 - '#$D6
    + #$E7#$D6#$D8#$E7#$FD#$EC#$E3#$E6#$E9' '#$EA#$D6#$E7#$EE#$E9#$A3': DOS, Windo',
    'ws, Linux (FAT32.IFS)8'#$D3#$FA#$EB#$9F#$ED' '#$E6#$E9#$EB#$F3#$E9#$EA
    + #$E9#$9F#$E1#$EC#$E1': '#$DD#$E3#$D6#$EE#$9E#$EB#$E1#$EC#$E1' '#$D6#$EB
    + #$F4#$DE#$9F#$FA#$E7' (HPFS, NTFS, FAT32)'#$0B#$B7#$E9#$EB#$F3#$E9#$EA#$E9
    + #$9F#$E1#$EC#$E1#39#$A5#$D6#$EC#$E3#$E4#$A2' '#$EC#$A3#$EC#$EE#$E1#$E6#$D6
    + ' '#$E4#$D6#$E3' Presentation Manager2'#$A8#$EA#$E3#$F3#$9B#$E7#$DE#$E3
    + #$D6' '#$DE#$EB#$D8#$D6#$EC#$9F#$D6#$ED' (Workplace Shell) '#$E4#$D6#$E3
    + ' LaunchPad/'#$A5#$E9#$E1#$E2#$E1#$EE#$E3#$E4#$9B' '#$EA#$EB#$E9#$D8#$EB
    + #$9B#$E6#$E6#$D6#$EE#$D6' (ATTRIB, XCOPY, EDLIN...)+'#$C6#$EB#$E9#$D8#$EB
    + #$9B#$E6#$E6#$D6#$EE#$D6' '#$DD#$E9#$E4#$E3#$E6#$9E#$ED' '#$D7#$E3#$D7#$E5,
    #$E3#$E9#$E2#$E1#$E4#$FD#$E7' (TEST*.EXE)!'#$A8#$E3#$E4#$E9#$E7#$E3#$E4
    + #$A2#$ED' '#$DD#$9F#$EC#$E4#$E9#$ED' '#$EC#$EE#$E1' '#$E6#$E7#$9E#$E6#$E1
    + ' (4 MB)E'#$C6#$D6#$E3#$F4#$E7#$9F#$DD#$E3#$D6' '#$E4#$D6#$E3' '#$F6#$F2
    + #$F4#$D6#$D8#$FA#$D8#$9F#$D6' (Klondike, '#$CF#$E4#$9B#$E4#$E3', Astromancie, Onirologie...):'#$C6
    + #$E9#$E5#$F2#$E6#$9D#$EC#$D6' ('#$D4#$E1#$F3#$E3#$D6#$E4#$A2#$ED' '#$9E
    + #$F4#$E9#$ED', MP3 player, Notator, '#$E4#$9B#$EB#$EE#$DE#$ED' '#$9E#$F4
    + #$E9#$F2')E'#$A7#$9F#$E4#$EE#$F2#$E9' TCP/IP (PRO/1000, PCnet ; Outlink, '#$DD
    + #$E3#$E4#$EE#$F2#$D6#$E4#$E9#$9F' '#$DD#$9F#$EC#$E4#$E9#$E3' SMB, PING)'#$0B
    + #$A8,
    #$D8#$E4#$D6#$EE#$9B#$EC#$EE#$D6#$EC#$E1#$0C#$A8#$EA#$D6#$E7#$DE#$E4#$E4
    + #$9F#$E7#$E1#$EC#$E1#$17#$B5#$D6#$E5#$FD#$ED' '#$9E#$EB#$E2#$D6#$EE#$DE
    + ' '#$EC#$EE#$E9' OS/2-0'#$8C#$A4#$F2#$EE#$A2' '#$EE#$E9' '#$EA#$EB#$A2#$D8
    + #$EB#$D6#$E6#$E6#$D6' '#$DE#$D8#$E4#$D6#$E2#$E3#$EC#$EE#$9B' '#$EE#$E9' OS/2-0 '#$EC
    + #$EE#$E9#$E7' '#$EC#$E4#$E5#$E1#$EB#$A2' '#$DD#$9F#$EC#$E4#$E9' '#$EE#$E9
    + #$F2' '#$F2#$EA#$E9#$E5#$E9#$D8#$E3#$EC#$EE#$9E'. '#$CF#$EE#$E1' '#$EC#$F2
    + #$E7#$9D#$F4#$DE#$E3#$D6' '#$EE#$E9' OS/2-0 '#$E2#$D6' '#$E8#$DE#$E4#$E3
    + #$E7#$9B' '#$D6#$EA#$A2' '#$EE#$E9#$E7' '#$EC#$E4#$E5#$E1#$EB#$A2' '#$DD
    + #$9F#$EC#$E4#$E9', '#$F4#$FA#$EB#$9F#$ED' CD-ROM.'#$D1#$A8#$A3#$E4#$E9#$E5
    + #$E1' '#$DE#$D8#$E4#$D6#$EE#$9B#$EC#$EE#$D6#$EC#$E1': '#$EE#$E9' OS/2-0 '#$F4
    + #$EB#$E1#$EC#$E3#$E6#$E9#$EA#$E9#$E3#$DE#$9F' '#$EE#$E9#$E7' '#$EA#$EB#$FD
    + #$EE#$E9' '#$EC#$E4#$E5#$E1#$EB#$A2' '#$DD#$9F#$EC#$E4#$E9,
    ' ('#$F2#$EA#$9B#$EB#$F4#$E9#$E7' '#$DD#$E3#$D6#$E6#$9D#$EB#$E3#$EC#$E6
    + #$D6' HPFS '#$9E' '#$A2#$E5#$E9' '#$EE#$E9#$E7' '#$DE#$E5#$DE#$A3#$E2#$DE
    + #$EB#$E9' '#$F4#$FD#$EB#$E9') '#$E4#$D6#$E3' '#$EE#$E3#$ED' '#$EA#$EB#$E9
    + #$DE#$EA#$E3#$E5#$E9#$D8#$9D#$ED'. '#$C6#$EB#$E9#$E1#$D8#$E6#$9D#$E7#$E1
    + ': '#$DD#$E3#$D6#$E6#$DE#$EB#$9F#$E0#$DE#$EE#$DE' '#$EE#$E9#$E7' '#$DD#$9F
    + #$EC#$E4#$E9' '#$E4#$D6#$E3' '#$DE#$EA#$E3#$E5#$9D#$D8#$DE#$EE#$DE' '#$E6
    + #$E9#$EB#$F3#$E9#$EA#$E9#$9F#$E1#$EC#$E1' '#$E4#$D6#$E3' '#$EC#$EE#$E9#$E3
    + #$F4#$DE#$9F#$D6'.&'#$A7#$DE#$E7' '#$D7#$EB#$9D#$E2#$E1#$E4#$DE' '#$EC#$E4
    + #$E5#$E1#$EB#$A2#$ED' '#$DD#$9F#$EC#$E4#$E9#$ED' IDE '#$9E' SATA.'#$81#$A4
    + #$E7' '#$E9#$E3' '#$EA#$D6#$EB#$D6#$E4#$9B#$EE#$FA' '#$DE#$EA#$E3#$E5#$E9
    + #$D8#$9D#$ED' '#$F2#$E5#$E3#$E4#$E9#$A3' '#$E4#$D6#$E3' '#$F4#$FD#$EB#$D6
    + #$ED' '#$DE#$9F#$E7#$D6#$E3' '#$EC#$FA#$EC#$EE#$9D#$ED', '#$DE#$EA#$E3#$E5
    + #$9D#$E8#$EE#$DE' OK. '#$A6#$E3,
    #$D6' '#$E7#$D6' '#$D6#$E5#$E5#$9B#$E8#$DE#$EE#$DE' '#$E6#$E3#$D6' '#$DE
    + #$EA#$E3#$E5#$E9#$D8#$9E', '#$DE#$EA#$E3#$E5#$9D#$E8#$EE#$DE' '#$EE#$E9
    + ' '#$DE#$E3#$E4#$E9#$E7#$9F#$DD#$E3#$E9' '#$DD#$9F#$EA#$E5#$D6' '#$EE#$E1
    + #$ED'.'#$11#$D0#$E9#$EA#$E3#$E4#$9D#$ED' '#$EB#$F2#$E2#$E6#$9F#$EC#$DE#$E3
    + #$ED#$07#$CF#$A3#$EC#$EE#$E1#$E6#$D6#$17#$A8#$D8#$E4#$D6#$EE#$DE#$EC#$EE
    + #$E1#$E6#$9D#$E7#$DE#$ED' '#$EC#$F2#$EC#$E4#$DE#$F2#$9D#$ED#$98#$A8#$EA
    + #$E3#$E5#$9D#$E8#$EE#$DE' '#$EE#$E9' '#$DD#$E3#$D6#$E6#$9D#$EB#$E3#$EC#$E6
    + #$D6' '#$A2#$EA#$E9#$F2' '#$E2#$D6' '#$DE#$D8#$E4#$D6#$EE#$D6#$EC#$EE#$D6
    + #$E2#$DE#$9F' '#$EE#$E9' OS/2-0. '#$A6#$E3#$D6' '#$E7#$9D#$E9' '#$DD#$E3
    + #$D6#$E6#$9D#$EB#$E3#$EC#$E6#$D6' HPFS, '#$DE#$EA#$E3#$E5#$9D#$E8#$EE#$DE
    + ' '#$DE#$E5#$DE#$A3#$E2#$DE#$EB#$E9' '#$F4#$FD#$EB#$E9', '#$D8#$EB#$9B#$F6
    + #$EE#$DE' '#$EE#$E9' '#$E6#$9D#$D8#$DE#$E2#$E9#$ED' '#$EC#$DE' MB '#$E4
    + #$D6#$E3' '#$DE#$EA#$E3#$E5#$9D#$E8#$EE#$DE' '#$A7#$E1#$E6,
    #$E3#$E9#$F2#$EB#$D8#$9F#$D6'.&'#$A7#$DE#$E7' '#$F2#$EA#$9B#$EB#$F4#$DE
    + #$E3' '#$EC#$E4#$E5#$E1#$EB#$A2#$ED' '#$DD#$9F#$EC#$E4#$E9#$ED' IDE '#$9E
    + ' SATA.'#$07#$A7#$9F#$EC#$E4#$E9#$ED' %'#$A7#$E3#$D6#$E6#$9D#$EB#$E3#$EC
    + #$E6#$D6' / '#$EE#$A3#$EA#$E9#$ED' / '#$E6#$E9#$E7#$9B#$DD#$D6' / '#$E6
    + #$9D#$D8#$DE#$E2#$E9#$ED#$0D#$B7#$9D#$D8#$DE#$E2#$E9#$ED' (MB):'#$17#$A8
    + #$EA#$E3#$E5#$DE#$D8#$E6#$9D#$E7#$E9' '#$DD#$E3#$D6#$E6#$9D#$EB#$E3#$EC
    + #$E6#$D6': '#$07#$DD#$9F#$EC#$E4#$E9#$ED' '#$10#$CF#$A3#$EC#$EE#$E1#$E6
    + #$D6' '#$D6#$EB#$F4#$DE#$9F#$FA#$E7':'#$0E#$A8#$EE#$E3#$E4#$9D#$EE#$D6' '#$EE
    + #$A2#$E6#$E9#$F2':@'#$C6#$EB#$E9#$EC#$E9#$F4#$9E': '#$E1' '#$E6#$E9#$EB
    + #$F3#$E9#$EA#$E9#$9F#$E1#$EC#$E1' '#$EC#$D7#$9E#$E7#$DE#$E3' '#$A2#$E5#$D6
    + ' '#$EE#$D6' '#$DD#$DE#$DD#$E9#$E6#$9D#$E7#$D6' '#$EE#$E9#$F2' '#$DD#$E3
    + #$D6#$E6#$DE#$EB#$9F#$EC#$E6#$D6#$EE#$E9#$ED'.;'#$A8#$EA#$E3#$E5#$9D#$E8
    + #$EE#$DE' '#$EE#$D6' '#$EC#$EE#$E9#$E3#$F4,
    #$DE#$9F#$D6' '#$EE#$E9#$F2' OS/2-0 '#$D8#$E3#$D6' '#$DE#$D8#$E4#$D6#$EE
    + #$9B#$EC#$EE#$D6#$EC#$E1' '#$EC#$EE#$E1' '#$E6#$E9#$E7#$9B#$DD#$D6' '#$14
    + #$A4#$EA#$D6#$E3#$EE#$E9#$A3#$E6#$DE#$E7#$E9#$ED' '#$F4#$FD#$EB#$E9#$ED
    + ': '#$12#$A7#$E3#$D6#$E2#$9D#$EC#$E3#$E6#$E9#$ED' '#$F4#$FD#$EB#$E9#$ED
    + ': #'#$B7#$DE#$EE#$D6#$F3#$E9#$EB#$9B' '#$D6#$EB#$F4#$DE#$9F#$FA#$E7' '#$EC
    + #$EE#$E9#$E7' '#$EC#$E4#$E5#$E1#$EB#$A2' '#$DD#$9F#$EC#$E4#$E9'.'#$0D#$C6
    + #$DE#$EB#$E3#$E6#$9D#$E7#$DE#$EE#$DE'...'#$0E#$D0#$EB#$9D#$F4#$E9#$E7' '#$D6
    + #$EB#$F4#$DE#$9F#$E9':'#$16#$AA' '#$DE#$D8#$E4#$D6#$EE#$9B#$EC#$EE#$D6#$EC
    + #$E1' '#$D6#$EA#$9D#$EE#$F2#$F4#$DE'.&'#$AA' '#$DE#$D8#$E4#$D6#$EE#$9B#$EC
    + #$EE#$D6#$EC#$E1' '#$EE#$E9#$F2' OS/2-0 '#$E9#$E5#$E9#$E4#$E5#$E1#$EB#$FD
    + #$E2#$E1#$E4#$DE'.'#$16' '#$D6#$EB#$F4#$DE#$9F#$D6' '#$D6#$E7#$EE#$E3#$D8
    + #$EB#$9B#$F3#$E1#$E4#$D6#$E7' (M'#$BE' '#$EC#$E4#$E5#$E1#$EB#$A2#$ED' '#$DD
    + #$9F#$EC#$E4#$E9#$ED' '#$E8#$DE#$E4#$E3,
    #$E7#$9B' '#$EE#$FD#$EB#$D6' '#$EE#$E9' OS/2-0: '#$EE#$E9' '#$DD#$E3#$D6
    + #$E6#$9D#$EB#$E3#$EC#$E6#$D6' % '#$E2#$D6' '#$DE#$9F#$E7#$D6#$E3' '#$E1
    + ' '#$E6#$E9#$E7#$9B#$DD#$D6' C:.|'#$A4#$F3#$D6#$E3#$EB#$9D#$EC#$EE#$DE' '#$EE
    + #$E9' CD-ROM '#$E4#$D6#$E3' '#$DE#$EA#$E3#$E5#$9D#$E8#$EE#$DE' '#$A8#$EA
    + #$D6#$E7#$DE#$E4#$E4#$9F#$E7#$E1#$EC#$E1'. '#$AA' '#$D8#$E5#$FD#$EC#$EC
    + #$D6' (%) '#$E4#$D6#$E3' '#$9B#$E5#$E5#$DE#$ED' '#$EB#$F2#$E2#$E6#$9F#$EC
    + #$DE#$E3#$ED' '#$D6#$E5#$E5#$9B#$E0#$E9#$F2#$E7' '#$D6#$EB#$D8#$A2#$EE#$DE
    + #$EB#$D6' '#$EC#$EE#$E3#$ED' '#$C7#$F2#$E2#$E6#$9F#$EC#$DE#$E3#$ED' '#$EC
    + #$F2#$EC#$EE#$9E#$E6#$D6#$EE#$E9#$ED'.%'#$BE' '#$EA#$9F#$E7#$D6#$E4#$D6
    + #$ED' '#$DD#$E3#$D6#$E6#$DE#$EB#$E3#$EC#$E6#$9B#$EE#$FA#$E7' '#$DE#$9F#$E7
    + #$D6#$E3' '#$EA#$E5#$9E#$EB#$E1#$ED'.,'#$8D#$E7#$D6' '#$DD#$E3#$D6#$E6#$9D
    + #$EB#$E3#$EC#$E6#$D6' '#$F4#$EB#$DE#$E3#$9B#$E0#$DE#$EE#$D6#$E3' '#$EE#$E9
    + #$F2#$E5#$9B#$F4#$E3#$EC,
    #$EE#$E9#$E7' 16 MB.'#$1B#$CF#$F3#$9B#$E5#$E6#$D6' '#$DE#$D8#$D8#$EB#$D6
    + #$F3#$9E#$ED' '#$EC#$EE#$E9#$E7' '#$DD#$9F#$EC#$E4#$E9'.'#$1D#$A8#$EA#$E3
    + #$E5#$9D#$E8#$EE#$DE' '#$EA#$EB#$FD#$EE#$D6' '#$DE#$E5#$DE#$A3#$E2#$DE#$EB
    + #$E9' '#$F4#$FD#$EB#$E9'.'#$1B#$A7#$E3#$D6#$D8#$EB#$D6#$F3#$9E' '#$EE#$E9
    + #$F2' '#$DD#$E3#$D6#$E6#$DE#$EB#$9F#$EC#$E6#$D6#$EE#$E9#$ED' '#$1E#$92#$E5
    + #$D6' '#$EE#$D6' '#$DD#$DE#$DD#$E9#$E6#$9D#$E7#$D6' '#$EE#$E9#$F2' '#$E2
    + #$D6' '#$F4#$D6#$E2#$E9#$A3#$E7'.'#$88#$AA' '#$D6#$EB#$F4#$9E' '#$EE#$E9
    + #$F2' '#$DD#$9F#$EC#$E4#$E9#$F2' '#$EA#$EB#$9D#$EA#$DE#$E3' '#$E7#$D6' '#$DE
    + #$9F#$E7#$D6#$E3' '#$DE#$E5#$DE#$A3#$E2#$DE#$EB#$E1' (2 MB) '#$D8#$E3#$D6
    + ' '#$EE#$E1#$E7' '#$EA#$DE#$EB#$E3#$E9#$F4#$9E' '#$DE#$E4#$E4#$9F#$E7#$E1
    + #$EC#$E1#$ED' '#$EE#$E9#$F2' OS/2-0: '#$DD#$E3#$D6#$D8#$EB#$9B#$F6#$EE#$DE
    + ' '#$E4#$D6#$E3' '#$DD#$E1#$E6#$E3#$E9#$F2#$EB#$D8#$9E#$EC#$EE#$DE' '#$E8
    + #$D6#$E7#$9B' '#$EE#$D6' '#$DD#$E3#$D6,
    #$E6#$DE#$EB#$9F#$EC#$E6#$D6#$EE#$D6'.E'#$A8#$EA#$E3#$E5#$9D#$E8#$EE#$DE
    + ' '#$DD#$E3#$D6#$E6#$9D#$EB#$E3#$EC#$E6#$D6' HPFS (07h) '#$9E' '#$DD#$E1
    + #$E6#$E3#$E9#$F2#$EB#$D8#$9E#$EC#$EE#$DE' '#$9D#$E7#$D6' '#$EC#$EE#$E9#$E7
    + ' '#$DE#$E5#$DE#$A3#$E2#$DE#$EB#$E9' '#$F4#$FD#$EB#$E9'.'#$1E#$AA' '#$E6
    + #$E9#$EB#$F3#$E9#$EA#$E9#$9F#$E1#$EC#$E1' '#$D6#$EA#$9D#$EE#$F2#$F4#$DE
    + ' ('#$EC#$F3#$9B#$E5#$E6#$D6' Z'#$A7#$DE#$E7' '#$F2#$EA#$9B#$EB#$F4#$DE
    + #$E3' '#$DE#$E5#$DE#$A3#$E2#$DE#$EB#$E9#$ED' '#$F4#$FD#$EB#$E9#$ED' '#$EC
    + #$EE#$E9#$E7' '#$EA#$EB#$FD#$EE#$E9' '#$EC#$E4#$E5#$E1#$EB#$A2' '#$DD#$9F
    + #$EC#$E4#$E9': '#$F4#$EB#$E1#$EC#$E3#$E6#$E9#$EA#$E9#$E3#$9E#$EC#$EE#$DE
    + ' '#$EA#$EB#$E9#$E1#$D8#$E6#$9D#$E7#$E1' '#$DE#$D8#$E4#$D6#$EE#$9B#$EC#$EE
    + #$D6#$EC#$E1'.'#$18' '#$DD#$DE#$E7' '#$D7#$EB#$9D#$E2#$E1#$E4#$DE' '#$EC
    + #$EE#$E9' CD-ROM.7'#$AA' '#$EA#$DE#$EB#$E3#$E9#$F4#$9E' '#$DE#$E4#$E4#$9F
    + #$E7#$E1#$EC#$E1#$ED' ('#$D6#$EB#$F4#$9E' ',
    #$EE#$E9#$F2' '#$DD#$9F#$EC#$E4#$E9#$F2') '#$DE#$9F#$E7#$D6#$E3' '#$EA#$E9
    + #$E5#$A3' '#$E6#$E3#$E4#$EB#$9E'.'#$10' '#$DD#$DE#$E7' '#$DD#$E3#$D6#$D7
    + #$9B#$E0#$DE#$EE#$D6#$E3'.'#$18#$A4#$DD#$A3#$E7#$D6#$EE#$E1' '#$E1' '#$D6
    + #$E7#$EE#$E3#$D8#$EB#$D6#$F3#$9E' '#$EE#$E9#$F2' 4'#$BE' '#$DD#$9F#$EC#$E4
    + #$E9#$ED' '#$DE#$9F#$E7#$D6#$E3' '#$EA#$E5#$9E#$EB#$E1#$ED' '#$9E' '#$EA
    + #$EB#$E9#$EC#$EE#$D6#$EE#$DE#$F2#$E6#$9D#$E7#$E9#$ED' '#$D6#$EA#$A2' '#$DE
    + #$D8#$D8#$EB#$D6#$F3#$9E': !'#$A4#$DD#$A3#$E7#$D6#$EE#$E1' '#$E1' '#$DE
    + #$D8#$D8#$EB#$D6#$F3#$9E' '#$EE#$E9#$F2' CONFIG.SYS.'#$1C#$C6#$DE#$EB#$E3
    + #$E9#$F4#$9E' '#$DE#$E4#$E4#$9F#$E7#$E1#$EC#$E1#$ED' '#$EE#$E9#$F2' '#$DD
    + #$9F#$EC#$E4#$E9#$F2#$9C#$A8#$EA#$E3#$E5#$9D#$E8#$EE#$DE' '#$EE#$E9' '#$DE
    + #$E3#$E4#$E9#$E7#$9F#$DD#$E3#$E9' '#$9E' '#$EE#$E9#$E7' '#$EE#$9F#$EE#$E5
    + #$E9' '#$E6#$E3#$D6#$ED' '#$DE#$EA#$E3#$E5#$E9#$D8#$9E#$ED' '#$D8#$E3#$D6
    + ' '#$E7#$D6' '#$DD#$DE#$9F#$EE#$DE' '#$EE#$E3#$ED' '#$EE,
    #$E3#$E6#$9D#$ED#$88' '#$EE#$D6' '#$EA#$DE#$DD#$9F#$D6' '#$E6#$DE' '#$D7
    + #$9D#$E5#$E1' '#$D6#$E5#$E5#$9B#$E0#$E9#$F2#$E7' '#$E6#$DE' '#$EE#$D6' '#$D7
    + #$9D#$E5#$E1'. '#$AA' '#$D8#$E5#$FD#$EC#$EC#$D6' '#$D8#$9F#$E7#$DE#$EE#$D6
    + #$E3' SET LANGUAGE= '#$EC#$EE#$E9' CONFIG.SYS.'#$96#$D0#$E9' OS/2-0 '#$DE
    + #$D8#$E4#$D6#$E2#$9F#$EC#$EE#$D6#$EE#$D6#$E3' '#$EC#$DE' '#$E4#$A3#$EB#$E3
    + #$E9' '#$DD#$E3#$D6#$E6#$9D#$EB#$E3#$EC#$E6#$D6' HPFS (07h). '#$D0#$D6' '#$EA
    + #$EB#$FD#$EE#$D6' 4 MB '#$EE#$E9#$F2' '#$DD#$9F#$EC#$E4#$E9#$F2' '#$E6#$9D
    + #$E7#$E9#$F2#$E7' '#$DE#$E5#$DE#$A3#$E2#$DE#$EB#$D6' '#$D8#$E3#$D6' '#$EE
    + #$E1#$E7' '#$EA#$DE#$EB#$E3#$E9#$F4#$9E' '#$DE#$E4#$E4#$9F#$E7#$E1#$EC#$E1
    + #$ED' (OS2LDR, OS2KRNL, HPFS.IFS).'#$D0#$C6#$EB#$E9#$DE#$EA#$E3#$E5#$E9
    + #$D8#$9E' '#$DE,
    #$9F#$E7#$D6#$E3' '#$EE#$E9' HPFS, '#$EE#$E9' '#$EC#$A3#$EC#$EE#$E1#$E6
    + #$D6' '#$D6#$EB#$F4#$DE#$9F#$FA#$E7' '#$EE#$E9#$F2' OS/2. '#$D0#$E9' NTFS '#$DD
    + #$E3#$DE#$F2#$E4#$E9#$E5#$A3#$E7#$DE#$E3' '#$EE#$E1#$E7' '#$D6#$E7#$EE#$D6
    + #$E5#$E5#$D6#$D8#$9E' '#$D6#$EB#$F4#$DE#$9F#$FA#$E7' '#$E6#$DE' Windows '#$E4
    + #$D6#$E3' Linux'#$88' '#$EE#$E9' OS/2-0 '#$E8#$DE#$E4#$E3#$E7#$9B' '#$E4
    + #$D6#$E3' '#$D6#$EA#$A2' '#$EE#$D6' '#$DD#$A3#$E9'. '#$D3#$FA#$EB#$9F#$ED
    + ' '#$E6#$E9#$EB#$F3#$E9#$EA#$E9#$9F#$E1#$EC#$E1': '#$DE#$EA#$D6#$E7#$DE
    + #$D8#$E4#$D6#$EE#$9B#$EC#$EE#$D6#$EC#$E1' '#$E6#$DE' '#$DD#$E3#$D6#$EE#$9E
    + #$EB#$E1#$EC#$E1' '#$D6#$EB#$F4#$DE#$9F#$FA#$E7'.5'#$D3#$EB#$E1#$EC#$E3
    + #$E6#$E9#$EA#$E9#$E3#$9E#$EC#$EE#$DE' '#$EE#$E9' '#$EA#$E9#$E7#$EE#$9F#$E4
    + #$E3' '#$9E' '#$EE#$D6' '#$EA#$E5#$9E#$E4#$EE#$EB#$D6' Tab '#$E4#$D6#$E3
    + ' Enter.;'#$8D#$E8#$E9,
    #$DD#$E9#$ED' '#$D6#$EA#$A2' '#$EE#$E1#$E7' '#$DE#$D8#$E4#$D6#$EE#$9B#$EC
    + #$EE#$D6#$EC#$E1' '#$E4#$D6#$E3' '#$DE#$EA#$D6#$E7#$DE#$E4#$E4#$9F#$E7#$E1
    + #$EC#$E1' '#$EE#$E9#$F2' '#$F2#$EA#$E9#$E5#$E9#$D8#$E3#$EC#$EE#$9E';='#$B7
    + #$E9#$EB#$F3#$E9#$EA#$E9#$9F#$E1#$EC#$E1' '#$EE#$E9#$F2' '#$DD#$E3#$D6#$E6
    + #$DE#$EB#$9F#$EC#$E6#$D6#$EE#$E9#$ED'; '#$92#$E5#$D6' '#$EE#$D6' '#$DD#$DE
    + #$DD#$E9#$E6#$9D#$E7#$D6' '#$EE#$E9#$F2' '#$E2#$D6' '#$F4#$D6#$E2#$E9#$A3
    + #$E7'.'#$1A#$B7#$E9#$EB#$F3#$E9#$EA#$E9#$9F#$E1#$EC#$E1', '#$EA#$DE#$EB
    + #$E3#$E6#$9D#$E7#$DE#$EE#$DE'...'#$03#$C4#$E1#$D5#$07#$B3#$DC#$CA#$E5#$CF
    + #$E8#$BF#$04#$CB#$DA#$D6#$DA#$04#$CC#$DA#$A8#$D7#$14#$D7#$DC#$CF#$DB#$CD
    + #$D1' '#$A8#$C8#$B3#$CF#$C1#$E5#$C6#$E5' '#$A5#$C5#$DA#$CF#$0D#$CC#$DD#$B4
    + #$E8#$CD' '#$D7#$E8#$B3#$E8#$CF#$DC#$C6#$0C#$CA#$DC#$BA#$DC' '#$D7#$E8#$B3
    + #$E8#$CF#$DC#$C6#$17#$A4#$C4#$E8#$CD#$C2#$C6' '#$A9#$CF#$E8#$BA#$DA' '#$D4
    + #$E8#$CD#$D4#$D7#$E8#$C3#$DA#$C8#$C6#$0B'PCMCIA '#$A5#$C5#$DA#$CF#$0B'CD',
    '-ROM '#$A5#$C5#$DA#$CF#$08#$C8#$E8#$CF#$DB#$C6#$E8#$BD#$CF#$19#$CC#$D1
    + #$E8#$BD#$DB#$CC#$DC#$BF#$DB#$CD#$DA' '#$A8#$C8#$B3#$CF#$C1#$E5#$C6#$E5
    + ' '#$A5#$C5#$DA#$CF#$11'SCSI '#$AC#$BF#$E1#$C8#$E8#$BD#$CF' '#$A5#$C5#$DA
    + #$CF#$10#$A5#$C5#$DA#$CF' '#$D7#$E8#$C3#$DA#$C8#$DB#$C2' '#$C6#$C3#$DC#$13
    + 'PS/2 '#$C6#$DB#$CF#$E8#$C4#$E1#$D5#$B3' '#$A8#$C8#$B3#$CF#$C1#$08#$CC#$DA
    + #$A8#$D7' '#$C6#$C3#$DC#$05#$CF#$A2#$B5#$DC#$C6#$08#$B3#$A2#$A7' '#$C6#$D8
    + #$DC#$A2#$0F#$A5#$C5#$DA#$CF' '#$D7#$E8#$C3#$DA#$C8#$DB#$C2' '#$B9#$E1#$04
    + #$A4#$C6#$E8#$CD#$18#$B3#$E5#$A7' '#$C8#$E8#$CF#$DB#$C6#$E8#$BD#$CF' '#$BA
    + #$E5#$BF#$DA#$CD#$E1#$D1' '#$C6#$C3#$DC#$0A#$A5#$C8#$CC#$E1#$D2#$E1' '#$B0
    + #$D2#$B4#$0D'OS/2-0 '#$D7#$E8#$C3#$DA#$C8#$C6#$04#$C8#$DA#$B9#$D2#$03#$CC
    + #$C4#$C4#$07#$D4#$DB#$D7#$E8#$C2#$DF#$C2#$0A#$B4#$DA#$D1#$DC' '#$BA#$B5
    + #$E8#$CD#$DA#$09#$CA#$DE#$BD' '#$CD#$E5#$B5#$E8#$CD#$06#$CF#$C4' '#$B3#$CF
    + #$E5#$06#$D7#$E8#$D4#$DA#$B5#$C2#$0D#$D7#$DB#$D7#$E8#$BD#$CC' ',
    #$B5#$E5#$BE#$D4#$C1#$DC#$15#$D8#$DA#$CF#$E8#$BF' '#$BF#$DB#$D7#$E8#$B3
    + #$C6#$DD#$A2' '#$D4#$DB#$CB#$DA#$BA#$C6#$07#$C9#$E5#$CF#$E8#$CC#$E1#$BD
    + #$0D#$B6#$BD#$B3#$E5#$C6#$DC' '#$C8#$D7#$A2#$C4#$B5#$DC#$12#$C9#$DA#$A6
    + #$D1#$E5#$C6#$DD#$A2' '#$D7#$E8#$C3#$DA#$C6#$DA#$A2#$C2#$CF#$11#$D7#$E8
    + #$C3#$DA#$C8#$C6' '#$C8#$DE#$CF#$E8#$C1' '#$C3#$CD#$DD#$A2#$0A#$D7#$CF#$D2
    + ' '#$D7#$E8#$C3#$DA#$C8#$C6#$0D#$A4#$C4#$E8#$CD#$C2#$C6' '#$D7#$E8#$C3#$DA
    + #$C8#$C6#$0A#$CA#$D8#$DA#$CF' '#$C6#$DC#$B3#$D2#$E5#$05#$CA#$C6#$DA#$D4
    + #$E5#$09#$B3#$DA#$C0#$DC' '#$C6#$DA#$B4#$E5#$16#$A5' '#$D4#$DB#$CB#$DA#$B5
    + #$CC#$DA#$A2' '#$D7#$E8#$C3#$DA#$C8#$DB#$C2' '#$B3#$CF#$E5#$0A#$A5#$B5#$D1
    + #$DC' '#$BF#$DB#$D7#$E8#$B3'/HPFS - '#$A8#$B8#$E8#$B8' '#$B3#$E8#$D6#$CC
    + #$C2#$DA#$D4#$DA#$D2#$DC' '#$C9#$DA#$A6#$D1' '#$D7#$DB#$D7#$E8#$BD#$CC' ('#$CB
    + #$D1#$DA#$CC#$C1' '#$B3#$CF#$E1#$D1')2NTFS - Windows '#$A4#$C6#$E1' Linux '#$D7
    + #$DA#$C3#$E1' '#$D4#$D8,
    #$E1#$A2#$B8#$DA#$CD#$E1#$D1' (NTFS.IFS)7FAT32 - '#$CA#$C5#$E1' '#$D4#$DA
    + #$A2#$B8#$DC' '#$D5#$B3#$DA#$CD': DOS, Windows, Linux (FAT32.IFS)3'#$C9
    + #$E5#$CF#$E8#$CC#$E1#$BD' '#$C6' '#$B3#$CF#$E5': '#$D8#$DA#$D1#$C6#$DC' '#$C9
    + #$DA#$A6#$D1#$E5' '#$CF#$DA#$B4#$E5' (HPFS, NTFS, FAT32)'#$0B#$C9#$E5#$CF
    + #$E8#$CC#$E1#$BD' '#$B3#$CF#$E5'#'#$CC#$DE#$D2' '#$D7#$DB#$D7#$E8#$BD#$CC
    + ' '#$A4#$C6#$E1' Presentation Manager('#$BF#$E1#$D7#$E8#$B3#$BD#$E5#$C8
    + ' (Workplace Shell) '#$A4#$C6#$E1' LaunchPad#'#$A8#$C8#$CD#$E5#$B5#$DB#$C2
    + #$DA#$B0' (ATTRIB, XCOPY, EDLIN...)&'#$D1#$DA,
    #$A6#$CA#$E8#$CF#$E1#$CF#$DC' '#$B8#$B3#$DA#$D7#$C1#$DC' '#$C8#$E8#$CF#$E5
    + #$B5#$E8#$CF#$DA#$CC' (TEST*.EXE)'#$1B#$CC#$E1#$CC#$CF#$DC#$CC#$DA#$A2' '#$A5
    + #$CB#$DA#$D7#$DC' '#$BF#$DB#$D7#$E8#$B3' (4 MB)>'#$CF#$CC#$C2#$E5' '#$A4
    + #$C6#$E1' '#$CC#$C6#$E5#$CF#$A2#$BA#$C6' (Klondike, '#$D5#$C2#$CF#$A2#$BA
    + ', Astromancie, Onirologie...)<'#$CC#$D1#$E8#$BD#$DB#$CC#$DC#$BF#$DB#$CD
    + #$DA' ('#$BF#$DB#$BA#$DB#$BD#$D1' '#$A4#$D4#$DA#$BA', MP3 '#$C8#$E8#$D1
    + #$E1#$CD#$CF', Notator, '#$D7#$DA#$A8#$C6#$E8#$BF' '#$B3#$DA#$CF#$E8#$BF
    + ')DTCP/IP '#$C6#$E1#$BD#$D4#$CF#$E8#$B3' (PRO/1000, PCnet ; Outlink, SMB '#$C6
    + #$E1#$BD#$D4#$CF#$E8#$B3' '#$BF#$E8#$CF#$DA#$A6#$D4', PI',
    'NG)'#$0B#$D7#$E8#$C3#$DA#$C8#$DB#$C2' '#$B3#$CF#$E5#$0B#$C9#$CF#$DC' '#$D5
    + #$CF#$DE' '#$B3#$CF#$E5#$1A'OS/2-0 '#$CC#$DA#$A2' '#$A5#$C8#$C6#$DD#$A2
    + ' '#$D7#$E8#$D4#$DA#$B5#$C2' '#$B9#$E1'm'#$A5' '#$C8#$E8#$CF#$E5#$B5#$E8
    + #$CF#$DA#$CC' OS/2-0 '#$C6#$E1' '#$B3#$CC#$E8#$C8#$E8#$CD#$DD#$BD#$CF#$C6
    + #$DC' '#$D8#$DA#$CF#$E8#$BF' '#$BF#$DB#$D7#$E8#$B3' '#$C8#$CF' '#$D7#$E8
    + #$C3#$DA#$C8#$DB#$C2' '#$B3#$CF#$E1' '#$B9#$E1'. '#$C8#$B9#$DC' OS/2-0 CD-ROM '#$D4
    + #$B5#$CF' '#$D8#$DA#$CF#$E8#$BF' '#$BF#$DB#$D7#$E8#$B3#$C3#$DC' '#$D5#$CF
    + #$DE' '#$C3#$D5#$E1'.'#$AF#$D7#$CF#$D2' '#$D7#$E8#$C3#$DA#$C8#$C6': OS/2-0 '#$C8
    + #$D8#$E1#$D1#$DC' '#$D8#$DA#$CF#$E8#$BF' '#$BF#$DB#$D7#$E8#$B3' ('#$D8#$DA
    + #$D1#$C6#$E5' HPFS '#$D4#$DB#$CB#$DA#$B5' '#$B3#$E1' '#$CA#$C5#$DC' '#$B4
    + #$DA#$D1#$DC' '#$BA#$B5#$E8#$CD#$DA') '#$A4#$C6#$E1' '#$CC#$DE#$D2' '#$C8
    + #$D7#$A2#$C4#$B5#$DC#$B0,
    ' '#$D4#$DA#$C8#$CF#$E1' '#$B9#$E1'. '#$A4#$C4#$E8#$CD#$C2#$C6' '#$D7#$E8
    + #$C3#$DA#$C8#$C6': '#$C2#$CC#$E1' '#$BF#$DB#$D7#$E8#$B3#$C6#$DD#$A2' '#$D4
    + #$DB#$CB#$DA#$BA#$C6' '#$B3#$CF#$E5' '#$B9#$E5' '#$A4#$C6#$E1' '#$C9#$E5
    + #$CF#$E8#$CC#$E1#$BD' '#$C2#$C3#$DA' '#$B6#$BD#$B3#$E5' '#$C8#$D7#$A2#$C4
    + ' '#$B3#$CF#$E5' '#$B9#$E5'.$'#$B3#$E5#$A7' IDE '#$B3#$E1' SATA '#$D8#$DA
    + #$CF#$E8#$BF' '#$BF#$DB#$D7#$E8#$B3' '#$CC#$D2#$DC' '#$C6#$C3#$DC'.d'#$C6
    + #$DC#$B8#$E1#$C6#$DC' '#$D8#$DA#$CF#$E8#$BF#$D4#$E1#$CF' '#$A4#$C6#$E1' '#$C4
    + #$E1#$D5#$C6#$DC' '#$C8#$D7#$A2#$C4#$B5#$DC#$B0' '#$D7#$DA#$B8#$DC' '#$D8
    + #$E5#$CD' '#$C2#$E5' OK '#$C8#$D7#$A2#$C4' '#$B3#$CF#$E5'. '#$C8#$D7#$A2
    + #$C4#$B5#$DC' '#$CA#$C4#$D1#$D4#$DA' '#$C2#$E1#$C6#$DC' '#$CA#$DA#$BA#$DD
    + #$C6#$DD#$A2' '#$B8#$DB#$D8#$E8#$C6' '#$C8#$D7#$A2#$C4' '#$B3#$CF#$E5'.'#$12
    + #$C8#$E8#$CF#$DA#$C4#$E1#$D5#$DB#$B3' '#$D7#$E1#$BD#$DB#$A2#$B5#$E8#$D7
    + #$06#$D7#$DB#$D7#$E8#$BD#$CC#$15#$D8#$DA#$D1,
    #$CC#$DA#$A2' '#$D7#$E8#$C3#$DA#$C8#$DB#$C2' '#$A8#$C8#$B3#$CF#$C1#$E5't'#$BA
    + #$E1' '#$D4#$DB#$CB#$DA#$B5#$CC#$DA#$A2' OS/2-0 '#$D7#$E8#$C3#$DA#$C8#$DB
    + #$C2' '#$C3#$D5#$E1' '#$C2#$E1' '#$C8#$D7#$A2#$C4' '#$B3#$CF#$E5'. HPFS '#$D4
    + #$DB#$CB#$DA#$B5' '#$CA#$C6#$DA#$D4#$D4#$DA' '#$B4#$DA#$D1#$DC' '#$BA#$B5
    + #$E8#$CD#$DA' '#$C8#$D7#$A2#$C4' '#$B3#$CF#$E5', '#$B3#$C4' MB '#$CC#$DA
    + #$A2' '#$D1#$B4#$E5' '#$A4#$C6#$E1' '#$CA#$C6#$DA#$D4#$E5' '#$C8#$D7#$A2
    + #$C4' '#$B3#$CF#$E5'. '#$B3#$E5#$A7' IDE '#$B3#$E1' SATA '#$D8#$DA#$CF#$E8
    + #$BF' '#$BF#$DB#$D7#$E8#$B3' '#$C6#$C3#$DC'.'#$06#$BF#$DB#$D7#$E8#$B3' '#$1C
    + #$D4#$DB#$CB#$DA#$B5' / '#$C8#$E8#$CF#$B3#$DA#$CF' / '#$BF#$E8#$CF#$DA#$A6
    + #$D4' / '#$B3#$C4#$08#$B3#$C4' (MB):'#$11#$C8#$D7#$A2#$C4' '#$B3#$CF#$E1
    + #$D1' '#$D4#$DB#$CB#$DA#$B5': '#$06#$BF#$DB#$D7#$E8#$B3' '#$0C#$C9#$DA#$A6
    + #$D1' '#$D7#$DB#$D7#$E8#$BD#$CC':'#$0D#$D4#$E5,
    #$D1#$E8#$CD#$DD#$CC' '#$D1#$E1#$CA#$D1':6'#$B8#$E1#$C2#$D4#$C1#$DC': '#$C9
    + #$E5#$CF#$E8#$CC#$E1#$BD' '#$B3#$CF#$D4#$DA#$C3#$DC' '#$D4#$DB#$CB#$DA#$B5
    + #$C6#$E5' '#$CA#$C5#$E5' '#$BF#$E1#$BD#$DA' '#$CB#$DE#$A2#$D7#$DA#$A7' '#$BA
    + #$DA#$CD' '#$B9#$E1'.2'#$A5' '#$BF#$E8#$CF#$DA#$A6#$D4' '#$C8#$CF' '#$D7
    + #$E8#$C3#$DA#$C8#$DB#$C2' '#$B3#$CF#$D4#$DA' OS/2-0 '#$C6#$DA' '#$B6#$BD
    + #$B3#$E5' '#$C8#$D7#$A2#$C4' '#$B3#$CF#$E5': '#$0D#$BA#$CF#$DE#$CF#$DC' '#$BA
    + #$B5#$E8#$CD#$DA': '#$0E#$A8#$C8#$D1#$CA#$E8#$C5' '#$BA#$B5#$E8#$CD#$DA
    + ': #'#$C9#$DA#$A6#$D1#$E5' '#$D8#$DA#$CF#$E8#$BF' '#$BF#$DB#$D7#$E8#$B3
    + ' '#$C8#$CF' '#$B4#$D7#$E1#$BF#$DA#$A7' '#$CF#$D8#$DC' '#$B9#$E1'.'#$13
    + #$B3#$DF#$C8#$DA' '#$B3#$CF#$DC' '#$CF#$DA#$D8' '#$BA#$DD#$B0'...'#$0D#$D4
    + #$CF#$E8#$C2#$CC#$DA#$C6' '#$C9#$DA#$A6#$D1':'#$13#$D7#$E8#$C3#$DA#$C8#$C6
    + ' '#$C6#$DB#$D6#$E8#$C9#$D2' '#$B5#$CD#$DD#$A2'.'#$1D'OS/2-0 '#$C6#$DD#$A2
    + ' '#$D7#$E8#$C3#$DA#$C8#$C6,
    ' '#$C8#$DE#$CF#$E8#$C1' '#$C3#$CD#$DD#$A2'.'#$0F' '#$C9#$DA#$A6#$D1#$E5
    + ' '#$C6#$B3#$D1' '#$C3#$A7' (:'#$D8#$D4#$E1' '#$D8#$DA#$CF#$E8#$BF' '#$BF
    + #$DB#$D7#$E8#$B3' OS/2-0 '#$D5#$CF#$DE' '#$B3#$CF#$E1' '#$B9#$E1': '#$D4
    + #$DB#$CB#$DA#$B5' % '#$BF#$E8#$CF#$DA#$A6#$D4' C: '#$CA#$C6#$D5#$E1'.q'#$BF
    + #$E8#$CF#$DA#$A6#$D4#$CC#$DA#$A2#$C3#$DC' CD-ROM '#$B3#$DA#$C0#$E5' '#$A4
    + #$C6#$E1' '#$C9#$CF#$DC' '#$D5#$CF#$DE' '#$B3#$CF#$E5' '#$C8#$D7#$A2#$C4
    + ' '#$B3#$CF#$E5'. '#$CB#$DA#$D6#$DA' (%) '#$A4#$C6#$E1' '#$A4#$C6#$E8#$CD
    + ' '#$D7#$E1#$BD#$DB#$A2#$B5#$E8#$D7' '#$C8#$B9#$DC' '#$D7#$DB#$D7#$E8#$BD
    + #$CC' '#$D7#$E1#$BD#$DB#$A2#$B5#$E8#$D7#$CC#$DA#$A2' '#$CA#$C4#$D1#$DC' '#$D5
    + #$B3#$DA#$CD' '#$B9#$E1'.'#$17#$D4#$DB#$CB#$DA#$B5' '#$B3#$E5#$D6#$E8#$BD
    + #$B3' '#$CB#$CF#$E1#$D1#$DD#$A2' '#$B9#$E1'.'#$1E#$D4#$DB#$CB#$DA#$B5#$C6
    + #$E1' '#$B0#$B9#$DA#$CC#$DA#$A2' '#$B0#$B9#$DA' 16 MB '#$BA#$E5#$A7,
    #$AC'.'#$15#$BF#$DB#$D7#$E8#$B3' '#$C8#$CF' '#$D1#$B4#$D4#$DA#$CC#$DA#$A2
    + ' '#$CB#$DE#$D1'.'#$1B#$C8#$D8#$E1#$D1#$DA#$A2' '#$B4#$DA#$D1#$DC' '#$BA
    + #$B5#$E8#$CD#$DA' '#$C8#$D7#$A2#$C4' '#$B3#$CF#$E5'.'#$12#$D4#$DB#$CB#$DA
    + #$B5' '#$B3#$DA#$C0#$DC' '#$C6#$DA#$B4#$D4#$E5': '#$17#$C2#$E1#$C6#$E5' '#$CA
    + #$C5#$E5' '#$BF#$E1#$BD#$DA' '#$B5#$DD#$CC#$DA#$D4#$DA#$D5#$E1'.XOS/2-0 '#$C6
    + #$DA' '#$CA#$DE#$BD' '#$B3#$E8#$D6#$E1#$C2#$E8#$CF' '#$CC#$DA#$BD#$E1' '#$BF
    + #$DB#$D7#$E8#$B3#$C6#$DC' '#$D5#$CF#$DE#$A5#$C2' (2 MB) '#$B4#$DA#$D1#$DC
    + ' '#$D8#$E5#$D4#$DC' '#$BA#$E5#$A7#$AC': '#$D4#$DB#$CB#$DA#$B5#$E5' '#$B3
    + #$DA#$C0#$DC#$C6#$E1' '#$C9#$CF#$DC' '#$CA#$C6#$DA#$D4#$E5'.1HPFS '#$D4
    + #$DB#$CB#$DA#$B5' (07h) '#$C8#$D7#$A2#$C4' '#$B3#$CF#$E5' '#$B3#$E1' '#$B4
    + #$DA#$D1#$DC' '#$BA#$B5#$E8#$CD#$DA#$CC#$DA#$A2' '#$CA#$C6#$DA#$D4#$E5'.'#$14
    + #$C9#$E5#$CF#$E8#$CC#$E1#$BD' '#$C6#$DB#$D6#$E8#$C9#$D2' ('#$CB#$DE#$D1,
    ' 9'#$C8#$D8#$E1#$D1#$DC' '#$D8#$DA#$CF#$E8#$BF' '#$BF#$DB#$D7#$E8#$B3' '#$C8
    + #$CF' '#$B4#$DA#$D1#$DC' '#$BA#$B5#$E8#$CD#$DA' '#$C6#$C3#$DC': '#$A4#$C4
    + #$E8#$CD#$C2#$C6' '#$D7#$E8#$C3#$DA#$C8#$C6' '#$D4#$DA#$C8#$CF#$E5'.'#$16
    + ' CD-ROM '#$C8#$CF' '#$CC#$D2#$E8#$CD#$DD#$A2' '#$C6#$C3#$DC'.)'#$CA#$DE
    + #$BD' '#$B3#$E8#$D6#$E1#$C2#$E8#$CF' ('#$BF#$DB#$D7#$E8#$B3#$C6#$DC' '#$D5
    + #$CF#$DE#$A5#$C2') '#$B4#$DE#$CA' '#$C6#$DA#$C6#$DD#$A2' '#$B9#$E1'.'#$12
    + ' '#$D4#$DA#$A2#$B8#$DC' '#$D5#$B3#$DA#$C2#$DD#$A2' '#$C6#$C3#$DC'.'#$10
    + #$C6#$B3#$D1' '#$C3#$A7' '#$D5#$B3#$DC' '#$C6#$C3#$DC': !'#$BF#$DB#$D7#$E8
    + #$B3' '#$CB#$CF#$E1#$D1#$DC' '#$B3#$E1' '#$D1#$E1#$B4#$C6'-'#$D7#$DD#$CF
    + #$B3#$E8#$D6#$DB#$C2' '#$B9#$E1': '#$1A'CONFIG.SYS '#$D1#$B4#$DC' '#$D5
    + #$B3#$DA#$CD#$DD#$A2' '#$C6#$C3#$DC'.'#$14#$BF#$DB#$D7#$E8#$B3#$C6#$DD#$A2
    + ' '#$CA#$DE#$BD' '#$B3#$E8#$D6#$E1#$C2#$E8#$CF'~'#$CC#$DE#$D1#$E8#$CD#$E5
    + ' '#$BA#$E5#$D4#$DA,
    ' '#$C8#$D7#$A2#$C4#$B5#$DC#$C6#$DD#$A2' '#$B8#$DB#$D8#$E8#$C6' '#$B3#$E1
    + ' '#$D5#$DC#$CF#$E8#$D6#$B3' '#$C8#$D7#$A2#$C4' '#$B3#$CF#$E5'; '#$C2#$DC
    + #$CF#$D4#$DA#$D2#$DA#$A2' '#$B3#$E8#$D6#$E1#$C2#$E8#$CF#$E5' '#$C2#$DC#$CF
    + ' '#$B3#$DC#$C3#$DC' '#$CA#$C4#$D1#$DA#$CD' '#$B9#$E1'. '#$CB#$DA#$D6#$DA
    + ' CONFIG.SYS '#$CC#$DA#$A2' SET LANGUAGE= '#$CA#$C6#$E1' '#$B9#$E1'.'#$80
    + 'OS/2-0 '#$C8#$E8#$CF#$DA#$C3#$CC#$DB#$B3' HPFS '#$D4#$DB#$CB#$DA#$B5' (07h) '#$C8
    + #$CF' '#$D7#$E8#$C3#$DA#$C8#$DB#$C2' '#$C3#$DA#$CD' '#$B9#$E1'. '#$BF#$DB
    + #$D7#$E8#$B3#$C6#$DA' '#$C8#$D8#$E1#$D1#$DA' 4 MB '#$CA#$DE#$BD' '#$B3#$E8
    + #$D6#$E1#$C2#$E8#$CF' '#$CC#$DA#$BD#$E1' '#$B4#$DA#$D1#$DC' '#$CF#$D8#$E1
    + ' '#$B9#$E1' (OS2LDR, OS2KRNL, HPFS.IFS).'#$9D#$CC#$DE#$D2' '#$C8#$D7#$A2
    + #$C4#$B5,
    #$DC' HPFS '#$B9#$E1', OS/2 '#$C6#$DC' '#$C9#$DA#$A6#$D1' '#$D7#$DB#$D7
    + #$E8#$BD#$CC'. NTFS '#$C3#$DC' Windows '#$A4#$C6#$E1' Linux '#$D7#$DA#$C3
    + #$E1' '#$C9#$DA#$A6#$D1#$E5' '#$D4#$D8#$E1#$A2#$B8#$D4#$DC' '#$D7#$CF#$D2
    + ' '#$B9#$E1'; OS/2-0 '#$CA#$A2#$C6#$E1#$C3#$DC' '#$D5#$CF#$DE' '#$C3#$DA
    + #$CD' '#$B9#$E1'. '#$C9#$E5#$CF#$E8#$CC#$E1#$BD' '#$C6' '#$B3#$CF#$E5': '#$C9
    + #$DA#$A6#$D1#$E5' '#$CF#$DA#$B4#$DC' '#$C9#$CF#$DC' '#$D7#$E8#$C3#$DA#$C8
    + #$C6'.'#$1F#$CC#$DA#$A8#$D7' '#$B3#$E1' Tab '#$A4#$C6#$E1' Enter '#$B3#$DC
    + ' '#$D4#$DA#$C8#$CF#$E5'./'#$D7#$E8#$C3#$DA#$C8#$C6#$CC#$DA#$A2#$C3#$DC
    + ' '#$CA#$D8#$DA#$CF' '#$C6#$DC#$B3#$D2#$DC' '#$B3#$CC#$E8#$C8#$E8#$CD#$DD
    + #$BD#$CF' '#$C9#$CF#$DC' '#$D5#$CF#$DE' '#$B3#$CF#$D4#$DD#$A2'?+'#$D4#$DB
    + #$CB#$DA#$B5' '#$C9#$E5#$CF#$E8#$CC#$E1#$BD' '#$B3#$CF#$D4#$E5'? '#$C2#$E1
    + #$C6#$E5' ',
    #$CA#$C5#$E5' '#$BF#$E1#$BD#$DA' '#$B5#$DD#$CC#$DA#$D4#$DA#$D5#$E1'.'#$1A
    + #$C9#$E5#$CF#$E8#$CC#$E1#$BD' '#$C3#$DA#$CD' '#$B9#$E1', '#$CF#$DA#$D8' '#$BA
    + #$DD#$B0'...'#$05#$84#$90#$89#$83#$8E#$05#$9A#$83#$8C#$97#$8E#$03#$84#$94
    + #$99#$04#$98#$81#$8B#$92#$14#$8D#$89#$89#$98#$85#$88' '#$8D#$89#$90#$97
    + #$9A#$84#$81' '#$84#$8B#$89#$8E#$9A#$08#$89#$99#$80#$98' '#$8A#$91#$8E#$08
    + #$89#$90#$99#$8E' '#$8A#$91#$8E#$16#$8D#$83#$97#$9A#$8E' '#$8C#$8E#$99#$87
    + ' '#$9A#$8B#$89#$98#$96' '#$8C#$85#$84#$89#$90#$0E'PCMCIA-'#$81' '#$84#$8B
    + #$89#$8E#$9A#$0E'CD-ROM-'#$81' '#$84#$8B#$89#$8E#$9A#$05#$9A#$91#$94#$83
    + #$8E#$16#$84#$89#$83#$8E#$89#$88#$8C#$85#$8E' '#$89#$90#$97#$9A#$84#$81
    + ' '#$84#$8B#$89#$8E#$9A#$11'SCSI '#$89#$8E#$80#$9A#$8E#$81' '#$84#$8B#$89
    + #$8E#$9A#$10#$84#$90#$97#$9A#$85#$84' '#$80#$8C' '#$84#$8B#$89#$8E#$9A#$84
    + #$0F'PS/2 '#$84#$92#$81#$96#$84' '#$8F#$97#$9A#$84#$08#$98#$81#$8B#$92' '#$80
    + #$8C#$8C#$06#$89#$90#$85#$92#$81#$96,
    #$03#$8F#$89#$80#$0D#$84#$90#$97#$9A#$85#$84' '#$84#$8B#$89#$8E#$9A#$84
    + #$03#$98#$87#$80#$12#$9A#$85#$98#$81#$85#$87#$8E' '#$9A#$85#$91#$94#$83
    + #$8E' '#$8F#$89#$80#$0D#$89#$88#$8E#$85#$88#$85#$80' '#$89#$85#$84#$89#$86
    + #$0C'OS/2-0 '#$9A#$90#$97#$9A#$84#$05#$8D#$83#$85#$97#$84#$04#$84#$98#$86
    + #$92#$06#$9A#$81#$87#$98#$85#$8E#$08#$89#$85#$90#$94' '#$87#$88#$99#$0C
    + #$8C#$85#$87#$9A#$80#$8C' '#$9A#$90#$9A#$89#$90#$05#$8C#$85#$88#$89#$81
    + #$0C#$8D#$89#$80#$81#$84' '#$8D#$89#$8B#$85#$98#$81#$0C#$9A#$8B#$98#$92
    + #$8E#$84' '#$9A#$98#$85#$96#$9A#$11#$87#$89#$99#$97#$84' '#$97#$91#$89#$83
    + #$84' '#$9A#$97#$85#$8C#$87#$0D'('#$88#$85#$8E#$98#$94') '#$8C#$85#$87#$9A
    + #$80#$0C#$8D#$89#$81#$89#$8B#$98' '#$9A#$98#$89#$87#$81#$0B#$8D#$89#$96
    + #$81#$97' '#$9A#$98#$81#$92#$84#$0D#$84#$8E#$8C#$99#$85#$84' '#$84#$90#$97
    + #$9A#$84#$84#$09#$84#$8C#$97' '#$84#$90#$97#$9A#$84#$0C#$9A#$8E#$83#$97
    + #$9A#$8E' '#$84#$90#$97#$9A#$84#$05#$84#$80#$89#$96#$89#$05#$84#$98#$89
    + #$96#$89#$05#$84#$97#$89#$87#$8E#$0F#$85,
    #$86' '#$84#$96#$89#$87#$8E#$81' '#$84#$90#$97#$9A#$84#$09#$80#$81#$84' '#$97
    + #$91#$89#$83#$84'*('#$95#$8C#$8E#$85#$8E') '#$8D#$89#$84#$85#$81#$82' '#$8D
    + #$89#$92#$85#$96#$89#$81#$81' '#$8D#$89#$96#$81#$97' '#$9A#$8B#$98#$92#$8E
    + ' - HPFS+(Linux (NTFS.IFS-'#$85' Windows '#$8D#$92' '#$9A#$94#$9A#$85#$99
    + #$8E' - NTFS7(DOS, Windows, Linux (FAT32.IFS :'#$8D#$85#$97#$8E' '#$8C#$8B
    + #$81' '#$84#$80#$89#$98#$97' - FAT323(HPFS, NTFS, FAT32) '#$8D#$89#$8E#$89
    + #$89#$97#$84' '#$8D#$89#$96#$81#$97#$84' '#$9A#$98#$89#$8E#$99' :'#$88#$85
    + #$8E#$98#$94' '#$80#$8C#$8C#$05#$88#$85#$8E#$98#$94'!Presentation Manager-'#$85
    + ' '#$91#$89#$91#$81' ',
    #$9A#$8B#$98#$92#$8E'*LaunchPad-'#$85' (Workplace Shell) '#$84#$83#$85#$81
    + #$92#$84' '#$8F#$87#$8C#$85#$99'!(...ATTRIB, XCOPY, EDLIN) '#$98#$86#$92
    + ' '#$89#$8C#$8B'!(TEST*.EXE) '#$9A#$85#$89#$98#$94#$91#$8C' '#$84#$97#$89
    + #$83#$81' '#$9A#$85#$89#$90#$8B#$85#$9A#$1C'(4 MB) '#$8F#$85#$98#$8B#$89
    + #$86#$81' '#$89#$8C#$80#$85#$88#$98#$89#$85' '#$97#$91#$89#$83'9(...Astromancie, Onirologie ,'#$88
    + #$8E#$87#$99' ,Klondike) '#$89#$80#$90#$94#$85' '#$8D#$89#$97#$87#$99#$8E
    + '6('#$8C#$85#$97' '#$89#$91#$89#$88#$98#$8B' ,MP3, Notator '#$8F#$82#$90
    + ' ,'#$89#$8C#$88#$89#$82#$89#$83' '#$8C#$89#$8C#$96') '#$84#$89#$83#$8E
    + #$89,
    #$88#$8C#$85#$8E';(SMB, PING '#$9A#$99#$98' '#$89#$90#$90#$85#$8B' ,TCP/IP (PRO/1000, PCnet ; Outlink '#$9A
    + #$99#$98#$05#$84#$90#$97#$9A#$84#$0A#$99#$83#$87#$8E' '#$84#$8C#$92#$94
    + #$84#$15'OS/2-0-'#$8C' '#$8D#$89#$80#$81#$84' '#$8D#$89#$8B#$85#$98#$81
    + '`.CD-ROM '#$80#$8C#$8C' ,'#$87#$89#$99#$97#$84' '#$97#$91#$89#$83#$84#$8E
    + ' '#$8C#$92#$94#$85#$89' OS/2-0 '#$8F#$8B#$8E' '#$98#$87#$80#$8C' .'#$81
    + #$99#$87#$8E#$84' '#$8C#$99' '#$87#$89#$99#$97#$84' '#$97#$91#$89#$83#$81
    + ' OS/2-0 '#$9A#$80' '#$84#$90#$89#$97#$9A#$8E' '#$85#$86' '#$9A#$89#$90
    + #$8B#$85#$9A#$9D'.'#$8D#$89#$81#$89#$8B#$98#$85' '#$88#$85#$8E#$98#$94' '#$8D
    + #$89#$98#$87#$85#$81#$85' '#$97#$91#$89#$83#$84' '#$9A#$80' '#$8D#$89#$97
    + #$8C#$87#$8E' '#$8D#$9A#$80' :'#$9A#$8E#$83#$97#$9A#$8E' '#$84#$90,
    #$97#$9A#$84' .'#$8C#$83#$87#$8E#$84' '#$9A#$98#$89#$98#$81' '#$9A#$85#$98
    + #$89#$87#$81#$81#$85' ('#$89#$85#$90#$94#$84' '#$87#$88#$99#$84' '#$8C#$8B
    + ' '#$85#$80' '#$9A#$8E#$89#$89#$97' HPFS '#$9A#$96#$89#$87#$8E') '#$8F#$85
    + #$99#$80#$98#$84' '#$87#$89#$99#$97#$84' '#$97#$91#$89#$83#$81' '#$99#$8E
    + #$9A#$99#$8E' OS/2-0 :'#$84#$8C#$97' '#$84#$90#$97#$9A#$84#$1E'.SATA '#$85
    + #$80' IDE '#$87#$89#$99#$97' '#$97#$91#$89#$83' '#$80#$96#$8E#$90' '#$80
    + #$8C'Q.'#$84#$83#$89#$8C#$99' '#$8C#$8E#$91#$81' '#$85#$98#$87#$81' ,'#$84
    + #$98#$89#$87#$81' '#$9A#$85#$90#$99#$8C' '#$89#$83#$8B' .OK '#$85#$98#$87
    + #$81' ,'#$9A#$85#$90#$85#$8B#$90' '#$8F#$8C#$84#$8C#$99' '#$84#$90#$89#$83
    + #$8E#$84#$85' '#$84#$98#$8E#$85#$87#$84' '#$9A#$85#$98#$89#$87#$81' '#$8D
    + #$80#$0E#$9A#$85#$89#$98#$85#$86#$80' '#$9A#$85#$98#$83#$82#$84#$05#$9A
    + #$8B#$98#$92#$8E#$12#$9A#$92#$8B' '#$8D#$89#$90#$97#$9A#$85#$8E' '#$8D#$89
    + #$90,
    #$97#$9A#$84'g.'#$84#$98#$89#$96#$89' '#$85#$98#$87#$81#$85' MB-'#$81' '#$8C
    + #$83#$85#$82#$84' '#$9A#$80' '#$85#$83#$89#$8C#$97#$84' ,'#$89#$85#$90#$94
    + ' '#$87#$88#$99' '#$85#$98#$87#$81' ,HPFS '#$9A#$96#$89#$87#$8E' '#$98#$85
    + #$96#$89#$8C' '#$89#$83#$8B' .OS/2-0 '#$8F#$97#$9A#$85#$89' '#$84#$81#$99
    + ' '#$84#$96#$89#$87#$8E#$84' '#$9A#$80' '#$85#$98#$87#$81#$1A'.SATA '#$85
    + #$80' IDE '#$87#$89#$99#$97' '#$97#$91#$89#$83' '#$8F#$89#$80#$05' '#$97
    + #$91#$89#$83#$19#$8C#$83#$85#$82' / '#$8F#$90#$85#$8B' / '#$82#$85#$91' / '#$84
    + #$96#$89#$87#$8E#$0A':(MB) '#$8C#$83#$85#$82#$0D' :'#$9A#$98#$87#$81#$90
    + ' '#$84#$96#$89#$87#$8E#$05' '#$97#$91#$89#$83#$0C':'#$8D#$89#$96#$81#$97
    + ' '#$9A#$8B#$98#$92#$8E#$12':'#$8F#$85#$91#$87#$80' '#$89#$92#$96#$8E#$80
    + ' '#$9A#$89#$85#$85#$9A'(.'#$84#$96#$89#$87#$8E#$81' '#$8D#$89#$90#$85#$9A
    + #$90#$84' '#$8C#$8B' '#$9A#$80' '#$97#$87,
    #$85#$8E' '#$88#$85#$8E#$98#$94#$84' :'#$84#$98#$84#$86#$80'" '#$8F#$90
    + #$85#$8B#$81' '#$84#$90#$97#$9A#$84#$8C' OS/2-0 '#$89#$81#$89#$8B#$98' '#$9A
    + #$80' '#$85#$98#$87#$81#$0A' :'#$99#$98#$83#$90' '#$87#$88#$99#$0A' :'#$8F
    + #$89#$8E#$86' '#$87#$88#$99#$18'.'#$87#$89#$99#$97#$84' '#$97#$91#$89#$83
    + #$8C' '#$8D#$89#$96#$81#$97' '#$98#$89#$81#$92#$8E#$0C'...'#$8F#$89#$9A
    + #$8E#$84#$8C' '#$80#$90#$0B':'#$89#$87#$8B#$85#$90' '#$95#$81#$85#$97#$0D
    + '.'#$84#$8C#$99#$8B#$90' '#$84#$90#$97#$9A#$84#$84#$14'.'#$84#$8E#$8C#$99
    + #$85#$84' OS/2-0 '#$9A#$90#$97#$9A#$84#$0F') '#$85#$97#$9A#$92#$85#$84' '#$8D
    + #$89#$96#$81#$97' 7.:C '#$8F#$90#$85#$8B' '#$84#$89#$84#$9A' % '#$84#$96
    + #$89#$87#$8E#$84' :OS/2-0 '#$9A#$80' '#$9A#$92#$8B' '#$8C#$89#$92#$94#$8E
    + ' '#$87#$89#$99#$97#$84' '#$97#$91#$89#$83#$84'f.'#$9A#$8B#$98#$92#$8E#$84
    + ' '#$9A#$85#$98#$83#$82#$84#$81' '#$8A#$8B' '#$98#$87#$80' ',
    #$9A#$85#$90#$99#$8C' '#$98#$99#$94#$80' '#$9A#$85#$98#$83#$82#$84#$84' '#$98
    + #$80#$99#$85' (%) '#$84#$94#$99#$84' '#$9A#$80' .'#$99#$83#$87#$8E' '#$84
    + #$8C#$92#$94#$84' '#$85#$98#$87#$81#$85' '#$8F#$90#$85#$8B#$84#$8E' CD-ROM-'#$84
    + ' '#$9A#$80' '#$85#$80#$89#$96#$85#$84#$12'.'#$84#$80#$8C#$8E' '#$9A#$85
    + #$96#$89#$87#$8E#$84' '#$9A#$8C#$81#$88#$18'.16 MB '#$9A#$85#$87#$94#$8C
    + ' '#$84#$8B#$89#$98#$96' '#$84#$96#$89#$87#$8E#$13'.'#$97#$91#$89#$83#$8C
    + ' '#$84#$81#$89#$9A#$8B#$81' '#$84#$80#$89#$82#$99#$13'.'#$89#$85#$90#$94
    + ' '#$87#$88#$99' '#$8D#$83#$85#$97' '#$85#$98#$87#$81#$10' '#$84#$96#$89
    + #$87#$8E#$84' '#$9A#$80' '#$97#$85#$87#$8E#$8C#$15'.'#$85#$83#$81#$80#$89
    + ' '#$84#$81#$99' '#$8D#$89#$90#$85#$9A#$90#$84' '#$8C#$8B'W.'#$9A#$85#$96
    + #$89#$87#$8E#$84' '#$9A#$80' '#$99#$83#$87#$8E' '#$85#$98#$96#$85' '#$85
    + #$97#$87#$8E' :OS/2-0 '#$8C#$99' '#$8C#$85#$87#$9A#$80#$84' '#$98#$85#$86
    + #$80#$8C' ',
    '(2 MB) '#$84#$89#$85#$90#$94' '#$9A#$85#$89#$84#$8C' '#$9A#$81#$89#$89
    + #$87' '#$97#$91#$89#$83#$84' '#$9A#$8C#$89#$87#$9A',.'#$89#$85#$90#$94#$84
    + ' '#$87#$88#$99#$81' '#$9A#$87#$80' '#$85#$98#$96' '#$85#$80' (HPFS (07h '#$9A
    + #$96#$89#$87#$8E' '#$85#$98#$87#$81#$13' '#$84#$80#$89#$82#$99') '#$8C#$99
    + #$8B#$90' '#$88#$85#$8E#$98#$94#$84'6.'#$9A#$8E#$83#$97#$9A#$8E' '#$84#$90
    + #$97#$9A#$84#$81' '#$85#$99#$8E#$9A#$99#$84' :'#$8F#$85#$99#$80#$98#$84
    + ' '#$87#$89#$99#$97#$84' '#$97#$91#$89#$83#$81' '#$89#$85#$90#$94' '#$87
    + #$88#$99' '#$8F#$89#$80#$12'.'#$98#$85#$88#$89#$8C#$97#$9A#$81' '#$80#$96
    + #$8E#$90' '#$80#$8C' ".'#$89#$83#$8E' '#$8F#$88#$97' ('#$97#$91#$89#$83
    + #$84' '#$9A#$8C#$89#$87#$9A') '#$8C#$85#$87#$9A#$80#$84' '#$98#$85#$86#$80
    + #$0B'.'#$80#$89#$98#$97' '#$85#$90#$89#$80' '#$12' '#$9A#$80' '#$97#$89
    + #$9A#$92#$84#$8C' '#$8F#$9A#$89#$90' '#$80#$8C#$1A' :'#$84#$81#$89#$9A#$8B
    + #$8E' '#$8F#$82#$85,
    #$8E' '#$85#$80' '#$80#$8C#$8E' '#$97#$91#$89#$83#$84#$1C'.CONFIG.SYS '#$9A
    + #$80' '#$81#$85#$9A#$8B#$8C' '#$8F#$9A#$89#$90' '#$80#$8C#$14#$97#$91#$89
    + #$83#$84' '#$8C#$99' '#$8C#$85#$87#$9A#$80#$84' '#$98#$85#$86#$80#$7F'.CONFIG.SYS '#$95
    + #$81#$85#$97#$81' =SET LANGUAGE-'#$8C' '#$9A#$8B#$94#$85#$84' '#$84#$94
    + #$99#$84' .'#$8D#$89#$96#$87#$84' '#$89#$99#$97#$8E#$81' '#$8D#$89#$90#$9A
    + #$99#$8E' '#$8D#$89#$96#$87' '#$8D#$92' '#$9A#$85#$83#$99' ;'#$8D#$89#$8B
    + #$98#$92#$84' '#$9A#$80' '#$9A#$85#$80#$98#$8C' '#$89#$83#$8B' '#$84#$98
    + #$89#$87#$81' '#$8C#$99' '#$9A#$98#$9A#$85#$8B#$81' '#$85#$80' '#$8C#$8E
    + #$91#$81' '#$85#$98#$87#$81'v.(OS2LDR, OS2KRNL, HPFS.IFS) '#$8C#$85#$87
    + #$9A#$80#$84' '#$98#$85#$86#$80#$8C' '#$8D#$89#$89#$85#$90#$94' '#$8D#$89
    + #$98#$80#$99#$90' '#$97#$91#$89#$83#$84,
    ' '#$8C#$99' '#$8D#$89#$90#$85#$99#$80#$98#$84' MB-'#$84' 07h). 4) '#$9A
    + #$89#$99#$80#$98' HPFS '#$9A#$96#$89#$87#$8E#$81' '#$8F#$97#$9A#$85#$8E
    + ' OS/2-0'#$94'.'#$8D#$89#$96#$81#$97#$84' '#$9A#$98#$89#$8E#$99' '#$8A#$85
    + #$9A' '#$99#$83#$87#$8E' '#$84#$90#$97#$9A#$84' :'#$88#$85#$8E#$98#$94' '#$80
    + #$8C#$8C' .'#$8F#$84#$89#$9A#$99#$8E' '#$84#$8C#$85#$92' Linux; OS/2-0-'#$85
    + ' Windows '#$8D#$92' '#$8D#$89#$96#$81#$97' '#$93#$85#$9A#$89#$99' '#$8C
    + #$92' '#$84#$8C#$97#$8E' OS/2. NTFS '#$8C#$99' '#$8D#$89#$96#$81#$97#$84
    + ' '#$9A#$8B#$98#$92#$8E' ,HPFS '#$80#$89#$84' '#$8C#$83#$87#$8E#$84' '#$9A
    + #$98#$89#$98#$81'".Enter-'#$85' Tab '#$89#$99#$97#$8E#$81' '#$85#$80' '#$98
    + #$81#$8B#$92#$81' '#$85#$99#$8E#$9A#$99#$84'#?'#$81#$99#$87#$8E#$84' '#$9A
    + #$80' '#$99#$83,
    #$87#$8E' '#$8C#$89#$92#$94#$84#$8C#$85' '#$84#$90#$97#$9A#$84#$84#$8E' '#$9A
    + #$80#$96#$8C'&.'#$85#$83#$81#$80#$89' '#$84#$81#$99' '#$8D#$89#$90#$85#$9A
    + #$90#$84' '#$8C#$8B' ?'#$84#$96#$89#$87#$8E#$84' '#$9A#$80' '#$88#$8E#$98
    + #$94#$8C#$13'...'#$8F#$89#$9A#$8E#$84#$8C' '#$80#$90' ,'#$88#$8E#$98#$94
    + #$8E#$03#$C4#$E1#$D5#$07#$B3#$DC#$CA#$E5#$CF#$E8#$BF#$04#$CB#$DA#$D6#$DA
    + #$04#$CC#$DA#$A8#$D7#$13#$D7#$DC#$CF#$DB#$CD#$D1' '#$A8#$C8#$B3#$CF#$C1
    + ' '#$D7#$CC#$CF#$E8#$C3#$C6#$0D#$CC#$DD#$B4#$E8#$CD' '#$D7#$E8#$B3#$E8#$CF
    + #$DC#$C6#$0F#$C4#$E8#$D4#$DB#$C2#$DC#$CD' '#$D7#$E8#$B3#$E8#$CF#$DC#$C6
    + #$13#$A8#$C6#$E8#$C6#$C2' '#$CA#$DB#$BA#$D1#$DC' '#$C8#$E8#$CF#$CA#$A2#$C5
    + #$C6#$0D'PCMCIA '#$D7#$CC#$CF#$E8#$C3#$C6#$0D'CD-ROM '#$D7#$CC#$CF#$E8#$C3
    + #$C6#$07#$C8#$E8#$CF#$DB#$A2#$BD#$CF#$18#$CC#$D1#$E8#$BD#$DC#$CC#$DC#$BF
    + #$DB#$CD#$DA' '#$A8#$C8#$B3#$CF#$C1' '#$D7#$CC#$CF#$E8#$C3#$C6#$13'SCSI '#$AC
    + #$BF#$E2#$C8#$E8#$BD#$CF' '#$D7#$CC#$CF#$E8#$C3,
    #$C6#$13#$D7#$CC#$CF#$E8#$C3#$C6' '#$D7#$E8#$C3#$DA#$C8#$DB#$C2' '#$C6#$D8
    + #$DC#$A2#$13'PS/2 '#$C8#$E7#$A6#$A2#$BD#$DB#$A2#$B5' '#$A8#$C8#$B3#$CF#$C1
    + #$09#$CC#$DA#$A8#$D7' '#$C6#$D8#$DC#$A2#$05#$CF#$A2#$B5#$DC#$C6#$08#$B3
    + #$E5#$A7' '#$C6#$D8#$DC#$A2#$0E#$D7#$CC#$CF#$E8#$C3#$C6' '#$D7#$E8#$C3#$DA
    + #$C8#$DB#$C2#$04#$A4#$C6#$E8#$CD#$16#$B3#$E5#$A7' '#$C8#$E8#$CF#$DB#$A2
    + #$BD#$CF' '#$BA#$DD#$BF#$E9#$DA' '#$C6#$D8#$DC#$A2#$0B#$D7#$E8#$D4#$C2#$A3
    + ' '#$C8#$D8#$B8#$DA#$C6#$0E'OS/2-0 '#$D7#$E8#$C3#$DA#$C8#$C6#$DA#$04#$C8
    + #$DC#$B9#$E1#$06#$D7#$D8#$DA#$CD#$C2#$DA#$09#$D4#$DB#$D7#$E8#$C2#$DA#$CF
    + #$DB#$C2#$08#$B4#$DA#$D1#$DC' '#$BA#$B5#$D8#$09#$CA#$DE#$BD' '#$CD#$E5#$B5
    + #$E8#$CD#$09#$CF#$C4#$E8#$C4' '#$B3#$CF#$E1#$A2#$09#$D7#$E8#$D4#$DA#$B5
    + #$C2' '#$D8#$E2#$0E#$D7#$DB#$D7#$E8#$BD#$CC' '#$D4#$DB#$C6#$E8#$CD#$DA#$D7
    + #$15#$D8#$DA#$CF#$E8#$BF' '#$BF#$DB#$D7#$E8#$B3' '#$B3#$DA' '#$D4#$DB#$CB
    + #$DA#$BA#$C6#$08#$C9#$E9#$E7#$CF#$E8#$CC#$E2#$BD#$0C#$B6#$BD#$B3#$E5#$A2
    + ' '#$B3#$DA' '#$B8,
    #$CD#$C6#$15#$C9#$E9#$DA#$A6#$D1#$E5#$A2' '#$B3#$DA' '#$D7#$E8#$C3#$DA#$C6
    + #$DA#$A2#$C2#$CF#$C1#$10#$D7#$E8#$C3#$DA#$C8#$C6#$DA' '#$C8#$DE#$CF#$DC
    + ' '#$D8#$DD#$A7#$0C#$A5#$D7#$DA#$C6' '#$D7#$E8#$C3#$DA#$C8#$C6#$DA#$0D#$A8
    + #$C6#$E8#$C6#$C2' '#$D7#$E8#$C3#$DA#$C8#$C6#$DA#$0B#$CA#$DA#$D8#$CF' '#$C6
    + #$DB#$B3#$D1#$E1#$A2#$05#$CA#$C6#$DA#$AC#$A1#$05#$D8#$BD#$DA#$AC#$A1#$19
    + #$A6#$D7' '#$D4#$DB#$CB#$DA#$BA#$C6' '#$C8#$CF' '#$D7#$E8#$C3#$DA#$C8#$DB
    + #$C2' '#$B3#$CF#$E1#$A2#$0A#$A4#$B5#$D1#$DC' '#$BF#$DB#$D7#$E8#$B3'*HPFS - '#$A8
    + #$B8#$E8#$B8' '#$B3#$E8#$D6#$CC#$C2#$DA' '#$C9#$E9#$DA#$A6#$D1' '#$D7#$DB
    + #$D7#$E8#$BD#$CC' ('#$A4#$C6#$DD#$D5#$A2#$D7#$DB#$C2').NTFS - Windows '#$B1
    + #$CF' Linux '#$B3#$E1' '#$D7#$DA#$C3' '#$D7#$DA#$BB#$DA' (NTFS.IFS)5FAT32 - '#$D8
    + #$CF' '#$BA#$B5#$D8' '#$C8#$BE#$C6#$DC#$CD': DOS, Windows',
    ', Linux (FAT32.IFS)8'#$C9#$E9#$E7#$CF#$E8#$CC#$E2#$BD' '#$C6' '#$B3#$CF
    + #$E1#$A2': '#$CC#$E6#$BA#$DE#$C4#$DA' '#$C9#$E9#$DA#$A6#$D1#$E1#$A2' '#$CF
    + #$B4#$E1#$A2' (HPFS, NTFS, FAT32)'#$0D#$C9#$E9#$E7#$CF#$E8#$CC#$E2#$BD' '#$B3
    + #$CF#$E1#$A2'"'#$CC#$DE#$D1' '#$D7#$DB#$D7#$E8#$BD#$CC' '#$B1#$CF' Presentation Manager'#39
    + #$BF#$E1#$D7#$E8#$B3#$BD#$E7#$C8' (Workplace Shell) '#$B1#$CF' LaunchPad$'#$A8
    + #$C8#$CD#$E5#$B5#$DB#$C2#$DA#$AC#$A1' (ATTRIB, XCOPY, EDLIN...)'#39#$D1
    + #$DA#$A6#$CA#$E8#$CF#$E1#$CF#$DC' '#$C8#$CF#$DC#$B3#$E8#$D6#$C1' '#$C8#$E8
    + #$CF#$E5#$B5#$E8#$CF#$DA#$CC' (TEST*.EXE)'#$1D#$CC#$E1#$CC#$E5#$CF#$DC' '#$CC
    + #$E1#$A2' ',
    #$A5#$CB#$DA#$D7#$DC' '#$BF#$DB#$D7#$E8#$B3' (4 MB)<'#$B4#$E1#$D1' '#$B1
    + #$CF' '#$CC#$C6#$E5#$CF#$A2#$BA#$C6' (Klondike, '#$D5#$C2#$CF#$A2#$BA', Astromancie, Onirologie...)<'#$CC
    + #$D1#$E8#$BD#$DC#$CC#$DC#$BF#$DB#$CD#$DA' ('#$BF#$DB#$BA#$DB#$BD#$D1' '#$C5
    + #$E8#$D4#$C6#$DB', MP3 '#$C8#$E8#$D1#$E1#$CD#$CF', Notator, '#$D7#$DA#$A8
    + #$A2#$BF' '#$B3#$DA#$CF#$E8#$BF')DTCP/IP '#$C6#$E1#$BD#$D4#$CF#$E8#$B3' (PRO/1000, PCnet ; Outlink, SMB '#$C6
    + #$E1#$BD#$D4#$CF#$E8#$B3' '#$BF#$E8#$CF#$DA#$A6#$D4', PING)'#$0C#$D7#$E8
    + #$C3#$DA#$C8#$DB#$C2' '#$B3#$CF#$E1#$A2#$0E#$C8#$DD#$C6#$A3' '#$A5#$CF#$A2
    + #$CB' '#$B3#$CF#$E1#$A2#$19'OS/2-0 '#$CC#$E1#$A2' '#$A5#$C8#$B3#$DA' ',
    #$D7#$E8#$D4#$DA#$B5#$C2' '#$D8#$E2'{'#$CD#$D8' '#$C8#$E8#$CF#$E5#$B5#$E8
    + #$CF#$DA#$CC' OS/2-0 '#$B3#$E5' '#$B3#$A2#$C8#$E8#$CD#$DE#$BD#$CF' '#$B3
    + #$DC' '#$D8#$DA#$CF#$E8#$BF' '#$BF#$DB#$D7#$E8#$B3' '#$C8#$CF' '#$D7#$E8
    + #$C3#$DA#$C8#$DB#$C2' '#$B3#$CF#$C2#$DA' '#$D8#$E2#$EA' '#$A6#$D7#$B3#$E1
    + ' '#$CA#$DA#$C4' OS/2-0 '#$CA#$DB#$C6#$DA' CD-ROM '#$B3#$E1' '#$D8#$DA#$CF
    + #$E8#$BF' '#$BF#$DB#$D7#$E8#$B3' '#$D7#$E1' '#$D5#$DD#$CF#$DE' '#$D8#$E5
    + #$B5#$DA#$EA#$AF#$A5#$D7#$DA#$C6' '#$D7#$E8#$C3#$DA#$C8#$C6#$DA': OS/2-0 '#$C8
    + #$D8#$D1#$DC' '#$D8#$DA#$CF#$E8#$BF' '#$BF#$DB#$D7#$E8#$B3' ('#$CC#$E6#$BA
    + #$DE#$C4#$DA' HPFS '#$D4#$DB#$CB#$DA#$BA#$C6' '#$CD#$DA' '#$D7#$DA#$CF#$DC
    + ' '#$B4#$DA#$D1#$DC' '#$BA#$B5#$D8') '#$B1#$CF' '#$BF#$DB#$C9#$E9#$E7#$D1
    + #$E8#$BD' '#$D4#$DB#$B3#$D1#$E8#$C8' '#$D1#$E1#$C2#$DA' '#$D8#$E2#$EA' '#$A8
    + #$C6#$E8#$C6#$C2' '#$D7#$E8#$C3#$DA#$C8#$C6#$DA': '#$A5,
    #$C8' '#$BF#$DB#$D7#$E8#$B3' '#$B3#$DA' '#$D4#$DB#$CB#$DA#$BA#$C6' '#$B3
    + #$CF#$C2#$E1' '#$D8#$E2#$A2' '#$B1#$CF' '#$C9#$E9#$E7#$CF#$E8#$CC#$E2#$BD
    + ' '#$D4' '#$B6#$BD#$B3' '#$B8#$DD#$C6#$C2#$E1' '#$D8#$E2#$A2#$EA'&'#$B3
    + #$E5#$A7' IDE '#$CD#$DA' SATA '#$D8#$DA#$CF#$E8#$BF' '#$BF#$DB#$D7#$E8#$B3
    + ' '#$C6#$D8#$DC#$A2' '#$CC#$DB#$D1#$DC#$EA'q'#$CD#$C4#$DB' '#$C6#$DC#$B8
    + #$E1' '#$C4#$DB#$AC' '#$D8#$DA#$CF#$E8#$BF#$D4#$E1#$CD#$CF' '#$B1#$CF' '#$C4
    + #$E1#$D5' '#$B3#$E1' '#$D4#$DB#$B3#$D1#$E8#$C8' '#$D7#$D8#$DC' '#$D8#$E2
    + #$A2', '#$C2#$E5' OK '#$B8#$DD#$C6#$E1#$A2#$EA' '#$B3#$DB#$D7#$DC' '#$D4
    + #$DB#$B3#$D1#$E8#$C8' '#$B3#$E5' '#$CA#$C4#$D1#$C6#$E1' '#$B3#$E1' '#$D1
    + #$DB#$AC' '#$A8#$D7#$B3#$E1' '#$C8#$DA#$D7' '#$B3#$DA' '#$A5#$A6#$B3#$C6
    + ' '#$B8#$DD#$C6#$E1#$A2#$EA#$10#$B3#$E8#$D6#$E1#$C2#$E8#$CF#$DC#$CD' '#$D7
    + #$E1#$BD#$DB#$A2#$B5#$06#$D7#$DB#$D7#$E8#$BD#$CC#$11#$A4#$CB#$DC' '#$D7
    + #$E8#$C3#$DA#$C8#$DB#$C2' '#$A8#$C8#$B3#$CF#$C1'v'#$D4#$D8' ',
    #$D4#$DB#$CB#$DA#$BA#$C6' '#$B8#$DD#$C6#$E1#$A2' '#$BA#$DB#$D7' '#$C8#$CF
    + ' OS/2-0 '#$D7#$E8#$C3#$DA#$C8#$DB#$C2' '#$D8#$E5#$B5#$DA#$EA' HPFS '#$D4
    + #$DB#$CB#$DA#$BA#$C6' '#$CA#$C6#$DA#$C6#$E1' '#$B3#$E1' '#$D1#$DB#$AC' '#$B4
    + #$DA#$D1#$DC' '#$BA#$B5#$D8' '#$B8#$DD#$C6#$E1#$A2', '#$A5#$B3#$DA#$CF' MB '#$CC
    + #$E1#$A2' '#$D1#$DB#$B4#$E1#$A2' '#$B1#$CF' '#$CA#$C6#$DA#$AC#$A1' '#$B8
    + #$DD#$C6#$E1#$A2#$EA'!'#$B3#$E5#$A7' IDE '#$CD#$DA' SATA '#$D8#$DA#$CF#$E8
    + #$BF' '#$BF#$DB#$D7#$E8#$B3' '#$C6#$D8#$DC#$A2#$EA#$06#$BF#$DB#$D7#$E8#$B3
    + ' '#$1F#$D4#$DB#$CB#$DA#$BA#$C6' / '#$C8#$E8#$CF#$B3#$DA#$CF' / '#$BF#$E8
    + #$CF#$DA#$A6#$D4' / '#$A5#$B3#$DA#$CF#$0A#$A5#$B3#$DA#$CF' (MB):'#$11#$B8
    + #$DD#$C6#$DA' '#$B5#$CD#$DA' '#$D4#$DB#$CB#$DA#$BA#$C6': '#$06#$BF#$DB#$D7
    + #$E8#$B3' '#$0D#$C9#$E9#$DA#$A6#$D1' '#$D7#$DB#$D7#$E8#$BD#$CC':'#$0D#$D4
    + #$E7#$D1#$E8#$CD#$DE#$CC' '#$D1#$E1#$CA#$D1'::'#$B8,
    #$E1#$C2#$DA#$D4#$C6#$DC': '#$C9#$E9#$E7#$CF#$E8#$CC#$E2#$BD' '#$B3#$CF
    + #$C6#$E1' '#$D7#$E1' '#$D4#$DB#$CB#$DA#$BA#$C6' '#$B3#$DA' '#$D7#$DA#$CF
    + #$DA' '#$BF#$E1#$BD#$DA' '#$CC#$DB#$BD' '#$BA#$DA#$C2#$DA' '#$D8#$E2#$EA
    + '6'#$A6#$D7' '#$BF#$E8#$CF#$DA#$A6#$D4' '#$C8#$CF' '#$D7#$E8#$C3#$DA#$C8
    + #$DB#$C2' '#$B3#$CF#$C6#$E1' '#$B3#$E1' '#$D1#$DB#$AC' OS/2-0 '#$B3#$E1
    + ' '#$B6#$BD#$B3' '#$B8#$DD#$C6#$E1#$A2': '#$0C#$A5#$D4#$D5#$E8#$CD#$B3' '#$BA
    + #$B5#$D8': '#$0C#$A8#$C8#$D1#$CA#$E8#$C5' '#$BA#$B5#$D8': '#39#$C9#$E9#$DA
    + #$A6#$D1#$E1#$A2' '#$D8#$DA#$CF#$E8#$BF' '#$BF#$DB#$D7#$E8#$B3' '#$C8#$CF
    + ' '#$CB#$E1#$BA#$DC' '#$BA#$DA' '#$CF#$D8#$DC' '#$D8#$E2#$A2#$EA#$17#$B3
    + #$DF#$C8#$CD#$DA' '#$C8#$E8#$CF#$C2#$DC#$B3#$E8#$D6#$DA' '#$B3#$CF#$E1#$A2
    + '...'#$0E#$D4#$CF#$E8#$C2#$CC#$DA#$C6' '#$C9#$E9#$DA#$A6#$D1':'#$11#$D7
    + #$E8#$C3#$DA#$C8#$C6#$DA' '#$D4#$DB#$C9#$D1' '#$CF#$D8#$DC#$EA#$1B'OS/2-0 '#$B3
    + #$DC' '#$D7#$E8#$C3#$DA#$C8#$C6#$DA' ',
    #$C8#$DE#$CF#$DC' '#$D8#$DD#$A7#$EA#$14' '#$C9#$E9#$DA#$A6#$D1#$E1#$A2' '#$B3
    + #$E7#$C8#$DC' '#$D8#$DD#$A7#$A2' (<'#$D8#$DA#$CF#$E8#$BF' '#$BF#$DB#$D7
    + #$E8#$B3' '#$A4#$CA' OS/2-0 '#$D5#$DD#$CF#$DE' '#$B3#$CF#$C2#$DC' '#$D8
    + #$E2': '#$D4#$DB#$CB#$DA#$BA#$C6' % '#$BF#$E8#$CF#$DA#$A6#$D4' C: '#$D8
    + #$E5#$B5#$DA#$EA'u'#$BF#$E8#$CF#$DA#$A6#$D4' '#$D7#$E1' CD-ROM '#$C6#$DB
    + #$B3#$DA#$D1#$E1#$A2' '#$B1#$CF' '#$C8#$DD#$C6#$A3' '#$A5#$CF#$A2#$CB' '#$B3
    + #$CF#$E1#$A2' '#$B8#$DD#$C6#$E1#$A2#$EA' '#$CB#$DA#$D6#$DA' (%) '#$B1#$CF
    + ' '#$A4#$C6#$E8#$CD' '#$D7#$E1#$BD#$DB#$A2#$B5' '#$CA#$DA#$C4' '#$CC#$E1
    + #$A2' '#$D7#$DB#$D7#$E8#$BD#$CC' '#$D7#$E1#$BD#$DB#$A2#$B5' '#$CC#$E1#$A2
    + ' '#$CA#$C4#$D1#$DC' '#$BA#$DA' '#$D7#$B3#$C2#$DC' '#$D8#$E2#$A2#$EA#$19
    + #$D4#$DB#$CB#$DA#$BA#$C6' '#$C2#$DA#$D1#$DB#$B3#$DA' '#$CB#$CF#$DC' '#$D8
    + #$DD#$A7' '#$D8#$E2#$EA#$1F#$D4#$DB#$CB#$DA#$BA#$C6' '#$B3#$E5' '#$B3#$CC
    + ' '#$D7#$E1' '#$B3#$CC,
    ' 16 MB '#$B8#$DA#$D8#$DB#$AC#$EA#$1A#$BF#$DB#$D7#$E8#$B3' '#$C8#$CF' '#$D1
    + #$DB#$B4#$C6#$E1' '#$CC#$E1#$A2' '#$C2#$E8#$CF#$DD#$BD#$DB#$EA#$14#$C8#$D8
    + #$D1#$E1' '#$B4#$DA#$D1#$DC' '#$BA#$B5#$D8' '#$B8#$DD#$C6#$E1#$A2#$EA#$0E
    + #$D4#$DB#$CB#$DA#$BA#$C6' '#$D8#$BD#$DA#$AC#$A1': '#$1D#$A6#$D7#$B3#$DA
    + ' '#$D7#$DA#$CF#$DA' '#$BF#$E1#$BD#$DA' '#$C6#$D6#$E8#$BD' '#$D8#$E5' '#$BA
    + #$DA#$AC#$B5#$DA#$EA']OS/2-0 '#$B3#$E1' '#$CA#$DE#$BD' '#$B3#$E8#$D6#$E1
    + #$C2#$E8#$CF' '#$B3#$E1' '#$D1#$DB#$AC' '#$BF#$DB#$D7#$E8#$B3' '#$B3#$DA
    + ' '#$A5#$CF#$A2#$CB' (2 MB) '#$B4#$DA#$D1#$DC' '#$D8#$E5#$C6#$DA' '#$B8
    + #$DA#$D8#$DB#$AC': '#$D4#$DB#$CB#$DA#$BA#$C6' '#$D8#$BD#$DA#$B3#$CF' '#$C9
    + #$DB#$CF' '#$D7#$E1' '#$CA#$C6#$DA#$AC#$A1#$EA'1HPFS '#$D4#$DB#$CB#$DA#$BA
    + #$C6' (07h) '#$B8#$DD#$C6#$E1#$A2' '#$CD#$DA' '#$B4#$DA#$D1#$DC' '#$BA#$B5
    + #$D8' '#$CC#$E1#$A2' '#$AC#$B3' '#$CA#$C6#$DA#$AC#$A1#$EA#$1A#$C9#$E9#$E7,
    #$CF#$E8#$CC#$E2#$BD' '#$D4#$DB#$C9#$D1' '#$CF#$D8#$DA' ('#$C2#$E8#$CF#$DD
    + #$BD#$DB' B'#$C8#$D8#$D1#$DC' '#$D8#$DA#$CF#$E8#$BF' '#$BF#$DB#$D7#$E8#$B3
    + ' '#$C8#$CF' '#$B4#$DA#$D1#$DC' '#$BA#$B5#$D8' '#$C6#$D8#$DC#$A2' '#$D8
    + #$E2': '#$A8#$C6#$E8#$C6#$C2' '#$D7#$E8#$C3#$DA#$C8#$C6#$DA' '#$B3#$DA' '#$A8
    + #$C8#$CD#$E5#$B5' '#$B3#$CF#$E1#$A2#$EA#$15' CD-ROM '#$C8#$CF' '#$C6#$D8
    + #$DC#$A2' '#$CC#$DB#$D1#$DA#$EA')'#$CA#$DE#$BD' '#$B3#$E8#$D6#$E1#$C2#$E8
    + #$CF' ('#$BF#$DB#$D7#$E8#$B3' '#$B3#$DA' '#$A5#$CF#$A2#$CB') '#$CA#$D8#$DD
    + #$C2' '#$B9#$E5#$BD#$DA' '#$D8#$E2#$EA#$13' '#$C8#$C0#$E9#$DA' '#$C6#$D8
    + #$DC#$A2' '#$BA#$DA' '#$D7#$B3#$C2#$DA#$EA#$12#$B3#$E7#$C8#$DC' '#$C6#$D8
    + #$DC#$A2' '#$D8#$E5' '#$D7#$B3#$DA': %'#$BF#$DB#$D7#$E8#$B3' '#$CB#$CF#$DC
    + ' '#$D8#$E2' '#$CD#$DA' '#$D1#$E1#$B4#$C6' '#$D7#$E1' '#$D7#$DD#$CF#$B3
    + #$E8#$D6#$DB#$C2' '#$D8#$E2': '#$1C'CONFIG.SYS '#$C6#$D8#$DC#$A2' '#$D1
    + #$DB#$B4#$DA' '#$BA,
    #$DA' '#$D7#$B3#$DA#$EA#$14#$BF#$DB#$D7#$E8#$B3' '#$B3#$DA' '#$CA#$DE#$BD
    + ' '#$B3#$E8#$D6#$E1#$C2#$E8#$CF#$8F#$CC#$DA#$C6' '#$C4#$E1#$B4#$C6#$E1' '#$B3
    + #$E1' '#$D1#$DB#$AC' '#$B3#$DB#$D7#$DC' '#$D4#$DB#$B3#$D1#$E8#$C8' '#$B3
    + #$DA' '#$A5#$A6#$B3#$C6' '#$CD#$DA' '#$D5#$DC#$CF#$E8#$D6#$B3' '#$B8#$DD
    + #$C6#$E1#$A2'; '#$C2#$DC#$CF' '#$D4#$DA#$D1#$E1' '#$B3#$E8#$D6#$E1#$C2#$E8
    + #$CF' '#$C2#$DC#$CF' '#$B3#$DD#$A2#$BA#$DB#$CD#$E5#$A2' '#$D7#$E1' '#$CA
    + #$C4#$D1#$C2#$E1' '#$D8#$E2#$A2#$EA' '#$CB#$DA#$D6#$DA' CONFIG.SYS '#$CC
    + #$E1#$A2' SET LANGUAGE= '#$CA#$C6' '#$BA#$DA#$C2#$DC' '#$D8#$E2#$EA#$89
    + 'OS/2-0 '#$AC#$B3' '#$C8#$E8#$CF#$DA#$C3#$CC#$DB#$B3' HPFS '#$D4#$DB#$CB
    + #$DA#$BA#$C6' (07h) '#$C8#$CF' '#$D7#$E8#$C3#$DA#$C8#$DB#$C2' '#$D8#$E5
    + #$C2#$DA' '#$D8#$E2#$EA' '#$BF#$DB#$D7#$E8#$B3' '#$B3#$E1' '#$C8#$D8#$D1
    + #$E1' 4 MB '#$CA#$DE#$BD' '#$B3#$E8,
    #$D6#$E1#$C2#$E8#$CF' '#$B3#$E1' '#$D1#$DB#$AC' '#$B4#$DA#$D1#$DC' '#$CF
    + #$D8#$C2#$E1' '#$D8#$E2#$A2' (OS2LDR, OS2KRNL, HPFS.IFS)'#$EA#$A9#$BF#$DB
    + #$C9#$E9#$E7#$D1#$E8#$BD' HPFS '#$D8#$E2', OS/2 '#$B3#$DA' '#$C9#$E9#$DA
    + #$A6#$D1' '#$D7#$DB#$D7#$E8#$BD#$CC#$EA' NTFS '#$D7#$E1' Windows '#$B1#$CF
    + ' Linux '#$B3#$E1' '#$D7#$DA#$C3' '#$C9#$E9#$DA#$A6#$D1#$E1#$A2' '#$CA#$DA
    + #$A1#$BD#$C6#$DA' '#$A5#$D7#$DA#$C6' '#$D8#$E2'; OS/2-0 '#$C4#$E5#$C6#$E5
    + #$A2' '#$D7#$E1' '#$D5#$DD#$CF#$DE' '#$D8#$E5#$C2#$DA' '#$D8#$E2#$EA' '#$C9
    + #$E9#$E7#$CF#$E8#$CC#$E2#$BD' '#$C6' '#$B3#$CF#$E1#$A2': '#$C9#$E9#$DA#$A6
    + #$D1#$E1#$A2' '#$CF#$B4#$B3#$CF' '#$C8#$DD#$C6#$A3' '#$D7#$E8#$C3#$DA#$C8
    + #$C6#$DA#$EA','#$CC#$DA#$A8#$D7' '#$CD#$DA' Tab '#$B1#$CF' Enter '#$B3#$DD
    + #$A2#$BA#$DB#$CD#$E5,
    #$A2' '#$B3#$DA' '#$A8#$C8#$CD#$E5#$B5' '#$B3#$CF#$E1#$A2#$EA'/'#$D7#$E8
    + #$C3#$DA#$C8#$C6#$DA' '#$D7#$E1' '#$CA#$DA#$D8#$CF' '#$C6#$DB#$B3#$D1#$B3
    + #$CF' '#$B3#$A2#$C8#$E8#$CD#$DE#$BD#$CF' '#$C8#$DD#$C6#$A3' '#$A5#$CF#$A2
    + #$CB' '#$B3#$CF#$E1#$A2'?3'#$D4#$DB#$CB#$DA#$BA#$C6' '#$C9#$E9#$E7#$CF#$E8
    + #$CC#$E2#$BD' '#$B3#$CF#$E1#$A2'? '#$A6#$D7#$B3#$DA' '#$D7#$DA#$CF#$DA' '#$BF
    + #$E1#$BD#$DA' '#$C6#$D6#$E8#$BD' '#$D8#$E5' '#$BA#$DA#$AC#$B5#$DA#$EA'+'#$C9
    + #$E9#$E7#$CF#$E8#$CC#$E2#$BD' '#$D8#$E5' '#$CF#$D8#$DA' '#$D8#$E2', '#$B3
    + #$DF#$C8#$CD#$DA' '#$C8#$E8#$CF#$C2#$DC#$B3#$E8#$D6#$DA' '#$B3#$CF#$E1#$A2
    + '...'#$06'Orsz'#$A0'g'#$0C'Billenty'#$FB'zet'#$05'Nyelv'#$04'Eg'#$82'r'#$19
    + 'Soros eszk'#$94'z'#$94'k t'#$A0'mogat'#$A0'sa'#$13'Els'#$8B'dleges k'#$82
    + 'perny'#$8B#$13'M'#$A0'sodlagos k'#$82'per',
    'ny'#$8B#$1A'Fejlett energiagazd'#$A0'lkod'#$A0's'#$10'PCMCIA-t'#$A0'mogat'#$A0
    + 's'#$10'CD-ROM-t'#$A0'mogat'#$A0's'#$08'Nyomtat'#$A2#$1F'Multim'#$82'di'#$A0
    + 's eszk'#$94'z'#$94'k t'#$A0'mogat'#$A0'sa'#$18'SCSI-csatol'#$A2'k t'#$A0
    + 'mogat'#$A0'sa'#$19'T'#$A0'mogat'#$A0's nincs telep'#$A1'tve'#$11'PS/2 mutat'#$A2
    + 'eszk'#$94'z'#$0A'Nincs eg'#$82'r'#$06'sz'#$A1'nes'#$05'Nincs'#$13'T'#$A0
    + 'mogat'#$A0's telep'#$A1'tve'#$05'Egy'#$82'b'#$1E'Nincs csatlakoztatott nyomtat',
    #$A2#$16'Automatikus felismer'#$82's'#$14'Az OS/2-0 telep'#$A1't'#$82'se'#$06
    + 'Vissza'#$04'S'#$A3'g'#$A2#$0D'Kiterjesztett'#$0E'Szabad ter'#$81'let'#$09
    + 'ind'#$A1'that'#$A2#$05'M'#$82'gse'#$0A#$9A'dv'#$94'z'#$94'lj'#$81'k'#$11
    + 'Rendszerbe'#$A0'll'#$A1't'#$A0's'#$1B'A merevlemez particion'#$A0'l'#$A0
    + 'sa'#$08'Form'#$A0'z'#$A0's'#$17#$99'sszetev'#$8B'k kiv'#$A0'laszt'#$A0
    + 'sa'#$0F'F'#$A0'jlok '#$A0'tvitele'#$18'A telep'#$A1't'#$82's befejez'#$8B
    + 'd'#$94'tt'#$12'Egyszer'#$FB' telep'#$A1't'#$82's'#$13'S',
    'peci'#$A0'lis telep'#$A1't'#$82's'#$07'Kil'#$82'p'#$82's'#$0A'L'#$82'trehoz'#$A0
    + 's'#$06'T'#$94'rl'#$82's'#$1B'Telep'#$A1't'#$82's erre a part'#$A1'ci'#$A2
    + 'ra'#$0F'K'#$94'vetkez'#$8B' lemez1HPFS - nagy teljes'#$A1'tm'#$82'ny'#$FB
    + ' f'#$A0'jlrendszer (aj'#$A0'nlott)3NTFS - k'#$94'z'#$94's a Windowszal '#$82
    + 's a Linuxszal (NTFS.IFS)<FAT32 - mindenhol olvashat'#$A2': DOS, Windows, Linux (FAT32.IFS)@Ni',
    'ncs form'#$A0'z'#$A0's: a megl'#$82'v'#$8B' f'#$A0'jlok megmaradnak (HPFS, NTFS, FAT32)'#$08
    + 'Form'#$A0'z'#$A0's$Alaprendszer '#$82's Presentation Manager%Asztal (Workplace Shell) '#$82
    + 's LaunchPad(Seg'#$82'dprogramok (ATTRIB, XCOPY, EDLIN...)&K'#$94'nyvt'#$A0
    + 'rtesztel'#$8B' programok (TEST*.EXE)#Virtu'#$A0'lis lemez a mem'#$A2'ri'#$A0
    + 'ba',
    'n (4 MB)BJ'#$A0't'#$82'kok '#$82's sz'#$A2'rakoz'#$A0's (Klondike, Sakk, Astromancie, Onirologie...)?Multim'#$82
    + 'dia (Digit'#$A0'lis hang, MP3-lej'#$A0'tsz'#$A2', Notator, hangk'#$A0'rty'#$A0
    + 'k)HTCP/IP-h'#$A0'l'#$A2'zat (PRO/1000, PCnet ; Outlink, SMB-h'#$A0'l'#$A2
    + 'zati meghajt'#$A2'k, PING)'#$09'Telep'#$A1't'#$82's'#$0B#$E9'jraind'#$A1
    + 't'#$A0's'#$11#$9A'dv'#$94'zli az OS/2-0tE',
    'z a program telep'#$A1'ti az OS/2-0-t a sz'#$A0'm'#$A1't'#$A2'g'#$82'p merevlemez'#$82
    + 're. Ezut'#$A0'n az OS/2-0 a merevlemezr'#$8B'l indul, CD-ROM n'#$82'lk'#$81
    + 'l.'#$F3'Egyszer'#$FB' telep'#$A1't'#$82's: az OS/2-0 az els'#$8B' merevlemezt haszn'#$A0
    + 'lja (megl'#$82'v'#$8B' HPFS-part'#$A1'ci'#$A2' vagy az '#$94'sszes szabad ter'#$81
    + 'let) '#$82's az alap'#$82'rtelmezett be',
    #$A0'll'#$A1't'#$A0'sokat. Speci'#$A0'lis telep'#$A1't'#$82's: '#$94'n particion'#$A0
    + 'lja a lemezt, '#$82's v'#$A0'lasztja a form'#$A0'z'#$A0'st '#$82's az '#$94
    + 'sszetev'#$8B'ket.'#39'Nem tal'#$A0'lhat'#$A2' IDE vagy SATA merevlemez.'#$87
    + 'Ha az al'#$A0'bbi hardver- '#$82's orsz'#$A0'gbe'#$A0'll'#$A1't'#$A0'sok helyesek, v'#$A0
    + 'lassza az OK gombot. Egy be'#$A0'll'#$A1't'#$A0's m'#$A2'dos'#$A1't'#$A0
    + 's'#$A0'hoz v'#$A0'la',
    'ssza a mellette l'#$82'v'#$8B' ikont.'#$14'Ter'#$81'leti be'#$A0'll'#$A1
    + 't'#$A0'sok'#$08'Rendszer'#$1C'Jelenleg telep'#$A1'tett eszk'#$94'z'#$94
    + 'k'#$A7'V'#$A0'lassza ki a part'#$A1'ci'#$A2't, amelyre az OS/2-0 telep'#$81
    + 'l. HPFS-part'#$A1'ci'#$A2' l'#$82'trehoz'#$A0's'#$A0'hoz v'#$A0'lasszon szabad ter'#$81
    + 'letet, '#$A1'rja be a m'#$82'retet MB-ban, '#$82's v'#$A0'lassza a L'#$82
    + 'trehoz'#$A0's gombot.',
    #$1F'Nincs IDE vagy SATA merevlemez.'#$06'Lemez #Part'#$A1'ci'#$A2' / t'#$A1
    + 'pus / meghajt'#$A2' / m'#$82'ret'#$0B'M'#$82'ret (MB):'#$17'Kiv'#$A0'lasztott part'#$A1
    + 'ci'#$A2': '#$06'lemez '#$0D'F'#$A0'jlrendszer:'#$0B'K'#$94'tetc'#$A1'mke:4Figyelem: a form'#$A0
    + 'z'#$A0's a part'#$A1'ci'#$A2' '#$94'sszes adat'#$A0't t'#$94'rli.9V'#$A0
    + 'lassza ki a telep'#$A1'tend'#$8B' OS/2-0-'#$94'sszetev'#$8B'ket, meghajt'#$A2
    + ':',
    ' '#$10'Sz'#$81'ks'#$82'ges hely: '#$0D'Szabad hely: '#$1F'F'#$A0'jlok '#$A0
    + 'tvitele a merevlemezre.'#$10'K'#$82'rem, v'#$A0'rjon...'#$0E'Aktu'#$A0
    + 'lis f'#$A0'jl:'#$17'A telep'#$A1't'#$82's sikertelen."Az OS/2-0 telep'#$A1
    + 't'#$82'se befejez'#$8B'd'#$94'tt.'#$11' f'#$A0'jl '#$A0'tm'#$A0'solva (JA merevlemez most az OS/2-0-t ind'#$A1
    + 'tja: a(z) % part'#$A1'ci'#$A2' lesz a C: meghajt'#$A2'.'#$94'Vegye',
    ' ki a CD-ROM-ot a meghajt'#$A2'b'#$A2'l, '#$82's v'#$A0'lassza az '#$E9
    + 'jraind'#$A1't'#$A0's gombot. A nyelv (%) '#$82's a t'#$94'bbi be'#$A0'll'#$A1
    + 't'#$A0's k'#$82's'#$8B'bb a Rendszerbe'#$A0'll'#$A1't'#$A0'sokban m'#$A2
    + 'dos'#$A1'that'#$A2'.'#$1A'A part'#$A1'ci'#$A2's t'#$A0'bla megtelt.$Egy part'#$A1
    + 'ci'#$A2'hoz legal'#$A0'bb 16 MB kell.'#$10'Lemez'#$A1'r'#$A0'si hiba.#El'#$8B
    + 'sz'#$94'r v'#$A0'lasszon szabad ter'#$81,
    'letet.'#$13'T'#$94'rli a part'#$A1'ci'#$A2't: '#$14'Minden adata elv'#$82
    + 'sz.'#$83'A lemez elej'#$82'nek (2 MB) szabadnak kell lennie az OS/2-0 rendszerind'#$A1
    + 't'#$A2' ter'#$81'lete sz'#$A0'm'#$A0'ra: t'#$94'r'#$94'lje '#$82's hozza l'#$82
    + 'tre '#$A3'jra a part'#$A1'ci'#$A2'kat.KV'#$A0'lasszon HPFS-part'#$A1'ci'#$A2
    + 't (07h), vagy hozzon l'#$82'tre egyet a szabad ter'#$81'leten',
    '.'#$1D'A form'#$A0'z'#$A0's sikertelen (hiba: LNincs szabad ter'#$81'let az els'#$8B
    + ' merevlemezen: haszn'#$A0'lja a speci'#$A0'lis telep'#$A1't'#$82'st.'#$1B
    + ' nem tal'#$A0'lhat'#$A2' a CD-ROM-on.3A rendszerind'#$A1't'#$A2' ter'#$81
    + 'let (a lemez eleje) t'#$A3'l kicsi.'#$0F' nem olvashat'#$A2'.'#$0F'Nem m'#$A0
    + 'solhat'#$A2': !A lemez megtelt vagy '#$A1'r'#$A0'sv'#$82'dett: ',
    #$18'A CONFIG.SYS nem '#$A1'rhat'#$A2'.'#$1F'A lemez rendszerind'#$A1't'#$A2
    + ' ter'#$81'lete'#$B1'V'#$A0'lassza ki egy be'#$A0'll'#$A1't'#$A0's ikonj'#$A0
    + 't vagy c'#$A1'm'#$82't az '#$82'rt'#$82'kek megtekint'#$82's'#$82'hez; a nyilas mez'#$8B
    + 'k a ny'#$A1'lbillenty'#$FB'kkel m'#$A2'dos'#$A1'that'#$A2'k. A nyelvb'#$8B
    + 'l SET LANGUAGE= sor lesz a CONFIG.SYS f'#$A0'jlban.'#$93'Az OS/2-0 els'#$8B
    + 'dleg',
    'es HPFS-part'#$A1'ci'#$A2'ra (07h) telep'#$81'l. A lemez els'#$8B' 4 MB-ja szabad marad a rendszerind'#$A1
    + 't'#$A2' ter'#$81'let sz'#$A0'm'#$A0'ra (OS2LDR, OS2KRNL, HPFS.IFS).'#$C2
    + 'Az alap'#$82'rtelmez'#$82's a HPFS, az OS/2 f'#$A0'jlrendszere. Az NTFS megk'#$94
    + 'nny'#$A1'ti a f'#$A0'jlcser'#$82't a Windowszal '#$82's a Linuxszal; az OS/2-0 min',
    'dkett'#$8B'r'#$8B'l indul. Nincs form'#$A0'z'#$A0's: '#$A3'jratelep'#$A1
    + 't'#$82's a f'#$A0'jlok megtart'#$A0's'#$A0'val.3Haszn'#$A0'lja az egeret vagy a Tab '#$82
    + 's Enter billenty'#$FB't.4Kil'#$82'p a telep'#$A1't'#$82'sb'#$8B'l, '#$82
    + 's '#$A3'jraind'#$A1'tja a sz'#$A0'm'#$A1't'#$A2'g'#$82'pet?*Form'#$A0'zza a part'#$A1
    + 'ci'#$A2't? Minden adata elv'#$82'sz.'#$1A'Form'#$A0'z'#$A0's, k'#$82'rem, v'#$A0
    + 'rjon...'#$06'Negara'#$0B'P',
    'apan ketik'#$06'Bahasa'#$07'Tetikus'#$19'Dukungan perangkat serial'#$0B
    + 'Layar utama'#$0B'Layar kedua'#$17'Manajemen daya lanjutan'#$0F'Dukungan PCMCIA'#$19
    + 'Dukungan perangkat CD-ROM'#$08'Pencetak'#$1D'Dukungan perangkat multimedia'#$15
    + 'Dukungan adaptor SCSI'#$1C'Tidak ada dukungan terpasang'#$17'Perangkat penunjuk PS/',
    '2'#$0D'Tanpa tetikus'#$05'warna'#$09'Tidak ada'#$12'Dukungan terpasang'#$07
    + 'Lainnya'#$1C'Tidak ada pencetak terhubung'#$10'Deteksi otomatis'#$10'Instalasi OS/2-0'#$07
    + 'Kembali'#$07'Bantuan'#$09'Diperluas'#$0C'Ruang kosong'#$10'dapat dijalankan'#$05
    + 'Batal'#$0E'Selamat datang'#$12'Konfigurasi sistem'#$14'Partisi cakram keras'#$0B
    + 'Pemformatan'#$0E'Pil',
    'ih komponen'#$0F'Menyalin berkas'#$11'Instalasi selesai'#$0F'Instalasi mudah'#$12
    + 'Instalasi lanjutan'#$06'Keluar'#$04'Buat'#$05'Hapus'#$15'Pasang di partisi ini'#$11
    + 'Cakram berikutnya3HPFS - sistem berkas berkinerja tinggi (disarankan)3NTFS - dipakai bersama Windows dan Linux (NTFS.IFS)=FAT32 - ter',
    'baca di mana saja: DOS, Windows, Linux (FAT32.IFS)9Jangan format: simpan berkas yang ada (HPFS, NTFS, FAT32)'#$06
    + 'Format%Sistem dasar dan Presentation Manager'#39'Desktop (Workplace Shell) dan LaunchPad"Utilitas (ATTRIB, XCOPY, EDLIN...)'#$1F
    + 'Program uji pustaka (TEST',
    '*.EXE)'#$1F'Cakram virtual di memori (4 MB)CPermainan dan hiburan (Klondike, Catur, Astromancie, Onirologie...)=Multimedia (Audio digital, Pemutar MP3, Notator, kartu suara)EJaringan TCP/IP (PRO/1000, PCnet ; Outlink, drive jaringan SMB, PING)'#$06
    + 'Pasang'#$0B'Mulai ul',
    'ang'#$18'Selamat datang di OS/2-0'#$80'Program ini memasang OS/2-0 pada cakram keras komputer Anda. Setelah itu OS/2-0 akan dijalankan dari cakram keras, tanpa CD-ROM.'#$C8
    + 'Instalasi mudah: OS/2-0 memakai cakram keras pertama (partisi HPFS yang ada atau seluruh ruang k',
    'osong) dan pilihan bawaan. Instalasi lanjutan: Anda mempartisi cakram serta memilih format dan komponen.+Tidak ditemukan cakram keras IDE atau SATA.xJika pilihan perangkat keras dan negara berikut sudah benar, pilih OK. Untuk mengubah pilihan, pilih ikon',
    ' di sebelahnya.'#$05'Lokal'#$06'Sistem!Perangkat yang terpasang saat ini'#$85
    + 'Pilih partisi tempat OS/2-0 akan dipasang. Untuk membuat partisi HPFS, pilih ruang kosong, ketik ukurannya dalam MB, lalu pilih Buat.%Tidak ada cakram keras IDE atau SATA.'#$07
    + 'Cakram  Partisi / j',
    'enis / drive / ukuran'#$0C'Ukuran (MB):'#$12'Partisi terpilih: '#$07'cakram '#$0E
    + 'Sistem berkas:'#$0D'Label volume::Peringatan: pemformatan menghapus semua data pada partisi.4Pilih komponen OS/2-0 yang akan dipasang pada drive '#$12
    + 'Ruang diperlukan: '#$10'Ruang tersedia: %Menyalin berkas',
    ' ke cakram keras Anda.'#$0F'Harap tunggu...'#$10'Berkas saat ini:'#$10
    + 'Instalasi gagal.'#$19'Instalasi OS/2-0 selesai.'#$11' berkas disalin (FCakram keras kini menjalankan OS/2-0: partisi % akan menjadi drive C:.|Keluarkan CD-ROM dari drive, lalu pilih Mulai ulang. Bahasa (%) da',
    'n pengaturan lain dapat diubah nanti di Pengaturan sistem.'#$14'Tabel partisi penuh.$Partisi memerlukan sedikitnya 16 MB.'#$19
    + 'Kesalahan menulis cakram.#Pilih ruang kosong terlebih dahulu.'#$0E'Hapus partisi '#$1A
    + 'Semua datanya akan hilang.UAwal cakram harus kosong (2 MB) u',
    'ntuk area boot OS/2-0: hapus dan buat ulang partisi.9Pilih partisi HPFS (07h), atau buat satu di ruang kosong.'#$1D
    + 'Pemformatan gagal (kesalahan MTidak ada ruang kosong pada cakram keras pertama: gunakan Instalasi lanjutan.'#$1B
    + ' tidak ditemukan di CD-ROM.&Area bo',
    'ot (awal cakram) terlalu kecil.'#$14' tidak dapat dibaca.'#$15'Tidak dapat menyalin (Cakram penuh atau tidak dapat ditulisi: '#$1F
    + 'Tidak dapat menulis CONFIG.SYS.'#$10'Area boot cakram'#$93'Pilih ikon atau judul suatu pilihan untuk melihat nilainya; kolom berpanah berubah dengan',
    ' tombol panah. Bahasa menjadi SET LANGUAGE= di CONFIG.SYS.'#$81'OS/2-0 dipasang pada partisi primer HPFS (07h). 4 MB pertama cakram dibiarkan kosong untuk area boot (OS2LDR, OS2KRNL, HPFS.IFS).'#$B7
    + 'HPFS, sistem berkas OS/2, adalah bawaan. NTFS memudahkan berbagi ',
    'berkas dengan Windows dan Linux; OS/2-0 dapat dijalankan dari keduanya. Jangan format: pasang ulang dan simpan berkas.$Gunakan tetikus, atau Tab dan Enter.1Keluar dari instalasi dan memulai ulang komputer?*Format partisi? Semua datanya akan hilang.'#$1A
    + 'Memfo',
    'rmat, harap tunggu...'#$03#$C4#$E1#$D5#$07#$B3#$DC#$D1#$DB#$CC#$C1#$E0
    + #$04#$CB#$DA#$D6#$E0#$04#$CC#$E6#$D7#$E8#$11#$D7#$CF#$C1#$DB' '#$D7#$DA
    + #$C5#$C6#$B5#$D2' '#$CA#$E0#$A2#$CA#$D1#$0A#$CC#$DD#$B4#$E8#$CD' '#$C8#$CF
    + #$C4#$E0#$0A#$AB#$CF#$BF#$C6#$E1' '#$C8#$CF#$C4#$E0#$19#$D7#$DD#$C5#$DA
    + #$CF#$DB#$C2' '#$D4#$DB#$C4#$E8#$CD#$DD#$C2#$E8' '#$C6#$DB#$CF#$E8#$D4#$D8
    + #$C1#$E0#$0C'PCMCIA '#$CA#$E0#$A2#$CA#$D1#$0C'CD-ROM '#$CA#$E0#$A2#$CA#$D1
    + #$06#$CC#$DD#$C4#$E8#$CF#$B3#$16#$CA#$D8#$DD#$CC#$DA#$C5#$E8#$CD#$CC' '#$D7
    + #$DA#$C5#$C6#$B5#$D2' '#$CA#$E0#$A2#$CA#$D1#$13'SCSI '#$A4#$BF#$DA#$C8#$E8
    + #$BD#$CF#$E8' '#$CA#$E0#$A2#$CA#$D1#$11#$CA#$E0#$A2#$CA#$D1' '#$D7#$E8#$C3
    + #$DA#$C8#$DB#$D7#$DB#$D1#$E8#$D1#$0E'PS/2 '#$D7#$DE#$B8#$B3' '#$D7#$DA#$C5
    + #$C6#$09#$CC#$E6#$D7#$E8' '#$A6#$D1#$E8#$D1#$05#$CA#$C1#$E8#$C1#$C4#$0B
    + #$CD#$DA#$D4#$DD#$C4#$DE' '#$A6#$D1#$E8#$D1#$13#$CA#$E0#$A2#$CA#$D1' '#$D7,
    #$E8#$C3#$DA#$C8#$DB#$D7#$D1#$DA#$B5#$DB#$C4#$E0#$03#$A6#$C2#$CF#$17#$CD
    + #$DA#$D4#$DD#$C4#$E1' '#$CC#$DD#$C4#$E8#$CF#$B3' '#$BA#$E5#$BF#$DB#$D7#$DB
    + #$D1#$E8#$D1#$0B#$D7#$E8#$D4#$CD#$A2' '#$C8#$C2#$E8#$C2#$E0#$0E'OS/2-0 '#$D7
    + #$E8#$C3#$DA#$C8#$C6#$E0#$05#$D8#$DB#$A2#$C4#$E0#$04#$D7#$D8#$DA#$CD#$08
    + #$D4#$DB#$D7#$E8#$C2#$CF#$DB#$C2#$08#$B4#$DA#$D1#$DB' '#$BA#$DA#$B5#$0E
    + #$CA#$DE#$BD#$E8' '#$CC#$DA#$BF#$CA#$D8#$DD#$C4#$DA#$C4#$05#$CF#$C4#$E8
    + #$C4#$DD#$06#$D7#$E8#$D4#$DA#$B5#$C2#$10#$D4#$E8#$CD#$D4#$D7#$E8#$C3#$E0
    + #$CD' '#$D7#$A2#$CF#$B8#$C6#$E0#$14#$D8#$DA#$CF#$E8#$BF#$E8' '#$BF#$DB#$D7
    + #$E8#$B3#$E8' '#$D4#$DB#$CB#$BA#$C6#$E0#$0A#$C9#$DA#$CF#$E8#$CC#$E8#$CD
    + #$DA#$BD#$E8#$0B#$B6#$BD#$B3#$B5#$D2' '#$A5#$CD#$E8#$B3#$E0#$0E#$B3#$BF
    + #$C2#$B5#$D2' '#$D4#$CF#$E8#$B5#$DA#$D4#$C1#$E0#$10#$D7#$E8#$C3#$DA#$C8
    + #$C6#$E0' '#$CC#$DD#$B5#$DB#$C4#$DB#$C4#$E0#$0C#$D7#$DD#$D1#$CB' '#$D7#$E8
    + #$C3#$DA#$C8#$C6#$E0#$0F#$D7#$DD#$C5#$DA#$CF#$DB#$C2' '#$D7#$E8#$C3#$DA
    + #$C8#$C6#$E0#$09#$C6#$DB#$CF#$E8#$B5#$CC#$DB,
    #$D7#$DD#$05#$CF#$B8#$DB#$D7#$DD#$05#$A4#$D2#$DB#$D7#$DD#$15#$A7' '#$D4
    + #$DB#$CB#$DA#$B5#$C4#$D1#$E8#$D1#$DB' '#$D7#$E8#$C3#$DA#$C8#$DB#$D7#$DD
    + #$0D#$CC#$DD#$A2#$C4#$DB#$C6' '#$BF#$DB#$D7#$E8#$B3#$E8'/HPFS - '#$D8#$E0
    + #$B8#$E8#$B8#$DB#$C6' '#$D7#$DA#$CC#$CF#$E8#$C3#$E8#$CD#$C4' '#$B3#$BF#$C2
    + ' '#$D4#$E8#$CD#$D4#$D7#$E8#$C3#$E0' ('#$D5#$DB#$C9#$DA#$CF#$D7#$DD'),NTFS - Windows, Linux '#$BA
    + #$E4#$C2#$E0' '#$D8#$A2#$B8#$DB#$B3#$E0' (NTFS.IFS)8FAT32 - '#$AB#$D1#$E8
    + #$D1#$E0#$BF#$E0' '#$B0#$C4#$CA#$D8#$DD#$C4#$DD': DOS, Windows, Linux (FAT32.IFS)6'#$C9
    + #$DA#$CF#$E8#$CC#$E8#$CD#$DA#$BD#$E8' '#$CA#$E1#$BF': '#$A6#$CF#$DD#$D4
    + ' '#$B3#$BF#$C2#$B5#$D2#$C6#$E8#$C6#$DD' '#$A6#$BF#$DD' (HPFS, NTFS, FAT32',
    ')'#$0F#$C9#$DA#$CF#$E8#$CC#$E8#$CD#$DA#$BD#$E8' '#$CC#$DA#$BF#$DD'"'#$CC
    + #$DE#$D1' '#$D4#$E8#$CD#$D4#$D7#$E8#$C3#$E0', Presentation Manager('#$BF
    + #$E0#$D7#$E8#$B3#$E8#$E8#$BD#$DA#$C8#$E8' (Workplace Shell), LaunchPad&'#$A8
    + #$C8#$CD#$DD#$B3#$E8#$C2#$C2#$E0#$B5#$D2#$DD' (ATTRIB, XCOPY, EDLIN...)('#$D1
    + #$E2#$CA#$E8#$CF#$CF#$DB' '#$C8#$CF#$DC#$B3#$E8#$D6#$DA' '#$C8#$E8#$CF#$E5
    + #$B5#$E8#$CF#$DA#$A2#$B5#$D2#$DD' (TEST*.EXE)"'#$D7#$E8#$CC#$CF#$C1#$E0
    + #$CD#$D1#$E8#$D1#$DB' '#$D4#$DA#$D7#$E8#$C2#$D4#$DB#$B3' '#$BF#$DB#$D7#$E8
    + #$B3#$E8' (4 MB)='#$A5#$BD#$B5#$D2#$DD', '#$CC#$C6#$CF#$A2#$BA#$C6#$E0' (Klondike, '#$B8
    + #$C4#$DD#$CF#$A2#$B5', Astromancie',
    ', Onirologie...)='#$CA#$D8#$DD#$CC#$DA#$C5#$E8#$CD#$CC' ('#$BF#$DB#$BA
    + #$DB#$BD#$D1#$E8' '#$C5#$E8#$D4#$C6#$DB', MP3 '#$C8#$E8#$D1#$E1#$CD#$CF
    + #$E8', Notator, '#$C5#$E8#$D4#$C6#$DB' '#$B3#$DA#$CF#$E8#$BF#$E8')<TCP/IP '#$BA
    + #$DA#$D1' (PRO/1000, PCnet ; Outlink, SMB '#$BA#$DA#$D1' '#$BF#$E8#$CF#$E2
    + #$D4#$E8', PING)'#$08#$D7#$E8#$C3#$DA#$C8#$DB#$D7#$DD#$0D#$CC#$CF#$DD#$C8
    + #$E8#$CF#$DA#$CF#$A2#$CB#$DB#$D7#$DD#$10'OS/2-0 '#$B5#$E0' '#$D7#$E8#$D4
    + #$DA#$B5#$C2#$7F#$A7' '#$C8#$E8#$CF#$E5#$B5#$E8#$CF#$DA#$A2' OS/2-0 '#$A4
    + #$C6#$E8#$C6#$DD' '#$B5#$C1#$B3#$C4' '#$D8#$DA#$CF#$E8#$BF#$E8' '#$BF#$DB
    + #$D7#$E8#$B3#$E8#$E8#$C6#$D1#$E8#$D1#$DB' '#$D7#$E8#$C3#$DA#$C8#$DB#$D7
    + #$DD#$C2#$E8#$C2#$C4#$E0'. '#$C6#$A2#$C2#$CF' OS/2',
    '-0 CD-ROM '#$A6#$D1#$E8#$D1#$C4#$E0' '#$D8#$DA#$CF#$E8#$BF#$E8' '#$BF#$DB
    + #$D7#$E8#$B3#$E8#$E8#$C6#$DB#$A2#$C4' '#$C8#$E8#$CF#$DA#$CF#$A2#$CB#$D4
    + #$DA#$B5#$DD#$C2#$E8#$C2#$C4#$E0'.'#$AA#$D7#$DD#$D1#$CB' '#$D7#$E8#$C3#$DA
    + #$C8#$C6#$E0': OS/2-0 '#$CC#$E4#$C4#$D1' '#$D8#$DA#$CF#$E8#$BF#$E8' '#$BF
    + #$DB#$D7#$E8#$B3#$E8' ('#$A6#$CF#$DD#$D4' HPFS '#$D4#$DB#$CB#$DA#$B5' '#$A4
    + #$C3#$D4#$DA' '#$B4#$DA#$D1#$DB' '#$BA#$DA#$B5') '#$CC#$C2#$E8#$C2#$DD' '#$C8
    + #$DE#$CF#$E8#$D4#$C6#$DB#$CD#$E5#$BA#$DB#$C2' '#$A5#$CD#$E8#$B3#$E0#$B5
    + #$D2#$C6#$E8#$C6#$DD' '#$CA#$D2#$D7#$DD#$C2#$E8#$C2#$C4#$E0'. '#$D7#$DD
    + #$C5#$DA#$CF#$DB#$C2': '#$C6#$DC#$D4#$E1' '#$D4#$DB#$CB#$BA#$DB#$D7#$DB
    + ' '#$C9#$DA#$CF#$E8#$CC#$E8#$CD#$DA#$BD#$E8', '#$B6#$BD#$B3#$B5#$D2#$C6
    + #$E8#$C6#$DD' '#$A5#$CF#$DB#$D7#$DD#$C2#$E8#$C2#$DC#$CF#$DB'.%IDE '#$A4
    + #$C3#$D4#$DA' SATA '#$D8#$DA#$CF#$E8#$BF#$E8' '#$BF#$DB#$D7#$E8#$B3#$E8
    + ' '#$D7,
    #$DB#$B5#$D1#$DB#$D1#$E8#$D1'.['#$B3#$E0#$D2#$B5#$DB#$C6' '#$CD#$A2#$C2
    + #$E8#$CF#$DA#$A2#$D5', '#$C4#$E1#$D5#$C4' '#$A5#$CD#$E8#$B3#$E0#$B5#$D2
    + #$DD' '#$D7#$CF#$DB#$CD#$DA#$B5#$DB#$C4#$E8#$C4#$CF#$E0' OK '#$A5#$CF#$DB
    + #$D7#$DB'. '#$A5#$CD#$E8#$B3#$E0' '#$CA#$C4#$D1#$DB#$D7#$D1#$DD' '#$A4#$C4
    + #$CF' '#$C8#$B3#$E8#$B3#$C4' '#$B8#$DB#$D8#$E8#$C6#$E0' '#$A5#$CF#$DB#$D7
    + #$DB'.'#$14#$C8#$E8#$CF#$DA#$C4#$E1#$D5#$DB#$B3' '#$D7#$A2#$CD#$E5#$BA#$C6
    + #$E0#$B5#$D2#$DD#$08#$D4#$E8#$CD#$D4#$D7#$E8#$C3#$E0#$12#$A7#$B5' '#$D7
    + #$E8#$C3#$DA#$C8#$DB#$C2' '#$D7#$DA#$C5#$C6#$B5#$D2#$DD'gOS/2-0 '#$D7#$E8
    + #$C3#$DA#$C8#$DB#$D7#$DD#$D4' '#$D4#$DB#$CB#$DA#$B5' '#$A5#$CF#$DB#$D7#$DB
    + '. HPFS '#$D4#$DB#$CB#$DA#$B5' '#$CF#$B8#$DB#$D7#$D1#$DD' '#$B4#$DA#$D1
    + #$DB' '#$BA#$DA#$B5' '#$A5#$CF#$DB#$D7#$DB', '#$B5#$DA#$C2#$E8#$CF#$D4#$C6
    + #$E8#$C6#$DD' MB '#$CD#$D1#$E8#$D1#$DB' '#$CA#$CF#$E0#$C4#$DD', '#$CF#$B8
    + #$DB#$D7#$DD' '#$A5#$CF#$DB#$D7#$DB'.!',
    'IDE '#$A4#$C3#$D4#$DA' SATA '#$D8#$DA#$CF#$E8#$BF#$E8' '#$BF#$DB#$D7#$E8
    + #$B3#$E8' '#$A6#$D1#$E8#$D1'.'#$07#$BF#$DB#$D7#$E8#$B3#$E8' '#$1C#$D4#$DB
    + #$CB#$DA#$B5' / '#$CA#$B5#$E0' / '#$BF#$E8#$CF#$E2#$D4#$E8' / '#$B5#$DA
    + #$C2#$E8#$CF#$0B#$B5#$DA#$C2#$E8#$CF' (MB):'#$0E#$A5#$CF#$DB#$D7#$DB#$C4
    + ' '#$D4#$DB#$CB#$DA#$B5': '#$07#$BF#$DB#$D7#$E8#$B3#$E8' '#$0D#$B3#$BF#$C2
    + ' '#$D4#$E8#$CD#$D4#$D7#$E8#$C3#$E0':'#$0C#$D7#$A2#$C8#$DD#$BD' '#$D8#$E0
    + #$D7#$CF#$DD':4'#$AB#$B8#$E8#$B8#$CF#$DB#$B3#$E0': '#$C9#$DA#$CF#$E8#$CC
    + #$E8#$CD#$DA#$BD#$E8' '#$D4#$DB#$CB#$DA#$B5#$C4' '#$AB#$D1#$E8#$D1' '#$C4
    + #$C2#$E8#$C2#$DA#$A2#$D5' '#$A4#$D2#$DB#$D7#$DD#$C2#$E8#$C2#$C4#$E0'.1'#$A7
    + ' '#$BF#$E8#$CF#$E2#$D4#$E8#$E8#$C6#$D1#$E8#$D1#$DB' '#$D7#$E8#$C3#$DA#$C8
    + #$DB#$D7#$D1#$DD' OS/2-0 '#$B6#$BD#$B3#$B5#$D2#$C6#$E8#$C6#$DD' '#$A5#$CF
    + #$DB#$D7#$DB': '#$0B#$CA#$E1#$B3#$DA#$C4' '#$BA#$DA#$B5': '#$0A#$D1#$CB
    + #$E8#$CD' '#$BA,
    #$DA#$B5': '#39#$B3#$BF#$C2#$B5#$D2#$DD' '#$D8#$DA#$CF#$E8#$BF#$E8' '#$BF
    + #$DB#$D7#$E8#$B3#$E8#$E8#$B5#$E0' '#$D4#$CF#$E8#$B5#$D4#$DA#$B5#$DD#$C2
    + #$E8#$C2#$DB#$D4#$E0'.'#$12#$C4#$CD#$D4#$DB#$BD#$E8#$BD#$DD' '#$B3#$DA#$CD
    + #$DB#$CF#$DB'...'#$09#$A7#$B5#$DB#$C6' '#$B3#$BF#$C2':'#$13#$D7#$E8#$C3
    + #$DA#$C8#$C6#$E0' '#$D4#$DB#$C9#$D1#$D4#$DA#$CD#$DB#$C2#$DD'.'#$18'OS/2-0 '#$D7
    + #$E8#$C3#$DA#$C8#$C6#$E0' '#$CC#$DD#$B5#$DB#$C4#$DB#$C4#$E0'.'#$11' '#$B3
    + #$BF#$C2#$B5#$D2#$DD' '#$C6#$B3#$D1#$DA#$C4#$D4#$DD' (D'#$A7#$B5' '#$D8
    + #$DA#$CF#$E8#$BF#$E8' '#$BF#$DB#$D7#$E8#$B3#$E8' OS/2-0 '#$C8#$E8#$CF#$DA
    + #$CF#$A2#$CB#$DB#$D7#$DD#$C2#$E8#$C2#$C4#$E0': '#$D4#$DB#$CB#$DA#$B5' % '#$BF
    + #$E8#$CF#$E2#$D4#$E8' C: '#$A5#$B5#$DD#$C2#$E8#$C2#$C4#$E0'.w'#$BF#$E8#$CF
    + #$E2#$D4#$E8#$E8#$C6#$DB#$A2#$C4' CD-ROM '#$C2#$E0#$B5#$E0#$C4#$DD' '#$CC
    + #$CF#$DD#$C8#$E8#$CF#$DA#$CF#$A2#$CB#$DB#$D7#$DD' '#$A5#$CF#$DB#$D7#$DB
    + '. '#$CB,
    #$DA#$D6#$E0' (%) '#$CC#$C2#$E8#$C2#$DD' '#$A6#$C2#$CF' '#$D7#$A2#$CD#$E5
    + #$BA#$C6#$E0#$B5#$D2#$C6#$E8#$C6#$DD' '#$C6#$A2#$C2#$CF' '#$D4#$E8#$CD#$D4
    + #$D7#$E8#$C3#$E0' '#$D7#$A2#$CD#$E5#$BA#$C6#$E0#$B5#$D2#$D1#$E8#$D1#$DB
    + ' '#$CA#$C4#$D1#$DB#$D7#$CA#$D8#$DD#$C4#$DD'.'#$15#$D4#$DB#$CB#$DA#$B5' '#$B3
    + #$E5#$D6#$E8#$BD#$B3' '#$C2#$DD#$A2#$CA#$DB#$C4#$E0'.'#$1C#$D4#$DB#$CB#$DA
    + #$B5#$B3#$E8#$B3#$E0' '#$B3#$C6#$DB#$D6#$E8#$BE' 16 MB '#$CA#$E1#$B3#$DD
    + '.'#$19#$BF#$DB#$D7#$E8#$B3#$E8#$E8#$B5#$E0' '#$CA#$CF#$E0#$CD#$DD#$D4#$D1
    + #$E8#$D1#$DB' '#$C4#$E5#$D6'.'#$15#$CC#$E4#$C4#$D1#$DD' '#$B4#$DA#$D1#$DB
    + ' '#$BA#$DA#$B5' '#$A5#$CF#$DB#$D7#$DB'.'#$10#$D4#$DB#$CB#$DA#$B5' '#$A4
    + #$D2#$DB#$D7#$CA#$E1#$B3#$E0':  '#$A4#$C4#$CF' '#$AB#$D1#$E8#$D1' '#$C4
    + #$C2#$E8#$C2#$DA#$A2#$D5' '#$B3#$D2#$E0#$C4#$DD#$D8#$E5#$B5#$DD#$C2#$E8
    + #$C2#$C4#$E0'.WOS/2-0 '#$CA#$DE#$BD#$E8' '#$C8#$E8#$CF#$C4#$E1#$D5#$B3#$E8
    + #$B3#$E0' '#$BF#$DB#$D7#$E8#$B3#$E8#$E8#$C6' '#$A5,
    #$CF#$A2#$CB' (2 MB) '#$B4#$DA#$D1#$DB' '#$A6#$CF#$CA#$E1#$B3#$DD': '#$D4
    + #$DB#$CB#$DA#$B5#$B5#$D2#$C6#$E8#$C6#$DD' '#$A4#$D2#$DB#$D7#$DB' '#$CC#$C2
    + #$E8#$C2#$E0' '#$CF#$B8#$DB#$D7#$DB'.0HPFS '#$D4#$DB#$CB#$DA#$B5' (07h) '#$A5
    + #$CF#$DB#$D7#$DB' '#$A4#$C3#$D4#$DA' '#$B4#$DA#$D1#$DB' '#$BA#$DA#$B5#$C4
    + #$D1#$E8#$D1#$DB' '#$CF#$B8#$DB#$D7#$DB'.'#$15#$C9#$DA#$CF#$E8#$CC#$E8#$CD
    + #$DA#$BD#$E8' '#$D4#$DB#$C9#$D1' ('#$C4#$E5#$D6' ='#$CC#$E4#$C4#$D1' '#$D8
    + #$DA#$CF#$E8#$BF#$E8' '#$BF#$DB#$D7#$E8#$B3#$E8#$E8#$C6#$D1#$E8#$D1#$DB
    + ' '#$B4#$DA#$D1#$DB' '#$BA#$DA#$B5' '#$A6#$D1#$E8#$D1': '#$D7#$DD#$C5#$DA
    + #$CF#$DB#$C2' '#$D7#$E8#$C3#$DA#$C8#$C6#$E0' '#$CA#$D2#$D7#$DB'.'#$17' CD-ROM '#$C6
    + #$D1#$E8#$D1#$DB' '#$D7#$DB#$B5#$D1#$DB#$D1#$E8#$D1'.('#$CA#$DE#$BD#$E8
    + ' '#$C8#$E8#$CF#$C4#$E1#$D5' ('#$BF#$DB#$D7#$E8#$B3#$E8' '#$A5#$CF#$A2#$CB
    + ') '#$C2#$DD#$A2#$CA#$DA' '#$B8#$DB#$B3#$E8#$B3#$C4#$DD'.'#$09' ',
    #$B0#$C4#$D1#$DA#$B5#$C4#$DD'.'#$0C#$C6#$B3#$D1#$DB#$D7#$D1#$DA#$B5#$C4
    + #$DD': $'#$BF#$DB#$D7#$E8#$B3#$E8' '#$C2#$DD#$A2#$CA#$DB#$C4#$E0' '#$A4
    + #$C3#$D4#$DA' '#$CA#$CF#$E0#$CD#$D1#$DD' '#$C6#$DB#$CF#$E8#$CA#$A2#$C5': '#$15
    + 'CONFIG.SYS '#$CA#$CF#$E0#$CD#$D1#$DA#$B5#$C4#$DD'.'#$14#$BF#$DB#$D7#$E8
    + #$B3#$E8#$E8#$C6' '#$CA#$DE#$BD#$E8' '#$C8#$E8#$CF#$C4#$E1#$D5#$8E#$CC#$E6
    + #$D1#$E8#$CD#$B5#$D2#$C6#$E8#$C6#$DD' '#$C6#$E5#$BF#$D1#$DD' '#$A5#$CD#$E8
    + #$B3#$E0#$CD' '#$B8#$DB#$D8#$E8#$C6#$E0' '#$A4#$C3#$D4#$DA' '#$D5#$DC#$CF
    + #$E8#$D6#$DB#$B3#$E0' '#$A5#$CF#$DB#$D7#$DB'; '#$CA#$DA#$C1#$C4' '#$B3#$E8
    + #$D6#$E1#$C2#$E8#$CF#$B5#$D2#$DD' '#$CA#$DA#$C1#$C4' '#$B3#$DC#$D1#$DB#$B5
    + #$D2#$DB#$A2#$C4' '#$CA#$C4#$D1#$DA#$B5#$DD#$C2#$E8#$C2#$D4#$E0'. '#$CB
    + #$DA#$D6#$E0' CONFIG.SYS '#$C6#$D1#$E8#$D1#$DB' SET LANGUAGE= '#$A5#$B5
    + #$DD#$C2#$E8#$C2#$C4#$E0'.'#$87'OS/2-0 '#$C8#$E8,
    #$CF#$DA#$C3#$CC#$DB#$B3' HPFS '#$D4#$DB#$CB#$DA#$B5#$C4#$D1#$E8#$D1#$DB
    + ' (07h) '#$D7#$E8#$C3#$DA#$C8#$C6#$E0#$CD#$DA#$B5#$DD#$C2#$E8#$C2#$C4#$E0
    + '. '#$BF#$DB#$D7#$E8#$B3#$E8#$E8#$C6' '#$CC#$E4#$C4#$D1' 4 MB '#$CA#$DE
    + #$BD#$E8' '#$C8#$E8#$CF#$C4#$E1#$D5#$B3#$E8#$B3#$E0' '#$B4#$DA#$D1#$DB' '#$A8
    + #$D2#$DB#$CD#$DD#$C2#$E8#$C2#$C4#$E0' (OS2LDR, OS2KRNL, HPFS.IFS).'#$9A
    + #$C8#$DE#$CF#$E8#$D4#$C6#$DB#$CD#$E5#$BA#$DB#$C2' HPFS, OS/2 '#$B3#$BF#$C2
    + ' '#$D4#$E8#$CD#$D4#$D7#$E8#$C3#$E0'. NTFS '#$C6#$DB#$A2#$C4' Windows, Linux '#$BA
    + #$E4#$C2#$E0' '#$B3#$BF#$C2' '#$D8#$A2#$B8#$DB#$B3#$E0' '#$D7#$DD#$D1#$CB
    + '; OS/2-0 '#$AB#$CF#$BF#$CF#$DB#$A2#$C4#$D1#$DE' '#$C8#$E8#$CF#$DA#$CF#$A2
    + #$CB'. '#$C9#$DA#$CF#$E8#$CC#$E8#$CD#$DA#$BD#$E8' '#$CA#$E1#$BF': ',
    #$B3#$BF#$C2#$B5#$D2#$C6#$E8#$C6#$DD' '#$A6#$BD#$E8#$BD#$DD' '#$CC#$CF#$DD
    + #$D7#$E8#$C3#$DA#$C8#$C6#$E0'.%'#$CC#$E6#$D7#$E8' '#$A4#$C3#$D4#$DA' Tab, Enter '#$B3
    + #$DC#$D1#$DB#$B5#$D2#$C6#$E8#$C6#$DD' '#$CA#$D2#$D7#$DB'.0'#$D7#$E8#$C3
    + #$DA#$C8#$C6#$E0#$CD#$DB#$A2#$C4' '#$C6#$DB#$CF#$E8#$B5#$CC#$DB#$D7#$DB
    + ' '#$B5#$C1#$B3#$D4#$C6#$E8#$C6#$DD' '#$CC#$CF#$DD#$C8#$E8#$CF#$DA#$CF#$A2
    + #$CB#$DB#$D7#$CA#$E1#$B3#$E0'?:'#$D4#$DB#$CB#$DA#$B5' '#$C9#$DA#$CF#$E8
    + #$CC#$E8#$CD#$DA#$BD#$E8' '#$CC#$DA#$BF#$CA#$E1#$B3#$E0'? '#$A4#$C4#$CF
    + ' '#$AB#$D1#$E8#$D1' '#$C4#$C2#$E8#$C2#$DA#$A2#$D5' '#$B3#$D2#$E0#$C4#$DD
    + #$D8#$E5#$B5#$DD#$C2#$E8#$C2#$C4#$E0'.'#$1F#$C9#$DA#$CF#$E8#$CC#$E8#$CD
    + #$DA#$BD#$E8' '#$A5#$B5#$DD#$C2#$E8#$C2#$DB#$C4#$E0', '#$B3#$DA#$CD#$DB
    + #$CF#$DB'...'#$02#$C5#$EB#$0A#$CF#$E5#$F0#$ED#$E5#$F2#$E0#$9D#$F2#$E0#$03
    + #$D2#$B3#$EB#$07#$D2#$B3#$ED#$F2#$F3#$B3#$F0#$1C#$D2#$B3#$E7#$E1#$E5#$EA
    + #$F2#$B3' '#$9D#$A2#$F0#$FB#$EB#$BA#$FB#$EB#$E0#$F0#$E4#$FB' ',
    #$9D#$EE#$EB#$E4#$E0#$F3#$0D#$CD#$E5#$E3#$B3#$E7#$E3#$B3' '#$FD#$EA#$F0
    + #$E0#$ED#$0D#$8D#$EE#$F1#$FB#$EC#$F8#$E0' '#$FD#$EA#$F0#$E0#$ED#$1A#$8D
    + #$F3#$E0#$F2#$F2#$FB' '#$EA#$E5#$BE#$E5#$E9#$F2#$B3#$EB#$E3#$E5#$ED' '#$E1
    + #$E0#$F1#$9D#$E0#$F0#$F3#$0E'PCMCIA '#$9D#$EE#$EB#$E4#$E0#$F3#$FB#$0E'CD-ROM '#$9D
    + #$EE#$EB#$E4#$E0#$F3#$FB#$07#$CF#$F0#$E8#$ED#$F2#$E5#$F0#$1F#$CC#$F3#$EB
    + #$FC#$F2#$E8#$EC#$E5#$E4#$E8#$E0' '#$9D#$A2#$F0#$FB#$EB#$BA#$FB#$EB#$E0
    + #$F0#$FB#$ED' '#$9D#$EE#$EB#$E4#$E0#$F3#$18'SCSI '#$E0#$E4#$E0#$EF#$F2#$E5
    + #$F0#$EB#$E5#$F0#$B3#$ED' '#$9D#$EE#$EB#$E4#$E0#$F3#$13#$8D#$EE#$EB#$E4
    + #$E0#$F3' '#$EE#$F0#$ED#$E0#$F2#$FB#$EB#$EC#$E0#$BA#$E0#$ED#$18'PS/2 '#$EA
    + #$B4#$F0#$F1#$E5#$F2#$EA#$B3#$F8' '#$9D#$A2#$F0#$FB#$EB#$BA#$FB#$F1#$FB
    + #$0A#$D2#$B3#$ED#$F2#$F3#$B3#$F0#$F1#$B3#$E7#$0B#$F2#$BF#$F0#$EB#$B3' '#$F2
    + #$BF#$F1#$F2#$B3#$03#$C6#$EE#$9D#$11#$8D#$EE#$EB#$E4#$E0#$F3' '#$EE#$F0
    + #$ED#$E0#$F2#$FB#$EB#$BA#$E0#$ED#$05#$C1#$E0#$F1#$9D#$E0#$14#$8D,
    #$EE#$F1#$FB#$EB#$BA#$E0#$ED' '#$EF#$F0#$E8#$ED#$F2#$E5#$F0' '#$E6#$EE#$9D
    + #$11#$C0#$E2#$F2#$EE#$EC#$E0#$F2#$F2#$FB' '#$E0#$ED#$FB#$9D#$F2#$E0#$F3
    + #$0D'OS/2-0 '#$EE#$F0#$ED#$E0#$F2#$F3#$05#$C0#$F0#$F2#$9D#$E0#$08#$C0#$ED
    + #$FB#$9D#$F2#$E0#$EC#$E0#$0B#$CA#$E5#$BE#$E5#$E9#$F2#$B3#$EB#$E3#$E5#$ED
    + #$08#$C1#$EE#$F1' '#$EE#$F0#$FB#$ED#$0A#$E6#$BF#$EA#$F2#$E5#$EB#$E5#$F2
    + #$B3#$ED#$09#$C1#$E0#$F1' '#$F2#$E0#$F0#$F2#$F3#$0C#$8D#$EE#$F8' '#$EA#$E5
    + #$EB#$E4#$B3#$BE#$B3#$E7#$13#$C6#$BF#$E9#$E5' '#$EA#$EE#$ED#$F4#$E8#$E3
    + #$F3#$F0#$E0#$F6#$E8#$FF#$F1#$FB#$12#$8D#$E0#$F2#$F2#$FB' '#$E4#$E8#$F1
    + #$EA#$B3#$ED#$B3' '#$E1#$B4#$EB#$F3#$08#$CF#$B3#$F8#$B3#$EC#$E4#$E5#$F3
    + #$14#$8D#$A2#$F0#$E0#$EC#$E4#$E0#$F1#$F2#$E0#$F0#$E4#$FB' '#$F2#$E0#$BE
    + #$E4#$E0#$F3#$14#$D4#$E0#$E9#$EB#$E4#$E0#$F0#$E4#$FB' '#$F2#$E0#$F1#$FB
    + #$EC#$E0#$EB#$E4#$E0#$F3#$0F#$CE#$F0#$ED#$E0#$F2#$F3' '#$E0#$FF#$9D#$F2
    + #$E0#$EB#$E4#$FB#$0B#$CE#$BE#$E0#$E9' '#$EE#$F0#$ED#$E0#$F2#$F3#$12#$CA
    + #$E5#$BE#$E5#$E9#$F2#$B3#$EB#$E3#$E5#$ED' '#$EE#$F0,
    #$ED#$E0#$F2#$F3#$04#$D8#$FB#$BA#$F3#$05#$C6#$E0#$F1#$E0#$F3#$03#$C6#$EE
    + #$FE#$12#$CE#$F1#$FB' '#$E1#$B4#$EB#$B3#$EC#$E3#$E5' '#$EE#$F0#$ED#$E0#$F2
    + #$F3#$0B#$CA#$E5#$EB#$E5#$F1#$B3' '#$E4#$E8#$F1#$EA'-HPFS - '#$E6#$EE#$BA
    + #$E0#$F0#$FB' '#$B4#$ED#$B3#$EC#$E4#$B3' '#$F4#$E0#$E9#$EB#$E4#$FB#$9D' '#$E6
    + #$BF#$E9#$E5' ('#$A2#$F1#$FB#$ED#$FB#$EB#$E0#$E4#$FB').NTFS - Windows '#$E6
    + #$BC#$ED#$E5' Linux-'#$EF#$E5#$ED' '#$EE#$F0#$F2#$E0#$9D' (NTFS.IFS)=FAT32 - '#$E1
    + #$E0#$F0#$EB#$FB#$9D' '#$E6#$E5#$F0#$E4#$E5' '#$EE#$9D#$FB#$EB#$E0#$E4#$FB
    + ': DOS, Windows, Linux (FAT32.IFS)4'#$CF#$B3#$F8#$B3#$EC#$E4#$E5#$EC#$E5
    + #$F3': '#$E1#$E0#$F0' '#$F4#$E0#$E9#$EB#$E4#$E0#$F0#$E4#$FB' '#$F1#$E0#$9D
    + #$F2#$E0#$F3' (HPFS, NTFS, FA',
    'T32)'#$08#$CF#$B3#$F8#$B3#$EC#$E4#$E5#$F3'&'#$CD#$E5#$E3#$B3#$E7#$E3#$B3
    + ' '#$E6#$BF#$E9#$E5' '#$E6#$BC#$ED#$E5' Presentation Manager-'#$C6#$A2#$EC
    + #$FB#$F1' '#$BF#$F1#$F2#$E5#$EB#$B3' (Workplace Shell) '#$E6#$BC#$ED#$E5
    + ' LaunchPad$'#$D3#$F2#$E8#$EB#$E8#$F2#$E0#$EB#$E0#$F0' (ATTRIB, XCOPY, EDLIN...)/'#$CA
    + #$B3#$F2#$E0#$EF#$F5#$E0#$ED#$E0#$EB#$E0#$F0#$E4#$FB' '#$F1#$FB#$ED#$E0
    + #$F3' '#$E1#$E0#$BA#$E4#$E0#$F0#$EB#$E0#$EC#$E0#$EB#$E0#$F0#$FB' (TEST*.EXE)'#$1D
    + #$C6#$E0#$E4#$F2#$E0#$BA#$FB' '#$E2#$E8#$F0#$F2#$F3#$E0#$EB#$E4#$FB' '#$E4
    + #$E8#$F1#$EA' (4 MB)E'#$CE#$E9#$FB#$ED#$E4#$E0#$F0' '#$EC#$E5#$ED' '#$EE
    + #$E9#$FB#$ED'-'#$F1#$E0#$F3#$FB#$9D' (Klondike, '#$D8#$E0#$F5#$EC#$E0#$F2,
    ', Astromancie, Onirologie...)B'#$CC#$F3#$EB#$FC#$F2#$E8#$EC#$E5#$E4#$E8
    + #$E0' ('#$D1#$E0#$ED#$E4#$FB#$9D' '#$E4#$FB#$E1#$FB#$F1', MP3 '#$EE#$E9
    + #$ED#$E0#$F2#$9D#$FB#$F8', Notator, '#$E4#$FB#$E1#$FB#$F1' '#$EA#$E0#$F0
    + #$F2#$E0#$EB#$E0#$F0#$FB')FTCP/IP '#$E6#$E5#$EB#$B3#$F1#$B3' (PRO/1000, PCnet ; Outlink, SMB '#$E6
    + #$E5#$EB#$B3#$EB#$B3#$EA' '#$E4#$E8#$F1#$EA#$B3#$EB#$E5#$F0#$B3', PING)'#$06
    + #$CE#$F0#$ED#$E0#$F2#$F3#$0F#$8D#$E0#$E9#$F2#$E0' '#$B3#$F1#$EA#$E5' '#$9D
    + #$EE#$F1#$F3#$1C'OS/2-0 '#$E6#$BF#$E9#$E5#$F1#$B3#$ED#$E5' '#$9D#$EE#$F8
    + ' '#$EA#$E5#$EB#$E4#$B3#$BE#$B3#$E7#$80#$C1#$A2#$EB' '#$E1#$E0#$BA#$E4#$E0
    + #$F0#$EB#$E0#$EC#$E0' OS/2-0 '#$E6#$BF#$E9#$E5#$F1#$B3#$ED' '#$EA#$EE#$EC
    + #$EF,
    #$FC#$FE#$F2#$E5#$F0#$E4#$B3#$BE' '#$9D#$E0#$F2#$F2#$FB' '#$E4#$E8#$F1#$EA
    + #$B3#$F1#$B3#$ED#$E5' '#$EE#$F0#$ED#$E0#$F2#$E0#$E4#$FB'. '#$D1#$EE#$E4
    + #$E0#$ED' '#$EA#$E5#$E9#$B3#$ED' OS/2-0 CD-ROM-'#$F1#$FB#$E7' '#$9D#$E0
    + #$F2#$F2#$FB' '#$E4#$E8#$F1#$EA#$B3#$E4#$E5#$ED' '#$B3#$F1#$EA#$E5' '#$9D
    + #$EE#$F1#$FB#$EB#$E0#$E4#$FB'.'#$CA#$CE#$BE#$E0#$E9' '#$EE#$F0#$ED#$E0#$F2
    + #$F3': OS/2-0 '#$E1#$B3#$F0#$B3#$ED#$F8#$B3' '#$9D#$E0#$F2#$F2#$FB' '#$E4
    + #$E8#$F1#$EA#$B3#$ED#$B3' ('#$E1#$E0#$F0' HPFS '#$E1#$B4#$EB#$B3#$EC#$B3
    + #$ED' '#$ED#$E5#$EC#$E5#$F1#$E5' '#$E1#$E0#$F0#$EB#$FB#$9D' '#$E1#$EE#$F1
    + ' '#$EE#$F0#$FB#$ED#$E4#$FB') '#$E6#$BC#$ED#$E5' '#$BC#$E4#$E5#$EF#$EA#$B3
    + ' '#$F2#$E0#$BE#$E4#$E0#$F3#$EB#$E0#$F0#$E4#$FB' '#$EF#$E0#$E9#$E4#$E0#$EB
    + #$E0#$ED#$E0#$E4#$FB'. '#$CA#$E5#$BE#$E5#$E9#$F2#$B3#$EB#$E3#$E5#$ED' '#$EE
    + #$F0#$ED#$E0#$F2#$F3': '#$E4#$E8#$F1#$EA#$B3#$ED#$B3' '#$B4#$E7#$B3#$BE
    + #$B3#$E7' '#$E1,
    #$B4#$EB#$B3#$EF', '#$EF#$B3#$F8#$B3#$EC#$E4#$E5#$F3' '#$EC#$E5#$ED' '#$9D
    + #$A2#$F0#$E0#$EC#$E4#$E0#$F1#$F2#$E0#$F0#$E4#$FB' '#$F2#$E0#$BE#$E4#$E0
    + #$E9#$F1#$FB#$E7'.$IDE '#$ED#$E5' SATA '#$9D#$E0#$F2#$F2#$FB' '#$E4#$E8
    + #$F1#$EA#$B3#$F1#$B3' '#$F2#$E0#$E1#$FB#$EB#$EC#$E0#$E4#$FB'.u'#$D2#$B4
    + #$EC#$E5#$ED#$E4#$E5#$E3#$B3' '#$E6#$E0#$E1#$E4#$FB#$9D' '#$EF#$E5#$ED' '#$E5
    + #$EB' '#$F2#$E0#$BE#$E4#$E0#$F3#$EB#$E0#$F0#$FB' '#$E4#$A2#$F0#$FB#$F1' '#$E1
    + #$EE#$EB#$F1#$E0', OK '#$F2#$E0#$BE#$E4#$E0#$BE#$FB#$E7'. '#$D2#$E0#$BE
    + #$E4#$E0#$F3#$E4#$FB' '#$B4#$E7#$E3#$E5#$F0#$F2#$F3' '#$BF#$F8#$B3#$ED' '#$EE
    + #$ED#$FB#$BE' '#$E6#$E0#$ED#$FB#$ED#$E4#$E0#$BA#$FB' '#$E1#$E5#$EB#$E3#$B3
    + #$F8#$E5#$ED#$B3' '#$F2#$E0#$BE#$E4#$E0#$BE#$FB#$E7'.'#$14#$C0#$E9#$EC#$E0
    + #$9D#$F2#$FB#$9D' '#$EF#$E0#$F0#$E0#$EC#$E5#$F2#$F0#$EB#$E5#$F0#$04#$C6
    + #$BF#$E9#$E5#$1B#$8D#$E0#$E7#$B3#$F0' '#$EE#$F0#$ED#$E0#$F2#$FB#$EB#$BA
    + #$E0#$ED' '#$9D#$A2#$F0#$FB#$EB#$BA#$FB#$EB#$E0#$F0#$80'O',
    'S/2-0 '#$EE#$F0#$ED#$E0#$F2#$FB#$EB#$E0#$F2#$FB#$ED' '#$E1#$B4#$EB#$B3
    + #$EC#$E4#$B3' '#$F2#$E0#$BE#$E4#$E0#$BE#$FB#$E7'. HPFS '#$E1#$B4#$EB#$B3
    + #$EC#$B3#$ED' '#$E6#$E0#$F1#$E0#$F3' '#$BF#$F8#$B3#$ED' '#$E1#$EE#$F1' '#$EE
    + #$F0#$FB#$ED#$E4#$FB' '#$F2#$E0#$BE#$E4#$E0#$EF', '#$B4#$EB#$F8#$E5#$EC
    + #$B3#$ED' MB-'#$EF#$E5#$ED' '#$E5#$ED#$E3#$B3#$E7#$B3#$EF', '#$C6#$E0#$F1
    + #$E0#$F3' '#$F2#$BF#$E9#$EC#$E5#$F1#$B3#$ED' '#$F2#$E0#$BE#$E4#$E0#$BE#$FB
    + #$E7'.'#$1E'IDE '#$ED#$E5' SATA '#$9D#$E0#$F2#$F2#$FB' '#$E4#$E8#$F1#$EA
    + #$B3#$F1#$B3' '#$E6#$EE#$9D'.'#$05#$C4#$E8#$F1#$EA' '#$1C#$C1#$B4#$EB#$B3
    + #$EC' / '#$F2#$BF#$F0#$B3' / '#$E4#$E8#$F1#$EA' / '#$B4#$EB#$F8#$E5#$EC
    + #$B3#$0C#$A5#$EB#$F8#$E5#$EC#$B3' (MB):'#$11#$D2#$E0#$BE#$E4#$E0#$EB#$BA
    + #$E0#$ED' '#$E1#$B4#$EB#$B3#$EC': '#$05#$E4#$E8#$F1#$EA' '#$0D#$D4#$E0#$E9
    + #$EB#$E4#$FB#$9D' '#$E6#$BF#$E9#$E5':'#$0C#$D2#$EE#$EC' '#$E1#$E5#$EB#$E3
    + #$B3,
    #$F1#$B3':6'#$C5#$F1#$EA#$E5#$F0#$F2#$F3': '#$EF#$B3#$F8#$B3#$EC#$E4#$E5
    + #$F3' '#$E1#$B4#$EB#$B3#$EC#$E4#$E5#$E3#$B3' '#$E1#$E0#$F0#$EB#$FB#$9D' '#$E4
    + #$E5#$F0#$E5#$EA#$F2#$E5#$F0#$E4#$B3' '#$B4#$F8#$B3#$F0#$E5#$E4#$B3'.8'#$CC
    + #$FB#$ED#$E0' '#$E4#$E8#$F1#$EA#$B3#$E3#$E5' '#$EE#$F0#$ED#$E0#$F2#$FB#$EB
    + #$E0#$F2#$FB#$ED' OS/2-0 '#$9D#$A2#$F0#$E0#$EC#$E4#$E0#$F1#$F2#$E0#$F0#$FB
    + #$ED' '#$F2#$E0#$BE#$E4#$E0#$BE#$FB#$E7': '#$0C#$8D#$E0#$E6#$E5#$F2' '#$EE
    + #$F0#$FB#$ED': '#$0A#$C1#$EE#$F1' '#$EE#$F0#$FB#$ED': $'#$D4#$E0#$E9#$EB
    + #$E4#$E0#$F0' '#$9D#$E0#$F2#$F2#$FB' '#$E4#$E8#$F1#$EA#$B3#$E3#$E5' '#$F2
    + #$E0#$F1#$FB#$EC#$E0#$EB#$E4#$E0#$ED#$F3#$E4#$E0'.'#$0F#$CA#$BF#$F2#$E5
    + ' '#$F2#$A2#$F0#$FB#$BE#$FB#$E7'...'#$0E#$C0#$BA#$FB#$EC#$E4#$E0#$BA#$FB
    + ' '#$F4#$E0#$E9#$EB':'#$17#$CE#$F0#$ED#$E0#$F2#$F3' '#$F1#$BC#$F2#$F1#$B3
    + #$E7' '#$E0#$FF#$9D#$F2#$E0#$EB#$E4#$FB'.'#$17'OS/2-0 '#$EE#$F0#$ED#$E0
    + #$F2#$F3' '#$E0#$FF#$9D#$F2#$E0#$EB#$E4#$FB,
    '.'#$11' '#$F4#$E0#$E9#$EB' '#$EA#$B4#$F8#$B3#$F0#$B3#$EB#$E4#$B3' (G'#$8D
    + #$E0#$F2#$F2#$FB' '#$E4#$E8#$F1#$EA' '#$E5#$ED#$E4#$B3' OS/2-0 '#$E6#$BF
    + #$E9#$E5#$F1#$B3#$ED' '#$B3#$F1#$EA#$E5' '#$9D#$EE#$F1#$E0#$E4#$FB': % '#$E1
    + #$B4#$EB#$B3#$EC#$B3' C: '#$E4#$E8#$F1#$EA#$B3#$F1#$B3' '#$E1#$EE#$EB#$E0
    + #$E4#$FB'.'#$84'CD-ROM-'#$E4#$FB' '#$9D#$A2#$F0#$FB#$EB#$BA#$FB#$E4#$E0
    + #$ED' '#$E0#$EB#$FB#$EF', '#$8D#$E0#$E9#$F2#$E0' '#$B3#$F1#$EA#$E5' '#$9D
    + #$EE#$F1#$F3' '#$F2#$E0#$BE#$E4#$E0#$BE#$FB#$E7'. '#$D2#$B3#$EB#$E4#$B3
    + ' (%) '#$E6#$BC#$ED#$E5' '#$E1#$E0#$F1#$9D#$E0' '#$EF#$E0#$F0#$E0#$EC#$E5
    + #$F2#$F0#$EB#$E5#$F0#$E4#$B3' '#$EA#$E5#$E9#$B3#$ED' '#$C6#$BF#$E9#$E5' '#$EF
    + #$E0#$F0#$E0#$EC#$E5#$F2#$F0#$EB#$E5#$F0#$B3#$ED#$E4#$E5' '#$B4#$E7#$E3
    + #$E5#$F0#$F2#$F3#$E3#$E5' '#$E1#$EE#$EB#$E0#$E4#$FB'.'#$16#$C1#$B4#$EB#$B3
    + #$EC#$E4#$E5#$F0' '#$EA#$E5#$F1#$F2#$E5#$F1#$B3' '#$F2#$EE#$EB#$FB'.'#$1C
    + #$C1#$B4#$EB#$B3#$EC#$E3,
    #$E5' '#$EA#$E5#$EC#$B3#$ED#$E4#$E5' 16 MB '#$9D#$E0#$E6#$E5#$F2'.'#$14
    + #$C4#$E8#$F1#$EA#$B3#$E3#$E5' '#$E6#$E0#$E7#$F3' '#$9D#$E0#$F2#$E5#$F1#$B3
    + '.'#$1C#$C0#$EB#$E4#$FB#$EC#$E5#$ED' '#$E1#$EE#$F1' '#$EE#$F0#$FB#$ED#$E4
    + #$FB' '#$F2#$E0#$BE#$E4#$E0#$BE#$FB#$E7'.'#$16#$C1#$B4#$EB#$B3#$EC#$E4#$B3
    + ' '#$E6#$EE#$FE' '#$EA#$E5#$F0#$E5#$EA' '#$EF#$E5': '#$1F#$CE#$ED#$FB#$BE
    + ' '#$E1#$E0#$F0#$EB#$FB#$9D' '#$E4#$E5#$F0#$E5#$EA#$F2#$E5#$F0#$B3' '#$E6
    + #$EE#$BA#$E0#$EB#$E0#$E4#$FB'.`OS/2-0 '#$E6#$BF#$EA#$F2#$E5#$F3' '#$E0#$E9
    + #$EC#$E0#$BA#$FB' '#$BF#$F8#$B3#$ED' '#$E4#$E8#$F1#$EA#$B3#$ED#$B3#$BE' '#$E1
    + #$E0#$F1#$FB' (2 MB) '#$E1#$EE#$F1' '#$E1#$EE#$EB#$F3#$FB' '#$EA#$E5#$F0
    + #$E5#$EA': '#$E1#$B4#$EB#$B3#$EC#$E4#$E5#$F0#$E4#$B3' '#$E6#$EE#$E9#$FB
    + #$EF', '#$9D#$E0#$E9#$F2#$E0' '#$E6#$E0#$F1#$E0#$BE#$FB#$E7'.6HPFS '#$E1
    + #$B4#$EB#$B3#$EC#$B3#$ED' (07h) '#$F2#$E0#$BE#$E4#$E0#$BE#$FB#$E7' '#$ED,
    #$E5#$EC#$E5#$F1#$E5' '#$E1#$EE#$F1' '#$EE#$F0#$FB#$ED#$E4#$E0' '#$E6#$E0
    + #$F1#$E0#$BE#$FB#$E7'.'#$1F#$CF#$B3#$F8#$B3#$EC#$E4#$E5#$F3' '#$F1#$BC#$F2
    + #$F1#$B3#$E7' '#$E0#$FF#$9D#$F2#$E0#$EB#$E4#$FB' ('#$9D#$E0#$F2#$E5' F'#$C1
    + #$B3#$F0#$B3#$ED#$F8#$B3' '#$9D#$E0#$F2#$F2#$FB' '#$E4#$E8#$F1#$EA#$B3#$E4
    + #$E5' '#$E1#$EE#$F1' '#$EE#$F0#$FB#$ED' '#$E6#$EE#$9D': '#$EA#$E5#$BE#$E5
    + #$E9#$F2#$B3#$EB#$E3#$E5#$ED' '#$EE#$F0#$ED#$E0#$F2#$F3#$E4#$FB' '#$EF#$E0
    + #$E9#$E4#$E0#$EB#$E0#$ED#$FB#$BE#$FB#$E7'.'#$15' CD-ROM-'#$E4#$E0' '#$F2
    + #$E0#$E1#$FB#$EB#$EC#$E0#$E4#$FB'.,'#$C6#$BF#$EA#$F2#$E5#$F3' '#$E0#$E9
    + #$EC#$E0#$BA#$FB' ('#$E4#$E8#$F1#$EA#$B3#$ED#$B3#$BE' '#$E1#$E0#$F1#$FB
    + ') '#$F2#$FB#$EC' '#$EA#$B3#$F8#$EA#$E5#$ED#$F2#$E0#$E9'.'#$11' '#$EE#$9D
    + #$F3' '#$EC#$BF#$EC#$EA#$B3#$ED' '#$E5#$EC#$E5#$F1'.'#$14#$CA#$B4#$F8#$B3
    + #$F0#$F3' '#$EC#$BF#$EC#$EA#$B3#$ED' '#$E5#$EC#$E5#$F1': $'#$C4#$E8#$F1
    + #$EA' '#$F2#$EE#$EB#$FB' '#$ED#$E5#$EC#$E5#$F1#$E5' '#$E6#$E0,
    #$E7#$F3#$E4#$E0#$ED' '#$9D#$EE#$F0#$BA#$E0#$EB#$BA#$E0#$ED': '#$1C'CONFIG.SYS '#$E6
    + #$E0#$E7#$F3' '#$EC#$BF#$EC#$EA#$B3#$ED' '#$E5#$EC#$E5#$F1'.'#$16#$C4#$E8
    + #$F1#$EA#$B3#$ED#$B3#$BE' '#$E6#$BF#$EA#$F2#$E5#$F3' '#$E0#$E9#$EC#$E0#$BA
    + #$FB#$B4#$CC#$BC#$ED#$E4#$E5#$F0#$E4#$B3' '#$EA#$B4#$F0#$F3' '#$BF#$F8#$B3
    + #$ED' '#$F2#$E0#$BE#$E4#$E0#$F3#$E4#$FB#$BE' '#$E1#$E5#$EB#$E3#$B3#$F8#$E5
    + #$F1#$B3#$ED' '#$ED#$E5#$EC#$E5#$F1#$E5' '#$E0#$F2#$E0#$F3#$FB#$ED' '#$F2
    + #$E0#$BE#$E4#$E0#$BE#$FB#$E7'; '#$EA#$B4#$F0#$F1#$E5#$F2#$EA#$B3#$EB#$E5
    + #$F0#$B3' '#$E1#$E0#$F0' '#$B4#$F0#$B3#$F1#$F2#$E5#$F0' '#$EA#$B4#$F0#$F1
    + #$E5#$F2#$EA#$B3' '#$EF#$E5#$F0#$ED#$E5#$EB#$E5#$F0#$B3#$EC#$E5#$ED' '#$B4
    + #$E7#$E3#$E5#$F0#$F2#$B3#$EB#$E5#$E4#$B3'. '#$D2#$B3#$EB' CONFIG.SYS '#$F4
    + #$E0#$E9#$EB#$FB#$ED#$E4#$E0#$BA#$FB' SET LANGUAGE= '#$E6#$EE#$EB#$FB#$ED
    + #$E0' '#$E0#$E9#$ED#$E0#$EB#$E0#$E4#$FB'.'#$81'OS/',
    '2-0 '#$ED#$E5#$E3#$B3#$E7#$E3#$B3' HPFS '#$E1#$B4#$EB#$B3#$EC#$B3#$ED#$E5
    + ' (07h) '#$EE#$F0#$ED#$E0#$F2#$FB#$EB#$E0#$E4#$FB'. '#$C4#$E8#$F1#$EA#$B3
    + #$ED#$B3#$BE' '#$E0#$EB#$BA#$E0#$F8#$9D#$FB' 4 MB-'#$FB' '#$E6#$BF#$EA#$F2
    + #$E5#$F3' '#$E0#$E9#$EC#$E0#$BA#$FB' '#$BF#$F8#$B3#$ED' '#$E1#$EE#$F1' '#$9D
    + #$E0#$EB#$E0#$E4#$FB' (OS2LDR, OS2KRNL, HPFS.IFS).'#$A9#$A3#$E4#$E5#$EF
    + #$EA#$B3#$F1#$B3' - HPFS, OS/2 '#$F4#$E0#$E9#$EB#$E4#$FB#$9D' '#$E6#$BF
    + #$E9#$E5#$F1#$B3'. NTFS Windows '#$E6#$BC#$ED#$E5' Linux-'#$EF#$E5#$ED' '#$F4
    + #$E0#$E9#$EB' '#$E0#$EB#$EC#$E0#$F1#$F3#$E4#$FB' '#$E6#$E5#$BE#$B3#$EB#$E4
    + #$E5#$F2#$E5#$E4#$B3'; OS/2-0 '#$E5#$EA#$E5#$F3#$B3#$ED#$E5#$ED' '#$E4#$E5
    + ' '#$B3#$F1#$EA#$E5' '#$9D#$EE#$F1#$FB#$EB#$E0#$E4#$FB'. ',
    #$CF#$B3#$F8#$B3#$EC#$E4#$E5#$EC#$E5#$F3': '#$F4#$E0#$E9#$EB#$E4#$E0#$F0
    + #$E4#$FB' '#$F1#$E0#$9D#$F2#$E0#$EF' '#$9D#$E0#$E9#$F2#$E0' '#$EE#$F0#$ED
    + #$E0#$F2#$F3'.8'#$D2#$B3#$ED#$F2#$F3#$B3#$F0#$E4#$B3' '#$ED#$E5#$EC#$E5
    + #$F1#$E5' Tab '#$E6#$BC#$ED#$E5' Enter '#$EF#$E5#$F0#$ED#$E5#$EB#$E5#$F0
    + #$B3#$ED' '#$EF#$E0#$E9#$E4#$E0#$EB#$E0#$ED#$FB#$BE#$FB#$E7'.6'#$CE#$F0
    + #$ED#$E0#$F2#$F3#$E4#$E0#$ED' '#$F8#$FB#$BA#$FB#$EF', '#$EA#$EE#$EC#$EF
    + #$FC#$FE#$F2#$E5#$F0#$E4#$B3' '#$9D#$E0#$E9#$F2#$E0' '#$B3#$F1#$EA#$E5' '#$9D
    + #$EE#$F1#$F3' '#$EA#$E5#$F0#$E5#$EA' '#$EF#$E5'?:'#$C1#$B4#$EB#$B3#$EC#$E4
    + #$B3' '#$EF#$B3#$F8#$B3#$EC#$E4#$E5#$F3' '#$EA#$E5#$F0#$E5#$EA' '#$EF#$E5
    + '? '#$CE#$ED#$FB#$BE' '#$E1#$E0#$F0#$EB#$FB#$9D' '#$E4#$E5#$F0#$E5#$EA#$F2
    + #$E5#$F0#$B3' '#$E6#$EE#$BA#$E0#$EB#$E0#$E4#$FB'.'#$1C#$CF#$B3#$F8#$B3#$EC
    + #$E4#$E5#$EB#$F3#$E4#$E5', '#$EA#$BF#$F2#$E5' '#$F2#$A2#$F0#$FB#$BE#$FB
    + #$E7'...'#$05#$D0'alis'#$0A'Klavi',
    'at'#$FB'ra'#$05'Kalba'#$04'Pel'#$EB' Nuosekli'#$F8'j'#$F8' '#$E1'rengini'#$F8
    + ' palaikymas'#$13'Pagrindinis ekranas'#$10'Antrinis ekranas'#$1E'I'#$F0
    + 'pl'#$EB'stinis energijos valdymas'#$11'PCMCIA palaikymas'#$11'CD-ROM palaikymas'#$0D
    + 'Spausdintuvas'#39'Daugialyp'#$EB's terp'#$EB's '#$E1'rengini'#$F8' palaikymas'#$19
    + 'SCSI adapteri'#$F8' palaikymas'#$15'Palaikymas ne'#$E1'diegta',
    's'#$17'PS/2 '#$FE'ymiklio '#$E1'renginys'#$08'Be pel'#$EB's'#$09'spalvotas'#$04
    + 'N'#$EB'ra'#$13'Palaikymas '#$E1'diegtas'#$04'Kita'#$1B'Prijungt'#$F8' spausdintuv'#$F8
    + ' n'#$EB'ra'#$15'Automatinis aptikimas'#$0F'OS/2-0 diegimas'#$05'Atgal'#$07
    + #$DE'inynas'#$0B'I'#$F0'pl'#$EB'stinis'#$0C'Laisva vieta'#$0E'paleid'#$FE
    + 'iamasis'#$08'At'#$F0'aukti'#$06'Sveiki'#$16'Sistemos konfig'#$FB'racija'#$1A
    + 'Stand'#$FE'iojo disko ska',
    'idymas'#$0C'Formatavimas'#$17'Komponent'#$F8' pasirinkimas'#$10'Fail'#$F8
    + ' perk'#$EB'limas'#$10'Diegimas baigtas'#$12'Paprastas diegimas'#$14'I'#$F0
    + 'pl'#$EB'stinis diegimas'#$06'I'#$F0'eiti'#$07'Sukurti'#$08'I'#$F0'trinti'#$14
    + 'Diegti '#$E1' '#$F0#$E1' skaidin'#$E1#$0C'Kitas diskas-HPFS - na'#$F0'ioji fail'#$F8
    + ' sistema (rekomenduojama),NTFS - bendra su Windows ir Linu',
    'x (NTFS.IFS)7FAT32 - skaitoma visur: DOS, Windows, Linux (FAT32.IFS)7Neformatuoti: palikti esamus failus (HPFS, NTFS, FAT32)'#$0A
    + 'Formatuoti&Bazin'#$EB' sistema ir Presentation Manager*Darbalaukis (Workplace Shell) ir LaunchPad,Paslaug'#$F8
    + ' programos (ATTRIB, XCOPY, E',
    'DLIN...)(Bibliotek'#$F8' bandymo programos (TEST*.EXE)#Virtualusis diskas atmintyje (4 MB)F'#$DE
    + 'aidimai ir pramogos (Klondike, '#$D0'achmatai, Astromancie, Onirologie...)MDaugialyp'#$EB
    + ' terp'#$EB' (Skaitmeninis garsas, MP3 grotuvas, Notator, garso plok'#$F0
    + 't'#$EB's)CTCP/IP tinklas (PRO',
    '/1000, PCnet ; Outlink, SMB tinklo diskai, PING)'#$06'Diegti'#$11'Paleisti i'#$F0
    + ' naujo'#$16'Sveiki atvyk'#$E6' '#$E1' OS/2-0v'#$D0'i programa '#$E1'diegia OS/2-0 '#$E1
    + ' kompiuterio stand'#$F8'j'#$E1' disk'#$E0'. V'#$EB'liau OS/2-0 bus paleid'#$FE
    + 'iama i'#$F0' stand'#$FE'iojo disko, be CD-ROM.'#$E0'Paprastas diegimas: OS/2-0 naudoja pir',
    'm'#$E0'j'#$E1' stand'#$F8'j'#$E1' disk'#$E0' (esam'#$E0' HPFS skaidin'#$E1
    + ' arba vis'#$E0' laisv'#$E0' viet'#$E0') ir numatytuosius pasirinkimus. I'#$F0
    + 'pl'#$EB'stinis diegimas: j'#$FB's patys skaidote disk'#$E0' ir pasirenkate formatavim'#$E0
    + ' bei komponentus.&Nerastas IDE ar SATA standusis diskas.'#$9F'Jei toliau nurodyti aparatin',
    #$EB's '#$E1'rangos ir '#$F0'alies pasirinkimai teisingi, pasirinkite Gerai. Nor'#$EB
    + 'dami pakeisti pasirinkim'#$E0', pasirinkite '#$F0'alia esan'#$E8'i'#$E0
    + ' piktogram'#$E0'.'#$16'Regioniniai nustatymai'#$07'Sistema'#$1C#$D0'iuo metu '#$E1
    + 'diegti '#$E1'renginiai'#$94'Pasirinkite skaidin'#$E1', '#$E1' kur'#$E1
    + ' bus diegiama OS/2-0. Nor'#$EB'dami suk',
    'urti HPFS skaidin'#$E1', pasirinkite laisv'#$E0' viet'#$E0', '#$E1'veskite dyd'#$E1
    + ' MB ir pasirinkite Sukurti."N'#$EB'ra IDE ar SATA stand'#$FE'iojo disko.'#$07
    + 'Diskas "Skaidinys / tipas / diskas / dydis'#$0B'Dydis (MB):'#$17'Pasirinktas skaidinys: '#$07
    + 'diskas '#$0E'Fail'#$F8' sistema:'#$0A'Tomo '#$FE'ym'#$EB'::'#$C1'sp'#$EB
    + 'jimas: formatuo',
    'jant i'#$F0'trinami visi skaidinio duomenys.2Pasirinkite OS/2-0 komponentus, diegiamus '#$E1
    + ' disk'#$E0' '#$0F'Reikia vietos: '#$10'Laisvos vietos: #Failai perkeliami '#$E1
    + ' stand'#$F8'j'#$E1' disk'#$E0'.'#$0C'Palaukite...'#$12'Dabartinis failas:'#$12
    + 'Diegimas nepavyko.'#$18'OS/2-0 diegimas baigtas.'#$14' fail'#$F8' nukopijuota',
    ' (CStandusis diskas dabar paleid'#$FE'ia OS/2-0: skaidinys % bus diskas C:.'#$88
    + 'I'#$F0'imkite CD-ROM i'#$F0' '#$E1'renginio ir pasirinkite Paleisti i'#$F0
    + ' naujo. Kalb'#$E0' (%) ir kitus nustatymus v'#$EB'liau galima keisti Sistemos nustatymuose.'#$18
    + 'Skaidini'#$F8' lentel'#$EB' pilna.'#$1D'Skaidiniui reikia ben',
    't 16 MB.'#$14'Disko ra'#$F0'ymo klaida.$Pirmiausia pasirinkite laisv'#$E0
    + ' viet'#$E0'.'#$12'I'#$F0'trinti skaidin'#$E1' '#$1E'Visi jo duomenys bus prarasti.lDisko prad'#$FE
    + 'ia (2 MB) turi b'#$FB'ti laisva OS/2-0 paleidimo sri'#$E8'iai: i'#$F0'trinkite ir i'#$F0
    + ' naujo sukurkite skaidinius.CPasirinkite HPFS skaidin'#$E1' (0',
    '7h) arba sukurkite j'#$E1' laisvoje vietoje.'#$1C'Formatuoti nepavyko (klaida OPirmajame stand'#$FE
    + 'iajame diske n'#$EB'ra laisvos vietos: naudokite i'#$F0'pl'#$EB'stin'#$E1
    + ' diegim'#$E0'.'#$17' nerastas CD-ROM diske.*Paleidimo sritis (disko prad'#$FE
    + 'ia) per ma'#$FE'a.'#$17' ne'#$E1'manoma perskaityti.'#$16'Ne'#$E1'manoma nuko',
    'pijuoti *Diskas pilnas arba apsaugotas nuo ra'#$F0'ymo: '#$1D'Ne'#$E1'manoma '#$E1
    + 'ra'#$F0'yti CONFIG.SYS.'#$16'Disko paleidimo sritis'#$A4'Pasirinkite piktogram'#$E0
    + ' arba pasirinkimo pavadinim'#$E0', kad pamatytum'#$EB'te reik'#$F0'mes; laukai su rodykl'#$EB
    + 'mis kei'#$E8'iami rodykl'#$EB'mis. Kalba tampa SET LANGUAGE= fa',
    'ile CONFIG.SYS.{OS/2-0 diegiama '#$E1' pirmin'#$E1' HPFS skaidin'#$E1' (07h). Pirmi 4 MB disko lieka laisvi paleidimo sri'#$E8
    + 'iai (OS2LDR, OS2KRNL, HPFS.IFS).'#$B3'Numatytoji yra HPFS, OS/2 fail'#$F8
    + ' sistema. NTFS palengvina keitim'#$E0'si failais su Windows ir Linux; OS/2-0 pasileid'#$FE
    + 'ia',
    ' i'#$F0' abiej'#$F8'. Neformatuoti: pakartotinis diegimas paliekant failus.*Naudokite pel'#$E6
    + ' arba Tab ir Enter klavi'#$F0'us./Baigti diegim'#$E0' ir paleisti kompiuter'#$E1
    + ' i'#$F0' naujo?3Formatuoti skaidin'#$E1'? Visi jo duomenys bus prarasti.'#$1A
    + 'Formatuojama, palaukite...'#$06'Negara'#$0D'Papan kekun',
    'ci'#$06'Bahasa'#$07'Tetikus'#$17'Dukungan peranti serial'#$0B'Skrin utama'#$0B
    + 'Skrin kedua'#$17'Manajemen daya lanjutan'#$0F'Dukungan PCMCIA'#$17'Dukungan peranti CD-ROM'#$08
    + 'Pencetak'#$1B'Dukungan peranti multimedia'#$15'Dukungan adaptor SCSI'#$18
    + 'Tiada dukungan terpasang'#$15'Peranti penunjuk PS/2'#$0D'Tanpa tetikus'#$05
    + 'warn',
    'a'#$05'Tiada'#$12'Dukungan terpasang'#$07'Lainnya'#$18'Tiada pencetak terhubung'#$10
    + 'Deteksi otomatis'#$11'Pemasangan OS/2-0'#$07'Kembali'#$07'Bantuan'#$09
    + 'Diperluas'#$0C'Ruang kosong'#$10'boleh dijalankan'#$05'Batal'#$0E'Selamat datang'#$12
    + 'Konfigurasi sistem'#$16'Partisyen cakera keras'#$0B'Pemformatan'#$0E'Pilih komponen'#$0D
    + 'Menyalin fail',
    #$12'Pemasangan selesai'#$10'Pemasangan mudah'#$13'Pemasangan lanjutan'#$06
    + 'Keluar'#$05'Cipta'#$05'Padam'#$17'Pasang di partisyen ini'#$11'Cakera berikutnya1HPFS - sistem fail berkinerja tinggi (disarankan)3NTFS - dipakai bersama Windows dan Linux (NTFS.IFS)=FAT32 - terbaca di mana saja: DOS,',
    ' Windows, Linux (FAT32.IFS)7Jangan format: simpan fail yang ada (HPFS, NTFS, FAT32)'#$06
    + 'Format%Sistem dasar dan Presentation Manager'#39'Desktop (Workplace Shell) dan LaunchPad"Utilitas (ATTRIB, XCOPY, EDLIN...)'#$1F
    + 'Program uji pustaka (TEST*.EXE)'#$1F'Cakera virtual di ',
    'memori (4 MB)CPermainan dan hiburan (Klondike, Catur, Astromancie, Onirologie...)<Multimedia (Audio digital, Pemain MP3, Notator, kartu suara)HRangkaian TCP/IP (PRO/1000, PCnet ; Outlink, pemacu rangkaian SMB, PING)'#$06
    + 'Pasang'#$0E'Mulakan semula'#$18'Selamat datang k',
    'e OS/2-0'#$80'Program ini memasang OS/2-0 pada cakera keras komputer anda. Selepas itu OS/2-0 akan dijalankan dari cakera keras, tanpa CD-ROM.'#$CF
    + 'Pemasangan mudah: OS/2-0 menggunakan cakera keras pertama (partisyen HPFS yang ada atau semua ruang kosong) dan pili',
    'han lalai. Pemasangan lanjutan: anda membahagikan cakera serta memilih format dan komponen.*Tidak dijumpai cakera keras IDE atau SATA.vJika pilihan peranti keras dan negara berikut sudah benar, pilih OK. Untuk mengubah pilihan, pilih ikon di sebelahnya.'#$05,
    'Lokal'#$06'Sistem!Peranti yang terpasang semasa ini'#$8B'Pilih partisyen tempat OS/2-0 akan dipasang. Untuk mencipta partisyen HPFS, pilih ruang kosong, ketik ukurannya dalam MB, lalu pilih Cipta.!Tiada cakera keras IDE atau SATA.'#$07
    + 'Cakera #Partisyen / jenis / pemac',
    'u / ukuran'#$0C'Ukuran (MB):'#$14'Partisyen terpilih: '#$07'cakera '#$0C
    + 'Sistem fail:'#$0D'Label volume::Peringatan: pemformatan memadam semua data pada partisyen.5Pilih komponen OS/2-0 yang akan dipasang pada pemacu '#$12
    + 'Ruang diperlukan: '#$10'Ruang tersedia: #Menyalin fail ke cakera k',
    'eras anda.'#$0E'Sila tunggu...'#$10'Fail semasa ini:'#$11'Pemasangan gagal.'#$1A
    + 'Pemasangan OS/2-0 selesai.'#$0F' fail disalin (ICakera keras kini menjalankan OS/2-0: partisyen % akan menjadi pemacu C:.}Keluarkan CD-ROM dari pemacu, lalu pilih Mulakan semula. Bahasa (%) dan teta',
    'pan lain boleh diubah kemudian di Tetapan sistem.'#$16'Tabel partisyen penuh..Partisyen memerlukan sekurang-kurangnya 16 MB.'#$15
    + 'Ralat menulis cakera.'#$1A'Pilih ruang kosong dahulu.'#$10'Padam partisyen '#$1A
    + 'Semua datanya akan hilang.YAwal cakera harus kosong (2 MB) untuk are',
    'a boot OS/2-0: padam dan cipta semula partisyen.<Pilih partisyen HPFS (07h), atau cipta satu di ruang kosong.'#$19
    + 'Pemformatan gagal (ralat JTiada ruang kosong pada cakera keras pertama: gunakan Pemasangan lanjutan.'#$1A
    + ' tidak dijumpai di CD-ROM.&Area boot (awal ',
    'cakera) terlalu kecil.'#$14' tidak boleh dibaca.'#$15'Tidak boleh menyalin (Cakera penuh atau tidak boleh ditulisi: '#$1F
    + 'Tidak boleh menulis CONFIG.SYS.'#$10'Area boot cakera'#$93'Pilih ikon atau judul suatu pilihan untuk melihat nilainya; kolom berpanah berubah dengan butang p',
    'anah. Bahasa menjadi SET LANGUAGE= di CONFIG.SYS.'#$83'OS/2-0 dipasang pada partisyen primer HPFS (07h). 4 MB pertama cakera dibiarkan kosong untuk area boot (OS2LDR, OS2KRNL, HPFS.IFS).'#$B1
    + 'HPFS, sistem fail OS/2, adalah lalai. NTFS memudahkan berbagi fail denga',
    'n Windows dan Linux; OS/2-0 boleh dijalankan dari keduanya. Jangan format: pasang semula dan simpan fail.$Gunakan tetikus, atau Tab dan Enter.5Keluar dari pemasangan dan memulakan semula komputer?,Format partisyen? Semua datanya akan hilang.'#$19
    + 'Memformat, s',
    'ila tunggu...'#$06#$CF#$DA#$BA#$E8#$CD#$A2#$07#$B3#$DC#$CA#$E5#$82#$BF
    + #$E8#$03#$CB#$DA#$D6#$04#$CC#$86#$D7#$E8#$14#$D7#$DC#$CF#$DB#$CD#$83' '#$A8
    + #$C8#$B3#$CF#$C1' '#$C8#$DB#$C6#$E8#$C2#$DD#$C1#$0E#$C8#$E8#$CF#$C5#$DA
    + #$C6' '#$D7#$E8#$B3#$E8#$CF#$DC#$81#$0E#$CF#$C1#$E8#$BD#$DA#$A2' '#$D7#$E8
    + #$B3#$E8#$CF#$DC#$81#$19#$D4#$DB#$C8#$DD#$D1#$CC#$DA#$CD' '#$A9#$82#$BA
    + #$E8#$BA' '#$C6#$DB#$CD#$C6#$E8#$C2#$E8#$CF#$C1#$A2#$0E'PCMCIA '#$C8#$DB
    + #$C6#$E8#$C2#$DD#$C1#$0E'CD-ROM '#$C8#$DB#$C6#$E8#$C2#$DD#$C1#$08#$C8#$E8
    + #$CF#$DB#$C6#$E8#$D0#$82#$19#$CC#$84#$BD#$E8#$BD#$DB#$CC#$DC#$BF#$DB#$CD
    + ' '#$A8#$C8#$B3#$CF#$C1' '#$C8#$DB#$C6#$E8#$C2#$DD#$C1#$16'SCSI '#$A4#$BF
    + #$DA#$C8#$E8#$D0#$E8#$D0#$82' '#$C8#$DB#$C6#$E8#$C2#$DD#$C1#$1F#$C8#$DB
    + #$C6#$E8#$C2#$DD#$C1' '#$A6#$81#$D7#$E8#$D0#$E8#$D0#$DA#$84' '#$B8#$E0#$CD
    + #$E8#$C2#$DB#$BD#$E8#$BD#$DB#$D1#$E8#$D1#$16'PS/2 '#$C8#$E5#$CD#$DB#$C6
    + #$E8#$D0#$DB#$B7#$E8' '#$A8#$C8#$B3,
    #$CF#$C1#$A2#$09#$CC#$86#$D7#$E8' '#$A6#$D1#$E8#$D1#$04#$C6#$DB#$D0#$A2
    + #$0A#$AF#$C6#$E8#$C6#$DD#$CC#$DB#$D1#$E8#$D1#$18#$C8#$DB#$C6#$E8#$C2#$DD
    + #$C1' '#$A6#$81#$D7#$E8#$D0#$E8#$D0#$DA#$84' '#$B8#$E0#$CD#$E8#$C2#$DD#$09
    + #$CC#$D0#$E8#$D0#$DD#$D2#$E8#$D2#$D4#$1B#$C8#$E8#$CF#$DB#$C6#$E8#$D0#$82
    + ' '#$B6#$BD#$DB#$C8#$E8#$C8#$DB#$B8#$E8#$B8#$DB#$BD#$E8#$BD#$DB#$D1#$E8
    + #$D1#$0F#$D7#$E8#$D4#$CD#$A2' '#$B3#$C1#$E8#$BD#$E0#$C2#$E8#$C2#$83#$13
    + 'OS/2-0 '#$A6#$81#$D7#$E8#$D0#$E8#$D0#$DA#$D2#$E1#$D6#$81#$0A#$C8#$DB#$C6
    + #$E8#$C6#$E5#$BD#$E8#$BD#$E8#$05#$D7#$D8#$DA#$CD#$A2#$0A#$D4#$DB#$C8#$DD
    + #$D1#$DC#$B3#$DF#$C2#$A2#$0A#$AF#$D3#$DB#$BC#$E8#$BC' '#$A6#$BD#$A2#$14
    + #$CA#$DE#$BD#$E8#$BD#$E8' '#$B8#$E0#$CD#$E8#$CD#$DA#$D4#$DD#$C6#$E8#$C6
    + #$C2#$E8#$0A#$D0#$C4#$E8#$C4#$DA#$B3#$E8#$B3#$DD#$B3#$07#$D7#$E8#$D4#$DA
    + #$B5#$C2#$A2#$12#$D7#$DB#$D7#$E8#$D0#$E8#$D0#$A2' '#$B3#$E8#$CF#$CC#$DC
    + #$B3#$CF#$C1#$A2#$13#$D8#$DA#$82#$BF#$E8' '#$BF#$DB#$D7#$E8#$B3#$E8' '#$D4
    + #$DB#$CB#$BA#$C6#$A2#$09#$C9#$E5#$82#$CC#$DA#$D0#$E8,
    #$D0#$E8#$15#$B6#$BD#$B3#$B7#$E8#$B7#$84' '#$C2#$DB#$CF#$BC#$E8#$BC#$E0
    + #$BD#$DD#$B3#$E8#$B3#$83#$0D#$C9#$CD#$D1#$DD#$B3#$84' '#$CC#$DA#$D0#$E8
    + #$D0#$83#$18#$A6#$81#$D7#$E8#$D0#$E8#$D0#$DA#$D2#$E1#$D6#$81' '#$C8#$DE
    + #$82#$C2#$E8#$C2#$DB#$CD#$DA#$CD#$DB#$11#$D1#$D2#$DB#$C2' '#$A6#$81#$D7
    + #$E8#$D0#$E8#$D0#$DA#$D2#$E1#$D6#$81#$12#$D4#$DB#$C8#$DD#$D1' '#$A6#$81
    + #$D7#$E8#$D0#$E8#$D0#$DA#$D2#$E1#$D6#$81#$0E#$C8#$DD#$D0#$C2#$E8#$C2#$DD
    + #$B3#$BD#$B3#$E8#$B3#$DD#$B3#$0B#$D7#$DF#$D6#$E8#$BD#$DB#$B3#$E8#$B3#$DD
    + #$B3#$0C#$A6#$D1#$E8#$D1#$DA#$C2#$DA#$B3#$E8#$B3#$DD#$B3#$1B#$A7' '#$CB
    + #$DA#$B5#$C2#$E8#$C2#$E8' '#$A6#$81#$D7#$E8#$D0#$E8#$D0#$DA#$84' '#$B8#$E0
    + #$CD#$E8#$CD#$DD#$B3#$0D#$A4#$BD#$DD#$C2#$E8#$C2' '#$BF#$DB#$D7#$E8#$B3
    + #$E8'(HPFS - '#$A8#$CD#$82#$C6#$E8#$C6' '#$D5#$E1#$D6#$DB' '#$C9#$CD#$83
    + ' '#$D7#$DB#$D7#$E8#$D0#$E8#$D0#$A2' ('#$D5#$DD#$C8#$DA#$82#$D5')5NTFS - Windows, Linux '#$AB
    + #$C6#$E8#$C6#$DB#$D4#$CD#$DD,
    #$CC#$DA#$CD#$DB' '#$C8#$B7#$E8#$B3#$DB#$BD#$83' (NTFS.IFS)@FAT32 - '#$AB
    + #$D1#$E8#$D1#$DA#$CD#$DB#$BD#$C2#$E8#$C2#$DD#$A2' '#$D4#$DA#$CD#$DB#$B3
    + #$E8#$B3#$DA#$A2': DOS, Windows, Linux (FAT32.IFS)7'#$C9#$E5#$82#$CC#$DA
    + #$D0#$E8#$D0#$E8' '#$D4#$E1#$C1#$E8#$BD': '#$C9#$CD#$D1#$DD#$B3#$84' '#$C6
    + #$DB#$D1#$C6#$DB#$82#$C2#$E8#$C2#$DD#$B3' (HPFS, NTFS, FAT32)'#$11#$C9#$E5
    + #$82#$CC#$DA#$D0#$E8#$D0#$E8' '#$B8#$E0#$CD#$E8#$CD#$DD#$B3#39#$A4#$BD#$DB
    + #$D7#$E8#$C3#$DA#$C6' '#$D7#$DB#$D7#$E8#$D0#$E8#$D0#$A2', Presentation Manager)'#$BF
    + #$E0#$D7#$E8#$B3#$E8#$BD#$E5#$C8#$E8#$C8#$E8' (Workplace Shell), LaunchPad#'#$A8
    + #$C8#$B3#$CF#$C1#$B7#$E8#$B7#$84,
    ' (ATTRIB, XCOPY, EDLIN...)('#$D1#$E2#$CA#$E8#$CF#$D0#$DB' '#$C8#$CF#$DC
    + #$B3#$E8#$D6#$C1' '#$C8#$E8#$CF#$E5#$B5#$E8#$CF#$DA#$CC#$DD#$B3#$84' (TEST*.EXE) '#$CC
    + #$E0#$CC#$E8#$CC#$D0#$DB#$CD#$DB#$83' '#$D4#$E0#$82#$B8#$E8#$D4#$83' '#$BF
    + #$DB#$D7#$E8#$B3#$E8' (4 MB)<'#$B3#$D2#$DB#$B3#$84', '#$D4#$DB#$C6#$E5#$C4
    + #$A2' (Klondike, '#$B8#$E0#$D7#$E8#$D7#$E8', Astromancie, Onirologie...)='#$CC
    + #$84#$BD#$E8#$BD#$DB#$CC#$DC#$BF#$DB#$CD' ('#$BF#$DB#$BA#$DB#$D0#$E8#$D0
    + #$83' '#$D5#$CA#$E8#$C4#$A2', MP3 '#$C8#$E8#$D1#$E0#$CD#$82', Notator, '#$D5
    + #$CA#$E8#$C4' '#$B3#$DA#$82#$BF#$E8'):TCP/IP '#$D5#$DF#$A2#$B4#$D1' (PRO/1000, PCnet ',
    '; Outlink, SMB '#$BF#$E8#$CF#$E2#$D4#$E8', PING)'#$09#$A6#$81#$D7#$E8#$D0
    + #$E8#$D0#$DA#$84#$0E#$C8#$DD#$C6#$CF#$DA#$CF#$A2#$CB#$DB#$B3#$E8#$B3#$DD
    + #$B3#$15'OS/2-0 '#$D1#$E1#$B3#$E8#$B3#$E8' '#$D7#$E8#$D4#$DA#$B5#$C2#$A2
    + 'v'#$A7' '#$C8#$E8#$CF#$E5#$B5#$E8#$CF#$DA#$A2' OS/2-0 '#$D8#$DA#$82#$BF
    + #$E8' '#$BF#$DB#$D7#$E8#$B3#$DB#$83' '#$A6#$81#$D7#$E8#$D0#$E8#$D0#$DA#$84
    + ' '#$B8#$E0#$CD#$E8#$CD#$DD#$C6#$E8#$C6#$DD'. '#$C8#$DB#$C6#$E8#$C6#$DC
    + #$BD#$E8' CD-ROM '#$A6#$D1#$E8#$D1#$DA#$C2#$E0' OS/2-0 '#$D8#$DA#$82#$BF
    + #$E8' '#$BF#$DB#$D7#$E8#$B3#$DB#$83' '#$C6#$DB#$C6#$E8#$C6#$E8' '#$A5#$CF
    + #$A2#$CB#$DB#$B3#$E8#$B3#$DD#$A2'.'#$86#$D1#$D2#$DB#$C2#$A2': '#$A5#$C4
    + #$E8#$CD' '#$D8#$DA#$82#$BF#$E8' '#$BF#$DB#$D7#$E8#$B3#$DD#$A2' (HPFS '#$CB
    + #$DA#$B5#$A2' '#$A4#$D1#$E8#$D1#$E0#$B7#$E8#$B3#$DB#$83' '#$AF#$D3#$DB#$BC
    + #$E8#$BC' '#$A6#$BD#$A2')',
    ' '#$D7#$E8#$C3#$DB#$CF' '#$B0#$C8#$E8#$D6#$C6#$DD#$B3#$D2#$DD#$A2'. '#$D4
    + #$DB#$C8#$DD#$D1#$A2': '#$D4#$DB#$CB#$BA#$C6#$A2', '#$C9#$E5#$82#$CC#$DA
    + #$D0#$E8#$D0#$E8', '#$B6#$BD#$B3#$B7#$E8#$B7#$84' '#$C6#$DB#$B7#$E8#$B7
    + #$84' '#$C2#$DC#$CF#$DD#$CC#$DA#$C6#$DB#$B3#$E8#$B3#$DD#$A2'.0IDE '#$A4
    + #$D1#$E8#$D1#$E0#$B7#$E8#$B3#$DB#$83' SATA '#$D8#$DA#$82#$BF#$E8' '#$BF
    + #$DB#$D7#$E8#$B3#$E8' '#$B3#$C1#$E8#$BD#$E0#$C2#$E8#$C2#$DB#$CD#$DB#$D1
    + #$E8#$D1'.t'#$C2#$DA#$D3#$E0#$CD#$DD#$D2#$E8#$D2' '#$D8#$DA#$82#$BF#$E8
    + #$E8#$D4#$E0#$CD#$82', '#$CF#$DA#$BA#$E8#$CD' '#$B0#$C8#$E8#$D6#$C6#$DD
    + #$B3#$84' '#$D5#$CF#$DB#$CD#$E0#$B7#$E8#$B3#$DB#$83' OK '#$C2#$DB#$CF#$BC
    + #$E8#$BC#$E0#$BD#$DD#$B3#$E8#$B3#$DD#$B3'. '#$CC#$DA#$D0#$E8#$D0#$DA#$81
    + ' '#$A4#$C2#$DB#$C6#$E8#$D0#$E0' '#$A4#$BD#$DD#$C2#$E8#$C2#$DD#$D2#$E8#$D2
    + ' '#$B8#$DB#$D8#$E8#$C6#$A2' '#$C2#$DB#$CF#$BC#$E8#$BC#$E0#$BD#$DD#$B3#$E8
    + #$B3#$DD#$B3'.'#$16#$C8#$E8#$CF#$DA#$C4#$E1#$D5#$DB#$B3' '#$B3#$E8,
    #$CF#$CC#$DC#$B3#$CF#$C1#$B7#$E8#$B7#$84#$08#$D7#$DB#$D7#$E8#$D0#$E8#$D0
    + #$A2#$14#$A6#$C8#$E8#$C8#$E5#$D3#$DD#$D2#$E8#$D2' '#$A8#$C8#$B3#$CF#$C1
    + #$B7#$E8#$B7#$84'lOS/2-0 '#$C6#$DD#$D2#$E8#$D2' '#$CB#$DA#$B5#$A2' '#$C2
    + #$DB#$CF#$BC#$E8#$BC#$E0#$BD#$DD#$B3#$E8#$B3#$DD#$B3'. HPFS '#$CB#$DA#$B5
    + #$C2#$E8#$C2#$DB#$C6#$E8' '#$AF#$D3#$DB#$BC#$E8#$BC' '#$A6#$BD#$A2' '#$C2
    + #$DB#$CF#$BC#$E8#$BC#$E0#$BD#$DD#$C2#$E8#$C2#$E8', '#$D4#$D1#$DB#$C8#$E8
    + #$C8#$A2' MB '#$CD#$DB#$83' '#$C6#$83#$B3#$DB', '#$D7#$DF#$D6#$E8#$BD#$DB
    + #$B3#$E8#$B3#$DD#$B3'.&IDE '#$A4#$D1#$E8#$D1#$E0#$B7#$E8#$B3#$DB#$83' SATA '#$D8
    + #$DA#$82#$BF#$E8' '#$BF#$DB#$D7#$E8#$B3#$E8' '#$A6#$D1#$E8#$D1'.'#$07#$BF
    + #$DB#$D7#$E8#$B3#$E8' '#$1D#$CB#$DA#$B5#$A2' / '#$C2#$CF#$A2' / '#$BF#$E8
    + #$CF#$E2#$D4#$E8' / '#$D4#$D1#$DB#$C8#$E8#$C8#$A2#$0D#$D4#$D1#$DB#$C8#$E8
    + #$C8#$A2' (MB):'#$13#$C2#$DB#$CF#$BC#$E8#$BC#$E0#$BD#$DD#$C2#$E8#$C2' ',
    #$CB#$DA#$B5#$A2': '#$07#$BF#$DB#$D7#$E8#$B3#$E8' '#$0D#$C9#$CD#$83' '#$D7
    + #$DB#$D7#$E8#$D0#$E8#$D0#$A2':'#$0C#$D4#$E5#$D2#$E8#$CD#$A2' '#$C8#$E1#$CF
    + #$E8':9'#$D5#$E8#$CF#$C4#$E8#$C5#$DB#$B3#$E8#$B3#$DD#$B3': '#$C9#$E5#$82
    + #$CC#$DA#$D0#$E8#$D0#$E8' '#$CB#$DA#$B5#$C2#$E8#$C2#$E0' '#$AB#$D1#$E8#$D1
    + #$DA' '#$BF#$DA#$D0#$E8#$D0#$CD#$DD#$A2' '#$CC#$DA#$CD#$E8#$B3#$E8#$B3#$DD
    + #$A2'.'#39#$A7' '#$BF#$E8#$CF#$E2#$D4#$DB#$83' '#$A6#$81#$D7#$E8#$D0#$E8
    + #$D0#$DA#$84' '#$B8#$E0#$CD#$E8#$CD#$E1#$C1#$E8#$BD' '#$B6#$BD#$B3#$B7#$E8
    + #$B7#$84': '#$0E#$A5#$D4#$D5#$E8#$CD#$CC#$DA#$CD' '#$A6#$BD#$A2': '#$0D
    + #$D1#$CB#$E8#$CD#$CC#$DA#$CD' '#$A6#$BD#$A2': %'#$C9#$CD#$D1#$DD#$B3#$84
    + ' '#$D8#$DA#$82#$BF#$E8' '#$BF#$DB#$D7#$E8#$B3#$DB#$D1#$E1#$B3#$E8#$B3#$E8
    + ' '#$CC#$DA#$D0#$E8#$D0#$DD#$C6#$E8#$C6#$DD'.'#$17#$C4#$CD#$D4#$DA#$CD#$DB
    + ' '#$B3#$DA#$C2#$E8#$C2#$DB#$CF#$DB#$B3#$E8#$B3#$DD#$B3'...'#$0F#$A6#$C8
    + #$E8#$C8#$E5#$D3#$C2#$E8#$C2#$E0' '#$C9#$CD#$83':'#$1B#$A6#$81#$D7#$E8#$D0
    + #$E8#$D0,
    #$DA#$D2#$E1#$D6#$81' '#$C8#$CF#$DA#$BA#$CD#$C8#$E8#$C8#$E0#$BD#$E8#$BD
    + #$DD'. OS/2-0 '#$A6#$81#$D7#$E8#$D0#$E8#$D0#$DA#$D2#$E1#$D6#$81' '#$C8#$DE
    + #$82#$C2#$E8#$C2#$DB#$CD#$DA#$CD#$DB'.'#$11' '#$C9#$CD#$D1#$DD#$B3#$84' '#$C8
    + #$B3#$82#$C2#$E8#$C2#$DB' (:'#$A6#$C6#$DB' '#$D8#$DA#$82#$BF#$E8' '#$BF
    + #$DB#$D7#$E8#$B3#$E8' OS/2-0 '#$A5#$CF#$A2#$CB#$DB#$B3#$E8#$B3#$DD#$A2': '#$CB
    + #$DA#$B5#$A2' % '#$BF#$E8#$CF#$E2#$D4#$E8' C: '#$A5#$B3#$DD#$A2'.^'#$BF
    + #$E8#$CF#$E2#$D4#$DB#$83' '#$C6#$DB#$C6#$E8#$C6#$E8' CD-ROM '#$AB#$BD#$DD
    + #$C2#$E8#$C2#$E8' '#$C8#$DD#$C6#$CF#$DA#$CF#$A2#$CB#$DB#$B3#$E8#$B3#$DD
    + #$B3'. '#$CB#$DA#$D6' (%) '#$C8#$DB#$C6#$E8#$C6#$DC#$BD#$E8' '#$D7#$DB#$D7
    + #$E8#$D0#$E8#$D0#$A2' '#$B3#$E8#$CF#$CC#$DC#$B3#$CF#$C1#$C2#$E8#$C2#$DB
    + #$83' '#$CC#$DA#$D0#$E8#$D0#$DA#$A2'.'#$15#$D4#$DB#$CB#$BA#$C6' '#$C8#$BD
    + #$E8#$BD#$DB#$B3' '#$C6#$DB#$D0#$BC#$E8#$BC#$DD'.'#$1E#$CB#$DA#$B5#$C2#$E8
    + #$C2,
    #$DB#$C6#$E8' '#$B3#$DD#$D0#$BC#$E8#$BC#$C2#$E8' 16 MB '#$D4#$E1#$C1#$A2
    + '.'#$1A#$BF#$DB#$D7#$E8#$B3#$DB#$83' '#$AB#$D3#$DD#$C2#$DD#$C6#$E8#$C6#$C2
    + #$DB#$83' '#$C8#$DB#$D5#$B3#$E8'. '#$A5#$C4#$E8#$CD#$A2' '#$AF#$D3#$DB#$BC
    + #$E8#$BC' '#$A6#$BD#$A2' '#$C2#$DB#$CF#$BC#$E8#$BC#$E0#$BD#$DD#$B3#$E8#$B3
    + #$DD#$B3'.'#$13#$CB#$DA#$B5#$A2' '#$A6#$D1#$E8#$D1#$DA#$C2#$DA#$B3#$E8#$B3
    + #$C1#$E5': '#$1F#$A4#$C2#$DB#$D1#$E0' '#$AB#$D1#$E8#$D1#$DA' '#$BF#$DA#$D0
    + #$E8#$D0#$CD#$DD#$A2' '#$C6#$D6#$E8#$BD#$CC#$DA#$B3#$DD#$A2'.f'#$BF#$DB
    + #$D7#$E8#$B3#$DB#$C6#$E8#$D0#$E0' '#$C2#$DD#$BD#$B3#$E8#$B3#$A2' (2 MB) OS/2-0 '#$CA
    + #$DE#$BD#$E8#$BD#$E8' '#$A6#$BD#$C2#$E8#$C2#$DB#$C6#$E8' '#$AF#$D3#$DB#$BC
    + #$E8#$BC#$DB#$CF#$DB#$B3#$E8#$B3#$C1#$A2': '#$CB#$DA#$B5#$B7#$E8#$B7#$84
    + ' '#$CC#$DA#$CD#$E8#$B8#$E8#$B8#$E8' '#$D4#$DC#$C1#$E8#$BD#$DD#$A2' '#$D7
    + #$DF#$D6#$E8#$BD#$DB#$B3#$E8#$B3#$DD#$B3'.FHPFS '#$CB#$DA#$B5#$A2' (07h',
    ') '#$C2#$DB#$CF#$BC#$E8#$BC#$E0#$BD#$DD#$B3#$E8#$B3#$DD#$B3', '#$A4#$D1
    + #$E8#$D1#$E0#$B7#$E8#$B3#$DB#$83' '#$AF#$D3#$DB#$BC#$E8#$BC' '#$A6#$BD#$C2
    + #$E8#$C2#$DB#$83' '#$D7#$DF#$D6#$E8#$BD#$DB#$B3#$E8#$B3#$DD#$B3'.'#$18#$C9
    + #$E5#$82#$CC#$DA#$D0#$E8#$D0#$E8' '#$C8#$CF#$DA#$BA#$CD#$A2' ('#$C8#$DB
    + #$D5#$B3#$E8' B'#$A5#$C4#$E8#$CD' '#$D8#$DA#$82#$BF#$E8' '#$BF#$DB#$D7#$E8
    + #$B3#$DB#$83' '#$AF#$D3#$DB#$BC#$E8#$BC' '#$A6#$BD#$CC#$DB#$D1#$E8#$D1': '#$D4
    + #$DB#$C8#$DD#$D1' '#$A6#$81#$D7#$E8#$D0#$E8#$D0#$DA#$D2#$E1#$D6#$81' '#$A8
    + #$C8#$CD#$E5#$B5#$DB#$B3#$E8#$B3#$DD#$B3'.'#$19' CD-ROM '#$83' '#$B3#$C1
    + #$E8#$BD#$E0#$C2#$E8#$C2#$DB#$CD#$DB#$D1#$E8#$D1'..'#$CA#$DE#$BD#$E8#$BD
    + #$E8' '#$A6#$BD#$A2' ('#$BF#$DB#$D7#$E8#$B3#$DB#$C6#$E8#$D0#$E0' '#$C2#$DD
    + #$BD#$B3#$E8#$B3#$A2') '#$D4#$D2#$CF#$E0' '#$B8#$E0#$D0#$DD#$C2#$DA#$C1
    + #$E8'.'#$11' '#$D4#$DA#$CD#$DB#$B3#$E8#$B3#$DA#$C6#$DA#$B3#$DB#$D1#$E8#$D1
    + '.'#$10#$C8#$B3#$82#$C2#$E8#$C2#$DA#$C6#$DA#$B3#$DB#$D1#$E8#$D1,
    ': -'#$BF#$DB#$D7#$E8#$B3#$E8' '#$C6#$DB#$D0#$BC#$E8#$BC#$DD' '#$A4#$D1
    + #$E8#$D1#$E0#$B7#$E8#$B3#$DB#$83' '#$AB#$D3#$DD#$C2#$E8#$C2#$E8' '#$D7#$A2
    + #$CF#$B3#$E8#$D6#$DB#$C2#$A2': '#$18'CONFIG.SYS '#$AB#$D3#$DD#$C2#$DA#$C6
    + #$DA#$B3#$DB#$D1#$E8#$D1'.'#$15#$BF#$DB#$D7#$E8#$B3#$DB#$C6#$E8#$D0#$E0
    + ' '#$CA#$DE#$BD#$E8#$BD#$E8' '#$A6#$BD#$A2#$8A#$CC#$DE#$D1#$E8#$CD#$B7#$E8
    + #$B7#$84' '#$B3#$DA#$C1#$DA#$81' '#$B8#$DB#$D8#$E8#$C6#$A2' '#$A4#$D1#$E8
    + #$D1#$E0#$B7#$E8#$B3#$DB#$83' '#$C2#$D1#$B3#$E8#$B3#$E0#$BD#$E8#$BD#$E8
    + ' '#$C2#$DB#$CF#$BC#$E8#$BC#$E0#$BD#$DD#$B3#$E8#$B3#$DD#$B3'; '#$A4#$CC
    + #$E8#$C8#$E8' '#$CC#$C1#$E8#$BF#$D1#$B7#$E8#$B7#$84' '#$A4#$CC#$E8#$C8#$E8
    + ' '#$B3#$DC#$B3#$84' '#$B3#$E4#$C1#$E8#$BD#$E8' '#$CC#$DA#$D0#$DD#$A2'. '#$CB
    + #$DA#$D6' CONFIG.SYS '#$83' SET LANGUAGE= '#$A5#$B3#$DD#$A2'.'#$83'OS/2-0 '#$C8
    + #$E8#$CF#$DA#$C3#$CC#$DB#$B3' HPF',
    'S '#$CB#$DA#$B5#$C2#$E8#$C2#$E8' (07h) '#$A6#$81#$D7#$E8#$D0#$E8#$D0#$DA
    + #$84' '#$A5#$B3#$DD#$A2'. '#$BF#$DB#$D7#$E8#$B3#$DB#$C6#$E8#$D0#$E0' '#$A5
    + #$C4#$E8#$CD' 4 MB '#$CA#$DE#$BD#$E8#$BD#$E8' '#$A6#$BD#$C2#$E8#$C2#$DB
    + #$C6#$E8' '#$AF#$D3#$DB#$BC#$E8#$BC#$DB#$CF#$DB#$B3#$E8#$B3#$DD#$A2' (OS2LDR, OS2KRNL, HPFS.IFS).'#$8B
    + #$D7#$E8#$C3#$DB#$CF#$A2' HPFS. NTFS '#$83' Windows, Linux '#$C8#$B7#$E8
    + #$B3#$DB#$BD#$83' '#$AB#$D2#$DD#$C8#$E8#$C8#$A2'; OS/2-0 '#$CF#$C1#$E8#$BD
    + #$DB#$83' '#$C6#$DB#$C6#$E8#$C6#$DD#$A2' '#$A5#$CF#$A2#$CB#$DB#$B3#$E8#$B3
    + #$DD#$A2'. '#$C9#$E5#$82#$CC#$DA#$D0#$E8#$D0#$E8' '#$D4#$E1#$C1#$E8#$BD
    + ': '#$C9#$CD#$D1#$DD#$B3#$84' '#$C6#$DB#$D1#$C6#$DB#$82#$C2#$E8#$C2#$DB
    + ' '#$D4#$DC#$C1#$E8#$BD#$DD#$A2' '#$A6#$81#$D7#$E8#$D0#$E8#$D0#$DA#$84'.,'#$CC,
    #$86#$D7#$E8' '#$A4#$D1#$E8#$D1#$E0#$B7#$E8#$B3#$DB#$83' Tab, Enter '#$B3
    + #$DC#$B3#$84' '#$A8#$C8#$CD#$E5#$B5#$DB#$B3#$E8#$B3#$DD#$B3'./'#$A6#$81
    + #$D7#$E8#$D0#$E8#$D0#$DA#$D2#$E1#$D6#$81' '#$D4#$DB#$BD#$E8#$BD#$E8' '#$B3
    + #$CC#$E8#$C8#$E8#$CD#$DE#$BD#$E8#$BD#$82' '#$C8#$DD#$C6#$CF#$DA#$CF#$A2
    + #$CB#$DB#$B3#$E8#$B3#$C1#$E5'?7'#$CB#$DA#$B5#$A2' '#$C9#$E5#$82#$CC#$DA
    + #$D0#$E8#$D0#$E8' '#$B8#$E0#$CD#$E8#$CD#$C1#$E5'? '#$A4#$C2#$DB#$D1#$E0
    + ' '#$AB#$D1#$E8#$D1#$DA' '#$BF#$DA#$D0#$E8#$D0#$CD#$DD#$A2' '#$C6#$D6#$E8
    + #$BD#$CC#$DA#$B3#$DD#$A2'.&'#$C9#$E5#$82#$CC#$DA#$D0#$E8#$D0#$E8' '#$B8
    + #$E0#$CD#$E8#$CD#$DD#$C6#$E8#$C6#$DD', '#$B3#$DA#$C2#$E8#$C2#$DB#$CF#$DB
    + #$B3#$E8#$B3#$DD#$B3'...'#$03#$C4#$E1#$D5#$07#$B3#$DC#$CA#$E5#$CF#$E8#$BF
    + #$04#$CB#$DA#$D6#$DA#$04#$CC#$DA#$A8#$D7#$17#$D7#$DC#$CF#$DB#$CD#$D1' '#$A8
    + #$C8#$B3#$CF#$C1#$DA#$A2#$B8#$E1' '#$D7#$CC#$CF#$E8#$C3#$C6#$0D#$CC#$DD
    + #$B4#$E8#$CD' '#$D7#$E8#$B3#$E8#$CF#$DC#$C6#$0E#$C4#$DD#$CD#$E8#$CD#$CC
    + ' ',
    #$D7#$E8#$B3#$E8#$CF#$DC#$C6#$16#$C8#$E8#$CF#$B5#$C2' '#$A9#$CF#$E8#$BA
    + #$DA' '#$D4#$E8#$CD#$D4#$D7#$E8#$C3#$DA#$C8#$C6#$0D'PCMCIA '#$D7#$CC#$CF
    + #$E8#$C3#$C6#$0D'CD-ROM '#$D7#$CC#$CF#$E8#$C3#$C6#$07#$C8#$E8#$CF#$DB#$A2
    + #$BD#$CF#$1C#$CC#$D1#$E8#$BD#$DB#$CC#$DC#$BF#$DB#$CD#$DA' '#$A8#$C8#$B3
    + #$CF#$C1#$DA#$A2#$B8#$E1' '#$D7#$CC#$CF#$E8#$C3#$C6#$14'SCSI '#$A4#$E3#$BF
    + #$E3#$C8#$E8#$BD#$CF' '#$D7#$CC#$CF#$E8#$C3#$C6#$13#$D7#$CC#$CF#$E8#$C3
    + #$C6' '#$D7#$E8#$C3#$DA#$C8#$DB#$C2' '#$C6#$DA#$D8#$DC#$13'PS/2 '#$C8#$E7
    + #$A6#$A2#$BD#$DB#$A2#$B5' '#$A8#$C8#$B3#$CF#$C1#$09#$CC#$DA#$A8#$D7' '#$C6
    + #$DA#$D8#$DC#$05#$CF#$A2#$B5#$DC#$C2#$0B#$B3#$DA#$D8#$DC#$D8#$DC' '#$C6
    + #$DA#$D8#$DC#$0E#$D7#$CC#$CF#$E8#$C3#$C6' '#$D7#$E8#$C3#$DA#$C8#$DB#$C2
    + #$03#$A6#$C2#$CF#$1C#$B3#$E5#$C1#$C2#$DA#$D8#$DC' '#$C8#$E8#$CF#$DB#$A2
    + #$BD#$CF' '#$BA#$E5#$BF#$D1#$E1#$D1#$DA' '#$C6#$DA#$D8#$DC#$09#$D7#$E8#$D4
    + #$CD#$A2' '#$B0#$D2#$B4#$11'OS/2-0 '#$B8#$DC' '#$D7,
    #$E8#$C3#$DA#$C8#$C6#$DA#$04#$CC#$DA#$B5#$E1#$03#$CC#$C4#$C2#$09#$D4#$DB
    + #$D7#$E8#$C2#$DA#$CF#$DB#$C2#$0B#$CF#$DB#$B3#$DA#$CC#$DC' '#$BA#$DA#$B5
    + #$DA#$0A#$CA#$DE#$BD' '#$D8#$E5#$C1#$DA#$CF#$E1#$08#$CF#$C4#$E8#$C4' '#$B3
    + #$CF#$DA#$06#$D7#$E8#$D4#$DA#$B5#$C2#$0E#$C8#$E8#$CF#$C1#$DA#$D1#$DC' '#$D7
    + #$A2#$CF#$B8#$C6#$DA#$14#$D8#$DA#$CF#$E8#$BF' '#$BF#$DB#$D7#$E8#$B3#$B8
    + #$E1' '#$D4#$DB#$CB#$DA#$BA#$C6#$06#$C9#$E7#$CF#$CC#$E3#$BD#$0C#$B6#$BD
    + #$B3#$DA#$A2#$B8#$DC' '#$C6#$DB#$D4#$BF#$12#$C9#$DA#$CD#$D1#$DC#$A2#$B8
    + #$E1' '#$D8#$D7#$E8#$C2#$DA#$A2#$C2#$CF#$C1#$12#$D7#$E8#$C3#$DA#$C8#$C6
    + #$DA' '#$C8#$DE#$CF#$E8#$C1' '#$BB#$DA#$D1#$DC#$0C#$D7#$E5#$C8#$DC' '#$D7
    + #$E8#$C3#$DA#$C8#$C6#$DA#$0D#$C8#$E8#$CF#$B5#$C2' '#$D7#$E8#$C3#$DA#$C8
    + #$C6#$DA#$09#$CA#$DA#$D8#$E1#$CF' '#$C8#$BF#$DA#$08#$C2#$CD#$DA#$CF' '#$B3
    + #$CF#$DA#$04#$D8#$BD#$D4#$DA#$18#$CD#$DA' '#$D4#$DB#$CB#$DA#$BA#$C6#$DA
    + #$D4#$CF' '#$D7#$E8#$C3#$DA#$C8#$DB#$C2' '#$B3#$CF#$DA#$0B#$C8#$DD#$C0#$DC
    + #$D1' '#$BF#$DB#$D7#$E8#$B3'2HPFS - ',
    #$A8#$B8#$E8#$B8' '#$B3#$DA#$CF#$E8#$CD#$B3#$E8#$D6#$CC' '#$C9#$DA#$A6#$D1
    + ' '#$C8#$E8#$CF#$C1#$DA#$D1#$DC' ('#$D5#$DB#$C9#$DA#$CF#$D7' '#$B3#$E1#$D1
    + #$E1#$D1#$DC')0NTFS - Windows '#$A5#$C1#$DB' Linux '#$D7#$E5#$CA#$C2' '#$D7
    + #$DA#$CC#$DA#$CD#$DB#$B3' (NTFS.IFS);FAT32 - '#$D7#$CF#$E8#$D4#$C2#$E8#$CF
    + ' '#$D4#$DA#$B8#$C2#$DA' '#$CD#$E1#$C2#$E1': DOS, Windows, Linux (FAT32.IFS)8'#$C9
    + #$E7#$CF#$CC#$E3#$BD' '#$B3#$CF#$DE' '#$C6#$B3#$DA': '#$D7#$C5#$E8#$CD#$DA
    + #$B8#$E8#$CD#$DA' '#$C9#$DA#$CD#$D1#$DC' '#$BE#$E1#$D4#$DA' (HPFS, NTFS, FAT32)'#$0A
    + #$C9#$E7#$CF#$CC#$E3#$BD' '#$B3#$CF#$DA'$'#$CC#$DE#$D2' '#$C8#$E8#$CF#$C1
    + #$DA#$D1#$DC' '#$A5#$C1#$DB' Presentation Mana',
    'ger('#$BF#$E1#$D7#$E8#$B3#$BD#$E7#$C8' (Workplace Shell) '#$A5#$C1#$DB
    + ' LaunchPad#'#$A8#$C8#$CD#$DD#$B3#$E8#$C2#$C2#$DA' (ATTRIB, XCOPY, EDLIN...)$'#$D1
    + #$DA#$CD#$CA#$E8#$CF#$CF#$DC' '#$B8#$DA#$B8#$C1#$DC' '#$C8#$E8#$CF#$E5#$B5
    + #$E8#$CF#$DA#$CC' (TEST*.EXE)'#$1B#$CC#$E1#$CC#$CF#$DC#$C2#$DC#$D1' '#$A5
    + #$CB#$DA#$D7#$DC' '#$BF#$DB#$D7#$E8#$B3' (4 MB)?'#$B4#$E1#$D2' '#$A5#$C1
    + #$DB' '#$B3#$CF#$CC#$C1#$DE#$B3' (Klondike, '#$CA#$DD#$C4#$E8#$C5#$DB#$CA
    + #$D2', Astromancie, Onirologie...)<'#$CC#$D1#$E8#$BD#$DB#$CC#$DC#$BF#$DB
    + #$CD#$DA' ('#$BF#$DB#$BA#$DB#$BD#$D1' '#$C5#$E8#$D4#$C6#$DC', MP3 '#$C8
    + #$E8#$D1#$E1#$CD#$CF', Notat',
    'or, '#$D7#$DA#$A8#$A2#$BF' '#$B3#$DA#$CF#$E8#$BF')FTCP/IP '#$C6#$E1#$BD
    + #$D4#$CF#$E8#$B3' (PRO/1000, PCnet ; Outlink, SMB '#$C6#$E1#$BD#$D4#$CF
    + #$E8#$B3' '#$BF#$E8#$CF#$DA#$A6#$D4#$E8#$D8', PING)'#$0B#$D7#$E8#$C3#$DA
    + #$C8#$DB#$C2' '#$B3#$CF#$DA#$0F#$C8#$DD#$C6#$E8#$D8#$DA' '#$D7#$DD#$CF#$DE
    + ' '#$B3#$CF#$DA#$1C'OS/2-0 '#$CC#$C5#$E8#$CD#$E1' '#$A5#$C8#$D1#$E1' '#$D7
    + #$E8#$D4#$DA#$B5#$C2' '#$A5#$D8#$E1'r'#$D8#$DA' '#$C8#$E8#$CF#$E5#$B5#$E8
    + #$CF#$DA#$CC' OS/2-0 '#$D7#$A2#$B5#$C1#$B3#$DA#$B8#$E8#$CD#$DA' '#$D8#$DA
    + #$CF#$E8#$BF' '#$BF#$DB#$D7#$E8#$B3#$D4#$CF' '#$D7#$E8#$C3#$DA#$C8#$DB#$C2
    + ' '#$B3#$CF#$C2#$E5'. '#$C2#$E8#$CD#$DA#$C6#$A2#$C2#$CF' OS/2-0 CD-ROM '#$D5
    + #$DB#$D4#$DA#$CD' '#$D8#$DA#$CF#$E8#$BF' '#$BF#$DB#$D7#$E8#$B3#$D4#$CF#$DE
    + #$C6' '#$D7#$DD#$CF#$DE' ',
    #$D8#$E5#$A7#$D1'.'#$AA#$D7#$E5#$C8#$DC' '#$D7#$E8#$C3#$DA#$C8#$C6#$DA': OS/2-0 '#$C8
    + #$D8#$DB#$D1#$DC' '#$D8#$DA#$CF#$E8#$BF' '#$BF#$DB#$D7#$E8#$B3' ('#$D7#$C5
    + #$E8#$CD#$DA#$B8#$E1' HPFS '#$D4#$DB#$CB#$DA#$BA#$C6' '#$B3#$DB#$A2#$D4
    + #$DA' '#$D7#$CF#$E8#$D4' '#$CF#$DB#$B3#$DA#$CC#$DC' '#$BA#$DA#$B5#$DA') '#$A5
    + #$C1#$DB' '#$CC#$DE#$D2' '#$C8#$CF#$E8#$CD#$DA#$CD' '#$D4#$DA#$C8#$CF#$C2
    + #$E1'. '#$C8#$E8#$CF#$B5#$C2' '#$D7#$E8#$C3#$DA#$C8#$C6#$DA': '#$A5#$C8
    + #$C1' '#$BF#$DB#$D7#$E8#$B3#$B8#$E1' '#$D4#$DB#$CB#$DA#$BA#$C6' '#$B3#$CF
    + #$C2#$DA' '#$A5#$C1#$DB' '#$C9#$E7#$CF#$CC#$E3#$BD' '#$D4' '#$B6#$BD#$B3
    + ' '#$C6#$DB#$D4#$BF#$C2#$DA'.'#39'IDE '#$B3#$DB#$A2#$D4#$DA' SATA '#$D8
    + #$DA#$CF#$E8#$BF' '#$BF#$DB#$D7#$E8#$B3' '#$D7#$DA#$C8#$BF#$D1#$DC' '#$C6
    + #$DA#$D8#$DC'.j'#$B4#$DA#$D1#$DC#$D1' '#$D8#$DA#$CF#$E8#$BF#$D4#$E1#$A4
    + #$CF' '#$A5#$C1#$DB' '#$C4#$E1#$D5#$DA#$B8#$E1' '#$C8#$CF#$E8#$CD#$DA#$CD
    + ' '#$CA#$CF#$E5,
    #$CA#$CF' '#$A4#$D7#$D1#$E8#$CD#$DA#$D7' OK '#$C6#$DB#$D4#$BF#$DA'. '#$C8
    + #$CF#$E8#$CD#$DA#$CD' '#$CA#$C4#$D1#$C1#$E8#$CD#$DA#$D7#$DA#$BE#$DC' '#$C2
    + #$E8#$CD#$DA#$B8#$E8#$CD#$DA' '#$D5#$E1#$BA#$DA#$CF#$B8#$E1' '#$B8#$DB#$C6
    + #$E8#$D8' '#$C6#$DB#$D4#$BF#$DA'.'#$12#$C8#$E8#$CF#$DA#$C4#$E1#$D5#$DB#$B3
    + ' '#$D7#$E1#$BD#$DB#$A2#$B5#$E8#$BA#$07#$C8#$E8#$CF#$C1#$DA#$D1#$DC#$14
    + #$D7#$C5#$E8#$CD#$DA' '#$D7#$E8#$C3#$DA#$C8#$DB#$C2' '#$A8#$C8#$B3#$CF#$C1
    + #$E1#$87'OS/2-0 '#$B3#$E5#$C1#$C2#$E8#$CD#$DA' '#$D4#$DB#$CB#$DA#$BA#$C6
    + #$DA#$D4#$CF' '#$D7#$E8#$C3#$DA#$C8#$DB#$C2' '#$B3#$CF#$DA#$CD#$B8#$E1' '#$C2
    + #$E1' '#$C6#$DB#$D4#$BF#$DA'. HPFS '#$D4#$DB#$CB#$DA#$BA#$C6' '#$C2#$CD
    + #$DA#$CF' '#$B3#$CF#$C1#$E8#$CD#$DA#$D7#$DA#$BE#$DC' '#$CF#$DB#$B3#$DA#$CC
    + #$DC' '#$BA#$DA#$B5#$DA' '#$C6#$DB#$D4#$BF#$DA', '#$A5#$B3#$DA#$CF' MB '#$CC
    + #$C5#$E8#$CD#$E1' '#$D1#$DB#$D8#$DA' '#$A5#$C1#$DB' '#$C2#$CD#$DA#$CF' '#$B3
    + #$CF#$DA' '#$C6#$DB#$D4#$BF#$DA'. ',
    'IDE '#$B3#$DB#$A2#$D4#$DA' SATA '#$D8#$DA#$CF#$E8#$BF' '#$BF#$DB#$D7#$E8
    + #$B3' '#$C6#$DA#$D8#$DC'.'#$06#$BF#$DB#$D7#$E8#$B3' !'#$D4#$DB#$CB#$DA#$BA
    + #$C6' / '#$C8#$E8#$CF#$B3#$DA#$CF' / '#$BF#$E8#$CF#$DA#$A6#$D4#$E8#$D8' / '#$A5
    + #$B3#$DA#$CF#$0A#$A5#$B3#$DA#$CF' (MB):'#$11#$C6#$DB#$D4#$BF#$D1#$E1#$D1
    + #$E1' '#$D4#$DB#$CB#$DA#$BA#$C6': '#$06#$BF#$DB#$D7#$E8#$B3' '#$0D#$C9#$DA
    + #$A6#$D1' '#$C8#$E8#$CF#$C1#$DA#$D1#$DC':'#$0F#$D4#$E8#$D8#$E7#$D1#$E8#$CD
    + #$DE#$CC' '#$D1#$E1#$CA#$D1':7'#$D7#$DE#$B8#$C6#$DA': '#$C9#$E7#$CF#$CC
    + #$E3#$BD' '#$B3#$E1#$D1#$E8#$CD#$DA#$C6#$E1' '#$D4#$DB#$CB#$DA#$BA#$C6#$DA
    + #$C2#$DC#$D1' '#$D7#$CF#$E8#$D4' '#$BF#$E1#$BD#$DA' '#$C8#$DD#$D7#$D1#$DA
    + ' '#$BA#$DA#$C2#$E5'./'#$CD#$DA' '#$BF#$E8#$CF#$DA#$A6#$D4#$E8#$D8#$D4#$CF
    + ' '#$D7#$E8#$C3#$DA#$C8#$DB#$C2' '#$B3#$CF#$DA#$CD#$B8#$E1' OS/2-0 '#$B6
    + #$BD#$B3' '#$C6#$DB#$D4#$BF#$DA': '#$0D#$A5#$D4#$D5#$E8#$CD#$B3' '#$BA#$DA
    + #$B5,
    #$DA': '#$0D#$A8#$C8#$D1#$CA#$E8#$C5' '#$BA#$DA#$B5#$DA': %'#$C9#$DA#$CD
    + #$D1#$DC' '#$D8#$DA#$CF#$E8#$BF' '#$BF#$DB#$D7#$E8#$B3#$D4#$CF' '#$D8#$D1
    + #$D4#$D1#$E8#$CD#$DA' '#$BA#$DA#$C2' '#$A5#$D8#$E1#$C2'.'#$0E#$B3#$DF#$C8
    + #$CD#$DA' '#$C3#$DA#$A2#$CA#$DA'...'#$0D#$D7#$C5#$E8#$CD#$DA#$B8#$DC' '#$C9
    + #$DA#$A6#$D1':'#$15#$D7#$E8#$C3#$DA#$C8#$C6#$DA' '#$A4#$CD#$D5#$D7#$E8#$D4
    + #$DC' '#$BB#$DA#$D1#$DC'.'#$1D'OS/2-0 '#$B8#$DC' '#$D7#$E8#$C3#$DA#$C8#$C6
    + #$DA' '#$C8#$DE#$CF#$E8#$C1' '#$BB#$DA#$D1#$DC'.'#$14' '#$C9#$DA#$CD#$D1
    + #$DC' '#$B3#$E7#$C8#$DC' '#$BB#$DA#$D1#$E8#$CD#$DA' (?'#$A5#$C2#$DA' '#$D8
    + #$DA#$CF#$E8#$BF' '#$BF#$DB#$D7#$E8#$B3' OS/2-0 '#$D7#$DD#$CF#$DE' '#$B3
    + #$CF#$C2#$E1': '#$D4#$DB#$CB#$DA#$BA#$C6' % '#$D8#$DA' '#$BF#$E8#$CF#$DA
    + #$A6#$D4#$E8#$D8' C: '#$A4#$D7#$E1#$D1'.s'#$BF#$E8#$CF#$DA#$A6#$D4#$E8#$D8
    + #$CC#$C5#$DE#$C6' CD-ROM '#$B3#$DA#$C0#$DA' '#$A5#$C1#$DB' '#$C8#$DD#$C6,
    #$E8#$D8#$DA' '#$D7#$DD#$CF#$DE' '#$B3#$CF#$DA' '#$C6#$DB#$D4#$BF#$DA'. '#$CB
    + #$DA#$D6#$DA' (%) '#$D4' '#$A6#$C2#$CF' '#$D7#$E1#$BD#$DB#$A2#$B5#$E8#$BA
    + ' '#$C6#$A2#$C2#$CF' '#$C8#$E8#$CF#$C1#$DA#$D1#$DC' '#$D7#$E1#$BD#$DB#$A2
    + #$B5#$E8#$BA#$CC#$C5#$E8#$CD#$E1' '#$CA#$C4#$D1#$C2#$DA' '#$CD#$E1#$C2#$DA
    + #$C2'.'#$16#$D4#$DB#$CB#$DA#$BA#$C6' '#$C2#$B3#$E8#$C2#$DA' '#$CB#$CF#$D1
    + #$DA' '#$A5#$D8#$E1'.'#$1D#$D4#$DB#$CB#$DA#$BA#$C6#$DA#$D1#$DA' '#$B3#$DB
    + #$CC#$DA#$C6' 16 MB '#$D1#$DA#$B5#$C2#$DA#$C2'.'#$18#$BF#$DB#$D7#$E8#$B3
    + #$D4#$CF' '#$D1#$DB#$D8#$DB#$C2#$DA#$C6#$DA' '#$C2#$E8#$CF#$DD#$BD#$DC'.'#$16
    + #$A5#$C5#$DC' '#$CF#$DB#$B3#$DA#$CC#$DC' '#$BA#$DA#$B5#$DA' '#$C6#$DB#$D4
    + #$BF#$DA'.'#$10#$D4#$DB#$CB#$DA#$BA#$C6' '#$D8#$BD#$D4#$DA#$CD#$B8#$E1': '#$1C
    + #$C2#$E8#$CD#$DA#$C2#$DC#$D1' '#$D7#$CF#$E8#$D4' '#$BF#$E1#$BD#$DA' '#$C6
    + #$D6#$E8#$BD' '#$D8#$E5#$A7#$D1'.^OS/2-0 '#$B8#$E8#$CD#$DA' '#$CA#$DE#$BD
    + ' '#$B3#$E8#$D6#$E1#$C2#$E8#$CF,
    #$DA#$D7#$DA#$BE#$DC' '#$BF#$DB#$D7#$E8#$B3#$B8#$DC' '#$D7#$DD#$CF#$DD#$D4
    + #$DA#$C2' (2 MB) '#$CF#$DB#$B3#$DA#$CC#$DC' '#$D8#$D4#$DC': '#$D4#$DB#$CB
    + #$DA#$BA#$C6#$E1' '#$D8#$BD#$D4#$DE#$C6' '#$C8#$DD#$C6#$E8#$D8#$DA' '#$C2
    + #$CD#$DA#$CF' '#$B3#$CF#$DA'.6HPFS '#$D4#$DB#$CB#$DA#$BA#$C6' (07h) '#$C6
    + #$DB#$D4#$BF#$DA' '#$B3#$DB#$A2#$D4#$DA' '#$CF#$DB#$B3#$DA#$CC#$E8#$CD#$DA
    + ' '#$BA#$DA#$B5#$E1#$C2' '#$C2#$CD#$DA#$CF' '#$B3#$CF#$DA'.'#$17#$C9#$E7
    + #$CF#$CC#$E3#$BD' '#$A4#$CD#$D5#$D7#$E8#$D4#$DC' ('#$C2#$E8#$CF#$DD#$BD
    + #$DC' <'#$C8#$D8#$DB#$D1#$E8#$CD#$DA' '#$D8#$DA#$CF#$E8#$BF' '#$BF#$DB#$D7
    + #$E8#$B3#$D4#$CF' '#$CF#$DB#$B3#$DA#$CC#$DC' '#$BA#$DA#$B5#$DA' '#$C6#$DA
    + #$D8#$DC': '#$C8#$E8#$CF#$B5#$C2' '#$D7#$E8#$C3#$DA#$C8#$C6#$DA' '#$D4#$DA
    + #$C8#$CF#$DA'.'#$17' CD-ROM '#$D4#$CF' '#$D7#$DA#$C8#$BF#$D1#$E1' '#$C6
    + #$DA#$D8#$DC'.+'#$CA#$DE#$BD' '#$B3#$E8#$D6#$E1#$C2#$E8#$CF' ('#$BF#$DB
    + #$D7#$E8#$B3,
    #$B8#$DC' '#$D7#$DD#$CF#$DD#$D4#$DA#$C2') '#$B4#$DE#$C8' '#$D1#$D8#$DA#$C6
    + ' '#$A5#$D8#$E1'.'#$10' '#$D4#$DA#$B8#$C2#$DA' '#$CD#$E1#$C2' '#$C6#$DA
    + #$D8#$DC'.'#$14#$B3#$E7#$C8#$DC' '#$B3#$CF#$C2#$DA' '#$CD#$E1#$C2' '#$C6
    + #$DA#$D8#$DC': ('#$BF#$DB#$D7#$E8#$B3' '#$CB#$CF#$D1#$DC' '#$A5#$D8#$E1
    + ' '#$B3#$DB#$A2#$D4#$DA' '#$D1#$E1#$B4#$C6'-'#$D7#$A2#$CF#$B3#$E8#$D6#$DB
    + #$C2' '#$A5#$D8#$E1': '#$1B'CONFIG.SYS '#$D1#$DB#$D8#$DB#$C2#$DA' '#$CD
    + #$E1#$C2' '#$C6#$DA#$D8#$DC'.'#$13#$BF#$DB#$D7#$E8#$B3#$B8#$E1' '#$CA#$DE
    + #$BD' '#$B3#$E8#$D6#$E1#$C2#$E8#$CF#$87#$CC#$DE#$D1#$E8#$CD#$E1' '#$C8#$DA
    + #$D8#$C1#$E8#$CD#$DA#$D7#$DA#$BE#$DC' '#$C8#$CF#$E8#$CD#$DA#$CD#$DA#$B8
    + #$E1' '#$B8#$DB#$C6#$E8#$D8' '#$B3#$DB#$A2#$D4#$DA' '#$D5#$DC#$CF#$E8#$D6
    + #$B3' '#$C6#$DB#$D4#$BF#$DA'; '#$CA#$DA#$C1' '#$A4#$D7#$D1#$E1#$D1#$DC' '#$B3
    + #$E8#$D6#$E1#$C2#$E8#$CF#$E1' '#$CA#$DA#$C1' '#$B3#$D2#$DA#$A2#$C6#$DC' '#$CA
    + #$C4#$D1#$C2#$DA#$C2'. '#$CB#$DA#$D6#$DA' CO',
    'NFIG.SYS '#$CC#$C5#$E8#$CD#$E1' SET LANGUAGE= '#$D8#$E5#$C2#$E1'.'#$81
    + 'OS/2-0 '#$C8#$E8#$CF#$DA#$C3#$CC#$DB#$B3' HPFS '#$D4#$DB#$CB#$DA#$BA#$C6
    + #$DA#$D4#$CF' (07h) '#$D7#$E8#$C3#$DA#$C8#$DB#$C2' '#$D8#$E5#$C2#$E1'. '#$BF
    + #$DB#$D7#$E8#$B3#$B8#$E1' '#$C8#$D8#$DB#$D1#$E1' 4 MB '#$CA#$DE#$BD' '#$B3
    + #$E8#$D6#$E1#$C2#$E8#$CF#$DA#$D7#$DA#$BE#$DC' '#$CF#$DB#$B3#$DA#$CC#$E1
    + ' '#$CF#$DA#$D8#$C2#$DA#$C2' (OS2LDR, OS2KRNL, HPFS.IFS).'#$AC#$CC#$DE#$D2
    + ' '#$C8#$CF#$E8#$CD#$DA#$CD' HPFS '#$A5#$D8#$E1', OS/2 '#$B8#$DC' '#$C9
    + #$DA#$A6#$D1' '#$C8#$E8#$CF#$C1#$DA#$D1#$DC'. NTFS '#$CC#$DD#$D2#$E1' Windows '#$A5
    + #$C1#$DB' Linux '#$D7#$E5#$CA#$C2' '#$C9#$DA#$CD#$D1#$DC' '#$D4#$DA#$BD
    + #$C1#$E1' '#$D7,
    #$E5#$C8#$E1' '#$D8#$E5#$C2#$E1'; OS/2-0 '#$C4#$E5#$C6#$E8#$D8#$DC#$A2#$D4
    + #$CF#$DE#$C6' '#$D7#$DD#$CF#$DE' '#$D8#$E5#$C2#$E1'. '#$C9#$E7#$CF#$CC#$E3
    + #$BD' '#$B3#$CF#$DE' '#$C6#$B3#$DA': '#$C9#$DA#$CD#$D1#$DC' '#$BE#$E1#$D4
    + #$DE#$C6' '#$C8#$DD#$C6#$E8#$D8#$DA' '#$D7#$E8#$C3#$DA#$C8#$C6#$DA'.#'#$CC
    + #$DA#$A8#$D7' '#$B3#$DB#$A2#$D4#$DA' Tab '#$A5#$C1#$DB' Enter '#$B3#$D2
    + #$DA' '#$D4#$DA#$C8#$CF#$DA'./'#$D7#$E8#$C3#$DA#$C8#$C6#$E1#$C2#$DE#$C6
    + ' '#$CA#$DA#$D8#$E1#$CF' '#$C8#$BF#$DE#$C6' '#$D7#$A2#$B5#$C1#$B3' '#$C8
    + #$DD#$C6#$E8#$D8#$DA' '#$D7#$DD#$CF#$DE' '#$B3#$CF#$DA#$CD#$B8#$DA'?2'#$D4
    + #$DB#$CB#$DA#$BA#$C6' '#$C9#$E7#$CF#$CC#$E3#$BD' '#$B3#$CF#$DA#$CD#$B8#$E1
    + '? '#$C2#$E8#$CD#$DA#$C2#$DC#$D1' '#$D7#$CF#$E8#$D4' '#$BF#$E1#$BD#$DA' '#$C6
    + #$D6#$E8#$BD' '#$D8#$E5#$A7#$D1'.'#$1E#$C9#$E7#$CF#$CC#$E3#$BD' '#$D8#$E5
    + #$C2' '#$A5#$D8#$E1', '#$B3#$DF#$C8#$CD#$DA' '#$C3#$DA#$A2#$CA#$DA'...'#$04
    + 'Land',
    #$0B'Toetsenbord'#$04'Taal'#$04'Muis'#$1F'Ondersteuning seri'#$89'le apparaten'#$13
    + 'Primair beeldscherm'#$15'Secundair beeldscherm'#$19'Geavanceerd energiebeheer'#$14
    + 'PCMCIA-ondersteuning'#$1C'Ondersteuning cd-romstations'#$07'Printer'#$18
    + 'Ondersteuning multimedia'#$1B'Ondersteuning SCSI-adapters Geen ondersteuning g',
    'e'#$8B'nstalleerd'#$14'PS/2-aanwijsapparaat'#$09'Geen muis'#$07'kleuren'#$04
    + 'Geen'#$1B'Ondersteuning ge'#$8B'nstalleerd'#$07'Overige'#$19'Geen printers aangesloten'#$15
    + 'Automatische detectie'#$16'Installatie van OS/2-0'#$06'Vorige'#$04'Help'#$0A
    + 'Uitgebreid'#$0C'Vrije ruimte'#$0B'opstartbaar'#$09'Annuleren'#$06'Welkom'#$13
    + 'Systeemconfiguratie'#$1A'Vaste',
    ' schijf partitioneren'#$0B'Formatteren'#$12'Componenten kiezen'#$14'Bestanden overzetten'#$14
    + 'Installatie voltooid'#$16'Eenvoudige installatie'#$18'Geavanceerde installatie'#$09
    + 'Afsluiten'#$05'Maken'#$0B'Verwijderen'#$1C'Op deze partitie installeren'#$0F
    + 'Volgende schijf0HPFS - High Performance File System (a',
    'anbevolen).NTFS - gedeeld met Windows en Linux (NTFS.IFS)8FAT32 - overal leesbaar: DOS, Windows, Linux (FAT32.IFS)BNiet formatteren: bestaande bestanden behouden (HPFS, NTFS, FAT32)'#$0B
    + 'Formatteren$Basissysteem en Presentation Manager)Bureaublad (Workplace S',
    'hell) en LaunchPad)Hulpprogramma'#39's (ATTRIB, XCOPY, EDLIN...)/Testprogramma'#39
    + 's van de bibliotheken (TEST*.EXE)&Virtuele schijf in het geheugen (4 MB)ESpellen en vrije tijd (Klondike, Schaken, Astromancie, Onirologie...)@Multimedia (Digitale audio, MP3-spel',
    'er, Notator, geluidskaarten)ETCP/IP-netwerk (PRO/1000, PCnet ; Outlink, SMB-netwerkstations, PING)'#$0B
    + 'Installeren'#$0F'Opnieuw starten'#$11'Welkom bij OS/2-0'#$82'Dit programma installeert OS/2-0 op een vaste schijf van uw computer. OS/2-0 start daarna vanaf de vaste schi',
    'jf, zonder de cd-rom.'#$E4'Eenvoudige installatie: OS/2-0 gebruikt de eerste vaste schijf (bestaande HPFS-partitie of alle vrije ruimte) en de standaardkeuzes. Geavanceerde installatie: u partitioneert de schijf en kiest de formattering en de componenten.(Er ',
    'is geen IDE- of SATA-schijf gevonden.'#$88'Als de volgende keuzes voor apparatuur en land juist zijn, selecteert u OK. Selecteer het pictogram naast een keuze om deze te wijzigen.'#$10
    + 'Landinstellingen'#$07'Systeem'#$1D'Ge'#$8B'nstalleerde randapparatuur'#$A1
    + 'Selecteer de partitie wa',
    'arop OS/2-0 wordt ge'#$8B'nstalleerd. Om een HPFS-partitie te maken, selecteert u vrije ruimte, typt u de grootte in MB en selecteert u Maken.'#$19
    + 'Geen IDE- of SATA-schijf.'#$07'Schijf #Partitie / type / station / grootte'#$0D
    + 'Grootte (MB):'#$18'Geselecteerde partitie: '#$07'schijf ',
    #$10'Bestandssysteem:'#$0C'Volumelabel:<Waarschuwing: formatteren wist alle gegevens op de partitie.+Kies de onderdelen van OS/2-0 voor station '#$12
    + 'Benodigde ruimte: '#$14'Beschikbare ruimte: 0Bestanden worden naar de vaste schijf overgezet.'#$0E
    + 'Even geduld...'#$0F'Huidig bestand',
    ':'#$1A'De installatie is mislukt.&De installatie van OS/2-0 is voltooid.'#$17
    + ' bestanden gekopieerd (@De vaste schijf start nu OS/2-0: de partitie % wordt station C:.'#$98
    + 'Haal de cd-rom uit het station en selecteer Opnieuw starten. De taal (%) en de andere instellinge',
    'n kunnen later in Systeeminstellingen worden gewijzigd.'#$18'De partitietabel is vol.(Een partitie heeft minstens 16 MB nodig.'#$19
    + 'Schrijffout op de schijf.'#$1D'Selecteer eerst vrije ruimte.'#$16'Partitie verwijderen: '#$1C
    + 'Alle gegevens gaan verloren.{Het begin van de schijf ',
    'moet vrij zijn (2 MB) voor het opstartgebied van OS/2-0: verwijder de partities en maak ze opnieuw.ASelecteer een HPFS-partitie (07h) of maak er een in vrije ruimte.'#$1A
    + 'Formatteren mislukt (fout QGeen vrije ruimte op de eerste vaste schijf: gebruik de geava',
    'nceerde installatie.'#$1C' niet gevonden op de cd-rom.4Het opstartgebied (begin van de schijf) is te klein.'#$19
    + ' kan niet worden gelezen.'#$13'Kan niet kopi'#$89'ren: 0De schijf is vol of kan niet worden beschreven: '#$1E
    + 'Kan CONFIG.SYS niet schrijven.'#$1B'Opstartgebied van de schi',
    'jf'#$9F'Selecteer het pictogram of de titel van een keuze om de waarden te zien; velden met pijlen veranderen met de pijlen. De taal wordt SET LANGUAGE= in CONFIG.SYS.'#$9D
    + 'OS/2-0 wordt ge'#$8B'nstalleerd op een primaire HPFS-partitie (07h). De eerste 4 MB van de schij',
    'f blijven vrij voor het opstartgebied (OS2LDR, OS2KRNL, HPFS.IFS).'#$BE
    + 'HPFS, het bestandssysteem van OS/2, is de standaard. NTFS maakt delen met Windows en Linux eenvoudiger; OS/2-0 start vanaf beide. Niet formatteren: opnieuw installeren en bestanden behoud',
    'en.!Gebruik de muis, of Tab en Enter.5Installatie afsluiten en de computer opnieuw starten?5De partitie formatteren? Alle gegevens gaan verloren.%Bezig met formatteren, even geduld...'#$04
    + 'Land'#$08'Tastatur'#$05'Spr'#$86'k'#$03'Mus'#$1B'St'#$9B'tte for serielle enheter'#$0D
    + 'Prim'#$91'r skjerm'#$0F'Seku',
    'nd'#$91'r skjerm'#$15'Avansert str'#$9B'mstyring'#$0D'PCMCIA-st'#$9B'tte'#$11
    + 'St'#$9B'tte for CD-ROM'#$07'Skriver'#$15'St'#$9B'tte for multimedia'#$14
    + 'St'#$9B'tte for SCSI-kort'#$17'Ingen st'#$9B'tte installert'#$0E'PS/2-pekeenhet'#$09
    + 'Ingen mus'#$06'farger'#$05'Ingen'#$11'St'#$9B'tte installert'#$05'Annet'#$18
    + 'Ingen skrivere tilkoblet'#$17'Automatisk gjenkjenning'#$16'In',
    'stallasjon av OS/2-0'#$07'Tilbake'#$05'Hjelp'#$07'Utvidet'#$0B'Ledig plass'#$0B
    + 'oppstartbar'#$06'Avbryt'#$09'Velkommen'#$13'Systemkonfigurasjon'#$1C'Partisjonering av harddisken'#$0B
    + 'Formatering'#$10'Velg komponenter'#$0F'Overf'#$9B'rer filer'#$1A'Installasjonen er fullf'#$9B
    + 'rt'#$12'Enkel installasjon'#$15'Avansert installasjon'#$07'Avslutt'#$07,
    'Opprett'#$05'Slett'#$1E'Installer p'#$86' denne partisjonen'#$0A'Neste disk.HPFS - High Performance File System (anbefalt)+NTFS - delt med Windows og Linux (NTFS.IFS)8FAT32 - lesbart overalt: DOS, Windows, Linux (FAT32.IFS)<Ikke formater: behold eksisterende filer (HPFS, NT',
    'FS, FAT32)'#$08'Formater#Grunnsystem og Presentation Manager)Skrivebord (Workplace Shell) og LaunchPad!Verkt'#$9B
    + 'y (ATTRIB, XCOPY, EDLIN...)+Testprogrammer for bibliotekene (TEST*.EXE)'#$1D
    + 'Virtuell disk i minnet (4 MB)=Spill og fritid (Klondike, Sjakk, Astromancie, O',
    'nirologie...)7Multimedia (Digital lyd, MP3-spiller, Notator, lydkort)ITCP/IP-nettverk (PRO/1000, PCnet ; Outlink, SMB-nettverksstasjoner, PING)'#$09
    + 'Installer'#$0D'Start p'#$86' nytt'#$14'Velkommen til OS/2-0wDette programmet installerer OS/2-0 p'#$86
    + ' en harddisk i datamaskinen',
    '. OS/2-0 starter deretter fra harddisken, uten CD-ROM.'#$D4'Enkel installasjon: OS/2-0 bruker den f'#$9B
    + 'rste harddisken (eksisterende HPFS-partisjon eller all ledig plass) og standardvalgene. Avansert installasjon: du partisjonerer disken og velger formatering og',
    ' komponenter.$Fant ingen IDE- eller SATA-harddisk.uHvis f'#$9B'lgende valg for maskinvare og land er riktige, velger du OK. Velg ikonet ved siden av et valg for '#$86
    + ' endre det.'#$17'Nasjonale innstillinger'#$06'System'#$13'Installerte enheter'#$90
    + 'Velg partisjonen der OS/2-0 skal i',
    'nstalleres. For '#$86' opprette en HPFS-partisjon velger du ledig plass, skriver st'#$9B
    + 'rrelsen i MB og velger Opprett.'#$1F'Ingen IDE- eller SATA-harddisk.'#$05
    + 'Disk &Partisjon / type / stasjon / st'#$9B'rrelse'#$0F'St'#$9B'rrelse (MB):'#$11
    + 'Valgt partisjon: '#$05'disk '#$0A'Filsystem:'#$0A'Volumnavn:7Adva',
    'rsel: formatering sletter alle data p'#$86' partisjonen.9Velg OS/2-0-komponentene som skal installeres p'#$86
    + ' stasjon '#$11'N'#$9B'dvendig plass: '#$14'Tilgjengelig plass: '#$1F'Overf'#$9B
    + 'rer filer til harddisken.'#$0C'Vent litt...'#$0E'Gjeldende fil:'#$19'Installasjonen mislyktes.%Installasjonen av O',
    'S/2-0 er fullf'#$9B'rt.'#$10' filer kopiert (<Harddisken starter n'#$86
    + ' OS/2-0: partisjonen % blir stasjon C:.~Ta CD-ROM-en ut av stasjonen, og velg Start p'#$86
    + ' nytt. Spr'#$86'ket (%) og de andre innstillingene kan endres senere i Systemoppsett.'#$1B
    + 'Partisjonstabellen er full.!En',
    ' partisjon trenger minst 16 MB.'#$15'Skrivefeil p'#$86' disken.'#$17'Velg ledig plass f'#$9B
    + 'rst.'#$11'Slette partisjon '#$1A'Alle data p'#$86' den g'#$86'r tapt.rStarten av disken m'#$86
    + ' v'#$91're ledig (2 MB) for oppstartsomr'#$86'det til OS/2-0: slett partisjonene og opprett dem p'#$86
    + ' nytt.>Velg en HPFS-par',
    'tisjon (07h), eller opprett en p'#$86' ledig plass.'#$1E'Formateringen mislyktes (feil GIngen ledig plass p'#$86
    + ' den f'#$9B'rste harddisken: bruk avansert installasjon.'#$1A' finnes ikke p'#$86
    + ' CD-ROM-en.1Oppstartsomr'#$86'det (starten av disken) er for lite.'#$10
    + ' kan ikke leses.'#$11'Kan ikke k',
    'opiere +Disken er full eller kan ikke skrives til: '#$1B'Kan ikke skrive CONFIG.SYS.'#$19
    + 'Oppstartsomr'#$86'de p'#$86' disken'#$87'Velg ikonet eller tittelen til et valg for '#$86
    + ' se verdiene; feltene med piler endres med pilene. Spr'#$86'ket blir SET LANGUAGE= i CONFIG.SYS.'#$8E
    + 'OS/2-0 insta',
    'lleres p'#$86' en prim'#$91'r HPFS-partisjon (07h). De f'#$9B'rste 4 MB av disken holdes ledige for oppstartsomr'#$86
    + 'det (OS2LDR, OS2KRNL, HPFS.IFS).'#$AE'HPFS, filsystemet til OS/2, er standard. NTFS gj'#$9B
    + 'r det lettere '#$86' dele filer med Windows og Linux; OS/2-0 starter fra begge.',
    ' Ikke formater: installer p'#$86' nytt og behold filene.'#$1F'Bruk musen, eller Tab og Enter.7Avslutte installasjonen og starte datamaskinen p'#$86
    + ' nytt?1Formatere partisjonen? Alle data p'#$86' den g'#$86'r tapt.'#$18
    + 'Formaterer, vent litt...'#$03#$C4#$E1#$D5#$07#$B3#$DB#$CA#$E5#$CF#$E8#$BF
    + #$04#$CB#$DA#$D6#$DA#$04#$CC#$DA#$A8#$D7#$13#$B3#$E8#$CF#$CC#$DB#$B3' '#$A8
    + #$C8#$B3#$CF#$C1' '#$D7#$CC#$CF#$E8,
    #$C3#$C6#$0A#$CC#$DD#$B4#$E8#$CE' '#$C8#$CF#$C4#$DA#$0C#$C4#$E8#$80#$DB
    + #$C2#$DC#$CE' '#$C8#$CF#$C4#$DA#$14#$A8#$C6#$E8#$C6#$C2' '#$D5#$B3#$E8#$C2
    + #$DB' '#$C8#$CF#$DB#$B8#$DA#$D2#$C6#$DA#$0D'PCMCIA '#$D7#$CC#$CF#$E8#$C3
    + #$C6#$0D'CD-ROM '#$D7#$CC#$CF#$E8#$C3#$C6#$06#$CC#$DD#$C4#$E8#$CF#$B3#$17
    + #$CC#$D1#$E8#$BD#$DB#$CC#$DB#$BF#$DB#$A5' '#$A8#$C8#$B3#$CF#$C1' '#$D7#$CC
    + #$CF#$E8#$C3#$C6#$13'SCSI '#$A5#$BF#$DA#$C8#$E8#$BD#$CF' '#$D7#$CC#$CF#$E8
    + #$C3#$C6#$17#$D7#$CC#$CF#$E8#$C3#$C6' '#$D7#$E8#$C3#$DA#$C8#$DB#$C2' '#$D8
    + #$E5#$A6#$C6#$DA#$D8#$DB#$A1#$0F'PS/2 '#$D7#$DE#$B8#$B3' '#$A8#$C8#$B3#$CF
    + #$C1#$0A#$CC#$DA#$A8#$D7' '#$C6#$DA#$D8#$DB#$A1#$06#$CF#$B7#$E8#$B5#$DC
    + #$C6#$0A#$B3#$DB#$B9#$DB' '#$C6#$DA#$D8#$DB#$A1#$0E#$D7#$CC#$CF#$E8#$C3
    + #$C6' '#$D7#$E8#$C3#$DA#$C8#$DB#$C2#$04#$A4#$C6#$E8#$CE#$1A#$B3#$E6#$C1
    + #$D7#$DB' '#$CC#$DD#$C4#$E8#$CF#$B3' '#$D7#$A2#$CD#$DD#$B3#$E8#$C2' '#$C6
    + #$DA#$D8#$DB#$A1#$0C#$D7#$E8#$80#$CE#$A2' '#$B8#$DB#$D8#$E8#$C6,
    #$BD#$0D'OS/2-0 '#$D7#$E8#$C3#$DA#$C8#$C6#$04#$C8#$B9#$B3#$DD#$07#$D7#$DA
    + #$D8#$DA#$CD#$E8#$CE#$09#$CA#$DB#$D7#$E8#$C2#$DA#$CF#$DB#$C2#$0A#$B4#$DA
    + #$D1#$DB' '#$D7#$E8#$C3#$DA#$C6#$09#$CA#$DD#$BD' '#$CD#$E5#$B5#$E8#$CE#$05
    + #$CA#$DA#$C2#$DB#$D1#$06#$D7#$E8#$80#$DA#$B5#$C2#$0E#$D7#$DB#$D6#$E8#$BD
    + #$CC' '#$CA#$DB#$C6#$E8#$CE#$DA#$D7#$12#$D8#$DA#$CF#$E8#$BF' '#$BF#$DB#$D7
    + #$E8#$B3' '#$CA#$DB#$CB#$DA#$BA#$C6#$06#$C9#$CF#$E8#$CC#$DA#$BD#$0A#$A8
    + #$C8#$DA#$C4#$DA#$C6' '#$B8#$CE#$C6#$0F#$C9#$DA#$A6#$D1' '#$D7#$E8#$C3#$DA
    + #$C6#$DA#$C6#$E8#$C2#$CF#$11#$D7#$E8#$C3#$DA#$C8#$C6' '#$D7#$CC#$E8#$C8
    + #$DE#$CF#$E8#$C1#$E8#$C1#$0A#$D7#$D8#$BA' '#$D7#$E8#$C3#$DA#$C8#$C6#$0C
    + #$A8#$C6#$E8#$C6#$C2' '#$D7#$E8#$C3#$DA#$C8#$C6#$09#$CA#$DA#$D8#$DA#$CF
    + #$C6#$E8#$C2#$DD#$0D#$D7#$DF#$D6#$E8#$BD#$DB' '#$B3#$CF#$C6#$E8#$C2#$DD
    + #$0C#$CA#$DB#$D1#$E5#$C8' '#$B3#$CF#$C6#$E8#$C2#$DD#$19#$AC#$D8#$DB' '#$CA
    + #$DB#$CB#$DA#$B5#$CF#$E1' '#$D7#$E8#$C3#$DA#$C8#$C6' '#$B3#$CF#$C6#$E8#$C2
    + #$DD#$0F#$C8#$CF#$CA#$CF#$E8#$C2#$E8#$C2,
    #$DC' '#$BF#$DB#$D7#$E8#$B3'(HPFS - '#$A8#$B8#$E8#$B8' '#$B3#$E8#$D6#$CC
    + #$C2#$DA' '#$C9#$DA#$A6#$D1' '#$D7#$DB#$D6#$E8#$BD#$CC' ('#$D7#$DD#$C8#$DA
    + #$CF#$DB#$D5'),NTFS - Windows '#$B0' Linux '#$D7#$D8' '#$A4#$A2#$D5#$DC
    + #$C4#$DA#$CF' (NTFS.IFS)4FAT32 - '#$D7#$CA#$DD#$BE#$DB' '#$C8#$BE#$C6#$DC
    + #$CE': DOS, Windows, Linux (FAT32.IFS)2'#$C9#$CF#$E8#$CC#$DA#$BD' '#$C6
    + #$DA#$D8#$DB#$A1': '#$C3#$DB#$CA#$DA' '#$C9#$DA#$A6#$D1' '#$CF#$B4#$C6#$E8
    + #$C2#$DD' (HPFS, NTFS, FAT32)'#$0D#$C9#$CF#$E8#$CC#$DA#$BD' '#$B3#$CF#$C6
    + #$E8#$C2#$DD' '#$CC#$DE#$D2' '#$D7#$DB#$D6#$E8#$BD#$CC', Presentation Manager$'#$BF
    + #$E1#$D7#$E8#$B3#$BD#$C8' (',
    'Workplace Shell), LaunchPad"'#$A8#$C8#$CD#$E5#$B5#$DB#$C2#$DA' (ATTRIB, XCOPY, EDLIN...)'#39
    + #$D1#$DA#$A6#$CA#$E8#$CF#$E1#$CF#$DC' '#$C8#$CF#$DC#$B3#$E8#$D6#$DA' '#$C8
    + #$E8#$CF#$E5#$B5#$E8#$CF#$DA#$CC' (TEST*.EXE)'#$1D#$D7#$E8#$CC#$DF#$C2#$DB
    + #$CF#$E1' '#$CB#$CF#$E8#$B8#$DD#$A5#$D1' '#$BF#$DB#$D7#$E8#$B3' (4 MB)9'#$B4
    + #$E1#$D2', '#$CC#$C6#$E5#$CF#$BC#$E8#$BA#$C6' (Klondike, '#$B8#$E1#$D7', Astromancie, Onirologie...)<'#$CC
    + #$D1#$E8#$BD#$DB#$CC#$DB#$BF#$DB#$A5' ('#$BF#$DB#$BA#$DB#$BD#$DA#$D1' '#$C5
    + #$E8#$80#$C6#$DB', MP3 '#$C8#$E8#$D1#$E1#$CE#$CF', Notator, '#$C5#$E8#$80
    + #$C6#$DB' '#$B3#$DA#$CF#$E8#$BF')<TC',
    'P/IP '#$C6#$E1#$BD#$80#$CF#$E8#$B3' (PRO/1000, PCnet ; Outlink, SMB '#$BF
    + #$E8#$CF#$DA#$A6#$CB', PING)'#$06#$D7#$E8#$C3#$DA#$C8#$C6#$09#$C8#$DD#$C6
    + #$A3#$A5#$CF#$CC#$E8#$CB#$10'OS/2-0 '#$B3#$DD' '#$D7#$E8#$80#$DA#$B5#$C2
    + 'd'#$AC#$D8#$DB' '#$C8#$E8#$CF#$E5#$B5#$E8#$CF#$DA#$CC' OS/2-0 '#$B3#$DD
    + ' '#$D8#$DA#$CF#$E8#$BF' '#$BF#$DB#$D7#$E8#$B3#$CF#$E1' '#$D7#$E8#$C3#$DA
    + #$C8#$C6' '#$B3#$CF#$E1#$EA' '#$C2#$DA' '#$C8#$CF#$E1' OS/2-0 CD-ROM '#$CA
    + #$DB#$C6#$DA' '#$D8#$DA#$CF#$E8#$BF' '#$BF#$DB#$D7#$E8#$B3#$CF#$DD' '#$A5
    + #$CF#$CC#$E8#$CB' '#$D8#$E1#$CA#$EA'n'#$D7#$D8#$BA': '#$C8#$E8#$CF#$C3#$CC
    + ' '#$D8#$DA#$CF#$E8#$BF' '#$BF#$DB#$D7#$E8#$B3' (HPFS '#$CA#$DB#$CB#$DA
    + #$B5' '#$CA#$DA' '#$B4#$DA#$D1#$DB' '#$D7#$E8#$C3#$DA#$C6') '#$B0' '#$BF
    + #$DB#$C9#$D1#$E8#$BD' '#$CA,
    #$DB#$B3#$D2#$E8#$C8#$EA' '#$A8#$C6#$E8#$C6#$C2': '#$A5#$C8#$C1' '#$CA#$DB
    + #$CB#$DA#$BA#$C6', '#$C9#$CF#$E8#$CC#$DA#$BD' '#$B0' '#$A8#$C8#$DA#$C4#$DA
    + #$C6' '#$CA#$DA#$B9#$C6#$E8#$C2#$DB#$EA'%IDE '#$CA#$DA' SATA '#$D8#$DA#$CF
    + #$E8#$BF' '#$BF#$DB#$D7#$E8#$B3' '#$CC#$DB#$D2#$DB#$D1#$DA' '#$C6#$DA#$D8
    + #$DB#$A1#$EA'J'#$C2#$D2' '#$D8#$DA#$CF#$E8#$BF#$80#$E1#$CF' '#$B0' '#$C4
    + #$E1#$D5' '#$CA#$DB#$B3#$D2#$E8#$C8' '#$BE#$DB#$B3' '#$C3#$DB#$D1#$E1' OK '#$CA
    + #$DA#$B9#$C6#$E8#$C2#$DD#$EA' '#$CA#$C4#$D2#$DA#$A6#$CA#$DA#$B3#$DD' '#$C8
    + #$DA#$B4' '#$B8#$DB#$D8#$E8#$C6' '#$CA#$DA#$B9#$C6#$E8#$C2#$DD#$EA#$0E#$A5
    + #$BC#$E8#$B8#$D2#$DB#$B3' '#$D7#$E1#$BD#$DB#$A2#$D7#$06#$D7#$DB#$D6#$E8
    + #$BD#$CC#$17#$CA#$CF#$E8#$C2#$E8#$C2#$CC#$DA#$C6' '#$D7#$E8#$C3#$DA#$C8
    + #$DB#$C2' '#$A8#$C8#$B3#$CF#$C1'[OS/2-0 '#$C8#$DA#$A6#$A1' '#$CA#$DB#$CB
    + #$DA#$B5' '#$CA#$DA#$B9#$C6#$E8#$C2#$DD#$EA' HPFS '#$CA#$DB#$CB#$DA#$B5
    + ' '#$C8#$DA#$A6#$A1' '#$B4,
    #$DA#$D1#$DB' '#$D7#$E8#$C3#$DA#$C6' '#$CA#$DA#$B9#$DB', '#$A5#$B3#$DA#$CF
    + ' MB '#$CF#$E1' '#$D1#$E1#$B4#$DB', '#$D7#$DF#$D6#$E8#$BD#$DB' '#$B3#$CF
    + #$C6#$E8#$C2#$DD#$EA#$1E'IDE '#$CA#$DA' SATA '#$D8#$DA#$CF#$E8#$BF' '#$BF
    + #$DB#$D7#$E8#$B3' '#$C6#$DA#$D8#$DB#$A1#$EA#$06#$BF#$DB#$D7#$E8#$B3' '#$1E
    + #$CA#$DB#$CB#$DA#$B5' / '#$C8#$E8#$CF#$B3#$DA#$CF' / '#$BF#$E8#$CF#$DA#$A6
    + #$CB' / '#$A5#$B3#$DA#$CF#$0A#$A5#$B3#$DA#$CF' (MB):'#$0B#$CA#$B9#$DA' '#$CA
    + #$DB#$CB#$DA#$B5': '#$06#$BF#$DB#$D7#$E8#$B3' '#$0C#$C9#$DA#$A6#$D1' '#$D7
    + #$DB#$D6#$E8#$BD#$CC':'#$0B#$CB#$D1#$E8#$CE#$DD#$CC' '#$C6#$DA#$CC':('#$D7
    + #$DA#$CA#$C5#$DA#$C6': '#$C9#$CF#$E8#$CC#$DA#$BD' '#$CA#$DB#$CB#$DA#$B5
    + #$CF' '#$D7#$CA#$DD' '#$C2#$C3#$E8#$CE' '#$D1#$DB#$CB#$DA#$A6#$C4#$E1#$CA
    + #$EA')'#$AC#$D8#$DB' '#$BF#$E8#$CF#$DA#$A6#$CB#$CF#$E1' '#$D7#$E8#$C3#$DA
    + #$C8#$C6' '#$C8#$DA#$A6#$A1' '#$A8#$C8#$DA#$C4#$DA#$C6' '#$CA#$DA#$B9#$C6
    + #$E8#$C2#$DD': ',
    #$0E#$A5#$CA#$D5#$E8#$CE#$B3' '#$D7#$E8#$C3#$DA#$C6': '#$0E#$A8#$C8#$D1
    + #$CA#$E8#$C5' '#$D7#$E8#$C3#$DA#$C6': &'#$C9#$DA#$A6#$D1' '#$D8#$DA#$CF
    + #$E8#$BF' '#$BF#$DB#$D7#$E8#$B3#$B3#$DD' '#$D7#$E8#$C3#$DA#$C6#$DA#$C6#$E8
    + #$C2#$CF#$DB#$C2' '#$D8#$E1#$A8#$B9#$DB#$EA#$18#$C4#$CE#$DA#$B3#$CF#$DB
    + ' '#$A4#$C8#$E1#$B3#$E8#$D6#$DA' '#$B3#$CF#$C6#$E8#$C2#$DD'...'#$0F#$CA
    + #$CF#$E8#$C2#$E8#$C2#$CC#$DA#$C6' '#$C9#$DA#$A6#$D1':'#$11#$D7#$E8#$C3#$DA
    + #$C8#$C6' '#$CA#$DB#$C9#$D2' '#$D8#$E1#$D1#$DA#$EA#$19'OS/2-0 '#$D7#$E8
    + #$C3#$DA#$C8#$C6' '#$D7#$CC#$E8#$C8#$DE#$CF#$E8#$C1#$E8#$C1#$EA#$10' '#$C9
    + #$DA#$A6#$D1' '#$C6#$B3#$D1' '#$D8#$E1#$D1#$DA' (9'#$AC#$CA#$E1' '#$D8#$DA
    + #$CF#$E8#$BF' '#$BF#$DB#$D7#$E8#$B3' OS/2-0 '#$A5#$CF#$CC#$E8#$CB' '#$B3
    + #$CF#$DB#$CA': '#$CA#$DB#$CB#$DA#$B5' % '#$BF#$E8#$CF#$DA#$A6#$CB' C: '#$D8
    + #$E1#$CA#$EA'T'#$BF#$E8#$CF#$DA#$A6#$CB#$CF#$DD' CD-ROM '#$CA#$DA#$D8#$DA
    + #$CF' '#$B3#$CF,
    #$DB' '#$C8#$DD#$C6#$A3#$A5#$CF#$CC#$E8#$CB' '#$CA#$DA#$B9#$C6#$E8#$C2#$DD
    + #$EA' '#$CB#$DA#$D6#$DA' (%) '#$C8#$CF#$E1' '#$D7#$DB#$D6#$E8#$BD#$CC' '#$D7
    + #$E1#$BD#$DB#$A2#$D7#$CF#$E1' '#$CA#$C4#$D2#$DA#$A6' '#$D8#$E1#$CA#$EA#$14
    + #$CA#$DB#$CB#$DA#$B5' '#$D7#$DA#$CF#$C1#$DC' '#$C8#$DE#$CF#$E8#$C1#$E8#$C1
    + #$EA' '#$CA#$DB#$CB#$DA#$B5' '#$C8#$DA#$A6#$A1' '#$A4#$C2#$DB' '#$B3#$CC
    + #$CF#$E1' 16 MB '#$C4#$CF#$B3#$DA#$CF#$EA#$18#$BF#$DB#$D7#$E8#$B3#$CF#$E1
    + ' '#$D1#$E1#$B4#$DB#$CA#$DA#$CF#$E1' '#$C2#$E8#$CF#$DD#$BD#$DB#$EA#$1A#$C8
    + #$E8#$CF#$C3#$CC#$E1' '#$B4#$DA#$D1#$DB' '#$D7#$E8#$C3#$DA#$C6' '#$CA#$DA
    + #$B9#$C6#$E8#$C2#$DD#$EA#$13#$CA#$DB#$CB#$DA#$B5' '#$CA#$DB#$D1#$E5#$C8
    + ' '#$B3#$CF#$DB#$CA#$E1': '#$15#$AC#$D8#$DA#$CF' '#$D7#$CA#$DD' '#$C2#$C3
    + #$E8#$CE' '#$D8#$BA#$DB#$CD#$DB#$CA#$EA'_OS/2-0 '#$CA#$DD#$BD' '#$A4#$BC
    + #$E8#$B8#$D2' '#$C8#$DA#$A6#$A1' '#$BF#$DB#$D7#$E8#$B3#$CF' '#$A5#$CF#$CC
    + #$E8#$CB' (2 MB) '#$B4#$DA#$D1,
    #$DB' '#$CF#$D8#$DB#$CA#$DA' '#$C4#$CF#$B3#$DA#$CF': '#$CA#$DB#$CB#$DA#$B5
    + ' '#$CA#$DB#$D1#$E5#$C8' '#$B3#$CF#$DB' '#$C8#$DD#$C1#$DB' '#$D7#$DF#$D6
    + #$E8#$BD#$DB' '#$B3#$CF#$C6#$E8#$C2#$DD#$EA'7HPFS '#$CA#$DB#$CB#$DA#$B5
    + ' (07h) '#$CA#$DA#$B9#$C6#$E8#$C2#$DD' '#$CA#$DA' '#$B4#$DA#$D1#$DB' '#$D7
    + #$E8#$C3#$DA#$C6#$CF#$E1' '#$D7#$DF#$D6#$E8#$BD#$DB' '#$B3#$CF#$C6#$E8#$C2
    + #$DD#$EA#$14#$C9#$CF#$E8#$CC#$DA#$BD' '#$CA#$DB#$C9#$D2' ('#$C2#$E8#$CF
    + #$DD#$BD#$DB' B'#$C8#$E8#$CF#$C3#$CC' '#$D8#$DA#$CF#$E8#$BF' '#$BF#$DB#$D7
    + #$E8#$B3#$CF#$E1' '#$B4#$DA#$D1#$DB' '#$D7#$E8#$C3#$DA#$C6' '#$C6#$DA#$D8
    + #$DB#$A1': '#$A8#$C6#$E8#$C6#$C2' '#$D7#$E8#$C3#$DA#$C8#$C6' '#$CA#$E8#$CE
    + #$CA#$D8#$DA#$CF' '#$B3#$CF#$C6#$E8#$C2#$DD#$EA#$18' CD-ROM '#$CF#$E1' '#$CC
    + #$DB#$D2#$DB#$D1#$DA' '#$C6#$DA#$D8#$DB#$A1#$EA'!'#$CA#$DD#$BD' '#$A4#$BC
    + #$E8#$B8#$D2' ('#$BF#$DB#$D7#$E8#$B3#$CF' '#$A5#$CF#$CC#$E8#$CB') '#$A4
    + #$C2#$DB' '#$B9#$E5#$BD#$EA#$0F,
    ' '#$C8#$C0#$E9#$DB' '#$D8#$E1#$A8#$C6#$DA#$D8#$DB#$A1#$EA#$13#$C6#$B3#$D1
    + ' '#$B3#$CF#$DB#$D8#$E1#$D1#$DA' '#$C6#$DA#$D8#$DB#$A1':  '#$BF#$DB#$D7
    + #$E8#$B3' '#$C8#$DE#$CF#$E8#$C1#$E8#$C1' '#$CA#$DA' '#$D1#$E1#$B4#$DA' '#$D7
    + #$DD#$CF#$B3#$E8#$D6#$DB#$C2': '#$1B'CONFIG.SYS '#$D1#$E1#$B4#$DB' '#$D8
    + #$E1#$D1#$DA' '#$C6#$DA#$D8#$DB#$A1#$EA#$10#$BF#$DB#$D7#$E8#$B3#$CF' '#$CA
    + #$DD#$BD' '#$A4#$BC#$E8#$B8#$D2'l'#$CC#$DE#$D1#$E8#$CE' '#$C4#$E1#$B4#$DB
    + #$CA#$DA#$B3#$DD' '#$B8#$DB#$D8#$E8#$C6' '#$CA#$DA' '#$D5#$DB#$CF#$E5#$C6
    + #$DA#$CC#$DA' '#$CA#$DA#$B9#$C6#$E8#$C2#$DD'; '#$C2#$DC#$CF' '#$B3#$E8#$D6
    + #$E1#$C2#$E8#$CF' '#$C2#$DC#$CF' '#$B8#$DA#$CA#$DB#$CF#$E1' '#$CA#$C4#$D2
    + #$E1#$EA' '#$CB#$DA#$D6#$DA' CONFIG.SYS '#$CF#$E1' SET LANGUAGE= '#$D8#$E1
    + #$CA#$EA'wOS/2-0 '#$C8#$E8#$CF#$DA#$C3#$CC#$DB#$B3' HPFS '#$CA#$DB#$CB#$DA
    + #$B5#$CF#$E1' (0',
    '7h) '#$D7#$E8#$C3#$DA#$C8#$DB#$C2' '#$D8#$E1#$CA#$EA' '#$BF#$DB#$D7#$E8
    + #$B3#$CF' '#$C8#$E8#$CF#$C3#$CC' 4 MB '#$CA#$DD#$BD' '#$A4#$BC#$E8#$B8#$D2
    + ' '#$C8#$DA#$A6#$A1' '#$B4#$DA#$D1#$DB' '#$CF#$D8#$DB#$CA' (OS2LDR, OS2KRNL, HPFS.IFS)'#$EA
    + 'o'#$BF#$DB#$C9#$D1#$E8#$BD' HPFS'#$EA' NTFS '#$CF#$E1' Windows '#$B0' Linux '#$D7
    + #$D8' '#$A4#$A2#$D5#$DC#$C4#$DA#$CF' '#$D7#$D8#$BA'; OS/2-0 '#$A8#$CB#$CE
    + #$CF#$DD' '#$A5#$CF#$CC#$E8#$CB' '#$D8#$DD#$AC#$EA' '#$C9#$CF#$E8#$CC#$DA
    + #$BD' '#$C6#$DA#$D8#$DB#$A1': '#$C9#$DA#$A6#$D1' '#$CF#$B4#$DB' '#$C8#$DD
    + #$C6#$A3#$D7#$E8#$C3#$DA#$C8#$C6#$EA'('#$CC#$DA#$A8#$D7' '#$CA#$DA' Tab '#$B0
    + ' Enter '#$B8#$DA#$CA#$DB' '#$CA#$E8#$CE#$CA#$D8#$DA#$CF' '#$B3#$CF#$C6
    + #$E8#$C2#$DD#$EA'*'#$D7#$E8#$C3#$DA#$C8#$C6#$CF#$DD' '#$CA#$DA#$D8,
    #$DA#$CF#$DB' '#$B3#$CC#$E8#$C8#$E8#$CE#$DD#$BD#$CF' '#$C8#$DD#$C6#$A3#$A5
    + #$CF#$CC#$E8#$CB' '#$B3#$CF#$DB#$CA#$E1'?)'#$CA#$DB#$CB#$DA#$B5' '#$C9#$CF
    + #$E8#$CC#$DA#$BD' '#$B3#$CF#$DB#$CA#$E1'? '#$AC#$D8#$DA#$CF' '#$D7#$CA#$DD
    + ' '#$C2#$C3#$E8#$CE' '#$D8#$BA#$DB#$CD#$DB#$CA#$EA' '#$C9#$CF#$E8#$CC#$DA
    + #$BD' '#$B8#$DA#$D1#$DB#$B9#$DB', '#$A4#$C8#$E1#$B3#$E8#$D6#$DA' '#$B3#$CF
    + #$C6#$E8#$C2#$DD'...'#$03#$E3#$E9#$EB#$07#$C7#$C9#$F0#$B4' '#$FA#$E4#$04
    + #$ED#$B2#$B4#$CB#$04#$CD#$EF#$B2#$EB#$14#$B8#$EE#$F0#$B2#$DA#$EB' '#$FA
    + #$E4' '#$B8#$B2#$E8#$AF' '#$E7#$FB#$C9#$FB#$CE#$0D#$ED#$FB#$C9#$E4#$CE#$B0
    + ' '#$F9#$C6#$B2#$FB#$EE#$B4#$0C#$ED#$FB#$C9#$E4#$CE#$B0' '#$F9#$F0#$EE#$B2
    + #$BD#$13#$EA#$B2#$D6#$B9#$EE#$B0' '#$C6#$FB#$C6#$BF' '#$B2#$E4' '#$FA#$E9
    + #$BF#$B4#$10#$B8#$EE#$F0#$B2#$DA#$EB' '#$FA#$E4' PCMCIA'#$10#$B8#$EE#$F0
    + #$B2#$DA#$EB' '#$FA#$E4' CD-ROM'#$05#$C9#$BB#$EE#$C9#$B6#$19#$B8#$EE#$F0
    + #$B2#$DA#$EB' '#$FA#$E4' '#$B8#$B2#$E8#$AF' '#$B2#$FB#$C7,
    #$FB#$EB' '#$FA#$BB#$E9#$EB#$15#$B8#$EE#$F0#$B2#$DA#$EB' '#$FA#$E4' '#$C9
    + #$BB#$B6#$B0#$C7#$B0' SCSI'#$0F#$EC#$FB#$F3#$EE' '#$B3#$D2#$EE' '#$B8#$EE
    + #$F0#$B2#$DA#$EB#$11#$F1#$E8#$AF' '#$C9#$E6' '#$F1#$C9#$B2#$D0#$B0' PS/2'#$0C
    + #$C9#$FB#$DE#$B4' '#$FD#$E4' '#$CD#$EF#$B2#$EB#$05#$ED#$FB#$E6#$EE#$C9#$09
    + #$EC#$FB#$F3#$EE' '#$FA#$F8#$F0#$E4#$0D#$FD#$F2' '#$B3#$D2#$EE' '#$B8#$EE
    + #$F0#$B2#$DA#$EB#$04#$C9#$E6#$FB#$C6#$15#$EC#$FB#$F3#$EE' '#$E3#$E9#$CE
    + #$EE#$EB' '#$C9#$BB#$EE#$C9#$B6' '#$FA#$F8#$F0#$E4#$0C#$B8#$C5#$B2#$EE#$D0
    + ' '#$C9#$B2#$E4#$C6#$F0#$C5#$0F#$B3#$FB#$D2#$EE#$B9' '#$FA#$E4' OS/2-0'#$04
    + #$CD#$B6#$B0#$F0#$03#$C6#$C6#$EB#$06#$FA#$DA#$FB#$CE#$F0#$B9#$08#$F1#$E6
    + #$BF' '#$FA#$E8#$B2#$C5#$09#$CB#$B2#$DD#$AF' '#$E7#$B4#$B2#$E2#$05#$C4#$F0
    + #$CE#$EE#$EB#$09#$C6#$FB#$C6#$EB#$AF' '#$CF#$F0#$C5#$0D#$E7#$FB#$E4#$D0
    + #$B9' '#$FA#$E4' '#$EA#$B2#$D6#$EE#$11#$EA#$FB#$CE#$E2#$B9' '#$FA#$E4' '#$E3
    + #$CE#$C7' '#$C7#$C9#$B2#$F2#$08#$E5#$EE#$BB#$FB#$EB#$C9#$B2#$E0,
    #$0E#$B3#$B2#$C5#$B9#$EE#$B0' '#$B2#$E4' '#$B0#$CB#$BF#$B0#$10#$FA#$E9#$E2
    + #$B9#$EE#$EB' '#$FA#$E4' '#$EC#$F0#$E9#$F8#$B2#$E0#$0A#$E7#$EB#$E4#$EB' '#$B3
    + #$FB#$D2#$EE#$B9#$0A#$B3#$FB#$D2#$EE#$B9' '#$ED#$B2#$CE#$AF#$0A#$B3#$FB
    + #$D2#$EE#$B9' '#$C6#$FB#$C6#$BF#$04#$C9#$F2#$B2#$B4#$06#$EC#$FB#$F8#$B2
    + #$EE#$B4#$08#$EC#$FB#$C9#$E4' '#$DF#$C8#$C3#$13#$EC#$FB#$C9#$E4' '#$B3#$D2
    + #$EE' '#$EC#$FB#$EB' '#$FD#$D2#$C3' '#$CD#$B0#$08#$E3#$CE#$C7' '#$FA#$E9
    + #$E6#$B0'.('#$F1#$C6#$C9#$E4' '#$CB#$FB#$F0#$BF#$B9') '#$EA#$B2#$D6#$EE
    + ' '#$E7#$F8#$B2#$E0' '#$B2#$E4' '#$FA#$E6#$C6#$C9#$E4#$C9#$B2#$E4' '#$FA
    + #$E9#$D9#$B0' - HPFS1(NTFS.IFS) '#$E3#$C9#$B9#$D0#$EB' '#$F4#$B9#$B2#$CE
    + ' '#$FD#$E4' Linux '#$C9#$F0#$B0' NTFS - Windows=(DOS, Windows, Linux (FAT32.IFS :'#$E7
    + #$B4#$B2#$E2' '#$FD#$E4' ',
    #$FD#$EE#$F4#$CA#$B6' '#$F1#$E6#$BF' '#$C9#$F2' - FAT327(HPFS, NTFS, FAT32) '#$EC
    + #$FB#$F4#$E4#$C9' '#$EC#$FB#$E9#$F8#$B2#$E0' '#$F1#$C6#$F0#$BF#$F0#$EB' :'#$EC
    + #$FB#$C9#$E4' '#$F1#$EE' '#$BA#$FB#$EB#$C9#$B2#$E0#$0B#$EC#$FB#$C9#$E4' '#$BA
    + #$FB#$EB#$C9#$B2#$E0'$Presentation Manager '#$C9#$F0#$B0' '#$EA#$B2#$D6
    + #$EE' '#$F9#$C6#$B2#$FB#$EE#$B4'(LaunchPad '#$C9#$F0#$B0' (Workplace Shell) '#$B5
    + #$B2#$BB' '#$E3#$CE#$FB#$C7#39'(...ATTRIB, XCOPY, EDLIN) '#$EA#$B0#$C9#$E6
    + #$F0#$C9#$B6' '#$F9#$C6#$B2#$E0#$B0'!(TEST*.EXE) '#$EA#$B0#$C9#$E6#$F0#$C9
    + #$B6' '#$C0#$EE#$B2#$BF' '#$F9#$C9#$FB#$C9#$B4#$F8#$B2#$E8#$1B'(4 MB) '#$E3
    + #$CE#$C7' '#$F9#$CB,
    #$B2#$BF#$EB' '#$EC#$FB#$EB' '#$F9#$C9#$F0#$EB#$FB#$EB'<(...Astromancie, Onirologie ,'#$BE
    + #$EE#$C9#$D5#$D0' ,Klondike) '#$C2#$FB#$C9#$E0#$B9' '#$C9#$F0#$B0' '#$E7
    + #$FB#$F4#$E4'8('#$C7#$C9#$B2#$E4' '#$C7#$EE#$EF#$B2#$CE' ,Notator ,'#$C9
    + #$F8#$FB#$E9#$B6' MP3 ,'#$CB#$B0#$F0#$AF' '#$E7#$BB#$FB#$BF#$FB#$C7') '#$B2
    + #$FB#$C7#$FB#$EB' '#$FA#$BB#$E9#$EB'D(PING ,'#$F0#$FB#$F8#$B0#$C9#$C7' '#$E3
    + #$C9#$F0' '#$BA#$FB#$EE' PRO/1000, PCnet ; Outlink, SMB) '#$E3#$C9#$F0' '#$BA
    + #$FB#$EE' TCP/IP'#$08#$EC#$FB#$C9#$E4' '#$B3#$D2#$EE#$10#$EC#$FB#$C9#$E4
    + ' '#$D7#$F0#$C9#$D0' '#$F1#$C9#$B2#$B4#$F0#$C6#$14#$C6#$FB#$C6#$EB#$AF' '#$CF
    + #$F0#$C5' '#$EC#$FB#$EB' OS/2-0o.'#$B2#$E6#$F0#$F2,
    ' '#$D7#$F0#$C9#$D0' '#$FD#$CE' '#$E3#$CE#$C7' '#$C7#$C9#$B2#$F2' '#$FD
    + #$E4' CD-ROM '#$C9#$FB#$DE#$B4' OS/2-0 '#$C6#$DA#$B4' '#$FD#$E4' '#$CD#$B0
    + ' .'#$FD#$F2' '#$B2#$B9#$C9#$E4' '#$B3#$D2#$EE' '#$C9#$B6' '#$E3#$CE#$C7
    + ' '#$C7#$C9#$B2#$F2' '#$FA#$E4' '#$C9#$BB#$F0#$FB#$B6#$EB#$E4' '#$F0#$E4
    + ' OS/2-0 '#$EA#$B0#$C9#$E6#$F0#$C9#$B6' '#$F1#$FB#$A6'.'#$EC#$FB#$F2' '#$FD
    + #$B9#$EE#$C1' '#$B0#$CB#$BF#$B0' '#$C9#$F0#$B0' '#$BA#$FB#$EB#$C9#$B2#$E0
    + ' '#$C9#$F0#$B0' '#$FD#$B9#$C9#$E4' '#$EA#$FB#$CE#$E2#$B9' '#$E3#$CE#$C7
    + ' '#$C6#$F0#$C5' '#$B5#$AF' :'#$B3#$FB#$D2#$EE#$B9' '#$C6#$FB#$C6#$BF' .'#$FD
    + #$F2' '#$B2#$B9#$C9#$E4' '#$E7#$B2#$EB#$DA#$B9#$CE#$B0' '#$B3#$B2#$C5#$B9
    + #$EE#$B0' '#$F1#$C6#$D0' '#$FD#$D5' '#$C9#$F0#$B0' ('#$F1#$E6#$BF' '#$FA
    + #$E8#$B2#$C5' '#$F9#$C9#$B2#$CE' '#$B2#$FB' '#$F1#$D2#$C3' HPFS '#$F1#$C6
    + #$F0#$BF#$F0#$EB') '#$E3#$CE#$C7' '#$C7#$C9#$B2#$F2' '#$FA#$E9#$F3#$B6,
    ' OS/2-0 :'#$B3#$FB#$D2#$EE#$B9' '#$ED#$B2#$CE#$AF'#.'#$FA#$E9#$EB' '#$EC
    + #$FB#$F3#$EE' '#$E3#$CE#$C7' '#$C7#$C9#$B2#$F2' SATA '#$B2#$FB' IDE '#$FA
    + #$F8#$F0#$E4'w.'#$EC#$FB#$EE#$C1' '#$ED#$E4#$FB#$F8#$AF' '#$B2#$E8#$B0#$F0
    + ' '#$F4#$B9#$B2#$CE' '#$FD#$E4' '#$CD#$B0' '#$FD#$FB#$E8' '#$FD#$E4' '#$FD
    + #$EE#$E8#$C6#$B4' '#$F0#$E4' '#$B3#$B2#$C5#$B9#$EE#$B0' '#$FA#$CE#$E4' .'#$EC
    + #$FB#$EE#$C1' OK '#$F0#$B9' '#$EC#$FB#$F2' '#$B8#$CE#$C9#$C6' '#$B3#$B2
    + #$C5#$B9#$EE#$B0' '#$FD#$E4' '#$E3#$E9#$EB' '#$C9#$F0#$B0' '#$C9#$F8#$FB
    + #$F0#$C7#$C9#$B2#$F2' '#$FD#$F8#$E6' '#$FD#$FB#$C6' '#$FD#$C1#$FB#$EE' '#$C9
    + #$E6#$B0#$0F#$B8#$B2#$B4#$FB#$B9#$C9#$B9' '#$FA#$F8#$B2#$E2#$B2#$E9#$D9
    + #$04#$EA#$B2#$D6#$EE#$0F#$B8#$B2#$E8#$AF' '#$B3#$D2#$EE' '#$B8#$E2#$F0' '#$CD
    + #$B0'k.'#$EC#$FB#$EE#$C1' '#$EC#$FB#$F8#$B2#$EE#$B4' '#$C9#$F0#$B0' '#$EC
    + #$FB#$F4#$E4#$E8' '#$EC#$FB#$EB' MB '#$CB#$F8#$B2#$CE' '#$AB#$EC#$FB#$EE
    + #$C1' ',
    #$F1#$E6#$BF' '#$FA#$E8#$B2#$C5' '#$FD#$FB#$E8' '#$FD#$E4' '#$FD#$EE#$B2
    + #$EE#$B4' '#$F1#$D2#$C3' HPFS .'#$B2#$E6#$F0#$F2' '#$B3#$D2#$EE' OS/2-0 '#$EC
    + #$FB#$EB' '#$CD#$BF' '#$EC#$FB#$EE#$C1' '#$F1#$D2#$C3' '#$F1#$F0#$1F'.'#$EC
    + #$FB#$F3#$EE' '#$E3#$CE#$C7' '#$C7#$C9#$B2#$F2' SATA '#$B2#$FB' IDE '#$FA
    + #$F8#$F0#$E4#$04' '#$E3#$CE#$C7#$19#$CB#$F8#$B2#$CE' / '#$F0#$FB#$F8#$B0
    + #$C9#$C7' / '#$EA#$CE#$E2' / '#$F1#$D2#$C3#$0A':(MB) '#$CB#$F8#$B2#$CE#$0B
    + ' :'#$F1#$D2#$C3' '#$B3#$C5#$B9#$EE#$EB#$04' '#$E3#$CE#$C7#$0A':'#$EA#$B2
    + #$D6#$EE' '#$E7#$F8#$B2#$E0#$0C':'#$E7#$B4#$FB#$E8' '#$EA#$F0#$FB#$E8#$B0
    + #$F0'3.'#$FD#$F2' '#$B2#$B9#$B2#$BF' '#$BA#$EB' '#$B2#$BB#$FB#$C7' '#$B0
    + #$C9#$B2#$CE' '#$B2#$E4' '#$FD#$D2#$C3' '#$FD#$CE' '#$FD#$EE#$C9#$E4' '#$BA
    + #$FB#$EB#$C9#$B2#$E0' :'#$F1#$B2#$B4#$B9#$EE#$B0'2 :'#$EC#$FB#$EE#$C1' '#$B0
    + #$CB#$BF#$B0' '#$FD#$E4' OS/2-',
    '0 '#$FD#$FB#$E8' '#$FD#$E4' '#$FD#$EE#$C9#$E4' '#$B3#$D2#$EE' '#$C9#$B6
    + ' '#$F0#$FB#$F8#$B0#$C9#$C7' '#$CD#$B0#$0B' :'#$F1#$E6#$BF' '#$C9#$B2#$E4
    + #$C9#$C6#$0C' :'#$F1#$E6#$BF' '#$B3#$B2#$FB#$B9#$CE#$C6'$.'#$EC#$FB#$F2
    + ' '#$FA#$F2#$C9' '#$F0#$F2' '#$E7#$E2#$B9#$EE#$EB' '#$C9#$B6' '#$E3#$CE
    + #$C7' '#$C7#$C9#$B2#$F2' '#$EC#$FB#$E9#$F8#$B2#$E0#$17'...'#$EC#$FB#$C9
    + #$E4' '#$C9#$B2#$D6#$B9#$EE#$B0' '#$EA#$C9#$E4' '#$F1#$B0#$C9#$B4#$0C':'#$E7
    + #$F8#$B2#$E0' '#$F1#$C6#$F0#$BF#$F0#$EB#$12'.'#$FA#$F8#$E6#$F0#$F2' '#$EA
    + #$B2#$E4#$B2#$EE' '#$B3#$FB#$D2#$EE#$B9#$1B'.'#$FA#$F8#$E6#$F0#$F2' '#$E7
    + #$EB#$E4#$EB' '#$B3#$FB#$D2#$EE#$B9' '#$FA#$E4' OS/2-0'#$13') '#$EC#$FB
    + #$F8#$F0#$F2' '#$E7#$E2#$EE' '#$EC#$FB#$E9#$F8#$B2#$E0' 6.'#$B2#$E6#$F0
    + #$F2' :C '#$F0#$FB#$F8#$B0#$C9#$C7' % '#$F1#$D2#$C3' :'#$FD#$F2' '#$FA#$B9
    + #$C9#$E4' '#$D7#$F0#$C9#$D0' OS/2-0 '#$B3#$B0' '#$E3#$CE#$C7' '#$C7#$C9
    + #$B2#$F2'{.'#$EC,
    #$FB#$F2' '#$FA#$B9#$E4#$CE' '#$B2#$BF' '#$FA#$E8#$C6#$B4' '#$EC#$FB#$EB
    + ' '#$B8#$B2#$B4#$FB#$B9#$C9#$B9' '#$FA#$E4' '#$EA#$B2#$D6#$EE' '#$EC#$FB
    + #$EB' '#$C6#$DA#$B4' '#$B8#$B2#$B4#$FB#$B9#$C9#$B9' '#$F9#$C9#$CE#$F0#$C6
    + ' '#$C9#$F0#$B0' (%) '#$ED#$B2#$B4#$CB' .'#$EC#$FB#$EE#$C1' '#$EC#$FB#$C9
    + #$E4' '#$D7#$F0#$C9#$D0' '#$F1#$C9#$B2#$B4#$F0#$C6' '#$C9#$F0#$B0' '#$EC
    + #$FB#$E8#$B2#$E4#$EE' '#$FD#$CE' '#$F0#$FB#$F8#$B0#$C9#$C7' CD-ROM'#$1A
    + '.'#$FD#$F2' '#$FA#$F8#$F0#$F2' '#$F9#$C9#$F4#$B4' '#$E7#$F0#$C6#$BF' '#$FA
    + #$E4' '#$EC#$F0#$D2#$C3'!.'#$EC#$FB#$F8#$F2#$B2#$C1' 16 MB '#$EA#$E4' '#$CB
    + #$B0' '#$EA#$E4' '#$F0#$E4' '#$FD#$D2#$C3' '#$E3#$FB#$B0#$17'.'#$FA#$B4
    + #$B0#$C9#$C5' '#$EC#$FB#$EB' '#$FD#$EE#$F4#$E4#$E8' '#$C9#$B6' '#$E3#$CE
    + #$C7#$13'.'#$EC#$FB#$EE#$C1' '#$F1#$E6#$BF' '#$FA#$E8#$B2#$C5' '#$FD#$E9
    + #$F3#$B6#$0E' :'#$EC#$FB#$C9#$E4' '#$DF#$C8#$C3' '#$F1#$D2#$C3' .'#$B2#$E6
    + ' '#$FD#$F8#$B2#$BF' '#$F0#$F2' ',
    #$D8#$F8#$B2#$D4' '#$B2#$BB#$FB#$C7' '#$B0#$C9#$B2#$CE' '#$B2#$E4' '#$CD
    + #$B0'_.'#$EC#$FB#$F8#$B2#$EE#$B4' '#$F1#$C9#$B2#$B4#$F0#$C6' '#$FD#$E4' '#$C9
    + #$E4' '#$DF#$C8#$C3' '#$FD#$D2#$C3' :'#$FD#$FB#$F2#$B2#$C1' '#$B2#$EE#$F0
    + #$F2' '#$FA#$E8#$B2#$C5' (2 MB) '#$D7#$F0#$C9#$D0' '#$B2#$E4' '#$E3#$CE
    + #$C7' '#$FD#$FB#$E8' '#$FD#$E4' '#$FD#$E2#$B2#$E9#$D9' '#$FD#$E4' '#$CB
    + #$B2#$DD#$AF' '#$FD#$E4' OS/2-0/.'#$EC#$FB#$F8#$B2#$EE#$B4' '#$E3#$FB#$B0
    + ' '#$EC#$FB#$EB' '#$F1#$E6#$BF' '#$FA#$E8#$B2#$C5' '#$B2#$FB' '#$EC#$FB
    + #$EE#$C1' (07h) '#$F1#$D2#$C3' HPFS'#$18' '#$FA#$B4#$B0#$C9#$C5') '#$B0
    + #$F0#$F2' '#$EA#$B2#$E4#$B2#$EE' '#$BA#$FB#$EB#$C9#$B2#$E0'8.'#$EC#$FB#$C9
    + #$E4' '#$E7#$B2#$EB#$DA#$B9#$CE#$B0' '#$B3#$FB#$D2#$EE#$B9' '#$C6#$FB#$C6
    + #$BF' :'#$EC#$FB#$F3#$EE' '#$F1#$E6#$BF' '#$FA#$E8#$B2#$C5' '#$C9#$B6' '#$E3
    + #$CE#$C7' '#$C7#$C9#$B2#$F2' '#$FA#$E9#$F3#$B6#$14'.'#$B2#$E9#$EB' '#$EC
    + #$FB,
    #$F3#$EE' '#$C9#$B6' CD-ROM ).'#$FD#$F2' '#$B2#$BB#$F0#$F4#$C1' '#$B8#$F3
    + #$B4' ('#$D7#$F0#$C9#$D0' '#$B2#$E4' '#$E3#$CE#$C7') '#$F1#$E2#$B2#$E9#$D9
    + ' '#$B2#$E4' '#$CB#$B2#$DD#$AF#$13'.'#$B2#$B9#$E4#$CE' '#$B2#$BF' '#$EC
    + #$FB#$F3#$EE' '#$B2#$F4#$CA#$B6' '#$11' :'#$B2#$E4#$CE' '#$F0#$F2' '#$EC
    + #$FB#$F3#$EE' '#$E7#$E2#$EE'$ :'#$FD#$F2' '#$D6#$F0#$E0#$C3#$EB' '#$FD#$CE
    + ' '#$FD#$EE#$F4#$E4#$E8' '#$B2#$FB' '#$FA#$F8#$F0#$F2' '#$F9#$C9#$F4#$B4
    + ' '#$E3#$CE#$C7#$1C'.'#$B2#$E4#$CE' '#$B2#$BF' '#$B2#$F4#$E4#$E8' '#$EC
    + #$FB#$F3#$EE' CONFIG.SYS'#$14#$F1#$E2#$B2#$E9#$D9' '#$B2#$E4' '#$CB#$B2
    + #$DD#$AF' '#$B2#$E4' '#$E3#$CE#$C7#$8E'.'#$FD#$F2' '#$FA#$B9#$B2#$BF' '#$ED
    + #$B4' =SET LANGUAGE '#$EC#$FB#$EB' CONFIG.SYS '#$ED#$B2#$B4#$CB' .'#$EC
    + #$FB#$F2' '#$FD#$B9#$E8#$C6#$B4' '#$FD#$CE' '#$EC#$F0#$C6#$FB#$E9#$E4' '#$FA
    + #$E4' '#$C9#$FB#$B9,
    ' '#$FD#$EE#$B2#$C5' '#$FD#$E8#$B0#$F0' '#$C9#$FB#$B9' '#$AC#$EC#$FB#$EE
    + #$C1' '#$ED#$B0#$F0#$EE#$D9' '#$B2#$FB' '#$ED#$E4#$FB#$F8#$AF' '#$B2#$E4
    + ' '#$B3#$B2#$C5#$B9#$EE#$B0' '#$FA#$CE#$E4' '#$FD#$FB#$E8' '#$FD#$E4' '#$FD
    + #$EE#$F4#$E4#$FB#$C6' '#$EC#$FB#$C9#$C6#$E2#$82'.(OS2LDR, OS2KRNL, HPFS.IFS) '#$EC
    + #$FB#$F2' '#$FD#$B9#$F2#$C9' '#$FA#$E8#$B2#$C5' '#$FD#$FB#$E8' '#$FD#$E4
    + ' '#$FD#$E2#$B2#$E9#$D9' '#$FD#$E4' '#$CB#$B2#$DD#$AF' 4 MB '#$FD#$E9#$F3
    + #$B6' '#$FD#$E4' '#$E3#$CE#$C7' .'#$FD#$F2' '#$B2#$B9#$F0#$F2' '#$B3#$D2
    + #$EE' '#$EC#$FB#$EB' (07h) '#$FD#$D2#$C3' HPFS '#$F9#$C6#$B2#$FB#$EE#$B4
    + ' '#$E3#$FB#$B0' OS/2-0'#$AD'.'#$B3#$FB#$D2#$EE#$B9' '#$F1#$C9#$B2#$B4#$F0
    + #$C6' '#$C9#$E4' '#$F4#$E4#$C9' '#$EC#$FB#$E9#$F8#$B2#$E0' :'#$EC#$FB#$C9
    + #$E4' '#$F1#$EE' '#$BA#$FB#$EB#$C9#$B2#$E0' .'#$FD#$F2' '#$B2#$B9#$F0#$F2
    + ' ',
    #$D7#$F0#$C9#$D0' '#$FD#$CE' '#$EC#$F0#$EE#$F0#$C6' OS/2-0 '#$AC#$FD#$F2
    + ' '#$B2#$B9#$F0#$F2' '#$ED#$B2#$CE#$AF' '#$F1#$E8#$C6#$B2#$B4#$B9' '#$B2
    + #$E4' '#$EC#$F0#$E9#$F8#$B2#$E0' '#$F4#$B9#$B2#$CE' '#$FD#$E4' Linux '#$C9
    + #$F0#$B0' Windows '#$FD#$CE' NTFS .'#$EA#$B2#$D6#$EE' '#$E7#$F8#$B2#$E0
    + ' '#$B2#$E4' OS/2 '#$AB#$FD#$F2' HPFS '#$F1#$C6#$D0' '#$FD#$D5'*.'#$EC#$FB
    + #$C9#$E4' '#$E7#$B2#$EB#$DA#$B9#$CE#$B0' '#$EC#$FB#$C6#$FB#$E9#$E4' Enter '#$C9
    + #$F0#$B0' Tab '#$B2#$FB' '#$CD#$EF#$B2#$EB'.'#$AE#$EC#$FB#$C9#$E4' '#$D7
    + #$F0#$C9#$D0' '#$F1#$C9#$B2#$B4#$F0#$C6' '#$C9#$BB#$F0#$FB#$B6#$EB#$E4' '#$C9
    + #$E4' '#$E7#$E4#$EE' '#$C9#$F2#$B2#$B4' '#$FD#$CE' '#$B3#$FB#$D2#$EE#$B9
    + '1.'#$B2#$E6' '#$FD#$F8#$B2#$BF' '#$F0#$F2' '#$D8#$F8#$B2#$D4' '#$B2#$BB
    + #$FB#$C7' '#$B0#$C9#$B2#$CE' '#$B2#$E4' '#$CD#$B0' '#$AE#$EC#$FB#$C9#$E4
    + ' '#$BA#$FB#$EB#$C9,
    #$B2#$E0' '#$F1#$D2#$C3' ...'#$EC#$FB#$C9#$E4' '#$C9#$B2#$D6#$B9#$EE#$B0
    + ' '#$AB#$FD#$F2' '#$B2#$F2#$C9' '#$F0#$F2' '#$BA#$FB#$EB#$C9#$B2#$E0#$04
    + #$C4#$E1#$D7#$E9#$06#$B3#$DC#$CA#$E5#$CF#$BF#$05#$CB#$DA#$D7#$E9#$DA#$04
    + #$CC#$DA#$A9#$D7#$17#$D7#$DC#$CF#$DC#$A4#$D1' '#$BA#$80#$C2#$CF#$DA#$A2
    + ' '#$C4#$DC' '#$D7#$D8#$DA#$A6#$C2#$DA#$0A#$CC#$DD#$81#$B4' '#$D7#$B3#$CF
    + #$DC#$C6#$0A#$C4#$DE#$BA#$DC' '#$D7#$B3#$CF#$DC#$C6#$10#$A8#$81#$C6#$C2
    + ' '#$A9#$CF#$BA#$DA' '#$C8#$E8#$CF#$CA#$80#$C5#$0D'PCMCIA '#$D7#$D8#$DA
    + #$A6#$C2#$DA#$0D'CD-ROM '#$D7#$D8#$DA#$A6#$C2#$DA#$07#$C8#$E8#$CF#$DB#$80
    + #$BD#$CF#$1A#$CC#$D1#$BD#$DC#$CC#$DC#$BF#$DC#$A5' '#$BA#$80#$C2#$CF#$DA
    + #$A2' '#$C4#$DC' '#$D7#$D8#$DA#$A6#$C2#$DA#$12'SCSI '#$A4#$BF#$E2#$C8#$BD
    + #$CF' '#$D7#$D8#$DA#$A6#$C2#$DA#$12#$D7#$D8#$DA#$A6#$C2#$DA' '#$A6#$80#$D7
    + #$BD#$DA#$D1' '#$C6#$D8#$DC#$A2#$10'PS/2 '#$D7#$80#$B3#$E1#$C2#$B3' '#$BA
    + #$80#$C2#$CF#$09#$CC#$DA#$A9#$D7' '#$C6#$D8#$DC#$A2#$05,
    #$CF#$80#$B5#$DC#$C6#$08#$B3#$E5#$A7' '#$C6#$D8#$DC#$A2#$10#$D7#$D8#$DA
    + #$A6#$C2#$DA' '#$A6#$80#$D7#$BD#$DA#$D1' '#$D8#$E2#$03#$D8#$E5#$CF#$16#$B3
    + #$E5#$A7' '#$C8#$E8#$CF#$DB#$80#$BD#$CF' '#$BA#$DD#$82#$DB#$A5' '#$C6#$D8
    + #$DC#$A2#$0C#$A5#$C8#$C1#$E1' '#$A5#$C8' '#$C8#$B9#$DA#$C1#$11'OS/2-0 '#$A6
    + #$80#$D7#$BD#$DA#$D1#$E1#$D7#$E9#$C6#$05#$C8#$DB#$81#$B9#$E1#$03#$CC#$C4
    + #$C4#$08#$D4#$DB#$D7#$C2#$DA#$CF#$DB#$C2#$08#$B4#$DA#$D1#$DC' '#$C3#$DA
    + #$A2#$07#$CA#$DE#$BD' '#$CD#$E5#$B5#$07#$CF#$81#$C4' '#$B3#$CF#$E5#$0B#$BA
    + #$DC' '#$A5#$A6#$A5#$A2' '#$C6#$DE#$80#$0C#$D7#$DB#$D7#$BD#$CC' '#$D7#$80
    + #$CF#$B8#$C6#$DA#$10#$D8#$DA#$CF#$BF' '#$BF#$DB#$D7#$B3' '#$C4#$DC' '#$D4
    + #$80#$BF#$06#$C9#$DA#$CF#$CC#$E2#$BD#$0E#$D8#$DB#$81#$D7#$DB#$A5#$A2' '#$C4
    + #$DC' '#$B8#$E5#$C1#$10#$C9#$DA#$A7#$D1#$DA#$A2' '#$C4#$DA' '#$C2#$CA#$DA
    + #$C4#$D1#$DA#$13#$A6#$80#$D7#$BD#$DA#$D1#$E1#$D7#$E9#$C6' '#$C8#$DE#$CF
    + #$DC' '#$D8#$E5#$A7#$0F#$D7#$E6#$B4#$DC' '#$A6#$80#$D7#$BD#$DA#$D1#$E1#$D7
    + #$E9#$C6#$0F#$A8#$81#$C6,
    #$C2' '#$A6#$80#$D7#$BD#$DA#$D1#$E1#$D7#$E9#$C6#$08#$CA#$DA#$D8#$CF' '#$BA
    + #$DA#$B0#$04#$CA#$C1#$DA#$B0#$05#$CC#$DB#$BD#$DA#$B0#$16#$A6#$D7' '#$CB
    + #$DA#$B5' '#$D4#$DB#$81#$B8' '#$A6#$80#$D7#$BD#$DA#$D1' '#$B3#$CF#$E5#$09
    + #$A4#$B5#$D1#$DC' '#$BF#$DB#$D7#$B3'(HPFS - '#$A8#$81#$B8' '#$D7#$CC#$CF
    + #$81#$C3#$DA' '#$C9#$DA#$A7#$D1' '#$D7#$DB#$D7#$BD#$CC' ('#$D7#$DB#$C9#$E9
    + #$DA#$CF#$D7#$E9#$DC')-NTFS - Windows '#$A4#$C2#$E1' Linux '#$C6#$DA#$D1
    + ' '#$D7#$DA#$A2#$BB#$DA' (NTFS.IFS)<FAT32 - '#$D8#$CF' '#$C3#$DA#$A2' '#$C8
    + #$82#$E8#$D8#$DB#$A5' '#$BA#$DA#$A2#$C4#$DA': DOS, Windows, Linux (FAT32.IFS)5'#$C9
    + #$DA#$CF#$CC#$E2#$BD' '#$C6#$DA' '#$B3#$CF#$E5': '#$CC#$E6#$BA#$DE#$C4#$DA
    + ' '#$C9#$DA#$A7#$D1#$DA#$A2' '#$CF#$81#$B4#$E5' (HPFS,',
    ' NTFS, FAT32)'#$0A#$C9#$DA#$CF#$CC#$E2#$BD' '#$B3#$CF#$E5'"'#$CC#$DE#$D1
    + ' '#$D7#$DB#$D7#$BD#$CC' '#$A4#$C2#$E1' Presentation Manager'#39#$BF#$E2
    + #$D7#$B3#$BD#$DA#$C8' (Workplace Shell) '#$A4#$C2#$E1' LaunchPad('#$D7#$D8
    + #$DE#$D1#$C2' '#$C8#$E8#$CF#$E5#$B5#$CF#$DA#$CC' (ATTRIB, XCOPY, EDLIN...)#'#$D1
    + #$DA#$A6#$CA#$E8#$CF#$E1#$CF#$DC' '#$BA#$DA#$A2#$B8' '#$C8#$E8#$CF#$E5#$B5
    + #$CF#$DA#$CC' (TEST*.EXE)'#$1D#$CC#$E2#$CC#$E5#$CF#$DC' '#$D4#$DB#$81#$B8
    + ' '#$A5#$CB#$DA#$D7#$DC' '#$BF#$DB#$D7#$B3' (4 MB)@'#$B4#$E1#$BF#$DA#$A2
    + ' '#$A4#$C2#$E1' '#$CC#$C6#$E5#$CF#$80#$BA#$C6' (Klondike, '#$D7#$E9#$C2
    + #$CF#$80#$BA', Astromanci',
    'e, Onirologie...)7'#$CC#$D1#$BD#$DC#$CC#$DC#$BF#$DC#$A5' ('#$BF#$DB#$BA
    + #$DC#$BD#$D1' '#$C5#$DD#$C6#$DC', MP3 '#$C8#$D1#$E1#$A4#$CF', Notator, '#$D7
    + #$DA#$A9#$A2#$BF' '#$B3#$DA#$CF#$BF')CTCP/IP '#$C6#$E2#$81#$BD#$D4#$CF#$B3
    + ' (PRO/1000, PCnet ; Outlink, SMB '#$C6#$E2#$81#$BD#$D4#$CF#$B3' '#$BF#$CF
    + #$DA#$A7#$D4', PING)'#$0A#$A6#$80#$D7#$BD#$DA#$D1' '#$B3#$CF#$E5#$0C#$CC
    + #$DD#$82' '#$B8#$DA#$D1#$DE' '#$B3#$CF#$E5#$17'OS/2-0 '#$D4#$DB#$81#$B8
    + ' '#$BA#$DC' '#$A5#$A6#$A5#$A2' '#$C6#$DE#$80'w'#$A6#$D8' '#$C8#$E8#$CF
    + #$E5#$B5#$CF#$DA#$CC' OS/2-0 '#$C6#$DE#$80' '#$B3#$80#$C8#$DB#$A9#$BD#$CF
    + ' '#$C4#$DC' '#$D8#$DA#$CF#$BF' '#$BF#$DB#$D7#$B3' '#$A8#$81#$C2#$E1' '#$A6
    + #$80#$D7#$BD#$DA#$D1' '#$B3#$CF#$C4#$DA' '#$D8#$E2#$EA,
    ' '#$C9#$DB#$CF' OS/2-0 CD-ROM '#$C2#$E5#$A2' '#$CA#$DB#$C6#$DA#$A2' '#$D8
    + #$DA#$CF#$BF' '#$BF#$DB#$D7#$B3' '#$C2#$E5#$A2' '#$B8#$DA#$D1#$DE' '#$D8
    + #$E5#$D4#$E1#$B5#$DA#$EA#$A6#$D7#$E6#$B4#$DC' '#$A6#$80#$D7#$BD#$DA#$D1
    + #$E1#$D7#$E9#$C6': OS/2-0 '#$C8#$D8#$DB#$D1#$DC' '#$D8#$DA#$CF#$BF' '#$BF
    + #$DB#$D7#$B3' ('#$CC#$E6#$BA#$DE#$C4#$DA' HPFS '#$CB#$DA#$B5' '#$BA#$DA
    + #$A2' '#$D7#$DA#$CF#$DC' '#$B4#$DA#$D1#$DC' '#$C3#$DA#$A2') '#$A4#$C2#$E1
    + ' '#$CC#$DE#$D1' '#$B8#$E5#$C1#$DA#$A2' '#$D4#$CF#$C2#$C4#$DA' '#$D8#$E2
    + #$EA' '#$A8#$81#$C6#$C2' '#$A6#$80#$D7#$BD#$DA#$D1#$E1#$D7#$E9#$C6': '#$C2
    + #$DD#$D7#$DC#$A2' '#$BF#$DB#$D7#$B3' '#$D4#$80#$BF#$C4#$E1' '#$D8#$E5' '#$A4
    + #$C2#$E1' '#$C9#$DA#$CF#$CC#$E2#$BD' '#$C2#$E1' '#$D8#$DB#$81#$D7#$E1' '#$B8
    + #$DD#$C1#$C4#$E1' '#$D8#$E5#$EA'%'#$B3#$E5#$A7' IDE '#$BA#$DA#$A2' SATA '#$D8
    + #$DA#$CF#$BF' '#$BF#$DB#$D7#$B3' '#$C6#$D8#$DC#$A2,
    ' '#$D1#$81#$CB#$DC#$EA'g'#$BA#$E1' '#$D8#$E1#$BE#$DA#$A2' '#$C4#$DB#$81
    + #$C2#$DC#$A5#$A2' '#$D8#$DA#$CF#$BF#$D4#$E1#$A4#$CF' '#$A4#$C2#$E1' '#$C4
    + #$E1#$D7#$E9' '#$C4#$DC#$A5#$A2' '#$B8#$E5#$C1#$DA#$A2' '#$BE#$DC#$B3' '#$D8
    + #$C6' '#$C2#$DA#$A2' OK '#$B8#$DD#$C1#$E5#$EA' '#$B8#$E5#$C1' '#$CA#$C4
    + #$D1#$C1' '#$D1#$A7' '#$A8#$D7' '#$C4#$E1' '#$C6#$DA#$D1' '#$D4#$DA#$D1
    + #$DA' '#$A5#$A7#$B3#$C6' '#$B8#$DD#$C1#$E5#$EA#$0E#$B4#$E1#$C2#$CF#$DC' '#$D7
    + #$E2#$BD#$DB#$80#$B5#$DA#$A2#$05#$D7#$DB#$D7#$BD#$CC#$13#$A6#$D7' '#$D4
    + #$E1#$D1#$E1' '#$A6#$80#$D7#$BD#$DA#$D1' '#$BA#$80#$C2#$CF'l'#$A8#$D8' '#$CB
    + #$DA#$B5' '#$B8#$DD#$C1#$E5' '#$BA#$DB#$D7' '#$D4#$DB#$81#$B8' OS/2-0 '#$A6
    + #$80#$D7#$BD#$DA#$D1' '#$D8#$E5#$D4#$E1#$B5#$DA#$EA' HPFS '#$CB#$DA#$B5
    + ' '#$CA#$C1#$DA#$A8#$C1' '#$D1#$A7' '#$B4#$DA#$D1#$DC' '#$C3#$DA#$A2' '#$B8
    + #$DD#$C1#$E5', '#$A5#$B3#$DA#$CF' MB '#$D4#$DB#$81#$B8' '#$D1#$DB#$B4#$E5
    + ' '#$A4#$C2#$E1' '#$CA#$C1#$DA#$B0,
    ' '#$B8#$DD#$C1#$E5#$EA' '#$B3#$E5#$A7' IDE '#$BA#$DA#$A2' SATA '#$D8#$DA
    + #$CF#$BF' '#$BF#$DB#$D7#$B3' '#$C6#$D8#$DC#$A2#$EA#$05#$BF#$DB#$D7#$B3' '#$19
    + #$CB#$DA#$B5' / '#$B3#$DB#$D7#$CC' / '#$BF#$CF#$DA#$A7#$D4' / '#$A5#$B3
    + #$DA#$CF#$0A#$A5#$B3#$DA#$CF' (MB):'#$0B#$B8#$DD#$C1#$DB#$A5' '#$CB#$DA
    + #$B5': '#$05#$BF#$DB#$D7#$B3' '#$0B#$C9#$DA#$A7#$D1' '#$D7#$DB#$D7#$BD#$CC
    + ':'#$0C#$D4#$DA#$D1#$DC#$A4#$CC' '#$D1#$E1#$CA#$D1':6'#$B8#$E1#$C2#$DA#$D4
    + #$C6#$DC': '#$C9#$DA#$CF#$CC#$E2#$BD' '#$B3#$CF#$C6' '#$C6#$DA#$D1' '#$CB
    + #$DA#$B5' '#$C4#$DA' '#$D7#$DA#$CF#$DA' '#$BF#$DA#$BD#$DA' '#$CC#$DB#$BD
    + ' '#$BA#$DA#$A2#$C4#$DA' '#$D8#$E2#$EA'2'#$A6#$D7' '#$BF#$CF#$DA#$A7#$D4
    + ' '#$A8#$81#$C2#$E1' '#$A6#$80#$D7#$BD#$DA#$D1' '#$B3#$CF#$C6' '#$D1#$A7
    + ' OS/2-0 '#$C4#$E1' '#$D8#$DB#$81#$D7#$E1' '#$B8#$DD#$C1#$E5': '#$0D#$D1
    + #$E5#$82#$DC#$A2#$C4#$DC' '#$C3#$DA#$A2': '#$0B#$A8#$C8#$D1#$CA#$C5' '#$C3
    + #$DA,
    #$A2': )'#$C9#$DA#$A7#$D1#$DA#$A2' '#$D8#$DA#$CF#$BF' '#$BF#$DB#$D7#$B3
    + ' '#$A8#$81#$C2#$E1' '#$CB#$E1#$BA#$DC#$A5#$A2' '#$BA#$DA' '#$CF#$D8#$DC
    + #$A5#$A2' '#$D8#$C6#$EA#$16#$B3#$DB#$CF#$C8#$DA' '#$B3#$CF#$B3#$E1' '#$A8
    + #$BF#$DC#$B3' '#$B3#$CF#$E5'...'#$0C#$CC#$E6#$BA#$DE#$C4#$DA' '#$C9#$DA
    + #$A7#$D1':'#$14#$A6#$80#$D7#$BD#$DA#$D1#$E1#$D7#$E9#$C6' '#$A4#$D7#$C9#$D1
    + ' '#$CF#$D8#$DC#$EA#$1E'OS/2-0 '#$C4#$DC' '#$A6#$80#$D7#$BD#$DA#$D1#$E1
    + #$D7#$E9#$C6' '#$C8#$DE#$CF#$DC' '#$D8#$E5#$A7#$EA#$14' '#$C9#$DA#$A7#$D1
    + #$DA#$A2' '#$B3#$DA#$C8#$DC' '#$D8#$E5#$A7#$A5#$A2' (9'#$D8#$DD#$C1' '#$D8
    + #$DA#$CF#$BF' '#$BF#$DB#$D7#$B3' OS/2-0 '#$B8#$DA#$D1#$DE' '#$B3#$CF#$C4
    + #$DC' '#$D8#$E2': '#$CB#$DA#$B5' % '#$BF#$CF#$DA#$A7#$D4' C: '#$D8#$E5#$D4
    + #$E1#$B5#$DA#$EA'}'#$BF#$CF#$DA#$A7#$D4' '#$D4#$DB#$81#$B8#$E5#$A2' CD-ROM '#$B3
    + #$81#$C0#$E5' '#$A4#$C2#$E1' '#$CC#$DD#$82' '#$B8#$DA#$D1#$DE' '#$B3#$CF
    + #$E5,
    ' '#$B8#$DD#$C1#$E5#$EA' '#$CB#$DA#$D7#$E9#$DA' (%) '#$A4#$C2#$E1' '#$D8
    + #$E5#$CF' '#$D7#$E2#$BD#$DB#$80#$B5#$DA#$A2' '#$CA#$DA#$A4#$C4' '#$D4#$DB
    + #$81#$B8' '#$D7#$DB#$D7#$BD#$CC' '#$D7#$E2#$BD#$DB#$80#$B5#$DA#$A2' '#$D4
    + #$DB#$81#$B8' '#$CA#$C4#$D1#$DC#$A5#$A2' '#$BA#$DA' '#$D7#$B3#$C4#$DC#$A5
    + #$A2' '#$D8#$C6#$EA#$15#$CB#$DA#$B5' '#$D7#$DA#$CF#$C1#$DC' '#$CB#$CF#$DC
    + ' '#$D8#$E5#$A7' '#$D8#$E2#$EA'!'#$CB#$DA#$B5' '#$C6#$DE#$80' '#$B6#$81
    + #$BD#$E5' '#$B6#$81#$BD' 16 MB '#$B8#$DA#$D8#$DC#$C4#$E1' '#$D8#$C6#$EA
    + #$19#$BF#$DB#$D7#$B3' '#$A8#$81#$C2#$E1' '#$D1#$DB#$B4#$C1' '#$D4#$DB#$81
    + #$B8' '#$B5#$D1#$C2#$DC#$EA#$15#$C8#$D8#$DB#$D1#$DA#$A2' '#$B4#$DA#$D1#$DC
    + ' '#$C3#$DA#$A2' '#$B8#$DD#$C1#$E5#$EA#$10#$CB#$DA#$B5' '#$CC#$DB#$BD#$DA
    + #$A8#$C1#$DA' '#$D8#$E2': '#$1C#$A6#$D7' '#$C4#$DA' '#$D7#$DA#$CF#$DA' '#$BF
    + #$DA#$BD#$DA' '#$B5#$DD#$A5#$B8' '#$BA#$DA#$D4#$E1#$B5#$DA#$EA'WOS/2-0 '#$C4
    + #$E1' '#$CA#$DE#$BD' '#$B4#$E1#$C2#$CF' ',
    #$D1#$A7' '#$BF#$DB#$D7#$B3' '#$C4#$DC' '#$D7#$E9#$DD#$CF#$DE#$A5#$C2' (2 MB) '#$B4
    + #$DA#$D1#$DC' '#$D8#$E5#$C1#$DC' '#$B8#$DA#$D8#$DC#$C4#$DC' '#$D8#$E2': '#$CB
    + #$DA#$B5' '#$CC#$DB#$BD#$DA' '#$B3#$E1' '#$CC#$DD#$82' '#$CA#$C1#$DA#$B0
    + #$EA'+HPFS '#$CB#$DA#$B5' (07h) '#$B8#$DD#$C1#$E5' '#$BA#$DA#$A2' '#$B4
    + #$DA#$D1#$DC' '#$C3#$DA#$A2' '#$D4#$DB#$81#$B8' '#$CA#$C1#$DA#$B0#$EA#$12
    + #$C9#$DA#$CF#$CC#$E2#$BD' '#$A4#$D7#$C9#$D1' ('#$B5#$D1#$C2#$DC' 9'#$C8
    + #$D8#$DB#$D1#$DC' '#$D8#$DA#$CF#$BF' '#$BF#$DB#$D7#$B3' '#$A8#$81#$C2#$E1
    + ' '#$B4#$DA#$D1#$DC' '#$C3#$DA#$A2' '#$C6#$D8#$DC#$A2': '#$A8#$81#$C6#$C2
    + ' '#$A6#$80#$D7#$BD#$DA#$D1#$E1#$D7#$E9#$C6' '#$D4#$CF#$C2#$E5#$EA#$18' CD-ROM '#$A8
    + #$81#$C2#$E1' '#$C6#$D8#$DC#$A2' '#$D1#$81#$CB#$DB#$A5#$EA'('#$CA#$DE#$BD
    + ' '#$B4#$E1#$C2#$CF' ('#$BF#$DB#$D7#$B3' '#$C4#$DC' '#$D7#$E9#$DD#$CF#$DE
    + #$A5#$C2') '#$CA#$D8#$DD#$C2' '#$B9#$E5#$BD#$DA' '#$D8#$E2,
    #$EA#$15' '#$C8#$82#$E8#$D8#$DB#$A5' '#$C6#$D8#$DC#$A2' '#$BA#$DA' '#$D7
    + #$B3#$C4#$DA#$EA#$13#$B3#$DA#$C8#$DC' '#$C6#$D8#$DC#$A2' '#$D8#$E5' '#$D7
    + #$B3#$DB#$A5': &'#$BF#$DB#$D7#$B3' '#$CB#$CF#$DC' '#$D8#$E2' '#$BA#$DA#$A2
    + ' '#$D1#$DB#$B4#$C1' '#$C2#$E5#$A2' '#$D7#$DD#$CF#$81#$B4#$DB#$A4#$C2' '#$D8
    + #$E2': '#$1E'CONFIG.SYS '#$D1#$DB#$B4#$DB#$A5' '#$C6#$D8#$DC#$A2' '#$BA
    + #$DA' '#$D7#$B3#$DB#$A5#$EA#$10#$BF#$DB#$D7#$B3' '#$C4#$DA' '#$CA#$DE#$BD
    + ' '#$B4#$E1#$C2#$CF#$84#$CC#$DD#$81#$D1' '#$D4#$E1#$B4#$C1' '#$D1#$A7' '#$B8
    + #$E5#$C1' '#$C4#$DA' '#$A5#$A7#$B3#$C6' '#$BA#$DA#$A2' '#$D7#$DB#$CF#$D1
    + #$E1#$B4' '#$B8#$DD#$C1#$E5'; '#$C2#$DC#$CF#$DA#$A2' '#$D4#$DA#$D1#$E1' '#$B4
    + #$DA#$C6#$E1' '#$C2#$DC#$CF' '#$B3#$DD#$80#$BA#$DC#$A5#$A2' '#$C6#$DA#$D1
    + ' '#$CA#$C4#$D1#$C4#$E1' '#$D8#$C6#$EA' '#$CB#$DA#$D7#$E9#$DA' CONFIG.SYS '#$D4
    + #$DB#$81#$B8' SET LANGUAGE= '#$CA#$C1' ',
    #$BA#$DA#$A2#$C4#$DC' '#$D8#$E2#$EA'}OS/2-0 '#$CC#$DD#$81#$C0#$D1#$E1' HPFS '#$CB
    + #$DA#$B5' (07h) '#$D4#$DB#$81#$B8' '#$A6#$80#$D7#$BD#$DA#$D1' '#$D8#$DD
    + #$80#$C4#$DA' '#$D8#$E2#$EA' '#$BF#$DB#$D7#$B3' '#$C4#$E1' '#$C8#$D8#$DB
    + #$D1#$E1' 4 MB '#$CA#$DE#$BD' '#$B4#$E1#$C2#$CF' '#$D1#$A7' '#$B4#$DA#$D1
    + #$DC' '#$CF#$D8#$DB#$80#$C4#$E1' '#$D8#$C6' (OS2LDR, OS2KRNL, HPFS.IFS)'#$EA
    + #$AD#$CC#$DE#$D1' '#$B8#$E5#$C1' HPFS '#$D8#$E2', OS/2 '#$C4#$DA' '#$C9
    + #$DA#$A7#$D1' '#$D7#$DB#$D7#$BD#$CC#$EA' NTFS '#$C6#$DA#$D1' Windows '#$A4
    + #$C2#$E1' Linux '#$C6#$DA#$D1' '#$C9#$DA#$A7#$D1#$DA#$A2' '#$D7#$DA#$A2
    + #$BB#$DC#$A5#$A2' '#$B3#$CF#$C6#$DC#$A5#$A2' '#$D7#$E6#$B4#$DC#$A5#$A2' '#$D8
    + #$C6'; OS/2-0 '#$C4#$E5#$D4#$DA#$A2' '#$C2#$E5#$A2' ',
    #$B8#$DA#$D1#$DE' '#$D8#$DD#$80#$C4#$DA' '#$D8#$E2#$EA' '#$C9#$DA#$CF#$CC
    + #$E2#$BD' '#$C6#$DA' '#$B3#$CF#$E5': '#$C9#$DA#$A7#$D1#$DA#$A2' '#$CF#$81
    + #$B4' '#$B3#$E1' '#$CC#$DD#$82' '#$A6#$80#$D7#$BD#$DA#$D1#$EA'$'#$CC#$DA
    + #$A9#$D7' '#$BA#$DA#$A2' Tab '#$A4#$C2#$E1' Enter '#$B3#$DD#$80#$BA#$DC
    + #$A5#$A2' '#$D4#$CF#$C2#$E5#$EA'3'#$A6#$80#$D7#$BD#$DA#$D1#$E1#$D7#$E9#$C6
    + ' '#$C2#$E5#$A2' '#$CA#$DA#$D8#$CF' '#$BA#$DA' '#$B3#$E1' '#$B3#$80#$C8
    + #$DB#$A9#$BD#$CF' '#$CC#$DD#$82' '#$B8#$DA#$D1#$DE' '#$B3#$CF#$C6#$DA' '#$D8
    + #$E2'?0'#$CB#$DA#$B5' '#$C9#$DA#$CF#$CC#$E2#$BD' '#$B3#$CF#$C6#$DA' '#$D8
    + #$E2'? '#$A6#$D7' '#$C4#$DA' '#$D7#$DA#$CF#$DA' '#$BF#$DA#$BD#$DA' '#$B5
    + #$DD#$A5#$B8' '#$BA#$DA#$D4#$E1#$B5#$DA#$EA#$1E#$C9#$DA#$CF#$CC#$E2#$BD
    + ' '#$D8#$E5' '#$CF#$DB#$D8#$DA' '#$D8#$E2', '#$A8#$BF#$DC#$B3' '#$B3#$CF
    + #$E5'...'#$04'Kraj'#$0A'Klawiatura'#$05'J'#$A9'zyk'#$04'Mysz'#$1C'Ob',
    's'#$88'uga urz'#$A5'dze'#$E4' szeregowych'#$0C'Ekran g'#$88#$A2'wny'#$0F
    + 'Ekran dodatkowy Zaawansowane zarz'#$A5'dzanie energi'#$A5#$0E'Obs'#$88
    + 'uga PCMCIA'#$0E'Obs'#$88'uga CD-ROM'#$08'Drukarka Obs'#$88'uga urz'#$A5
    + 'dze'#$E4' multimedialnych'#$11'Obs'#$88'uga kart SCSI'#$19'Obs'#$88'uga nie zainstalowana'#$1A
    + 'Urz'#$A5'dzenie wskazuj'#$A5'ce PS/2'#$09'Bez myszy'#$05'kolor'#$04'Brak'#$15
    + 'O',
    'bs'#$88'uga zainstalowana'#$04'Inne'#$1A'Brak pod'#$88#$A5'czonych drukarek'#$17
    + 'Wykrywanie automatyczne'#$19'Instalacja systemu OS/2-0'#$06'Wstecz'#$05
    + 'Pomoc'#$0B'Rozszerzona'#$0D'Wolne miejsce'#$0A'rozruchowa'#$06'Anuluj'#$06
    + 'Witamy'#$14'Konfiguracja systemu'#$1E'Partycjonowanie dysku twardego'#$0C
    + 'Formatowanie'#$10'Wyb'#$A2'r sk'#$88'adnik'#$A2'w'#$13'Przen',
    'oszenie plik'#$A2'w'#$15'Instalacja zako'#$E4'czona'#$10'Instalacja '#$88
    + 'atwa'#$17'Instalacja zaawansowana'#$07'Zako'#$E4'cz'#$06'Utw'#$A2'rz'#$04
    + 'Usu'#$E4#$18'Instaluj na tej partycji'#$0D'Nast'#$A9'pny dysk'#39'HPFS - wydajny system plik'#$A2
    + 'w (zalecany).NTFS - wsp'#$A2'lny z Windows i Linuksem (NTFS.IFS):FAT32 - czytelny wsz'#$A9
    + 'dzie: DOS',
    ', Windows, Linux (FAT32.IFS);Nie formatuj: zachowaj istniej'#$A5'ce pliki (HPFS, NTFS, FAT32)'#$08
    + 'Formatuj(System podstawowy i Presentation Manager$Pulpit (Workplace Shell) i LaunchPad#Narz'#$A9
    + 'dzia (ATTRIB, XCOPY, EDLIN...))Programy testuj'#$A5'ce biblioteki (TEST*.EXE)'#$1F,
    'Dysk wirtualny w pami'#$A9'ci (4 MB)=Gry i rozrywka (Klondike, Szachy, Astromancie, Onirologie...)EMultimedia (D'#$AB
    + 'wi'#$A9'k cyfrowy, odtwarzacz MP3, Notator, karty d'#$AB'wi'#$A9'kowe)ASie'#$86
    + ' TCP/IP (PRO/1000, PCnet ; Outlink, dyski sieciowe SMB, PING)'#$08'Instaluj'#$10
    + 'Uruchom ponowni',
    'e'#$0F'Witamy w OS/2-0zTen program instaluje OS/2-0 na dysku twardym komputera. OS/2-0 b'#$A9
    + 'dzie nast'#$A9'pnie uruchamiany z dysku twardego, bez CD-ROM.'#$D5'Instalacja '#$88
    + 'atwa: OS/2-0 u'#$BE'ywa pierwszego dysku twardego (istniej'#$A5'cej partycji HPFS lub ca'#$88
    + 'ego wolnego miejsca) i',
    ' wybor'#$A2'w domy'#$98'lnych. Instalacja zaawansowana: dzielisz dysk i wybierasz formatowanie oraz sk'#$88
    + 'adniki.+Nie znaleziono dysku twardego IDE ani SATA.tJe'#$98'li poni'#$BE
    + 'sze ustawienia sprz'#$A9'tu i kraju s'#$A5' poprawne, wybierz OK. Aby zmieni'#$86
    + ' ustawienie, wybierz ikon'#$A9' obok',
    ' niego.'#$15'Ustawienia regionalne'#$06'System Obecnie zainstalowane urz'#$A5
    + 'dzenia'#$92'Wybierz partycj'#$A9', na kt'#$A2'rej zostanie zainstalowany OS/2-0. Aby utworzy'#$86
    + ' partycj'#$A9' HPFS, wybierz wolne miejsce, wpisz rozmiar w MB i wybierz Utw'#$A2
    + 'rz.!Brak dysku twardego IDE ani SATA.'#$05'Dys',
    'k  Partycja / typ / nap'#$A9'd / rozmiar'#$0D'Rozmiar (MB):'#$12'Wybrana partycja: '#$05
    + 'dysk '#$0E'System plik'#$A2'w:'#$12'Etykieta woluminu:4Uwaga: formatowanie usuwa wszystkie dane z partycji.7Wybierz sk'#$88
    + 'adniki OS/2-0 do zainstalowania na nap'#$A9'dzie '#$12'Wymagane miejsce: '#$12
    + 'Dost'#$A9'pne miejsce:',
    ' #Przenoszenie plik'#$A2'w na dysk twardy.'#$10'Prosz'#$A9' czeka'#$86
    + '...'#$0D'Bie'#$BE#$A5'cy plik:'#$1C'Instalacja nie powiod'#$88'a si'#$A9
    + '.-Instalacja systemu OS/2-0 zosta'#$88'a zako'#$E4'czona.'#$16' plik'#$A2
    + 'w skopiowanych (ADysk twardy uruchamia teraz OS/2-0: partycja % b'#$A9
    + 'dzie nap'#$A9'dem C:.|Wyjmij CD-ROM z nap'#$A9'd',
    'u i wybierz Uruchom ponownie. J'#$A9'zyk (%) i inne ustawienia mo'#$BE
    + 'na p'#$A2#$AB'niej zmieni'#$86' w Ustawieniach systemu.'#$1C'Tablica partycji jest pe'#$88
    + 'na."Partycja wymaga co najmniej 16 MB.'#$14'B'#$88#$A5'd zapisu na dysk.'#$1F
    + 'Najpierw wybierz wolne miejsce.'#$10'Usun'#$A5#$86' partycj'#$A9' $Wszystkie jej da',
    'ne zostan'#$A5' utracone.bPocz'#$A5'tek dysku musi by'#$86' wolny (2 MB) na obszar rozruchowy OS/2-0: usu'#$E4
    + ' i utw'#$A2'rz ponownie partycje.;Wybierz partycj'#$A9' HPFS (07h) lub utw'#$A2
    + 'rz j'#$A5' w wolnym miejscu.$Formatowanie nie powiod'#$88'o si'#$A9' (b'#$88
    + #$A5'd OBrak wolnego miejsca na pierwszym dys',
    'ku twardym: u'#$BE'yj instalacji zaawansowanej.'#$1A' nie znaleziono na CD-ROM.0Obszar rozruchowy (pocz'#$A5
    + 'tek dysku) jest za ma'#$88'y.'#$14' nie mo'#$BE'na odczyta'#$86'.'#$14
    + 'Nie mo'#$BE'na skopiowa'#$86' ,Dysk pe'#$88'ny lub zabezpieczony przed zapisem: #Nie mo'#$BE
    + 'na zapisa'#$86' pliku CONFIG.SYS.'#$17'Obszar rozru',
    'chowy dysku'#$97'Wybierz ikon'#$A9' lub tytu'#$88' ustawienia, aby zobaczy'#$86
    + ' warto'#$98'ci; pola ze strza'#$88'kami zmienia si'#$A9' strza'#$88'kami. J'#$A9
    + 'zyk staje si'#$A9' SET LANGUAGE= w pliku CONFIG.SYS.'#$8E'OS/2-0 instaluje si'#$A9
    + ' na podstawowej partycji HPFS (07h). Pierwsze 4 MB dysku pozostaj'#$A5
    + ' wol',
    'ne na obszar rozruchowy (OS2LDR, OS2KRNL, HPFS.IFS).'#$AD'HPFS, system plik'#$A2
    + 'w OS/2, jest domy'#$98'lny. NTFS u'#$88'atwia wymian'#$A9' plik'#$A2'w z Windows i Linuksem; OS/2-0 uruchamia si'#$A9
    + ' z obu. Nie formatuj: ponowna instalacja z zachowaniem plik'#$A2'w.$U'#$BE
    + 'yj myszy lub klawiszy Tab',
    ' i Enter.3Zako'#$E4'czy'#$86' instalacj'#$A9' i uruchomi'#$86' ponownie komputer?:Sformatowa'#$86
    + ' partycj'#$A9'? Wszystkie jej dane zostan'#$A5' utracone.'#$1E'Formatowanie, prosz'#$A9
    + ' czeka'#$86'...'#$07'Krajina'#$0A'Kl'#$A0'vesnica'#$05'Jazyk'#$03'My'#$E7
    + #$1B'Podpora s'#$82'riov'#$EC'ch zariaden'#$A1#$10'Hlavn'#$A0' obrazovka'#$13
    + 'Ved'#$96'aj'#$E7'ia obrazovka'#$1A'Pokro'#$9F'il',
    #$A0' spr'#$A0'va nap'#$A0'jania'#$0E'Podpora PCMCIA'#$0E'Podpora CD-ROM'#$09
    + 'Tla'#$9F'iare'#$E5'!Podpora multimedi'#$A0'lnych zariaden'#$A1#$16'Podpora adapt'#$82
    + 'rov SCSI'#$1C'Podpora nie je nain'#$E7'talovan'#$A0#$1B'Polohovacie zariadenie PS/2'#$08
    + 'Bez my'#$E7'i'#$05'farba'#$06#$A6'iadna'#$15'Podpora nain'#$E7'talovan'#$A0
    + #$03'In'#$82#$1A#$A6'iadna pripojen'#$A0' tla'#$9F'iare'#$E5#$14'Automa',
    'tick'#$82' zistenie'#$19'In'#$E7'tal'#$A0'cia syst'#$82'mu OS/2-0'#$04
    + 'Sp'#$84#$9C#$08'Pomocn'#$A1'k'#$09'Roz'#$E7#$A1'ren'#$EC#$0C'Vo'#$96'n'#$82
    + ' miesto'#$09'zav'#$A0'dzac'#$A1#$06'Zru'#$E7'i'#$9C#$07'Vitajte'#$14'Konfigur'#$A0
    + 'cia syst'#$82'mu'#$18'Rozdelenie pevn'#$82'ho disku'#$0C'Form'#$A0'tovanie'#$0D
    + 'V'#$EC'ber s'#$A3#$9F'ast'#$A1#$0E'Prenos s'#$A3'borov'#$14'In'#$E7'tal'#$A0
    + 'cia dokon'#$9F'en'#$A0#$15'Jednoduch'#$A0' in'#$E7'tal'#$A0'cia'#$14'Pokro'#$9F
    + 'il'#$A0' in'#$E7'tal'#$A0'cia',
    #$06'Koniec'#$08'Vytvori'#$9C#$09'Odstr'#$A0'ni'#$9C#$1B'In'#$E7'talova'#$9C
    + ' do tohto oddielu'#$0A#$D2'al'#$E7#$A1' disk1HPFS - vysoko v'#$EC'konn'#$EC
    + ' syst'#$82'm s'#$A3'borov (odpor'#$A3#$9F'an'#$82').NTFS - zdie'#$96'an'#$EC
    + ' s Windows a Linuxom (NTFS.IFS)8FAT32 - '#$9F'itate'#$96'n'#$EC' v'#$E7
    + 'ade: DOS, Windows, Linux (FAT32.IFS)<Neform'#$A0'tova'#$9C': zachova'#$9C
    + ' existuj'#$A3'ce ',
    's'#$A3'bory (HPFS, NTFS, FAT32)'#$0A'Form'#$A0'tova'#$9C'&Z'#$A0'kladn'#$EC
    + ' syst'#$82'm a Presentation Manager-Pracovn'#$A0' plocha (Workplace Shell) a LaunchPad"N'#$A0
    + 'stroje (ATTRIB, XCOPY, EDLIN...)'#39'Testovacie programy kni'#$A7'n'#$A1
    + 'c (TEST*.EXE)'#$1E'Virtu'#$A0'lny disk v pam'#$84'ti (4 MB)9Hry a z'#$A0
    + 'bava (Klondike, '#$E6,
    'ach, Astromancie, Onirologie...)BMultim'#$82'di'#$A0' (Digit'#$A0'lny zvuk, prehr'#$A0
    + 'va'#$9F' MP3, Notator, zvukov'#$82' karty)CSie'#$9C' TCP/IP (PRO/1000, PCnet ; Outlink, sie'#$9C
    + 'ov'#$82' jednotky SMB, PING)'#$0A'In'#$E7'talova'#$9C#$0B'Re'#$E7'tartova'#$9C
    + #$10'Vitajte v OS/2-0rTento program nain'#$E7'taluje OS/2-0 na pevn'#$EC
    + ' disk',
    ' po'#$9F#$A1'ta'#$9F'a. OS/2-0 sa potom bude sp'#$A3#$E7#$9C'a'#$9C' z pevn'#$82
    + 'ho disku, bez CD-ROM.'#$C8'Jednoduch'#$A0' in'#$E7'tal'#$A0'cia: OS/2-0 pou'#$A7
    + 'ije prv'#$EC' pevn'#$EC' disk (existuj'#$A3'ci oddiel HPFS alebo v'#$E7
    + 'etko vo'#$96'n'#$82' miesto) a predvolen'#$82' vo'#$96'by. Pokro'#$9F'il'#$A0
    + ' in'#$E7'tal'#$A0'cia: disk rozdel'#$A1'te sami a zvol'#$A1'te form'#$A0
    + 'tov',
    'anie a s'#$A3#$9F'asti.+Nena'#$E7'iel sa '#$A7'iadny pevn'#$EC' disk IDE ani SATA.nAk s'#$A3
    + ' nasleduj'#$A3'ce vo'#$96'by hardv'#$82'ru a krajiny spr'#$A0'vne, zvo'#$96
    + 'te OK. Ak chcete vo'#$96'bu zmeni'#$9C', zvo'#$96'te ikonu ved'#$96'a nej.'#$12
    + 'Miestne nastavenia'#$06'Syst'#$82'm!Aktu'#$A0'lne nain'#$E7'talovan'#$82
    + ' zariadenia'#$8F'Vyberte oddiel, do ktor',
    #$82'ho sa OS/2-0 nain'#$E7'taluje. Ak chcete vytvori'#$9C' oddiel HPFS, vyberte vo'#$96
    + 'n'#$82' miesto, zadajte ve'#$96'kos'#$9C' v MB a zvo'#$96'te Vytvori'#$9C
    + '.'#$1F#$A6'iadny pevn'#$EC' disk IDE ani SATA.'#$05'Disk !Oddiel / typ / jednotka / ve'#$96
    + 'kos'#$9C#$0D'Ve'#$96'kos'#$9C' (MB):'#$10'Vybran'#$EC' oddiel: '#$05'disk '#$0F
    + 'Syst'#$82'm s'#$A3'borov:'#$0F'Menovka ',
    'zv'#$84'zku:8Upozornenie: form'#$A0'tovanie vyma'#$A7'e v'#$E7'etky '#$A3
    + 'daje v oddiele.1Vyberte s'#$A3#$9F'asti OS/2-0 na in'#$E7'tal'#$A0'ciu na jednotku '#$11
    + 'Potrebn'#$82' miesto: '#$11'Dostupn'#$82' miesto: '#$1D'Prenos s'#$A3'borov na pevn'#$EC
    + ' disk.'#$12#$AC'akajte, pros'#$A1'm...'#$0F'Aktu'#$A0'lny s'#$A3'bor:'#$13
    + 'In'#$E7'tal'#$A0'cia zlyhala.'#39'In'#$E7'tal'#$A0'cia syst'#$82'mu',
    ' OS/2-0 je dokon'#$9F'en'#$A0'.'#$18' s'#$A3'borov skop'#$A1'rovan'#$EC
    + 'ch (;Pevn'#$EC' disk teraz sp'#$A3#$E7#$9C'a OS/2-0: oddiel % bude jednotkou C:.zVyberte CD-ROM z mechaniky a zvo'#$96
    + 'te Re'#$E7'tartova'#$9C'. Jazyk (%) a '#$D4'al'#$E7'ie nastavenia mo'#$A7
    + 'no nesk'#$93'r zmeni'#$9C' v Nastaveniach syst'#$82'mu.'#$19'Tabu'#$96
    + 'ka oddielov je pln'#$A0,
    '.'#$1D'Oddiel potrebuje aspo'#$E5' 16 MB.'#$15'Chyba z'#$A0'pisu na disk.'#$1C
    + 'Najprv vyberte vo'#$96'n'#$82' miesto.'#$11'Odstr'#$A0'ni'#$9C' oddiel '#$1D
    + 'V'#$E7'etky jeho '#$A3'daje sa stratia.fZa'#$9F'iatok disku mus'#$A1' by'#$9C
    + ' vo'#$96'n'#$EC' (2 MB) pre zav'#$A0'dzaciu oblas'#$9C' OS/2-0: odstr'#$A0
    + #$E5'te a znova vytvorte oddiely.=Vyberte oddiel HPFS ',
    '(07h) alebo ho vytvorte vo vo'#$96'nom mieste.'#$1C'Form'#$A0'tovanie zlyhalo (chyba HNa prvom pevnom disku nie je vo'#$96
    + 'n'#$82' miesto: pou'#$A7'ite pokro'#$9F'il'#$A3' in'#$E7'tal'#$A0'ciu.'#$17
    + ' sa nena'#$E7'iel na CD-ROM.2Zav'#$A0'dzacia oblas'#$9C' (za'#$9F'iatok disku) je pr'#$A1
    + 'li'#$E7' mal'#$A0'.'#$12' nemo'#$A7'no pre'#$9F#$A1'ta'#$9C'.'#$13'Nemo'#$A7
    + 'no skop'#$A1'rov',
    'a'#$9C' *Disk je pln'#$EC' alebo chr'#$A0'nen'#$EC' proti z'#$A0'pisu: '#$1B
    + 'Nemo'#$A7'no zap'#$A1'sa'#$9C' CONFIG.SYS.'#$17'Zav'#$A0'dzacia oblas'#$9C
    + ' disku'#$94'Zvo'#$96'te ikonu alebo n'#$A0'zov vo'#$96'by, aby ste videli hodnoty; polia so '#$E7
    + #$A1'pkami sa menia '#$E7#$A1'pkami. Jazyk sa stane riadkom SET LANGUAGE= v s'#$A3
    + 'bore CONFIG.SYS.'#$88'OS/2-0',
    ' sa in'#$E7'taluje do prim'#$A0'rneho oddielu HPFS (07h). Prv'#$82' 4 MB disku zost'#$A0
    + 'vaj'#$A3' vo'#$96'n'#$82' pre zav'#$A0'dzaciu oblas'#$9C' (OS2LDR, OS2KRNL, HPFS.IFS).'#$AD
    + 'HPFS, syst'#$82'm s'#$A3'borov OS/2, je predvolen'#$EC'. NTFS u'#$96'ah'#$9F
    + 'uje zdie'#$96'anie s'#$A3'borov s Windows a Linuxom; OS/2-0 sa sp'#$A3
    + #$E7#$9C'a z oboch. Ne',
    'form'#$A0'tova'#$9C': prein'#$E7'talovanie so zachovan'#$A1'm s'#$A3'borov.&Pou'#$A7
    + 'ite my'#$E7' alebo kl'#$A0'vesy Tab a Enter.)Ukon'#$9F'i'#$9C' in'#$E7
    + 'tal'#$A0'ciu a re'#$E7'tartova'#$9C' po'#$9F#$A1'ta'#$9F'?2Naform'#$A0
    + 'tova'#$9C' oddiel? V'#$E7'etky jeho '#$A3'daje sa stratia. Form'#$A0'tovanie, '#$9F
    + 'akajte, pros'#$A1'm...'#$06'Dr'#$A7'ava'#$0A'Tipkovnica'#$05'Jezik'#$05
    + 'Mi'#$E7'ka'#$1B'Podpora ',
    'za serijske naprave'#$0D'Glavni zaslon'#$0E'Dodatni zaslon$Napredno upravljanje porabe energije'#$11
    + 'Podpora za PCMCIA'#$11'Podpora za CD-ROM'#$09'Tiskalnik$Podpora za ve'#$9F
    + 'predstavnostne naprave'#$18'Podpora za vmesnike SCSI'#$14'Podpora ni name'#$E7
    + #$9F'ena'#$14'Kazalna naprava PS/2'#$0A'Brez mi'#$E7'ke'#$06'barvni'#$04,
    'Brez'#$11'Podpora name'#$E7#$9F'ena'#$05'Drugo'#$1B'Ni priklju'#$9F'enih tiskalnikov'#$14
    + 'Samodejno zaznavanje'#$19'Namestitev sistema OS/2-0'#$05'Nazaj'#$05'Pomo'#$9F
    + #$0A'Raz'#$E7'irjena'#$0E'Prosti prostor'#$08'zagonska'#$08'Prekli'#$9F
    + 'i'#$0A'Dobrodo'#$E7'li'#$15'Konfiguracija sistema'#$17'Razdelitev trdega diska'#$0C
    + 'Formatiranje'#$10'Izbira komponent'#$0E'Prenos ',
    'datotek'#$12'Namestitev kon'#$9F'ana'#$14'Preprosta namestitev'#$13'Napredna namestitev'#$05
    + 'Izhod'#$07'Ustvari'#$07'Izbri'#$E7'i'#$17'Namesti na to particijo'#$0E
    + 'Naslednji disk.HPFS - zmogljiv datote'#$9F'ni sistem (priporo'#$9F'eno)2NTFS - v souporabi z Windows in Linuxom (NTFS.IFS)7FAT32 - berljiv povsod: DOS',
    ', Windows, Linux (FAT32.IFS)<Ne formatiraj: ohrani obstoje'#$9F'e datoteke (HPFS, NTFS, FAT32)'#$0A
    + 'Formatiraj&Osnovni sistem in Presentation Manager&Namizje (Workplace Shell) in LaunchPad$Pripomo'#$9F
    + 'ki (ATTRIB, XCOPY, EDLIN...)(Preizkusni programi knji'#$A7'nic (TEST*.EX',
    'E)"Navidezni disk v pomnilniku (4 MB)>Igre in razvedrilo (Klondike, '#$E6
    + 'ah, Astromancie, Onirologie...)KVe'#$9F'predstavnost (Digitalni zvok, predvajalnik MP3, Notator, zvo'#$9F
    + 'ne kartice)DOmre'#$A7'je TCP/IP (PRO/1000, PCnet ; Outlink, omre'#$A7'ni pogoni SMB, PING)'#$07
    + 'Namesti'#$0C,
    'Znova za'#$A7'eni'#$13'Dobrodo'#$E7'li v OS/2-0mTa program namesti OS/2-0 na trdi disk ra'#$9F
    + 'unalnika. OS/2-0 se bo nato zaganjal s trdega diska, brez CD-ROM-a.'#$CB
    + 'Preprosta namestitev: OS/2-0 uporabi prvi trdi disk (obstoje'#$9F'o particijo HPFS ali ves prosti prostor) in privze',
    'te izbire. Napredna namestitev: disk razdelite sami ter izberete formatiranje in komponente.,Ni bilo najdenega trdega diska IDE ali SATA.v'#$AC
    + 'e so naslednje izbire strojne opreme in dr'#$A7'ave pravilne, izberite V redu. Za spremembo izbire izberite ikono ob nje',
    'j.'#$13'Podro'#$9F'ne nastavitve'#$06'Sistem'#$1A'Trenutno name'#$E7#$9F
    + 'ene naprave'#$96'Izberite particijo, na katero se bo namestil OS/2-0. Za ustvarjanje particije HPFS izberite prosti prostor, vnesite velikost v MB in izberite Ustvari.'#$1D
    + 'Ni trdega diska IDE ali SATA.'#$05'Disk $Particija ',
    '/ vrsta / pogon / velikost'#$0E'Velikost (MB):'#$13'Izbrana particija: '#$05
    + 'disk '#$11'Datote'#$9F'ni sistem:'#$0F'Oznaka nosilca:9Opozorilo: formatiranje izbri'#$E7
    + 'e vse podatke na particiji.2Izberite komponente OS/2-0 za namestitev na pogon '#$12
    + 'Potreben prostor: '#$16'Razpolo'#$A7'ljiv prostor: '#$1C'P',
    'renos datotek na trdi disk.'#$0C'Po'#$9F'akajte...'#$12'Trenutna datoteka:'#$15
    + 'Namestitev ni uspela.%Namestitev sistema OS/2-0 je kon'#$9F'ana.'#$14' datotek kopiranih (7Trdi disk zdaj zaganja OS/2-0: particija % bo pogon C:.'#$83
    + 'Odstranite CD-ROM iz pogona in izberite Znova za'#$A7'eni. Jez',
    'ik (%) in druge nastavitve lahko pozneje spremenite v Nastavitvah sistema.'#$19
    + 'Tabela particij je polna.'#$1F'Particija potrebuje vsaj 16 MB.'#$1B'Napaka pri pisanju na disk. Najprej izberite prosti prostor.'#$14
    + 'Izbrisati particijo "Vsi njeni podatki bodo izgubljeni.hZa'#$9F'e',
    'tek diska mora biti prost (2 MB) za zagonsko obmo'#$9F'je OS/2-0: izbri'#$E7
    + 'ite in znova ustvarite particije.BIzberite particijo HPFS (07h) ali jo ustvarite v prostem prostoru.'#$1F
    + 'Formatiranje ni uspelo (napaka INa prvem trdem disku ni prostega prostora: uporabite n',
    'apredno namestitev.'#$1D' ni bilo najdeno na CD-ROM-u..Zagonsko obmo'#$9F
    + 'je (za'#$9F'etek diska) je premajhno.'#$14' ni mogo'#$9F'e prebrati.'#$13
    + 'Ni mogo'#$9F'e kopirati )Disk je poln ali za'#$E7#$9F'iten pred pisanjem: '#39
    + 'Datoteke CONFIG.SYS ni mogo'#$9F'e zapisati.'#$16'Zagonsko obmo'#$9F'je diska'#$94
    + 'Izberite ik',
    'ono ali naslov izbire, da vidite vrednosti; polja s pu'#$E7#$9F'icami spreminjate s pu'#$E7
    + #$9F'icami. Jezik postane SET LANGUAGE= v datoteki CONFIG.SYS.'#$84'OS/2-0 se namesti na primarno particijo HPFS (07h). Prvi 4 MB diska ostanejo prosti za zagonsko obmo'#$9F
    + 'je (OS2LDR, OS2',
    'KRNL, HPFS.IFS).'#$AE'HPFS, datote'#$9F'ni sistem OS/2, je privzet. NTFS olaj'#$E7
    + 'a izmenjavo datotek z Windows in Linuxom; OS/2-0 se za'#$A7'ene z obeh. Ne formatiraj: ponovna namestitev z ohranitvijo datotek.'#39
    + 'Uporabite mi'#$E7'ko ali tipki Tab in Enter./Kon'#$9F'ati namestitev in ',
    'znova zagnati ra'#$9F'unalnik?9Formatirati particijo? Vsi njeni podatki bodo izgubljeni.'#$1A
    + 'Formatiranje, po'#$9F'akajte...'#$04#$C6#$DA#$BD#$DD#$0A#$D4#$DB#$B8#$E2
    + #$C8#$E8#$C8#$D1#$B3#$E2#$04#$CC#$E4#$D3#$DB#$06#$B8#$DD#$BD#$E8#$BD#$DB
    + #$10#$C2#$E4#$BD#$CF#$E8' '#$B8#$DA#$C2#$C7' '#$A5#$C2#$CF#$D4#$DD#$0E#$CC
    + #$DD#$C2#$C7#$E8#$CC#$E2#$C2#$E8' '#$C2#$DB#$CF#$E2#$0D#$A6#$CF#$C1#$E8
    + #$BD#$DA#$CC#$E8' '#$C2#$DB#$CF#$E2#$16#$CC#$E1#$CC#$E8#$C8#$BD#$E8#$BD
    + ' '#$CC#$DB#$C7#$E8' '#$CC#$E1#$D1#$DA#$C1#$E8#$CC#$E2#$0C'PCMCIA '#$A5
    + #$C2#$CF#$D4#$DD#$0C'CD-ROM '#$A5#$C2#$CF#$D4#$DD#$0B#$A4#$B8#$E8#$B8#$DD
    + #$C8#$E8#$C8#$E4#$D0#$DB#$12#$C8#$D1#$E8#$D1#$DE#$BD#$B3' ',
    #$B8#$DA#$C2#$C7' '#$A5#$C2#$CF#$D4#$DD#$12'SCSI '#$A6#$C1#$E2#$C8#$E8#$C8
    + #$DB' '#$A5#$C2#$CF#$D4#$DD#$15#$A5#$C2#$CF#$D4#$DD' '#$C6#$DB#$D0#$DD#$D4
    + #$C8#$E8#$C8#$BD#$D4#$DB#$D1#$E8#$D1#$E2#$14'PS/2 '#$B8#$DD#$BD#$E8#$BD
    + #$DD#$CC#$E8' '#$B8#$DA#$C2#$C7#$CC#$E8#$0C#$B8#$DD#$BD#$E8#$BD#$DB' '#$A6
    + #$D1#$E8#$D1#$E2#$06#$D4#$C1#$E8#$C1#$CC#$E8#$0D#$AB#$C2#$DD#$D4#$DD#$CC
    + #$E8' '#$A6#$D1#$E8#$D1#$E2#$13#$A5#$C2#$CF#$D4#$DD' '#$C6#$DB#$D0#$DD#$D4
    + #$C8#$E8#$C8#$BD#$E8#$BD#$C2#$DD#$06#$CC#$D0#$E8#$D0#$D4#$E2#$1C#$A4#$B8
    + #$E8#$B8#$DD#$C8#$E8#$C8#$E4#$D0#$DB' '#$A6#$C1#$E2#$B3#$E8#$B3#$C8#$E8
    + #$C8#$BD#$D4#$DB#$D1#$E8#$D1#$E2#$13#$C2#$DA#$C7#$DB#$CD#$B7#$E8#$B3#$DD
    + ' '#$B3#$C1#$E8#$BD#$D0#$DB#$C2#$D1#$E8#$0E'OS/2-0 '#$C6#$DB#$D0#$DD#$D4
    + #$D1#$E8#$08#$C8#$DB#$C7#$E8#$B8#$E0#$D1#$E8#$04#$A8#$C2#$D4#$DB#$0F#$C6
    + #$DC#$BD#$E8#$BD#$DB#$B3#$E8#$B3#$C8#$E8#$C8#$BD#$E8#$BD#$09#$B3#$DA#$D1
    + #$DB' '#$A6#$BD#$CC#$E8#$0F#$C2#$DD#$D4#$B3#$E8#$B3#$B3#$E8#$B3#$DE#$BD
    + #$DB#$CD#$C2#$DD#$05,
    #$CF#$C2#$E8#$C2#$DD#$08#$D4#$CF#$D4#$E1#$D0#$E8#$C8#$DD#$0B#$B3#$C1#$DB
    + #$C7#$DB' '#$A4#$CC#$E2#$D4#$DD#$13#$D4#$C7#$E8#$D4#$BD#$E8#$BD#$DD#$C8
    + #$E8' '#$C8#$DB#$CF#$DB#$C8#$E8#$C8#$DD#$0A#$D4#$BD#$DB#$D4#$CC#$E2#$C8
    + #$E8#$C8#$DD#$0E#$B3#$DE#$D0#$DD#$B3#$D2#$E8' '#$C2#$E1#$CF#$E8#$D4#$DD
    + #$0E#$B3#$E5#$C8#$E8#$C8#$DD' '#$CC#$DA#$D0#$E8#$D0#$CC#$E8#$11#$C6#$DB
    + #$D0#$DD#$D4#$D1#$E8' '#$CC#$DD#$BD#$DB#$C6#$E8#$C2#$C2#$DD#$0C#$AB#$D2
    + #$DB#$CD' '#$C6#$DB#$D0#$DD#$D4#$D1#$E8#$10#$CC#$E1#$CC#$E8#$C8#$BD#$E8
    + #$BD' '#$C6#$DB#$D0#$DD#$D4#$D1#$E8#$08#$D4#$E0#$D2#$DB#$CD#$E1#$D0#$DD
    + #$09#$A8#$CF#$DD#$D4#$DA#$B3#$E8#$B3#$DD#$06#$C6#$DC#$B3#$E8#$B3#$DD#$17
    + #$A6#$C6#$E8#$C2#$C8#$E8' '#$C8#$B3#$DB#$CF#$E8#$D4#$DB#$D1#$E8' '#$C6#$DB
    + #$D0#$DD#$D4#$DD#$0C#$A4#$BD#$DD#$C2#$E8#$C2' '#$D4#$BD#$E8#$BD#$DD'+HPFS - '#$A8
    + #$CD#$CF#$E8' '#$C2#$DB#$D0#$C7#$E8' '#$B3#$E5#$C8#$E8#$C8#$DD' '#$CC#$DD
    + #$D0#$E2#$CC#$E2' ('#$C8#$CF#$DB#$C6#$E8#$C2#$DD#$CF#$E2')-NTFS - Wind',
    'ows, Linux '#$A8#$BD#$C7#$E8' '#$C8#$B3#$DB#$CF#$E8#$D4#$DD' (NTFS.IFS);FAT32 - '#$AB
    + #$B7#$E8#$B3#$DD#$CC#$E8' '#$C8#$BD#$DB#$B3#$E8#$B3#$D1#$DA#$CC#$E8': DOS, Windows, Linux (FAT32.IFS)3'#$D4
    + #$BD#$DB#$D4#$CC#$E2#$B3#$E8#$B3#$DA#$C2#$E1': '#$A8#$D2#$E8#$D2' '#$B3
    + #$E5#$C8#$E8#$C8#$DD#$B3#$D2#$E2' '#$D4#$E2' (HPFS, NTFS, FAT32)'#$06#$D4
    + #$BD#$DB#$D4#$CC#$E2'%'#$A4#$BD#$DB#$C8#$E8#$C8#$BD#$E2' '#$CC#$DD#$D0#$E2
    + #$CC#$E2', Presentation Manager'#39#$CC#$E1#$B8#$E2#$C2#$E8#$C2#$D2#$CC
    + #$E8' (Workplace Shell), LaunchPad/'#$C8#$CD#$C7#$E8#$C8#$DA#$BD#$E8#$BD
    + #$DD#$B3#$E8' '#$B3#$CF#$DD#$D4#$DB#$B3#$D2#$E8' ',
    '(ATTRIB, XCOPY, EDLIN...)'#$1F#$C6#$DE#$D1#$B3' '#$B8#$E5#$C2#$C7#$E2' '#$C6
    + #$DB#$CF#$D1#$E8#$B3#$D2#$E8' (TEST*.EXE)#'#$C6#$DB#$C7#$E2#$D4#$B3#$C2
    + #$E8#$C2#$DB#$D1#$E8' '#$CC#$E0#$CD#$E8#$C6#$DB#$B3#$CF#$E8' '#$D4#$BD#$E8
    + #$BD#$DD' (4 MB)?'#$D4#$DB#$D2#$E2#$CD#$DA#$BD#$E8#$BD#$DD#$B3#$D2#$E8' (Klondike, '#$B8
    + #$C2#$DD#$CF#$B7#$E8#$B3#$CC#$E8', Astromancie, Onirologie...)9'#$C8#$D1
    + #$E8#$D1#$DE#$BD#$B3#$CC#$E8' ('#$AB#$C1#$E8#$C1#$DB#$CC' '#$AF#$D1#$DB
    + ', MP3 '#$A6#$CD#$B3#$E8#$B3#$DB', Notator, '#$AF#$D1#$DB' '#$A4#$BD#$E8
    + #$BD#$E2#$B3#$D2#$E8')ATCP/IP '#$D4#$D1#$E2#$CD#$CC#$E2#$C8#$E8#$C8#$DD
    + ' (PRO/1000, PCnet ; O',
    'utlink, SMB '#$A6#$CD#$B3#$E8#$B3#$B3#$CC#$E8', PING)'#$06#$C6#$DB#$D0
    + #$DD#$D4#$DD#$10#$CC#$DC#$C1#$E8#$BD#$DD#$CC#$E8' '#$C2#$E4#$BD#$B7#$E8
    + #$B3#$DD#$18'OS/2-0 '#$B3#$E8#$B3#$DD' '#$D4#$CF#$D4#$E1#$D0#$E8#$B3#$DB
    + #$D0#$E5#$CC#$E8'm'#$A6#$C6#$E8#$C2' '#$C6#$DB#$CF#$D1#$E8' OS/2-0 '#$AD
    + #$B3#$E8' '#$B3#$C1#$DB#$C7#$DB#$CD#$DB#$C7#$E8' '#$D4#$C7#$E8#$D4#$BD#$E8
    + #$BD#$DB#$D1#$E8' '#$C6#$DB#$D0#$DD#$D4#$DD#$B3#$DB#$D0#$C2#$DD'. '#$C8
    + #$DB#$D0#$B3#$DD' OS/2-0 CD-ROM '#$A6#$C7#$E8#$D0#$DB' '#$D4#$C7#$E8#$D4
    + #$BD#$E8#$BD#$DB#$D1#$DB#$CF#$DD#$C6#$E8#$C2#$DD' '#$C2#$E4#$BD#$B7#$E8
    + #$B3#$DD#$CC#$E8'.'#$B9#$AB#$D2#$DB#$CD' '#$C6#$DB#$D0#$DD#$D4#$D1#$E8': OS/2-0 '#$CC
    + #$DD#$C2#$D1#$E8' '#$D4#$C7#$E8#$D4#$BD#$E8#$BD#$E2' ('#$A8#$D2#$E8#$D2
    + ' HPFS '#$C8#$B3#$DB#$CF#$E8#$D4#$DD' '#$A4#$D1#$E8#$D1#$C2#$DD' '#$B3#$DA
    + #$D1#$DB' ',
    #$A6#$BD#$CC#$E8') '#$A6#$CD#$D1#$E8#$C8#$DD#$C2#$E8' '#$C2#$E1#$CF#$E8
    + #$D4#$DD#$B3#$D2#$DD#$BD#$C7#$E8' '#$C8#$CD#$C7#$E8#$C8#$BD#$DD#$C2#$E8
    + #$C2#$DD#$CC#$E8'. '#$CC#$E1#$CC#$E8#$C8#$BD#$E8#$BD' '#$C6#$DB#$D0#$DD
    + #$D4#$D1#$E8': '#$C6#$DC#$B7#$E8#$B3#$D2#$E1' '#$C8#$DB#$CF#$DB#$C2#$E8
    + #$C2#$DD', '#$D4#$BD#$DB#$D4#$CC#$E2#$C8#$E8#$C8#$E2#$CD#$DD#$CC#$E8' '#$B3
    + #$DE#$D0#$DD#$B3#$D2#$E2#$CD#$DD#$CC#$E8' '#$C2#$E1#$CF#$E8#$D4#$DC#$CF
    + #$E8#$B3#$D2#$E8'.'#$1F'IDE '#$A4#$D1#$E8#$D1#$C2#$DD' SATA '#$D4#$C7#$E8
    + #$D4#$BD#$E8#$BD#$DD' '#$A6#$D1#$E8#$D1#$E2'.h'#$B3#$DC#$D3#$DD#$D2#$E8
    + #$D2' '#$D4#$C7#$E8#$C8#$E4#$CF#$DD#$D2#$E8', '#$C6#$DA#$BD#$DD' '#$C2#$E1
    + #$CF#$E8#$D4#$DD#$B3#$D2#$E8' '#$B8#$CF#$DB#$CD#$DA#$C7#$DA#$D1#$E8' OK '#$C2
    + #$E1#$CF#$E8#$B3'. '#$AF#$CF#$DD' '#$C2#$E1#$CF#$E8#$D4#$E2' '#$CC#$DA#$D0
    + #$E8#$D0' '#$A4#$C2#$C7#$E8' '#$A4#$CF#$DD#$B3#$DB#$D1#$DD#$D2#$E8#$D2' '#$C8
    + #$BD#$D4#$DD#$CF#$DD#$D4#$E2#$C2#$E8' '#$C2#$E1#$CF#$E8#$B3,
    '.'#$11#$D4#$BD#$E8#$BD#$DA#$CF' '#$A4#$CC#$E2#$C8#$E8#$C8#$DD#$B3#$D2#$E8
    + #$05#$B3#$C1#$DB#$C7#$DB#$19#$C2#$D0#$E8#$C8#$E5#$C2#$DD' '#$C6#$DB#$D0
    + #$DD#$D4#$DB#$CD' '#$B8#$DA#$C2#$C7#$B7#$E8#$B3#$D2#$E8'vOS/2-0 '#$C6#$DB
    + #$D0#$DD#$D4#$C8#$E8#$C8#$BD#$DD#$CC#$E8' '#$C8#$B3#$DB#$CF#$E8#$D4#$E2
    + #$C2#$E8' '#$C2#$E1#$CF#$E8#$B3'. HPFS '#$C8#$B3#$DB#$CF#$E8#$D4#$DD' '#$A8
    + #$CF#$DD#$D4#$DA#$B3#$E8#$B3' '#$B3#$DA#$D1#$DB' '#$A6#$BD#$C2#$E8#$C2#$E2
    + #$C2#$E8' '#$C2#$E1#$CF#$E8#$C6#$E8#$C2#$DD', '#$A4#$D2#$D4#$E2' MB '#$A6
    + #$D1#$E8' '#$AB#$D3#$DD#$C2#$DB', '#$A8#$CF#$DD#$D4#$DA#$B3#$E8#$B3#$DD
    + ' '#$C2#$E1#$CF#$E8#$B3'.'#$1F'IDE '#$A4#$D1#$E8#$D1#$C2#$DD' SATA '#$D4
    + #$C7#$E8#$D4#$BD#$E8#$BD#$DD' '#$A6#$D1#$E8#$D1#$E2'.'#$06#$D4#$BD#$E8#$BD
    + #$DD' '#$1F#$C8#$B3#$DB#$CF#$E8#$D4#$DD' / '#$D4#$B3#$E2' / '#$A6#$CD#$B3
    + #$E8#$B3#$B3#$CC#$E8' / '#$A4#$D2#$D4#$DD#$0A#$A4#$D2#$D4#$DD' (MB):'#$11
    + #$C2,
    #$E1#$CF#$E8#$C6#$E8#$C2' '#$C8#$B3#$DB#$CF#$E8#$D4#$DD': '#$06#$D4#$BD
    + #$E8#$BD#$DD' '#$0E#$B3#$E5#$C8#$E8#$C8#$DD' '#$CC#$DD#$D0#$E2#$CC#$E2':'#$10
    + #$C2#$E4#$B3#$DD#$C2#$DB#$B8#$E8' '#$B8#$DC#$BD#$E8#$BD#$DD':<'#$AB#$B8
    + #$E8#$B8#$CF#$DB#$B3#$E8#$B3#$E2': '#$D4#$BD#$DB#$D4#$CC#$E2#$C8#$E8#$C8
    + #$DD' '#$C8#$B3#$DB#$CF#$E8#$D4#$DB#$C7#$E8' '#$AB#$D1#$E8#$D1#$DA#$C2#$E8
    + ' '#$C2#$CF#$D4#$E2#$CD#$DD#$CC#$E8' '#$A4#$D3#$DB#$B3#$E8#$B3#$DD#$CC#$E8
    + '.0'#$A6#$C6#$E8#$C2' '#$A6#$CD#$B3#$E8#$B3#$B3#$C2#$E8#$C2#$DB#$D1#$E8
    + ' '#$C6#$DB#$D0#$DD#$D4' OS/2-0 '#$B3#$DE#$D0#$DD#$B3#$D2#$E2#$C2#$E8' '#$C2
    + #$E1#$CF#$E8#$B3': '#$0E#$C2#$E1#$D4#$E2#$CD#$DA#$C7' '#$A6#$BD#$CC#$E8
    + ': '#$11#$B3#$DB#$BD#$E2#$B3#$E8#$B3#$DD#$CC#$E8' '#$A6#$BD#$CC#$E8': ('#$B3
    + #$E5#$C8#$E8#$C8#$DD#$B3#$D2#$E8' '#$D4#$C7#$E8#$D4#$BD#$E8#$BD#$DD#$B3
    + #$E8#$B3#$DD' '#$CC#$DA#$D0#$E8#$D0#$C8#$E8#$C8#$BD#$DD#$B3#$DB#$C7#$E8
    + #$D0#$C7'.'#$12#$B3#$DA#$C2#$E8#$C2#$DB#$CF#$DD#$B3#$E8#$B3#$D4#$DD#$CC,
    #$E8'...'#$10#$C2#$D0#$E8#$C8#$E5#$C2#$E2#$CD' '#$B3#$E5#$C8#$E8#$C8#$DD
    + ':'#$17#$C6#$DB#$D0#$DD#$D4#$D1#$E8' '#$C2#$E5#$D1#$E8#$D4#$DB#$CD#$BD#$E2
    + #$C6#$E8#$C2#$C2#$DD'.'#$19'OS/2-0 '#$C6#$DB#$D0#$DD#$D4#$D1#$E8' '#$CC
    + #$DD#$BD#$DB#$C6#$E8#$C2#$C2#$DD'.'#$1D' '#$B3#$E5#$C8#$E8#$C8#$DD#$B3#$D2
    + #$E8' '#$C6#$B3#$D1#$E0#$BD#$DD#$B3#$E8#$B3#$C8#$E8#$C8#$BD#$E8#$BD#$C7
    + ' (C'#$D4#$C7#$E8#$D4#$BD#$E8#$BD#$DD' '#$A6#$C8#$E8#$C8#$E5#$C2#$DD' OS/2-0 '#$AD
    + #$C2#$E8' '#$C2#$E4#$BD#$B7#$E8#$B3#$DD#$CC#$E8': '#$C8#$B3#$DB#$CF#$E8
    + #$D4#$DD' % '#$A6#$CD#$B3#$E8#$B3#$B3#$CC#$E8' C: '#$A5#$B3#$DD#$CC#$E8
    + '.kCD-ROM '#$AD' '#$AB#$BD#$DD#$C2#$E8#$C2#$DD' '#$CC#$DC#$C1#$E8#$BD#$DD
    + #$CC#$E8' '#$C2#$E4#$BD#$B7#$E8#$B3#$DD' '#$C2#$E1#$CF#$E8#$B3'. '#$CC#$E4
    + #$D3#$DB' (%) '#$CC#$DD#$C2#$D1#$DB#$CD' '#$A4#$CC#$E2#$C8#$E8#$C8#$DD#$B3
    + #$D2#$E2#$C8#$E8' '#$C8#$DB#$C7#$E8#$C7#$CF#$E8' '#$B3#$C1#$DB#$C7#$DB' ',
    #$A4#$CC#$E2#$C8#$E8#$C8#$DD#$B3#$D2#$DB#$D1#$E8' '#$CC#$DA#$D0#$E8#$D0
    + #$D1#$DA#$CC#$E8'.'#$1B#$C8#$B3#$DB#$CF#$E8#$D4#$DD' '#$A4#$BD#$E8#$BD#$D4
    + #$C1#$E2' '#$C6#$DB#$CF#$CC#$E8#$C8#$DB#$CD#$C2#$DD'.!'#$C8#$B3#$DB#$CF
    + #$E8#$D4#$DD#$B3#$E8#$B3#$DD' '#$B3#$DD#$D0#$E2#$C6#$E8#$C2#$C2#$DD' 16 MB '#$C2
    + #$E1#$D4#$E2'.'#$18#$D4#$BD#$E8#$BD#$DB#$D1#$E8' '#$AB#$D3#$DD#$C2#$DD#$D4
    + #$C2#$DB#$D1#$E8' '#$C8#$DB#$D3#$E2'.'#$1C#$CC#$DD#$C2#$D1#$DB#$D1#$E8' '#$B3
    + #$DA#$D1#$DB' '#$A6#$BD#$C2#$E8#$C2#$E2#$C2#$E8' '#$C2#$E1#$CF#$E8#$B3'.'#$11
    + #$C8#$B3#$DB#$CF#$E8#$D4#$E2' '#$C6#$DC#$B3#$E8#$B3#$D4#$DA': !'#$A4#$C2
    + #$C7#$E8' '#$AB#$D1#$E8#$D1#$DA#$C2#$E8' '#$C2#$CF#$D4#$DD#$CC#$E8' '#$A6
    + #$D3#$B3#$E8#$B3#$C8#$E8#$C8#$BD#$DD#$CC#$E8'.jOS/2-0 '#$C2#$DD#$D4#$B3
    + #$E8#$B3#$C8#$E8' '#$C8#$B3#$DD#$C2#$DB#$B3#$E8#$B3#$DD' '#$D4#$BD#$E8#$BD
    + #$DB#$C7#$E8' '#$C2#$E4#$BD#$B3#$E8#$B3#$CC#$E8' (2 MB) '#$B3#$DA#$D1#$DB
    + #$CD#$DA#$B3' '#$D4#$E1#$C1#$E8,
    #$BD#$DD#$CC#$E8': '#$C8#$B3#$DB#$CF#$E8#$D4#$DD#$B3#$D2#$E2' '#$C6#$DC
    + #$B3#$E8#$B3#$DB' '#$CC#$DC#$C1#$E8#$BD#$DD#$CC#$E8' '#$A8#$CF#$DD#$D4#$DA
    + #$B3#$E8#$B3#$DD#$B3'.9HPFS '#$C8#$B3#$DB#$CF#$E8#$D4#$E2' (07h) '#$C2#$E1
    + #$CF#$E8#$B3' '#$A4#$D1#$E8#$D1#$C2#$DD' '#$B3#$DA#$D1#$DB' '#$A6#$BD#$C2
    + #$E8#$C2#$DB#$D1#$E8' '#$A8#$CF#$DD#$D4#$DA#$B3#$E8#$B3#$DD#$B3'.'#$18#$D4
    + #$BD#$DB#$D4#$CC#$E2#$C8#$E8#$C8#$DD' '#$C2#$E5#$D1#$E8#$D4#$DB' ('#$C8
    + #$DB#$D3#$E2' B'#$CC#$DD#$C2#$D1#$E8' '#$D4#$C7#$E8#$D4#$BD#$E8#$BD#$DB
    + #$D1#$E8' '#$B3#$DA#$D1#$DB' '#$A6#$BD#$CC#$E8' '#$A6#$D1#$E8#$D1#$E2': '#$CC
    + #$E1#$CC#$E8#$C8#$BD#$E8#$BD' '#$C6#$DB#$D0#$DD#$D4#$D1#$E2#$C8#$E8' '#$C8
    + #$CD#$C7#$E8#$C8#$BD#$DD#$C2#$E8#$C2#$DD#$B3'.'#$12' CD-ROM '#$A6#$D1#$E8
    + ' '#$A6#$D1#$E8#$D1#$E2'.0'#$C2#$DD#$D4#$B3#$E8#$B3#$C8#$E8' '#$C8#$B3#$DD
    + #$C2#$DB' ('#$D4#$BD#$E8#$BD#$DB#$C7#$E8' '#$C2#$E4#$BD#$B3#$E8#$B3#$CC
    + #$E8') '#$CC#$DB#$B3#$B8#$E8' ',
    #$B8#$DB#$D0#$DB#$CD#$C2#$DD'.'#$12' '#$C8#$BD#$DB#$B3#$E8#$B3' '#$A6#$CD
    + #$D1#$D4#$DB#$D1#$E8#$D1#$E2'.'#$15#$C6#$B3#$D1#$E0#$BD#$DD#$B3#$E8#$B3
    + ' '#$A6#$CD#$D1#$D4#$DB#$D1#$E8#$D1#$E2': $'#$D4#$BD#$E8#$BD#$DD' '#$C6
    + #$DB#$CF#$CC#$E8#$C8#$DB#$CD#$C2#$DD' '#$A4#$D1#$E8#$D1#$C2#$DD' '#$AB#$D3
    + #$DD#$C2#$C2#$E8' '#$C2#$BD#$E2': '#$1A'CONFIG.SYS '#$AB#$D3#$DD#$C2' '#$A6
    + #$CD#$D1#$D4#$DB#$D1#$E8#$D1#$E2'.'#$16#$D4#$BD#$E8#$BD#$DB#$C7#$E8' '#$C2
    + #$DD#$D4#$B3#$E8#$B3#$C8#$E8' '#$C8#$B3#$DD#$C2#$DB#$8A#$CC#$C2#$DB#$C8
    + #$E8#$C8#$DD#$B3#$D2#$E2#$B3#$E8' '#$B3#$DA#$C1' '#$C2#$E1#$CF#$E8#$D4#$DB
    + #$C7#$E8' '#$C8#$BD#$D4#$DD#$CF#$DD' '#$A4#$D1#$E8#$D1#$C2#$DD' '#$C2#$D1
    + #$E2#$C8#$E8#$C8#$E2#$C2#$E8' '#$C2#$E1#$CF#$E8#$B3'; '#$A4#$CC#$E8#$C8
    + #$DD#$C8#$E8' '#$C8#$DD#$D1#$B7#$E8#$B3#$D2#$E8' '#$A4#$CC#$E8#$C8#$DD' '#$D4
    + #$DB#$B8#$E2#$B3#$D2#$DA#$D1#$E8' '#$CC#$DA#$D0#$DD#$CC#$E8'. '#$CC#$E4
    + #$D3#$DB' CONFIG.SYS '#$A6#$D1#$E8,
    ' SET LANGUAGE= '#$A5#$B3#$DD#$CC#$E8'.'#$89'OS/2-0 '#$CC#$DD#$C2#$C7#$E8
    + #$CC#$E2' HPFS '#$C8#$B3#$DB#$CF#$E8#$D4#$DB#$D1#$E8' (07h) '#$C6#$DB#$D0
    + #$DD#$D4#$C8#$E8#$C8#$BD#$DD#$CC#$E8'. '#$D4#$BD#$E8#$BD#$DB#$C7#$E8' '#$CC
    + #$DD#$C2#$D1#$E8' 4 MB '#$C2#$DD#$D4#$B3#$E8#$B3#$C8#$E8' '#$C8#$B3#$DD
    + #$C2#$DB#$B3#$E8#$B3#$DA#$B3#$B3#$E8' '#$B3#$DA#$D1#$DB#$CD#$DA#$B3' '#$A6
    + #$CF#$DD#$B3#$E8#$B3#$DD#$CC#$E8' (OS2LDR, OS2KRNL, HPFS.IFS).'#$A5#$A6
    + #$CD#$D1#$E8#$C8#$DD' HPFS, OS/2 '#$A6#$C7#$E8' '#$B3#$E5#$C8#$E8#$C8#$DD
    + ' '#$CC#$DD#$D0#$E2#$CC#$E2'. NTFS '#$CC#$DE#$D1#$CC#$E8' Windows, Linux '#$A8
    + #$BD#$C7#$E8' '#$B3#$E5#$C8#$E8#$C8#$DD#$C8#$E8' '#$C8#$B3#$DB#$CF#$E8#$D4
    + #$DD' '#$AB#$D2#$DB#$C2#$DD'; OS',
    '/2-0 '#$A6#$CF#$C1#$E8#$BD#$DB#$D1#$DB#$CF#$DD#$C6#$E8#$C2#$DD#$CC#$E8
    + ' '#$C2#$E4#$BD#$B7#$E8#$B3#$DD#$CC#$E8'. '#$D4#$BD#$DB#$D4#$CC#$E2#$B3
    + #$E8#$B3#$DA#$C2#$E1': '#$B3#$E5#$C8#$E8#$C8#$DD#$B3#$D2#$DD#$BD#$C7#$E8
    + ' '#$CC#$D0#$DD#$C6#$DB#$D0#$DD#$D4#$D1#$E8'.0'#$B8#$DD#$BD#$E8#$BD#$DB
    + ' '#$A4#$D1#$E8#$D1#$C2#$DD' Tab, Enter '#$D4#$DB#$B8#$E2#$B3#$D2#$E2#$C8
    + #$E8' '#$C8#$CD#$C7#$E8#$C8#$BD#$DD#$C2#$E8#$C2#$DD#$B3'.3'#$C6#$DB#$D0
    + #$DD#$D4#$D1#$DB#$D1#$DB#$CF#$DD#$C6#$E8#$C2#$DD' '#$D4#$E0#$D2#$DB#$CD
    + #$E1#$D0#$DB' '#$B3#$C1#$DB#$C7#$DB#$CD#$E2' '#$CC#$DC#$C1#$E8#$BD#$DD#$CC
    + #$E8' '#$C2#$E4#$BD#$B7#$E8#$B3#$D4#$DA'?6'#$C8#$B3#$DB#$CF#$E8#$D4#$E2
    + ' '#$D4#$BD#$DB#$D4#$CC#$E2#$B3#$E8#$B3#$D4#$DA'? '#$A4#$C2#$C7#$E8' '#$AB
    + #$D1#$E8#$D1#$DA#$C2#$E8' '#$C2#$CF#$D4#$DD#$CC#$E8' '#$A6#$D3#$B3#$E8#$B3
    + #$C8#$E8#$C8#$BD#$DD#$CC#$E8'.!'#$D4#$BD#$DB#$D4#$CC#$E2#$B3#$E8#$B3#$DB
    + #$D0#$C2#$DD', '#$B3#$DA#$C2#$E8#$C2#$DB#$CF#$DD#$B3#$E8#$B3,
    #$D4#$DD#$CC#$E8'...'#$04'Zem'#$D8#$0A'Kl'#$A0'vesnice'#$05'Jazyk'#$03'My'#$E7
    + #$1A'Podpora s'#$82'riov'#$EC'ch za'#$FD#$A1'zen'#$A1#$10'Hlavn'#$A1' obrazovka'#$12
    + 'Vedlej'#$E7#$A1' obrazovka'#$19'Pokro'#$9F'il'#$A0' spr'#$A0'va nap'#$A0
    + 'jen'#$A1#$0E'Podpora PCMCIA'#$0E'Podpora CD-ROM'#$08'Tisk'#$A0'rna Podpora multimedi'#$A0
    + 'ln'#$A1'ch za'#$FD#$A1'zen'#$A1#$15'Podpora adapt'#$82'r'#$85' SCSI'#$1A
    + 'Podpora nen'#$A1' nainstalov'#$A0'na'#$18'Polohovac'#$A1,
    ' za'#$FD#$A1'zen'#$A1' PS/2'#$08'Bez my'#$E7'i'#$05'barva'#$05#$A6#$A0
    + 'dn'#$A0#$15'Podpora nainstalov'#$A0'na'#$04'Jin'#$82#$18#$A6#$A0'dn'#$A0
    + ' p'#$FD'ipojen'#$A0' tisk'#$A0'rna'#$14'Automatick'#$82' zji'#$E7't'#$D8
    + 'n'#$A1#$18'Instalace syst'#$82'mu OS/2-0'#$04'Zp'#$D8't'#$08'N'#$A0'pov'#$D8
    + 'da'#$09'Roz'#$E7#$A1#$FD'en'#$EC#$0B'Voln'#$82' m'#$A1'sto'#$0B'spustiteln'#$EC
    + #$06'Storno'#$07'V'#$A1'tejte'#$13'Konfigurace syst'#$82'mu'#$17'Rozd'#$D8
    + 'len'#$A1' pevn'#$82'ho disku'#$0B'Form'#$A0'tov'#$A0'n'#$A1#$0E'V',
    #$EC'b'#$D8'r sou'#$9F#$A0'st'#$A1#$0E'P'#$FD'enos soubor'#$85#$13'Instalace dokon'#$9F
    + 'ena'#$10'Snadn'#$A0' instalace'#$13'Pokro'#$9F'il'#$A0' instalace'#$05
    + 'Konec'#$08'Vytvo'#$FD'it'#$09'Odstranit'#$1B'Instalovat do tohoto odd'#$A1
    + 'lu'#$0A'Dal'#$E7#$A1' disk1HPFS - vysoce v'#$EC'konn'#$EC' syst'#$82'm soubor'#$85
    + ' (doporu'#$9F'eno)-NTFS - sd'#$A1'len'#$EC' s Windows a Linuxem (NTFS.IFS)6FAT32 - ',
    #$9F'iteln'#$EC' v'#$E7'ude: DOS, Windows, Linux (FAT32.IFS)<Neform'#$A0
    + 'tovat: zachovat st'#$A0'vaj'#$A1'c'#$A1' soubory (HPFS, NTFS, FAT32)'#$0A
    + 'Form'#$A0'tovat&Z'#$A0'kladn'#$A1' syst'#$82'm a Presentation Manager$Plocha (Workplace Shell) a LaunchPad"N'#$A0
    + 'stroje (ATTRIB, XCOPY, EDLIN...)'#39'Testovac'#$A1' programy kniho',
    'ven (TEST*.EXE)'#$1E'Virtu'#$A0'ln'#$A1' disk v pam'#$D8'ti (4 MB):Hry a z'#$A0
    + 'bava (Klondike, '#$E6'achy, Astromancie, Onirologie...)BMultim'#$82'dia (Digit'#$A0
    + 'ln'#$A1' zvuk, p'#$FD'ehr'#$A0'va'#$9F' MP3, Notator, zvukov'#$82' karty)AS'#$A1
    + #$9C' TCP/IP (PRO/1000, PCnet ; Outlink, s'#$A1#$9C'ov'#$82' jednotky SMB, PING)'#$0A
    + 'Instalovat'#$0B'Rest',
    'artovat'#$10'V'#$A1'tejte v OS/2-0qTento program nainstaluje OS/2-0 na pevn'#$EC
    + ' disk po'#$9F#$A1'ta'#$9F'e. OS/2-0 se pak bude spou'#$E7't'#$D8't z pevn'#$82
    + 'ho disku, bez CD-ROM.'#$BD'Snadn'#$A0' instalace: OS/2-0 pou'#$A7'ije prvn'#$A1
    + ' pevn'#$EC' disk (st'#$A0'vaj'#$A1'c'#$A1' odd'#$A1'l HPFS nebo v'#$E7
    + 'echno voln'#$82' m'#$A1'sto) a v'#$EC'choz'#$A1' volby. ',
    'Pokro'#$9F'il'#$A0' instalace: disk rozd'#$D8'l'#$A1'te sami a zvol'#$A1
    + 'te form'#$A0'tov'#$A0'n'#$A1' a sou'#$9F#$A0'sti.,Nebyl nalezen '#$A7#$A0
    + 'dn'#$EC' pevn'#$EC' disk IDE ani SATA.oPokud jsou n'#$A0'sleduj'#$A1'c'#$A1
    + ' volby hardwaru a zem'#$D8' spr'#$A0'vn'#$82', zvolte OK. Chcete-li volbu zm'#$D8
    + 'nit, zvolte ikonu vedle n'#$A1'.'#$10'M'#$A1'stn'#$A1' nastaven'#$A1#$06
    + 'Syst'#$82,
    'm'#$1F'Aktu'#$A0'ln'#$D8' nainstalovan'#$A0' za'#$FD#$A1'zen'#$A1#$8D'Vyberte odd'#$A1
    + 'l, do kter'#$82'ho se OS/2-0 nainstaluje. Chcete-li vytvo'#$FD'it odd'#$A1
    + 'l HPFS, vyberte voln'#$82' m'#$A1'sto, zadejte velikost v MB a zvolte Vytvo'#$FD
    + 'it.'#$1E#$A6#$A0'dn'#$EC' pevn'#$EC' disk IDE ani SATA.'#$05'Disk !Odd'#$A1
    + 'l / typ / jednotka / velikost'#$0E'Velikos',
    't (MB):'#$0F'Vybran'#$EC' odd'#$A1'l: '#$05'disk '#$0F'Syst'#$82'm soubor'#$85
    + ':'#$10'Jmenovka svazku:5Upozorn'#$D8'n'#$A1': form'#$A0'tov'#$A0'n'#$A1
    + ' vyma'#$A7'e v'#$E7'echna data v odd'#$A1'lu.0Vyberte sou'#$9F#$A0'sti OS/2-0 k instalaci na jednotku '#$10
    + 'Pot'#$FD'ebn'#$82' m'#$A1'sto: '#$10'Dostupn'#$82' m'#$A1'sto: '#$1D'P'#$FD
    + 'enos soubor'#$85' na pevn'#$EC' disk.'#$11#$AC'ekejte pros'#$A1'm...'#$10
    + 'Aktu'#$A0'l',
    'n'#$A1' soubor:'#$17'Instalace se nezda'#$FD'ila.&Instalace syst'#$82'mu OS/2-0 je dokon'#$9F
    + 'ena.'#$16' soubor'#$85' zkop'#$A1'rov'#$A0'no (:Pevn'#$EC' disk nyn'#$A1
    + ' spou'#$E7't'#$A1' OS/2-0: odd'#$A1'l % bude jednotkou C:.tVyjm'#$D8'te CD-ROM z mechaniky a zvolte Restartovat. Jazyk (%) a dal'#$E7
    + #$A1' nastaven'#$A1' lze pozd'#$D8'ji zm'#$D8'nit v ',
    'Nastaven'#$A1' syst'#$82'mu.'#$17'Tabulka odd'#$A1'l'#$85' je pln'#$A0
    + '.'#$1E'Odd'#$A1'l pot'#$FD'ebuje alespo'#$E5' 16 MB.'#$15'Chyba z'#$A0
    + 'pisu na disk.'#$1C'Nejprve vyberte voln'#$82' m'#$A1'sto.'#$10'Odstranit odd'#$A1
    + 'l !V'#$E7'echna jeho data budou ztracena.bZa'#$9F#$A0'tek disku mus'#$A1
    + ' b'#$EC't voln'#$EC' (2 MB) pro zav'#$A0'd'#$D8'c'#$A1' oblast OS/2-0: odstra'#$E5
    + 'te a zn',
    'ovu vytvo'#$FD'te odd'#$A1'ly.;Vyberte odd'#$A1'l HPFS (07h) nebo jej vytvo'#$FD
    + 'te ve voln'#$82'm m'#$A1'st'#$D8'. Form'#$A0'tov'#$A0'n'#$A1' se nezda'#$FD
    + 'ilo (chyba GNa prvn'#$A1'm pevn'#$82'm disku nen'#$A1' voln'#$82' m'#$A1
    + 'sto: pou'#$A7'ijte pokro'#$9F'ilou instalaci.'#$19' nebyl nalezen na CD-ROM./Zav'#$A0
    + 'd'#$D8'c'#$A1' oblast (za'#$9F#$A0'tek disku) je p'#$FD#$A1'li'#$E7' ',
    'mal'#$A0'.'#$0F' nelze p'#$FD'e'#$9F#$A1'st.'#$11'Nelze zkop'#$A1'rovat )Disk je pln'#$EC
    + ' nebo chr'#$A0'n'#$D8'n'#$EC' proti z'#$A0'pisu: '#$18'Nelze zapsat CONFIG.SYS.'#$15
    + 'Zav'#$A0'd'#$D8'c'#$A1' oblast disku'#$90'Zvolte ikonu nebo n'#$A0'zev volby, abyste vid'#$D8
    + 'li hodnoty; pole se '#$E7'ipkami se m'#$D8'n'#$A1' '#$E7'ipkami. Jazyk se stane '#$FD
    + #$A0'dkem SET LANGUAGE= v ',
    'souboru CONFIG.SYS.'#$86'OS/2-0 se instaluje do prim'#$A0'rn'#$A1'ho odd'#$A1
    + 'lu HPFS (07h). Prvn'#$A1' 4 MB disku z'#$85'st'#$A0'vaj'#$A1' voln'#$82
    + ' pro zav'#$A0'd'#$D8'c'#$A1' oblast (OS2LDR, OS2KRNL, HPFS.IFS).'#$A6'HPFS, syst'#$82
    + 'm soubor'#$85' OS/2, je v'#$EC'choz'#$A1'. NTFS usnad'#$E5'uje sd'#$A1
    + 'len'#$A1' soubor'#$85' s Windows a Linuxem; OS/2-0 s',
    'e spou'#$E7't'#$A1' z obou. Neform'#$A0'tovat: p'#$FD'einstalace se zachov'#$A0
    + 'n'#$A1'm soubor'#$85'.&Pou'#$A7'ijte my'#$E7' nebo kl'#$A0'vesy Tab a Enter.(Ukon'#$9F
    + 'it instalaci a restartovat po'#$9F#$A1'ta'#$9F'?5Naform'#$A0'tovat odd'#$A1
    + 'l? V'#$E7'echna jeho data budou ztracena.'#$1E'Form'#$A0'tov'#$A0'n'#$A1
    + ', '#$9F'ekejte pros'#$A1'm...'#$04#$C4#$E1#$D5#$A2#$08#$B3#$DC#$CA#$E5
    + #$CF#$E8#$BF#$E8#$03#$CB#$DA#$D6#$04#$CC#$E6#$D7,
    #$E8#$16#$D7#$DC#$CF#$DB#$CD#$D1#$E8' '#$C8#$CF#$DB#$B3#$CF#$DA#$D1' '#$CC
    + #$C4#$E8#$C4#$C2#$DD#$0A#$C8#$E8#$CF#$C5#$DA#$C6' '#$C2#$E0#$CF#$09#$CF
    + #$E0#$A2#$BF#$D4' '#$C2#$E0#$CF#$15#$A4#$C5#$DD#$C6#$DA#$C2#$C6' '#$D5#$B3
    + #$E8#$C2#$DB' '#$C6#$DB#$CF#$E8#$D4#$D8#$C1#$0D'PCMCIA '#$CC#$C4#$E8#$C4
    + #$C2#$DD#$0D'CD-ROM '#$CC#$C4#$E8#$C4#$C2#$DD#$08#$C8#$E8#$CF#$DB#$A2#$BD
    + #$CF#$E8#$1A#$CC#$D1#$E8#$BD#$DC#$CC#$DC#$BF#$DB#$CD#$DA' '#$C8#$CF#$DB
    + #$B3#$CF#$DA#$D1' '#$CC#$C4#$E8#$C4#$C2#$DD#$14'SCSI '#$A4#$BF#$DA#$C8#$E8
    + #$BD#$CF#$E8' '#$CC#$C4#$E8#$C4#$C2#$DD#$13#$CC#$C4#$E8#$C4#$C2#$DD' '#$D7
    + #$E8#$C3#$DA#$C8#$DB#$A2#$B8#$D1#$E1#$C4#$DD#$10'PS/2 '#$D7#$DE#$B8#$B3
    + ' '#$C8#$CF#$DB#$B3#$CF#$A2#$09#$CC#$E6#$D7#$E8' '#$D1#$E1#$C4#$DD#$05#$CF
    + #$A2#$B5#$DD#$D1#$08#$AC#$C4#$DC' '#$D1#$E1#$C4#$DD#$15#$CC#$C4#$E8#$C4
    + #$C2#$DD' '#$D7#$E8#$C3#$DA#$C8#$DB#$A2#$B8#$CA#$BF#$DB#$A2#$C4#$DB#$03
    + #$A6#$C2#$CF#$1D#$C8#$E8#$CF#$DB#$A2#$BD#$CF#$E8' '#$AC#$C4#$DC' ',
    #$A4#$C6#$DD#$D7#$A2#$C5#$DA#$C6#$A2' '#$B3#$DA#$D1#$E1#$C4#$DD#$13#$D7
    + #$E8#$D4#$CD#$A2#$B8#$DA#$D1#$B3' '#$B5#$DD#$CF#$E8#$C2#$DB#$A2#$C8#$DD
    + #$0D'OS/2-0 '#$D7#$E8#$C3#$DA#$C8#$C6#$07#$D4#$E0#$C6#$DD#$B3#$B3#$DD#$05
    + #$D7#$D8#$DA#$CD#$A2#$0B#$D4#$DB#$D7#$E8#$C2#$CF#$DB#$A2#$B8#$DB#$C6#$0A
    + #$B4#$DA#$D2#$DC' '#$D7#$E8#$C3#$D1#$A2#$0A#$CA#$DE#$BD#$E8' '#$B8#$E1#$CD
    + #$B5#$D1#$05#$CF#$C4#$E8#$C4#$DD#$07#$D7#$E8#$D4#$DA#$B5#$C2#$A2#$0D#$D4
    + #$E8#$CD#$D4#$D7#$E8#$C3' '#$A4#$CC#$CF#$DB#$B3#$13#$D8#$DA#$CF#$E8#$BF
    + #$E8' '#$BF#$DB#$D7#$E8#$B3#$E8' '#$D4#$DB#$CB#$BA#$C6#$08#$C9#$DA#$CF#$E8
    + #$CC#$DA#$BD#$E8#$0B#$CB#$DA#$B5#$DA#$D1' '#$AB#$A2#$C8#$DB#$B3#$0B#$C9
    + #$E2#$D2#$E8#$D1' '#$CA#$C4#$DB#$D1#$DC#$11#$D7#$E8#$C3#$DA#$C8#$C6' '#$C8
    + #$DE#$CF#$E8#$C2#$CD#$DB#$A2#$C4#$DB#$0B#$D7#$DD#$D1#$CB' '#$D7#$E8#$C3
    + #$DA#$C8#$C6#$0E#$A4#$C5#$DD#$C6#$DA#$C2#$C6' '#$D7#$E8#$C3#$DA#$C8#$C6
    + #$0C#$C6#$DB#$D6#$E8#$B3#$E8#$CF#$CC#$DB#$A2#$B8#$DD#$09#$D7#$DF#$D6#$E8
    + #$BD#$DB#$A2#$B8#$DD#$08#$C2#$E4#$D1#$B5#$DB#$A2,
    #$B8#$DD#$13#$A7' '#$D4#$DB#$CB#$BA#$C6#$D1#$E5' '#$D7#$E8#$C3#$DA#$C8#$DB
    + #$A2#$B8#$DD#$0D#$C2#$C4#$DD#$C8#$CF#$DB' '#$BF#$DB#$D7#$E8#$B3#$E8',HPFS - '#$A4
    + #$C5#$DB#$B3' '#$D7#$DA#$CC#$CF#$E8#$C3#$E8#$CD' '#$C9#$E2#$D1#$E8' '#$D4
    + #$E8#$CD#$D4#$D7#$E8#$C3' ('#$D7#$DB#$C9#$DA#$CF#$E8#$D7#$DD').NTFS - Windows, Linux '#$C2
    + #$E5' '#$C8#$A2#$B8#$DD#$B3#$DD#$C6#$E1#$C4#$DB' (NTFS.IFS)9FAT32 - '#$A4
    + #$A2#$C2#$BD#$DA' '#$B8#$C4#$D4#$B5#$D1#$DB#$B5#$E1#$C4#$DB': DOS, Windows, Linux (FAT32.IFS)5'#$C9
    + #$DA#$CF#$E8#$CC#$DA#$BD#$E8' '#$D4#$C4#$E8#$C4#$DD': '#$A8#$C6#$E8#$C6
    + ' '#$C9#$E2#$D2#$E8#$D1#$C6#$DD' '#$A8#$A2#$B8#$DD' (HPFS, NTFS, FAT32)'#$0D
    + #$C9#$DA#$CF#$E8#$CC#$DA#$BD#$E8' '#$B8#$E1#$CD#$DB,
    '!'#$CC#$DE#$D1' '#$D4#$E8#$CD#$D4#$D7#$E8#$C3', Presentation Manager('#$BF
    + #$E0#$D7#$E8#$B3#$E8#$E8#$BD#$DA#$C8#$E8' (Workplace Shell), LaunchPad"'#$A8
    + #$C8#$B3#$CF#$C1#$DA#$D1#$DD' (ATTRIB, XCOPY, EDLIN...))'#$D1#$E2#$CA#$E8
    + #$CF#$CF#$DC' '#$C8#$CF#$DC#$B3#$E8#$D6#$DA' '#$C8#$E8#$CF#$E5#$B5#$E8#$CF
    + #$DA#$CC#$E8#$E8#$D1#$DD' (TEST*.EXE)'#$1E#$CC#$E0#$CC#$CF#$DC#$D1#$E5' '#$D4
    + #$CF#$E8#$B8#$DD#$D4#$D1#$E8' '#$BF#$DB#$D7#$E8#$B3#$E8' (4 MB);'#$A5#$BD
    + #$D1#$DD', '#$D4#$DB#$C6#$E5#$C4#$A2' (Klondike, '#$B8#$C4#$CF#$A2#$B5#$A2
    + ', Astromancie, Onirologie...)A'#$CC#$D1#$E8#$BD#$DC#$CC#$DC#$BF#$DB#$CD,
    #$DA' ('#$BF#$DB#$BA#$DB#$BD#$D1#$E8' '#$C5#$E8#$D4#$C6#$DB', MP3 '#$C8
    + #$E8#$D1#$E1#$CD#$CF#$E8', Notator, '#$D7#$E6#$A2#$BF#$E8' '#$B3#$DA#$CF
    + #$E8#$BF#$DD#$D1#$DD')JTCP/IP '#$C6#$E0#$BD#$E8#$E8#$D4#$CF#$E8#$B3#$E8
    + ' (PRO/1000, PCnet ; Outlink, SMB '#$C6#$E0#$BD#$E8#$E8#$D4#$CF#$E8#$B3
    + #$E8' '#$BF#$E8#$CF#$E2#$D4#$E8', PING)'#$09#$D7#$E8#$C3#$DA#$C8#$DB#$A2
    + #$B8#$DD#$11#$CC#$D2#$E8#$D1#$DC' '#$C8#$E8#$CF#$DA#$CF#$A2#$CB#$DB#$A2
    + #$B8#$DD#$11'OS/2-0 '#$B3#$DD' '#$D7#$E8#$D4#$DA#$B5#$C2#$A2#$82#$A7' '#$C8
    + #$E8#$CF#$E5#$B5#$E8#$CF#$DA#$CC#$E8' OS/2-0 '#$C6#$DD' '#$B3#$A2#$C8#$E8
    + #$CD#$DE#$BD#$CF#$E8' '#$D8#$DA#$CF#$E8#$BF#$E8' '#$BF#$DB#$D7#$E8#$B3#$E8
    + #$E8#$C8#$E2' '#$D7#$E8#$C3#$DA#$C8#$DB#$D7#$E8#$C2#$DD#$A2#$C4#$DB'. '#$C2
    + #$CF#$E8#$D4#$DA#$C2' OS/2-',
    '0 CD-ROM '#$D1#$E1#$B3#$DD#$A2#$BF#$DA' '#$D8#$DA#$CF#$E8#$BF#$E8' '#$BF
    + #$DB#$D7#$E8#$B3#$E8' '#$C6#$DD#$A2#$BF#$DB' '#$C8#$E8#$CF#$DA#$CF#$A2#$CB
    + #$CC#$D4#$DD#$C2#$DD#$A2#$C4#$DB'.'#$A6#$D7#$DD#$D1#$CB' '#$D7#$E8#$C3#$DA
    + #$C8#$C6': OS/2-0 '#$CC#$E4#$C4#$BD#$DB' '#$D8#$DA#$CF#$E8#$BF#$E8' '#$BF
    + #$DB#$D7#$E8#$B3#$E8' ('#$A8#$C6#$E8#$C6' HPFS '#$D4#$DB#$CB#$BA#$C6' '#$D1
    + #$E1#$C4#$DA' '#$B4#$DA#$D2#$DC' '#$D7#$E8#$C3#$D1#$A2') '#$CC#$CF#$DB#$CD
    + #$DD' '#$A4#$C8#$E8#$CF#$CC#$E1#$CD' '#$AB#$A2#$C8#$DB#$B3#$D1#$DD' '#$D4
    + #$DA#$BF#$DD#$C2#$DD#$A2#$C4#$DB'. '#$A4#$C5#$DD#$C6#$DA#$C2#$C6' '#$D7
    + #$E8#$C3#$DA#$C8#$C6': '#$CC#$DC#$CF#$E1' '#$D4#$DB#$CB#$BA#$DB#$A2#$B8
    + #$DB' '#$C9#$DA#$CF#$E8#$CC#$DA#$BD#$E8', '#$CB#$DA#$B5#$DA#$D1#$DD' '#$AB
    + #$A2#$B8#$DD#$B3#$DD#$A2#$BD#$DA#$CF#$DD'.%IDE '#$D1#$E1#$C4#$DA' SATA '#$D8
    + #$DA#$CF#$E8#$BF#$E8' '#$BF#$DB#$D7#$E8#$B3#$E8' '#$B3#$C6#$CA#$BF#$D1,
    #$E1#$C4#$DD'.l'#$B3#$E8#$CF#$DB#$A2#$C4#$DB' '#$D8#$DA#$CF#$E8#$BF#$E8
    + #$E8#$D4#$E1#$CF#$E8', '#$C4#$E1#$D5#$A2' '#$AB#$A2#$C8#$DB#$B3#$D1#$DD
    + ' '#$D7#$CF#$E2#$C6#$D4#$E2#$C2#$E1' OK '#$AB#$A2#$B8#$DD#$B3#$E5#$A2#$BF
    + #$DB'. '#$AB#$A2#$C8#$DB#$B3' '#$CC#$DA#$CF#$E8#$B8#$BF#$DA#$C6#$DB#$B3
    + #$DB' '#$C4#$DA#$C6#$DB' '#$C8#$B3#$E8#$B3#$C6' '#$A8#$C6#$E8#$C6' '#$B8
    + #$DB#$D8#$E8#$C6#$A2' '#$AB#$A2#$B8#$DD#$B3#$E5#$A2#$BF#$DB'.'#$10#$C8#$E8
    + #$CF#$DA#$A2#$C2#$DC#$CD' '#$A4#$CC#$CF#$DB#$B3#$D1#$DD#$07#$D4#$E8#$CD
    + #$D4#$D7#$E8#$C3#$1D#$C8#$E8#$CF#$D7#$E8#$C2#$DD#$C2#$A2' '#$D7#$E8#$C3
    + #$DA#$C8#$DB#$A2#$B8#$DB#$C6' '#$C8#$CF#$DB#$B3#$CF#$DA#$D1#$DD'yOS/2-0 '#$D7
    + #$E8#$C3#$DA#$C8#$DB#$A2#$B8#$E1' '#$D4#$DB#$CB#$BA#$C6' '#$AB#$A2#$B8#$DD
    + #$B3#$E5#$A2#$BF#$DB'. HPFS '#$D4#$DB#$CB#$BA#$C6' '#$D7#$DF#$D6#$E8#$BD
    + #$DB#$A2#$B8#$BF#$DA#$C6#$DB#$B3#$DB' '#$B4#$DA#$D2#$DC' '#$D7#$E8#$C3#$D1
    + #$A2' '#$AB#$A2#$B8#$DD#$B3#$DD#$C6#$DB', '#$C8#$CF#$DB#$CC,
    #$DA#$C1#$A2' MB '#$D1#$E5' '#$CF#$DA#$D7#$DB', '#$D7#$DF#$D6#$E8#$BD#$DB
    + #$A2#$B8#$DD' '#$AB#$A2#$B8#$DD#$B3#$E5#$A2#$BF#$DB'.!IDE '#$D1#$E1#$C4
    + #$DA' SATA '#$D8#$DA#$CF#$E8#$BF#$E8' '#$BF#$DB#$D7#$E8#$B3#$E8' '#$D1#$E1
    + #$C4#$DD'.'#$07#$BF#$DB#$D7#$E8#$B3#$E8' '#$1E#$D4#$DB#$CB#$BA#$C6' / '#$CF
    + #$B3#$A2' / '#$BF#$E8#$CF#$E2#$D4#$E8' / '#$C8#$CF#$DB#$CC#$DA#$C1#$A2#$0D
    + #$C8#$CF#$DB#$CC#$DA#$C1#$A2' (MB):'#$11#$AB#$A2#$B8#$DD#$B3#$DD#$C6#$E8
    + #$C6' '#$D4#$DB#$CB#$BA#$C6': '#$07#$BF#$DB#$D7#$E8#$B3#$E8' '#$0D#$C9#$E2
    + #$D1#$E8' '#$D4#$E8#$CD#$D4#$D7#$E8#$C3':'#$10#$D4#$DA#$D1#$E8#$CD#$DE#$CC
    + #$E8' '#$D1#$E1#$CA#$DD#$D1#$E8':7'#$D8#$E0#$B8#$E8#$B8#$CF#$DB#$B3': '#$C9
    + #$DA#$CF#$E8#$CC#$DA#$BD#$E8' '#$D4#$DB#$CB#$BA#$C6#$D1#$E5#$C6#$DB' '#$BF
    + #$E1#$BD#$DA' '#$A4#$A2#$C2#$DA' '#$B8#$E0#$CF#$DB#$C8#$DB#$D4#$E1#$D7#$E8
    + #$C2#$DD#$A2#$C4#$DB'.4'#$A7' '#$BF#$E8#$CF#$E2#$D4#$E8#$E8#$C8#$E2' '#$D7
    + #$E8#$C3#$DA#$C8,
    #$DB#$A2#$B8#$BF#$DA#$C6#$DB#$B3#$DB' OS/2-0 '#$CB#$DA#$B5#$DA#$D1#$DD' '#$AB
    + #$A2#$B8#$DD#$B3#$E5#$A2#$BF#$DB': '#$0F#$B3#$DA#$D4#$D1#$D7#$DB#$C6' '#$D7
    + #$E8#$C3#$D1#$A2': '#$12#$A4#$A2#$C4#$DD#$CA#$DA#$BD#$DD#$D1#$E5' '#$D7
    + #$E8#$C3#$D1#$A2': *'#$C9#$E2#$D2#$E8#$D1#$DD' '#$D8#$DA#$CF#$E8#$BF#$E8
    + ' '#$BF#$DB#$D7#$E8#$B3#$E8#$E8#$B3#$DD' '#$CA#$C4#$DB#$D1#$DC' '#$A4#$D4
    + #$DD#$C2#$DD#$C6#$E8#$C6#$DA#$CD#$DB'.'#$15#$C4#$CD#$B8#$E1#$D7#$DB' '#$D4
    + #$E1#$B8#$DB' '#$A8#$A2#$BF#$A2#$BF#$DB'...'#$0E#$C8#$E8#$CF#$D7#$E8#$C2
    + #$DD#$C2' '#$C9#$E2#$D1#$E8':'#$11#$D7#$E8#$C3#$DA#$C8#$C6' '#$D4#$DB#$C9
    + #$D1#$CC#$E2#$A2#$C4#$DB'.'#$19'OS/2-0 '#$D7#$E8#$C3#$DA#$C8#$C6' '#$C8
    + #$DE#$CF#$E8#$C2#$CD#$DB#$A2#$C4#$DB'.'#$16' '#$C9#$E2#$D2#$E8#$D1#$DD' '#$C6
    + #$B3#$D1#$DD' '#$A4#$CD#$E8#$CD#$DA#$CD#$DB' (L'#$A6#$C8#$E8#$C8#$DD#$BF
    + #$DD' '#$D8#$DA#$CF#$E8#$BF#$E8' '#$BF#$DB#$D7#$E8#$B3#$E8' OS/2-0 '#$C6
    + #$DD' '#$C8#$E8#$CF#$DA,
    #$CF#$A2#$CB#$DB#$D7#$E8#$C2#$DD#$A2#$C4#$DB': '#$D4#$DB#$CB#$BA#$C6' % '#$BF
    + #$E8#$CF#$E2#$D4#$E8' C: '#$A4#$D4#$DD#$C2#$DD#$A2#$C4#$DB'.t'#$BF#$E8#$CF
    + #$E2#$D4#$E8' '#$C6#$DD#$A2#$BF#$DB' CD-ROM '#$C2#$DC#$D7#$DB' '#$CC#$D2
    + #$E8#$D1#$DC' '#$C8#$E8#$CF#$DA#$CF#$A2#$CB#$DB#$A2#$B8#$DD' '#$AB#$A2#$B8
    + #$DD#$B3#$E5#$A2#$BF#$DB'. '#$CB#$DA#$D6' (%) '#$CC#$CF#$DB#$CD#$DD' '#$A6
    + #$C2#$CF' '#$A4#$CC#$CF#$DB#$B3#$D1#$DD' '#$C2#$CF#$E8#$D4#$DA#$C2' '#$D4
    + #$E8#$CD#$D4#$D7#$E8#$C3' '#$A4#$CC#$CF#$DB#$B3#$D1#$E8#$D1#$E5' '#$CC#$DA
    + #$CF#$E8#$B8#$D4#$B8#$E8#$B8#$DD'.'#$16#$D4#$DB#$CB#$BA#$C6' '#$C8#$BD#$E8
    + #$BD#$DB#$B3' '#$C6#$DB#$A2#$BF#$DB#$A2#$C4#$DB'.'#$1B#$D4#$DB#$CB#$BA#$C6
    + #$B3#$DD' '#$B3#$C6#$DC#$D7#$A2' 16 MB '#$B3#$DA#$D4#$DA#$D1#$DB'.'#$17
    + #$BF#$DB#$D7#$E8#$B3#$E8#$E8#$B3#$DD' '#$CF#$DA#$CD#$BF#$A2#$D1#$E5' '#$D1
    + #$E5#$C8#$A2'.'#$1D#$CC#$DD#$A2#$C4#$DD#$B5#$DA' '#$B4#$DA#$D2#$DC' '#$D7
    + #$E8#$C3#$D1#$A2' '#$AB#$A2,
    #$B8#$DD#$B3#$E5#$A2#$BF#$DB'.'#$12#$D4#$DB#$CB#$BA#$C6' '#$C2#$E4#$D1#$B5
    + #$DB#$A2#$B8#$DA#$D1#$DA': '#$17#$C4#$DA#$C6#$DB' '#$BF#$E1#$BD#$DA' '#$A4
    + #$A2#$C2#$DA' '#$C8#$E5#$C2#$DD#$A2#$C4#$DB'.aOS/2-0 '#$CA#$DE#$BD#$E8' '#$C8
    + #$E8#$CF#$DA#$A2#$C2#$DA#$C6#$DB#$B3#$DB' '#$BF#$DB#$D7#$E8#$B3#$E8' '#$C8
    + #$E8#$CF#$DA#$CF#$A2#$CB#$A2' (2 MB) '#$B4#$DA#$D2#$DC#$B5#$DA' '#$A8#$A2
    + #$BF#$DA#$D1#$DB': '#$D4#$DB#$CB#$BA#$C6#$D1#$DD' '#$C2#$E4#$D1#$B5#$DB
    + #$A2#$B8#$DB' '#$CC#$D2#$E8#$D1#$DC' '#$D7#$DF#$D6#$E8#$BD#$DB#$A2#$B8#$A2
    + #$BF#$DB'.9HPFS '#$D4#$DB#$CB#$BA#$C6' (07h) '#$AB#$A2#$B8#$DD#$B3#$E5#$A2
    + #$BF#$DB' '#$D1#$E1#$C4#$DA' '#$B4#$DA#$D2#$DC' '#$D7#$E8#$C3#$D1#$A2#$D1
    + #$E5' '#$D7#$DF#$D6#$E8#$BD#$DB#$A2#$B8#$A2#$BF#$DB'.'#$19#$C9#$DA#$CF#$E8
    + #$CC#$DA#$BD#$E8' '#$D4#$DB#$C9#$D1#$CC#$E2#$A2#$C4#$DB' ('#$D1#$E5#$C8
    + #$A2' >'#$CC#$E4#$C4#$BD#$DB' '#$D8#$DA#$CF#$E8#$BF#$E8' '#$BF#$DB#$D7#$E8
    + #$B3#$E8#$E8,
    #$C8#$E2' '#$B4#$DA#$D2#$DC' '#$D7#$E8#$C3#$D1#$A2' '#$D1#$E1#$C4#$DD': '#$A4
    + #$C5#$DD#$C6#$DA#$C2#$C6' '#$D7#$E8#$C3#$DA#$C8#$C6' '#$D4#$DA#$BF#$A2#$BF
    + #$DB'.'#$14' CD-ROM '#$D1#$E5' '#$B3#$C6#$CA#$BF#$D1#$E1#$C4#$DD'.,'#$CA
    + #$DE#$BD#$E8' '#$C8#$E8#$CF#$DA#$A2#$C2#$A2' ('#$BF#$DB#$D7#$E8#$B3#$E8
    + ' '#$C8#$E8#$CF#$DA#$CF#$A2#$CB#$A2') '#$B8#$DA#$D1#$DA' '#$B8#$DB#$C6#$E8
    + #$C6#$C4#$DB'.'#$09' '#$B8#$C4#$D4#$D1#$E1#$CC#$DD'.'#$0E#$C6#$B3#$D1#$DD
    + ' '#$B8#$E1#$CD#$D1#$E1#$CC#$DD': #'#$BF#$DB#$D7#$E8#$B3#$E8' '#$C6#$DB
    + #$A2#$BF#$DB#$A2#$C4#$DB' '#$D1#$E1#$C4#$DA' '#$CF#$DA#$CD#$BF#$A2' '#$C6
    + #$DB#$D6#$E1#$C5#$A2': '#$13'CONFIG.SYS '#$CF#$DA#$CD#$D1#$E1#$CC#$DD'.'#$13
    + #$BF#$DB#$D7#$E8#$B3#$E8' '#$CA#$DE#$BD#$E8' '#$C8#$E8#$CF#$DA#$A2#$C2#$A2
    + #$85#$D4#$DB#$D1#$DD#$D4#$D1#$DD' '#$B8#$DE#$BF#$BD#$DA#$C6#$DB#$B3#$DB
    + ' '#$AB#$A2#$C8#$DB#$B3' '#$B8#$DB#$D8#$E8#$C6#$A2' '#$D1#$E1#$C4#$DA' '#$D5
    + #$DC#$CF#$E8#$D6#$DB#$B3' ',
    #$AB#$A2#$B8#$DD#$B3#$E5#$A2#$BF#$DB'; '#$CA#$DA#$C1#$DA#$D1' '#$B3#$E8
    + #$D6#$E1#$C2#$E8#$CF#$DA#$D1#$DD' '#$CA#$DA#$C1#$A2' '#$B3#$DC#$D1#$C2#$E5
    + ' '#$CC#$DA#$CF#$C2#$DA#$CD#$DB'. '#$CB#$DA#$D6' CONFIG.SYS '#$D1#$E5' SET LANGUAGE= '#$A4
    + #$D4#$DD#$C2#$DD#$A2#$C4#$DB'.'#$83'OS/2-0 '#$C8#$E8#$CF#$DA#$C3#$CC#$DB
    + #$B3' HPFS '#$D4#$DB#$CB#$BA#$C6' (07h) '#$C8#$E2' '#$D7#$E8#$C3#$DA#$C8
    + #$DB#$A2#$B8#$CA#$BF#$DD#$C2#$DD#$A2#$C4#$DB'. '#$BF#$DB#$D7#$E8#$B3#$E8
    + ' '#$CC#$E4#$C4#$BD#$DB' 4 MB '#$CA#$DE#$BD#$E8' '#$C8#$E8#$CF#$DA#$A2#$C2
    + #$DA#$C6#$DB#$B3#$DB' '#$B4#$DA#$D2#$DC#$B5#$DA' '#$A8#$A2#$BD#$DA#$CD#$DB
    + ' (OS2LDR, OS2KRNL, HPFS.IFS).'#$A4#$A4#$C8#$E8#$CF#$CC#$E1#$CD#$A2' HPFS, OS/2 '#$C9
    + #$E2#$D1#$E8' '#$D4#$E8#$CD#$D4#$D7#$E8#$C3,
    '. NTFS '#$C2#$E5' Windows, Linux '#$C2#$E5' '#$C9#$E2#$D2#$E8#$D1#$DD' '#$C8
    + #$A2#$B8#$DD#$B3#$E5#$D4#$BF#$A2' '#$D7#$DD#$D1#$CB#$A2'; OS/2-0 '#$CF#$E0
    + #$A2#$BF#$DB#$A2#$BD#$DB' '#$C6#$DD#$A2#$BF#$DC' '#$C8#$E8#$CF#$DA#$CF#$A2
    + #$CB#$CC#$D4#$DD#$C2#$DD#$A2#$C4#$DB'. '#$C9#$DA#$CF#$E8#$CC#$DA#$BD#$E8
    + ' '#$D4#$C4#$E8#$C4#$DD': '#$C9#$E2#$D2#$E8#$D1#$DD' '#$A8#$A2#$B8#$DB' '#$CC
    + #$D2#$E8#$D1#$DC' '#$D7#$E8#$C3#$DA#$C8#$C6'.!'#$CC#$E6#$D7#$E8' '#$D1#$E1
    + #$C4#$DA' Tab, Enter '#$B3#$DC#$D1#$DD' '#$D4#$DA#$BF#$A2#$BF#$DB'.8'#$D7
    + #$E8#$C3#$DA#$C8#$C6' '#$C6#$DD#$A2#$BF#$DB' '#$C6#$DB#$D6#$E8#$B3#$E8#$CF
    + #$CC#$DB#$A2#$B8#$DB' '#$B3#$A2#$C8#$E8#$CD#$DE#$BD#$CF#$E8' '#$CC#$D2#$E8
    + #$D1#$DC' '#$C8#$E8#$CF#$DA#$CF#$A2#$CB#$DB#$A2#$B8#$DA#$D1#$DA'?.'#$D4
    + #$DB#$CB#$BA#$C6' '#$C9#$DA#$CF#$E8#$CC#$DA#$BD#$E8' '#$B8#$E1#$CD#$DA#$D1
    + #$DA'? '#$C4#$DA#$C6#$DB' '#$BF#$E1,
    #$BD#$DA' '#$A4#$A2#$C2#$DA' '#$C8#$E5#$C2#$DD#$A2#$C4#$DB'.!'#$C9#$DA#$CF
    + #$E8#$CC#$DA#$BD#$E8' '#$A4#$D4#$DD#$C2#$E5#$A2#$C4#$DB', '#$D4#$E1#$B8
    + #$DB' '#$A8#$A2#$BF#$A2#$BF#$DB'...'#$06#$BB#$C3#$D0#$E0#$B7#$C8#$09#$E1
    + #$BB#$E9#$B9#$BE#$D4#$C1#$BE#$EC#$04#$C0#$D2#$C9#$D2#$05#$E0#$C1#$D2#$CA
    + #$EC#$16#$A1#$D2#$C3#$C3#$CD#$A7#$C3#$D1#$BA#$CD#$D8#$BB#$A1#$C3#$B3#$EC
    + #$CD#$B9#$D8#$A1#$C3#$C1#$09#$A8#$CD#$C0#$D2#$BE#$CB#$C5#$D1#$A1#$08#$A8
    + #$CD#$C0#$D2#$BE#$C3#$CD#$A7#$17#$A1#$D2#$C3#$A8#$D1#$B4#$A1#$D2#$C3#$BE
    + #$C5#$D1#$A7#$A7#$D2#$B9#$A2#$D1#$E9#$B9#$CA#$D9#$A7#$10#$A1#$D2#$C3#$C3
    + #$CD#$A7#$C3#$D1#$BA' PCMCIA'#$10#$A1#$D2#$C3#$C3#$CD#$A7#$C3#$D1#$BA' CD-ROM'#$0C
    + #$E0#$A4#$C3#$D7#$E8#$CD#$A7#$BE#$D4#$C1#$BE#$EC#$1B#$A1#$D2#$C3#$C3#$CD
    + #$A7#$C3#$D1#$BA#$CD#$D8#$BB#$A1#$C3#$B3#$EC#$C1#$D1#$C5#$B5#$D4#$C1#$D5
    + #$E0#$B4#$D5#$C2#$18#$A1#$D2#$C3#$C3#$CD#$A7#$C3#$D1#$BA#$CD#$D0#$E1#$B4
    + #$BB#$E0#$B5#$CD#$C3#$EC' SCSI'#$16#$E4#$C1#$E8#$E4#$B4#$E9#$B5#$D4#$B4,
    #$B5#$D1#$E9#$A7#$A1#$D2#$C3#$C3#$CD#$A7#$C3#$D1#$BA#$16#$CD#$D8#$BB#$A1
    + #$C3#$B3#$EC#$AA#$D5#$E9#$B5#$D3#$E1#$CB#$B9#$E8#$A7' PS/2'#$0A#$E4#$C1
    + #$E8#$C1#$D5#$E0#$C1#$D2#$CA#$EC#$02#$CA#$D5#$05#$E4#$C1#$E8#$C1#$D5#$14
    + #$B5#$D4#$B4#$B5#$D1#$E9#$A7#$A1#$D2#$C3#$C3#$CD#$A7#$C3#$D1#$BA#$E1#$C5
    + #$E9#$C7#$05#$CD#$D7#$E8#$B9#$E6#$1D#$E4#$C1#$E8#$C1#$D5#$E0#$A4#$C3#$D7
    + #$E8#$CD#$A7#$BE#$D4#$C1#$BE#$EC#$B7#$D5#$E8#$E0#$AA#$D7#$E8#$CD#$C1#$B5
    + #$E8#$CD#$0F#$B5#$C3#$C7#$A8#$CB#$D2#$CD#$D1#$B5#$E2#$B9#$C1#$D1#$B5#$D4
    + #$11#$A1#$D2#$C3#$B5#$D4#$B4#$B5#$D1#$E9#$A7' OS/2-0'#$08#$C2#$E9#$CD#$B9
    + #$A1#$C5#$D1#$BA#$07#$C7#$D4#$B8#$D5#$E3#$AA#$E9#$08#$CA#$E8#$C7#$B9#$A2
    + #$C2#$D2#$C2#$0B#$BE#$D7#$E9#$B9#$B7#$D5#$E8#$C7#$E8#$D2#$A7#$06#$BA#$D9
    + #$B5#$E4#$B4#$E9#$06#$C2#$A1#$E0#$C5#$D4#$A1#$0C#$C2#$D4#$B9#$B4#$D5#$B5
    + #$E9#$CD#$B9#$C3#$D1#$BA#$0F#$A1#$D2#$C3#$A1#$D3#$CB#$B9#$B4#$A4#$E8#$D2
    + #$C3#$D0#$BA#$BA#$1A#$A1#$D2#$C3#$E1#$BA#$E8#$A7#$BE#$D2#$C3#$EC#$B5#$D4
    + #$AA#$D1#$B9#$CE#$D2#$C3#$EC#$B4#$B4#$D4#$CA#$A1,
    #$EC#$0A#$A1#$D2#$C3#$BF#$CD#$C3#$EC#$E1#$C1#$B5#$12#$A1#$D2#$C3#$E0#$C5
    + #$D7#$CD#$A1#$CA#$E8#$C7#$B9#$BB#$C3#$D0#$A1#$CD#$BA#$0E#$A1#$D2#$C3#$B6
    + #$E8#$D2#$C2#$E2#$CD#$B9#$E1#$BF#$E9#$C1#$16#$A1#$D2#$C3#$B5#$D4#$B4#$B5
    + #$D1#$E9#$A7#$E0#$CA#$C3#$E7#$A8#$CA#$C1#$BA#$D9#$C3#$B3#$EC#$11#$A1#$D2
    + #$C3#$B5#$D4#$B4#$B5#$D1#$E9#$A7#$E1#$BA#$BA#$A7#$E8#$D2#$C2#$11#$A1#$D2
    + #$C3#$B5#$D4#$B4#$B5#$D1#$E9#$A7#$A2#$D1#$E9#$B9#$CA#$D9#$A7#$03#$CD#$CD
    + #$A1#$05#$CA#$C3#$E9#$D2#$A7#$02#$C5#$BA#$17#$B5#$D4#$B4#$B5#$D1#$E9#$A7
    + #$C5#$A7#$E3#$B9#$BE#$D2#$C3#$EC#$B5#$D4#$AA#$D1#$B9#$B9#$D5#$E9#$0A#$B4
    + #$D4#$CA#$A1#$EC#$B6#$D1#$B4#$E4#$BB'%HPFS - '#$C3#$D0#$BA#$BA#$E1#$BF#$E9
    + #$C1#$BB#$C3#$D0#$CA#$D4#$B7#$B8#$D4#$C0#$D2#$BE#$CA#$D9#$A7' ('#$E1#$B9
    + #$D0#$B9#$D3').NTFS - '#$E3#$AA#$E9#$C3#$E8#$C7#$C1#$A1#$D1#$BA' Windows '#$E1
    + #$C5#$D0' Linux (NTFS.IFS)6FAT32 - '#$CD#$E8#$D2#$B9#$E4#$B4#$E9,
    #$B7#$D8#$A1#$B7#$D5#$E8': DOS, Windows, Linux (FAT32.IFS)1'#$E4#$C1#$E8
    + #$BF#$CD#$C3#$EC#$E1#$C1#$B5': '#$E0#$A1#$E7#$BA#$E1#$BF#$E9#$C1#$B7#$D5
    + #$E8#$C1#$D5#$CD#$C2#$D9#$E8' (HPFS, NTFS, FAT32)'#$07#$BF#$CD#$C3#$EC#$E1
    + #$C1#$B5'$'#$C3#$D0#$BA#$BA#$BE#$D7#$E9#$B9#$B0#$D2#$B9' '#$E1#$C5#$D0' Presentation Manager)'#$E0
    + #$B4#$CA#$A1#$EC#$B7#$E7#$CD#$BB' (Workplace Shell) '#$E1#$C5#$D0' LaunchPad-'#$E2
    + #$BB#$C3#$E1#$A1#$C3#$C1#$CD#$C3#$C3#$B6#$BB#$C3#$D0#$E2#$C2#$AA#$B9#$EC
    + ' (ATTRIB, XCOPY, EDLIN...)'#$1F#$E2#$BB#$C3#$E1#$A1#$C3#$C1#$B7#$B4#$CA
    + #$CD#$BA#$E4#$C5#$BA#$C3#$D2#$C3#$D5' (TEST*.EXE)',
    #$1F#$B4#$D4#$CA#$A1#$EC#$E0#$CA#$C1#$D7#$CD#$B9#$E3#$B9#$CB#$B9#$E8#$C7
    + #$C2#$A4#$C7#$D2#$C1#$A8#$D3' (4 MB)A'#$E0#$A1#$C1#$E1#$C5#$D0#$A4#$C7#$D2
    + #$C1#$BA#$D1#$B9#$E0#$B7#$D4#$A7' (Klondike, '#$CB#$C1#$D2#$A1#$C3#$D8#$A1
    + ', Astromancie, Onirologie...)@'#$C1#$D1#$C5#$B5#$D4#$C1#$D5#$E0#$B4#$D5
    + #$C2' ('#$E0#$CA#$D5#$C2#$A7#$B4#$D4#$A8#$D4#$B7#$D1#$C5', '#$E0#$A4#$C3
    + #$D7#$E8#$CD#$A7#$E0#$C5#$E8#$B9' MP3, Notator, '#$A1#$D2#$C3#$EC#$B4#$E0
    + #$CA#$D5#$C2#$A7')F'#$E0#$A4#$C3#$D7#$CD#$A2#$E8#$D2#$C2' TCP/IP (PRO/1000, PCnet ; Outlink, '#$E4
    + #$B4#$C3#$BF#$EC#$E0#$A4#$C3#$D7#$CD#$A2#$E8#$D2#$C2' SMB, PING)'#$07#$B5
    + #$D4#$B4#$B5#$D1#$E9#$A7#$0D#$E0#$C3#$D4#$E8#$C1#$C3#$D0#$BA#$BA#$E3#$CB,
    #$C1#$E8#$16#$C2#$D4#$B9#$B4#$D5#$B5#$E9#$CD#$B9#$C3#$D1#$BA#$CA#$D9#$E8
    + ' OS/2-0s'#$E2#$BB#$C3#$E1#$A1#$C3#$C1#$B9#$D5#$E9#$B5#$D4#$B4#$B5#$D1#$E9
    + #$A7' OS/2-0 '#$C5#$A7#$E3#$B9#$CE#$D2#$C3#$EC#$B4#$B4#$D4#$CA#$A1#$EC#$A2
    + #$CD#$A7#$A4#$CD#$C1#$BE#$D4#$C7#$E0#$B5#$CD#$C3#$EC' '#$A8#$D2#$A1#$B9
    + #$D1#$E9#$B9' OS/2-0 '#$A8#$D0#$E0#$C3#$D4#$E8#$C1#$B7#$D3#$A7#$D2#$B9#$A8
    + #$D2#$A1#$CE#$D2#$C3#$EC#$B4#$B4#$D4#$CA#$A1#$EC' '#$E2#$B4#$C2#$E4#$C1
    + #$E8#$B5#$E9#$CD#$A7#$E3#$AA#$E9' CD-ROM'#$BB#$A1#$D2#$C3#$B5#$D4#$B4#$B5
    + #$D1#$E9#$A7#$E1#$BA#$BA#$A7#$E8#$D2#$C2': OS/2-0 '#$E3#$AA#$E9#$CE#$D2
    + #$C3#$EC#$B4#$B4#$D4#$CA#$A1#$EC#$B5#$D1#$C7#$E1#$C3#$A1' ('#$BE#$D2#$C3
    + #$EC#$B5#$D4#$AA#$D1#$B9' HPFS '#$B7#$D5#$E8#$C1#$D5#$CD#$C2#$D9#$E8' '#$CB
    + #$C3#$D7#$CD#$BE#$D7#$E9#$B9#$B7#$D5#$E8#$C7#$E8#$D2#$A7#$B7#$D1#$E9#$A7
    + #$CB#$C1#$B4') '#$E1#$C5#$D0#$B5#$D1#$C7#$E0#$C5#$D7#$CD#$A1#$E0#$C3#$D4
    + #$E8#$C1,
    #$B5#$E9#$B9' '#$A1#$D2#$C3#$B5#$D4#$B4#$B5#$D1#$E9#$A7#$A2#$D1#$E9#$B9
    + #$CA#$D9#$A7': '#$A4#$D8#$B3#$E1#$BA#$E8#$A7#$BE#$D2#$C3#$EC#$B5#$D4#$AA
    + #$D1#$B9#$E0#$CD#$A7' '#$E1#$C5#$D0#$E0#$C5#$D7#$CD#$A1#$A1#$D2#$C3#$BF
    + #$CD#$C3#$EC#$E1#$C1#$B5' '#$A1#$D1#$BA#$CA#$E8#$C7#$B9#$BB#$C3#$D0#$A1
    + #$CD#$BA#$1D#$E4#$C1#$E8#$BE#$BA#$CE#$D2#$C3#$EC#$B4#$B4#$D4#$CA#$A1#$EC
    + ' IDE '#$CB#$C3#$D7#$CD' SATAf'#$B6#$E9#$D2#$B5#$D1#$C7#$E0#$C5#$D7#$CD
    + #$A1#$CE#$D2#$C3#$EC#$B4#$E1#$C7#$C3#$EC' '#$E1#$C5#$D0#$BB#$C3#$D0#$E0
    + #$B7#$C8#$B4#$E9#$D2#$B9#$C5#$E8#$D2#$A7#$B6#$D9#$A1#$B5#$E9#$CD#$A7' '#$E3
    + #$CB#$E9#$E0#$C5#$D7#$CD#$A1' OK '#$CB#$D2#$A1#$B5#$E9#$CD#$A7#$A1#$D2#$C3
    + #$E0#$BB#$C5#$D5#$E8#$C2#$B9#$B5#$D1#$C7#$E0#$C5#$D7#$CD#$A1' '#$E3#$CB
    + #$E9#$E0#$C5#$D7#$CD#$A1#$E4#$CD#$A4#$CD#$B9#$A2#$E9#$D2#$A7#$E6#$11#$A1
    + #$D2#$C3#$B5#$D1#$E9#$A7#$A4#$E8#$D2#$C0#$D9#$C1#$D4#$C0#$D2#$A4#$04#$C3
    + #$D0#$BA#$BA#$1D#$CD#$D8#$BB#$A1#$C3#$B3#$EC#$B7#$D5#$E8#$B5#$D4#$B4#$B5
    + #$D1#$E9#$A7#$CD#$C2#$D9#$E8#$E3,
    #$B9#$A2#$B3#$D0#$B9#$D5#$E9't'#$E0#$C5#$D7#$CD#$A1#$BE#$D2#$C3#$EC#$B5
    + #$D4#$AA#$D1#$B9#$B7#$D5#$E8#$A8#$D0#$B5#$D4#$B4#$B5#$D1#$E9#$A7' OS/2-0 '#$CB
    + #$D2#$A1#$B5#$E9#$CD#$A7#$A1#$D2#$C3#$CA#$C3#$E9#$D2#$A7#$BE#$D2#$C3#$EC
    + #$B5#$D4#$AA#$D1#$B9' HPFS '#$E3#$CB#$E9#$E0#$C5#$D7#$CD#$A1#$BE#$D7#$E9
    + #$B9#$B7#$D5#$E8#$C7#$E8#$D2#$A7' '#$BE#$D4#$C1#$BE#$EC#$A2#$B9#$D2#$B4
    + #$E0#$BB#$E7#$B9' MB '#$E1#$C5#$E9#$C7#$E0#$C5#$D7#$CD#$A1' '#$CA#$C3#$E9
    + #$D2#$A7#$1D#$E4#$C1#$E8#$C1#$D5#$CE#$D2#$C3#$EC#$B4#$B4#$D4#$CA#$A1#$EC
    + ' IDE '#$CB#$C3#$D7#$CD' SATA'#$06#$B4#$D4#$CA#$A1#$EC' '#$1F#$BE#$D2#$C3
    + #$EC#$B5#$D4#$AA#$D1#$B9' / '#$AA#$B9#$D4#$B4' / '#$E4#$B4#$C3#$BF#$EC' / '#$A2
    + #$B9#$D2#$B4#$0A#$A2#$B9#$D2#$B4' (MB):'#$13#$BE#$D2#$C3#$EC#$B5#$D4#$AA
    + #$D1#$B9#$B7#$D5#$E8#$E0#$C5#$D7#$CD#$A1': '#$06#$B4#$D4#$CA#$A1#$EC' '#$09
    + #$C3#$D0#$BA#$BA#$E1#$BF#$E9#$C1':'#$0E#$BB#$E9#$D2#$C2#$AA#$D7#$E8#$CD
    + #$E4#$B4#$C3#$BF,
    #$EC':0'#$A4#$D3#$E0#$B5#$D7#$CD#$B9': '#$A1#$D2#$C3#$BF#$CD#$C3#$EC#$E1
    + #$C1#$B5' '#$A8#$D0#$C5#$BA#$A2#$E9#$CD#$C1#$D9#$C5#$B7#$D1#$E9#$A7#$CB
    + #$C1#$B4#$E3#$B9#$BE#$D2#$C3#$EC#$B5#$D4#$AA#$D1#$B9'0'#$E0#$C5#$D7#$CD
    + #$A1#$CA#$E8#$C7#$B9#$BB#$C3#$D0#$A1#$CD#$BA#$A2#$CD#$A7' OS/2-0 '#$B7#$D5
    + #$E8#$A8#$D0#$B5#$D4#$B4#$B5#$D1#$E9#$A7#$C5#$A7#$E3#$B9#$E4#$B4#$C3#$BF
    + #$EC' '#$13#$BE#$D7#$E9#$B9#$B7#$D5#$E8#$B7#$D5#$E8#$B5#$E9#$CD#$A7#$E3
    + #$AA#$E9': '#$0E#$BE#$D7#$E9#$B9#$B7#$D5#$E8#$B7#$D5#$E8#$C1#$D5': '#$1C
    + #$A1#$D3#$C5#$D1#$A7#$B6#$E8#$D2#$C2#$E2#$CD#$B9#$E1#$BF#$E9#$C1#$C5#$A7
    + #$CE#$D2#$C3#$EC#$B4#$B4#$D4#$CA#$A1#$EC#$10#$E2#$BB#$C3#$B4#$C3#$CD#$CA
    + #$D1#$A1#$A4#$C3#$D9#$E8'...'#$0D#$E1#$BF#$E9#$C1#$BB#$D1#$A8#$A8#$D8#$BA
    + #$D1#$B9':'#$11#$A1#$D2#$C3#$B5#$D4#$B4#$B5#$D1#$E9#$A7#$C5#$E9#$C1#$E0
    + #$CB#$C5#$C7#$1E#$A1#$D2#$C3#$B5#$D4#$B4#$B5#$D1#$E9#$A7' OS/2-0 '#$E0#$CA
    + #$C3#$E7#$A8#$CA#$C1#$BA#$D9#$C3#$B3#$EC#$10' '#$E1#$BF#$E9#$C1#$B7#$D5
    + #$E8#$A4,
    #$D1#$B4#$C5#$CD#$A1' (9'#$CE#$D2#$C3#$EC#$B4#$B4#$D4#$CA#$A1#$EC#$A8#$D0
    + #$E0#$C3#$D4#$E8#$C1' OS/2-0 '#$E1#$C5#$E9#$C7': '#$BE#$D2#$C3#$EC#$B5#$D4
    + #$AA#$D1#$B9' % '#$A8#$D0#$E0#$BB#$E7#$B9#$E4#$B4#$C3#$BF#$EC' C:l'#$B9
    + #$D3' CD-ROM '#$CD#$CD#$A1#$A8#$D2#$A1#$E4#$B4#$C3#$BF#$EC' '#$E1#$C5#$E9
    + #$C7#$E0#$C5#$D7#$CD#$A1' '#$E0#$C3#$D4#$E8#$C1#$C3#$D0#$BA#$BA#$E3#$CB
    + #$C1#$E8' '#$C0#$D2#$C9#$D2' (%) '#$E1#$C5#$D0#$A1#$D2#$C3#$B5#$D1#$E9#$A7
    + #$A4#$E8#$D2#$CD#$D7#$E8#$B9#$E6' '#$E0#$BB#$C5#$D5#$E8#$C2#$B9#$E4#$B4
    + #$E9#$C0#$D2#$C2#$CB#$C5#$D1#$A7' '#$E3#$B9#$A1#$D2#$C3#$B5#$D1#$E9#$A7
    + #$A4#$E8#$D2#$C3#$D0#$BA#$BA#$16#$B5#$D2#$C3#$D2#$A7#$BE#$D2#$C3#$EC#$B5
    + #$D4#$AA#$D1#$B9#$E0#$B5#$E7#$C1#$E1#$C5#$E9#$C7#$1E#$BE#$D2#$C3#$EC#$B5
    + #$D4#$AA#$D1#$B9#$B5#$E9#$CD#$A7#$C1#$D5#$CD#$C2#$E8#$D2#$A7#$B9#$E9#$CD
    + #$C2' 16 MB'#$1D#$E0#$A1#$D4#$B4#$A2#$E9#$CD#$BC#$D4#$B4#$BE#$C5#$D2#$B4
    + #$E3#$B9#$A1#$D2#$C3#$E0#$A2#$D5#$C2#$B9#$B4,
    #$D4#$CA#$A1#$EC#$14#$E0#$C5#$D7#$CD#$A1#$BE#$D7#$E9#$B9#$B7#$D5#$E8#$C7
    + #$E8#$D2#$A7#$A1#$E8#$CD#$B9#$0C#$C5#$BA#$BE#$D2#$C3#$EC#$B5#$D4#$AA#$D1
    + #$B9' '#$1B#$A2#$E9#$CD#$C1#$D9#$C5#$B7#$D1#$E9#$A7#$CB#$C1#$B4#$E3#$B9
    + #$B9#$D1#$E9#$B9#$A8#$D0#$CA#$D9#$AD#$CB#$D2#$C2'M'#$B5#$E9#$B9#$B4#$D4
    + #$CA#$A1#$EC#$B5#$E9#$CD#$A7#$C7#$E8#$D2#$A7' (2 MB) '#$CA#$D3#$CB#$C3#$D1
    + #$BA#$BE#$D7#$E9#$B9#$B7#$D5#$E8#$BA#$D9#$B5#$A2#$CD#$A7' OS/2-0: '#$C5
    + #$BA' '#$E1#$C5#$E9#$C7#$CA#$C3#$E9#$D2#$A7#$BE#$D2#$C3#$EC#$B5#$D4#$AA
    + #$D1#$B9#$E3#$CB#$C1#$E8'0'#$E0#$C5#$D7#$CD#$A1#$BE#$D2#$C3#$EC#$B5#$D4
    + #$AA#$D1#$B9' HPFS (07h) '#$CB#$C3#$D7#$CD#$CA#$C3#$E9#$D2#$A7#$E3#$B9#$BE
    + #$D7#$E9#$B9#$B7#$D5#$E8#$C7#$E8#$D2#$A7#$1E#$A1#$D2#$C3#$BF#$CD#$C3#$EC
    + #$E1#$C1#$B5#$C5#$E9#$C1#$E0#$CB#$C5#$C7' ('#$A2#$E9#$CD#$BC#$D4#$B4#$BE
    + #$C5#$D2#$B4' 6'#$CE#$D2#$C3#$EC#$B4#$B4#$D4#$CA#$A1#$EC#$B5#$D1#$C7#$E1
    + #$C3#$A1#$E4#$C1#$E8#$C1#$D5#$BE#$D7#$E9#$B9#$B7#$D5#$E8#$C7,
    #$E8#$D2#$A7': '#$E3#$AA#$E9#$A1#$D2#$C3#$B5#$D4#$B4#$B5#$D1#$E9#$A7#$A2
    + #$D1#$E9#$B9#$CA#$D9#$A7#$0F' '#$E4#$C1#$E8#$BE#$BA#$E3#$B9' CD-ROM '#$BE
    + #$D7#$E9#$B9#$B7#$D5#$E8#$BA#$D9#$B5' ('#$B5#$E9#$B9#$B4#$D4#$CA#$A1#$EC
    + ') '#$E0#$C5#$E7#$A1#$E0#$A1#$D4#$B9#$E4#$BB#$0B' '#$CD#$E8#$D2#$B9#$E4
    + #$C1#$E8#$E4#$B4#$E9#$0E#$A4#$D1#$B4#$C5#$CD#$A1#$E4#$C1#$E8#$E4#$B4#$E9
    + ': '#$1F#$B4#$D4#$CA#$A1#$EC#$E0#$B5#$E7#$C1' '#$CB#$C3#$D7#$CD#$BB#$E9
    + #$CD#$A7#$A1#$D1#$B9#$A1#$D2#$C3#$E0#$A2#$D5#$C2#$B9': '#$17#$E0#$A2#$D5
    + #$C2#$B9' CONFIG.SYS '#$E4#$C1#$E8#$E4#$B4#$E9#$12#$BE#$D7#$E9#$B9#$B7#$D5
    + #$E8#$BA#$D9#$B5#$A2#$CD#$A7#$B4#$D4#$CA#$A1#$EC'{'#$E0#$C5#$D7#$CD#$A1
    + #$E4#$CD#$A4#$CD#$B9' '#$CB#$C3#$D7#$CD#$AA#$D7#$E8#$CD#$A2#$CD#$A7#$B5
    + #$D1#$C7#$E0#$C5#$D7#$CD#$A1' '#$E0#$BE#$D7#$E8#$CD#$B4#$D9#$A4#$E8#$D2
    + ' '#$AA#$E8#$CD#$A7#$B7#$D5#$E8#$C1#$D5#$C5#$D9#$A1#$C8#$C3' '#$E0#$BB#$C5
    + #$D5#$E8#$C2#$B9#$E4#$B4#$E9#$B4#$E9#$C7#$C2#$E1#$BB#$E9#$B9#$C5#$D9,
    #$A1#$C8#$C3' '#$C0#$D2#$C9#$D2#$A8#$D0#$E0#$BB#$E7#$B9' SET LANGUAGE= '#$E3
    + #$B9#$E1#$BF#$E9#$C1' CONFIG.SYStOS/2-0 '#$B5#$D4#$B4#$B5#$D1#$E9#$A7#$C5
    + #$A7#$E3#$B9#$BE#$D2#$C3#$EC#$B5#$D4#$AA#$D1#$B9' HPFS '#$CB#$C5#$D1#$A1
    + ' (07h) 4 MB '#$E1#$C3#$A1#$A2#$CD#$A7#$B4#$D4#$CA#$A1#$EC' '#$E0#$C7#$E9
    + #$B9#$C7#$E8#$D2#$A7#$E4#$C7#$E9#$CA#$D3#$CB#$C3#$D1#$BA#$BE#$D7#$E9#$B9
    + #$B7#$D5#$E8#$BA#$D9#$B5' (OS2LDR, OS2KRNL, HPFS.IFS)'#$9F#$A4#$E8#$D2#$E0
    + #$C3#$D4#$E8#$C1#$B5#$E9#$B9#$A4#$D7#$CD' HPFS '#$C3#$D0#$BA#$BA#$E1#$BF
    + #$E9#$C1#$A2#$CD#$A7' OS/2 '#$CA#$E8#$C7#$B9' NTFS '#$AA#$E8#$C7#$C2#$E3
    + #$CB#$E9#$E3#$AA#$E9#$E1#$BF#$E9#$C1#$C3#$E8#$C7#$C1#$A1#$D1#$BA' Windows '#$E1
    + #$C5#$D0' Linux '#$E4#$B4#$E9,
    #$A7#$E8#$D2#$C2' OS/2-0 '#$E0#$C3#$D4#$E8#$C1#$A8#$D2#$A1#$B7#$D1#$E9#$A7
    + #$CA#$CD#$A7#$E4#$B4#$E9' '#$E4#$C1#$E8#$BF#$CD#$C3#$EC#$E1#$C1#$B5': '#$B5
    + #$D4#$B4#$B5#$D1#$E9#$A7#$E3#$CB#$C1#$E8' '#$E2#$B4#$C2#$E0#$A1#$E7#$BA
    + #$E1#$BF#$E9#$C1#$E4#$C7#$E9#$1F#$E3#$AA#$E9#$E0#$C1#$D2#$CA#$EC' '#$CB
    + #$C3#$D7#$CD#$E1#$BB#$E9#$B9' Tab '#$E1#$C5#$D0' Enter0'#$CD#$CD#$A1#$A8
    + #$D2#$A1#$A1#$D2#$C3#$B5#$D4#$B4#$B5#$D1#$E9#$A7' '#$E1#$C5#$D0#$E0#$C3
    + #$D4#$E8#$C1#$A4#$CD#$C1#$BE#$D4#$C7#$E0#$B5#$CD#$C3#$EC#$E3#$CB#$C1#$E8
    + #$CB#$C3#$D7#$CD#$E4#$C1#$E8'?4'#$BF#$CD#$C3#$EC#$E1#$C1#$B5#$BE#$D2#$C3
    + #$EC#$B5#$D4#$AA#$D1#$B9#$CB#$C3#$D7#$CD#$E4#$C1#$E8'? '#$A2#$E9#$CD#$C1
    + #$D9#$C5#$B7#$D1#$E9#$A7#$CB#$C1#$B4#$E3#$B9#$B9#$D1#$E9#$B9#$A8#$D0#$CA
    + #$D9#$AD#$CB#$D2#$C2#$1D#$A1#$D3#$C5#$D1#$A7#$BF#$CD#$C3#$EC#$E1#$C1#$B5
    + ' '#$E2#$BB#$C3#$B4#$C3#$CD#$CA#$D1#$A1#$A4#$C3#$D9#$E8'...'#$04#$9A'lke'#$06
    + 'Klavye'#$03'Dil'#$04'Fare',
    #$12'Seri ayg'#$8D't deste'#$A7'i'#$0E'Birincil ekran'#$0D#$98'kincil ekran'#$15
    + 'Geli'#$9F'mi'#$9F' g'#$81#$87' y'#$94'netimi'#$0E'PCMCIA deste'#$A7'i'#$0E
    + 'CD-ROM deste'#$A7'i'#$06'Yaz'#$8D'c'#$8D#$1A#$80'oklu ortam ayg'#$8D't'#$8D
    + ' deste'#$A7'i'#$19'SCSI ba'#$A7'da'#$9F't'#$8D'r'#$8D'c'#$8D' deste'#$A7
    + 'i'#$13'Destek kurulu de'#$A7'il'#$16'PS/2 i'#$9F'aretleme ayg'#$8D't'#$8D
    + #$08'Fare yok'#$06'renkli'#$03'Yok'#$0D'Destek kurulu'#$05'Di'#$A7'er'#$10
    + 'Ba'#$A7'l'#$8D' yaz'#$8D,
    'c'#$8D' yok'#$11'Otomatik alg'#$8D'lama'#$0F'OS/2-0 Kurulumu'#$04'Geri'#$06
    + 'Yard'#$8D'm'#$0D'Geni'#$9F'letilmi'#$9F#$08'Bo'#$9F' alan'#$0E#$94'ny'#$81
    + 'klenebilir'#$05#$98'ptal'#$0C'Ho'#$9F' geldiniz'#$15'Sistem yap'#$8D'land'#$8D
    + 'rmas'#$8D#$15'Sabit diski b'#$94'l'#$81'mleme'#$0D'Bi'#$87'imlendirme'#$0E
    + 'Bile'#$9F'en se'#$87'imi'#$0E'Dosya aktar'#$8D'm'#$8D#$12'Kurulum tamamland'#$8D
    + #$0D'Kolay kurulum'#$10'Geli'#$9F'mi'#$9F' kurulum'#$05#$80#$8D'k'#$8D#$9F
    + #$07,
    'Olu'#$9F'tur'#$03'Sil'#$0D'Bu b'#$94'l'#$81'me kur'#$0C'Sonraki disk3HPFS - y'#$81
    + 'ksek performansl'#$8D' dosya sistemi ('#$94'nerilen)1NTFS - Windows ve Linux ile payla'#$9F
    + #$8D'l'#$8D'r (NTFS.IFS)9FAT32 - her yerde okunur: DOS, Windows, Linux (FAT32.IFS):Bi'#$87
    + 'imlendirme: var olan dosyalar'#$8D' koru (HPFS, NTFS, FAT',
    '32)'#$0B'Bi'#$87'imlendir$Temel sistem ve Presentation Manager'#39'Masa'#$81
    + 'st'#$81' (Workplace Shell) ve LaunchPad-Yard'#$8D'mc'#$8D' programlar (ATTRIB, XCOPY, EDLIN...)'#39
    + 'Kitapl'#$8D'k s'#$8D'nama programlar'#$8D' (TEST*.EXE)'#$1A'Bellekte sanal disk (4 MB)BOyunlar ve e'#$A7
    + 'lence (Klondike, Satran'#$87', Astromanc',
    'ie, Onirologie...);'#$80'oklu ortam (Say'#$8D'sal ses, MP3 '#$87'alar, Notator, ses kartlar'#$8D
    + ')?TCP/IP a'#$A7#$8D' (PRO/1000, PCnet ; Outlink, SMB a'#$A7' s'#$81'r'#$81
    + 'c'#$81'leri, PING)'#$03'Kur'#$0E'Yeniden ba'#$9F'lat'#$15'OS/2-0'#39'a ho'#$9F
    + ' geldinizpBu program OS/2-0'#39#$8D' bilgisayar'#$8D'n'#$8D'z'#$8D'n sabit diskine kurar. OS/2-0 daha ',
    'sonra CD-ROM olmadan sabit diskten ba'#$9F'lar.'#$C1'Kolay kurulum: OS/2-0 ilk sabit diski (var olan HPFS b'#$94
    + 'l'#$81'm'#$81' veya t'#$81'm bo'#$9F' alan) ve varsay'#$8D'lan se'#$87
    + 'imleri kullan'#$8D'r. Geli'#$9F'mi'#$9F' kurulum: diski siz b'#$94'l'#$81
    + 'mler, bi'#$87'imlendirmeyi ve bile'#$9F'enleri se'#$87'ersiniz.$IDE veya SATA sab',
    'it disk bulunamad'#$8D'.pA'#$9F'a'#$A7#$8D'daki donan'#$8D'm ve '#$81'lke se'#$87
    + 'imleri do'#$A7'ruysa Tamam'#39#$8D' se'#$87'in. Bir se'#$87'imi de'#$A7
    + 'i'#$9F'tirmek i'#$87'in yan'#$8D'ndaki simgeyi se'#$87'in.'#$10'B'#$94
    + 'lgesel ayarlar'#$06'Sistem'#$17#$9E'u anda kurulu ayg'#$8D'tlar~OS/2-0'#39
    + #$8D'n kurulaca'#$A7#$8D' b'#$94'l'#$81'm'#$81' se'#$87'in. Bir HPFS b'#$94
    + 'l'#$81'm'#$81' olu'#$9F'turmak i'#$87'in bo'#$9F' al',
    'an'#$8D' se'#$87'in, boyutu MB olarak yaz'#$8D'n ve Olu'#$9F'tur'#39'u se'#$87
    + 'in.'#$1D'IDE veya SATA sabit disk yok.'#$05'Disk '#$1C'B'#$94'l'#$81'm / t'#$81
    + 'r / s'#$81'r'#$81'c'#$81' / boyut'#$0B'Boyut (MB):'#$0E'Se'#$87'ili b'#$94
    + 'l'#$81'm: '#$05'disk '#$0E'Dosya sistemi:'#$0E'Birim etiketi:2Uyar'#$8D
    + ': bi'#$87'imlendirme b'#$94'l'#$81'mdeki t'#$81'm verileri siler.2'#$9E
    + 'u s'#$81'r'#$81'c'#$81'ye kurulacak',
    ' OS/2-0 bile'#$9F'enlerini se'#$87'in: '#$0E'Gereken alan: '#$15'Kullan'#$8D
    + 'labilir alan: !Dosyalar sabit diske aktar'#$8D'l'#$8D'yor.'#$12'L'#$81
    + 'tfen bekleyin...'#$0E'Ge'#$87'erli dosya:'#$17'Kurulum ba'#$9F'ar'#$8D
    + 's'#$8D'z oldu.'#$1B'OS/2-0 kurulumu tamamland'#$8D'.'#$13' dosya kopyaland'#$8D
    + ' (BSabit disk art'#$8D'k OS/2-0'#39#$8D' ba'#$9F'lat'#$8D'yor: % b'#$94
    + 'l'#$81'm'#$81' ',
    'C: s'#$81'r'#$81'c'#$81's'#$81' olacak.'#$7F'CD-ROM'#39'u s'#$81'r'#$81
    + 'c'#$81'den '#$87#$8D'kar'#$8D'n ve Yeniden ba'#$9F'lat'#39#$8D' se'#$87
    + 'in. Dil (%) ve di'#$A7'er ayarlar daha sonra Sistem ayarlar'#$8D'ndan de'#$A7
    + 'i'#$9F'tirilebilir.'#$13'B'#$94'l'#$81'm tablosu dolu.!Bir b'#$94'l'#$81
    + 'm en az 16 MB gerektirir.'#$12'Disk yazma hatas'#$8D'.'#$18#$99'nce bir bo'#$9F
    + ' alan se'#$87'in.'#$13'B'#$94'l'#$81'm si',
    'linsin mi: '#$18'T'#$81'm verileri kaybolacak.`OS/2-0 '#$94'ny'#$81'kleme alan'#$8D
    + ' i'#$87'in diskin ba'#$9F#$8D' (2 MB) bo'#$9F' olmal'#$8D'd'#$8D'r: b'#$94
    + 'l'#$81'mleri silip yeniden olu'#$9F'turun.?Bir HPFS b'#$94'l'#$81'm'#$81
    + ' (07h) se'#$87'in veya bo'#$9F' alanda bir tane olu'#$9F'turun.#Bi'#$87
    + 'imlendirme ba'#$9F'ar'#$8D's'#$8D'z oldu (hata :'#$98'lk sabit diskte bo'#$9F,
    ' alan yok: geli'#$9F'mi'#$9F' kurulumu kullan'#$8D'n.'#$16' CD-ROM'#39
    + 'da bulunamad'#$8D'.('#$99'ny'#$81'kleme alan'#$8D' (diskin ba'#$9F#$8D
    + ') '#$87'ok k'#$81#$87#$81'k.'#$0C' okunam'#$8D'yor.'#$10'Kopyalanam'#$8D
    + 'yor: '#39'Disk dolu veya yazmaya kar'#$9F#$8D' korumal'#$8D': '#$17'CONFIG.SYS yaz'#$8D
    + 'lam'#$8D'yor.'#$14'Disk '#$94'ny'#$81'kleme alan'#$8D#$99'De'#$A7'erleri g'#$94
    + 'rmek i'#$87'in bir se'#$87'imin si',
    'mgesini veya ba'#$9F'l'#$8D#$A7#$8D'n'#$8D' se'#$87'in; oklu alanlar ok tu'#$9F
    + 'lar'#$8D'yla de'#$A7'i'#$9F'tirilir. Dil, CONFIG.SYS dosyas'#$8D'nda SET LANGUAGE= olur.~OS/2-0 birincil bir HPFS b'#$94
    + 'l'#$81'm'#$81'ne (07h) kurulur. Diskin ilk 4 MB'#39#$8D' '#$94'ny'#$81
    + 'kleme alan'#$8D' i'#$87'in bo'#$9F' kal'#$8D'r (OS2LDR, OS2KRNL, HPFS.IFS).'#$B8
    + 'Varsay'#$8D'la',
    'n HPFS'#39'dir, OS/2'#39'nin dosya sistemi. NTFS, Windows ve Linux ile dosya payla'#$9F
    + #$8D'm'#$8D'n'#$8D' kolayla'#$9F't'#$8D'r'#$8D'r; OS/2-0 ikisinden de ba'#$9F
    + 'lar. Bi'#$87'imlendirme: dosyalar'#$8D' koruyarak yeniden kurulum.,Fareyi veya Tab ve Enter tu'#$9F
    + 'lar'#$8D'n'#$8D' kullan'#$8D'n.3Kurulumdan '#$87#$8D'k'#$8D'p bilgisayar yenid',
    'en ba'#$9F'lat'#$8D'ls'#$8D'n m'#$8D'?3B'#$94'l'#$81'm bi'#$87'imlendirilsin mi? T'#$81
    + 'm verileri kaybolacak.%Bi'#$87'imlendiriliyor, l'#$81'tfen bekleyin...'#$06
    + #$8A#$E0#$A0#$F9#$AD#$A0#$0A#$8A#$AB#$A0#$A2#$F7#$A0#$E2#$E3#$E0#$A0#$04
    + #$8C#$AE#$A2#$A0#$04#$8C#$A8#$E8#$A0#$1F#$8F#$F7#$A4#$E2#$E0#$A8#$AC#$AA
    + #$A0' '#$AF#$AE#$E1#$AB#$F7#$A4#$AE#$A2#$AD#$A8#$E5' '#$AF#$E0#$A8#$E1#$E2
    + #$E0#$AE#$F9#$A2#$0E#$8E#$E1#$AD#$AE#$A2#$AD#$A8#$A9' '#$A5#$AA#$E0#$A0
    + #$AD#$10#$84#$AE#$A4#$A0#$E2#$AA#$AE#$A2#$A8#$A9' '#$A5#$AA#$E0#$A0#$AD
    + #$1D#$90#$AE#$A7#$E8#$A8#$E0#$A5#$AD#$A5' '#$AA#$A5#$E0#$E3#$A2#$A0#$AD
    + #$AD#$EF' '#$A6#$A8#$A2#$AB#$A5#$AD#$AD#$EF#$AC#$10#$8F#$F7#$A4#$E2#$E0
    + #$A8#$AC#$AA#$A0' PCMCIA'#$10#$8F#$F7#$A4#$E2#$E0#$A8,
    #$AC#$AA#$A0' CD-ROM'#$07#$8F#$E0#$A8#$AD#$E2#$A5#$E0'"'#$8F#$F7#$A4#$E2
    + #$E0#$A8#$AC#$AA#$A0' '#$AC#$E3#$AB#$EC#$E2#$A8#$AC#$A5#$A4#$F7#$A9#$AD
    + #$A8#$E5' '#$AF#$E0#$A8#$E1#$E2#$E0#$AE#$F9#$A2#$18#$8F#$F7#$A4#$E2#$E0
    + #$A8#$AC#$AA#$A0' '#$A0#$A4#$A0#$AF#$E2#$A5#$E0#$F7#$A2' SCSI'#$18#$8F#$F7
    + #$A4#$E2#$E0#$A8#$AC#$AA#$E3' '#$AD#$A5' '#$A2#$E1#$E2#$A0#$AD#$AE#$A2#$AB
    + #$A5#$AD#$AE#$17#$82#$AA#$A0#$A7#$F7#$A2#$AD#$A8#$A9' '#$AF#$E0#$A8#$E1
    + #$E2#$E0#$F7#$A9' PS/2'#$08#$81#$A5#$A7' '#$AC#$A8#$E8#$F7#$0A#$AA#$AE#$AB
    + #$EC#$AE#$E0#$AE#$A2#$A8#$A9#$05#$8D#$A5#$AC#$A0#$F5#$15#$8F#$F7#$A4#$E2
    + #$E0#$A8#$AC#$AA#$E3' '#$A2#$E1#$E2#$A0#$AD#$AE#$A2#$AB#$A5#$AD#$AE#$04
    + #$F6#$AD#$E8#$A5#$1B#$8D#$A5#$AC#$A0#$F5' '#$AF#$F7#$A4#$AA#$AB#$EE#$E7
    + #$A5#$AD#$A8#$E5' '#$AF#$E0#$A8#$AD#$E2#$A5#$E0#$F7#$A2#$16#$80#$A2#$E2
    + #$AE#$AC#$A0#$E2#$A8#$E7#$AD#$A5' '#$A2#$A8#$A7#$AD#$A0#$E7#$A5#$AD#$AD
    + #$EF#$13#$82#$E1#$E2#$A0#$AD#$AE#$A2#$AB#$A5#$AD#$AD#$EF' OS/2-0'#$05#$8D
    + #$A0,
    #$A7#$A0#$A4#$07#$84#$AE#$A2#$F7#$A4#$AA#$A0#$0A#$90#$AE#$A7#$E8#$A8#$E0
    + #$A5#$AD#$A8#$A9#$0C#$82#$F7#$AB#$EC#$AD#$A5' '#$AC#$F7#$E1#$E6#$A5#$10
    + #$A7#$A0#$A2#$A0#$AD#$E2#$A0#$A6#$E3#$A2#$A0#$AB#$EC#$AD#$A8#$A9#$09#$91
    + #$AA#$A0#$E1#$E3#$A2#$A0#$E2#$A8#$0F#$8B#$A0#$E1#$AA#$A0#$A2#$AE' '#$AF
    + #$E0#$AE#$E1#$A8#$AC#$AE#$14#$8A#$AE#$AD#$E4#$F7#$A3#$E3#$E0#$A0#$E6#$F7
    + #$EF' '#$E1#$A8#$E1#$E2#$A5#$AC#$A8#$18#$90#$AE#$A7#$A1#$A8#$E2#$E2#$EF
    + ' '#$A6#$AE#$E0#$E1#$E2#$AA#$AE#$A3#$AE' '#$A4#$A8#$E1#$AA#$A0#$0C#$94#$AE
    + #$E0#$AC#$A0#$E2#$E3#$A2#$A0#$AD#$AD#$EF#$11#$82#$A8#$A1#$F7#$E0' '#$AA
    + #$AE#$AC#$AF#$AE#$AD#$A5#$AD#$E2#$F7#$A2#$12#$8F#$A5#$E0#$A5#$AD#$A5#$E1
    + #$A5#$AD#$AD#$EF' '#$E4#$A0#$A9#$AB#$F7#$A2#$16#$82#$E1#$E2#$A0#$AD#$AE
    + #$A2#$AB#$A5#$AD#$AD#$EF' '#$A7#$A0#$A2#$A5#$E0#$E8#$A5#$AD#$AE#$13#$8F
    + #$E0#$AE#$E1#$E2#$A5' '#$A2#$E1#$E2#$A0#$AD#$AE#$A2#$AB#$A5#$AD#$AD#$EF
    + #$16#$90#$AE#$A7#$E8#$A8#$E0#$A5#$AD#$A5' '#$A2#$E1#$E2#$A0#$AD#$AE#$A2
    + #$AB#$A5#$AD#$AD#$EF#$05#$82#$A8#$E5#$F7#$A4#$08#$91#$E2#$A2#$AE#$E0#$A8
    + #$E2,
    #$A8#$08#$82#$A8#$A4#$A0#$AB#$A8#$E2#$A8#$17#$82#$E1#$E2#$A0#$AD#$AE#$A2
    + #$A8#$E2#$A8' '#$A2' '#$E6#$A5#$A9' '#$E0#$AE#$A7#$A4#$F7#$AB#$0E#$8D#$A0
    + #$E1#$E2#$E3#$AF#$AD#$A8#$A9' '#$A4#$A8#$E1#$AA'8HPFS - '#$A2#$A8#$E1#$AE
    + #$AA#$AE#$AF#$E0#$AE#$A4#$E3#$AA#$E2#$A8#$A2#$AD#$A0' '#$E4#$A0#$A9#$AB
    + #$AE#$A2#$A0' '#$E1#$A8#$E1#$E2#$A5#$AC#$A0' ('#$E0#$A5#$AA#$AE#$AC#$A5
    + #$AD#$A4#$AE#$A2#$A0#$AD#$AE')+NTFS - '#$E1#$AF#$F7#$AB#$EC#$AD#$A0' '#$A7
    + ' Windows '#$F7' Linux (NTFS.IFS)8FAT32 - '#$E7#$A8#$E2#$A0#$F5#$E2#$EC
    + #$E1#$EF' '#$A2#$E1#$EE#$A4#$A8': DOS, Windows, Linux (FAT32.IFS)9'#$8D
    + #$A5' '#$E4#$AE#$E0#$AC#$A0#$E2#$E3#$A2#$A0#$E2#$A8': '#$A7#$A1#$A5#$E0
    + #$A5#$A3#$E2#$A8' '#$AD#$A0#$EF#$A2#$AD#$F7' '#$E4#$A0#$A9#$AB#$A8' (HPFS, N',
    'TFS, FAT32)'#$0B#$94#$AE#$E0#$AC#$A0#$E2#$E3#$A2#$A0#$E2#$A8'%'#$81#$A0
    + #$A7#$AE#$A2#$A0' '#$E1#$A8#$E1#$E2#$A5#$AC#$A0' '#$F7' Presentation Manager*'#$90
    + #$AE#$A1#$AE#$E7#$A8#$A9' '#$E1#$E2#$F7#$AB' (Workplace Shell) '#$F7' LaunchPad!'#$93
    + #$E2#$A8#$AB#$F7#$E2#$A8' (ATTRIB, XCOPY, EDLIN...)('#$8F#$E0#$AE#$A3#$E0
    + #$A0#$AC#$A8' '#$AF#$A5#$E0#$A5#$A2#$F7#$E0#$AA#$A8' '#$A1#$F7#$A1#$AB#$F7
    + #$AE#$E2#$A5#$AA' (TEST*.EXE)!'#$82#$F7#$E0#$E2#$E3#$A0#$AB#$EC#$AD#$A8
    + #$A9' '#$A4#$A8#$E1#$AA' '#$E3' '#$AF#$A0#$AC#39#$EF#$E2#$F7' (4 MB)<'#$F6
    + #$A3#$E0#$A8' '#$E2#$A0' '#$E0#$AE#$A7#$A2#$A0#$A3#$A8' (Klondike, '#$98
    + #$A0#$E5#$A8', Astroma',
    'ncie, Onirologie...)B'#$8C#$E3#$AB#$EC#$E2#$A8#$AC#$A5#$A4#$F7#$A0' ('#$96
    + #$A8#$E4#$E0#$AE#$A2#$A8#$A9' '#$A7#$A2#$E3#$AA', MP3-'#$AF#$E0#$AE#$A3
    + #$E0#$A0#$A2#$A0#$E7', Notator, '#$A7#$A2#$E3#$AA#$AE#$A2#$F7' '#$AA#$A0
    + #$E0#$E2#$A8')C'#$8C#$A5#$E0#$A5#$A6#$A0' TCP/IP (PRO/1000, PCnet ; Outlink, '#$AC
    + #$A5#$E0#$A5#$A6#$A5#$A2#$F7' '#$A4#$A8#$E1#$AA#$A8' SMB, PING)'#$0A#$82
    + #$E1#$E2#$A0#$AD#$AE#$A2#$A8#$E2#$A8#$0D#$8F#$A5#$E0#$A5#$A7#$A0#$AF#$E3
    + #$E1#$E2#$A8#$E2#$A8#$19#$8B#$A0#$E1#$AA#$A0#$A2#$AE' '#$AF#$E0#$AE#$E1
    + #$A8#$AC#$AE' '#$A4#$AE' OS/2-0v'#$96#$EF' '#$AF#$E0#$AE#$A3#$E0#$A0#$AC
    + #$A0' '#$A2#$E1#$E2#$A0#$AD#$AE#$A2#$AB#$EE#$F5' OS/2-0 '#$AD#$A0' '#$A6
    + #$AE#$E0#$E1#$E2#$AA#$A8#$A9' '#$A4#$A8#$E1#$AA' ',
    #$AA#$AE#$AC#$AF#39#$EE#$E2#$A5#$E0#$A0'. '#$8F#$AE#$E2#$F7#$AC' OS/2-0 '#$A7
    + #$A0#$AF#$E3#$E1#$AA#$A0#$E2#$A8#$AC#$A5#$E2#$EC#$E1#$EF' '#$A7' '#$A6#$AE
    + #$E0#$E1#$E2#$AA#$AE#$A3#$AE' '#$A4#$A8#$E1#$AA#$A0', '#$A1#$A5#$A7' CD-ROM.'#$D3
    + #$8F#$E0#$AE#$E1#$E2#$A5' '#$A2#$E1#$E2#$A0#$AD#$AE#$A2#$AB#$A5#$AD#$AD
    + #$EF': OS/2-0 '#$A2#$A8#$AA#$AE#$E0#$A8#$E1#$E2#$AE#$A2#$E3#$F5' '#$AF#$A5
    + #$E0#$E8#$A8#$A9' '#$A6#$AE#$E0#$E1#$E2#$AA#$A8#$A9' '#$A4#$A8#$E1#$AA' ('#$AD
    + #$A0#$EF#$A2#$AD#$A8#$A9' '#$E0#$AE#$A7#$A4#$F7#$AB' HPFS '#$A0#$A1#$AE
    + ' '#$A2#$E1#$A5' '#$A2#$F7#$AB#$EC#$AD#$A5' '#$AC#$F7#$E1#$E6#$A5') '#$F7
    + ' '#$E2#$A8#$AF#$AE#$A2#$F7' '#$AF#$A0#$E0#$A0#$AC#$A5#$E2#$E0#$A8'. '#$90
    + #$AE#$A7#$E8#$A8#$E0#$A5#$AD#$A5' '#$A2#$E1#$E2#$A0#$AD#$AE#$A2#$AB#$A5
    + #$AD#$AD#$EF': '#$A2#$A8' '#$E1#$A0#$AC#$F7' '#$E0#$AE#$A7#$A1#$A8#$A2#$A0
    + #$F5#$E2#$A5' '#$A4#$A8#$E1#$AA' '#$F7' '#$AE#$A1#$A8#$E0#$A0#$F5#$E2,
    #$A5' '#$E4#$AE#$E0#$AC#$A0#$E2#$E3#$A2#$A0#$AD#$AD#$EF' '#$E2#$A0' '#$AA
    + #$AE#$AC#$AF#$AE#$AD#$A5#$AD#$E2#$A8'.'#39#$86#$AE#$E0#$E1#$E2#$AA#$A8#$A9
    + ' '#$A4#$A8#$E1#$AA' IDE '#$A0#$A1#$AE' SATA '#$AD#$A5' '#$A7#$AD#$A0#$A9
    + #$A4#$A5#$AD#$AE'.}'#$9F#$AA#$E9#$AE' '#$AD#$A0#$A2#$A5#$A4#$A5#$AD#$F7
    + ' '#$AD#$A8#$A6#$E7#$A5' '#$AF#$A0#$E0#$A0#$AC#$A5#$E2#$E0#$A8' '#$AE#$A1
    + #$AB#$A0#$A4#$AD#$A0#$AD#$AD#$EF' '#$F7' '#$AA#$E0#$A0#$F9#$AD#$A8' '#$AF
    + #$E0#$A0#$A2#$A8#$AB#$EC#$AD#$F7', '#$A2#$A8#$A1#$A5#$E0#$F7#$E2#$EC' OK. '#$99
    + #$AE#$A1' '#$A7#$AC#$F7#$AD#$A8#$E2#$A8' '#$AF#$A0#$E0#$A0#$AC#$A5#$E2#$E0
    + ', '#$A2#$A8#$A1#$A5#$E0#$F7#$E2#$EC' '#$A7#$AD#$A0#$E7#$AE#$AA' '#$AF#$AE
    + #$E0#$E3#$E7' '#$F7#$A7' '#$AD#$A8#$AC'.'#$15#$90#$A5#$A3#$F7#$AE#$AD#$A0
    + #$AB#$EC#$AD#$F7' '#$AF#$A0#$E0#$A0#$AC#$A5#$E2#$E0#$A8#$07#$91#$A8#$E1
    + #$E2#$A5#$AC#$A0#$1A#$82#$E1#$E2#$A0#$AD#$AE#$A2#$AB#$A5#$AD#$F7' '#$A7
    + #$A0#$E0#$A0#$A7' '#$AF#$E0#$A8#$E1#$E2#$E0#$AE#$F9#$8A#$82,
    #$A8#$A1#$A5#$E0#$F7#$E2#$EC' '#$E0#$AE#$A7#$A4#$F7#$AB', '#$E3' '#$EF#$AA
    + #$A8#$A9' '#$A1#$E3#$A4#$A5' '#$A2#$E1#$E2#$A0#$AD#$AE#$A2#$AB#$A5#$AD#$AE
    + ' OS/2-0. '#$99#$AE#$A1' '#$E1#$E2#$A2#$AE#$E0#$A8#$E2#$A8' '#$E0#$AE#$A7
    + #$A4#$F7#$AB' HPFS, '#$A2#$A8#$A1#$A5#$E0#$F7#$E2#$EC' '#$A2#$F7#$AB#$EC
    + #$AD#$A5' '#$AC#$F7#$E1#$E6#$A5', '#$A2#$A2#$A5#$A4#$F7#$E2#$EC' '#$E0#$AE
    + #$A7#$AC#$F7#$E0' '#$E3' MB '#$F7' '#$A2#$A8#$A1#$A5#$E0#$F7#$E2#$EC' '#$91
    + #$E2#$A2#$AE#$E0#$A8#$E2#$A8'.#'#$8D#$A5#$AC#$A0#$F5' '#$A6#$AE#$E0#$E1
    + #$E2#$AA#$AE#$A3#$AE' '#$A4#$A8#$E1#$AA#$A0' IDE '#$A0#$A1#$AE' SATA.'#$05
    + #$84#$A8#$E1#$AA'  '#$90#$AE#$A7#$A4#$F7#$AB' / '#$E2#$A8#$AF' / '#$AF#$E0
    + #$A8#$E1#$E2#$E0#$F7#$A9' / '#$E0#$AE#$A7#$AC#$F7#$E0#$0C#$90#$AE#$A7#$AC
    + #$F7#$E0' (MB):'#$11#$82#$A8#$A1#$E0#$A0#$AD#$A8#$A9' '#$E0#$AE#$A7#$A4
    + #$F7#$AB': '#$05#$A4#$A8#$E1#$AA' '#$10#$94#$A0#$A9#$AB,
    #$AE#$A2#$A0' '#$E1#$A8#$E1#$E2#$A5#$AC#$A0':'#$0B#$8C#$F7#$E2#$AA#$A0' '#$E2
    + #$AE#$AC#$E3':,'#$93#$A2#$A0#$A3#$A0': '#$E4#$AE#$E0#$AC#$A0#$E2#$E3#$A2
    + #$A0#$AD#$AD#$EF' '#$E1#$E2#$A8#$E0#$A0#$F5' '#$A2#$E1#$F7' '#$A4#$A0#$AD
    + #$F7' '#$E0#$AE#$A7#$A4#$F7#$AB#$E3'.4'#$82#$A8#$A1#$A5#$E0#$F7#$E2#$EC
    + ' '#$AA#$AE#$AC#$AF#$AE#$AD#$A5#$AD#$E2#$A8' OS/2-0 '#$A4#$AB#$EF' '#$A2
    + #$E1#$E2#$A0#$AD#$AE#$A2#$AB#$A5#$AD#$AD#$EF' '#$AD#$A0' '#$A4#$A8#$E1#$AA
    + ' '#$10#$8F#$AE#$E2#$E0#$F7#$A1#$AD#$AE' '#$AC#$F7#$E1#$E6#$EF': '#$10#$84
    + #$AE#$E1#$E2#$E3#$AF#$AD#$AE' '#$AC#$F7#$E1#$E6#$EF': $'#$8F#$A5#$E0#$A5
    + #$AD#$A5#$E1#$A5#$AD#$AD#$EF' '#$E4#$A0#$A9#$AB#$F7#$A2' '#$AD#$A0' '#$A6
    + #$AE#$E0#$E1#$E2#$AA#$A8#$A9' '#$A4#$A8#$E1#$AA'.'#$0C#$87#$A0#$E7#$A5#$AA
    + #$A0#$A9#$E2#$A5'...'#$0E#$8F#$AE#$E2#$AE#$E7#$AD#$A8#$A9' '#$E4#$A0#$A9
    + #$AB':'#$18#$82#$E1#$E2#$A0#$AD#$AE#$A2#$AB#$A5#$AD#$AD#$EF' '#$AD#$A5' '#$A2
    + #$A4#$A0#$AB#$AE#$E1#$EF'.'#$1E#$82#$E1#$E2#$A0#$AD#$AE#$A2,
    #$AB#$A5#$AD#$AD#$EF' OS/2-0 '#$A7#$A0#$A2#$A5#$E0#$E8#$A5#$AD#$AE'.'#$15
    + ' '#$E4#$A0#$A9#$AB#$F7#$A2' '#$E1#$AA#$AE#$AF#$F7#$A9#$AE#$A2#$A0#$AD#$AE
    + ' (='#$92#$A5#$AF#$A5#$E0' '#$A6#$AE#$E0#$E1#$E2#$AA#$A8#$A9' '#$A4#$A8
    + #$E1#$AA' '#$A7#$A0#$AF#$E3#$E1#$AA#$A0#$F5' OS/2-0: '#$E0#$AE#$A7#$A4#$F7
    + #$AB' % '#$A1#$E3#$A4#$A5' '#$A4#$A8#$E1#$AA#$AE#$AC' C:.{'#$82#$A8#$A9
    + #$AC#$F7#$E2#$EC' CD-ROM '#$F7#$A7' '#$AF#$E0#$A8#$E1#$E2#$E0#$AE#$EE' '#$F7
    + ' '#$A2#$A8#$A1#$A5#$E0#$F7#$E2#$EC' '#$8F#$A5#$E0#$A5#$A7#$A0#$AF#$E3#$E1
    + #$E2#$A8#$E2#$A8'. '#$8C#$AE#$A2#$E3' (%) '#$E2#$A0' '#$F7#$AD#$E8#$F7' '#$AF
    + #$A0#$E0#$A0#$AC#$A5#$E2#$E0#$A8' '#$AC#$AE#$A6#$AD#$A0' '#$AF#$F7#$A7#$AD
    + #$F7#$E8#$A5' '#$A7#$AC#$F7#$AD#$A8#$E2#$A8' '#$A2' '#$8F#$A0#$E0#$A0#$AC
    + #$A5#$E2#$E0#$A0#$E5' '#$E1#$A8#$E1#$E2#$A5#$AC#$A8'.'#$1B#$92#$A0#$A1#$AB
    + #$A8#$E6#$EF' '#$E0#$AE#$A7#$A4#$F7#$AB#$F7#$A2' '#$A7#$A0#$AF#$AE#$A2,
    #$AD#$A5#$AD#$A0'."'#$90#$AE#$A7#$A4#$F7#$AB#$E3' '#$AF#$AE#$E2#$E0#$F7
    + #$A1#$AD#$AE' '#$E9#$AE#$AD#$A0#$A9#$AC#$A5#$AD#$E8#$A5' 16 MB.'#$17#$8F
    + #$AE#$AC#$A8#$AB#$AA#$A0' '#$A7#$A0#$AF#$A8#$E1#$E3' '#$AD#$A0' '#$A4#$A8
    + #$E1#$AA'.'#$1D#$91#$AF#$A5#$E0#$E8#$E3' '#$A2#$A8#$A1#$A5#$E0#$F7#$E2#$EC
    + ' '#$A2#$F7#$AB#$EC#$AD#$A5' '#$AC#$F7#$E1#$E6#$A5'.'#$10#$82#$A8#$A4#$A0
    + #$AB#$A8#$E2#$A8' '#$E0#$AE#$A7#$A4#$F7#$AB' '#$1C#$93#$E1#$F7' '#$A9#$AE
    + #$A3#$AE' '#$A4#$A0#$AD#$F7' '#$A1#$E3#$A4#$A5' '#$A2#$E2#$E0#$A0#$E7#$A5
    + #$AD#$AE'.n'#$8F#$AE#$E7#$A0#$E2#$AE#$AA' '#$A4#$A8#$E1#$AA#$A0' '#$AC#$A0
    + #$F5' '#$A1#$E3#$E2#$A8' '#$A2#$F7#$AB#$EC#$AD#$A8#$AC' (2 MB) '#$A4#$AB
    + #$EF' '#$A7#$A0#$A2#$A0#$AD#$E2#$A0#$A6#$E3#$A2#$A0#$AB#$EC#$AD#$AE#$F9
    + ' '#$AE#$A1#$AB#$A0#$E1#$E2#$F7' OS/2-0: '#$A2#$A8#$A4#$A0#$AB#$F7#$E2#$EC
    + ' '#$F7' '#$E1#$E2#$A2#$AE#$E0#$F7#$E2#$EC' '#$E0#$AE#$A7#$A4#$F7#$AB#$A8
    + ' '#$A7#$A0#$AD#$AE#$A2#$AE'.>'#$82#$A8,
    #$A1#$A5#$E0#$F7#$E2#$EC' '#$E0#$AE#$A7#$A4#$F7#$AB' HPFS (07h) '#$A0#$A1
    + #$AE' '#$E1#$E2#$A2#$AE#$E0#$F7#$E2#$EC' '#$A9#$AE#$A3#$AE' '#$E3' '#$A2
    + #$F7#$AB#$EC#$AD#$AE#$AC#$E3' '#$AC#$F7#$E1#$E6#$F7'.!'#$94#$AE#$E0#$AC
    + #$A0#$E2#$E3#$A2#$A0#$AD#$AD#$EF' '#$AD#$A5' '#$A2#$A4#$A0#$AB#$AE#$E1#$EF
    + ' ('#$AF#$AE#$AC#$A8#$AB#$AA#$A0' X'#$8D#$A0' '#$AF#$A5#$E0#$E8#$AE#$AC
    + #$E3' '#$A6#$AE#$E0#$E1#$E2#$AA#$AE#$AC#$E3' '#$A4#$A8#$E1#$AA#$E3' '#$AD
    + #$A5#$AC#$A0#$F5' '#$A2#$F7#$AB#$EC#$AD#$AE#$A3#$AE' '#$AC#$F7#$E1#$E6#$EF
    + ': '#$E1#$AA#$AE#$E0#$A8#$E1#$E2#$A0#$A9#$E2#$A5#$E1#$EF' '#$E0#$AE#$A7
    + #$E8#$A8#$E0#$A5#$AD#$A8#$AC' '#$A2#$E1#$E2#$A0#$AD#$AE#$A2#$AB#$A5#$AD
    + #$AD#$EF#$AC'.'#$17' '#$AD#$A5' '#$A7#$AD#$A0#$A9#$A4#$A5#$AD#$AE' '#$AD
    + #$A0' CD-ROM./'#$87#$A0#$A2#$A0#$AD#$E2#$A0#$A6#$E3#$A2#$A0#$AB#$EC#$AD
    + #$A0' '#$AE#$A1#$AB#$A0#$E1#$E2#$EC' ('#$AF#$AE#$E7#$A0#$E2#$AE#$AA' '#$A4
    + #$A8#$E1#$AA#$A0') '#$A7#$A0#$AC#$A0#$AB#$A0,
    '.'#$15' '#$AD#$A5#$AC#$AE#$A6#$AB#$A8#$A2#$AE' '#$AF#$E0#$AE#$E7#$A8#$E2
    + #$A0#$E2#$A8'.'#$15#$8D#$A5#$AC#$AE#$A6#$AB#$A8#$A2#$AE' '#$E1#$AA#$AE#$AF
    + #$F7#$EE#$A2#$A0#$E2#$A8' *'#$84#$A8#$E1#$AA' '#$A7#$A0#$AF#$AE#$A2#$AD
    + #$A5#$AD#$A8#$A9' '#$A0#$A1#$AE' '#$A7#$A0#$E5#$A8#$E9#$A5#$AD#$A8#$A9' '#$A2
    + #$F7#$A4' '#$A7#$A0#$AF#$A8#$E1#$E3': '#$1E#$8D#$A5#$AC#$AE#$A6#$AB#$A8
    + #$A2#$AE' '#$A7#$A0#$AF#$A8#$E1#$A0#$E2#$A8' CONFIG.SYS.'#$1D#$87#$A0#$A2
    + #$A0#$AD#$E2#$A0#$A6#$E3#$A2#$A0#$AB#$EC#$AD#$A0' '#$AE#$A1#$AB#$A0#$E1
    + #$E2#$EC' '#$A4#$A8#$E1#$AA#$A0#$96#$82#$A8#$A1#$A5#$E0#$F7#$E2#$EC' '#$A7
    + #$AD#$A0#$E7#$AE#$AA' '#$A0#$A1#$AE' '#$AD#$A0#$A7#$A2#$E3' '#$AF#$A0#$E0
    + #$A0#$AC#$A5#$E2#$E0#$A0', '#$E9#$AE#$A1' '#$AF#$AE#$A1#$A0#$E7#$A8#$E2
    + #$A8' '#$A7#$AD#$A0#$E7#$A5#$AD#$AD#$EF'; '#$AF#$AE#$AB#$EF' '#$A7#$F7' '#$E1
    + #$E2#$E0#$F7#$AB#$AA#$A0#$AC#$A8' '#$A7#$AC#$F7#$AD#$EE#$EE#$E2#$EC#$E1
    + #$EF' '#$E1#$E2#$E0#$F7#$AB#$AA#$A0#$AC#$A8'. '#$8C#$AE#$A2#$A0,
    ' '#$E1#$E2#$A0#$F5' '#$E0#$EF#$A4#$AA#$AE#$AC' SET LANGUAGE= '#$E3' '#$E4
    + #$A0#$A9#$AB#$F7' CONFIG.SYS.'#$92'OS/2-0 '#$A2#$E1#$E2#$A0#$AD#$AE#$A2
    + #$AB#$EE#$F5#$E2#$EC#$E1#$EF' '#$A2' '#$AF#$A5#$E0#$A2#$A8#$AD#$AD#$A8#$A9
    + ' '#$E0#$AE#$A7#$A4#$F7#$AB' HPFS (07h). '#$8F#$A5#$E0#$E8#$F7' 4 MB '#$A4
    + #$A8#$E1#$AA#$A0' '#$AB#$A8#$E8#$A0#$EE#$E2#$EC#$E1#$EF' '#$A2#$F7#$AB#$EC
    + #$AD#$A8#$AC#$A8' '#$A4#$AB#$EF' '#$A7#$A0#$A2#$A0#$AD#$E2#$A0#$A6#$E3#$A2
    + #$A0#$AB#$EC#$AD#$AE#$F9' '#$AE#$A1#$AB#$A0#$E1#$E2#$F7' (OS2LDR, OS2KRNL, HPFS.IFS).'#$A5
    + #$92#$A8#$AF#$AE#$A2#$AE' HPFS, '#$E4#$A0#$A9#$AB#$AE#$A2#$A0' '#$E1#$A8
    + #$E1#$E2#$A5#$AC#$A0' OS/2. NTFS '#$AF#$AE#$AB#$A5#$A3#$E8#$E3#$F5' '#$AE
    + #$A1#$AC#$F7#$AD' '#$E4#$A0#$A9#$AB#$A0,
    #$AC#$A8' '#$A7' Windows '#$F7' Linux; OS/2-0 '#$A7#$A0#$AF#$E3#$E1#$AA
    + #$A0#$F5#$E2#$EC#$E1#$EF' '#$A7' '#$AE#$A1#$AE#$E5'. '#$8D#$A5' '#$E4#$AE
    + #$E0#$AC#$A0#$E2#$E3#$A2#$A0#$E2#$A8': '#$AF#$A5#$E0#$A5#$A2#$E1#$E2#$A0
    + #$AD#$AE#$A2#$AB#$A5#$AD#$AD#$EF' '#$A7#$F7' '#$A7#$A1#$A5#$E0#$A5#$A6#$A5
    + #$AD#$AD#$EF#$AC' '#$E4#$A0#$A9#$AB#$F7#$A2'.-'#$8A#$AE#$E0#$A8#$E1#$E2
    + #$E3#$A9#$E2#$A5#$E1#$EF' '#$AC#$A8#$E8#$A5#$EE' '#$A0#$A1#$AE' '#$AA#$AB
    + #$A0#$A2#$F7#$E8#$A0#$AC#$A8' Tab '#$F7' Enter.0'#$82#$A8#$A9#$E2#$A8' '#$A7
    + #$F7' '#$A2#$E1#$E2#$A0#$AD#$AE#$A2#$AB#$A5#$AD#$AD#$EF' '#$F7' '#$AF#$A5
    + #$E0#$A5#$A7#$A0#$AF#$E3#$E1#$E2#$A8#$E2#$A8' '#$AA#$AE#$AC#$AF#39#$EE#$E2
    + #$A5#$E0'?0'#$94#$AE#$E0#$AC#$A0#$E2#$E3#$A2#$A0#$E2#$A8' '#$E0#$AE#$A7
    + #$A4#$F7#$AB'? '#$93#$E1#$F7' '#$A9#$AE#$A3#$AE' '#$A4#$A0#$AD#$F7' '#$A1
    + #$E3#$A4#$A5' '#$A2#$E2#$E0#$A0#$E7#$A5#$AD#$AE'.'#$1A#$94#$AE#$E0#$AC,
    #$A0#$E2#$E3#$A2#$A0#$AD#$AD#$EF', '#$A7#$A0#$E7#$A5#$AA#$A0#$A9#$E2#$A5
    + '...'#$09'Qu'#$F4#$EC'c gia'#$08'B'#$E0'n ph'#$ED'm'#$09'Ng'#$F4'n ng'#$FD
    + #$DE#$06'Chu'#$F4#$F2't'#$1E'H'#$F4#$DE' tr'#$F5#$F2' thi'#$EA#$EC't bi'#$F2
    + ' n'#$F4#$EC'i ti'#$EA#$EC'p'#$0F'M'#$E0'n hi'#$CC'nh ch'#$ED'nh'#$0E'M'#$E0
    + 'n hi'#$CC'nh phu'#$F2#$1F'Qua'#$D2'n ly'#$EC' ngu'#$F4#$CC'n '#$F0'i'#$EA
    + #$F2'n n'#$E2'ng cao'#$0F'H'#$F4#$DE' tr'#$F5#$F2' PCMCIA'#$0F'H'#$F4#$DE
    + ' tr'#$F5#$F2' CD-ROM'#$06'M'#$E1'y in#H'#$F4#$DE' tr'#$F5#$F2' thi'#$EA
    + #$EC't bi'#$F2' '#$F0'a ph'#$FD#$F5'ng ti'#$EA#$F2'n'#$1C'H'#$F4#$DE' tr'#$F5
    + #$F2' b'#$F4#$F2' '#$F0'i'#$EA#$CC'u h'#$F5#$F2'p SC',
    'SI'#$16'Ch'#$FD'a c'#$E0'i '#$F0#$E3#$F2't h'#$F4#$DE' tr'#$F5#$F2#$14
    + 'Thi'#$EA#$EC't bi'#$F2' tro'#$D2' PS/2'#$0F'Kh'#$F4'ng c'#$F3' chu'#$F4
    + #$F2't'#$03'm'#$E0'u'#$08'Kh'#$F4'ng c'#$F3#$15#$D0'a'#$DE' c'#$E0'i '#$F0
    + #$E3#$F2't h'#$F4#$DE' tr'#$F5#$F2#$04'Kh'#$E1'c'#$1F'Kh'#$F4'ng c'#$F3
    + ' m'#$E1'y in '#$F0#$FD#$F5#$F2'c k'#$EA#$EC't n'#$F4#$EC'i'#$14'T'#$FD
    + #$F2' '#$F0#$F4#$F2'ng ph'#$E1't hi'#$EA#$F2'n'#$0F'C'#$E0'i '#$F0#$E3#$F2
    + 't OS/2-0'#$09'Quay la'#$F2'i'#$09'Tr'#$F5#$F2' gi'#$FA'p'#$09'M'#$F5#$D2
    + ' r'#$F4#$F2'ng'#$12'Dung l'#$FD#$F5#$F2'ng tr'#$F4#$EC'ng'#$11'kh'#$F5
    + #$D2'i '#$F0#$F4#$F2'ng '#$F0#$FD#$F5#$F2'c'#$04'Hu'#$D2'y'#$0A'Ch'#$E0
    + 'o m'#$FD#$CC'ng',
    #$15'C'#$E2#$EC'u hi'#$CC'nh h'#$EA#$F2' th'#$F4#$EC'ng'#$14'Ph'#$E2'n v'#$F9
    + 'ng '#$F0'i'#$DE'a c'#$FD#$EC'ng'#$0B#$D0'i'#$F2'nh da'#$F2'ng'#$11'Cho'#$F2
    + 'n th'#$E0'nh ph'#$E2#$CC'n'#$0C'Chuy'#$EA#$D2'n t'#$EA#$F2'p'#$12'C'#$E0
    + 'i '#$F0#$E3#$F2't ho'#$E0'n t'#$E2#$EC't'#$11'C'#$E0'i '#$F0#$E3#$F2't d'#$EA
    + #$DE' d'#$E0'ng'#$11'C'#$E0'i '#$F0#$E3#$F2't n'#$E2'ng cao'#$05'Tho'#$E1
    + 't'#$04'Ta'#$F2'o'#$03'X'#$F3'a'#$15'C'#$E0'i v'#$E0'o ph'#$E2'n v'#$F9
    + 'ng n'#$E0'y'#$0F#$D0'i'#$DE'a ti'#$EA#$EC'p theo3HPFS - h'#$EA#$F2' th'#$F4
    + #$EC'ng t'#$EA#$F2'p hi'#$EA#$F2'u n'#$E3'ng cao (khuy'#$EA'n d'#$F9'ng)2NTFS - ',
    'd'#$F9'ng chung v'#$F5#$EC'i Windows v'#$E0' Linux (NTFS.IFS)?FAT32 - '#$F0
    + 'o'#$F2'c '#$F0#$FD#$F5#$F2'c '#$F5#$D2' mo'#$F2'i n'#$F5'i: DOS, Windows, Linux (FAT32.IFS)=Kh'#$F4
    + 'ng '#$F0'i'#$F2'nh da'#$F2'ng: gi'#$FD#$DE' c'#$E1'c t'#$EA#$F2'p hi'#$EA
    + #$F2'n c'#$F3' (HPFS, NTFS, FAT32)'#$0B#$D0'i'#$F2'nh da'#$F2'ng)H'#$EA
    + #$F2' th'#$F4#$EC'ng c'#$F5' s'#$F5#$D2' v'#$E0' Presentation Manager-M'#$E0
    + 'n hi'#$CC'nh n'#$EA#$CC'n (Workplace Shel',
    'l) v'#$E0' LaunchPad#Ti'#$EA#$F2'n '#$ED'ch (ATTRIB, XCOPY, EDLIN...).Ch'#$FD
    + #$F5'ng tri'#$CC'nh ki'#$EA#$D2'm th'#$FD#$D2' th'#$FD' vi'#$EA#$F2'n (TEST*.EXE)'#$1E
    + #$D0'i'#$DE'a a'#$D2'o trong b'#$F4#$F2' nh'#$F5#$EC' (4 MB)FTro'#$CC' ch'#$F5
    + 'i v'#$E0' gia'#$D2'i tr'#$ED' (Klondike, C'#$F5#$CC' vua, Astromancie, Onirologie...)G'#$D0
    + 'a ph'#$FD#$F5'ng ti'#$EA#$F2'n ('#$C2'm thanh s'#$F4#$EC', tri'#$CC'nh ph'#$E1
    + 't MP3, Notat',
    'or, card '#$E2'm thanh)AMa'#$F2'ng TCP/IP (PRO/1000, PCnet ; Outlink, '#$F4
    + #$D2' '#$F0'i'#$DE'a ma'#$F2'ng SMB, PING)'#$08'C'#$E0'i '#$F0#$E3#$F2't'#$10
    + 'Kh'#$F5#$D2'i '#$F0#$F4#$F2'ng la'#$F2'i'#$1B'Ch'#$E0'o m'#$FD#$CC'ng '#$F0
    + #$EA#$EC'n v'#$F5#$EC'i OS/2-0'#$80'Ch'#$FD#$F5'ng tri'#$CC'nh n'#$E0'y c'#$E0
    + 'i '#$F0#$E3#$F2't OS/2-0 v'#$E0'o '#$F0'i'#$DE'a c'#$FD#$EC'ng cu'#$D2
    + 'a m'#$E1'y t'#$ED'nh. Sau '#$F0#$F3' OS/2-0 se'#$DE' kh'#$F5#$D2'i '#$F0
    + #$F4#$F2'ng t'#$FD#$CC' '#$F0'i'#$DE'a c'#$FD#$EC'ng, kh'#$F4'ng',
    ' c'#$E2#$CC'n CD-ROM.'#$E3'C'#$E0'i '#$F0#$E3#$F2't d'#$EA#$DE' d'#$E0
    + 'ng: OS/2-0 d'#$F9'ng '#$F0'i'#$DE'a c'#$FD#$EC'ng '#$F0#$E2#$CC'u ti'#$EA
    + 'n (ph'#$E2'n v'#$F9'ng HPFS c'#$F3' s'#$E3#$DE'n ho'#$E3#$F2'c to'#$E0
    + 'n b'#$F4#$F2' dung l'#$FD#$F5#$F2'ng tr'#$F4#$EC'ng) v'#$E0' c'#$E1'c l'#$FD
    + #$F2'a cho'#$F2'n m'#$E3#$F2'c '#$F0'i'#$F2'nh. C'#$E0'i '#$F0#$E3#$F2't n'#$E2
    + 'ng cao: ba'#$F2'n t'#$FD#$F2' ph'#$E2'n v'#$F9'ng '#$F0'i'#$DE'a, cho'#$F2
    + 'n c'#$E1'ch '#$F0'i'#$F2'nh da'#$F2'ng v'#$E0' c'#$E1'c th'#$E0'nh ph'#$E2
    + #$CC'n.)Kh'#$F4'ng ti'#$CC'm t',
    'h'#$E2#$EC'y '#$F0'i'#$DE'a c'#$FD#$EC'ng IDE hay SATA.'#$8D'N'#$EA#$EC
    + 'u c'#$E1'c l'#$FD#$F2'a cho'#$F2'n ph'#$E2#$CC'n c'#$FD#$EC'ng v'#$E0' qu'#$F4
    + #$EC'c gia d'#$FD#$F5#$EC'i '#$F0#$E2'y '#$F0#$FA'ng, ha'#$DE'y cho'#$F2
    + 'n OK. '#$D0#$EA#$D2' thay '#$F0#$F4#$D2'i m'#$F4#$F2't l'#$FD#$F2'a cho'#$F2
    + 'n, ha'#$DE'y cho'#$F2'n bi'#$EA#$D2'u t'#$FD#$F5#$F2'ng b'#$EA'n ca'#$F2
    + 'nh.'#$10'Thi'#$EA#$EC't l'#$E2#$F2'p v'#$F9'ng'#$0A'H'#$EA#$F2' th'#$F4
    + #$EC'ng'#$1E'Thi'#$EA#$EC't bi'#$F2' '#$F0'ang '#$F0#$FD#$F5#$F2'c c'#$E0
    + 'i '#$F0#$E3#$F2't'#$82'Cho'#$F2'n ph'#$E2'n v'#$F9'ng '#$F0#$EA#$D2' c'#$E0
    + 'i',
    ' OS/2-0. '#$D0#$EA#$D2' ta'#$F2'o ph'#$E2'n v'#$F9'ng HPFS, ha'#$DE'y cho'#$F2
    + 'n dung l'#$FD#$F5#$F2'ng tr'#$F4#$EC'ng, nh'#$E2#$F2'p k'#$ED'ch th'#$FD
    + #$F5#$EC'c theo MB r'#$F4#$CC'i cho'#$F2'n Ta'#$F2'o.!Kh'#$F4'ng c'#$F3
    + ' '#$F0'i'#$DE'a c'#$FD#$EC'ng IDE hay SATA.'#$05#$D0'i'#$DE'a )Ph'#$E2
    + 'n v'#$F9'ng / loa'#$F2'i / '#$F4#$D2' '#$F0'i'#$DE'a / k'#$ED'ch th'#$FD
    + #$F5#$EC'c'#$11'K'#$ED'ch th'#$FD#$F5#$EC'c (MB):'#$15'Ph'#$E2'n v'#$F9
    + 'ng '#$F0'a'#$DE' cho'#$F2'n: '#$05#$F0'i'#$DE'a '#$10'H'#$EA#$F2' th'#$F4
    + #$EC'ng t'#$EA#$F2'p:'#$0E'N',
    'ha'#$DE'n '#$F4#$D2' '#$F0'i'#$DE'a:=Ca'#$D2'nh b'#$E1'o: '#$F0'i'#$F2
    + 'nh da'#$F2'ng se'#$DE' x'#$F3'a mo'#$F2'i d'#$FD#$DE' li'#$EA#$F2'u tr'#$EA
    + 'n ph'#$E2'n v'#$F9'ng.,Cho'#$F2'n c'#$E1'c th'#$E0'nh ph'#$E2#$CC'n OS/2-0 '#$F0
    + #$EA#$D2' c'#$E0'i v'#$E0'o '#$F4#$D2' '#$12'Dung l'#$FD#$F5#$F2'ng c'#$E2
    + #$CC'n: '#$10'Dung l'#$FD#$F5#$F2'ng c'#$F3': !'#$D0'ang chuy'#$EA#$D2'n t'#$EA
    + #$F2'p v'#$E0'o '#$F0'i'#$DE'a c'#$FD#$EC'ng.'#$11'Vui lo'#$CC'ng ch'#$F5
    + #$CC'...'#$10'T'#$EA#$F2'p hi'#$EA#$F2'n ta'#$F2'i:'#$14'C'#$E0'i '#$F0
    + #$E3#$F2't th'#$E2#$EC't ba'#$F2'i.'#$19#$D0'a'#$DE' c'#$E0'i',
    ' '#$F0#$E3#$F2't xong OS/2-0.'#$10' t'#$EA#$F2'p '#$F0'a'#$DE' ch'#$E9
    + 'p (='#$D0'i'#$DE'a c'#$FD#$EC'ng gi'#$F5#$CC' kh'#$F5#$D2'i '#$F0#$F4#$F2
    + 'ng OS/2-0: ph'#$E2'n v'#$F9'ng % se'#$DE' l'#$E0' '#$F4#$D2' C:.'#$8C'Ha'#$DE
    + 'y l'#$E2#$EC'y CD-ROM ra kho'#$D2'i '#$F4#$D2' v'#$E0' cho'#$F2'n Kh'#$F5
    + #$D2'i '#$F0#$F4#$F2'ng la'#$F2'i. Ng'#$F4'n ng'#$FD#$DE' (%) v'#$E0' c'#$E1
    + 'c thi'#$EA#$EC't l'#$E2#$F2'p kh'#$E1'c c'#$F3' th'#$EA#$D2' '#$F0#$F4
    + #$D2'i sau trong Thi'#$EA#$EC't l'#$E2#$F2'p h'#$EA#$F2' th'#$F4#$EC'ng.'#$19
    + 'Ba'#$D2'ng ph'#$E2'n v'#$F9'ng',
    ' '#$F0'a'#$DE' '#$F0#$E2#$CC'y.#M'#$F4#$F2't ph'#$E2'n v'#$F9'ng c'#$E2
    + #$CC'n '#$ED't nh'#$E2#$EC't 16 MB.'#$0E'L'#$F4#$DE'i ghi '#$F0'i'#$DE'a.#Ha'#$DE
    + 'y cho'#$F2'n m'#$F4#$F2't v'#$F9'ng tr'#$F4#$EC'ng tr'#$FD#$F5#$EC'c.'#$0E
    + 'X'#$F3'a ph'#$E2'n v'#$F9'ng $Mo'#$F2'i d'#$FD#$DE' li'#$EA#$F2'u tr'#$EA
    + 'n '#$F0#$F3' se'#$DE' bi'#$F2' m'#$E2#$EC't.a'#$D0#$E2#$CC'u '#$F0'i'#$DE
    + 'a pha'#$D2'i tr'#$F4#$EC'ng (2 MB) cho v'#$F9'ng kh'#$F5#$D2'i '#$F0#$F4
    + #$F2'ng OS/2-0: ha'#$DE'y x'#$F3'a r'#$F4#$CC'i ta'#$F2'o la'#$F2'i c'#$E1
    + 'c ph'#$E2'n v'#$F9'ng.BCho'#$F2'n ',
    'm'#$F4#$F2't ph'#$E2'n v'#$F9'ng HPFS (07h) ho'#$E3#$F2'c ta'#$F2'o m'#$F5
    + #$EC'i trong v'#$F9'ng tr'#$F4#$EC'ng.'#$1D#$D0'i'#$F2'nh da'#$F2'ng th'#$E2
    + #$EC't ba'#$F2'i (l'#$F4#$DE'i I'#$D0'i'#$DE'a c'#$FD#$EC'ng '#$F0#$E2#$CC
    + 'u ti'#$EA'n kh'#$F4'ng co'#$CC'n ch'#$F4#$DE' tr'#$F4#$EC'ng: ha'#$DE'y d'#$F9
    + 'ng c'#$E0'i '#$F0#$E3#$F2't n'#$E2'ng cao.'#$16' kh'#$F4'ng c'#$F3' tr'#$EA
    + 'n CD-ROM.&V'#$F9'ng kh'#$F5#$D2'i '#$F0#$F4#$F2'ng ('#$F0#$E2#$CC'u '#$F0
    + 'i'#$DE'a) qu'#$E1' nho'#$D2'.'#$12' kh'#$F4'ng '#$F0'o'#$F2'c '#$F0#$FD
    + #$F5#$F2'c.'#$11'Kh'#$F4'ng ch',
    #$E9'p '#$F0#$FD#$F5#$F2'c  '#$D0'i'#$DE'a '#$F0#$E2#$CC'y ho'#$E3#$F2'c bi'#$F2
    + ' ch'#$F4#$EC'ng ghi: '#$1B'Kh'#$F4'ng ghi '#$F0#$FD#$F5#$F2'c CONFIG.SYS.'#$1A
    + 'V'#$F9'ng kh'#$F5#$D2'i '#$F0#$F4#$F2'ng cu'#$D2'a '#$F0'i'#$DE'a'#$B0
    + 'Cho'#$F2'n bi'#$EA#$D2'u t'#$FD#$F5#$F2'ng ho'#$E3#$F2'c t'#$EA'n cu'#$D2
    + 'a l'#$FD#$F2'a cho'#$F2'n '#$F0#$EA#$D2' xem c'#$E1'c gi'#$E1' tri'#$F2
    + '; tr'#$FD#$F5#$CC'ng c'#$F3' mu'#$DE'i t'#$EA'n '#$F0#$FD#$F5#$F2'c '#$F0
    + #$F4#$D2'i b'#$E3#$CC'ng ph'#$ED'm mu'#$DE'i t'#$EA'n. Ng'#$F4'n ng'#$FD
    + #$DE' tr'#$F5#$D2' th'#$E0'nh SET LANGUAGE= tr',
    'ong t'#$EA#$F2'p CONFIG.SYS.'#$86'OS/2-0 '#$F0#$FD#$F5#$F2'c c'#$E0'i v'#$E0
    + 'o m'#$F4#$F2't ph'#$E2'n v'#$F9'ng HPFS ch'#$ED'nh (07h). 4 MB '#$F0#$E2
    + #$CC'u cu'#$D2'a '#$F0'i'#$DE'a '#$F0#$EA#$D2' tr'#$F4#$EC'ng cho v'#$F9
    + 'ng kh'#$F5#$D2'i '#$F0#$F4#$F2'ng (OS2LDR, OS2KRNL, HPFS.IFS).'#$B2'M'#$E3
    + #$F2'c '#$F0'i'#$F2'nh l'#$E0' HPFS, h'#$EA#$F2' th'#$F4#$EC'ng t'#$EA#$F2
    + 'p cu'#$D2'a OS/2. NTFS gi'#$FA'p chia se'#$D2' t'#$EA#$F2'p v'#$F5#$EC
    + 'i Windows v'#$E0' Linux; OS/2',
    '-0 kh'#$F5#$D2'i '#$F0#$F4#$F2'ng '#$F0#$FD#$F5#$F2'c t'#$FD#$CC' ca'#$D2
    + ' hai. Kh'#$F4'ng '#$F0'i'#$F2'nh da'#$F2'ng: c'#$E0'i la'#$F2'i m'#$E0
    + ' v'#$E2#$DE'n gi'#$FD#$DE' t'#$EA#$F2'p.$D'#$F9'ng chu'#$F4#$F2't ho'#$E3
    + #$F2'c ph'#$ED'm Tab v'#$E0' Enter.,Tho'#$E1't c'#$E0'i '#$F0#$E3#$F2't v'#$E0
    + ' kh'#$F5#$D2'i '#$F0#$F4#$F2'ng la'#$F2'i m'#$E1'y t'#$ED'nh?;'#$D0'i'#$F2
    + 'nh da'#$F2'ng ph'#$E2'n v'#$F9'ng? Mo'#$F2'i d'#$FD#$DE' li'#$EA#$F2'u tr'#$EA
    + 'n '#$F0#$F3' se'#$DE' bi'#$F2' m'#$E2#$EC't.#'#$D0'ang '#$F0'i'#$F2'nh da'#$F2
    + 'ng, vui lo'#$CC'ng ch'#$F5,
    #$CC'...'#$03'T'#$A1'r'#$09'M'#$82'archl'#$A0'r'#$06'Teanga'#$04'Luch'#$16
    + 'Calafoirt shraitheacha'#$0E'Pr'#$A1'omhsc'#$A0'ile'#$A0'n'#$14'Sc'#$A0
    + 'ile'#$A0'n t'#$A0'naisteach'#$1A'Ardbhainist'#$A1'ocht cumhachta'#$10'Taca'#$A1
    + 'ocht PCMCIA'#$10'Tiom'#$A0'nt'#$A0'n CD-ROM'#$08'Print'#$82'ir'#$11'Taca'#$A1
    + 'ocht ilmhe'#$A0'n'#$13'Oiri'#$A3'naitheoir SCSI'#$18'N'#$A1'l taca'#$A1
    + 'ocht suite'#$A0'ilte'#$19'Gl'#$82'as pointe'#$A0'la PS/2 (tm)'#$08'Gan l',
    'uch'#$08'dathanna'#$04'Dada'#$14'Taca'#$A1'ocht suite'#$A0'ilte'#$04'Eile'#$0C
    + 'Gan print'#$82'ir'#$12'Brath uathoibr'#$A1'och'#$0F'Suite'#$A0'il OS/2-0'#$04
    + 'Siar'#$07'Cabhair'#$0B'Leathnaithe'#$09'Sp'#$A0's saor'#$0A'intosaithe'#$08
    + 'Cealaigh'#$06'F'#$A0'ilte'#$15'Cumra'#$A1'ocht an Ch'#$A2'rais'#$18'Deighilt an Diosca Chrua'#$09
    + 'Form'#$A0'idi'#$A3#$19'Roghnaigh Comhph'#$A0'irteanna'#$12'Comhaid '#$A0
    + ' nAistri',
    #$A3#$15'Suite'#$A0'il Cr'#$A1'ochnaithe'#$0E'Suite'#$A0'il '#$90'asca'#$0B
    + 'Ardsuite'#$A0'il'#$05'Scoir'#$09'Cruthaigh'#$06'Scrios'#$1B'Suite'#$A0
    + 'il ar an deighilt seo'#$14'An ch'#$82'ad diosca eile,HPFS - C'#$A2'ras comhad ardfheidhm'#$A1
    + 'ochta (molta)3NTFS - comhroinnte le Windows agus Linux (NTFS.IFS)<FAT32 - inl'#$82
    + 'ite i ngach '#$A0'it: DOS, ',
    'Windows, Linux (FAT32.IFS)>N'#$A0' form'#$A0'idigh: coinnigh na comhaid at'#$A0
    + ' ann (HPFS, NTFS, FAT32)'#$0A'Form'#$A0'idigh#Bunch'#$A2'ras agus Presentation Manager&Deasc (Workplace Shell) agus LaunchPad!F'#$A2
    + 'ntais (ATTRIB, XCOPY, EDLIN...)-R'#$A1'omhchl'#$A0'ir t'#$A0'st'#$A0'la leabharlainne (TEST*.EXE',
    ')!Diosca f'#$A1'or'#$A3'il sa chuimhne (4 MB)8Cluich'#$A1' (Klondike, Ficheall, Astromancie, Onirologie...)7Ilmhe'#$A0
    + 'in (Fuaim Dhigiteach, Seinnteoir MP3, Notator...)?L'#$A1'onr'#$A3' TCP/IP (PRO/1000, PCnet ; Outlink, tiom'#$A0
    + 'nt'#$A0'in SMB, PING)'#$08'Suite'#$A0'il'#$08'Atosaigh'#$10'F'#$A0'ilte go OS/2-0xSuite'#$A0,
    'lann an r'#$A1'omhchl'#$A0'r seo OS/2-0 ar dhiosca crua de do r'#$A1'omhaire. Tos'#$A2
    + 'idh OS/2-0 ansin '#$A2'n diosca crua, gan an CD-ROM.'#$E7'Suite'#$A0'il '#$90
    + 'asca: '#$A3's'#$A0'ideann OS/2-0 an ch'#$82'ad diosca crua (deighilt HPFS at'#$A0
    + ' ann n'#$A2' an sp'#$A0's saor ar fad) agus na roghanna r'#$82'amhshocraithe. Ards',
    'uite'#$A0'il: deighileann tusa an diosca agus roghna'#$A1'onn t'#$A3' an form'#$A0
    + 'idi'#$A3' agus na comhph'#$A0'irteanna.*N'#$A1'or aims'#$A1'odh aon diosca crua IDE n'#$A0
    + ' SATA.'#$80'M'#$A0' t'#$A0' na roghanna crua-earra'#$A1' agus t'#$A1're seo a leanas ceart, roghnaigh OK. Chun rogha a athr'#$A3
    + ', roghnaigh an deilbh'#$A1'n in',
    ' aice l'#$82'i.'#$0D'Logchaighde'#$A0'n'#$05'C'#$A2'ras%Forimeallaigh suite'#$A0
    + 'ilte faoi l'#$A0'thair'#$8F'Roghnaigh an deighilt ina suite'#$A0'lfar OS/2-0. Chun deighilt HPFS a chruth'#$A3
    + ', roghnaigh sp'#$A0's saor, iontr'#$A0'il a m'#$82'id in MB agus roghnaigh Cruthaigh.'#$1C
    + 'Gan diosca crua IDE n'#$A0' SATA.'#$07'Diosca $Deig',
    'hilt / cine'#$A0'l / tiom'#$A0'nt'#$A0'n / m'#$82'id'#$0A'M'#$82'id (MB):'#$15
    + 'Deighilt roghnaithe: '#$07'diosca '#$0D'C'#$A2'ras comhad:'#$15'Lip'#$82
    + 'ad an imleabhair:ARabhadh: scriosann an form'#$A0'idi'#$A3' na sonra'#$A1
    + ' go l'#$82'ir ar an deighilt.>Roghnaigh na comhph'#$A0'irteanna OS/2-0 le suite'#$A0
    + 'il ar thiom'#$A0'nt'#$A0'n '#$12'Sp'#$A0's riachtanac',
    'h: '#$0E'Sp'#$A0's ar f'#$A0'il: +Comhaid '#$A0' n-aistri'#$A3' go dt'#$A1
    + ' do dhiosca crua.'#$13'Fan, le do thoil...'#$0E'Comhad reatha:'#$16'Theip ar an tsuite'#$A0
    + 'il. T'#$A0' suite'#$A0'il OS/2-0 cr'#$A1'ochnaithe.'#$14' comhad c'#$A2
    + 'ipe'#$A0'ilte (KTosa'#$A1'onn an diosca crua OS/2-0 anois: beidh an deighilt % ina tiom'#$A0
    + 'nt'#$A0'n C:.'#$90'Bai',
    'n an CD-ROM as an tiom'#$A0'nt'#$A0'n, ansin roghnaigh Atosaigh. Is f'#$82
    + 'idir an teanga (%) agus na socruithe eile a athr'#$A3' n'#$A1'os d'#$82
    + 'ana'#$A1' i Socr'#$A3' an Ch'#$A2'rais.'#$1B'T'#$A0' t'#$A0'bla na ndeighilt'#$A1
    + ' l'#$A0'n.)Teasta'#$A1'onn 16 MB ar a laghad '#$A2' dheighilt.!Earr'#$A0
    + 'id agus an diosca '#$A0' scr'#$A1'obh.'#$1C'Roghnaig',
    'h sp'#$A0's saor ar dt'#$A3's.'#$13'Scrios an deighilt '#$1B'Caillfear a sonra'#$A1
    + ' go l'#$82'ir.wCaithfidh t'#$A3's an diosca a bheith saor (2 MB) do limist'#$82
    + 'ar tosaithe OS/2-0: scrios na deighilt'#$A1' agus cruthaigh ar'#$A1's iad.>Roghnaigh deighilt HPFS (07h), n'#$A2
    + ' cruthaigh ceann i sp'#$A0's saor.!Th',
    'eip ar an bhform'#$A0'idi'#$A3' (earr'#$A0'id <N'#$A1'l sp'#$A0's saor ar an gc'#$82
    + 'ad diosca crua: '#$A3's'#$A0'id an Ardsuite'#$A0'il.'#$19' gan aimsi'#$A3
    + ' ar an CD-ROM.1T'#$A0' an limist'#$82'ar tosaithe (t'#$A3's an diosca) r'#$A2
    + 'bheag.'#$15' n'#$A1' f'#$82'idir '#$82' a l'#$82'amh.'#$1D'N'#$A1' f'#$82
    + 'idir c'#$A2'ip a dh'#$82'anamh de +T'#$A0' an diosca l'#$A0'n n'#$A2' n'#$A1
    + ' f'#$82'idir scr',
    #$A1'obh air: '#$1F'N'#$A1' f'#$82'idir CONFIG.SYS a scr'#$A1'obh.'#$1C
    + 'Limist'#$82'ar tosaithe an diosca'#$B5'Roghnaigh deilbh'#$A1'n n'#$A2' teideal rogha chun a luachanna a fheice'#$A0
    + 'il; athra'#$A1'onn na r'#$82'ims'#$A1' a bhfuil saigheada acu leis na saigheada. Scr'#$A1
    + 'obhtar an teanga mar SET LANGUAGE= in CONFIG.SYS.'#$8C,
    'Suite'#$A0'iltear OS/2-0 ar phr'#$A1'omhdheighilt HPFS (07h). Fanann an ch'#$82
    + 'ad 4 MB den diosca saor don limist'#$82'ar tosaithe (OS2LDR, OS2KRNL, HPFS.IFS).'#$BC
    + 'Is '#$82' HPFS, c'#$A2'ras comhad OS/2, an r'#$82'amhshocr'#$A3'. '#$90
    + 'asca'#$A1'onn NTFS comhroinnt comhad le Windows agus Linux; tosa'#$A1'onn OS',
    '/2-0 '#$A2' cheachtar acu. N'#$A0' form'#$A0'idigh: athshuite'#$A0'il agus coinnigh na comhaid.!'#$E9
    + 's'#$A0'id an luch, n'#$A2' Tab agus Enter./Scoir den tsuite'#$A0'il agus atosaigh an r'#$A1
    + 'omhaire?3Form'#$A0'idigh an deighilt? Caillfear a sonra'#$A1' go l'#$82
    + 'ir.%Form'#$A0'idi'#$A3' ar si'#$A3'l, fan le do thoil...'#$06'Pajji'#$BE,
    #$08'Tastiera'#$06'Lingwa'#$04'Maws'#$1C'Appo'#$E5#$E5' g'#$E8'all-apparat serjali'#$0E
    + 'Skrin primarju'#$10'Skrin sekondarju'#$1B#$E4'estjoni tal-ener'#$E5'ija (APM)'#$0D
    + 'Appo'#$E5#$E5' PCMCIA'#$19'Appo'#$E5#$E5' g'#$E8'ad-drajvs CD-ROM'#$07
    + 'Printer'#$13'Appo'#$E5#$E5' multimedjali'#$1C'Appo'#$E5#$E5' g'#$E8'all-adattaturi SCSI'#$17
    + 'L-ebda appo'#$E5#$E5' installat'#$19'Apparat tal-ippuntar P',
    'S/2'#$0B'L-ebda maws'#$06'kuluri'#$04'Xejn'#$10'Appo'#$E5#$E5' installat'#$05
    + 'Ie'#$E8'or'#$0E'L-ebda printer'#$12'Sejbien awtomatiku'#$19'Installazzjoni ta'#39
    + ' OS/2-0'#$04'Lura'#$08'G'#$E8'ajnuna'#$06'Esti'#$BE'a'#$0D'Spazju liberu'#$0C
    + 'jista'#39' jibda'#$0A'Ikkan'#$91'ella'#$06'Mer'#$E8'ba'#$1B'Konfigurazzjoni tas-Sistema'#$13
    + 'Qsim tad-Diska Ebsa'#$0A'Formattjar'#$14'Ag'#$E8#$BE'el il-Komponen',
    'ti'#$16'Trasferiment tal-Fajls'#$14'Installazzjoni Lesta'#$14'Installazzjoni Fa'#$91
    + 'li'#$18'Installazzjoni Avvanzata'#$05'O'#$E8'ro'#$E5#$05'O'#$E8'loq'#$06
    + #$E7'assar'#$1F'Installa fuq din il-partizzjoni'#$11'Id-diska li jmiss?HPFS - Sistema ta'#39
    + ' fajls ta'#39' prestazzjoni g'#$E8'olja (rakkomandata)-NTFS - maqsuma ma'#39
    + ' Windows u',
    ' Linux (NTFS.IFS);FAT32 - tinqara kullimkien: DOS, Windows, Linux (FAT32.IFS):Tifformattjax: '#$BE
    + 'omm il-fajls e'#$BE'istenti (HPFS, NTFS, FAT32)'#$0B'Ifformattja#Sistema ba'#$BE
    + 'i u Presentation Manager%Desktop (Workplace Shell) u LaunchPad%Utilitajiet (ATTRIB, XCOPY, EDL',
    'IN...),Programmi tat-test tal-libreriji (TEST*.EXE)!Diska virtwali fil-memorja (4 MB)ALog'#$E8
    + 'ob u divertiment (Klondike, '#$92'ess, Astromancie, Onirologie...)@Multimedja (Awdjo Di'#$E5
    + 'itali, Plejer MP3, Notator, kards tal-'#$E8'oss)<Netwerk TCP/IP (PRO/1000, PCnet ; Out',
    'link, drajvs SMB, PING)'#$08'Installa'#$0E'Ibda mill-'#$E5'did'#$0F'Mer'#$E8
    + 'ba f'#39'OS/2-0'#$80'Dan il-programm jinstalla OS/2-0 fuq diska ebsa tal-kompjuter tieg'#$E8
    + 'ek. Imbag'#$E8'ad OS/2-0 jibda mid-diska ebsa, ming'#$E8'ajr is-CD-ROM.'#$DC
    + 'Installazzjoni Fa'#$91'li: OS/2-0 ju'#$BE'a l-ewwel diska ebsa (partizz',
    'joni HPFS e'#$BE'istenti jew l-ispazju liberu kollu) u l-g'#$E8'a'#$BE
    + 'liet predefiniti. Installazzjoni Avvanzata: int taqsam id-diska u tag'#$E8
    + #$BE'el il-formattjar u l-komponenti.*Ma nstabet l-ebda diska ebsa IDE jew SATA.|Jekk l-g'#$E8
    + 'a'#$BE'liet tal-hardware u tal-pajji'#$BE' li '#$E5'ejjin',
    ' huma korretti, ag'#$E8#$BE'el OK. Biex tibdel g'#$E8'a'#$BE'la, ag'#$E8
    + #$BE'el l-ikona ta'#39' '#$E8'dejha.'#$08'Lokalit'#$85#$07'Sistema'#$1E
    + 'Periferali installati b'#$E8'alissa'#$93'Ag'#$E8#$BE'el il-partizzjoni fejn se ji'#$E5
    + 'i installat OS/2-0. Biex to'#$E8'loq partizzjoni HPFS, ag'#$E8#$BE'el spazju liberu, da'#$E8
    + #$E8'al id-daqs tieg'#$E8'u f'#39'MB ',
    'u ag'#$E8#$BE'el O'#$E8'loq.'#$1F'L-ebda diska ebsa IDE jew SATA.'#$06
    + 'Diska  Partizzjoni / tip / drajv / daqs'#$0A'Daqs (MB):'#$16'Partizzjoni mag'#$E8
    + #$BE'ula: '#$06'diska '#$12'Sistema ta'#39' fajls:'#$13'Tikketta tal-volum:?Twissija: il-formattjar i'#$E8
    + 'assar id-data kollha tal-partizzjoni.CAg'#$E8#$BE'el il-komponenti t',
    'a'#39' OS/2-0 li se ji'#$E5'u installati fuq id-drajv '#$10'Spazju me'#$E8
    + 'tie'#$E5': '#$14'Spazju disponibbli: 7Il-fajls qed ji'#$E5'u trasferiti fuq id-diska ebsa tieg'#$E8
    + 'ek.'#$0E'Stenna ftit...'#$0E'Fajl kurrenti:'#$19'L-installazzjoni falliet.%L-installazzjoni ta'#39
    + ' OS/2-0 tlestiet.'#$12' fajls ikkupjati (EI',
    'ssa d-diska ebsa tibda OS/2-0: il-partizzjoni % se tkun id-drajv C:.'#$99
    + 'O'#$E8'ro'#$E5' is-CD-ROM mid-drajv, imbag'#$E8'ad ag'#$E8#$BE'el Ibda mill-'#$E5
    + 'did. Il-lingwa (%) u s-settings l-o'#$E8'ra jistg'#$E8'u jinbidlu aktar tard fil-Konfigurazzjoni tas-Sistema.'#39
    + 'It-tabella tal-partizzjonijiet ',
    'mimlija.%Partizzjoni te'#$E8'tie'#$E5' mill-inqas 16 MB.'#$1D#$BD'ball fil-kitba fuq id-diska.'#$1D
    + 'L-ewwel ag'#$E8#$BE'el spazju liberu.'#$16#$E7'assar il-partizzjoni "Id-data kollha tag'#$E8
    + 'ha se tintilef.tIl-bidu tad-diska jrid ikun liberu (2 MB) g'#$E8'a'#$BE
    + '-'#$BE'ona tal-bidu ta'#39' OS/2-0: '#$E8'assar il-partiz',
    'zjonijiet u er'#$E5'a'#39' o'#$E8'loqhom.@Ag'#$E8#$BE'el partizzjoni HPFS (07h), jew o'#$E8
    + 'loq wa'#$E8'da fi spazju liberu.'#$1B'Il-formattjar falla ('#$BE'ball MM'#39
    + 'hemmx spazju liberu fuq l-ewwel diska ebsa: u'#$BE'a l-Installazzjoni Avvanzata.'#$19
    + ' ma nstabx fuq is-CD-ROM.1I'#$BE'-'#$BE'ona tal-bidu (il-bidu tad',
    '-diska) '#$BE'g'#$E8'ira wisq.'#$13' ma jistax jinqara.'#$18'Ma jistax ji'#$E5
    + 'i kkupjat: )Id-diska mimlija jew ma tistax tinkiteb: '#$1E'Ma jistax jinkiteb CONFIG.SYS.'#$17
    + #$BD'ona tal-bidu tad-diska'#$99'Ag'#$E8#$BE'el l-ikona jew it-titlu ta'#39
    + ' g'#$E8'a'#$BE'la biex tara l-valuri tag'#$E8'ha; il-postijiet bil-vle'#$E5
    + 'e'#$E5' j',
    'inbidlu bil-vle'#$E5'e'#$E5'. Il-lingwa ssir SET LANGUAGE= f'#39'CONFIG.SYS.'#$90
    + 'OS/2-0 ji'#$E5'i installat fuq partizzjoni primarja HPFS (07h). L-ewwel 4 MB tad-diska jibqg'#$E8
    + 'u liberi g'#$E8'a'#$BE'-'#$BE'ona tal-bidu (OS2LDR, OS2KRNL, HPFS.IFS).'#$C3
    + 'HPFS, is-sistema ta'#39' fajls ta'#39' OS/2, hija l-g'#$E8,
    'a'#$BE'la predefinita. NTFS jag'#$E8'milha e'#$E8'fef taqsam fajls ma'#39
    + ' Windows u Linux; OS/2-0 jibda minn kull wa'#$E8'da. Tifformattjax: er'#$E5
    + 'a'#39' installa u '#$BE'omm il-fajls.'#$1C'U'#$BE'a l-maws, jew Tab u Enter.6To'#$E8
    + 'ro'#$E5' mill-installazzjoni u ter'#$E5'a'#39' tibda l-kompjuter?>Tifformattja l-parti',
    'zzjoni? Id-data kollha tag'#$E8'ha se tintilef."Formattjar g'#$E8'addej, stenna ftit...');
  NxOfs : Array[0..3773] Of LongInt = (
    0, 4, 12, 17, 22, 47, 60, 75, 99, 113, 127, 137,
    167, 191, 213, 234, 243, 248, 257, 279, 288, 313, 336, 353,
    359, 367, 374, 386, 395, 401, 409, 425, 444, 452, 468, 484,
    503, 517, 533, 542, 552, 558, 581, 592, 638, 688, 751, 803,
    816, 851, 889, 924, 965, 997, 1056, 1122, 1197, 1209, 1224, 1242,
    1355, 1531, 1575, 1674, 1689, 1697, 1724, 1851, 1885, 1892, 1921, 1932,
    1951, 1958, 1972, 1985, 2035, 2088, 2109, 2125, 2161, 2189, 2203, 2228,
    2265, 2287, 2344, 2456, 2476, 2507, 2528, 2554, 2570, 2595, 2689, 2749,
    2780, 2846, 2871, 2905, 2922, 2939, 2970, 2994, 3012, 3131, 3257, 3413,
    3450, 3500, 3547, 3578, 3586, 3597, 3602, 3608, 3640, 3654, 3673, 3710,
    3730, 3750, 3758, 3795, 3822, 3851, 3877, 3887, 3894, 3899, 3925, 3931,
    3954, 3976, 3998, 4004, 4010, 4019, 4034, 4043, 4049, 4061, 4087, 4113,
    4125, 4145, 4168, 4190, 4208, 4230, 4236, 4243, 4250, 4272, 4285, 4345,
    4391, 4450, 4510, 4521, 4560, 4603, 4646, 4695, 4727, 4789, 4850, 4921,
    4932, 4944, 4965, 5084, 5293, 5330, 5447, 5468, 5476, 5509, 5648, 5678,
    5684, 5716, 5729, 5742, 5748, 5765, 5781, 5834, 5896, 5915, 5931, 5973,
    5992, 6004, 6034, 6067, 6085, 6152, 6295, 6326, 6355, 6382, 6413, 6436,
    6473, 6589, 6649, 6687, 6764, 6789, 6844, 6868, 6890, 6928, 6961, 6987,
    7152, 7289, 7479, 7526, 7578, 7641, 7673, 7678, 7685, 7692, 7699, 7727,
    7746, 7766, 7792, 7806, 7823, 7834, 7852, 7877, 7906, 7918, 7931, 7938,
    7942, 7960, 7967, 7993, 8013, 8035, 8042, 8048, 8055, 8068, 8079, 8089,
    8100, 8125, 8149, 8160, 8183, 8208, 8229, 8248, 8270, 8275, 8280, 8290,
    8320, 8333, 8387, 8435, 8491, 8555, 8563, 8602, 8643, 8679, 8730, 8761,
    8822, 8891, 8960, 8970, 8979, 8998, 9123, 9334, 9375, 9514, 9536, 9544,
    9578, 9731, 9757, 9763, 9796, 9807, 9831, 9837, 9857, 9877, 9940, 10008,
    10026, 10045, 10090, 10101, 10116, 10143, 10179, 10198, 10263, 10407, 10440, 10478,
    10506, 10542, 10564, 10594, 10715, 10786, 10818, 10897, 10915, 10968, 10987, 11005,
    11045, 11076, 11102, 11261, 11412, 11603, 11641, 11698, 11756, 11785, 11792, 11803,
    11809, 11813, 11841, 11855, 11870, 11902, 11920, 11938, 11944, 11977, 12006, 12031,
    12055, 12064, 12069, 12075, 12095, 12102, 12127, 12149, 12176, 12183, 12189, 12199,
    12216, 12228, 12237, 12249, 12271, 12300, 12313, 12331, 12349, 12370, 12394, 12415,
    12421, 12428, 12436, 12464, 12478, 12536, 12585, 12642, 12703, 12714, 12752, 12797,
    12840, 12887, 12920, 12980, 13046, 13112, 13123, 13139, 13160, 13279, 13486, 13524,
    13644, 13664, 13671, 13702, 13854, 13885, 13891, 13928, 13943, 13964, 13970, 13988,
    14005, 14062, 14115, 14134, 14153, 14186, 14200, 14221, 14247, 14287, 14308, 14369,
    14502, 14529, 14561, 14591, 14628, 14649, 14687, 14806, 14875, 14912, 14991, 15020,
    15068, 15092, 15114, 15159, 15192, 15218, 15379, 15517, 15699, 15730, 15781, 15842,
    15870, 15874, 15886, 15892, 15898, 15919, 15939, 15959, 15984, 15996, 16019, 16028,
    16054, 16076, 16096, 16114, 16124, 16130, 16140, 16155, 16159, 16184, 16208, 16225,
    16235, 16240, 16252, 16263, 16278, 16286, 16297, 16321, 16342, 16350, 16364, 16383,
    16398, 16413, 16431, 16438, 16442, 16449, 16469, 16483, 16529, 16584, 16648, 16714,
    16721, 16762, 16802, 16840, 16878, 16909, 16976, 17040, 17106, 17113, 17133, 17155,
    17276, 17467, 17506, 17638, 17643, 17655, 17679, 17820, 17850, 17856, 17885, 17896,
    17911, 17917, 17938, 17952, 17999, 18045, 18063, 18079, 18116, 18125, 18144, 18165,
    18193, 18215, 18271, 18408, 18429, 18461, 18483, 18509, 18528, 18558, 18661, 18721,
    18749, 18828, 18854, 18898, 18913, 18931, 18977, 19017, 19038, 19195, 19329, 19527,
    19566, 19627, 19676, 19697, 19702, 19715, 19722, 19730, 19760, 19772, 19791, 19822,
    19840, 19858, 19868, 19898, 19927, 19962, 19986, 20000, 20008, 20015, 20042, 20047,
    20083, 20104, 20127, 20132, 20140, 20151, 20167, 20178, 20184, 20197, 20219, 20246,
    20258, 20276, 20293, 20320, 20339, 20361, 20368, 20379, 20388, 20422, 20438, 20491,
    20536, 20595, 20652, 20664, 20704, 20755, 20803, 20847, 20881, 20951, 21010, 21080,
    21092, 21105, 21129, 21270, 21480, 21519, 21649, 21667, 21675, 21699, 21852, 21891,
    21899, 21937, 21951, 21975, 21983, 22000, 22015, 22080, 22140, 22161, 22180, 22216,
    22230, 22245, 22268, 22307, 22330, 22408, 22533, 22571, 22616, 22644, 22674, 22702,
    22733, 22870, 22940, 22971, 23062, 23087, 23143, 23160, 23185, 23238, 23272, 23301,
    23458, 23609, 23818, 23872, 23932, 23994, 24021, 24025, 24033, 24038, 24043, 24064,
    24078, 24091, 24115, 24127, 24139, 24148, 24174, 24192, 24209, 24229, 24238, 24244,
    24253, 24269, 24274, 24299, 24310, 24324, 24329, 24333, 24341, 24352, 24362, 24369,
    24376, 24390, 24412, 24420, 24434, 24453, 24471, 24482, 24496, 24507, 24513, 24523,
    24546, 24557, 24605, 24656, 24712, 24764, 24776, 24812, 24853, 24889, 24928, 24956,
    25019, 25080, 25149, 25161, 25173, 25200, 25310, 25486, 25523, 25624, 25643, 25650,
    25672, 25789, 25822, 25829, 25858, 25867, 25885, 25892, 25905, 25919, 25974, 26025,
    26039, 26054, 26090, 26110, 26124, 26144, 26174, 26190, 26249, 26363, 26387, 26418,
    26440, 26468, 26487, 26511, 26600, 26650, 26671, 26729, 26752, 26794, 26813, 26830,
    26864, 26891, 26912, 27039, 27168, 27326, 27358, 27406, 27450, 27477, 27483, 27489,
    27493, 27498, 27519, 27528, 27537, 27560, 27575, 27590, 27596, 27619, 27637, 27654,
    27670, 27679, 27686, 27690, 27704, 27708, 27727, 27741, 27754, 27760, 27765, 27772,
    27781, 27794, 27800, 27813, 27826, 27844, 27858, 27871, 27883, 27897, 27907, 27920,
    27926, 27932, 27938, 27954, 27964, 28007, 28051, 28107, 28159, 28165, 28199, 28242,
    28276, 28310, 28339, 28397, 28452, 28512, 28518, 28529, 28551, 28648, 28806, 28837,
    28919, 28934, 28940, 28959, 29063, 29090, 29096, 29122, 29133, 29147, 29153, 29166,
    29185, 29226, 29261, 29272, 29283, 29308, 29321, 29333, 29347, 29368, 29384, 29440,
    29543, 29562, 29587, 29607, 29627, 29644, 29666, 29754, 29799, 29819, 29874, 29893,
    29928, 29940, 29959, 29986, 30015, 30036, 30164, 30283, 30432, 30467, 30503, 30542,
    30562, 30566, 30574, 30579, 30584, 30604, 30618, 30634, 30654, 30668, 30682, 30690,
    30715, 30735, 30755, 30775, 30785, 30791, 30800, 30815, 30820, 30843, 30855, 30870,
    30875, 30882, 30892, 30901, 30911, 30921, 30931, 30946, 30968, 30977, 30990, 31012,
    31029, 31042, 31056, 31068, 31074, 31080, 31106, 31117, 31160, 31207, 31261, 31318,
    31332, 31367, 31407, 31444, 31484, 31514, 31575, 31636, 31705, 31718, 31733, 31759,
    31883, 32059, 32098, 32212, 32229, 32236, 32254, 32373, 32407, 32414, 32446, 32457,
    32475, 32482, 32496, 32510, 32569, 32624, 32637, 32650, 32690, 32714, 32729, 32747,
    32775, 32796, 32857, 32975, 33001, 33033, 33060, 33081, 33096, 33126, 33220, 33270,
    33297, 33364, 33386, 33428, 33448, 33467, 33505, 33534, 33555, 33699, 33837, 34007,
    34052, 34100, 34152, 34196, 34203, 34216, 34222, 34227, 34253, 34273, 34293, 34320,
    34337, 34354, 34363, 34395, 34420, 34446, 34464, 34475, 34482, 34488, 34508, 34514,
    34545, 34568, 34589, 34596, 34601, 34615, 34630, 34640, 34646, 34657, 34675, 34703,
    34712, 34736, 34752, 34777, 34796, 34816, 34824, 34835, 34842, 34870, 34886, 34936,
    34988, 35049, 35114, 35123, 35160, 35198, 35239, 35278, 35314, 35381, 35445, 35518,
    35528, 35540, 35558, 35675, 35919, 35959, 36095, 36116, 36125, 36154, 36322, 36354,
    36361, 36397, 36409, 36433, 36440, 36454, 36466, 36519, 36577, 36594, 36608, 36640,
    36657, 36672, 36696, 36731, 36749, 36824, 36973, 37000, 37037, 37054, 37090, 37110,
    37131, 37263, 37339, 37369, 37446, 37474, 37526, 37542, 37558, 37592, 37617, 37649,
    37827, 37975, 38170, 38222, 38275, 38318, 38345, 38352, 38364, 38371, 38379, 38405,
    38417, 38429, 38453, 38469, 38495, 38504, 38534, 38556, 38585, 38609, 38623, 38629,
    38639, 38658, 38666, 38695, 38712, 38729, 38737, 38745, 38755, 38768, 38785, 38791,
    38806, 38825, 38846, 38858, 38873, 38889, 38907, 38923, 38942, 38949, 38954, 38960,
    38982, 39000, 39052, 39104, 39166, 39224, 39231, 39269, 39309, 39344, 39376, 39408,
    39476, 39538, 39608, 39615, 39627, 39652, 39781, 39982, 40026, 40147, 40153, 40160,
    40194, 40328, 40366, 40374, 40407, 40420, 40439, 40447, 40462, 40476, 40535, 40588,
    40607, 40624, 40662, 40678, 40695, 40712, 40738, 40756, 40827, 40952, 40973, 41010,
    41036, 41072, 41087, 41114, 41200, 41258, 41288, 41366, 41394, 41433, 41454, 41476,
    41517, 41549, 41566, 41714, 41844, 42028, 42065, 42115, 42158, 42185, 42189, 42197,
    42202, 42207, 42225, 42236, 42247, 42273, 42286, 42299, 42306, 42329, 42349, 42367,
    42382, 42392, 42398, 42410, 42430, 42434, 42458, 42470, 42485, 42491, 42496, 42505,
    42514, 42529, 42535, 42542, 42559, 42580, 42591, 42603, 42618, 42635, 42648, 42664,
    42674, 42680, 42686, 42708, 42722, 42770, 42815, 42872, 42927, 42943, 42978, 43019,
    43058, 43099, 43134, 43196, 43258, 43319, 43328, 43342, 43359, 43487, 43658, 43696,
    43788, 43809, 43818, 43837, 43941, 43975, 43983, 44012, 44024, 44039, 44047, 44061,
    44074, 44127, 44177, 44189, 44200, 44240, 44259, 44269, 44289, 44314, 44332, 44401,
    44521, 44543, 44572, 44598, 44620, 44637, 44670, 44758, 44807, 44829, 44891, 44915,
    44956, 44966, 44979, 45016, 45038, 45059, 45202, 45338, 45493, 45531, 45580, 45639,
    45671, 45674, 45685, 45689, 45697, 45726, 45740, 45754, 45781, 45796, 45811, 45819,
    45851, 45876, 45896, 45921, 45932, 45944, 45948, 45966, 45972, 45993, 46011, 46025,
    46031, 46040, 46052, 46061, 46072, 46082, 46095, 46115, 46134, 46143, 46164, 46185,
    46201, 46213, 46232, 46237, 46243, 46247, 46266, 46278, 46324, 46371, 46433, 46486,
    46495, 46534, 46580, 46617, 46665, 46695, 46765, 46832, 46903, 46910, 46926, 46955,
    47084, 47287, 47324, 47442, 47463, 47468, 47496, 47625, 47656, 47662, 47691, 47704,
    47722, 47728, 47742, 47755, 47810, 47867, 47880, 47891, 47928, 47944, 47959, 47983,
    48007, 48025, 48097, 48230, 48253, 48282, 48303, 48332, 48355, 48387, 48484, 48539,
    48571, 48642, 48664, 48709, 48727, 48748, 48785, 48814, 48837, 49018, 49148, 49318,
    49375, 49430, 49489, 49518, 49524, 49535, 49541, 49546, 49579, 49599, 49616, 49647,
    49665, 49683, 49697, 49737, 49763, 49785, 49809, 49818, 49828, 49833, 49853, 49858,
    49886, 49908, 49924, 49930, 49938, 49950, 49963, 49978, 49987, 49994, 50017, 50044,
    50057, 50081, 50098, 50115, 50134, 50155, 50162, 50170, 50179, 50200, 50213, 50259,
    50304, 50360, 50416, 50427, 50466, 50509, 50554, 50595, 50631, 50702, 50780, 50848,
    50855, 50873, 50896, 51015, 51240, 51279, 51439, 51462, 51470, 51499, 51648, 51683,
    51691, 51726, 51738, 51762, 51770, 51785, 51796, 51855, 51906, 51922, 51939, 51975,
    51988, 52007, 52026, 52051, 52072, 52140, 52277, 52302, 52332, 52353, 52390, 52409,
    52440, 52549, 52617, 52646, 52726, 52750, 52793, 52817, 52840, 52883, 52913, 52936,
    53101, 53225, 53405, 53448, 53496, 53548, 53575, 53582, 53596, 53603, 53611, 53635,
    53647, 53659, 53683, 53699, 53723, 53732, 53760, 53782, 53807, 53829, 53843, 53849,
    53855, 53874, 53882, 53907, 53924, 53942, 53950, 53958, 53968, 53981, 53998, 54004,
    54019, 54038, 54061, 54073, 54088, 54102, 54121, 54138, 54158, 54165, 54171, 54177,
    54201, 54219, 54269, 54321, 54383, 54439, 54446, 54484, 54524, 54559, 54591, 54623,
    54691, 54752, 54825, 54832, 54847, 54872, 55001, 55209, 55252, 55371, 55377, 55384,
    55418, 55558, 55592, 55600, 55636, 55649, 55670, 55678, 55691, 55705, 55764, 55818,
    55837, 55854, 55890, 55905, 55922, 55940, 55967, 55983, 56057, 56183, 56206, 56253,
    56275, 56302, 56319, 56346, 56436, 56497, 56523, 56598, 56625, 56664, 56685, 56707,
    56748, 56780, 56797, 56945, 57077, 57255, 57292, 57346, 57391, 57417, 57424, 57432,
    57436, 57441, 57462, 57477, 57492, 57518, 57533, 57548, 57557, 57583, 57606, 57638,
    57661, 57671, 57676, 57687, 57712, 57722, 57750, 57766, 57786, 57797, 57803, 57814,
    57825, 57846, 57857, 57865, 57884, 57904, 57914, 57936, 57950, 57975, 57993, 58012,
    58027, 58039, 58052, 58080, 58094, 58135, 58189, 58254, 58310, 58328, 58368, 58410,
    58446, 58487, 58520, 58581, 58643, 58702, 58712, 58727, 58749, 58868, 59003, 59052,
    59169, 59192, 59201, 59222, 59331, 59370, 59378, 59408, 59422, 59442, 59450, 59464,
    59477, 59535, 59575, 59590, 59604, 59642, 59666, 59682, 59710, 59743, 59761, 59820,
    59915, 59937, 59968, 59995, 60028, 60048, 60080, 60183, 60254, 60279, 60346, 60372,
    60419, 60437, 60454, 60500, 60525, 60547, 60686, 60818, 60958, 61003, 61051, 61107,
    61146, 61150, 61158, 61163, 61168, 61192, 61206, 61221, 61244, 61258, 61272, 61280,
    61309, 61330, 61350, 61370, 61380, 61386, 61398, 61413, 61417, 61446, 61456, 61474,
    61479, 61483, 61493, 61505, 61516, 61525, 61532, 61547, 61568, 61575, 61588, 61607,
    61626, 61639, 61653, 61663, 61672, 61677, 61702, 61714, 61765, 61814, 61874, 61931,
    61942, 61979, 62020, 62056, 62093, 62121, 62185, 62246, 62317, 62329, 62345, 62374,
    62489, 62660, 62700, 62807, 62826, 62834, 62855, 62991, 63024, 63031, 63065, 63076,
    63094, 63101, 63115, 63131, 63187, 63235, 63249, 63263, 63301, 63316, 63330, 63352,
    63382, 63403, 63467, 63583, 63606, 63636, 63661, 63684, 63701, 63730, 63825, 63880,
    63904, 63965, 63989, 64033, 64050, 64071, 64112, 64140, 64160, 64296, 64426, 64599,
    64635, 64683, 64734, 64765, 64770, 64782, 64787, 64792, 64824, 64844, 64866, 64892,
    64913, 64942, 64950, 64975, 65003, 65036, 65057, 65067, 65075, 65080, 65108, 65116,
    65142, 65164, 65187, 65194, 65199, 65210, 65223, 65235, 65245, 65252, 65272, 65299,
    65311, 65330, 65351, 65372, 65395, 65420, 65430, 65436, 65448, 65477, 65493, 65542,
    65589, 65646, 65713, 65725, 65762, 65804, 65846, 65894, 65933, 66003, 66068, 66138,
    66150, 66166, 66184, 66315, 66544, 66585, 66722, 66739, 66747, 66777, 66939, 66965,
    66973, 67009, 67023, 67048, 67056, 67073, 67086, 67147, 67191, 67210, 67231, 67280,
    67295, 67311, 67338, 67377, 67401, 67466, 67619, 67644, 67685, 67711, 67741, 67764,
    67793, 67917, 67983, 68010, 68092, 68121, 68174, 68200, 68220, 68269, 68300, 68328,
    68488, 68646, 68837, 68871, 68925, 68979, 69017, 69022, 69031, 69037, 69041, 69069,
    69083, 69099, 69121, 69135, 69153, 69161, 69183, 69204, 69228, 69243, 69253, 69260,
    69266, 69284, 69290, 69315, 69339, 69362, 69370, 69376, 69384, 69396, 69408, 69415,
    69425, 69445, 69474, 69486, 69503, 69519, 69546, 69565, 69587, 69595, 69603, 69609,
    69640, 69651, 69698, 69742, 69799, 69860, 69869, 69905, 69947, 69981, 70025, 70055,
    70117, 70173, 70247, 70257, 70271, 70292, 70412, 70625, 70662, 70780, 70804, 70811,
    70831, 70976, 71008, 71014, 71053, 71069, 71087, 71093, 71104, 71115, 71171, 71229,
    71247, 71268, 71300, 71313, 71328, 71354, 71392, 71409, 71470, 71597, 71625, 71659,
    71681, 71705, 71723, 71750, 71865, 71928, 71959, 72031, 72058, 72108, 72125, 72143,
    72187, 72215, 72241, 72377, 72520, 72695, 72727, 72783, 72833, 72858, 72862, 72870,
    72875, 72880, 72900, 72911, 72924, 72945, 72959, 72973, 72980, 73004, 73024, 73048,
    73064, 73075, 73082, 73093, 73108, 73113, 73140, 73153, 73167, 73172, 73180, 73190,
    73201, 73211, 73217, 73224, 73239, 73258, 73265, 73276, 73292, 73310, 73321, 73334,
    73344, 73358, 73371, 73397, 73413, 73454, 73499, 73552, 73603, 73617, 73650, 73687,
    73722, 73762, 73792, 73850, 73911, 73972, 73979, 73989, 74006, 74107, 74218, 74256,
    74331, 74346, 74353, 74377, 74469, 74500, 74507, 74538, 74549, 74561, 74568, 74581,
    74593, 74634, 74676, 74691, 74706, 74745, 74770, 74786, 74804, 74830, 74847, 74905,
    74990, 75011, 75044, 75069, 75096, 75116, 75138, 75234, 75290, 75311, 75378, 75403,
    75437, 75453, 75473, 75506, 75534, 75551, 75660, 75780, 75892, 75933, 75976, 76018,
    76051, 76055, 76063, 76068, 76073, 76094, 76108, 76121, 76141, 76158, 76175, 76181,
    76207, 76229, 76245, 76263, 76276, 76282, 76292, 76306, 76311, 76333, 76346, 76362,
    76367, 76371, 76378, 76387, 76397, 76403, 76413, 76427, 76445, 76454, 76469, 76486,
    76497, 76508, 76519, 76524, 76531, 76540, 76560, 76569, 76616, 76666, 76728, 76784,
    76796, 76833, 76874, 76914, 76948, 76976, 77037, 77094, 77163, 77172, 77189, 77210,
    77322, 77489, 77525, 77645, 77661, 77666, 77682, 77790, 77822, 77827, 77853, 77864,
    77876, 77881, 77892, 77905, 77957, 78008, 78020, 78033, 78070, 78094, 78107, 78126,
    78154, 78174, 78229, 78353, 78380, 78414, 78438, 78458, 78473, 78506, 78602, 78650,
    78675, 78732, 78753, 78795, 78815, 78833, 78870, 78899, 78920, 79063, 79194, 79368,
    79411, 79458, 79508, 79541, 79546, 79553, 79559, 79564, 79588, 79599, 79610, 79627,
    79641, 79655, 79663, 79690, 79709, 79728, 79745, 79755, 79761, 79770, 79787, 79791,
    79814, 79827, 79845, 79851, 79855, 79864, 79873, 79881, 79889, 79901, 79914, 79931,
    79938, 79953, 79970, 79990, 80006, 80022, 80031, 80036, 80042, 80065, 80075, 80116,
    80162, 80223, 80277, 80288, 80323, 80363, 80404, 80440, 80470, 80535, 80591, 80659,
    80670, 80683, 80707, 80827, 80994, 81032, 81136, 81151, 81157, 81177, 81286, 81319,
    81325, 81351, 81362, 81374, 81380, 81392, 81405, 81460, 81511, 81525, 81537, 81579,
    81602, 81615, 81636, 81667, 81688, 81746, 81872, 81894, 81928, 81954, 81976, 81993,
    82022, 82110, 82154, 82173, 82231, 82256, 82297, 82319, 82339, 82378, 82409, 82426,
    82559, 82685, 82859, 82896, 82948, 82997, 83028, 83033, 83044, 83050, 83055, 83084,
    83097, 83113, 83146, 83161, 83176, 83185, 83218, 83236, 83262, 83289, 83299, 83305,
    83310, 83332, 83337, 83364, 83388, 83414, 83421, 83427, 83439, 83453, 83464, 83471,
    83478, 83499, 83530, 83543, 83560, 83580, 83602, 83619, 83643, 83651, 83658, 83663,
    83688, 83702, 83742, 83789, 83848, 83908, 83917, 83958, 83995, 84031, 84073, 84105,
    84167, 84237, 84303, 84312, 84329, 84345, 84468, 84682, 84726, 84843, 84865, 84872,
    84905, 85052, 85086, 85092, 85125, 85139, 85158, 85164, 85179, 85198, 85251, 85307,
    85326, 85345, 85381, 85398, 85412, 85441, 85487, 85510, 85576, 85701, 85730, 85765,
    85786, 85818, 85835, 85872, 85971, 86031, 86068, 86148, 86175, 86224, 86245, 86266,
    86311, 86347, 86371, 86523, 86666, 86840, 86877, 86929, 86988, 87019, 87027, 87038,
    87044, 87048, 87076, 87093, 87113, 87140, 87155, 87170, 87180, 87214, 87237, 87266,
    87294, 87303, 87309, 87316, 87338, 87342, 87369, 87390, 87416, 87421, 87430, 87440,
    87453, 87463, 87470, 87478, 87499, 87524, 87537, 87551, 87566, 87587, 87609, 87630,
    87637, 87646, 87656, 87684, 87695, 87745, 87792, 87849, 87910, 87921, 87960, 88006,
    88041, 88081, 88112, 88170, 88237, 88305, 88316, 88328, 88345, 88460, 88661, 88705,
    88816, 88835, 88842, 88876, 89020, 89052, 89058, 89092, 89106, 89123, 89129, 89145,
    89161, 89218, 89268, 89286, 89304, 89334, 89353, 89369, 89389, 89429, 89454, 89514,
    89637, 89663, 89693, 89715, 89744, 89762, 89792, 89895, 89957, 89986, 90059, 90083,
    90134, 90153, 90173, 90216, 90244, 90268, 90417, 90554, 90728, 90767, 90809, 90860,
    90893, 90900, 90911, 90917, 90923, 90951, 90965, 90980, 91017, 91035, 91053, 91063,
    91100, 91125, 91146, 91167, 91178, 91185, 91190, 91208, 91214, 91242, 91263, 91289,
    91295, 91301, 91312, 91327, 91336, 91345, 91356, 91378, 91402, 91415, 91432, 91447,
    91466, 91487, 91507, 91513, 91521, 91529, 91553, 91568, 91615, 91666, 91722, 91783,
    91794, 91833, 91872, 91909, 91950, 91985, 92048, 92124, 92193, 92201, 92214, 92234,
    92344, 92548, 92593, 92712, 92732, 92739, 92766, 92917, 92947, 92953, 92990, 93005,
    93025, 93031, 93049, 93065, 93123, 93174, 93193, 93216, 93245, 93258, 93277, 93299,
    93337, 93358, 93414, 93546, 93572, 93604, 93632, 93665, 93686, 93721, 93826, 93893,
    93925, 93999, 94029, 94076, 94097, 94117, 94159, 94199, 94222, 94371, 94504, 94679,
    94719, 94767, 94825, 94852, 94857, 94868, 94873, 94880, 94897, 94912, 94926, 94949,
    94962, 94975, 94987, 95006, 95025, 95047, 95068, 95081, 95088, 95102, 95122, 95129,
    95158, 95178, 95193, 95202, 95207, 95223, 95233, 95249, 95255, 95264, 95276, 95296,
    95307, 95322, 95337, 95355, 95368, 95385, 95394, 95404, 95411, 95435, 95448, 95492,
    95538, 95598, 95650, 95657, 95695, 95735, 95783, 95815, 95851, 95915, 95973, 96039,
    96046, 96063, 96088, 96198, 96384, 96416, 96521, 96539, 96545, 96571, 96690, 96722,
    96729, 96761, 96772, 96790, 96797, 96812, 96829, 96890, 96939, 96954, 96972, 97013,
    97032, 97049, 97073, 97099, 97129, 97197, 97305, 97333, 97367, 97392, 97421, 97439,
    97473, 97580, 97638, 97663, 97730, 97749, 97798, 97817, 97839, 97876, 97903, 97926,
    98065, 98203, 98369, 98418, 98470, 98525, 98559, 98564, 98575, 98581, 98585, 98612,
    98629, 98648, 98674, 98689, 98704, 98713, 98746, 98768, 98795, 98820, 98829, 98835,
    98841, 98863, 98868, 98893, 98914, 98939, 98944, 98953, 98963, 98975, 98987, 98994,
    99002, 99022, 99046, 99058, 99073, 99088, 99108, 99125, 99145, 99151, 99160, 99170,
    99198, 99209, 99259, 99305, 99360, 99421, 99432, 99471, 99508, 99543, 99583, 99614,
    99673, 99740, 99806, 99817, 99829, 99846, 99960, 100150, 100195, 100307, 100324, 100331,
    100363, 100505, 100536, 100542, 100576, 100591, 100607, 100613, 100629, 100646, 100700, 100749,
    100766, 100783, 100813, 100831, 100848, 100872, 100911, 100934, 100993, 101110, 101134, 101165,
    101187, 101216, 101233, 101267, 101366, 101426, 101459, 101531, 101557, 101605, 101621, 101639,
    101681, 101706, 101728, 101873, 102008, 102175, 102214, 102255, 102309, 102340, 102345, 102354,
    102358, 102363, 102386, 102397, 102407, 102429, 102443, 102457, 102466, 102493, 102514, 102534,
    102551, 102561, 102567, 102576, 102598, 102602, 102632, 102652, 102666, 102674, 102680, 102692,
    102703, 102714, 102720, 102728, 102742, 102762, 102771, 102783, 102795, 102813, 102825, 102840,
    102853, 102863, 102872, 102892, 102906, 102951, 102998, 103056, 103110, 103124, 103158, 103199,
    103234, 103276, 103307, 103367, 103433, 103508, 103518, 103536, 103554, 103685, 103852, 103890,
    103999, 104016, 104024, 104054, 104176, 104210, 104218, 104249, 104263, 104281, 104289, 104303,
    104320, 104376, 104429, 104445, 104464, 104507, 104529, 104544, 104562, 104588, 104611, 104688,
    104805, 104828, 104856, 104880, 104910, 104929, 104953, 105051, 105109, 105135, 105198, 105219,
    105264, 105274, 105289, 105325, 105345, 105365, 105499, 105631, 105796, 105830, 105887, 105934,
    105968, 105975, 105985, 105990, 105996, 106019, 106029, 106038, 106062, 106079, 106096, 106109,
    106137, 106162, 106185, 106208, 106219, 106222, 106228, 106249, 106255, 106285, 106301, 106319,
    106328, 106336, 106345, 106357, 106364, 106371, 106384, 106400, 106427, 106438, 106457, 106472,
    106495, 106513, 106531, 106535, 106541, 106544, 106568, 106579, 106617, 106664, 106719, 106769,
    106777, 106814, 106856, 106902, 106934, 106966, 107032, 107097, 107168, 107176, 107190, 107213,
    107329, 107517, 107547, 107650, 107668, 107673, 107703, 107820, 107850, 107857, 107889, 107900,
    107920, 107927, 107937, 107952, 108001, 108050, 108070, 108085, 108114, 108131, 108145, 108163,
    108194, 108211, 108269, 108378, 108401, 108432, 108462, 108483, 108496, 108524, 108602, 108651,
    108682, 108737, 108753, 108786, 108798, 108813, 108845, 108869, 108888, 109012, 109129, 109289,
    109321, 109370, 109423, 109453, 109458, 109465, 109469, 109474, 109493, 109508, 109522, 109544,
    109559, 109574, 109581, 109608, 109634, 109654, 109677, 109686, 109693, 109697, 109711, 109717,
    109734, 109752, 109768, 109773, 109780, 109794, 109803, 109818, 109824, 109837, 109859, 109881,
    109895, 109910, 109925, 109944, 109958, 109975, 109981, 109989, 109993, 110007, 110020, 110072,
    110122, 110180, 110239, 110251, 110288, 110328, 110374, 110414, 110441, 110508, 110568, 110632,
    110636, 110651, 110673, 110786, 110980, 111017, 111130, 111147, 111154, 111178, 111305, 111335,
    111341, 111370, 111382, 111397, 111403, 111418, 111433, 111484, 111535, 111550, 111572, 111606,
    111625, 111640, 111664, 111692, 111712, 111779, 111907, 111927, 111961, 111980, 112005, 112025,
    112050, 112147, 112211, 112247, 112306, 112329, 112370, 112383, 112400, 112440, 112464, 112485,
    112639, 112766, 112951, 112996, 113048, 113100, 113138, 113145, 113156, 113161, 113166, 113198,
    113213, 113230, 113260, 113277, 113294, 113302, 113337, 113362, 113387, 113411, 113420, 113431,
    113437, 113459, 113464, 113492, 113515, 113535, 113541, 113549, 113560, 113573, 113590, 113600,
    113616, 113637, 113662, 113675, 113693, 113712, 113735, 113755, 113778, 113784, 113793, 113802,
    113826, 113841, 113898, 113942, 113999, 114057, 114069, 114107, 114150, 114184, 114225, 114259,
    114320, 114387, 114455, 114466, 114480, 114506, 114625, 114837, 114877, 115003, 115025, 115033,
    115060, 115199, 115235, 115241, 115274, 115287, 115305, 115311, 115328, 115340, 115385, 115438,
    115455, 115472, 115509, 115522, 115537, 115562, 115593, 115615, 115677, 115801, 115829, 115864,
    115888, 115918, 115935, 115964, 116075, 116138, 116172, 116261, 116285, 116333, 116355, 116377,
    116420, 116451, 116481, 116632, 116779, 116945, 116991, 117040, 117089, 117116, 117126, 117135,
    117145, 117152, 117183, 117199, 117214, 117246, 117262, 117278, 117285, 117321, 117350, 117373,
    117394, 117410, 117414, 117423, 117445, 117450, 117482, 117503, 117519, 117529, 117539, 117549,
    117568, 117586, 117591, 117602, 117624, 117645, 117657, 117675, 117688, 117707, 117725, 117743,
    117749, 117754, 117758, 117780, 117796, 117848, 117899, 117963, 118025, 118037, 118079, 118125,
    118161, 118208, 118239, 118310, 118382, 118448, 118457, 118474, 118502, 118631, 118859, 118901,
    119043, 119060, 119071, 119102, 119233, 119267, 119273, 119315, 119333, 119355, 119361, 119378,
    119393, 119455, 119500, 119519, 119536, 119570, 119588, 119605, 119626, 119652, 119669, 119731,
    119872, 119898, 119934, 119949, 119985, 120000, 120037, 120135, 120202, 120232, 120306, 120329,
    120368, 120387, 120405, 120438, 120466, 120493, 120670, 120805, 120984, 121021, 121066, 121126,
    121162, 121166, 121176, 121183, 121188, 121211, 121226, 121247, 121274, 121291, 121308, 121317,
    121335, 121355, 121380, 121406, 121415, 121424, 121429, 121450, 121455, 121468, 121487, 121503,
    121508, 121516, 121528, 121538, 121549, 121558, 121565, 121587, 121612, 121622, 121648, 121667,
    121689, 121704, 121716, 121722, 121732, 121739, 121767, 121788, 121833, 121885, 121946, 122009,
    122020, 122056, 122095, 122129, 122175, 122209, 122266, 122322, 122386, 122395, 122404, 122421,
    122542, 122774, 122817, 122946, 122960, 122966, 123004, 123148, 123177, 123185, 123222, 123233,
    123255, 123263, 123277, 123299, 123365, 123428, 123447, 123462, 123506, 123526, 123541, 123564,
    123597, 123618, 123694, 123839, 123867, 123909, 123943, 123972, 123992, 124020, 124140, 124203,
    124237, 124298, 124324, 124374, 124396, 124426, 124470, 124502, 124531, 124713, 124854, 125043,
    125077, 125125, 125177, 125215, 125222, 125231, 125238, 125243, 125272, 125287, 125304, 125332,
    125346, 125372, 125380, 125400, 125429, 125453, 125479, 125491, 125498, 125503, 125520, 125526,
    125541, 125560, 125586, 125591, 125600, 125607, 125621, 125634, 125645, 125652, 125680, 125700,
    125711, 125732, 125755, 125776, 125797, 125822, 125828, 125834, 125841, 125873, 125891, 125955,
    126001, 126061, 126120, 126132, 126168, 126206, 126244, 126289, 126323, 126389, 126454, 126515,
    126524, 126539, 126555, 126684, 126905, 126948, 127073, 127082, 127090, 127121, 127269, 127301,
    127308, 127341, 127352, 127375, 127382, 127401, 127421, 127485, 127553, 127570, 127591, 127647,
    127662, 127677, 127703, 127741, 127760, 127830, 127984, 128024, 128062, 128092, 128122, 128145,
    128180, 128297, 128362, 128390, 128468, 128494, 128544, 128564, 128589, 128631, 128662, 128686,
    128840, 128985, 129181, 129210, 129265, 129328);

{ texte qui commence a l'octet O de NxBlob (longueur, puis octets) }
Function NxGet(O : LongInt) : String;
Var R : String; N, J : LongInt;
Begin
  N := Ord(NxBlob[O Div 254][O Mod 254 + 1]);
  R := '';
  For J := 1 To N Do R := R + NxBlob[(O + J) Div 254][(O + J) Mod 254 + 1];
  NxGet := R;
End;

{ numero du texte anglais E (-1 : inconnu) ; V : sa partie variable }
Function NxIdx(E : String; Var V : String) : LongInt;
Begin
  NxIdx := -1;
  V := '';
  If E = 'Country' Then
  Begin
    NxIdx := 0;
    Exit;
  End;
  If E = 'Keyboard' Then
  Begin
    NxIdx := 1;
    Exit;
  End;
  If E = 'Language' Then
  Begin
    NxIdx := 2;
    Exit;
  End;
  If E = 'Mouse' Then
  Begin
    NxIdx := 3;
    Exit;
  End;
  If E = 'Serial Device Support' Then
  Begin
    NxIdx := 4;
    Exit;
  End;
  If E = 'Primary Display' Then
  Begin
    NxIdx := 5;
    Exit;
  End;
  If E = 'Secondary Display' Then
  Begin
    NxIdx := 6;
    Exit;
  End;
  If E = 'Advanced Power Management' Then
  Begin
    NxIdx := 7;
    Exit;
  End;
  If E = 'PCMCIA Support' Then
  Begin
    NxIdx := 8;
    Exit;
  End;
  If E = 'CD-ROM Device Support' Then
  Begin
    NxIdx := 9;
    Exit;
  End;
  If E = 'Printer' Then
  Begin
    NxIdx := 10;
    Exit;
  End;
  If E = 'Multimedia Device Support' Then
  Begin
    NxIdx := 11;
    Exit;
  End;
  If E = 'SCSI Adapter Support' Then
  Begin
    NxIdx := 12;
    Exit;
  End;
  If E = 'No Support Installed' Then
  Begin
    NxIdx := 13;
    Exit;
  End;
  If E = 'PS/2 (tm) Style Pointing Device' Then
  Begin
    NxIdx := 14;
    Exit;
  End;
  If E = 'No Mouse' Then
  Begin
    NxIdx := 15;
    Exit;
  End;
  If E = 'colors' Then
  Begin
    NxIdx := 16;
    Exit;
  End;
  If E = 'None' Then
  Begin
    NxIdx := 17;
    Exit;
  End;
  If E = 'Support Installed' Then
  Begin
    NxIdx := 18;
    Exit;
  End;
  If E = 'Other' Then
  Begin
    NxIdx := 19;
    Exit;
  End;
  If E = 'No printers attached' Then
  Begin
    NxIdx := 20;
    Exit;
  End;
  If E = 'Automatic detection' Then
  Begin
    NxIdx := 21;
    Exit;
  End;
  If E = 'OS/2-0 Installation' Then
  Begin
    NxIdx := 22;
    Exit;
  End;
  If E = 'Back' Then
  Begin
    NxIdx := 23;
    Exit;
  End;
  If E = 'Help' Then
  Begin
    NxIdx := 24;
    Exit;
  End;
  If E = 'Extended' Then
  Begin
    NxIdx := 25;
    Exit;
  End;
  If E = 'Free space' Then
  Begin
    NxIdx := 26;
    Exit;
  End;
  If E = 'startable' Then
  Begin
    NxIdx := 27;
    Exit;
  End;
  If E = 'Cancel' Then
  Begin
    NxIdx := 28;
    Exit;
  End;
  If E = 'Welcome' Then
  Begin
    NxIdx := 29;
    Exit;
  End;
  If E = 'System Configuration' Then
  Begin
    NxIdx := 30;
    Exit;
  End;
  If E = 'Hard Disk Partitioning' Then
  Begin
    NxIdx := 31;
    Exit;
  End;
  If E = 'Formatting' Then
  Begin
    NxIdx := 32;
    Exit;
  End;
  If E = 'Select Components' Then
  Begin
    NxIdx := 33;
    Exit;
  End;
  If E = 'Transferring Files' Then
  Begin
    NxIdx := 34;
    Exit;
  End;
  If E = 'Installation Complete' Then
  Begin
    NxIdx := 35;
    Exit;
  End;
  If E = 'Easy Installation' Then
  Begin
    NxIdx := 36;
    Exit;
  End;
  If E = 'Advanced Installation' Then
  Begin
    NxIdx := 37;
    Exit;
  End;
  If E = 'Exit' Then
  Begin
    NxIdx := 38;
    Exit;
  End;
  If E = 'Create' Then
  Begin
    NxIdx := 39;
    Exit;
  End;
  If E = 'Delete' Then
  Begin
    NxIdx := 40;
    Exit;
  End;
  If E = 'Install on this partition' Then
  Begin
    NxIdx := 41;
    Exit;
  End;
  If E = 'Next disk' Then
  Begin
    NxIdx := 42;
    Exit;
  End;
  If E = 'HPFS - High Performance File System (recommended)' Then
  Begin
    NxIdx := 43;
    Exit;
  End;
  If E = 'NTFS - shared with Windows and Linux (NTFS.IFS)' Then
  Begin
    NxIdx := 44;
    Exit;
  End;
  If E = 'FAT32 - readable everywhere: DOS, Windows, Linux (FAT32.IFS)' Then
  Begin
    NxIdx := 45;
    Exit;
  End;
  If E = 'Do not format: keep the existing files (HPFS, NTFS, FAT32)' Then
  Begin
    NxIdx := 46;
    Exit;
  End;
  If E = 'Format' Then
  Begin
    NxIdx := 47;
    Exit;
  End;
  If E = 'Base system and Presentation Manager' Then
  Begin
    NxIdx := 48;
    Exit;
  End;
  If E = 'Desktop (Workplace Shell) and LaunchPad' Then
  Begin
    NxIdx := 49;
    Exit;
  End;
  If E = 'Utilities (ATTRIB, XCOPY, EDLIN...)' Then
  Begin
    NxIdx := 50;
    Exit;
  End;
  If E = 'Library test programs (TEST*.EXE)' Then
  Begin
    NxIdx := 51;
    Exit;
  End;
  If E = 'Virtual disk in memory (4 MB)' Then
  Begin
    NxIdx := 52;
    Exit;
  End;
  If E = 'Games and leisure (Klondike, Chess, Astromancie, Onirologie...)' Then
  Begin
    NxIdx := 53;
    Exit;
  End;
  If E = 'Multimedia (Digital Audio, MP3 Player, Notator, sound cards)' Then
  Begin
    NxIdx := 54;
    Exit;
  End;
  If E = 'TCP/IP networking (PRO/1000, PCnet ; Outlink, SMB network drives, PING)' Then
  Begin
    NxIdx := 55;
    Exit;
  End;
  If E = 'Install' Then
  Begin
    NxIdx := 56;
    Exit;
  End;
  If E = 'Restart' Then
  Begin
    NxIdx := 57;
    Exit;
  End;
  If E = 'Welcome to OS/2-0' Then
  Begin
    NxIdx := 58;
    Exit;
  End;
  If E = 'This program installs OS/2-0 on a hard disk of your computer. OS/2-0 will then start from the hard disk, without the CD-ROM.' Then
  Begin
    NxIdx := 59;
    Exit;
  End;
  If E = 'Easy Installation: OS/2-0 uses the first hard disk (existing HPFS partition or all the free space) and the default choices. Advanced Installation: you partition the disk and choose the formatting and the components.' Then
  Begin
    NxIdx := 60;
    Exit;
  End;
  If E = 'No IDE or SATA hard disk was found.' Then
  Begin
    NxIdx := 61;
    Exit;
  End;
  If E = 'If the following hardware and country choices are correct, select OK. To change a choice, select the icon next to it.' Then
  Begin
    NxIdx := 62;
    Exit;
  End;
  If E = 'Locale' Then
  Begin
    NxIdx := 63;
    Exit;
  End;
  If E = 'System' Then
  Begin
    NxIdx := 64;
    Exit;
  End;
  If E = 'Currently Installed Peripherals' Then
  Begin
    NxIdx := 65;
    Exit;
  End;
  If E = 'Select the partition where OS/2-0 is to be installed. To create an HPFS partition, select a free space, enter its size in MB and select Create.' Then
  Begin
    NxIdx := 66;
    Exit;
  End;
  If E = 'No IDE or SATA hard disk.' Then
  Begin
    NxIdx := 67;
    Exit;
  End;
  If E = 'Disk ' Then
  Begin
    NxIdx := 68;
    Exit;
  End;
  If E = 'Partition / type / drive / size' Then
  Begin
    NxIdx := 69;
    Exit;
  End;
  If E = 'Size (MB):' Then
  Begin
    NxIdx := 70;
    Exit;
  End;
  If E = 'Selected partition: ' Then
  Begin
    NxIdx := 71;
    Exit;
  End;
  If E = 'disk ' Then
  Begin
    NxIdx := 72;
    Exit;
  End;
  If E = 'File system:' Then
  Begin
    NxIdx := 73;
    Exit;
  End;
  If E = 'Volume label:' Then
  Begin
    NxIdx := 74;
    Exit;
  End;
  If E = 'Warning: formatting erases all the data on the partition.' Then
  Begin
    NxIdx := 75;
    Exit;
  End;
  If E = 'Select the OS/2-0 components to install on drive ' Then
  Begin
    NxIdx := 76;
    Exit;
  End;
  If E = 'Space needed: ' Then
  Begin
    NxIdx := 77;
    Exit;
  End;
  If E = 'Space available: ' Then
  Begin
    NxIdx := 78;
    Exit;
  End;
  If E = 'Transferring files to your hard disk.' Then
  Begin
    NxIdx := 79;
    Exit;
  End;
  If E = 'Please wait...' Then
  Begin
    NxIdx := 80;
    Exit;
  End;
  If E = 'Current File:' Then
  Begin
    NxIdx := 81;
    Exit;
  End;
  If E = 'The installation failed.' Then
  Begin
    NxIdx := 82;
    Exit;
  End;
  If E = 'The installation of OS/2-0 is complete.' Then
  Begin
    NxIdx := 83;
    Exit;
  End;
  If E = ' files copied (' Then
  Begin
    NxIdx := 84;
    Exit;
  End;
  If E = 'The partition table is full.' Then
  Begin
    NxIdx := 87;
    Exit;
  End;
  If E = 'A partition needs at least 16 MB.' Then
  Begin
    NxIdx := 88;
    Exit;
  End;
  If E = 'Disk write error.' Then
  Begin
    NxIdx := 89;
    Exit;
  End;
  If E = 'Select a free space first.' Then
  Begin
    NxIdx := 90;
    Exit;
  End;
  If E = 'Delete partition ' Then
  Begin
    NxIdx := 91;
    Exit;
  End;
  If E = 'All its data will be lost.' Then
  Begin
    NxIdx := 92;
    Exit;
  End;
  If E = 'The start of the disk must be free (2 MB) for the OS/2-0 boot area: delete and create the partitions again.' Then
  Begin
    NxIdx := 93;
    Exit;
  End;
  If E = 'Select an HPFS (07h) partition, or create one in a free space.' Then
  Begin
    NxIdx := 94;
    Exit;
  End;
  If E = 'Formatting failed (error ' Then
  Begin
    NxIdx := 95;
    Exit;
  End;
  If E = 'No free space on the first hard disk: use the Advanced Installation.' Then
  Begin
    NxIdx := 96;
    Exit;
  End;
  If E = ' not found on the CD-ROM.' Then
  Begin
    NxIdx := 97;
    Exit;
  End;
  If E = 'The boot area (start of the disk) is too small.' Then
  Begin
    NxIdx := 98;
    Exit;
  End;
  If E = ' cannot be read.' Then
  Begin
    NxIdx := 99;
    Exit;
  End;
  If E = 'Cannot copy ' Then
  Begin
    NxIdx := 100;
    Exit;
  End;
  If E = 'The disk is full or cannot be written: ' Then
  Begin
    NxIdx := 101;
    Exit;
  End;
  If E = 'Cannot write CONFIG.SYS.' Then
  Begin
    NxIdx := 102;
    Exit;
  End;
  If E = 'Disk boot area' Then
  Begin
    NxIdx := 103;
    Exit;
  End;
  If E = 'Select the icon or the title of a choice to see its values; the fields with arrows change with the arrows. The language becomes SET LANGUAGE= in CONFIG.SYS.' Then
  Begin
    NxIdx := 104;
    Exit;
  End;
  If E = 'OS/2-0 is installed on an HPFS (07h) primary partition. The first 4 MB of the disk stay free for the boot area (OS2LDR, OS2KRNL, HPFS.IFS).' Then
  Begin
    NxIdx := 105;
    Exit;
  End;
  If E = 'HPFS, the OS/2 file system, is the default. NTFS makes it easier to share files with Windows and Linux; OS/2-0 starts from either. Do not format: reinstall and keep the files.' Then
  Begin
    NxIdx := 106;
    Exit;
  End;
  If E = 'Use the mouse, or Tab and Enter.' Then
  Begin
    NxIdx := 107;
    Exit;
  End;
  If E = 'Exit the installation and restart the computer?' Then
  Begin
    NxIdx := 108;
    Exit;
  End;
  If E = 'Format the partition? All its data will be lost.' Then
  Begin
    NxIdx := 109;
    Exit;
  End;
  If E = 'Formatting, please wait...' Then
  Begin
    NxIdx := 110;
    Exit;
  End;
  If (Length(E) > 65) And (Copy(E, 1, 37) = 'The hard disk now starts OS/2-0: the ') And (Copy(E, Length(E) - 27, 28) = ' partition will be drive C:.') Then
  Begin
    V := Copy(E, 38, Length(E) - 65);
    NxIdx := 85;
    Exit;
  End;
  If (Length(E) > 131) And (Copy(E, 1, 69) = 'Remove the CD-ROM from the drive, then select Restart. The language (') And (Copy(E, Length(E) - 61, 62) = ') and the other settings can be changed later in System Setup.') Then
  Begin
    V := Copy(E, 70, Length(E) - 131);
    NxIdx := 86;
    Exit;
  End;
End;

{ texte anglais E dans la langue Lg (15 a 48) ; faux sans traduction }
Function NxText(Lg : LongInt; E : String; Var R : String) : Boolean;
Var K, O, P : LongInt; V : String;
Begin
  NxText := False;
  If (Lg < 15) Or (Lg >= LxN) Then Exit;
  K := NxIdx(E, V);
  If K < 0 Then Exit;
  O := NxOfs[(Lg - 15) * NxN + K];
  If O < 0 Then Exit;
  R := NxGet(O);
  P := Pos('%', R);
  If P > 0 Then R := Copy(R, 1, P - 1) + V + Copy(R, P + 1, 255);
  NxText := True;
End;
{ --- fin des trente-deux langues --- }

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
    { trente-deux langues ajoutees (TOOLS/MKLANGS.PY, TOOLS/TRAD) : par le
      texte anglais ; sans traduction, le texte reste en anglais }
    { irlandais (47) et maltais (48), demande 162 : de meme }
    15..48 : If NxText(Lang, E, R) Then L := R Else L := E;
  Else
    L := E;
  End;
End;

{ page de codes de l'affichage : 932 japonais, 1381 chinois, 949 coreen,
  866 russe (cyrillique), 864 arabe, 852 roumain, sinon 850 }
Function LangCp(N : LongInt) : LongInt;
Begin
  { trente-deux langues ajoutees : table LxCp (TOOLS/MKLANGS.PY) ; 852
    croate, hongrois, polonais, slovaque, slovene, tcheque ; 857 turc ;
    869 grec ; 862 hebreu ; 874 thai ; 921 lituanien ; 1125 ukrainien ;
    1048 kazakh ; 1258 vietnamien ; 1006 ourdou ; 866 bulgare ; 57002 a
    57011 ecritures de l'Inde (ISCII) ; 853 maltais (demande 162) }
  If (N >= 0) And (N < LxN) Then LangCp := LxCp[N] Else LangCp := 850;
End;

{ ecriture de droite a gauche (arabe, hebreu, ourdou : texte en ordre
  visuel, lignes alignees a droite) }
Function IsRtl(N : LongInt) : Boolean;
Begin
  IsRtl := (N >= 0) And (N < LxN) And (LxRtl[N] <> 0);
End;

{ ecriture complexe : thai (874), vietnamien (1258), ecritures de l'Inde
  (ISCII) ; un octet n'y fait pas toujours une cellule de 8 points, PMWIN
  mesure le texte (TxtW) }
Function IsCx(N : LongInt) : Boolean;
Begin
  IsCx := (LangCp(N) = 874) Or (LangCp(N) = 1258) Or (LangCp(N) >= 57002);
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
  If LangCp(Lang) = 850 Then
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
  PRT, SWE, DNK, JPN, JA, ZH, CHN, ZHO, KO, KOR, RUS, ARA, ROU, RUM ;
  nouveau : BN, BG, CA, HR, FI, EL, GU, HE, HI, HU, ID, KN, KK, LT, MS,
  ML, MR, NL, NO, OR, UR, PA, PL, SK, SL, TA, CS, TE, TH, TR, UA, VI
  (et leurs codes de trois lettres : voir TOOLS/LANGUES.PY) ; demande
  162 : GA (irlandais, aussi GLE) et MT (maltais, aussi MLT) }
Function LangCode(N : LongInt) : String;
Begin
  { codes des 49 langues : table LxCode (TOOLS/MKLANGS.PY) }
  If (N > 0) And (N < LxN) Then LangCode := LxCode[N] Else LangCode := 'FR';
End;

Function LangOfCode(S : String) : LongInt;
Begin
  LangOfCode := MaxI(LxOfCode(UpStr(S)), 0);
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
  { trente-deux langues ajoutees (ou langue affichee parmi elles) : nom
    dans son ecriture si la page de codes de l'affichage est la sienne,
    sinon en lettres latines }
  If (N >= 15) Or (Lang >= 15) Then
  Begin
    If (N >= 0) And (N < LxN) And (LxCp[N] = LangCp(Lang)) Then
    Begin
      If LxRtl[N] <> 0 Then LangName := '(' + LxCode[N] + ') ' + LxNative[N]
      Else LangName := LxNative[N] + ' (' + LxCode[N] + ')';
    End
    Else If (N >= 0) And (N < LxN) Then LangName := LxLatin[N] + ' (' + LxCode[N] + ')'
    Else LangName := '';
    Exit;
  End;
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
  { 49 langues : les 47 d'avant, irlandais et maltais (demande 162) }
  NLang = 49;
  NCountry = 44;
  { Russie (007), pays arabes (785) et Roumanie (040) : clavier US English,
    KEYB n'a pas encore de disposition cyrillique, arabe ni roumaine }
  CountryName : Array[0..NCountry - 1] Of String[24] = ('France', 'United States', 'Deutschland', 'Espa'#164'a',
    'Italia', 'Shqip'#137'ria', 'Canada', 'Belgique', 'Suisse', 'United Kingdom', 'Portugal', 'Sverige', 'Danmark',
    'Nippon', 'Zhongguo', 'Hanguk', 'Rossiya', 'Al-Arabiya', 'Romania',
    { pays ajoutes avec les trente-deux langues (noms sans accents) }
    'Bangladesh', 'Balgariya', 'Hrvatska', 'Suomi', 'Ellada', 'Israel', 'Bharat (India)', 'Magyarorszag',
    'Indonesia', 'Qazaqstan', 'Lietuva', 'Malaysia', 'Nederland', 'Norge', 'Pakistan', 'Polska', 'Slovensko',
    'Slovenija', 'Cesko', 'Prathet Thai', 'Turkiye', 'Ukraina', 'Viet Nam',
    { pays ajoutes avec l'irlandais et le maltais (demande 162) }
    'Eire (Ireland)', 'Malta');
  CountryCode : Array[0..NCountry - 1] Of String[3] = ('033', '001', '049', '034', '039', '355', '002', '032',
    '041', '044', '351', '046', '045', '081', '086', '082', '007', '785', '040',
    '880', '359', '385', '358', '030', '972', '091', '036', '062', '997', '370', '060', '031', '047', '092',
    '048', '422', '386', '421', '066', '090', '380', '084',
    '353', '356');
  KbdName : Array[0..NCountry - 1] Of String[24] = ('Fran'#135'ais', 'US English', 'Deutsch', 'Espa'#164'ol',
    'Italiano', 'Shqip', 'Canadien fran'#135'ais', 'Belge', 'Suisse romand', 'UK English', 'Portugu'#136's', 'Svenska',
    'Dansk', 'Nihongo', 'US English', 'US English', 'US English', 'US English', 'US English',
    { claviers des pays ajoutes : dispositions de KEYB quand elles existent
      (croate et slovene : YU, slovaque : tcheque), sinon US English }
    'US English', 'US English', 'Hrvatski (YU)', 'Suomi', 'US English', 'US English', 'US English', 'Magyar',
    'US English', 'US English', 'US English', 'US English', 'Nederlands', 'Norsk', 'US English', 'Polski',
    'Cesky (CZ)', 'Slovenski', 'Cesky', 'US English', 'US English', 'US English', 'US English',
    { Irlande et Malte : clavier du Royaume-Uni (KEYB n'a pas de
      disposition irlandaise ni maltaise) }
    'UK English', 'UK English');
  KbdCode : Array[0..NCountry - 1] Of String[4] = ('FR', 'US', 'GR', 'SP', 'IT', 'AL', 'CF', 'BE', 'SF', 'UK', 'PO',
    'SV', 'DK', 'JP', 'US', 'US', 'US', 'US', 'US',
    'US', 'US', 'YU', 'SU', 'US', 'US', 'US', 'HU', 'US', 'US', 'US', 'US', 'NL', 'NO', 'US', 'PL', 'CZ', 'SL',
    'CZ', 'US', 'US', 'US', 'US', 'UK', 'UK');
  KbdLayout : Array[0..NCountry - 1] Of String[4] = ('189', '103', '129', '172', '141', '452', '058', '120',
    '150f', '166', '163', '153', '159', '106', '103', '103', '103', '103', '103',
    '103', '103', '234', '153', '103', '103', '103', '208', '103', '103', '103', '103', '143', '155', '103', '214',
    '243', '234', '243', '103', '103', '103', '103', '166', '166');
  DefCountry : Array[0..NLang - 1] Of LongInt = (0, 1, 2, 3, 4, 5, 10, 11, 12, 13, 14, 15, 16, 17, 18,
    { BN BG CA HR FI EL GU HE HI HU ID KN KK LT MS ML MR NL NO OR UR PA PL SK SL TA CS TE TH TR UA VI }
    19, 20, 3, 21, 22, 23, 25, 24, 25, 26, 27, 25, 28, 29, 30, 25, 25, 31, 32, 25, 33, 25, 34, 35, 36, 25, 37,
    25, 38, 39, 40, 41,
    { GA MT (demande 162) }
    42, 43);
  { drapeaux des pays de la liste (16 x 11 points, une ligne par chaine,
    meme ordre que CountryName ; dessins de PMSHELL, carnet Pays) : K noir,
    W blanc, R rouge fonce, B bleu, b bleu fonce, Y jaune, G vert, g vert
    fonce, O orange (brun du VGA), - transparent }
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
    { RO } 'bbbbbYYYYYYRRRRR', 'bbbbbYYYYYYRRRRR', 'bbbbbYYYYYYRRRRR', 'bbbbbYYYYYYRRRRR', 'bbbbbYYYYYYRRRRR', 'bbbbbYYYYYYRRRRR', 'bbbbbYYYYYYRRRRR', 'bbbbbYYYYYYRRRRR', 'bbbbbYYYYYYRRRRR', 'bbbbbYYYYYYRRRRR', 'bbbbbYYYYYYRRRRR',
    { BD } 'gggggggggggggggg', 'gggggggggggggggg', 'ggggggRRRggggggg', 'gggggRRRRRgggggg', 'ggggRRRRRRRggggg', 'ggggRRRRRRRggggg', 'ggggRRRRRRRggggg', 'gggggRRRRRgggggg', 'ggggggRRRggggggg', 'gggggggggggggggg', 'gggggggggggggggg',
    { BG } 'WWWWWWWWWWWWWWWW', 'WWWWWWWWWWWWWWWW', 'WWWWWWWWWWWWWWWW', 'WWWWWWWWWWWWWWWW', 'gggggggggggggggg', 'gggggggggggggggg', 'gggggggggggggggg', 'RRRRRRRRRRRRRRRR', 'RRRRRRRRRRRRRRRR', 'RRRRRRRRRRRRRRRR', 'RRRRRRRRRRRRRRRR',
    { HR } 'RRRRRRRRRRRRRRRR', 'RRRRRRRRRRRRRRRR', 'RRRRRRRRRRRRRRRR', 'RRRRRRWRWRRRRRRR', 'WWWWWWRWRWWWWWWW', 'WWWWWWWRWRWWWWWW', 'WWWWWWRWRWWWWWWW', 'bbbbbbbRWRbbbbbb', 'bbbbbbbbbbbbbbbb', 'bbbbbbbbbbbbbbbb', 'bbbbbbbbbbbbbbbb',
    { FI } 'WWWWBBWWWWWWWWWW', 'WWWWBBWWWWWWWWWW', 'WWWWBBWWWWWWWWWW', 'WWWWBBWWWWWWWWWW', 'BBBBBBBBBBBBBBBB', 'BBBBBBBBBBBBBBBB', 'WWWWBBWWWWWWWWWW', 'WWWWBBWWWWWWWWWW', 'WWWWBBWWWWWWWWWW', 'WWWWBBWWWWWWWWWW', 'WWWWBBWWWWWWWWWW',
    { GR } 'BBWBBBBBBBBBBBBB', 'BBWBBBWWWWWWWWWW', 'WWWWWBBBBBBBBBBB', 'BBWBBBWWWWWWWWWW', 'BBWBBBBBBBBBBBBB', 'WWWWWWWWWWWWWWWW', 'BBBBBBBBBBBBBBBB', 'WWWWWWWWWWWWWWWW', 'BBBBBBBBBBBBBBBB', 'WWWWWWWWWWWWWWWW', 'BBBBBBBBBBBBBBBB',
    { IL } 'WWWWWWWWWWWWWWWW', 'BBBBBBBBBBBBBBBB', 'WWWWWWWWWWWWWWWW', 'WWWWWWWBWWWWWWWW', 'WWWWWBBBBBWWWWWW', 'WWWWWWBWBWWWWWWW', 'WWWWWBBBBBWWWWWW', 'WWWWWWWBWWWWWWWW', 'WWWWWWWWWWWWWWWW', 'BBBBBBBBBBBBBBBB', 'WWWWWWWWWWWWWWWW',
    { IN } 'OOOOOOOOOOOOOOOO', 'OOOOOOOOOOOOOOOO', 'OOOOOOOOOOOOOOOO', 'WWWWWWWWWWWWWWWW', 'WWWWWWWbbWWWWWWW', 'WWWWWWbWWbWWWWWW', 'WWWWWWWbbWWWWWWW', 'WWWWWWWWWWWWWWWW', 'gggggggggggggggg', 'gggggggggggggggg', 'gggggggggggggggg',
    { HU } 'RRRRRRRRRRRRRRRR', 'RRRRRRRRRRRRRRRR', 'RRRRRRRRRRRRRRRR', 'RRRRRRRRRRRRRRRR', 'WWWWWWWWWWWWWWWW', 'WWWWWWWWWWWWWWWW', 'WWWWWWWWWWWWWWWW', 'gggggggggggggggg', 'gggggggggggggggg', 'gggggggggggggggg', 'gggggggggggggggg',
    { ID } 'RRRRRRRRRRRRRRRR', 'RRRRRRRRRRRRRRRR', 'RRRRRRRRRRRRRRRR', 'RRRRRRRRRRRRRRRR', 'RRRRRRRRRRRRRRRR', 'WWWWWWWWWWWWWWWW', 'WWWWWWWWWWWWWWWW', 'WWWWWWWWWWWWWWWW', 'WWWWWWWWWWWWWWWW', 'WWWWWWWWWWWWWWWW', 'WWWWWWWWWWWWWWWW',
    { KZ } 'BBBBBBBBBBBBBBBB', 'BYBBBBBBBBBBBBBB', 'BBBBBBYYYYBBBBBB', 'BYBBBYYYYYYBBBBB', 'BBBBBYYYYYYBBBBB', 'BYBBBYYYYYYBBBBB', 'BBBBBBYYYYBBBBBB', 'BYBBBBBBBBBBBBBB', 'BBBBBYYYYYYBBBBB', 'BYBBBBBBBBBBBBBB', 'BBBBBBBBBBBBBBBB',
    { LT } 'YYYYYYYYYYYYYYYY', 'YYYYYYYYYYYYYYYY', 'YYYYYYYYYYYYYYYY', 'YYYYYYYYYYYYYYYY', 'gggggggggggggggg', 'gggggggggggggggg', 'gggggggggggggggg', 'RRRRRRRRRRRRRRRR', 'RRRRRRRRRRRRRRRR', 'RRRRRRRRRRRRRRRR', 'RRRRRRRRRRRRRRRR',
    { MY } 'bbbbbbbbRRRRRRRR', 'bbYYbbYbWWWWWWWW', 'bYbbbYYYRRRRRRRR', 'bYbbbbYbWWWWWWWW', 'bbYYbbbbRRRRRRRR', 'bbbbbbbbWWWWWWWW', 'RRRRRRRRRRRRRRRR', 'WWWWWWWWWWWWWWWW', 'RRRRRRRRRRRRRRRR', 'WWWWWWWWWWWWWWWW', 'RRRRRRRRRRRRRRRR',
    { NL } 'RRRRRRRRRRRRRRRR', 'RRRRRRRRRRRRRRRR', 'RRRRRRRRRRRRRRRR', 'RRRRRRRRRRRRRRRR', 'WWWWWWWWWWWWWWWW', 'WWWWWWWWWWWWWWWW', 'WWWWWWWWWWWWWWWW', 'bbbbbbbbbbbbbbbb', 'bbbbbbbbbbbbbbbb', 'bbbbbbbbbbbbbbbb', 'bbbbbbbbbbbbbbbb',
    { NO } 'RRRRWbWRRRRRRRRR', 'RRRRWbWRRRRRRRRR', 'RRRRWbWRRRRRRRRR', 'RRRRWbWRRRRRRRRR', 'WWWWWbWWWWWWWWWW', 'bbbbbbbbbbbbbbbb', 'WWWWWbWWWWWWWWWW', 'RRRRWbWRRRRRRRRR', 'RRRRWbWRRRRRRRRR', 'RRRRWbWRRRRRRRRR', 'RRRRWbWRRRRRRRRR',
    { PK } 'WWWWgggggggggggg', 'WWWWgggggggggggg', 'WWWWggggggggWggg', 'WWWWggggWWgggggg', 'WWWWgggWWggggggg', 'WWWWgggWWggggggg', 'WWWWgggWWggggggg', 'WWWWggggWWgggggg', 'WWWWgggggWWggggg', 'WWWWgggggggggggg', 'WWWWgggggggggggg',
    { PL } 'WWWWWWWWWWWWWWWW', 'WWWWWWWWWWWWWWWW', 'WWWWWWWWWWWWWWWW', 'WWWWWWWWWWWWWWWW', 'WWWWWWWWWWWWWWWW', 'RRRRRRRRRRRRRRRR', 'RRRRRRRRRRRRRRRR', 'RRRRRRRRRRRRRRRR', 'RRRRRRRRRRRRRRRR', 'RRRRRRRRRRRRRRRR', 'RRRRRRRRRRRRRRRR',
    { SK } 'WWWWWWWWWWWWWWWW', 'WWWWWWWWWWWWWWWW', 'WWWRRRRRWWWWWWWW', 'WWWRRWRRWWWWWWWW', 'bbbRWWWRbbbbbbbb', 'bbbRRWRRbbbbbbbb', 'bbbRRWRRbbbbbbbb', 'RRRRbbbRRRRRRRRR', 'RRRRRRRRRRRRRRRR', 'RRRRRRRRRRRRRRRR', 'RRRRRRRRRRRRRRRR',
    { SI } 'WWWWWWWWWWWWWWWW', 'WWWbbbbWWWWWWWWW', 'WWWbWWbWWWWWWWWW', 'WWWbbbbWWWWWWWWW', 'bbbbbbbbbbbbbbbb', 'bbbbbbbbbbbbbbbb', 'bbbbbbbbbbbbbbbb', 'RRRRRRRRRRRRRRRR', 'RRRRRRRRRRRRRRRR', 'RRRRRRRRRRRRRRRR', 'RRRRRRRRRRRRRRRR',
    { CZ } 'bWWWWWWWWWWWWWWW', 'bbWWWWWWWWWWWWWW', 'bbbWWWWWWWWWWWWW', 'bbbbWWWWWWWWWWWW', 'bbbbbWWWWWWWWWWW', 'bbbbbbRRRRRRRRRR', 'bbbbbRRRRRRRRRRR', 'bbbbRRRRRRRRRRRR', 'bbbRRRRRRRRRRRRR', 'bbRRRRRRRRRRRRRR', 'bRRRRRRRRRRRRRRR',
    { TH } 'RRRRRRRRRRRRRRRR', 'RRRRRRRRRRRRRRRR', 'WWWWWWWWWWWWWWWW', 'WWWWWWWWWWWWWWWW', 'bbbbbbbbbbbbbbbb', 'bbbbbbbbbbbbbbbb', 'bbbbbbbbbbbbbbbb', 'WWWWWWWWWWWWWWWW', 'WWWWWWWWWWWWWWWW', 'RRRRRRRRRRRRRRRR', 'RRRRRRRRRRRRRRRR',
    { TR } 'RRRRRRRRRRRRRRRR', 'RRRRRRRRRRRRRRRR', 'RRRRWWWRRRRRRRRR', 'RRRWWRRRRRRRRRRR', 'RRRWRRRRRWRRRRRR', 'RRRWRRRRWWWRRRRR', 'RRRWRRRRRWRRRRRR', 'RRRWWRRRRRRRRRRR', 'RRRRWWWRRRRRRRRR', 'RRRRRRRRRRRRRRRR', 'RRRRRRRRRRRRRRRR',
    { UA } 'BBBBBBBBBBBBBBBB', 'BBBBBBBBBBBBBBBB', 'BBBBBBBBBBBBBBBB', 'BBBBBBBBBBBBBBBB', 'BBBBBBBBBBBBBBBB', 'YYYYYYYYYYYYYYYY', 'YYYYYYYYYYYYYYYY', 'YYYYYYYYYYYYYYYY', 'YYYYYYYYYYYYYYYY', 'YYYYYYYYYYYYYYYY', 'YYYYYYYYYYYYYYYY',
    { VN } 'RRRRRRRRRRRRRRRR', 'RRRRRRRRRRRRRRRR', 'RRRRRRRYRRRRRRRR', 'RRRRRRYYYRRRRRRR', 'RRRYYYYYYYYYRRRR', 'RRRRYYYYYYYRRRRR', 'RRRRRYYYYYRRRRRR', 'RRRRYYRRRYYRRRRR', 'RRRRYRRRRRYRRRRR', 'RRRRRRRRRRRRRRRR', 'RRRRRRRRRRRRRRRR',
    { IE } 'gggggWWWWWWOOOOO', 'gggggWWWWWWOOOOO', 'gggggWWWWWWOOOOO', 'gggggWWWWWWOOOOO', 'gggggWWWWWWOOOOO', 'gggggWWWWWWOOOOO', 'gggggWWWWWWOOOOO', 'gggggWWWWWWOOOOO', 'gggggWWWWWWOOOOO', 'gggggWWWWWWOOOOO', 'gggggWWWWWWOOOOO',
    { MT } 'WWWWWWWWRRRRRRRR', 'WWWRWWWWRRRRRRRR', 'WWRRRWWWRRRRRRRR', 'WWWRWWWWRRRRRRRR', 'WWWWWWWWRRRRRRRR', 'WWWWWWWWRRRRRRRR', 'WWWWWWWWRRRRRRRR', 'WWWWWWWWRRRRRRRR', 'WWWWWWWWRRRRRRRR', 'WWWWWWWWRRRRRRRR', 'WWWWWWWWRRRRRRRR');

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
                 Else If PrnPort = NPrnPort - 1 Then
                   S := PrnModel[V] + ' (' + L('fichier', 'file', 'Datei', 'archivo', 'file', 'skedar') + ')'
                 Else S := PrnModel[V] + ' (' + PrnPortName[PrnPort] + ')';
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
{ largeur du texte en points : 8 par octet, sauf dans une ecriture
  complexe (thai, vietnamien, Inde), mesuree par PMWIN (DT_QUERYEXTENT) }
Function TxtW(S : String) : LongInt;
Var Rc : Array[0..3] Of LongInt; H : LongInt;
Begin
  TxtW := Length(S) * 8;
  If (S = '') Or Not IsCx(Lang) Then Exit;
  H := WinGetPS(HWND_DESKTOP);
  If H = 0 Then Exit;
  PutZ(LongInt(@TxtBuf), S);
  Rc[0] := 0; Rc[1] := 0; Rc[2] := 4000; Rc[3] := 16;
  Dummy := WinDrawText(H, Length(S), LongInt(@TxtBuf), LongInt(@Rc), 0, 0, 2);
  Dummy := WinReleasePS(H);
  If Rc[2] > Rc[0] Then TxtW := Rc[2] - Rc[0];
End;

Procedure TextAt(Hps, X, YT : LongInt; S : String; Fg, Bg : LongInt);
Var Rc : Array[0..3] Of LongInt;
Begin
  If S = '' Then Exit;
  PutZ(LongInt(@TxtBuf), S);
  Rc[0] := X; Rc[1] := CH - YT - 16; Rc[2] := X + TxtW(S); Rc[3] := CH - YT;
  Dummy := WinDrawText(Hps, Length(S), LongInt(@TxtBuf), LongInt(@Rc), Fg, Bg, 0);
End;

Procedure TextCenter(Hps, YT : LongInt; S : String; Fg : LongInt);
Begin
  TextAt(Hps, (CW - TxtW(S)) Div 2, YT, S, Fg, CLR_PALEGRAY);
End;

{ octet sans largeur, pose sur la lettre precedente (thai : voyelles
  du dessus et du dessous, tons ; vietnamien : tons ; ISCII : signes des
  voyelles, virama, nukta, anusvara...) }
Function CxMark(B : LongInt) : Boolean;
Var C : LongInt;
Begin
  C := LangCp(Lang);
  If C = 874 Then CxMark := (B = $D1) Or ((B >= $D4) And (B <= $DA)) Or ((B >= $E7) And (B <= $EE))
  Else If C = 1258 Then CxMark := (B = $CC) Or (B = $D2) Or (B = $DE) Or (B = $EC) Or (B = $F2)
  Else If C >= 57002 Then CxMark := ((B >= $A1) And (B <= $A3)) Or ((B >= $DA) And (B <= $E9))
  Else CxMark := False;
End;

{ texte coupe en lignes de W caracteres au plus ; rend la hauteur }
Function WrapAt(Hps, X, YT, W : LongInt; S : String; Fg : LongInt) : LongInt;
Var P, N, J, Q : LongInt; T : String;
Begin
  N := 0;
  While S <> '' Do
  Begin
    If ((Not IsCx(Lang)) And (Length(S) <= W)) Or (IsCx(Lang) And (TxtW(S) <= W * 8)) Then
    Begin
      T := S; S := '';
    End
    Else If IsCx(Lang) Then
    Begin
      { thai, vietnamien, ecritures de l'Inde : la ligne la plus longue qui
        tient (largeur mesuree), coupee a une espace, sinon avant une
        lettre (jamais devant un signe pose sur la lettre precedente) }
      P := Length(S);
      While (P > 1) And (TxtW(Copy(S, 1, P)) > W * 8) Do Dec(P);
      Q := P + 1;
      While (Q > 1) And (S[Q] <> ' ') Do Dec(Q);
      If Q > 1 Then
      Begin
        T := Copy(S, 1, Q - 1);
        S := Copy(S, Q + 1, 255);
      End
      Else
      Begin
        While (P > 1) And CxMark(Ord(S[P + 1])) Do Dec(P);
        T := Copy(S, 1, P);
        S := Copy(S, P + 1, 255);
      End;
    End
    Else If IsRtl(Lang) Then
    Begin
      { arabe, hebreu, ourdou : le texte est en ordre visuel (debut de la
        phrase a droite) ; la ligne prend les mots de la fin de la chaine }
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
      If IsRtl(Lang) And (Length(T) < W) Then TextAt(Hps, X + (W - Length(T)) * 8, YT + N * 16, T, Fg, CLR_PALEGRAY)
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
  If W = 0 Then W := TxtW(Text) + 24;
  Button := AddCtl(WC_BUTTON, BS_PUSHBUTTON Or WS_TABSTOP, X, YT, W, 24, Id, Text);
End;

Function Check(X, YT, Id : LongInt; Text : String; On : Boolean; Style : LongInt) : LongInt;
Var Hw : LongInt;
Begin
  Hw := AddCtl(WC_BUTTON, Style Or WS_TABSTOP, X, YT, TxtW(Text) + 28, 20, Id, Text);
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

{ famille de pilote d'une imprimante (liste du choix Imprimante) }
Function PrnFamText(V : LongInt) : String;
Begin
  Case PrnFamily[V] Of
    0 : PrnFamText := L('texte brut', 'plain text', 'Nur Text', 'texto sin formato', 'solo testo', 'tekst i thjesht');
    1 : PrnFamText := 'ESC/P ' + L('9 aiguilles', '9-pin', '9 Nadeln', '9 agujas', '9 aghi', '9 gjilp'#137'ra');
    2 : PrnFamText := 'ESC/P ' + L('24 aiguilles', '24-pin', '24 Nadeln', '24 agujas', '24 aghi', '24 gjilp'#137'ra');
    3 : PrnFamText := 'IBM ' + L('9 aiguilles', '9-pin', '9 Nadeln', '9 agujas', '9 aghi', '9 gjilp'#137'ra');
    4 : PrnFamText := 'PCL 5';
    5 : PrnFamText := 'PCL 3';
  Else
    PrnFamText := 'PostScript';
  End;
End;

Function CfgNames(I, V : LongInt) : String;
Begin
  If (I = CF_PRINTER) And (V > 0) Then CfgNames := PrnModel[V] + ' - ' + PrnFamText(V)
  Else If I = CF_PRINTER Then CfgNames := CfgText(I, 0)
  Else CfgNames := CfgText(I, V);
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
  ChFrame := 0; ChClient := 0; ChList := 0; ChItem := -1; ChPort := 0;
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
      { langues : la liste suit l'ordre LxOrder (ecritures latines, grec,
        cyrillique, hebreu, arabe, Inde, thai, Asie de l'Est) }
      If ChItem = CF_LANG Then ApplyLang(LxOrder[V]) Else CfgVal[ChItem] := V;
      If ChItem = CF_COUNTRY Then CountryKbd;
    End;
    { imprimante : port choisi dans la seconde liste }
    If (ChItem = CF_PRINTER) And (ChPort <> 0) Then
    Begin
      V := WinSendMsg(ChPort, LM_QUERYSELECTION, -1, 0);
      If (V >= 0) And (V < NPrnPort) Then PrnPort := V;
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
    'O' : FlagClr := CLR_BROWN;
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

{ liste des langues : chaque nom dans sa propre ecriture ; la file de
  messages passe le temps du dessin a la page de codes de la langue
  (WinSetCp), puis revient a celle de l'assistant ; le code (FR, HI...)
  suit dans la page de l'assistant. OWNERITEM : hps en +4, fsState en +8
  (1 : choisi), rclItem en +24, idItem en +40. Rend TRUE (tout est
  dessine ; PMWIN a deja peint le fond, choisi ou non). }
Function LangItem(Oi : LongInt) : LongInt;
Var Rc : Array[0..3] Of LongInt; N, Hps, Fg, Bg, X : LongInt; S : String;
Begin
  LangItem := 1;
  N := RdL(Oi + 40);
  If (N < 0) Or (N >= NLang) Then Exit;
  N := LxOrder[N];
  Hps := RdL(Oi + 4);
  If RdL(Oi + 8) <> 0 Then
  Begin
    Fg := -33; Bg := -32;
  End
  Else
  Begin
    Fg := -17; Bg := -20;
  End;
  X := RdL(Oi + 24) + 8;
  S := '(' + LxCode[N] + ') ';
  PutZ(LongInt(@TxtBuf), S);
  Rc[0] := X; Rc[1] := RdL(Oi + 28); Rc[2] := X + Length(S) * 8; Rc[3] := RdL(Oi + 36);
  Dummy := WinDrawText(Hps, Length(S), LongInt(@TxtBuf), LongInt(@Rc), Fg, Bg, $400);
  X := X + 8 * 6;
  Dummy := WinSetCp(Hmq, LxCp[N]);
  PutZ(LongInt(@TxtBuf), LxNative[N]);
  Rc[0] := X; Rc[2] := RdL(Oi + 32);
  Dummy := WinDrawText(Hps, Length(LxNative[N]), LongInt(@TxtBuf), LongInt(@Rc), Fg, Bg, $400);
  Dummy := WinSetCp(Hmq, LangCp(Lang));
End;

{ texte dans la fenetre d'un choix (Y du bas, coordonnees de PM) }
Procedure ChLabel(Hps, X, Y : LongInt; S : String);
Var Rc : Array[0..3] Of LongInt;
Begin
  PutZ(LongInt(@TxtBuf), S);
  Rc[0] := X; Rc[1] := Y; Rc[2] := X + TxtW(S); Rc[3] := Y + 16;
  Dummy := WinDrawText(Hps, Length(S), LongInt(@TxtBuf), LongInt(@Rc), CLR_BLACK, CLR_PALEGRAY, 0);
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
        If ChItem = CF_PRINTER Then
        Begin
          { titres des deux listes de l'imprimante }
          ChLabel(Hps, 12, Rc[3] - 22, L('Mod'#138'le (pilote)', 'Model (driver)', 'Modell (Treiber)', 'Modelo (controlador)',
                  'Modello (driver)', 'Modeli (drejtuesi)'));
          ChLabel(Hps, 336, Rc[3] - 22, 'Port');
        End;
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
      End
      Else If (Lo16(Mp1) = ID_CHLIST) And (ChItem = CF_LANG) Then
        ChoiceProc := LangItem(Mp2);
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
  { imprimante : liste des modeles et liste des ports, cote a cote }
  If I = CF_PRINTER Then W := 480;
  Dummy := WinSetWindowPos(ChFrame, HWND_TOP, (ScrW - W) Div 2, (ScrH - Hh) Div 2, W, Hh,
                           SWP_SIZE Or SWP_MOVE Or SWP_ZORDER Or SWP_SHOW Or SWP_ACTIVATE);
  { pays : liste dessinee par son proprietaire (un drapeau devant chaque
    pays, WM_DRAWITEM de ChoiceProc) ; langues aussi (nom dans sa propre
    ecriture, LangItem) }
  If (I = CF_COUNTRY) Or (I = CF_LANG) Then K := LS_OWNERDRAW Else K := 0;
  If I = CF_PRINTER Then
  Begin
    ChList := WinCreateWindow(ChClient, WC_LISTBOX, Z(''), WS_VISIBLE Or WS_TABSTOP, 10, 44, 316, Hh - 104,
                              ChClient, HWND_BOTTOM, ID_CHLIST, 0, 0);
    ChPort := WinCreateWindow(ChClient, WC_LISTBOX, Z(''), WS_VISIBLE Or WS_TABSTOP, 334, 44, W - 352, Hh - 104,
                              ChClient, HWND_BOTTOM, ID_CHPORT, 0, 0);
    For K := 0 To NPrnPort - 1 Do Dummy := WinSendMsg(ChPort, LM_INSERTITEM, -1, Z(PrnPortName[K]));
    Dummy := WinSendMsg(ChPort, LM_SELECTITEM, PrnPort, 1);
  End
  Else
    ChList := WinCreateWindow(ChClient, WC_LISTBOX, Z(''), WS_VISIBLE Or WS_TABSTOP Or K, 10, 44, W - 28, Hh - 84,
                              ChClient, HWND_BOTTOM, ID_CHLIST, 0, 0);
  If I = CF_LANG Then
  Begin
    { langues dans l'ordre LxOrder, chacune dans son ecriture (LangItem) }
    For K := 0 To CfgCnt[I] - 1 Do Dummy := WinSendMsg(ChList, LM_INSERTITEM, -1, Z(LxCode[LxOrder[K]]));
    For K := 0 To CfgCnt[I] - 1 Do
      If LxOrder[K] = CfgVal[I] Then Dummy := WinSendMsg(ChList, LM_SELECTITEM, K, 1);
  End
  Else
  Begin
    For K := 0 To CfgCnt[I] - 1 Do Dummy := WinSendMsg(ChList, LM_INSERTITEM, -1, Z(CfgNames(I, K)));
    Dummy := WinSendMsg(ChList, LM_SELECTITEM, CfgVal[I], 1);
  End;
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
  { tout ce qui n'est pas nomme ci-dessous est dans la base : ainsi UPS.EXE
    (surveillance des onduleurs, dossier Systeme OS2-Zero), qui doit pouvoir
    arreter proprement un systeme installe, et son pilote GAMEPAD.DLL ;
    de meme CAPTEURS.EXE (Temperature et voltage, dossier Configuration du
    systeme, aussi commande CAPTEURS en mode texte) ; et DDINSTAL.EXE
    (Configuration des unites, dossier Configuration du systeme, demande
    165 : pilotes installes par leurs profils .DDP), dont les exemples
    C:\DDINSTAL (profils et pilotes) sont copies comme tous les
    repertoires d'exemples (AddFiles) ; et HTOP.EXE (demande 273 :
    visualiseur des processus en mode texte, plein ecran, fenetre OS/2
    et SSH), une commande du systeme comme MEM ; et SMPTEST.EXE (demande
    398 : etat des processeurs et essai du calcul en parallele sur un
    noyau multiprocesseur), commande du systeme elle aussi }
  { CARTOGRA.PAK (cartes de Cartographium) n'est pas recopie : il est
    deplie dans C:\CARTOGRA (etape CS_PAK, PakStep) }
  If (U = 'CONFIG.SYS') Or (U = 'OS2BOOT') Or (U = 'INSTALL.EXE') Or (U = 'CARTOGRA.PAK') Then Wanted := False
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
          (U = 'MOUSETRP.EXE') Or (U = 'MONOPOLY.EXE') Or (U = 'FERME.EXE') Or (U = 'ZOO.EXE') Or (U = 'SMILINGS.EXE') Or (U = 'IMPERIUM.EXE') Or (U = 'WINTER.EXE') Or (U = 'VIVEO.EXE') Or (U = 'LORENZO.EXE') Or (U = 'LORENZOK.EXE') Or (U = 'SPACE.EXE') Or (U = 'APOCAL.EXE') Or (U = 'ZEROXDER.EXE') Or (U = 'BOMBE.EXE') Or
          (U = 'ASTROMAN.EXE') Or (U = 'REVES.EXE') Or (U = 'CROSSGEN.EXE') Or (U = 'GSODOKU.EXE') Or (U = 'MAKEMAZE.EXE') Or (U = 'FRACTAL.EXE') Or
          { Cuisiner (recettes de cuisine, dossier Loisirs) }
          (U = 'CUISINE.EXE') Or
          { Mariage (planification d'un mariage, dossier Loisirs) }
          (U = 'MARIAGE.EXE') Or
          { Cadre de Bloc (portage de LEOCAD.PAS du depot CloneDRAW, dossier
            Loisirs) ; ses pieces et plans sont dans C:\CADBLOC }
          (U = 'CADBLOC.EXE') Or
          { Piscine (vue aerienne, proprietes, entretien et consommation
            d'une piscine, dossier Loisirs) ; ses exemples sont dans
            C:\PISCINE }
          (U = 'PISCINE.EXE') Or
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
          { Zero Scream Tracker (ST.PAS, lecteur et editeur de modules .STM et
            .MOD en mode texte) ; ses exemples C:\ST sont copies comme tous
            les repertoires d'exemples (AddFiles) }
          (U = 'ST.EXE') Or
          { Son (SOUND.PAS, objet de la Configuration du systeme : volume,
            egaliseur, sons du systeme ; demande 174) : il importe MDM.DLL ;
            les sons du systeme (SYS*.WAV) sont pris par '.WAV' }
          (U = 'SOUND.EXE') Or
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
          { Televiseur (TV.PAS) : syntoniseur TV USB ; demonstration C:\TV\DEMO.TS }
          (U = 'TV.EXE') Or
          (Pos('.MP3', U) > 0) Then Wanted := OptMM <> 0
  Else If (U = 'TCPIP32.DLL') Or (U = 'E1000.DLL') Or (U = 'PCNET.DLL') Or (U = 'ENA.DLL') Or (U = 'XENNET.DLL') Or (U = 'IFCONFIG.EXE') Or (U = 'PING.EXE') Or
          (U = 'HOST.EXE') Or (U = 'WGET.EXE') Or (U = 'IPCONFIG.EXE') Or (U = 'CURL.EXE') Or (U = 'OUTLINK.EXE') Or (U = 'SMB.IFS') Or (U = 'NET.EXE') Or
          { commande FTP (clone de la commande ftp, demande 400) }
          (U = 'FTP.EXE') Or
          (U = 'FTPCLI.EXE') Or (U = 'SSHCLI.EXE') Or (U = 'MSTSC.EXE') Or (U = 'SVNCLI.EXE') Or
          (U = 'GITCLI.EXE') Or (U = 'WEBSRV.EXE') Or (U = 'RDPSRV.EXE') Or (U = 'RDPDR.IFS') Or (U = 'SSHSRV.EXE') Or (U = 'FTPSRV.EXE') Or (U = 'ZEROSMB.EXE') Or
          { Serveur VPN (WireGuard, APPS/VPNSRV.PAS) }
          (U = 'VPNSRV.EXE') Or
          { Serveur Git (git:// et smart HTTP, APPS/GITSRV.PAS) }
          (U = 'GITSRV.EXE') Or
          { Migration de VCS (Git, SVN, Mercurial, CVS -> Git, SVN, APPS/VCSMIG.PAS) }
          (U = 'VCSMIG.EXE') Or
          { Serveur de courriel (SMTP, POP2, POP3, IMAP4rev1, APPS/MAILSRV.PAS) }
          (U = 'MAILSRV.EXE') Or
          { UniPascal Administration et l'archive d'UniPascal (CRM en PSP) }
          (U = 'UPADMIN.EXE') Or (U = 'UNIPASCL.PAK') Or
          { CMS Administration et l'archive du CMS (blogue et site Web en PSP) }
          (U = 'CMSADMIN.EXE') Or (U = 'CMS.PAK') Or
          { JURON Administration et l'archive de JURON (gestion de projets agile en PSP) }
          (U = 'JURADMIN.EXE') Or (U = 'JURON.PAK') Or
          { Client IRC (Internet Relay Chat) }
          (U = 'IRCCLI.EXE') Or
          { Zero TeleMate (TM.PAS) : communication par modem et Telnet }
          (U = 'TM.EXE') Or
          { Client Usenet (NNTP) }
          (U = 'NNTPCLI.EXE') Or
          { Client Gopher }
          (U = 'GOPHERCL.EXE') Or
          { Client Torrent (BitTorrent) }
          (U = 'TORRENT.EXE') Or
          { Client SourceForge (APPS/SFCLIENT.PAS) : projets Subversion de SourceForge }
          (U = 'SFCLIENT.EXE') Or
          { Bluetooth (APPS/BLUETOOT.PAS) : peripheriques Bluetooth par un
            adaptateur USB ou une carte PCIe combinee (HCI par GAMEPAD.DLL) }
          (U = 'BLUETOOT.EXE') Or
          { WiFi (APPS/WIFI.PAS) : adaptateurs sans fil (PCI et USB), connexion
            actuelle (TCPIP32) et mode demonstration a reseaux simules }
          (U = 'WIFI.EXE') Or
          { Support 24x7 (APPS/SUPPORT.PAS) : surveillance de sites Web chaque
            minute et courriel d'alerte (SMTP) quand un site ne repond plus }
          (U = 'SUPPORT.EXE') Or
          { Messagerie Telegram (MTProto 2.0) et Configuration TCP/IP }
          (U = 'TELEGRAM.EXE') Or (U = 'TCPCFG.EXE') Or
          { Watchium (APPS/WATCHIUM.PAS) : cameras de surveillance (Amazon
            Blink, Reolink, Tapo, Amcrest, Axis, generiques) }
          (U = 'WATCHIUM.EXE') Or
          { Serveur de jeux (GNP/1) et GAMENET.DLL, son client pour les jeux en ligne }
          (U = 'GAMESRV.EXE') Or (U = 'GAMENET.DLL') Or
          { Serveur DNS (RFC 1035, port 53 ; APPS/DNSSRV.PAS) }
          (U = 'DNSSRV.EXE') Or
          { Serveur Gopher (RFC 1436, port 70 ; APPS/GOPHSRV.PAS) }
          (U = 'GOPHSRV.EXE') Then
    Wanted := OptNet <> 0
  Else If (U = 'DEVMGR.EXE') Or (U = 'TASKMGR.EXE') Or (U = 'BROWSER.EXE') Or (U = 'VIRTUAL.EXE') Or (U = 'NC.EXE') Or
          { dossier Systeme OS2-Zero : Emulateur PC (processeur 8086/80386 emule) }
          (U = 'EMULPC.EXE') Or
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
          { Developer Kit : Pascal Developer et OS2PC (base) ; ses 55 exemples
            sont dans le sous-repertoire PASCAL du CD, toujours copie (C:\PASCAL) ;
            Zero Turbo Pascal (EDI texte du meme compilateur) et Zero Turbo
            Debugger (debogueur texte) ; Zero Turbo C++ (TC, EDI texte de CPPC
            --turbocpp, demande 228 ; exemples dans C:\TCPP, toujours copie) }
          (U = 'PASDEV.EXE') Or (U = 'OS2PC.EXE') Or (U = 'TURBO.EXE') Or (U = 'TC.EXE') Or (U = 'BP.EXE') Or (U = 'TD.EXE') Or (U = 'GETSRC.EXE') Or (U = 'CALC.EXE') Or (U = 'EXPLORER.EXE') Or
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
          { dossier Science : Cartographium (QGIS.PAS de GEO-COMMANDER) et son
            moteur de traitement (QGIS_PROCESS.PAS) ; les cartes d'exemple
            sont dans CARTOGRA.PAK (CD d'installation seulement), deplie
            dans C:\CARTOGRA (PakStep) }
          (U = 'CARTOGRA.EXE') Or (U = 'CARTPROC.EXE') Or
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
          { dossier Developer Kit : Zero CodeView (debogueur en mode texte) ;
            son exemple CVDEMO est dans le sous-repertoire CV du CD }
          (U = 'CV.EXE') Or
          (U = 'SQLDEV.EXE') Or (U = 'SQLCMD.EXE') Or (U = 'PF.EXE') Or
          { dossier Productivite : Davidson Project (gestion de projets,
            depot OFFICE-0) ; ses projets d'exemple sont dans C:\DAVIDSON }
          (U = 'DAVIDSON.EXE') Or
          { dossier Productivite : Acces (bases de donnees, depot OFFICE-0) ;
            ses bases d'exemple sont dans C:\ACCES }
          (U = 'ACCES.EXE') Or
          { dossier Productivite : AutraCAD (dessin assiste par ordinateur,
            AUTOCAD.PAS du depot CloneDRAW) ; ses dessins d'exemple sont
            dans C:\AUTRACAD }
          (U = 'AUTRACAD.EXE') Or
          { dossier Productivite : Zero 1-2-3 (tableur en mode texte facon
            Lotus 1-2-3, 123.PAS d'apres le prototype de Corail) ; ses
            feuilles d'exemple .WK1 sont dans C:\123 }
          (U = '123.EXE') Or
          { dossier Productivite : Zero dBASE (gestionnaire de bases de
            donnees facon dBASE III Plus, DBASE.PAS d'apres le prototype de
            Corail) ; ses bases, index, rapports et programmes d'exemple
            sont dans C:\DBASE }
          (U = 'DBASE.EXE') Or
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
          { dossier Technologie : Calendrier agricole (CALAGRIC.PAS, portage
            d'AlimBase ; ses cultures sont dans l'executable) }
          (U = 'CALAGRIC.EXE') Or
          { dossier Developer Kit : GW-BASIC (depot GWBASIC-0) et ses
            programmes d'exemple .BAS (C:\GWBASIC) }
          (U = 'GWBASIC.EXE') Or (Copy(U, Length(U) - 3, 4) = '.BAS') Or
          { dossier Developer Kit : MASM (DEV-COOLS) et ses exemples .ASM
            (C:\MASM) }
          (U = 'MASM.EXE') Or (Copy(U, Length(U) - 3, 4) = '.ASM') Or
          { dossier Developer Kit : HC (aide WinHelp) et RC (ressources d'OS/2
            et de Windows), portes de DEV-COOLS ; leurs exemples C:\HC et
            C:\RC sont copies comme tous les repertoires d'exemples }
          (U = 'HC.EXE') Or (U = 'RC.EXE') Or
          { dossier Developer Kit : assembleurs de DEV-COOLS (ML 80386,
            ASM68, ASM8080, ASMZ80, ASM6502, ASMZ8000, OS9ASM, ASM430, ASM89,
            ASMPCODE) et ASMARM, et Assembler Developer qui les pilote ;
            exemples dans C:\ASMDEV (repertoire d'exemples, toujours copie) }
          (U = 'ML.EXE') Or (U = 'ASM68.EXE') Or (U = 'ASM8080.EXE') Or (U = 'ASMZ80.EXE') Or
          (U = 'ASM6502.EXE') Or (U = 'ASMZ8000.EXE') Or (U = 'OS9ASM.EXE') Or (U = 'ASM430.EXE') Or
          (U = 'ASM89.EXE') Or (U = 'ASMPCODE.EXE') Or (U = 'ASMARM.EXE') Or (U = 'ASMDEV.EXE') Or
          { dossier Developer Kit : desassembleurs de DEV-COOLS (demande 164) }
          (U = 'DIS6502.EXE') Or (U = 'DIS6809.EXE') Or (U = 'DIS8080.EXE') Or (U = 'DISCRAY1.EXE') Or (U = 'DISDCU.EXE') Or
          (U = 'DISEXE.EXE') Or (U = 'DISNT.EXE') Or (U = 'DISOBJ.EXE') Or (U = 'DISOVL.EXE') Or (U = 'DISPAK.EXE') Or
          (U = 'DISPCODE.EXE') Or (U = 'DISPRG.EXE') Or (U = 'DISSYS.EXE') Or (U = 'DISZ80.EXE') Or
          { dossier Developer Kit : compilateur Pascal/4, ses exemples .P4 et
            ODBC.INI (C:\PASCAL4) }
          (U = 'PASCAL4.EXE') Or (Copy(U, Length(U) - 2, 3) = '.P4') Or (U = 'ODBC.INI') Or
          { dossier Developer Kit : Pascal/4 Developer (EDI de PASCAL4) et
            l'exemple ABAP/4 a importer (C:\PASCAL4\*.ABP) }
          (U = 'P4DEV.EXE') Or (Copy(U, Length(U) - 3, 4) = '.ABP') Or
          { dossier Developer Kit : SolderRun-BPM (diagrammes de flux de
            donnees, SR.PAS de CloneDRAW) }
          (U = 'SOLDERUN.EXE') Or
          { dossier Developer Kit : Atelier de ressources (WORKSHOP.PAS de
            DEV-COOLS ; exemples dans C:\WORKSHOP, repertoire toujours copie) }
          (U = 'WORKSHOP.EXE') Or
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
          { commandes du systeme de base : SHUTDOWN (fermer l'ordinateur :
            arret, redemarrage, delai, annulation) et POWER (gestion de
            l'alimentation, portage de MSDOS-0) }
          (U = 'SHUTDOWN.EXE') Or (U = 'POWER.EXE') Or
          { dossier Configuration du systeme : Gestion de l'alimentation
            (situation de l'alimentation, reglages de POWER, arret ;
            demande 225) }
          (U = 'ALIMENT.EXE') Or
          { dossier Developer Kit : Zero QuickPascal (QP.PAS, EDI texte a la
            facon de QuickPascal qui compile avec OS2PC --quickpascal ;
            exemples .PAS dans C:\QP) }
          (U = 'QP.EXE') Or
          { dossier Developer Kit : compilateur Zero C# (CSC), son EDI Zero C#
            Developer (CSDEV) et les exemples .CS (C:\CSHARP) }
          (U = 'CSC.EXE') Or (U = 'CSDEV.EXE') Or (Copy(U, Length(U) - 2, 3) = '.CS') Or
          { dossier Developer Kit : Zero ASP.NET (ASPNET.EXE, demande 326),
            gestionnaire CGI des pages .aspx du serveur Web : il compile le
            site avec CSC.EXE, d'ou le meme composant que Zero C# }
          (U = 'ASPNET.EXE') Or
          { dossier Developer Kit : Zero Node.js (NODE, NPM, NPX) et son EDI
            Zero Node.js Developer (NODEDEV), exemples .JS dans C:\NODEJS }
          (U = 'NODE.EXE') Or (U = 'NPM.EXE') Or (U = 'NPX.EXE') Or (U = 'NODEDEV.EXE') Or
          { dossier Developer Kit : machine virtuelle Java (JVM.EXE, portage
            de JVM.PAS du depot DEV-COOLS, et son second nom JAVA.EXE) ; ses
            exemples (DEMOS.JAR et sources .JAV) sont dans C:\JAVADEMO }
          (U = 'JVM.EXE') Or (U = 'JAVA.EXE') Or
          { dossier Developer Kit : Perl Developer (PERLDEV, demande 220),
            EDI multifenetre qui lance PERL.EXE et CPAN.EXE }
          (U = 'PERLDEV.EXE') Or
          { dossier Developer Kit : PHP Developer (PHPDEV, demande 251), EDI
            multifenetre de PHP, Smarty et Twig qui execute les scripts par
            le PHP du Serveur Web (WEBSRV /PSP) ; exemples dans C:\PHP }
          (U = 'PHPDEV.EXE') Or
          { dossier Developer Kit : Zero Perl (PERL.EXE, interprete Perl 5)
            et Zero CPAN (CPAN.EXE, modules du CPAN), demande 219 ; leurs
            exemples .PL sont dans C:\PERL }
          (U = 'PERL.EXE') Or (U = 'CPAN.EXE') Or
          { dossier Developer Kit : Python Developer (PYDEV, demande 226),
            EDI multifenetre de PYTHON3.EXE, exemples .PY dans C:\PYTHON }
          (U = 'PYDEV.EXE') Or
          { dossier Developer Kit : compilateur Ada (ADAC), son EDI Ada
            Developer (ADADEV) et les exemples .ADB/.ADS (C:\ADA) }
          (U = 'ADAC.EXE') Or (U = 'ADADEV.EXE') Or (Copy(U, Length(U) - 3, 4) = '.ADB') Or
          (Copy(U, Length(U) - 3, 4) = '.ADS') Or
          { dossier Developer Kit : compilateur Modula-2 (MODULA2C), son EDI
            Modula-2 Developer (M2DEV) et les exemples .MOD/.DEF (C:\MODULA2) }
          (U = 'MODULA2C.EXE') Or (U = 'M2DEV.EXE') Or (Copy(U, Length(U) - 3, 4) = '.MOD') Or
          (Copy(U, Length(U) - 3, 4) = '.DEF') Or
          { dossier Developer Kit : compilateur Oberon (OBERONC), son EDI
            Oberon Developer (OBERDEV) et les exemples .OBN (C:\OBERON) }
          (U = 'OBERONC.EXE') Or (U = 'OBERDEV.EXE') Or (Copy(U, Length(U) - 3, 4) = '.OBN') Or
          { dossier Developer Kit : compilateur Fortran 77 (F77C) et son EDI
            Fortran 77 Developer (F77DEV) ; exemples .F dans C:\F77 }
          (U = 'F77C.EXE') Or (U = 'F77DEV.EXE') Or
          { dossier Developer Kit : compilateur COBOL (COBOLC) et son EDI
            Cobol Developer (COBOLDEV) ; exemples .CBL/.CPY dans C:\COBOL }
          (U = 'COBOLC.EXE') Or (U = 'COBOLDEV.EXE') Or
          { dossier Developer Kit : compilateur C++ (CPPC) et son EDI
            C++ Developer (CPPDEV) ; exemples dans C:\CPP }
          (U = 'CPPC.EXE') Or (U = 'CPPDEV.EXE') Or
          { dossier Developer Kit : compilateur Rust (RUSTC) et son EDI
            Rust Developer (RUSTDEV) ; exemples .RS dans C:\RUST }
          (U = 'RUSTC.EXE') Or (U = 'RUSTDEV.EXE') Or
          { dossier Developer Kit : compilateur TypeScript (TSC, Zero
            TypeScript : JavaScript ou executables OS/2, Windows et DOS) et
            son EDI TypeScript Developer (TSDEV) ; exemples .TS dans C:\TS }
          (U = 'TSC.EXE') Or (U = 'TSDEV.EXE') Or
          { dossier Developer Kit : compilateur PL/I (PL1C, demande 270) et
            son EDI PL/1 Developer (PL1DEV, demande 271) ; exemples .PLI
            dans C:\PL1 }
          (U = 'PL1C.EXE') Or (U = 'PL1DEV.EXE') Or
          { dossier Developer Kit : compilateur Jovial 73 (JOVIALC, demande
            386, d'apres JOVIAL86 et JOVCW32 de DEV-COOLS) ; exemples .JOV
            dans C:\JOVIAL }
          (U = 'JOVIALC.EXE') Or
          { dossier Developer Kit : Jovial Developer (JOVDEV, demande 404),
            EDI MDI de JOVIALC }
          (U = 'JOVDEV.EXE') Or
          { dossier Developer Kit : compilateur Java (JAVAC, demande 406 :
            fichiers .class, ou executables OS/2, Windows et DOS avec /T:) ;
            exemples .JAV dans C:\JAVA }
          (U = 'JAVAC.EXE') Or
          { dossier Developer Kit : compilateur Ruby (RUBYC) et son EDI
            Ruby Developer (RUBYDEV) ; exemples .RB dans C:\RUBY }
          (U = 'RUBYC.EXE') Or (U = 'RUBYDEV.EXE') Or
          { dossier Developer Kit : commande SASS (compilateur SCSS vers CSS
            porte de DEV-COOLS, demande 272) ; exemples .SCS dans C:\SASS }
          (U = 'SASS.EXE') Or
          { dossier Developer Kit : Vitrine Studio (solutions .SLN, exemple
            dans C:\VITRINE) et Vitrine Studio Code (CODE ., exemple dans
            C:\VSCODE) }
          (U = 'DEVENV.EXE') Or (U = 'CODE.EXE') Or
          { dossier Developer Kit : ZeroCode (agent de programmation, clone
            d'OpenCode) ; exemples et sessions dans C:\ZEROCODE }
          (U = 'ZEROCODE.EXE') Or
          { commande CONDA (clone de conda : environnements et paquets
            Python ; canal local dans C:\CONDAPKG) et ZeroConda (ZCONDA,
            interface de gestion dans l'esprit d'Anaconda Navigator) }
          (U = 'CONDA.EXE') Or (U = 'ZCONDA.EXE') Or
          { commande PIP (clone de pip : wheels Python pures depuis PyPI
            ou l'index local C:\PIPPKG, dans le site-packages de
            PYTHON3.EXE) }
          (U = 'PIP.EXE') Or
          { dossier Developer Kit : Logo (langage a tortue de DEV-COOLS) ;
            ses exemples .LGO sont dans C:\LOGO }
          (U = 'LOGO.EXE') Or
          { commande PSCRIPT : interpreteur PascalScript (DEV-COOLS) ;
            exemples dans C:\PSCRIPT }
          (U = 'PSCRIPT.EXE') Or
          { commande CSCRIPT : hote de script VBScript (DEV-COOLS) ;
            exemples dans C:\CSCRIPT }
          (U = 'CSCRIPT.EXE') Or
          { commandes du systeme de base portees du depot corail : archives
            (ARJ, LHICE, UNZIP), images de disquette (DISKPC, UNDISKPC), WC,
            ACALC (calculatrice arithmetique, demande 365), ARC (archives
            .ARC de SEA, demande 377), TAR (clone de GNU tar, demande 390) }
          (U = 'ARJ.EXE') Or (U = 'TAR.EXE') Or (U = 'ACALC.EXE') Or (U = 'ARC.EXE') Or (U = 'LHICE.EXE') Or (U = 'UNZIP.EXE') Or (U = 'DISKPC.EXE') Or
          (U = 'UNDISKPC.EXE') Or (U = 'WC.EXE') Or
          { commande UPTIME (demande 388 : temps ecoule depuis le demarrage,
            clone de uptime d'Unix), une commande du systeme comme MEM }
          (U = 'UPTIME.EXE') Or
          { commande RAR (clone de RAR 6.02 : archives RAR 5.0) }
          (U = 'RAR.EXE') Or
          { commande GREP (portee de LINUX-0 : motifs dans les fichiers ou
            l'entree standard, a droite d'un tube) }
          (U = 'GREP.EXE') Or
          { commande EDIT (EDIT.PAS, portage d'EDIT.PAS de Pasdows95) :
            editeur de texte en mode texte, plein ecran ou fenetre OS/2 ;
            objet Edit du dossier Productivite }
          (U = 'EDIT.EXE') Or
          { dossier Systeme OS2-Zero : Bash plein ecran et Bash en fenetre
            (BASH.PAS, interpreteur bash) }
          (U = 'BASH.EXE') Or
          { dossier Systeme OS2-Zero : Zero PowerSheller plein ecran et en
            fenetre (ZPSHELL.PAS, interpreteur de commandes a objets) }
          (U = 'ZPSHELL.EXE') Or
          { dossier Systeme OS2-Zero : Fenetre Atari ST et Atari ST plein
            ecran (APPS/ATARIST.PAS ; programmes du ST dans C:\ATARIST) }
          (U = 'ATARIST.EXE') Or
          { dossier Systeme OS2-Zero : Fenetre Amiga et Amiga plein ecran
            (APPS/AMIGA.PAS ; programmes de l'Amiga dans C:\AMIGA) }
          (U = 'AMIGA.EXE') Or
          { dossier Systeme OS2-Zero : Fenetre C64 et C64 plein ecran
            (APPS/C64.PAS ; sa ROM maison C64ROM.BIN, qui n'est pas un
            .EXE, va dans la base comme tout fichier non nomme ici ;
            lecteur 8 et exemples dans C:\C64) }
          (U = 'C64.EXE') Or
          { dossier Systeme OS2-Zero : Fenetre Apple II et Apple II plein
            ecran (APPS/APPLE2.PAS ; ROM maison OS2ZERO.ROM et exemples dans
            C:\APPLE2) }
          (U = 'APPLE2.EXE') Or
          { dossier Systeme OS2-Zero : OS-9 Level I en fenetre et plein
            ecran (APPS/OS9.PAS ; disque /D0 dans C:\OS9) }
          (U = 'OS9.EXE') Or
          { dossier Systeme OS2-Zero : COS (Cray-1) en fenetre et plein ecran
            (APPS/COS.PAS ; exemples, jeux permanents et sorties dans C:\COS) }
          (U = 'COS.EXE') Or
          { dossier Systeme OS2-Zero : Grep pour OS2Zero (recherche de texte
            dans les fichiers, ouvert aussi par l'Explorateur) }
          (U = 'ZGREP.EXE') Or
          { dossier Productivite : Calendrier et Horloge ; dossier Systeme
            OS2-Zero : Editeur Hex (ouvert aussi par l'Explorateur) ;
            commande LINK (editeur de liens de DEV-COOLS, objets de MASM) }
          (U = 'CALENDAR.EXE') Or (U = 'CARNET.EXE') Or (U = 'HORLOGE.EXE') Or (U = 'HEXEDIT.EXE') Or (U = 'LINK.EXE') Or
          (U = 'ARCHIVE.EXE') Or
          { dossier Systeme OS2-Zero : Cleorium (gestionnaire de mots de
            passe, bases KeePass ; exemple C:\CLEORIUM\EXEMPLE.KDB) et
            Emulateur NES (ROM de demonstration C:\NES\OS2DEMO.NES ; les
            fichiers des sous-repertoires sont toujours copies) }
          (U = 'CLEORIUM.EXE') Or (U = 'NES.EXE') Or
          { commande git (Zero Git, GIT.PAS) }
          (U = 'GIT.EXE') Or
          { Zero Lazygit (LAZYGIT.PAS) : interface texte de git en
            panneaux, avec la commande git }
          (U = 'LAZYGIT.EXE') Or
          { commande svn (client Subversion, SVN.PAS) }
          (U = 'SVN.EXE') Or
          { demande 301 : commandes cvs (Zero CVS, CVS.PAS) et hg (Zero Hg,
            clone de Mercurial, HG.PAS) }
          (U = 'CVS.EXE') Or (U = 'HG.EXE') Or
          { dossier Systeme OS2-Zero : WIN-OS/2 plein ecran et en fenetre
            (WINOS2.EXE, programmes Windows 3.x) }
          (U = 'WINOS2.EXE') Or
          { dossier Systeme OS2-Zero : Emulateur PS1 (demonstration
            C:\PS1\OS2DEMO.EXE et OS2DEMO.ISO) }
          (U = 'PS1.EXE') Or
          { dossier Systeme OS2-Zero : Informations systeme (systeme,
            processeur, memoire, disques, affichage, peripheriques,
            pilotes, reseau ; rapport texte) }
          (U = 'SYSINFO.EXE') Or
          { dossier Urgence : Compteur Geiger (compteurs GQ GMC-300E, 500+,
            600 PRO... par USB ou port serie), toujours installe }
          (U = 'GEIGER.EXE') Or
          { couche Linux (ELFRUN.EXE, demande 230) : le chargeur du noyau la
            lance pour tout programme ELF ; toujours installee }
          (U = 'ELFRUN.EXE') Or
          { couche macOS (MACHORUN.EXE, demande 240) : lancee par le noyau
            pour tout programme Mach-O 64 bits (x86-64, arm64) ou universel ;
            toujours installee }
          (U = 'MACHORUN.EXE') Or
          (U = 'VP.EXE') Then Wanted := True
  Else If (Pos('.EXE', U) > 0) And (U <> 'CMD.EXE') Then Wanted := OptUtil <> 0;
End;

{ systeme de fichiers de la partition cible (textes) }
Function FsTxt : String;
Begin
  If TgtFat Then FsTxt := 'FAT32' Else If TgtNtfs Then FsTxt := 'NTFS' Else FsTxt := 'HPFS';
End;

Procedure PakScan; Forward;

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
    Dirs : Array[0..127] Of String[12];  { 128 repertoires d'exemples (32 avant Cadre de Bloc,
                                           64 avant Piscine : 60 etaient deja pris) }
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
      If ((A And $10) <> 0) And (S <> '.') And (S <> '..') And (Length(S) <= 12) And (ND < 128) Then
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
  { cartes de Cartographium : CARTOGRA.PAK, deplie dans C:\CARTOGRA (sa
    taille une fois deplie compte dans l'espace necessaire) }
  PakScan;
  If PakState = 1 Then TotBytes := TotBytes + PakTotal;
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
      TextAt(Hps, X + 40, Y + 16, Copy(CfgText(I, CfgVal[I]), 1, 24), CLR_BLACK, CLR_WHITE);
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
  CfgCnt[CF_PRINTER] := NPrn; CfgCnt[CF_MMEDIA] := 5; CfgCnt[CF_SCSI] := 2;
  CfgSpin[CF_CDROM] := True; CfgSpin[CF_PRINTER] := True; CfgSpin[CF_MMEDIA] := True; CfgSpin[CF_SCSI] := True;
  CfgVal[CF_LANG] := Lang; CfgVal[CF_COUNTRY] := DefCountry[Lang]; CfgVal[CF_KBD] := DefCountry[Lang];
  PrnPort := 0;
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
{ file d'attente de l'imprimante : LPT1Q, LPT2Q, LPT3Q, COM1Q, COM2Q ou
  FILEQ (fichier) }
Function PrnQueue : String;
Begin
  If PrnPort = NPrnPort - 1 Then PrnQueue := 'FILEQ' Else PrnQueue := PrnPortName[PrnPort] + 'Q';
End;

{ imprimante choisie (demande 321) : ecrite dans le profil du systeme du
  disque installe (OS2SYS.INI), la ou PMSPL.DLL lit ses imprimantes et
  ses files d'attente au premier travail : imprimante PRINTER1 (port,
  pilote "PILOTE.Modele", file), sa file d'attente (processeur PMPRINT,
  priorite 5), file et imprimante par defaut, repertoire C:\SPOOL.
  Aucune imprimante : rien n'est ecrit (PMSPL cree PRINTER1, IBMNULL sur
  LPT1, comme avant). }
Procedure PrnPut(Hini : LongInt; App, Key, Val : String);
Var A, K, B : Array[0..259] Of Byte;
Begin
  PutZ(LongInt(@A), App); PutZ(LongInt(@K), Key); PutZ(LongInt(@B), Val);
  Dummy := PrfWriteProfileString(Hini, LongInt(@A), LongInt(@K), LongInt(@B));
End;

Procedure WritePrinter;
Var Hini, V : LongInt; Q, Pt, Drv : String;
Begin
  V := CfgVal[CF_PRINTER];
  If (V <= 0) Or (V >= NPrn) Then Exit;
  Hini := PrfOpenProfile(Hab, Z(Dst('OS2SYS.INI')));
  If Hini = 0 Then Exit;
  Q := PrnQueue; Pt := PrnPortName[PrnPort]; Drv := PrnDriver[V];
  PrnPut(Hini, 'PM_SPOOLER', 'DIR', 'C:\SPOOL;');
  PrnPut(Hini, 'PM_SPOOLER', 'QUEUE', Q + ';');
  PrnPut(Hini, 'PM_SPOOLER', 'PRINTER', 'PRINTER1;');
  PrnPut(Hini, 'PM_SPOOLER_PRINTER', 'PRINTER1', Pt + ';' + Drv + ';' + Q + ';;');
  PrnPut(Hini, 'PM_SPOOLER_PRINTER_DESCR', 'PRINTER1', PrnModel[V] + ';');
  PrnPut(Hini, 'PM_SPOOLER_QUEUE', Q, 'PRINTER1;5;0;0;0;;PMPRINT;;' + Drv + ';0;');
  PrnPut(Hini, 'PM_SPOOLER_QUEUE_DESCR', Q, PrnModel[V] + ' (' + Pt + ');');
  Dummy := PrfCloseProfile(Hini);
End;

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
  { demande 327 : repertoire ETC de TCP/IP, comme OS/2 Warp (HOSTS) }
  WLine(H, 'SET ETC=C:\MPTN\ETC');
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
  { trente-deux langues ajoutees : la page de la langue (852, 857, 862,
    866, 869, 874, 921, 1006, 1048, 1125, 1258, 57002 a 57011) en seconde
    position aussi ; maltais (demande 162) : 850,853 }
  If LangCp(Lang) <> 850 Then WLine(H, 'CODEPAGE=850,' + IStr(LangCp(Lang)))
  Else WLine(H, 'CODEPAGE=850,437');
  WLine(H, 'DEVINFO=KBD,' + KbdCode[CfgVal[CF_KBD]] + ',C:\KEYBOARD.DCP');
  If CfgVal[CF_MOUSE] = 0 Then WLine(H, 'DEVICE=C:\MOUSE.SYS TYPE=PS2$');
  If CfgVal[CF_SERIAL] = 1 Then WLine(H, 'DEVICE=C:\COM.SYS');
  If CfgVal[CF_APM] = 0 Then WLine(H, 'DEVICE=C:\APM.SYS');
  If CfgVal[CF_CDROM] = 0 Then WLine(H, 'BASEDEV=IBMIDECD.FLT');
  { imprimante (demande 321) : ecrite dans OS2SYS.INI par WritePrinter }
  If CfgVal[CF_PRINTER] > 0 Then
    WLine(H, 'REM Imprimante : ' + PrnModel[CfgVal[CF_PRINTER]] + ' sur ' + PrnPortName[PrnPort] + ' (pilote ' +
          PrnDriver[CfgVal[CF_PRINTER]] + ', file ' + PrnQueue + ' de PMSPL.DLL, dans OS2SYS.INI)');
  Dummy := DosClose(H);
  WritePrinter;
  WriteConfig := True;
End;

{ demande 327 : fichier HOSTS de TCP/IP a sa place d'OS/2 Warp,
  C:\MPTN\ETC\HOSTS (SET ETC=C:\MPTN\ETC dans CONFIG.SYS), avec au moins
  la ligne de localhost ; un HOSTS deja present (reinstallation) est garde }
Procedure WriteHosts;
Var H, A : LongInt;
Begin
  Dummy := DosCreateDir(Z(Dst('MPTN')), 0);
  Dummy := DosCreateDir(Z(Dst('MPTN\ETC')), 0);
  H := 0; A := 0;
  If DosOpen(Z(Dst('MPTN\ETC\HOSTS')), LongInt(@H), LongInt(@A), 0, 0, $10, $41, 0) <> 0 Then Exit;
  WLine(H, '# HOSTS d''OS2-Zero (C:\MPTN\ETC\HOSTS) : noms locaux, lus par TCPIP32.DLL');
  WLine(H, '# avant le DNS. Format : adresse nom [alias...] ; # commentaire.');
  WLine(H, '127.0.0.1       localhost');
  Dummy := DosClose(H);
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

{ ==================================================================== }
{ Cartes de Cartographium : CARTOGRA.PAK du CD-ROM d'installation      }
{ ==================================================================== }

{ Les cartes d'exemple de Cartographium (205 couches GeoJSON .GJS, 48
  projets .QGS, SOURCES.TXT : 11 Mo) ne sont plus un repertoire du CD :
  KERNEL/BUILD.sh les emballe dans CARTOGRA.PAK (TOOLS/MKPAK.PAS /Z,
  2,6 Mo), place a la racine du CD d'installation seulement (le CD en
  direct ne les a plus). INSTALL ne recopie pas l'archive : apres les
  autres fichiers (etape CS_PAK), il la deplie dans C:\CARTOGRA de la
  cible, un fichier par tic de la minuterie.
  Format UPAK version 2 (petit-boutiste) : 'UPAK', version (1 ou 2),
  puis des entrees 'D' longueur nom (repertoire), 'F' longueur nom
  taille(4) donnees (fichier stocke), 'Z' longueur nom taille
  d'origine(4) taille compressee(4) flux zlib (RFC 1950 : en-tete de 2
  octets, deflate RFC 1951, Adler-32 gros-boutiste), 'E' (fin).
  L'inflate est celui du noyau (ZxInflate, partie 13f de
  KERNEL/OS2KRNL.PAS : tables de decodage de 10 bits, puis lecture bit a
  bit des codes plus longs), ici sur des tampons indexes ; la somme
  Adler-32 de chaque fichier deplie est verifiee. }
Const
  PakFile = 'CARTOGRA.PAK';
  PakDir = 'CARTOGRA';
  PkLBase : Array[0..28] Of LongInt = (3, 4, 5, 6, 7, 8, 9, 10, 11, 13,
    15, 17, 19, 23, 27, 31, 35, 43, 51, 59, 67, 83, 99, 115, 131, 163,
    195, 227, 258);
  PkLExt : Array[0..28] Of LongInt = (0, 0, 0, 0, 0, 0, 0, 0, 1, 1, 1, 1,
    2, 2, 2, 2, 3, 3, 3, 3, 4, 4, 4, 4, 5, 5, 5, 5, 0);
  PkDBase : Array[0..29] Of LongInt = (1, 2, 3, 4, 5, 7, 9, 13, 17, 25,
    33, 49, 65, 97, 129, 193, 257, 385, 513, 769, 1025, 1537, 2049, 3073,
    4097, 6145, 8193, 12289, 16385, 24577);
  PkDExt : Array[0..29] Of LongInt = (0, 0, 0, 0, 1, 1, 2, 2, 3, 3, 4, 4,
    5, 5, 6, 6, 7, 7, 8, 8, 9, 9, 10, 10, 11, 11, 12, 12, 13, 13);
  PkClOrd : Array[0..18] Of LongInt = (16, 17, 18, 0, 8, 7, 9, 6, 10, 5,
    11, 4, 12, 3, 13, 2, 14, 1, 15);

Type
  TPkBytes = Array[0..$7FFFFFF] Of Byte;
  PPkBytes = ^TPkBytes;

Var
  PkSrc, PkDst : PPkBytes;
  PkIn, PkInEnd, PkBuf, PkCnt, PkOut, PkOutEnd : LongInt;
  { deux arbres de Huffman (0 : litteraux et longueurs, ou codes des
    longueurs ; 1 : distances), comme ZxTCnt... du noyau }
  PkTCnt : Array[0..31] Of LongInt;
  PkTSym : Array[0..639] Of LongInt;
  PkFast : Array[0..2047] Of LongInt;
  PkLens : Array[0..319] Of LongInt;
  PkTmp : Array[0..319] Of LongInt;
  PkNm : Array[0..255] Of Byte;

{ au moins 24 bits dans le tampon (des zeros apres la fin du flux) }
Procedure PkFill;
Begin
  While PkCnt <= 23 Do
  Begin
    If PkIn < PkInEnd Then
    Begin
      PkBuf := PkBuf Or (LongInt(PkSrc^[PkIn]) Shl PkCnt);
      Inc(PkIn);
    End;
    PkCnt := PkCnt + 8;
  End;
End;

Function PkBits(N : LongInt) : LongInt;
Begin
  PkFill;
  PkBits := PkBuf And ((1 Shl N) - 1);
  PkBuf := PkBuf Shr N;
  PkCnt := PkCnt - N;
End;

{ arbre T a partir des longueurs PkLens[0..N-1] ; Faux si les longueurs
  decrivent trop de codes }
Function PkBuild(T, N : LongInt) : Boolean;
Var L, S, C, R, J, Left : LongInt; Offs, Next : Array[0..16] Of LongInt;
Begin
  PkBuild := False;
  For L := 0 To 15 Do PkTCnt[T * 16 + L] := 0;
  For S := 0 To N - 1 Do Inc(PkTCnt[T * 16 + PkLens[S]]);
  PkTCnt[T * 16] := 0;
  Left := 1;
  For L := 1 To 15 Do
  Begin
    Left := Left * 2 - PkTCnt[T * 16 + L];
    If Left < 0 Then Exit;
  End;
  Offs[1] := 0;
  For L := 1 To 14 Do Offs[L + 1] := Offs[L] + PkTCnt[T * 16 + L];
  C := 0;
  Next[0] := 0;
  For L := 1 To 15 Do
  Begin
    C := (C + PkTCnt[T * 16 + L - 1]) Shl 1;
    Next[L] := C;
  End;
  For J := 0 To 1023 Do PkFast[T * 1024 + J] := 0;
  For S := 0 To N - 1 Do
  Begin
    L := PkLens[S];
    If L > 0 Then
    Begin
      PkTSym[T * 320 + Offs[L]] := S;
      Inc(Offs[L]);
      C := Next[L];
      Inc(Next[L]);
      If L <= 10 Then
      Begin
        { codes ecrits du bit de poids fort au plus faible : inverser }
        R := 0;
        For J := 1 To L Do
        Begin
          R := (R Shl 1) Or (C And 1);
          C := C Shr 1;
        End;
        J := R;
        While J < 1024 Do
        Begin
          PkFast[T * 1024 + J] := S * 16 + L;
          J := J + (1 Shl L);
        End;
      End;
    End;
  End;
  PkBuild := True;
End;

{ symbole suivant de l'arbre T, -1 si le code n'existe pas }
Function PkDecode(T : LongInt) : LongInt;
Var E, Code, First, Index, Count, L, B : LongInt;
Begin
  PkFill;
  E := PkFast[T * 1024 + (PkBuf And 1023)];
  If E <> 0 Then
  Begin
    L := E And 15;
    PkBuf := PkBuf Shr L;
    PkCnt := PkCnt - L;
    PkDecode := E Shr 4;
    Exit;
  End;
  Code := 0; First := 0; Index := 0; B := PkBuf;
  For L := 1 To 15 Do
  Begin
    Code := Code Or (B And 1);
    B := B Shr 1;
    Count := PkTCnt[T * 16 + L];
    If (Code >= First) And (Code - First < Count) Then
    Begin
      PkBuf := PkBuf Shr L;
      PkCnt := PkCnt - L;
      PkDecode := PkTSym[T * 320 + Index + Code - First];
      Exit;
    End;
    Index := Index + Count;
    First := (First + Count) Shl 1;
    Code := Code Shl 1;
  End;
  PkDecode := -1;
End;

{ inflate : flux deflate brut PkSrc^[Src..Src+SLen-1] -> PkDst^[0..DCap-1] ;
  rend le nombre d'octets produits, -1 si le flux est invalide }
Function PkInflate(Src, SLen, DCap : LongInt) : LongInt;
Var Last, Typ, N, I, Sym, Len, Dist, HLit, HDist, HCLen, P, Rep, V : LongInt;
Begin
  PkInflate := -1;
  PkIn := Src; PkInEnd := Src + SLen; PkBuf := 0; PkCnt := 0;
  PkOut := 0; PkOutEnd := DCap;
  Repeat
    Last := PkBits(1);
    Typ := PkBits(2);
    If Typ = 0 Then
    Begin
      { bloc stocke : aligne sur l'octet, longueur et son complement }
      I := PkCnt And 7;
      PkBuf := PkBuf Shr I;
      PkCnt := PkCnt - I;
      N := PkBits(16);
      If (N Xor PkBits(16)) <> $FFFF Then Exit;
      If PkOut + N > PkOutEnd Then Exit;
      For I := 1 To N Do
      Begin
        PkDst^[PkOut] := PkBits(8);
        Inc(PkOut);
      End;
    End
    Else If Typ = 1 Then
    Begin
      { codes fixes }
      For I := 0 To 143 Do PkLens[I] := 8;
      For I := 144 To 255 Do PkLens[I] := 9;
      For I := 256 To 279 Do PkLens[I] := 7;
      For I := 280 To 287 Do PkLens[I] := 8;
      If Not PkBuild(0, 288) Then Exit;
      For I := 0 To 29 Do PkLens[I] := 5;
      If Not PkBuild(1, 30) Then Exit;
    End
    Else If Typ = 2 Then
    Begin
      { codes dynamiques : longueurs codees par un premier arbre }
      HLit := PkBits(5) + 257;
      HDist := PkBits(5) + 1;
      HCLen := PkBits(4) + 4;
      If (HLit > 286) Or (HDist > 30) Then Exit;
      For I := 0 To 18 Do PkLens[I] := 0;
      For I := 0 To HCLen - 1 Do PkLens[PkClOrd[I]] := PkBits(3);
      If Not PkBuild(0, 19) Then Exit;
      P := 0;
      While P < HLit + HDist Do
      Begin
        Sym := PkDecode(0);
        If Sym < 0 Then Exit;
        If Sym < 16 Then
        Begin
          PkTmp[P] := Sym;
          Inc(P);
        End
        Else
        Begin
          If Sym = 16 Then
          Begin
            If P = 0 Then Exit;
            V := PkTmp[P - 1];
            Rep := 3 + PkBits(2);
          End
          Else If Sym = 17 Then
          Begin
            V := 0;
            Rep := 3 + PkBits(3);
          End
          Else
          Begin
            V := 0;
            Rep := 11 + PkBits(7);
          End;
          If P + Rep > HLit + HDist Then Exit;
          While Rep > 0 Do
          Begin
            PkTmp[P] := V;
            Inc(P);
            Dec(Rep);
          End;
        End;
      End;
      For I := 0 To HLit - 1 Do PkLens[I] := PkTmp[I];
      If Not PkBuild(0, HLit) Then Exit;
      For I := 0 To HDist - 1 Do PkLens[I] := PkTmp[HLit + I];
      If Not PkBuild(1, HDist) Then Exit;
    End
    Else Exit;
    If Typ <> 0 Then
      Repeat
        Sym := PkDecode(0);
        If Sym < 256 Then
        Begin
          If (Sym < 0) Or (PkOut >= PkOutEnd) Then Exit;
          PkDst^[PkOut] := Sym;
          Inc(PkOut);
        End
        Else If Sym > 256 Then
        Begin
          Sym := Sym - 257;
          If Sym > 28 Then Exit;
          Len := PkLBase[Sym] + PkBits(PkLExt[Sym]);
          Sym := PkDecode(1);
          If (Sym < 0) Or (Sym > 29) Then Exit;
          Dist := PkDBase[Sym] + PkBits(PkDExt[Sym]);
          If (Dist > PkOut) Or (PkOut + Len > PkOutEnd) Then Exit;
          For I := 0 To Len - 1 Do PkDst^[PkOut + I] := PkDst^[PkOut + I - Dist];
          PkOut := PkOut + Len;
        End;
      Until Sym = 256;
    If PkIn > PkInEnd Then Exit;
  Until Last = 1;
  PkInflate := PkOut;
End;

{ somme Adler-32 (RFC 1950) de PkDst^[0..N-1] ; des tranches de 3800
  octets gardent les sommes sous 2^31 }
Function PkAdler(N : LongInt) : LongInt;
Var S1, S2, K, P : LongInt;
Begin
  S1 := 1; S2 := 0; P := 0;
  While N > 0 Do
  Begin
    K := N;
    If K > 3800 Then K := 3800;
    N := N - K;
    While K > 0 Do
    Begin
      S1 := S1 + PkDst^[P];
      S2 := S2 + S1;
      Inc(P);
      Dec(K);
    End;
    S1 := S1 Mod 65521;
    S2 := S2 Mod 65521;
  End;
  PkAdler := (S2 Shl 16) Or S1;
End;

{ lire N octets de l'archive en A ; Faux si elle est tronquee }
Function PakRead(A, N : LongInt) : Boolean;
Var Got : LongInt;
Begin
  Got := 0;
  If N <= 0 Then PakRead := True
  Else PakRead := (DosRead(PakH, A, N, LongInt(@Got)) = 0) And (Got = N);
End;

{ ouvrir C:\CARTOGRA.PAK et lire son en-tete ('UPAK', version 1 ou 2) }
Function PakOpen : Boolean;
Var Hd : Array[0..7] Of Byte;
Begin
  PakOpen := False;
  PakH := OpenRead('C:\' + PakFile);
  If PakH = 0 Then Exit;
  If PakRead(LongInt(@Hd), 5) Then
    If (Hd[0] = 85) And (Hd[1] = 80) And (Hd[2] = 65) And (Hd[3] = 75) And (Hd[4] >= 1) And (Hd[4] <= 2) Then
    Begin
      PakOpen := True;
      Exit;
    End;
  Dummy := DosClose(PakH);
  PakH := 0;
End;

{ en-tete de l'entree suivante : Kind ('D', 'F', 'Z' ou 'E'), nom, taille
  d'origine OSz et taille dans l'archive CSz ; Faux si l'archive est
  tronquee ou si l'entree est inconnue }
Function PakEntry(Var Kind : LongInt; Var Nm : String; Var OSz, CSz : LongInt) : Boolean;
Var B : Array[0..7] Of Byte; K, N : LongInt;
Begin
  PakEntry := False;
  Nm := ''; OSz := 0; CSz := 0;
  If Not PakRead(LongInt(@B), 1) Then Exit;
  Kind := B[0];
  If Kind = Ord('E') Then
  Begin
    PakEntry := True;
    Exit;
  End;
  If (Kind <> Ord('D')) And (Kind <> Ord('F')) And (Kind <> Ord('Z')) Then Exit;
  If Not PakRead(LongInt(@B), 1) Then Exit;
  N := B[0];
  If (N = 0) Or Not PakRead(LongInt(@PkNm), N) Then Exit;
  For K := 0 To N - 1 Do Nm := Nm + Chr(PkNm[K]);
  { noms relatifs seulement (ni unite, ni racine, ni ..) }
  If (Pos(':', Nm) > 0) Or (Nm[1] = '\') Or (Pos('..', Nm) > 0) Then Exit;
  If Kind = Ord('F') Then
  Begin
    If Not PakRead(LongInt(@B), 4) Then Exit;
    OSz := RdL(LongInt(@B));
    CSz := OSz;
  End
  Else If Kind = Ord('Z') Then
  Begin
    If Not PakRead(LongInt(@B), 8) Then Exit;
    OSz := RdL(LongInt(@B));
    CSz := RdL(LongInt(@B) + 4);
    If CSz < 6 Then Exit;
  End;
  If (OSz < 0) Or (CSz < 0) Or (OSz > $4000000) Or (CSz > $4000000) Then Exit;
  PakEntry := True;
End;

{ CARTOGRA.PAK est-il a la racine du CD-ROM ? taille une fois deplie
  (ListFiles : espace necessaire et barre de progression) ; lu une fois }
Procedure PakScan;
Var Kind, OSz, CSz, A : LongInt; Nm : String;
Begin
  If PakState <> 0 Then Exit;
  PakState := 2; PakTotal := 0; PakFiles := 0;
  If Not PakOpen Then
  Begin
    { present mais illisible : l'etape CS_PAK le signalera }
    PakH := OpenRead('C:\' + PakFile);
    If PakH <> 0 Then
    Begin
      Dummy := DosClose(PakH);
      PakH := 0;
      PakState := 1;
    End;
    Exit;
  End;
  PakState := 1;
  While PakEntry(Kind, Nm, OSz, CSz) Do
  Begin
    If Kind = Ord('E') Then Break;
    If Kind <> Ord('D') Then
    Begin
      PakTotal := PakTotal + OSz;
      Inc(PakFiles);
      A := 0;
      If DosSetFilePtr(PakH, CSz, 1, LongInt(@A)) <> 0 Then Break;
    End;
  End;
  Dummy := DosClose(PakH);
  PakH := 0;
End;

{ tampon d'au moins N octets (DosAllocMem, agrandi au besoin) }
Function PakGrow(Var Buf, Cap : LongInt; N : LongInt) : Boolean;
Var P : LongInt;
Begin
  PakGrow := True;
  If (Buf <> 0) And (Cap >= N + 16) Then Exit;
  If Buf <> 0 Then Dummy := DosFreeMem(Buf);
  Buf := 0; Cap := 0;
  P := 0;
  If DosAllocMem(LongInt(@P), MaxI(N + 16, 65536), $13) <> 0 Then P := 0;
  If P = 0 Then
  Begin
    PakGrow := False;
    Exit;
  End;
  Buf := P;
  Cap := MaxI(N + 16, 65536);
End;

{ fermer l'archive et rendre les tampons (fin ou erreur du transfert) }
Procedure PakClose;
Begin
  If PakH <> 0 Then Dummy := DosClose(PakH);
  PakH := 0;
  If PakCBuf <> 0 Then Dummy := DosFreeMem(PakCBuf);
  If PakOBuf <> 0 Then Dummy := DosFreeMem(PakOBuf);
  PakCBuf := 0; PakCCap := 0; PakOBuf := 0; PakOCap := 0;
End;

Procedure PakBad;
Begin
  Fail(PakFile + L(' est endommag'#130' (archive tronqu'#130'e ou entr'#130'e inconnue).',
                   ' is damaged (truncated archive or unknown entry).',
                   ' ist besch'#132'digt (Archiv abgeschnitten).',
                   ' est'#160' da'#164'ado (archivo truncado).',
                   ' '#138' danneggiato (archivio troncato).',
                   ' '#137'sht'#137' i d'#137'mtuar (arkiv i cunguar).'));
End;

{ une etape de CS_PAK : l'entree suivante de CARTOGRA.PAK (repertoire,
  ou fichier deplie, verifie et ecrit dans C:\CARTOGRA de la cible) }
Procedure PakStep;
Var Kind, OSz, CSz, N, H, W, B0, B1, Ad, Data, K : LongInt; Nm, Out : String;
Begin
  If PakH = 0 Then
  Begin
    If Not PakOpen Then
    Begin
      Fail(L('Impossible de lire ', 'Cannot read ', 'Nicht lesbar: ', 'No se puede leer ', 'Impossibile leggere ',
             'Nuk lexohet ') + 'C:\' + PakFile + '.');
      Exit;
    End;
    Dummy := DosCreateDir(Z(Dst(PakDir)), 0);
  End;
  If Not PakEntry(Kind, Nm, OSz, CSz) Then
  Begin
    PakBad;
    Exit;
  End;
  If Kind = Ord('E') Then
  Begin
    PakClose;
    CopyStep := CS_DIRS;
    Exit;
  End;
  Out := Dst(PakDir + '\' + Nm);
  CurName := 'C:\' + PakFile + ' -> ' + Out;
  If Kind = Ord('D') Then
  Begin
    Dummy := DosCreateDir(Z(Out), 0);
    Exit;
  End;
  { donnees de l'entree, depliees si elles sont compressees }
  If Not PakGrow(PakCBuf, PakCCap, CSz) Then
  Begin
    Fail(L('M'#130'moire insuffisante pour ', 'Not enough memory for ', 'Zu wenig Speicher f'#129'r ',
           'Memoria insuficiente para ', 'Memoria insufficiente per ', 'Kujtes'#137' e pamjaftueshme p'#137'r ') + PakFile + '.');
    Exit;
  End;
  If Not PakRead(PakCBuf, CSz) Then
  Begin
    PakBad;
    Exit;
  End;
  Data := PakCBuf;
  If Kind = Ord('Z') Then
  Begin
    If Not PakGrow(PakOBuf, PakOCap, OSz) Then
    Begin
      Fail(L('M'#130'moire insuffisante pour ', 'Not enough memory for ', 'Zu wenig Speicher f'#129'r ',
             'Memoria insuficiente para ', 'Memoria insufficiente per ', 'Kujtes'#137' e pamjaftueshme p'#137'r ') + PakFile + '.');
      Exit;
    End;
    PkSrc := Pointer(PakCBuf);
    PkDst := Pointer(PakOBuf);
    N := -1;
    { en-tete zlib : methode 8 (deflate), multiple de 31 }
    B0 := PkSrc^[0];
    B1 := PkSrc^[1];
    If ((B0 And 15) = 8) And (((B0 Shl 8) + B1) Mod 31 = 0) Then N := PkInflate(2, CSz - 6, OSz);
    Ad := (LongInt(PkSrc^[CSz - 4]) Shl 24) Or (LongInt(PkSrc^[CSz - 3]) Shl 16) Or
          (LongInt(PkSrc^[CSz - 2]) Shl 8) Or LongInt(PkSrc^[CSz - 1]);
    If (N <> OSz) Or (PkAdler(OSz) <> Ad) Then
    Begin
      Fail(Nm + L(' : donn'#130'es endommag'#130'es dans ', ': damaged data in ', ': besch'#132'digte Daten in ',
                  ': datos da'#164'ados en ', ': dati danneggiati in ', ': t'#137' dh'#137'na t'#137' d'#137'mtuara n'#137' ') +
           PakFile + ' (deflate, Adler-32).');
      Exit;
    End;
    Data := PakOBuf;
  End;
  H := OpenWrite(Out);
  If H = 0 Then
  Begin
    Fail(L('Impossible de copier ', 'Cannot copy ', 'Kopieren unm'#148'glich: ', 'No se puede copiar ',
           'Impossibile copiare ', 'Nuk kopjohet ') + PakDir + '\' + Nm + '.');
    Exit;
  End;
  { ecriture par morceaux de 32 Ko, comme les autres fichiers }
  K := 0;
  While K < OSz Do
  Begin
    N := OSz - K;
    If N > ChunkSize Then N := ChunkSize;
    W := 0;
    If (DosWrite(H, Data + K, N, LongInt(@W)) <> 0) Or (W <> N) Then
    Begin
      Dummy := DosClose(H);
      Fail(L('Le disque est plein ou illisible : ', 'The disk is full or cannot be written: ',
             'Platte voll oder nicht beschreibbar: ', 'Disco lleno o ilegible: ', 'Disco pieno o non scrivibile: ',
             'Disku '#137'sht'#137' plot ose nuk shkruhet: ') + PakDir + '\' + Nm);
      Exit;
    End;
    K := K + N;
  End;
  Dummy := DosClose(H);
  DoneBytes := DoneBytes + OSz;
  Inc(CopiedFiles);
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
        If CurF >= NFiles Then
        Begin
          { puis les cartes de Cartographium (CARTOGRA.PAK) s'il y en a }
          If PakState = 1 Then CopyStep := CS_PAK Else CopyStep := CS_DIRS;
        End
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
      CS_PAK :
        Begin
          { un fichier de CARTOGRA.PAK par etape (la barre avance) }
          PakStep;
          Budget := 0;
        End;
      CS_DIRS :
        Begin
          Dummy := DosCreateDir(Z(Dst('DESKTOP')), 0);
          Dummy := DosCreateDir(Z(Dst('AIDE')), 0);
          WriteHosts;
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
    PakClose;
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
  PakState := 0; PakTotal := 0; PakFiles := 0; PakH := 0; PakCBuf := 0; PakCCap := 0; PakOBuf := 0; PakOCap := 0;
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
