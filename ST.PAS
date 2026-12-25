{ @author: Sylvain Maltais (support@gladir.com)
  @created: 2026
  @website(https://www.gladir.com/os2-0)
  @abstract(Target: OS2PC -COS2)
  @description: ST - Zero Scream Tracker, lecteur et editeur de modules
                musicaux .STM (Scream Tracker 2) et .MOD (ProTracker,
                NoiseTracker, SoundTracker) en mode texte, a la facon de
                Scream Tracker 2.2 (session plein ecran ou fenetre OS/2).
}

(* Compilation : OS2PC ST.PAS ST.EXE

  Zero Scream Tracker reprend la disposition et la facon de travailler de
  Scream Tracker 2.2 (le tracker de MS-DOS) : bandeau rouge en haut
  (Octave, Sample, Volume, Tempo, Morceau a gauche ; Pattern, Canal,
  GVolume et canaux actifs a droite), barre de menus bleue (Fichier,
  Jouer, Edition, Autres, Patterns, Samples, Bibliotheque, F10=AIDE) avec
  ses menus deroulants, editeur de patterns (lignes 00 a 63, cellules
  "note octave instrument volume effet" : C-2 06 .. .00), ecran de
  lecture (vumetres et samples joues), ligne d'etat en bas (Lecture,
  Boucle, Ordre, Pattern, Ligne, Joue %). C'est une realisation propre a
  OS2-Zero : aucun texte, aucune police, aucun module ni echantillon ne
  vient du logiciel d'origine ; textes en francais.

  Parties du programme :
    1. declarations, appels du systeme, utilitaires (MulDiv en
       assembleur : multiplication 32 x 32 -> 64 bits puis division) ;
    2. le morceau en memoire : 128 patterns de 64 lignes et 8 canaux au
       plus, 31 samples (donnees 8 bits signees allouees a leur taille),
       liste des ordres, tables des periodes d'Amiga ;
    3. chargement : .MOD (M.K., M!K!, FLT4, FLT8, 2CHN/4CHN/6CHN/8CHN,
       CD81, OKTA, ancien format a 15 instruments sans signature) et .STM
       (!Scream!, BMOD2STM, WUZAMOD!...) ; le fichier est lu en entier
       (6 Mo au plus) et chaque lecture est verifiee : un fichier
       tronque, corrompu ou sans echantillon ne plante pas (le message
       dit ce qui manque) ; samples .WAV (8/16 bits, mono/stereo, toute
       frequence : converti en 8 bits mono, reechantillonne a 8363 Hz
       pour un .MOD), .SMP et brut (8 bits signes) ;
    4. sauvegarde .MOD (M.K. ou 6CHN/8CHN) et .STM (2.21), avec la
       conversion des effets d'un format a l'autre (un effet sans
       equivalent est compte et signale) ;
    5. lecteur : sequenceur a la ProTracker (vitesse et tempo BPM,
       arpege, glissements, porte de ton, vibrato, tremolo, glissement de
       volume, decalage d'echantillon, saut de position, coupure de
       pattern, effets Exx : glissements fins, boucle de pattern,
       redeclenchement, coupure et retard de note, retard de pattern,
       finetune, formes d'onde) et a la Scream Tracker 2 pour un .STM
       (effets A a J, tempo de ST2 : le chiffre haut de Axx donne la
       vitesse, le chiffre bas la duree du tic, colonne volume, tremor) ;
       mixage en entiers (positions en virgule fixe 16.16), interpolation
       lineaire en mode haute qualite (H), stereo a la facon de l'Amiga
       (canaux 1 et 4 a gauche, 2 et 3 a droite) avec separation
       reglable, 16 bits a 44,1 kHz ou 22 kHz ;
    6. son : MDM.DLL en flux (MdmStream, MdmFeed). Un fil d'execution
       separe (DosCreateThread) mixe le son 300 ms en avance (100 ms
       pour une note jouee au clavier) dans un anneau d'une seconde :
       l'ecran, le clavier et l'edition ne bloquent jamais le son. Toutes les commandes (jouer, arreter,
       note jouee au clavier) passent par ce fil. Sans carte son, le
       morceau avance a l'horloge (lecture muette) ;
    7. ecran, clavier et souris (comme Zero QuickPascal) : cellules en
       memoire recopiees par VioWrtCellStr, clavier par KrnKbdRead (codes
       de balayage : le clavier de piano ne depend pas de la disposition
       du clavier), souris par MOUCALLS en plein ecran et par la console
       de PMVIOP dans une fenetre OS/2 ;
    8. ecrans : editeur de patterns, liste des ordres, samples, lecture,
       bibliotheque (selecteur de fichiers), aide, boites de dialogue ;
    9. commandes des menus et des touches ;
   10. /TEST, /PLAY, /WAV et le programme principal.

  Clavier de l'editeur de patterns (touches de piano par leur position) :
    rangee Z S X D C V G B H N J M , L . ; /   octave courante
    rangee Q 2 W 3 E R 5 T 6 Y 7 U I 9 O 0 P   octave suivante
    1 coupure de note (^^^), Suppr efface le champ, Inser et Retour
    arriere inserent ou retirent une ligne du canal, Tab / Maj+Tab canal
    suivant ou precedent, Ctrl+Gauche/Droite sample precedent ou suivant,
    Ctrl+Haut/Bas octave, + et - (pave numerique) pattern suivant ou
    precedent ; blocs : Alt+D debut, Alt+T fin, Alt+L pattern entier,
    Alt+K canal entier, Alt+C copier, Alt+Z effacer, Alt+I coller,
    Alt+O ecraser, Alt+Q et Alt+R transposer d'un demi-ton, Alt+N et
    Alt+V instrument et volume courants, Alt+U demarquer.
    Menus (demande 204) : Alt + la lettre en surbrillance ouvre le menu,
    depuis tous les ecrans et meme barre ouverte, comme dans les
    programmes d'OS/2 : Alt+F Fichier, Alt+J Jouer, Alt+E Edition, Alt+A
    Autres, Alt+P Patterns, Alt+S Samples, Alt+B Bibliotheque. Les
    commandes de bloc qui prenaient ces lettres (B, E, P, S et A, a la
    Scream Tracker 2) passent a D, T, I, N et R.
    F1/F10 aide, F2 patterns, F3 samples, F4 ordres, F5 jouer le
    morceau, F6 jouer le pattern, F7 jouer depuis la ligne, F8 arreter,
    F9 bibliotheque, Echap ou Alt seul : barre de menus, H haute qualite
    (ecran de lecture).

  Syntaxe :
    ST [fichier.MOD | fichier.STM]   interface (le fichier est charge et joue)
    ST /PLAY fichier                 lecture en mode texte simple, fin du
                                     morceau ou Echap pour quitter
    ST /WAV fichier sortie.WAV       rendu du morceau dans un fichier WAV
    ST /?                            aide
    ST /TEST                         essais automatiques (resultats sur COM1)
  Sans fichier, Zero Scream Tracker se place dans C:\ST (exemples). *)

Program ST;

{$R-,S-,I-}

Uses DOS;

{ ==================================================================== }
{ Partie 1 - Declarations, appels du systeme, utilitaires               }
{ ==================================================================== }

Const
  Version = '1.0';
  ProgName = 'Zero Scream Tracker';
  ScrW = 80;
  ScrH = 25;
  MaxChn = 8;                  { canaux au plus (MOD 8CHN) }
  MaxPat = 128;                { patterns }
  MaxSmp = 31;                 { samples }
  MaxOrd = 128;                { ordres }
  NRows = 64;                  { lignes d'un pattern }
  MaxFile = 6291456;           { taille d'un module (6 Mo) }
  MaxSmpLen = 131070;          { longueur d'un sample de .MOD (65535 mots) }
  RingFrames = 44100;          { anneau du son : une seconde a 44,1 kHz }
  MixMax = 2048;               { trames mixees d'un coup }
  NoNote = 0; NoteCut = 254; NoVol = 255;
  stMOD = 0; stSTM = 1;

  { codes des touches : caractere (1 a 255) ou $100 + code etendu du BIOS }
  kBack = 8; kTab = 9; kEnter = 13; kEsc = 27;
  kShTab = $10F;
  kF1 = $13B; kF2 = $13C; kF3 = $13D; kF4 = $13E; kF5 = $13F;
  kF6 = $140; kF7 = $141; kF8 = $142; kF9 = $143; kF10 = $144;
  kHome = $147; kUp = $148; kPgUp = $149; kLeft = $14B; kRight = $14D;
  kEnd = $14F; kDown = $150; kPgDn = $151; kIns = $152; kDel = $153;
  kCtrlLeft = $173; kCtrlRight = $174; kCtrlEnd = $175; kCtrlPgDn = $176;
  kCtrlHome = $177; kCtrlPgUp = $184; kCtrlUp = $18D; kCtrlDown = $191;
  kGrayPlus = $14E; kGrayMinus = $14A;
  kAltAlone = $1FF;
  kMouse = $200;
  ksShift = $0003; ksCtrl = $0004; ksAlt = $0008;
  mkDown = 1; mkUp = 2; mkMove = 3; mkDouble = 4; mkWheelUp = 5; mkWheelDown = 6; mkRight = 7;

  { couleurs (texte 80 x 25, 16 couleurs, fond intense permis) }
  aBanner = $4F;  aBanHi = $4E;  aBanDim = $47;
  aMenu = $1F;    aMenuHi = $1E; aMenuSel = $3F; aMenuSelHi = $3E; aMenuDis = $17;
  aPat = $07;     aPatHi = $0F;  aPatDim = $08;  aRowNo = $0B; aRowNo4 = $0E;
  aCursor = $1F;  aMark = $70;   aPlayRow = $17; aPatHead = $30;
  aStatus = $1F;  aStatHi = $1E;
  aDlg = $1F;     aDlgHi = $1E;  aDlgIn = $70;   aBtn = $3F;
  aList = $17;    aListSel = $3F; aListHi = $1E;
  aSide = $13;    aSideHi = $1F;

Type
  TBytes = Array[0..0] Of Byte;
  PBytes = ^TBytes;
  TCell = Record
    Note, Ins, Vol, Eff, Par : Byte;
  End;
  TPattern = Array[0..NRows - 1, 0..MaxChn - 1] Of TCell;

{ --- appels du systeme (importes par nom) --- }
Function VioWrtCellStr(PCells, Cb, Row, Col, Hvio : LongInt) : LongInt; External 'VIOCALLS';
Function VioSetCurPos(Row, Col, Hvio : LongInt) : LongInt; External 'VIOCALLS';
Function VioSetCurType(PInfo, Hvio : LongInt) : LongInt; External 'VIOCALLS';
Function VioGetMode(PMode, Hvio : LongInt) : LongInt; External 'VIOCALLS';
Function VioSetMode(PMode, Hvio : LongInt) : LongInt; External 'VIOCALLS';
Function VioSetState(PState, Hvio : LongInt) : LongInt; External 'VIOCALLS';
Function MouOpen(PDrv, PHmou : LongInt) : LongInt; External 'MOUCALLS';
Function MouClose(Hmou : LongInt) : LongInt; External 'MOUCALLS';
Function MouReadEventQue(PEv, PWait, Hmou : LongInt) : LongInt; External 'MOUCALLS';
Function KKbdRead(P, Flags : LongInt) : LongInt; External 'DOSCALLS' Name 'KrnKbdRead';
Function KKbdCtl(Op, V : LongInt) : LongInt; External 'DOSCALLS' Name 'KrnKbdCtl';
Function KSes(Op, P1, P2 : LongInt) : LongInt; External 'DOSCALLS' Name 'KrnSesCtl';
Function KTicks : LongInt; External 'DOSCALLS' Name 'GetTickCount';
Function DosSleep(Ms : LongInt) : LongInt; External 'DOSCALLS';
Function DosBeep(Freq, Dur : LongInt) : LongInt; External 'DOSCALLS';
Function DosCreateThread(PTid, PFn, Param, Flags, CbStack : LongInt) : LongInt; External 'DOSCALLS';
Function DosLoadModule(PFail, CbFail, PName, PHmod : LongInt) : LongInt; External 'DOSCALLS';
Function DosQueryProcAddr(H, Ord, PName, PPfn : LongInt) : LongInt; External 'DOSCALLS';
Function DosQueryCurrentDisk(PDisk, PLogical : LongInt) : LongInt; External 'DOSCALLS';
Function DosSetDefaultDisk(Disk : LongInt) : LongInt; External 'DOSCALLS';
Function MdmStream(PRing, RingBytes, Rate, Bits, Ch : LongInt) : LongInt; External 'MDM' Name 'MDMSTREAM';
Function MdmFeed(TotalBytes, EndFlag : LongInt) : LongInt; External 'MDM' Name 'MDMFEED';
Function MdmStop : LongInt; External 'MDM' Name 'MDMSTOP';
Function MdmAudioInfo(PBuf, Len : LongInt) : LongInt; External 'MDM' Name 'MDMAUDIOINFO';

Var
  Dummy : LongInt;
  ZBuf : Array[0..259] Of Char;
  TestMode : Boolean;
  TestFails : LongInt;

Function Z(S : String) : LongInt;
Var I : LongInt;
Begin
  For I := 1 To Length(S) Do ZBuf[I - 1] := S[I];
  ZBuf[Length(S)] := #0;
  Z := LongInt(@ZBuf);
End;

Function IStr(N : LongInt) : String;
Var S : String;
Begin
  Str(N, S);
  IStr := S;
End;

Function IStr2(N : LongInt) : String;
Var S : String;
Begin
  Str(N, S);
  While Length(S) < 2 Do S := '0' + S;
  IStr2 := S;
End;

Function IStrW(N, W : LongInt) : String;
Var S : String;
Begin
  Str(N, S);
  While Length(S) < W Do S := ' ' + S;
  IStrW := S;
End;

Const
  HexD : Array[0..15] Of Char = '0123456789ABCDEF';

Function Hex2(N : LongInt) : String;
Begin
  Hex2 := HexD[(N Shr 4) And 15] + HexD[N And 15];
End;

Function UpStr(S : String) : String;
Var I : LongInt;
Begin
  For I := 1 To Length(S) Do
    If (S[I] >= 'a') And (S[I] <= 'z') Then S[I] := Chr(Ord(S[I]) - 32);
  UpStr := S;
End;

Function PadR(S : String; W : LongInt) : String;
Begin
  If Length(S) > W Then S := Copy(S, 1, W);
  While Length(S) < W Do S := S + ' ';
  PadR := S;
End;

Function TrimS(S : String) : String;
Begin
  While (Length(S) > 0) And (S[1] = ' ') Do Delete(S, 1, 1);
  While (Length(S) > 0) And (S[Length(S)] = ' ') Do Delete(S, Length(S), 1);
  TrimS := S;
End;

Function MinL(A, B : LongInt) : LongInt;
Begin
  If A < B Then MinL := A Else MinL := B;
End;

Function MaxL(A, B : LongInt) : LongInt;
Begin
  If A > B Then MaxL := A Else MaxL := B;
End;

Function ExtOf(S : String) : String;
Var I : LongInt;
Begin
  ExtOf := '';
  I := Length(S);
  While (I > 0) And (S[I] <> '.') And (S[I] <> '\') And (S[I] <> '/') And (S[I] <> ':') Do Dec(I);
  If (I > 0) And (S[I] = '.') Then ExtOf := UpStr(Copy(S, I + 1, 255));
End;

Function BaseName(S : String) : String;
Var J : LongInt;
Begin
  J := Length(S);
  While (J > 0) And (S[J] <> '\') And (S[J] <> '/') And (S[J] <> ':') Do Dec(J);
  BaseName := Copy(S, J + 1, 255);
End;

Function FileExists(N : String) : Boolean;
Var SR : SearchRec;
Begin
  FindFirst(N, AnyFile, SR);
  FileExists := (DosError = 0) And ((SR.Attr And Directory) = 0);
  FindClose(SR);
End;

Function DirExists(N : String) : Boolean;
Var SR : SearchRec;
Begin
  If (Length(N) > 3) And (N[Length(N)] = '\') Then N := Copy(N, 1, Length(N) - 1);
  If (Length(N) = 3) And (N[2] = ':') Then
  Begin
    DirExists := True;
    Exit;
  End;
  FindFirst(N, AnyFile, SR);
  DirExists := (DosError = 0) And ((SR.Attr And Directory) <> 0);
  FindClose(SR);
End;

{ A * B / C en entiers non signes (produit sur 64 bits) ; sature a
  7FFFFFFFh si le quotient ne tient pas sur 31 bits }
Function MulDiv(A, B, C : LongInt) : LongInt;
Var R : LongInt;
Begin
  R := 0;
  If (C > 0) And (A >= 0) And (B >= 0) Then
    asm
      mov eax,A
      mov ecx,B
      mul ecx
      mov ecx,C
      cmp edx,ecx
      jae @ovf
      div ecx
      cmp eax,7FFFFFFFh
      ja @ovf
      mov R,eax
      jmp @fin
    @ovf:
      mov R,7FFFFFFFh
    @fin:
    end;
  MulDiv := R;
End;

{ journal de l'essai /TEST : port serie COM1 }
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

Procedure TestLog(Ok : Boolean; S : String);
Begin
  If Ok Then ComOut('ST /TEST : OK     ' + S)
  Else
  Begin
    ComOut('ST /TEST : ECHEC  ' + S);
    Inc(TestFails);
  End;
End;

{ ==================================================================== }
{ Partie 2 - Le morceau en memoire, tables des periodes                 }
{ ==================================================================== }
{ Une note est un numero K = octave * 12 + demi-ton + 1 (1 a 96, octaves
  0 a 7) ; le C-2 joue un sample a sa frequence de base (8363 Hz pour un
  .MOD au finetune 0, C2SPD pour un .STM), comme dans Scream Tracker 2 et
  ProTracker (C-2 = periode 428). Les periodes sont gardees en 1/16 de
  periode d'Amiga (P16) pour la precision des glissements ; la frequence
  vaut 3546895 * C2SPD / 8363 / periode (horloge PAL de l'Amiga).

  Une cellule : note (0 rien, 1 a 96, 254 coupure), instrument (0 a 31),
  volume (255 rien, 0 a 64 : colonne volume de ST2), effet et parametre.
  L'effet est garde dans le format du morceau : .MOD : 0 a 15 (0 et 00 :
  pas d'effet) ; .STM : 0 rien, 1 a 15 = lettres A a O. }

Type
  PSBytes = ^TSBytes;
  TSBytes = Array[0..0] Of ShortInt;
  TSample2 = Record
    Name : String[22];
    FName : String[12];
    Len, LoopStart, LoopLen : LongInt;
    Vol, Fine, C2Spd : LongInt;
    Data : PSBytes;
    Cap : LongInt;
  End;

Const
  PTab : Array[0..35] Of LongInt = (
    856, 808, 762, 720, 678, 640, 604, 570, 538, 508, 480, 453,
    428, 404, 381, 360, 339, 320, 302, 285, 269, 254, 240, 226,
    214, 202, 190, 180, 170, 160, 151, 143, 135, 127, 120, 113);
  VibTab : Array[0..31] Of LongInt = (
    0, 24, 49, 74, 97, 120, 141, 161, 180, 197, 212, 224, 235, 244, 250, 253,
    255, 253, 250, 244, 235, 224, 212, 197, 180, 161, 141, 120, 97, 74, 49, 24);
  NoteNm : Array[0..11] Of String[2] = ('C-', 'C#', 'D-', 'D#', 'E-', 'F-', 'F#', 'G-', 'G#', 'A-', 'A#', 'B-');
  ST2F : Array[0..15] Of LongInt = (140, 50, 25, 15, 10, 7, 6, 4, 3, 3, 2, 2, 2, 2, 1, 1);

Var
  Pat : Array[0..MaxPat - 1] Of TPattern;
  Smp : Array[1..MaxSmp] Of TSample2;
  Orders : Array[0..MaxOrd - 1] Of Byte;
  P16 : Array[0..15, 0..97] Of LongInt;     { [finetune + 8, note] }
  SongName : String[20];
  SongType, NChn, SongLen, Restart, NumIns : LongInt;
  InitSpeed, InitTempo, InitST2, GVolume : LongInt;
  ModSig : String[8];
  SongFile : String;
  Modified : Boolean;
  LoadMsg : String;
  ConvLost : LongInt;          { effets perdus a la derniere sauvegarde }

Procedure InitTables;
Var F, K : LongInt; X : Real;
Begin
  For F := -8 To 7 Do
    For K := 0 To 97 Do
    Begin
      If (F = 0) And (K >= 1) And (K <= 12) Then P16[F + 8, K] := PTab[K - 1] * 32
      Else If (F = 0) And (K >= 13) And (K <= 48) Then P16[F + 8, K] := PTab[K - 13] * 16
      Else
      Begin
        X := 16.0 * 856.0 * Exp(Ln(2.0) * (-(K - 13) / 12.0 - F / 96.0));
        P16[F + 8, K] := Round(X);
      End;
    End;
End;

Function PeriodOf(K, Fine : LongInt) : LongInt;
Begin
  If K < 1 Then K := 1;
  If K > 96 Then K := 96;
  If Fine < -8 Then Fine := -8;
  If Fine > 7 Then Fine := 7;
  PeriodOf := P16[Fine + 8, K];
End;

{ note la plus proche d'une periode d'Amiga (MOD) ; 0 : pas de note }
Function NoteOfPeriod(P : LongInt) : LongInt;
Var K, Best, D, BD : LongInt;
Begin
  NoteOfPeriod := 0;
  If P <= 0 Then Exit;
  Best := 0; BD := $7FFFFFF;
  For K := 1 To 72 Do
  Begin
    D := Abs(P16[8, K] - P * 16);
    If D < BD Then
    Begin
      BD := D; Best := K;
    End;
  End;
  NoteOfPeriod := Best;
End;

Function NoteName(K : LongInt) : String;
Begin
  If K = NoteCut Then NoteName := '^^^'
  Else If (K < 1) Or (K > 96) Then NoteName := '...'
  Else NoteName := NoteNm[(K - 1) Mod 12] + Chr(48 + (K - 1) Div 12);
End;

Function FineToC2(F : LongInt) : LongInt;
Begin
  FineToC2 := Round(8363.0 * Exp(Ln(2.0) * F / 96.0));
End;

Function C2ToFine(C : LongInt) : LongInt;
Var F : LongInt;
Begin
  If C <= 0 Then C := 8363;
  F := Round(96.0 * Ln(C / 8363.0) / Ln(2.0));
  If F < -8 Then F := -8;
  If F > 7 Then F := 7;
  C2ToFine := F;
End;

Procedure ClearCell(Var C : TCell);
Begin
  C.Note := NoNote; C.Ins := 0; C.Vol := NoVol; C.Eff := 0; C.Par := 0;
End;

Function CellEmpty(Var C : TCell) : Boolean;
Begin
  CellEmpty := (C.Note = NoNote) And (C.Ins = 0) And (C.Vol = NoVol) And (C.Eff = 0) And (C.Par = 0);
End;

Procedure ClearPattern(P : LongInt);
Var R, C : LongInt;
Begin
  For R := 0 To NRows - 1 Do
    For C := 0 To MaxChn - 1 Do ClearCell(Pat[P][R, C]);
End;

Function PatternEmpty(P : LongInt) : Boolean;
Var R, C : LongInt;
Begin
  PatternEmpty := False;
  For R := 0 To NRows - 1 Do
    For C := 0 To MaxChn - 1 Do
      If Not CellEmpty(Pat[P][R, C]) Then Exit;
  PatternEmpty := True;
End;

Procedure FreeSample(I : LongInt);
Begin
  If Smp[I].Data <> Nil Then FreeMem(Smp[I].Data, Smp[I].Cap);
  Smp[I].Data := Nil; Smp[I].Cap := 0;
  Smp[I].Len := 0;
End;

Procedure ResetSample(I : LongInt);
Begin
  FreeSample(I);
  Smp[I].LoopStart := 0; Smp[I].LoopLen := 0;
  Smp[I].Name := ''; Smp[I].FName := '';
  Smp[I].Vol := 64; Smp[I].Fine := 0; Smp[I].C2Spd := 8448;
End;

{ place pour N octets (et 4 de garde, nuls) ; False si la memoire manque }
Function AllocSample(I, N : LongInt) : Boolean;
Begin
  FreeSample(I);
  AllocSample := True;
  If N <= 0 Then Exit;
  If MaxAvail < N + 4 + 65536 Then
  Begin
    AllocSample := False;
    Exit;
  End;
  GetMem(Smp[I].Data, N + 4);
  Smp[I].Cap := N + 4;
  FillChar(Smp[I].Data^, N + 4, 0);
  Smp[I].Len := N;
End;

{ boucle coherente avec la longueur }
Procedure FixLoop(I : LongInt);
Begin
  With Smp[I] Do
  Begin
    If LoopStart < 0 Then LoopStart := 0;
    If LoopLen < 0 Then LoopLen := 0;
    If LoopStart >= Len Then
    Begin
      LoopStart := 0; LoopLen := 0;
    End;
    If LoopStart + LoopLen > Len Then LoopLen := Len - LoopStart;
    If LoopLen <= 2 Then LoopLen := 0;
    If Vol > 64 Then Vol := 64;
    If Vol < 0 Then Vol := 0;
  End;
End;

Procedure NewSong;
Var I : LongInt;
Begin
  For I := 0 To MaxPat - 1 Do ClearPattern(I);
  For I := 1 To MaxSmp Do ResetSample(I);
  For I := 0 To MaxOrd - 1 Do Orders[I] := 0;
  SongName := ''; SongType := stSTM; NChn := 4; SongLen := 1; Restart := 0; NumIns := 31;
  InitSpeed := 6; InitTempo := 125; InitST2 := $60; GVolume := 64;
  ModSig := '!Scream!'; SongFile := ''; Modified := False; LoadMsg := '';
End;

{ dernier pattern utilise (ordres ou contenu) }
Function LastPattern : LongInt;
Var I, M : LongInt;
Begin
  M := 0;
  For I := 0 To SongLen - 1 Do
    If Orders[I] > M Then M := Orders[I];
  For I := MaxPat - 1 DownTo M + 1 Do
    If Not PatternEmpty(I) Then
    Begin
      LastPattern := I;
      Exit;
    End;
  LastPattern := M;
End;

{ ==================================================================== }
{ Partie 3 - Chargement : .MOD, .STM, samples .WAV / .SMP / brut       }
{ ==================================================================== }
{ Le fichier est lu en entier dans FBuf (6 Mo au plus) ; toute lecture
  passe par RdB, qui rend 0 hors du fichier : un fichier tronque ou
  corrompu donne au pire un morceau incomplet, jamais un plantage. }

Var
  FBuf : PBytes;
  FLen, FCap : LongInt;

Function RdB(O : LongInt) : LongInt;
Begin
  If (O < 0) Or (O >= FLen) Then RdB := 0 Else RdB := FBuf^[O];
End;

Function RdW(O : LongInt) : LongInt;
Begin
  RdW := RdB(O) Or (RdB(O + 1) Shl 8);
End;

Function RdWB(O : LongInt) : LongInt;
Begin
  RdWB := (RdB(O) Shl 8) Or RdB(O + 1);
End;

Function RdL(O : LongInt) : LongInt;
Begin
  RdL := RdW(O) Or (RdW(O + 2) Shl 16);
End;

Function RdStr(O, N : LongInt) : String;
Var S : String; I, C : LongInt;
Begin
  S := '';
  For I := 0 To N - 1 Do
  Begin
    C := RdB(O + I);
    If C = 0 Then Break;
    If (C < 32) Or (C > 126) Then C := 32;
    S := S + Chr(C);
  End;
  While (Length(S) > 0) And (S[Length(S)] = ' ') Do Delete(S, Length(S), 1);
  RdStr := S;
End;

Procedure FreeFile;
Begin
  If FBuf <> Nil Then FreeMem(FBuf, FCap);
  FBuf := Nil; FLen := 0; FCap := 0;
End;

{ lit un fichier en entier ; '' si tout va bien, sinon le message }
Function ReadWhole(Name : String; Max : LongInt) : String;
Var F : File; N, Got : LongInt;
Begin
  FreeFile;
  ReadWhole := '';
  Assign(F, Name);
  FileMode := 0;
  Reset(F, 1);
  If IOResult <> 0 Then
  Begin
    ReadWhole := 'Fichier introuvable : ' + BaseName(Name);
    Exit;
  End;
  N := FileSize(F);
  If N > Max Then
  Begin
    Close(F);
    ReadWhole := 'Fichier trop gros (' + IStr(Max Div 1048576) + ' Mo au plus) : ' + BaseName(Name);
    Exit;
  End;
  If (N <= 0) Then
  Begin
    Close(F);
    ReadWhole := 'Fichier vide : ' + BaseName(Name);
    Exit;
  End;
  If MaxAvail < N + 65536 Then
  Begin
    Close(F);
    ReadWhole := 'M'#130'moire insuffisante pour ' + BaseName(Name);
    Exit;
  End;
  GetMem(FBuf, N);
  FCap := N;
  Got := 0;
  BlockRead(F, FBuf^, N, Got);
  If IOResult <> 0 Then Got := 0;
  Close(F);
  FLen := Got;
  If Got <= 0 Then ReadWhole := 'Lecture impossible : ' + BaseName(Name);
End;

{ donnees d'un sample depuis FBuf (Ofs) ; la longueur est ramenee a ce
  qui reste dans le fichier ; rend False si le fichier est tronque }
Function TakeSample(I, Ofs, N : LongInt) : Boolean;
Var Avail : LongInt;
Begin
  TakeSample := True;
  If N <= 0 Then
  Begin
    FreeSample(I);
    Exit;
  End;
  Avail := FLen - Ofs;
  If Avail < 0 Then Avail := 0;
  If N > Avail Then
  Begin
    N := Avail;
    TakeSample := False;
  End;
  If Not AllocSample(I, N) Then
  Begin
    TakeSample := False;
    Exit;
  End;
  If N > 0 Then Move(FBuf^[Ofs], Smp[I].Data^[0], N);
End;

{ signature d'un .MOD a 31 instruments : nombre de canaux (0 si
  inconnue, -N si N canaux non pris en charge) }
Function ModChannels(S : String) : LongInt;
Var R : LongInt;
Begin
  R := 0;
  If (S = 'M.K.') Or (S = 'M!K!') Or (S = 'M&K!') Or (S = 'FLT4') Or (S = '4CHN') Or (S = 'N.T.') Then R := 4
  Else If S = '2CHN' Then R := 2
  Else If (S = '6CHN') Then R := 6
  Else If (S = '8CHN') Or (S = 'CD81') Or (S = 'OKTA') Or (S = 'OCTA') Or (S = 'FLT8') Then R := 8
  Else If (S[2] = 'C') And (S[3] = 'H') And (S[4] = 'N') And (S[1] >= '1') And (S[1] <= '9') Then
    R := Ord(S[1]) - 48
  Else If (S[3] = 'C') And (S[4] = 'H') And (S[1] >= '1') And (S[1] <= '3') And (S[2] >= '0') And (S[2] <= '9') Then
    R := -((Ord(S[1]) - 48) * 10 + Ord(S[2]) - 48);
  If R > MaxChn Then R := -R;
  ModChannels := R;
End;

{ l'ancien format a 15 instruments (sans signature) est-il plausible ? }
Function Is15 : Boolean;
Var I, L, M : LongInt;
Begin
  Is15 := False;
  If FLen < 600 + 1024 Then Exit;
  For I := 0 To 19 Do
    If (RdB(I) <> 0) And ((RdB(I) < 32) Or (RdB(I) > 126)) Then Exit;
  For I := 0 To 14 Do
  Begin
    If RdB(20 + I * 30 + 25) > 64 Then Exit;
    If RdB(20 + I * 30 + 24) > 15 Then Exit;
  End;
  L := RdB(470);
  If (L < 1) Or (L > 128) Then Exit;
  M := 0;
  For I := 0 To 127 Do
  Begin
    If RdB(472 + I) > 63 Then Exit;
    If RdB(472 + I) > M Then M := RdB(472 + I);
  End;
  If 600 + (M + 1) * 1024 > FLen Then Exit;
  Is15 := True;
End;

Function LoadMOD : String;
Var Sig : String[4]; N, Ni, Hdr, PatOfs, NPatF, I, P, R, C, O, B0, B1, B2, B3, Per, M, ML : LongInt;
    Flt8, Trunc : Boolean; Lens : Array[1..MaxSmp] Of LongInt;
Begin
  LoadMOD := '';
  Sig := '';
  For I := 0 To 3 Do Sig := Sig + Chr(RdB(1080 + I));
  N := 0;
  If FLen >= 1084 Then N := ModChannels(Sig);
  If N < 0 Then
  Begin
    LoadMOD := 'Module de ' + IStr(-N) + ' canaux : ' + IStr(MaxChn) + ' canaux au plus.';
    Exit;
  End;
  Flt8 := Sig = 'FLT8';
  If N > 0 Then Ni := 31
  Else If Is15 Then
  Begin
    Ni := 15; N := 4; Sig := '';
  End
  Else
  Begin
    LoadMOD := 'Format inconnu (ni .MOD, ni .STM).';
    Exit;
  End;
  NewSong;
  SongType := stMOD; NChn := N; NumIns := Ni; ModSig := Sig;
  InitST2 := $60;
  SongName := RdStr(0, 20);
  Hdr := 20 + Ni * 30;
  For I := 1 To Ni Do
  Begin
    O := 20 + (I - 1) * 30;
    Smp[I].Name := RdStr(O, 22);
    Lens[I] := RdWB(O + 22) * 2;
    Smp[I].Fine := RdB(O + 24) And 15;
    If Smp[I].Fine >= 8 Then Smp[I].Fine := Smp[I].Fine - 16;
    Smp[I].Vol := MinL(RdB(O + 25), 64);
    Smp[I].LoopStart := RdWB(O + 26) * 2;
    Smp[I].LoopLen := RdWB(O + 28) * 2;
    { Soundtracker a 15 instruments : debut de la boucle en octets }
    If (Ni = 15) And (Smp[I].LoopLen > 2) And (Smp[I].LoopStart + Smp[I].LoopLen > Lens[I]) Then
      Smp[I].LoopStart := Smp[I].LoopStart Div 2;
    Smp[I].C2Spd := FineToC2(Smp[I].Fine);
  End;
  SongLen := RdB(Hdr);
  If SongLen > 128 Then SongLen := 128;
  If SongLen < 1 Then SongLen := 1;
  Restart := RdB(Hdr + 1);
  If Restart >= SongLen Then Restart := 0;
  PatOfs := Hdr + 130;
  If Ni = 31 Then PatOfs := PatOfs + 4;
  M := 0; ML := 0;
  For I := 0 To 127 Do
  Begin
    O := RdB(Hdr + 2 + I) And 127;
    If O > M Then M := O;
    If (I < SongLen) And (O > ML) Then ML := O;
  End;
  { ordres apres la fin du morceau hors du fichier : on s'en tient aux
    ordres du morceau }
  If PatOfs + (M + 1) * 256 * N > FLen Then M := ML;
  NPatF := M + 1;
  If Flt8 Then
  Begin
    If Odd(NPatF) Then Inc(NPatF);
  End;
  For I := 0 To 127 Do
  Begin
    O := RdB(Hdr + 2 + I) And 127;
    If Flt8 Then O := O Div 2;
    If O >= MaxPat Then O := 0;
    Orders[I] := O;
  End;
  Trunc := False;
  If PatOfs + NPatF * 256 * N > FLen Then Trunc := True;
  { patterns : 64 lignes de N cellules de 4 octets (FLT8 : deux patterns
    de 4 canaux forment un pattern de 8 canaux) }
  For P := 0 To NPatF - 1 Do
    For R := 0 To NRows - 1 Do
      For C := 0 To N - 1 Do
      Begin
        If Flt8 Then
        Begin
          O := PatOfs + ((P Div 2) * 2 + (C Div 4)) * 1024 + R * 16 + (C Mod 4) * 4;
          If Odd(P) Then Continue;
        End
        Else O := PatOfs + P * 256 * N + R * 4 * N + C * 4;
        B0 := RdB(O); B1 := RdB(O + 1); B2 := RdB(O + 2); B3 := RdB(O + 3);
        Per := ((B0 And 15) Shl 8) Or B1;
        I := P;
        If Flt8 Then I := P Div 2;
        If I >= MaxPat Then Continue;
        With Pat[I][R, C] Do
        Begin
          Note := NoteOfPeriod(Per);
          Ins := (B0 And $F0) Or (B2 Shr 4);
          If Ins > 31 Then Ins := 0;
          Vol := NoVol;
          Eff := B2 And 15;
          Par := B3;
        End;
      End;
  O := PatOfs + NPatF * 256 * N;
  For I := 1 To Ni Do
  Begin
    If Not TakeSample(I, O, Lens[I]) Then Trunc := True;
    O := O + Lens[I];
    FixLoop(I);
  End;
  If Trunc Then LoadMsg := 'Fichier tronqu'#130' : une partie des patterns ou des samples manque.';
  If Flt8 Then ModSig := 'FLT8';
End;

Function IsSTM : Boolean;
Var I, C : LongInt;
Begin
  IsSTM := False;
  If FLen < 1168 Then Exit;
  If (RdB(28) <> $1A) Or (RdB(29) <> 2) Then Exit;
  For I := 20 To 27 Do
  Begin
    C := RdB(I);
    If (C < 32) Or (C > 126) Then Exit;
  End;
  IsSTM := True;
End;

Function LoadSTM : String;
Var I, O, NP, VMin, P, R, C, B0, B1, B2, B3, V, Len, LS, LE : LongInt; Trunc : Boolean;
Begin
  LoadSTM := '';
  NewSong;
  SongType := stSTM; NChn := 4; NumIns := 31;
  SongName := RdStr(0, 20);
  ModSig := RdStr(20, 8);
  VMin := RdB(31);
  InitST2 := RdB(32);
  If VMin < 21 Then InitST2 := ((InitST2 Div 10) Shl 4) + InitST2 Mod 10;
  If (InitST2 Shr 4) = 0 Then InitST2 := $60;
  InitSpeed := InitST2 Shr 4;
  NP := RdB(33);
  GVolume := MinL(RdB(34), 64);
  If NP > MaxPat Then NP := MaxPat;
  For I := 1 To 31 Do
  Begin
    O := 48 + (I - 1) * 32;
    Smp[I].FName := RdStr(O, 12);
    Smp[I].Name := Smp[I].FName;
    Smp[I].Vol := MinL(RdB(O + 22), 64);
    Smp[I].C2Spd := RdW(O + 24);
    If Smp[I].C2Spd = 0 Then Smp[I].C2Spd := 8448;
    Smp[I].Fine := C2ToFine(Smp[I].C2Spd);
  End;
  SongLen := 0;
  For I := 0 To 127 Do
  Begin
    O := RdB(1040 + I);
    If (O >= 99) Or (O >= NP) Then Break;
    Orders[I] := O;
    SongLen := I + 1;
  End;
  If SongLen = 0 Then
  Begin
    SongLen := 1; Orders[0] := 0;
  End;
  Trunc := False;
  O := 1168;
  For P := 0 To NP - 1 Do
    For R := 0 To NRows - 1 Do
      For C := 0 To 3 Do
      Begin
        If O >= FLen Then Trunc := True;
        B0 := RdB(O);
        With Pat[P][R, C] Do
        Begin
          If B0 = $FB Then
          Begin
            Inc(O);
            Continue;
          End;
          If B0 = $FC Then
          Begin
            Inc(O);
            Continue;
          End;
          If B0 = $FD Then
          Begin
            Note := NoteCut;
            Inc(O);
            Continue;
          End;
          B1 := RdB(O + 1); B2 := RdB(O + 2); B3 := RdB(O + 3);
          O := O + 4;
          If (B0 = $FE) Then Note := NoteCut
          Else If (B0 < $60) And ((B0 And 15) < 12) Then Note := (B0 Shr 4) * 12 + (B0 And 15) + 1
          Else Note := NoNote;
          Ins := B1 Shr 3;
          If Ins > 31 Then Ins := 0;
          V := (B1 And 7) Or ((B2 And $F0) Shr 1);
          If V <= 64 Then Vol := V Else Vol := NoVol;
          Eff := B2 And 15;
          Par := B3;
          If (Eff = 1) And (VMin < 21) Then Par := ((Par Div 10) Shl 4) + Par Mod 10;
        End;
      End;
  For I := 1 To 31 Do
  Begin
    O := 48 + (I - 1) * 32;
    Len := RdW(O + 16); LS := RdW(O + 18); LE := RdW(O + 20);
    If (RdW(O + 14) = 0) Or (Len < 2) Then Len := 0;
    If Not TakeSample(I, RdW(O + 14) * 16, Len) Then Trunc := True;
    Smp[I].LoopStart := 0; Smp[I].LoopLen := 0;
    If (LE <> $FFFF) And (LS < Smp[I].Len) And (LE > LS) Then
    Begin
      Smp[I].LoopStart := LS;
      Smp[I].LoopLen := MinL(LE, Smp[I].Len) - LS;
    End;
    FixLoop(I);
  End;
  If Trunc Then LoadMsg := 'Fichier tronqu'#130' : une partie des patterns ou des samples manque.';
End;

{ charge un module ; '' si tout va bien, sinon le message d'erreur }
Function LoadModule(Name : String) : String;
Var E : String; I, N : LongInt;
Begin
  LoadMsg := '';
  E := ReadWhole(Name, MaxFile);
  If E = '' Then
  Begin
    If IsSTM Then E := LoadSTM Else E := LoadMOD;
  End;
  FreeFile;
  If E = '' Then
  Begin
    SongFile := Name;
    Modified := False;
    N := 0;
    For I := 1 To MaxSmp Do If Smp[I].Len > 0 Then Inc(N);
    If (N = 0) And (LoadMsg = '') Then LoadMsg := 'Ce module n''a aucun sample : il sera muet.';
  End
  Else NewSong;
  LoadModule := E;
End;

{ --- samples : .WAV (PCM 8 ou 16 bits, mono ou stereo), .SMP et brut
  (8 bits signes) ; le resultat est en 8 bits signes mono. Pour un .MOD
  (frequence fixe de 8363 Hz au C-2), un .WAV est reechantillonne a
  8363 Hz ; pour un .STM, sa frequence devient le C2SPD du sample. --- }

Function LoadSampleFile(I : LongInt; Name : String) : String;
Var E, Ext : String; O, Fmt, Ch, Rate, Bits, DOfs, DLen, N, K, Fr, V, S, Step, Pos : LongInt;
    Found : Boolean;
Begin
  LoadSampleFile := '';
  E := ReadWhole(Name, 16777216);
  If E <> '' Then
  Begin
    LoadSampleFile := E;
    Exit;
  End;
  Ext := ExtOf(Name);
  If (FLen >= 44) And (RdL(0) = $46464952) And (RdL(8) = $45564157) Then
  Begin
    { RIFF WAVE : morceaux fmt et data }
    O := 12; Found := False; Fmt := 0; Ch := 1; Rate := 8363; Bits := 8; DOfs := 0; DLen := 0;
    While O + 8 <= FLen Do
    Begin
      N := RdL(O + 4);
      If N < 0 Then Break;
      If RdL(O) = $20746D66 Then
      Begin
        Fmt := RdW(O + 8); Ch := RdW(O + 10); Rate := RdL(O + 12); Bits := RdW(O + 22);
      End
      Else If RdL(O) = $61746164 Then
      Begin
        DOfs := O + 8; DLen := N; Found := True;
        Break;
      End;
      O := O + 8 + N + (N And 1);
    End;
    If (Not Found) Or (Fmt <> 1) Or ((Bits <> 8) And (Bits <> 16)) Or (Ch < 1) Or (Ch > 2) Or (Rate < 1000) Or (Rate > 96000) Then
    Begin
      FreeFile;
      LoadSampleFile := 'WAV non pris en charge (PCM 8 ou 16 bits, mono ou st'#130'r'#130'o).';
      Exit;
    End;
    If DOfs + DLen > FLen Then DLen := FLen - DOfs;
    Fr := DLen Div (Ch * (Bits Div 8));
    { pour un .MOD : 8363 Hz }
    Step := 65536;
    If (SongType = stMOD) And (Rate <> 8363) Then Step := MulDiv(Rate, 65536, 8363);
    N := MulDiv(Fr, 65536, Step);
    If N > MaxSmpLen Then N := MaxSmpLen;
    If (SongType = stSTM) And (N > 65534) Then N := 65534;
    If Not AllocSample(I, N) Then
    Begin
      FreeFile;
      LoadSampleFile := 'M'#130'moire insuffisante.';
      Exit;
    End;
    Pos := 0;
    For K := 0 To N - 1 Do
    Begin
      S := 0;
      O := DOfs + (Pos Shr 16) * Ch * (Bits Div 8);
      If Bits = 8 Then
      Begin
        S := RdB(O) - 128;
        If Ch = 2 Then S := (S + RdB(O + 1) - 128) Div 2;
      End
      Else
      Begin
        V := RdW(O);
        If V >= 32768 Then V := V - 65536;
        S := V;
        If Ch = 2 Then
        Begin
          V := RdW(O + 2);
          If V >= 32768 Then V := V - 65536;
          S := (S + V) Div 2;
        End;
        S := S Div 256;
      End;
      If S > 127 Then S := 127;
      If S < -128 Then S := -128;
      Smp[I].Data^[K] := S;
      Pos := Pos + Step;
    End;
    If SongType = stSTM Then Smp[I].C2Spd := Rate Else Smp[I].C2Spd := 8363;
  End
  Else
  Begin
    { .SMP ou brut : octets signes tels quels }
    N := FLen;
    If N > MaxSmpLen Then N := MaxSmpLen;
    If (SongType = stSTM) And (N > 65534) Then N := 65534;
    If Not AllocSample(I, N) Then
    Begin
      FreeFile;
      LoadSampleFile := 'M'#130'moire insuffisante.';
      Exit;
    End;
    Move(FBuf^[0], Smp[I].Data^[0], N);
    Smp[I].C2Spd := 8448;
    If SongType = stMOD Then Smp[I].C2Spd := 8363;
  End;
  FreeFile;
  Smp[I].LoopStart := 0; Smp[I].LoopLen := 0; Smp[I].Vol := 64; Smp[I].Fine := 0;
  Smp[I].FName := UpStr(Copy(BaseName(Name), 1, 12));
  Smp[I].Name := Copy(BaseName(Name), 1, 22);
  Modified := True;
End;

{ ==================================================================== }
{ Partie 4 - Sauvegarde : .MOD et .STM (conversion des effets)          }
{ ==================================================================== }

Var
  OBuf : PBytes;
  OLen, OCap : LongInt;

Procedure OutB(V : LongInt);
Begin
  If OLen < OCap Then OBuf^[OLen] := V And 255;
  Inc(OLen);
End;

Procedure OutW(V : LongInt);
Begin
  OutB(V); OutB(V Shr 8);
End;

Procedure OutWB(V : LongInt);
Begin
  OutB(V Shr 8); OutB(V);
End;

Procedure OutStr(S : String; N : LongInt);
Var I : LongInt;
Begin
  For I := 1 To N Do
    If I <= Length(S) Then OutB(Ord(S[I])) Else OutB(0);
End;

{ effet d'un .STM -> effet de .MOD (Eff, Par) ; False s'il est perdu }
Function StmToMod(E, P : LongInt; Var ME, MP : LongInt) : Boolean;
Begin
  StmToMod := True; ME := 0; MP := 0;
  Case E Of
    0 : ;
    1 : If (P Shr 4) > 0 Then
        Begin
          ME := $F; MP := P Shr 4;
          If (P And 15) <> 0 Then StmToMod := False;
        End;
    2 : Begin ME := $B; MP := P; End;
    3 : Begin ME := $D; MP := P; End;
    4 : Begin
          ME := $A;
          If (P And 15) <> 0 Then MP := P And 15 Else MP := P And $F0;
        End;
    5 : Begin ME := 2; MP := P; End;
    6 : Begin ME := 1; MP := P; End;
    7 : Begin ME := 3; MP := P; End;
    8 : Begin ME := 4; MP := P; End;
    10 : Begin ME := 0; MP := P; End;
  Else
    StmToMod := False;
  End;
End;

{ effet d'un .MOD -> effet de .STM ; False s'il est perdu }
Function ModToStm(E, P : LongInt; Var SE, SP : LongInt) : Boolean;
Begin
  ModToStm := True; SE := 0; SP := 0;
  If (E = 0) And (P = 0) Then Exit;
  Case E Of
    0 : Begin SE := 10; SP := P; End;
    1 : Begin SE := 6; SP := P; End;
    2 : Begin SE := 5; SP := P; End;
    3 : Begin SE := 7; SP := P; End;
    4 : Begin SE := 8; SP := P; End;
    $A : Begin
           SE := 4;
           If (P Shr 4) <> 0 Then SP := P And $F0 Else SP := P And 15;
         End;
    $B : Begin SE := 2; SP := P; End;
    $D : Begin SE := 3; SP := P; End;
    $F : If (P > 0) And (P < 16) Then
         Begin
           SE := 1; SP := P Shl 4;
         End
         Else ModToStm := False;
  Else
    ModToStm := False;
  End;
End;

Function WriteOut(Name : String) : String;
Var F : File; W : LongInt;
Begin
  WriteOut := '';
  Assign(F, Name);
  Rewrite(F, 1);
  If IOResult <> 0 Then
  Begin
    WriteOut := 'Ecriture impossible : ' + Name;
    Exit;
  End;
  W := 0;
  BlockWrite(F, OBuf^, OLen, W);
  If (IOResult <> 0) Or (W <> OLen) Then WriteOut := 'Disque plein ou erreur d'''#130'criture : ' + Name;
  Close(F);
  If IOResult <> 0 Then ;
End;

Function SaveMOD(Name : String) : String;
Var I, NP, P, R, C, Per, E, Pr, Ins, Need, Ln : LongInt; Sig : String[4]; Ce : TCell;
Begin
  ConvLost := 0;
  NP := LastPattern + 1;
  Need := 1084 + NP * 256 * NChn;
  For I := 1 To 31 Do Need := Need + Smp[I].Len + 2;
  OCap := Need + 16;
  If MaxAvail < OCap + 65536 Then
  Begin
    SaveMOD := 'M'#130'moire insuffisante.';
    Exit;
  End;
  GetMem(OBuf, OCap); OLen := 0;
  OutStr(SongName, 20);
  For I := 1 To 31 Do
    With Smp[I] Do
    Begin
      OutStr(Name, 22);
      Ln := MinL(Len, MaxSmpLen);
      OutWB((Ln + 1) Div 2);
      If SongType = stSTM Then OutB(C2ToFine(C2Spd) And 15) Else OutB(Fine And 15);
      OutB(Vol);
      If LoopLen > 2 Then
      Begin
        OutWB(LoopStart Div 2); OutWB(LoopLen Div 2);
      End
      Else
      Begin
        OutWB(0); OutWB(1);
      End;
    End;
  OutB(SongLen); OutB(Restart);
  For I := 0 To 127 Do
    If I < SongLen Then OutB(Orders[I]) Else OutB(0);
  Case NChn Of
    4 : Sig := 'M.K.';
    8 : Sig := '8CHN';
  Else
    Sig := Chr(48 + NChn) + 'CHN';
  End;
  OutStr(Sig, 4);
  For P := 0 To NP - 1 Do
    For R := 0 To NRows - 1 Do
      For C := 0 To NChn - 1 Do
      Begin
        Ce := Pat[P][R, C];
        Per := 0;
        If (Ce.Note >= 1) And (Ce.Note <= 96) Then Per := (P16[8, Ce.Note] + 8) Div 16;
        If Per > 4095 Then Per := 4095;
        E := Ce.Eff; Pr := Ce.Par;
        If SongType = stSTM Then
        Begin
          If Not StmToMod(Ce.Eff, Ce.Par, E, Pr) Then Inc(ConvLost);
        End;
        If Ce.Note = NoteCut Then
        Begin
          If (E = 0) And (Pr = 0) Then
          Begin
            E := $C; Pr := 0;
          End
          Else Inc(ConvLost);
        End;
        If Ce.Vol <> NoVol Then
        Begin
          If (E = 0) And (Pr = 0) Then
          Begin
            E := $C; Pr := Ce.Vol;
          End
          Else If Not ((E = $C) And (Pr = Ce.Vol)) Then Inc(ConvLost);
        End;
        Ins := Ce.Ins;
        OutB((Ins And $F0) Or ((Per Shr 8) And 15));
        OutB(Per And 255);
        OutB(((Ins And 15) Shl 4) Or (E And 15));
        OutB(Pr);
      End;
  For I := 1 To 31 Do
  Begin
    Ln := MinL(Smp[I].Len, MaxSmpLen);
    For P := 0 To Ln - 1 Do OutB(Smp[I].Data^[P]);
    If Odd(Ln) Then OutB(0);
  End;
  SaveMOD := WriteOut(Name);
  FreeMem(OBuf, OCap); OBuf := Nil;
End;

Function SaveSTM(Name : String) : String;
Var I, NP, P, R, C, E, Pr, V, Nb, Need, Ofs, Ln, LS, LE : LongInt; Ce : TCell; Nm : String;
    Offs : Array[1..31] Of LongInt;
Begin
  ConvLost := 0;
  NP := LastPattern + 1;
  If NP > 64 Then NP := 64;
  Need := 1168 + NP * 1024 + 31 * 16;
  For I := 1 To 31 Do Need := Need + MinL(Smp[I].Len, 65534) + 16;
  OCap := Need + 16;
  If MaxAvail < OCap + 65536 Then
  Begin
    SaveSTM := 'M'#130'moire insuffisante.';
    Exit;
  End;
  GetMem(OBuf, OCap); OLen := 0;
  OutStr(SongName, 20);
  OutStr('!Scream!', 8);
  OutB($1A); OutB(2); OutB(2); OutB(21);
  If SongType = stSTM Then OutB(InitST2)
  Else
  Begin
    OutB(MinL(InitSpeed, 15) Shl 4);
    If InitTempo <> 125 Then Inc(ConvLost);
  End;
  OutB(NP); OutB(GVolume);
  For I := 1 To 13 Do OutB(0);
  Ofs := (1168 + NP * 1024 + 15) And Not 15;
  For I := 1 To 31 Do
    With Smp[I] Do
    Begin
      Ln := MinL(Len, 65534);
      Nm := FName;
      If Nm = '' Then Nm := Copy(Name, 1, 12);
      OutStr(Nm, 12);
      OutB(0); OutB(0);
      If Ln > 0 Then
      Begin
        Offs[I] := Ofs;
        OutW(Ofs Shr 4);
        Ofs := (Ofs + Ln + 15) And Not 15;
      End
      Else
      Begin
        Offs[I] := 0;
        OutW(0);
      End;
      OutW(Ln);
      LS := 0; LE := $FFFF;
      If (LoopLen > 2) And (LoopStart < Ln) Then
      Begin
        LS := LoopStart; LE := MinL(LoopStart + LoopLen, Ln);
      End;
      OutW(LS); OutW(LE);
      OutB(Vol); OutB(0);
      If SongType = stSTM Then OutW(C2Spd) Else OutW(FineToC2(Fine));
      For P := 1 To 6 Do OutB(0);
    End;
  For I := 0 To 127 Do
    If I < SongLen Then OutB(Orders[I]) Else OutB(99);
  For P := 0 To NP - 1 Do
    For R := 0 To NRows - 1 Do
      For C := 0 To 3 Do
      Begin
        Ce := Pat[P][R, C];
        If (Ce.Note >= 1) And (Ce.Note <= 72) Then Nb := (((Ce.Note - 1) Div 12) Shl 4) Or ((Ce.Note - 1) Mod 12)
        Else If Ce.Note = NoteCut Then Nb := $FE
        Else
        Begin
          Nb := $FF;
          If Ce.Note <> NoNote Then Inc(ConvLost);
        End;
        E := Ce.Eff; Pr := Ce.Par; V := Ce.Vol;
        If SongType = stMOD Then
        Begin
          If (E = $C) And (V = NoVol) Then
          Begin
            V := MinL(Pr, 64); E := 0; Pr := 0;
          End
          Else If Not ModToStm(Ce.Eff, Ce.Par, E, Pr) Then Inc(ConvLost);
        End;
        If V = NoVol Then V := 65;
        OutB(Nb);
        OutB(((Ce.Ins And 31) Shl 3) Or (V And 7));
        OutB(((V Shr 3) Shl 4) Or (E And 15));
        OutB(Pr);
      End;
  For I := 1 To 31 Do
    If Offs[I] > 0 Then
    Begin
      While OLen < Offs[I] Do OutB(0);
      Ln := MinL(Smp[I].Len, 65534);
      For P := 0 To Ln - 1 Do OutB(Smp[I].Data^[P]);
    End;
  While (OLen And 15) <> 0 Do OutB(0);
  If NChn > 4 Then
    For P := 0 To NP - 1 Do
      For R := 0 To NRows - 1 Do
        For C := 4 To NChn - 1 Do
          If Not CellEmpty(Pat[P][R, C]) Then Inc(ConvLost);
  SaveSTM := WriteOut(Name);
  FreeMem(OBuf, OCap); OBuf := Nil;
End;

{ ==================================================================== }
{ Partie 5 - Lecteur : sequenceur et mixage                             }
{ ==================================================================== }
{ Le sequenceur suit ProTracker pour un .MOD et Scream Tracker 2 pour un
  .STM (les effets A a J sont ramenes au jeu interne : A tempo de ST2
  (10h), B saut, C coupure (chiffres decimaux), D glissement de volume
  (le chiffre bas l'emporte), E et F glissements, G porte de ton, H
  vibrato, I tremor (11h), J arpege). Un tic dure 2,5 / BPM s (MOD) ou,
  pour un .STM, la duree de ST2 : 23863 / (50 - (F[t shr 4] * (t and 15))
  shr 4) points a 23863 Hz, ou t est l'octet de tempo (60h : 6 tics par
  ligne, 50 tics par seconde). Le mixage est fait en entiers : position
  16.16 dans le sample, pas = frequence / frequence de sortie. }

Type
  TChan = Record
    Note, Ins, Fine, KC2 : LongInt;
    Per, OutPer, Target, PortaSpd : LongInt;
    Vol, OutVol : LongInt;
    Cmd, Prm : LongInt;
    VibPos, VibSpd, VibDep, VibWave : LongInt;
    TrePos, TreSpd, TreDep, TreWave : LongInt;
    LoopRow, LoopCnt : LongInt;
    DTick, DNote, DIns, DVol : LongInt;
    TrmCnt, OffMem : LongInt;
    On : LongInt;
    Pos, Frac, Step : LongInt;
    Data : PSBytes;
    SLen, LStart, LEnd, Loop : LongInt;
    Pan : LongInt;                { 0 : canal de gauche, 1 : de droite }
    Vu : LongInt;
  End;

Const
  SnN = 256;                     { instantanes (un par tic) pour l'affichage }
  PerMinMod = 113 * 16; PerMaxMod = 856 * 16;
  PerMin = 14 * 16; PerMax = 6848 * 16;

Var
  Chn : Array[0..MaxChn - 1] Of TChan;
  Muted : Array[0..MaxChn - 1] Of Boolean;
  OutRate, HQ, Sep : LongInt;
  PlayMode : LongInt;            { 0 arret, 1 morceau, 2 pattern, 3 notes au clavier }
  POrd, PPat, PRow, PTick, PSpeed, PBPM, PST2 : LongInt;
  TickFrames, TickLeft, TickRem : LongInt;
  JumpOrd, BreakRow, LoopTo, PatDelay, PDelayLeft : LongInt;
  DoJump, DoBreak, DoLoop, RowNew, FirstTick : Boolean;
  LoopCount, SongEnded : LongInt;
  Visited : Array[0..MaxOrd - 1, 0..1] Of LongInt;
  Fed : LongInt;                 { trames ecrites depuis le debut du flux }
  MixL, MixR : Array[0..MixMax - 1] Of LongInt;
  Ring : Array[0..RingFrames * 2 - 1] Of SmallInt;
  SnFrame, SnOrd, SnRow, SnPat, SnLoop, SnMode : Array[0..SnN - 1] Of LongInt;
  SnVu, SnSmp, SnNote : Array[0..SnN - 1, 0..MaxChn - 1] Of Byte;
  SnHead : LongInt;

Procedure ClearVisited;
Var I : LongInt;
Begin
  For I := 0 To MaxOrd - 1 Do
  Begin
    Visited[I, 0] := 0; Visited[I, 1] := 0;
  End;
End;

{ marque la ligne ; True si elle avait deja ete jouee }
Function Visit(O, R : LongInt) : Boolean;
Var B : LongInt;
Begin
  B := 1 Shl (R And 31);
  Visit := (Visited[O, R Shr 5] And B) <> 0;
  Visited[O, R Shr 5] := Visited[O, R Shr 5] Or B;
End;

Procedure ResetChannels;
Var C : LongInt;
Begin
  For C := 0 To MaxChn - 1 Do
  Begin
    FillChar(Chn[C], SizeOf(TChan), 0);
    Chn[C].Data := Nil;
    Chn[C].Vol := 64;
    Chn[C].Pan := (C + 1) Div 2 Mod 2;    { 0 1 1 0 0 1 1 0 : a la facon de l'Amiga }
    Chn[C].Per := 428 * 16; Chn[C].OutPer := 428 * 16;
  End;
End;

Procedure SetTickLen;
Var D, Spt, X : LongInt;
Begin
  If SongType = stSTM Then
  Begin
    D := 50 - ((ST2F[(PST2 Shr 4) And 15] * (PST2 And 15)) Shr 4);
    If D = 0 Then D := 1;
    Spt := 23863 Div D;
    If Spt <= 0 Then Spt := Spt + 65536;
    If Spt > 40000 Then Spt := 40000;
    X := Spt * OutRate + TickRem;
    TickFrames := X Div 23863; TickRem := X Mod 23863;
  End
  Else
  Begin
    If PBPM < 32 Then PBPM := 32;
    X := OutRate * 5 + TickRem;
    TickFrames := X Div (PBPM * 2); TickRem := X Mod (PBPM * 2);
  End;
  If TickFrames < 1 Then TickFrames := 1;
End;

Procedure CellFx(Var Ce : TCell; Var Cm, Pm : LongInt);
Begin
  Cm := -1; Pm := Ce.Par;
  If SongType = stMOD Then
  Begin
    If (Ce.Eff <> 0) Or (Ce.Par <> 0) Then Cm := Ce.Eff;
  End
  Else
    Case Ce.Eff Of
      1 : If (Pm Shr 4) <> 0 Then Cm := $10;
      2 : Cm := $B;
      3 : Cm := $D;
      4 : Begin
            Cm := $A;
            If (Pm And 15) <> 0 Then Pm := Pm And 15 Else Pm := Pm And $F0;
          End;
      5 : Cm := 2;
      6 : Cm := 1;
      7 : Cm := 3;
      8 : Cm := 4;
      9 : Cm := $11;
      10 : If Pm <> 0 Then Cm := 0;
    End;
End;

Procedure Trigger(C : LongInt);
Var S, C2 : LongInt;
Begin
  With Chn[C] Do
  Begin
    S := Ins;
    If (S < 1) Or (S > MaxSmp) Then
    Begin
      On := 0;
      Exit;
    End;
    If (Smp[S].Len < 2) Or (Smp[S].Data = Nil) Then
    Begin
      On := 0;
      Exit;
    End;
    Data := Smp[S].Data; SLen := Smp[S].Len;
    If Smp[S].LoopLen > 2 Then
    Begin
      Loop := 1; LStart := Smp[S].LoopStart; LEnd := Smp[S].LoopStart + Smp[S].LoopLen;
      If LEnd > SLen Then LEnd := SLen;
      If LStart >= LEnd - 1 Then
      Begin
        Loop := 0; LStart := 0; LEnd := SLen;
      End;
    End
    Else
    Begin
      Loop := 0; LStart := 0; LEnd := SLen;
    End;
    Pos := 0; Frac := 0; On := 1;
    If SongType = stSTM Then C2 := Smp[S].C2Spd Else C2 := 8363;
    If (C2 <= 0) Or (C2 > 65535) Then C2 := 8363;
    KC2 := MulDiv(56750320, C2, 8363);
  End;
End;

Procedure SetSampleOffset(C, P : LongInt);
Begin
  With Chn[C] Do
  Begin
    If P > 0 Then OffMem := P;
    If On = 0 Then Exit;
    Pos := OffMem * 256;
    If Pos >= LEnd Then
    Begin
      If Loop <> 0 Then Pos := LStart Else On := 0;
    End;
  End;
End;

Procedure ProcessNote(C, N, I, V, Cm, Pm : LongInt);
Var P : LongInt;
Begin
  With Chn[C] Do
  Begin
    If (I >= 1) And (I <= MaxSmp) Then
    Begin
      Ins := I; Vol := Smp[I].Vol; Fine := Smp[I].Fine;
    End;
    If N = NoteCut Then On := 0
    Else If (N >= 1) And (N <= 96) Then
    Begin
      If (Cm = $E) And ((Pm Shr 4) = 5) Then
      Begin
        Fine := Pm And 15;
        If Fine >= 8 Then Fine := Fine - 16;
      End;
      If SongType = stMOD Then P := PeriodOf(N, Fine) Else P := PeriodOf(N, 0);
      If (Cm = 3) Or (Cm = 5) Then
      Begin
        Target := P;
        If On = 0 Then
        Begin
          Note := N; Per := P; Trigger(C);
        End;
      End
      Else
      Begin
        Note := N; Per := P; OutPer := P;
        Trigger(C);
        If VibWave < 4 Then VibPos := 0;
        If TreWave < 4 Then TrePos := 0;
        If Cm = 9 Then SetSampleOffset(C, Pm);
      End;
    End;
    If (V <> NoVol) And (V >= 0) Then Vol := MinL(V, 64);
    OutVol := Vol; TrmCnt := 0;
  End;
End;

Procedure VolSlide(C, P : LongInt);
Begin
  With Chn[C] Do
  Begin
    If (P Shr 4) <> 0 Then Vol := MinL(Vol + (P Shr 4), 64)
    Else Vol := MaxL(Vol - (P And 15), 0);
    OutVol := Vol;
  End;
End;

Procedure TonePorta(C : LongInt);
Begin
  With Chn[C] Do
  Begin
    If Target = 0 Then Exit;
    If Per < Target Then
    Begin
      Per := Per + PortaSpd;
      If Per > Target Then Per := Target;
    End
    Else If Per > Target Then
    Begin
      Per := Per - PortaSpd;
      If Per < Target Then Per := Target;
    End;
    OutPer := Per;
  End;
End;

Function WaveVal(W, P : LongInt) : LongInt;
Var D : LongInt;
Begin
  Case W And 3 Of
    1 : Begin
          D := (P And 31) * 8;
          If P >= 32 Then D := 255 - D;
        End;
    2 : D := 255;
  Else
    D := VibTab[P And 31];
  End;
  WaveVal := D;
End;

Procedure Vibrato(C : LongInt);
Var D : LongInt;
Begin
  With Chn[C] Do
  Begin
    D := (WaveVal(VibWave, VibPos) * VibDep Div 128) * 16;
    If VibPos < 32 Then OutPer := Per + D Else OutPer := Per - D;
    VibPos := (VibPos + VibSpd) And 63;
  End;
End;

Procedure Tremolo(C : LongInt);
Var D : LongInt;
Begin
  With Chn[C] Do
  Begin
    D := WaveVal(TreWave, TrePos) * TreDep Div 64;
    If TrePos < 32 Then OutVol := MinL(Vol + D, 64) Else OutVol := MaxL(Vol - D, 0);
    TrePos := (TrePos + TreSpd) And 63;
  End;
End;

Function ClampPer(P : LongInt) : LongInt;
Begin
  If SongType = stMOD Then
  Begin
    If P < PerMinMod Then P := PerMinMod;
    If P > PerMaxMod Then P := PerMaxMod;
  End
  Else
  Begin
    If P < PerMin Then P := PerMin;
    If P > PerMax Then P := PerMax;
  End;
  ClampPer := P;
End;

{ debut d'une ligne : notes, instruments, volumes et effets du tic 0 }
Procedure ReadRow;
Var C, Cm, Pm, X : LongInt; Ce : TCell;
Begin
  PatDelay := 0;
  For C := 0 To NChn - 1 Do
    With Chn[C] Do
    Begin
      Ce := Pat[PPat][PRow, C];
      CellFx(Ce, Cm, Pm);
      Cmd := Cm; Prm := Pm;
      OutPer := Per; OutVol := Vol;
      If (Cm = $E) And ((Pm Shr 4) = $D) And ((Pm And 15) > 0) Then
      Begin
        DTick := Pm And 15; DNote := Ce.Note; DIns := Ce.Ins; DVol := Ce.Vol;
      End
      Else
      Begin
        DTick := 0;
        If (Ce.Note <> NoNote) Or (Ce.Ins <> 0) Or (Ce.Vol <> NoVol) Then
          ProcessNote(C, Ce.Note, Ce.Ins, Ce.Vol, Cm, Pm);
      End;
      X := Pm And 15;
      Case Cm Of
        3 : If Pm <> 0 Then PortaSpd := Pm * 16;
        4 : Begin
              If (Pm Shr 4) <> 0 Then VibSpd := Pm Shr 4;
              If X <> 0 Then VibDep := X;
            End;
        7 : Begin
              If (Pm Shr 4) <> 0 Then TreSpd := Pm Shr 4;
              If X <> 0 Then TreDep := X;
            End;
        9 : If (Ce.Note = NoNote) Then ;
        $B : If PlayMode = 1 Then
             Begin
               JumpOrd := Pm; DoJump := True;
             End
             Else DoBreak := True;
        $C : Begin
               Vol := MinL(Pm, 64); OutVol := Vol;
             End;
        $D : Begin
               BreakRow := (Pm Shr 4) * 10 + X;
               If BreakRow > 63 Then BreakRow := 0;
               DoBreak := True;
             End;
        $F : If Pm = 0 Then
             Begin
               If PlayMode = 1 Then SongEnded := 1;
             End
             Else If Pm < 32 Then PSpeed := Pm
             Else PBPM := Pm;
        $10 : Begin
                PSpeed := Pm Shr 4; PST2 := Pm;
              End;
        $E : Case Pm Shr 4 Of
               1 : Begin Per := ClampPer(Per - X * 16); OutPer := Per; End;
               2 : Begin Per := ClampPer(Per + X * 16); OutPer := Per; End;
               4 : VibWave := X;
               6 : If X = 0 Then LoopRow := PRow
                   Else If LoopCnt = 0 Then
                   Begin
                     LoopCnt := X; DoLoop := True; LoopTo := LoopRow;
                   End
                   Else
                   Begin
                     Dec(LoopCnt);
                     If LoopCnt > 0 Then
                     Begin
                       DoLoop := True; LoopTo := LoopRow;
                     End;
                   End;
               7 : TreWave := X;
               $A : Begin Vol := MinL(Vol + X, 64); OutVol := Vol; End;
               $B : Begin Vol := MaxL(Vol - X, 0); OutVol := Vol; End;
               $C : If X = 0 Then
                    Begin
                      Vol := 0; OutVol := 0;
                    End;
               $E : PatDelay := X;
             End;
      End;
    End;
End;

{ tics suivants de la ligne }
Procedure TickFx;
Var C, Cm, Pm, X : LongInt;
Begin
  For C := 0 To NChn - 1 Do
    With Chn[C] Do
    Begin
      Cm := Cmd; Pm := Prm; X := Pm And 15;
      OutPer := Per; OutVol := Vol;
      Case Cm Of
        0 : Case PTick Mod 3 Of
              1 : OutPer := MulDiv(Per, P16[8, 13 + (Pm Shr 4)], P16[8, 13]);
              2 : OutPer := MulDiv(Per, P16[8, 13 + X], P16[8, 13]);
            End;
        1 : Begin Per := ClampPer(Per - Pm * 16); OutPer := Per; End;
        2 : Begin Per := ClampPer(Per + Pm * 16); OutPer := Per; End;
        3 : TonePorta(C);
        4 : Vibrato(C);
        5 : Begin TonePorta(C); VolSlide(C, Pm); End;
        6 : Begin Vibrato(C); VolSlide(C, Pm); End;
        7 : Tremolo(C);
        $A : VolSlide(C, Pm);
        $E : Case Pm Shr 4 Of
               9 : If (X > 0) And (PTick Mod X = 0) And (Data <> Nil) Then
                   Begin
                     Pos := 0; Frac := 0; On := 1;
                   End;
               $C : If PTick = X Then
                    Begin
                      Vol := 0; OutVol := 0;
                    End;
               $D : If (PTick = X) And (DTick > 0) Then
                    Begin
                      DTick := 0;
                      ProcessNote(C, DNote, DIns, DVol, -1, 0);
                    End;
             End;
        $11 : Begin
                If TrmCnt Mod ((Pm Shr 4) + X + 2) > (Pm Shr 4) Then OutVol := 0;
                Inc(TrmCnt);
              End;
      End;
    End;
End;

Procedure SetOrder(O : LongInt);
Begin
  If (O >= SongLen) Or (O < 0) Then
  Begin
    O := Restart;
    If (O >= SongLen) Or (O < 0) Then O := 0;
    Inc(LoopCount);
    ClearVisited;
  End;
  POrd := O; PPat := Orders[O];
End;

Procedure NextRow;
Begin
  RowNew := True;
  If PDelayLeft > 0 Then
  Begin
    Dec(PDelayLeft);
    RowNew := False;
    Exit;
  End;
  If DoLoop Then
  Begin
    { boucle de pattern (E6x) : les lignes rejouees ne sont pas une fin }
    PRow := LoopTo;
    Visited[POrd, 0] := 0; Visited[POrd, 1] := 0;
  End
  Else If DoJump Or DoBreak Then
  Begin
    If PlayMode = 2 Then
    Begin
      If DoBreak Then PRow := BreakRow Else PRow := 0;
    End
    Else
    Begin
      If DoBreak Then PRow := BreakRow Else PRow := 0;
      If DoJump Then SetOrder(JumpOrd) Else SetOrder(POrd + 1);
    End;
  End
  Else
  Begin
    Inc(PRow);
    If PRow >= NRows Then
    Begin
      PRow := 0;
      If PlayMode = 1 Then SetOrder(POrd + 1);
    End;
  End;
  If PlayMode = 1 Then
    If Visit(POrd, PRow) Then
    Begin
      Inc(LoopCount);
      ClearVisited;
      Dummy := Ord(Visit(POrd, PRow));
    End;
  DoJump := False; DoBreak := False; DoLoop := False;
  BreakRow := 0;
End;

{ pas du mixage de chaque canal (periode et frequence de sortie) }
Procedure UpdateSteps;
Var C, P : LongInt;
Begin
  For C := 0 To MaxChn - 1 Do
    With Chn[C] Do
    Begin
      P := OutPer;
      If P < PerMin Then P := PerMin;
      If P > PerMax Then P := PerMax;
      Step := MulDiv(MulDiv(KC2, 256, P), 256, OutRate);
    End;
End;

Procedure TakeSnapshot;
Var I, C : LongInt;
Begin
  I := SnHead Mod SnN;
  SnFrame[I] := Fed; SnOrd[I] := POrd; SnRow[I] := PRow; SnPat[I] := PPat;
  SnLoop[I] := LoopCount; SnMode[I] := PlayMode;
  For C := 0 To MaxChn - 1 Do
  Begin
    If Chn[C].On <> 0 Then
    Begin
      SnVu[I, C] := MinL(Chn[C].Vu, 64); SnSmp[I, C] := Chn[C].Ins; SnNote[I, C] := Chn[C].Note;
    End
    Else
    Begin
      SnVu[I, C] := 0; SnSmp[I, C] := 0; SnNote[I, C] := 0;
    End;
  End;
  Inc(SnHead);
End;

Procedure DoTick;
Begin
  If (PlayMode = 1) Or (PlayMode = 2) Then
  Begin
    If Not FirstTick Then
    Begin
      Inc(PTick);
      If PTick >= PSpeed Then
      Begin
        PTick := 0;
        NextRow;
      End;
    End
    Else
    Begin
      FirstTick := False; RowNew := True;
      If PlayMode = 1 Then Dummy := Ord(Visit(POrd, PRow));
    End;
    If (PTick = 0) And RowNew Then
    Begin
      ReadRow;
      If PatDelay > 0 Then PDelayLeft := PatDelay;
    End
    Else TickFx;
    If PSpeed < 1 Then PSpeed := 1;
  End;
  UpdateSteps;
  SetTickLen;
  TakeSnapshot;
End;

{ debut de la lecture : mode 1 morceau depuis l'ordre O et la ligne R,
  2 pattern P en boucle, 3 notes jouees au clavier }
Procedure StartPlay(Mode, O, R, P : LongInt);
Begin
  ResetChannels;
  PlayMode := Mode; LoopCount := 0; SongEnded := 0;
  ClearVisited;
  PSpeed := InitSpeed; PBPM := InitTempo; PST2 := InitST2;
  If SongType = stSTM Then PSpeed := InitST2 Shr 4;
  If PSpeed < 1 Then PSpeed := 6;
  PTick := 0; TickLeft := 0; TickRem := 0; PDelayLeft := 0; PatDelay := 0;
  DoJump := False; DoBreak := False; DoLoop := False; FirstTick := True;
  If (O < 0) Or (O >= SongLen) Then O := 0;
  If (R < 0) Or (R >= NRows) Then R := 0;
  POrd := O; PRow := R;
  If Mode = 2 Then PPat := P Else PPat := Orders[O];
  If (PPat < 0) Or (PPat >= MaxPat) Then PPat := 0;
End;

{ note jouee au clavier (editeur, samples) sur le canal C }
Procedure JamNote(C, N, I : LongInt);
Begin
  If (C < 0) Or (C >= MaxChn) Then Exit;
  With Chn[C] Do
  Begin
    Cmd := -1;
    If (I >= 1) And (I <= MaxSmp) Then
    Begin
      Ins := I; Vol := Smp[I].Vol; Fine := Smp[I].Fine;
    End;
    If (N < 1) Or (N > 96) Then
    Begin
      On := 0;
      Exit;
    End;
    Note := N;
    If SongType = stMOD Then Per := PeriodOf(N, Fine) Else Per := PeriodOf(N, 0);
    OutPer := Per; OutVol := Vol;
    Trigger(C);
  End;
  UpdateSteps;
End;

{ mixe N trames d'un canal dans MixL / MixR }
Procedure MixOne(C, N, GL, GR : LongInt);
Var I, P, F, St, S, Nx, LE, LS, Lp, Pk, Fi : LongInt; D : PSBytes;
Begin
  D := Chn[C].Data;
  If D = Nil Then
  Begin
    Chn[C].On := 0;
    Exit;
  End;
  P := Chn[C].Pos; F := Chn[C].Frac; St := Chn[C].Step;
  LE := Chn[C].LEnd; LS := Chn[C].LStart; Lp := Chn[C].Loop;
  Fi := St And $FFFF; St := St Shr 16;
  Pk := 0;
  If P >= LE Then P := LE - 1;
  If P < 0 Then P := 0;
  I := 0;
  While I < N Do
  Begin
    S := D^[P];
    If HQ <> 0 Then
    Begin
      Nx := P + 1;
      If Nx >= LE Then
      Begin
        If Lp <> 0 Then Nx := LS Else Nx := P;
      End;
      S := S + ((D^[Nx] - S) * F) Div 65536;
    End;
    MixL[I] := MixL[I] + S * GL;
    MixR[I] := MixR[I] + S * GR;
    If S < 0 Then S := -S;
    If S > Pk Then Pk := S;
    F := F + Fi;
    P := P + St + (F Shr 16);
    F := F And $FFFF;
    If P >= LE Then
    Begin
      If Lp <> 0 Then P := LS + (P - LS) Mod (LE - LS)
      Else
      Begin
        Chn[C].On := 0;
        Break;
      End;
    End;
    Inc(I);
  End;
  Chn[C].Pos := P; Chn[C].Frac := F;
  Chn[C].Vu := Pk * Chn[C].OutVol Div 128;
End;

{ mixe N trames dans l'anneau a partir de la trame W (sans repli) }
Procedure MixBlock(N, W : LongInt);
Var C, I, V, PL, PR, GL, GR, L, R, Sh : LongInt;
Begin
  For I := 0 To N - 1 Do
  Begin
    MixL[I] := 0; MixR[I] := 0;
  End;
  PL := 128 + 128 * Sep Div 100;
  PR := 256 - PL;
  For C := 0 To NChn - 1 Do
    If Chn[C].On <> 0 Then
    Begin
      V := Chn[C].OutVol * GVolume;
      If Muted[C] Then V := 0;
      If Chn[C].Pan = 0 Then
      Begin
        GL := V * PL Div 256; GR := V * PR Div 256;
      End
      Else
      Begin
        GL := V * PR Div 256; GR := V * PL Div 256;
      End;
      MixOne(C, N, GL, GR);
    End
    Else Chn[C].Vu := 0;
  If NChn <= 4 Then Sh := 5 Else Sh := 6;
  For I := 0 To N - 1 Do
  Begin
    L := MixL[I] Div (1 Shl Sh); R := MixR[I] Div (1 Shl Sh);
    If L > 32767 Then L := 32767;
    If L < -32767 Then L := -32767;
    If R > 32767 Then R := 32767;
    If R < -32767 Then R := -32767;
    Ring[(W + I) * 2] := L;
    Ring[(W + I) * 2 + 1] := R;
  End;
End;

{ produit N trames dans l'anneau (Fed avance) }
Procedure Render(N : LongInt);
Var K, W : LongInt;
Begin
  While N > 0 Do
  Begin
    If TickLeft <= 0 Then
    Begin
      DoTick;
      TickLeft := TickFrames;
    End;
    W := Fed Mod RingFrames;
    K := N;
    If K > TickLeft Then K := TickLeft;
    If K > MixMax Then K := MixMax;
    If K > RingFrames - W Then K := RingFrames - W;
    MixBlock(K, W);
    Fed := Fed + K; N := N - K; TickLeft := TickLeft - K;
  End;
End;

{ ==================================================================== }
{ Partie 6 - Son : fil de mixage et flux de MDM.DLL                      }
{ ==================================================================== }
{ Le fil de mixage (MixThread) est le seul a appeler MDM.DLL et a toucher
  l'etat du lecteur pendant la lecture. Le fil de l'ecran lui envoie une
  demande (ReqCmd) et attend qu'il l'ait prise. Toutes les 10 ms, le fil
  demande a MDM la position jouee (MdmFeed) et mixe ce qui manque pour
  garder LeadMs d'avance dans l'anneau (une seconde de son) : l'ecran
  peut etre redessine, une boite peut rester ouverte, le son continue.
  Sans carte son (MdmStream refuse), la position avance a l'horloge
  (KTicks) : la lecture est muette mais l'affichage suit. }

Const
  rqPlaySong = 1; rqPlayPat = 2; rqStop = 3; rqJam = 4; rqQuit = 5;
  LeadMs = 300;                  { avance du son sur la position jouee }
  JamMs = 100;                   { avance pour les notes jouees au clavier }

Var
  ReqCmd, ReqA, ReqB, ReqC : LongInt;
  ThreadOn, ThreadTid : LongInt;
  StreamOn, NoCard, Played, VirtT0, VirtF0, StrRetry, JamIdle, EndAt : LongInt;

{ avance voulue (trames) : courte pour les notes jouees au clavier }
Function LeadFrames : LongInt;
Begin
  If PlayMode = 3 Then LeadFrames := OutRate * JamMs Div 1000
  Else LeadFrames := OutRate * LeadMs Div 1000;
End;

Procedure StopStream;
Begin
  If StreamOn <> 0 Then Dummy := MdmStop;
  StreamOn := 0;
End;

{ lance le flux sur l'anneau (deja rempli de LeadMs de son) }
Procedure StartStream;
Begin
  StreamOn := 0;
  Played := 0;
  If TestMode Then
  Begin
    NoCard := 1;
  End
  Else If MdmStream(LongInt(@Ring), RingFrames * 4, OutRate, 16, 2) = 0 Then
  Begin
    StreamOn := 1; NoCard := 0;
    Played := MdmFeed(Fed * 4, 0);
    If Played < 0 Then Played := 0 Else Played := Played Div 4;
  End
  Else NoCard := 1;
  VirtT0 := KTicks; VirtF0 := 0;
End;

Procedure BeginPlay(Mode, A, B, C : LongInt);
Begin
  StopStream;
  If Mode = 3 Then
  Begin
    If PlayMode = 0 Then StartPlay(3, 0, 0, 0);
    PlayMode := 3;
    JamNote(A, B, C);
  End
  Else If Mode = 2 Then StartPlay(2, 0, B, A)
  Else StartPlay(1, A, B, 0);
  Fed := 0; SnHead := 0; JamIdle := 0; EndAt := -1;
  Render(LeadFrames);
  StartStream;
End;

{ position jouee (trames depuis le debut du flux) }
Procedure UpdatePlayed;
Var R : LongInt;
Begin
  If StreamOn <> 0 Then
  Begin
    R := MdmFeed(Fed * 4, 0);
    If R < 0 Then
    Begin
      { un autre programme a pris la carte : on continue a l'horloge }
      StreamOn := 0; NoCard := 1;
      VirtT0 := KTicks; VirtF0 := Played;
    End
    Else Played := R Div 4;
  End
  Else
    Played := VirtF0 + MulDiv(KTicks - VirtT0, OutRate, 1000);
  If Played > Fed Then Played := Fed;
End;

Procedure Pump;
Var Want, N : LongInt;
Begin
  UpdatePlayed;
  Want := Played + LeadFrames;
  N := Want - Fed;
  If N > RingFrames - OutRate Div 10 - (Fed - Played) Then N := RingFrames - OutRate Div 10 - (Fed - Played);
  If N > 0 Then
  Begin
    Render(N);
    If StreamOn <> 0 Then Dummy := MdmFeed(Fed * 4, 0);
  End;
End;

Function AnyChannelOn : Boolean;
Var C : LongInt;
Begin
  AnyChannelOn := False;
  For C := 0 To MaxChn - 1 Do
    If (Chn[C].On <> 0) And (Chn[C].OutVol > 0) Then AnyChannelOn := True;
End;

Function MixThread(Arg : LongInt) : LongInt;
Var Cmd : LongInt;
Begin
  MixThread := 0;
  Repeat
    Cmd := ReqCmd;
    If Cmd <> 0 Then
    Begin
      Case Cmd Of
        rqPlaySong : BeginPlay(1, ReqA, ReqB, 0);
        rqPlayPat : BeginPlay(2, ReqA, ReqB, 0);
        rqJam : If PlayMode = 3 Then JamNote(ReqA, ReqB, ReqC)
                Else If PlayMode = 0 Then BeginPlay(3, ReqA, ReqB, ReqC)
                Else JamNote(ReqA, ReqB, ReqC);
        rqStop, rqQuit :
          Begin
            StopStream;
            PlayMode := 0;
            ResetChannels;
          End;
      End;
      ReqCmd := 0;
      If Cmd = rqQuit Then Break;
    End;
    If PlayMode <> 0 Then
    Begin
      Pump;
      { notes jouees au clavier : le flux s'arrete apres 2 s de silence }
      If PlayMode = 3 Then
      Begin
        If AnyChannelOn Then JamIdle := 0 Else Inc(JamIdle);
        If JamIdle > 200 Then
        Begin
          StopStream;
          PlayMode := 0;
        End;
      End;
      { F00 : fin du morceau (ProTracker) }
      If (PlayMode = 1) And (SongEnded <> 0) And (EndAt < 0) Then EndAt := Fed;
      If (PlayMode = 1) And (EndAt >= 0) And (Played >= EndAt) Then
      Begin
        StopStream;
        PlayMode := 0;
      End;
    End;
    Dummy := DosSleep(10);
  Until False;
  ThreadOn := 0;
End;

{ envoie une demande au fil de mixage et attend qu'il l'ait prise }
Procedure SendReq(Cmd, A, B, C : LongInt);
Var K : LongInt;
Begin
  K := 0;
  While (ReqCmd <> 0) And (K < 100) Do
  Begin
    Dummy := DosSleep(5);
    Inc(K);
  End;
  ReqA := A; ReqB := B; ReqC := C;
  ReqCmd := Cmd;
  K := 0;
  While (ReqCmd <> 0) And (K < 200) Do
  Begin
    Dummy := DosSleep(5);
    Inc(K);
  End;
End;

Procedure StartThread;
Begin
  ReqCmd := 0;
  ThreadOn := 1;
  If DosCreateThread(LongInt(@ThreadTid), LongInt(@MixThread), 0, 0, 65536) <> 0 Then ThreadOn := 0;
End;

Procedure StopPlay;
Begin
  If ThreadOn <> 0 Then SendReq(rqStop, 0, 0, 0)
  Else
  Begin
    StopStream;
    PlayMode := 0;
  End;
End;

{ instantane du son en train d'etre joue (le plus recent avant Played) }
Function CurSnap : LongInt;
Var H, I, K, P : LongInt;
Begin
  CurSnap := -1;
  H := SnHead;
  P := Played;
  If H = 0 Then Exit;
  K := H - 1;
  I := 0;
  While (I < SnN - 1) And (K > 0) And (SnFrame[K Mod SnN] > P) Do
  Begin
    Dec(K); Inc(I);
  End;
  CurSnap := K Mod SnN;
End;

{ ==================================================================== }
{ Partie 7 - Ecran (VIOCALLS), clavier (KrnKbdRead) et souris           }
{ ==================================================================== }
{ Comme Zero QuickPascal : l'ecran est compose dans Scr (caractere +
  attribut Shl 8), puis Flush recopie les lignes qui ont change par
  VioWrtCellStr. Le clavier est lu dans la file de la session par
  KrnKbdRead (code de balayage, caractere, etat des touches) : le
  clavier de piano de l'editeur suit la position des touches. Souris : en
  plein ecran, file de MOUCALLS (lue seulement quand l'ecran est a la
  session, KrnSesCtl 9) et fleche dessinee par Flush ; dans une fenetre
  OS/2, console de PMVIOP.DLL (WinConsoleReadPointerEvent). }

Type
  TScreen = Array[0..ScrW * ScrH - 1] Of Word;

Var
  Scr, Shown : TScreen;
  ShownOk : Boolean;
  CurOn : Boolean;
  CurX, CurY : LongInt;
  LastCurOn : Boolean;
  LastCurX, LastCurY : LongInt;
  RowBuf : Array[0..ScrW * 2 - 1] Of Byte;
  MouH : LongInt;
  ConH, ConRead, ConAttach, ConDetach : LongInt;
  ConTried : Boolean;
  MouX, MouY, MouBtn, MouKind : LongInt;
  MouShow : Boolean;
  MouLastT, MouLastX, MouLastY : LongInt;
  MouUpPending : Boolean;
  FgLast : LongInt;
  EvShift, EvScan : LongInt;
  AltArmed : Boolean;
  KbdOldMode : LongInt;
  KbdModeSet : Boolean;
  InWindow : Boolean;

Function Call1(F, A1 : LongInt) : LongInt;
Var R : LongInt;
Begin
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
  Call1 := R;
End;

Function Call2(F, A1, A2 : LongInt) : LongInt;
Var R : LongInt;
Begin
  asm
    push ebx
    push esi
    push edi
    mov eax,A2
    push eax
    mov eax,A1
    push eax
    mov eax,F
    call eax
    add esp,8
    mov R,eax
    pop edi
    pop esi
    pop ebx
  end;
  Call2 := R;
End;

Function Call3(F, A1, A2, A3 : LongInt) : LongInt;
Var R : LongInt;
Begin
  asm
    push ebx
    push esi
    push edi
    mov eax,A3
    push eax
    mov eax,A2
    push eax
    mov eax,A1
    push eax
    mov eax,F
    call eax
    add esp,12
    mov R,eax
    pop edi
    pop esi
    pop ebx
  end;
  Call3 := R;
End;

Procedure PutC(X, Y, Ch, A : LongInt);
Begin
  If (X >= 0) And (X < ScrW) And (Y >= 0) And (Y < ScrH) Then
    Scr[Y * ScrW + X] := (Ch And 255) Or ((A And 255) Shl 8);
End;

Procedure PutS(X, Y : LongInt; S : String; A : LongInt);
Var I : LongInt;
Begin
  For I := 1 To Length(S) Do PutC(X + I - 1, Y, Ord(S[I]), A);
End;

{ texte dont les majuscules marquees par ~ sont dans l'attribut AHi }
Function PutHi(X, Y : LongInt; S : String; A, AHi : LongInt) : LongInt;
Var I, N : LongInt; Hi : Boolean;
Begin
  N := 0; Hi := False;
  For I := 1 To Length(S) Do
    If S[I] = '~' Then Hi := True
    Else
    Begin
      If Hi Then PutC(X + N, Y, Ord(S[I]), AHi) Else PutC(X + N, Y, Ord(S[I]), A);
      Hi := False;
      Inc(N);
    End;
  PutHi := N;
End;

Function HiLen(S : String) : LongInt;
Var I, N : LongInt;
Begin
  N := 0;
  For I := 1 To Length(S) Do If S[I] <> '~' Then Inc(N);
  HiLen := N;
End;

Function HiKey(S : String) : Char;
Var I : LongInt;
Begin
  HiKey := #0;
  I := Pos('~', S);
  If (I > 0) And (I < Length(S)) Then HiKey := UpStr(S[I + 1])[1];
End;

Procedure Fill(X1, Y1, X2, Y2, Ch, A : LongInt);
Var X, Y : LongInt;
Begin
  For Y := Y1 To Y2 Do
    For X := X1 To X2 Do PutC(X, Y, Ch, A);
End;

Procedure SetAttr(X1, Y1, X2, Y2, A : LongInt);
Var X, Y : LongInt;
Begin
  For Y := Y1 To Y2 Do
    For X := X1 To X2 Do
      If (X >= 0) And (X < ScrW) And (Y >= 0) And (Y < ScrH) Then
        Scr[Y * ScrW + X] := (Scr[Y * ScrW + X] And 255) Or ((A And 255) Shl 8);
End;

Procedure Shadow(X1, Y1, X2, Y2 : LongInt);
Begin
  SetAttr(X2 + 1, Y1 + 1, X2 + 2, Y2 + 1, $08);
  SetAttr(X1 + 2, Y2 + 1, X2 + 2, Y2 + 1, $08);
End;

Procedure Box(X1, Y1, X2, Y2, A : LongInt; Dbl : Boolean);
Var X, Y, H, V, C1, C2, C3, C4 : LongInt;
Begin
  If Dbl Then
  Begin
    H := 205; V := 186; C1 := 201; C2 := 187; C3 := 200; C4 := 188;
  End
  Else
  Begin
    H := 196; V := 179; C1 := 218; C2 := 191; C3 := 192; C4 := 217;
  End;
  For X := X1 + 1 To X2 - 1 Do
  Begin
    PutC(X, Y1, H, A);
    PutC(X, Y2, H, A);
  End;
  For Y := Y1 + 1 To Y2 - 1 Do
  Begin
    PutC(X1, Y, V, A);
    PutC(X2, Y, V, A);
  End;
  PutC(X1, Y1, C1, A); PutC(X2, Y1, C2, A); PutC(X1, Y2, C3, A); PutC(X2, Y2, C4, A);
End;

Procedure CenterS(X1, X2, Y : LongInt; S : String; A : LongInt);
Begin
  PutS(X1 + ((X2 - X1 + 1) - Length(S)) Div 2, Y, S, A);
End;

Procedure SetCursor(X, Y : LongInt);
Begin
  CurOn := True; CurX := X; CurY := Y;
End;

Procedure HideCursor;
Begin
  CurOn := False;
End;

Procedure EnsureText;
Var M : Array[0..5] Of Word; Bm : Array[0..11] Of Byte;
Begin
  FillChar(Bm, SizeOf(Bm), 0);
  Bm[0] := 12;
  If VioGetMode(LongInt(@Bm), 0) = 0 Then
    If ((Bm[2] And 2) <> 0) Or (Bm[4] + Bm[5] * 256 <> 80) Then
    Begin
      M[0] := 8; M[1] := 1 Or (4 Shl 8); M[2] := 80; M[3] := 25;
      Dummy := VioSetMode(LongInt(@M), 0);
    End;
  { fond intense au lieu du clignotement }
  M[0] := 6; M[1] := 2; M[2] := 1;
  Dummy := VioSetState(LongInt(@M), 0);
  ShownOk := False;
End;

Function CellWant(X, Y : LongInt) : Word;
Var W : Word; A : LongInt;
Begin
  W := Scr[Y * ScrW + X];
  If MouShow And (X = MouX) And (Y = MouY) Then
  Begin
    A := (W Shr 8) And 255;
    A := ((A And $0F) Shl 4) Or ((A Shr 4) And $07);
    If A = ((W Shr 8) And 255) Then A := $70;
    W := (W And 255) Or (A Shl 8);
  End;
  CellWant := W;
End;

Procedure Flush;
Var Y, X, P : LongInt; Diff : Boolean; Ci : Array[0..3] Of Word; Want : Word;
Begin
  If TestMode Then Exit;
  For Y := 0 To ScrH - 1 Do
  Begin
    Diff := Not ShownOk;
    X := 0;
    While (Not Diff) And (X < ScrW) Do
    Begin
      If CellWant(X, Y) <> Shown[Y * ScrW + X] Then Diff := True;
      Inc(X);
    End;
    If Diff Then
    Begin
      For X := 0 To ScrW - 1 Do
      Begin
        P := Y * ScrW + X;
        Want := CellWant(X, Y);
        Shown[P] := Want;
        RowBuf[X * 2] := Want And 255;
        RowBuf[X * 2 + 1] := (Want Shr 8) And 255;
      End;
      Dummy := VioWrtCellStr(LongInt(@RowBuf), ScrW * 2, Y, 0, 0);
    End;
  End;
  ShownOk := True;
  If CurOn <> LastCurOn Then
  Begin
    If CurOn Then
    Begin
      Ci[0] := Word(-80); Ci[1] := Word(-100); Ci[2] := 1; Ci[3] := 0;
    End
    Else
    Begin
      Ci[0] := 0; Ci[1] := Word(-100); Ci[2] := 1; Ci[3] := $FFFF;
    End;
    Dummy := VioSetCurType(LongInt(@Ci), 0);
    LastCurOn := CurOn;
    LastCurX := -1;
  End;
  { curseur cache : la fenetre OS/2 (PMVIOP) dessine toujours le curseur
    de la session ; il va dans le coin de la ligne d'etat }
  If Not CurOn Then
  Begin
    CurX := ScrW - 1; CurY := ScrH - 1;
  End;
  If (CurX <> LastCurX) Or (CurY <> LastCurY) Then
  Begin
    Dummy := VioSetCurPos(CurY, CurX, 0);
    LastCurX := CurX; LastCurY := CurY;
  End;
End;

Procedure KbdReport(On : Boolean);
Begin
  If On Then
  Begin
    If Not KbdModeSet Then
    Begin
      KbdOldMode := KKbdCtl(2, 1);
      KbdModeSet := True;
    End
    Else Dummy := KKbdCtl(2, 1);
  End
  Else If KbdModeSet Then
  Begin
    Dummy := KKbdCtl(2, KbdOldMode);
    KbdModeSet := False;
  End;
End;

Procedure ConFind;
Var H, R, I, Q, Me : LongInt; Inf : Array[0..15] Of LongInt; Fail : Array[0..63] Of Byte;
Begin
  If ConTried Then Exit;
  ConTried := True;
  H := 0;
  If DosLoadModule(LongInt(@Fail), 64, Z('PMVIOP'), LongInt(@H)) <> 0 Then Exit;
  Q := 0; ConRead := 0; ConAttach := 0; ConDetach := 0;
  R := DosQueryProcAddr(H, 0, Z('QUERYCONSOLE'), LongInt(@Q));
  R := DosQueryProcAddr(H, 0, Z('WINCONSOLEREADPOINTEREVENT'), LongInt(@ConRead));
  R := DosQueryProcAddr(H, 0, Z('WINCONSOLEATTACHMOUSEUSER'), LongInt(@ConAttach));
  R := DosQueryProcAddr(H, 0, Z('WINCONSOLEDETACHMOUSEUSER'), LongInt(@ConDetach));
  If (Q = 0) Or (ConRead = 0) Or (ConAttach = 0) Then Exit;
  Me := KSes(1, 0, 0);
  For I := 0 To 15 Do
  Begin
    Inf[5] := -9;
    If Call2(Q, $56430001 + I, LongInt(@Inf)) = 0 Then
      If Inf[5] = Me Then ConH := $56430001 + I;
  End;
  If ConH <> 0 Then
    If Call1(ConAttach, ConH) <> 0 Then ConH := 0;
End;

Procedure MouseDone;
Begin
  If MouH <> 0 Then Dummy := MouClose(MouH);
  MouH := 0;
  If (ConH <> 0) And (ConDetach <> 0) Then Dummy := Call1(ConDetach, ConH);
  ConH := 0;
End;

Procedure CheckMode;
Var Fg : LongInt;
Begin
  If TestMode Then Exit;
  Fg := KSes(9, 0, 0);
  If Fg <> FgLast Then
  Begin
    FgLast := Fg;
    If Fg <> 0 Then
    Begin
      If MouH = 0 Then
        If MouOpen(0, LongInt(@MouH)) <> 0 Then MouH := 0;
      KbdReport(True);
    End
    Else ConFind;
  End;
  If InWindow <> ((Fg = 0) And (ConH <> 0)) Then ShownOk := False;
  InWindow := (Fg = 0) And (ConH <> 0);
  MouShow := (Fg <> 0) And (MouH <> 0);
End;

Function NavCtrl(Sc : LongInt) : LongInt;
Begin
  Case Sc Of
    $47 : NavCtrl := $77;  $48 : NavCtrl := $8D;  $49 : NavCtrl := $84;
    $4B : NavCtrl := $73;  $4D : NavCtrl := $74;  $4F : NavCtrl := $75;
    $50 : NavCtrl := $91;  $51 : NavCtrl := $76;  $52 : NavCtrl := $92;
    $53 : NavCtrl := $93;
  Else
    NavCtrl := Sc;
  End;
End;

{ traduit une frappe de la file du noyau ; 0 si elle ne donne rien }
Function DecodeKey(V, Xt : LongInt) : LongInt;
Var Sc, Ch, St : LongInt; Gray : Boolean;
Begin
  DecodeKey := 0;
  Sc := (V Shr 8) And 255; Ch := V And 255; St := Xt And $FFFF;
  Gray := (Xt And $10000) <> 0;
  If (Xt And $40000) <> 0 Then
  Begin
    If (Sc And $7F) = $38 Then
    Begin
      If (Xt And $20000) = 0 Then AltArmed := True
      Else If AltArmed Then
      Begin
        AltArmed := False;
        DecodeKey := kAltAlone;
      End;
    End
    Else AltArmed := False;
    Exit;
  End;
  If (Xt And $20000) <> 0 Then Exit;
  AltArmed := False;
  EvShift := St; EvScan := Sc;
  If Gray And (Sc = $4E) Then
  Begin
    DecodeKey := kGrayPlus;
    Exit;
  End;
  If (Sc = $4A) And ((Ch = Ord('-')) Or (Ch = 0)) And Not ((St And ksShift) <> 0) Then
  Begin
    DecodeKey := kGrayMinus;
    Exit;
  End;
  If (Sc = $4E) And ((Ch = Ord('+')) Or (Ch = 0)) Then
  Begin
    DecodeKey := kGrayPlus;
    Exit;
  End;
  If (Ch = 0) And (Sc > $58) Then
  Begin
    DecodeKey := $100 + Sc;
    Exit;
  End;
  If ((St And ksAlt) <> 0) And Not ((Ch <> 0) And ((St And $0800) <> 0) And ((St And $0200) = 0)) Then
  Begin
    If (Sc >= $3B) And (Sc <= $44) Then DecodeKey := $100 + Sc + $2D
    Else DecodeKey := $100 + Sc;
    Exit;
  End;
  If (Sc >= $3B) And (Sc <= $44) And ((Ch = 0) Or (Ch = $E0)) Then
  Begin
    If (St And ksCtrl) <> 0 Then DecodeKey := $100 + Sc + $23
    Else If (St And ksShift) <> 0 Then DecodeKey := $100 + Sc + $19
    Else DecodeKey := $100 + Sc;
    Exit;
  End;
  If (Sc >= $47) And (Sc <= $53) And (Gray Or (Ch = 0) Or (Ch = $E0)) And (Sc <> $4A) And (Sc <> $4E) And (Sc <> $4C) Then
  Begin
    If (St And ksCtrl) <> 0 Then DecodeKey := $100 + NavCtrl(Sc)
    Else DecodeKey := $100 + Sc;
    Exit;
  End;
  If Sc = $0F Then
  Begin
    If (St And ksShift) <> 0 Then DecodeKey := kShTab Else DecodeKey := kTab;
    Exit;
  End;
  If (Ch = $E0) And Gray And (Sc = $1C) Then Ch := 13;
  If Ch <> 0 Then
  Begin
    If (St And ksCtrl) <> 0 Then
    Begin
      If ((Ch >= 64) And (Ch <= 95)) Or ((Ch >= 97) And (Ch <= 122)) Then Ch := Ch And $1F;
    End;
    DecodeKey := Ch;
    Exit;
  End;
  If Sc <> 0 Then DecodeKey := $100 + Sc;
End;

Function MouPoll : Boolean;
Var Ev : Array[0..15] Of Byte; W, Fs, T, B, R, C : LongInt;
Begin
  MouPoll := False;
  If MouUpPending Then
  Begin
    MouUpPending := False;
    MouKind := mkUp; MouBtn := 0;
    MouPoll := True;
    Exit;
  End;
  If MouShow Then
  Begin
    W := 0;
    FillChar(Ev, SizeOf(Ev), 0);
    If MouReadEventQue(LongInt(@Ev), LongInt(@W), MouH) <> 0 Then Exit;
    Fs := Ev[0] + Ev[1] * 256;
    T := Ev[2] + Ev[3] Shl 8 + Ev[4] Shl 16 + Ev[5] Shl 24;
    If (Fs = 0) And (T = 0) Then Exit;
    R := Ev[6] + Ev[7] * 256; C := Ev[8] + Ev[9] * 256;
    If R > ScrH - 1 Then R := ScrH - 1;
    If C > ScrW - 1 Then C := ScrW - 1;
    MouX := C; MouY := R;
    If (Fs And $100) <> 0 Then
    Begin
      MouKind := mkWheelUp; MouPoll := True;
      Exit;
    End;
    If (Fs And $200) <> 0 Then
    Begin
      MouKind := mkWheelDown; MouPoll := True;
      Exit;
    End;
    B := 0;
    If (Fs And $06) <> 0 Then B := B Or 1;
    If (Fs And $18) <> 0 Then B := B Or 2;
    If ((B And 1) <> 0) And ((MouBtn And 1) = 0) Then
    Begin
      MouKind := mkDown;
      If (KTicks - MouLastT < 450) And (MouLastX = MouX) And (MouLastY = MouY) Then
      Begin
        MouKind := mkDouble;
        MouLastT := 0;
      End
      Else MouLastT := KTicks;
      MouLastX := MouX; MouLastY := MouY;
    End
    Else If ((B And 2) <> 0) And ((MouBtn And 2) = 0) Then MouKind := mkRight
    Else If (B = 0) And (MouBtn <> 0) Then MouKind := mkUp
    Else MouKind := mkMove;
    MouBtn := B;
    If MouKind = mkMove Then
    Begin
      MouPoll := MouBtn <> 0;
      If MouBtn = 0 Then Flush;
    End
    Else MouPoll := True;
    Exit;
  End;
  If InWindow And (ConRead <> 0) Then
  Begin
    FillChar(Ev, SizeOf(Ev), 0);
    If Call3(ConRead, ConH, LongInt(@Ev), 0) <> 0 Then Exit;
    Fs := Ev[0] + Ev[1] * 256;
    R := Ev[6] + Ev[7] * 256; C := Ev[8] + Ev[9] * 256;
    If R > ScrH - 1 Then R := ScrH - 1;
    If C > ScrW - 1 Then C := ScrW - 1;
    MouX := C; MouY := R;
    If (Fs And 4) <> 0 Then
    Begin
      MouKind := mkDown;
      If (KTicks - MouLastT < 450) And (MouLastX = MouX) And (MouLastY = MouY) Then
      Begin
        MouKind := mkDouble;
        MouLastT := 0;
      End
      Else MouLastT := KTicks;
      MouLastX := MouX; MouLastY := MouY;
      MouBtn := 1;
      MouUpPending := True;
      MouPoll := True;
    End
    Else If (Fs And 16) <> 0 Then
    Begin
      MouKind := mkRight; MouBtn := 0;
      MouPoll := True;
    End;
  End;
End;

{ file des touches de l'essai /TEST }
Var
  TQ : Array[0..1023] Of LongInt;
  TQS : Array[0..1023] Of LongInt;
  TQHead, TQTail : LongInt;

Procedure TKey(K, Sc : LongInt);
Begin
  TQ[TQTail And 1023] := K; TQS[TQTail And 1023] := Sc;
  Inc(TQTail);
End;

{ evenement suivant : touche, kMouse, ou 0 (sans attente : -1 pour
  redessiner apres Ms millisecondes) }
Function GetEvent(Ms : LongInt) : LongInt;
Var Raw : Array[0..3] Of LongInt; K, T0 : LongInt;
Begin
  GetEvent := 0;
  If TestMode Then
  Begin
    If TQHead < TQTail Then
    Begin
      GetEvent := TQ[TQHead And 1023]; EvScan := TQS[TQHead And 1023]; EvShift := 0;
      Inc(TQHead);
    End
    Else GetEvent := kEsc;
    Exit;
  End;
  T0 := KTicks;
  Repeat
    CheckMode;
    While KKbdRead(LongInt(@Raw), 0) = 1 Do
    Begin
      K := DecodeKey(Raw[0], Raw[1]);
      If K <> 0 Then
      Begin
        GetEvent := K;
        Exit;
      End;
    End;
    If MouPoll Then
    Begin
      GetEvent := kMouse;
      Exit;
    End;
    Dummy := DosSleep(15);
  Until (Ms >= 0) And (KTicks - T0 >= Ms);
End;

Procedure FlushKeys;
Var Raw : Array[0..3] Of LongInt;
Begin
  If TestMode Then Exit;
  While KKbdRead(LongInt(@Raw), 0) = 1 Do ;
End;

{ lettre d'une touche Alt+lettre (disposition du clavier du noyau) }
Function AltLetter(K : LongInt) : Char;
Const
  Row1 : String[10] = 'QWERTYUIOP';
  Row2 : String[9] = 'ASDFGHJKL';
  Row3 : String[7] = 'ZXCVBNM';
Var C, Sc : LongInt;
Begin
  AltLetter := #0;
  If (K < $110) Or (K > $135) Then Exit;
  Sc := K - $100;
  C := 0;
  If Not TestMode Then C := KKbdCtl(8, Sc);
  If (C >= Ord('a')) And (C <= Ord('z')) Then C := C - 32;
  If (C >= Ord('A')) And (C <= Ord('Z')) Then
  Begin
    AltLetter := Chr(C);
    Exit;
  End;
  If (Sc >= 16) And (Sc <= 25) Then AltLetter := Row1[Sc - 15]
  Else If (Sc >= 30) And (Sc <= 38) Then AltLetter := Row2[Sc - 29]
  Else If (Sc >= 44) And (Sc <= 50) Then AltLetter := Row3[Sc - 43];
End;

{ ==================================================================== }
{ Partie 8 - Ecrans : bandeau, menus, patterns, ordres, samples,        }
{            lecture, bibliotheque, aide, boites de dialogue            }
{ ==================================================================== }

Const
  vPat = 0; vOrd = 1; vSmp = 2; vPlay = 3; vLib = 4; vHelp = 5;
  NMenu = 7;
  MenuTitle : Array[0..NMenu - 1] Of String[14] = (
    '~Fichier', '~Jouer', '~Edition', '~Autres', '~Patterns', '~Samples', '~Biblioth'#138'que');
  MenuN : Array[0..NMenu - 1] Of LongInt = (7, 7, 13, 9, 7, 4, 3);
  BodyY = 5;                     { premiere ligne du corps }
  PatTop = 6;                    { premiere ligne de cellules }
  PatRows = 18;                  { lignes de cellules visibles }
  ChW = 14;                      { largeur d'un canal a l'ecran }
  VisChn = 4;                    { canaux visibles }

  MenuItem : Array[0..NMenu - 1, 0..12] Of String[44] = (
    ('~Nouveau morceau|Ctrl+N', '~Charger un module...|F9', '~Enregistrer|Ctrl+S',
     'Enregistrer en .~STM...|', 'Enregistrer en .~MOD...|', '-', '~Quitter|Alt+X',
     '', '', '', '', '', ''),
    ('Jouer le ~morceau|F5', 'Jouer le ~pattern|F6', 'Jouer depuis la ~ligne|F7', '~Arr'#136'ter|F8',
     '-', '~Ecran de lecture|', '~Haute qualit'#130' (interpolation)|H',
     '', '', '', '', '', ''),
    ('Marquer le ~d'#130'but du bloc|Alt+D', 'Marquer la ~fin du bloc|Alt+T',
     'Marquer le ~pattern entier|Alt+L', 'Marquer le ~canal entier|Alt+K',
     'C~opier le bloc|Alt+C', '~Effacer le bloc|Alt+Z',
     'Mettre l''~instrument courant|Alt+N', 'Mettre le ~volume courant|Alt+V',
     'D'#130'~marquer|Alt+U', 'Co~ller (ins'#130'rer)|Alt+I', 'Coller par-dessus (~remplacer)|Alt+O',
     '~Ajouter un demi-ton|Alt+Q', 'Re~tirer un demi-ton|Alt+R'),
    ('~Liste des ordres|F4', '~Nom du morceau...|', '~Tempo et vitesse...|', '~Volume global...|',
     '~S'#130'paration st'#130'r'#130'o...|', '~Fr'#130'quence de sortie|', 'Nombre de ~canaux...|',
     'Con~vertir STM / MOD|', '~A propos...|', '', '', '', ''),
    ('Pattern ~suivant|+', 'Pattern ~pr'#130'c'#130'dent|-', '~Aller au pattern...|', '~Effacer le pattern|',
     '~Copier le pattern vers...|', '~Ins'#130'rer une ligne|Inser', '~Retirer une ligne|Retour',
     '', '', '', '', '', ''),
    ('~Liste des samples|F3', '~Charger un sample...|Ctrl+L', '~Effacer le sample|', '~Ecouter le sample|',
     '', '', '', '', '', '', '', '', ''),
    ('~Ouvrir la biblioth'#138'que|F9', 'Changer d''~unit'#130'...|', '~Exemples (C:\ST)|',
     '', '', '', '', '', '', '', '', '', ''));

  NHelp = 60;
  HelpTxt : Array[1..NHelp] Of String[78] = (
    'Zero Scream Tracker - aide',
    '',
    'Touches g'#130'n'#130'rales',
    '  F1, F10      cette aide                F2  '#130'diteur de patterns',
    '  F3           liste des samples         F4  liste des ordres',
    '  F5           jouer le morceau          F6  jouer le pattern',
    '  F7           jouer depuis la ligne     F8  arr'#136'ter la lecture',
    '  F9           biblioth'#138'que (charger)     Ctrl+S  enregistrer',
    '  Echap ou Alt barre de menus (lettre en surbrillance : ouvrir un menu)',
    '  Alt+F Fichier, Alt+J Jouer, Alt+E Edition, Alt+A Autres, Alt+P Patterns,',
    '  Alt+S Samples, Alt+B Biblioth'#138'que  (ouvrir directement le menu)',
    '  Alt+1 '#133' Alt+8 canal actif ou coup'#130' (Chan.on)      Alt+X quitter',
    '',
    'Editeur de patterns',
    '  Fl'#138'ches, Pg.Pr'#130'c, Pg.Suiv, D'#130'but, Fin   se d'#130'placer',
    '  Tab, Maj+Tab   canal suivant, pr'#130'c'#130'dent',
    '  + et - (pav'#130' num'#130'rique)  pattern suivant, pr'#130'c'#130'dent',
    '  Ctrl+Haut/Bas  octave        Ctrl+Gauche/Droite  sample courant',
    '  Notes (position des touches, colonne note) :',
    '     Z S X D C V G B H N J M , L .   octave courante (C a E de la suivante)',
    '     Q 2 W 3 E R 5 T 6 Y 7 U I 9 O 0 P   octave suivante',
    '  1              coupure de note (^^^)',
    '  Suppr          effacer le champ (note, instrument et volume ; ou effet)',
    '  Inser, Retour arri'#138're  ins'#130'rer ou retirer une ligne du canal',
    '  Instrument, volume : chiffres d'#130'cimaux ; effet : lettre (STM A '#133' J)',
    '  ou chiffre hexad'#130'cimal (MOD 0 '#133' F), param'#138'tre en hexad'#130'cimal',
    '  Entr'#130'e        reprendre l''instrument de la cellule',
    '',
    'Blocs',
    '  Alt+D d'#130'but, Alt+T fin, Alt+L pattern entier, Alt+K canal entier',
    '  Alt+C copier, Alt+Z effacer, Alt+I coller, Alt+O coller par-dessus',
    '  Alt+Q / Alt+R  monter / descendre d''un demi-ton, Alt+U d'#130'marquer',
    '  Alt+N / Alt+V  mettre l''instrument / le volume courant',
    '',
    'Effets .STM (Scream Tracker 2)',
    '  A vitesse/tempo (chiffre haut : tics par ligne)  B saut '#133' l''ordre',
    '  C coupure de pattern  D glissement de volume  E/F glissement bas/haut',
    '  G porte de ton  H vibrato  I tremor  J arp'#138'ge',
    'Effets .MOD (ProTracker)',
    '  0 arp'#138'ge  1/2 glissement haut/bas  3 porte de ton  4 vibrato',
    '  5 porte + volume  6 vibrato + volume  7 tr'#130'molo  9 d'#130'calage',
    '  A volume  B saut  C volume  D coupure  F vitesse (< 32) ou BPM',
    '  E1/E2 glissements fins  E4/E7 formes d''onde  E5 finetune  E6 boucle',
    '  E9 red'#130'clenchement  EA/EB volume fin  EC coupure  ED retard  EE pause',
    '',
    'Ecrans',
    '  Ordres : chiffres (num'#130'ro de pattern), Inser, Suppr, Entr'#130'e (pattern),',
    '           R (reprise), F7 jouer depuis l''ordre',
    '  Samples : Entr'#130'e modifie le champ, Ctrl+L charge un .WAV, .SMP ou brut,',
    '            Suppr efface, les touches de notes font entendre le sample',
    '  Lecture : H haute qualit'#130', Echap revient au menu (la musique continue)',
    '  Biblioth'#138'que : Entr'#130'e charge, Retour arri'#138're remonte, A: '#133' Z: unit'#130's',
    '',
    'Ligne de commande',
    '  ST [fichier]   ST /PLAY fichier   ST /WAV fichier sortie.WAV',
    '  ST /TEST (essais sur COM1)   ST /? (aide)',
    '',
    'Zero Scream Tracker est une r'#130'alisation d''OS2-Zero '#133' la fa'#135'on de',
    'Scream Tracker 2.2 : lecteur et '#130'diteur .STM et .MOD en mode texte.',
    '');

Var
  View, PrevView : LongInt;
  QuitReq : Boolean;
  StatusMsg : String;
  EdPat, EdRow, EdChn, EdCol, EdOrd, ChnOfs, Octave, CurIns, CurVol, Skip : LongInt;
  MenuOpen, MenuSel : LongInt;
  MenuBar : Boolean;
  MarkOn : Boolean;
  MB_R, MB_C, ME_R, ME_C : LongInt;
  Clip : Array[0..NRows - 1, 0..MaxChn - 1] Of TCell;
  ClipW, ClipH : LongInt;
  OrdPos, OrdDigit : LongInt;
  SmpSel, SmpTop, SmpFld : LongInt;
  HelpTop : LongInt;
  { bibliotheque }
  LibN, LibSel, LibTop, LibMode : LongInt;      { LibMode 0 modules, 1 samples }
  LibName : Array[0..499] Of String[40];
  LibTitle : Array[0..499] Of String[20];
  LibSize : Array[0..499] Of LongInt;
  LibKind : Array[0..499] Of Byte;               { 0 fichier, 1 repertoire, 2 unite }
  LibDir : String;
  LibPick : String;
  SnI : LongInt;

{ --- dessin --- }

Function SongFmt : String;
Begin
  If SongType = stSTM Then SongFmt := 'STM' Else SongFmt := 'MOD';
End;

Procedure DrawBanner;
Var S : String; C, X : LongInt;
Begin
  Fill(0, 0, ScrW - 1, 3, 32, aBanner);
  PutS(1, 0, ProgName + ' ' + Version, aBanner);
  S := BaseName(SongFile);
  If S = '' Then S := 'SANSNOM.' + SongFmt;
  If Modified Then S := S + ' *';
  S := S + ' (' + SongFmt + ', ' + IStr(NChn) + ' canaux)';
  PutS(30, 0, S, aBanHi);
  PutS(ScrW - 10, 0, 'OS2-Zero', aBanDim);
  For X := 0 To ScrW - 1 Do PutC(X, 0, Scr[X] And 255, (Scr[X] Shr 8) Or 0);
  PutS(1, 1, 'Octave  : ' + IStr(Octave), aBanner);
  PutS(16, 1, 'Sample : ' + IStr2(CurIns) + ' ' + PadR(Smp[CurIns].Name, 22), aBanner);
  If CurVol = NoVol Then S := '..' Else S := IStr2(CurVol);
  PutS(1, 2, 'Volume  : ' + S, aBanner);
  If SongType = stSTM Then S := 'A' + Hex2(InitST2) + ' (' + IStr2(InitST2 Shr 4) + ')'
  Else S := IStr2(InitSpeed) + ' / ' + IStr(InitTempo) + ' BPM';
  PutS(16, 2, 'Tempo  : ' + S, aBanner);
  PutS(1, 3, 'Morceau : ' + SongName, aBanner);
  PutS(52, 1, 'Pattern : ' + IStr2(EdPat) + '   Ordre : ' + IStr2(EdOrd), aBanner);
  PutS(52, 2, 'Canal   : ' + IStr(EdChn + 1) + '   GVolume : ' + IStr2(GVolume), aBanner);
  PutS(52, 3, 'Chan.on :', aBanner);
  For C := 0 To NChn - 1 Do
    If Muted[C] Then PutC(62 + C * 2, 3, Ord('-'), aBanDim)
    Else PutC(62 + C * 2, 3, 49 + C, aBanHi);
End;

Procedure DrawMenuBar;
Var I, X : LongInt;
Begin
  Fill(0, 4, ScrW - 1, 4, 32, aMenu);
  X := 1;
  For I := 0 To NMenu - 1 Do
  Begin
    If (MenuOpen = I) Or (MenuBar And (MenuSel = I) And (MenuOpen < 0)) Then
    Begin
      PutC(X, 4, 32, aMenuSel);
      X := X + 1 + PutHi(X + 1, 4, MenuTitle[I], aMenuSel, aMenuSelHi);
      PutC(X, 4, 32, aMenuSel);
      Inc(X);
    End
    Else
    Begin
      X := X + 1 + PutHi(X + 1, 4, MenuTitle[I], aMenu, aMenuHi);
      Inc(X);
    End;
  End;
  PutS(ScrW - 10, 4, 'F10=AIDE', aMenuHi);
End;

Function MenuX(M : LongInt) : LongInt;
Var I, X : LongInt;
Begin
  X := 1;
  For I := 0 To M - 1 Do X := X + HiLen(MenuTitle[I]) + 2;
  MenuX := X;
End;

Function MenuW(M : LongInt) : LongInt;
Var I, W, P : LongInt;
Begin
  W := 10;
  For I := 0 To MenuN[M] - 1 Do
  Begin
    P := Pos('|', MenuItem[M, I]);
    If P = 0 Then P := Length(MenuItem[M, I]) + 1;
    W := MaxL(W, HiLen(Copy(MenuItem[M, I], 1, P - 1)) + Length(MenuItem[M, I]) - P + 4);
  End;
  MenuW := W + 2;
End;

Procedure DrawMenu;
Var X, W, I, P, A, AH : LongInt; S, K : String;
Begin
  If MenuOpen < 0 Then Exit;
  X := MenuX(MenuOpen); W := MenuW(MenuOpen);
  If X + W + 2 > ScrW - 1 Then X := ScrW - W - 3;
  Fill(X, 5, X + W + 1, 6 + MenuN[MenuOpen], 32, aMenu);
  Box(X, 5, X + W + 1, 6 + MenuN[MenuOpen], aMenu, False);
  Shadow(X, 5, X + W + 1, 6 + MenuN[MenuOpen]);
  For I := 0 To MenuN[MenuOpen] - 1 Do
  Begin
    S := MenuItem[MenuOpen, I];
    If S = '-' Then
    Begin
      PutC(X, 6 + I, 195, aMenu);
      Fill(X + 1, 6 + I, X + W, 6 + I, 196, aMenu);
      PutC(X + W + 1, 6 + I, 180, aMenu);
      Continue;
    End;
    P := Pos('|', S);
    K := Copy(S, P + 1, 40); S := Copy(S, 1, P - 1);
    If (MenuOpen = 1) And (I = 6) Then
    Begin
      If HQ <> 0 Then S := S + ' '#251;
    End;
    If I = MenuSel Then
    Begin
      A := aMenuSel; AH := aMenuSelHi;
    End
    Else
    Begin
      A := aMenu; AH := aMenuHi;
    End;
    Fill(X + 1, 6 + I, X + W, 6 + I, 32, A);
    Dummy := PutHi(X + 2, 6 + I, S, A, AH);
    PutS(X + W - Length(K), 6 + I, K, A);
  End;
End;

Function CellStr(Var Ce : TCell) : String;
Var S : String;
Begin
  S := NoteName(Ce.Note) + ' ';
  If Ce.Ins = 0 Then S := S + '..' Else S := S + IStr2(Ce.Ins);
  S := S + ' ';
  If Ce.Vol = NoVol Then S := S + '..' Else S := S + IStr2(Ce.Vol);
  S := S + ' ';
  If SongType = stSTM Then
  Begin
    If Ce.Eff = 0 Then S := S + '.' Else S := S + Chr(64 + Ce.Eff);
  End
  Else If (Ce.Eff = 0) And (Ce.Par = 0) Then S := S + '.'
  Else S := S + HexD[Ce.Eff And 15];
  CellStr := S + Hex2(Ce.Par);
End;

Function InMark(R, C : LongInt) : Boolean;
Begin
  InMark := MarkOn And (R >= MinL(MB_R, ME_R)) And (R <= MaxL(MB_R, ME_R)) And
            (C >= MinL(MB_C, ME_C)) And (C <= MaxL(MB_C, ME_C));
End;

Const
  ColX : Array[0..7] Of LongInt = (0, 4, 5, 7, 8, 10, 11, 12);

{ premiere ligne visible du pattern (le curseur reste au milieu sauf
  au debut et a la fin) }
Function PatTopRow : LongInt;
Var T : LongInt;
Begin
  T := EdRow - PatRows Div 2;
  If T > NRows - PatRows Then T := NRows - PatRows;
  If T < 0 Then T := 0;
  PatTopRow := T;
End;

Function OrdTopRow : LongInt;
Var T : LongInt;
Begin
  T := EdOrd - 8;
  If T > SongLen + 1 - 16 Then T := SongLen + 1 - 16;
  If T < 0 Then T := 0;
  OrdTopRow := T;
End;

Procedure DrawPattern;
Var I, R, C, X, Y, A, PR, PlayRow, PlayPat, Top, K, O : LongInt; S : String;
Begin
  Fill(0, BodyY, ScrW - 1, 23, 32, aPat);
  { en-tete des canaux }
  Fill(0, BodyY, 57, BodyY, 32, aPatHead);
  PutS(0, BodyY, IStr2(EdPat), aPatHead);
  For I := 0 To VisChn - 1 Do
  Begin
    C := ChnOfs + I;
    If C >= NChn Then Break;
    S := 'Canal ' + IStr(C + 1);
    If Muted[C] Then S := S + ' (coup'#130')';
    PutS(3 + I * ChW, BodyY, S, aPatHead);
  End;
  PlayRow := -1; PlayPat := -1;
  If (PlayMode = 1) Or (PlayMode = 2) Then
    If SnI >= 0 Then
    Begin
      PlayRow := SnRow[SnI]; PlayPat := SnPat[SnI];
    End;
  Top := PatTopRow;
  For Y := 0 To PatRows - 1 Do
  Begin
    R := Top + Y;
    If (R < 0) Or (R >= NRows) Then Continue;
    If R Mod 16 = 0 Then A := aRowNo4 Else If R Mod 4 = 0 Then A := aPatHi Else A := aRowNo;
    PutS(0, PatTop + Y, IStr2(R), A);
    If (R = PlayRow) And (PlayPat = EdPat) Then PutC(2, PatTop + Y, 16, aRowNo4);
    For I := 0 To VisChn - 1 Do
    Begin
      C := ChnOfs + I;
      X := 2 + I * ChW;
      PutC(X, PatTop + Y, 179, aPatDim);
      If C >= NChn Then Continue;
      S := CellStr(Pat[EdPat][R, C]);
      If InMark(R, C) Then A := aMark
      Else If (R = PlayRow) And (PlayPat = EdPat) Then A := aPlayRow
      Else If R Mod 4 = 0 Then A := aPatHi
      Else A := aPat;
      PutS(X + 1, PatTop + Y, S, A);
      If (R = EdRow) And (C = EdChn) Then
      Begin
        If EdCol = 0 Then
        Begin
          SetAttr(X + 1, PatTop + Y, X + 3, PatTop + Y, aCursor);
          SetCursor(X + 1, PatTop + Y);
        End
        Else
        Begin
          SetAttr(X + 1 + ColX[EdCol], PatTop + Y, X + 1 + ColX[EdCol], PatTop + Y, aCursor);
          SetCursor(X + 1 + ColX[EdCol], PatTop + Y);
        End;
      End;
    End;
    PutC(2 + VisChn * ChW, PatTop + Y, 179, aPatDim);
  End;
  If (MenuOpen >= 0) Or MenuBar Then HideCursor;
  { liste des ordres a droite }
  Fill(59, BodyY, ScrW - 1, 23, 32, aSide);
  PutS(60, BodyY, 'Ordres (' + IStr(SongLen) + ')', aSideHi);
  O := -1;
  If (PlayMode = 1) And (SnI >= 0) Then O := SnOrd[SnI];
  For Y := 0 To 15 Do
  Begin
    K := OrdTopRow + Y;
    If (K < 0) Or (K > SongLen) Then Continue;
    If K = SongLen Then S := IStr2(K) + ' : fin'
    Else S := IStr2(K) + ' : ' + IStr2(Orders[K]);
    A := aSide;
    If K = EdOrd Then A := aSideHi;
    If K = O Then PutC(60, PatTop + Y, 16, aSideHi);
    PutS(62, PatTop + Y, S, A);
  End;
  PutS(60, 22, 'Saut : ' + IStr(Skip), aSide);
End;

Procedure DrawOrders;
Var I, X, Y, A, O : LongInt; S : String;
Begin
  Fill(0, BodyY, ScrW - 1, 23, 32, aList);
  PutS(2, BodyY, 'Liste des ordres - longueur : ' + IStr(SongLen) + '   reprise : ' + IStr2(Restart), aListHi);
  O := -1;
  If (PlayMode = 1) And (SnI >= 0) Then O := SnOrd[SnI];
  For I := 0 To MaxOrd - 1 Do
  Begin
    X := 2 + (I Mod 16) * 4 + (I Mod 16) Div 4; Y := BodyY + 2 + (I Div 16) * 2;
    PutS(X, Y - 1 + 1, '', aList);
    If I < SongLen Then S := IStr2(Orders[I]) Else If I = SongLen Then S := '--' Else S := '  ';
    A := aList;
    If I = O Then A := aListHi;
    If I = OrdPos Then A := aListSel;
    PutS(X, Y, S, A);
    If (I Mod 16 = 0) Then PutS(X - 2, Y, '', aList);
  End;
  For I := 0 To 7 Do PutS(72, BodyY + 2 + I * 2, IStr(I * 16), aListHi);
  PutS(2, 22, 'Chiffres : pattern   Inser/Suppr   Entr'#130'e : '#130'diter   R : reprise   F7 : jouer', aList);
  X := 2 + (OrdPos Mod 16) * 4 + (OrdPos Mod 16) Div 4;
  SetCursor(X + OrdDigit, BodyY + 2 + (OrdPos Div 16) * 2);
End;

Procedure DrawSamples;
Var I, Y, A, K, LE : LongInt; S : String;
Begin
  Fill(0, BodyY, ScrW - 1, 23, 32, aList);
  PutS(1, BodyY, 'N'#248' Nom                     Long.  Boucle    Fin  Vol  C2SPD Fine', aListHi);
  If SmpSel < SmpTop Then SmpTop := SmpSel;
  If SmpSel >= SmpTop + 17 Then SmpTop := SmpSel - 16;
  For Y := 0 To 16 Do
  Begin
    I := SmpTop + Y + 1;
    If I > MaxSmp Then Break;
    With Smp[I] Do
    Begin
      If LoopLen > 2 Then LE := LoopStart + LoopLen Else LE := 0;
      S := IStr2(I) + ' ' + PadR(Name, 22) + ' ' + IStrW(Len, 6) + ' ' + IStrW(LoopStart, 6) + ' ' +
           IStrW(LE, 6) + ' ' + IStrW(Vol, 4) + ' ' + IStrW(C2Spd, 6) + ' ' + IStrW(Fine, 4);
    End;
    A := aList;
    If I = CurIns Then A := aListHi;
    PutS(1, BodyY + 1 + Y, S, A);
    If I - 1 = SmpSel Then
    Begin
      SetAttr(1, BodyY + 1 + Y, 78, BodyY + 1 + Y, aListSel);
      Case SmpFld Of
        0 : K := 4;
        1 : K := 26;
        2 : K := 33;
        3 : K := 40;
        4 : K := 47;
        5 : K := 52;
      Else
        K := 59;
      End;
      SetCursor(K, BodyY + 1 + Y);
    End;
  End;
  PutS(1, 23, 'Entr'#130'e : modifier  Ctrl+L : charger  Suppr : effacer  notes : '#130'couter', aList);
End;

Procedure DrawPlayScreen;
Var C, I, V, X, Y, A, S, Sm, Col : LongInt; Used : Array[0..MaxSmp] Of Boolean; T : String;
Begin
  Fill(0, BodyY, ScrW - 1, 23, 32, aPat);
  If PlayMode = 2 Then T := 'Lecture du pattern.' Else If PlayMode = 1 Then T := 'Lecture du morceau.'
  Else T := 'Lecture arr'#136't'#130'e.';
  If PlayMode <> 0 Then T := T + ' Vous pouvez arr'#136'ter la lecture avec F8.'
  Else T := T + ' F5 : jouer le morceau, F6 : jouer le pattern.';
  PutS(2, BodyY + 1, T, aPatHi);
  PutS(2, BodyY + 2, 'Echap : retour au menu principal (la musique continue).', aPat);
  If HQ <> 0 Then T := 'actif' Else T := 'inactif';
  PutS(2, BodyY + 3, 'Appuyez sur H pour le mode haute qualit'#130' (interpolation) : ' + T, aPat);
  If NoCard <> 0 Then PutS(2, BodyY + 4, 'Aucune carte son : lecture muette (la position suit l''horloge).', aRowNo4);
  For I := 0 To MaxSmp Do Used[I] := False;
  PutS(2, BodyY + 6, 'Canal  Vum'#138'tre                    Sample', aRowNo);
  For C := 0 To NChn - 1 Do
  Begin
    Y := BodyY + 7 + C;
    V := 0; Sm := 0; S := 0;
    If SnI >= 0 Then
    Begin
      V := SnVu[SnI, C]; Sm := SnSmp[SnI, C]; S := SnNote[SnI, C];
    End;
    If Muted[C] Then V := 0;
    If (Sm > 0) And (V > 0) Then Used[Sm] := True;
    PutS(2, Y, IStrW(C + 1, 3), aPatHi);
    For I := 0 To 23 Do
    Begin
      If I < 14 Then A := $0A Else If I < 20 Then A := $0E Else A := $0C;
      If I * 64 Div 24 < V Then PutC(8 + I, Y, 254, A) Else PutC(8 + I, Y, 250, aPatDim);
    End;
    If Muted[C] Then PutS(34, Y, '(coup'#130')', aPatDim)
    Else If (Sm > 0) And (V > 0) Then PutS(34, Y, IStr2(Sm) + ' ' + NoteName(S), aPat);
  End;
  PutS(45, BodyY + 6, 'Samples jou'#130's', aRowNo);
  For I := 1 To MaxSmp Do
  Begin
    Col := (I - 1) Div 11; Y := BodyY + 7 + (I - 1) Mod 11; X := 45 + Col * 12;
    If Used[I] Then A := $0E Else If Smp[I].Len > 0 Then A := aPat Else A := aPatDim;
    If Used[I] Then PutC(X - 1, Y, 16, $0E);
    PutS(X, Y, IStr2(I) + ' ' + Copy(Smp[I].Name, 1, 8), A);
  End;
  HideCursor;
End;

Procedure DrawLibrary;
Var I, Y, A : LongInt; S : String;
Begin
  Fill(0, BodyY, ScrW - 1, 23, 32, aList);
  If LibMode = 0 Then S := 'Biblioth'#138'que - modules (.STM, .MOD) : ' Else S := 'Charger un sample (.WAV, .SMP, brut) : ';
  PutS(1, BodyY, S + LibDir, aListHi);
  PutS(1, BodyY + 1, 'Nom                                    Taille  Titre', aListHi);
  If LibSel < LibTop Then LibTop := LibSel;
  If LibSel >= LibTop + 16 Then LibTop := LibSel - 15;
  For Y := 0 To 15 Do
  Begin
    I := LibTop + Y;
    If I >= LibN Then Break;
    Case LibKind[I] Of
      1 : S := PadR('[' + LibName[I] + ']', 38) + '   <REP>';
      2 : S := PadR('[-' + LibName[I] + '-]', 38) + ' <UNITE>';
    Else
      S := PadR(LibName[I], 38) + IStrW(LibSize[I], 8) + '  ' + LibTitle[I];
    End;
    A := aList;
    If LibKind[I] <> 0 Then A := aListHi;
    If I = LibSel Then A := aListSel;
    PutS(1, BodyY + 2 + Y, PadR(S, 78), A);
  End;
  PutS(1, 23, 'Entr'#130'e : charger   Retour arri'#138're : r'#130'pertoire parent   Echap : retour', aList);
  HideCursor;
End;

Procedure DrawHelp;
Var I : LongInt;
Begin
  Fill(0, BodyY, ScrW - 1, 23, 32, aList);
  For I := 0 To 18 Do
    If HelpTop + I + 1 <= NHelp Then
    Begin
      If (I + HelpTop = 0) Then PutS(1, BodyY + I, HelpTxt[HelpTop + I + 1], aListHi)
      Else PutS(1, BodyY + I, HelpTxt[HelpTop + I + 1], aList);
    End;
  HideCursor;
End;

Procedure DrawStatus;
Var S : String; P : LongInt;
Begin
  Fill(0, 24, ScrW - 1, 24, 32, aStatus);
  If ((PlayMode = 1) Or (PlayMode = 2)) And (SnI >= 0) Then
  Begin
    P := 0;
    If SongLen > 0 Then P := (SnOrd[SnI] * 64 + SnRow[SnI]) * 100 Div (SongLen * 64);
    If PlayMode = 2 Then P := SnRow[SnI] * 100 Div 64;
    S := 'Lecture : Boucle : ' + IStr2(SnLoop[SnI]) + '. Ordre : ' + IStr2(SnOrd[SnI]) + '. Pattern : ' +
         IStr2(SnPat[SnI]) + '. Ligne : ' + IStr2(SnRow[SnI]) + '. Jou'#130' : ' + IStr(P) + ' %';
  End
  Else If PlayMode = 3 Then S := 'Notes au clavier.'
  Else S := 'Arr'#136't'#130'.';
  PutS(1, 24, S, aStatus);
  If StatusMsg <> '' Then S := StatusMsg Else S := 'OK';
  If Length(S) > 79 - 66 Then
  Begin
    Fill(0, 24, ScrW - 1, 24, 32, aStatus);
    PutS(1, 24, Copy(S, 1, 78), aStatHi);
  End
  Else PutS(ScrW - 1 - Length(S), 24, S, aStatHi);
End;

Procedure DrawAll;
Begin
  SnI := CurSnap;
  If (PlayMode = 0) Then SnI := -1;
  CurOn := False;
  DrawBanner;
  DrawMenuBar;
  Case View Of
    vPat : DrawPattern;
    vOrd : DrawOrders;
    vSmp : DrawSamples;
    vPlay : DrawPlayScreen;
    vLib : DrawLibrary;
    vHelp : DrawHelp;
  End;
  DrawStatus;
  DrawMenu;
  If (MenuOpen >= 0) Or MenuBar Then HideCursor;
End;

{ --- boites de dialogue (le son et l'ecran continuent dessous) --- }

Procedure DlgFrame(W, H : LongInt; Title : String; Var X, Y : LongInt);
Begin
  X := (ScrW - W) Div 2; Y := (ScrH - H) Div 2;
  Fill(X, Y, X + W - 1, Y + H - 1, 32, aDlg);
  Box(X, Y, X + W - 1, Y + H - 1, aDlg, True);
  Shadow(X, Y, X + W - 1, Y + H - 1);
  If Title <> '' Then CenterS(X, X + W - 1, Y, ' ' + Title + ' ', aDlgHi);
End;

Procedure MsgBox(Title, L1, L2 : String);
Var X, Y, W, K : LongInt;
Begin
  If TestMode Then
  Begin
    ComOut('ST /TEST : message : ' + L1 + ' ' + L2);
    Exit;
  End;
  W := MaxL(MaxL(Length(L1), Length(L2)) + 6, 30);
  If W > 78 Then W := 78;
  Repeat
    DrawAll;
    DlgFrame(W, 7, Title, X, Y);
    PutS(X + 3, Y + 2, Copy(L1, 1, W - 4), aDlg);
    PutS(X + 3, Y + 3, Copy(L2, 1, W - 4), aDlg);
    CenterS(X, X + W - 1, Y + 5, '  OK  ', aBtn);
    HideCursor;
    Flush;
    K := GetEvent(100);
    If (K = kMouse) And (MouKind <> mkDown) Then K := 0;
  Until (K = kEnter) Or (K = kEsc) Or (K = 32) Or (K = kMouse);
End;

Function AskYN(Title, L1 : String) : Boolean;
Var X, Y, W, K : LongInt;
Begin
  AskYN := False;
  If TestMode Then
  Begin
    AskYN := True;
    Exit;
  End;
  W := MaxL(Length(L1) + 6, 34);
  If W > 78 Then W := 78;
  Repeat
    DrawAll;
    DlgFrame(W, 7, Title, X, Y);
    PutS(X + 3, Y + 2, Copy(L1, 1, W - 4), aDlg);
    CenterS(X, X + W - 1, Y + 4, ' O = Oui    N = Non ', aBtn);
    HideCursor;
    Flush;
    K := GetEvent(100);
    If (K = Ord('o')) Or (K = Ord('O')) Or (K = Ord('y')) Or (K = Ord('Y')) Or (K = kEnter) Then
    Begin
      AskYN := True;
      Exit;
    End;
  Until (K = Ord('n')) Or (K = Ord('N')) Or (K = kEsc);
End;

Var
  InputOk : Boolean;

{ ligne de saisie ; InputOk : False si Echap }
Function InputBox(Title, Prompt, Def : String; MaxLen : LongInt) : String;
Var X, Y, W, K, P : LongInt; S : String; First : Boolean;
Begin
  InputOk := False;
  InputBox := Def;
  If TestMode Then
  Begin
    InputOk := True;
    Exit;
  End;
  S := Def; P := Length(S); First := True;
  W := MaxL(MaxLen + 6, Length(Prompt) + 6);
  If W < 40 Then W := 40;
  If W > 78 Then W := 78;
  Repeat
    DrawAll;
    DlgFrame(W, 7, Title, X, Y);
    PutS(X + 3, Y + 2, Prompt, aDlg);
    Fill(X + 3, Y + 4, X + W - 4, Y + 4, 32, aDlgIn);
    PutS(X + 3, Y + 4, Copy(S, MaxL(1, Length(S) - (W - 8)), W - 7), aDlgIn);
    SetCursor(X + 3 + MinL(P, W - 7), Y + 4);
    Flush;
    K := GetEvent(100);
    Case K Of
      kEnter : Begin
                 InputOk := True;
                 InputBox := S;
                 Exit;
               End;
      kEsc : Exit;
      kBack : If P > 0 Then
              Begin
                Delete(S, P, 1); Dec(P);
              End;
      kDel : If P < Length(S) Then Delete(S, P + 1, 1);
      kLeft : If P > 0 Then Dec(P);
      kRight : If P < Length(S) Then Inc(P);
      kHome : P := 0;
      kEnd : P := Length(S);
    Else
      If (K >= 32) And (K < 256) And (Length(S) < MaxLen) Then
      Begin
        If First Then
        Begin
          S := ''; P := 0;
        End;
        Insert(Chr(K), S, P + 1);
        Inc(P);
      End;
    End;
    If K <> 0 Then First := False;
  Until False;
End;

Function InputNum(Title, Prompt : String; Def, Lo, Hi : LongInt; Var V : LongInt) : Boolean;
Var S : String; E : Integer; N : LongInt;
Begin
  InputNum := False;
  S := InputBox(Title, Prompt + ' (' + IStr(Lo) + ' ' + #133 + ' ' + IStr(Hi) + ')', IStr(Def), 8);
  If Not InputOk Then Exit;
  Val(TrimS(S), N, E);
  If (E <> 0) Or (N < Lo) Or (N > Hi) Then
  Begin
    StatusMsg := 'Valeur refus'#130'e : ' + S;
    Exit;
  End;
  V := N;
  InputNum := True;
End;

{ ==================================================================== }
{ Partie 9 - Commandes                                                   }
{ ==================================================================== }

Procedure SetStatus(S : String);
Begin
  StatusMsg := S;
End;

Procedure ClampEditor;
Begin
  If EdPat < 0 Then EdPat := 0;
  If EdPat >= MaxPat Then EdPat := MaxPat - 1;
  If EdRow < 0 Then EdRow := 0;
  If EdRow >= NRows Then EdRow := NRows - 1;
  If EdChn >= NChn Then EdChn := NChn - 1;
  If EdChn < 0 Then EdChn := 0;
  If EdChn < ChnOfs Then ChnOfs := EdChn;
  If EdChn >= ChnOfs + VisChn Then ChnOfs := EdChn - VisChn + 1;
  If ChnOfs > MaxL(0, NChn - VisChn) Then ChnOfs := MaxL(0, NChn - VisChn);
  If EdOrd < 0 Then EdOrd := 0;
  If EdOrd >= SongLen Then EdOrd := MaxL(0, SongLen - 1);
  If CurIns < 1 Then CurIns := 1;
  If CurIns > MaxSmp Then CurIns := MaxSmp;
  If Octave < 0 Then Octave := 0;
  If Octave > 6 Then Octave := 6;
End;

Procedure PlaySong(O, R : LongInt);
Begin
  If ThreadOn = 0 Then Exit;
  SendReq(rqPlaySong, O, R, 0);
End;

Procedure PlayPattern(P, R : LongInt);
Begin
  If ThreadOn = 0 Then Exit;
  SendReq(rqPlayPat, P, R, 0);
End;

Procedure PlayNote(C, N, I : LongInt);
Begin
  If (ThreadOn = 0) Or (N < 1) Or (N > 96) Then Exit;
  SendReq(rqJam, C, N, I);
End;

Procedure AfterLoad(E : String);
Var I : LongInt;
Begin
  EdPat := Orders[0]; EdRow := 0; EdChn := 0; EdCol := 0; EdOrd := 0; ChnOfs := 0;
  MarkOn := False; OrdPos := 0; SmpSel := 0; SmpTop := 0;
  For I := 0 To MaxChn - 1 Do Muted[I] := False;
  CurIns := 1;
  For I := MaxSmp DownTo 1 Do If Smp[I].Len > 0 Then CurIns := I;
  If E <> '' Then SetStatus(E)
  Else If LoadMsg <> '' Then SetStatus(LoadMsg)
  Else SetStatus('Charg'#130' : ' + BaseName(SongFile));
End;

Function OpenModule(Name : String) : Boolean;
Var E : String;
Begin
  StopPlay;
  E := LoadModule(Name);
  OpenModule := E = '';
  AfterLoad(E);
  If E <> '' Then MsgBox('Erreur', E, '');
End;

Function ConfirmLoss : Boolean;
Begin
  ConfirmLoss := True;
  If Modified Then ConfirmLoss := AskYN('Morceau modifi'#130, 'Abandonner les modifications ?');
End;

Procedure DoSave(Name : String; AsStm : Boolean);
Var E : String;
Begin
  If Name = '' Then Exit;
  If ExtOf(Name) = '' Then
  Begin
    If AsStm Then Name := Name + '.STM' Else Name := Name + '.MOD';
  End;
  If AsStm Then E := SaveSTM(Name) Else E := SaveMOD(Name);
  If E <> '' Then
  Begin
    MsgBox('Erreur', E, '');
    Exit;
  End;
  SongFile := Name;
  If ((SongType = stSTM) = AsStm) Then Modified := False;
  If ConvLost > 0 Then SetStatus('Enregistr'#130' : ' + BaseName(Name) + ' (' + IStr(ConvLost) + ' effet(s) sans '#130'quivalent perdu(s))')
  Else SetStatus('Enregistr'#130' : ' + BaseName(Name));
End;

Function NameWithExt(E : String) : String;
Var S : String; I : LongInt;
Begin
  S := SongFile;
  If S = '' Then S := 'SANSNOM.' + E
  Else
  Begin
    I := Length(S);
    While (I > 0) And (S[I] <> '.') And (S[I] <> '\') Do Dec(I);
    If (I > 0) And (S[I] = '.') Then S := Copy(S, 1, I) + E Else S := S + '.' + E;
  End;
  NameWithExt := S;
End;

Procedure SaveAs(AsStm : Boolean);
Var S, E : String;
Begin
  If AsStm Then E := 'STM' Else E := 'MOD';
  S := InputBox('Enregistrer en .' + E, 'Nom du fichier :', NameWithExt(E), 70);
  If Not InputOk Then Exit;
  S := TrimS(S);
  If FileExists(S) And Not TestMode Then
    If Not AskYN('Enregistrer', 'Remplacer ' + BaseName(S) + ' ?') Then Exit;
  DoSave(S, AsStm);
End;

Procedure SaveCurrent;
Begin
  If SongFile = '' Then SaveAs(SongType = stSTM)
  Else DoSave(SongFile, ExtOf(SongFile) = 'STM');
End;

{ --- bibliotheque --- }

Function ReadTitle(N : String) : String;
Var F : File; B : Array[0..19] Of Char; G, I : LongInt; S : String;
Begin
  ReadTitle := '';
  Assign(F, N);
  FileMode := 0;
  Reset(F, 1);
  If IOResult <> 0 Then Exit;
  G := 0;
  BlockRead(F, B, 20, G);
  If IOResult <> 0 Then G := 0;
  Close(F);
  S := '';
  For I := 0 To G - 1 Do
  Begin
    If B[I] = #0 Then Break;
    If (B[I] >= ' ') And (B[I] <= '~') Then S := S + B[I] Else S := S + ' ';
  End;
  ReadTitle := TrimS(S);
End;

Function LibWanted(N : String) : Boolean;
Var E : String;
Begin
  E := ExtOf(N);
  If LibMode = 0 Then LibWanted := (E = 'MOD') Or (E = 'STM') Or (E = 'NST')
  Else LibWanted := (E = 'WAV') Or (E = 'SMP') Or (E = 'RAW') Or (E = 'SAM') Or (E = 'PCM') Or (E = '8SV');
End;

Procedure LibScan;
Var SR : SearchRec; I, J, D, Cur, Map : LongInt; T : String; TB : Byte; TS : LongInt; TT : String[20];
Begin
  LibN := 0;
  If (Length(LibDir) > 0) And (LibDir[Length(LibDir)] <> '\') Then LibDir := LibDir + '\';
  If Length(LibDir) > 3 Then
  Begin
    LibName[0] := '..'; LibKind[0] := 1; LibSize[0] := 0; LibTitle[0] := '';
    LibN := 1;
  End;
  FindFirst(LibDir + '*.*', AnyFile, SR);
  While (DosError = 0) And (LibN < 470) Do
  Begin
    If (SR.Name <> '.') And (SR.Name <> '..') Then
    Begin
      If (SR.Attr And Directory) <> 0 Then
      Begin
        LibName[LibN] := SR.Name; LibKind[LibN] := 1; LibSize[LibN] := 0; LibTitle[LibN] := '';
        Inc(LibN);
      End
      Else If LibWanted(SR.Name) Then
      Begin
        LibName[LibN] := SR.Name; LibKind[LibN] := 0; LibSize[LibN] := SR.Size;
        If LibMode = 0 Then LibTitle[LibN] := ReadTitle(LibDir + SR.Name) Else LibTitle[LibN] := '';
        Inc(LibN);
      End;
    End;
    FindNext(SR);
  End;
  FindClose(SR);
  { tri : repertoires puis fichiers, par nom }
  For I := 1 To LibN - 1 Do
    For J := I - 1 DownTo 0 Do
    Begin
      If LibName[J] = '..' Then Break;
      If (LibKind[J] > LibKind[J + 1]) Or ((LibKind[J] = LibKind[J + 1]) And (UpStr(LibName[J]) <= UpStr(LibName[J + 1]))) Then Break;
      T := LibName[J]; LibName[J] := LibName[J + 1]; LibName[J + 1] := T;
      TB := LibKind[J]; LibKind[J] := LibKind[J + 1]; LibKind[J + 1] := TB;
      TS := LibSize[J]; LibSize[J] := LibSize[J + 1]; LibSize[J + 1] := TS;
      TT := LibTitle[J]; LibTitle[J] := LibTitle[J + 1]; LibTitle[J + 1] := TT;
    End;
  { unites }
  Cur := 0; Map := 0;
  If DosQueryCurrentDisk(LongInt(@Cur), LongInt(@Map)) <> 0 Then Map := 4;
  For D := 0 To 25 Do
    If (D <> 1) And (((Map Shr D) And 1) <> 0) Then
    Begin
      LibName[LibN] := Chr(65 + D) + ':'; LibKind[LibN] := 2; LibSize[LibN] := 0; LibTitle[LibN] := '';
      Inc(LibN);
      If LibN >= 500 Then Break;
    End;
  If LibSel >= LibN Then LibSel := MaxL(0, LibN - 1);
End;

Procedure OpenLibrary(Mode : LongInt);
Var S : String;
Begin
  LibMode := Mode;
  GetDir(0, S);
  If IOResult <> 0 Then S := 'C:\';
  LibDir := S;
  LibSel := 0; LibTop := 0;
  LibScan;
  If View <> vLib Then PrevView := View;
  View := vLib;
  MenuBar := False;
End;

Procedure LibEnter;
Var N : String; I : LongInt;
Begin
  If (LibSel < 0) Or (LibSel >= LibN) Then Exit;
  N := LibName[LibSel];
  Case LibKind[LibSel] Of
    1 : Begin
          If N = '..' Then
          Begin
            I := Length(LibDir) - 1;
            While (I > 0) And (LibDir[I] <> '\') Do Dec(I);
            N := Copy(LibDir, I + 1, Length(LibDir) - I - 1);
            LibDir := Copy(LibDir, 1, I);
          End
          Else
          Begin
            LibDir := LibDir + N + '\';
            N := '';
          End;
          ChDir(Copy(LibDir, 1, MaxL(3, Length(LibDir) - 1)));
          If IOResult <> 0 Then ;
          LibSel := 0; LibTop := 0;
          LibScan;
          If N <> '' Then
            For I := 0 To LibN - 1 Do If UpStr(LibName[I]) = UpStr(N) Then LibSel := I;
        End;
    2 : Begin
          LibDir := N + '\';
          ChDir(LibDir);
          If IOResult = 0 Then
          Begin
            GetDir(0, LibDir);
            If IOResult <> 0 Then LibDir := N + '\';
          End;
          LibSel := 0; LibTop := 0;
          LibScan;
        End;
  Else
    Begin
      If LibMode = 0 Then
      Begin
        If Not ConfirmLoss Then Exit;
        If OpenModule(LibDir + N) Then View := vPat;
      End
      Else
      Begin
        StopPlay;
        N := LoadSampleFile(SmpSel + 1, LibDir + N);
        If N <> '' Then MsgBox('Erreur', N, '')
        Else
        Begin
          CurIns := SmpSel + 1;
          SetStatus('Sample ' + IStr2(SmpSel + 1) + ' charg'#130' (' + IStr(Smp[SmpSel + 1].Len) + ' octets).');
        End;
        View := vSmp;
      End;
    End;
  End;
End;

{ --- blocs --- }

Procedure BlockRect(Var R1, C1, R2, C2 : LongInt);
Begin
  If MarkOn Then
  Begin
    R1 := MinL(MB_R, ME_R); R2 := MaxL(MB_R, ME_R);
    C1 := MinL(MB_C, ME_C); C2 := MaxL(MB_C, ME_C);
  End
  Else
  Begin
    R1 := EdRow; R2 := EdRow; C1 := EdChn; C2 := EdChn;
  End;
  If C2 >= NChn Then C2 := NChn - 1;
End;

Procedure BlockCopy;
Var R1, C1, R2, C2, R, C : LongInt;
Begin
  BlockRect(R1, C1, R2, C2);
  ClipH := R2 - R1 + 1; ClipW := C2 - C1 + 1;
  For R := R1 To R2 Do
    For C := C1 To C2 Do Clip[R - R1, C - C1] := Pat[EdPat][R, C];
  SetStatus('Bloc copi'#130' (' + IStr(ClipH) + ' lignes, ' + IStr(ClipW) + ' canaux).');
End;

Procedure BlockClear;
Var R1, C1, R2, C2, R, C : LongInt;
Begin
  BlockRect(R1, C1, R2, C2);
  For R := R1 To R2 Do
    For C := C1 To C2 Do ClearCell(Pat[EdPat][R, C]);
  Modified := True;
End;

Procedure BlockPaste(Insert : Boolean);
Var R, C, K, Cc : LongInt;
Begin
  If ClipH = 0 Then
  Begin
    SetStatus('Presse-papiers vide.');
    Exit;
  End;
  For C := 0 To ClipW - 1 Do
  Begin
    Cc := EdChn + C;
    If Cc >= NChn Then Break;
    If Insert Then
      For K := NRows - 1 DownTo EdRow + ClipH Do Pat[EdPat][K, Cc] := Pat[EdPat][K - ClipH, Cc];
    For R := 0 To ClipH - 1 Do
      If EdRow + R < NRows Then Pat[EdPat][EdRow + R, Cc] := Clip[R, C];
  End;
  Modified := True;
End;

Procedure BlockTranspose(D : LongInt);
Var R1, C1, R2, C2, R, C, N : LongInt;
Begin
  BlockRect(R1, C1, R2, C2);
  For R := R1 To R2 Do
    For C := C1 To C2 Do
    Begin
      N := Pat[EdPat][R, C].Note;
      If (N >= 1) And (N <= 96) Then
      Begin
        N := N + D;
        If (N >= 1) And (N <= 96) Then Pat[EdPat][R, C].Note := N;
      End;
    End;
  Modified := True;
End;

Procedure BlockSet(Vol : Boolean);
Var R1, C1, R2, C2, R, C : LongInt;
Begin
  BlockRect(R1, C1, R2, C2);
  For R := R1 To R2 Do
    For C := C1 To C2 Do
      If Pat[EdPat][R, C].Note <> NoNote Then
      Begin
        If Vol Then Pat[EdPat][R, C].Vol := CurVol Else Pat[EdPat][R, C].Ins := CurIns;
      End;
  Modified := True;
End;

Procedure InsertRow;
Var K : LongInt;
Begin
  For K := NRows - 1 DownTo EdRow + 1 Do Pat[EdPat][K, EdChn] := Pat[EdPat][K - 1, EdChn];
  ClearCell(Pat[EdPat][EdRow, EdChn]);
  Modified := True;
End;

Procedure DeleteRow;
Var K : LongInt;
Begin
  For K := EdRow To NRows - 2 Do Pat[EdPat][K, EdChn] := Pat[EdPat][K + 1, EdChn];
  ClearCell(Pat[EdPat][NRows - 1, EdChn]);
  Modified := True;
End;

{ conversion du morceau d'un format a l'autre (effets et limites) }
Procedure ConvertSong;
Var P, R, C, E, Pr, Lost : LongInt;
Begin
  StopPlay;
  Lost := 0;
  For P := 0 To MaxPat - 1 Do
    For R := 0 To NRows - 1 Do
      For C := 0 To MaxChn - 1 Do
        With Pat[P][R, C] Do
        Begin
          If SongType = stSTM Then
          Begin
            If Not StmToMod(Eff, Par, E, Pr) Then Inc(Lost);
          End
          Else If Not ModToStm(Eff, Par, E, Pr) Then Inc(Lost);
          Eff := E; Par := Pr;
        End;
  If SongType = stSTM Then
  Begin
    SongType := stMOD;
    InitSpeed := MaxL(1, InitST2 Shr 4); InitTempo := 125;
    For P := 1 To MaxSmp Do Smp[P].Fine := C2ToFine(Smp[P].C2Spd);
  End
  Else
  Begin
    If NChn > 4 Then
    Begin
      For P := 0 To MaxPat - 1 Do
        For R := 0 To NRows - 1 Do
          For C := 4 To MaxChn - 1 Do
          Begin
            If Not CellEmpty(Pat[P][R, C]) Then Inc(Lost);
            ClearCell(Pat[P][R, C]);
          End;
      NChn := 4;
    End;
    SongType := stSTM;
    InitST2 := MinL(InitSpeed, 15) Shl 4;
    For P := 1 To MaxSmp Do Smp[P].C2Spd := FineToC2(Smp[P].Fine);
  End;
  Modified := True;
  ClampEditor;
  SetStatus('Morceau converti en .' + SongFmt + ' (' + IStr(Lost) + ' effet(s) perdu(s)).');
End;

Procedure SetSmpField;
Var I, V : LongInt; S : String;
Begin
  I := SmpSel + 1;
  With Smp[I] Do
    Case SmpFld Of
      0 : Begin
            S := InputBox('Sample ' + IStr2(I), 'Nom du sample :', Name, 22);
            If InputOk Then
            Begin
              Name := S; Modified := True;
              If SongType = stSTM Then FName := UpStr(Copy(S, 1, 12));
            End;
          End;
      1 : SetStatus('La longueur vient des donn'#130'es (Ctrl+L pour charger un sample).');
      2 : If InputNum('Sample ' + IStr2(I), 'D'#130'but de la boucle', LoopStart, 0, MaxL(0, Len - 1), V) Then
          Begin
            If LoopLen > 2 Then LoopLen := MaxL(0, LoopStart + LoopLen - V) Else LoopLen := 0;
            LoopStart := V; FixLoop(I); Modified := True;
          End;
      3 : If InputNum('Sample ' + IStr2(I), 'Fin de la boucle (0 : sans boucle)', LoopStart + LoopLen, 0, Len, V) Then
          Begin
            If V <= LoopStart + 2 Then LoopLen := 0 Else LoopLen := V - LoopStart;
            FixLoop(I); Modified := True;
          End;
      4 : If InputNum('Sample ' + IStr2(I), 'Volume', Vol, 0, 64, V) Then
          Begin
            Vol := V; Modified := True;
          End;
      5 : If InputNum('Sample ' + IStr2(I), 'C2SPD (fr'#130'quence du C-2)', C2Spd, 1000, 65535, V) Then
          Begin
            C2Spd := V; Fine := C2ToFine(V); Modified := True;
          End;
    Else
      If InputNum('Sample ' + IStr2(I), 'Finetune', Fine, -8, 7, V) Then
      Begin
        Fine := V; C2Spd := FineToC2(V); Modified := True;
      End;
    End;
End;

{ --- actions des menus --- }

Procedure ShowPlay;
Begin
  View := vPlay; MenuBar := False;
End;

Procedure CmdQuit;
Begin
  If ConfirmLoss Then QuitReq := True;
End;

Procedure CmdNew;
Begin
  If Not ConfirmLoss Then Exit;
  StopPlay;
  NewSong;
  AfterLoad('');
  SetStatus('Nouveau morceau (.STM, 4 canaux).');
  View := vPat;
End;

Procedure PlayFromRow;
Begin
  If (EdOrd < SongLen) And (Orders[EdOrd] = EdPat) Then PlaySong(EdOrd, EdRow)
  Else PlayPattern(EdPat, EdRow);
End;

Procedure DoMenu(M, I : LongInt);
Var V, C, R : LongInt; S : String;
Begin
  MenuOpen := -1; MenuBar := False;
  Case M Of
    0 : Case I Of
          0 : CmdNew;
          1 : OpenLibrary(0);
          2 : SaveCurrent;
          3 : SaveAs(True);
          4 : SaveAs(False);
          6 : CmdQuit;
        End;
    1 : Case I Of
          0 : Begin PlaySong(0, 0); ShowPlay; End;
          1 : Begin PlayPattern(EdPat, 0); ShowPlay; End;
          2 : PlayFromRow;
          3 : StopPlay;
          5 : ShowPlay;
          6 : HQ := 1 - HQ;
        End;
    2 : Begin
          If View <> vPat Then View := vPat;
          Case I Of
            0 : Begin
                  MB_R := EdRow; MB_C := EdChn;
                  If Not MarkOn Then
                  Begin
                    ME_R := EdRow; ME_C := EdChn;
                  End;
                  MarkOn := True;
                End;
            1 : Begin
                  ME_R := EdRow; ME_C := EdChn;
                  If Not MarkOn Then
                  Begin
                    MB_R := EdRow; MB_C := EdChn;
                  End;
                  MarkOn := True;
                End;
            2 : Begin MarkOn := True; MB_R := 0; ME_R := NRows - 1; MB_C := 0; ME_C := NChn - 1; End;
            3 : Begin MarkOn := True; MB_R := 0; ME_R := NRows - 1; MB_C := EdChn; ME_C := EdChn; End;
            4 : BlockCopy;
            5 : BlockClear;
            6 : BlockSet(False);
            7 : BlockSet(True);
            8 : MarkOn := False;
            9 : BlockPaste(True);
            10 : BlockPaste(False);
            11 : BlockTranspose(1);
            12 : BlockTranspose(-1);
          End;
        End;
    3 : Case I Of
          0 : View := vOrd;
          1 : Begin
                S := InputBox('Morceau', 'Nom du morceau (20 caract'#138'res) :', SongName, 20);
                If InputOk Then
                Begin
                  SongName := S; Modified := True;
                End;
              End;
          2 : If SongType = stSTM Then
              Begin
                S := InputBox('Tempo (STM)', 'Octet de tempo de ST2 en hexad'#130'cimal (60 : 6 tics par ligne)', Hex2(InitST2), 2);
                If InputOk Then
                Begin
                  V := 0;
                  For C := 1 To Length(S) Do
                  Begin
                    R := Pos(UpCase(S[C]), '0123456789ABCDEF') - 1;
                    If R >= 0 Then V := V * 16 + R;
                  End;
                  If (V Shr 4) > 0 Then
                  Begin
                    InitST2 := V And 255; InitSpeed := InitST2 Shr 4; Modified := True;
                  End;
                End;
              End
              Else
              Begin
                If InputNum('Vitesse (MOD)', 'Tics par ligne', InitSpeed, 1, 31, V) Then
                Begin
                  InitSpeed := V; Modified := True;
                  SetStatus('Le tempo (BPM) d''un .MOD se met avec l''effet Fxx (xx >= 32).');
                End;
              End;
          3 : If InputNum('Volume global', 'GVolume', GVolume, 0, 64, V) Then
              Begin
                GVolume := V; Modified := True;
              End;
          4 : If InputNum('St'#130'r'#130'o', 'S'#130'paration gauche/droite en %', Sep, 0, 100, V) Then Sep := V;
          5 : Begin
                StopPlay;
                If OutRate = 44100 Then OutRate := 22050 Else OutRate := 44100;
                SetStatus('Fr'#130'quence de sortie : ' + IStr(OutRate) + ' Hz.');
              End;
          6 : If SongType = stSTM Then SetStatus('Un .STM a 4 canaux (Autres - Convertir pour un .MOD).')
              Else If InputNum('Canaux', 'Nombre de canaux du .MOD', NChn, 1, MaxChn, V) Then
              Begin
                StopPlay;
                NChn := V; Modified := True; ClampEditor;
              End;
          7 : If AskYN('Convertir', 'Convertir le morceau en .' + Copy('MODSTM', 1 + 3 * Ord(SongType = stMOD), 3) + ' ?') Then ConvertSong;
          8 : MsgBox('A propos', ProgName + ' ' + Version + ' - OS2-Zero, ' + #133 + ' la fa'#135'on de Scream Tracker 2.2',
                     'Lecteur et '#130'diteur de modules .STM et .MOD en mode texte.');
        End;
    4 : Begin
          View := vPat;
          Case I Of
            0 : If EdPat < MaxPat - 1 Then Inc(EdPat);
            1 : If EdPat > 0 Then Dec(EdPat);
            2 : If InputNum('Pattern', 'Num'#130'ro du pattern', EdPat, 0, MaxPat - 1, V) Then EdPat := V;
            3 : If AskYN('Pattern', 'Effacer le pattern ' + IStr2(EdPat) + ' ?') Then
                Begin
                  ClearPattern(EdPat); Modified := True;
                End;
            4 : If InputNum('Pattern', 'Copier le pattern ' + IStr2(EdPat) + ' vers', EdPat + 1, 0, MaxPat - 1, V) Then
                Begin
                  Pat[V] := Pat[EdPat]; Modified := True;
                  SetStatus('Pattern ' + IStr2(EdPat) + ' copi'#130' vers ' + IStr2(V) + '.');
                End;
            5 : InsertRow;
            6 : DeleteRow;
          End;
        End;
    5 : Case I Of
          0 : Begin View := vSmp; SmpSel := CurIns - 1; End;
          1 : Begin SmpSel := CurIns - 1; OpenLibrary(1); End;
          2 : If AskYN('Sample', 'Effacer le sample ' + IStr2(CurIns) + ' ?') Then
              Begin
                StopPlay;
                ResetSample(CurIns); Modified := True;
              End;
          3 : PlayNote(EdChn, 25, CurIns);
        End;
    6 : Case I Of
          0 : OpenLibrary(0);
          1 : Begin
                S := InputBox('Unit'#130, 'Lettre de l''unit'#130' :', 'C', 1);
                If InputOk And (S <> '') Then
                Begin
                  ChDir(UpCase(S[1]) + ':\');
                  If IOResult <> 0 Then SetStatus('Unit'#130' ' + S + ': indisponible.');
                  OpenLibrary(0);
                End;
              End;
          2 : Begin
                ChDir('C:\ST');
                If IOResult <> 0 Then ;
                OpenLibrary(0);
              End;
        End;
  End;
End;

Procedure MenuKey(K : LongInt);
Var I : LongInt; Ch : Char;
Begin
  Case K Of
    kEsc, kAltAlone, kF10 :
      Begin
        If MenuOpen >= 0 Then MenuOpen := -1 Else MenuBar := False;
        If K <> kEsc Then MenuBar := False;
      End;
    kLeft : Begin
              MenuSel := (MenuSel + NMenu - 1) Mod NMenu;
              If MenuOpen >= 0 Then
              Begin
                MenuOpen := MenuSel; MenuSel := 0;
              End;
            End;
    kRight : Begin
               If MenuOpen >= 0 Then MenuSel := MenuOpen;
               MenuSel := (MenuSel + 1) Mod NMenu;
               If MenuOpen >= 0 Then
               Begin
                 MenuOpen := MenuSel; MenuSel := 0;
               End;
             End;
    kUp : If MenuOpen >= 0 Then
          Repeat
            MenuSel := (MenuSel + MenuN[MenuOpen] - 1) Mod MenuN[MenuOpen];
          Until MenuItem[MenuOpen, MenuSel] <> '-';
    kDown : If MenuOpen >= 0 Then
            Repeat
              MenuSel := (MenuSel + 1) Mod MenuN[MenuOpen];
            Until MenuItem[MenuOpen, MenuSel] <> '-'
            Else
            Begin
              MenuOpen := MenuSel; MenuSel := 0;
            End;
    kEnter : If MenuOpen >= 0 Then DoMenu(MenuOpen, MenuSel)
             Else
             Begin
               MenuOpen := MenuSel; MenuSel := 0;
             End;
  Else
    If (K >= $110) And (K <= $135) And (AltLetter(K) <> #0) Then
    Begin
      { Alt + lettre d'un menu, barre deja ouverte : passer a ce menu }
      Ch := AltLetter(K);
      If Ch = 'X' Then
      Begin
        MenuOpen := -1; MenuBar := False;
        CmdQuit;
        Exit;
      End;
      For I := 0 To NMenu - 1 Do
        If HiKey(MenuTitle[I]) = Ch Then
        Begin
          MenuBar := True; MenuOpen := I; MenuSel := 0;
          Exit;
        End;
    End
    Else If (K > 32) And (K < 256) Then
    Begin
      Ch := UpCase(Chr(K));
      If MenuOpen >= 0 Then
      Begin
        For I := 0 To MenuN[MenuOpen] - 1 Do
          If HiKey(MenuItem[MenuOpen, I]) = Ch Then
          Begin
            DoMenu(MenuOpen, I);
            Exit;
          End;
      End
      Else
        For I := 0 To NMenu - 1 Do
          If HiKey(MenuTitle[I]) = Ch Then
          Begin
            MenuOpen := I; MenuSel := 0;
            Exit;
          End;
    End;
  End;
End;

{ --- clavier de piano (position des touches) --- }

Function PianoOffset(K : LongInt) : LongInt;
Const
  Lo : Array[0..16] Of Byte = ($2C, $1F, $2D, $20, $2E, $2F, $22, $30, $23, $31, $24, $32, $33, $26, $34, $27, $35);
  Hi : Array[0..16] Of Byte = ($10, $03, $11, $04, $12, $13, $06, $14, $07, $15, $08, $16, $17, $0A, $18, $0B, $19);
  LoC : String[17] = 'zsxdcvgbhnjm,l.;/';
  HiC : String[17] = 'q2w3er5t6y7ui9o0p';
Var I : LongInt; C : Char;
Begin
  PianoOffset := -1;
  If (K < 32) Or (K > 255) Then Exit;
  If (EvShift And (ksCtrl Or ksAlt)) <> 0 Then Exit;
  If EvScan <> 0 Then
  Begin
    For I := 0 To 16 Do
    Begin
      If EvScan = Lo[I] Then
      Begin
        PianoOffset := I;
        Exit;
      End;
      If EvScan = Hi[I] Then
      Begin
        PianoOffset := I + 12;
        Exit;
      End;
    End;
    Exit;
  End;
  C := Chr(K);
  If (C >= 'A') And (C <= 'Z') Then C := Chr(K + 32);
  I := Pos(C, LoC);
  If I > 0 Then
  Begin
    PianoOffset := I - 1;
    Exit;
  End;
  I := Pos(C, HiC);
  If I > 0 Then PianoOffset := I + 11;
End;

Function HexVal(K : LongInt) : LongInt;
Begin
  HexVal := -1;
  If (K >= Ord('0')) And (K <= Ord('9')) Then HexVal := K - 48
  Else If (K >= Ord('A')) And (K <= Ord('F')) Then HexVal := K - 55
  Else If (K >= Ord('a')) And (K <= Ord('f')) Then HexVal := K - 87;
End;

Procedure Advance;
Begin
  EdRow := EdRow + Skip;
  If EdRow >= NRows Then EdRow := NRows - 1;
End;

Procedure PatKey(K : LongInt);
Var N, V, D : LongInt;
Begin
  Case K Of
    kUp : Dec(EdRow);
    kDown : Inc(EdRow);
    kPgUp : EdRow := EdRow - 16;
    kPgDn : EdRow := EdRow + 16;
    kHome : EdRow := 0;
    kEnd : EdRow := NRows - 1;
    kLeft : If EdCol > 0 Then Dec(EdCol)
            Else If EdChn > 0 Then
            Begin
              Dec(EdChn); EdCol := 7;
            End;
    kRight : If EdCol < 7 Then Inc(EdCol)
             Else If EdChn < NChn - 1 Then
             Begin
               Inc(EdChn); EdCol := 0;
             End;
    kTab : Begin
             If EdChn < NChn - 1 Then Inc(EdChn) Else EdChn := 0;
             EdCol := 0;
           End;
    kShTab : Begin
               If EdChn > 0 Then Dec(EdChn) Else EdChn := NChn - 1;
               EdCol := 0;
             End;
    kCtrlUp : Inc(Octave);
    kCtrlDown : Dec(Octave);
    kCtrlLeft : Dec(CurIns);
    kCtrlRight : Inc(CurIns);
    kGrayPlus : If EdPat < MaxPat - 1 Then Inc(EdPat);
    kGrayMinus : If EdPat > 0 Then Dec(EdPat);
    kIns : InsertRow;
    kBack : DeleteRow;
    kEnter : If Pat[EdPat][EdRow, EdChn].Ins > 0 Then CurIns := Pat[EdPat][EdRow, EdChn].Ins;
    kDel : Begin
             With Pat[EdPat][EdRow, EdChn] Do
               Case EdCol Of
                 0 : Begin Note := NoNote; Ins := 0; Vol := NoVol; End;
                 1, 2 : Ins := 0;
                 3, 4 : Vol := NoVol;
               Else
                 Begin Eff := 0; Par := 0; End;
               End;
             Modified := True;
             Advance;
           End;
  Else
    Begin
      If (K < 32) Or (K > 255) Then Exit;
      With Pat[EdPat][EdRow, EdChn] Do
        Case EdCol Of
          0 : Begin
                If K = Ord('1') Then
                Begin
                  Note := NoteCut; Modified := True; Advance;
                  Exit;
                End;
                D := PianoOffset(K);
                If D < 0 Then Exit;
                N := Octave * 12 + D + 1;
                If (N < 1) Or (N > 96) Then Exit;
                Note := N; Ins := CurIns;
                If CurVol <> NoVol Then Vol := CurVol;
                Modified := True;
                PlayNote(EdChn, N, CurIns);
                Advance;
              End;
          1, 2 : Begin
                   V := HexVal(K);
                   If (K = Ord('.')) Then
                   Begin
                     Ins := 0; Advance;
                   End
                   Else If (V >= 0) And (V <= 9) Then
                   Begin
                     If EdCol = 1 Then Ins := MinL(V * 10 + Ins Mod 10, 31)
                     Else Ins := MinL((Ins Div 10) * 10 + V, 31);
                     Modified := True;
                     If EdCol = 1 Then EdCol := 2 Else
                     Begin
                       EdCol := 1; Advance;
                     End;
                   End;
                 End;
          3, 4 : Begin
                   V := HexVal(K);
                   If (K = Ord('.')) Then
                   Begin
                     Vol := NoVol; Advance;
                   End
                   Else If (V >= 0) And (V <= 9) Then
                   Begin
                     If Vol = NoVol Then Vol := 0;
                     If EdCol = 3 Then Vol := MinL(V * 10 + Vol Mod 10, 64)
                     Else Vol := MinL((Vol Div 10) * 10 + V, 64);
                     Modified := True;
                     If EdCol = 3 Then EdCol := 4 Else
                     Begin
                       EdCol := 3; Advance;
                     End;
                   End;
                 End;
          5 : Begin
                If K = Ord('.') Then
                Begin
                  Eff := 0; Par := 0; Modified := True; Advance;
                End
                Else If SongType = stSTM Then
                Begin
                  V := Ord(UpCase(Chr(K))) - 64;
                  If (V >= 1) And (V <= 15) Then
                  Begin
                    Eff := V; Modified := True; EdCol := 6;
                  End;
                End
                Else
                Begin
                  V := HexVal(K);
                  If V >= 0 Then
                  Begin
                    Eff := V; Modified := True; EdCol := 6;
                  End;
                End;
              End;
          6, 7 : Begin
                   V := HexVal(K);
                   If V >= 0 Then
                   Begin
                     If EdCol = 6 Then Par := (V Shl 4) Or (Par And 15)
                     Else Par := (Par And $F0) Or V;
                     Modified := True;
                     If EdCol = 6 Then EdCol := 7 Else
                     Begin
                       EdCol := 6; Advance;
                     End;
                   End;
                 End;
        End;
    End;
  End;
End;

Procedure OrdKey(K : LongInt);
Var V, I : LongInt;
Begin
  Case K Of
    kLeft : Begin Dec(OrdPos); OrdDigit := 0; End;
    kRight : Begin Inc(OrdPos); OrdDigit := 0; End;
    kUp : Begin OrdPos := OrdPos - 16; OrdDigit := 0; End;
    kDown : Begin OrdPos := OrdPos + 16; OrdDigit := 0; End;
    kHome : OrdPos := 0;
    kEnd : OrdPos := SongLen;
    kEnter : If OrdPos < SongLen Then
             Begin
               EdOrd := OrdPos; EdPat := Orders[OrdPos]; View := vPat;
             End;
    kIns : If (OrdPos <= SongLen) And (SongLen < MaxOrd) Then
           Begin
             For I := SongLen DownTo OrdPos + 1 Do Orders[I] := Orders[I - 1];
             If OrdPos >= SongLen Then Orders[OrdPos] := 0;
             Inc(SongLen); Modified := True;
           End;
    kDel : If (OrdPos < SongLen) And (SongLen > 1) Then
           Begin
             For I := OrdPos To SongLen - 2 Do Orders[I] := Orders[I + 1];
             Dec(SongLen); Modified := True;
             If Restart >= SongLen Then Restart := 0;
           End;
    kF7 : Begin PlaySong(MinL(OrdPos, SongLen - 1), 0); ShowPlay; End;
    kGrayPlus : If (OrdPos < SongLen) And (Orders[OrdPos] < MaxPat - 1) Then
                Begin
                  Inc(Orders[OrdPos]); Modified := True;
                End;
    kGrayMinus : If (OrdPos < SongLen) And (Orders[OrdPos] > 0) Then
                 Begin
                   Dec(Orders[OrdPos]); Modified := True;
                 End;
  Else
    If (K = Ord('r')) Or (K = Ord('R')) Then
    Begin
      If OrdPos < SongLen Then
      Begin
        Restart := OrdPos; Modified := True;
      End;
    End
    Else If (K >= Ord('0')) And (K <= Ord('9')) And (OrdPos <= SongLen) And (OrdPos < MaxOrd) Then
    Begin
      V := K - 48;
      If OrdPos = SongLen Then
      Begin
        Orders[OrdPos] := 0; Inc(SongLen);
      End;
      If OrdDigit = 0 Then
      Begin
        Orders[OrdPos] := V; OrdDigit := 1;
      End
      Else
      Begin
        V := Orders[OrdPos] * 10 + V;
        If V >= MaxPat Then V := MaxPat - 1;
        Orders[OrdPos] := V; OrdDigit := 0;
        If OrdPos < MaxOrd - 1 Then Inc(OrdPos);
      End;
      Modified := True;
    End;
  End;
  If OrdPos < 0 Then OrdPos := 0;
  If OrdPos > MinL(SongLen, MaxOrd - 1) Then OrdPos := MinL(SongLen, MaxOrd - 1);
End;

Procedure SmpKey(K : LongInt);
Var D : LongInt;
Begin
  Case K Of
    kUp : If SmpSel > 0 Then Dec(SmpSel);
    kDown : If SmpSel < MaxSmp - 1 Then Inc(SmpSel);
    kPgUp : SmpSel := MaxL(0, SmpSel - 16);
    kPgDn : SmpSel := MinL(MaxSmp - 1, SmpSel + 16);
    kHome : SmpSel := 0;
    kEnd : SmpSel := MaxSmp - 1;
    kLeft : If SmpFld > 0 Then Dec(SmpFld);
    kRight, kTab : If SmpFld < 6 Then Inc(SmpFld);
    kEnter : SetSmpField;
    kDel : If AskYN('Sample', 'Effacer le sample ' + IStr2(SmpSel + 1) + ' ?') Then
           Begin
             StopPlay;
             ResetSample(SmpSel + 1); Modified := True;
           End;
    kCtrlUp : Inc(Octave);
    kCtrlDown : Dec(Octave);
    12 : OpenLibrary(1);
  Else
    Begin
      D := PianoOffset(K);
      If D >= 0 Then PlayNote(EdChn, Octave * 12 + D + 1, SmpSel + 1);
    End;
  End;
  CurIns := SmpSel + 1;
End;

Procedure LibKey(K : LongInt);
Var I : LongInt; C : Char;
Begin
  Case K Of
    kUp : If LibSel > 0 Then Dec(LibSel);
    kDown : If LibSel < LibN - 1 Then Inc(LibSel);
    kPgUp : LibSel := MaxL(0, LibSel - 15);
    kPgDn : LibSel := MinL(LibN - 1, LibSel + 15);
    kHome : LibSel := 0;
    kEnd : LibSel := LibN - 1;
    kEnter : LibEnter;
    kBack : If (LibN > 0) And (LibName[0] = '..') Then
            Begin
              LibSel := 0; LibEnter;
            End;
    kEsc : View := PrevView;
  Else
    If (K > 32) And (K < 256) Then
    Begin
      C := UpCase(Chr(K));
      For I := 1 To LibN Do
        If UpCase(LibName[(LibSel + I) Mod LibN][1]) = C Then
        Begin
          LibSel := (LibSel + I) Mod LibN;
          Exit;
        End;
    End;
  End;
End;

Procedure HandleKey(K : LongInt);
Var C : Char; I : LongInt;
Begin
  If (MenuOpen >= 0) Or MenuBar Then
  Begin
    MenuKey(K);
    Exit;
  End;
  { touches communes }
  Case K Of
    kF1, kF10 : Begin
                  If View <> vHelp Then PrevView := View;
                  View := vHelp; HelpTop := 0;
                  Exit;
                End;
    kF2 : Begin View := vPat; Exit; End;
    kF3 : Begin View := vSmp; SmpSel := CurIns - 1; Exit; End;
    kF4 : Begin View := vOrd; OrdPos := EdOrd; Exit; End;
    kF5 : Begin PlaySong(0, 0); ShowPlay; Exit; End;
    kF6 : Begin PlayPattern(EdPat, 0); ShowPlay; Exit; End;
    kF7 : If View <> vOrd Then
          Begin
            PlayFromRow;
            Exit;
          End;
    kF8 : Begin StopPlay; Exit; End;
    kF9 : Begin OpenLibrary(0); Exit; End;
    kAltAlone : Begin MenuBar := True; MenuSel := 0; Exit; End;
    14 : Begin CmdNew; Exit; End;                  { Ctrl+N }
    19 : Begin SaveCurrent; Exit; End;             { Ctrl+S }
  End;
  If (K >= $102) And (K <= $109) Then
  Begin
    If K - $102 < NChn Then Muted[K - $102] := Not Muted[K - $102];
    Exit;
  End;
  C := AltLetter(K);
  If C = 'X' Then
  Begin
    CmdQuit;
    Exit;
  End;
  { Alt + lettre en surbrillance d'un menu (F J E A P S B) : ouvrir ce
    menu, depuis tous les ecrans, comme dans les programmes d'OS/2 }
  If C <> #0 Then
    For I := 0 To NMenu - 1 Do
      If HiKey(MenuTitle[I]) = C Then
      Begin
        MenuBar := True; MenuOpen := I; MenuSel := 0;
        Exit;
      End;
  If (C <> #0) And (View = vPat) Then
  Begin
    { commandes de bloc : les lettres prises par les menus (B E P S A)
      sont deplacees (demande 204) : D debut, T fin, I coller, N
      instrument, R retirer un demi-ton }
    Case C Of
      'D' : DoMenu(2, 0);
      'T' : DoMenu(2, 1);
      'L' : DoMenu(2, 2);
      'K' : DoMenu(2, 3);
      'C' : DoMenu(2, 4);
      'Z' : DoMenu(2, 5);
      'N' : DoMenu(2, 6);
      'V' : DoMenu(2, 7);
      'U' : DoMenu(2, 8);
      'I' : DoMenu(2, 9);
      'O' : DoMenu(2, 10);
      'Q' : DoMenu(2, 11);
      'R' : DoMenu(2, 12);
    End;
    Exit;
  End;
  Case View Of
    vPat : If K = kEsc Then
           Begin
             MenuBar := True; MenuSel := 0;
           End
           Else PatKey(K);
    vOrd : If K = kEsc Then View := vPat Else OrdKey(K);
    vSmp : If K = kEsc Then View := vPat Else SmpKey(K);
    vPlay : If K = kEsc Then
            Begin
              View := vPat; MenuBar := True; MenuSel := 0;
            End
            Else If (K = Ord('h')) Or (K = Ord('H')) Then HQ := 1 - HQ;
    vLib : LibKey(K);
    vHelp : Case K Of
              kUp : If HelpTop > 0 Then Dec(HelpTop);
              kDown : If HelpTop < NHelp - 19 Then Inc(HelpTop);
              kPgUp : HelpTop := MaxL(0, HelpTop - 18);
              kPgDn : HelpTop := MinL(NHelp - 19, HelpTop + 18);
              kEsc, kEnter : View := PrevView;
            End;
  End;
End;

Procedure HandleMouse;
Var I, X, W, Dn, R, C, K : LongInt;
Begin
  If MouKind = mkWheelUp Then
  Begin
    Case View Of
      vPat : EdRow := EdRow - 3;
      vSmp : SmpSel := MaxL(0, SmpSel - 3);
      vLib : LibSel := MaxL(0, LibSel - 3);
      vHelp : HelpTop := MaxL(0, HelpTop - 3);
    End;
    Exit;
  End;
  If MouKind = mkWheelDown Then
  Begin
    Case View Of
      vPat : EdRow := EdRow + 3;
      vSmp : SmpSel := MinL(MaxSmp - 1, SmpSel + 3);
      vLib : LibSel := MinL(LibN - 1, LibSel + 3);
      vHelp : HelpTop := MinL(NHelp - 19, HelpTop + 3);
    End;
    Exit;
  End;
  Dn := Ord((MouKind = mkDown) Or (MouKind = mkDouble));
  If Dn = 0 Then Exit;
  If MenuOpen >= 0 Then
  Begin
    X := MenuX(MenuOpen); W := MenuW(MenuOpen);
    If X + W + 2 > ScrW - 1 Then X := ScrW - W - 3;
    If (MouX > X) And (MouX <= X + W) And (MouY >= 6) And (MouY < 6 + MenuN[MenuOpen]) Then
    Begin
      If MenuItem[MenuOpen, MouY - 6] <> '-' Then DoMenu(MenuOpen, MouY - 6);
      Exit;
    End;
    MenuOpen := -1; MenuBar := False;
    If MouY <> 4 Then Exit;
  End;
  If MouY = 4 Then
  Begin
    For I := 0 To NMenu - 1 Do
      If (MouX >= MenuX(I)) And (MouX < MenuX(I) + HiLen(MenuTitle[I]) + 2) Then
      Begin
        MenuOpen := I; MenuSel := 0; MenuBar := True;
        Exit;
      End;
    If MouX >= ScrW - 10 Then HandleKey(kF1);
    Exit;
  End;
  MenuBar := False;
  If (MouY = 3) And (MouX >= 62) And (MouX < 62 + NChn * 2) Then
  Begin
    C := (MouX - 62) Div 2;
    Muted[C] := Not Muted[C];
    Exit;
  End;
  Case View Of
    vPat : If (MouY >= PatTop) And (MouY < PatTop + PatRows) And (MouX >= 3) And (MouX < 2 + VisChn * ChW) Then
           Begin
             R := PatTopRow + (MouY - PatTop);
             C := ChnOfs + (MouX - 3) Div ChW;
             K := (MouX - 3) Mod ChW;
             If (R >= 0) And (R < NRows) And (C < NChn) Then
             Begin
               EdRow := R; EdChn := C; EdCol := 0;
               For I := 7 DownTo 1 Do If K >= ColX[I] Then
               Begin
                 EdCol := I;
                 Break;
               End;
             End;
           End
           Else If (MouX >= 59) And (MouY >= PatTop) Then
           Begin
             K := OrdTopRow + (MouY - PatTop);
             If (K >= 0) And (K < SongLen) Then
             Begin
               EdOrd := K; EdPat := Orders[K];
               If MouKind = mkDouble Then
               Begin
                 PlaySong(K, 0);
               End;
             End;
           End;
    vSmp : If (MouY > BodyY) And (MouY <= BodyY + 17) Then
           Begin
             SmpSel := MinL(MaxSmp - 1, SmpTop + MouY - BodyY - 1);
             CurIns := SmpSel + 1;
             If MouKind = mkDouble Then SetSmpField;
           End;
    vLib : If (MouY >= BodyY + 2) And (MouY < BodyY + 18) And (LibTop + MouY - BodyY - 2 < LibN) Then
           Begin
             LibSel := LibTop + MouY - BodyY - 2;
             If MouKind = mkDouble Then LibEnter;
           End;
    vOrd : If (MouY >= BodyY + 2) And (MouX >= 2) And (MouX < 70) Then
           Begin
             R := (MouY - BodyY - 2) Div 2;
             C := (MouX - 2) * 16 Div 68;
             If (R >= 0) And (R < 8) Then
             Begin
               OrdPos := MinL(R * 16 + C, SongLen); OrdDigit := 0;
               If MouKind = mkDouble Then OrdKey(kEnter);
             End;
           End;
    vPlay : ;
    vHelp : View := PrevView;
  End;
End;

Procedure MainLoop;
Var K : LongInt;
Begin
  Repeat
    ClampEditor;
    DrawAll;
    Flush;
    K := GetEvent(50);
    If K <> 0 Then
    Begin
      If (K <> kMouse) Or (MouKind = mkDown) Then StatusMsg := '';
      If K = kMouse Then HandleMouse Else HandleKey(K);
    End;
  Until QuitReq;
End;

{ ==================================================================== }
{ Partie 10 - /TEST, /PLAY, /WAV et programme principal                  }
{ ==================================================================== }

Procedure ShowSyntax;
Begin
  WriteLn(ProgName, ' ', Version, ' - lecteur et '#130'diteur de modules .STM et .MOD (OS2-Zero)');
  WriteLn;
  WriteLn('Syntaxe : ST [fichier.MOD | fichier.STM]');
  WriteLn('          ST /PLAY fichier');
  WriteLn('          ST /WAV fichier sortie.WAV');
  WriteLn('          ST /TEST');
  WriteLn;
  WriteLn('  fichier        module '#133' charger et '#133' jouer dans l''interface (80 x 25,');
  WriteLn('                 session plein '#130'cran ou fen'#136'tre OS/2)');
  WriteLn('  /PLAY fichier  joue le morceau en mode texte simple ; s''arr'#136'te '#133' la fin');
  WriteLn('                 du morceau ou sur Echap');
  WriteLn('  /WAV f s.WAV   '#130'crit le morceau dans un fichier WAV (16 bits, 44,1 kHz)');
  WriteLn('  /TEST          essais automatiques (r'#130'sultats sur le port s'#130'rie COM1)');
  WriteLn('  /?             cette aide');
  WriteLn;
  WriteLn('Formats : .STM (Scream Tracker 2, 4 canaux, effets A '#133' J) ; .MOD (M.K.,');
  WriteLn('M!K!, FLT4, FLT8, 2CHN '#133' 8CHN, ancien format '#133' 15 instruments).');
  WriteLn('Interface : F1 aide, F5 jouer, F8 arr'#136'ter, F9 biblioth'#138'que, Echap menus.');
  WriteLn('Sans fichier, Zero Scream Tracker se place dans C:\ST (exemples).');
End;

{ duree du morceau en trames (sequenceur seul, sans mixage) }
Function SongFrames(Var Loops : LongInt) : LongInt;
Var T : LongInt;
Begin
  StartPlay(1, 0, 0, 0);
  T := 0;
  Repeat
    DoTick;
    T := T + TickFrames;
  Until (LoopCount > 0) Or (SongEnded <> 0) Or (T > OutRate * 1800);
  Loops := LoopCount;
  SongFrames := T;
  PlayMode := 0;
End;

Function SongSum(Secs : LongInt; Var Rms, Clips : LongInt) : LongInt;
Var Sum, N, I, V, Tot : LongInt; Acc : Real;
Begin
  StartPlay(1, 0, 0, 0);
  Sum := 0; Tot := 0; Acc := 0; Clips := 0;
  While Tot < Secs * OutRate Do
  Begin
    Fed := 0;
    N := 4410;
    Render(N);
    For I := 0 To N * 2 - 1 Do
    Begin
      V := Ring[I];
      Sum := (Sum * 31 + V) And $FFFFFFF;
      Acc := Acc + V * 1.0 * V;
      If (V >= 32767) Or (V <= -32767) Then Inc(Clips);
    End;
    Tot := Tot + N;
  End;
  Rms := Round(Sqrt(Acc / (Tot * 2.0)));
  SongSum := Sum;
  PlayMode := 0;
End;

Var
  TPat : Array[0..MaxPat - 1] Of TPattern;
  TOrd : Array[0..MaxOrd - 1] Of Byte;
  TSum : Array[1..MaxSmp] Of LongInt;
  TLen, TLoopS, TLoopL : Array[1..MaxSmp] Of LongInt;
  TSongLen, TNChn : LongInt;

Procedure KeepSong;
Var I, J : LongInt;
Begin
  TPat := Pat; TOrd := Orders; TSongLen := SongLen; TNChn := NChn;
  For I := 1 To MaxSmp Do
  Begin
    TLen[I] := Smp[I].Len; TLoopS[I] := Smp[I].LoopStart; TLoopL[I] := Smp[I].LoopLen;
    TSum[I] := 0;
    For J := 0 To Smp[I].Len - 1 Do TSum[I] := (TSum[I] * 7 + Smp[I].Data^[J]) And $FFFFFF;
  End;
End;

Function SameSong(NP : LongInt) : String;
Var I, J, P, R, C, S : LongInt;
Begin
  SameSong := '';
  If (SongLen <> TSongLen) Or (NChn <> TNChn) Then
  Begin
    SameSong := 'longueur ou canaux';
    Exit;
  End;
  For I := 0 To SongLen - 1 Do
    If Orders[I] <> TOrd[I] Then
    Begin
      SameSong := 'ordre ' + IStr(I);
      Exit;
    End;
  For P := 0 To NP - 1 Do
    For R := 0 To NRows - 1 Do
      For C := 0 To NChn - 1 Do
        With Pat[P][R, C] Do
          If (Note <> TPat[P][R, C].Note) Or (Ins <> TPat[P][R, C].Ins) Or (Vol <> TPat[P][R, C].Vol) Or
             (Eff <> TPat[P][R, C].Eff) Or (Par <> TPat[P][R, C].Par) Then
          Begin
            SameSong := 'cellule ' + IStr(P) + '/' + IStr(R) + '/' + IStr(C);
            Exit;
          End;
  For I := 1 To MaxSmp Do
  Begin
    S := 0;
    For J := 0 To Smp[I].Len - 1 Do S := (S * 7 + Smp[I].Data^[J]) And $FFFFFF;
    If (Smp[I].Len <> TLen[I]) Or (S <> TSum[I]) Or (Smp[I].LoopStart <> TLoopS[I]) Or (Smp[I].LoopLen <> TLoopL[I]) Then
    Begin
      SameSong := 'sample ' + IStr(I);
      Exit;
    End;
  End;
End;

Procedure WriteBytes(Name : String; N, Seed : LongInt);
Var F : File; I, W : LongInt; B : Array[0..4095] Of Byte;
Begin
  If N > 4096 Then N := 4096;
  For I := 0 To N - 1 Do
  Begin
    Seed := (Seed * 1103515245 + 12345) And $7FFFFFFF;
    B[I] := (Seed Shr 16) And 255;
  End;
  Assign(F, Name);
  Rewrite(F, 1);
  If IOResult <> 0 Then Exit;
  BlockWrite(F, B, N, W);
  Close(F);
  If IOResult <> 0 Then ;
End;

{ copie les N premiers octets d'un fichier (fichier tronque) }
Procedure CopyHead(Src, Dst : String; N : LongInt);
Var E : String; F : File; W : LongInt;
Begin
  E := ReadWhole(Src, MaxFile);
  If E <> '' Then Exit;
  If N > FLen Then N := FLen;
  Assign(F, Dst);
  Rewrite(F, 1);
  If IOResult = 0 Then
  Begin
    BlockWrite(F, FBuf^, N, W);
    Close(F);
  End;
  If IOResult <> 0 Then ;
  FreeFile;
End;

Procedure RunTest;
Const
  ExName : Array[0..3] Of String[12] = ('ETOILES.MOD', 'CASCADE.STM', 'HORIZON.MOD', 'RETRO.MOD');
  ExType : Array[0..3] Of LongInt = (stMOD, stSTM, stMOD, stMOD);
  ExChn : Array[0..3] Of LongInt = (4, 4, 8, 4);
  ExDur : Array[0..3] Of LongInt = (6706, 3614, 4661, 2570);   { centiemes de seconde (libopenmpt) }
Var I, K, L, Fr, Rms, Clips, Sum, NP, T0 : LongInt; E, S : String;
Begin
  ComOut('ST /TEST : debut (' + ProgName + ' ' + Version + ')');
  OutRate := 44100; HQ := 1; Sep := 60;
  { 1. exemples : chargement, format, duree (sequenceur) }
  For I := 0 To 3 Do
  Begin
    E := LoadModule('C:\ST\' + ExName[I]);
    TestLog(E = '', 'chargement de C:\ST\' + ExName[I] + ' ' + E + ' ' + LoadMsg);
    If E <> '' Then Continue;
    TestLog((SongType = ExType[I]) And (NChn = ExChn[I]), ExName[I] + ' : format ' + SongFmt + ', ' + IStr(NChn) +
            ' canaux, ' + IStr(SongLen) + ' ordres, titre "' + SongName + '"');
    Fr := SongFrames(L);
    K := MulDiv(Fr, 100, OutRate);
    TestLog((L = 1) And (Abs(K - ExDur[I]) <= 10), ExName[I] + ' : dur'#130'e ' + IStr(K Div 100) + ',' + IStr2(K Mod 100) +
            ' s (r'#130'f'#130'rence ' + IStr(ExDur[I] Div 100) + ',' + IStr2(ExDur[I] Mod 100) + ' s)');
  End;
  { 2. rendu de 3 s d'ETOILES.MOD (somme de controle comparee au meme
     moteur compile pour Linux) }
  E := LoadModule('C:\ST\ETOILES.MOD');
  T0 := KTicks;
  Sum := SongSum(3, Rms, Clips);
  T0 := KTicks - T0;
  TestLog((Rms > 1000) And (Clips = 0), 'rendu de 3 s d''ETOILES.MOD (44,1 kHz, interpolation) : somme ' + IStr(Sum) +
          ', efficace ' + IStr(Rms) + ', ' + IStr(Clips) + ' '#130'cr'#136'tage(s), ' + IStr(T0) + ' ms');
  E := LoadModule('C:\ST\CASCADE.STM');
  Sum := SongSum(3, Rms, Clips);
  TestLog((Rms > 1000) And (Clips = 0), 'rendu de 3 s de CASCADE.STM : somme ' + IStr(Sum) + ', efficace ' + IStr(Rms));
  { 3. sauvegarde et relecture identiques }
  E := LoadModule('C:\ST\ETOILES.MOD');
  KeepSong; NP := LastPattern + 1;
  E := SaveMOD('D:\STT1.MOD');
  TestLog(E = '', 'enregistrement D:\STT1.MOD ' + E);
  E := LoadModule('D:\STT1.MOD');
  S := SameSong(NP);
  TestLog((E = '') And (S = ''), 'relecture de D:\STT1.MOD identique ' + E + S);
  E := LoadModule('C:\ST\CASCADE.STM');
  KeepSong; NP := LastPattern + 1;
  E := SaveSTM('D:\STT2.STM');
  TestLog(E = '', 'enregistrement D:\STT2.STM ' + E);
  E := LoadModule('D:\STT2.STM');
  S := SameSong(NP);
  TestLog((E = '') And (S = ''), 'relecture de D:\STT2.STM identique ' + E + S);
  { STM -> MOD : conversion des effets, duree gardee }
  E := LoadModule('C:\ST\CASCADE.STM');
  E := SaveMOD('D:\STT3.MOD');
  K := ConvLost;
  E := LoadModule('D:\STT3.MOD');
  Fr := SongFrames(L);
  TestLog((E = '') And (SongType = stMOD), 'CASCADE.STM enregistr'#130' en .MOD (' + IStr(K) + ' effet(s) perdu(s)), dur'#130'e ' +
          IStr(MulDiv(Fr, 100, OutRate)) + ' cs');
  { 4. fichiers abimes : aucun plantage }
  CopyHead('C:\ST\ETOILES.MOD', 'D:\STBAD1.MOD', 3000);
  E := LoadModule('D:\STBAD1.MOD');
  If E = '' Then Sum := SongSum(1, Rms, Clips);
  TestLog(True, 'module tronqu'#130' (3000 octets) : ' + E + LoadMsg);
  WriteBytes('D:\STBAD2.MOD', 3000, 7);
  E := LoadModule('D:\STBAD2.MOD');
  TestLog(E <> '', 'fichier quelconque refus'#130' : ' + E);
  WriteBytes('D:\STBAD3.MOD', 0, 1);
  E := LoadModule('D:\STBAD3.MOD');
  TestLog(E <> '', 'fichier vide refus'#130' : ' + E);
  CopyHead('C:\ST\CASCADE.STM', 'D:\STBAD4.STM', 1168 + 4 * 1024);
  E := LoadModule('D:\STBAD4.STM');
  If E = '' Then Sum := SongSum(1, Rms, Clips);
  TestLog((E = '') And (Rms = 0), 'STM sans '#130'chantillons : ' + E + LoadMsg + ' (efficace ' + IStr(Rms) + ')');
  { 5. edition au clavier (touches simulees) }
  NewSong;
  View := vPat; EdPat := 0; EdRow := 0; EdChn := 0; EdCol := 0; Octave := 2; CurIns := 1; Skip := 1;
  TKey(Ord('z'), $2C); TKey(Ord('s'), $1F); TKey(Ord('q'), $10); TKey(Ord('1'), $02);
  TKey(kRight, 0); TKey(kRight, 0); TKey(kRight, 0); TKey(kRight, 0); TKey(kRight, 0);
  TKey(Ord('a'), $1E); TKey(Ord('6'), $07); TKey(Ord('0'), $0B);
  While TQHead < TQTail Do HandleKey(GetEvent(0));
  TestLog((Pat[0][0, 0].Note = 25) And (Pat[0][1, 0].Note = 26) And (Pat[0][2, 0].Note = 37) And
          (Pat[0][3, 0].Note = NoteCut) And (Pat[0][4, 0].Eff = 1) And (Pat[0][4, 0].Par = $60),
          'saisie au clavier : ' + CellStr(Pat[0][0, 0]) + ' | ' + CellStr(Pat[0][1, 0]) + ' | ' +
          CellStr(Pat[0][2, 0]) + ' | ' + CellStr(Pat[0][3, 0]) + ' | ' + CellStr(Pat[0][4, 0]));
  EdRow := 0; EdChn := 0;
  DoMenu(2, 0); EdRow := 2; DoMenu(2, 1); DoMenu(2, 4);
  EdChn := 1; EdRow := 10; DoMenu(2, 10); DoMenu(2, 8);
  EdRow := 10; DoMenu(2, 11);
  TestLog((Pat[0][10, 1].Note = 26) And (Pat[0][12, 1].Note = 37), 'bloc : copier, coller, transposer : ' +
          CellStr(Pat[0][10, 1]) + ' | ' + CellStr(Pat[0][12, 1]));
  { menus : Echap puis F (Fichier), fleches, Echap }
  TKey(kEsc, 0); TKey(Ord('f'), 0); TKey(kDown, 0); TKey(kEsc, 0); TKey(kEsc, 0);
  While TQHead < TQTail Do
  Begin
    HandleKey(GetEvent(0));
    DrawAll;
  End;
  TestLog((MenuOpen = -1) And Not MenuBar, 'menus au clavier');
  { Alt + lettre d'un menu (demande 204) : Alt+F ouvre Fichier, Alt+B
    passe a Bibliotheque, barre ouverte ; Alt+S depuis les samples ouvre
    Samples ; Echap ferme }
  View := vPat;
  HandleKey($100 + $21); K := MenuOpen;
  HandleKey($100 + $30); I := MenuOpen;
  HandleKey(kEsc); HandleKey(kEsc);
  View := vSmp;
  HandleKey($100 + $1F); E := IStr(MenuOpen);
  HandleKey(kEsc); HandleKey(kEsc);
  View := vPat;
  HandleKey($100 + $12); HandleKey($100 + $1E); HandleKey($100 + $19);
  TestLog((K = 0) And (I = 6) And (E = '5') And (MenuOpen = 4) And MenuBar,
          'Alt+F, Alt+B, Alt+S, Alt+E, Alt+A, Alt+P ouvrent leur menu : ' + IStr(K) + ' ' + IStr(I) + ' ' + E +
          ' ' + IStr(MenuOpen));
  MenuOpen := -1; MenuBar := False;
  For I := vPat To vHelp Do
  Begin
    View := I;
    If I = vLib Then OpenLibrary(0);
    DrawAll;
  End;
  TestLog(LibN > 0, 'biblioth'#138'que : ' + IStr(LibN) + ' entr'#130'e(s) dans ' + LibDir);
  View := vPat;
  { 6. fil de mixage (sans carte : position a l'horloge) }
  E := LoadModule('C:\ST\ETOILES.MOD');
  StartThread;
  TestLog(ThreadOn <> 0, 'fil de mixage lanc'#130);
  PlaySong(0, 0);
  Dummy := DosSleep(1500);
  K := CurSnap;
  TestLog((PlayMode = 1) And (Fed > 0) And (K >= 0), 'lecture par le fil : ' + IStr(Fed) + ' trames mix'#130'es, ' +
          IStr(Played) + ' jou'#130'es, ligne ' + IStr(SnRow[MaxL(K, 0)]));
  StopPlay;
  TestLog(PlayMode = 0, 'arr'#136't (F8)');
  SendReq(rqQuit, 0, 0, 0);
  ComOut('ST /TEST : fin, ' + IStr(TestFails) + ' echec(s)');
End;

Procedure PlayText(Name : String);
Var E, S : String; K, I, LastL : LongInt; Raw : Array[0..3] Of LongInt; Stop : Boolean;
Begin
  E := LoadModule(Name);
  If E <> '' Then
  Begin
    WriteLn('ST : ', E);
    Halt(1);
  End;
  WriteLn(ProgName, ' ', Version, ' - ', BaseName(Name));
  WriteLn('Titre : ', SongName, '   format : ', SongFmt, ', ', NChn, ' canaux, ', SongLen, ' ordres');
  If LoadMsg <> '' Then WriteLn(LoadMsg);
  WriteLn('Echap : arr'#136'ter.');
  StartThread;
  PlaySong(0, 0);
  If NoCard <> 0 Then WriteLn('Aucune carte son : lecture muette.');
  Stop := False; LastL := 0;
  Repeat
    Dummy := DosSleep(100);
    I := CurSnap;
    If I >= 0 Then
    Begin
      S := 'Ordre ' + IStr2(SnOrd[I]) + '/' + IStr2(SongLen) + '  pattern ' + IStr2(SnPat[I]) + '  ligne ' + IStr2(SnRow[I]) +
           '  ' + IStr(SnFrame[I] Div OutRate) + ' s   ';
      Write(#13, S);
      LastL := SnLoop[I];
    End;
    While KKbdRead(LongInt(@Raw), 0) = 1 Do
    Begin
      K := DecodeKey(Raw[0], Raw[1]);
      If (K = kEsc) Or (K = Ord('q')) Then Stop := True;
    End;
  Until Stop Or (LastL > 0) Or (PlayMode = 0);
  SendReq(rqQuit, 0, 0, 0);
  WriteLn;
  WriteLn('Fin.');
End;

Procedure WriteWav(Name, Dst : String);
Var E : String; F : File; Hd : Array[0..43] Of Byte; Tot, W : LongInt;

  Procedure PutL(O, V : LongInt);
  Begin
    Hd[O] := V And 255; Hd[O + 1] := (V Shr 8) And 255; Hd[O + 2] := (V Shr 16) And 255; Hd[O + 3] := (V Shr 24) And 255;
  End;

Begin
  E := LoadModule(Name);
  If E <> '' Then
  Begin
    WriteLn('ST : ', E);
    Halt(1);
  End;
  Assign(F, Dst);
  Rewrite(F, 1);
  If IOResult <> 0 Then
  Begin
    WriteLn('ST : cr'#130'ation impossible de ', Dst);
    Halt(1);
  End;
  FillChar(Hd, 44, 0);
  BlockWrite(F, Hd, 44, W);
  StartPlay(1, 0, 0, 0);
  Tot := 0;
  While (LoopCount = 0) And (SongEnded = 0) And (Tot < OutRate * 1800) Do
  Begin
    Fed := 0;
    Render(4410);
    BlockWrite(F, Ring, 4410 * 4, W);
    Tot := Tot + 4410;
  End;
  Hd[0] := Ord('R'); Hd[1] := Ord('I'); Hd[2] := Ord('F'); Hd[3] := Ord('F'); PutL(4, 36 + Tot * 4);
  Hd[8] := Ord('W'); Hd[9] := Ord('A'); Hd[10] := Ord('V'); Hd[11] := Ord('E');
  Hd[12] := Ord('f'); Hd[13] := Ord('m'); Hd[14] := Ord('t'); Hd[15] := 32; PutL(16, 16);
  Hd[20] := 1; Hd[22] := 2; PutL(24, OutRate); PutL(28, OutRate * 4); Hd[32] := 4; Hd[34] := 16;
  Hd[36] := Ord('d'); Hd[37] := Ord('a'); Hd[38] := Ord('t'); Hd[39] := Ord('a'); PutL(40, Tot * 4);
  Seek(F, 0);
  BlockWrite(F, Hd, 44, W);
  Close(F);
  If IOResult <> 0 Then ;
  WriteLn(BaseName(Name), ' -> ', Dst, ' : ', Tot Div OutRate, ' s');
End;

Var
  Ai, Mode : LongInt;
  Arg, Up, FileArg, File2 : String;

Begin
  FBuf := Nil; OBuf := Nil; TestMode := False; TestFails := 0;
  For Ai := 1 To MaxSmp Do
  Begin
    Smp[Ai].Data := Nil; Smp[Ai].Cap := 0;
  End;
  InitTables;
  NewSong;
  OutRate := 44100; HQ := 1; Sep := 60;
  Octave := 2; CurIns := 1; CurVol := NoVol; Skip := 1;
  View := vPat; PrevView := vPat; MenuOpen := -1; MenuBar := False; MenuSel := 0;
  ThreadOn := 0; StreamOn := 0; PlayMode := 0; SnHead := 0; ReqCmd := 0;
  FgLast := -1; MouH := 0; ConH := 0; ConTried := False;
  ClipW := 0; ClipH := 0; QuitReq := False; StatusMsg := '';
  ResetChannels;
  For Ai := 0 To MaxChn - 1 Do Muted[Ai] := False;
  Mode := 0; FileArg := ''; File2 := '';
  For Ai := 1 To ParamCount Do
  Begin
    Arg := ParamStr(Ai);
    Up := UpStr(Arg);
    If (Up = '/?') Or (Up = '-?') Or (Up = '/H') Or (Up = '--HELP') Then
    Begin
      ShowSyntax;
      Halt(0);
    End
    Else If Up = '/TEST' Then Mode := 1
    Else If Up = '/PLAY' Then Mode := 2
    Else If Up = '/WAV' Then Mode := 3
    Else If FileArg = '' Then FileArg := Arg
    Else File2 := Arg;
  End;
  If Mode = 1 Then
  Begin
    TestMode := True;
    RunTest;
    Halt(TestFails);
  End;
  If (FileArg <> '') And (ExtOf(FileArg) = '') And Not FileExists(FileArg) Then
  Begin
    If FileExists(FileArg + '.MOD') Then FileArg := FileArg + '.MOD'
    Else If FileExists(FileArg + '.STM') Then FileArg := FileArg + '.STM';
  End;
  If Mode = 2 Then
  Begin
    If FileArg = '' Then
    Begin
      WriteLn('ST /PLAY : fichier manquant.');
      Halt(1);
    End;
    PlayText(FileArg);
    Halt(0);
  End;
  If Mode = 3 Then
  Begin
    If File2 = '' Then
    Begin
      WriteLn('ST /WAV : fichier.MOD sortie.WAV');
      Halt(1);
    End;
    WriteWav(FileArg, File2);
    Halt(0);
  End;
  If FileArg <> '' Then
  Begin
    Up := LoadModule(FileArg);
    AfterLoad(Up);
    If Up <> '' Then FileArg := '';
  End
  Else If DirExists('C:\ST') Then
  Begin
    ChDir('C:\ST');
    If IOResult <> 0 Then ;
  End;
  EnsureText;
  CheckMode;
  FlushKeys;
  StartThread;
  If ThreadOn = 0 Then StatusMsg := 'Fil de mixage impossible : pas de son.';
  If FileArg <> '' Then
  Begin
    PlaySong(0, 0);
    View := vPlay;
  End
  Else If MdmAudioInfo(LongInt(@ZBuf), 200) = 0 Then StatusMsg := 'Aucune carte son : la lecture sera muette.';
  MainLoop;
  If ThreadOn <> 0 Then SendReq(rqQuit, 0, 0, 0);
  KbdReport(False);
  MouseDone;
  Fill(0, 0, ScrW - 1, ScrH - 1, 32, $07);
  ShownOk := False;
  Flush;
  CurOn := True; CurX := 0; CurY := 0; Flush;
End.
