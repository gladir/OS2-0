{ @author: Sylvain Maltais (support@gladir.com)
  @created: 2026
  @website(https://www.gladir.com/os2-0)
  @abstract(Target: OS2PC -COS2)
  @description: BACKUP - sauvegarde des fichiers d'un disque sur des
                disquettes ou sur un autre disque, au format BACKUP
                d'OS/2 et de DOS 3.3+ (fichiers CONTROL.nnn et
                BACKUP.nnn), relu par RESTORE.
}

{ BACKUP d'OS2-Zero
  =================

  Inspire de BACKUP.PAS de MSDOS-0 (meme auteur), mais le format simpliste
  BACKUP.DAT de MSDOS-0 n'est pas repris : ce programme ecrit le vrai
  format de BACKUP de DOS 3.3 et suivants, qui est aussi celui d'OS/2 1.x,
  2.x et Warp. Une sauvegarde faite ici se relit avec RESTORE d'OS2-Zero
  et, sur une disquette, avec le RESTORE d'un DOS ou d'un OS/2 d'origine.

  Syntaxe
  -------
    BACKUP [[unitesource:]chemin]nomfic [unitecible:] [/S] [/M] [/A]
           [/D:jj-mm-aa] [/T:hh:mm:ss] [/F:taille] [/L[:nomfich]]

    nomfic         fichiers a sauvegarder (caracteres generiques * et ?) ;
                   un nom de repertoire seul vaut repertoire\*.*
    unitecible:    A: (disquette) ou une unite de disque dur (D:, E:...) ;
                   par defaut A:
    /S             sauvegarder aussi les sous-repertoires
    /M             seulement les fichiers modifies depuis la derniere
                   sauvegarde (bit "archive" mis) ; le bit archive des
                   fichiers sauvegardes est ensuite efface
    /A             ajouter a la sauvegarde qui se trouve deja sur la cible
                   (derniere disquette du jeu) au lieu de l'effacer
    /D:jj-mm-aa    seulement les fichiers modifies a cette date ou apres
    /T:hh:mm:ss    seulement les fichiers modifies a cette heure ou apres
                   (avec /D : le jour indique par /D, a partir de cette
                   heure, et tous les jours suivants)
    /F:taille      formater chaque disquette cible : 360, 720, 1200, 1440
                   ou 2880 (Ko)
    /L[:nomfich]   tenir un journal (par defaut BACKUP.LOG a la racine de
                   l'unite source) ; le journal recoit la date et l'heure
                   de la sauvegarde puis, pour chaque fichier, le numero
                   de la disquette ou il commence et son chemin :
                     07-12-2026  14:05:31
                     001  \TRAVAIL\LETTRE.TXT

  Format des fichiers de sauvegarde (DOS 3.3+ et OS/2)
  ----------------------------------------------------
  Chaque disquette (ou le repertoire \BACKUP d'une unite de disque dur)
  recoit deux fichiers, nnn etant le numero de la disquette (001, 002...) :

  - BACKUP.nnn : le contenu des fichiers sauvegardes, mis bout a bout,
    sans rien entre eux. Un fichier trop gros pour la place qui reste est
    coupe : la suite va sur la disquette suivante (partie 2, 3...).
  - CONTROL.nnn : la description de ce que contient BACKUP.nnn :

    En-tete (139 octets) :
      0      octet  8Bh (longueur de l'en-tete)
      1      8 car. 'BACKUP  '
      9      octet  numero de la disquette (1, 2...)
      10     128 octets reserves (zeros)
      138    octet  FFh si c'est la derniere disquette du jeu, sinon 00h

    Puis, pour chaque repertoire, un bloc repertoire (70 octets) suivi de
    ses entrees de fichier :
      0      octet  46h (longueur du bloc)
      1      63 car. chemin du repertoire, sans unite ni "\" de tete
                    (ex. "TRAVAIL\LETTRES" ; vide pour la racine), complete
                    par des zeros
      64     mot    nombre d'entrees de fichier qui suivent le bloc
      66     dmot   deplacement du bloc repertoire suivant dans
                    CONTROL.nnn (FFFFFFFFh pour le dernier)

    Entree de fichier (34 octets) :
      0      octet  22h (longueur de l'entree)
      1      12 car. nom 8.3 ("LETTRE.TXT"), complete par des zeros
      13     octet  drapeaux : bit 0 derniere partie du fichier, bit 1
                    copie reussie (03h : fichier entier, ou derniere
                    partie ; 02h : partie suivie d'une autre sur la
                    disquette suivante)
      14     dmot   taille d'origine du fichier
      18     mot    numero de la partie (1, 2...)
      20     dmot   deplacement de la partie dans BACKUP.nnn
      24     dmot   longueur de la partie
      28     octet  attribut du fichier
      29     octet  reserve
      30     mot    heure de modification (format DOS)
      32     mot    date de modification (format DOS)

    Les valeurs sont en ordre Intel (octet de poids faible d'abord). Un
    repertoire n'a un bloc que s'il contient au moins un fichier
    sauvegarde ; avec /A, les nouveaux blocs sont ajoutes a la fin et le
    bloc qui etait le dernier pointe vers eux. Les noms qui ne sont pas au
    format 8.3 (noms longs de HPFS) ne peuvent pas entrer dans ce format :
    ces fichiers sont signales et ignores ; le chemin d'un repertoire est
    limite a 63 caracteres.

  Cible disquette (A:)
  --------------------
  Sous OS2-Zero, le noyau lit la disquette A: (FAT12) mais ne l'ecrit pas
  par le systeme de fichiers. BACKUP ecrit donc lui-meme le systeme de
  fichiers FAT12, en secteurs bruts, par l'acces direct au lecteur
  (KrnDiskCtl 20, comme FORMAT et Copie de disque) :
    1. le secteur 0 est lu (debits 500, 1000, 250 et 300 kbit/s essayes) ;
       son BPB donne la geometrie. Une disquette illisible ou sans BPB est
       formatee (pistes, puis secteur d'amorce, FAT et racine, avec les
       tables de DOS) a la taille du lecteur (type du CMOS) ; avec /F,
       chaque disquette est formatee a la taille demandee ;
    2. sans /A, la disquette est reinitialisee : FAT et repertoire racine
       vides (tous ses fichiers sont perdus), nom de volume
       "BACKUP  nnn" ;
       avec /A, la FAT et la racine sont relues, CONTROL.nnn est relu en
       memoire (la disquette doit etre la derniere du jeu : octet 138 =
       FFh) et BACKUP.nnn est prolonge (la fin de son dernier amas est
       relue puis reecrite) ;
    3. les donnees vont dans BACKUP.nnn, amas apres amas (FAT a 12 bits :
       l'entree n est aux octets n*3/2 et n*3/2+1 ; n pair : 12 bits de
       poids faible, n impair : 12 bits de poids fort), par blocs
       d'amas consecutifs (une piste au plus par appel au noyau) ;
       la place de CONTROL.nnn (qui grandit avec chaque entree) est
       toujours gardee libre ;
    4. quand la disquette est pleine : CONTROL.nnn est ecrit apres
       BACKUP.nnn, puis les deux copies de la FAT et la racine ; la
       disquette est "demontee" (KrnDiskCtl 20, sous-operation 4) pour que
       le noyau la relise : DIR A: montre alors les fichiers. BACKUP
       demande la disquette suivante et continue (un fichier peut etre
       coupe sur plusieurs disquettes).
  Le lecteur B: n'est pas gere par le noyau d'OS2-Zero.

  Cible disque dur
  ----------------
  Comme DOS et OS/2 : les fichiers vont dans le repertoire \BACKUP de
  l'unite cible (cree au besoin) : X:\BACKUP\BACKUP.001 et
  X:\BACKUP\CONTROL.001, ecrits par les routines de fichiers de Pascal.
  Sans /A, les fichiers deja presents dans X:\BACKUP sont effaces (apres
  confirmation). La place necessaire est verifiee avant (SYS0112 sans
  rien effacer si elle manque) ; si l'unite se remplit quand meme, la
  sauvegarde s'arrete (SYS0112) : un disque dur n'est pas change en
  cours de route.

  Autres regles
  -------------
  - l'unite source et l'unite cible doivent etre differentes ;
  - le journal en cours d'ecriture n'est pas sauvegarde ;
  - un fichier qui ne peut pas etre ouvert est signale et ignore ;
  - /M : le bit archive est efface par SetFAttr apres la copie de chaque
    fichier ; si l'unite source ne le permet pas (CD-ROM, disquette du
    noyau en lecture seule...), le nombre de fichiers concernes est
    affiche a la fin ;
  - les disquettes suivantes sont demandees par :
      Inserez la disquette de sauvegarde n<o> 2 dans l'unite A:
      Attention ! Tous les fichiers de cette disquette seront effaces.
      Appuyez sur une touche pour continuer...

  Codes de sortie (comme DOS) : 0 sauvegarde terminee, 1 aucun fichier a
  sauvegarder, 2 des fichiers n'ont pas pu etre lus, 3 abandon demande,
  4 erreur (unite, ecriture, syntaxe).
}

Program Backup;

{$R-,S-,I-}

Uses Crt, DOS;

Function KDisk(Op, P1, P2 : LongInt) : LongInt; External 'DOSCALLS' Name 'KrnDiskCtl';

Type
  PByte = ^Byte;

Const
  { formats de disquette : 0 360 Ko, 1 720 Ko, 2 1,2 Mo, 3 1,44 Mo, 4 2,88 Mo }
  FlCyl   : Array[0..4] Of LongInt = (40, 80, 80, 80, 80);
  FlSpt   : Array[0..4] Of LongInt = (9, 9, 15, 18, 36);
  FlMedia : Array[0..4] Of LongInt = ($FD, $F9, $F9, $F0, $F0);
  FlSpc   : Array[0..4] Of LongInt = (2, 2, 1, 1, 2);
  FlRoot  : Array[0..4] Of LongInt = (112, 112, 224, 224, 240);
  FlFat   : Array[0..4] Of LongInt = (2, 3, 7, 9, 9);
  FlRate  : Array[0..4] Of LongInt = (2, 2, 0, 0, 3);
  FlKb    : Array[0..4] Of LongInt = (360, 720, 1200, 1440, 2880);
  RateTry : Array[0..3] Of LongInt = (0, 3, 2, 1);

  CtlHdr  = 139;     { en-tete de CONTROL.nnn }
  DirBlk  = 70;      { bloc repertoire }
  FileEnt = 34;      { entree de fichier }
  StCap   = 18432;   { tampon d'ecriture : 36 secteurs }
  FatMax  = 8192;    { FAT : 16 secteurs au plus }
  RootMax = 16384;   { racine : 512 entrees au plus }
  BufSz   = 32768;

Var
  { options }
  OptS, OptM, OptA, OptLog : Boolean;
  OptD, OptT, OptF : LongInt;
  LogName : String;
  LogF : Text;
  LogOpen : Boolean;
  { source et cible }
  SrcDir, SrcPat : String;      { 'C:\TRAVAIL\' et '*.*' }
  TgtDrv : Char;
  TgtFloppy : Boolean;
  TgtDir : String;              { 'D:\BACKUP\' }
  DiskNo : LongInt;             { disquette en cours (1, 2...) }
  { CONTROL.nnn en memoire }
  Ctl : LongInt;
  CtlLen, CtlCap : LongInt;
  LastBlk : LongInt;            { dernier bloc repertoire (-1 : aucun) }
  CurDir : String;              { repertoire du bloc en cours }
  HasBlk : Boolean;
  BkLen : LongInt;              { longueur de BACKUP.nnn }
  { disque dur }
  BkFile : File;
  { disquette }
  Par : Array[0..7] Of LongInt;
  FSpt, FHeads, FRate, FTot, FKind : LongInt;
  FSpc, FRsvd, FNFats, FRootEnt, FFatSz, FRootLba, FDataLba, FNClus, FClus, FMedia : LongInt;
  FreeCnt : LongInt;
  BootBuf : Array[0..511] Of Byte;
  FatBuf  : Array[0..FatMax - 1] Of Byte;
  RootBuf : Array[0..RootMax - 1] Of Byte;
  StBuf   : Array[0..StCap - 1] Of Byte;
  StLba, StLen : LongInt;
  CwFirst, CwLast, CwLen : LongInt;   { chaine d'amas du fichier en cours d'ecriture }
  BkFirst : LongInt;
  { travail }
  Buf : Array[0..BufSz - 1] Of Byte;
  NFiles, NSkipped, NLong, NArch, NFound : LongInt;
  TotFound : LongInt;
  LogFull : String;
  Answer : String;

{ ----- outils ----- }

Function RdB(A : LongInt) : LongInt;
Var P : PByte;
Begin
  P := Pointer(A);
  RdB := P^;
End;

Procedure WrB(A, V : LongInt);
Var P : PByte;
Begin
  P := Pointer(A);
  P^ := V And $FF;
End;

Function RdW(A : LongInt) : LongInt;
Begin
  RdW := RdB(A) Or (RdB(A + 1) Shl 8);
End;

Procedure WrW(A, V : LongInt);
Begin
  WrB(A, V); WrB(A + 1, V Shr 8);
End;

Function RdL(A : LongInt) : LongInt;
Begin
  RdL := RdW(A) Or (RdW(A + 2) Shl 16);
End;

Procedure WrL(A, V : LongInt);
Begin
  WrW(A, V And $FFFF); WrW(A + 2, (V Shr 16) And $FFFF);
End;

Function UpS(S : String) : String;
Var I : LongInt;
Begin
  For I := 1 To Length(S) Do S[I] := UpCase(S[I]);
  UpS := S;
End;

Function IStr(V : LongInt) : String;
Var S : String;
Begin
  Str(V, S);
  IStr := S;
End;

Function Z2(V : LongInt) : String;
Var S : String;
Begin
  S := IStr(V);
  If Length(S) < 2 Then S := '0' + S;
  Z2 := S;
End;

Function Z3(V : LongInt) : String;
Var S : String;
Begin
  S := IStr(V);
  While Length(S) < 3 Do S := '0' + S;
  Z3 := S;
End;

Function Min(A, B : LongInt) : LongInt;
Begin
  If A < B Then Min := A Else Min := B;
End;

{ date et heure DOS d'aujourd'hui (date shl 16 or heure) }
Function NowDos : LongInt;
Var Y, Mo, D, W, H, Mi, Se, Hu : Word; DT : DateTime; T : LongInt;
Begin
  GetDate(Y, Mo, D, W);
  GetTime(H, Mi, Se, Hu);
  DT.Year := Y; DT.Month := Mo; DT.Day := D;
  DT.Hour := H; DT.Min := Mi; DT.Sec := Se;
  PackTime(DT, T);
  NowDos := T;
End;

Function DateStr(T : LongInt) : String;
Var D : LongInt;
Begin
  D := (T Shr 16) And $FFFF;
  DateStr := Z2(D And 31) + '-' + Z2((D Shr 5) And 15) + '-' + IStr((D Shr 9) + 1980);
End;

Function TimeStr(T : LongInt) : String;
Begin
  TimeStr := Z2((T Shr 11) And 31) + ':' + Z2((T Shr 5) And 63) + ':' + Z2((T And 31) * 2);
End;

{ "jj-mm-aa" ou "jj-mm-aaaa" (separateurs - / .) -> date DOS (-1 : erreur) }
Function ParseDate(S : String) : LongInt;
Var N : Array[0..2] Of LongInt; I, K : LongInt;
Begin
  ParseDate := -1;
  N[0] := 0; N[1] := 0; N[2] := 0; K := 0;
  For I := 1 To Length(S) Do
    If S[I] In ['0'..'9'] Then N[K] := N[K] * 10 + Ord(S[I]) - 48
    Else If (S[I] In ['-', '/', '.']) And (K < 2) Then Inc(K)
    Else Exit;
  If K <> 2 Then Exit;
  If N[2] < 80 Then N[2] := N[2] + 2000
  Else If N[2] < 100 Then N[2] := N[2] + 1900;
  If (N[0] < 1) Or (N[0] > 31) Or (N[1] < 1) Or (N[1] > 12) Or (N[2] < 1980) Or (N[2] > 2107) Then Exit;
  ParseDate := ((N[2] - 1980) Shl 9) Or (N[1] Shl 5) Or N[0];
End;

{ "hh:mm[:ss]" -> heure DOS (-1 : erreur) }
Function ParseTime(S : String) : LongInt;
Var N : Array[0..2] Of LongInt; I, K : LongInt;
Begin
  ParseTime := -1;
  N[0] := 0; N[1] := 0; N[2] := 0; K := 0;
  For I := 1 To Length(S) Do
    If S[I] In ['0'..'9'] Then N[K] := N[K] * 10 + Ord(S[I]) - 48
    Else If (S[I] In [':', '.']) And (K < 2) Then Inc(K)
    Else Exit;
  If (N[0] > 23) Or (N[1] > 59) Or (N[2] > 59) Then Exit;
  ParseTime := (N[0] Shl 11) Or (N[1] Shl 5) Or (N[2] Div 2);
End;

{ le nom tient-il en 8.3 ? }
Function Is83(N : String) : Boolean;
Var P, I : LongInt;
Begin
  Is83 := False;
  If (N = '') Or (Length(N) > 12) Then Exit;
  P := Pos('.', N);
  If P = 0 Then
  Begin
    If Length(N) > 8 Then Exit;
  End
  Else
  Begin
    If (P = 1) Or (P > 9) Or (Length(N) - P > 3) Then Exit;
    For I := P + 1 To Length(N) Do
      If N[I] = '.' Then Exit;
  End;
  For I := 1 To Length(N) Do
    If (N[I] = ' ') Or (N[I] = '+') Or (N[I] = ',') Or (N[I] = ';') Or (N[I] = '=') Or
       (N[I] = '[') Or (N[I] = ']') Then Exit;
  Is83 := True;
End;

{ comparaison avec caracteres generiques (* et ?), nom et extension
  separes comme sous DOS }
Function MatchPart(P, N : String) : Boolean;
Var I : LongInt;
Begin
  MatchPart := False;
  I := 1;
  While I <= Length(P) Do
  Begin
    If P[I] = '*' Then
    Begin
      MatchPart := True;
      Exit;
    End;
    If I > Length(N) Then
    Begin
      If P[I] <> '?' Then Exit;
    End
    Else If (P[I] <> '?') And (UpCase(P[I]) <> UpCase(N[I])) Then Exit;
    Inc(I);
  End;
  MatchPart := Length(N) <= Length(P);
End;

Function Match(P, N : String) : Boolean;
Var PB, PE, NB, NE : String; I : LongInt;
Begin
  I := Pos('.', P);
  If I > 0 Then
  Begin
    PB := Copy(P, 1, I - 1); PE := Copy(P, I + 1, 255);
  End
  Else
  Begin
    PB := P; PE := '';
  End;
  I := Pos('.', N);
  If I > 0 Then
  Begin
    NB := Copy(N, 1, I - 1); NE := Copy(N, I + 1, 255);
  End
  Else
  Begin
    NB := N; NE := '';
  End;
  Match := MatchPart(PB, NB) And MatchPart(PE, NE);
End;

Procedure Fatal(Const Msg : String; Code : LongInt);
Begin
  WriteLn(Msg);
  If LogOpen Then Close(LogF);
  If TgtFloppy Then KDisk(20, 4, 0);
  Halt(Code);
End;

{ une touche (les touches etendues donnent deux caracteres) }
Procedure WaitKey;
Var C : Char;
Begin
  C := ReadKey;
  If C = #0 Then C := ReadKey;
  If C = #3 Then Fatal('Sauvegarde abandonn'#130'e.', 3);
  WriteLn;
End;

Function AskYes(Const Q : String) : Boolean;
Begin
  Write(Q);
  ReadLn(Answer);
  Answer := UpS(Answer);
  AskYes := (Answer <> '') And ((Answer[1] = 'O') Or (Answer[1] = 'Y'));
End;

Function ErrText(R : LongInt) : String;
Begin
  Case R Of
    15 : ErrText := 'SYS0015: L''unit'#130' indiqu'#130'e n''est pas valide.';
    19 : ErrText := 'SYS0019: Le support est prot'#130'g'#130' en '#130'criture.';
    21 : ErrText := 'SYS0021: L''unit'#130' n''est pas pr'#136'te.';
    29 : ErrText := 'SYS0029: Erreur d'''#130'criture sur l''unit'#130' cible.';
    30 : ErrText := 'SYS0030: Erreur de lecture sur l''unit'#130' cible.';
    112 : ErrText := 'SYS0112: L''espace disque est insuffisant.';
  Else
    ErrText := 'Erreur ' + IStr(R) + ' sur l''unit'#130' cible.';
  End;
End;

{ ----- CONTROL.nnn en memoire ----- }

Procedure CtlRoom(N : LongInt);
Var P : Pointer; NC : LongInt;
Begin
  If CtlLen + N <= CtlCap Then Exit;
  NC := CtlCap * 2;
  If NC < 65536 Then NC := 65536;
  While NC < CtlLen + N Do NC := NC * 2;
  GetMem(P, NC);
  FillChar(P^, NC, 0);
  If Ctl <> 0 Then
  Begin
    Move(Pointer(Ctl)^, P^, CtlLen);
    FreeMem(Pointer(Ctl), CtlCap);
  End;
  Ctl := LongInt(P);
  CtlCap := NC;
End;

Procedure CtlInit(N : LongInt);
Var I : LongInt;
Begin
  CtlLen := 0;
  CtlRoom(CtlHdr);
  For I := 0 To CtlHdr - 1 Do WrB(Ctl + I, 0);
  WrB(Ctl, $8B);
  For I := 1 To 8 Do WrB(Ctl + I, Ord('BACKUP  '[I]));
  WrB(Ctl + 9, N);
  CtlLen := CtlHdr;
  LastBlk := -1;
  HasBlk := False;
  CurDir := '';
End;

{ nouveau bloc repertoire (chemin sans unite ni \ de tete) }
Procedure CtlDir(Const D : String);
Var I : LongInt;
Begin
  CtlRoom(DirBlk);
  For I := 0 To DirBlk - 1 Do WrB(Ctl + CtlLen + I, 0);
  WrB(Ctl + CtlLen, $46);
  For I := 1 To Length(D) Do
    If I <= 63 Then WrB(Ctl + CtlLen + I, Ord(D[I]));
  WrW(Ctl + CtlLen + 64, 0);
  WrL(Ctl + CtlLen + 66, -1);
  If LastBlk >= 0 Then WrL(Ctl + LastBlk + 66, CtlLen);
  LastBlk := CtlLen;
  CtlLen := CtlLen + DirBlk;
  CurDir := D;
  HasBlk := True;
End;

{ nouvelle entree de fichier dans le bloc en cours ; rend son deplacement }
Function CtlFile(Const N : String; Size, Part, Attr, T : LongInt) : LongInt;
Var I, E : LongInt;
Begin
  CtlRoom(FileEnt);
  E := CtlLen;
  For I := 0 To FileEnt - 1 Do WrB(Ctl + E + I, 0);
  WrB(Ctl + E, $22);
  For I := 1 To Length(N) Do WrB(Ctl + E + I, Ord(UpCase(N[I])));
  WrB(Ctl + E + 13, 0);
  WrL(Ctl + E + 14, Size);
  WrW(Ctl + E + 18, Part);
  WrL(Ctl + E + 20, BkLen);
  WrL(Ctl + E + 24, 0);
  WrB(Ctl + E + 28, Attr);
  WrW(Ctl + E + 30, T And $FFFF);
  WrW(Ctl + E + 32, (T Shr 16) And $FFFF);
  WrW(Ctl + LastBlk + 64, RdW(Ctl + LastBlk + 64) + 1);
  CtlLen := CtlLen + FileEnt;
  CtlFile := E;
End;

{ ----- disquette : acces direct (KrnDiskCtl 20) ----- }

Function FdIO(Wr : Boolean; Lba, N, Addr : LongInt) : LongInt;
Var K, R : LongInt;
Begin
  R := 0;
  While (R = 0) And (N > 0) Do
  Begin
    K := FSpt - Lba Mod FSpt;
    If K > N Then K := N;
    Par[0] := Lba; Par[1] := K; Par[2] := Addr;
    Par[3] := FSpt; Par[4] := FHeads; Par[5] := FRate;
    If Wr Then R := KDisk(20, 2, LongInt(@Par)) Else R := KDisk(20, 1, LongInt(@Par));
    Lba := Lba + K; N := N - K; Addr := Addr + K * 512;
  End;
  FdIO := R;
End;

Procedure FdMust(R : LongInt);
Begin
  If R <> 0 Then Fatal(ErrText(R), 4);
End;

Function KindOfKb(Kb : LongInt) : LongInt;
Var I : LongInt;
Begin
  KindOfKb := -1;
  For I := 0 To 4 Do
    If FlKb[I] = Kb Then KindOfKb := I;
End;

{ formats que le lecteur accepte (type du CMOS) }
Function KindAllowed(CmosType, Kind : LongInt) : Boolean;
Begin
  Case CmosType Of
    1 : KindAllowed := Kind = 0;
    2 : KindAllowed := (Kind = 0) Or (Kind = 2);
    3 : KindAllowed := Kind = 1;
    4 : KindAllowed := (Kind = 1) Or (Kind = 3);
    5, 6 : KindAllowed := (Kind = 1) Or (Kind = 3) Or (Kind = 4);
  Else
    KindAllowed := False;
  End;
End;

Function DefaultKb : LongInt;
Begin
  Case KDisk(20, 0, 0) Of
    1 : DefaultKb := 360;
    2 : DefaultKb := 1200;
    3 : DefaultKb := 720;
    5, 6 : DefaultKb := 2880;
  Else
    DefaultKb := 1440;
  End;
End;

{ variables du systeme de fichiers d'apres le BPB de BootBuf ; False si
  le BPB n'est pas celui d'une disquette FAT12 utilisable }
Function UseBpb : Boolean;
Var A, Bps, Tot, Sys : LongInt;
Begin
  UseBpb := False;
  A := LongInt(@BootBuf);
  Bps := RdW(A + 11);
  FSpc := RdB(A + 13);
  FRsvd := RdW(A + 14);
  FNFats := RdB(A + 16);
  FRootEnt := RdW(A + 17);
  Tot := RdW(A + 19);
  FMedia := RdB(A + 21);
  FFatSz := RdW(A + 22);
  If (Bps <> 512) Or (FSpc < 1) Or (FSpc > 8) Or (FRsvd < 1) Or (FNFats < 1) Or (FNFats > 2) Then Exit;
  If (FRootEnt < 16) Or (FRootEnt * 32 > RootMax) Or (FFatSz < 1) Or (FFatSz * 512 > FatMax) Then Exit;
  If (RdW(A + 24) < 8) Or (RdW(A + 24) > 36) Or (RdW(A + 26) < 1) Or (RdW(A + 26) > 2) Then Exit;
  If (Tot < 320) Or (Tot > 5760) Then Exit;
  FSpt := RdW(A + 24); FHeads := RdW(A + 26);
  FTot := Tot;
  FRootLba := FRsvd + FNFats * FFatSz;
  Sys := FRootLba + (FRootEnt * 32 + 511) Div 512;
  FDataLba := Sys;
  FNClus := (Tot - Sys) Div FSpc;
  If (FNClus < 16) Or (FNClus >= 4085) Then Exit;
  If (FNClus + 2) * 3 Div 2 + 2 > FFatSz * 512 Then Exit;
  FClus := FSpc * 512;
  UseBpb := True;
End;

{ lire le secteur 0 ; True s'il porte un BPB FAT12 de disquette }
Function FdProbe : Boolean;
Var I, R : LongInt;
Begin
  FdProbe := False;
  For I := 0 To 3 Do
  Begin
    FSpt := 18; FHeads := 2; FRate := RateTry[I];
    R := FdIO(False, 0, 1, LongInt(@BootBuf));
    If R = 0 Then
    Begin
      FdProbe := UseBpb;
      FKind := KindOfKb(FTot Div 2);
      If FKind >= 0 Then FRate := FlRate[FKind];
      Exit;
    End;
  End;
End;

{ formater les pistes, puis ecrire le secteur d'amorce (format Kind) }
Procedure FdFormat(Kind : LongInt);
Var C, H, R, A, I : LongInt; S : String;
Begin
  FKind := Kind;
  FSpt := FlSpt[Kind]; FHeads := 2; FRate := FlRate[Kind];
  WriteLn('Formatage de la disquette (', FlKb[Kind], ' Ko)...');
  For C := 0 To FlCyl[Kind] - 1 Do
  Begin
    For H := 0 To 1 Do
    Begin
      Par[0] := C; Par[1] := H; Par[2] := $F6;
      Par[3] := FSpt; Par[4] := FHeads; Par[5] := FRate;
      R := KDisk(20, 3, LongInt(@Par));
      FdMust(R);
    End;
    If (C Mod 10 = 9) Or (C = FlCyl[Kind] - 1) Then Write(#13, (C + 1) * 100 Div FlCyl[Kind], ' % format'#130's');
  End;
  WriteLn;
  A := LongInt(@BootBuf);
  FillChar(BootBuf, 512, 0);
  WrB(A, $EB); WrB(A + 1, $3C); WrB(A + 2, $90);
  S := 'OS2-ZERO';
  For I := 1 To 8 Do WrB(A + 2 + I, Ord(S[I]));
  WrW(A + 11, 512);
  WrB(A + 13, FlSpc[Kind]);
  WrW(A + 14, 1);
  WrB(A + 16, 2);
  WrW(A + 17, FlRoot[Kind]);
  WrW(A + 19, FlCyl[Kind] * 2 * FlSpt[Kind]);
  WrB(A + 21, FlMedia[Kind]);
  WrW(A + 22, FlFat[Kind]);
  WrW(A + 24, FlSpt[Kind]);
  WrW(A + 26, 2);
  WrB(A + 38, $29);
  WrL(A + 39, NowDos Xor $4F53325A);
  S := 'NO NAME    FAT12   ';
  For I := 1 To 19 Do WrB(A + 42 + I, Ord(S[I]));
  { code : afficher un message, attendre une touche, redemarrer }
  S := #$FA#$31#$C0#$8E#$D8#$8E#$D0#$BC#$00#$7C#$FB#$BE#$62#$7C#$AC#$0A#$C0#$74#$09#$B4#$0E#$BB#$07#$00#$CD#$10#$EB#$F2#$31#$C0#$CD#$16#$CD#$19;
  For I := 1 To Length(S) Do WrB(A + $3D + I, Ord(S[I]));
  S := 'Disquette de sauvegarde (OS2-Zero) : non amorcable.'#13#10'Changez de disquette et appuyez sur une touche.'#13#10;
  For I := 1 To Length(S) Do WrB(A + $61 + I, Ord(S[I]));
  WrW(A + 510, $AA55);
  FdMust(FdIO(True, 0, 1, A));
  If Not UseBpb Then Fatal('Format de disquette refus'#130'.', 4);
End;

{ FAT a 12 bits }
Function FatGet(N : LongInt) : LongInt;
Var O, V : LongInt;
Begin
  O := N * 3 Div 2;
  V := FatBuf[O] Or (FatBuf[O + 1] Shl 8);
  If Odd(N) Then FatGet := V Shr 4 Else FatGet := V And $FFF;
End;

Procedure FatSet(N, V : LongInt);
Var O : LongInt;
Begin
  O := N * 3 Div 2;
  If Odd(N) Then
  Begin
    FatBuf[O] := (FatBuf[O] And $0F) Or ((V Shl 4) And $F0);
    FatBuf[O + 1] := (V Shr 4) And $FF;
  End
  Else
  Begin
    FatBuf[O] := V And $FF;
    FatBuf[O + 1] := (FatBuf[O + 1] And $F0) Or ((V Shr 8) And $0F);
  End;
End;

Function ClusLba(C : LongInt) : LongInt;
Begin
  ClusLba := FDataLba + (C - 2) * FSpc;
End;

Procedure CountFree;
Var C : LongInt;
Begin
  FreeCnt := 0;
  For C := 2 To FNClus + 1 Do
    If FatGet(C) = 0 Then Inc(FreeCnt);
End;

{ un amas libre, de preference juste apres After ; il est relie a After }
Function AllocClus(After : LongInt) : LongInt;
Var C, I : LongInt;
Begin
  C := After + 1;
  If C < 2 Then C := 2;
  For I := 0 To FNClus - 1 Do
  Begin
    If C > FNClus + 1 Then C := 2;
    If FatGet(C) = 0 Then
    Begin
      FatSet(C, $FFF);
      If After >= 2 Then FatSet(After, C);
      Dec(FreeCnt);
      AllocClus := C;
      Exit;
    End;
    Inc(C);
  End;
  AllocClus := 0;
  Fatal(ErrText(112), 4);
End;

Procedure FreeChain(C : LongInt);
Var N, K : LongInt;
Begin
  K := 0;
  While (C >= 2) And (C <= FNClus + 1) And (K <= FNClus) Do
  Begin
    N := FatGet(C);
    FatSet(C, 0);
    Inc(FreeCnt);
    C := N;
    Inc(K);
  End;
End;

Procedure StFlush;
Begin
  If StLen > 0 Then FdMust(FdIO(True, StLba, (StLen + 511) Div 512, LongInt(@StBuf)));
  FillChar(StBuf, StCap, 0);
  StLen := 0;
End;

{ ajouter N octets (adresse Src) au fichier dont la chaine est Cw* }
Procedure CwWrite(Src, N : LongInt);
Var K, C, Off : LongInt;
Begin
  While N > 0 Do
  Begin
    Off := CwLen Mod FClus;
    If Off = 0 Then
    Begin
      C := AllocClus(CwLast);
      If CwFirst = 0 Then CwFirst := C;
      CwLast := C;
      If (StLen > 0) And ((StLen >= StCap) Or (StLba + StLen Div 512 <> ClusLba(C))) Then StFlush;
      If StLen = 0 Then StLba := ClusLba(C);
    End;
    K := FClus - Off;
    If K > N Then K := N;
    If K > StCap - StLen Then K := StCap - StLen;
    Move(Pointer(Src)^, StBuf[StLen], K);
    StLen := StLen + K;
    CwLen := CwLen + K;
    Src := Src + K;
    N := N - K;
  End;
End;

{ nom 8.3 d'une entree de la racine ('BACKUP  001') }
Function RootName(I : LongInt) : String;
Var S : String; J : LongInt;
Begin
  S := '';
  For J := 0 To 10 Do S := S + Chr(RootBuf[I * 32 + J]);
  RootName := S;
End;

Procedure RootSet(I : LongInt; Const N : String; Attr, First, Size, T : LongInt);
Var J, A : LongInt;
Begin
  A := LongInt(@RootBuf) + I * 32;
  For J := 0 To 31 Do WrB(A + J, 0);
  For J := 1 To 11 Do WrB(A + J - 1, Ord(N[J]));
  WrB(A + 11, Attr);
  WrW(A + 22, T And $FFFF);
  WrW(A + 24, (T Shr 16) And $FFFF);
  WrW(A + 26, First);
  WrL(A + 28, Size);
End;

Procedure FdWriteMeta;
Var I : LongInt;
Begin
  For I := 0 To FNFats - 1 Do
    FdMust(FdIO(True, FRsvd + I * FFatSz, FFatSz, LongInt(@FatBuf)));
  FdMust(FdIO(True, FRootLba, (FRootEnt * 32 + 511) Div 512, LongInt(@RootBuf)));
End;

{ disquette neuve du jeu : (formatage), FAT et racine vides, etiquette }
Procedure FdNewDisk;
Var Fmt : Boolean;
Begin
  Fmt := OptF > 0;
  If Not Fmt Then
    If Not FdProbe Then
    Begin
      WriteLn('La disquette n''est pas format'#130'e.');
      Fmt := True;
    End;
  If Fmt Then
  Begin
    If OptF > 0 Then FdFormat(KindOfKb(OptF)) Else FdFormat(KindOfKb(DefaultKb));
  End;
  FillChar(FatBuf, FatMax, 0);
  FillChar(RootBuf, RootMax, 0);
  FatSet(0, $F00 Or FMedia);
  FatSet(1, $FFF);
  RootSet(0, 'BACKUP  ' + Z3(DiskNo), 8, 0, 0, NowDos);
  CountFree;
  FdWriteMeta;
  CwFirst := 0; CwLast := 0; CwLen := 0;
  StLen := 0; FillChar(StBuf, StCap, 0);
End;

{ fichier de la racine (nom 'CONTROL 001') : indice, -1 si absent }
Function RootFind(Const N : String) : LongInt;
Var I : LongInt;
Begin
  RootFind := -1;
  For I := 0 To FRootEnt - 1 Do
    If (RootBuf[I * 32] <> 0) And (RootBuf[I * 32] <> $E5) And ((RootBuf[I * 32 + 11] And $18) = 0) Then
      If RootName(I) = N Then
      Begin
        RootFind := I;
        Exit;
      End;
End;

{ derniere disquette d'un jeu (/A) : relire FAT, racine et CONTROL.nnn }
Procedure FdAppendDisk;
Var I, C, K, Ix, Sz, Fst : LongInt; Nm : String; P : LongInt;
Begin
  If Not FdProbe Then Fatal('SYS0021: La disquette de l''unit'#130' A: n''est pas une disquette de sauvegarde.', 4);
  FdMust(FdIO(False, FRsvd, FFatSz, LongInt(@FatBuf)));
  FdMust(FdIO(False, FRootLba, (FRootEnt * 32 + 511) Div 512, LongInt(@RootBuf)));
  CountFree;
  Ix := -1; Nm := '';
  For I := 0 To FRootEnt - 1 Do
    If (RootBuf[I * 32] <> 0) And (RootBuf[I * 32] <> $E5) And ((RootBuf[I * 32 + 11] And $18) = 0) Then
      If Copy(RootName(I), 1, 8) = 'CONTROL ' Then
      Begin
        Ix := I; Nm := RootName(I);
      End;
  If Ix < 0 Then Fatal('Aucune sauvegarde sur la disquette de l''unit'#130' A: (CONTROL.nnn absent).', 4);
  Sz := RdL(LongInt(@RootBuf) + Ix * 32 + 28);
  Fst := RdW(LongInt(@RootBuf) + Ix * 32 + 26);
  If Sz < CtlHdr Then Fatal('CONTROL.' + Copy(Nm, 9, 3) + ' est endommag'#130'.', 4);
  { lire CONTROL.nnn amas par amas }
  CtlLen := 0;
  CtlRoom(Sz + FClus);
  C := Fst; K := 0; P := Ctl;
  While (K < Sz) And (C >= 2) And (C <= FNClus + 1) Do
  Begin
    FdMust(FdIO(False, ClusLba(C), FSpc, P));
    P := P + FClus; K := K + FClus;
    C := FatGet(C);
  End;
  If (K < Sz) Or (RdB(Ctl) <> $8B) Then Fatal('CONTROL.' + Copy(Nm, 9, 3) + ' est endommag'#130'.', 4);
  CtlLen := Sz;
  If RdB(Ctl + 138) <> $FF Then
    Fatal('Ce n''est pas la derni'#138're disquette de la sauvegarde. Ins'#130'rez la derni'#138're et recommencez.', 4);
  DiskNo := RdB(Ctl + 9);
  { dernier bloc repertoire }
  LastBlk := -1;
  I := CtlHdr; K := 0;
  While (I >= CtlHdr) And (I + DirBlk <= CtlLen) And (K < 100000) Do
  Begin
    LastBlk := I;
    I := RdL(Ctl + I + 66);
    Inc(K);
  End;
  HasBlk := False; CurDir := '';
  { CONTROL.nnn sera reecrit a la fin : ses amas sont liberes }
  FreeChain(Fst);
  RootBuf[Ix * 32] := $E5;
  { prolonger BACKUP.nnn }
  Ix := RootFind('BACKUP  ' + Z3(DiskNo));
  CwFirst := 0; CwLast := 0; CwLen := 0;
  StLen := 0; FillChar(StBuf, StCap, 0);
  If Ix >= 0 Then
  Begin
    Sz := RdL(LongInt(@RootBuf) + Ix * 32 + 28);
    C := RdW(LongInt(@RootBuf) + Ix * 32 + 26);
    CwFirst := C;
    K := 0;
    While (C >= 2) And (C <= FNClus + 1) And (K <= FNClus) Do
    Begin
      CwLast := C;
      C := FatGet(C);
      Inc(K);
    End;
    If CwFirst < 2 Then CwFirst := 0;
    CwLen := Sz;
    If (CwLen Mod FClus <> 0) And (CwLast >= 2) Then
    Begin
      StLba := ClusLba(CwLast);
      FdMust(FdIO(False, StLba, FSpc, LongInt(@StBuf)));
      StLen := CwLen Mod FClus;
      FillChar(StBuf[StLen], StCap - StLen, 0);
    End;
    RootBuf[Ix * 32] := $E5;
  End;
  BkLen := CwLen;
  WriteLn('Ajout '#133' la disquette de sauvegarde n'#248' ', DiskNo, '.');
End;

{ place libre pour BACKUP.nnn en gardant Need octets pour CONTROL.nnn }
Function FdSpace(Need : LongInt) : LongInt;
Var NC, P, S : LongInt;
Begin
  NC := (Need + FClus - 1) Div FClus;
  P := 0;
  If CwLen Mod FClus <> 0 Then P := FClus - CwLen Mod FClus;
  S := (FreeCnt - NC) * FClus + P;
  If FreeCnt < NC Then S := 0;
  FdSpace := S;
End;

{ fin d'une disquette : CONTROL.nnn, FAT, racine }
Procedure FdFinish(Last : Boolean);
Var T, I, Ix : LongInt;
Begin
  StFlush;
  BkFirst := CwFirst;
  BkLen := CwLen;
  If Last Then WrB(Ctl + 138, $FF) Else WrB(Ctl + 138, 0);
  CwFirst := 0; CwLast := 0; CwLen := 0;
  CwWrite(Ctl, CtlLen);
  StFlush;
  T := NowDos;
  { entrees de la racine : etiquette (deja la), BACKUP.nnn, CONTROL.nnn }
  For I := 0 To 1 Do
  Begin
    Ix := -1;
    For T := FRootEnt - 1 DownTo 1 Do
      If (RootBuf[T * 32] = 0) Or (RootBuf[T * 32] = $E5) Then Ix := T;
    If Ix < 0 Then Fatal('SYS0082: Le r'#130'pertoire racine de la disquette est plein.', 4);
    T := NowDos;
    If I = 0 Then RootSet(Ix, 'BACKUP  ' + Z3(DiskNo), $20, BkFirst, BkLen, T)
    Else RootSet(Ix, 'CONTROL ' + Z3(DiskNo), $20, CwFirst, CtlLen, T);
  End;
  FdWriteMeta;
  KDisk(20, 4, 0);
End;

{ ----- cible : disque dur ----- }

Procedure HdOpenNew;
Var SR : SearchRec; F : File;
Begin
  MkDir(Copy(TgtDir, 1, Length(TgtDir) - 1));
  If IOResult <> 0 Then;
  FindFirst(TgtDir + '*.*', AnyFile, SR);
  While DosError = 0 Do
  Begin
    If (SR.Attr And (Directory Or VolumeID)) = 0 Then
    Begin
      Assign(F, TgtDir + SR.Name);
      If (SR.Attr And ReadOnly) <> 0 Then SetFAttr(F, 0);
      Erase(F);
      If IOResult <> 0 Then;
    End;
    FindNext(SR);
  End;
  FindClose(SR);
  Assign(BkFile, TgtDir + 'BACKUP.' + Z3(DiskNo));
  Rewrite(BkFile, 1);
  If IOResult <> 0 Then Fatal('SYS0003: Impossible de cr'#130'er ' + TgtDir + 'BACKUP.' + Z3(DiskNo), 4);
  BkLen := 0;
  CtlInit(DiskNo);
End;

Function HdAppend : Boolean;
Var F : File; Sz, Got, I, K : LongInt;
Begin
  HdAppend := False;
  Assign(F, TgtDir + 'CONTROL.001');
  FileMode := 0;
  Reset(F, 1);
  FileMode := 2;
  If IOResult <> 0 Then Exit;
  Sz := FileSize(F);
  CtlLen := 0;
  CtlRoom(Sz + 16);
  BlockRead(F, Pointer(Ctl)^, Sz, Got);
  Close(F);
  If (Got <> Sz) Or (Sz < CtlHdr) Or (RdB(Ctl) <> $8B) Then Fatal(TgtDir + 'CONTROL.001 est endommag'#130'.', 4);
  CtlLen := Sz;
  DiskNo := 1;
  LastBlk := -1;
  I := CtlHdr; K := 0;
  While (I >= CtlHdr) And (I + DirBlk <= CtlLen) And (K < 100000) Do
  Begin
    LastBlk := I;
    I := RdL(Ctl + I + 66);
    Inc(K);
  End;
  HasBlk := False; CurDir := '';
  Assign(BkFile, TgtDir + 'BACKUP.001');
  Reset(BkFile, 1);
  If IOResult <> 0 Then Fatal('SYS0002: ' + TgtDir + 'BACKUP.001 est introuvable.', 4);
  BkLen := FileSize(BkFile);
  Seek(BkFile, BkLen);
  HdAppend := True;
End;

Procedure HdFinish;
Var F : File; W : LongInt;
Begin
  Close(BkFile);
  WrB(Ctl + 138, $FF);
  Assign(F, TgtDir + 'CONTROL.' + Z3(DiskNo));
  Rewrite(F, 1);
  BlockWrite(F, Pointer(Ctl)^, CtlLen, W);
  Close(F);
  If (IOResult <> 0) Or (W <> CtlLen) Then Fatal(ErrText(29), 4);
End;

{ ----- cible : operations communes ----- }

Function TgtSpace(Need : LongInt) : LongInt;
Var F : LongInt;
Begin
  If TgtFloppy Then TgtSpace := FdSpace(Need)
  Else
  Begin
    F := DiskFree(Ord(TgtDrv) - 64) - Need - 65536;
    If F < 0 Then F := 0;
    TgtSpace := F;
  End;
End;

Procedure TgtWrite(Src, N : LongInt);
Var W : LongInt;
Begin
  If TgtFloppy Then CwWrite(Src, N)
  Else
  Begin
    BlockWrite(BkFile, Pointer(Src)^, N, W);
    If (IOResult <> 0) Or (W <> N) Then Fatal(ErrText(29), 4);
  End;
  BkLen := BkLen + N;
End;

Procedure InsertPrompt(N : LongInt);
Begin
  WriteLn;
  WriteLn('Ins'#130'rez la disquette de sauvegarde n'#248' ', N, ' dans l''unit'#130' A:');
  WriteLn('Attention ! Tous les fichiers de cette disquette seront effac'#130's.');
  Write('Appuyez sur une touche pour continuer...');
  WaitKey;
End;

{ disquette pleine : la terminer et passer a la suivante }
Procedure NextDisk;
Begin
  If Not TgtFloppy Then Fatal(ErrText(112), 4);
  FdFinish(False);
  Inc(DiskNo);
  InsertPrompt(DiskNo);
  CtlInit(DiskNo);
  BkLen := 0;
  FdNewDisk;
  WriteLn('*** Sauvegarde sur la disquette n'#248' ', DiskNo, ' ***');
End;

{ ----- sauvegarde d'un fichier ----- }

Procedure LogLine(Const S : String);
Begin
  If LogOpen Then WriteLn(LogF, S);
End;

Procedure DoFile(Const Dir, RelDir, Name : String; Attr, T, Size : LongInt);
Var F : File; E, Rem, Part, Sp, K, Got, StartDisk, Need : LongInt; Ok : Boolean;
Begin
  Assign(F, Dir + Name);
  FileMode := 0;
  Reset(F, 1);
  FileMode := 2;
  If IOResult <> 0 Then
  Begin
    WriteLn('SYS0032: Impossible d''ouvrir ', Dir + Name, ' : fichier ignor'#130'.');
    Inc(NSkipped);
    Exit;
  End;
  Size := FileSize(F);
  Need := CtlLen + FileEnt;
  If (Not HasBlk) Or (CurDir <> RelDir) Then Need := Need + DirBlk;
  Sp := TgtSpace(Need);
  If (Sp <= 0) Or ((Size > 0) And (Sp < 512) And (Size > Sp)) Then NextDisk;
  If (Not HasBlk) Or (CurDir <> RelDir) Then CtlDir(RelDir);
  StartDisk := DiskNo;
  WriteLn('\', RelDir, Copy('\', 1, Ord(RelDir <> '')), Name);
  Part := 1;
  E := CtlFile(Name, Size, Part, Attr, T);
  Rem := Size;
  Ok := True;
  While Ok And (Rem > 0) Do
  Begin
    Sp := TgtSpace(CtlLen);
    If Sp <= 0 Then
    Begin
      WrB(Ctl + E + 13, 2);
      NextDisk;
      CtlDir(RelDir);
      Inc(Part);
      E := CtlFile(Name, Size, Part, Attr, T);
    End
    Else
    Begin
      K := Min(Min(Rem, Sp), BufSz);
      BlockRead(F, Buf, K, Got);
      If (IOResult <> 0) Or (Got <> K) Then
      Begin
        WriteLn('SYS0030: Erreur de lecture dans ', Dir + Name, '.');
        Ok := False;
        If Got > 0 Then
        Begin
          TgtWrite(LongInt(@Buf), Got);
          WrL(Ctl + E + 24, RdL(Ctl + E + 24) + Got);
        End;
      End
      Else
      Begin
        TgtWrite(LongInt(@Buf), K);
        WrL(Ctl + E + 24, RdL(Ctl + E + 24) + K);
        Rem := Rem - K;
      End;
    End;
  End;
  Close(F);
  If Ok Then WrB(Ctl + E + 13, 3) Else
  Begin
    WrB(Ctl + E + 13, 1);
    Inc(NSkipped);
  End;
  LogLine(Z3(StartDisk) + '  \' + RelDir + Copy('\', 1, Ord(RelDir <> '')) + Name);
  Inc(NFiles);
  If Ok And OptM And ((Attr And Archive) <> 0) Then
  Begin
    SetFAttr(F, Attr And $27 And Not Archive);
    If IOResult <> 0 Then Inc(NArch);
  End;
End;

{ ce fichier est-il retenu par les options ? }
Function Wanted(Attr, T : LongInt) : Boolean;
Var D, H : LongInt;
Begin
  Wanted := False;
  If (Attr And (Directory Or VolumeID)) <> 0 Then Exit;
  If OptM And ((Attr And Archive) = 0) Then Exit;
  D := (T Shr 16) And $FFFF;
  H := T And $FFFF;
  If (OptD >= 0) And (D < OptD) Then Exit;
  If OptT >= 0 Then
  Begin
    If OptD >= 0 Then
    Begin
      If (D = OptD) And (H < OptT) Then Exit;
    End
    Else If H < OptT Then Exit;
  End;
  Wanted := True;
End;

{ parcours : Dir = 'C:\TRAVAIL\' ; Count : seulement compter }
Procedure Walk(Const Dir : String; Count : Boolean);
Var SR : SearchRec; Rel : String;
Begin
  Rel := Copy(Dir, 4, Length(Dir) - 4);
  FindFirst(Dir + '*.*', AnyFile, SR);
  While DosError = 0 Do
  Begin
    If Match(SrcPat, SR.Name) And Wanted(SR.Attr, SR.Time) And (UpS(Dir + SR.Name) <> LogFull) Then
    Begin
      If Not Is83(SR.Name) Then
      Begin
        If Not Count Then
        Begin
          WriteLn('Nom long ignor'#130' (le format BACKUP n''admet que les noms 8.3) : ', Dir + SR.Name);
          Inc(NLong);
        End;
      End
      Else If Length(Rel) > 63 Then
      Begin
        If Not Count Then
        Begin
          WriteLn('Chemin trop long ignor'#130' (63 caract'#138'res au plus) : ', Dir + SR.Name);
          Inc(NLong);
        End;
      End
      Else If Count Then
      Begin
        Inc(NFound);
        TotFound := TotFound + SR.Size;
      End
      Else DoFile(Dir, UpS(Rel), UpS(SR.Name), SR.Attr, SR.Time, SR.Size);
    End;
    FindNext(SR);
  End;
  FindClose(SR);
  If OptS Then
  Begin
    FindFirst(Dir + '*.*', AnyFile, SR);
    While DosError = 0 Do
    Begin
      If ((SR.Attr And Directory) <> 0) And (SR.Name <> '.') And (SR.Name <> '..') Then
        Walk(Dir + SR.Name + '\', Count);
      FindNext(SR);
    End;
    FindClose(SR);
  End;
End;

{ ----- aide et arguments ----- }

Procedure Help;
Begin
  WriteLn('BACKUP - sauvegarde des fichiers sur des disquettes ou sur un autre disque');
  WriteLn;
  WriteLn('Syntaxe : BACKUP [[unit'#130'source:]chemin]nomfic [unit'#130'cible:] [/S] [/M] [/A]');
  WriteLn('                 [/D:jj-mm-aa] [/T:hh:mm:ss] [/F:taille] [/L[:nomfich]]');
  WriteLn;
  WriteLn('  nomfic        fichiers '#133' sauvegarder (* et ? admis ; un r'#130'pertoire seul');
  WriteLn('                vaut r'#130'pertoire\*.*)');
  WriteLn('  unit'#130'cible:   A: (disquette) ou unit'#130' de disque dur (fichiers dans \BACKUP) ;');
  WriteLn('                par d'#130'faut A:');
  WriteLn('  /S            sauvegarder aussi les sous-r'#130'pertoires');
  WriteLn('  /M            seulement les fichiers modifi'#130's depuis la derni'#138're sauvegarde');
  WriteLn('                (bit archive), dont le bit archive est ensuite effac'#130);
  WriteLn('  /A            ajouter '#133' la sauvegarde existante (derni'#138're disquette du jeu)');
  WriteLn('                au lieu d''effacer la cible');
  WriteLn('  /D:jj-mm-aa   seulement les fichiers modifi'#130's '#133' cette date ou apr'#138's');
  WriteLn('  /T:hh:mm:ss   seulement les fichiers modifi'#130's '#133' cette heure ou apr'#138's');
  WriteLn('                (avec /D : '#133' partir de cette heure le jour indiqu'#130')');
  WriteLn('  /F:taille     formater les disquettes cibles : 360, 720, 1200, 1440 ou 2880');
  WriteLn('                (une disquette non format'#130'e est toujours format'#130'e)');
  WriteLn('  /L[:nomfich]  journal de la sauvegarde (par d'#130'faut BACKUP.LOG '#133' la racine');
  WriteLn('                de l''unit'#130' source)');
  WriteLn;
  WriteLn('Format : fichiers BACKUP.nnn et CONTROL.nnn de DOS 3.3+ et d''OS/2, relus');
  WriteLn('par RESTORE. Une disquette pleine est compl'#130't'#130'e par la suivante.');
End;

Procedure Syntax;
Begin
  WriteLn('SYS1003: La syntaxe de la commande est incorrecte.');
  WriteLn('Tapez BACKUP /? pour l''aide.');
  Halt(4);
End;

Var
  I, Code : LongInt;
  A, U, Src : String;
  SR : SearchRec;
  CurD : String;
  TgtSet, LogOld : Boolean;

Begin
  OptS := False; OptM := False; OptA := False; OptLog := False;
  OptD := -1; OptT := -1; OptF := 0;
  LogName := ''; LogOpen := False;
  Src := ''; TgtSet := False; TgtDrv := 'A';
  TgtFloppy := False;
  Ctl := 0; CtlCap := 0; CtlLen := 0;
  NFiles := 0; NSkipped := 0; NLong := 0; NArch := 0; NFound := 0; TotFound := 0;
  For I := 1 To ParamCount Do
  Begin
    A := ParamStr(I);
    U := UpS(A);
    If (U = '/?') Or (U = '-?') Or (U = '/H') Then
    Begin
      Help;
      Halt(0);
    End
    Else If U = '/S' Then OptS := True
    Else If U = '/M' Then OptM := True
    Else If U = '/A' Then OptA := True
    Else If Copy(U, 1, 3) = '/D:' Then
    Begin
      OptD := ParseDate(Copy(U, 4, 255));
      If OptD < 0 Then
      Begin
        WriteLn('SYS0087: Date incorrecte : ', Copy(A, 4, 255), ' (format jj-mm-aa).');
        Halt(4);
      End;
    End
    Else If Copy(U, 1, 3) = '/T:' Then
    Begin
      OptT := ParseTime(Copy(U, 4, 255));
      If OptT < 0 Then
      Begin
        WriteLn('SYS0087: Heure incorrecte : ', Copy(A, 4, 255), ' (format hh:mm:ss).');
        Halt(4);
      End;
    End
    Else If Copy(U, 1, 3) = '/F:' Then
    Begin
      Val(Copy(U, 4, 255), OptF, Code);
      If KindOfKb(OptF) < 0 Then
      Begin
        WriteLn('SYS0087: Taille de disquette incorrecte : ', Copy(A, 4, 255), ' (360, 720, 1200, 1440 ou 2880).');
        Halt(4);
      End;
    End
    Else If U = '/F' Then OptF := DefaultKb
    Else If U = '/L' Then OptLog := True
    Else If Copy(U, 1, 3) = '/L:' Then
    Begin
      OptLog := True;
      LogName := Copy(A, 4, 255);
    End
    Else If (U <> '') And (U[1] = '/') Then
    Begin
      WriteLn('SYS0087: Param'#138'tre incorrect : ', A);
      Halt(4);
    End
    Else If Src = '' Then Src := A
    Else If (Not TgtSet) And (Length(U) = 2) And (U[2] = ':') And (U[1] In ['A'..'Z']) Then
    Begin
      TgtDrv := U[1];
      TgtSet := True;
    End
    Else Syntax;
  End;
  If Src = '' Then Syntax;
  { source : unite, repertoire, motif }
  GetDir(0, CurD);
  Src := UpS(Src);
  If (Length(Src) = 2) And (Src[2] = ':') Then Src := Src + '\';
  Src := FExpand(Src);
  If (Pos('*', Src) = 0) And (Pos('?', Src) = 0) Then
  Begin
    If Src[Length(Src)] = '\' Then Src := Src + '*.*'
    Else
    Begin
      FindFirst(Src, AnyFile, SR);
      If (DosError = 0) And ((SR.Attr And Directory) <> 0) Then Src := Src + '\*.*';
      FindClose(SR);
    End;
  End;
  I := Length(Src);
  While (I > 0) And (Src[I] <> '\') Do Dec(I);
  SrcDir := Copy(Src, 1, I);
  SrcPat := Copy(Src, I + 1, 255);
  If (Length(SrcDir) < 3) Or (SrcDir[2] <> ':') Or (SrcPat = '') Then Syntax;
  FindFirst(SrcDir + '*.*', AnyFile, SR);
  I := DosError;
  FindClose(SR);
  If (I <> 0) And (I <> 18) Then
  Begin
    WriteLn('SYS0003: Le chemin d''acc'#138's ', SrcDir, ' est introuvable.');
    Halt(4);
  End;
  If SrcDir[1] = TgtDrv Then
  Begin
    WriteLn('SYS0087: L''unit'#130' source et l''unit'#130' cible doivent '#136'tre diff'#130'rentes.');
    Halt(4);
  End;
  { cible }
  If TgtDrv = 'B' Then
  Begin
    WriteLn('SYS0015: L''unit'#130' B: n''est pas g'#130'r'#130'e par OS2-Zero (seul le lecteur A: l''est).');
    Halt(4);
  End;
  TgtFloppy := TgtDrv = 'A';
  If TgtFloppy Then
  Begin
    If KDisk(20, 0, 0) <= 0 Then
    Begin
      WriteLn(ErrText(15));
      Halt(4);
    End;
    If (OptF > 0) And Not KindAllowed(KDisk(20, 0, 0), KindOfKb(OptF)) Then
    Begin
      WriteLn('Le format demand'#130' ne peut pas '#136'tre utilis'#130' sur cette unit'#130' de disque !');
      Halt(4);
    End;
  End
  Else
  Begin
    If DiskSize(Ord(TgtDrv) - 64) <= 0 Then
    Begin
      WriteLn(ErrText(15));
      Halt(4);
    End;
    TgtDir := TgtDrv + ':\BACKUP\';
  End;
  { journal }
  LogFull := '';
  If OptLog Then
  Begin
    If LogName = '' Then LogName := SrcDir[1] + ':\BACKUP.LOG';
    LogName := UpS(FExpand(LogName));
    LogFull := LogName;
  End;
  { compter les fichiers avant de toucher a la cible }
  Walk(SrcDir, True);
  If NFound = 0 Then
  Begin
    WriteLn('Aucun fichier '#133' sauvegarder (', SrcDir + SrcPat, ').');
    Halt(1);
  End;
  WriteLn(NFound, ' fichier(s) '#133' sauvegarder, ', TotFound, ' octets.');
  { disque dur : pas de changement de support, la place doit suffire }
  If (Not TgtFloppy) And (Not OptA) And (TotFound + NFound * 104 + 65536 > DiskFree(Ord(TgtDrv) - 64)) Then
  Begin
    FindFirst(TgtDir + '*.*', AnyFile, SR);
    I := 0;
    While DosError = 0 Do
    Begin
      If (SR.Attr And (Directory Or VolumeID)) = 0 Then I := I + SR.Size;
      FindNext(SR);
    End;
    FindClose(SR);
    If TotFound + NFound * 104 + 65536 > DiskFree(Ord(TgtDrv) - 64) + I Then
    Begin
      WriteLn(ErrText(112));
      WriteLn('Il faut ', TotFound + NFound * 104, ' octets sur l''unit'#130' ', TgtDrv, ': (', DiskFree(Ord(TgtDrv) - 64) + I, ' disponibles).');
      Halt(4);
    End;
  End;
  { preparer la cible }
  DiskNo := 1;
  If TgtFloppy Then
  Begin
    If OptA Then
    Begin
      WriteLn('Ins'#130'rez la derni'#138're disquette de sauvegarde dans l''unit'#130' A:');
      Write('Appuyez sur une touche pour continuer...');
      WaitKey;
      FdAppendDisk;
    End
    Else
    Begin
      WriteLn('Ins'#130'rez la disquette de sauvegarde n'#248' 1 dans l''unit'#130' A:');
      WriteLn('Attention ! Tous les fichiers de la disquette de l''unit'#130' A: seront effac'#130's.');
      If Not AskYes('Voulez-vous continuer (O/N) ? ') Then
      Begin
        WriteLn('Sauvegarde abandonn'#130'e.');
        Halt(3);
      End;
      CtlInit(1);
      BkLen := 0;
      FdNewDisk;
    End;
  End
  Else
  Begin
    If OptA Then
    Begin
      If Not HdAppend Then
      Begin
        WriteLn('Pas de sauvegarde dans ', TgtDir, ' : une nouvelle sauvegarde est cr'#130#130'e.');
        HdOpenNew;
      End
      Else WriteLn('Ajout '#133' la sauvegarde de ', TgtDir, '.');
    End
    Else
    Begin
      WriteLn('Attention ! Les fichiers du r'#130'pertoire ', TgtDir, ' seront effac'#130's.');
      If Not AskYes('Voulez-vous continuer (O/N) ? ') Then
      Begin
        WriteLn('Sauvegarde abandonn'#130'e.');
        Halt(3);
      End;
      HdOpenNew;
    End;
  End;
  { journal ouvert apres le comptage : il n'est pas sauvegarde }
  If OptLog Then
  Begin
    Assign(LogF, LogName);
    Append(LogF);
    LogOld := IOResult = 0;
    If Not LogOld Then Rewrite(LogF);
    If IOResult = 0 Then
    Begin
      LogOpen := True;
      If LogOld Then WriteLn(LogF);
      WriteLn(LogF, DateStr(NowDos), '  ', TimeStr(NowDos));
    End
    Else WriteLn('Impossible d''ouvrir le journal ', LogName, '.');
  End;
  WriteLn('*** Sauvegarde des fichiers de l''unit'#130' ', SrcDir[1], ': ***');
  If TgtFloppy Then WriteLn('*** Sur la disquette n'#248' ', DiskNo, ' ***');
  Walk(SrcDir, False);
  If TgtFloppy Then FdFinish(True) Else HdFinish;
  If LogOpen Then Close(LogF);
  WriteLn;
  Write(NFiles, ' fichier(s) sauvegard'#130'(s)');
  If TgtFloppy Then Write(' sur ', DiskNo, ' disquette(s)') Else Write(' dans ', TgtDir);
  WriteLn('.');
  If NLong > 0 Then WriteLn(NLong, ' fichier(s) ignor'#130'(s) : nom long ou chemin trop long.');
  If NArch > 0 Then WriteLn('Le bit archive de ', NArch, ' fichier(s) n''a pas pu '#136'tre effac'#130' (unit'#130' source en lecture seule ?).');
  If OptLog And LogOpen Then WriteLn('Journal : ', LogName);
  If NSkipped > 0 Then Halt(2);
  Halt(0);
End.
