{ @author: Sylvain Maltais (support@gladir.com)
  @created: 2026
  @website(https://www.gladir.com/os2-0)
  @abstract(Target: OS2PC -COS2)
  @description: GAMERS.DLL de OS2-Zero : point central des statistiques de
                jeu du joueur courant (parties, meilleurs pointages, temps de
                jeu, trophees d'or, d'argent et de bronze, jeux ou ils ont ete
                gagnes), partagee par les jeux, le bureau (dossier Jeux) et
                l'application Statistiques de jeu.
}

Library GAMERS;

{$IMAGEBASE $00800000}
{$R-,S-,I-}

{ Compilation : OS2PC GAMERS.PAS   (produit GAMERS.DLL)

  Role
  ----
  GAMERS.DLL garde, pour chaque joueur du systeme, les statistiques de
  tous les jeux d'OS2-Zero : nombre de lancements (depuis le dossier Jeux
  du bureau), parties jouees, gagnees et perdues, meilleur et dernier
  pointage, total des points, temps de jeu, et la liste des trophees
  (or, argent, bronze) avec le jeu, la date, le pointage et la raison.
  C'est le point central : les jeux y inscrivent leurs resultats, le
  bureau (PMSHELL) y lit le nombre de trophees pour la banderole du
  dossier Jeux, et l'application Statistiques de jeu (GAMESTAT.EXE) y lit
  tout le detail, change de joueur, exporte et importe.

  Residence en memoire
  --------------------
  Le noyau d'OS2-Zero charge une DLL une seule fois, dans la region des
  DLL (00800000h-00FFFFFFh) vue a la meme adresse par tous les processus,
  et ne la decharge jamais (FreeLibrary/DosFreeModule la laissent en
  place). Une fois chargee (par un jeu, par le bureau a l'ouverture du
  dossier Jeux ou par GAMESTAT), GAMERS.DLL reste donc en memoire jusqu'a
  l'arret du systeme, et ses variables sont communes a tous les
  programmes : un trophee gagne dans un jeu apparait tout de suite dans la
  banderole du dossier Jeux (GmSerial change a chaque modification). Le
  code des DLL n'est pas preempte : deux programmes ne peuvent pas
  modifier les donnees en meme temps.

  Fichier
  -------
  Les donnees sont lues au premier appel et ecrites apres chaque
  modification dans C:\GAMERS.DAT ; si C: est en lecture seule (CD-ROM en
  direct), dans D:\GAMERS.DAT (disque virtuel). SET GAMERS=chemin dans
  CONFIG.SYS choisit un autre fichier. Format binaire : en-tete 'GMRS',
  version, puis les tables (joueurs, jeux, trophees) telles quelles.

  Exportation / importation (texte ASCII, lignes CR LF) :
    ; commentaire
    [GAMERS 1]
    JOUEUR=nom
    JEU=nom|lancements|jouees|gagnees|perdues|meilleur|dernier|total|
        secondes|or|argent|bronze|premiere date|derniere date|heure|
        date du meilleur                            (une seule ligne)
    TROPHEE=jeu|medaille (1 or, 2 argent, 3 bronze)|date|heure|pointage|
            raison                                  (une seule ligne)
  Les dates sont AAAAMMJJ, les heures HHMM. L'importation ajoute au
  joueur courant (fusion : compteurs additionnes, meilleur pointage
  garde, trophees deja presents ignores) ou remplace ses donnees.

  Interface (exportee par nom ; parametres et resultats LongInt ; les
  chaines sont ASCIIZ) :
    GmVersion                         version de l'interface (1)
    GmSerial                          compteur de modifications
    GmPlayer(PBuf, Cb)                nom du joueur courant ; rend son numero
    GmSetPlayer(PNom)                 choisit (ou cree) le joueur ; rend son numero, -1 si plein
    GmPlayerCount                     nombre de joueurs
    GmPlayerName(I, PBuf, Cb)         nom du joueur I ; 0 si I n'existe pas
    GmRenamePlayer(I, PNom)           renomme le joueur I
    GmDeletePlayer(I)                 supprime le joueur I et ses donnees
    GmLaunched(PJeu)                  un lancement de plus (bureau)
    GmGameStart(PJeu)                 debut d'une partie ; rend l'identifiant du jeu
    GmGameEnd(Id, Pointage, Res, Sec) fin de partie (Res : 1 gagnee, 0 perdue,
                                      2 abandonnee, non comptee comme perdue)
    GmAward(Id, Medaille, PRaison, Pointage)  trophee (1 or, 2 argent, 3 bronze)
    GmBestScore(PJeu)                 meilleur pointage du joueur courant (0 : aucun)
    GmTrophies(Medaille)              trophees du joueur courant (0 : tous)
    GmTrophiesOf(P, Medaille)         trophees du joueur P
    GmGameCount / GmGameCountOf(P)    jeux du joueur courant / de P
    GmGameInfo(I, PInfo) / GmGameInfoOf(P, I, PInfo)   fiche TGmGame (128 octets)
    GmTrophyCount / GmTrophyInfo(I, PInfo)            trophees, le plus recent en premier
                                                      (fiche TGmTrophy, 128 octets)
    GmExport(PChemin)                 ecrit le joueur courant (0 : bon, sinon erreur)
    GmImport(PChemin, Mode)           Mode 0 : fusion, 1 : remplacer ; rend le nombre de
                                      lignes prises, ou un nombre negatif (erreur)
    GmReset                           efface les donnees du joueur courant
    GmDataPath(PBuf, Cb)              chemin du fichier de donnees

  Fiche TGmGame (128 octets) : +0 nom (ASCIIZ, 48), +48 lancements,
  +52 parties jouees, +56 gagnees, +60 perdues, +64 meilleur pointage,
  +68 dernier pointage, +72 total des points, +76 secondes de jeu, +80 or,
  +84 argent, +88 bronze, +92 premiere date, +96 derniere date, +100
  derniere heure, +104 date du meilleur pointage.
  Fiche TGmTrophy (128 octets) : +0 jeu (ASCIIZ, 48), +48 medaille, +52
  date, +56 heure, +60 pointage, +64 raison (ASCIIZ, 64). }

Const
  NO_ERROR = 0;
  MaxPl = 8;
  MaxGm = 160;
  MaxTr = 320;
  Magic = $53524D47;     { 'GMRS' }
  DbVer = 1;

Type
  PByte = ^Byte;
  TGmRec = Record
    Used, Pl : LongInt;
    Name : String[47];
    Launch, Played, Won, Lost, Best, Last, Total, Secs, Gold, Silver, Bronze : LongInt;
    FirstD, LastD, LastT, BestD : LongInt;
  End;
  TTrRec = Record
    Used, Pl, Medal, Date, Time, Score : LongInt;
    Game : String[47];
    Reason : String[63];
  End;

Var
  Loaded, Serial, CurPl, Dummy0 : LongInt;
  PlUsed : Array[0..MaxPl - 1] Of LongInt;
  PlName : Array[0..MaxPl - 1] Of String[31];
  Gm : Array[0..MaxGm - 1] Of TGmRec;
  Tr : Array[0..MaxTr - 1] Of TTrRec;
  TrSeq : Array[0..MaxTr - 1] Of LongInt;
  NextSeq : LongInt;
  DataPath : String[79];
  Io : Array[0..65535] Of Byte;
  IoLen, IoPos : LongInt;
  NameZ : Array[0..259] Of Byte;

Function DosOpen(PName, PHf, PAction, CbFile, Attr, Flags, Mode, PEa : LongInt) : LongInt; External 'DOSCALLS';
Function DosClose(H : LongInt) : LongInt; External 'DOSCALLS';
Function DosRead(H, Buf, Cb, PActual : LongInt) : LongInt; External 'DOSCALLS';
Function DosWrite(H, Buf, Cb, PActual : LongInt) : LongInt; External 'DOSCALLS';
Function DosGetDateTime(P : LongInt) : LongInt; External 'DOSCALLS';
Function DosScanEnv(PName, PPVal : LongInt) : LongInt; External 'DOSCALLS';

{ ==================================================================== }
{ Memoire, chaines                                                      }
{ ==================================================================== }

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

Procedure WrL(A, V : LongInt);
Begin
  WrB(A, V And 255); WrB(A + 1, (V Shr 8) And 255);
  WrB(A + 2, (V Shr 16) And 255); WrB(A + 3, (V Shr 24) And 255);
End;

{ chaine ASCIIZ (Max caracteres au plus) }
Function GetZ(A, Max : LongInt) : String;
Var S : String; C : LongInt;
Begin
  S := '';
  If A <> 0 Then
    While Length(S) < Max Do
    Begin
      C := RdB(A + Length(S));
      If C = 0 Then Break;
      S := S + Chr(C);
    End;
  GetZ := S;
End;

{ copie ASCIIZ dans un tampon de Cb octets }
Procedure PutZ(A, Cb : LongInt; S : String);
Var K : LongInt;
Begin
  If (A = 0) Or (Cb <= 0) Then Exit;
  If Length(S) > Cb - 1 Then S := Copy(S, 1, Cb - 1);
  For K := 1 To Length(S) Do WrB(A + K - 1, Ord(S[K]));
  WrB(A + Length(S), 0);
End;

Function Z(S : String) : LongInt;
Begin
  PutZ(LongInt(@NameZ), 256, S);
  Z := LongInt(@NameZ);
End;

Function IStr(V : LongInt) : String;
Var S : String;
Begin
  Str(V, S);
  IStr := S;
End;

Function SVal(S : String) : LongInt;
Var V, C : LongInt;
Begin
  Val(S, V, C);
  If C <> 0 Then V := 0;
  SVal := V;
End;

Function UpS(S : String) : String;
Var K : LongInt;
Begin
  For K := 1 To Length(S) Do S[K] := UpCase(S[K]);
  UpS := S;
End;

{ nom nettoye : sans espaces au debut et a la fin, sans | ni fin de ligne }
Function Clean(S : String; Max : LongInt) : String;
Var K : LongInt;
Begin
  For K := 1 To Length(S) Do
    If (S[K] = '|') Or (S[K] < ' ') Then S[K] := ' ';
  While (Length(S) > 0) And (S[1] = ' ') Do Delete(S, 1, 1);
  While (Length(S) > 0) And (S[Length(S)] = ' ') Do Delete(S, Length(S), 1);
  If Length(S) > Max Then S := Copy(S, 1, Max);
  Clean := S;
End;

Procedure Today(Var D, T : LongInt);
Var Dt : Array[0..15] Of Byte;
Begin
  For D := 0 To 15 Do Dt[D] := 0;
  Dummy0 := DosGetDateTime(LongInt(@Dt));
  D := (Dt[6] Or (Dt[7] Shl 8)) * 10000 + Dt[5] * 100 + Dt[4];
  T := Dt[0] * 100 + Dt[1];
End;

{ ==================================================================== }
{ Fichier de donnees                                                    }
{ ==================================================================== }

Procedure IoB(V : LongInt);
Begin
  If IoLen < SizeOf(Io) Then
  Begin
    Io[IoLen] := V And 255;
    Inc(IoLen);
  End;
End;

Procedure IoL(V : LongInt);
Begin
  IoB(V); IoB(V Shr 8); IoB(V Shr 16); IoB(V Shr 24);
End;

Procedure IoS(S : String; N : LongInt);
Var K : LongInt;
Begin
  IoB(Length(S));
  For K := 1 To N Do
    If K <= Length(S) Then IoB(Ord(S[K])) Else IoB(0);
End;

Function GetB : LongInt;
Begin
  If IoPos < IoLen Then
  Begin
    GetB := Io[IoPos];
    Inc(IoPos);
  End
  Else GetB := 0;
End;

Function GetL : LongInt;
Var A, B, C, D : LongInt;
Begin
  A := GetB; B := GetB; C := GetB; D := GetB;
  GetL := A Or (B Shl 8) Or (C Shl 16) Or (D Shl 24);
End;

Function GetS(N : LongInt) : String;
Var S : String; L, K, C : LongInt;
Begin
  L := GetB;
  If L > N Then L := N;
  S := '';
  For K := 1 To N Do
  Begin
    C := GetB;
    If K <= L Then S := S + Chr(C);
  End;
  GetS := S;
End;

Function WriteFile(P : String) : Boolean;
Var H, A, W : LongInt;
Begin
  WriteFile := False;
  H := 0; A := 0;
  If DosOpen(Z(P), LongInt(@H), LongInt(@A), IoLen, 0, $12, $22, 0) <> NO_ERROR Then Exit;
  W := 0;
  If (DosWrite(H, LongInt(@Io), IoLen, LongInt(@W)) = NO_ERROR) And (W = IoLen) Then WriteFile := True;
  Dummy0 := DosClose(H);
End;

Function ReadFile(P : String) : Boolean;
Var H, A, N : LongInt;
Begin
  ReadFile := False;
  IoLen := 0; IoPos := 0;
  H := 0; A := 0;
  If DosOpen(Z(P), LongInt(@H), LongInt(@A), 0, 0, 1, $40, 0) <> NO_ERROR Then Exit;
  N := 0;
  If DosRead(H, LongInt(@Io), SizeOf(Io) - 1, LongInt(@N)) = NO_ERROR Then
  Begin
    IoLen := N;
    ReadFile := N > 0;
  End;
  Dummy0 := DosClose(H);
End;

Procedure ClearAll;
Var K : LongInt;
Begin
  For K := 0 To MaxPl - 1 Do
  Begin
    PlUsed[K] := 0; PlName[K] := '';
  End;
  For K := 0 To MaxGm - 1 Do Gm[K].Used := 0;
  For K := 0 To MaxTr - 1 Do
  Begin
    Tr[K].Used := 0; TrSeq[K] := 0;
  End;
  NextSeq := 1;
  CurPl := 0;
  PlUsed[0] := 1; PlName[0] := 'Joueur';
End;

Procedure Save;
Var K : LongInt;
Begin
  Inc(Serial);
  IoLen := 0;
  IoL(Magic); IoL(DbVer); IoL(CurPl); IoL(NextSeq);
  IoL(MaxPl); IoL(MaxGm); IoL(MaxTr);
  For K := 0 To MaxPl - 1 Do
  Begin
    IoL(PlUsed[K]); IoS(PlName[K], 31);
  End;
  For K := 0 To MaxGm - 1 Do
    With Gm[K] Do
    Begin
      IoL(Used); IoL(Pl); IoS(Name, 47);
      IoL(Launch); IoL(Played); IoL(Won); IoL(Lost); IoL(Best); IoL(Last); IoL(Total); IoL(Secs);
      IoL(Gold); IoL(Silver); IoL(Bronze); IoL(FirstD); IoL(LastD); IoL(LastT); IoL(BestD);
    End;
  For K := 0 To MaxTr - 1 Do
    With Tr[K] Do
    Begin
      IoL(Used); IoL(Pl); IoL(Medal); IoL(Date); IoL(Time); IoL(Score); IoL(TrSeq[K]);
      IoS(Game, 47); IoS(Reason, 63);
    End;
  If WriteFile(DataPath) Then Exit;
  { C: en lecture seule (CD-ROM) : le disque virtuel D: }
  If UpS(Copy(DataPath, 1, 2)) = 'C:' Then
  Begin
    DataPath := 'D:\GAMERS.DAT';
    Dummy0 := Ord(WriteFile(DataPath));
  End;
End;

Procedure Load;
Var K, NP, NG, NT, V, Dummy : LongInt; S : String;
Begin
  Dummy := 0; V := 0;
  DataPath := '';
  If DosScanEnv(Z('GAMERS'), LongInt(@V)) = NO_ERROR Then DataPath := GetZ(V, 79);
  If DataPath = '' Then
  Begin
    DataPath := 'C:\GAMERS.DAT';
    If Not ReadFile(DataPath) Then
      If ReadFile('D:\GAMERS.DAT') Then DataPath := 'D:\GAMERS.DAT';
  End
  Else Dummy := Ord(ReadFile(DataPath));
  ClearAll;
  IoPos := 0;
  If (IoLen < 28) Or (GetL <> Magic) Or (GetL <> DbVer) Then Exit;
  CurPl := GetL; NextSeq := GetL;
  NP := GetL; NG := GetL; NT := GetL;
  If (NP <> MaxPl) Or (NG <> MaxGm) Or (NT <> MaxTr) Then
  Begin
    ClearAll;
    Exit;
  End;
  For K := 0 To MaxPl - 1 Do
  Begin
    PlUsed[K] := GetL; PlName[K] := GetS(31);
  End;
  For K := 0 To MaxGm - 1 Do
    With Gm[K] Do
    Begin
      Used := GetL; Pl := GetL; Name := GetS(47);
      Launch := GetL; Played := GetL; Won := GetL; Lost := GetL; Best := GetL; Last := GetL;
      Total := GetL; Secs := GetL; Gold := GetL; Silver := GetL; Bronze := GetL;
      FirstD := GetL; LastD := GetL; LastT := GetL; BestD := GetL;
    End;
  For K := 0 To MaxTr - 1 Do
    With Tr[K] Do
    Begin
      Used := GetL; Pl := GetL; Medal := GetL; Date := GetL; Time := GetL; Score := GetL; TrSeq[K] := GetL;
      Game := GetS(47); Reason := GetS(63);
    End;
  If (CurPl < 0) Or (CurPl >= MaxPl) Or (PlUsed[CurPl] = 0) Then
  Begin
    CurPl := 0;
    PlUsed[0] := 1;
    If PlName[0] = '' Then PlName[0] := 'Joueur';
  End;
  If NextSeq < 1 Then NextSeq := 1;
  S := '';
End;

Procedure Need;
Begin
  If Loaded = 0 Then
  Begin
    Loaded := 1;
    Load;
  End;
End;

{ ==================================================================== }
{ Tables                                                                }
{ ==================================================================== }

Function FindGame(P : LongInt; Nm : String) : LongInt;
Var K, R : LongInt; U : String;
Begin
  R := -1; U := UpS(Nm);
  For K := 0 To MaxGm - 1 Do
    If (Gm[K].Used <> 0) And (Gm[K].Pl = P) And (UpS(Gm[K].Name) = U) Then
    Begin
      R := K;
      Break;
    End;
  FindGame := R;
End;

Function NewGame(P : LongInt; Nm : String) : LongInt;
Var K, R, D, T : LongInt;
Begin
  R := FindGame(P, Nm);
  If R < 0 Then
    For K := 0 To MaxGm - 1 Do
      If Gm[K].Used = 0 Then
      Begin
        R := K;
        Today(D, T);
        With Gm[K] Do
        Begin
          Used := 1; Pl := P; Name := Nm;
          Launch := 0; Played := 0; Won := 0; Lost := 0; Best := 0; Last := 0; Total := 0; Secs := 0;
          Gold := 0; Silver := 0; Bronze := 0; FirstD := D; LastD := D; LastT := T; BestD := 0;
        End;
        Break;
      End;
  NewGame := R;
End;

{ I-ieme jeu du joueur P (ordre des cases) }
Function GameIdx(P, I : LongInt) : LongInt;
Var K, N, R : LongInt;
Begin
  R := -1; N := 0;
  For K := 0 To MaxGm - 1 Do
    If (Gm[K].Used <> 0) And (Gm[K].Pl = P) Then
    Begin
      If N = I Then
      Begin
        R := K;
        Break;
      End;
      Inc(N);
    End;
  GameIdx := R;
End;

Function CountGames(P : LongInt) : LongInt;
Var K, N : LongInt;
Begin
  N := 0;
  For K := 0 To MaxGm - 1 Do
    If (Gm[K].Used <> 0) And (Gm[K].Pl = P) Then Inc(N);
  CountGames := N;
End;

Function CountTr(P, M : LongInt) : LongInt;
Var K, N : LongInt;
Begin
  N := 0;
  For K := 0 To MaxTr - 1 Do
    If (Tr[K].Used <> 0) And (Tr[K].Pl = P) And ((M = 0) Or (Tr[K].Medal = M)) Then Inc(N);
  CountTr := N;
End;

{ trophee le plus ancien (pour faire de la place) }
Function OldestTr : LongInt;
Var K, R, S : LongInt;
Begin
  R := 0; S := $7FFFFFFF;
  For K := 0 To MaxTr - 1 Do
    If TrSeq[K] < S Then
    Begin
      S := TrSeq[K];
      R := K;
    End;
  OldestTr := R;
End;

Function AddTr(P, M, D, T, Sc : LongInt; G, Rs : String) : LongInt;
Var K, R : LongInt;
Begin
  R := -1;
  For K := 0 To MaxTr - 1 Do
    If Tr[K].Used = 0 Then
    Begin
      R := K;
      Break;
    End;
  If R < 0 Then R := OldestTr;
  Tr[R].Used := 1; Tr[R].Pl := P; Tr[R].Medal := M; Tr[R].Date := D; Tr[R].Time := T; Tr[R].Score := Sc;
  Tr[R].Game := Clean(G, 47); Tr[R].Reason := Clean(Rs, 63);
  TrSeq[R] := NextSeq;
  Inc(NextSeq);
  AddTr := R;
End;

Procedure FillGame(K, A : LongInt);
Var J : LongInt;
Begin
  For J := 0 To 127 Do WrB(A + J, 0);
  If K < 0 Then Exit;
  With Gm[K] Do
  Begin
    PutZ(A, 48, Name);
    WrL(A + 48, Launch); WrL(A + 52, Played); WrL(A + 56, Won); WrL(A + 60, Lost); WrL(A + 64, Best);
    WrL(A + 68, Last); WrL(A + 72, Total); WrL(A + 76, Secs); WrL(A + 80, Gold); WrL(A + 84, Silver);
    WrL(A + 88, Bronze); WrL(A + 92, FirstD); WrL(A + 96, LastD); WrL(A + 100, LastT); WrL(A + 104, BestD);
  End;
End;

Function FindPlayer(Nm : String) : LongInt;
Var K, R : LongInt; U : String;
Begin
  R := -1; U := UpS(Nm);
  For K := 0 To MaxPl - 1 Do
    If (PlUsed[K] <> 0) And (UpS(PlName[K]) = U) Then
    Begin
      R := K;
      Break;
    End;
  FindPlayer := R;
End;

{ ==================================================================== }
{ Interface                                                             }
{ ==================================================================== }

Function GmVersion : LongInt;
Begin
  GmVersion := 1;
End;

Function GmSerial : LongInt;
Begin
  Need;
  GmSerial := Serial;
End;

Function GmPlayer(PBuf, Cb : LongInt) : LongInt;
Begin
  Need;
  PutZ(PBuf, Cb, PlName[CurPl]);
  GmPlayer := CurPl;
End;

Function GmSetPlayer(PName : LongInt) : LongInt;
Var Nm : String; K, R : LongInt;
Begin
  Need;
  Nm := Clean(GetZ(PName, 200), 31);
  R := -1;
  If Nm <> '' Then
  Begin
    R := FindPlayer(Nm);
    If R < 0 Then
      For K := 0 To MaxPl - 1 Do
        If PlUsed[K] = 0 Then
        Begin
          R := K;
          PlUsed[K] := 1; PlName[K] := Nm;
          Break;
        End;
    If R >= 0 Then
    Begin
      CurPl := R;
      Save;
    End;
  End;
  GmSetPlayer := R;
End;

Function GmPlayerCount : LongInt;
Var K, N : LongInt;
Begin
  Need;
  N := 0;
  For K := 0 To MaxPl - 1 Do
    If PlUsed[K] <> 0 Then Inc(N);
  GmPlayerCount := N;
End;

{ les joueurs sont numerotes par case (0 a 7) : une case vide rend 0 }
Function GmPlayerName(I, PBuf, Cb : LongInt) : LongInt;
Begin
  Need;
  GmPlayerName := 0;
  If (I < 0) Or (I >= MaxPl) Or (PlUsed[I] = 0) Then Exit;
  PutZ(PBuf, Cb, PlName[I]);
  GmPlayerName := 1;
End;

Function GmRenamePlayer(I, PName : LongInt) : LongInt;
Var Nm : String; J : LongInt;
Begin
  Need;
  GmRenamePlayer := 0;
  Nm := Clean(GetZ(PName, 200), 31);
  If (I < 0) Or (I >= MaxPl) Or (PlUsed[I] = 0) Or (Nm = '') Then Exit;
  J := FindPlayer(Nm);
  If (J >= 0) And (J <> I) Then Exit;
  PlName[I] := Nm;
  Save;
  GmRenamePlayer := 1;
End;

Function GmDeletePlayer(I : LongInt) : LongInt;
Var K, N : LongInt;
Begin
  Need;
  GmDeletePlayer := 0;
  If (I < 0) Or (I >= MaxPl) Or (PlUsed[I] = 0) Then Exit;
  N := 0;
  For K := 0 To MaxPl - 1 Do
    If PlUsed[K] <> 0 Then Inc(N);
  If N <= 1 Then Exit;                    { il reste toujours un joueur }
  PlUsed[I] := 0; PlName[I] := '';
  For K := 0 To MaxGm - 1 Do
    If Gm[K].Pl = I Then Gm[K].Used := 0;
  For K := 0 To MaxTr - 1 Do
    If Tr[K].Pl = I Then Tr[K].Used := 0;
  If CurPl = I Then
    For K := 0 To MaxPl - 1 Do
      If PlUsed[K] <> 0 Then
      Begin
        CurPl := K;
        Break;
      End;
  Save;
  GmDeletePlayer := 1;
End;

Function GmLaunched(PName : LongInt) : LongInt;
Var K, D, T : LongInt;
Begin
  Need;
  K := NewGame(CurPl, Clean(GetZ(PName, 200), 47));
  If K >= 0 Then
  Begin
    Inc(Gm[K].Launch);
    Today(D, T);
    Gm[K].LastD := D; Gm[K].LastT := T;
    Save;
  End;
  GmLaunched := K;
End;

Function GmGameStart(PName : LongInt) : LongInt;
Var K, D, T : LongInt;
Begin
  Need;
  K := NewGame(CurPl, Clean(GetZ(PName, 200), 47));
  If K >= 0 Then
  Begin
    Inc(Gm[K].Played);
    Today(D, T);
    Gm[K].LastD := D; Gm[K].LastT := T;
    Save;
  End;
  GmGameStart := K;
End;

Function GmGameEnd(Id, Score, Res, Sec : LongInt) : LongInt;
Var D, T : LongInt;
Begin
  Need;
  GmGameEnd := 0;
  If (Id < 0) Or (Id >= MaxGm) Or (Gm[Id].Used = 0) Then Exit;
  Today(D, T);
  With Gm[Id] Do
  Begin
    If Res = 1 Then Inc(Won)
    Else If Res = 0 Then Inc(Lost);
    Last := Score;
    If Score > 0 Then Total := Total + Score;
    If Score > Best Then
    Begin
      Best := Score;
      BestD := D;
    End;
    If (Sec > 0) And (Sec < 86400) Then Secs := Secs + Sec;
    LastD := D; LastT := T;
  End;
  Save;
  GmGameEnd := 1;
End;

Function GmAward(Id, Medal, PReason, Score : LongInt) : LongInt;
Var D, T : LongInt;
Begin
  Need;
  GmAward := -1;
  If (Id < 0) Or (Id >= MaxGm) Or (Gm[Id].Used = 0) Or (Medal < 1) Or (Medal > 3) Then Exit;
  Today(D, T);
  Case Medal Of
    1 : Inc(Gm[Id].Gold);
    2 : Inc(Gm[Id].Silver);
  Else
    Inc(Gm[Id].Bronze);
  End;
  GmAward := AddTr(Gm[Id].Pl, Medal, D, T, Score, Gm[Id].Name, GetZ(PReason, 200));
  Save;
End;

Function GmBestScore(PName : LongInt) : LongInt;
Var K : LongInt;
Begin
  Need;
  K := FindGame(CurPl, Clean(GetZ(PName, 200), 47));
  If K >= 0 Then GmBestScore := Gm[K].Best Else GmBestScore := 0;
End;

Function GmTrophies(Medal : LongInt) : LongInt;
Begin
  Need;
  GmTrophies := CountTr(CurPl, Medal);
End;

Function GmTrophiesOf(P, Medal : LongInt) : LongInt;
Begin
  Need;
  If (P < 0) Or (P >= MaxPl) Then GmTrophiesOf := 0 Else GmTrophiesOf := CountTr(P, Medal);
End;

Function GmGameCount : LongInt;
Begin
  Need;
  GmGameCount := CountGames(CurPl);
End;

Function GmGameCountOf(P : LongInt) : LongInt;
Begin
  Need;
  If (P < 0) Or (P >= MaxPl) Then GmGameCountOf := 0 Else GmGameCountOf := CountGames(P);
End;

Function GmGameInfo(I, PInfo : LongInt) : LongInt;
Var K : LongInt;
Begin
  Need;
  K := GameIdx(CurPl, I);
  FillGame(K, PInfo);
  If K >= 0 Then GmGameInfo := 1 Else GmGameInfo := 0;
End;

Function GmGameInfoOf(P, I, PInfo : LongInt) : LongInt;
Var K : LongInt;
Begin
  Need;
  K := GameIdx(P, I);
  FillGame(K, PInfo);
  If K >= 0 Then GmGameInfoOf := 1 Else GmGameInfoOf := 0;
End;

Function GmTrophyCount : LongInt;
Begin
  Need;
  GmTrophyCount := CountTr(CurPl, 0);
End;

{ I-ieme trophee du joueur courant, le plus recent en premier }
Function GmTrophyInfo(I, PInfo : LongInt) : LongInt;
Var K, J, N, Best_, BestS, Lim : LongInt;
Begin
  Need;
  GmTrophyInfo := 0;
  For K := 0 To 127 Do WrB(PInfo + K, 0);
  Lim := $7FFFFFFF; Best_ := -1;
  For N := 0 To I Do
  Begin
    Best_ := -1; BestS := -1;
    For K := 0 To MaxTr - 1 Do
      If (Tr[K].Used <> 0) And (Tr[K].Pl = CurPl) And (TrSeq[K] < Lim) And (TrSeq[K] > BestS) Then
      Begin
        BestS := TrSeq[K];
        Best_ := K;
      End;
    If Best_ < 0 Then Exit;
    Lim := BestS;
  End;
  J := Best_;
  PutZ(PInfo, 48, Tr[J].Game);
  WrL(PInfo + 48, Tr[J].Medal); WrL(PInfo + 52, Tr[J].Date); WrL(PInfo + 56, Tr[J].Time);
  WrL(PInfo + 60, Tr[J].Score);
  PutZ(PInfo + 64, 64, Tr[J].Reason);
  GmTrophyInfo := 1;
End;

Function GmReset : LongInt;
Var K : LongInt;
Begin
  Need;
  For K := 0 To MaxGm - 1 Do
    If Gm[K].Pl = CurPl Then Gm[K].Used := 0;
  For K := 0 To MaxTr - 1 Do
    If Tr[K].Pl = CurPl Then Tr[K].Used := 0;
  Save;
  GmReset := 1;
End;

Function GmDataPath(PBuf, Cb : LongInt) : LongInt;
Begin
  Need;
  PutZ(PBuf, Cb, DataPath);
  GmDataPath := 1;
End;

{ ==================================================================== }
{ Exportation, importation (texte)                                      }
{ ==================================================================== }

Var
  TxtOut : Array[0..65535] Of Byte;
  TxtLen : LongInt;

Procedure TLine(S : String);
Var K : LongInt;
Begin
  S := S + #13#10;
  For K := 1 To Length(S) Do
    If TxtLen < SizeOf(TxtOut) Then
    Begin
      TxtOut[TxtLen] := Ord(S[K]);
      Inc(TxtLen);
    End;
End;

Function GmExport(PPath : LongInt) : LongInt;
Var K, H, A, W, D, T : LongInt; S : String;
Begin
  Need;
  TxtLen := 0;
  Today(D, T);
  TLine('; OS2-Zero - statistiques de jeu (GAMERS.DLL), exportees le ' + IStr(D) + ' a ' + IStr(T));
  TLine('; JEU=nom|lancements|jouees|gagnees|perdues|meilleur|dernier|total|secondes|or|argent|bronze|' +
        'premiere|derniere|heure|date du meilleur');
  TLine('; TROPHEE=jeu|medaille (1 or, 2 argent, 3 bronze)|date|heure|pointage|raison');
  TLine('[GAMERS 1]');
  TLine('JOUEUR=' + PlName[CurPl]);
  For K := 0 To MaxGm - 1 Do
    If (Gm[K].Used <> 0) And (Gm[K].Pl = CurPl) Then
      With Gm[K] Do
      Begin
        S := 'JEU=' + Name + '|' + IStr(Launch) + '|' + IStr(Played) + '|' + IStr(Won) + '|' + IStr(Lost) + '|' +
             IStr(Best) + '|' + IStr(Last) + '|' + IStr(Total) + '|' + IStr(Secs) + '|' + IStr(Gold) + '|' +
             IStr(Silver) + '|' + IStr(Bronze) + '|' + IStr(FirstD) + '|' + IStr(LastD) + '|' + IStr(LastT) +
             '|' + IStr(BestD);
        TLine(S);
      End;
  For K := 0 To MaxTr - 1 Do
    If (Tr[K].Used <> 0) And (Tr[K].Pl = CurPl) Then
      With Tr[K] Do
        TLine('TROPHEE=' + Game + '|' + IStr(Medal) + '|' + IStr(Date) + '|' + IStr(Time) + '|' + IStr(Score) +
              '|' + Reason);
  GmExport := 1;
  H := 0; A := 0;
  If DosOpen(PPath, LongInt(@H), LongInt(@A), TxtLen, 0, $12, $22, 0) <> NO_ERROR Then Exit;
  W := 0;
  If (DosWrite(H, LongInt(@TxtOut), TxtLen, LongInt(@W)) = NO_ERROR) And (W = TxtLen) Then GmExport := 0
  Else GmExport := 2;
  Dummy0 := DosClose(H);
End;

{ champ N (1...) d'une ligne separee par | }
Function Fld(S : String; N : LongInt) : String;
Var K, P : LongInt;
Begin
  For K := 1 To N - 1 Do
  Begin
    P := Pos('|', S);
    If P = 0 Then
    Begin
      Fld := '';
      Exit;
    End;
    Delete(S, 1, P);
  End;
  P := Pos('|', S);
  If P > 0 Then S := Copy(S, 1, P - 1);
  Fld := S;
End;

Function HasTr(P, M, D, T, Sc : LongInt; G : String) : Boolean;
Var K : LongInt; U : String;
Begin
  HasTr := False; U := UpS(G);
  For K := 0 To MaxTr - 1 Do
    If (Tr[K].Used <> 0) And (Tr[K].Pl = P) And (Tr[K].Medal = M) And (Tr[K].Date = D) And (Tr[K].Time = T) And
       (Tr[K].Score = Sc) And (UpS(Tr[K].Game) = U) Then
    Begin
      HasTr := True;
      Exit;
    End;
End;

Function GmImport(PPath, Mode : LongInt) : LongInt;
Var P, K, N, Ok, G, V : LongInt; Ln, Key, Val_, Nm : String;
Begin
  Need;
  GmImport := -1;
  IoLen := 0; IoPos := 0;
  If Not ReadFile(GetZ(PPath, 255)) Then Exit;
  { le fichier doit commencer (apres les commentaires) par [GAMERS 1] }
  Ok := 0; N := 0; P := 0;
  { premiere passe : en-tete }
  Ln := '';
  While P <= IoLen Do
  Begin
    If (P = IoLen) Or (Io[P] = 10) Then
    Begin
      While (Length(Ln) > 0) And (Ln[Length(Ln)] = #13) Do Delete(Ln, Length(Ln), 1);
      If UpS(Ln) = '[GAMERS 1]' Then
      Begin
        Ok := 1;
        Break;
      End;
      Ln := '';
    End
    Else If Length(Ln) < 255 Then Ln := Ln + Chr(Io[P]);
    Inc(P);
  End;
  If Ok = 0 Then
  Begin
    GmImport := -2;
    Exit;
  End;
  If Mode = 1 Then
  Begin
    For K := 0 To MaxGm - 1 Do
      If Gm[K].Pl = CurPl Then Gm[K].Used := 0;
    For K := 0 To MaxTr - 1 Do
      If Tr[K].Pl = CurPl Then Tr[K].Used := 0;
  End;
  Inc(P);
  Ln := '';
  While P <= IoLen Do
  Begin
    If (P = IoLen) Or (Io[P] = 10) Then
    Begin
      While (Length(Ln) > 0) And (Ln[Length(Ln)] = #13) Do Delete(Ln, Length(Ln), 1);
      K := Pos('=', Ln);
      If (K > 1) And (Ln[1] <> ';') Then
      Begin
        Key := UpS(Copy(Ln, 1, K - 1)); Val_ := Copy(Ln, K + 1, 255);
        If Key = 'JEU' Then
        Begin
          Nm := Clean(Fld(Val_, 1), 47);
          G := -1;
          If Nm <> '' Then G := NewGame(CurPl, Nm);
          If G >= 0 Then
          Begin
            With Gm[G] Do
            Begin
              Launch := Launch + SVal(Fld(Val_, 2)); Played := Played + SVal(Fld(Val_, 3));
              Won := Won + SVal(Fld(Val_, 4)); Lost := Lost + SVal(Fld(Val_, 5));
              V := SVal(Fld(Val_, 6));
              If V > Best Then
              Begin
                Best := V;
                BestD := SVal(Fld(Val_, 16));
              End;
              Last := SVal(Fld(Val_, 7)); Total := Total + SVal(Fld(Val_, 8)); Secs := Secs + SVal(Fld(Val_, 9));
              V := SVal(Fld(Val_, 13));
              If (V > 0) And ((FirstD = 0) Or (V < FirstD)) Then FirstD := V;
              V := SVal(Fld(Val_, 14));
              If V > LastD Then
              Begin
                LastD := V;
                LastT := SVal(Fld(Val_, 15));
              End;
            End;
            Inc(N);
          End;
        End
        Else If Key = 'TROPHEE' Then
        Begin
          Nm := Clean(Fld(Val_, 1), 47);
          V := SVal(Fld(Val_, 2));
          If (Nm <> '') And (V >= 1) And (V <= 3) And
             Not HasTr(CurPl, V, SVal(Fld(Val_, 3)), SVal(Fld(Val_, 4)), SVal(Fld(Val_, 5)), Nm) Then
          Begin
            Dummy0 := AddTr(CurPl, V, SVal(Fld(Val_, 3)), SVal(Fld(Val_, 4)), SVal(Fld(Val_, 5)), Nm, Fld(Val_, 6));
            Inc(N);
          End;
        End;
      End;
      Ln := '';
    End
    Else If Length(Ln) < 255 Then Ln := Ln + Chr(Io[P]);
    Inc(P);
  End;
  { compteurs d'or, d'argent et de bronze des jeux : recalcules d'apres
    la liste des trophees (fusion sans doublon) }
  For G := 0 To MaxGm - 1 Do
    If (Gm[G].Used <> 0) And (Gm[G].Pl = CurPl) Then
    Begin
      Gm[G].Gold := 0; Gm[G].Silver := 0; Gm[G].Bronze := 0;
      For K := 0 To MaxTr - 1 Do
        If (Tr[K].Used <> 0) And (Tr[K].Pl = CurPl) And (UpS(Tr[K].Game) = UpS(Gm[G].Name)) Then
          Case Tr[K].Medal Of
            1 : Inc(Gm[G].Gold);
            2 : Inc(Gm[G].Silver);
          Else
            Inc(Gm[G].Bronze);
          End;
    End;
  Save;
  GmImport := N;
End;

exports
  GmVersion Index 1 Name 'GMVERSION',
  GmSerial Index 2 Name 'GMSERIAL',
  GmPlayer Index 3 Name 'GMPLAYER',
  GmSetPlayer Index 4 Name 'GMSETPLAYER',
  GmPlayerCount Index 5 Name 'GMPLAYERCOUNT',
  GmPlayerName Index 6 Name 'GMPLAYERNAME',
  GmRenamePlayer Index 7 Name 'GMRENAMEPLAYER',
  GmDeletePlayer Index 8 Name 'GMDELETEPLAYER',
  GmLaunched Index 9 Name 'GMLAUNCHED',
  GmGameStart Index 10 Name 'GMGAMESTART',
  GmGameEnd Index 11 Name 'GMGAMEEND',
  GmAward Index 12 Name 'GMAWARD',
  GmBestScore Index 13 Name 'GMBESTSCORE',
  GmTrophies Index 14 Name 'GMTROPHIES',
  GmTrophiesOf Index 15 Name 'GMTROPHIESOF',
  GmGameCount Index 16 Name 'GMGAMECOUNT',
  GmGameCountOf Index 17 Name 'GMGAMECOUNTOF',
  GmGameInfo Index 18 Name 'GMGAMEINFO',
  GmGameInfoOf Index 19 Name 'GMGAMEINFOOF',
  GmTrophyCount Index 20 Name 'GMTROPHYCOUNT',
  GmTrophyInfo Index 21 Name 'GMTROPHYINFO',
  GmExport Index 22 Name 'GMEXPORT',
  GmImport Index 23 Name 'GMIMPORT',
  GmReset Index 24 Name 'GMRESET',
  GmDataPath Index 25 Name 'GMDATAPATH';

BEGIN
  Loaded := 0; Serial := 1; CurPl := 0; NextSeq := 1;
END.
