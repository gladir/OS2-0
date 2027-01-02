{ @author: Sylvain Maltais (support@gladir.com)
  @created: 2026
  @website(https://www.gladir.com/os2-0)
  @abstract(Target: OS2PC -COS2)
  @description: ARCHITEC - Architecture d'OS2-Zero (dossier Systeme OS2-Zero).
}

{ Application Presentation Manager qui montre l'architecture d'OS2-Zero en
  schemas techniques : la vue d'ensemble s'affiche au demarrage, puis les
  menus choisissent le schema montre dans la fenetre :

    Fichier       Vue d'ensemble (materiel, amorcage, noyau, DLL, programmes)
    Noyau         Amorcage, Memoire et protection, Taches et sessions,
                  Appels systeme, Pilotes et BIOS, Exceptions et SYS3175,
                  Multiprocesseur (SMP, demande 398)
    DLL           Couches des DLL, Chargement d'un module, Presentation Manager
    Systemes de fichiers   FAT16, HPFS, NTFS, FAT32, Routeur IFS
    Applications  Application DOS, Application OS/2 32 bits, OS/2 1.x (NE),
                  Application Windows 3.x (WIN-OS/2),
                  Application Linux (ELF, couche ELFRUN.EXE) et macOS
                  (Mach-O x86-64 et arm64, couche MACHORUN.EXE),
                  Programmes compresses (format OS2Z de MKZEXE)
    Serveur       Pile TCP/IP, Services reseau (WEBSRV, SSHSRV, RDPSRV,
                  ZEROSMB, FTPSRV, GITSRV, GOPHSRV, DNSSRV)
    Jeux          Architecture d'un jeu, Catalogue des jeux, Jeux en ligne
                  (Serveur de jeux GAMESRV et GAMENET.DLL)
    Aide          Legende, A propos

  Les protocoles du Serveur Web, du Serveur SSH, du Serveur Bureau a
  distance et de ZeroSMB ne sont pas repris ici : chacun les montre dans son menu Aide ->
  Architecture.

  Chaque schema est une suite de commandes texte (ArCmd, une par ligne dans
  les procedures Vue1..VueN) : boites, zones, fleches, etapes numerotees.
  Le dessin se fait dans une image 8 bits en memoire (632 x 420 points, la
  police 8 x 16 du VGA vient de VioGetFont) recopiee par GpiDrawBits : le
  changement de schema est immediat, meme en VGA 16 couleurs. Les faits des
  schemas sont releves dans les sources (KERNEL/OS2KRNL.PAS, DLL/*.PAS,
  INSTALL.PAS, TOOLS/OS2PC.PAS...) ; garder les deux d'accord quand le code
  change.

  Touches : Pg prec / fleche gauche et Pg suiv / fleche droite (schema
  voisin), Debut (vue d'ensemble), Fin (dernier schema), F3 (quitter).
  Ligne de commande : ARCHITEC /VUE:n ouvre directement le schema n. }

Program Architec;

{$R-,S-,I-}

Type
  TBytes = Array[0..$3FFFFFFF] Of Byte;
  PBytes = ^TBytes;

Const
  ArW = 632;                 { largeur de l'image (et de la zone cliente) }
  ArDH = 400;                { hauteur de la zone des schemas }
  ArH = 420;                 { + ligne d'etat }
  { couleurs (index de la palette de l'image) }
  cGris = 0; cBlanc = 1; cNoir = 2; cMarine = 3; cBleu = 4; cVert = 5; cRouge = 6; cOrange = 7;
  cViolet = 8; cSarcelle = 9; cGrisF = 10; cBordeaux = 11; cOlive = 12; cTrait = 13; cOmbre = 14;

  WM_CREATE = $0001; WM_PAINT = $0023; WM_COMMAND = $0020; WM_CLOSE = $0029; WM_QUIT = $002A;
  WM_CHAR = $007A; WM_ERASEBACKGROUND = $004F;
  FCF_TITLEBAR = 1; FCF_SYSMENU = 2; FCF_MINBUTTON = $10; FCF_DLGBORDER = $100; FCF_TASKLIST = $800;
  HWND_DESKTOP = 1; HWND_TOP = 3;
  SWP_SIZE = 1; SWP_MOVE = 2; SWP_ZORDER = 4; SWP_SHOW = 8; SWP_ACTIVATE = $80;
  MIS_TEXT = 1; MIS_SUBMENU = $10; MIS_SEPARATOR = 4;
  MM_SETITEMATTR = $0192; MIA_CHECKED = $2000;
  SV_CXSCREEN = 20; SV_CYSCREEN = 21;
  MB_OK = 0; MB_ICONINFO = $30; MB_MOVEABLE = $4000;
  KC_VIRTUALKEY = 2; KC_KEYUP = $40;
  VK_PAGEUP = $11; VK_PAGEDOWN = $12; VK_END = $13; VK_HOME = $14; VK_LEFT = $15; VK_RIGHT = $17; VK_F3 = $22;
  cmQuit = 100; cmPrev = 101; cmNext = 102; cmAbout = 103; cmVue = 1000;

Function WinInitialize(Fl : LongInt) : LongInt; External 'PMWIN';
Function WinCreateMsgQueue(Hab, N : LongInt) : LongInt; External 'PMWIN';
Function WinGetMsg(Hab, P, HF, First, Last : LongInt) : LongInt; External 'PMWIN';
Function WinDispatchMsg(Hab, P : LongInt) : LongInt; External 'PMWIN';
Function WinRegisterClass(Hab, PName, Proc, Style, Cb : LongInt) : LongInt; External 'PMWIN';
Function WinCreateStdWindow(HPar, Style, PFl, PCls, PTitle, CStyle, Hmod, Id, PClient : LongInt) : LongInt;
  External 'PMWIN';
Function WinDestroyWindow(H : LongInt) : LongInt; External 'PMWIN';
Function WinDefWindowProc(H, Msg, Mp1, Mp2 : LongInt) : LongInt; External 'PMWIN';
Function WinBeginPaint(H, Hps, P : LongInt) : LongInt; External 'PMWIN';
Function WinEndPaint(Hps : LongInt) : LongInt; External 'PMWIN';
Function WinInvalidateRect(H, P, Inc : LongInt) : LongInt; External 'PMWIN';
Function WinQueryWindowRect(H, P : LongInt) : LongInt; External 'PMWIN';
Function WinSetWindowPos(H, HB, X, Y, Cx, Cy, Fl : LongInt) : LongInt; External 'PMWIN';
Function WinMessageBox(HPar, HOwn, PText, PCap, Id, Fl : LongInt) : LongInt; External 'PMWIN';
Function WinSendMsg(H, Msg, Mp1, Mp2 : LongInt) : LongInt; External 'PMWIN';
Function WinPostMsg(H, Msg, Mp1, Mp2 : LongInt) : LongInt; External 'PMWIN';
Function WinCreateMenu(HPar, P : LongInt) : LongInt; External 'PMWIN';
Function WinQuerySysValue(HD, Ix : LongInt) : LongInt; External 'PMWIN';
Function WinCalcFrameRect(H, P, FClient : LongInt) : LongInt; External 'PMWIN';
Function WinSetFocus(HD, H : LongInt) : LongInt; External 'PMWIN';
Function GpiCreateLogColorTable(Hps, Opt, Fmt, St, N, P : LongInt) : LongInt; External 'PMGPI';
Function GpiSetColor(Hps, C : LongInt) : LongInt; External 'PMGPI';
Function GpiMove(Hps, P : LongInt) : LongInt; External 'PMGPI';
Function GpiBox(Hps, Fl, P, H, V : LongInt) : LongInt; External 'PMGPI';
Function GpiCharStringAt(Hps, PPt, N, P : LongInt) : LongInt; External 'PMGPI';
Function GpiDrawBits(Hps, PBits, Pbmi, N, P, Rop, Fl : LongInt) : LongInt; External 'PMGPI';
Function VioGetFont(PInfo, H : LongInt) : LongInt; External 'VIOCALLS' Name 'VioGetFont';

Var
  Dummy, Hab, Hmq, MainFr, MainCl, MenuH, Cur, PaintH, ArHps, ArMode, FontH : LongInt;
  Fb : Array[0..ArW * ArH - 1] Of Byte;
  Bmi : Array[0..16 + 256 * 4 - 1] Of Byte;
  Font : Array[0..4095] Of Byte;
  ZBuf, ZBuf2 : Array[0..299] Of Byte;
  MnTpl : Array[0..4095] Of Byte;
  MnLen, MnCnt, MnSubHdr, MnSubOuter : LongInt;
  ArF : Array[0..15] Of String[120];
  ArNF, ArBX, ArBY, ArBN : LongInt;
  Qmsg : Array[0..7] Of LongInt;

{ ==================================================================== }
{ Utilitaires                                                           }
{ ==================================================================== }

Function Z(S : String) : LongInt;
Var K : LongInt;
Begin
  For K := 1 To Length(S) Do ZBuf[K - 1] := Ord(S[K]);
  ZBuf[Length(S)] := 0;
  Z := LongInt(@ZBuf);
End;

Function Z2(S : String) : LongInt;
Var K : LongInt;
Begin
  For K := 1 To Length(S) Do ZBuf2[K - 1] := Ord(S[K]);
  ZBuf2[Length(S)] := 0;
  Z2 := LongInt(@ZBuf2);
End;

Function PeekB(A : LongInt) : LongInt;
Var P : PBytes;
Begin
  P := Pointer(A);
  PeekB := P^[0];
End;

Procedure S16(P : PBytes; O, V : LongInt);
Begin
  P^[O] := V And 255; P^[O + 1] := (V Shr 8) And 255;
End;

Procedure S32(P : PBytes; O, V : LongInt);
Begin
  P^[O] := V And 255; P^[O + 1] := (V Shr 8) And 255;
  P^[O + 2] := (V Shr 16) And 255; P^[O + 3] := (V Shr 24) And 255;
End;

Function IStr(N : LongInt) : String;
Var S : String;
Begin
  Str(N, S);
  IStr := S;
End;

{ ==================================================================== }
{ Image en memoire (8 bits, palette) et police du VGA                   }
{ ==================================================================== }

Procedure SetPal(I, C : LongInt);
Begin
  Bmi[16 + I * 4] := C And 255; Bmi[17 + I * 4] := (C Shr 8) And 255; Bmi[18 + I * 4] := (C Shr 16) And 255;
End;

Procedure InitImage;
Var K : LongInt; Inf : Array[0..15] Of Byte; P : PBytes;
Begin
  FillChar(Bmi, SizeOf(Bmi), 0);
  S32(@Bmi, 0, 16); S32(@Bmi, 4, ArW); S32(@Bmi, 8, ArH); S16(@Bmi, 12, 1); S16(@Bmi, 14, 8);
  SetPal(cGris, $CCCCCC); SetPal(cBlanc, $FFFFFF); SetPal(cNoir, $000000); SetPal(cMarine, $000080);
  SetPal(cBleu, $0050C0); SetPal(cVert, $008000); SetPal(cRouge, $C00000); SetPal(cOrange, $C06000);
  SetPal(cViolet, $800080); SetPal(cSarcelle, $007070); SetPal(cGrisF, $606060); SetPal(cBordeaux, $800000);
  SetPal(cOlive, $808000); SetPal(cTrait, $808080); SetPal(cOmbre, $404040);
  { police 8 x 16 du VGA (VIOCALLS) ; sans elle, le texte passe par GPI }
  FontH := 0;
  For K := 0 To 15 Do Inf[K] := 0;
  S16(@Inf, 0, 14); S16(@Inf, 2, 1);
  If VioGetFont(LongInt(@Inf), 0) <> 0 Then Exit;
  P := Pointer(Inf[8] Or (Inf[9] Shl 8) Or (Inf[10] Shl 16) Or (Inf[11] Shl 24));
  K := Inf[6] Or (Inf[7] Shl 8);
  If (P = Nil) Or (K < 8) Or (K > 16) Then Exit;
  Move(P^[0], Font, 256 * K);
  FontH := K;
End;

{ rectangle plein (X2, Y2 exclus), Y vers le bas }
Procedure ArFill(X1, Y1, X2, Y2, C : LongInt);
Var Y : LongInt;
Begin
  If ArMode <> 0 Then Exit;
  If X1 < 0 Then X1 := 0;
  If Y1 < 0 Then Y1 := 0;
  If X2 > ArW Then X2 := ArW;
  If Y2 > ArH Then Y2 := ArH;
  If (X2 <= X1) Or (Y2 <= Y1) Then Exit;
  For Y := Y1 To Y2 - 1 Do FillChar(Fb[(ArH - 1 - Y) * ArW + X1], X2 - X1, C);
End;

Function ArRgb(C : LongInt) : LongInt;
Begin
  Case C Of
    cMarine : ArRgb := $000080; cBleu : ArRgb := $0050C0; cVert : ArRgb := $008000;
    cRouge : ArRgb := $C00000; cOrange : ArRgb := $C06000; cViolet : ArRgb := $800080;
    cSarcelle : ArRgb := $007070; cGrisF : ArRgb := $606060; cBordeaux : ArRgb := $800000;
    cOlive : ArRgb := $808000; cBlanc : ArRgb := $FFFFFF;
  Else ArRgb := 0;
  End;
End;

{ texte : Y est le haut de la cellule de 16 points }
Procedure ArText(X, Y : LongInt; S : String; C : LongInt);
Var K, R, B, Bits, Px, Py, Top : LongInt; P : Array[0..1] Of LongInt;
Begin
  If S = '' Then Exit;
  If FontH = 0 Then
  Begin
    { sans police en memoire : GPI, apres la recopie de l'image }
    If ArMode = 0 Then Exit;
    For K := 1 To Length(S) Do ZBuf[K - 1] := Ord(S[K]);
    Dummy := GpiSetColor(ArHps, ArRgb(C));
    P[0] := X; P[1] := PaintH - Y - 13;
    Dummy := GpiCharStringAt(ArHps, LongInt(@P), Length(S), LongInt(@ZBuf));
    Exit;
  End;
  If ArMode <> 0 Then Exit;
  Top := Y + (16 - FontH) Div 2;
  For K := 1 To Length(S) Do
  Begin
    Px := X + (K - 1) * 8;
    If Px + 8 > ArW Then Exit;
    For R := 0 To FontH - 1 Do
    Begin
      Py := Top + R;
      If (Py >= 0) And (Py < ArH) Then
      Begin
        Bits := Font[Ord(S[K]) * FontH + R];
        If Bits <> 0 Then
          For B := 0 To 7 Do
            If (Bits And ($80 Shr B)) <> 0 Then Fb[(ArH - 1 - Py) * ArW + Px + B] := C;
      End;
    End;
  End;
End;

{ ==================================================================== }
{ Commandes des schemas (ArCmd)                                         }
{ ==================================================================== }

{ Chaque schema est une suite de commandes separees par | :
    H|titre                      titre du schema
    Z|x|y|l|h|c|libelle          zone (cadre et libelle de couleur c)
    B|x|y|l|h|c|titre|lignes...  boite : bandeau de couleur, lignes en noir
    L|x|y|c|texte                texte
    N|x|y|n                      numero d'etape
    A|c|x1|y1|x2|y2|...          fleche (segments horizontaux ou verticaux)
    D|c|x1|y1|x2|y2              fleche dans les deux sens
    V|c|x|y1|y2                  ligne de vie (trait fin gris)
    T|c|x1|y1|x2|y2              marque (rectangle plein)
    +|lignes...                  lignes de plus pour la boite precedente
  Coordonnees : points, Y vers le bas, zone de 632 x 400 ; le texte fait
  8 x 16. Couleurs : N marine, B bleu, G vert, R rouge, O orange, P violet,
  T sarcelle, K gris, M bordeaux, Y olive, X noir. }

Function ArCol(C : String) : LongInt;
Begin
  ArCol := cNoir;
  If C = '' Then Exit;
  Case C[1] Of
    'N' : ArCol := cMarine; 'B' : ArCol := cBleu; 'G' : ArCol := cVert; 'R' : ArCol := cRouge;
    'O' : ArCol := cOrange; 'P' : ArCol := cViolet; 'T' : ArCol := cSarcelle; 'K' : ArCol := cGrisF;
    'M' : ArCol := cBordeaux; 'Y' : ArCol := cOlive;
  End;
End;

{ segment horizontal ou vertical de 2 points }
Procedure ArSeg(X1, Y1, X2, Y2, C : LongInt);
Var T : LongInt;
Begin
  If X1 > X2 Then Begin T := X1; X1 := X2; X2 := T; End;
  If Y1 > Y2 Then Begin T := Y1; Y1 := Y2; Y2 := T; End;
  If Y1 = Y2 Then ArFill(X1, Y1 - 1, X2 + 1, Y1 + 1, C)
  Else ArFill(X1 - 1, Y1, X1 + 1, Y2 + 1, C);
End;

{ pointe de fleche en (X, Y), venant de (Fx, Fy) }
Procedure ArHead(Fx, Fy, X, Y, C : LongInt);
Var I : LongInt;
Begin
  For I := 0 To 3 Do
    If Fy = Y Then
    Begin
      If X > Fx Then ArFill(X - I * 2 - 2, Y - I, X - I * 2, Y + I + 1, C)
      Else ArFill(X + I * 2, Y - I, X + I * 2 + 2, Y + I + 1, C);
    End
    Else If Y > Fy Then ArFill(X - I, Y - I * 2 - 2, X + I + 1, Y - I * 2, C)
    Else ArFill(X - I, Y + I * 2, X + I + 1, Y + I * 2 + 2, C);
End;

Function ArI(K : LongInt) : LongInt;
Var V, E : LongInt;
Begin
  V := 0;
  If K < ArNF Then Val(ArF[K], V, E);
  ArI := V;
End;

Procedure ArCmd(S : String);
Var K, X, Y, W, H, C, N : LongInt; T : String;
Begin
  ArNF := 0; T := '';
  For K := 1 To Length(S) Do
    If S[K] = '|' Then
    Begin
      If ArNF < 16 Then ArF[ArNF] := T;
      Inc(ArNF); T := '';
    End
    Else T := T + S[K];
  If ArNF < 16 Then ArF[ArNF] := T;
  Inc(ArNF);
  If ArNF > 16 Then ArNF := 16;
  If ArF[0] = 'H' Then ArText(8, 2, ArF[1], cMarine)
  Else If (ArF[0] = 'Z') Or (ArF[0] = 'B') Then
  Begin
    X := ArI(1); Y := ArI(2); W := ArI(3); H := ArI(4); C := ArCol(ArF[5]);
    If ArF[0] = 'B' Then
    Begin
      { ombre, fond blanc, bandeau de couleur }
      ArFill(X + 3, Y + H, X + W + 3, Y + H + 2, cTrait);
      ArFill(X + W, Y + 3, X + W + 3, Y + H, cTrait);
      ArFill(X, Y, X + W, Y + H, cBlanc);
      ArFill(X, Y, X + W, Y + 17, C);
      ArText(X + 4, Y, ArF[6], cBlanc);
      For K := 7 To ArNF - 1 Do ArText(X + 4, Y + 18 + (K - 7) * 15, ArF[K], cNoir);
      ArBX := X; ArBY := Y; ArBN := ArNF - 7;
    End
    Else ArText(X + 6, Y + 1, ArF[6], C);
    ArFill(X, Y, X + W, Y + 1, C); ArFill(X, Y + H - 1, X + W, Y + H, C);
    ArFill(X, Y, X + 1, Y + H, C); ArFill(X + W - 1, Y, X + W, Y + H, C);
  End
  Else If ArF[0] = '+' Then
  Begin
    For K := 1 To ArNF - 1 Do ArText(ArBX + 4, ArBY + 18 + (ArBN + K - 1) * 15, ArF[K], cNoir);
    ArBN := ArBN + ArNF - 1;
  End
  Else If ArF[0] = 'L' Then ArText(ArI(1), ArI(2), ArF[4], ArCol(ArF[3]))
  Else If ArF[0] = 'N' Then
  Begin
    X := ArI(1); Y := ArI(2);
    ArFill(X, Y, X + 20, Y + 16, cMarine);
    If Length(ArF[3]) = 1 Then ArText(X + 6, Y, ArF[3], cBlanc) Else ArText(X + 2, Y, ArF[3], cBlanc);
  End
  Else If (ArF[0] = 'A') Or (ArF[0] = 'D') Then
  Begin
    C := ArCol(ArF[1]);
    N := (ArNF - 2) Div 2;
    For K := 0 To N - 2 Do ArSeg(ArI(2 + K * 2), ArI(3 + K * 2), ArI(4 + K * 2), ArI(5 + K * 2), C);
    If N >= 2 Then
    Begin
      ArHead(ArI(2 + (N - 2) * 2), ArI(3 + (N - 2) * 2), ArI(2 + (N - 1) * 2), ArI(3 + (N - 1) * 2), C);
      If ArF[0] = 'D' Then ArHead(ArI(4), ArI(5), ArI(2), ArI(3), C);
    End;
  End
  Else If ArF[0] = 'V' Then
  Begin
    X := ArI(2);
    ArFill(X, ArI(3), X + 1, ArI(4), cTrait);
  End
  Else If ArF[0] = 'T' Then ArFill(ArI(2), ArI(3), ArI(4) + 1, ArI(5) + 1, ArCol(ArF[1]));
End;

{ ==================================================================== }
{ Les schemas                                                           }
{ ==================================================================== }

{ 1. Fichier : Vue d'ensemble }
Procedure Vue1;
Begin
  ArCmd('H|OS2-Zero : vue d''ensemble, du mat'#130'riel aux programmes');
  ArCmd('Z|4|20|624|88|N|Programmes : PE '#133' 00400000h, appels directs aux DLL (IAT)');
  ArCmd('B|10|38|118|67|B|Bureau PM|PMSHELL.EXE|LAUNCHPD.EXE|OS2.INI, Prf*');
  ArCmd('B|132|38|118|67|P|Applications|Explorateur,|WorDium,Paint|Excelsior...');
  ArCmd('B|254|38|118|67|M|Serveurs|WEB SSH RDP|SMB FTP GIT|GOPH DNS JEUX');
  ArCmd('B|376|38|118|67|G|Jeux (50)|minuterie PM|GpiDrawBits|sons MDM.DLL');
  ArCmd('B|498|38|118|67|O|Texte et DOS|CMD.EXE (PE)|OS/2 1.x (NE)|COMMAND.COM');
  ArCmd('Z|4|114|624|88|T|DLL partag'#130'es (00800000h '#133' 00FFFFFFh) : exports, puis noyau');
  ArCmd('B|10|132|118|67|B|PM|PMWIN 666 exp|PMGPI 575 exp|PMMERGE 1039');
  ArCmd('B|132|132|118|67|N|Base|DOSCALLS 320|VIO, KBD, MOU|SESMGR, NLS..');
  ArCmd('B|254|132|118|67|T|R'#130'seau|TCPIP32 (BSD)|TLS32 cli+srv|E1000 ENA XEN');
  ArCmd('B|376|132|118|67|Y|Fichiers|HPFS.IFS (43)|NTFS, FAT32|SMB, VBOXSF');
  ArCmd('B|498|132|118|67|P|Multim'#130'dia|MDM, OPENGL|3 pilotes son|GAMEPAD CAMERA');
  ArCmd('Z|4|208|624|103|R|OS2KRNL : noyau 32 bits en anneau 0, PE charg'#130' '#133' 00100000h');
  ArCmd('B|10|226|118|82|R|Chargeurs|PE (OS2PC)|LX (OS/2 2.x)|NE, ELF Linux|DOS .COM/.EXE');
  ArCmd('B|132|226|118|82|M|T'#131'ches (SMP)|128 t'#131'ches|64 processus|100 Hz, 30 ms|16 sessions');
  ArCmd('B|254|226|118|82|B|M'#130'moire|pages de 4 Mo|PDE 1 : 4 Mo|tas KAlloc|PAlloc >16 Mo');
  ArCmd('B|376|226|118|82|Y|Disques, IFS|ATA AHCI BIOS|CD ISO 9660|disquette FAT|appels FS_*');
  ArCmd('B|498|226|118|82|G|VDM (V86)|moniteur #GP|BIOS, INT 21h|XMS EMS DPMI|1 session DOS');
  ArCmd('B|6|316|306|82|K|Amor'#135'age|CD : OS2BOOT El Torito -> OS2LDR|disque : MBR HDBOOT -> OS2LDR|O' +
    'S2LDR : A20, E820, PE, mode prot'#130'g'#130'|CONFIG.SYS : IFS= RUN= PROTSHELL=');
  ArCmd('B|320|316|306|82|K|Mat'#130'riel x86 et machines virtuelles|PIC, PIT 100 Hz, APIC, clavier, PS' +
    '/2|ATA/ATAPI, AHCI, disquette 765, COM1|VGA, VBE (BIOSCALL), PCI, USB|VirtualBox, VMware' +
    ', Xen/AWS, QEMU');
  ArCmd('D|K|158|308|158|316');
  ArCmd('D|K|474|308|474|316');
End;

{ 2. Noyau : Amorcage }
Procedure Vue2;
Begin
  ArCmd('H|Noyau : amor'#135'age, du BIOS au bureau (CD-ROM ou disque dur)');
  ArCmd('B|6|22|300|67|K|BIOS|CD : El Torito sans '#130'mulation|disque : MBR (446 o) lu en 0:7C00|INT 1' +
    '3h '#130'tendue (41h, 42h)');
  ArCmd('B|6|96|300|82|B|CD : OS2BOOT (07C0h:0000)|PVD (LBA 16) : cherche OS2LDR|OS2LDR -> 2000:000' +
    '0 (124 secteurs)|0:0500 : ''OB'', lecteur, racine|saut en 2000:0000, DL = lecteur');
  ArCmd('B|6|186|300|82|G|ou disque : HDBOOT.ASM (MBR)|partition active 80h -> 0:0538|secteur 1 : r' +
    #130'pertoire OS20BOOT|OS2LDR -> 2000:0000 (127 secteurs)|0:0534 = ''HD'' (amor'#135'age disque)');
  ArCmd('B|6|276|300|122|N|OS2LDR (mode r'#130'el, 16 bits)');
  ArCmd('+|A20 : INT 15h 2401h, port 92h, 8042|carte E820 -> 0:0600 ; E801h|OS2KRNL PE -> 1 Mo (INT' +
    ' 15h/87h)|disque : HPFS/NTFS/FAT32.IFS -> 6 Mo|GDT 0:0A00 : 08h code, 10h donn'#130'es|CR0.PE, sau' +
    't 08h:0A40h, ESP 90000h');
  ArCmd('A|K|156|89|156|96');
  ArCmd('A|K|156|268|156|276');
  ArCmd('Z|318|20|308|378|R|OS2KRNL : initialisation (ordre)');
  ArCmd('N|324|42|1');
  ArCmd('L|350|42|X|GDT, IDT, TSS ; PIC 20h/28h');
  ArCmd('N|324|69|2');
  ArCmd('L|350|69|X|PIT 100 Hz, clavier, COM1, souris');
  ArCmd('N|324|96|3');
  ArCmd('L|350|96|X|m'#130'moire E801h + 1 Mo (1792 Mo max)');
  ArCmd('N|324|123|4');
  ArCmd('L|350|123|X|t'#131'che 0 (noyau) ; FNINIT, FNSAVE');
  ArCmd('N|324|150|5');
  ArCmd('L|350|150|X|tas noyau ; IFS d''amor'#135'age copi'#130);
  ArCmd('N|324|177|6');
  ArCmd('L|350|177|X|pagination PSE ; sessions ; police');
  ArCmd('N|324|204|7');
  ArCmd('L|350|204|X|disquette ; exports ; cache CD');
  ArCmd('N|324|231|8');
  ArCmd('L|350|231|X|disque : '#130'cran de d'#130'marrage (logo)');
  ArCmd('N|324|258|9');
  ArCmd('L|350|258|X|ATA/AHCI ; HPFS.IFS : monte C:');
  ArCmd('N|324|285|10');
  ArCmd('L|350|285|X|CONFIG.SYS : SET, IFS=, LIBPATH=');
  ArCmd('N|324|312|11');
  ArCmd('L|350|312|X|DOSCALLS.DLL ; IFS= ; CD ; RAM');
  ArCmd('N|324|339|12');
  ArCmd('L|350|339|X|RUN= (8 au plus) : d'#130'tach'#130's');
  ArCmd('N|324|366|13');
  ArCmd('L|350|366|X|PROTSHELL=PMSHELL.EXE (relanc'#130')');
  ArCmd('A|N|306|337|318|337');
End;

{ 3. Noyau : Memoire et protection }
Procedure Vue3;
Begin
  ArCmd('H|Noyau : m'#130'moire lin'#130'aire, pagination et protection');
  ArCmd('B|6|22|250|37|K|Haut de la RAM|disque virtuel (RAMDISK)');
  ArCmd('B|6|59|250|37|B|01000000h et plus (16 Mo)|images, piles, gros blocs');
  ArCmd('B|6|96|250|37|T|00800000h-00FFFFFFh|DLL partag'#130'es (bases fixes)');
  ArCmd('B|6|133|250|37|G|00400000h-007FFFFFh|fen'#136'tre du processus (PDE 1)');
  ArCmd('B|6|170|250|37|R|00100000h-003FFFFFh|OS2KRNL + tas noyau (KAlloc)');
  ArCmd('B|6|207|250|37|M|00090000h / 00060000h|pile noyau / tampon BIOS');
  ArCmd('B|6|244|250|37|O|00007000h-00008200h|BIOSCALL, infos VBE');
  ArCmd('B|6|281|250|37|N|00000000h-000005FFh|IVT, 0:0500 amor'#135'age, E820');
  ArCmd('B|6|324|250|74|K|M'#130'moire vid'#130'o|LFB VESA : adresse physique|  (identit'#130', info VBE +28h)|A00' +
    '00h, B8000h : PDE 0');
  ArCmd('B|264|22|362|82|N|GDT (10 descripteurs)|08h code 32 bits plat ; 10h, 18h donn'#130'es|28h TSS (' +
    'SS0 = 10h, ESP0 par t'#131'che)|30h LDT : 2048 entr'#130'es (DPMI, NE, FS LX)|40h donn'#130'es anneau 3, ' +
    'base 400h (DPMI)');
  ArCmd('B|264|110|362|82|B|IDT (256 portes 8E00h, DPL 0)|00h-13h exceptions -> Trap (SYS3175)|20h ' +
    'horloge, 21h clavier, 24h COM1|26h disquette, 2Ch souris PS/2|VDM : 00h-13h vers le monite' +
    'ur V86');
  ArCmd('B|264|198|362|97|G|Pagination (CR4.PSE ; CR0 : PG + NE)');
  ArCmd('+|1024 PDE de 4 Mo, identit'#130', drapeaux 87h|PDE 0 : table 4 Ko de la session (VGA)|PDE 1 : ' +
    'table du processus (MapWindow)|CR3 recharg'#130' si la session change|r'#130'pertoire de pages dans ' +
    'le tas noyau');
  ArCmd('B|264|301|362|97|R|Allocateurs|KAlloc : 256 listes libres, en-t'#136'te 16 o|PAlloc : blocs ph' +
    'ysiques > 16 Mo (2304)|XBlkAlloc : gros blocs (KrnTaskCtl 15)|fichiers > 32 Ko, tables de pages : PAlloc|p' +
    'rogrammes et DLL en anneau 0');
  ArCmd('A|G|256|147|260|147|260|260|264|260');
End;

{ 4. Noyau : Taches et sessions }
Procedure Vue4;
Begin
  ArCmd('H|Noyau : t'#131'ches, ordonnanceur '#133' 100 Hz et sessions');
  ArCmd('B|6|22|300|110|M|Limites et structures');
  ArCmd('+|64 processus ; THREADS= : 128 t'#131'ches|16 sessions ; PID d'#138's 2 (1 = noyau)|pile 256 Ko (ou' +
    ' SizeOfStackReserve)|NewTask : EFLAGS 202h, FPU initiale|StartProcess : fil 1 du processus' +
    '|Reap : lib'#138're t'#131'ches et sessions');
  ArCmd('B|6|134|300|153|R|IrqTimer (IRQ 0, diviseur 11932)');
  ArCmd('+|pr'#130'empte si EIP dans l''image du|  programme ou CPL = 3 (NE, DPMI)|noyau et DLL : jam' +
    'ais pr'#130'empt'#130's|TIMESLICE= 30 ms (classe 1 : 10 ms)|PM : NoPreempt (KTask 4), sauf un|  fil de calcul (KTask 37, ANYMP4)|VDM :' +
    ' VmTick (interr. virtuelles)');
  ArCmd('+|Idle : Yield ; HLT (sauf POWER MAX)');
  ArCmd('+|Yield apr'#138's E/S si tranche finie');
  ArCmd('B|6|291|300|108|B|CtxSwitch et SwitchTo|pushfd, cli, pushad, FNSAVE (108 o)|'#130'change d''ESP ' +
    '; PDE 0, CR3 (session)|MapWindow : PDE 1 du processus|TSS.ESP0, s'#130'lecteur FS (TIB LX)|FRST' +
    'OR, popad, popfd|NextTask : tourniquet + MAXWAIT=');
  ArCmd('Z|318|20|308|378|N|Sessions ('#130'crans virtuels)');
  ArCmd('B|326|40|292|82|K|Par session|table 4 Ko (PDE 0), tampon 32 Ko|file de 64 touches, console ANSI' +
    '|A0000h, B8000h r'#130'els si avant-plan,|  sinon m'#130'moire propre (SessMap)');
  ArCmd('B|326|128|292|82|O|Bascule (DoSwitch)|Alt+'#144'chap : session suivante|Ctrl+'#144'chap : session PM' +
    '|sauve et rend B8000h, refait la VGA|Ctrl+Alt+Suppr : bureau (KSes 24)');
  ArCmd('B|326|216|292|82|P|Session PM (KrnSesCtl 5)|PMSHELL et les programmes PM|une file de messa' +
    'ges par programme|texte : PMVIOP (18, 19 ; Kbd 12)|SSHSRV : pseudo-terminaux 25 '#133' 29');
  ArCmd('B|326|304|292|88|G|S'#130'maphores (DOSCALLS.DLL)|table globale de 64 (MaxSem)|'#130'v'#130'nement, mutex' +
    ', muxwait|attente : Sleep(10) en boucle|WaitForSingleObject : noyau');
End;

{ 5. Noyau : Appels systeme }
Procedure Vue5;
Begin
  ArCmd('H|Noyau : appels syst'#138'me sans interruption (liens directs de l''IAT)');
  ArCmd('B|6|22|150|82|B|Programme|DosOpen(...)|_TPF_DosOpen :|CALL [IAT]');
  ArCmd('B|166|22|150|82|N|DOSCALLS.DLL|DosOpen ->|OpenFile ->|KCreateFileA');
  ArCmd('B|326|22|150|82|R|OS2KRNL|CreateFileA|export PE du|noyau (DOSCALLS)');
  ArCmd('B|486|22|140|82|Y|IFS, pilote|FS_OPENCREATE|FSH_DoVolIO|ATA, AHCI');
  ArCmd('A|K|156|63|166|63');
  ArCmd('A|K|316|63|326|63');
  ArCmd('A|K|476|63|486|63');
  ArCmd('B|6|112|620|82|K|Pas d''INT ni de porte : programmes et DLL tournent en anneau 0');
  ArCmd('+|Le chargeur '#130'crit dans l''IAT l''adresse de l''export ; le noyau exporte 144|noms Win32 et ' +
    'les Krn* sous le nom DOSCALLS.DLL (les Dos* : DOSCALLS.DLL).|_System : appelant d'#130'pile. NE' +
    ' 16 bits : porte LDT -> NeDispatch. V86, DPMI :');
  ArCmd('+|#GP -> moniteur de la VDM. API absente : SYS1804.');
  ArCmd('B|6|202|306|97|M|KrnTaskCtl(op, p1, p2, p3)|0 c'#130'der, 1 fil, 2 attendre, 5 tuer|4 sans pr'#130'e' +
    'mption, 15-17 gros blocs|21 SYS3175, 30 NE 16:16, 143 tuyau|34/35 t'#131'ches, 37 fil PM, 151 signaux|60-74' +
    ' d'#130'bogueur, 220-227 WIN-OS/2');
  ArCmd('B|320|202|306|97|O|KrnSesCtl(op, p1, p2)|3 avant-plan, 4 cr'#130'er, 5 session PM|12 session du' +
    ' prochain lancement|18/19 '#130'cran et touches (PMVIOP)|21 souris DOS, 24 Ctrl+Alt+Suppr|25-29' +
    ' pty, 30-36 terminal, 40 CTTY');
  ArCmd('B|6|305|306|93|G|KrnDiskCtl(op, p1, p2)|0/1 disques, 2/3 lire/'#130'crire, 8 vider|5/11/22 formater, 20 disq., 23/24 MMC' +
    '|6/7/21 monter, 9 red'#130'marrer, 16 S5|13-15 distants, 17-19 CHKDSK, 40 alim');
  ArCmd('B|320|305|306|93|B|Autres exports Krn*|KrnVideo : VBE, mode BIOS, '#130'tat VGA|KrnKbdRead/Ctl ' +
    ': touches, 5 injecter|KrnMouRead, KrnMonIo (moniteurs)|KrnVirt : SVM, VMX, V86, Xen');
End;

{ 6. Noyau : Pilotes et BIOS }
Procedure Vue6;
Begin
  ArCmd('H|Noyau : pilotes int'#130'gr'#130's, interruptions et appels du BIOS');
  ArCmd('B|6|22|300|127|R|Interruptions (PIC 8259 remapp'#130')');
  ArCmd('+|IRQ 0  20h horloge PIT 100 Hz|IRQ 1  21h clavier, presse-papiers|IRQ 4  24h COM1 115200 8N1' +
    '|IRQ 6  26h disquette 765 (DMA 2)|IRQ 12 2Ch souris PS/2, molette|masques initiaux F8h et ' +
    'FFh|disques, CD, r'#130'seau, USB : sans IRQ');
  ArCmd('B|6|157|300|112|B|Stockage|IDE PIO 1F0h/170h, LBA 28, rep insw|AHCI (PCI 010601h, BAR5) DM' +
    'A 25h/35h|ATAPI A0h : READ(10), TUR, MMC 23/24|INT 13h '#130'tendue (cl'#130's USB) : BIOS|disquette : ' +
    '500/1000/250/300 kbit/s|cache CD 16 x 2 Ko, avance 32 Ko');
  ArCmd('B|6|277|300|121|Y|Bus et divers|PCI m'#130'canisme 1 : CF8h/CFCh|CMOS 70h/71h : horloge, disque' +
    'tte|haut-parleur : PIT canal 2, port 61h|Ctrl+Alt+Suppr sans bureau : 64h=FEh|FPU : CR0.NE' +
    ' -> TRAP 0010 (#MF)|FNSAVE/FRSTOR '#133' chaque bascule');
  ArCmd('Z|318|20|308|214|N|BIOSCALL.ASM : INT n en mode r'#130'el');
  ArCmd('N|324|42|1');
  ArCmd('L|350|42|X|sauve CR0, CR3, CR4, GDTR, IDTR');
  ArCmd('N|324|73|2');
  ArCmd('L|350|73|X|code copi'#130' en 0:7000h ; GDT 16 b');
  ArCmd('N|324|104|3');
  ArCmd('L|350|104|X|efface PE et PG ; IVT r'#130'elle');
  ArCmd('N|324|135|4');
  ArCmd('L|350|135|X|pile 0:6FF0 ; PIC 08h/70h masqu'#130);
  ArCmd('N|324|166|5');
  ArCmd('L|350|166|X|INT 10h, 13h, 15h... (bloc 7E00h)');
  ArCmd('N|324|197|6');
  ArCmd('L|350|197|X|PIC 20h/28h, 8042 vid'#130', retour 32 b');
  ArCmd('B|318|242|308|156|P|Vid'#130'o : KrnVideo et VIOCALLS');
  ArCmd('+|0 version VBE, 1 nombre de modes|2 info d''un mode (52 o), 5 info VBE|3 mode VESA + LFB (' +
    '4F02h, +4000h)|4 mode BIOS (INT 10h, AH = 0)|6 '#130'tat VGA du mode texte (5120 o)|modes >= 64' +
    '0x480 : 8 '#133' 32 bits|PMWIN : mode 12h ou LFB');
  ArCmd('+|PMGPI : dessine dans A0000h ou LFB');
End;

{ 7. Noyau : Exceptions et SYS3175 }
Procedure Vue7;
Begin
  ArCmd('H|Noyau : exceptions, SYS3175 et codes d''erreur du syst'#138'me');
  ArCmd('B|6|22|300|82|R|Exception (vecteurs 00h '#133' 13h)|Trap : nom en fran'#135'ais (ExcNames)|code d''er' +
    'reur : 08h, 0Ah-0Eh, 11h|d'#130'bogu'#130' : DbgHold (74 : reprise)|TrapMsg + TrapSeq (pour le burea' +
    'u)');
  ArCmd('B|6|112|300|82|O|Filtre du programme ?|SetUnhandledExceptionFilter (OS2PC)|journal COM1 + ' +
    'code de style Win32|C0000094h, C0000005h, ...|le filtre '#130'crit Runtime error N');
  ArCmd('B|6|202|300|82|M|Sinon : '#130'cran texte (attribut 1Fh)|SYS3175 : processus X arr'#136't'#130'|TRAP vvvv' +
    ' ERRCD= EIP= CR2=|EAX..EDX, ESI, EDI, EBP, ESP|KillCurrentProcess(-1)');
  ArCmd('B|6|292|300|106|K|Faute du noyau (CurProc < 0)|Le syst'#138'me a d'#130'tect'#130' une erreur|interne... ' +
    'Red'#130'marrez|l''ordinateur.|cli ; hlt (machine arr'#136't'#130'e)');
  ArCmd('A|R|156|104|156|112');
  ArCmd('A|R|156|194|156|202');
  ArCmd('A|R|156|284|156|292');
  ArCmd('B|318|22|308|97|B|Bureau (PMSHELL)|KrnTaskCtl 21 : dernier message|bo'#140'te de message SYS317' +
    '5|erreur Pascal 200 '#133' 217 dans la|session PM (ExitProcess) : SYS3175|le bureau continue');
  ArCmd('A|M|306|243|312|243|312|70|318|70');
  ArCmd('B|318|127|308|142|G|Autres codes SYS');
  ArCmd('+|SYS0191 : DLL ou nom import'#130' absent|SYS0191 : PE import'#130' par ordinal|SYS0193 : programme' +
    ' hors 00400000h|SYS1041 : interpr'#130'teur introuvable|SYS1804 : API non r'#130'alis'#130'e|SYS1804 : se' +
    'conde session DOS|SYS1719 : disque virtuel');
  ArCmd('B|318|277|308|121|Y|Virgule flottante (x87)|OS2PC : FLDCW 1332h au d'#130'marrage|  (IE, ZE, OE' +
    ' non masqu'#130'es)|CR0.NE : erreur -> TRAP 0010|strtod, sprintf du noyau :|  FpuQuiet, FNCLEX,' +
    ' FpuRestore|'#130'tat FPU propre '#133' chaque t'#131'che');
End;

{ 8. DLL : Couches des DLL }
Procedure Vue8;
Begin
  ArCmd('H|DLL : couches, adresses de base et d'#130'pendances');
  ArCmd('B|6|22|620|67|P|Presentation Manager');
  ArCmd('+|PMWIN 00B00000h, 666 exp. : fen'#136'tres, messages, contr'#147'les, mode 12h ou LFB|PMGPI 575 exp' +
    '. : A0000h/LFB ; PMMERGE 1039 exp., OS2.INI ; DBCSxxx, ISCII|PMSHAPI, OS2SM, PMVIOP, PMDRAG' +
    ', PMSPL, PMPIC, PMWP, PMCTLS, HELPMGR, OPENGL');
  ArCmd('B|6|96|306|97|N|Sous-syst'#138'mes de base|DOSCALLS 320 exp. (d'#130'faut 00C00000h)|VIOCALLS 00F000' +
    '00h, KBDCALLS 0C80000h|MOUCALLS 00F40000h, MONCALLS|SESMGR 41, NLS, MSG, QUECALLS|NAMPIPES' +
    ', FKA, RMINFO, LIBUNI');
  ArCmd('B|320|96|306|97|T|R'#130'seau et multim'#130'dia|TCPIP32 29 exp. -> NETREQUEST (ord 1)|  E1000, PCNE' +
    'T, ENA, XENNET|TLS32 16 exp.: client, serveur TLS|MDM 18 exp. -> AUDIOSTRATEGY (ord. 1)|' +
    'ICH/ES/SB ; GAMEPAD->CAMERA ; GAMERS');
  ArCmd('B|6|200|306|82|Y|Syst'#138'mes de fichiers (.IFS)|HPFS 00E00000h, NTFS 00A60000h|  43 points FS' +
    '_* chacun|SMB, VBOXSF, RDPDR (via RDPSRV)|appellent FSH_DoVolIO du noyau');
  ArCmd('B|320|200|306|82|K|Compatibilit'#130' et invit'#130'|API16 00FC0000h : OS/2 1.x (NE)|VBOXGST, VMWTOO' +
    'LS : sans importation|  souris, '#130'cran, dossiers, presse-papiers|  charg'#130's par MOUCALLS et PMWIN');
  ArCmd('B|6|290|620|108|R|OS2KRNL : exports PE sous le nom DOSCALLS.DLL');
  ArCmd('+|144 noms Win32 (CreateFileA, ReadFile, CreateProcessA...), les Krn* et FSH_*|ResolveImpo' +
    'rt : noyau, puis la DLL nomm'#130'e ; W32GUI.DLL (Graph) : DLL d''abord|r'#130'gion 00800000h-00FFFFFFh ' +
    ': base pr'#130'f'#130'r'#130'e, sinon 64 Ko libres + .reloc');
  ArCmd('+|pleine : PAlloc au-dessus de 16 Mo ; r'#130'p. du EXE, LIBPATH, C:\, \DLL, PATH|une seule copi' +
    'e par DLL : donn'#130'es globales partag'#130'es par tous les processus');
  ArCmd('D|P|159|89|159|96');
  ArCmd('D|P|473|89|473|96');
  ArCmd('D|N|159|193|159|200');
  ArCmd('D|T|473|193|473|200');
  ArCmd('D|Y|159|282|159|290');
  ArCmd('D|K|473|282|473|290');
End;

{ 9. DLL : Chargement d'un module }
Procedure Vue9;
Begin
  ArCmd('H|DLL : LoadModule, du nom du fichier '#133' l''adresse dans l''IAT');
  ArCmd('N|6|26|1');
  ArCmd('L|32|26|X|.idata du programme : DLL et noms');
  ArCmd('N|6|54|2');
  ArCmd('L|32|54|X|LoadProgram : PE '#133' 00400000h ; > 4 Mo : .reloc');
  ArCmd('N|6|82|3');
  ArCmd('L|32|82|X|chaque DLL : d'#130'j'#133' charg'#130'e (sauf recompil'#130'e) ?');
  ArCmd('N|6|110|4');
  ArCmd('L|32|110|X|FindLibrary : r'#130'p. EXE, LIBPATH, C:\, \DLL, PATH');
  ArCmd('N|6|138|5');
  ArCmd('L|32|138|X|base pr'#130'f'#130'r'#130'e, sinon 64 Ko libres');
  ArCmd('N|6|166|6');
  ArCmd('L|32|166|X|DllRelocate : .reloc de type 3 (HIGHLOW)');
  ArCmd('N|6|194|7');
  ArCmd('L|32|194|X|ses importations (r'#130'cursif)');
  ArCmd('N|6|222|8');
  ArCmd('L|32|222|X|ResolveImport : noyau, puis ModuleExport');
  ArCmd('N|6|250|9');
  ArCmd('L|32|250|X|export par nom ou ordinal');
  ArCmd('N|6|278|10');
  ArCmd('L|32|278|X|IAT : CALL [IAT] direct, m'#136'me anneau');
  ArCmd('N|6|306|11');
  ArCmd('L|32|306|X|point d''entr'#130'e (instance, 1, 0) appel'#130);
  ArCmd('N|6|334|12');
  ArCmd('L|32|334|X|LX : EXEPACK, _DLL_InitTerm');
  ArCmd('N|6|362|13');
  ArCmd('L|32|362|X|DLL partag'#130'e ; DosLoadModule : d'#130'chargeable');
  ArCmd('B|408|22|218|97|B|Appel (talon OS2PC)|_TPF_nom : r'#130'empile|les arguments 32 bits|CALL [IAT]' +
    '|_System : ADD ESP,4N|stdcall : appel'#130' d'#130'pile');
  ArCmd('B|408|126|218|82|G|Export Pascal|_TPE_nom : _System|-> convention Pascal|export par nom ou' +
    '|ordinal (.edata)');
  ArCmd('B|408|216|218|82|O|Bases pr'#130'f'#130'r'#130'es|PMGPI 00800000h|PMWIN 00B00000h|DOSCALLS 00C00000h|HPFS' +
    '.IFS 00E00000h');
  ArCmd('B|408|306|218|92|R|Erreurs|SYS0191 DLL absente|SYS0191 nom absent|SYS1804 API stub|message' +
    ' SYS affich'#130);
End;

{ 10. DLL : Presentation Manager }
Procedure Vue10;
Begin
  ArCmd('H|DLL : Presentation Manager, de l''IRQ au WM_CHAR et au WM_PAINT');
  { disposition (KrnKbdCtl 6) : KEYB.EXE, ou l'objet Clavier du bureau
    (PMSHELL), qui recharge aussi DEVINFO=KBD de CONFIG.SYS au demarrage }
  ArCmd('B|6|22|196|52|R|IRQ 1 (21h)|IrqKeyboard, KbdScanIn|KbdLayChar (KEYB, WPS)');
  ArCmd('B|6|82|196|52|M|File de la session|KbdPushRaw ; moniteurs|KBD$ (KrnMonIo)');
  ArCmd('B|6|142|196|52|N|KBDCALLS|KbdCharIn -> KrnKbdRead|car. du noyau si KEYB');
  ArCmd('B|6|202|196|67|P|PMWIN : NextMsg|PollInput -> KeyInput|cible : FocusWin,|sinon ActiveWin');
  ArCmd('B|6|277|196|52|B|WM_CHAR|KeyDeliver (post'#130')|autre processus : file');
  ArCmd('B|6|337|196|61|G|Programme|WinGetMsg ->|WinDispatchMsg -> proc');
  { theme de l'apparence (demande 397) : WINSETTHEME 1016, WINQUERYTHEME
    1017 ; ThClr (couleurs du systeme du theme) et GPixT (nuances des 16
    couleurs) pendant le dessin des controles du systeme (BeginP) ;
    choisi par l'objet Apparence / theme de PMSHELL (OS2.INI, THEME) }
  ArCmd('B|214|337|196|61|Y|Th'#138'me (1016, 1017)|classique sombre Luna|Diablo : ThClr, GPixT');
  ArCmd('B|214|22|196|52|R|IRQ 12 (2Ch)|IrqMouse, 3 ou 4 octets|IntelliMouse (molette)');
  ArCmd('B|214|82|196|52|M|KrnMouRead|dx, dy, boutons, temps|invit'#130' : pos. absolue');
  ArCmd('B|214|142|196|52|N|MOUCALLS|MouReadEventQue|VBOXGST ; '#130'tat/session');
  ArCmd('B|214|202|196|67|P|PMWIN : MouseInput|fen'#136'tre sous la souris|capture, glisser|pointeur des' +
    'sin'#130);
  ArCmd('B|214|277|196|52|B|Messages|WM_BUTTON1DOWN...|WM_COMMAND (menus)');
  ArCmd('B|418|22|208|82|B|Programme PM|WinInitialize (HAB)|WinCreateMsgQueue|  -> session PM|WinCr' +
    'eateStdWindow');
  ArCmd('B|418|112|208|82|P|PMWIN 00B00000h|NextMsg : WM_PAINT et|WM_TIMER synth'#130'tis'#130's,|sinon pause' +
    ' de 10 ms|proc. Pascal ou _System');
  ArCmd('B|418|202|208|82|O|PMGPI (575 exp.)|WinBeginPaint -> HPS|ordinal 1001 de PMWIN|GpiBox, Gpi' +
    'CharStringAt|GpiDrawBits (images)');
  ArCmd('B|418|292|208|106|K|'#144'cran|mode 12h 640x480x16|  (tampon d''ombre)|ou LFB VESA 8 '#133' 32 bits|V' +
    'irtualBox : DISPI|VMware : SVGA II');
  ArCmd('A|K|104|74|104|82');
  ArCmd('A|K|104|134|104|142');
  ArCmd('A|K|104|194|104|202');
  ArCmd('A|K|104|269|104|277');
  ArCmd('A|K|104|329|104|337');
  ArCmd('A|K|312|74|312|82');
  ArCmd('A|K|312|134|312|142');
  ArCmd('A|K|312|194|312|202');
  ArCmd('A|K|312|269|312|277');
  ArCmd('A|K|522|104|522|112');
  ArCmd('A|K|522|194|522|202');
  ArCmd('A|K|522|284|522|292');
  ArCmd('A|B|214|303|208|303|208|367|202|367');
End;

{ 11. Systemes de fichiers : FAT16 }
Procedure Vue11;
Begin
  ArCmd('H|FAT16 / FAT12 : la disquette A: lue par le noyau');
  ArCmd('B|6|22|620|52|K|Disquette : noyau ; disque dur : FAT32.IFS|Le noyau lit la FAT de A: (Partie 1' +
    '0b), sans '#130'criture ; les partitions|FAT du disque dur (01h 04h 06h 0Bh 0Ch 0Eh) : FAT32.IFS' +
    ' (sch'#130'ma 23).');
  ArCmd('B|6|82|306|112|B|Contr'#147'leur 765 (FdXfer)|IRQ 6 (26h), DMA 2, tampon < 16 Mo|LBA -> CHS, co' +
    'mmande E6h READ DATA|d'#130'bits 500, 1000, 250, 300 kbit/s|DSKCHG (3F7h bit 7) : remontage|CMO' +
    'S 10h : lecteur pr'#130'sent ?|pas de commande d'''#130'criture');
  ArCmd('B|6|202|306|196|G|Montage (FlpMount) : BPB du secteur 0');
  ArCmd('+|+11 octets par secteur = 512|+13 secteurs/grappe, +14 r'#130'serv'#130's|+16 nombre de FAT, +17 en' +
    'tr'#130'es racine|+22 secteurs/FAT (12 au plus)|+19 total, +24 secteurs/piste 8-36|+26 t'#136'tes 1-' +
    '2 ; +38 = 29h :|  +39 num'#130'ro de s'#130'rie, +43 nom');
  ArCmd('+|racine = r'#130'serv'#130's + FAT x secteurs|> 4085 grappes : FAT16, sinon FAT12|FAT enti'#138're gard'#130 +
    'e en m'#130'moire');
  ArCmd('B|320|82|306|97|Y|Table FAT : FlpNext(C)|FAT12 : 12 bits '#133' C*3/2 (pair,|  impair) ; >= FF8' +
    'h -> FFFFh|FAT16 : mot de 16 bits '#133' C*2|cha'#140'ne suivie grappe par grappe|un secteur en cach' +
    'e (FlpSector)');
  ArCmd('B|320|187|306|112|O|R'#130'pertoire 8.3 (entr'#130'es de 32 o)|+0 nom 8 + 3 (05h vaut E5h)|+11 attri' +
    'buts, +22/+24 heure, date|+26 premi'#138're grappe, +28 taille|E5h effac'#130'e : saut'#130'e|attribut 08' +
    'h (nom, LFN 0Fh) : ignor'#130'|pas de noms longs (VFAT)');
  ArCmd('B|320|307|306|91|N|Chemin d''une lecture|DosOpen -> CreateFileA (A:)|  cr'#130'ation, '#130'criture :' +
    ' refus'#130'es|DosRead -> ReadFile -> FlpRead|GetVolumeInformation : FAT');
  ArCmd('A|B|312|140|320|140');
End;

{ 12. Systemes de fichiers : HPFS }
Procedure Vue12;
Begin
  ArCmd('H|HPFS.IFS : structures sur le disque et chemin d''une lecture');
  ArCmd('B|6|22|250|38|K|Secteur 0|amorce, BPB, HPFS '#133' +54');
  ArCmd('B|6|63|250|38|R|16 : superbloc|F995E849h ; racine '#133' +12');
  ArCmd('B|6|104|250|38|R|17 : bloc de r'#130'serve|drapeau sale, hotfix');
  ArCmd('B|6|145|250|38|Y|18-21 : bitmap bande 0|1 bit = secteur libre');
  ArCmd('B|6|186|250|38|Y|22-33|bitmaps, mauvais blocs, hotfix');
  ArCmd('B|6|227|250|38|M|34-35 : pages de code|CP 850 + table majuscules');
  ArCmd('B|6|268|250|38|B|44 : fnode racine|puis bitmap des dnodes');
  ArCmd('B|6|309|250|38|G|52+ : bande de r'#130'pertoires|dnodes 2 Ko (2000 au plus)');
  ArCmd('B|6|350|250|38|T|bandes de 8 Mo (256 au plus)|bitmap au d'#130'but ou '#133' la fin');
  ArCmd('B|264|22|362|97|B|Fnode (F7E40AAEh, 512 o)|+12 longueur, +13 nom, +28 parent|+56 arbre B+ ' +
    ': 8 extents ou des anodes|+160 taille ; +196 '#133' 511 : EA (316 o)|anode (37E40AAEh) : 40 ext' +
    'ents|FNF_DIR 0100h : r'#130'pertoire');
  ArCmd('B|264|126|362|97|G|Dnode (77E40AAEh, 2 Ko) : arbre B');
  ArCmd('+|+4 premier octet libre, +12 parent|entr'#130'e : +4 fnode, +12 taille, +30 nom|drapeaux 01h ^' +
    'A^A, 04h vers le bas, 08h fin|noms de 254 car., casse gard'#130'e, CP 850|Lookup, FindLeaf, Ins' +
    'ertInto (scission)');
  ArCmd('B|264|230|362|67|O|Cache, EA et options|/CACHE:n -> min(2n, 64) secteurs|EA FEA2/GEA2 ; CAC' +
    'HE /LAZY:ON : diff'#130'r'#130'|donn'#130'es hors cache, sauf fin de fichier');
  ArCmd('B|264|304|362|94|N|Chemin d''une lecture|DosRead -> ReadFile -> IfsRW|FS_READ -> ReadData -' +
    '> MapSec|DataRead -> DevIO -> FSH_DoVolIO|BlkIO -> HdIO : IDE, AHCI ou BIOS');
  ArCmd('A|B|256|261|260|261|260|70|264|70');
  ArCmd('A|G|256|298|262|298|262|175|264|175');
End;

{ 13. Systemes de fichiers : NTFS }
Procedure Vue13;
Begin
  ArCmd('H|NTFS.IFS : MFT, attributs, listes de segments et formatage');
  ArCmd('B|6|22|306|112|B|Secteur d''amorce (MountVol)');
  ArCmd('+|+3 NTFS, +11 = 512, +13 sect./grappe|+28h total, +30h LCN de $MFT|+38h LCN de $MFTMirr, ' +
    '+48h n'#248' s'#130'rie|+40h taille d''un enregistrement|  (F6h : 2 puissance 10 = 1 Ko)|+44h bloc d''' +
    'index (01h : 4 Ko)');
  ArCmd('B|6|142|306|112|R|Montage : enregistrements lus|0 $MFT : $DATA, bitmap ($B0)|3 $Volume : v' +
    'ersion, drapeau sale|1 $MFTMirr ; 10 $UpCase (128 Ko)|6 $Bitmap (fen'#136'tre de 64 Ko)|5 racin' +
    'e : $INDEX_ROOT|version < 3 : lecture seule');
  ArCmd('B|6|262|306|136|G|Formatage NTFS 3.1 (FormatVol)');
  ArCmd('+|grappe 4 Ko, enregistrement 1 Ko|LCN 2 : $MFT (16 grappes, 64 enr.)|puis $LogFile, $Attr' +
    'Def, $UpCase|$Secure:$SDS, $Bitmap, index racine|$MFTMirr '#133' la moiti'#130' ; amorce copi'#130'e|  au' +
    ' dernier secteur ; code INT 18h');
  ArCmd('+|nouveaux enregistrements d'#138's le 24');
  ArCmd('B|320|22|306|112|Y|Enregistrement FILE (1 Ko)|+4 USA, +6 nombre : correctifs|  NtUnfix v'#130'r' +
    'ifie, NtFix '#130'crit (USN)|10h STDINFO, 20h ATTRLIST|30h FILENAME, 80h DATA|90h IDXROOT, A0h ' +
    'IDXALLOC (INDX)|B0h BITMAP ; 60h/70h VOLNAME/INFO');
  ArCmd('B|320|142|306|97|O|Listes de segments (runlists)|en-t'#136'te : quartets longueur, d'#130'calage|LCN' +
    ' relatif sign'#130' ; sans : creux|triplets VCN, LCN, longueur (2048)|NtVcnLcn, NtStreamIo, NtR' +
    'unsEncode');
  ArCmd('B|320|247|306|67|P|Index $I30 (arbre B+)|collation par $UpCase (NtCollate)|'#130'criture : inde' +
    'x reconstruit|  (NtPack, NtStoreIndex)');
  ArCmd('B|320|322|306|76|K|Limites|ni compression, ni chiffrement, ni EA|fichiers >= 2 Go : lectur' +
    'e seule|cache de 128 secteurs, '#130'criture imm.');
  ArCmd('A|B|312|78|320|78');
End;

{ 14. Systemes de fichiers : Routeur IFS }
Procedure Vue14;
Begin
  ArCmd('H|Routeur IFS : du lecteur X: au pilote de syst'#138'me de fichiers');
  ArCmd('B|6|22|196|82|B|CONFIG.SYS|IFS=C:\HPFS.IFS| /CACHE:32 /RAMDISK:n|IFS=C:\NTFS.IFS|IFS=C:' +
    '\FAT32.IFS');
  ArCmd('B|214|22|196|82|R|LoadIfs|LoadModule (DLL PE)|25 exports FS_* par nom|FS_NAME, puis FS_INI' +
    'T|8 FSD au plus (MaxIfs)');
  ArCmd('B|422|22|204|82|N|MountBlk|secteur 0 -> FS_MOUNT|  de chaque FSD|lettre libre (D: ...)|FS_' +
    'FSCTL 8001h : v'#130'rif.');
  ArCmd('A|K|202|63|214|63');
  ArCmd('A|K|410|63|422|63');
  ArCmd('Z|6|112|620|124|K|Tables du noyau (11b) ; AliasPath : JOIN, SUBST, FSACCESS ; SHARE ; DELDIR');
  ArCmd('B|14|132|196|97|Y|IfsVols[0..25]|Vpfsi 44 o, Vpfsd 64 o|Blk, Ifs, Remote|hVPB = n'#248' de lect' +
    'eur|IfsDrive(chemin)|IfsPrep : nom, CDFSI');
  ArCmd('B|218|132|196|97|M|TBlk (8 au plus)|BlkAta, BlkRam|secteurs du volume|FSH_DoVolIO -> BlkIO' +
    '|128 secteurs par appel|bit 0 de Op : '#130'crire');
  ArCmd('B|422|132|196|97|G|Lecteurs sp'#130'ciaux|C: CD ISO 9660 + RAM|  (copie sur '#130'criture)|A: disque' +
    'tte (FAT)|CdMount : CD001|RAM : /RAMDISK:n');
  ArCmd('B|6|244|196|154|B|Locaux (disques)|HPFS.IFS, NTFS.IFS|FAT32.IFS (43 FS_*)|07h, 0Bh, 0Ch, ' +
    '06h..|  ou disque entier|IDE PIO 1F0h/170h|AHCI DMA|BIOS INT 13h (USB)');
  ArCmd('B|214|244|196|154|T|Distants (DosFSAttach)|KrnDiskCtl 13/14/15|NetAttach -> IfsByName|  ch' +
    'arge C:\nom.IFS|SMB.IFS : SMB2, 445|  NTLMv2, signature|VBOXSF.IFS : HGCM|RDPDR.IFS : lecteurs|' +
    '  du client RDP');
  ArCmd('B|422|244|204|154|O|Appel d''un FSD|IfsCall(Fn, N) empile|  IfsArg[] (_System)|IfsOpen : 12' +
    ' arguments|IfsRW : FS_READ/WRITE|IfsFindFirst, IfsStat|IfsProcessExit (FS_EXIT)|FlushAllVo' +
    'lumes');
  ArCmd('A|N|524|104|524|112');
End;

{ 15. Applications : Application DOS }
Procedure Vue15;
Begin
  ArCmd('H|Application DOS : machine virtuelle 8086 (VDM) dans le noyau');
  ArCmd('B|6|22|300|82|B|Lancement|IsDosFile : .COM, .EXE sans MZ/PE/NE|LoadDosProgram -> t'#131'che Dos' +
    'Main|VmLoad, VmRun (1er Mo de la session)|une seule session DOS '#133' la fois');
  ArCmd('B|6|112|300|127|R|Moniteur V86 (EFLAGS 20202h, IOPL 0)');
  ArCmd('+|INT, IRET, PUSHF, POPF, CLI, STI,|  HLT, IN, OUT -> #GP -> V86Trap|VmGp d'#130'code l''instruc' +
    'tion|IF virtuel ; IVT -> F000:0100h+n|VGA et haut-parleur : r'#130'els si|  avant-plan ; PIC, P' +
    'IT : '#130'mul'#130's|TSS sans bitmap d''E/S');
  ArCmd('B|6|247|300|151|O|Plein '#130'cran ou fen'#136'tre');
  ArCmd('+|DOS plein '#130'cran : RunProgram|Fen'#136'tre DOS : RunWindowOf + PMVIOP|  (KrnSesCtl 18/19/21 : ' +
    #130'cran,|  touches, souris INT 33h)|mode graphique : VmAutoFs|  -> plein '#130'cran automatique|T' +
    'urbo Pascal 7, BGIDEMO, TPX|TESTVDM.EXE : 36 v'#130'rifications');
  ArCmd('A|B|156|104|156|112');
  ArCmd('A|R|156|239|156|247');
  ArCmd('Z|314|20|312|378|G|Services en Pascal (de Pasdows95)');
  ArCmd('B|322|40|296|82|G|BIOS|INT 10h vid'#130'o, 13h A:/image, 15h|INT 16h clavier, 1Ah horloge|INT 08h' +
    ' et 09h virtuelles|police VGA fournie par le noyau');
  ArCmd('B|322|130|296|82|N|DOS : VmInt21 (ou DOS de A:)|MCB + UMB (DOS_UMB, 5802h), PSP, SFT|EXEC 4B00h, 4B01h, 4B03h ; LFN 71h' +
    '|COMMAND.COM : VmShell (FSACCESS, LH)|INT 2Fh : XMS 4300h, DPMI 1687h');
  ArCmd('B|322|220|296|82|P|M'#130'moire '#130'tendue|XMS 3.0 (VmXms) : 16 Mo au plus|EMS 4.0 (INT 67h) : cad' +
    're E000h|INT 2Fh 4310h : entr'#130'e XMS|UMB C800h-EFFFh (XMS 10h), HMA');
  ArCmd('B|322|310|296|82|M|DPMI 0.9 (INT 31h, DpCall)|1687h ; DPMI_DOS_API : INT 21h, BIOS|clients 16 ou' +
    ' 32 bits, anneau 3|s'#130'lecteurs dans la LDT (2048)|souris INT 33h : VmInt33');
  ArCmd('A|R|306|175|322|175');
End;

{ 16. Applications : Application OS/2 32 bits }
Procedure Vue16;
Begin
  ArCmd('H|Application OS/2 32 bits : du DosExecPgm '#133' la boucle de messages');
  ArCmd('N|6|24|1');
  ArCmd('L|32|24|X|PMSHELL : objet -> RunProgram (KSes 4, 12)');
  ArCmd('N|6|51|2');
  ArCmd('L|32|51|X|DosExecPgm (DOSCALLS) -> KCreateProcessA');
  ArCmd('N|6|78|3');
  ArCmd('L|32|78|X|LoadProgram : OS2Z d'#130'compress'#130', format ?');
  ArCmd('N|6|105|4');
  ArCmd('L|32|105|X|PE (OS2PC) : base 00400000h, pile 256 Ko');
  ArCmd('N|6|132|5');
  ArCmd('L|32|132|X|LX : OS/2 2.x ou OS2PC -COS2LX ; FS = TIB');
  ArCmd('N|6|159|6');
  ArCmd('L|32|159|X|NE -> NeLoadExe ; DOS -> VDM ; ELF, Mach-O -> ELFRUN, MACHORUN');
  ArCmd('N|6|186|7');
  ArCmd('L|32|186|X|PDE 1 (4 Mo) ; PE, LX > 4 Mo : adr. physique');
  ArCmd('N|6|213|8');
  ArCmd('L|32|213|X|importations -> IAT ; DLL partag'#130'es');
  ArCmd('N|6|240|9');
  ArCmd('L|32|240|X|StartProcess -> NewTask (fil 1)');
  ArCmd('N|6|267|10');
  ArCmd('L|32|267|X|runtime OS2PC : FLDCW 1332h, tas');
  ArCmd('N|6|294|11');
  ArCmd('L|32|294|X|WinInitialize, WinCreateMsgQueue');
  ArCmd('N|6|321|12');
  ArCmd('L|32|321|X|  -> session PM ; NoPreempt (coop'#130'ratif)');
  ArCmd('N|6|348|13');
  ArCmd('L|32|348|X|WinGetMsg, WinDispatchMsg... WM_QUIT');
  ArCmd('N|6|375|14');
  ArCmd('L|32|375|X|ExitProcess : Reap lib'#138're tout');
  ArCmd('B|408|22|218|97|B|Programme PE (OS2PC)|en-t'#136'te MZ + PE i386|.text .data .idata|.edata, .re' +
    'loc (DLL, >4Mo)|runtime dans l''EXE|-COS2 : 00400000h');
  ArCmd('B|408|127|218|97|P|Processus|fen'#136'tre 00400000h '#133'|  007FFFFFh (PDE 1)|anneau 0 ; 30 ms|64 a' +
    'u plus ; parent, code|stdin/out/err h'#130'rit'#130's');
  ArCmd('B|408|232|218|82|O|Session|texte : CMD.EXE, VIO|PM : PMSHELL et les|  fen'#136'tres PM|16 sessi' +
    'ons au plus');
  ArCmd('B|408|322|218|76|K|Ex'#130'cution|EXEC_SYNC : attend|EXEC_BACKGROUND (4)|RUN= : d'#130'tach'#130);
End;

{ 17. Applications : Application OS/2 1.x }
Procedure Vue17;
Begin
  ArCmd('H|Application OS/2 1.x (NE 16 bits) : porte d''appel et API16.DLL');
  ArCmd('B|6|22|196|97|B|Programme NE|segments 16 bits dans|  la fen'#136'tre 00400000h|un s'#130'lecteur LDT' +
    '|  anneau 3 par segment|NeLoadExe');
  ArCmd('B|214|22|196|97|M|Talon d''importation|mov ax, n|call far porte:0|retf arguments|un par API' +
    ' import'#130'e');
  ArCmd('B|422|22|204|97|R|Porte d''appel LDT|type ECh, DPL 3|-> NeDispatch|  (anneau 0, 32 bits)|mo' +
    'dule et ordinal');
  ArCmd('A|K|202|70|214|70');
  ArCmd('A|K|410|70|422|70');
  ArCmd('B|6|127|620|82|N|NeDispatch');
  ArCmd('+|DOSCALLS=1 KBDCALLS=2 VIOCALLS=3 NLS=4 MSG=5 MOUCALLS=6 SESMGR=7 QUECALLS=8|noyau : DosE' +
    'xit, DosAllocSeg, DosReallocSeg, DosFreeSeg, DosCreateThread|sinon : F<module>_<ordinal>(a' +
    'rguments) dans API16.DLL, charg'#130'e '#133' la demande');
  ArCmd('+|NE de Borland Pascal (RTM) : trait'#130' comme un programme DOS (IsDosFile)');
  ArCmd('A|R|524|119|524|127');
  ArCmd('B|6|217|306|112|G|API16.DLL (00FC0000h)|49 exports : API16ARGS + 48|modules 1 '#133' 5 (une cin' +
    'quantaine)|pointeurs 16:16 -> lin'#130'aires|  (KrnTaskCtl 30)|FILESTATUS, FILEFINDBUF traduits' +
    '|appelle DOSCALLS, KBD, VIO, NLS, MSG');
  ArCmd('B|320|217|306|112|O|Retour au programme|r'#130'sultat dans AX|retf n : d'#130'pile les arguments|rep' +
    'rise en anneau 3|faute : SYS3175 comme en 32 bits|pr'#130'emption permise (CPL = 3)');
  ArCmd('A|N|159|209|159|217');
  ArCmd('B|6|337|620|61|K|Comparaison|OS/2 2.x (LX) : LxLoadExe, anneau 0, FS = TIB, importe par or' +
    'dinal ou nom|PE d''OS2PC : importations par nom ; OS/2 1.x : seul code en anneau 3');
End;

{ 18. Serveur : Pile TCP/IP }
Procedure Vue18;
Begin
  ArCmd('H|Serveur : pile TCP/IP (TCPIP32.DLL) et pilotes r'#130'seau scrut'#130's');
  ArCmd('B|6|22|380|67|B|Sockets BSD (ordinaux d''OS/2)|socket 16, bind 2, listen 9, accept 1|send 1' +
    '3, recv 10, bsdselect 32, ioctl 8|erreurs 10000 + BSD (10035, 10061)');
  ArCmd('B|6|96|380|82|G|TCP (TcpIn, TcpOutput, TcpTimers 20 ms)|MSS 1400, fen'#136'tre 16 x 1400, RTO 7' +
    '00 ms|10 '#130'tats : LISTEN, SYNRCVD, ESTAB...|listen : 16 '#133' 48 connexions filles|  (8 Ko re'#135'u' +
    's, 24 Ko envoy'#130's)');
  ArCmd('B|6|186|380|67|T|UDP, ICMP, DHCP, DNS|DHCP 68 -> 67 si IP_ADDRESS absent|HOSTS puis DNS 1' +
    ' et 2 (gethostbyname 211)|ICMP '#130'cho ; socket brut (PING)');
  ArCmd('B|6|261|380|52|Y|IPv4 et ARP|IpIn, IpSend ; pas de fragmentation|cache ARP de 64 ; boucle ' +
    'locale (127.x et soi)');
  ArCmd('B|6|321|380|77|O|NetPoll : r'#130'ception par scrutation|RawRecv -> EthIn -> IpIn|Idle = NetPol' +
    'l + DosSleep(5)|SockGc : sockets des processus morts');
  ArCmd('D|K|196|89|196|96');
  ArCmd('D|K|196|178|196|186');
  ArCmd('D|K|196|253|196|261');
  ArCmd('D|K|196|313|196|321');
  ArCmd('B|394|22|232|97|R|Choix du pilote|SET NETDRIVER= (NONE)|sinon E1000, PCNET,|  ENA, XENNET' +
    '|DosLoadModule + NETREQUEST|1 DETECT 2 SEND 3 RECV');
  ArCmd('B|394|127|232|82|K|Pilotes (sans IRQ)|E1000 : 7 Intel PCI|PCNET : AMD 1022:2000|ENA : Amaz' +
    'on Nitro|XENNET (KrnVirt 20/21)');
  ArCmd('B|394|217|232|82|N|Configuration (SET)|IP_ADDRESS/NETMASK/GATEWAY|IP_DNS, IP_DNS2, IP_DOM' +
    'AIN|HOSTNAME, IP_INTERFACE=OFF|TCPCFG : CONFIG.SYS + RENEW');
  ArCmd('B|394|307|232|91|P|Commandes et clients|IFCONFIG, IPCONFIG, PING|HOST, WGET, CURL, NET|SMB' +
    '.IFS, Outlink, MSTSC|Telegram (MTProto 2.0)');
  ArCmd('A|O|386|360|390|360|390|78|394|78');
End;

{ 19. Serveur : Services reseau }
Procedure Vue19;
Begin
  ArCmd('H|Serveur : WEBSRV, SSHSRV, RDPSRV, ZeroSMB... vus par le syst'#138'me');
  ArCmd('B|6|22|620|67|K|D'#130'marrage');
  ArCmd('+|CONFIG.SYS RUN= (8 au plus) : d'#130'tach'#130' avant PROTSHELL, non attendu|RUN=WEBSRV /SERVICE ; ' +
    'SSHSRV, DNSSRV /START /MIN ; RDPSRV /START|RUN=ZEROSMB, FTPSRV, GITSRV, GOPHSRV /START /MIN ; Aide -> Architecture');
  ArCmd('B|6|97|150|301|B|Web (WEBSRV)');
  ArCmd('+|console PM (IIS)|/SERVICE : sans|  fen'#136'tre,d'#130'tach'#130'|\SHAREMEM\WEBSRV|  '#130'tat, compteurs|' +
    '1 t'#131'che, select|48 cnx, 16 sites|ports 80 et 443|C:\WWW : CFG,|  ROOT, LOGS|temps libre|TLS, PSP int'#130'gr'#130's|' +
    'DOSCALLS, PMWIN,|  PMGPI, TCPIP32|CGI/ISAPI/Kestrel');
  ArCmd('B|162|97|150|301|O|SSH (SSHSRV)');
  { 14 lignes tiennent dans la colonne : /START /MIN est dans le cadre
    Demarrage ; SFTP v3 (demande 393) : sous-systeme de fichiers }
  ArCmd('+|fen'#136'tre PM + fil|  DosCreateThread|/PORT:n ; port 22|1 session|attend le bureau|' +
    '  (KrnSesCtl 10)|pseudo-terminal|  noyau : 25 '#133' 28|CMD.EXE ; VIO :|  KrnSesCtl 31-36|' +
    'C:\SSHSRV : CFG,|  USR AUT KEY LOG|crypto en Pascal|SFTP v3 : fichiers');
  ArCmd('B|318|97|150|301|M|Bureau '#133' distance');
  { deux commandes : une commande ArCmd n'a que 16 champs ; 17 lignes tiennent dans la colonne }
  ArCmd('+|RDPSRV : fen'#136'tre|  PM + fil|/PORT:n, 3389|'#130'cran PMWIN 1012|  tuiles 64 x 64|' +
    'plein '#130'cran :|  KrnSesCtl 41|clavier, verrous :|  KrnKbdCtl 5, 1|souris : KrnMonIo|  MOUSE$');
  ArCmd('+|lecteurs client :|  RDPDR.IFS (R:..)|presse-papiers :|  texte, fichiers|C:\RDPSRV : CFG,|  USR, PEM, LOG');
  ArCmd('B|474|97|150|301|G|Fichiers (ZeroSMB)');
  ArCmd('+|ZEROSMB : fen'#136'tre|  PM + fil|  DosCreateThread|/START attend PM|  (KrnSesCtl 10)|' +
    'ports 445 et 139|SMB 2.0.2 '#133' 3.1.1|NTLMv2, sign'#130',|  AES-CCM/GCM|16 cnx, select|partage : dossier|' +
    'aucun compte :|  aucun partage|C:\ZEROSMB : INI,|  USR, KEY, LOG');
End;

{ 20. Jeux : Architecture d'un jeu }
Procedure Vue20;
Begin
  ArCmd('H|Jeux : architecture commune d''un jeu PM (exemple : LUNAR.PAS)');
  ArCmd('B|6|22|300|67|B|D'#130'marrage|PMSHELL -> RunPm -> DosExecPgm (4)|WinInitialize, WinCreateMsgQu' +
    'eue|WinRegisterClass, WinCreateStdWindow');
  ArCmd('B|6|97|300|67|G|Menus et minuterie|WinCreateMenu (gabarit en m'#130'moire)|WinStartTimer 40 ms ' +
    '(18 jeux)|  ou 30 ms (15) ; aucune : cartes');
  ArCmd('B|6|172|300|82|P|WM_TIMER : simulation|physique, IA, collisions, score|record de la s'#130'ance' +
    ' (en m'#130'moire)|WinInvalidateRect -> WM_PAINT|/TEST : essai sans '#130'cran -> COM1');
  ArCmd('B|6|262|300|67|O|WM_PAINT : double tampon|image 8 bits en m'#130'moire|GpiDrawBits (38 jeux sur' +
    ' 58)|texte : police VGA (VioGetFont)');
  ArCmd('B|6|337|300|61|R|Sons|MDMPLAY (MDM, ordinal 101)|PCM 8 bits 11025 Hz (35 jeux)');
  ArCmd('A|K|156|89|156|97');
  ArCmd('A|K|156|164|156|172');
  ArCmd('A|K|156|254|156|262');
  ArCmd('B|320|22|306|52|B|Programme du jeu (un seul .PAS)|OS2PC -COS2 -> PE '#133' 00400000h|records, troph'#130'es : GAMERS.DLL');
  ArCmd('B|320|82|306|67|P|PMWIN + PMGPI|messages, menus, minuterie|GpiDrawBits -> mode 12h ou LFB|' +
    'VirtualBox : '#130'cran redimensionnable');
  ArCmd('B|320|157|306|67|N|MDM.DLL (MMPM/2)|MDMPLAY -> flux audio|SET AUDIODRIVER= ou d'#130'tection :|' +
    'ICHAUDIO, ESAUDIO, SBAUDIO');
  ArCmd('B|320|232|306|52|Y|Pilote : AUDIOSTRATEGY (ord. 1)|AC97 (ICH), ES1370, Sound Blaster|DMA d' +
    'e la carte son');
  ArCmd('B|320|292|306|106|K|Particularit'#130's|BATTLE : 5 langues (SET LANGUAGE)|PINBALL : 10 640 lign' +
    'es, KBDCALLS|GLTEST ; GAMEPAD : 14 jeux, WEBCAM|souris : WM_BUTTON1DOWN, MOUSEMOVE|clavier : WM' +
    '_CHAR, touches virtuelles');
  ArCmd('A|P|306|295|314|295|314|115|320|115');
  ArCmd('A|R|306|367|316|367|316|190|320|190');
  ArCmd('A|N|473|224|473|232');
End;

{ 21. Jeux : Catalogue des jeux }
Procedure Vue21;
Begin
  ArCmd('H|Jeux : les 58 programmes du dossier Jeux (racine du d'#130'p'#147't)');
  ArCmd('Z|6|20|620|196|G|NOM.PAS -> C:\NOM.EXE (objet cr'#130#130' si le fichier existe)');
  ArCmd('L|18|40|G|1942.EXE');
  ArCmd('L|18|58|G|421.EXE');
  ArCmd('L|18|76|G|747.EXE');
  ArCmd('L|18|94|G|ANAGRAM.EXE');
  ArCmd('L|18|112|R|ARRAYP.EXE');
  ArCmd('L|18|130|G|ASTEROID.EXE');
  ArCmd('L|18|148|G|BABY.EXE');
  ArCmd('L|18|166|G|BACCARAT.EXE');
  ArCmd('L|18|184|G|BACKGAM.EXE');
  ArCmd('L|18|202|G|BADUGI.EXE');
  ArCmd('L|120|40|G|BARBU.EXE');
  ArCmd('L|120|58|G|BASEBALL.EXE');
  ArCmd('L|120|76|G|BATAILLE.EXE');
  ArCmd('L|120|94|R|BATTLE.EXE');
  ArCmd('L|120|112|G|BILLARD.EXE');
  ArCmd('L|120|130|G|BINGO.EXE');
  ArCmd('L|120|148|G|BLACKJAK.EXE');
  ArCmd('L|120|166|G|BLOX.EXE');
  ArCmd('L|120|184|G|BOSTON.EXE');
  ArCmd('L|120|202|G|BREAKOUT.EXE');
  ArCmd('L|222|40|G|BUBBLE.EXE');
  ArCmd('L|222|58|G|CANNONBA.EXE');
  ArCmd('L|222|76|G|CENTIPED.EXE');
  ArCmd('L|222|94|G|CHECKERS.EXE');
  ArCmd('L|222|112|G|CRAPS.EXE');
  ArCmd('L|222|130|R|ECHECS.EXE');
  ArCmd('L|222|148|O|EXCAVAT.EXE');
  ArCmd('L|222|166|G|FREECELL.EXE');
  ArCmd('L|222|184|G|FROGGER.EXE');
  ArCmd('L|222|202|G|GOLF.EXE');
  ArCmd('L|324|40|G|HANGMAN.EXE');
  ArCmd('L|324|58|G|HANOIS.EXE');
  ArCmd('L|324|76|G|HEX2048.EXE');
  ArCmd('L|324|94|G|INVADERS.EXE');
  ArCmd('L|324|112|G|KENO.EXE');
  ArCmd('L|324|130|R|KLONDIKE.EXE');
  ArCmd('L|324|148|G|L25.EXE');
  ArCmd('L|324|166|G|LIGHTS.EXE');
  ArCmd('L|324|184|G|LODERUNN.EXE');
  ArCmd('L|324|202|G|LUNAR.EXE');
  ArCmd('L|426|40|R|MAHJONGG.EXE');
  ArCmd('L|426|58|R|MARSIEN.EXE');
  ArCmd('L|426|76|G|MISSILE.EXE');
  ArCmd('L|426|94|G|OTHELLO.EXE');
  ArCmd('L|426|112|G|PATIENCE.EXE');
  ArCmd('L|426|130|P|PINBALL.EXE');
  ArCmd('L|426|148|G|PLOMBIER.EXE');
  ArCmd('L|426|166|G|POKER.EXE');
  ArCmd('L|426|184|G|POWER4.EXE');
  ArCmd('L|426|202|G|ROULETTE.EXE');
  ArCmd('L|528|40|R|SOCCER.EXE');
  ArCmd('L|528|58|G|SOKOBAN.EXE');
  ArCmd('L|528|76|G|SUDOKU.EXE');
  ArCmd('L|528|94|G|TILEMAN.EXE');
  ArCmd('L|528|112|G|TTT.EXE');
  ArCmd('L|528|130|G|TTT3D.EXE');
  ArCmd('L|528|148|G|XIANGQI.EXE');
  ArCmd('L|528|166|G|YATHZEE.EXE');
  ArCmd('B|6|222|306|97|G|Origines|49 : prototypes du d'#130'p'#147't 7iles|  (Turbo Pascal, BGI) port'#130's sur ' +
    'PM|en rouge : originaux d''OS2-Zero|en orange : EXCAVAT (r'#138'gles DigMan)|en violet : PINBALL' +
    ' (tables, sons)');
  ArCmd('B|320|222|306|97|B|Installation|INSTALL.PAS : composant Jeux|  (+ ASTROMAN, REVES, CROSSGE' +
    'N,|  GSODOKU, MAKEMAZE, FRACTAL)|copie '#133' la racine de C:|BUILD.sh : chaque *.PAS de la rac' +
    'ine');
  ArCmd('B|6|327|620|71|K|Communs|Un seul source Pascal par jeu (OS2PC), fen'#136'tre PM avec menus et a' +
    'ide ;|24 jeux ont /TEST (essai automatique, sortie sur COM1) ; 35 ont des sons|synth'#130'tis'#130's' +
    ' (MDM.DLL) ; aucun fichier de records (record de la s'#130'ance).');
End;

{ 22. Aide : Legende }
Procedure Vue22;
Begin
  ArCmd('H|Aide : comment lire les sch'#130'mas');
  ArCmd('B|6|22|300|67|B|Bo'#140'te|bandeau : nom du composant|lignes : faits relev'#130's dans le|code sourc' +
    'e (fichier.PAS)');
  ArCmd('Z|6|97|300|60|N|Zone : un ensemble (noyau, DLL...)');
  ArCmd('L|16|120|K|cadre fin et libell'#130' de couleur');
  ArCmd('N|6|166|1');
  ArCmd('L|32|166|K|'#130'tape num'#130'rot'#130'e, dans l''ordre r'#130'el');
  ArCmd('A|B|6|200|120|200');
  ArCmd('L|130|192|K|appel, flux de donn'#130'es');
  ArCmd('D|G|6|224|120|224');
  ArCmd('L|130|216|K|'#130'change aller-retour');
  ArCmd('V|K|60|240|300');
  ArCmd('L|72|262|K|ligne de vie d''un acteur');
  ArCmd('B|6|310|300|88|K|Couleurs|rouge : noyau ; bleu : programmes|violet : PM ; sarcelle : r'#130'sea' +
    'u|olive : fichiers ; gris : config.|autres : regroupement visuel');
  ArCmd('B|320|22|306|157|N|Navigation');
  ArCmd('+|menus Noyau, DLL, Syst'#138'mes de|  fichiers, Applications, Serveur,|  Jeux, Aide|Fichier ->' +
    ' Vue d''ensemble (D'#130'but)|Pg pr'#130'c, Pg suiv : sch'#130'ma voisin|fl'#138'ches gauche et droite : idem|F' +
    'in : dernier sch'#130'ma ; F3 : quitter');
  ArCmd('+|ARCHITEC /VUE:n : ouvre la vue n');
  ArCmd('B|320|187|306|118|G|Hors de cette application|Serveur Web, Serveur SSH, Serveur|Bureau '#133 +
    ' distance et ZeroSMB ont leurs|sch'#130'mas des protocoles : menu|Aide -> Architecture de chacun|(' +
    'WEBSRV, SSHSRV, RDPSRV, ZEROSMB)');
  ArCmd('B|320|313|306|85|O|Unit'#130's|h : hexad'#130'cimal ; o : octets|Ko, Mo : 1024 octets, 1024 Ko|exp. ' +
    ': fonctions export'#130'es');
End;

{ 29. Noyau : Multiprocesseur (partie 4b de OS2KRNL.PAS, demande 398) }
Procedure Vue29;
Begin
  ArCmd('H|Noyau : multiprocesseur (SMP), jusqu'''#133' 16 processeurs');
  ArCmd('B|6|22|306|97|K|D'#130'tection (SmpDetect)|ACPI : RSDP -> RSDT/XSDT -> MADT|  (LAPIC 0, IOAPIC 1, x2APIC 9)|' +
    'sinon table MP d''Intel (_MP_, PCMP)|CONFIG.SYS : SMP=YES/PARK/NO, CPUS=n');
  ArCmd('B|6|127|306|112|B|D'#130'marrage des AP (SmpInit)|LAPIC FEE00000h (PCD), minuterie E0h|' +
    'trampoline 16 bits 9000h (SIPI 09h)|INIT, SIPI, SIPI ; 0,5 s au plus|m'#136'me GDT ; r'#130'pertoire ApIdlePd|' +
    'TSS 58h+8n, pile 16 Ko par AP');
  ArCmd('B|6|247|306|97|G|AP au repos (ApMain)|HLT ; minuterie LAPIC 100 Hz|  (calibr'#130'e sur le PIT)|' +
    'IPI F0h : rappel ; FFh : parasite|tops occup'#130's / repos : KTask 241');
  ArCmd('A|K|159|119|159|127');
  ArCmd('A|K|159|239|159|247');
  ArCmd('B|320|22|306|127|R|Migration (Preempt, SmpTryMigrate)|t'#131'che interrompue dans le programme|' +
    '  (fen'#136'tre 00400000h) ; ni LX ni VDM|AP libre : r'#130'pertoire o'#151' seules les');
  ArCmd('+|  pages du processus ont U = 1|CtxSwitch la publie apr'#138's la bascule|AP : IRETD en anneau 3 (53h, 5Bh)');
  ArCmd('B|320|157|306|112|M|Retour au BSP (ApLeave, SmpAdopt)|appel noyau ou DLL, exception ou|' +
    '  instruction privil'#130'gi'#130'e : faute|ApLeave : registres, FNSAVE -> fiche|BSP (SmpPoll) : cadre pour CtxSwitch|' +
    'instruction refaite en anneau 0');
  ArCmd('B|320|277|306|82|O|Fin et s'#150'ret'#130'|tuer : rappel par IPI F0h (200 ms)|noyau et PM : processeur 0 seul|' +
    'appels fr'#130'quents : attente 0,1 '#133' 1 s|KTask 240-243, QSV_NUMPROCESSORS');
  ArCmd('A|R|312|295|316|295|316|85|320|85');
  ArCmd('A|M|473|149|473|157');
  ArCmd('A|O|473|269|473|277');
  ArCmd('L|6|374|K|SMPTEST : processeurs, SMPTEST /CALCUL (gain), /MODE:SMP ou PARK');
End;

Const
  NVues = 29;

{ 23. Systemes de fichiers : FAT32 }
Procedure Vue23;
Begin
  ArCmd('H|FAT32.IFS : FAT12, FAT16, FAT32 et noms longs VFAT');
  ArCmd('B|6|22|306|112|B|Secteur d''amorce (MountVol)|+11 = 512, +13 sect./grappe|+14 r'#130'serv'#130 +
    's, +16 FAT, +17 racine|+24h secteurs/FAT, +2Ch racine|+30h FSInfo (grappes libres)|< 4085 FAT' +
    '12, < 65525 FAT16|types 01h 04h 06h 0Bh 0Ch 0Eh');
  ArCmd('B|6|142|306|112|R|Table FAT (FatGet, FatSet)|12, 16 ou 28 bits ; FFFFFF8h : fin|miroir da' +
    'ns toutes les FAT|FatAlloc : apr'#138's NextFree|FatFreeChain, ChainLen, CountFree|entr'#130'e 1 : ' +
    'volume ferm'#130' proprement|antem'#130'moire /CACHE:n (VolCommit)');
  ArCmd('B|6|262|306|136|G|Formatage (FS_FSCTL 8000h)|grappes : tableau de Microsoft|  (1 '#133' 64 s' +
    'ecteurs selon la taille)|32 r'#130'serv'#130's, amorce copi'#130'e en 6|FSInfo en 1 et 7, 2 FAT, rac' +
    'ine 2|moins de 65525 grappes : FAT16|8003h : code d''amorce seul|8001h : CHKDSK (grappes perd' +
    'ues)');
  ArCmd('B|320|22|306|112|Y|R'#130'pertoire VFAT (entr'#130'es 32 o)|+0 nom 8.3, +11 attributs, +12 cas' +
    'se|+14 cr'#130'ation, +18 acc'#138's, +22 '#130'criture|+20/+26 grappe, +28 taille|noms longs : entr' +
    #130'es 0Fh|  13 car. UTF-16, somme du nom court|nom court NOM~1.EXT g'#130'n'#130'r'#130);
  ArCmd('B|320|142|306|97|O|Identit'#130' des fichiers|r'#130'pertoire = sa premi'#138're grappe|fichie' +
    'r = position de l''entr'#130'e 8.3|Lookup, DirCreate, DirErase|FS_MOVE : renommer, d'#130'placer' +
    '|fichiers de 2 Go au plus (noyau)');
  ArCmd('B|320|247|306|151|N|Amor'#135'age d''une partition FAT32|MBR -> zone d''amor'#135'age -> OS2LD' +
    'R|  0:0548 = ''F'' : FAT32.IFS|ou VBR FAT32 (420 o, INT 13h 42h) :|  OS2LDR de la racine -> 2' +
    '000:0000|  0:0534 = ''FT'', +38h d'#130'but|OS2LDR suit la FAT : OS2KRNL,|  FAT32.IFS ; puis 0:' +
    '0534 = ''HD''|noyau : C: mont'#130' par FAT32.IFS');
  ArCmd('A|B|312|78|320|78');
  ArCmd('A|R|312|198|320|198');
End;

{ 24. Jeux : Jeux en ligne (APPS/GAMESRV.PAS, DLL/GAMENET.PAS) }
Procedure Vue24;
Begin
  ArCmd('H|Jeux en ligne : Serveur de jeux (GAMESRV) et GAMENET.DLL');
  ArCmd('B|6|22|196|82|B|Poste A : le jeu (BLOX)|Partie > Jouer en ligne|GnLobby(Ex) : bo'#140'te|minuterie : GnSend et|  GnNext (sans attente)');
  ArCmd('B|6|127|196|97|T|GAMENET.DLL (poste A)|DosLoadModule (jeu)|connexion : sa t'#131'che|  (PBKDF2, DosSleep 0)|puis select de 0 ms,|  file de 16 Ko');
  ArCmd('B|430|22|196|82|B|Poste B : le m'#136'me jeu|m'#136'me graine : m'#136'mes|  briques, m'#136'mes pi'#138'ces|puits de l''adversaire|  en direct (paquet S)');
  ArCmd('B|430|127|196|97|T|GAMENET.DLL (poste B)|C:\GAMENET.INI : serveur|  port, joueur, clef|  (pas le mot de passe)|GnSyncStats : envoie|  GAMERS.DLL (GmExport)');
  ArCmd('B|218|22|196|187|M|GAMESRV.EXE|fen'#136'tre PM (arbre)|+ t'#131'che du serveur|select 50 ms|tout non bloquant|32 connexions|salons de 2 '#133' 8|DATA relay'#130' tel quel|120 paquets/s/joueur|tampons 2 Ko et 8 Ko');
  ArCmd('+|RUN=GAMESRV /START /MIN|fermer = serveur arr'#136't'#130);
  ArCmd('A|B|104|104|104|127');
  ArCmd('A|B|528|104|528|127');
  ArCmd('D|T|202|175|218|175');
  ArCmd('D|T|414|175|430|175');
  ArCmd('L|6|228|K|TCP 7700 (GNP/1)');
  ArCmd('L|500|228|K|TCP 7700');
  ArCmd('B|6|247|306|151|K|Protocole GNP/1 : une partie');
  ArCmd('+|trame : type, longueur, donn'#130'es|01 HELLO -> 81 CHALLENGE (sel)|02 AUTH (preuve) -> 82 WELCOME|13 QUICK -> 91 JOINED, 92 ROOMSTATE|94 START : graine, place, noms|20 DATA -> A0 DATA (relais)|21 RESULT ; 93 PEERLEFT ; 0F BYE');
  ArCmd('B|320|247|306|82|R|Authentification (esprit SCRAM)|PBKDF2-HMAC-SHA-256 sur le poste|preuve : ClientKey xor HMAC|serveur : StoredKey, ServerKey|5 '#130'checs : adresse verrouill'#130'e');
  ArCmd('B|320|337|306|61|Y|C:\GAMESRV (ou D:\GAMESRV)|CFG, USR, KEY (secret), LOG|MATCHES.TXT, STATS\, CLEFS\*.GSK');
End;

{ 25. Applications : Programmes compresses (TOOLS/MKZEXE.PAS, partie 13f
  de KERNEL/OS2KRNL.PAS : ExeUnpack, ZxInflate, KrnTaskCtl 130 a 132) }
Procedure Vue25;
Begin
  ArCmd('H|Programmes compress'#130's : EXE > 100 Ko (format OS2Z)');
  ArCmd('B|6|22|306|97|K|Construction (KERNEL/BUILD.sh)|OS2PC produit les EXE dans $W/cd|MKZEXE /SEUIL:102400 /SAUF:SQLCMD.EXE' +
    '|deflate niveau 9 (zlib d''ANYMP4)|v'#130'rifi'#130' : inflate puis comparaison|jamais : DLL, noyau, OS2LDR, OS2BOOT');
  ArCmd('B|6|127|306|113|N|Fichier OS2Z (ex. PAINT.EXE)|4096 o en clair : talon MZ, PE/LX|1Ch ''OS2Z'', 20h taille d''origine' +
    '|24h t'#136'te, 28h zones, 2Ch nombre|30h flux, 34h longueur, 38h Adler|zones claires : .idata, .edata|flux zlib du fichier entier');
  ArCmd('B|6|248|306|113|R|Noyau : LoadProgram (partie 13f)|ReadWholeFile : fichier compress'#130 +
    '|ExeUnpack : ZxInflate en Pascal|  tables de 10 bits, puis bit '#133' bit|Adler-32 v'#130'rifi'#130'e, tampon rendu' +
    '|PE, LX, NE : chargement habituel|> 4 Mo : .reloc, adresse physique');
  ArCmd('B|320|22|306|97|B|Lecteurs d''en-t'#136'te|DosQueryAppType : 1024 o en clair|IsDosFile : MZ et PE/LX en clair' +
    '|PMSHELL, EXPLORER, NC : PM ?|  IsPmProgram -> KrnTaskCtl 130|  (.idata : zone claire)');
  ArCmd('B|320|127|306|113|G|KrnTaskCtl 130 '#133' 132|130 : lire le fichier d''origine|  t'#136'te, zones : sans d'#130'compresser' +
    '|  ailleurs : copie d'#130'compress'#130'e|  (une seule, rendue au chargement)|131 : compress'#130' ? tailles|132 : rendre la copie');
  ArCmd('B|320|248|306|113|O|Rien '#133' changer|copie : INSTALL, MIGTOOLS, XCOPY|OS2DBG : image en m'#130'moire, .MAP' +
    '|Developer Kit : DosExecPgm|  (OS2PC, PASCAL4, CSC.EXE)|274 EXE : 161,2 Mo -> 43,0 Mo|PYTHON3 : OS2-Zero seulement');
  ArCmd('A|K|158|119|158|127');
  ArCmd('A|K|158|240|158|248');
  ArCmd('A|B|472|119|472|127');
  ArCmd('A|G|312|184|320|184');
  ArCmd('L|6|374|K|MKZEXE /D rend les programmes d''origine (PYTHON3.EXE pour OS/2 Warp)');
End;

{ 26. Applications : Application Windows 3.x (APPS/WINOS2.PAS, partie
  13g de KERNEL/OS2KRNL.PAS : W16Launch, KrnTaskCtl 220 a 227) }
Procedure Vue26;
Begin
  ArCmd('H|Application Windows 3.x (NE 16 bits) : WIN-OS/2');
  ArCmd('B|6|22|196|97|B|Programme Windows|NE, syst'#138'me cible 2|segments 16 bits : LDT|anneau 3, fen'#136'tre du|  processus WINOS2.EXE');
  ArCmd('B|214|22|196|97|M|Lancement|CMD, bureau, EXPLORER|LoadProgram : NE Win|  -> W16Launch (13g)|WINOS2 [/FS] [/SEP]');
  ArCmd('B|422|22|204|97|R|Noyau : partie 13g|KrnTaskCtl 220 '#133' 227|s'#130'lecteurs, appel 16 b.|porte d''appel des API|fautes -> WINOS2.EXE');
  ArCmd('A|K|202|70|214|70');
  ArCmd('A|K|410|70|422|70');
  ArCmd('B|6|127|620|82|N|WINOS2.EXE : une session = un processus (fen'#136'tre 00400000h)');
  ArCmd('+|KERNEL USER GDI KEYBOARD SOUND SYSTEM WIN87EM COMMDLG SHELL TOOLHELP VER|LZEXPAND MMSYSTEM : fonctions Pascal 32 bits (module et ordinal)');
  ArCmd('+|t'#131'che Windows = fil ; un verrou : multit'#131'che coop'#130'ratif de Windows 3.1');
  ArCmd('A|R|524|119|524|127');
  ArCmd('B|6|217|306|112|G|Affichage|en fen'#136'tre : fen'#136'tre de PM|  image 8 bits -> GpiDrawBits|plein '#130'cran : session du noyau|  VGA 12h, KrnMouRead, KrnKbdRead|Alt+F4 rendu '#133' la session');
  ArCmd('B|320|217|306|112|O|Isolation|faute 16 bits : la t'#131'che seule|  (bo'#140'te Erreur d''application)|session = processus : PM et|  les autres sessions continuent|commune (KrnTaskCtl 227) ou /SEP');
  ArCmd('A|N|159|209|159|217');
  ArCmd('A|N|473|209|473|217');
  ArCmd('B|6|337|620|61|K|Gestionnaire de programmes (t'#131'che 0, fen'#136'tres en Pascal)|Principal, Accessoires, Jeux, Applications ; Bloc-notes, Horloge,|Calculatrice, Taquin, Gestionnaire de fichiers, Liste des t'#131'ches');
End;

{ 27. DLL : Son (MDM.DLL : melangeur, egaliseur, sons du systeme ;
  demande 174) }
Procedure Vue27;
Begin
  ArCmd('H|Son : m'#130'langeur, '#130'galiseur et sons du syst'#138'me (MDM.DLL)');
  ArCmd('B|6|22|196|97|B|Programmes|MP3PLAY, DIGAUDIO, jeux|MDMPLAY, MDMSTREAM|MDMVOLUME : volume|  du programme|MCI : waveaudio');
  ArCmd('B|214|22|196|97|M|SOUND.EXE (objet Son)|Volume, '#144'galiseur,|  Sons, Mat'#130'riel|MDMMIXER 0 '#133' 11|MDMSOUNDFILE|/VOLUME : LaunchPad');
  ArCmd('B|422|22|204|97|O|OS2.INI (PMMERGE)|MMPM2_Son :|  MELANGEUR (22 nb)|MMPM2_AlarmSounds :|  un WAV / '#130'v'#130'nement|lus au 1er appel');
  ArCmd('A|K|104|119|104|127');
  ArCmd('A|K|312|119|312|127');
  ArCmd('A|K|524|127|524|119');
  ArCmd('B|6|127|620|97|N|MDM.DLL : donn'#130'es globales (une copie pour tout le syst'#138'me)');
  ArCmd('+|PutDev, '#133' chaque trame : gain G/D = g'#130'n'#130'ral'#253' x num'#130'rique'#253' x balance x volume');
  ArCmd('+|  du programme, + son du syst'#138'me superpos'#130', '#130'galiseur, '#130'cr'#136'tage, carte');
  ArCmd('+|'#144'galiseur : 10 cloches RBJ (31 Hz '#133' 16 kHz, '#241'12 dB, Q 1,41) + pr'#130'ampli');
  ArCmd('+|  coefficients Q28, sommes sur 64 bits (EqRun) ; processeur mesur'#130' (RDTSC)');
  ArCmd('B|6|232|306|82|R|Sons du syst'#138'me (MDMSYSSOUND)|PMWIN : WinAlarm 2-4, question 5,|  fen'#136'tres 6-9 (cadres FCF_TASKLIST)|PMSHELL : d'#130'marrage 0, arr'#136't 1,|  glisser 10, d'#130'p'#147't 11, suppr. 12');
  ArCmd('B|320|232|306|82|K|H'#147'te : le bureau (MDMMIXER 11)|son seul : WM_SYSSOUND (1174h)|  -> fil de lecture de PMSHELL|un programme joue : superposition|sans carte : bip du haut-parleur');
  ArCmd('A|N|159|224|159|232');
  ArCmd('A|N|473|224|473|232');
  ArCmd('B|6|322|620|76|Y|Pilotes : AUDIOSTRATEGY (ord. 1), commande 9 MELANGEUR');
  ArCmd('+|ICHAUDIO (AC''97) : 02h g'#130'n'#130'ral, 12h CD, 10h ligne, 0Eh micro (voies 3Bh)|' +
    'SBAUDIO (SB16 30h-3Fh, SB Pro) ; ESAUDIO (AK4531) : voies 3Fh|' +
    'g'#130'n'#130'ral et num'#130'rique mis '#133' 0 dB une fois ; sources analogiques : la carte');
End;

{ 28. Applications : Application Linux (ELFRUN.PAS, partie 13h de
  KERNEL/OS2KRNL.PAS : ElfLaunch, KrnTaskCtl 133 ; demande 230) et
  application macOS (MACHORUN.PAS, MachoLaunch ; demande 240) ; un ELF
  aarch64 (Linux ARM64, Android : demandes 259, 262 et 264) va aussi a
  MACHORUN (LoadProgram : machine 183 -> MachoLaunch) }
Procedure Vue28;
Begin
  ArCmd('H|Applications Linux (ELF) et macOS (Mach-O) : ELFRUN.EXE, MACHORUN.EXE');
  ArCmd('B|6|22|196|97|B|Programme Linux, macOS|ELF x86-64, i386, arm64|  (li'#130' statiquement)|Mach-O 64 : x86-64,|  arm64, universel (fat)');
  ArCmd('B|214|22|196|97|M|Lancement|CMD, Bash, NC, EXPLORER|bureau, DosExecPgm|ELF -> Elf/MachoLaunch|CFFAEDFE -> MachoLaunch');
  ArCmd('B|422|22|204|97|R|Noyau : partie 13h|FindProgram ELFRUN.EXE|  ou MACHORUN.EXE|couche prog arguments|KrnTaskCtl 133 : isatty');
  ArCmd('A|K|202|70|214|70');
  ArCmd('A|K|410|70|422|70');
  ArCmd('B|6|127|620|97|N|ELFRUN.EXE, MACHORUN.EXE : processeurs interpr'#130't'#130's, '#130'crits en Pascal');
  ArCmd('+|x86-64 (les deux), i386 (ELFRUN), AArch64 arm64 (MACHORUN) ; SSE, x87, NEON');
  ArCmd('+|pages de 4 Ko prises '#133' la demande (table '#133' 2 niveaux), indicateurs paresseux');
  ArCmd('+|segments sous 4 Go (Mach-O PIE en 400000h) ; mmap 40000000h ; pile 8 Mo');
  ArCmd('+|MACHORUN : libSystem int'#130'gr'#130'e (cases en 7FFF0000h), liaisons dyld, fixups');
  ArCmd('A|R|524|119|524|127');
  ArCmd('B|6|232|306|113|G|Appels syst'#138'me Linux et macOS|Linux : SYSCALL, INT 80h, SVC #0|macOS : SYSCALL 2000000h+n, SVC #80|' +
    '  -> CreateFileA, ReadFile...|mmap, clock_gettime, uname, sysctl|execve -> DosExecPgm ; fork : vfork');
  ArCmd('B|320|232|306|113|O|Signaux et fin|SIGFPE, SIGSEGV : trame de Linux|macOS : "Segmentation fault: 11"|' +
    'abort -> SIGABRT ("Abort trap: 6")|code de sortie = exit, retour de main|ELF dynamique : refus, 126');
  ArCmd('A|N|159|224|159|232');
  ArCmd('A|N|473|224|473|232');
  ArCmd('L|6|374|K|/INFO, /TRACE, /TEST, /ARCH:ARM64 ; ELF aarch64 (Android) : MACHORUN');
End;

Procedure Vue(N : LongInt);
Begin
  Case N Of
    1 : Vue1;
    2 : Vue2;
    3 : Vue3;
    4 : Vue4;
    5 : Vue5;
    6 : Vue6;
    7 : Vue7;
    8 : Vue8;
    9 : Vue9;
    10 : Vue10;
    11 : Vue11;
    12 : Vue12;
    13 : Vue13;
    14 : Vue14;
    15 : Vue15;
    16 : Vue16;
    17 : Vue17;
    18 : Vue18;
    19 : Vue19;
    20 : Vue20;
    21 : Vue21;
    22 : Vue22;
    23 : Vue23;
    24 : Vue24;
    25 : Vue25;
    26 : Vue26;
    27 : Vue27;
    28 : Vue28;
    29 : Vue29;
  End;
End;

Function VueNom(N : LongInt) : String;
Begin
  VueNom := '';
  Case N Of
    1 : VueNom := 'Vue d''ensemble';
    2 : VueNom := 'Amor'#135'age';
    3 : VueNom := 'M'#130'moire et protection';
    4 : VueNom := 'T'#131'ches et sessions';
    5 : VueNom := 'Appels syst'#138'me';
    6 : VueNom := 'Pilotes et BIOS';
    7 : VueNom := 'Exceptions et SYS3175';
    8 : VueNom := 'Couches des DLL';
    9 : VueNom := 'Chargement d''un module';
    10 : VueNom := 'Presentation Manager';
    11 : VueNom := 'FAT16';
    12 : VueNom := 'HPFS';
    13 : VueNom := 'NTFS';
    14 : VueNom := 'Routeur IFS';
    15 : VueNom := 'Application DOS';
    16 : VueNom := 'Application OS/2 32 bits';
    17 : VueNom := 'Application OS/2 1.x';
    18 : VueNom := 'Pile TCP/IP';
    19 : VueNom := 'Services r'#130'seau';
    20 : VueNom := 'Architecture d''un jeu';
    21 : VueNom := 'Catalogue des jeux';
    22 : VueNom := 'L'#130'gende';
    23 : VueNom := 'FAT32';
    24 : VueNom := 'Jeux en ligne';
    25 : VueNom := 'Programmes compress'#130's';
    26 : VueNom := 'Application Windows 3.x';
    27 : VueNom := 'Son (MDM.DLL)';
    28 : VueNom := 'Applications Linux et macOS';
    29 : VueNom := 'Multiprocesseur (SMP)';
  End;
End;

Function VueMenu(N : LongInt) : String;
Begin
  VueMenu := '';
  Case N Of
    1 : VueMenu := 'Fichier';
    2 : VueMenu := 'Noyau';
    3 : VueMenu := 'Noyau';
    4 : VueMenu := 'Noyau';
    5 : VueMenu := 'Noyau';
    6 : VueMenu := 'Noyau';
    7 : VueMenu := 'Noyau';
    8 : VueMenu := 'DLL';
    9 : VueMenu := 'DLL';
    10 : VueMenu := 'DLL';
    11 : VueMenu := 'Syst'#138'mes de fichiers';
    12 : VueMenu := 'Syst'#138'mes de fichiers';
    13 : VueMenu := 'Syst'#138'mes de fichiers';
    14 : VueMenu := 'Syst'#138'mes de fichiers';
    15 : VueMenu := 'Applications';
    16 : VueMenu := 'Applications';
    17 : VueMenu := 'Applications';
    18 : VueMenu := 'Serveur';
    19 : VueMenu := 'Serveur';
    20 : VueMenu := 'Jeux';
    21 : VueMenu := 'Jeux';
    22 : VueMenu := 'Aide';
    23 : VueMenu := 'Syst'#138'mes de fichiers';
    24 : VueMenu := 'Jeux';
    25 : VueMenu := 'Applications';
    26 : VueMenu := 'Applications';
    27 : VueMenu := 'DLL';
    28 : VueMenu := 'Applications';
    29 : VueMenu := 'Noyau';
  End;
End;

{ ==================================================================== }
{ Fenetre principale                                                    }
{ ==================================================================== }

{ dessine le schema courant et la ligne d'etat dans l'image }
Procedure Render;
Var S, R : String;
Begin
  ArMode := 0;
  FillChar(Fb, SizeOf(Fb), cGris);
  Vue(Cur);
  { ligne d'etat }
  ArFill(0, ArDH, ArW, ArDH + 1, cOmbre);
  ArFill(0, ArDH + 1, ArW, ArDH + 2, cBlanc);
  S := VueMenu(Cur) + ' > ' + VueNom(Cur);
  R := IStr(Cur) + ' / ' + IStr(NVues) + '   Pg pr'#130'c, Pg suiv';
  ArText(6, ArDH + 3, Copy(S, 1, 50), cNoir);
  ArText(ArW - 6 - Length(R) * 8, ArDH + 3, R, cGrisF);
End;

Procedure Show(N : LongInt);
Var K : LongInt;
Begin
  If N < 1 Then N := NVues;
  If N > NVues Then N := 1;
  For K := 1 To NVues Do
    If K = N Then Dummy := WinSendMsg(MenuH, MM_SETITEMATTR, (cmVue + K) Or $10000, MIA_CHECKED Or (MIA_CHECKED Shl 16))
    Else Dummy := WinSendMsg(MenuH, MM_SETITEMATTR, (cmVue + K) Or $10000, MIA_CHECKED);
  Cur := N;
  Render;
  Dummy := WinInvalidateRect(MainCl, 0, 0);
End;

Procedure Paint(H : LongInt);
Var Hps : LongInt; Rc : Array[0..3] Of LongInt; P : Array[0..7] Of LongInt; Q : Array[0..1] Of LongInt;
Begin
  Hps := WinBeginPaint(H, 0, 0);
  Dummy := WinQueryWindowRect(H, LongInt(@Rc));
  PaintH := Rc[3];
  { zone cliente plus grande que l'image : fond gris }
  If (Rc[2] > ArW) Or (Rc[3] > ArH) Then
  Begin
    Dummy := GpiCreateLogColorTable(Hps, 0, 3, 0, 0, 0);
    Dummy := GpiSetColor(Hps, $CCCCCC);
    Q[0] := 0; Q[1] := 0;
    Dummy := GpiMove(Hps, LongInt(@Q));
    Q[0] := Rc[2]; Q[1] := Rc[3];
    Dummy := GpiBox(Hps, 3, LongInt(@Q), 0, 0);
  End;
  P[0] := 0; P[1] := PaintH - ArH; P[2] := ArW; P[3] := PaintH;
  P[4] := 0; P[5] := 0; P[6] := ArW; P[7] := ArH;
  Dummy := GpiDrawBits(Hps, LongInt(@Fb), LongInt(@Bmi), 4, LongInt(@P), $CC, 0);
  If FontH = 0 Then
  Begin
    { texte par GPI }
    Dummy := GpiCreateLogColorTable(Hps, 0, 3, 0, 0, 0);
    ArHps := Hps; ArMode := 1;
    Vue(Cur);
    ArMode := 0;
  End;
  Dummy := WinEndPaint(Hps);
End;

Procedure About;
Begin
  Dummy := WinMessageBox(HWND_DESKTOP, MainFr,
    Z('Architecture d''OS2-Zero' + #10#10 + IStr(NVues) + ' sch'#130'mas techniques : noyau, DLL, syst'#138'mes de fichiers,' + #10 +
      'applications DOS et OS/2, serveurs et jeux, relev'#130's dans le code source.' + #10#10 +
      'Pg pr'#130'c, Pg suiv : sch'#130'ma voisin ; D'#130'but : vue d''ensemble ; F3 : quitter.'),
    Z2('A propos d''Architecture'), 0, MB_OK Or MB_ICONINFO Or MB_MOVEABLE);
End;

Function MainProc(H, Msg, Mp1, Mp2 : LongInt) : LongInt;
Var Id, Fl, Vk : LongInt;
Begin
  MainProc := 0;
  Case Msg Of
    WM_PAINT : Paint(H);
    WM_ERASEBACKGROUND : MainProc := 0;
    WM_COMMAND :
      Begin
        Id := Mp1 And $FFFF;
        If (Id > cmVue) And (Id <= cmVue + NVues) Then Show(Id - cmVue)
        Else
          Case Id Of
            cmPrev : Show(Cur - 1);
            cmNext : Show(Cur + 1);
            cmAbout : About;
            cmQuit : Dummy := WinPostMsg(H, WM_QUIT, 0, 0);
          End;
      End;
    WM_CHAR :
      Begin
        Fl := Mp1 And $FFFF; Vk := (Mp2 Shr 16) And $FFFF;
        If ((Fl And KC_KEYUP) = 0) And ((Fl And KC_VIRTUALKEY) <> 0) And
           ((Vk = VK_PAGEUP) Or (Vk = VK_LEFT) Or (Vk = VK_PAGEDOWN) Or (Vk = VK_RIGHT) Or (Vk = VK_HOME) Or (Vk = VK_END) Or
            (Vk = VK_F3)) Then
        Begin
          If (Vk = VK_PAGEUP) Or (Vk = VK_LEFT) Then Show(Cur - 1)
          Else If (Vk = VK_PAGEDOWN) Or (Vk = VK_RIGHT) Then Show(Cur + 1)
          Else If Vk = VK_HOME Then Show(1)
          Else If Vk = VK_END Then Show(NVues)
          Else Dummy := WinPostMsg(H, WM_QUIT, 0, 0);
          MainProc := 1;
        End
        Else MainProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
      End;
    WM_CLOSE : Dummy := WinPostMsg(H, WM_QUIT, 0, 0);
  Else
    MainProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
  End;
End;

{ --- menus (gabarit de PM) --- }

Procedure PutZ(A : LongInt; S : String);
Var K : LongInt; P : PBytes;
Begin
  P := Pointer(A);
  For K := 1 To Length(S) Do P^[K - 1] := Ord(S[K]);
  P^[Length(S)] := 0;
End;

Procedure MAdd(Id : LongInt; S : String);
Begin
  If Id = 0 Then S16(@MnTpl, MnLen, MIS_SEPARATOR) Else S16(@MnTpl, MnLen, MIS_TEXT);
  S16(@MnTpl, MnLen + 2, 0);
  S16(@MnTpl, MnLen + 4, Id);
  MnLen := MnLen + 6;
  If Id <> 0 Then
  Begin
    PutZ(LongInt(@MnTpl) + MnLen, S);
    MnLen := MnLen + Length(S) + 1;
  End;
  Inc(MnCnt);
End;

Procedure MSubBegin(Id : LongInt; S : String);
Begin
  S16(@MnTpl, MnLen, MIS_TEXT Or MIS_SUBMENU);
  S16(@MnTpl, MnLen + 2, 0);
  S16(@MnTpl, MnLen + 4, Id);
  MnLen := MnLen + 6;
  PutZ(LongInt(@MnTpl) + MnLen, S);
  MnLen := MnLen + Length(S) + 1;
  MnSubOuter := MnCnt + 1;
  MnSubHdr := MnLen;
  MnLen := MnLen + 6;
  MnCnt := 0;
End;

Procedure MSubEnd;
Begin
  S16(@MnTpl, MnSubHdr, MnLen - MnSubHdr);
  S16(@MnTpl, MnSubHdr + 2, 0);
  S16(@MnTpl, MnSubHdr + 4, MnCnt);
  MnCnt := MnSubOuter;
End;

Procedure BuildMenu;
Begin
  MnLen := 6; MnCnt := 0;
  MSubBegin(300, '~Fichier');
  MAdd(cmVue + 1, '~Vue d''ensemble'#9'D'#130'but');
  MAdd(0, '');
  MAdd(cmPrev, 'Sch'#130'ma ~pr'#130'c'#130'dent	Pg pr'#130'c');
  MAdd(cmNext, 'Sch'#130'ma ~suivant	Pg suiv');
  MAdd(0, '');
  MAdd(cmQuit, '~Quitter'#9'F3');
  MSubEnd;
  MSubBegin(301, '~Noyau');
  MAdd(cmVue + 2, '~Amor'#135'age');
  MAdd(cmVue + 3, '~M'#130'moire et protection');
  MAdd(cmVue + 4, '~T'#131'ches et sessions');
  MAdd(cmVue + 5, '~Appels syst'#138'me');
  MAdd(cmVue + 6, '~Pilotes et BIOS');
  MAdd(cmVue + 7, '~Exceptions et SYS3175');
  MAdd(cmVue + 29, 'M~ultiprocesseur (SMP)');
  MSubEnd;
  MSubBegin(302, '~DLL');
  MAdd(cmVue + 8, '~Couches des DLL');
  MAdd(cmVue + 9, '~Chargement d''un module');
  MAdd(cmVue + 10, '~Presentation Manager');
  MSubEnd;
  MSubBegin(303, 'Syst'#138'mes de f~ichiers');
  MAdd(cmVue + 11, '~FAT16');
  MAdd(cmVue + 12, '~HPFS');
  MAdd(cmVue + 13, '~NTFS');
  MAdd(cmVue + 23, 'FAT~32');
  MAdd(0, '');
  MAdd(cmVue + 14, '~Routeur IFS');
  MSubEnd;
  MSubBegin(304, 'A~pplications');
  MAdd(cmVue + 15, '~Application DOS');
  MAdd(cmVue + 16, '~Application OS/2 32 bits');
  MAdd(cmVue + 17, '~Application OS/2 1.x');
  MAdd(cmVue + 26, 'Application ~Windows 3.x');
  MAdd(cmVue + 28, 'Application ~Linux (ELF) et macOS (Mach-O)');
  MAdd(0, '');
  MAdd(cmVue + 25, 'Programmes ~compress'#130's');
  MSubEnd;
  MSubBegin(305, '~Serveur');
  MAdd(cmVue + 18, '~Pile TCP/IP');
  MAdd(cmVue + 19, '~Services r'#130'seau');
  MSubEnd;
  MSubBegin(306, '~Jeux');
  MAdd(cmVue + 20, '~Architecture d''un jeu');
  MAdd(cmVue + 21, '~Catalogue des jeux');
  MAdd(cmVue + 24, 'Jeux en ~ligne (Serveur de jeux)');
  MSubEnd;
  MSubBegin(307, '~Aide');
  MAdd(cmVue + 22, '~L'#130'gende des sch'#130'mas');
  MAdd(0, '');
  MAdd(cmAbout, '~A propos d''Architecture...');
  MSubEnd;
  S16(@MnTpl, 0, MnLen); S16(@MnTpl, 2, 0); S16(@MnTpl, 4, MnCnt);
  MenuH := WinCreateMenu(MainFr, LongInt(@MnTpl));
End;

Var
  Fl, CX, CY, K, E : LongInt;
  Rc : Array[0..3] Of LongInt;
  S : String;

Begin
  Cur := 1;
  { ARCHITEC /VUE:n }
  For K := 1 To ParamCount Do
  Begin
    S := ParamStr(K);
    If (Length(S) > 5) And ((Copy(S, 1, 5) = '/VUE:') Or (Copy(S, 1, 5) = '/vue:')) Then
    Begin
      Val(Copy(S, 6, 5), Cur, E);
      If (E <> 0) Or (Cur < 1) Or (Cur > NVues) Then Cur := 1;
    End;
  End;
  InitImage;
  Hab := WinInitialize(0);
  Hmq := WinCreateMsgQueue(Hab, 0);
  Dummy := WinRegisterClass(Hab, Z('ArchitecMain'), LongInt(@MainProc), 0, 0);
  Fl := FCF_TITLEBAR Or FCF_SYSMENU Or FCF_MINBUTTON Or FCF_DLGBORDER Or FCF_TASKLIST;
  MainCl := 0;
  MainFr := WinCreateStdWindow(HWND_DESKTOP, 0, LongInt(@Fl), Z('ArchitecMain'), Z2('Architecture d''OS2-Zero'),
                               0, 0, 0, LongInt(@MainCl));
  If MainFr = 0 Then Halt(1);
  BuildMenu;
  Rc[0] := 0; Rc[1] := 0; Rc[2] := ArW; Rc[3] := ArH;
  Dummy := WinCalcFrameRect(MainFr, LongInt(@Rc), 0);
  CX := WinQuerySysValue(HWND_DESKTOP, SV_CXSCREEN); CY := WinQuerySysValue(HWND_DESKTOP, SV_CYSCREEN);
  E := CX - (Rc[2] - Rc[0]);
  If E < 0 Then E := 0;
  K := CY - (Rc[3] - Rc[1]);
  If K < 0 Then K := 0;
  Show(Cur);
  Dummy := WinSetWindowPos(MainFr, HWND_TOP, E Div 2, K Div 2, Rc[2] - Rc[0], Rc[3] - Rc[1],
                           SWP_SIZE Or SWP_MOVE Or SWP_ZORDER Or SWP_SHOW Or SWP_ACTIVATE);
  Dummy := WinSetFocus(HWND_DESKTOP, MainCl);
  While WinGetMsg(Hab, LongInt(@Qmsg), 0, 0, 0) <> 0 Do Dummy := WinDispatchMsg(Hab, LongInt(@Qmsg));
  Dummy := WinDestroyWindow(MainFr);
End.
