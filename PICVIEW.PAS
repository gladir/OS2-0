{ @author: Sylvain Maltais (support@gladir.com)
  @created: 2026
  @website(https://www.gladir.com/os2-0)
  @abstract(Target: OS2PC -COS2)
  @description: PICVIEW - Visualiseur d'images d'OS/2 (metafichiers .MET,
  images GDDM .PIF, travaux d'impression .SPL) pour Presentation Manager.
}

{ PICVIEW [unite:][chemin]nomfich [/P] [/S]

  Le Visualiseur d'images (Picture Viewer) d'OS/2 montre dans une
  fenetre de Presentation Manager trois sortes de fichiers graphiques :

   - .MET : metafichier de PMGPI.DLL (en-tete "OS20MF01", longueur, puis
     les ordres de dessin enregistres). Il est charge par
     GpiLoadMetaFile et rejoue par GpiPlayMetaFile ;
   - .PIF : image au format d'echange de GDDM (Picture Interchange
     Format : ordres GOCA, nombres de 16 bits octet fort en premier,
     texte en EBCDIC). PicIchg de PMPIC.DLL (PIC_PIFTOMET) le convertit
     en un metafichier temporaire (repertoire de TEMP ou TMP, sinon C:\),
     aussitot charge puis supprime ;
   - .SPL : fichier d'un travail du spouleur (PMSPL.DLL). Un travail
     PM_Q_STD est un metafichier "OS20MF01" : il est montre comme un
     .MET. Un travail PM_Q_RAW (donnees brutes de l'imprimante) n'est
     pas une image : message d'erreur.
  Un fichier d'une autre extension est reconnu par son en-tete (un
  metafichier commence par "OS20MF01") ; sinon PICVIEW dit que le format
  est inconnu. Un fichier absent donne aussi une boite de message.

  Affichage : la zone client est grise (CLR_PALEGRAY) ; la page de
  l'image est blanche. L'etendue de l'image est mesuree une fois au
  chargement : le metafichier est rejoue dans un espace de presentation
  en memoire (DevOpenDC OD_MEMORY, bitmap de 1600 x 1200 en 1 bit par
  point) avec le controle DCTL_BOUNDARY ; GpiQueryBoundaryData donne le
  rectangle dessine (par defaut 0,0 - 639,479). Au dessin (WM_PAINT),
  la matrice de vue par defaut de l'espace de la fenetre
  (GpiSetDefaultViewMatrix : echelle en virgule fixe 16.16 et
  translation en points) place l'image :
   - Affichage -> Ajuster a la fenetre (choix initial) : la meme echelle
     en X et en Y (proportions gardees, au plus 4 fois), image centree ;
   - Affichage -> Taille reelle : un point de l'image = un point de
     l'ecran ; une image plus petite que la fenetre est centree, une
     image plus grande montre son coin superieur gauche et se deplace
     avec les fleches (Origine : retour au coin).
  La matrice est remise a l'identite avant WinEndPaint. Il n'y a pas de
  calcul en virgule flottante (aucune exception x87 possible).

  Menus (mnemoniques ~) :
    Fichier   : Ouvrir... (Ctrl+O, boite Ouvrir de PM, masque
                *.MET;*.PIF;*.SPL), Enregistrer sous... (metafichier
                .MET : copie de l'image par GpiCopyMetaFile puis
                GpiSaveMetaFile ; un .PIF est ainsi converti en .MET),
                Imprimer (Ctrl+P, PicPrint vers PRN), Quitter.
    Affichage : Taille reelle, Ajuster a la fenetre (coche).
    Aide      : A propos du Visualiseur d'images.
  Il n'y a pas de menu Edition : le presse-papiers de PMWIN ne connait
  que le texte (CF_TEXT), pas les metafichiers.

  Options :
    /P  imprime le fichier sans ouvrir de fenetre (PicPrint de PMPIC.DLL,
        type PIP_MF 1 pour un metafichier ou un travail PM_Q_STD, PIP_PIF
        2 pour un PIF ; sortie PRN, page de 640 x 480 points). Une
        erreur est signalee par une boite de message (code de sortie 1).
    /S  remet la fenetre a sa position et a sa taille de depart, sans
        lire celle qui est gardee dans OS2.INI.
  Exemples : MAISON.PIF, GRAPHE.PIF et FORMES.PIF (IMAGE\PICVIEW du
  depot) ; installes dans C:\PICVIEW, ils sont montres par la boite
  Ouvrir tant qu'aucune image n'est chargee.
  La position et la taille de la fenetre sont gardees a la fermeture
  dans le profil de l'utilisateur (OS2.INI, application PICVIEW, cle
  POS : "x y largeur hauteur"), sauf si la fenetre est reduite ou
  agrandie.

  Limites : pas de barres de defilement en taille reelle (les fleches
  deplacent l'image) ; le texte des images suit la police de PM (8 x 16)
  et ne change pas de taille avec l'echelle ; un PIF ne peut contenir que
  les lettres non accentuees de la page de codes EBCDIC 037. }

Program PicView;

{$R-,S-,I-}

Const
  WM_CREATE = $0001; WM_SIZE = $0007; WM_COMMAND = $0020; WM_PAINT = $0023;
  WM_CLOSE = $0029; WM_QUIT = $002A; WM_CONTROL = $0030; WM_INITMENU = $0033;
  WM_BUTTON1DOWN = $0071; WM_CHAR = $007A;
  FCF_TITLEBAR = 1; FCF_SYSMENU = 2; FCF_SIZEBORDER = 8; FCF_MINBUTTON = $10; FCF_MAXBUTTON = $20;
  FCF_DLGBORDER = $200; FCF_TASKLIST = $800;
  HWND_DESKTOP = 1; HWND_TOP = 3;
  SWP_SIZE = 1; SWP_MOVE = 2; SWP_ZORDER = 4; SWP_SHOW = 8; SWP_ACTIVATE = $80;
  SWP_MINIMIZE = $400; SWP_MAXIMIZE = $800;
  SV_CXSCREEN = 20; SV_CYSCREEN = 21;
  WS_VISIBLE = $80000000; WS_TABSTOP = $00020000;
  WC_BUTTON = $FFFF0003; WC_STATIC = $FFFF0005; WC_ENTRYFIELD = $FFFF0006; WC_LISTBOX = $FFFF0007;
  BS_PUSHBUTTON = 0; BS_DEFAULT = $0400;
  SS_TEXT = 1; DT_VCENTER = $0400;
  ES_AUTOSCROLL = 4; ES_MARGIN = 8;
  EM_SETTEXTLIMIT = $0143; EM_SETSEL = $0142;
  LM_INSERTITEM = $0161; LM_QUERYSELECTION = $0165; LM_DELETEALL = $016E;
  LN_SELECT = 1; LN_ENTER = 5;
  MM_SETITEMATTR = $0192;
  MIS_TEXT = 1; MIS_SEPARATOR = 4; MIS_SUBMENU = $10;
  MIA_CHECKED = $2000; MIA_DISABLED = $4000;
  MB_OK = 0; MB_YESNO = 4; MB_ERROR = $40; MB_WARNING = $20; MB_INFORMATION = $30; MB_ICONQUESTION = $10;
  MB_MOVEABLE = $4000;
  MBID_YES = 6;
  KC_CHAR = 1; KC_VIRTUALKEY = 2; KC_CTRL = $10; KC_ALT = $20; KC_KEYUP = $40;
  VK_NEWLINE = $08; VK_ESC = $0F; VK_HOME = $14;
  VK_LEFT = $15; VK_UP = $16; VK_RIGHT = $17; VK_DOWN = $18; VK_ENTER = $1E;
  CLR_WHITE = -2; CLR_BLACK = -1; CLR_PALEGRAY = 15;
  { PMGPI / PMPIC }
  OD_MEMORY = 8;
  PU_PELS = 8; GPIA_ASSOC = $4000;
  DCTL_BOUNDARY = 3;
  PIP_MF = 1; PIP_PIF = 2; PIC_PIFTOMET = 0;
  { sortes de fichiers }
  PK_NONE = 0; PK_MET = 1; PK_PIF = 2; PK_SPL = 3;
  { menus }
  idFile = 100; idOpen = 101; idSaveAs = 102; idPrint = 103; idExit = 104;
  idView = 110; idReal = 111; idFit = 112;
  idHelpM = 130; idAbout = 131;
  { boites de dialogue }
  ID_OK = 1; ID_CANCEL = 2; ID_EF = 20; ID_LIST = 21;
  BndW = 1600; BndH = 1200;
  PanStep = 32;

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
Function WinInvalidateRect(H, P, Inc : LongInt) : LongInt; External 'PMWIN';
Function WinQueryWindowRect(H, P : LongInt) : LongInt; External 'PMWIN';
Function WinSetWindowPos(H, HB, X, Y, Cx, Cy, Fl : LongInt) : LongInt; External 'PMWIN';
Function WinQueryWindowPos(H, P : LongInt) : LongInt; External 'PMWIN';
Function WinSetWindowText(H, P : LongInt) : LongInt; External 'PMWIN';
Function WinQueryWindowText(H, Cch, P : LongInt) : LongInt; External 'PMWIN';
Function WinMessageBox(HPar, HOwn, PText, PCap, Id, Fl : LongInt) : LongInt; External 'PMWIN';
Function WinSendMsg(H, Msg, Mp1, Mp2 : LongInt) : LongInt; External 'PMWIN';
Function WinPostMsg(H, Msg, Mp1, Mp2 : LongInt) : LongInt; External 'PMWIN';
Function WinCreateMenu(HPar, P : LongInt) : LongInt; External 'PMWIN';
Function WinQuerySysValue(HD, Ix : LongInt) : LongInt; External 'PMWIN';
Function WinSetFocus(HD, H : LongInt) : LongInt; External 'PMWIN';
Function WinSetActiveWindow(HD, H : LongInt) : LongInt; External 'PMWIN';
Function WinEnableWindow(H, En : LongInt) : LongInt; External 'PMWIN';
Function WinCalcFrameRect(H, P, FClient : LongInt) : LongInt; External 'PMWIN';
Function WinSetPresParam(H, Id, Cb, P : LongInt) : LongInt; External 'PMWIN';
Function DevOpenDC(Hab, T, PTok, N, PDop, Hc : LongInt) : LongInt; External 'PMGPI';
Function DevCloseDC(H : LongInt) : LongInt; External 'PMGPI';
Function GpiCreatePS(Hab, Hdc, PSz, Fl : LongInt) : LongInt; External 'PMGPI';
Function GpiDestroyPS(H : LongInt) : LongInt; External 'PMGPI';
Function GpiAssociate(H, Hdc : LongInt) : LongInt; External 'PMGPI';
Function GpiCreateBitmap(Hps, PHdr, Fl, PInit, Pbmi : LongInt) : LongInt; External 'PMGPI';
Function GpiSetBitmap(Hps, Hbm : LongInt) : LongInt; External 'PMGPI';
Function GpiDeleteBitmap(Hbm : LongInt) : LongInt; External 'PMGPI';
Function GpiSetDrawControl(Hps, C, V : LongInt) : LongInt; External 'PMGPI';
Function GpiResetBoundaryData(Hps : LongInt) : LongInt; External 'PMGPI';
Function GpiQueryBoundaryData(Hps, P : LongInt) : LongInt; External 'PMGPI';
Function GpiLoadMetaFile(Hab, PName : LongInt) : LongInt; External 'PMGPI';
Function GpiPlayMetaFile(Hps, Hm, N1, POpt, PSeg, N2, PDesc : LongInt) : LongInt; External 'PMGPI';
Function GpiDeleteMetaFile(Hm : LongInt) : LongInt; External 'PMGPI';
Function GpiCopyMetaFile(Hm : LongInt) : LongInt; External 'PMGPI';
Function GpiSaveMetaFile(Hm, PName : LongInt) : LongInt; External 'PMGPI';
Function GpiSetDefaultViewMatrix(Hps, N, P, Opt : LongInt) : LongInt; External 'PMGPI';
Function PicPrint(Hab, PName, Typ, PPrm : LongInt) : LongInt; External 'PMPIC';
Function PicIchg(Hab, P1, P2, Typ : LongInt) : LongInt; External 'PMPIC';
Function PrfQueryProfileString(H, A, K, Df, B, M : LongInt) : LongInt; External 'PMMERGE';
Function PrfWriteProfileString(H, A, K, D : LongInt) : LongInt; External 'PMMERGE';
Function DosScanEnv(PName, PPValue : LongInt) : LongInt; External 'DOSCALLS';
Function DosOpen(PName, PHf, PAct, Cb, Attr, Fl, Mode, PEa : LongInt) : LongInt; External 'DOSCALLS';
Function DosRead(H, B, Cb, PA : LongInt) : LongInt; External 'DOSCALLS';
Function DosClose(H : LongInt) : LongInt; External 'DOSCALLS';
Function DosDelete(PName : LongInt) : LongInt; External 'DOSCALLS';
Function DosFindFirst(PSpec, PHDir, Attr, PBuf, CbBuf, PCount, Level : LongInt) : LongInt; External 'DOSCALLS';
Function DosFindNext(HDir, PBuf, CbBuf, PCount : LongInt) : LongInt; External 'DOSCALLS';
Function DosFindClose(HDir : LongInt) : LongInt; External 'DOSCALLS';
Function DosQueryCurrentDisk(PDisk, PLogical : LongInt) : LongInt; External 'DOSCALLS';
Function DosQueryCurrentDir(Disk, PBuf, PLen : LongInt) : LongInt; External 'DOSCALLS';

Type
  PByte = ^Byte;

Var
  Hab, Hmq, Frame, Client, MenuHw, Dummy : LongInt;
  NameZ, NameZ2 : Array[0..511] Of Byte;
  MenuT : Array[0..1023] Of Byte;
  MenuLen : LongInt;
  Qmsg : Array[0..7] Of LongInt;
  { image courante : metafichier Hmf (0 : aucune), fichier CurPath de la
    sorte CurKind, etendue ExtX1..ExtY2 (points, bornes comprises) }
  Hmf, CurKind : LongInt;
  CurPath : String;
  ExtX1, ExtY1, ExtX2, ExtY2 : LongInt;
  FitMode : Boolean;
  PanX, PanY : LongInt;
  CliW, CliH : LongInt;
  { boites de dialogue }
  DlgEnd : LongInt;
  DlgFr, DlgCl, DlgEf, DlgLb, DlgDl : LongInt;
  FdDir, FdMask, FdRes : String;
  FdN : LongInt;
  FdItem : Array[0..399] Of String[64];
  FindBuf : Array[0..4095] Of Byte;

{ ------------------------------------------------------- utilitaires }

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

Procedure WrW(A, V : LongInt);
Begin
  WrB(A, V And 255);
  WrB(A + 1, (V Shr 8) And 255);
End;

Procedure PutZ(A : LongInt; S : String);
Var K : LongInt;
Begin
  For K := 1 To Length(S) Do WrB(A + K - 1, Ord(S[K]));
  WrB(A + Length(S), 0);
End;

Function GetZ(A : LongInt) : String;
Var S : String; C : LongInt;
Begin
  S := '';
  If A <> 0 Then
  Begin
    C := RdB(A);
    While (C <> 0) And (Length(S) < 250) Do
    Begin
      S := S + Chr(C);
      Inc(A);
      C := RdB(A);
    End;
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

Function MinL(A, B : LongInt) : LongInt;
Begin
  If A < B Then MinL := A Else MinL := B;
End;

Function MaxL(A, B : LongInt) : LongInt;
Begin
  If A > B Then MaxL := A Else MaxL := B;
End;

Function UpStr(S : String) : String;
Var K : LongInt;
Begin
  For K := 1 To Length(S) Do
    If (S[K] >= 'a') And (S[K] <= 'z') Then S[K] := Chr(Ord(S[K]) - 32);
  UpStr := S;
End;

Function IStr(N : LongInt) : String;
Var S : String;
Begin
  Str(N, S);
  IStr := S;
End;

Function GetEnvS(N : String) : String;
Var P : LongInt;
Begin
  P := 0;
  If DosScanEnv(Z(N), LongInt(@P)) = 0 Then GetEnvS := GetZ(P) Else GetEnvS := '';
End;

Function AppName : String;
Begin
  AppName := 'Visualiseur d''images';
End;

Function BaseName(S : String) : String;
Var K : LongInt;
Begin
  K := Length(S);
  While (K > 0) And (S[K] <> '\') And (S[K] <> ':') Do Dec(K);
  BaseName := Copy(S, K + 1, 255);
End;

Function DirOf(S : String) : String;
Var K : LongInt;
Begin
  K := Length(S);
  While (K > 0) And (S[K] <> '\') Do Dec(K);
  DirOf := Copy(S, 1, K);
End;

{ extension en majuscules sans le point ('' s'il n'y en a pas) }
Function ExtOf(S : String) : String;
Var K : LongInt;
Begin
  S := BaseName(S);
  K := Length(S);
  While (K > 0) And (S[K] <> '.') Do Dec(K);
  If K = 0 Then ExtOf := '' Else ExtOf := UpStr(Copy(S, K + 1, 255));
End;

Function NoExt(S : String) : String;
Var K : LongInt;
Begin
  K := Length(S);
  While (K > 0) And (S[K] <> '.') And (S[K] <> '\') Do Dec(K);
  If (K > 0) And (S[K] = '.') Then NoExt := Copy(S, 1, K - 1) Else NoExt := S;
End;

{ boite de message ; | separe les lignes }
Function MsgBox(T : String; Fl : LongInt) : LongInt;
Var I : LongInt;
Begin
  For I := 1 To Length(T) Do If T[I] = '|' Then T[I] := Chr(10);
  MsgBox := WinMessageBox(HWND_DESKTOP, Frame, Z(T), Z2(AppName), 0, Fl Or MB_MOVEABLE);
End;

{ repertoire courant (X:\...\) }
Function CurDir : String;
Var D, Lg, N : LongInt; B : Array[0..259] Of Byte; S : String;
Begin
  D := 0; Lg := 0;
  Dummy := DosQueryCurrentDisk(LongInt(@D), LongInt(@Lg));
  If (D < 1) Or (D > 26) Then D := 3;
  N := 250; B[0] := 0;
  Dummy := DosQueryCurrentDir(0, LongInt(@B), LongInt(@N));
  S := Chr(Ord('A') + D - 1) + ':\' + GetZ(LongInt(@B));
  If S[Length(S)] <> '\' Then S := S + '\';
  CurDir := S;
End;

{ nom complet d'un nom donne sur la ligne de commande ou dans une boite }
Function FullName(S : String) : String;
Begin
  If S = '' Then
  Begin
    FullName := '';
    Exit;
  End;
  If (Length(S) >= 2) And (S[2] = ':') Then
  Begin
    If (Length(S) = 2) Or (S[3] <> '\') Then
    Begin
      If UpStr(Copy(S, 1, 1)) = Copy(CurDir, 1, 1) Then S := CurDir + Copy(S, 3, 255)
      Else S := Copy(S, 1, 2) + '\' + Copy(S, 3, 255);
    End;
  End
  Else If S[1] = '\' Then S := Copy(CurDir, 1, 2) + S
  Else S := CurDir + S;
  FullName := S;
End;

{ les 8 premiers octets d'un fichier ; False s'il ne s'ouvre pas }
Function ReadHead(Path : String; Var Hd : String) : Boolean;
Var H, A, Got : LongInt; B : Array[0..15] Of Byte; K : LongInt;
Begin
  ReadHead := False;
  Hd := '';
  H := 0; A := 0;
  If DosOpen(Z(Path), LongInt(@H), LongInt(@A), 0, 0, 1, $40, 0) <> 0 Then Exit;
  Got := 0;
  If DosRead(H, LongInt(@B), 8, LongInt(@Got)) <> 0 Then Got := 0;
  Dummy := DosClose(H);
  For K := 0 To Got - 1 Do Hd := Hd + Chr(B[K]);
  ReadHead := True;
End;

Function FileExists(Path : String) : Boolean;
Var Hd : String;
Begin
  FileExists := ReadHead(Path, Hd);
End;

{ repertoire des fichiers temporaires (avec \ final) }
Function TempDir : String;
Var S : String;
Begin
  S := GetEnvS('TEMP');
  If S = '' Then S := GetEnvS('TMP');
  If S = '' Then S := 'C:\';
  If S[Length(S)] <> '\' Then S := S + '\';
  TempDir := S;
End;

{ ----------------------------------------------------- les fichiers }

{ sorte du fichier d'apres l'extension puis l'en-tete ; Err : message
  si le fichier n'est pas montrable (PK_NONE) }
Function KindOf(Path : String; Var Err : String) : LongInt;
Var Hd, E : String; Mf : Boolean;
Begin
  KindOf := PK_NONE;
  Err := '';
  If Not ReadHead(Path, Hd) Then
  Begin
    Err := 'Fichier introuvable :|' + Path;
    Exit;
  End;
  Mf := Hd = 'OS20MF01';
  E := ExtOf(Path);
  If E = 'PIF' Then
  Begin
    If Mf Then KindOf := PK_MET Else KindOf := PK_PIF;
  End
  Else If E = 'SPL' Then
  Begin
    If Mf Then KindOf := PK_SPL
    Else Err := 'Ce travail d''impression n''est pas un m'#130'tafichier|(travail PM_Q_RAW) :|' + Path;
  End
  Else If E = 'MET' Then
  Begin
    If Mf Then KindOf := PK_MET
    Else Err := 'M'#130'tafichier non valide :|' + Path;
  End
  Else If Mf Then KindOf := PK_MET
  Else Err := 'Format d''image inconnu :|' + Path + '||Formats reconnus : .MET, .PIF, .SPL';
End;

{ metafichier d'un fichier (0 : erreur, message dans Err) }
Function LoadHmf(Path : String; Kind : LongInt; Var Err : String) : LongInt;
Var M : LongInt; T : String;
Begin
  LoadHmf := 0;
  Err := '';
  If Kind = PK_PIF Then
  Begin
    T := TempDir + 'PICVW$$$.MET';
    PutZ(LongInt(@NameZ2), T);
    If PicIchg(Hab, Z(Path), LongInt(@NameZ2), PIC_PIFTOMET) = 0 Then
    Begin
      { repertoire temporaire impossible a ecrire : essai sur C:\ }
      T := 'C:\PICVW$$$.MET';
      PutZ(LongInt(@NameZ2), T);
      If PicIchg(Hab, Z(Path), LongInt(@NameZ2), PIC_PIFTOMET) = 0 Then
      Begin
        Err := 'Impossible de convertir l''image PIF :|' + Path;
        Exit;
      End;
    End;
    M := GpiLoadMetaFile(Hab, Z(T));
    Dummy := DosDelete(Z(T));
  End
  Else M := GpiLoadMetaFile(Hab, Z(Path));
  If M = 0 Then Err := 'Impossible de charger l''image :|' + Path;
  LoadHmf := M;
End;

{ etendue dessinee par le metafichier M : rejeu dans une bitmap en
  memoire avec DCTL_BOUNDARY }
Procedure Measure(M : LongInt);
Var Hdc, Hps, Hbm, K : LongInt; Hdr : Array[0..3] Of LongInt; Rc : Array[0..3] Of LongInt; Ok : Boolean;
Begin
  ExtX1 := 0; ExtY1 := 0; ExtX2 := 639; ExtY2 := 479;
  Ok := False;
  Hdc := DevOpenDC(Hab, OD_MEMORY, Z('*'), 0, 0, 0);
  If Hdc = 0 Then Exit;
  Hps := GpiCreatePS(Hab, Hdc, 0, PU_PELS Or GPIA_ASSOC);
  If Hps <> 0 Then
  Begin
    Hdr[0] := 16; Hdr[1] := BndW; Hdr[2] := BndH; Hdr[3] := 1 Or (1 Shl 16);
    Hbm := GpiCreateBitmap(Hps, LongInt(@Hdr), 0, 0, 0);
    If (Hbm <> 0) And (Hbm <> -1) Then
    Begin
      If GpiSetBitmap(Hps, Hbm) <> -1 Then
      Begin
        Dummy := GpiSetDrawControl(Hps, DCTL_BOUNDARY, 1);
        Dummy := GpiResetBoundaryData(Hps);
        Dummy := GpiPlayMetaFile(Hps, M, 0, 0, 0, 0, 0);
        For K := 0 To 3 Do Rc[K] := 0;
        If GpiQueryBoundaryData(Hps, LongInt(@Rc)) <> 0 Then
          If (Rc[2] >= Rc[0]) And (Rc[3] >= Rc[1]) Then
          Begin
            ExtX1 := Rc[0]; ExtY1 := Rc[1]; ExtX2 := Rc[2]; ExtY2 := Rc[3];
            Ok := True;
          End;
        Dummy := GpiSetDrawControl(Hps, DCTL_BOUNDARY, 0);
        Dummy := GpiSetBitmap(Hps, 0);
      End;
      Dummy := GpiDeleteBitmap(Hbm);
    End;
    Dummy := GpiAssociate(Hps, 0);
    Dummy := GpiDestroyPS(Hps);
  End;
  Dummy := DevCloseDC(Hdc);
  { image vide ou plus petite qu'un point : page de 640 x 480 }
  If Not Ok Then
  Begin
    ExtX1 := 0; ExtY1 := 0; ExtX2 := 639; ExtY2 := 479;
  End;
End;

Procedure SetTitle;
Begin
  If Hmf = 0 Then Dummy := WinSetWindowText(Frame, Z(AppName))
  Else Dummy := WinSetWindowText(Frame, Z(AppName + ' - ' + BaseName(CurPath)));
End;

Procedure Redraw;
Begin
  Dummy := WinInvalidateRect(Client, 0, 0);
End;

{ ouvrir un fichier dans la fenetre ; l'image courante reste en cas
  d'erreur }
Procedure OpenPicture(Path : String);
Var Kind, M : LongInt; Err : String;
Begin
  If Path = '' Then Exit;
  Kind := KindOf(Path, Err);
  If Kind = PK_NONE Then
  Begin
    Dummy := MsgBox(Err, MB_OK Or MB_ERROR);
    Exit;
  End;
  M := LoadHmf(Path, Kind, Err);
  If M = 0 Then
  Begin
    Dummy := MsgBox(Err, MB_OK Or MB_ERROR);
    Exit;
  End;
  If Hmf <> 0 Then Dummy := GpiDeleteMetaFile(Hmf);
  Hmf := M;
  CurPath := Path; CurKind := Kind;
  Measure(Hmf);
  PanX := 0; PanY := 0;
  SetTitle;
  Redraw;
End;

{ ------------------------------------------- boites de dialogue de PM }

Function DlgOpen(Cls, Title : String; W, H : LongInt) : Boolean;
Var Fl, X, Y : LongInt; Rc : Array[0..3] Of LongInt;
Begin
  Fl := FCF_TITLEBAR Or FCF_SYSMENU Or FCF_DLGBORDER;
  DlgCl := 0;
  DlgFr := WinCreateStdWindow(HWND_DESKTOP, 0, LongInt(@Fl), Z(Cls), Z2(Title), 0, 0, 0, LongInt(@DlgCl));
  DlgOpen := DlgFr <> 0;
  If DlgFr = 0 Then Exit;
  Rc[0] := 0; Rc[1] := 0; Rc[2] := W; Rc[3] := H;
  Dummy := WinCalcFrameRect(DlgFr, LongInt(@Rc), 0);
  W := Rc[2] - Rc[0]; H := Rc[3] - Rc[1];
  X := MaxL(0, (WinQuerySysValue(HWND_DESKTOP, SV_CXSCREEN) - W) Div 2);
  Y := MaxL(0, (WinQuerySysValue(HWND_DESKTOP, SV_CYSCREEN) - H) Div 2);
  Dummy := WinSetWindowPos(DlgFr, HWND_TOP, X, Y, W, H, SWP_SIZE Or SWP_MOVE Or SWP_ZORDER Or SWP_SHOW Or SWP_ACTIVATE);
End;

Function DlgRun(Focus : LongInt) : LongInt;
Begin
  Dummy := WinEnableWindow(Frame, 0);
  Dummy := WinSetActiveWindow(HWND_DESKTOP, DlgFr);
  If Focus <> 0 Then Dummy := WinSetFocus(HWND_DESKTOP, Focus);
  DlgEnd := 0;
  While DlgEnd = 0 Do
    If WinGetMsg(Hab, LongInt(@Qmsg), 0, 0, 0) = 0 Then DlgEnd := ID_CANCEL
    Else Dummy := WinDispatchMsg(Hab, LongInt(@Qmsg));
  DlgRun := DlgEnd;
End;

Procedure DlgClose;
Begin
  Dummy := WinEnableWindow(Frame, 1);
  Dummy := WinSetActiveWindow(HWND_DESKTOP, Frame);
  Dummy := WinSetFocus(HWND_DESKTOP, Client);
  Dummy := WinDestroyWindow(DlgFr);
  DlgFr := 0;
End;

Function Ctl(Cls, Txt : LongInt; Style, X, Y, W, H, Id : LongInt) : LongInt;
Begin
  Ctl := WinCreateWindow(DlgCl, Cls, Txt, Style Or WS_VISIBLE, X, Y, W, H, DlgCl, HWND_TOP, Id, 0, 0);
End;

Procedure Gray(H : LongInt);
Var C : LongInt;
Begin
  C := CLR_PALEGRAY;
  Dummy := WinSetPresParam(H, 4, 4, LongInt(@C));
End;

Function CtlText(H : LongInt) : String;
Var N : LongInt; B : Array[0..259] Of Byte; S : String;
Begin
  N := WinQueryWindowText(H, 250, LongInt(@B));
  S := '';
  While (Length(S) < N) And (B[Length(S)] <> 0) Do S := S + Chr(B[Length(S)]);
  CtlText := S;
End;

{ touches communes : Entree = OK, Echap = Annuler }
Function DlgKey(H, Msg, Mp1, Mp2 : LongInt) : LongInt;
Var Fl, Vk : LongInt;
Begin
  Fl := Lo16(Mp1); Vk := Hi16(Mp2);
  DlgKey := 1;
  If ((Fl And KC_KEYUP) = 0) And ((Fl And KC_VIRTUALKEY) <> 0) And ((Vk = VK_ENTER) Or (Vk = VK_NEWLINE)) Then
    Dummy := WinPostMsg(H, WM_COMMAND, ID_OK, 0)
  Else If ((Fl And KC_KEYUP) = 0) And ((Fl And KC_VIRTUALKEY) <> 0) And (Vk = VK_ESC) Then DlgEnd := ID_CANCEL
  Else DlgKey := WinDefWindowProc(H, Msg, Mp1, Mp2);
End;

Procedure DlgPaint(H : LongInt);
Var Hps : LongInt; Rc : Array[0..3] Of LongInt;
Begin
  Hps := WinBeginPaint(H, 0, 0);
  Dummy := WinQueryWindowRect(H, LongInt(@Rc));
  Dummy := WinFillRect(Hps, LongInt(@Rc), CLR_PALEGRAY);
  Dummy := WinEndPaint(Hps);
End;

{ --- Ouvrir et Enregistrer sous --- }

Function FdMatch1(N, M : String) : Boolean;
Var I, J, SI, SJ : LongInt;
Begin
  I := 1; J := 1; SI := 0; SJ := 0;
  While I <= Length(N) Do
  Begin
    If (J <= Length(M)) And ((M[J] = '?') Or (M[J] = N[I])) Then Begin Inc(I); Inc(J); End
    Else If (J <= Length(M)) And (M[J] = '*') Then Begin SJ := J; SI := I; Inc(J); End
    Else If SJ > 0 Then Begin J := SJ + 1; Inc(SI); I := SI; End
    Else Begin FdMatch1 := False; Exit; End;
  End;
  While (J <= Length(M)) And (M[J] = '*') Do Inc(J);
  FdMatch1 := J > Length(M);
End;

{ masque de plusieurs motifs separes par ; }
Function FdMatch(N, M : String) : Boolean;
Var K : LongInt; P : String;
Begin
  FdMatch := False;
  N := UpStr(N); M := UpStr(M) + ';';
  P := '';
  For K := 1 To Length(M) Do
    If M[K] = ';' Then
    Begin
      If (P <> '') And FdMatch1(N, P) Then
      Begin
        FdMatch := True;
        Exit;
      End;
      P := '';
    End
    Else P := P + M[K];
End;

Procedure FdAdd(S : String);
Begin
  If FdN > 399 Then Exit;
  FdItem[FdN] := S; Inc(FdN);
  Dummy := WinSendMsg(DlgLb, LM_INSERTITEM, -1, Z(S));
End;

{ repertoires puis fichiers du masque }
Procedure FdFill;
Var H, N, Rc, Off, A, K, Pass : LongInt; S : String;
Begin
  Dummy := WinSendMsg(DlgLb, LM_DELETEALL, 0, 0);
  FdN := 0;
  If Length(FdDir) > 3 Then FdAdd('[..]');
  For Pass := 1 To 2 Do
  Begin
    H := -1; N := 1;
    Rc := DosFindFirst(Z(FdDir + '*.*'), LongInt(@H), $37, LongInt(@FindBuf), SizeOf(FindBuf), LongInt(@N), 1);
    While (Rc = 0) And (N > 0) Do
    Begin
      Off := 0;
      While N > 0 Do
      Begin
        A := RdB(LongInt(@FindBuf) + Off + 24);
        S := '';
        For K := 0 To RdB(LongInt(@FindBuf) + Off + 28) - 1 Do S := S + Chr(RdB(LongInt(@FindBuf) + Off + 29 + K));
        If (S <> '.') And (S <> '..') Then
        Begin
          If Pass = 1 Then
          Begin
            If (A And $10) <> 0 Then FdAdd('[' + S + ']');
          End
          Else If ((A And $10) = 0) And ((FdMask = '*.*') Or FdMatch(S, FdMask)) Then FdAdd(S);
        End;
        Dec(N);
        K := RdB(LongInt(@FindBuf) + Off) Or (RdB(LongInt(@FindBuf) + Off + 1) Shl 8);
        If K = 0 Then N := 0 Else Off := Off + K;
      End;
      N := 1;
      Rc := DosFindNext(H, LongInt(@FindBuf), SizeOf(FindBuf), LongInt(@N));
    End;
    If H <> -1 Then Dummy := DosFindClose(H);
  End;
  Dummy := WinSetWindowText(DlgDl, Z(FdDir + FdMask));
End;

Procedure FdEnter(D : String);
Var K : LongInt;
Begin
  If D = '..' Then
  Begin
    K := Length(FdDir) - 1;
    While (K > 0) And (FdDir[K] <> '\') Do Dec(K);
    If K > 0 Then FdDir := Copy(FdDir, 1, K);
  End
  Else FdDir := FdDir + D + '\';
  FdFill;
End;

{ choix du nom S (champ ou liste) : True si la boite est finie }
Function FdChoose(S : String) : Boolean;
Var H, N, A : LongInt;
Begin
  FdChoose := False;
  While (S <> '') And (S[1] = ' ') Do Delete(S, 1, 1);
  While (S <> '') And (S[Length(S)] = ' ') Do Delete(S, Length(S), 1);
  If S = '' Then Exit;
  If (S[1] = '[') And (S[Length(S)] = ']') Then
  Begin
    FdEnter(Copy(S, 2, Length(S) - 2));
    Exit;
  End;
  If (Pos('*', S) > 0) Or (Pos('?', S) > 0) Then
  Begin
    FdMask := S; FdFill;
    Exit;
  End;
  If (Length(S) = 2) And (S[2] = ':') Then S := S + '\';
  If (Pos(':', S) = 0) And (S[1] <> '\') Then S := FdDir + S
  Else If S[1] = '\' Then S := Copy(FdDir, 1, 2) + S;
  If S[Length(S)] = '\' Then
  Begin
    FdDir := S; FdFill;
    Exit;
  End;
  { repertoire existant : on y entre }
  H := -1; N := 1;
  If DosFindFirst(Z(S), LongInt(@H), $37, LongInt(@FindBuf), SizeOf(FindBuf), LongInt(@N), 1) = 0 Then
  Begin
    A := RdB(LongInt(@FindBuf) + 24);
    Dummy := DosFindClose(H);
    If (A And $10) <> 0 Then
    Begin
      FdDir := S + '\'; FdFill;
      Exit;
    End;
  End;
  FdRes := S;
  FdChoose := True;
End;

Function FileProc(H, Msg, Mp1, Mp2 : LongInt) : LongInt;
Var I : LongInt;
Begin
  FileProc := 0;
  Case Msg Of
    WM_PAINT : DlgPaint(H);
    WM_CONTROL :
      If Lo16(Mp1) = ID_LIST Then
      Begin
        I := WinSendMsg(DlgLb, LM_QUERYSELECTION, -1, 0);
        If (I >= 0) And (I < FdN) Then
        Begin
          If Hi16(Mp1) = LN_ENTER Then
          Begin
            If FdChoose(FdItem[I]) Then DlgEnd := ID_OK;
          End
          Else If Hi16(Mp1) = LN_SELECT Then
            If FdItem[I][1] <> '[' Then Dummy := WinSetWindowText(DlgEf, Z(FdItem[I]));
        End;
      End;
    WM_COMMAND :
      If Lo16(Mp1) = ID_OK Then
      Begin
        If FdChoose(CtlText(DlgEf)) Then DlgEnd := ID_OK;
      End
      Else If Lo16(Mp1) = ID_CANCEL Then DlgEnd := ID_CANCEL;
    WM_CHAR : FileProc := DlgKey(H, Msg, Mp1, Mp2);
    WM_CLOSE : DlgEnd := ID_CANCEL;
  Else
    FileProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
  End;
End;

{ boite Ouvrir (Save False) ou Enregistrer sous ; Name : nom propose,
  recoit le nom complet choisi }
Function FileDialog(Save : Boolean; Mask : String; Var Name : String) : Boolean;
Var W, H, C : LongInt; S, Title : String;
Begin
  FileDialog := False;
  W := 440; H := 330;
  If Save Then Title := 'Enregistrer sous' Else Title := 'Ouvrir';
  If Not DlgOpen('PVFILE', Title, W, H) Then Exit;
  C := Ctl(WC_STATIC, Z('Nom du fichier :'), SS_TEXT Or DT_VCENTER, 10, H - 28, W - 20, 20, 10);
  Gray(C);
  DlgEf := Ctl(WC_ENTRYFIELD, 0, WS_TABSTOP Or ES_AUTOSCROLL Or ES_MARGIN, 10, H - 52, W - 20, 20, ID_EF);
  Dummy := WinSendMsg(DlgEf, EM_SETTEXTLIMIT, 250, 0);
  C := Ctl(WC_STATIC, Z('R'#130'pertoire :'), SS_TEXT Or DT_VCENTER, 10, H - 78, 100, 20, 11);
  Gray(C);
  DlgDl := Ctl(WC_STATIC, 0, SS_TEXT Or DT_VCENTER, 110, H - 78, W - 120, 20, 12);
  Gray(DlgDl);
  DlgLb := Ctl(WC_LISTBOX, 0, WS_TABSTOP, 10, 44, W - 20, H - 44 - 86, ID_LIST);
  If Save Then S := 'Enregistrer' Else S := 'Ouvrir';
  Dummy := Ctl(WC_BUTTON, Z(S), WS_TABSTOP Or BS_PUSHBUTTON Or BS_DEFAULT, W - 208, 8, 96, 26, ID_OK);
  Dummy := Ctl(WC_BUTTON, Z('Annuler'), WS_TABSTOP Or BS_PUSHBUTTON, W - 104, 8, 96, 26, ID_CANCEL);
  FdMask := Mask;
  FdDir := DirOf(Name);
  If FdDir = '' Then FdDir := CurDir;
  S := BaseName(Name);
  FdFill;
  Dummy := WinSetWindowText(DlgEf, Z(S));
  Dummy := WinSendMsg(DlgEf, EM_SETSEL, Length(S) Shl 16, 0);
  FdRes := '';
  If DlgRun(DlgEf) = ID_OK Then
  Begin
    Name := FdRes;
    FileDialog := True;
  End;
  DlgClose;
End;

{ ------------------------------------------------------- commandes }

{ repertoire existant ? }
Function DirExists(D : String) : Boolean;
Var H, N, A : LongInt;
Begin
  DirExists := False;
  H := -1; N := 1;
  If DosFindFirst(Z(D), LongInt(@H), $37, LongInt(@FindBuf), SizeOf(FindBuf), LongInt(@N), 1) = 0 Then
  Begin
    A := RdB(LongInt(@FindBuf) + 24);
    Dummy := DosFindClose(H);
    DirExists := (A And $10) <> 0;
  End;
End;

{ sans image : la boite Ouvrir montre les exemples (C:\PICVIEW) s'ils
  sont installes, sinon le repertoire courant }
Procedure DoOpen;
Var S : String;
Begin
  If CurPath <> '' Then S := DirOf(CurPath)
  Else If DirExists('C:\PICVIEW') Then S := 'C:\PICVIEW\'
  Else S := CurDir;
  If FileDialog(False, '*.MET;*.PIF;*.SPL', S) Then OpenPicture(S);
End;

Procedure DoSaveAs;
Var S : String; C : LongInt;
Begin
  If Hmf = 0 Then Exit;
  S := NoExt(CurPath) + '.MET';
  If Not FileDialog(True, '*.MET', S) Then Exit;
  If ExtOf(S) = '' Then S := S + '.MET';
  If UpStr(S) = UpStr(CurPath) Then
  Begin
    If CurKind = PK_MET Then Exit;
    Dummy := MsgBox('Le fichier d''origine ne peut pas '#136'tre remplac'#130' :|' + S, MB_OK Or MB_WARNING);
    Exit;
  End;
  If FileExists(S) Then
    If MsgBox('Le fichier existe d'#130'j'#133' :|' + S + '||Voulez-vous le remplacer ?', MB_YESNO Or MB_ICONQUESTION) <> MBID_YES Then
      Exit;
  C := GpiCopyMetaFile(Hmf);
  If (C = 0) Or (GpiSaveMetaFile(C, Z(S)) = 0) Then
  Begin
    If C <> 0 Then Dummy := GpiDeleteMetaFile(C);
    Dummy := MsgBox('Impossible d''enregistrer le m'#130'tafichier :|' + S, MB_OK Or MB_ERROR);
  End;
End;

{ impression du fichier Path de la sorte Kind ; True si elle a reussi }
Function PrintFile(Path : String; Kind : LongInt) : Boolean;
Var T : LongInt;
Begin
  If Kind = PK_PIF Then T := PIP_PIF Else T := PIP_MF;
  PutZ(LongInt(@NameZ2), '');
  PrintFile := PicPrint(Hab, Z(Path), T, LongInt(@NameZ2)) <> 0;
End;

Procedure DoPrint;
Begin
  If Hmf = 0 Then Exit;
  If PrintFile(CurPath, CurKind) Then
    Dummy := MsgBox('L''image a '#130't'#130' envoy'#130'e '#133' l''imprimante (PRN).', MB_OK Or MB_INFORMATION)
  Else
    Dummy := MsgBox('Impossible d''imprimer l''image :|' + CurPath, MB_OK Or MB_ERROR);
End;

Procedure About;
Begin
  Dummy := WinMessageBox(HWND_DESKTOP, Frame,
    Z(AppName + Chr(10) + 'OS2-Zero (Presentation Manager)' + Chr(10) + Chr(10) +
      'M'#130'tafichiers (.MET), images GDDM (.PIF)' + Chr(10) +
      'et travaux d''impression (.SPL)' + Chr(10) + Chr(10) + 'Copyright (C) 2026 Gladir.com'),
    Z2('A propos du Visualiseur d''images'), 0, MB_OK Or MB_INFORMATION Or MB_MOVEABLE);
End;

{ ------------------------------------------------------------- menus }

Procedure MB(V : LongInt);
Begin
  MenuT[MenuLen] := V And 255;
  Inc(MenuLen);
End;

Procedure MW(V : LongInt);
Begin
  MB(V And 255); MB((V Shr 8) And 255);
End;

Function MenuOpen : LongInt;
Begin
  MenuOpen := MenuLen;
  MW(0); MW(0); MW(0);
End;

Procedure MenuClose(H, Count : LongInt);
Begin
  WrW(LongInt(@MenuT) + H, MenuLen - H);
  WrW(LongInt(@MenuT) + H + 4, Count);
End;

Procedure MItem(Style, Attr, Id : LongInt; S : String);
Var K : LongInt;
Begin
  MW(Style); MW(Attr); MW(Id);
  If (Style And MIS_SEPARATOR) = 0 Then
  Begin
    For K := 1 To Length(S) Do MB(Ord(S[K]));
    MB(0);
  End;
End;

Procedure BuildMenu;
Var H0, H1 : LongInt;
Begin
  MenuLen := 0;
  H0 := MenuOpen;
  MItem(MIS_TEXT Or MIS_SUBMENU, 0, idFile, '~Fichier');
  H1 := MenuOpen;
  MItem(MIS_TEXT, 0, idOpen, '~Ouvrir...' + Chr(9) + 'Ctrl+O');
  MItem(MIS_TEXT, 0, idSaveAs, 'Enregistrer ~sous...');
  MItem(MIS_SEPARATOR, 0, 0, '');
  MItem(MIS_TEXT, 0, idPrint, '~Imprimer' + Chr(9) + 'Ctrl+P');
  MItem(MIS_SEPARATOR, 0, 0, '');
  MItem(MIS_TEXT, 0, idExit, '~Quitter');
  MenuClose(H1, 6);
  MItem(MIS_TEXT Or MIS_SUBMENU, 0, idView, '~Affichage');
  H1 := MenuOpen;
  MItem(MIS_TEXT, 0, idReal, '~Taille r'#130'elle');
  MItem(MIS_TEXT, MIA_CHECKED, idFit, '~Ajuster '#133' la fen'#136'tre');
  MenuClose(H1, 2);
  MItem(MIS_TEXT Or MIS_SUBMENU, 0, idHelpM, 'A~ide');
  H1 := MenuOpen;
  MItem(MIS_TEXT, 0, idAbout, '~A propos du Visualiseur d''images...');
  MenuClose(H1, 1);
  MenuClose(H0, 3);
  MenuHw := WinCreateMenu(Frame, LongInt(@MenuT));
End;

Procedure MenuAttr(Id, Attr : LongInt; On : Boolean);
Var V : LongInt;
Begin
  If On Then V := Attr Else V := 0;
  Dummy := WinSendMsg(MenuHw, MM_SETITEMATTR, Id Or $10000, Attr Or (V Shl 16));
End;

Procedure SetFit(F : Boolean);
Begin
  FitMode := F;
  PanX := 0; PanY := 0;
  MenuAttr(idFit, MIA_CHECKED, F);
  MenuAttr(idReal, MIA_CHECKED, Not F);
  Redraw;
End;

Procedure Command(Id : LongInt);
Begin
  Case Id Of
    idOpen : DoOpen;
    idSaveAs : DoSaveAs;
    idPrint : DoPrint;
    idExit : Dummy := WinPostMsg(Client, WM_CLOSE, 0, 0);
    idReal : SetFit(False);
    idFit : SetFit(True);
    idAbout : About;
  End;
End;

{ ---------------------------------------------------------- dessin }

{ echelle (16.16) et translation (points) de l'image dans la fenetre }
Procedure Placement(Var S, Tx, Ty : LongInt);
Var W, H, AvW, AvH, Sx, Sy : LongInt;
Begin
  W := ExtX2 - ExtX1 + 1; H := ExtY2 - ExtY1 + 1;
  If W < 1 Then W := 1;
  If H < 1 Then H := 1;
  If FitMode Then
  Begin
    AvW := MaxL(1, CliW - 16); AvH := MaxL(1, CliH - 16);
    Sx := (AvW * 65536) Div W; Sy := (AvH * 65536) Div H;
    S := MinL(Sx, Sy);
    If S > 4 * 65536 Then S := 4 * 65536;
    If S < 1 Then S := 1;
    Tx := (CliW - (W * S) Div 65536) Div 2 - (ExtX1 * S) Div 65536;
    Ty := (CliH - (H * S) Div 65536) Div 2 - (ExtY1 * S) Div 65536;
  End
  Else
  Begin
    S := 65536;
    If W <= CliW Then Tx := (CliW - W) Div 2 - ExtX1
    Else Tx := -ExtX1 - PanX;
    If H <= CliH Then Ty := (CliH - H) Div 2 - ExtY1
    Else Ty := CliH - (ExtY2 + 1) + PanY;
  End;
End;

{ deplacement en taille reelle (bornes) }
Procedure ClampPan;
Var W, H : LongInt;
Begin
  W := ExtX2 - ExtX1 + 1; H := ExtY2 - ExtY1 + 1;
  PanX := MinL(PanX, MaxL(0, W - CliW)); PanY := MinL(PanY, MaxL(0, H - CliH));
  If PanX < 0 Then PanX := 0;
  If PanY < 0 Then PanY := 0;
End;

Procedure Paint(H : LongInt);
Var Hps, S, Tx, Ty, K : LongInt; Rc : Array[0..3] Of LongInt; M : Array[0..8] Of LongInt;
Begin
  Hps := WinBeginPaint(H, 0, 0);
  Dummy := WinQueryWindowRect(H, LongInt(@Rc));
  If Hmf = 0 Then Dummy := WinFillRect(Hps, LongInt(@Rc), CLR_WHITE)
  Else
  Begin
    Dummy := WinFillRect(Hps, LongInt(@Rc), CLR_PALEGRAY);
    Placement(S, Tx, Ty);
    { page blanche sous l'image }
    Rc[0] := Tx + (ExtX1 * S) Div 65536; Rc[1] := Ty + (ExtY1 * S) Div 65536;
    Rc[2] := Tx + ((ExtX2 + 1) * S) Div 65536; Rc[3] := Ty + ((ExtY2 + 1) * S) Div 65536;
    Dummy := WinFillRect(Hps, LongInt(@Rc), CLR_WHITE);
    For K := 0 To 8 Do M[K] := 0;
    M[0] := S; M[4] := S; M[6] := Tx; M[7] := Ty; M[8] := 1;
    Dummy := GpiSetDefaultViewMatrix(Hps, 9, LongInt(@M), 0);
    Dummy := GpiPlayMetaFile(Hps, Hmf, 0, 0, 0, 0, 0);
    { matrice identite : l'espace de presentation de la fenetre est
      rendu tel quel }
    M[0] := 65536; M[4] := 65536; M[6] := 0; M[7] := 0; M[8] := 1;
    Dummy := GpiSetDefaultViewMatrix(Hps, 9, LongInt(@M), 0);
  End;
  Dummy := WinEndPaint(Hps);
End;

Procedure DoKey(Fl, Ch, Vk : LongInt);
Var OX, OY : LongInt;
Begin
  If (Fl And KC_CTRL) <> 0 Then
  Begin
    If (Ch = 15) Or (Ch = Ord('o')) Or (Ch = Ord('O')) Then DoOpen
    Else If (Ch = 16) Or (Ch = Ord('p')) Or (Ch = Ord('P')) Then DoPrint;
    Exit;
  End;
  If ((Fl And KC_VIRTUALKEY) = 0) Or FitMode Or (Hmf = 0) Then Exit;
  OX := PanX; OY := PanY;
  Case Vk Of
    VK_LEFT : PanX := PanX - PanStep;
    VK_RIGHT : PanX := PanX + PanStep;
    VK_UP : PanY := PanY - PanStep;
    VK_DOWN : PanY := PanY + PanStep;
    VK_HOME : Begin PanX := 0; PanY := 0; End;
  End;
  ClampPan;
  If (OX <> PanX) Or (OY <> PanY) Then Redraw;
End;

{ ------------------------------------------- position dans OS2.INI }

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

{ "x y cx cy" -> 4 nombres ; False si la valeur n'est pas complete }
Function ParsePos(S : String; Var X, Y, W, H : LongInt) : Boolean;
Var V : Array[0..3] Of LongInt; N, K : LongInt; Neg, Got : Boolean;
Begin
  ParsePos := False;
  N := 0; S := S + ' ';
  V[0] := 0; Neg := False; Got := False;
  For K := 1 To Length(S) Do
  Begin
    If (S[K] >= '0') And (S[K] <= '9') Then
    Begin
      If N > 3 Then Exit;
      V[N] := V[N] * 10 + Ord(S[K]) - 48;
      Got := True;
    End
    Else If (S[K] = '-') And Not Got Then Neg := True
    Else If S[K] = ' ' Then
    Begin
      If Got Then
      Begin
        If Neg Then V[N] := -V[N];
        Inc(N);
        If N <= 3 Then V[N] := 0;
        Neg := False; Got := False;
      End;
    End
    Else Exit;
  End;
  If N <> 4 Then Exit;
  X := V[0]; Y := V[1]; W := V[2]; H := V[3];
  ParsePos := True;
End;

Procedure SavePos;
Var Swp : Array[0..8] Of LongInt;
Begin
  If WinQueryWindowPos(Frame, LongInt(@Swp)) = 0 Then Exit;
  If (Swp[0] And (SWP_MINIMIZE Or SWP_MAXIMIZE)) <> 0 Then Exit;
  PrfPut('PICVIEW', 'POS', IStr(Swp[4]) + ' ' + IStr(Swp[3]) + ' ' + IStr(Swp[2]) + ' ' + IStr(Swp[1]));
End;

{ ------------------------------------------------------ zone client }

Function ClientProc(H, Msg, Mp1, Mp2 : LongInt) : LongInt;
Var Rc : Array[0..3] Of LongInt;
Begin
  ClientProc := 0;
  Case Msg Of
    WM_PAINT : Paint(H);
    WM_SIZE :
    Begin
      Dummy := WinQueryWindowRect(H, LongInt(@Rc));
      CliW := MaxL(1, Rc[2]); CliH := MaxL(1, Rc[3]);
      ClampPan;
      Redraw;
    End;
    WM_BUTTON1DOWN :
    Begin
      Dummy := WinSetFocus(HWND_DESKTOP, H);
      ClientProc := 1;
    End;
    WM_CHAR :
    Begin
      If (Lo16(Mp1) And KC_KEYUP) = 0 Then
      Begin
        If (Lo16(Mp1) And KC_ALT) <> 0 Then
        Begin
          ClientProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
          Exit;
        End;
        DoKey(Lo16(Mp1), Lo16(Mp2) And 255, Hi16(Mp2));
      End;
      ClientProc := 1;
    End;
    WM_INITMENU :
      If Lo16(Mp1) = idFile Then
      Begin
        MenuAttr(idSaveAs, MIA_DISABLED, Hmf = 0);
        MenuAttr(idPrint, MIA_DISABLED, Hmf = 0);
      End;
    WM_COMMAND : Command(Lo16(Mp1));
    WM_CLOSE :
    Begin
      SavePos;
      Dummy := WinPostMsg(H, WM_QUIT, 0, 0);
    End;
  Else
    ClientProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
  End;
End;

{ ------------------------------------------------ programme principal }

Var
  Fl, Sw, Sh, X, Y, W, H, I, Kind, Rc : LongInt;
  Arg, P, Err : String;
  OptPrint, OptReset : Boolean;

BEGIN
  Hmf := 0; CurKind := PK_NONE; CurPath := '';
  FitMode := True; PanX := 0; PanY := 0;
  DlgFr := 0; Frame := 0; Client := 0;
  CliW := 520; CliH := 360;
  ExtX1 := 0; ExtY1 := 0; ExtX2 := 639; ExtY2 := 479;
  { ligne de commande : nom (eventuellement entre guillemets) et options }
  Arg := ''; OptPrint := False; OptReset := False;
  For I := 1 To ParamCount Do
  Begin
    P := ParamStr(I);
    If UpStr(P) = '/P' Then OptPrint := True
    Else If UpStr(P) = '/S' Then OptReset := True
    Else
    Begin
      If Arg <> '' Then Arg := Arg + ' ';
      Arg := Arg + P;
    End;
  End;
  If (Length(Arg) >= 2) And (Arg[1] = '"') And (Arg[Length(Arg)] = '"') Then Arg := Copy(Arg, 2, Length(Arg) - 2);
  Arg := FullName(Arg);
  Hab := WinInitialize(0);
  Hmq := WinCreateMsgQueue(Hab, 0);
  { /P : impression sans fenetre }
  If OptPrint Then
  Begin
    Rc := 0;
    If Arg = '' Then
    Begin
      Dummy := MsgBox('Syntaxe : PICVIEW [unit'#130':][chemin]nomfich [/P] [/S]', MB_OK Or MB_ERROR);
      Rc := 1;
    End
    Else
    Begin
      Kind := KindOf(Arg, Err);
      If Kind = PK_NONE Then
      Begin
        Dummy := MsgBox(Err, MB_OK Or MB_ERROR);
        Rc := 1;
      End
      Else If Not PrintFile(Arg, Kind) Then
      Begin
        Dummy := MsgBox('Impossible d''imprimer l''image :|' + Arg, MB_OK Or MB_ERROR);
        Rc := 1;
      End;
    End;
    Halt(Rc);
  End;
  Dummy := WinRegisterClass(Hab, Z('OS2PICVIEW'), LongInt(@ClientProc), 0, 0);
  Dummy := WinRegisterClass(Hab, Z('PVFILE'), LongInt(@FileProc), 0, 0);
  Fl := FCF_TITLEBAR Or FCF_SYSMENU Or FCF_SIZEBORDER Or FCF_MINBUTTON Or FCF_MAXBUTTON Or FCF_TASKLIST;
  Client := 0;
  Frame := WinCreateStdWindow(HWND_DESKTOP, 0, LongInt(@Fl), Z('OS2PICVIEW'), Z2(AppName), 0, 0, 0,
                              LongInt(@Client));
  BuildMenu;
  Sw := WinQuerySysValue(HWND_DESKTOP, SV_CXSCREEN); Sh := WinQuerySysValue(HWND_DESKTOP, SV_CYSCREEN);
  W := MinL(560, Sw); H := MinL(440, Sh);
  X := (Sw - W) Div 2; Y := MaxL(0, (Sh - H) Div 2);
  { position gardee (sauf /S) : elle doit rester sur l'ecran }
  If Not OptReset Then
    If ParsePos(PrfGet('PICVIEW', 'POS'), I, Rc, Fl, Kind) Then
      If (Fl >= 160) And (Kind >= 120) And (Fl <= Sw) And (Kind <= Sh) And (I > -Fl + 40) And (I < Sw - 40) And
         (Rc >= 0) And (Rc < Sh - 40) Then
      Begin
        X := I; Y := Rc; W := Fl; H := Kind;
      End;
  Dummy := WinSetWindowPos(Frame, HWND_TOP, X, Y, W, H, SWP_SIZE Or SWP_MOVE Or SWP_ZORDER Or SWP_SHOW Or SWP_ACTIVATE);
  Dummy := WinSetActiveWindow(HWND_DESKTOP, Frame);
  Dummy := WinSetFocus(HWND_DESKTOP, Client);
  If Arg <> '' Then OpenPicture(Arg);
  While WinGetMsg(Hab, LongInt(@Qmsg), 0, 0, 0) <> 0 Do Dummy := WinDispatchMsg(Hab, LongInt(@Qmsg));
  If Hmf <> 0 Then Dummy := GpiDeleteMetaFile(Hmf);
  Dummy := WinDestroyWindow(Frame);
END.
