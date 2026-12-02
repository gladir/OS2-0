{ @author: Sylvain Maltais (support@gladir.com)
  @created: 2026
  @website(https://www.gladir.com/os2-0)
  @abstract(Target: OS2PC -COS2)
  @description: SUMY - Resume automatique de texte pour le Presentation
                Manager d'OS2-Zero, base sur SUMY.PAS du depot OCR-0
                (clone en Pascal de la commande sumy).
}

(* Compilation : OS2PC SUMY.PAS SUMY.EXE

  Resume automatique (dossier Productivite du bureau) : un petit
  traitement de texte en mode Mise en page qui sait resumer le document
  ouvert. Le moteur vient de SUMY.PAS du depot OCR-0 de l'auteur
  (https://github.com/gladir/OCR-0), clone de la commande sumy : memes
  algorithmes, memes mots vides, memes radicaux, meme decoupage en
  phrases ; il donne les memes phrases que la commande d'origine.

  Fonctionnement du moteur (repris de SUMY.PAS) :
    - le document est decoupe en paragraphes (une ligne vide les
      separe ; les lignes d'un meme paragraphe sont jointes par une
      espace), les espaces multiples sont ramenees a une seule ;
    - chaque paragraphe est decoupe en phrases : un point, un point
      d'exclamation, un point d'interrogation ou des points de
      suspension terminent la phrase si le mot suivant commence par une
      majuscule, un chiffre, un guillemet ou une parenthese, sauf apres
      une abreviation connue (M., Mme, Dr, etc., fig., z.B. ...), un sigle
      pointe court ou une initiale ;
    - chaque phrase est decoupee en mots ramenes en minuscules ; les mots
      vides de la langue sont ecartes, les autres sont reduits a leur
      radical (algorithme de Porter pour l'anglais, retrait du plus long
      suffixe connu pour les autres langues) et numerotes dans un
      dictionnaire (table de hachage) ;
    - l'algorithme choisi note les phrases : luhn (groupes de mots
      significatifs), edmundson (mots bonus et malus, mots cles,
      emplacement), lsa (analyse semantique latente, Steinberger-Jezek),
      text-rank (PageRank sur le recouvrement des mots), lex-rank
      (PageRank sur la similarite cosinus tf-idf, seuil 0,1), sum-basic
      (probabilite moyenne des mots, choix glouton), kl (divergence de
      Kullback-Leibler, choix glouton), reduction (somme des liens entre
      phrases) et random (hasard) ;
    - les meilleures phrases (note decroissante ; a note egale, la plus
      ancienne) sont gardees et montrees dans l'ordre du document.
  Le PageRank de text-rank et lex-rank travaille sur des listes de liens
  (seulement les poids non nuls) au lieu de la matrice carree de
  SUMY.PAS : memes sommes dans le meme ordre, mais bien moins de memoire.
  Les phrases sont gardees comme des plages du document (points de code
  Unicode) : le surlignage et la navigation viennent de la.

  Langues : anglais, francais, allemand, espagnol, italien, portugais,
  neerlandais, tcheque et slovaque (listes de mots vides et de suffixes
  de SUMY.PAS, en UTF-8 dans les constantes) ; la langue peut etre
  detectee (nombre de mots vides reconnus de chaque langue). Pour
  edmundson, la commande d'origine exige trois fichiers de mots (bonus,
  malus, nuls) : ici ils sont facultatifs (Resume - Mots d'Edmundson),
  sinon des listes integrees pour chaque langue sont utilisees.

  Interface (idees reprises de WorDium, WORD.PAS du depot OFFICE-0) :
    - vue Mise en page : pages blanches au format A4 (21 x 29,7 cm, 1 cm
      = 29 points a 100 %) avec ombre, marges de 2,5 cm, reperes des
      coins de la zone de texte, numero de page en pied de page, sur un
      fond gris ; regle graduee en centimetres avec les taquets des
      marges ; zoom de 75 a 200 % ;
    - styles de paragraphe detectes : Titre (premiere ligne courte sans
      ponctuation finale : 1,5 fois plus grand, gras, bleu marine),
      Titre 1 (ligne courte isolee sans ponctuation finale : gras) et
      Normal ; retour a la ligne automatique a la largeur de la page ;
    - edition : curseur, selection au clavier (Maj + fleches) et a la
      souris (glisser, double clic : mot), frappe, Retour arriere,
      Suppr, Entree, Couper / Copier / Coller (presse-papiers de PM),
      Annuler, Rechercher, defilement (barre, Pg prec / Pg suiv) ;
    - les phrases retenues sont surlignees en jaune dans le document ;
      le volet du resume (en bas ou a droite) les liste dans l'ordre du
      document ; un clic sur une phrase du volet la montre dans le
      document ; le resume est refait automatiquement apres une pause
      de la frappe (Resume - Mise a jour automatique) ;
    - barre d'outils dessinee (icones dessinees dans le code, listes de
      l'algorithme et de la longueur), barre d'etat (phrases, mots,
      phrases retenues, pourcentage, algorithme, langue, position) ;
    - fichiers texte : UTF-8 (avec ou sans BOM), UTF-16 ou page de
      codes 850, detectes a l'ouverture ; les lignes coupees d'un
      paragraphe peuvent etre rejointes (cela ne change pas le resume,
      qui joint deja les lignes d'un paragraphe) ; enregistrement du
      document et du resume (.TXT) ; export HTML (document avec les
      phrases retenues surlignees, puis le resume) ; boites Ouvrir et
      Enregistrer sous dans le style d'OS/2 ;
    - reglages dans SUMY.INI (C:\OS2, sinon C:\, sinon D:\).

  Dessin : toute la zone cliente est dessinee dans une image 8 bits en
  memoire (police 8 x 16 du VGA obtenue par VioGetFont, agrandie au
  besoin pour le zoom et les titres ; gras par double frappe ; lettres
  accentuees absentes de la police composees : lettre de base et
  accent), puis recopiee par GpiDrawBits. Sans police, le texte passe
  par GpiCharStringAt.

  Ligne de commande :
    SUMY [fichier]                     ouvre le fichier dans la fenetre
    SUMY /TEST [options] fichier       sans fenetre : ecrit le resume sur
                                       la sortie standard (une phrase par
                                       ligne, UTF-8, comme sumy)
  Options : /ALGO:nom (luhn, edmundson, lsa, text-rank, lex-rank,
  sum-basic, kl, reduction, random ; ou le nom seul, comme sumy),
  /LONG:N ou /LONG:N% (--length=), /LANG:langue (--language= ; auto par
  defaut), /STOP:fichier (--stopwords=), /BONUS:, /STIGMA:, /NULL:
  (--bonus-words=, --stigma-words=, --null-words=), /O:fichier (resume
  ecrit dans un fichier), /E:850 (sortie en page 850), /COM1 (sortie sur
  le port serie COM1 au lieu de la sortie standard), /TIME (ligne de plus :
  langue, nombre de phrases et de radicaux, duree du calcul).

  Duree : le calcul se fait dans le fil de la fenetre (curseur Attente).
  Sa duree est estimee avant le classement (kl croit comme phrases x
  phrases retenues x radicaux, text-rank et lex-rank comme phrases x
  phrases) : au-dela de 2 s, la mise a jour automatique attend F5 ; au-dela
  de 5 s, F5 demande confirmation (le bureau ne repond pas pendant ce
  temps). Dans QEMU, 670 phrases : lex-rank 0,9 s, text-rank 1,4 s, kl
  (2 phrases) 0,8 s, kl (20 %) 30 s.
  Exemple : SUMY /TEST /ALGO:lex-rank /LONG:3 C:\FICHIER.TXT
*)

Program Sumy;

{$R-,S-,I-}
{$H-}

Const
  WM_CREATE = $0001; WM_SIZE = $0007; WM_SETFOCUS = $000F; WM_COMMAND = $0020; WM_PAINT = $0023;
  WM_TIMER = $0024; WM_CLOSE = $0029; WM_QUIT = $002A; WM_CONTROL = $0030; WM_INITMENU = $0033;
  WM_MOUSEMOVE = $0070; WM_BUTTON1DOWN = $0071; WM_BUTTON1UP = $0072; WM_BUTTON1DBLCLK = $0073;
  WM_BUTTON2DOWN = $0074; WM_CHAR = $007A;
  FCF_TITLEBAR = 1; FCF_SYSMENU = 2; FCF_SIZEBORDER = 8; FCF_MINBUTTON = $10; FCF_MAXBUTTON = $20;
  FCF_DLGBORDER = $100; FCF_TASKLIST = $800;
  HWND_DESKTOP = 1; HWND_TOP = 3;
  SWP_SIZE = 1; SWP_MOVE = 2; SWP_ZORDER = 4; SWP_SHOW = 8; SWP_ACTIVATE = $80;
  WS_VISIBLE = $80000000; WS_TABSTOP = $00020000;
  WC_COMBOBOX = $FFFF0002; WC_BUTTON = $FFFF0003; WC_STATIC = $FFFF0005; WC_ENTRYFIELD = $FFFF0006;
  WC_LISTBOX = $FFFF0007;
  BS_PUSHBUTTON = 0; BS_AUTOCHECKBOX = 2; BS_DEFAULT = $0400;
  SS_TEXT = 1; DT_VCENTER = $0400;
  ES_AUTOSCROLL = 4; ES_MARGIN = 8;
  EM_SETTEXTLIMIT = $0143; EM_SETSEL = $0142;
  BM_QUERYCHECK = $0124; BM_SETCHECK = $0125;
  LM_INSERTITEM = $0161; LM_SELECTITEM = $0164; LM_QUERYSELECTION = $0165; LM_DELETEALL = $016E;
  LN_SELECT = 1; LN_ENTER = 5;
  MIS_TEXT = 1; MIS_SEPARATOR = 4; MIS_SUBMENU = $10;
  MIA_CHECKED = $2000; MIA_DISABLED = $4000; MM_SETITEMATTR = $0192;
  MB_OK = 0; MB_YESNO = 4; MB_YESNOCANCEL = 5; MB_QUERY = $10; MB_WARNING = $20; MB_INFORMATION = $30;
  MB_ERROR = $40; MB_MOVEABLE = $4000; MBID_YES = 6; MBID_NO = 7; MBID_CANCEL = 2;
  KC_CHAR = 1; KC_VIRTUALKEY = 2; KC_SHIFT = 8; KC_CTRL = $10; KC_ALT = $20; KC_KEYUP = $40;
  VK_BACKSPACE = $05; VK_TAB = $06; VK_BACKTAB = $07; VK_NEWLINE = $08; VK_ESC = $0F;
  VK_PAGEUP = $11; VK_PAGEDOWN = $12; VK_END = $13; VK_HOME = $14; VK_LEFT = $15; VK_UP = $16;
  VK_RIGHT = $17; VK_DOWN = $18; VK_INSERT = $1A; VK_DELETE = $1B; VK_ENTER = $1E;
  VK_F1 = $20; VK_F2 = $21; VK_F3 = $22; VK_F4 = $23; VK_F5 = $24; VK_F6 = $25; VK_F7 = $26;
  VK_F8 = $27; VK_F9 = $28;
  SPTR_ARROW = 1; SPTR_WAIT = 3;
  { couleurs de l'image (index de la palette) }
  kBlack = 0; kNavy = 1; kGreen = 2; kTeal = 3; kMaroon = 4; kPurple = 5; kOlive = 6; kSilver = 7;
  kGray = 8; kBlue = 9; kLime = 10; kCyan = 11; kRed = 12; kMagenta = 13; kYellow = 14; kWhite = 15;
  kShadow = 16; kDesk = 17; kPale = 18;
  { dimensions (points) }
  TbH = 30; RlH = 22; SbH = 20; ScrW = 16; SplW = 6; HdH = 20;
  MaxTb = 24;
  MaxDoc = 524288;           { points de code au plus dans le document }
  MaxSent = 3000;            { phrases analysees au plus }
  AppTitle = 'R'#130'sum'#130' automatique';
  AppVer = '1.0';
  SumyVer = '1.0';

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
Function WinSetWindowText(H, P : LongInt) : LongInt; External 'PMWIN';
Function WinQueryWindowText(H, Cch, P : LongInt) : LongInt; External 'PMWIN';
Function WinMessageBox(HPar, HOwn, PText, PCap, Id, Fl : LongInt) : LongInt; External 'PMWIN';
Function WinPopupMenu(HPar, HOwn, HMenu, X, Y, Id, Fs : LongInt) : LongInt; External 'PMWIN';
Function WinPostMsg(H, Msg, Mp1, Mp2 : LongInt) : LongInt; External 'PMWIN';
Function WinSendMsg(H, Msg, Mp1, Mp2 : LongInt) : LongInt; External 'PMWIN';
Function WinCreateMenu(HPar, P : LongInt) : LongInt; External 'PMWIN';
Function WinQuerySysValue(HD, Ix : LongInt) : LongInt; External 'PMWIN';
Function WinSetFocus(HD, H : LongInt) : LongInt; External 'PMWIN';
Function WinQueryFocus(HD : LongInt) : LongInt; External 'PMWIN';
Function WinSetActiveWindow(HD, H : LongInt) : LongInt; External 'PMWIN';
Function WinCalcFrameRect(H, P, FClient : LongInt) : LongInt; External 'PMWIN';
Function WinEnableWindow(H, En : LongInt) : LongInt; External 'PMWIN';
Function WinSetCapture(HD, H : LongInt) : LongInt; External 'PMWIN';
Function WinStartTimer(Hab, H, Id, Dt : LongInt) : LongInt; External 'PMWIN';
Function WinStopTimer(Hab, H, Id : LongInt) : LongInt; External 'PMWIN';
Function WinUpdateWindow(H : LongInt) : LongInt; External 'PMWIN';
Function WinOpenClipbrd(Hab : LongInt) : LongInt; External 'PMWIN';
Function WinEmptyClipbrd(Hab : LongInt) : LongInt; External 'PMWIN';
Function WinSetClipbrdData(Hab, Data, Fmt, Info : LongInt) : LongInt; External 'PMWIN';
Function WinQueryClipbrdData(Hab, Fmt : LongInt) : LongInt; External 'PMWIN';
Function WinCloseClipbrd(Hab : LongInt) : LongInt; External 'PMWIN';
Function WinSetPresParam(H, Id, Cb, P : LongInt) : LongInt; External 'PMWIN';
Function WinQuerySysPointer(HD, Id, Ld : LongInt) : LongInt; External 'PMWIN';
Function WinSetPointer(HD, H : LongInt) : LongInt; External 'PMWIN';
Function WinAlarm(HD, Typ : LongInt) : LongInt; External 'PMWIN';
Function GpiCreateLogColorTable(Hps, Opt, Fmt, St, N, P : LongInt) : LongInt; External 'PMGPI';
Function GpiSetColor(Hps, C : LongInt) : LongInt; External 'PMGPI';
Function GpiCharStringAt(Hps, PPt, N, P : LongInt) : LongInt; External 'PMGPI';
Function GpiDrawBits(Hps, PBits, Pbmi, N, P, Rop, Fl : LongInt) : LongInt; External 'PMGPI';
Function VioGetFont(PInfo, H : LongInt) : LongInt; External 'VIOCALLS' Name 'VioGetFont';
Function DosOpen(PName, PHf, PAct, Cb, Attr, Fl, Mode, PEa : LongInt) : LongInt; External 'DOSCALLS';
Function DosRead(H, B, Cb, PA : LongInt) : LongInt; External 'DOSCALLS';
Function DosWrite(H, B, Cb, PA : LongInt) : LongInt; External 'DOSCALLS';
Function DosClose(H : LongInt) : LongInt; External 'DOSCALLS';
Function DosDelete(PName : LongInt) : LongInt; External 'DOSCALLS';
Function DosFindFirst(PSpec, PHDir, Attr, PBuf, CbBuf, PCount, Level : LongInt) : LongInt; External 'DOSCALLS';
Function DosFindNext(HDir, PBuf, CbBuf, PCount : LongInt) : LongInt; External 'DOSCALLS';
Function DosFindClose(HDir : LongInt) : LongInt; External 'DOSCALLS';
Function DosQueryPathInfo(PName, Level, PInfo, Cb : LongInt) : LongInt; External 'DOSCALLS';
Function DosQueryCurrentDisk(PDisk, PLogical : LongInt) : LongInt; External 'DOSCALLS';
Function DosQueryCurrentDir(Disk, PBuf, PLen : LongInt) : LongInt; External 'DOSCALLS';
Function KTicks : LongInt; External 'DOSCALLS' Name 'GetTickCount';

Type
  TUBytes = Array[0..$3FFFFFFF] Of Byte;
  PUBytes = ^TUBytes;
  TULongs = Array[0..$FFFFFFF] Of LongInt;
  PULongs = ^TULongs;
  TDoubles = Array[0..$7FFFFFF] Of Double;
  PDoubles = ^TDoubles;
  PUByte = ^Byte;
  PULong = ^LongInt;
  { tampon d'octets qui grandit }
  TUBuf = Record
    P : PUBytes;
    Len, Cap : LongInt;
  End;
  { tableau d'entiers qui grandit }
  TLArr = Record
    P : PULongs;
    N, Cap : LongInt;
  End;

Var
  Dummy : LongInt;
  ZBuf, ZBuf2 : Array[0..299] Of Byte;
  MemFail : Boolean;          { une allocation a echoue }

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

Function RdB(A : LongInt) : LongInt;
Var Q : PUByte;
Begin
  Q := Pointer(A);
  RdB := Q^;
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

Function LoStr(S : String) : String;
Var K : LongInt;
Begin
  For K := 1 To Length(S) Do
    If (S[K] >= 'A') And (S[K] <= 'Z') Then S[K] := Chr(Ord(S[K]) + 32);
  LoStr := S;
End;

Function TrimS(S : String) : String;
Begin
  While (Length(S) > 0) And (S[1] <= ' ') Do Delete(S, 1, 1);
  While (Length(S) > 0) And (S[Length(S)] <= ' ') Do Delete(S, Length(S), 1);
  TrimS := S;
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
  If V >= 32768 Then V := V - 65536;
  S16 := V;
End;

Function ExtOf(N : String) : String;
Var K : LongInt; R : String;
Begin
  R := '';
  K := Length(N);
  While (K > 0) And (N[K] <> '.') And (N[K] <> '\') Do Dec(K);
  If (K > 0) And (N[K] = '.') Then R := UpStr(Copy(N, K + 1, 10));
  ExtOf := R;
End;

Function NameOf(N : String) : String;
Var K : LongInt;
Begin
  K := Length(N);
  While (K > 0) And (N[K] <> '\') And (N[K] <> ':') Do Dec(K);
  NameOf := Copy(N, K + 1, 255);
End;

{ repertoire du nom (avec la barre oblique finale) }
Function DirPart(N : String) : String;
Var K : LongInt;
Begin
  K := Length(N);
  While (K > 0) And (N[K] <> '\') Do Dec(K);
  DirPart := Copy(N, 1, K);
End;

Function WithExt(N, E : String) : String;
Var K : LongInt; R : String;
Begin
  R := N;
  K := Length(R);
  While (K > 0) And (R[K] <> '.') And (R[K] <> '\') Do Dec(K);
  If (K > 0) And (R[K] = '.') Then R := Copy(R, 1, K - 1);
  WithExt := R + '.' + E;
End;

Function CurDirS : String;
Var D, Lg, N : LongInt; B : Array[0..259] Of Byte; S : String; K : LongInt;
Begin
  D := 0; Lg := 0;
  Dummy := DosQueryCurrentDisk(LongInt(@D), LongInt(@Lg));
  If (D < 1) Or (D > 26) Then D := 3;
  N := 250; B[0] := 0;
  Dummy := DosQueryCurrentDir(0, LongInt(@B), LongInt(@N));
  S := Chr(Ord('A') + D - 1) + ':\';
  K := 0;
  While (K < 250) And (B[K] <> 0) Do
  Begin
    S := S + Chr(B[K]);
    Inc(K);
  End;
  If S[Length(S)] <> '\' Then S := S + '\';
  CurDirS := S;
End;

{ nombre (pour cent) avec une decimale : 12,5 }
Function Pct1(A, B : LongInt) : String;
Var V : LongInt; S : String;
Begin
  If B <= 0 Then
  Begin
    Pct1 := '0';
    Exit;
  End;
  V := (A * 1000 + B Div 2) Div B;
  S := IStr(V Div 10);
  If V Mod 10 <> 0 Then S := S + ',' + IStr(V Mod 10);
  Pct1 := S;
End;

{ --- fichiers (DOSCALLS) --- }

Function FOpenRead(Name : String; Var H : LongInt) : Boolean;
Var A : LongInt;
Begin
  H := 0; A := 0;
  FOpenRead := DosOpen(Z(Name), LongInt(@H), LongInt(@A), 0, 0, 1, $40, 0) = 0;
End;

Function FOpenWrite(Name : String; Var H : LongInt) : Boolean;
Var A : LongInt;
Begin
  H := 0; A := 0;
  FOpenWrite := DosOpen(Z(Name), LongInt(@H), LongInt(@A), 0, 0, $12, $41, 0) = 0;
End;

Function FRead(H : LongInt; P : PUBytes; N : LongInt) : LongInt;
Var A : LongInt;
Begin
  A := 0;
  If DosRead(H, LongInt(P), N, LongInt(@A)) <> 0 Then FRead := -1 Else FRead := A;
End;

Function FWrite(H : LongInt; P : PUBytes; N : LongInt) : LongInt;
Var A : LongInt;
Begin
  A := 0;
  If DosWrite(H, LongInt(P), N, LongInt(@A)) <> 0 Then FWrite := -1 Else FWrite := A;
End;

Function FExists(Name : String) : Boolean;
Var Info : Array[0..63] Of Byte;
Begin
  FExists := DosQueryPathInfo(Z(Name), 1, LongInt(@Info), 64) = 0;
End;

{ --- tampons --- }

Procedure BufInit(Var B : TUBuf);
Begin
  B.P := Nil; B.Len := 0; B.Cap := 0;
End;

Procedure BufFree(Var B : TUBuf);
Begin
  If B.P <> Nil Then FreeMem(B.P, B.Cap);
  BufInit(B);
End;

Function BufGrow(Var B : TUBuf; Need : LongInt) : Boolean;
Var NC : LongInt; Q : PUBytes;
Begin
  BufGrow := True;
  If B.Len + Need <= B.Cap Then Exit;
  NC := B.Cap * 2;
  If NC < 1024 Then NC := 1024;
  While NC < B.Len + Need Do NC := NC * 2;
  GetMem(Q, NC);
  If Q = Nil Then
  Begin
    MemFail := True;
    BufGrow := False;
    Exit;
  End;
  If B.Len > 0 Then Move(B.P^[0], Q^[0], B.Len);
  If B.P <> Nil Then FreeMem(B.P, B.Cap);
  B.P := Q; B.Cap := NC;
End;

Procedure BufAddC(Var B : TUBuf; V : LongInt);
Begin
  If Not BufGrow(B, 1) Then Exit;
  B.P^[B.Len] := V And 255;
  Inc(B.Len);
End;

Procedure BufAdd(Var B : TUBuf; S : String);
Var K : LongInt;
Begin
  If Length(S) = 0 Then Exit;
  If Not BufGrow(B, Length(S)) Then Exit;
  For K := 1 To Length(S) Do B.P^[B.Len + K - 1] := Ord(S[K]);
  B.Len := B.Len + Length(S);
End;

Function WriteAll(Name : String; P : PUBytes; N : LongInt) : Boolean;
Var H : LongInt; R : Boolean;
Begin
  R := False;
  If FOpenWrite(Name, H) Then
  Begin
    R := (N = 0) Or (FWrite(H, P, N) = N);
    Dummy := DosClose(H);
  End;
  WriteAll := R;
End;

{ peut-on ecrire dans le repertoire D (avec la barre oblique finale) ? }
Function CanWrite(D : String) : Boolean;
Var T, S : String; R : Boolean;
Begin
  T := D + 'SUMYTEST.TMP';
  S := 'x';
  R := WriteAll(T, @S[1], 1) And FExists(T);
  Dummy := DosDelete(Z(T));
  CanWrite := R;
End;

Procedure LInit(Var A : TLArr);
Begin
  A.P := Nil; A.N := 0; A.Cap := 0;
End;

Procedure LFree(Var A : TLArr);
Begin
  If A.P <> Nil Then FreeMem(A.P, A.Cap * 4);
  LInit(A);
End;

{ place pour N elements au total }
Function LRoom(Var A : TLArr; N : LongInt) : Boolean;
Var NC : LongInt; Q : PULongs;
Begin
  LRoom := True;
  If N <= A.Cap Then Exit;
  NC := A.Cap * 2;
  If NC < 256 Then NC := 256;
  While NC < N Do NC := NC * 2;
  GetMem(Q, NC * 4);
  If Q = Nil Then
  Begin
    MemFail := True;
    LRoom := False;
    Exit;
  End;
  If A.N > 0 Then Move(A.P^[0], Q^[0], A.N * 4);
  If A.P <> Nil Then FreeMem(A.P, A.Cap * 4);
  A.P := Q; A.Cap := NC;
End;

Procedure LAdd(Var A : TLArr; V : LongInt);
Begin
  If A.N >= A.Cap Then
    If Not LRoom(A, A.N + 1) Then Exit;
  A.P^[A.N] := V;
  Inc(A.N);
End;

{ tableau de N reels (Nil si impossible) }
Function NewD(N : LongInt) : PDoubles;
Var Q : PDoubles; I : LongInt;
Begin
  If N < 1 Then N := 1;
  GetMem(Q, N * 8);
  If Q = Nil Then MemFail := True
  Else For I := 0 To N - 1 Do Q^[I] := 0.0;
  NewD := Q;
End;

Procedure FreeD(Var Q : PDoubles; N : LongInt);
Begin
  If N < 1 Then N := 1;
  If Q <> Nil Then FreeMem(Q, N * 8);
  Q := Nil;
End;

Function NewL(N : LongInt) : PULongs;
Var Q : PULongs; I : LongInt;
Begin
  If N < 1 Then N := 1;
  GetMem(Q, N * 4);
  If Q = Nil Then MemFail := True
  Else For I := 0 To N - 1 Do Q^[I] := 0;
  NewL := Q;
End;

Procedure FreeL(Var Q : PULongs; N : LongInt);
Begin
  If N < 1 Then N := 1;
  If Q <> Nil Then FreeMem(Q, N * 4);
  Q := Nil;
End;

{ ==================================================================== }
{ Unicode, UTF-8 et page de codes 850                                   }
{ ==================================================================== }

Const
  { points de code des octets 128 a 255 de la page 850 }
  U850 : Array[128..255] Of Word = (
    $C7, $FC, $E9, $E2, $E4, $E0, $E5, $E7, $EA, $EB, $E8, $EF, $EE, $EC, $C4, $C5,
    $C9, $E6, $C6, $F4, $F6, $F2, $FB, $F9, $FF, $D6, $DC, $F8, $A3, $D8, $D7, $192,
    $E1, $ED, $F3, $FA, $F1, $D1, $AA, $BA, $BF, $AE, $AC, $BD, $BC, $A1, $AB, $BB,
    $2591, $2592, $2593, $2502, $2524, $C1, $C2, $C0, $A9, $2563, $2551, $2557, $255D, $A2, $A5, $2510,
    $2514, $2534, $252C, $251C, $2500, $253C, $E3, $C3, $255A, $2554, $2569, $2566, $2560, $2550, $256C, $A4,
    $F0, $D0, $CA, $CB, $C8, $131, $CD, $CE, $CF, $2518, $250C, $2588, $2584, $A6, $CC, $2580,
    $D3, $DF, $D4, $D2, $F5, $D5, $B5, $FE, $DE, $DA, $DB, $D9, $FD, $DD, $AF, $B4,
    $AD, $B1, $2017, $BE, $B6, $A7, $F7, $B8, $B0, $A8, $B7, $B9, $B3, $B2, $25A0, $A0);

{ octet CP850 d'un point de code ; -1 : aucun }
Function Uni850(U : LongInt) : LongInt;
Var K, R : LongInt;
Begin
  R := -1;
  If U < 128 Then R := U
  Else
    For K := 128 To 255 Do
      If U850[K] = U Then
      Begin
        R := K;
        Break;
      End;
  Uni850 := R;
End;

{ octet CP850 le plus proche (enregistrement en page 850, presse-papiers) }
Function To850(U : LongInt) : LongInt;
Var R : LongInt;
Begin
  R := Uni850(U);
  If R < 0 Then
  Begin
    If (U = $2018) Or (U = $2019) Or (U = $201A) Or (U = $2032) Then R := Ord('''')
    Else If (U = $201C) Or (U = $201D) Or (U = $201E) Then R := Ord('"')
    Else If (U = $2013) Or (U = $2014) Or (U = $2010) Or (U = $2212) Then R := Ord('-')
    Else If U = $2026 Then R := Ord('.')
    Else If U = $2022 Then R := Ord('*')
    Else If (U = $152) Then R := Ord('O')
    Else If (U = $153) Then R := Ord('o')
    Else If U = $20AC Then R := Ord('E')
    Else R := Ord('?');
  End;
  To850 := R;
End;

{ ajoute le point de code U en UTF-8 a S }
Procedure PutUtf8(Var S : String; U : LongInt);
Begin
  If U < $80 Then S := S + Chr(U)
  Else If U < $800 Then S := S + Chr($C0 Or (U Shr 6)) + Chr($80 Or (U And $3F))
  Else If U < $10000 Then
    S := S + Chr($E0 Or (U Shr 12)) + Chr($80 Or ((U Shr 6) And $3F)) + Chr($80 Or (U And $3F))
  Else
    S := S + Chr($F0 Or (U Shr 18)) + Chr($80 Or ((U Shr 12) And $3F)) + Chr($80 Or ((U Shr 6) And $3F)) +
         Chr($80 Or (U And $3F));
End;

Function Utf8Len(U : LongInt) : LongInt;
Begin
  If U < $80 Then Utf8Len := 1
  Else If U < $800 Then Utf8Len := 2
  Else If U < $10000 Then Utf8Len := 3
  Else Utf8Len := 4;
End;

{ chaine CP850 (textes de l'interface) -> UTF-8 (page Web) }
Function S850Utf8(S : String) : String;
Var R : String; I : LongInt;
Begin
  R := '';
  For I := 1 To Length(S) Do
    If Ord(S[I]) >= 128 Then PutUtf8(R, U850[Ord(S[I])]) Else R := R + S[I];
  S850Utf8 := R;
End;

{ minuscule d'un point de code, comme LowerText de SUMY.PAS : ASCII,
  Latin-1 (C0 a DE sauf D7) et cyrillique de base }
Function LowerCp(U : LongInt) : LongInt;
Begin
  If (U >= 65) And (U <= 90) Then U := U + 32
  Else If (U >= $C0) And (U <= $DE) And (U <> $D7) Then U := U + 32
  Else If (U >= $410) And (U <= $42F) Then U := U + 32;
  LowerCp := U;
End;

{ majuscule ? (IsUpperAt de SUMY.PAS) }
Function IsUpperCp(U : LongInt) : Boolean;
Begin
  IsUpperCp := ((U >= 65) And (U <= 90)) Or ((U >= $C0) And (U <= $DE) And (U <> $D7)) Or
               ((U >= $410) And (U <= $42F)) Or ((U >= $100) And (U <= $17F) And Not Odd(U));
End;

{ ==================================================================== }
{ Fichiers texte : UTF-8, UTF-16, page 850                              }
{ ==================================================================== }

Var
  { document : points de code, 13 entre les lignes }
  DocT : PULongs;
  DocLen, DocCap : LongInt;
  { tampon de decodage }
  OutA : TLArr;

{ decode les octets B[0..N-1] (BOM UTF-8 ou UTF-16, UTF-8 valide, sinon
  page 850) dans OutA ; rend le nom du codage }
Function DecodeBytes(B : PUBytes; N : LongInt) : String;
Var I, C, U, K, M : LongInt; Utf, Multi, Cr : Boolean; Enc : String;
Begin
  OutA.N := 0;
  I := 0;
  Enc := 'page 850';
  If (N >= 2) And (B^[0] = $FF) And (B^[1] = $FE) Then
  Begin
    Enc := 'UTF-16';
    I := 2; Cr := False;
    While I + 1 < N Do
    Begin
      U := B^[I] Or (B^[I + 1] Shl 8);
      Inc(I, 2);
      If U = 13 Then Begin LAdd(OutA, 13); Cr := True; End
      Else If U = 10 Then Begin If Not Cr Then LAdd(OutA, 13); Cr := False; End
      Else Begin If (U <> $FEFF) And (U <> 0) Then LAdd(OutA, U); Cr := False; End;
    End;
    DecodeBytes := Enc;
    Exit;
  End;
  If (N >= 3) And (B^[0] = $EF) And (B^[1] = $BB) And (B^[2] = $BF) Then
  Begin
    I := 3; Utf := True; Enc := 'UTF-8 (BOM)';
  End
  Else
  Begin
    { UTF-8 valide avec au moins un caractere sur plusieurs octets ? }
    Utf := True; Multi := False; K := 0;
    While (K < N) And Utf Do
    Begin
      C := B^[K];
      M := 0;
      If C < $80 Then M := 0
      Else If (C >= $C2) And (C <= $DF) Then M := 1
      Else If (C And $F0) = $E0 Then M := 2
      Else If (C >= $F0) And (C <= $F4) Then M := 3
      Else Utf := False;
      Inc(K);
      While Utf And (M > 0) Do
      Begin
        If (K >= N) Or ((B^[K] And $C0) <> $80) Then Utf := False;
        Inc(K); Dec(M);
        Multi := True;
      End;
    End;
    Utf := Utf And Multi;
    If Utf Then Enc := 'UTF-8'
    Else If Not Multi Then Enc := 'ASCII';
  End;
  Cr := False;
  While I < N Do
  Begin
    C := B^[I];
    Inc(I);
    If Utf And (C >= $C0) Then
    Begin
      If (C And $E0) = $C0 Then Begin U := C And $1F; M := 1; End
      Else If (C And $F0) = $E0 Then Begin U := C And $0F; M := 2; End
      Else Begin U := C And $07; M := 3; End;
      While (M > 0) And (I < N) Do
      Begin
        U := (U Shl 6) Or (B^[I] And $3F);
        Inc(I); Dec(M);
      End;
    End
    Else If C >= $80 Then U := U850[C]
    Else U := C;
    If U = 13 Then Begin LAdd(OutA, 13); Cr := True; End
    Else If U = 10 Then Begin If Not Cr Then LAdd(OutA, 13); Cr := False; End
    Else
    Begin
      If (U <> 26) And (U <> 0) And (U <> $FEFF) Then LAdd(OutA, U);
      Cr := False;
    End;
  End;
  DecodeBytes := Enc;
End;

{ lit un fichier entier ; rend Nil si impossible (l'appelant libere N + 4
  octets) }
Function ReadWhole(Name : String; Var N : LongInt) : PUBytes;
Var H, Cap, R : LongInt; B, Q : PUBytes;
Begin
  ReadWhole := Nil;
  N := 0;
  If Not FOpenRead(Name, H) Then Exit;
  Cap := 65536;
  GetMem(B, Cap);
  If B = Nil Then
  Begin
    Dummy := DosClose(H);
    Exit;
  End;
  Repeat
    If N + 16384 > Cap Then
    Begin
      GetMem(Q, Cap * 2);
      If Q = Nil Then
      Begin
        R := 0;
        Break;
      End;
      Move(B^[0], Q^[0], N);
      FreeMem(B, Cap);
      B := Q; Cap := Cap * 2;
    End;
    R := FRead(H, @B^[N], 16384);
    If R > 0 Then N := N + R;
  Until (R <= 0) Or (N > MaxDoc * 4);
  Dummy := DosClose(H);
  GetMem(Q, N + 4);
  If Q <> Nil Then
    If N > 0 Then Move(B^[0], Q^[0], N);
  FreeMem(B, Cap);
  ReadWhole := Q;
End;

{ ==================================================================== }
{ Moteur de SUMY (depot OCR-0) : langues, mots vides, radicaux          }
{ ==================================================================== }

Const
  NLang = 9;
  LangCustom = 9;            { liste de mots vides lue dans un fichier }
  HashSize = 262147;
  StopHashSize = 4099;
  LangKey : Array[0..NLang - 1] Of String[12] = (
    'english', 'french', 'german', 'spanish', 'italian', 'portuguese', 'dutch', 'czech', 'slovak');
  LangFr : Array[0..NLang - 1] Of String[14] = (
    'Anglais', 'Fran'#135'ais', 'Allemand', 'Espagnol', 'Italien', 'Portugais', 'N'#130'erlandais',
    'Tch'#138'que', 'Slovaque');
  NAlgo = 9;
  AlgoKey : Array[0..NAlgo - 1] Of String[12] = (
    'luhn', 'edmundson', 'lsa', 'text-rank', 'lex-rank', 'sum-basic', 'kl', 'reduction', 'random');
  AlgoName : Array[0..NAlgo - 1] Of String[12] = (
    'Luhn', 'Edmundson', 'LSA', 'TextRank', 'LexRank', 'SumBasic', 'KL-Sum', 'R'#130'duction', 'Hasard');
  { abreviations (IsAbbreviation de SUMY.PAS), en trois morceaux bordes
    d'espaces }
  Abbr1 = ' mr mrs ms dr prof sr jr st mt vs etc cf fig figs no nos vol vols inc ltd co corp dept est approx ' +
          'ca ed eds pp jan feb mar apr jun jul aug sep sept oct nov dec ';
  Abbr2 = ' mon tue wed thu fri sat sun gen col lt sgt capt gov sen rep m mme mlle mmes mm dr pr env art av ' +
          'apr-j-c cie z.b u.a bzw ca d.h usw nr str dipl ing ';
  Abbr3 = ' sra srta dra ud uds sig sigg dott ing avv dhr mevr ir bv nv ';

Type
  TSent = Record
    A, B : LongInt;       { plage dans le texte compacte CT }
    DA, DB : LongInt;     { plage dans le document }
    Par : LongInt;        { numero du paragraphe (1, 2...) }
    W0, WN : LongInt;     { mots : WIds[W0 .. W0 + WN - 1] (-1 : mot vide) }
    T0, TN : LongInt;     { termes (mots pleins) : TIds }
    S0, SN : LongInt;     { vecteur creux : SpI / SpC }
  End;
  TSents = Array[0..$FFFFF] Of TSent;
  PSents = ^TSents;

Var
  { mots vides : un ensemble par langue (+ celui du fichier /STOP) }
  SwPool : TUBuf;
  SwOff, SwLen : TLArr;
  SwHash : PULongs;
  CurL : LongInt;
  { suffixes (radical simplifie) }
  SfW : Array[0..255] Of String[15];
  SfN : LongInt;
  SfFirst, SfCount : Array[0..NLang] Of LongInt;
  { listes de mots d'Edmundson : 0 bonus, 1 malus, 2 nuls }
  LwB : Array[0..2] Of TUBuf;
  LwN : Array[0..2] Of LongInt;
  LwTarget : LongInt;
  { dictionnaire des radicaux }
  DcPool : TUBuf;
  DcOff, DcLen : TLArr;
  DcHash : PULongs;
  DictN : LongInt;
  { document analyse }
  CT, CTP : TLArr;            { texte compacte (points de code) et position dans le document }
  Sn : PSents;
  NS, SnCap, ParCount : LongInt;
  SnTrunc : Boolean;          { plus de MaxSent phrases }
  WIds, TIds, SpI : TLArr;
  SpC : PDoubles;
  SpCap : LongInt;
  Ratings : PDoubles;
  RatN : LongInt;
  Chosen : PUBytes;
  ChCap, NChosen, CountWanted : LongInt;
  { liens du PageRank }
  ERow : PULongs;
  ERowN : LongInt;
  ETo : TLArr;
  EW : PDoubles;
  EWCap : LongInt;
  { reglages du moteur }
  ALang : LongInt;            { langue (0 a 8) }
  StopFromFile : Boolean;     { mots vides lus dans un fichier }
  EngErr : String;

Function HashOf(Const S : String; Size : LongInt) : LongInt;
Var I, H : LongInt;
Begin
  H := 5381;
  For I := 1 To Length(S) Do
    H := ((H * 33) Xor Ord(S[I])) And $FFFFFF;
  HashOf := H Mod Size;
End;

Function PoolEq(Var Pool : TUBuf; Off, Len : LongInt; Const W : String) : Boolean;
Var I : LongInt;
Begin
  PoolEq := False;
  If Len <> Length(W) Then Exit;
  For I := 1 To Len Do
    If Pool.P^[Off + I - 1] <> Ord(W[I]) Then Exit;
  PoolEq := True;
End;

Function PoolStr(Var Pool : TUBuf; Off, Len : LongInt) : String;
Var S : String; I : LongInt;
Begin
  If Len > 255 Then Len := 255;
  S := '';
  For I := 0 To Len - 1 Do S := S + Chr(Pool.P^[Off + I]);
  PoolStr := S;
End;

{ --- mots vides --- }

Procedure SwAddWord(L : LongInt; Const W : String);
Var H, Base, K : LongInt;
Begin
  If W = '' Then Exit;
  Base := L * StopHashSize;
  H := HashOf(W, StopHashSize);
  While SwHash^[Base + H] >= 0 Do
  Begin
    K := SwHash^[Base + H];
    If PoolEq(SwPool, SwOff.P^[K], SwLen.P^[K], W) Then Exit;
    Inc(H);
    If H >= StopHashSize Then H := 0;
  End;
  LAdd(SwOff, SwPool.Len);
  LAdd(SwLen, Length(W));
  BufAdd(SwPool, W);
  SwHash^[Base + H] := SwOff.N - 1;
End;

Function IsStopL(L : LongInt; Const W : String) : Boolean;
Var H, Base, K : LongInt;
Begin
  IsStopL := False;
  If W = '' Then Exit;
  Base := L * StopHashSize;
  H := HashOf(W, StopHashSize);
  While SwHash^[Base + H] >= 0 Do
  Begin
    K := SwHash^[Base + H];
    If PoolEq(SwPool, SwOff.P^[K], SwLen.P^[K], W) Then
    Begin
      IsStopL := True;
      Exit;
    End;
    Inc(H);
    If H >= StopHashSize Then H := 0;
  End;
End;

Function IsStop(Const W : String) : Boolean;
Begin
  If StopFromFile Then IsStop := IsStopL(LangCustom, W) Else IsStop := IsStopL(ALang, W);
End;

{ mots separes par des espaces (donnees ci-dessous) }
Procedure StopAdd(S : String);
Var I, P : LongInt;
Begin
  P := 1;
  For I := 1 To Length(S) + 1 Do
    If (I > Length(S)) Or (S[I] = ' ') Then
    Begin
      If I > P Then SwAddWord(CurL, Copy(S, P, I - P));
      P := I + 1;
    End;
End;

Procedure SufAdd(S : String);
Var I, P : LongInt;
Begin
  P := 1;
  For I := 1 To Length(S) + 1 Do
    If (I > Length(S)) Or (S[I] = ' ') Then
    Begin
      If (I > P) And (SfN < 256) Then
      Begin
        SfW[SfN] := Copy(S, P, I - P);
        Inc(SfN);
        Inc(SfCount[CurL]);
      End;
      P := I + 1;
    End;
End;

{ --- listes d'Edmundson --- }

Procedure LwAdd(K : LongInt; Const W : String);
Begin
  If W = '' Then Exit;
  BufAddC(LwB[K], Length(W));
  BufAdd(LwB[K], W);
  Inc(LwN[K]);
End;

Function LwHas(K : LongInt; Const W : String) : Boolean;
Var P, L : LongInt;
Begin
  LwHas := False;
  P := 0;
  While P < LwB[K].Len Do
  Begin
    L := LwB[K].P^[P];
    If PoolEq(LwB[K], P + 1, L, W) Then
    Begin
      LwHas := True;
      Exit;
    End;
    P := P + 1 + L;
  End;
End;

Procedure LwClear(K : LongInt);
Begin
  LwB[K].Len := 0;
  LwN[K] := 0;
End;

Procedure CueAdd(S : String);
Var I, P : LongInt;
Begin
  P := 1;
  For I := 1 To Length(S) + 1 Do
    If (I > Length(S)) Or (S[I] = ' ') Then
    Begin
      If I > P Then LwAdd(LwTarget, Copy(S, P, I - P));
      P := I + 1;
    End;
End;

{ --- donnees : mots vides et suffixes de SUMY.PAS (octets UTF-8) --- }

Procedure StopWordData(L : LongInt);
Begin
  Case L Of
    0 :
      Begin
        StopAdd('i me my myself we our ours ourselves you your yours yourself yourselves ');
        StopAdd('he him his himself she her hers herself it its itself they them their ');
        StopAdd('theirs themselves what which who whom this that these those am is are ');
        StopAdd('was were be been being have has had having do does did doing a an the ');
        StopAdd('and but if or because as until while of at by for with about against ');
        StopAdd('between into through during before after above below to from up down in ');
        StopAdd('out on off over under again further then once here there when where why ');
        StopAdd('how all any both each few more most other some such no nor not only own ');
        StopAdd('same so than too very s t can will just don should now d ll m o re ve y ');
        StopAdd('ain aren couldn didn doesn hadn hasn haven isn ma mightn mustn needn ');
        StopAdd('shan shouldn wasn weren won wouldn would could also may might must ');
        StopAdd('shall whose however yet among upon within without also via per ');
      End;
    1 :
      Begin
        StopAdd('au aux avec ce ces dans de des du elle en et eux il je la le les leur ');
        StopAdd('lui ma mais me m'#195#170'me mes moi mon ne nos notre nous on ou par pas pour ');
        StopAdd('qu que qui sa se ses son sur ta te tes toi ton tu un une vos votre vous ');
        StopAdd('c d j l '#195#160' m n s t y '#195#169't'#195#169' '#195#169't'#195#169'e '#195#169't'#195#169'es '#195#169't'#195#169's '#195#169'tant suis es est ');
        StopAdd('sommes '#195#170'tes sont serai seras sera serons serez seront serais serait ');
        StopAdd('serions seriez seraient '#195#169'tais '#195#169'tait '#195#169'tions '#195#169'tiez '#195#169'taient fus fut ');
        StopAdd('f'#195#187'mes f'#195#187'tes furent sois soit soyons soyez soient ayant eu eue eues ');
        StopAdd('eus ai as avons avez ont aurai auras aura aurons aurez auront aurais ');
        StopAdd('aurait aurions auriez auraient avais avait avions aviez avaient eut ');
        StopAdd('eurent aie aies ait ayons ayez aient cet cette ceci cela '#195#167'a celui ');
        StopAdd('celle ceux celles dont o'#195#185' ainsi alors aussi donc car si comme plus ');
        StopAdd('moins tr'#195#168's tout tous toute toutes bien peu sans sous entre vers chez ');
        StopAdd('apr'#195#168's avant depuis pendant selon lors afin autres autre quelques quel ');
        StopAdd('quelle quels quelles ni ci l'#195#160' ');
      End;
    2 :
      Begin
        StopAdd('aber alle allem allen aller alles als also am an ander andere anderem ');
        StopAdd('anderen anderer anderes auch auf aus bei bin bis bist da damit dann der ');
        StopAdd('den des dem die das dass da'#195#159' derselbe dich dir doch dort du durch ein ');
        StopAdd('eine einem einen einer eines einig einige er es etwas euch euer eure ');
        StopAdd('f'#195#188'r gegen gewesen hab habe haben hat hatte hatten hier hin hinter ich ');
        StopAdd('ihm ihn ihnen ihr ihre im in indem ins ist jede jedem jeden jeder jedes ');
        StopAdd('jene jenem jenen jener jenes jetzt kann kein keine k'#195#182'nnen machen man ');
        StopAdd('manche manchem manchen mancher manches mein meine mit muss musste nach ');
        StopAdd('nicht nichts noch nun nur ob oder ohne sehr sein seine seinem seinen ');
        StopAdd('seiner seines selbst sich sie sind so solche solchen solcher soll ');
        StopAdd('sollte sondern sonst '#195#188'ber um und uns unser unsere unter viel vom von ');
        StopAdd('vor w'#195#164'hrend war waren warst was weg weil weiter welche welchem welchen ');
        StopAdd('welcher wenn werde werden wie wieder will wir wird wirst wo wollen ');
        StopAdd('wollte w'#195#188'rde w'#195#188'rden zu zum zur zwar zwischen ');
      End;
    3 :
      Begin
        StopAdd('de la que el en y a los del se las por un para con no una su al lo como ');
        StopAdd('m'#195#161's pero sus le ya o este s'#195#173' porque esta entre cuando muy sin sobre ');
        StopAdd('tambi'#195#169'n me hasta hay donde quien desde todo nos durante todos uno les ');
        StopAdd('ni contra otros ese eso ante ellos e esto m'#195#173' antes algunos qu'#195#169' unos ');
        StopAdd('yo otro otras otra '#195#169'l tanto esa estos mucho quienes nada muchos cual ');
        StopAdd('poco ella estar estas algunas algo nosotros mi mis t'#195#186' te ti tu tus ');
        StopAdd('ellas nosotras vosotros vosotras os m'#195#173'o m'#195#173'a m'#195#173'os m'#195#173'as tuyo tuya ');
        StopAdd('tuyos tuyas suyo suya suyos suyas nuestro nuestra nuestros nuestras ');
        StopAdd('vuestro vuestra vuestros vuestras esos esas estoy est'#195#161's est'#195#161' estamos ');
        StopAdd('est'#195#161'is est'#195#161'n est'#195#169' est'#195#169's estemos est'#195#169'is est'#195#169'n es son era eran fue ');
        StopAdd('fueron ser sido he has ha hemos han hab'#195#173'a hab'#195#173'an tiene tienen tener ');
        StopAdd('tengo ');
      End;
    4 :
      Begin
        StopAdd('ad al allo ai agli all agl alla alle con col coi da dal dallo dai dagli ');
        StopAdd('dall dagl dalla dalle di del dello dei degli dell degl della delle in ');
        StopAdd('nel nello nei negli nell negl nella nelle su sul sullo sui sugli sull ');
        StopAdd('sugl sulla sulle per tra contro io tu lui lei noi voi loro mio mia miei ');
        StopAdd('mie tuo tua tuoi tue suo sua suoi sue nostro nostra nostri nostre ');
        StopAdd('vostro vostra vostri vostre mi ti ci vi lo la li le gli ne il un uno ');
        StopAdd('una ma ed se perch'#195#169' anche come dov dove che chi cui non pi'#195#185' quale ');
        StopAdd('quanto quanti quanta quante quello quelli quella quelle questo questi ');
        StopAdd('questa queste si tutto tutti a c e i l o ho hai ha abbiamo avete hanno ');
        StopAdd('abbia sono sei '#195#168' siamo siete era erano fu essere stato stata stati ');
        StopAdd('state avere fatto fare molto ');
      End;
    5 :
      Begin
        StopAdd('de a o que e do da em um para '#195#169' com n'#195#163'o uma os no se na por mais as ');
        StopAdd('dos como mas foi ao ele das tem '#195#160' seu sua ou ser quando muito h'#195#161' nos ');
        StopAdd('j'#195#161' est'#195#161' eu tamb'#195#169'm s'#195#179' pelo pela at'#195#169' isso ela entre era depois sem ');
        StopAdd('mesmo aos ter seus quem nas me esse eles est'#195#163'o voc'#195#170' tinha foram essa ');
        StopAdd('num nem suas meu '#195#160's minha t'#195#170'm numa pelos elas havia seja qual ser'#195#161' ');
        StopAdd('n'#195#179's tenho lhe deles essas esses pelas este fosse dele tu te voc'#195#170's vos ');
        StopAdd('lhes meus minhas teu tua teus tuas nosso nossa nossos nossas dela delas ');
        StopAdd('esta estes estas aquele aquela aqueles aquelas isto aquilo estou ');
        StopAdd('estamos est'#195#163'o sou somos s'#195#163'o ');
      End;
    6 :
      Begin
        StopAdd('de en van ik te dat die in een hij het niet zijn is was op aan met als ');
        StopAdd('voor had er maar om hem dan zou of wat mijn men dit zo door over ze ');
        StopAdd('zich bij ook tot je mij uit der daar haar naar heb hoe heeft hebben ');
        StopAdd('deze u want nog zal me zij nu ge geen omdat iets worden toch al waren ');
        StopAdd('veel meer doen toen moet ben zonder kan hun dus alles onder ja eens ');
        StopAdd('hier wie werd altijd doch wordt wezen kunnen ons zelf tegen na reeds ');
        StopAdd('wil kon niets uw iemand geweest andere ');
      End;
    7 :
      Begin
        StopAdd('a aby ale ani a'#197#190' '#197#190'e bude by byl byla byli bylo b'#195#189't co '#196#141'i do ho i ');
        StopAdd('jak je jeho jej'#195#173' jejich jen je'#197#161't'#196#155' jsem jsme jsou k kdy'#197#190' kter'#195#161' ');
        StopAdd('kter'#195#169' kter'#195#189' kte'#197#153#195#173' m'#195#161' maj'#195#173' m'#197#175#197#190'e na nad nebo nen'#195#173' n'#195#173' o od po ');
        StopAdd('pod pro p'#197#153'ed p'#197#153'i s se si tak tak'#195#169' to ty u u'#197#190' v ve z za ');
      End;
    8 :
      Begin
        StopAdd('a aby ale ani '#195#161'no a'#197#190' bol bola boli bolo by'#197#165' '#196#141'o do ho i ja je jeho ');
        StopAdd('jej ich jeden k ke'#196#143' ktor'#195#161' ktor'#195#169' ktor'#195#189' ktor'#195#173' m'#195#161' na nad alebo nie o ');
        StopAdd('od po pod pre pri s sa si som sme s'#195#186' to ty u'#197#190' v vo z za '#197#190'e ');
      End;
  End;
End;

Procedure SuffixData(L : LongInt);
Begin
  Case L Of
    1 :
      Begin
        SufAdd('issements issement atrices atrice ateurs ateur ations ation ements ');
        SufAdd('ement euses euse ments ment it'#195#169's it'#195#169' ives ive '#195#169'es '#195#169'e '#195#169's er ez ent ');
        SufAdd('s x e ');
      End;
    2 :
      Begin
        SufAdd('ungen ung heiten heit keiten keit lich isch ern en er es e s n ');
      End;
    3 :
      Begin
        SufAdd('amientos amiento aciones aci'#195#179'n adores ador adoras adora mente idades ');
        SufAdd('idad ables able ibles ible ando iendo ados adas ado ada idos idas ido ');
        SufAdd('ida ar er ir es os as o a e s ');
      End;
    4 :
      Begin
        SufAdd('azioni azione amente mente atori atore it'#195#160' ando endo ati ate ato ata ');
        SufAdd('are ere ire i e o a ');
      End;
    5 :
      Begin
        SufAdd('amentos amento a'#195#167#195#181'es a'#195#167#195#163'o mente idades idade adores ador ando endo ');
        SufAdd('indo ados adas ado ada idos idas ido ida ar er ir es os as o a e s ');
      End;
    6 :
      Begin
        SufAdd('heden heid ingen ing lijk en e s ');
      End;
  End;
End;

{ --- listes integrees des mots indices d'Edmundson (UTF-8) --- }

Procedure BonusData(L : LongInt);
Begin
  Case L Of
    0 :
      Begin
        CueAdd('important significant essential main key major primary central ');
        CueAdd('conclusion conclude concluded summary summarize therefore thus finally ');
        CueAdd('overall result results show shows shown demonstrate demonstrates first ');
        CueAdd('best greatest especially ');
      End;
    1 :
      Begin
        CueAdd('important importante importants importantes essentiel essentielle ');
        CueAdd('essentiels principal principale principaux conclusion conclure r'#195#169'sum'#195#169' ');
        CueAdd('r'#195#169'sumer ainsi donc finalement enfin surtout montre montrent r'#195#169'sultat ');
        CueAdd('r'#195#169'sultats majeur majeure premier premi'#195#168're meilleur notamment ');
      End;
    2 :
      Begin
        CueAdd('wichtig wichtige wichtigsten wesentlich haupts'#195#164'chlich zusammenfassend ');
        CueAdd('schlie'#195#159'lich ergebnis ergebnisse daher deshalb insbesondere erste beste ');
        CueAdd('zeigt zeigen ');
      End;
    3 :
      Begin
        CueAdd('importante importantes esencial principal principales conclusi'#195#179'n ');
        CueAdd('resumen finalmente resultado resultados demuestra muestra primero mejor ');
        CueAdd('especialmente ');
      End;
    4 :
      Begin
        CueAdd('importante importanti essenziale principale principali conclusione ');
        CueAdd('riassunto quindi infine risultato risultati dimostra mostra primo ');
        CueAdd('migliore soprattutto ');
      End;
    5 :
      Begin
        CueAdd('importante importantes essencial principal principais conclus'#195#163'o resumo ');
        CueAdd('portanto finalmente resultado resultados demonstra mostra primeiro ');
        CueAdd('melhor especialmente ');
      End;
    6 :
      Begin
        CueAdd('belangrijk belangrijke essentieel voornaamste conclusie samenvatting ');
        CueAdd('daarom dus ten slotte resultaat resultaten toont eerste beste vooral ');
      End;
    7 :
      Begin
        CueAdd('d'#197#175'le'#197#190'it'#195#189' d'#197#175'le'#197#190'it'#195#169' hlavn'#195#173' z'#195#161'v'#196#155'r shrnut'#195#173' proto v'#195#189'sledek ');
        CueAdd('v'#195#189'sledky p'#197#153'edev'#197#161#195#173'm ');
      End;
    8 :
      Begin
        CueAdd('d'#195#180'le'#197#190'it'#195#189' d'#195#180'le'#197#190'it'#195#169' hlavn'#195#189' z'#195#161'ver zhrnutie preto v'#195#189'sledok ');
        CueAdd('v'#195#189'sledky predov'#197#161'etk'#195#189'm ');
      End;
  End;
End;

Procedure StigmaData(L : LongInt);
Begin
  Case L Of
    0 :
      Begin
        CueAdd('example instance perhaps maybe probably possibly hardly unlikely ');
        CueAdd('sometimes rarely anecdote incidentally ');
      End;
    1 :
      Begin
        CueAdd('exemple peut-'#195#170'tre probablement parfois rarement '#195#169'ventuellement ');
        CueAdd('anecdote incidemment ');
      End;
    2 :
      Begin
        CueAdd('beispiel vielleicht wahrscheinlich manchmal selten m'#195#182'glicherweise ');
      End;
    3 :
      Begin
        CueAdd('ejemplo quiz'#195#161's probablemente posiblemente raramente an'#195#169'cdota ');
      End;
    4 :
      Begin
        CueAdd('esempio forse probabilmente talvolta raramente aneddoto ');
      End;
    5 :
      Begin
        CueAdd('exemplo talvez provavelmente possivelmente raramente anedota ');
      End;
    6 :
      Begin
        CueAdd('voorbeeld misschien waarschijnlijk soms zelden mogelijk ');
      End;
    7 :
      Begin
        CueAdd('p'#197#153#195#173'klad mo'#197#190'n'#195#161' pravd'#196#155'podobn'#196#155' n'#196#155'kdy ');
      End;
    8 :
      Begin
        CueAdd('pr'#195#173'klad mo'#197#190'no pravdepodobne niekedy ');
      End;
  End;
End;

{ charge les mots vides des 9 langues et leurs suffixes }
Procedure EngineInit;
Var L, I : LongInt;
Begin
  BufInit(SwPool); LInit(SwOff); LInit(SwLen);
  GetMem(SwHash, (NLang + 1) * StopHashSize * 4);
  For I := 0 To (NLang + 1) * StopHashSize - 1 Do SwHash^[I] := -1;
  SfN := 0;
  For L := 0 To NLang Do
  Begin
    SfFirst[L] := 0; SfCount[L] := 0;
  End;
  For L := 0 To NLang - 1 Do
  Begin
    CurL := L;
    StopWordData(L);
    SfFirst[L] := SfN;
    SuffixData(L);
  End;
  For I := 0 To 2 Do
  Begin
    BufInit(LwB[I]); LwN[I] := 0;
  End;
  BufInit(DcPool); LInit(DcOff); LInit(DcLen);
  GetMem(DcHash, HashSize * 4);
  DictN := 0;
  LInit(CT); LInit(CTP); LInit(WIds); LInit(TIds); LInit(SpI); LInit(ETo); LInit(OutA);
  Sn := Nil; NS := 0; SnCap := 0;
  SpC := Nil; SpCap := 0;
  Ratings := Nil; RatN := 0;
  Chosen := Nil; ChCap := 0; NChosen := 0;
  ERow := Nil; ERowN := 0; EW := Nil; EWCap := 0;
  ALang := 0; StopFromFile := False;
End;

{ fichier de mots (un par ligne, ou separes par des espaces, des virgules
  ou des points-virgules), en minuscules, dans la liste K (0 a 2) ou dans
  les mots vides (K = 3) ; False si le fichier est illisible }
Function LoadWordFile(K : LongInt; Name : String) : Boolean;
Var P : PUBytes; N, I, U : LongInt; W, Enc : String;
Begin
  LoadWordFile := False;
  P := ReadWhole(Name, N);
  If P = Nil Then Exit;
  Enc := DecodeBytes(P, N);
  FreeMem(P, N + 4);
  W := '';
  For I := 0 To OutA.N Do
  Begin
    If I < OutA.N Then U := LowerCp(OutA.P^[I]) Else U := 32;
    If (U = 32) Or (U = 9) Or (U = 10) Or (U = 13) Or (U = Ord(',')) Or (U = Ord(';')) Then
    Begin
      If W <> '' Then
      Begin
        If K = 3 Then SwAddWord(LangCustom, W) Else LwAdd(K, W);
      End;
      W := '';
    End
    Else If Length(W) < 250 Then PutUtf8(W, U);
  End;
  LoadWordFile := True;
End;

{ ------------------------------------------------------------------ }
{ Radicaux : Porter pour l'anglais, radical simplifie pour le reste   }
{ ------------------------------------------------------------------ }

Var
  PB : String;
  PK, PJ : LongInt;

Function PCons(I : LongInt) : Boolean;
Var R : Boolean;
Begin
  Case PB[I] Of
    'a', 'e', 'i', 'o', 'u' : R := False;
    'y' : If I = 1 Then R := True Else R := Not PCons(I - 1);
  Else
    R := True;
  End;
  PCons := R;
End;

Function PM : LongInt;
Var N, I : LongInt;
Begin
  N := 0;
  I := 1;
  PM := 0;
  While True Do
  Begin
    If I > PJ Then Begin PM := N; Exit; End;
    If Not PCons(I) Then Break;
    Inc(I);
  End;
  Inc(I);
  While True Do
  Begin
    While True Do
    Begin
      If I > PJ Then Begin PM := N; Exit; End;
      If PCons(I) Then Break;
      Inc(I);
    End;
    Inc(I);
    Inc(N);
    While True Do
    Begin
      If I > PJ Then Begin PM := N; Exit; End;
      If Not PCons(I) Then Break;
      Inc(I);
    End;
    Inc(I);
  End;
End;

Function PVowelInStem : Boolean;
Var I : LongInt;
Begin
  PVowelInStem := False;
  For I := 1 To PJ Do
    If Not PCons(I) Then
    Begin
      PVowelInStem := True;
      Exit;
    End;
End;

Function PDoubleC(I : LongInt) : Boolean;
Begin
  PDoubleC := False;
  If I < 2 Then Exit;
  If PB[I] <> PB[I - 1] Then Exit;
  PDoubleC := PCons(I);
End;

Function PCvc(I : LongInt) : Boolean;
Begin
  PCvc := False;
  If (I < 3) Or (Not PCons(I)) Or PCons(I - 1) Or (Not PCons(I - 2)) Then Exit;
  If PB[I] In ['w', 'x', 'y'] Then Exit;
  PCvc := True;
End;

Function PEnds(Const S : String) : Boolean;
Var L : LongInt;
Begin
  PEnds := False;
  L := Length(S);
  If L > PK Then Exit;
  If Copy(PB, PK - L + 1, L) <> S Then Exit;
  PJ := PK - L;
  PEnds := True;
End;

Procedure PSetTo(Const S : String);
Begin
  PB := Copy(PB, 1, PJ) + S;
  PK := PJ + Length(S);
End;

Procedure PR(Const S : String);
Begin
  If PM > 0 Then PSetTo(S);
End;

Procedure PStep1ab;
Begin
  If PB[PK] = 's' Then
  Begin
    If PEnds('sses') Then Dec(PK, 2)
    Else If PEnds('ies') Then PSetTo('i')
    Else If (PK > 1) And (PB[PK - 1] <> 's') Then Dec(PK);
  End;
  If PEnds('eed') Then
  Begin
    If PM > 0 Then Dec(PK);
  End
  Else If (PEnds('ed') Or PEnds('ing')) And PVowelInStem Then
  Begin
    PK := PJ;
    If PEnds('at') Then PSetTo('ate')
    Else If PEnds('bl') Then PSetTo('ble')
    Else If PEnds('iz') Then PSetTo('ize')
    Else If PDoubleC(PK) Then
    Begin
      Dec(PK);
      If PB[PK] In ['l', 's', 'z'] Then Inc(PK);
    End
    Else
    Begin
      PJ := PK;
      If (PM = 1) And PCvc(PK) Then PSetTo('e');
    End;
  End;
End;

Procedure PStep1c;
Begin
  If PEnds('y') And PVowelInStem Then PB[PK] := 'i';
End;

Procedure PStep2;
Begin
  If PK < 2 Then Exit;
  Case PB[PK - 1] Of
    'a' :
      If PEnds('ational') Then PR('ate')
      Else If PEnds('tional') Then PR('tion');
    'c' :
      If PEnds('enci') Then PR('ence')
      Else If PEnds('anci') Then PR('ance');
    'e' :
      If PEnds('izer') Then PR('ize');
    'l' :
      If PEnds('bli') Then PR('ble')
      Else If PEnds('alli') Then PR('al')
      Else If PEnds('entli') Then PR('ent')
      Else If PEnds('eli') Then PR('e')
      Else If PEnds('ousli') Then PR('ous');
    'o' :
      If PEnds('ization') Then PR('ize')
      Else If PEnds('ation') Then PR('ate')
      Else If PEnds('ator') Then PR('ate');
    's' :
      If PEnds('alism') Then PR('al')
      Else If PEnds('iveness') Then PR('ive')
      Else If PEnds('fulness') Then PR('ful')
      Else If PEnds('ousness') Then PR('ous');
    't' :
      If PEnds('aliti') Then PR('al')
      Else If PEnds('iviti') Then PR('ive')
      Else If PEnds('biliti') Then PR('ble');
    'g' :
      If PEnds('logi') Then PR('log');
  End;
End;

Procedure PStep3;
Begin
  Case PB[PK] Of
    'e' :
      If PEnds('icate') Then PR('ic')
      Else If PEnds('ative') Then PR('')
      Else If PEnds('alize') Then PR('al');
    'i' :
      If PEnds('iciti') Then PR('ic');
    'l' :
      If PEnds('ical') Then PR('ic')
      Else If PEnds('ful') Then PR('');
    's' :
      If PEnds('ness') Then PR('');
  End;
End;

Procedure PStep4;
Var Hit : Boolean;
Begin
  If PK < 2 Then Exit;
  Hit := False;
  Case PB[PK - 1] Of
    'a' : Hit := PEnds('al');
    'c' : Hit := PEnds('ance') Or PEnds('ence');
    'e' : Hit := PEnds('er');
    'i' : Hit := PEnds('ic');
    'l' : Hit := PEnds('able') Or PEnds('ible');
    'n' : Hit := PEnds('ant') Or PEnds('ement') Or PEnds('ment') Or PEnds('ent');
    'o' :
      Begin
        If PEnds('ion') And (PJ >= 1) And (PB[PJ] In ['s', 't']) Then Hit := True
        Else Hit := PEnds('ou');
      End;
    's' : Hit := PEnds('ism');
    't' : Hit := PEnds('ate') Or PEnds('iti');
    'u' : Hit := PEnds('ous');
    'v' : Hit := PEnds('ive');
    'z' : Hit := PEnds('ize');
  End;
  If Hit And (PM > 1) Then PK := PJ;
End;

Procedure PStep5;
Var A : LongInt;
Begin
  PJ := PK;
  If PB[PK] = 'e' Then
  Begin
    A := PM;
    If (A > 1) Or ((A = 1) And (Not PCvc(PK - 1))) Then Dec(PK);
  End;
  If (PB[PK] = 'l') And PDoubleC(PK) Then
  Begin
    PJ := PK;
    If PM > 1 Then Dec(PK);
  End;
End;

Function PorterStem(Const W : String) : String;
Var I : LongInt;
Begin
  PorterStem := W;
  If Length(W) <= 2 Then Exit;
  For I := 1 To Length(W) Do
    If Not (W[I] In ['a'..'z']) Then Exit;
  PB := W;
  PK := Length(W);
  PJ := PK;
  PStep1ab;
  If PK > 0 Then
  Begin
    PStep1c;
    PStep2;
    PStep3;
    PStep4;
    PStep5;
  End;
  PorterStem := Copy(PB, 1, PK);
End;

{ nombre de caracteres (UTF-8) }
Function CharCount(Const S : String) : LongInt;
Var K, R : LongInt;
Begin
  R := 0;
  For K := 1 To Length(S) Do
    If (Ord(S[K]) And $C0) <> $80 Then Inc(R);
  CharCount := R;
End;

{ radical simplifie : retire le plus long suffixe connu de la langue }
Function LightStem(Const W : String) : String;
Var I, Best, L : LongInt;
Begin
  Best := 0;
  If ALang < NLang Then
    For I := SfFirst[ALang] To SfFirst[ALang] + SfCount[ALang] - 1 Do
    Begin
      L := Length(SfW[I]);
      If (L > Best) And (L < Length(W)) Then
        If Copy(W, Length(W) - L + 1, L) = SfW[I] Then
          If CharCount(Copy(W, 1, Length(W) - L)) >= 3 Then Best := L;
    End;
  If Best > 0 Then LightStem := Copy(W, 1, Length(W) - Best) Else LightStem := W;
End;

Function StemOf(Const W : String) : String;
Begin
  If ALang = 0 Then StemOf := PorterStem(W) Else StemOf := LightStem(W);
End;

{ --- dictionnaire des radicaux --- }

Function DictIndex(Const W : String) : LongInt;
Var H, K : LongInt;
Begin
  H := HashOf(W, HashSize);
  While DcHash^[H] >= 0 Do
  Begin
    K := DcHash^[H];
    If PoolEq(DcPool, DcOff.P^[K], DcLen.P^[K], W) Then
    Begin
      DictIndex := K;
      Exit;
    End;
    Inc(H);
    If H >= HashSize Then H := 0;
  End;
  LAdd(DcOff, DcPool.Len);
  LAdd(DcLen, Length(W));
  BufAdd(DcPool, W);
  DcHash^[H] := DictN;
  DictIndex := DictN;
  Inc(DictN);
End;

Function DictStr(K : LongInt) : String;
Begin
  DictStr := PoolStr(DcPool, DcOff.P^[K], DcLen.P^[K]);
End;

{ ------------------------------------------------------------------ }
{ Decoupage en paragraphes, phrases et mots                           }
{ ------------------------------------------------------------------ }

Function IsAbbreviation(Const Tok : String) : Boolean;
Var S : String;
Begin
  IsAbbreviation := False;
  If Tok = '' Then Exit;
  S := ' ' + Tok + ' ';
  IsAbbreviation := (Pos(S, Abbr1) > 0) Or (Pos(S, Abbr2) > 0) Or (Pos(S, Abbr3) > 0);
End;

Var
  PrBase, PrLen : LongInt;    { paragraphe en cours dans CT }

{ caractere I (1 a PrLen) du paragraphe }
Function PCh(I : LongInt) : LongInt;
Begin
  PCh := CT.P^[PrBase + I - 1];
End;

{ la position I (un point, ? ! ou points de suspension) termine-t-elle une
  phrase ? (EndsSentenceAt de SUMY.PAS, sur des points de code) }
Function EndsSentenceAt(I : LongInt; Var Next : LongInt) : Boolean;
Var J, A, B, C, K, Bytes : LongInt; Tok : String; Dotted : Boolean;
Begin
  EndsSentenceAt := False;
  J := I;
  { terminateurs et fermetures successifs }
  While J < PrLen Do
  Begin
    C := PCh(J + 1);
    If (C = Ord('.')) Or (C = Ord('!')) Or (C = Ord('?')) Or (C = Ord('"')) Or (C = Ord('''')) Or
       (C = Ord(')')) Or (C = Ord(']')) Then Inc(J)
    Else Break;
  End;
  While (J < PrLen) And ((PCh(J + 1) = $2019) Or (PCh(J + 1) = $201D) Or (PCh(J + 1) = $2026)) Do Inc(J);
  While (J < PrLen) And (PCh(J + 1) = $BB) Do Inc(J);
  Next := J + 1;
  If J >= PrLen Then
  Begin
    EndsSentenceAt := True;
    Exit;
  End;
  If PCh(J + 1) <> 32 Then Exit;
  { mot suivant }
  A := J + 1;
  While (A <= PrLen) And (PCh(A) = 32) Do Inc(A);
  If A > PrLen Then
  Begin
    EndsSentenceAt := True;
    Exit;
  End;
  C := PCh(A);
  If Not (IsUpperCp(C) Or ((C >= Ord('0')) And (C <= Ord('9'))) Or (C = Ord('"')) Or (C = Ord('(')) Or
          (C = Ord('[')) Or (C = Ord('''')) Or (C = $AB) Or (C = $201C) Or (C = $2018)) Then Exit;
  { abreviation avant le point ? }
  If PCh(I) = Ord('.') Then
  Begin
    B := I - 1;
    A := B;
    While (A >= 1) And (PCh(A) <> 32) And (PCh(A) <> Ord('(')) And (PCh(A) <> Ord('"')) Do Dec(A);
    Tok := '';
    Bytes := 0;
    For K := A + 1 To B Do
    Begin
      Bytes := Bytes + Utf8Len(PCh(K));
      If Length(Tok) < 250 Then PutUtf8(Tok, LowerCp(PCh(K)));
    End;
    Dotted := Pos('.', Tok) > 0;
    If IsAbbreviation(Tok) Then Exit;
    If Dotted And (Bytes <= 6) Then Exit;
    If (Bytes = 1) And IsUpperCp(PCh(A + 1)) Then Exit;
  End;
  EndsSentenceAt := True;
End;

Function SnRoom(N : LongInt) : Boolean;
Var NC : LongInt; Q : PSents;
Begin
  SnRoom := True;
  If N <= SnCap Then Exit;
  NC := SnCap * 2;
  If NC < 64 Then NC := 64;
  While NC < N Do NC := NC * 2;
  GetMem(Q, NC * SizeOf(TSent));
  If Q = Nil Then
  Begin
    MemFail := True;
    SnRoom := False;
    Exit;
  End;
  If NS > 0 Then Move(Sn^[0], Q^[0], NS * SizeOf(TSent));
  If Sn <> Nil Then FreeMem(Sn, SnCap * SizeOf(TSent));
  Sn := Q; SnCap := NC;
End;

{ phrase : caracteres St a St + Cnt - 1 du paragraphe (espaces retirees aux
  deux bouts ; ignoree si elle fait moins de deux octets en UTF-8) }
Procedure AddSentence(St, Cnt : LongInt);
Var A, B, K, Bytes : LongInt;
Begin
  A := PrBase + St - 1;
  B := A + Cnt;
  While (A < B) And (CT.P^[A] = 32) Do Inc(A);
  While (B > A) And (CT.P^[B - 1] = 32) Do Dec(B);
  Bytes := 0;
  For K := A To B - 1 Do Bytes := Bytes + Utf8Len(CT.P^[K]);
  If Bytes < 2 Then Exit;
  If NS >= MaxSent Then
  Begin
    SnTrunc := True;
    Exit;
  End;
  If Not SnRoom(NS + 1) Then Exit;
  Sn^[NS].A := A; Sn^[NS].B := B;
  Sn^[NS].DA := CTP.P^[A]; Sn^[NS].DB := CTP.P^[B - 1] + 1;
  Sn^[NS].Par := ParCount;
  Sn^[NS].W0 := 0; Sn^[NS].WN := 0; Sn^[NS].T0 := 0; Sn^[NS].TN := 0; Sn^[NS].S0 := 0; Sn^[NS].SN := 0;
  Inc(NS);
End;

Procedure SplitParagraph;
Var I, Start, Next, C : LongInt;
Begin
  Start := 1;
  I := 1;
  While I <= PrLen Do
  Begin
    C := PCh(I);
    If (C = Ord('.')) Or (C = Ord('!')) Or (C = Ord('?')) Or (C = $2026) Then
    Begin
      If EndsSentenceAt(I, Next) Then
      Begin
        AddSentence(Start, Next - Start);
        Start := Next;
        I := Next;
        Continue;
      End;
    End;
    Inc(I);
  End;
  If Start <= PrLen Then AddSentence(Start, PrLen - Start + 1);
End;

Var
  SdLast : Boolean;
  SdP0 : LongInt;

Procedure SdAdd(U, P : LongInt);
Begin
  If (U = 32) Or (U = 9) Or (U = 10) Or (U = 13) Then
  Begin
    If Not SdLast Then
    Begin
      LAdd(CT, 32); LAdd(CTP, P);
    End;
    SdLast := True;
  End
  Else
  Begin
    LAdd(CT, U); LAdd(CTP, P);
    SdLast := False;
  End;
End;

Procedure SdFlush;
Begin
  If (CT.N > SdP0) And (CT.P^[CT.N - 1] = 32) Then
  Begin
    Dec(CT.N); Dec(CTP.N);
  End;
  If CT.N > SdP0 Then
  Begin
    Inc(ParCount);
    PrBase := SdP0; PrLen := CT.N - SdP0;
    SplitParagraph;
  End;
  SdP0 := CT.N;
  SdLast := True;
End;

{ paragraphes : lignes non vides jointes par une espace, une ligne vide
  (espaces et tabulations seulement) les separe ; espaces compactees }
Procedure SplitDocument;
Var LS, LE, K, U : LongInt; Blank : Boolean;
Begin
  CT.N := 0; CTP.N := 0; NS := 0; ParCount := 0; SnTrunc := False;
  SdP0 := 0; SdLast := True;
  LE := -1;
  Repeat
    LS := LE + 1;
    LE := LS;
    While (LE < DocLen) And (DocT^[LE] <> 13) Do Inc(LE);
    Blank := True;
    For K := LS To LE - 1 Do
    Begin
      U := DocT^[K];
      If Not ((U = 32) Or (U = 9) Or (U = 10)) Then
      Begin
        Blank := False;
        Break;
      End;
    End;
    If Blank Then SdFlush
    Else
    Begin
      SdAdd(32, LS);
      For K := LS To LE - 1 Do SdAdd(DocT^[K], K);
    End;
  Until LE >= DocLen;
  SdFlush;
End;

{ mots de la phrase K : radicaux (-1 pour les mots vides) }
Var
  AzW : String;

Procedure AzPush;
Var Id : LongInt;
Begin
  If AzW = '' Then Exit;
  If IsStop(AzW) Then LAdd(WIds, -1)
  Else
  Begin
    Id := DictIndex(StemOf(AzW));
    LAdd(WIds, Id);
    LAdd(TIds, Id);
  End;
  AzW := '';
End;

Procedure Analyze(K : LongInt);
Var I, U : LongInt;
Begin
  Sn^[K].W0 := WIds.N; Sn^[K].T0 := TIds.N;
  AzW := '';
  For I := Sn^[K].A To Sn^[K].B - 1 Do
  Begin
    U := LowerCp(CT.P^[I]);
    If ((U >= Ord('a')) And (U <= Ord('z'))) Or ((U >= Ord('0')) And (U <= Ord('9'))) Then
    Begin
      If Length(AzW) < 250 Then AzW := AzW + Chr(U);
    End
    Else If ((U >= $80) And (U <= $BF)) Or ((U >= $2000) And (U <= $2FFF)) Then AzPush
    Else If U >= $80 Then
    Begin
      If Length(AzW) < 250 Then PutUtf8(AzW, U);
    End
    Else AzPush;
  End;
  AzPush;
  Sn^[K].WN := WIds.N - Sn^[K].W0;
  Sn^[K].TN := TIds.N - Sn^[K].T0;
End;

{ langue du document : celle dont on reconnait le plus de mots vides }
Function DetectLang : LongInt;
Var I, U, L, Best, NW : LongInt; Cnt : Array[0..NLang - 1] Of LongInt; W : String;

  Procedure Tally;
  Var K : LongInt;
  Begin
    If W = '' Then Exit;
    Inc(NW);
    For K := 0 To NLang - 1 Do
      If IsStopL(K, W) Then Inc(Cnt[K]);
    W := '';
  End;

Begin
  For L := 0 To NLang - 1 Do Cnt[L] := 0;
  W := ''; NW := 0;
  I := 0;
  While (I < DocLen) And (NW < 5000) Do
  Begin
    U := LowerCp(DocT^[I]);
    If ((U >= Ord('a')) And (U <= Ord('z'))) Or ((U >= Ord('0')) And (U <= Ord('9'))) Then
    Begin
      If Length(W) < 250 Then W := W + Chr(U);
    End
    Else If ((U >= $80) And (U <= $BF)) Or ((U >= $2000) And (U <= $2FFF)) Then Tally
    Else If U >= $80 Then
    Begin
      If Length(W) < 250 Then PutUtf8(W, U);
    End
    Else Tally;
    Inc(I);
  End;
  Tally;
  Best := 0;
  For L := 1 To NLang - 1 Do
    If Cnt[L] > Cnt[Best] Then Best := L;
  DetectLang := Best;
End;

{ ------------------------------------------------------------------ }
{ Outils : vecteurs creux, liens, PageRank                            }
{ ------------------------------------------------------------------ }

{ vecteur creux de chaque phrase : termes tries et leurs frequences }
Function BuildSparse : Boolean;
Var K, I, J, N, T, Base : LongInt; A : PULongs; ACap : LongInt;
Begin
  BuildSparse := False;
  SpI.N := 0;
  If TIds.N + 1 > SpCap Then
  Begin
    FreeD(SpC, SpCap);
    SpCap := TIds.N + 1;
    SpC := NewD(SpCap);
    If SpC = Nil Then
    Begin
      SpCap := 0;
      Exit;
    End;
  End;
  If Not LRoom(SpI, TIds.N + 1) Then Exit;
  ACap := 64;
  A := NewL(ACap);
  For K := 0 To NS - 1 Do
  Begin
    N := Sn^[K].TN;
    If N > ACap Then
    Begin
      FreeL(A, ACap);
      ACap := N;
      A := NewL(ACap);
    End;
    Base := Sn^[K].T0;
    For I := 0 To N - 1 Do A^[I] := TIds.P^[Base + I];
    { tri par insertion (les phrases sont courtes) }
    For I := 1 To N - 1 Do
    Begin
      T := A^[I];
      J := I - 1;
      While (J >= 0) And (A^[J] > T) Do
      Begin
        A^[J + 1] := A^[J];
        Dec(J);
      End;
      A^[J + 1] := T;
    End;
    Sn^[K].S0 := SpI.N;
    I := 0;
    While I < N Do
    Begin
      J := I;
      While (J < N) And (A^[J] = A^[I]) Do Inc(J);
      SpI.P^[SpI.N] := A^[I];
      SpC^[SpI.N] := J - I;
      Inc(SpI.N);
      I := J;
    End;
    Sn^[K].SN := SpI.N - Sn^[K].S0;
  End;
  FreeL(A, ACap);
  BuildSparse := True;
End;

Procedure EClear(N : LongInt);
Begin
  If ERow <> Nil Then FreeL(ERow, ERowN);
  ERowN := N + 1;
  ERow := NewL(ERowN);
  ETo.N := 0;
End;

Procedure EAdd(J : LongInt; W : Double);
Var NC, I : LongInt; Q : PDoubles;
Begin
  If ETo.N >= EWCap Then
  Begin
    NC := EWCap * 2;
    If NC < 1024 Then NC := 1024;
    Q := NewD(NC);
    If Q = Nil Then Exit;
    For I := 0 To ETo.N - 1 Do Q^[I] := EW^[I];
    FreeD(EW, EWCap);
    EW := Q; EWCap := NC;
  End;
  LAdd(ETo, J);
  If ETo.N > 0 Then EW^[ETo.N - 1] := W;
End;

{ distribution stationnaire (PageRank) des liens ERow / ETo / EW }
Function PageRank(N : LongInt) : PDoubles;
Var P, Q, Deg : PDoubles; I, J, E, Iter : LongInt; Sum, Diff, D : Double;
Begin
  P := NewD(N); Q := NewD(N); Deg := NewD(N);
  PageRank := P;
  If (P = Nil) Or (Q = Nil) Or (Deg = Nil) Then Exit;
  For I := 0 To N - 1 Do
  Begin
    Sum := 0;
    For E := ERow^[I] To ERow^[I + 1] - 1 Do Sum := Sum + EW^[E];
    Deg^[I] := Sum;
    P^[I] := 1.0 / N;
  End;
  D := 0.85;
  For Iter := 1 To 200 Do
  Begin
    For I := 0 To N - 1 Do Q^[I] := (1.0 - D) / N;
    For I := 0 To N - 1 Do
      If Deg^[I] > 0 Then
      Begin
        For E := ERow^[I] To ERow^[I + 1] - 1 Do
        Begin
          J := ETo.P^[E];
          Q^[J] := Q^[J] + D * P^[I] * EW^[E] / Deg^[I];
        End;
      End
      Else
        For J := 0 To N - 1 Do Q^[J] := Q^[J] + D * P^[I] / N;
    Diff := 0;
    For I := 0 To N - 1 Do Diff := Diff + Abs(Q^[I] - P^[I]);
    For I := 0 To N - 1 Do P^[I] := Q^[I];
    If Diff < 0.00001 Then Break;
  End;
  FreeD(Q, N); FreeD(Deg, N);
End;

{ ------------------------------------------------------------------ }
{ Algorithmes : chacun remplit Ratings (grand = meilleur)              }
{ ------------------------------------------------------------------ }

Function TermFrequencies : PULongs;
Var Tf : PULongs; I, J : LongInt;
Begin
  Tf := NewL(DictN);
  If Tf <> Nil Then
    For I := 0 To NS - 1 Do
      For J := 0 To Sn^[I].TN - 1 Do
        Inc(Tf^[TIds.P^[Sn^[I].T0 + J]]);
  TermFrequencies := Tf;
End;

Procedure RankLuhn;
Var Tf : PULongs; I, J, Last, First, Cnt, Gap, Id : LongInt; Best, Score : Double;
Begin
  Tf := TermFrequencies;
  If Tf = Nil Then Exit;
  Gap := 4;
  For I := 0 To NS - 1 Do
  Begin
    Best := 0;
    First := -1;
    Last := -1;
    Cnt := 0;
    For J := 0 To Sn^[I].WN - 1 Do
    Begin
      Id := WIds.P^[Sn^[I].W0 + J];
      If (Id >= 0) And (Tf^[Id] > 1) Then
      Begin
        If (First >= 0) And (J - Last - 1 > Gap) Then
        Begin
          Score := Cnt * Cnt / (Last - First + 1);
          If Score > Best Then Best := Score;
          First := -1;
          Cnt := 0;
        End;
        If First < 0 Then First := J;
        Last := J;
        Inc(Cnt);
      End;
    End;
    If First >= 0 Then
    Begin
      Score := Cnt * Cnt / (Last - First + 1);
      If Score > Best Then Best := Score;
    End;
    Ratings^[I] := Best;
  End;
  FreeL(Tf, DictN);
End;

Var
  LxIdf, LxNorm : PDoubles;

{ produit scalaire tf-idf des phrases I < J }
Function LexDot(I, J : LongInt) : Double;
Var A, B, EA, EB : LongInt; Dot : Double;
Begin
  A := Sn^[I].S0; EA := A + Sn^[I].SN;
  B := Sn^[J].S0; EB := B + Sn^[J].SN;
  Dot := 0;
  While (A < EA) And (B < EB) Do
  Begin
    If SpI.P^[A] = SpI.P^[B] Then
    Begin
      Dot := Dot + SpC^[A] * SpC^[B] * Sqr(LxIdf^[SpI.P^[A]]);
      Inc(A);
      Inc(B);
    End
    Else If SpI.P^[A] < SpI.P^[B] Then Inc(A)
    Else Inc(B);
  End;
  LexDot := Dot;
End;

Procedure RankLexRank;
Var Df : PULongs; I, J, K, A, B : LongInt; Dot : Double; P : PDoubles;
Begin
  If NS = 0 Then Exit;
  If Not BuildSparse Then Exit;
  Df := NewL(DictN);
  LxIdf := NewD(DictN);
  LxNorm := NewD(NS);
  If (Df = Nil) Or (LxIdf = Nil) Or (LxNorm = Nil) Then Exit;
  For I := 0 To NS - 1 Do
    For K := Sn^[I].S0 To Sn^[I].S0 + Sn^[I].SN - 1 Do Inc(Df^[SpI.P^[K]]);
  For I := 0 To DictN - 1 Do
    LxIdf^[I] := Ln(NS / (1 + Df^[I]));
  For I := 0 To NS - 1 Do
  Begin
    Dot := 0;
    For K := Sn^[I].S0 To Sn^[I].S0 + Sn^[I].SN - 1 Do
      Dot := Dot + Sqr(SpC^[K] * LxIdf^[SpI.P^[K]]);
    LxNorm^[I] := Sqrt(Dot);
  End;
  EClear(NS);
  For I := 0 To NS - 1 Do
  Begin
    ERow^[I] := ETo.N;
    For J := 0 To NS - 1 Do
      If J = I Then EAdd(J, 1.0)
      Else If (LxNorm^[I] <> 0) And (LxNorm^[J] <> 0) Then
      Begin
        A := MinI(I, J); B := MaxI(I, J);
        Dot := LexDot(A, B);
        If Dot / (LxNorm^[A] * LxNorm^[B]) > 0.1 Then EAdd(J, 1.0);
      End;
  End;
  ERow^[NS] := ETo.N;
  P := PageRank(NS);
  If P <> Nil Then
  Begin
    For I := 0 To NS - 1 Do Ratings^[I] := P^[I];
    FreeD(P, NS);
  End;
  FreeL(Df, DictN); FreeD(LxIdf, DictN); FreeD(LxNorm, NS);
End;

{ mots en commun des phrases I et J }
Function CommonTerms(I, J : LongInt) : LongInt;
Var A, B, EA, EB, C : LongInt;
Begin
  A := Sn^[I].S0; EA := A + Sn^[I].SN;
  B := Sn^[J].S0; EB := B + Sn^[J].SN;
  C := 0;
  While (A < EA) And (B < EB) Do
  Begin
    If SpI.P^[A] = SpI.P^[B] Then
    Begin
      Inc(C);
      Inc(A);
      Inc(B);
    End
    Else If SpI.P^[A] < SpI.P^[B] Then Inc(A)
    Else Inc(B);
  End;
  CommonTerms := C;
End;

{ poids de TextRank et de la reduction entre les phrases I < J (0 : aucun) }
Function OverlapW(I, J : LongInt) : Double;
Var C : LongInt; Norm : Double;
Begin
  OverlapW := 0;
  If (Sn^[I].SN < 1) Or (Sn^[J].SN < 1) Then Exit;
  C := CommonTerms(I, J);
  If C = 0 Then Exit;
  Norm := Ln(Sn^[I].SN) + Ln(Sn^[J].SN);
  If Norm <= 0 Then Exit;
  OverlapW := C / Norm;
End;

Procedure RankTextRank;
Var I, J : LongInt; W : Double; P : PDoubles;
Begin
  If NS = 0 Then Exit;
  If Not BuildSparse Then Exit;
  EClear(NS);
  For I := 0 To NS - 1 Do
  Begin
    ERow^[I] := ETo.N;
    For J := 0 To NS - 1 Do
      If J <> I Then
      Begin
        W := OverlapW(MinI(I, J), MaxI(I, J));
        If W > 0 Then EAdd(J, W);
      End;
  End;
  ERow^[NS] := ETo.N;
  P := PageRank(NS);
  If P <> Nil Then
  Begin
    For I := 0 To NS - 1 Do Ratings^[I] := P^[I];
    FreeD(P, NS);
  End;
End;

Procedure RankReduction;
Var I, J : LongInt; W : Double;
Begin
  If NS = 0 Then Exit;
  If Not BuildSparse Then Exit;
  For I := 0 To NS - 1 Do Ratings^[I] := 0;
  For I := 0 To NS - 1 Do
    For J := I + 1 To NS - 1 Do
    Begin
      W := OverlapW(I, J);
      If W = 0 Then Continue;
      Ratings^[I] := Ratings^[I] + W;
      Ratings^[J] := Ratings^[J] + W;
    End;
End;

{ LSA (Steinberger-Jezek) : avec toutes les dimensions, la note de la
  phrase est la norme de sa colonne (frequences normalisees 0,4 + 0,6 tf) }
Procedure RankLsa;
Var I, K : LongInt; MaxC, Sum, Ntf : Double;
Begin
  If Not BuildSparse Then Exit;
  For I := 0 To NS - 1 Do
  Begin
    MaxC := 0;
    For K := Sn^[I].S0 To Sn^[I].S0 + Sn^[I].SN - 1 Do
      If SpC^[K] > MaxC Then MaxC := SpC^[K];
    Sum := 0;
    For K := Sn^[I].S0 To Sn^[I].S0 + Sn^[I].SN - 1 Do
    Begin
      Ntf := 0.4 + 0.6 * (SpC^[K] / MaxC);
      Sum := Sum + Ntf * Ntf;
    End;
    Ratings^[I] := Sqrt(Sum);
  End;
End;

{ selection gloutonne : la note est l'ordre de choix (inverse) }
Procedure RankSumBasic(Count : LongInt);
Var Freq : PDoubles; Used : PUBytes; Total, Best, Avg : Double; I, J, Pick, Round1, Id : LongInt;
Begin
  Freq := NewD(DictN);
  If Freq = Nil Then Exit;
  GetMem(Used, NS + 1);
  Total := 0;
  For I := 0 To NS - 1 Do
  Begin
    Used^[I] := 0;
    Ratings^[I] := 0;
    For J := 0 To Sn^[I].TN - 1 Do
    Begin
      Id := TIds.P^[Sn^[I].T0 + J];
      Freq^[Id] := Freq^[Id] + 1;
      Total := Total + 1;
    End;
  End;
  If Total > 0 Then
  Begin
    For I := 0 To DictN - 1 Do Freq^[I] := Freq^[I] / Total;
    For Round1 := 1 To Count Do
    Begin
      Pick := -1;
      Best := -1;
      For I := 0 To NS - 1 Do
        If Used^[I] = 0 Then
        Begin
          Avg := 0;
          If Sn^[I].TN > 0 Then
          Begin
            For J := 0 To Sn^[I].TN - 1 Do Avg := Avg + Freq^[TIds.P^[Sn^[I].T0 + J]];
            Avg := Avg / Sn^[I].TN;
          End;
          If Avg > Best Then
          Begin
            Best := Avg;
            Pick := I;
          End;
        End;
      If Pick < 0 Then Break;
      Used^[Pick] := 1;
      Ratings^[Pick] := Count - Round1 + 1;
      For J := 0 To Sn^[Pick].TN - 1 Do
      Begin
        Id := TIds.P^[Sn^[Pick].T0 + J];
        Freq^[Id] := Sqr(Freq^[Id]);
      End;
    End;
  End;
  FreeMem(Used, NS + 1);
  FreeD(Freq, DictN);
End;

Procedure RankKL(Count : LongInt);
Var Doc, Summ : PDoubles; Used : PUBytes; Total, SumTotal, Kl, P, Q, BestKl : Double;
    I, J, Pick, Round1, V, Id, TN : LongInt;
Begin
  Doc := NewD(DictN); Summ := NewD(DictN);
  If (Doc = Nil) Or (Summ = Nil) Then Exit;
  GetMem(Used, NS + 1);
  Total := 0;
  For I := 0 To NS - 1 Do
  Begin
    Used^[I] := 0;
    Ratings^[I] := 0;
    For J := 0 To Sn^[I].TN - 1 Do
    Begin
      Id := TIds.P^[Sn^[I].T0 + J];
      Doc^[Id] := Doc^[Id] + 1;
      Total := Total + 1;
    End;
  End;
  If Total > 0 Then
  Begin
    For I := 0 To DictN - 1 Do Doc^[I] := Doc^[I] / Total;
    SumTotal := 0;
    V := DictN;
    For Round1 := 1 To Count Do
    Begin
      Pick := -1;
      BestKl := 1E300;
      For I := 0 To NS - 1 Do
      Begin
        TN := Sn^[I].TN;
        If (Used^[I] = 0) And (TN > 0) Then
        Begin
          { ajoute temporairement la phrase au resume }
          For J := 0 To TN - 1 Do
          Begin
            Id := TIds.P^[Sn^[I].T0 + J];
            Summ^[Id] := Summ^[Id] + 1;
          End;
          Kl := 0;
          For J := 0 To DictN - 1 Do
            If Doc^[J] > 0 Then
            Begin
              P := Doc^[J];
              Q := (Summ^[J] + 0.01) / (SumTotal + TN + 0.01 * V);
              Kl := Kl + P * Ln(P / Q);
            End;
          For J := 0 To TN - 1 Do
          Begin
            Id := TIds.P^[Sn^[I].T0 + J];
            Summ^[Id] := Summ^[Id] - 1;
          End;
          If Kl < BestKl Then
          Begin
            BestKl := Kl;
            Pick := I;
          End;
        End;
      End;
      If Pick < 0 Then Break;
      Used^[Pick] := 1;
      Ratings^[Pick] := Count - Round1 + 1;
      For J := 0 To Sn^[Pick].TN - 1 Do
      Begin
        Id := TIds.P^[Sn^[Pick].T0 + J];
        Summ^[Id] := Summ^[Id] + 1;
      End;
      SumTotal := SumTotal + Sn^[Pick].TN;
    End;
  End;
  FreeMem(Used, NS + 1);
  FreeD(Doc, DictN); FreeD(Summ, DictN);
End;

Procedure RankRandom;
Var I : LongInt;
Begin
  Randomize;
  For I := 0 To NS - 1 Do Ratings^[I] := Random;
End;

{ Edmundson : mots indices (bonus / malus), mots cles et emplacement }
Procedure RankEdmundson;
Var Tf, Cnt : PULongs; Sig, NullHit : PUBytes; Cue, Key, Loc : Double;
    I, J, N, Limit, Id, Best, U : LongInt; W : String;

  Procedure CueWord;
  Begin
    If W = '' Then Exit;
    If LwHas(0, W) Then Cue := Cue + 1;
    If LwHas(1, W) Then Cue := Cue - 1;
    W := '';
  End;

Begin
  Tf := TermFrequencies;
  If Tf = Nil Then Exit;
  GetMem(Sig, DictN + 1); GetMem(NullHit, DictN + 1);
  Cnt := NewL(DictN);
  For I := 0 To DictN - 1 Do
  Begin
    Sig^[I] := 0;
    If LwN[2] > 0 Then NullHit^[I] := Ord(LwHas(2, DictStr(I))) Else NullHit^[I] := 0;
    Cnt^[I] := Tf^[I];
  End;
  { mots cles : les plus frequents hors mots nuls }
  Limit := DictN Div 10;
  If Limit < 5 Then Limit := 5;
  For N := 1 To Limit Do
  Begin
    Best := -1;
    For I := 0 To DictN - 1 Do
      If (Cnt^[I] > 1) And (Sig^[I] = 0) And (NullHit^[I] = 0) Then
        If (Best < 0) Or (Cnt^[I] > Cnt^[Best]) Then Best := I;
    If Best < 0 Then Break;
    Sig^[Best] := 1;
  End;
  For I := 0 To NS - 1 Do
  Begin
    { mots de la phrase (lettres, chiffres et tout caractere non ASCII) }
    Cue := 0;
    W := '';
    For J := Sn^[I].A To Sn^[I].B - 1 Do
    Begin
      U := LowerCp(CT.P^[J]);
      If ((U >= Ord('a')) And (U <= Ord('z'))) Or ((U >= Ord('0')) And (U <= Ord('9'))) Or (U >= $80) Then
      Begin
        If Length(W) < 250 Then PutUtf8(W, U);
      End
      Else CueWord;
    End;
    CueWord;
    Key := 0;
    For J := 0 To Sn^[I].TN - 1 Do
    Begin
      Id := TIds.P^[Sn^[I].T0 + J];
      If Sig^[Id] <> 0 Then Key := Key + 1;
    End;
    Loc := 0;
    If (I = 0) Or (I = NS - 1) Then Loc := 1;
    If (I > 0) And (Sn^[I].Par <> Sn^[I - 1].Par) Then Loc := Loc + 0.5;
    Ratings^[I] := Cue + Key + Loc;
  End;
  FreeMem(Sig, DictN + 1); FreeMem(NullHit, DictN + 1);
  FreeL(Cnt, DictN); FreeL(Tf, DictN);
End;

{ ------------------------------------------------------------------ }
{ Longueur du resume et choix des phrases                             }
{ ------------------------------------------------------------------ }

{ nombre de phrases voulu (Spec : '' = 20 %, N ou N%) ; -1 : invalide }
Function CountOfLength(Spec : String; Total : LongInt) : LongInt;
Var V, Code, R, K : LongInt; Pct : Double; S : String;
Begin
  S := '';
  For K := 1 To Length(Spec) Do
    If Spec[K] = ',' Then S := S + '.'
    Else If Spec[K] <> ' ' Then S := S + Spec[K];
  R := 0;
  If S = '' Then R := (Total * 20 + 99) Div 100
  Else If S[Length(S)] = '%' Then
  Begin
    Val(Copy(S, 1, Length(S) - 1), Pct, Code);
    If (Code <> 0) Or (Pct < 0) Or (Pct > 100000) Then
    Begin
      CountOfLength := -1;
      Exit;
    End;
    R := Round(Total * Pct / 100);
  End
  Else
  Begin
    Val(S, V, Code);
    If (Code <> 0) Or (V < 0) Then
    Begin
      CountOfLength := -1;
      Exit;
    End;
    R := V;
  End;
  If R > Total Then R := Total;
  If (R < 1) And (Total > 0) Then R := 1;
  CountOfLength := R;
End;

{ libere l'analyse precedente }
Procedure ResetAnalysis;
Var I : LongInt;
Begin
  For I := 0 To HashSize - 1 Do DcHash^[I] := -1;
  DictN := 0; DcPool.Len := 0; DcOff.N := 0; DcLen.N := 0;
  WIds.N := 0; TIds.N := 0; SpI.N := 0;
  NS := 0; NChosen := 0;
End;

Var
  CostLimitMs : LongInt;               { duree estimee permise (0 : aucune limite) }
  EstMs : LongInt;                     { duree estimee du dernier calcul (ms) }
  TooLong : Boolean;                   { calcul refuse : plus long que CostLimitMs }
  CueFile : Array[0..2] Of String;     { fichiers de mots d'Edmundson ('' : liste integree) }
  StopFile, LoadedStop : String;       { fichier de mots vides (/STOP) }

{ listes de mots pour la langue ALang ; False si un fichier est illisible }
Function PrepareLists(Algo : LongInt) : Boolean;
Var I, K : LongInt;
Begin
  PrepareLists := False;
  StopFromFile := False;
  If StopFile <> '' Then
  Begin
    If StopFile <> LoadedStop Then
    Begin
      For I := LangCustom * StopHashSize To (LangCustom + 1) * StopHashSize - 1 Do SwHash^[I] := -1;
      LoadedStop := '';
      If Not LoadWordFile(3, StopFile) Then
      Begin
        EngErr := 'Impossible de lire le fichier de mots vides ' + StopFile + '.';
        Exit;
      End;
      LoadedStop := StopFile;
    End;
    StopFromFile := True;
  End;
  If Algo = 1 Then
    For K := 0 To 2 Do
    Begin
      LwClear(K);
      If CueFile[K] <> '' Then
      Begin
        If Not LoadWordFile(K, CueFile[K]) Then
        Begin
          EngErr := 'Impossible de lire le fichier de mots ' + CueFile[K] + '.';
          Exit;
        End;
      End
      Else
      Begin
        LwTarget := K;
        If K = 0 Then BonusData(ALang) Else If K = 1 Then StigmaData(ALang);
      End;
    End;
  PrepareLists := True;
End;

{ duree estimee de l'algorithme (ms, dans QEMU) : kl est en
  Count x NS x DictN, text-rank et lex-rank en NS x NS }
Function EstimateMs(Algo, Count : LongInt) : LongInt;
Var E : Double;
Begin
  Case Algo Of
    6 : E := 1.0 * Count * NS * DictN / 1300;
    3, 4 : E := 1.0 * NS * NS / 300;
    7 : E := 1.0 * NS * NS / 600;
    5 : E := 1.0 * Count * TIds.N / 2000;
  Else
    E := TIds.N / 1000;
  End;
  If E > 1.0E9 Then E := 1.0E9;
  EstimateMs := Round(E) + 1;
End;

{ resume du document : Algo (0 a 8), Spec (longueur), LangSel (-1 :
  detection, sinon 0 a 8) ; False en cas d'erreur (EngErr) }
Function Summarize(Algo : LongInt; Spec : String; LangSel : LongInt) : Boolean;
Var I, J, Best, Count : LongInt;
Begin
  Summarize := False;
  EngErr := '';
  MemFail := False;
  ResetAnalysis;
  If LangSel < 0 Then ALang := DetectLang Else ALang := LangSel;
  If Not PrepareLists(Algo) Then Exit;
  SplitDocument;
  If NS > 0 Then
    For I := 0 To NS - 1 Do Analyze(I);
  Count := CountOfLength(Spec, NS);
  If Count < 0 Then
  Begin
    EngErr := 'Longueur non valide : ' + Spec;
    Exit;
  End;
  CountWanted := Count;
  EstMs := EstimateMs(Algo, Count);
  TooLong := (CostLimitMs > 0) And (EstMs > CostLimitMs);
  If TooLong Then
  Begin
    EngErr := 'Calcul trop long (environ ' + IStr((EstMs + 999) Div 1000) + ' s).';
    Exit;
  End;
  If ChCap < NS + 1 Then
  Begin
    If Chosen <> Nil Then FreeMem(Chosen, ChCap);
    ChCap := NS + 64;
    GetMem(Chosen, ChCap);
  End;
  For I := 0 To NS Do Chosen^[I] := 0;
  If NS = 0 Then
  Begin
    Summarize := True;
    Exit;
  End;
  If RatN < NS Then
  Begin
    FreeD(Ratings, RatN);
    RatN := NS + 64;
    Ratings := NewD(RatN);
  End;
  If Ratings = Nil Then
  Begin
    RatN := 0;
    EngErr := 'M'#130'moire insuffisante.';
    Exit;
  End;
  For I := 0 To NS - 1 Do Ratings^[I] := 0;
  Case Algo Of
    0 : RankLuhn;
    1 : RankEdmundson;
    2 : RankLsa;
    3 : RankTextRank;
    4 : RankLexRank;
    5 : RankSumBasic(Count);
    6 : RankKL(Count);
    7 : RankReduction;
  Else
    RankRandom;
  End;
  If MemFail Then
  Begin
    EngErr := 'M'#130'moire insuffisante pour ' + AlgoName[Algo] + ' (' + IStr(NS) + ' phrases).';
    Exit;
  End;
  { meilleures phrases : note decroissante, a note egale la plus ancienne }
  NChosen := 0;
  For J := 1 To Count Do
  Begin
    Best := -1;
    For I := 0 To NS - 1 Do
      If Chosen^[I] = 0 Then
        If (Best < 0) Or (Ratings^[I] > Ratings^[Best]) Then Best := I;
    If Best < 0 Then Break;
    Chosen^[Best] := 1;
    Inc(NChosen);
  End;
  Summarize := True;
End;

{ texte de la phrase K en UTF-8 (255 octets au plus par morceau : la
  phrase est ajoutee au tampon B) }
Procedure SentUtf8(Var B : TUBuf; K : LongInt);
Var I : LongInt; S : String;
Begin
  For I := Sn^[K].A To Sn^[K].B - 1 Do
  Begin
    S := '';
    PutUtf8(S, CT.P^[I]);
    BufAdd(B, S);
  End;
End;

Procedure Sent850(Var B : TUBuf; K : LongInt);
Var I : LongInt;
Begin
  For I := Sn^[K].A To Sn^[K].B - 1 Do BufAddC(B, To850(CT.P^[I]));
End;

{ nom d'algorithme (luhn, lex-rank...) -> indice ; -1 : inconnu }
Function AlgoIndex(S : String) : LongInt;
Var K, R : LongInt;
Begin
  S := LoStr(S);
  R := -1;
  For K := 0 To NAlgo - 1 Do
    If (S = AlgoKey[K]) Or (S = LoStr(AlgoName[K])) Then R := K;
  If (S = 'textrank') Then R := 3;
  If (S = 'lexrank') Then R := 4;
  If (S = 'sumbasic') Then R := 5;
  AlgoIndex := R;
End;

{ langue (english, french, en, fr...) -> indice ; -1 : auto ; -2 : inconnue }
Function LangIndex(S : String) : LongInt;
Var K, R : LongInt;
Begin
  S := LoStr(S);
  R := -2;
  If (S = 'auto') Or (S = '') Then R := -1;
  For K := 0 To NLang - 1 Do
    If (S = LangKey[K]) Or (S = Copy(LangKey[K], 1, 2)) Then R := K;
  If S = 'es' Then R := 3;
  If S = 'nl' Then R := 6;
  If S = 'cs' Then R := 7;
  If S = 'sk' Then R := 8;
  If S = 'de' Then R := 2;
  If S = 'pt' Then R := 5;
  LangIndex := R;
End;

{ ==================================================================== }
{ Fenetre : etat                                                        }
{ ==================================================================== }

Const
  { commandes }
  cmNew = 100; cmOpen = 101; cmSave = 102; cmSaveAs = 103; cmSaveSum = 104; cmExport = 105;
  cmEncU8 = 106; cmEncBom = 107; cmEnc850 = 108; cmQuit = 109;
  cmUndo = 120; cmCut = 121; cmCopy = 122; cmPaste = 123; cmDel = 124; cmSelAll = 125; cmCopySum = 126;
  cmFind = 127; cmFindNext = 128; cmJoin = 129; cmAutoJoin = 130;
  cmGen = 140; cmLength = 141; cmHilite = 142; cmAuto = 143; cmCues = 144; cmFocus = 145;
  cmNextSent = 146; cmPrevSent = 147;
  cmToolbar = 160; cmRuler = 161; cmStatusBar = 162; cmPane = 163; cmPaneRight = 164; cmStats = 165;
  cmZoomIn = 166; cmZoomOut = 167;
  cmHelp = 180; cmAlgoHelp = 181; cmCmdLine = 182; cmAbout = 183;
  cmAlgo0 = 200;   { + algorithme (0 a 8) }
  cmLang0 = 220;   { + langue (0 a 8) ; cmLangAuto : detection }
  cmLangAuto = 219;
  cmZoom0 = 240;   { + indice du zoom }
  NZoom = 5;
  ZoomV : Array[0..NZoom - 1] Of LongInt = (75, 100, 125, 150, 200);
  { glisser }
  dNone = 0; dTool = 1; dSel = 2; dThumb = 3; dSplit = 4; dPThumb = 5;

Var
  Hab, Hmq, Frame, Client, MenuHw, CW, CH : LongInt;
  GQmsg : Array[0..7] Of LongInt;
  MenuT : Array[0..16383] Of Byte;
  MenuLen : LongInt;
  { image de la zone cliente (8 bits, lignes de bas en haut) }
  Fb : PUBytes;
  FbW, FbH, FbSize : LongInt;
  Bmi : Array[0..16 + 256 * 4 - 1] Of Byte;
  Font : Array[0..4095] Of Byte;
  FontH : LongInt;
  ClX1, ClY1, ClX2, ClY2 : LongInt;   { decoupage du dessin }
  NeedRender : Boolean;
  { texte par GPI (sans police) }
  TqN : LongInt;
  TqX, TqY, TqC : Array[0..767] Of LongInt;
  TqS : Array[0..767] Of String[100];
  IcX, IcY : LongInt;
  IcoGray : Boolean;
  { affichage }
  ShowTb, ShowRuler, ShowStatus, ShowPane, PaneRight, ShowHL, AutoSum, AutoJoin : Boolean;
  ZoomI, Zm, SplitPct : LongInt;
  RulerY, MainY, MainB : LongInt;
  DvX1, DvY1, DvX2, DvY2, DvSX : LongInt;     { vue du document ; DvSX : barre de defilement }
  SpX1, SpY1, SpX2, SpY2 : LongInt;          { separateur }
  PvX1, PvY1, PvX2, PvY2, PlY1, PvSX : LongInt;  { volet du resume ; PlY1 : liste ; PvSX : barre }
  { mise en page }
  PgW, PgH, MgL, MgR, MgT, MgB, PgX, PgGap, TxW : LongInt;
  NPages, DocH, TopY : LongInt;
  RwS, RwE, RwY, RwH, RwSty : TLArr;
  { edition }
  Cur, Anc, WantX, Foc : LongInt;
  DocDirty : Boolean;
  LastEdit : LongInt;
  UndoT : PULongs;
  UndoLen, UndoCur : LongInt;
  UndoOk, Group : Boolean;
  ClipU : PULongs;
  ClipN : LongInt;
  ClipKey : String;
  FindS : String;
  FindCase : Boolean;
  { resume }
  AlgoSel, LangSel : LongInt;      { LangSel -1 : detection }
  LenSpec : String;
  SumValid, SumStale : Boolean;
  HlMark : PUBytes;
  HlCap : LongInt;
  FocSent : LongInt;
  PrS, PrA, PrB, PrNum : TLArr;    { rangees du volet : phrase, plage dans CT, numero }
  PaneTop, PaneRows, PaneCols : LongInt;
  SumWords : LongInt;
  LastGenMs : LongInt;        { duree du dernier resume (ms) }
  { barre d'outils }
  NTb, TbDown, TbHot : LongInt;
  TbCmd, TbX, TbW, TbIco : Array[0..MaxTb - 1] Of LongInt;
  TbTip : Array[0..MaxTb - 1] Of String[80];
  TbTxt : Array[0..MaxTb - 1] Of String[16];
  StatusMsg : String;
  MsgUntil : LongInt;
  Drag, DragY0, DragTop0 : LongInt;
  { fichiers }
  DocPath, SumPath, WorkDir, IniPath, DocEnc : String;
  FileEnc : LongInt;               { 0 UTF-8, 1 UTF-8 avec BOM, 2 page 850 }
  CtxMenu, InDlg : LongInt;

{ ==================================================================== }
{ Image en memoire et primitives de dessin (Y vers le bas)              }
{ ==================================================================== }

Procedure SetPal(I, C : LongInt);
Begin
  Bmi[16 + I * 4] := C And 255; Bmi[17 + I * 4] := (C Shr 8) And 255; Bmi[18 + I * 4] := (C Shr 16) And 255;
  Bmi[19 + I * 4] := 0;
End;

Function PalRgb(C : LongInt) : LongInt;
Begin
  PalRgb := Bmi[16 + C * 4] Or (Bmi[17 + C * 4] Shl 8) Or (Bmi[18 + C * 4] Shl 16);
End;

Procedure W32(O, V : LongInt);
Begin
  Bmi[O] := V And 255; Bmi[O + 1] := (V Shr 8) And 255; Bmi[O + 2] := (V Shr 16) And 255;
  Bmi[O + 3] := (V Shr 24) And 255;
End;

Procedure InitImage;
Var K : LongInt; Inf : Array[0..15] Of Byte; P : PUBytes;
Begin
  FillChar(Bmi, SizeOf(Bmi), 0);
  W32(0, 16);
  Bmi[12] := 1; Bmi[14] := 8;
  SetPal(kBlack, $000000); SetPal(kNavy, $000080); SetPal(kGreen, $008000); SetPal(kTeal, $008080);
  SetPal(kMaroon, $800000); SetPal(kPurple, $800080); SetPal(kOlive, $808000); SetPal(kSilver, $CCCCCC);
  SetPal(kGray, $808080); SetPal(kBlue, $0000FF); SetPal(kLime, $00FF00); SetPal(kCyan, $00FFFF);
  SetPal(kRed, $FF0000); SetPal(kMagenta, $FF00FF); SetPal(kYellow, $FFFF00); SetPal(kWhite, $FFFFFF);
  SetPal(kShadow, $404040); SetPal(kDesk, $808080); SetPal(kPale, $E0E0E0);
  { police 8 x 16 du VGA (VIOCALLS) ; sans elle, le texte passe par GPI }
  FontH := 0;
  For K := 0 To 15 Do Inf[K] := 0;
  Inf[0] := 14; Inf[2] := 1;
  If VioGetFont(LongInt(@Inf), 0) <> 0 Then Exit;
  P := Pointer(Inf[8] Or (Inf[9] Shl 8) Or (Inf[10] Shl 16) Or (Inf[11] Shl 24));
  K := Inf[6] Or (Inf[7] Shl 8);
  If (P = Nil) Or (K < 8) Or (K > 16) Then Exit;
  Move(P^[0], Font, 256 * K);
  FontH := K;
End;

{ image a la taille de la zone cliente }
Procedure SizeImage;
Var N : LongInt;
Begin
  FbW := (MaxI(CW, 8) + 3) And Not 3;
  FbH := MaxI(CH, 8);
  N := FbW * FbH;
  If N > FbSize Then
  Begin
    If Fb <> Nil Then FreeMem(Fb, FbSize);
    GetMem(Fb, N);
    FbSize := N;
  End;
  W32(4, FbW); W32(8, FbH);
  NeedRender := True;
End;

Procedure ClipAll;
Begin
  ClX1 := 0; ClY1 := 0; ClX2 := CW - 1; ClY2 := CH - 1;
End;

Procedure ClipTo(X1, Y1_, X2, Y2 : LongInt);
Begin
  ClX1 := MaxI(0, X1); ClY1 := MaxI(0, Y1_); ClX2 := MinI(CW - 1, X2); ClY2 := MinI(CH - 1, Y2);
End;

Procedure FBar(X1, Y1_, X2, Y2, C : LongInt);
Var Y, N : LongInt;
Begin
  If X1 < ClX1 Then X1 := ClX1;
  If Y1_ < ClY1 Then Y1_ := ClY1;
  If X2 > ClX2 Then X2 := ClX2;
  If Y2 > ClY2 Then Y2 := ClY2;
  If (X2 < X1) Or (Y2 < Y1_) Then Exit;
  N := X2 - X1 + 1;
  For Y := Y1_ To Y2 Do FillChar(Fb^[(FbH - 1 - Y) * FbW + X1], N, C);
End;

Procedure HLine(X1, X2, Y, C : LongInt);
Begin
  FBar(X1, Y, X2, Y, C);
End;

Procedure VLine(X, Y1_, Y2, C : LongInt);
Begin
  FBar(X, Y1_, X, Y2, C);
End;

Procedure Box(X1, Y1_, X2, Y2, C : LongInt);
Begin
  HLine(X1, X2, Y1_, C); HLine(X1, X2, Y2, C);
  VLine(X1, Y1_, Y2, C); VLine(X2, Y1_, Y2, C);
End;

Procedure Edge(X1, Y1_, X2, Y2, Lt, Dk : LongInt);
Begin
  HLine(X1, X2, Y1_, Lt); VLine(X1, Y1_, Y2, Lt);
  HLine(X1, X2, Y2, Dk); VLine(X2, Y1_, Y2, Dk);
End;

Procedure Raised(X1, Y1_, X2, Y2 : LongInt);
Begin
  FBar(X1, Y1_, X2, Y2, kSilver);
  Edge(X1, Y1_, X2, Y2, kWhite, kGray);
End;

Procedure Sunken(X1, Y1_, X2, Y2, F : LongInt);
Begin
  FBar(X1 + 1, Y1_ + 1, X2 - 1, Y2 - 1, F);
  Edge(X1, Y1_, X2, Y2, kGray, kWhite);
End;

Procedure Plot(X, Y, C : LongInt);
Begin
  If (X >= ClX1) And (X <= ClX2) And (Y >= ClY1) And (Y <= ClY2) Then Fb^[(FbH - 1 - Y) * FbW + X] := C;
End;

{ ------------------------------------------------------------ glyphes }

Const
  { glyphes ajoutes (8 x 16) : 256 points de suspension, 257 OE, 258 oe,
    259 euro }
  CustG : Array[0..63] Of Byte = (
    0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, $92, $92, 0, 0,
    0, 0, $7F, $90, $90, $90, $9E, $90, $90, $90, $90, $7F, 0, 0, 0, 0,
    0, 0, 0, 0, 0, $6C, $92, $9E, $90, $90, $92, $6C, 0, 0, 0, 0,
    0, 0, 0, $3C, $66, $C0, $F8, $C0, $F8, $C0, $66, $3C, 0, 0, 0, 0);
  { lettres de base de U+0100 a U+017F }
  ExtA = 'AaAaAaCcCcCcCcDdDdEeEeEeEeEeGgGgGgGgHhHhIiIiIiIiIiIiJjKkkLlLlLlLlLlNnNnNnnNnOoOoOoOoRrRrRrSsSsSsSs' +
         'TtTtTtUuUuUuUuUuUuWwYyYZzZzZzs';

{ l'octet B de la page 850 a-t-il le meme dessin dans la police du VGA
  (page 437) ? }
Function Same437(B : LongInt) : Boolean;
Begin
  Same437 := (B <= 154) Or (B = 156) Or ((B >= 159) And (B <= 168)) Or ((B >= 170) And (B <= 175)) Or
             (B = 225) Or (B = 230) Or (B = 241) Or (B = 246) Or (B = 248) Or (B = 250) Or (B = 253);
End;

{ dessin d'un point de code : glyphe G (0 a 259) et accent ajoute Acc
  (1 grave, 2 aigu, 3 circonflexe, 4 tilde, 5 trema, 6 rond, 7 caron) }
Procedure CharGlyph(U : LongInt; Var G, Acc : LongInt);
Var B : LongInt;
Begin
  Acc := 0;
  G := Ord('?');
  If (U < 32) Or (U = $A0) Then Begin G := 32; Exit; End;
  If U < 127 Then Begin G := U; Exit; End;
  B := Uni850(U);
  If (B >= 128) And Same437(B) Then Begin G := B; Exit; End;
  Case U Of
    $C0 : Begin G := Ord('A'); Acc := 1; End;
    $C1 : Begin G := Ord('A'); Acc := 2; End;
    $C2 : Begin G := Ord('A'); Acc := 3; End;
    $C3 : Begin G := Ord('A'); Acc := 4; End;
    $C8 : Begin G := Ord('E'); Acc := 1; End;
    $CA : Begin G := Ord('E'); Acc := 3; End;
    $CB : Begin G := Ord('E'); Acc := 5; End;
    $CC : Begin G := Ord('I'); Acc := 1; End;
    $CD : Begin G := Ord('I'); Acc := 2; End;
    $CE : Begin G := Ord('I'); Acc := 3; End;
    $CF : Begin G := Ord('I'); Acc := 5; End;
    $D2 : Begin G := Ord('O'); Acc := 1; End;
    $D3 : Begin G := Ord('O'); Acc := 2; End;
    $D4 : Begin G := Ord('O'); Acc := 3; End;
    $D5 : Begin G := Ord('O'); Acc := 4; End;
    $D9 : Begin G := Ord('U'); Acc := 1; End;
    $DA : Begin G := Ord('U'); Acc := 2; End;
    $DB : Begin G := Ord('U'); Acc := 3; End;
    $DD : Begin G := Ord('Y'); Acc := 2; End;
    $E3 : Begin G := Ord('a'); Acc := 4; End;
    $F5 : Begin G := Ord('o'); Acc := 4; End;
    $FD : Begin G := Ord('y'); Acc := 2; End;
    $D8 : G := Ord('O');
    $F8 : G := Ord('o');
    $D0 : G := Ord('D');
    $F0 : G := Ord('d');
    $DE, $FE : G := Ord('p');
    $D7 : G := Ord('x');
    $A5 : G := $9D;
    $A2 : G := $9B;
    $A7 : G := $15;
    $B6 : G := $14;
    $A9 : G := Ord('c');
    $AE : G := Ord('R');
    $B4 : G := Ord('''');
    $2018, $2019, $201A, $2032 : G := Ord('''');
    $201C, $201D, $201E, $2033 : G := Ord('"');
    $2010, $2011, $2012, $2013, $2014, $2015, $2212 : G := Ord('-');
    $2022, $25CF : G := 7;
    $2026 : G := 256;
    $152 : G := 257;
    $153 : G := 258;
    $20AC : G := 259;
  Else
    If (U >= $100) And (U <= $17F) Then
    Begin
      G := Ord(ExtA[U - $100 + 1]);
      Case U Of
        $10C, $10D, $10E, $10F, $11A, $11B, $147, $148, $158, $159, $160, $161, $164, $165, $17D, $17E,
        $13D, $13E : Acc := 7;
        $106, $107, $139, $13A, $143, $144, $154, $155, $15A, $15B, $179, $17A : Acc := 2;
        $16E, $16F : Acc := 6;
      End;
    End;
  End;
End;

{ rangee R16 (0 a 15) de l'accent A sur une majuscule (Up) ou une
  minuscule }
Function AccBits(A, R16 : LongInt; Up : Boolean) : LongInt;
Var R : LongInt;
Begin
  AccBits := 0;
  If Up Then R := R16 Else R := R16 - 2;
  If (R < 0) Or (R > 1) Then Exit;
  Case A Of
    1 : If R = 0 Then AccBits := $30 Else AccBits := $18;
    2 : If R = 0 Then AccBits := $0C Else AccBits := $18;
    3 : If R = 0 Then AccBits := $38 Else AccBits := $6C;
    4 : If R = 0 Then AccBits := $76 Else AccBits := $DC;
    5 : If R = 1 Then AccBits := $6C;
    6 : If R = 0 Then AccBits := $38 Else AccBits := $28;
    7 : If R = 0 Then AccBits := $6C Else AccBits := $38;
  End;
End;

{ texte par GPI (sans police) : suites de caracteres de meme couleur }
Procedure TqChar(X, Y, B, C : LongInt);
Var K : LongInt;
Begin
  If (X < ClX1) Or (X + 7 > ClX2 + 8) Or (Y < ClY1 - 8) Or (Y > ClY2) Then Exit;
  K := TqN - 1;
  If (K >= 0) And (TqY[K] = Y) And (TqC[K] = C) And (TqX[K] + Length(TqS[K]) * 8 = X) And
     (Length(TqS[K]) < 100) Then
  Begin
    TqS[K] := TqS[K] + Chr(B);
    Exit;
  End;
  If TqN > 767 Then Exit;
  TqX[TqN] := X; TqY[TqN] := Y; TqC[TqN] := C; TqS[TqN] := Chr(B);
  Inc(TqN);
End;

{ une cellule de Cw x Chh points : point de code U, couleur Fg, fond Bg
  (-1 : transparent), gras }
Procedure DrawCell(X, Y, U, Fg, Bg, Cw, Chh : LongInt; Bold : Boolean);
Var G, Acc, R, R16, Sr, Bits, C, Px, Py, Base : LongInt; Up : Boolean;
Begin
  If (X > ClX2) Or (X + Cw <= ClX1) Or (Y > ClY2) Or (Y + Chh <= ClY1) Then Exit;
  If Bg >= 0 Then FBar(X, Y, X + Cw - 1, Y + Chh - 1, Bg);
  If (U = 32) Or (U = 9) Or (U = $A0) Then Exit;
  CharGlyph(U, G, Acc);
  If FontH = 0 Then
  Begin
    If G > 255 Then G := Ord('?');
    If (G = 32) Then Exit;
    TqChar(X, Y + (Chh - 16) Div 2, G, Fg);
    Exit;
  End;
  Up := (G >= Ord('A')) And (G <= Ord('Z'));
  For R := 0 To Chh - 1 Do
  Begin
    Py := Y + R;
    If (Py < ClY1) Or (Py > ClY2) Then Continue;
    R16 := R * 16 Div Chh;
    If G > 255 Then Bits := CustG[(G - 256) * 16 + R16]
    Else
    Begin
      Sr := R * FontH Div Chh;
      Bits := Font[G * FontH + Sr];
    End;
    If Acc > 0 Then Bits := Bits Or AccBits(Acc, R16, Up);
    If Bold Then Bits := Bits Or (Bits Shr 1);
    If Bits = 0 Then Continue;
    Base := (FbH - 1 - Py) * FbW;
    For C := 0 To Cw - 1 Do
      If (Bits And ($80 Shr (C * 8 Div Cw))) <> 0 Then
      Begin
        Px := X + C;
        If (Px >= ClX1) And (Px <= ClX2) Then Fb^[Base + Px] := Fg;
      End;
  End;
End;

{ texte de l'interface (page 850) en 8 x 16 }
Procedure OutTxt(X, Y : LongInt; S : String; Fg, Bg : LongInt);
Var K, U : LongInt;
Begin
  For K := 1 To Length(S) Do
  Begin
    U := Ord(S[K]);
    If U >= 128 Then U := U850[U];
    DrawCell(X + (K - 1) * 8, Y, U, Fg, Bg, 8, 16, False);
  End;
End;

Procedure OutBold(X, Y : LongInt; S : String; Fg, Bg : LongInt);
Var K, U : LongInt;
Begin
  For K := 1 To Length(S) Do
  Begin
    U := Ord(S[K]);
    If U >= 128 Then U := U850[U];
    DrawCell(X + (K - 1) * 8, Y, U, Fg, Bg, 8, 16, True);
  End;
End;

Function Fit(S : String; W : LongInt) : String;
Var N : LongInt;
Begin
  N := W Div 8;
  If N < 0 Then N := 0;
  If Length(S) > N Then
  Begin
    If N > 3 Then S := Copy(S, 1, N - 3) + '...' Else S := Copy(S, 1, N);
  End;
  Fit := S;
End;

Procedure IR(X1, Y1_, X2, Y2, C : LongInt);
Begin
  { icone d'une commande indisponible : grisee }
  If IcoGray And (C <> kWhite) And (C <> kSilver) Then C := kGray;
  FBar(IcX + X1, IcY + Y1_, IcX + X2, IcY + Y2, C);
End;

Procedure IB(X1, Y1_, X2, Y2, C : LongInt);
Begin
  IR(X1, Y1_, X2, Y1_, C); IR(X1, Y2, X2, Y2, C); IR(X1, Y1_, X1, Y2, C); IR(X2, Y1_, X2, Y2, C);
End;

Procedure PaintVScroll(X, Ya, Yb, Pos_, Max_, Page : LongInt);
Var T, Th, Ty, I : LongInt;
Begin
  Raised(X, Ya, X + ScrW - 1, Ya + ScrW - 1);
  For I := 0 To 3 Do HLine(X + 7 - I, X + 8 + I, Ya + 5 + I, kBlack);
  Raised(X, Yb - ScrW + 1, X + ScrW - 1, Yb);
  For I := 0 To 3 Do HLine(X + 7 - I, X + 8 + I, Yb - 5 - I, kBlack);
  T := Yb - Ya + 1 - 2 * ScrW;
  FBar(X, Ya + ScrW, X + ScrW - 1, Yb - ScrW, kPale);
  VLine(X, Ya + ScrW, Yb - ScrW, kSilver);
  If (T <= 8) Or (Max_ <= 0) Then Exit;
  Th := MaxI(10, T * Page Div (Max_ + Page));
  If Th > T Then Th := T;
  Ty := Ya + ScrW + (T - Th) * Pos_ Div Max_;
  Raised(X, Ty, X + ScrW - 1, Ty + Th - 1);
End;

{ ------------------------------------------------- icones 16 x 16 }

Procedure IcoPage(Fill : LongInt);
Begin
  IR(2, 1, 11, 14, Fill); IB(2, 1, 11, 14, kBlack);
  IR(9, 1, 11, 3, kSilver); IR(9, 1, 9, 3, kBlack); IR(9, 3, 11, 3, kBlack);
End;

Procedure IcoDisk(Body : LongInt);
Begin
  IR(1, 1, 14, 14, Body); IR(4, 1, 11, 5, kSilver); IR(9, 2, 10, 4, Body); IR(3, 8, 12, 14, kWhite);
  IB(1, 1, 14, 14, kBlack);
End;

Procedure IcoTb(K : LongInt);
Var I : LongInt;
Begin
  Case K Of
    1 : IcoPage(kWhite);                                   { nouveau }
    2 :
      Begin                                                { ouvrir }
        IR(1, 3, 6, 4, kOlive); IR(1, 4, 14, 13, kYellow); IB(1, 4, 14, 13, kOlive);
        IR(3, 7, 15, 13, kYellow); IB(3, 7, 15, 13, kOlive);
      End;
    3 : IcoDisk(kNavy);                                    { enregistrer }
    4 :
      Begin                                                { couper }
        For I := 0 To 6 Do Begin IR(4 + I, 1 + I, 4 + I, 1 + I, kBlack); IR(11 - I, 1 + I, 11 - I, 1 + I, kBlack); End;
        IB(2, 9, 6, 13, kNavy); IB(9, 9, 13, 13, kNavy);
      End;
    5 :
      Begin                                                { copier }
        IR(1, 1, 8, 10, kWhite); IB(1, 1, 8, 10, kBlack);
        IR(6, 5, 13, 14, kWhite); IB(6, 5, 13, 14, kBlack);
        IR(8, 8, 11, 8, kGray); IR(8, 10, 11, 10, kGray); IR(8, 12, 10, 12, kGray);
      End;
    6 :
      Begin                                                { coller }
        IR(2, 2, 12, 14, kOlive); IB(2, 2, 12, 14, kBlack); IR(5, 1, 9, 3, kSilver); IB(5, 1, 9, 3, kBlack);
        IR(7, 6, 14, 15, kWhite); IB(7, 6, 14, 15, kBlack);
      End;
    7 :
      Begin                                                { resumer : page -> lignes surlignees }
        IcoPage(kWhite);
        IR(4, 4, 9, 4, kGray); IR(4, 6, 9, 6, kGray); IR(4, 10, 9, 10, kGray); IR(4, 12, 8, 12, kGray);
        IR(4, 7, 9, 9, kYellow); IR(4, 8, 9, 8, kBlack);
        IR(12, 6, 15, 10, kRed); IR(13, 5, 13, 11, kRed); IR(14, 7, 14, 9, kWhite);
      End;
    8 :
      Begin                                                { surligneur }
        For I := 0 To 7 Do IR(4 + I, 10 - I, 7 + I, 11 - I, kYellow);
        For I := 0 To 7 Do Begin IR(4 + I, 9 - I, 4 + I, 9 - I, kOlive); IR(7 + I, 12 - I, 7 + I, 12 - I, kOlive); End;
        IR(2, 12, 4, 13, kBlack); IR(1, 14, 14, 15, kYellow);
      End;
    9 :
      Begin                                                { volet du resume }
        IR(1, 2, 14, 13, kWhite); IB(1, 2, 14, 13, kBlack); IR(2, 3, 13, 4, kNavy);
        IR(2, 9, 13, 9, kBlack); IR(3, 11, 11, 11, kGray); IR(3, 6, 9, 6, kGray);
        IR(2, 10, 13, 12, kYellow); IR(3, 11, 11, 11, kBlack);
      End;
    10 :
      Begin                                                { enregistrer le resume }
        IcoDisk(kGreen);
        IR(4, 10, 11, 10, kYellow); IR(4, 12, 9, 12, kYellow);
      End;
    11 :
      Begin                                                { exporter en HTML }
        IcoPage(kWhite);
        IR(4, 5, 9, 12, kCyan); IB(4, 5, 9, 12, kBlue); IR(6, 5, 7, 12, kBlue); IR(4, 8, 9, 9, kBlue);
      End;
    12 :
      Begin                                                { aide }
        IR(3, 1, 12, 14, kBlue); IR(1, 3, 14, 12, kBlue); IR(2, 2, 13, 13, kBlue);
        IR(6, 4, 9, 4, kWhite); IR(9, 5, 10, 6, kWhite); IR(7, 7, 9, 7, kWhite); IR(7, 8, 8, 9, kWhite);
        IR(7, 11, 8, 12, kWhite);
      End;
    13 :
      Begin                                                { rechercher }
        IB(2, 2, 9, 9, kBlack); IR(3, 3, 8, 8, kCyan);
        For I := 0 To 4 Do IR(9 + I, 9 + I, 10 + I, 10 + I, kOlive);
      End;
  End;
End;

{ ==================================================================== }
{ Document : styles et mise en page                                      }
{ ==================================================================== }

Function IsWs(U : LongInt) : Boolean;
Begin
  IsWs := (U = 32) Or (U = 9) Or (U = 10) Or (U = $A0);
End;

{ fin de la ligne qui commence en P }
Function LineEnd(P : LongInt) : LongInt;
Begin
  While (P < DocLen) And (DocT^[P] <> 13) Do Inc(P);
  LineEnd := P;
End;

Function LineBlank(A, B : LongInt) : Boolean;
Var K : LongInt;
Begin
  LineBlank := False;
  For K := A To B - 1 Do
    If Not IsWs(DocT^[K]) Then Exit;
  LineBlank := True;
End;

{ ligne courte isolee sans ponctuation finale : 0 Normal, 1 Titre 1,
  2 Titre (premiere ligne du document) }
Function LineKind(A, B : LongInt; PrevBlank, NextBlank, First : Boolean) : LongInt;
Var K, U, N : LongInt; Letter : Boolean;
Begin
  LineKind := 0;
  If Not (PrevBlank And NextBlank) Then Exit;
  While (B > A) And IsWs(DocT^[B - 1]) Do Dec(B);
  While (A < B) And IsWs(DocT^[A]) Do Inc(A);
  N := B - A;
  If (N < 2) Or (N > 80) Then Exit;
  K := B - 1;
  U := DocT^[K];
  If (U = Ord('.')) Or (U = Ord('!')) Or (U = Ord('?')) Or (U = Ord(':')) Or (U = Ord(';')) Or
     (U = Ord(',')) Or (U = $2026) Or (U = Ord('"')) Or (U = $BB) Or (U = $201D) Then Exit;
  Letter := False;
  For K := A To B - 1 Do
    If IsUpperCp(DocT^[K]) Or ((LowerCp(DocT^[K]) >= Ord('a')) And (LowerCp(DocT^[K]) <= Ord('z'))) Then
      Letter := True;
  If Not Letter Then Exit;
  If First Then LineKind := 2 Else LineKind := 1;
End;

Procedure StyleCell(Sty : LongInt; Var Cw, Chh : LongInt);
Begin
  If Sty = 2 Then
  Begin
    Cw := 12 * Zm Div 100; Chh := 24 * Zm Div 100;
  End
  Else
  Begin
    Cw := 8 * Zm Div 100; Chh := 16 * Zm Div 100;
  End;
  If Cw < 4 Then Cw := 4;
  If Chh < 8 Then Chh := 8;
End;

Function PageTop(K : LongInt) : LongInt;
Begin
  PageTop := PgGap + K * (PgH + PgGap);
End;

Function ViewH : LongInt;
Begin
  ViewH := MaxI(1, DvY2 - DvY1 + 1);
End;

Function MaxTop : LongInt;
Begin
  MaxTop := MaxI(0, DocH - ViewH);
End;

{ rangees du document : coupure a la largeur du texte, apres une espace
  si possible, et pages }
Procedure Relayout;
Var Avail, LS, LE, A, B, Q, Cols, Cw, Chh, Sty, Y, Pg : LongInt; PrevBlank, NextBlank, First, Blank : Boolean;
    NE : LongInt;

  Procedure AddRow(A_, B_ : LongInt);
  Begin
    If (Y + Chh > PageTop(Pg) + PgH - MgB) And (Y > PageTop(Pg) + MgT) Then
    Begin
      Inc(Pg);
      Y := PageTop(Pg) + MgT;
    End;
    LAdd(RwS, A_); LAdd(RwE, B_); LAdd(RwY, Y); LAdd(RwH, Chh); LAdd(RwSty, Sty);
    Y := Y + Chh;
  End;

Begin
  Avail := MaxI(40, DvSX - DvX1 - 16);
  PgW := 609 * Zm Div 100;
  MgL := 72 * Zm Div 100;
  If PgW > Avail Then
  Begin
    MgL := MgL * Avail Div PgW;
    PgW := Avail;
  End;
  MgR := MgL;
  MgT := 72 * Zm Div 100; MgB := MgT;
  PgH := 861 * Zm Div 100;
  PgGap := 12;
  PgX := DvX1 + MaxI(8, (DvSX - DvX1 - PgW) Div 2);
  StyleCell(0, Cw, Chh);
  TxW := MaxI(Cw * 8, PgW - MgL - MgR);
  RwS.N := 0; RwE.N := 0; RwY.N := 0; RwH.N := 0; RwSty.N := 0;
  Pg := 0;
  Y := PageTop(0) + MgT;
  PrevBlank := True;
  First := True;
  LE := -1;
  Repeat
    LS := LE + 1;
    LE := LineEnd(LS);
    Blank := LineBlank(LS, LE);
    If LE >= DocLen Then NextBlank := True
    Else
    Begin
      NE := LineEnd(LE + 1);
      NextBlank := LineBlank(LE + 1, NE);
    End;
    If Blank Then Sty := 0 Else Sty := LineKind(LS, LE, PrevBlank, NextBlank, First);
    If Not Blank Then First := False;
    StyleCell(Sty, Cw, Chh);
    Cols := MaxI(4, TxW Div Cw);
    A := LS;
    Repeat
      If LE - A <= Cols Then
      Begin
        AddRow(A, LE);
        A := LE;
      End
      Else
      Begin
        B := A + Cols;
        Q := B;
        While (Q > A + Cols Div 3) And (DocT^[Q - 1] <> 32) Do Dec(Q);
        If Q > A + Cols Div 3 Then B := Q;
        AddRow(A, B);
        A := B;
      End;
    Until A >= LE;
    If LE = LS Then
      If (RwS.N = 0) Or (RwS.P^[RwS.N - 1] <> LS) Then AddRow(LS, LS);
    PrevBlank := Blank;
  Until LE >= DocLen;
  NPages := Pg + 1;
  DocH := PageTop(NPages - 1) + PgH + PgGap;
  If TopY > MaxTop Then TopY := MaxTop;
  If TopY < 0 Then TopY := 0;
End;

{ rangee du caractere P (le curseur en fin de rangee coupee va a la
  rangee suivante) }
Function RowOf(P : LongInt) : LongInt;
Var Lo, Hi, M, R : LongInt;
Begin
  Lo := 0; Hi := RwS.N - 1; R := 0;
  While Lo <= Hi Do
  Begin
    M := (Lo + Hi) Div 2;
    If RwS.P^[M] <= P Then
    Begin
      R := M;
      Lo := M + 1;
    End
    Else Hi := M - 1;
  End;
  RowOf := R;
End;

{ premiere rangee dont le bas depasse Y (espace du document) }
Function RowAtY(Y : LongInt) : LongInt;
Var Lo, Hi, M, R : LongInt;
Begin
  Lo := 0; Hi := RwS.N - 1; R := RwS.N - 1;
  While Lo <= Hi Do
  Begin
    M := (Lo + Hi) Div 2;
    If RwY.P^[M] + RwH.P^[M] > Y Then
    Begin
      R := M;
      Hi := M - 1;
    End
    Else Lo := M + 1;
  End;
  If R < 0 Then R := 0;
  RowAtY := R;
End;

Function RowCw(R : LongInt) : LongInt;
Var Cw, Chh : LongInt;
Begin
  StyleCell(RwSty.P^[R], Cw, Chh);
  RowCw := Cw;
End;

Function HasSel : Boolean;
Begin
  HasSel := (Anc >= 0) And (Anc <> Cur);
End;

Procedure SelRange(Var A, B : LongInt);
Begin
  If Anc < 0 Then
  Begin
    A := Cur; B := Cur;
  End
  Else
  Begin
    A := MinI(Anc, Cur); B := MaxI(Anc, Cur);
  End;
End;

{ ==================================================================== }
{ Dessin                                                                }
{ ==================================================================== }

Procedure RenderToolbar;
Var I, X, X2 : LongInt; Dis : Boolean; S : String;
Begin
  ClipTo(0, 0, CW - 1, TbH - 1);
  Raised(0, 0, CW - 1, TbH - 1);
  For I := 0 To NTb - 1 Do
  Begin
    X := TbX[I];
    If X + TbW[I] > CW - 2 Then Break;
    If TbCmd[I] = 0 Then
    Begin
      VLine(X + 2, 4, TbH - 5, kGray); VLine(X + 3, 4, TbH - 5, kWhite);
      Continue;
    End;
    If (TbCmd[I] = cmAlgo0) Or (TbCmd[I] = cmLength) Then
    Begin
      { liste deroulante : algorithme ou longueur }
      X2 := X + TbW[I] - 1;
      Sunken(X, 4, X2, 25, kWhite);
      If TbDown = I Then
      Begin
        FBar(X2 - 17, 6, X2 - 2, 23, kSilver);
        Edge(X2 - 17, 6, X2 - 2, 23, kGray, kWhite);
      End
      Else Raised(X2 - 17, 6, X2 - 2, 23);
      For X := 0 To 3 Do HLine(X2 - 13 + X, X2 - 6 - X, 12 + X, kBlack);
      X := TbX[I];
      If TbCmd[I] = cmAlgo0 Then S := AlgoName[AlgoSel]
      Else If LenSpec = '' Then S := '20 %'
      Else If LenSpec[Length(LenSpec)] = '%' Then S := Copy(LenSpec, 1, Length(LenSpec) - 1) + ' %'
      Else If LenSpec = '1' Then S := '1 phrase'
      Else S := LenSpec + ' phrases';
      OutTxt(X + 4, 7, Fit(S, TbW[I] - 26), kBlack, kWhite);
      Continue;
    End;
    Dis := False;
    Case TbCmd[I] Of
      cmCut, cmCopy : Dis := Not HasSel;
      cmSaveSum, cmExport : Dis := Not SumValid Or (NChosen = 0);
    End;
    If (TbDown = I) Or ((TbCmd[I] = cmHilite) And ShowHL) Or ((TbCmd[I] = cmPane) And ShowPane) Then
    Begin
      If Not Dis Then
      Begin
        FBar(X, 3, X + TbW[I] - 1, 26, kSilver);
        Edge(X, 3, X + TbW[I] - 1, 26, kGray, kWhite);
      End;
      IcX := X + 5; IcY := 8;
    End
    Else
    Begin
      If (TbHot = I) And Not Dis Then Edge(X, 3, X + TbW[I] - 1, 26, kWhite, kGray);
      IcX := X + 4; IcY := 7;
    End;
    IcoGray := Dis;
    IcoTb(TbIco[I]);
    IcoGray := False;
    If TbTxt[I] <> '' Then
    Begin
      If Dis Then OutTxt(IcX + 20, IcY - 1, TbTxt[I], kGray, -1)
      Else OutTxt(IcX + 20, IcY - 1, TbTxt[I], kBlack, -1);
    End;
  End;
End;

{ regle graduee en centimetres (0 a la marge de gauche) }
Procedure RenderRuler;
Var Y, X, H, X1, X2, Step : LongInt; S : String;
Begin
  ClipTo(0, RulerY, CW - 1, RulerY + RlH - 1);
  Raised(0, RulerY, CW - 1, RulerY + RlH - 1);
  ClipTo(DvX1, RulerY, DvSX + ScrW - 1, RulerY + RlH - 1);
  Y := RulerY + 3;
  X1 := PgX; X2 := PgX + PgW - 1;
  Sunken(X1 - 1, Y, X2 + 1, RulerY + RlH - 4, kPale);
  FBar(PgX + MgL, Y + 1, PgX + PgW - MgR, RulerY + RlH - 5, kWhite);
  { une graduation par demi-centimetre ; les chiffres tous les centimetres
    (ou tous les deux si la place manque) }
  If PgW Div 21 >= 20 Then Step := 2 Else Step := 4;
  For H := -5 To 37 Do
  Begin
    X := PgX + MgL + H * PgW Div 42;
    If (X < X1) Or (X > X2) Then Continue;
    If Odd(H) Then VLine(X, Y + 7, Y + 9, kBlack)
    Else If (H <> 0) And (H Mod Step = 0) Then
    Begin
      S := IStr(Abs(H Div 2));
      OutTxt(X - Length(S) * 4, Y, S, kBlack, -1);
    End
    Else VLine(X, Y + 6, Y + 10, kBlack);
  End;
  { taquets des marges }
  X := PgX + MgL;
  For H := 0 To 4 Do
  Begin
    HLine(X - 4 + H, X + 4 - H, Y + 1 + H, kGray);
    HLine(X - 4 + H, X + 4 - H, RulerY + RlH - 5 - H, kGray);
  End;
  X := PgX + PgW - MgR;
  For H := 0 To 4 Do HLine(X - 4 + H, X + 4 - H, RulerY + RlH - 5 - H, kGray);
End;

{ une rangee R du document a l'ordonnee Y (ecran) }
Procedure RenderRow(R, Y : LongInt);
Var A, B, I, X, U, Fg, Bg, Cw, Chh, SA, SB, Sty, M : LongInt; Bold, Act : Boolean;
Begin
  A := RwS.P^[R]; B := RwE.P^[R]; Sty := RwSty.P^[R];
  StyleCell(Sty, Cw, Chh);
  SelRange(SA, SB);
  Act := Foc = 0;
  Bold := Sty > 0;
  X := PgX + MgL;
  For I := A To B - 1 Do
  Begin
    U := DocT^[I];
    If Sty > 0 Then Fg := kNavy Else Fg := kBlack;
    Bg := -1;
    M := 0;
    If ShowHL And SumValid And (HlMark <> Nil) And (I < HlCap) Then M := HlMark^[I];
    If M = 1 Then Bg := kYellow
    Else If M = 2 Then Bg := kCyan;
    If (I >= SA) And (I < SB) Then
    Begin
      If Act Then Begin Fg := kWhite; Bg := kNavy; End Else Begin Fg := kBlack; Bg := kSilver; End;
    End;
    If U = 9 Then U := 32;
    DrawCell(X, Y, U, Fg, Bg, Cw, Chh, Bold);
    X := X + Cw;
  End;
  { fin de ligne selectionnee }
  If (B >= SA) And (B < SB) And (B < DocLen) And (DocT^[B] = 13) Then
  Begin
    If Act Then FBar(X, Y, X + Cw Div 2, Y + Chh - 1, kNavy) Else FBar(X, Y, X + Cw Div 2, Y + Chh - 1, kSilver);
  End;
  { curseur }
  If Act And (Cur >= A) And (Cur <= B) And (RowOf(Cur) = R) Then
  Begin
    X := PgX + MgL + (Cur - A) * Cw;
    FBar(X - 1, Y, X, Y + Chh - 1, kBlack);
  End;
End;

Procedure RenderDoc;
Var K, Y0, R, Y, X1, X2, Ty, L : LongInt; S : String;
Begin
  ClipTo(DvX1, DvY1, DvSX - 1, DvY2);
  FBar(DvX1, DvY1, DvSX - 1, DvY2, kDesk);
  { pages }
  For K := 0 To NPages - 1 Do
  Begin
    Y0 := DvY1 + PageTop(K) - TopY;
    If Y0 > DvY2 Then Break;
    If Y0 + PgH + 4 < DvY1 Then Continue;
    FBar(PgX + 4, Y0 + 4, PgX + PgW + 3, Y0 + PgH + 3, kShadow);
    FBar(PgX, Y0, PgX + PgW - 1, Y0 + PgH - 1, kWhite);
    Box(PgX - 1, Y0 - 1, PgX + PgW, Y0 + PgH, kBlack);
    { reperes des coins de la zone de texte }
    X1 := PgX + MgL - 1; X2 := PgX + PgW - MgR;
    L := MinI(12, MgL Div 2);
    HLine(X1 - L, X1, Y0 + MgT - 1, kSilver); VLine(X1, Y0 + MgT - 1 - L, Y0 + MgT - 1, kSilver);
    HLine(X2, X2 + L, Y0 + MgT - 1, kSilver); VLine(X2, Y0 + MgT - 1 - L, Y0 + MgT - 1, kSilver);
    HLine(X1 - L, X1, Y0 + PgH - MgB, kSilver); VLine(X1, Y0 + PgH - MgB, Y0 + PgH - MgB + L, kSilver);
    HLine(X2, X2 + L, Y0 + PgH - MgB, kSilver); VLine(X2, Y0 + PgH - MgB, Y0 + PgH - MgB + L, kSilver);
    { numero de page }
    If MgB >= 24 Then
    Begin
      S := '- ' + IStr(K + 1) + ' -';
      Ty := Y0 + PgH - MgB Div 2 - 8;
      OutTxt(PgX + (PgW - Length(S) * 8) Div 2, Ty, S, kGray, -1);
    End;
  End;
  { texte }
  If RwS.N > 0 Then
  Begin
    R := RowAtY(TopY);
    While R < RwS.N Do
    Begin
      Y := DvY1 + RwY.P^[R] - TopY;
      If Y > DvY2 Then Break;
      RenderRow(R, Y);
      Inc(R);
    End;
  End;
  If DocLen = 0 Then
  Begin
    Y := DvY1 + RwY.P^[0] - TopY;
    OutTxt(PgX + MgL + 4, Y, Fit('Tapez ou collez un texte, ou ouvrez un fichier (Ctrl+O)...', TxW - 8),
           kGray, -1);
  End;
  ClipTo(DvSX, DvY1, DvSX + ScrW - 1, DvY2);
  PaintVScroll(DvSX, DvY1, DvY2, TopY, MaxTop, ViewH);
End;

{ --- volet du resume --- }

Procedure BuildPane;
Var I, K, A, B, E, Q, Cols : LongInt;
Begin
  PrS.N := 0; PrA.N := 0; PrB.N := 0; PrNum.N := 0;
  Cols := MaxI(8, (PvSX - PvX1 - 8) Div 8 - 4);
  PaneCols := Cols;
  If Not SumValid Then Exit;
  K := 0;
  For I := 0 To NS - 1 Do
    If Chosen^[I] <> 0 Then
    Begin
      Inc(K);
      A := Sn^[I].A; E := Sn^[I].B;
      Repeat
        If E - A <= Cols Then B := E
        Else
        Begin
          B := A + Cols;
          Q := B;
          While (Q > A + Cols Div 3) And (CT.P^[Q - 1] <> 32) Do Dec(Q);
          If Q > A + Cols Div 3 Then B := Q;
        End;
        LAdd(PrS, I); LAdd(PrA, A); LAdd(PrB, B);
        If A = Sn^[I].A Then LAdd(PrNum, K) Else LAdd(PrNum, 0);
        A := B;
        While (A < E) And (CT.P^[A] = 32) Do Inc(A);
      Until A >= E;
    End;
  If PaneTop > MaxI(0, PrS.N - PaneRows) Then PaneTop := MaxI(0, PrS.N - PaneRows);
End;

Function PaneHeader : String;
Var S : String;
Begin
  S := 'R'#130'sum'#130;
  If SumValid Then
  Begin
    S := S + ' : ' + IStr(NChosen) + ' phrase';
    If NChosen > 1 Then S := S + 's';
    S := S + ' sur ' + IStr(NS) + ' (' + Pct1(NChosen, NS) + ' %) - ' + AlgoName[AlgoSel] + ', ' + LangFr[ALang];
    If LangSel < 0 Then S := S + ' (auto)';
  End;
  PaneHeader := S;
End;

Procedure RenderPane;
Var R, Y, X, I, U, Bg : LongInt; S : String; Act : Boolean;
Begin
  ClipTo(PvX1, PvY1, PvX2, PvY2);
  Act := Foc = 1;
  { en-tete }
  If Act Then FBar(PvX1, PvY1, PvX2, PvY1 + HdH - 1, kNavy) Else Raised(PvX1, PvY1, PvX2, PvY1 + HdH - 1);
  If Act Then OutBold(PvX1 + 6, PvY1 + 2, Fit(PaneHeader, PvX2 - PvX1 - 12), kWhite, -1)
  Else OutBold(PvX1 + 6, PvY1 + 2, Fit(PaneHeader, PvX2 - PvX1 - 12), kBlack, -1);
  Sunken(PvX1, PlY1, PvSX - 1, PvY2, kWhite);
  ClipTo(PvX1 + 1, PlY1 + 1, PvSX - 2, PvY2 - 1);
  If Not SumValid Then
  Begin
    If SumStale And (DocLen > 0) Then
    Begin
      If AutoSum And (LastGenMs < 2000) Then S := 'Le texte a chang'#130' : le r'#130'sum'#130' sera refait dans un instant...'
      Else S := 'Le texte a chang'#130' : appuyez sur F5 pour refaire le r'#130'sum'#130'.';
    End
    Else If DocLen = 0 Then S := 'Le r'#130'sum'#130' du document appara'#140'tra ici.'
    Else S := 'Appuyez sur F5 (R'#130'sum'#130' - G'#130'n'#130'rer) pour r'#130'sumer le document.';
    OutTxt(PvX1 + 6, PlY1 + 4, Fit(S, PvSX - PvX1 - 12), kGray, -1);
  End
  Else If NChosen = 0 Then
    OutTxt(PvX1 + 6, PlY1 + 4, Fit('Aucune phrase dans le document.', PvSX - PvX1 - 12), kGray, -1)
  Else
  Begin
    Y := PlY1 + 3;
    R := PaneTop;
    While (R < PrS.N) And (Y < PvY2) Do
    Begin
      I := PrS.P^[R];
      If I = FocSent Then
      Begin
        If Act Then Bg := kNavy Else Bg := kCyan;
        FBar(PvX1 + 2, Y, PvSX - 3, Y + 15, Bg);
      End
      Else Bg := -1;
      If PrNum.P^[R] > 0 Then
      Begin
        S := IStr(PrNum.P^[R]) + '.';
        While Length(S) < 3 Do S := ' ' + S;
        If (I = FocSent) And Act Then OutBold(PvX1 + 4, Y, S, kWhite, -1) Else OutBold(PvX1 + 4, Y, S, kNavy, -1);
      End;
      X := PvX1 + 4 + 4 * 8;
      For U := PrA.P^[R] To PrB.P^[R] - 1 Do
      Begin
        If (I = FocSent) And Act Then DrawCell(X, Y, CT.P^[U], kWhite, -1, 8, 16, False)
        Else DrawCell(X, Y, CT.P^[U], kBlack, -1, 8, 16, False);
        X := X + 8;
      End;
      Y := Y + 16;
      Inc(R);
    End;
  End;
  ClipTo(PvSX, PlY1, PvSX + ScrW - 1, PvY2);
  PaintVScroll(PvSX, PlY1, PvY2, PaneTop, MaxI(0, PrS.N - PaneRows), PaneRows);
End;

{ --- barre d'etat --- }

Function PosText : String;
Var L, C, I : LongInt;
Begin
  L := 1;
  For I := 0 To Cur - 1 Do
    If DocT^[I] = 13 Then Inc(L);
  I := Cur;
  While (I > 0) And (DocT^[I - 1] <> 13) Do Dec(I);
  C := Cur - I + 1;
  PosText := 'Lig. ' + IStr(L) + ', col. ' + IStr(C);
End;

{ section enfoncee de la barre d'etat, de droite a gauche : rend le bord
  gauche }
Function StSeg(XR : LongInt; S : String) : LongInt;
Var X, Y : LongInt;
Begin
  Y := CH - SbH;
  X := XR - Length(S) * 8 - 6;
  Sunken(X - 6, Y + 2, XR, CH - 3, kSilver);
  OutTxt(X, Y + 2, S, kBlack, -1);
  StSeg := X - 10;
End;

{ section S, ou sa forme courte T si la place manque (rien si aucune ne
  tient) }
Function StSeg2(XR : LongInt; S, T : String) : LongInt;
Begin
  If XR - Length(S) * 8 - 22 >= 4 Then StSeg2 := StSeg(XR, S)
  Else If (T <> '') And (XR - Length(T) * 8 - 22 >= 4) Then StSeg2 := StSeg(XR, T)
  Else StSeg2 := XR;
End;

Procedure RenderStatus;
Var X, Y, Pg : LongInt; S, T : String;
Begin
  Y := CH - SbH;
  ClipTo(0, Y, CW - 1, CH - 1);
  Raised(0, Y, CW - 1, CH - 1);
  X := StSeg(CW - 4, PosText);
  If (StatusMsg <> '') And ((TbHot >= 0) Or (KTicks < MsgUntil)) Then
  Begin
    OutTxt(6, Y + 2, Fit(StatusMsg, X - 10), kBlack, -1);
    Exit;
  End;
  X := StSeg2(X, AlgoName[AlgoSel] + ', ' + LoStr(Copy(LangFr[ALang], 1, 1)) + Copy(LangFr[ALang], 2, 20),
              AlgoName[AlgoSel]);
  If SumValid Then
  Begin
    S := 'Retenues : ' + IStr(NChosen) + ' (' + Pct1(NChosen, NS) + ' %)';
    T := IStr(NChosen) + ' (' + Pct1(NChosen, NS) + ' %)';
    X := StSeg2(X, S, T);
    S := IStr(NS) + ' phrase';
    If NS > 1 Then S := S + 's';
    T := IStr(NS) + ' phr., ' + IStr(WIds.N) + ' mots';
    S := S + ', ' + IStr(WIds.N) + ' mots';
    X := StSeg2(X, S, T);
  End
  Else If SumStale And (DocLen > 0) Then X := StSeg2(X, 'R'#130'sum'#130' '#133' refaire', '');
  { page du curseur }
  If RwS.N > 0 Then
  Begin
    Pg := 1;
    While (Pg < NPages) And (RwY.P^[RowOf(Cur)] >= PageTop(Pg)) Do Inc(Pg);
    S := 'Page ' + IStr(Pg) + '/' + IStr(NPages);
    If X - 6 >= Length(S) * 8 Then OutTxt(6, Y + 2, S, kBlack, -1);
  End;
End;

Procedure RenderSplit;
Begin
  If Not ShowPane Then Exit;
  ClipTo(SpX1, SpY1, SpX2, SpY2);
  FBar(SpX1, SpY1, SpX2, SpY2, kSilver);
  If PaneRight Then
  Begin
    VLine(SpX1, SpY1, SpY2, kWhite); VLine(SpX2, SpY1, SpY2, kGray);
  End
  Else
  Begin
    HLine(SpX1, SpX2, SpY1, kWhite); HLine(SpX1, SpX2, SpY2, kGray);
  End;
End;

Procedure Render;
Begin
  If Fb = Nil Then Exit;
  TqN := 0;
  ClipAll;
  FBar(0, 0, CW - 1, CH - 1, kSilver);
  If ShowTb Then RenderToolbar;
  If ShowRuler Then RenderRuler;
  RenderDoc;
  RenderSplit;
  If ShowPane Then RenderPane;
  If ShowStatus Then RenderStatus;
  ClipAll;
  NeedRender := False;
End;

Procedure Redraw;
Begin
  NeedRender := True;
  Dummy := WinInvalidateRect(Client, 0, 0);
End;

Procedure Paint(H : LongInt);
Var Hps, K : LongInt; Rc : Array[0..3] Of LongInt; P : Array[0..7] Of LongInt; Q : Array[0..1] Of LongInt;
Begin
  Hps := WinBeginPaint(H, 0, LongInt(@Rc));
  If (Rc[2] <= Rc[0]) Or (Rc[3] <= Rc[1]) Then
  Begin
    Rc[0] := 0; Rc[1] := 0; Rc[2] := CW; Rc[3] := CH;
  End;
  If NeedRender Then Render;
  If Fb <> Nil Then
  Begin
    P[0] := Rc[0]; P[1] := Rc[1]; P[2] := Rc[2]; P[3] := Rc[3];
    P[4] := Rc[0]; P[5] := Rc[1]; P[6] := Rc[2]; P[7] := Rc[3];
    Dummy := GpiDrawBits(Hps, LongInt(Fb), LongInt(@Bmi), 4, LongInt(@P), $CC, 0);
    If (FontH = 0) And (TqN > 0) Then
    Begin
      Dummy := GpiCreateLogColorTable(Hps, 0, 3, 0, 0, 0);
      For K := 0 To TqN - 1 Do
      Begin
        Dummy := GpiSetColor(Hps, PalRgb(TqC[K]));
        Q[0] := TqX[K]; Q[1] := CH - TqY[K] - 13;
        Dummy := GpiCharStringAt(Hps, LongInt(@Q), Length(TqS[K]), LongInt(@TqS[K][1]));
      End;
    End;
  End;
  Dummy := WinEndPaint(Hps);
End;

{ --- disposition --- }

Procedure Layout;
Var Y, PaneW, PaneH : LongInt;
Begin
  Y := 0;
  If ShowTb Then Y := TbH;
  RulerY := Y;
  If ShowRuler Then Y := Y + RlH;
  MainY := Y;
  If ShowStatus Then MainB := CH - SbH - 1 Else MainB := CH - 1;
  If SplitPct < 30 Then SplitPct := 30;
  If SplitPct > 85 Then SplitPct := 85;
  DvX1 := 0; DvY1 := MainY; DvX2 := CW - 1; DvY2 := MainB;
  If ShowPane Then
  Begin
    If PaneRight Then
    Begin
      PaneW := MaxI(160, CW * (100 - SplitPct) Div 100);
      DvX2 := CW - PaneW - SplW - 1;
      SpX1 := DvX2 + 1; SpX2 := SpX1 + SplW - 1; SpY1 := RulerY; SpY2 := MainB;
      PvX1 := SpX2 + 1; PvX2 := CW - 1; PvY1 := RulerY; PvY2 := MainB;
    End
    Else
    Begin
      PaneH := MaxI(HdH + 40, (MainB - MainY + 1) * (100 - SplitPct) Div 100);
      DvY2 := MainB - PaneH - SplW;
      SpX1 := 0; SpX2 := CW - 1; SpY1 := DvY2 + 1; SpY2 := SpY1 + SplW - 1;
      PvX1 := 0; PvX2 := CW - 1; PvY1 := SpY2 + 1; PvY2 := MainB;
    End;
    PlY1 := PvY1 + HdH;
    PvSX := PvX2 - ScrW + 1;
    PaneRows := MaxI(1, (PvY2 - PlY1 - 4) Div 16);
  End;
  DvSX := DvX2 - ScrW + 1;
  Relayout;
  If ShowPane Then BuildPane;
End;

{ ==================================================================== }
{ Boites de dialogue                                                    }
{ ==================================================================== }

Const
  MaxDf = 14;
  dfEdit = 0; dfCheck = 1; dfCombo = 2; dfLabel = 3;
  ID_OK = 1; ID_CANCEL = 2; ID_EF = 20; ID_LIST = 21;
  { couleurs de PM (controles et boites) }
  pmBlack = -1; pmWhite = -2; pmGray = 8; pmSilver = 15;

Var
  DgFrame, DgClient, DgN, DgW, DgH : LongInt;
  DgDone, DgOk : Boolean;
  DfKind, DfH : Array[0..MaxDf - 1] Of LongInt;
  DfLab, DfVal, DfCh : Array[0..MaxDf - 1] Of String;
  TxtBuf : Array[0..511] Of Byte;
  { boites a liste (Ouvrir, Enregistrer sous) }
  MwFr, MwCl, MwEnd, MwEf, MwLb, MwDl : LongInt;
  FdDir, FdMask, FdRes : String;
  FdN : LongInt;
  FdItem : Array[0..299] Of String[64];
  FindBuf : Array[0..4095] Of Byte;

Procedure PutZ(S : String);
Var K : LongInt;
Begin
  For K := 1 To Length(S) Do TxtBuf[K - 1] := Ord(S[K]);
  TxtBuf[Length(S)] := 0;
End;

Function WinText(H : LongInt) : String;
Var B : Array[0..299] Of Byte; N, K : LongInt; S : String;
Begin
  S := '';
  N := WinQueryWindowText(H, 255, LongInt(@B));
  If N > 255 Then N := 255;
  For K := 0 To N - 1 Do
  Begin
    If B[K] = 0 Then Break;
    S := S + Chr(B[K]);
  End;
  WinText := S;
End;

Procedure Msg(S : String);
Begin
  Inc(InDlg);
  Dummy := WinMessageBox(HWND_DESKTOP, Frame, Z(S), Z2(AppTitle), 0, MB_OK Or MB_INFORMATION Or MB_MOVEABLE);
  Dec(InDlg);
End;

Procedure MsgErr(S : String);
Begin
  Inc(InDlg);
  Dummy := WinMessageBox(HWND_DESKTOP, Frame, Z(S), Z2(AppTitle), 0, MB_OK Or MB_ERROR Or MB_MOVEABLE);
  Dec(InDlg);
End;

Function Ask3(S : String) : LongInt;
Begin
  Inc(InDlg);
  Ask3 := WinMessageBox(HWND_DESKTOP, Frame, Z(S), Z2(AppTitle), 0, MB_YESNOCANCEL Or MB_QUERY Or MB_MOVEABLE);
  Dec(InDlg);
End;

{ texte long (aide) : boite de message }
Procedure ShowBuf(Title : String; Var B : TUBuf);
Begin
  If B.Len > 3800 Then B.Len := 3800;
  BufAddC(B, 0);
  Inc(InDlg);
  Dummy := WinMessageBox(HWND_DESKTOP, Frame, LongInt(B.P), Z2(Title), 0, MB_OK Or MB_INFORMATION Or MB_MOVEABLE);
  Dec(InDlg);
  Dec(B.Len);
End;

{ --- formulaire (libelles, champs, cases, listes) --- }

Function DfY(K : LongInt) : LongInt;
Begin
  DfY := 14 + K * 30;
End;

Function DlgProc(H, Msg_, Mp1, Mp2 : LongInt) : LongInt;
Var P, Fl, Vk, K, X, F : LongInt; Rc, Tr : Array[0..3] Of LongInt;
Begin
  DlgProc := 0;
  Case Msg_ Of
    WM_PAINT :
      Begin
        P := WinBeginPaint(H, 0, 0);
        Dummy := WinQueryWindowRect(H, LongInt(@Rc));
        Dummy := WinFillRect(P, LongInt(@Rc), pmSilver);
        For K := 0 To DgN - 1 Do
          If (DfKind[K] = dfEdit) Or (DfKind[K] = dfCombo) Or (DfKind[K] = dfLabel) Then
          Begin
            PutZ(DfLab[K]);
            Tr[0] := 14; Tr[1] := DgH - DfY(K) - 20; Tr[2] := DgW - 12; Tr[3] := Tr[1] + 18;
            If DfKind[K] <> dfLabel Then Tr[2] := 250;
            Dummy := WinDrawText(P, -1, LongInt(@TxtBuf), LongInt(@Tr), pmBlack, pmSilver, 0);
          End;
        Dummy := WinEndPaint(P);
      End;
    WM_COMMAND :
      Begin
        If Lo16(Mp1) = ID_OK Then
        Begin
          For K := 0 To DgN - 1 Do
            Case DfKind[K] Of
              dfEdit : DfVal[K] := WinText(DfH[K]);
              dfCheck : DfVal[K] := IStr(WinSendMsg(DfH[K], BM_QUERYCHECK, 0, 0) And 1);
              dfCombo :
                Begin
                  X := WinSendMsg(DfH[K], LM_QUERYSELECTION, $FFFF, 0);
                  If (X < 0) Or (X > 1000) Then X := 0;
                  DfVal[K] := IStr(X);
                End;
            End;
          DgOk := True;
        End;
        DgDone := True;
      End;
    WM_CHAR :
      Begin
        Fl := Lo16(Mp1); Vk := Hi16(Mp2);
        If ((Fl And KC_KEYUP) = 0) And ((Fl And KC_VIRTUALKEY) <> 0) And ((Vk = VK_TAB) Or (Vk = VK_BACKTAB)) Then
        Begin
          F := WinQueryFocus(HWND_DESKTOP);
          X := -1;
          For K := 0 To DgN - 1 Do If DfH[K] = F Then X := K;
          Repeat
            If (Vk = VK_BACKTAB) Or ((Fl And KC_SHIFT) <> 0) Then Dec(X) Else Inc(X);
            If X < 0 Then X := DgN - 1;
            If X >= DgN Then X := 0;
          Until DfKind[X] <> dfLabel;
          Dummy := WinSetFocus(HWND_DESKTOP, DfH[X]);
        End
        Else If ((Fl And KC_KEYUP) = 0) And ((Fl And KC_VIRTUALKEY) <> 0) And ((Vk = VK_ENTER) Or (Vk = VK_NEWLINE)) Then
          Dummy := WinPostMsg(H, WM_COMMAND, ID_OK, 0)
        Else If ((Fl And KC_KEYUP) = 0) And ((Fl And KC_VIRTUALKEY) <> 0) And (Vk = VK_ESC) Then DgDone := True
        Else DlgProc := WinDefWindowProc(H, Msg_, Mp1, Mp2);
      End;
    WM_CLOSE : DgDone := True;
  Else
    DlgProc := WinDefWindowProc(H, Msg_, Mp1, Mp2);
  End;
End;

Procedure DlgReset;
Var K : LongInt;
Begin
  DgN := 0;
  For K := 0 To MaxDf - 1 Do
  Begin
    DfLab[K] := ''; DfVal[K] := ''; DfCh[K] := ''; DfH[K] := 0; DfKind[K] := dfEdit;
  End;
End;

Procedure DlgAdd(Kind : LongInt; L_, V, Ch : String);
Begin
  If DgN >= MaxDf Then Exit;
  DfKind[DgN] := Kind; DfLab[DgN] := L_; DfVal[DgN] := V; DfCh[DgN] := Ch;
  Inc(DgN);
End;

Procedure DlgEdit(L_, V : String);
Begin
  DlgAdd(dfEdit, L_, V, '');
End;

Procedure DlgCheck(L_ : String; B : Boolean);
Begin
  If B Then DlgAdd(dfCheck, L_, '1', '') Else DlgAdd(dfCheck, L_, '0', '');
End;

{ choix separes par | ; V : indice du choix }
Procedure DlgCombo(L_, Choices : String; V : LongInt);
Begin
  DlgAdd(dfCombo, L_, IStr(V), Choices);
End;

Procedure DlgLabel(L_ : String);
Begin
  DlgAdd(dfLabel, L_, '', '');
End;

Function DlgBool(K : LongInt) : Boolean;
Begin
  DlgBool := DfVal[K] = '1';
End;

Function DlgInt(K : LongInt) : LongInt;
Var V, E : LongInt;
Begin
  Val(TrimS(DfVal[K]), V, E);
  If E <> 0 Then V := 0;
  DlgInt := V;
End;

Procedure CenterDlg(Fr, W, H : LongInt);
Var Rc : Array[0..3] Of LongInt; Fw, Fh, Sw, Sh : LongInt;
Begin
  Rc[0] := 0; Rc[1] := 0; Rc[2] := W; Rc[3] := H;
  Dummy := WinCalcFrameRect(Fr, LongInt(@Rc), 0);
  Fw := Rc[2] - Rc[0]; Fh := Rc[3] - Rc[1];
  Sw := WinQuerySysValue(HWND_DESKTOP, 20); Sh := WinQuerySysValue(HWND_DESKTOP, 21);
  Dummy := WinSetWindowPos(Fr, HWND_TOP, MaxI(0, (Sw - Fw) Div 2), MaxI(0, (Sh - Fh) Div 2), Fw, Fh,
                           SWP_SIZE Or SWP_MOVE Or SWP_ZORDER Or SWP_SHOW Or SWP_ACTIVATE);
End;

{ boite de dialogue modale ; rend True si OK }
Function DlgRun(Title, OkS : String) : Boolean;
Var Fl, K, Y, St, A : LongInt; Q : Array[0..7] Of LongInt; S, Itm : String; Ff : Boolean;
Begin
  DlgRun := False;
  DgW := 560;
  DgH := DfY(DgN) + 52;
  Fl := FCF_TITLEBAR Or FCF_SYSMENU Or FCF_DLGBORDER;
  DgClient := 0;
  DgFrame := WinCreateStdWindow(HWND_DESKTOP, 0, LongInt(@Fl), Z('SUMYDLG'), Z2(Title), 0, 0, 0, LongInt(@DgClient));
  If DgFrame = 0 Then Exit;
  Inc(InDlg);
  For K := 0 To DgN - 1 Do
  Begin
    Y := DgH - DfY(K) - 24;
    Case DfKind[K] Of
      dfEdit :
        Begin
          DfH[K] := WinCreateWindow(DgClient, WC_ENTRYFIELD, Z(DfVal[K]), WS_VISIBLE Or WS_TABSTOP Or ES_AUTOSCROLL Or
                                    ES_MARGIN, 260, Y, DgW - 274, 20, DgClient, HWND_TOP, 10 + K, 0, 0);
          Dummy := WinSendMsg(DfH[K], EM_SETTEXTLIMIT, 250, 0);
          Dummy := WinSendMsg(DfH[K], EM_SETSEL, Length(DfVal[K]) Shl 16, 0);
        End;
      dfCheck :
        Begin
          DfH[K] := WinCreateWindow(DgClient, WC_BUTTON, Z(DfLab[K]), WS_VISIBLE Or WS_TABSTOP Or BS_AUTOCHECKBOX, 14, Y,
                                    DgW - 28, 22, DgClient, HWND_TOP, 10 + K, 0, 0);
          A := pmSilver;
          Dummy := WinSetPresParam(DfH[K], 4, 4, LongInt(@A));
          If DfVal[K] = '1' Then Dummy := WinSendMsg(DfH[K], BM_SETCHECK, 1, 0);
        End;
      dfCombo :
        Begin
          DfH[K] := WinCreateWindow(DgClient, WC_COMBOBOX, 0, WS_VISIBLE Or WS_TABSTOP Or 4, 260, Y, DgW - 274, 22,
                                    DgClient, HWND_TOP, 10 + K, 0, 0);
          S := DfCh[K] + '|';
          St := 1;
          For A := 1 To Length(S) Do
            If S[A] = '|' Then
            Begin
              Itm := Copy(S, St, A - St);
              Dummy := WinSendMsg(DfH[K], LM_INSERTITEM, $FFFF, Z(Itm));
              St := A + 1;
            End;
          Dummy := WinSendMsg(DfH[K], LM_SELECTITEM, DlgInt(K), 1);
        End;
    End;
  End;
  Dummy := WinCreateWindow(DgClient, WC_BUTTON, Z(OkS), WS_VISIBLE Or WS_TABSTOP Or BS_PUSHBUTTON Or BS_DEFAULT,
                           DgW - 252, 10, 130, 26, DgClient, HWND_TOP, ID_OK, 0, 0);
  Dummy := WinCreateWindow(DgClient, WC_BUTTON, Z('Annuler'), WS_VISIBLE Or WS_TABSTOP Or BS_PUSHBUTTON,
                           DgW - 112, 10, 100, 26, DgClient, HWND_TOP, ID_CANCEL, 0, 0);
  CenterDlg(DgFrame, DgW, DgH);
  Dummy := WinSetActiveWindow(HWND_DESKTOP, DgFrame);
  Ff := False;
  For K := 0 To DgN - 1 Do
    If (Not Ff) And (DfKind[K] <> dfLabel) Then
    Begin
      Dummy := WinSetFocus(HWND_DESKTOP, DfH[K]);
      Ff := True;
    End;
  Dummy := WinEnableWindow(Frame, 0);
  DgDone := False; DgOk := False;
  While Not DgDone Do
  Begin
    If WinGetMsg(Hab, LongInt(@Q), 0, 0, 0) = 0 Then
    Begin
      DgDone := True;
      Dummy := WinPostMsg(Client, WM_CLOSE, 0, 0);
    End
    Else Dummy := WinDispatchMsg(Hab, LongInt(@Q));
  End;
  Dummy := WinEnableWindow(Frame, 1);
  Dummy := WinDestroyWindow(DgFrame);
  DgFrame := 0;
  Dummy := WinSetActiveWindow(HWND_DESKTOP, Frame);
  Dummy := WinSetFocus(HWND_DESKTOP, Client);
  Dec(InDlg);
  DlgRun := DgOk;
End;

{ --- boites a liste : Ouvrir, Enregistrer sous --- }

Function MwOpen(Cls, Title : String; W, H : LongInt) : Boolean;
Var Fl : LongInt;
Begin
  Fl := FCF_TITLEBAR Or FCF_SYSMENU Or FCF_DLGBORDER;
  MwCl := 0;
  MwFr := WinCreateStdWindow(HWND_DESKTOP, 0, LongInt(@Fl), Z(Cls), Z2(Title), 0, 0, 0, LongInt(@MwCl));
  MwOpen := MwFr <> 0;
  If MwFr <> 0 Then CenterDlg(MwFr, W, H);
End;

Function MwRun(Focus : LongInt) : LongInt;
Var Q : Array[0..7] Of LongInt;
Begin
  Inc(InDlg);
  Dummy := WinEnableWindow(Frame, 0);
  Dummy := WinSetActiveWindow(HWND_DESKTOP, MwFr);
  If Focus <> 0 Then Dummy := WinSetFocus(HWND_DESKTOP, Focus);
  MwEnd := 0;
  While MwEnd = 0 Do
    If WinGetMsg(Hab, LongInt(@Q), 0, 0, 0) = 0 Then MwEnd := ID_CANCEL
    Else Dummy := WinDispatchMsg(Hab, LongInt(@Q));
  MwRun := MwEnd;
  Dec(InDlg);
End;

Procedure MwClose;
Begin
  Dummy := WinEnableWindow(Frame, 1);
  Dummy := WinSetActiveWindow(HWND_DESKTOP, Frame);
  Dummy := WinSetFocus(HWND_DESKTOP, Client);
  Dummy := WinDestroyWindow(MwFr);
  MwFr := 0;
End;

Function MwCtl(Cls, Txt : LongInt; Style, X, Y, W, H, Id : LongInt) : LongInt;
Begin
  MwCtl := WinCreateWindow(MwCl, Cls, Txt, Style Or WS_VISIBLE, X, Y, W, H, MwCl, HWND_TOP, Id, 0, 0);
End;

Procedure GrayCtl(H : LongInt);
Var C : LongInt;
Begin
  C := pmSilver;
  Dummy := WinSetPresParam(H, 4, 4, LongInt(@C));
End;

Procedure MwPaint(H : LongInt);
Var P : LongInt; Rc : Array[0..3] Of LongInt;
Begin
  P := WinBeginPaint(H, 0, 0);
  Dummy := WinQueryWindowRect(H, LongInt(@Rc));
  Dummy := WinFillRect(P, LongInt(@Rc), pmSilver);
  Dummy := WinEndPaint(P);
End;

{ Entree = OK, Echap = Annuler }
Function MwKey(H, Msg_, Mp1, Mp2 : LongInt) : LongInt;
Var Fl, Vk : LongInt;
Begin
  Fl := Lo16(Mp1); Vk := Hi16(Mp2);
  MwKey := 1;
  If ((Fl And KC_KEYUP) = 0) And ((Fl And KC_VIRTUALKEY) <> 0) And ((Vk = VK_ENTER) Or (Vk = VK_NEWLINE)) Then
    Dummy := WinPostMsg(H, WM_COMMAND, ID_OK, 0)
  Else If ((Fl And KC_KEYUP) = 0) And ((Fl And KC_VIRTUALKEY) <> 0) And (Vk = VK_ESC) Then MwEnd := ID_CANCEL
  Else MwKey := WinDefWindowProc(H, Msg_, Mp1, Mp2);
End;

Function FdMatch(N, M : String) : Boolean;
Var I, J, SI, SJ : LongInt;
Begin
  N := UpStr(N); M := UpStr(M);
  I := 1; J := 1; SI := 0; SJ := 0;
  While I <= Length(N) Do
  Begin
    If (J <= Length(M)) And ((M[J] = '?') Or (M[J] = N[I])) Then Begin Inc(I); Inc(J); End
    Else If (J <= Length(M)) And (M[J] = '*') Then Begin SJ := J; SI := I; Inc(J); End
    Else If SJ > 0 Then Begin J := SJ + 1; Inc(SI); I := SI; End
    Else
    Begin
      FdMatch := False;
      Exit;
    End;
  End;
  While (J <= Length(M)) And (M[J] = '*') Do Inc(J);
  FdMatch := J > Length(M);
End;

Function MaskOk(S : String) : Boolean;
Var M, P : String; K : LongInt; R : Boolean;
Begin
  { plusieurs masques separes par ; }
  M := FdMask + ';';
  R := False;
  P := '';
  For K := 1 To Length(M) Do
    If M[K] = ';' Then
    Begin
      If (P <> '') And ((P = '*.*') Or FdMatch(S, TrimS(P))) Then R := True;
      P := '';
    End
    Else P := P + M[K];
  MaskOk := R;
End;

Procedure FdAdd(S : String);
Begin
  If FdN > 299 Then Exit;
  FdItem[FdN] := S;
  Inc(FdN);
  Dummy := WinSendMsg(MwLb, LM_INSERTITEM, -1, Z(S));
End;

Procedure FdFill;
Var H, N, Rc, Off, A, K, Pass : LongInt; S : String;
Begin
  Dummy := WinSendMsg(MwLb, LM_DELETEALL, 0, 0);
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
          Else If ((A And $10) = 0) And MaskOk(S) Then FdAdd(S);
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
  Dummy := WinSetWindowText(MwDl, Z(FdDir + FdMask));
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

{ nom choisi (champ ou liste) : True si la boite est finie }
Function FdChoose(S : String) : Boolean;
Var H, N, A : LongInt;
Begin
  FdChoose := False;
  S := TrimS(S);
  If S = '' Then Exit;
  If (S[1] = '[') And (S[Length(S)] = ']') Then
  Begin
    FdEnter(Copy(S, 2, Length(S) - 2));
    Exit;
  End;
  If (Pos('*', S) > 0) Or (Pos('?', S) > 0) Then
  Begin
    FdMask := S;
    FdFill;
    Exit;
  End;
  If (Length(S) = 2) And (S[2] = ':') Then S := S + '\';
  If (Pos(':', S) = 0) And (S[1] <> '\') Then S := FdDir + S
  Else If S[1] = '\' Then S := Copy(FdDir, 1, 2) + S;
  If S[Length(S)] = '\' Then
  Begin
    FdDir := S;
    FdFill;
    Exit;
  End;
  H := -1; N := 1;
  If DosFindFirst(Z(S), LongInt(@H), $37, LongInt(@FindBuf), SizeOf(FindBuf), LongInt(@N), 1) = 0 Then
  Begin
    A := RdB(LongInt(@FindBuf) + 24);
    Dummy := DosFindClose(H);
    If (A And $10) <> 0 Then
    Begin
      FdDir := S + '\';
      FdFill;
      Exit;
    End;
  End;
  FdRes := S;
  FdChoose := True;
End;

Function FileProc(H, Msg_, Mp1, Mp2 : LongInt) : LongInt;
Var I : LongInt;
Begin
  FileProc := 0;
  Case Msg_ Of
    WM_PAINT : MwPaint(H);
    WM_CONTROL :
      If Lo16(Mp1) = ID_LIST Then
      Begin
        I := WinSendMsg(MwLb, LM_QUERYSELECTION, -1, 0);
        If (I >= 0) And (I < FdN) Then
        Begin
          If Hi16(Mp1) = LN_ENTER Then
          Begin
            If FdChoose(FdItem[I]) Then MwEnd := ID_OK;
          End
          Else If Hi16(Mp1) = LN_SELECT Then
            If FdItem[I][1] <> '[' Then Dummy := WinSetWindowText(MwEf, Z(FdItem[I]));
        End;
      End;
    WM_COMMAND :
      If Lo16(Mp1) = ID_OK Then
      Begin
        If FdChoose(WinText(MwEf)) Then MwEnd := ID_OK;
      End
      Else If Lo16(Mp1) = ID_CANCEL Then MwEnd := ID_CANCEL;
    WM_CHAR : FileProc := MwKey(H, Msg_, Mp1, Mp2);
    WM_CLOSE : MwEnd := ID_CANCEL;
  Else
    FileProc := WinDefWindowProc(H, Msg_, Mp1, Mp2);
  End;
End;

{ boite Ouvrir ou Enregistrer sous ; Name : nom propose, recoit le nom
  complet choisi ; Mask : masque des fichiers }
Function FileDialog(Title, OkS, Mask : String; Var Name : String) : Boolean;
Var W, H, C : LongInt; S : String;
Begin
  FileDialog := False;
  W := 460; H := 340;
  If Not MwOpen('SUMYFILE', Title, W, H) Then Exit;
  C := MwCtl(WC_STATIC, Z('Nom du fichier :'), SS_TEXT Or DT_VCENTER, 10, H - 28, W - 20, 20, 10);
  GrayCtl(C);
  MwEf := MwCtl(WC_ENTRYFIELD, 0, WS_TABSTOP Or ES_AUTOSCROLL Or ES_MARGIN, 10, H - 52, W - 20, 20, ID_EF);
  Dummy := WinSendMsg(MwEf, EM_SETTEXTLIMIT, 250, 0);
  C := MwCtl(WC_STATIC, Z('R'#130'pertoire :'), SS_TEXT Or DT_VCENTER, 10, H - 78, 100, 20, 11);
  GrayCtl(C);
  MwDl := MwCtl(WC_STATIC, 0, SS_TEXT Or DT_VCENTER, 110, H - 78, W - 120, 20, 12);
  GrayCtl(MwDl);
  MwLb := MwCtl(WC_LISTBOX, 0, WS_TABSTOP, 10, 44, W - 20, H - 44 - 86, ID_LIST);
  Dummy := MwCtl(WC_BUTTON, Z(OkS), WS_TABSTOP Or BS_PUSHBUTTON Or BS_DEFAULT, W - 228, 8, 116, 26, ID_OK);
  Dummy := MwCtl(WC_BUTTON, Z('Annuler'), WS_TABSTOP Or BS_PUSHBUTTON, W - 104, 8, 96, 26, ID_CANCEL);
  FdMask := Mask;
  FdDir := DirPart(Name);
  If FdDir = '' Then FdDir := WorkDir;
  S := NameOf(Name);
  FdFill;
  Dummy := WinSetWindowText(MwEf, Z(S));
  Dummy := WinSendMsg(MwEf, EM_SETSEL, Length(S) Shl 16, 0);
  FdRes := '';
  If MwRun(MwEf) = ID_OK Then
  Begin
    Name := FdRes;
    FileDialog := True;
  End;
  MwClose;
End;

{ ==================================================================== }
{ Menus                                                                 }
{ ==================================================================== }

Var
  MStkN : Array[0..7] Of LongInt;
  MDep : LongInt;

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
  If MenuLen = 0 Then MDep := 0;
  MenuOpen := MenuLen;
  MStkN[MDep] := 0;
  Inc(MDep);
  MW(0); MW(0); MW(0);
End;

Procedure MenuClose(H : LongInt);
Var Count : LongInt;
Begin
  Count := 0;
  If MDep > 0 Then
  Begin
    Dec(MDep);
    Count := MStkN[MDep];
  End;
  MenuT[H] := (MenuLen - H) And 255; MenuT[H + 1] := ((MenuLen - H) Shr 8) And 255;
  MenuT[H + 4] := Count And 255; MenuT[H + 5] := (Count Shr 8) And 255;
End;

Procedure MnItem(Style, Attr, Id : LongInt; S : String);
Var K : LongInt;
Begin
  If MDep > 0 Then Inc(MStkN[MDep - 1]);
  MW(Style); MW(Attr); MW(Id);
  If (Style And MIS_SEPARATOR) = 0 Then
  Begin
    For K := 1 To Length(S) Do MB(Ord(S[K]));
    MB(0);
  End;
End;

Procedure It(Id : LongInt; S : String);
Begin
  MnItem(MIS_TEXT, 0, Id, S);
End;

Procedure ItA(Id, Attr : LongInt; S : String);
Begin
  MnItem(MIS_TEXT, Attr, Id, S);
End;

Procedure Sep;
Begin
  MnItem(MIS_SEPARATOR, 0, 0, '');
End;

Function Chk(B : Boolean) : LongInt;
Begin
  If B Then Chk := MIA_CHECKED Else Chk := 0;
End;

Procedure SetCheck(Id : LongInt; On_ : Boolean);
Begin
  If MenuHw = 0 Then Exit;
  If On_ Then Dummy := WinSendMsg(MenuHw, MM_SETITEMATTR, Id Or $10000, MIA_CHECKED Or (MIA_CHECKED Shl 16))
  Else Dummy := WinSendMsg(MenuHw, MM_SETITEMATTR, Id Or $10000, MIA_CHECKED);
End;

Procedure MenuGray(Id : LongInt; Off : Boolean);
Var V : LongInt;
Begin
  If MenuHw = 0 Then Exit;
  If Off Then V := MIA_DISABLED Else V := 0;
  Dummy := WinSendMsg(MenuHw, MM_SETITEMATTR, Id Or $10000, MIA_DISABLED Or (V Shl 16));
End;

Function AlgoLabel(K : LongInt) : String;
Var R : String;
Begin
  Case K Of
    0 : R := '~Luhn (mots significatifs group'#130's)';
    1 : R := '~Edmundson (indices, mots cl'#130's, place)';
    2 : R := 'L~SA (analyse s'#130'mantique latente)';
    3 : R := '~TextRank (recouvrement des mots)';
    4 : R := 'Le~xRank (similarit'#130' tf-idf)';
    5 : R := 'Sum~Basic (probabilit'#130' des mots)';
    6 : R := '~KL-Sum (divergence de Kullback-Leibler)';
    7 : R := '~R'#130'duction (liens entre phrases)';
  Else
    R := '~Hasard (phrases au hasard)';
  End;
  AlgoLabel := R + #9 + AlgoKey[K];
End;

Procedure AlgoItems;
Var K : LongInt;
Begin
  For K := 0 To NAlgo - 1 Do ItA(cmAlgo0 + K, Chk(K = AlgoSel), AlgoLabel(K));
End;

Procedure LangItems;
Var K : LongInt; S : String;
Begin
  ItA(cmLangAuto, Chk(LangSel < 0), '~D'#130'tection automatique');
  Sep;
  For K := 0 To NLang - 1 Do
  Begin
    S := LangFr[K];
    Case K Of
      0 : S := '~' + S;
      1 : S := '~' + S;
      2 : S := 'Allema~nd';
      3 : S := '~' + S;
      4 : S := '~' + S;
      5 : S := '~' + S;
      6 : S := 'N'#130'e~rlandais';
      7 : S := 'Tch'#138'~que';
      8 : S := 'Sl~ovaque';
    End;
    ItA(cmLang0 + K, Chk(K = LangSel), S + #9 + LangKey[K]);
  End;
End;

Procedure BuildMenu;
Var H0, H1, H2 : LongInt;
Begin
  MenuLen := 0;
  H0 := MenuOpen;
  MnItem(MIS_TEXT Or MIS_SUBMENU, 0, 80, '~Fichier');
  H1 := MenuOpen;
  It(cmNew, '~Nouveau' + #9 + 'Ctrl+N');
  It(cmOpen, '~Ouvrir...' + #9 + 'Ctrl+O');
  Sep;
  It(cmSave, '~Enregistrer' + #9 + 'Ctrl+S');
  It(cmSaveAs, 'Enregistrer ~sous...');
  Sep;
  It(cmSaveSum, 'Enregistrer le ~r'#130'sum'#130'...' + #9 + 'Ctrl+R');
  It(cmExport, 'E~xporter en HTML...' + #9 + 'Ctrl+E');
  Sep;
  MnItem(MIS_TEXT Or MIS_SUBMENU, 0, 86, '~Codage des fichiers');
  H2 := MenuOpen;
  ItA(cmEncU8, Chk(FileEnc = 0), '~UTF-8');
  ItA(cmEncBom, Chk(FileEnc = 1), 'UTF-8 avec ~BOM');
  ItA(cmEnc850, Chk(FileEnc = 2), '~Page de codes 850');
  MenuClose(H2);
  Sep;
  It(cmQuit, '~Quitter' + #9 + 'F3');
  MenuClose(H1);
  MnItem(MIS_TEXT Or MIS_SUBMENU, 0, 81, '~Edition');
  H1 := MenuOpen;
  It(cmUndo, '~Annuler' + #9 + 'Ctrl+Z');
  Sep;
  It(cmCut, 'Co~uper' + #9 + 'Ctrl+X');
  It(cmCopy, '~Copier' + #9 + 'Ctrl+C');
  It(cmPaste, 'C~oller' + #9 + 'Ctrl+V');
  It(cmDel, '~Supprimer' + #9 + 'Suppr');
  Sep;
  It(cmSelAll, '~Tout s'#130'lectionner' + #9 + 'Ctrl+A');
  Sep;
  It(cmFind, '~Rechercher...' + #9 + 'Ctrl+F');
  It(cmFindNext, 'Rechercher le sui~vant' + #9 + 'F8');
  Sep;
  It(cmCopySum, 'Cop~ier le r'#130'sum'#130 + #9 + 'Ctrl+Maj+C');
  It(cmJoin, 'Re~joindre les lignes coup'#130'es');
  ItA(cmAutoJoin, Chk(AutoJoin), 'Rejoindre les lignes '#133' l''ouvertur~e');
  MenuClose(H1);
  MnItem(MIS_TEXT Or MIS_SUBMENU, 0, 82, '~R'#130'sum'#130);
  H1 := MenuOpen;
  It(cmGen, '~G'#130'n'#130'rer le r'#130'sum'#130 + #9 + 'F5');
  Sep;
  MnItem(MIS_TEXT Or MIS_SUBMENU, 0, 83, '~Algorithme');
  H2 := MenuOpen;
  AlgoItems;
  MenuClose(H2);
  MnItem(MIS_TEXT Or MIS_SUBMENU, 0, 84, '~Langue');
  H2 := MenuOpen;
  LangItems;
  MenuClose(H2);
  It(cmLength, 'Lo~ngueur du r'#130'sum'#130'...' + #9 + 'F6');
  It(cmCues, '~Mots d''Edmundson...');
  Sep;
  ItA(cmHilite, Chk(ShowHL), '~Surligner les phrases retenues' + #9 + 'F9');
  ItA(cmAuto, Chk(AutoSum), 'Mise '#133' jour a~utomatique');
  Sep;
  It(cmNextSent, 'Phrase retenue sui~vante' + #9 + 'F7');
  It(cmPrevSent, 'Phrase retenue ~pr'#130'c'#130'dente' + #9 + 'Maj+F7');
  MenuClose(H1);
  MnItem(MIS_TEXT Or MIS_SUBMENU, 0, 85, '~Affichage');
  H1 := MenuOpen;
  ItA(cmToolbar, Chk(ShowTb), '~Barre d''outils');
  ItA(cmRuler, Chk(ShowRuler), '~R'#138'gle');
  ItA(cmStatusBar, Chk(ShowStatus), 'Barre d'''#130'~tat');
  Sep;
  ItA(cmPane, Chk(ShowPane), '~Volet du r'#130'sum'#130 + #9 + 'Ctrl+Maj+R');
  ItA(cmPaneRight, Chk(PaneRight), 'Volet '#133' ~droite');
  It(cmFocus, 'Passer '#133' l''a~utre volet' + #9 + 'Ctrl+Tab');
  Sep;
  MnItem(MIS_TEXT Or MIS_SUBMENU, 0, 87, '~Zoom');
  H2 := MenuOpen;
  ItA(cmZoom0, Chk(ZoomI = 0), '~75 %');
  ItA(cmZoom0 + 1, Chk(ZoomI = 1), '~100 %');
  ItA(cmZoom0 + 2, Chk(ZoomI = 2), '1~25 %');
  ItA(cmZoom0 + 3, Chk(ZoomI = 3), '1~50 %');
  ItA(cmZoom0 + 4, Chk(ZoomI = 4), '20~0 %');
  Sep;
  It(cmZoomIn, '~Agrandir');
  It(cmZoomOut, '~R'#130'duire');
  MenuClose(H2);
  Sep;
  It(cmStats, '~Statistiques...');
  MenuClose(H1);
  MnItem(MIS_TEXT Or MIS_SUBMENU, 0, 88, 'A~ide');
  H1 := MenuOpen;
  It(cmHelp, '~Index de l''aide' + #9 + 'F1');
  It(cmAlgoHelp, '~Algorithmes de r'#130'sum'#130);
  It(cmCmdLine, '~Ligne de commande');
  Sep;
  It(cmAbout, 'A ~propos de R'#130'sum'#130' automatique...');
  MenuClose(H1);
  MenuClose(H0);
  MenuHw := WinCreateMenu(Frame, LongInt(@MenuT));
End;

Procedure SyncMenu;
Var K : LongInt;
Begin
  For K := 0 To NAlgo - 1 Do SetCheck(cmAlgo0 + K, K = AlgoSel);
  SetCheck(cmLangAuto, LangSel < 0);
  For K := 0 To NLang - 1 Do SetCheck(cmLang0 + K, K = LangSel);
  For K := 0 To NZoom - 1 Do SetCheck(cmZoom0 + K, K = ZoomI);
  SetCheck(cmHilite, ShowHL); SetCheck(cmAuto, AutoSum); SetCheck(cmAutoJoin, AutoJoin);
  SetCheck(cmToolbar, ShowTb); SetCheck(cmRuler, ShowRuler); SetCheck(cmStatusBar, ShowStatus);
  SetCheck(cmPane, ShowPane); SetCheck(cmPaneRight, PaneRight);
  SetCheck(cmEncU8, FileEnc = 0); SetCheck(cmEncBom, FileEnc = 1); SetCheck(cmEnc850, FileEnc = 2);
End;

Procedure InitMenu(Id : LongInt);
Begin
  Case Id Of
    80 :
      Begin
        MenuGray(cmSaveSum, Not SumValid Or (NChosen = 0));
        MenuGray(cmExport, DocLen = 0);
      End;
    81 :
      Begin
        MenuGray(cmUndo, Not UndoOk);
        MenuGray(cmCut, Not HasSel);
        MenuGray(cmCopy, Not HasSel And Not ((Foc = 1) And SumValid And (NChosen > 0)));
        MenuGray(cmFindNext, FindS = '');
        MenuGray(cmCopySum, Not SumValid Or (NChosen = 0));
      End;
    82 :
      Begin
        MenuGray(cmGen, DocLen = 0);
        MenuGray(cmNextSent, Not SumValid Or (NChosen = 0));
        MenuGray(cmPrevSent, Not SumValid Or (NChosen = 0));
      End;
    85 : MenuGray(cmPaneRight, Not ShowPane);
  End;
  SyncMenu;
End;

Procedure ShowPopup(X, Y : LongInt);
Begin
  If CtxMenu <> 0 Then Dummy := WinDestroyWindow(CtxMenu);
  CtxMenu := WinCreateMenu(HWND_DESKTOP, LongInt(@MenuT));
  If CtxMenu <> 0 Then Dummy := WinPopupMenu(Client, Client, CtxMenu, X, CH - 1 - Y, 0, 0);
End;

{ liste sous une case de la barre d'outils }
Procedure AlgoPopup(X, Y : LongInt);
Var H : LongInt;
Begin
  MenuLen := 0;
  H := MenuOpen;
  AlgoItems;
  MenuClose(H);
  ShowPopup(X, Y);
End;

Procedure LengthPopup(X, Y : LongInt);
Var H : LongInt;
Begin
  MenuLen := 0;
  H := MenuOpen;
  ItA(300, Chk(LenSpec = ''), '20 % (par ~d'#130'faut, comme sumy)');
  Sep;
  ItA(301, Chk(LenSpec = '1'), '~1 phrase');
  ItA(302, Chk(LenSpec = '3'), '~3 phrases');
  ItA(303, Chk(LenSpec = '5'), '~5 phrases');
  ItA(304, Chk(LenSpec = '10'), '1~0 phrases');
  Sep;
  ItA(305, Chk(LenSpec = '10%'), '10 ~%');
  ItA(306, Chk(LenSpec = '30%'), '30 %');
  ItA(307, Chk(LenSpec = '50%'), '50 %');
  Sep;
  It(cmLength, '~Autre longueur...' + #9 + 'F6');
  MenuClose(H);
  ShowPopup(X, Y);
End;

Procedure TbAdd(Cmd, Ico, W : LongInt; Txt, Tip : String);
Begin
  If NTb >= MaxTb Then Exit;
  TbCmd[NTb] := Cmd; TbIco[NTb] := Ico; TbTxt[NTb] := Txt; TbTip[NTb] := Tip;
  If Cmd = 0 Then TbW[NTb] := 6
  Else If W > 0 Then TbW[NTb] := W
  Else If Txt <> '' Then TbW[NTb] := 30 + Length(Txt) * 8
  Else TbW[NTb] := 24;
  If NTb = 0 Then TbX[NTb] := 4 Else TbX[NTb] := TbX[NTb - 1] + TbW[NTb - 1] + 2;
  Inc(NTb);
End;

Procedure ToolbarInit;
Begin
  NTb := 0; TbDown := -1; TbHot := -1;
  TbAdd(cmNew, 1, 0, '', 'Nouveau document (Ctrl+N)');
  TbAdd(cmOpen, 2, 0, '', 'Ouvrir un fichier texte (Ctrl+O)');
  TbAdd(cmSave, 3, 0, '', 'Enregistrer le document (Ctrl+S)');
  TbAdd(0, 0, 0, '', '');
  TbAdd(cmCut, 4, 0, '', 'Couper (Ctrl+X)');
  TbAdd(cmCopy, 5, 0, '', 'Copier (Ctrl+C)');
  TbAdd(cmPaste, 6, 0, '', 'Coller (Ctrl+V)');
  TbAdd(0, 0, 0, '', '');
  TbAdd(cmGen, 7, 0, 'R'#130'sumer', 'G'#130'n'#130'rer le r'#130'sum'#130' (F5)');
  TbAdd(cmAlgo0, 0, 104, '', 'Algorithme du r'#130'sum'#130);
  TbAdd(cmLength, 0, 104, '', 'Longueur du r'#130'sum'#130' (F6)');
  TbAdd(cmHilite, 8, 0, '', 'Surligner les phrases retenues (F9)');
  TbAdd(cmPane, 9, 0, '', 'Afficher ou cacher le volet du r'#130'sum'#130);
  TbAdd(0, 0, 0, '', '');
  TbAdd(cmSaveSum, 10, 0, '', 'Enregistrer le r'#130'sum'#130' (Ctrl+R)');
  TbAdd(cmExport, 11, 0, '', 'Exporter en HTML (Ctrl+E)');
  TbAdd(0, 0, 0, '', '');
  TbAdd(cmHelp, 12, 0, '', 'Aide (F1)');
End;

{ ==================================================================== }
{ Reglages (SUMY.INI)                                                   }
{ ==================================================================== }

Function B01(B : Boolean) : String;
Begin
  If B Then B01 := '1' Else B01 := '0';
End;

Procedure SaveIni;
Var B : TUBuf;
Begin
  If IniPath = '' Then Exit;
  BufInit(B);
  BufAdd(B, '[Sumy]'#13#10);
  BufAdd(B, 'Algorithm=' + AlgoKey[AlgoSel] + #13#10);
  If LangSel < 0 Then BufAdd(B, 'Language=auto'#13#10) Else BufAdd(B, 'Language=' + LangKey[LangSel] + #13#10);
  BufAdd(B, 'Length=' + LenSpec + #13#10);
  BufAdd(B, 'Highlight=' + B01(ShowHL) + #13#10 + 'Auto=' + B01(AutoSum) + #13#10 + 'Join=' + B01(AutoJoin) + #13#10);
  BufAdd(B, 'Toolbar=' + B01(ShowTb) + #13#10 + 'Ruler=' + B01(ShowRuler) + #13#10 + 'Status=' + B01(ShowStatus) + #13#10);
  BufAdd(B, 'Pane=' + B01(ShowPane) + #13#10 + 'PaneRight=' + B01(PaneRight) + #13#10);
  BufAdd(B, 'Zoom=' + IStr(ZoomV[ZoomI]) + #13#10 + 'Split=' + IStr(SplitPct) + #13#10);
  BufAdd(B, 'Encoding=' + IStr(FileEnc) + #13#10);
  BufAdd(B, 'Bonus=' + CueFile[0] + #13#10 + 'Stigma=' + CueFile[1] + #13#10 + 'Null=' + CueFile[2] + #13#10);
  BufAdd(B, 'Dir=' + WorkDir + #13#10);
  Dummy := Ord(WriteAll(IniPath, B.P, B.Len));
  BufFree(B);
End;

Procedure LoadIni;
Var P : PUBytes; N, I, E, V, K2 : LongInt; L, K, S : String;
Begin
  P := ReadWhole(IniPath, N);
  If P = Nil Then Exit;
  L := '';
  For I := 0 To N Do
  Begin
    If (I = N) Or (P^[I] = 10) Or (P^[I] = 13) Then
    Begin
      E := Pos('=', L);
      If E > 0 Then
      Begin
        K := UpStr(TrimS(Copy(L, 1, E - 1))); S := TrimS(Copy(L, E + 1, 255));
        Val(S, V, E);
        If (K = 'ALGORITHM') And (AlgoIndex(S) >= 0) Then AlgoSel := AlgoIndex(S)
        Else If (K = 'LANGUAGE') And (LangIndex(S) >= -1) Then LangSel := LangIndex(S)
        Else If (K = 'LENGTH') And ((S = '') Or (CountOfLength(S, 100) >= 0)) Then LenSpec := S
        Else If K = 'HIGHLIGHT' Then ShowHL := S = '1'
        Else If K = 'AUTO' Then AutoSum := S = '1'
        Else If K = 'JOIN' Then AutoJoin := S = '1'
        Else If K = 'TOOLBAR' Then ShowTb := S = '1'
        Else If K = 'RULER' Then ShowRuler := S = '1'
        Else If K = 'STATUS' Then ShowStatus := S = '1'
        Else If K = 'PANE' Then ShowPane := S = '1'
        Else If K = 'PANERIGHT' Then PaneRight := S = '1'
        Else If (K = 'ZOOM') And (E = 0) Then
        Begin
          For K2 := 0 To NZoom - 1 Do
            If ZoomV[K2] = V Then ZoomI := K2;
        End
        Else If (K = 'SPLIT') And (E = 0) And (V >= 30) And (V <= 85) Then SplitPct := V
        Else If (K = 'ENCODING') And (E = 0) And (V >= 0) And (V <= 2) Then FileEnc := V
        Else If K = 'BONUS' Then CueFile[0] := S
        Else If K = 'STIGMA' Then CueFile[1] := S
        Else If K = 'NULL' Then CueFile[2] := S
        Else If (K = 'DIR') And (S <> '') Then WorkDir := S;
      End;
      L := '';
    End
    Else If Length(L) < 250 Then L := L + Chr(P^[I]);
  End;
  FreeMem(P, N + 4);
End;

{ ==================================================================== }
{ Document : edition                                                    }
{ ==================================================================== }

Procedure SetMsg(S : String);
Begin
  StatusMsg := S;
  MsgUntil := KTicks + 6000;
End;

Procedure SetTitle;
Var S : String;
Begin
  If DocPath = '' Then S := '(sans titre)' Else S := NameOf(DocPath);
  If DocDirty Then S := S + ' *';
  Dummy := WinSetWindowText(Frame, Z(AppTitle + ' - ' + S));
End;

Function DocRoom(N : LongInt) : Boolean;
Var NC : LongInt; Q : PULongs;
Begin
  DocRoom := True;
  If N <= DocCap Then Exit;
  If N > MaxDoc + 1 Then
  Begin
    DocRoom := False;
    Exit;
  End;
  NC := DocCap * 2;
  While NC < N Do NC := NC * 2;
  If NC > MaxDoc + 1 Then NC := MaxDoc + 1;
  GetMem(Q, NC * 4);
  If Q = Nil Then
  Begin
    DocRoom := False;
    Exit;
  End;
  If DocLen > 0 Then Move(DocT^[0], Q^[0], DocLen * 4);
  FreeMem(DocT, DocCap * 4);
  DocT := Q; DocCap := NC;
End;

{ texte U[0..N-1] dans le document (remplace tout) }
Procedure DocSet(U : PULongs; N : LongInt);
Begin
  If N > MaxDoc Then N := MaxDoc;
  If Not DocRoom(N + 1) Then N := 0;
  If N > 0 Then Move(U^[0], DocT^[0], N * 4);
  DocLen := N;
  If Cur > N Then Cur := N;
  Anc := -1;
End;

{ le resume ne correspond plus au texte }
Procedure Touched;
Begin
  If Not DocDirty Then
  Begin
    DocDirty := True;
    SetTitle;
  End;
  SumValid := False;
  SumStale := True;
  FocSent := -1;
  LastEdit := KTicks;
End;

Procedure ShowCaret;
Var R, Y, H : LongInt;
Begin
  If RwS.N = 0 Then Exit;
  R := RowOf(Cur);
  Y := RwY.P^[R]; H := RwH.P^[R];
  If Y < TopY Then TopY := MaxI(0, Y - 4)
  Else If Y + H > TopY + ViewH Then TopY := MinI(MaxTop, Y + H - ViewH + 4);
End;

Procedure SetTop(V : LongInt);
Begin
  If V > MaxTop Then V := MaxTop;
  If V < 0 Then V := 0;
  If V <> TopY Then
  Begin
    TopY := V;
    Redraw;
  End;
End;

{ apres une modification : rangees, curseur, dessin }
Procedure Changed;
Begin
  Relayout;
  ShowCaret;
  If ShowPane Then BuildPane;
  Redraw;
End;

{ --- annuler (comme le Bloc-notes : un second Annuler retablit) --- }

Procedure Snap;
Begin
  If Group Then Exit;
  If UndoT <> Nil Then FreeMem(UndoT, (UndoLen + 1) * 4);
  UndoLen := DocLen;
  GetMem(UndoT, (UndoLen + 1) * 4);
  If UndoT = Nil Then
  Begin
    UndoOk := False;
    Exit;
  End;
  If UndoLen > 0 Then Move(DocT^[0], UndoT^[0], UndoLen * 4);
  UndoCur := Cur;
  UndoOk := True;
End;

Procedure Undo;
Var Q : PULongs; N, C : LongInt;
Begin
  If Not UndoOk Then Exit;
  N := DocLen; C := Cur;
  GetMem(Q, (N + 1) * 4);
  If Q = Nil Then Exit;
  If N > 0 Then Move(DocT^[0], Q^[0], N * 4);
  DocSet(UndoT, UndoLen);
  Cur := MinI(UndoCur, DocLen);
  FreeMem(UndoT, (UndoLen + 1) * 4);
  UndoT := Q; UndoLen := N; UndoCur := C;
  Group := False;
End;

{ supprime la selection ; True s'il y en avait une }
Function DelSel : Boolean;
Var A, B : LongInt;
Begin
  DelSel := False;
  If Not HasSel Then
  Begin
    Anc := -1;
    Exit;
  End;
  SelRange(A, B);
  If B < DocLen Then Move(DocT^[B], DocT^[A], (DocLen - B) * 4);
  DocLen := DocLen - (B - A);
  Cur := A; Anc := -1;
  Touched;
  DelSel := True;
End;

Procedure InsU(U : PULongs; N : LongInt);
Var Room : LongInt;
Begin
  If N <= 0 Then Exit;
  Room := MaxDoc - DocLen;
  If N > Room Then
  Begin
    N := Room;
    Dummy := WinAlarm(HWND_DESKTOP, 2);
  End;
  If (N <= 0) Or Not DocRoom(DocLen + N + 1) Then Exit;
  If Cur < DocLen Then Move(DocT^[Cur], DocT^[Cur + N], (DocLen - Cur) * 4);
  Move(U^[0], DocT^[Cur], N * 4);
  DocLen := DocLen + N;
  Cur := Cur + N;
  Touched;
End;

Procedure InsChar(U : LongInt);
Var A : Array[0..0] Of LongInt;
Begin
  A[0] := U;
  InsU(@A, 1);
End;

Function IsWordCh(U : LongInt) : Boolean;
Begin
  IsWordCh := ((U >= Ord('0')) And (U <= Ord('9'))) Or ((U >= Ord('A')) And (U <= Ord('Z'))) Or
              ((U >= Ord('a')) And (U <= Ord('z'))) Or ((U >= $C0) And (U <> $D7) And (U <> $F7) And (U < $2000)) Or
              (U = Ord('''')) Or (U = Ord('-')) Or (U = $2019);
End;

Procedure WordAt(P : LongInt; Var A, B : LongInt);
Begin
  A := P; B := P;
  While (A > 0) And IsWordCh(DocT^[A - 1]) Do Dec(A);
  While (B < DocLen) And IsWordCh(DocT^[B]) Do Inc(B);
End;

{ lignes coupees d'un paragraphe : une ligne d'au moins 40 caracteres
  suivie d'une ligne non vide (qui ne commence pas par une puce) est
  jointe a la suivante par une espace ; Apply False : compte seulement }
Function JoinLines(Apply : Boolean) : LongInt;
Var LS, LE, NE, N, K, U, MaxLen : LongInt; Join : Boolean;
Begin
  N := 0; MaxLen := 0;
  LE := -1;
  Repeat
    LS := LE + 1;
    LE := LineEnd(LS);
    If LE - LS > MaxLen Then MaxLen := LE - LS;
    If LE < DocLen Then
    Begin
      NE := LineEnd(LE + 1);
      Join := (LE - LS >= 40) And Not LineBlank(LS, LE) And Not LineBlank(LE + 1, NE);
      If Join Then
      Begin
        K := LE + 1;
        While (K < NE) And IsWs(DocT^[K]) Do Inc(K);
        U := DocT^[K];
        If (U = Ord('-')) Or (U = Ord('*')) Or (U = $2022) Or (U = Ord('>')) Then Join := False;
      End;
      If Join Then
      Begin
        Inc(N);
        If Apply Then DocT^[LE] := 32;
      End;
    End;
  Until LE >= DocLen;
  If (Not Apply) And (MaxLen > 100) Then N := 0;
  JoinLines := N;
End;

{ --- presse-papiers (CF_TEXT en page 850 ; copie Unicode gardee) --- }

Procedure CopyCps(Src : PULongs; A, B : LongInt);
Var T : PUBytes; I, N, P, C : LongInt;
Begin
  If B <= A Then Exit;
  If ClipU <> Nil Then FreeMem(ClipU, (ClipN + 1) * 4);
  ClipN := B - A;
  GetMem(ClipU, (ClipN + 1) * 4);
  If ClipU = Nil Then
  Begin
    ClipN := 0;
    Exit;
  End;
  Move(Src^[A], ClipU^[0], ClipN * 4);
  N := ClipN * 2 + 16;
  GetMem(T, N);
  If T = Nil Then Exit;
  P := 0;
  ClipKey := '';
  For I := A To B - 1 Do
  Begin
    C := Src^[I];
    If C = 13 Then
    Begin
      T^[P] := 13; T^[P + 1] := 10; Inc(P, 2);
    End
    Else
    Begin
      T^[P] := To850(C);
      Inc(P);
    End;
  End;
  T^[P] := 0;
  For I := 0 To MinI(P, 200) - 1 Do ClipKey := ClipKey + Chr(T^[I]);
  If WinOpenClipbrd(Hab) <> 0 Then
  Begin
    Dummy := WinEmptyClipbrd(Hab);
    Dummy := WinSetClipbrdData(Hab, LongInt(T), 1, $400);
    Dummy := WinCloseClipbrd(Hab);
  End;
  FreeMem(T, N);
End;

Procedure CopySel;
Var A, B : LongInt;
Begin
  SelRange(A, B);
  If B > A Then CopyCps(DocT, A, B);
End;

{ le resume (une phrase par ligne) dans OutA }
Procedure SummaryCps;
Var I, K : LongInt;
Begin
  OutA.N := 0;
  If Not SumValid Then Exit;
  For I := 0 To NS - 1 Do
    If Chosen^[I] <> 0 Then
    Begin
      For K := Sn^[I].A To Sn^[I].B - 1 Do LAdd(OutA, CT.P^[K]);
      LAdd(OutA, 13);
    End;
End;

Procedure CopySummary;
Begin
  SummaryCps;
  If OutA.N > 0 Then
  Begin
    CopyCps(OutA.P, 0, OutA.N);
    SetMsg('R'#130'sum'#130' copi'#130' dans le presse-papiers (' + IStr(NChosen) + ' phrases).');
  End;
End;

Procedure Paste;
Var A, N, I, C, V : LongInt; Q : PULongs; S : String; Ok : Boolean;
Begin
  If WinOpenClipbrd(Hab) = 0 Then Exit;
  A := WinQueryClipbrdData(Hab, 1);
  If A <> 0 Then
  Begin
    N := 0;
    While (N < MaxDoc) And (RdB(A + N) <> 0) Do Inc(N);
    { le texte est-il celui que Resume automatique a copie ? (garde l'Unicode) }
    S := '';
    For I := 0 To MinI(N, 200) - 1 Do S := S + Chr(RdB(A + I));
    Ok := (ClipU <> Nil) And (S = ClipKey);
    Group := False; Snap;
    Dummy := Ord(DelSel);
    If Ok Then InsU(ClipU, ClipN)
    Else
    Begin
      GetMem(Q, (N + 1) * 4);
      If Q <> Nil Then
      Begin
        C := 0;
        For I := 0 To N - 1 Do
        Begin
          V := RdB(A + I);
          If (V = 10) Or (V = 26) Then Continue;
          If V >= 128 Then V := U850[V];
          Q^[C] := V;
          Inc(C);
        End;
        InsU(Q, C);
        FreeMem(Q, (N + 1) * 4);
      End;
    End;
  End;
  Dummy := WinCloseClipbrd(Hab);
End;

{ ==================================================================== }
{ Resume                                                                }
{ ==================================================================== }

{ marques du surlignage : 1 phrase retenue, 2 phrase montree }
Procedure BuildMarks;
Var I, K : LongInt;
Begin
  If HlCap < DocLen + 1 Then
  Begin
    If HlMark <> Nil Then FreeMem(HlMark, HlCap);
    HlCap := DocLen + 1024;
    GetMem(HlMark, HlCap);
    If HlMark = Nil Then
    Begin
      HlCap := 0;
      Exit;
    End;
  End;
  FillChar(HlMark^[0], HlCap, 0);
  If Not SumValid Then Exit;
  For I := 0 To NS - 1 Do
    If (Chosen^[I] <> 0) Or (I = FocSent) Then
      For K := Sn^[I].DA To MinI(Sn^[I].DB, DocLen) - 1 Do
        If I = FocSent Then HlMark^[K] := 2 Else HlMark^[K] := 1;
End;

Procedure Generate(Explicit : Boolean);
Var T0, I : LongInt; Ok : Boolean; S : String;
Begin
  SumStale := False;
  If DocLen = 0 Then
  Begin
    SumValid := False;
    BuildPane;
    Redraw;
    Exit;
  End;
  Dummy := WinSetPointer(HWND_DESKTOP, WinQuerySysPointer(HWND_DESKTOP, SPTR_WAIT, 0));
  { un calcul long n'est fait que sur demande (F5), apres confirmation }
  If Explicit Then CostLimitMs := 5000 Else CostLimitMs := 2000;
  T0 := KTicks;
  Ok := Summarize(AlgoSel, LenSpec, LangSel);
  If (Not Ok) And TooLong And Explicit Then
  Begin
    Dummy := WinSetPointer(HWND_DESKTOP, WinQuerySysPointer(HWND_DESKTOP, SPTR_ARROW, 0));
    Inc(InDlg);
    I := WinMessageBox(HWND_DESKTOP, Frame, Z('Le r'#130'sum'#130' ' + AlgoName[AlgoSel] + ' de ce document (' + IStr(NS) +
                       ' phrases) prendra environ ' + IStr((EstMs + 999) Div 1000) + ' secondes, pendant lesquelles ' +
                       'le bureau ne r'#130'pondra pas.'#10#10'Voulez-vous continuer ?'), Z2(AppTitle), 0,
                       MB_YESNO Or MB_QUERY Or MB_MOVEABLE);
    Dec(InDlg);
    If I = MBID_YES Then
    Begin
      Dummy := WinSetPointer(HWND_DESKTOP, WinQuerySysPointer(HWND_DESKTOP, SPTR_WAIT, 0));
      CostLimitMs := 0;
      T0 := KTicks;
      Ok := Summarize(AlgoSel, LenSpec, LangSel);
    End
    Else EngErr := '';
  End;
  T0 := KTicks - T0;
  LastGenMs := T0;
  CostLimitMs := 0;
  Dummy := WinSetPointer(HWND_DESKTOP, WinQuerySysPointer(HWND_DESKTOP, SPTR_ARROW, 0));
  If (Not Ok) And TooLong And Not Explicit Then
  Begin
    { trop long pour la mise a jour automatique : F5 }
    SumValid := False;
    SumStale := True;
    LastGenMs := EstMs;
    BuildPane;
    SetMsg('Document long : appuyez sur F5 pour le r'#130'sum'#130' ' + AlgoName[AlgoSel] + ' (environ ' +
           IStr((EstMs + 999) Div 1000) + ' s).');
    Redraw;
    Exit;
  End;
  If Not Ok Then
  Begin
    If EngErr = '' Then
    Begin
      { calcul long refuse par l'utilisateur }
      SumValid := False;
      SumStale := True;
      LastGenMs := EstMs;
      BuildPane;
      Redraw;
      Exit;
    End;
    SumValid := False;
    BuildPane;
    If Explicit Then MsgErr(EngErr) Else SetMsg(EngErr);
    Redraw;
    Exit;
  End;
  SumValid := True;
  FocSent := -1;
  SumWords := 0;
  For I := 0 To NS - 1 Do
    If Chosen^[I] <> 0 Then SumWords := SumWords + Sn^[I].WN;
  BuildMarks;
  PaneTop := 0;
  BuildPane;
  S := 'R'#130'sum'#130' ' + AlgoName[AlgoSel] + ' : ' + IStr(NChosen) + ' phrase';
  If NChosen > 1 Then S := S + 's';
  S := S + ' sur ' + IStr(NS) + ' (' + IStr(T0) + ' ms)';
  If SnTrunc Then S := S + ' - seules les ' + IStr(MaxSent) + ' premi'#138'res phrases sont analys'#130'es';
  SetMsg(S);
  Redraw;
End;

{ montre la phrase I (du volet) dans le document }
Procedure ShowSentence(I : LongInt; Select : Boolean);
Var R, Y, K : LongInt;
Begin
  If (I < 0) Or (I >= NS) Or Not SumValid Then Exit;
  FocSent := I;
  BuildMarks;
  Cur := MinI(Sn^[I].DA, DocLen);
  If Select Then Anc := MinI(Sn^[I].DB, DocLen) Else Anc := -1;
  If Select Then
  Begin
    K := Anc; Anc := Cur; Cur := K;
  End;
  R := RowOf(Sn^[I].DA);
  Y := RwY.P^[R];
  If (Y < TopY) Or (Y + RwH.P^[R] > TopY + ViewH) Then TopY := MaxI(0, MinI(MaxTop, Y - ViewH Div 4));
  { rangee du volet }
  For K := 0 To PrS.N - 1 Do
    If (PrS.P^[K] = I) And (PrNum.P^[K] > 0) Then
    Begin
      If K < PaneTop Then PaneTop := K
      Else If K >= PaneTop + PaneRows Then PaneTop := K - PaneRows + 1;
      Break;
    End;
  WantX := -1;
  Redraw;
End;

{ phrase retenue suivante (Dir 1) ou precedente (Dir -1) }
Procedure NextChosen(Dir : LongInt);
Var I, P : LongInt;
Begin
  If Not SumValid Or (NChosen = 0) Then Exit;
  If FocSent >= 0 Then I := FocSent
  Else
  Begin
    { a partir du curseur }
    I := -1;
    P := 0;
    While (P < NS) And (Sn^[P].DA <= Cur) Do Inc(P);
    If Dir > 0 Then I := P - 1 Else I := P;
  End;
  Repeat
    I := I + Dir;
  Until (I < 0) Or (I >= NS) Or (Chosen^[I] <> 0);
  If (I < 0) Or (I >= NS) Then
  Begin
    Dummy := WinAlarm(HWND_DESKTOP, 0);
    Exit;
  End;
  ShowSentence(I, False);
End;

{ ==================================================================== }
{ Fichiers                                                              }
{ ==================================================================== }

Function AskSave : Boolean; Forward;

Procedure ResetDocState;
Begin
  Cur := 0; Anc := -1; TopY := 0; WantX := -1;
  LastGenMs := 0;
  UndoOk := False; Group := False;
  SumValid := False; SumStale := DocLen > 0; FocSent := -1;
  LastEdit := 0;
  PaneTop := 0;
End;

Procedure NewDoc;
Begin
  If Not AskSave Then Exit;
  DocLen := 0;
  DocPath := ''; DocEnc := '';
  DocDirty := False;
  ResetDocState;
  SumStale := False;
  Foc := 0;
  SetMsg('Nouveau document.');
  SetTitle;
  Layout;
  Redraw;
End;

Procedure LoadDoc(Name : String);
Var P : PUBytes; N, J : LongInt; Enc, S : String;
Begin
  P := ReadWhole(Name, N);
  If P = Nil Then
  Begin
    MsgErr('Impossible d''ouvrir ' + Name + '.');
    Exit;
  End;
  Enc := DecodeBytes(P, N);
  FreeMem(P, N + 4);
  DocSet(OutA.P, OutA.N);
  J := 0;
  If AutoJoin And (JoinLines(False) >= 3) Then J := JoinLines(True);
  DocPath := Name;
  If CanWrite(DirPart(Name)) Then WorkDir := DirPart(Name);
  DocEnc := Enc;
  If Enc = 'page 850' Then FileEnc := 2
  Else If Enc = 'UTF-8 (BOM)' Then FileEnc := 1
  Else If Enc = 'UTF-8' Then FileEnc := 0;
  DocDirty := False;
  ResetDocState;
  Foc := 0;
  S := NameOf(Name) + ' : ' + IStr(DocLen) + ' caract'#138'res (' + Enc + ')';
  If J > 0 Then S := S + ', ' + IStr(J) + ' lignes coup'#130'es rejointes';
  SetMsg(S + '.');
  SetTitle;
  SyncMenu;
  Layout;
  { la page commence un peu au-dessus du texte (marge du haut en partie
    cachee) }
  TopY := MinI(MaxTop, MaxI(0, PageTop(0) + MgT - 28));
  If AutoSum Then Generate(False);
  Redraw;
End;

{ texte U[0..N-1] dans un fichier (Enc : 0 UTF-8, 1 UTF-8 avec BOM, 2 page
  850), CR LF entre les lignes }
Function SaveCps(Name : String; U : PULongs; N, Enc : LongInt) : Boolean;
Var B : TUBuf; I, C : LongInt; S : String; Ok : Boolean;
Begin
  BufInit(B);
  If Enc = 1 Then
  Begin
    BufAddC(B, $EF); BufAddC(B, $BB); BufAddC(B, $BF);
  End;
  For I := 0 To N - 1 Do
  Begin
    C := U^[I];
    If C = 13 Then
    Begin
      BufAddC(B, 13); BufAddC(B, 10);
    End
    Else If Enc = 2 Then BufAddC(B, To850(C))
    Else
    Begin
      S := '';
      PutUtf8(S, C);
      BufAdd(B, S);
    End;
  End;
  If (N > 0) And (U^[N - 1] <> 13) Then
  Begin
    BufAddC(B, 13); BufAddC(B, 10);
  End;
  Ok := Not MemFail And WriteAll(Name, B.P, B.Len);
  BufFree(B);
  SaveCps := Ok;
End;

Function SaveDocAs : Boolean;
Var S : String;
Begin
  SaveDocAs := False;
  If DocPath = '' Then S := WorkDir + 'TEXTE.TXT' Else S := DocPath;
  If Not FileDialog('Enregistrer sous', 'Enregistrer', '*.TXT', S) Then Exit;
  If ExtOf(S) = '' Then S := S + '.TXT';
  If SaveCps(S, DocT, DocLen, FileEnc) Then
  Begin
    DocPath := S;
    WorkDir := DirPart(S);
    DocDirty := False;
    SetMsg('Document enregistr'#130' : ' + S);
    SetTitle;
    SaveDocAs := True;
  End
  Else MsgErr('Impossible d'''#130'crire ' + S + '.');
  Redraw;
End;

Function SaveDoc : Boolean;
Begin
  If DocPath = '' Then SaveDoc := SaveDocAs
  Else If SaveCps(DocPath, DocT, DocLen, FileEnc) Then
  Begin
    DocDirty := False;
    SetMsg('Document enregistr'#130' : ' + DocPath);
    SetTitle;
    Redraw;
    SaveDoc := True;
  End
  Else
  Begin
    MsgErr('Impossible d'''#130'crire ' + DocPath + '.');
    SaveDoc := False;
  End;
End;

Function AskSave : Boolean;
Var R : LongInt;
Begin
  AskSave := True;
  If Not DocDirty Or (DocLen = 0) Then Exit;
  R := Ask3('Le document a '#130't'#130' modifi'#130'.'#10'Voulez-vous l''enregistrer ?');
  If R = MBID_YES Then AskSave := SaveDoc
  Else If R <> MBID_NO Then AskSave := False;
End;

{ nom propose : R_ + nom du document (8.3) }
Function DefName(Prefix, E : String) : String;
Var S, B : String;
Begin
  If DocPath <> '' Then
  Begin
    B := NameOf(WithExt(DocPath, 'X'));
    B := Copy(B, 1, Length(B) - 2);
    S := DirPart(DocPath);
    If (S = '') Or Not CanWrite(S) Then S := WorkDir;
    DefName := S + Prefix + Copy(B, 1, 8 - Length(Prefix)) + '.' + E;
  End
  Else DefName := WorkDir + Prefix + 'TEXTE.' + E;
End;

Procedure SaveSummary;
Var S : String;
Begin
  If SumStale Or Not SumValid Then Generate(True);
  If Not SumValid Or (NChosen = 0) Then Exit;
  If SumPath <> '' Then S := SumPath Else S := DefName('R_', 'TXT');
  If Not FileDialog('Enregistrer le r'#130'sum'#130, 'Enregistrer', '*.TXT', S) Then Exit;
  If ExtOf(S) = '' Then S := S + '.TXT';
  SummaryCps;
  If SaveCps(S, OutA.P, OutA.N, FileEnc) Then
  Begin
    SumPath := S;
    WorkDir := DirPart(S);
    SetMsg('R'#130'sum'#130' enregistr'#130' : ' + S + ' (' + IStr(NChosen) + ' phrases).');
  End
  Else MsgErr('Impossible d'''#130'crire ' + S + '.');
  Redraw;
End;

{ --- export HTML --- }

Procedure HtmlCp(Var B : TUBuf; U : LongInt);
Var S : String;
Begin
  If U = Ord('<') Then BufAdd(B, '&lt;')
  Else If U = Ord('>') Then BufAdd(B, '&gt;')
  Else If U = Ord('&') Then BufAdd(B, '&amp;')
  Else If U = 9 Then BufAddC(B, 32)
  Else
  Begin
    S := '';
    PutUtf8(S, U);
    BufAdd(B, S);
  End;
End;

Function ExportHtml(Name : String) : Boolean;
Var B : TUBuf; I, K, LS, LE, NE, Kind, M : LongInt; Ok, PrevBlank, NextBlank, First, InMark : Boolean;
    T : String;
Begin
  BufInit(B);
  If DocPath <> '' Then T := NameOf(DocPath) Else T := 'sans titre';
  BufAdd(B, '<!DOCTYPE html>'#13#10'<html lang="fr"><head><meta charset="utf-8">'#13#10);
  BufAdd(B, '<title>' + S850Utf8('R'#130'sum'#130' - ') + T + '</title>'#13#10);
  BufAdd(B, '<style>body{font-family:serif;background:#808080;margin:0;padding:20px}');
  BufAdd(B, '.page{background:#fff;max-width:16cm;margin:0 auto 20px;padding:2.5cm;box-shadow:4px 4px #404040}');
  BufAdd(B, 'h1,h2,h3{font-family:sans-serif;color:#000080}mark{background:#ff0}');
  BufAdd(B, '.info{font-family:sans-serif;font-size:90%;color:#404040}ol li{margin-bottom:6px}</style>'#13#10);
  BufAdd(B, '</head><body>'#13#10'<div class="page">'#13#10);
  BufAdd(B, '<h1>' + S850Utf8('R'#130'sum'#130' automatique') + '</h1>'#13#10);
  BufAdd(B, '<p class="info">Document : ' + T + ' &mdash; ' + S850Utf8('algorithme ') + AlgoName[AlgoSel] +
            ' (' + AlgoKey[AlgoSel] + ') &mdash; ' + S850Utf8('langue : ' + LangFr[ALang]));
  If SumValid Then
    BufAdd(B, S850Utf8(' &mdash; ' + IStr(NChosen) + ' phrases retenues sur ' + IStr(NS) + ' (' + Pct1(NChosen, NS) +
              ' %)'));
  BufAdd(B, '</p>'#13#10);
  If SumValid And (NChosen > 0) Then
  Begin
    BufAdd(B, '<h2>' + S850Utf8('R'#130'sum'#130) + '</h2>'#13#10'<ol>'#13#10);
    For I := 0 To NS - 1 Do
      If Chosen^[I] <> 0 Then
      Begin
        BufAdd(B, '<li>');
        For K := Sn^[I].A To Sn^[I].B - 1 Do HtmlCp(B, CT.P^[K]);
        BufAdd(B, '</li>'#13#10);
      End;
    BufAdd(B, '</ol>'#13#10);
  End;
  BufAdd(B, '</div>'#13#10'<div class="page">'#13#10);
  { document : paragraphes, titres, phrases retenues surlignees }
  PrevBlank := True; First := True;
  LE := -1;
  Repeat
    LS := LE + 1;
    LE := LineEnd(LS);
    If LE >= DocLen Then NextBlank := True
    Else
    Begin
      NE := LineEnd(LE + 1);
      NextBlank := LineBlank(LE + 1, NE);
    End;
    If Not LineBlank(LS, LE) Then
    Begin
      Kind := LineKind(LS, LE, PrevBlank, NextBlank, First);
      First := False;
      If Kind = 2 Then BufAdd(B, '<h1>') Else If Kind = 1 Then BufAdd(B, '<h3>') Else BufAdd(B, '<p>');
      InMark := False;
      For K := LS To LE - 1 Do
      Begin
        M := 0;
        If SumValid And (HlMark <> Nil) And (K < HlCap) Then M := HlMark^[K];
        If (M <> 0) And Not InMark Then Begin BufAdd(B, '<mark>'); InMark := True; End;
        If (M = 0) And InMark Then Begin BufAdd(B, '</mark>'); InMark := False; End;
        HtmlCp(B, DocT^[K]);
      End;
      If InMark Then BufAdd(B, '</mark>');
      If Kind = 2 Then BufAdd(B, '</h1>') Else If Kind = 1 Then BufAdd(B, '</h3>') Else BufAdd(B, '</p>');
      BufAdd(B, #13#10);
      PrevBlank := False;
    End
    Else PrevBlank := True;
  Until LE >= DocLen;
  BufAdd(B, '</div>'#13#10'<p class="info" style="text-align:center;color:#fff">' +
            S850Utf8('R'#130'sum'#130' automatique pour OS2-Zero (SUMY ') + SumyVer + ', ' + S850Utf8('d'#130'p'#244't OCR-0)') +
            '</p>'#13#10'</body></html>'#13#10);
  Ok := Not MemFail And WriteAll(Name, B.P, B.Len);
  BufFree(B);
  ExportHtml := Ok;
End;

Procedure DoExport;
Var S : String;
Begin
  If SumStale And (DocLen > 0) Then Generate(True);
  S := DefName('', 'HTM');
  If Not FileDialog('Exporter en HTML', 'Exporter', '*.HTM;*.HTML', S) Then Exit;
  If ExtOf(S) = '' Then S := S + '.HTM';
  If ExportHtml(S) Then
  Begin
    WorkDir := DirPart(S);
    SetMsg('Page HTML export'#130'e : ' + S);
  End
  Else MsgErr('Impossible d'''#130'crire ' + S + '.');
  Redraw;
End;

{ ==================================================================== }
{ Boites : rechercher, longueur, mots d'Edmundson, statistiques, aide   }
{ ==================================================================== }

Function FoldU(U : LongInt) : LongInt;
Begin
  If (U >= Ord('A')) And (U <= Ord('Z')) Then U := U + 32
  Else If (U >= $C0) And (U <= $DE) And (U <> $D7) Then U := U + 32
  Else If (U >= $100) And (U < $180) And Not Odd(U) Then U := U + 1;
  FoldU := U;
End;

Procedure FindNext(Quiet : Boolean);
Var I, K, N, U, V, Start : LongInt; Ok : Boolean;
Begin
  If FindS = '' Then Exit;
  N := Length(FindS);
  Start := Cur;
  If HasSel Then Start := MaxI(Anc, Cur);
  For I := Start To DocLen - N Do
  Begin
    Ok := True;
    For K := 1 To N Do
    Begin
      U := DocT^[I + K - 1];
      V := Ord(FindS[K]);
      If V >= 128 Then V := U850[V];
      If Not FindCase Then
      Begin
        U := FoldU(U); V := FoldU(V);
      End;
      If U <> V Then
      Begin
        Ok := False;
        Break;
      End;
    End;
    If Ok Then
    Begin
      Anc := I; Cur := I + N;
      Group := False;
      Foc := 0;
      ShowCaret;
      Redraw;
      Exit;
    End;
  End;
  If Not Quiet Then Msg('Impossible de trouver '#174' ' + FindS + ' '#175' dans le document.');
End;

Procedure FindDialog;
Begin
  DlgReset;
  DlgEdit('Rechercher :', FindS);
  DlgCheck('Respecter les majuscules et les minuscules', FindCase);
  If Not DlgRun('Rechercher', 'Suivant') Then Exit;
  FindS := DfVal[0];
  FindCase := DlgBool(1);
  FindNext(False);
  Redraw;
End;

Procedure LengthDialog;
Var Mode, V, Code : LongInt; S : String;
Begin
  If LenSpec = '' Then
  Begin
    Mode := 0; S := '20';
  End
  Else If LenSpec[Length(LenSpec)] = '%' Then
  Begin
    Mode := 2; S := Copy(LenSpec, 1, Length(LenSpec) - 1);
  End
  Else
  Begin
    Mode := 1; S := LenSpec;
  End;
  DlgReset;
  DlgCombo('Longueur exprim'#130'e en :', 'Par d'#130'faut : 20 % des phrases|Nombre de phrases|' +
           'Pourcentage des phrases', Mode);
  DlgEdit('Valeur (phrases ou %) :', S);
  DlgLabel('Comme l''option --length de sumy : un nombre de phrases (N) ou un');
  DlgLabel('pourcentage (N%). Le r'#130'sum'#130' garde au moins une phrase.');
  If Not DlgRun('Longueur du r'#130'sum'#130, 'OK') Then Exit;
  Mode := DlgInt(0);
  S := TrimS(DfVal[1]);
  If Mode = 0 Then LenSpec := ''
  Else
  Begin
    If Mode = 2 Then S := S + '%';
    If CountOfLength(S, 100) < 0 Then
    Begin
      MsgErr('Longueur non valide : ' + S);
      Exit;
    End;
    Val(S, V, Code);
    LenSpec := S;
  End;
  SumStale := True;
  Generate(True);
End;

Procedure CuesDialog;
Begin
  DlgReset;
  DlgEdit('Mots bonus (fichier) :', CueFile[0]);
  DlgEdit('Mots malus (fichier) :', CueFile[1]);
  DlgEdit('Mots nuls (fichier) :', CueFile[2]);
  DlgLabel('Un mot par ligne (options --bonus-words, --stigma-words et');
  DlgLabel('--null-words de sumy). Champ vide : liste int'#130'gr'#130'e de la');
  DlgLabel('langue (aucun mot nul).');
  If Not DlgRun('Mots d''Edmundson', 'OK') Then Exit;
  CueFile[0] := TrimS(DfVal[0]); CueFile[1] := TrimS(DfVal[1]); CueFile[2] := TrimS(DfVal[2]);
  If AlgoSel = 1 Then
  Begin
    SumStale := True;
    Generate(True);
  End;
End;

Procedure ShowStats;
Var B : TUBuf; W, I, Pars, Chars : LongInt;
Begin
  If SumStale Or Not SumValid Then Generate(True);
  BufInit(B);
  Chars := 0;
  For I := 0 To DocLen - 1 Do
    If DocT^[I] <> 13 Then Inc(Chars);
  BufAdd(B, 'Document : ');
  If DocPath <> '' Then BufAdd(B, DocPath) Else BufAdd(B, '(sans titre)');
  BufAdd(B, #10);
  If DocEnc <> '' Then BufAdd(B, 'Codage : ' + DocEnc + #10);
  BufAdd(B, #10'Caract'#138'res : ' + IStr(Chars) + #10);
  Pars := 0; W := 0;
  If SumValid Then
  Begin
    Pars := ParCount; W := WIds.N;
  End;
  BufAdd(B, 'Mots : ' + IStr(W) + #10);
  BufAdd(B, 'Phrases : ' + IStr(NS) + #10);
  BufAdd(B, 'Paragraphes : ' + IStr(Pars) + #10);
  BufAdd(B, 'Pages (A4) : ' + IStr(NPages) + #10);
  BufAdd(B, 'Radicaux diff'#130'rents : ' + IStr(DictN) + #10);
  BufAdd(B, #10'Langue : ' + LangFr[ALang]);
  If LangSel < 0 Then BufAdd(B, ' (d'#130'tect'#130'e)');
  BufAdd(B, #10'Algorithme : ' + AlgoName[AlgoSel] + ' (' + AlgoKey[AlgoSel] + ')'#10);
  If SumValid Then
  Begin
    BufAdd(B, 'R'#130'sum'#130' : ' + IStr(NChosen) + ' phrases (' + Pct1(NChosen, NS) + ' % des phrases), ' +
              IStr(SumWords) + ' mots (' + Pct1(SumWords, W) + ' % des mots)'#10);
  End;
  ShowBuf('Statistiques', B);
  BufFree(B);
End;

Procedure ShowHelp;
Var B : TUBuf;
Begin
  BufInit(B);
  BufAdd(B, 'R'#130'sum'#130' automatique r'#130'sume un texte : il garde les phrases les plus importantes, ');
  BufAdd(B, 'choisies par l''un des 9 algorithmes de sumy (menu R'#130'sum'#130' - Algorithme).'#10#10);
  BufAdd(B, 'Ouvrez un fichier texte (Ctrl+O) ou tapez le texte dans la page. Les phrases retenues sont ');
  BufAdd(B, 'surlign'#130'es en jaune et list'#130'es dans le volet du r'#130'sum'#130' ; un clic sur une phrase du ');
  BufAdd(B, 'volet la montre dans le document (F7 : la suivante).'#10#10);
  BufAdd(B, 'F5 g'#130'n'#130'rer le r'#130'sum'#130#10'F6 longueur (phrases ou %)'#10'F7 / Maj+F7 phrase retenue suivante / pr'#130'c'#130'dente'#10);
  BufAdd(B, 'F8 rechercher le suivant'#10'F9 surligner les phrases retenues'#10'Ctrl+Tab passer au volet du r'#130'sum'#130#10);
  BufAdd(B, 'Ctrl+R enregistrer le r'#130'sum'#130#10'Ctrl+E exporter en HTML'#10'Ctrl+Maj+C copier le r'#130'sum'#130#10);
  BufAdd(B, 'F3 quitter'#10#10);
  BufAdd(B, 'Les titres (ligne courte isol'#130'e sans ponctuation finale) sont montr'#130's en gras. Le r'#130'sum'#130' ');
  BufAdd(B, 'est refait apr'#138's une pause de la frappe (R'#130'sum'#130' - Mise '#133' jour automatique).');
  ShowBuf('Aide de R'#130'sum'#130' automatique', B);
  BufFree(B);
End;

Procedure ShowAlgoHelp;
Var B : TUBuf;
Begin
  BufInit(B);
  BufAdd(B, 'luhn : phrases ou les mots significatifs (fr'#130'quents, hors mots vides) sont group'#130's.'#10);
  BufAdd(B, 'edmundson : mots bonus et malus, mots cl'#130's et place de la phrase (d'#130'but, fin, paragraphe).'#10);
  BufAdd(B, 'lsa : analyse s'#130'mantique latente (Steinberger et Jezek).'#10);
  BufAdd(B, 'text-rank : PageRank sur le graphe du recouvrement des mots entre phrases.'#10);
  BufAdd(B, 'lex-rank : PageRank sur la similarit'#130' cosinus tf-idf (seuil 0,1).'#10);
  BufAdd(B, 'sum-basic : probabilit'#130' moyenne des mots ; les mots d'#130'j'#133' pris perdent du poids.'#10);
  BufAdd(B, 'kl : choix glouton qui rapproche le r'#130'sum'#130' du document (divergence de Kullback-Leibler).'#10);
  BufAdd(B, 'reduction : somme des liens de chaque phrase avec les autres.'#10);
  BufAdd(B, 'random : phrases au hasard (pour comparer).'#10#10);
  BufAdd(B, 'Les phrases sont d'#130'coup'#130'es comme le fait sumy (abr'#130'viations, initiales, sigles) ; ');
  BufAdd(B, 'les mots vides sont '#130'cart'#130's et les autres r'#130'duits '#133' leur radical (Porter en anglais).');
  ShowBuf('Algorithmes de r'#130'sum'#130, B);
  BufFree(B);
End;

Procedure ShowCmdLine;
Var B : TUBuf;
Begin
  BufInit(B);
  BufAdd(B, 'SUMY [fichier]'#10'   ouvre le fichier dans la fen'#136'tre'#10#10);
  BufAdd(B, 'SUMY /TEST [options] fichier'#10'   '#130'crit le r'#130'sum'#130' sur la sortie standard, sans fen'#136'tre'#10#10);
  BufAdd(B, '/ALGO:nom ou nom seul (luhn, edmundson, lsa, text-rank, lex-rank, sum-basic, kl, reduction, random)'#10);
  BufAdd(B, '/LONG:N ou /LONG:N% (--length=)'#10'/LANG:langue (--language=, auto par d'#130'faut)'#10);
  BufAdd(B, '/STOP:fichier (--stopwords=)'#10'/BONUS:, /STIGMA:, /NULL: (--bonus-words=...)'#10);
  BufAdd(B, '/O:fichier (r'#130'sum'#130' dans un fichier), /E:850 (page 850), /COM1 (port s'#130'rie)'#10#10);
  BufAdd(B, 'Exemple : SUMY /TEST /ALGO:lex-rank /LONG:3 C:\FICHIER.TXT');
  ShowBuf('Ligne de commande', B);
  BufFree(B);
End;

{ ==================================================================== }
{ Commandes                                                             }
{ ==================================================================== }

Procedure ChangedSettings;
Begin
  SyncMenu;
  SumStale := True;
  If SumValid Or AutoSum Then Generate(False) Else Redraw;
End;

Procedure SetZoom(K : LongInt);
Var Frac : LongInt;
Begin
  If K < 0 Then K := 0;
  If K > NZoom - 1 Then K := NZoom - 1;
  If DocH > 0 Then Frac := TopY * 1000 Div DocH Else Frac := 0;
  ZoomI := K;
  Zm := ZoomV[K];
  Relayout;
  TopY := MinI(MaxTop, DocH * Frac Div 1000);
  SyncMenu;
  SetMsg('Zoom : ' + IStr(Zm) + ' %');
  Redraw;
End;

Procedure DoCmd(C : LongInt);
Var N : LongInt;
Begin
  If (C >= cmAlgo0) And (C < cmAlgo0 + NAlgo) Then
  Begin
    AlgoSel := C - cmAlgo0;
    ChangedSettings;
    Exit;
  End;
  If (C >= cmLang0) And (C < cmLang0 + NLang) Then
  Begin
    LangSel := C - cmLang0;
    ChangedSettings;
    Exit;
  End;
  If (C >= cmZoom0) And (C < cmZoom0 + NZoom) Then
  Begin
    SetZoom(C - cmZoom0);
    Exit;
  End;
  If (C >= 300) And (C <= 307) Then
  Begin
    Case C Of
      300 : LenSpec := '';
      301 : LenSpec := '1';
      302 : LenSpec := '3';
      303 : LenSpec := '5';
      304 : LenSpec := '10';
      305 : LenSpec := '10%';
      306 : LenSpec := '30%';
      307 : LenSpec := '50%';
    End;
    ChangedSettings;
    Exit;
  End;
  Case C Of
    cmNew : NewDoc;
    cmOpen :
      If AskSave Then
      Begin
        If DocPath <> '' Then FdRes := DirPart(DocPath) + '*.TXT' Else FdRes := WorkDir;
        If FileDialog('Ouvrir', 'Ouvrir', '*.TXT', FdRes) Then LoadDoc(FdRes);
      End;
    cmSave : Dummy := Ord(SaveDoc);
    cmSaveAs : Dummy := Ord(SaveDocAs);
    cmSaveSum : SaveSummary;
    cmExport : DoExport;
    cmEncU8 : Begin FileEnc := 0; SyncMenu; End;
    cmEncBom : Begin FileEnc := 1; SyncMenu; End;
    cmEnc850 : Begin FileEnc := 2; SyncMenu; End;
    cmQuit : Dummy := WinPostMsg(Client, WM_CLOSE, 0, 0);
    cmUndo :
      If UndoOk Then
      Begin
        Undo;
        Touched;
        Foc := 0;
        Changed;
      End;
    cmCut :
      If HasSel Then
      Begin
        CopySel;
        Group := False; Snap; Dummy := Ord(DelSel);
        Changed;
      End;
    cmCopy :
      If HasSel Then CopySel
      Else If Foc = 1 Then CopySummary;
    cmPaste :
      Begin
        Foc := 0;
        Paste;
        Changed;
      End;
    cmDel :
      Begin
        Foc := 0;
        Group := False; Snap;
        If Not DelSel And (Cur < DocLen) Then
        Begin
          Move(DocT^[Cur + 1], DocT^[Cur], (DocLen - Cur - 1) * 4);
          Dec(DocLen);
          Touched;
        End;
        Changed;
      End;
    cmSelAll :
      Begin
        Foc := 0;
        Anc := 0; Cur := DocLen;
        ShowCaret;
        Redraw;
      End;
    cmCopySum : CopySummary;
    cmFind : FindDialog;
    cmFindNext : If FindS = '' Then FindDialog Else FindNext(False);
    cmJoin :
      Begin
        Group := False; Snap;
        N := JoinLines(True);
        If N > 0 Then
        Begin
          Touched;
          Changed;
          SetMsg(IStr(N) + ' lignes coup'#130'es rejointes (le r'#130'sum'#130' ne change pas).');
        End
        Else SetMsg('Aucune ligne coup'#130'e '#133' rejoindre.');
        Redraw;
      End;
    cmAutoJoin : Begin AutoJoin := Not AutoJoin; SyncMenu; End;
    cmGen : Generate(True);
    cmLength : LengthDialog;
    cmCues : CuesDialog;
    cmHilite :
      Begin
        ShowHL := Not ShowHL;
        SyncMenu;
        If ShowHL Then SetMsg('Phrases retenues surlign'#130'es.') Else SetMsg('Surlignage cach'#130'.');
        Redraw;
      End;
    cmAuto :
      Begin
        AutoSum := Not AutoSum;
        SyncMenu;
        Redraw;
      End;
    cmNextSent : NextChosen(1);
    cmPrevSent : NextChosen(-1);
    cmLangAuto : Begin LangSel := -1; ChangedSettings; End;
    cmToolbar : Begin ShowTb := Not ShowTb; SyncMenu; Layout; Redraw; End;
    cmRuler : Begin ShowRuler := Not ShowRuler; SyncMenu; Layout; Redraw; End;
    cmStatusBar : Begin ShowStatus := Not ShowStatus; SyncMenu; Layout; Redraw; End;
    cmPane :
      Begin
        ShowPane := Not ShowPane;
        If Not ShowPane Then Foc := 0;
        SyncMenu; Layout; ShowCaret; Redraw;
      End;
    cmPaneRight :
      Begin
        PaneRight := Not PaneRight;
        If PaneRight Then SplitPct := 62 Else SplitPct := 70;
        SyncMenu; Layout; ShowCaret; Redraw;
      End;
    cmFocus :
      If ShowPane Then
      Begin
        Foc := 1 - Foc;
        Redraw;
      End;
    cmZoomIn : SetZoom(ZoomI + 1);
    cmZoomOut : SetZoom(ZoomI - 1);
    cmStats : ShowStats;
    cmHelp : ShowHelp;
    cmAlgoHelp : ShowAlgoHelp;
    cmCmdLine : ShowCmdLine;
    cmAbout :
      Msg(AppTitle + ' ' + AppVer + ' pour OS2-Zero' + #10#10 +
          'R'#130'sum'#130' automatique de texte : moteur de SUMY.PAS ' + SumyVer + ' (d'#130'p'#244't OCR-0, clone de la ' +
          'commande sumy), 9 algorithmes, 9 langues, mise en page inspir'#130'e de WorDium.' + #10#10 +
          'Gladir.com');
  End;
End;

{ ==================================================================== }
{ Souris                                                                }
{ ==================================================================== }

{ position du texte sous le point X, Y de la vue du document }
Function HitPos(X, Y : LongInt) : LongInt;
Var R, C, Cw, DY : LongInt;
Begin
  DY := Y - DvY1 + TopY;
  R := RowAtY(DY);
  If (R = RwS.N - 1) And (DY > RwY.P^[R] + RwH.P^[R]) Then
  Begin
    HitPos := RwE.P^[R];
    Exit;
  End;
  Cw := RowCw(R);
  C := (X - (PgX + MgL) + Cw Div 2) Div Cw;
  If C < 0 Then C := 0;
  HitPos := MinI(RwS.P^[R] + C, RwE.P^[R]);
End;

Function LineStep : LongInt;
Begin
  LineStep := 16 * Zm Div 100;
End;

Procedure DocScrollClick(Y : LongInt);
Var T, Th, Ty, Mx : LongInt;
Begin
  If Y < DvY1 + ScrW Then SetTop(TopY - LineStep * 2)
  Else If Y > DvY2 - ScrW Then SetTop(TopY + LineStep * 2)
  Else
  Begin
    T := DvY2 - DvY1 + 1 - 2 * ScrW;
    Mx := MaxTop;
    If (Mx <= 0) Or (T <= 8) Then Exit;
    Th := MaxI(10, T * ViewH Div (Mx + ViewH));
    If Th > T Then Th := T;
    Ty := DvY1 + ScrW + (T - Th) * TopY Div Mx;
    If Y < Ty Then SetTop(TopY - ViewH + LineStep)
    Else If Y >= Ty + Th Then SetTop(TopY + ViewH - LineStep)
    Else
    Begin
      Drag := dThumb; DragY0 := Y; DragTop0 := TopY;
      Dummy := WinSetCapture(HWND_DESKTOP, Client);
    End;
  End;
End;

Procedure SetPaneTop(V : LongInt);
Begin
  If V > MaxI(0, PrS.N - PaneRows) Then V := MaxI(0, PrS.N - PaneRows);
  If V < 0 Then V := 0;
  If V <> PaneTop Then
  Begin
    PaneTop := V;
    Redraw;
  End;
End;

Procedure PaneScrollClick(Y : LongInt);
Var T, Th, Ty, Mx : LongInt;
Begin
  If Y < PlY1 + ScrW Then SetPaneTop(PaneTop - 1)
  Else If Y > PvY2 - ScrW Then SetPaneTop(PaneTop + 1)
  Else
  Begin
    T := PvY2 - PlY1 + 1 - 2 * ScrW;
    Mx := MaxI(0, PrS.N - PaneRows);
    If (Mx <= 0) Or (T <= 8) Then Exit;
    Th := MaxI(10, T * PaneRows Div (Mx + PaneRows));
    If Th > T Then Th := T;
    Ty := PlY1 + ScrW + (T - Th) * PaneTop Div Mx;
    If Y < Ty Then SetPaneTop(PaneTop - PaneRows + 1)
    Else If Y >= Ty + Th Then SetPaneTop(PaneTop + PaneRows - 1)
    Else
    Begin
      Drag := dPThumb; DragY0 := Y; DragTop0 := PaneTop;
      Dummy := WinSetCapture(HWND_DESKTOP, Client);
    End;
  End;
End;

Procedure MouseDown(X, Y : LongInt; Dbl : Boolean);
Var I, A, B, R : LongInt;
Begin
  If ShowTb And (Y < TbH) Then
  Begin
    For I := 0 To NTb - 1 Do
      If (TbCmd[I] <> 0) And (X >= TbX[I]) And (X < TbX[I] + TbW[I]) Then
      Begin
        If TbCmd[I] = cmAlgo0 Then
        Begin
          TbDown := I; Redraw; Dummy := WinUpdateWindow(Client);
          AlgoPopup(TbX[I], TbH - 2);
          TbDown := -1; Redraw;
          Exit;
        End;
        If TbCmd[I] = cmLength Then
        Begin
          TbDown := I; Redraw; Dummy := WinUpdateWindow(Client);
          LengthPopup(TbX[I], TbH - 2);
          TbDown := -1; Redraw;
          Exit;
        End;
        TbDown := I;
        Drag := dTool;
        Dummy := WinSetCapture(HWND_DESKTOP, Client);
        Redraw;
      End;
    Exit;
  End;
  If ShowPane And (X >= SpX1) And (X <= SpX2) And (Y >= SpY1) And (Y <= SpY2) Then
  Begin
    Drag := dSplit;
    Dummy := WinSetCapture(HWND_DESKTOP, Client);
    Exit;
  End;
  { volet du resume }
  If ShowPane And (X >= PvX1) And (X <= PvX2) And (Y >= PvY1) And (Y <= PvY2) Then
  Begin
    Foc := 1;
    If X >= PvSX Then
    Begin
      PaneScrollClick(Y);
      Redraw;
      Exit;
    End;
    If (Y >= PlY1 + 3) And SumValid Then
    Begin
      R := PaneTop + (Y - PlY1 - 3) Div 16;
      If (R >= 0) And (R < PrS.N) Then
      Begin
        ShowSentence(PrS.P^[R], Dbl);
        If Dbl Then Foc := 0;
      End;
    End;
    Redraw;
    Exit;
  End;
  { document }
  If (Y >= DvY1) And (Y <= DvY2) And (X >= DvX1) And (X <= DvX2) Then
  Begin
    If X >= DvSX Then
    Begin
      DocScrollClick(Y);
      Exit;
    End;
    Foc := 0;
    I := HitPos(X, Y);
    If Dbl Then
    Begin
      WordAt(I, A, B);
      Anc := A; Cur := B;
      Redraw;
      Exit;
    End;
    Cur := I;
    Anc := I;
    WantX := -1;
    Group := False;
    Drag := dSel;
    Dummy := WinSetCapture(HWND_DESKTOP, Client);
    Redraw;
  End;
End;

Procedure MouseMove(X, Y : LongInt);
Var I, H, Mx, T : LongInt;
Begin
  Case Drag Of
    dSel :
      Begin
        If Y < DvY1 Then SetTop(TopY - LineStep);
        If Y > DvY2 Then SetTop(TopY + LineStep);
        I := HitPos(X, MaxI(DvY1, MinI(Y, DvY2)));
        If I <> Cur Then
        Begin
          Cur := I;
          Redraw;
        End;
        Exit;
      End;
    dThumb :
      Begin
        T := DvY2 - DvY1 + 1 - 2 * ScrW;
        Mx := MaxTop;
        If (T > 10) And (Mx > 0) Then SetTop(DragTop0 + (Y - DragY0) * (Mx + ViewH) Div T);
        Exit;
      End;
    dPThumb :
      Begin
        T := PvY2 - PlY1 + 1 - 2 * ScrW;
        Mx := MaxI(0, PrS.N - PaneRows);
        If (T > 10) And (Mx > 0) Then SetPaneTop(DragTop0 + (Y - DragY0) * (Mx + PaneRows) Div T);
        Exit;
      End;
    dSplit :
      Begin
        If PaneRight Then
        Begin
          If CW > 0 Then SplitPct := MaxI(30, MinI(85, X * 100 Div CW));
        End
        Else If MainB > MainY Then SplitPct := MaxI(30, MinI(85, (Y - MainY) * 100 Div (MainB - MainY)));
        Layout;
        Redraw;
        Exit;
      End;
  End;
  If Drag <> dNone Then Exit;
  H := -1;
  If ShowTb And (Y < TbH) Then
    For I := 0 To NTb - 1 Do
      If (TbCmd[I] <> 0) And (X >= TbX[I]) And (X < TbX[I] + TbW[I]) Then H := I;
  If H <> TbHot Then
  Begin
    TbHot := H;
    If H >= 0 Then StatusMsg := TbTip[H] Else StatusMsg := '';
    MsgUntil := 0;
    Redraw;
  End;
End;

Procedure MouseUp(X, Y : LongInt);
Var I, D : LongInt;
Begin
  D := Drag;
  Drag := dNone;
  Dummy := WinSetCapture(HWND_DESKTOP, 0);
  Case D Of
    dTool :
      Begin
        I := TbDown;
        TbDown := -1;
        Redraw;
        If (I >= 0) And (Y < TbH) And (X >= TbX[I]) And (X < TbX[I] + TbW[I]) Then DoCmd(TbCmd[I]);
      End;
    dSel :
      Begin
        If Anc = Cur Then Anc := -1;
        Redraw;
      End;
  End;
End;

Procedure RightClick(X, Y : LongInt);
Var H : LongInt;
Begin
  MenuLen := 0;
  H := MenuOpen;
  If ShowPane And (X >= PvX1) And (Y >= PvY1) And (X <= PvX2) And (Y <= PvY2) Then
  Begin
    Foc := 1;
    It(cmCopySum, '~Copier le r'#130'sum'#130 + #9 + 'Ctrl+Maj+C');
    It(cmSaveSum, '~Enregistrer le r'#130'sum'#130'...' + #9 + 'Ctrl+R');
    It(cmExport, 'E~xporter en HTML...' + #9 + 'Ctrl+E');
    Sep;
    It(cmGen, '~G'#130'n'#130'rer le r'#130'sum'#130 + #9 + 'F5');
    It(cmLength, 'Lon~gueur...' + #9 + 'F6');
    ItA(cmPaneRight, Chk(PaneRight), 'Volet '#133' ~droite');
  End
  Else
  Begin
    Foc := 0;
    It(cmUndo, '~Annuler' + #9 + 'Ctrl+Z');
    Sep;
    It(cmCut, 'Co~uper' + #9 + 'Ctrl+X');
    It(cmCopy, '~Copier' + #9 + 'Ctrl+C');
    It(cmPaste, 'C~oller' + #9 + 'Ctrl+V');
    It(cmSelAll, '~Tout s'#130'lectionner' + #9 + 'Ctrl+A');
    Sep;
    It(cmGen, '~G'#130'n'#130'rer le r'#130'sum'#130 + #9 + 'F5');
    ItA(cmHilite, Chk(ShowHL), '~Surligner les phrases retenues' + #9 + 'F9');
  End;
  MenuClose(H);
  Redraw;
  ShowPopup(X, Y);
End;

{ ==================================================================== }
{ Clavier                                                               }
{ ==================================================================== }

Procedure MoveCaret(Vk : LongInt; Sh, Ctrl : Boolean);
Var R, R2, Old, Cw, Y : LongInt;
Begin
  Old := Cur;
  R := RowOf(Cur);
  If WantX < 0 Then WantX := (Cur - RwS.P^[R]) * RowCw(R);
  Case Vk Of
    VK_LEFT :
      Begin
        If Ctrl Then
        Begin
          While (Cur > 0) And Not IsWordCh(DocT^[Cur - 1]) Do Dec(Cur);
          While (Cur > 0) And IsWordCh(DocT^[Cur - 1]) Do Dec(Cur);
        End
        Else If Cur > 0 Then Dec(Cur);
        WantX := -1;
      End;
    VK_RIGHT :
      Begin
        If Ctrl Then
        Begin
          While (Cur < DocLen) And IsWordCh(DocT^[Cur]) Do Inc(Cur);
          While (Cur < DocLen) And Not IsWordCh(DocT^[Cur]) Do Inc(Cur);
        End
        Else If Cur < DocLen Then Inc(Cur);
        WantX := -1;
      End;
    VK_HOME :
      Begin
        If Ctrl Then Cur := 0 Else Cur := RwS.P^[R];
        WantX := -1;
      End;
    VK_END :
      Begin
        If Ctrl Then Cur := DocLen Else Cur := RwE.P^[R];
        WantX := -1;
      End;
    VK_UP, VK_DOWN, VK_PAGEUP, VK_PAGEDOWN :
      Begin
        If Vk = VK_UP Then R2 := MaxI(0, R - 1)
        Else If Vk = VK_DOWN Then R2 := MinI(RwS.N - 1, R + 1)
        Else
        Begin
          If Vk = VK_PAGEUP Then Y := RwY.P^[R] - (ViewH - LineStep) Else Y := RwY.P^[R] + (ViewH - LineStep);
          R2 := RowAtY(MaxI(0, Y));
          If Vk = VK_PAGEUP Then SetTop(TopY - (ViewH - LineStep)) Else SetTop(TopY + (ViewH - LineStep));
        End;
        Cw := RowCw(R2);
        Cur := MinI(RwS.P^[R2] + (WantX + Cw Div 2) Div Cw, RwE.P^[R2]);
      End;
  End;
  If Sh Then
  Begin
    If Anc < 0 Then Anc := Old;
  End
  Else Anc := -1;
  Group := False;
  ShowCaret;
  Redraw;
End;

Procedure EditKey(Vk, Ch : LongInt);
Begin
  If Foc <> 0 Then
  Begin
    Foc := 0;
    SetMsg('Le volet du r'#130'sum'#130' est en lecture seule : la frappe va dans le document.');
  End;
  If Vk = VK_BACKSPACE Then
  Begin
    Snap; Group := True;
    If Not DelSel And (Cur > 0) Then
    Begin
      Move(DocT^[Cur], DocT^[Cur - 1], (DocLen - Cur) * 4);
      Dec(DocLen); Dec(Cur);
      Touched;
    End;
  End
  Else If Vk = VK_DELETE Then
  Begin
    DoCmd(cmDel);
    Exit;
  End
  Else
  Begin
    If (Ch = 13) And Group Then Group := False;
    Snap; Group := Ch <> 13;
    Dummy := Ord(DelSel);
    InsChar(Ch);
  End;
  WantX := -1;
  Changed;
End;

{ touches du volet du resume }
Function PaneKey(Vk : LongInt) : Boolean;
Begin
  PaneKey := True;
  Case Vk Of
    VK_UP : NextChosen(-1);
    VK_DOWN : NextChosen(1);
    VK_PAGEUP : SetPaneTop(PaneTop - PaneRows + 1);
    VK_PAGEDOWN : SetPaneTop(PaneTop + PaneRows - 1);
    VK_HOME : SetPaneTop(0);
    VK_END : SetPaneTop(PrS.N);
    VK_ENTER, VK_NEWLINE :
      If FocSent >= 0 Then
      Begin
        ShowSentence(FocSent, True);
        Foc := 0;
        Redraw;
      End;
  Else
    PaneKey := False;
  End;
End;

Function Key(Mp1, Mp2 : LongInt) : Boolean;
Var Fl_, Ch_, Vk, K : LongInt; Ctrl, Shift : Boolean;
Begin
  Key := True;
  Fl_ := Lo16(Mp1); Ch_ := Lo16(Mp2); Vk := Hi16(Mp2);
  If ((Fl_ And KC_KEYUP) <> 0) Or ((Fl_ And KC_ALT) <> 0) Then
  Begin
    Key := False;
    Exit;
  End;
  Ctrl := (Fl_ And KC_CTRL) <> 0;
  Shift := (Fl_ And KC_SHIFT) <> 0;
  If (Fl_ And KC_VIRTUALKEY) <> 0 Then
  Begin
    Case Vk Of
      VK_F1 : Begin DoCmd(cmHelp); Exit; End;
      VK_F3 : Begin DoCmd(cmQuit); Exit; End;
      VK_F5 : Begin DoCmd(cmGen); Exit; End;
      VK_F6 : Begin DoCmd(cmLength); Exit; End;
      VK_F7 : Begin If Shift Then DoCmd(cmPrevSent) Else DoCmd(cmNextSent); Exit; End;
      VK_F8 : Begin DoCmd(cmFindNext); Exit; End;
      VK_F9 : Begin DoCmd(cmHilite); Exit; End;
      VK_TAB, VK_BACKTAB :
        If Ctrl Then
        Begin
          DoCmd(cmFocus);
          Exit;
        End
        Else If (Vk = VK_TAB) And (Foc = 0) Then
        Begin
          EditKey(0, 9);
          Exit;
        End;
      VK_LEFT, VK_RIGHT, VK_UP, VK_DOWN, VK_HOME, VK_END, VK_PAGEUP, VK_PAGEDOWN :
        Begin
          If (Foc = 1) And PaneKey(Vk) Then Exit;
          MoveCaret(Vk, Shift, Ctrl);
          Exit;
        End;
      VK_BACKSPACE, VK_DELETE : Begin EditKey(Vk, 0); Exit; End;
      VK_ENTER, VK_NEWLINE :
        Begin
          If (Foc = 1) And PaneKey(Vk) Then Exit;
          EditKey(0, 13);
          Exit;
        End;
      VK_ESC :
        Begin
          Anc := -1;
          If FocSent >= 0 Then
          Begin
            FocSent := -1;
            BuildMarks;
          End;
          Redraw;
          Exit;
        End;
    End;
  End;
  If Ctrl And (Ch_ > 0) And (Ch_ < 128) Then
  Begin
    K := Ch_;
    If (K >= 1) And (K <= 26) Then K := K + 96;
    If (K >= 65) And (K <= 90) Then K := K + 32;
    Case K Of
      Ord('n') : DoCmd(cmNew);
      Ord('o') : DoCmd(cmOpen);
      Ord('s') : DoCmd(cmSave);
      Ord('r') : If Shift Then DoCmd(cmPane) Else DoCmd(cmSaveSum);
      Ord('e') : DoCmd(cmExport);
      Ord('a') : DoCmd(cmSelAll);
      Ord('c') : If Shift Then DoCmd(cmCopySum) Else DoCmd(cmCopy);
      Ord('x') : DoCmd(cmCut);
      Ord('v') : DoCmd(cmPaste);
      Ord('z') : DoCmd(cmUndo);
      Ord('f') : DoCmd(cmFind);
    Else
      Key := False;
    End;
    Exit;
  End;
  If ((Fl_ And KC_CHAR) <> 0) And (Ch_ >= 32) And (Ch_ < 256) Then
  Begin
    K := Ch_;
    If K >= 128 Then K := U850[K];
    EditKey(0, K);
    Exit;
  End;
  Key := False;
End;

{ ==================================================================== }
{ Fenetre                                                               }
{ ==================================================================== }

Function ClientProc(H, Msg_, Mp1, Mp2 : LongInt) : LongInt;
Var Rc : Array[0..3] Of LongInt; X, Y : LongInt;
Begin
  ClientProc := 0;
  Case Msg_ Of
    WM_SIZE :
      Begin
        Dummy := WinQueryWindowRect(H, LongInt(@Rc));
        CW := Rc[2]; CH := Rc[3];
        SizeImage;
        Layout;
        ShowCaret;
        Redraw;
      End;
    WM_PAINT : Paint(H);
    WM_BUTTON1DOWN, WM_BUTTON1DBLCLK :
      Begin
        X := S16(Mp1); Y := CH - 1 - S16(Mp1 Shr 16);
        Dummy := WinSetFocus(HWND_DESKTOP, H);
        MouseDown(X, Y, Msg_ = WM_BUTTON1DBLCLK);
        ClientProc := 1;
      End;
    WM_BUTTON1UP :
      Begin
        If Drag <> dNone Then MouseUp(S16(Mp1), CH - 1 - S16(Mp1 Shr 16));
        ClientProc := 1;
      End;
    WM_MOUSEMOVE :
      Begin
        MouseMove(S16(Mp1), CH - 1 - S16(Mp1 Shr 16));
        ClientProc := WinDefWindowProc(H, Msg_, Mp1, Mp2);
      End;
    WM_BUTTON2DOWN :
      Begin
        RightClick(S16(Mp1), CH - 1 - S16(Mp1 Shr 16));
        ClientProc := 1;
      End;
    WM_CHAR :
      If Key(Mp1, Mp2) Then ClientProc := 1
      Else ClientProc := WinDefWindowProc(H, Msg_, Mp1, Mp2);
    WM_COMMAND : DoCmd(Lo16(Mp1));
    WM_INITMENU : InitMenu(Lo16(Mp1));
    WM_TIMER :
      If InDlg = 0 Then
      Begin
        { mise a jour automatique, si le dernier resume a pris moins de
          2 secondes (sinon : F5) }
        If AutoSum And SumStale And (Drag = dNone) And (KTicks - LastEdit >= 700) And (LastGenMs < 2000) Then
          Generate(False)
        Else If (StatusMsg <> '') And (TbHot < 0) And (MsgUntil <> 0) And (KTicks >= MsgUntil) Then
        Begin
          StatusMsg := '';
          MsgUntil := 0;
          Redraw;
        End;
      End;
    WM_CLOSE :
      If AskSave Then
      Begin
        SaveIni;
        Dummy := WinPostMsg(H, WM_QUIT, 0, 0);
      End;
  Else
    ClientProc := WinDefWindowProc(H, Msg_, Mp1, Mp2);
  End;
End;

{ ==================================================================== }
{ Ligne de commande et mode /TEST (sans fenetre)                        }
{ ==================================================================== }

Var
  CliFile, CliOut, CliErr, CliAlgo, CliLang, CliLen : String;
  CliTest, CliCom, CliHelp, CliLenSet, CliTime : Boolean;
  CliEnc : LongInt;

{ valeur d'une option /NOM:valeur ou --nom=valeur }
Function OptVal(A, U, Slash, Dash : String; Var V : String) : Boolean;
Begin
  OptVal := False;
  If (Slash <> '') And (Copy(U, 1, Length(Slash)) = Slash) Then
  Begin
    V := Copy(A, Length(Slash) + 1, 255);
    OptVal := True;
  End
  Else If (Dash <> '') And (Copy(U, 1, Length(Dash)) = Dash) Then
  Begin
    V := Copy(A, Length(Dash) + 1, 255);
    OptVal := True;
  End;
End;

Procedure ParseArgs;
Var I : LongInt; A, U, V : String;
Begin
  CliFile := ''; CliOut := ''; CliErr := ''; CliAlgo := ''; CliLang := ''; CliLen := '';
  CliTest := False; CliCom := False; CliHelp := False; CliLenSet := False; CliTime := False; CliEnc := 0;
  For I := 1 To ParamCount Do
  Begin
    A := ParamStr(I);
    U := UpStr(A);
    If (U = '/TEST') Or (U = '-TEST') Then CliTest := True
    Else If (U = '/COM1') Then CliCom := True
    Else If (U = '/TIME') Then CliTime := True
    Else If (A = '/?') Or (A = '-?') Or (A = '-h') Or (U = '--HELP') Then CliHelp := True
    Else If OptVal(A, U, '/ALGO:', '--ALGORITHM=', V) Then CliAlgo := V
    Else If OptVal(A, U, '/LONG:', '--LENGTH=', V) Then Begin CliLen := V; CliLenSet := True; End
    Else If OptVal(A, U, '/LENGTH:', '', V) Then Begin CliLen := V; CliLenSet := True; End
    Else If OptVal(A, U, '/LANG:', '--LANGUAGE=', V) Then CliLang := V
    Else If OptVal(A, U, '/STOP:', '--STOPWORDS=', V) Then StopFile := V
    Else If OptVal(A, U, '/BONUS:', '--BONUS-WORDS=', V) Then CueFile[0] := V
    Else If OptVal(A, U, '/STIGMA:', '--STIGMA-WORDS=', V) Then CueFile[1] := V
    Else If OptVal(A, U, '/NULL:', '--NULL-WORDS=', V) Then CueFile[2] := V
    Else If OptVal(A, U, '/O:', '', V) Then CliOut := V
    Else If OptVal(A, U, '--FILE=', '/F:', V) Then CliFile := V
    Else If OptVal(A, U, '/E:', '', V) Then
    Begin
      V := UpStr(V);
      If V = '850' Then CliEnc := 2
      Else If (V = 'UTF8') Or (V = 'UTF-8') Then CliEnc := 0
      Else If V = 'BOM' Then CliEnc := 1
      Else CliErr := 'Codage inconnu : ' + A;
    End
    Else If (CliAlgo = '') And (AlgoIndex(A) >= 0) And (Pos('.', A) = 0) Then CliAlgo := A
    Else If ((Copy(A, 1, 1) = '/') Or (Copy(A, 1, 1) = '-')) And (Length(A) > 1) And (Pos(':\', A) = 0) Then
      CliErr := 'Option non prise en charge : ' + A
    Else If CliFile = '' Then CliFile := A
    Else CliErr := 'Argument inattendu : ' + A;
  End;
  If (CliAlgo <> '') And (AlgoIndex(CliAlgo) < 0) Then CliErr := 'Algorithme inconnu : ' + CliAlgo;
  If (CliLang <> '') And (LangIndex(CliLang) < -1) Then CliErr := 'Langue non prise en charge : ' + CliLang;
  If CliLenSet And (CountOfLength(CliLen, 100) < 0) Then CliErr := 'Longueur non valide : ' + CliLen;
End;

{ sortie du mode /TEST : sortie standard ou port serie COM1 }
Procedure ComByte(C : LongInt);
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

Procedure TestWrite(Var B : TUBuf);
Var I, K : LongInt; S : String;
Begin
  If CliCom Then
  Begin
    For I := 0 To B.Len - 1 Do ComByte(B.P^[I]);
    Exit;
  End;
  I := 0;
  While I < B.Len Do
  Begin
    S := '';
    K := 0;
    While (I < B.Len) And (K < 200) Do
    Begin
      S := S + Chr(B.P^[I]);
      Inc(I); Inc(K);
    End;
    Write(S);
  End;
End;

Procedure TestLine(S : String);
Var B : TUBuf;
Begin
  BufInit(B);
  BufAdd(B, S + #13#10);
  TestWrite(B);
  BufFree(B);
End;

Procedure Batch;
Var P : PUBytes; N, I, T0 : LongInt; Enc : String; B : TUBuf;
Begin
  If CliHelp Then
  Begin
    TestLine('SUMY ' + SumyVer + ' - resume automatique de texte (OS2-Zero)');
    TestLine('SUMY /TEST [algorithme] [/ALGO:nom] [/LONG:N|N%] [/LANG:langue] [/STOP:f]');
    TestLine('     [/BONUS:f /STIGMA:f /NULL:f] [/O:fichier] [/E:850] [/COM1] [/TIME] fichier');
    TestLine('Algorithmes : luhn edmundson lsa text-rank lex-rank sum-basic kl reduction random');
    Halt(0);
  End;
  If CliErr <> '' Then
  Begin
    TestLine('Erreur : ' + CliErr);
    Halt(2);
  End;
  If CliFile = '' Then
  Begin
    TestLine('Erreur : aucun fichier a resumer.');
    Halt(2);
  End;
  P := ReadWhole(CliFile, N);
  If P = Nil Then
  Begin
    TestLine('Erreur : impossible de lire le fichier ' + CliFile);
    Halt(2);
  End;
  Enc := DecodeBytes(P, N);
  FreeMem(P, N + 4);
  DocSet(OutA.P, OutA.N);
  T0 := KTicks;
  If Not Summarize(AlgoSel, LenSpec, LangSel) Then
  Begin
    TestLine('Erreur : ' + EngErr);
    Halt(2);
  End;
  T0 := KTicks - T0;
  If CliTime Then
    TestLine('[' + AlgoKey[AlgoSel] + ', ' + LangKey[ALang] + ', ' + IStr(NS) + ' phrases, ' + IStr(DictN) +
             ' radicaux, ' + IStr(NChosen) + ' retenues, ' + IStr(T0) + ' ms]');
  BufInit(B);
  For I := 0 To NS - 1 Do
    If Chosen^[I] <> 0 Then
    Begin
      If CliEnc = 2 Then Sent850(B, I) Else SentUtf8(B, I);
      BufAddC(B, 13); BufAddC(B, 10);
    End;
  If CliOut <> '' Then
  Begin
    If CliEnc = 1 Then
    Begin
      { UTF-8 avec BOM : trois octets en tete }
      BufAdd(B, '   ');
      Move(B.P^[0], B.P^[3], B.Len - 3);
      B.P^[0] := $EF; B.P^[1] := $BB; B.P^[2] := $BF;
    End;
    If Not WriteAll(CliOut, B.P, B.Len) Then
    Begin
      TestLine('Erreur : impossible d''ecrire ' + CliOut);
      Halt(2);
    End;
  End
  Else TestWrite(B);
  BufFree(B);
  Halt(0);
End;

Procedure Main;
Var Fl0, Sw, Sh, Fw, Fh, K : LongInt;
Begin
  MemFail := False;
  EngineInit;
  DocCap := 4096; GetMem(DocT, DocCap * 4); DocLen := 0;
  CueFile[0] := ''; CueFile[1] := ''; CueFile[2] := ''; StopFile := ''; LoadedStop := '';
  AlgoSel := 4; LangSel := -1; LenSpec := '';
  ShowTb := True; ShowRuler := True; ShowStatus := True; ShowPane := True; PaneRight := False;
  ShowHL := True; AutoSum := True; AutoJoin := True;
  ZoomI := 1; SplitPct := 70; FileEnc := 0;
  Cur := 0; Anc := -1; WantX := -1; Foc := 0; TopY := 0;
  UndoT := Nil; UndoLen := 0; UndoOk := False; Group := False;
  ClipU := Nil; ClipN := 0; ClipKey := '';
  FindS := ''; FindCase := False;
  SumValid := False; SumStale := False; HlMark := Nil; HlCap := 0; FocSent := -1;
  LastGenMs := 0; SumWords := 0;
  CostLimitMs := 0; EstMs := 0; TooLong := False;
  LInit(PrS); LInit(PrA); LInit(PrB); LInit(PrNum); PaneTop := 0; PaneRows := 1;
  LInit(RwS); LInit(RwE); LInit(RwY); LInit(RwH); LInit(RwSty);
  DocPath := ''; SumPath := ''; DocEnc := ''; DocDirty := False;
  StatusMsg := ''; MsgUntil := 0; Drag := dNone; CtxMenu := 0; InDlg := 0;
  Fb := Nil; FbSize := 0; NeedRender := True;
  ParseArgs;
  If CliAlgo <> '' Then AlgoSel := AlgoIndex(CliAlgo);
  If CliLang <> '' Then LangSel := LangIndex(CliLang);
  If CliLenSet Then LenSpec := CliLen;
  If CliTest Or (CliOut <> '') Then
  Begin
    Batch;
    Exit;
  End;
  { repertoire de travail et reglages }
  WorkDir := CurDirS;
  If Not CanWrite(WorkDir) Then
  Begin
    If CanWrite('C:\') Then WorkDir := 'C:\'
    Else If CanWrite('D:\') Then WorkDir := 'D:\';
  End;
  If CanWrite('C:\OS2\') Then IniPath := 'C:\OS2\SUMY.INI'
  Else If CanWrite('C:\') Then IniPath := 'C:\SUMY.INI'
  Else If CanWrite('D:\') Then IniPath := 'D:\SUMY.INI'
  Else IniPath := '';
  If IniPath <> '' Then LoadIni;
  { la ligne de commande passe avant SUMY.INI }
  If CliAlgo <> '' Then AlgoSel := AlgoIndex(CliAlgo);
  If CliLang <> '' Then LangSel := LangIndex(CliLang);
  If CliLenSet Then LenSpec := CliLen;
  Zm := ZoomV[ZoomI];
  InitImage;
  ToolbarInit;
  Hab := WinInitialize(0);
  Hmq := WinCreateMsgQueue(Hab, 0);
  Dummy := WinRegisterClass(Hab, Z('SUMY'), LongInt(@ClientProc), 0, 0);
  Dummy := WinRegisterClass(Hab, Z('SUMYDLG'), LongInt(@DlgProc), 0, 0);
  Dummy := WinRegisterClass(Hab, Z('SUMYFILE'), LongInt(@FileProc), 0, 0);
  Fl0 := FCF_TITLEBAR Or FCF_SYSMENU Or FCF_SIZEBORDER Or FCF_MINBUTTON Or FCF_MAXBUTTON Or FCF_TASKLIST;
  Client := 0;
  Frame := WinCreateStdWindow(HWND_DESKTOP, 0, LongInt(@Fl0), Z('SUMY'), Z2(AppTitle), 0, 0, 0, LongInt(@Client));
  Sw := WinQuerySysValue(HWND_DESKTOP, 20); Sh := WinQuerySysValue(HWND_DESKTOP, 21);
  Fw := MinI(Sw, 640); Fh := MinI(Sh - 20, 460);
  If Sw >= 1000 Then
  Begin
    Fw := 900; Fh := MinI(Sh - 40, 700);
  End
  Else If Sw >= 800 Then
  Begin
    Fw := 780; Fh := MinI(Sh - 30, 560);
  End;
  CW := Fw - 8; CH := Fh - 40;
  SizeImage;
  BuildMenu;
  SetTitle;
  Layout;
  Dummy := WinSetWindowPos(Frame, HWND_TOP, MaxI(0, (Sw - Fw) Div 2), MaxI(0, (Sh - Fh) Div 2), Fw, Fh,
                           SWP_SIZE Or SWP_MOVE Or SWP_ZORDER Or SWP_SHOW Or SWP_ACTIVATE);
  Dummy := WinSetActiveWindow(HWND_DESKTOP, Frame);
  Dummy := WinSetFocus(HWND_DESKTOP, Client);
  If CliFile <> '' Then LoadDoc(CliFile);
  Redraw;
  Dummy := WinStartTimer(Hab, Client, 1, 250);
  If CliErr <> '' Then MsgErr(CliErr);
  If CliHelp Then ShowCmdLine;
  While WinGetMsg(Hab, LongInt(@GQmsg), 0, 0, 0) <> 0 Do Dummy := WinDispatchMsg(Hab, LongInt(@GQmsg));
  Dummy := WinDestroyWindow(Frame);
  K := 0;
End;

BEGIN
  Main;
END.
