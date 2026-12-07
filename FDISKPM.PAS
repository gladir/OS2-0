{ @author: Sylvain Maltais (support@gladir.com)
  @created: 2026
  @website(https://www.gladir.com/os2-0)
  @abstract(Target: OS2PC -COS2)
  @description: FDISKPM - partitionnement des disques durs sous
                Presentation Manager (equivalent OS2-Zero du FDISKPM
                d'OS/2) : disques, barre des partitions a l'echelle,
                table des partitions, creation, suppression, partition
                amorcable, type, montage d'une unite.
}

{ Partitionnement des disques - FDISKPM
  ======================================

  Syntaxe : FDISKPM [n] [/?]

    n       numero du disque dur choisi au demarrage (1 = premier)

  FDISKPM est l'outil graphique de partitionnement des disques durs
  d'OS2-Zero, l'equivalent du FDISKPM d'OS/2 Warp : une realisation
  propre, avec l'allure d'OS/2 Warp 3 (menus deroulants Fichier, Disque,
  Partition, Options et Aide avec leurs mnemoniques, boites de dialogue
  grises, cadres graves, boutons de PM). La logique des partitions
  (creation dans le premier emplacement libre de la table, suppression,
  partition active, nouveau MBR, conversion LBA -> CHS, noms des types)
  s'inspire du FDISK de MSDOS-0 (DoCreatePartition, DoDeletePartition,
  DoActivatePartition, DoInitMBR, LBAtoCHS, ParsePartType), adaptee a
  Presentation Manager et au noyau d'OS2-Zero.

  Fenetre (640 x 480, 16 couleurs)
  --------------------------------
  - Disques durs : la liste des disques (IDE, SATA, disques vus par le
    BIOS comme une cle USB) avec leur modele, leur taille et leur bus.
  - Barre du disque : le disque entier a l'echelle ; chaque partition y
    a la couleur de son type (bleu : HPFS ou NTFS, 07h ; vert : FAT32,
    0Bh/0Ch ; cyan fonce : FAT16, 04h/06h/0Eh ; brun : FAT12, 01h ; gris
    fonce : partition etendue, 05h/0Fh, avec ses partitions logiques
    dessinees a l'interieur ; rouge fonce : autre type) ; l'espace libre
    est hachure. La partition choisie est encadree et designee par une
    fleche. Un clic choisit une partition, le bouton 2 ouvre le menu
    contextuel des actions de la partition.
  - Table des partitions : numero de l'entree (1 a 4 ; 5 et plus pour
    les partitions logiques), unite (lettre si la partition est montee),
    etat (Amorcable pour la partition active, Systeme pour la partition
    d'amorcage du systeme en service), type (code hexadecimal et nom),
    debut (secteur), taille en Mo et nom du volume (lu par
    DosQueryFSInfo pour une unite montee, sinon dans le secteur
    d'amorce : BPB de FAT12, FAT16, FAT32 et HPFS). Fleches, Origine,
    Fin et pages pour se deplacer ; double clic : creer (espace libre)
    ou proprietes (partition) ; Inser : creer ; Suppr : supprimer.
  - Boutons Creer, Supprimer, Amorcable, Type, Actualiser et Aide.

  Menus
  -----
  Fichier : Actualiser (F5), Quitter (F3).
  Disque : choix du disque, Initialiser la table (nouveau MBR : code
  d'amorce d'OS2-Zero, KERNEL/HDBOOT.ASM, et table vide), Proprietes
  du disque.
  Partition : Creer une partition, Supprimer la partition, Rendre
  amorcable (active), Changer le type, Monter / attribuer une lettre,
  Demonter, Formater (lance l'application Formatage, FORMATER.EXE),
  Proprietes.
  Options : Appliquer chaque changement aussitot (coche par defaut :
  chaque changement est confirme puis ecrit sur le disque ; sinon les
  changements s'accumulent en memoire, la table affichee porte une
  etoile, et Enregistrer les modifications les ecrit en une fois),
  Enregistrer les modifications, Annuler les modifications.
  Aide : Sommaire (F1), Informations sur le produit.

  Table des partitions (MBR)
  --------------------------
  Seules les 4 entrees principales du secteur 0 (MBR) sont modifiees.
  Les partitions logiques d'une partition etendue (chaine des EBR) sont
  lues et affichees, sans modification ; on peut les monter. Une
  nouvelle partition est primaire, creee dans le premier emplacement
  libre de la table et dans l'espace libre choisi, alignee sur 1 Mo
  (2048 secteurs) ; ses champs CHS sont calcules par LbaToChs (255
  tetes, 63 secteurs par piste ; FEh FFh FFh au-dela de 1024 cylindres),
  la signature 55AAh est ecrite. Les 32 premiers secteurs de la nouvelle
  partition sont mis a zero : un ancien systeme de fichiers n'y est plus
  reconnu. La partition creee se formate ensuite avec l'application
  Formatage (dossier Systeme OS2-Zero) ou la commande FORMAT. Le code
  d'amorce du MBR est garde ; il n'est ecrit (celui d'OS2-Zero) que pour
  un disque sans table ou par Initialiser la table.

  Noyau (KrnDiskCtl, exporte par DOSCALLS.DLL)
  --------------------------------------------
  0 nombre de disques, 1 description d'un disque, 2 et 3 lecture et
  ecriture de secteurs, 4 lettre de la partition qui commence a un
  secteur, 6 demontage, 8 ecriture des tampons de tous les volumes,
  10 demarrage (disque dur ou non, debut de la partition d'amorcage),
  17 pilote d'une unite montee, 21 montage sur une lettre choisie.

  Securite
  --------
  - Toute ecriture du MBR est precedee d'une confirmation (en mode
    differe : a l'enregistrement) ; la suppression d'une partition
    rappelle que ses donnees seront perdues.
  - Si le systeme a demarre d'un disque dur (KrnDiskCtl 10), sa
    partition d'amorcage (C:) ne peut etre ni supprimee, ni modifiee ;
    la partition active de ce disque ne change pas et sa table ne peut
    pas etre reinitialisee.
  - Avant de supprimer ou de deplacer une partition montee, les tampons
    sont ecrits (KrnDiskCtl 8) puis l'unite est demontee (KrnDiskCtl 6).
  - Un changement de type ne touche pas aux donnees ; les types de
    partition etendue (05h, 0Fh, 85h) ne sont pas proposes.

  Fonctionnement
  --------------
  Tout est fait dans le fil de la fenetre : la lecture d'une table et
  l'ecriture d'un secteur sont des operations courtes. Les boites de
  dialogue sont des fenetres a cadre de dialogue, modales (la fenetre
  principale est desactivee et une boucle de messages tourne jusqu'a la
  fermeture de la boite).
}

Program FdiskPm;

{$R-,S-,I-}

Const
  MaxDsk = 8;
  MaxRow = 40;
  MaxLog = 16;
  { genres de lignes de la table }
  RK_PRI  = 0;     { partition principale (ou volume sans table) }
  RK_EXT  = 1;     { partition etendue }
  RK_LOG  = 2;     { partition logique (affichage, montage) }
  RK_FREE = 3;     { espace libre }
  VisRows = 8;
  AlignSec = 2048; { 1 Mo }

Type
  PLong = ^LongInt;
  PByte = ^Byte;
  TBA = Array[0..65535] Of Byte;
  PBytes = ^TBA;
  TRow = Record
    Kind, Slot, Num, Start, Count, PType, Flag, Letter : LongInt;
    Fs   : String[8];
    Lbl  : String[32];
    Prot, Orig, Changed : Boolean;
  End;

Function KDisk(Op, P1, P2 : LongInt) : LongInt; External 'DOSCALLS' Name 'KrnDiskCtl';
Function DosQuerySysInfo(I0, I1, PBuf, Cb : LongInt) : LongInt; External 'DOSCALLS';
Function DosQueryFSInfo(Disk, Level, PBuf, Cb : LongInt) : LongInt; External 'DOSCALLS';
Function DosQueryCurrentDisk(PDisk, PLogical : LongInt) : LongInt; External 'DOSCALLS';
Function DosExecPgm(PObj, CbObj, Flags, PArg, PEnv, PRes, PName : LongInt) : LongInt; External 'DOSCALLS';

Const
  { code d'amorce du MBR d'OS2-Zero (KERNEL/HDBOOT.ASM, comme INSTALL) :
    cherche la partition active et charge la zone d'amorcage d'OS2-Zero }
  MbrCode : Array[0..445] Of Byte = (
    $FA, $31, $C0, $8E, $D8, $8E, $C0, $8E, $D0, $BC, $00, $7C, $FB, $FC, $88, $16, $93, $7D, $BE, $31,
    $7D, $E8, $04, $01, $BE, $BE, $7D, $B9, $04, $00, $F6, $04, $80, $75, $0B, $83, $C6, $10, $E2, $F6,
    $BE, $39, $7D, $E9, $FD, $00, $66, $8B, $44, $08, $66, $A3, $38, $05, $66, $8B, $44, $0C, $66, $A3,
    $3C, $05, $B4, $41, $BB, $AA, $55, $8A, $16, $93, $7D, $CD, $13, $72, $06, $81, $FB, $55, $AA, $74,
    $06, $BE, $51, $7D, $E9, $D4, $00, $C7, $06, $96, $7D, $01, $00, $C7, $06, $98, $7D, $00, $00, $C7,
    $06, $9A, $7D, $00, $10, $66, $C7, $06, $9C, $7D, $01, $00, $00, $00, $E8, $94, $00, $1E, $B8, $00,
    $10, $8E, $D8, $66, $81, $3E, $00, $00, $4F, $53, $32, $30, $75, $7D, $66, $81, $3E, $04, $00, $42,
    $4F, $4F, $54, $75, $72, $66, $A1, $20, $00, $66, $8B, $1E, $24, $00, $1F, $66, $A3, $0C, $05, $66,
    $89, $1E, $10, $05, $66, $A3, $9C, $7D, $66, $81, $C3, $FF, $01, $00, $00, $66, $C1, $EB, $09, $66,
    $83, $FB, $7F, $76, $03, $BB, $7F, $00, $89, $1E, $96, $7D, $C7, $06, $98, $7D, $00, $00, $C7, $06,
    $9A, $7D, $00, $20, $E8, $3A, $00, $C7, $06, $00, $05, $4F, $42, $A0, $93, $7D, $A2, $02, $05, $C6,
    $06, $03, $05, $00, $66, $C7, $06, $04, $05, $01, $00, $00, $00, $66, $C7, $06, $08, $05, $00, $02,
    $00, $00, $C7, $06, $34, $05, $48, $44, $8A, $16, $93, $7D, $30, $F6, $EA, $00, $00, $00, $20, $1F,
    $BE, $69, $7D, $EB, $22, $BE, $94, $7D, $8A, $16, $93, $7D, $B4, $42, $CD, $13, $72, $01, $C3, $BE,
    $81, $7D, $EB, $0F, $AC, $08, $C0, $74, $09, $B4, $0E, $BB, $07, $00, $CD, $10, $EB, $F2, $C3, $E8,
    $EE, $FF, $F4, $EB, $FD, $4F, $53, $2F, $32, $2D, $30, $20, $00, $50, $61, $73, $20, $64, $65, $20,
    $70, $61, $72, $74, $69, $74, $69, $6F, $6E, $20, $61, $63, $74, $69, $76, $65, $00, $49, $4E, $54,
    $20, $31, $33, $68, $20, $65, $74, $65, $6E, $64, $75, $65, $20, $61, $62, $73, $65, $6E, $74, $65,
    $00, $5A, $6F, $6E, $65, $20, $64, $27, $61, $6D, $6F, $72, $63, $61, $67, $65, $20, $61, $62, $73,
    $65, $6E, $74, $65, $00, $45, $72, $72, $65, $75, $72, $20, $64, $65, $20, $6C, $65, $63, $74, $75,
    $72, $65, $00, $00, $10, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00,
    $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00,
    $00, $00, $00, $00, $00, $00);

  { types proposes par Changer le type (sans les partitions etendues) }
  NTypes = 21;
  TypeList : Array[0..NTypes - 1] Of Byte = (
    $07, $0C, $0B, $06, $0E, $04, $01, $0A, $11, $14, $16, $17, $1B, $1C, $35, $82, $83, $A5, $A6, $EE, $EF);

Var
  { disques }
  NDsk : LongInt;
  DkNum, DkSecs, DkBase : Array[0..MaxDsk - 1] Of LongInt;
  DkModel : Array[0..MaxDsk - 1] Of String[40];
  Cur : LongInt;                      { disque affiche (indice dans DkNum) }
  { secteur 0 du disque et table en memoire }
  Mbr : Array[0..511] Of Byte;
  SecBuf : Array[0..511] Of Byte;
  ZeroBuf : Array[0..4095] Of Byte;
  EFlag, EType, EStart, ECount : Array[0..3] Of LongInt;   { table modifiee }
  OFlag, OType, OStart, OCount : Array[0..3] Of LongInt;   { table lue sur le disque }
  ENew : Array[0..3] Of Boolean;                           { entree creee (a effacer) }
  NoTable, Bare, OBare, WantCode : Boolean;
  BareFs : String[8];
  BareLetter : LongInt;
  { partitions logiques lues (chaine des EBR) }
  NOLog : LongInt;
  OLStart, OLCount, OLType : Array[0..MaxLog - 1] Of LongInt;
  { lignes de la table et de la barre }
  Rows : Array[0..MaxRow - 1] Of TRow;
  NRow, SelRow, TopRow : LongInt;
  Pending, Immediate : Boolean;
  { demarrage }
  HdBootF : Boolean;
  BootLba, BootDisk : LongInt;
  DkPar : Array[0..3] Of LongInt;
  Dummy : LongInt;

{ ==================================================================== }
{ Utilitaires                                                          }
{ ==================================================================== }

Function RdL(A : LongInt) : LongInt;
Var P : PLong;
Begin
  P := Pointer(A);
  RdL := P^;
End;

Procedure WrL(A, V : LongInt);
Var P : PLong;
Begin
  P := Pointer(A);
  P^ := V;
End;

Procedure WrB(A, V : LongInt);
Var P : PByte;
Begin
  P := Pointer(A);
  P^ := V And $FF;
End;

Function IStr(V : LongInt) : String;
Var S : String;
Begin
  Str(V, S);
  IStr := S;
End;

Function Hex2(V : LongInt) : String;
Const Hx : String[16] = '0123456789ABCDEF';
Begin
  Hex2 := Hx[((V Shr 4) And 15) + 1] + Hx[(V And 15) + 1];
End;

Function Hex8(V : LongInt) : String;
Begin
  Hex8 := Hex2(V Shr 24) + Hex2(V Shr 16) + Hex2(V Shr 8) + Hex2(V);
End;

Function Pad(S : String; N : LongInt) : String;
Begin
  While Length(S) < N Do S := S + ' ';
  Pad := S;
End;

Function PadL(S : String; N : LongInt) : String;
Begin
  While Length(S) < N Do S := ' ' + S;
  PadL := S;
End;

Function Trim(S : String) : String;
Begin
  While (Length(S) > 0) And ((S[Length(S)] = ' ') Or (S[Length(S)] = #0)) Do Delete(S, Length(S), 1);
  While (Length(S) > 0) And (S[1] = ' ') Do Delete(S, 1, 1);
  Trim := S;
End;

Function Shorten(S : String; Max : LongInt) : String;
Begin
  If Length(S) > Max Then S := Copy(S, 1, Max - 3) + '...';
  Shorten := S;
End;

Function UpStr(S : String) : String;
Var I : LongInt;
Begin
  For I := 1 To Length(S) Do S[I] := UpCase(S[I]);
  UpStr := S;
End;

{ Nombre decimal (-1 si invalide) }
Function ParseDec(S : String) : LongInt;
Var I, V : LongInt;
Begin
  S := Trim(S);
  ParseDec := -1;
  If (S = '') Or (Length(S) > 9) Then Exit;
  V := 0;
  For I := 1 To Length(S) Do
  Begin
    If (S[I] < '0') Or (S[I] > '9') Then Exit;
    V := V * 10 + Ord(S[I]) - 48;
  End;
  ParseDec := V;
End;

{ Nombre hexadecimal, avec ou sans h, $ ou 0x (-1 si invalide) }
Function ParseHex(S : String) : LongInt;
Var I, V, C : LongInt;
Begin
  S := UpStr(Trim(S));
  ParseHex := -1;
  If (Length(S) > 0) And (S[1] = '$') Then Delete(S, 1, 1);
  If Copy(S, 1, 2) = '0X' Then Delete(S, 1, 2);
  If (Length(S) > 0) And (S[Length(S)] = 'H') Then Delete(S, Length(S), 1);
  If (S = '') Or (Length(S) > 4) Then Exit;
  V := 0;
  For I := 1 To Length(S) Do
  Begin
    C := Ord(S[I]);
    If (C >= 48) And (C <= 57) Then C := C - 48
    Else If (C >= 65) And (C <= 70) Then C := C - 55
    Else Exit;
    V := V * 16 + C;
  End;
  ParseHex := V;
End;

{ Taille en Mo (Ko sous 1 Mo, Go au-dela de 10 Go) }
Function MoText(Secs : LongInt) : String;
Var M : LongInt;
Begin
  M := Secs Div 2048;
  If Secs < 2048 Then MoText := IStr(Secs Div 2) + ' Ko'
  Else MoText := IStr(M) + ' Mo';
End;

Function SizeText(Secs : LongInt) : String;
Var M : LongInt;
Begin
  M := Secs Div 2048;
  If M >= 10240 Then SizeText := IStr(M Div 1024) + ',' + IStr((M Mod 1024) * 10 Div 1024) + ' Go'
  Else SizeText := MoText(Secs);
End;

Function MsCount : LongInt;
Var T : LongInt;
Begin
  T := 0;
  DosQuerySysInfo(14, 14, LongInt(@T), 4);
  MsCount := T;
End;

Function IsExtType(T : LongInt) : Boolean;
Begin
  IsExtType := (T = $05) Or (T = $0F) Or (T = $85);
End;

{ Nom d'un type de partition (inspire de la liste du FDISK de MSDOS-0) }
Function TypeName(T : LongInt; Const Fs : String) : String;
Begin
  Case T Of
    $00 : TypeName := 'Vide';
    $01 : TypeName := 'FAT12';
    $04 : TypeName := 'FAT16 (<32 Mo)';
    $05 : TypeName := 'Etendue';
    $06 : TypeName := 'FAT16';
    $07 : If (Fs = 'HPFS') Or (Fs = 'NTFS') Then TypeName := Fs Else TypeName := 'HPFS/NTFS';
    $0A : TypeName := 'Boot Manager';
    $0B : TypeName := 'FAT32';
    $0C : TypeName := 'FAT32 (LBA)';
    $0E : TypeName := 'FAT16 (LBA)';
    $0F : TypeName := 'Etendue (LBA)';
    $11 : TypeName := 'FAT12 cach'#130'e';
    $14, $16 : TypeName := 'FAT16 cach'#130'e';
    $17 : TypeName := 'IFS cach'#130'e';
    $1B, $1C : TypeName := 'FAT32 cach'#130'e';
    $35 : TypeName := 'JFS';
    $82 : TypeName := 'Linux swap';
    $83 : TypeName := 'Linux';
    $85 : TypeName := 'Etendue Linux';
    $A5 : TypeName := 'FreeBSD';
    $A6 : TypeName := 'OpenBSD';
    $EE : TypeName := 'GPT';
    $EF : TypeName := 'EFI';
  Else
    TypeName := 'Inconnu';
  End;
End;

Function TypeText(T : LongInt; Const Fs : String) : String;
Begin
  TypeText := Hex2(T) + 'h ' + TypeName(T, Fs);
End;

Function ErrText(R : LongInt) : String;
Begin
  Case R Of
    5 : ErrText := 'acc'#138's refus'#130;
    8 : ErrText := 'aucune lettre ou m'#130'moire disponible';
    15 : ErrText := 'disque ou unit'#130' invalide';
    27 : ErrText := 'secteur hors du disque';
    29 : ErrText := 'erreur d'''#130'criture';
    30 : ErrText := 'erreur de lecture';
    31 : ErrText := 'aucun pilote de syst'#138'me de fichiers ne reconna'#140't la partition (non format'#130'e ?)';
    87 : ErrText := 'param'#138'tre invalide';
  Else
    ErrText := 'erreur ' + IStr(R);
  End;
End;

{ ==================================================================== }
{ Disques (KrnDiskCtl du noyau)                                        }
{ ==================================================================== }

Function DiskRW(D, Lba, N, Addr : LongInt; Wr : Boolean) : LongInt;
Begin
  DkPar[0] := Lba; DkPar[1] := N; DkPar[2] := Addr;
  If Wr Then DiskRW := KDisk(3, D, LongInt(@DkPar)) Else DiskRW := KDisk(2, D, LongInt(@DkPar));
End;

{ Genre du disque d'apres ses ports (KrnDiskCtl 1) }
Function BusName(Base : LongInt) : String;
Begin
  If Base >= $20000 Then BusName := 'BIOS'
  Else If Base >= $10000 Then BusName := 'SATA'
  Else BusName := 'IDE';
End;

Procedure ScanDisks;
Var Inf : Array[0..15] Of LongInt; P : PBytes; N, D, I : LongInt; M : String;
Begin
  NDsk := 0;
  N := KDisk(0, 0, 0);
  For D := 0 To N - 1 Do
    If NDsk < MaxDsk Then
    Begin
      FillChar(Inf, SizeOf(Inf), 0);
      If (KDisk(1, D, LongInt(@Inf)) = 1) And (Inf[0] > 0) Then
      Begin
        DkNum[NDsk] := D;
        DkSecs[NDsk] := Inf[0];
        DkBase[NDsk] := Inf[1];
        P := @Inf;
        M := '';
        I := 12;
        While (I < 52) And (P^[I] <> 0) Do
        Begin
          M := M + Chr(P^[I]);
          Inc(I);
        End;
        M := Trim(M);
        If M = '' Then M := 'Disque';
        DkModel[NDsk] := Copy(M, 1, 40);
        Inc(NDsk);
      End;
    End;
  { partition d'amorcage du systeme en service }
  BootLba := -1;
  BootDisk := -1;
  HdBootF := KDisk(10, 0, LongInt(@BootLba)) = 1;
  If HdBootF Then
  Begin
    For I := 0 To NDsk - 1 Do
      If KDisk(4, DkNum[I], BootLba) = 2 Then BootDisk := DkNum[I];
    If (BootDisk < 0) And (NDsk > 0) Then BootDisk := DkNum[0];
  End;
End;

{ Systeme de fichiers d'apres le secteur d'amorce (comme FORMATER) }
Function ProbeFs(D, St : LongInt) : String;
Var S : String; I : LongInt;
Begin
  ProbeFs := '';
  If DiskRW(D, St, 1, LongInt(@SecBuf), False) <> 0 Then Exit;
  If (SecBuf[510] <> $55) Or (SecBuf[511] <> $AA) Then Exit;
  S := '';
  For I := 3 To 6 Do S := S + Chr(SecBuf[I]);
  If S = 'NTFS' Then
  Begin
    ProbeFs := 'NTFS';
    Exit;
  End;
  S := '';
  For I := 54 To 57 Do S := S + Chr(SecBuf[I]);
  If S = 'HPFS' Then
  Begin
    ProbeFs := 'HPFS';
    Exit;
  End;
  If S = 'FAT1' Then
  Begin
    If SecBuf[58] = Ord('6') Then ProbeFs := 'FAT16' Else ProbeFs := 'FAT12';
    Exit;
  End;
  S := '';
  For I := 82 To 86 Do S := S + Chr(SecBuf[I]);
  If S = 'FAT32' Then ProbeFs := 'FAT32';
End;

{ Nom de volume du BPB (secteur d'amorce deja dans SecBuf par ProbeFs) :
  FAT12, FAT16 et HPFS en 43 (signature 28h/29h en 38), FAT32 en 71 }
Function BpbLabel(Const Fs : String) : String;
Var S : String; I, O : LongInt;
Begin
  BpbLabel := '';
  O := 0;
  If Fs = 'FAT32' Then
  Begin
    If SecBuf[66] = $29 Then O := 71;
  End
  Else If (Fs = 'FAT12') Or (Fs = 'FAT16') Or (Fs = 'HPFS') Then
  Begin
    If (SecBuf[38] = $29) Or (SecBuf[38] = $28) Then O := 43;
  End;
  If O = 0 Then Exit;
  S := '';
  For I := O To O + 10 Do
    If (SecBuf[I] >= 32) And (SecBuf[I] < 127) Then S := S + Chr(SecBuf[I]);
  S := Trim(S);
  If S = 'NO NAME' Then S := '';
  BpbLabel := S;
End;

{ Pilote (FSD) de l'unite montee L (KrnDiskCtl 17) }
Function LetterFs(L : LongInt) : String;
Var Info : Array[0..11] Of LongInt; S : String; I : LongInt; P : PBytes;
Begin
  LetterFs := '';
  If L < 2 Then Exit;
  FillChar(Info, SizeOf(Info), 0);
  If KDisk(17, L, LongInt(@Info)) <> 0 Then Exit;
  P := @Info;
  S := '';
  I := 16;
  While (I < 32) And (P^[I] <> 0) Do
  Begin
    S := S + Chr(P^[I]);
    Inc(I);
  End;
  LetterFs := Copy(S, 1, 8);
End;

{ Nom du volume de l'unite L (DosQueryFSInfo, niveau 2) }
Function LabelOf(L : LongInt) : String;
Var Buf : Array[0..63] Of Byte; S : String; K : LongInt;
Begin
  LabelOf := '';
  If L < 0 Then Exit;
  FillChar(Buf, SizeOf(Buf), 0);
  If DosQueryFSInfo(L + 1, 2, LongInt(@Buf), SizeOf(Buf)) <> 0 Then Exit;
  S := '';
  For K := 1 To Buf[4] Do
    If K <= 32 Then S := S + Chr(Buf[4 + K]);
  LabelOf := Trim(S);
End;

{ Table de partitions plausible (sinon : disque sans table) }
Function MbrValid(Secs : LongInt) : Boolean;
Var I, E, T, S, C : LongInt;
Begin
  MbrValid := False;
  If (Mbr[510] <> $55) Or (Mbr[511] <> $AA) Then Exit;
  For I := 0 To 3 Do
  Begin
    E := 446 + I * 16;
    T := Mbr[E + 4];
    If (Mbr[E] <> 0) And (Mbr[E] <> $80) Then Exit;
    If T <> 0 Then
    Begin
      S := RdL(LongInt(@Mbr) + E + 8);
      C := RdL(LongInt(@Mbr) + E + 12);
      If T = $EE Then
      Begin
        If S < 1 Then Exit;
      End
      Else If (S < 1) Or (C <= 0) Or (S >= Secs) Or (C > Secs - S) Then Exit;
    End;
  End;
  MbrValid := True;
End;

{ Partitions logiques : chaine des EBR de la partition etendue }
Procedure ReadLogicals(D, XStart, XCount : LongInt);
Var Ebr, K, T, S, C, T2, S2 : LongInt;
Begin
  Ebr := XStart;
  K := 0;
  While (K < MaxLog) And (Ebr > 0) And (NOLog < MaxLog) Do
  Begin
    If DiskRW(D, Ebr, 1, LongInt(@SecBuf), False) <> 0 Then Exit;
    If (SecBuf[510] <> $55) Or (SecBuf[511] <> $AA) Then Exit;
    T := SecBuf[446 + 4];
    S := RdL(LongInt(@SecBuf) + 446 + 8);
    C := RdL(LongInt(@SecBuf) + 446 + 12);
    T2 := SecBuf[462 + 4];
    S2 := RdL(LongInt(@SecBuf) + 462 + 8);
    If (T <> 0) And (S > 0) And (C > 0) And (Ebr + S + C <= XStart + XCount) Then
    Begin
      OLStart[NOLog] := Ebr + S;
      OLCount[NOLog] := C;
      OLType[NOLog] := T;
      Inc(NOLog);
    End;
    If IsExtType(T2) And (S2 > 0) And (XStart + S2 > Ebr) And (XStart + S2 < XStart + XCount) Then Ebr := XStart + S2
    Else Ebr := 0;
    Inc(K);
  End;
End;

{ Lire la table du disque Cur (secteur 0) }
Procedure ReadDisk;
Var D, I, E, Secs : LongInt; F : String;
Begin
  NoTable := False; Bare := False; WantCode := False; Pending := False;
  BareFs := ''; BareLetter := -1;
  NOLog := 0;
  For I := 0 To 3 Do
  Begin
    EFlag[I] := 0; EType[I] := 0; EStart[I] := 0; ECount[I] := 0; ENew[I] := False;
  End;
  FillChar(Mbr, 512, 0);
  If (Cur >= 0) And (Cur < NDsk) Then
  Begin
    D := DkNum[Cur];
    Secs := DkSecs[Cur];
    If DiskRW(D, 0, 1, LongInt(@Mbr), False) <> 0 Then
    Begin
      FillChar(Mbr, 512, 0);
      NoTable := True;
    End
    Else
    Begin
      { volume sur tout le disque, sans table (cle USB "superdisquette") }
      BareLetter := KDisk(4, D, 0);
      If BareLetter >= 0 Then
      Begin
        Bare := True;
        BareFs := LetterFs(BareLetter);
      End
      Else
      Begin
        F := ProbeFs(D, 0);
        If F <> '' Then
        Begin
          Bare := True;
          BareFs := F;
        End
        Else If Not MbrValid(Secs) Then NoTable := True
        Else
          For I := 0 To 3 Do
          Begin
            E := 446 + I * 16;
            If Mbr[E + 4] <> 0 Then
            Begin
              EFlag[I] := Mbr[E];
              EType[I] := Mbr[E + 4];
              EStart[I] := RdL(LongInt(@Mbr) + E + 8);
              ECount[I] := RdL(LongInt(@Mbr) + E + 12);
              If EType[I] = $EE Then
                If (ECount[I] <= 0) Or (ECount[I] > Secs - EStart[I]) Then ECount[I] := Secs - EStart[I];
            End;
          End;
      End;
    End;
    For I := 0 To 3 Do
      If IsExtType(EType[I]) Then ReadLogicals(D, EStart[I], ECount[I]);
  End;
  OBare := Bare;
  For I := 0 To 3 Do
  Begin
    OFlag[I] := EFlag[I]; OType[I] := EType[I]; OStart[I] := EStart[I]; OCount[I] := ECount[I];
  End;
End;

{ L'entree I a-t-elle sa place d'origine sur le disque (donnees lisibles) ? }
Function SlotOrig(I : LongInt) : Boolean;
Begin
  SlotOrig := (EType[I] <> 0) And (Not ENew[I]) And (OType[I] <> 0) And (EStart[I] = OStart[I]) And
              (ECount[I] = OCount[I]);
End;

Function SlotChanged(I : LongInt) : Boolean;
Begin
  SlotChanged := (EType[I] <> OType[I]) Or (EFlag[I] <> OFlag[I]) Or (EStart[I] <> OStart[I]) Or
                 (ECount[I] <> OCount[I]) Or ENew[I];
End;

Function Align(P : LongInt) : LongInt;
Begin
  If P < AlignSec Then Align := AlignSec Else Align := ((P + AlignSec - 1) Div AlignSec) * AlignSec;
End;

{ Infos d'une partition presente sur le disque : lettre, systeme, nom }
Procedure FillInfo(Var R : TRow);
Var D : LongInt;
Begin
  D := DkNum[Cur];
  R.Letter := -1; R.Fs := ''; R.Lbl := '';
  If (R.Kind = RK_FREE) Or (R.Kind = RK_EXT) Or Not R.Orig Then Exit;
  R.Letter := KDisk(4, D, R.Start);
  R.Fs := ProbeFs(D, R.Start);
  If R.Fs <> '' Then R.Lbl := BpbLabel(R.Fs);
  If R.Letter >= 0 Then
  Begin
    If R.Fs = '' Then R.Fs := LetterFs(R.Letter);
    If LabelOf(R.Letter) <> '' Then R.Lbl := LabelOf(R.Letter);
  End;
End;

Procedure AddRow(Kind, Slot, Num, Start, Count, PType, Flag : LongInt; Orig, Chg : Boolean);
Begin
  If NRow >= MaxRow Then Exit;
  Rows[NRow].Kind := Kind; Rows[NRow].Slot := Slot; Rows[NRow].Num := Num;
  Rows[NRow].Start := Start; Rows[NRow].Count := Count; Rows[NRow].PType := PType; Rows[NRow].Flag := Flag;
  Rows[NRow].Orig := Orig; Rows[NRow].Changed := Chg;
  Rows[NRow].Prot := False;
  FillInfo(Rows[NRow]);
  If HdBootF And (Kind <> RK_FREE) Then
    Rows[NRow].Prot := (Rows[NRow].Letter = 2) Or
                       ((DkNum[Cur] = BootDisk) And (Kind <> RK_EXT) And (Start = BootLba));
  Inc(NRow);
End;

{ Lignes : partitions dans l'ordre du disque, logiques sous leur
  partition etendue, espaces libres d'au moins 1 Mo }
Procedure BuildRows;
Var Ord4 : Array[0..3] Of LongInt; N, K, J, T, I, Pos0, Nx, X0, Secs : LongInt;
Begin
  NRow := 0;
  If (Cur < 0) Or (Cur >= NDsk) Then Exit;
  Secs := DkSecs[Cur];
  If Bare Then
  Begin
    AddRow(RK_PRI, -1, 1, 0, Secs, 0, 0, True, False);
    If BareFs <> '' Then Rows[0].Fs := BareFs;
    Exit;
  End;
  N := 0;
  For K := 0 To 3 Do
    If EType[K] <> 0 Then
    Begin
      Ord4[N] := K;
      Inc(N);
    End;
  For K := 1 To N - 1 Do
  Begin
    T := Ord4[K]; J := K - 1;
    While (J >= 0) And (EStart[Ord4[J]] > EStart[T]) Do
    Begin
      Ord4[J + 1] := Ord4[J];
      Dec(J);
    End;
    Ord4[J + 1] := T;
  End;
  Pos0 := 1;
  For K := 0 To N Do
  Begin
    If K < N Then Nx := EStart[Ord4[K]] Else Nx := Secs;
    If (Nx > Pos0) And (Nx - Align(Pos0) >= AlignSec) Then AddRow(RK_FREE, -1, 0, Pos0, Nx - Pos0, 0, 0, False, False);
    If K < N Then
    Begin
      I := Ord4[K];
      If IsExtType(EType[I]) Then
      Begin
        AddRow(RK_EXT, I, I + 1, EStart[I], ECount[I], EType[I], EFlag[I], SlotOrig(I), Pending And SlotChanged(I));
        X0 := NRow - 1;
        If SlotOrig(I) Then
          For J := 0 To NOLog - 1 Do
            If (OLStart[J] >= EStart[I]) And (OLStart[J] < EStart[I] + ECount[I]) Then
            Begin
              AddRow(RK_LOG, J, 5 + J, OLStart[J], OLCount[J], OLType[J], 0, True, False);
              If Rows[NRow - 1].Prot Then Rows[X0].Prot := True;
            End;
        If HdBootF And (DkNum[Cur] = BootDisk) And (BootLba >= EStart[I]) And (BootLba < EStart[I] + ECount[I]) Then
          Rows[X0].Prot := True;
      End
      Else AddRow(RK_PRI, I, I + 1, EStart[I], ECount[I], EType[I], EFlag[I], SlotOrig(I), Pending And SlotChanged(I));
      If EStart[I] + ECount[I] > Pos0 Then Pos0 := EStart[I] + ECount[I];
    End;
  End;
End;

{ Le disque affiche porte-t-il le systeme en service ? }
Function BootDiskShown : Boolean;
Var I : LongInt;
Begin
  BootDiskShown := False;
  If (Cur < 0) Or (Cur >= NDsk) Or Not HdBootF Then Exit;
  If DkNum[Cur] = BootDisk Then BootDiskShown := True;
  For I := 0 To NRow - 1 Do
    If Rows[I].Prot Then BootDiskShown := True;
End;

Function FreeSlot : LongInt;
Var I, R : LongInt;
Begin
  R := -1;
  For I := 3 DownTo 0 Do
    If EType[I] = 0 Then R := I;
  FreeSlot := R;
End;

{ CHS d'un secteur pour la table (255 tetes, 63 secteurs par piste ;
  FEh FFh FFh au-dela de 1024 cylindres) - LBAtoCHS du FDISK de MSDOS-0 }
Procedure LbaToChs(A, Lba : LongInt);
Var C, H, S : LongInt;
Begin
  C := Lba Div (255 * 63);
  If (C > 1023) Or (Lba < 0) Then
  Begin
    WrB(A, $FE); WrB(A + 1, $FF); WrB(A + 2, $FF);
    Exit;
  End;
  H := (Lba Div 63) Mod 255;
  S := (Lba Mod 63) + 1;
  WrB(A, H);
  WrB(A + 1, S Or ((C Shr 2) And $C0));
  WrB(A + 2, C And $FF);
End;

{ Ecrire la table en memoire sur le disque : demontage des partitions
  deplacees ou supprimees, MBR, effacement du debut des nouvelles
  partitions ; rend 0 ou un code d'erreur }
Function SaveTable : LongInt;
Var D, I, J, K, E, L, R, A : LongInt; Keep : Boolean;
Begin
  SaveTable := 15;
  If (Cur < 0) Or (Cur >= NDsk) Then Exit;
  D := DkNum[Cur];
  { tampons des pilotes ecrits, puis demontage de ce qui disparait }
  Dummy := KDisk(8, 0, 0);
  If OBare And Not Bare Then
  Begin
    L := KDisk(4, D, 0);
    If L >= 0 Then Dummy := KDisk(6, D, 0);
  End;
  For I := 0 To 3 Do
    If OType[I] <> 0 Then
    Begin
      Keep := SlotOrig(I);
      If Not Keep Then
      Begin
        If IsExtType(OType[I]) Then
        Begin
          For J := 0 To NOLog - 1 Do
            If (OLStart[J] >= OStart[I]) And (OLStart[J] < OStart[I] + OCount[I]) Then
              If KDisk(4, D, OLStart[J]) >= 0 Then Dummy := KDisk(6, D, OLStart[J]);
        End
        Else If KDisk(4, D, OStart[I]) >= 0 Then Dummy := KDisk(6, D, OStart[I]);
      End;
    End;
  { secteur 0 : code d'amorce garde (celui d'OS2-Zero s'il n'y en a pas) }
  A := LongInt(@Mbr);
  If OBare Then FillChar(Mbr, 512, 0);
  K := 0;
  For I := 0 To 439 Do
    If Mbr[I] <> 0 Then K := 1;
  If WantCode Or (K = 0) Then
  Begin
    For I := 0 To 439 Do Mbr[I] := MbrCode[I];  { signature du disque gardee }
    If RdL(A + 440) = 0 Then WrL(A + 440, MsCount Xor $4F53325A Xor (DkSecs[Cur] Shl 3));
  End;
  For I := 0 To 3 Do
  Begin
    E := 446 + I * 16;
    FillChar(Mbr[E], 16, 0);
    If EType[I] <> 0 Then
    Begin
      Mbr[E] := EFlag[I] And $80;
      LbaToChs(A + E + 1, EStart[I]);
      Mbr[E + 4] := EType[I];
      LbaToChs(A + E + 5, EStart[I] + ECount[I] - 1);
      WrL(A + E + 8, EStart[I]);
      WrL(A + E + 12, ECount[I]);
    End;
  End;
  Mbr[510] := $55; Mbr[511] := $AA;
  R := DiskRW(D, 0, 1, A, True);
  If R = 0 Then
  Begin
    { nouvelles partitions : 32 premiers secteurs a zero (un ancien
      systeme de fichiers n'y est plus reconnu) }
    FillChar(ZeroBuf, SizeOf(ZeroBuf), 0);
    For I := 0 To 3 Do
      If ENew[I] And (EType[I] <> 0) And Not IsExtType(EType[I]) Then
        For K := 0 To 3 Do
          If (K + 1) * 8 <= ECount[I] Then Dummy := DiskRW(D, EStart[I] + K * 8, 8, LongInt(@ZeroBuf), True);
  End;
  SaveTable := R;
End;

{ ==================================================================== }
{ Presentation Manager                                                 }
{ ==================================================================== }

Const
  WM_COMMAND = $0020; WM_PAINT = $0023; WM_CLOSE = $0029; WM_QUIT = $002A; WM_CONTROL = $0030;
  WM_BUTTON1DOWN = $0071; WM_BUTTON1DBLCLK = $0073; WM_BUTTON2DOWN = $0074; WM_CHAR = $007A;
  FCF_TITLEBAR = 1; FCF_SYSMENU = 2; FCF_MINBUTTON = $10; FCF_DLGBORDER = $100; FCF_TASKLIST = $800;
  HWND_DESKTOP = 1; HWND_TOP = 3;
  SWP_SIZE = 1; SWP_MOVE = 2; SWP_ZORDER = 4; SWP_SHOW = 8; SWP_ACTIVATE = $80;
  SV_CXSCREEN = 20; SV_CYSCREEN = 21;
  MIS_TEXT = 1; MIS_SEPARATOR = 4; MIS_SUBMENU = $10;
  MIA_CHECKED = $2000; MIA_DISABLED = $4000; MM_SETITEMATTR = $0192;
  MB_OK = 0; MB_YESNO = 4; MB_YESNOCANCEL = 5; MB_QUERY = $10; MB_WARNING = $20; MB_INFORMATION = $30;
  MB_ERROR = $40; MB_MOVEABLE = $4000;
  MBID_CANCEL = 2; MBID_YES = 6; MBID_NO = 7;
  KC_VIRTUALKEY = 2; KC_SHIFT = 8; KC_KEYUP = $40;
  VK_TAB = $06; VK_BACKTAB = $07; VK_NEWLINE = $08; VK_ESC = $0F; VK_PAGEUP = $11; VK_PAGEDOWN = $12;
  VK_END = $13; VK_HOME = $14; VK_UP = $16; VK_DOWN = $18; VK_INSERT = $1A; VK_DELETE = $1B;
  VK_ENTER = $1E; VK_F1 = $20; VK_F3 = $22; VK_F5 = $24;
  CLR_WHITE = -2; CLR_BLACK = -1; CLR_BLUE = 1; CLR_RED = 2; CLR_CYAN = 5;
  CLR_DARKGRAY = 8; CLR_DARKBLUE = 9; CLR_DARKRED = 10; CLR_DARKGREEN = 12; CLR_DARKCYAN = 13;
  CLR_BROWN = 14; CLR_PALEGRAY = 15;
  WC_COMBOBOX = $FFFF0002; WC_BUTTON = $FFFF0003; WC_STATIC = $FFFF0005; WC_ENTRYFIELD = $FFFF0006;
  WC_LISTBOX = $FFFF0007;
  WS_VISIBLE = $80000000; WS_TABSTOP = $00020000; WS_GROUP = $00010000;
  BS_PUSHBUTTON = 0; BS_AUTOCHECKBOX = 2; BS_AUTORADIOBUTTON = 4; BS_DEFAULT = $0400;
  SS_TEXT = 1; DT_VCENTER = $0400; CBS_DROPDOWNLIST = 4;
  ES_AUTOSCROLL = 4; ES_MARGIN = 8; EM_SETSEL = $0142; EM_SETTEXTLIMIT = $0143;
  BM_QUERYCHECK = $0124; BM_SETCHECK = $0125; BN_CLICKED = 1;
  LM_INSERTITEM = $0161; LM_SELECTITEM = $0164; LM_QUERYSELECTION = $0165; LM_DELETEALL = $016E;
  LN_SELECT = 1; LN_ENTER = 5;
  { zone cliente (coordonnees de haut en bas) }
  CW = 608; CH = 418;
  BX1 = 24; BX2 = 583; BY = 104; BH = 28;      { barre du disque }
  TY = 190; RY = 226;                           { table des partitions }
  StatY = 368; BtnY = 388;
  C_NUM = 20; C_UNIT = 48; C_ETAT = 96; C_TYPE = 180; C_DEB = 320; C_TAI = 408; C_VOL = 496;
  { identificateurs }
  ID_DISKS = 100;
  ID_BCREATE = 110; ID_BDELETE = 111; ID_BACTIVE = 112; ID_BTYPE = 113; ID_BREFRESH = 114; ID_BHELP = 115;
  cmRefresh = 201; cmQuit = 202;
  cmDisk0 = 210;
  cmInit = 220; cmDiskInfo = 221;
  cmCreate = 230; cmDelete = 231; cmActive = 232; cmType = 233; cmMount = 234; cmUnmount = 235;
  cmFormat = 236; cmProps = 237;
  cmImmediate = 240; cmSave = 241; cmUndo = 242;
  cmHelp = 250; cmAbout = 251;
  { boites de dialogue }
  ID_OK = 1; ID_CANCEL = 2; ID_DHELP = 3;
  ID_DSIZE = 10; ID_DR0 = 11; ID_DACT = 20; ID_DLIST = 21; ID_DCODE = 22; ID_DCOMBO = 23;
  DM_CREATE = 1; DM_TYPE = 2; DM_MOUNT = 3;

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
Function WinPopupMenu(HPar, HOwn, HMenu, X, Y, Id, Fs : LongInt) : LongInt; External 'PMWIN';
Function WinSetFocus(HD, H : LongInt) : LongInt; External 'PMWIN';
Function WinQueryFocus(HD : LongInt) : LongInt; External 'PMWIN';
Function WinSetActiveWindow(HD, H : LongInt) : LongInt; External 'PMWIN';
Function WinEnableWindow(H, En : LongInt) : LongInt; External 'PMWIN';
Function WinSetWindowText(H, P : LongInt) : LongInt; External 'PMWIN';
Function WinQueryWindowText(H, Cch, P : LongInt) : LongInt; External 'PMWIN';
Function WinAlarm(HD, Typ : LongInt) : LongInt; External 'PMWIN';
Function WinSetPresParam(H, Id, Cb, P : LongInt) : LongInt; External 'PMWIN';
Function GpiSetColor(Hps, C : LongInt) : LongInt; External 'PMGPI';
Function GpiMove(Hps, P : LongInt) : LongInt; External 'PMGPI';
Function GpiLine(Hps, P : LongInt) : LongInt; External 'PMGPI';
Function DosQueryPathInfo(PName, Level, PBuf, Cb : LongInt) : LongInt; External 'DOSCALLS';

Var
  Hab, Hmq, Frame, Client, MenuH, CtxMenu, Hps, PH : LongInt;
  HDisks : LongInt;
  HBtn : Array[0..5] Of LongInt;
  Filling : Boolean;
  NameZ, NameZ2 : Array[0..1023] Of Byte;
  TxtBuf : Array[0..255] Of Byte;
  MsgBuf : Array[0..4095] Of Byte;
  MsgLen : LongInt;
  MnTpl, CtxTpl : Array[0..2047] Of Byte;
  MnBuf, MnLen, MnCnt, MnSubHdr, MnSubOuter : LongInt;
  Qmsg : Array[0..7] Of LongInt;
  ArgBuf : Array[0..511] Of Byte;
  FailBuf : Array[0..63] Of Byte;
  { boites de dialogue }
  DlgFr, DlgCl, DlgEnd, DlgMode, DlgW, DlgH, DlgTabN, DlgRadN : LongInt;
  DlgTab : Array[0..15] Of LongInt;
  DlgRad : Array[0..7] Of LongInt;
  DlgSize, DlgAct, DlgList, DlgCode, DlgCombo, DlgHint : LongInt;
  DlgGbN : LongInt;
  DlgGbX, DlgGbY, DlgGbW, DlgGbH : Array[0..3] Of LongInt;
  DlgGbT : Array[0..3] Of String[48];
  DlgReg : Boolean;
  DMax, DSize, DFs, DType, DLetter, DLetN : LongInt;
  DActive : Boolean;
  DLet : Array[0..25] Of LongInt;

Procedure PutZ(A : LongInt; S : String);
Var K : LongInt; P : PBytes;
Begin
  P := Pointer(A);
  For K := 1 To Length(S) Do P^[K - 1] := Ord(S[K]);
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

Procedure S16(A, V : LongInt);
Begin
  WrB(A, V And 255);
  WrB(A + 1, (V Shr 8) And 255);
End;

Function FileExists(S : String) : Boolean;
Var Info : Array[0..63] Of Byte;
Begin
  FileExists := DosQueryPathInfo(Z(S), 1, LongInt(@Info), 64) = 0;
End;

{ Messages de plus de 255 caracteres : texte cumule dans MsgBuf }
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

Function MShow(Cap : String; Fl : LongInt) : LongInt;
Var Own : LongInt;
Begin
  MsgBuf[MsgLen] := 0;
  If DlgFr <> 0 Then Own := DlgFr Else Own := Frame;
  MShow := WinMessageBox(HWND_DESKTOP, Own, LongInt(@MsgBuf), Z2(Cap), 0, Fl Or MB_MOVEABLE);
End;

Function Ask(Text, Cap : String; Fl : LongInt) : LongInt;
Begin
  MClr;
  MAddS(Text);
  Ask := MShow(Cap, Fl);
End;

Procedure Info(Text : String);
Begin
  Dummy := Ask(Text, 'Partitionnement des disques', MB_OK Or MB_INFORMATION);
End;

Procedure Warn(Text : String);
Begin
  Dummy := Ask(Text, 'Partitionnement des disques', MB_OK Or MB_WARNING);
End;

Procedure Fail(Text : String);
Begin
  Dummy := WinAlarm(HWND_DESKTOP, 0);
  Dummy := Ask(Text, 'Partitionnement des disques', MB_OK Or MB_ERROR);
End;

{ --- dessin (coordonnees de haut en bas ; PH : hauteur de la zone) --- }

Procedure FBar(X1, Y1, X2, Y2, C : LongInt);
Var Rc : Array[0..3] Of LongInt;
Begin
  If (X2 < X1) Or (Y2 < Y1) Then Exit;
  Rc[0] := X1; Rc[1] := PH - 1 - Y2; Rc[2] := X2 + 1; Rc[3] := PH - Y1;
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
  Rc[0] := X; Rc[1] := PH - Y - 16; Rc[2] := X + Length(S) * 8; Rc[3] := PH - Y;
  Dummy := WinDrawText(Hps, Length(S), LongInt(@TxtBuf), LongInt(@Rc), Fg, Bg, 0);
End;

{ Trait de (X1, Y1) a (X2, Y2) }
Procedure Line(X1, Y1, X2, Y2, C : LongInt);
Var Pt : Array[0..1] Of LongInt;
Begin
  Dummy := GpiSetColor(Hps, C);
  Pt[0] := X1; Pt[1] := PH - 1 - Y1;
  Dummy := GpiMove(Hps, LongInt(@Pt));
  Pt[0] := X2; Pt[1] := PH - 1 - Y2;
  Dummy := GpiLine(Hps, LongInt(@Pt));
End;

{ Hachures en diagonale (espace libre) }
Procedure Hatch(X1, Y1, X2, Y2, C : LongInt);
Var K, H, P0, P1 : LongInt;
Begin
  H := Y2 - Y1;
  K := X1 - H;
  While K <= X2 Do
  Begin
    P0 := K;
    If P0 < X1 Then P0 := X1;
    P1 := K + H;
    If P1 > X2 Then P1 := X2;
    If P1 >= P0 Then Line(P0, Y2 - (P0 - K), P1, Y2 - (P1 - K), C);
    K := K + 6;
  End;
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

Procedure Swatch(X, Y, C : LongInt; S : String);
Begin
  FBar(X, Y + 3, X + 9, Y + 12, C);
  If C = CLR_WHITE Then Hatch(X, Y + 3, X + 9, Y + 12, CLR_DARKGRAY);
  Edge(X - 1, Y + 2, X + 10, Y + 13, CLR_BLACK, CLR_BLACK);
  OutTxt(X + 16, Y, S, CLR_BLACK, CLR_PALEGRAY);
End;

{ --- barre du disque --- }

Function XOf(Sec : LongInt) : LongInt;
Var R, T : Double;
Begin
  XOf := BX1;
  If (Cur < 0) Or (Cur >= NDsk) Or (DkSecs[Cur] <= 0) Then Exit;
  R := Sec;
  T := DkSecs[Cur];
  R := R / T * (BX2 - BX1 + 1);
  If R > BX2 - BX1 + 1 Then R := BX2 - BX1 + 1;
  If R < 0 Then R := 0;
  XOf := BX1 + Trunc(R);
End;

{ Etendue (en points) de la ligne K dans la barre }
Procedure SegX(K : LongInt; Var X1, X2 : LongInt);
Begin
  X1 := XOf(Rows[K].Start);
  X2 := XOf(Rows[K].Start + Rows[K].Count) - 1;
  If X2 < X1 + 2 Then X2 := X1 + 2;
  If X2 > BX2 Then X2 := BX2;
  If X1 > X2 - 2 Then X1 := X2 - 2;
End;

Function RowColor(K : LongInt) : LongInt;
Var T : LongInt; F : String;
Begin
  T := Rows[K].PType;
  F := Rows[K].Fs;
  If Rows[K].Kind = RK_FREE Then RowColor := CLR_WHITE
  Else If IsExtType(T) Then RowColor := CLR_DARKGRAY
  Else If (F = 'HPFS') Or (F = 'NTFS') Then RowColor := CLR_BLUE
  Else If F = 'FAT32' Then RowColor := CLR_DARKGREEN
  Else If F = 'FAT16' Then RowColor := CLR_DARKCYAN
  Else If F = 'FAT12' Then RowColor := CLR_BROWN
  Else If (T = $07) Or (T = $17) Then RowColor := CLR_BLUE
  Else If (T = $0B) Or (T = $0C) Or (T = $1B) Or (T = $1C) Then RowColor := CLR_DARKGREEN
  Else If (T = $04) Or (T = $06) Or (T = $0E) Or (T = $14) Or (T = $16) Then RowColor := CLR_DARKCYAN
  Else If (T = $01) Or (T = $11) Then RowColor := CLR_BROWN
  Else RowColor := CLR_DARKRED;
End;

{ Texte d'un segment : lettre et systeme de fichiers, s'ils tiennent }
Function SegText(K, W : LongInt) : String;
Var S, L : String;
Begin
  If Rows[K].Letter >= 0 Then L := Chr(65 + Rows[K].Letter) + ':' Else L := '';
  If Rows[K].Kind = RK_FREE Then S := 'Libre'
  Else If Rows[K].Fs <> '' Then S := Rows[K].Fs
  Else S := TypeName(Rows[K].PType, '');
  If L <> '' Then S := L + ' ' + S;
  If Rows[K].Kind = RK_EXT Then S := '';  { les logiques occupent le milieu }
  If Length(S) * 8 + 4 > W Then S := L;
  If Length(S) * 8 + 4 > W Then S := '';
  SegText := S;
End;

Procedure DrawSeg(K, Y1, Y2 : LongInt);
Var X1, X2, C, Fg : LongInt; S : String;
Begin
  SegX(K, X1, X2);
  C := RowColor(K);
  If Rows[K].Kind = RK_FREE Then
  Begin
    FBar(X1, Y1, X2, Y2, CLR_WHITE);
    Hatch(X1, Y1, X2, Y2, CLR_DARKGRAY);
  End
  Else FBar(X1, Y1, X2, Y2, C);
  If X1 > BX1 Then FBar(X1, Y1, X1, Y2, CLR_BLACK);
  If X2 < BX2 Then FBar(X2, Y1, X2, Y2, CLR_BLACK);
  S := SegText(K, X2 - X1 + 1);
  If S <> '' Then
  Begin
    If C = CLR_WHITE Then Fg := CLR_BLACK Else Fg := CLR_WHITE;
    OutTxt(X1 + (X2 - X1 + 1 - Length(S) * 8) Div 2, Y1 + (Y2 - Y1 + 1 - 16) Div 2, S, Fg, C);
  End;
End;

Function DiskTitle : String;
Begin
  If (Cur < 0) Or (Cur >= NDsk) Then DiskTitle := 'Aucun disque dur'
  Else DiskTitle := 'Disque ' + IStr(Cur + 1) + ' : ' + DkModel[Cur] + ', ' + SizeText(DkSecs[Cur]) + ' (' +
                    BusName(DkBase[Cur]) + ')';
End;

Procedure DrawDiskBox;
Var I, X1, X2, Cx, Tot : LongInt; S : String;
Begin
  GroupBox(12, 80, 584, 106, Shorten(DiskTitle, 68));
  If (Cur < 0) Or (Cur >= NDsk) Then
  Begin
    OutTxt(BX1, BY + 4, 'Aucun disque dur n''a '#130't'#130' trouv'#130'.', CLR_DARKGRAY, CLR_PALEGRAY);
    Exit;
  End;
  Tot := DkSecs[Cur];
  Edge(BX1 - 1, BY - 1, BX2 + 1, BY + BH, CLR_DARKGRAY, CLR_WHITE);
  FBar(BX1, BY, BX2, BY + BH - 1, CLR_WHITE);
  Hatch(BX1, BY, BX2, BY + BH - 1, CLR_DARKGRAY);
  For I := 0 To NRow - 1 Do
    If Rows[I].Kind <> RK_LOG Then DrawSeg(I, BY, BY + BH - 1);
  For I := 0 To NRow - 1 Do
    If Rows[I].Kind = RK_LOG Then DrawSeg(I, BY + 5, BY + BH - 6);
  { la partition choisie : encadree et designee par une fleche }
  If (SelRow >= 0) And (SelRow < NRow) Then
  Begin
    SegX(SelRow, X1, X2);
    Edge(X1 - 1, BY - 2, X2 + 1, BY + BH + 1, CLR_BLACK, CLR_BLACK);
    Edge(X1, BY - 1, X2, BY + BH, CLR_BLACK, CLR_BLACK);
    Cx := (X1 + X2) Div 2;
    For I := 0 To 4 Do FBar(Cx - I, BY + BH + 2 + I, Cx + I, BY + BH + 2 + I, CLR_BLACK);
  End;
  OutTxt(BX1, BY + BH + 8, '0', CLR_BLACK, CLR_PALEGRAY);
  S := SizeText(Tot);
  OutTxt(BX2 + 1 - Length(S) * 8, BY + BH + 8, S, CLR_BLACK, CLR_PALEGRAY);
  If NoTable Then S := 'Pas de table de partitions'
  Else If Bare Then S := 'Volume sans table de partitions'
  Else S := IStr(DkSecs[Cur]) + ' secteurs de 512 octets';
  OutTxt((BX1 + BX2 - Length(S) * 8) Div 2, BY + BH + 8, S, CLR_DARKGRAY, CLR_PALEGRAY);
  Swatch(24, 162, CLR_BLUE, 'HPFS/NTFS');
  Swatch(124, 162, CLR_DARKGREEN, 'FAT32');
  Swatch(192, 162, CLR_DARKCYAN, 'FAT16');
  Swatch(260, 162, CLR_BROWN, 'FAT12');
  Swatch(328, 162, CLR_DARKGRAY, 'Etendue');
  Swatch(412, 162, CLR_DARKRED, 'Autre');
  Swatch(480, 162, CLR_WHITE, 'Libre');
End;

{ --- table des partitions --- }

Function EtatText(K : LongInt) : String;
Begin
  Case Rows[K].Kind Of
    RK_FREE : EtatText := 'Libre';
    RK_EXT : EtatText := 'Etendue';
  Else
    If Rows[K].Prot Then EtatText := 'Syst'#138'me'
    Else If (Rows[K].Flag And $80) <> 0 Then EtatText := 'Amor'#135'able'
    Else If Rows[K].Kind = RK_LOG Then EtatText := 'Logique'
    Else If Bare Then EtatText := 'Sans table'
    Else EtatText := 'Primaire';
  End;
End;

Procedure DrawRow(K, Y : LongInt);
Var Fg, Bg : LongInt; S : String;
Begin
  If K = SelRow Then
  Begin
    Bg := CLR_DARKBLUE; Fg := CLR_WHITE;
  End
  Else
  Begin
    Bg := CLR_PALEGRAY; Fg := CLR_BLACK;
  End;
  FBar(16, Y, 591, Y + 15, CLR_PALEGRAY);
  If (K < 0) Or (K >= NRow) Then Exit;
  FBar(16, Y, 591, Y + 15, Bg);
  Case Rows[K].Kind Of
    RK_FREE : S := '';
    RK_LOG : S := ' ' + IStr(Rows[K].Num);
  Else
    S := IStr(Rows[K].Num);
  End;
  If Rows[K].Changed Then S := S + '*';
  OutTxt(C_NUM, Y, S, Fg, Bg);
  If Rows[K].Letter >= 0 Then OutTxt(C_UNIT, Y, Chr(65 + Rows[K].Letter) + ':', Fg, Bg);
  OutTxt(C_ETAT, Y, EtatText(K), Fg, Bg);
  If Rows[K].Kind = RK_FREE Then S := 'Espace libre'
  Else If Bare Then S := Rows[K].Fs
  Else S := TypeText(Rows[K].PType, Rows[K].Fs);
  OutTxt(C_TYPE, Y, Shorten(S, 17), Fg, Bg);
  OutTxt(C_DEB, Y, PadL(IStr(Rows[K].Start), 10), Fg, Bg);
  OutTxt(C_TAI, Y, PadL(MoText(Rows[K].Count), 10), Fg, Bg);
  OutTxt(C_VOL, Y, Shorten(Rows[K].Lbl, 11), Fg, Bg);
End;

Procedure DrawTable;
Var I : LongInt; S : String;
Begin
  S := 'Partitions';
  If NRow > VisRows Then
    S := S + ' (' + IStr(TopRow + 1) + '-' + IStr(TopRow + VisRows) + ' sur ' + IStr(NRow) + ')';
  GroupBox(12, TY, 584, 174, S);
  OutTxt(C_NUM, 206, 'N'#248, CLR_DARKBLUE, CLR_PALEGRAY);
  OutTxt(C_UNIT, 206, 'Unit'#130, CLR_DARKBLUE, CLR_PALEGRAY);
  OutTxt(C_ETAT, 206, 'Etat', CLR_DARKBLUE, CLR_PALEGRAY);
  OutTxt(C_TYPE, 206, 'Type', CLR_DARKBLUE, CLR_PALEGRAY);
  OutTxt(C_DEB, 206, PadL('D'#130'but', 10), CLR_DARKBLUE, CLR_PALEGRAY);
  OutTxt(C_TAI, 206, PadL('Taille', 10), CLR_DARKBLUE, CLR_PALEGRAY);
  OutTxt(C_VOL, 206, 'Volume', CLR_DARKBLUE, CLR_PALEGRAY);
  FBar(16, 223, 591, 223, CLR_DARKGRAY);
  FBar(16, 224, 591, 224, CLR_WHITE);
  For I := 0 To VisRows - 1 Do DrawRow(TopRow + I, RY + I * 16);
End;

Function StatusText(Var C : LongInt) : String;
Var S : String; R : TRow;
Begin
  C := CLR_BLACK;
  S := '';
  If NDsk = 0 Then S := 'Aucun disque dur : rien '#133' partitionner.'
  Else If Pending Then
  Begin
    S := 'Modifications non enregistr'#130'es (*) : Options > Enregistrer.';
    C := CLR_DARKRED;
  End
  Else If (SelRow >= 0) And (SelRow < NRow) Then
  Begin
    R := Rows[SelRow];
    If R.Prot Then
    Begin
      S := 'Partition du syst'#138'me en service : prot'#130'g'#130'e.';
      C := CLR_DARKRED;
    End
    Else
      Case R.Kind Of
        RK_FREE : S := 'Espace libre de ' + MoText(R.Count) + ' : Partition > Cr'#130'er une partition (Inser).';
        RK_LOG : S := 'Partition logique (secteurs ' + IStr(R.Start) + '-' + IStr(R.Start + R.Count - 1) +
                      ') : affichage et montage seulement.';
        RK_EXT : S := 'Partition '#130'tendue : ses partitions logiques sont affich'#130'es dessous.';
      Else
        S := 'Secteurs ' + IStr(R.Start) + '-' + IStr(R.Start + R.Count - 1) + ' (' + SizeText(R.Count) + ')';
        If R.Letter >= 0 Then S := S + ', unit'#130' ' + Chr(65 + R.Letter) + ':'
        Else If Not Bare Then S := S + ', non mont'#130'e';
        If (R.Fs = '') And R.Orig Then S := S + ', non format'#130'e';
      End;
  End
  Else If NoTable Then S := 'Ce disque n''a pas de table de partitions.';
  StatusText := Shorten(S, 72);
End;

Procedure DrawStatus;
Var C : LongInt; S : String;
Begin
  S := StatusText(C);
  FBar(10, StatY, CW - 10, StatY + 17, CLR_PALEGRAY);
  OutTxt(12, StatY + 1, S, C, CLR_PALEGRAY);
End;

Procedure PaintAll(H : LongInt);
Begin
  Hps := WinBeginPaint(H, 0, 0);
  PH := CH;
  FBar(0, 0, CW - 1, CH - 1, CLR_PALEGRAY);
  OutTxt(12, 4, 'Disques durs :', CLR_BLACK, CLR_PALEGRAY);
  DrawDiskBox;
  DrawTable;
  DrawStatus;
  Dummy := WinEndPaint(Hps);
End;

{ Barre, table et etat redessines sans effacer la fenetre }
Procedure Refresh;
Begin
  If Client = 0 Then Exit;
  Hps := WinGetPS(Client);
  If Hps = 0 Then Exit;
  PH := CH;
  DrawDiskBox;
  DrawTable;
  DrawStatus;
  Dummy := WinReleasePS(Hps);
End;

{ --- menus (gabarit de PM) --- }

Procedure MItem(Id : LongInt; S : String; Attr : LongInt);
Begin
  If Id = 0 Then S16(MnBuf + MnLen, MIS_SEPARATOR) Else S16(MnBuf + MnLen, MIS_TEXT);
  S16(MnBuf + MnLen + 2, Attr);
  S16(MnBuf + MnLen + 4, Id);
  MnLen := MnLen + 6;
  If Id <> 0 Then
  Begin
    PutZ(MnBuf + MnLen, S);
    MnLen := MnLen + Length(S) + 1;
  End;
  Inc(MnCnt);
End;

Procedure MAdd(Id : LongInt; S : String);
Begin
  MItem(Id, S, 0);
End;

Procedure MSubBegin(Id : LongInt; S : String);
Begin
  S16(MnBuf + MnLen, MIS_TEXT Or MIS_SUBMENU);
  S16(MnBuf + MnLen + 2, 0);
  S16(MnBuf + MnLen + 4, Id);
  MnLen := MnLen + 6;
  PutZ(MnBuf + MnLen, S);
  MnLen := MnLen + Length(S) + 1;
  MnSubOuter := MnCnt + 1;
  MnSubHdr := MnLen;
  MnLen := MnLen + 6;
  MnCnt := 0;
End;

Procedure MSubEnd;
Begin
  S16(MnBuf + MnSubHdr, MnLen - MnSubHdr);
  S16(MnBuf + MnSubHdr + 2, 0);
  S16(MnBuf + MnSubHdr + 4, MnCnt);
  MnCnt := MnSubOuter;
End;

Procedure MBegin(A : LongInt);
Begin
  MnBuf := A;
  MnLen := 6;
  MnCnt := 0;
End;

Procedure MEnd;
Begin
  S16(MnBuf, MnLen); S16(MnBuf + 2, 0); S16(MnBuf + 4, MnCnt);
End;

Procedure BuildMenu;
Var K : LongInt;
Begin
  MBegin(LongInt(@MnTpl));
  MSubBegin(300, '~Fichier');
  MAdd(cmRefresh, '~Actualiser'#9'F5');
  MAdd(0, '');
  MAdd(cmQuit, '~Quitter'#9'F3');
  MSubEnd;
  MSubBegin(301, '~Disque');
  For K := 0 To NDsk - 1 Do
    MAdd(cmDisk0 + K, 'Disque ~' + IStr(K + 1) + ' (' + Shorten(DkModel[K], 24) + ', ' + SizeText(DkSecs[K]) + ')');
  If NDsk > 0 Then MAdd(0, '');
  MAdd(cmInit, '~Initialiser la table (nouveau MBR)...');
  MAdd(cmDiskInfo, '~Propri'#130't'#130's du disque...');
  MSubEnd;
  MSubBegin(302, '~Partition');
  MAdd(cmCreate, '~Cr'#130'er une partition...'#9'Inser');
  MAdd(cmDelete, '~Supprimer la partition'#9'Suppr');
  MAdd(cmActive, 'Rendre ~amor'#135'able (active)');
  MAdd(cmType, 'C~hanger le type...');
  MAdd(0, '');
  MAdd(cmMount, '~Monter / attribuer une lettre...');
  MAdd(cmUnmount, '~D'#130'monter');
  MAdd(cmFormat, '~Formater...');
  MAdd(0, '');
  MAdd(cmProps, '~Propri'#130't'#130's...'#9'Entr'#130'e');
  MSubEnd;
  MSubBegin(303, '~Options');
  MAdd(cmImmediate, '~Appliquer chaque changement aussit'#147't');
  MAdd(0, '');
  MAdd(cmSave, '~Enregistrer les modifications');
  MAdd(cmUndo, 'A~nnuler les modifications');
  MSubEnd;
  MSubBegin(304, '~Aide');
  MAdd(cmHelp, '~Sommaire'#9'F1');
  MAdd(0, '');
  MAdd(cmAbout, '~Informations sur le produit');
  MSubEnd;
  MEnd;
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

{ --- actions possibles sur la ligne choisie --- }

Function HasSel : Boolean;
Begin
  HasSel := (NDsk > 0) And (SelRow >= 0) And (SelRow < NRow);
End;

Function FirstFree : LongInt;
Var I, R : LongInt;
Begin
  R := -1;
  For I := NRow - 1 DownTo 0 Do
    If Rows[I].Kind = RK_FREE Then R := I;
  FirstFree := R;
End;

Function CanCreate : Boolean;
Begin
  CanCreate := (NDsk > 0) And (Not Bare) And (FreeSlot >= 0) And (FirstFree >= 0);
End;

Function CanDelete : Boolean;
Begin
  CanDelete := HasSel And ((Rows[SelRow].Kind = RK_PRI) Or (Rows[SelRow].Kind = RK_EXT)) And
               (Rows[SelRow].Slot >= 0) And Not Rows[SelRow].Prot;
End;

Function CanActive : Boolean;
Begin
  CanActive := HasSel And (Rows[SelRow].Kind = RK_PRI) And (Rows[SelRow].Slot >= 0) And Not Rows[SelRow].Prot And
               Not BootDiskShown;
End;

Function CanType : Boolean;
Begin
  CanType := HasSel And (Rows[SelRow].Kind = RK_PRI) And (Rows[SelRow].Slot >= 0) And Not Rows[SelRow].Prot;
End;

Function CanMount : Boolean;
Begin
  CanMount := HasSel And ((Rows[SelRow].Kind = RK_PRI) Or (Rows[SelRow].Kind = RK_LOG)) And Rows[SelRow].Orig And
              (Rows[SelRow].Letter < 0);
End;

Function CanUnmount : Boolean;
Begin
  CanUnmount := HasSel And (Rows[SelRow].Letter > 2) And Not Rows[SelRow].Prot;
End;

Function CanFormat : Boolean;
Begin
  CanFormat := HasSel And (Rows[SelRow].Kind <> RK_EXT) And Not Rows[SelRow].Prot And Not Pending;
End;

Function CanInit : Boolean;
Begin
  CanInit := (NDsk > 0) And Not BootDiskShown;
End;

Procedure SyncUI;
Var K : LongInt;
Begin
  For K := 0 To NDsk - 1 Do MenuCheck(cmDisk0 + K, K = Cur);
  MenuCheck(cmImmediate, Immediate);
  MenuEnable(cmInit, CanInit);
  MenuEnable(cmDiskInfo, NDsk > 0);
  MenuEnable(cmCreate, CanCreate);
  MenuEnable(cmDelete, CanDelete);
  MenuEnable(cmActive, CanActive);
  MenuEnable(cmType, CanType);
  MenuEnable(cmMount, CanMount);
  MenuEnable(cmUnmount, CanUnmount);
  MenuEnable(cmFormat, CanFormat);
  MenuEnable(cmProps, HasSel);
  MenuEnable(cmSave, Pending);
  MenuEnable(cmUndo, Pending);
  Dummy := WinEnableWindow(HBtn[0], Ord(CanCreate));
  Dummy := WinEnableWindow(HBtn[1], Ord(CanDelete));
  Dummy := WinEnableWindow(HBtn[2], Ord(CanActive));
  Dummy := WinEnableWindow(HBtn[3], Ord(CanType));
End;

{ Menu contextuel (bouton 2) : les actions de la partition choisie }
Function A(On : Boolean) : LongInt;
Begin
  If On Then A := 0 Else A := MIA_DISABLED;
End;

Procedure ContextMenu(X, Y : LongInt);
Begin
  MBegin(LongInt(@CtxTpl));
  MItem(cmCreate, '~Cr'#130'er une partition...', A(CanCreate));
  MItem(cmDelete, '~Supprimer la partition', A(CanDelete));
  MItem(cmActive, 'Rendre ~amor'#135'able (active)', A(CanActive));
  MItem(cmType, 'C~hanger le type...', A(CanType));
  MItem(0, '', 0);
  MItem(cmMount, '~Monter / attribuer une lettre...', A(CanMount));
  MItem(cmUnmount, '~D'#130'monter', A(CanUnmount));
  MItem(cmFormat, '~Formater...', A(CanFormat));
  MItem(0, '', 0);
  MItem(cmProps, '~Propri'#130't'#130's...', A(HasSel));
  MEnd;
  If CtxMenu <> 0 Then Dummy := WinDestroyWindow(CtxMenu);
  CtxMenu := WinCreateMenu(HWND_DESKTOP, LongInt(@CtxTpl));
  If CtxMenu <> 0 Then Dummy := WinPopupMenu(Client, Client, CtxMenu, X, Y, cmProps, 0);
End;

{ ==================================================================== }
{ Boites de dialogue (fenetres a cadre de dialogue, modales)           }
{ ==================================================================== }

{ Controle de la boite (coordonnees depuis le haut de la zone cliente) }
Function DCtl(Cls, Txt, Style, X, Y, W, H, Id : LongInt) : LongInt;
Var C : LongInt;
Begin
  C := WinCreateWindow(DlgCl, Cls, Txt, Style Or WS_VISIBLE, X, DlgH - Y - H, W, H, DlgCl, HWND_TOP, Id, 0, 0);
  If ((Style And WS_TABSTOP) <> 0) And (DlgTabN < 16) And (C <> 0) Then
  Begin
    DlgTab[DlgTabN] := C;
    Inc(DlgTabN);
  End;
  DCtl := C;
End;

{ Fond gris (PP_BACKGROUNDCOLORINDEX), comme dans une boite de dialogue }
Procedure Gray(H : LongInt);
Var C : LongInt;
Begin
  C := CLR_PALEGRAY;
  Dummy := WinSetPresParam(H, 4, 4, LongInt(@C));
End;

Function DLabel(S : String; X, Y, W : LongInt) : LongInt;
Var H : LongInt;
Begin
  H := DCtl(WC_STATIC, Z(S), SS_TEXT Or DT_VCENTER, X, Y, W, 20, 0);
  Gray(H);
  DLabel := H;
End;

Procedure DGroup(X, Y, W, H : LongInt; T : String);
Begin
  If DlgGbN >= 4 Then Exit;
  DlgGbX[DlgGbN] := X; DlgGbY[DlgGbN] := Y; DlgGbW[DlgGbN] := W; DlgGbH[DlgGbN] := H;
  DlgGbT[DlgGbN] := T;
  Inc(DlgGbN);
End;

Procedure DRadio(S : String; X, Y, W : LongInt);
Var St, H : LongInt;
Begin
  St := BS_AUTORADIOBUTTON;
  If DlgRadN = 0 Then St := St Or WS_TABSTOP Or WS_GROUP;
  H := DCtl(WC_BUTTON, Z(S), St, X, Y, W, 20, ID_DR0 + DlgRadN);
  Gray(H);
  DlgRad[DlgRadN] := H;
  Inc(DlgRadN);
End;

Procedure DSetRadio(K : LongInt);
Var I : LongInt;
Begin
  For I := 0 To DlgRadN - 1 Do Dummy := WinSendMsg(DlgRad[I], BM_SETCHECK, Ord(I = K), 0);
End;

Function DQueryRadio : LongInt;
Var I, R : LongInt;
Begin
  R := 0;
  For I := 0 To DlgRadN - 1 Do
    If WinSendMsg(DlgRad[I], BM_QUERYCHECK, 0, 0) <> 0 Then R := I;
  DQueryRadio := R;
End;

Function TextOf(H : LongInt) : String;
Var N : LongInt; B : Array[0..259] Of Byte; S : String;
Begin
  FillChar(B, SizeOf(B), 0);
  N := WinQueryWindowText(H, 250, LongInt(@B));
  S := '';
  While (Length(S) < N) And (Length(S) < 250) And (B[Length(S)] <> 0) Do S := S + Chr(B[Length(S)]);
  TextOf := S;
End;

{ Tab et Maj+Tab : controle suivant ou precedent }
Procedure DlgNext(Dir : LongInt);
Var F, I, K : LongInt;
Begin
  If DlgTabN = 0 Then Exit;
  F := WinQueryFocus(HWND_DESKTOP);
  K := -1;
  For I := 0 To DlgTabN - 1 Do
    If DlgTab[I] = F Then K := I;
  If K < 0 Then K := 0 Else K := (K + Dir + DlgTabN) Mod DlgTabN;
  Dummy := WinSetFocus(HWND_DESKTOP, DlgTab[K]);
End;

Function FsName(K : LongInt) : String;
Begin
  Case K Of
    0 : FsName := 'HPFS';
    1 : FsName := 'NTFS';
    2 : FsName := 'FAT32';
    3 : FsName := 'FAT16';
  Else
    FsName := 'FAT12';
  End;
End;

{ Creer une partition : rappel du type et des limites du systeme choisi }
Procedure DlgHintUpdate;
Var S : String;
Begin
  If (DlgMode <> DM_CREATE) Or (DlgHint = 0) Then Exit;
  Case DQueryRadio Of
    0 : S := 'Type 07h. HPFS, le syst'#138'me de fichiers d''OS/2.';
    1 : S := 'Type 07h. NTFS : 4 Mo au moins.';
    2 : S := 'Type 0Ch (FAT32 LBA).';
    3 : S := 'Type 06h (0Eh au-del'#133' de 8 Go) ; 2 Go au plus.';
  Else
    S := 'Type 01h : 16 Mo au plus.';
  End;
  Dummy := WinSetWindowText(DlgHint, Z(S));
End;

{ Changer le type : le type choisi dans la liste passe dans le code }
Procedure TypeListSel;
Var K : LongInt;
Begin
  If DlgList = 0 Then Exit;
  K := WinSendMsg(DlgList, LM_QUERYSELECTION, -1, 0);
  If (K >= 0) And (K < NTypes) Then Dummy := WinSetWindowText(DlgCode, Z(Hex2(TypeList[K])));
End;

Procedure DlgHelp;
Begin
  MClr;
  Case DlgMode Of
    DM_CREATE :
      Begin
        MAddS('Taille : en Mo, au plus la taille de l''espace libre choisi (la partition commence sur une limite de 1 Mo).'#10#10);
        MAddS('Syst'#138'me de fichiers pr'#130'vu : il donne le type de la partition dans la table. La partition se formate ' +
              'ensuite avec l''application Formatage ou la commande FORMAT.');
      End;
    DM_TYPE :
      Begin
        MAddS('Le type de la partition est un octet de la table (en hexad'#130'cimal). Il indique le syst'#138'me de fichiers ; ');
        MAddS('les donn'#130'es de la partition ne sont pas modifi'#130'es. Les types cach'#130's (11h, 14h, 16h, 17h, 1Bh, 1Ch) ' +
              'masquent une partition aux autres syst'#138'mes.');
      End;
  Else
    MAddS('Le noyau monte la partition sur la lettre choisie (une autre lettre libre si elle est prise) avec le pilote ' +
          'qui la reconna'#140't : HPFS.IFS, NTFS.IFS ou FAT32.IFS.');
  End;
  Dummy := MShow('Aide', MB_OK Or MB_INFORMATION);
End;

{ Valeurs de la boite ; faux (avec un message) si une valeur est mauvaise }
Function DlgCheck : Boolean;
Var V, F, K : LongInt;
Begin
  DlgCheck := False;
  Case DlgMode Of
    DM_CREATE :
      Begin
        V := ParseDec(TextOf(DlgSize));
        F := DQueryRadio;
        If (V < 1) Or (V > DMax) Then
        Begin
          Warn('La taille doit '#136'tre comprise entre 1 et ' + IStr(DMax) + ' Mo.');
          Dummy := WinSetFocus(HWND_DESKTOP, DlgSize);
          Exit;
        End;
        If (F = 4) And (V > 16) Then
        Begin
          Warn('Une partition FAT12 (type 01h) fait 16 Mo au plus : choisissez FAT16 ou FAT32.');
          Exit;
        End;
        If (F = 3) And (V > 2047) Then
        Begin
          Warn('Une partition FAT16 fait 2047 Mo au plus : choisissez FAT32 ou HPFS.');
          Exit;
        End;
        If (F = 1) And (V < 4) Then
        Begin
          Warn('Une partition NTFS fait 4 Mo au moins.');
          Exit;
        End;
        DSize := V;
        DFs := F;
        DActive := WinSendMsg(DlgAct, BM_QUERYCHECK, 0, 0) <> 0;
      End;
    DM_TYPE :
      Begin
        V := ParseHex(TextOf(DlgCode));
        If (V < 1) Or (V > 255) Then
        Begin
          Warn('Entrez le code du type en hexad'#130'cimal (01 '#133' FF), par exemple 07 pour HPFS ou 0C pour FAT32.');
          Dummy := WinSetFocus(HWND_DESKTOP, DlgCode);
          Exit;
        End;
        If IsExtType(V) Then
        Begin
          Warn('Les types de partition '#130'tendue (05h, 0Fh, 85h) ne sont pas propos'#130's : les donn'#130'es de la ' +
               'partition seraient lues comme une cha'#140'ne de partitions logiques.');
          Exit;
        End;
        DType := V;
      End;
    DM_MOUNT :
      Begin
        K := WinSendMsg(DlgCombo, LM_QUERYSELECTION, -1, 0);
        If (K < 0) Or (K >= DLetN) Then
        Begin
          Warn('Choisissez la lettre de l''unit'#130'.');
          Exit;
        End;
        DLetter := DLet[K];
      End;
  End;
  DlgCheck := True;
End;

Procedure DlgPaint(H : LongInt);
Var Ps, SvH, SvP, I : LongInt;
Begin
  Ps := WinBeginPaint(H, 0, 0);
  SvH := Hps; SvP := PH;
  Hps := Ps; PH := DlgH;
  FBar(0, 0, DlgW - 1, DlgH - 1, CLR_PALEGRAY);
  For I := 0 To DlgGbN - 1 Do GroupBox(DlgGbX[I], DlgGbY[I], DlgGbW[I], DlgGbH[I], DlgGbT[I]);
  Hps := SvH; PH := SvP;
  Dummy := WinEndPaint(Ps);
End;

Function DlgProc(H, Msg0, Mp1, Mp2 : LongInt) : LongInt;
Var Id, Cd, Fl, Vk : LongInt;
Begin
  DlgProc := 0;
  Case Msg0 Of
    WM_PAINT : DlgPaint(H);
    WM_COMMAND :
      Case Lo16(Mp1) Of
        ID_OK : If DlgCheck Then DlgEnd := ID_OK;
        ID_CANCEL : DlgEnd := ID_CANCEL;
        ID_DHELP : DlgHelp;
      End;
    WM_CONTROL :
      Begin
        Id := Lo16(Mp1); Cd := Hi16(Mp1);
        If (Id >= ID_DR0) And (Id < ID_DR0 + DlgRadN) And (Cd = BN_CLICKED) Then
        Begin
          { boutons radio hors d'une boite de PM : decocher les autres }
          DSetRadio(Id - ID_DR0);
          DlgHintUpdate;
        End
        Else If (Id = ID_DLIST) And (Cd = LN_SELECT) Then TypeListSel
        Else If (Id = ID_DLIST) And (Cd = LN_ENTER) Then Dummy := WinPostMsg(H, WM_COMMAND, ID_OK, 0)
        Else DlgProc := WinDefWindowProc(H, Msg0, Mp1, Mp2);
      End;
    WM_CHAR :
      Begin
        Fl := Lo16(Mp1); Vk := Hi16(Mp2);
        DlgProc := 1;
        If ((Fl And KC_KEYUP) <> 0) Or ((Fl And KC_VIRTUALKEY) = 0) Then DlgProc := WinDefWindowProc(H, Msg0, Mp1, Mp2)
        Else If (Vk = VK_ENTER) Or (Vk = VK_NEWLINE) Then Dummy := WinPostMsg(H, WM_COMMAND, ID_OK, 0)
        Else If Vk = VK_ESC Then DlgEnd := ID_CANCEL
        Else If Vk = VK_F1 Then DlgHelp
        Else If (Vk = VK_TAB) And ((Fl And KC_SHIFT) = 0) Then DlgNext(1)
        Else If (Vk = VK_BACKTAB) Or (Vk = VK_TAB) Then DlgNext(-1)
        Else DlgProc := WinDefWindowProc(H, Msg0, Mp1, Mp2);
      End;
    WM_CLOSE : DlgEnd := ID_CANCEL;
  Else
    DlgProc := WinDefWindowProc(H, Msg0, Mp1, Mp2);
  End;
End;

Function DlgOpen(Title : String; W, H, Mode : LongInt) : Boolean;
Var Fl, X, Y : LongInt; Rc : Array[0..3] Of LongInt;
Begin
  If Not DlgReg Then
  Begin
    Dummy := WinRegisterClass(Hab, Z('FdiskPmDlg'), LongInt(@DlgProc), 0, 0);
    DlgReg := True;
  End;
  DlgW := W; DlgH := H; DlgMode := Mode;
  DlgTabN := 0; DlgRadN := 0; DlgGbN := 0;
  DlgSize := 0; DlgAct := 0; DlgList := 0; DlgCode := 0; DlgCombo := 0; DlgHint := 0;
  Fl := FCF_TITLEBAR Or FCF_SYSMENU Or FCF_DLGBORDER;
  DlgCl := 0;
  DlgFr := WinCreateStdWindow(HWND_DESKTOP, 0, LongInt(@Fl), Z('FdiskPmDlg'), Z2(Title), 0, 0, 0, LongInt(@DlgCl));
  DlgOpen := DlgFr <> 0;
  If DlgFr = 0 Then Exit;
  Rc[0] := 0; Rc[1] := 0; Rc[2] := W; Rc[3] := H;
  Dummy := WinCalcFrameRect(DlgFr, LongInt(@Rc), 0);
  W := Rc[2] - Rc[0]; H := Rc[3] - Rc[1];
  X := (WinQuerySysValue(HWND_DESKTOP, SV_CXSCREEN) - W) Div 2;
  Y := (WinQuerySysValue(HWND_DESKTOP, SV_CYSCREEN) - H) Div 2;
  If X < 0 Then X := 0;
  If Y < 0 Then Y := 0;
  Dummy := WinSetWindowPos(DlgFr, HWND_TOP, X, Y, W, H, SWP_SIZE Or SWP_MOVE Or SWP_ZORDER Or SWP_SHOW Or SWP_ACTIVATE);
End;

{ OK, Annuler et Aide en bas a droite }
Procedure DlgButtons;
Var X, Y : LongInt;
Begin
  X := DlgW - 3 * 90 - 2 * 8 - 12;
  Y := DlgH - 36;
  Dummy := DCtl(WC_BUTTON, Z('OK'), WS_TABSTOP Or WS_GROUP Or BS_PUSHBUTTON Or BS_DEFAULT, X, Y, 90, 26, ID_OK);
  Dummy := DCtl(WC_BUTTON, Z('Annuler'), WS_TABSTOP Or BS_PUSHBUTTON, X + 98, Y, 90, 26, ID_CANCEL);
  Dummy := DCtl(WC_BUTTON, Z('Aide'), WS_TABSTOP Or BS_PUSHBUTTON, X + 196, Y, 90, 26, ID_DHELP);
End;

{ Boucle modale : la fenetre principale est desactivee jusqu'a la fin }
Function DlgRun(Foc : LongInt) : LongInt;
Var Qm : Array[0..7] Of LongInt;
Begin
  Dummy := WinEnableWindow(Frame, 0);
  Dummy := WinSetActiveWindow(HWND_DESKTOP, DlgFr);
  If Foc <> 0 Then Dummy := WinSetFocus(HWND_DESKTOP, Foc);
  DlgEnd := 0;
  While DlgEnd = 0 Do
    If WinGetMsg(Hab, LongInt(@Qm), 0, 0, 0) = 0 Then
    Begin
      DlgEnd := ID_CANCEL;
      Dummy := WinPostMsg(Client, WM_QUIT, 0, 0);
    End
    Else Dummy := WinDispatchMsg(Hab, LongInt(@Qm));
  DlgRun := DlgEnd;
End;

Procedure DlgClose;
Begin
  Dummy := WinEnableWindow(Frame, 1);
  Dummy := WinSetActiveWindow(HWND_DESKTOP, Frame);
  Dummy := WinDestroyWindow(DlgFr);
  DlgFr := 0; DlgCl := 0;
  Dummy := WinSetFocus(HWND_DESKTOP, Client);
End;

{ ==================================================================== }
{ Operations                                                           }
{ ==================================================================== }

Function DiskName : String;
Begin
  DiskName := 'disque ' + IStr(Cur + 1);
End;

Function RowDesc(K : LongInt) : String;
Var S : String;
Begin
  S := '';
  If Rows[K].Letter >= 0 Then S := Chr(65 + Rows[K].Letter) + ':, ';
  S := S + MoText(Rows[K].Count);
  If Bare Then S := S + ', ' + Rows[K].Fs Else S := S + ', ' + TypeText(Rows[K].PType, Rows[K].Fs);
  If Rows[K].Lbl <> '' Then S := S + ', ' + Rows[K].Lbl;
  RowDesc := 'partition ' + IStr(Rows[K].Num) + ' (' + S + ')';
End;

Function WriteNote : String;
Begin
  If Immediate Then WriteNote := 'Le secteur de partition (MBR) du ' + DiskName + ' sera r'#130#130'crit maintenant.'
  Else WriteNote := 'Le changement sera '#130'crit sur le disque par Options > Enregistrer les modifications.';
End;

Procedure EnsureVisible;
Begin
  If SelRow < 0 Then Exit;
  If SelRow < TopRow Then TopRow := SelRow;
  If SelRow >= TopRow + VisRows Then TopRow := SelRow - VisRows + 1;
  If TopRow > NRow - VisRows Then TopRow := NRow - VisRows;
  If TopRow < 0 Then TopRow := 0;
End;

{ Choisir la ligne de debut Start (et de genre Kind si possible) }
Procedure SetSelBy(Start, Kind : LongInt);
Var I : LongInt;
Begin
  SelRow := -1;
  For I := NRow - 1 DownTo 0 Do
    If (Rows[I].Start = Start) And (Rows[I].Kind = Kind) Then SelRow := I;
  If SelRow < 0 Then
    For I := NRow - 1 DownTo 0 Do
      If (Rows[I].Kind <> RK_LOG) And (Start >= Rows[I].Start) And (Start < Rows[I].Start + Rows[I].Count) Then SelRow := I;
  If (SelRow < 0) And (NRow > 0) Then SelRow := 0;
  EnsureVisible;
End;

Procedure Redraw;
Begin
  SyncUI;
  If Client <> 0 Then Dummy := WinInvalidateRect(Client, 0, 1);
End;

{ Table relue sur le disque, ligne Start/Kind choisie }
Procedure Reload(Start, Kind : LongInt);
Begin
  ReadDisk;
  BuildRows;
  SetSelBy(Start, Kind);
  Redraw;
End;

{ Changement fait dans la table en memoire : ecrit aussitot (mode par
  defaut) ou garde jusqu'a l'enregistrement }
Function Commit(Start, Kind : LongInt) : Boolean;
Var R : LongInt;
Begin
  Commit := True;
  If Immediate Then
  Begin
    R := SaveTable;
    If R <> 0 Then
    Begin
      Fail('Le secteur de partition du ' + DiskName + ' n''a pas pu '#136'tre '#130'crit : ' + ErrText(R) + '.');
      Commit := False;
    End;
    Reload(Start, Kind);
  End
  Else
  Begin
    Pending := True;
    BuildRows;
    SetSelBy(Start, Kind);
    Redraw;
  End;
End;

{ Programme de PM lance dans la session de PM (comme l'Explorateur) }
Procedure RunPm(P, Params : String);
Var Res : Array[0..1] Of LongInt; Rc : LongInt;
Begin
  PutZ(LongInt(@ArgBuf), P);
  PutZ(LongInt(@ArgBuf) + Length(P) + 1, Params);
  WrB(LongInt(@ArgBuf) + Length(P) + Length(Params) + 2, 0);
  PutZ(LongInt(@NameZ2), P);
  Res[0] := 0; Res[1] := 0;
  Rc := DosExecPgm(LongInt(@FailBuf), 64, 4, LongInt(@ArgBuf), 0, LongInt(@Res), LongInt(@NameZ2));
  If Rc <> 0 Then Fail('SYS1041: Impossible de lancer ' + P + ' (' + IStr(Rc) + ').');
End;

Procedure RunFormatter(Letter : LongInt);
Begin
  If Not FileExists('C:\FORMATER.EXE') Then
  Begin
    Fail('L''application Formatage (C:\FORMATER.EXE) est introuvable. Utilisez la commande FORMAT.');
    Exit;
  End;
  If Letter > 2 Then RunPm('C:\FORMATER.EXE', Chr(65 + Letter) + ':') Else RunPm('C:\FORMATER.EXE', '');
End;

Procedure OpCreate;
Var K, I, Slot, A, MaxS, Cnt, T, W, H : LongInt; R : TRow;
Begin
  If NDsk = 0 Then Exit;
  If Bare Then
  Begin
    Warn('Ce disque porte un volume sans table de partitions (' + BareFs + '). Initialisez d''abord la table ' +
         '(Disque > Initialiser la table), ce qui efface ce volume.');
    Exit;
  End;
  Slot := FreeSlot;
  If Slot < 0 Then
  Begin
    Warn('Les quatre entr'#130'es de la table de partitions sont occup'#130'es : supprimez d''abord une partition.');
    Exit;
  End;
  If HasSel And (Rows[SelRow].Kind = RK_FREE) Then K := SelRow Else K := FirstFree;
  If K < 0 Then
  Begin
    Warn('Il n''y a pas d''espace libre d''au moins 1 Mo sur ce disque (en dehors des partitions).');
    Exit;
  End;
  R := Rows[K];
  A := Align(R.Start);
  MaxS := R.Start + R.Count - A;
  DMax := MaxS Div 2048;
  If DMax < 1 Then
  Begin
    Warn('Cet espace libre est trop petit (moins de 1 Mo apr'#138's alignement).');
    Exit;
  End;
  W := 440; H := 284;
  If Not DlgOpen('Cr'#130'er une partition', W, H, DM_CREATE) Then Exit;
  Dummy := DLabel('Espace libre : ' + MoText(R.Count) + ' (secteurs ' + IStr(R.Start) + ' '#133' ' +
                  IStr(R.Start + R.Count - 1) + ')', 12, 10, W - 24);
  Dummy := DLabel('Entr'#130'e ' + IStr(Slot + 1) + ' (primaire), d'#130'but au secteur ' + IStr(A) + '.', 12, 32, W - 24);
  Dummy := DLabel('Taille (Mo) :', 12, 62, 120);
  DlgSize := DCtl(WC_ENTRYFIELD, Z(IStr(DMax)), WS_TABSTOP Or ES_AUTOSCROLL Or ES_MARGIN, 140, 62, 80, 20, ID_DSIZE);
  Dummy := WinSendMsg(DlgSize, EM_SETTEXTLIMIT, 7, 0);
  Dummy := WinSendMsg(DlgSize, EM_SETSEL, 0 Or (Length(IStr(DMax)) Shl 16), 0);
  Dummy := DLabel('(maximum : ' + IStr(DMax) + ' Mo)', 232, 62, W - 244);
  DGroup(12, 92, W - 24, 98, 'Syst'#138'me de fichiers pr'#130'vu');
  DRadio('HPFS (07h)', 28, 112, 128);
  DRadio('NTFS (07h)', 160, 112, 128);
  DRadio('FAT32 (0Ch)', 292, 112, 128);
  DRadio('FAT16 (06h)', 28, 136, 128);
  DRadio('FAT12 (01h)', 160, 136, 128);
  DlgHint := DLabel('', 28, 162, W - 56);
  DSetRadio(0);
  DlgHintUpdate;
  DlgAct := DCtl(WC_BUTTON, Z('Rendre la partition amor'#135'able (active)'), WS_TABSTOP Or WS_GROUP Or BS_AUTOCHECKBOX,
                 12, 200, W - 24, 20, ID_DACT);
  Gray(DlgAct);
  If BootDiskShown Then Dummy := WinEnableWindow(DlgAct, 0);
  DlgButtons;
  I := DlgRun(DlgSize);
  DlgClose;
  If I <> ID_OK Then Exit;
  If DSize >= DMax Then Cnt := MaxS Else Cnt := DSize * 2048;
  Case DFs Of
    0, 1 : T := $07;
    2 : T := $0C;
    3 : If A + Cnt > 1024 * 255 * 63 Then T := $0E Else T := $06;
  Else
    T := $01;
  End;
  MClr;
  MAddS('Une partition primaire de ' + MoText(Cnt) + ' (type ' + Hex2(T) + 'h, ' + FsName(DFs) + ') sera cr'#130#130'e sur le ' +
        DiskName + ', secteurs ' + IStr(A) + ' '#133' ' + IStr(A + Cnt - 1) + '.'#10#10);
  If NoTable Then
    MAddS('Ce disque n''a pas de table de partitions : une nouvelle table sera '#130'crite, avec le code d''amorce d''OS2-Zero.'#10#10);
  If DActive Then MAddS('Elle sera la partition amor'#135'able (active) du disque.'#10#10);
  MAddS(WriteNote + #10#10'Voulez-vous continuer ?');
  If MShow('Cr'#130'er une partition', MB_YESNO Or MB_QUERY) <> MBID_YES Then Exit;
  EType[Slot] := T; EStart[Slot] := A; ECount[Slot] := Cnt; EFlag[Slot] := 0; ENew[Slot] := True;
  If DActive Then
  Begin
    For I := 0 To 3 Do EFlag[I] := 0;
    EFlag[Slot] := $80;
  End;
  If NoTable Then
  Begin
    NoTable := False;
    WantCode := True;
  End;
  If Not Commit(A, RK_PRI) Then Exit;
  If Immediate Then
  Begin
    MClr;
    MAddS('La partition ' + IStr(Slot + 1) + ' a '#130't'#130' cr'#130#130'e : ' + MoText(Cnt) + ', type ' + Hex2(T) + 'h, secteurs ' +
          IStr(A) + ' '#133' ' + IStr(A + Cnt - 1) + '.'#10#10);
    MAddS('Les changements prennent effet imm'#130'diatement. La partition doit maintenant '#136'tre format'#130'e en ' + FsName(DFs) +
          ' : application Formatage (dossier Syst'#138'me OS2-Zero) ou commande FORMAT.');
    If FileExists('C:\FORMATER.EXE') Then
    Begin
      MAddS(#10#10'Voulez-vous lancer Formatage maintenant ?');
      If MShow('Cr'#130'er une partition', MB_YESNO Or MB_INFORMATION) = MBID_YES Then RunFormatter(-1);
    End
    Else Dummy := MShow('Cr'#130'er une partition', MB_OK Or MB_INFORMATION);
  End;
End;

Function LogicalCount(Start, Count : LongInt) : LongInt;
Var J, N : LongInt;
Begin
  N := 0;
  For J := 0 To NOLog - 1 Do
    If (OLStart[J] >= Start) And (OLStart[J] < Start + Count) Then Inc(N);
  LogicalCount := N;
End;

Procedure OpDelete;
Var R : TRow; S : String; J, N, L : LongInt;
Begin
  If Not HasSel Then Exit;
  R := Rows[SelRow];
  If R.Kind = RK_FREE Then
  Begin
    Info('Choisissez d''abord la partition '#133' supprimer, dans la barre ou dans la table.');
    Exit;
  End;
  If R.Kind = RK_LOG Then
  Begin
    Warn('Les partitions logiques sont affich'#130'es seulement : FDISKPM ne modifie que les quatre entr'#130'es principales ' +
         'de la table. Vous pouvez supprimer toute la partition '#130'tendue.');
    Exit;
  End;
  If Bare Then
  Begin
    Warn('Ce disque n''a pas de table de partitions : pour effacer ce volume, utilisez Disque > Initialiser la table.');
    Exit;
  End;
  If R.Prot Then
  Begin
    Fail('La ' + RowDesc(SelRow) + ' porte le syst'#138'me en service : elle ne peut pas '#136'tre supprim'#130'e.');
    Exit;
  End;
  MClr;
  MAddS('AVERTISSEMENT ! Les donn'#130'es de la ' + RowDesc(SelRow) + ' seront perdues.'#10#10);
  S := '';
  If R.Kind = RK_EXT Then
  Begin
    N := LogicalCount(R.Start, R.Count);
    If N > 0 Then MAddS('Les ' + IStr(N) + ' partition(s) logique(s) qu''elle contient seront perdues aussi.'#10#10);
    For J := 0 To NOLog - 1 Do
      If (OLStart[J] >= R.Start) And (OLStart[J] < R.Start + R.Count) Then
      Begin
        L := KDisk(4, DkNum[Cur], OLStart[J]);
        If L >= 0 Then S := S + Chr(65 + L) + ': ';
      End;
  End
  Else If R.Letter >= 0 Then S := Chr(65 + R.Letter) + ': ';
  If S <> '' Then
  Begin
    If Immediate Then MAddS('Unit'#130'(s) d'#130'mont'#130'e(s) avant l'''#130'criture : ' + S + #10#10)
    Else MAddS('Unit'#130'(s) d'#130'mont'#130'e(s) '#133' l''enregistrement : ' + S + #10#10);
  End;
  MAddS(WriteNote + #10#10'Supprimer la partition ?');
  If MShow('Supprimer la partition', MB_YESNO Or MB_WARNING) <> MBID_YES Then Exit;
  EType[R.Slot] := 0; EFlag[R.Slot] := 0; EStart[R.Slot] := 0; ECount[R.Slot] := 0; ENew[R.Slot] := False;
  If Not Commit(R.Start, RK_FREE) Then Exit;
  If Immediate Then
    Info('La partition ' + IStr(R.Slot + 1) + ' a '#130't'#130' supprim'#130'e. Les changements prennent effet imm'#130'diatement ; ' +
         'l''espace lib'#130'r'#130' peut recevoir une nouvelle partition.');
End;

Procedure OpActive;
Var R : TRow; I, Old : LongInt; Clear : Boolean;
Begin
  If Not HasSel Then Exit;
  R := Rows[SelRow];
  If (R.Kind <> RK_PRI) Or (R.Slot < 0) Then
  Begin
    Info('Seule une partition principale (entr'#130'es 1 '#133' 4 de la table) peut '#136'tre la partition amor'#135'able.');
    Exit;
  End;
  If R.Prot Or BootDiskShown Then
  Begin
    Fail('Le syst'#138'me en service a d'#130'marr'#130' de ce disque : sa partition amor'#135'able ne peut pas changer.');
    Exit;
  End;
  Clear := (EFlag[R.Slot] And $80) <> 0;
  MClr;
  If Clear Then
    MAddS('La ' + RowDesc(SelRow) + ' est d'#130'j'#133' la partition amor'#135'able du disque.'#10#10 +
          'Retirer l''indicateur (aucune partition active sur ce disque) ?'#10#10)
  Else
  Begin
    MAddS('La ' + RowDesc(SelRow) + ' deviendra la partition amor'#135'able (active) du ' + DiskName + '.'#10#10);
    Old := -1;
    For I := 0 To 3 Do
      If (I <> R.Slot) And (EType[I] <> 0) And ((EFlag[I] And $80) <> 0) Then Old := I;
    If Old >= 0 Then MAddS('La partition ' + IStr(Old + 1) + ' ne le sera plus.'#10#10);
  End;
  MAddS(WriteNote + #10#10'Voulez-vous continuer ?');
  If MShow('Partition amor'#135'able', MB_YESNO Or MB_QUERY) <> MBID_YES Then Exit;
  For I := 0 To 3 Do EFlag[I] := 0;
  If Not Clear Then EFlag[R.Slot] := $80;
  If Not Commit(R.Start, RK_PRI) Then Exit;
  If Immediate Then
  Begin
    If Clear Then Info('Aucune partition n''est plus amor'#135'able sur le ' + DiskName + '.')
    Else Info('La partition ' + IStr(R.Slot + 1) + ' est maintenant la partition amor'#135'able du ' + DiskName +
              '. Les changements prennent effet au prochain d'#130'marrage de l''ordinateur.');
  End;
End;

Procedure OpType;
Var R : TRow; I, K, W, H : LongInt;
Begin
  If Not HasSel Then Exit;
  R := Rows[SelRow];
  If R.Kind = RK_EXT Then
  Begin
    Warn('Le type d''une partition '#130'tendue ne peut pas '#136'tre chang'#130' : ses partitions logiques seraient perdues.');
    Exit;
  End;
  If (R.Kind <> RK_PRI) Or (R.Slot < 0) Then
  Begin
    Info('Choisissez une partition principale (entr'#130'es 1 '#133' 4 de la table).');
    Exit;
  End;
  If R.Prot Then
  Begin
    Fail('La ' + RowDesc(SelRow) + ' porte le syst'#138'me en service : son type ne peut pas changer.');
    Exit;
  End;
  W := 420; H := 304;
  If Not DlgOpen('Changer le type de la partition', W, H, DM_TYPE) Then Exit;
  Dummy := DLabel('Partition ' + IStr(R.Num) + ' (' + MoText(R.Count) + ') : type ' + TypeText(R.PType, R.Fs), 12, 10, W - 24);
  Dummy := DLabel('Types connus :', 12, 34, 200);
  DlgList := DCtl(WC_LISTBOX, 0, WS_TABSTOP, 12, 56, W - 24, 140, ID_DLIST);
  K := -1;
  For I := 0 To NTypes - 1 Do
  Begin
    Dummy := WinSendMsg(DlgList, LM_INSERTITEM, -1, Z(Hex2(TypeList[I]) + 'h   ' + TypeName(TypeList[I], '')));
    If TypeList[I] = R.PType Then K := I;
  End;
  Dummy := DLabel('Code (hexad'#130'cimal) :', 12, 208, 176);
  DlgCode := DCtl(WC_ENTRYFIELD, Z(Hex2(R.PType)), WS_TABSTOP Or ES_AUTOSCROLL Or ES_MARGIN, 196, 208, 56, 20, ID_DCODE);
  Dummy := WinSendMsg(DlgCode, EM_SETTEXTLIMIT, 4, 0);
  If K >= 0 Then Dummy := WinSendMsg(DlgList, LM_SELECTITEM, K, 1);
  Dummy := DLabel('Les donn'#130'es de la partition sont conserv'#130'es.', 12, 234, W - 24);
  DlgButtons;
  I := DlgRun(DlgList);
  DlgClose;
  If I <> ID_OK Then Exit;
  If DType = R.PType Then Exit;
  MClr;
  MAddS('Le type de la ' + RowDesc(SelRow) + ' passera '#133' ' + TypeText(DType, '') + '.'#10#10);
  MAddS('Les donn'#130'es ne sont pas modifi'#130'es ; un type qui ne correspond pas au syst'#138'me de fichiers peut ' +
        'emp'#136'cher le montage de la partition au d'#130'marrage.'#10#10);
  If R.Letter >= 0 Then MAddS('L''unit'#130' ' + Chr(65 + R.Letter) + ': reste mont'#130'e.'#10#10);
  MAddS(WriteNote + #10#10'Voulez-vous continuer ?');
  If MShow('Changer le type', MB_YESNO Or MB_QUERY) <> MBID_YES Then Exit;
  EType[R.Slot] := DType;
  If Not Commit(R.Start, RK_PRI) Then Exit;
  If Immediate Then
    Info('La partition ' + IStr(R.Slot + 1) + ' est maintenant de type ' + TypeText(DType, '') + '. Les changements prennent ' +
         'effet imm'#130'diatement.');
End;

Procedure OpMount;
Var R : TRow; I, Map, Cd, W, H, Rr, L : LongInt;
Begin
  If Not HasSel Then Exit;
  R := Rows[SelRow];
  If R.Letter >= 0 Then
  Begin
    Info('La partition est d'#130'j'#133' mont'#130'e sur l''unit'#130' ' + Chr(65 + R.Letter) + ':.');
    Exit;
  End;
  If (R.Kind = RK_FREE) Or (R.Kind = RK_EXT) Then
  Begin
    Info('Choisissez une partition principale ou logique.');
    Exit;
  End;
  If Not R.Orig Then
  Begin
    Warn('Cette partition n''est pas encore '#130'crite sur le disque : enregistrez d''abord les modifications.');
    Exit;
  End;
  Cd := 0; Map := 0;
  Dummy := DosQueryCurrentDisk(LongInt(@Cd), LongInt(@Map));
  DLetN := 0;
  For I := 3 To 25 Do
    If (Map And (1 Shl I)) = 0 Then
    Begin
      DLet[DLetN] := I;
      Inc(DLetN);
    End;
  If DLetN = 0 Then
  Begin
    Warn('Aucune lettre d''unit'#130' n''est libre.');
    Exit;
  End;
  W := 420; H := 168;
  If Not DlgOpen('Monter la partition', W, H, DM_MOUNT) Then Exit;
  Dummy := DLabel('Partition ' + IStr(R.Num) + ' du ' + DiskName + ' : ' + MoText(R.Count) + ', ' + TypeText(R.PType, R.Fs),
                  12, 10, W - 24);
  Dummy := DLabel('Lettre d''unit'#130' :', 12, 42, 140);
  DlgCombo := DCtl(WC_COMBOBOX, 0, WS_TABSTOP Or CBS_DROPDOWNLIST, 160, 42, 80, 20, ID_DCOMBO);
  For I := 0 To DLetN - 1 Do Dummy := WinSendMsg(DlgCombo, LM_INSERTITEM, -1, Z(Chr(65 + DLet[I]) + ':'));
  Dummy := WinSendMsg(DlgCombo, LM_SELECTITEM, 0, 1);
  Dummy := WinSetWindowText(DlgCombo, Z(Chr(65 + DLet[0]) + ':'));
  Dummy := DLabel('Pilote choisi par le noyau : HPFS, NTFS ou FAT32.', 12, 76, W - 24);
  DlgButtons;
  I := DlgRun(DlgCombo);
  DlgClose;
  If I <> ID_OK Then Exit;
  DkPar[0] := R.Start; DkPar[1] := R.Count; DkPar[2] := DLetter;
  Rr := KDisk(21, DkNum[Cur], LongInt(@DkPar));
  L := DkPar[2];  { DkPar sert aussi a BuildRows }
  BuildRows;
  SetSelBy(R.Start, R.Kind);
  Redraw;
  If (Rr = 0) And (L >= 0) Then
  Begin
    MClr;
    MAddS('La partition est mont'#130'e sur l''unit'#130' ' + Chr(65 + L) + ': (pilote ' + LetterFs(L) + ').');
    If L <> DLetter Then MAddS(#10#10'La lettre ' + Chr(65 + DLetter) + ': '#130'tait prise.');
    Dummy := MShow('Monter la partition', MB_OK Or MB_INFORMATION);
  End
  Else
  Begin
    If Rr = 0 Then Rr := 31;
    Fail('La partition n''a pas pu '#136'tre mont'#130'e : ' + ErrText(Rr) + '.');
  End;
End;

Procedure OpUnmount;
Var R : TRow; Rr : LongInt;
Begin
  If Not HasSel Then Exit;
  R := Rows[SelRow];
  If R.Letter < 0 Then
  Begin
    Info('Cette partition n''est pas mont'#130'e.');
    Exit;
  End;
  If (R.Letter = 2) Or R.Prot Then
  Begin
    Fail('L''unit'#130' ' + Chr(65 + R.Letter) + ': porte le syst'#138'me en service : elle ne peut pas '#136'tre d'#130'mont'#130'e.');
    Exit;
  End;
  MClr;
  MAddS('La ' + RowDesc(SelRow) + ' sera d'#130'mont'#130'e, apr'#138's l'''#130'criture ');
  MAddS('des tampons. Les programmes qui y ont des fichiers ouverts ne pourront plus les lire.'#10#10'Voulez-vous continuer ?');
  If MShow('D'#130'monter', MB_YESNO Or MB_QUERY) <> MBID_YES Then Exit;
  Dummy := KDisk(8, 0, 0);
  Rr := KDisk(6, DkNum[Cur], R.Start);
  BuildRows;
  SetSelBy(R.Start, R.Kind);
  Redraw;
  If Rr <> 0 Then Fail('L''unit'#130' n''a pas pu '#136'tre d'#130'mont'#130'e : ' + ErrText(Rr) + '.')
  Else Info('L''unit'#130' ' + Chr(65 + R.Letter) + ': a '#130't'#130' d'#130'mont'#130'e.');
End;

Procedure OpFormat;
Begin
  If Not HasSel Then Exit;
  If Pending Then
  Begin
    Warn('Enregistrez d''abord les modifications de la table (Options > Enregistrer les modifications).');
    Exit;
  End;
  If Rows[SelRow].Prot Then
  Begin
    Fail('La partition du syst'#138'me en service ne peut pas '#136'tre format'#130'e.');
    Exit;
  End;
  RunFormatter(Rows[SelRow].Letter);
End;

Procedure OpInit;
Var I : LongInt; S : String;
Begin
  If NDsk = 0 Then Exit;
  If Not CanInit Then
  Begin
    Fail('Le syst'#138'me en service a d'#130'marr'#130' de ce disque : sa table de partitions ne peut pas '#136'tre r'#130'initialis'#130'e.');
    Exit;
  End;
  S := '';
  For I := 0 To NRow - 1 Do
    If Rows[I].Letter >= 0 Then S := S + Chr(65 + Rows[I].Letter) + ': ';
  MClr;
  MAddS('AVERTISSEMENT ! Une nouvelle table de partitions vide sera '#130'crite sur le ' + DiskName + ' (' + DkModel[Cur] + ', ' +
        SizeText(DkSecs[Cur]) + '), avec le code d''amorce d''OS2-Zero.'#10#10);
  MAddS('TOUTES les partitions de ce disque et TOUTES leurs donn'#130'es seront perdues.'#10#10);
  If S <> '' Then MAddS('Unit'#130'(s) d'#130'mont'#130'e(s) : ' + S + #10#10);
  MAddS(WriteNote + #10#10'Initialiser la table ?');
  If MShow('Initialiser la table', MB_YESNO Or MB_WARNING) <> MBID_YES Then Exit;
  For I := 0 To 3 Do
  Begin
    EFlag[I] := 0; EType[I] := 0; EStart[I] := 0; ECount[I] := 0; ENew[I] := False;
  End;
  Bare := False;
  NoTable := False;
  WantCode := True;
  If Not Commit(0, RK_FREE) Then Exit;
  If Immediate Then
    Info('La table de partitions du ' + DiskName + ' a '#130't'#130' r'#130'initialis'#130'e. Cr'#130'ez maintenant les partitions ' +
         '(Partition > Cr'#130'er une partition).');
End;

{ Resume des changements en attente (mode differe) }
Procedure AddSummary;
Var I : LongInt;
Begin
  If WantCode Then MAddS('- nouvelle table (code d''amorce d''OS2-Zero)'#10);
  For I := 0 To 3 Do
    If SlotChanged(I) Then
    Begin
      MAddS('- entr'#130'e ' + IStr(I + 1) + ' : ');
      If EType[I] = 0 Then MAddS('supprim'#130'e (' + TypeText(OType[I], '') + ', ' + MoText(OCount[I]) + ')')
      Else If ENew[I] Or Not SlotOrig(I) Then MAddS('cr'#130#130'e (' + TypeText(EType[I], '') + ', ' + MoText(ECount[I]) + ')')
      Else
      Begin
        If EType[I] <> OType[I] Then MAddS('type ' + Hex2(OType[I]) + 'h -> ' + Hex2(EType[I]) + 'h ');
        If EFlag[I] <> OFlag[I] Then
        Begin
          If (EFlag[I] And $80) <> 0 Then MAddS('amor'#135'able') Else MAddS('plus amor'#135'able');
        End;
      End;
      MAddS(#10);
    End;
End;

Function SaveNow(Ask0 : Boolean) : Boolean;
Var R, St, Kd : LongInt;
Begin
  SaveNow := False;
  If Not Pending Then Exit;
  If Ask0 Then
  Begin
    MClr;
    MAddS('Le secteur de partition (MBR) du ' + DiskName + ' sera r'#130#130'crit :'#10#10);
    AddSummary;
    MAddS(#10'Les donn'#130'es des partitions supprim'#130'es seront perdues.'#10#10'Enregistrer les modifications ?');
    If MShow('Enregistrer les modifications', MB_YESNO Or MB_WARNING) <> MBID_YES Then Exit;
  End;
  St := 0; Kd := RK_FREE;
  If HasSel Then
  Begin
    St := Rows[SelRow].Start; Kd := Rows[SelRow].Kind;
  End;
  R := SaveTable;
  If R <> 0 Then
  Begin
    Fail('Le secteur de partition du ' + DiskName + ' n''a pas pu '#136'tre '#130'crit : ' + ErrText(R) + '.');
    Exit;
  End;
  Reload(St, Kd);
  Info('Les modifications ont '#130't'#130' enregistr'#130'es. Les changements prennent effet imm'#130'diatement ; les nouvelles ' +
       'partitions doivent '#136'tre format'#130'es (application Formatage ou commande FORMAT).');
  SaveNow := True;
End;

Procedure OpSave;
Begin
  If Not Pending Then
  Begin
    Info('Aucune modification '#133' enregistrer.');
    Exit;
  End;
  Dummy := Ord(SaveNow(True));
End;

Procedure OpUndo;
Var St, Kd : LongInt;
Begin
  If Not Pending Then Exit;
  If Ask('Abandonner les modifications non enregistr'#130'es du ' + DiskName + ' ?', 'Annuler les modifications',
         MB_YESNO Or MB_QUERY) <> MBID_YES Then Exit;
  St := 0; Kd := RK_FREE;
  If HasSel Then
  Begin
    St := Rows[SelRow].Start; Kd := Rows[SelRow].Kind;
  End;
  Reload(St, Kd);
End;

{ Modifications en attente : enregistrer, abandonner ou annuler (faux) }
Function AskPending : Boolean;
Var R : LongInt;
Begin
  AskPending := True;
  If Not Pending Then Exit;
  MClr;
  MAddS('Les modifications du ' + DiskName + ' ne sont pas enregistr'#130'es :'#10#10);
  AddSummary;
  MAddS(#10'Les enregistrer maintenant (Oui) ou les abandonner (Non) ?');
  R := MShow('Partitionnement des disques', MB_YESNOCANCEL Or MB_WARNING);
  If R = MBID_YES Then AskPending := SaveNow(False)
  Else If R = MBID_NO Then
  Begin
    ReadDisk;
    BuildRows;
  End
  Else AskPending := False;
End;

Procedure OpProps;
Var R : TRow; S : String;
Function Chs(L : LongInt) : String;
Begin
  If L Div (255 * 63) > 1023 Then Chs := '1023/254/63 (au-del'#133' de la limite CHS)'
  Else Chs := IStr(L Div (255 * 63)) + '/' + IStr((L Div 63) Mod 255) + '/' + IStr(L Mod 63 + 1);
End;
Begin
  If Not HasSel Then Exit;
  R := Rows[SelRow];
  MClr;
  Case R.Kind Of
    RK_FREE : S := 'espace libre';
    RK_EXT : S := 'entr'#130'e ' + IStr(R.Slot + 1) + ' de la table, partition '#130'tendue';
    RK_LOG : S := 'partition logique ' + IStr(R.Num);
  Else
    If R.Slot < 0 Then S := 'volume sans table de partitions'
    Else S := 'entr'#130'e ' + IStr(R.Slot + 1) + ' de la table, partition primaire';
  End;
  MAddS(DiskTitle + #10 + S + #10#10);
  If R.Kind <> RK_FREE Then
  Begin
    If Not Bare Then MAddS('Type : ' + TypeText(R.PType, R.Fs) + #10);
    If R.Fs <> '' Then MAddS('Syst'#138'me de fichiers : ' + R.Fs + #10)
    Else If R.Orig And (R.Kind <> RK_EXT) Then MAddS('Syst'#138'me de fichiers : non reconnu (partition non format'#130'e ?)'#10);
    If R.Lbl <> '' Then MAddS('Nom du volume : ' + R.Lbl + #10);
    If R.Letter >= 0 Then MAddS('Unit'#130' : ' + Chr(65 + R.Letter) + ':'#10)
    Else If R.Kind <> RK_EXT Then MAddS('Unit'#130' : non mont'#130'e'#10);
    If (R.Flag And $80) <> 0 Then MAddS('Etat : amor'#135'able (active)'#10);
  End;
  MAddS('D'#130'but : secteur ' + IStr(R.Start) + ' (CHS ' + Chs(R.Start) + ')'#10);
  MAddS('Fin : secteur ' + IStr(R.Start + R.Count - 1) + ' (CHS ' + Chs(R.Start + R.Count - 1) + ')'#10);
  MAddS('Taille : ' + IStr(R.Count) + ' secteurs (' + SizeText(R.Count) + ')'#10);
  If R.Prot Then MAddS(#10'Partition d''amor'#135'age du syst'#138'me en service : prot'#130'g'#130'e.');
  If R.Changed Then MAddS(#10'Modification non enregistr'#130'e.');
  Dummy := MShow('Propri'#130't'#130's', MB_OK Or MB_INFORMATION);
End;

Procedure OpDiskInfo;
Var I, N : LongInt; Code : Boolean;
Begin
  If (Cur < 0) Or (Cur >= NDsk) Then Exit;
  MClr;
  MAddS(DiskTitle + #10#10);
  MAddS('Mod'#138'le : ' + DkModel[Cur] + #10);
  MAddS('Bus : ' + BusName(DkBase[Cur]) + ' (num'#130'ro ' + IStr(DkNum[Cur]) + ' pour le noyau)'#10);
  MAddS('Capacit'#130' : ' + IStr(DkSecs[Cur]) + ' secteurs de 512 octets (' + SizeText(DkSecs[Cur]) + ')'#10);
  MAddS('G'#130'om'#130'trie des champs CHS : 255 t'#136'tes, 63 secteurs par piste'#10#10);
  If Bare Then MAddS('Table : aucune, volume ' + BareFs + ' sur tout le disque'#10)
  Else If NoTable Then MAddS('Table : aucune (secteur 0 sans table de partitions valable)'#10)
  Else
  Begin
    N := 0;
    For I := 0 To 3 Do
      If EType[I] <> 0 Then Inc(N);
    MAddS('Table : MBR, ' + IStr(N) + ' entr'#130'e(s) sur 4 occup'#130'e(s), ' + IStr(NOLog) + ' partition(s) logique(s)'#10);
    MAddS('Signature du disque : ' + Hex8(RdL(LongInt(@Mbr) + 440)) + #10);
    Code := False;
    For I := 0 To 439 Do
      If Mbr[I] <> 0 Then Code := True;
    If Code Then MAddS('Code d''amorce : pr'#130'sent'#10) Else MAddS('Code d''amorce : absent'#10);
  End;
  If BootDiskShown Then MAddS(#10'Le syst'#138'me en service a d'#130'marr'#130' de ce disque (partition prot'#130'g'#130'e).');
  Dummy := MShow('Propri'#130't'#130's du disque', MB_OK Or MB_INFORMATION);
End;

Procedure ShowHelp;
Begin
  MClr;
  MAddS('FDISKPM montre et modifie la table des partitions (MBR) des disques durs.'#10#10);
  MAddS('1. Choisissez le disque (liste ou menu Disque).'#10);
  MAddS('2. Choisissez une partition ou un espace libre : clic dans la barre ou dans la table, bouton 2 : menu ' +
        'contextuel.'#10);
  MAddS('3. Menu Partition : Cr'#130'er, Supprimer, Rendre amor'#135'able, Changer le type, Monter, D'#130'monter.'#10#10);
  MAddS('Options > Appliquer chaque changement aussit'#147't ; sinon, les changements (*) sont '#130'crits par ' +
        'Options > Enregistrer les modifications.'#10#10);
  MAddS('Seules les 4 entr'#130'es primaires sont modifi'#130'es (logiques : affichage et montage). Alignement sur ' +
        '1 Mo ; formatez ensuite avec Formatage ou FORMAT.'#10#10);
  MAddS('Le syst'#138'me en service est prot'#130'g'#130' ; une partition mont'#130'e est d'#130'mont'#130'e avant d'''#136'tre ' +
        'supprim'#130'e.'#10#10);
  MAddS('Touches : Inser cr'#130'er, Suppr supprimer, Entr'#130'e propri'#130't'#130's, F5 actualiser, F3 quitter.');
  Dummy := MShow('Aide de Partitionnement des disques', MB_OK Or MB_INFORMATION);
End;

Procedure ShowAbout;
Begin
  MClr;
  MAddS('Partitionnement des disques - FDISKPM'#10'pour OS2-Zero, version 1.0'#10#10);
  MAddS('Cr'#130'e, supprime et modifie les partitions des disques durs (table MBR), avec l''allure d''OS/2 Warp.'#10#10);
  MAddS('Logique des partitions inspir'#130'e du FDISK de MSDOS-0.'#10#10);
  MAddS('Logiciel libre sous licence MIT.'#10);
  MAddS('Sylvain Maltais'#10'support@gladir.com'#10'https://www.gladir.com/os2-0');
  Dummy := MShow('Informations sur le produit', MB_OK Or MB_INFORMATION);
End;

{ ==================================================================== }
{ Fenetre principale                                                   }
{ ==================================================================== }

Procedure FillDisks;
Var K : LongInt;
Begin
  Filling := True;
  Dummy := WinSendMsg(HDisks, LM_DELETEALL, 0, 0);
  For K := 0 To NDsk - 1 Do
    Dummy := WinSendMsg(HDisks, LM_INSERTITEM, -1, Z('Disque ' + IStr(K + 1) + '   ' + Pad(Shorten(DkModel[K], 34), 34) +
                        PadL(SizeText(DkSecs[K]), 10) + '   ' + BusName(DkBase[K])));
  If Cur >= 0 Then Dummy := WinSendMsg(HDisks, LM_SELECTITEM, Cur, 1);
  Filling := False;
End;

{ Ligne choisie a l'ouverture d'un disque : la premiere partition }
Function FirstPart : LongInt;
Var I, R : LongInt;
Begin
  R := -1;
  For I := NRow - 1 DownTo 0 Do
    If Rows[I].Kind <> RK_FREE Then R := I;
  If (R < 0) And (NRow > 0) Then R := 0;
  FirstPart := R;
End;

Procedure SelectDisk(K : LongInt);
Begin
  If (K < 0) Or (K >= NDsk) Then Exit;
  If K <> Cur Then
  Begin
    If Not AskPending Then
    Begin
      FillDisks;
      Exit;
    End;
    Cur := K;
  End;
  ReadDisk;
  BuildRows;
  TopRow := 0;
  SelRow := FirstPart;
  FillDisks;
  Redraw;
End;

Procedure SelectRow(K : LongInt);
Begin
  If NRow = 0 Then Exit;
  If K < 0 Then K := 0;
  If K >= NRow Then K := NRow - 1;
  SelRow := K;
  EnsureVisible;
  SyncUI;
  Refresh;
End;

Procedure DoRefresh;
Var St, Kd : LongInt;
Begin
  If Not AskPending Then Exit;
  St := 0; Kd := RK_FREE;
  If HasSel Then
  Begin
    St := Rows[SelRow].Start; Kd := Rows[SelRow].Kind;
  End;
  Reload(St, Kd);
End;

{ Ligne sous le point (X, Y) : barre ou table (-1 : aucune) }
Function HitRow(X, Y : LongInt) : LongInt;
Var I, R, X1, X2 : LongInt;
Begin
  R := -1;
  If (X >= BX1) And (X <= BX2) And (Y >= BY) And (Y < BY + BH) Then
  Begin
    For I := 0 To NRow - 1 Do
      If Rows[I].Kind <> RK_LOG Then
      Begin
        SegX(I, X1, X2);
        If (X >= X1) And (X <= X2) Then R := I;
      End;
    If (Y >= BY + 5) And (Y <= BY + BH - 6) Then
      For I := 0 To NRow - 1 Do
        If Rows[I].Kind = RK_LOG Then
        Begin
          SegX(I, X1, X2);
          If (X >= X1) And (X <= X2) Then R := I;
        End;
  End
  Else If (X >= 16) And (X <= 591) And (Y >= RY) And (Y < RY + VisRows * 16) Then
  Begin
    I := TopRow + (Y - RY) Div 16;
    If I < NRow Then R := I;
  End;
  HitRow := R;
End;

Procedure Command(Id : LongInt);
Begin
  Case Id Of
    cmRefresh, ID_BREFRESH : DoRefresh;
    cmQuit : Dummy := WinPostMsg(Client, WM_CLOSE, 0, 0);
    cmInit : OpInit;
    cmDiskInfo : OpDiskInfo;
    cmCreate, ID_BCREATE : OpCreate;
    cmDelete, ID_BDELETE : OpDelete;
    cmActive, ID_BACTIVE : OpActive;
    cmType, ID_BTYPE : OpType;
    cmMount : OpMount;
    cmUnmount : OpUnmount;
    cmFormat : OpFormat;
    cmProps : OpProps;
    cmImmediate :
      Begin
        If Not Immediate Then
        Begin
          If AskPending Then Immediate := True;
        End
        Else Immediate := False;
        Redraw;
      End;
    cmSave : OpSave;
    cmUndo : OpUndo;
    cmHelp, ID_BHELP : ShowHelp;
    cmAbout : ShowAbout;
  Else
    If (Id >= cmDisk0) And (Id < cmDisk0 + NDsk) Then SelectDisk(Id - cmDisk0);
  End;
End;

Function KeyChar(Mp1, Mp2 : LongInt) : Boolean;
Var Fl, Vk : LongInt;
Begin
  KeyChar := True;
  Fl := Lo16(Mp1); Vk := Hi16(Mp2);
  If ((Fl And KC_KEYUP) <> 0) Or ((Fl And KC_VIRTUALKEY) = 0) Then
  Begin
    KeyChar := False;
    Exit;
  End;
  Case Vk Of
    VK_UP : SelectRow(SelRow - 1);
    VK_DOWN : SelectRow(SelRow + 1);
    VK_HOME : SelectRow(0);
    VK_END : SelectRow(NRow - 1);
    VK_PAGEUP : SelectRow(SelRow - VisRows);
    VK_PAGEDOWN : SelectRow(SelRow + VisRows);
    VK_INSERT : OpCreate;
    VK_DELETE : OpDelete;
    VK_ENTER, VK_NEWLINE : OpProps;
    VK_F1 : ShowHelp;
    VK_F3 : Dummy := WinPostMsg(Client, WM_CLOSE, 0, 0);
    VK_F5 : DoRefresh;
  Else
    KeyChar := False;
  End;
End;

Function MainProc(H, Msg0, Mp1, Mp2 : LongInt) : LongInt;
Var K : LongInt;
Begin
  MainProc := 0;
  Case Msg0 Of
    WM_PAINT : PaintAll(H);
    WM_COMMAND : Command(Lo16(Mp1));
    WM_CONTROL :
      If (Lo16(Mp1) = ID_DISKS) And (Hi16(Mp1) = LN_SELECT) And Not Filling Then
      Begin
        K := WinSendMsg(HDisks, LM_QUERYSELECTION, -1, 0);
        If (K >= 0) And (K < NDsk) And (K <> Cur) Then SelectDisk(K);
      End;
    WM_BUTTON1DOWN, WM_BUTTON1DBLCLK, WM_BUTTON2DOWN :
      Begin
        Dummy := WinSetFocus(HWND_DESKTOP, H);
        K := HitRow(Lo16(Mp1), CH - 1 - Hi16(Mp1));
        If K >= 0 Then
        Begin
          If K <> SelRow Then SelectRow(K);
          If Msg0 = WM_BUTTON1DBLCLK Then
          Begin
            If Rows[K].Kind = RK_FREE Then OpCreate Else OpProps;
          End
          Else If Msg0 = WM_BUTTON2DOWN Then ContextMenu(Lo16(Mp1), Hi16(Mp1));
        End;
        MainProc := 1;
      End;
    WM_CHAR :
      If Not KeyChar(Mp1, Mp2) Then MainProc := WinDefWindowProc(H, Msg0, Mp1, Mp2) Else MainProc := 1;
    WM_CLOSE :
      If AskPending Then Dummy := WinPostMsg(H, WM_QUIT, 0, 0);
  Else
    MainProc := WinDefWindowProc(H, Msg0, Mp1, Mp2);
  End;
End;

{ Controles de PM de la fenetre (coordonnees depuis le haut) }
Function Ctl(Cls, Txt : LongInt; Style, X, Y, W, H, Id : LongInt) : LongInt;
Begin
  Ctl := WinCreateWindow(Client, Cls, Txt, WS_VISIBLE Or Style, X, CH - Y - H, W, H, Client, HWND_TOP, Id, 0, 0);
End;

Procedure CreateControls;
Const Lb : Array[0..5] Of String[14] = ('~Cr'#130'er...', '~Supprimer', '~Amor'#135'able', '~Type...', 'A~ctualiser', 'Aide');
Var I : LongInt;
Begin
  HDisks := Ctl(WC_LISTBOX, 0, WS_TABSTOP, 12, 22, 584, 52, ID_DISKS);
  For I := 0 To 5 Do
    HBtn[I] := Ctl(WC_BUTTON, Z(Lb[I]), WS_TABSTOP Or BS_PUSHBUTTON, 12 + I * 98, BtnY, 90, 26, ID_BCREATE + I);
End;

Var
  Fl, K, Sw, Sh, Fw, Fh : LongInt;
  Rc : Array[0..3] Of LongInt;
  S : String;
  ShowUsage : Boolean;

BEGIN
  Hab := 0; Frame := 0; Client := 0; MenuH := 0; CtxMenu := 0; DlgFr := 0; DlgCl := 0; DlgReg := False;
  Filling := False; Immediate := True; Pending := False;
  NRow := 0; SelRow := -1; TopRow := 0;
  ShowUsage := False;
  K := 0;
  For Fl := 1 To ParamCount Do
  Begin
    S := ParamStr(Fl);
    If (S = '/?') Or (S = '-?') Then ShowUsage := True
    Else If ParseDec(S) > 0 Then K := ParseDec(S);
  End;
  ScanDisks;
  Cur := -1;
  If NDsk > 0 Then
  Begin
    Cur := 0;
    If (K >= 1) And (K <= NDsk) Then Cur := K - 1;
  End;
  ReadDisk;
  BuildRows;
  SelRow := FirstPart;
  Hab := WinInitialize(0);
  Hmq := WinCreateMsgQueue(Hab, 64);
  Dummy := WinRegisterClass(Hab, Z('FdiskPmMain'), LongInt(@MainProc), 0, 0);
  Fl := FCF_TITLEBAR Or FCF_SYSMENU Or FCF_MINBUTTON Or FCF_DLGBORDER Or FCF_TASKLIST;
  Frame := WinCreateStdWindow(HWND_DESKTOP, 0, LongInt(@Fl), Z('FdiskPmMain'), Z2('Partitionnement des disques - FDISKPM'),
                              0, 0, 0, LongInt(@Client));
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
  FillDisks;
  SyncUI;
  Dummy := WinSetFocus(HWND_DESKTOP, Client);
  If NDsk = 0 Then Warn('Aucun disque dur n''a '#130't'#130' trouv'#130' : rien '#133' partitionner.');
  If ShowUsage Then
    Info('FDISKPM [n]'#10#10'  n  num'#130'ro du disque dur choisi au d'#130'marrage (1 = premier disque)');
  While WinGetMsg(Hab, LongInt(@Qmsg), 0, 0, 0) <> 0 Do Dummy := WinDispatchMsg(Hab, LongInt(@Qmsg));
  Dummy := WinDestroyWindow(Frame);
END.
