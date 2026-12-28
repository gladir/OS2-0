{ @author: Sylvain Maltais (support@gladir.com)
  @created: 2023 (prototype), 2026 (OS2-Zero)
  @website(https://www.gladir.com/os2-0)
  @abstract(Target: OS2PC -COS2)
  @description: ANAGRAM - Anagramme pour le Presentation Manager d'OS2-Zero
                (dossier Jeux du bureau).
}

Program ANAGRAM;

{$R-,S-,I-}
{$OPTIMIZATION REGVAR,PEEPHOLE}

{ Compilation : OS2PC ANAGRAM.PAS   (produit ANAGRAM.EXE)

  Realise a partir du prototype ANAGRAM.PAS du depot 7iles (jeu en mode
  texte : un mot est donne, on tape un anagramme). Fenetre de
  Presentation Manager avec les menus et l'apparence d'OS/2 : le mot a
  transformer sur des tuiles bleues, ses lettres melangees sur des
  tuiles de bois, la rangee de la reponse, le chronometre, le score,
  l'historique des mots de la partie, boutons et barre d'etat.

  Regle : trouver un autre mot du francais forme exactement des memes
  lettres (Chien -> Niche ou Chine). Les accents ne comptent pas (Gerant
  et Garent, Clientele et Etincelle). Une partie compte 10 ou 20 mots,
  tires au hasard dans 95 familles d'anagrammes selon le niveau
  (facile : 5 lettres au plus ; moyen : 5 a 7 ; difficile : 7 et plus ;
  tous) ; n'importe quel mot d'une famille peut etre propose, les
  autres sont les reponses acceptees.
  Points : 10 par lettre, plus une demi-seconde de bonus par seconde
  restante au chronometre, moins 15 points par indice (au moins 5
  points par mot trouve). Passer ou laisser filer le temps ne rapporte
  rien et montre les solutions.

  Ce qui est corrige par rapport au prototype : des familles fausses
  (Semaine/Animes, Premier/Empire n'ont pas les memes lettres), des mots
  en double, les accents qui faisaient refuser une bonne reponse (le
  prototype comparait les accents tels quels), la reponse identique au
  mot donne ; et tout se joue maintenant a la souris ou au clavier.
  Ce qui s'ajoute : tuiles a cliquer ou a taper, melanger, indice,
  chronometre (option), niveaux, score et record de la seance,
  demonstration, bruitages, essais automatiques.

  Souris : cliquer une tuile (elle passe dans la reponse), une lettre de
  la reponse (elle revient, avec les suivantes), les boutons. Clavier :
  lettres, Retour arriere, Echap (vider), Entree (valider ; mot suivant),
  Espace (melanger), ? (indice), F5 (passer), F2 (nouvelle partie), F1
  (regles).
  Parametres : /SEED:n ; /AUTO (demonstration) ; /NOSOUND ; /TEST (liste
  des mots, accents, resolution de chaque mot par les indices, reponses
  refusees, 50 parties jouees ; resultats sur le port serie COM1) ;
  /BENCH (demande 343 : mesure, sans fenetre ni son, de la palette et des
  sons, d'une demonstration avec image, de l'image seule et de la
  simulation seule, trois tours ; temps et empreintes sur COM1). }

Const
  WM_SIZE = $0007; WM_COMMAND = $0020; WM_PAINT = $0023; WM_TIMER = $0024; WM_CLOSE = $0029; WM_QUIT = $002A;
  WM_INITMENU = $0033; WM_MENUEND = $0035; WM_BUTTON1DOWN = $0071; WM_CHAR = $007A;
  FCF_TITLEBAR = 1; FCF_SYSMENU = 2; FCF_MINBUTTON = $10; FCF_DLGBORDER = $100; FCF_TASKLIST = $800;
  HWND_DESKTOP = 1; HWND_TOP = 3;
  SWP_SIZE = 1; SWP_MOVE = 2; SWP_ZORDER = 4; SWP_SHOW = 8; SWP_ACTIVATE = $80;
  MIS_TEXT = 1; MIS_SEPARATOR = 4; MIS_SUBMENU = $10; MIA_CHECKED = $2000;
  MM_SETITEMATTR = $0192;
  MB_OK = 0; MB_YESNO = 4; MB_QUERY = $10; MB_INFORMATION = $30; MB_MOVEABLE = $4000; MBID_YES = 6;
  KC_CHAR = 1; KC_VIRTUALKEY = 2; KC_CTRL = $10; KC_ALT = $20; KC_KEYUP = $40;
  VK_BACKSPACE = $05; VK_NEWLINE = $08; VK_ESC = $0F; VK_SPACE = $10; VK_DELETE = $1B; VK_ENTER = $1E;
  VK_F1 = $20; VK_F2 = $21; VK_F4 = $23; VK_F5 = $24;
  CLR_WHITE = -2; CLR_BLACK = -1; CLR_DARKGRAY = 8; CLR_DARKBLUE = 9; CLR_PALEGRAY = 15;
  { commandes }
  CM_NEW = 101; CM_SHUFFLE = 102; CM_HINT = 103; CM_CHECK = 104; CM_SKIP = 105; CM_QUIT = 106; CM_CLEAR = 107;
  CM_LV0 = 201; CM_LV1 = 202; CM_LV2 = 203; CM_LV3 = 204; CM_TIMER = 205; CM_SOUND = 206; CM_N10 = 207;
  CM_N20 = 208; CM_DEMO = 209;
  CM_RULES = 301; CM_ABOUT = 302;
  { image }
  BW = 608; BH = 368; OX = 8; OY = 8;
  CWant = 624; CHWant = 436;
  BtnY = 382; BtnW = 148; BtnH = 26;
  MaxL = 12;
  TW = 52; TH = 58; TGap = 6;             { tuiles des lettres et de la reponse }
  SW_ = 40; SH_ = 44; SGap = 4;           { tuiles du mot donne }
  RowW = 72; RowP = 150; RowA = 236;      { rangees : mot, lettres, reponse }
  { etats }
  S_PLAY = 0; S_SHOW = 1; S_OVER = 2;
  { couleurs de l'image }
  C_BG = 0;
  C_WHITE = 16; C_BLACK = 17; C_SHADOW = 18; C_TILE = 19; C_TILE2 = 20; C_TILE3 = 21; C_INK = 22; C_GOLD = 23;
  C_GOLD2 = 24; C_TEXT = 25; C_DIM = 26; C_BLUE = 27; C_BLUE2 = 28; C_BLUE3 = 29; C_SLOT = 30; C_SLOTR = 31;
  C_GREEN = 32; C_RED = 33; C_BANNER = 34; C_USED = 35; C_YEL = 36; C_GREEN2 = 37; C_RED2 = 38;
  SndRate = 11025;
  { familles d'anagrammes (mots separes par |, accents en page de code 850) }
  NSet = 95;
  WordSet : Array[0..94] Of String[80] = (
    'Alimenter|Terminale',
    'Ami|Mai',
    'Ange|Nage',
    'Anticiper|Praticien',
    'Arbre|Barre',
    'Argent|G'#130'rant|Garent|Ganter',
    'Art|Rat',
    'Aspirine|Parisien',
    'Avec|Cave',
    'Cas|Sac',
    'Certain|Crainte|Criante',
    'Chien|Chine|Niche',
    'Cigare|Cirage',
    'Client'#138'le|'#144'tincelle',
    'Combien|Combine',
    'Conna'#140'tre|Actionner',
    'Contre|Conter',
    'Cr'#130'ation|Canotier',
    'Destiner|Dentiers',
    'Enfant|Fanent',
    'Entier|Inerte',
    'Entre|Rente',
    'Esprit|Pister|Pitres',
    'Fois|Soif',
    'Garde|Grade',
    'Garder|Regard',
    'Guide|Digue',
    'Lequel|Quelle',
    'Ligne|Linge',
    'Maison|Aimons',
    'Marche|Charme|M'#131'cher',
    'Mien|Mine',
    'Mienne|Ennemi',
    'Ministre|Int'#130'rims',
    'Minute|Mutine',
    'Nom|Mon',
    'Obtenir|Robinet',
    'Parmi|Prima',
    'Partie|Pirate|Patrie',
    'P'#130'dalier|D'#130'plaire',
    'Peur|Pure',
    'Point|Piton',
    'Pointure|'#144'ruption',
    'Porte|Opter',
    'Pouce|Coupe',
    'Poule|Loupe',
    'Premier|P'#130'rimer',
    'Prendre|Reprend',
    'Pr'#130'sent|Serpent',
    'Pr'#130'senter|Serpenter',
    'Pr'#130'sident|Pr'#130'disent',
    'Rame|Mare',
    'R'#130'alit'#130'|Atelier',
    'R'#130'sultat|Lutteras',
    'Rose|Oser',
    'Samedi|Admise',
    'Service|Visc'#138're',
    'Signe|Singe',
    'Sombre|Ombres',
    'Sorte|Store',
    'Stade|Dates',
    'S'#150're|Ruse|User',
    'Tir|Tri',
    'Train|Riant',
    'Une|Nue',
    'Votre|Voter',
    'Loin|Lion',
    #144'cran|Nacre|Rance|Ancre|Cr'#131'ne',
    'Image|Magie',
    'Gare|Rage',
    'Orange|Organe|Onagre',
    'Aimer|Maire|Ramie',
    'Coeur|'#144'crou',
    'Ciel|Lice',
    'Piano|Opina',
    'Malin|Milan',
    'Sapin|Pains',
    'Navire|Ravine',
    'Danger|Grande',
    'Carte|Trace|'#144'cart',
    'Prose|Poser|Repos|Pores',
    'Oc'#130'an|Cano'#137,
    'Crime|Merci',
    'Nuit|Unit',
    'Ramer|Armer|Marre',
    'Tr'#147'ne|T'#130'nor',
    'Liane|Laine',
    #144'crin|Rince',
    'Serein|Sir'#138'ne|Reines|R'#130'sine',
    'Gerbe|Berge',
    'Sable|Blas'#130,
    'Tenir|Terni|Nitre',
    #144'pure|Pur'#130'e',
    'Sel|Les',
    'Lame|Male|M'#136'la');

Type
  PByte = ^Byte;
  PLong = ^LongInt;

Var
  Hab, Hmq, Frame, Client, Dummy, CW, CH, Hps : LongInt;
  Fb, Prv : Array[0..BW * BH - 1] Of Byte;
  Back : Array[0..BW * BH - 1] Of Byte;     { fond degrade, calcule une fois (BackOk) }
  BackOk : LongInt;
  Bmi : Array[0..16 + 256 * 4 - 1] Of Byte;
  { mot en cours }
  CurSet, CurMem, NLet : LongInt;
  Word_, Shown : String;
  PoolCh, PoolAt, Ans : Array[0..MaxL - 1] Of LongInt;   { PoolAt : place dans la reponse (-1 libre) }
  NAns, Hints, Tries, TimeLeft, TimeMax, ShakeT, OkWord : LongInt;
  { partie }
  Order : Array[0..NSet - 1] Of LongInt;
  NOrder, WordNo, NWords, Score, Best, Found, Missed, Games, Level, TimerOn, State, ShowT : LongInt;
  AutoAll, SoundOn, TestMode, Seed, Tick, Modal, MenuUp, MenuStale, WasActive, Dirty, LastBtn, DemoT : LongInt;
  Hist : Array[0..3] Of String;
  HistC : Array[0..3] Of LongInt;
  Banner, Banner2, Msg, LastMsg : String;
  BannerC : LongInt;
  { bruitages }
  SndBuf : Array[0..29999] Of Byte;
  SndOfs, SndLen, SndPri : Array[0..15] Of LongInt;
  NSndBuf, SndPrio, SndCur, SndEnd, MdmFn : LongInt;
  NameZ, NameZ2, TxtBuf : Array[0..1023] Of Byte;
  MenuT : Array[0..2047] Of Byte;
  MenuLen : LongInt;
  Font : Array[0..4095] Of Byte;
  FontH : LongInt;
  Qmsg : Array[0..7] Of LongInt;
  LBuf : Array[0..4095] Of Byte;
  LLen : LongInt;


Function WinInitialize(Fl : LongInt) : LongInt; External 'PMWIN';
Function WinCreateMsgQueue(Hab, N : LongInt) : LongInt; External 'PMWIN';
Function WinGetMsg(Hab, P, HF, First, Last : LongInt) : LongInt; External 'PMWIN';
Function WinDispatchMsg(Hab, P : LongInt) : LongInt; External 'PMWIN';
Function WinRegisterClass(Hab, PName, Proc, Style, Cb : LongInt) : LongInt; External 'PMWIN';
Function WinCreateStdWindow(HPar, Style, PFl, PCls, PTitle, CStyle, Hmod, Id, PClient : LongInt) : LongInt; External 'PMWIN';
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
Function WinWindowFromID(HPar, Id : LongInt) : LongInt; External 'PMWIN';
Function WinQuerySysValue(HD, Ix : LongInt) : LongInt; External 'PMWIN';
Function WinStartTimer(Hab, H, Id, Dt : LongInt) : LongInt; External 'PMWIN';
Function WinSetFocus(HD, H : LongInt) : LongInt; External 'PMWIN';
Function WinCalcFrameRect(H, P, FClient : LongInt) : LongInt; External 'PMWIN';
Function WinGetPS(H : LongInt) : LongInt; External 'PMWIN';
Function WinReleasePS(Hps : LongInt) : LongInt; External 'PMWIN';
Function WinQueryCapture(HD : LongInt) : LongInt; External 'PMWIN';
Function WinQueryActiveWindow(HD : LongInt) : LongInt; External 'PMWIN';
Function GpiDrawBits(Hps, PBits, Pbmi, N, P, Rop, Fl : LongInt) : LongInt; External 'PMGPI';
Function VioGetFont(PInfo, H : LongInt) : LongInt; External 'VIOCALLS' Name 'VioGetFont';
Function DosGetDateTime(P : LongInt) : LongInt; External 'DOSCALLS';
Function DosLoadModule(PObj, CbObj, PName, PHmod : LongInt) : LongInt; External 'DOSCALLS';
Function DosQueryProcAddr(H, Ord, PName, PPfn : LongInt) : LongInt; External 'DOSCALLS';
Function KTicks : LongInt; External 'DOSCALLS' Name 'GetTickCount';

{ ==================================================================== }
{ Utilitaires                                                           }
{ ==================================================================== }

Procedure WrB(A, V : LongInt); Register;
Var Q : PByte;
Begin
  Q := Pointer(A);
  Q^ := V;
End;

Function RdB(A : LongInt) : LongInt; Register;
Var Q : PByte;
Begin
  Q := Pointer(A);
  RdB := Q^;
End;

Procedure WrW(A, V : LongInt); Register;
Begin
  WrB(A, V And 255);
  WrB(A + 1, (V Shr 8) And 255);
End;

Procedure WrL(A, V : LongInt); Register;
Begin
  WrW(A, V And $FFFF);
  WrW(A + 2, (V Shr 16) And $FFFF);
End;

Function RdL(A : LongInt) : LongInt; Register;
Begin
  RdL := RdB(A) Or (RdB(A + 1) Shl 8) Or (RdB(A + 2) Shl 16) Or (RdB(A + 3) Shl 24);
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

{ montant avec espaces entre les milliers : 5 000 000 }
Function Money(V : LongInt) : String;
Var S, R : String; K, N : LongInt;
Begin
  S := IStr(Abs(V)); R := '';
  N := 0;
  For K := Length(S) DownTo 1 Do
  Begin
    If (N > 0) And (N Mod 3 = 0) Then R := ' ' + R;
    R := S[K] + R;
    Inc(N);
  End;
  If V < 0 Then R := '-' + R;
  Money := R;
End;

Function Lo16(V : LongInt) : LongInt; Register;
Begin
  Lo16 := V And $FFFF;
End;

Function Hi16(V : LongInt) : LongInt; Register;
Begin
  Hi16 := (V Shr 16) And $FFFF;
End;

Function S16(V : LongInt) : LongInt; Register;
Begin
  V := V And $FFFF;
  If V >= $8000 Then V := V - $10000;
  S16 := V;
End;

Function MinI(A, B : LongInt) : LongInt; Register;
Begin
  If A < B Then MinI := A Else MinI := B;
End;

Function MaxI(A, B : LongInt) : LongInt; Register;
Begin
  If A > B Then MaxI := A Else MaxI := B;
End;

Function Rnd(N : LongInt) : LongInt; Register;
Begin
  Seed := (Seed * 1103515245 + 12345) And $7FFFFFFF;
  If N <= 0 Then Rnd := 0 Else Rnd := (Seed Shr 8) Mod N;
End;

{ racine carree entiere par defaut (Newton). Le depart 2^B (4^B > N) est
  deja au-dessus de la racine : meme resultat qu'en partant de N, en
  quelques pas au lieu d'une quinzaine pour les grands N }
Function ISqrt(N : LongInt) : LongInt; Register;
Var X, Y, B : LongInt;
Begin
  If N <= 0 Then
  Begin
    ISqrt := 0;
    Exit;
  End;
  B := 0; X := N;
  While X > 0 Do
  Begin
    X := X Shr 2;
    Inc(B);
  End;
  X := 1 Shl B;
  Y := (X + N Div X) Div 2;
  While Y < X Do
  Begin
    X := Y;
    Y := (X + N Div X) Div 2;
  End;
  ISqrt := X;
End;

Function Ask(Text, Cap : String; Fl : LongInt) : LongInt;
Begin
  Modal := 1;
  Ask := WinMessageBox(HWND_DESKTOP, Frame, Z(Text), Z2(Cap), 0, Fl Or MB_MOVEABLE);
  Modal := 0;
End;

{ journal : port serie COM1 (mode /TEST) }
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

{ messages de plus de 255 caracteres : texte cumule dans LBuf }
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
  Modal := 1;
  LMsgBox := WinMessageBox(HWND_DESKTOP, Frame, LongInt(@LBuf), Z2(Cap), 0, Fl Or MB_MOVEABLE);
  Modal := 0;
End;

{ ==================================================================== }
{ Mots : accents, familles, verification                                }
{ ==================================================================== }

{ lettre sans accent, en majuscule (page de code 850) }
Function BaseCh(C : LongInt) : LongInt; Register;
Begin
  Case C Of
    130, 136, 137, 138, 144, 210, 211, 212 : C := Ord('E');
    131, 132, 133, 134, 160, 142, 143, 181, 182, 183 : C := Ord('A');
    139, 140, 141, 161, 215, 216 : C := Ord('I');
    147, 148, 149, 162, 153, 226 : C := Ord('O');
    129, 150, 151, 163, 154, 234 : C := Ord('U');
    135, 128 : C := Ord('C');
    152 : C := Ord('Y');
  End;
  If (C >= Ord('a')) And (C <= Ord('z')) Then C := C - 32;
  BaseCh := C;
End;

{ les lettres sont ecrites directement dans le resultat (sans concatenation) }
Function Norm(S : String) : String;
Var K : LongInt; R : String;
Begin
  R[0] := S[0];
  For K := 1 To Length(S) Do R[K] := Chr(BaseCh(Ord(S[K])));
  Norm := R;
End;

{ les familles sont lues sur place (WordSet[I][K]), sans copie }
Function SetCount(I : LongInt) : LongInt; Register;
Var K, N : LongInt;
Begin
  N := 1;
  For K := 1 To Length(WordSet[I]) Do
    If WordSet[I][K] = '|' Then Inc(N);
  SetCount := N;
End;

{ K-ieme mot (0..) de la famille I, tel qu'ecrit (accents) : on repere son
  debut et sa fin, puis une seule copie }
Function Member(I, K : LongInt) : String;
Var P, N, P0, L : LongInt;
Begin
  N := 0; P0 := 0; L := 0;
  If K = 0 Then P0 := 1;
  For P := 1 To Length(WordSet[I]) Do
    If WordSet[I][P] = '|' Then
    Begin
      Inc(N);
      If N = K Then P0 := P + 1;
    End
    Else If N = K Then Inc(L);
  If L = 0 Then Member := '' Else Member := Copy(WordSet[I], P0, L);
End;

{ un mot en majuscules avec ses accents (pour l'affichage) }
Function Upper(S : String) : String;
Var K : LongInt;
Begin
  For K := 1 To Length(S) Do
    If (S[K] >= 'a') And (S[K] <= 'z') Then S[K] := Chr(Ord(S[K]) - 32);
  Upper := S;
End;

Function LevelOK(I : LongInt) : Boolean; Register;
Var L : LongInt;
Begin
  L := Length(Member(I, 0));
  Case Level Of
    0 : LevelOK := L <= 5;
    1 : LevelOK := (L >= 5) And (L <= 7);
    2 : LevelOK := L >= 7;
  Else
    LevelOK := True;
  End;
End;

{ la reponse formee par les tuiles }
Function AnswerStr : String;
Var K : LongInt; R : String;
Begin
  R[0] := Chr(NAns);
  For K := 0 To NAns - 1 Do R[K + 1] := Chr(PoolCh[Ans[K]]);
  AnswerStr := R;
End;

{ 0 : incomplet, 1 : le mot lui-meme, 2 : pas dans la liste, 3 : bon }
Function Judge(A : String) : LongInt;
Var K : LongInt;
Begin
  If Length(A) < NLet Then
  Begin
    Judge := 0;
    Exit;
  End;
  If A = Word_ Then
  Begin
    Judge := 1;
    Exit;
  End;
  Judge := 2;
  For K := 0 To SetCount(CurSet) - 1 Do
    If (K <> CurMem) And (Norm(Member(CurSet, K)) = A) And (A <> Word_) Then Judge := 3;
End;

{ les solutions, sauf le mot Except (la reponse deja trouvee) }
Function Solutions(Except : String) : String;
Var K : LongInt; R : String;
Begin
  R := '';
  For K := 0 To SetCount(CurSet) - 1 Do
    If (K <> CurMem) And (Norm(Member(CurSet, K)) <> Word_) And (Norm(Member(CurSet, K)) <> Except) Then
    Begin
      If R <> '' Then R := R + ', ';
      R := R + Upper(Member(CurSet, K));
    End;
  Solutions := R;
End;

Procedure ClearAnswer;
Var K : LongInt;
Begin
  For K := 0 To MaxL - 1 Do PoolAt[K] := -1;
  NAns := 0;
End;

{ tuile I du jeu de lettres vers la reponse }
Procedure TakeTile(I : LongInt); Register;
Begin
  If (I < 0) Or (I >= NLet) Or (PoolAt[I] >= 0) Or (NAns >= NLet) Then Exit;
  PoolAt[I] := NAns; Ans[NAns] := I;
  Inc(NAns);
End;

{ retire la lettre K de la reponse et les suivantes }
Procedure DropFrom(K : LongInt); Register;
Begin
  While NAns > K Do
  Begin
    Dec(NAns);
    PoolAt[Ans[NAns]] := -1;
  End;
End;

{ lettre tapee : premiere tuile libre portant cette lettre }
Function TypeCh(C : LongInt) : Boolean; Register;
Var I : LongInt;
Begin
  TypeCh := False;
  C := BaseCh(C);
  For I := 0 To NLet - 1 Do
    If (PoolAt[I] < 0) And (PoolCh[I] = C) Then
    Begin
      TakeTile(I);
      TypeCh := True;
      Exit;
    End;
End;

{ melange des tuiles (la reponse suit ses tuiles) }
Procedure Shuffle;
Var K, J, T : LongInt; Perm, NCh, NAt : Array[0..MaxL - 1] Of LongInt;
Begin
  For K := 0 To NLet - 1 Do Perm[K] := K;
  For K := NLet - 1 DownTo 1 Do
  Begin
    J := Rnd(K + 1);
    T := Perm[K]; Perm[K] := Perm[J]; Perm[J] := T;
  End;
  For K := 0 To NLet - 1 Do
  Begin
    NCh[Perm[K]] := PoolCh[K]; NAt[Perm[K]] := PoolAt[K];
  End;
  For K := 0 To NLet - 1 Do
  Begin
    PoolCh[K] := NCh[K]; PoolAt[K] := NAt[K];
  End;
  For K := 0 To NAns - 1 Do Ans[K] := Perm[Ans[K]];
End;

{ indice : garde le debut de la reponse s'il commence une solution, puis place la lettre suivante }
Function GiveHint : Boolean;
Var K, J, Best, BestP, P, C : LongInt; T, A : String;
Begin
  GiveHint := False;
  A := AnswerStr;
  Best := -1; BestP := -1;
  For K := 0 To SetCount(CurSet) - 1 Do
  Begin
    T := Norm(Member(CurSet, K));
    If (K = CurMem) Or (T = Word_) Then Continue;
    P := 0;
    While (P < Length(A)) And (P < Length(T)) And (A[P + 1] = T[P + 1]) Do Inc(P);
    If P > BestP Then
    Begin
      BestP := P; Best := K;
    End;
  End;
  If Best < 0 Then Exit;
  T := Norm(Member(CurSet, Best));
  DropFrom(BestP);
  If NAns >= NLet Then Exit;
  C := Ord(T[NAns + 1]);
  For J := 0 To NLet - 1 Do
    If (PoolAt[J] < 0) And (PoolCh[J] = C) Then
    Begin
      TakeTile(J);
      GiveHint := True;
      Exit;
    End;
End;

{ ==================================================================== }
{ Image en memoire (8 bits, palette en vraies couleurs)                 }
{ ==================================================================== }

Procedure SetPal(I, C : LongInt); Register;
Var A : LongInt;
Begin
  A := LongInt(@Bmi) + 16 + I * 4;
  WrB(A, C And 255); WrB(A + 1, (C Shr 8) And 255); WrB(A + 2, (C Shr 16) And 255);
End;

Function Mix(C1, C2, N, D : LongInt) : LongInt;
Var R, G, B : LongInt;
Begin
  R := ((C1 Shr 16) And 255) + (((C2 Shr 16) And 255) - ((C1 Shr 16) And 255)) * N Div D;
  G := ((C1 Shr 8) And 255) + (((C2 Shr 8) And 255) - ((C1 Shr 8) And 255)) * N Div D;
  B := (C1 And 255) + ((C2 And 255) - (C1 And 255)) * N Div D;
  Mix := (R Shl 16) Or (G Shl 8) Or B;
End;

{ copie de N mots de 4 octets (REP MOVSD : Move copie octet par octet) }
Procedure CopyL(Src, Dst, N : LongInt);
Begin
  asm
    push esi
    push edi
    mov esi,Src
    mov edi,Dst
    mov ecx,N
    cld
    rep movsd
    pop edi
    pop esi
  end;
End;

Procedure Pix(X, Y, C : LongInt); Register;
Begin
  If (X >= 0) And (X < BW) And (Y >= 0) And (Y < BH) Then Fb[(BH - 1 - Y) * BW + X] := C;
End;

{ remplit N octets (N > 0) a l'adresse Dst avec l'octet C : par mots de
  4 octets (REP STOSD), puis les 0 a 3 derniers (REP STOSB) }
Procedure FillB(Dst, N, C : LongInt); Register;
Begin
  asm
    push edi
    mov edi,Dst
    mov eax,C
    and eax,0FFh
    mov edx,01010101h
    mul edx
    mov ecx,N
    mov edx,ecx
    shr ecx,2
    cld
    rep stosd
    mov ecx,edx
    and ecx,3
    rep stosb
    pop edi
  end;
End;

Procedure Rect(X1, Y1, X2, Y2, C : LongInt);
Var X, Y, B : LongInt;
Begin
  If X1 < 0 Then X1 := 0;
  If Y1 < 0 Then Y1 := 0;
  If X2 > BW - 1 Then X2 := BW - 1;
  If Y2 > BH - 1 Then Y2 := BH - 1;
  If X2 < X1 Then Exit;
  If X2 - X1 >= 7 Then
    { rangees de 8 points ou plus : FillB (mots de 4 octets) }
    For Y := Y1 To Y2 Do FillB(LongInt(@Fb[(BH - 1 - Y) * BW + X1]), X2 - X1 + 1, C)
  Else
    For Y := Y1 To Y2 Do
    Begin
      B := (BH - 1 - Y) * BW;
      For X := X1 To X2 Do Fb[B + X] := C;
    End;
End;

Procedure Frame2(X1, Y1, X2, Y2, C : LongInt);
Begin
  Rect(X1, Y1, X2, Y1, C); Rect(X1, Y2, X2, Y2, C);
  Rect(X1, Y1, X1, Y2, C); Rect(X2, Y1, X2, Y2, C);
End;

Procedure Disc(Cx, Cy, R, C : LongInt);
Var Dy, W : LongInt;
Begin
  For Dy := -R To R Do
  Begin
    W := ISqrt(R * R + R - Dy * Dy);
    Rect(Cx - W, Cy + Dy, Cx + W, Cy + Dy, C);
  End;
End;

{ anneau : les points (X, Y) avec (R - T)^2 + (R - T) < X^2 + Y^2 <= R^2 + R ;
  pour chaque rangee, ISqrt (racine entiere par defaut) donne directement
  les deux segments de l'anneau au lieu d'essayer les (2R + 1)^2 points }
Procedure Ring(Cx, Cy, R, T, C : LongInt);
Var X, Y, Hi, Lo, W1, W0 : LongInt;
Begin
  Hi := R * R + R; Lo := (R - T) * (R - T) + (R - T);
  For Y := -R To R Do
  Begin
    W1 := MinI(R, ISqrt(Hi - Y * Y));
    If Lo - Y * Y >= 0 Then W0 := ISqrt(Lo - Y * Y) Else W0 := -1;
    For X := -W1 To -W0 - 1 Do Pix(Cx + X, Cy + Y, C);
    For X := MaxI(W0 + 1, -W1) To W1 Do Pix(Cx + X, Cy + Y, C);
  End;
End;

Procedure RRect(X1, Y1, X2, Y2, R, C : LongInt);
Var Y, D, W : LongInt;
Begin
  For Y := Y1 To Y2 Do
  Begin
    D := 0;
    If Y < Y1 + R Then D := Y1 + R - Y;
    If Y > Y2 - R Then D := Y - (Y2 - R);
    If D > 0 Then W := R - ISqrt(R * R - D * D) Else W := 0;
    Rect(X1 + W, Y, X2 - W, Y, C);
  End;
End;

{ les routines de texte lisent les N caracteres a l'adresse P + 1 (P : la
  chaine) : sans chaine a recopier, leurs variables vont dans les registres }
Procedure FbTextP(X, Y, P, N, C, Sc : LongInt);
Var I, R, K, B, F : LongInt;
Begin
  For I := 1 To N Do
  Begin
    F := RdB(P + I) * FontH;
    For R := 0 To FontH - 1 Do
    Begin
      B := Font[F + R];
      For K := 0 To 7 Do
        If (B And ($80 Shr K)) <> 0 Then
        Begin
          If Sc = 1 Then Pix(X + (I - 1) * 8 + K, Y + R, C)
          Else Rect(X + ((I - 1) * 8 + K) * Sc, Y + R * Sc, X + ((I - 1) * 8 + K) * Sc + Sc - 1, Y + R * Sc + Sc - 1, C);
        End;
    End;
  End;
End;

Procedure FbText(X, Y : LongInt; S : String; C, Sc : LongInt);
Begin
  If FontH = 0 Then Exit;
  FbTextP(X, Y, LongInt(@S), Length(S), C, Sc);
End;

Procedure FbTextSh(X, Y : LongInt; S : String; C, Sc : LongInt);
Begin
  FbText(X + 1, Y + 1, S, C_SHADOW, Sc);
  If Sc > 1 Then FbText(X + 2, Y + 2, S, C_SHADOW, Sc);
  FbText(X, Y, S, C, Sc);
End;

Procedure FbCenter(Cx, Y : LongInt; S : String; C, Sc : LongInt);
Begin
  FbTextSh(Cx - Length(S) * 4 * Sc, Y, S, C, Sc);
End;

Procedure FbMid(Cx, Y : LongInt; S : String; C : LongInt);
Begin
  FbText(Cx - Length(S) * 4, Y, S, C, 1);
End;

{ chiffres etroits (colonnes 1 a 6 de la police, 7 points par chiffre) centres en Cx }
Procedure FbNarrowP(X, Y, P, N, C : LongInt);
Var I, R, K, B, F : LongInt;
Begin
  For I := 1 To N Do
  Begin
    F := RdB(P + I) * FontH;
    For R := 0 To FontH - 1 Do
    Begin
      B := Font[F + R];
      For K := 1 To 6 Do
        If (B And ($80 Shr K)) <> 0 Then Pix(X + (I - 1) * 7 + K - 1, Y + R, C);
    End;
  End;
End;

Procedure FbNarrow(Cx, Y : LongInt; S : String; C : LongInt);
Begin
  If FontH = 0 Then Exit;
  FbNarrowP(Cx - (Length(S) * 7 - 1) Div 2, Y, LongInt(@S), Length(S), C);
End;


Procedure InitPal;
Var I : LongInt;
Begin
  FillChar(Bmi, SizeOf(Bmi), 0);
  WrL(LongInt(@Bmi), 16);
  WrL(LongInt(@Bmi) + 4, BW);
  WrL(LongInt(@Bmi) + 8, BH);
  WrW(LongInt(@Bmi) + 12, 1);
  WrW(LongInt(@Bmi) + 14, 8);
  For I := 0 To 15 Do SetPal(C_BG + I, Mix($0C3420, $1E6A42, I, 15));
  SetPal(C_WHITE, $FFFFFF); SetPal(C_BLACK, $101010); SetPal(C_SHADOW, $051A0E); SetPal(C_TILE, $ECCB8C);
  SetPal(C_TILE2, $B48446); SetPal(C_TILE3, $FBE7BA); SetPal(C_INK, $2A1808); SetPal(C_GOLD, $F4C83C);
  SetPal(C_GOLD2, $A0801C); SetPal(C_TEXT, $E2F2E6); SetPal(C_DIM, $7FA88C); SetPal(C_BLUE, $3C66CC);
  SetPal(C_BLUE2, $223E8A); SetPal(C_BLUE3, $86A2EC); SetPal(C_SLOT, $0A2C18); SetPal(C_SLOTR, $4C8E62);
  SetPal(C_GREEN, $5CD880); SetPal(C_RED, $E8463C); SetPal(C_BANNER, $082012); SetPal(C_USED, $6E7A5E);
  SetPal(C_YEL, $FFE04A); SetPal(C_GREEN2, $2E9A50); SetPal(C_RED2, $A8261E);
End;

{ tuile : Kind 0 bois, 1 vide (tuile prise), 2 bleue (mot donne), 3 verte (bonne reponse), 4 rouge (refusee) }
Procedure Tile(X, Y, W, H, Ch, Kind : LongInt);
Var Body, Lt, Dk, Ink : LongInt; S : String;
Begin
  If Kind = 1 Then
  Begin
    RRect(X, Y, X + W - 1, Y + H - 1, 6, C_SLOT);
    Frame2(X + 2, Y + 2, X + W - 3, Y + H - 3, C_USED);
    Exit;
  End;
  Case Kind Of
    2 : Begin Body := C_BLUE; Lt := C_BLUE3; Dk := C_BLUE2; Ink := C_WHITE; End;
    3 : Begin Body := C_GREEN; Lt := C_TILE3; Dk := C_GREEN2; Ink := C_INK; End;
    4 : Begin Body := C_RED; Lt := C_TILE3; Dk := C_RED2; Ink := C_WHITE; End;
  Else
    Begin Body := C_TILE; Lt := C_TILE3; Dk := C_TILE2; Ink := C_INK; End;
  End;
  RRect(X + 3, Y + 4, X + W + 2, Y + H + 3, 6, C_SHADOW);
  RRect(X, Y, X + W - 1, Y + H - 1, 6, Dk);
  RRect(X, Y, X + W - 1, Y + H - 4, 6, Body);
  Rect(X + 6, Y + 2, X + W - 7, Y + 3, Lt);
  S := Chr(Ch);
  FbText(X + (W - 16) Div 2, Y + (H - 4 - 32) Div 2, S, Ink, 2);
End;

Function PoolX(I : LongInt) : LongInt; Register;
Begin
  PoolX := (BW - NLet * (TW + TGap) + TGap) Div 2 + I * (TW + TGap);
End;

Function WordX(I : LongInt) : LongInt; Register;
Begin
  WordX := (BW - NLet * (SW_ + SGap) + SGap) Div 2 + I * (SW_ + SGap);
End;

Procedure DrawBanner;
Var W, X, Y, H : LongInt;
Begin
  If Banner = '' Then Exit;
  W := MaxI(Length(Banner) * 16, Length(Banner2) * 8) + 32;
  If W > BW - 20 Then W := BW - 20;
  X := (BW - W) Div 2; Y := RowP - 4;
  H := 44;
  If Banner2 <> '' Then H := 66;
  RRect(X + 3, Y + 3, X + W + 3, Y + H + 3, 8, C_SHADOW);
  RRect(X, Y, X + W, Y + H, 8, C_BANNER);
  Frame2(X + 3, Y + 3, X + W - 3, Y + H - 3, BannerC);
  FbCenter(BW Div 2, Y + 8, Banner, BannerC, 2);
  If Banner2 <> '' Then FbMid(BW Div 2, Y + 44, Copy(Banner2, 1, (W - 16) Div 8), C_TEXT);
End;

Procedure RenderScene;
Var Y, K, X, Kind, Off, Wd, C : LongInt; S : String;
Begin
  { le fond ne change pas : il est dessine une fois dans Back, puis recopie }
  If BackOk = 0 Then
  Begin
    For Y := 0 To BH - 1 Do Rect(0, Y, BW - 1, Y, C_BG + MinI(15, Y * 16 Div BH));
    Rect(0, 38, BW - 1, 38, C_DIM);
    CopyL(LongInt(@Fb), LongInt(@Back), SizeOf(Fb) Div 4);
    BackOk := 1;
  End
  Else CopyL(LongInt(@Back), LongInt(@Fb), SizeOf(Fb) Div 4);
  FbTextSh(16, 2, 'ANAGRAMME', C_GOLD, 2);
  S := 'Score : ' + IStr(Score) + '   Record : ' + IStr(Best);
  FbTextSh(BW - 16 - Length(S) * 8, 4, S, C_YEL, 1);
  If State = S_OVER Then S := 'Partie termin' + Chr(130) + 'e'
  Else S := 'Mot ' + IStr(WordNo + 1) + ' sur ' + IStr(NWords) + ' - trouv' + Chr(130) + 's : ' + IStr(Found);
  FbText(BW - 16 - Length(S) * 8, 20, S, C_TEXT, 1);
  If NLet > 0 Then
  Begin
    { le mot donne }
    S := 'Trouvez un anagramme de ' + Chr(174) + ' ' + Shown + ' ' + Chr(175);
    FbCenter(BW Div 2, 46, S, C_TEXT, 1);
    For K := 1 To NLet Do Tile(WordX(K - 1), RowW, SW_, SH_, Ord(Word_[K]), 2);
    { les lettres }
    FbText(8, RowP + 20, 'Lettres', C_DIM, 1);
    For K := 0 To NLet - 1 Do
      If PoolAt[K] >= 0 Then Tile(PoolX(K), RowP, TW, TH, 0, 1) Else Tile(PoolX(K), RowP, TW, TH, PoolCh[K], 0);
    { la reponse }
    FbText(8, RowA + 20, 'R' + Chr(130) + 'ponse', C_DIM, 1);
    Off := 0;
    If ShakeT > 0 Then Off := ((ShakeT Mod 4) - 2) * 3;
    For K := 0 To NLet - 1 Do
    Begin
      X := PoolX(K) + Off;
      If K < NAns Then
      Begin
        Kind := 0;
        If ShakeT > 0 Then Kind := 4;
        If (State = S_SHOW) And (OkWord <> 0) Then Kind := 3;
        Tile(X, RowA, TW, TH, PoolCh[Ans[K]], Kind);
      End
      Else
      Begin
        RRect(X, RowA, X + TW - 1, RowA + TH - 1, 6, C_SLOT);
        Frame2(X + 2, RowA + 2, X + TW - 3, RowA + TH - 3, C_SLOTR);
      End;
    End;
    { chronometre }
    If (TimerOn <> 0) And (TimeMax > 0) Then
    Begin
      Wd := 400 * TimeLeft Div TimeMax;
      C := C_GREEN;
      If TimeLeft < 10 * 25 Then C := C_RED;
      Rect(104, 310, 504, 319, C_SLOT);
      If Wd > 0 Then Rect(104, 310, 104 + Wd, 319, C);
      Frame2(103, 309, 505, 320, C_SLOTR);
      FbText(514, 306, IStr((TimeLeft + 24) Div 25) + ' s', C_TEXT, 1);
      FbText(8, 306, 'Temps', C_DIM, 1);
    End;
  End;
  { historique de la partie }
  For K := 0 To 1 Do
    If Hist[K] <> '' Then
    Begin
      If HistC[K] <> 0 Then C := C_GREEN Else C := C_DIM;
      FbText(16, 330 + K * 17, Hist[K], C, 1);
    End;
  If (State = S_SHOW) Or (State = S_OVER) Then DrawBanner;
End;

{ ==================================================================== }
{ Bruitages (MDM.DLL chargee a l'execution : sans elle, pas de son)     }
{ ==================================================================== }

Procedure MdmInit;
Var H : LongInt; Fail : Array[0..63] Of Byte;
Begin
  MdmFn := 0; H := 0;
  If DosLoadModule(LongInt(@Fail), 64, Z('MDM'), LongInt(@H)) <> 0 Then Exit;
  If DosQueryProcAddr(H, 0, Z('MDMPLAY'), LongInt(@MdmFn)) <> 0 Then MdmFn := 0;
End;

{ appel MDM : debut }
Function MdmPlay(PData, Bytes, Rate, Bits, Ch : LongInt) : LongInt;
Var F, R : LongInt;
Begin
  F := MdmFn; R := 0;
  If F <> 0 Then
    asm
      push ebx
      mov ebx,esp
      mov eax,Ch
      push eax
      mov eax,Bits
      push eax
      mov eax,Rate
      push eax
      mov eax,Bytes
      push eax
      mov eax,PData
      push eax
      mov eax,F
      call eax
      mov esp,ebx
      pop ebx
      mov R,eax
    end;
  MdmPlay := R;
End;
{ appel MDM : fin }

Procedure MakeTone(N, F1, F2, Ms, Vol : LongInt);
Var K, Len, F, Ph, V, Env : LongInt;
Begin
  Len := SndRate * Ms Div 1000;
  If NSndBuf + Len > SizeOf(SndBuf) Then Exit;
  SndOfs[N] := NSndBuf; SndLen[N] := Len; SndPri[N] := SndPrio;
  Ph := 0;
  For K := 0 To Len - 1 Do
  Begin
    F := F1 + (F2 - F1) * K Div Len;
    Ph := (Ph + F * 65536 Div SndRate) And $FFFF;
    If K < 40 Then Env := K * 255 Div 40 Else Env := 255 * (Len - K) Div (Len - 40 + 1);
    If Ph < 32768 Then V := Vol Else V := -Vol;
    If (Ph < 2048) Or ((Ph >= 32768) And (Ph < 34816)) Then V := V Div 2;
    SndBuf[NSndBuf + K] := 128 + V * Env Div 255;
  End;
  NSndBuf := NSndBuf + Len;
End;

Procedure MakeNoise(N, Ms, Vol, Hold : LongInt);
Var K, Len, V, Env, R, H : LongInt;
Begin
  Len := SndRate * Ms Div 1000;
  If NSndBuf + Len > SizeOf(SndBuf) Then Exit;
  SndOfs[N] := NSndBuf; SndLen[N] := Len; SndPri[N] := SndPrio;
  R := 4321 + N; V := 0; H := 0;
  For K := 0 To Len - 1 Do
  Begin
    If H <= 0 Then
    Begin
      R := (R * 1103515245 + 12345) And $7FFFFFFF;
      V := ((R Shr 16) And 255) - 128;
      H := Hold;
    End;
    Dec(H);
    If K < 30 Then Env := K * 255 Div 30 Else Env := 255 * (Len - K) Div (Len - 30 + 1);
    SndBuf[NSndBuf + K] := 128 + V * Vol Div 128 * Env Div 255;
  End;
  NSndBuf := NSndBuf + Len;
End;

Function SndNow : LongInt;
Var T : Array[0..15] Of Byte;
Begin
  Dummy := DosGetDateTime(LongInt(@T));
  SndNow := ((T[0] * 60 + T[1]) * 60 + T[2]) * 1000 + T[3] * 10;
End;

Procedure PlaySnd(N : LongInt); Register;
Var T : LongInt;
Begin
  If (SoundOn = 0) Or (TestMode <> 0) Or (SndLen[N] = 0) Or (MdmFn = 0) Then Exit;
  T := SndNow;
  If (SndPri[N] < SndCur) And (T < SndEnd) And (T >= SndEnd - 60000) Then Exit;
  SndCur := SndPri[N];
  SndEnd := T + SndLen[N] * 1000 Div SndRate;
  Dummy := MdmPlay(LongInt(@SndBuf[SndOfs[N]]), SndLen[N], SndRate, 8, 1);
End;

{ ==================================================================== }
{ Fenetre : PM (texte, boutons, barre d'etat), recopie de l'image        }
{ ==================================================================== }

Procedure FBar(X1, Y1, X2, Y2, C : LongInt);
Var Rc : Array[0..3] Of LongInt;
Begin
  If (X2 < X1) Or (Y2 < Y1) Then Exit;
  Rc[0] := X1; Rc[1] := CH - 1 - Y2; Rc[2] := X2 + 1; Rc[3] := CH - Y1;
  Dummy := WinFillRect(Hps, LongInt(@Rc), C);
End;

Procedure Edge(X1, Y1, X2, Y2, Lt, Dk : LongInt);
Begin
  FBar(X1, Y1, X2, Y1, Lt); FBar(X1, Y1, X1, Y2, Lt);
  FBar(X1, Y2, X2, Y2, Dk); FBar(X2, Y1, X2, Y2, Dk);
End;

Procedure OutTxt(X, Y : LongInt; S : String; Fg, Bg : LongInt);
Var Rc : Array[0..3] Of LongInt;
Begin
  If S = '' Then Exit;
  PutZ(LongInt(@TxtBuf), S);
  Rc[0] := X; Rc[1] := CH - Y - 16; Rc[2] := X + Length(S) * 8; Rc[3] := CH - Y;
  Dummy := WinDrawText(Hps, Length(S), LongInt(@TxtBuf), LongInt(@Rc), Fg, Bg, 0);
End;

Procedure BlitRect(H, X1, Y1, X2, Y2 : LongInt);
Var P : Array[0..7] Of LongInt;
Begin
  If X1 < 0 Then X1 := 0;
  If Y1 < 0 Then Y1 := 0;
  If X2 > BW - 1 Then X2 := BW - 1;
  If Y2 > BH - 1 Then Y2 := BH - 1;
  If (X2 < X1) Or (Y2 < Y1) Then Exit;
  P[0] := OX + X1; P[1] := CH - OY - 1 - Y2; P[2] := OX + X2 + 1; P[3] := CH - OY - Y1;
  P[4] := X1; P[5] := BH - 1 - Y2; P[6] := X2 + 1; P[7] := BH - Y1;
  Dummy := GpiDrawBits(H, LongInt(@Fb), LongInt(@Bmi), 4, LongInt(@P), $CC, 0);
End;

{ indice du premier mot de 4 octets different entre A et B (N mots, N > 0) ;
  N s'ils sont tous egaux (REPE CMPSD) }
Function FirstDiff(A, B, N : LongInt) : LongInt; Register;
Var R : LongInt;
Begin
  R := N;
  asm
    push esi
    push edi
    mov esi,A
    mov edi,B
    mov ecx,N
    cld
    repe cmpsd
    je @fd
    mov eax,N
    sub eax,ecx
    dec eax
    mov R,eax
  @fd:
    pop edi
    pop esi
  end;
  FirstDiff := R;
End;

{ indice du dernier mot different (il y en a au moins un) : REPE CMPSD a rebours }
Function LastDiff(A, B, N : LongInt) : LongInt; Register;
Var R : LongInt;
Begin
  R := 0;
  asm
    push esi
    push edi
    mov ecx,N
    mov eax,ecx
    dec eax
    shl eax,2
    mov esi,A
    add esi,eax
    mov edi,B
    add edi,eax
    std
    repe cmpsd
    cld
    mov R,ecx
    pop edi
    pop esi
  end;
  LastDiff := R;
End;

{ compare Fb a Prv (par mots de 4 octets), met Prv a jour et rend le
  rectangle qui englobe les changements (mots X1..X2, rangees R1..R2 de
  l'image) ; False si rien n'a change. Chaque rangee : premier et dernier
  mot different par REPE CMPSD, puis copie de l'intervalle (les mots
  egaux qu'il contient restent egaux) }
Function ChangedRect(Var X1, R1, X2, R2 : LongInt) : Boolean;
Var R, A, B, NW, F, L : LongInt;
Begin
  NW := BW Div 4;
  X1 := NW; X2 := -1; R1 := -1; R2 := -1;
  A := LongInt(@Fb); B := LongInt(@Prv);
  For R := 0 To BH - 1 Do
  Begin
    F := FirstDiff(A, B, NW);
    If F < NW Then
    Begin
      L := LastDiff(A, B, NW);
      CopyL(A + F * 4, B + F * 4, L - F + 1);
      If R1 < 0 Then R1 := R;
      R2 := R;
      If F < X1 Then X1 := F;
      If L > X2 Then X2 := L;
    End;
    A := A + BW; B := B + BW;
  End;
  ChangedRect := R1 >= 0;
End;

{ recopie le rectangle qui englobe les changements }
Procedure BlitChanged(H : LongInt);
Var X1, X2, R1, R2 : LongInt;
Begin
  If ChangedRect(X1, R1, X2, R2) Then BlitRect(H, X1 * 4, BH - 1 - R2, X2 * 4 + 3, BH - 1 - R1);
End;

Procedure Button(X, Y, W, H : LongInt; S : String; On : Boolean);
Var Fg : LongInt;
Begin
  FBar(X, Y, X + W - 1, Y + H - 1, CLR_PALEGRAY);
  Edge(X, Y, X + W - 1, Y + H - 1, CLR_WHITE, CLR_BLACK);
  Edge(X + 1, Y + 1, X + W - 2, Y + H - 2, CLR_PALEGRAY, CLR_DARKGRAY);
  If On Then Fg := CLR_BLACK Else Fg := CLR_DARKGRAY;
  OutTxt(X + (W - Length(S) * 8) Div 2, Y + (H - 16) Div 2, S, Fg, CLR_PALEGRAY);
End;


Function BtnX(I : LongInt) : LongInt; Register;
Begin
  BtnX := 8 + I * 152;
End;

Function Playing : Boolean;
Begin
  Playing := (State = S_PLAY) And (AutoAll = 0);
End;

Function BtnSig : LongInt;
Begin
  BtnSig := State * 4 + Ord(Playing) * 2 + AutoAll;
End;

Procedure DrawButtons;
Begin
  Button(BtnX(0), BtnY, BtnW, BtnH, 'M' + Chr(130) + 'langer', Playing);
  Button(BtnX(1), BtnY, BtnW, BtnH, 'Indice (?)', Playing);
  If State = S_SHOW Then Button(BtnX(2), BtnY, BtnW, BtnH, 'Mot suivant', AutoAll = 0)
  Else If State = S_OVER Then Button(BtnX(2), BtnY, BtnW, BtnH, 'Nouvelle partie', AutoAll = 0)
  Else Button(BtnX(2), BtnY, BtnW, BtnH, 'Valider', Playing);
  Button(BtnX(3), BtnY, BtnW, BtnH, 'Passer', Playing);
  LastBtn := BtnSig;
End;

Procedure DrawStatus;
Begin
  FBar(0, CH - 22, CW - 1, CH - 1, CLR_PALEGRAY);
  Edge(2, CH - 21, CW - 3, CH - 2, CLR_DARKGRAY, CLR_WHITE);
  OutTxt(8, CH - 19, Copy(Msg, 1, (CW - 16) Div 8), CLR_BLACK, CLR_PALEGRAY);
End;

Procedure PaintAll(H : LongInt);
Begin
  Hps := WinBeginPaint(H, 0, 0);
  FBar(0, 0, CW - 1, CH - 1, CLR_PALEGRAY);
  Edge(OX - 2, OY - 2, OX + BW + 1, OY + BH + 1, CLR_DARKGRAY, CLR_WHITE);
  Edge(OX - 1, OY - 1, OX + BW, OY + BH, CLR_BLACK, CLR_PALEGRAY);
  RenderScene;
  CopyL(LongInt(@Fb), LongInt(@Prv), SizeOf(Fb) Div 4);
  BlitRect(Hps, 0, 0, BW - 1, BH - 1);
  DrawButtons;
  DrawStatus;
  LastMsg := Msg; Dirty := 0;
  Dummy := WinEndPaint(Hps);
End;

Procedure Redraw;
Begin
  If Client <> 0 Then Dummy := WinInvalidateRect(Client, 0, 0);
End;

Procedure Frame1;
Begin
  If (Client = 0) Or (TestMode <> 0) Then Exit;
  If (Dirty = 0) And (Msg = LastMsg) And (BtnSig = LastBtn) Then Exit;
  Hps := WinGetPS(Client);
  If Hps = 0 Then Exit;
  If Dirty <> 0 Then
  Begin
    RenderScene;
    BlitChanged(Hps);
    Dirty := 0;
  End;
  If BtnSig <> LastBtn Then DrawButtons;
  If Msg <> LastMsg Then
  Begin
    LastMsg := Msg;
    DrawStatus;
  End;
  Dummy := WinReleasePS(Hps);
End;

{ ==================================================================== }
{ Bruitages                                                             }
{ ==================================================================== }

Const
  SN_TILE = 0; SN_GOOD = 1; SN_BAD = 2; SN_TICK = 3; SN_END = 4; SN_SHUF = 5;

Procedure MakeSounds;
Begin
  NSndBuf := 0;
  SndPrio := 0; MakeNoise(SN_TILE, 35, 70, 3);          { tuile posee }
  SndPrio := 2; MakeTone(SN_GOOD, 520, 1400, 450, 45);  { bonne reponse }
  SndPrio := 1; MakeTone(SN_BAD, 220, 160, 300, 40);    { refusee }
  SndPrio := 0; MakeTone(SN_TICK, 1800, 1800, 20, 25);  { les dernieres secondes }
  SndPrio := 3; MakeTone(SN_END, 400, 1600, 900, 45);   { fin de partie }
  SndPrio := 0; MakeNoise(SN_SHUF, 220, 50, 2);         { melange }
  SndPrio := 0;
End;

{ ==================================================================== }
{ Deroulement                                                           }
{ ==================================================================== }

Procedure AddHist(S : String; Ok : LongInt);
Begin
  Hist[1] := Hist[0]; HistC[1] := HistC[0];
  Hist[0] := S; HistC[0] := Ok;
End;

Procedure PlayMsg;
Begin
  If AutoAll <> 0 Then Msg := 'D' + Chr(130) + 'monstration : l''ordinateur cherche les anagrammes.'
  Else Msg := 'Formez un autre mot avec ces ' + IStr(NLet) + ' lettres, puis Entr' + Chr(130) + 'e.';
End;

Procedure StartWord;
Var K, J, T, Tries_ : LongInt; S : String;
Begin
  CurSet := Order[WordNo];
  CurMem := Rnd(SetCount(CurSet));
  Shown := Upper(Member(CurSet, CurMem));
  Word_ := Norm(Shown);
  NLet := Length(Word_);
  For K := 0 To NLet - 1 Do PoolCh[K] := Ord(Word_[K + 1]);
  { melange qui ne redonne ni le mot ni une solution }
  Tries_ := 0;
  Repeat
    For K := NLet - 1 DownTo 1 Do
    Begin
      J := Rnd(K + 1);
      T := PoolCh[K]; PoolCh[K] := PoolCh[J]; PoolCh[J] := T;
    End;
    S[0] := Chr(NLet);
    For K := 0 To NLet - 1 Do S[K + 1] := Chr(PoolCh[K]);
    Inc(Tries_);
    T := 0;
    For K := 0 To SetCount(CurSet) - 1 Do
      If Norm(Member(CurSet, K)) = S Then T := 1;
  Until (T = 0) Or (Tries_ > 20);
  ClearAnswer;
  Hints := 0; Tries := 0; ShakeT := 0; OkWord := 0;
  TimeMax := (45 + 5 * NLet) * 25; TimeLeft := TimeMax;
  State := S_PLAY; ShowT := 0; DemoT := 0;
  Banner := ''; Banner2 := '';
  PlayMsg;
  Dirty := 1;
End;

Procedure NewGame;
Var K, J, T : LongInt;
Begin
  NOrder := 0;
  For K := 0 To NSet - 1 Do
    If LevelOK(K) Then
    Begin
      Order[NOrder] := K;
      Inc(NOrder);
    End;
  For K := NOrder - 1 DownTo 1 Do
  Begin
    J := Rnd(K + 1);
    T := Order[K]; Order[K] := Order[J]; Order[J] := T;
  End;
  NWords := MinI(NWords, NOrder);
  WordNo := 0; Score := 0; Found := 0; Missed := 0;
  For K := 0 To 3 Do
  Begin
    Hist[K] := ''; HistC[K] := 0;
  End;
  Inc(Games);
  StartWord;
End;

Procedure EndGame;
Begin
  State := S_OVER; ShowT := 0;
  If Score > Best Then Best := Score;
  Banner := 'PARTIE TERMIN' + Chr(144) + 'E'; BannerC := C_GOLD;
  Banner2 := IStr(Found) + ' mot(s) sur ' + IStr(NWords) + ' - score : ' + IStr(Score) + ' - record : ' + IStr(Best);
  Msg := 'Partie termin' + Chr(130) + 'e : ' + IStr(Score) + ' points. Entr' + Chr(130) + 'e ou F2 : nouvelle partie.';
  PlaySnd(SN_END);
  Dirty := 1;
End;

{ fin d'un mot : Ok = 1 trouve, 0 passe ou temps ecoule }
Procedure FinishWord(Ok : LongInt); Register;
Var P : LongInt;
Begin
  State := S_SHOW; ShowT := 0; OkWord := Ok;
  If Ok <> 0 Then
  Begin
    P := 10 * NLet - 15 * Hints;
    If TimerOn <> 0 Then P := P + (TimeLeft Div 25) Div 2;
    If P < 5 Then P := 5;
    Score := Score + P;
    Inc(Found);
    Banner := 'BRAVO ! +' + IStr(P); BannerC := C_GREEN;
    If Solutions(AnswerStr) <> '' Then Banner2 := 'Autre solution : ' + Solutions(AnswerStr)
    Else Banner2 := Shown + ' ' + Chr(175) + ' ' + AnswerStr;
    AddHist(Shown + ' ' + Chr(175) + ' ' + AnswerStr + ' : +' + IStr(P), 1);
    PlaySnd(SN_GOOD);
  End
  Else
  Begin
    Inc(Missed);
    If TimeLeft <= 0 Then Banner := 'TEMPS ' + Chr(144) + 'COUL' + Chr(144) Else Banner := 'MOT PASS' + Chr(144);
    BannerC := C_RED;
    Banner2 := 'Solution(s) : ' + Solutions('');
    AddHist(Shown + ' ' + Chr(175) + ' ' + Solutions('') + ' : 0', 0);
    PlaySnd(SN_BAD);
  End;
  Msg := 'Entr' + Chr(130) + 'e, clic ou bouton : mot suivant.';
  Dirty := 1;
End;

Procedure NextWord;
Begin
  Inc(WordNo);
  If WordNo >= NWords Then EndGame Else StartWord;
End;

Procedure Validate;
Var J : LongInt; A : String;
Begin
  If State <> S_PLAY Then Exit;
  A := AnswerStr;
  J := Judge(A);
  Case J Of
    0 : Msg := 'Utilisez les ' + IStr(NLet) + ' lettres (il en manque ' + IStr(NLet - NAns) + ').';
    1 : Begin
          Msg := 'C''est le mot donn' + Chr(130) + ' : cherchez un autre mot avec ces lettres.';
          ShakeT := 10; Inc(Tries);
          PlaySnd(SN_BAD);
        End;
    2 : Begin
          Msg := A + ' : ce mot n''est pas dans la liste. Essayez encore !';
          ShakeT := 10; Inc(Tries);
          PlaySnd(SN_BAD);
        End;
  Else
    FinishWord(1);
  End;
  Dirty := 1;
End;

{ demonstration : un indice toutes les 12 pas jusqu'a la solution }
Procedure DemoStep;
Begin
  Inc(DemoT);
  If State = S_PLAY Then
  Begin
    If (DemoT > 30) And (DemoT Mod 12 = 0) Then
    Begin
      If GiveHint Then PlaySnd(SN_TILE);
      Dirty := 1;
      If NAns >= NLet Then Validate;
    End;
  End
  Else If (State = S_SHOW) And (ShowT > 60) Then NextWord
  Else If (State = S_OVER) And (ShowT > 150) Then NewGame;
End;

{ un pas du jeu (40 ms) : chronometre, secousse, demonstration }
Procedure GameTick;
Begin
  Inc(Tick);
  Inc(ShowT);
  If ShakeT > 0 Then
  Begin
    Dec(ShakeT);
    Dirty := 1;
  End;
  If (State = S_PLAY) And (TimerOn <> 0) Then
  Begin
    Dec(TimeLeft);
    If TimeLeft Mod 25 = 0 Then
    Begin
      Dirty := 1;
      If (TimeLeft > 0) And (TimeLeft <= 5 * 25) Then PlaySnd(SN_TICK);
    End;
    If TimeLeft <= 0 Then
    Begin
      TimeLeft := 0;
      FinishWord(0);
    End;
  End;
  If AutoAll <> 0 Then DemoStep;
End;

Procedure TimerTick;
Var Cap : LongInt;
Begin
  If (Modal <> 0) Or (Client = 0) Then Exit;
  { PM ne decoupe pas le dessin par les fenetres qui recouvrent celle-ci : rien n'avance ni n'est
    dessine hors de WM_PAINT pendant qu'un menu est ouvert ou qu'une autre fenetre est active }
  Cap := WinQueryCapture(HWND_DESKTOP);
  If (MenuUp <> 0) And (Cap = 0) Then
  Begin
    Inc(MenuStale);
    If MenuStale > 5 Then MenuUp := 0;
  End
  Else MenuStale := 0;
  If (MenuUp <> 0) Or ((Cap <> 0) And (Cap <> Client)) Or (WinQueryActiveWindow(HWND_DESKTOP) <> Frame) Then
  Begin
    WasActive := 0;
    Exit;
  End;
  If WasActive = 0 Then
  Begin
    WasActive := 1;
    Redraw;
    Exit;
  End;
  GameTick;
  Frame1;
End;

{ ==================================================================== }
{ Commandes, clavier, souris                                            }
{ ==================================================================== }

Procedure SetMark(Id : LongInt; On : Boolean);
Var M : LongInt;
Begin
  M := WinWindowFromID(Frame, $8005);
  If M = 0 Then Exit;
  If On Then Dummy := WinSendMsg(M, MM_SETITEMATTR, Id Or $10000, MIA_CHECKED Or (MIA_CHECKED Shl 16))
  Else Dummy := WinSendMsg(M, MM_SETITEMATTR, Id Or $10000, MIA_CHECKED);
End;

Procedure SetMarks;
Begin
  SetMark(CM_LV0, Level = 0); SetMark(CM_LV1, Level = 1); SetMark(CM_LV2, Level = 2); SetMark(CM_LV3, Level = 3);
  SetMark(CM_TIMER, TimerOn <> 0); SetMark(CM_SOUND, SoundOn <> 0); SetMark(CM_DEMO, AutoAll <> 0);
  SetMark(CM_N10, NWords = 10); SetMark(CM_N20, NWords = 20);
End;

Procedure ShowRules;
Begin
  LClr;
  LAdd('Un anagramme est un mot form' + Chr(130) + ' des m' + Chr(136) + 'mes lettres qu''un autre : CHIEN donne ' +
       'NICHE et CHINE, GARDE donne GRADE. Trouvez un anagramme du mot affich' + Chr(130) + ' sur les tuiles ' +
       'bleues.' + Chr(10) + Chr(10));
  LAdd('Cliquez les tuiles de bois (ou tapez les lettres) pour former la r' + Chr(130) + 'ponse, puis Entr' +
       Chr(130) + 'e. Une lettre de la r' + Chr(130) + 'ponse cliqu' + Chr(130) + 'e revient avec les ' +
       'suivantes ; Retour arri' + Chr(138) + 're enl' + Chr(138) + 've la derni' + Chr(138) + 're, ');
  LAdd(Chr(130) + 'chap vide la r' + Chr(130) + 'ponse, Espace m' + Chr(130) + 'lange les tuiles. Les accents ' +
       'ne comptent pas.' + Chr(10) + Chr(10));
  LAdd('Points : 10 par lettre, plus une demi-seconde de bonus par seconde restante, moins 15 points par ' +
       'indice (? ou F4 : la lettre suivante d''une solution). F5 passe le mot (aucun point). ');
  LAdd('Une partie compte 10 ou 20 mots ; niveaux : facile (5 lettres au plus), moyen (5 ' + Chr(133) + ' 7), ' +
       'difficile (7 et plus), tous.');
  Dummy := LMsgBox('Anagramme - R' + Chr(138) + 'gles du jeu', MB_OK Or MB_INFORMATION);
End;

Procedure AskNew;
Begin
  If (State = S_OVER) Or (AutoAll <> 0) Or (WordNo = 0) Or
     (Ask('Abandonner la partie en cours et en commencer une nouvelle ?', 'Anagramme', MB_YESNO Or MB_QUERY) =
      MBID_YES) Then NewGame;
End;

Procedure Command(Id : LongInt);
Begin
  Case Id Of
    CM_NEW : AskNew;
    CM_SHUFFLE :
      If Playing Then
      Begin
        Shuffle;
        PlaySnd(SN_SHUF);
        Dirty := 1;
      End;
    CM_HINT :
      If Playing Then
      Begin
        If GiveHint Then
        Begin
          Inc(Hints);
          Msg := 'Indice : ' + IStr(Hints) + ' (moins ' + IStr(15 * Hints) + ' points).';
          PlaySnd(SN_TILE);
          If NAns >= NLet Then Validate;
        End;
        Dirty := 1;
      End;
    CM_CHECK :
      If State = S_SHOW Then
      Begin
        If AutoAll = 0 Then NextWord;
      End
      Else If State = S_OVER Then
      Begin
        If AutoAll = 0 Then NewGame;
      End
      Else If Playing Then Validate;
    CM_SKIP :
      If Playing Then FinishWord(0);
    CM_CLEAR :
      If Playing Then
      Begin
        ClearAnswer;
        Dirty := 1;
      End;
    CM_QUIT : Dummy := WinPostMsg(Client, WM_CLOSE, 0, 0);
    CM_LV0, CM_LV1, CM_LV2, CM_LV3 :
      Begin
        Level := Id - CM_LV0;
        SetMarks;
        AskNew;
      End;
    CM_N10, CM_N20 :
      Begin
        If Id = CM_N10 Then NWords := 10 Else NWords := 20;
        SetMarks;
        AskNew;
      End;
    CM_TIMER :
      Begin
        TimerOn := 1 - TimerOn;
        Dirty := 1;
      End;
    CM_SOUND : SoundOn := 1 - SoundOn;
    CM_DEMO :
      Begin
        AutoAll := 1 - AutoAll;
        DemoT := 0;
        If State = S_PLAY Then PlayMsg;
        Dirty := 1;
      End;
    CM_RULES : ShowRules;
    CM_ABOUT : Dummy := Ask('Anagramme pour OS2-Zero (Presentation Manager) : 95 familles d''anagrammes du ' +
                            'fran' + Chr(135) + 'ais, tuiles, chronom' + Chr(138) + 'tre et indices.' + Chr(10) +
                            'R' + Chr(130) + 'alis' + Chr(130) + ' ' + Chr(133) + ' partir du prototype ANAGRAM.PAS ' +
                            'du d' + Chr(130) + 'p' + Chr(147) + 't 7iles ; programme en Pascal compil' + Chr(130) +
                            ' par OS2PC.', 'A propos d''Anagramme', MB_OK Or MB_INFORMATION);
  End;
  SetMarks;
  Frame1;
End;

Function KeyChar(Mp1, Mp2 : LongInt) : Boolean;
Var Fl, Ch, Vk : LongInt;
Begin
  KeyChar := True;
  Fl := Lo16(Mp1); Ch := Lo16(Mp2) And 255; Vk := Hi16(Mp2);
  If ((Fl And KC_KEYUP) <> 0) Or ((Fl And (KC_CTRL Or KC_ALT)) <> 0) Then
  Begin
    KeyChar := False;
    Exit;
  End;
  If (Fl And KC_VIRTUALKEY) <> 0 Then
  Begin
    Case Vk Of
      VK_F1 : Begin Command(CM_RULES); Exit; End;
      VK_F2 : Begin Command(CM_NEW); Exit; End;
      VK_F4 : Begin Command(CM_HINT); Exit; End;
      VK_F5 : Begin Command(CM_SKIP); Exit; End;
      VK_NEWLINE, VK_ENTER : Begin Command(CM_CHECK); Exit; End;
      VK_SPACE : Begin Command(CM_SHUFFLE); Exit; End;
      VK_ESC, VK_DELETE : Begin Command(CM_CLEAR); Exit; End;
      VK_BACKSPACE :
        Begin
          If Playing And (NAns > 0) Then
          Begin
            DropFrom(NAns - 1);
            Dirty := 1;
            Frame1;
          End;
          Exit;
        End;
    End;
  End;
  If (Fl And KC_CHAR) <> 0 Then
  Begin
    If Chr(Ch) = '?' Then Command(CM_HINT)
    Else If Chr(Ch) = ' ' Then Command(CM_SHUFFLE)
    Else If Playing And (BaseCh(Ch) >= Ord('A')) And (BaseCh(Ch) <= Ord('Z')) Then
    Begin
      If TypeCh(Ch) Then
      Begin
        PlaySnd(SN_TILE);
        Dirty := 1;
        If NAns >= NLet Then Validate;
      End
      Else Msg := 'Plus de lettre ' + Chr(BaseCh(Ch)) + ' libre.';
      Frame1;
    End
    Else KeyChar := False;
    Exit;
  End;
  KeyChar := False;
End;

Procedure Click(Mx, My : LongInt);
Var X, Y, K : LongInt;
Begin
  X := Mx; Y := CH - 1 - My;
  If (Y >= BtnY) And (Y < BtnY + BtnH) Then
  Begin
    If (X >= BtnX(0)) And (X < BtnX(0) + BtnW) Then Command(CM_SHUFFLE)
    Else If (X >= BtnX(1)) And (X < BtnX(1) + BtnW) Then Command(CM_HINT)
    Else If (X >= BtnX(2)) And (X < BtnX(2) + BtnW) Then Command(CM_CHECK)
    Else If (X >= BtnX(3)) And (X < BtnX(3) + BtnW) Then Command(CM_SKIP);
    Exit;
  End;
  X := X - OX; Y := Y - OY;
  If (State = S_SHOW) Or (State = S_OVER) Then
  Begin
    If (X >= 0) And (X < BW) And (Y >= 0) And (Y < BH) Then Command(CM_CHECK);
    Exit;
  End;
  If Not Playing Then Exit;
  For K := 0 To NLet - 1 Do
    If (X >= PoolX(K)) And (X < PoolX(K) + TW) Then
    Begin
      If (Y >= RowP) And (Y < RowP + TH) And (PoolAt[K] < 0) Then
      Begin
        TakeTile(K);
        PlaySnd(SN_TILE);
        Dirty := 1;
        If NAns >= NLet Then Validate;
      End
      Else If (Y >= RowA) And (Y < RowA + TH) And (K < NAns) Then
      Begin
        DropFrom(K);
        Dirty := 1;
      End;
    End;
  Frame1;
End;

Function MainProc(H, Msg0, Mp1, Mp2 : LongInt) : LongInt;
Var Rc : Array[0..3] Of LongInt;
Begin
  MainProc := 0;
  Case Msg0 Of
    WM_SIZE :
      Begin
        Dummy := WinQueryWindowRect(H, LongInt(@Rc));
        CW := Rc[2]; CH := Rc[3];
      End;
    WM_PAINT : PaintAll(H);
    WM_TIMER : If Lo16(Mp1) = 1 Then TimerTick;
    WM_BUTTON1DOWN :
      Begin
        Dummy := WinSetFocus(HWND_DESKTOP, H);
        Click(S16(Mp1), S16(Mp1 Shr 16));
        MainProc := 1;
      End;
    WM_COMMAND : Command(Lo16(Mp1));
    WM_INITMENU : MenuUp := 1;
    WM_MENUEND : MenuUp := 0;
    WM_CHAR :
      If Not KeyChar(Mp1, Mp2) Then MainProc := WinDefWindowProc(H, Msg0, Mp1, Mp2) Else MainProc := 1;
    WM_CLOSE : Dummy := WinPostMsg(H, WM_QUIT, 0, 0);
  Else
    MainProc := WinDefWindowProc(H, Msg0, Mp1, Mp2);
  End;
End;

{ ==================================================================== }
{ Essais (/TEST)                                                        }
{ ==================================================================== }

Function Sorted(S : String) : String;
Var I, J : LongInt; C : Char;
Begin
  For I := 1 To Length(S) - 1 Do
    For J := I + 1 To Length(S) Do
      If S[J] < S[I] Then
      Begin
        C := S[I]; S[I] := S[J]; S[J] := C;
      End;
  Sorted := S;
End;

Procedure RunTests;
Var Ok, I, K, J, Bad, NW, N, G : LongInt; S, A : String;
Begin
  Ok := 0;
  Log('ANAGRAM /TEST : debut');
  { TEST1 : chaque famille a au moins deux mots differents, tous des memes lettres }
  Bad := 0; NW := 0;
  For I := 0 To NSet - 1 Do
  Begin
    S := Sorted(Norm(Member(I, 0)));
    If SetCount(I) < 2 Then Inc(Bad);
    For K := 0 To SetCount(I) - 1 Do
    Begin
      Inc(NW);
      If Sorted(Norm(Member(I, K))) <> S Then
      Begin
        Inc(Bad);
        Log('  famille fausse : ' + WordSet[I]);
      End;
      For J := K + 1 To SetCount(I) - 1 Do
        If Norm(Member(I, K)) = Norm(Member(I, J)) Then Inc(Bad);
    End;
  End;
  If Bad = 0 Then
  Begin
    Inc(Ok);
    Log('TEST1 OK ' + IStr(NSet) + ' familles, ' + IStr(NW) + ' mots, memes lettres');
  End
  Else Log('TEST1 ECHEC ' + IStr(Bad));
  { TEST2 : accents }
  Bad := 0;
  If Norm('G'#130'rant') <> 'GERANT' Then Inc(Bad);
  If Norm(#144'tincelle') <> 'ETINCELLE' Then Inc(Bad);
  If Norm('Cr'#131'ne') <> 'CRANE' Then Inc(Bad);
  If Norm('Cano'#137) <> 'CANOE' Then Inc(Bad);
  If Norm('M'#136'la') <> 'MELA' Then Inc(Bad);
  If Bad = 0 Then
  Begin
    Inc(Ok);
    Log('TEST2 OK accents');
  End
  Else Log('TEST2 ECHEC ' + IStr(Bad));
  { TEST3 : chaque mot de chaque famille, resolu par les indices seuls }
  Bad := 0; N := 0;
  Seed := 99;
  For I := 0 To NSet - 1 Do
    For K := 0 To SetCount(I) - 1 Do
    Begin
      Order[0] := I; WordNo := 0;
      StartWord;
      CurMem := K; Shown := Upper(Member(I, K)); Word_ := Norm(Shown); NLet := Length(Word_);
      For J := 0 To NLet - 1 Do PoolCh[J] := Ord(Word_[J + 1]);
      Shuffle; ClearAnswer;
      J := 0;
      While (NAns < NLet) And (J < 30) Do
      Begin
        If Not GiveHint Then J := 99;
        Inc(J);
      End;
      If Judge(AnswerStr) = 3 Then Inc(N) Else Inc(Bad);
    End;
  If Bad = 0 Then
  Begin
    Inc(Ok);
    Log('TEST3 OK ' + IStr(N) + ' mots resolus par les indices');
  End
  Else Log('TEST3 ECHEC ' + IStr(Bad) + ' mot(s) non resolus');
  { TEST4 : reponses refusees (le mot lui-meme, incomplete, absente de la liste) }
  Bad := 0;
  Order[0] := 5; WordNo := 0;
  StartWord;
  For J := 1 To NLet Do
    If Not TypeCh(Ord(Word_[J])) Then Inc(Bad);
  If Judge(AnswerStr) <> 1 Then Inc(Bad);
  DropFrom(NLet - 1);
  If Judge(AnswerStr) <> 0 Then Inc(Bad);
  A := Word_;
  S := Copy(A, 2, 255) + A[1];
  ClearAnswer;
  For J := 1 To NLet Do Dummy := Ord(TypeCh(Ord(S[J])));
  If (Judge(AnswerStr) <> 2) And (Judge(AnswerStr) <> 3) Then Inc(Bad);
  If TypeCh(Ord('Q')) And (Pos('Q', Word_) = 0) Then Inc(Bad);
  If Bad = 0 Then
  Begin
    Inc(Ok);
    Log('TEST4 OK reponses refusees');
  End
  Else Log('TEST4 ECHEC ' + IStr(Bad));
  { TEST5 : 50 parties jouees par la demonstration (indices), tous niveaux }
  Bad := 0; G := 0;
  AutoAll := 1; TimerOn := 1;
  For I := 1 To 50 Do
  Begin
    Level := I Mod 4;
    If I Mod 2 = 0 Then NWords := 10 Else NWords := 20;
    NewGame;
    N := 0;
    While (State <> S_OVER) And (N < 50000) Do
    Begin
      Inc(N); Inc(ShowT);
      If State = S_PLAY Then
      Begin
        Dec(TimeLeft);
        If TimeLeft <= 0 Then FinishWord(0);
      End;
      DemoStep;
    End;
    If (State <> S_OVER) Or (Found <> NWords) Then Inc(Bad);
    G := G + Score;
  End;
  If Bad = 0 Then
  Begin
    Inc(Ok);
    Log('TEST5 OK 50 parties, tous les mots trouves, points ' + IStr(G));
  End
  Else Log('TEST5 ECHEC ' + IStr(Bad));
  Log('ANAGRAM /TEST : ' + IStr(Ok) + '/5 essais reussis');
  Log('ANAGRAM /TEST : fin');
End;

{ ==================================================================== }
{ Mesure (/BENCH) : sans fenetre ni son, resultats sur COM1             }
{ ==================================================================== }

{ Trois tours ; dans chaque tour : palette et sons (InitPal et
  MakeSounds, 20 fois) ; une demonstration de 3 000 pas avec l'image de
  chaque pas qui change (comme Frame1 : RenderScene, puis la comparaison
  avec l'image precedente de BlitChanged) ; l'image seule (RenderScene,
  300 fois, pendant une demonstration) ; la simulation seule
  (demonstration de 30 000 pas sans image). Les empreintes (hachage des
  tampons, une image sur 32) doivent etre les memes d'une version du
  programme a l'autre ; le temps du hachage est retire des mesures. }

Var
  BenchH, BenchHT : LongInt;

Procedure BenchBuf(A, N : LongInt);
Var I, H, T : LongInt; P : PByte;
Begin
  T := KTicks;
  H := BenchH;
  For I := 0 To N - 1 Do
  Begin
    P := Pointer(A + I);
    H := H * 31 + P^;
  End;
  BenchH := H;
  BenchHT := BenchHT + KTicks - T;
End;

Procedure BenchStr(S : String);
Var I : LongInt;
Begin
  For I := 1 To Length(S) Do BenchH := BenchH * 31 + Ord(S[I]);
End;

Procedure BenchLog(Tour : LongInt; S : String; T : LongInt);
Begin
  Log('ANAGRAM /BENCH : tour ' + IStr(Tour) + ' : ' + S + ' ' + IStr(T) + ' ms, empreinte ' + IStr(BenchH));
End;

Procedure BenchGame(Sd : LongInt);
Begin
  Seed := Sd; AutoAll := 1; Level := 3; TimerOn := 1; NWords := 10; Best := 0; Games := 0; DemoT := 0;
  Banner := ''; Banner2 := ''; ShowT := 0; ShakeT := 0;
  NewGame;
End;

Procedure RunBench;
Var Tour, K, N, T, Tot, X1, R1, X2, R2, Nb : LongInt;
Begin
  Log('ANAGRAM /BENCH : debut');
  LoadFont;
  For Tour := 1 To 3 Do
  Begin
    Tot := 0;
    { palette et sons }
    BenchH := 0; BenchHT := 0;
    T := KTicks;
    For K := 1 To 20 Do
    Begin
      InitPal;
      MakeSounds;
    End;
    T := KTicks - T;
    BenchBuf(LongInt(@Bmi), SizeOf(Bmi));
    BenchBuf(LongInt(@SndBuf), NSndBuf);
    BenchLog(Tour, 'palette et sons (x20)', T); Tot := Tot + T;
    { demonstration avec l'image }
    BenchGame(1234);
    FillChar(Prv, SizeOf(Prv), 0);
    Nb := 0;
    BenchH := 0; BenchHT := 0;
    T := KTicks;
    For N := 1 To 3000 Do
    Begin
      GameTick;
      If Dirty <> 0 Then
      Begin
        RenderScene;
        If ChangedRect(X1, R1, X2, R2) Then Nb := Nb + (X2 - X1 + 1) * (R2 - R1 + 1);
        Dirty := 0;
      End;
      If N Mod 32 = 0 Then BenchBuf(LongInt(@Fb), SizeOf(Fb));
    End;
    T := KTicks - T - BenchHT;
    BenchH := (BenchH * 31 + Nb) * 31 + Score;
    BenchLog(Tour, 'demonstration de 3000 pas avec image (' + IStr(Games) + ' parties, score ' + IStr(Score) + ')', T);
    Tot := Tot + T;
    { image seule }
    BenchGame(99);
    BenchH := 0; BenchHT := 0;
    T := KTicks;
    For N := 1 To 300 Do
    Begin
      GameTick; GameTick; GameTick;
      RenderScene;
      If N Mod 8 = 0 Then BenchBuf(LongInt(@Fb), SizeOf(Fb));
    End;
    T := KTicks - T - BenchHT;
    BenchLog(Tour, 'image (x300)', T); Tot := Tot + T;
    { simulation seule }
    BenchGame(4321);
    BenchH := 0; BenchHT := 0;
    T := KTicks;
    For N := 1 To 30000 Do GameTick;
    T := KTicks - T;
    BenchStr(Hist[0]); BenchStr(Hist[1]); BenchStr(Msg);
    BenchH := (BenchH * 31 + Score) * 31 + Games;
    BenchLog(Tour, 'simulation seule 30000 pas (' + IStr(Games) + ' parties, score ' + IStr(Score) + ')', T);
    Tot := Tot + T;
    Log('ANAGRAM /BENCH : tour ' + IStr(Tour) + ' : total ' + IStr(Tot) + ' ms');
  End;
  Log('ANAGRAM /BENCH : fin');
End;

{ ==================================================================== }
{ Menus                                                                 }
{ ==================================================================== }

Var
  MStk, MCnt : Array[0..7] Of LongInt;
  MDepth : LongInt;

Procedure MB(V : LongInt);
Begin
  MenuT[MenuLen] := V And 255;
  Inc(MenuLen);
End;

Procedure MW(V : LongInt);
Begin
  MB(V And 255); MB((V Shr 8) And 255);
End;

Procedure MenuOpen;
Begin
  MStk[MDepth] := MenuLen; MCnt[MDepth] := 0;
  Inc(MDepth);
  MW(0); MW(0); MW(0);
End;

Procedure MenuClose;
Var H : LongInt;
Begin
  Dec(MDepth);
  H := MStk[MDepth];
  WrW(LongInt(@MenuT) + H, MenuLen - H);
  WrW(LongInt(@MenuT) + H + 4, MCnt[MDepth]);
End;

Procedure MItem(Style_, Attr, Id : LongInt; S : String);
Var K : LongInt;
Begin
  If MDepth > 0 Then Inc(MCnt[MDepth - 1]);
  MW(Style_); MW(Attr); MW(Id);
  If (Style_ And MIS_SEPARATOR) = 0 Then
  Begin
    For K := 1 To Length(S) Do MB(Ord(S[K]));
    MB(0);
  End;
End;

Procedure MSep;
Begin
  MItem(MIS_SEPARATOR, 0, 0, '');
End;

{ police 8 x 16 du VGA (VIOCALLS) }
Procedure LoadFont;
Var P, K : LongInt; Inf : Array[0..15] Of Byte;
Begin
  FontH := 0;
  For K := 0 To 15 Do Inf[K] := 0;
  WrW(LongInt(@Inf), 14); WrW(LongInt(@Inf) + 2, 1);
  If VioGetFont(LongInt(@Inf), 0) <> 0 Then Exit;
  P := RdL(LongInt(@Inf) + 8);
  K := Inf[6] Or (Inf[7] Shl 8);
  If (P = 0) Or (K < 8) Or (K > 16) Then Exit;
  FontH := K;
  For K := 0 To 256 * FontH - 1 Do Font[K] := RdB(P + K);
End;


Procedure BuildMenu;
Begin
  MenuLen := 0; MDepth := 0;
  MenuOpen;
  MItem(MIS_TEXT Or MIS_SUBMENU, 0, 100, '~Partie');
  MenuOpen;
  MItem(MIS_TEXT, 0, CM_NEW, '~Nouvelle partie' + Chr(9) + 'F2');
  MSep;
  MItem(MIS_TEXT, 0, CM_CHECK, '~Valider' + Chr(9) + 'Entr' + Chr(130) + 'e');
  MItem(MIS_TEXT, 0, CM_SHUFFLE, '~M' + Chr(130) + 'langer les lettres' + Chr(9) + 'Espace');
  MItem(MIS_TEXT, 0, CM_CLEAR, '~Effacer la r' + Chr(130) + 'ponse' + Chr(9) + 'Echap');
  MItem(MIS_TEXT, 0, CM_HINT, '~Indice' + Chr(9) + 'F4');
  MItem(MIS_TEXT, 0, CM_SKIP, '~Passer le mot' + Chr(9) + 'F5');
  MSep;
  MItem(MIS_TEXT, 0, CM_QUIT, '~Quitter');
  MenuClose;
  MItem(MIS_TEXT Or MIS_SUBMENU, 0, 200, '~Options');
  MenuOpen;
  MItem(MIS_TEXT, 0, CM_LV0, 'Niveau ~facile (5 lettres au plus)');
  MItem(MIS_TEXT, 0, CM_LV1, 'Niveau ~moyen (5 ' + Chr(133) + ' 7 lettres)');
  MItem(MIS_TEXT, 0, CM_LV2, 'Niveau ~difficile (7 lettres et plus)');
  MItem(MIS_TEXT, 0, CM_LV3, '~Tous les mots');
  MSep;
  MItem(MIS_TEXT, 0, CM_N10, 'Partie de ~10 mots');
  MItem(MIS_TEXT, 0, CM_N20, 'Partie de ~20 mots');
  MSep;
  MItem(MIS_TEXT, 0, CM_TIMER, '~Chronom' + Chr(138) + 'tre');
  MItem(MIS_TEXT, 0, CM_SOUND, '~Son');
  MItem(MIS_TEXT, 0, CM_DEMO, 'D' + Chr(130) + 'm~onstration');
  MenuClose;
  MItem(MIS_TEXT Or MIS_SUBMENU, 0, 300, 'A~ide');
  MenuOpen;
  MItem(MIS_TEXT, 0, CM_RULES, '~R' + Chr(138) + 'gles du jeu' + Chr(9) + 'F1');
  MSep;
  MItem(MIS_TEXT, 0, CM_ABOUT, '~A propos d''Anagramme');
  MenuClose;
  MenuClose;
End;

Var
  Flg, Sw, Sh, Fw, Fh, M, K, E, X, Y : LongInt;
  Dt : Array[0..15] Of Byte;
  Rc : Array[0..3] Of LongInt;
  S : String;

BEGIN
  FillChar(Dt, SizeOf(Dt), 0);
  Dummy := DosGetDateTime(LongInt(@Dt));
  Seed := Dt[0] * 3600 + Dt[1] * 60 + Dt[2] + Dt[3] * 7919;
  Msg := ''; LastMsg := '-'; AutoAll := 0; Banner := ''; Banner2 := ''; Tick := 0; Client := 0; Frame := 0;
  SoundOn := 1; SndCur := 0; SndEnd := 0; TestMode := 0; Dirty := 1; LastBtn := -1; Modal := 0;
  MenuUp := 0; MenuStale := 0; WasActive := 1; CW := CWant; CH := CHWant; BannerC := C_GOLD;
  MdmFn := 0; FontH := 0; DemoT := 0; Level := 3; TimerOn := 1; NWords := 10; Best := 0; Games := 0; NLet := 0;
  For K := 1 To ParamCount Do
  Begin
    S := ParamStr(K);
    For E := 1 To Length(S) Do S[E] := UpCase(S[E]);
    If (Length(S) > 6) And (Copy(S, 1, 6) = '/SEED:') Then Val(Copy(S, 7, 20), Seed, E);
    If S = '/AUTO' Then AutoAll := 1;
    If S = '/NOSOUND' Then SoundOn := 0;
    If S = '/TEST' Then TestMode := 1;
    If S = '/BENCH' Then TestMode := 2;
  End;
  If TestMode = 2 Then
  Begin
    RunBench;
    Halt(0);
  End;
  If TestMode <> 0 Then
  Begin
    RunTests;
    Halt(0);
  End;
  MakeSounds;
  MdmInit;
  Hab := WinInitialize(0);
  Hmq := WinCreateMsgQueue(Hab, 64);
  LoadFont;
  InitPal;
  Dummy := WinRegisterClass(Hab, Z('ANAGRAM'), LongInt(@MainProc), 0, 0);
  Flg := FCF_TITLEBAR Or FCF_SYSMENU Or FCF_MINBUTTON Or FCF_DLGBORDER Or FCF_TASKLIST;
  Frame := WinCreateStdWindow(HWND_DESKTOP, 0, LongInt(@Flg), Z('ANAGRAM'), Z2('Anagramme'), 0, 0, 0,
                              LongInt(@Client));
  BuildMenu;
  M := WinCreateMenu(Frame, LongInt(@MenuT));
  Rc[0] := 0; Rc[1] := 0; Rc[2] := CWant; Rc[3] := CHWant;
  Dummy := WinCalcFrameRect(Frame, LongInt(@Rc), 0);
  Fw := Rc[2] - Rc[0]; Fh := Rc[3] - Rc[1];
  Sw := WinQuerySysValue(HWND_DESKTOP, 20); Sh := WinQuerySysValue(HWND_DESKTOP, 21);
  X := (Sw - Fw) Div 2; Y := (Sh - Fh) Div 2;
  If X < 0 Then X := 0;
  If Y < 0 Then Y := Sh - Fh;
  NewGame;
  SetMarks;
  Dummy := WinSetWindowPos(Frame, HWND_TOP, X, Y, Fw, Fh, SWP_SIZE Or SWP_MOVE Or SWP_ZORDER Or SWP_SHOW Or
                           SWP_ACTIVATE);
  Dummy := WinStartTimer(Hab, Client, 1, 40);
  Dummy := WinSetFocus(HWND_DESKTOP, Client);
  While WinGetMsg(Hab, LongInt(@Qmsg), 0, 0, 0) <> 0 Do Dummy := WinDispatchMsg(Hab, LongInt(@Qmsg));
  Dummy := WinDestroyWindow(Frame);
END.
