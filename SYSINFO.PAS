{ @author: Sylvain Maltais (support@gladir.com)
  @created: 2026
  @website(https://www.gladir.com/os2-0)
  @abstract(Target: OS2PC -COS2)
  @description: SYSINFO - Informations systeme d'OS2-Zero (systeme,
                processeur, memoire, disques, affichage, peripheriques,
                pilotes et reseau) dans une fenetre de Presentation
                Manager.
}

Program SYSINFO;

{$R-,S-,I-}

{ Compilation : OS2PC SYSINFO.PAS   (produit SYSINFO.EXE)

  L'objet "Informations systeme" du dossier Systeme OS2-Zero. La fenetre
  a l'apparence d'OS/2 Warp 3 : a gauche la liste des categories (avec
  leur icone), a droite le panneau de details (propriete et valeur,
  titres de section, barres d'occupation), une barre d'etat en bas.
  Huit categories :

    Systeme        nom, version (DosQuerySysInfo QSV_VERSION_*), noyau
                   (taille et date du fichier OS2KRNL), unite et support
                   d'amorcage, bureau (RUNWORKPLACE), interpreteur
                   (COMSPEC), langue (LANGUAGE), pays et formats
                   (DosQueryCtryInfo), pages de codes (DosQueryCp), date
                   et heure, duree depuis le demarrage, processus, fils,
                   sessions, handles et modules (KrnTaskCtl 34, KrnSesCtl
                   7, KrnTaskCtl 102) ;
    Processeur     instruction CPUID : fabricant, nom de marque, famille,
                   modele, revision, jeux d'instructions (MMX, SSE...),
                   fonctions (FPU, TSC...), virtualisation (VMX, SVM,
                   hyperviseur annonce), antememoire (feuilles 80000005h
                   et 80000006h) ; frequence estimee par le compteur RDTSC
                   sur 200 ms de l'horloge du systeme ; processeurs
                   utilises (QSV_NUMPROCESSORS), detectes par le noyau
                   (ACPI MADT ou table MP, KrnTaskCtl 240) et mode
                   multiprocesseur (demande 398) ;
    Memoire        memoire physique, zone des processus, tas du noyau,
                   disponible (KrnTaskCtl 34), repartition des blocs de la
                   memoire physique (KrnTaskCtl 103 : programmes, DLL,
                   DosAllocMem, piles, noyau, machine DOS), MEMMAN=
                   (KrnTaskCtl 101), barres d'occupation ;
    Disques        chaque unite logique (DosQueryCurrentDisk) : type,
                   systeme de fichiers (DosQueryFSAttach), etiquette et
                   numero de serie, capacite et espace libre
                   (DosQueryFSInfo), barre d'occupation ; la disquette
                   d'apres le CMOS (KrnDiskCtl 20, sans lire le support) ;
                   les disques physiques (KrnDiskCtl 0 et 1) et les
                   lecteurs ATAPI (KrnDiskCtl 23) ;
    Affichage      resolution (WinQuerySysValue), couleurs (DevQueryCaps),
                   carte VESA (KrnVideo 5 : constructeur, version VBE,
                   memoire), adaptateur PCI, pilotes charges, modes VESA
                   (KrnVideo 1 et 2) regroupes par resolution ;
    Peripheriques  bus PCI (configuration par les ports CF8h/CFCh, comme
                   le Gestionnaire de peripheriques), ports serie et
                   parallele (zone de donnees du BIOS), carte son
                   (MDMAUDIOINFO de MDM.DLL, chargee a la demande) ;
    Pilotes        lignes IFS=, BASEDEV=, DEVICE=, PROTSHELL=, LIBPATH= et
                   SET ...DRIVER= de CONFIG.SYS, modules (DLL) charges par
                   le noyau avec leur adresse et leur taille ;
    Reseau         etat de l'interface lan0 (TCPIPINFO de TCPIP32.DLL,
                   chargee a la premiere visite) : carte, adresse MAC,
                   adresse IP, masque, passerelle, DNS, DHCP, trames.

  Seules les valeurs obtenues du systeme sont affichees ; "(inconnu)"
  sinon. Menu Fichier -> Enregistrer le rapport... : tout le contenu des
  huit categories dans un fichier texte (C:\SYSINFO.TXT par defaut, ou
  D:\SYSINFO.TXT quand C: est le CD-ROM). Affichage -> Actualiser (F5)
  relit tout (et remesure la frequence du processeur).
  Clavier : fleches haut et bas (categorie), Pg. prec. et Pg. suiv.,
  Debut et Fin (defilement des details), F5, F1.
  Parametres : SYSINFO [/TEST] [/CAT:n] ; /TEST ecrit le rapport sur le
  port serie COM1 au demarrage (essais) ; /CAT:n ouvre la categorie n
  (0 Systeme ... 7 Reseau). }

Const
  WM_CREATE = $0001; WM_SIZE = $0007; WM_COMMAND = $0020; WM_PAINT = $0023;
  WM_CLOSE = $0029; WM_QUIT = $002A;
  WM_BUTTON1DOWN = $0071; WM_BUTTON1DBLCLK = $0073; WM_CHAR = $007A;
  FCF_TITLEBAR = 1; FCF_SYSMENU = 2; FCF_MINBUTTON = $10; FCF_DLGBORDER = $200; FCF_TASKLIST = $800;
  HWND_DESKTOP = 1; HWND_TOP = 3;
  SWP_SIZE = 1; SWP_MOVE = 2; SWP_ZORDER = 4; SWP_SHOW = 8; SWP_ACTIVATE = $80;
  MIS_TEXT = 1; MIS_SEPARATOR = 4; MIS_SUBMENU = $10;
  MIA_CHECKED = $2000; MM_SETITEMATTR = $0192;
  MB_OK = 0; MB_INFORMATION = $30; MB_WARNING = $20; MB_ERROR = $40; MB_MOVEABLE = $4000;
  KC_VIRTUALKEY = 2; KC_KEYUP = $40;
  VK_ESC = $0F; VK_NEWLINE = $08; VK_PAGEUP = $11; VK_PAGEDOWN = $12; VK_END = $13; VK_HOME = $14;
  VK_UP = $16; VK_DOWN = $18; VK_ENTER = $1E; VK_F1 = $20; VK_F5 = $24;
  WS_VISIBLE = $80000000; WS_TABSTOP = $00020000;
  WC_BUTTON = $FFFF0003; WC_ENTRYFIELD = $FFFF0006;
  BS_PUSHBUTTON = 0; BS_DEFAULT = $0400; ES_AUTOSCROLL = 4; ES_MARGIN = 8; EM_SETTEXTLIMIT = $0143;
  CLR_WHITE = -2; CLR_BLACK = -1; CLR_BLUE = 1; CLR_RED = 2; CLR_PINK = 3; CLR_GREEN = 4; CLR_CYAN = 5;
  CLR_YELLOW = 6; CLR_DARKGRAY = 8; CLR_DARKBLUE = 9; CLR_DARKRED = 10; CLR_DARKPINK = 11; CLR_DARKGREEN = 12;
  CLR_DARKCYAN = 13; CLR_BROWN = 14; CLR_PALEGRAY = 15;
  { commandes }
  CM_SAVE = 101; CM_QUIT = 102; CM_REFRESH = 111; CM_CAT = 120; CM_HELP = 201; CM_ABOUT = 202;
  ID_OK = 1; ID_CANCEL = 2; ID_EF = 10;
  { categories }
  NCAT = 8;
  C_SYS = 0; C_CPU = 1; C_MEM = 2; C_DISK = 3; C_VIDEO = 4; C_DEV = 5; C_DRV = 6; C_NET = 7;
  { sortes de lignes du panneau de details }
  K_HEAD = 0; K_ROW = 1; K_BAR = 2; K_BLANK = 3; K_TEXT = 4; K_LEG = 5; K_SBAR = 6;
  MAXL = 600;
  ROWH = 16; LISTW = 136; CATH = 24; STATH = 22; HDRH = 26; SBW = 14; LABW = 19;
  MAXSEG = 8;

Type
  PLong = ^LongInt;

Var
  Hab, Hmq, Frame, Client, Dummy, CW, CH, Hps, MenuHw : LongInt;
  Cat, Top, NL, WrapW, TestMode, Building : LongInt;
  NameZ, NameZ2, TxtBuf, FailBuf : Array[0..511] Of Byte;
  MenuT : Array[0..2047] Of Byte;
  MenuLen : LongInt;
  Qmsg : Array[0..7] Of LongInt;
  { lignes du panneau de details }
  LKind, LColor, LPct : Array[0..MAXL - 1] Of LongInt;
  LLab : Array[0..MAXL - 1] Of String[40];
  LVal : Array[0..MAXL - 1] Of String[200];
  { barre empilee (une seule par categorie) : segments en pour mille }
  SegN : LongInt;
  SegPm, SegClr : Array[0..MAXSEG - 1] Of LongInt;
  { processeur (CPUID) }
  RA, RB, RC, RD : LongInt;
  CpuHas, CpuMaxStd, CpuMaxExt, CpuSig, Std1B, Std1C, Std1D, ExtC, ExtD, CpuMhz : LongInt;
  CpuVendor, CpuBrand, CpuHyp : String;
  TLo, THi : LongInt;
  { etat du systeme (KrnTaskCtl 34) }
  SysI : Array[0..15] Of LongInt;
  Qsv : Array[0..31] Of LongInt;
  SmpI : Array[0..15] Of LongInt;      { KrnTaskCtl 240 (demande 398) }
  { reseau (TCPIP32.DLL) et son (MDM.DLL), lus a la demande }
  NetDone, NetFn, NetRc : LongInt;
  NetInfo : Array[0..15] Of LongInt;
  NetTxt : Array[0..255] Of Byte;
  SndDone : LongInt;
  SndTxt : String;
  { rapport }
  RepBuf : Array[0..131071] Of Byte;
  RepLen : LongInt;
  CfgBuf : Array[0..16383] Of Byte;
  CfgLen : LongInt;
  ModBuf : Array[0..255] Of Byte;
  { fenetre Enregistrer le rapport }
  InFr, InCl, InEf : LongInt;
  DefPath : String;

Function WinInitialize(Fl : LongInt) : LongInt; External 'PMWIN';
Function WinCreateMsgQueue(Hab, N : LongInt) : LongInt; External 'PMWIN';
Function WinGetMsg(Hab, P, HF, First, Last : LongInt) : LongInt; External 'PMWIN';
Function WinDispatchMsg(Hab, P : LongInt) : LongInt; External 'PMWIN';
Function WinRegisterClass(Hab, PName, Proc, Style, Cb : LongInt) : LongInt; External 'PMWIN';
Function WinCreateStdWindow(HPar, Style, PFl, PCls, PTitle, CStyle, Hmod, Id, PClient : LongInt) : LongInt; External 'PMWIN';
Function WinCreateWindow(HPar, PCls, PName, Style, X, Y, Cx, Cy, HOwn, HBehind, Id, PCtl, PPres : LongInt) : LongInt; External 'PMWIN';
Function WinDestroyWindow(H : LongInt) : LongInt; External 'PMWIN';
Function WinDefWindowProc(H, Msg, Mp1, Mp2 : LongInt) : LongInt; External 'PMWIN';
Function WinBeginPaint(H, Hps, P : LongInt) : LongInt; External 'PMWIN';
Function WinEndPaint(Hps : LongInt) : LongInt; External 'PMWIN';
Function WinFillRect(Hps, P, C : LongInt) : LongInt; External 'PMWIN';
Function WinDrawText(Hps, Cch, P, PR, Fg, Bg, Fl : LongInt) : LongInt; External 'PMWIN';
Function WinInvalidateRect(H, P, Inc : LongInt) : LongInt; External 'PMWIN';
Function WinQueryWindowRect(H, P : LongInt) : LongInt; External 'PMWIN';
Function WinSetWindowPos(H, HB, X, Y, Cx, Cy, Fl : LongInt) : LongInt; External 'PMWIN';
Function WinMessageBox(HPar, HOwn, PText, PCap, Id, Fl : LongInt) : LongInt; External 'PMWIN';
Function WinPostMsg(H, Msg, Mp1, Mp2 : LongInt) : LongInt; External 'PMWIN';
Function WinSendMsg(H, Msg, Mp1, Mp2 : LongInt) : LongInt; External 'PMWIN';
Function WinCreateMenu(HPar, P : LongInt) : LongInt; External 'PMWIN';
Function WinQuerySysValue(HD, Ix : LongInt) : LongInt; External 'PMWIN';
Function WinQueryWindowText(H, Cch, P : LongInt) : LongInt; External 'PMWIN';
Function WinSetWindowText(H, P : LongInt) : LongInt; External 'PMWIN';
Function WinSetActiveWindow(HD, H : LongInt) : LongInt; External 'PMWIN';
Function WinSetFocus(HD, H : LongInt) : LongInt; External 'PMWIN';
Function WinOpenWindowDC(H : LongInt) : LongInt; External 'PMWIN';
Function GpiSetColor(Hps, C : LongInt) : LongInt; External 'PMGPI';
Function GpiMove(Hps, P : LongInt) : LongInt; External 'PMGPI';
Function GpiLine(Hps, P : LongInt) : LongInt; External 'PMGPI';
Function DevQueryCaps(H, St, N, P : LongInt) : LongInt; External 'PMGPI';
Function DosQuerySysInfo(I0, I1, PBuf, Cb : LongInt) : LongInt; External 'DOSCALLS';
Function DosQueryPathInfo(P, Lev, Buf, Cb : LongInt) : LongInt; External 'DOSCALLS';
Function DosScanEnv(PName, PPValue : LongInt) : LongInt; External 'DOSCALLS';
Function DosGetDateTime(P : LongInt) : LongInt; External 'DOSCALLS';
Function DosQueryCtryInfo(Cb, Pcc, Pci, PcbActual : LongInt) : LongInt; External 'DOSCALLS';
Function DosQueryCp(Cb, PCp, PcbActual : LongInt) : LongInt; External 'DOSCALLS';
Function DosQueryCurrentDisk(PDisk, PLogical : LongInt) : LongInt; External 'DOSCALLS';
Function DosQueryFSInfo(Disk, Level, PBuf, Cb : LongInt) : LongInt; External 'DOSCALLS';
Function DosQueryFSAttach(PDev, Ordinal, Level, PBuf, PCb : LongInt) : LongInt; External 'DOSCALLS';
Function DosOpen(PName, PHf, PAct, Cb, Attr, Fl, Mode, PEa : LongInt) : LongInt; External 'DOSCALLS';
Function DosRead(H, B, Cb, PA : LongInt) : LongInt; External 'DOSCALLS';
Function DosWrite(H, B, Cb, PA : LongInt) : LongInt; External 'DOSCALLS';
Function DosClose(H : LongInt) : LongInt; External 'DOSCALLS';
Function DosLoadModule(PObj, Cb, PName, PH : LongInt) : LongInt; External 'DOSCALLS';
Function DosQueryProcAddr(H, Ord, PName, PPfn : LongInt) : LongInt; External 'DOSCALLS';
Function KTask(Op, P1, P2, P3 : LongInt) : LongInt; External 'DOSCALLS' Name 'KrnTaskCtl';
Function KSes(Op, P1, P2 : LongInt) : LongInt; External 'DOSCALLS' Name 'KrnSesCtl';
Function KDisk(Op, P1, P2 : LongInt) : LongInt; External 'DOSCALLS' Name 'KrnDiskCtl';
Function KVid(Op, P1, P2 : LongInt) : LongInt; External 'DOSCALLS' Name 'KrnVideo';

{ ==================================================================== }
{ Utilitaires                                                           }
{ ==================================================================== }

Function RdB(A : LongInt) : LongInt;
Type PB_ = ^Byte;
Var Q : PB_;
Begin
  Q := Pointer(A);
  RdB := Q^;
End;

Procedure WrB(A, V : LongInt);
Type PB_ = ^Byte;
Var Q : PB_;
Begin
  Q := Pointer(A);
  Q^ := V And 255;
End;

Function RdW(A : LongInt) : LongInt;
Begin
  RdW := RdB(A) Or (RdB(A + 1) Shl 8);
End;

Function RdL(A : LongInt) : LongInt;
Var Q : PLong;
Begin
  Q := Pointer(A);
  RdL := Q^;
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
  S := '';
  K := 0;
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

Function IStr(V : LongInt) : String;
Var S : String;
Begin
  Str(V, S);
  IStr := S;
End;

Function Pad2(V : LongInt) : String;
Begin
  If (V >= 0) And (V < 10) Then Pad2 := '0' + IStr(V) Else Pad2 := IStr(V);
End;

{ nombre avec separateur des milliers (espace, comme en francais) }
Function NStr(V : LongInt) : String;
Var S, R : String; K, N : LongInt;
Begin
  Str(V, S);
  R := '';
  N := 0;
  For K := Length(S) DownTo 1 Do
  Begin
    If (N > 0) And (N Mod 3 = 0) And (S[K] <> '-') Then R := ' ' + R;
    R := S[K] + R;
    Inc(N);
  End;
  NStr := R;
End;

Function HexN(V, N : LongInt) : String;
Var S : String; K, D : LongInt;
Begin
  S := '';
  For K := N - 1 DownTo 0 Do
  Begin
    D := (V Shr (K * 4)) And 15;
    If D < 10 Then S := S + Chr(48 + D) Else S := S + Chr(55 + D);
  End;
  HexN := S;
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

Function UpStr(S : String) : String;
Var K : LongInt;
Begin
  For K := 1 To Length(S) Do
    If (S[K] >= 'a') And (S[K] <= 'z') Then S[K] := Chr(Ord(S[K]) - 32);
  UpStr := S;
End;

Function Trim(S : String) : String;
Begin
  While (Length(S) > 0) And ((S[1] = ' ') Or (S[1] = #9)) Do Delete(S, 1, 1);
  While (Length(S) > 0) And ((S[Length(S)] = ' ') Or (S[Length(S)] = #9)) Do Delete(S, Length(S), 1);
  Trim := S;
End;

Function FileExists(S : String) : Boolean;
Var B : Array[0..63] Of Byte;
Begin
  FileExists := DosQueryPathInfo(Z(S), 1, LongInt(@B), 64) = 0;
End;

Function GetEnvS(N : String) : String;
Var P : LongInt;
Begin
  P := 0;
  If DosScanEnv(Z(N), LongInt(@P)) = 0 Then GetEnvS := GetZ(P) Else GetEnvS := '';
End;

Function YesNo(B : Boolean) : String;
Begin
  If B Then YesNo := 'oui' Else YesNo := 'non';
End;

Function Bit(V, N : LongInt) : Boolean;
Begin
  Bit := ((V Shr N) And 1) <> 0;
End;

{ taille en Ko -> "12,5 Mo (12 800 Ko)" }
Function KbStr(Kb : LongInt) : String;
Var V : LongInt; S : String;
Begin
  If Kb < 0 Then
  Begin
    KbStr := '(inconnu)';
    Exit;
  End;
  If Kb >= 1048576 Then
  Begin
    V := (Kb Div 1024) * 10 Div 1024;
    S := IStr(V Div 10) + ',' + IStr(V Mod 10) + ' Go';
  End
  Else If Kb >= 1024 Then
  Begin
    V := (Kb * 10 + 512) Div 1024;
    S := IStr(V Div 10) + ',' + IStr(V Mod 10) + ' Mo';
  End
  Else
  Begin
    KbStr := NStr(Kb) + ' Ko';
    Exit;
  End;
  KbStr := S + ' (' + NStr(Kb) + ' Ko)';
End;

Function KbShort(Kb : LongInt) : String;
Var V : LongInt;
Begin
  If Kb >= 1048576 Then
  Begin
    V := (Kb Div 1024) * 10 Div 1024;
    KbShort := IStr(V Div 10) + ',' + IStr(V Mod 10) + ' Go';
  End
  Else If Kb >= 1024 Then
  Begin
    V := (Kb * 10 + 512) Div 1024;
    KbShort := IStr(V Div 10) + ',' + IStr(V Mod 10) + ' Mo';
  End
  Else KbShort := NStr(Kb) + ' Ko';
End;

{ pour mille de A sur B (sans debordement) }
Function PerMille(A, B : LongInt) : LongInt;
Var R : Double;
Begin
  If B <= 0 Then
  Begin
    PerMille := 0;
    Exit;
  End;
  R := (A * 1.0) * 1000.0 / (B * 1.0);
  If R < 0 Then R := 0;
  If R > 1000 Then R := 1000;
  PerMille := Trunc(R + 0.5);
End;

Function PmStr(Pm : LongInt) : String;
Begin
  PmStr := IStr(Pm Div 10) + ',' + IStr(Pm Mod 10) + ' %';
End;

Function IpStr(V : LongInt) : String;
Begin
  IpStr := IStr((V Shr 24) And 255) + '.' + IStr((V Shr 16) And 255) + '.' + IStr((V Shr 8) And 255) + '.' +
           IStr(V And 255);
End;

{ duree en millisecondes -> "2 j 3 h 04 min 05 s" }
Function DurStr(Ms : LongInt) : String;
Var S, J, H, M : LongInt; R : String;
Begin
  S := Ms Div 1000;
  If S < 0 Then S := 0;
  J := S Div 86400; S := S Mod 86400;
  H := S Div 3600; S := S Mod 3600;
  M := S Div 60; S := S Mod 60;
  R := '';
  If J > 0 Then R := IStr(J) + ' j ';
  If (J > 0) Or (H > 0) Then R := R + IStr(H) + ' h ';
  R := R + Pad2(M) + ' min ' + Pad2(S) + ' s';
  DurStr := R;
End;

Function MonthName(M : LongInt) : String;
Begin
  Case M Of
    1 : MonthName := 'janvier'; 2 : MonthName := 'f'#130'vrier'; 3 : MonthName := 'mars';
    4 : MonthName := 'avril'; 5 : MonthName := 'mai'; 6 : MonthName := 'juin';
    7 : MonthName := 'juillet'; 8 : MonthName := 'ao'#150't'; 9 : MonthName := 'septembre';
    10 : MonthName := 'octobre'; 11 : MonthName := 'novembre'; 12 : MonthName := 'd'#130'cembre';
  Else
    MonthName := '?';
  End;
End;

Function DayName(D : LongInt) : String;
Begin
  Case D Of
    0 : DayName := 'dimanche'; 1 : DayName := 'lundi'; 2 : DayName := 'mardi'; 3 : DayName := 'mercredi';
    4 : DayName := 'jeudi'; 5 : DayName := 'vendredi'; 6 : DayName := 'samedi';
  Else
    DayName := '';
  End;
End;

{ date et heure d'un fichier (FDATE, FTIME) }
Function FDateStr(D, T : LongInt) : String;
Begin
  FDateStr := Pad2(D And 31) + '/' + Pad2((D Shr 5) And 15) + '/' + IStr(1980 + ((D Shr 9) And 127)) + ' ' +
              Pad2((T Shr 11) And 31) + ':' + Pad2((T Shr 5) And 63);
End;

Function CallPtr1(F, A1 : LongInt) : LongInt;
Var R : LongInt;
Begin
  R := 0;
  asm
    push ebx
    push esi
    push edi
    mov eax,A1
    push eax
    mov eax,F
    call eax
    add esp,4
    mov R,eax
    pop edi
    pop esi
    pop ebx
  end;
  CallPtr1 := R;
End;

{ ==================================================================== }
{ Materiel : ports, PCI, CPUID, RDTSC                                   }
{ ==================================================================== }

Procedure OutL(P, V : LongInt);
Begin
  asm
    mov edx,P
    mov eax,V
    out dx,eax
  end;
End;

Function InL(P : LongInt) : LongInt;
Var R : LongInt;
Begin
  R := 0;
  asm
    mov edx,P
    in eax,dx
    mov R,eax
  end;
  InL := R;
End;

Function PciRead(A, R : LongInt) : LongInt;
Begin
  OutL($CF8, A Or (R And $FC));
  PciRead := InL($CFC);
End;

{ le bit ID d'EFLAGS peut-il changer ? (CPUID existe : 486 recent et
  suivants) ; instructions ecrites en octets }
Function HasCpuid : Boolean;
Var R : LongInt;
Begin
  R := 0;
  asm
    db 9Ch
    db 58h
    db 89h,0C1h
    db 35h,00h,00h,20h,00h
    db 50h
    db 9Dh
    db 9Ch
    db 58h
    db 51h
    db 9Dh
    db 31h,0C8h
    mov R,eax
  end;
  HasCpuid := R <> 0;
End;

Procedure Cpuid(L, Sub : LongInt);
Var A, B, C, D : LongInt;
Begin
  A := 0; B := 0; C := 0; D := 0;
  asm
    push ebx
    push esi
    push edi
    mov eax,L
    mov ecx,Sub
    db 0Fh,0A2h
    mov A,eax
    mov B,ebx
    mov C,ecx
    mov D,edx
    pop edi
    pop esi
    pop ebx
  end;
  RA := A; RB := B; RC := C; RD := D;
End;

Procedure Rdtsc;
Var A, D : LongInt;
Begin
  A := 0; D := 0;
  asm
    db 0Fh,31h
    mov A,eax
    mov D,edx
  end;
  TLo := A; THi := D;
End;

Function RegStr(R : LongInt) : String;
Var S : String; I, C : LongInt;
Begin
  S := '';
  For I := 0 To 3 Do
  Begin
    C := (R Shr (I * 8)) And $FF;
    If C <> 0 Then S := S + Chr(C);
  End;
  RegStr := S;
End;

Function MsCount : LongInt;
Var V : LongInt;
Begin
  V := 0;
  Dummy := DosQuerySysInfo(14, 14, LongInt(@V), 4);
  MsCount := V;
End;

Function UDbl(V : LongInt) : Double;
Var R : Double;
Begin
  R := V;
  If V < 0 Then R := R + 4294967296.0;
  UDbl := R;
End;

{ lecture du processeur (CPUID) }
Procedure ReadCpu;
Var I : LongInt; S : String;
Begin
  CpuHas := 0; CpuMaxStd := 0; CpuMaxExt := 0; CpuSig := 0; Std1B := 0; Std1C := 0; Std1D := 0;
  ExtC := 0; ExtD := 0; CpuVendor := ''; CpuBrand := ''; CpuHyp := '';
  If Not HasCpuid Then Exit;
  CpuHas := 1;
  Cpuid(0, 0);
  CpuMaxStd := RA;
  CpuVendor := RegStr(RB) + RegStr(RD) + RegStr(RC);
  If CpuMaxStd >= 1 Then
  Begin
    Cpuid(1, 0);
    CpuSig := RA; Std1B := RB; Std1C := RC; Std1D := RD;
  End;
  Cpuid(LongInt($80000000), 0);
  CpuMaxExt := RA;
  If (CpuMaxExt < LongInt($80000000)) Or (CpuMaxExt > LongInt($800000FF)) Then CpuMaxExt := 0;
  If CpuMaxExt >= LongInt($80000001) Then
  Begin
    Cpuid(LongInt($80000001), 0);
    ExtC := RC; ExtD := RD;
  End;
  If CpuMaxExt >= LongInt($80000004) Then
  Begin
    S := '';
    For I := 2 To 4 Do
    Begin
      Cpuid(LongInt($80000000) + I, 0);
      S := S + RegStr(RA) + RegStr(RB) + RegStr(RC) + RegStr(RD);
    End;
    CpuBrand := Trim(S);
  End;
  { hyperviseur annonce (CPUID 1, ECX bit 31) : signature de la feuille
    40000000h }
  If Bit(Std1C, 31) Then
  Begin
    Cpuid($40000000, 0);
    CpuHyp := RegStr(RB) + RegStr(RC) + RegStr(RD);
  End;
End;

{ frequence : compteur RDTSC sur 200 ms de l'horloge du systeme (boucle
  active : la mesure n'est faite qu'au demarrage et par Actualiser) }
Procedure MeasureCpu;
Var T0, T1, T2, L0, H0, N : LongInt; D : Double;
Begin
  CpuMhz := 0;
  If (CpuHas = 0) Or Not Bit(Std1D, 4) Then Exit;
  T0 := MsCount;
  N := 0;
  Repeat
    T1 := MsCount;
    Inc(N);
  Until (T1 <> T0) Or (N > 50000000);
  Rdtsc;
  L0 := TLo; H0 := THi;
  N := 0;
  Repeat
    T2 := MsCount;
    Inc(N);
  Until (T2 - T1 >= 200) Or (N > 200000000);
  Rdtsc;
  If T2 - T1 <= 0 Then Exit;
  D := (THi - H0) * 4294967296.0 + UDbl(TLo) - UDbl(L0);
  If (D > 0) And (D < 1.0E15) Then CpuMhz := Trunc(D / ((T2 - T1) * 1000.0) + 0.5);
End;

{ ==================================================================== }
{ Lignes du panneau de details                                          }
{ ==================================================================== }

Procedure PutLine(K : LongInt; L, V : String; Pct, Clr : LongInt);
Begin
  If NL >= MAXL Then Exit;
  LKind[NL] := K; LLab[NL] := Copy(L, 1, 40); LVal[NL] := Copy(V, 1, 200); LPct[NL] := Pct; LColor[NL] := Clr;
  Inc(NL);
End;

Procedure AddHead(S : String);
Begin
  If (NL > 0) And (LKind[NL - 1] <> K_BLANK) Then PutLine(K_BLANK, '', '', 0, 0);
  PutLine(K_HEAD, S, '', 0, 0);
End;

{ propriete et valeur ; une longue valeur continue sur les lignes
  suivantes (coupure a une espace) }
Procedure AddRowK(Kd : LongInt; L, V : String; Clr : LongInt);
Var W, K : LongInt;
Begin
  W := MaxI(10, WrapW);
  If V = '' Then V := '(inconnu)';
  While Length(V) > W Do
  Begin
    K := W + 1;
    While (K > 1) And (V[K] <> ' ') Do Dec(K);
    If K <= W Div 3 Then
    Begin
      PutLine(Kd, L, Copy(V, 1, W), 0, Clr);
      Delete(V, 1, W);
    End
    Else
    Begin
      PutLine(Kd, L, Copy(V, 1, K - 1), 0, Clr);
      Delete(V, 1, K);
    End;
    L := ''; Kd := K_ROW;
  End;
  PutLine(Kd, L, V, 0, Clr);
End;

Procedure AddRow(L, V : String);
Begin
  AddRowK(K_ROW, L, V, 0);
End;

Procedure AddLeg(L, V : String; Clr : LongInt);
Begin
  AddRowK(K_LEG, L, V, Clr);
End;

Procedure AddText(S : String);
Var W, K : LongInt;
Begin
  W := MaxI(20, WrapW + LABW + 1);
  While Length(S) > W Do
  Begin
    K := W + 1;
    While (K > 1) And (S[K] <> ' ') Do Dec(K);
    If K <= W Div 3 Then K := W + 1;
    PutLine(K_TEXT, '', Copy(S, 1, K - 1), 0, 0);
    Delete(S, 1, K);
  End;
  PutLine(K_TEXT, '', S, 0, 0);
End;

{ barre d'occupation : Pm en pour mille, texte a droite }
Procedure AddBar(L : String; Pm : LongInt; T : String);
Var C : LongInt;
Begin
  If Pm >= 900 Then C := CLR_DARKRED Else C := CLR_DARKBLUE;
  PutLine(K_BAR, L, T, Pm, C);
End;

Procedure AddBlank;
Begin
  PutLine(K_BLANK, '', '', 0, 0);
End;

{ ==================================================================== }
{ Categories                                                            }
{ ==================================================================== }

Function CatName(C : LongInt) : String;
Begin
  Case C Of
    C_SYS : CatName := 'Syst'#138'me';
    C_CPU : CatName := 'Processeur';
    C_MEM : CatName := 'M'#130'moire';
    C_DISK : CatName := 'Disques';
    C_VIDEO : CatName := 'Affichage';
    C_DEV : CatName := 'P'#130'riph'#130'riques';
    C_DRV : CatName := 'Pilotes';
  Else
    CatName := 'R'#130'seau';
  End;
End;

Function CatDesc(C : LongInt) : String;
Begin
  Case C Of
    C_SYS : CatDesc := 'Version, r'#130'gion et activit'#130;
    C_CPU : CatDesc := 'Identification et fonctions (CPUID)';
    C_MEM : CatDesc := 'M'#130'moire physique et r'#130'partition';
    C_DISK : CatDesc := 'Unit'#130's logiques et disques physiques';
    C_VIDEO : CatDesc := 'R'#130'solution, couleurs et carte vid'#130'o';
    C_DEV : CatDesc := 'Bus PCI, ports et carte son';
    C_DRV : CatDesc := 'CONFIG.SYS et modules charg'#130's';
  Else
    CatDesc := 'Carte r'#130'seau et TCP/IP';
  End;
End;

{ --- Systeme --- }

Function LangName(S : String) : String;
Var U : String;
Begin
  U := UpStr(S);
  If U = 'FR' Then LangName := 'Fran'#135'ais'
  Else If (U = 'EN') Or (U = 'US') Then LangName := 'Anglais'
  Else If U = 'DE' Then LangName := 'Allemand'
  Else If U = 'ES' Then LangName := 'Espagnol'
  Else If U = 'IT' Then LangName := 'Italien'
  Else If U = 'PT' Then LangName := 'Portugais'
  Else If U = 'NL' Then LangName := 'N'#130'erlandais'
  Else If (U = 'JP') Or (U = 'JA') Then LangName := 'Japonais'
  Else If (U = 'CN') Or (U = 'ZH') Then LangName := 'Chinois'
  Else If (U = 'KO') Or (U = 'KR') Then LangName := 'Cor'#130'en'
  Else If U = 'RU' Then LangName := 'Russe'
  Else If U = 'AR' Then LangName := 'Arabe'
  Else If U = 'RO' Then LangName := 'Roumain'
  Else LangName := '';
End;

Function CtryName(C : LongInt) : String;
Begin
  Case C Of
    1 : CtryName := #144'tats-Unis';
    2 : CtryName := 'Canada (fran'#135'ais)';
    3 : CtryName := 'Am'#130'rique latine';
    7 : CtryName := 'Russie';
    31 : CtryName := 'Pays-Bas';
    32 : CtryName := 'Belgique';
    33 : CtryName := 'France';
    34 : CtryName := 'Espagne';
    39 : CtryName := 'Italie';
    40 : CtryName := 'Roumanie';
    41 : CtryName := 'Suisse';
    44 : CtryName := 'Royaume-Uni';
    45 : CtryName := 'Danemark';
    46 : CtryName := 'Su'#138'de';
    47 : CtryName := 'Norv'#138'ge';
    49 : CtryName := 'Allemagne';
    55 : CtryName := 'Br'#130'sil';
    61 : CtryName := 'Australie';
    81 : CtryName := 'Japon';
    82 : CtryName := 'Cor'#130'e du Sud';
    86 : CtryName := 'Chine';
    351 : CtryName := 'Portugal';
    358 : CtryName := 'Finlande';
    785 : CtryName := 'Pays arabes';
  Else
    CtryName := '';
  End;
End;

Function SessionCount : LongInt;
Var K, N : LongInt; B : Array[0..31] Of LongInt;
Begin
  N := 0;
  For K := 0 To 31 Do
    If KSes(7, K, LongInt(@B)) = 1 Then Inc(N);
  SessionCount := N;
End;

Function ModuleCount : LongInt;
Var K, N, R : LongInt;
Begin
  N := 0;
  For K := 0 To 511 Do
  Begin
    R := KTask(102, K, LongInt(@ModBuf), 0);
    If R < 0 Then Break;
    If R = 1 Then Inc(N);
  End;
  ModuleCount := N;
End;

Procedure ReadState;
Var K : LongInt;
Begin
  For K := 0 To 15 Do SysI[K] := 0;
  Dummy := KTask(34, LongInt(@SysI), 0, 0);
  For K := 0 To 31 Do Qsv[K] := 0;
  Dummy := DosQuerySysInfo(1, 26, LongInt(@Qsv[1]), 26 * 4);
End;

Procedure BuildSys;
Var B : Array[0..63] Of Byte; Dt : Array[0..15] Of Byte; Ci : Array[0..15] Of LongInt;
    Cc : Array[0..1] Of LongInt; Cp : Array[0..7] Of LongInt;
    S, T, Krn : String; K, N, Boot, Lba : LongInt;
Begin
  AddHead('Syst'#138'me d''exploitation');
  AddRow('Nom', 'OS2-Zero (compatible OS/2 Warp 3)');
  AddRow('Version', IStr(Qsv[11]) + '.' + Pad2(Qsv[12]) + ' (r'#130'vision ' + IStr(Qsv[13]) + ')');
  Boot := Qsv[5];
  If (Boot >= 1) And (Boot <= 26) Then Krn := Chr(64 + Boot) + ':\OS2KRNL' Else Krn := 'C:\OS2KRNL';
  If DosQueryPathInfo(Z(Krn), 1, LongInt(@B), 64) = 0 Then
    AddRow('Noyau', Krn + ', ' + NStr(RdL(LongInt(@B) + 12)) + ' octets, ' +
           FDateStr(RdW(LongInt(@B) + 8), RdW(LongInt(@B) + 10)))
  Else AddRow('Noyau', Krn);
  If (Boot >= 1) And (Boot <= 26) Then S := Chr(64 + Boot) + ':' Else S := '(inconnue)';
  Lba := 0;
  If KDisk(10, 0, LongInt(@Lba)) <> 0 Then S := S + ', disque dur (partition au secteur ' + NStr(Lba) + ')'
  Else S := S + ', CD-ROM';
  AddRow('Unit'#130' d''amor'#135'age', S);
  S := GetEnvS('RUNWORKPLACE');
  If S = '' Then S := '(inconnu)';
  AddRow('Bureau', S);
  AddRow('Interpr'#130'teur', GetEnvS('COMSPEC'));
  AddRow('Chemins (PATH)', GetEnvS('PATH'));

  AddHead('R'#130'gion et langue');
  S := GetEnvS('LANGUAGE');
  If S = '' Then AddRow('Langue', '')
  Else If LangName(S) <> '' Then AddRow('Langue', LangName(S) + ' (' + S + ')')
  Else AddRow('Langue', S);
  Cc[0] := 0; Cc[1] := 0;
  For K := 0 To 15 Do Ci[K] := 0;
  N := 0;
  If DosQueryCtryInfo(44, LongInt(@Cc), LongInt(@Ci), LongInt(@N)) = 0 Then
  Begin
    S := IStr(Ci[0]);
    If CtryName(Ci[0]) <> '' Then S := CtryName(Ci[0]) + ' (code ' + S + ')';
    AddRow('Pays', S);
    Case Ci[2] Of
      0 : T := 'mm' + GetZ(LongInt(@Ci) + 21) + 'jj' + GetZ(LongInt(@Ci) + 21) + 'aa';
      1 : T := 'jj' + GetZ(LongInt(@Ci) + 21) + 'mm' + GetZ(LongInt(@Ci) + 21) + 'aa';
    Else
      T := 'aa' + GetZ(LongInt(@Ci) + 21) + 'mm' + GetZ(LongInt(@Ci) + 21) + 'jj';
    End;
    AddRow('Formats', 'date ' + T + ', heure hh' + GetZ(LongInt(@Ci) + 23) + 'mm, d'#130'cimale "' +
           GetZ(LongInt(@Ci) + 19) + '", milliers "' + GetZ(LongInt(@Ci) + 17) + '", monnaie ' + GetZ(LongInt(@Ci) + 12));
  End
  Else AddRow('Pays', '');
  For K := 0 To 7 Do Cp[K] := 0;
  N := 0;
  If DosQueryCp(32, LongInt(@Cp), LongInt(@N)) = 0 Then
  Begin
    S := IStr(Cp[0]);
    If N > 4 Then
    Begin
      S := S + ' (pr'#130'par'#130'es : ';
      For K := 1 To (N Div 4) - 1 Do
      Begin
        If K > 1 Then S := S + ', ';
        S := S + IStr(Cp[K]);
      End;
      S := S + ')';
    End;
    AddRow('Page de codes', S);
  End
  Else AddRow('Page de codes', '');

  AddHead('Date et dur'#130'e');
  FillChar(Dt, SizeOf(Dt), 0);
  If DosGetDateTime(LongInt(@Dt)) = 0 Then
    AddRow('Date et heure', DayName(Dt[10]) + ' ' + IStr(Dt[4]) + ' ' + MonthName(Dt[5]) + ' ' + IStr(RdW(LongInt(@Dt) + 6)) +
           ', ' + Pad2(Dt[0]) + ':' + Pad2(Dt[1]) + ':' + Pad2(Dt[2]))
  Else AddRow('Date et heure', '');
  AddRow('En fonction depuis', DurStr(Qsv[14]));

  AddHead('Activit'#130);
  AddRow('Processus', IStr(SysI[10]));
  AddRow('Fils d''ex'#130'cution', IStr(SysI[9]));
  AddRow('Sessions', IStr(SessionCount));
  AddRow('Handles', IStr(SysI[11]));
  AddRow('Modules (DLL)', IStr(ModuleCount));
  AddRow('Processeurs', IStr(Qsv[26]));
  AddRow('Minuterie', IStr(Qsv[22] Div 10) + ',' + IStr(Qsv[22] Mod 10) + ' ms');
End;

{ --- Processeur --- }

Function HypName(S : String) : String;
Begin
  If S = 'TCGTCGTCGTCG' Then HypName := 'QEMU (TCG, '#130'mulation)'
  Else If Copy(S, 1, 9) = 'KVMKVMKVM' Then HypName := 'KVM'
  Else If S = 'VBoxVBoxVBox' Then HypName := 'VirtualBox'
  Else If S = 'VMwareVMware' Then HypName := 'VMware'
  Else If S = 'Microsoft Hv' Then HypName := 'Microsoft Hyper-V'
  Else If S = 'XenVMMXenVMM' Then HypName := 'Xen'
  Else If Copy(S, 1, 8) = 'bhyve bh' Then HypName := 'bhyve'
  Else HypName := '';
End;

Procedure Feat(Var S : String; B : Boolean; N : String);
Begin
  If Not B Then Exit;
  If S <> '' Then S := S + ', ';
  S := S + N;
End;

Procedure BuildCpu;
Var Fam, Mdl, Stp, Typ, K : LongInt; S : String;
Begin
  AddHead('Identification');
  If CpuHas = 0 Then
  Begin
    AddRow('CPUID', 'absent (80386 ou premier 80486)');
    Exit;
  End;
  S := CpuVendor;
  If S = 'GenuineIntel' Then S := 'Intel (' + S + ')'
  Else If S = 'AuthenticAMD' Then S := 'AMD (' + S + ')'
  Else If S = 'CyrixInstead' Then S := 'Cyrix (' + S + ')'
  Else If S = 'CentaurHauls' Then S := 'VIA / Centaur (' + S + ')'
  Else If S = 'HygonGenuine' Then S := 'Hygon (' + S + ')';
  AddRow('Fabricant', S);
  If CpuBrand <> '' Then AddRow('Nom', CpuBrand) Else AddRow('Nom', '');
  Fam := (CpuSig Shr 8) And 15; Mdl := (CpuSig Shr 4) And 15; Stp := CpuSig And 15;
  Typ := (CpuSig Shr 12) And 3;
  If Fam = 15 Then Fam := Fam + ((CpuSig Shr 20) And 255);
  If Fam >= 6 Then Mdl := Mdl + ((CpuSig Shr 12) And $F0);
  AddRow('Famille', IStr(Fam));
  AddRow('Mod'#138'le', IStr(Mdl));
  AddRow('R'#130'vision (pas)', IStr(Stp));
  AddRow('Signature', HexN(CpuSig, 8) + 'h' + ', type ' + IStr(Typ));
  If CpuMhz > 0 Then AddRow('Fr'#130'quence estim'#130'e', NStr(CpuMhz) + ' MHz (mesure RDTSC)')
  Else AddRow('Fr'#130'quence estim'#130'e', '');
  AddRow('Feuilles CPUID', 'standard 0-' + HexN(CpuMaxStd, 2) + 'h, '#130'tendues ' + HexN(CpuMaxExt, 8) + 'h');
  AddRow('Processeurs', IStr(Qsv[26]) + ' utilis'#130'(s) par OS2-Zero');
  { demande 398 : processeurs detectes par le noyau (ACPI MADT ou table
    MP d'Intel) et mode multiprocesseur (KrnTaskCtl 240) }
  For K := 0 To 15 Do SmpI[K] := 0;
  Dummy := KTask(240, LongInt(@SmpI), 0, 0);
  If SmpI[3] = 1 Then S := 'ACPI (table MADT)' Else If SmpI[3] = 2 Then S := 'table MP d''Intel' Else S := 'aucune table';
  AddRow('D'#130'tect'#130's', IStr(SmpI[0]) + ' (' + S + ', ' + IStr(SmpI[6]) + ' IOAPIC)');
  If SmpI[1] <= 1 Then S := 'non (processeur 0 seul)'
  Else If SmpI[7] <> 0 Then S := 'SMP : les programmes vont aussi sur les autres processeurs'
  Else S := 'SMP=PARK : les autres processeurs attendent';
  AddRow('Multiprocesseur', S);

  AddHead('Jeux d''instructions');
  S := '';
  Feat(S, Bit(Std1D, 0), 'x87 (FPU)');
  Feat(S, Bit(Std1D, 23), 'MMX');
  Feat(S, Bit(ExtD, 22) And (CpuVendor = 'AuthenticAMD'), 'MMX+');
  Feat(S, Bit(ExtD, 31), '3DNow!');
  Feat(S, Bit(Std1D, 25), 'SSE');
  Feat(S, Bit(Std1D, 26), 'SSE2');
  Feat(S, Bit(Std1C, 0), 'SSE3');
  Feat(S, Bit(Std1C, 9), 'SSSE3');
  Feat(S, Bit(Std1C, 19), 'SSE4.1');
  Feat(S, Bit(Std1C, 20), 'SSE4.2');
  Feat(S, Bit(ExtC, 6), 'SSE4a');
  Feat(S, Bit(Std1C, 28), 'AVX');
  Feat(S, Bit(Std1C, 12), 'FMA3');
  Feat(S, Bit(Std1C, 25), 'AES');
  Feat(S, Bit(Std1C, 1), 'PCLMULQDQ');
  Feat(S, Bit(Std1C, 23), 'POPCNT');
  Feat(S, Bit(Std1C, 30), 'RDRAND');
  AddRow('Extensions', S);
  S := '';
  Feat(S, Bit(ExtD, 29), 'x86-64 (mode long)');
  Feat(S, Bit(ExtD, 20), 'NX');
  Feat(S, Bit(Std1D, 6), 'PAE');
  Feat(S, Bit(Std1D, 3), 'PSE');
  Feat(S, Bit(Std1D, 13), 'PGE');
  If S = '' Then S := 'aucune';
  AddRow('Adressage', S);

  AddHead('Fonctions');
  S := '';
  Feat(S, Bit(Std1D, 4), 'TSC');
  Feat(S, Bit(Std1D, 5), 'MSR');
  Feat(S, Bit(Std1D, 8), 'CMPXCHG8B');
  Feat(S, Bit(Std1C, 13), 'CMPXCHG16B');
  Feat(S, Bit(Std1D, 9), 'APIC');
  Feat(S, Bit(Std1C, 21), 'x2APIC');
  Feat(S, Bit(Std1D, 11), 'SYSENTER');
  Feat(S, Bit(ExtD, 11), 'SYSCALL');
  Feat(S, Bit(Std1D, 12), 'MTRR');
  Feat(S, Bit(Std1D, 15), 'CMOV');
  Feat(S, Bit(Std1D, 19), 'CLFLUSH');
  Feat(S, Bit(Std1D, 24), 'FXSR');
  Feat(S, Bit(Std1C, 26), 'XSAVE');
  Feat(S, Bit(Std1D, 28), 'HTT');
  Feat(S, Bit(Std1C, 3), 'MONITOR');
  AddRow('Pr'#130'sentes', S);
  If Bit(Std1D, 28) Then AddRow('Processeurs logiques', IStr((Std1B Shr 16) And 255) + ' par bo'#140'tier (CPUID 1)');

  AddHead('Virtualisation');
  If Bit(Std1C, 5) Then AddRow('Intel VT-x (VMX)', 'pr'#130'sent') Else AddRow('Intel VT-x (VMX)', 'absent');
  If Bit(ExtC, 2) Then AddRow('AMD-V (SVM)', 'pr'#130'sent') Else AddRow('AMD-V (SVM)', 'absent');
  If CpuHyp <> '' Then
  Begin
    S := HypName(CpuHyp);
    If S <> '' Then S := S + ' (signature "' + CpuHyp + '")' Else S := 'signature "' + CpuHyp + '"';
    AddRow('Hyperviseur', S);
  End
  Else AddRow('Hyperviseur', 'aucun annonc'#130' (CPUID 1, ECX bit 31)');

  AddHead('Ant'#130'm'#130'moire');
  S := '';
  If CpuMaxExt >= LongInt($80000005) Then
  Begin
    Cpuid(LongInt($80000005), 0);
    If ((RC Shr 24) And 255) <> 0 Then
      AddRow('Niveau 1', 'donn'#130'es ' + IStr((RC Shr 24) And 255) + ' Ko, instructions ' +
             IStr((RD Shr 24) And 255) + ' Ko');
  End;
  If CpuMaxExt >= LongInt($80000006) Then
  Begin
    Cpuid(LongInt($80000006), 0);
    If ((RC Shr 16) And $FFFF) <> 0 Then
      AddRow('Niveau 2', NStr((RC Shr 16) And $FFFF) + ' Ko, lignes de ' + IStr(RC And 255) + ' octets')
    Else AddRow('Niveau 2', 'non indiqu'#130' (CPUID 80000006h)');
    If ((RD Shr 18) And $3FFF) <> 0 Then AddRow('Niveau 3', NStr(((RD Shr 18) And $3FFF) * 512) + ' Ko');
  End
  Else AddRow('Niveau 2', 'non indiqu'#130' (CPUID 80000006h absente)');
  If Bit(Std1D, 19) Then AddRow('Ligne CLFLUSH', IStr(((Std1B Shr 8) And 255) * 8) + ' octets');
End;

{ --- Memoire --- }

Function MemManStr(F : LongInt) : String;
Var S : String;
Begin
  S := '';
  If Bit(F, 0) Then S := 'SWAP' Else S := 'NOSWAP';
  If Bit(F, 1) Then S := S + ', MOVE';
  If Bit(F, 2) Then S := S + ', COMMIT';
  If Bit(F, 3) Then S := S + ', PROTECT';
  If Bit(F, 8) Then S := S + ' (ligne de CONFIG.SYS)' Else S := S + ' (valeurs par d'#130'faut)';
  MemManStr := S;
End;

Function SegName(K : LongInt) : String;
Begin
  Case K Of
    0 : SegName := 'Syst'#138'me (autres)';
    1 : SegName := 'Programmes';
    2 : SegName := 'DosAllocMem';
    3 : SegName := 'Piles des fils';
    4 : SegName := 'Noyau (tables)';
    5 : SegName := 'Machine DOS';
    6 : SegName := 'DLL';
  Else
    SegName := 'Libre';
  End;
End;

Function SegColor(K : LongInt) : LongInt;
Begin
  Case K Of
    0 : SegColor := CLR_DARKGRAY;
    1 : SegColor := CLR_DARKBLUE;
    2 : SegColor := CLR_DARKGREEN;
    3 : SegColor := CLR_DARKCYAN;
    4 : SegColor := CLR_DARKRED;
    5 : SegColor := CLR_BROWN;
    6 : SegColor := CLR_DARKPINK;
  Else
    SegColor := CLR_WHITE;
  End;
End;

Procedure BuildMem;
Var TotKb, FreeKb, AvailKb, UsedKb, K, R, N, Sum : LongInt; Blk : Array[0..15] Of LongInt;
    Kinds : Array[0..7] Of LongInt; Sm : Array[0..7] Of LongInt; Mw, Sec : LongInt;
Begin
  TotKb := SysI[3];
  FreeKb := SysI[4];
  AvailKb := SysI[4] + (SysI[6] - SysI[7]) Div 1024;
  UsedKb := MaxI(0, TotKb - AvailKb);
  AddHead('M'#130'moire physique');
  AddRow('Install'#130'e', KbStr(TotKb));
  AddRow('Disponible', KbStr(AvailKb));
  AddRow('Utilis'#130'e', KbStr(UsedKb));
  AddBar('Occupation', PerMille(UsedKb, TotKb), PmStr(PerMille(UsedKb, TotKb)));
  AddRow('Zone des processus', KbStr(SysI[5]));
  AddRow('Libre dans la zone', KbStr(FreeKb));
  AddBar('Zone occup'#130'e', PerMille(SysI[5] - FreeKb, SysI[5]), PmStr(PerMille(SysI[5] - FreeKb, SysI[5])));

  AddHead('Tas du noyau');
  AddRow('Taille', KbStr(SysI[6] Div 1024));
  AddRow('Utilis'#130, KbStr(SysI[7] Div 1024) + ', dont processus ' + KbShort(SysI[8] Div 1024));
  AddBar('Occupation', PerMille(SysI[7] Div 1024, SysI[6] Div 1024), PmStr(PerMille(SysI[7] Div 1024, SysI[6] Div 1024)));
  If SysI[12] > 0 Then AddRow('Fichiers en RAM', NStr(SysI[12]) + ' octets (tas du noyau)');

  { repartition des blocs de la memoire physique (KrnTaskCtl 103) }
  For K := 0 To 7 Do
  Begin
    Kinds[K] := 0; Sm[K] := 0;
  End;
  N := 0;
  For K := 0 To 4095 Do
  Begin
    For R := 0 To 15 Do Blk[R] := 0;
    R := KTask(103, K, LongInt(@Blk), 0);
    If R <> 1 Then Break;
    If (Blk[2] >= 0) And (Blk[2] <= 6) Then
    Begin
      Kinds[Blk[2]] := Kinds[Blk[2]] + Blk[1] Div 1024;
      Inc(Sm[Blk[2]]);
    End;
    Inc(N);
  End;
  AddHead('R'#130'partition de la zone des processus');
  Sum := 0;
  For K := 1 To 6 Do Sum := Sum + Kinds[K];
  Sum := Sum + Kinds[0];
  SegN := 0;
  For K := 1 To 6 Do
    If (Kinds[K] > 0) And (SegN < MAXSEG) Then
    Begin
      SegPm[SegN] := PerMille(Kinds[K], SysI[5]); SegClr[SegN] := SegColor(K);
      Inc(SegN);
    End;
  If (Kinds[0] > 0) And (SegN < MAXSEG) Then
  Begin
    SegPm[SegN] := PerMille(Kinds[0], SysI[5]); SegClr[SegN] := SegColor(0);
    Inc(SegN);
  End;
  PutLine(K_SBAR, IStr(N) + ' blocs', KbShort(SysI[5]), 0, 0);
  For K := 1 To 6 Do
    If Kinds[K] > 0 Then
      AddLeg(SegName(K), KbShort(Kinds[K]) + ' (' + IStr(Sm[K]) + ' bloc(s))', SegColor(K));
  If Kinds[0] > 0 Then AddLeg(SegName(0), KbShort(Kinds[0]) + ' (' + IStr(Sm[0]) + ' bloc(s))', SegColor(0));
  AddLeg('Libre', KbShort(FreeKb), CLR_WHITE);

  AddHead('Gestion de la m'#130'moire');
  AddRow('Taille de page', NStr(Qsv[10]) + ' octets');
  AddRow('MEMMAN', MemManStr(KTask(101, 0, 0, 0)));
  Mw := 0;
  Sec := KTask(100, 0, LongInt(@Mw), 0);
  AddRow('MAXWAIT', IStr(Sec) + ' s (' + NStr(Mw) + ' t'#131'che(s) relanc'#130'e(s))');
  AddRow('Plus grand bloc', 'priv'#130' ' + KbShort(Qsv[20] Div 1024) + ', partag'#130' ' + KbShort(Qsv[21] Div 1024));
End;

{ --- Disques --- }

Function FloppyType(T : LongInt) : String;
Begin
  Case T Of
    1 : FloppyType := '5,25 pouces, 360 Ko';
    2 : FloppyType := '5,25 pouces, 1,2 Mo';
    3 : FloppyType := '3,5 pouces, 720 Ko';
    4 : FloppyType := '3,5 pouces, 1,44 Mo';
    5 : FloppyType := '3,5 pouces, 2,88 Mo';
  Else
    FloppyType := 'type ' + IStr(T) + ' (CMOS)';
  End;
End;

Procedure BuildDisk;
Var Cur, Map, D, Cb, Rc, IType, CdL, N, K, Spc, Bps, Tot, Fr, TotKb, FrKb, NA, Ser : LongInt;
    Fa : Array[0..63] Of Byte; Fs1 : Array[0..7] Of LongInt; Fs2 : Array[0..15] Of LongInt;
    Info : Array[0..15] Of LongInt; Ab : Array[0..7] Of LongInt; Fs, Lbl, Typ, S : String; U : Double;
Begin
  Cur := 0; Map := 0;
  Dummy := DosQueryCurrentDisk(LongInt(@Cur), LongInt(@Map));
  CdL := KDisk(12, 0, 0);
  N := 0;
  For D := 1 To 26 Do
    If Bit(Map, D - 1) Then
    Begin
      Inc(N);
      If D = 1 Then
      Begin
        AddHead('A:  Lecteur de disquettes');
        K := KDisk(20, 0, 0);
        If K > 0 Then AddRow('Type', FloppyType(K)) Else AddRow('Type', '');
        AddRow('Support', 'non lu (pour ne pas faire tourner le lecteur)');
        Continue;
      End;
      Fs := ''; IType := 0;
      FillChar(Fa, SizeOf(Fa), 0);
      Cb := 64;
      Rc := DosQueryFSAttach(Z(Chr(64 + D) + ':'), 0, 1, LongInt(@Fa), LongInt(@Cb));
      If Rc = 0 Then
      Begin
        IType := RdW(LongInt(@Fa));
        Fs := GetZ(LongInt(@Fa) + 8 + RdW(LongInt(@Fa) + 2) + 1);
      End;
      Lbl := ''; Ser := 0;
      FillChar(Fs2, SizeOf(Fs2), 0);
      If DosQueryFSInfo(D, 2, LongInt(@Fs2), 64) = 0 Then
      Begin
        Lbl := Copy(GetZ(LongInt(@Fs2) + 5), 1, RdB(LongInt(@Fs2) + 4));
        Ser := Fs2[0];
      End;
      If IType = 4 Then Typ := 'Unit'#130' r'#130'seau'
      Else If (UpStr(Fs) = 'CDFS') Or (D - 1 = CdL) Then Typ := 'CD-ROM'
      Else If UpStr(Lbl) = 'RAMDISK' Then Typ := 'Disque virtuel (m'#130'moire)'
      Else Typ := 'Disque dur';
      If Fs = '' Then S := Typ Else S := Typ + ' - ' + Fs;
      AddHead(Chr(64 + D) + ':  ' + S);
      If Lbl <> '' Then S := Lbl Else S := '(sans nom)';
      If Ser <> 0 Then S := S + ', s'#130'rie ' + HexN(Hi16(Ser), 4) + '-' + HexN(Lo16(Ser), 4);
      AddRow(#144'tiquette', S);
      If IType = 4 Then AddRow('Raccordement', 'pilote ' + Fs + ' (DosFSAttach)');
      FillChar(Fs1, SizeOf(Fs1), 0);
      If DosQueryFSInfo(D, 1, LongInt(@Fs1), 32) = 0 Then
      Begin
        Spc := Fs1[1]; Tot := Fs1[2]; Fr := Fs1[3]; Bps := RdW(LongInt(@Fs1) + 16);
        U := (Spc * 1.0) * (Bps * 1.0) / 1024.0;
        If (U * Tot < 2.0E9) And (U * Tot >= 0) Then TotKb := Trunc(U * Tot) Else TotKb := 0;
        If (U * Fr < 2.0E9) And (U * Fr >= 0) Then FrKb := Trunc(U * Fr) Else FrKb := 0;
        If Typ = 'CD-ROM' Then
        Begin
          { CDFS du noyau : l'espace libre est celui des fichiers ecrits sur
            l'unite, gardes dans le tas du noyau ; pas de capacite reelle }
          AddRow('Acc'#138's', 'lecture seule (ISO 9660), '#130'critures gard'#130'es en m'#130'moire');
          AddRow('Libre en m'#130'moire', KbStr(FrKb) + ' (tas du noyau)');
          AddRow('Secteur', NStr(Spc * Bps) + ' octets');
        End
        Else
        Begin
          AddRow('Capacit'#130, KbStr(TotKb));
          AddRow('Utilis'#130, KbStr(MaxI(0, TotKb - FrKb)));
          AddRow('Libre', KbStr(FrKb));
          AddRow('Unit'#130' d''allocation', NStr(Spc * Bps) + ' octets (' + NStr(Tot) + ' unit'#130's)');
          AddBar('Occupation', PerMille(TotKb - FrKb, TotKb), PmStr(PerMille(TotKb - FrKb, TotKb)));
        End;
      End
      Else AddRow('Capacit'#130, '');
    End;
  If N = 0 Then AddText('Aucune unit'#130' logique.');

  AddHead('Disques physiques');
  N := KDisk(0, 0, 0);
  If N <= 0 Then AddRow('Disques durs', 'aucun')
  Else
    For K := 0 To N - 1 Do
    Begin
      FillChar(Info, SizeOf(Info), 0);
      If KDisk(1, K, LongInt(@Info)) <> 0 Then
      Begin
        S := Trim(GetZ(LongInt(@Info) + 12));
        If S = '' Then S := '(sans nom)';
        S := S + ', ' + KbShort(Info[0] Div 2);
        If Info[1] >= $20000 Then S := S + ', BIOS (INT 13h) unit'#130' ' + HexN(Info[1] - $20000, 2) + 'h'
        Else If Info[1] >= $10000 Then S := S + ', SATA (AHCI) port ' + IStr(Info[1] - $10000)
        Else
        Begin
          S := S + ', IDE port ' + HexN(Info[1], 4) + 'h';
          If Info[2] <> 0 Then S := S + ' esclave' Else S := S + ' ma'#140'tre';
        End;
        AddRow('Disque ' + IStr(K), S);
      End;
    End;
  NA := KDisk(23, -1, 0);
  If (NA And LongInt($FFFFFF00)) = $4D4D4300 Then
  Begin
    NA := NA And 255;
    AddRow('Lecteurs ATAPI', IStr(NA));
    For K := 0 To NA - 1 Do
    Begin
      FillChar(Ab, SizeOf(Ab), 0);
      If KDisk(23, K, LongInt(@Ab)) <> 0 Then
      Begin
        If Ab[0] = 2 Then S := 'SATA (AHCI) port ' + IStr(Ab[1])
        Else
        Begin
          S := 'IDE port ' + HexN(Ab[1], 4) + 'h';
          If Ab[2] <> 0 Then S := S + ' esclave' Else S := S + ' ma'#140'tre';
        End;
        If Ab[3] <> 0 Then S := S + ' (CD-ROM du syst'#138'me)';
        AddRow('ATAPI ' + IStr(K), S);
      End;
    End;
  End;
  If (CdL >= 0) And (CdL <= 25) Then AddRow('Lettre du CD-ROM', Chr(65 + CdL) + ':')
  Else AddRow('Lettre du CD-ROM', 'aucune');
End;

{ --- PCI (commun a Affichage et Peripheriques) --- }

Function VendorName(V : LongInt) : String;
Begin
  Case V Of
    $8086 : VendorName := 'Intel';
    $1022 : VendorName := 'AMD';
    $1002 : VendorName := 'ATI / AMD';
    $10DE : VendorName := 'NVIDIA';
    $1013 : VendorName := 'Cirrus Logic';
    $1234 : VendorName := 'QEMU / Bochs';
    $1B36 : VendorName := 'Red Hat (QEMU)';
    $1AF4 : VendorName := 'Red Hat (virtio)';
    $80EE : VendorName := 'Oracle VirtualBox';
    $15AD : VendorName := 'VMware';
    $1274 : VendorName := 'Ensoniq';
    $10EC : VendorName := 'Realtek';
    $106B : VendorName := 'Apple';
    $1D0F : VendorName := 'Amazon';
    $5853 : VendorName := 'XenSource';
    $1414 : VendorName := 'Microsoft';
    $1106 : VendorName := 'VIA';
    $1039 : VendorName := 'SiS';
    $10B7 : VendorName := '3Com';
    $1033 : VendorName := 'NEC';
    $104C : VendorName := 'Texas Instruments';
    $1102 : VendorName := 'Creative Labs';
    $125D : VendorName := 'ESS';
  Else
    VendorName := '';
  End;
End;

Function PciName(Id : LongInt) : String;
Var V, D : LongInt;
Begin
  V := Id And $FFFF; D := (Id Shr 16) And $FFFF;
  PciName := '';
  Case V Of
    $80EE :
      Case D Of
        $CAFE : PciName := 'VirtualBox Guest Service (VMMDev)';
        $BEEF : PciName := 'Adaptateur graphique VirtualBox (VBoxVGA)';
        $0021 : PciName := 'Contr'#147'leur USB VirtualBox';
      End;
    $15AD :
      Case D Of
        $0405 : PciName := 'Adaptateur graphique SVGA II';
        $0710 : PciName := 'Adaptateur graphique VMware SVGA';
        $0720 : PciName := 'Carte r'#130'seau VMware VMXNET';
        $0740 : PciName := 'Interface de communication VMware (VMCI)';
        $0770 : PciName := 'Contr'#147'leur USB 2.0 VMware (EHCI)';
        $0774 : PciName := 'Contr'#147'leur USB 1.1 VMware (UHCI)';
        $0790 : PciName := 'Pont PCI VMware';
        $07A0 : PciName := 'Pont PCI Express VMware';
        $07B0 : PciName := 'Carte r'#130'seau VMware VMXNET3';
        $07C0 : PciName := 'Contr'#147'leur SCSI VMware (PVSCSI)';
        $07E0 : PciName := 'Contr'#147'leur SATA AHCI VMware';
        $1977 : PciName := 'VMware HD Audio';
      End;
    $1234 :
      If D = $1111 Then PciName := 'Adaptateur graphique standard (VBE DISPI)';
    $1013 :
      If D = $00B8 Then PciName := 'Cirrus Logic GD 5446';
    $1B36 :
      If D = $0100 Then PciName := 'Adaptateur graphique QXL'
      Else If D = $000D Then PciName := 'Contr'#147'leur USB xHCI (QEMU)'
      Else If D = $0001 Then PciName := 'Pont PCI-PCI (QEMU)';
    $1D0F :
      Case D Of
        $EC20, $EC21, $0EC2, $1EC2 : PciName := 'Amazon Elastic Network Adapter (ENA)';
        $8061 : PciName := 'Contr'#147'leur NVMe Amazon EBS';
      End;
    $5853 :
      If (D = $0001) Or (D = $0002) Then PciName := 'Carte de la plate-forme Xen (HVM)';
    $1AF4 :
      If (D = $1000) Or (D = $1041) Then PciName := 'Carte r'#130'seau virtio'
      Else If (D = $1050) Then PciName := 'Adaptateur graphique virtio'
      Else If (D = $1001) Or (D = $1042) Then PciName := 'Disque virtio'
      Else If (D = $1002) Or (D = $1045) Then PciName := 'Ballon de m'#130'moire virtio';
    $1022 :
      If D = $2000 Then PciName := 'AMD PCnet-PCI II (79C970A)';
    $10EC :
      If D = $8139 Then PciName := 'Realtek RTL8139';
    $1274 :
      If D = $5000 Then PciName := 'Ensoniq AudioPCI ES1370';
    $106B :
      If D = $003F Then PciName := 'Contr'#147'leur USB OHCI';
    $8086 :
      Case D Of
        $1237 : PciName := 'Pont h'#147'te Intel 440FX';
        $7000 : PciName := 'Pont PCI-ISA Intel PIIX3';
        $7010 : PciName := 'Contr'#147'leur IDE Intel PIIX3';
        $7020 : PciName := 'Contr'#147'leur USB Intel PIIX3 (UHCI)';
        $7110 : PciName := 'Pont PCI-ISA Intel PIIX4';
        $7111 : PciName := 'Contr'#147'leur IDE Intel PIIX4';
        $7112 : PciName := 'Contr'#147'leur USB Intel PIIX4 (UHCI)';
        $7113 : PciName := 'Contr'#147'leur ACPI Intel PIIX4';
        $27B9 : PciName := 'Pont LPC Intel ICH7';
        $2918 : PciName := 'Pont LPC Intel ICH9';
        $29C0 : PciName := 'Pont h'#147'te Intel Q35';
        $2922 : PciName := 'Contr'#147'leur SATA AHCI Intel ICH9';
        $2829 : PciName := 'Contr'#147'leur SATA AHCI Intel ICH8M';
        $2930 : PciName := 'Contr'#147'leur SMBus Intel ICH9';
        $265C : PciName := 'Contr'#147'leur USB 2.0 Intel ICH6 (EHCI)';
        $24CD : PciName := 'Contr'#147'leur USB 2.0 Intel ICH4 (EHCI)';
        $2415 : PciName := 'Intel 82801AA AC''97 Audio';
        $2668 : PciName := 'Intel ICH6 High Definition Audio';
        $293E : PciName := 'Intel ICH9 High Definition Audio';
        $100E : PciName := 'Intel PRO/1000 MT Desktop (82540EM)';
        $1004 : PciName := 'Intel PRO/1000 T Server (82543GC)';
        $100F : PciName := 'Intel PRO/1000 MT Server (82545EM)';
        $10D3 : PciName := 'Intel 82574L Gigabit';
        $25AB : PciName := 'Chien de garde Intel 6300ESB';
      End;
  End;
End;

Function PciClass(Cls : LongInt) : String;
Var B, S : LongInt;
Begin
  B := (Cls Shr 24) And 255; S := (Cls Shr 16) And 255;
  Case B Of
    0 : PciClass := 'Appareil ancien';
    1 :
      Case S Of
        0 : PciClass := 'Contr'#147'leur SCSI';
        1 : PciClass := 'Contr'#147'leur IDE';
        5 : PciClass := 'Contr'#147'leur ATA';
        6 : PciClass := 'Contr'#147'leur SATA';
        8 : PciClass := 'Contr'#147'leur NVMe';
      Else
        PciClass := 'Contr'#147'leur de stockage';
      End;
    2 : PciClass := 'Carte r'#130'seau';
    3 : PciClass := 'Adaptateur graphique';
    4 : If S = 3 Then PciClass := 'Audio haute d'#130'finition' Else PciClass := 'Multim'#130'dia (son)';
    5 : PciClass := 'Contr'#147'leur de m'#130'moire';
    6 :
      Case S Of
        0 : PciClass := 'Pont h'#147'te';
        1 : PciClass := 'Pont PCI-ISA';
        4 : PciClass := 'Pont PCI-PCI';
        $80 : PciClass := 'Pont (autre)';
      Else
        PciClass := 'Pont';
      End;
    7 : PciClass := 'Contr'#147'leur de communication';
    8 : PciClass := 'P'#130'riph'#130'rique syst'#138'me';
    9 : PciClass := 'P'#130'riph'#130'rique d''entr'#130'e';
    $0C :
      If S = 3 Then PciClass := 'Contr'#147'leur USB'
      Else If S = 5 Then PciClass := 'Contr'#147'leur SMBus'
      Else PciClass := 'Contr'#147'leur de bus s'#130'rie';
  Else
    PciClass := 'Classe ' + HexN(B, 2) + 'h';
  End;
End;

{ appareil PCI suivant a partir de Pos (bus*256 + appareil*8 + fonction) ;
  rend l'adresse de configuration ou 0 }
Var
  PciPos : LongInt;

Function PciNext : LongInt;
Var Bus, Dv, Fn, A, Id : LongInt;
Begin
  PciNext := 0;
  While PciPos < 8 * 256 Do
  Begin
    Bus := PciPos Shr 8; Dv := (PciPos Shr 3) And 31; Fn := PciPos And 7;
    A := LongInt($80000000) Or (Bus Shl 16) Or (Dv Shl 11) Or (Fn Shl 8);
    Inc(PciPos);
    Id := PciRead(A, 0);
    If (Id <> -1) And ((Id And $FFFF) <> $FFFF) And (Id <> 0) Then
    Begin
      { appareil a une seule fonction : sauter les fonctions 1 a 7 }
      If (Fn = 0) And ((PciRead(A, $0C) And $00800000) = 0) Then PciPos := (PciPos And Not 7) + 8;
      PciNext := A;
      Exit;
    End
    Else If Fn = 0 Then PciPos := (PciPos And Not 7) + 8;
  End;
End;

Function PciDesc(A : LongInt) : String;
Var Id, Cls : LongInt; S, V : String;
Begin
  Id := PciRead(A, 0); Cls := PciRead(A, 8);
  S := PciName(Id);
  If S = '' Then
  Begin
    V := VendorName(Id And $FFFF);
    S := PciClass(Cls);
    If V <> '' Then S := S + ' ' + V;
  End;
  PciDesc := S;
End;

Function PciIds(A : LongInt) : String;
Var Id : LongInt;
Begin
  Id := PciRead(A, 0);
  PciIds := HexN(Id And $FFFF, 4) + ':' + HexN((Id Shr 16) And $FFFF, 4);
End;

Function PciLoc(A : LongInt) : String;
Begin
  PciLoc := HexN((A Shr 16) And 255, 2) + ':' + HexN((A Shr 11) And 31, 2) + '.' + IStr((A Shr 8) And 7);
End;

{ --- Affichage --- }

Function ModLoaded(N : String; Var Path : String) : Boolean;
Var K, R : LongInt;
Begin
  ModLoaded := False; Path := '';
  For K := 0 To 511 Do
  Begin
    R := KTask(102, K, LongInt(@ModBuf), 0);
    If R < 0 Then Break;
    If (R = 1) And (UpStr(GetZ(LongInt(@ModBuf) + 8)) = UpStr(N) + '.DLL') Then
    Begin
      Path := GetZ(LongInt(@ModBuf) + 72);
      ModLoaded := True;
      Exit;
    End;
  End;
End;

Function ColorsStr(Bpp : LongInt) : String;
Begin
  Case Bpp Of
    1 : ColorsStr := '2 couleurs';
    4 : ColorsStr := '16 couleurs';
    8 : ColorsStr := '256 couleurs';
    15 : ColorsStr := '32 768 couleurs';
    16 : ColorsStr := '65 536 couleurs';
    24, 32 : ColorsStr := '16,7 millions de couleurs';
  Else
    ColorsStr := '';
  End;
End;

Procedure BuildVideo;
Var W, H, Bpp, Hdc, K, N, J, Vb, A : LongInt; Vi : Array[0..31] Of LongInt; E : Array[0..12] Of LongInt;
    S, P, Drv : String; Rw, Rh : Array[0..63] Of LongInt; Rb : Array[0..63] Of LongInt; NR : LongInt;
Begin
  W := WinQuerySysValue(HWND_DESKTOP, 20); H := WinQuerySysValue(HWND_DESKTOP, 21);
  Bpp := 0;
  Hdc := 0;
  If Client <> 0 Then Hdc := WinOpenWindowDC(Client);
  If Hdc <> 0 Then
    If DevQueryCaps(Hdc, 16, 1, LongInt(@Bpp)) = 0 Then Bpp := 0;
  AddHead(#144'cran du Presentation Manager');
  AddRow('R'#130'solution', IStr(W) + ' x ' + IStr(H) + ' pels');
  If Bpp > 0 Then AddRow('Couleurs', ColorsStr(Bpp) + ' (' + IStr(Bpp) + ' bits par pel)') Else AddRow('Couleurs', '');
  Drv := '';
  If ModLoaded('VIOCALLS', P) Then Drv := 'VIOCALLS.DLL';
  If ModLoaded('PMWIN', P) Then
  Begin
    If Drv <> '' Then Drv := Drv + ', ';
    Drv := Drv + 'PMWIN.DLL';
  End;
  If ModLoaded('PMGPI', P) Then
  Begin
    If Drv <> '' Then Drv := Drv + ', ';
    Drv := Drv + 'PMGPI.DLL';
  End;
  If Drv <> '' Then AddRow('Pilotes charg'#130's', Drv) Else AddRow('Pilotes charg'#130's', '');

  AddHead('Adaptateur graphique');
  PciPos := 0; N := 0;
  Repeat
    A := PciNext;
    If (A <> 0) And (((PciRead(A, 8) Shr 24) And 255) = 3) Then
    Begin
      AddRow('Carte PCI', PciDesc(A) + ' (' + PciIds(A) + ')');
      AddRow('Emplacement', 'bus ' + PciLoc(A));
      Inc(N);
    End;
  Until A = 0;
  If N = 0 Then AddRow('Carte PCI', 'aucune (carte ISA ou VGA)');
  FillChar(Vi, SizeOf(Vi), 0);
  Vb := KVid(5, 0, LongInt(@Vi));
  If Vb <> 0 Then
  Begin
    S := Trim(GetZ(LongInt(@Vi) + 8));
    If S = '' Then S := '(sans nom)';
    AddRow('Constructeur', S);
    AddRow('VESA BIOS (VBE)', 'version ' + IStr((Vb Shr 8) And 255) + '.' + IStr(Vb And 255));
    AddRow('M'#130'moire vid'#130'o', KbStr(Vi[1]));
  End
  Else AddRow('VESA BIOS (VBE)', 'absent');

  If Vb <> 0 Then
  Begin
    N := KVid(1, 0, 0);
    AddHead('Modes VESA (' + IStr(N) + ')');
    NR := 0;
    For K := 0 To N - 1 Do
    Begin
      FillChar(E, SizeOf(E), 0);
      If KVid(2, K, LongInt(@E)) <> 0 Then
      Begin
        J := 0;
        While (J < NR) And Not ((Rw[J] = E[1]) And (Rh[J] = E[2])) Do Inc(J);
        If (J = NR) And (NR < 64) Then
        Begin
          Rw[NR] := E[1]; Rh[NR] := E[2]; Rb[NR] := 0;
          Inc(NR);
        End;
        If J < NR Then
          Case E[3] Of
            8 : Rb[J] := Rb[J] Or 1;
            15 : Rb[J] := Rb[J] Or 2;
            16 : Rb[J] := Rb[J] Or 4;
            24 : Rb[J] := Rb[J] Or 8;
            32 : Rb[J] := Rb[J] Or 16;
          End;
      End;
    End;
    For K := 0 To NR - 1 Do
    Begin
      S := '';
      If Bit(Rb[K], 0) Then S := S + '8, ';
      If Bit(Rb[K], 1) Then S := S + '15, ';
      If Bit(Rb[K], 2) Then S := S + '16, ';
      If Bit(Rb[K], 3) Then S := S + '24, ';
      If Bit(Rb[K], 4) Then S := S + '32, ';
      If S <> '' Then S := Copy(S, 1, Length(S) - 2) + ' bits par pel' Else S := 'autres';
      AddRow(IStr(Rw[K]) + ' x ' + IStr(Rh[K]), S);
    End;
  End;
End;

{ --- Peripheriques --- }

{ carte son : MDMAUDIOINFO de MDM.DLL (chargee a la demande) }
Function MdmInfo : String;
Var H, F, R, PBuf, Len : LongInt;
Begin
  MdmInfo := '';
  H := 0; F := 0;
  If DosLoadModule(LongInt(@FailBuf), 128, Z('MDM'), LongInt(@H)) <> 0 Then Exit;
  If (DosQueryProcAddr(H, 0, Z('MDMAUDIOINFO'), LongInt(@F)) <> 0) Or (F = 0) Then Exit;
  PBuf := LongInt(@TxtBuf); Len := 250;
  TxtBuf[0] := 0;
  asm
    push ebx
    push esi
    push edi
    mov eax,Len
    push eax
    mov eax,PBuf
    push eax
    mov eax,F
    call eax
    add esp,8
    mov R,eax
    pop edi
    pop esi
    pop ebx
  end;
  MdmInfo := GetZ(LongInt(@TxtBuf));
End;

Procedure ReadSound;
Begin
  If SndDone <> 0 Then Exit;
  SndDone := 1;
  SndTxt := '';
  If FileExists('C:\MDM.DLL') Then SndTxt := MdmInfo;
End;

Procedure BuildDev;
Var A, N, Irq, Cls, K, P : LongInt; S : String;
Begin
  AddHead('Bus PCI');
  PciPos := 0; N := 0;
  Repeat
    A := PciNext;
    If A <> 0 Then
    Begin
      Cls := PciRead(A, 8);
      S := PciDesc(A) + ' (' + PciIds(A) + ')';
      If (PciName(PciRead(A, 0)) <> '') And (Pos(PciClass(Cls), S) = 0) And (((Cls Shr 24) And 255) <> 6) Then
        S := S + ', ' + PciClass(Cls);
      Irq := PciRead(A, $3C) And 255;
      If (Irq > 0) And (Irq < 255) And (((PciRead(A, $3C) Shr 8) And 255) <> 0) Then S := S + ', IRQ ' + IStr(Irq);
      AddRow(PciLoc(A), S);
      Inc(N);
    End;
  Until A = 0;
  If N = 0 Then AddRow('PCI', 'aucun appareil (pas de bus PCI)')
  Else AddRow('Total', IStr(N) + ' appareil(s)');

  AddHead('Ports (zone de donn'#130'es du BIOS)');
  N := 0;
  For K := 0 To 3 Do
  Begin
    P := RdW($400 + K * 2);
    If P <> 0 Then
    Begin
      AddRow('COM' + IStr(K + 1), 'port s'#130'rie, adresse ' + HexN(P, 4) + 'h');
      Inc(N);
    End;
  End;
  For K := 0 To 2 Do
  Begin
    P := RdW($408 + K * 2);
    If P <> 0 Then
    Begin
      AddRow('LPT' + IStr(K + 1), 'port parall'#138'le, adresse ' + HexN(P, 4) + 'h');
      Inc(N);
    End;
  End;
  If N = 0 Then AddRow('Ports', 'aucun');

  AddHead('Son');
  ReadSound;
  If Not FileExists('C:\MDM.DLL') Then AddRow('Carte son', 'MDM.DLL absent (composant Multim'#130'dia)')
  Else If SndTxt = '' Then AddRow('Carte son', 'MDM.DLL ne r'#130'pond pas')
  Else AddRow('Carte son', SndTxt);
  S := GetEnvS('AUDIODRIVER');
  If S <> '' Then AddRow('AUDIODRIVER', S);
End;

{ --- Pilotes --- }

Procedure ReadConfig;
Var H, Act, Got, Boot : LongInt; S : String;
Begin
  CfgLen := 0;
  Boot := Qsv[5];
  If (Boot < 1) Or (Boot > 26) Then Boot := 3;
  S := Chr(64 + Boot) + ':\CONFIG.SYS';
  H := 0; Act := 0;
  If DosOpen(Z(S), LongInt(@H), LongInt(@Act), 0, 0, 1, $40, 0) <> 0 Then Exit;
  Got := 0;
  If DosRead(H, LongInt(@CfgBuf), SizeOf(CfgBuf) - 1, LongInt(@Got)) = 0 Then CfgLen := Got;
  Dummy := DosClose(H);
End;

Procedure BuildDrv;
Var P, Q, K, R, N, Boot : LongInt; S, U, Key : String;
Begin
  ReadConfig;
  Boot := Qsv[5];
  If (Boot < 1) Or (Boot > 26) Then Boot := 3;
  AddHead('CONFIG.SYS (' + Chr(64 + Boot) + ':\CONFIG.SYS)');
  N := 0;
  P := 0;
  While P < CfgLen Do
  Begin
    Q := P;
    S := '';
    While (Q < CfgLen) And (CfgBuf[Q] <> 10) And (CfgBuf[Q] <> 13) Do
    Begin
      If Length(S) < 250 Then S := S + Chr(CfgBuf[Q]);
      Inc(Q);
    End;
    While (Q < CfgLen) And ((CfgBuf[Q] = 10) Or (CfgBuf[Q] = 13)) Do Inc(Q);
    P := Q;
    S := Trim(S);
    U := UpStr(S);
    K := Pos('=', S);
    If K > 1 Then
    Begin
      Key := Trim(Copy(U, 1, K - 1));
      If (Key = 'IFS') Or (Key = 'BASEDEV') Or (Key = 'DEVICE') Or (Key = 'PROTSHELL') Or (Key = 'LIBPATH') Or
         (Key = 'SET AUDIODRIVER') Or (Key = 'SET NETDRIVER') Or (Key = 'SET RUNWORKPLACE') Or
         (Key = 'MEMMAN') Or (Key = 'COUNTRY') Or (Key = 'CODEPAGE') Or (Key = 'DEVINFO') Then
      Begin
        If Copy(Key, 1, 4) = 'SET ' Then Delete(Key, 1, 4);
        AddRow(Key, Trim(Copy(S, K + 1, 255)));
        Inc(N);
      End;
    End;
  End;
  If CfgLen = 0 Then AddRow('CONFIG.SYS', 'illisible')
  Else If N = 0 Then AddText('Aucune ligne de pilote.');

  AddHead('Modules charg'#130's (DLL et pilotes IFS)');
  N := 0;
  For K := 0 To 511 Do
  Begin
    R := KTask(102, K, LongInt(@ModBuf), 0);
    If R < 0 Then Break;
    If R = 1 Then
    Begin
      S := GetZ(LongInt(@ModBuf) + 72);
      If S = '' Then S := GetZ(LongInt(@ModBuf) + 8);
      AddRow(GetZ(LongInt(@ModBuf) + 8), HexN(RdL(LongInt(@ModBuf)), 8) + 'h, ' + KbShort((RdL(LongInt(@ModBuf) + 4) + 1023) Div 1024) +
             ', ' + S);
      Inc(N);
    End;
  End;
  AddRow('Total', IStr(N) + ' module(s)');
End;

{ --- Reseau --- }

Procedure ReadNet;
Var Hm : LongInt;
Begin
  If NetDone <> 0 Then Exit;
  NetDone := 1;
  NetFn := 0; Hm := 0;
  If DosLoadModule(LongInt(@FailBuf), 64, Z('TCPIP32'), LongInt(@Hm)) = 0 Then
    If DosQueryProcAddr(Hm, 900, 0, LongInt(@NetFn)) <> 0 Then NetFn := 0;
End;

Procedure BuildNet;
Var K : LongInt; S : String;
Begin
  ReadNet;
  AddHead('Interface lan0');
  If NetFn = 0 Then
  Begin
    AddRow('TCPIP32.DLL', 'absent (composant R'#130'seau)');
    Exit;
  End;
  For K := 0 To 15 Do NetInfo[K] := 0;
  NetInfo[10] := LongInt(@NetTxt); NetInfo[11] := 255;
  NetTxt[0] := 0;
  NetRc := CallPtr1(NetFn, LongInt(@NetInfo));
  Case NetInfo[0] Of
    0 : S := 'aucune carte r'#130'seau reconnue';
    1 : S := 'carte pr'#130'sente, non configur'#130'e';
  Else
    S := 'configur'#130'e';
  End;
  If Bit(NetInfo[14], 0) Then S := S + ' (IP_INTERFACE=OFF)';
  AddRow(#144'tat', S);
  AddRow('Carte', GetZ(LongInt(@NetTxt)));
  If NetInfo[0] <> 0 Then
  Begin
    If NetInfo[6] <> 0 Then AddRow('Liaison', 'active') Else AddRow('Liaison', 'absente');
    AddRow('Trames', IStr(NetInfo[7]) + ' re'#135'ues, ' + IStr(NetInfo[8]) + ' envoy'#130'es');
  End;
  AddHead('Configuration TCP/IP');
  If NetInfo[0] = 2 Then
  Begin
    AddRow('Adresse IP', IpStr(NetInfo[1]));
    AddRow('Masque', IpStr(NetInfo[2]));
    If NetInfo[3] <> 0 Then AddRow('Passerelle', IpStr(NetInfo[3])) Else AddRow('Passerelle', 'aucune');
    If NetInfo[4] <> 0 Then S := IpStr(NetInfo[4]) Else S := 'aucun';
    If NetInfo[13] <> 0 Then S := S + ', ' + IpStr(NetInfo[13]);
    AddRow('Serveurs DNS', S);
    If NetInfo[5] <> 0 Then
    Begin
      S := 'oui';
      If NetInfo[12] <> 0 Then S := S + ', serveur ' + IpStr(NetInfo[12]);
      If NetInfo[9] > 0 Then S := S + ', bail de ' + IStr(NetInfo[9]) + ' s';
      AddRow('DHCP', S);
    End
    Else AddRow('DHCP', 'non (adresse fixe)');
  End
  Else AddRow('Adresse IP', 'aucune');
  S := GetEnvS('HOSTNAME');
  If S = '' Then S := 'OS2-0 (HOSTNAME non d'#130'fini)';
  AddRow('Nom de l''h'#147'te', S);
  S := GetEnvS('IP_DOMAIN');
  If S <> '' Then AddRow('Domaine', S);
  AddRow('Boucle locale', '127.0.0.1');
End;

Procedure BuildCat(C : LongInt);
Begin
  NL := 0; SegN := 0;
  Building := 1;
  ReadState;
  Case C Of
    C_SYS : BuildSys;
    C_CPU : BuildCpu;
    C_MEM : BuildMem;
    C_DISK : BuildDisk;
    C_VIDEO : BuildVideo;
    C_DEV : BuildDev;
    C_DRV : BuildDrv;
  Else
    BuildNet;
  End;
  Building := 0;
End;

{ ==================================================================== }
{ Rapport texte                                                         }
{ ==================================================================== }

Procedure RAdd(S : String);
Var K : LongInt;
Begin
  For K := 1 To Length(S) Do
    If RepLen < SizeOf(RepBuf) - 2 Then
    Begin
      RepBuf[RepLen] := Ord(S[K]);
      Inc(RepLen);
    End;
  If RepLen < SizeOf(RepBuf) - 2 Then
  Begin
    RepBuf[RepLen] := 13; RepBuf[RepLen + 1] := 10;
    RepLen := RepLen + 2;
  End;
End;

Function Rep(C : Char; N : LongInt) : String;
Var S : String; K : LongInt;
Begin
  S := '';
  For K := 1 To N Do S := S + C;
  Rep := S;
End;

Function PadR(S : String; N : LongInt) : String;
Begin
  While Length(S) < N Do S := S + ' ';
  PadR := S;
End;

Function BarTxt(Pm : LongInt) : String;
Var K, N : LongInt; S : String;
Begin
  N := (Pm * 30 + 500) Div 1000;
  S := '[';
  For K := 1 To 30 Do
    If K <= N Then S := S + '#' Else S := S + '.';
  BarTxt := S + ']';
End;

Procedure BuildReport;
Var C, K, Old : LongInt; Dt : Array[0..15] Of Byte; S : String;
Begin
  RepLen := 0;
  Old := WrapW;
  WrapW := 90;
  FillChar(Dt, SizeOf(Dt), 0);
  Dummy := DosGetDateTime(LongInt(@Dt));
  S := 'Rapport d''informations syst'#138'me - OS2-Zero';
  RAdd(S);
  RAdd(Rep('=', Length(S)));
  RAdd('Cr'#130#130' le ' + Pad2(Dt[4]) + '/' + Pad2(Dt[5]) + '/' + IStr(RdW(LongInt(@Dt) + 6)) + ' '#133' ' +
       Pad2(Dt[0]) + ':' + Pad2(Dt[1]) + ':' + Pad2(Dt[2]) + ' par SYSINFO.EXE');
  For C := 0 To NCAT - 1 Do
  Begin
    BuildCat(C);
    RAdd('');
    RAdd('');
    S := CatName(C) + ' - ' + CatDesc(C);
    RAdd(S);
    RAdd(Rep('=', Length(S)));
    For K := 0 To NL - 1 Do
      Case LKind[K] Of
        K_HEAD :
          Begin
            RAdd('');
            RAdd('  ' + LLab[K]);
            RAdd('  ' + Rep('-', Length(LLab[K])));
          End;
        K_ROW, K_LEG :
          If LLab[K] <> '' Then RAdd('    ' + PadR(LLab[K], 22) + ': ' + LVal[K])
          Else RAdd('    ' + PadR('', 22) + '  ' + LVal[K]);
        K_BAR : RAdd('    ' + PadR(LLab[K], 22) + ': ' + BarTxt(LPct[K]) + ' ' + LVal[K]);
        K_SBAR : RAdd('    ' + PadR(LLab[K], 22) + ': ' + LVal[K]);
        K_TEXT : RAdd('    ' + LVal[K]);
      End;
  End;
  RAdd('');
  RAdd('Fin du rapport.');
  WrapW := Old;
  BuildCat(Cat);
End;

{ port serie COM1 (mode /TEST) }
Procedure ComOut(C : LongInt);
Begin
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

Procedure ReportToCom;
Var K : LongInt;
Begin
  BuildReport;
  For K := 0 To RepLen - 1 Do ComOut(RepBuf[K]);
End;

Function SaveReport(Path : String) : LongInt;
Var H, Act, Wr, Rc : LongInt;
Begin
  BuildReport;
  H := 0; Act := 0;
  Rc := DosOpen(Z(Path), LongInt(@H), LongInt(@Act), RepLen, 0, $12, $41, 0);
  If Rc = 0 Then
  Begin
    Wr := 0;
    Rc := DosWrite(H, LongInt(@RepBuf), RepLen, LongInt(@Wr));
    If (Rc = 0) And (Wr <> RepLen) Then Rc := 112;
    Dummy := DosClose(H);
  End;
  SaveReport := Rc;
End;

{ ==================================================================== }
{ Dessin (coordonnees Yt comptees depuis le haut de la fenetre)         }
{ ==================================================================== }

Procedure Fill(X1, Yt1, X2, Yt2, C : LongInt);
Var Rc : Array[0..3] Of LongInt;
Begin
  If (X2 <= X1) Or (Yt2 <= Yt1) Then Exit;
  Rc[0] := X1; Rc[1] := CH - Yt2; Rc[2] := X2; Rc[3] := CH - Yt1;
  Dummy := WinFillRect(Hps, LongInt(@Rc), C);
End;

Procedure GLn(X1, Yt1, X2, Yt2, C : LongInt);
Var P : Array[0..1] Of LongInt;
Begin
  Dummy := GpiSetColor(Hps, C);
  P[0] := X1; P[1] := CH - 1 - Yt1;
  Dummy := GpiMove(Hps, LongInt(@P));
  P[0] := X2; P[1] := CH - 1 - Yt2;
  Dummy := GpiLine(Hps, LongInt(@P));
End;

Procedure Box(X1, Yt1, X2, Yt2, C : LongInt);
Begin
  GLn(X1, Yt1, X2, Yt1, C);
  GLn(X2, Yt1, X2, Yt2, C);
  GLn(X2, Yt2, X1, Yt2, C);
  GLn(X1, Yt2, X1, Yt1, C);
End;

{ relief de Warp 3 : saillant ou creux (deux traits) }
Procedure Bevel(X1, Yt1, X2, Yt2 : LongInt; Raised : Boolean);
Begin
  If Raised Then
  Begin
    GLn(X1, Yt1, X2 - 1, Yt1, CLR_WHITE);
    GLn(X1, Yt1, X1, Yt2 - 1, CLR_WHITE);
    GLn(X1, Yt2, X2, Yt2, CLR_BLACK);
    GLn(X2, Yt1, X2, Yt2, CLR_BLACK);
    GLn(X1 + 1, Yt2 - 1, X2 - 1, Yt2 - 1, CLR_DARKGRAY);
    GLn(X2 - 1, Yt1 + 1, X2 - 1, Yt2 - 1, CLR_DARKGRAY);
  End
  Else
  Begin
    GLn(X1, Yt1, X2, Yt1, CLR_DARKGRAY);
    GLn(X1, Yt1, X1, Yt2, CLR_DARKGRAY);
    GLn(X1 + 1, Yt1 + 1, X2 - 1, Yt1 + 1, CLR_BLACK);
    GLn(X1 + 1, Yt1 + 1, X1 + 1, Yt2 - 1, CLR_BLACK);
    GLn(X1, Yt2, X2, Yt2, CLR_WHITE);
    GLn(X2, Yt1, X2, Yt2, CLR_WHITE);
  End;
End;

Procedure TextT(X, Yt : LongInt; S : String; Fg, Bg : LongInt);
Var Rc : Array[0..3] Of LongInt;
Begin
  If S = '' Then Exit;
  PutZ(LongInt(@TxtBuf), S);
  Rc[0] := X; Rc[1] := CH - Yt - 16; Rc[2] := X + Length(S) * 8; Rc[3] := CH - Yt;
  Dummy := WinDrawText(Hps, Length(S), LongInt(@TxtBuf), LongInt(@Rc), Fg, Bg, 0);
End;

Function Cut(S : String; N : LongInt) : String;
Begin
  If N < 1 Then Cut := ''
  Else If Length(S) > N Then Cut := Copy(S, 1, MaxI(0, N - 1)) + '>'
  Else Cut := S;
End;

{ --- disposition --- }

Function ListX2 : LongInt;
Begin
  ListX2 := 6 + LISTW;
End;

Function BoxX1 : LongInt;
Begin
  BoxX1 := ListX2 + 6;
End;

Function BoxYt1 : LongInt;
Begin
  BoxYt1 := 6 + HDRH + 4;
End;

Function BoxYt2 : LongInt;
Begin
  BoxYt2 := CH - STATH - 4;
End;

Function ValX : LongInt;
Begin
  ValX := BoxX1 + 8 + (LABW + 1) * 8;
End;

Function VisRows : LongInt;
Begin
  VisRows := MaxI(1, (BoxYt2 - BoxYt1 - 8) Div ROWH);
End;

Function SbX1 : LongInt;
Begin
  SbX1 := CW - 6 - 2 - SBW;
End;

{ caracteres de la colonne des valeurs (barre de defilement comprise) }
Function ValChars : LongInt;
Begin
  ValChars := MaxI(10, (SbX1 - 4 - ValX) Div 8);
End;

Function MaxTop : LongInt;
Begin
  MaxTop := MaxI(0, NL - VisRows);
End;

{ --- icones des categories (16 x 16) --- }
Procedure DrawIcon(C, X, Yt : LongInt);
Var K : LongInt;
Begin
  Case C Of
    C_SYS :
      Begin
        Fill(X + 1, Yt + 1, X + 15, Yt + 11, CLR_PALEGRAY);
        Box(X + 1, Yt + 1, X + 14, Yt + 10, CLR_BLACK);
        Fill(X + 3, Yt + 3, X + 13, Yt + 9, CLR_DARKCYAN);
        Fill(X + 6, Yt + 11, X + 10, Yt + 13, CLR_DARKGRAY);
        Fill(X + 2, Yt + 13, X + 14, Yt + 15, CLR_DARKGRAY);
        GLn(X + 2, Yt + 14, X + 13, Yt + 14, CLR_BLACK);
      End;
    C_CPU :
      Begin
        For K := 0 To 3 Do
        Begin
          GLn(X + 4 + K * 3, Yt + 1, X + 4 + K * 3, Yt + 14, CLR_DARKGRAY);
          GLn(X + 1, Yt + 4 + K * 3, X + 14, Yt + 4 + K * 3, CLR_DARKGRAY);
        End;
        Fill(X + 3, Yt + 3, X + 13, Yt + 13, CLR_BLACK);
        Fill(X + 5, Yt + 5, X + 11, Yt + 11, CLR_DARKGRAY);
        GLn(X + 5, Yt + 5, X + 10, Yt + 5, CLR_PALEGRAY);
      End;
    C_MEM :
      Begin
        Fill(X, Yt + 4, X + 16, Yt + 12, CLR_DARKGREEN);
        For K := 0 To 3 Do Fill(X + 1 + K * 4, Yt + 5, X + 4 + K * 4, Yt + 9, CLR_BLACK);
        For K := 0 To 7 Do GLn(X + 1 + K * 2, Yt + 12, X + 1 + K * 2, Yt + 13, CLR_YELLOW);
      End;
    C_DISK :
      Begin
        Fill(X + 1, Yt + 4, X + 15, Yt + 13, CLR_PALEGRAY);
        Box(X + 1, Yt + 4, X + 14, Yt + 12, CLR_BLACK);
        GLn(X + 3, Yt + 7, X + 11, Yt + 7, CLR_DARKGRAY);
        Fill(X + 11, Yt + 9, X + 13, Yt + 11, CLR_GREEN);
        GLn(X + 2, Yt + 13, X + 14, Yt + 13, CLR_DARKGRAY);
      End;
    C_VIDEO :
      Begin
        Fill(X + 1, Yt + 1, X + 15, Yt + 12, CLR_DARKGRAY);
        Fill(X + 2, Yt + 2, X + 6, Yt + 11, CLR_RED);
        Fill(X + 6, Yt + 2, X + 10, Yt + 11, CLR_GREEN);
        Fill(X + 10, Yt + 2, X + 14, Yt + 11, CLR_BLUE);
        Fill(X + 5, Yt + 12, X + 11, Yt + 14, CLR_DARKGRAY);
        GLn(X + 3, Yt + 14, X + 12, Yt + 14, CLR_BLACK);
      End;
    C_DEV :
      Begin
        Fill(X, Yt + 2, X + 16, Yt + 11, CLR_DARKGREEN);
        Fill(X + 3, Yt + 4, X + 8, Yt + 8, CLR_BLACK);
        Fill(X + 10, Yt + 4, X + 13, Yt + 6, CLR_DARKGRAY);
        Fill(X + 3, Yt + 11, X + 14, Yt + 13, CLR_YELLOW);
        GLn(X + 1, Yt + 2, X + 1, Yt + 15, CLR_DARKGRAY);
      End;
    C_DRV :
      Begin
        Fill(X + 3, Yt + 1, X + 13, Yt + 15, CLR_WHITE);
        Box(X + 3, Yt + 1, X + 12, Yt + 14, CLR_BLACK);
        For K := 0 To 4 Do GLn(X + 5, Yt + 4 + K * 2, X + 10, Yt + 4 + K * 2, CLR_DARKBLUE);
        Fill(X + 9, Yt + 10, X + 15, Yt + 16, CLR_DARKRED);
        Fill(X + 11, Yt + 12, X + 13, Yt + 14, CLR_PALEGRAY);
      End;
  Else
    Begin
      Fill(X, Yt + 1, X + 7, Yt + 6, CLR_DARKBLUE);
      Box(X, Yt + 1, X + 6, Yt + 5, CLR_BLACK);
      Fill(X + 9, Yt + 10, X + 16, Yt + 15, CLR_DARKBLUE);
      Box(X + 9, Yt + 10, X + 15, Yt + 14, CLR_BLACK);
      GLn(X + 3, Yt + 6, X + 3, Yt + 8, CLR_BLACK);
      GLn(X + 3, Yt + 8, X + 12, Yt + 8, CLR_BLACK);
      GLn(X + 12, Yt + 8, X + 12, Yt + 10, CLR_BLACK);
      Fill(X + 6, Yt + 7, X + 9, Yt + 10, CLR_YELLOW);
    End;
  End;
End;

Procedure PaintList;
Var K, Yt, Fg, Bg : LongInt;
Begin
  Bevel(6, 6, ListX2, CH - STATH - 4, False);
  Fill(8, 8, ListX2, CH - STATH - 4, CLR_WHITE);
  For K := 0 To NCAT - 1 Do
  Begin
    Yt := 10 + K * CATH;
    If K = Cat Then
    Begin
      Fill(9, Yt, ListX2 - 1, Yt + CATH - 2, CLR_DARKBLUE);
      Fg := CLR_WHITE; Bg := CLR_DARKBLUE;
    End
    Else
    Begin
      Fg := CLR_BLACK; Bg := CLR_WHITE;
    End;
    DrawIcon(K, 13, Yt + 3);
    TextT(34, Yt + 3, Cut(CatName(K), (ListX2 - 38) Div 8), Fg, Bg);
  End;
End;

Procedure PaintHeader;
Var X1, X2, Room : LongInt; S : String;
Begin
  X1 := BoxX1; X2 := CW - 6;
  Fill(X1, 6, X2, 6 + HDRH, CLR_PALEGRAY);
  Bevel(X1, 6, X2, 6 + HDRH, True);
  DrawIcon(Cat, X1 + 6, 6 + (HDRH - 16) Div 2);
  S := CatName(Cat);
  TextT(X1 + 28, 6 + (HDRH - 16) Div 2, S, CLR_DARKBLUE, CLR_PALEGRAY);
  Room := (X2 - 8 - (X1 + 28 + Length(S) * 8 + 16)) Div 8;
  If Room > 4 Then
    TextT(X1 + 28 + Length(S) * 8 + 16, 6 + (HDRH - 16) Div 2, Cut(CatDesc(Cat), Room), CLR_DARKGRAY, CLR_PALEGRAY);
End;

{ fleche de la barre de defilement (Dir -1 haut, 1 bas) }
Procedure Arrow(X1, Yt1, Dir : LongInt);
Var K, Cx, Cy : LongInt;
Begin
  Fill(X1, Yt1, X1 + SBW, Yt1 + SBW, CLR_PALEGRAY);
  Bevel(X1, Yt1, X1 + SBW - 1, Yt1 + SBW - 1, True);
  Cx := X1 + SBW Div 2 - 1; Cy := Yt1 + SBW Div 2;
  For K := 0 To 3 Do
    If Dir < 0 Then GLn(Cx - K, Cy - 2 + K, Cx + K, Cy - 2 + K, CLR_BLACK)
    Else GLn(Cx - K, Cy + 1 - K, Cx + K, Cy + 1 - K, CLR_BLACK);
End;

Procedure PaintScroll;
Var X1, T1, T2, TH, ThH, ThY : LongInt;
Begin
  X1 := SbX1;
  T1 := BoxYt1 + 2; T2 := BoxYt2 - 1;
  Fill(X1, T1, X1 + SBW, T2, CLR_PALEGRAY);
  If NL <= VisRows Then
  Begin
    GLn(X1, T1, X1, T2 - 1, CLR_DARKGRAY);
    Exit;
  End;
  Arrow(X1, T1, -1);
  Arrow(X1, T2 - SBW, 1);
  TH := (T2 - SBW) - (T1 + SBW);
  { couloir clair, curseur gris en relief cerne de noir }
  Fill(X1, T1 + SBW, X1 + SBW, T2 - SBW, CLR_WHITE);
  GLn(X1, T1 + SBW, X1, T2 - SBW - 1, CLR_DARKGRAY);
  ThH := MaxI(10, TH * VisRows Div MaxI(1, NL));
  ThY := T1 + SBW + (TH - ThH) * Top Div MaxI(1, MaxTop);
  Fill(X1, ThY, X1 + SBW, ThY + ThH, CLR_PALEGRAY);
  Box(X1, ThY, X1 + SBW - 1, ThY + ThH - 1, CLR_BLACK);
  Bevel(X1 + 1, ThY + 1, X1 + SBW - 2, ThY + ThH - 2, True);
End;

Procedure PaintBar(X, Yt, W, Pm, Clr : LongInt);
Var F : LongInt;
Begin
  Fill(X, Yt + 2, X + W, Yt + 14, CLR_WHITE);
  F := (W - 2) * MaxI(0, MinI(1000, Pm)) Div 1000;
  If F > 0 Then Fill(X + 1, Yt + 3, X + 1 + F, Yt + 13, Clr);
  Box(X, Yt + 2, X + W - 1, Yt + 13, CLR_BLACK);
End;

Procedure PaintSBar(X, Yt, W : LongInt);
Var K, P, F, Acc : LongInt;
Begin
  Fill(X, Yt + 2, X + W, Yt + 14, CLR_WHITE);
  P := X + 1; Acc := 0;
  For K := 0 To SegN - 1 Do
  Begin
    Acc := Acc + SegPm[K];
    F := X + 1 + (W - 2) * MinI(1000, Acc) Div 1000;
    If F > P Then Fill(P, Yt + 3, F, Yt + 13, SegClr[K]);
    P := MaxI(P, F);
  End;
  Box(X, Yt + 2, X + W - 1, Yt + 13, CLR_BLACK);
End;

Procedure PaintDetails;
Var X1, X2, R, I, Yt, X0, Vx, Bw, Lw : LongInt; S : String;
Begin
  X1 := BoxX1; X2 := CW - 6;
  Bevel(X1, BoxYt1, X2, BoxYt2, False);
  Fill(X1 + 2, BoxYt1 + 2, X2, BoxYt2, CLR_WHITE);
  X0 := X1 + 8; Vx := ValX;
  Lw := LABW;
  If Top > MaxTop Then Top := MaxTop;
  If Top < 0 Then Top := 0;
  For R := 0 To VisRows - 1 Do
  Begin
    I := Top + R;
    If I >= NL Then Break;
    Yt := BoxYt1 + 4 + R * ROWH;
    Case LKind[I] Of
      K_HEAD :
        Begin
          TextT(X0 - 2, Yt, Cut(LLab[I], (SbX1 - X0) Div 8), CLR_DARKBLUE, CLR_WHITE);
          GLn(X0 - 2, Yt + 15, SbX1 - 6, Yt + 15, CLR_DARKGRAY);
        End;
      K_ROW :
        Begin
          TextT(X0 + 4, Yt, Cut(LLab[I], Lw), CLR_DARKGRAY, CLR_WHITE);
          TextT(Vx, Yt, Cut(LVal[I], ValChars), CLR_BLACK, CLR_WHITE);
        End;
      K_LEG :
        Begin
          If LLab[I] <> '' Then
          Begin
            Fill(X0 + 4, Yt + 3, X0 + 15, Yt + 13, LColor[I]);
            Box(X0 + 4, Yt + 3, X0 + 14, Yt + 12, CLR_BLACK);
          End;
          TextT(X0 + 20, Yt, Cut(LLab[I], Lw - 2), CLR_DARKGRAY, CLR_WHITE);
          TextT(Vx, Yt, Cut(LVal[I], ValChars), CLR_BLACK, CLR_WHITE);
        End;
      K_BAR :
        Begin
          TextT(X0 + 4, Yt, Cut(LLab[I], Lw), CLR_DARKGRAY, CLR_WHITE);
          S := LVal[I];
          Bw := (SbX1 - 6 - Vx) - 9 * 8;
          PaintBar(Vx, Yt, MaxI(20, Bw), LPct[I], LColor[I]);
          TextT(Vx + MaxI(20, Bw) + 8, Yt, Cut(S, 7), CLR_BLACK, CLR_WHITE);
        End;
      K_SBAR :
        Begin
          TextT(X0 + 4, Yt, Cut(LLab[I], Lw), CLR_DARKGRAY, CLR_WHITE);
          Bw := (SbX1 - 6 - Vx) - 9 * 8;
          PaintSBar(Vx, Yt, MaxI(20, Bw));
          TextT(Vx + MaxI(20, Bw) + 8, Yt, Cut(LVal[I], 8), CLR_BLACK, CLR_WHITE);
        End;
      K_TEXT : TextT(X0 + 4, Yt, Cut(LVal[I], (SbX1 - X0 - 8) Div 8), CLR_BLACK, CLR_WHITE);
    End;
  End;
  PaintScroll;
End;

Procedure Panel(X1, X2 : LongInt; S : String);
Var Yt : LongInt;
Begin
  Yt := CH - STATH;
  Bevel(X1, Yt, X2, CH - 3, False);
  TextT(X1 + 5, Yt + 2, Cut(S, (X2 - X1 - 8) Div 8), CLR_BLACK, CLR_PALEGRAY);
End;

Procedure PaintStatus;
Var A, B, AvailKb : LongInt;
Begin
  A := 6 + (CW - 12) * 30 Div 100;
  B := 6 + (CW - 12) * 66 Div 100;
  Panel(6, A - 2, 'OS2-Zero ' + IStr(Qsv[11]) + '.' + Pad2(Qsv[12]));
  AvailKb := SysI[4] + (SysI[6] - SysI[7]) Div 1024;
  Panel(A + 2, B - 2, 'Disponible : ' + IStr((AvailKb + 512) Div 1024) + ' / ' + IStr((SysI[3] + 512) Div 1024) + ' Mo');
  Panel(B + 2, CW - 7, 'Lignes ' + IStr(MinI(NL, Top + 1)) + '-' + IStr(MinI(NL, Top + VisRows)) + ' / ' + IStr(NL));
End;

Procedure PaintAll(H : LongInt);
Var Rc : Array[0..3] Of LongInt;
Begin
  Hps := WinBeginPaint(H, 0, 0);
  If Hps = 0 Then Exit;
  Dummy := WinQueryWindowRect(H, LongInt(@Rc));
  CW := Rc[2]; CH := Rc[3];
  Dummy := WinFillRect(Hps, LongInt(@Rc), CLR_PALEGRAY);
  PaintList;
  PaintHeader;
  PaintDetails;
  PaintStatus;
  Dummy := WinEndPaint(Hps);
End;

Procedure Redraw;
Begin
  Dummy := WinInvalidateRect(Client, 0, 1);
End;

{ ==================================================================== }
{ Actions                                                               }
{ ==================================================================== }

Procedure ShowMsg(T, C : String; Fl : LongInt);
Begin
  Dummy := WinMessageBox(HWND_DESKTOP, Frame, Z(T), Z2(C), 0, Fl Or MB_MOVEABLE);
End;

{ coche de la categorie affichee dans le menu Affichage }
Procedure CheckCats;
Var K : LongInt;
Begin
  If MenuHw = 0 Then Exit;
  For K := 0 To NCAT - 1 Do
    If K = Cat Then
      Dummy := WinSendMsg(MenuHw, MM_SETITEMATTR, (CM_CAT + K) Or (1 Shl 16), MIA_CHECKED Or (MIA_CHECKED Shl 16))
    Else Dummy := WinSendMsg(MenuHw, MM_SETITEMATTR, (CM_CAT + K) Or (1 Shl 16), MIA_CHECKED);
End;

Procedure SelectCat(C : LongInt);
Begin
  If (C < 0) Or (C >= NCAT) Then Exit;
  Cat := C; Top := 0;
  CheckCats;
  BuildCat(Cat);
  Redraw;
End;

Procedure Scroll(D : LongInt);
Var T : LongInt;
Begin
  T := MaxI(0, MinI(MaxTop, Top + D));
  If T <> Top Then
  Begin
    Top := T;
    Redraw;
  End;
End;

Procedure Refresh;
Begin
  ReadCpu;
  MeasureCpu;
  NetDone := 0; SndDone := 0;
  BuildCat(Cat);
  Redraw;
End;

{ largeur de la colonne des valeurs : suit la taille de la fenetre }
Procedure Relayout;
Var W : LongInt;
Begin
  W := ValChars;
  If W <> WrapW Then
  Begin
    WrapW := W;
    BuildCat(Cat);
  End;
End;

{ --- fenetre Enregistrer le rapport --- }
Procedure CloseInput;
Begin
  If InFr <> 0 Then Dummy := WinDestroyWindow(InFr);
  InFr := 0; InCl := 0; InEf := 0;
End;

Procedure InputDone;
Var S : String; Rc : LongInt;
Begin
  Dummy := WinQueryWindowText(InEf, 200, LongInt(@TxtBuf));
  S := Trim(GetZ(LongInt(@TxtBuf)));
  CloseInput;
  If S = '' Then Exit;
  Rc := SaveReport(S);
  If Rc = 0 Then
  Begin
    DefPath := S;
    ShowMsg('Le rapport a '#130't'#130' enregistr'#130' dans ' + S + ' (' + NStr(RepLen) + ' octets).',
            'Enregistrer le rapport', MB_OK Or MB_INFORMATION);
  End
  Else ShowMsg('Impossible d'''#130'crire ' + S + ' (erreur ' + IStr(Rc) + ').', 'Enregistrer le rapport',
               MB_OK Or MB_ERROR);
  Redraw;
End;

Procedure SaveDialog;
Var Fl, Sw, Sh : LongInt;
Begin
  If InFr <> 0 Then
  Begin
    Dummy := WinSetActiveWindow(HWND_DESKTOP, InFr);
    Exit;
  End;
  Fl := FCF_TITLEBAR Or FCF_SYSMENU Or FCF_DLGBORDER;
  InCl := 0;
  InFr := WinCreateStdWindow(HWND_DESKTOP, 0, LongInt(@Fl), Z('SIInput'), Z2('Enregistrer le rapport'),
                             0, 0, 0, LongInt(@InCl));
  If InFr = 0 Then Exit;
  Sw := WinQuerySysValue(HWND_DESKTOP, 20); Sh := WinQuerySysValue(HWND_DESKTOP, 21);
  Dummy := WinSetWindowPos(InFr, HWND_TOP, MaxI(0, (Sw - 420) Div 2), MaxI(0, (Sh - 160) Div 2), 420, 160,
                           SWP_SIZE Or SWP_MOVE Or SWP_SHOW Or SWP_ZORDER Or SWP_ACTIVATE);
  Dummy := WinSetActiveWindow(HWND_DESKTOP, InFr);
  Dummy := WinSetFocus(HWND_DESKTOP, InEf);
End;

Function InputProc(H, Msg, Mp1, Mp2 : LongInt) : LongInt;
Var Fl, Vk, Ps : LongInt; Rc, Tr : Array[0..3] Of LongInt;
Begin
  InputProc := 0;
  Case Msg Of
    WM_CREATE :
      Begin
        InCl := H;
        InEf := WinCreateWindow(H, WC_ENTRYFIELD, 0, WS_VISIBLE Or WS_TABSTOP Or ES_AUTOSCROLL Or ES_MARGIN,
                                80, 44, 320, 18, H, HWND_TOP, ID_EF, 0, 0);
        Dummy := WinSendMsg(InEf, EM_SETTEXTLIMIT, 200, 0);
        Dummy := WinSetWindowText(InEf, Z(DefPath));
        Dummy := WinCreateWindow(H, WC_BUTTON, Z('Enregistrer'), WS_VISIBLE Or WS_TABSTOP Or BS_PUSHBUTTON Or BS_DEFAULT,
                                 200, 8, 104, 24, H, HWND_TOP, ID_OK, 0, 0);
        Dummy := WinCreateWindow(H, WC_BUTTON, Z('Annuler'), WS_VISIBLE Or WS_TABSTOP Or BS_PUSHBUTTON,
                                 312, 8, 88, 24, H, HWND_TOP, ID_CANCEL, 0, 0);
      End;
    WM_PAINT :
      Begin
        Ps := WinBeginPaint(H, 0, 0);
        Dummy := WinQueryWindowRect(H, LongInt(@Rc));
        Dummy := WinFillRect(Ps, LongInt(@Rc), CLR_PALEGRAY);
        Tr[0] := 12; Tr[2] := Rc[2] - 8;
        Tr[1] := Rc[3] - 24; Tr[3] := Rc[3] - 8;
        PutZ(LongInt(@TxtBuf), 'Le rapport (toutes les cat'#130'gories) est un');
        Dummy := WinDrawText(Ps, -1, LongInt(@TxtBuf), LongInt(@Tr), CLR_BLACK, CLR_PALEGRAY, 0);
        Tr[1] := Rc[3] - 40; Tr[3] := Rc[3] - 24;
        PutZ(LongInt(@TxtBuf), 'fichier texte (page de codes 850).');
        Dummy := WinDrawText(Ps, -1, LongInt(@TxtBuf), LongInt(@Tr), CLR_BLACK, CLR_PALEGRAY, 0);
        Tr[0] := 8; Tr[1] := 44; Tr[2] := 82; Tr[3] := 62;
        PutZ(LongInt(@TxtBuf), 'Fichier :');
        Dummy := WinDrawText(Ps, -1, LongInt(@TxtBuf), LongInt(@Tr), CLR_BLACK, CLR_PALEGRAY, 0);
        Dummy := WinEndPaint(Ps);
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

Procedure Command(Id : LongInt);
Begin
  If (Id >= CM_CAT) And (Id < CM_CAT + NCAT) Then
  Begin
    SelectCat(Id - CM_CAT);
    Exit;
  End;
  Case Id Of
    CM_SAVE : SaveDialog;
    CM_QUIT : Dummy := WinPostMsg(Client, WM_CLOSE, 0, 0);
    CM_REFRESH : Refresh;
    CM_HELP :
      ShowMsg('Choisissez une cat'#130'gorie '#133' gauche (souris, fl'#138'ches haut et bas). Pg. pr'#130'c., Pg. suiv., ' +
              'D'#130'but, Fin et la barre de d'#130'filement parcourent les d'#130'tails. F5 actualise ; Fichier -> ' +
              'Enregistrer le rapport '#130'crit un fichier texte.', 'Informations syst'#138'me - Aide',
              MB_OK Or MB_INFORMATION);
    CM_ABOUT :
      ShowMsg('Informations syst'#138'me d''OS2-Zero : syst'#138'me, processeur, m'#130'moire, disques, affichage, ' +
              'p'#130'riph'#130'riques, pilotes et r'#130'seau, lus dans le noyau et le mat'#130'riel. Programme '#130'crit ' +
              'en Pascal et compil'#130' par OS2PC.', 'A propos des Informations syst'#138'me', MB_OK Or MB_INFORMATION);
  End;
End;

{ --- souris et clavier --- }
Procedure Click(X, Yt : LongInt);
Var K, T1, T2, TH, ThH, ThY : LongInt;
Begin
  { liste des categories }
  If (X >= 8) And (X < ListX2) And (Yt >= 10) And (Yt < 10 + NCAT * CATH) Then
  Begin
    K := (Yt - 10) Div CATH;
    If K <> Cat Then SelectCat(K);
    Exit;
  End;
  { barre de defilement }
  If (X >= SbX1) And (X < SbX1 + SBW) And (NL > VisRows) Then
  Begin
    T1 := BoxYt1 + 2; T2 := BoxYt2 - 1;
    If (Yt >= T1) And (Yt < T1 + SBW) Then Scroll(-1)
    Else If (Yt >= T2 - SBW) And (Yt < T2) Then Scroll(1)
    Else If (Yt >= T1 + SBW) And (Yt < T2 - SBW) Then
    Begin
      TH := (T2 - SBW) - (T1 + SBW);
      ThH := MaxI(10, TH * VisRows Div MaxI(1, NL));
      ThY := T1 + SBW + (TH - ThH) * Top Div MaxI(1, MaxTop);
      If Yt < ThY Then Scroll(-(VisRows - 1)) Else If Yt >= ThY + ThH Then Scroll(VisRows - 1);
    End;
  End;
End;

Function MainProc(H, Msg, Mp1, Mp2 : LongInt) : LongInt;
Var Rc : Array[0..3] Of LongInt; Fl, Vk : LongInt;
Begin
  MainProc := 0;
  Case Msg Of
    WM_SIZE :
      Begin
        Dummy := WinQueryWindowRect(H, LongInt(@Rc));
        CW := Rc[2]; CH := Rc[3];
        Relayout;
      End;
    WM_PAINT : PaintAll(H);
    WM_BUTTON1DOWN, WM_BUTTON1DBLCLK :
      Begin
        Dummy := WinDefWindowProc(H, Msg, Mp1, Mp2);
        Click(S16(Mp1), CH - 1 - S16(Mp1 Shr 16));
        MainProc := 1;
      End;
    WM_COMMAND : Command(Lo16(Mp1));
    WM_CHAR :
      Begin
        Fl := Lo16(Mp1); Vk := Hi16(Mp2);
        If ((Fl And KC_KEYUP) = 0) And ((Fl And KC_VIRTUALKEY) <> 0) Then
          Case Vk Of
            VK_UP : SelectCat(MaxI(0, Cat - 1));
            VK_DOWN : SelectCat(MinI(NCAT - 1, Cat + 1));
            VK_PAGEUP : Scroll(-(VisRows - 1));
            VK_PAGEDOWN : Scroll(VisRows - 1);
            VK_HOME : Scroll(-100000);
            VK_END : Scroll(100000);
            VK_F5 : Refresh;
            VK_F1 : Command(CM_HELP);
          Else
            MainProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
          End
        Else MainProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
      End;
    WM_CLOSE :
      Begin
        CloseInput;
        Dummy := WinPostMsg(H, WM_QUIT, 0, 0);
      End;
  Else
    MainProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
  End;
End;

{ ==================================================================== }
{ Menu (gabarit MENUTEMPLATE)                                           }
{ ==================================================================== }

Procedure MB(V : LongInt);
Begin
  MenuT[MenuLen] := V And 255;
  Inc(MenuLen);
End;

Procedure MW(V : LongInt);
Begin
  MB(V And 255); MB((V Shr 8) And 255);
End;

Function MSubBegin : LongInt;
Begin
  MSubBegin := MenuLen;
  MW(0); MW(0); MW(0);
End;

Procedure MSubEnd(H, Count : LongInt);
Begin
  MenuT[H] := (MenuLen - H) And 255; MenuT[H + 1] := ((MenuLen - H) Shr 8) And 255;
  MenuT[H + 4] := Count And 255; MenuT[H + 5] := 0;
End;

Procedure MAdd(Style, Id : LongInt; S : String);
Var K : LongInt;
Begin
  MW(Style); MW(0); MW(Id);
  If (Style And MIS_SEPARATOR) = 0 Then
  Begin
    For K := 1 To Length(S) Do MB(Ord(S[K]));
    MB(0);
  End;
End;

Var
  Fl, H0, H1, Sw, Sh, Ww, Wh, K, D, Mp : LongInt;
  Arg : String;

BEGIN
  Cat := C_SYS; Top := 0; NL := 0; WrapW := 34; TestMode := 0; Building := 0;
  NetDone := 0; NetFn := 0; SndDone := 0; SndTxt := '';
  InFr := 0; InCl := 0; InEf := 0; MenuHw := 0; Client := 0; CW := 612; CH := 400;
  For K := 1 To ParamCount Do
  Begin
    Arg := UpStr(ParamStr(K));
    If Arg = '/TEST' Then TestMode := 1
    Else If (Copy(Arg, 1, 5) = '/CAT:') And (Length(Arg) = 6) And (Arg[6] >= '0') And (Arg[6] <= '7') Then
      Cat := Ord(Arg[6]) - 48;
  End;
  { fichier du rapport : C: si ce n'est pas le CD-ROM, sinon D: (disque
    virtuel) }
  DefPath := 'C:\SYSINFO.TXT';
  D := 0; Mp := 0;
  Dummy := DosQueryCurrentDisk(LongInt(@D), LongInt(@Mp));
  If (KDisk(12, 0, 0) = 2) And Bit(Mp, 3) Then DefPath := 'D:\SYSINFO.TXT';
  ReadState;
  ReadCpu;
  MeasureCpu;
  Hab := WinInitialize(0);
  Hmq := WinCreateMsgQueue(Hab, 64);
  Dummy := WinRegisterClass(Hab, Z('SYSINFO'), LongInt(@MainProc), 0, 0);
  Dummy := WinRegisterClass(Hab, Z('SIInput'), LongInt(@InputProc), 0, 0);
  Fl := FCF_TITLEBAR Or FCF_SYSMENU Or FCF_MINBUTTON Or FCF_TASKLIST;
  Frame := WinCreateStdWindow(HWND_DESKTOP, 0, LongInt(@Fl), Z('SYSINFO'), Z2('Informations syst'#138'me - OS2-Zero'),
                              0, 0, 0, LongInt(@Client));
  MenuLen := 0;
  H0 := MSubBegin;
  MAdd(MIS_TEXT Or MIS_SUBMENU, 100, '~Fichier');
  H1 := MSubBegin;
  MAdd(MIS_TEXT, CM_SAVE, '~Enregistrer le rapport...');
  MAdd(MIS_SEPARATOR, 0, '');
  MAdd(MIS_TEXT, CM_QUIT, '~Quitter');
  MSubEnd(H1, 3);
  MAdd(MIS_TEXT Or MIS_SUBMENU, 110, '~Affichage');
  H1 := MSubBegin;
  MAdd(MIS_TEXT, CM_REFRESH, '~Actualiser' + Chr(9) + 'F5');
  MAdd(MIS_SEPARATOR, 0, '');
  MAdd(MIS_TEXT, CM_CAT + C_SYS, '~Syst'#138'me');
  MAdd(MIS_TEXT, CM_CAT + C_CPU, '~Processeur');
  MAdd(MIS_TEXT, CM_CAT + C_MEM, '~M'#130'moire');
  MAdd(MIS_TEXT, CM_CAT + C_DISK, '~Disques');
  MAdd(MIS_TEXT, CM_CAT + C_VIDEO, 'A~ffichage');
  MAdd(MIS_TEXT, CM_CAT + C_DEV, 'P'#130'r~iph'#130'riques');
  MAdd(MIS_TEXT, CM_CAT + C_DRV, 'Pi~lotes');
  MAdd(MIS_TEXT, CM_CAT + C_NET, '~R'#130'seau');
  MSubEnd(H1, 2 + NCAT);
  MAdd(MIS_TEXT Or MIS_SUBMENU, 200, 'A~ide');
  H1 := MSubBegin;
  MAdd(MIS_TEXT, CM_HELP, '~Utilisation' + Chr(9) + 'F1');
  MAdd(MIS_SEPARATOR, 0, '');
  MAdd(MIS_TEXT, CM_ABOUT, '~A propos des Informations syst'#138'me');
  MSubEnd(H1, 3);
  MSubEnd(H0, 3);
  MenuHw := WinCreateMenu(Frame, LongInt(@MenuT));
  CheckCats;
  Sw := WinQuerySysValue(HWND_DESKTOP, 20); Sh := WinQuerySysValue(HWND_DESKTOP, 21);
  Ww := MinI(Sw, 620); Wh := MinI(Sh, 450);
  Dummy := WinSetWindowPos(Frame, HWND_TOP, MaxI(0, (Sw - Ww) Div 2), MaxI(0, (Sh - Wh) Div 2), Ww, Wh,
                           SWP_SIZE Or SWP_MOVE Or SWP_ZORDER Or SWP_SHOW Or SWP_ACTIVATE);
  BuildCat(Cat);
  Relayout;
  If TestMode <> 0 Then ReportToCom;
  Redraw;
  While WinGetMsg(Hab, LongInt(@Qmsg), 0, 0, 0) <> 0 Do Dummy := WinDispatchMsg(Hab, LongInt(@Qmsg));
  Dummy := WinDestroyWindow(Frame);
END.
