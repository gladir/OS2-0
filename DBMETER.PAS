{ @author: Sylvain Maltais (support@gladir.com)
  @created: 2026
  @website(https://www.gladir.com/os2-0)
  @abstract(Target: OS2PC -COS2)
  @description: DBMETER - Compteur de decibels : niveau sonore du micro, de
                l'entree ligne ou d'un fichier son (dossier Multimedia).
}

Program DBMETER;

{$R-,S-,I-}

{ Compilation : OS2PC DBMETER.PAS   (produit DBMETER.EXE)

  Application de Presentation Manager qui montre tout de suite le niveau en
  decibels du son recu au microphone ou a l'entree ligne (Line-In) de la
  carte son, ou contenu dans un fichier son, et le situe dans un tableau
  de comparaison des niveaux sonores de la vie courante (0 dB : seuil de
  l'audition ... 180 dB : lancement d'une fusee).

  Fenetre (632 x 420 points, apparence d'OS/2 Warp 3) :
    a gauche, le tableau de comparaison : 19 niveaux de 0 a 180 dB SPL,
      chacun avec un petit dessin (pixel art en couleurs du VGA, tableaux
      de chaines Ico plus bas), son niveau, son texte et la couleur de sa
      zone de risque auditif (vert : moins de 70 dB, jaune : 70 a 84 dB,
      orange : 85 a 119 dB, rouge : 120 dB et plus) ; la ligne du niveau
      courant est mise en evidence et un repere (triangle) montre la
      position exacte entre deux lignes ;
    a droite : la source et son format ; un afficheur noir a chiffres a
      sept segments (le niveau en dBFS, en dB SPL estime ou en LUFS, avec
      la virgule decimale francaise) et l'estimation en dB SPL ; deux
      vu-metres horizontaux (gauche, droite) gradues de -60 a 0 dBFS avec
      maintien de la crete ; le tableau des mesures (crete maximale, niveau
      RMS, crete vraie, decalage continu, sonie momentanee, court terme et
      integree, plage de sonie LRA, facteur de crete, echantillons
      ecretes) ; l'historique du niveau sonore (en direct : 10 s, 60 s ou
      5 min ; fichier : tout le fichier) ; une ligne d'etat.
  Le dessin se fait dans une image 8 bits en memoire (police 8 x 16 du VGA
  par VioGetFont ; petite police 5 x 7 des etiquettes, tableau Sm57 du
  source) recopiee par
  GpiDrawBits ; a la minuterie (50 ms), seules les zones qui changent sont
  recopiees, et rien n'est dessine hors de WM_PAINT quand un menu est
  ouvert ou que la fenetre n'est pas active (PM ne decoupe pas le dessin
  par les fenetres qui la recouvrent).

  Mesures (moteur An*, en reels doubles ; tous les formats sont ramenes a
  des echantillons reels de -1 a 1, la reference 0 dBFS est la pleine
  echelle, 32 768 pour du 16 bits) :
    crete           20 log10(Amax)
    RMS             20 log10(racine(moyenne de x^2))
    dB SPL estime   dBFS (RMS ponderee en frequence et en temps, comme un
                    sonometre) + decalage d'etalonnage (110 dB par defaut,
                    Outils -> Etalonnage du micro : decalage reglable, ou
                    "le niveau actuel vaut N dB SPL" avec un sonometre de
                    reference ou un calibreur de 94 dB) ; c'est toujours
                    une estimation : un micro d'ordinateur n'est pas
                    etalonne et sa sensibilite depend du gain de la carte.
    ponderations    A, C, Z (CEI 61672) : filtres du premier ordre en
                    cascade obtenus par la transformation bilineaire
                    (poles predeformes) des poles analogiques 20,6 Hz,
                    107,7 Hz, 737,9 Hz et 12 194 Hz, recalcules pour la
                    frequence d'echantillonnage, gain 0 dB a 1 kHz.
    temps           Rapide (125 ms), Lent (1 s), Impulsion (35 ms a la
                    montee, 1,5 s a la descente) : moyenne exponentielle
                    du carre.
    sonie           UIT-R BS.1770-4 / EBU R128 : ponderation K (deux
                    biquads recalcules pour la frequence), blocs de 400 ms
                    recouverts a 75 % (pas de 100 ms) ; momentanee
                    (400 ms), court terme (3 s), integree (portes absolue
                    -70 LUFS et relative -10 LU), plage de sonie LRA (EBU
                    Tech 3342 : court terme, portes -70 LUFS et -20 LU,
                    centiles 10 et 95). Les blocs sont comptes dans des
                    histogrammes de 0,01 LU (memoire fixe, duree illimitee).
    crete vraie     surechantillonnage x 4 (filtre polyphase de 48
                    coefficients, sinus cardinal fenetre de Blackman) ;
                    les groupes de 32 echantillons trop faibles pour
                    depasser la crete vraie deja trouvee sont sautes.
    autres          facteur de crete, decalage continu (DC), echantillons
                    ecretes (|x| >= 0,9999).
  Les exceptions du coprocesseur sont masquees (le runtime d'OS2PC les
  demasque) et aucun logarithme n'est pris d'une valeur nulle ou negative :
  plancher a 1E-10 (-200 dB) ; sous -120 dBFS, l'affichage montre "-inf"
  ou "silence".

  Sources :
    1. Mesure en direct (Mesure -> Microphone ou Entree ligne, F5) : MDM.DLL
       enregistre (MDMRECORD) dans un tampon de 20 s (44 100 Hz, 16 bits,
       stereo) ; la minuterie lit la position (MDMPOSITION), analyse les
       nouveaux echantillons et relance l'enregistrement quand le tampon
       est presque plein. MDMINPUT choisit le micro ou l'entree ligne
       (rend -1 si la carte ne sait pas choisir). Sans carte son, ou si
       elle ne sait pas enregistrer, un message le dit dans la fenetre ; le
       reste du programme fonctionne.
    2. Fichiers son (Fichier -> Ouvrir, Ctrl+O, ou DBMETER fichier) : WAV
       (PCM 8, 16, 24, 32 bits, flottant 32 et 64 bits,
       WAVE_FORMAT_EXTENSIBLE, mu-law, A-law, IMA ADPCM, MS ADPCM), AIFF et
       AIFF-C (NONE, sowt, fl32, fl64, ulaw, alaw), AU/SND (PCM, mu-law,
       A-law, flottant), VOC (Creative : 8 et 16 bits, mu-law, A-law),
       RAW/PCM (16 bits signe, 44 100 Hz, stereo), MP3 (MPEG-1, 2 et 2.5
       Layer III : decodeur de MP3PLAY.PAS, sortie en reels pour mesurer
       les cretes au-dessus de 0 dBFS) et FLAC (decodeur natif d'ANYMP4.PAS
       lu par une fenetre glissante d'un megaoctet). Ogg (Vorbis, Opus),
       AAC/M4A et WMA sont refuses avec un message (decodeurs trop lourds
       pour ce programme : les convertir en WAV ou en FLAC). L'analyse se
       fait dans un fil d'execution (DosCreateThread) qui cede le
       processeur regulierement : la fenetre montre la progression, Echap
       l'annule ; les erreurs du decodeur sortent par SetJmp/LongJmp (une
       trame MP3 abimee est sautee).
    3. Signal d'essai (Outils -> Signal d'essai) : sinus 1 kHz a -20 dBFS
       ou 0 dBFS, sinus 100 Hz, bruit rose, bruit blanc, carre, analyses
       comme une source en direct.

  Outils : Calculateur de decibels (amplitude 16 bits <-> dBFS, dB SPL <->
  pascals, rapports de puissance et de tension, addition de niveaux),
  Etalonnage du micro (le decalage est garde dans DBMETER.INI, a cote du
  programme, sinon C:\DBMETER.INI), Informations sur la carte son. Le
  rapport d'analyse s'enregistre en texte (Fichier -> Enregistrer le
  rapport). Aide : aide, formules, echelle des decibels et zones de risque.

  Clavier : F5 demarrer/arreter, Ctrl+O ouvrir, Ctrl+S rapport, Ctrl+R
  cretes a zero, Echap annuler l'analyse, F1 aide, F3 quitter.
  Ligne de commande : DBMETER [fichier] ; DBMETER /TEST [fichiers...] :
  essais du moteur sans fenetre (valeurs connues, OK ou ECHEC) et analyse
  des fichiers donnes, resultats sur COM1 ; DBMETER /? : aide. }

Const
  WM_SIZE = $0007; WM_COMMAND = $0020; WM_PAINT = $0023; WM_TIMER = $0024; WM_CLOSE = $0029; WM_QUIT = $002A;
  WM_CONTROL = $0030; WM_VSCROLL = $0031; WM_HSCROLL = $0032; WM_INITMENU = $0033; WM_MENUEND = $0035;
  WM_ERASEBACKGROUND = $004F;
  WM_MOUSEMOVE = $0070; WM_BUTTON1DOWN = $0071; WM_BUTTON1UP = $0072; WM_BUTTON1DBLCLK = $0073; WM_CHAR = $007A;
  WM_FILEDONE = $1001;
  WS_VISIBLE = $80000000; WS_TABSTOP = $00020000;
  FCF_TITLEBAR = 1; FCF_SYSMENU = 2; FCF_MINBUTTON = $10; FCF_DLGBORDER = $100; FCF_TASKLIST = $800;
  HWND_DESKTOP = 1; HWND_TOP = 3; HWND_BOTTOM = 4;
  SWP_SIZE = 1; SWP_MOVE = 2; SWP_ZORDER = 4; SWP_SHOW = 8; SWP_ACTIVATE = $80;
  MIS_TEXT = 1; MIS_SEPARATOR = 4; MIS_SUBMENU = $10; MIA_CHECKED = $2000; MIA_DISABLED = $4000;
  MM_SETITEMATTR = $0192; FID_MENU = $8005;
  MB_OK = 0; MB_YESNO = 4; MB_QUERY = $10; MB_WARNING = $20; MB_INFORMATION = $30; MB_ERROR = $40;
  MB_MOVEABLE = $4000; MBID_YES = 6;
  KC_CHAR = 1; KC_VIRTUALKEY = 2; KC_SHIFT = 8; KC_CTRL = $10; KC_KEYUP = $40;
  VK_TAB = $06; VK_NEWLINE = $08; VK_ESC = $0F; VK_PAGEUP = $11; VK_PAGEDOWN = $12; VK_END = $13; VK_HOME = $14;
  VK_UP = $16; VK_DOWN = $18; VK_ENTER = $1E;
  VK_F1 = $20; VK_F3 = $22; VK_F5 = $24;
  WC_BUTTON = $FFFF0003; WC_ENTRYFIELD = $FFFF0006; WC_LISTBOX = $FFFF0007; WC_SCROLLBAR = $FFFF0008;
  BS_DEFAULT = $0400; ES_AUTOSCROLL = 4; ES_MARGIN = 8; SBS_VERT = 1;
  LM_INSERTITEM = $0161; LM_SELECTITEM = $0164; LM_QUERYSELECTION = $0165; LM_DELETEALL = $016E;
  LN_SELECT = 1; LN_ENTER = 5; EN_CHANGE = 4; EM_SETSEL = $0142;
  SBM_SETSCROLLBAR = $01A0; SBM_SETPOS = $01A1; SBM_QUERYPOS = $01A2;
  SB_LINEUP = 1; SB_LINEDOWN = 2; SB_PAGEUP = 3; SB_PAGEDOWN = 4; SB_SLIDERTRACK = 5; SB_SLIDERPOSITION = 6;
  CLR_WHITE = -2; CLR_BLACK = -1; CLR_BLUE = 1; CLR_RED = 2; CLR_DARKGRAY = 8; CLR_DARKBLUE = 9;
  CLR_DARKRED = 10; CLR_DARKGREEN = 12; CLR_PALEGRAY = 15;
  SV_CXSCREEN = 20; SV_CYSCREEN = 21;

  { commandes des menus }
  CM_OPEN = 101; CM_REANALYZE = 102; CM_REPORT = 103; CM_QUIT = 104;
  CM_MIC = 201; CM_LINE = 202; CM_STARTSTOP = 203; CM_RESETPK = 204; CM_RESETALL = 205;
  CM_WA = 211; CM_WC = 212; CM_WZ = 213; CM_TFAST = 221; CM_TSLOW = 222; CM_TIMP = 223; CM_TRUEPK = 231;
  CM_H10 = 301; CM_H60 = 302; CM_H300 = 303; CM_UFS = 311; CM_USPL = 312; CM_ULUFS = 313;
  CM_CALC = 401; CM_CALIB = 402; CM_SIGNAL = 403; CM_CARD = 404;
  CM_HELP = 501; CM_FORMULAS = 502; CM_SCALE = 503; CM_ABOUT = 504;
  { controles des boites de dialogue }
  ID_DLGENTRY = 801; ID_DLGLIST = 802; ID_DLGOK = 803; ID_DLGCANCEL = 804;
  ID_CSB = 820; ID_CAMP = 821; ID_CDBFS = 822; ID_CSPL = 823; ID_CPA = 824; ID_CRAT = 825; ID_CDB = 826;
  ID_CL1 = 827; ID_CL2 = 828; ID_CCLOSE = 829; ID_CHELP = 830;
  ID_KOFS = 840; ID_KAPPLY = 841; ID_KREF = 842; ID_KCAL = 843; ID_K94 = 844; ID_KDEF = 845; ID_KCLOSE = 846;
  ID_HSB = 860;

  { image de la fenetre }
  IW = 632; IH = 420;
  { couleurs (index de la palette de l'image ; proches des 16 couleurs du VGA) }
  cGris = 0; cBlanc = 1; cNoir = 2; cGrisF = 3; cMarine = 4; cBleu = 5; cVert = 6; cJaune = 7; cOrange = 8;
  cRouge = 9; cRougeC = 10; cVertC = 11; cLcd = 12; cLcdDim = 13; cCyan = 14; cBrun = 15; cPeau = 16; cRose = 17;
  cVertF = 18; cBleuM = 19; cGrisC = 20; cRougeF = 21; cGrisL = 22; cGrisLcd = 23;
  NPAL = 24;

  MAXCH = 8;                   { canaux au plus (fichiers) }
  SBMAX = 8192;                { trames par appel du moteur }
  NBIN = 8001;                 { histogrammes de sonie : -70 a +10 LUFS par 0,01 LU }
  HCAP = 36000;                { historique : points de 100 ms (1 heure en direct) }
  NLEV = 19;                   { lignes du tableau de comparaison }
  LIVERATE = 44100;            { mesure en direct }
  RECSECS = 20;                { tampon d'enregistrement (secondes) }
  FLWIN = 1048576;             { fenetre de lecture du FLAC }

Type
  TBytes = Array[0..$3FFFFFFF] Of Byte;
  PBytes = ^TBytes;
  TSingles = Array[0..$0FFFFFFF] Of Single;
  PSingles = ^TSingles;
  TLongs = Array[0..$0FFFFFFF] Of LongInt;
  PLongs = ^TLongs;
  TJmpBuf = Array[0..5] Of LongInt;
  TDlgStr = String[40];
  TChD = Array[0..MAXCH - 1] Of Double;

Var
  Dummy, Hab, Hmq, FrameW, Client, MenuW, Hps : LongInt;
  NameZ, NameZ2, TxtBuf : Array[0..1023] Of Byte;
  Qmsg : Array[0..7] Of LongInt;
  TestMode : Boolean;
  ExeDir : String;

{ --- PMWIN.DLL, PMGPI.DLL, VIOCALLS.DLL, DOSCALLS.DLL, MDM.DLL --- }
Function WinInitialize(Fl : LongInt) : LongInt; External 'PMWIN';
Function WinCreateMsgQueue(Hab, N : LongInt) : LongInt; External 'PMWIN';
Function WinGetMsg(Hab, P, HF, First, Last : LongInt) : LongInt; External 'PMWIN';
Function WinDispatchMsg(Hab, P : LongInt) : LongInt; External 'PMWIN';
Function WinRegisterClass(Hab, PName, Proc, Style, Cb : LongInt) : LongInt; External 'PMWIN';
Function WinCreateStdWindow(HPar, Style, PFl, PCls, PTitle, CStyle, Hmod, Id, PClient : LongInt) : LongInt;
  External 'PMWIN';
Function WinCreateWindow(HPar, PCls, PName, Style, X, Y, Cx, Cy, HOwn, HBehind, Id, PCtl, PPres : LongInt) : LongInt;
  External 'PMWIN';
Function WinDestroyWindow(H : LongInt) : LongInt; External 'PMWIN';
Function WinDefWindowProc(H, Msg, Mp1, Mp2 : LongInt) : LongInt; External 'PMWIN';
Function WinBeginPaint(H, Hps, P : LongInt) : LongInt; External 'PMWIN';
Function WinEndPaint(Hps : LongInt) : LongInt; External 'PMWIN';
Function WinGetPS(H : LongInt) : LongInt; External 'PMWIN';
Function WinReleasePS(Hps : LongInt) : LongInt; External 'PMWIN';
Function WinFillRect(Hps, P, C : LongInt) : LongInt; External 'PMWIN';
Function WinDrawText(Hps, Cch, P, PR, Fg, Bg, Fl : LongInt) : LongInt; External 'PMWIN';
Function WinInvalidateRect(H, P, Inc : LongInt) : LongInt; External 'PMWIN';
Function WinQueryWindowRect(H, P : LongInt) : LongInt; External 'PMWIN';
Function WinSetWindowPos(H, HB, X, Y, Cx, Cy, Fl : LongInt) : LongInt; External 'PMWIN';
Function WinMessageBox(HPar, HOwn, PText, PCap, Id, Fl : LongInt) : LongInt; External 'PMWIN';
Function WinSendMsg(H, Msg, Mp1, Mp2 : LongInt) : LongInt; External 'PMWIN';
Function WinPostMsg(H, Msg, Mp1, Mp2 : LongInt) : LongInt; External 'PMWIN';
Function WinCreateMenu(HPar, P : LongInt) : LongInt; External 'PMWIN';
Function WinWindowFromID(HPar, Id : LongInt) : LongInt; External 'PMWIN';
Function WinQuerySysValue(HD, Ix : LongInt) : LongInt; External 'PMWIN';
Function WinCalcFrameRect(H, P, FClient : LongInt) : LongInt; External 'PMWIN';
Function WinStartTimer(Hab, H, Id, Dt : LongInt) : LongInt; External 'PMWIN';
Function WinStopTimer(Hab, H, Id : LongInt) : LongInt; External 'PMWIN';
Function WinSetWindowText(H, P : LongInt) : LongInt; External 'PMWIN';
Function WinQueryWindowText(H, Cch, P : LongInt) : LongInt; External 'PMWIN';
Function WinSetFocus(HDesk, H : LongInt) : LongInt; External 'PMWIN';
Function WinEnableWindow(H, En : LongInt) : LongInt; External 'PMWIN';
Function WinQueryCapture(HD : LongInt) : LongInt; External 'PMWIN';
Function WinQueryActiveWindow(HD : LongInt) : LongInt; External 'PMWIN';
Function GpiCreateLogColorTable(Hps, Opt, Fmt, St, N, P : LongInt) : LongInt; External 'PMGPI';
Function GpiSetColor(Hps, C : LongInt) : LongInt; External 'PMGPI';
Function GpiMove(Hps, P : LongInt) : LongInt; External 'PMGPI';
Function GpiBox(Hps, Fl, P, H, V : LongInt) : LongInt; External 'PMGPI';
Function GpiLine(Hps, P : LongInt) : LongInt; External 'PMGPI';
Function GpiDrawBits(Hps, PBits, Pbmi, N, P, Rop, Fl : LongInt) : LongInt; External 'PMGPI';
Function VioGetFont(PInfo, H : LongInt) : LongInt; External 'VIOCALLS' Name 'VioGetFont';
Function DosOpen(PName, PHf, PAction, Cb, Attr, Flags, Mode, PEa : LongInt) : LongInt; External 'DOSCALLS';
Function DosRead(H, Buf, Cb, PActual : LongInt) : LongInt; External 'DOSCALLS';
Function DosWrite(H, Buf, Cb, PActual : LongInt) : LongInt; External 'DOSCALLS';
Function DosClose(H : LongInt) : LongInt; External 'DOSCALLS';
Function DosSetFilePtr(H, Ib, Method, PActual : LongInt) : LongInt; External 'DOSCALLS';
Function DosAllocMem(PPb, Cb, Flag : LongInt) : LongInt; External 'DOSCALLS';
Function DosCreateThread(PTid, PFn, Param, Flags, CbStack : LongInt) : LongInt; External 'DOSCALLS';
Function DosSleep(Ms : LongInt) : LongInt; External 'DOSCALLS';
Function DosFindFirst(PSpec, PHDir, Attr, PBuf, CbBuf, PCount, Level : LongInt) : LongInt; External 'DOSCALLS';
Function DosFindNext(HDir, PBuf, CbBuf, PCount : LongInt) : LongInt; External 'DOSCALLS';
Function DosFindClose(HDir : LongInt) : LongInt; External 'DOSCALLS';
Function DosQueryCurrentDisk(PDisk, PMap : LongInt) : LongInt; External 'DOSCALLS';
Function GetTickCount : LongInt; External 'DOSCALLS';
Function MdmAudioInfo(PBuf, Len : LongInt) : LongInt; External 'MDM' Name 'MDMAUDIOINFO';
Function MdmRecord(PData, MaxBytes, Rate, Bits, Ch : LongInt) : LongInt; External 'MDM' Name 'MDMRECORD';
Function MdmPosition : LongInt; External 'MDM' Name 'MDMPOSITION';
Function MdmStop : LongInt; External 'MDM' Name 'MDMSTOP';
Function MdmState : LongInt; External 'MDM' Name 'MDMSTATE';
Function MdmInput(Src : LongInt) : LongInt; External 'MDM' Name 'MDMINPUT';
Function MciGetErrorString(Err, PBuf, Len : LongInt) : LongInt; External 'MDM' Name 'mciGetErrorString';

{ ==================================================================== }
{ Utilitaires                                                           }
{ ==================================================================== }

Function RdB(A : LongInt) : LongInt;
Var P : PBytes;
Begin
  P := Pointer(A);
  RdB := P^[0];
End;

Procedure WrB(A, V : LongInt);
Var P : PBytes;
Begin
  P := Pointer(A);
  P^[0] := V And 255;
End;

Function RdW(A : LongInt) : LongInt;
Begin
  RdW := RdB(A) Or (RdB(A + 1) Shl 8);
End;

Function RdL(A : LongInt) : LongInt;
Begin
  RdL := RdB(A) Or (RdB(A + 1) Shl 8) Or (RdB(A + 2) Shl 16) Or (RdB(A + 3) Shl 24);
End;

Procedure WrW(A, V : LongInt);
Begin
  WrB(A, V And 255); WrB(A + 1, (V Shr 8) And 255);
End;

Procedure WrL(A, V : LongInt);
Begin
  WrB(A, V And 255); WrB(A + 1, (V Shr 8) And 255); WrB(A + 2, (V Shr 16) And 255); WrB(A + 3, (V Shr 24) And 255);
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

{ entier avec separateur des milliers (espace) : 44 100 }
Function IStrK(V : LongInt) : String;
Var S, R : String; K, N : LongInt; Neg : Boolean;
Begin
  Neg := V < 0;
  If Neg Then V := -V;
  S := IStr(V);
  R := '';
  N := 0;
  For K := Length(S) DownTo 1 Do
  Begin
    If (N > 0) And (N Mod 3 = 0) Then R := ' ' + R;
    R := S[K] + R;
    Inc(N);
  End;
  If Neg Then R := '-' + R;
  IStrK := R;
End;

Function IStr2(V : LongInt) : String;
Begin
  If V < 10 Then IStr2 := '0' + IStr(V) Else IStr2 := IStr(V);
End;

Function UpStr(S : String) : String;
Var K : LongInt;
Begin
  For K := 1 To Length(S) Do S[K] := UpCase(S[K]);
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

Function MaxR(A, B : Double) : Double;
Begin
  If A > B Then MaxR := A Else MaxR := B;
End;

Function MinR(A, B : Double) : Double;
Begin
  If A < B Then MinR := A Else MinR := B;
End;

Function BaseName(S : String) : String;
Var K : LongInt;
Begin
  K := Length(S);
  While (K > 0) And (S[K] <> '\') And (S[K] <> ':') And (S[K] <> '/') Do Dec(K);
  BaseName := Copy(S, K + 1, 255);
End;

Function DirName(S : String) : String;
Var K : LongInt;
Begin
  K := Length(S);
  While (K > 0) And (S[K] <> '\') And (S[K] <> ':') Do Dec(K);
  DirName := Copy(S, 1, K);
End;

Function ExtOf(S : String) : String;
Var K : LongInt;
Begin
  S := BaseName(S);
  K := Length(S);
  While (K > 0) And (S[K] <> '.') Do Dec(K);
  If K = 0 Then ExtOf := '' Else ExtOf := UpStr(Copy(S, K + 1, 10));
End;

{ ==================================================================== }
{ Reels : coprocesseur, logarithmes proteges, affichage a la francaise  }
{ ==================================================================== }

{ masque les exceptions du x87 (le runtime d'OS2PC charge 1332h) : une
  valeur aberrante d'un fichier ne doit jamais arreter le programme ; les
  calculs restent proteges par des bornes }
Procedure FpuQuiet;
Var W : Word;
Begin
  W := 0;
  asm
    fnstcw W
  end;
  W := W Or $3F;
  asm
    fldcw W
  end;
End;

Function Log10P(X : Double) : Double;
Begin
  { NaN : la comparaison est fausse, la valeur devient le plancher }
  If Not (X > 1.0E-20) Then X := 1.0E-20;
  If X > 1.0E300 Then X := 1.0E300;
  Log10P := Ln(X) * 0.43429448190325182765;
End;

{ amplitude -> dB (plancher 1E-10 : -200 dB) }
Function DbAmp(A : Double) : Double;
Begin
  If A < 0 Then A := -A;
  If Not (A > 1.0E-10) Then DbAmp := -200.0 Else DbAmp := 20.0 * Log10P(A);
End;

{ puissance (carre moyen) -> dB }
Function DbPow(P : Double) : Double;
Begin
  If Not (P > 1.0E-20) Then DbPow := -200.0 Else DbPow := 10.0 * Log10P(P);
End;

{ 10^(X/10), borne }
Function UnDbPow(X : Double) : Double;
Begin
  If X > 300.0 Then X := 300.0;
  If X < -300.0 Then X := -300.0;
  UnDbPow := Exp(X * 0.23025850929940456840);
End;

Function UnDbAmp(X : Double) : Double;
Begin
  If X > 300.0 Then X := 300.0;
  If X < -300.0 Then X := -300.0;
  UnDbAmp := Exp(X * 0.11512925464970228420);
End;

{ arrondi protege }
Function RoundS(V : Double) : LongInt;
Begin
  If Not (V < 2.0E9) Then RoundS := 2000000000
  Else If Not (V > -2.0E9) Then RoundS := -2000000000
  Else RoundS := Round(V);
End;

{ reel avec D decimales et la virgule decimale : -12,04 }
Function FmtR(V : Double; D : LongInt) : String;
Var M, N : LongInt; Neg : Boolean; S, F : String; K : LongInt;
Begin
  If Not ((V < 1.0E12) And (V > -1.0E12)) Then
  Begin
    FmtR := '---';
    Exit;
  End;
  Neg := V < 0;
  If Neg Then V := -V;
  While (D > 0) And (V * 10.0 > 2.0E8) Do Dec(D);
  If V > 2.0E9 Then
  Begin
    { tres grand : notation scientifique }
    K := 0;
    While V >= 10.0 Do
    Begin
      V := V / 10.0;
      Inc(K);
    End;
    S := FmtR(V, 2) + 'E' + IStr(K);
    If Neg Then S := '-' + S;
    FmtR := S;
    Exit;
  End;
  M := 1;
  For K := 1 To D Do M := M * 10;
  N := Round(V * M);
  S := IStrK(N Div M);
  If D > 0 Then
  Begin
    F := IStr(N Mod M);
    While Length(F) < D Do F := '0' + F;
    S := S + ',' + F;
  End;
  If Neg And (N <> 0) Then S := '-' + S;
  FmtR := S;
End;

{ niveau en dB : "-inf" sous le plancher }
Function FmtDb(V : Double; D : LongInt; Floor : Double) : String;
Begin
  If V < Floor Then FmtDb := '-inf' Else FmtDb := FmtR(V, D);
End;

{ signe explicite : +0,01 }
Function FmtRS(V : Double; D : LongInt) : String;
Var S : String;
Begin
  S := FmtR(V, D);
  If (S <> '') And (S[1] <> '-') Then S := '+' + S;
  FmtRS := S;
End;

{ duree en secondes -> "3 min 25 s" ou "12,4 s" }
Function FmtDur(Sec : Double) : String;
Var T : LongInt;
Begin
  If Not (Sec >= 0) Then Sec := 0;
  If Sec < 60.0 Then FmtDur := FmtR(Sec, 1) + ' s'
  Else
  Begin
    T := RoundS(Sec);
    If T >= 3600 Then FmtDur := IStr(T Div 3600) + ' h ' + IStr2((T Div 60) Mod 60) + ' min ' + IStr2(T Mod 60) + ' s'
    Else FmtDur := IStr(T Div 60) + ' min ' + IStr2(T Mod 60) + ' s';
  End;
End;

{ lecture d'un nombre : virgule ou point decimal, espaces, exposant }
Function ParseNum(S : String; Var V : Double) : Boolean;
Var K, E, Es : LongInt; Neg, Dig, Ok : Boolean; F : Double;
Begin
  ParseNum := False;
  V := 0;
  K := 1;
  While (K <= Length(S)) And (S[K] = ' ') Do Inc(K);
  Neg := False;
  If (K <= Length(S)) And ((S[K] = '-') Or (S[K] = '+')) Then
  Begin
    Neg := S[K] = '-';
    Inc(K);
  End;
  Dig := False;
  While (K <= Length(S)) And (((S[K] >= '0') And (S[K] <= '9')) Or (S[K] = ' ')) Do
  Begin
    If S[K] <> ' ' Then
    Begin
      If V < 1.0E15 Then V := V * 10.0 + (Ord(S[K]) - 48);
      Dig := True;
    End;
    Inc(K);
  End;
  If (K <= Length(S)) And ((S[K] = ',') Or (S[K] = '.')) Then
  Begin
    Inc(K);
    F := 0.1;
    While (K <= Length(S)) And (S[K] >= '0') And (S[K] <= '9') Do
    Begin
      V := V + (Ord(S[K]) - 48) * F;
      F := F / 10.0;
      Dig := True;
      Inc(K);
    End;
  End;
  If Not Dig Then Exit;
  If (K <= Length(S)) And ((S[K] = 'e') Or (S[K] = 'E')) Then
  Begin
    Inc(K);
    Es := 1;
    If (K <= Length(S)) And ((S[K] = '-') Or (S[K] = '+')) Then
    Begin
      If S[K] = '-' Then Es := -1;
      Inc(K);
    End;
    E := 0;
    Ok := False;
    While (K <= Length(S)) And (S[K] >= '0') And (S[K] <= '9') Do
    Begin
      If E < 1000 Then E := E * 10 + Ord(S[K]) - 48;
      Ok := True;
      Inc(K);
    End;
    If Not Ok Then Exit;
    If E > 300 Then E := 300;
    While E > 0 Do
    Begin
      If Es > 0 Then V := V * 10.0 Else V := V / 10.0;
      Dec(E);
    End;
  End;
  While (K <= Length(S)) And (S[K] = ' ') Do Inc(K);
  If K <= Length(S) Then Exit;
  If Neg Then V := -V;
  ParseNum := True;
End;

{ ==================================================================== }
{ SetJmp / LongJmp : sortie d'un decodeur sur erreur (DecFail).          }
{ Tampon : 0 EBP de l'appelant, 4 ESP apres le retour, 8 adresse de     }
{ retour, 12 EBX, 16 ESI, 20 EDI. L'appelant depile ses parametres.     }
{ (Repris d'ANYMP4.PAS.)                                                }
{ ==================================================================== }

Function SetJmp(Var B : TJmpBuf) : LongInt;
Begin
  asm
    mov eax,[ebp+8]
    mov edx,[ebp]
    mov [eax],edx
    lea edx,[ebp+8]
    mov [eax+4],edx
    mov edx,[ebp+4]
    mov [eax+8],edx
    mov [eax+12],ebx
    mov [eax+16],esi
    mov [eax+20],edi
  end;
  SetJmp := 0;
End;

Procedure LongJmp(Var B : TJmpBuf; V : LongInt);
Begin
  asm
    mov ecx,[ebp+12]
    mov eax,[ebp+8]
    mov ebx,[ecx+12]
    mov esi,[ecx+16]
    mov edi,[ecx+20]
    mov ebp,[ecx]
    mov esp,[ecx+4]
    mov ecx,[ecx+8]
    jmp ecx
  end;
End;

{ ==================================================================== }
{ Journal sur COM1 (mode /TEST)                                         }
{ ==================================================================== }

Procedure ComChar(C : LongInt);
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

{ journal en ASCII : les lettres accentuees (page de code 850) perdent leur accent }
Function AscC(C : LongInt) : LongInt;
Begin
  Case C Of
    130, 136, 137, 138 : AscC := Ord('e');
    131, 132, 133, 134, 160 : AscC := Ord('a');
    135 : AscC := Ord('c');
    139, 140, 141, 161 : AscC := Ord('i');
    147, 148, 149, 162 : AscC := Ord('o');
    129, 150, 151, 163, 230 : AscC := Ord('u');
    144 : AscC := Ord('E');
    253 : AscC := Ord('2');
  Else
    If C < 128 Then AscC := C Else AscC := Ord('?');
  End;
End;

Procedure ComLog(S : String);
Var K : LongInt;
Begin
  For K := 1 To Length(S) Do ComChar(AscC(Ord(S[K])));
  ComChar(13); ComChar(10);
End;

{ ==================================================================== }
{ Moteur de mesure                                                      }
{ Le moteur recoit des trames d'echantillons reels (-1 a 1, entrelaces, }
{ AnCh canaux) dans SBuf et tient a jour toutes les mesures.            }
{ ==================================================================== }

Var
  AnRate, AnCh : LongInt;
  AnN : Double;                                   { trames analysees }
  AnPk, AnSq, AnDc, AnTp, AnChMs : Array[0..MAXCH - 1] Of Double;
  AnClip : LongInt;
  AnWeight : LongInt;                             { 0 A, 1 C, 2 Z }
  AnTime : LongInt;                               { 0 rapide, 1 lent, 2 impulsion }
  AnTpOn : Boolean;                               { crete vraie }
  { ponderation K (UIT-R BS.1770-4) }
  KB0, KB1, KB2, KA1, KA2, RA1, RA2 : Double;
  KZ1, KZ2, RZ1, RZ2 : Array[0..MAXCH - 1] Of Double;
  ChG : Array[0..MAXCH - 1] Of Double;
  { ponderation A ou C : sections du premier ordre en cascade }
  WNs : LongInt;
  WHp : Array[0..7] Of Boolean;
  WB0, WA1 : Array[0..7] Of Double;
  WGain : Double;
  WSt : Array[0..MAXCH - 1, 0..7] Of Double;
  { ponderation temporelle (sonometre) }
  TwUp, TwDown : Double;
  Slm, SlmMax, LeqSum : Double;
  { sous-blocs de 100 ms (sonie, historique) }
  SubLen, SubPos : LongInt;
  SubK, SubSlmMax, SubPk : Double;
  RingE : Array[0..29] Of Double;
  RingN, RingW : LongInt;
  MomL, StL, MomMax, StMax : Double;
  HistI, HistS : Array[0..NBIN - 1] Of LongInt;
  BinE : Array[0..NBIN - 1] Of Double;
  { valeurs depuis la derniere lecture (vu-metres en direct) }
  TickPk, TickSq : Array[0..MAXCH - 1] Of Double;
  TickN : LongInt;
  { historique : un point par 100 ms (HStep sous-blocs) }
  HLw, HPk, HSt : Array[0..HCAP - 1] Of Single;
  HN, HW, HStep, HAcc : LongInt;
  HRing : Boolean;
  { crete vraie : filtre polyphase (4 phases de 12 coefficients) }
  TpPh : Array[0..3, 0..11] Of Double;
  TpAbsMax : Double;
  TpHist : Array[0..MAXCH - 1, 0..10] Of Double;
  { tampons }
  SBuf : PSingles;
  WTmp : Array[0..SBMAX - 1] Of Double;
  TpX : Array[0..SBMAX + 15] Of Double;

Const
  PiR = 3.14159265358979323846;

Function TanR(X : Double) : Double;
Var C : Double;
Begin
  C := Cos(X);
  If (C < 1.0E-12) And (C > -1.0E-12) Then C := 1.0E-12;
  TanR := Sin(X) / C;
End;

{ ponderation K : coefficients recalcules pour la frequence (formules de
  libebur128 ; a 48 kHz ce sont ceux de la norme) }
Procedure DesignK(Fs : Double);
Var F0, G, Q, K, Vh, Vb, A0 : Double;
Begin
  F0 := 1681.974450955533; G := 3.999843853973347; Q := 0.7071752369554196;
  K := TanR(PiR * F0 / Fs);
  Vh := Exp(G / 20.0 * Ln(10.0));
  Vb := Exp(0.4996667741545416 * Ln(Vh));
  A0 := 1.0 + K / Q + K * K;
  KB0 := (Vh + Vb * K / Q + K * K) / A0;
  KB1 := 2.0 * (K * K - Vh) / A0;
  KB2 := (Vh - Vb * K / Q + K * K) / A0;
  KA1 := 2.0 * (K * K - 1.0) / A0;
  KA2 := (1.0 - K / Q + K * K) / A0;
  F0 := 38.13547087602444; Q := 0.5003270373238773;
  K := TanR(PiR * F0 / Fs);
  RA1 := 2.0 * (K * K - 1.0) / (1.0 + K / Q + K * K);
  RA2 := (1.0 - K / Q + K * K) / (1.0 + K / Q + K * K);
End;

{ une section du premier ordre : passe-haut s/(s+w) ou passe-bas w/(s+w),
  transformation bilineaire avec le pole predeforme }
Procedure WAddSec(Fs, F : Double; Hp : Boolean);
Var C, W : Double;
Begin
  C := 2.0 * Fs;
  W := C * TanR(PiR * F / Fs);
  WHp[WNs] := Hp;
  If Hp Then WB0[WNs] := C / (C + W) Else WB0[WNs] := W / (C + W);
  WA1[WNs] := (W - C) / (C + W);
  Inc(WNs);
End;

{ gain (module) de la cascade a la frequence F }
Function WMag(Fs, F : Double) : Double;
Var S : LongInt; Th, Cs, Num, Den, G : Double;
Begin
  Th := 2.0 * PiR * F / Fs;
  Cs := Cos(Th);
  G := 1.0;
  For S := 0 To WNs - 1 Do
  Begin
    If WHp[S] Then Num := WB0[S] * WB0[S] * (2.0 - 2.0 * Cs) Else Num := WB0[S] * WB0[S] * (2.0 + 2.0 * Cs);
    Den := 1.0 + 2.0 * WA1[S] * Cs + WA1[S] * WA1[S];
    If Den < 1.0E-30 Then Den := 1.0E-30;
    G := G * Sqrt(Num / Den);
  End;
  WMag := G;
End;

{ ponderation A (Kind 0), C (1) ou Z (2) : CEI 61672, poles 20,598997 Hz,
  107,65265 Hz, 737,86223 Hz et 12 194,217 Hz ; 0 dB a 1 kHz }
Procedure DesignW(Fs : Double; Kind : LongInt);
Var G : Double;
Begin
  WNs := 0;
  WGain := 1.0;
  If Kind = 2 Then Exit;
  WAddSec(Fs, 20.598997, True); WAddSec(Fs, 20.598997, True);
  If Kind = 0 Then
  Begin
    WAddSec(Fs, 107.65265, True); WAddSec(Fs, 737.86223, True);
  End;
  { les poles a 12 194 Hz au-dela de 0,45 fois la frequence d'echantillonnage
    (22 050 Hz et moins) sont omis : la bande passante s'arrete avant }
  If 12194.217 < 0.45 * Fs Then
  Begin
    WAddSec(Fs, 12194.217, False); WAddSec(Fs, 12194.217, False);
  End;
  G := WMag(Fs, 1000.0);
  If G > 1.0E-9 Then WGain := 1.0 / G;
End;

Procedure SetTimeW;
Var Fs : Double;
Begin
  Fs := AnRate;
  If Fs < 1000.0 Then Fs := 1000.0;
  Case AnTime Of
    1 :
      Begin
        TwUp := 1.0 - Exp(-1.0 / (1.0 * Fs)); TwDown := TwUp;
      End;
    2 :
      Begin
        TwUp := 1.0 - Exp(-1.0 / (0.035 * Fs)); TwDown := 1.0 - Exp(-1.0 / (1.5 * Fs));
      End;
  Else
    TwUp := 1.0 - Exp(-1.0 / (0.125 * Fs)); TwDown := TwUp;
  End;
End;

{ filtre d'interpolation x 4 de la crete vraie : sinus cardinal (coupure
  a la moitie de la frequence d'origine) fenetre de Blackman, centre sur
  le coefficient 24 : la phase 0 rend les echantillons eux-memes, les
  phases 1 a 3 les points a 1/4, 1/2 et 3/4 de l'intervalle }
Procedure DesignTp;
Var J, P, K : LongInt; H : Array[0..47] Of Double; T, S, W, Sum : Double;
Begin
  For J := 0 To 47 Do
  Begin
    T := (J - 24) / 4.0;
    If J = 24 Then S := 1.0 Else S := Sin(PiR * T) / (PiR * T);
    W := 0.42 - 0.5 * Cos(2.0 * PiR * J / 48.0) + 0.08 * Cos(4.0 * PiR * J / 48.0);
    H[J] := S * W;
  End;
  TpAbsMax := 1.0;
  For P := 0 To 3 Do
  Begin
    Sum := 0;
    For K := 0 To 11 Do Sum := Sum + H[4 * K + P];
    If Sum < 1.0E-9 Then Sum := 1.0;
    W := 0;
    For K := 0 To 11 Do
    Begin
      TpPh[P, K] := H[4 * K + P] / Sum;
      W := W + Abs(TpPh[P, K]);
    End;
    If W > TpAbsMax Then TpAbsMax := W;
  End;
End;

Procedure InitBins;
Var B : LongInt;
Begin
  For B := 0 To NBIN - 1 Do BinE[B] := UnDbPow(-70.0 + B / 100.0 + 0.691);
End;

Procedure AnTickReset;
Var C : LongInt;
Begin
  For C := 0 To MAXCH - 1 Do
  Begin
    TickPk[C] := 0; TickSq[C] := 0;
  End;
  TickN := 0;
End;

{ cretes (et maximums) a zero, sans toucher a la sonie integree }
Procedure AnResetPeaks;
Var C : LongInt;
Begin
  For C := 0 To MAXCH - 1 Do
  Begin
    AnPk[C] := 0; AnTp[C] := 0;
  End;
  AnClip := 0;
  SlmMax := 0;
  MomMax := -200; StMax := -200;
End;

{ nouvelle ponderation en frequence (etats des filtres a zero) }
Procedure AnSetWeight(W : LongInt);
Var C, S : LongInt;
Begin
  AnWeight := W;
  DesignW(AnRate, AnWeight);
  For C := 0 To MAXCH - 1 Do
    For S := 0 To 7 Do WSt[C, S] := 0;
End;

Procedure AnSetTime(T : LongInt);
Begin
  AnTime := T;
  SetTimeW;
End;

{ tout a zero pour une nouvelle source (Ring : historique en anneau) }
Procedure AnReset(Rate, Ch : LongInt; Ring : Boolean);
Var C, S : LongInt;
Begin
  If Rate < 1000 Then Rate := 1000;
  If Ch < 1 Then Ch := 1;
  If Ch > MAXCH Then Ch := MAXCH;
  AnRate := Rate; AnCh := Ch;
  DesignK(Rate);
  DesignW(Rate, AnWeight);
  SetTimeW;
  For C := 0 To MAXCH - 1 Do
  Begin
    AnPk[C] := 0; AnSq[C] := 0; AnDc[C] := 0; AnTp[C] := 0; AnChMs[C] := 0;
    KZ1[C] := 0; KZ2[C] := 0; RZ1[C] := 0; RZ2[C] := 0;
    For S := 0 To 7 Do WSt[C, S] := 0;
    For S := 0 To 10 Do TpHist[C, S] := 0;
    ChG[C] := 1.0;
  End;
  { canaux d'ambiophonie (BS.1770) : L R C LFE Ls Rs, ou L R C Ls Rs }
  If Ch = 6 Then
  Begin
    ChG[3] := 0; ChG[4] := 1.41; ChG[5] := 1.41;
  End
  Else If Ch = 5 Then
  Begin
    ChG[3] := 1.41; ChG[4] := 1.41;
  End;
  AnN := 0; AnClip := 0;
  Slm := 0; SlmMax := 0; LeqSum := 0;
  SubLen := RoundS(Rate / 10.0);
  If SubLen < 1 Then SubLen := 1;
  SubPos := 0; SubK := 0; SubSlmMax := 0; SubPk := 0;
  RingN := 0; RingW := 0;
  MomL := -200; StL := -200; MomMax := -200; StMax := -200;
  FillChar(HistI, SizeOf(HistI), 0);
  FillChar(HistS, SizeOf(HistS), 0);
  HN := 0; HW := 0; HStep := 1; HAcc := 0; HRing := Ring;
  AnTickReset;
End;

{ historique : un point (niveau du sonometre, crete, court terme) }
Procedure HistAdd(Lw, Pk, St : Double);
Var K : LongInt;
Begin
  If HRing Then
  Begin
    HLw[HW] := Lw; HPk[HW] := Pk; HSt[HW] := St;
    HW := (HW + 1) Mod HCAP;
    If HN < HCAP Then Inc(HN);
    Exit;
  End;
  { fichier : tout le fichier ; plein, on regroupe les points deux a deux }
  If HAcc = 0 Then
  Begin
    HLw[HN] := Lw; HPk[HN] := Pk; HSt[HN] := St;
  End
  Else
  Begin
    If Lw > HLw[HN] Then HLw[HN] := Lw;
    If Pk > HPk[HN] Then HPk[HN] := Pk;
    If St > HSt[HN] Then HSt[HN] := St;
  End;
  Inc(HAcc);
  If HAcc >= HStep Then
  Begin
    HAcc := 0;
    Inc(HN);
    If HN >= HCAP Then
    Begin
      For K := 0 To HCAP Div 2 - 1 Do
      Begin
        HLw[K] := MaxR(HLw[2 * K], HLw[2 * K + 1]);
        HPk[K] := MaxR(HPk[2 * K], HPk[2 * K + 1]);
        HSt[K] := MaxR(HSt[2 * K], HSt[2 * K + 1]);
      End;
      HN := HCAP Div 2;
      HStep := HStep * 2;
    End;
  End;
End;

Function BinOf(L : Double) : LongInt;
Var B : LongInt;
Begin
  B := RoundS((L + 70.0) * 100.0);
  If B < 0 Then B := 0;
  If B > NBIN - 1 Then B := NBIN - 1;
  BinOf := B;
End;

{ fin d'un sous-bloc de 100 ms : blocs de sonie, historique }
Procedure AnEndSub;
Var E, Em, Es : Double; K, N, I : LongInt;
Begin
  E := SubK / SubLen;
  RingE[RingW] := E;
  RingW := (RingW + 1) Mod 30;
  If RingN < 30 Then Inc(RingN);
  If RingN >= 4 Then
  Begin
    Em := 0;
    For K := 1 To 4 Do Em := Em + RingE[(RingW - K + 30) Mod 30];
    MomL := -0.691 + DbPow(Em / 4.0);
    If MomL > MomMax Then MomMax := MomL;
    If MomL >= -70.0 Then Inc(HistI[BinOf(MomL)]);
    N := RingN;
    Es := 0;
    For K := 1 To N Do
    Begin
      I := (RingW - K + 30) Mod 30;
      Es := Es + RingE[I];
    End;
    StL := -0.691 + DbPow(Es / N);
    If RingN >= 30 Then
    Begin
      If StL > StMax Then StMax := StL;
      If StL >= -70.0 Then Inc(HistS[BinOf(StL)]);
    End;
  End;
  HistAdd(DbPow(SubSlmMax), DbAmp(SubPk), StL);
  SubK := 0; SubSlmMax := 0; SubPk := 0; SubPos := 0;
End;

{ crete vraie d'un canal sur M trames (a partir de la trame Off de SBuf) }
Procedure TruePeakChunk(C, Off, M : LongInt);
Var K, P, I, J, G, Base, Ph : LongInt; Mx, Thr, Gm, A, S : Double;
Begin
  For K := 0 To 10 Do TpX[K] := TpHist[C, K];
  P := Off * AnCh + C;
  For I := 0 To M - 1 Do
  Begin
    TpX[11 + I] := SBuf^[P];
    P := P + AnCh;
  End;
  Mx := AnTp[C];
  Thr := Mx / TpAbsMax;
  I := 0;
  While I < M Do
  Begin
    G := I + 32;
    If G > M Then G := M;
    { un groupe trop faible ne peut pas depasser la crete deja trouvee }
    Gm := 0;
    For J := I To G + 10 Do
    Begin
      A := TpX[J];
      If A < 0 Then A := -A;
      If A > Gm Then Gm := A;
    End;
    If Gm > Thr Then
    Begin
      For J := I To G - 1 Do
      Begin
        Base := J + 11;
        For Ph := 0 To 3 Do
        Begin
          S := 0;
          For K := 0 To 11 Do S := S + TpPh[Ph, K] * TpX[Base - K];
          If S < 0 Then S := -S;
          If S > Mx Then Mx := S;
        End;
      End;
      Thr := Mx / TpAbsMax;
    End;
    I := G;
  End;
  AnTp[C] := Mx;
  For K := 0 To 10 Do TpHist[C, K] := TpX[M + K];
End;

{ M trames (a partir de Off), toutes dans le meme sous-bloc }
Procedure AnChunk(Off, M : LongInt);
Var C, I, P, Clip, S, Ns : LongInt;
    X, Ax, X2, Pk, Sq, Dc, Cm, K1, K2, R1, R2, Y, Zk, Sk, W, Xin, Ms, InvCh, Up, Dn, G : Double;
    St : Array[0..7] Of Double;
Begin
  For I := 0 To M - 1 Do WTmp[I] := 0;
  Up := TwUp; Dn := TwDown; Ns := WNs;
  For C := 0 To AnCh - 1 Do
  Begin
    Pk := 0; Sq := 0; Dc := 0; Sk := 0; Clip := 0;
    Cm := AnChMs[C];
    K1 := KZ1[C]; K2 := KZ2[C]; R1 := RZ1[C]; R2 := RZ2[C];
    For S := 0 To 7 Do St[S] := WSt[C, S];
    P := Off * AnCh + C;
    For I := 0 To M - 1 Do
    Begin
      X := SBuf^[P];
      P := P + AnCh;
      If X < 0 Then Ax := -X Else Ax := X;
      If Ax > Pk Then Pk := Ax;
      If Ax >= 0.9999 Then Inc(Clip);
      X2 := X * X;
      Sq := Sq + X2; Dc := Dc + X;
      If X2 > Cm Then Cm := Cm + (X2 - Cm) * Up Else Cm := Cm + (X2 - Cm) * Dn;
      { ponderation K : deux biquads }
      Y := KB0 * X + K1;
      K1 := KB1 * X - KA1 * Y + K2;
      K2 := KB2 * X - KA2 * Y;
      Zk := Y + R1;
      R1 := -2.0 * Y - RA1 * Zk + R2;
      R2 := Y - RA2 * Zk;
      Sk := Sk + Zk * Zk;
      { ponderation A ou C (sections du premier ordre) }
      If Ns > 0 Then
      Begin
        Xin := X;
        For S := 0 To Ns - 1 Do
        Begin
          If WHp[S] Then W := WB0[S] * (Xin - St[S]) - WA1[S] * St[S + 1]
          Else W := WB0[S] * (Xin + St[S]) - WA1[S] * St[S + 1];
          St[S] := Xin;
          Xin := W;
        End;
        St[Ns] := Xin;
        W := Xin * WGain;
        WTmp[I] := WTmp[I] + W * W;
      End
      Else WTmp[I] := WTmp[I] + X2;
    End;
    AnChMs[C] := Cm;
    KZ1[C] := K1; KZ2[C] := K2; RZ1[C] := R1; RZ2[C] := R2;
    For S := 0 To 7 Do WSt[C, S] := St[S];
    If Pk > AnPk[C] Then AnPk[C] := Pk;
    If Pk > TickPk[C] Then TickPk[C] := Pk;
    If Pk > SubPk Then SubPk := Pk;
    AnSq[C] := AnSq[C] + Sq; TickSq[C] := TickSq[C] + Sq;
    AnDc[C] := AnDc[C] + Dc;
    AnClip := AnClip + Clip;
    G := ChG[C];
    SubK := SubK + G * Sk;
    If AnTpOn Then TruePeakChunk(C, Off, M);
  End;
  { sonometre : carre moyen des canaux, pondere dans le temps }
  InvCh := 1.0 / AnCh;
  W := Slm; Sq := SubSlmMax; Sk := 0;
  For I := 0 To M - 1 Do
  Begin
    Ms := WTmp[I] * InvCh;
    Sk := Sk + Ms;
    If Ms > W Then W := W + (Ms - W) * Up Else W := W + (Ms - W) * Dn;
    If W > Sq Then Sq := W;
  End;
  Slm := W; SubSlmMax := Sq;
  If Sq > SlmMax Then SlmMax := Sq;
  LeqSum := LeqSum + Sk;
  AnN := AnN + M;
  TickN := TickN + M;
End;

{ N trames de SBuf (0 .. N - 1) }
Procedure AnFrames(N : LongInt);
Var Off, M : LongInt;
Begin
  Off := 0;
  While Off < N Do
  Begin
    M := N - Off;
    If M > SubLen - SubPos Then M := SubLen - SubPos;
    AnChunk(Off, M);
    Off := Off + M;
    SubPos := SubPos + M;
    If SubPos >= SubLen Then AnEndSub;
  End;
End;

{ --- resultats --- }

Function AnPeakDb(C : LongInt) : Double;
Begin
  AnPeakDb := DbAmp(AnPk[C]);
End;

Function AnRmsDb(C : LongInt) : Double;
Begin
  If AnN < 1 Then AnRmsDb := -200 Else AnRmsDb := DbPow(AnSq[C] / AnN);
End;

Function AnTpDb(C : LongInt) : Double;
Begin
  AnTpDb := DbAmp(MaxR(AnTp[C], AnPk[C]));
End;

Function AnDcPct(C : LongInt) : Double;
Begin
  If AnN < 1 Then AnDcPct := 0 Else AnDcPct := AnDc[C] / AnN * 100.0;
End;

Function AnMaxPeakDb : Double;
Var C : LongInt; M : Double;
Begin
  M := 0;
  For C := 0 To AnCh - 1 Do M := MaxR(M, AnPk[C]);
  AnMaxPeakDb := DbAmp(M);
End;

Function AnMaxTpDb : Double;
Var C : LongInt; M : Double;
Begin
  M := 0;
  For C := 0 To AnCh - 1 Do M := MaxR(M, MaxR(AnTp[C], AnPk[C]));
  AnMaxTpDb := DbAmp(M);
End;

{ RMS de l'ensemble (moyenne des canaux) }
Function AnRmsAllDb : Double;
Var C : LongInt; S : Double;
Begin
  S := 0;
  For C := 0 To AnCh - 1 Do S := S + AnSq[C];
  If AnN < 1 Then AnRmsAllDb := -200 Else AnRmsAllDb := DbPow(S / (AnN * AnCh));
End;

{ facteur de crete : crete maximale - RMS (dB) }
Function AnCrestDb : Double;
Var R : Double;
Begin
  R := AnRmsAllDb;
  If R < -190 Then AnCrestDb := 0 Else AnCrestDb := AnMaxPeakDb - R;
End;

{ niveau equivalent (pondere en frequence) sur toute la mesure }
Function AnLeqDb : Double;
Begin
  If AnN < 1 Then AnLeqDb := -200 Else AnLeqDb := DbPow(LeqSum / AnN);
End;

Function AnSlmDb : Double;
Begin
  AnSlmDb := DbPow(Slm);
End;

Function AnSlmMaxDb : Double;
Begin
  AnSlmMaxDb := DbPow(SlmMax);
End;

Function AnChRmsDb(C : LongInt) : Double;
Begin
  AnChRmsDb := DbPow(AnChMs[C]);
End;

Function CeilI(V : Double) : LongInt;
Var T : LongInt;
Begin
  If Not (V < 2.0E9) Then V := 2.0E9;
  If Not (V > -2.0E9) Then V := -2.0E9;
  T := Trunc(V);
  If T < V Then Inc(T);
  CeilI := T;
End;

{ sonie integree (portes absolue -70 LUFS et relative -10 LU) }
Function AnIntegrated : Double;
Var B, B0 : LongInt; N, E, G : Double;
Begin
  AnIntegrated := -200;
  N := 0; E := 0;
  For B := 0 To NBIN - 1 Do
    If HistI[B] > 0 Then
    Begin
      N := N + HistI[B];
      E := E + HistI[B] * BinE[B];
    End;
  If N < 1 Then Exit;
  G := -0.691 + DbPow(E / N) - 10.0;
  B0 := CeilI((G + 70.0) * 100.0 - 0.0001);
  If B0 < 0 Then B0 := 0;
  N := 0; E := 0;
  For B := B0 To NBIN - 1 Do
    If HistI[B] > 0 Then
    Begin
      N := N + HistI[B];
      E := E + HistI[B] * BinE[B];
    End;
  If N < 1 Then Exit;
  AnIntegrated := -0.691 + DbPow(E / N);
End;

{ plage de sonie (EBU Tech 3342) ; -1 : pas assez de blocs }
Function AnLra : Double;
Var B, B0, B10, B95 : LongInt; N, E, G, N2, Cum, I10, I95 : Double;
Begin
  AnLra := -1;
  N := 0; E := 0;
  For B := 0 To NBIN - 1 Do
    If HistS[B] > 0 Then
    Begin
      N := N + HistS[B];
      E := E + HistS[B] * BinE[B];
    End;
  If N < 2 Then Exit;
  G := -0.691 + DbPow(E / N) - 20.0;
  B0 := CeilI((G + 70.0) * 100.0 - 0.0001);
  If B0 < 0 Then B0 := 0;
  N2 := 0;
  For B := B0 To NBIN - 1 Do N2 := N2 + HistS[B];
  If N2 < 2 Then Exit;
  I10 := Int((N2 - 1) * 0.10 + 0.5);
  I95 := Int((N2 - 1) * 0.95 + 0.5);
  B10 := -1; B95 := -1;
  Cum := 0;
  For B := B0 To NBIN - 1 Do
    If HistS[B] > 0 Then
    Begin
      Cum := Cum + HistS[B];
      If (B10 < 0) And (Cum > I10) Then B10 := B;
      If (B95 < 0) And (Cum > I95) Then B95 := B;
    End;
  If (B10 < 0) Or (B95 < 0) Then Exit;
  AnLra := (B95 - B10) / 100.0;
End;

{ vu-metres : crete et RMS (dBFS) de chaque canal depuis la derniere
  lecture, puis remise a zero }
Procedure AnTakeTick(Var Pk, Rms : TChD);
Var C : LongInt;
Begin
  For C := 0 To MAXCH - 1 Do
  Begin
    Pk[C] := DbAmp(TickPk[C]);
    If TickN > 0 Then Rms[C] := DbPow(TickSq[C] / TickN) Else Rms[C] := -200;
  End;
  AnTickReset;
End;

{ ==================================================================== }
{ Analyse d'un fichier : fil d'execution, lecture, decodeurs            }
{ ==================================================================== }

Const
  SF_U8 = 1; SF_S8 = 2; SF_S16 = 3; SF_S24 = 4; SF_S32 = 5; SF_F32 = 6; SF_F64 = 7; SF_ULAW = 8; SF_ALAW = 9;
  RBUFSZ = 262144;

Var
  WPath : String;                  { fichier a analyser }
  WRun, WDone, WStop : LongInt;    { fil en cours, termine, arret demande }
  WThreaded : Boolean;             { dans un fil (sinon : mode /TEST) }
  WErr, WFmt, WNote : String;      { erreur (vide : reussi), format, remarque }
  WJmp, FrJmp : TJmpBuf;
  InFrame : LongInt;               { decodage d'une trame MP3 (erreur : trame sautee) }
  WRate, WCh, WBits : LongInt;
  WTotal, WFrames : Double;        { trames attendues (0 : inconnu), analysees }
  WPos, WSize, WFh, WYield, WBadFrames : LongInt;
  WZ : Array[0..299] Of Byte;
  RBuf : PBytes;                   { tampon de lecture }
  ULawT, ALawT : Array[0..255] Of Single;
  WHdr : Array[0..127] Of Byte;

{ erreur d'un decodeur : la trame MP3 en cours est sautee, sinon fin de
  l'analyse (retour a AnalyzeFile par LongJmp) }
Procedure DecFail(Msg : String);
Begin
  If InFrame <> 0 Then
  Begin
    InFrame := 0;
    LongJmp(FrJmp, 1);
  End;
  WErr := Msg;
  LongJmp(WJmp, 1);
End;

{ fin immediate (annulation, erreur grave) }
Procedure WAbort(Msg : String);
Begin
  InFrame := 0;
  WErr := Msg;
  LongJmp(WJmp, 1);
End;

Function WOpen(P : String) : LongInt;
Var H, Act, K : LongInt;
Begin
  For K := 1 To Length(P) Do WZ[K - 1] := Ord(P[K]);
  WZ[Length(P)] := 0;
  H := 0; Act := 0;
  If DosOpen(LongInt(@WZ), LongInt(@H), LongInt(@Act), 0, 0, 1, $40, 0) <> 0 Then H := 0;
  WOpen := H;
End;

Function WReadAt(Ofs, Buf, N : LongInt) : LongInt;
Var A, P : LongInt;
Begin
  A := 0; P := 0;
  If N <= 0 Then
  Begin
    WReadAt := 0;
    Exit;
  End;
  If DosSetFilePtr(WFh, Ofs, 0, LongInt(@P)) = 0 Then
    If DosRead(WFh, Buf, N, LongInt(@A)) <> 0 Then A := 0;
  WReadAt := A;
End;

Function BE16(A : LongInt) : LongInt;
Begin
  BE16 := (RdB(A) Shl 8) Or RdB(A + 1);
End;

Function BE32(A : LongInt) : LongInt;
Begin
  BE32 := (RdB(A) Shl 24) Or (RdB(A + 1) Shl 16) Or (RdB(A + 2) Shl 8) Or RdB(A + 3);
End;

Function Tag4(A : LongInt) : String;
Var S : String; K : LongInt;
Begin
  S := '';
  For K := 0 To 3 Do S := S + Chr(RdB(A + K));
  Tag4 := S;
End;

Function ChanName(N : LongInt) : String;
Begin
  Case N Of
    1 : ChanName := 'Mono';
    2 : ChanName := 'St'#130'r'#130'o';
  Else
    ChanName := IStr(N) + ' canaux';
  End;
End;

{ tables mu-law et A-law (G.711) }
Procedure InitLaw;
Var I, T, Sg, E, M, V : LongInt;
Begin
  For I := 0 To 255 Do
  Begin
    { mu-law }
    T := (Not I) And 255;
    Sg := T And $80; E := (T Shr 4) And 7; M := T And 15;
    V := ((M Shl 3) + $84) Shl E;
    V := V - $84;
    If Sg <> 0 Then V := -V;
    ULawT[I] := V / 32768.0;
    { A-law }
    T := I Xor $55;
    Sg := T And $80; E := (T Shr 4) And 7; M := T And 15;
    If E = 0 Then V := (M Shl 4) + 8 Else V := ((M Shl 4) + $108) Shl (E - 1);
    If Sg = 0 Then V := -V;
    ALawT[I] := V / 32768.0;
  End;
End;

{ le format est connu : le moteur est pret }
Procedure WStart(Rate, Ch, Bits : LongInt; Fmt : String);
Begin
  If (Rate < 1000) Or (Rate > 768000) Then WAbort('Fr'#130'quence d'''#130'chantillonnage invalide : ' + IStr(Rate) + ' Hz.');
  If (Ch < 1) Or (Ch > MAXCH) Then WAbort('Nombre de canaux non pris en charge : ' + IStr(Ch) + '.');
  WRate := Rate; WCh := Ch; WBits := Bits; WFmt := Fmt;
  AnReset(Rate, Ch, False);
End;

{ N trames decodees dans SBuf : au moteur }
Procedure Emit(N : LongInt);
Begin
  If N <= 0 Then Exit;
  AnFrames(N);
  WFrames := WFrames + N;
  If WStop <> 0 Then WAbort('Analyse annul'#130'e.');
  { le bureau n'est pas preempte : le fil cede le processeur toutes les
    40 ms environ (la fenetre montre la progression) }
  If WThreaded Then
    If (GetTickCount - WYield >= 40) Or (GetTickCount - WYield < 0) Then
    Begin
      Dummy := DosSleep(0);
      WYield := GetTickCount;
    End;
End;

{ NaN ou infini d'un fichier en reels : remplace par 0 }
Function SafeF(V : Double) : Double;
Begin
  If (V < 1.0E6) And (V > -1.0E6) Then SafeF := V Else SafeF := 0;
End;

{ Cnt echantillons de RBuf (format Fmt) -> SBuf }
Procedure ConvSamples(Cnt, Fmt : LongInt; BE : Boolean);
Var I, J, V : LongInt; Tb : Array[0..7] Of Byte; Sv : Single; Dv : Double;
Begin
  J := 0;
  Case Fmt Of
    SF_U8 :
      For I := 0 To Cnt - 1 Do SBuf^[I] := (RBuf^[I] - 128) * (1.0 / 128.0);
    SF_S8 :
      For I := 0 To Cnt - 1 Do
      Begin
        V := RBuf^[I];
        If V >= 128 Then V := V - 256;
        SBuf^[I] := V * (1.0 / 128.0);
      End;
    SF_S16 :
      For I := 0 To Cnt - 1 Do
      Begin
        If BE Then V := (RBuf^[J] Shl 8) Or RBuf^[J + 1] Else V := RBuf^[J] Or (RBuf^[J + 1] Shl 8);
        If V >= 32768 Then V := V - 65536;
        SBuf^[I] := V * (1.0 / 32768.0);
        J := J + 2;
      End;
    SF_S24 :
      For I := 0 To Cnt - 1 Do
      Begin
        If BE Then V := (RBuf^[J] Shl 16) Or (RBuf^[J + 1] Shl 8) Or RBuf^[J + 2]
        Else V := RBuf^[J] Or (RBuf^[J + 1] Shl 8) Or (RBuf^[J + 2] Shl 16);
        If V >= $800000 Then V := V - $1000000;
        SBuf^[I] := V * (1.0 / 8388608.0);
        J := J + 3;
      End;
    SF_S32 :
      For I := 0 To Cnt - 1 Do
      Begin
        If BE Then V := (RBuf^[J] Shl 24) Or (RBuf^[J + 1] Shl 16) Or (RBuf^[J + 2] Shl 8) Or RBuf^[J + 3]
        Else V := RBuf^[J] Or (RBuf^[J + 1] Shl 8) Or (RBuf^[J + 2] Shl 16) Or (RBuf^[J + 3] Shl 24);
        SBuf^[I] := V * (1.0 / 2147483648.0);
        J := J + 4;
      End;
    SF_F32 :
      For I := 0 To Cnt - 1 Do
      Begin
        If BE Then
        Begin
          Tb[0] := RBuf^[J + 3]; Tb[1] := RBuf^[J + 2]; Tb[2] := RBuf^[J + 1]; Tb[3] := RBuf^[J];
        End
        Else
        Begin
          Tb[0] := RBuf^[J]; Tb[1] := RBuf^[J + 1]; Tb[2] := RBuf^[J + 2]; Tb[3] := RBuf^[J + 3];
        End;
        Move(Tb, Sv, 4);
        SBuf^[I] := SafeF(Sv);
        J := J + 4;
      End;
    SF_F64 :
      For I := 0 To Cnt - 1 Do
      Begin
        For V := 0 To 7 Do
          If BE Then Tb[V] := RBuf^[J + 7 - V] Else Tb[V] := RBuf^[J + V];
        Move(Tb, Dv, 8);
        SBuf^[I] := SafeF(Dv);
        J := J + 8;
      End;
    SF_ULAW :
      For I := 0 To Cnt - 1 Do SBuf^[I] := ULawT[RBuf^[I]];
    SF_ALAW :
      For I := 0 To Cnt - 1 Do SBuf^[I] := ALawT[RBuf^[I]];
  End;
End;

Function SampleBytes(Fmt : LongInt) : LongInt;
Begin
  Case Fmt Of
    SF_S16 : SampleBytes := 2;
    SF_S24 : SampleBytes := 3;
    SF_S32, SF_F32 : SampleBytes := 4;
    SF_F64 : SampleBytes := 8;
  Else
    SampleBytes := 1;
  End;
End;

{ donnees PCM (ou G.711) de Len octets a la position Ofs (Len < 0 : jusqu'a
  la fin du fichier) }
Procedure ReadPcm(Ofs, Len, Fmt : LongInt; BE : Boolean);
Var Fb, Chunk, Pos, Last, N, Got, Nf : LongInt;
Begin
  Fb := SampleBytes(Fmt) * WCh;
  If (Len < 0) Or (Ofs + Len > WSize) Or (Ofs + Len < Ofs) Then Len := WSize - Ofs;
  If Len < 0 Then Len := 0;
  If WTotal <= 0 Then WTotal := Len Div Fb;
  Chunk := MinI(RBUFSZ Div Fb, SBMAX) * Fb;
  Pos := Ofs; Last := Ofs + Len;
  While Pos < Last Do
  Begin
    N := MinI(Chunk, Last - Pos);
    N := N - N Mod Fb;
    If N <= 0 Then Break;
    Got := WReadAt(Pos, LongInt(RBuf), N);
    Got := Got - Got Mod Fb;
    If Got <= 0 Then Break;
    Nf := Got Div Fb;
    ConvSamples(Nf * WCh, Fmt, BE);
    Pos := Pos + Got;
    WPos := Pos;
    Emit(Nf);
    If Got < N Then Break;
  End;
End;

{ --- IMA ADPCM (WAV, format 11h) --- }
Const
  ImaStep : Array[0..88] Of LongInt = (7, 8, 9, 10, 11, 12, 13, 14, 16, 17, 19, 21, 23, 25, 28, 31, 34, 37, 41, 45,
    50, 55, 60, 66, 73, 80, 88, 97, 107, 118, 130, 143, 157, 173, 190, 209, 230, 253, 279, 307, 337, 371, 408, 449,
    494, 544, 598, 658, 724, 796, 876, 963, 1060, 1166, 1282, 1411, 1552, 1707, 1878, 2066, 2272, 2499, 2749, 3024,
    3327, 3660, 4026, 4428, 4871, 5358, 5894, 6484, 7132, 7845, 8630, 9493, 10442, 11487, 12635, 13899, 15289,
    16818, 18500, 20350, 22385, 24623, 27086, 29794, 32767);
  ImaIdx : Array[0..15] Of LongInt = (-1, -1, -1, -1, 2, 4, 6, 8, -1, -1, -1, -1, 2, 4, 6, 8);
  MsAdapt : Array[0..15] Of LongInt = (230, 230, 230, 230, 307, 409, 512, 614, 768, 614, 512, 409, 307, 230, 230, 230);
  MsCoefD1 : Array[0..6] Of LongInt = (256, 512, 0, 192, 240, 460, 392);
  MsCoefD2 : Array[0..6] Of LongInt = (0, -256, 0, 64, 0, -208, -232);

Var
  AdPred, AdIdx, AdDelta, AdS1, AdS2, AdCo : Array[0..MAXCH - 1] Of LongInt;
  MsC1, MsC2 : Array[0..31] Of LongInt;
  MsNC : LongInt;

Function ImaNib(C, N : LongInt) : Double;
Var St, Df, P : LongInt;
Begin
  St := ImaStep[AdIdx[C]];
  Df := St Shr 3;
  If (N And 1) <> 0 Then Df := Df + (St Shr 2);
  If (N And 2) <> 0 Then Df := Df + (St Shr 1);
  If (N And 4) <> 0 Then Df := Df + St;
  P := AdPred[C];
  If (N And 8) <> 0 Then P := P - Df Else P := P + Df;
  If P > 32767 Then P := 32767;
  If P < -32768 Then P := -32768;
  AdPred[C] := P;
  P := AdIdx[C] + ImaIdx[N];
  If P < 0 Then P := 0;
  If P > 88 Then P := 88;
  AdIdx[C] := P;
  ImaNib := AdPred[C] / 32768.0;
End;

Procedure ReadImaAdpcm(Ofs, Len, BlockAl, Spb : LongInt);
Var Pos, Last, Got, C, F, G, K, B, A, Nb : LongInt;
Begin
  If Spb <= 0 Then Spb := (BlockAl - 4 * WCh) * 8 Div (4 * WCh) + 1;
  If (BlockAl < 4 * WCh) Or (BlockAl > RBUFSZ) Or (Spb < 1) Or (Spb > SBMAX) Then
    WAbort('Blocs IMA ADPCM non pris en charge.');
  If (Len < 0) Or (Ofs + Len > WSize) Then Len := WSize - Ofs;
  WTotal := (Len Div BlockAl) * Spb;
  Pos := Ofs; Last := Ofs + Len;
  While Pos + 4 * WCh <= Last Do
  Begin
    Nb := MinI(BlockAl, Last - Pos);
    Got := WReadAt(Pos, LongInt(RBuf), Nb);
    If Got < 4 * WCh Then Break;
    For C := 0 To WCh - 1 Do
    Begin
      A := RBuf^[C * 4] Or (RBuf^[C * 4 + 1] Shl 8);
      If A >= 32768 Then A := A - 65536;
      AdPred[C] := A;
      AdIdx[C] := RBuf^[C * 4 + 2];
      If AdIdx[C] > 88 Then AdIdx[C] := 88;
      SBuf^[C] := A / 32768.0;
    End;
    F := 1;
    G := 4 * WCh;
    { groupes de 4 octets par canal : 8 echantillons chacun }
    While (G + 4 * WCh <= Got) And (F < Spb) Do
    Begin
      For C := 0 To WCh - 1 Do
        For K := 0 To 3 Do
        Begin
          B := RBuf^[G + C * 4 + K];
          If F + K * 2 < Spb Then SBuf^[(F + K * 2) * WCh + C] := ImaNib(C, B And 15);
          If F + K * 2 + 1 < Spb Then SBuf^[(F + K * 2 + 1) * WCh + C] := ImaNib(C, B Shr 4);
        End;
      F := F + 8;
      G := G + 4 * WCh;
    End;
    If F > Spb Then F := Spb;
    Pos := Pos + Got;
    WPos := Pos;
    Emit(F);
    If Got < Nb Then Break;
  End;
End;

{ --- Microsoft ADPCM (WAV, format 2) --- }
Function MsNib(C, N : LongInt) : Double;
Var P, Dl : LongInt;
Begin
  P := (AdS1[C] * MsC1[AdCo[C]] + AdS2[C] * MsC2[AdCo[C]]) Div 256;
  If N >= 8 Then P := P + (N - 16) * AdDelta[C] Else P := P + N * AdDelta[C];
  If P > 32767 Then P := 32767;
  If P < -32768 Then P := -32768;
  AdS2[C] := AdS1[C]; AdS1[C] := P;
  Dl := (MsAdapt[N] * AdDelta[C]) Div 256;
  If Dl < 16 Then Dl := 16;
  AdDelta[C] := Dl;
  MsNib := P / 32768.0;
End;

Function SW(A : LongInt) : LongInt;
Var V : LongInt;
Begin
  V := RBuf^[A] Or (RBuf^[A + 1] Shl 8);
  If V >= 32768 Then V := V - 65536;
  SW := V;
End;

Procedure ReadMsAdpcm(Ofs, Len, BlockAl, Spb : LongInt);
Var Pos, Last, Got, C, F, G, Nb, B, Hd, Ni : LongInt;
Begin
  Hd := 7 * WCh;
  If Spb <= 0 Then Spb := (BlockAl - Hd) * 2 Div WCh + 2;
  If (WCh > 2) Or (BlockAl < Hd) Or (BlockAl > RBUFSZ) Or (Spb < 2) Or (Spb > SBMAX) Then
    WAbort('Blocs MS ADPCM non pris en charge.');
  If MsNC <= 0 Then
  Begin
    For C := 0 To 6 Do
    Begin
      MsC1[C] := MsCoefD1[C]; MsC2[C] := MsCoefD2[C];
    End;
    MsNC := 7;
  End;
  If (Len < 0) Or (Ofs + Len > WSize) Then Len := WSize - Ofs;
  WTotal := (Len Div BlockAl) * Spb;
  Pos := Ofs; Last := Ofs + Len;
  While Pos + Hd <= Last Do
  Begin
    Nb := MinI(BlockAl, Last - Pos);
    Got := WReadAt(Pos, LongInt(RBuf), Nb);
    If Got < Hd Then Break;
    For C := 0 To WCh - 1 Do
    Begin
      B := RBuf^[C];
      If B >= MsNC Then B := 0;
      AdCo[C] := B;
      AdDelta[C] := SW(WCh + C * 2);
      AdS1[C] := SW(3 * WCh + C * 2);
      AdS2[C] := SW(5 * WCh + C * 2);
      SBuf^[C] := AdS2[C] / 32768.0;
      SBuf^[WCh + C] := AdS1[C] / 32768.0;
    End;
    F := 2; G := Hd; Ni := 0;
    While (G < Got) And (F < Spb) Do
    Begin
      B := RBuf^[G];
      { quartet fort d'abord ; en stereo, les canaux alternent }
      SBuf^[F * WCh + (Ni Mod WCh)] := MsNib(Ni Mod WCh, B Shr 4);
      Inc(Ni);
      If Ni Mod WCh = 0 Then Inc(F);
      If F < Spb Then
      Begin
        SBuf^[F * WCh + (Ni Mod WCh)] := MsNib(Ni Mod WCh, B And 15);
        Inc(Ni);
        If Ni Mod WCh = 0 Then Inc(F);
      End;
      Inc(G);
    End;
    Pos := Pos + Got;
    WPos := Pos;
    Emit(F);
    If Got < Nb Then Break;
  End;
End;

{ --- WAV (RIFF WAVE) --- }
Procedure AnalyzeWav;
Var Pos, Id, Sz, Tag, Ch, Rate, Bits, BlockAl, Cb, Spb, Cont, DOfs, DLen, K, Fmt : LongInt;
    HaveFmt, HaveData : Boolean; S : String;
Begin
  Pos := 12; HaveFmt := False; HaveData := False;
  Tag := 0; Ch := 0; Rate := 0; Bits := 0; BlockAl := 0; Spb := 0; DOfs := 0; DLen := 0; MsNC := 0;
  While (Pos + 8 <= WSize) And Not HaveData Do
  Begin
    If WReadAt(Pos, LongInt(@WHdr), 8) < 8 Then Break;
    Id := RdL(LongInt(@WHdr)); Sz := RdL(LongInt(@WHdr) + 4);
    If Id = $20746D66 Then
    Begin
      { 'fmt ' }
      FillChar(WHdr, SizeOf(WHdr), 0);
      Dummy := WReadAt(Pos + 8, LongInt(@WHdr), MinI(Sz, 120));
      Tag := RdW(LongInt(@WHdr)); Ch := RdW(LongInt(@WHdr) + 2); Rate := RdL(LongInt(@WHdr) + 4);
      BlockAl := RdW(LongInt(@WHdr) + 12); Bits := RdW(LongInt(@WHdr) + 14);
      Cb := 0;
      If Sz >= 18 Then Cb := RdW(LongInt(@WHdr) + 16);
      If (Tag = $FFFE) And (Sz >= 40) Then Tag := RdW(LongInt(@WHdr) + 24);
      If ((Tag = 2) Or (Tag = $11)) And (Cb >= 2) Then Spb := RdW(LongInt(@WHdr) + 18);
      If (Tag = 2) And (Cb >= 4) Then
      Begin
        MsNC := RdW(LongInt(@WHdr) + 20);
        If MsNC > 25 Then MsNC := 25;
        For K := 0 To MsNC - 1 Do
        Begin
          MsC1[K] := S16(RdW(LongInt(@WHdr) + 22 + K * 4));
          MsC2[K] := S16(RdW(LongInt(@WHdr) + 24 + K * 4));
        End;
      End;
      HaveFmt := True;
    End
    Else If Id = $61746164 Then
    Begin
      { 'data' }
      DOfs := Pos + 8; DLen := Sz;
      If (DLen <= 0) Or (DOfs + DLen > WSize) Then DLen := WSize - DOfs;
      HaveData := True;
    End;
    If Sz < 0 Then Break;
    Pos := Pos + 8 + ((Sz + 1) And Not 1);
  End;
  If Not HaveFmt Then WAbort('Fichier WAV sans bloc de format (fmt).');
  If Not HaveData Then WAbort('Fichier WAV sans donn'#130'es sonores (data).');
  If (Ch < 1) Or (Ch > MAXCH) Then WAbort('Nombre de canaux non pris en charge : ' + IStr(Ch) + '.');
  If BlockAl < 1 Then BlockAl := ((Bits + 7) Div 8) * Ch;
  Cont := BlockAl Div Ch;
  Case Tag Of
    1 :
      Begin
        Case Cont Of
          1 : Fmt := SF_U8;
          2 : Fmt := SF_S16;
          3 : Fmt := SF_S24;
          4 : Fmt := SF_S32;
        Else
          WAbort('WAV PCM de ' + IStr(Bits) + ' bits non pris en charge.');
        End;
        WStart(Rate, Ch, Bits, 'WAV PCM ' + IStr(Bits) + ' bits');
        ReadPcm(DOfs, DLen, Fmt, False);
      End;
    3 :
      Begin
        If Cont = 4 Then Fmt := SF_F32 Else If Cont = 8 Then Fmt := SF_F64
        Else WAbort('WAV en virgule flottante de ' + IStr(Bits) + ' bits non pris en charge.');
        WStart(Rate, Ch, Bits, 'WAV flottant ' + IStr(Bits) + ' bits');
        ReadPcm(DOfs, DLen, Fmt, False);
      End;
    6, 7 :
      Begin
        If Tag = 6 Then
        Begin
          Fmt := SF_ALAW; S := 'WAV A-law';
        End
        Else
        Begin
          Fmt := SF_ULAW; S := 'WAV mu-law';
        End;
        If Cont <> 1 Then WAbort('WAV G.711 incorrect.');
        WStart(Rate, Ch, 8, S);
        ReadPcm(DOfs, DLen, Fmt, False);
      End;
    $11 :
      Begin
        WStart(Rate, Ch, 4, 'WAV IMA ADPCM');
        ReadImaAdpcm(DOfs, DLen, BlockAl, Spb);
      End;
    2 :
      Begin
        WStart(Rate, Ch, 4, 'WAV MS ADPCM');
        ReadMsAdpcm(DOfs, DLen, BlockAl, Spb);
      End;
    $55 : WAbort('WAV contenant du MP3 (format 55h) non pris en charge : convertissez-le en PCM.');
  Else
    WAbort('Codage WAV non pris en charge (format ' + IStr(Tag) + ').');
  End;
End;

{ reel de 80 bits (frequence de l'AIFF) }
Function Ext80(A : LongInt) : Double;
Var E, K : LongInt; Hi, Lo, M : Double;
Begin
  E := ((RdB(A) And $7F) Shl 8) Or RdB(A + 1);
  Hi := BE32(A + 2); If Hi < 0 Then Hi := Hi + 4294967296.0;
  Lo := BE32(A + 6); If Lo < 0 Then Lo := Lo + 4294967296.0;
  M := Hi * 4294967296.0 + Lo;
  E := E - 16383 - 63;
  If (E < -200) Or (E > 200) Then
  Begin
    Ext80 := 0;
    Exit;
  End;
  For K := 1 To Abs(E) Do
    If E > 0 Then M := M * 2.0 Else M := M / 2.0;
  Ext80 := M;
End;

{ --- AIFF et AIFF-C --- }
Procedure AnalyzeAiff(IsC : Boolean);
Var Pos, Sz, Ch, Bits, Rate, DOfs, DLen, Fmt, Cb : LongInt; Id, Comp : String; HaveC, HaveD, BE : Boolean;
Begin
  Pos := 12; HaveC := False; HaveD := False; Ch := 0; Bits := 0; Rate := 0; DOfs := 0; DLen := 0;
  Comp := 'NONE';
  While Pos + 8 <= WSize Do
  Begin
    If WReadAt(Pos, LongInt(@WHdr), 8) < 8 Then Break;
    Id := Tag4(LongInt(@WHdr)); Sz := BE32(LongInt(@WHdr) + 4);
    If Id = 'COMM' Then
    Begin
      FillChar(WHdr, SizeOf(WHdr), 0);
      Dummy := WReadAt(Pos + 8, LongInt(@WHdr), MinI(Sz, 64));
      Ch := BE16(LongInt(@WHdr)); Bits := BE16(LongInt(@WHdr) + 6);
      Rate := RoundS(Ext80(LongInt(@WHdr) + 8));
      If IsC And (Sz >= 22) Then Comp := Tag4(LongInt(@WHdr) + 18);
      HaveC := True;
    End
    Else If Id = 'SSND' Then
    Begin
      Dummy := WReadAt(Pos + 8, LongInt(@WHdr) + 64, 8);
      DOfs := Pos + 16 + BE32(LongInt(@WHdr) + 64);
      DLen := Sz - 8 - BE32(LongInt(@WHdr) + 64);
      HaveD := True;
    End;
    If Sz < 0 Then Break;
    Pos := Pos + 8 + ((Sz + 1) And Not 1);
  End;
  If Not HaveC Then WAbort('Fichier AIFF sans bloc COMM.');
  If Not HaveD Then WAbort('Fichier AIFF sans donn'#130'es sonores (SSND).');
  BE := True;
  Cb := (Bits + 7) Div 8;
  If (Comp = 'NONE') Or (Comp = 'twos') Or (Comp = 'sowt') Then
  Begin
    BE := Comp <> 'sowt';
    Case Cb Of
      1 : Fmt := SF_S8;
      2 : Fmt := SF_S16;
      3 : Fmt := SF_S24;
      4 : Fmt := SF_S32;
    Else
      WAbort('AIFF de ' + IStr(Bits) + ' bits non pris en charge.');
    End;
  End
  Else If (Comp = 'fl32') Or (Comp = 'FL32') Then
  Begin
    Fmt := SF_F32; Bits := 32;
  End
  Else If (Comp = 'fl64') Or (Comp = 'FL64') Then
  Begin
    Fmt := SF_F64; Bits := 64;
  End
  Else If (Comp = 'ulaw') Or (Comp = 'ULAW') Then
  Begin
    Fmt := SF_ULAW; Bits := 8;
  End
  Else If (Comp = 'alaw') Or (Comp = 'ALAW') Then
  Begin
    Fmt := SF_ALAW; Bits := 8;
  End
  Else If Comp = 'raw ' Then
  Begin
    Fmt := SF_U8; Bits := 8;
  End
  Else
  Begin
    WAbort('Compression AIFF-C non prise en charge : ' + Comp + '.');
    Fmt := 0;
  End;
  If IsC Then WStart(Rate, Ch, Bits, 'AIFF-C ' + Comp + ' ' + IStr(Bits) + ' bits')
  Else WStart(Rate, Ch, Bits, 'AIFF PCM ' + IStr(Bits) + ' bits');
  ReadPcm(DOfs, DLen, Fmt, BE);
End;

{ --- AU / SND (Sun, NeXT) --- }
Procedure AnalyzeAu;
Var HOfs, DLen, Enc, Rate, Ch, Fmt, Bits : LongInt; S : String;
Begin
  If WReadAt(0, LongInt(@WHdr), 24) < 24 Then WAbort('En-t'#136'te AU tronqu'#130'.');
  HOfs := BE32(LongInt(@WHdr) + 4); DLen := BE32(LongInt(@WHdr) + 8);
  Enc := BE32(LongInt(@WHdr) + 12); Rate := BE32(LongInt(@WHdr) + 16); Ch := BE32(LongInt(@WHdr) + 20);
  Case Enc Of
    1 : Begin Fmt := SF_ULAW; Bits := 8; S := 'AU mu-law'; End;
    2 : Begin Fmt := SF_S8; Bits := 8; S := 'AU PCM 8 bits'; End;
    3 : Begin Fmt := SF_S16; Bits := 16; S := 'AU PCM 16 bits'; End;
    4 : Begin Fmt := SF_S24; Bits := 24; S := 'AU PCM 24 bits'; End;
    5 : Begin Fmt := SF_S32; Bits := 32; S := 'AU PCM 32 bits'; End;
    6 : Begin Fmt := SF_F32; Bits := 32; S := 'AU flottant 32 bits'; End;
    7 : Begin Fmt := SF_F64; Bits := 64; S := 'AU flottant 64 bits'; End;
    27 : Begin Fmt := SF_ALAW; Bits := 8; S := 'AU A-law'; End;
  Else
    WAbort('Codage AU non pris en charge (' + IStr(Enc) + ').');
    Fmt := 0; Bits := 0;
  End;
  If (HOfs < 24) Or (HOfs > WSize) Then HOfs := 24;
  If DLen = -1 Then DLen := WSize - HOfs;
  WStart(Rate, Ch, Bits, S);
  ReadPcm(HOfs, DLen, Fmt, True);
End;

{ --- VOC (Creative Labs) --- }
Procedure AnalyzeVoc;
Var Pos, Typ, Len, Rate, Ch, Codec, Fmt, Bits, XRate, XCh, N, Got, K, Nf : LongInt; Started, HaveX : Boolean;
Begin
  If WReadAt(20, LongInt(@WHdr), 2) < 2 Then WAbort('En-t'#136'te VOC tronqu'#130'.');
  Pos := RdW(LongInt(@WHdr));
  Started := False; HaveX := False; Fmt := SF_U8; XRate := 0; XCh := 1;
  While Pos < WSize Do
  Begin
    If WReadAt(Pos, LongInt(@WHdr), 1) < 1 Then Break;
    Typ := WHdr[0];
    If Typ = 0 Then Break;
    If WReadAt(Pos + 1, LongInt(@WHdr), 3) < 3 Then Break;
    Len := WHdr[0] Or (WHdr[1] Shl 8) Or (WHdr[2] Shl 16);
    FillChar(WHdr, 16, 0);
    Dummy := WReadAt(Pos + 4, LongInt(@WHdr), MinI(Len, 16));
    Case Typ Of
      1, 9, 2 :
        Begin
          N := 0;
          If (Typ = 1) Or (Typ = 9) Then
          Begin
            If Typ = 1 Then
            Begin
              If HaveX Then
              Begin
                Rate := XRate; Ch := XCh;
              End
              Else
              Begin
                Rate := 1000000 Div (256 - WHdr[0]); Ch := 1;
              End;
              Codec := WHdr[1]; N := 2; HaveX := False;
              If Codec = 4 Then Bits := 16 Else Bits := 8;
            End
            Else
            Begin
              Rate := RdL(LongInt(@WHdr)); Bits := WHdr[4]; Ch := WHdr[5]; Codec := RdW(LongInt(@WHdr) + 6);
              N := 12;
            End;
            Case Codec Of
              0 : Fmt := SF_U8;
              4 : Fmt := SF_S16;
              6 : Fmt := SF_ALAW;
              7 : Fmt := SF_ULAW;
            Else
              WAbort('Codage VOC non pris en charge (compression Creative ' + IStr(Codec) + ').');
            End;
            If (Typ = 9) And (Codec = 0) And (Bits = 16) Then Fmt := SF_S16;
            If Not Started Then
            Begin
              WStart(Rate, Ch, Bits, 'VOC (Creative) ' + IStr(Bits) + ' bits');
              WTotal := (WSize - Pos) Div (SampleBytes(Fmt) * Ch);
              Started := True;
            End
            Else If (Rate <> WRate) Or (Ch <> WCh) Then
            Begin
              WNote := 'Le format change en cours de fichier : la suite est ignor'#130'e.';
              Break;
            End;
          End;
          If Started Then ReadPcm(Pos + 4 + N, Len - N, Fmt, False);
        End;
      3 :
        If Started Then
        Begin
          { silence : longueur en trames }
          Nf := (WHdr[0] Or (WHdr[1] Shl 8)) + 1;
          While Nf > 0 Do
          Begin
            Got := MinI(Nf, SBMAX);
            For K := 0 To Got * WCh - 1 Do SBuf^[K] := 0;
            Emit(Got);
            Nf := Nf - Got;
          End;
        End;
      8 :
        Begin
          { bloc etendu : frequence et canaux du bloc 1 suivant }
          K := WHdr[0] Or (WHdr[1] Shl 8);
          XCh := WHdr[3] + 1;
          If 65536 - K > 0 Then XRate := 256000000 Div ((65536 - K) * XCh) Else XRate := 0;
          HaveX := True;
        End;
    End;
    Pos := Pos + 4 + Len;
    WPos := Pos;
  End;
  If Not Started Then WAbort('Aucune donn'#130'e sonore dans le fichier VOC.');
End;

{ --- FLAC : decodeur natif d'ANYMP4.PAS (sous-trames CONSTANT, VERBATIM,
  FIXED, LPC), lu par une fenetre glissante d'un megaoctet --- }
Const
  FLMAXBLK = 32768;

Var
  FlB : PBytes;                     { fenetre (FLWIN octets) }
  FlSize, FlPos, FlFile : LongInt;  { octets valables, position en bits, position du debut dans le fichier }
  FlBad, FlEof : Boolean;
  FlC : Array[0..MAXCH - 1] Of PLongs;

Procedure FlFill;
Var K, N : LongInt;
Begin
  K := FlPos Shr 3;
  If K > FlSize Then K := FlSize;
  If (K > 0) And (FlSize - K > 0) Then Move(FlB^[K], FlB^[0], FlSize - K);
  FlSize := FlSize - K; FlFile := FlFile + K; FlPos := FlPos - K * 8;
  If Not FlEof Then
  Begin
    N := WReadAt(FlFile + FlSize, LongInt(FlB) + FlSize, FLWIN - FlSize);
    If N <= 0 Then FlEof := True Else FlSize := FlSize + N;
    If FlFile + FlSize >= WSize Then FlEof := True;
  End;
End;

Function SarL(V : LongInt; N : LongInt) : LongInt;
Begin
  If V >= 0 Then SarL := V Shr N Else SarL := -((-V - 1) Shr N) - 1;
End;

Function SarQ(V : Int64; N : LongInt) : Int64;
Begin
  If V >= 0 Then SarQ := V Shr N Else SarQ := -((-V - 1) Shr N) - 1;
End;

Function FlBits(N : LongInt) : LongInt;
Var V, Idx, Off, Take : LongInt;
Begin
  V := 0;
  While N > 0 Do
  Begin
    Idx := FlPos Shr 3;
    If Idx >= FlSize Then
    Begin
      FlBad := True;
      FlBits := 0;
      Exit;
    End;
    Off := FlPos And 7; Take := 8 - Off;
    If Take > N Then Take := N;
    V := (V Shl Take) Or ((FlB^[Idx] Shr (8 - Off - Take)) And ((1 Shl Take) - 1));
    FlPos := FlPos + Take;
    N := N - Take;
  End;
  FlBits := V;
End;

Function FlSBits(N : LongInt) : LongInt;
Var V : LongInt;
Begin
  If N = 0 Then
  Begin
    FlSBits := 0;
    Exit;
  End;
  V := FlBits(N);
  If (V And (LongInt(1) Shl (N - 1))) <> 0 Then V := V - (LongInt(1) Shl N);
  FlSBits := V;
End;

Function FlUnary : LongInt;
Var N : LongInt;
Begin
  N := 0;
  While (FlBits(1) = 0) And Not FlBad And (N < 100000) Do Inc(N);
  FlUnary := N;
End;

Procedure FlResidual(Ch : PLongs; Order, BlockSize : LongInt);
Var Method, PO, Parts, P, N, I, Start, Param, Bits, Q, V : LongInt;
Begin
  Method := FlBits(2); PO := FlBits(4);
  Parts := LongInt(1) Shl PO; Start := Order;
  For P := 0 To Parts - 1 Do
  Begin
    If P = 0 Then N := (BlockSize Shr PO) - Order Else N := BlockSize Shr PO;
    If (N < 0) Or (Start + N > BlockSize) Then
    Begin
      FlBad := True;
      Exit;
    End;
    If Method = 0 Then Param := FlBits(4) Else Param := FlBits(5);
    If ((Method = 0) And (Param = 15)) Or ((Method = 1) And (Param = 31)) Then
    Begin
      Bits := FlBits(5);
      For I := 0 To N - 1 Do Ch^[Start + I] := FlSBits(Bits);
    End
    Else
      For I := 0 To N - 1 Do
      Begin
        Q := FlUnary;
        V := (Q Shl Param) Or FlBits(Param);
        If (V And 1) <> 0 Then V := -((V + 1) Shr 1) Else V := V Shr 1;
        Ch^[Start + I] := V;
        If FlBad Then Exit;
      End;
    Start := Start + N;
  End;
End;

Procedure FlSubframe(Ch : PLongs; BlockSize, Bps : LongInt);
Var Typ, Wasted, I, J, Order, Prec, Shift, V : LongInt; Coef : Array[0..31] Of LongInt; Sum : Int64;
Begin
  Dummy := FlBits(1);
  Typ := FlBits(6); Wasted := 0;
  If FlBits(1) = 1 Then
  Begin
    Wasted := 1;
    While (FlBits(1) = 0) And Not FlBad Do Inc(Wasted);
  End;
  Bps := Bps - Wasted;
  If Typ = 0 Then
  Begin
    V := FlSBits(Bps);
    For I := 0 To BlockSize - 1 Do Ch^[I] := V;
  End
  Else If Typ = 1 Then
  Begin
    For I := 0 To BlockSize - 1 Do Ch^[I] := FlSBits(Bps);
  End
  Else If (Typ >= 8) And (Typ <= 12) Then
  Begin
    Order := Typ - 8;
    For I := 0 To Order - 1 Do Ch^[I] := FlSBits(Bps);
    FlResidual(Ch, Order, BlockSize);
    For I := Order To BlockSize - 1 Do
      Case Order Of
        1 : Ch^[I] := Ch^[I] + Ch^[I - 1];
        2 : Ch^[I] := Ch^[I] + 2 * Ch^[I - 1] - Ch^[I - 2];
        3 : Ch^[I] := Ch^[I] + 3 * Ch^[I - 1] - 3 * Ch^[I - 2] + Ch^[I - 3];
        4 : Ch^[I] := Ch^[I] + 4 * Ch^[I - 1] - 6 * Ch^[I - 2] + 4 * Ch^[I - 3] - Ch^[I - 4];
      End;
  End
  Else If Typ >= 32 Then
  Begin
    Order := Typ - 31;
    For I := 0 To Order - 1 Do Ch^[I] := FlSBits(Bps);
    Prec := FlBits(4) + 1; Shift := FlSBits(5);
    For I := 0 To Order - 1 Do Coef[I] := FlSBits(Prec);
    FlResidual(Ch, Order, BlockSize);
    If FlBad Then Exit;
    For I := Order To BlockSize - 1 Do
    Begin
      Sum := 0;
      For J := 0 To Order - 1 Do Sum := Sum + Int64(Coef[J]) * Ch^[I - J - 1];
      If Shift >= 0 Then Ch^[I] := Ch^[I] + LongInt(SarQ(Sum, Shift)) Else Ch^[I] := Ch^[I] + LongInt(Sum Shl (-Shift));
    End;
  End
  Else FlBad := True;
  If Wasted > 0 Then
    For I := 0 To BlockSize - 1 Do Ch^[I] := Ch^[I] Shl Wasted;
End;

Procedure AnalyzeFlac;
Var Pos, Last, Typ, Len, Rate, Nch, Bps, Blk, Bsz, Asg, SzCode, RateCode, Chn, SBps, I, K, V, Mid, Side, Done, N,
    Resync, SyncP : LongInt;
    Total, Scale : Double;
Begin
  { blocs de metadonnees : STREAMINFO }
  Pos := 4; Rate := 0; Nch := 0; Bps := 0; Total := 0;
  Repeat
    If WReadAt(Pos, LongInt(@WHdr), 4) < 4 Then WAbort('M'#130'tadonn'#130'es FLAC tronqu'#130'es.');
    Last := WHdr[0] Shr 7; Typ := WHdr[0] And $7F;
    Len := (WHdr[1] Shl 16) Or (WHdr[2] Shl 8) Or WHdr[3];
    If Typ = 0 Then
    Begin
      If WReadAt(Pos + 4, LongInt(@WHdr), 34) < 34 Then WAbort('STREAMINFO FLAC tronqu'#130'.');
      Rate := (WHdr[10] Shl 12) Or (WHdr[11] Shl 4) Or (WHdr[12] Shr 4);
      Nch := ((WHdr[12] Shr 1) And 7) + 1;
      Bps := (((WHdr[12] And 1) Shl 4) Or (WHdr[13] Shr 4)) + 1;
      Total := (WHdr[13] And 15) * 4294967296.0;
      V := (WHdr[14] Shl 24) Or (WHdr[15] Shl 16) Or (WHdr[16] Shl 8) Or WHdr[17];
      If V < 0 Then Total := Total + V + 4294967296.0 Else Total := Total + V;
    End;
    Pos := Pos + 4 + Len;
  Until (Last = 1) Or (Pos >= WSize);
  If (Rate = 0) Or (Nch < 1) Or (Nch > MAXCH) Or (Bps < 4) Or (Bps > 24) Then
    WAbort('FLAC non pris en charge (1 '#133' 8 canaux, 4 '#133' 24 bits).');
  WStart(Rate, Nch, Bps, 'FLAC ' + IStr(Bps) + ' bits');
  WTotal := Total;
  Scale := 1.0;
  For I := 1 To Bps - 1 Do Scale := Scale * 2.0;
  Scale := 1.0 / Scale;
  { trames : synchronisation FFF8h }
  FlFile := Pos; FlSize := 0; FlPos := 0; FlEof := False; FlBad := False;
  FlFill;
  Resync := 0;
  While True Do
  Begin
    If ((FlPos Shr 3) > FLWIN Div 2) And Not FlEof Then FlFill;
    If (FlPos Shr 3) + 2 > FlSize Then Break;
    If (FlB^[FlPos Shr 3] <> $FF) Or ((FlB^[(FlPos Shr 3) + 1] And $FE) <> $F8) Then
    Begin
      FlPos := FlPos + 8;
      Inc(Resync);
      Continue;
    End;
    FlBad := False;
    SyncP := FlPos Shr 3;
    FlPos := FlPos + 16;
    Blk := FlBits(4); RateCode := FlBits(4); Asg := FlBits(4); SzCode := FlBits(3); Dummy := FlBits(1);
    { numero de trame (UTF-8) }
    V := FlBits(8);
    If V >= $C0 Then
    Begin
      K := 0;
      While (K < 6) And ((V And ($80 Shr (K + 1))) <> 0) Do Inc(K);
      For I := 1 To K Do Dummy := FlBits(8);
    End;
    Case Blk Of
      1 : Bsz := 192;
      2, 3, 4, 5 : Bsz := 576 Shl (Blk - 2);
      6 : Bsz := FlBits(8) + 1;
      7 : Bsz := FlBits(16) + 1;
    Else
      Bsz := 256 Shl (Blk - 8);
    End;
    Case RateCode Of
      12 : Dummy := FlBits(8);
      13, 14 : Dummy := FlBits(16);
    End;
    Dummy := FlBits(8);
    Case SzCode Of
      1 : SBps := 8;
      2 : SBps := 12;
      4 : SBps := 16;
      5 : SBps := 20;
      6 : SBps := 24;
    Else
      SBps := Bps;
    End;
    If Asg <= 7 Then Chn := Asg + 1 Else Chn := 2;
    If FlBad Or (Blk = 0) Or (Bsz < 1) Or (Bsz > FLMAXBLK) Or (Asg > 10) Or (Chn <> Nch) Or (SBps <> Bps) Then
    Begin
      { fausse synchronisation : on cherche plus loin }
      If FlBad And FlEof Then Break;
      If (Bsz > FLMAXBLK) And Not FlBad And (Blk <> 0) And (Chn = Nch) Then
        WAbort('Trames FLAC trop grandes (' + IStr(Bsz) + ' '#130'chantillons) : non prises en charge.');
      FlPos := (SyncP + 1) * 8;
      Inc(Resync);
      Continue;
    End;
    For I := 0 To Chn - 1 Do
    Begin
      K := SBps;
      If ((Asg = 8) And (I = 1)) Or ((Asg = 9) And (I = 0)) Or ((Asg = 10) And (I = 1)) Then Inc(K);
      FlSubframe(FlC[I], Bsz, K);
      If FlBad Then Break;
    End;
    If FlBad Then
    Begin
      If FlEof Then Break;
      WNote := 'Donn'#130'es FLAC abim'#130'es : une trame a '#130't'#130' saut'#130'e.';
      Inc(WBadFrames);
      FlPos := (SyncP + 1) * 8;
      Continue;
    End;
    FlPos := (FlPos + 7) And Not 7;
    Dummy := FlBits(16);
    Case Asg Of
      8 : For I := 0 To Bsz - 1 Do FlC[1]^[I] := FlC[0]^[I] - FlC[1]^[I];
      9 : For I := 0 To Bsz - 1 Do FlC[0]^[I] := FlC[0]^[I] + FlC[1]^[I];
      10 :
        For I := 0 To Bsz - 1 Do
        Begin
          Mid := FlC[0]^[I]; Side := FlC[1]^[I];
          Mid := (Mid Shl 1) Or (Side And 1);
          FlC[0]^[I] := SarL(Mid + Side, 1); FlC[1]^[I] := SarL(Mid - Side, 1);
        End;
    End;
    { vers le moteur, par paquets de SBMAX trames }
    Done := 0;
    While Done < Bsz Do
    Begin
      N := MinI(SBMAX, Bsz - Done);
      K := 0;
      For I := Done To Done + N - 1 Do
        For Chn := 0 To Nch - 1 Do
        Begin
          SBuf^[K] := FlC[Chn]^[I] * Scale;
          Inc(K);
        End;
      Emit(N);
      Done := Done + N;
    End;
    WPos := FlFile + (FlPos Shr 3);
  End;
  If WFrames < 1 Then WAbort('Aucune trame FLAC d'#130'cod'#130'e.');
  If Resync > 64 Then WNote := 'Le flux FLAC contient des donn'#130'es parasites (' + IStr(Resync) + ' octets ignor'#130's).';
End;

{ ==================================================================== }
{ Decodeur MP3                                                          }
{ ==================================================================== }

{ Decodeur MP3 (MPEG-1/2/2.5 Layer III) du lecteur MP3 d'OS/2-0 (MP3PLAY.PAS)

  Repris de PLAYMP3.PAS (depot MP3-Player-0, Sylvain Maltais, 2026) :
  decodeur procedural sans bibliotheque externe. Tables Huffman et
  fenetre de synthese : PDMP3, domaine public (Krister Lagerstrom,
  technosaurus, Erik Hofman) ; tables de bandes et facteurs LSF :
  minimp3, CC0.
  Adaptations pour OS/2-0 : lecture par DosRead (utilisable dans un fil
  d'execution), erreurs par DecFail, table |x|^(4/3), sortie par DecEmit
  (procedure du programme).
  Adaptations pour le Compteur de decibels : la synthese rend des reels
  (PCMf, sans ecretage a 16 bits : les cretes au-dessus de 0 dBFS d'un
  MP3 restent mesurables), sans egaliseur ni spectre ; une erreur dans une
  trame ne fait que sauter la trame (DecFail, SetJmp/LongJmp). }

Const
 MaxFrame = 2048;
 MaxWaveData = 2147483600;
 MP3Pi = 3.14159265358979323846;

Type
 TMBytes = Array[0..4095] Of Byte;
 PMBytes = ^TMBytes;
 TBits = Record
  Data: PMBytes;
  Position, Limit: Integer;
  Failed: Boolean;
 End;
 TBands = Array[0..39] Of Byte;
 TGranule = Record
  PartLength, BigValues, Gain, Compress, BlockType, Mixed: Integer;
  Region0, Region1, Scale, PreFlag, CountTable: Integer;
  Tables, SubGain: Array[0..2] Of Integer;
  LongBands, ShortBands: Integer;
  Bands: TBands;
  Factors, Intensity: Array[0..39] Of Integer;
 End;
 THeader = Record
  Version, Channels, Mode, Extension, FrequencyIndex, BandIndex: Integer;
  FrameSize, SideSize, SideOffset, Granules: Integer;
  Rate, BitRate: LongInt;
  Protected: Boolean;
 End;
 TDecoder = Record
  X: Array[0..1,0..575] Of Double;
  Overlap: Array[0..1,0..31,0..17] Of Double;
  V: Array[0..1,0..1023] Of Double;
  Scratch: Array[0..575] Of Double;
  PCMf: Array[0..2303] Of Single;
  Main: TMBytes;
  Reservoir: Array[0..510] Of Byte;
  ReservoirSize: Integer;
  VOff: Array[0..1] Of Integer;    { debut du bloc le plus recent dans V (anneau) }
  G: Array[0..1,0..1] Of TGranule;
  SCFSI: Array[0..1,0..3] Of Integer;
 End;
 PDecoder = ^TDecoder;
 TTransforms = Record
  Synthesis: Array[0..63,0..31] Of Double;
  Cos32: Array[0..32,0..15] Of Double;    { cos(m(2j+1)pi/64) : synthese rapide }
  LongCos: Array[0..35,0..17] Of Double;
  ShortCos: Array[0..11,0..5] Of Double;
  Window: Array[0..3,0..35] Of Double;
  CS, CA: Array[0..7] Of Double;
 End;
 PTransforms = ^TTransforms;
 TPow43 = Array[0..8206] Of Double;

Const
 HuffTree: Array[0..2803] Of Word = (
 $0201,$0000,$0201,$0010,$0201,$0001,$0011,$0201,$0000,$0401,$0201,$0010,
 $0001,$0201,$0011,$0401,$0201,$0020,$0021,$0201,$0012,$0201,$0002,$0022,
 $0401,$0201,$0000,$0001,$0201,$0011,$0201,$0010,$0401,$0201,$0020,$0021,
 $0201,$0012,$0201,$0002,$0022,$0201,$0000,$0401,$0201,$0010,$0001,$0201,
 $0011,$0801,$0401,$0201,$0020,$0002,$0201,$0021,$0012,$0801,$0401,$0201,
 $0022,$0030,$0201,$0003,$0013,$0201,$0031,$0201,$0032,$0201,$0023,$0033,
 $0601,$0401,$0201,$0000,$0010,$0011,$0601,$0201,$0001,$0201,$0020,$0021,
 $0601,$0201,$0012,$0201,$0002,$0022,$0401,$0201,$0031,$0013,$0401,$0201,
 $0030,$0032,$0201,$0023,$0201,$0003,$0033,$0201,$0000,$0401,$0201,$0010,
 $0001,$0801,$0201,$0011,$0401,$0201,$0020,$0002,$0021,$1201,$0601,$0201,
 $0012,$0201,$0022,$0030,$0401,$0201,$0031,$0013,$0401,$0201,$0003,$0032,
 $0201,$0023,$0004,$0a01,$0401,$0201,$0040,$0041,$0201,$0014,$0201,$0042,
 $0024,$0c01,$0601,$0401,$0201,$0033,$0043,$0050,$0401,$0201,$0034,$0005,
 $0051,$0601,$0201,$0015,$0201,$0052,$0025,$0401,$0201,$0044,$0035,$0401,
 $0201,$0053,$0054,$0201,$0045,$0055,$0601,$0201,$0000,$0201,$0010,$0001,
 $0201,$0011,$0401,$0201,$0021,$0012,$0e01,$0401,$0201,$0020,$0002,$0201,
 $0022,$0401,$0201,$0030,$0003,$0201,$0031,$0013,$0e01,$0801,$0401,$0201,
 $0032,$0023,$0201,$0040,$0004,$0201,$0041,$0201,$0014,$0042,$0c01,$0601,
 $0201,$0024,$0201,$0033,$0050,$0401,$0201,$0043,$0034,$0051,$0601,$0201,
 $0015,$0201,$0005,$0052,$0601,$0201,$0025,$0201,$0044,$0035,$0201,$0053,
 $0201,$0045,$0201,$0054,$0055,$0801,$0401,$0201,$0000,$0010,$0201,$0001,
 $0011,$0a01,$0401,$0201,$0020,$0021,$0201,$0012,$0201,$0002,$0022,$0c01,
 $0601,$0401,$0201,$0030,$0003,$0031,$0201,$0013,$0201,$0032,$0023,$0c01,
 $0401,$0201,$0041,$0014,$0401,$0201,$0040,$0033,$0201,$0042,$0024,$0a01,
 $0601,$0401,$0201,$0004,$0050,$0043,$0201,$0034,$0051,$0801,$0401,$0201,
 $0015,$0052,$0201,$0025,$0044,$0601,$0401,$0201,$0005,$0054,$0053,$0201,
 $0035,$0201,$0045,$0055,$0201,$0000,$0401,$0201,$0010,$0001,$0a01,$0201,
 $0011,$0401,$0201,$0020,$0002,$0201,$0021,$0012,$1c01,$0801,$0401,$0201,
 $0022,$0030,$0201,$0031,$0013,$0801,$0401,$0201,$0003,$0032,$0201,$0023,
 $0040,$0401,$0201,$0041,$0014,$0401,$0201,$0004,$0033,$0201,$0042,$0024,
 $1c01,$0a01,$0601,$0401,$0201,$0050,$0005,$0060,$0201,$0061,$0016,$0c01,
 $0601,$0401,$0201,$0043,$0034,$0051,$0201,$0015,$0201,$0052,$0025,$0401,
 $0201,$0026,$0036,$0071,$1401,$0801,$0201,$0017,$0401,$0201,$0044,$0053,
 $0006,$0601,$0401,$0201,$0035,$0045,$0062,$0201,$0070,$0201,$0007,$0064,
 $0e01,$0401,$0201,$0072,$0027,$0601,$0201,$0063,$0201,$0054,$0055,$0201,
 $0046,$0073,$0801,$0401,$0201,$0037,$0065,$0201,$0056,$0074,$0601,$0201,
 $0047,$0201,$0066,$0075,$0401,$0201,$0057,$0076,$0201,$0067,$0077,$0601,
 $0201,$0000,$0201,$0010,$0001,$0801,$0201,$0011,$0401,$0201,$0020,$0002,
 $0012,$1801,$0801,$0201,$0021,$0201,$0022,$0201,$0030,$0003,$0401,$0201,
 $0031,$0013,$0401,$0201,$0032,$0023,$0401,$0201,$0040,$0004,$0201,$0041,
 $0014,$1e01,$1001,$0a01,$0401,$0201,$0042,$0024,$0401,$0201,$0033,$0043,
 $0050,$0401,$0201,$0034,$0051,$0061,$0601,$0201,$0016,$0201,$0006,$0026,
 $0201,$0062,$0201,$0015,$0201,$0005,$0052,$1001,$0a01,$0601,$0401,$0201,
 $0025,$0044,$0060,$0201,$0063,$0036,$0401,$0201,$0070,$0017,$0071,$1001,
 $0601,$0401,$0201,$0007,$0064,$0072,$0201,$0027,$0401,$0201,$0053,$0035,
 $0201,$0054,$0045,$0a01,$0401,$0201,$0046,$0073,$0201,$0037,$0201,$0065,
 $0056,$0a01,$0601,$0401,$0201,$0055,$0057,$0074,$0201,$0047,$0066,$0401,
 $0201,$0075,$0076,$0201,$0067,$0077,$0c01,$0401,$0201,$0010,$0001,$0201,
 $0011,$0201,$0000,$0201,$0020,$0002,$1001,$0401,$0201,$0021,$0012,$0401,
 $0201,$0022,$0031,$0201,$0013,$0201,$0030,$0201,$0003,$0040,$1a01,$0801,
 $0401,$0201,$0032,$0023,$0201,$0041,$0033,$0a01,$0401,$0201,$0014,$0042,
 $0201,$0024,$0201,$0004,$0050,$0401,$0201,$0043,$0034,$0201,$0051,$0015,
 $1c01,$0e01,$0801,$0401,$0201,$0052,$0025,$0201,$0053,$0035,$0401,$0201,
 $0060,$0016,$0061,$0401,$0201,$0062,$0026,$0601,$0401,$0201,$0005,$0006,
 $0044,$0201,$0054,$0045,$1201,$0a01,$0401,$0201,$0063,$0036,$0401,$0201,
 $0070,$0007,$0071,$0401,$0201,$0017,$0064,$0201,$0046,$0072,$0a01,$0601,
 $0201,$0027,$0201,$0055,$0073,$0201,$0037,$0056,$0801,$0401,$0201,$0065,
 $0074,$0201,$0047,$0066,$0401,$0201,$0075,$0057,$0201,$0076,$0201,$0067,
 $0077,$0201,$0000,$0601,$0201,$0010,$0201,$0001,$0011,$1c01,$0801,$0401,
 $0201,$0020,$0002,$0201,$0021,$0012,$0801,$0401,$0201,$0022,$0030,$0201,
 $0003,$0031,$0601,$0201,$0013,$0201,$0032,$0023,$0401,$0201,$0040,$0004,
 $0041,$4601,$1c01,$0e01,$0601,$0201,$0014,$0201,$0033,$0042,$0401,$0201,
 $0024,$0050,$0201,$0043,$0034,$0401,$0201,$0051,$0015,$0401,$0201,$0005,
 $0052,$0201,$0025,$0201,$0044,$0053,$0e01,$0801,$0401,$0201,$0060,$0006,
 $0201,$0061,$0016,$0401,$0201,$0080,$0008,$0081,$1001,$0801,$0401,$0201,
 $0035,$0062,$0201,$0026,$0054,$0401,$0201,$0045,$0063,$0201,$0036,$0070,
 $0601,$0401,$0201,$0007,$0055,$0071,$0201,$0017,$0201,$0027,$0037,$4801,
 $1801,$0c01,$0401,$0201,$0018,$0082,$0201,$0028,$0401,$0201,$0064,$0046,
 $0072,$0801,$0401,$0201,$0084,$0048,$0201,$0090,$0009,$0201,$0091,$0019,
 $1801,$0e01,$0801,$0401,$0201,$0073,$0065,$0201,$0056,$0074,$0401,$0201,
 $0047,$0066,$0083,$0601,$0201,$0038,$0201,$0075,$0057,$0201,$0092,$0029,
 $0e01,$0801,$0401,$0201,$0067,$0085,$0201,$0058,$0039,$0201,$0093,$0201,
 $0049,$0086,$0601,$0201,$00a0,$0201,$0068,$000a,$0201,$00a1,$001a,$4401,
 $1801,$0c01,$0401,$0201,$00a2,$002a,$0401,$0201,$0095,$0059,$0201,$00a3,
 $003a,$0801,$0401,$0201,$004a,$0096,$0201,$00b0,$000b,$0201,$00b1,$001b,
 $1401,$0801,$0201,$00b2,$0401,$0201,$0076,$0077,$0094,$0601,$0401,$0201,
 $0087,$0078,$00a4,$0401,$0201,$0069,$00a5,$002b,$0c01,$0601,$0401,$0201,
 $005a,$0088,$00b3,$0201,$003b,$0201,$0079,$00a6,$0601,$0401,$0201,$006a,
 $00b4,$00c0,$0401,$0201,$000c,$0098,$00c1,$3c01,$1601,$0a01,$0601,$0201,
 $001c,$0201,$0089,$00b5,$0201,$005b,$00c2,$0401,$0201,$002c,$003c,$0401,
 $0201,$00b6,$006b,$0201,$00c4,$004c,$1001,$0801,$0401,$0201,$00a8,$008a,
 $0201,$00d0,$000d,$0201,$00d1,$0201,$004b,$0201,$0097,$00a7,$0c01,$0601,
 $0201,$00c3,$0201,$007a,$0099,$0401,$0201,$00c5,$005c,$00b7,$0401,$0201,
 $001d,$00d2,$0201,$002d,$0201,$007b,$00d3,$3401,$1c01,$0c01,$0401,$0201,
 $003d,$00c6,$0401,$0201,$006c,$00a9,$0201,$009a,$00d4,$0801,$0401,$0201,
 $00b8,$008b,$0201,$004d,$00c7,$0401,$0201,$007c,$00d5,$0201,$005d,$00e0,
 $0a01,$0401,$0201,$00e1,$001e,$0401,$0201,$000e,$002e,$00e2,$0801,$0401,
 $0201,$00e3,$006d,$0201,$008c,$00e4,$0401,$0201,$00e5,$00ba,$00f0,$2601,
 $1001,$0401,$0201,$00f1,$001f,$0601,$0401,$0201,$00aa,$009b,$00b9,$0201,
 $003e,$0201,$00d6,$00c8,$0c01,$0601,$0201,$004e,$0201,$00d7,$007d,$0201,
 $00ab,$0201,$005e,$00c9,$0601,$0201,$000f,$0201,$009c,$006e,$0201,$00f2,
 $002f,$2001,$1001,$0601,$0401,$0201,$00d8,$008d,$003f,$0601,$0201,$00f3,
 $0201,$00e6,$00ca,$0201,$00f4,$004f,$0801,$0401,$0201,$00bb,$00ac,$0201,
 $00e7,$00f5,$0401,$0201,$00d9,$009d,$0201,$005f,$00e8,$1e01,$0c01,$0601,
 $0201,$006f,$0201,$00f6,$00cb,$0401,$0201,$00bc,$00ad,$00da,$0801,$0201,
 $00f7,$0401,$0201,$007e,$007f,$008e,$0601,$0401,$0201,$009e,$00ae,$00cc,
 $0201,$00f8,$008f,$1201,$0801,$0401,$0201,$00db,$00bd,$0201,$00ea,$00f9,
 $0401,$0201,$009f,$00eb,$0201,$00be,$0201,$00cd,$00fa,$0e01,$0401,$0201,
 $00dd,$00ec,$0601,$0401,$0201,$00e9,$00af,$00dc,$0201,$00ce,$00fb,$0801,
 $0401,$0201,$00bf,$00de,$0201,$00cf,$00ee,$0401,$0201,$00df,$00ef,$0201,
 $00ff,$0201,$00ed,$0201,$00fd,$0201,$00fc,$00fe,$1001,$0601,$0201,$0000,
 $0201,$0010,$0001,$0201,$0011,$0401,$0201,$0020,$0002,$0201,$0021,$0012,
 $3201,$1001,$0601,$0201,$0022,$0201,$0030,$0031,$0601,$0201,$0013,$0201,
 $0003,$0040,$0201,$0032,$0023,$0e01,$0601,$0401,$0201,$0004,$0014,$0041,
 $0401,$0201,$0033,$0042,$0201,$0024,$0043,$0a01,$0601,$0201,$0034,$0201,
 $0050,$0005,$0201,$0051,$0015,$0401,$0201,$0052,$0025,$0401,$0201,$0044,
 $0053,$0061,$5a01,$2401,$1201,$0a01,$0601,$0201,$0035,$0201,$0060,$0006,
 $0201,$0016,$0062,$0401,$0201,$0026,$0054,$0201,$0045,$0063,$0a01,$0601,
 $0201,$0036,$0201,$0070,$0007,$0201,$0071,$0055,$0401,$0201,$0017,$0064,
 $0201,$0072,$0027,$1801,$1001,$0801,$0401,$0201,$0046,$0073,$0201,$0037,
 $0065,$0401,$0201,$0056,$0080,$0201,$0008,$0074,$0401,$0201,$0081,$0018,
 $0201,$0082,$0028,$1001,$0801,$0401,$0201,$0047,$0066,$0201,$0083,$0038,
 $0401,$0201,$0075,$0057,$0201,$0084,$0048,$0601,$0401,$0201,$0090,$0019,
 $0091,$0401,$0201,$0092,$0076,$0201,$0067,$0029,$5c01,$2401,$1201,$0a01,
 $0401,$0201,$0085,$0058,$0401,$0201,$0009,$0077,$0093,$0401,$0201,$0039,
 $0094,$0201,$0049,$0086,$0a01,$0601,$0201,$0068,$0201,$00a0,$000a,$0201,
 $00a1,$001a,$0401,$0201,$00a2,$002a,$0201,$0095,$0059,$1a01,$0e01,$0601,
 $0201,$00a3,$0201,$003a,$0087,$0401,$0201,$0078,$00a4,$0201,$004a,$0096,
 $0601,$0401,$0201,$0069,$00b0,$00b1,$0401,$0201,$001b,$00a5,$00b2,$0e01,
 $0801,$0401,$0201,$005a,$002b,$0201,$0088,$0097,$0201,$00b3,$0201,$0079,
 $003b,$0801,$0401,$0201,$006a,$00b4,$0201,$004b,$00c1,$0401,$0201,$0098,
 $0089,$0201,$001c,$00b5,$5001,$2201,$1001,$0601,$0401,$0201,$005b,$002c,
 $00c2,$0601,$0401,$0201,$000b,$00c0,$00a6,$0201,$00a7,$007a,$0a01,$0401,
 $0201,$00c3,$003c,$0401,$0201,$000c,$0099,$00b6,$0401,$0201,$006b,$00c4,
 $0201,$004c,$00a8,$1401,$0a01,$0401,$0201,$008a,$00c5,$0401,$0201,$00d0,
 $005c,$00d1,$0401,$0201,$00b7,$007b,$0201,$001d,$0201,$000d,$002d,$0c01,
 $0401,$0201,$00d2,$00d3,$0401,$0201,$003d,$00c6,$0201,$006c,$00a9,$0601,
 $0401,$0201,$009a,$00b8,$00d4,$0401,$0201,$008b,$004d,$0201,$00c7,$007c,
 $4401,$2201,$1201,$0a01,$0401,$0201,$00d5,$005d,$0401,$0201,$00e0,$000e,
 $00e1,$0401,$0201,$001e,$00e2,$0201,$00aa,$002e,$0801,$0401,$0201,$00b9,
 $009b,$0201,$00e3,$00d6,$0401,$0201,$006d,$003e,$0201,$00c8,$008c,$1001,
 $0801,$0401,$0201,$00e4,$004e,$0201,$00d7,$007d,$0401,$0201,$00e5,$00ba,
 $0201,$00ab,$005e,$0801,$0401,$0201,$00c9,$009c,$0201,$00f1,$001f,$0601,
 $0401,$0201,$00f0,$006e,$00f2,$0201,$002f,$00e6,$2601,$1201,$0801,$0401,
 $0201,$00d8,$00f3,$0201,$003f,$00f4,$0601,$0201,$004f,$0201,$008d,$00d9,
 $0201,$00bb,$00ca,$0801,$0401,$0201,$00ac,$00e7,$0201,$007e,$00f5,$0801,
 $0401,$0201,$009d,$005f,$0201,$00e8,$008e,$0201,$00f6,$00cb,$2201,$1201,
 $0a01,$0601,$0401,$0201,$000f,$00ae,$006f,$0201,$00bc,$00da,$0401,$0201,
 $00ad,$00f7,$0201,$007f,$00e9,$0801,$0401,$0201,$009e,$00cc,$0201,$00f8,
 $008f,$0401,$0201,$00db,$00bd,$0201,$00ea,$00f9,$1001,$0801,$0401,$0201,
 $009f,$00dc,$0201,$00cd,$00eb,$0401,$0201,$00be,$00fa,$0201,$00af,$00dd,
 $0e01,$0601,$0401,$0201,$00ec,$00ce,$00fb,$0401,$0201,$00bf,$00ed,$0201,
 $00de,$00fc,$0601,$0401,$0201,$00cf,$00fd,$00ee,$0401,$0201,$00df,$00fe,
 $0201,$00ef,$00ff,$0201,$0000,$0601,$0201,$0010,$0201,$0001,$0011,$2a01,
 $0801,$0401,$0201,$0020,$0002,$0201,$0021,$0012,$0a01,$0601,$0201,$0022,
 $0201,$0030,$0003,$0201,$0031,$0013,$0a01,$0401,$0201,$0032,$0023,$0401,
 $0201,$0040,$0004,$0041,$0601,$0201,$0014,$0201,$0033,$0042,$0401,$0201,
 $0024,$0050,$0201,$0043,$0034,$8a01,$2801,$1001,$0601,$0401,$0201,$0005,
 $0015,$0051,$0401,$0201,$0052,$0025,$0401,$0201,$0044,$0035,$0053,$0a01,
 $0601,$0401,$0201,$0060,$0006,$0061,$0201,$0016,$0062,$0801,$0401,$0201,
 $0026,$0054,$0201,$0045,$0063,$0401,$0201,$0036,$0070,$0071,$2801,$1201,
 $0801,$0201,$0017,$0201,$0007,$0201,$0055,$0064,$0401,$0201,$0072,$0027,
 $0401,$0201,$0046,$0065,$0073,$0a01,$0601,$0201,$0037,$0201,$0056,$0008,
 $0201,$0080,$0081,$0601,$0201,$0018,$0201,$0074,$0047,$0201,$0082,$0201,
 $0028,$0066,$1801,$0e01,$0801,$0401,$0201,$0083,$0038,$0201,$0075,$0084,
 $0401,$0201,$0048,$0090,$0091,$0601,$0201,$0019,$0201,$0009,$0076,$0201,
 $0092,$0029,$0e01,$0801,$0401,$0201,$0085,$0058,$0201,$0093,$0039,$0401,
 $0201,$00a0,$000a,$001a,$0801,$0201,$00a2,$0201,$0067,$0201,$0057,$0049,
 $0601,$0201,$0094,$0201,$0077,$0086,$0201,$00a1,$0201,$0068,$0095,$dc01,
 $7e01,$3201,$1a01,$0c01,$0601,$0201,$002a,$0201,$0059,$003a,$0201,$00a3,
 $0201,$0087,$0078,$0801,$0401,$0201,$00a4,$004a,$0201,$0096,$0069,$0401,
 $0201,$00b0,$000b,$00b1,$0a01,$0401,$0201,$001b,$00b2,$0201,$002b,$0201,
 $00a5,$005a,$0601,$0201,$00b3,$0201,$00a6,$006a,$0401,$0201,$00b4,$004b,
 $0201,$000c,$00c1,$1e01,$0e01,$0601,$0401,$0201,$00b5,$00c2,$002c,$0401,
 $0201,$00a7,$00c3,$0201,$006b,$00c4,$0801,$0201,$001d,$0401,$0201,$0088,
 $0097,$003b,$0401,$0201,$00d1,$00d2,$0201,$002d,$00d3,$1201,$0601,$0401,
 $0201,$001e,$002e,$00e2,$0601,$0401,$0201,$0079,$0098,$00c0,$0201,$001c,
 $0201,$0089,$005b,$0e01,$0601,$0201,$003c,$0201,$007a,$00b6,$0401,$0201,
 $004c,$0099,$0201,$00a8,$008a,$0601,$0201,$000d,$0201,$00c5,$005c,$0401,
 $0201,$003d,$00c6,$0201,$006c,$009a,$5801,$5601,$2401,$1001,$0801,$0401,
 $0201,$008b,$004d,$0201,$00c7,$007c,$0401,$0201,$00d5,$005d,$0201,$00e0,
 $000e,$0801,$0201,$00e3,$0401,$0201,$00d0,$00b7,$007b,$0601,$0401,$0201,
 $00a9,$00b8,$00d4,$0201,$00e1,$0201,$00aa,$00b9,$1801,$0a01,$0601,$0401,
 $0201,$009b,$00d6,$006d,$0201,$003e,$00c8,$0601,$0401,$0201,$008c,$00e4,
 $004e,$0401,$0201,$00d7,$00e5,$0201,$00ba,$00ab,$0c01,$0401,$0201,$009c,
 $00e6,$0401,$0201,$006e,$00d8,$0201,$008d,$00bb,$0801,$0401,$0201,$00e7,
 $009d,$0201,$00e8,$008e,$0401,$0201,$00cb,$00bc,$009e,$00f1,$0201,$001f,
 $0201,$000f,$002f,$4201,$3801,$0201,$00f2,$3401,$3201,$1401,$0801,$0201,
 $00bd,$0201,$005e,$0201,$007d,$00c9,$0601,$0201,$00ca,$0201,$00ac,$007e,
 $0401,$0201,$00da,$00ad,$00cc,$0a01,$0601,$0201,$00ae,$0201,$00db,$00dc,
 $0201,$00cd,$00be,$0601,$0401,$0201,$00eb,$00ed,$00ee,$0601,$0401,$0201,
 $00d9,$00ea,$00e9,$0201,$00de,$0401,$0201,$00dd,$00ec,$00ce,$003f,$00f0,
 $0401,$0201,$00f3,$00f4,$0201,$004f,$0201,$00f5,$005f,$0a01,$0201,$00ff,
 $0401,$0201,$00f6,$006f,$0201,$00f7,$007f,$0c01,$0601,$0201,$008f,$0201,
 $00f8,$00f9,$0401,$0201,$009f,$00fa,$00af,$0801,$0401,$0201,$00fb,$00bf,
 $0201,$00fc,$00cf,$0401,$0201,$00fd,$00df,$0201,$00fe,$00ef,$3c01,$0801,
 $0401,$0201,$0000,$0010,$0201,$0001,$0011,$0e01,$0601,$0401,$0201,$0020,
 $0002,$0021,$0201,$0012,$0201,$0022,$0201,$0030,$0003,$0e01,$0401,$0201,
 $0031,$0013,$0401,$0201,$0032,$0023,$0401,$0201,$0040,$0004,$0041,$0801,
 $0401,$0201,$0014,$0033,$0201,$0042,$0024,$0601,$0401,$0201,$0043,$0034,
 $0051,$0601,$0401,$0201,$0050,$0005,$0015,$0201,$0052,$0025,$fa01,$6201,
 $2201,$1201,$0a01,$0401,$0201,$0044,$0053,$0201,$0035,$0201,$0060,$0006,
 $0401,$0201,$0061,$0016,$0201,$0062,$0026,$0801,$0401,$0201,$0054,$0045,
 $0201,$0063,$0036,$0401,$0201,$0071,$0055,$0201,$0064,$0046,$2001,$0e01,
 $0601,$0201,$0072,$0201,$0027,$0037,$0201,$0073,$0401,$0201,$0070,$0007,
 $0017,$0a01,$0401,$0201,$0065,$0056,$0401,$0201,$0080,$0008,$0081,$0401,
 $0201,$0074,$0047,$0201,$0018,$0082,$1001,$0801,$0401,$0201,$0028,$0066,
 $0201,$0083,$0038,$0401,$0201,$0075,$0057,$0201,$0084,$0048,$0801,$0401,
 $0201,$0091,$0019,$0201,$0092,$0076,$0401,$0201,$0067,$0029,$0201,$0085,
 $0058,$5c01,$2201,$1001,$0801,$0401,$0201,$0093,$0039,$0201,$0094,$0049,
 $0401,$0201,$0077,$0086,$0201,$0068,$00a1,$0801,$0401,$0201,$00a2,$002a,
 $0201,$0095,$0059,$0401,$0201,$00a3,$003a,$0201,$0087,$0201,$0078,$004a,
 $1601,$0c01,$0401,$0201,$00a4,$0096,$0401,$0201,$0069,$00b1,$0201,$001b,
 $00a5,$0601,$0201,$00b2,$0201,$005a,$002b,$0201,$0088,$00b3,$1001,$0a01,
 $0601,$0201,$0090,$0201,$0009,$00a0,$0201,$0097,$0079,$0401,$0201,$00a6,
 $006a,$00b4,$0c01,$0601,$0201,$001a,$0201,$000a,$00b0,$0201,$003b,$0201,
 $000b,$00c0,$0401,$0201,$004b,$00c1,$0201,$0098,$0089,$4301,$2201,$1001,
 $0801,$0401,$0201,$001c,$00b5,$0201,$005b,$00c2,$0401,$0201,$002c,$00a7,
 $0201,$007a,$00c3,$0a01,$0601,$0201,$003c,$0201,$000c,$00d0,$0201,$00b6,
 $006b,$0401,$0201,$00c4,$004c,$0201,$0099,$00a8,$1001,$0801,$0401,$0201,
 $008a,$00c5,$0201,$005c,$00d1,$0401,$0201,$00b7,$007b,$0201,$001d,$00d2,
 $0901,$0401,$0201,$002d,$00d3,$0201,$003d,$00c6,$55fa,$0401,$0201,$006c,
 $00a9,$0201,$009a,$00d4,$2001,$1001,$0801,$0401,$0201,$00b8,$008b,$0201,
 $004d,$00c7,$0401,$0201,$007c,$00d5,$0201,$005d,$00e1,$0801,$0401,$0201,
 $001e,$00e2,$0201,$00aa,$00b9,$0401,$0201,$009b,$00e3,$0201,$00d6,$006d,
 $1401,$0a01,$0601,$0201,$003e,$0201,$002e,$004e,$0201,$00c8,$008c,$0401,
 $0201,$00e4,$00d7,$0401,$0201,$007d,$00ab,$00e5,$0a01,$0401,$0201,$00ba,
 $005e,$0201,$00c9,$0201,$009c,$006e,$0801,$0201,$00e6,$0201,$000d,$0201,
 $00e0,$000e,$0401,$0201,$00d8,$008d,$0201,$00bb,$00ca,$4a01,$0201,$00ff,
 $4001,$3a01,$2001,$1001,$0801,$0401,$0201,$00ac,$00e7,$0201,$007e,$00d9,
 $0401,$0201,$009d,$00e8,$0201,$008e,$00cb,$0801,$0401,$0201,$00bc,$00da,
 $0201,$00ad,$00e9,$0401,$0201,$009e,$00cc,$0201,$00db,$00bd,$1001,$0801,
 $0401,$0201,$00ea,$00ae,$0201,$00dc,$00cd,$0401,$0201,$00eb,$00be,$0201,
 $00dd,$00ec,$0801,$0401,$0201,$00ce,$00ed,$0201,$00de,$00ee,$000f,$0401,
 $0201,$00f0,$001f,$00f1,$0401,$0201,$00f2,$002f,$0201,$00f3,$003f,$1201,
 $0801,$0401,$0201,$00f4,$004f,$0201,$00f5,$005f,$0401,$0201,$00f6,$006f,
 $0201,$00f7,$0201,$007f,$008f,$0a01,$0401,$0201,$00f8,$00f9,$0401,$0201,
 $009f,$00af,$00fa,$0801,$0401,$0201,$00fb,$00bf,$0201,$00fc,$00cf,$0401,
 $0201,$00fd,$00df,$0201,$00fe,$00ef,$0201,$0000,$0801,$0401,$0201,$0008,
 $0004,$0201,$0001,$0002,$0801,$0401,$0201,$000c,$000a,$0201,$0003,$0006,
 $0601,$0201,$0009,$0201,$0005,$0007,$0401,$0201,$000e,$000d,$0201,$000f,
 $000b,$1001,$0801,$0401,$0201,$0000,$0001,$0201,$0002,$0003,$0401,$0201,
 $0004,$0005,$0201,$0006,$0007,$0801,$0401,$0201,$0008,$0009,$0201,$000a,
 $000b,$0401,$0201,$000c,$000d,$0201,$000e,$000f);
 SynthWindow: Array[0..511] Of Double = (
 0.000000000,-0.000015259,-0.000015259,-0.000015259,-0.000015259,-0.000015259,
 -0.000015259,-0.000030518,-0.000030518,-0.000030518,-0.000030518,-0.000045776,
 -0.000045776,-0.000061035,-0.000061035,-0.000076294,-0.000076294,-0.000091553,
 -0.000106812,-0.000106812,-0.000122070,-0.000137329,-0.000152588,-0.000167847,
 -0.000198364,-0.000213623,-0.000244141,-0.000259399,-0.000289917,-0.000320435,
 -0.000366211,-0.000396729,-0.000442505,-0.000473022,-0.000534058,-0.000579834,
 -0.000625610,-0.000686646,-0.000747681,-0.000808716,-0.000885010,-0.000961304,
 -0.001037598,-0.001113892,-0.001205444,-0.001296997,-0.001388550,-0.001480103,
 -0.001586914,-0.001693726,-0.001785278,-0.001907349,-0.002014160,-0.002120972,
 -0.002243042,-0.002349854,-0.002456665,-0.002578735,-0.002685547,-0.002792358,
 -0.002899170,-0.002990723,-0.003082275,-0.003173828,0.003250122,0.003326416,
 0.003387451,0.003433228,0.003463745,0.003479004,0.003479004,0.003463745,
 0.003417969,0.003372192,0.003280640,0.003173828,0.003051758,0.002883911,
 0.002700806,0.002487183,0.002227783,0.001937866,0.001617432,0.001266479,
 0.000869751,0.000442505,-0.000030518,-0.000549316,-0.001098633,-0.001693726,
 -0.002334595,-0.003005981,-0.003723145,-0.004486084,-0.005294800,-0.006118774,
 -0.007003784,-0.007919312,-0.008865356,-0.009841919,-0.010848999,-0.011886597,
 -0.012939453,-0.014022827,-0.015121460,-0.016235352,-0.017349243,-0.018463135,
 -0.019577026,-0.020690918,-0.021789551,-0.022857666,-0.023910522,-0.024932861,
 -0.025909424,-0.026840210,-0.027725220,-0.028533936,-0.029281616,-0.029937744,
 -0.030532837,-0.031005859,-0.031387329,-0.031661987,-0.031814575,-0.031845093,
 -0.031738281,-0.031478882,0.031082153,0.030517578,0.029785156,0.028884888,
 0.027801514,0.026535034,0.025085449,0.023422241,0.021575928,0.019531250,
 0.017257690,0.014801025,0.012115479,0.009231567,0.006134033,0.002822876,
 -0.000686646,-0.004394531,-0.008316040,-0.012420654,-0.016708374,-0.021179199,
 -0.025817871,-0.030609131,-0.035552979,-0.040634155,-0.045837402,-0.051132202,
 -0.056533813,-0.061996460,-0.067520142,-0.073059082,-0.078628540,-0.084182739,
 -0.089706421,-0.095169067,-0.100540161,-0.105819702,-0.110946655,-0.115921021,
 -0.120697021,-0.125259399,-0.129562378,-0.133590698,-0.137298584,-0.140670776,
 -0.143676758,-0.146255493,-0.148422241,-0.150115967,-0.151306152,-0.151962280,
 -0.152069092,-0.151596069,-0.150497437,-0.148773193,-0.146362305,-0.143264771,
 -0.139450073,-0.134887695,-0.129577637,-0.123474121,-0.116577148,-0.108856201,
 0.100311279,0.090927124,0.080688477,0.069595337,0.057617188,0.044784546,
 0.031082153,0.016510010,0.001068115,-0.015228271,-0.032379150,-0.050354004,
 -0.069168091,-0.088775635,-0.109161377,-0.130310059,-0.152206421,-0.174789429,
 -0.198059082,-0.221984863,-0.246505737,-0.271591187,-0.297210693,-0.323318481,
 -0.349868774,-0.376800537,-0.404083252,-0.431655884,-0.459472656,-0.487472534,
 -0.515609741,-0.543823242,-0.572036743,-0.600219727,-0.628295898,-0.656219482,
 -0.683914185,-0.711318970,-0.738372803,-0.765029907,-0.791213989,-0.816864014,
 -0.841949463,-0.866363525,-0.890090942,-0.913055420,-0.935195923,-0.956481934,
 -0.976852417,-0.996246338,-1.014617920,-1.031936646,-1.048156738,-1.063217163,
 -1.077117920,-1.089782715,-1.101211548,-1.111373901,-1.120223999,-1.127746582,
 -1.133926392,-1.138763428,-1.142211914,-1.144287109,1.144989014,1.144287109,
 1.142211914,1.138763428,1.133926392,1.127746582,1.120223999,1.111373901,
 1.101211548,1.089782715,1.077117920,1.063217163,1.048156738,1.031936646,
 1.014617920,0.996246338,0.976852417,0.956481934,0.935195923,0.913055420,
 0.890090942,0.866363525,0.841949463,0.816864014,0.791213989,0.765029907,
 0.738372803,0.711318970,0.683914185,0.656219482,0.628295898,0.600219727,
 0.572036743,0.543823242,0.515609741,0.487472534,0.459472656,0.431655884,
 0.404083252,0.376800537,0.349868774,0.323318481,0.297210693,0.271591187,
 0.246505737,0.221984863,0.198059082,0.174789429,0.152206421,0.130310059,
 0.109161377,0.088775635,0.069168091,0.050354004,0.032379150,0.015228271,
 -0.001068115,-0.016510010,-0.031082153,-0.044784546,-0.057617188,-0.069595337,
 -0.080688477,-0.090927124,0.100311279,0.108856201,0.116577148,0.123474121,
 0.129577637,0.134887695,0.139450073,0.143264771,0.146362305,0.148773193,
 0.150497437,0.151596069,0.152069092,0.151962280,0.151306152,0.150115967,
 0.148422241,0.146255493,0.143676758,0.140670776,0.137298584,0.133590698,
 0.129562378,0.125259399,0.120697021,0.115921021,0.110946655,0.105819702,
 0.100540161,0.095169067,0.089706421,0.084182739,0.078628540,0.073059082,
 0.067520142,0.061996460,0.056533813,0.051132202,0.045837402,0.040634155,
 0.035552979,0.030609131,0.025817871,0.021179199,0.016708374,0.012420654,
 0.008316040,0.004394531,0.000686646,-0.002822876,-0.006134033,-0.009231567,
 -0.012115479,-0.014801025,-0.017257690,-0.019531250,-0.021575928,-0.023422241,
 -0.025085449,-0.026535034,-0.027801514,-0.028884888,-0.029785156,-0.030517578,
 0.031082153,0.031478882,0.031738281,0.031845093,0.031814575,0.031661987,
 0.031387329,0.031005859,0.030532837,0.029937744,0.029281616,0.028533936,
 0.027725220,0.026840210,0.025909424,0.024932861,0.023910522,0.022857666,
 0.021789551,0.020690918,0.019577026,0.018463135,0.017349243,0.016235352,
 0.015121460,0.014022827,0.012939453,0.011886597,0.010848999,0.009841919,
 0.008865356,0.007919312,0.007003784,0.006118774,0.005294800,0.004486084,
 0.003723145,0.003005981,0.002334595,0.001693726,0.001098633,0.000549316,
 0.000030518,-0.000442505,-0.000869751,-0.001266479,-0.001617432,-0.001937866,
 -0.002227783,-0.002487183,-0.002700806,-0.002883911,-0.003051758,-0.003173828,
 -0.003280640,-0.003372192,-0.003417969,-0.003463745,-0.003479004,-0.003479004,
 -0.003463745,-0.003433228,-0.003387451,-0.003326416,0.003250122,0.003173828,
 0.003082275,0.002990723,0.002899170,0.002792358,0.002685547,0.002578735,
 0.002456665,0.002349854,0.002243042,0.002120972,0.002014160,0.001907349,
 0.001785278,0.001693726,0.001586914,0.001480103,0.001388550,0.001296997,
 0.001205444,0.001113892,0.001037598,0.000961304,0.000885010,0.000808716,
 0.000747681,0.000686646,0.000625610,0.000579834,0.000534058,0.000473022,
 0.000442505,0.000396729,0.000366211,0.000320435,0.000289917,0.000259399,
 0.000244141,0.000213623,0.000198364,0.000167847,0.000152588,0.000137329,
 0.000122070,0.000106812,0.000106812,0.000091553,0.000076294,0.000076294,
 0.000061035,0.000061035,0.000045776,0.000045776,0.000030518,0.000030518,
 0.000030518,0.000030518,0.000015259,0.000015259,0.000015259,0.000015259,
 0.000015259,0.000015259);
 HuffOffset: Array[0..33] Of Integer = (
 0,0,7,24,0,41,72,103,174,245,316,443,
 570,697,0,1208,1719,1719,1719,1719,1719,1719,1719,1719,
 2230,2230,2230,2230,2230,2230,2230,2230,2742,2773);
 HuffLength: Array[0..33] Of Integer = (
 0,7,17,17,0,31,31,71,71,71,127,127,
 127,511,0,511,511,511,511,511,511,511,511,511,
 512,512,512,512,512,512,512,512,31,31);
 HuffLinBits: Array[0..33] Of Integer = (
 0,0,0,0,0,0,0,0,0,0,0,0,
 0,0,0,0,1,2,3,4,6,8,10,13,
 4,5,6,7,8,9,11,13,0,0);
 LongWidths: Array[0..7] Of TBands = (
 (6,6,6,6,6,6,8,10,12,14,16,20,24,28,32,38,46,52,60,68,58,54,0,0,0,0,0,0,0,0,0,0,0,0,0,0,
 0,0,0,0),
 (12,12,12,12,12,12,16,20,24,28,32,40,48,56,64,76,90,2,2,2,2,2,0,0,0,0,0,0,0,0,0,0,0,0,0,
 0,0,0,0,0),
 (6,6,6,6,6,6,8,10,12,14,16,20,24,28,32,38,46,52,60,68,58,54,0,0,0,0,0,0,0,0,0,0,0,0,0,0,
 0,0,0,0),
 (6,6,6,6,6,6,8,10,12,14,16,18,22,26,32,38,46,54,62,70,76,36,0,0,0,0,0,0,0,0,0,0,0,0,0,0,
 0,0,0,0),
 (6,6,6,6,6,6,8,10,12,14,16,20,24,28,32,38,46,52,60,68,58,54,0,0,0,0,0,0,0,0,0,0,0,0,0,0,
 0,0,0,0),
 (4,4,4,4,4,4,6,6,8,8,10,12,16,20,24,28,34,42,50,54,76,158,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,
 0,0,0),
 (4,4,4,4,4,4,6,6,6,8,10,12,16,18,22,28,34,40,46,54,54,192,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,
 0,0,0),
 (4,4,4,4,4,4,6,6,8,10,12,16,20,24,30,38,46,56,68,84,102,26,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,
 0,0,0));
 ShortWidths: Array[0..7] Of TBands = (
 (4,4,4,4,4,4,4,4,4,6,6,6,8,8,8,10,10,10,12,12,12,14,14,14,18,18,18,24,24,24,30,30,30,40,
 40,40,18,18,18,0),
 (8,8,8,8,8,8,8,8,8,12,12,12,16,16,16,20,20,20,24,24,24,28,28,28,36,36,36,2,2,2,2,2,2,2,2,
 2,26,26,26,0),
 (4,4,4,4,4,4,4,4,4,6,6,6,6,6,6,8,8,8,10,10,10,14,14,14,18,18,18,26,26,26,32,32,32,42,42,
 42,18,18,18,0),
 (4,4,4,4,4,4,4,4,4,6,6,6,8,8,8,10,10,10,12,12,12,14,14,14,18,18,18,24,24,24,32,32,32,44,
 44,44,12,12,12,0),
 (4,4,4,4,4,4,4,4,4,6,6,6,8,8,8,10,10,10,12,12,12,14,14,14,18,18,18,24,24,24,30,30,30,40,
 40,40,18,18,18,0),
 (4,4,4,4,4,4,4,4,4,4,4,4,6,6,6,8,8,8,10,10,10,12,12,12,14,14,14,18,18,18,22,22,22,30,30,
 30,56,56,56,0),
 (4,4,4,4,4,4,4,4,4,4,4,4,6,6,6,6,6,6,10,10,10,12,12,12,14,14,14,16,16,16,20,20,20,26,26,
 26,66,66,66,0),
 (4,4,4,4,4,4,4,4,4,4,4,4,6,6,6,8,8,8,12,12,12,16,16,16,20,20,20,26,26,26,34,34,34,42,42,
 42,12,12,12,0));
 MixedWidths: Array[0..7] Of TBands = (
 (6,6,6,6,6,6,6,6,6,8,8,8,10,10,10,12,12,12,14,14,14,18,18,18,24,24,24,30,30,30,40,40,40,
 18,18,18,0,0,0,0),
 (12,12,12,4,4,4,8,8,8,12,12,12,16,16,16,20,20,20,24,24,24,28,28,28,36,36,36,2,2,2,2,2,2,
 2,2,2,26,26,26,0),
 (6,6,6,6,6,6,6,6,6,6,6,6,8,8,8,10,10,10,14,14,14,18,18,18,26,26,26,32,32,32,42,42,42,18,
 18,18,0,0,0,0),
 (6,6,6,6,6,6,6,6,6,8,8,8,10,10,10,12,12,12,14,14,14,18,18,18,24,24,24,32,32,32,44,44,44,
 12,12,12,0,0,0,0),
 (6,6,6,6,6,6,6,6,6,8,8,8,10,10,10,12,12,12,14,14,14,18,18,18,24,24,24,30,30,30,40,40,40,
 18,18,18,0,0,0,0),
 (4,4,4,4,4,4,6,6,4,4,4,6,6,6,8,8,8,10,10,10,12,12,12,14,14,14,18,18,18,22,22,22,30,30,30,
 56,56,56,0,0),
 (4,4,4,4,4,4,6,6,4,4,4,6,6,6,6,6,6,10,10,10,12,12,12,14,14,14,16,16,16,20,20,20,26,26,26,
 66,66,66,0,0),
 (4,4,4,4,4,4,6,6,4,4,4,6,6,6,8,8,8,12,12,12,16,16,16,20,20,20,26,26,26,34,34,34,42,42,42,
 12,12,12,0,0));
 FactorPartitions: Array[0..2,0..27] Of Byte = (
 (6,5,5,5,6,5,5,5,6,5,7,3,11,10,0,0,7,7,7,0,6,6,6,3,8,8,5,0),
 (8,9,6,12,6,9,9,9,6,9,12,6,15,18,0,0,6,15,12,0,6,12,9,6,6,18,9,0),
 (9,9,6,12,9,9,9,9,9,9,12,6,18,18,0,0,12,12,12,0,12,9,9,6,15,12,9,0));


Var
 DecH : LongInt;                       { fichier MP3 (DosOpen) }
 InputSize, InputEnd, InputPosition, Mp3Frames : LongInt;
 Frame: Array[0..MaxFrame-1] Of Byte;
 D: PDecoder;
 Transform: PTransforms;
 Header, FirstHeader: THeader;
 Pow43 : ^TPow43;
 DecError : Boolean;
 DecErrMsg : String;

Procedure DecEmit(Count : LongInt); Forward;


Procedure ReadAt(Position: LongInt; Var Buffer; Count: LongInt);
Var
 Actual, NewPos: LongInt;
Begin
 If (Position < 0) Or (Position > InputSize) Then DecFail('Position MP3 incorrecte.');
 If Count > InputSize - Position Then DecFail('Fichier MP3 tronque.');
 If DosSetFilePtr(DecH, Position, 0, LongInt(@NewPos)) <> 0 Then DecFail('Positionnement MP3 impossible.');
 Actual := 0;
 If (DosRead(DecH, LongInt(@Buffer), Count, LongInt(@Actual)) <> 0) Or (Actual <> Count) Then
  DecFail('Lecture MP3 incomplete.');
End;


Function ReadBits(Var B: TBits; Count: Integer): Integer;
Var
 I, Value: Integer;
Begin
 Value := 0;
 If (Count < 0) Or (Count > 15) Or (Count > B.Limit - B.Position) Then Begin
  B.Failed := True; ReadBits := 0; Exit;
 End;
 For I := 1 To Count Do Begin
  Value := (Value Shl 1) Or ((B.Data^[B.Position Div 8] Shr (7 - B.Position Mod 8)) And 1)
  ;
  Inc(B.Position);
 End;
 ReadBits := Value;
End;

Procedure StartBits(Var B: TBits; Buffer: PMBytes; FirstBit, LastBit: Integer);Begin
 B.Data := Buffer; B.Position := FirstBit; B.Limit := LastBit; B.Failed := False;
End;

Procedure ParseHeader;
Const
 Rates: Array[0..2] Of LongInt = (44100,48000,32000);
 BR1: Array[0..14] Of Integer = (0,32,40,48,56,64,80,96,112,128,160,192,224,256,320);
 BR2: Array[0..14] Of Integer = (0,8,16,24,32,40,48,56,64,80,96,112,128,144,160);
Var
 Index, Layer: Integer;
Begin
 If (Frame[0] <> 255) Or ((Frame[1] And $E0) <> $E0) Then DecFail(
 'Synchronisation MP3 incorrecte.');
 Header.Version := (Frame[1] Shr 3) And 3;
 If Header.Version = 1 Then DecFail('Version MPEG reservee.');
 Layer := (Frame[1] Shr 1) And 3;
 If Layer <> 1 Then DecFail('Seul MPEG Layer III (MP3) est accepte.');
 Index := Frame[2] Shr 4;
 If Index = 0 Then DecFail('MP3 free-format non pris en charge.');
 If Index = 15 Then DecFail('Debit MP3 invalide.');
 Header.FrequencyIndex := (Frame[2] Shr 2) And 3;
 If Header.FrequencyIndex = 3 Then DecFail('Frequence MP3 invalide.');
 Header.Rate := Rates[Header.FrequencyIndex];
 Header.BandIndex := Header.FrequencyIndex;
 If Header.Version = 3 Then Begin
  Header.BitRate := LongInt(BR1[Index]) * 1000; Header.Granules := 2;
  Inc(Header.BandIndex, 6);
 End Else
 Begin
  Header.BitRate := LongInt(BR2[Index]) * 1000; Header.Granules := 1;
  If Header.Version = 2 Then Begin
   Header.Rate := Header.Rate Div 2; Inc(Header.BandIndex, 3);
  End
  Else Header.Rate := Header.Rate Div 4;
 End;
 If Header.BandIndex > 0 Then Dec(Header.BandIndex);
 Header.Mode := Frame[3] Shr 6; Header.Extension := (Frame[3] Shr 4) And 3;
 Header.Channels := 2; If Header.Mode = 3 Then Header.Channels := 1;
 If (Frame[3] And 3) <> 0 Then DecFail('MP3 avec preaccentuation non pris en charge.');
 Header.Protected := (Frame[1] And 1) = 0;
 Header.SideOffset := 4; If Header.Protected Then Inc(Header.SideOffset, 2);
 If Header.Version = 3 Then Header.SideSize := 15 * Header.Channels + 2
                       Else Header.SideSize := 8 * Header.Channels + 1;
 Header.FrameSize := (72 * Header.Granules * Header.BitRate) Div Header.Rate + ((
 Frame[2] Shr 1) And 1);
 If (Header.FrameSize > MaxFrame) Or (Header.FrameSize <= Header.SideOffset +
 Header.SideSize) Then  DecFail('Taille de trame MP3 incorrecte.');
End;

Procedure CheckCRC;
Var
 CRC, Expected: Word;
 I, J, Feedback: Integer;
Begin
 If Not Header.Protected Then Exit;
 CRC := $FFFF; Expected := Word(Frame[4]) Shl 8 Or Frame[5];
 For I := 2 To Header.SideOffset + Header.SideSize - 1 Do If (I < 4) Or (I >= 6) Then
 For J := 7 Downto 0 Do Begin
  Feedback := ((CRC Shr 15) Xor (Frame[I] Shr J)) And 1;
  CRC := (LongInt(CRC) Shl 1) And $FFFF;
  If Feedback <> 0 Then CRC := CRC Xor $8005;
 End;
 If CRC <> Expected Then DecFail('CRC MP3 incorrect.');
End;

Procedure ReadSideInfo(Var Back: Integer);
Var
 B: TBits;
 G, C, I, Dummy: Integer;
Begin
 FillChar(D^.G, SizeOf(D^.G), 0); FillChar(D^.SCFSI, SizeOf(D^.SCFSI), 0);
 StartBits(B, @Frame, Header.SideOffset * 8, (Header.SideOffset + Header.SideSize) * 8);
 If Header.Version = 3 Then Begin
  Back := ReadBits(B, 9);
  If Header.Channels = 1 Then Dummy := ReadBits(B, 5) Else Dummy := ReadBits(B, 3);
  For C := 0 To Header.Channels - 1 Do
  For I := 0 To 3 Do D^.SCFSI[C,I] := ReadBits(B, 1);
 End Else
 Begin
  Back := ReadBits(B, 8); Dummy := ReadBits(B, Header.Channels);
 End;
 For G := 0 To Header.Granules - 1 Do
 For C := 0 To Header.Channels - 1 Do With D^.G[G,C] Do Begin
  PartLength := ReadBits(B, 12); BigValues := ReadBits(B, 9); Gain := ReadBits(B, 8);
  If BigValues > 288 Then DecFail('Nombre de valeurs Huffman invalide.');
  If Header.Version = 3 Then Compress := ReadBits(B, 4) Else Compress := ReadBits(B, 9);
  LongBands := 22; Bands := LongWidths[Header.BandIndex];
  If ReadBits(B, 1) <> 0 Then Begin
   BlockType := ReadBits(B, 2); Mixed := ReadBits(B, 1);
   If BlockType = 0 Then DecFail('Type de bloc MP3 invalide.');
   Region0 := 7; Region1 := 255;
   For I := 0 To 1 Do Tables[I] := ReadBits(B, 5);
   For I := 0 To 2 Do SubGain[I] := ReadBits(B, 3);
   If BlockType = 2 Then Begin
    If Mixed = 0 Then Begin
     Region0 := 8; LongBands := 0; ShortBands := 39;
     Bands := ShortWidths[Header.BandIndex];
    End Else
    Begin
     LongBands := 6; If Header.Version = 3 Then LongBands := 8;
     ShortBands := 30; Bands := MixedWidths[Header.BandIndex];
     If Header.Rate = 8000 Then DecFail('Blocs mixtes MPEG-2.5 a 8 kHz non pris en charge.');
    End;
   End;
  End Else
  Begin
   For I := 0 To 2 Do Tables[I] := ReadBits(B, 5);
   Region0 := ReadBits(B, 4); Region1 := ReadBits(B, 3);
   If Region0 + Region1 > 20 Then DecFail('Regions Huffman invalides.');
  End;
  If Header.Version = 3 Then PreFlag := ReadBits(B, 1) Else
  If Compress >= 500 Then PreFlag := 1;
  Scale := ReadBits(B, 1); CountTable := ReadBits(B, 1);
  For I := 0 To 2 Do If (Tables[I] = 4) Or (Tables[I] = 14) Then DecFail(
  'Table Huffman reservee.');
 End;
 If B.Failed Then DecFail('Informations laterales tronquees.');
End;

Procedure ReadFactors(Var B: TBits; G, C: Integer);
Const
 Decode: Array[0..15] Of Byte = (0,1,2,3,12,5,6,7,9,10,11,13,14,15,18,19);
 Mods: Array[0..23] Of Byte = (5,5,4,4,5,5,4,1,4,3,1,1,5,6,6,1,4,4,4,1,4,3,1,1);
Var
 Widths: Array[0..3] Of Integer;
 I, J, K, Kind, Product, Value, Index, Partition, N, IntensityChannel: Integer;
Begin
 With D^.G[G,C] Do Begin
  Kind := 0; If ShortBands > 0 Then Begin
   Kind := 1; If LongBands = 0 Then Kind := 2;
  End;
  Partition := 0;
  If Header.Version = 3 Then Begin
   Value := Decode[Compress]; Widths[0] := Value Shr 2; Widths[1] := Widths[0];
   Widths[2] := Value And 3; Widths[3] := Widths[2];
  End Else
  Begin
   IntensityChannel := 0;
   If (Header.Mode = 1) And Odd(Header.Extension) And (C = 1) Then IntensityChannel := 1;
   Value := Compress Shr IntensityChannel; K := IntensityChannel * 12;
   Repeat
   If K > 20 Then DecFail('Facteurs MPEG-2 invalides.');
   Product := 1;
   For I := 3 Downto 0 Do Begin
    Widths[I] := (Value Div Product) Mod Mods[K + I]; Product := Product * Mods[K + I];
   End;
   Dec(Value, Product); Inc(K, 4);
   Until Value < 0;
   Partition := K;
  End;
  Index := 0;
  For I := 0 To 3 Do Begin
   N := FactorPartitions[Kind, Partition + I];
   For J := 1 To N Do Begin
    If (Header.Version = 3) And (G = 1) And (ShortBands = 0) And (D^.SCFSI[C,I] <> 0)
    Then     Value := D^.G[0,C].Factors[Index]
    Else Value := ReadBits(B, Widths[I]);
    Factors[Index] := Value; Intensity[Index] := Value;
    If (Header.Version <> 3) And (Widths[I] > 0) And (Value = (1 Shl Widths[I]) - 1)
    Then Intensity[Index] := 255;
    Inc(Index);
   End;
  End;
 End;
 If B.Failed Then DecFail('Facteurs d''echelle tronques.');
End;

Function HuffLeaf(Var B: TBits; Table: Integer): Integer;
Var
 Point, Offset, Direction, Steps: Integer;
 Value: Word;
Begin
 HuffLeaf := 0; If Table = 0 Then Exit;
 Point := 0; Steps := 0;
 While Not B.Failed Do Begin
  If (Point < 0) Or (Point >= HuffLength[Table]) Or (Steps > 32) Then Begin
   B.Failed := True; Exit;
  End;
  Value := HuffTree[HuffOffset[Table] + Point];
  If Value < 256 Then Begin
   HuffLeaf := Value; Exit;
  End;
  Direction := ReadBits(B, 1);
  Repeat
  Value := HuffTree[HuffOffset[Table] + Point];
  If Direction = 0 Then Offset := Value Shr 8 Else Offset := Value And 255;
  Inc(Point, Offset);
  If Point >= HuffLength[Table] Then Begin
   B.Failed := True; Exit;
  End;
  Until Offset < 250;
  Inc(Steps);
 End;
End;

Function SignedValue(Var B: TBits; Value, Extra: Integer): Integer;Begin
 If (Value = 15) And (Extra > 0) Then Inc(Value, ReadBits(B, Extra));
 If Value <> 0 Then If ReadBits(B, 1) <> 0 Then Value := -Value;
 SignedValue := Value;
End;

Procedure ReadHuffman(Var B: TBits; G, C: Integer);
Var
 I, J, P, R1, R2, Table, Leaf, X, Y, Start: Integer;
 Quad: Array[0..3] Of Integer;
Begin
 With D^.G[G,C] Do Begin
  R1 := 0; R2 := 0;
  For I := 0 To LongBands + ShortBands - 1 Do Begin
   If I <= Region0 Then Inc(R1, Bands[I]);
   If I <= Region0 + Region1 + 1 Then Inc(R2, Bands[I]);
  End;
  P := 0;
  For I := 1 To BigValues Do Begin
   If P < R1 Then Table := Tables[0] Else If P < R2 Then Table := Tables[1] Else Table :=
   Tables[2];
   Leaf := HuffLeaf(B, Table);
   X := SignedValue(B, Leaf Shr 4, HuffLinBits[Table]);
   Y := SignedValue(B, Leaf And 15, HuffLinBits[Table]);
   If B.Failed Then DecFail('Donnees Huffman tronquees ou invalides.');
   D^.X[C,P] := X; D^.X[C,P + 1] := Y; Inc(P, 2);
  End;
  While (P <= 572) And (B.Position < B.Limit) Do Begin
   Start := B.Position; Leaf := HuffLeaf(B, 32 + CountTable);
   For J := 0 To 3 Do Quad[J] := SignedValue(B, (Leaf Shr (3 - J)) And 1, 0);
   If B.Failed Then Begin
    B.Failed := False; B.Position := B.Limit;
   End
    Else
   Begin
    For J := 0 To 3 Do D^.X[C,P + J] := Quad[J]; Inc(P, 4);
    If B.Position <= Start Then DecFail('Huffman sans progression.');
   End;
  End;
  For I := P To 575 Do D^.X[C,I] := 0;
 End;
 B.Position := B.Limit;
End;

Procedure Requantize(G, C: Integer);
Const
 Pre: Array[0..21] Of Byte = (0,0,0,0,0,0,0,0,0,0,0,1,1,1,1,2,2,3,3,3,2,0);
Var
 I, J, P, Factor, Exponent: Integer;
 V, GainValue: Double;
Begin
 P := 0;
 With D^.G[G,C] Do
 For I := 0 To LongBands + ShortBands - 1 Do Begin
  Factor := Factors[I];
  If ShortBands = 0 Then Inc(Factor, PreFlag * Pre[I]);
  Exponent := Gain - 210 - (Factor Shl (Scale + 1));
  If I >= LongBands Then Dec(Exponent, 8 * SubGain[(I - LongBands) Mod 3]);
  GainValue := Exp(Exponent * (Ln(2) / 4));
  For J := 1 To Bands[I] Do Begin
   V := D^.X[C,P];
   If V <> 0 Then Begin
    { |x|^(4/3) : table pour les valeurs de Huffman (0..8206) }
    If V > 0 Then Begin
     If V < 8207 Then V := Pow43^[Round(V)] * GainValue
                 Else V := Exp(Ln(V) * (4 / 3)) * GainValue;
    End Else Begin
     If -V < 8207 Then V := -Pow43^[Round(-V)] * GainValue
                  Else V := -Exp(Ln(-V) * (4 / 3)) * GainValue;
    End;
    D^.X[C,P] := V;
   End;
   Inc(P);
  End;
 End;
 If P <> 576 Then DecFail('Bandes frequentielles incoherentes.');
End;

Procedure Stereo(G: Integer);
Const
 Pan: Array[0..6] Of Double = (0,0.211324865405187,0.366025403784439,0.5,
 0.633974596215561,0.788675134594813,1);
Var
 Top: Array[0..2] Of Integer;
 I, J, P, N, Blocks, Position, Previous, Maximum: Integer;
 IStereo, MStereo, UseIntensity: Boolean;
 Left, Right, KL, KR: Double;
Begin
 If (Header.Channels <> 2) Or (Header.Mode <> 1) Then Exit;
 IStereo := Odd(Header.Extension); MStereo := (Header.Extension And 2) <> 0;
 If Not IStereo And Not MStereo Then Exit;
 If IStereo Then Begin
  If (D^.G[G,0].LongBands <> D^.G[G,1].LongBands) Or
  (D^.G[G,0].ShortBands <> D^.G[G,1].ShortBands) Then DecFail(
  'Blocs stereo intensite incompatibles.');
  With D^.G[G,1] Do Begin
   For I := 0 To 2 Do Top[I] := -1;
   P := 0; N := LongBands + ShortBands;
   For I := 0 To N - 1 Do Begin
    For J := 0 To Bands[I] - 1 Do If D^.X[1,P + J] <> 0 Then Top[I Mod 3] := I;
    Inc(P, Bands[I]);
   End;
   If LongBands <> 0 Then Begin
    Maximum := Top[0];
    For I := 1 To 2 Do If Top[I] > Maximum Then Maximum := Top[I];
    For I := 0 To 2 Do Top[I] := Maximum;
   End;
   Blocks := 1; If ShortBands <> 0 Then Blocks := 3;
   For I := 0 To Blocks - 1 Do Begin
    Position := N - Blocks + I; Previous := Position - Blocks;
    If Top[I] >= Previous Then Begin
     Intensity[Position] := 0; If Header.Version = 3 Then Intensity[Position] := 3;
    End Else Intensity[Position] := Intensity[Previous];
   End;
  End;
 End;
 P := 0;
 With D^.G[G,1] Do
 For I := 0 To LongBands + ShortBands - 1 Do Begin
  Position := Intensity[I]; UseIntensity := False;
  If IStereo Then Begin
   UseIntensity := (I > Top[I Mod 3]);
   If Header.Version = 3 Then UseIntensity := UseIntensity And (Position < 7)
                         Else UseIntensity := UseIntensity And (Position < 64);
  End;
  If UseIntensity Then Begin
   If Header.Version = 3 Then Begin
    KL := Pan[Position]; KR := 1 - KL;
   End
    Else
   Begin
    KL := 1; KR := Exp(-Ln(2) * (((Position + 1) Div 2) Shl (Compress And 1)) / 4);
    If Odd(Position) Then Begin
     KL := KR; KR := 1;
    End;
   End;
   For J := 0 To Bands[I] - 1 Do Begin
    Left := D^.X[0,P + J]; D^.X[0,P + J] := Left * KL; D^.X[1,P + J] := Left * KR;
   End;
  End Else If MStereo Then
  For J := 0 To Bands[I] - 1 Do Begin
   Left := D^.X[0,P + J]; Right := D^.X[1,P + J];
   D^.X[0,P + J] := (Left + Right) / Sqrt(2); D^.X[1,P + J] := (Left - Right) / Sqrt(2);
  End;
  Inc(P, Bands[I]);
 End;
End;

Procedure Reorder(G, C: Integer);
Var
 I, J, W, P, Width: Integer;
Begin
 With D^.G[G,C] Do Begin
  If ShortBands = 0 Then Exit;
  P := 0;
  For I := 0 To LongBands - 1 Do Inc(P, Bands[I]);
  Move(D^.X[C], D^.Scratch, SizeOf(D^.Scratch));
  I := LongBands;
  While I < LongBands + ShortBands Do Begin
   Width := Bands[I];
   For W := 0 To 2 Do
   For J := 0 To Width - 1 Do D^.X[C,P + 3 * J + W] := D^.Scratch[P + W * Width + J];
   Inc(P, 3 * Width); Inc(I, 3);
  End;
 End;
End;

Procedure Hybrid(G, C: Integer);
Var
 SB, I, J, W, Block, Boundaries: Integer;
 A, B, Sum: Double;
 OutSamples: Array[0..35] Of Double;
 Zero: Boolean;
Begin
 Boundaries := 31;
 With D^.G[G,C] Do If BlockType = 2 Then Begin
  Boundaries := 0; If Mixed <> 0 Then Boundaries := 1;
 End;
 For SB := 1 To Boundaries Do
 For I := 0 To 7 Do Begin
  A := D^.X[C,SB * 18 - 1 - I]; B := D^.X[C,SB * 18 + I];
  D^.X[C,SB * 18 - 1 - I] := A * Transform^.CS[I] - B * Transform^.CA[I];
  D^.X[C,SB * 18 + I] := B * Transform^.CS[I] + A * Transform^.CA[I];
 End;
 For SB := 0 To 31 Do Begin
  Zero := True;
  For I := 0 To 17 Do If (D^.X[C,SB * 18 + I] <> 0) Or (D^.Overlap[C,SB,I] <> 0) Then Zero := False;
  If Zero Then Continue;
  Block := D^.G[G,C].BlockType;
  If (D^.G[G,C].Mixed <> 0) And (SB < 2) Then Block := 0;
  FillChar(OutSamples, SizeOf(OutSamples), 0);
  If Block = 2 Then Begin
   For W := 0 To 2 Do
   For I := 0 To 11 Do Begin
    Sum := 0;
    For J := 0 To 5 Do Sum := Sum + D^.X[C,SB * 18 + W + 3 * J] * Transform^.ShortCos[I,
    J];
    OutSamples[6 * W + I + 6] := OutSamples[6 * W + I + 6] + Sum * Transform^.Window[2,I];
   End;
  End Else
  { 18 sommes distinctes : y[17-i] = -y[i] (i 0..8), y[53-i] = y[i] (i 18..26) }
  For I := 0 To 8 Do Begin
   Sum := 0;
   For J := 0 To 17 Do Sum := Sum + D^.X[C,SB * 18 + J] * Transform^.LongCos[I,J];
   OutSamples[I] := Sum * Transform^.Window[Block,I];
   OutSamples[17 - I] := -Sum * Transform^.Window[Block,17 - I];
   Sum := 0;
   For J := 0 To 17 Do Sum := Sum + D^.X[C,SB * 18 + J] * Transform^.LongCos[I + 18,J];
   OutSamples[I + 18] := Sum * Transform^.Window[Block,I + 18];
   OutSamples[35 - I] := Sum * Transform^.Window[Block,35 - I];
  End;
  For I := 0 To 17 Do Begin
   Sum := OutSamples[I] + D^.Overlap[C,SB,I];
   If Odd(SB) And Odd(I) Then Sum := -Sum;
   D^.X[C,SB * 18 + I] := Sum; D^.Overlap[C,SB,I] := OutSamples[I + 18];
  End;
 End;
End;

{ Synthese polyphase : V (anneau de 1024 valeurs, bloc le plus recent a
  VOff) recoit pour chaque instant T les 64 valeurs
  V[i] = somme(j) X[j] cos((16+i)(2j+1)pi/64), calculees par symetrie a
  partir de 33 sommes de 16 termes c(m) (m pair : X[j] + X[31-j], impair :
  X[j] - X[31-j]) ; puis la fenetre de 512 coefficients. }
Procedure Synthesize(G, C: Integer);
Var
 T, I, J, M, P, Offset, VO: Integer;
 Sum: Double;
 SS, DD: Array[0..15] Of Double;
 CC: Array[0..32] Of Double;
Begin
 For T := 0 To 17 Do Begin
  VO := (D^.VOff[C] - 64) And 1023; D^.VOff[C] := VO;
  For J := 0 To 15 Do Begin
   SS[J] := D^.X[C,J * 18 + T] + D^.X[C,(31 - J) * 18 + T];
   DD[J] := D^.X[C,J * 18 + T] - D^.X[C,(31 - J) * 18 + T];
  End;
  For M := 0 To 32 Do Begin
   Sum := 0;
   If Odd(M) Then For J := 0 To 15 Do Sum := Sum + DD[J] * Transform^.Cos32[M,J]
             Else For J := 0 To 15 Do Sum := Sum + SS[J] * Transform^.Cos32[M,J];
   CC[M] := Sum;
  End;
  For I := 0 To 16 Do D^.V[C,(VO + I) And 1023] := CC[16 + I];
  For I := 17 To 47 Do D^.V[C,(VO + I) And 1023] := -CC[48 - I];
  For I := 48 To 63 Do D^.V[C,(VO + I) And 1023] := -CC[I - 48];
  For I := 0 To 31 Do Begin
   Sum := 0;
   For J := 0 To 15 Do Begin
    Offset := (J Div 2) * 128 + I; If Odd(J) Then Inc(Offset, 96);
    Sum := Sum + D^.V[C,(VO + Offset) And 1023] * SynthWindow[J * 32 + I];
   End;
   P := (G * 576 + T * 32 + I) * Header.Channels + C;
   D^.PCMf[P] := Sum;
  End;
 End;
End;

Procedure InitializeTransforms;
Const
 CI: Array[0..7] Of Double = (-0.6,-0.535,-0.33,-0.185,-0.095,-0.041,-0.0142,-0.0037);
Var
 I, J: Integer;
Begin
 FillChar(Transform^, SizeOf(Transform^), 0);
 For I := 0 To 7 Do Begin
  Transform^.CS[I] := 1 / Sqrt(1 + Sqr(CI[I]));
  Transform^.CA[I] := CI[I] * Transform^.CS[I];
 End;
 For I := 0 To 63 Do
 For J := 0 To 31 Do Transform^.Synthesis[I,J] := Cos((16 + I) * (2 * J + 1) * (MP3Pi /
 64));
 For I := 0 To 32 Do
 For J := 0 To 15 Do Transform^.Cos32[I,J] := Cos(I * (2 * J + 1) * (MP3Pi / 64));
 For I := 0 To 35 Do
 For J := 0 To 17 Do Transform^.LongCos[I,J] := Cos((2 * I + 19) * (2 * J + 1) * (MP3Pi /
 72));
 For I := 0 To 11 Do
 For J := 0 To 5 Do Transform^.ShortCos[I,J] := Cos((2 * I + 7) * (2 * J + 1) * (MP3Pi /
 24));
 For I := 0 To 35 Do Transform^.Window[0,I] := Sin(MP3Pi / 36 * (I + 0.5));
 For I := 0 To 17 Do Transform^.Window[1,I] := Transform^.Window[0,I];
 For I := 18 To 23 Do Transform^.Window[1,I] := 1;
 For I := 24 To 29 Do Transform^.Window[1,I] := Sin(MP3Pi / 12 * (I - 17.5));
 For I := 0 To 11 Do Transform^.Window[2,I] := Sin(MP3Pi / 12 * (I + 0.5));
 For I := 6 To 11 Do Transform^.Window[3,I] := Sin(MP3Pi / 12 * (I - 5.5));
 For I := 12 To 17 Do Transform^.Window[3,I] := 1;
 For I := 18 To 35 Do Transform^.Window[3,I] := Transform^.Window[0,I];
End;

Procedure DecodeFrame;
Var
 Back, Offset, Count, Keep, OldSize, G, C, Limit, WholeLimit: Integer;
 B: TBits;
Begin
 CheckCRC; ReadSideInfo(Back);
 Offset := Header.SideOffset + Header.SideSize; Count := Header.FrameSize - Offset;
 OldSize := D^.ReservoirSize;
 If OldSize > 0 Then Move(D^.Reservoir[0], D^.Main[0], OldSize);
 Move(Frame[Offset], D^.Main[OldSize], Count);
 Keep := OldSize + Count; If Keep > 511 Then Keep := 511;
 Move(D^.Main[OldSize + Count - Keep], D^.Reservoir[0], Keep); D^.ReservoirSize := Keep;
 { reservoir incomplet (debut du flux, apres un saut) : trame non decodee }
 If Back > OldSize Then Exit;
 WholeLimit := (OldSize + Count) * 8;
 StartBits(B, @D^.Main, (OldSize - Back) * 8, WholeLimit);
 For G := 0 To Header.Granules - 1 Do Begin
  For C := 0 To Header.Channels - 1 Do Begin
   Limit := B.Position + D^.G[G,C].PartLength;
   If Limit > WholeLimit Then DecFail('Donnees principales MP3 tronquees.');
   B.Limit := Limit; ReadFactors(B, G, C); ReadHuffman(B, G, C); Requantize(G, C);
  End;
  Stereo(G);
  For C := 0 To Header.Channels - 1 Do Begin
   Reorder(G, C); Hybrid(G, C); Synthesize(G, C);
  End;
 End;
 Count := Header.Granules * 576;
 DecEmit(Count);
End;

Procedure SkipTags;
Var
 I: Integer;
 TagSize: LongInt;
Begin
 InputPosition := 0; InputEnd := InputSize;
 While InputEnd - InputPosition >= 10 Do Begin
  ReadAt(InputPosition, Frame, 10);
  If (Frame[0] <> Ord('I')) Or (Frame[1] <> Ord('D')) Or (Frame[2] <> Ord('3')) Then Exit;
  If (Frame[3] < 2) Or (Frame[3] > 4) Or (Frame[4] = 255) Then DecFail(
  'Version ID3v2 invalide.');
  TagSize := 0;
  For I := 6 To 9 Do Begin
   If Frame[I] > 127 Then DecFail('Taille ID3v2 invalide.');
   TagSize := TagSize * 128 + Frame[I];
  End;
  Inc(TagSize, 10);
  If (Frame[3] = 4) And ((Frame[5] And $10) <> 0) Then Inc(TagSize, 10);
  If TagSize > InputEnd - InputPosition Then DecFail('Etiquette ID3v2 tronquee.');
  Inc(InputPosition, TagSize);
 End;
End;

Procedure RemoveTrailingTags;
Var
 Size: LongInt;
 I: Integer;
Begin
 If InputEnd >= 128 Then Begin
  ReadAt(InputEnd - 128, Frame, 3);
  If (Frame[0] = Ord('T')) And (Frame[1] = Ord('A')) And (Frame[2] = Ord('G')) Then Dec(
  InputEnd, 128);
 End;
 If InputEnd >= 32 Then Begin
  ReadAt(InputEnd - 32, Frame, 32);
  If (Frame[0] = Ord('A')) And (Frame[1] = Ord('P')) And (Frame[2] = Ord('E')) And
  (Frame[3] = Ord('T')) And (Frame[4] = Ord('A')) And (Frame[5] = Ord('G')) And (
  Frame[6] = Ord('E')) And (Frame[7] = Ord('X')) Then Begin
   If Frame[15] >= 128 Then DecFail('Taille APE invalide.');
   Size := 0;
   For I := 15 Downto 12 Do Size := Size * 256 + Frame[I];
   If (Size < 32) Or (Size > InputEnd) Then DecFail('Etiquette APE tronquee.');
   Dec(InputEnd, Size);
   If (Frame[23] And $80) <> 0 Then Begin
    If InputEnd < 32 Then DecFail('Entete APE tronquee.');
    Dec(InputEnd, 32);
   End;
  End;
 End;
 If InputPosition >= InputEnd Then DecFail('Aucune trame audio MP3.');
End;

Function ReadNextFrame: Boolean;
Var
 Remaining: LongInt;
Begin
 ReadNextFrame := False;
 Remaining := InputEnd - InputPosition;
 If Remaining < 4 Then Begin
  ReadAt(InputPosition, Frame, Remaining);
  If Frame[0] <> 255 Then DecFail('Donnees inattendues apres la derniere trame MP3.');
  If Remaining >= 2 Then   If (Frame[1] And $E0) <> $E0 Then DecFail(
  'Synchronisation MP3 incorrecte.');
 End Else
 Begin
  ReadAt(InputPosition, Frame, 4); ParseHeader;
  If Mp3Frames > 0 Then   If (Header.Rate <> FirstHeader.Rate) Or (Header.Channels <>
  FirstHeader.Channels) Or
  (Header.Version <> FirstHeader.Version) Then DecFail(
  'Changement de format au milieu du MP3.');
  If Header.FrameSize <= Remaining Then Begin
   ReadAt(InputPosition, Frame, Header.FrameSize);
   ReadNextFrame := True; Exit;
  End;
 End;
 If Mp3Frames = 0 Then DecFail('Derniere trame MP3 tronquee; aucune trame complete.');
 { derniere trame incomplete : ignoree }
End;

{ tables du decodeur (tas) }
Procedure InitDecoder;
Var I : LongInt;
Begin
 If D = Nil Then New(D);
 If Transform = Nil Then
 Begin
  New(Transform);
  InitializeTransforms;
 End;
 If Pow43 = Nil Then
 Begin
  New(Pow43);
  For I := 0 To 8206 Do
   If I = 0 Then Pow43^[I] := 0 Else Pow43^[I] := Exp(Ln(I) * (4 / 3));
 End;
 FillChar(D^, SizeOf(D^), 0);
End;

{ une trame MP3 decodee (Count trames de sortie) : au moteur }
Procedure DecEmit(Count : LongInt);
Var I, N : LongInt;
Begin
  If Header.Channels <> AnCh Then Exit;
  N := Count * Header.Channels;
  For I := 0 To N - 1 Do SBuf^[I] := D^.PCMf[I];
  Emit(Count);
End;

{ en-tete d'une trame MP3 aux octets B0..B3 : taille, frequence, echantillons
  par trame, debit, canaux (0 : pas un en-tete valide) ; de MP3PLAY.PAS }
Function HdrSize(B0, B1, B2, B3 : LongInt; Var Rate, Spf, Kbps, Ch : LongInt) : LongInt;
Const
  Rates : Array[0..2] Of LongInt = (44100, 48000, 32000);
  BR1 : Array[0..14] Of LongInt = (0, 32, 40, 48, 56, 64, 80, 96, 112, 128, 160, 192, 224, 256, 320);
  BR2 : Array[0..14] Of LongInt = (0, 8, 16, 24, 32, 40, 48, 56, 64, 80, 96, 112, 128, 144, 160);
Var Ver, Bi, Fi : LongInt;
Begin
  HdrSize := 0;
  If (B0 <> 255) Or ((B1 And $E0) <> $E0) Then Exit;
  Ver := (B1 Shr 3) And 3;
  If Ver = 1 Then Exit;
  If ((B1 Shr 1) And 3) <> 1 Then Exit;
  Bi := B2 Shr 4; Fi := (B2 Shr 2) And 3;
  If (Bi = 0) Or (Bi = 15) Or (Fi = 3) Then Exit;
  Rate := Rates[Fi];
  If Ver = 3 Then
  Begin
    Kbps := BR1[Bi]; Spf := 1152;
  End
  Else
  Begin
    Kbps := BR2[Bi]; Spf := 576;
    If Ver = 2 Then Rate := Rate Div 2 Else Rate := Rate Div 4;
  End;
  If (B3 Shr 6) = 3 Then Ch := 1 Else Ch := 2;
  HdrSize := (Spf Div 8) * Kbps * 1000 Div Rate + ((B2 Shr 1) And 1);
End;

Var
  ScanBuf : Array[0..32767] Of Byte;
  ScanBase, ScanLen : LongInt;

Function SB(I : LongInt) : LongInt;
Begin
  If (I < ScanBase) Or (I >= ScanBase + ScanLen) Then
  Begin
    ScanBase := I;
    ScanLen := WReadAt(I, LongInt(@ScanBuf), SizeOf(ScanBuf));
    If ScanLen < 0 Then ScanLen := 0;
  End;
  If (I >= ScanBase) And (I < ScanBase + ScanLen) Then SB := ScanBuf[I - ScanBase] Else SB := 0;
End;

{ --- MP3 : trames lues a la suite (resynchronisation sur les donnees
  parasites), une trame abimee est sautee --- }
Procedure AnalyzeMp3;
Var Ps, Fs, Rate, Spf, Kbps, Ch, Rate0, Ch0, Miss, K, Good, Bad, Ver : LongInt; SumK : Double; S : String;
Begin
  DecH := WFh;
  InputSize := WSize;
  SkipTags;
  RemoveTrailingTags;
  InitDecoder;
  ScanBase := 0; ScanLen := 0;
  Ps := InputPosition; Rate0 := 0; Ch0 := 0; Miss := 0; Good := 0; Bad := 0; SumK := 0;
  Mp3Frames := 0;
  While Ps + 4 <= InputEnd Do
  Begin
    If WStop <> 0 Then WAbort('Analyse annul'#130'e.');
    Fs := HdrSize(SB(Ps), SB(Ps + 1), SB(Ps + 2), SB(Ps + 3), Rate, Spf, Kbps, Ch);
    If (Fs > 4) And (Fs <= MaxFrame) And (Ps + Fs <= InputEnd) And ((Rate0 = 0) Or ((Rate = Rate0) And (Ch = Ch0))) Then
    Begin
      If Rate0 = 0 Then
      Begin
        { premiere trame : la suivante doit aussi en etre une }
        If Ps + Fs + 4 <= InputEnd Then
          If HdrSize(SB(Ps + Fs), SB(Ps + Fs + 1), SB(Ps + Fs + 2), SB(Ps + Fs + 3), Rate, Spf, Kbps, Ch) = 0 Then
          Begin
            Inc(Ps);
            Continue;
          End;
        Fs := HdrSize(SB(Ps), SB(Ps + 1), SB(Ps + 2), SB(Ps + 3), Rate, Spf, Kbps, Ch);
        Rate0 := Rate; Ch0 := Ch;
        Ver := (SB(Ps + 1) Shr 3) And 3;
        If Ver = 3 Then S := 'MP3 (MPEG-1 Layer III)' Else If Ver = 2 Then S := 'MP3 (MPEG-2 Layer III)'
        Else S := 'MP3 (MPEG-2.5 Layer III)';
        WStart(Rate, Ch, 0, S);
        WTotal := (InputEnd - Ps) / Fs * Spf;
      End;
      For K := 0 To Fs - 1 Do Frame[K] := SB(Ps + K);
      InputPosition := Ps;
      If SetJmp(FrJmp) = 0 Then
      Begin
        InFrame := 1;
        ParseHeader;
        If Mp3Frames = 0 Then FirstHeader := Header;
        DecodeFrame;
        InFrame := 0;
        Inc(Good);
        Inc(Mp3Frames);
        SumK := SumK + Kbps;
      End
      Else
      Begin
        { trame abimee : sautee, le reservoir de bits repart a zero }
        InFrame := 0;
        Inc(Bad);
        D^.ReservoirSize := 0;
      End;
      Ps := Ps + Fs;
      WPos := Ps;
    End
    Else
    Begin
      Inc(Ps); Inc(Miss);
      If Miss > 4194304 Then Break;
    End;
  End;
  If Good = 0 Then WAbort('Aucune trame MP3 (Layer III) d'#130'codable dans ce fichier.');
  WFmt := WFmt + ', ' + IStr(RoundS(SumK / Good)) + ' kbit/s';
  If Bad > 0 Then
  Begin
    WBadFrames := Bad;
    WNote := IStr(Bad) + ' trame(s) MP3 abim'#130'e(s) saut'#130'e(s).';
  End;
End;

{ --- RAW : 16 bits signe, 44 100 Hz, stereo --- }
Procedure AnalyzeRaw;
Begin
  WStart(44100, 2, 16, 'RAW (PCM 16 bits sign'#130', 44 100 Hz, st'#130'r'#130'o suppos'#130's)');
  ReadPcm(0, WSize, SF_S16, False);
End;

{ reconnaissance du format (contenu, puis extension) et analyse }
Procedure DoAnalyze;
Var N : LongInt; E, T : String;
Begin
  WFh := WOpen(WPath);
  If WFh = 0 Then WAbort('Fichier introuvable : ' + WPath);
  WSize := 0;
  If DosSetFilePtr(WFh, 0, 2, LongInt(@WSize)) <> 0 Then WSize := 0;
  If WSize <= 0 Then WAbort('Le fichier est vide.');
  FillChar(WHdr, SizeOf(WHdr), 0);
  N := WReadAt(0, LongInt(@WHdr), 64);
  E := ExtOf(WPath);
  T := Tag4(LongInt(@WHdr));
  If (T = 'RIFF') And (Tag4(LongInt(@WHdr) + 8) = 'WAVE') Then AnalyzeWav
  Else If T = 'RF64' Then WAbort('Fichier RF64 (WAV de plus de 4 Go) non pris en charge.')
  Else If T = 'RIFF' Then WAbort('Fichier RIFF qui n''est pas un son WAV (' + Tag4(LongInt(@WHdr) + 8) + ').')
  Else If (T = 'FORM') And (Tag4(LongInt(@WHdr) + 8) = 'AIFF') Then AnalyzeAiff(False)
  Else If (T = 'FORM') And (Tag4(LongInt(@WHdr) + 8) = 'AIFC') Then AnalyzeAiff(True)
  Else If T = '.snd' Then AnalyzeAu
  Else If (T = 'Crea') And (Tag4(LongInt(@WHdr) + 4) = 'tive') Then AnalyzeVoc
  Else If T = 'fLaC' Then AnalyzeFlac
  Else If T = 'OggS' Then
    WAbort('Fichier Ogg (Vorbis, Opus, FLAC dans Ogg) non pris en charge : convertissez-le en WAV ou en FLAC.')
  Else If Tag4(LongInt(@WHdr) + 4) = 'ftyp' Then
    WAbort('Fichier MP4/M4A (AAC, ALAC) non pris en charge : convertissez-le en WAV ou en FLAC.')
  Else If T = 'MThd' Then
    WAbort('Fichier MIDI : ce sont des notes, pas un son enregistr'#130' ; il n''a pas de niveau sonore propre.')
  Else If (WHdr[0] = $30) And (WHdr[1] = $26) And (WHdr[2] = $B2) And (WHdr[3] = $75) Then
    WAbort('Fichier WMA/ASF non pris en charge : convertissez-le en WAV ou en FLAC.')
  Else If (WHdr[0] = $FF) And ((WHdr[1] And $F6) = $F0) Then
    WAbort('Fichier AAC (ADTS) non pris en charge : convertissez-le en WAV ou en FLAC.')
  Else If ((WHdr[0] = Ord('I')) And (WHdr[1] = Ord('D')) And (WHdr[2] = Ord('3'))) Or
          ((WHdr[0] = $FF) And ((WHdr[1] And $E0) = $E0)) Or (E = 'MP3') Or (E = 'MP2') Or (E = 'MPA') Then AnalyzeMp3
  Else If (E = 'RAW') Or (E = 'PCM') Then AnalyzeRaw
  Else If (E = 'OGG') Or (E = 'OGA') Or (E = 'OPUS') Or (E = 'M4A') Or (E = 'AAC') Or (E = 'WMA') Then
    WAbort('Format ' + E + ' non pris en charge : convertissez le fichier en WAV ou en FLAC.')
  Else
    WAbort('Format de fichier son inconnu (formats reconnus : WAV, AIFF, AU, VOC, FLAC, MP3, RAW).');
  If WFrames < 1 Then WAbort('Le fichier ne contient aucun '#130'chantillon.');
End;

{ analyse complete du fichier WPath (fil d'analyse, ou mode /TEST) }
Procedure AnalyzeFile;
Begin
  WErr := ''; WFmt := ''; WNote := ''; WFh := 0; WFrames := 0; WTotal := 0; WPos := 0; WSize := 0;
  WRate := 0; WCh := 0; WBits := 0; WYield := GetTickCount; WBadFrames := 0; InFrame := 0;
  If SetJmp(WJmp) = 0 Then DoAnalyze;
  InFrame := 0;
  If WFh <> 0 Then Dummy := DosClose(WFh);
  WFh := 0;
End;

Function Worker(Arg : LongInt) : LongInt;
Begin
  Worker := 0;
  FpuQuiet;
  AnalyzeFile;
  WDone := 1;
  WRun := 0;
End;

{ ==================================================================== }
{ Signaux d'essai                                                       }
{ ==================================================================== }

Const
  NGEN = 7;
  GenName : Array[0..NGEN - 1] Of String[44] = (
    'Sinus 1 kHz '#133' -20 dBFS (st'#130'r'#130'o)',
    'Sinus 1 kHz '#133' 0 dBFS (pleine '#130'chelle)',
    'Sinus 100 Hz '#133' -20 dBFS',
    'Bruit rose '#133' -20 dBFS RMS',
    'Bruit blanc '#133' -20 dBFS RMS',
    'Carr'#130' 1 kHz '#133' -20 dBFS',
    'Silence num'#130'rique');
  GENRATE = 48000;

Var
  GenKind : LongInt;
  GenPh, GenPinkK : Double;
  GenB : Array[0..6] Of Double;
  GenSeed : LongInt;

Function Rand01 : Double;
Begin
  GenSeed := GenSeed * 1103515245 + 12345;
  Rand01 := ((GenSeed Shr 8) And $FFFFFF) / 16777216.0;
End;

{ bruit rose (filtre de Paul Kellet) }
Function PinkRaw : Double;
Var W : Double;
Begin
  W := Rand01 * 2.0 - 1.0;
  GenB[0] := 0.99886 * GenB[0] + W * 0.0555179;
  GenB[1] := 0.99332 * GenB[1] + W * 0.0750759;
  GenB[2] := 0.96900 * GenB[2] + W * 0.1538520;
  GenB[3] := 0.86650 * GenB[3] + W * 0.3104856;
  GenB[4] := 0.55000 * GenB[4] + W * 0.5329522;
  GenB[5] := -0.7616 * GenB[5] - W * 0.0168980;
  PinkRaw := GenB[0] + GenB[1] + GenB[2] + GenB[3] + GenB[4] + GenB[5] + GenB[6] + W * 0.5362;
  GenB[6] := W * 0.115926;
End;

Procedure GenInit(Kind : LongInt);
Var I : LongInt; S, V : Double;
Begin
  GenKind := Kind; GenPh := 0; GenSeed := 12345;
  For I := 0 To 6 Do GenB[I] := 0;
  { niveau RMS du bruit rose mesure une fois : gain pour -20 dBFS }
  S := 0;
  For I := 1 To 48000 Do
  Begin
    V := PinkRaw;
    S := S + V * V;
  End;
  S := Sqrt(S / 48000.0);
  If S > 1.0E-6 Then GenPinkK := 0.1 / S Else GenPinkK := 0;
End;

{ N trames stereo du signal d'essai dans SBuf }
Procedure GenFill(N : LongInt);
Var I : LongInt; V, Inc1, A : Double;
Begin
  A := 0.1;
  Inc1 := 2.0 * PiR * 1000.0 / GENRATE;
  If GenKind = 1 Then A := 1.0;
  If GenKind = 2 Then Inc1 := 2.0 * PiR * 100.0 / GENRATE;
  For I := 0 To N - 1 Do
  Begin
    Case GenKind Of
      0, 1, 2 :
        Begin
          V := A * Sin(GenPh);
          GenPh := GenPh + Inc1;
          If GenPh > 2.0 * PiR Then GenPh := GenPh - 2.0 * PiR;
        End;
      3 : V := PinkRaw * GenPinkK;
      { bruit blanc uniforme : RMS = amplitude / racine(3) }
      4 : V := (Rand01 * 2.0 - 1.0) * 0.1 * 1.7320508075688772;
      5 :
        Begin
          If GenPh < PiR Then V := 0.1 Else V := -0.1;
          GenPh := GenPh + Inc1;
          If GenPh > 2.0 * PiR Then GenPh := GenPh - 2.0 * PiR;
        End;
    Else
      V := 0;
    End;
    If V > 1.0 Then V := 1.0;
    If V < -1.0 Then V := -1.0;
    SBuf^[I * 2] := V; SBuf^[I * 2 + 1] := V;
  End;
End;

Const
  { petits dessins du tableau (22 x 18 points, une chaine par ligne) :
    . transparent, k noir, w blanc, g gris clair, d gris fonce, r rouge,
    R rouge fonce, y jaune, o orange, n brun, G vert, v vert fonce, b bleu,
    B bleu marine, c cyan, s peau, p rose, m bleu pale }
  Ico : Array[0..NLEV * 18 - 1] Of String[22] = (
    '......................',
    '.........kkkkkk.......',
    '.......kkssssssk......',
    '......ksssssssssk.....',
    '.....kssskkkkksssk....',
    '.....kssk.....kssk....',
    '.b...ksk..kkk..ksk....',
    'b.b...k...ksk..ksk....',
    'b.b........kk.kssk....',
    'b.b...........kssk....',
    '.b...........kssk.....',
    '............kssk......',
    '...........kssk.......',
    '..........ksssk.......',
    '..........kssk........',
    '...........kk.........',
    '......................',
    '......................',
    '......................',
    '......................',
    '......................',
    '....kkkk..............',
    '...kssssk.............',
    '..kssssssk.....cc.....',
    '..ksskssk....cc..c....',
    '..kssssssk..c.....c...',
    '..ksskkkskcc..ccc..c..',
    '..kssssssk...c...c.c..',
    '...kssssk.....ccc..c..',
    '...kssssk.........c...',
    '....kkkk....cccccc....',
    '......................',
    '......................',
    '......................',
    '......................',
    '......................',
    '......................',
    '..........GG..........',
    '.........GGGG.........',
    '........GGvGGG........',
    '.......GGGvGGGG.......',
    '.......GGvGGGGG.......',
    '......GGGvGGGGG..GG...',
    '......GGvGGGGG..GGGG..',
    '.......GvGGGGG.GGvGGG.',
    '........vGGGG..GvGGGG.',
    '........v.....GvGGGG..',
    '.......v.....GvGGGG...',
    '......v......vGGG.....',
    '.....n......v.........',
    '....n......n..........',
    '...n......n...........',
    '......................',
    '......................',
    '......................',
    '.......kkkkkk.........',
    '......kssssssk........',
    '.....kssssssssk.......',
    '.....ksksssksk........',
    '.....kssssssssk.......',
    '.....kssssksssk.......',
    '.....kssskskssk.....d.',
    '.....kssskskssk...d...',
    '.....ksssksksk..d.....',
    '......kssksksk........',
    '.......kkkskk.........',
    '.........ksk..........',
    '.......kkssskk........',
    '......kbbbbbbbk.......',
    '.....kbbbbbbbbbk......',
    '.....kbbbbbbbbbk......',
    '......................',
    '......................',
    '......................',
    '..kkk.kkk.............',
    '..krk.kbk..kkk........',
    '..krk.kbk..kGk........',
    '..kwk.kyk..kGk.kkk....',
    '..krk.kbk..kwk.kok....',
    '..krk.kbk..kGk.kok....',
    '..krk.kbk..kGk.kwk....',
    '..krk.kbk..kGk.kok....',
    '..kwk.kyk..kGk.kok....',
    '..krk.kbk..kwk.kok....',
    '..krk.kbk..kGk.kok....',
    '..kkk.kkk..kkk.kkk....',
    '.nnnnnnnnnnnnnnnnnnnn.',
    '.nnnnnnnnnnnnnnnnnnnn.',
    '......................',
    '......................',
    '......................',
    '.........dddd.........',
    '....dddddggggd........',
    '...dgggggggggdddd.....',
    '..dgggggggggggggd.....',
    '.dgggggggggggggggd....',
    '.dggggggggggggggggd...',
    '..dddddddddddddddd....',
    '......................',
    '...b....b....b....b...',
    '..b....b....b....b....',
    '......................',
    '.....b....b....b....b.',
    '....b....b....b....b..',
    '......................',
    '...b....b....b....b...',
    '..b....b....b....b....',
    '......................',
    '......................',
    '.kkkkkkkkkk...........',
    '.kwwwwwwwwk...........',
    '.kwkkwkkwwk...........',
    '.kwwwwwwwwk...........',
    '.kwkkkwkkwk...........',
    '.kwwwwwwwwk...........',
    '.kkkkwkkkkkkkkkkkkk...',
    '....kwk..kccccccccck..',
    '....kk...kcckkckkcck..',
    '.........kcccccccccck.',
    '.........kckkckkkcck..',
    '.........kcccccccccck.',
    '.........kkkkkkkckkk..',
    '...............kck....',
    '................kk....',
    '......................',
    '......................',
    '......................',
    '.............kkk......',
    '............kk.kk.....',
    '...........kk...k.....',
    '..........kk....k.....',
    '.........kk.....k.....',
    '........kk......k.....',
    '.......kk.......k.....',
    '..rrrrrr........k.....',
    '.rrrrrrrr.......k.....',
    'rrwrrrrrrr......k.....',
    'rrrrrrrrrr......k.....',
    'rrrrrrrrrr......k.....',
    '.rrrrrrrr.......k.....',
    '..k....k.....kkkkkk...',
    '.kdk..kdk...kddddddk..',
    '..k....k.....kkkkkk...',
    '......................',
    '......................',
    '......................',
    '......................',
    '......................',
    '.......bbbbbbbb.......',
    '......bccbccccbb......',
    '.....bcccbcccccbb.....',
    '....bccccbccccccbb....',
    '..bbbbbbbbbbbbbbbbbb..',
    '.bbbbbbbbbbbbbbbbbbbb.',
    '.ybbbbbbbbbbbbbbbbbbr.',
    '.bbbbbbbbbbbbbbbbbbbb.',
    '..bbkkkbbbbbbbbkkkbb..',
    '...kkgkk......kkgkk...',
    '...kgggk......kgggk...',
    '...kkgkk......kkgkk...',
    '....kkk........kkk....',
    '......................',
    '......................',
    '......................',
    'k.....................',
    '.k....................',
    '..k...................',
    '...k..................',
    '....k.................',
    '.....k................',
    '......k...............',
    '.......k..............',
    '........kGGGGGGGG.....',
    '........GGGGGGGGGGG...',
    '.......GGGGGGGGGGGGG..',
    '.......GGGGGGGGGGGGG..',
    '.......kkkkkkkkkkkkk..',
    '.......kgk.......kgk..',
    '.......kkk.......kkk..',
    '......................',
    '......................',
    '......................',
    '......................',
    '..............kk......',
    '...............k......',
    '.........rrrr..k......',
    '.......rrrrrrrkk......',
    '...kk.rrrrrrrrkd......',
    '....kkkkkkkkkkkdd.....',
    '...kkddddddddkk.dk....',
    '..kkkk.ddd..kkkk.kk...',
    '.kk..kk.....k..kk.kk..',
    '.k.gg.k....k.gg.k.....',
    '.k.gg.k....k.gg.k.....',
    '.kk..kk.....kk.kk.....',
    '..kkkk.......kkk......',
    '......................',
    '......................',
    '......................',
    '....kkkkkkkkkkkkk.....',
    '....kdddddddddddk.....',
    '....kkkkkkddkkkkk.....',
    '.........kddk.........',
    '........kyyyyk........',
    '........kyyyyk........',
    '........kyyyyk........',
    '........kyyyyk........',
    '........kyyyyk........',
    '.........kddk.........',
    '..........gg..........',
    '..........gg..........',
    '..........gg..........',
    '.......d..gg..d.......',
    '.....d...dggd...d.....',
    '...nnnnnnnnnnnnnnnn...',
    '..nnnnnnnnnnnnnnnnnn..',
    '......................',
    '..................kk..',
    '.................kgk..',
    '................kgk...',
    '...............kgk....',
    '..............kdk.....',
    '.............kdk......',
    '......rrrr..kdk.......',
    '.....rrrrrrkdk........',
    '....rrrrrrkdkr........',
    '...rrrrrrkdkrr........',
    '...rrrrrkdkrrr........',
    '..rrrrrwkwrrrr........',
    '..rrrrrrwrrrrr........',
    '..rrrrrrrrrrr.........',
    '...rrrrrrrrr..........',
    '....rrrrrr............',
    '......................',
    '......................',
    '.........yy...........',
    '..y......yy......y....',
    '...y.............y....',
    '....y...rrrr....y.....',
    '.......rrwrrr.........',
    'yy....rrwrrrrr....yy..',
    '......rrwrrrrr........',
    '......rrrrrrrr........',
    '.....kkkkkkkkkk.......',
    '.....kddddddddk.......',
    '....kkkkkkkkkkkk......',
    '....kddddddddddk......',
    '....kkkkkkkkkkkk......',
    '......................',
    '......................',
    '......................',
    '......................',
    '......................',
    '..........k...........',
    '.........kgk..........',
    '.........kgk..........',
    '.........kgk..........',
    '........kgggk.........',
    '.......kgggggk........',
    '....kkkggggggkkkk.....',
    '..kkggggggggggggggk...',
    '.kggggggggggggggggggk.',
    '..kkkkkkgggggkkkkkkk..',
    '........kgggk.........',
    '........kgggk.........',
    '.......kgggggk........',
    '......kgkkkkkgk.......',
    '......kk.....kk.......',
    '......................',
    '......................',
    '......................',
    '...........kkkkkkk....',
    '..........kyyyyyk.....',
    '.........kyyyyyk......',
    '........kyyyyyk.......',
    '.......kyyyyyk........',
    '......kyyyyykkkkk.....',
    '.....kyyyyyyyyyyk.....',
    '....kkkkkyyyyyyk......',
    '........kyyyyyk.......',
    '.......kyyyyyk........',
    '......kyyyyk..........',
    '.....kyyyyk...........',
    '....kyyyk.............',
    '...kyyk...............',
    '..kyk.................',
    '..kk..................',
    '......................',
    '......................',
    '......................',
    '.....kkkkkkkkkk.......',
    '....kggggggggggk......',
    '...kgkdkdkdkdkdgk.....',
    '..kgkdkdkdkdkdkdgk....',
    '..kgdkdkdddkdkdkgkrrr.',
    '..kgkdkdkkkdkdkdgkooy.',
    '..kgdkdkdddkdkdkgkrrr.',
    '..kgkdkdkdkdkdkdgk....',
    '...kgkdkdkdkdkdgk.....',
    '....kggggggggggk......',
    '.....kkkkkkkkkk.......',
    '......................',
    '......................',
    '......................',
    '......................',
    '......................',
    '......................',
    '.....r....y....b......',
    '......r...y...b.......',
    '...r...r..y..b...b....',
    '....r..........b......',
    '.rr...r.......b...bb..',
    '.....r..rr.......b....',
    '...r..........y.......',
    '..r...r..p..r...y.....',
    '.....r...p...r........',
    '...r.....p....r..y....',
    '.........p............',
    '.........p............',
    '.........p............',
    '........ppp...........',
    '........kkk...........',
    '........kkk...........',
    '......................',
    '.........k............',
    '........kwk...........',
    '........kwk...........',
    '.......kwwwk..........',
    '.......kwbwk..........',
    '.......kwwwk..........',
    '.......kwwwk..........',
    '.......kwbwk..........',
    '.......kwwwk..........',
    '......kkwwwkk.........',
    '.....krkwwwkrk........',
    '.....krkwwwkrk........',
    '.....kkkkkkkkk........',
    '.......yoooy..........',
    '.......yoyoy..........',
    '........ooo...........',
    '....g...yoy....g......',
    '..ggggg..y...ggggg....');
{ ==================================================================== }
{ Image de la fenetre : palette, police, primitives                      }
{ ==================================================================== }

Const
  { niveaux du tableau de comparaison (dB SPL) }
  LevDb : Array[0..NLEV - 1] Of LongInt = (0, 10, 20, 30, 40, 50, 60, 70, 80, 85, 90, 100, 110, 120, 130, 140,
    150, 160, 180);
  { textes courts (tableau, 22 caracteres au plus) }
  LevTxt : Array[0..NLEV - 1] Of String[22] = (
    'Seuil de l''audition',
    'Respiration calme',
    'Bruissement feuilles',
    'Chuchotement',
    'Biblioth'#138'que calme',
    'Pluie mod'#130'r'#130'e',
    'Conversation normale',
    'Aspirateur',
    'Circulation dense',
    'Tondeuse '#133' gazon',
    'Motocyclette',
    'Marteau-piqueur',
    'Concert rock',
    'Sir'#138'ne '#133' proximit'#130,
    'Avion '#133' r'#130'action',
    'Seuil de douleur',
    'R'#130'acteur tr'#138's proche',
    'Feu d''artifice proche',
    'Lancement de fus'#130'e');
  { textes complets (ligne d'etat, rapport, aide) }
  LevFull : Array[0..NLEV - 1] Of String[48] = (
    'Seuil de l''audition humaine',
    'Respiration calme',
    'Bruissement des feuilles',
    'Chuchotement',
    'Biblioth'#138'que calme',
    'Pluie mod'#130'r'#130'e',
    'Conversation normale',
    'Aspirateur',
    'Circulation automobile dense',
    'Tondeuse '#133' gazon',
    'Motocyclette',
    'Marteau-piqueur',
    'Concert rock',
    'Sir'#138'ne '#133' proximit'#130,
    'Avion '#133' r'#130'action '#133' proximit'#130,
    'Seuil de douleur approximatif',
    'Moteur '#133' r'#130'action tr'#138's proche',
    'Feu d''artifice tr'#138's proche',
    'Lancement d''une fus'#130'e '#133' proximit'#130);

Const
  { petite police 5 x 7 (majuscules, chiffres, signes) pour les etiquettes :
    codes 32 a 95, 7 lignes de 5 points (bit 4 a gauche) }
  Sm57 : Array[0..64 * 7 - 1] Of Byte = (
    $00,$00,$00,$00,$00,$00,$00, $00,$00,$00,$00,$00,$00,$00, $00,$00,$00,$00,$00,$00,$00, $00,$00,$00,$00,$00,$00,$00,
    $00,$00,$00,$00,$00,$00,$00, $18,$19,$02,$04,$08,$13,$03, $00,$00,$00,$00,$00,$00,$00, $04,$04,$08,$00,$00,$00,$00,
    $02,$04,$08,$08,$08,$04,$02, $08,$04,$02,$02,$02,$04,$08, $00,$00,$00,$00,$00,$00,$00, $00,$04,$04,$1F,$04,$04,$00,
    $00,$00,$00,$00,$0C,$04,$08, $00,$00,$00,$1F,$00,$00,$00, $00,$00,$00,$00,$00,$0C,$0C, $00,$01,$02,$04,$08,$10,$00,
    $0E,$11,$13,$15,$19,$11,$0E, $04,$0C,$04,$04,$04,$04,$0E, $0E,$11,$01,$02,$04,$08,$1F, $1F,$02,$04,$02,$01,$11,$0E,
    $02,$06,$0A,$12,$1F,$02,$02, $1F,$10,$1E,$01,$01,$11,$0E, $06,$08,$10,$1E,$11,$11,$0E, $1F,$01,$02,$04,$08,$08,$08,
    $0E,$11,$11,$0E,$11,$11,$0E, $0E,$11,$11,$0F,$01,$02,$0C, $00,$0C,$0C,$00,$0C,$0C,$00, $00,$00,$00,$00,$00,$00,$00,
    $00,$00,$00,$00,$00,$00,$00, $00,$00,$00,$00,$00,$00,$00, $00,$00,$00,$00,$00,$00,$00, $00,$00,$00,$00,$00,$00,$00,
    $00,$00,$00,$00,$00,$00,$00, $0E,$11,$11,$11,$1F,$11,$11, $1E,$11,$11,$1E,$11,$11,$1E, $0E,$11,$10,$10,$10,$11,$0E,
    $1C,$12,$11,$11,$11,$12,$1C, $1F,$10,$10,$1E,$10,$10,$1F, $1F,$10,$10,$1E,$10,$10,$10, $0E,$11,$10,$17,$11,$11,$0F,
    $11,$11,$11,$1F,$11,$11,$11, $0E,$04,$04,$04,$04,$04,$0E, $07,$02,$02,$02,$02,$12,$0C, $11,$12,$14,$18,$14,$12,$11,
    $10,$10,$10,$10,$10,$10,$1F, $11,$1B,$15,$15,$11,$11,$11, $11,$11,$19,$15,$13,$11,$11, $0E,$11,$11,$11,$11,$11,$0E,
    $1E,$11,$11,$1E,$10,$10,$10, $0E,$11,$11,$11,$15,$12,$0D, $1E,$11,$11,$1E,$14,$12,$11, $0F,$10,$10,$0E,$01,$01,$1E,
    $1F,$04,$04,$04,$04,$04,$04, $11,$11,$11,$11,$11,$11,$0E, $11,$11,$11,$11,$11,$0A,$04, $11,$11,$11,$15,$15,$15,$0A,
    $11,$11,$0A,$04,$0A,$11,$11, $11,$11,$11,$0A,$04,$04,$04, $1F,$01,$02,$04,$08,$10,$1F, $00,$00,$00,$00,$00,$00,$00,
    $00,$00,$00,$00,$00,$00,$00, $00,$00,$00,$00,$00,$00,$00, $00,$00,$00,$00,$00,$00,$00, $00,$00,$00,$00,$00,$00,$00);

Var
  Fb : Array[0..IW * IH - 1] Of Byte;
  Bmi : Array[0..16 + 256 * 4 - 1] Of Byte;
  Font : Array[0..4095] Of Byte;
  FontH : LongInt;
  CliH : LongInt;                  { hauteur de la zone cliente }

Procedure SetPal(I, Rgb : LongInt);
Begin
  Bmi[16 + I * 4] := Rgb And 255;
  Bmi[17 + I * 4] := (Rgb Shr 8) And 255;
  Bmi[18 + I * 4] := (Rgb Shr 16) And 255;
End;

Procedure InitImage;
Var K, J : LongInt; Inf : Array[0..15] Of Byte; P : PBytes;
Begin
  FillChar(Bmi, SizeOf(Bmi), 0);
  WrL(LongInt(@Bmi), 16); WrL(LongInt(@Bmi) + 4, IW); WrL(LongInt(@Bmi) + 8, IH);
  WrW(LongInt(@Bmi) + 12, 1); WrW(LongInt(@Bmi) + 14, 8);
  SetPal(cGris, $CCCCCC); SetPal(cBlanc, $FFFFFF); SetPal(cNoir, $000000); SetPal(cGrisF, $7C7C7C);
  SetPal(cMarine, $000080); SetPal(cBleu, $2060FF); SetPal(cVert, $00A000); SetPal(cJaune, $FFFF00);
  SetPal(cOrange, $E07000); SetPal(cRouge, $D00000); SetPal(cRougeC, $FF3030); SetPal(cVertC, $40FF40);
  SetPal(cLcd, $40FF40); SetPal(cLcdDim, $001C00); SetPal(cCyan, $60E0FF); SetPal(cBrun, $804000);
  SetPal(cPeau, $FFC8A0); SetPal(cRose, $FF60FF); SetPal(cVertF, $006000); SetPal(cBleuM, $A0C8FF);
  SetPal(cGrisC, $E8E8E8); SetPal(cRougeF, $A00000); SetPal(cGrisL, $C0C0C0); SetPal(cGrisLcd, $303030);
  FillChar(Fb, SizeOf(Fb), cGris);
  { police 8 x 16 du VGA (VIOCALLS) }
  FontH := 0;
  FillChar(Font, SizeOf(Font), 0);
  For K := 0 To 15 Do Inf[K] := 0;
  WrW(LongInt(@Inf), 14); WrW(LongInt(@Inf) + 2, 1);
  If VioGetFont(LongInt(@Inf), 0) <> 0 Then Exit;
  P := Pointer(RdL(LongInt(@Inf) + 8));
  K := Inf[6] Or (Inf[7] Shl 8);
  If (P = Nil) Or (K < 8) Or (K > 16) Then Exit;
  FontH := K;
  For J := 0 To 256 * FontH - 1 Do Font[J] := P^[J];
End;

{ rectangle plein, X2 et Y2 exclus, Y vers le bas }
Procedure Fill(X1, Y1, X2, Y2, C : LongInt);
Var Y : LongInt;
Begin
  If X1 < 0 Then X1 := 0;
  If Y1 < 0 Then Y1 := 0;
  If X2 > IW Then X2 := IW;
  If Y2 > IH Then Y2 := IH;
  If (X2 <= X1) Or (Y2 <= Y1) Then Exit;
  For Y := Y1 To Y2 - 1 Do FillChar(Fb[(IH - 1 - Y) * IW + X1], X2 - X1, C);
End;

Procedure Pix(X, Y, C : LongInt);
Begin
  If (X >= 0) And (X < IW) And (Y >= 0) And (Y < IH) Then Fb[(IH - 1 - Y) * IW + X] := C;
End;

Procedure HLine(X1, X2, Y, C : LongInt);
Begin
  Fill(X1, Y, X2 + 1, Y + 1, C);
End;

Procedure VLine(X, Y1, Y2, C : LongInt);
Begin
  Fill(X, Y1, X + 1, Y2 + 1, C);
End;

{ relief : enfonce (Sunken) ou en saillie ; bornes incluses }
Procedure Bevel(X1, Y1, X2, Y2 : LongInt; Sunken : Boolean);
Var A, B : LongInt;
Begin
  If Sunken Then
  Begin
    A := cGrisF; B := cBlanc;
  End
  Else
  Begin
    A := cBlanc; B := cGrisF;
  End;
  HLine(X1, X2, Y1, A); VLine(X1, Y1, Y2, A);
  HLine(X1, X2, Y2, B); VLine(X2, Y1, Y2, B);
End;

{ un caractere : Sz 1 police 8 x 16, 2 police 8 x 16 doublee ;
  Bg < 0 : fond transparent }
Procedure DrawCh(X, Y, Ch, Fg, Bg, Sz : LongInt);
Var R, Cc, Bits, H, Ad : LongInt;
Begin
  If FontH = 0 Then Exit;
  H := FontH;
  For R := 0 To H - 1 Do
  Begin
    Bits := Font[Ch * FontH + R];
    For Cc := 0 To 7 Do
    Begin
      If (Bits And ($80 Shr Cc)) <> 0 Then Ad := Fg Else Ad := Bg;
      If Ad >= 0 Then
      Begin
        If Sz = 2 Then Fill(X + Cc * 2, Y + R * 2, X + Cc * 2 + 2, Y + R * 2 + 2, Ad)
        Else Pix(X + Cc, Y + R, Ad);
      End;
    End;
  End;
End;

{ petite police 5 x 7 (cellule de 6 x 8) : minuscules et lettres accentuees
  ramenees aux majuscules }
Procedure DrawSm(X, Y, Ch, Fg, Bg : LongInt);
Var R, Cc, Bits, Ad : LongInt;
Begin
  Ch := AscC(Ch);
  If (Ch >= 97) And (Ch <= 122) Then Ch := Ch - 32;
  If (Ch < 32) Or (Ch > 95) Then Ch := 32;
  For R := 0 To 7 Do
  Begin
    If R < 7 Then Bits := Sm57[(Ch - 32) * 7 + R] Else Bits := 0;
    For Cc := 0 To 5 Do
    Begin
      If (Cc < 5) And ((Bits And ($10 Shr Cc)) <> 0) Then Ad := Fg Else Ad := Bg;
      If Ad >= 0 Then Pix(X + Cc, Y + R, Ad);
    End;
  End;
End;

Procedure TxtZ(X, Y : LongInt; S : String; Fg, Bg, Sz : LongInt);
Var K, W : LongInt;
Begin
  If Sz = 0 Then
  Begin
    For K := 1 To Length(S) Do DrawSm(X + (K - 1) * 6, Y, Ord(S[K]), Fg, Bg);
    Exit;
  End;
  If Sz = 2 Then W := 16 Else W := 8;
  For K := 1 To Length(S) Do DrawCh(X + (K - 1) * W, Y, Ord(S[K]), Fg, Bg, Sz);
End;

{ police 8 x 16 }
Procedure Txt(X, Y : LongInt; S : String; Fg, Bg : LongInt);
Begin
  TxtZ(X, Y, S, Fg, Bg, 1);
End;

{ aligne a droite : X est le bord droit (exclu) }
Procedure TxtR(X, Y : LongInt; S : String; Fg, Bg : LongInt);
Begin
  TxtZ(X - Length(S) * 8, Y, S, Fg, Bg, 1);
End;

{ petite police 5 x 7 }
Procedure TxtS(X, Y : LongInt; S : String; Fg, Bg : LongInt);
Begin
  TxtZ(X, Y, S, Fg, Bg, 0);
End;

Procedure TxtSC(Xc, Y : LongInt; S : String; Fg, Bg : LongInt);
Begin
  TxtZ(Xc - Length(S) * 3, Y, S, Fg, Bg, 0);
End;

Procedure TxtSR(X, Y : LongInt; S : String; Fg, Bg : LongInt);
Begin
  TxtZ(X - Length(S) * 6, Y, S, Fg, Bg, 0);
End;

{ police 8 x 16 centree }
Procedure TxtC(Xc, Y : LongInt; S : String; Fg, Bg : LongInt);
Begin
  TxtZ(Xc - Length(S) * 4, Y, S, Fg, Bg, 1);
End;

Function Cut(S : String; N : LongInt) : String;
Begin
  If Length(S) > N Then Cut := Copy(S, 1, N) Else Cut := S;
End;

{ cadre de groupe grave (OS/2) avec son titre }
Procedure Group(X1, Y1, X2, Y2 : LongInt; T : String);
Begin
  HLine(X1, X2 - 1, Y1, cGrisF); VLine(X1, Y1, Y2 - 1, cGrisF);
  HLine(X1, X2 - 1, Y2 - 1, cGrisF); VLine(X2 - 1, Y1, Y2 - 1, cGrisF);
  HLine(X1 + 1, X2, Y1 + 1, cBlanc); VLine(X1 + 1, Y1 + 1, Y2, cBlanc);
  HLine(X1, X2, Y2, cBlanc); VLine(X2, Y1, Y2, cBlanc);
  If T <> '' Then
  Begin
    Fill(X1 + 6, Y1 - 8, X1 + 10 + Length(T) * 8, Y1 + 8, cGris);
    Txt(X1 + 8, Y1 - 8, T, cMarine, -1);
  End;
End;

{ chiffre a sept segments : a haut, b haut droit, c bas droit, d bas,
  e bas gauche, f haut gauche, g milieu (bits 0 a 6) }
Const
  SegMask : Array[0..11] Of LongInt = (63, 6, 91, 79, 102, 109, 125, 7, 127, 111, 64, 0);

Procedure Seg7(X, Y, W, H, T, M, COn, COff : LongInt);
Var Hm, C : LongInt;
Begin
  Hm := Y + H Div 2;
  If (M And 1) <> 0 Then C := COn Else C := COff;
  Fill(X + T + 1, Y, X + W - T - 1, Y + T, C);
  If (M And 2) <> 0 Then C := COn Else C := COff;
  Fill(X + W - T, Y + T + 1, X + W, Hm - 1, C);
  If (M And 4) <> 0 Then C := COn Else C := COff;
  Fill(X + W - T, Hm + 1, X + W, Y + H - T - 1, C);
  If (M And 8) <> 0 Then C := COn Else C := COff;
  Fill(X + T + 1, Y + H - T, X + W - T - 1, Y + H, C);
  If (M And 16) <> 0 Then C := COn Else C := COff;
  Fill(X, Hm + 1, X + T, Y + H - T - 1, C);
  If (M And 32) <> 0 Then C := COn Else C := COff;
  Fill(X, Y + T + 1, X + T, Hm - 1, C);
  If (M And 64) <> 0 Then C := COn Else C := COff;
  Fill(X + T + 1, Hm - T Div 2, X + W - T - 1, Hm - T Div 2 + T, C);
End;

{ petit dessin N du tableau en (X, Y) }
Procedure DrawIcon(N, X, Y : LongInt);
Var R, Cc, C : LongInt; S : String[22];
Begin
  For R := 0 To 17 Do
  Begin
    S := Ico[N * 18 + R];
    For Cc := 1 To Length(S) Do
    Begin
      Case S[Cc] Of
        'k' : C := cNoir; 'w' : C := cBlanc; 'g' : C := cGrisL; 'd' : C := cGrisF; 'r' : C := cRougeC;
        'R' : C := cRougeF; 'y' : C := cJaune; 'o' : C := cOrange; 'n' : C := cBrun; 'G' : C := cVert;
        'v' : C := cVertF; 'b' : C := cBleu; 'B' : C := cMarine; 'c' : C := cCyan; 's' : C := cPeau;
        'p' : C := cRose; 'm' : C := cBleuM;
      Else
        C := -1;
      End;
      If C >= 0 Then Pix(X + Cc - 1, Y + R, C);
    End;
  End;
End;

{ ==================================================================== }
{ Etat de l'affichage                                                   }
{ ==================================================================== }

Const
  MODE_STOP = 0; MODE_LIVE = 1; MODE_FILE = 2; MODE_GEN = 3;
  HistSecs : Array[0..2] Of LongInt = (10, 60, 300);

Var
  Mode, LiveSrc, CardCaps, InputSel, UnitSel, HistSel, GenSel : LongInt;
  CardName, FileName, StatusS, LiveErr : String;
  CalOfs : Double;
  MenuUp, MenuStale, WasActive, Ticks, ClipLamp, LastClip, ModalUp : LongInt;
  MetBar, MetHold : Array[0..1] Of Double;
  HoldT : Array[0..1] Of LongInt;
  LastRow, LastMark : LongInt;
  FileOk : Boolean;                { analyse du fichier terminee sans erreur }

Function ZoneOf(Spl : Double) : LongInt;
Begin
  If Spl < 70.0 Then ZoneOf := 0
  Else If Spl < 85.0 Then ZoneOf := 1
  Else If Spl < 120.0 Then ZoneOf := 2
  Else ZoneOf := 3;
End;

Function ZoneCol(Z : LongInt) : LongInt;
Begin
  Case Z Of
    0 : ZoneCol := cVert;
    1 : ZoneCol := cJaune;
    2 : ZoneCol := cOrange;
  Else
    ZoneCol := cRouge;
  End;
End;

{ couleur vive (afficheur noir) }
Function ZoneLcd(Z : LongInt) : LongInt;
Begin
  Case Z Of
    0 : ZoneLcd := cVertC;
    1 : ZoneLcd := cJaune;
    2 : ZoneLcd := cOrange;
  Else
    ZoneLcd := cRougeC;
  End;
End;

Function ZoneFg(Z : LongInt) : LongInt;
Begin
  If (Z = 1) Or (Z = 2) Then ZoneFg := cNoir Else ZoneFg := cBlanc;
End;

Function WName : String;
Begin
  Case AnWeight Of
    0 : WName := 'A';
    1 : WName := 'C';
  Else
    WName := 'Z';
  End;
End;

Function TName : String;
Begin
  Case AnTime Of
    1 : TName := 'Lent';
    2 : TName := 'Impulsion';
  Else
    TName := 'Rapide';
  End;
End;

Function SrcName : String;
Begin
  If LiveSrc = 1 Then SrcName := 'Entr'#130'e ligne' Else SrcName := 'Microphone';
End;

{ niveau du sonometre en dBFS : en direct, pondere dans le temps ; pour un
  fichier, niveau equivalent (Leq) de tout le fichier }
Function LevFs : Double;
Begin
  If AnN < 1 Then LevFs := -200
  Else If Mode = MODE_FILE Then LevFs := AnLeqDb
  Else LevFs := AnSlmDb;
End;

Function LevSpl : Double;
Begin
  LevSpl := LevFs + CalOfs;
End;

Function Silent : Boolean;
Begin
  Silent := LevFs < -120.0;
End;

{ ligne du tableau atteinte par le niveau : la plus haute dont le niveau
  ne depasse pas l'estimation (-1 : silence) }
Function NearRow : LongInt;
Var I, B : LongInt; L : Double;
Begin
  NearRow := -1;
  If (Mode = MODE_STOP) And (AnN < 1) Then Exit;
  If Silent Then Exit;
  L := LevSpl;
  B := 0;
  For I := 0 To NLEV - 1 Do
    If L >= LevDb[I] Then B := I;
  NearRow := B;
End;

Function RowY(I : LongInt) : LongInt;
Begin
  RowY := 20 + (NLEV - 1 - I) * 20;
End;

{ position du repere (centre, en Y) entre les lignes (-1 : aucun) }
Function MarkY : LongInt;
Var I : LongInt; L, F : Double;
Begin
  MarkY := -1;
  If NearRow < 0 Then Exit;
  L := LevSpl;
  If L <= LevDb[0] Then
  Begin
    MarkY := RowY(0) + 10;
    Exit;
  End;
  If L >= LevDb[NLEV - 1] Then
  Begin
    MarkY := RowY(NLEV - 1) + 10;
    Exit;
  End;
  I := 0;
  While (I < NLEV - 2) And (L >= LevDb[I + 1]) Do Inc(I);
  F := (L - LevDb[I]) / (LevDb[I + 1] - LevDb[I]);
  MarkY := RoundS(RowY(I) + 10 + F * (RowY(I + 1) - RowY(I)));
End;

{ ==================================================================== }
{ Dessin des zones                                                      }
{ ==================================================================== }

Procedure DrawTable;
Var R, I, Y, Bg, Fg, Hi, M, K, Z : LongInt;
Begin
  Hi := NearRow;
  M := MarkY;
  Fill(0, 0, 258, 401, cGris);
  Fill(0, 0, 254, 20, cMarine);
  Txt(8, 2, 'Niveaux sonores (dB SPL)', cBlanc, -1);
  For R := 0 To NLEV - 1 Do
  Begin
    I := NLEV - 1 - R;
    Y := RowY(I);
    Z := ZoneOf(LevDb[I]);
    Fill(8, Y, 12, Y + 20, ZoneCol(Z));
    If I = Hi Then
    Begin
      Bg := ZoneCol(Z); Fg := ZoneFg(Z);
    End
    Else
    Begin
      If (R And 1) = 0 Then Bg := cBlanc Else Bg := cGrisC;
      Fg := cNoir;
    End;
    Fill(12, Y, 254, Y + 20, Bg);
    HLine(12, 253, Y + 19, cGrisL);
    DrawIcon(I, 14, Y + 1);
    TxtR(67, Y + 2, IStr(LevDb[I]), Fg, -1);
    Txt(72, Y + 2, LevTxt[I], Fg, -1);
    If I = Hi Then
    Begin
      HLine(12, 253, Y, cNoir); HLine(12, 253, Y + 19, cNoir);
      VLine(253, Y, Y + 19, cNoir);
    End;
  End;
  VLine(254, 20, 399, cGrisF);
  { repere : triangle vers la droite }
  If M >= 0 Then
    For K := 0 To 6 Do VLine(K, M - (6 - K), M + (6 - K), cNoir);
  LastRow := Hi; LastMark := M;
End;

Procedure DrawSource;
Var L1, L2 : String; D : Double;
Begin
  Fill(258, 0, 632, 40, cGris);
  Bevel(258, 1, 629, 38, True);
  Fill(259, 2, 629, 38, cBlanc);
  D := 0;
  If AnRate > 0 Then D := AnN / AnRate;
  Case Mode Of
    MODE_LIVE :
      Begin
        L1 := 'Source : ' + SrcName + ' (en direct)';
        L2 := '44 100 Hz, 16 bits, St'#130'r'#130'o - ' + FmtDur(D);
        If LiveErr <> '' Then L2 := LiveErr;
      End;
    MODE_FILE :
      Begin
        L1 := 'Fichier : ' + BaseName(FileName);
        If WFmt <> '' Then L1 := L1 + ' - ' + WFmt;
        If WRate > 0 Then L2 := IStrK(WRate) + ' Hz, ' + ChanName(WCh) + ', ' + FmtDur(WFrames / WRate)
        Else L2 := 'Analyse du fichier...';
        If (WRun = 0) And (Not FileOk) And (WErr <> '') Then L2 := WErr;
      End;
    MODE_GEN :
      Begin
        L1 := 'Signal d''essai : ' + GenName[GenSel];
        L2 := '48 000 Hz, St'#130'r'#130'o - ' + FmtDur(D);
      End;
  Else
    L1 := 'Aucune mesure en cours (F5 : d'#130'marrer, Ctrl+O : fichier)';
    L2 := 'Carte son : ' + CardName;
  End;
  Txt(264, 3, Cut(L1, 45), cNoir, -1);
  Txt(264, 20, Cut(L2, 45), cMarine, -1);
End;

Procedure DrawLcd;
Var V, Spl, Lf : Double; S, Lb, U, B1, B2, Bot : String; Z, Col, K, X, N, Ch, Cell : LongInt; Dash : Boolean;
    Cells : Array[0..4] Of LongInt;
Begin
  Fill(258, 40, 632, 118, cGris);
  Bevel(258, 40, 629, 117, True);
  Fill(259, 41, 629, 117, cNoir);
  Lf := LevFs; Spl := LevSpl;
  Z := ZoneOf(Spl);
  Dash := Silent Or ((Mode = MODE_STOP) And (AnN < 1));
  Case UnitSel Of
    1 :
      Begin
        V := Spl; U := 'dB SPL';
      End;
    2 :
      Begin
        If Mode = MODE_FILE Then V := AnIntegrated Else V := MomL;
        U := 'LUFS';
        If V < -70.0 Then Dash := True;
      End;
  Else
    V := Lf; U := 'dBFS';
  End;
  { etiquette }
  If UnitSel = 2 Then
  Begin
    If Mode = MODE_FILE Then Lb := 'SONIE INTEGREE (EBU R128)' Else Lb := 'SONIE MOMENTANEE (400 MS)';
  End
  Else If Mode = MODE_FILE Then Lb := 'NIVEAU EQUIVALENT LEQ ' + WName
  Else Lb := 'NIVEAU ' + WName + ', ' + UpStr(TName);
  TxtS(266, 45, Lb, cGrisL, -1);
  Case Mode Of
    MODE_LIVE : TxtS(472, 45, 'EN DIRECT', cVertC, -1);
    MODE_FILE : TxtS(472, 45, 'FICHIER', cCyan, -1);
    MODE_GEN : TxtS(472, 45, 'SIGNAL', cCyan, -1);
  Else
    TxtS(472, 45, 'ARRET', cGrisF, -1);
  End;
  If ClipLamp > 0 Then TxtS(558, 45, 'ECRETAGE', cRougeC, -1) Else TxtS(558, 45, 'ECRETAGE', cGrisLcd, -1);
  { chiffres : signe, trois chiffres, virgule, une decimale }
  If Dash Then Col := cGrisF Else If UnitSel = 2 Then Col := cCyan Else Col := ZoneLcd(Z);
  For K := 0 To 4 Do Cells[K] := 11;
  If Dash Then
  Begin
    Cells[1] := 10; Cells[2] := 10; Cells[3] := 10; Cells[4] := 10;
  End
  Else
  Begin
    If V > 999.9 Then V := 999.9;
    If V < -999.9 Then V := -999.9;
    N := RoundS(Abs(V) * 10.0);
    Cells[4] := N Mod 10;
    Cells[3] := (N Div 10) Mod 10;
    If N >= 100 Then Cells[2] := (N Div 100) Mod 10;
    If N >= 1000 Then Cells[1] := (N Div 1000) Mod 10;
    If (V < 0) And (N > 0) Then
    Begin
      { le signe se colle au premier chiffre }
      If N >= 1000 Then Cells[0] := 10 Else If N >= 100 Then Cells[1] := 10 Else Cells[2] := 10;
    End;
  End;
  X := 268;
  For K := 0 To 3 Do
  Begin
    { une case vide (zero non significatif) reste noire }
    If Cells[K] = 11 Then Seg7(X, 57, 24, 40, 5, 0, Col, cNoir)
    Else Seg7(X, 57, 24, 40, 5, SegMask[Cells[K]], Col, cLcdDim);
    X := X + 30;
  End;
  { virgule }
  If Not Dash Then Fill(X - 2, 91, X + 3, 97, Col);
  X := X + 8;
  Seg7(X, 57, 24, 40, 5, SegMask[Cells[4]], Col, cLcdDim);
  TxtZ(422, 61, U, Col, -1, 2);
  { zone de risque }
  If Dash Or (UnitSel = 2) Then
  Begin
    If UnitSel = 2 Then
    Begin
      B1 := 'Cible'; B2 := '-23 LUFS';
    End
    Else
    Begin
      B1 := 'Silence'; B2 := '';
    End;
    Fill(534, 58, 624, 96, cGrisLcd);
    TxtC(579, 60, B1, cGrisL, -1); TxtC(579, 77, B2, cGrisL, -1);
  End
  Else
  Begin
    Case Z Of
      0 :
        Begin
          B1 := 'Sans'; B2 := 'risque';
        End;
      1 :
        Begin
          B1 := 'G'#136'ne,'; B2 := 'fatigue';
        End;
      2 :
        Begin
          B1 := 'Risque'; B2 := 'selon dur'#130'e';
        End;
    Else
      B1 := 'Danger'; B2 := 'imm'#130'diat';
    End;
    Fill(534, 58, 624, 96, ZoneCol(Z));
    TxtC(579, 60, B1, ZoneFg(Z), -1);
    TxtC(579, 77, B2, ZoneFg(Z), -1);
  End;
  { ligne du bas }
  If Dash And (Lf < -120.0) And (AnN >= 1) Then Bot := 'Silence (sous -120 dBFS)'
  Else If Dash Then Bot := 'Aucun son mesur'#130
  Else If UnitSel = 1 Then Bot := '= ' + FmtR(Lf, 1) + ' dBFS + ' + FmtR(CalOfs, 1) + ' dB (' + WName + ', ' + TName + ')'
  Else Bot := 'env. ' + FmtR(Spl, 1) + ' dB SPL (estimation, ' + WName + ', ' + TName + ')';
  If (Mode = MODE_FILE) And (Not Dash) And (UnitSel <> 1) Then
    Bot := 'env. ' + FmtR(Spl, 1) + ' dB SPL (Leq ' + WName + '), max. ' + FmtR(AnSlmMaxDb + CalOfs, 1);
  Txt(266, 100, Cut(Bot, 45), cGrisL, -1);
End;

{ abscisse d'un niveau (dBFS) sur les vu-metres }
Function MeterX(Db : Double) : LongInt;
Begin
  If Db < -60.0 Then Db := -60.0;
  If Db > 0 Then Db := 0;
  MeterX := 276 + RoundS((Db + 60.0) * 5.6);
End;

Const
  MetLab : Array[0..8] Of LongInt = (-60, -50, -40, -30, -20, -12, -6, -3, 0);

Procedure DrawMeters;
Var C, Y, X, Xv, Xh, K, Col : LongInt; Db : Double; Lit : Boolean;
Begin
  Fill(258, 118, 632, 160, cGris);
  Bevel(272, 119, 615, 148, True);
  Fill(273, 120, 615, 148, cNoir);
  For C := 0 To 1 Do
  Begin
    Y := 123 + C * 13;
    If AnCh <= 1 Then TxtS(262, Y + 1, 'M', cNoir, -1)
    Else If C = 0 Then TxtS(262, Y + 1, 'G', cNoir, -1)
    Else TxtS(262, Y + 1, 'D', cNoir, -1);
    If (Mode = MODE_STOP) And (AnN < 1) Then Xv := 0 Else Xv := MeterX(MetBar[C]);
    If MetBar[C] < -60.0 Then Xv := 0;
    For X := 276 To 611 Do
    Begin
      If ((X - 276) Mod 6) = 5 Then Continue;
      Db := (X - 276) / 5.6 - 60.0;
      Lit := X < Xv;
      If Db < -18.0 Then
      Begin
        If Lit Then Col := cVertC Else Col := cVertF;
      End
      Else If Db < -6.0 Then
      Begin
        If Lit Then Col := cJaune Else Col := cBrun;
      End
      Else If Lit Then Col := cRougeC Else Col := cRougeF;
      VLine(X, Y, Y + 9, Col);
    End;
    If ((Mode <> MODE_STOP) Or (AnN >= 1)) And (MetHold[C] > -60.0) Then
    Begin
      Xh := MeterX(MetHold[C]);
      If Xh > 610 Then Xh := 610;
      Fill(Xh, Y - 1, Xh + 2, Y + 11, cBlanc);
    End;
  End;
  For K := 0 To 8 Do
  Begin
    X := MeterX(MetLab[K]);
    VLine(X, 149, 150, cNoir);
    TxtSC(X + 1, 151, IStr(MetLab[K]), cNoir, -1);
  End;
End;

Procedure MRow(R : LongInt; L, G, D, U : String);
Var Y : LongInt;
Begin
  Y := 171 + R * 15;
  Txt(266, Y, L, cNoir, -1);
  TxtR(478, Y, G, cNoir, -1);
  TxtR(566, Y, D, cNoir, -1);
  Txt(572, Y, U, cGrisF, -1);
End;

Procedure MRowW(R : LongInt; L, V : String);
Var Y : LongInt;
Begin
  Y := 171 + R * 15;
  Txt(266, Y, L, cNoir, -1);
  Txt(378, Y, Cut(V, 31), cNoir, -1);
End;

Function ChV(C : LongInt; Kind : LongInt) : String;
Var V : Double;
Begin
  ChV := '';
  If C >= AnCh Then Exit;
  If AnN < 1 Then
  Begin
    ChV := '--';
    Exit;
  End;
  Case Kind Of
    0 : V := AnPeakDb(C);
    1 : If Mode = MODE_FILE Then V := AnRmsDb(C) Else V := AnChRmsDb(C);
    2 : V := AnTpDb(C);
  Else
    Begin
      ChV := FmtRS(AnDcPct(C), 3);
      Exit;
    End;
  End;
  ChV := FmtDb(V, 1, -120.0);
End;

Function FmtLu(V : Double) : String;
Begin
  If V < -70.0 Then FmtLu := '-inf' Else FmtLu := FmtR(V, 1);
End;

Procedure DrawMeasures;
Var S, T : String; L : Double;
Begin
  Fill(258, 158, 632, 296, cGris);
  Group(258, 166, 629, 294, 'Mesures');
  MRow(0, '', 'Gauche', 'Droite', '');
  If AnCh <= 1 Then MRow(0, '', 'Mono', '', '');
  If AnCh > 2 Then MRow(0, '', 'Canal 1', 'Canal 2', '');
  MRow(1, 'Cr'#136'te max.', ChV(0, 0), ChV(1, 0), 'dBFS');
  If Mode = MODE_FILE Then MRow(2, 'Niveau RMS', ChV(0, 1), ChV(1, 1), 'dBFS')
  Else MRow(2, 'RMS (' + TName + ')', ChV(0, 1), ChV(1, 1), 'dBFS');
  If AnTpOn Then MRow(3, 'Cr'#136'te vraie', ChV(0, 2), ChV(1, 2), 'dBTP')
  Else MRowW(3, 'Cr'#136'te vraie', 'd'#130'sactiv'#130'e (menu Mesure)');
  MRow(4, 'D'#130'calage DC', ChV(0, 3), ChV(1, 3), '%');
  If AnN < 1 Then S := '--'
  Else If Mode = MODE_FILE Then
    S := 'I ' + FmtLu(AnIntegrated) + '  max. M ' + FmtLu(MomMax) + '  CT ' + FmtLu(StMax)
  Else S := 'M ' + FmtLu(MomL) + '  CT ' + FmtLu(StL) + '  I ' + FmtLu(AnIntegrated);
  MRowW(5, 'Sonie (LUFS)', S);
  L := AnLra;
  If L < 0 Then T := '--' Else T := FmtR(L, 1) + ' LU';
  If AnN < 1 Then S := '--' Else S := FmtR(AnCrestDb, 1) + ' dB';
  MRowW(6, 'Plage LRA', Cut(T + '          ', 10) + 'Cr'#136'te/RMS ' + S);
  If AnN < 1 Then S := '--'
  Else
  Begin
    S := IStrK(AnClip) + ' '#130'chantillon';
    If AnClip > 1 Then S := S + 's';
  End;
  MRowW(7, #144'cr'#136'tage', S);
End;

{ un point de l'historique (I : index chronologique 0 .. HN - 1) }
Procedure HistGet(I : LongInt; Var Lw, Pk : Double);
Var J : LongInt;
Begin
  If HRing Then
  Begin
    J := (HW - HN + I + HCAP * 2) Mod HCAP;
  End
  Else J := I;
  Lw := HLw[J]; Pk := HPk[J];
End;

Procedure DrawGraph;
Const PX1 = 300; PX2 = 622; PY1 = 314; PY2 = 395;
Var T : String; K, X, Y, Np, A, B, I, Yb, Z : LongInt; Lw, Pk, Mw, Mp, Top : Double;
Begin
  Fill(258, 296, 632, 401, cGris);
  If HRing Then T := 'Historique du niveau sonore (' + IStr(HistSecs[HistSel]) + ' s)'
  Else T := 'Historique du niveau sonore (fichier entier)';
  Group(258, 304, 629, 399, T);
  Fill(PX1, PY1, PX2, PY2, cBlanc);
  Bevel(PX1 - 1, PY1 - 1, PX2, PY2, True);
  { 0 dBFS en haut, 80 dB de haut (un point par dB) }
  For K := 0 To 4 Do
  Begin
    Y := PY1 + K * 20;
    If UnitSel = 1 Then T := IStr(RoundS(CalOfs) - K * 20) Else T := IStr(-K * 20);
    TxtSR(297, Y - 3, T, cNoir, -1);
    If (K > 0) And (K < 4) Then
      For X := PX1 To PX2 - 1 Do
        If (X And 3) = 0 Then Pix(X, Y, cGrisL);
  End;
  If (Mode = MODE_STOP) And (AnN < 1) Then Exit;
  If HRing Then Np := HistSecs[HistSel] * 10 Else Np := HN;
  If Np > 0 Then
    For X := 0 To PX2 - PX1 - 1 Do
    Begin
      A := (X * Np) Div (PX2 - PX1);
      B := ((X + 1) * Np) Div (PX2 - PX1);
      If B <= A Then B := A + 1;
      Mw := -300; Mp := -300;
      For I := A To B - 1 Do
      Begin
        { en direct : la fin de la fenetre est le point le plus recent }
        If HRing Then K := HN - Np + I Else K := I;
        If (K >= 0) And (K < HN) Then
        Begin
          HistGet(K, Lw, Pk);
          If Lw > Mw Then Mw := Lw;
          If Pk > Mp Then Mp := Pk;
        End;
      End;
      If Mw > -80.0 Then
      Begin
        Y := PY1 + RoundS(-Mw);
        If Y < PY1 Then Y := PY1;
        Yb := PY2 - 1;
        Z := ZoneOf(Mw + CalOfs);
        VLine(PX1 + X, Y, Yb, ZoneCol(Z));
      End;
      If Mp > -80.0 Then
      Begin
        Y := PY1 + RoundS(-Mp);
        If Y < PY1 Then Y := PY1;
        Pix(PX1 + X, Y, cMarine);
      End;
    End;
  { seuils de risque 85 et 120 dB SPL (estimation) }
  For K := 0 To 1 Do
  Begin
    If K = 0 Then Top := 85.0 - CalOfs Else Top := 120.0 - CalOfs;
    If (Top < 0) And (Top > -80.0) Then
    Begin
      Y := PY1 + RoundS(-Top);
      For X := PX1 To PX2 - 1 Do
        If ((X Div 3) And 1) = 0 Then
        Begin
          If K = 0 Then Pix(X, Y, cOrange) Else Pix(X, Y, cRouge);
        End;
    End;
  End;
End;

Procedure DrawStatus;
Var P : Double; W : LongInt; S : String;
Begin
  Fill(0, 401, 632, 420, cGris);
  Bevel(1, 402, 630, 419, True);
  S := StatusS;
  If WRun <> 0 Then
  Begin
    P := 0;
    If WTotal > 0 Then P := WFrames / WTotal
    Else If WSize > 0 Then P := WPos / WSize;
    If P > 1.0 Then P := 1.0;
    If P < 0 Then P := 0;
    S := 'Analyse... ' + IStr(RoundS(P * 100.0)) + ' % (' + #144'chap : annuler)';
    Bevel(440, 405, 625, 416, True);
    Fill(441, 406, 625, 416, cBlanc);
    W := RoundS(P * 183.0);
    Fill(441, 406, 441 + W, 416, cMarine);
    Txt(6, 403, Cut(S, 53), cNoir, -1);
  End
  Else Txt(6, 403, Cut(S, 77), cNoir, -1);
End;

Procedure RenderAll;
Begin
  DrawTable;
  DrawSource;
  DrawLcd;
  DrawMeters;
  DrawMeasures;
  DrawGraph;
  DrawStatus;
End;

{ recopie d'une partie de l'image (X2, Y2 exclus) dans la fenetre }
Procedure Blit(H, X1, Y1, X2, Y2 : LongInt);
Var P : Array[0..7] Of LongInt;
Begin
  P[0] := X1; P[1] := CliH - Y2; P[2] := X2; P[3] := CliH - Y1;
  P[4] := X1; P[5] := IH - Y2; P[6] := X2; P[7] := IH - Y1;
  Dummy := GpiDrawBits(H, LongInt(@Fb), LongInt(@Bmi), 4, LongInt(@P), $CC, 0);
End;

Procedure PaintAll(H : LongInt);
Var Hp : LongInt; Rc : Array[0..3] Of LongInt;
Begin
  Hp := WinBeginPaint(H, 0, 0);
  Dummy := WinQueryWindowRect(H, LongInt(@Rc));
  CliH := Rc[3];
  If CliH < 1 Then CliH := IH;
  If (Rc[2] > IW) Or (Rc[3] > IH) Then Dummy := WinFillRect(Hp, LongInt(@Rc), CLR_PALEGRAY);
  RenderAll;
  Blit(Hp, 0, 0, IW, IH);
  Dummy := WinEndPaint(Hp);
  WasActive := 1;
End;

{ ==================================================================== }
{ Calculs du calculateur de decibels (aussi verifies par /TEST)         }
{ ==================================================================== }

{ amplitude 16 bits -> dBFS }
Function AmpDbfs(A : Double) : Double;
Begin
  AmpDbfs := DbAmp(A / 32768.0);
End;

Function DbfsAmp(D : Double) : Double;
Begin
  DbfsAmp := 32768.0 * UnDbAmp(D);
End;

{ dB SPL <-> pascals (reference 20 micropascals) }
Function SplPa(D : Double) : Double;
Begin
  SplPa := 20.0E-6 * UnDbAmp(D);
End;

Function PaSpl(P : Double) : Double;
Begin
  PaSpl := DbAmp(P / 20.0E-6);
End;

{ addition de deux niveaux non correles }
Function AddLev(L1, L2 : Double) : Double;
Begin
  AddLev := DbPow(UnDbPow(L1) + UnDbPow(L2));
End;

{ nombre lisible (quatre chiffres significatifs environ) }
Function FmtG(V : Double) : String;
Var E : LongInt; A : Double; Neg : Boolean; S : String;
Begin
  If Not ((V < 1.0E300) And (V > -1.0E300)) Then
  Begin
    FmtG := '---';
    Exit;
  End;
  Neg := V < 0;
  A := Abs(V);
  If A = 0 Then S := '0'
  Else If A >= 1.0E9 Then S := FmtR(A, 0)
  Else If A >= 100.0 Then S := FmtR(A, 1)
  Else If A >= 1.0 Then S := FmtR(A, 3)
  Else If A >= 0.001 Then S := FmtR(A, 6)
  Else
  Begin
    E := 0;
    While (A < 1.0) And (E < 400) Do
    Begin
      A := A * 10.0;
      Inc(E);
    End;
    S := FmtR(A, 3) + 'E-' + IStr(E);
  End;
  If Neg Then S := '-' + S;
  FmtG := S;
End;

Function FmtPa(P : Double) : String;
Begin
  If P < 0.001 Then FmtPa := FmtG(P * 1.0E6) + ' '#230'Pa'
  Else If P < 1.0 Then FmtPa := FmtG(P * 1000.0) + ' mPa'
  Else FmtPa := FmtG(P) + ' Pa';
End;

{ ==================================================================== }
{ Mode /TEST : essais du moteur sans fenetre, resultats sur COM1        }
{ ==================================================================== }

Var
  TOk, TFail : LongInt;
  TPh : Double;

Procedure TCheck(Name : String; Got, Want, Tol : Double; U : String);
Var S : String;
Begin
  If Abs(Got - Want) <= Tol Then
  Begin
    S := 'OK     ';
    Inc(TOk);
  End
  Else
  Begin
    S := 'ECHEC  ';
    Inc(TFail);
  End;
  ComLog(S + Name + ' : ' + FmtR(Got, 3) + ' ' + U + ' (attendu ' + FmtR(Want, 2) + ' +/- ' + FmtR(Tol, 2) + ')');
End;

{ Secs secondes d'un signal (0 sinus, 1 carre, 2 bruit uniforme, 3 silence)
  au moteur ; tous les canaux identiques }
Procedure TFeed(Kind : LongInt; Freq, Amp, Secs : Double);
Var N, Left, I, C, K : LongInt; V, Inc1 : Double;
Begin
  Left := RoundS(Secs * AnRate);
  Inc1 := Freq / AnRate;
  GenSeed := 4242;
  While Left > 0 Do
  Begin
    N := MinI(Left, SBMAX);
    K := 0;
    For I := 0 To N - 1 Do
    Begin
      Case Kind Of
        0 : V := Amp * Sin(2.0 * PiR * TPh);
        1 : If TPh < 0.5 Then V := Amp Else V := -Amp;
        2 : V := Amp * (Rand01 * 2.0 - 1.0);
      Else
        V := 0;
      End;
      TPh := TPh + Inc1;
      If TPh >= 1.0 Then TPh := TPh - 1.0;
      For C := 0 To AnCh - 1 Do
      Begin
        SBuf^[K] := V;
        Inc(K);
      End;
    End;
    AnFrames(N);
    Left := Left - N;
  End;
End;

Procedure TStart(Rate, Ch : LongInt; Phase : Double);
Begin
  AnReset(Rate, Ch, False);
  TPh := Phase;
End;

Procedure TestFile(P : String);
Var S : String; L : Double;
Begin
  ComLog('');
  ComLog('Fichier ' + P);
  WPath := P;
  WThreaded := False; WStop := 0;
  AnalyzeFile;
  If (WErr <> '') And (WFrames < 1) Then
  Begin
    { format volontairement refuse : ni reussi ni echec }
    If (Pos('non pris en charge', WErr) > 0) Or (Pos('MIDI', WErr) > 0) Then ComLog('REFUS  ' + P + ' : ' + WErr)
    Else
    Begin
      ComLog('ECHEC  ' + P + ' : ' + WErr);
      Inc(TFail);
    End;
    Exit;
  End;
  ComLog('  Format      : ' + WFmt);
  ComLog('  Son         : ' + IStrK(WRate) + ' Hz, ' + IStr(WCh) + ' canal(aux), ' + FmtR(WFrames / WRate, 2) + ' s (' +
         IStrK(RoundS(WFrames)) + ' trames)');
  ComLog('  Crete       : ' + FmtDb(AnMaxPeakDb, 2, -120) + ' dBFS   crete vraie ' + FmtDb(AnMaxTpDb, 2, -120) + ' dBTP');
  S := '  RMS         : ' + FmtDb(AnRmsAllDb, 2, -120) + ' dBFS';
  If AnCh >= 2 Then S := S + ' (G ' + FmtDb(AnRmsDb(0), 2, -120) + ', D ' + FmtDb(AnRmsDb(1), 2, -120) + ')';
  ComLog(S);
  L := AnLra;
  If L < 0 Then S := '-' Else S := FmtR(L, 1) + ' LU';
  ComLog('  Sonie       : integree ' + FmtDb(AnIntegrated, 1, -70) + ' LUFS, LRA ' + S + ', M max ' +
         FmtDb(MomMax, 1, -70) + ', CT max ' + FmtDb(StMax, 1, -70));
  ComLog('  Leq A       : ' + FmtDb(AnLeqDb, 1, -120) + ' dBFS, facteur de crete ' + FmtR(AnCrestDb, 2) + ' dB, DC ' +
         FmtRS(AnDcPct(0), 3) + ' %, ecretes ' + IStr(AnClip));
  If WNote <> '' Then ComLog('  Remarque    : ' + WNote);
  If WErr <> '' Then
  Begin
    ComLog('ECHEC  ' + P + ' (en partie analyse) : ' + WErr);
    Inc(TFail);
  End
  Else
  Begin
    ComLog('OK     ' + P);
    Inc(TOk);
  End;
End;

Procedure RunTests;
Var K : LongInt; A, B : Double; S : String;
Begin
  TOk := 0; TFail := 0;
  { la console serie finit d'envoyer l'echo de la commande }
  Dummy := DosSleep(2000);
  AnWeight := 0; AnTime := 0; AnTpOn := True;
  ComLog('');
  ComLog('DBMETER /TEST : essais du moteur de mesure');
  { sinus pleine echelle }
  TStart(48000, 1, 0);
  TFeed(0, 1000.0, 1.0, 5.0);
  TCheck('Sinus 1 kHz 0 dBFS, crete', AnPeakDb(0), 0.0, 0.01, 'dBFS');
  TCheck('Sinus 1 kHz 0 dBFS, RMS', AnRmsDb(0), -3.01, 0.01, 'dBFS');
  TCheck('Sinus 1 kHz 0 dBFS, facteur de crete', AnCrestDb, 3.01, 0.01, 'dB');
  { sonie }
  TStart(48000, 1, 0);
  TFeed(0, 1000.0, 0.1, 20.0);
  TCheck('Sinus 1 kHz -20 dBFS mono 48 kHz, sonie integree', AnIntegrated, -23.0, 0.1, 'LUFS');
  A := AnIntegrated;
  TStart(44100, 1, 0);
  TFeed(0, 1000.0, 0.1, 20.0);
  TCheck('Sinus 1 kHz -20 dBFS mono 44,1 kHz, sonie integree', AnIntegrated, -23.0, 0.1, 'LUFS');
  TCheck('  momentanee', MomL, -23.0, 0.1, 'LUFS');
  TCheck('  court terme', StL, -23.0, 0.1, 'LUFS');
  TStart(48000, 2, 0);
  TFeed(0, 1000.0, 0.1, 20.0);
  TCheck('Meme sinus en stereo (canaux identiques)', AnIntegrated, -20.0, 0.1, 'LUFS');
  TCheck('  ecart stereo - mono', AnIntegrated - A, 3.01, 0.05, 'dB');
  { carre et bruit }
  TStart(48000, 1, 0);
  TFeed(1, 1000.0, 0.5, 5.0);
  TCheck('Carre 1 kHz amplitude 0,5, crete', AnPeakDb(0), -6.02, 0.01, 'dBFS');
  TCheck('Carre 1 kHz amplitude 0,5, RMS', AnRmsDb(0), -6.02, 0.01, 'dBFS');
  TStart(48000, 1, 0);
  TFeed(2, 0, 1.0, 10.0);
  TCheck('Bruit blanc uniforme pleine echelle, RMS', AnRmsDb(0), -4.77, 0.05, 'dBFS');
  { ponderations }
  For K := 0 To 2 Do
  Begin
    AnWeight := 0;
    If K = 2 Then AnWeight := 1;
    TStart(48000, 1, 0);
    If K = 0 Then TFeed(0, 1000.0, 1.0, 5.0) Else TFeed(0, 100.0, 1.0, 5.0);
    A := AnLeqDb - AnRmsDb(0);
    Case K Of
      0 : TCheck('Ponderation A a 1 kHz', A, 0.0, 0.1, 'dB');
      1 : TCheck('Ponderation A a 100 Hz', A, -19.1, 0.3, 'dB');
    Else
      TCheck('Ponderation C a 100 Hz', A, -0.3, 0.2, 'dB');
    End;
  End;
  AnWeight := 0;
  TStart(44100, 1, 0);
  TFeed(0, 100.0, 1.0, 5.0);
  TCheck('Ponderation A a 100 Hz (44,1 kHz)', AnLeqDb - AnRmsDb(0), -19.1, 0.3, 'dB');
  TStart(22050, 1, 0);
  TFeed(0, 1000.0, 1.0, 5.0);
  TCheck('Ponderation A a 1 kHz (22,05 kHz)', AnLeqDb - AnRmsDb(0), 0.0, 0.1, 'dB');
  TStart(8000, 1, 0);
  TFeed(0, 100.0, 1.0, 5.0);
  { a 8 kHz, la transformation bilineaire deforme davantage : tolerance de
    la classe 1 de la CEI 61672 a 100 Hz (1 dB), ramenee a 0,5 dB }
  TCheck('Ponderation A a 100 Hz (8 kHz)', AnLeqDb - AnRmsDb(0), -19.1, 0.5, 'dB');
  { calculateur }
  TCheck('Amplitude 8192 sur 32768', AmpDbfs(8192), -12.04, 0.005, 'dBFS');
  TCheck('-12,04 dBFS en amplitude', DbfsAmp(-12.0412), 8192.0, 1.0, '');
  TCheck('60 dB + 60 dB', AddLev(60, 60), 63.01, 0.005, 'dB');
  TCheck('1 Pa', PaSpl(1.0), 93.98, 0.005, 'dB SPL');
  TCheck('94 dB SPL en pascals', SplPa(94.0), 1.0024, 0.0005, 'Pa');
  TCheck('Rapport de puissance 2', DbPow(2.0), 3.01, 0.005, 'dB');
  TCheck('Rapport de tension 2', DbAmp(2.0), 6.02, 0.005, 'dB');
  { crete vraie : sinus a fs/4 dephase de 45 degres (echantillons a 0,707) }
  TStart(48000, 1, 0.125);
  TFeed(0, 12000.0, 1.0, 2.0);
  TCheck('Sinus fs/4 a 45 degres, crete des echantillons', AnPeakDb(0), -3.01, 0.02, 'dBFS');
  TCheck('Sinus fs/4 a 45 degres, crete vraie', AnTpDb(0), 0.0, 0.5, 'dBTP');
  TStart(48000, 1, 0.1);
  TFeed(0, 997.0, 0.5, 2.0);
  TCheck('Sinus 997 Hz amplitude 0,5, crete vraie', AnTpDb(0), -6.02, 0.1, 'dBTP');
  { portes de la sonie integree }
  TStart(48000, 1, 0);
  TFeed(0, 1000.0, 0.1, 10.0);
  TFeed(3, 0, 0, 10.0);
  TCheck('Porte absolue : 10 s a -20 dBFS + 10 s de silence', AnIntegrated, -23.0, 0.1, 'LUFS');
  TStart(48000, 1, 0);
  TFeed(0, 1000.0, 0.1, 10.0);
  TFeed(0, 1000.0, 0.01, 10.0);
  TCheck('Porte relative : 10 s a -20 dBFS + 10 s a -40 dBFS', AnIntegrated, -23.0, 0.1, 'LUFS');
  { plage de sonie (EBU Tech 3342, cas 1) }
  TStart(48000, 2, 0);
  TFeed(0, 1000.0, 0.1, 20.0);
  TFeed(0, 1000.0, 0.031622777, 20.0);
  B := AnLra;
  TCheck('LRA : 20 s a -20 dBFS puis 20 s a -30 dBFS', B, 10.0, 1.0, 'LU');
  { silence numerique }
  TStart(48000, 2, 0);
  TFeed(3, 0, 0, 2.0);
  If (AnMaxPeakDb <= -199.0) And (AnIntegrated <= -199.0) And (FmtDb(AnRmsAllDb, 1, -120) = '-inf') Then
  Begin
    ComLog('OK     Silence numerique : crete et RMS -inf, sonie -inf (aucune erreur de calcul)');
    Inc(TOk);
  End
  Else
  Begin
    ComLog('ECHEC  Silence numerique : ' + FmtR(AnMaxPeakDb, 1) + ' ' + FmtR(AnIntegrated, 1));
    Inc(TFail);
  End;
  { fichiers }
  For K := 1 To ParamCount Do
  Begin
    S := ParamStr(K);
    If (S <> '') And (S[1] <> '/') Then TestFile(S);
  End;
  ComLog('');
  ComLog('DBMETER /TEST : ' + IStr(TOk) + ' reussi(s), ' + IStr(TFail) + ' echec(s).');
End;

{ ==================================================================== }
{ Fichier de reglages DBMETER.INI                                       }
{ ==================================================================== }

Procedure WLine(H : LongInt; S : String);
Var B : Array[0..259] Of Byte; K, N : LongInt;
Begin
  For K := 1 To Length(S) Do B[K - 1] := Ord(S[K]);
  B[Length(S)] := 13; B[Length(S) + 1] := 10;
  N := 0;
  Dummy := DosWrite(H, LongInt(@B), Length(S) + 2, LongInt(@N));
End;

Function OpenWrite(P : String) : LongInt;
Var H, Act : LongInt;
Begin
  H := 0; Act := 0;
  If DosOpen(Z(P), LongInt(@H), LongInt(@Act), 0, 0, $12, $41, 0) <> 0 Then H := 0;
  OpenWrite := H;
End;

Function OpenRead(P : String) : LongInt;
Var H, Act : LongInt;
Begin
  H := 0; Act := 0;
  If DosOpen(Z(P), LongInt(@H), LongInt(@Act), 0, 0, 1, $40, 0) <> 0 Then H := 0;
  OpenRead := H;
End;

Var
  IniPath : String;

{ reglages a cote du programme, sinon C:\DBMETER.INI (faux : rien d'ecrit,
  par exemple sur le CD) }
Function SaveIni : Boolean;
Var H : LongInt;
Begin
  SaveIni := False;
  IniPath := ExeDir + 'DBMETER.INI';
  H := OpenWrite(IniPath);
  If H = 0 Then
  Begin
    IniPath := 'C:\DBMETER.INI';
    H := OpenWrite(IniPath);
  End;
  If H = 0 Then Exit;
  SaveIni := True;
  WLine(H, '[DBMETER]');
  WLine(H, 'DECALAGE=' + FmtR(CalOfs, 2));
  WLine(H, 'PONDERATION=' + IStr(AnWeight));
  WLine(H, 'TEMPS=' + IStr(AnTime));
  WLine(H, 'HISTORIQUE=' + IStr(HistSel));
  WLine(H, 'UNITE=' + IStr(UnitSel));
  WLine(H, 'SOURCE=' + IStr(LiveSrc));
  WLine(H, 'CRETEVRAIE=' + IStr(Ord(AnTpOn)));
  Dummy := DosClose(H);
End;

Procedure IniSet(K, V : String);
Var D : Double; N : LongInt;
Begin
  If Not ParseNum(V, D) Then Exit;
  If (D > 1.0E6) Or (D < -1.0E6) Then Exit;
  N := RoundS(D);
  If K = 'DECALAGE' Then
  Begin
    If (D >= 0) And (D <= 250.0) Then CalOfs := D;
  End
  Else If K = 'PONDERATION' Then AnWeight := MaxI(0, MinI(2, N))
  Else If K = 'TEMPS' Then AnTime := MaxI(0, MinI(2, N))
  Else If K = 'HISTORIQUE' Then HistSel := MaxI(0, MinI(2, N))
  Else If K = 'UNITE' Then UnitSel := MaxI(0, MinI(2, N))
  Else If K = 'SOURCE' Then LiveSrc := MaxI(0, MinI(1, N))
  Else If K = 'CRETEVRAIE' Then AnTpOn := N <> 0;
End;

Procedure LoadIni;
Var H, N, K : LongInt; B : Array[0..1023] Of Byte; L : String; E : LongInt;
Begin
  H := OpenRead(ExeDir + 'DBMETER.INI');
  If H = 0 Then H := OpenRead('C:\DBMETER.INI');
  If H = 0 Then Exit;
  N := 0;
  If DosRead(H, LongInt(@B), 1000, LongInt(@N)) <> 0 Then N := 0;
  Dummy := DosClose(H);
  L := '';
  For K := 0 To N Do
  Begin
    If (K = N) Or (B[K] = 13) Or (B[K] = 10) Then
    Begin
      E := Pos('=', L);
      If E > 0 Then IniSet(UpStr(Copy(L, 1, E - 1)), Copy(L, E + 1, 255));
      L := '';
    End
    Else If Length(L) < 200 Then L := L + Chr(B[K]);
  End;
End;

{ ==================================================================== }
{ Sources : mesure en direct, signal d'essai, fichier                    }
{ ==================================================================== }

Var
  RecBuf, RecBytes, RecDone, GenLast, WTid, Timer1, LiveT0 : LongInt;
  DlgKind, DlgFrame, DlgClient, DlgH : LongInt;   { boite ouverte : 1 fichier, 2 etalonnage, 3 calculateur }
  PkT, RmsT : TChD;

Procedure TimerOff;
Begin
  If Timer1 <> 0 Then Dummy := WinStopTimer(Hab, Client, 1);
  Timer1 := 0;
End;

Procedure TimerOn;
Begin
  If Timer1 = 0 Then Timer1 := WinStartTimer(Hab, Client, 1, 50);
  If Timer1 = 0 Then Timer1 := 1;
End;

Function ShowMsg(Text, Cap : String; Fl : LongInt) : LongInt;
Begin
  TimerOff;
  ShowMsg := WinMessageBox(HWND_DESKTOP, FrameW, Z(Text), Z2(Cap), 0, Fl Or MB_MOVEABLE);
  TimerOn;
End;

{ textes de plus de 255 caracteres : cumules par LAdd }
Var
  LBuf : Array[0..4095] Of Byte;
  LLen : LongInt;

Procedure LClr;
Begin
  LLen := 0;
  LBuf[0] := 0;
End;

Procedure LAdd(S : String);
Var K : LongInt;
Begin
  For K := 1 To Length(S) Do
    If LLen < 4094 Then
    Begin
      LBuf[LLen] := Ord(S[K]);
      Inc(LLen);
    End;
  LBuf[LLen] := 0;
End;

Function LMsgBox(Cap : String; Fl : LongInt) : LongInt;
Begin
  TimerOff;
  LMsgBox := WinMessageBox(HWND_DESKTOP, FrameW, LongInt(@LBuf), Z2(Cap), 0, Fl Or MB_MOVEABLE);
  TimerOn;
End;

Procedure Redraw;
Begin
  If Client <> 0 Then Dummy := WinInvalidateRect(Client, 0, 0);
End;

Procedure SetStatus(S : String);
Begin
  StatusS := S;
End;

Procedure ResetMeters;
Begin
  MetBar[0] := -200; MetBar[1] := -200; MetHold[0] := -200; MetHold[1] := -200;
  HoldT[0] := 0; HoldT[1] := 0;
  ClipLamp := 0; LastClip := 0;
End;

Procedure StopSource;
Begin
  If Mode = MODE_LIVE Then Dummy := MdmStop;
  If (Mode = MODE_LIVE) Or (Mode = MODE_GEN) Then Mode := MODE_STOP;
End;

Function MdmErrText(R : LongInt) : String;
Begin
  FillChar(TxtBuf, 256, 0);
  Dummy := MciGetErrorString(R, LongInt(@TxtBuf), 200);
  MdmErrText := GetZ(LongInt(@TxtBuf));
End;

Procedure StartLive;
Var R : LongInt;
Begin
  If WRun <> 0 Then
  Begin
    SetStatus('Une analyse de fichier est en cours (' + #144 + 'chap : annuler).');
    Redraw;
    Exit;
  End;
  StopSource;
  ResetMeters;
  LiveErr := '';
  CardCaps := MdmAudioInfo(LongInt(@TxtBuf), 200);
  CardName := GetZ(LongInt(@TxtBuf));
  If CardCaps = 0 Then
  Begin
    Mode := MODE_STOP;
    SetStatus('Aucune carte son : la mesure en direct est impossible (les fichiers restent analysables).');
    Redraw;
    Exit;
  End;
  If (CardCaps And 2) = 0 Then
  Begin
    Mode := MODE_STOP;
    SetStatus('Cette carte son ne sait pas enregistrer : mesure en direct impossible.');
    Redraw;
    Exit;
  End;
  If RecBuf = 0 Then
  Begin
    RecBytes := LIVERATE * 4 * RECSECS;
    If DosAllocMem(LongInt(@RecBuf), RecBytes, $13) <> 0 Then RecBuf := 0;
    If RecBuf = 0 Then
    Begin
      SetStatus('M'#130'moire insuffisante pour l''enregistrement.');
      Redraw;
      Exit;
    End;
  End;
  InputSel := MdmInput(LiveSrc);
  AnReset(LIVERATE, 2, True);
  R := MdmRecord(RecBuf, RecBytes, LIVERATE, 16, 2);
  If R <> 0 Then
  Begin
    Mode := MODE_STOP;
    SetStatus('Enregistrement impossible : ' + MdmErrText(R));
    Redraw;
    Exit;
  End;
  RecDone := 0; LiveT0 := Ticks;
  Mode := MODE_LIVE;
  If InputSel < 0 Then
    SetStatus('Mesure en direct. (La carte ne permet pas de choisir l''entr'#130'e : celle du pilote est utilis'#130'e.)')
  Else SetStatus('Mesure en direct : ' + SrcName + '. F5 : arr'#136'ter.');
  Redraw;
End;

{ nouveaux echantillons enregistres -> moteur }
Procedure LiveTick;
Var P, St, N, K, I, V : LongInt; Pb : PBytes;
Begin
  P := MdmPosition;
  St := MdmState;
  If (P < 0) Or (St <> 2) Then
  Begin
    { tampon plein ou arret par le pilote : on relance }
    RecDone := 0;
    If MdmRecord(RecBuf, RecBytes, LIVERATE, 16, 2) <> 0 Then
    Begin
      Mode := MODE_STOP;
      SetStatus('La carte son a arr'#136't'#130' l''enregistrement.');
      Redraw;
    End;
    Exit;
  End;
  P := P - P Mod 4;
  If P < RecDone Then RecDone := 0;
  { retard de plus d'une seconde (boite de message...) : on saute }
  If P - RecDone > LIVERATE * 4 Then RecDone := P - (LIVERATE Div 10) * 4;
  Pb := Pointer(RecBuf);
  While RecDone < P Do
  Begin
    N := MinI((P - RecDone) Div 4, SBMAX);
    K := RecDone;
    For I := 0 To N * 2 - 1 Do
    Begin
      V := Pb^[K] Or (Pb^[K + 1] Shl 8);
      If V >= 32768 Then V := V - 65536;
      SBuf^[I] := V * (1.0 / 32768.0);
      K := K + 2;
    End;
    AnFrames(N);
    RecDone := RecDone + N * 4;
  End;
  { rien recu apres 3 s : la carte (ou son pilote) n'enregistre pas vraiment }
  If (AnN < 1) And (Ticks - LiveT0 > 60) Then LiveErr := 'Aucun '#130'chantillon re'#135'u de la carte son.'
  Else LiveErr := '';
  { pres de la fin du tampon : nouvel enregistrement }
  If P >= RecBytes - LIVERATE * 4 * 2 Then
  Begin
    Dummy := MdmStop;
    RecDone := 0;
    If MdmRecord(RecBuf, RecBytes, LIVERATE, 16, 2) <> 0 Then
    Begin
      Mode := MODE_STOP;
      SetStatus('La carte son a arr'#136't'#130' l''enregistrement.');
      Redraw;
    End;
  End;
End;

Procedure StartGen(K : LongInt);
Begin
  If WRun <> 0 Then
  Begin
    SetStatus('Une analyse de fichier est en cours (' + #144 + 'chap : annuler).');
    Redraw;
    Exit;
  End;
  StopSource;
  ResetMeters;
  GenSel := K;
  GenInit(K);
  AnReset(GENRATE, 2, True);
  GenLast := GetTickCount;
  Mode := MODE_GEN;
  SetStatus('Signal d''essai : ' + GenName[K] + '. F5 : arr'#136'ter.');
  Redraw;
End;

Procedure GenTick;
Var Now, Ms, N, M : LongInt;
Begin
  Now := GetTickCount;
  Ms := Now - GenLast;
  GenLast := Now;
  If (Ms < 0) Or (Ms > 200) Then Ms := 50;
  N := Ms * (GENRATE Div 1000);
  While N > 0 Do
  Begin
    M := MinI(N, SBMAX);
    GenFill(M);
    AnFrames(M);
    N := N - M;
  End;
End;

Procedure StartFile(P : String);
Begin
  If WRun <> 0 Then
  Begin
    SetStatus('Une analyse est d'#130'j'#133' en cours.');
    Redraw;
    Exit;
  End;
  StopSource;
  ResetMeters;
  FileName := P;
  WPath := P;
  Mode := MODE_FILE;
  FileOk := False;
  WErr := ''; WFmt := ''; WNote := ''; WRate := 0; WCh := 0; WFrames := 0; WTotal := 0; WPos := 0; WSize := 0;
  AnReset(44100, 2, False);
  WStop := 0; WDone := 0; WRun := 1; WThreaded := True;
  SetStatus('Analyse de ' + BaseName(P) + '...');
  If DosCreateThread(LongInt(@WTid), LongInt(@Worker), 0, 0, 262144) <> 0 Then
  Begin
    WRun := 0;
    SetStatus('Impossible de cr'#130'er le fil d''analyse.');
  End;
  Redraw;
End;

{ fin du fil d'analyse }
Procedure FileFinished;
Var S : String;
Begin
  FileOk := WErr = '';
  If FileOk Then
  Begin
    S := 'Analyse termin'#130'e : ' + BaseName(FileName) + ', Leq ' + WName + ' ' + FmtDb(AnLeqDb, 1, -120) +
         ' dBFS, int'#130'gr'#130'e ' + FmtDb(AnIntegrated, 1, -70) + ' LUFS.';
    If WNote <> '' Then S := WNote;
    SetStatus(S);
  End
  Else If WErr = 'Analyse annul'#130'e.' Then SetStatus('Analyse annul'#130'e (r'#130'sultats partiels).')
  Else
  Begin
    SetStatus(WErr);
    Redraw;
    If WFrames < 1 Then
    Begin
      Mode := MODE_STOP;
      Dummy := ShowMsg(BaseName(FileName) + ' : ' + WErr, 'Compteur de d'#130'cibels', MB_OK Or MB_WARNING);
    End;
  End;
  Redraw;
End;

{ ==================================================================== }
{ Minuterie                                                             }
{ ==================================================================== }

Function CanDraw : Boolean;
Var Cap : LongInt;
Begin
  CanDraw := False;
  Cap := WinQueryCapture(HWND_DESKTOP);
  { un menu ouvert a la capture de la souris ; WM_MENUEND peut manquer }
  If (MenuUp <> 0) And (Cap = 0) Then
  Begin
    Inc(MenuStale);
    If MenuStale > 5 Then MenuUp := 0;
  End
  Else MenuStale := 0;
  If (MenuUp <> 0) Or ((Cap <> 0) And (Cap <> Client)) Or (WinQueryActiveWindow(HWND_DESKTOP) <> FrameW) Then
  Begin
    WasActive := 0;
    Exit;
  End;
  If WasActive = 0 Then
  Begin
    { retour au premier plan : tout est redessine par WM_PAINT }
    WasActive := 1;
    Redraw;
    Exit;
  End;
  CanDraw := True;
End;

Var
  CalibLast : String;

Procedure CalibLine; Forward;

Procedure Tick;
Var C, Cc : LongInt; Hp : LongInt; Busy : Boolean;
Begin
  Inc(Ticks);
  If Mode = MODE_LIVE Then LiveTick
  Else If Mode = MODE_GEN Then GenTick;
  If WDone <> 0 Then
  Begin
    WDone := 0;
    FileFinished;
  End;
  { vu-metres }
  If (Mode = MODE_LIVE) Or (Mode = MODE_GEN) Then
  Begin
    AnTakeTick(PkT, RmsT);
    For C := 0 To 1 Do
    Begin
      If AnCh > 1 Then Cc := C Else Cc := 0;
      MetBar[C] := AnChRmsDb(Cc);
      If PkT[Cc] >= MetHold[C] Then
      Begin
        MetHold[C] := PkT[Cc]; HoldT[C] := 40;
      End
      Else If HoldT[C] > 0 Then Dec(HoldT[C])
      Else MetHold[C] := MetHold[C] - 1.0;
    End;
    If AnClip > LastClip Then ClipLamp := 40
    Else If ClipLamp > 0 Then Dec(ClipLamp);
    LastClip := AnClip;
  End
  Else If Mode = MODE_FILE Then
  Begin
    For C := 0 To 1 Do
    Begin
      If AnCh > 1 Then Cc := C Else Cc := 0;
      MetBar[C] := AnRmsDb(Cc);
      MetHold[C] := AnPeakDb(Cc);
    End;
    If AnClip > 0 Then ClipLamp := 1 Else ClipLamp := 0;
  End;
  If (DlgKind = 2) And ((Ticks Mod 5) = 0) Then CalibLine;
  Busy := (Mode = MODE_LIVE) Or (Mode = MODE_GEN) Or (WRun <> 0);
  If Not Busy Then
  Begin
    { rien ne bouge : un seul dessin apres un retour au premier plan }
    Dummy := Ord(CanDraw);
    Exit;
  End;
  If Not CanDraw Then Exit;
  { pendant l'analyse d'un fichier, le dessin laisse le processeur au fil }
  If (WRun <> 0) And ((Ticks And 3) <> 0) Then Exit;
  Hp := WinGetPS(Client);
  DrawLcd; Blit(Hp, 258, 40, 632, 118);
  DrawMeters; Blit(Hp, 258, 118, 632, 160);
  If ((Ticks And 1) = 0) Or (WRun <> 0) Then
  Begin
    DrawMeasures; Blit(Hp, 258, 158, 632, 296);
    DrawGraph; Blit(Hp, 258, 296, 632, 401);
    DrawSource; Blit(Hp, 258, 0, 632, 40);
  End;
  If (NearRow <> LastRow) Or (MarkY <> LastMark) Then
  Begin
    DrawTable; Blit(Hp, 0, 0, 258, 401);
  End;
  If (WRun <> 0) Or ((Ticks Mod 10) = 0) Then
  Begin
    DrawStatus; Blit(Hp, 0, 401, 632, 420);
  End;
  Dummy := WinReleasePS(Hp);
End;

{ ==================================================================== }
{ Boites de dialogue                                                    }
{ ==================================================================== }

Const
  CM_GEN0 = 410;                   { 410 .. 416 : signaux d'essai }

Var
  DlgSave : LongInt;
  DlgDir, DlgResult, KMsg : String;
  DlgEntry, DlgList, DlgN : LongInt;
  DlgItem : Array[0..299] Of String[64];
  CalcRes : Array[0..6] Of String;
  CalcLock : Boolean;

Function MkCtl(Par, Cls : LongInt; T : String; Style, X, Y, W, H, Id : LongInt) : LongInt;
Begin
  MkCtl := WinCreateWindow(Par, Cls, Z(T), WS_VISIBLE Or Style, X, Y, W, H, Par, HWND_BOTTOM, Id, 0, 0);
End;

{ fenetre de dialogue centree ; rend la hauteur de la zone cliente }
Function MkDlg(Cls, Title : String; W, H : LongInt) : Boolean;
Var Fl, Scw, Sch : LongInt; Rc : Array[0..3] Of LongInt;
Begin
  MkDlg := False;
  Fl := FCF_TITLEBAR Or FCF_SYSMENU Or FCF_DLGBORDER;
  DlgClient := 0;
  DlgFrame := WinCreateStdWindow(HWND_DESKTOP, 0, LongInt(@Fl), Z(Cls), Z2(Title), 0, 0, 0, LongInt(@DlgClient));
  If (DlgFrame = 0) Or (DlgClient = 0) Then
  Begin
    DlgFrame := 0;
    Exit;
  End;
  Scw := WinQuerySysValue(HWND_DESKTOP, SV_CXSCREEN); Sch := WinQuerySysValue(HWND_DESKTOP, SV_CYSCREEN);
  Dummy := WinSetWindowPos(DlgFrame, HWND_TOP, MaxI(0, (Scw - W) Div 2), MaxI(0, (Sch - H) Div 2), W, H,
                           SWP_SIZE Or SWP_MOVE Or SWP_ZORDER Or SWP_SHOW Or SWP_ACTIVATE);
  Dummy := WinQueryWindowRect(DlgClient, LongInt(@Rc));
  DlgH := Rc[3];
  MkDlg := True;
End;

Procedure DlgClose;
Begin
  If DlgFrame = 0 Then Exit;
  Dummy := WinEnableWindow(FrameW, 1);
  Dummy := WinSetFocus(HWND_DESKTOP, Client);
  Dummy := WinDestroyWindow(DlgFrame);
  DlgFrame := 0; DlgKind := 0;
  Redraw;
End;

{ texte dans une boite (Yt : haut de la ligne, compte depuis le haut) }
Procedure DTxt(Hp, X, Yt : LongInt; S : String; Fg : LongInt);
Var Rc : Array[0..3] Of LongInt;
Begin
  PutZ(LongInt(@TxtBuf), S);
  Rc[0] := X; Rc[1] := DlgH - Yt - 16; Rc[2] := X + Length(S) * 8 + 8; Rc[3] := DlgH - Yt;
  Dummy := WinDrawText(Hp, Length(S), LongInt(@TxtBuf), LongInt(@Rc), Fg, CLR_PALEGRAY, 0);
End;

Procedure DClr(Hp, X1, Yt, X2, Hh : LongInt);
Var Rc : Array[0..3] Of LongInt;
Begin
  Rc[0] := X1; Rc[1] := DlgH - Yt - Hh; Rc[2] := X2; Rc[3] := DlgH - Yt;
  Dummy := WinFillRect(Hp, LongInt(@Rc), CLR_PALEGRAY);
End;

Function EntryText(Id : LongInt) : String;
Begin
  FillChar(TxtBuf, 256, 0);
  Dummy := WinQueryWindowText(WinWindowFromID(DlgClient, Id), 200, LongInt(@TxtBuf));
  EntryText := GetZ(LongInt(@TxtBuf));
End;

Procedure SetEntry(Id : LongInt; S : String);
Begin
  Dummy := WinSetWindowText(WinWindowFromID(DlgClient, Id), Z(S));
End;

{ --- Ouvrir un fichier son / Enregistrer le rapport --- }

Function AudioExt(S : String) : Boolean;
Var E : String;
Begin
  E := ExtOf(S);
  AudioExt := (E = 'WAV') Or (E = 'MP3') Or (E = 'MP2') Or (E = 'FLA') Or (E = 'FLAC') Or (E = 'AIF') Or
              (E = 'AIFF') Or (E = 'AIFC') Or (E = 'AFC') Or (E = 'AU') Or (E = 'SND') Or (E = 'VOC') Or
              (E = 'RAW') Or (E = 'PCM') Or (E = 'OGG') Or (E = 'OGA') Or (E = 'OPUS') Or (E = 'M4A') Or
              (E = 'AAC') Or (E = 'WMA');
End;

Procedure DlgFill;
Var H, N, Rc, A, K, D, L : LongInt; S : String; Fbuf : Array[0..299] Of Byte; Ok : Boolean;
Begin
  Dummy := WinSendMsg(DlgList, LM_DELETEALL, 0, 0);
  DlgN := 0;
  D := 0; L := 0;
  Dummy := DosQueryCurrentDisk(LongInt(@D), LongInt(@L));
  For K := 0 To 25 Do
    If ((L And (1 Shl K)) <> 0) And (DlgN < 300) Then
    Begin
      DlgItem[DlgN] := '<' + Chr(65 + K) + ':>';
      Inc(DlgN);
    End;
  For Rc := 0 To 1 Do
  Begin
    H := -1; N := 1;
    If DosFindFirst(Z(DlgDir + '*.*'), LongInt(@H), $37, LongInt(@Fbuf), 300, LongInt(@N), 1) = 0 Then
    Begin
      Repeat
        A := RdL(LongInt(@Fbuf) + 24);
        S := '';
        For K := 0 To Fbuf[28] - 1 Do S := S + Chr(Fbuf[29 + K]);
        If (S <> '.') And (DlgN < 300) And (Length(S) <= 64) Then
        Begin
          If (Rc = 0) And ((A And $10) <> 0) Then
          Begin
            DlgItem[DlgN] := '[' + S + ']';
            Inc(DlgN);
          End
          Else If (Rc = 1) And ((A And $10) = 0) Then
          Begin
            If DlgSave <> 0 Then Ok := ExtOf(S) = 'TXT' Else Ok := AudioExt(S);
            If Ok Then
            Begin
              DlgItem[DlgN] := S;
              Inc(DlgN);
            End;
          End;
        End;
        N := 1;
      Until DosFindNext(H, LongInt(@Fbuf), 300, LongInt(@N)) <> 0;
      Dummy := DosFindClose(H);
    End;
  End;
  For K := 0 To DlgN - 1 Do Dummy := WinSendMsg(DlgList, LM_INSERTITEM, -1, Z(DlgItem[K]));
  Dummy := WinInvalidateRect(DlgClient, 0, 0);
End;

Procedure DlgAccept;
Var S : String;
Begin
  FillChar(TxtBuf, 256, 0);
  Dummy := WinQueryWindowText(DlgEntry, 200, LongInt(@TxtBuf));
  S := GetZ(LongInt(@TxtBuf));
  While (S <> '') And (S[1] = ' ') Do Delete(S, 1, 1);
  While (S <> '') And (S[Length(S)] = ' ') Do Delete(S, Length(S), 1);
  If S = '' Then Exit;
  If (Pos(':', S) = 0) And (Copy(S, 1, 1) <> '\') Then S := DlgDir + S;
  If (DlgSave <> 0) And (Pos('.', BaseName(S)) = 0) Then S := S + '.TXT';
  DlgResult := S;
  Dummy := WinPostMsg(Client, WM_FILEDONE, DlgSave, 0);
  DlgClose;
End;

Procedure DlgPick(Enter : Boolean);
Var I : LongInt; S : String;
Begin
  I := WinSendMsg(DlgList, LM_QUERYSELECTION, -1, 0);
  If (I < 0) Or (I >= DlgN) Then Exit;
  S := DlgItem[I];
  If S[1] = '<' Then
  Begin
    If Enter Then
    Begin
      DlgDir := Copy(S, 2, 2) + '\';
      DlgFill;
    End;
  End
  Else If S[1] = '[' Then
  Begin
    If Enter Then
    Begin
      S := Copy(S, 2, Length(S) - 2);
      If S = '..' Then
      Begin
        Delete(DlgDir, Length(DlgDir), 1);
        While (Length(DlgDir) > 0) And (DlgDir[Length(DlgDir)] <> '\') Do Delete(DlgDir, Length(DlgDir), 1);
      End
      Else DlgDir := DlgDir + S + '\';
      DlgFill;
    End;
  End
  Else
  Begin
    Dummy := WinSetWindowText(DlgEntry, Z(S));
    If Enter Then DlgAccept;
  End;
End;

Function FileProc(H, Msg, Mp1, Mp2 : LongInt) : LongInt;
Var Rc : Array[0..3] Of LongInt; Hp, K : LongInt; S : String;
Begin
  FileProc := 0;
  Case Msg Of
    WM_PAINT :
      Begin
        Hp := WinBeginPaint(H, 0, 0);
        Dummy := WinQueryWindowRect(H, LongInt(@Rc));
        Dummy := WinFillRect(Hp, LongInt(@Rc), CLR_PALEGRAY);
        DlgH := Rc[3];
        DTxt(Hp, 12, 6, 'Nom du fichier :', CLR_BLACK);
        S := 'R'#130'pertoire : ' + DlgDir;
        DTxt(Hp, 12, 56, Cut(S, 42), CLR_DARKBLUE);
        Dummy := WinEndPaint(Hp);
      End;
    WM_COMMAND :
      If Lo16(Mp1) = ID_DLGOK Then DlgAccept Else DlgClose;
    WM_CONTROL :
      If Lo16(Mp1) = ID_DLGLIST Then
      Begin
        If Hi16(Mp1) = LN_ENTER Then DlgPick(True)
        Else If Hi16(Mp1) = LN_SELECT Then DlgPick(False);
      End;
    WM_CHAR :
      If ((Lo16(Mp1) And KC_KEYUP) = 0) And ((Lo16(Mp1) And KC_VIRTUALKEY) <> 0) Then
      Begin
        K := Hi16(Mp2);
        If (K = VK_NEWLINE) Or (K = VK_ENTER) Then DlgAccept
        Else If K = VK_ESC Then DlgClose
        Else FileProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
      End
      Else FileProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
    WM_CLOSE : DlgClose;
  Else
    FileProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
  End;
End;

Procedure FileDialog(Save : Boolean);
Var W, Hh, Hw, K : LongInt; T : String;
Begin
  If DlgFrame <> 0 Then Exit;
  If Save Then DlgSave := 1 Else DlgSave := 0;
  If Save Then
  Begin
    T := 'Enregistrer le rapport';
    DlgDir := 'C:\';
  End
  Else
  Begin
    T := 'Ouvrir un fichier son';
    If FileName <> '' Then DlgDir := DirName(FileName);
    If DlgDir = '' Then DlgDir := 'C:\';
  End;
  W := 380; Hh := 320;
  If Not MkDlg('DBMETERF', T, W, Hh) Then Exit;
  DlgKind := 1;
  Hh := DlgH;
  DlgEntry := MkCtl(DlgClient, WC_ENTRYFIELD, '', WS_TABSTOP Or ES_AUTOSCROLL Or ES_MARGIN, 12, Hh - 50, W - 34, 22,
                    ID_DLGENTRY);
  If Save Then
  Begin
    K := Length(BaseName(FileName));
    If FileName <> '' Then T := Copy(BaseName(FileName), 1, MaxI(1, Pos('.', BaseName(FileName)) - 1)) + '.TXT'
    Else T := 'DBMETER.TXT';
    If K = 0 Then T := 'DBMETER.TXT';
    Dummy := WinSetWindowText(DlgEntry, Z(T));
    Dummy := WinSendMsg(DlgEntry, EM_SETSEL, Length(T) Shl 16, 0);
  End;
  DlgList := MkCtl(DlgClient, WC_LISTBOX, '', WS_TABSTOP, 12, 44, W - 34, Hh - 126, ID_DLGLIST);
  Hw := MkCtl(DlgClient, WC_BUTTON, 'OK', WS_TABSTOP Or BS_DEFAULT, 12, 8, 90, 26, ID_DLGOK);
  Hw := MkCtl(DlgClient, WC_BUTTON, 'Annuler', WS_TABSTOP, 112, 8, 100, 26, ID_DLGCANCEL);
  DlgFill;
  Dummy := WinEnableWindow(FrameW, 0);
  Dummy := WinSetFocus(HWND_DESKTOP, DlgEntry);
End;

{ --- Calculateur de decibels --- }

Const
  { haut de chaque bloc (depuis le haut de la zone cliente) }
  CTop : Array[0..6] Of LongInt = (8, 74, 116, 158, 200, 242, 284);
  CLab : Array[0..6] Of String[40] = (
    'Amplitude 16 bits (0 '#133' 32 768) :',
    'Niveau en dBFS :',
    'Niveau en dB SPL :',
    'Pression acoustique (Pa) :',
    'Rapport (sans unit'#130') :',
    'Niveau en dB :',
    'Addition de deux niveaux (dB) :');
  CIds : Array[0..6] Of LongInt = (ID_CAMP, ID_CDBFS, ID_CSPL, ID_CPA, ID_CRAT, ID_CDB, ID_CL1);

Procedure CalcOne(K : LongInt);
Var V, V2, A : Double; S : String;
Begin
  S := '';
  Case K Of
    0 :
      If ParseNum(EntryText(ID_CAMP), V) And (V >= 0) And (V <= 32768.0) Then
      Begin
        If V = 0 Then S := '= -inf dBFS (silence)'
        Else S := '= ' + FmtR(AmpDbfs(V), 2) + ' dBFS (' + FmtR(V / 327.68, 2) + ' % de la pleine '#130'chelle)';
        If Not CalcLock Then
          Dummy := WinSendMsg(WinWindowFromID(DlgClient, ID_CSB), SBM_SETPOS, RoundS(V / 2.0), 0);
      End
      Else S := 'Entrez une amplitude de 0 '#133' 32 768.';
    1 :
      If ParseNum(EntryText(ID_CDBFS), V) And (V < 200.0) Then
      Begin
        A := DbfsAmp(V);
        S := '= amplitude ' + FmtG(A) + ' sur 32 768';
        If V > 0 Then S := S + ' (au-dessus de la pleine '#130'chelle)';
      End
      Else S := 'Entrez un niveau en dBFS (0 = pleine '#130'chelle).';
    2 :
      If ParseNum(EntryText(ID_CSPL), V) And (V > -100.0) And (V < 300.0) Then
        S := '= ' + FmtPa(SplPa(V)) + ' (r'#130'f'#130'rence 20 '#230'Pa)'
      Else S := 'Entrez un niveau en dB SPL.';
    3 :
      If ParseNum(EntryText(ID_CPA), V) And (V > 0) Then S := '= ' + FmtR(PaSpl(V), 2) + ' dB SPL'
      Else S := 'Entrez une pression positive en pascals.';
    4 :
      If ParseNum(EntryText(ID_CRAT), V) And (V > 0) Then
        S := '= ' + FmtR(DbPow(V), 2) + ' dB en puissance, ' + FmtR(DbAmp(V), 2) + ' dB en tension'
      Else S := 'Entrez un rapport positif.';
    5 :
      If ParseNum(EntryText(ID_CDB), V) And (V > -300.0) And (V < 300.0) Then
        S := '= ' + FmtG(UnDbPow(V)) + ' (puissance), ' + FmtG(UnDbAmp(V)) + ' (tension)'
      Else S := 'Entrez un nombre de dB.';
  Else
    If ParseNum(EntryText(ID_CL1), V) And ParseNum(EntryText(ID_CL2), V2) And (Abs(V) < 300.0) And
       (Abs(V2) < 300.0) Then
      S := '= ' + FmtR(AddLev(V, V2), 2) + ' dB (sources non corr'#130'l'#130'es)'
    Else S := 'Entrez deux niveaux en dB.';
  End;
  CalcRes[K] := S;
End;

Procedure CalcPaintRes(Hp, K : LongInt);
Var Y : LongInt;
Begin
  Y := CTop[K] + 24;
  If K = 0 Then Y := CTop[K] + 44;
  DClr(Hp, 20, Y, 432, 16);
  DTxt(Hp, 24, Y, Cut(CalcRes[K], 50), CLR_DARKBLUE);
End;

Procedure CalcUpdate(K : LongInt);
Var Hp : LongInt;
Begin
  CalcOne(K);
  Hp := WinGetPS(DlgClient);
  CalcPaintRes(Hp, K);
  Dummy := WinReleasePS(Hp);
End;

Function CalcProc(H, Msg, Mp1, Mp2 : LongInt) : LongInt;
Var Rc : Array[0..3] Of LongInt; Hp, K, Id, P : LongInt;
Begin
  CalcProc := 0;
  Case Msg Of
    WM_PAINT :
      Begin
        Hp := WinBeginPaint(H, 0, 0);
        Dummy := WinQueryWindowRect(H, LongInt(@Rc));
        Dummy := WinFillRect(Hp, LongInt(@Rc), CLR_PALEGRAY);
        DlgH := Rc[3];
        For K := 0 To 6 Do
        Begin
          DTxt(Hp, 12, CTop[K] + 3, CLab[K], CLR_BLACK);
          CalcPaintRes(Hp, K);
        End;
        DTxt(Hp, 344, CTop[6] + 3, '+', CLR_BLACK);
        Dummy := WinEndPaint(Hp);
      End;
    WM_CONTROL :
      If Hi16(Mp1) = EN_CHANGE Then
      Begin
        Id := Lo16(Mp1);
        For K := 0 To 6 Do
          If (CIds[K] = Id) Or ((K = 6) And (Id = ID_CL2)) Then CalcUpdate(K);
      End;
    WM_HSCROLL :
      Begin
        P := WinSendMsg(WinWindowFromID(H, ID_CSB), SBM_QUERYPOS, 0, 0);
        Case Hi16(Mp2) Of
          SB_LINEUP : P := P - 1;
          SB_LINEDOWN : P := P + 1;
          SB_PAGEUP : P := P - 512;
          SB_PAGEDOWN : P := P + 512;
          SB_SLIDERTRACK, SB_SLIDERPOSITION : P := S16(Mp2);
        End;
        P := MaxI(0, MinI(16384, P));
        Dummy := WinSendMsg(WinWindowFromID(H, ID_CSB), SBM_SETPOS, P, 0);
        CalcLock := True;
        SetEntry(ID_CAMP, IStr(P * 2));
        CalcLock := False;
        CalcUpdate(0);
      End;
    WM_COMMAND :
      DlgClose;
    WM_CHAR :
      If ((Lo16(Mp1) And KC_KEYUP) = 0) And ((Lo16(Mp1) And KC_VIRTUALKEY) <> 0) And (Hi16(Mp2) = VK_ESC) Then
        DlgClose
      Else CalcProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
    WM_CLOSE : DlgClose;
  Else
    CalcProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
  End;
End;

Procedure CalcDialog;
Var K, Hw, W : LongInt;
Begin
  If DlgFrame <> 0 Then Exit;
  W := 452;
  If Not MkDlg('DBMETERC', 'Calculateur de d'#130'cibels', W, 400) Then Exit;
  DlgKind := 3;
  For K := 0 To 5 Do
    Hw := MkCtl(DlgClient, WC_ENTRYFIELD, '', WS_TABSTOP Or ES_AUTOSCROLL Or ES_MARGIN, 300, DlgH - CTop[K] - 22,
                130, 22, CIds[K]);
  Hw := MkCtl(DlgClient, WC_ENTRYFIELD, '', WS_TABSTOP Or ES_AUTOSCROLL Or ES_MARGIN, 276, DlgH - CTop[6] - 22,
              60, 22, ID_CL1);
  Hw := MkCtl(DlgClient, WC_ENTRYFIELD, '', WS_TABSTOP Or ES_AUTOSCROLL Or ES_MARGIN, 362, DlgH - CTop[6] - 22,
              68, 22, ID_CL2);
  Hw := MkCtl(DlgClient, WC_SCROLLBAR, '', 0, 12, DlgH - CTop[0] - 42, 418, 16, ID_CSB);
  Dummy := WinSendMsg(Hw, SBM_SETSCROLLBAR, 4096, 16384 Shl 16);
  Hw := MkCtl(DlgClient, WC_BUTTON, 'Fermer', WS_TABSTOP Or BS_DEFAULT, 12, 8, 100, 26, ID_CCLOSE);
  For K := 0 To 6 Do CalcRes[K] := '';
  SetEntry(ID_CAMP, '8192'); SetEntry(ID_CDBFS, '-12'); SetEntry(ID_CSPL, '94'); SetEntry(ID_CPA, '1');
  SetEntry(ID_CRAT, '2'); SetEntry(ID_CDB, '3'); SetEntry(ID_CL1, '60'); SetEntry(ID_CL2, '60');
  For K := 0 To 6 Do CalcOne(K);
  Dummy := WinEnableWindow(FrameW, 0);
  Dummy := WinSetFocus(HWND_DESKTOP, WinWindowFromID(DlgClient, ID_CAMP));
  Dummy := WinInvalidateRect(DlgClient, 0, 0);
End;

{ --- Etalonnage du micro --- }

Function CalibText : String;
Begin
  If (AnN < 1) Or (Mode = MODE_STOP) And (AnN < 1) Then CalibText := 'Aucune mesure en cours (le micro d'#130'marre).'
  Else If Silent Then CalibText := 'Mesure : silence (sous -120 dBFS).'
  Else If Mode = MODE_FILE Then
    CalibText := 'Fichier : Leq ' + WName + ' ' + FmtR(LevFs, 1) + ' dBFS = ' + FmtR(LevSpl, 1) + ' dB SPL'
  Else CalibText := 'Mesure : ' + FmtR(LevFs, 1) + ' dBFS (' + WName + ', ' + TName + ') = ' + FmtR(LevSpl, 1) +
                    ' dB SPL';
End;

Procedure CalibLine;
Var Hp : LongInt; S : String;
Begin
  If (DlgKind <> 2) Or (DlgFrame = 0) Then Exit;
  If WinQueryActiveWindow(HWND_DESKTOP) <> DlgFrame Then Exit;
  S := CalibText;
  Hp := WinGetPS(DlgClient);
  DClr(Hp, 8, 46, 440, 16);
  DTxt(Hp, 12, 46, S, CLR_DARKBLUE);
  DClr(Hp, 8, 176, 440, 16);
  DTxt(Hp, 12, 176, Cut(KMsg, 53), CLR_DARKRED);
  Dummy := WinReleasePS(Hp);
End;

Procedure CalibSet(V : Double);
Begin
  If V < 0 Then V := 0;
  If V > 250.0 Then V := 250.0;
  CalOfs := V;
  SetEntry(ID_KOFS, FmtR(CalOfs, 1));
  If SaveIni Then KMsg := 'D'#130'calage : ' + FmtR(CalOfs, 1) + ' dB (gard'#130' dans ' + IniPath + ').'
  Else KMsg := 'D'#130'calage : ' + FmtR(CalOfs, 1) + ' dB (DBMETER.INI non '#130'crit).';
  CalibLine;
End;

Procedure CalibCmd(Id : LongInt);
Var V : Double;
Begin
  Case Id Of
    ID_KAPPLY :
      If ParseNum(EntryText(ID_KOFS), V) And (V >= 0) And (V <= 250.0) Then CalibSet(V)
      Else KMsg := 'D'#130'calage invalide (0 '#133' 250 dB).';
    ID_KCAL, ID_K94 :
      Begin
        If Id = ID_K94 Then V := 94.0
        Else If Not ParseNum(EntryText(ID_KREF), V) Then V := -1000;
        If (V < 0) Or (V > 200.0) Then KMsg := 'Niveau de r'#130'f'#130'rence invalide.'
        Else If (AnN < 1) Or Silent Then KMsg := 'Il faut un son mesur'#130' (micro ou fichier).'
        Else CalibSet(V - LevFs);
      End;
    ID_KDEF : CalibSet(110.0);
  Else
    DlgClose;
    Exit;
  End;
  CalibLine;
End;

Function CalibProc(H, Msg, Mp1, Mp2 : LongInt) : LongInt;
Var Rc : Array[0..3] Of LongInt; Hp : LongInt;
Begin
  CalibProc := 0;
  Case Msg Of
    WM_PAINT :
      Begin
        Hp := WinBeginPaint(H, 0, 0);
        Dummy := WinQueryWindowRect(H, LongInt(@Rc));
        Dummy := WinFillRect(Hp, LongInt(@Rc), CLR_PALEGRAY);
        DlgH := Rc[3];
        DTxt(Hp, 12, 6, 'Un micro d''ordinateur n''est pas '#130'talonn'#130' : le niveau', CLR_BLACK);
        DTxt(Hp, 12, 22, 'en dB SPL est une estimation (dBFS + d'#130'calage).', CLR_BLACK);
        DTxt(Hp, 12, 46, CalibText, CLR_DARKBLUE);
        DTxt(Hp, 12, 75, 'D'#130'calage (dB) :', CLR_BLACK);
        DTxt(Hp, 12, 109, 'Le son actuel vaut (dB SPL) :', CLR_BLACK);
        DTxt(Hp, 12, 176, Cut(KMsg, 53), CLR_DARKRED);
        Dummy := WinEndPaint(Hp);
      End;
    WM_COMMAND : CalibCmd(Lo16(Mp1));
    WM_CHAR :
      If ((Lo16(Mp1) And KC_KEYUP) = 0) And ((Lo16(Mp1) And KC_VIRTUALKEY) <> 0) And (Hi16(Mp2) = VK_ESC) Then
        DlgClose
      Else CalibProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
    WM_CLOSE : DlgClose;
  Else
    CalibProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
  End;
End;

Procedure CalibDialog;
Var Hw : LongInt;
Begin
  If DlgFrame <> 0 Then Exit;
  If (Mode = MODE_STOP) And (AnN < 1) Then StartLive;
  If Not MkDlg('DBMETERK', #144'talonnage du micro', 452, 260) Then Exit;
  DlgKind := 2;
  KMsg := 'Calibreur : 94 dB SPL (1 kHz), pond'#130'ration Z ou A.';
  Hw := MkCtl(DlgClient, WC_ENTRYFIELD, FmtR(CalOfs, 1), WS_TABSTOP Or ES_AUTOSCROLL Or ES_MARGIN, 250,
              DlgH - 72 - 22, 80, 22, ID_KOFS);
  Hw := MkCtl(DlgClient, WC_BUTTON, 'Appliquer', WS_TABSTOP, 340, DlgH - 72 - 24, 96, 26, ID_KAPPLY);
  Hw := MkCtl(DlgClient, WC_ENTRYFIELD, '', WS_TABSTOP Or ES_AUTOSCROLL Or ES_MARGIN, 250, DlgH - 106 - 22, 80, 22,
              ID_KREF);
  Hw := MkCtl(DlgClient, WC_BUTTON, #144'talonner', WS_TABSTOP, 340, DlgH - 106 - 24, 96, 26, ID_KCAL);
  Hw := MkCtl(DlgClient, WC_BUTTON, 'Calibreur 94 dB', WS_TABSTOP, 12, DlgH - 140 - 26, 150, 26, ID_K94);
  Hw := MkCtl(DlgClient, WC_BUTTON, 'Par d'#130'faut (110 dB)', WS_TABSTOP, 170, DlgH - 140 - 26, 180, 26, ID_KDEF);
  Hw := MkCtl(DlgClient, WC_BUTTON, 'Fermer', WS_TABSTOP Or BS_DEFAULT, 12, 8, 100, 26, ID_KCLOSE);
  Dummy := WinEnableWindow(FrameW, 0);
  Dummy := WinSetFocus(HWND_DESKTOP, WinWindowFromID(DlgClient, ID_KREF));
End;

{ ==================================================================== }
{ Aide                                                                  }
{ ==================================================================== }

Procedure ShowHelp;
Begin
  LClr;
  LAdd('Le Compteur de d'#130'cibels mesure le niveau sonore du micro, de l''entr'#130'e ligne ou d''un fichier son, ');
  LAdd('et le situe dans le tableau des bruits de la vie courante (' #133 ' gauche).' + #10);
  LAdd('F5 : d'#130'marrer ou arr'#136'ter la mesure en direct ; menu Mesure : Microphone ou Entr'#130'e ligne.' + #10);
  LAdd('Ctrl+O : analyser un fichier (WAV, AIFF, AU, VOC, FLAC, MP3, RAW) ; '#144'chap annule l''analyse.' + #10);
  LAdd('L''afficheur montre le niveau pond'#130'r'#130' (A, C ou Z) et moyenn'#130' (Rapide, Lent, Impulsion) en dBFS, ');
  LAdd('en dB SPL estim'#130' ou en LUFS (menu Affichage). Vu-m'#138'tres : barre = RMS, trait blanc = cr'#136'te.' + #10);
  LAdd('Couleurs : vert sous 70 dB SPL (sans risque) ; jaune de 70 '#133' 84 dB (g'#136'ne, fatigue) ; orange de 85 ');
  LAdd(#133' 119 dB (risque pour l''ou'#139'e selon la dur'#130'e d''exposition) ; rouge '#133' partir de 120 dB ');
  LAdd('(danger imm'#130'diat, douleur vers 140 dB).' + #10);
  LAdd('Le niveau en dB SPL est une estimation : r'#130'glez-le par Outils -> '#144'talonnage du micro.' + #10);
  LAdd('Ctrl+R : cr'#136'tes '#133' z'#130'ro ; Ctrl+S : rapport ; F3 : quitter.');
  Dummy := LMsgBox('Aide - Compteur de d'#130'cibels', MB_OK Or MB_INFORMATION);
End;

Procedure ShowFormulas;
Begin
  LClr;
  LAdd('0 dBFS = pleine '#130'chelle (32 768 en 16 bits).' + #10);
  LAdd('Cr'#136'te = 20 log10(|x| max) ; RMS = 20 log10(racine(moyenne de x'#253'))' + #10);
  LAdd('Facteur de cr'#136'te = cr'#136'te - RMS (sinus : 3,01 dB).' + #10);
  LAdd('dB SPL = 20 log10(p / 20 '#230'Pa) ; ici : dBFS pond'#130'r'#130' + d'#130'calage d'''#130'talonnage (110 dB par d'#130'faut).' + #10);
  LAdd('Addition : 10 log10(10^(L1/10) + 10^(L2/10)) ; 60 + 60 dB = 63,01 dB.' + #10);
  LAdd('Rapport de puissance : 10 log10(P1/P2) ; de tension ou de pression : 20 log10(U1/U2).' + #10);
  LAdd('Pond'#130'rations A, C, Z : CEI 61672, 0 dB '#133' 1 kHz (A : -19,1 dB '#133' 100 Hz).' + #10);
  LAdd('Temps : Rapide 125 ms, Lent 1 s, Impulsion 35 ms (descente 1,5 s).' + #10);
  LAdd('Sonie : UIT-R BS.1770-4 / EBU R128 (pond'#130'ration K) ; momentan'#130'e 400 ms, court terme 3 s, ');
  LAdd('int'#130'gr'#130'e avec portes -70 LUFS et -10 LU ; plage LRA : EBU Tech 3342.' + #10);
  LAdd('Cr'#136'te vraie (dBTP) : sur'#130'chantillonnage x 4.');
  Dummy := LMsgBox('Formules', MB_OK Or MB_INFORMATION);
End;

Procedure ShowScale;
Var K : LongInt; S : String;
Begin
  LClr;
  For K := NLEV - 1 DownTo 0 Do
  Begin
    S := IStr(LevDb[K]);
    While Length(S) < 3 Do S := ' ' + S;
    LAdd(S + ' dB  ' + LevFull[K] + #10);
  End;
  LAdd('Vert < 70 dB, jaune 70-84, orange 85-119 (risque selon la dur'#130'e), rouge >= 120 dB SPL.');
  Dummy := LMsgBox(#144'chelle des d'#130'cibels', MB_OK Or MB_INFORMATION);
End;

Procedure ShowAbout;
Begin
  LClr;
  LAdd('Compteur de d'#130'cibels pour OS2-Zero' + #10);
  LAdd('Sylvain Maltais, 2026 - www.gladir.com/os2-0' + #10 + #10);
  LAdd('Niveau sonore en direct (MDM.DLL) ou d''un fichier son : dBFS, dB SPL estim'#130', pond'#130'rations A, C, Z, ');
  LAdd('sonie EBU R128 (LUFS, LRA), cr'#136'te vraie. D'#130'codeurs MP3 (MP3PLAY) et FLAC (ANYMP4) int'#130'gr'#130's.');
  Dummy := LMsgBox(#133' propos', MB_OK Or MB_INFORMATION);
End;

Procedure ShowCard;
Var C, I : LongInt; N : String;
Begin
  C := MdmAudioInfo(LongInt(@TxtBuf), 200);
  N := GetZ(LongInt(@TxtBuf));
  CardCaps := C; CardName := N;
  LClr;
  LAdd('Carte son : ' + N + #10);
  If C = 0 Then LAdd('Pas de mesure en direct possible ; les fichiers son restent analysables.')
  Else
  Begin
    If (C And 2) <> 0 Then LAdd('Enregistrement : oui' + #10) Else LAdd('Enregistrement : non' + #10);
    I := MdmInput(-1);
    If I < 0 Then LAdd('Choix de l''entr'#130'e : impossible avec ce pilote' + #10)
    Else If I = 1 Then LAdd('Entr'#130'e choisie : entr'#130'e ligne' + #10)
    Else LAdd('Entr'#130'e choisie : microphone' + #10);
    LAdd('Mesure en direct : 44 100 Hz, 16 bits, st'#130'r'#130'o, tampon de ' + IStr(RECSECS) + ' s.');
  End;
  Dummy := LMsgBox('Informations sur la carte son', MB_OK Or MB_INFORMATION);
End;

{ ==================================================================== }
{ Rapport                                                               }
{ ==================================================================== }

Function SaveReport(P : String) : Boolean;
Var H, R : LongInt; L : Double; S : String;
Begin
  SaveReport := False;
  H := OpenWrite(P);
  If H = 0 Then Exit;
  WLine(H, 'Compteur de d'#130'cibels (OS2-Zero) - rapport de mesure');
  WLine(H, '');
  Case Mode Of
    MODE_FILE :
      Begin
        WLine(H, 'Fichier        : ' + FileName);
        WLine(H, 'Format         : ' + WFmt);
        If WRate > 0 Then
          WLine(H, 'Son            : ' + IStrK(WRate) + ' Hz, ' + ChanName(WCh) + ', ' + FmtDur(WFrames / WRate));
        If WErr <> '' Then WLine(H, 'Erreur         : ' + WErr);
        If WNote <> '' Then WLine(H, 'Remarque       : ' + WNote);
      End;
    MODE_LIVE : WLine(H, 'Source         : ' + SrcName + ' (en direct), ' + FmtDur(AnN / LIVERATE));
    MODE_GEN : WLine(H, 'Source         : signal d''essai, ' + GenName[GenSel]);
  Else
    WLine(H, 'Source         : aucune mesure en cours');
  End;
  WLine(H, 'Pond'#130'ration    : ' + WName + ', temps ' + TName + ', d'#130'calage d'''#130'talonnage ' + FmtR(CalOfs, 1) + ' dB');
  WLine(H, '');
  If AnN < 1 Then WLine(H, 'Aucun '#130'chantillon mesur'#130'.')
  Else
  Begin
    WLine(H, 'Cr'#136'te max.     : ' + FmtDb(AnMaxPeakDb, 2, -120) + ' dBFS (G ' + FmtDb(AnPeakDb(0), 2, -120) +
             ', D ' + FmtDb(AnPeakDb(MinI(1, AnCh - 1)), 2, -120) + ')');
    WLine(H, 'Niveau RMS     : ' + FmtDb(AnRmsAllDb, 2, -120) + ' dBFS (G ' + FmtDb(AnRmsDb(0), 2, -120) +
             ', D ' + FmtDb(AnRmsDb(MinI(1, AnCh - 1)), 2, -120) + ')');
    If AnTpOn Then WLine(H, 'Cr'#136'te vraie    : ' + FmtDb(AnMaxTpDb, 2, -120) + ' dBTP');
    WLine(H, 'Facteur cr'#136'te  : ' + FmtR(AnCrestDb, 2) + ' dB');
    WLine(H, 'D'#130'calage DC    : ' + FmtRS(AnDcPct(0), 3) + ' % (G), ' + FmtRS(AnDcPct(MinI(1, AnCh - 1)), 3) + ' % (D)');
    WLine(H, 'Ecr'#136'tage       : ' + IStrK(AnClip) + ' '#130'chantillon(s) (|x| >= 0,9999)');
    WLine(H, 'Leq ' + WName + '          : ' + FmtDb(AnLeqDb, 1, -120) + ' dBFS, soit env. ' +
             FmtR(AnLeqDb + CalOfs, 1) + ' dB SPL (estimation)');
    WLine(H, 'Max. ' + WName + ', ' + TName + ' : ' + FmtDb(AnSlmMaxDb, 1, -120) + ' dBFS, soit env. ' +
             FmtR(AnSlmMaxDb + CalOfs, 1) + ' dB SPL');
    WLine(H, 'Sonie int'#130'gr'#130'e : ' + FmtDb(AnIntegrated, 1, -70) + ' LUFS (EBU R128)');
    WLine(H, 'Sonie max.     : momentan'#130'e ' + FmtDb(MomMax, 1, -70) + ' LUFS, court terme ' +
             FmtDb(StMax, 1, -70) + ' LUFS');
    L := AnLra;
    If L < 0 Then S := 'pas assez de son' Else S := FmtR(L, 1) + ' LU';
    WLine(H, 'Plage LRA      : ' + S);
    R := NearRow;
    WLine(H, '');
    If R >= 0 Then WLine(H, 'Dans le tableau : env. ' + IStr(LevDb[R]) + ' dB SPL, ' + LevFull[R])
    Else WLine(H, 'Dans le tableau : silence');
  End;
  Dummy := DosClose(H);
  SaveReport := True;
End;

{ ==================================================================== }
{ Menus et commandes                                                    }
{ ==================================================================== }

Var
  MenuT : Array[0..4095] Of Byte;
  MenuLen : LongInt;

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
  MenuT[H] := (MenuLen - H) And 255; MenuT[H + 1] := ((MenuLen - H) Shr 8) And 255;
  MenuT[H + 4] := Count And 255; MenuT[H + 5] := (Count Shr 8) And 255;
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

Procedure CheckItem(Id : LongInt; On : Boolean);
Begin
  If MenuW = 0 Then Exit;
  If On Then Dummy := WinSendMsg(MenuW, MM_SETITEMATTR, Id Or $10000, MIA_CHECKED Or (MIA_CHECKED Shl 16))
  Else Dummy := WinSendMsg(MenuW, MM_SETITEMATTR, Id Or $10000, MIA_CHECKED);
End;

Procedure CheckAll;
Var K : LongInt;
Begin
  CheckItem(CM_MIC, LiveSrc = 0); CheckItem(CM_LINE, LiveSrc = 1);
  CheckItem(CM_WA, AnWeight = 0); CheckItem(CM_WC, AnWeight = 1); CheckItem(CM_WZ, AnWeight = 2);
  CheckItem(CM_TFAST, AnTime = 0); CheckItem(CM_TSLOW, AnTime = 1); CheckItem(CM_TIMP, AnTime = 2);
  CheckItem(CM_TRUEPK, AnTpOn);
  CheckItem(CM_H10, HistSel = 0); CheckItem(CM_H60, HistSel = 1); CheckItem(CM_H300, HistSel = 2);
  CheckItem(CM_UFS, UnitSel = 0); CheckItem(CM_USPL, UnitSel = 1); CheckItem(CM_ULUFS, UnitSel = 2);
  For K := 0 To NGEN - 1 Do CheckItem(CM_GEN0 + K, (Mode = MODE_GEN) And (GenSel = K));
End;

Procedure BuildMenu;
Var H0, H1, H2, K : LongInt;
Begin
  MenuLen := 0;
  H0 := MenuOpen;
  MItem(MIS_TEXT Or MIS_SUBMENU, 0, 100, '~Fichier');
  H1 := MenuOpen;
  MItem(MIS_TEXT, 0, CM_OPEN, '~Ouvrir un fichier son...' + Chr(9) + 'Ctrl+O');
  MItem(MIS_TEXT, 0, CM_REANALYZE, '~Analyser '#133' nouveau');
  MItem(MIS_TEXT, 0, CM_REPORT, '~Enregistrer le rapport...' + Chr(9) + 'Ctrl+S');
  MItem(MIS_SEPARATOR, 0, 0, '');
  MItem(MIS_TEXT, 0, CM_QUIT, '~Quitter' + Chr(9) + 'F3');
  MenuClose(H1, 5);
  MItem(MIS_TEXT Or MIS_SUBMENU, 0, 200, '~Mesure');
  H1 := MenuOpen;
  MItem(MIS_TEXT, 0, CM_MIC, '~Microphone');
  MItem(MIS_TEXT, 0, CM_LINE, '~Entr'#130'e ligne');
  MItem(MIS_SEPARATOR, 0, 0, '');
  MItem(MIS_TEXT, 0, CM_STARTSTOP, '~D'#130'marrer / Arr'#136'ter' + Chr(9) + 'F5');
  MItem(MIS_TEXT, 0, CM_RESETPK, 'Remettre les ~cr'#136'tes '#133' z'#130'ro' + Chr(9) + 'Ctrl+R');
  MItem(MIS_TEXT, 0, CM_RESETALL, '~Tout remettre '#133' z'#130'ro');
  MItem(MIS_SEPARATOR, 0, 0, '');
  MItem(MIS_TEXT, 0, CM_WA, 'Pond'#130'ration ~A');
  MItem(MIS_TEXT, 0, CM_WC, 'Pond'#130'ration ~C');
  MItem(MIS_TEXT, 0, CM_WZ, 'Pond'#130'ration ~Z (aucune)');
  MItem(MIS_SEPARATOR, 0, 0, '');
  MItem(MIS_TEXT, 0, CM_TFAST, 'Temps ~Rapide (125 ms)');
  MItem(MIS_TEXT, 0, CM_TSLOW, 'Temps ~Lent (1 s)');
  MItem(MIS_TEXT, 0, CM_TIMP, 'Temps ~Impulsion (35 ms)');
  MItem(MIS_SEPARATOR, 0, 0, '');
  MItem(MIS_TEXT, 0, CM_TRUEPK, 'Cr'#136'te ~vraie (sur'#130'chantillonnage x 4)');
  MenuClose(H1, 16);
  MItem(MIS_TEXT Or MIS_SUBMENU, 0, 300, '~Affichage');
  H1 := MenuOpen;
  MItem(MIS_TEXT, 0, CM_H10, 'Historique de ~10 s');
  MItem(MIS_TEXT, 0, CM_H60, 'Historique de ~60 s');
  MItem(MIS_TEXT, 0, CM_H300, 'Historique de ~5 min');
  MItem(MIS_SEPARATOR, 0, 0, '');
  MItem(MIS_TEXT, 0, CM_UFS, 'Unit'#130' ~dBFS (pleine '#130'chelle)');
  MItem(MIS_TEXT, 0, CM_USPL, 'Unit'#130' dB ~SPL (estimation)');
  MItem(MIS_TEXT, 0, CM_ULUFS, 'Unit'#130' ~LUFS (sonie)');
  MenuClose(H1, 7);
  MItem(MIS_TEXT Or MIS_SUBMENU, 0, 400, '~Outils');
  H1 := MenuOpen;
  MItem(MIS_TEXT, 0, CM_CALC, '~Calculateur de d'#130'cibels...');
  MItem(MIS_TEXT, 0, CM_CALIB, #144'~talonnage du micro...');
  MItem(MIS_TEXT Or MIS_SUBMENU, 0, CM_SIGNAL, '~Signal d''essai');
  H2 := MenuOpen;
  For K := 0 To NGEN - 1 Do MItem(MIS_TEXT, 0, CM_GEN0 + K, GenName[K]);
  MenuClose(H2, NGEN);
  MItem(MIS_SEPARATOR, 0, 0, '');
  MItem(MIS_TEXT, 0, CM_CARD, '~Informations sur la carte son');
  MenuClose(H1, 5);
  MItem(MIS_TEXT Or MIS_SUBMENU, 0, 500, 'Ai~de');
  H1 := MenuOpen;
  MItem(MIS_TEXT, 0, CM_HELP, '~Aide' + Chr(9) + 'F1');
  MItem(MIS_TEXT, 0, CM_FORMULAS, '~Formules');
  MItem(MIS_TEXT, 0, CM_SCALE, #144'~chelle des d'#130'cibels');
  MItem(MIS_SEPARATOR, 0, 0, '');
  MItem(MIS_TEXT, 0, CM_ABOUT, '~A propos');
  MenuClose(H1, 5);
  MenuClose(H0, 5);
  Dummy := WinCreateMenu(FrameW, LongInt(@MenuT));
  MenuW := WinWindowFromID(FrameW, FID_MENU);
End;

Function Busy : Boolean;
Begin
  Busy := WRun <> 0;
  If WRun <> 0 Then
  Begin
    SetStatus('Attendez la fin de l''analyse (' + #144 + 'chap : annuler).');
    Redraw;
  End;
End;

Procedure Reanalyze;
Begin
  If (FileName <> '') And (Mode = MODE_FILE) Then StartFile(FileName);
End;

Procedure Command(Id : LongInt);
Begin
  Case Id Of
    CM_OPEN : FileDialog(False);
    CM_REANALYZE :
      If FileName = '' Then FileDialog(False) Else If Not Busy Then StartFile(FileName);
    CM_REPORT : FileDialog(True);
    CM_QUIT : Dummy := WinPostMsg(Client, WM_CLOSE, 0, 0);
    CM_MIC, CM_LINE :
      Begin
        If Id = CM_MIC Then LiveSrc := 0 Else LiveSrc := 1;
        Dummy := Ord(SaveIni);
        StartLive;
      End;
    CM_STARTSTOP :
      If WRun <> 0 Then WStop := 1
      Else If (Mode = MODE_LIVE) Or (Mode = MODE_GEN) Then
      Begin
        StopSource;
        SetStatus('Mesure arr'#136't'#130'e (F5 : reprendre).');
        Redraw;
      End
      Else StartLive;
    CM_RESETPK :
      Begin
        AnResetPeaks;
        ResetMeters;
        SetStatus('Cr'#136'tes remises '#133' z'#130'ro.');
        Redraw;
      End;
    CM_RESETALL :
      If Not Busy Then
      Begin
        If Mode = MODE_FILE Then Reanalyze
        Else
        Begin
          AnReset(AnRate, AnCh, True);
          ResetMeters;
          SetStatus('Mesures remises '#133' z'#130'ro.');
          Redraw;
        End;
      End;
    CM_WA, CM_WC, CM_WZ :
      If Not Busy Then
      Begin
        AnSetWeight(Id - CM_WA);
        Dummy := Ord(SaveIni);
        Reanalyze;
        Redraw;
      End;
    CM_TFAST, CM_TSLOW, CM_TIMP :
      If Not Busy Then
      Begin
        AnSetTime(Id - CM_TFAST);
        Dummy := Ord(SaveIni);
        Reanalyze;
        Redraw;
      End;
    CM_TRUEPK :
      If Not Busy Then
      Begin
        AnTpOn := Not AnTpOn;
        Dummy := Ord(SaveIni);
        Reanalyze;
        Redraw;
      End;
    CM_H10, CM_H60, CM_H300 :
      Begin
        HistSel := Id - CM_H10;
        Dummy := Ord(SaveIni);
        Redraw;
      End;
    CM_UFS, CM_USPL, CM_ULUFS :
      Begin
        UnitSel := Id - CM_UFS;
        Dummy := Ord(SaveIni);
        Redraw;
      End;
    CM_CALC : CalcDialog;
    CM_CALIB : CalibDialog;
    CM_CARD : ShowCard;
    CM_HELP : ShowHelp;
    CM_FORMULAS : ShowFormulas;
    CM_SCALE : ShowScale;
    CM_ABOUT : ShowAbout;
  Else
    If (Id >= CM_GEN0) And (Id < CM_GEN0 + NGEN) Then StartGen(Id - CM_GEN0);
  End;
  CheckAll;
End;

Function MainProc(H, Msg, Mp1, Mp2 : LongInt) : LongInt;
Var Rc : Array[0..3] Of LongInt; Fl, K, C : LongInt;
Begin
  MainProc := 0;
  Case Msg Of
    WM_SIZE :
      Begin
        Dummy := WinQueryWindowRect(H, LongInt(@Rc));
        CliH := Rc[3];
        If CliH < 1 Then CliH := IH;
      End;
    WM_PAINT : PaintAll(H);
    WM_ERASEBACKGROUND : MainProc := 0;
    WM_TIMER : Tick;
    WM_INITMENU :
      Begin
        MenuUp := 1; MenuStale := 0;
        MainProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
      End;
    WM_MENUEND :
      Begin
        MenuUp := 0;
        MainProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
      End;
    WM_COMMAND :
      Begin
        MenuUp := 0;
        Command(Lo16(Mp1));
      End;
    WM_FILEDONE :
      If Mp1 <> 0 Then
      Begin
        If SaveReport(DlgResult) Then SetStatus('Rapport enregistr'#130' : ' + DlgResult)
        Else Dummy := ShowMsg('Impossible d''enregistrer ' + DlgResult + '.', 'Compteur de d'#130'cibels',
                              MB_OK Or MB_ERROR);
        Redraw;
      End
      Else StartFile(DlgResult);
    WM_BUTTON1DOWN :
      Begin
        Dummy := WinSetFocus(HWND_DESKTOP, H);
        MainProc := 1;
      End;
    WM_CHAR :
      Begin
        Fl := Lo16(Mp1);
        If (Fl And KC_KEYUP) = 0 Then
        Begin
          K := Hi16(Mp2); C := Lo16(Mp2);
          If ((Fl And KC_CTRL) <> 0) And ((Fl And KC_VIRTUALKEY) = 0) Then
          Begin
            If (C = 15) Or (C = Ord('o')) Or (C = Ord('O')) Then Command(CM_OPEN)
            Else If (C = 19) Or (C = Ord('s')) Or (C = Ord('S')) Then Command(CM_REPORT)
            Else If (C = 18) Or (C = Ord('r')) Or (C = Ord('R')) Then Command(CM_RESETPK)
            Else MainProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
          End
          Else If (Fl And KC_VIRTUALKEY) <> 0 Then
          Begin
            Case K Of
              VK_F1 : Command(CM_HELP);
              VK_F3 : Command(CM_QUIT);
              VK_F5 : Command(CM_STARTSTOP);
              VK_ESC :
                If WRun <> 0 Then WStop := 1;
            Else
              MainProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
            End;
          End
          Else MainProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
        End;
      End;
    WM_CLOSE :
      Begin
        TimerOff;
        If WRun <> 0 Then
        Begin
          WStop := 1;
          K := 0;
          While (WRun <> 0) And (K < 300) Do
          Begin
            Dummy := DosSleep(10);
            Inc(K);
          End;
        End;
        StopSource;
        Dummy := WinPostMsg(H, WM_QUIT, 0, 0);
      End;
  Else
    MainProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
  End;
End;

{ ==================================================================== }
{ Programme principal                                                   }
{ ==================================================================== }

Function AllocM(N : LongInt) : LongInt;
Var P : LongInt;
Begin
  P := 0;
  If DosAllocMem(LongInt(@P), N, $13) <> 0 Then P := 0;
  AllocM := P;
End;

Var
  Fl, Scw, Sch, K, E : LongInt;
  Rc : Array[0..3] Of LongInt;
  S, First : String;
  Help : Boolean;

BEGIN
  FpuQuiet;
  Dummy := 0; Hab := 0; Hmq := 0; FrameW := 0; Client := 0; MenuW := 0; Timer1 := 0;
  Mode := MODE_STOP; LiveSrc := 0; InputSel := -1; UnitSel := 0; HistSel := 0; GenSel := 0;
  CalOfs := 110.0; AnWeight := 0; AnTime := 0; AnTpOn := True;
  MenuUp := 0; MenuStale := 0; WasActive := 0; Ticks := 0; LastRow := -2; LastMark := -2;
  WRun := 0; WDone := 0; WStop := 0; RecBuf := 0; DlgFrame := 0; DlgKind := 0; DlgDir := ''; FileName := '';
  StatusS := ''; LiveErr := ''; CardName := ''; CardCaps := 0; FileOk := False; CliH := IH; CalcLock := False;
  D := Nil; Transform := Nil; Pow43 := Nil;
  ResetMeters;
  ExeDir := DirName(ParamStr(0));
  TestMode := False; Help := False; First := '';
  For K := 1 To ParamCount Do
  Begin
    S := UpStr(ParamStr(K));
    If S = '/TEST' Then TestMode := True
    Else If (S = '/?') Or (S = '-?') Or (S = '/H') Then Help := True
    Else If (First = '') And (S <> '') And (S[1] <> '/') Then First := ParamStr(K);
  End;
  { tampons (hors du tas : le fil d'analyse s'en sert) }
  SBuf := Pointer(AllocM(MAXCH * SBMAX * 4));
  RBuf := Pointer(AllocM(RBUFSZ + 16));
  FlB := Pointer(AllocM(FLWIN + 64));
  For K := 0 To MAXCH - 1 Do FlC[K] := Pointer(AllocM(FLMAXBLK * 4));
  If (SBuf = Nil) Or (RBuf = Nil) Or (FlB = Nil) Or (FlC[MAXCH - 1] = Nil) Then
  Begin
    If TestMode Then ComLog('DBMETER : memoire insuffisante.');
    Halt(1);
  End;
  InitLaw;
  InitBins;
  DesignTp;
  InitDecoder;
  If TestMode Then
  Begin
    RunTests;
    Halt(0);
  End;
  LoadIni;
  AnReset(LIVERATE, 2, True);
  InitImage;
  Hab := WinInitialize(0);
  Hmq := WinCreateMsgQueue(Hab, 64);
  If Help Then
  Begin
    LClr;
    LAdd('DBMETER [fichier] : compteur de d'#130'cibels (micro, entr'#130'e ligne ou fichier son).' + #10);
    LAdd('DBMETER /TEST [fichiers...] : essais du moteur de mesure et analyse des fichiers, sans fen'#136'tre ; ');
    LAdd('r'#130'sultats sur COM1 (OK ou ECHEC).' + #10);
    LAdd('DBMETER /? : cette aide.');
    Dummy := WinMessageBox(HWND_DESKTOP, HWND_DESKTOP, LongInt(@LBuf), Z2('Compteur de d'#130'cibels'), 0,
                           MB_OK Or MB_INFORMATION Or MB_MOVEABLE);
    Halt(0);
  End;
  Dummy := WinRegisterClass(Hab, Z('DBMETER'), LongInt(@MainProc), 0, 0);
  Dummy := WinRegisterClass(Hab, Z('DBMETERF'), LongInt(@FileProc), 0, 0);
  Dummy := WinRegisterClass(Hab, Z('DBMETERC'), LongInt(@CalcProc), 0, 0);
  Dummy := WinRegisterClass(Hab, Z('DBMETERK'), LongInt(@CalibProc), 0, 0);
  CardCaps := MdmAudioInfo(LongInt(@TxtBuf), 200);
  CardName := GetZ(LongInt(@TxtBuf));
  Fl := FCF_TITLEBAR Or FCF_SYSMENU Or FCF_MINBUTTON Or FCF_DLGBORDER Or FCF_TASKLIST;
  Client := 0;
  FrameW := WinCreateStdWindow(HWND_DESKTOP, 0, LongInt(@Fl), Z('DBMETER'), Z2('Compteur de d'#130'cibels'), 0, 0, 0,
                               LongInt(@Client));
  If FrameW = 0 Then Halt(1);
  BuildMenu;
  Rc[0] := 0; Rc[1] := 0; Rc[2] := IW; Rc[3] := IH;
  Dummy := WinCalcFrameRect(FrameW, LongInt(@Rc), 0);
  Scw := WinQuerySysValue(HWND_DESKTOP, SV_CXSCREEN); Sch := WinQuerySysValue(HWND_DESKTOP, SV_CYSCREEN);
  E := Scw - (Rc[2] - Rc[0]);
  If E < 0 Then E := 0;
  K := Sch - (Rc[3] - Rc[1]);
  If K < 0 Then K := 0;
  If CardCaps = 0 Then SetStatus('Aucune carte son : seuls les fichiers son peuvent '#136'tre analys'#130's (Ctrl+O).')
  Else If (CardCaps And 2) = 0 Then SetStatus('La carte son ne sait pas enregistrer : Ctrl+O pour analyser un fichier.')
  Else SetStatus('F5 : mesure en direct ; Ctrl+O : fichier son ; F1 : aide.');
  Dummy := WinSetWindowPos(FrameW, HWND_TOP, E Div 2, K Div 2, Rc[2] - Rc[0], Rc[3] - Rc[1],
                           SWP_SIZE Or SWP_MOVE Or SWP_ZORDER Or SWP_SHOW Or SWP_ACTIVATE);
  Dummy := WinSetFocus(HWND_DESKTOP, Client);
  If First <> '' Then StartFile(First)
  Else If (CardCaps And 2) <> 0 Then StartLive;
  CheckAll;
  TimerOn;
  While WinGetMsg(Hab, LongInt(@Qmsg), 0, 0, 0) <> 0 Do Dummy := WinDispatchMsg(Hab, LongInt(@Qmsg));
  TimerOff;
  StopSource;
  Dummy := WinDestroyWindow(FrameW);
END.
