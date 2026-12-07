{ @author: Sylvain Maltais (support@gladir.com)
  @created: 2026
  @website(https://www.gladir.com/os2-0)
  @abstract(Target: OS2PC -COS2)
  @description: SCANDISK - ScanDisk pour OS2-Zero : verification des
                unites FAT12, FAT16, FAT32, HPFS et NTFS, correction des
                erreurs par le pilote du volume et balayage de surface
                (dossier Systeme OS2-Zero du bureau).
}

{ ScanDisk pour OS2-Zero
  ======================

  Port pour Presentation Manager de SCANDISK.PAS du projet Pasdows 95
  (https://github.com/gladir/pasdows95, DOS/SCANDISK.PAS). Le programme
  d'origine est une application en mode texte (Crt) : liste des
  verifications cochees au fur et a mesure, carte du disque qui s'allume
  pendant le balayage de surface, boite "Plus d'infos" et resume final.
  Ici, la meme demarche est presentee dans une fenetre de PM a l'allure
  d'OS/2 Warp 3 : menus Fichier, Options et Aide, boutons, liste des
  unites, boutons radio et case a cocher de PM, cadres graves.

  Syntaxe : SCANDISK [unite:] [/SURFACE] [/AUTOFIX] [/N] [/?]

    unite:     unite choisie dans la liste au demarrage
    /SURFACE   verification minutieuse (avec balayage de surface)
    /AUTOFIX   correction automatique des erreurs, sans question
    /N         la verification commence tout de suite
    /?         aide

  Fenetre
  -------
  - Unite a verifier : liste des unites locales qu'un pilote de systeme de
    fichiers porte (HPFS.IFS, NTFS.IFS, FAT32.IFS ; disque virtuel HPFS
    compris), avec le systeme de fichiers, la taille et le nom du volume.
    Le CD-ROM, la disquette A:, les unites reseau (SMB) et les dossiers
    partages de VirtualBox n'ont pas de secteurs a lire : ils ne sont pas
    proposes.
  - Type de verification : Standard (fichiers et dossiers, c'est-a-dire
    les cinq verifications de structure) ou Minutieuse (Standard puis
    balayage de surface : lecture de tous les secteurs du volume).
    Correction automatique : les erreurs sont corrigees sans question.
  - Verifications : les six etapes de ScanDisk, marquees d'une coche
    verte une fois faites (rouge si l'etape a trouve des erreurs) et
    d'une fleche pendant l'etape en cours. Les noms suivent le systeme de
    fichiers (secteur d'amorce, FAT, repertoires... en FAT ; superbloc,
    bitmaps, fnodes... en HPFS ; MFT, index... en NTFS).
  - Carte du disque : 41 x 15 cases (comme dans Pasdows 95), chacune pour
    une tranche du volume : libre, en partie utilisee, utilisee ou
    contenant un secteur defectueux, d'apres les tables du systeme de
    fichiers (FAT, bitmaps HPFS, $Bitmap NTFS). Pendant le balayage de
    surface, les cases s'allument au fur et a mesure de la lecture.
  - Barre de progression, etape en cours, boutons Demarrer (Arreter
    pendant le travail), Rapport..., Fermer et Aide.
  - Rapport de ScanDisk : volume, numero de serie, espace total, dans les
    fichiers et les repertoires, defectueux, disponible, unites
    d'allocation, corrections faites, puis la liste des erreurs et des
    remarques ; Enregistrer l'ecrit dans SCANDISK.LOG (dossier TEMP,
    sinon C:\).

  Fonctionnement
  --------------
  1. KrnDiskCtl 17 du noyau dit si l'unite est portee par un peripherique
     bloc et quel pilote la monte ; KrnDiskCtl 8 ecrit les tampons des
     pilotes sur le disque ; les secteurs sont ensuite lus tels quels par
     KrnDiskCtl 18 (lecture seule, secteurs relatifs au volume).
  2. La verification se fait dans un fil d'execution a part
     (DosCreateThread) : un programme de PM n'est pas preempte, aussi le
     fil cede-t-il le processeur toutes les 20 ms environ (DosSleep(0))
     pour que le bureau et la fenetre restent actifs. La fenetre lit
     l'etat du fil a la minuterie (WM_TIMER, 150 ms).
  3. Le moteur est celui de SCANDISK.PAS de Pasdows 95 (partie
     "Verification en 32 bits"), le meme que celui de CHKDSK : cinq
     etapes par systeme de fichiers, chaque anomalie notee dans un journal
     (erreurs et remarques). Aucune ecriture n'est faite par le moteur.
  4. Correction : un volume en service ne peut etre ecrit que par son
     pilote, qui tient les tampons a jour. S'il y a des erreurs (ou si le
     volume n'a pas ete ferme proprement, DosFSCtl 8002h), ScanDisk
     propose de les corriger (sans question avec Correction automatique) :
     DosFSCtl 8001h, option 1, demande au pilote (HPFS.IFS, NTFS.IFS,
     FAT32.IFS) de corriger le volume, puis toute la verification est
     refaite pour donner le nouvel etat.
  5. Balayage de surface : lecture de tout le volume par blocs de 64
     secteurs ; un bloc illisible est relu secteur par secteur pour
     compter les secteurs defectueux, notes dans le journal et marques
     sur la carte. Les secteurs defectueux ne sont pas retires par
     ScanDisk : le rapport conseille une sauvegarde.
  6. Arreter interrompt le travail : le fil s'arrete a la lecture
     suivante et le rapport dit que la verification est incomplete.

  Langue : variable LANGUAGE (EN : anglais ; sinon francais).
}

Program ScanDisk;

{$R-,S-,I-}

Type
 PB = ^TBA;
 TBA = Array[0..$3FFFFFFF] of Byte;
 PLA = ^TLA;
 TLA = Array[0..$0FFFFFFF] of LongInt;
 TFsKind = (fsFAT12, fsFAT16, fsFAT32, fsNTFS, fsHPFS);

Function KDisk(Op, P1, P2 : LongInt) : LongInt; External 'DOSCALLS' Name 'KrnDiskCtl';
Function DosQueryCurrentDisk(PDisk, PLogical : LongInt) : LongInt; External 'DOSCALLS';
Function DosQueryFSInfo(Disk, Level, PBuf, Cb : LongInt) : LongInt; External 'DOSCALLS';
Function DosFSCtl(PData, CbData, PcbData, PParm, CbParm, PcbParm, Func, PRoute, H, Method : LongInt) : LongInt; External 'DOSCALLS';
Function DosSleep(Ms : LongInt) : LongInt; External 'DOSCALLS';
Function DosQuerySysInfo(I0, I1, PBuf, Cb : LongInt) : LongInt; External 'DOSCALLS';
Function DosCreateThread(PTid, PFn, Param, Flags, CbStack : LongInt) : LongInt; External 'DOSCALLS';
Function DosScanEnv(PName, PPValue : LongInt) : LongInt; External 'DOSCALLS';
Function DosGetDateTime(P : LongInt) : LongInt; External 'DOSCALLS';

Const
 MapW = 41;                  { carte du disque : 41 x 15 cases }
 MapH = 15;
 MapN = MapW * MapH;
 { etat du travail (partage entre le fil de verification et la fenetre) }
 ST_IDLE = 0; ST_RUN = 1; ST_ASK = 2; ST_DONE = 3; ST_FAIL = 4;

Var
 English : Boolean;          { LANGUAGE=EN }
 Drv : LongInt;              { unite : 0 = A:, 2 = C: ... }
 DrivePath : String;         { "C:" }
 VolSecs : LongInt;          { secteurs du volume (KrnDiskCtl 17) }
 FsdName : String;           { pilote du volume : HPFS, NTFS, FAT32 }
 FsType : TFsKind;
 TotalSectors : LongInt;
 ErrorsFound : LongInt;
 LostClusters : LongInt;
 CrossLinkedFiles : LongInt;
 SectorBuffer : Array[0..511] of Byte;
 Big, Big2 : PB;             { tampons de travail de 64 Ko }
 LastPct : LongInt;
 ReadFails : LongInt;
 { etat partage }
 WState : LongInt;           { ST_* }
 WAbort : LongInt;           { 1 : Arreter demande }
 WPct : LongInt;             { progression (0..100) }
 WPhase : LongInt;           { etape en cours (0..5, -1 : aucune) }
 PhDone, PhErr : Array[0..5] of LongInt;
 WStatus : String[90];       { ligne d'etat }
 WAnswer : LongInt;          { reponse a la question : 1 oui, 2 non }
 WFsKnown : LongInt;         { 1 : systeme de fichiers reconnu }
 WFailMsg : String[120];
 { carte du disque }
 BlockState : Array[0..MapN - 1] of Byte;  { 0 libre, 1 en partie, 2 utilise, 3 defectueux, 255 hors volume }
 MapReady, MapLit, MapVer, SecPerBlk : LongInt;
 { balayage de surface }
 SurfDone, SurfBad : LongInt;
 { resultats }
 Thorough, AutoFix : Boolean;
 FixAsked, FixDone, FixRc, FixFixed, FixLost, WasDirtyF, FirstErrors : LongInt;
 YLast, YCount : LongInt;
 { memoire du moteur, rendue avant chaque verification }
 PermP : Array[0..31] of Pointer;
 PermS : Array[0..31] of LongInt;
 PermN : LongInt;

{ Texte en francais ou en anglais }
Function TL(Const Fr, En : String) : String;
Begin
 If English Then TL := En Else TL := Fr;
End;

Procedure Trace(Const S : String);
Begin
End;

Function IntToHex(V : LongInt; N : Integer) : String;
Const
 H : Array[0..15] of Char = '0123456789ABCDEF';
Var
 S : String;
Begin
 S := '';
 Repeat
  S := H[V And 15] + S;
  V := (V Shr 4) And $0FFFFFFF;
 Until (V = 0) And (Length(S) >= N);
 IntToHex := S;
End;

{ Millisecondes depuis le demarrage (QSV_MS_COUNT) }
Function MsCount : LongInt;
Var
 V : LongInt;
Begin
 V := 0;
 DosQuerySysInfo(14, 14, LongInt(@V), 4);
 MsCount := V;
End;

{ Le fil de verification rend la main toutes les 20 ms environ : les fils
  d'un programme de PM ne sont pas preemptes }
Procedure Yield;
Var
 T : LongInt;
Begin
 Inc(YCount);
 If (YCount And 7) <> 0 Then Exit;
 T := MsCount;
 If (T - YLast >= 20) Or (T < YLast) Then
 Begin
  DosSleep(0);
  YLast := MsCount;
 End;
End;

{ Memoire gardee par le moteur jusqu'a la verification suivante }
Function PermBuf(Size : LongInt) : Pointer;
Var
 P : Pointer;
Begin
 If Size < 16 Then Size := 16;
 GetMem(P, Size);
 If P <> Nil Then
 Begin
  FillChar(P^, Size, 0);
  If PermN < 32 Then
  Begin
   PermP[PermN] := P;
   PermS[PermN] := Size;
   Inc(PermN);
  End;
 End;
 PermBuf := P;
End;

Procedure PermFree;
Var
 K : LongInt;
Begin
 For K := 0 to PermN - 1 do FreeMem(PermP[K], PermS[K]);
 PermN := 0;
End;

{ Progression de l'etape en cours, en pour cent }
Procedure ShowProgress(Pct : Integer);
Begin
 If Pct < 0 Then Pct := 0;
 If Pct > 100 Then Pct := 100;
 WPct := Pct;
 Yield;
End;

Procedure ProgressStep(Done, Total : LongInt; Lo, Hi : Integer);
Begin
 If Total < 1 Then Total := 1;
 If Done > Total Then Done := Total;
 ShowProgress(Lo + Integer((Done Div 16) * (Hi - Lo) Div ((Total Div 16) + 1)));
End;

{ Message du moteur (secteur d'amorce illisible...) : garde pour la fenetre }
Function ShowDialog(Const T, M : String; YesNo : Boolean) : Boolean;
Begin
 WFailMsg := Copy(M, 1, 120);
 ShowDialog := False;
End;

{ Lire N secteurs du volume a partir du secteur Sec (relatif au volume) }
Function RawRead(Sec, N : LongInt; P : Pointer) : Boolean;
Var
 A : Array[0..2] of LongInt;
Begin
 Yield;
 If WAbort <> 0 Then
 Begin
  RawRead := False;
  Exit;
 End;
 A[0] := Sec; A[1] := N; A[2] := LongInt(P);
 RawRead := KDisk(18, Drv, LongInt(@A)) = 0;
End;

Function ReadSector(Sec : LongInt) : Boolean;
Begin
 ReadSector := RawRead(Sec, 1, @SectorBuffer);
End;

{ ==================================================================== }
{ Verification en 32 bits : FAT12, FAT16, FAT32, NTFS et HPFS          }
{ Moteur de SCANDISK.PAS de Pasdows 95 (DOS/SCANDISK.PAS), le meme que }
{ celui de CHKDSK. Les erreurs sont notees dans un journal (rapport) ; }
{ aucune ecriture n'est faite sur le disque. Changements pour OS2-Zero : }
{ lecture par KrnDiskCtl 18 (RawRead), activite et progression gardees }
{ pour la fenetre (ShowActivity, ShowProgress), taille du volume donnee }
{ par le noyau (TotSecOf), tableaux gardes par PermBuf (rendus avant la }
{ verification suivante).                                              }
{ ==================================================================== }

Const
 MaxLog = 400;
 MaxRuns = 512;

Type
 TRunList = Record
  N: LongInt;
  V, L, C: Array[0..MaxRuns - 1] of LongInt;  { VCN, longueur, LCN (-1 : creux) }
 End;

Var
 LogMsg: Array[0..MaxLog - 1] of String[78];
 LogErr: Array[0..MaxLog - 1] of Boolean;
 LogN, NoteN: LongInt;
 PopT: Array[0..255] of Byte;
 { statistiques }
 UnitBytes, TotUnits, FreeUnits, BadUnits, FileUnits, DirUnits: LongInt;
 NFiles, NDirs, LostChains: LongInt;
 FsName: String[12];
 { FAT }
 FSpc, FRsvd, FNFat, FRootEnt, FFatSz, FRootSec, FRootSecs, FFirstData,
 FNClus, FMax, FRootClus, FEoc, FBadV, FResV, FClusB, FMedia, FFsInfo,
 FExtFlags, FBkBoot, FTotSec: LongInt;
 FatT: PLA;
 RefC: PB;
 { NTFS }
 NSpc, NCB, NTotC, NMftLcn, NMirrLcn, NRecSz, NIdxSz, NRecs: LongInt;
 MftRL, BmpRL, IdxRL: TRunList;
 BmpDataSize: LongInt;
 InUseB, IsDirB, MftBmp, CMap: PB;
 SeqA, ParRec, ParSeq: PLA;
 NIdxQ: Array[0..1023] of LongInt;
 { HPFS }
 HTot, HRoot, HList, HListN, HNB, HDirS, HDirE, HDirBmp, HNDn: LongInt;
 SMap, HBmp, DnSeen: PB;
 HDBm: Array[0..2047] of Byte;
 SB, SP: Array[0..511] of Byte;

Function LStr(V: LongInt): String;
Var
 S: String;
Begin
 Str(V, S);
 LStr := S;
End;

{ Nombre avec separateurs de milliers (espaces) }
Function NStr(V: LongInt): String;
Var
 S, R: String;
 K: LongInt;
Begin
 Str(V, S);
 R := '';
 K := 0;
 While Length(S) > 0 do Begin
  If (K > 0) and (K mod 3 = 0) and (S[Length(S)] <> '-') Then R := ' ' + R;
  R := S[Length(S)] + R;
  Delete(S, Length(S), 1);
  Inc(K);
 End;
 NStr := R;
End;

Procedure AddLog(Const S: String; Err: Boolean);Begin
 If Err Then Inc(ErrorsFound) Else Inc(NoteN);
 If LogN < MaxLog Then Begin
  LogMsg[LogN] := Copy(S, 1, 78);
  LogErr[LogN] := Err;
  Inc(LogN);
 End;
End;

Procedure AddErr(Const S: String);Begin
 AddLog(S, True);
End;

Procedure AddNote(Const S: String);Begin
 AddLog(S, False);
End;

Function RdW(P: PB; O: LongInt): LongInt;Begin
 RdW := LongInt(P^[O]) or (LongInt(P^[O + 1]) shl 8);
End;

Function RdL(P: PB; O: LongInt): LongInt;Begin
 RdL := LongInt(P^[O]) or (LongInt(P^[O + 1]) shl 8) or
        (LongInt(P^[O + 2]) shl 16) or (LongInt(P^[O + 3]) shl 24);
End;

Function BitOn(P: PB; I: LongInt): Boolean;Begin
 BitOn := ((P^[I shr 3] shr (I and 7)) and 1) <> 0;
End;

Procedure BitSet(P: PB; I: LongInt);Begin
 P^[I shr 3] := P^[I shr 3] or (1 shl (I and 7));
End;

Function NewBuf(Size: LongInt): PB;
Var
 P: PB;
Begin
 If Size < 16 Then Size := 16;
 GetMem(P, Size);
 If P <> Nil Then FillChar(P^, Size, 0);
 NewBuf := P;
End;

Function ReadErrMsg(Sec: LongInt): String;Begin
 ReadErrMsg := TL('Erreur de lecture au secteur ', 'Read error at sector ') +
               LStr(Sec);
End;

{ Le type du systeme de fichiers est affiche par la fenetre }
Procedure ShowFsLine(Const S: String);Begin
End;

{ Activite en cours : ligne d'etat de la fenetre }
Procedure ShowActivity(Const S: String);Begin
 WStatus := Copy(S, 1, 90);
 Yield;
End;

{ Taille de la partition (KrnDiskCtl 17) }
Function TotSecOf: LongInt;Begin
 TotSecOf := VolSecs;
End;

{ -------------------------------------------------------------------- }
{ Detection du systeme de fichiers d'apres le secteur d'amorce          }
{ -------------------------------------------------------------------- }

Function DetectFs: Boolean;
Var
 P: PB;
 Oem: String;
 K, V: LongInt;
Begin
 DetectFs := False;
 For K := 0 to 255 do Begin
  V := K;
  PopT[K] := 0;
  While V <> 0 do Begin
   PopT[K] := PopT[K] + (V and 1);
   V := V shr 1;
  End;
 End;
 If Not ReadSector(0) Then Exit;
 P := @SectorBuffer;
 Oem := '';
 For K := 3 to 10 do Oem := Oem + Chr(P^[K]);
 If Oem = 'NTFS    ' Then FsType := fsNTFS
  Else
 Begin
  FsType := fsFAT16;
  { HPFS : superbloc au secteur 16 }
  If ReadSector(16) and (RdL(@SectorBuffer, 0) = LongInt($F995E849)) and
     (RdL(@SectorBuffer, 4) = LongInt($FA53E9C5)) Then FsType := fsHPFS
  Else Begin
   If Not ReadSector(0) Then Exit;
   P := @SectorBuffer;
   If (RdW(P, 22) = 0) and (RdL(P, 36) <> 0) Then FsType := fsFAT32;
  End;
 End;
 If Not ReadSector(0) Then Exit;
 P := @SectorBuffer;
 If RdW(P, 11) <> 512 Then Begin
  ShowDialog(TL('Erreur', 'Error'),
             TL('Taille de secteur non prise en charge : ',
                'Unsupported sector size: ') + LStr(RdW(P, 11)), False);
  Exit;
 End;
 Case FsType of
  fsNTFS: Begin
   FsName := 'NTFS';
   NSpc := P^[13];
   If NSpc > 128 Then NSpc := 1 shl (256 - NSpc);
   TotalSectors := RdL(P, $28);
   NMftLcn := RdL(P, $30);
   NMirrLcn := RdL(P, $38);
   V := ShortInt(P^[$40]);
   If V > 0 Then NRecSz := V * NSpc * 512 Else NRecSz := 1 shl (-V);
   V := ShortInt(P^[$44]);
   If V > 0 Then NIdxSz := V * NSpc * 512 Else NIdxSz := 1 shl (-V);
   NCB := NSpc * 512;
   If NSpc = 0 Then NTotC := 0 Else NTotC := TotalSectors div NSpc;
   UnitBytes := NCB;
   TotUnits := NTotC;
  End;
  fsHPFS: Begin
   FsName := 'HPFS';
   If Not ReadSector(16) Then Exit;
   Move(SectorBuffer, SB, 512);
   If Not ReadSector(17) Then Exit;
   Move(SectorBuffer, SP, 512);
   HTot := RdL(@SB, 16);
   TotalSectors := HTot;
   UnitBytes := 512;
   TotUnits := HTot;
  End;
  Else Begin
   FSpc := P^[13];
   FRsvd := RdW(P, 14);
   FNFat := P^[16];
   FRootEnt := RdW(P, 17);
   FTotSec := RdW(P, 19);
   If FTotSec = 0 Then FTotSec := RdL(P, 32);
   FMedia := P^[21];
   FFatSz := RdW(P, 22);
   If FFatSz = 0 Then FFatSz := RdL(P, 36);
   FExtFlags := RdW(P, 40);
   FRootClus := RdL(P, 44);
   FFsInfo := RdW(P, 48);
   FBkBoot := RdW(P, 50);
   TotalSectors := FTotSec;
   If (FSpc = 0) or (FNFat = 0) or (FFatSz = 0) or (FTotSec = 0) Then Begin
    ShowDialog(TL('Erreur', 'Error'),
               TL('Secteur d''amorce invalide : syst'#138'me de fichiers '+
                  'inconnu.', 'Invalid boot sector: unknown file system.'),
               False);
    Exit;
   End;
   FRootSec := FRsvd + FNFat * FFatSz;
   FRootSecs := (FRootEnt * 32 + 511) div 512;
   FFirstData := FRootSec + FRootSecs;
   FNClus := (FTotSec - FFirstData) div FSpc;
   FMax := FNClus + 1;
   FClusB := FSpc * 512;
   If FsType <> fsFAT32 Then Begin
    If FNClus < 4085 Then FsType := fsFAT12 Else FsType := fsFAT16;
   End;
   Case FsType of
    fsFAT12: Begin
     FsName := 'FAT12'; FEoc := $FF8; FBadV := $FF7; FResV := $FF0;
    End;
    fsFAT16: Begin
     FsName := 'FAT16'; FEoc := $FFF8; FBadV := $FFF7; FResV := $FFF0;
    End;
    Else Begin
     FsName := 'FAT32'; FEoc := $0FFFFFF8; FBadV := $0FFFFFF7;
     FResV := $0FFFFFF0;
    End;
   End;
   UnitBytes := FClusB;
   TotUnits := FNClus;
  End;
 End;
 Trace('systeme de fichiers ' + FsName + ', ' + LStr(TotUnits) + ' unites');
 ShowFsLine(TL('Syst'#138'me de fichiers d'#130'tect'#130' : ',
               'Detected file system: ') + FsName + ' (' + NStr(TotUnits) +
            TL(' unit'#130's de ', ' units of ') + NStr(UnitBytes) +
            TL(' octets)', ' bytes)'));
 If Big = Nil Then GetMem(Big, 65536);
 If Big2 = Nil Then GetMem(Big2, 65536);
 DetectFs := True;
End;

{ ==================================================================== }
{ FAT12, FAT16 et FAT32                                                }
{ ==================================================================== }

Function FClusSec(C: LongInt): LongInt;Begin
 FClusSec := FFirstData + (C - 2) * FSpc;
End;

Function FNeedBytes: LongInt;Begin
 Case FsType of
  fsFAT12: FNeedBytes := ((FMax + 1) * 3) div 2 + 2;
  fsFAT16: FNeedBytes := (FMax + 1) * 2;
  Else FNeedBytes := (FMax + 1) * 4;
 End;
End;

Procedure FatBoot;
Var
 P: PB;
 K: LongInt;
 Same: Boolean;
Begin
 P := @SectorBuffer;
 ShowActivity(TL('Lecture du secteur d''amorce...', 'Reading the boot sector...'));
 If Not ReadSector(0) Then Begin
  AddErr(ReadErrMsg(0));
  Exit;
 End;
 If RdW(P, 510) <> $AA55 Then
  AddErr(TL('Signature AA55h absente du secteur d''amorce',
            'Boot sector signature AA55h missing'));
 If Not ((FMedia = $F0) or (FMedia >= $F8)) Then
  AddErr(TL('Descripteur de m'#130'dia invalide : ', 'Invalid media descriptor: ') +
         IntToHex(FMedia, 2) + 'h');
 If (FSpc and (FSpc - 1)) <> 0 Then
  AddErr(TL('Secteurs par unit'#130' invalide : ', 'Invalid sectors per cluster: ') +
         LStr(FSpc));
 If FNClus < 1 Then AddErr(TL('Volume sans unit'#130' d''allocation',
                              'Volume has no data clusters'));
 If (FsType = fsFAT32) and (FBkBoot <> 0) and (FBkBoot < FRsvd) Then Begin
  Move(SectorBuffer, Big^, 512);
  If ReadSector(FBkBoot) Then Begin
   Same := True;
   For K := 0 to 89 do
    If Big^[K] <> SectorBuffer[K] Then Same := False;
   If Not Same Then
    AddErr(TL('La copie du secteur d''amorce (secteur ', 'Backup boot sector (sector ') +
           LStr(FBkBoot) + TL(') diff'#138're de l''original', ') differs from the original'));
  End Else AddErr(ReadErrMsg(FBkBoot));
 End;
 If (FsType = fsFAT32) and (FFsInfo <> 0) and (FFsInfo < FRsvd) Then Begin
  If ReadSector(FFsInfo) Then Begin
   If (RdL(P, 0) <> $41615252) or (RdL(P, 484) <> $61417272) Then
    AddErr(TL('Secteur FSInfo invalide (signatures)', 'Invalid FSInfo sector (signatures)'));
  End Else AddErr(ReadErrMsg(FFsInfo));
 End;
 If FsType = fsFAT32 Then Begin
  If (FRootClus < 2) or (FRootClus > FMax) Then
   AddErr(TL('Cluster du r'#130'pertoire racine invalide : ', 'Invalid root directory cluster: ') +
          LStr(FRootClus));
 End;
End;

{ Lecture de la premiere FAT et comparaison avec les copies }
Function FatLoad: Boolean;
Var
 NSec, S, N, K, I, E, O, Diff, Ent: LongInt;
 Whole: PB;
Begin
 FatLoad := False;
 FatT := Nil;
 RefC := Nil;
 FatT := PLA(PermBuf((FMax + 2) * 4));
 RefC := PB(PermBuf(FMax + 2));
 If (FatT = Nil) or (RefC = Nil) Then Begin
  AddErr(TL('M'#130'moire insuffisante pour la FAT', 'Not enough memory for the FAT'));
  Exit;
 End;
 FillChar(FatT^, (FMax + 2) * 4, 0);
 NSec := (FNeedBytes + 511) div 512;
 If NSec > FFatSz Then Begin
  AddErr(TL('La FAT est trop petite pour le nombre d''unit'#130's du volume',
            'The FAT is too small for the number of clusters'));
  NSec := FFatSz;
 End;
 Ent := FMax + 1;
 ShowActivity(TL('Lecture de la FAT (', 'Reading the FAT (') + LStr(NSec) +
              TL(' secteurs, ', ' sectors, ') + NStr(FNClus) + ' clusters)...');
 If FsType = fsFAT12 Then Begin
  Whole := NewBuf(NSec * 512 + 4);
  S := 0;
  While S < NSec do Begin
   N := NSec - S;
   If N > 64 Then N := 64;
   If Not RawRead(FRsvd + S, N, @Whole^[S * 512]) Then Begin
    AddErr(ReadErrMsg(FRsvd + S));
    FreeMem(Whole, NSec * 512 + 4);
    Exit;
   End;
   S := S + N;
  End;
  For I := 0 to Ent do Begin
   O := (I * 3) div 2;
   If O + 1 >= NSec * 512 Then Break;
   If (I and 1) = 0 Then E := RdW(Whole, O) and $FFF
                    Else E := RdW(Whole, O) shr 4;
   FatT^[I] := E;
  End;
  FreeMem(Whole, NSec * 512 + 4);
 End
  Else
 Begin
  S := 0;
  While S < NSec do Begin
   N := NSec - S;
   If N > 128 Then N := 128;
   ProgressStep(S, NSec, 2, 15);
   If Not RawRead(FRsvd + S, N, Big) Then Begin
    AddErr(ReadErrMsg(FRsvd + S));
    Exit;
   End;
   If FsType = fsFAT16 Then Begin
    For K := 0 to N * 256 - 1 do Begin
     I := S * 256 + K;
     If I > Ent Then Break;
     FatT^[I] := RdW(Big, K * 2);
    End;
   End
    Else
   Begin
    For K := 0 to N * 128 - 1 do Begin
     I := S * 128 + K;
     If I > Ent Then Break;
     FatT^[I] := RdL(Big, K * 4) and $0FFFFFFF;
    End;
   End;
   S := S + N;
  End;
 End;
 FatLoad := True;
 If (FatT^[0] and $FF) <> FMedia Then
  AddErr(TL('La premi'#138're entr'#130'e de la FAT ne contient pas le descripteur de m'#130'dia',
            'First FAT entry does not hold the media descriptor'));
 { comparer les copies (sauf FAT32 sans miroir) }
 If (FsType = fsFAT32) and ((FExtFlags and $80) <> 0) Then Exit;
 If FNFat > 1 Then
  ShowActivity(TL('Comparaison des copies de la FAT...', 'Comparing the FAT copies...'));
 For K := 1 to FNFat - 1 do Begin
  S := 0;
  Diff := -1;
  While (S < NSec) and (Diff < 0) do Begin
   N := NSec - S;
   If N > 128 Then N := 128;
   ProgressStep(S, NSec, 15, 25);
   If Not RawRead(FRsvd + S, N, Big) Then Break;
   If Not RawRead(FRsvd + K * FFatSz + S, N, Big2) Then Begin
    AddErr(ReadErrMsg(FRsvd + K * FFatSz + S));
    Break;
   End;
   For I := 0 to N * 512 - 1 do
    If Big^[I] <> Big2^[I] Then Begin
     Diff := S + I div 512;
     Break;
    End;
   S := S + N;
  End;
  If Diff >= 0 Then
   AddErr(TL('La copie ', 'FAT copy ') + LStr(K + 1) +
          TL(' de la FAT diff'#138're de la premi'#138're (secteur ',
             ' differs from the first one (sector ') + LStr(Diff) + TL(' de la FAT)', ' of the FAT)'));
 End;
End;

{ Suivre la chaine qui commence en Start et marquer ses unites ;
  renvoie le nombre d'unites }
Function FMark(Start: LongInt; Const Nm: String): LongInt;
Var
 C, Nx, Cnt: LongInt;
Begin
 C := Start;
 Cnt := 0;
 While (C >= 2) and (C <= FMax) do Begin
  If RefC^[C] <> 0 Then Begin
   Inc(CrossLinkedFiles);
   AddErr(Nm + TL(' : lien crois'#130' ou boucle au cluster ', ': cross-link or loop at cluster ') +
          LStr(C));
   Break;
  End;
  RefC^[C] := 1;
  Inc(Cnt);
  Nx := FatT^[C];
  If Nx >= FEoc Then Break;
  If Nx = 0 Then Begin
   AddErr(Nm + TL(' : cha'#140'ne interrompue (cluster libre apr'#138's ',
                  ': broken chain (free cluster after ') + LStr(C) + ')');
   Break;
  End;
  If Nx = FBadV Then Begin
   AddErr(Nm + TL(' : la cha'#140'ne contient un cluster d'#130'fectueux',
                  ': chain contains a bad cluster'));
   Break;
  End;
  If (Nx < 2) or (Nx > FMax) Then Begin
   AddErr(Nm + TL(' : cluster suivant invalide (', ': invalid next cluster (') +
          LStr(Nx) + TL(') apr'#138's ', ') after ') + LStr(C));
   Break;
  End;
  C := Nx;
 End;
 FMark := Cnt;
End;

{ Nom 8.3 d'une entree de repertoire }
Function FEntName(P: PB; O: LongInt): String;
Var
 S, E: String;
 K: LongInt;
Begin
 S := '';
 For K := 0 to 7 do S := S + Chr(P^[O + K]);
 While (Length(S) > 0) and (S[Length(S)] = ' ') do Delete(S, Length(S), 1);
 If (Length(S) > 0) and (S[1] = #5) Then S[1] := #229;
 E := '';
 For K := 8 to 10 do E := E + Chr(P^[O + K]);
 While (Length(E) > 0) and (E[Length(E)] = ' ') do Delete(E, Length(E), 1);
 If E <> '' Then S := S + '.' + E;
 FEntName := S;
End;

Function FIsRoot(C: LongInt): Boolean;Begin
 FIsRoot := (C = 0) or ((FsType = fsFAT32) and (C = FRootClus));
End;

Var
 FDirsDone: LongInt;

Procedure FScanDir(Clus, Parent: LongInt; Path: String; Depth: LongInt);
Var
 P: PB;
 BlkSz, C, Nx, K, O, Cnt, Start, Size, Chain, Need, Exp, Lp: LongInt;
 A: Byte;
 Nm: String;
 Fin, Ok: Boolean;
Begin
 If Depth > 60 Then Begin
  AddErr(Path + TL(' : r'#130'pertoires trop imbriqu'#130's', ': directories nested too deep'));
  Exit;
 End;
 Inc(FDirsDone);
 If NDirs > 0 Then ProgressStep(FDirsDone, NDirs + 1, 30, 60);
 If (FDirsDone and 15) = 1 Then
  ShowActivity(TL('R'#130'pertoires examin'#130's : ', 'Directories checked: ') +
               NStr(FDirsDone) + TL(', fichiers : ', ', files: ') + NStr(NFiles));
 If Clus = 0 Then BlkSz := FRootSecs * 512 Else BlkSz := FClusB;
 If BlkSz <= 0 Then Exit;
 P := NewBuf(BlkSz);
 C := Clus;
 Fin := False;
 Cnt := 0;
 Lp := 0;
 Repeat
  If Clus = 0 Then Ok := RawRead(FRootSec, FRootSecs, P)
              Else Ok := RawRead(FClusSec(C), FSpc, P);
  If Not Ok Then Begin
   AddErr(Path + ' : ' + ReadErrMsg(FClusSec(C)));
   Break;
  End;
  For K := 0 to BlkSz div 32 - 1 do Begin
   O := K * 32;
   If P^[O] = 0 Then Begin
    Fin := True;
    Break;
   End;
   A := P^[O + 11];
   If (P^[O] <> $E5) and (A <> $0F) and ((A and 8) = 0) Then Begin
    Nm := FEntName(P, O);
    Start := RdW(P, O + 26);
    If FsType = fsFAT32 Then Start := Start or (RdW(P, O + 20) shl 16);
    Size := RdL(P, O + 28);
    If P^[O] = Ord('.') Then Begin
     If FIsRoot(Clus) Then
      AddErr(Path + TL(' : entr'#130'e "', ': entry "') + Nm +
             TL('" dans le r'#130'pertoire racine', '" in the root directory'))
     Else If Nm = '.' Then Begin
      If Start <> Clus Then
       AddErr(Path + TL(' : entr'#130'e "." invalide', ': invalid "." entry'));
     End
      Else
     Begin
      If FIsRoot(Parent) Then Exp := 0 Else Exp := Parent;
      If Start <> Exp Then
       AddErr(Path + TL(' : entr'#130'e ".." invalide', ': invalid ".." entry'));
     End;
    End
     Else
    If (A and $10) <> 0 Then Begin
     Inc(NDirs);
     If (Start < 2) or (Start > FMax) Then
      AddErr(Path + Nm + TL(' : cluster de d'#130'part invalide (', ': invalid start cluster (') +
             LStr(Start) + ')')
     Else If RefC^[Start] <> 0 Then Begin
      Inc(CrossLinkedFiles);
      AddErr(Path + Nm + TL(' : r'#130'pertoire en lien crois'#130,
                            ': cross-linked directory'));
     End
      Else
     Begin
      Chain := FMark(Start, Path + Nm);
      DirUnits := DirUnits + Chain;
      FScanDir(Start, Clus, Path + Nm + '\', Depth + 1);
     End;
    End
     Else
    Begin
     Inc(NFiles);
     If Size = 0 Then Begin
      If Start <> 0 Then Begin
       If (Start >= 2) and (Start <= FMax) and (RefC^[Start] = 0) Then
        FileUnits := FileUnits + FMark(Start, Path + Nm);
       AddErr(Path + Nm + TL(' : fichier vide avec des clusters',
                             ': empty file with clusters allocated'));
      End;
     End
      Else
     If (Start < 2) or (Start > FMax) Then
      AddErr(Path + Nm + TL(' : cluster de d'#130'part invalide (', ': invalid start cluster (') +
             LStr(Start) + ')')
     Else Begin
      Chain := FMark(Start, Path + Nm);
      FileUnits := FileUnits + Chain;
      Need := ((((Size - 1) shr 9) + 1) + FSpc - 1) div FSpc;
      If Chain <> Need Then
       AddErr(Path + Nm + TL(' : la taille (', ': size (') + NStr(Size) +
              TL(' octets) ne correspond pas '#133' la cha'#140'ne (',
                 ' bytes) does not match the chain (') + LStr(Chain) +
              TL(' clusters)', ' clusters)'));
     End;
    End;
   End;
  End;
  If Fin or (Clus = 0) Then Break;
  Nx := FatT^[C];
  If (Nx >= FEoc) or (Nx < 2) or (Nx > FMax) Then Break;
  Inc(Cnt);
  If Cnt > FNClus Then Break;
  C := Nx;
  Inc(Lp);
 Until False;
 FreeMem(P, BlkSz);
End;

Procedure FatDirs;Begin
 FDirsDone := 0;
 If FsType = fsFAT32 Then Begin
  If (FRootClus >= 2) and (FRootClus <= FMax) Then Begin
   DirUnits := DirUnits + FMark(FRootClus, DrivePath + '\');
   FScanDir(FRootClus, FRootClus, DrivePath + '\', 0);
  End;
 End
  Else
 FScanDir(0, 0, DrivePath + '\', 0);
End;

{ Valeurs de la FAT : pointeurs hors du volume, vers un cluster libre... }
Procedure FatChains;
Var
 I, V, Bad, Out, ToFree, Res: LongInt;
Begin
 Bad := 0; Out := 0; ToFree := 0; Res := 0;
 ShowActivity(TL('V'#130'rification des cha'#140'nes de clusters...', 'Checking cluster chains...'));
 For I := 2 to FMax do Begin
  If (I and 4095) = 0 Then ProgressStep(I, FMax, 60, 80);
  V := FatT^[I];
  If V = 0 Then Continue;
  If V = FBadV Then Inc(Bad)
  Else If V >= FEoc Then
  Else If V >= FResV Then Begin
   Inc(Res);
   If Res <= 3 Then AddErr(TL('Valeur r'#130'serv'#130'e dans la FAT au cluster ',
                              'Reserved FAT value at cluster ') + LStr(I));
  End
  Else If (V < 2) or (V > FMax) Then Begin
   Inc(Out);
   If Out <= 5 Then AddErr(TL('Le cluster ', 'Cluster ') + LStr(I) +
                           TL(' pointe hors du volume (', ' points outside the volume (') +
                           LStr(V) + ')');
  End
  Else If FatT^[V] = 0 Then Begin
   Inc(ToFree);
   If ToFree <= 5 Then AddErr(TL('Le cluster ', 'Cluster ') + LStr(I) +
                              TL(' pointe vers le cluster libre ', ' points to free cluster ') +
                              LStr(V));
  End;
 End;
 If Out > 5 Then AddErr(LStr(Out) + TL(' pointeurs hors du volume en tout',
                                        ' pointers outside the volume in all'));
 If ToFree > 5 Then AddErr(LStr(ToFree) + TL(' pointeurs vers des clusters libres en tout',
                                              ' pointers to free clusters in all'));
 BadUnits := Bad;
End;

{ Unites perdues (allouees dans la FAT mais d'aucun fichier) }
Procedure FatLost;
Var
 I, V, Lost, Free: LongInt;
 P: PB;
Begin
 Lost := 0;
 Free := 0;
 ShowActivity(TL('Recherche des unit'#130's d''allocation perdues...', 'Looking for lost allocation units...'));
 For I := 2 to FMax do Begin
  If (I and 4095) = 0 Then ProgressStep(I, FMax, 80, 90);
  V := FatT^[I];
  If V = 0 Then Inc(Free)
  Else If (V <> FBadV) and (RefC^[I] = 0) Then Begin
   Inc(Lost);
   RefC^[I] := 3;
  End;
 End;
 LostChains := 0;
 If Lost > 0 Then Begin
  For I := 2 to FMax do
   If RefC^[I] >= 3 Then Begin
    V := FatT^[I];
    If (V >= 2) and (V <= FMax) and (RefC^[V] >= 3) Then RefC^[V] := 4;
   End;
  For I := 2 to FMax do If RefC^[I] = 3 Then Inc(LostChains);
  LostClusters := Lost;
  AddErr(NStr(Lost) + TL(' unit'#130's d''allocation perdues dans ', ' lost allocation units in ') +
         LStr(LostChains) + TL(' cha'#140'ne(s)', ' chain(s)'));
 End;
 FreeUnits := Free;
 If (FsType = fsFAT32) and (FFsInfo <> 0) and (FFsInfo < FRsvd) and
    ReadSector(FFsInfo) Then Begin
  P := @SectorBuffer;
  V := RdL(P, 488);
  If (RdL(P, 0) = $41615252) and (V <> -1) and (V <> Free) Then
   AddNote(TL('Remarque : FSInfo indique ', 'Note: FSInfo reports ') + NStr(V) +
           TL(' clusters libres au lieu de ', ' free clusters instead of ') + NStr(Free));
 End;
End;

{ ==================================================================== }
{ NTFS                                                                 }
{ ==================================================================== }

{ LCN du VCN Vcn d'un attribut (Cnt : clusters restants dans l'extension) ;
  -1 pour un creux, -2 si le VCN n'est pas decrit }
Function RunLcn(Var R: TRunList; Vcn: LongInt; Var Cnt: LongInt): LongInt;
Var
 K: LongInt;
Begin
 RunLcn := -2;
 Cnt := 0;
 For K := 0 to R.N - 1 do
  If (Vcn >= R.V[K]) and (Vcn < R.V[K] + R.L[K]) Then Begin
   Cnt := R.V[K] + R.L[K] - Vcn;
   If R.C[K] < 0 Then RunLcn := -1 Else RunLcn := R.C[K] + (Vcn - R.V[K]);
   Exit;
  End;
End;

{ Lire Len octets (multiple de 512) d'un attribut non resident a partir
  de l'octet Off (multiple de 512) }
Function StreamRead(Var R: TRunList; Off, Len: LongInt; P: PB): Boolean;
Var
 Vcn, Within, Lcn, Cnt, Avail, N, Pos: LongInt;
Begin
 StreamRead := False;
 Pos := 0;
 While Len > 0 do Begin
  Vcn := Off div NCB;
  Within := Off mod NCB;
  Lcn := RunLcn(R, Vcn, Cnt);
  If Lcn = -2 Then Exit;
  Avail := Cnt * NCB - Within;
  N := Len;
  If N > Avail Then N := Avail;
  If Lcn = -1 Then FillChar(P^[Pos], N, 0)
  Else If Not RawRead(Lcn * NSpc + Within div 512, N div 512, @P^[Pos]) Then Exit;
  Pos := Pos + N;
  Off := Off + N;
  Len := Len - N;
 End;
 StreamRead := True;
End;

{ Correctifs de fin de secteur (USA) d'un enregistrement FILE ou INDX }
Function Fixup(P: PB; B, Size: LongInt): Boolean;
Var
 UOfs, UCnt, Usn, K: LongInt;
Begin
 Fixup := False;
 UOfs := RdW(P, B + 4);
 UCnt := RdW(P, B + 6);
 If (UCnt < 2) or (UOfs + UCnt * 2 > Size) or ((UCnt - 1) * 512 > Size) Then Exit;
 Usn := RdW(P, B + UOfs);
 For K := 1 to UCnt - 1 do Begin
  If RdW(P, B + K * 512 - 2) <> Usn Then Exit;
  P^[B + K * 512 - 2] := P^[B + UOfs + K * 2];
  P^[B + K * 512 - 1] := P^[B + UOfs + K * 2 + 1];
 End;
 Fixup := True;
End;

{ Liste des extensions (mapping pairs) de l'attribut non resident en A }
Function ParseRuns(P: PB; A: LongInt; Var R: TRunList): Boolean;
Var
 O, AEnd, H, LB, OB, K, Len, Delta, Lcn, Vcn: LongInt;
Begin
 ParseRuns := False;
 R.N := 0;
 Vcn := RdL(P, A + 16);
 Lcn := 0;
 O := A + RdW(P, A + 32);
 AEnd := A + RdL(P, A + 4);
 While (O < AEnd) and (P^[O] <> 0) do Begin
  H := P^[O];
  LB := H and 15;
  OB := H shr 4;
  If (LB = 0) or (LB > 8) or (OB > 8) or (O + 1 + LB + OB > AEnd) Then Exit;
  Len := 0;
  For K := LB - 1 downto 0 do
   If K < 4 Then Len := (Len shl 8) or P^[O + 1 + K];
  Delta := 0;
  If OB > 0 Then Begin
   For K := OB - 1 downto 0 do
    If K < 4 Then Delta := (Delta shl 8) or P^[O + 1 + LB + K];
   If (OB < 4) and ((P^[O + LB + OB] and $80) <> 0) Then
    Delta := Delta - (LongInt(1) shl (8 * OB));
  End;
  O := O + 1 + LB + OB;
  If R.N < MaxRuns Then Begin
   R.V[R.N] := Vcn;
   R.L[R.N] := Len;
   If OB = 0 Then R.C[R.N] := -1
   Else Begin
    Lcn := Lcn + Delta;
    R.C[R.N] := Lcn;
   End;
   Inc(R.N);
  End
   Else
  Begin
   If OB > 0 Then Lcn := Lcn + Delta;
  End;
  Vcn := Vcn + Len;
 End;
 ParseRuns := True;
End;

{ Premier attribut de type T dans l'enregistrement en B (-1 s'il manque) ;
  Named : False pour l'attribut sans nom }
Function FindAttr(P: PB; B, T: LongInt; NoName: Boolean): LongInt;
Var
 A, L, Used, K: LongInt;
Begin
 FindAttr := -1;
 A := RdW(P, B + 20);
 Used := RdL(P, B + 24);
 K := 0;
 While (A + 16 <= Used) and (K < 200) do Begin
  If RdL(P, B + A) = -1 Then Exit;
  L := RdL(P, B + A + 4);
  If (L < 16) or (A + L > Used) Then Exit;
  If (RdL(P, B + A) = T) and ((Not NoName) or (P^[B + A + 9] = 0)) Then Begin
   FindAttr := B + A;
   Exit;
  End;
  A := A + L;
  Inc(K);
 End;
End;

Function NtfsBoot: Boolean;
Var
 P: PB;
 K: LongInt;
 Same: Boolean;
Begin
 NtfsBoot := False;
 P := @SectorBuffer;
 If Not ReadSector(0) Then Begin
  AddErr(ReadErrMsg(0));
  Exit;
 End;
 If RdW(P, 510) <> $AA55 Then
  AddErr(TL('Signature AA55h absente du secteur d''amorce', 'Boot sector signature AA55h missing'));
 If (NSpc = 0) or ((NSpc and (NSpc - 1)) <> 0) Then Begin
  AddErr(TL('Secteurs par cluster invalide', 'Invalid sectors per cluster'));
  Exit;
 End;
 If (NRecSz < 512) or (NRecSz > 4096) Then Begin
  AddErr(TL('Taille des enregistrements de la MFT invalide : ', 'Invalid MFT record size: ') +
         LStr(NRecSz));
  Exit;
 End;
 If (NIdxSz < 512) or (NIdxSz > 65536) Then
  AddErr(TL('Taille des blocs d''index invalide : ', 'Invalid index block size: ') + LStr(NIdxSz));
 If (NMftLcn <= 0) or (NMftLcn >= NTotC) Then Begin
  AddErr(TL('Position de la MFT invalide', 'Invalid MFT location'));
  Exit;
 End;
 If (NMirrLcn <= 0) or (NMirrLcn >= NTotC) Then
  AddErr(TL('Position de $MFTMirr invalide', 'Invalid $MFTMirr location'));
 { copie du secteur d'amorce au dernier secteur }
 Move(SectorBuffer, Big^, 512);
 If ReadSector(TotalSectors) Then Begin
  Same := True;
  For K := 0 to 511 do If Big^[K] <> SectorBuffer[K] Then Same := False;
  If Not Same Then
   AddErr(TL('La copie du secteur d''amorce (dernier secteur) diff'#138're de l''original',
             'Backup boot sector (last sector) differs from the original'));
 End;
 NtfsBoot := True;
End;

Procedure MarkRuns(Var R: TRunList; Rec: LongInt);
Var
 K, C, Dup, Out: LongInt;
Begin
 Dup := 0;
 Out := 0;
 For K := 0 to R.N - 1 do
  If R.C[K] >= 0 Then Begin
   C := R.C[K];
   While C < R.C[K] + R.L[K] do Begin
    If (C < 0) or (C >= NTotC) Then Inc(Out)
    Else If BitOn(CMap, C) Then Inc(Dup)
    Else BitSet(CMap, C);
    Inc(C);
   End;
  End;
 If Out > 0 Then
  AddErr(TL('Enregistrement ', 'Record ') + LStr(Rec) + ' : ' + LStr(Out) +
         TL(' clusters hors du volume', ' clusters outside the volume'));
 If Dup > 0 Then Begin
  Inc(CrossLinkedFiles);
  AddErr(TL('Enregistrement ', 'Record ') + LStr(Rec) + ' : ' + LStr(Dup) +
         TL(' clusters d'#130'j'#133' utilis'#130's (liens crois'#130's)',
            ' clusters already in use (cross-links)'));
 End;
End;

Function RunTotal(Var R: TRunList): LongInt;
Var
 K, T: LongInt;
Begin
 T := 0;
 For K := 0 to R.N - 1 do If R.C[K] >= 0 Then T := T + R.L[K];
 RunTotal := T;
End;

{ Enregistrement 0 ($MFT), $MFTMirr, puis parcours de toute la MFT }
Function NtfsMft: Boolean;
Var
 A, K, R, R0, Cnt, B, Flags, Used, FirstA, T, L, VO, Base, NBad, NHdr,
 NFix, AttrN, MirrN, Sz: LongInt;
 Same, IsBase: Boolean;
 RL: TRunList;
Begin
 NtfsMft := False;
 { $MFT : enregistrement 0 lu directement }
 If Not RawRead(NMftLcn * NSpc, NRecSz div 512, Big) Then Begin
  AddErr(ReadErrMsg(NMftLcn * NSpc));
  Exit;
 End;
 If (RdL(Big, 0) <> $454C4946) or Not Fixup(Big, 0, NRecSz) Then Begin
  AddErr(TL('Enregistrement 0 de la MFT ($MFT) illisible', 'MFT record 0 ($MFT) is unreadable'));
  Exit;
 End;
 A := FindAttr(Big, 0, $80, True);
 If (A < 0) or (Big^[A + 8] = 0) or Not ParseRuns(Big, A, MftRL) Then Begin
  AddErr(TL('Attribut $DATA de $MFT absent ou invalide', '$MFT $DATA attribute missing or invalid'));
  Exit;
 End;
 NRecs := RdL(Big, A + 48) div NRecSz;
 If (RdL(Big, A + 52) <> 0) or (NRecs <= 16) Then Begin
  AddErr(TL('Taille de la MFT invalide', 'Invalid MFT size'));
  Exit;
 End;
 If MftRL.C[0] <> NMftLcn Then
  AddErr(TL('La MFT ne commence pas au cluster indiqu'#130' par le secteur d''amorce',
            'The MFT does not start at the cluster given by the boot sector'));
 { bitmap de la MFT }
 Sz := ((NRecs + 7) div 8 + 511) and not 511;
 MftBmp := PB(PermBuf(Sz + 512));
 A := FindAttr(Big, 0, $B0, True);
 If A < 0 Then AddErr(TL('Attribut $BITMAP de $MFT absent', '$MFT $BITMAP attribute missing'))
 Else If Big^[A + 8] = 0 Then Begin
  L := RdL(Big, A + 16);
  If L > Sz Then L := Sz;
  Move(Big^[A + RdW(Big, A + 20)], MftBmp^, L);
 End
  Else
 Begin
  If ParseRuns(Big, A, RL) Then Begin
   L := (RdL(Big, A + 40) + 511) and not 511;
   If L > Sz Then L := Sz;
   If Not StreamRead(RL, 0, L, MftBmp) Then
    AddErr(TL('Lecture du bitmap de la MFT impossible', 'Cannot read the MFT bitmap'));
  End;
 End;
 { $MFTMirr : les 4 premiers enregistrements }
 MirrN := 4;
 If MirrN * NRecSz > 65536 Then MirrN := 65536 div NRecSz;
 If StreamRead(MftRL, 0, MirrN * NRecSz, Big) and
    RawRead(NMirrLcn * NSpc, MirrN * NRecSz div 512, Big2) Then Begin
  Same := True;
  For K := 0 to MirrN * NRecSz - 1 do If Big^[K] <> Big2^[K] Then Same := False;
  If Not Same Then
   AddErr(TL('$MFTMirr ne correspond pas aux premiers enregistrements de la MFT',
             '$MFTMirr does not match the first MFT records'));
 End
  Else
 AddErr(TL('Lecture de $MFTMirr impossible', 'Cannot read $MFTMirr'));
 { tableaux par enregistrement et carte des clusters }
 InUseB := PB(PermBuf(NRecs div 8 + 8));
 IsDirB := PB(PermBuf(NRecs div 8 + 8));
 SeqA := PLA(PermBuf(NRecs * 4 + 8));
 ParRec := PLA(PermBuf(NRecs * 4 + 8));
 ParSeq := PLA(PermBuf(NRecs * 4 + 8));
 CMap := PB(PermBuf(NTotC div 8 + 8));
 If (SeqA = Nil) or (ParRec = Nil) or (ParSeq = Nil) or (CMap = Nil) Then Begin
  AddErr(TL('M'#130'moire insuffisante', 'Not enough memory'));
  Exit;
 End;
 For R := 0 to NRecs - 1 do Begin
  SeqA^[R] := 0;
  ParRec^[R] := -1;
  ParSeq^[R] := 0;
 End;
 NBad := 0; NHdr := 0; NFix := 0; AttrN := 0;
 BmpRL.N := 0;
 BmpDataSize := 0;
 R0 := 0;
 While R0 < NRecs do Begin
  Cnt := 65536 div NRecSz;
  If R0 + Cnt > NRecs Then Cnt := NRecs - R0;
  ProgressStep(R0, NRecs, 5, 30);
  If (R0 mod (Cnt * 16)) = 0 Then
   ShowActivity(TL('Table des fichiers (MFT) : enregistrement ', 'Master file table: record ') +
                NStr(R0) + ' / ' + NStr(NRecs));
  If Not StreamRead(MftRL, R0 * NRecSz, Cnt * NRecSz, Big) Then Begin
   AddErr(TL('Lecture de la MFT impossible '#133' l''enregistrement ',
             'Cannot read the MFT at record ') + LStr(R0));
   Exit;
  End;
  For K := 0 to Cnt - 1 do Begin
   R := R0 + K;
   B := K * NRecSz;
   T := RdL(Big, B);
   If T = $44414142 Then Begin
    Inc(NBad);
    If NBad <= 5 Then AddErr(TL('Enregistrement ', 'Record ') + LStr(R) +
                             TL(' marqu'#130' d'#130'fectueux (BAAD)', ' marked bad (BAAD)'));
    Continue;
   End;
   If T <> $454C4946 Then Continue;
   Flags := RdW(Big, B + 22);
   If (Flags and 1) = 0 Then Continue;
   If Not Fixup(Big, B, NRecSz) Then Begin
    Inc(NFix);
    If NFix <= 5 Then AddErr(TL('Enregistrement ', 'Record ') + LStr(R) +
                             TL(' : correctifs de secteurs incorrects ('#130'criture interrompue)',
                                ': bad update sequence (torn write)'));
    Continue;
   End;
   Used := RdL(Big, B + 24);
   FirstA := RdW(Big, B + 20);
   If (RdL(Big, B + 28) <> NRecSz) or (Used > NRecSz) or (FirstA < 42) or
      (FirstA >= Used) Then Begin
    Inc(NHdr);
    If NHdr <= 5 Then AddErr(TL('Enregistrement ', 'Record ') + LStr(R) +
                             TL(' : en-t'#136'te invalide', ': invalid header'));
    Continue;
   End;
   BitSet(InUseB, R);
   If (Flags and 2) <> 0 Then BitSet(IsDirB, R);
   SeqA^[R] := RdW(Big, B + 16);
   Base := RdL(Big, B + 32);
   IsBase := (Base = 0) and (RdW(Big, B + 36) = 0);
   If IsBase and (R >= 16) Then Begin
    If (Flags and 2) <> 0 Then Inc(NDirs) Else Inc(NFiles);
   End;
   { attributs }
   A := FirstA;
   L := 0;
   While A + 16 <= Used do Begin
    T := RdL(Big, B + A);
    If T = -1 Then Break;
    L := RdL(Big, B + A + 4);
    If (L < 16) or (A + L > Used) or ((L and 7) <> 0) Then Begin
     Inc(AttrN);
     If AttrN <= 5 Then AddErr(TL('Enregistrement ', 'Record ') + LStr(R) +
                               TL(' : attribut de longueur invalide', ': attribute with invalid length'));
     Break;
    End;
    If (T = $30) and (Big^[B + A + 8] = 0) and IsBase and (ParRec^[R] = -1) Then Begin
     VO := RdW(Big, B + A + 20);
     ParRec^[R] := RdL(Big, B + A + VO);
     If RdW(Big, B + A + VO + 4) <> 0 Then ParRec^[R] := -2;
     ParSeq^[R] := RdW(Big, B + A + VO + 6);
    End;
    If Big^[B + A + 8] <> 0 Then Begin
     If ParseRuns(Big, B + A, RL) Then Begin
      MarkRuns(RL, R);
      If (R = 8) and (T = $80) and (Big^[B + A + 9] <> 0) Then
       BadUnits := BadUnits + RunTotal(RL);
      If (R = 6) and (T = $80) and (Big^[B + A + 9] = 0) Then Begin
       BmpRL := RL;
       BmpDataSize := RdL(Big, B + A + 48);
      End;
      If IsBase and (R >= 16) Then Begin
       If (Flags and 2) <> 0 Then DirUnits := DirUnits + RunTotal(RL)
                             Else FileUnits := FileUnits + RunTotal(RL);
      End;
     End
      Else
     Begin
      Inc(AttrN);
      If AttrN <= 5 Then AddErr(TL('Enregistrement ', 'Record ') + LStr(R) +
                                TL(' : liste d''extensions invalide', ': invalid run list'));
     End;
    End;
    A := A + L;
   End;
  End;
  R0 := R0 + Cnt;
 End;
 If NBad > 5 Then AddErr(LStr(NBad) + TL(' enregistrements BAAD en tout', ' BAAD records in all'));
 If NFix > 5 Then AddErr(LStr(NFix) + TL(' enregistrements interrompus en tout', ' torn records in all'));
 If NHdr > 5 Then AddErr(LStr(NHdr) + TL(' en-t'#136'tes invalides en tout', ' invalid headers in all'));
 If AttrN > 5 Then AddErr(LStr(AttrN) + TL(' attributs invalides en tout', ' invalid attributes in all'));
 For R := 0 to 11 do
  If Not BitOn(InUseB, R) Then
   AddErr(TL('Fichier syst'#138'me absent : enregistrement ', 'Missing system file: record ') +
          LStr(R));
 If Not BitOn(IsDirB, 5) Then
  AddErr(TL('L''enregistrement 5 (racine) n''est pas un r'#130'pertoire',
            'Record 5 (root) is not a directory'));
 NtfsMft := True;
End;

{ Entrees d'index de P^[S..E[ du repertoire Dir ; les sous-noeuds vont
  dans la file NIdxQ }
Var
 NQT, NIdxBad: LongInt;

Procedure NtfsEntries(P: PB; S, E, Dir: LongInt);
Var
 Ref, RSeq, ELen, EFl, K: LongInt;
Begin
 K := 0;
 While (S + 16 <= E) and (K < 2000) do Begin
  Ref := RdL(P, S);
  RSeq := RdW(P, S + 6);
  ELen := RdW(P, S + 8);
  EFl := RdW(P, S + 12);
  If (ELen < 16) or (S + ELen > E) Then Begin
   Inc(NIdxBad);
   If NIdxBad <= 10 Then AddErr(TL('Index du r'#130'pertoire ', 'Index of directory ') +
                                LStr(Dir) + TL(' : entr'#130'e de longueur invalide',
                                               ': entry with invalid length'));
   Exit;
  End;
  If (EFl and 1) <> 0 Then Begin
   If NQT <= High(NIdxQ) Then Begin
    NIdxQ[NQT] := RdL(P, S + ELen - 8);
    Inc(NQT);
   End;
  End;
  If (EFl and 2) <> 0 Then Exit;
  If (RdW(P, S + 4) <> 0) or (Ref < 0) or (Ref >= NRecs) or Not BitOn(InUseB, Ref) Then Begin
   Inc(NIdxBad);
   If NIdxBad <= 10 Then AddErr(TL('Index du r'#130'pertoire ', 'Index of directory ') +
                                LStr(Dir) + TL(' : entr'#130'e vers un enregistrement libre (',
                                               ': entry to a free record (') + LStr(Ref) + ')');
  End
   Else
  If SeqA^[Ref] <> RSeq Then Begin
   Inc(NIdxBad);
   If NIdxBad <= 10 Then AddErr(TL('Index du r'#130'pertoire ', 'Index of directory ') +
                                LStr(Dir) + TL(' : num'#130'ro de s'#130'quence incorrect pour ',
                                               ': wrong sequence number for ') + LStr(Ref));
  End;
  S := S + ELen;
  Inc(K);
 End;
End;

{ Parents des enregistrements et index des repertoires }
Procedure NtfsDirs;
Var
 R, Pr, A, IR, QH, Off, VUnit, Done, Total, MaxBlk, NPar, ESt: LongInt;
 Rec, IB: PB;
 HasAlloc: Boolean;
Begin
 NPar := 0;
 For R := 0 to NRecs - 1 do
  If BitOn(InUseB, R) and (ParRec^[R] <> -1) and (R <> 5) Then Begin
   Pr := ParRec^[R];
   If (Pr < 0) or (Pr >= NRecs) or Not BitOn(InUseB, Pr) or Not BitOn(IsDirB, Pr) Then Begin
    Inc(NPar);
    If NPar <= 10 Then AddErr(TL('Enregistrement ', 'Record ') + LStr(R) +
                              TL(' : r'#130'pertoire parent invalide (', ': invalid parent directory (') +
                              LStr(Pr) + ')');
   End
    Else
   If SeqA^[Pr] <> ParSeq^[R] Then Begin
    Inc(NPar);
    If NPar <= 10 Then AddErr(TL('Enregistrement ', 'Record ') + LStr(R) +
                              TL(' : parent ', ': parent ') + LStr(Pr) +
                              TL(' d''une autre s'#130'quence (fichier orphelin)',
                                 ' of another sequence (orphan file)'));
   End;
  End;
 If NPar > 10 Then AddErr(LStr(NPar) + TL(' fichiers orphelins en tout', ' orphan files in all'));
 { index $I30 de chaque repertoire }
 Rec := NewBuf(NRecSz);
 IB := NewBuf(NIdxSz);
 If NIdxSz >= NCB Then VUnit := NCB Else VUnit := 512;
 NIdxBad := 0;
 Total := 0;
 For R := 0 to NRecs - 1 do If BitOn(IsDirB, R) Then Inc(Total);
 Done := 0;
 For R := 0 to NRecs - 1 do Begin
  If Not BitOn(IsDirB, R) Then Continue;
  Inc(Done);
  If (Done and 15) = 0 Then ProgressStep(Done, Total, 30, 60);
  If (Done and 15) = 1 Then
   ShowActivity(TL('Index des r'#130'pertoires : ', 'Directory indexes: ') + NStr(Done) +
                ' / ' + NStr(Total));
  If Not StreamRead(MftRL, R * NRecSz, NRecSz, Rec) or Not Fixup(Rec, 0, NRecSz) Then Continue;
  A := FindAttr(Rec, 0, $90, False);
  If A < 0 Then Begin
   If FindAttr(Rec, 0, $20, False) < 0 Then
    AddErr(TL('R'#130'pertoire ', 'Directory ') + LStr(R) +
           TL(' sans racine d''index ($INDEX_ROOT)', ' without index root ($INDEX_ROOT)'));
   Continue;
  End;
  IR := A + RdW(Rec, A + 20);
  NQT := 0;
  ESt := IR + 16 + RdL(Rec, IR + 16);
  NtfsEntries(Rec, ESt, IR + 16 + RdL(Rec, IR + 20), R);
  If NQT = 0 Then Continue;
  A := FindAttr(Rec, 0, $A0, False);
  HasAlloc := (A >= 0) and (Rec^[A + 8] <> 0) and ParseRuns(Rec, A, IdxRL);
  If Not HasAlloc Then Begin
   If FindAttr(Rec, 0, $20, False) < 0 Then
    AddErr(TL('R'#130'pertoire ', 'Directory ') + LStr(R) +
           TL(' : $INDEX_ALLOCATION absent', ': $INDEX_ALLOCATION missing'));
   Continue;
  End;
  MaxBlk := RdL(Rec, A + 40) div NIdxSz + 1;
  QH := 0;
  While (QH < NQT) and (QH < MaxBlk) do Begin
   Off := NIdxQ[QH] * VUnit;
   Inc(QH);
   If Not StreamRead(IdxRL, Off, NIdxSz, IB) Then Begin
    AddErr(TL('R'#130'pertoire ', 'Directory ') + LStr(R) +
           TL(' : bloc d''index illisible', ': unreadable index block'));
    Continue;
   End;
   If (RdL(IB, 0) <> $58444E49) or Not Fixup(IB, 0, NIdxSz) Then Begin
    AddErr(TL('R'#130'pertoire ', 'Directory ') + LStr(R) +
           TL(' : bloc d''index INDX invalide', ': invalid INDX index block'));
    Continue;
   End;
   NtfsEntries(IB, $18 + RdL(IB, $18), $18 + RdL(IB, $1C), R);
  End;
  If NQT > MaxBlk Then
   AddErr(TL('R'#130'pertoire ', 'Directory ') + LStr(R) +
          TL(' : boucle dans l''arbre d''index', ': loop in the index tree'));
 End;
 If NIdxBad > 10 Then AddErr(LStr(NIdxBad) + TL(' entr'#130'es d''index invalides en tout',
                                                 ' invalid index entries in all'));
 FreeMem(Rec, NRecSz);
 FreeMem(IB, NIdxSz);
End;

{ Bitmap de la MFT et enregistrements en service }
Procedure NtfsMftBitmap;
Var
 R, Miss, Lost: LongInt;
Begin
 Miss := 0;
 Lost := 0;
 ShowActivity(TL('Bitmap de la MFT...', 'MFT bitmap...'));
 For R := 0 to NRecs - 1 do Begin
  If (R and 4095) = 0 Then ProgressStep(R, NRecs, 60, 80);
  If BitOn(InUseB, R) and Not BitOn(MftBmp, R) Then Inc(Miss)
  Else If (R >= 24) and BitOn(MftBmp, R) and Not BitOn(InUseB, R) Then Inc(Lost);
 End;
 If Miss > 0 Then
  AddErr(LStr(Miss) + TL(' enregistrement(s) en service marqu'#130'(s) libre(s) dans le bitmap de la MFT',
                          ' record(s) in use marked free in the MFT bitmap'));
 If Lost > 0 Then
  AddErr(LStr(Lost) + TL(' enregistrement(s) libre(s) marqu'#130'(s) utilis'#130'(s) dans le bitmap de la MFT',
                          ' free record(s) marked in use in the MFT bitmap'));
End;

{ $Bitmap du volume contre les clusters des fichiers }
Procedure NtfsFree;
Var
 Sz, K, Last, U, B, UsedFree, Lost, Free: LongInt;
 VB: PB;
Begin
 If BmpRL.N = 0 Then Begin
  AddErr(TL('$Bitmap (enregistrement 6) introuvable', '$Bitmap (record 6) not found'));
  Exit;
 End;
 Sz := ((NTotC + 7) div 8 + 511) and not 511;
 ShowActivity(TL('Comparaison avec $Bitmap (', 'Comparing with $Bitmap (') + NStr(NTotC) +
              ' clusters)...');
 VB := NewBuf(Sz);
 If Not StreamRead(BmpRL, 0, Sz, VB) Then Begin
  AddErr(TL('Lecture de $Bitmap impossible', 'Cannot read $Bitmap'));
  FreeMem(VB, Sz);
  Exit;
 End;
 UsedFree := 0; Lost := 0; Free := 0;
 Last := NTotC div 8;
 For K := 0 to Last do Begin
  If (K and 65535) = 0 Then ProgressStep(K, Last + 1, 80, 100);
  U := CMap^[K];
  B := VB^[K];
  If K = Last Then Begin
   U := U and ((1 shl (NTotC and 7)) - 1);
   B := B and ((1 shl (NTotC and 7)) - 1);
   Free := Free + PopT[(not B) and ((1 shl (NTotC and 7)) - 1)];
  End
   Else
  Free := Free + PopT[(not B) and $FF];
  If U <> B Then Begin
   UsedFree := UsedFree + PopT[U and (not B) and $FF];
   Lost := Lost + PopT[B and (not U) and $FF];
  End;
 End;
 FreeMem(VB, Sz);
 FreeUnits := Free;
 If UsedFree > 0 Then
  AddErr(NStr(UsedFree) + TL(' clusters utilis'#130's sont marqu'#130's libres dans $Bitmap',
                              ' clusters in use are marked free in $Bitmap'));
 If Lost > 0 Then Begin
  LostClusters := Lost;
  AddErr(NStr(Lost) + TL(' clusters marqu'#130's utilis'#130's n''appartiennent '#133' aucun fichier',
                          ' clusters marked in use belong to no file'));
 End;
End;

{ ==================================================================== }
{ HPFS                                                                 }
{ ==================================================================== }

Var
 HDup, HOut: LongInt;

{ Secteurs du systeme (sans controle de liens croises) }
Procedure HSys(L, N: LongInt);
Var
 K: LongInt;
Begin
 For K := L to L + N - 1 do
  If (K >= 0) and (K < HTot) Then BitSet(SMap, K);
End;

{ Secteurs d'un fichier ou d'une structure : hors du volume ou deja
  utilises (lien croise) }
Function HMark(L, N: LongInt; Const Nm: String): Boolean;
Var
 K, Dup: LongInt;
Begin
 HMark := False;
 If (L < 0) or (N < 0) or (L + N > HTot) or (L + N < L) Then Begin
  Inc(HOut);
  If HOut <= 10 Then AddErr(Nm + TL(' : secteurs hors du volume (', ': sectors outside the volume (') +
                            LStr(L) + ')');
  Exit;
 End;
 Dup := 0;
 For K := L to L + N - 1 do
  If BitOn(SMap, K) Then Inc(Dup) Else BitSet(SMap, K);
 If Dup > 0 Then Begin
  Inc(HDup);
  Inc(CrossLinkedFiles);
  If HDup <= 10 Then AddErr(Nm + TL(' : lien crois'#130' (secteur ', ': cross-link (sector ') +
                            LStr(L) + ')');
  Exit;
 End;
 HMark := True;
End;

Function HpfsBoot: Boolean;
Var
 V: LongInt;
Begin
 HpfsBoot := False;
 If RdL(@SB, 4) <> LongInt($FA53E9C5) Then
  AddErr(TL('Signature du superbloc incorrecte', 'Bad super block signature'));
 If Not (SB[8] in [2, 3]) Then
  AddErr(TL('Version HPFS inconnue : ', 'Unknown HPFS version: ') + LStr(SB[8]));
 V := TotSecOf;
 If (V <> 0) and (HTot > V) Then
  AddErr(TL('Le superbloc d'#130'clare plus de secteurs que la partition',
            'The super block declares more sectors than the partition'));
 HRoot := RdL(@SB, 12);
 HList := RdL(@SB, 24);
 HDirS := RdL(@SB, 52);
 HDirE := RdL(@SB, 56);
 HDirBmp := RdL(@SB, 60);
 If (HTot < 64) Then Begin
  AddErr(TL('Taille du volume invalide', 'Invalid volume size'));
  Exit;
 End;
 If (HRoot <= 17) or (HRoot >= HTot) Then Begin
  AddErr(TL('Fnode de la racine invalide', 'Invalid root fnode'));
  Exit;
 End;
 If (HList <= 17) or (HList >= HTot) Then Begin
  AddErr(TL('Liste des bitmaps invalide', 'Invalid bitmap list'));
  Exit;
 End;
 If (RdL(@SP, 0) <> LongInt($F9911849)) or (RdL(@SP, 4) <> LongInt($FA5229C5)) Then
  AddErr(TL('Signature du bloc de r'#130'serve incorrecte', 'Bad spare block signature'));
 If (SP[8] and 1) <> 0 Then
  AddErr(TL('Le volume est marqu'#130' "sale" (non d'#130'mont'#130' proprement)',
            'The volume is marked dirty (not unmounted cleanly)'));
 If RdL(@SP, 16) > 0 Then
  AddNote(TL('Remarque : ', 'Note: ') + LStr(RdL(@SP, 16)) +
          TL(' secteur(s) remplac'#130'(s) (hotfix)', ' sector(s) hot-fixed'));
 If (HDirS > 0) and ((HDirE < HDirS) or (HDirE >= HTot)) Then
  AddErr(TL('Bande des r'#130'pertoires invalide', 'Invalid directory band'));
 HpfsBoot := True;
End;

{ Bitmaps des bandes et structures du systeme }
Function HpfsBitmaps: Boolean;
Var
 B, L, K, N, Next, Guard: LongInt;
 LB: PB;
Begin
 HpfsBitmaps := False;
 HNB := (HTot + 16383) div 16384;
 HListN := ((HNB * 4 + 2047) div 2048) * 4;
 SMap := PB(PermBuf(HTot div 8 + 8));
 HBmp := PB(PermBuf(HNB * 2048 + 8));
 LB := NewBuf(HListN * 512);
 If (SMap = Nil) or (HBmp = Nil) or (LB = Nil) Then Begin
  AddErr(TL('M'#130'moire insuffisante', 'Not enough memory'));
  Exit;
 End;
 If Not RawRead(HList, HListN, LB) Then Begin
  AddErr(ReadErrMsg(HList));
  Exit;
 End;
 HSys(0, 18);
 HSys(HList, HListN);
 For B := 0 to HNB - 1 do Begin
  ProgressStep(B, HNB, 5, 30);
  If (B and 7) = 0 Then
   ShowActivity(TL('Bitmaps d''allocation : bande ', 'Allocation bitmaps: band ') +
                NStr(B + 1) + ' / ' + NStr(HNB));
  L := RdL(LB, B * 4);
  If (L <= 17) or (L + 4 > HTot) Then Begin
   AddErr(TL('Bitmap de la bande ', 'Bitmap of band ') + LStr(B) + TL(' invalide', ' is invalid'));
   Continue;
  End;
  If Not RawRead(L, 4, @HBmp^[B * 2048]) Then AddErr(ReadErrMsg(L));
  HSys(L, 4);
 End;
 FreeMem(LB, HListN * 512);
 { secteurs defectueux (liste chainee de blocs de 4 secteurs) }
 L := RdL(@SB, 32);
 Guard := 0;
 While (L > 0) and (L + 4 <= HTot) and (Guard < 1000) do Begin
  HSys(L, 4);
  If Not ReadSector(L) Then Break;
  L := RdL(@SectorBuffer, 0);
  Inc(Guard);
 End;
 { table de remplacement (hotfix) et secteurs de remplacement }
 L := RdL(@SP, 12);
 If (L > 0) and (L + 4 <= HTot) Then Begin
  HSys(L, 4);
  N := RdL(@SP, 20);
  If (N > 0) and (N <= 256) and RawRead(L, 4, Big) Then
   For K := 0 to N - 1 do HSys(RdL(Big, (N + K) * 4), 1);
 End;
 { pages de codes }
 L := RdL(@SP, 32);
 If (L > 0) and (L < HTot) Then Begin
  HSys(L, 1);
  If ReadSector(L) Then Begin
   N := RdL(@SectorBuffer, 4);
   If N > 24 Then N := 24;
   For K := 0 to N - 1 do Begin
    Next := RdL(@SectorBuffer, 16 + K * 20 + 8);
    If (Next > 0) and (Next < HTot) Then HSys(Next, 1);
   End;
  End;
 End;
 { dnodes de reserve }
 N := RdL(@SP, 28);
 If N > 100 Then N := 100;
 For K := 0 to N - 1 do Begin
  L := RdL(@SP, 108 + K * 4);
  If L > 0 Then HSys(L, 4);
 End;
 { table des identificateurs }
 L := RdL(@SB, 96);
 If (L > 0) and (L + 8 <= HTot) Then HSys(L, 8);
 { bande des repertoires et sa bitmap }
 FillChar(HDBm, SizeOf(HDBm), 0);
 HNDn := 0;
 If (HDirS > 0) and (HDirE >= HDirS) and (HDirE < HTot) Then Begin
  HSys(HDirS, HDirE - HDirS + 1);
  HNDn := (HDirE - HDirS + 1) div 4;
  If HNDn > 16384 Then HNDn := 16384;
  If (HDirBmp > 0) and (HDirBmp + 4 <= HTot) Then Begin
   HSys(HDirBmp, 4);
   If Not RawRead(HDirBmp, 4, @HDBm) Then AddErr(ReadErrMsg(HDirBmp));
  End;
 End;
 DnSeen := PB(PermBuf(HNDn div 8 + 8));
 HpfsBitmaps := True;
End;

Var
 HTreeOut: LongInt;

{ Arbre B+ d'allocation (fnode : en-tete en 56, noeuds en 64 ; anode :
  en-tete en 12, noeuds en 20) ; renvoie le nombre de secteurs }
Function HTree(P: PB; Hd, Nd, Cap: LongInt; Const Nm: String; Depth: LongInt): LongInt;
Var
 Fl, NU, K, Tot, Dn, Len, Dsk: LongInt;
 A: PB;
Begin
 HTree := 0;
 If Depth > 10 Then Exit;
 Fl := P^[Hd];
 NU := P^[Hd + 5];
 Tot := 0;
 If (Fl and $80) <> 0 Then Begin
  If NU > (Cap * 3) div 2 Then Begin
   AddErr(Nm + TL(' : arbre d''allocation invalide', ': invalid allocation tree'));
   Exit;
  End;
  For K := 0 to NU - 1 do Begin
   Dn := RdL(P, Nd + K * 8 + 4);
   If Not HMark(Dn, 1, Nm) Then Continue;
   A := NewBuf(512);
   If RawRead(Dn, 1, A) and (RdL(A, 0) = $37E40AAE) and (RdL(A, 4) = Dn) Then
    Tot := Tot + HTree(A, 12, 20, 40, Nm, Depth + 1)
   Else AddErr(Nm + TL(' : anode invalide (secteur ', ': invalid anode (sector ') + LStr(Dn) + ')');
   FreeMem(A, 512);
  End;
 End
  Else
 Begin
  If NU > Cap Then Begin
   AddErr(Nm + TL(' : arbre d''allocation invalide', ': invalid allocation tree'));
   Exit;
  End;
  For K := 0 to NU - 1 do Begin
   Len := RdL(P, Nd + K * 12 + 4);
   Dsk := RdL(P, Nd + K * 12 + 8);
   If HMark(Dsk, Len, Nm) Then Tot := Tot + Len;
  End;
 End;
 HTree := Tot;
End;

{ Attributs etendus (EA) et liste d'acces (ACL) hors du fnode }
Procedure HExtra(F: PB; Const Nm: String);
Var
 L, S: LongInt;
 A: PB;
Begin
 L := RdL(F, 44);
 S := RdL(F, 48);
 If (L > 0) and (S > 0) Then Begin
  If (F^[54] and 1) = 0 Then HMark(S, (L + 511) div 512, Nm + ' (EA)')
  Else If HMark(S, 1, Nm + ' (EA)') Then Begin
   A := NewBuf(512);
   If RawRead(S, 1, A) and (RdL(A, 0) = $37E40AAE) Then HTree(A, 12, 20, 40, Nm + ' (EA)', 1);
   FreeMem(A, 512);
  End;
 End;
 L := RdL(F, 32);
 S := RdL(F, 36);
 If (L > 0) and (S > 0) Then Begin
  If F^[42] = 0 Then HMark(S, (L + 511) div 512, Nm + ' (ACL)')
  Else If HMark(S, 1, Nm + ' (ACL)') Then Begin
   A := NewBuf(512);
   If RawRead(S, 1, A) and (RdL(A, 0) = $37E40AAE) Then HTree(A, 12, 20, 40, Nm + ' (ACL)', 1);
   FreeMem(A, 512);
  End;
 End;
End;

Procedure HScanDir(Fn, Up: LongInt; Path: String; Depth: LongInt); Forward;

{ Arbre de dnodes du repertoire de fnode DirFn }
Procedure HWalkDn(Dn, UpDn, DirFn: LongInt; Const Path: String; Depth, DDepth: LongInt);
Var
 D, F: PB;
 E, FF, Len, Fl, FnL, Size, NL, K, Idx, Need, Tot: LongInt;
 Nm: String;
 Attr: Byte;
Begin
 If DDepth > 30 Then Begin
  AddErr(Path + TL(' : arbre de dnodes trop profond', ': dnode tree too deep'));
  Exit;
 End;
 If (HDirS > 0) and (Dn >= HDirS) and (Dn <= HDirE) Then Begin
  Idx := (Dn - HDirS) div 4;
  If ((Dn - HDirS) mod 4 <> 0) or (Idx >= HNDn) Then Begin
   AddErr(Path + TL(' : dnode mal align'#130, ': misaligned dnode'));
   Exit;
  End;
  If BitOn(DnSeen, Idx) Then Begin
   Inc(CrossLinkedFiles);
   AddErr(Path + TL(' : dnode utilis'#130' deux fois (', ': dnode used twice (') + LStr(Dn) + ')');
   Exit;
  End;
  BitSet(DnSeen, Idx);
  If BitOn(@HDBm, Idx) Then
   AddErr(Path + TL(' : dnode marqu'#130' libre dans la bande (', ': dnode marked free in the band (') +
          LStr(Dn) + ')');
 End
  Else
 If Not HMark(Dn, 4, Path + ' (dnode)') Then Exit;
 D := NewBuf(2048);
 If Not RawRead(Dn, 4, D) Then Begin
  AddErr(Path + ' : ' + ReadErrMsg(Dn));
  FreeMem(D, 2048);
  Exit;
 End;
 If (RdL(D, 0) <> $77E40AAE) or (RdL(D, 16) <> Dn) Then Begin
  AddErr(Path + TL(' : dnode invalide (secteur ', ': invalid dnode (sector ') + LStr(Dn) + ')');
  FreeMem(D, 2048);
  Exit;
 End;
 If RdL(D, 12) <> UpDn Then
  AddErr(Path + TL(' : lien vers le parent incorrect dans le dnode ', ': wrong parent link in dnode ') +
         LStr(Dn));
 FF := RdL(D, 4);
 If (FF < 20) or (FF > 2048) Then Begin
  AddErr(Path + TL(' : dnode ', ': dnode ') + LStr(Dn) + TL(' mal rempli', ' badly filled'));
  FreeMem(D, 2048);
  Exit;
 End;
 E := 20;
 While E + 32 <= FF do Begin
  Len := RdW(D, E);
  Fl := D^[E + 2];
  If (Len < 32) or (E + Len > FF) or ((Len and 3) <> 0) Then Begin
   AddErr(Path + TL(' : entr'#130'e de r'#130'pertoire invalide (dnode ', ': invalid directory entry (dnode ') +
          LStr(Dn) + ')');
   Break;
  End;
  If (Fl and 4) <> 0 Then
   HWalkDn(RdL(D, E + Len - 4), Dn, DirFn, Path, Depth, DDepth + 1);
  If (Fl and 8) <> 0 Then Break;
  If (Fl and 1) = 0 Then Begin
   Attr := D^[E + 3];
   FnL := RdL(D, E + 4);
   Size := RdL(D, E + 12);
   NL := D^[E + 30];
   If 31 + NL > Len Then Begin
    AddErr(Path + TL(' : nom trop long (dnode ', ': name too long (dnode ') + LStr(Dn) + ')');
    Break;
   End;
   Nm := '';
   For K := 0 to NL - 1 do If K < 200 Then Nm := Nm + Chr(D^[E + 31 + K]);
   If (Attr and $10) <> 0 Then Begin
    Inc(NDirs);
    HScanDir(FnL, DirFn, Path + Nm + '\', Depth + 1);
   End
    Else
   Begin
    Inc(NFiles);
    If (NFiles and 31) = 0 Then Begin
     ShowProgress(30 + Integer(NFiles mod 30));
     ShowActivity(TL('R'#130'pertoires : ', 'Directories: ') + NStr(NDirs) +
                  TL(', fichiers : ', ', files: ') + NStr(NFiles));
    End;
    If HMark(FnL, 1, Path + Nm) Then Begin
     F := NewBuf(512);
     If Not RawRead(FnL, 1, F) or (RdL(F, 0) <> LongInt($F7E40AAE)) Then
      AddErr(Path + Nm + TL(' : fnode invalide (secteur ', ': invalid fnode (sector ') + LStr(FnL) + ')')
     Else Begin
      If RdL(F, 28) <> DirFn Then
       AddErr(Path + Nm + TL(' : le fnode ne pointe pas vers son r'#130'pertoire',
                             ': fnode does not point to its directory'));
      If (F^[55] and 1) <> 0 Then
       AddErr(Path + Nm + TL(' : fichier marqu'#130' r'#130'pertoire dans son fnode',
                             ': file marked as directory in its fnode'));
      Tot := HTree(F, 56, 64, 8, Path + Nm, 0);
      FileUnits := FileUnits + Tot + 1;
      Need := (((RdL(F, 160) - 1) shr 9) + 1);
      If RdL(F, 160) = 0 Then Need := 0;
      If Tot < Need Then
       AddErr(Path + Nm + TL(' : allocation plus petite que la taille du fichier',
                             ': allocation smaller than the file size'));
      If RdL(F, 160) <> Size Then
       AddErr(Path + Nm + TL(' : taille diff'#130'rente dans le r'#130'pertoire et le fnode',
                             ': size differs between directory and fnode'));
      HExtra(F, Path + Nm);
     End;
     FreeMem(F, 512);
    End;
   End;
  End;
  E := E + Len;
 End;
 FreeMem(D, 2048);
End;

Procedure HScanDir(Fn, Up: LongInt; Path: String; Depth: LongInt);
Var
 F: PB;
 Dn: LongInt;
Begin
 If Depth > 60 Then Begin
  AddErr(Path + TL(' : r'#130'pertoires trop imbriqu'#130's', ': directories nested too deep'));
  Exit;
 End;
 If Not HMark(Fn, 1, Path) Then Exit;
 DirUnits := DirUnits + 1;
 F := NewBuf(512);
 If Not RawRead(Fn, 1, F) or (RdL(F, 0) <> LongInt($F7E40AAE)) Then Begin
  AddErr(Path + TL(' : fnode invalide (secteur ', ': invalid fnode (sector ') + LStr(Fn) + ')');
  FreeMem(F, 512);
  Exit;
 End;
 If (F^[55] and 1) = 0 Then
  AddErr(Path + TL(' : fnode sans l''indicateur de r'#130'pertoire', ': fnode without the directory flag'));
 If RdL(F, 28) <> Up Then
  AddErr(Path + TL(' : le fnode ne pointe pas vers son parent', ': fnode does not point to its parent'));
 HExtra(F, Path);
 If F^[61] < 1 Then
  AddErr(Path + TL(' : r'#130'pertoire sans dnode', ': directory without dnode'))
 Else Begin
  Dn := RdL(F, 72);
  FreeMem(F, 512);
  F := Nil;
  HWalkDn(Dn, Fn, Fn, Path, Depth, 0);
 End;
 If F <> Nil Then FreeMem(F, 512);
End;

{ dnodes de la bande marques utilises mais d'aucun repertoire }
Procedure HpfsBand;
Var
 K, Lost: LongInt;
Begin
 Lost := 0;
 ShowActivity(TL('Bande des r'#130'pertoires...', 'Directory band...'));
 For K := 0 to HNDn - 1 do
  If Not BitOn(@HDBm, K) and Not BitOn(DnSeen, K) Then Inc(Lost);
 If Lost > 0 Then
  AddErr(LStr(Lost) + TL(' dnode(s) de la bande marqu'#130'(s) utilis'#130'(s) sans r'#130'pertoire',
                          ' band dnode(s) marked in use without a directory'));
End;

Procedure HpfsFree;
Var
 K, Last, U, B, M, UsedFree, Lost, Free, FirstLost: LongInt;
Begin
 UsedFree := 0; Lost := 0; Free := 0; FirstLost := -1;
 ShowActivity(TL('Comparaison avec les bitmaps (', 'Comparing with the bitmaps (') + NStr(HTot) +
              TL(' secteurs)...', ' sectors)...'));
 Last := (HTot - 1) div 8;
 For K := 0 to Last do Begin
  If (K and 65535) = 0 Then ProgressStep(K, Last + 1, 80, 100);
  M := $FF;
  If (K = Last) and ((HTot and 7) <> 0) Then M := (1 shl (HTot and 7)) - 1;
  U := SMap^[K] and M;
  B := HBmp^[K] and M;       { 1 = libre }
  Free := Free + PopT[B];
  UsedFree := UsedFree + PopT[U and B];
  If (FirstLost < 0) and (((not U) and (not B) and M) <> 0) Then Begin
   FirstLost := K * 8;
   While BitOn(SMap, FirstLost) or BitOn(HBmp, FirstLost) do Inc(FirstLost);
  End;
  Lost := Lost + PopT[(not U) and (not B) and M];
 End;
 FreeUnits := Free;
 If UsedFree > 0 Then
  AddErr(NStr(UsedFree) + TL(' secteurs utilis'#130's sont marqu'#130's libres dans les bitmaps',
                              ' sectors in use are marked free in the bitmaps'));
 If Lost > 0 Then Begin
  LostClusters := Lost;
  AddErr(NStr(Lost) + TL(' secteurs marqu'#130's utilis'#130's n''appartiennent '#133' aucun fichier (',
                          ' sectors marked in use belong to no file (') +
         TL('premier : ', 'first: ') + LStr(FirstLost) + ')');
 End;
End;


{ Etat du secteur Sec pour la carte du balayage : 0 libre, 1 utilise,
  2 defectueux ; Step : secteurs de meme etat a partir de Sec }


{ Etat du secteur Sec pour la carte : 0 libre, 1 utilise, 2 defectueux ;
  Step : secteurs de meme etat a partir de Sec (Pasdows 95, SecState32) }
Function SecState32(Sec: LongInt; Var Step: LongInt): Integer;
Var
 C: LongInt;
Begin
 SecState32 := 0;
 Step := 1;
 Case FsType of
  fsNTFS: Begin
   If NSpc <= 0 Then Exit;
   Step := NSpc - Sec mod NSpc;
   C := Sec div NSpc;
   If (CMap <> Nil) and (C < NTotC) and BitOn(CMap, C) Then SecState32 := 1;
  End;
  fsHPFS: Begin
   If (SMap <> Nil) and (HBmp <> Nil) and (Sec < HTot) and
      (BitOn(SMap, Sec) or Not BitOn(HBmp, Sec)) Then SecState32 := 1;
  End;
  Else Begin
   If Sec < FFirstData Then SecState32 := 1
   Else If (FatT <> Nil) and (FSpc > 0) Then Begin
    C := (Sec - FFirstData) div FSpc + 2;
    Step := FSpc - (Sec - FFirstData) mod FSpc;
    If C <= FMax Then Begin
     If FatT^[C] = FBadV Then SecState32 := 2
     Else If FatT^[C] <> 0 Then SecState32 := 1;
    End;
   End;
  End;
 End;
End;

{ ==================================================================== }
{ Fil de verification                                                  }
{ ==================================================================== }

Var
 PhStart : LongInt;
 FirstLogN : LongInt;
 FirstLogMsg : Array[0..MaxLog - 1] of String[78];
 FirstLogErr : Array[0..MaxLog - 1] of Boolean;

{ Remettre le moteur a zero avant une verification }
Procedure ResetEngine;
Begin
 PermFree;
 LogN := 0; NoteN := 0; ErrorsFound := 0;
 UnitBytes := 0; TotUnits := 0; FreeUnits := 0; BadUnits := 0;
 FileUnits := 0; DirUnits := 0; NFiles := 0; NDirs := 0; LostChains := 0;
 LostClusters := 0; CrossLinkedFiles := 0;
 FatT := Nil; RefC := Nil;
 InUseB := Nil; IsDirB := Nil; MftBmp := Nil; CMap := Nil;
 SeqA := Nil; ParRec := Nil; ParSeq := Nil;
 SMap := Nil; HBmp := Nil; DnSeen := Nil;
 LastPct := -1;
 ReadFails := 0;
End;

Procedure PhaseBegin(I : LongInt);
Begin
 WPhase := I;
 PhStart := ErrorsFound;
 WStatus := '';
End;

Procedure PhaseEnd(I, Pct : LongInt);
Begin
 If WAbort <> 0 Then Exit;
 If ErrorsFound > PhStart Then PhErr[I] := 1;
 PhDone[I] := 1;
 WPct := Pct;
End;

{ Les cinq verifications de structure (PerformChecks32 de Pasdows 95) }
Procedure RunChecks;
Var
 Ok : Boolean;
 K : LongInt;
Begin
 For K := 0 to 4 do
 Begin
  PhDone[K] := 0; PhErr[K] := 0;
 End;
 WPct := 0;
 Case FsType of
  fsNTFS : Begin
   PhaseBegin(0); Ok := NtfsBoot; PhaseEnd(0, 5);
   PhaseBegin(1); If Ok Then Ok := NtfsMft; PhaseEnd(1, 30);
   PhaseBegin(2); If Ok Then NtfsDirs; PhaseEnd(2, 60);
   PhaseBegin(3); If Ok Then NtfsMftBitmap; PhaseEnd(3, 80);
   PhaseBegin(4); If Ok Then NtfsFree; PhaseEnd(4, 100);
  End;
  fsHPFS : Begin
   PhaseBegin(0); Ok := HpfsBoot; PhaseEnd(0, 5);
   PhaseBegin(1); If Ok Then Ok := HpfsBitmaps; PhaseEnd(1, 30);
   PhaseBegin(2); If Ok Then HScanDir(HRoot, HRoot, DrivePath + '\', 0); PhaseEnd(2, 60);
   PhaseBegin(3); If Ok Then HpfsBand; PhaseEnd(3, 80);
   PhaseBegin(4); If Ok Then HpfsFree; PhaseEnd(4, 100);
  End;
  Else Begin
   PhaseBegin(0); FatBoot; PhaseEnd(0, 2);
   PhaseBegin(1); Ok := FatLoad; PhaseEnd(1, 30);
   PhaseBegin(2); If Ok Then FatDirs; PhaseEnd(2, 60);
   PhaseBegin(3); If Ok Then FatChains; PhaseEnd(3, 80);
   PhaseBegin(4); If Ok Then FatLost; PhaseEnd(4, 100);
  End;
 End;
 WPhase := -1;
End;

{ Etat du volume selon le pilote (DosFSCtl 8002h) : +32 ferme sans etre
  demonte proprement }
Function WasDirty : Boolean;
Var
 Prm : Array[0..1] of LongInt;
 Dat : Array[0..9] of LongInt;
 Route : Array[0..3] of Char;
 Cb : LongInt;
Begin
 WasDirty := False;
 Route[0] := Chr(65 + Drv); Route[1] := ':'; Route[2] := #0;
 Prm[0] := Drv; Prm[1] := 0;
 FillChar(Dat, SizeOf(Dat), 0);
 Cb := 0;
 If DosFSCtl(LongInt(@Dat), 40, LongInt(@Cb), LongInt(@Prm), 4, 0, $8002, LongInt(@Route), -1, 2) = 0 Then
  WasDirty := (Cb >= 40) And (Dat[8] <> 0);
End;

{ Correction par le pilote du volume (DosFSCtl 8001h, option 1) }
Function FixVolume(Var Fixed, Lost : LongInt) : LongInt;
Var
 Prm : Array[0..1] of LongInt;
 Dat : Array[0..8] of LongInt;
 Route : Array[0..3] of Char;
 Cb : LongInt;
Begin
 Route[0] := Chr(65 + Drv); Route[1] := ':'; Route[2] := #0;
 Prm[0] := Drv; Prm[1] := 1;
 FillChar(Dat, SizeOf(Dat), 0);
 Cb := 0;
 FixVolume := DosFSCtl(LongInt(@Dat), 36, LongInt(@Cb), LongInt(@Prm), 8, 0, $8001, LongInt(@Route), -1, 2);
 Fixed := Dat[0];
 Lost := Dat[1];
End;

{ Lecture du secteur d'amorce et verification de la structure }
Function CheckPass : Boolean;
Begin
 CheckPass := False;
 KDisk(8, 0, 0);
 ResetEngine;
 WFsKnown := 0;
 WStatus := TL('Lecture du secteur d''amorce...', 'Reading the boot sector...');
 If Not DetectFs Then
 Begin
  If WFailMsg = '' Then
   WFailMsg := TL('ScanDisk ne reconna'#140't pas le syst'#138'me de fichiers de l''unit'#130' ',
                  'ScanDisk does not recognize the file system of drive ') + DrivePath + '.';
  Exit;
 End;
 WFsKnown := 1;
 RunChecks;
 CheckPass := WAbort = 0;
End;

{ Carte du disque d'apres les tables du systeme de fichiers
  (ComputeBlockMap de Pasdows 95) }
Procedure ComputeMap;
Var
 Blk, S, E, Sec, Used, Cnt, Step, N : LongInt;
 Bad : Boolean;
Begin
 SecPerBlk := (VolSecs + MapN - 1) Div MapN;
 If SecPerBlk < 1 Then SecPerBlk := 1;
 For Blk := 0 to MapN - 1 do
 Begin
  S := Blk * SecPerBlk;
  If S >= VolSecs Then BlockState[Blk] := 255
  Else
  Begin
   E := S + SecPerBlk;
   If E > VolSecs Then E := VolSecs;
   Used := 0; Cnt := 0; Bad := False;
   Sec := S;
   While Sec < E do
   Begin
    Step := 1;
    Case SecState32(Sec, Step) of
     1 : N := 1;
     2 : Begin Bad := True; N := 0; End;
     Else N := 0;
    End;
    If Step < 1 Then Step := 1;
    If Sec + Step > E Then Step := E - Sec;
    Cnt := Cnt + Step;
    If N = 1 Then Used := Used + Step;
    Sec := Sec + Step;
   End;
   If Bad Then BlockState[Blk] := 3
   Else If Used = 0 Then BlockState[Blk] := 0
   Else If Used >= Cnt Then BlockState[Blk] := 2
   Else BlockState[Blk] := 1;
  End;
  Yield;
 End;
 MapReady := 1;
 Inc(MapVer);
End;

{ Balayage de surface : lecture de tout le volume (SurfaceScan) }
Procedure SurfaceScan;
Var
 Sec, N, K, B : LongInt;
Begin
 SurfDone := 0; SurfBad := 0;
 PhDone[5] := 0; PhErr[5] := 0;
 PhaseBegin(5);
 WPct := 0;
 MapLit := 0;
 Inc(MapVer);
 Sec := 0;
 While (Sec < VolSecs) And (WAbort = 0) do
 Begin
  N := 64;
  If Sec + N > VolSecs Then N := VolSecs - Sec;
  If Not RawRead(Sec, N, Big) Then
  Begin
   If WAbort <> 0 Then Break;
   { bloc illisible : secteur par secteur }
   For K := Sec to Sec + N - 1 do
    If Not RawRead(K, 1, @SectorBuffer) Then
    Begin
     If WAbort <> 0 Then Break;
     Inc(SurfBad);
     B := K Div SecPerBlk;
     If (B >= 0) And (B < MapN) Then BlockState[B] := 3;
     Inc(MapVer);
     AddErr(TL('Secteur illisible (balayage de surface) : ', 'Unreadable sector (surface scan): ') + NStr(K));
    End;
  End;
  Sec := Sec + N;
  SurfDone := Sec;
  MapLit := (SurfDone + SecPerBlk - 1) Div SecPerBlk;
  If MapLit > MapN Then MapLit := MapN;
  WPct := (SurfDone Div 256) * 100 Div (VolSecs Div 256 + 1);
  If SurfDone >= VolSecs Then WPct := 100;
  WStatus := TL('Balayage de surface : ', 'Surface scan: ') + NStr(SurfDone) + TL(' secteurs examin'#130's, ', ' sectors examined, ') +
             NStr(SurfBad) + TL(' d'#130'fectueux', ' bad');
 End;
 If WAbort = 0 Then
 Begin
  PhDone[5] := 1;
  If SurfBad > 0 Then PhErr[5] := 1;
 End;
 WPhase := -1;
End;

{ Le fil : verification, correction (avec l'accord de l'utilisateur),
  carte du disque, balayage de surface }
Function Worker(Arg : LongInt) : LongInt;
Var
 K : LongInt;
Begin
 Worker := 0;
 YLast := MsCount;
 YCount := 0;
 FixAsked := 0; FixDone := 0; FixRc := 0; FixFixed := 0; FixLost := 0;
 SurfDone := 0; SurfBad := 0; FirstLogN := 0; FirstErrors := 0;
 WasDirtyF := Ord(WasDirty);
 If Not CheckPass Then
 Begin
  If WAbort <> 0 Then WState := ST_DONE Else WState := ST_FAIL;
  Exit;
 End;
 FirstErrors := ErrorsFound;
 If ((ErrorsFound > 0) Or (WasDirtyF <> 0)) And (WAbort = 0) Then
 Begin
  If AutoFix Then WAnswer := 1
  Else
  Begin
   WAnswer := 0;
   WState := ST_ASK;
   While (WAnswer = 0) And (WAbort = 0) do DosSleep(50);
   WState := ST_RUN;
  End;
  If (WAnswer = 1) And (WAbort = 0) Then
  Begin
   { le journal de la premiere verification est garde pour le rapport }
   FirstLogN := LogN;
   For K := 0 to LogN - 1 do
   Begin
    FirstLogMsg[K] := LogMsg[K];
    FirstLogErr[K] := LogErr[K];
   End;
   FixAsked := 1;
   WPhase := -1;
   WPct := 0;
   WStatus := TL('Correction par ', 'Correction by ') + FsdName + '.IFS...';
   FixRc := FixVolume(FixFixed, FixLost);
   FixDone := 1;
   If Not CheckPass Then
   Begin
    If WAbort <> 0 Then WState := ST_DONE Else WState := ST_FAIL;
    Exit;
   End;
  End;
 End;
 If WAbort = 0 Then
 Begin
  WStatus := TL('Carte du disque...', 'Disk map...');
  ComputeMap;
 End;
 If Thorough And (WAbort = 0) Then SurfaceScan
 Else MapLit := MapN;
 WPhase := -1;
 WState := ST_DONE;
End;

{ ==================================================================== }
{ Presentation Manager                                                 }
{ ==================================================================== }

Const
 WM_SIZE = $0007; WM_COMMAND = $0020; WM_PAINT = $0023; WM_TIMER = $0024;
 WM_CLOSE = $0029; WM_QUIT = $002A; WM_CONTROL = $0030; WM_CHAR = $007A;
 FCF_TITLEBAR = 1; FCF_SYSMENU = 2; FCF_MINBUTTON = $10; FCF_DLGBORDER = $100; FCF_TASKLIST = $800;
 HWND_DESKTOP = 1; HWND_TOP = 3;
 SWP_SIZE = 1; SWP_MOVE = 2; SWP_ZORDER = 4; SWP_SHOW = 8; SWP_ACTIVATE = $80;
 SV_CXSCREEN = 20; SV_CYSCREEN = 21;
 MIS_TEXT = 1; MIS_SEPARATOR = 4; MIS_SUBMENU = $10;
 MIA_CHECKED = $2000; MIA_DISABLED = $4000; MM_SETITEMATTR = $0192;
 MB_OK = 0; MB_YESNO = 4; MB_QUERY = $10; MB_WARNING = $20; MB_INFORMATION = $30; MB_ERROR = $40;
 MB_MOVEABLE = $4000; MBID_YES = 6;
 KC_CHAR = 1; KC_VIRTUALKEY = 2; KC_KEYUP = $40;
 VK_ESC = $0F; VK_F1 = $20; VK_F3 = $22;
 CLR_WHITE = -2; CLR_BLACK = -1; CLR_BLUE = 1; CLR_RED = 2; CLR_GREEN = 4; CLR_CYAN = 5;
 CLR_DARKGRAY = 8; CLR_DARKBLUE = 9; CLR_DARKRED = 10; CLR_DARKGREEN = 12; CLR_DARKCYAN = 13;
 CLR_PALEGRAY = 15;
 WC_BUTTON = $FFFF0003; WC_LISTBOX = $FFFF0007;
 WS_VISIBLE = $80000000; WS_TABSTOP = $00020000; WS_GROUP = $00010000;
 BS_PUSHBUTTON = 0; BS_AUTOCHECKBOX = 2; BS_AUTORADIOBUTTON = 4; BS_DEFAULT = $0400;
 BM_QUERYCHECK = $0124; BM_SETCHECK = $0125; BN_CLICKED = 1;
 LM_INSERTITEM = $0161; LM_SELECTITEM = $0164; LM_QUERYSELECTION = $0165; LM_DELETEALL = $016E;
 LN_SELECT = 1; LN_ENTER = 5;
 { fenetre principale (zone cliente) }
 CW = 592; CH = 416;
 MX = 317; MY = 176;          { carte : origine des cases }
 BarY = 344; StatY = 364; BtnY = 384;
 { identificateurs }
 ID_LIST = 100; ID_STD = 101; ID_THOR = 102; ID_AUTO = 103;
 ID_START = 110; ID_REPORT = 111; ID_CLOSE = 112; ID_HELPB = 113;
 ID_RLIST = 120; ID_RSAVE = 121; ID_ROK = 122;
 cmStart = 201; cmStop = 202; cmReport = 203; cmSave = 204; cmQuit = 205;
 cmStd = 211; cmThor = 212; cmAuto = 213; cmRefresh = 214;
 cmHelp = 221; cmAbout = 222;
 RW = 576; RH = 352;          { rapport (zone cliente) }
 MaxRpt = 1200;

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
Function WinCreateMenu(HPar, P : LongInt) : LongInt; External 'PMWIN';
Function WinStartTimer(Hab, H, Id, Dt : LongInt) : LongInt; External 'PMWIN';
Function WinStopTimer(Hab, H, Id : LongInt) : LongInt; External 'PMWIN';
Function WinSetFocus(HD, H : LongInt) : LongInt; External 'PMWIN';
Function WinEnableWindow(H, En : LongInt) : LongInt; External 'PMWIN';
Function WinSetWindowText(H, P : LongInt) : LongInt; External 'PMWIN';
Function WinAlarm(HD, Typ : LongInt) : LongInt; External 'PMWIN';
Function WinSetPresParam(H, Id, Cb, P : LongInt) : LongInt; External 'PMWIN';

Type
 PBytes = ^TBA;

Var
 Hab, Hmq, Frame, Client, MenuH, Dummy, Hps, Tid : LongInt;
 HDrvList, HStd, HThor, HAuto, HStart, HReport, HClose, HHelpB : LongInt;
 RptFr, RptCl, RptList : LongInt;
 Running, Asking, AutoGo : Boolean;
 DrvL : Array[0..25] of LongInt;
 DrvK : Array[0..25] of TFsKind;   { systeme de fichiers suppose (pilote) }
 SelKind : TFsKind;                 { celui de l'unite choisie }
 DrvN : LongInt;
 DrawnVer, DrawnLit, DrawnReady : LongInt;
 LastSt : LongInt;
 NameZ, NameZ2 : Array[0..1023] of Byte;
 TxtBuf : Array[0..255] of Byte;
 MsgBuf : Array[0..4095] of Byte;
 MsgLen : LongInt;
 MnTpl : Array[0..2047] of Byte;
 MnLen, MnCnt, MnSubHdr, MnSubOuter : LongInt;
 Qmsg : Array[0..7] of LongInt;
 RptL : Array[0..MaxRpt - 1] of String[72];
 RptN : LongInt;
 VolLabel, VolSerial : String;
 InitDrive : LongInt;

Procedure PutZ(A : LongInt; S : String);
Var
 K : LongInt;
 P : PBytes;
Begin
 P := Pointer(A);
 For K := 1 to Length(S) do P^[K - 1] := Ord(S[K]);
 P^[Length(S)] := 0;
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

Procedure S16(P : PBytes; O, V : LongInt);
Begin
 P^[O] := V And 255;
 P^[O + 1] := (V Shr 8) And 255;
End;

{ Messages de plus de 255 caracteres : texte cumule dans MsgBuf }
Procedure MClr;
Begin
 MsgLen := 0;
End;

Procedure MAddS(S : String);
Var
 K : LongInt;
Begin
 For K := 1 to Length(S) do
  If MsgLen < 4000 Then
  Begin
   MsgBuf[MsgLen] := Ord(S[K]);
   Inc(MsgLen);
  End;
End;

Function MShow(Cap : String; Fl : LongInt) : LongInt;
Begin
 MsgBuf[MsgLen] := 0;
 MShow := WinMessageBox(HWND_DESKTOP, Frame, LongInt(@MsgBuf), Z2(Cap), 0, Fl Or MB_MOVEABLE);
End;

Function Ask(Text, Cap : String; Fl : LongInt) : LongInt;
Begin
 MClr;
 MAddS(Text);
 Ask := MShow(Cap, Fl);
End;

{ --- dessin (coordonnees de haut en bas, comme a l'ecran) --- }

Procedure FBar(X1, Y1, X2, Y2, C : LongInt);
Var
 Rc : Array[0..3] of LongInt;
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
Var
 Rc : Array[0..3] of LongInt;
Begin
 If S = '' Then Exit;
 PutZ(LongInt(@TxtBuf), S);
 Rc[0] := X; Rc[1] := CH - Y - 16; Rc[2] := X + Length(S) * 8; Rc[3] := CH - Y;
 Dummy := WinDrawText(Hps, Length(S), LongInt(@TxtBuf), LongInt(@Rc), Fg, Bg, 0);
End;

{ Cadre de groupe grave a l'OS/2 Warp, avec son titre }
Procedure GroupBox(X, Y, W, H : LongInt; T : String);
Begin
 Edge(X, Y + 8, X + W - 2, Y + H - 2, CLR_DARKGRAY, CLR_DARKGRAY);
 Edge(X + 1, Y + 9, X + W - 1, Y + H - 1, CLR_WHITE, CLR_WHITE);
 FBar(X + 2, Y + 10, X + W - 3, Y + H - 3, CLR_PALEGRAY);
 FBar(X + 8, Y, X + 16 + Length(T) * 8, Y + 15, CLR_PALEGRAY);
 OutTxt(X + 12, Y, T, CLR_DARKBLUE, CLR_PALEGRAY);
End;

Function Shorten(S : String; Max : LongInt) : String;
Begin
 If Length(S) > Max Then S := Copy(S, 1, Max - 3) + '...';
 Shorten := S;
End;

{ Nom de l'etape I selon le systeme de fichiers (FsItem de Pasdows 95) }
Function StepName(I : LongInt) : String;
Var
 K : TFsKind;
Begin
 StepName := '';
 If I = 5 Then
 Begin
  StepName := TL('Balayage de surface', 'Surface scan');
  Exit;
 End;
 If WFsKnown = 0 Then K := SelKind Else K := FsType;
 Case K of
  fsNTFS :
   Case I of
    0 : StepName := TL('Secteur d''amorce', 'Boot sector');
    1 : StepName := TL('Table des fichiers (MFT)', 'Master file table (MFT)');
    2 : StepName := TL('Index des r'#130'pertoires', 'Directory indexes');
    3 : StepName := TL('Bitmap de la MFT', 'MFT bitmap');
    4 : StepName := TL('Espace libre ($Bitmap)', 'Free space ($Bitmap)');
   End;
  fsHPFS :
   Case I of
    0 : StepName := TL('Superbloc et bloc de r'#130'serve', 'Super block and spare block');
    1 : StepName := TL('Bitmaps d''allocation', 'Allocation bitmaps');
    2 : StepName := TL('R'#130'pertoires, fnodes, fichiers', 'Directories, fnodes and files');
    3 : StepName := TL('Bande des r'#130'pertoires', 'Directory band');
    4 : StepName := TL('Espace libre (bitmaps)', 'Free space (bitmaps)');
   End;
  Else
   Case I of
    0 : StepName := TL('Descripteur de m'#130'dia', 'Media descriptor');
    1 : StepName := TL('Table d''allocation (FAT)', 'File allocation tables');
    2 : StepName := TL('Structure des r'#130'pertoires', 'Directory structure');
    3 : StepName := TL('Syst'#138'me de fichiers', 'File system');
    4 : StepName := TL('Espace libre', 'Free space');
   End;
 End;
End;

{ Coche verte, croix rouge (erreurs) ou fleche (etape en cours) }
Procedure DrawMark(X, Y, Kind : LongInt);
Var
 I : LongInt;
Begin
 FBar(X, Y, X + 15, Y + 15, CLR_PALEGRAY);
 Case Kind of
  1 : Begin
       For I := 0 to 3 do FBar(X + 2 + I, Y + 7 + I, X + 3 + I, Y + 8 + I, CLR_DARKGREEN);
       For I := 0 to 7 do FBar(X + 6 + I, Y + 10 - I, X + 7 + I, Y + 11 - I, CLR_DARKGREEN);
      End;
  2 : For I := 0 to 9 do
      Begin
       FBar(X + 3 + I, Y + 3 + I, X + 4 + I, Y + 4 + I, CLR_RED);
       FBar(X + 12 - I, Y + 3 + I, X + 13 - I, Y + 4 + I, CLR_RED);
      End;
  3 : For I := 0 to 5 do FBar(X + 5 + I, Y + 2 + I, X + 5 + I, Y + 13 - I, CLR_DARKBLUE);
 End;
End;

Procedure DrawChecks;
Var
 I, Y, K, Fg : LongInt;
 S : String;
Begin
 For I := 0 to 5 do
 Begin
  Y := 174 + I * 22;
  If PhDone[I] <> 0 Then
  Begin
   If PhErr[I] <> 0 Then K := 2 Else K := 1;
  End
  Else If (WPhase = I) And Running Then K := 3
  Else K := 0;
  DrawMark(24, Y, K);
  If (I = 5) And Not Thorough Then Fg := CLR_DARKGRAY Else Fg := CLR_BLACK;
  S := StepName(I);
  FBar(46, Y, 46 + 29 * 8, Y + 15, CLR_PALEGRAY);
  OutTxt(46, Y, Shorten(S, 29), Fg, CLR_PALEGRAY);
 End;
 FBar(22, 308, 284, 324, CLR_PALEGRAY);
 If WFsKnown <> 0 Then
 Begin
  S := TL('Syst'#138'me : ', 'File system: ') + FsName + TL('   Erreurs : ', '   Errors: ') + NStr(ErrorsFound);
  If ErrorsFound > 0 Then Fg := CLR_DARKRED Else Fg := CLR_BLACK;
  OutTxt(24, 308, Shorten(S, 32), Fg, CLR_PALEGRAY);
 End;
End;

Function CellColor(B : LongInt; Lit : Boolean) : LongInt;
Begin
 If Not Lit Then CellColor := CLR_PALEGRAY
 Else
  Case BlockState[B] of
   0 : CellColor := CLR_CYAN;
   1 : CellColor := CLR_DARKCYAN;
   2 : CellColor := CLR_DARKBLUE;
   Else CellColor := CLR_RED;
  End;
End;

Procedure DrawCell(B : LongInt; Lit : Boolean);
Var
 X, Y : LongInt;
Begin
 If BlockState[B] = 255 Then Exit;
 X := MX + (B Mod MapW) * 6;
 Y := MY + (B Div MapW) * 8;
 FBar(X, Y, X + 4, Y + 6, CellColor(B, Lit));
End;

Procedure Swatch(X, Y, C : LongInt; S : String);
Begin
 FBar(X, Y + 3, X + 9, Y + 12, C);
 Edge(X - 1, Y + 2, X + 10, Y + 13, CLR_DARKGRAY, CLR_DARKGRAY);
 OutTxt(X + 16, Y, S, CLR_BLACK, CLR_PALEGRAY);
End;

Procedure DrawMapTitle;
Var
 S : String;
Begin
 If MapReady <> 0 Then
  S := TL('Carte : 1 case = ', 'Map: 1 cell = ') + NStr(SecPerBlk) + TL(' secteurs', ' sectors')
 Else S := TL('Carte du disque', 'Disk map');
 FBar(308, 154, 578, 169, CLR_PALEGRAY);
 FBar(300, 162, 578, 162, CLR_DARKGRAY);
 FBar(301, 163, 579, 163, CLR_WHITE);
 FBar(308, 154, 316 + Length(S) * 8, 169, CLR_PALEGRAY);
 OutTxt(312, 154, Shorten(S, 32), CLR_DARKBLUE, CLR_PALEGRAY);
End;

{ Carte complete, ou seulement les cases qui viennent de s'allumer }
Procedure DrawMap(Full : Boolean);
Var
 B, Lit : LongInt;
Begin
 If (MapVer <> DrawnVer) Or (MapReady <> DrawnReady) Then Full := True;
 Lit := MapLit;
 If Full Then
 Begin
  DrawMapTitle;
  Edge(MX - 3, MY - 3, MX + MapW * 6 + 1, MY + MapH * 8 + 1, CLR_DARKGRAY, CLR_WHITE);
  FBar(MX - 2, MY - 2, MX + MapW * 6, MY + MapH * 8, CLR_WHITE);
  DrawnVer := MapVer;
  DrawnReady := MapReady;
  If MapReady <> 0 Then
   For B := 0 to MapN - 1 do DrawCell(B, B < Lit);
  DrawnLit := Lit;
  Exit;
 End;
 If MapReady = 0 Then Exit;
 While DrawnLit < Lit do
 Begin
  DrawCell(DrawnLit, True);
  Inc(DrawnLit);
 End;
End;

Procedure DrawProgress;
Var
 W, F, P, K, Cx : LongInt;
 S : String;
Begin
 Edge(10, BarY - 2, CW - 11, BarY + 17, CLR_DARKGRAY, CLR_WHITE);
 Edge(11, BarY - 1, CW - 12, BarY + 16, CLR_BLACK, CLR_PALEGRAY);
 P := WPct;
 If P < 0 Then P := 0;
 If P > 100 Then P := 100;
 If (Not Running) And (WState = ST_IDLE) Then P := 0;
 W := CW - 24;
 F := W * P Div 100;
 If F > 0 Then FBar(12, BarY, 12 + F - 1, BarY + 15, CLR_DARKBLUE);
 If F < W Then FBar(12 + F, BarY, 12 + W - 1, BarY + 15, CLR_WHITE);
 Str(P, S);
 S := S + ' %';
 Cx := 12 + (W - Length(S) * 8) Div 2;
 For K := 1 to Length(S) do
  If Cx + (K - 1) * 8 + 4 < 12 + F Then OutTxt(Cx + (K - 1) * 8, BarY, S[K], CLR_WHITE, CLR_DARKBLUE)
  Else OutTxt(Cx + (K - 1) * 8, BarY, S[K], CLR_BLACK, CLR_WHITE);
End;

Function StateText(Var C : LongInt) : String;
Var
 S : String;
Begin
 C := CLR_BLACK;
 If Running Then
 Begin
  If WAbort <> 0 Then S := TL('Arr'#136't en cours...', 'Stopping...')
  Else If WPhase >= 0 Then
  Begin
   If WPhase = 5 Then S := WStatus
   Else
   Begin
    S := TL('V'#130'rification de ', 'Checking ') + DrivePath + ' : ' + StepName(WPhase);
    If (WStatus <> '') And (WPhase = 2) Then S := S + ' - ' + WStatus;
   End;
  End
  Else S := WStatus;
 End
 Else
  Case WState of
   ST_IDLE : S := TL('Choisissez une unit'#130', puis D'#130'marrer.', 'Choose a drive, then Start.');
   ST_FAIL : Begin S := WFailMsg; C := CLR_DARKRED; End;
   Else
    If WAbort <> 0 Then
    Begin
     S := TL('V'#130'rification de ', 'Check of ') + DrivePath + TL(' interrompue.', ' stopped.');
     C := CLR_DARKRED;
    End
    Else If ErrorsFound = 0 Then
    Begin
     S := TL('V'#130'rification de ', 'Check of ') + DrivePath + TL(' termin'#130'e : aucune erreur.', ' done: no errors.');
     C := CLR_DARKGREEN;
    End
    Else
    Begin
     S := TL('V'#130'rification de ', 'Check of ') + DrivePath + TL(' termin'#130'e : ', ' done: ') + NStr(ErrorsFound) +
          TL(' erreur(s).', ' error(s).');
     C := CLR_DARKRED;
    End;
  End;
 StateText := Shorten(S, 72);
End;

Procedure DrawStatus;
Var
 C : LongInt;
 S : String;
Begin
 S := StateText(C);
 FBar(10, StatY, CW - 10, StatY + 17, CLR_PALEGRAY);
 OutTxt(12, StatY + 1, S, C, CLR_PALEGRAY);
End;

Procedure PaintAll(H : LongInt);
Begin
 Hps := WinBeginPaint(H, 0, 0);
 FBar(0, 0, CW - 1, CH - 1, CLR_PALEGRAY);
 OutTxt(12, 4, TL('Unit'#130' '#133' v'#130'rifier :', 'Drive to check:'), CLR_BLACK, CLR_PALEGRAY);
 GroupBox(300, 4, 280, 140, TL('Type de v'#130'rification', 'Type of test'));
 OutTxt(336, 46, TL('fichiers et dossiers', 'files and folders'), CLR_DARKGRAY, CLR_PALEGRAY);
 OutTxt(336, 86, TL('et balayage de surface', 'and surface scan'), CLR_DARKGRAY, CLR_PALEGRAY);
 GroupBox(12, 154, 276, 180, TL('V'#130'rifications', 'Checks'));
 GroupBox(300, 154, 280, 180, '');
 DrawChecks;
 Swatch(314, 298, CLR_CYAN, TL('Libre', 'Free'));
 Swatch(314, 314, CLR_DARKBLUE, TL('Utilis'#130, 'Used'));
 Swatch(412, 298, CLR_DARKCYAN, TL('En partie utilis'#130, 'Partly used'));
 Swatch(412, 314, CLR_RED, TL('D'#130'fectueux', 'Bad sectors'));
 DrawnVer := -1;
 DrawMap(True);
 DrawProgress;
 DrawStatus;
 Dummy := WinEndPaint(Hps);
End;

Procedure Refresh;
Begin
 If Client = 0 Then Exit;
 Hps := WinGetPS(Client);
 If Hps = 0 Then Exit;
 DrawChecks;
 DrawMap(False);
 DrawProgress;
 DrawStatus;
 Dummy := WinReleasePS(Hps);
End;

Procedure Redraw;
Begin
 If Client <> 0 Then Dummy := WinInvalidateRect(Client, 0, 1);
End;

{ --- menus (gabarit de PM) --- }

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
 MSubBegin(300, TL('~Fichier', '~File'));
 MAdd(cmStart, TL('~V'#130'rifier maintenant'#9'Entr'#130'e', '~Check now'#9'Enter'));
 MAdd(cmStop, TL('~Arr'#136'ter'#9'Echap', '~Stop'#9'Esc'));
 MAdd(0, '');
 MAdd(cmReport, TL('~Rapport...', '~Report...'));
 MAdd(cmSave, TL('~Enregistrer le rapport', '~Save the report'));
 MAdd(0, '');
 MAdd(cmQuit, TL('~Quitter'#9'F3', 'E~xit'#9'F3'));
 MSubEnd;
 MSubBegin(301, TL('~Options', '~Options'));
 MAdd(cmStd, TL('V'#130'rification ~standard', '~Standard test'));
 MAdd(cmThor, TL('V'#130'rification ~minutieuse', '~Thorough test'));
 MAdd(0, '');
 MAdd(cmAuto, TL('Correction ~automatique', '~Automatically fix errors'));
 MAdd(0, '');
 MAdd(cmRefresh, TL('Actualiser la liste des ~unit'#130's', '~Refresh the drive list'));
 MSubEnd;
 MSubBegin(302, TL('~Aide', '~Help'));
 MAdd(cmHelp, TL('~Aide g'#130'n'#130'rale'#9'F1', '~General help'#9'F1'));
 MAdd(0, '');
 MAdd(cmAbout, TL('~Informations sur le produit', '~Product information'));
 MSubEnd;
 S16(@MnTpl, 0, MnLen); S16(@MnTpl, 2, 0); S16(@MnTpl, 4, MnCnt);
 MenuH := WinCreateMenu(Frame, LongInt(@MnTpl));
End;

Procedure MenuCheck(Id : LongInt; On : Boolean);
Begin
 If MenuH = 0 Then Exit;
 If On Then Dummy := WinSendMsg(MenuH, MM_SETITEMATTR, Id Or $10000, MIA_CHECKED Or (MIA_CHECKED Shl 16))
 Else Dummy := WinSendMsg(MenuH, MM_SETITEMATTR, Id Or $10000, MIA_CHECKED);
End;

Procedure MenuEnable(Id : LongInt; On : Boolean);
Begin
 If MenuH = 0 Then Exit;
 If On Then Dummy := WinSendMsg(MenuH, MM_SETITEMATTR, Id Or $10000, MIA_DISABLED)
 Else Dummy := WinSendMsg(MenuH, MM_SETITEMATTR, Id Or $10000, MIA_DISABLED Or (MIA_DISABLED Shl 16));
End;

Function HasReport : Boolean;
Begin
 HasReport := (WState = ST_DONE) And (WFsKnown <> 0);
End;

{ Controles et menus selon l'etat (travail en cours ou non) }
Procedure SyncUI;
Var
 E : LongInt;
Begin
 If Running Then E := 0 Else E := 1;
 Dummy := WinEnableWindow(HDrvList, E);
 Dummy := WinEnableWindow(HStd, E);
 Dummy := WinEnableWindow(HThor, E);
 Dummy := WinEnableWindow(HAuto, E);
 Dummy := WinEnableWindow(HReport, Ord((Not Running) And HasReport));
 If Running Then Dummy := WinSetWindowText(HStart, Z(TL('~Arr'#136'ter', '~Stop')))
 Else Dummy := WinSetWindowText(HStart, Z(TL('~D'#130'marrer', '~Start')));
 MenuEnable(cmStart, Not Running);
 MenuEnable(cmStop, Running);
 MenuEnable(cmReport, (Not Running) And HasReport);
 MenuEnable(cmSave, (Not Running) And HasReport);
 MenuEnable(cmStd, Not Running);
 MenuEnable(cmThor, Not Running);
 MenuEnable(cmAuto, Not Running);
 MenuEnable(cmRefresh, Not Running);
 MenuCheck(cmStd, Not Thorough);
 MenuCheck(cmThor, Thorough);
 MenuCheck(cmAuto, AutoFix);
End;

{ --- unites --- }

{ Nom et numero de serie du volume (DosQueryFSInfo, niveau 2) }
Procedure VolumeInfo(D : LongInt; Var Lbl, Ser : String);
Var
 Buf : Array[0..63] of Byte;
 K, V : LongInt;
Begin
 Lbl := ''; Ser := '';
 FillChar(Buf, SizeOf(Buf), 0);
 If DosQueryFSInfo(D + 1, 2, LongInt(@Buf), SizeOf(Buf)) <> 0 Then Exit;
 For K := 1 to Buf[4] do
  If K <= 11 Then Lbl := Lbl + Chr(Buf[4 + K]);
 V := LongInt(Buf[0]) Or (LongInt(Buf[1]) Shl 8) Or (LongInt(Buf[2]) Shl 16) Or (LongInt(Buf[3]) Shl 24);
 If V <> 0 Then Ser := IntToHex((V Shr 16) And $FFFF, 4) + '-' + IntToHex(V And $FFFF, 4);
End;

{ Description de l'unite par le noyau (KrnDiskCtl 17) : secteurs et pilote }
Function DriveInfo(D : LongInt; Var Secs : LongInt; Var Fsd : String) : Boolean;
Var
 Info : Array[0..47] of Byte;
 K : LongInt;
Begin
 FillChar(Info, SizeOf(Info), 0);
 DriveInfo := False;
 Secs := 0; Fsd := '';
 If KDisk(17, D, LongInt(@Info)) <> 0 Then Exit;
 Secs := RdL(@Info, 8);
 K := 16;
 While (K < 32) And (Info[K] <> 0) do
 Begin
  Fsd := Fsd + Chr(Info[K]);
  Inc(K);
 End;
 DriveInfo := Secs > 0;
End;

Function SizeText(Secs : LongInt) : String;
Begin
 If Secs >= 2048 * 10 Then SizeText := NStr(Secs Div 2048) + TL(' Mo', ' MB')
 Else SizeText := NStr(Secs Div 2) + TL(' Ko', ' KB');
End;

Function Pad(S : String; N : LongInt) : String;
Begin
 While Length(S) < N do S := S + ' ';
 Pad := S;
End;

Procedure FillDrives;
Var
 D, Secs, Sel, K : LongInt;
 Fsd, Lbl, Ser, S : String;
Begin
 Dummy := WinSendMsg(HDrvList, LM_DELETEALL, 0, 0);
 DrvN := 0;
 Sel := 0;
 For D := 0 to 25 do
  If DriveInfo(D, Secs, Fsd) Then
  Begin
   VolumeInfo(D, Lbl, Ser);
   S := Chr(65 + D) + ':  ' + Pad(Fsd, 6) + ' ' + Pad(SizeText(Secs), 10) + ' ' + Lbl;
   Dummy := WinSendMsg(HDrvList, LM_INSERTITEM, -1, Z(S));
   DrvL[DrvN] := D;
   If Fsd = 'HPFS' Then DrvK[DrvN] := fsHPFS
   Else If Fsd = 'NTFS' Then DrvK[DrvN] := fsNTFS
   Else DrvK[DrvN] := fsFAT16;
   If D = InitDrive Then Sel := DrvN;
   Inc(DrvN);
  End;
 SelKind := fsFAT16;
 If DrvN > 0 Then
 Begin
  SelKind := DrvK[Sel];
  Dummy := WinSendMsg(HDrvList, LM_SELECTITEM, Sel, 1);
 End;
 K := 0;
End;

{ --- rapport --- }

Procedure RAdd(S : String);
Begin
 If RptN < MaxRpt Then
 Begin
  RptL[RptN] := Copy(S, 1, 72);
  Inc(RptN);
 End;
End;

{ Ligne longue coupee en morceaux de 64 caracteres au plus }
Procedure RWrap(Pre : String; S : String);
Var
 K : LongInt;
Begin
 While Length(S) > 64 do
 Begin
  K := 64;
  While (K > 30) And (S[K] <> ' ') do Dec(K);
  If K <= 30 Then K := 64;
  RAdd(Pre + Copy(S, 1, K));
  Delete(S, 1, K);
  Pre := '   ';
 End;
 RAdd(Pre + S);
End;

Function RJ(Const S : String; N : Integer) : String;
Var
 R : String;
Begin
 R := S;
 While Length(R) < N do R := ' ' + R;
 RJ := R;
End;

{ Taille en Ko de N unites }
Function UKb(N : LongInt) : String;
Begin
 If UnitBytes >= 1024 Then UKb := NStr(N * (UnitBytes Div 1024))
 Else If UnitBytes > 0 Then UKb := NStr(N Div (1024 Div UnitBytes))
 Else UKb := '0';
End;

Function Two(V : LongInt) : String;
Var
 S : String;
Begin
 Str(V, S);
 If Length(S) < 2 Then S := '0' + S;
 Two := S;
End;

Procedure BuildReport;
Var
 Dt : Array[0..15] of Byte;
 K, E, Sys : LongInt;
 S : String;
Begin
 RptN := 0;
 FillChar(Dt, SizeOf(Dt), 0);
 Dummy := DosGetDateTime(LongInt(@Dt));
 RAdd(TL('Rapport de ScanDisk pour OS2-Zero', 'ScanDisk report for OS2-Zero'));
 RAdd('---------------------------------');
 RAdd(TL('Date : ', 'Date: ') + Two(Dt[4]) + '/' + Two(Dt[5]) + '/' + LStr(LongInt(Dt[6]) Or (LongInt(Dt[7]) Shl 8)) +
      ' ' + Two(Dt[0]) + ':' + Two(Dt[1]));
 RAdd(TL('Unit'#130' : ', 'Drive: ') + DrivePath + ' (' + FsName + TL(', pilote ', ', driver ') + FsdName + '.IFS)');
 VolumeInfo(Drv, VolLabel, VolSerial);
 If VolLabel <> '' Then S := TL('Volume : ', 'Volume: ') + VolLabel Else S := TL('Volume sans nom', 'Volume has no label');
 If VolSerial <> '' Then S := S + TL('    Num'#130'ro de s'#130'rie : ', '    Serial number: ') + VolSerial;
 RAdd(S);
 If Thorough Then RAdd(TL('Type : minutieuse (avec balayage de surface)', 'Type: thorough (with surface scan)'))
 Else RAdd(TL('Type : standard (fichiers et dossiers)', 'Type: standard (files and folders)'));
 RAdd('');
 If WAbort <> 0 Then
 Begin
  RWrap('', TL('La v'#130'rification a '#130't'#130' interrompue : les r'#130'sultats sont incomplets.',
                'The check was stopped: the results are incomplete.'));
  RAdd('');
 End;
 If WasDirtyF <> 0 Then
  RWrap('', TL('Le volume n''avait pas '#130't'#130' ferm'#130' proprement (arr'#136't sans fermeture du syst'#138'me).',
               'The volume had not been closed properly (shutdown without closing the system).'));
 If FixDone <> 0 Then
 Begin
  RAdd(TL('Erreurs trouv'#130'es avant la correction : ', 'Errors found before the correction: ') + NStr(FirstErrors));
  For K := 0 to FirstLogN - 1 do
   If FirstLogErr[K] Then RWrap(' - ', FirstLogMsg[K]);
  If FixRc <> 0 Then
   RAdd(TL('Le pilote ', 'The driver ') + FsdName + TL('.IFS refuse la correction (erreur ', '.IFS refused the correction (error ') +
        LStr(FixRc) + ').')
  Else
  Begin
   RAdd(TL('Correction par ', 'Correction by ') + FsdName + '.IFS :');
   If (FixFixed = 0) And (FixLost = 0) Then RAdd(TL('   rien '#133' corriger.', '   nothing to fix.'));
   If FixFixed > 0 Then RAdd('   ' + NStr(FixFixed) + TL(' erreur(s) corrig'#130'e(s).', ' error(s) fixed.'));
   If FixLost > 0 Then
   Begin
    If FsType = fsHPFS Then RAdd('   ' + NStr(FixLost) + TL(' secteur(s) perdu(s) lib'#130'r'#130'(s).', ' lost sector(s) freed.'))
    Else RAdd('   ' + NStr(FixLost) + TL(' unit'#130'(s) d''allocation perdue(s) lib'#130'r'#130'e(s).',
                                       ' lost allocation unit(s) freed.'));
   End;
  End;
  RAdd(TL('Nouvelle v'#130'rification apr'#138's la correction :', 'New check after the correction:'));
  RAdd('');
 End;
 Sys := TotUnits - FreeUnits - FileUnits - DirUnits - BadUnits;
 If Sys < 0 Then Sys := 0;
 RAdd(RJ(UKb(TotUnits), 14) + TL(' Ko d''espace disque total', ' KB total disk space'));
 RAdd(RJ(UKb(FileUnits), 14) + TL(' Ko dans ', ' KB in ') + NStr(NFiles) + TL(' fichier(s)', ' file(s)'));
 RAdd(RJ(UKb(DirUnits), 14) + TL(' Ko dans ', ' KB in ') + NStr(NDirs) + TL(' r'#130'pertoire(s)', ' director(ies)'));
 RAdd(RJ(UKb(Sys), 14) + TL(' Ko r'#130'serv'#130's au syst'#138'me', ' KB reserved for the system'));
 If BadUnits > 0 Then RAdd(RJ(UKb(BadUnits), 14) + TL(' Ko dans des secteurs d'#130'fectueux', ' KB in bad sectors'));
 RAdd(RJ(UKb(FreeUnits), 14) + TL(' Ko disponibles', ' KB available'));
 RAdd('');
 RAdd(RJ(NStr(UnitBytes), 14) + TL(' octets dans chaque unit'#130' d''allocation', ' bytes in each allocation unit'));
 RAdd(RJ(NStr(TotUnits), 14) + TL(' unit'#130's d''allocation au total', ' total allocation units'));
 RAdd(RJ(NStr(FreeUnits), 14) + TL(' unit'#130's d''allocation disponibles', ' available allocation units'));
 If Thorough Then
 Begin
  RAdd('');
  RAdd(TL('Balayage de surface : ', 'Surface scan: ') + NStr(SurfDone) + TL(' secteurs examin'#130's, ', ' sectors examined, ') +
       NStr(SurfBad) + TL(' d'#130'fectueux.', ' bad.'));
  If SurfBad > 0 Then
   RWrap('', TL('Des secteurs sont illisibles : sauvegardez les fichiers de cette unit'#130' sans tarder.',
                'Some sectors are unreadable: back up the files of this drive without delay.'));
 End;
 If ReadFails > 0 Then RAdd(TL('Attention : ', 'Warning: ') + LStr(ReadFails) +
                            TL(' lecture(s) de secteurs en '#130'chec.', ' sector read(s) failed.'));
 RAdd('');
 If ErrorsFound = 0 Then
  RAdd(TL('Aucune erreur trouv'#130'e : le disque est en bon '#130'tat.', 'No errors found: the disk is in good condition.'))
 Else
 Begin
  RAdd(NStr(ErrorsFound) + TL(' erreur(s) trouv'#130'e(s) :', ' error(s) found:'));
  For K := 0 to LogN - 1 do
   If LogErr[K] Then RWrap(' - ', LogMsg[K]);
  E := 0;
  For K := 0 to LogN - 1 do If LogErr[K] Then Inc(E);
  If ErrorsFound > E Then
   RAdd('   ... ' + TL('et d''autres (', 'and more (') + LStr(ErrorsFound) + TL(' au total)', ' in all)'));
  If FixDone = 0 Then
   RWrap('', TL('Ces erreurs n''ont pas '#130't'#130' corrig'#130'es (Options, Correction automatique, ou r'#130'pondre Oui '#133' la question).',
                'These errors were not fixed (Options, Automatically fix errors, or answer Yes to the question).'));
 End;
 E := 0;
 For K := 0 to LogN - 1 do If Not LogErr[K] Then Inc(E);
 If E > 0 Then
 Begin
  RAdd('');
  RAdd(TL('Remarques :', 'Notes:'));
  For K := 0 to LogN - 1 do
   If Not LogErr[K] Then RWrap('   ', LogMsg[K]);
 End;
End;

Function LogFileName : String;
Var
 P : LongInt;
 S : String;
 Q : PBytes;
Begin
 S := '';
 P := 0;
 If DosScanEnv(Z('TEMP'), LongInt(@P)) = 0 Then
  If P <> 0 Then
  Begin
   Q := Pointer(P);
   While (Q^[Length(S)] <> 0) And (Length(S) < 200) do S := S + Chr(Q^[Length(S)]);
  End;
 If S = '' Then S := 'C:\';
 If S[Length(S)] <> '\' Then S := S + '\';
 LogFileName := S + 'SCANDISK.LOG';
End;

Procedure SaveReport;
Var
 F : Text;
 K : LongInt;
 N : String;
Begin
 If RptN = 0 Then BuildReport;
 N := LogFileName;
 {$I-}
 Assign(F, N); Rewrite(F);
 {$I+}
 If IOResult <> 0 Then
 Begin
  Dummy := Ask(TL('Impossible d'''#130'crire le fichier ', 'Cannot write the file ') + N + '.', 'ScanDisk', MB_OK Or MB_ERROR);
  Exit;
 End;
 For K := 0 to RptN - 1 do WriteLn(F, RptL[K]);
 Close(F);
 Dummy := Ask(TL('Le rapport a '#130't'#130' enregistr'#130' dans ', 'The report was saved in ') + N + '.', 'ScanDisk',
              MB_OK Or MB_INFORMATION);
End;

Procedure CloseReport;
Begin
 If RptFr = 0 Then Exit;
 Dummy := WinDestroyWindow(RptFr);
 RptFr := 0; RptCl := 0; RptList := 0;
 Dummy := WinEnableWindow(Frame, 1);
 Dummy := WinSetFocus(HWND_DESKTOP, Client);
End;

Function RptProc(H, Msg0, Mp1, Mp2 : LongInt) : LongInt;
Var
 Ps : LongInt;
 Rc : Array[0..3] of LongInt;
Begin
 RptProc := 0;
 Case Msg0 of
  WM_PAINT :
   Begin
    Ps := WinBeginPaint(H, 0, 0);
    Rc[0] := 0; Rc[1] := 0; Rc[2] := RW; Rc[3] := RH;
    Dummy := WinFillRect(Ps, LongInt(@Rc), CLR_PALEGRAY);
    Dummy := WinEndPaint(Ps);
   End;
  WM_COMMAND :
   Case Lo16(Mp1) of
    ID_RSAVE : SaveReport;
    ID_ROK : CloseReport;
   End;
  WM_CHAR :
   If ((Lo16(Mp1) And KC_KEYUP) = 0) And ((Lo16(Mp1) And KC_VIRTUALKEY) <> 0) And (Hi16(Mp2) = VK_ESC) Then
   Begin
    CloseReport;
    RptProc := 1;
   End
   Else RptProc := WinDefWindowProc(H, Msg0, Mp1, Mp2);
  WM_CLOSE : CloseReport;
 Else
  RptProc := WinDefWindowProc(H, Msg0, Mp1, Mp2);
 End;
End;

Procedure OpenReport;
Var
 Fl, K, Sw, Sh, Fw, Fh, H : LongInt;
 Rc : Array[0..3] of LongInt;
Begin
 If RptFr <> 0 Then Exit;
 BuildReport;
 Fl := FCF_TITLEBAR Or FCF_SYSMENU Or FCF_DLGBORDER;
 RptCl := 0;
 RptFr := WinCreateStdWindow(HWND_DESKTOP, 0, LongInt(@Fl), Z('ScanDiskRpt'),
                             Z2(TL('Rapport de ScanDisk - ', 'ScanDisk report - ') + DrivePath), 0, 0, 0, LongInt(@RptCl));
 If RptFr = 0 Then Exit;
 Rc[0] := 0; Rc[1] := 0; Rc[2] := RW; Rc[3] := RH;
 Dummy := WinCalcFrameRect(RptFr, LongInt(@Rc), 0);
 Fw := Rc[2] - Rc[0]; Fh := Rc[3] - Rc[1];
 Sw := WinQuerySysValue(HWND_DESKTOP, SV_CXSCREEN); Sh := WinQuerySysValue(HWND_DESKTOP, SV_CYSCREEN);
 Dummy := WinSetWindowPos(RptFr, HWND_TOP, (Sw - Fw) Div 2, (Sh - Fh) Div 2, Fw, Fh,
                          SWP_SIZE Or SWP_MOVE Or SWP_ZORDER Or SWP_SHOW Or SWP_ACTIVATE);
 H := RH - 52;
 RptList := WinCreateWindow(RptCl, WC_LISTBOX, 0, WS_VISIBLE Or WS_TABSTOP, 8, RH - 8 - H, RW - 16, H,
                            RptCl, HWND_TOP, ID_RLIST, 0, 0);
 Dummy := WinCreateWindow(RptCl, WC_BUTTON, Z(TL('~Enregistrer', '~Save')), WS_VISIBLE Or WS_TABSTOP Or BS_PUSHBUTTON,
                          8, 8, 112, 28, RptCl, HWND_TOP, ID_RSAVE, 0, 0);
 Dummy := WinCreateWindow(RptCl, WC_BUTTON, Z('OK'), WS_VISIBLE Or WS_TABSTOP Or BS_PUSHBUTTON Or BS_DEFAULT,
                          128, 8, 96, 28, RptCl, HWND_TOP, ID_ROK, 0, 0);
 For K := 0 to RptN - 1 do Dummy := WinSendMsg(RptList, LM_INSERTITEM, -1, Z(RptL[K]));
 Dummy := WinEnableWindow(Frame, 0);
 Dummy := WinSetFocus(HWND_DESKTOP, RptList);
End;

{ --- commandes --- }

Procedure ShowHelp;
Begin
 MClr;
 MAddS(TL('ScanDisk v'#130'rifie une unit'#130' de disque : FAT12, FAT16, FAT32, HPFS ou NTFS.'#10#10,
          'ScanDisk checks a disk drive: FAT12, FAT16, FAT32, HPFS or NTFS.'#10#10));
 MAddS(TL('1. Choisissez l''unit'#130' dans la liste.'#10, '1. Choose the drive in the list.'#10));
 MAddS(TL('2. Standard : v'#130'rifie les fichiers et les dossiers (cinq '#130'tapes). Minutieuse : '#130'galement le balayage de surface (lecture de tous les secteurs).'#10,
          '2. Standard: checks the files and folders (five steps). Thorough: also scans the surface (reads every sector).'#10));
 MAddS(TL('3. D'#130'marrer. Arr'#136'ter interrompt le travail.'#10#10, '3. Start. Stop interrupts the work.'#10#10));
 MAddS(TL('S''il y a des erreurs, ScanDisk propose de les faire corriger par le pilote du volume (HPFS.IFS, NTFS.IFS ou FAT32.IFS), puis v'#130'rifie de nouveau. ',
          'If there are errors, ScanDisk offers to have them fixed by the volume driver (HPFS.IFS, NTFS.IFS or FAT32.IFS), then checks again. '));
 MAddS(TL('Avec Correction automatique, la question n''est pas pos'#130'e.'#10#10, 'With Automatically fix errors, no question is asked.'#10#10));
 MAddS(TL('La carte montre l''occupation du disque ; pendant le balayage de surface, les cases s''allument au fur et '#133' mesure de la lecture.'#10#10,
          'The map shows how the disk is used; during the surface scan, the cells light up as they are read.'#10#10));
 MAddS(TL('Le CD-ROM, la disquette et les unit'#130's r'#130'seau ne sont pas propos'#130's. En ligne de commande : CHKDSK unit'#130': /F.',
          'The CD-ROM, the diskette and network drives are not offered. From the command line: CHKDSK drive: /F.'));
 Dummy := MShow(TL('Aide de ScanDisk', 'ScanDisk help'), MB_OK Or MB_INFORMATION);
End;

Procedure ShowAbout;
Begin
 MClr;
 MAddS(TL('ScanDisk pour OS2-Zero'#10'Version 1.0'#10#10, 'ScanDisk for OS2-Zero'#10'Version 1.0'#10#10));
 MAddS(TL('Port pour OS/2 Presentation Manager de ScanDisk du projet Pasdows 95.'#10#10,
          'OS/2 Presentation Manager port of ScanDisk from the Pasdows 95 project.'#10#10));
 MAddS(TL('Logiciel libre sous licence MIT.'#10, 'Free software under the MIT license.'#10));
 MAddS('Sylvain Maltais'#10'support@gladir.com'#10'https://www.gladir.com/os2-0');
 Dummy := MShow(TL('Informations sur le produit', 'Product information'), MB_OK Or MB_INFORMATION);
End;

Procedure ReadOptions;
Begin
 Thorough := WinSendMsg(HThor, BM_QUERYCHECK, 0, 0) <> 0;
 AutoFix := WinSendMsg(HAuto, BM_QUERYCHECK, 0, 0) <> 0;
End;

Procedure SetOptions;
Begin
 Dummy := WinSendMsg(HStd, BM_SETCHECK, Ord(Not Thorough), 0);
 Dummy := WinSendMsg(HThor, BM_SETCHECK, Ord(Thorough), 0);
 Dummy := WinSendMsg(HAuto, BM_SETCHECK, Ord(AutoFix), 0);
 SyncUI;
 Refresh;
End;

Procedure StartCheck;
Var
 Sel, K : LongInt;
Begin
 If Running Then Exit;
 Sel := WinSendMsg(HDrvList, LM_QUERYSELECTION, -1, 0);
 If (Sel < 0) Or (Sel >= DrvN) Then
 Begin
  If DrvN = 0 Then
   Dummy := Ask(TL('Aucune unit'#130' de disque v'#130'rifiable : aucun volume HPFS, NTFS ou FAT n''est mont'#130' sur un disque.',
                   'No drive can be checked: no HPFS, NTFS or FAT volume is mounted on a disk.'), 'ScanDisk', MB_OK Or MB_WARNING)
  Else
   Dummy := Ask(TL('Choisissez d''abord l''unit'#130' '#133' v'#130'rifier.', 'First choose the drive to check.'), 'ScanDisk',
                MB_OK Or MB_INFORMATION);
  Exit;
 End;
 ReadOptions;
 Drv := DrvL[Sel];
 DrivePath := Chr(65 + Drv) + ':';
 If Not DriveInfo(Drv, VolSecs, FsdName) Then
 Begin
  Dummy := Ask(TL('L''unit'#130' ', 'Drive ') + DrivePath + TL(' n''est plus disponible.', ' is no longer available.'),
               'ScanDisk', MB_OK Or MB_ERROR);
  FillDrives;
  Exit;
 End;
 For K := 0 to 5 do
 Begin
  PhDone[K] := 0; PhErr[K] := 0;
 End;
 WAbort := 0; WPct := 0; WPhase := -1; WAnswer := 0; WFsKnown := 0;
 WFailMsg := ''; WStatus := TL('Pr'#130'paration...', 'Preparing...');
 MapReady := 0; MapLit := 0; Inc(MapVer);
 ErrorsFound := 0;
 WState := ST_RUN;
 Running := True;
 LastSt := ST_RUN;
 RptN := 0;
 SyncUI;
 Redraw;
 Tid := 0;
 If DosCreateThread(LongInt(@Tid), LongInt(@Worker), 0, 0, 1048576) <> 0 Then
 Begin
  Running := False;
  WState := ST_FAIL;
  WFailMsg := TL('Impossible de cr'#130'er le fil de v'#130'rification.', 'Cannot create the checking thread.');
  SyncUI;
  Redraw;
 End;
End;

Procedure StopCheck;
Begin
 If Not Running Then Exit;
 WAbort := 1;
 Refresh;
End;

{ Question posee pour le fil : corriger les erreurs ? }
Procedure AskFix;
Var
 R : LongInt;
Begin
 Asking := True;
 Dummy := WinStopTimer(Hab, Client, 1);
 Refresh;
 MClr;
 If ErrorsFound > 0 Then
  MAddS(TL('ScanDisk a trouv'#130' ', 'ScanDisk found ') + NStr(ErrorsFound) + TL(' erreur(s) sur l''unit'#130' ', ' error(s) on drive ') +
        DrivePath + '.'#10#10)
 Else
  MAddS(TL('L''unit'#130' ', 'Drive ') + DrivePath + TL(' n''a pas '#130't'#130' ferm'#130'e proprement.', ' was not closed properly.') + #10#10);
 MAddS(TL('Voulez-vous que le pilote ', 'Do you want the driver ') + FsdName + TL('.IFS corrige le volume maintenant ?'#10#10,
       '.IFS to fix the volume now?'#10#10));
 MAddS(TL('Le rapport donnera la liste des erreurs et le r'#130'sultat de la correction.',
          'The report will list the errors and the result of the correction.'));
 R := MShow('ScanDisk', MB_YESNO Or MB_QUERY);
 If R = MBID_YES Then WAnswer := 1 Else WAnswer := 2;
 Dummy := WinStartTimer(Hab, Client, 1, 150);
 Asking := False;
End;

Procedure TimerTick;
Begin
 If (WState = ST_ASK) And Not Asking Then
 Begin
  AskFix;
  Exit;
 End;
 If Running And ((WState = ST_DONE) Or (WState = ST_FAIL)) Then
 Begin
  Running := False;
  SyncUI;
  Redraw;
  If WState = ST_FAIL Then
   Dummy := Ask(WFailMsg, 'ScanDisk', MB_OK Or MB_ERROR)
  Else If WAbort = 0 Then
  Begin
   If ErrorsFound > 0 Then Dummy := WinAlarm(HWND_DESKTOP, 0);
   OpenReport;
  End;
  Exit;
 End;
 If Running Then Refresh;
End;

Function KeyChar(Mp1, Mp2 : LongInt) : Boolean;
Var
 Fl, Vk : LongInt;
Begin
 KeyChar := True;
 Fl := Lo16(Mp1); Vk := Hi16(Mp2);
 If (Fl And KC_KEYUP) <> 0 Then
 Begin
  KeyChar := False;
  Exit;
 End;
 If (Fl And KC_VIRTUALKEY) <> 0 Then
 Begin
  If Vk = VK_ESC Then Begin StopCheck; Exit; End;
  If Vk = VK_F1 Then Begin ShowHelp; Exit; End;
  If Vk = VK_F3 Then Begin Dummy := WinPostMsg(Client, WM_CLOSE, 0, 0); Exit; End;
 End;
 KeyChar := False;
End;

Procedure Command(Id : LongInt);
Begin
 Case Id of
  ID_START, cmStart, cmStop :
   If Running Then StopCheck Else If Id <> cmStop Then StartCheck;
  ID_REPORT, cmReport : If (Not Running) And HasReport Then OpenReport;
  cmSave : If (Not Running) And HasReport Then
           Begin
            BuildReport;
            SaveReport;
           End;
  ID_CLOSE, cmQuit : Dummy := WinPostMsg(Client, WM_CLOSE, 0, 0);
  ID_HELPB, cmHelp : ShowHelp;
  cmAbout : ShowAbout;
  cmStd : If Not Running Then Begin Thorough := False; SetOptions; End;
  cmThor : If Not Running Then Begin Thorough := True; SetOptions; End;
  cmAuto : If Not Running Then Begin AutoFix := Not AutoFix; SetOptions; End;
  cmRefresh : If Not Running Then FillDrives;
 End;
End;

Function MainProc(H, Msg0, Mp1, Mp2 : LongInt) : LongInt;
Var
 K : LongInt;
Begin
 MainProc := 0;
 Case Msg0 of
  WM_PAINT : PaintAll(H);
  WM_TIMER : If Lo16(Mp1) = 1 Then TimerTick;
  WM_COMMAND : Command(Lo16(Mp1));
  WM_CONTROL :
   Begin
    Case Lo16(Mp1) of
     ID_STD, ID_THOR, ID_AUTO :
      If Hi16(Mp1) = BN_CLICKED Then
      Begin
       { Les deux boutons radio sont dans la zone cliente (pas dans une
         boite de dialogue) : decocher l'autre soi-meme }
       If Lo16(Mp1) = ID_STD Then
        Dummy := WinSendMsg(HThor, BM_SETCHECK, 0, 0)
       Else If Lo16(Mp1) = ID_THOR Then
        Dummy := WinSendMsg(HStd, BM_SETCHECK, 0, 0);
       ReadOptions;
       SyncUI;
       Refresh;
      End;
     ID_LIST :
      If (Hi16(Mp1) = LN_ENTER) And Not Running Then StartCheck
      Else If (Hi16(Mp1) = LN_SELECT) And Not Running And (WFsKnown = 0) Then
      Begin
       { avant une verification : noms des etapes du systeme de fichiers
         de l'unite choisie }
       K := WinSendMsg(HDrvList, LM_QUERYSELECTION, -1, 0);
       If (K >= 0) And (K < DrvN) And (DrvK[K] <> SelKind) Then
       Begin
        SelKind := DrvK[K];
        Refresh;
       End;
      End;
    End;
   End;
  WM_CHAR :
   If Not KeyChar(Mp1, Mp2) Then MainProc := WinDefWindowProc(H, Msg0, Mp1, Mp2) Else MainProc := 1;
  WM_CLOSE :
   Begin
    If Running Then
    Begin
     WAbort := 1;
     WAnswer := 2;
     { le fil s'arrete a la lecture suivante }
     K := 0;
     While ((WState = ST_RUN) Or (WState = ST_ASK)) And (K < 60) do
     Begin
      DosSleep(50);
      Inc(K);
     End;
    End;
    CloseReport;
    Dummy := WinPostMsg(H, WM_QUIT, 0, 0);
   End;
 Else
  MainProc := WinDefWindowProc(H, Msg0, Mp1, Mp2);
 End;
End;

{ Controles de PM de la fenetre (coordonnees de PM : depuis le bas) }
Function Ctl(Cls, Txt : LongInt; Style, X, Y, W, H, Id : LongInt) : LongInt;
Begin
 Ctl := WinCreateWindow(Client, Cls, Txt, WS_VISIBLE Or Style, X, CH - Y - H, W, H, Client, HWND_TOP, Id, 0, 0);
End;

{ Fond gris (PP_BACKGROUNDCOLORINDEX) : comme dans une boite de dialogue }
Procedure GrayBack(H : LongInt);
Var
 C : LongInt;
Begin
 C := CLR_PALEGRAY;
 Dummy := WinSetPresParam(H, 4, 4, LongInt(@C));
End;

Procedure CreateControls;
Begin
 HDrvList := Ctl(WC_LISTBOX, 0, WS_TABSTOP, 12, 22, 276, 122, ID_LIST);
 HStd := Ctl(WC_BUTTON, Z(TL('~Standard', '~Standard')), WS_TABSTOP Or WS_GROUP Or BS_AUTORADIOBUTTON,
             312, 26, 250, 20, ID_STD);
 HThor := Ctl(WC_BUTTON, Z(TL('~Minutieuse', '~Thorough')), BS_AUTORADIOBUTTON, 312, 66, 250, 20, ID_THOR);
 HAuto := Ctl(WC_BUTTON, Z(TL('~Correction automatique', '~Automatically fix errors')),
              WS_TABSTOP Or WS_GROUP Or BS_AUTOCHECKBOX, 312, 108, 260, 20, ID_AUTO);
 GrayBack(HStd);
 GrayBack(HThor);
 GrayBack(HAuto);
 HStart := Ctl(WC_BUTTON, Z(TL('~D'#130'marrer', '~Start')), WS_TABSTOP Or WS_GROUP Or BS_PUSHBUTTON Or BS_DEFAULT,
               12, BtnY, 104, 26, ID_START);
 HReport := Ctl(WC_BUTTON, Z(TL('~Rapport...', '~Report...')), WS_TABSTOP Or BS_PUSHBUTTON, 124, BtnY, 104, 26, ID_REPORT);
 HClose := Ctl(WC_BUTTON, Z(TL('Fermer', 'Close')), WS_TABSTOP Or BS_PUSHBUTTON, 236, BtnY, 104, 26, ID_CLOSE);
 HHelpB := Ctl(WC_BUTTON, Z(TL('Aide', 'Help')), WS_TABSTOP Or BS_PUSHBUTTON, 476, BtnY, 104, 26, ID_HELPB);
End;

{ Valeur d'une variable d'environnement }
Function GetEnvS(N : String) : String;
Var
 P : LongInt;
 S : String;
 Q : PBytes;
Begin
 S := '';
 P := 0;
 If DosScanEnv(Z(N), LongInt(@P)) = 0 Then
  If P <> 0 Then
  Begin
   Q := Pointer(P);
   While (Q^[Length(S)] <> 0) And (Length(S) < 200) do S := S + Chr(Q^[Length(S)]);
  End;
 GetEnvS := S;
End;

Var
 Fl, K, Sw, Sh, Fw, Fh, Cur, Map : LongInt;
 Rc : Array[0..3] of LongInt;
 S, Lang : String;
 ShowUsage : Boolean;

BEGIN
 Lang := GetEnvS('LANGUAGE');
 If (Lang <> '') And (Lang[1] = '"') Then Delete(Lang, 1, 1);
 English := (Length(Lang) >= 2) And (UpCase(Lang[1]) = 'E') And (UpCase(Lang[2]) = 'N');
 Thorough := False; AutoFix := False; AutoGo := False; ShowUsage := False;
 Big := Nil; Big2 := Nil; PermN := 0;
 WState := ST_IDLE; WAbort := 0; WPhase := -1; WFsKnown := 0; MapReady := 0; MapVer := 0;
 Running := False; Asking := False; RptFr := 0; RptN := 0; MenuH := 0;
 For K := 0 to MapN - 1 do BlockState[K] := 255;
 Cur := 3; Map := 0;
 DosQueryCurrentDisk(LongInt(@Cur), LongInt(@Map));
 InitDrive := Cur - 1;
 For K := 1 to ParamCount do
 Begin
  S := ParamStr(K);
  For Fl := 1 to Length(S) do S[Fl] := UpCase(S[Fl]);
  If (S = '/?') Or (S = '-?') Then ShowUsage := True
  Else If S = '/SURFACE' Then Thorough := True
  Else If S = '/AUTOFIX' Then AutoFix := True
  Else If S = '/N' Then AutoGo := True
  Else If (Length(S) = 2) And (S[2] = ':') And (S[1] In ['A'..'Z']) Then InitDrive := Ord(S[1]) - 65;
 End;
 Hab := WinInitialize(0);
 Hmq := WinCreateMsgQueue(Hab, 64);
 Dummy := WinRegisterClass(Hab, Z('ScanDiskMain'), LongInt(@MainProc), 0, 0);
 Dummy := WinRegisterClass(Hab, Z('ScanDiskRpt'), LongInt(@RptProc), 0, 0);
 Fl := FCF_TITLEBAR Or FCF_SYSMENU Or FCF_MINBUTTON Or FCF_DLGBORDER Or FCF_TASKLIST;
 Client := 0;
 Frame := WinCreateStdWindow(HWND_DESKTOP, 0, LongInt(@Fl), Z('ScanDiskMain'), Z2('ScanDisk - OS2-Zero'), 0, 0, 0,
                             LongInt(@Client));
 If Frame = 0 Then Halt(1);
 BuildMenu;
 Rc[0] := 0; Rc[1] := 0; Rc[2] := CW; Rc[3] := CH;
 Dummy := WinCalcFrameRect(Frame, LongInt(@Rc), 0);
 Fw := Rc[2] - Rc[0]; Fh := Rc[3] - Rc[1];
 Sw := WinQuerySysValue(HWND_DESKTOP, SV_CXSCREEN); Sh := WinQuerySysValue(HWND_DESKTOP, SV_CYSCREEN);
 Rc[0] := (Sw - Fw) Div 2; Rc[1] := (Sh - Fh) Div 2;
 If Rc[0] < 0 Then Rc[0] := 0;
 If Rc[1] < 0 Then Rc[1] := Sh - Fh;
 Dummy := WinSetWindowPos(Frame, HWND_TOP, Rc[0], Rc[1], Fw, Fh, SWP_SIZE Or SWP_MOVE Or SWP_ZORDER Or SWP_SHOW Or
                          SWP_ACTIVATE);
 CreateControls;
 FillDrives;
 SetOptions;
 Dummy := WinStartTimer(Hab, Client, 1, 150);
 Dummy := WinSetFocus(HWND_DESKTOP, HDrvList);
 If ShowUsage Then
 Begin
  MClr;
  MAddS(TL('SCANDISK [unit'#130':] [/SURFACE] [/AUTOFIX] [/N]'#10#10, 'SCANDISK [drive:] [/SURFACE] [/AUTOFIX] [/N]'#10#10));
  MAddS(TL('  unit'#130':    unit'#130' choisie au d'#130'marrage'#10, '  drive:    drive chosen at startup'#10));
  MAddS(TL('  /SURFACE  v'#130'rification minutieuse (balayage de surface)'#10, '  /SURFACE  thorough test (surface scan)'#10));
  MAddS(TL('  /AUTOFIX  correction automatique des erreurs'#10, '  /AUTOFIX  automatically fix errors'#10));
  MAddS(TL('  /N        la v'#130'rification commence tout de suite', '  /N        the check starts at once'));
  Dummy := MShow('ScanDisk', MB_OK Or MB_INFORMATION);
 End;
 If AutoGo Then StartCheck;
 While WinGetMsg(Hab, LongInt(@Qmsg), 0, 0, 0) <> 0 Do Dummy := WinDispatchMsg(Hab, LongInt(@Qmsg));
 Dummy := WinDestroyWindow(Frame);
END.
