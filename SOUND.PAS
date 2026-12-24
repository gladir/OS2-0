{ @author: Sylvain Maltais (support@gladir.com)
  @created: 2026
  @website(https://www.gladir.com/os2-0)
  @abstract(Target: OS2PC -COS2)
  @description: SOUND - objet Son du dossier Configuration du systeme :
                volume, egaliseur, sons du systeme et carte son (comme
                l'objet Son de Warp 3 et le Controle du volume et la
                Configuration multimedia de MMPM/2).
}

Program SOUND;

{$R-,S-,I-}

{ Compilation : OS2PC SOUND.PAS   (produit SOUND.EXE)

  Objet "Son" du dossier Configuration du systeme (demande 174). Sous
  OS/2 Warp, le son se regle dans trois objets : Son (les sons associes
  aux evenements du systeme), Controle du volume et Configuration
  multimedia (MMPM/2 : carte, melangeur). Ce programme les reunit dans un
  carnet a reliure a la Warp 3 (reliure a spirale a gauche, onglets a
  droite, "Volume - Page 1 sur 1" en bas), de quatre pages :

  Volume
    Volume general (0 a 100), balance (gauche - droite), case "Couper le
    son", et les volumes par source : son numerique (tout ce que joue
    MDM.DLL : Audio numerique, Lecteur MP3, Video, TV, jeux, emulateurs,
    sons du systeme), synthe (MIDI / FM), CD audio, entree ligne, micro
    (ecoute). Le son numerique est regle par MDM.DLL (volume logiciel,
    loi en carre : 50 = -12 dB) ; les sources analogiques par le
    melangeur de la carte (commande 9 MELANGEUR des pilotes ICHAUDIO,
    SBAUDIO, ESAUDIO) : une source que la carte n'a pas est grisee.
  Egaliseur
    Case "Activer l'egaliseur", preamplification et dix bandes (31 Hz a
    16 kHz, -12 a +12 dB, curseurs verticaux), preReglages (Plat, Rock,
    Pop, Jazz, Classique, Voix, Graves +, Aigus +) ; la part du
    processeur prise par l'egaliseur est mesuree par MDM.DLL (RDTSC) et
    affichee.
  Sons
    Case "Activer les sons du systeme", liste des evenements (demarrage
    et arret du systeme, avertissement, information, erreur, question,
    ouverture, fermeture, reduction et agrandissement d'une fenetre,
    debut d'un glisser, depot, suppression) avec leur fichier WAV ;
    boutons Ecouter, Parcourir... (choix d'un .WAV), Aucun, Par defaut ;
    volume des sons du systeme. Les sons sont joues par MDM.DLL
    (MDMSYSSOUND) la ou l'evenement se produit : PMWIN.DLL (WinAlarm,
    WinMessageBox, fenetres), PMSHELL.EXE (demarrage, arret, depot,
    suppression).
  Materiel
    Carte detectee et pilote (MDMAUDIOINFO), possibilites, voies du
    melangeur de la carte, AUDIODRIVER, AUDIOLEAD (avance des flux),
    format de la carte pendant le son d'essai (MDMCARDFORMAT), etages de
    l'egaliseur ; boutons "Son d'essai" (accord de trois notes produit
    par le programme) et "Detecter a nouveau" (MDMDETECT). Sans carte, un
    message clair dit pourquoi (raison de chaque pilote) et quoi faire.

  Les reglages sont ceux de MDM.DLL (MDMMIXER), dont les donnees sont
  globales : ils valent pour tout le systeme, programmes deja lances
  compris, des que le curseur bouge ; ils sont ecrits dans OS2.INI
  (application MMPM2_Son) une seconde apres le dernier changement et a la
  fermeture, et relus par MDM.DLL a son premier appel (au demarrage).
  Annuler rend les valeurs de l'ouverture du carnet ; Par defaut celles
  d'origine.

  Clavier : Tab et Maj+Tab passent d'un controle a l'autre ; sur un
  curseur, fleches (1 cran), Ctrl+fleches (10 crans, 3 dB), Debut et
  Fin ; Pg.Suiv. et Pg.Prec. (seules ou avec Ctrl ou Alt) changent de
  page, quel que soit le controle qui a le focus (demande 188) ; un clic
  sur un onglet aussi ;
  Alt + lettre soulignee : controle ; F1 : aide ; Echap : fermer.

  Parametres (demande 189 : /? et reglages depuis la ligne de commande) :
    /?       aide des parametres (dans la fenetre de commandes, et dans
             une boite de message pour un lancement sans console) ;
    reglages, sans ouvrir de fenetre (tapes dans l'ordre ; chacun est
    applique tout de suite par MDM.DLL et ecrit dans OS2.INI, puis
    l'etat est affiche) :
      /GENERAL:n   (ou /VOL:n) volume general, 0 a 100
      /BALANCE:n   0 = gauche, 50 = centre, 100 = droite
      /MUET:OUI|NON  couper ou rendre le son (aussi /MUET seul)
      /NUMERIQUE:n /SYNTHE:n /CD:n /LIGNE:n /MICRO:n  volume d'une source
      /EGALISEUR:OUI|NON  activer l'egaliseur
      /PREAMPLI:n  preamplification, -12 a +12 dB
      /EQ:b1,b2,...,b10   les dix bandes (31 Hz a 16 kHz), -12 a +12 dB
      /BANDE:f:n   une bande : f = 31, 62, 125, 250, 500, 1k, 2k, 4k,
                   8k ou 16k (aussi 1 a 10), n de -12 a +12 dB
      /PREREGLAGE:nom  Plat, Rock, Pop, Jazz, Classique, Voix, Graves+,
                   Aigus+ (comme la liste de la page Egaliseur ; active
                   l'egaliseur et regle la preamplification)
      /SONS:OUI|NON  sons du systeme ; /VOLSONS:n leur volume (0 a 100)
      /DEFAUT      valeurs d'origine (volumes et egaliseur)
      /ETAT        affiche les reglages sans rien changer
    Un signe + ou - devant le nombre d'un volume (0 a 100) l'ajoute a la
    valeur actuelle (/GENERAL:+10, /GENERAL:-10, borne a 0 et 100) ; pour
    les dB (-12 a +12), le signe fait partie de la valeur. Une erreur (parametre inconnu, valeur hors
    bornes) affiche un message et rend le code 1, sans rien changer.
    /VOLUME  petite fenetre "Volume" (volume general et coupure), ouverte
             par le bouton du haut-parleur du LaunchPad ;
    /PAGE:n  page de depart (1 a 4) ;
    /TEST    essai sans fenetre (resultats sur le port serie COM1) : un
             son de 20 s a trois frequences (62 Hz, 1 kHz, 8 kHz) est
             joue pendant que le programme change le volume general, la
             coupure, la balance, le son numerique et l'egaliseur toutes
             les 2 s ; puis un son du systeme en superposition et seul.
             Le fichier WAV de la carte (QEMU -audiodev wav) permet de
             mesurer chaque reglage. Les reglages d'OS2.INI sont remis
             a la fin. }

Const
  WM_CREATE = $0001; WM_DESTROY = $0002; WM_SETFOCUS = $000F; WM_TIMER = $0024; WM_COMMAND = $0020;
  WM_PAINT = $0023; WM_CLOSE = $0029; WM_QUIT = $002A; WM_CONTROL = $0030; WM_ERASEBACKGROUND = $004F;
  WM_MOUSEMOVE = $0070; WM_BUTTON1DOWN = $0071; WM_BUTTON1UP = $0072; WM_BUTTON1DBLCLK = $0073;
  WM_CHAR = $007A;
  FCF_TITLEBAR = 1; FCF_SYSMENU = 2; FCF_MINBUTTON = $10; FCF_DLGBORDER = $100; FCF_TASKLIST = $800;
  HWND_DESKTOP = 1; HWND_TOP = 3;
  SWP_SIZE = 1; SWP_MOVE = 2; SWP_ZORDER = 4; SWP_SHOW = 8; SWP_ACTIVATE = $80;
  SV_CXSCREEN = 20; SV_CYSCREEN = 21;
  MB_OK = 0; MB_INFORMATION = $30; MB_ERROR = $40; MB_WARNING = $20; MB_MOVEABLE = $4000;
  KC_CHAR = 1; KC_VIRTUALKEY = 2; KC_SHIFT = 8; KC_CTRL = $10; KC_ALT = $20; KC_KEYUP = $40;
  VK_TAB = 6; VK_BACKTAB = 7; VK_NEWLINE = 8; VK_ESC = $0F; VK_SPACE = $10; VK_PAGEUP = $11;
  VK_PAGEDOWN = $12; VK_END = $13; VK_HOME = $14; VK_LEFT = $15; VK_UP = $16; VK_RIGHT = $17;
  VK_DOWN = $18; VK_ENTER = $1E; VK_F1 = $20;
  CLR_WHITE = -2; CLR_BLACK = -1; CLR_BLUE = 1; CLR_RED = 2; CLR_GREEN = 4; CLR_YELLOW = 6;
  CLR_DARKGRAY = 8; CLR_DARKBLUE = 9; CLR_DARKRED = 10; CLR_DARKGREEN = 12; CLR_DARKCYAN = 13;
  CLR_PALEGRAY = 15;
  WC_BUTTON = $FFFF0003; WC_ENTRYFIELD = $FFFF0006; WC_LISTBOX = $FFFF0007;
  WS_VISIBLE = $80000000; WS_TABSTOP = $00020000;
  BS_PUSHBUTTON = 0; BS_AUTOCHECKBOX = 2; BS_DEFAULT = $0400;
  BM_QUERYCHECK = $0124; BM_SETCHECK = $0125; BN_CLICKED = 1;
  ES_AUTOSCROLL = 4; ES_MARGIN = 8; EM_SETSEL = $0142; EM_SETTEXTLIMIT = $0143;
  LM_INSERTITEM = $0161; LM_SELECTITEM = $0164; LM_QUERYSELECTION = $0165; LM_SETITEMTEXT = $0166;
  LM_DELETEALL = $016E;
  LN_SELECT = 1; LN_ENTER = 5;
  DT_MNEMONIC = $2000;

  AppName = 'Son';
  { zone cliente du carnet et de la fenetre Volume }
  CW = 620; CH = 420;
  VW = 180; VH = 236;
  PR = CW - 104;                       { bord droit des pages (onglets a droite) }
  X0 = 44;                             { marge gauche du contenu d'une page }
  NPAGE = 4;
  { melangeur de MDM.DLL (MDMMIXER) : indices }
  MX_MASTER = 0; MX_BAL = 1; MX_MUTE = 2; MX_WAVE = 3; MX_SYNTH = 4; MX_CD = 5;
  MX_LINE = 6; MX_MIC = 7; MX_EQON = 8; MX_PREAMP = 9; MX_EQ0 = 10; MX_SYSON = 20;
  MX_SYSVOL = 21; MX_N = 22;
  NSYSEV = 13;
  { controles (identificateurs) }
  ID_MASTER = 100; ID_BAL = 101; ID_MUTE = 102; ID_SRC0 = 103;     { 103 a 107 : sources }
  ID_EQON = 200; ID_PRE = 201; ID_BAND0 = 202;                     { 202 a 211 : bandes }
  ID_PRESET = 220;
  ID_SYSON = 300; ID_EVLIST = 301; ID_FILE = 302; ID_PLAY = 303; ID_BROWSE = 304; ID_NONE = 305;
  ID_DEF1 = 306; ID_SYSVOL = 307;
  ID_TEST = 400; ID_DETECT = 401;
  ID_UNDO = 500; ID_DEFAULT = 501; ID_HELP = 502;
  ID_VMASTER = 600; ID_VMUTE = 601; ID_VSON = 602;
  ID_BPATH = 701; ID_BLIST = 702; ID_BOK = 703; ID_BCANCEL = 704;
  TM_SAVE = 1; TM_LOAD = 2; TM_TEST = 3;
  MaxSl = 24;
  MaxItems = 300;
  BW = 420; BH = 330;

  PageName : Array[0..NPAGE - 1] Of String[12] = ('Volume', #144'galiseur', 'Sons', 'Mat'#130'riel');
  SrcName : Array[0..4] Of String[20] = ('Son ~num'#130'rique', 'S~ynth'#130' (MIDI)', 'CD a~udio', '~Ligne',
                                         'M~icro ('#130'coute)');
  EqLabel : Array[0..9] Of String[4] = ('31', '62', '125', '250', '500', '1k', '2k', '4k', '8k', '16k');
  NPRESET = 8;
  PresetName : Array[0..NPRESET - 1] Of String[10] = ('Plat', 'Rock', 'Pop', 'Jazz', 'Classique', 'Voix',
                                                      'Graves +', 'Aigus +');
  PresetDb : Array[0..NPRESET - 1, 0..9] Of LongInt = (
    (0, 0, 0, 0, 0, 0, 0, 0, 0, 0),
    (5, 4, 3, 1, -1, -1, 1, 3, 4, 5),
    (-1, 1, 3, 4, 3, 0, -1, -1, 1, 2),
    (3, 2, 1, 2, -1, -1, 0, 1, 2, 3),
    (0, 0, 0, 0, 0, 0, -3, -4, -4, -6),
    (-4, -3, -2, 0, 2, 4, 4, 3, 0, -2),
    (9, 8, 6, 3, 1, 0, 0, 0, 0, 0),
    (0, 0, 0, 0, 0, 1, 3, 5, 7, 8));
  EvName : Array[0..NSYSEV - 1] Of String[30] = (
    'D'#130'marrage du syst'#138'me', 'Arr'#136't du syst'#138'me', 'Avertissement', 'Information', 'Erreur',
    'Question', 'Ouverture d''une fen'#136'tre', 'Fermeture d''une fen'#136'tre', 'R'#130'duction d''une fen'#136'tre',
    'Agrandissement', 'D'#130'but d''un glisser', 'D'#130'p'#147't (glisser-d'#130'poser)', 'Suppression');

Type
  PBytes = ^TBytes;
  TBytes = Array[0..65535] Of Byte;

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
Function WinGetPS(H : LongInt) : LongInt; External 'PMWIN';
Function WinReleasePS(Hps : LongInt) : LongInt; External 'PMWIN';
Function WinFillRect(Hps, P, C : LongInt) : LongInt; External 'PMWIN';
Function WinDrawText(Hps, Cch, P, PR, Fg, Bg, Fl : LongInt) : LongInt; External 'PMWIN';
Function WinInvalidateRect(H, P, Inc : LongInt) : LongInt; External 'PMWIN';
Function WinSetWindowPos(H, HB, X, Y, Cx, Cy, Fl : LongInt) : LongInt; External 'PMWIN';
Function WinCalcFrameRect(H, P, FClient : LongInt) : LongInt; External 'PMWIN';
Function WinQuerySysValue(HD, Ix : LongInt) : LongInt; External 'PMWIN';
Function WinMessageBox(HPar, HOwn, PText, PCap, Id, Fl : LongInt) : LongInt; External 'PMWIN';
Function WinPostMsg(H, Msg, Mp1, Mp2 : LongInt) : LongInt; External 'PMWIN';
Function WinSendMsg(H, Msg, Mp1, Mp2 : LongInt) : LongInt; External 'PMWIN';
Function WinSetFocus(HD, H : LongInt) : LongInt; External 'PMWIN';
Function WinQueryFocus(HD : LongInt) : LongInt; External 'PMWIN';
Function WinEnableWindow(H, En : LongInt) : LongInt; External 'PMWIN';
Function WinSetActiveWindow(HD, H : LongInt) : LongInt; External 'PMWIN';
Function WinSetWindowText(H, P : LongInt) : LongInt; External 'PMWIN';
Function WinQueryWindowText(H, Cch, P : LongInt) : LongInt; External 'PMWIN';
Function WinSetPresParam(H, Id, Cb, P : LongInt) : LongInt; External 'PMWIN';
Function WinSetCapture(HD, H : LongInt) : LongInt; External 'PMWIN';
Function WinStartTimer(Hab, H, Id, Dt : LongInt) : LongInt; External 'PMWIN';
Function WinStopTimer(Hab, H, Id : LongInt) : LongInt; External 'PMWIN';
Function WinQueryWindowRect(H, P : LongInt) : LongInt; External 'PMWIN';
Function WinWindowFromID(H, Id : LongInt) : LongInt; External 'PMWIN';
Function WinAlarm(HD, Typ : LongInt) : LongInt; External 'PMWIN';
Function WinIsChild(H, HPar : LongInt) : LongInt; External 'PMWIN';
Function DosOpen(PName, PH, PAct, Size, Attr, OFlag, OMode, Ea : LongInt) : LongInt; External 'DOSCALLS';
Function DosClose(H : LongInt) : LongInt; External 'DOSCALLS';
Function DosSleep(Ms : LongInt) : LongInt; External 'DOSCALLS';
Function DosScanEnv(PName, PPValue : LongInt) : LongInt; External 'DOSCALLS';
Function DosAllocMem(PPb, Cb, Flag : LongInt) : LongInt; External 'DOSCALLS';
Function DosFindFirst(PSpec, PHDir, Attr, PBuf, CbBuf, PCount, Level : LongInt) : LongInt; External 'DOSCALLS';
Function DosFindNext(HDir, PBuf, CbBuf, PCount : LongInt) : LongInt; External 'DOSCALLS';
Function DosFindClose(HDir : LongInt) : LongInt; External 'DOSCALLS';
Function DosQueryCurrentDisk(PDisk, PMap : LongInt) : LongInt; External 'DOSCALLS';
Function KGetTickCount : LongInt; External 'DOSCALLS' Name 'GetTickCount';
Function MdmAudioInfo(PBuf, Len : LongInt) : LongInt; External 'MDM' Name 'MDMAUDIOINFO';
Function MdmDetect(PBuf, Len : LongInt) : LongInt; External 'MDM' Name 'MDMDETECT';
Function MdmPlay(PData, Bytes, Rate, Bits, Ch : LongInt) : LongInt; External 'MDM' Name 'MDMPLAY';
Function MdmStop : LongInt; External 'MDM' Name 'MDMSTOP';
Function MdmState : LongInt; External 'MDM' Name 'MDMSTATE';
Function MdmPosition : LongInt; External 'MDM' Name 'MDMPOSITION';
Function MdmVolume(V : LongInt) : LongInt; External 'MDM' Name 'MDMVOLUME';
Function MdmCardFormat(PRate, PBits, PCh : LongInt) : LongInt; External 'MDM' Name 'MDMCARDFORMAT';
Function MdmMixer(Cmd, Idx, Val : LongInt) : LongInt; External 'MDM' Name 'MDMMIXER';
Function MdmSysSound(Ev, PFile : LongInt) : LongInt; External 'MDM' Name 'MDMSYSSOUND';
Function MdmSoundFile(Ev, PBuf, Len, SetIt : LongInt) : LongInt; External 'MDM' Name 'MDMSOUNDFILE';

Var
  Hab, Hmq, Frame, Client, Dummy, Hps, PH : LongInt;
  NameZ, NameZ2, TxtBuf : Array[0..511] Of Byte;
  MsgBuf : Array[0..4095] Of Byte;
  MsgLen : LongInt;
  Qmsg : Array[0..7] Of LongInt;
  FindBuf : Array[0..4095] Of Byte;
  Page, PageH, Busy : LongInt;
  VolMode : Boolean;
  { reglages a l'ouverture (Annuler) }
  UndoMix : Array[0..MX_N - 1] Of LongInt;
  UndoFile : Array[0..NSYSEV - 1] Of String[79];
  Dirty : Boolean;
  { curseurs : fenetre, identificateur, valeur, bornes, vertical, grise }
  NSl : LongInt;
  SlH, SlId, SlV, SlMin, SlMax, SlX, SlY, SlW, SlHt : Array[0..MaxSl - 1] Of LongInt;
  SlVert, SlDis : Array[0..MaxSl - 1] Of Boolean;
  SlDrag : LongInt;
  { controles de la page (pour Alt + lettre) }
  NCt : LongInt;
  CtH : Array[0..39] Of LongInt;
  CtKey : Array[0..39] Of Char;
  { page Sons }
  EvList, EvFile, EvSel : LongInt;
  { page Materiel }
  CardCaps : LongInt;
  CardInfo : String;
  FmtRate, FmtBits, FmtCh : LongInt;
  TestBuf, TestBytes, TestOld, TestOn : LongInt;
  EqCpu : LongInt;
  { boite de choix d'un fichier WAV }
  BFrame, BClient, BPath, BList : LongInt;
  BDone, BOk : Boolean;
  BDir, BRes : String;
  BN : LongInt;
  BItem : Array[0..MaxItems - 1] Of String[80];
  Modal : Boolean;
  StartPage : LongInt;

{ ==================================================================== }
{ Utilitaires                                                           }
{ ==================================================================== }

Procedure PutZ(A : LongInt; S : String);
Var K : LongInt; P : PBytes;
Begin
  P := Pointer(A);
  For K := 1 To Length(S) Do P^[K - 1] := Ord(S[K]);
  P^[Length(S)] := 0;
End;

Function GetZ(A : LongInt) : String;
Var S : String; P : PBytes;
Begin
  S := '';
  P := Pointer(A);
  If A <> 0 Then
    While (P^[Length(S)] <> 0) And (Length(S) < 255) Do S := S + Chr(P^[Length(S)]);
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

Function SLo16(V : LongInt) : LongInt;
Begin
  V := V And $FFFF;
  If V >= 32768 Then V := V - 65536;
  SLo16 := V;
End;

Function SHi16(V : LongInt) : LongInt;
Begin
  V := (V Shr 16) And $FFFF;
  If V >= 32768 Then V := V - 65536;
  SHi16 := V;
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
  For K := 1 To Length(S) Do S[K] := UpCase(S[K]);
  UpStr := S;
End;

Function Trim(S : String) : String;
Begin
  While (S <> '') And (S[1] = ' ') Do Delete(S, 1, 1);
  While (S <> '') And (S[Length(S)] = ' ') Do Delete(S, Length(S), 1);
  Trim := S;
End;

Function MaxL(A, B : LongInt) : LongInt;
Begin
  If A > B Then MaxL := A Else MaxL := B;
End;

Function MinL(A, B : LongInt) : LongInt;
Begin
  If A < B Then MinL := A Else MinL := B;
End;

Function Pad(S : String; N : LongInt) : String;
Begin
  While Length(S) < N Do S := S + ' ';
  Pad := S;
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

Function GetEnvS(N : String) : String;
Var P : LongInt;
Begin
  P := 0;
  If DosScanEnv(Z(N), LongInt(@P)) = 0 Then GetEnvS := GetZ(P) Else GetEnvS := '';
End;

Function FileExists(Path : String) : Boolean;
Var H, A : LongInt;
Begin
  H := 0; A := 0;
  If DosOpen(Z(Path), LongInt(@H), LongInt(@A), 0, 0, 1, $40, 0) = 0 Then
  Begin
    Dummy := DosClose(H);
    FileExists := True;
  End
  Else FileExists := False;
End;

{ dB signes : +3, -12, 0 }
Function DbStr(V : LongInt) : String;
Begin
  If V > 0 Then DbStr := '+' + IStr(V) Else DbStr := IStr(V);
End;

{ pour mille -> "1,2 %" }
Function PmStr(V : LongInt) : String;
Begin
  PmStr := IStr(V Div 10) + ',' + IStr(V Mod 10) + ' %';
End;

{ COM1 (mode /TEST) }
Procedure ComOut(S : String);
Var I, C : LongInt;
Begin
  S := S + Chr(13) + Chr(10);
  For I := 1 To Length(S) Do
  Begin
    C := Ord(S[I]);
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
End;

Procedure MClr;
Begin
  MsgLen := 0;
End;

Procedure MAddS(S : String);
Var K : LongInt;
Begin
  For K := 1 To Length(S) Do
    If MsgLen < 4000 Then
    Begin
      MsgBuf[MsgLen] := Ord(S[K]);
      Inc(MsgLen);
    End;
End;

Function MShow(Owner : LongInt; Cap : String; Fl : LongInt) : LongInt;
Begin
  MsgBuf[MsgLen] := 0;
  MShow := WinMessageBox(HWND_DESKTOP, Owner, LongInt(@MsgBuf), Z2(Cap), 0, Fl Or MB_MOVEABLE);
End;

{ ==================================================================== }
{ Dessin (coordonnees depuis le haut de la zone de hauteur PH)          }
{ ==================================================================== }

Procedure FBar(X1, Y1, X2, Y2, C : LongInt);
Var Rc : Array[0..3] Of LongInt;
Begin
  If (X2 < X1) Or (Y2 < Y1) Then Exit;
  Rc[0] := X1; Rc[1] := PH - 1 - Y2; Rc[2] := X2 + 1; Rc[3] := PH - Y1;
  Dummy := WinFillRect(Hps, LongInt(@Rc), C);
End;

{ cadre d'un pixel }
Procedure Box(X1, Y1, X2, Y2, C : LongInt);
Begin
  FBar(X1, Y1, X2, Y1, C); FBar(X1, Y2, X2, Y2, C);
  FBar(X1, Y1, X1, Y2, C); FBar(X2, Y1, X2, Y2, C);
End;

{ relief : clair en haut a gauche, sombre en bas a droite (ou l'inverse) }
Procedure Bevel(X1, Y1, X2, Y2 : LongInt; Raised : Boolean);
Var A, B : LongInt;
Begin
  If Raised Then
  Begin
    A := CLR_WHITE; B := CLR_DARKGRAY;
  End
  Else
  Begin
    A := CLR_DARKGRAY; B := CLR_WHITE;
  End;
  FBar(X1, Y1, X2, Y1, A); FBar(X1, Y1, X1, Y2, A);
  FBar(X1, Y2, X2, Y2, B); FBar(X2, Y1, X2, Y2, B);
End;

Procedure OutTxtF(X, Y : LongInt; S : String; Fg, Bg, Fl : LongInt);
Var Rc : Array[0..3] Of LongInt;
Begin
  If S = '' Then Exit;
  PutZ(LongInt(@TxtBuf), S);
  Rc[0] := X; Rc[1] := PH - Y - 16; Rc[2] := X + Length(S) * 8; Rc[3] := PH - Y;
  Dummy := WinDrawText(Hps, Length(S), LongInt(@TxtBuf), LongInt(@Rc), Fg, Bg, Fl);
End;

Procedure OutTxt(X, Y : LongInt; S : String; Fg : LongInt);
Begin
  OutTxtF(X, Y, S, Fg, CLR_PALEGRAY, 0);
End;

{ texte avec un caractere mnemonique (~) souligne }
Procedure OutMn(X, Y : LongInt; S : String; Fg : LongInt);
Begin
  OutTxtF(X, Y, S, Fg, CLR_PALEGRAY, DT_MNEMONIC);
End;

{ texte dans une case de largeur W (efface le fond) }
Procedure OutBox(X, Y, W : LongInt; S : String; Fg : LongInt);
Begin
  FBar(X, Y, X + W - 1, Y + 15, CLR_PALEGRAY);
  If Length(S) * 8 > W Then S := Copy(S, 1, W Div 8);
  OutTxt(X, Y, S, Fg);
End;

{ cadre de groupe a la Warp (trait grave, titre bleu) }
Procedure Group(X1, Y1, X2, Y2 : LongInt; T : String);
Begin
  Box(X1, Y1 + 8, X2, Y2, CLR_DARKGRAY);
  Box(X1 + 1, Y1 + 9, X2 + 1, Y2 + 1, CLR_WHITE);
  Box(X1, Y1 + 8, X2, Y2, CLR_DARKGRAY);
  If T <> '' Then
  Begin
    FBar(X1 + 6, Y1, X1 + 10 + Length(T) * 8, Y1 + 15, CLR_PALEGRAY);
    OutTxt(X1 + 8, Y1, T, CLR_DARKBLUE);
  End;
End;

{ texte long coupe en lignes de N caracteres au plus, a partir de Y ;
  rend la ligne suivante }
Function OutWrap(X, Y, N : LongInt; S : String; Fg : LongInt) : LongInt;
Var K : LongInt;
Begin
  While S <> '' Do
  Begin
    If Length(S) <= N Then K := Length(S) + 1
    Else
    Begin
      K := N + 1;
      While (K > 1) And (S[K] <> ' ') Do Dec(K);
      If K <= 1 Then K := N + 1;
    End;
    OutTxt(X, Y, Copy(S, 1, K - 1), Fg);
    Delete(S, 1, K);
    Y := Y + 17;
  End;
  OutWrap := Y;
End;

{ ==================================================================== }
{ Controles                                                             }
{ ==================================================================== }

Function Ctl(Par, Ht, Cls : LongInt; Txt : String; Style, X, Y, W, H, Id : LongInt) : LongInt;
Begin
  Ctl := WinCreateWindow(Par, Cls, Z(Txt), WS_VISIBLE Or Style, X, Ht - Y - H, W, H, Par, HWND_TOP, Id, 0, 0);
End;

{ controle de la page, avec sa lettre (Alt + lettre) }
Procedure AddCt(H : LongInt; S : String);
Var K : LongInt; C : Char;
Begin
  C := #0;
  K := Pos('~', S);
  If (K > 0) And (K < Length(S)) Then C := UpCase(S[K + 1]);
  If NCt < 40 Then
  Begin
    CtH[NCt] := H; CtKey[NCt] := C;
    Inc(NCt);
  End;
End;

Function Button(Par, Ht, X, Y, W, Id : LongInt; S : String; Def : Boolean) : LongInt;
Var St, H : LongInt;
Begin
  St := WS_TABSTOP Or BS_PUSHBUTTON;
  If Def Then St := St Or BS_DEFAULT;
  H := Ctl(Par, Ht, WC_BUTTON, S, St, X, Y, W, 26, Id);
  AddCt(H, S);
  Button := H;
End;

Function Check(Par, Ht, X, Y, W, Id : LongInt; S : String; On : Boolean) : LongInt;
Var H : LongInt;
Begin
  { largeur : le texte (sans le ~) et la case }
  W := (Length(S) - 1) * 8 + 26;
  H := Ctl(Par, Ht, WC_BUTTON, S, WS_TABSTOP Or BS_AUTOCHECKBOX, X, Y, W, 20, Id);
  If On Then Dummy := WinSendMsg(H, BM_SETCHECK, 1, 0);
  AddCt(H, S);
  Check := H;
End;

Function Checked(H : LongInt) : Boolean;
Begin
  Checked := WinSendMsg(H, BM_QUERYCHECK, 0, 0) <> 0;
End;

Procedure SetText(H : LongInt; S : String);
Begin
  Dummy := WinSetWindowText(H, Z(S));
End;

Function GetText(H : LongInt) : String;
Begin
  TxtBuf[0] := 0;
  Dummy := WinQueryWindowText(H, 250, LongInt(@TxtBuf));
  GetText := Trim(GetZ(LongInt(@TxtBuf)));
End;

Procedure Place(Frm, W, H : LongInt);
Var Rc : Array[0..3] Of LongInt; Fw, Fh : LongInt;
Begin
  Rc[0] := 0; Rc[1] := 0; Rc[2] := W; Rc[3] := H;
  Dummy := WinCalcFrameRect(Frm, LongInt(@Rc), 0);
  Fw := Rc[2] - Rc[0]; Fh := Rc[3] - Rc[1];
  Dummy := WinSetWindowPos(Frm, HWND_TOP, MaxL(0, (WinQuerySysValue(HWND_DESKTOP, SV_CXSCREEN) - Fw) Div 2),
                           MaxL(0, (WinQuerySysValue(HWND_DESKTOP, SV_CYSCREEN) - Fh) Div 2), Fw, Fh,
                           SWP_SIZE Or SWP_MOVE Or SWP_ZORDER Or SWP_SHOW Or SWP_ACTIVATE);
End;

{ ==================================================================== }
{ Curseurs (classe SonCurseur) : piste en creux, bouton en relief ;    }
{ horizontaux (volumes) ou verticaux (bandes de l'egaliseur)            }
{ ==================================================================== }

Function SlFind(H : LongInt) : LongInt;
Var K : LongInt;
Begin
  SlFind := -1;
  For K := 0 To NSl - 1 Do
    If SlH[K] = H Then SlFind := K;
End;

Function SlOfId(Id : LongInt) : LongInt;
Var K : LongInt;
Begin
  SlOfId := -1;
  For K := 0 To NSl - 1 Do
    If SlId[K] = Id Then SlOfId := K;
End;

{ position du bouton (pixel le long de la piste) }
Function SlPos(K, Len : LongInt) : LongInt;
Begin
  If SlMax[K] = SlMin[K] Then SlPos := 0
  Else SlPos := ((SlV[K] - SlMin[K]) * Len) Div (SlMax[K] - SlMin[K]);
End;

Procedure SlPaint(H : LongInt);
Var K, W, Ht, P, L, C, J, Y : LongInt; Rc : Array[0..3] Of LongInt; Foc : Boolean;
Begin
  K := SlFind(H);
  Hps := WinBeginPaint(H, 0, 0);
  If K < 0 Then
  Begin
    Dummy := WinEndPaint(Hps);
    Exit;
  End;
  Dummy := WinQueryWindowRect(H, LongInt(@Rc));
  W := Rc[2]; Ht := Rc[3]; PH := Ht;
  FBar(0, 0, W - 1, Ht - 1, CLR_PALEGRAY);
  Foc := WinQueryFocus(HWND_DESKTOP) = H;
  If SlDis[K] Then C := CLR_DARKGRAY Else C := CLR_PALEGRAY;
  If SlVert[K] Then
  Begin
    { vertical : maximum en haut ; graduation au milieu (0 dB) }
    L := Ht - 14;
    FBar(W Div 2 - 2, 6, W Div 2 + 1, Ht - 7, CLR_DARKGRAY);
    Bevel(W Div 2 - 3, 5, W Div 2 + 2, Ht - 6, False);
    For J := 0 To 4 Do
    Begin
      Y := 7 + (J * L) Div 4;
      FBar(1, Y, 3, Y, CLR_DARKGRAY); FBar(W - 4, Y, W - 2, Y, CLR_DARKGRAY);
    End;
    P := 7 + L - SlPos(K, L);
    FBar(2, P - 4, W - 3, P + 4, C);
    Bevel(2, P - 4, W - 3, P + 4, True);
    FBar(4, P, W - 5, P, CLR_BLACK);
  End
  Else
  Begin
    L := W - 16;
    FBar(6, Ht Div 2 - 2, W - 7, Ht Div 2 + 1, CLR_DARKGRAY);
    Bevel(5, Ht Div 2 - 3, W - 6, Ht Div 2 + 2, False);
    For J := 0 To 10 Do FBar(8 + (J * L) Div 10, Ht - 3, 8 + (J * L) Div 10, Ht - 2, CLR_DARKGRAY);
    P := 8 + SlPos(K, L);
    FBar(P - 4, 2, P + 4, Ht - 5, C);
    Bevel(P - 4, 2, P + 4, Ht - 5, True);
    FBar(P, 4, P, Ht - 7, CLR_BLACK);
  End;
  If Foc Then Box(0, 0, W - 1, Ht - 1, CLR_DARKBLUE);
  Dummy := WinEndPaint(Hps);
End;

{ valeur a la position de la souris (X, Y dans la fenetre du curseur) }
Function SlFromMouse(K, H, X, Y : LongInt) : LongInt;
Var Rc : Array[0..3] Of LongInt; L, P, V : LongInt;
Begin
  Dummy := WinQueryWindowRect(H, LongInt(@Rc));
  If SlVert[K] Then
  Begin
    L := Rc[3] - 14;
    P := Y - 7;
  End
  Else
  Begin
    L := Rc[2] - 16;
    P := X - 8;
  End;
  If P < 0 Then P := 0;
  If P > L Then P := L;
  If L <= 0 Then L := 1;
  V := SlMin[K] + (P * (SlMax[K] - SlMin[K]) + L Div 2) Div L;
  SlFromMouse := V;
End;

Procedure SlNotify(K, V, Fin : LongInt); Forward;

{ changer la valeur (et prevenir la fenetre cliente) }
Procedure SlSet(K, V : LongInt);
Begin
  If V < SlMin[K] Then V := SlMin[K];
  If V > SlMax[K] Then V := SlMax[K];
  If V = SlV[K] Then Exit;
  SlV[K] := V;
  Dummy := WinInvalidateRect(SlH[K], 0, 0);
  SlNotify(K, V, 0);
End;

Function SliderProc(H, Msg, Mp1, Mp2 : LongInt) : LongInt;
Var K, Fl, Vk, St : LongInt;
Begin
  SliderProc := 0;
  K := SlFind(H);
  Case Msg Of
    WM_PAINT : SlPaint(H);
    WM_ERASEBACKGROUND : SliderProc := 0;
    WM_SETFOCUS : Dummy := WinInvalidateRect(H, 0, 0);
    WM_BUTTON1DOWN, WM_BUTTON1DBLCLK :
      Begin
        If (K >= 0) And Not SlDis[K] Then
        Begin
          Dummy := WinSetFocus(HWND_DESKTOP, H);
          Dummy := WinSetCapture(HWND_DESKTOP, H);
          SlDrag := K;
          SlSet(K, SlFromMouse(K, H, SLo16(Mp1), SHi16(Mp1)));
        End;
        SliderProc := 1;
      End;
    WM_MOUSEMOVE :
      Begin
        If (SlDrag = K) And (K >= 0) Then SlSet(K, SlFromMouse(K, H, SLo16(Mp1), SHi16(Mp1)));
        SliderProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
      End;
    WM_BUTTON1UP :
      Begin
        If SlDrag = K Then
        Begin
          Dummy := WinSetCapture(HWND_DESKTOP, 0);
          SlDrag := -1;
          If K >= 0 Then SlNotify(K, SlV[K], 1);
        End;
        SliderProc := 1;
      End;
    WM_CHAR :
      Begin
        Fl := Lo16(Mp1); Vk := Hi16(Mp2);
        If (K >= 0) And Not SlDis[K] And ((Fl And KC_KEYUP) = 0) And ((Fl And KC_VIRTUALKEY) <> 0) And
           ((Fl And KC_ALT) = 0) And
           ((Vk = VK_LEFT) Or (Vk = VK_RIGHT) Or (Vk = VK_UP) Or (Vk = VK_DOWN) Or
            (Vk = VK_HOME) Or (Vk = VK_END)) Then
        Begin
          { Pg.Prec./Pg.Suiv. changent de page du carnet (boucle de messages,
            demande 188) ; le grand pas est Ctrl + fleche }
          If (Fl And KC_CTRL) = 0 Then St := 1
          Else If SlMax[K] - SlMin[K] > 40 Then St := 10 Else St := 3;
          Case Vk Of
            VK_LEFT, VK_DOWN : SlSet(K, SlV[K] - St);
            VK_RIGHT, VK_UP : SlSet(K, SlV[K] + St);
            VK_HOME : SlSet(K, SlMin[K]);
            VK_END : SlSet(K, SlMax[K]);
          End;
          SlNotify(K, SlV[K], 1);
          SliderProc := 1;
        End
        Else SliderProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
      End;
  Else
    SliderProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
  End;
End;

{ curseur Id de la zone cliente Par (hauteur Ht), en X, Y depuis le haut }
Function Slider(Par, Ht, X, Y, W, H, Id, Lo, Hi, V : LongInt; Vert, Dis : Boolean; S : String) : LongInt;
Var Hw, St : LongInt;
Begin
  Slider := -1;
  If NSl >= MaxSl Then Exit;
  St := 0;
  If Not Dis Then St := WS_TABSTOP;
  SlId[NSl] := Id; SlV[NSl] := V; SlMin[NSl] := Lo; SlMax[NSl] := Hi; SlVert[NSl] := Vert;
  SlDis[NSl] := Dis; SlX[NSl] := X; SlY[NSl] := Y; SlW[NSl] := W; SlHt[NSl] := H; SlH[NSl] := 0;
  Inc(NSl);
  Hw := Ctl(Par, Ht, Z2('SonCurseur'), '', St, X, Y, W, H, Id);
  SlH[NSl - 1] := Hw;
  If Not Dis Then AddCt(Hw, S);
  Slider := Hw;
End;

{ ==================================================================== }
{ Melangeur (MDM.DLL)                                                   }
{ ==================================================================== }

Function MixGet(K : LongInt) : LongInt;
Begin
  MixGet := MdmMixer(0, K, 0);
End;

{ changement : applique tout de suite, ecrit une seconde plus tard }
Procedure MixPut(K, V : LongInt);
Begin
  Dummy := MdmMixer(1, K, V);
  Dirty := True;
  If Frame <> 0 Then Dummy := WinStartTimer(Hab, Client, TM_SAVE, 1000);
End;

Procedure SaveNow;
Begin
  If Dirty Then Dummy := MdmMixer(2, 0, 0);
  Dirty := False;
End;

Function EvFileGet(Ev : LongInt) : String;
Begin
  TxtBuf[0] := 0;
  Dummy := MdmSoundFile(Ev, LongInt(@TxtBuf), 256, 0);
  EvFileGet := GetZ(LongInt(@TxtBuf));
End;

Procedure EvFileSet(Ev : LongInt; S : String);
Begin
  PutZ(LongInt(@TxtBuf), S);
  Dummy := MdmSoundFile(Ev, LongInt(@TxtBuf), 256, 1);
End;

{ ==================================================================== }
{ Notebook : pages                                                      }
{ ==================================================================== }

Procedure ValueText(K : LongInt; Var X, Y, W : LongInt; Var S : String; Var Fg : LongInt);
Var V, Id : LongInt;
Begin
  Id := SlId[K]; V := SlV[K]; Fg := CLR_BLACK;
  If SlVert[K] Then
  Begin
    X := SlX[K] - 6; Y := SlY[K] - 18; W := SlW[K] + 12;
    S := DbStr(V);
    If Id = ID_VMASTER Then
    Begin
      S := IStr(V) + ' %';
      X := SlX[K] - 12; W := SlW[K] + 24;
    End
    Else If V > 0 Then Fg := CLR_DARKRED Else If V < 0 Then Fg := CLR_DARKBLUE;
  End
  Else
  Begin
    X := SlX[K] + SlW[K] + 8; Y := SlY[K] + 3; W := 96;
    If Id = ID_BAL Then
    Begin
      If V = 50 Then S := 'Centre'
      Else If V < 50 Then S := 'Gauche ' + IStr((50 - V) * 2)
      Else S := 'Droite ' + IStr((V - 50) * 2);
    End
    Else S := IStr(V) + ' %';
    If SlDis[K] Then Fg := CLR_DARKGRAY;
  End;
End;

{ valeur d'un curseur, ecrite a cote de lui dans la zone cliente }
Procedure DrawVal(K : LongInt);
Var X, Y, W, Fg, SH, SP : LongInt; S : String;
Begin
  If (K < 0) Or (Client = 0) Then Exit;
  ValueText(K, X, Y, W, S, Fg);
  SH := Hps; SP := PH;
  Hps := WinGetPS(Client);
  PH := PageH;
  FBar(X, Y, X + W - 1, Y + 15, CLR_PALEGRAY);
  If SlVert[K] Then OutTxt(X + (W - Length(S) * 8) Div 2, Y, S, Fg) Else OutTxt(X, Y, S, Fg);
  Dummy := WinReleasePS(Hps);
  Hps := SH; PH := SP;
End;

Procedure DrawCpu;
Var SH, SP : LongInt;
Begin
  If (Client = 0) Or (Page <> 1) Then Exit;
  SH := Hps; SP := PH;
  Hps := WinGetPS(Client);
  PH := PageH;
  OutBox(X0 + 4, 316, 440, 'Charge du processeur : ' + PmStr(EqCpu) + ' (' + IStr(MdmMixer(9, 0, 0)) +
         ' '#130'tage(s) de filtre)', CLR_DARKGREEN);
  Dummy := WinReleasePS(Hps);
  Hps := SH; PH := SP;
End;

Procedure ShowPage(N : LongInt); Forward;

{ curseur change : MDM.DLL, valeur affichee ; Fin : bouton lache }
Procedure SlNotify(K, V, Fin : LongInt);
Var Id : LongInt;
Begin
  Id := SlId[K];
  DrawVal(K);
  If (Id = ID_MASTER) Or (Id = ID_VMASTER) Then MixPut(MX_MASTER, V)
  Else If Id = ID_BAL Then MixPut(MX_BAL, V)
  Else If (Id >= ID_SRC0) And (Id <= ID_SRC0 + 4) Then MixPut(MX_WAVE + Id - ID_SRC0, V)
  Else If Id = ID_PRE Then MixPut(MX_PREAMP, V)
  Else If (Id >= ID_BAND0) And (Id <= ID_BAND0 + 9) Then MixPut(MX_EQ0 + Id - ID_BAND0, V)
  Else If Id = ID_SYSVOL Then MixPut(MX_SYSVOL, V);
  If (Fin <> 0) And (Id = ID_SYSVOL) Then Dummy := MdmSysSound(3, 0);
End;

{ detruire les controles de la page }
Procedure ClearPage;
Var K : LongInt;
Begin
  For K := 0 To NCt - 1 Do Dummy := WinDestroyWindow(CtH[K]);
  For K := 0 To NSl - 1 Do
    If SlDis[K] Then Dummy := WinDestroyWindow(SlH[K]);
  NCt := 0; NSl := 0; SlDrag := -1;
  EvList := 0; EvFile := 0;
End;

Procedure FillEvents;
Var K : LongInt; S, F : String;
Begin
  If EvList = 0 Then Exit;
  Dummy := WinSendMsg(EvList, LM_DELETEALL, 0, 0);
  For K := 0 To NSYSEV - 1 Do
  Begin
    F := EvFileGet(K);
    If F = '' Then F := '(aucun)' Else F := BaseName(F);
    S := Pad(EvName[K], 30) + F;
    PutZ(LongInt(@TxtBuf), S);
    Dummy := WinSendMsg(EvList, LM_INSERTITEM, -1, LongInt(@TxtBuf));
  End;
  If (EvSel >= 0) And (EvSel < NSYSEV) Then Dummy := WinSendMsg(EvList, LM_SELECTITEM, EvSel, 1);
End;

Procedure ShowEvFile;
Begin
  If EvFile <> 0 Then SetText(EvFile, EvFileGet(EvSel));
End;

Procedure CardRefresh;
Var Rate, Bits, Ch : LongInt;
Begin
  TxtBuf[0] := 0;
  CardCaps := MdmAudioInfo(LongInt(@TxtBuf), 250);
  CardInfo := GetZ(LongInt(@TxtBuf));
  If MdmState = 1 Then
  Begin
    Rate := 0; Bits := 0; Ch := 0;
    Dummy := MdmCardFormat(LongInt(@Rate), LongInt(@Bits), LongInt(@Ch));
    If Rate > 0 Then
    Begin
      FmtRate := Rate; FmtBits := Bits; FmtCh := Ch;
    End;
  End;
End;

Procedure BuildPage;
Var K, Hw, M, Y : LongInt; Dis : Boolean;
Begin
  Busy := 1;
  ClearPage;
  PageH := CH;
  Case Page Of
    0 :
      Begin
        M := MdmMixer(4, 0, 0);
        Dummy := Slider(Client, CH, X0 + 112, 34, 236, 22, ID_MASTER, 0, 100, MixGet(MX_MASTER), False, False, '~G');
        Dummy := Slider(Client, CH, X0 + 112, 62, 236, 22, ID_BAL, 0, 100, MixGet(MX_BAL), False, False, '~B');
        Dummy := Check(Client, CH, X0 + 112, 92, 220, ID_MUTE, '~Couper le son', MixGet(MX_MUTE) <> 0);
        For K := 0 To 4 Do
        Begin
          { son numerique : toujours (MDM.DLL) ; les autres : melangeur de
            la carte (voies 2 a 5 du pilote) }
          Dis := (K > 0) And ((M And (1 Shl (K + 1))) = 0);
          Y := 158 + K * 28;
          Dummy := Slider(Client, CH, X0 + 140, Y, 208, 22, ID_SRC0 + K, 0, 100, MixGet(MX_WAVE + K), False, Dis,
                          SrcName[K]);
        End;
        Dummy := Button(Client, CH, X0, 342, 96, ID_UNDO, '~Annuler', False);
        Dummy := Button(Client, CH, X0 + 104, 342, 110, ID_DEFAULT, 'Par ~d'#130'faut', False);
        Dummy := Button(Client, CH, X0 + 222, 342, 80, ID_HELP, 'Aide', False);
      End;
    1 :
      Begin
        Dummy := Check(Client, CH, X0, 14, 226, ID_EQON, 'Ac~tiver l'''#130'galiseur', MixGet(MX_EQON) <> 0);
        Dummy := Slider(Client, CH, X0 + 10, 88, 24, 170, ID_PRE, -12, 12, MixGet(MX_PREAMP), True, False, '~P');
        For K := 0 To 9 Do
          Dummy := Slider(Client, CH, X0 + 54 + K * 30, 88, 24, 170, ID_BAND0 + K, -12, 12, MixGet(MX_EQ0 + K),
                          True, False, '');
        Hw := Ctl(Client, CH, WC_LISTBOX, '', WS_TABSTOP, X0 + 362, 76, 100, 150, ID_PRESET);
        AddCt(Hw, 'P~r');
        For K := 0 To NPRESET - 1 Do
        Begin
          PutZ(LongInt(@TxtBuf), PresetName[K]);
          Dummy := WinSendMsg(Hw, LM_INSERTITEM, -1, LongInt(@TxtBuf));
        End;
        Dummy := Button(Client, CH, X0, 342, 96, ID_UNDO, '~Annuler', False);
        Dummy := Button(Client, CH, X0 + 104, 342, 110, ID_DEFAULT, 'Par ~d'#130'faut', False);
        Dummy := Button(Client, CH, X0 + 222, 342, 80, ID_HELP, 'Aide', False);
        Dummy := MdmMixer(8, 0, 0);
        EqCpu := 0;
      End;
    2 :
      Begin
        Dummy := Check(Client, CH, X0, 14, 300, ID_SYSON, 'Ac~tiver les sons du syst'#138'me', MixGet(MX_SYSON) <> 0);
        EvList := Ctl(Client, CH, WC_LISTBOX, '', WS_TABSTOP, X0, 58, 456, 166, ID_EVLIST);
        AddCt(EvList, '~V');
        EvFile := Ctl(Client, CH, WC_ENTRYFIELD, '', WS_TABSTOP Or ES_AUTOSCROLL Or ES_MARGIN, X0 + 80, 232, 376, 20, ID_FILE);
        Dummy := WinSendMsg(EvFile, EM_SETTEXTLIMIT, 200, 0);
        AddCt(EvFile, '~F');
        Dummy := Button(Client, CH, X0, 260, 96, ID_PLAY, #144'c~outer', True);
        Dummy := Button(Client, CH, X0 + 104, 260, 116, ID_BROWSE, 'Pa~rcourir...', False);
        Dummy := Button(Client, CH, X0 + 228, 260, 80, ID_NONE, 'Auc~un', False);
        Dummy := Button(Client, CH, X0 + 316, 260, 110, ID_DEF1, 'Par ~d'#130'faut', False);
        Dummy := Slider(Client, CH, X0 + 140, 300, 208, 22, ID_SYSVOL, 0, 100, MixGet(MX_SYSVOL), False, False, '~N');
        Dummy := Button(Client, CH, X0, 342, 96, ID_UNDO, '~Annuler', False);
        Dummy := Button(Client, CH, X0 + 104, 342, 80, ID_HELP, 'Aide', False);
        FillEvents;
        ShowEvFile;
      End;
    3 :
      Begin
        CardRefresh;
        Dummy := Button(Client, CH, X0, 302, 130, ID_TEST, '~Son d'''#130'ssai', True);
        Dummy := Button(Client, CH, X0 + 138, 302, 170, ID_DETECT, '~D'#130'tecter '#133' nouveau', False);
        Dummy := Button(Client, CH, X0, 342, 80, ID_HELP, 'Aide', False);
      End;
  End;
  Busy := 0;
End;

{ page du carnet : dessin }
Procedure NbPaint(H : LongInt);
Var K, Y, X1, Y1, X2, Y2, Fg, W, M : LongInt; S, T : String;
Begin
  Hps := WinBeginPaint(H, 0, 0);
  PH := CH;
  FBar(0, 0, CW - 1, CH - 1, CLR_PALEGRAY);
  { pages (epaisseur du carnet) et reliure a spirale }
  Box(30, 4, PR + 4, CH - 28, CLR_DARKGRAY);
  Box(27, 7, PR + 1, CH - 31, CLR_DARKGRAY);
  FBar(25, 11, PR - 3, CH - 35, CLR_PALEGRAY);
  Box(24, 10, PR - 2, CH - 34, CLR_BLACK);
  K := 18;
  While K < CH - 44 Do
  Begin
    Box(6, K, 30, K + 6, CLR_DARKGRAY);
    FBar(7, K + 1, 29, K + 1, CLR_WHITE);
    K := K + 16;
  End;
  { onglets a droite }
  For K := 0 To NPAGE - 1 Do
  Begin
    X1 := PR + 2; Y1 := 14 + K * 30; X2 := CW - 6; Y2 := Y1 + 24;
    If K = Page Then
    Begin
      FBar(PR - 3, Y1, X2, Y2, CLR_PALEGRAY);
      Box(PR - 3, Y1, X2, Y2, CLR_BLACK);
      FBar(PR - 2, Y1 + 1, PR - 2, Y2 - 1, CLR_PALEGRAY);
      FBar(PR - 3, Y1 + 1, PR - 3, Y2 - 1, CLR_PALEGRAY);
    End
    Else
    Begin
      FBar(X1, Y1, X2, Y2, CLR_PALEGRAY);
      Box(X1, Y1, X2, Y2, CLR_DARKGRAY);
    End;
    FBar(X1 + 1, Y1 + 1, X2 - 1, Y1 + 1, CLR_WHITE);
    OutTxt(X1 + 8, Y1 + 4, PageName[K], CLR_BLACK);
  End;
  OutTxt(PR - 230, CH - 22, PageName[Page] + ' - Page 1 sur 1', CLR_BLACK);
  Case Page Of
    0 :
      Begin
        Group(X0 - 6, 12, PR - 14, 122, 'Volume g'#130'n'#130'ral');
        OutMn(X0 + 8, 37, '~G'#130'n'#130'ral', CLR_BLACK);
        OutMn(X0 + 8, 65, '~Balance', CLR_BLACK);
        Group(X0 - 6, 132, PR - 14, 330, 'Sources');
        M := MdmMixer(4, 0, 0);
        For K := 0 To 4 Do
        Begin
          Y := 161 + K * 28;
          If (K > 0) And ((M And (1 Shl (K + 1))) = 0) Then Fg := CLR_DARKGRAY Else Fg := CLR_BLACK;
          If K = 4 Then OutMn(X0 + 8, Y, 'M~icro', Fg) Else OutMn(X0 + 8, Y, SrcName[K], Fg);
        End;
        If M = 0 Then T := 'Carte sans m'#130'langeur (ou aucune carte) : sources analogiques gris'#130'es.'
        Else T := 'Son num'#130'rique : MDM.DLL ; autres sources : carte son.';
        OutTxt(X0 + 8, 300, T, CLR_DARKGRAY);
      End;
    1 :
      Begin
        Group(X0 - 6, 40, X0 + 350, 290, 'Bandes (dB)');
        OutTxt(X0 + 6, 264, 'Pr'#130, CLR_BLACK);
        For K := 0 To 9 Do
        Begin
          S := EqLabel[K];
          OutTxt(X0 + 54 + K * 30 + 12 - Length(S) * 4, 264, S, CLR_BLACK);
        End;
        OutTxt(X0 + 4, 296, 'De 31 Hz '#133' 16 kHz, '#241'12 dB par bande (une octave).', CLR_DARKGRAY);
        OutMn(X0 + 362, 56, 'P~r'#130'r'#130'glages', CLR_DARKBLUE);
        OutTxt(X0 + 362, 236, 'Appliqu'#130' en', CLR_DARKGRAY);
        OutTxt(X0 + 362, 252, 'temps r'#130'el', CLR_DARKGRAY);
      End;
    2 :
      Begin
        OutMn(X0, 40, #144'~v'#130'nements', CLR_DARKBLUE);
        OutTxt(X0 + 240, 40, 'Fichier son', CLR_DARKBLUE);
        OutMn(X0, 234, '~Fichier :', CLR_BLACK);
        OutMn(X0, 303, 'Volume des so~ns', CLR_BLACK);
      End;
    3 :
      Begin
        Y := 16;
        If CardCaps = 0 Then
        Begin
          OutTxt(X0, Y, 'Aucune carte son n'''#133' '#130't'#130' trouv'#130'e.', CLR_DARKRED);
          Y := Y + 22;
          Y := OutWrap(X0, Y, 56, CardInfo, CLR_BLACK);
          Y := Y + 6;
          Y := OutWrap(X0, Y, 56, 'Cartes reconnues : Intel AC''97 (ICHAUDIO.DLL), Ensoniq ES1370 (ESAUDIO.DLL), ' +
                       'Sound Blaster (SBAUDIO.DLL, variable BLASTER). QEMU : -device AC97, ES1370 ou SB16 ; ' +
                       'VirtualBox : audio ICH AC97 ou SoundBlaster 16.', CLR_DARKBLUE);
          Y := OutWrap(X0, Y, 56, 'CONFIG.SYS : SET AUDIODRIVER=ICHAUDIO, ESAUDIO ou SBAUDIO impose un pilote. ' +
                       'Sans carte, les sons du syst'#138'me deviennent des bips du haut-parleur.', CLR_DARKBLUE);
        End
        Else
        Begin
          OutTxt(X0, Y, 'Carte son :', CLR_DARKBLUE);
          Y := OutWrap(X0 + 128, Y, 40, CardInfo, CLR_BLACK);
          S := '';
          If (CardCaps And 1) <> 0 Then S := 'lecture';
          If (CardCaps And 2) <> 0 Then S := S + ' et enregistrement';
          OutTxt(X0, Y, 'Possibilit'#130's :', CLR_DARKBLUE); OutTxt(X0 + 128, Y, S, CLR_BLACK);
          Y := Y + 18;
          M := MdmMixer(4, 0, 0);
          S := '';
          If (M And 1) <> 0 Then S := 'g'#130'n'#130'ral';
          If (M And 4) <> 0 Then S := S + ', synth'#130;
          If (M And 8) <> 0 Then S := S + ', CD';
          If (M And 16) <> 0 Then S := S + ', ligne';
          If (M And 32) <> 0 Then S := S + ', micro';
          If S = '' Then S := 'aucun (tout est r'#130'gl'#130' par MDM.DLL)';
          OutTxt(X0, Y, 'M'#130'langeur :', CLR_DARKBLUE); OutTxt(X0 + 128, Y, S, CLR_BLACK);
          Y := Y + 18;
        End;
        S := GetEnvS('AUDIODRIVER');
        If S = '' Then S := 'automatique (sans SET AUDIODRIVER)' Else S := 'SET AUDIODRIVER=' + S;
        OutTxt(X0, Y, 'Pilote :', CLR_DARKBLUE); OutTxt(X0 + 128, Y, S, CLR_BLACK);
        Y := Y + 18;
        S := GetEnvS('AUDIOLEAD');
        If S = '' Then S := '40 ms (60 ms Sound Blaster), par d'#130'faut' Else S := S + ' ms (SET AUDIOLEAD)';
        OutTxt(X0, Y, 'Avance :', CLR_DARKBLUE); OutTxt(X0 + 128, Y, S, CLR_BLACK);
        Y := Y + 18;
        If FmtRate > 0 Then
        Begin
          S := IStr(FmtRate) + ' Hz, ' + IStr(FmtBits) + ' bits, ';
          If FmtCh = 2 Then S := S + 'st'#130'r'#130'o' Else S := S + 'mono';
        End
        Else S := '(jouer le son d''essai)';
        OutTxt(X0, Y, 'Format :', CLR_DARKBLUE); OutTxt(X0 + 128, Y, S, CLR_BLACK);
        Y := Y + 18;
        If MixGet(MX_EQON) <> 0 Then
          S := IStr(MdmMixer(9, 0, 0)) + ' '#130'tage(s) '#133' ' + IStr(MdmMixer(10, 0, 0)) + ' Hz'
        Else S := 'arr'#136't'#130;
        OutTxt(X0, Y, #144'galiseur :', CLR_DARKBLUE); OutTxt(X0 + 128, Y, S, CLR_BLACK);
        Y := Y + 18;
        If CardCaps <> 0 Then
          Y := OutWrap(X0, Y + 6, 56, 'Les r'#130'glages valent pour tout le syst'#138'me (MDM.DLL) et sont gard'#130's ' +
                       'dans OS2.INI (MMPM2_Son).', CLR_DARKGRAY);
      End;
  End;
  Dummy := WinEndPaint(Hps);
  { valeurs des curseurs }
  For K := 0 To NSl - 1 Do DrawVal(K);
  DrawCpu;
End;

Procedure ShowPage(N : LongInt);
Var K : LongInt;
Begin
  If (N < 0) Or (N >= NPAGE) Then Exit;
  SaveNow;
  Page := N;
  BuildPage;
  Dummy := WinInvalidateRect(Client, 0, 1);
  { focus : premier controle de la page }
  For K := 0 To NCt - 1 Do
    If (K = 0) Then Dummy := WinSetFocus(HWND_DESKTOP, CtH[K]);
  Dummy := WinSetWindowText(Frame, Z(AppName + ' - Param'#138'tres'));
End;

{ ==================================================================== }
{ Son d'essai : accord de trois notes (do, mi, sol), 22 050 Hz, 16 bits }
{ ==================================================================== }

Procedure MakeTest;
Var N, K, J, A, V, F : LongInt; Ph : Array[0..2] Of Double; W : Array[0..2] Of Double; T, E : Double;
    P : PBytes;
Begin
  If TestBuf <> 0 Then Exit;
  N := 22050 * 2;
  If DosAllocMem(LongInt(@TestBuf), N * 2 + 64, $13) <> 0 Then
  Begin
    TestBuf := 0;
    Exit;
  End;
  W[0] := 2.0 * Pi * 523.25 / 22050.0; W[1] := 2.0 * Pi * 659.26 / 22050.0; W[2] := 2.0 * Pi * 783.99 / 22050.0;
  For J := 0 To 2 Do Ph[J] := 0.0;
  P := Pointer(TestBuf);
  For K := 0 To N - 1 Do
  Begin
    T := K / 22050.0;
    V := 0;
    For J := 0 To 2 Do
    Begin
      { notes l'une apres l'autre (0, 0,25 s, 0,5 s), puis tenues }
      F := K - J * 5512;
      If F >= 0 Then
      Begin
        E := Exp(-(F / 22050.0) * 1.6);
        A := Round(6000.0 * E * Sin(Ph[J]));
        V := V + A;
      End;
      Ph[J] := Ph[J] + W[J];
      If Ph[J] > 2.0 * Pi Then Ph[J] := Ph[J] - 2.0 * Pi;
    End;
    If T > 1.9 Then V := (V * Round((2.0 - T) * 1000.0)) Div 100;
    If V > 32767 Then V := 32767;
    If V < -32768 Then V := -32768;
    P^[K * 2] := V And 255;
    P^[K * 2 + 1] := (V Shr 8) And 255;
  End;
  TestBytes := N * 2;
End;

Procedure PlayTest;
Var R : LongInt;
Begin
  MakeTest;
  If TestBuf = 0 Then Exit;
  If TestOn = 0 Then TestOld := MdmVolume(-1);
  Dummy := MdmVolume(100);
  R := MdmPlay(TestBuf, TestBytes, 22050, 16, 1);
  If R <> 0 Then
  Begin
    Dummy := MdmVolume(TestOld);
    MClr;
    MAddS('Le son d''essai n''a pas pu '#136'tre jou'#130' (erreur ' + IStr(R) + ').');
    If R = 5053 Then MAddS(' Aucune carte son.');
    Dummy := MShow(Frame, AppName, MB_OK Or MB_WARNING);
    Exit;
  End;
  TestOn := 1;
  Dummy := WinStartTimer(Hab, Client, TM_TEST, 200);
End;

{ ==================================================================== }
{ Choix d'un fichier WAV (Parcourir...)                                 }
{ ==================================================================== }

Function ListDir(Dir, Mask : String; Dirs : Boolean; Start : LongInt) : LongInt;
Var H, N, Rc, Off, A, K, I, J, Cnt : LongInt; S, T : String;
Begin
  Cnt := Start;
  H := -1; N := 1;
  If Dirs Then A := $37 Else A := $07;
  Rc := DosFindFirst(Z(Dir + Mask), LongInt(@H), A, LongInt(@FindBuf), SizeOf(FindBuf), LongInt(@N), 1);
  While (Rc = 0) And (N > 0) Do
  Begin
    Off := 0;
    While N > 0 Do
    Begin
      A := FindBuf[Off + 24];
      S := '';
      For K := 0 To FindBuf[Off + 28] - 1 Do
        If K < 78 Then S := S + Chr(FindBuf[Off + 29 + K]);
      If (S <> '.') And (S <> '..') And (Cnt < MaxItems) And (((A And $10) <> 0) = Dirs) Then
      Begin
        If Dirs Then BItem[Cnt] := '[' + S + ']' Else BItem[Cnt] := S;
        Inc(Cnt);
      End;
      Dec(N);
      K := FindBuf[Off] Or (FindBuf[Off + 1] Shl 8);
      If K = 0 Then N := 0 Else Off := Off + K;
    End;
    N := 1;
    Rc := DosFindNext(H, LongInt(@FindBuf), SizeOf(FindBuf), LongInt(@N));
  End;
  If H <> -1 Then Dummy := DosFindClose(H);
  For I := Start + 1 To Cnt - 1 Do
  Begin
    T := BItem[I]; S := UpStr(T);
    J := I;
    While (J > Start) And (UpStr(BItem[J - 1]) > S) Do
    Begin
      BItem[J] := BItem[J - 1];
      Dec(J);
    End;
    BItem[J] := T;
  End;
  ListDir := Cnt;
End;

Procedure BFill;
Var K, Dsk, Map : LongInt;
Begin
  Dummy := WinSendMsg(BList, LM_DELETEALL, 0, 0);
  BN := 0;
  If Length(BDir) > 3 Then
  Begin
    BItem[0] := '[..]';
    BN := 1;
  End;
  BN := ListDir(BDir, '*.*', True, BN);
  BN := ListDir(BDir, '*.WAV', False, BN);
  Dsk := 0; Map := 0;
  If DosQueryCurrentDisk(LongInt(@Dsk), LongInt(@Map)) = 0 Then
    For K := 0 To 25 Do
      If (((Map Shr K) And 1) <> 0) And (BN < MaxItems) Then
      Begin
        BItem[BN] := '[-' + Chr(65 + K) + '-]';
        Inc(BN);
      End;
  For K := 0 To BN - 1 Do
  Begin
    PutZ(LongInt(@TxtBuf), BItem[K]);
    Dummy := WinSendMsg(BList, LM_INSERTITEM, -1, LongInt(@TxtBuf));
  End;
  SetText(BPath, BDir);
End;

Procedure BEnter(S : String);
Var K : LongInt;
Begin
  If (Length(S) = 5) And (Copy(S, 1, 2) = '[-') Then BDir := S[3] + ':\'
  Else If S = '[..]' Then
  Begin
    K := Length(BDir) - 1;
    While (K > 0) And (BDir[K] <> '\') Do Dec(K);
    If K > 0 Then BDir := Copy(BDir, 1, K);
  End
  Else If (Length(S) > 2) And (S[1] = '[') Then BDir := BDir + Copy(S, 2, Length(S) - 2) + '\'
  Else
  Begin
    BRes := BDir + S; BOk := True; BDone := True;
    Exit;
  End;
  BFill;
End;

Function BrowseProc(H, Msg, Mp1, Mp2 : LongInt) : LongInt;
Var K, Fl, Vk : LongInt; S : String;
Begin
  BrowseProc := 0;
  Case Msg Of
    WM_PAINT :
      Begin
        Hps := WinBeginPaint(H, 0, 0);
        PH := BH;
        FBar(0, 0, BW - 1, BH - 1, CLR_PALEGRAY);
        OutTxt(16, 10, 'Fichier (.WAV) :', CLR_BLACK);
        OutTxt(16, 262, 'Double clic : ouvrir un r'#130'pertoire ou choisir', CLR_DARKGRAY);
        Dummy := WinEndPaint(Hps);
      End;
    WM_ERASEBACKGROUND : BrowseProc := 0;
    WM_CONTROL :
      If (Lo16(Mp1) = ID_BLIST) And (Hi16(Mp1) = LN_ENTER) Then
      Begin
        K := WinSendMsg(BList, LM_QUERYSELECTION, -1, 0);
        If (K >= 0) And (K < BN) Then BEnter(BItem[K]);
      End;
    WM_COMMAND :
      Case Lo16(Mp1) Of
        ID_BOK :
          Begin
            K := WinSendMsg(BList, LM_QUERYSELECTION, -1, 0);
            S := GetText(BPath);
            If (UpStr(S) = UpStr(BDir)) And (K >= 0) And (K < BN) Then BEnter(BItem[K])
            Else If Pos('.WAV', UpStr(S)) > 0 Then
            Begin
              BRes := S; BOk := True; BDone := True;
            End
            Else If S <> '' Then
            Begin
              If S[Length(S)] <> '\' Then S := S + '\';
              BDir := S;
              BFill;
            End;
          End;
      Else
        BDone := True;
      End;
    WM_CHAR :
      Begin
        Fl := Lo16(Mp1); Vk := Hi16(Mp2);
        If ((Fl And KC_KEYUP) = 0) And ((Fl And KC_VIRTUALKEY) <> 0) And (Vk = VK_ESC) Then BDone := True
        Else If ((Fl And KC_KEYUP) = 0) And ((Fl And KC_VIRTUALKEY) <> 0) And ((Vk = VK_ENTER) Or (Vk = VK_NEWLINE)) Then
          Dummy := BrowseProc(H, WM_COMMAND, ID_BOK, 0)
        Else BrowseProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
      End;
    WM_CLOSE : BDone := True;
  Else
    BrowseProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
  End;
End;

Function Browse(Owner : LongInt; Var Path : String) : Boolean;
Var Fl, SH, SP : LongInt; Q : Array[0..7] Of LongInt;
Begin
  Browse := False;
  SH := Hps; SP := PH;
  BDir := DirOf(Path);
  If BDir = '' Then BDir := 'C:\';
  Fl := FCF_TITLEBAR Or FCF_SYSMENU Or FCF_DLGBORDER;
  BClient := 0;
  BFrame := WinCreateStdWindow(HWND_DESKTOP, 0, LongInt(@Fl), Z('SonBrowse'), Z2('Choisir un son'), 0, 0, 0,
                               LongInt(@BClient));
  If BFrame = 0 Then Exit;
  BPath := Ctl(BClient, BH, WC_ENTRYFIELD, BDir, WS_TABSTOP Or ES_AUTOSCROLL Or ES_MARGIN, 16, 30, BW - 32, 20, ID_BPATH);
  Dummy := WinSendMsg(BPath, EM_SETTEXTLIMIT, 200, 0);
  BList := Ctl(BClient, BH, WC_LISTBOX, '', WS_TABSTOP, 16, 60, BW - 32, 192, ID_BLIST);
  Dummy := Ctl(BClient, BH, WC_BUTTON, 'OK', WS_TABSTOP Or BS_DEFAULT, 16, 294, 96, 26, ID_BOK);
  Dummy := Ctl(BClient, BH, WC_BUTTON, 'Annuler', WS_TABSTOP, 118, 294, 96, 26, ID_BCANCEL);
  BFill;
  Place(BFrame, BW, BH);
  Dummy := WinSetActiveWindow(HWND_DESKTOP, BFrame);
  Dummy := WinSetFocus(HWND_DESKTOP, BList);
  If Owner <> 0 Then Dummy := WinEnableWindow(Owner, 0);
  BDone := False; BOk := False; BRes := '';
  While Not BDone Do
    If WinGetMsg(Hab, LongInt(@Q), 0, 0, 0) = 0 Then BDone := True
    Else Dummy := WinDispatchMsg(Hab, LongInt(@Q));
  If Owner <> 0 Then Dummy := WinEnableWindow(Owner, 1);
  Dummy := WinDestroyWindow(BFrame);
  BFrame := 0; BClient := 0;
  If Owner <> 0 Then Dummy := WinSetActiveWindow(HWND_DESKTOP, Owner);
  Hps := SH; PH := SP;
  If BOk Then
  Begin
    Path := BRes;
    Browse := True;
  End;
End;

{ ==================================================================== }
{ Commandes du carnet                                                   }
{ ==================================================================== }

Procedure ShowHelp;
Begin
  MClr;
  Case Page Of
    0 : MAddS('Volume : le volume g'#130'n'#130'ral, la balance et "Couper le son" valent pour tout le syst'#138'me. ' +
              'Son num'#130'rique : tout ce que joue MDM.DLL (programmes, jeux, sons du syst'#138'me), r'#130'gl'#130' ' +
              'par MDM.DLL ; Synth'#130', CD, Ligne, Micro : m'#130'langeur de la carte (gris'#130' si la carte ne ' +
              'l''a pas). ');
    1 : MAddS(#144'galiseur : dix bandes d''une octave, de 31 Hz '#133' 16 kHz, de -12 '#133' +12 dB, et la ' +
              'pr'#130'amplification (Pr'#130') ; appliqu'#130' en temps r'#130'el par MDM.DLL '#133' tout le son. Les ' +
              'pr'#130'r'#130'glages placent les bandes ; une bande '#133' 0 dB ne co'#155'te rien au processeur. ');
    2 : MAddS('Sons : choisir un '#130'v'#130'nement, puis '#144'couter, Parcourir... (un fichier .WAV), Aucun ' +
              'ou Par d'#130'faut ; le fichier peut aussi '#136'tre tap'#130' (Entr'#130'e). Les sons sont jou'#130's ' +
              'par MDM.DLL, m'#136'l'#130's au son en cours ; sans carte, un bip du haut-parleur. ');
  Else
    MAddS('Mat'#130'riel : carte trouv'#130'e par MDM.DLL et son pilote, voies de son m'#130'langeur. Son d''essai : ' +
          'accord de trois notes (le format de la carte s''affiche). D'#130'tecter '#133' nouveau : apr'#138's un ' +
          'changement de carte ou de CONFIG.SYS (SET AUDIODRIVER, BLASTER). ');
  End;
  MAddS('Clavier : Tab, fl'#138'ches et Ctrl+fl'#138'ches sur un curseur, Pg.Suiv./Pg.Pr'#130'c. : page suivante ' +
        'ou pr'#130'c'#130'dente (ou clic sur un onglet), ' +
        'Alt + lettre soulign'#130'e, '#144'chap : fermer.');
  Dummy := MShow(Frame, 'Aide - ' + AppName, MB_OK Or MB_INFORMATION);
End;

Procedure ApplyPreset(P : LongInt);
Var K, M : LongInt;
Begin
  If (P < 0) Or (P >= NPRESET) Then Exit;
  M := 0;
  For K := 0 To 9 Do
  Begin
    MixPut(MX_EQ0 + K, PresetDb[P, K]);
    If PresetDb[P, K] > M Then M := PresetDb[P, K];
  End;
  MixPut(MX_PREAMP, -((M + 1) Div 2));
  MixPut(MX_EQON, 1);
  For K := 0 To NSl - 1 Do
  Begin
    If (SlId[K] >= ID_BAND0) And (SlId[K] <= ID_BAND0 + 9) Then SlV[K] := PresetDb[P, SlId[K] - ID_BAND0];
    If SlId[K] = ID_PRE Then SlV[K] := -((M + 1) Div 2);
    Dummy := WinInvalidateRect(SlH[K], 0, 0);
    DrawVal(K);
  End;
  For K := 0 To NCt - 1 Do
    If WinWindowFromID(Client, ID_EQON) = CtH[K] Then Dummy := WinSendMsg(CtH[K], BM_SETCHECK, 1, 0);
End;

Procedure DoCommand(Id : LongInt);
Var K, R : LongInt; S : String;
Begin
  Case Id Of
    ID_UNDO :
      Begin
        For K := 0 To MX_N - 1 Do MixPut(K, UndoMix[K]);
        If Page = 2 Then
          For K := 0 To NSYSEV - 1 Do EvFileSet(K, UndoFile[K]);
        BuildPage;
        Dummy := WinInvalidateRect(Client, 0, 1);
      End;
    ID_DEFAULT :
      Begin
        If Page = 0 Then
        Begin
          MixPut(MX_MASTER, 80); MixPut(MX_BAL, 50); MixPut(MX_MUTE, 0); MixPut(MX_WAVE, 100);
          MixPut(MX_SYNTH, 80); MixPut(MX_CD, 80); MixPut(MX_LINE, 60); MixPut(MX_MIC, 0);
        End
        Else If Page = 1 Then
        Begin
          MixPut(MX_EQON, 0); MixPut(MX_PREAMP, 0);
          For K := 0 To 9 Do MixPut(MX_EQ0 + K, 0);
        End;
        BuildPage;
        Dummy := WinInvalidateRect(Client, 0, 1);
      End;
    ID_HELP : ShowHelp;
    ID_PLAY :
      Begin
        S := '';
        If EvFile <> 0 Then S := GetText(EvFile);
        If S = '' Then S := EvFileGet(EvSel);
        If S = '' Then Exit;
        PutZ(LongInt(@TxtBuf), S);
        R := MdmSysSound(-1, LongInt(@TxtBuf));
        If R = 5053 Then
        Begin
          Dummy := WinAlarm(HWND_DESKTOP, 0);
          MClr;
          MAddS('Aucune carte son : le son ne peut pas '#136'tre jou'#130' (voir la page Mat'#130'riel).');
          Dummy := MShow(Frame, AppName, MB_OK Or MB_WARNING);
        End
        Else If (R <> 0) And (R <> 2) Then
        Begin
          MClr;
          MAddS('Fichier son introuvable ou illisible (WAV PCM 8 ou 16 bits) : ' + S);
          Dummy := MShow(Frame, AppName, MB_OK Or MB_WARNING);
        End;
      End;
    ID_BROWSE :
      Begin
        S := EvFileGet(EvSel);
        If S = '' Then S := 'C:\';
        Modal := True;
        If Browse(Frame, S) Then
        Begin
          EvFileSet(EvSel, S);
          FillEvents;
          ShowEvFile;
        End;
        Modal := False;
      End;
    ID_NONE :
      Begin
        EvFileSet(EvSel, '');
        FillEvents;
        ShowEvFile;
      End;
    ID_DEF1 :
      Begin
        Dummy := MdmSoundFile(EvSel, 0, 0, 2);
        FillEvents;
        ShowEvFile;
      End;
    ID_TEST : PlayTest;
    ID_DETECT :
      Begin
        TxtBuf[0] := 0;
        Dummy := MdmDetect(LongInt(@TxtBuf), 250);
        FmtRate := 0;
        CardRefresh;
        Dummy := WinInvalidateRect(Client, 0, 1);
      End;
  End;
End;

Procedure DoControl(Id, Code : LongInt);
Var K : LongInt;
Begin
  If Busy <> 0 Then Exit;
  Case Id Of
    ID_MUTE : If Code = BN_CLICKED Then MixPut(MX_MUTE, Ord(Checked(WinWindowFromID(Client, ID_MUTE))));
    ID_EQON : If Code = BN_CLICKED Then
              Begin
                MixPut(MX_EQON, Ord(Checked(WinWindowFromID(Client, ID_EQON))));
                Dummy := MdmMixer(8, 0, 0);
                DrawCpu;
              End;
    ID_SYSON : If Code = BN_CLICKED Then MixPut(MX_SYSON, Ord(Checked(WinWindowFromID(Client, ID_SYSON))));
    ID_PRESET :
      If (Code = LN_SELECT) Or (Code = LN_ENTER) Then
      Begin
        K := WinSendMsg(WinWindowFromID(Client, ID_PRESET), LM_QUERYSELECTION, -1, 0);
        ApplyPreset(K);
        Dummy := MdmMixer(8, 0, 0);
      End;
    ID_EVLIST :
      If Code = LN_SELECT Then
      Begin
        K := WinSendMsg(EvList, LM_QUERYSELECTION, -1, 0);
        If (K >= 0) And (K < NSYSEV) Then
        Begin
          EvSel := K;
          ShowEvFile;
        End;
      End
      Else If Code = LN_ENTER Then DoCommand(ID_PLAY);
  End;
End;

{ Alt + lettre : controle de la page ; rend vrai si trouve }
Function DoMnem(C : Char) : Boolean;
Var K : LongInt;
Begin
  DoMnem := False;
  C := UpCase(C);
  If C = #130 Then C := #144;
  For K := 0 To NCt - 1 Do
    If CtKey[K] = C Then
    Begin
      Dummy := WinSetFocus(HWND_DESKTOP, CtH[K]);
      DoMnem := True;
      Exit;
    End;
End;

Function MainProc(H, Msg, Mp1, Mp2 : LongInt) : LongInt;
{ la touche tapee s'appelle Cc et non Ch : Pascal ne distingue pas les
  majuscules, une variable Ch masquait la constante CH (hauteur de la
  zone cliente) et le clic sur un onglet etait compare a une valeur au
  hasard (demande 188) }
Var Fl, Vk, Cc, K, X, Y, Fo : LongInt; S : String;
Begin
  MainProc := 0;
  Case Msg Of
    WM_PAINT : NbPaint(H);
    WM_ERASEBACKGROUND : MainProc := 0;
    WM_TIMER :
      Begin
        If Mp1 = TM_SAVE Then
        Begin
          Dummy := WinStopTimer(Hab, H, TM_SAVE);
          SaveNow;
        End
        Else If Mp1 = TM_LOAD Then
        Begin
          { page Egaliseur : part du processeur }
          If (Page = 1) And (MixGet(MX_EQON) <> 0) Then
          Begin
            EqCpu := MdmMixer(6, 0, 0);
            DrawCpu;
          End;
        End
        Else If Mp1 = TM_TEST Then
        Begin
          CardRefresh;
          If (Page = 3) And (FmtRate > 0) Then Dummy := WinInvalidateRect(Client, 0, 0);
          If MdmState = 0 Then
          Begin
            Dummy := WinStopTimer(Hab, H, TM_TEST);
            If TestOn <> 0 Then Dummy := MdmVolume(TestOld);
            TestOn := 0;
          End;
        End;
      End;
    WM_BUTTON1DOWN :
      Begin
        X := SLo16(Mp1); Y := CH - 1 - SHi16(Mp1);
        For K := 0 To NPAGE - 1 Do
          If (X > PR) And (X < CW - 6) And (Y >= 14 + K * 30) And (Y <= 38 + K * 30) And (K <> Page) Then
          Begin
            ShowPage(K);
            Exit;
          End;
        MainProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
      End;
    WM_COMMAND : If Not Modal Then DoCommand(Lo16(Mp1));
    WM_CONTROL : If Not Modal Then DoControl(Lo16(Mp1), Hi16(Mp1));
    WM_CHAR :
      Begin
        Fl := Lo16(Mp1); Vk := Hi16(Mp2); Cc := Lo16(Mp2);
        If (Fl And KC_KEYUP) <> 0 Then MainProc := WinDefWindowProc(H, Msg, Mp1, Mp2)
        Else If ((Fl And KC_VIRTUALKEY) <> 0) And (Vk = VK_F1) Then ShowHelp
        Else If ((Fl And KC_VIRTUALKEY) <> 0) And (Vk = VK_ESC) Then Dummy := WinPostMsg(H, WM_CLOSE, 0, 0)
        Else If ((Fl And KC_VIRTUALKEY) <> 0) And ((Fl And (KC_CTRL Or KC_ALT)) <> 0) And (Vk = VK_PAGEDOWN) Then
          ShowPage((Page + 1) Mod NPAGE)
        Else If ((Fl And KC_VIRTUALKEY) <> 0) And ((Fl And (KC_CTRL Or KC_ALT)) <> 0) And (Vk = VK_PAGEUP) Then
          ShowPage((Page + NPAGE - 1) Mod NPAGE)
        Else If ((Fl And KC_ALT) <> 0) And ((Fl And KC_CHAR) <> 0) And (Cc > 32) And DoMnem(Chr(Cc And 255)) Then
          MainProc := 1
        Else If (Page = 2) And ((Fl And KC_VIRTUALKEY) <> 0) And ((Vk = VK_ENTER) Or (Vk = VK_NEWLINE)) And
                (WinQueryFocus(HWND_DESKTOP) = EvFile) And (EvFile <> 0) Then
        Begin
          S := GetText(EvFile);
          EvFileSet(EvSel, S);
          FillEvents;
          DoCommand(ID_PLAY);
        End
        Else
        Begin
          { Tab sans controle qui a le focus : premier controle }
          Fo := WinQueryFocus(HWND_DESKTOP);
          If ((Fl And KC_VIRTUALKEY) <> 0) And ((Vk = VK_TAB) Or (Vk = VK_BACKTAB)) And ((Fo = H) Or (Fo = Frame)) And
             (NCt > 0) Then Dummy := WinSetFocus(HWND_DESKTOP, CtH[0])
          Else MainProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
        End;
      End;
    WM_CLOSE :
      If Not Modal Then
      Begin
        SaveNow;
        Dummy := WinPostMsg(H, WM_QUIT, 0, 0);
      End;
  Else
    MainProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
  End;
End;

{ ==================================================================== }
{ Fenetre Volume (/VOLUME, bouton du LaunchPad)                         }
{ ==================================================================== }

Procedure VolPaint(H : LongInt);
Var K : LongInt;
Begin
  Hps := WinBeginPaint(H, 0, 0);
  PH := VH;
  FBar(0, 0, VW - 1, VH - 1, CLR_PALEGRAY);
  { haut-parleur }
  FBar(14, 24, 21, 35, CLR_DARKGRAY);
  For K := 0 To 8 Do FBar(22 + K, 24 - K, 22 + K, 35 + K, CLR_DARKGRAY);
  For K := 0 To 2 Do
  Begin
    FBar(36 + K * 5, 22 - K * 2, 36 + K * 5, 37 + K * 2, CLR_DARKBLUE);
  End;
  OutMn(56, 4, '~G'#130'n'#130'ral', CLR_BLACK);
  Dummy := WinEndPaint(Hps);
  For K := 0 To NSl - 1 Do DrawVal(K);
End;

Function VolProc(H, Msg, Mp1, Mp2 : LongInt) : LongInt;
Var Fl, Vk, Ch : LongInt;
Begin
  VolProc := 0;
  Case Msg Of
    WM_PAINT : VolPaint(H);
    WM_ERASEBACKGROUND : VolProc := 0;
    WM_TIMER :
      If Mp1 = TM_SAVE Then
      Begin
        Dummy := WinStopTimer(Hab, H, TM_SAVE);
        SaveNow;
      End;
    WM_CONTROL :
      If (Lo16(Mp1) = ID_VMUTE) And (Hi16(Mp1) = BN_CLICKED) Then
        MixPut(MX_MUTE, Ord(Checked(WinWindowFromID(H, ID_VMUTE))));
    WM_CHAR :
      Begin
        Fl := Lo16(Mp1); Vk := Hi16(Mp2); Ch := Lo16(Mp2);
        If ((Fl And KC_KEYUP) = 0) And ((Fl And KC_VIRTUALKEY) <> 0) And (Vk = VK_ESC) Then
          Dummy := WinPostMsg(H, WM_CLOSE, 0, 0)
        Else If ((Fl And KC_KEYUP) = 0) And ((Fl And KC_ALT) <> 0) And ((Fl And KC_CHAR) <> 0) And (Ch > 32) And
                DoMnem(Chr(Ch And 255)) Then VolProc := 1
        Else VolProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
      End;
    WM_CLOSE :
      Begin
        SaveNow;
        Dummy := WinPostMsg(H, WM_QUIT, 0, 0);
      End;
  Else
    VolProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
  End;
End;

{ ==================================================================== }
{ Essais (/TEST, resultats sur COM1)                                    }
{ ==================================================================== }

{ attendre que la lecture atteigne T dixiemes de seconde (44 100 Hz,
  16 bits mono) }
Procedure WaitPos(T : LongInt);
Var K, P : LongInt;
Begin
  K := 0;
  Repeat
    P := MdmPosition;
    If P >= (T * 4410) * 2 Then Exit;
    Dummy := DosSleep(20);
    Inc(K);
  Until (K > 2000) Or (P < 0);
End;

Procedure TSet(K, V : LongInt; S : String; T : LongInt);
Begin
  WaitPos(T);
  Dummy := MdmMixer(1, K, V);
  ComOut('  ' + IStr(T Div 10) + ' s : ' + S);
End;

Procedure RunTests;
Var N, K, Bytes, Buf, P0, P1, P2, I0, I1, I2, V : LongInt; Sv : Array[0..MX_N - 1] Of LongInt;
    Tb : Array[0..4095] Of LongInt; P : PBytes; R : LongInt;
Begin
  ComOut('SOUND /TEST : debut');
  TxtBuf[0] := 0;
  K := MdmAudioInfo(LongInt(@TxtBuf), 250);
  ComOut('  carte : ' + GetZ(LongInt(@TxtBuf)) + ' (possibilites ' + IStr(K) + ')');
  ComOut('  melangeur de la carte (voies) : ' + IStr(MdmMixer(4, 0, 0)));
  For K := 0 To MX_N - 1 Do Sv[K] := MdmMixer(0, K, 0);
  If MdmAudioInfo(0, 0) = 0 Then
  Begin
    K := MdmSysSound(2, 0);
    ComOut('  sans carte : MDMSYSSOUND rend ' + IStr(K) + ' (5053 attendu : bip de PMWIN)');
    ComOut('SOUND /TEST : fin');
    Exit;
  End;
  Dummy := MdmMixer(5, 0, 0);
  Dummy := MdmMixer(1, MX_MASTER, 100);
  { son d'essai : 20 s, 44 100 Hz, 16 bits mono, 62 Hz + 1 kHz + 8 kHz }
  N := 44100 * 20; Bytes := N * 2; Buf := 0;
  If DosAllocMem(LongInt(@Buf), Bytes + 64, $13) <> 0 Then
  Begin
    ComOut('  memoire insuffisante');
    Exit;
  End;
  For K := 0 To 4095 Do Tb[K] := Round(7000.0 * Sin(2.0 * Pi * K / 4096.0));
  P0 := 0; P1 := 0; P2 := 0;
  { phase sur 31 bits : 4096 entrees x 2^19 }
  I0 := Round(62.0 / 44100.0 * 4294967296.0 / 2.0);
  I1 := Round(1000.0 / 44100.0 * 4294967296.0 / 2.0);
  I2 := Round(8000.0 / 44100.0 * 4294967296.0 / 2.0);
  P := Pointer(Buf);
  For K := 0 To N - 1 Do
  Begin
    V := Tb[(P0 Shr 19) And 4095] + Tb[(P1 Shr 19) And 4095] + Tb[(P2 Shr 19) And 4095];
    P^[K * 2] := V And 255;
    P^[K * 2 + 1] := (V Shr 8) And 255;
    P0 := (P0 + I0) And $7FFFFFFF; P1 := (P1 + I1) And $7FFFFFFF; P2 := (P2 + I2) And $7FFFFFFF;
  End;
  Dummy := MdmVolume(100);
  R := MdmPlay(Buf, Bytes, 44100, 16, 1);
  ComOut('  lecture : MDMPLAY rend ' + IStr(R));
  If R <> 0 Then Exit;
  ComOut('  0 s : reference (general 100, son numerique 100)');
  TSet(MX_MASTER, 50, 'general 50 (-12 dB attendu)', 20);
  TSet(MX_MASTER, 100, 'general 100', 40);
  Dummy := MdmMixer(1, MX_MUTE, 1); ComOut('  4 s : coupure du son');
  TSet(MX_MUTE, 0, 'fin de la coupure', 60);
  Dummy := MdmMixer(1, MX_BAL, 0); ComOut('  6 s : balance a gauche');
  TSet(MX_BAL, 100, 'balance a droite', 80);
  TSet(MX_BAL, 50, 'balance au centre', 100);
  Dummy := MdmMixer(1, MX_WAVE, 70); ComOut('  10 s : son numerique 70 (-6,2 dB attendu)');
  TSet(MX_WAVE, 100, 'son numerique 100', 120);
  For K := 0 To 9 Do Dummy := MdmMixer(1, MX_EQ0 + K, 0);
  Dummy := MdmMixer(1, MX_EQ0 + 5, 12);
  Dummy := MdmMixer(1, MX_EQON, 1); ComOut('  12 s : egaliseur, 1 kHz +12 dB');
  WaitPos(140);
  For K := 0 To 9 Do Dummy := MdmMixer(1, MX_EQ0 + K, PresetDb[6, K]);
  Dummy := MdmMixer(1, MX_PREAMP, -5);
  ComOut('  14 s : prereglage Graves + (31 Hz +9, 62 Hz +8, 125 Hz +6...), preampli -5 dB');
  WaitPos(160);
  For K := 0 To 9 Do Dummy := MdmMixer(1, MX_EQ0 + K, PresetDb[1, K]);
  Dummy := MdmMixer(1, MX_PREAMP, -3);
  Dummy := MdmMixer(8, 0, 0);
  ComOut('  16 s : prereglage Rock (10 bandes actives), preampli -3 dB');
  WaitPos(179);
  ComOut('  egaliseur : ' + IStr(MdmMixer(9, 0, 0)) + ' etages a ' + IStr(MdmMixer(10, 0, 0)) + ' Hz, ' +
         IStr(MdmMixer(6, 0, 0)) + ' pour mille du processeur ; remplissage de la carte : ' +
         IStr(MdmMixer(7, 0, 0)) + ' pour mille');
  TSet(MX_EQON, 0, 'egaliseur arrete', 180);
  Dummy := MdmMixer(8, 0, 0);
  WaitPos(182);
  PutZ(LongInt(@TxtBuf), 'C:\SYSINFO.WAV');
  K := MdmSysSound(-1, LongInt(@TxtBuf));
  ComOut('  18,2 s : son du systeme en superposition (MDMSYSSOUND rend ' + IStr(K) + ')');
  WaitPos(199);
  ComOut('  sans egaliseur : remplissage de la carte ' + IStr(MdmMixer(7, 0, 0)) + ' pour mille');
  K := 0;
  While (MdmState <> 0) And (K < 300) Do
  Begin
    Dummy := DosSleep(20);
    Inc(K);
  End;
  Dummy := DosSleep(1000);
  K := MdmSysSound(-1, LongInt(@TxtBuf));
  ComOut('  son du systeme seul (MDMSYSSOUND rend ' + IStr(K) + ')');
  Dummy := DosSleep(1500);
  K := MdmSysSound(2, 0);
  ComOut('  evenement 2 (avertissement) : MDMSYSSOUND rend ' + IStr(K));
  Dummy := DosSleep(1500);
  { reglages d'OS2.INI remis }
  Dummy := MdmMixer(3, 0, 0);
  Dummy := MdmVolume(80);
  ComOut('SOUND /TEST : fin');
End;

{ ==================================================================== }
{ Ligne de commande (demande 189) : SOUND /? et les reglages            }
{ ==================================================================== }

{ Les reglages sont d'abord faits dans une copie (CliV) : si un
  parametre est faux, rien n'est change ; sinon seules les valeurs qui
  different sont envoyees a MDM.DLL, puis ecrites dans OS2.INI. }

Var
  CliV, CliOld : Array[0..MX_N - 1] Of LongInt;
  CliErr : Boolean;

Procedure CliMsg(S : String);
Begin
  WriteLn(S);
End;

Procedure CliBad(S : String);
Begin
  If Not CliErr Then CliMsg('SOUND : ' + S);
  CliErr := True;
End;

Function OnOff(V : LongInt) : String;
Begin
  If V <> 0 Then OnOff := 'oui' Else OnOff := 'non';
End;

Procedure CliHelp;
Begin
  { 21 lignes de 79 colonnes au plus : tient dans un ecran de 25 lignes }
  CliMsg('SOUND [/PAGE:n]   carnet Son (page 1 Volume, 2 '#144'galiseur, 3 Sons, 4 Mat'#130'riel)');
  CliMsg('SOUND /VOLUME     petite fen'#136'tre Volume (bouton du LaunchPad)');
  CliMsg('SOUND r'#130'glages... change les r'#130'glages sans fen'#136'tre, puis affiche l'''#130'tat :');
  CliMsg('  /GENERAL:n  (ou /VOL:n)  volume g'#130'n'#130'ral, 0 '#133' 100');
  CliMsg('  /BALANCE:n              0 = gauche, 50 = centre, 100 = droite');
  CliMsg('  /MUET[:OUI|NON]         couper ou rendre le son');
  CliMsg('  /NUMERIQUE:n /SYNTHE:n /CD:n /LIGNE:n /MICRO:n   volume d''une source');
  CliMsg('  /EGALISEUR:OUI|NON      activer l'''#130'galiseur');
  CliMsg('  /PREAMPLI:n             pr'#130'amplification, -12 '#133' +12 dB');
  CliMsg('  /EQ:b1,b2,...,b10       les dix bandes (31 Hz '#133' 16 kHz), -12 '#133' +12 dB');
  CliMsg('  /BANDE:f:n              une bande : f = 31 62 125 250 500 1k 2k 4k 8k 16k');
  CliMsg('  /PREREGLAGE:nom         Plat Rock Pop Jazz Classique Voix Graves+ Aigus+');
  CliMsg('  /SONS:OUI|NON           sons du syst'#138'me ; /VOLSONS:n leur volume');
  CliMsg('  /DEFAUT                 volumes et '#130'galiseur d''origine');
  CliMsg('  /ETAT                   affiche les r'#130'glages sans rien changer');
  CliMsg('Un volume pr'#130'c'#130'd'#130' de + ou - est relatif : /GENERAL:+10, /GENERAL:-10.');
  CliMsg('Exemples : SOUND /GENERAL:60 /BALANCE:50   SOUND /PREREGLAGE:ROCK');
  CliMsg('           SOUND /EQ:4,3,2,0,0,0,0,2,3,4   SOUND /BANDE:1K:-3 /MUET:NON');
  CliMsg('SOUND /TEST : essai sans fen'#136'tre (r'#130'sultats sur COM1) ; SOUND /? : cette aide.');
End;

Procedure CliState;
Var K : LongInt; S : String;
Begin
  CliMsg('Son - r'#130'glages (MDM.DLL) :');
  CliMsg('  Volume g'#130'n'#130'ral : ' + IStr(MixGet(MX_MASTER)) + ' %   balance : ' + IStr(MixGet(MX_BAL)) +
         '   muet : ' + OnOff(MixGet(MX_MUTE)));
  CliMsg('  Sources : num'#130'rique ' + IStr(MixGet(MX_WAVE)) + ' %, synth'#130' ' + IStr(MixGet(MX_SYNTH)) +
         ' %, CD ' + IStr(MixGet(MX_CD)) + ' %, ligne ' + IStr(MixGet(MX_LINE)) + ' %, micro ' +
         IStr(MixGet(MX_MIC)) + ' %');
  CliMsg('  '#144'galiseur : ' + OnOff(MixGet(MX_EQON)) + ', pr'#130'amplification ' + DbStr(MixGet(MX_PREAMP)) + ' dB');
  S := '  Bandes (dB) :';
  For K := 0 To 4 Do S := S + ' ' + EqLabel[K] + ' ' + DbStr(MixGet(MX_EQ0 + K)) + ',';
  CliMsg(S);
  S := '               ';
  For K := 5 To 9 Do
  Begin
    S := S + ' ' + EqLabel[K] + ' ' + DbStr(MixGet(MX_EQ0 + K));
    If K < 9 Then S := S + ',';
  End;
  CliMsg(S);
  CliMsg('  Sons du syst'#138'me : ' + OnOff(MixGet(MX_SYSON)) + ', volume ' + IStr(MixGet(MX_SYSVOL)) + ' %');
End;

{ entier signe ; Ok faux si le texte n'est pas un nombre }
Function CliInt(A : String; Var V : LongInt) : Boolean;
Var C : Integer;
Begin
  V := 0;
  If (A <> '') And (A[1] = '+') Then Delete(A, 1, 1);
  If A = '' Then
  Begin
    CliInt := False;
    Exit;
  End;
  Val(A, V, C);
  CliInt := C = 0;
End;

{ volume 0 a 100, absolu ou relatif (+n, -n) }
Procedure CliVol(K : LongInt; Nom, A : String);
Var V : LongInt;
Begin
  If Not CliInt(A, V) Then
  Begin
    CliBad(Nom + ' : nombre attendu (0 '#133' 100), et non "' + A + '".');
    Exit;
  End;
  If (A[1] = '+') Or (A[1] = '-') Then
  Begin
    V := CliV[K] + V;
    If V < 0 Then V := 0;
    If V > 100 Then V := 100;
  End
  Else If (V < 0) Or (V > 100) Then
  Begin
    CliBad(Nom + ' : ' + IStr(V) + ' hors de 0 '#133' 100.');
    Exit;
  End;
  CliV[K] := V;
End;

{ dB de -12 a +12 }
Procedure CliDb(K : LongInt; Nom, A : String);
Var V : LongInt;
Begin
  If Not CliInt(A, V) Then CliBad(Nom + ' : nombre de dB attendu (-12 '#133' +12), et non "' + A + '".')
  Else If (V < -12) Or (V > 12) Then CliBad(Nom + ' : ' + DbStr(V) + ' dB hors de -12 '#133' +12.')
  Else CliV[K] := V;
End;

{ OUI/NON (vide = OUI) }
Procedure CliYes(K : LongInt; Nom, A : String);
Begin
  If (A = '') Or (A = 'OUI') Or (A = 'O') Or (A = 'ON') Or (A = '1') Or (A = 'YES') Then CliV[K] := 1
  Else If (A = 'NON') Or (A = 'N') Or (A = 'OFF') Or (A = '0') Or (A = 'NO') Then CliV[K] := 0
  Else CliBad(Nom + ' : OUI ou NON attendu, et non "' + A + '".');
End;

{ bande : 31 ... 16K, ou 1 a 10 }
Function CliBand(A : String) : LongInt;
Var K, V : LongInt;
Begin
  CliBand := -1;
  For K := 0 To 9 Do
    If A = UpStr(EqLabel[K]) Then CliBand := K;
  If (A = '16000') Then CliBand := 9;
  If (A = '1000') Then CliBand := 5;
  If (A = '2000') Then CliBand := 6;
  If (A = '4000') Then CliBand := 7;
  If (A = '8000') Then CliBand := 8;
  If (A = '63') Then CliBand := 1;
  If CliInt(A, V) And (V >= 1) And (V <= 10) Then CliBand := V - 1;
End;

Function NoSpace(S : String) : String;
Var R : String; K : LongInt;
Begin
  R := '';
  For K := 1 To Length(S) Do
    If S[K] <> ' ' Then R := R + S[K];
  NoSpace := R;
End;

{ rend le code de sortie : 0 bon, 1 erreur }
Function RunCli : LongInt;
Var K, J, P, M, B : LongInt; S, Nom, A, T : String; Show : Boolean;
Begin
  CliErr := False; Show := False;
  For K := 0 To MX_N - 1 Do
  Begin
    CliOld[K] := MixGet(K);
    CliV[K] := CliOld[K];
  End;
  For K := 1 To ParamCount Do
  Begin
    S := UpStr(ParamStr(K));
    P := Pos(':', S);
    If P > 0 Then
    Begin
      Nom := Copy(S, 1, P - 1);
      A := Copy(S, P + 1, 255);
    End
    Else
    Begin
      Nom := S;
      A := '';
    End;
    If (Nom = '/TEST') Or (Nom = '/VOLUME') Or (Nom = '/PAGE') Then
      CliBad(Nom + ' ne se combine pas avec les r'#130'glages.')
    Else If (Nom = '/GENERAL') Or (Nom = '/VOL') Then CliVol(MX_MASTER, 'Volume g'#130'n'#130'ral', A)
    Else If Nom = '/BALANCE' Then CliVol(MX_BAL, 'Balance', A)
    Else If (Nom = '/MUET') Or (Nom = '/MUTE') Then CliYes(MX_MUTE, 'Muet', A)
    Else If Nom = '/NUMERIQUE' Then CliVol(MX_WAVE, 'Son num'#130'rique', A)
    Else If Nom = '/SYNTHE' Then CliVol(MX_SYNTH, 'Synth'#130, A)
    Else If Nom = '/CD' Then CliVol(MX_CD, 'CD audio', A)
    Else If Nom = '/LIGNE' Then CliVol(MX_LINE, 'Ligne', A)
    Else If Nom = '/MICRO' Then CliVol(MX_MIC, 'Micro', A)
    Else If Nom = '/EGALISEUR' Then CliYes(MX_EQON, #144'galiseur', A)
    Else If Nom = '/PREAMPLI' Then CliDb(MX_PREAMP, 'Pr'#130'amplification', A)
    Else If Nom = '/EQ' Then
    Begin
      { dix valeurs separees par des virgules }
      J := 0;
      A := A + ',';
      While (A <> '') And Not CliErr Do
      Begin
        P := Pos(',', A);
        T := Copy(A, 1, P - 1);
        Delete(A, 1, P);
        If J > 9 Then CliBad('/EQ : plus de dix bandes.')
        Else CliDb(MX_EQ0 + J, 'Bande ' + EqLabel[J], T);
        Inc(J);
      End;
      If Not CliErr And (J <> 10) Then CliBad('/EQ : dix bandes attendues (' + IStr(J) + ' donn'#130'es).');
    End
    Else If Nom = '/BANDE' Then
    Begin
      P := Pos(':', A);
      If P = 0 Then CliBad('/BANDE:f:n attendu (ex. /BANDE:1K:+3).')
      Else
      Begin
        B := CliBand(Copy(A, 1, P - 1));
        If B < 0 Then CliBad('/BANDE : bande "' + Copy(A, 1, P - 1) + '" inconnue (31 62 125 250 500 1K 2K 4K 8K 16K).')
        Else CliDb(MX_EQ0 + B, 'Bande ' + EqLabel[B], Copy(A, P + 1, 255));
      End;
    End
    Else If Nom = '/PREREGLAGE' Then
    Begin
      B := -1;
      For J := 0 To NPRESET - 1 Do
        If NoSpace(A) = NoSpace(UpStr(PresetName[J])) Then B := J;
      If B < 0 Then CliBad('pr'#130'r'#130'glage "' + A + '" inconnu (Plat Rock Pop Jazz Classique Voix Graves+ Aigus+).')
      Else
      Begin
        M := 0;
        For J := 0 To 9 Do
        Begin
          CliV[MX_EQ0 + J] := PresetDb[B, J];
          If PresetDb[B, J] > M Then M := PresetDb[B, J];
        End;
        CliV[MX_PREAMP] := -((M + 1) Div 2);
        CliV[MX_EQON] := 1;
      End;
    End
    Else If Nom = '/SONS' Then CliYes(MX_SYSON, 'Sons du syst'#138'me', A)
    Else If Nom = '/VOLSONS' Then CliVol(MX_SYSVOL, 'Volume des sons', A)
    Else If (Nom = '/DEFAUT') Or (Nom = '/DEFAULT') Then
    Begin
      CliV[MX_MASTER] := 80; CliV[MX_BAL] := 50; CliV[MX_MUTE] := 0; CliV[MX_WAVE] := 100;
      CliV[MX_SYNTH] := 80; CliV[MX_CD] := 80; CliV[MX_LINE] := 60; CliV[MX_MIC] := 0;
      CliV[MX_EQON] := 0; CliV[MX_PREAMP] := 0;
      For J := 0 To 9 Do CliV[MX_EQ0 + J] := 0;
    End
    Else If (Nom = '/ETAT') Or (Nom = '/STATUS') Then Show := True
    Else CliBad('param'#138'tre inconnu : ' + ParamStr(K) + ' (SOUND /? pour l''aide).');
    If CliErr Then
    Begin
      CliMsg('Aucun r'#130'glage n''a '#130't'#130' chang'#130'.');
      RunCli := 1;
      Exit;
    End;
  End;
  M := 0;
  For K := 0 To MX_N - 1 Do
    If CliV[K] <> CliOld[K] Then
    Begin
      Dummy := MdmMixer(1, K, CliV[K]);
      Inc(M);
    End;
  If M > 0 Then Dummy := MdmMixer(2, 0, 0);
  CliState;
  If (M = 0) And Not Show Then CliMsg('(aucun changement)');
  RunCli := 0;
End;

{ ==================================================================== }
{ Programme principal                                                   }
{ ==================================================================== }

Var
  Fl, K : LongInt;
  S : String;
  TestMode, HelpMode, CliMode : Boolean;

BEGIN
  TestMode := False; VolMode := False; StartPage := 0; HelpMode := False; CliMode := False;
  Frame := 0; Client := 0; NSl := 0; NCt := 0; SlDrag := -1; Busy := 0; Modal := False;
  EvSel := 0; EvList := 0; EvFile := 0; TestBuf := 0; TestOn := 0; FmtRate := 0; Dirty := False;
  For K := 1 To ParamCount Do
  Begin
    S := UpStr(ParamStr(K));
    If S = '/TEST' Then TestMode := True
    Else If S = '/VOLUME' Then VolMode := True
    Else If Copy(S, 1, 6) = '/PAGE:' Then StartPage := Ord(S[7]) - 49
    Else If (S = '/?') Or (S = '-?') Or (S = '/H') Or (S = '/AIDE') Then HelpMode := True
    Else CliMode := True;
  End;
  { SOUND /? : aide ; SOUND /GENERAL:60 ... : reglages sans fenetre (demande 189) }
  If HelpMode Then
  Begin
    CliHelp;
    Halt(0);
  End;
  If CliMode Then Halt(RunCli);
  If TestMode Then
  Begin
    RunTests;
    Halt(0);
  End;
  If (StartPage < 0) Or (StartPage >= NPAGE) Then StartPage := 0;
  For K := 0 To MX_N - 1 Do UndoMix[K] := MdmMixer(0, K, 0);
  For K := 0 To NSYSEV - 1 Do UndoFile[K] := EvFileGet(K);
  Hab := WinInitialize(0);
  Hmq := WinCreateMsgQueue(Hab, 64);
  Dummy := WinRegisterClass(Hab, Z('SonCarnet'), LongInt(@MainProc), 0, 0);
  Dummy := WinRegisterClass(Hab, Z('SonVolume'), LongInt(@VolProc), 0, 0);
  Dummy := WinRegisterClass(Hab, Z('SonCurseur'), LongInt(@SliderProc), 0, 0);
  Dummy := WinRegisterClass(Hab, Z('SonBrowse'), LongInt(@BrowseProc), 0, 0);
  If VolMode Then
  Begin
    Fl := FCF_TITLEBAR Or FCF_SYSMENU Or FCF_DLGBORDER Or FCF_TASKLIST;
    Frame := WinCreateStdWindow(HWND_DESKTOP, 0, LongInt(@Fl), Z('SonVolume'), Z2('Volume'), 0, 0, 0, LongInt(@Client));
    If Frame = 0 Then Halt(1);
    PageH := VH;
    Dummy := Slider(Client, VH, 80, 46, 28, 130, ID_VMASTER, 0, 100, MdmMixer(0, MX_MASTER, 0), True, False, '~G');
    { la valeur d'un curseur vertical est au-dessus : en %, pas en dB }
    SlVert[0] := True;
    Dummy := Check(Client, VH, 20, 196, 140, ID_VMUTE, '~Couper le son', MdmMixer(0, MX_MUTE, 0) <> 0);
    Place(Frame, VW, VH);
    Dummy := WinSetWindowPos(Frame, HWND_TOP, 8, 60, 0, 0, SWP_MOVE);
    Dummy := WinSetFocus(HWND_DESKTOP, SlH[0]);
  End
  Else
  Begin
    Fl := FCF_TITLEBAR Or FCF_SYSMENU Or FCF_MINBUTTON Or FCF_DLGBORDER Or FCF_TASKLIST;
    Frame := WinCreateStdWindow(HWND_DESKTOP, 0, LongInt(@Fl), Z('SonCarnet'), Z2(AppName + ' - Param'#138'tres'),
                                0, 0, 0, LongInt(@Client));
    If Frame = 0 Then Halt(1);
    Page := StartPage;
    BuildPage;
    Place(Frame, CW, CH);
    If NCt > 0 Then Dummy := WinSetFocus(HWND_DESKTOP, CtH[0]);
    Dummy := WinStartTimer(Hab, Client, TM_LOAD, 1000);
  End;
  { Pg.Prec. et Pg.Suiv. (avec ou sans Ctrl/Alt) changent de page du carnet,
    quel que soit le controle qui a le focus (curseur, case, bouton, liste) :
    la touche est prise ici, avant d'etre remise au controle (demande 188) ;
    pas dans la fenetre Volume ni pendant une boite modale }
  While WinGetMsg(Hab, LongInt(@Qmsg), 0, 0, 0) <> 0 Do
    If Not VolMode And Not Modal And (Qmsg[1] = WM_CHAR) And ((Lo16(Qmsg[2]) And KC_KEYUP) = 0) And
       ((Lo16(Qmsg[2]) And KC_VIRTUALKEY) <> 0) And
       ((Hi16(Qmsg[3]) = VK_PAGEUP) Or (Hi16(Qmsg[3]) = VK_PAGEDOWN)) And
       (WinIsChild(Qmsg[0], Frame) <> 0) Then
    Begin
      If Hi16(Qmsg[3]) = VK_PAGEDOWN Then ShowPage((Page + 1) Mod NPAGE)
      Else ShowPage((Page + NPAGE - 1) Mod NPAGE);
    End
    Else Dummy := WinDispatchMsg(Hab, LongInt(@Qmsg));
  SaveNow;
  If TestOn <> 0 Then Dummy := MdmVolume(TestOld);
  Dummy := WinDestroyWindow(Frame);
END.
