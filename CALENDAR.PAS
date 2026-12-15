{ @author: Sylvain Maltais (support@gladir.com)
  @created: 2026
  @website(https://www.gladir.com/os2-0)
  @abstract(Target: OS2PC -COS2)
  @description: CALENDAR - Calendrier d'OS2-Zero (dossier Productivite) :
                vues Mois, Semaine et Annee, recherche d'une date (jour de
                la semaine, semaine ISO, jour de l'annee...), annees
                bissextiles, jours feries (Quebec, Canada, France),
                phases de la lune, calculs sur les dates et evenements
                enregistres dans C:\CALENDAR.DAT, dans une fenetre de
                Presentation Manager a l'allure d'OS/2 Warp 3.
}

{ Calendrier d'OS2-Zero
  =====================

  Syntaxe : CALENDAR [/TEST]

    /TEST   essais des calculs de dates sans fenetre (jours de la semaine,
            annees bissextiles, semaines ISO, Paques, ecarts, ajouts,
            jours feries, phases de la lune) ; resultats sur le port serie
            COM1, puis fin du programme.

  Fenetre
  -------
  Fenetre standard de PM a bordure de dialogue (titre, menu systeme,
  reduction, liste des fenetres) de 620 x 424 points de zone client : elle
  tient dans un ecran de 640 x 480 et reste lisible en 16 couleurs (fond
  gris de Warp 3, cases blanches, texte noir, dimanches et jours feries en
  rouge fonce, aujourd'hui encadre en bleu, date choisie en bleu fonce).
  Barre de menus a l'OS/2 (mnemoniques ~) : Fichier, Edition, Affichage,
  Aller, Rechercher, Outils, Options, Aide.

  En haut, une barre de boutons en relief : annee precedente (<<), periode
  precedente (<), titre de la periode, periode suivante (>), annee
  suivante (>>), Aujourd'hui, puis les trois vues (Mois, Semaine, Annee ;
  le bouton de la vue courante reste enfonce). En bas, une ligne d'etat en
  creux (date du jour, semaine ISO, annee bissextile ou non).

  Vue Mois : grille de 6 semaines de 7 jours (premier jour : dimanche ou
  lundi, au choix du menu Options), numeros de semaine ISO a gauche, les
  jours des mois voisins en gris ; dans chaque case : le numero du jour,
  le symbole de la phase de la lune (nouvelle lune, premier quartier,
  pleine lune, dernier quartier), le nom du jour ferie (en rouge) et le
  premier evenement du jour (en vert fonce, avec le nombre d'evenements).
  A droite, un panneau decrit la date choisie : jour de la semaine, date
  complete, jour de l'annee et jours restants, semaine ISO, trimestre,
  annee bissextile, phase de la lune et pourcentage eclaire, jour ferie,
  ecart avec aujourd'hui et liste des evenements.

  Vue Semaine : les sept jours de la semaine de la date choisie, chacun
  sur une ligne (jour, date, ferie, lune et evenements avec leur heure).

  Vue Annee : les douze mois de l'annee en trois rangees de quatre petits
  calendriers ; dimanches et jours feries en rouge, jours avec evenements
  en vert, aujourd'hui encadre. Un clic choisit une date, un double-clic
  ouvre son mois.

  Souris : clic sur un jour (le choisit), double-clic (vue Mois : ouvre
  les evenements du jour ; vue Annee : ouvre le mois).
  Clavier : fleches (jour precedent ou suivant, semaine precedente ou
  suivante), Pg.Prec et Pg.Suiv (periode), Ctrl+Pg.Prec et Ctrl+Pg.Suiv
  (annee), Origine ou T (aujourd'hui), M, S et A (vues), Entree
  (evenements du jour), Inser (nouvel evenement), Ctrl+G (aller a une
  date), Ctrl+F (rechercher une date), Ctrl+E (rechercher un evenement),
  Ctrl+B (annees bissextiles), Ctrl+C (copier la date), F1 (aide),
  F3 (quitter).

  Calculs
  -------
  Calendrier gregorien proleptique (la regle gregorienne est appliquee
  aussi avant la reforme du 15 octobre 1582), annees 1 a 9999. Les dates
  sont converties en numero de jour julien (entier) : le jour de la
  semaine est (JJ + 1) mod 7, l'ecart entre deux dates une simple
  soustraction. Annee bissextile : divisible par 4, sauf les annees
  seculaires non divisibles par 400 (1900 non, 2000 oui). Semaine ISO 8601 :
  les semaines commencent le lundi, la semaine 1 contient le premier jeudi
  de l'annee. Paques : algorithme anonyme gregorien (Meeus, Jones,
  Butcher). Phases de la lune : algorithme de Jean Meeus (Astronomical
  Algorithms, chapitre 49) avec ses termes periodiques principaux (erreur
  de quelques minutes), heures en temps universel.

  Jours feries : Quebec (Jour de l'An, Vendredi saint, Lundi de Paques,
  Journee nationale des patriotes, Fete nationale, Fete du Canada, Fete du
  Travail, Action de grace, Noel), Canada (feries federaux) ou France
  (onze jours feries, dont Ascension et Lundi de Pentecote calcules a
  partir de Paques) ; Paques et la Pentecote sont signalees sans etre
  feriees. Les jours feries recents ne sont indiques qu'a partir de
  l'annee ou ils ont ete crees.

  Recherche et outils (boites grises a l'OS/2, fenetre principale
  desactivee tant qu'une boite est ouverte, minuterie arretee) :
  - Rechercher une date : jour, mois (nombre ou nom) et annee ; le
    resultat est mis a jour a chaque touche (jour de la semaine, jour de
    l'annee, semaine ISO, trimestre, annee bissextile, jour julien, ecart
    avec aujourd'hui, ferie, lune) ; Aller a place le calendrier sur cette
    date.
  - Rechercher un jour de semaine : les dates ou un jour donne (et un mois,
    ou tous les mois) tombe un jour de semaine donne, entre deux annees
    (ex. les vendredis 13, les annees ou Noel tombe un dimanche).
  - Rechercher un evenement : texte cherche dans les evenements (vide :
    tous), liste triee par date ; Aller a place le calendrier.
  - Annees bissextiles : une annee est-elle bissextile, la precedente et la
    suivante, liste des annees bissextiles d'un intervalle et leur nombre,
    explication de la regle.
  - Ecart entre deux dates : en jours, en semaines, en annees, mois et
    jours, jours ouvrables (lundi a vendredi) et jours ouvrables sans les
    feries de la region choisie.
  - Ajouter des annees, mois, semaines et jours (ou des jours ouvrables) a
    une date, en avant ou en arriere.
  - Jours feries de l'annee et phases de la lune de l'annee (listes,
    Aller a).
  - Prochain jour ferie, prochaine pleine lune, prochaine nouvelle lune.

  Evenements
  ----------
  Chaque jour peut avoir des evenements (rendez-vous, notes) : heure
  facultative (HH:MM), texte de 60 caracteres et repetition (aucune,
  chaque semaine, chaque mois, chaque annee : anniversaires). Ils sont
  enregistres a chaque changement dans le fichier texte C:\CALENDAR.DAT,
  une ligne par evenement :
      AAAA-MM-JJ;HH:MM;R;texte
  (HH:MM vaut --:-- sans heure ; R : N aucune, H hebdomadaire, M mensuelle,
  A annuelle). Les reglages (vue, premier jour de la semaine, region des
  jours feries, numeros de semaine, lune, feries) sont retenus dans
  OS2.INI (application OS2CALENDAR).

  Fichier -> Exporter l'annee ecrit l'annee affichee en texte (12 mois
  comme la commande cal, puis les jours feries et les evenements) dans
  C:\CALaaaa.TXT ; Edition copie la date, le mois ou l'annee en texte dans
  le presse-papiers de PM.

  Dessin : appels GPI directs (WinFillRect, GpiLine, WinDrawText) dans la
  procedure de la fenetre ; rien de long n'est fait dans la boucle des
  messages (les listes sont bornees : 600 lignes au plus). }

Program Calendar;

{$R-,S-,I-}

Const
  WM_TIMER = $0024; WM_COMMAND = $0020; WM_PAINT = $0023; WM_CLOSE = $0029; WM_QUIT = $002A;
  WM_CONTROL = $0030; WM_MOUSEMOVE = $0070; WM_BUTTON1DOWN = $0071; WM_BUTTON1UP = $0072;
  WM_BUTTON1DBLCLK = $0073; WM_CHAR = $007A;
  FCF_TITLEBAR = 1; FCF_SYSMENU = 2; FCF_MINBUTTON = $10; FCF_DLGBORDER = $200; FCF_TASKLIST = $800;
  HWND_DESKTOP = 1; HWND_TOP = 3;
  SV_CXSCREEN = 20; SV_CYSCREEN = 21;
  SWP_SIZE = 1; SWP_MOVE = 2; SWP_ZORDER = 4; SWP_SHOW = 8; SWP_ACTIVATE = $80;
  MIS_TEXT = 1; MIS_SEPARATOR = 4; MIS_SUBMENU = $10;
  MIA_CHECKED = $2000;
  MM_SETITEMATTR = $0192;
  MB_OK = 0; MB_YESNO = 4; MB_INFORMATION = $30; MB_WARNING = $20; MB_QUERY = $10; MB_MOVEABLE = $4000;
  MBID_YES = 6;
  KC_CHAR = 1; KC_VIRTUALKEY = 2; KC_SHIFT = 8; KC_CTRL = $10; KC_ALT = $20; KC_KEYUP = $40;
  VK_BACKSPACE = $05; VK_TAB = 6; VK_NEWLINE = $08; VK_ESC = $0F; VK_SPACE = $10;
  VK_PAGEUP = $11; VK_PAGEDOWN = $12; VK_END = $13; VK_HOME = $14; VK_LEFT = $15; VK_UP = $16;
  VK_RIGHT = $17; VK_DOWN = $18; VK_INSERT = $1A; VK_DELETE = $1B; VK_ENTER = $1E;
  VK_F1 = $20; VK_F3 = $22;
  CLR_WHITE = -2; CLR_BLACK = -1; CLR_BLUE = 1; CLR_RED = 2; CLR_YELLOW = 6;
  CLR_DARKGRAY = 8; CLR_DARKBLUE = 9; CLR_DARKRED = 10; CLR_DARKGREEN = 12; CLR_DARKCYAN = 13;
  CLR_BROWN = 14; CLR_PALEGRAY = 15;
  DT_LEFT = 0; DT_CENTER = $100; DT_RIGHT = $200; DT_VCENTER = $400;
  WC_BUTTON = $FFFF0003; WC_STATIC = $FFFF0005; WC_ENTRYFIELD = $FFFF0006; WC_LISTBOX = $FFFF0007;
  WS_VISIBLE = $80000000; WS_TABSTOP = $00020000; WS_GROUP = $00010000;
  BS_PUSHBUTTON = 0; BS_AUTOCHECKBOX = 2; BS_AUTORADIOBUTTON = 4; BS_DEFAULT = $0400;
  SS_TEXT = 1;
  ES_AUTOSCROLL = 4; ES_MARGIN = 8;
  EM_SETSEL = $0142; EM_SETTEXTLIMIT = $0143;
  BM_QUERYCHECK = $0124; BM_SETCHECK = $0125; BN_CLICKED = 1; EN_CHANGE = 4;
  LM_INSERTITEM = $0161; LM_SELECTITEM = $0164; LM_QUERYSELECTION = $0165; LM_DELETEALL = $016E;
  LN_SELECT = 1; LN_ENTER = 5;
  ID_OK = 1; ID_CANCEL = 2;

  { menus }
  cmFile = 100; cmNewEv = 101; cmDayEv = 102; cmListEv = 103; cmExport = 104; cmQuit = 105;
  cmEdit = 110; cmCopyDate = 111; cmCopyMonth = 112; cmCopyYear = 113;
  cmView = 120; cmMonth = 121; cmWeek = 122; cmYear = 123; cmWkNum = 124; cmMoon = 125; cmHol = 126;
  cmGo = 130; cmToday = 131; cmPrev = 132; cmNext = 133; cmPrevY = 134; cmNextY = 135; cmGoto = 136;
  cmFind = 140; cmFindDate = 141; cmFindWd = 142; cmFindEv = 143; cmNextHol = 144; cmNextFull = 145;
  cmNextNew = 146;
  cmTools = 150; cmLeap = 151; cmDiff = 152; cmAdd = 153; cmHolList = 154; cmMoonList = 155;
  cmOpt = 160; cmSun = 161; cmMon = 162; cmRegQc = 163; cmRegCa = 164; cmRegFr = 165; cmRegNone = 166;
  cmHelpM = 170; cmHelp = 171; cmKeys = 172; cmLeapRule = 173; cmReform = 174; cmAbout = 175;

  { vues }
  vMonth = 0; vWeek = 1; vYear = 2;

  { geometrie de la zone client (origine en haut a gauche) }
  CW0 = 620; CH0 = 424;
  NavH = 30;                    { barre des boutons }
  GX0 = 8; WkW = 28;            { grille du mois : colonne des semaines }
  GCW = 56; GHY = 34; GHH = 18; { cases de 56 points, en-tete des jours }
  GRY = 52; GRH = 56;           { 6 rangees de 56 points }
  PX1 = 436; PX2 = 612;         { panneau de droite }
  SY1 = 398; SY2 = 421;         { ligne d'etat }
  { vue Annee : petits mois de 147 x 118 (colonnes de 21 points) }
  YMW = 147; YMH = 118; YGapX = 4; YGapY = 4; YX0 = 10; YY0 = 34; YRow = 14; YPit = 21;

  MaxEv = 1000;                 { evenements }
  MaxLst = 600;                 { lignes d'une liste }
  EvFile = 'C:\CALENDAR.DAT';
  IniApp = 'OS2CALENDAR';
  LunarMonth = 29.530588861;

Type
  PByte = ^Byte;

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
Function WinCalcFrameRect(H, P, FClient : LongInt) : LongInt; External 'PMWIN';
Function WinMessageBox(HPar, HOwn, PText, PCap, Id, Fl : LongInt) : LongInt; External 'PMWIN';
Function WinOpenClipbrd(Hab : LongInt) : LongInt; External 'PMWIN';
Function WinEmptyClipbrd(Hab : LongInt) : LongInt; External 'PMWIN';
Function WinSetClipbrdData(Hab, Data, Fmt, Info : LongInt) : LongInt; External 'PMWIN';
Function WinCloseClipbrd(Hab : LongInt) : LongInt; External 'PMWIN';
Function WinPostMsg(H, Msg, Mp1, Mp2 : LongInt) : LongInt; External 'PMWIN';
Function WinSendMsg(H, Msg, Mp1, Mp2 : LongInt) : LongInt; External 'PMWIN';
Function WinCreateMenu(HPar, P : LongInt) : LongInt; External 'PMWIN';
Function WinQuerySysValue(HD, Ix : LongInt) : LongInt; External 'PMWIN';
Function WinSetFocus(HD, H : LongInt) : LongInt; External 'PMWIN';
Function WinSetActiveWindow(HD, H : LongInt) : LongInt; External 'PMWIN';
Function WinSetCapture(HD, H : LongInt) : LongInt; External 'PMWIN';
Function WinAlarm(HD, Typ : LongInt) : LongInt; External 'PMWIN';
Function WinStartTimer(Hab, H, Id, Dt : LongInt) : LongInt; External 'PMWIN';
Function WinStopTimer(Hab, H, Id : LongInt) : LongInt; External 'PMWIN';
Function WinEnableWindow(H, En : LongInt) : LongInt; External 'PMWIN';
Function WinSetWindowText(H, P : LongInt) : LongInt; External 'PMWIN';
Function WinQueryWindowText(H, Cch, P : LongInt) : LongInt; External 'PMWIN';
Function WinSetPresParam(H, Id, Cb, P : LongInt) : LongInt; External 'PMWIN';
Function GpiSetColor(Hps, C : LongInt) : LongInt; External 'PMGPI';
Function GpiMove(Hps, P : LongInt) : LongInt; External 'PMGPI';
Function GpiLine(Hps, P : LongInt) : LongInt; External 'PMGPI';
Function PrfQueryProfileString(H, A, K, Df, B, M : LongInt) : LongInt; External 'PMMERGE';
Function PrfWriteProfileString(H, A, K, D : LongInt) : LongInt; External 'PMMERGE';
Function DosGetDateTime(P : LongInt) : LongInt; External 'DOSCALLS';
Function DosOpen(PName, PHf, PAct, Cb, Attr, Fl, Mode, PEa : LongInt) : LongInt; External 'DOSCALLS';
Function DosRead(H, B, Cb, PA : LongInt) : LongInt; External 'DOSCALLS';
Function DosWrite(H, B, Cb, PA : LongInt) : LongInt; External 'DOSCALLS';
Function DosClose(H : LongInt) : LongInt; External 'DOSCALLS';

Const
  MonthN : Array[1..12] Of String[9] = ('janvier', 'f'#130'vrier', 'mars', 'avril', 'mai', 'juin',
    'juillet', 'ao'#150't', 'septembre', 'octobre', 'novembre', 'd'#130'cembre');
  { noms sans accents, en majuscules (saisie d'un mois par son nom) }
  MonthU : Array[1..12] Of String[9] = ('JANVIER', 'FEVRIER', 'MARS', 'AVRIL', 'MAI', 'JUIN',
    'JUILLET', 'AOUT', 'SEPTEMBRE', 'OCTOBRE', 'NOVEMBRE', 'DECEMBRE');
  DayN : Array[0..6] Of String[8] = ('dimanche', 'lundi', 'mardi', 'mercredi', 'jeudi', 'vendredi',
    'samedi');
  DayA : Array[0..6] Of String[3] = ('Dim', 'Lun', 'Mar', 'Mer', 'Jeu', 'Ven', 'Sam');
  DayI : Array[0..6] Of String[2] = ('Di', 'Lu', 'Ma', 'Me', 'Je', 'Ve', 'Sa');
  PhaseN : Array[0..3] Of String[16] = ('Nouvelle lune', 'Premier quartier', 'Pleine lune',
    'Dernier quartier');
  RepN : Array[0..3] Of String[16] = ('', 'chaque semaine', 'chaque mois', 'chaque ann'#130'e');
  RepC : String[4] = 'NHMA';
  RegN : Array[0..3] Of String[8] = ('Qu'#130'bec', 'Canada', 'France', 'aucune');

Var
  Hab, Hmq, Frame, Client, MenuHw, Dummy : LongInt;
  NameZ, NameZ2, NameZ3, TxtBuf : Array[0..511] Of Byte;
  HelpBuf : Array[0..2047] Of Byte;
  HelpLen : LongInt;
  MenuT : Array[0..4095] Of Byte;
  MenuLen : LongInt;
  CliW, CliH, FrDW, FrDH : LongInt;
  TestMode : Boolean;
  CpuCw : Word;
  { etat }
  SelJ, TodayJ, View, FirstDay, Region : LongInt;
  ShowWk, ShowMoon, ShowHol : Boolean;
  Pressed, Hot : LongInt;          { bouton de la barre enfonce }
  { jours feries de l'annee HolY (cache) }
  HolY, HolReg, HolN : LongInt;
  HolJ : Array[0..31] Of LongInt;
  HolOff : Array[0..31] Of Boolean;
  HolNm : Array[0..31] Of String[40];
  HolSh : Array[0..31] Of String[6];
  { lunaison en cache : nouvelle lune, quartiers, pleine lune, nouvelle
    lune suivante (jours juliens des ephemerides) }
  LcK : LongInt;
  LcOk : Boolean;
  LcT : Array[0..4] Of Double;
  { evenements }
  EvN : LongInt;
  EvJ, EvT, EvR, EvD, EvM : Array[0..MaxEv - 1] Of LongInt;
  EvTx : Array[0..MaxEv - 1] Of String[60];
  DeN : LongInt;                   { evenements d'un jour (DayEvents) }
  DeIdx : Array[0..63] Of LongInt;
  IoBuf : Array[0..131071] Of Byte;
  IoLen : LongInt;
  ClipBuf : Array[0..16383] Of Byte;
  ClipLen : LongInt;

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

Function Z3(S : String) : LongInt;
Begin
  PutZ(LongInt(@NameZ3), S);
  Z3 := LongInt(@NameZ3);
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

{ majuscules sans accents (page de codes 850) : comparaisons }
Function Fold(S : String) : String;
Var K, C : LongInt;
Begin
  For K := 1 To Length(S) Do
  Begin
    C := Ord(S[K]);
    Case C Of
      130, 136, 137, 138, 144 : C := 69;      { e }
      131, 132, 133, 134, 160, 142, 143 : C := 65;  { a }
      135, 128 : C := 67;                     { c }
      139, 140, 141, 161 : C := 73;           { i }
      147, 148, 149, 162, 153 : C := 79;      { o }
      129, 150, 151, 163, 154 : C := 85;      { u }
    End;
    If (C >= 97) And (C <= 122) Then C := C - 32;
    S[K] := Chr(C);
  End;
  Fold := S;
End;

Function Trim(S : String) : String;
Begin
  While (Length(S) > 0) And (S[1] = ' ') Do Delete(S, 1, 1);
  While (Length(S) > 0) And (S[Length(S)] = ' ') Do Delete(S, Length(S), 1);
  Trim := S;
End;

Function IStr(V : LongInt) : String;
Var S : String; Neg : Boolean;
Begin
  Neg := V < 0;
  If Neg Then V := -V;
  S := '';
  Repeat
    S := Chr(48 + V Mod 10) + S;
    V := V Div 10;
  Until V = 0;
  If Neg Then S := '-' + S;
  IStr := S;
End;

{ entier avec espaces des milliers (12 345) }
Function NStr(V : LongInt) : String;
Var S : String; K : LongInt; Neg : Boolean;
Begin
  Neg := V < 0;
  If Neg Then V := -V;
  S := IStr(V);
  K := Length(S) - 3;
  While K > 0 Do
  Begin
    Insert(' ', S, K + 1);
    K := K - 3;
  End;
  If Neg Then S := '-' + S;
  NStr := S;
End;

Function Pad0(V, N : LongInt) : String;
Var S : String;
Begin
  S := IStr(V);
  While Length(S) < N Do S := '0' + S;
  Pad0 := S;
End;

Function PadR(S : String; N : LongInt) : String;
Begin
  While Length(S) < N Do S := S + ' ';
  PadR := S;
End;

Function PadL(S : String; N : LongInt) : String;
Begin
  While Length(S) < N Do S := ' ' + S;
  PadL := S;
End;

{ entier signe (espaces permis autour) ; Ok faux si ce n'est pas un nombre }
Function SVal(S : String; Var Ok : Boolean) : LongInt;
Var K, V : LongInt; Neg : Boolean;
Begin
  S := Trim(S);
  Ok := False; SVal := 0;
  Neg := False;
  If (Length(S) > 0) And ((S[1] = '-') Or (S[1] = '+')) Then
  Begin
    Neg := S[1] = '-';
    Delete(S, 1, 1);
  End;
  If (Length(S) = 0) Or (Length(S) > 7) Then Exit;
  V := 0;
  For K := 1 To Length(S) Do
  Begin
    If (S[K] < '0') Or (S[K] > '9') Then Exit;
    V := V * 10 + Ord(S[K]) - 48;
  End;
  If Neg Then V := -V;
  SVal := V;
  Ok := True;
End;

Function Cap(S : String) : String;
Begin
  If (Length(S) > 0) And (S[1] >= 'a') And (S[1] <= 'z') Then S[1] := Chr(Ord(S[1]) - 32);
  Cap := S;
End;

Procedure Beep;
Begin
  If Client <> 0 Then Dummy := WinAlarm(HWND_DESKTOP, 2);
End;

Procedure Redraw;
Begin
  If Client <> 0 Then Dummy := WinInvalidateRect(Client, 0, 0);
End;

{ ------------------------------------------------- calcul des dates }

{ regle gregorienne : divisible par 4, sauf les siecles non divisibles
  par 400 }
Function IsLeap(Y : LongInt) : Boolean;
Begin
  IsLeap := ((Y Mod 4 = 0) And (Y Mod 100 <> 0)) Or (Y Mod 400 = 0);
End;

Function MonthDays(Y, M : LongInt) : LongInt;
Begin
  Case M Of
    2 : If IsLeap(Y) Then MonthDays := 29 Else MonthDays := 28;
    4, 6, 9, 11 : MonthDays := 30;
  Else
    MonthDays := 31;
  End;
End;

Function YearDays(Y : LongInt) : LongInt;
Begin
  If IsLeap(Y) Then YearDays := 366 Else YearDays := 365;
End;

Function ValidDate(Y, M, D : LongInt) : Boolean;
Begin
  ValidDate := (Y >= 1) And (Y <= 9999) And (M >= 1) And (M <= 12) And (D >= 1) And (D <= MonthDays(Y, M));
End;

{ numero de jour julien (a midi) d'une date du calendrier gregorien
  proleptique }
Function ToJdn(Y, M, D : LongInt) : LongInt;
Var A, YY, MM : LongInt;
Begin
  A := (14 - M) Div 12;
  YY := Y + 4800 - A;
  MM := M + 12 * A - 3;
  ToJdn := D + (153 * MM + 2) Div 5 + 365 * YY + YY Div 4 - YY Div 100 + YY Div 400 - 32045;
End;

Procedure FromJdn(J : LongInt; Var Y, M, D : LongInt);
Var A, B, C, DD, E, MM : LongInt;
Begin
  A := J + 32044;
  B := (4 * A + 3) Div 146097;
  C := A - (146097 * B) Div 4;
  DD := (4 * C + 3) Div 1461;
  E := C - (1461 * DD) Div 4;
  MM := (5 * E + 2) Div 153;
  D := E - (153 * MM + 2) Div 5 + 1;
  M := MM + 3 - 12 * (MM Div 10);
  Y := 100 * B + DD - 4800 + MM Div 10;
End;

Const
  JMin = 1721426;                  { 1er janvier de l'an 1 }
  JMax = 5373484;                  { 31 decembre 9999 }

Function ClampJ(J : LongInt) : LongInt;
Begin
  If J < JMin Then J := JMin;
  If J > JMax Then J := JMax;
  ClampJ := J;
End;

Function YearOf(J : LongInt) : LongInt;
Var Y, M, D : LongInt;
Begin
  FromJdn(J, Y, M, D);
  YearOf := Y;
End;

Function MonthOf(J : LongInt) : LongInt;
Var Y, M, D : LongInt;
Begin
  FromJdn(J, Y, M, D);
  MonthOf := M;
End;

Function DayOf(J : LongInt) : LongInt;
Var Y, M, D : LongInt;
Begin
  FromJdn(J, Y, M, D);
  DayOf := D;
End;

{ jour de la semaine : 0 dimanche ... 6 samedi }
Function WeekDay(J : LongInt) : LongInt;
Begin
  WeekDay := (J + 1) Mod 7;
End;

{ jour ISO : 1 lundi ... 7 dimanche }
Function IsoDow(J : LongInt) : LongInt;
Begin
  IsoDow := J Mod 7 + 1;
End;

Function DayOfYear(J : LongInt) : LongInt;
Begin
  DayOfYear := J - ToJdn(YearOf(J), 1, 1) + 1;
End;

{ semaine ISO 8601 : celle du jeudi de la semaine (lundi a dimanche) }
Procedure IsoWeek(J : LongInt; Var WY, WN : LongInt);
Var T, M, D : LongInt;
Begin
  T := J - IsoDow(J) + 4;
  FromJdn(T, WY, M, D);
  WN := (T - ToJdn(WY, 1, 1)) Div 7 + 1;
End;

Function IsoWeekN(J : LongInt) : LongInt;
Var WY, WN : LongInt;
Begin
  IsoWeek(J, WY, WN);
  IsoWeekN := WN;
End;

{ premier jour (selon FirstDay) de la semaine qui contient J }
Function WeekStart(J : LongInt) : LongInt;
Begin
  WeekStart := J - (WeekDay(J) - FirstDay + 7) Mod 7;
End;

{ Paques (algorithme anonyme gregorien : Meeus, Jones, Butcher) }
Function EasterJ(Y : LongInt) : LongInt;
Var A, B, C, D, E, F, G, H, I, K, L, M, N : LongInt;
Begin
  A := Y Mod 19; B := Y Div 100; C := Y Mod 100;
  D := B Div 4; E := B Mod 4;
  F := (B + 8) Div 25; G := (B - F + 1) Div 3;
  H := (19 * A + B - D - G + 15) Mod 30;
  I := C Div 4; K := C Mod 4;
  L := (32 + 2 * E + 2 * I - H - K) Mod 7;
  M := (A + 11 * H + 22 * L) Div 451;
  N := H + L - 7 * M + 114;
  EasterJ := ToJdn(Y, N Div 31, N Mod 31 + 1);
End;

{ N-ieme jour Wd (0 dimanche) du mois ; N = -1 : le dernier }
Function NthWeekday(Y, M, Wd, N : LongInt) : LongInt;
Var J : LongInt;
Begin
  If N < 0 Then
  Begin
    J := ToJdn(Y, M, MonthDays(Y, M));
    NthWeekday := J - (WeekDay(J) - Wd + 7) Mod 7;
  End
  Else
  Begin
    J := ToJdn(Y, M, 1);
    NthWeekday := J + (Wd - WeekDay(J) + 7) Mod 7 + 7 * (N - 1);
  End;
End;

{ le lundi qui precede (strictement) une date }
Function MondayBefore(Y, M, D : LongInt) : LongInt;
Var J : LongInt;
Begin
  J := ToJdn(Y, M, D) - 1;
  MondayBefore := J - (WeekDay(J) + 6) Mod 7;
End;

{ date + N mois (le jour est ramene au dernier jour du mois au besoin) ;
  -1 hors des annees 1 a 9999 }
Function AddMonthsJ(J, N : LongInt) : LongInt;
Var Y, M, D, T : LongInt;
Begin
  FromJdn(J, Y, M, D);
  T := Y * 12 + (M - 1) + N;
  If (T < 12) Or (T > 9999 * 12 + 11) Then
  Begin
    AddMonthsJ := -1;
    Exit;
  End;
  Y := T Div 12; M := T Mod 12 + 1;
  If D > MonthDays(Y, M) Then D := MonthDays(Y, M);
  AddMonthsJ := ToJdn(Y, M, D);
End;

{ ecart en annees, mois et jours (J1 <= J2) }
Procedure DiffYMD(J1, J2 : LongInt; Var Ya, Mo, Da : LongInt);
Var Y1, M1, D1, Y2, M2, D2, N, T : LongInt;
Begin
  FromJdn(J1, Y1, M1, D1); FromJdn(J2, Y2, M2, D2);
  N := (Y2 - Y1) * 12 + (M2 - M1);
  T := AddMonthsJ(J1, N);
  While (N > 0) And ((T > J2) Or (T < 0)) Do
  Begin
    Dec(N);
    T := AddMonthsJ(J1, N);
  End;
  If N < 0 Then N := 0;
  If T < 0 Then T := J1;
  Ya := N Div 12; Mo := N Mod 12; Da := J2 - T;
End;

{ jours du lundi au vendredi dans [J1, J2[ }
Function WorkDays(J1, J2 : LongInt) : LongInt;
Var N, R, J : LongInt;
Begin
  N := 0;
  If J2 > J1 Then
  Begin
    N := ((J2 - J1) Div 7) * 5;
    J := J1 + ((J2 - J1) Div 7) * 7;
    While J < J2 Do
    Begin
      R := WeekDay(J);
      If (R >= 1) And (R <= 5) Then Inc(N);
      Inc(J);
    End;
  End;
  WorkDays := N;
End;

Function Floor(X : Double) : LongInt;
Var R : LongInt;
Begin
  R := Trunc(X);
  If R > X Then Dec(R);
  Floor := R;
End;

{ ------------------------------------------------------ jours feries }

Procedure HAddDay(J : LongInt; Off : Boolean; Nm : String);
Var K : LongInt; Sh : String;
Begin
  If HolN >= 32 Then Exit;
  { nom abrege (6 caracteres) des cases de la vue Mois : apres le | }
  K := Pos('|', Nm);
  If K > 0 Then
  Begin
    Sh := Copy(Nm, K + 1, 6);
    Nm := Copy(Nm, 1, K - 1);
  End
  Else Sh := Copy(Nm, 1, 6);
  { ordre des dates }
  K := HolN;
  While (K > 0) And (HolJ[K - 1] > J) Do
  Begin
    HolJ[K] := HolJ[K - 1]; HolOff[K] := HolOff[K - 1]; HolNm[K] := HolNm[K - 1]; HolSh[K] := HolSh[K - 1];
    Dec(K);
  End;
  HolJ[K] := J; HolOff[K] := Off; HolNm[K] := Nm; HolSh[K] := Sh;
  Inc(HolN);
End;

{ jours feries (et Paques, Pentecote) de l'annee Y pour la region R }
Procedure BuildHol(Y, R : LongInt);
Var E : LongInt;
Begin
  If (HolY = Y) And (HolReg = R) Then Exit;
  HolY := Y; HolReg := R; HolN := 0;
  If (R < 0) Or (R > 2) Then Exit;
  E := EasterJ(Y);
  HAddDay(ToJdn(Y, 1, 1), True, 'Jour de l''An|An');
  HAddDay(E, False, 'P'#131'ques');
  HAddDay(E + 1, True, 'Lundi de P'#131'ques|L.P'#131'q.');
  HAddDay(ToJdn(Y, 12, 25), True, 'No'#137'l');
  Case R Of
    0 :
    Begin
      HAddDay(E - 2, True, 'Vendredi saint|V.st');
      If Y >= 2003 Then HAddDay(MondayBefore(Y, 5, 25), True, 'Journ'#130'e nationale des patriotes|Patri.')
      Else If Y >= 1918 Then HAddDay(MondayBefore(Y, 5, 25), True, 'F'#136'te de Dollard|Doll.');
      If Y >= 1977 Then HAddDay(ToJdn(Y, 6, 24), True, 'F'#136'te nationale du Qu'#130'bec|F.nat.')
      Else If Y >= 1834 Then HAddDay(ToJdn(Y, 6, 24), True, 'Saint-Jean-Baptiste|St-J-B');
      If Y >= 1983 Then HAddDay(ToJdn(Y, 7, 1), True, 'F'#136'te du Canada|Canada')
      Else If Y >= 1879 Then HAddDay(ToJdn(Y, 7, 1), True, 'F'#136'te du Dominion|Domin.');
      If Y >= 1894 Then HAddDay(NthWeekday(Y, 9, 1, 1), True, 'F'#136'te du Travail|Trav.');
      If Y >= 1957 Then HAddDay(NthWeekday(Y, 10, 1, 2), True, 'Action de gr'#131'ce|A.gr'#131'.');
    End;
    1 :
    Begin
      HAddDay(E - 2, True, 'Vendredi saint|V.st');
      If Y >= 1952 Then HAddDay(MondayBefore(Y, 5, 25), True, 'F'#136'te de Victoria|Vict.');
      If Y >= 1983 Then HAddDay(ToJdn(Y, 7, 1), True, 'F'#136'te du Canada|Canada')
      Else If Y >= 1879 Then HAddDay(ToJdn(Y, 7, 1), True, 'F'#136'te du Dominion|Domin.');
      If Y >= 1894 Then HAddDay(NthWeekday(Y, 9, 1, 1), True, 'F'#136'te du Travail|Trav.');
      If Y >= 2021 Then HAddDay(ToJdn(Y, 9, 30), True, 'V'#130'rit'#130' et r'#130'conciliation|V'#130'rit'#130');
      If Y >= 1957 Then HAddDay(NthWeekday(Y, 10, 1, 2), True, 'Action de gr'#131'ce|A.gr'#131'.');
      If Y >= 1931 Then HAddDay(ToJdn(Y, 11, 11), True, 'Jour du Souvenir|Souv.');
      HAddDay(ToJdn(Y, 12, 26), True, 'Lendemain de No'#137'l|L.No'#137'l');
    End;
    2 :
    Begin
      If Y >= 1947 Then HAddDay(ToJdn(Y, 5, 1), True, 'F'#136'te du Travail|Trav.');
      If Y >= 1946 Then HAddDay(ToJdn(Y, 5, 8), True, 'Victoire 1945|8 mai');
      HAddDay(E + 39, True, 'Ascension|Ascen.');
      HAddDay(E + 49, False, 'Pentec'#147'te|Pent.');
      HAddDay(E + 50, True, 'Lundi de Pentec'#147'te|L.Pent');
      If Y >= 1880 Then HAddDay(ToJdn(Y, 7, 14), True, 'F'#136'te nationale|F.nat.');
      HAddDay(ToJdn(Y, 8, 15), True, 'Assomption|Assom.');
      HAddDay(ToJdn(Y, 11, 1), True, 'Toussaint|Touss.');
      If Y >= 1922 Then HAddDay(ToJdn(Y, 11, 11), True, 'Armistice 1918|Armis.');
    End;
  End;
End;

{ nom du jour ferie (ou de la fete) du jour J ; Off : ferie }
Function HolidayOf(J : LongInt; Var Off : Boolean) : String;
Var K : LongInt;
Begin
  HolidayOf := ''; Off := False;
  If Region > 2 Then Exit;
  BuildHol(YearOf(J), Region);
  For K := 0 To HolN - 1 Do
    If HolJ[K] = J Then
    Begin
      HolidayOf := HolNm[K];
      Off := HolOff[K];
      Exit;
    End;
End;

{ nom abrege (cases de la vue Mois) }
Function HolShort(J : LongInt) : String;
Var K : LongInt;
Begin
  HolShort := '';
  If Region > 2 Then Exit;
  BuildHol(YearOf(J), Region);
  For K := 0 To HolN - 1 Do
    If HolJ[K] = J Then
    Begin
      HolShort := HolSh[K];
      Exit;
    End;
End;

Function IsHoliday(J : LongInt) : Boolean;
Var Off : Boolean; S : String;
Begin
  S := HolidayOf(J, Off);
  IsHoliday := Off;
End;

{ jours ouvrables (lundi a vendredi, sans les feries) dans [J1, J2[ ;
  -1 si l'intervalle depasse 400 ans }
Function WorkDaysHol(J1, J2 : LongInt) : LongInt;
Var N, Y, Y1, Y2, K, R : LongInt;
Begin
  N := WorkDays(J1, J2);
  If J2 - J1 > 146097 Then
  Begin
    WorkDaysHol := -1;
    Exit;
  End;
  If (J2 > J1) And (Region <= 2) Then
  Begin
    Y1 := YearOf(J1); Y2 := YearOf(J2 - 1);
    For Y := Y1 To Y2 Do
    Begin
      BuildHol(Y, Region);
      For K := 0 To HolN - 1 Do
        If HolOff[K] And (HolJ[K] >= J1) And (HolJ[K] < J2) Then
        Begin
          R := WeekDay(HolJ[K]);
          If (R >= 1) And (R <= 5) Then Dec(N);
        End;
    End;
  End;
  WorkDaysHol := N;
End;

{ ------------------------------------------------- phases de la lune }

{ angle en degres -> radians, ramene d'abord a un tour }
Function Rad(Dg : Double) : Double;
Var X : Double;
Begin
  X := Dg / 360.0;
  X := (X - Int(X)) * 360.0;
  Rad := X * Pi / 180.0;
End;

{ instant (jour julien) de la phase Ph (0 nouvelle lune, 1 premier
  quartier, 2 pleine lune, 3 dernier quartier) de la lunaison K comptee
  depuis la nouvelle lune du 6 janvier 2000 (Meeus, chapitre 49) }
Function PhaseJde(K : Double; Ph : LongInt) : Double;
Var T, T2, JD, E, M, Mp, F, Om, C, W : Double;
Begin
  K := K + Ph * 0.25;
  T := K / 1236.85; T2 := T * T;
  JD := 2451550.09766 + LunarMonth * K;
  JD := JD + 0.00015437 * T2;
  JD := JD - 0.00000015 * T2 * T;
  E := 1.0 - 0.002516 * T - 0.0000074 * T2;
  M := Rad(2.5534 + 29.1053567 * K - 0.0000014 * T2);
  Mp := Rad(201.5643 + 385.81693528 * K + 0.0107582 * T2 + 0.00001238 * T2 * T);
  F := Rad(160.7108 + 390.67050284 * K - 0.0016118 * T2 - 0.00000227 * T2 * T);
  Om := Rad(124.7746 - 1.56375588 * K + 0.0020672 * T2);
  If (Ph = 0) Or (Ph = 2) Then
  Begin
    If Ph = 0 Then
    Begin
      C := -0.40720 * Sin(Mp);
      C := C + 0.17241 * E * Sin(M);
      C := C + 0.01608 * Sin(2 * Mp);
      C := C + 0.01039 * Sin(2 * F);
      C := C + 0.00739 * E * Sin(Mp - M);
      C := C - 0.00514 * E * Sin(Mp + M);
      C := C + 0.00208 * E * E * Sin(2 * M);
    End
    Else
    Begin
      C := -0.40614 * Sin(Mp);
      C := C + 0.17302 * E * Sin(M);
      C := C + 0.01614 * Sin(2 * Mp);
      C := C + 0.01043 * Sin(2 * F);
      C := C + 0.00734 * E * Sin(Mp - M);
      C := C - 0.00515 * E * Sin(Mp + M);
      C := C + 0.00209 * E * E * Sin(2 * M);
    End;
    C := C - 0.00111 * Sin(Mp - 2 * F);
    C := C - 0.00057 * Sin(Mp + 2 * F);
    C := C + 0.00056 * E * Sin(2 * Mp + M);
    C := C - 0.00042 * Sin(3 * Mp);
    C := C + 0.00042 * E * Sin(M + 2 * F);
    C := C + 0.00038 * E * Sin(M - 2 * F);
    C := C - 0.00024 * E * Sin(2 * Mp - M);
    C := C - 0.00017 * Sin(Om);
    C := C - 0.00007 * Sin(Mp + 2 * M);
    C := C + 0.00004 * Sin(2 * Mp - 2 * F);
    C := C + 0.00004 * Sin(3 * M);
    C := C + 0.00003 * Sin(Mp + M - 2 * F);
    C := C + 0.00003 * Sin(2 * Mp + 2 * F);
    C := C - 0.00003 * Sin(Mp + M + 2 * F);
    C := C + 0.00003 * Sin(Mp - M + 2 * F);
    C := C - 0.00002 * Sin(Mp - M - 2 * F);
    C := C - 0.00002 * Sin(3 * Mp + M);
    C := C + 0.00002 * Sin(4 * Mp);
  End
  Else
  Begin
    C := -0.62801 * Sin(Mp);
    C := C + 0.17172 * E * Sin(M);
    C := C - 0.01183 * E * Sin(Mp + M);
    C := C + 0.00862 * Sin(2 * Mp);
    C := C + 0.00804 * Sin(2 * F);
    C := C + 0.00454 * E * Sin(Mp - M);
    C := C + 0.00204 * E * E * Sin(2 * M);
    C := C - 0.00180 * Sin(Mp - 2 * F);
    C := C - 0.00070 * Sin(Mp + 2 * F);
    C := C - 0.00040 * Sin(3 * Mp);
    C := C - 0.00034 * E * Sin(2 * Mp - M);
    C := C + 0.00032 * E * Sin(M + 2 * F);
    C := C + 0.00032 * E * Sin(M - 2 * F);
    C := C - 0.00028 * E * E * Sin(Mp + 2 * M);
    C := C + 0.00027 * E * Sin(2 * Mp + M);
    C := C - 0.00017 * Sin(Om);
    C := C - 0.00005 * Sin(Mp - M - 2 * F);
    C := C + 0.00004 * Sin(2 * Mp + 2 * F);
    C := C - 0.00004 * Sin(Mp + M + 2 * F);
    C := C + 0.00004 * Sin(Mp - 2 * M);
    C := C + 0.00003 * Sin(Mp + M - 2 * F);
    C := C + 0.00003 * Sin(3 * M);
    C := C + 0.00002 * Sin(2 * Mp - 2 * F);
    C := C + 0.00002 * Sin(Mp - M + 2 * F);
    C := C - 0.00002 * Sin(3 * Mp + M);
    W := 0.00306 - 0.00038 * E * Cos(M);
    W := W + 0.00026 * Cos(Mp);
    W := W - 0.00002 * Cos(Mp - M);
    W := W + 0.00002 * Cos(Mp + M);
    W := W + 0.00002 * Cos(2 * F);
    If Ph = 1 Then C := C + W Else C := C - W;
  End;
  PhaseJde := JD + C;
End;

Procedure Lunation(K : LongInt);
Var P : LongInt;
Begin
  If LcOk And (LcK = K) Then Exit;
  For P := 0 To 3 Do LcT[P] := PhaseJde(K, P);
  LcT[4] := PhaseJde(K + 1, 0);
  LcK := K; LcOk := True;
End;

{ lune du jour J : Kind = phase principale qui a lieu ce jour-la (-1 :
  aucune) et minute (temps universel), Age en jours depuis la nouvelle
  lune (a midi), Ill = fraction eclairee en % }
Procedure DayMoon(J : LongInt; Var Kind, Mn : LongInt; Var Age, Ill : Double);
Var K, P : LongInt; X : Double;
Begin
  X := J;
  K := Floor((X - 2451550.09766) / LunarMonth);
  Lunation(K);
  While LcT[0] > X Do
  Begin
    Dec(K);
    Lunation(K);
  End;
  While LcT[4] <= X Do
  Begin
    Inc(K);
    Lunation(K);
  End;
  Kind := -1; Mn := 0;
  For P := 0 To 4 Do
    If (LcT[P] >= X - 0.5) And (LcT[P] < X + 0.5) Then
    Begin
      Kind := P Mod 4;
      Mn := Trunc((LcT[P] - (X - 0.5)) * 1440.0);
      If Mn > 1439 Then Mn := 1439;
      If Mn < 0 Then Mn := 0;
    End;
  Age := X - LcT[0];
  Ill := (1.0 - Cos(2.0 * Pi * Age / LunarMonth)) * 50.0;
End;

{ nom de la phase (phase principale du jour, sinon entre deux phases) }
Function MoonName(J : LongInt) : String;
Var Kind, Mn : LongInt; Age, Ill : Double;
Begin
  DayMoon(J, Kind, Mn, Age, Ill);
  If Kind >= 0 Then MoonName := PhaseN[Kind]
  Else If J < LcT[1] Then MoonName := 'Premier croissant'
  Else If J < LcT[2] Then MoonName := 'Gibbeuse croissante'
  Else If J < LcT[3] Then MoonName := 'Gibbeuse d'#130'croissante'
  Else MoonName := 'Dernier croissant';
End;

{ ------------------------------------------------------ texte des dates }

Function DayNum(D : LongInt) : String;
Begin
  If D = 1 Then DayNum := '1er' Else DayNum := IStr(D);
End;

Function YStr(Y : LongInt) : String;
Begin
  YStr := IStr(Y);
End;

{ "mardi 15 decembre 2026" }
Function LongDate(J : LongInt) : String;
Var Y, M, D : LongInt;
Begin
  FromJdn(J, Y, M, D);
  LongDate := DayN[WeekDay(J)] + ' ' + DayNum(D) + ' ' + MonthN[M] + ' ' + YStr(Y);
End;

{ "15 decembre 2026" }
Function MidDate(J : LongInt) : String;
Var Y, M, D : LongInt;
Begin
  FromJdn(J, Y, M, D);
  MidDate := DayNum(D) + ' ' + MonthN[M] + ' ' + YStr(Y);
End;

{ "15/12/2026" }
Function ShortDate(J : LongInt) : String;
Var Y, M, D : LongInt;
Begin
  FromJdn(J, Y, M, D);
  ShortDate := Pad0(D, 2) + '/' + Pad0(M, 2) + '/' + Pad0(Y, 4);
End;

{ "2026-12-15" }
Function IsoDate(J : LongInt) : String;
Var Y, M, D : LongInt;
Begin
  FromJdn(J, Y, M, D);
  IsoDate := Pad0(Y, 4) + '-' + Pad0(M, 2) + '-' + Pad0(D, 2);
End;

Function TimeStr(Mn : LongInt) : String;
Begin
  If Mn < 0 Then TimeStr := '' Else TimeStr := Pad0(Mn Div 60, 2) + ':' + Pad0(Mn Mod 60, 2);
End;

{ ecart avec aujourd'hui en clair }
Function RelText(J : LongInt) : String;
Var N : LongInt;
Begin
  N := J - TodayJ;
  If N = 0 Then RelText := 'aujourd''hui'
  Else If N = 1 Then RelText := 'demain'
  Else If N = -1 Then RelText := 'hier'
  Else If N > 0 Then RelText := 'dans ' + NStr(N) + ' jours'
  Else RelText := 'il y a ' + NStr(-N) + ' jours';
End;

{ mois : nombre (1 a 12) ou nom (au moins 3 lettres, sans ambiguite) }
Function ParseMonth(S : String) : LongInt;
Var Ok : Boolean; V, K, N, R : LongInt;
Begin
  ParseMonth := 0;
  S := Trim(S);
  V := SVal(S, Ok);
  If Ok Then
  Begin
    If (V >= 1) And (V <= 12) Then ParseMonth := V;
    Exit;
  End;
  S := Fold(S);
  If Length(S) < 3 Then Exit;
  N := 0; R := 0;
  For K := 1 To 12 Do
    If Copy(MonthU[K], 1, Length(S)) = S Then
    Begin
      Inc(N);
      R := K;
    End;
  If N = 1 Then ParseMonth := R;
End;

{ heure "HH:MM", "HHhMM", "HH" ; -1 : aucune ; -2 : invalide }
Function ParseTime(S : String) : LongInt;
Var P, H, M : LongInt; Ok, Ok2 : Boolean;
Begin
  S := Trim(S);
  ParseTime := -1;
  If S = '' Then Exit;
  ParseTime := -2;
  P := Pos(':', S);
  If P = 0 Then P := Pos('h', S);
  If P = 0 Then P := Pos('H', S);
  If P = 0 Then
  Begin
    H := SVal(S, Ok); M := 0; Ok2 := True;
  End
  Else
  Begin
    H := SVal(Copy(S, 1, P - 1), Ok);
    If P = Length(S) Then
    Begin
      M := 0; Ok2 := True;
    End
    Else M := SVal(Copy(S, P + 1, 255), Ok2);
  End;
  If Ok And Ok2 And (H >= 0) And (H <= 23) And (M >= 0) And (M <= 59) Then ParseTime := H * 60 + M;
End;

{ date du jour (DosGetDateTime) }
Function GetToday : LongInt;
Var T : Array[0..15] Of Byte; Y : LongInt;
Begin
  FillChar(T, SizeOf(T), 0);
  Dummy := DosGetDateTime(LongInt(@T));
  Y := T[6] + T[7] * 256;
  If ValidDate(Y, T[5], T[4]) Then GetToday := ToJdn(Y, T[5], T[4])
  Else GetToday := ToJdn(2026, 1, 1);
End;

{ ------------------------------------------------------------ evenements }

Procedure EvSetDate(I, J : LongInt);
Var Y : LongInt;
Begin
  EvJ[I] := J;
  FromJdn(J, Y, EvM[I], EvD[I]);
End;

{ l'evenement I a-t-il lieu le jour J ? }
Function EvOn(I, J : LongInt) : Boolean;
Var Y, M, D : LongInt;
Begin
  EvOn := False;
  If J < EvJ[I] Then Exit;
  Case EvR[I] Of
    0 : EvOn := J = EvJ[I];
    1 : EvOn := (J - EvJ[I]) Mod 7 = 0;
    2, 3 :
    Begin
      FromJdn(J, Y, M, D);
      If EvR[I] = 2 Then EvOn := D = EvD[I]
      Else EvOn := (D = EvD[I]) And (M = EvM[I]);
    End;
  End;
End;

{ evenements du jour J, tries par heure (sans heure d'abord) }
Procedure DayEvents(J : LongInt);
Var I, K, T : LongInt;
Begin
  DeN := 0;
  For I := 0 To EvN - 1 Do
    If (DeN < 64) And EvOn(I, J) Then
    Begin
      K := DeN;
      While (K > 0) And (EvT[DeIdx[K - 1]] > EvT[I]) Do
      Begin
        DeIdx[K] := DeIdx[K - 1];
        Dec(K);
      End;
      DeIdx[K] := I;
      Inc(DeN);
    End;
  T := 0;
End;

Function HasEvents(J : LongInt) : Boolean;
Var I : LongInt;
Begin
  HasEvents := False;
  For I := 0 To EvN - 1 Do
    If EvOn(I, J) Then
    Begin
      HasEvents := True;
      Exit;
    End;
End;

{ texte d'un evenement : "09:30 Dentiste" }
Function EvLine(I : LongInt) : String;
Begin
  If EvT[I] >= 0 Then EvLine := TimeStr(EvT[I]) + ' ' + EvTx[I] Else EvLine := EvTx[I];
End;

Procedure LoadEvents;
Var H, Act, N, K, P1, P2, P3, Y, M, D, T, R : LongInt; S, U : String; Ok1, Ok2, Ok3 : Boolean;

  Procedure Line;
  Begin
    If (Length(S) < 16) Or (S[1] = ';') Or (EvN >= MaxEv) Then Exit;
    Y := SVal(Copy(S, 1, 4), Ok1); M := SVal(Copy(S, 6, 2), Ok2); D := SVal(Copy(S, 9, 2), Ok3);
    If Not (Ok1 And Ok2 And Ok3) Or Not ValidDate(Y, M, D) Then Exit;
    P1 := 11;
    If S[P1] <> ';' Then Exit;
    U := Copy(S, P1 + 1, 255);
    P2 := Pos(';', U);
    If P2 = 0 Then Exit;
    T := ParseTime(Copy(U, 1, P2 - 1));
    If T < 0 Then T := -1;
    U := Copy(U, P2 + 1, 255);
    P3 := Pos(';', U);
    If P3 <> 2 Then Exit;
    R := Pos(UpStr(U[1]), RepC) - 1;
    If R < 0 Then R := 0;
    U := Copy(U, 3, 60);
    If Trim(U) = '' Then Exit;
    EvSetDate(EvN, ToJdn(Y, M, D));
    EvT[EvN] := T; EvR[EvN] := R; EvTx[EvN] := U;
    Inc(EvN);
  End;

Begin
  EvN := 0;
  H := 0; Act := 0;
  If DosOpen(Z(EvFile), LongInt(@H), LongInt(@Act), 0, 0, 1, $40, 0) <> 0 Then Exit;
  N := 0;
  Dummy := DosRead(H, LongInt(@IoBuf), SizeOf(IoBuf), LongInt(@N));
  Dummy := DosClose(H);
  If (N < 0) Or (N > SizeOf(IoBuf)) Then N := 0;
  S := '';
  For K := 0 To N - 1 Do
  Begin
    If (IoBuf[K] = 13) Or (IoBuf[K] = 10) Then
    Begin
      Line;
      S := '';
    End
    Else If Length(S) < 250 Then S := S + Chr(IoBuf[K]);
  End;
  Line;
End;

Procedure IoPut(S : String);
Var I : LongInt;
Begin
  For I := 1 To Length(S) Do
    If IoLen < SizeOf(IoBuf) - 2 Then
    Begin
      IoBuf[IoLen] := Ord(S[I]);
      Inc(IoLen);
    End;
  IoBuf[IoLen] := 13; IoBuf[IoLen + 1] := 10; IoLen := IoLen + 2;
End;

Function WriteFile(Name : String) : Boolean;
Var H, Act, K : LongInt;
Begin
  WriteFile := False;
  H := 0; Act := 0;
  If DosOpen(Z(Name), LongInt(@H), LongInt(@Act), IoLen, 0, $12, $41, 0) <> 0 Then Exit;
  K := 0;
  If DosWrite(H, LongInt(@IoBuf), IoLen, LongInt(@K)) = 0 Then WriteFile := K = IoLen;
  Dummy := DosClose(H);
End;

Procedure SaveEvents;
Var I : LongInt; T : String;
Begin
  If TestMode Then Exit;
  IoLen := 0;
  IoPut('; CALENDAR.DAT - evenements du Calendrier d''OS2-Zero');
  IoPut('; AAAA-MM-JJ;HH:MM;R;texte (R : N aucune, H hebdomadaire, M mensuelle, A annuelle)');
  For I := 0 To EvN - 1 Do
  Begin
    If EvT[I] >= 0 Then T := TimeStr(EvT[I]) Else T := '--:--';
    IoPut(IsoDate(EvJ[I]) + ';' + T + ';' + RepC[EvR[I] + 1] + ';' + EvTx[I]);
  End;
  If Not WriteFile(EvFile) Then
    Dummy := WinMessageBox(HWND_DESKTOP, Frame, Z('Impossible d''enregistrer ' + EvFile + '.'),
                           Z2('Calendrier'), 0, MB_OK Or MB_WARNING Or MB_MOVEABLE);
End;

Procedure DelEvent(I : LongInt);
Var K : LongInt;
Begin
  If (I < 0) Or (I >= EvN) Then Exit;
  For K := I To EvN - 2 Do
  Begin
    EvJ[K] := EvJ[K + 1]; EvT[K] := EvT[K + 1]; EvR[K] := EvR[K + 1];
    EvD[K] := EvD[K + 1]; EvM[K] := EvM[K + 1]; EvTx[K] := EvTx[K + 1];
  End;
  Dec(EvN);
End;

{ ------------------------------------------------- reglages (OS2.INI) }

Function CfgGet(K : String) : String;
Var B : Array[0..63] Of Byte;
Begin
  B[0] := 0;
  Dummy := PrfQueryProfileString(-1, Z(IniApp), Z2(K), 0, LongInt(@B), 60);
  CfgGet := GetZ(LongInt(@B));
End;

Procedure CfgPut(K, V : String);
Begin
  Dummy := PrfWriteProfileString(-1, Z(IniApp), Z2(K), Z3(V));
End;

Function CfgInt(K : String; Df, Lo, Hi : LongInt) : LongInt;
Var V : LongInt; Ok : Boolean;
Begin
  V := SVal(CfgGet(K), Ok);
  If (Not Ok) Or (V < Lo) Or (V > Hi) Then V := Df;
  CfgInt := V;
End;

Procedure LoadCfg;
Begin
  View := CfgInt('View', vMonth, 0, 2);
  FirstDay := CfgInt('FirstDay', 0, 0, 1);
  Region := CfgInt('Region', 0, 0, 3);
  ShowWk := CfgInt('WeekNum', 1, 0, 1) = 1;
  ShowMoon := CfgInt('Moon', 1, 0, 1) = 1;
  ShowHol := CfgInt('Holidays', 1, 0, 1) = 1;
End;

Procedure SaveCfg;
Begin
  CfgPut('View', IStr(View));
  CfgPut('FirstDay', IStr(FirstDay));
  CfgPut('Region', IStr(Region));
  CfgPut('WeekNum', IStr(Ord(ShowWk)));
  CfgPut('Moon', IStr(Ord(ShowMoon)));
  CfgPut('Holidays', IStr(Ord(ShowHol)));
End;

{ --------------------------------------- calendrier en texte (cal) }

Var
  MLin : Array[0..7] Of String[22];

{ un mois en 8 lignes de 20 caracteres (comme la commande cal) }
Procedure MonthLines(Y, M : LongInt);
Var J0, J, K, R, C, D : LongInt; S : String;
Begin
  S := MonthN[M] + ' ' + YStr(Y);
  K := (20 - Length(S)) Div 2;
  MLin[0] := PadR(PadL('', K) + S, 20);
  S := '';
  For C := 0 To 6 Do
  Begin
    If C > 0 Then S := S + ' ';
    S := S + DayI[(C + FirstDay) Mod 7];
  End;
  MLin[1] := S;
  J0 := WeekStart(ToJdn(Y, M, 1));
  For R := 0 To 5 Do
  Begin
    S := '';
    For C := 0 To 6 Do
    Begin
      J := J0 + R * 7 + C;
      If C > 0 Then S := S + ' ';
      If MonthOf(J) = M Then
      Begin
        D := DayOf(J);
        S := S + PadL(IStr(D), 2);
      End
      Else S := S + '  ';
    End;
    MLin[R + 2] := S;
  End;
End;

Procedure ClipReset;
Begin
  ClipLen := 0;
  ClipBuf[0] := 0;
End;

Procedure ClipAdd(S : String);
Var I : LongInt;
Begin
  { espaces de fin retires }
  While (Length(S) > 0) And (S[Length(S)] = ' ') Do Delete(S, Length(S), 1);
  For I := 1 To Length(S) Do
    If ClipLen < SizeOf(ClipBuf) - 3 Then
    Begin
      ClipBuf[ClipLen] := Ord(S[I]);
      Inc(ClipLen);
    End;
  If ClipLen < SizeOf(ClipBuf) - 3 Then
  Begin
    ClipBuf[ClipLen] := 13; ClipBuf[ClipLen + 1] := 10; ClipLen := ClipLen + 2;
  End;
  ClipBuf[ClipLen] := 0;
End;

Procedure ClipMonth(Y, M : LongInt);
Var R : LongInt;
Begin
  MonthLines(Y, M);
  For R := 0 To 7 Do ClipAdd(MLin[R]);
End;

Procedure ClipYear(Y : LongInt);
Var Q, R, K : LongInt; S, T : String;
Begin
  T := YStr(Y);
  ClipAdd(PadL('', (64 - Length(T)) Div 2) + T);
  ClipAdd('');
  For Q := 0 To 3 Do
  Begin
    For R := 0 To 7 Do
    Begin
      S := '';
      For K := 1 To 3 Do
      Begin
        MonthLines(Y, Q * 3 + K);
        If K > 1 Then S := S + '  ';
        S := S + PadR(MLin[R], 20);
      End;
      ClipAdd(S);
    End;
  End;
End;

{ texte dans le presse-papiers de PM (CF_TEXT, CFI_POINTER : PM copie) }
Procedure ClipSend;
Begin
  If WinOpenClipbrd(Hab) <> 0 Then
  Begin
    Dummy := WinEmptyClipbrd(Hab);
    Dummy := WinSetClipbrdData(Hab, LongInt(@ClipBuf), 1, $400);
    Dummy := WinCloseClipbrd(Hab);
  End;
End;

{ ------------------------------------------------------------ dessin }

Procedure GLine(Hps, X1, Y1, X2, Y2, C : LongInt);
Var P : Array[0..1] Of LongInt;
Begin
  Dummy := GpiSetColor(Hps, C);
  P[0] := X1; P[1] := CliH - 1 - Y1;
  Dummy := GpiMove(Hps, LongInt(@P));
  P[0] := X2; P[1] := CliH - 1 - Y2;
  Dummy := GpiLine(Hps, LongInt(@P));
End;

{ rectangle plein : X1..X2-1, Y1..Y2-1 (Y vers le bas) }
Procedure Fill(Hps, X1, Y1, X2, Y2, C : LongInt);
Var Rc : Array[0..3] Of LongInt;
Begin
  If (X2 <= X1) Or (Y2 <= Y1) Then Exit;
  Rc[0] := X1; Rc[1] := CliH - Y2; Rc[2] := X2; Rc[3] := CliH - Y1;
  Dummy := WinFillRect(Hps, LongInt(@Rc), C);
End;

{ cadre d'un pixel : haut et gauche Lt, bas et droite Dk (bornes incluses) }
Procedure Bevel(Hps, X1, Y1, X2, Y2, Lt, Dk : LongInt);
Begin
  GLine(Hps, X1, Y2, X1, Y1, Lt); GLine(Hps, X1, Y1, X2, Y1, Lt);
  GLine(Hps, X1 + 1, Y2, X2, Y2, Dk); GLine(Hps, X2, Y2, X2, Y1 + 1, Dk);
End;

Procedure Frame1(Hps, X1, Y1, X2, Y2, C : LongInt);
Begin
  Bevel(Hps, X1, Y1, X2, Y2, C, C);
End;

{ champ en creux de PM }
Procedure Sunken(Hps, X1, Y1, X2, Y2 : LongInt);
Begin
  Bevel(Hps, X1, Y1, X2, Y2, CLR_DARKGRAY, CLR_WHITE);
  Bevel(Hps, X1 + 1, Y1 + 1, X2 - 1, Y2 - 1, CLR_BLACK, CLR_PALEGRAY);
End;

Procedure DrawText(Hps, X1, Y1, X2, Y2 : LongInt; S : String; Fg, Bg, Fl : LongInt);
Var Rc : Array[0..3] Of LongInt;
Begin
  If S = '' Then Exit;
  PutZ(LongInt(@TxtBuf), S);
  Rc[0] := X1; Rc[1] := CliH - Y2; Rc[2] := X2; Rc[3] := CliH - Y1;
  Dummy := WinDrawText(Hps, Length(S), LongInt(@TxtBuf), LongInt(@Rc), Fg, Bg, Fl);
End;

{ texte d'une ligne de 16 points a partir de (X, Y), N caracteres au plus }
Procedure TextAt(Hps, X, Y : LongInt; S : String; N, Fg, Bg : LongInt);
Begin
  If Length(S) > N Then S := Copy(S, 1, N);
  DrawText(Hps, X, Y, X + Length(S) * 8, Y + 16, S, Fg, Bg, DT_LEFT);
End;

{ symbole de la lune (rayon R) : 0 nouvelle, 1 premier quartier (moitie
  droite eclairee), 2 pleine, 3 dernier quartier }
Procedure MoonIcon(Hps, Cx, Cy, R, Kind : LongInt);
Var Dy, W, Lt, Dk, Y : LongInt;
Begin
  Lt := CLR_YELLOW; Dk := CLR_DARKGRAY;
  For Dy := -R To R Do
  Begin
    W := Trunc(Sqrt(R * R - Dy * Dy) + 0.3);
    Y := Cy + Dy;
    Fill(Hps, Cx - W, Y, Cx + W + 1, Y + 1, CLR_BLACK);
    If (Dy > -R) And (Dy < R) And (W >= 1) Then
      Case Kind Of
        0 : Fill(Hps, Cx - W + 1, Y, Cx + W, Y + 1, Dk);
        1 :
        Begin
          Fill(Hps, Cx - W + 1, Y, Cx, Y + 1, Dk);
          Fill(Hps, Cx, Y, Cx + W, Y + 1, Lt);
        End;
        2 : Fill(Hps, Cx - W + 1, Y, Cx + W, Y + 1, Lt);
        3 :
        Begin
          Fill(Hps, Cx - W + 1, Y, Cx + 1, Y + 1, Lt);
          Fill(Hps, Cx + 1, Y, Cx + W, Y + 1, Dk);
        End;
      End;
  End;
End;

{ --- barre des boutons }

Const
  NNav = 8;
  NavX : Array[0..NNav - 1] Of LongInt = (6, 38, 278, 310, 346, 452, 498, 568);
  NavW : Array[0..NNav - 1] Of LongInt = (30, 30, 30, 30, 100, 44, 68, 46);
  NavCmd : Array[0..NNav - 1] Of LongInt = (cmPrevY, cmPrev, cmNext, cmNextY, cmToday, cmMonth, cmWeek, cmYear);
  NavY1 = 4; NavY2 = 26;

Function NavText(I : LongInt) : String;
Begin
  Case I Of
    0 : NavText := '<<';
    1 : NavText := '<';
    2 : NavText := '>';
    3 : NavText := '>>';
    4 : NavText := 'Aujourd''hui';
    5 : NavText := 'Mois';
    6 : NavText := 'Semaine';
  Else
    NavText := 'Ann'#130'e';
  End;
End;

Function NavOn(I : LongInt) : Boolean;
Begin
  NavOn := ((I = 5) And (View = vMonth)) Or ((I = 6) And (View = vWeek)) Or ((I = 7) And (View = vYear));
End;

Procedure DrawNavBtn(Hps, I : LongInt);
Var Dn : Boolean; X1, Y1, X2, Y2, D : LongInt;
Begin
  Dn := ((Pressed = I) And (Hot = I)) Or NavOn(I);
  X1 := NavX[I]; Y1 := NavY1; X2 := NavX[I] + NavW[I] - 1; Y2 := NavY2;
  Fill(Hps, X1, Y1, X2 + 1, Y2 + 1, CLR_PALEGRAY);
  If Dn Then
  Begin
    Bevel(Hps, X1, Y1, X2, Y2, CLR_BLACK, CLR_WHITE);
    Bevel(Hps, X1 + 1, Y1 + 1, X2 - 1, Y2 - 1, CLR_DARKGRAY, CLR_PALEGRAY);
  End
  Else
  Begin
    Bevel(Hps, X1, Y1, X2, Y2, CLR_WHITE, CLR_BLACK);
    Bevel(Hps, X1 + 1, Y1 + 1, X2 - 1, Y2 - 1, CLR_PALEGRAY, CLR_DARKGRAY);
  End;
  D := Ord(Dn);
  If NavOn(I) Then
    DrawText(Hps, X1 + 2 + D, Y1 + 2 + D, X2 - 1 + D, Y2 - 1 + D, NavText(I), CLR_DARKBLUE, CLR_PALEGRAY,
             DT_CENTER Or DT_VCENTER)
  Else
    DrawText(Hps, X1 + 2 + D, Y1 + 2 + D, X2 - 1 + D, Y2 - 1 + D, NavText(I), CLR_BLACK, CLR_PALEGRAY,
             DT_CENTER Or DT_VCENTER);
End;

Function PeriodTitle : String;
Var Y, M, D, WY, WN : LongInt;
Begin
  FromJdn(SelJ, Y, M, D);
  Case View Of
    vWeek :
    Begin
      IsoWeek(SelJ, WY, WN);
      PeriodTitle := 'Semaine ' + IStr(WN) + ' - ' + YStr(WY);
    End;
    vYear : PeriodTitle := YStr(Y);
  Else
    PeriodTitle := Cap(MonthN[M]) + ' ' + YStr(Y);
  End;
End;

Procedure PaintNav(Hps : LongInt);
Var I : LongInt;
Begin
  For I := 0 To NNav - 1 Do DrawNavBtn(Hps, I);
  Fill(Hps, 72, NavY1 + 2, 276, NavY2 - 1, CLR_WHITE);
  Sunken(Hps, 70, NavY1, 276, NavY2);
  DrawText(Hps, 72, NavY1 + 2, 274, NavY2 - 1, PeriodTitle, CLR_DARKBLUE, CLR_WHITE, DT_CENTER Or DT_VCENTER);
  GLine(Hps, 0, NavH, CliW - 1, NavH, CLR_DARKGRAY);
  GLine(Hps, 0, NavH + 1, CliW - 1, NavH + 1, CLR_WHITE);
End;

Function HitNav(X, Y : LongInt) : LongInt;
Var I, R : LongInt;
Begin
  R := -1;
  If (Y >= NavY1) And (Y <= NavY2) Then
    For I := 0 To NNav - 1 Do
      If (X >= NavX[I]) And (X < NavX[I] + NavW[I]) Then R := I;
  HitNav := R;
End;

{ couleur du numero d'un jour : ferie ou dimanche en rouge fonce }
Function DayColor(J : LongInt; InMonth : Boolean) : LongInt;
Begin
  If Not InMonth Then DayColor := CLR_DARKGRAY
  Else If ShowHol And IsHoliday(J) Then DayColor := CLR_RED
  Else If WeekDay(J) = 0 Then DayColor := CLR_DARKRED
  Else DayColor := CLR_BLACK;
End;

{ --- vue Mois }

Function MonthStartJ : LongInt;
Begin
  MonthStartJ := WeekStart(ToJdn(YearOf(SelJ), MonthOf(SelJ), 1));
End;

Procedure PaintMonth(Hps : LongInt);
Var J0, J, R, C, X, Y, M, Fg, Bg, Kind, Mn, K, L, NL, Tot : LongInt;
    Age, Ill : Double; Hn : String; Off, InM : Boolean;
    It : Array[0..3] Of String[40];
    ItC : Array[0..3] Of LongInt;
Begin
  M := MonthOf(SelJ);
  J0 := MonthStartJ;
  { en-tete des jours }
  Fill(Hps, GX0, GHY, GX0 + WkW + 7 * GCW, GHY + GHH, CLR_PALEGRAY);
  If ShowWk Then
  Begin
    Bevel(Hps, GX0, GHY, GX0 + WkW - 1, GHY + GHH - 1, CLR_WHITE, CLR_DARKGRAY);
    DrawText(Hps, GX0, GHY + 1, GX0 + WkW, GHY + GHH - 1, 'Sem', CLR_DARKBLUE, CLR_PALEGRAY, DT_CENTER Or DT_VCENTER);
  End;
  For C := 0 To 6 Do
  Begin
    X := GX0 + WkW + C * GCW;
    Bevel(Hps, X, GHY, X + GCW - 1, GHY + GHH - 1, CLR_WHITE, CLR_DARKGRAY);
    K := (C + FirstDay) Mod 7;
    If K = 0 Then Fg := CLR_DARKRED Else Fg := CLR_BLACK;
    DrawText(Hps, X, GHY + 1, X + GCW, GHY + GHH - 1, DayA[K], Fg, CLR_PALEGRAY, DT_CENTER Or DT_VCENTER);
  End;
  For R := 0 To 5 Do
  Begin
    Y := GRY + R * GRH;
    { numero de semaine ISO (celle du lundi de la rangee) }
    If ShowWk Then
    Begin
      Fill(Hps, GX0, Y, GX0 + WkW, Y + GRH, CLR_PALEGRAY);
      DrawText(Hps, GX0, Y + 2, GX0 + WkW - 2, Y + 18, IStr(IsoWeekN(J0 + R * 7 + 1 - FirstDay)), CLR_DARKBLUE,
               CLR_PALEGRAY, DT_CENTER);
    End;
    For C := 0 To 6 Do
    Begin
      J := J0 + R * 7 + C;
      X := GX0 + WkW + C * GCW;
      InM := MonthOf(J) = M;
      If J = SelJ Then Bg := CLR_DARKBLUE
      Else If InM Then Bg := CLR_WHITE
      Else Bg := CLR_PALEGRAY;
      Fill(Hps, X, Y, X + GCW, Y + GRH, Bg);
      If (J < JMin) Or (J > JMax) Then Continue;
      If J = SelJ Then Fg := CLR_WHITE Else Fg := DayColor(J, InM);
      DrawText(Hps, X + 4, Y + 2, X + 28, Y + 18, IStr(DayOf(J)), Fg, Bg, DT_LEFT);
      { phase de la lune }
      If ShowMoon Then
      Begin
        DayMoon(J, Kind, Mn, Age, Ill);
        If Kind >= 0 Then MoonIcon(Hps, X + GCW - 10, Y + 10, 5, Kind);
      End;
      { ferie puis evenements }
      NL := 0;
      If ShowHol Then
      Begin
        Hn := HolidayOf(J, Off);
        If Hn <> '' Then
        Begin
          It[NL] := HolShort(J);
          If J = SelJ Then ItC[NL] := CLR_YELLOW
          Else If Off Then ItC[NL] := CLR_RED
          Else ItC[NL] := CLR_DARKCYAN;
          Inc(NL);
        End;
      End;
      DayEvents(J);
      Tot := NL + DeN;
      For K := 0 To DeN - 1 Do
        If NL < 4 Then
        Begin
          It[NL] := EvTx[DeIdx[K]];
          If J = SelJ Then ItC[NL] := CLR_WHITE Else ItC[NL] := CLR_DARKGREEN;
          Inc(NL);
        End;
      For L := 0 To MinI(NL, 2) - 1 Do
      Begin
        Hn := It[L];
        If (L = 1) And (NL > 2) Then Hn := '+' + IStr(Tot - 1);
        TextAt(Hps, X + 3, Y + 19 + L * 17, Hn, 6, ItC[L], Bg);
      End;
      If J = TodayJ Then
      Begin
        Frame1(Hps, X + 1, Y + 1, X + GCW - 2, Y + GRH - 2, CLR_BLUE);
        Frame1(Hps, X + 2, Y + 2, X + GCW - 3, Y + GRH - 3, CLR_BLUE);
      End;
    End;
  End;
  { quadrillage }
  For R := 0 To 6 Do GLine(Hps, GX0, GRY + R * GRH, GX0 + WkW + 7 * GCW - 1, GRY + R * GRH, CLR_DARKGRAY);
  For C := 0 To 7 Do
    GLine(Hps, GX0 + WkW + C * GCW, GRY, GX0 + WkW + C * GCW, GRY + 6 * GRH, CLR_DARKGRAY);
  GLine(Hps, GX0, GRY, GX0, GRY + 6 * GRH, CLR_DARKGRAY);
End;

Function HitMonth(X, Y : LongInt) : LongInt;
Var R, C : LongInt;
Begin
  HitMonth := -1;
  If (X < GX0 + WkW) Or (X >= GX0 + WkW + 7 * GCW) Or (Y < GRY) Or (Y >= GRY + 6 * GRH) Then Exit;
  C := (X - GX0 - WkW) Div GCW; R := (Y - GRY) Div GRH;
  HitMonth := MonthStartJ + R * 7 + C;
End;

{ --- panneau de la date choisie }

Procedure PaintPanel(Hps : LongInt);
Var Y, WY, WN, Kind, Mn, K, N, Yr, M, D : LongInt; Age, Ill : Double; S : String; Off : Boolean;

  Procedure PL(T : String; Fg : LongInt);
  Begin
    If Y + 16 > GRY + 6 * GRH - 2 Then Exit;
    TextAt(Hps, PX1 + 6, Y, T, 21, Fg, CLR_WHITE);
    Y := Y + 16;
  End;

  Procedure Sep;
  Begin
    GLine(Hps, PX1 + 6, Y + 3, PX2 - 6, Y + 3, CLR_PALEGRAY);
    Y := Y + 7;
  End;

Begin
  Fill(Hps, PX1 + 2, GHY + 2, PX2 - 1, GRY + 6 * GRH - 1, CLR_WHITE);
  Sunken(Hps, PX1, GHY, PX2, GRY + 6 * GRH);
  FromJdn(SelJ, Yr, M, D);
  Y := GHY + 4;
  PL(Cap(DayN[WeekDay(SelJ)]), CLR_DARKBLUE);
  PL(MidDate(SelJ), CLR_DARKBLUE);
  Sep;
  PL('Jour ' + IStr(DayOfYear(SelJ)) + ' sur ' + IStr(YearDays(Yr)), CLR_BLACK);
  N := YearDays(Yr) - DayOfYear(SelJ);
  If N = 1 Then PL('Reste 1 jour', CLR_BLACK) Else PL('Reste ' + IStr(N) + ' jours', CLR_BLACK);
  IsoWeek(SelJ, WY, WN);
  If WY = Yr Then PL('Semaine ISO ' + IStr(WN), CLR_BLACK)
  Else PL('Semaine ISO ' + IStr(WN) + ' (' + YStr(WY) + ')', CLR_BLACK);
  PL('Trimestre ' + IStr((M - 1) Div 3 + 1), CLR_BLACK);
  If IsLeap(Yr) Then PL('Bissextile : oui', CLR_BLACK) Else PL('Bissextile : non', CLR_BLACK);
  PL('Jour julien ' + IStr(SelJ), CLR_BLACK);
  Sep;
  DayMoon(SelJ, Kind, Mn, Age, Ill);
  PL(MoonName(SelJ), CLR_DARKCYAN);
  If Kind >= 0 Then PL('  '#133' ' + TimeStr(Mn) + ' UTC', CLR_DARKCYAN)
  Else PL('  ' + IStr(Trunc(Ill + 0.5)) + ' % '#130'clair'#130'e', CLR_DARKCYAN);
  S := HolidayOf(SelJ, Off);
  If S <> '' Then
  Begin
    If Off Then K := CLR_RED Else K := CLR_DARKCYAN;
    If Length(S) > 21 Then
    Begin
      N := 21;
      While (N > 1) And (S[N] <> ' ') Do Dec(N);
      PL(Copy(S, 1, N - 1), K);
      PL('  ' + Copy(S, N + 1, 255), K);
    End
    Else PL(S, K);
  End;
  Sep;
  PL(Cap(RelText(SelJ)), CLR_BLACK);
  Sep;
  DayEvents(SelJ);
  If DeN = 0 Then PL('Aucun '#130'v'#130'nement', CLR_DARKGRAY)
  Else If DeN = 1 Then PL('1 '#130'v'#130'nement :', CLR_DARKGREEN)
  Else PL(IStr(DeN) + ' '#130'v'#130'nements :', CLR_DARKGREEN);
  For K := 0 To DeN - 1 Do PL(EvLine(DeIdx[K]), CLR_BLACK);
End;

{ --- vue Semaine }

Procedure PaintWeek(Hps : LongInt);
Var J0, J, I, Y, Fg, Bg, Kind, Mn, K, L, WY, WN : LongInt; Age, Ill : Double; S : String; Off : Boolean;
Begin
  J0 := WeekStart(SelJ);
  IsoWeek(J0 + 1 - FirstDay, WY, WN);
  Fill(Hps, GX0, GHY, GX0 + WkW + 7 * GCW, GHY + GHH, CLR_PALEGRAY);
  Bevel(Hps, GX0, GHY, GX0 + WkW + 7 * GCW - 1, GHY + GHH - 1, CLR_WHITE, CLR_DARKGRAY);
  S := 'Du ' + MidDate(J0) + ' au ' + MidDate(J0 + 6);
  DrawText(Hps, GX0 + 2, GHY + 1, GX0 + WkW + 7 * GCW - 2, GHY + GHH - 1, S, CLR_BLACK, CLR_PALEGRAY,
           DT_CENTER Or DT_VCENTER);
  For I := 0 To 6 Do
  Begin
    J := J0 + I;
    Y := GRY + I * 48;
    If J = SelJ Then Bg := CLR_DARKBLUE Else Bg := CLR_PALEGRAY;
    Fill(Hps, GX0, Y, GX0 + 140, Y + 48, Bg);
    If (J < JMin) Or (J > JMax) Then Continue;
    If J = SelJ Then Fg := CLR_WHITE Else Fg := DayColor(J, True);
    DrawText(Hps, GX0 + 6, Y + 6, GX0 + 138, Y + 22, Cap(DayN[WeekDay(J)]), Fg, Bg, DT_LEFT);
    DrawText(Hps, GX0 + 6, Y + 24, GX0 + 138, Y + 40, DayNum(DayOf(J)) + ' ' + MonthN[MonthOf(J)], Fg, Bg, DT_LEFT);
    If J <> SelJ Then Bevel(Hps, GX0, Y, GX0 + 139, Y + 47, CLR_WHITE, CLR_DARKGRAY);
    Fill(Hps, GX0 + 140, Y, GX0 + WkW + 7 * GCW, Y + 48, CLR_WHITE);
    L := 0;
    If ShowHol Then
    Begin
      S := HolidayOf(J, Off);
      If S <> '' Then
      Begin
        If Off Then K := CLR_RED Else K := CLR_DARKCYAN;
        TextAt(Hps, GX0 + 146, Y + 1 + L * 15, S, 34, K, CLR_WHITE);
        Inc(L);
      End;
    End;
    If ShowMoon Then
    Begin
      DayMoon(J, Kind, Mn, Age, Ill);
      { symbole dans la case du jour (le panneau donne le nom de la phase) }
      If Kind >= 0 Then MoonIcon(Hps, GX0 + 126, Y + 12, 5, Kind);
    End;
    DayEvents(J);
    For K := 0 To DeN - 1 Do
      If L < 3 Then
      Begin
        If (L = 2) And (DeN - K > 1) Then S := '... et ' + IStr(DeN - K) + ' autres'
        Else S := EvLine(DeIdx[K]);
        TextAt(Hps, GX0 + 146, Y + 1 + L * 15, S, 34, CLR_DARKGREEN, CLR_WHITE);
        Inc(L);
      End;
    If J = TodayJ Then
    Begin
      Frame1(Hps, GX0 + 1, Y + 1, GX0 + WkW + 7 * GCW - 2, Y + 46, CLR_BLUE);
      Frame1(Hps, GX0 + 2, Y + 2, GX0 + WkW + 7 * GCW - 3, Y + 45, CLR_BLUE);
    End;
    GLine(Hps, GX0, Y + 47, GX0 + WkW + 7 * GCW - 1, Y + 47, CLR_DARKGRAY);
  End;
  Frame1(Hps, GX0, GRY, GX0 + WkW + 7 * GCW - 1, GRY + 7 * 48 - 1, CLR_DARKGRAY);
End;

Function HitWeek(X, Y : LongInt) : LongInt;
Begin
  HitWeek := -1;
  If (X < GX0) Or (X >= GX0 + WkW + 7 * GCW) Or (Y < GRY) Or (Y >= GRY + 7 * 48) Then Exit;
  HitWeek := WeekStart(SelJ) + (Y - GRY) Div 48;
End;

{ --- vue Annee }

Procedure MiniOrigin(M : LongInt; Var X, Y : LongInt);
Begin
  X := YX0 + ((M - 1) Mod 4) * (YMW + YGapX);
  Y := YY0 + ((M - 1) Div 4) * (YMH + YGapY);
End;

Procedure PaintYear(Hps : LongInt);
Var Yr, M, X, Y, C, R, J0, J, Fg, Bg, X1, Y1 : LongInt; Hd : Boolean;
Begin
  Yr := YearOf(SelJ);
  For M := 1 To 12 Do
  Begin
    MiniOrigin(M, X, Y);
    { titre du mois (en relief) }
    Fill(Hps, X, Y, X + YMW, Y + 16, CLR_PALEGRAY);
    Bevel(Hps, X, Y, X + YMW - 1, Y + 15, CLR_WHITE, CLR_DARKGRAY);
    If M = MonthOf(SelJ) Then Fg := CLR_DARKBLUE Else Fg := CLR_BLACK;
    DrawText(Hps, X, Y, X + YMW, Y + 16, Cap(MonthN[M]), Fg, CLR_PALEGRAY, DT_CENTER Or DT_VCENTER);
    Fill(Hps, X, Y + 16, X + YMW, Y + YMH, CLR_WHITE);
    For C := 0 To 6 Do
    Begin
      R := (C + FirstDay) Mod 7;
      If R = 0 Then Fg := CLR_DARKRED Else Fg := CLR_DARKBLUE;
      DrawText(Hps, X + C * YPit + 3, Y + 16, X + C * YPit + 19, Y + 32, DayI[R], Fg, CLR_WHITE, DT_LEFT);
    End;
    GLine(Hps, X + 2, Y + 32, X + YMW - 3, Y + 32, CLR_PALEGRAY);
    J0 := WeekStart(ToJdn(Yr, M, 1));
    For R := 0 To 5 Do
      For C := 0 To 6 Do
      Begin
        J := J0 + R * 7 + C;
        If MonthOf(J) <> M Then Continue;
        X1 := X + C * YPit + 1; Y1 := Y + 34 + R * YRow;
        If J = SelJ Then
        Begin
          Bg := CLR_DARKBLUE; Fg := CLR_WHITE;
          Fill(Hps, X1, Y1, X1 + YPit, Y1 + YRow, Bg);
        End
        Else
        Begin
          Bg := CLR_WHITE;
          Hd := ShowHol And IsHoliday(J);
          If Hd Then Fg := CLR_RED
          Else If HasEvents(J) Then Fg := CLR_DARKGREEN
          Else If WeekDay(J) = 0 Then Fg := CLR_DARKRED
          Else Fg := CLR_BLACK;
        End;
        DrawText(Hps, X1, Y1, X1 + YPit - 2, Y1 + YRow, IStr(DayOf(J)), Fg, Bg, DT_RIGHT Or DT_VCENTER);
        If J = TodayJ Then Frame1(Hps, X1 - 1, Y1 - 1, X1 + YPit, Y1 + YRow, CLR_BLUE);
      End;
    Frame1(Hps, X, Y + 16, X + YMW - 1, Y + YMH - 1, CLR_DARKGRAY);
  End;
End;

Function HitYear(X, Y : LongInt) : LongInt;
Var M, X0, Y0, C, R, J : LongInt;
Begin
  HitYear := -1;
  For M := 1 To 12 Do
  Begin
    MiniOrigin(M, X0, Y0);
    If (X >= X0) And (X < X0 + YMW) And (Y >= Y0) And (Y < Y0 + YMH) Then
    Begin
      If Y < Y0 + 34 Then
      Begin
        { titre : 1er du mois }
        HitYear := ToJdn(YearOf(SelJ), M, 1);
        Exit;
      End;
      C := (X - X0) Div YPit; R := (Y - Y0 - 34) Div YRow;
      If (C > 6) Or (R > 5) Then Exit;
      J := WeekStart(ToJdn(YearOf(SelJ), M, 1)) + R * 7 + C;
      If MonthOf(J) = M Then HitYear := J;
      Exit;
    End;
  End;
End;

{ --- ligne d'etat }

Procedure PaintStatus(Hps : LongInt);
Var S, T : String; Yr : LongInt;
Begin
  Fill(Hps, 2, SY1, CliW - 2, SY2 + 1, CLR_PALEGRAY);
  Sunken(Hps, 4, SY1, CliW - 5, SY2);
  Yr := YearOf(TodayJ);
  S := 'Aujourd''hui : ' + LongDate(TodayJ) + ', semaine ' + IStr(IsoWeekN(TodayJ));
  If IsLeap(Yr) Then S := S + ' (ann'#130'e bissextile)';
  DrawText(Hps, 10, SY1 + 3, CliW - 150, SY2 - 2, S, CLR_BLACK, CLR_PALEGRAY, DT_LEFT Or DT_VCENTER);
  T := 'F'#130'ri'#130's : ' + RegN[Region];
  DrawText(Hps, CliW - 150, SY1 + 3, CliW - 10, SY2 - 2, T, CLR_DARKBLUE, CLR_PALEGRAY, DT_RIGHT Or DT_VCENTER);
End;

Procedure Paint(H : LongInt);
Var Hps : LongInt;
Begin
  Hps := WinBeginPaint(H, 0, 0);
  Fill(Hps, 0, 0, CliW, CliH, CLR_PALEGRAY);
  PaintNav(Hps);
  Case View Of
    vWeek :
    Begin
      PaintWeek(Hps);
      PaintPanel(Hps);
    End;
    vYear : PaintYear(Hps);
  Else
    Begin
      PaintMonth(Hps);
      PaintPanel(Hps);
    End;
  End;
  PaintStatus(Hps);
  Dummy := WinEndPaint(Hps);
End;

{ redessin de la barre des boutons seulement }
Procedure RedrawNav;
Var Rc : Array[0..3] Of LongInt;
Begin
  If Client = 0 Then Exit;
  Rc[0] := 0; Rc[1] := CliH - NavH; Rc[2] := CliW; Rc[3] := CliH;
  Dummy := WinInvalidateRect(Client, LongInt(@Rc), 0);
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

Procedure MSep;
Begin
  MItem(MIS_SEPARATOR, 0, 0, '');
End;

Function Chk(B : Boolean) : LongInt;
Begin
  If B Then Chk := MIA_CHECKED Else Chk := 0;
End;

{ barre de menus : Fichier, Edition, Affichage, Aller, Rechercher, Outils,
  Options, Aide }
Procedure BuildMenu;
Var H0, H1 : LongInt;
Begin
  MenuLen := 0;
  H0 := MenuOpen;
  MItem(MIS_TEXT Or MIS_SUBMENU, 0, cmFile, '~Fichier');
  H1 := MenuOpen;
  MItem(MIS_TEXT, 0, cmNewEv, '~Nouvel '#130'v'#130'nement...'#9'Inser');
  MItem(MIS_TEXT, 0, cmDayEv, #144'v'#130'nements du ~jour...'#9'Entr'#130'e');
  MItem(MIS_TEXT, 0, cmListEv, '~Liste des '#130'v'#130'nements...');
  MSep;
  MItem(MIS_TEXT, 0, cmExport, '~Exporter l''ann'#130'e en texte...');
  MSep;
  MItem(MIS_TEXT, 0, cmQuit, '~Quitter'#9'F3');
  MenuClose(H1, 7);
  MItem(MIS_TEXT Or MIS_SUBMENU, 0, cmEdit, '~Edition');
  H1 := MenuOpen;
  MItem(MIS_TEXT, 0, cmCopyDate, '~Copier la date'#9'Ctrl+C');
  MItem(MIS_TEXT, 0, cmCopyMonth, 'Copier le ~mois (texte)');
  MItem(MIS_TEXT, 0, cmCopyYear, 'Copier l''~ann'#130'e (texte)');
  MenuClose(H1, 3);
  MItem(MIS_TEXT Or MIS_SUBMENU, 0, cmView, '~Affichage');
  H1 := MenuOpen;
  MItem(MIS_TEXT, Chk(View = vMonth), cmMonth, '~Mois'#9'M');
  MItem(MIS_TEXT, Chk(View = vWeek), cmWeek, '~Semaine'#9'S');
  MItem(MIS_TEXT, Chk(View = vYear), cmYear, '~Ann'#130'e'#9'A');
  MSep;
  MItem(MIS_TEXT, Chk(ShowWk), cmWkNum, '~Num'#130'ros de semaine');
  MItem(MIS_TEXT, Chk(ShowMoon), cmMoon, '~Phases de la lune');
  MItem(MIS_TEXT, Chk(ShowHol), cmHol, '~Jours f'#130'ri'#130's');
  MenuClose(H1, 7);
  MItem(MIS_TEXT Or MIS_SUBMENU, 0, cmGo, 'A~ller');
  H1 := MenuOpen;
  MItem(MIS_TEXT, 0, cmToday, '~Aujourd''hui'#9'Origine');
  MItem(MIS_TEXT, 0, cmPrev, '~Pr'#130'c'#130'dent'#9'Pg.Pr'#130'c');
  MItem(MIS_TEXT, 0, cmNext, '~Suivant'#9'Pg.Suiv');
  MItem(MIS_TEXT, 0, cmPrevY, 'Ann'#130'e p~r'#130'c'#130'dente'#9'Ctrl+Pg.Pr'#130'c');
  MItem(MIS_TEXT, 0, cmNextY, 'Ann'#130'e s~uivante'#9'Ctrl+Pg.Suiv');
  MSep;
  MItem(MIS_TEXT, 0, cmGoto, 'Aller '#133' la ~date...'#9'Ctrl+G');
  MenuClose(H1, 7);
  MItem(MIS_TEXT Or MIS_SUBMENU, 0, cmFind, '~Rechercher');
  H1 := MenuOpen;
  MItem(MIS_TEXT, 0, cmFindDate, 'Rechercher une ~date...'#9'Ctrl+F');
  MItem(MIS_TEXT, 0, cmFindWd, 'Rechercher un ~jour de semaine...');
  MItem(MIS_TEXT, 0, cmFindEv, 'Rechercher un '#130'~v'#130'nement...'#9'Ctrl+E');
  MSep;
  MItem(MIS_TEXT, 0, cmNextHol, 'Prochain jour ~f'#130'ri'#130);
  MItem(MIS_TEXT, 0, cmNextFull, 'Prochaine ~pleine lune');
  MItem(MIS_TEXT, 0, cmNextNew, 'Prochaine ~nouvelle lune');
  MenuClose(H1, 7);
  MItem(MIS_TEXT Or MIS_SUBMENU, 0, cmTools, '~Outils');
  H1 := MenuOpen;
  MItem(MIS_TEXT, 0, cmLeap, 'Ann'#130'es ~bissextiles...'#9'Ctrl+B');
  MItem(MIS_TEXT, 0, cmDiff, #144'~cart entre deux dates...');
  MItem(MIS_TEXT, 0, cmAdd, '~Ajouter des jours '#133' une date...');
  MSep;
  MItem(MIS_TEXT, 0, cmHolList, '~Jours f'#130'ri'#130's de l''ann'#130'e...');
  MItem(MIS_TEXT, 0, cmMoonList, '~Phases de la lune de l''ann'#130'e...');
  MenuClose(H1, 6);
  MItem(MIS_TEXT Or MIS_SUBMENU, 0, cmOpt, 'O~ptions');
  H1 := MenuOpen;
  MItem(MIS_TEXT, Chk(FirstDay = 0), cmSun, 'Semaine commen'#135'ant le ~dimanche');
  MItem(MIS_TEXT, Chk(FirstDay = 1), cmMon, 'Semaine commen'#135'ant le ~lundi');
  MSep;
  MItem(MIS_TEXT, Chk(Region = 0), cmRegQc, 'F'#130'ri'#130's du ~Qu'#130'bec');
  MItem(MIS_TEXT, Chk(Region = 1), cmRegCa, 'F'#130'ri'#130's du ~Canada (f'#130'd'#130'raux)');
  MItem(MIS_TEXT, Chk(Region = 2), cmRegFr, 'F'#130'ri'#130's de la ~France');
  MItem(MIS_TEXT, Chk(Region = 3), cmRegNone, '~Aucun jour f'#130'ri'#130);
  MenuClose(H1, 7);
  MItem(MIS_TEXT Or MIS_SUBMENU, 0, cmHelpM, 'A~ide');
  H1 := MenuOpen;
  MItem(MIS_TEXT, 0, cmHelp, '~Index de l''aide'#9'F1');
  MItem(MIS_TEXT, 0, cmKeys, '~Clavier et souris');
  MItem(MIS_TEXT, 0, cmLeapRule, 'R'#138'gle des ann'#130'es ~bissextiles');
  MItem(MIS_TEXT, 0, cmReform, '~R'#130'forme gr'#130'gorienne (1582)');
  MSep;
  MItem(MIS_TEXT, 0, cmAbout, '~A propos du Calendrier...');
  MenuClose(H1, 6);
  MenuClose(H0, 8);
  MenuHw := WinCreateMenu(Frame, LongInt(@MenuT));
End;

Procedure SetChk(Id : LongInt; On : Boolean);
Begin
  If MenuHw = 0 Then Exit;
  If On Then Dummy := WinSendMsg(MenuHw, MM_SETITEMATTR, Id Or $10000, MIA_CHECKED Or (MIA_CHECKED Shl 16))
  Else Dummy := WinSendMsg(MenuHw, MM_SETITEMATTR, Id Or $10000, MIA_CHECKED);
End;

Procedure SetMarks;
Begin
  SetChk(cmMonth, View = vMonth); SetChk(cmWeek, View = vWeek); SetChk(cmYear, View = vYear);
  SetChk(cmWkNum, ShowWk); SetChk(cmMoon, ShowMoon); SetChk(cmHol, ShowHol);
  SetChk(cmSun, FirstDay = 0); SetChk(cmMon, FirstDay = 1);
  SetChk(cmRegQc, Region = 0); SetChk(cmRegCa, Region = 1); SetChk(cmRegFr, Region = 2);
  SetChk(cmRegNone, Region = 3);
End;

Procedure MsgBox(Title, Text : String);
Begin
  Dummy := WinMessageBox(HWND_DESKTOP, Frame, Z(Text), Z2(Title), 0, MB_OK Or MB_INFORMATION Or MB_MOVEABLE);
End;

{ ------------------------------------------------- boites de dialogue }

{ Boites a l'OS/2 : cadre a bordure de dialogue, zone cliente grise,
  controles de PM (zones de saisie, boutons, listes) ; la fenetre
  principale est desactivee et la minuterie arretee tant qu'une boite est
  ouverte. Genre (DlgKind) : 1 rechercher une date, 2 annees bissextiles,
  3 ecart entre deux dates, 4 ajouter des jours, 5 evenements du jour,
  6 rechercher un evenement, 7 liste (feries ou lune), 8 rechercher un
  jour de semaine. }

Var
  DlgFr, DlgCl, DlgEnd, DlgKind, DlgW, DlgH, DlgJ : LongInt;
  DlgReg, DlgFill : Boolean;
  { lignes de resultat dessinees dans une zone en creux }
  RsX, RsY, RsW, RsH, RsN : LongInt;
  RsTx : Array[0..19] Of String[64];
  RsC : Array[0..19] Of LongInt;
  { textes fixes dessines dans la boite }
  DtN : LongInt;
  DtX, DtY, DtC : Array[0..7] Of LongInt;
  DtS : Array[0..7] Of String[64];
  { controles }
  EdD, EdM, EdY, EdD2, EdM2, EdY2, EdA, EdB, EdC, EdE, LstH, ChkH : LongInt;
  RbH : Array[0..6] Of LongInt;
  LstN, LstKind : LongInt;
  LstJ : Array[0..MaxLst - 1] Of LongInt;
  LstI : Array[0..MaxLst - 1] Of LongInt;
  EvSel : LongInt;

Procedure DlgCmd(Id : LongInt); Forward;
Procedure DlgCtl(Id, Code : LongInt); Forward;

Procedure DlgPaint(Ps : LongInt);
Var K : LongInt; Rc : Array[0..3] Of LongInt;

  Procedure Bar(X1, Y1, X2, Y2, C : LongInt);
  Begin
    If (X2 < X1) Or (Y2 < Y1) Then Exit;
    Rc[0] := X1; Rc[1] := DlgH - 1 - Y2; Rc[2] := X2 + 1; Rc[3] := DlgH - Y1;
    Dummy := WinFillRect(Ps, LongInt(@Rc), C);
  End;

  Procedure Txt(X, Y : LongInt; S : String; Fg, Bg : LongInt);
  Begin
    If S = '' Then Exit;
    PutZ(LongInt(@TxtBuf), S);
    Rc[0] := X; Rc[1] := DlgH - Y - 16; Rc[2] := X + Length(S) * 8; Rc[3] := DlgH - Y;
    Dummy := WinDrawText(Ps, Length(S), LongInt(@TxtBuf), LongInt(@Rc), Fg, Bg, 0);
  End;

Begin
  For K := 0 To DtN - 1 Do Txt(DtX[K], DtY[K], DtS[K], DtC[K], CLR_PALEGRAY);
  If RsH > 0 Then
  Begin
    Bar(RsX, RsY, RsX + RsW - 1, RsY, CLR_DARKGRAY); Bar(RsX, RsY, RsX, RsY + RsH - 1, CLR_DARKGRAY);
    Bar(RsX, RsY + RsH - 1, RsX + RsW - 1, RsY + RsH - 1, CLR_WHITE);
    Bar(RsX + RsW - 1, RsY, RsX + RsW - 1, RsY + RsH - 1, CLR_WHITE);
    Bar(RsX + 1, RsY + 1, RsX + RsW - 2, RsY + 1, CLR_BLACK); Bar(RsX + 1, RsY + 1, RsX + 1, RsY + RsH - 2, CLR_BLACK);
    Bar(RsX + 2, RsY + 2, RsX + RsW - 3, RsY + RsH - 3, CLR_WHITE);
    For K := 0 To RsN - 1 Do
      If RsY + 4 + (K + 1) * 16 <= RsY + RsH - 2 Then
        Txt(RsX + 6, RsY + 4 + K * 16, Copy(RsTx[K], 1, (RsW - 12) Div 8), RsC[K], CLR_WHITE);
  End;
End;

Function DlgProc(H, Msg, Mp1, Mp2 : LongInt) : LongInt;
Var Ps, Fl, Vk : LongInt; Rc : Array[0..3] Of LongInt;
Begin
  DlgProc := 0;
  Case Msg Of
    WM_PAINT :
      Begin
        Ps := WinBeginPaint(H, 0, 0);
        Dummy := WinQueryWindowRect(H, LongInt(@Rc));
        Dummy := WinFillRect(Ps, LongInt(@Rc), CLR_PALEGRAY);
        DlgPaint(Ps);
        Dummy := WinEndPaint(Ps);
      End;
    WM_COMMAND : DlgCmd(Lo16(Mp1));
    WM_CONTROL : If Not DlgFill Then DlgCtl(Lo16(Mp1), Hi16(Mp1));
    WM_CHAR :
      Begin
        Fl := Lo16(Mp1); Vk := Hi16(Mp2);
        DlgProc := 1;
        If ((Fl And KC_KEYUP) = 0) And ((Fl And KC_VIRTUALKEY) <> 0) And ((Vk = VK_ENTER) Or (Vk = VK_NEWLINE)) Then
          DlgCmd(ID_OK)
        Else If ((Fl And KC_KEYUP) = 0) And ((Fl And KC_VIRTUALKEY) <> 0) And (Vk = VK_ESC) Then
          DlgEnd := ID_CANCEL
        Else DlgProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
      End;
    WM_CLOSE : DlgEnd := ID_CANCEL;
  Else
    DlgProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
  End;
End;

Function DlgOpen(Title : String; W, H : LongInt) : Boolean;
Var Fl, X, Y : LongInt; Rc : Array[0..3] Of LongInt;
Begin
  If Not DlgReg Then
  Begin
    Dummy := WinRegisterClass(Hab, Z('OS2CalDlg'), LongInt(@DlgProc), 0, 0);
    DlgReg := True;
  End;
  DlgW := W; DlgH := H;
  RsN := 0; RsH := 0; DtN := 0; LstN := 0; DlgJ := -1; LstH := 0; ChkH := 0;
  Fl := FCF_TITLEBAR Or FCF_SYSMENU Or FCF_DLGBORDER;
  DlgCl := 0;
  DlgFill := True;
  DlgFr := WinCreateStdWindow(HWND_DESKTOP, 0, LongInt(@Fl), Z('OS2CalDlg'), Z2(Title), 0, 0, 0, LongInt(@DlgCl));
  DlgOpen := DlgFr <> 0;
  If DlgFr = 0 Then Exit;
  Rc[0] := 0; Rc[1] := 0; Rc[2] := W; Rc[3] := H;
  Dummy := WinCalcFrameRect(DlgFr, LongInt(@Rc), 0);
  W := Rc[2] - Rc[0]; H := Rc[3] - Rc[1];
  X := MaxI(0, (WinQuerySysValue(HWND_DESKTOP, SV_CXSCREEN) - W) Div 2);
  Y := MaxI(0, (WinQuerySysValue(HWND_DESKTOP, SV_CYSCREEN) - H) Div 2);
  Dummy := WinSetWindowPos(DlgFr, HWND_TOP, X, Y, W, H, SWP_SIZE Or SWP_MOVE Or SWP_ZORDER Or SWP_SHOW Or SWP_ACTIVATE);
End;

Procedure GrayBack(H : LongInt);
Var C : LongInt;
Begin
  C := CLR_PALEGRAY;
  Dummy := WinSetPresParam(H, 4, 4, LongInt(@C));
End;

Function DCtl(Cls, Txt : LongInt; Style, X, Y, W, H, Id : LongInt) : LongInt;
Var R : LongInt;
Begin
  R := WinCreateWindow(DlgCl, Cls, Txt, WS_VISIBLE Or Style, X, DlgH - Y - H, W, H, DlgCl, HWND_TOP, Id, 0, 0);
  If (Cls = WC_BUTTON) Or (Cls = WC_STATIC) Then GrayBack(R);
  DCtl := R;
End;

Procedure DLabel(S : String; X, Y, W : LongInt);
Begin
  Dummy := DCtl(WC_STATIC, Z(S), SS_TEXT Or DT_VCENTER, X, Y, W, 20, 0);
End;

Function DEdit(X, Y, W, Id, Lim : LongInt) : LongInt;
Var R : LongInt;
Begin
  R := DCtl(WC_ENTRYFIELD, Z(''), WS_TABSTOP Or ES_AUTOSCROLL Or ES_MARGIN, X, Y, W, 20, Id);
  Dummy := WinSendMsg(R, EM_SETTEXTLIMIT, Lim, 0);
  DEdit := R;
End;

Function DBtn(T : String; Style, X, Y, W, Id : LongInt) : LongInt;
Begin
  DBtn := DCtl(WC_BUTTON, Z(T), WS_TABSTOP Or Style, X, Y, W, 26, Id);
End;

Function DCheck(T : String; Style, X, Y, W, Id : LongInt) : LongInt;
Begin
  DCheck := DCtl(WC_BUTTON, Z(T), WS_TABSTOP Or Style, X, Y, W, 18, Id);
End;

Function DList(X, Y, W, H, Id : LongInt) : LongInt;
Begin
  DList := DCtl(WC_LISTBOX, 0, WS_TABSTOP, X, Y, W, H, Id);
End;

{ texte fixe dessine dans la boite }
Procedure DText(X, Y : LongInt; S : String; C : LongInt);
Begin
  If DtN >= 8 Then Exit;
  DtX[DtN] := X; DtY[DtN] := Y; DtS[DtN] := S; DtC[DtN] := C;
  Inc(DtN);
End;

Procedure SetText(H : LongInt; S : String);
Begin
  Dummy := WinSetWindowText(H, Z(S));
End;

Function CtlText(H : LongInt) : String;
Var N : LongInt; B : Array[0..299] Of Byte; S : String;
Begin
  FillChar(B, SizeOf(B), 0);
  N := WinQueryWindowText(H, 256, LongInt(@B));
  S := '';
  While (Length(S) < N) And (Length(S) < 255) And (B[Length(S)] <> 0) Do S := S + Chr(B[Length(S)]);
  CtlText := S;
End;

Function Checked(H : LongInt) : Boolean;
Begin
  Checked := WinSendMsg(H, BM_QUERYCHECK, 0, 0) <> 0;
End;

Procedure SetCheck(H : LongInt; On : Boolean);
Begin
  Dummy := WinSendMsg(H, BM_SETCHECK, Ord(On), 0);
End;

Procedure RsClear;
Begin
  RsN := 0;
End;

Procedure RsAdd(S : String; C : LongInt);
Begin
  If RsN >= 20 Then Exit;
  RsTx[RsN] := S; RsC[RsN] := C;
  Inc(RsN);
End;

Procedure DlgRefresh;
Begin
  If DlgCl <> 0 Then Dummy := WinInvalidateRect(DlgCl, 0, 0);
End;

Procedure ListClear;
Begin
  LstN := 0;
  If LstH <> 0 Then Dummy := WinSendMsg(LstH, LM_DELETEALL, 0, 0);
End;

Procedure ListAdd(S : String; J, I : LongInt);
Begin
  If LstN >= MaxLst Then Exit;
  LstJ[LstN] := J; LstI[LstN] := I;
  Inc(LstN);
  If LstH <> 0 Then Dummy := WinSendMsg(LstH, LM_INSERTITEM, -1, Z(S));
End;

Function ListSel : LongInt;
Var K : LongInt;
Begin
  ListSel := -1;
  If LstH = 0 Then Exit;
  K := WinSendMsg(LstH, LM_QUERYSELECTION, -1, 0);
  If (K >= 0) And (K < LstN) Then ListSel := K;
End;

Function DlgRun(Foc : LongInt) : LongInt;
Var Qm : Array[0..7] Of LongInt;
Begin
  DlgFill := False;
  Dummy := WinStopTimer(Hab, Client, 1);
  Dummy := WinEnableWindow(Frame, 0);
  Dummy := WinSetActiveWindow(HWND_DESKTOP, DlgFr);
  If Foc <> 0 Then
  Begin
    Dummy := WinSetFocus(HWND_DESKTOP, Foc);
    Dummy := WinSendMsg(Foc, EM_SETSEL, $7FFF0000, 0);
  End;
  DlgEnd := 0;
  While DlgEnd = 0 Do
    If WinGetMsg(Hab, LongInt(@Qm), 0, 0, 0) = 0 Then
    Begin
      DlgEnd := ID_CANCEL;
      Dummy := WinPostMsg(0, WM_QUIT, 0, 0);
    End
    Else Dummy := WinDispatchMsg(Hab, LongInt(@Qm));
  DlgRun := DlgEnd;
End;

Procedure DlgClose;
Begin
  { la fenetre principale est reactivee avant la destruction de la boite
    (sinon PM la rend active sans redessiner son titre) }
  Dummy := WinEnableWindow(Frame, 1);
  Dummy := WinSetActiveWindow(HWND_DESKTOP, Frame);
  If DlgFr <> 0 Then Dummy := WinDestroyWindow(DlgFr);
  DlgFr := 0; DlgCl := 0; DlgKind := 0; LstH := 0;
  Dummy := WinSetFocus(HWND_DESKTOP, Client);
  Dummy := WinInvalidateRect(Frame, 0, 0);
  Dummy := WinStartTimer(Hab, Client, 1, 30000);
End;

{ lecture d'une date dans trois champs (jour, mois en nombre ou en nom,
  annee) ; message d'erreur dans Err }
Function ReadDate(HD, HM, HY : LongInt; Var J : LongInt; Var Err : String) : Boolean;
Var D, M, Y : LongInt; OkD, OkY : Boolean;
Begin
  ReadDate := False; Err := '';
  D := SVal(CtlText(HD), OkD);
  M := ParseMonth(CtlText(HM));
  Y := SVal(CtlText(HY), OkY);
  If Not OkY Or (Y < 1) Or (Y > 9999) Then
  Begin
    Err := 'Ann'#130'e invalide (de 1 '#133' 9999).';
    Exit;
  End;
  If M = 0 Then
  Begin
    Err := 'Mois invalide (1 '#133' 12, ou nom : juillet, d'#130'c...).';
    Exit;
  End;
  If Not OkD Or (D < 1) Or (D > MonthDays(Y, M)) Then
  Begin
    Err := 'Jour invalide : ' + MonthN[M] + ' ' + YStr(Y) + ' a ' + IStr(MonthDays(Y, M)) + ' jours.';
    Exit;
  End;
  J := ToJdn(Y, M, D);
  ReadDate := True;
End;

Procedure PutDate(HD, HM, HY, J : LongInt);
Var Y, M, D : LongInt;
Begin
  FromJdn(J, Y, M, D);
  SetText(HD, IStr(D)); SetText(HM, IStr(M)); SetText(HY, IStr(Y));
End;

{ trois champs de date a la ligne Y ; Id, Id+1, Id+2 }
Procedure DateFields(X, Y, Id : LongInt; Var HD, HM, HY : LongInt; Lbl : Boolean);
Begin
  If Lbl Then
  Begin
    DLabel('Jour', X, Y - 18, 40);
    DLabel('Mois', X + 44, Y - 18, 40);
    DLabel('Ann'#130'e', X + 148, Y - 18, 56);
  End;
  HD := DEdit(X, Y, 36, Id, 2);
  HM := DEdit(X + 44, Y, 96, Id + 1, 9);
  HY := DEdit(X + 148, Y, 56, Id + 2, 4);
End;

{ ------------------------- 1. rechercher une date (et Aller a la date) }

Procedure D1Update;
Var J, WY, WN, Kind, Mn, Y, M, D, N : LongInt; Age, Ill : Double; Err, S : String; Off : Boolean;
Begin
  RsClear;
  DlgJ := -1;
  If Not ReadDate(EdD, EdM, EdY, J, Err) Then
  Begin
    RsAdd(Err, CLR_RED);
    DlgRefresh;
    Exit;
  End;
  DlgJ := J;
  FromJdn(J, Y, M, D);
  IsoWeek(J, WY, WN);
  RsAdd(Cap(LongDate(J)), CLR_DARKBLUE);
  RsAdd('', CLR_BLACK);
  RsAdd('Jour de la semaine : ' + DayN[WeekDay(J)] + ' (jour ' + IStr(IsoDow(J)) + ' ISO)', CLR_BLACK);
  N := YearDays(Y) - DayOfYear(J);
  RsAdd('Jour de l''ann'#130'e : ' + IStr(DayOfYear(J)) + ' sur ' + IStr(YearDays(Y)) + ' (reste ' + IStr(N) +
        ' jours)', CLR_BLACK);
  RsAdd('Semaine ISO : ' + IStr(WN) + ' de ' + YStr(WY) + '  (' + Pad0(WY, 4) + '-W' + Pad0(WN, 2) + '-' +
        IStr(IsoDow(J)) + ')', CLR_BLACK);
  RsAdd('Trimestre : ' + IStr((M - 1) Div 3 + 1) + '   Mois : ' + IStr(M) + ' (' + IStr(MonthDays(Y, M)) +
        ' jours)', CLR_BLACK);
  If IsLeap(Y) Then RsAdd('Ann'#130'e bissextile : oui (366 jours)', CLR_BLACK)
  Else RsAdd('Ann'#130'e bissextile : non (365 jours)', CLR_BLACK);
  RsAdd('Jour julien : ' + NStr(J) + '   Date ISO : ' + IsoDate(J), CLR_BLACK);
  RsAdd('Par rapport '#133' aujourd''hui : ' + RelText(J), CLR_BLACK);
  If Region <= 2 Then
  Begin
    S := HolidayOf(J, Off);
    If S = '' Then RsAdd('Jour f'#130'ri'#130' (' + RegN[Region] + ') : aucun', CLR_BLACK)
    Else If Off Then RsAdd('Jour f'#130'ri'#130' (' + RegN[Region] + ') : ' + S, CLR_RED)
    Else RsAdd('F'#136'te (non f'#130'ri'#130'e) : ' + S, CLR_DARKCYAN);
  End;
  DayMoon(J, Kind, Mn, Age, Ill);
  If Kind >= 0 Then RsAdd('Lune : ' + PhaseN[Kind] + ' '#133' ' + TimeStr(Mn) + ' UTC', CLR_DARKCYAN)
  Else RsAdd('Lune : ' + MoonName(J) + ', ' + IStr(Trunc(Ill + 0.5)) + ' % '#130'clair'#130'e', CLR_DARKCYAN);
  RsAdd('P'#131'ques ' + YStr(Y) + ' : ' + MidDate(EasterJ(Y)), CLR_BLACK);
  If J < ToJdn(1582, 10, 15) Then
    RsAdd('Avant le 15/10/1582 : gr'#130'gorien proleptique.', CLR_DARKRED);
  DlgRefresh;
End;

Procedure FindDateDialog(Title : String);
Var W, H : LongInt;
Begin
  W := 448; H := 360;
  DlgKind := 1;
  If Not DlgOpen(Title, W, H) Then Exit;
  DateFields(12, 26, 10, EdD, EdM, EdY, True);
  DText(228, 28, 'Mois : nombre ou nom', CLR_DARKGRAY);
  RsX := 12; RsY := 56; RsW := W - 24; RsH := H - 56 - 46;
  Dummy := DBtn('~Aller '#133' cette date', BS_PUSHBUTTON Or BS_DEFAULT, 12, H - 36, 160, ID_OK);
  Dummy := DBtn('Au~jourd''hui', BS_PUSHBUTTON, W - 220, H - 36, 104, 30);
  Dummy := DBtn('~Fermer', BS_PUSHBUTTON, W - 108, H - 36, 96, ID_CANCEL);
  PutDate(EdD, EdM, EdY, SelJ);
  D1Update;
  If DlgRun(EdD) = ID_OK Then
    If DlgJ >= 0 Then SelJ := DlgJ;
  DlgClose;
  Redraw;
End;

{ ------------------------------------------- 2. annees bissextiles }

Function LeapReason(Y : LongInt) : String;
Begin
  If Y Mod 400 = 0 Then LeapReason := YStr(Y) + ' est divisible par 400 : bissextile.'
  Else If Y Mod 100 = 0 Then LeapReason := YStr(Y) + ' est divisible par 100 mais pas par 400 : non.'
  Else If Y Mod 4 = 0 Then LeapReason := YStr(Y) + ' est divisible par 4 et pas par 100 : bissextile.'
  Else LeapReason := YStr(Y) + ' n''est pas divisible par 4 : non bissextile.';
End;

Function PrevLeap(Y : LongInt) : LongInt;
Begin
  Repeat
    Dec(Y);
  Until (Y < 1) Or IsLeap(Y);
  PrevLeap := Y;
End;

Function NextLeap(Y : LongInt) : LongInt;
Begin
  Repeat
    Inc(Y);
  Until (Y > 9999) Or IsLeap(Y);
  NextLeap := Y;
End;

Procedure D2Update(Lst : Boolean);
Var Y, A, B, K, N, P : LongInt; Ok, OkA, OkB : Boolean; S : String;
Begin
  RsClear;
  Y := SVal(CtlText(EdA), Ok);
  If Not Ok Or (Y < 1) Or (Y > 9999) Then RsAdd('Ann'#130'e invalide (de 1 '#133' 9999).', CLR_RED)
  Else
  Begin
    If IsLeap(Y) Then
      RsAdd(YStr(Y) + ' est bissextile (366 jours) ; 29 f'#130'vrier : ' + DayN[WeekDay(ToJdn(Y, 2, 29))] + '.',
            CLR_DARKBLUE)
    Else RsAdd(YStr(Y) + ' n''est pas bissextile (365 jours ; f'#130'vrier : 28).', CLR_DARKBLUE);
    RsAdd(LeapReason(Y), CLR_BLACK);
    S := '';
    P := PrevLeap(Y);
    If P >= 1 Then S := 'Pr'#130'c'#130'dente : ' + YStr(P) Else S := 'Pr'#130'c'#130'dente : aucune';
    P := NextLeap(Y);
    If P <= 9999 Then S := S + '    Suivante : ' + YStr(P) Else S := S + '    Suivante : aucune';
    RsAdd(S, CLR_BLACK);
  End;
  If Lst Then
  Begin
    ListClear;
    A := SVal(CtlText(EdB), OkA); B := SVal(CtlText(EdC), OkB);
    If OkA And OkB And (A >= 1) And (B <= 9999) And (A <= B) Then
    Begin
      N := 0;
      For K := A To B Do
        If IsLeap(K) Then
        Begin
          Inc(N);
          ListAdd(PadR(YStr(K), 6) + '29 f'#130'vrier : ' + DayN[WeekDay(ToJdn(K, 2, 29))], ToJdn(K, 2, 29), K);
        End;
      S := IStr(N) + ' ann'#130'es bissextiles de ' + YStr(A) + ' '#133' ' + YStr(B) + ' (sur ' + IStr(B - A + 1) +
           ' ans).';
      If N > MaxLst Then S := S + ' Liste limit'#130'e.';
      DtS[1] := S; DtC[1] := CLR_BLACK;
    End
    Else
    Begin
      DtS[1] := 'Intervalle invalide (de 1 '#133' 9999).'; DtC[1] := CLR_RED;
    End;
  End;
  DlgRefresh;
End;

Procedure LeapRule; Forward;

Procedure LeapDialog;
Var W, H, Y : LongInt;
Begin
  W := 480; H := 400;
  DlgKind := 2;
  If Not DlgOpen('Ann'#130'es bissextiles', W, H) Then Exit;
  Y := YearOf(SelJ);
  DLabel('Ann'#130'e :', 12, 12, 64);
  EdA := DEdit(80, 12, 60, 10, 4);
  RsX := 12; RsY := 40; RsW := W - 24; RsH := 60;
  DLabel('Lister les ann'#130'es bissextiles de', 12, 112, 264);
  EdB := DEdit(280, 112, 56, 11, 4);
  DLabel(#133, 342, 112, 16);
  EdC := DEdit(362, 112, 56, 12, 4);
  LstH := DList(12, 140, W - 24, H - 140 - 72, 13);
  DText(12, H - 64, '', CLR_BLACK);
  DText(12, H - 64, '', CLR_BLACK);
  DtY[1] := H - 64;
  Dummy := DBtn('~Aller au 29 f'#130'vrier', BS_PUSHBUTTON Or BS_DEFAULT, 12, H - 36, 168, ID_OK);
  Dummy := DBtn('~R'#138'gle...', BS_PUSHBUTTON, W - 220, H - 36, 104, 31);
  Dummy := DBtn('~Fermer', BS_PUSHBUTTON, W - 108, H - 36, 96, ID_CANCEL);
  SetText(EdA, YStr(Y));
  SetText(EdB, YStr(MaxI(1, (Y Div 100) * 100)));
  SetText(EdC, YStr(MinI(9999, (Y Div 100) * 100 + 99)));
  D2Update(True);
  If DlgRun(EdA) = ID_OK Then
    If DlgJ >= 0 Then SelJ := DlgJ;
  DlgClose;
  Redraw;
End;

{ ------------------------------------- 3. ecart entre deux dates }

Procedure D3Update;
Var J1, J2, A, B, N, Ya, Mo, Da, W : LongInt; Err, S : String; Neg : Boolean;
Begin
  RsClear;
  If Not ReadDate(EdD, EdM, EdY, J1, Err) Then
  Begin
    RsAdd('Premi'#138're date : ' + Err, CLR_RED);
    DlgRefresh;
    Exit;
  End;
  If Not ReadDate(EdD2, EdM2, EdY2, J2, Err) Then
  Begin
    RsAdd('Seconde date : ' + Err, CLR_RED);
    DlgRefresh;
    Exit;
  End;
  RsAdd('Du ' + LongDate(J1), CLR_DARKBLUE);
  RsAdd('au ' + LongDate(J2), CLR_DARKBLUE);
  RsAdd('', CLR_BLACK);
  Neg := J2 < J1;
  If Neg Then
  Begin
    A := J2; B := J1;
  End
  Else
  Begin
    A := J1; B := J2;
  End;
  N := B - A;
  S := #144'cart : ' + NStr(N) + ' jour';
  If N > 1 Then S := S + 's';
  If Neg Then S := S + ' (en arri'#138're)';
  RsAdd(S, CLR_BLACK);
  RsAdd('     = ' + NStr(N Div 7) + ' semaine(s) et ' + IStr(N Mod 7) + ' jour(s)', CLR_BLACK);
  DiffYMD(A, B, Ya, Mo, Da);
  RsAdd('     = ' + NStr(Ya) + ' an(s), ' + IStr(Mo) + ' mois et ' + IStr(Da) + ' jour(s)', CLR_BLACK);
  If N <= 89478 Then RsAdd('     = ' + NStr(N * 24) + ' heures', CLR_BLACK)
  Else RsAdd('     = ' + NStr(N Div 1000 * 24) + ' 000 heures environ', CLR_BLACK);
  RsAdd('', CLR_BLACK);
  W := WorkDays(A, B);
  RsAdd('Jours de semaine (lundi '#133' vendredi) : ' + NStr(W), CLR_BLACK);
  RsAdd('Samedis et dimanches : ' + NStr(N - W), CLR_BLACK);
  If Region <= 2 Then
  Begin
    W := WorkDaysHol(A, B);
    If W >= 0 Then RsAdd('Jours ouvrables sans les f'#130'ri'#130's (' + RegN[Region] + ') : ' + NStr(W), CLR_DARKGREEN)
    Else RsAdd('Jours ouvrables sans les f'#130'ri'#130's : sur 400 ans au plus', CLR_DARKGRAY);
  End;
  RsAdd('(la premi'#138're date est compt'#130'e, pas la derni'#138're)', CLR_DARKGRAY);
  DlgRefresh;
End;

Procedure DiffDialog;
Var W, H : LongInt;
Begin
  W := 448; H := 380;
  DlgKind := 3;
  If Not DlgOpen(#144'cart entre deux dates', W, H) Then Exit;
  DLabel('Premi'#138're date :', 12, 26, 136);
  DateFields(152, 26, 10, EdD, EdM, EdY, True);
  DLabel('Seconde date :', 12, 54, 136);
  DateFields(152, 54, 20, EdD2, EdM2, EdY2, False);
  RsX := 12; RsY := 86; RsW := W - 24; RsH := H - 86 - 46;
  Dummy := DBtn('~Fermer', BS_PUSHBUTTON Or BS_DEFAULT, W - 108, H - 36, 96, ID_CANCEL);
  PutDate(EdD, EdM, EdY, TodayJ);
  PutDate(EdD2, EdM2, EdY2, SelJ);
  D3Update;
  Dummy := DlgRun(EdD2);
  DlgClose;
  Redraw;
End;

{ --------------------------------------- 4. ajouter des jours }

{ J + N jours ouvrables (sans fins de semaine ni feries) }
Function AddWorkDays(J, N : LongInt) : LongInt;
Var St : LongInt;
Begin
  If N >= 0 Then St := 1 Else St := -1;
  N := Abs(N);
  While (N > 0) And (J > JMin) And (J < JMax) Do
  Begin
    J := J + St;
    If (WeekDay(J) <> 0) And (WeekDay(J) <> 6) And Not IsHoliday(J) Then Dec(N);
  End;
  AddWorkDays := J;
End;

Procedure D4Update;
Var J, A, M, Wk, D, R : LongInt; OkA, OkM, OkW, OkD : Boolean; Err, S : String;
Begin
  RsClear;
  DlgJ := -1;
  If Not ReadDate(EdD, EdM, EdY, J, Err) Then
  Begin
    RsAdd(Err, CLR_RED);
    DlgRefresh;
    Exit;
  End;
  A := 0; M := 0; Wk := 0; D := 0;
  If Trim(CtlText(EdA)) <> '' Then A := SVal(CtlText(EdA), OkA) Else OkA := True;
  If Trim(CtlText(EdB)) <> '' Then M := SVal(CtlText(EdB), OkM) Else OkM := True;
  If Trim(CtlText(EdC)) <> '' Then Wk := SVal(CtlText(EdC), OkW) Else OkW := True;
  If Trim(CtlText(EdE)) <> '' Then D := SVal(CtlText(EdE), OkD) Else OkD := True;
  If Not (OkA And OkM And OkW And OkD) Or (Abs(A) > 9999) Or (Abs(M) > 119988) Or (Abs(Wk) > 600000) Or
     (Abs(D) > 3700000) Then
  Begin
    RsAdd('Nombre invalide (entier, n'#130'gatif pour reculer).', CLR_RED);
    DlgRefresh;
    Exit;
  End;
  RsAdd('D'#130'part : ' + LongDate(J), CLR_BLACK);
  S := '';
  If A <> 0 Then S := S + IStr(A) + ' an(s) ';
  If M <> 0 Then S := S + IStr(M) + ' mois ';
  If Wk <> 0 Then S := S + IStr(Wk) + ' semaine(s) ';
  If D <> 0 Then
  Begin
    If Checked(ChkH) Then S := S + IStr(D) + ' jour(s) ouvrable(s)' Else S := S + IStr(D) + ' jour(s)';
  End;
  If S = '' Then S := 'rien';
  RsAdd('Ajout : ' + S, CLR_BLACK);
  R := AddMonthsJ(J, A * 12 + M);
  If R >= 0 Then
  Begin
    R := R + Wk * 7;
    If (R >= JMin) And (R <= JMax) Then
    Begin
      If Checked(ChkH) Then R := AddWorkDays(R, D) Else R := R + D;
    End;
  End;
  If (R < JMin) Or (R > JMax) Then
  Begin
    RsAdd('R'#130'sultat hors des ann'#130'es 1 '#133' 9999.', CLR_RED);
    DlgRefresh;
    Exit;
  End;
  RsAdd('', CLR_BLACK);
  RsAdd('R'#130'sultat : ' + LongDate(R), CLR_DARKBLUE);
  RsAdd('            ' + ShortDate(R) + ', semaine ISO ' + IStr(IsoWeekN(R)) + ', jour ' + IStr(DayOfYear(R)),
        CLR_BLACK);
  RsAdd(#144'cart r'#130'el : ' + NStr(R - J) + ' jour(s)', CLR_BLACK);
  RsAdd('Par rapport '#133' aujourd''hui : ' + RelText(R), CLR_BLACK);
  If IsHoliday(R) Then RsAdd('Attention : jour f'#130'ri'#130' (' + RegN[Region] + ').', CLR_RED);
  If (WeekDay(R) = 0) Or (WeekDay(R) = 6) Then RsAdd('Attention : fin de semaine.', CLR_DARKRED);
  RsAdd('(31 + 1 mois : dernier jour du mois suivant)', CLR_DARKGRAY);
  DlgJ := R;
  DlgRefresh;
End;

Procedure AddDialog;
Var W, H : LongInt;
Begin
  W := 448; H := 400;
  DlgKind := 4;
  If Not DlgOpen('Ajouter des jours '#133' une date', W, H) Then Exit;
  DLabel('Date de d'#130'part :', 12, 26, 136);
  DateFields(152, 26, 10, EdD, EdM, EdY, True);
  DLabel('Ann'#130'es', 12, 54, 80);
  EdA := DEdit(12, 72, 64, 20, 5);
  DLabel('Mois', 100, 54, 80);
  EdB := DEdit(100, 72, 64, 21, 7);
  DLabel('Semaines', 188, 54, 80);
  EdC := DEdit(188, 72, 64, 22, 7);
  DLabel('Jours', 276, 54, 80);
  EdE := DEdit(276, 72, 80, 23, 8);
  ChkH := DCheck('Jours ~ouvrables (sans fins de semaine ni f'#130'ri'#130's)', BS_AUTOCHECKBOX, 12, 100, W - 24, 24);
  RsX := 12; RsY := 126; RsW := W - 24; RsH := H - 126 - 46;
  Dummy := DBtn('~Aller '#133' cette date', BS_PUSHBUTTON Or BS_DEFAULT, 12, H - 36, 160, ID_OK);
  Dummy := DBtn('~Fermer', BS_PUSHBUTTON, W - 108, H - 36, 96, ID_CANCEL);
  PutDate(EdD, EdM, EdY, SelJ);
  SetText(EdE, '30');
  D4Update;
  If DlgRun(EdE) = ID_OK Then
    If DlgJ >= 0 Then SelJ := DlgJ;
  DlgClose;
  Redraw;
End;

{ --------------------------------------- 5. evenements du jour }

Var
  EvDay : LongInt;

Procedure D5Fill;
Var K, I : LongInt; S : String;
Begin
  ListClear;
  DayEvents(EvDay);
  For K := 0 To DeN - 1 Do
  Begin
    I := DeIdx[K];
    If EvT[I] >= 0 Then S := TimeStr(EvT[I]) + '  ' Else S := '       ';
    S := S + EvTx[I];
    If EvR[I] > 0 Then S := S + '  (' + RepN[EvR[I]] + ')';
    ListAdd(S, EvDay, I);
  End;
  RsClear;
  If DeN = 0 Then RsAdd('Aucun '#130'v'#130'nement ce jour-l'#133'.', CLR_DARKGRAY);
  EvSel := -1;
  DlgRefresh;
End;

Procedure D5Select;
Var K, I : LongInt;
Begin
  K := ListSel;
  If K < 0 Then Exit;
  I := LstI[K];
  EvSel := I;
  DlgFill := True;
  SetText(EdA, TimeStr(EvT[I]));
  SetText(EdE, EvTx[I]);
  For K := 0 To 3 Do SetCheck(RbH[K], EvR[I] = K);
  DlgFill := False;
End;

{ champs -> evenement I (I = EvN : nouveau) ; faux si invalide }
Function D5Store(I : LongInt) : Boolean;
Var T, K, R : LongInt; S : String;
Begin
  D5Store := False;
  S := Trim(CtlText(EdE));
  If S = '' Then
  Begin
    MsgBox(#144'v'#130'nement', 'Tapez le texte de l'''#130'v'#130'nement.');
    Exit;
  End;
  T := ParseTime(CtlText(EdA));
  If T = -2 Then
  Begin
    MsgBox(#144'v'#130'nement', 'Heure invalide : HH:MM (ex. 09:30), ou rien.');
    Exit;
  End;
  R := 0;
  For K := 0 To 3 Do If Checked(RbH[K]) Then R := K;
  If I >= EvN Then
  Begin
    If EvN >= MaxEv Then
    Begin
      MsgBox(#144'v'#130'nement', 'Trop d'''#130'v'#130'nements (1000 au plus).');
      Exit;
    End;
    I := EvN;
    Inc(EvN);
    EvSetDate(I, EvDay);
  End;
  EvT[I] := T; EvR[I] := R; EvTx[I] := Copy(S, 1, 60);
  SaveEvents;
  D5Store := True;
End;

Procedure D5Cmd(Id : LongInt);
Var Q : LongInt;
Begin
  Case Id Of
    ID_OK, 40 :
      If D5Store(EvN) Then
      Begin
        SetText(EdE, ''); SetText(EdA, '');
        For Q := 0 To 3 Do SetCheck(RbH[Q], Q = 0);
        D5Fill;
        Dummy := WinSetFocus(HWND_DESKTOP, EdE);
      End;
    41 :
      If EvSel < 0 Then MsgBox(#144'v'#130'nement', 'Choisissez d''abord un '#130'v'#130'nement dans la liste.')
      Else If D5Store(EvSel) Then D5Fill;
    42 :
      If EvSel < 0 Then MsgBox(#144'v'#130'nement', 'Choisissez d''abord un '#130'v'#130'nement dans la liste.')
      Else
      Begin
        If EvR[EvSel] > 0 Then
          Q := WinMessageBox(HWND_DESKTOP, DlgFr, Z('Cet '#130'v'#130'nement revient ' + RepN[EvR[EvSel]] +
                             ' : toutes ses occurrences seront supprim'#130'es. Continuer ?'),
                             Z2('Supprimer'), 0, MB_YESNO Or MB_QUERY Or MB_MOVEABLE)
        Else Q := MBID_YES;
        If Q = MBID_YES Then
        Begin
          DelEvent(EvSel);
          SaveEvents;
          SetText(EdE, ''); SetText(EdA, '');
          D5Fill;
        End;
      End;
  End;
End;

Procedure EventDialog(J : LongInt; NewOne : Boolean);
Var W, H, Hn : LongInt; S : String; Off : Boolean;
Begin
  W := 500; H := 380;
  DlgKind := 5;
  EvDay := J;
  If Not DlgOpen(#144'v'#130'nements du ' + MidDate(J), W, H) Then Exit;
  DText(12, 8, Cap(LongDate(J)), CLR_DARKBLUE);
  S := HolidayOf(J, Off);
  If S <> '' Then DText(W - 12 - Length(S) * 8, 8, S, CLR_RED);
  LstH := DList(12, 30, W - 24, 150, 13);
  RsX := 0; RsY := 0; RsW := 0; RsH := 0;
  DLabel('Heure', 12, 188, 60);
  EdA := DEdit(12, 206, 64, 10, 5);
  DLabel('Texte de l'''#130'v'#130'nement', 88, 188, 240);
  EdE := DEdit(88, 206, W - 100, 11, 60);
  DLabel('R'#130'p'#130'tition :', 12, 238, 96);
  RbH[0] := DCheck('~Aucune', WS_GROUP Or BS_AUTORADIOBUTTON, 112, 240, 86, 20);
  RbH[1] := DCheck('~Semaine', BS_AUTORADIOBUTTON, 200, 240, 90, 21);
  RbH[2] := DCheck('~Mois', BS_AUTORADIOBUTTON, 292, 240, 70, 22);
  RbH[3] := DCheck('A~nn'#130'e', BS_AUTORADIOBUTTON, 364, 240, 90, 23);
  SetCheck(RbH[0], True);
  DText(12, 268, 'Heure facultative (HH:MM). Ann'#130'e : anniversaires.', CLR_DARKGRAY);
  DText(12, 288, 'Enregistr'#130' dans ' + EvFile + '.', CLR_DARKGRAY);
  Dummy := DBtn('~Ajouter', BS_PUSHBUTTON Or BS_DEFAULT, 12, H - 36, 96, 40);
  Dummy := DBtn('~Remplacer', BS_PUSHBUTTON, 112, H - 36, 100, 41);
  Dummy := DBtn('~Supprimer', BS_PUSHBUTTON, 216, H - 36, 100, 42);
  Dummy := DBtn('~Fermer', BS_PUSHBUTTON, W - 108, H - 36, 96, ID_CANCEL);
  D5Fill;
  If NewOne Or (DeN = 0) Then Hn := EdE Else Hn := LstH;
  Dummy := DlgRun(Hn);
  DlgClose;
  Redraw;
End;

{ --------------------------------------- 6. rechercher un evenement }

{ prochaine occurrence (a partir d'aujourd'hui) d'un evenement repete,
  sinon sa date }
Function NextOcc(I : LongInt) : LongInt;
Var J, K : LongInt;
Begin
  J := EvJ[I];
  If (EvR[I] > 0) And (J < TodayJ) Then
  Begin
    Case EvR[I] Of
      1 : J := TodayJ + (7 - (TodayJ - EvJ[I]) Mod 7) Mod 7;
      2 :
      Begin
        K := 0;
        J := -1;
        While (J < 0) And (K < 48) Do
        Begin
          J := AddMonthsJ(ToJdn(YearOf(TodayJ), MonthOf(TodayJ), 1), K);
          If J >= 0 Then
          Begin
            If EvD[I] <= MonthDays(YearOf(J), MonthOf(J)) Then J := J + EvD[I] - 1 Else J := -1;
            If (J >= 0) And (J < TodayJ) Then J := -1;
          End;
          Inc(K);
        End;
        If J < 0 Then J := EvJ[I];
      End;
      3 :
      Begin
        J := -1;
        K := YearOf(TodayJ);
        While (J < 0) And (K <= MinI(9999, YearOf(TodayJ) + 8)) Do
        Begin
          If ValidDate(K, EvM[I], EvD[I]) Then
          Begin
            J := ToJdn(K, EvM[I], EvD[I]);
            If J < TodayJ Then J := -1;
          End;
          Inc(K);
        End;
        If J < 0 Then J := EvJ[I];
      End;
    End;
  End;
  NextOcc := J;
End;

Procedure D6Update;
Var I, K, N, P : LongInt; Q, S : String;
    Ord : Array[0..MaxEv - 1] Of LongInt;
    OJ : Array[0..MaxEv - 1] Of LongInt;
Begin
  ListClear;
  Q := Fold(Trim(CtlText(EdE)));
  N := 0;
  For I := 0 To EvN - 1 Do
    If (Q = '') Or (Pos(Q, Fold(EvTx[I])) > 0) Then
    Begin
      { insertion triee par date (puis heure) }
      P := NextOcc(I);
      K := N;
      While (K > 0) And ((OJ[K - 1] > P) Or ((OJ[K - 1] = P) And (EvT[Ord[K - 1]] > EvT[I]))) Do
      Begin
        OJ[K] := OJ[K - 1]; Ord[K] := Ord[K - 1];
        Dec(K);
      End;
      OJ[K] := P; Ord[K] := I;
      Inc(N);
    End;
  For K := 0 To N - 1 Do
  Begin
    I := Ord[K];
    S := ShortDate(OJ[K]) + ' ' + DayA[WeekDay(OJ[K])] + '  ';
    If EvT[I] >= 0 Then S := S + TimeStr(EvT[I]) + ' ' Else S := S + '      ';
    S := S + EvTx[I];
    If EvR[I] > 0 Then S := S + ' (' + RepN[EvR[I]] + ')';
    ListAdd(S, OJ[K], I);
  End;
  If N = 0 Then DtS[1] := 'Aucun '#130'v'#130'nement trouv'#130'.'
  Else If N = 1 Then DtS[1] := '1 '#130'v'#130'nement trouv'#130'.'
  Else DtS[1] := IStr(N) + ' '#130'v'#130'nements trouv'#130's.';
  DlgRefresh;
End;

Procedure FindEventDialog(Title : String);
Var W, H, K : LongInt;
Begin
  W := 520; H := 380;
  DlgKind := 6;
  If Not DlgOpen(Title, W, H) Then Exit;
  DLabel('Texte cherch'#130' :', 12, 12, 120);
  EdE := DEdit(136, 12, W - 148, 10, 60);
  DText(12, 38, 'Vide : tous. Majuscules et accents ignor'#130's.', CLR_DARKGRAY);
  DText(12, H - 64, '', CLR_BLACK);
  LstH := DList(12, 58, W - 24, H - 58 - 72, 13);
  Dummy := DBtn('~Aller '#133' la date', BS_PUSHBUTTON Or BS_DEFAULT, 12, H - 36, 150, ID_OK);
  Dummy := DBtn('~Fermer', BS_PUSHBUTTON, W - 108, H - 36, 96, ID_CANCEL);
  DtN := 2; DtX[1] := 12; DtY[1] := H - 64; DtC[1] := CLR_BLACK; DtS[1] := '';
  D6Update;
  If DlgRun(EdE) = ID_OK Then
  Begin
    K := DlgJ;
    If K >= 0 Then SelJ := K;
  End;
  DlgClose;
  Redraw;
End;

{ ---------------------------- 7. listes : feries et phases de la lune }

Procedure D7Update;
Var Y, K, P, Kd, Mn, J, N : LongInt; Ok : Boolean; S : String; X : Double;
Begin
  ListClear;
  Y := SVal(CtlText(EdY), Ok);
  If Not Ok Or (Y < 1) Or (Y > 9999) Then
  Begin
    DtS[1] := 'Ann'#130'e invalide (de 1 '#133' 9999).'; DtC[1] := CLR_RED;
    DlgRefresh;
    Exit;
  End;
  DtC[1] := CLR_BLACK;
  N := 0;
  If LstKind = 0 Then
  Begin
    If Region > 2 Then DtS[1] := 'Aucune r'#130'gion choisie (menu Options).'
    Else
    Begin
      BuildHol(Y, Region);
      For K := 0 To HolN - 1 Do
      Begin
        S := ShortDate(HolJ[K]) + ' ' + DayA[WeekDay(HolJ[K])] + '  ' + HolNm[K];
        If Not HolOff[K] Then S := S + ' (non f'#130'ri'#130')' Else Inc(N);
        ListAdd(S, HolJ[K], K);
      End;
      DtS[1] := IStr(N) + ' jours f'#130'ri'#130's (' + RegN[Region] + ') en ' + YStr(Y) + ' ; ' +
                IStr(WorkDays(ToJdn(Y, 1, 1), ToJdn(Y + 1, 1, 1))) + ' jours de semaine.';
    End;
  End
  Else
  Begin
    { lunaisons qui touchent l'annee }
    X := ToJdn(Y, 1, 1);
    P := Floor((X - 2451550.09766) / LunarMonth) - 1;
    For K := P To P + 14 Do
      For Kd := 0 To 3 Do
      Begin
        X := PhaseJde(K, Kd);
        J := Floor(X + 0.5);
        Mn := Trunc((X + 0.5 - J) * 1440.0);
        If YearOf(J) = Y Then
        Begin
          S := ShortDate(J) + ' ' + DayA[WeekDay(J)] + '  ' + TimeStr(Mn) + ' UTC  ' + PhaseN[Kd];
          ListAdd(S, J, Kd);
          If Kd = 2 Then Inc(N);
        End;
      End;
    DtS[1] := IStr(N) + ' pleines lunes en ' + YStr(Y) + ' (heures en temps universel).';
  End;
  DlgRefresh;
End;

Procedure ListDialog(Kind : LongInt);
Var W, H : LongInt;
Begin
  W := 500; H := 400;
  DlgKind := 7;
  LstKind := Kind;
  If Kind = 0 Then
  Begin
    If Not DlgOpen('Jours f'#130'ri'#130's de l''ann'#130'e', W, H) Then Exit;
  End
  Else If Not DlgOpen('Phases de la lune de l''ann'#130'e', W, H) Then Exit;
  DLabel('Ann'#130'e :', 12, 12, 64);
  EdY := DEdit(80, 12, 60, 10, 4);
  If Kind = 0 Then DText(156, 14, 'R'#130'gion : ' + RegN[Region] + ' (menu Options)', CLR_DARKGRAY)
  Else DText(156, 14, 'Nouvelle lune, quartiers, pleine lune', CLR_DARKGRAY);
  DText(12, H - 64, '', CLR_BLACK);
  DtY[1] := H - 64;
  LstH := DList(12, 42, W - 24, H - 42 - 72, 13);
  Dummy := DBtn('~Aller '#133' la date', BS_PUSHBUTTON Or BS_DEFAULT, 12, H - 36, 150, ID_OK);
  Dummy := DBtn('~Fermer', BS_PUSHBUTTON, W - 108, H - 36, 96, ID_CANCEL);
  SetText(EdY, YStr(YearOf(SelJ)));
  D7Update;
  If DlgRun(LstH) = ID_OK Then
    If DlgJ >= 0 Then SelJ := DlgJ;
  DlgClose;
  Redraw;
End;

{ ----------------------------- 8. rechercher un jour de la semaine }

Procedure D8Update;
Var D, M, Wd, A, B, Y, K, N, M1, M2 : LongInt; OkD, OkA, OkB : Boolean; S : String;
Begin
  ListClear;
  DtC[1] := CLR_BLACK;
  D := SVal(CtlText(EdD), OkD);
  S := Trim(CtlText(EdM));
  If S = '' Then M := 0 Else M := ParseMonth(S);
  A := SVal(CtlText(EdA), OkA); B := SVal(CtlText(EdB), OkB);
  Wd := -1;
  For K := 0 To 6 Do If Checked(RbH[K]) Then Wd := K;
  If Not OkD Or (D < 1) Or (D > 31) Or ((S <> '') And (M = 0)) Or Not OkA Or Not OkB Or (A < 1) Or (B > 9999) Or
     (A > B) Or (Wd < 0) Then
  Begin
    DtS[1] := 'Crit'#138'res invalides (jour 1 '#133' 31, ann'#130'es de 1 '#133' 9999).'; DtC[1] := CLR_RED;
    DlgRefresh;
    Exit;
  End;
  If M = 0 Then
  Begin
    M1 := 1; M2 := 12;
  End
  Else
  Begin
    M1 := M; M2 := M;
  End;
  N := 0;
  For Y := A To B Do
    For K := M1 To M2 Do
      If (D <= MonthDays(Y, K)) And (WeekDay(ToJdn(Y, K, D)) = Wd) Then
      Begin
        Inc(N);
        ListAdd(Cap(LongDate(ToJdn(Y, K, D))) + '  (' + RelText(ToJdn(Y, K, D)) + ')', ToJdn(Y, K, D), 0);
      End;
  S := IStr(N) + ' date(s) trouv'#130'e(s)';
  If N > MaxLst Then S := S + ', ' + IStr(MaxLst) + ' affich'#130'es';
  DtS[1] := S + '.';
  DlgRefresh;
End;

Procedure FindWdDialog;
Var W, H, K, Y : LongInt;
Begin
  W := 520; H := 420;
  DlgKind := 8;
  If Not DlgOpen('Rechercher un jour de la semaine', W, H) Then Exit;
  DText(12, 6, 'Dates o'#151' le jour du mois tombe un jour de la semaine donn'#130' :', CLR_BLACK);
  DLabel('Jour', 12, 26, 40);
  EdD := DEdit(12, 44, 40, 10, 2);
  DLabel('Mois (vide : tous)', 64, 26, 150);
  EdM := DEdit(64, 44, 110, 11, 9);
  DLabel('De l''ann'#130'e', 228, 26, 88);
  EdA := DEdit(228, 44, 60, 12, 4);
  DLabel(#133' l''ann'#130'e', 324, 26, 88);
  EdB := DEdit(324, 44, 60, 13, 4);
  For K := 0 To 6 Do
    If K = 0 Then RbH[K] := DCheck(DayN[K], WS_GROUP Or BS_AUTORADIOBUTTON, 12, 74, 92, 20 + K)
    Else If K < 4 Then RbH[K] := DCheck(DayN[K], BS_AUTORADIOBUTTON, 12 + K * 96, 74, 92, 20 + K)
    Else RbH[K] := DCheck(DayN[K], BS_AUTORADIOBUTTON, 12 + (K - 4) * 96, 94, 92, 20 + K);
  DText(12, H - 64, '', CLR_BLACK);
  DtY[1] := H - 64;
  LstH := DList(12, 120, W - 24, H - 120 - 72, 30);
  Dummy := DBtn('~Aller '#133' la date', BS_PUSHBUTTON Or BS_DEFAULT, 12, H - 36, 150, ID_OK);
  Dummy := DBtn('~Fermer', BS_PUSHBUTTON, W - 108, H - 36, 96, ID_CANCEL);
  Y := YearOf(SelJ);
  SetText(EdD, '13');
  SetText(EdA, YStr(Y));
  SetText(EdB, YStr(MinI(9999, Y + 10)));
  SetCheck(RbH[5], True);
  D8Update;
  If DlgRun(EdD) = ID_OK Then
    If DlgJ >= 0 Then SelJ := DlgJ;
  DlgClose;
  Redraw;
End;

{ ------------------------------------ commandes et notifications }

Procedure DlgCmd(Id : LongInt);
Var K : LongInt;
Begin
  If Id = ID_CANCEL Then
  Begin
    DlgEnd := ID_CANCEL;
    Exit;
  End;
  Case DlgKind Of
    1 :
      If Id = 30 Then
      Begin
        PutDate(EdD, EdM, EdY, TodayJ);
        D1Update;
      End
      Else If Id = ID_OK Then
      Begin
        If DlgJ >= 0 Then DlgEnd := ID_OK Else Beep;
      End;
    2 :
      If Id = 31 Then LeapRule
      Else If Id = ID_OK Then
      Begin
        K := ListSel;
        If K >= 0 Then DlgJ := LstJ[K]
        Else If IsLeap(SVal(CtlText(EdA), DlgFill)) Then DlgJ := ToJdn(SVal(CtlText(EdA), DlgFill), 2, 29)
        Else DlgJ := -1;
        DlgFill := False;
        If DlgJ >= 0 Then DlgEnd := ID_OK Else Beep;
      End;
    3 : If Id = ID_OK Then DlgEnd := ID_CANCEL;
    4 :
      If Id = ID_OK Then
      Begin
        If DlgJ >= 0 Then DlgEnd := ID_OK Else Beep;
      End;
    5 : D5Cmd(Id);
    6, 7, 8 :
      If Id = ID_OK Then
      Begin
        K := ListSel;
        If (K < 0) And (LstN > 0) Then K := 0;
        If K >= 0 Then
        Begin
          DlgJ := LstJ[K];
          DlgEnd := ID_OK;
        End
        Else Beep;
      End;
  End;
End;

Procedure DlgCtl(Id, Code : LongInt);
Begin
  Case DlgKind Of
    1 : If Code = EN_CHANGE Then D1Update;
    2 :
      If Code = EN_CHANGE Then D2Update(Id <> 10)
      Else If (Id = 13) And (Code = LN_ENTER) Then DlgCmd(ID_OK);
    3 : If Code = EN_CHANGE Then D3Update;
    4 : If (Code = EN_CHANGE) Or ((Id = 24) And (Code = BN_CLICKED)) Then D4Update;
    5 :
      If (Id = 13) And ((Code = LN_SELECT) Or (Code = LN_ENTER)) Then D5Select;
    6 :
      If (Id = 10) And (Code = EN_CHANGE) Then D6Update
      Else If (Id = 13) And (Code = LN_ENTER) Then DlgCmd(ID_OK);
    7 :
      If (Id = 10) And (Code = EN_CHANGE) Then D7Update
      Else If (Id = 13) And (Code = LN_ENTER) Then DlgCmd(ID_OK);
    8 :
      If ((Id >= 10) And (Id <= 13) And (Code = EN_CHANGE)) Or ((Id >= 20) And (Id <= 26) And (Code = BN_CLICKED)) Then
        D8Update
      Else If (Id = 30) And (Code = LN_ENTER) Then DlgCmd(ID_OK);
  End;
End;

{ ------------------------------------------------------------- aide }

Procedure HReset;
Begin
  HelpLen := 0; HelpBuf[0] := 0;
End;

Procedure HAdd(S : String);
Var K : LongInt;
Begin
  For K := 1 To Length(S) Do
    If HelpLen < 2040 Then
    Begin
      HelpBuf[HelpLen] := Ord(S[K]);
      Inc(HelpLen);
    End;
  HelpBuf[HelpLen] := 0;
End;

Procedure HShow(Title : String);
Begin
  Dummy := WinMessageBox(HWND_DESKTOP, Frame, LongInt(@HelpBuf), Z2(Title), 0, MB_OK Or MB_INFORMATION Or MB_MOVEABLE);
End;

Procedure ShowHelp;
Begin
  HReset;
  HAdd('Le Calendrier affiche un mois, une semaine ou une ann'#130'e (menu Affichage ou boutons Mois, Semaine, ');
  HAdd('Ann'#130'e). Cliquez sur un jour pour le choisir : le panneau de droite le d'#130'crit (jour de l''ann'#130'e, ');
  HAdd('semaine ISO, lune, f'#130'ri'#130', '#130'v'#130'nements).'#10#10);
  HAdd('Rechercher : une date (quel jour de la semaine ?), un jour de semaine (ex. les vendredis 13), un ');
  HAdd(#130'v'#130'nement ; prochain f'#130'ri'#130', prochaine pleine ou nouvelle lune.'#10#10);
  HAdd('Outils : ann'#130'es bissextiles, '#130'cart entre deux dates (jours, semaines, mois, jours ouvrables), ');
  HAdd('ajout de jours, liste des f'#130'ri'#130's et des phases de la lune de l''ann'#130'e.'#10#10);
  HAdd(#144'v'#130'nements : double-clic sur un jour ou Entr'#130'e. Heure facultative, r'#130'p'#130'tition chaque ');
  HAdd('semaine, mois ou ann'#130'e. Enregistr'#130's dans ' + EvFile + '.'#10#10);
  HAdd('Options : premier jour de la semaine (dimanche ou lundi), jours f'#130'ri'#130's du Qu'#130'bec, du Canada ');
  HAdd('ou de la France. Calendrier gr'#130'gorien proleptique, ann'#130'es 1 '#133' 9999.');
  HShow('Aide du Calendrier');
End;

Procedure ShowKeys;
Begin
  HReset;
  HAdd('Fl'#138'ches : jour pr'#130'c'#130'dent ou suivant, semaine pr'#130'c'#130'dente ou suivante.'#10);
  HAdd('Pg.Pr'#130'c, Pg.Suiv : mois (semaine, ann'#130'e) pr'#130'c'#130'dent ou suivant.'#10);
  HAdd('Ctrl+Pg.Pr'#130'c, Ctrl+Pg.Suiv : ann'#130'e pr'#130'c'#130'dente ou suivante.'#10);
  HAdd('Origine ou T : aujourd''hui.   M, S, A : vues Mois, Semaine, Ann'#130'e.'#10);
  HAdd('Entr'#130'e : '#130'v'#130'nements du jour.   Inser : nouvel '#130'v'#130'nement.'#10);
  HAdd('Ctrl+G : aller '#133' une date.   Ctrl+F : rechercher une date.'#10);
  HAdd('Ctrl+E : rechercher un '#130'v'#130'nement.   Ctrl+B : ann'#130'es bissextiles.'#10);
  HAdd('Ctrl+C : copier la date.   F1 : aide.   F3 : quitter.'#10#10);
  HAdd('Souris : clic sur un jour pour le choisir ; double-clic : '#130'v'#130'nements du jour (vue Mois ou ');
  HAdd('Semaine) ou ouverture du mois (vue Ann'#130'e). Boutons << < > >> : ann'#130'e et p'#130'riode.');
  HShow('Clavier et souris');
End;

Procedure LeapRule;
Begin
  HReset;
  HAdd('Calendrier gr'#130'gorien : une ann'#130'e est bissextile (366 jours, 29 f'#130'vrier) si elle est ');
  HAdd('divisible par 4, sauf les ann'#130'es s'#130'culaires (divisibles par 100) qui ne le sont que si elles ');
  HAdd('sont divisibles par 400.'#10#10);
  HAdd('Exemples : 2024 oui (divisible par 4), 2026 non, 1900 non (divisible par 100 mais pas par 400), ');
  HAdd('2000 oui (divisible par 400), 2100 non.'#10#10);
  HAdd('Il y a donc 97 ann'#130'es bissextiles par p'#130'riode de 400 ans : l''ann'#130'e moyenne dure ');
  HAdd('365,2425 jours, tr'#138's pr'#138's de l''ann'#130'e tropique (365,2422 jours). Le calendrier julien, ');
  HAdd('avant la r'#130'forme, ajoutait un 29 f'#130'vrier tous les 4 ans sans exception (365,25 jours).');
  HShow('Ann'#130'es bissextiles');
End;

Procedure ReformHelp;
Begin
  HReset;
  HAdd('Le calendrier gr'#130'gorien a '#130't'#130' institu'#130' par le pape Gr'#130'goire XIII (bulle Inter ');
  HAdd('gravissimas, 1582) : le jeudi 4 octobre 1582 (julien) a '#130't'#130' suivi du vendredi 15 octobre ');
  HAdd('1582 (gr'#130'gorien), dix jours ayant '#130't'#130' supprim'#130's pour recaler l'''#130'quinoxe de ');
  HAdd('printemps.'#10#10);
  HAdd('Les pays l''ont adopt'#130' '#133' des dates diff'#130'rentes : France en d'#130'cembre 1582, Nouvelle-');
  HAdd('France avec la France, Grande-Bretagne et ses colonies en 1752, Russie en 1918, Gr'#138'ce en 1923.'#10#10);
  HAdd('Ce Calendrier utilise le calendrier gr'#130'gorien proleptique : la r'#138'gle gr'#130'gorienne est ');
  HAdd('appliqu'#130'e aussi avant 1582 (comme la norme ISO 8601), de l''an 1 '#133' l''an 9999. Une date ');
  HAdd('historique '#130'crite en julien doit donc '#136'tre convertie (10 jours d'''#130'cart en 1582, 13 jours ');
  HAdd('depuis 1900).');
  HShow('R'#130'forme gr'#130'gorienne');
End;

Procedure About;
Begin
  HReset;
  HAdd('Calendrier'#10'OS2-Zero (Presentation Manager)'#10#10);
  HAdd('Vues Mois, Semaine et Ann'#130'e, recherche de dates, ann'#130'es bissextiles, jours f'#130'ri'#130's, ');
  HAdd('phases de la lune, calculs sur les dates et '#130'v'#130'nements.'#10#10);
  HAdd('Copyright Gladir.com 2026');
  HShow('A propos du Calendrier');
End;

{ ------------------------------------------------- commandes principales }

Procedure SetView(V : LongInt);
Begin
  View := V;
  SetMarks;
  SaveCfg;
  Redraw;
End;

Procedure GoJ(J : LongInt);
Begin
  SelJ := ClampJ(J);
  Redraw;
End;

Procedure Step(Dir : LongInt);
Var J : LongInt;
Begin
  Case View Of
    vWeek : GoJ(SelJ + 7 * Dir);
    vYear :
    Begin
      J := AddMonthsJ(SelJ, 12 * Dir);
      If J >= 0 Then GoJ(J) Else Beep;
    End;
  Else
    Begin
      J := AddMonthsJ(SelJ, Dir);
      If J >= 0 Then GoJ(J) Else Beep;
    End;
  End;
End;

Procedure StepYear(Dir : LongInt);
Var J : LongInt;
Begin
  J := AddMonthsJ(SelJ, 12 * Dir);
  If J >= 0 Then GoJ(J) Else Beep;
End;

{ prochain jour ferie apres la date choisie }
Procedure NextHoliday;
Var Y, K, J : LongInt;
Begin
  If Region > 2 Then
  Begin
    MsgBox('Jours f'#130'ri'#130's', 'Choisissez d''abord une r'#130'gion dans le menu Options.');
    Exit;
  End;
  For Y := YearOf(SelJ) To MinI(9999, YearOf(SelJ) + 1) Do
  Begin
    BuildHol(Y, Region);
    For K := 0 To HolN - 1 Do
      If HolOff[K] And (HolJ[K] > SelJ) Then
      Begin
        J := HolJ[K];
        MsgBox('Prochain jour f'#130'ri'#130, HolNm[K] + #10 + Cap(LongDate(J)) + #10 + Cap(RelText(J)));
        GoJ(J);
        Exit;
      End;
  End;
  Beep;
End;

{ prochaine phase Kd (0 nouvelle, 2 pleine) apres la date choisie }
Procedure NextPhase(Kd : LongInt);
Var K, J, Mn : LongInt; X : Double;
Begin
  X := SelJ;
  K := Floor((X - 2451550.09766) / LunarMonth) - 1;
  Repeat
    X := PhaseJde(K, Kd);
    Inc(K);
  Until Floor(X + 0.5) > SelJ;
  J := Floor(X + 0.5);
  Mn := Trunc((X + 0.5 - J) * 1440.0);
  If J > JMax Then
  Begin
    Beep;
    Exit;
  End;
  MsgBox(PhaseN[Kd], Cap(LongDate(J)) + ' ' + #133' ' + TimeStr(Mn) + ' UTC' + #10 + Cap(RelText(J)));
  GoJ(J);
End;

Procedure ExportYear;
Var Y, M, J, J1, J2, K, R : LongInt; S : String;
Begin
  Y := YearOf(SelJ);
  ClipReset;
  ClipYear(Y);
  If Region <= 2 Then
  Begin
    ClipAdd('');
    ClipAdd('Jours f'#130'ri'#130's (' + RegN[Region] + ')');
    BuildHol(Y, Region);
    For K := 0 To HolN - 1 Do
      If HolOff[K] Then ClipAdd('  ' + ShortDate(HolJ[K]) + ' ' + DayA[WeekDay(HolJ[K])] + '  ' + HolNm[K]);
  End;
  ClipAdd('');
  ClipAdd(#144'v'#130'nements');
  J1 := ToJdn(Y, 1, 1); J2 := ToJdn(Y, 12, 31);
  R := 0;
  For J := J1 To J2 Do
  Begin
    DayEvents(J);
    For K := 0 To DeN - 1 Do
      If ClipLen < SizeOf(ClipBuf) - 200 Then
      Begin
        ClipAdd('  ' + ShortDate(J) + ' ' + DayA[WeekDay(J)] + '  ' + EvLine(DeIdx[K]));
        Inc(R);
      End;
  End;
  If R = 0 Then ClipAdd('  (aucun)');
  { ClipBuf -> IoBuf }
  IoLen := ClipLen;
  For K := 0 To ClipLen - 1 Do IoBuf[K] := ClipBuf[K];
  S := 'C:\CAL' + Pad0(Y, 4) + '.TXT';
  If WriteFile(S) Then MsgBox('Exporter l''ann'#130'e', 'L''ann'#130'e ' + YStr(Y) + ' a '#130't'#130' '#130'crite dans ' + S + '.')
  Else MsgBox('Exporter l''ann'#130'e', 'Impossible d'''#130'crire ' + S + '.');
  M := 0;
End;

Procedure Command(Id : LongInt);
Begin
  Case Id Of
    cmNewEv : EventDialog(SelJ, True);
    cmDayEv : EventDialog(SelJ, False);
    cmListEv : FindEventDialog('Liste des '#130'v'#130'nements');
    cmExport : ExportYear;
    cmQuit : Dummy := WinPostMsg(Client, WM_CLOSE, 0, 0);
    cmCopyDate :
    Begin
      ClipReset;
      ClipAdd(Cap(LongDate(SelJ)));
      ClipLen := ClipLen - 2; ClipBuf[ClipLen] := 0;
      ClipSend;
    End;
    cmCopyMonth :
    Begin
      ClipReset;
      ClipMonth(YearOf(SelJ), MonthOf(SelJ));
      ClipSend;
    End;
    cmCopyYear :
    Begin
      ClipReset;
      ClipYear(YearOf(SelJ));
      ClipSend;
    End;
    cmMonth : SetView(vMonth);
    cmWeek : SetView(vWeek);
    cmYear : SetView(vYear);
    cmWkNum :
    Begin
      ShowWk := Not ShowWk;
      SetView(View);
    End;
    cmMoon :
    Begin
      ShowMoon := Not ShowMoon;
      SetView(View);
    End;
    cmHol :
    Begin
      ShowHol := Not ShowHol;
      SetView(View);
    End;
    cmToday : GoJ(TodayJ);
    cmPrev : Step(-1);
    cmNext : Step(1);
    cmPrevY : StepYear(-1);
    cmNextY : StepYear(1);
    cmGoto : FindDateDialog('Aller '#133' la date');
    cmFindDate : FindDateDialog('Rechercher une date');
    cmFindWd : FindWdDialog;
    cmFindEv : FindEventDialog('Rechercher un '#130'v'#130'nement');
    cmNextHol : NextHoliday;
    cmNextFull : NextPhase(2);
    cmNextNew : NextPhase(0);
    cmLeap : LeapDialog;
    cmDiff : DiffDialog;
    cmAdd : AddDialog;
    cmHolList : ListDialog(0);
    cmMoonList : ListDialog(1);
    cmSun, cmMon :
    Begin
      FirstDay := Id - cmSun;
      SetView(View);
    End;
    cmRegQc, cmRegCa, cmRegFr, cmRegNone :
    Begin
      Region := Id - cmRegQc;
      HolY := -1;
      SetView(View);
    End;
    cmHelp : ShowHelp;
    cmKeys : ShowKeys;
    cmLeapRule : LeapRule;
    cmReform : ReformHelp;
    cmAbout : About;
  End;
End;

{ ------------------------------------------------- fenetre principale }

Function HitDay(X, Y : LongInt) : LongInt;
Begin
  Case View Of
    vWeek : HitDay := HitWeek(X, Y);
    vYear : HitDay := HitYear(X, Y);
  Else
    HitDay := HitMonth(X, Y);
  End;
End;

Function DoChar(Mp1, Mp2 : LongInt) : Boolean;
Var Fl, Vk, Ch, D : LongInt; R : Boolean;
Begin
  { R : touche traitee (le nom de la fonction dans une expression serait
    un appel recursif) }
  DoChar := False;
  Fl := Lo16(Mp1); Ch := Lo16(Mp2); Vk := Hi16(Mp2);
  If (Fl And KC_KEYUP) <> 0 Then Exit;
  If (Fl And KC_VIRTUALKEY) <> 0 Then
  Begin
    If View = vWeek Then D := 1 Else D := 7;
    R := True;
    Case Vk Of
      VK_LEFT : GoJ(SelJ - 1);
      VK_RIGHT : GoJ(SelJ + 1);
      VK_UP : GoJ(SelJ - D);
      VK_DOWN : GoJ(SelJ + D);
      VK_PAGEUP : If (Fl And KC_CTRL) <> 0 Then StepYear(-1) Else Step(-1);
      VK_PAGEDOWN : If (Fl And KC_CTRL) <> 0 Then StepYear(1) Else Step(1);
      VK_HOME : GoJ(TodayJ);
      VK_ENTER, VK_NEWLINE : Command(cmDayEv);
      VK_INSERT : Command(cmNewEv);
      VK_F1 : Command(cmHelp);
      VK_F3 : Command(cmQuit);
      VK_ESC : ;
    Else
      R := False;
    End;
    If R Then
    Begin
      DoChar := True;
      Exit;
    End;
  End;
  If (Fl And KC_ALT) <> 0 Then Exit;
  R := True;
  If (Fl And KC_CTRL) <> 0 Then
  Begin
    If (Ch >= 97) And (Ch <= 122) Then Ch := Ch - 96
    Else If (Ch >= 65) And (Ch <= 90) Then Ch := Ch - 64;
    Case Ch Of
      3 : Command(cmCopyDate);
      7 : Command(cmGoto);
      6 : Command(cmFindDate);
      5 : Command(cmFindEv);
      2 : Command(cmLeap);
    Else
      R := False;
    End;
    DoChar := R;
    Exit;
  End;
  If (Fl And KC_CHAR) = 0 Then Exit;
  Case Ch Of
    77, 109 : Command(cmMonth);
    83, 115 : Command(cmWeek);
    65, 97 : Command(cmYear);
    84, 116 : Command(cmToday);
    43 : Command(cmNext);
    45 : Command(cmPrev);
  Else
    R := False;
  End;
  DoChar := R;
End;

Function ClientProc(H, Msg, Mp1, Mp2 : LongInt) : LongInt;
Var I, X, Y, J : LongInt;
Begin
  ClientProc := 0;
  Case Msg Of
    WM_PAINT : Paint(H);
    WM_BUTTON1DOWN, WM_BUTTON1DBLCLK :
    Begin
      Dummy := WinSetFocus(HWND_DESKTOP, H);
      X := S16(Mp1); Y := CliH - 1 - S16(Mp1 Shr 16);
      I := HitNav(X, Y);
      If I >= 0 Then
      Begin
        Pressed := I; Hot := I;
        Dummy := WinSetCapture(HWND_DESKTOP, H);
        RedrawNav;
      End
      Else
      Begin
        J := HitDay(X, Y);
        If (J >= JMin) And (J <= JMax) Then
        Begin
          SelJ := J;
          Redraw;
          If Msg = WM_BUTTON1DBLCLK Then
          Begin
            If View = vYear Then SetView(vMonth) Else EventDialog(SelJ, False);
          End;
        End;
      End;
      ClientProc := 1;
    End;
    WM_MOUSEMOVE :
    Begin
      If Pressed >= 0 Then
      Begin
        X := S16(Mp1); Y := CliH - 1 - S16(Mp1 Shr 16);
        I := HitNav(X, Y);
        If I <> Hot Then
        Begin
          Hot := I;
          RedrawNav;
        End;
      End;
      ClientProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
    End;
    WM_BUTTON1UP :
    Begin
      If Pressed >= 0 Then
      Begin
        X := S16(Mp1); Y := CliH - 1 - S16(Mp1 Shr 16);
        I := Pressed;
        Pressed := -1; Hot := -1;
        Dummy := WinSetCapture(HWND_DESKTOP, 0);
        RedrawNav;
        If HitNav(X, Y) = I Then Command(NavCmd[I]);
      End;
      ClientProc := 1;
    End;
    WM_CHAR :
      If DoChar(Mp1, Mp2) Then ClientProc := 1
      Else ClientProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
    WM_COMMAND : Command(Lo16(Mp1));
    WM_TIMER :
    Begin
      J := GetToday;
      If J <> TodayJ Then
      Begin
        TodayJ := J;
        Redraw;
      End;
    End;
    WM_CLOSE :
    Begin
      SaveCfg;
      Dummy := WinPostMsg(H, WM_QUIT, 0, 0);
    End;
  Else
    ClientProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
  End;
End;

{ ------------------------------------------------------ essais (/TEST) }

Var
  NOk, NFail : LongInt;

{ journal : port serie COM1 }
Procedure Log(S : String);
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

Procedure TRes(Name : String; Ok : Boolean; Got : String);
Begin
  If Ok Then
  Begin
    Inc(NOk);
    Log('OK     ' + Name + ' -> ' + Got);
  End
  Else
  Begin
    Inc(NFail);
    Log('ECHEC  ' + Name + ' -> ' + Got);
  End;
End;

Procedure TWd(Y, M, D, Want : LongInt);
Var W : LongInt;
Begin
  W := WeekDay(ToJdn(Y, M, D));
  TRes('jour de ' + Pad0(Y, 4) + '-' + Pad0(M, 2) + '-' + Pad0(D, 2) + ' = ' + DayN[Want], W = Want, DayN[W]);
End;

Procedure TLeap(Y : LongInt; Want : Boolean);
Var S : String;
Begin
  If IsLeap(Y) Then S := 'bissextile' Else S := 'non bissextile';
  TRes('bissextile ' + YStr(Y) + ' = ' + IStr(Ord(Want)), IsLeap(Y) = Want, S);
End;

Procedure TIso(Y, M, D, WY0, WN0 : LongInt);
Var WY, WN : LongInt;
Begin
  IsoWeek(ToJdn(Y, M, D), WY, WN);
  TRes('semaine ISO de ' + IsoDate(ToJdn(Y, M, D)) + ' = ' + IStr(WN0) + '/' + IStr(WY0), (WY = WY0) And (WN = WN0),
       IStr(WN) + '/' + IStr(WY));
End;

Procedure TEaster(Y, M, D : LongInt);
Var J : LongInt;
Begin
  J := EasterJ(Y);
  TRes('Paques ' + YStr(Y) + ' = ' + IsoDate(ToJdn(Y, M, D)), J = ToJdn(Y, M, D), IsoDate(J));
End;

Procedure TJ(Name : String; Got, Want : LongInt);
Begin
  TRes(Name + ' = ' + IsoDate(Want), Got = Want, IsoDate(Got));
End;

Procedure TN(Name : String; Got, Want : LongInt);
Begin
  TRes(Name + ' = ' + IStr(Want), Got = Want, IStr(Got));
End;

{ phase Kd le jour attendu (temps universel) }
Procedure TMoon(Y, M, D, Kd : LongInt);
Var Kind, Mn : LongInt; Age, Ill : Double;
Begin
  DayMoon(ToJdn(Y, M, D), Kind, Mn, Age, Ill);
  If Kind >= 0 Then
    TRes(PhaseN[Kd] + ' le ' + IsoDate(ToJdn(Y, M, D)), Kind = Kd, PhaseN[Kind] + ' ' + TimeStr(Mn) + ' UTC')
  Else TRes(PhaseN[Kd] + ' le ' + IsoDate(ToJdn(Y, M, D)), False, 'aucune phase');
End;

Procedure THol(R, Y, M, D : LongInt; Want : String);
Var Off : Boolean; S : String; R0 : LongInt;
Begin
  R0 := Region; Region := R;
  S := HolidayOf(ToJdn(Y, M, D), Off);
  Region := R0;
  TRes('ferie ' + RegN[R] + ' ' + IsoDate(ToJdn(Y, M, D)) + ' = ' + Want, (S = Want) And Off, S);
End;

Procedure RunTests;
Var J, Y, M, D, Ya, Mo, Da, Bad : LongInt;
Begin
  NOk := 0; NFail := 0;
  Log('CALENDAR /TEST : debut');
  { --- jours de la semaine }
  TWd(2000, 1, 1, 6);
  TWd(1582, 10, 15, 5);
  TWd(1776, 7, 4, 4);
  TWd(2026, 12, 15, 2);
  TWd(1969, 7, 20, 0);
  TWd(1, 1, 1, 1);
  TWd(9999, 12, 31, 5);
  TWd(1900, 1, 1, 1);
  TWd(2024, 2, 29, 4);
  TWd(1867, 7, 1, 1);
  TWd(1789, 7, 14, 2);
  { --- annees bissextiles }
  TLeap(1900, False); TLeap(2000, True); TLeap(2024, True); TLeap(2100, False);
  TLeap(2026, False); TLeap(1600, True); TLeap(4, True); TLeap(1, False);
  TN('jours de fevrier 2024', MonthDays(2024, 2), 29);
  TN('jours de fevrier 1900', MonthDays(1900, 2), 28);
  TN('bissextile precedente 2026', PrevLeap(2026), 2024);
  TN('bissextile suivante 2096', NextLeap(2096), 2104);
  { --- semaines ISO }
  TIso(2026, 1, 1, 2026, 1);
  TIso(2027, 1, 1, 2026, 53);
  TIso(2021, 1, 3, 2020, 53);
  TIso(2008, 12, 29, 2009, 1);
  TIso(2026, 12, 15, 2026, 51);
  TIso(2024, 12, 30, 2025, 1);
  TIso(2000, 1, 1, 1999, 52);
  { --- Paques }
  TEaster(2024, 3, 31); TEaster(2025, 4, 20); TEaster(2026, 4, 5); TEaster(2000, 4, 23);
  TEaster(2038, 4, 25); TEaster(1818, 3, 22); TEaster(2285, 3, 22);
  { --- jour julien, jour de l'annee, ecarts, ajouts }
  TN('jour julien 2000-01-01', ToJdn(2000, 1, 1), 2451545);
  TN('jour de l''annee 2026-12-15', DayOfYear(ToJdn(2026, 12, 15)), 349);
  TN('jour de l''annee 2024-12-31', DayOfYear(ToJdn(2024, 12, 31)), 366);
  TN('ecart 2000-01-01 -> 2026-12-15', ToJdn(2026, 12, 15) - ToJdn(2000, 1, 1), 9845);
  TN('ecart 0001-01-01 -> 9999-12-31', ToJdn(9999, 12, 31) - ToJdn(1, 1, 1), 3652058);
  TJ('2026-12-15 + 30 jours', ToJdn(2026, 12, 15) + 30, ToJdn(2027, 1, 14));
  TJ('2024-02-28 + 1 jour', ToJdn(2024, 2, 28) + 1, ToJdn(2024, 2, 29));
  TJ('2023-02-28 + 1 jour', ToJdn(2023, 2, 28) + 1, ToJdn(2023, 3, 1));
  TJ('2024-01-31 + 1 mois', AddMonthsJ(ToJdn(2024, 1, 31), 1), ToJdn(2024, 2, 29));
  TJ('2026-12-15 - 13 mois', AddMonthsJ(ToJdn(2026, 12, 15), -13), ToJdn(2025, 11, 15));
  DiffYMD(ToJdn(2020, 1, 15), ToJdn(2026, 12, 15), Ya, Mo, Da);
  TRes('ecart 2020-01-15 -> 2026-12-15 = 6 a 11 m 0 j', (Ya = 6) And (Mo = 11) And (Da = 0),
       IStr(Ya) + ' a ' + IStr(Mo) + ' m ' + IStr(Da) + ' j');
  DiffYMD(ToJdn(2026, 1, 31), ToJdn(2026, 3, 1), Ya, Mo, Da);
  TRes('ecart 2026-01-31 -> 2026-03-01 = 0 a 1 m 1 j', (Ya = 0) And (Mo = 1) And (Da = 1),
       IStr(Ya) + ' a ' + IStr(Mo) + ' m ' + IStr(Da) + ' j');
  TN('jours de semaine 2026-12-14 -> 2026-12-21', WorkDays(ToJdn(2026, 12, 14), ToJdn(2026, 12, 21)), 5);
  TN('jours de semaine en 2026', WorkDays(ToJdn(2026, 1, 1), ToJdn(2027, 1, 1)), 261);
  Region := 0;
  TN('jours ouvrables Quebec 2026-12-21 -> 2027-01-04', WorkDaysHol(ToJdn(2026, 12, 21), ToJdn(2027, 1, 4)), 8);
  TJ('2026-12-24 + 1 jour ouvrable (Quebec)', AddWorkDays(ToJdn(2026, 12, 24), 1), ToJdn(2026, 12, 28));
  { --- conversions aller-retour sur toutes les dates de 1 a 9999 }
  Bad := 0;
  For J := JMin To JMax Do
  Begin
    FromJdn(J, Y, M, D);
    If (ToJdn(Y, M, D) <> J) Or Not ValidDate(Y, M, D) Then Inc(Bad);
  End;
  TN('aller-retour des 3 652 059 dates (erreurs)', Bad, 0);
  { --- jours feries }
  THol(0, 2026, 5, 18, 'Journ'#130'e nationale des patriotes');
  THol(0, 2026, 9, 7, 'F'#136'te du Travail');
  THol(0, 2026, 10, 12, 'Action de gr'#131'ce');
  THol(0, 2026, 4, 3, 'Vendredi saint');
  THol(0, 2026, 6, 24, 'F'#136'te nationale du Qu'#130'bec');
  THol(1, 2026, 9, 30, 'V'#130'rit'#130' et r'#130'conciliation');
  THol(2, 2026, 5, 14, 'Ascension');
  THol(2, 2026, 5, 25, 'Lundi de Pentec'#147'te');
  THol(2, 2026, 7, 14, 'F'#136'te nationale');
  { --- phases de la lune (temps universel) }
  TMoon(2024, 4, 8, 0);
  TMoon(2024, 9, 18, 2);
  TMoon(2024, 12, 15, 2);
  TMoon(2024, 1, 11, 0);
  TMoon(2000, 1, 6, 0);
  TMoon(2026, 12, 24, 2);
  { --- texte }
  TRes('date longue 2026-12-01', LongDate(ToJdn(2026, 12, 1)) = 'mardi 1er d'#130'cembre 2026',
       LongDate(ToJdn(2026, 12, 1)));
  TN('mois "juil"', ParseMonth('juil'), 7);
  TN('mois "DEC"', ParseMonth('DEC'), 12);
  TN('mois "f'#130'v"', ParseMonth('f'#130'v'), 2);
  TN('mois "jui" (ambigu)', ParseMonth('jui'), 0);
  TN('heure "9h30"', ParseTime('9h30'), 570);
  Log('CALENDAR /TEST : ' + IStr(NOk) + ' reussis, ' + IStr(NFail) + ' echoues');
  Log('CALENDAR /TEST : fin');
End;

Var
  Fl, Sw, Sh, Fw, Fh, X, Y, K : LongInt;
  Rc, Rf : Array[0..3] Of LongInt;
  Qmsg : Array[0..7] Of LongInt;
  S : String;

BEGIN
  { exceptions du coprocesseur masquees (calculs de la lune) }
  CpuCw := $037F;
  asm
    fldcw CpuCw
  end;
  Client := 0; Frame := 0; MenuHw := 0;
  CliW := CW0; CliH := CH0;
  HolY := -1; HolReg := -1; LcOk := False;
  Pressed := -1; Hot := -1;
  View := vMonth; FirstDay := 0; Region := 0;
  ShowWk := True; ShowMoon := True; ShowHol := True;
  EvN := 0;
  TestMode := False;
  For K := 1 To ParamCount Do
  Begin
    S := UpStr(ParamStr(K));
    If S = '/TEST' Then TestMode := True;
  End;
  TodayJ := GetToday;
  SelJ := TodayJ;
  If TestMode Then
  Begin
    RunTests;
    Halt(0);
  End;
  Hab := WinInitialize(0);
  Hmq := WinCreateMsgQueue(Hab, 0);
  LoadCfg;
  LoadEvents;
  Dummy := WinRegisterClass(Hab, Z('OS2CALENDAR'), LongInt(@ClientProc), 0, 0);
  Fl := FCF_TITLEBAR Or FCF_SYSMENU Or FCF_MINBUTTON Or FCF_DLGBORDER Or FCF_TASKLIST;
  Client := 0;
  Frame := WinCreateStdWindow(HWND_DESKTOP, 0, LongInt(@Fl), Z('OS2CALENDAR'), Z2('Calendrier'), 0, 0, 0,
                              LongInt(@Client));
  BuildMenu;
  { taille du cadre : zone client CliW x CliH + bordures, titre et menus }
  Dummy := WinSetWindowPos(Frame, 0, 0, 0, CliW + 40, CliH + 80, SWP_SIZE);
  Dummy := WinQueryWindowRect(Frame, LongInt(@Rf));
  Dummy := WinQueryWindowRect(Client, LongInt(@Rc));
  FrDW := (Rf[2] - Rf[0]) - (Rc[2] - Rc[0]);
  FrDH := (Rf[3] - Rf[1]) - (Rc[3] - Rc[1]);
  Fw := CliW + FrDW;
  Fh := CliH + FrDH;
  Sw := WinQuerySysValue(HWND_DESKTOP, SV_CXSCREEN); Sh := WinQuerySysValue(HWND_DESKTOP, SV_CYSCREEN);
  X := (Sw - Fw) Div 2; If X < 0 Then X := 0;
  Y := (Sh - Fh) Div 2; If Y < 0 Then Y := 0;
  Dummy := WinSetWindowPos(Frame, HWND_TOP, X, Y, Fw, Fh,
                           SWP_SIZE Or SWP_MOVE Or SWP_ZORDER Or SWP_SHOW Or SWP_ACTIVATE);
  Dummy := WinSetActiveWindow(HWND_DESKTOP, Frame);
  Dummy := WinSetFocus(HWND_DESKTOP, Client);
  Dummy := WinStartTimer(Hab, Client, 1, 30000);
  While WinGetMsg(Hab, LongInt(@Qmsg), 0, 0, 0) <> 0 Do Dummy := WinDispatchMsg(Hab, LongInt(@Qmsg));
  Dummy := WinStopTimer(Hab, Client, 1);
  Dummy := WinDestroyWindow(Frame);
END.
