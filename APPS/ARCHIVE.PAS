{ @author: Sylvain Maltais (support@gladir.com)
  @created: 2026
  @website(https://www.gladir.com/os2-0)
  @abstract(Target: OS2PC -COS2)
  @description: ARCHIVE - Archive compresse : gestionnaire d'archives
  (ZIP, ARJ, LZH, ARC, ZOO, GZIP, TAR, TAR.GZ, BZIP2, COMPRESS, XZ, PAK,
  TAR.BZ2, CPIO) a la maniere de WinZip ou 7-Zip, dans Presentation Manager.
}

{ ARCHIVE.PAS est fait de trois parties, delimitees par des commentaires :

  - le MOTEUR : lecture des catalogues, decompression, essai (CRC),
    extraction, compression et reecriture des archives. Il n'appelle ni PM
    ni l'ecran : l'interface l'appelle dans un fil de travail et lit la
    progression (ArcProgDone, ArcProgName...) a la minuterie ; ArcCancel
    l'arrete au plus tard au bloc de 64 Ko suivant ;
  - la LIGNE DE COMMANDE : ARCHIVE /L, /X, /T, /A, /D et /TEST (essai
    automatique de tous les formats ; sortie sur COM1 et dans
    C:\ARCHIVE.LOG) ;
  - l'INTERFACE Presentation Manager.

  Formats et methodes du moteur (L = lecture, E = ecriture) :
    ZIP     L : stocke, Shrink, Reduce 1-4, Implode, Deflate, Deflate64,
                BZip2, LZMA, chiffrement traditionnel PKWARE, ZIP64 simple
            E : stocke, Deflate (niveaux 1, 6, 9), chiffrement PKWARE
    ARJ     L : methodes 0 a 4      E : 0, 1 (Huffman statique) et 4
    LZH     L : lh0, lh1, lh4 a lh7, lzs, lz4, lz5, lhd ; en-tetes de
                niveau 0, 1 et 2   E : lh0, lh5, lh7 (en-tete de niveau 2)
    ARC     L : methodes 1 a 9 (stocke, RLE90, squeeze, crunch ancien et
                nouveau, squash)   E : stocke, RLE90, crunch (le plus petit)
    ZOO     L : methodes 0, 1 (LZW) et 2 (LZH), ZOO 2.x
            E : methodes 0, 1 et 2
    GZIP    L/E (plusieurs membres en lecture)
    TAR     L/E (ustar, noms longs GNU et pax en lecture, v7)
    TAR.GZ, TAR.BZ2 : par un TAR temporaire
    BZIP2   L/E   COMPRESS (.Z) L/E (LZW 9 a 16 bits)
    XZ      L/E (LZMA2, controle CRC-32 ou CRC-64) ; .LZMA en lecture
    PAK     L/E (format UPAK d'OS2-Zero)   CPIO L (newc, crc, odc)

  Noms de fichiers : OS2-Zero est en page de code 850 ; les noms UTF-8
  (ZIP avec le drapeau 11 ou le champ de nom Unicode d'Info-ZIP, ZIP faits
  sous Unix, TAR, CPIO) sont convertis a la lecture, et les TAR sont
  ecrits en UTF-8. Les autres formats (ZIP, ARJ, LZH, ARC, ZOO) gardent
  la page de code du DOS, comme leurs outils d'origine.

  Origine des parties :
    - Shrink, Reduce, Implode, lecture des ZIP : UNZIP.PAS d'OS2-Zero ;
    - Deflate (compression) : la zlib portee en Pascal de TOOLS/MKZEXE.PAS
      (et APPS/ANYMP4.PAS) d'OS2-Zero ; Inflate ecrit d'apres la RFC 1951 ;
    - ARJ (methodes 1 a 4) : ARJ.PAS d'OS2-Zero ;
    - lh1 (Huffman adaptatif) : LHICE.PAS d'OS2-Zero ; lh4 a lh7 (Huffman
      statique par blocs), lzs, lz5, ZOO, ARC (RLE90, squeeze, crunch,
      squash) et COMPRESS : ecrits d'apres les descriptions publiques des
      formats ;
    - GZIP, TAR, BZIP2, XZ/LZMA, CPIO : d'apres GZIP.PAS, GUNZIP.PAS,
      TAR.PAS, BZIP2.PAS, XZ.PAS et CPIO.PAS du depot LINUX-0 de l'auteur
      (ici en flux, par tampons de 64 Ko) ;
    - PAK : le format de TOOLS/MKPAK.PAS et UNPACK.PAS d'OS2-Zero.

  Memoire : les grands tampons (64 Ko d'entree, de sortie, d'archive et de
  source ; fenetres ; tables LZW ; blocs BZIP2 ; dictionnaire LZMA) sont
  pris par GetMem (BZIP2 au niveau maximal : blocs de 900 Ko, environ
  17 Mo pendant la compression ; XZ : dictionnaire limite a la taille des
  donnees). Les donnees statiques font environ 480 Ko, dont 256 Ko pour
  ArcAddList (1024 chaines). Au-dela de 8192 entrees, le catalogue est
  partiel (AE_MEM) et l'archive n'est plus modifiable. Les
  archives modifiees sont ecrites dans un fichier temporaire du meme
  repertoire qui remplace l'original a la fin : une erreur ou une
  annulation ne l'abime jamais.

  Le moteur et la ligne de commande se compilent aussi avec Free Pascal
  sous Linux pour les essais d'interoperabilite :
      fpc -Mtp -O1 APPS/ARCHIVE.PAS
  (le source passe lui-meme en mode FPC : le champ Packed du catalogue
  est un mot reserve de Free Pascal, ecrit &Packed). La directive IFDEF OS2PC separe
  les entrees-sorties DOSCALLS d'OS2-Zero de celles de Linux (BaseUnix).
}

{ Archive compresse
  =================

  Syntaxe : ARCHIVE [nom]
            ARCHIVE /ADD element... | /ADD @liste
            ARCHIVE /EXTRACT archive
            ARCHIVE /HERE archive
            ARCHIVE /CHECK archive

    nom        une archive (ouverte comme un dossier) ou un dossier (la
               fenetre s'y place) ; sans nom : le dossier courant
    /ADD       boite "Ajouter a l'archive" pour ces fichiers ou dossiers
               (chemins complets) ; @liste : fichier texte d'un chemin par
               ligne, lu puis supprime (l'Explorateur l'ecrit dans
               C:\ARCADD.LST quand la selection est longue) ; nom propose :
               le dossier du premier element + son nom sans extension +
               l'extension du format par defaut
    /EXTRACT   boite "Extraire" (destination proposee : le dossier de
               l'archive + le nom de l'archive sans extension)
    /HERE      extrait sans boite dans ce meme dossier
    /CHECK     teste toute l'archive et donne le resultat
    Avec /ADD, /EXTRACT, /HERE et /CHECK la fenetre principale n'apparait
    pas : seulement les boites, la progression et le message de fin ; le
    programme se ferme ensuite. Ce sont les commandes du menu contextuel
    d'une archive dans l'Explorateur OS2-Zero (Visualiser l'archive,
    Decompresser ici, Decompresser..., Tester l'archive, Ajouter a
    l'archive...).

  Le fichier a trois parties (un seul source, rien d'inclus) :
    - MOTEUR : lecture du catalogue, compression, decompression, essai,
      suppression (fonctions Arc*) ; aucune fonction de PM, aucun
      affichage : il tourne dans un fil de travail ;
    - LIGNE DE COMMANDE : les options de la console (CliMain) ;
    - INTERFACE : la fenetre de Presentation Manager (PmMain).

  Fenetre (640 x 450 au depart, redimensionnable, lisible en VGA 16
  couleurs)
  ------------------------------------------------------------------
  - Menus d'OS/2 : Fichier, Edition, Affichage, Commandes, Options, Aide
    (mnemoniques et raccourcis a droite).
  - Barre d'outils : Ajouter, Extraire, Tester, Copier, Deplacer,
    Supprimer, Informations (icones dessinees, boutons en relief,
    enfonces au clic, grises quand l'action est impossible).
  - Barre d'adresse : bouton "dossier parent" et champ de l'emplacement
    (ex. C:\DOCS\SOURCES.ZIP\SRC\LIB) ; Entree dans le champ : aller a cet
    emplacement (dossier, archive, ou dossier dans une archive).
  - Liste en colonnes : Lecteurs (Nom, Type, Taille, Libre), dossier
    (Nom, Taille, Modifie, Attributs) ou archive (Nom, Taille, Compresse,
    Taux, Modifie, Methode, CRC) ; un clic sur un en-tete trie (second
    clic : ordre inverse) ; selection multiple (clic, Ctrl+clic, Maj+clic,
    Espace, Inser, Ctrl+A, +, *) ; double-clic ou Entree : entrer dans un
    dossier, ouvrir une archive comme un dossier, ou (dans une archive)
    extraire le fichier dans C:\TEMP\ARCVIEW puis l'ouvrir avec son
    programme ; Retour arriere : dossier parent ; bouton 2 : menu
    contextuel.
  - Barre d'etat : objets selectionnes, taille de la selection, total,
    date de l'element courant.
  - Options gardees dans C:\ARCHIVE.INI (format et niveau par defaut,
    demander avant de remplacer, tri, barres).

  Fonctionnement : pas de souris figee
  ------------------------------------
  Un programme de PM n'est pas preempte : les longues operations du
  moteur (ouverture d'une grosse archive, compression, extraction,
  essai, suppression) et les copies de fichiers tournent dans un fil de
  travail (DosCreateThread, pile de 2 Mo). Pendant ce temps une boite
  "Progression" (element en cours, barre des octets, fichiers n / total,
  temps ecoule, bouton Annuler qui met ArcCancel a 1) lit les variables
  ArcProg* a la minuterie (200 ms). La liste est dessinee dans une image
  en memoire (police 8 x 16 du VGA) recopiee par GpiDrawBits : pas de
  clignotement.
}

{$IFNDEF OS2PC}
{$MODE FPC}
{$ENDIF}
Program Archive;

{$R-,S-,I-}

{$IFNDEF OS2PC}
Uses BaseUnix, Unix;
{$ENDIF}

{ ===== COMMUN : DEBUT ===== }

{$IFDEF OS2PC}
Function DosOpen(PName, PHf, PAct, Cb, Attr, Fl, Mode, PEa : LongInt) : LongInt; External 'DOSCALLS';
Function DosRead(H, B, Cb, PA : LongInt) : LongInt; External 'DOSCALLS';
Function DosWrite(H, B, Cb, PA : LongInt) : LongInt; External 'DOSCALLS';
Function DosClose(H : LongInt) : LongInt; External 'DOSCALLS';
Function DosSetFilePtr(H, Ib, Method, PActual : LongInt) : LongInt; External 'DOSCALLS';
Function DosSetFileSize(H, Cb : LongInt) : LongInt; External 'DOSCALLS';
Function DosDelete(PName : LongInt) : LongInt; External 'DOSCALLS';
Function DosDeleteDir(PName : LongInt) : LongInt; External 'DOSCALLS';
Function DosMove(POld, PNew : LongInt) : LongInt; External 'DOSCALLS';
Function DosCreateDir(PName, PEa : LongInt) : LongInt; External 'DOSCALLS';
Function DosFindFirst(PSpec, PHDir, Attr, PBuf, CbBuf, PCount, Level : LongInt) : LongInt; External 'DOSCALLS';
Function DosFindNext(HDir, PBuf, CbBuf, PCount : LongInt) : LongInt; External 'DOSCALLS';
Function DosFindClose(HDir : LongInt) : LongInt; External 'DOSCALLS';
Function DosQueryPathInfo(PName, Level, PInfo, Cb : LongInt) : LongInt; External 'DOSCALLS';
Function DosSetPathInfo(PName, Level, PInfo, Cb, Fl : LongInt) : LongInt; External 'DOSCALLS';
Function DosSetFileInfo(H, Level, PInfo, Cb : LongInt) : LongInt; External 'DOSCALLS';
Function DosScanEnv(PName, PPValue : LongInt) : LongInt; External 'DOSCALLS';
Function DosSleep(Ms : LongInt) : LongInt; External 'DOSCALLS';
Function DosQuerySysInfo(I0, I1, PBuf, Cb : LongInt) : LongInt; External 'DOSCALLS';
Function DosCopy(PSrc, PDst, Opt : LongInt) : LongInt; External 'DOSCALLS';
Function DosAllocMem(PPb, Cb, Flag : LongInt) : LongInt; External 'DOSCALLS';
Function DosCreateThread(PTid, PFn, Param, Flags, CbStack : LongInt) : LongInt; External 'DOSCALLS';
Function DosQueryCurrentDisk(PDisk, PLogical : LongInt) : LongInt; External 'DOSCALLS';
Function DosQueryCurrentDir(Disk, PBuf, PLen : LongInt) : LongInt; External 'DOSCALLS';
Function DosSetDefaultDisk(Disk : LongInt) : LongInt; External 'DOSCALLS';
Function DosSetCurrentDir(PName : LongInt) : LongInt; External 'DOSCALLS';
Function DosExecPgm(PObj, CbObj, Flags, PArg, PEnv, PRes, PName : LongInt) : LongInt; External 'DOSCALLS';
Function DosQueryFSInfo(Disk, Level, PBuf, Cb : LongInt) : LongInt; External 'DOSCALLS';
Function DosQueryFSAttach(PDev, Ordinal, Level, PBuf, PCb : LongInt) : LongInt; External 'DOSCALLS';
{$ENDIF}

{ ===== COMMUN : FIN ===== }

{ ===== MOTEUR : DEBUT ===== }

{ ---------------------------------------------------------------------
  Interface du moteur (contrat avec l'interface Presentation Manager)
  --------------------------------------------------------------------- }

Const
  AF_NONE = 0; AF_ZIP = 1; AF_ARJ = 2; AF_LZH = 3; AF_ARC = 4; AF_ZOO = 5;
  AF_GZ = 6; AF_TAR = 7; AF_TGZ = 8; AF_BZ2 = 9; AF_Z = 10; AF_XZ = 11;
  AF_PAK = 12; AF_TBZ = 13; AF_CPIO = 14;
  AF_LAST = 14;
  AL_STORE = 0; AL_FAST = 1; AL_NORMAL = 2; AL_MAX = 3;
  AE_OK = 0; AE_OPEN = 1; AE_FORMAT = 2; AE_METHOD = 3; AE_CRC = 4;
  AE_WRITE = 5; AE_CANCEL = 6; AE_READONLY = 7; AE_MEM = 8;
  AE_PASSWORD = 9; AE_SINGLE = 10; AE_EXISTS = 11; AE_NOTFOUND = 12;
  ArcMaxEnt = 8192;
  ArcMaxAdd = 1024;

Type
  PArcEnt = ^TArcEnt;
  TArcEnt = Record
    Name    : String;
    Size    : LongInt;
    &Packed : LongInt;  { "Packed" : & pour Free Pascal (mot reserve) }
    DosTime : LongInt;
    Attr    : LongInt;
    Crc     : LongInt;
    Method  : String[15];
    IsDir   : Boolean;
    Crypted : Boolean;
    P1, P2, P3, P4 : LongInt;
  End;

Var
  ArcEnt      : Array[0..ArcMaxEnt - 1] Of PArcEnt;
  ArcSel      : Array[0..ArcMaxEnt - 1] Of Byte;
  ArcCount    : LongInt;
  ArcFormat   : LongInt;
  ArcFile     : String;
  ArcComment  : String;
  ArcAddList  : Array[0..ArcMaxAdd - 1] Of String;
  ArcAddCount : LongInt;
  ArcAddBase  : String;
  ArcAddPrefix: String;
  ArcPassword : String;
  ArcProgDone, ArcProgTotal : LongInt;
  ArcProgFiles, ArcProgFileTotal : LongInt;
  ArcProgName : String;
  ArcCancel   : LongInt;
  ArcErrName  : String;
  ArcTestBad  : LongInt;

{ ---------------------------------------------------------------------
  Types et etat internes du moteur (prefixe Mt)
  --------------------------------------------------------------------- }

Const
  MtBufSz = 65536;
  MtNoLimit = $7FFFFFFF;
  { methodes internes (P3 des entrees, decodeur a employer) }
  MM_STORE = 0; MM_SHRINK = 1; MM_REDUCE = 2; MM_IMPLODE = 6;
  MM_DEFLATE = 8; MM_DEFLATE64 = 9; MM_BZIP2 = 12; MM_LZMA = 14;
  MM_LH1 = 101; MM_LH4 = 104; MM_LH5 = 105; MM_LH6 = 106; MM_LH7 = 107;
  MM_LZS = 110; MM_LZ5 = 111; MM_LZ4 = 112; MM_LHD = 113;
  MM_ARJ1 = 121; MM_ARJ2 = 122; MM_ARJ3 = 123; MM_ARJ4 = 124;
  MM_ARCPACK = 133; MM_ARCSQ = 134; MM_ARCCR5 = 135; MM_ARCCR6 = 136;
  MM_ARCCR7 = 137; MM_ARCCR8 = 138; MM_ARCSQSH = 139;
  MM_ZOOLZW = 151; MM_ZOOLZH = 152;
  MM_GZ = 160; MM_BZ2 = 161; MM_ZLZW = 162; MM_XZ = 163; MM_LZMAALONE = 164;
  MM_LINK = 170; MM_UNKNOWN = 199;

Type
  TMtBytes = Array[0..$7FFFFFF] Of Byte;
  PMtBytes = ^TMtBytes;
  TMtWords = Array[0..$3FFFFFF] Of Word;
  PMtWords = ^TMtWords;
  TMtLongs = Array[0..$1FFFFFF] Of LongInt;
  PMtLongs = ^TMtLongs;

  TMtFind = Record
    H     : LongInt;
    {$IFDEF OS2PC}
    Buf   : Array[0..319] Of Byte;
    {$ELSE}
    D     : Pointer;
    Dir   : String;
    {$ENDIF}
    Name  : String;
    IsDir : Boolean;
    Size, Time, Attr : LongInt;
  End;

Var
  MtErr      : LongInt;       { AE_* de l'operation en cours }
  MtReady    : Boolean;
  MtZBuf     : Array[0..299] Of Char;
  MtZBuf2    : Array[0..299] Of Char;
  MtCrcTab   : Array[0..255] Of LongInt;   { CRC-32 (ZIP, ARJ, GZIP...) }
  MtCrcBTab  : Array[0..255] Of LongInt;   { CRC-32 direct (BZIP2) }
  MtCrc16Tab : Array[0..255] Of Word;      { CRC-16 (ARC, LZH, ZOO) }
  MtC64Lo, MtC64Hi : Array[0..255] Of LongInt;  { CRC-64 (XZ) }
  MtTmpFile  : String;        { fichier temporaire de l'archive ouverte }
  MtArcH     : LongInt;       { archive ouverte (lecture), -1 sinon }
  MtSeed     : LongInt;

{ ---------------------------------------------------------------------
  Petits outils
  --------------------------------------------------------------------- }

Function MtNum(L : LongInt) : String;
Var S : String;
Begin
  Str(L, S);
  MtNum := S;
End;

Function MtUp(S : String) : String;
Var K : LongInt;
Begin
  For K := 1 To Length(S) Do
    If (S[K] >= 'a') And (S[K] <= 'z') Then S[K] := Chr(Ord(S[K]) - 32);
  MtUp := S;
End;

{ noms de fichiers : page de code 850 (OS2-Zero) <-> UTF-8 (Linux, ZIP
  avec le drapeau 11, TAR et CPIO recents) }
Const
  MtCp850U : Array[128..255] Of Word = (
    $00C7, $00FC, $00E9, $00E2, $00E4, $00E0, $00E5, $00E7,
    $00EA, $00EB, $00E8, $00EF, $00EE, $00EC, $00C4, $00C5,
    $00C9, $00E6, $00C6, $00F4, $00F6, $00F2, $00FB, $00F9,
    $00FF, $00D6, $00DC, $00F8, $00A3, $00D8, $00D7, $0192,
    $00E1, $00ED, $00F3, $00FA, $00F1, $00D1, $00AA, $00BA,
    $00BF, $00AE, $00AC, $00BD, $00BC, $00A1, $00AB, $00BB,
    $2591, $2592, $2593, $2502, $2524, $00C1, $00C2, $00C0,
    $00A9, $2563, $2551, $2557, $255D, $00A2, $00A5, $2510,
    $2514, $2534, $252C, $251C, $2500, $253C, $00E3, $00C3,
    $255A, $2554, $2569, $2566, $2560, $2550, $256C, $00A4,
    $00F0, $00D0, $00CA, $00CB, $00C8, $0131, $00CD, $00CE,
    $00CF, $2518, $250C, $2588, $2584, $00A6, $00CC, $2580,
    $00D3, $00DF, $00D4, $00D2, $00F5, $00D5, $00B5, $00FE,
    $00DE, $00DA, $00DB, $00D9, $00FD, $00DD, $00AF, $00B4,
    $00AD, $00B1, $2017, $00BE, $00B6, $00A7, $00F7, $00B8,
    $00B0, $00A8, $00B7, $00B9, $00B3, $00B2, $25A0, $00A0);

{ UTF-8 -> 850 ; S est rendue telle quelle si elle n'est pas en UTF-8
  valide ; un caractere absent de la page 850 devient '_' }
Function MtToCp850(Const S : String) : String;
Var T : String; K, C, U, N, J : LongInt; Hi : Boolean;
Begin
  MtToCp850 := S;
  Hi := False;
  For K := 1 To Length(S) Do If Ord(S[K]) >= 128 Then Hi := True;
  If Not Hi Then Exit;
  T := ''; K := 1;
  While K <= Length(S) Do
  Begin
    C := Ord(S[K]);
    If C < 128 Then Begin T := T + S[K]; Inc(K); Continue; End;
    If (C And $E0) = $C0 Then Begin U := C And $1F; N := 1; End
    Else If (C And $F0) = $E0 Then Begin U := C And $0F; N := 2; End
    Else If (C And $F8) = $F0 Then Begin U := C And $07; N := 3; End
    Else Exit;
    If K + N > Length(S) Then Exit;
    For J := 1 To N Do
    Begin
      C := Ord(S[K + J]);
      If (C And $C0) <> $80 Then Exit;
      U := (U Shl 6) Or (C And $3F);
    End;
    Inc(K, N + 1);
    C := 0;
    For J := 128 To 255 Do If MtCp850U[J] = U Then Begin C := J; Break; End;
    If C = 0 Then T := T + '_' Else T := T + Chr(C);
  End;
  MtToCp850 := T;
End;

{ 850 -> UTF-8 }
Function MtToUtf8(Const S : String) : String;
Var T : String; K, U : LongInt;
Begin
  T := '';
  For K := 1 To Length(S) Do
  Begin
    If Ord(S[K]) < 128 Then T := T + S[K]
    Else
    Begin
      U := MtCp850U[Ord(S[K])];
      If U < $800 Then T := T + Chr($C0 Or (U Shr 6)) + Chr($80 Or (U And $3F))
      Else T := T + Chr($E0 Or (U Shr 12)) + Chr($80 Or ((U Shr 6) And $3F)) + Chr($80 Or (U And $3F));
    End;
  End;
  MtToUtf8 := T;
End;

Function MtLow(S : String) : String;
Var K : LongInt;
Begin
  For K := 1 To Length(S) Do
    If (S[K] >= 'A') And (S[K] <= 'Z') Then S[K] := Chr(Ord(S[K]) + 32);
  MtLow := S;
End;

Function MtHex(L, N : LongInt) : String;
Const Dg : String[16] = '0123456789ABCDEF';
Var S : String; K : LongInt;
Begin
  S := '';
  For K := 1 To N Do
  Begin
    S := Dg[(L And 15) + 1] + S;
    L := L Shr 4;
  End;
  MtHex := S;
End;

Function MtULess(A, B : LongInt) : Boolean;   { A < B sans signe }
Begin
  MtULess := (A Xor LongInt($80000000)) < (B Xor LongInt($80000000));
End;

Function MtRd16(P : PMtBytes; O : LongInt) : LongInt;
Begin
  MtRd16 := P^[O] Or (LongInt(P^[O + 1]) Shl 8);
End;

Function MtRd32(P : PMtBytes; O : LongInt) : LongInt;
Begin
  MtRd32 := P^[O] Or (LongInt(P^[O + 1]) Shl 8) Or (LongInt(P^[O + 2]) Shl 16) Or
            (LongInt(P^[O + 3]) Shl 24);
End;

Procedure MtWr16(P : PMtBytes; O, V : LongInt);
Begin
  P^[O] := V And 255; P^[O + 1] := (V Shr 8) And 255;
End;

Procedure MtWr32(P : PMtBytes; O, V : LongInt);
Begin
  P^[O] := V And 255; P^[O + 1] := (V Shr 8) And 255;
  P^[O + 2] := (V Shr 16) And 255; P^[O + 3] := (V Shr 24) And 255;
End;

{ nom en '\' sans '\' initial ni final, '/' convertis }
Function MtCleanName(S : String) : String;
Var K : LongInt;
Begin
  For K := 1 To Length(S) Do If S[K] = '/' Then S[K] := '\';
  While (Length(S) > 0) And (S[1] = '\') Do Delete(S, 1, 1);
  While (Length(S) > 0) And (S[Length(S)] = '\') Do Delete(S, Length(S), 1);
  K := Pos('\\', S);
  While K > 0 Do
  Begin
    Delete(S, K, 1);
    K := Pos('\\', S);
  End;
  While (Length(S) >= 2) And (S[1] = '.') And (S[2] = '\') Do Delete(S, 1, 2);
  MtCleanName := S;
End;

Function MtBaseName(Const S : String) : String;
Var K : LongInt;
Begin
  K := Length(S);
  While (K > 0) And (S[K] <> '\') And (S[K] <> '/') And (S[K] <> ':') Do Dec(K);
  MtBaseName := Copy(S, K + 1, 255);
End;

Function MtDirName(Const S : String) : String;   { '' si aucun repertoire }
Var K : LongInt;
Begin
  K := Length(S);
  While (K > 0) And (S[K] <> '\') And (S[K] <> '/') And (S[K] <> ':') Do Dec(K);
  If K = 0 Then MtDirName := ''
  Else If S[K] = ':' Then MtDirName := Copy(S, 1, K)
  Else MtDirName := Copy(S, 1, K - 1);
End;

Function MtJoin(Const D, N : String) : String;
Begin
  If D = '' Then MtJoin := N
  Else If (D[Length(D)] = '\') Or (D[Length(D)] = '/') Or (D[Length(D)] = ':') Then MtJoin := D + N
  Else MtJoin := D + '\' + N;
End;

Function MtExt(Const S : String) : String;    { '.EXT' en majuscules }
Var K : LongInt; B : String;
Begin
  B := MtBaseName(S);
  K := Length(B);
  While (K > 0) And (B[K] <> '.') Do Dec(K);
  If K = 0 Then MtExt := '' Else MtExt := MtUp(Copy(B, K, 255));
End;

Function MtStripExt(Const S : String) : String;
Var K : LongInt; B : String;
Begin
  B := MtBaseName(S);
  K := Length(B);
  While (K > 0) And (B[K] <> '.') Do Dec(K);
  If K <= 1 Then MtStripExt := B Else MtStripExt := Copy(B, 1, K - 1);
End;

{ dates : format DOS (date Shl 16 Or heure) <-> temps Unix (UTC) }
Function MtDaysOfMonth(Y, M : LongInt) : LongInt;
Begin
  Case M Of
    4, 6, 9, 11 : MtDaysOfMonth := 30;
    2 : If ((Y Mod 4 = 0) And (Y Mod 100 <> 0)) Or (Y Mod 400 = 0) Then MtDaysOfMonth := 29
        Else MtDaysOfMonth := 28;
  Else
    MtDaysOfMonth := 31;
  End;
End;

Function MtDosToUnix(D : LongInt) : LongInt;
Var Y, M, Dy, H, Mi, S, Days, K : LongInt;
Begin
  Y := 1980 + ((D Shr 25) And 127); M := (D Shr 21) And 15; Dy := (D Shr 16) And 31;
  H := (D Shr 11) And 31; Mi := (D Shr 5) And 63; S := (D And 31) * 2;
  If (M < 1) Or (M > 12) Then M := 1;
  If Dy < 1 Then Dy := 1;
  Days := 0;
  For K := 1970 To Y - 1 Do
    If ((K Mod 4 = 0) And (K Mod 100 <> 0)) Or (K Mod 400 = 0) Then Inc(Days, 366) Else Inc(Days, 365);
  For K := 1 To M - 1 Do Inc(Days, MtDaysOfMonth(Y, K));
  Inc(Days, Dy - 1);
  MtDosToUnix := Days * 86400 + H * 3600 + Mi * 60 + S;
End;

Function MtUnixToDos(T : LongInt) : LongInt;
Var Days, Secs, Y, M, N : LongInt;
Begin
  If T < 315532800 Then T := 315532800;           { 1er janvier 1980 }
  Days := T Div 86400; Secs := T Mod 86400;
  Y := 1970;
  Repeat
    If ((Y Mod 4 = 0) And (Y Mod 100 <> 0)) Or (Y Mod 400 = 0) Then N := 366 Else N := 365;
    If Days >= N Then Begin Dec(Days, N); Inc(Y); End;
  Until Days < N;
  M := 1;
  While Days >= MtDaysOfMonth(Y, M) Do
  Begin
    Dec(Days, MtDaysOfMonth(Y, M));
    Inc(M);
  End;
  If Y > 2107 Then Y := 2107;
  MtUnixToDos := (((Y - 1980) Shl 25) Or (M Shl 21) Or ((Days + 1) Shl 16)) Or
                 ((Secs Div 3600) Shl 11) Or (((Secs Mod 3600) Div 60) Shl 5) Or ((Secs Mod 60) Div 2);
End;

{ ---------------------------------------------------------------------
  Sommes de controle
  --------------------------------------------------------------------- }

Procedure MtInitCrc;
Var I, J, C, Lo, Hi, T : LongInt;
Begin
  For I := 0 To 255 Do
  Begin
    C := I;
    For J := 1 To 8 Do
      If (C And 1) <> 0 Then C := (C Shr 1) Xor LongInt($EDB88320) Else C := C Shr 1;
    MtCrcTab[I] := C;
    C := I Shl 24;
    For J := 1 To 8 Do
      If (C And LongInt($80000000)) <> 0 Then C := (C Shl 1) Xor $04C11DB7 Else C := C Shl 1;
    MtCrcBTab[I] := C;
    C := I;
    For J := 1 To 8 Do
      If (C And 1) <> 0 Then C := (C Shr 1) Xor $A001 Else C := C Shr 1;
    MtCrc16Tab[I] := C;
    Lo := I; Hi := 0;
    For J := 1 To 8 Do
    Begin
      T := Lo And 1;
      Lo := (Lo Shr 1) Or (Hi Shl 31);
      Hi := Hi Shr 1;
      If T <> 0 Then
      Begin
        Lo := Lo Xor LongInt($D7870F42);
        Hi := Hi Xor LongInt($C96C5795);
      End;
    End;
    MtC64Lo[I] := Lo; MtC64Hi[I] := Hi;
  End;
End;

{ CRC-32 courant (registre deja inverse : depart $FFFFFFFF) }
Function MtCrc32Buf(C : LongInt; P : PMtBytes; N : LongInt) : LongInt;
Var K : LongInt;
Begin
  For K := 0 To N - 1 Do C := MtCrcTab[(C Xor P^[K]) And 255] Xor (C Shr 8);
  MtCrc32Buf := C;
End;

Function MtCrc16Buf(C : LongInt; P : PMtBytes; N : LongInt) : LongInt;
Var K : LongInt;
Begin
  For K := 0 To N - 1 Do C := MtCrc16Tab[(C Xor P^[K]) And 255] Xor (C Shr 8);
  MtCrc16Buf := C And $FFFF;
End;

Function MtRandom : LongInt;
Begin
  MtSeed := MtSeed * 1103515245 + 12345;
  MtRandom := (MtSeed Shr 16) And $7FFF;
End;

{ ---------------------------------------------------------------------
  Couche d'entrees-sorties (DOSCALLS sous OS2PC, BaseUnix sous Linux)
  Les chemins du moteur s'ecrivent avec '\' ; sous Linux ils deviennent '/'.
  --------------------------------------------------------------------- }

Function MtZ(Const S : String) : LongInt;
Var K : LongInt;
Begin
  For K := 1 To Length(S) Do
  Begin
    MtZBuf[K - 1] := S[K];
    {$IFNDEF OS2PC}
    If S[K] = '\' Then MtZBuf[K - 1] := '/';
    {$ENDIF}
  End;
  MtZBuf[Length(S)] := #0;
  MtZ := LongInt(@MtZBuf);
End;

Function MtZ2(Const S : String) : LongInt;
Var K : LongInt;
Begin
  For K := 1 To Length(S) Do
  Begin
    MtZBuf2[K - 1] := S[K];
    {$IFNDEF OS2PC}
    If S[K] = '\' Then MtZBuf2[K - 1] := '/';
    {$ENDIF}
  End;
  MtZBuf2[Length(S)] := #0;
  MtZ2 := LongInt(@MtZBuf2);
End;

{$IFNDEF OS2PC}
Function MtPC(Const S : String) : PChar;
Begin
  MtZ(S);
  MtPC := PChar(@MtZBuf);
End;
{$ENDIF}

Function FOpenRead(Const N : String) : LongInt;
Var H, A : LongInt;
Begin
  {$IFDEF OS2PC}
  H := -1; A := 0;
  If DosOpen(MtZ(N), LongInt(@H), LongInt(@A), 0, 0, 1, $40, 0) <> 0 Then H := -1;
  FOpenRead := H;
  {$ELSE}
  H := fpOpen(MtPC(N), O_RDONLY);
  If H < 0 Then H := -1;
  A := 0;
  FOpenRead := H;
  {$ENDIF}
End;

Function FCreate(Const N : String) : LongInt;
Var H, A : LongInt;
Begin
  {$IFDEF OS2PC}
  H := -1; A := 0;
  If DosOpen(MtZ(N), LongInt(@H), LongInt(@A), 0, 0, $12, $42, 0) <> 0 Then H := -1;
  FCreate := H;
  {$ELSE}
  H := fpOpen(MtPC(N), O_RDWR Or O_CREAT Or O_TRUNC, &644);
  If H < 0 Then H := -1;
  A := 0;
  FCreate := H;
  {$ENDIF}
End;

Function FRead(H : LongInt; P : Pointer; N : LongInt) : LongInt;
Var A : LongInt;
Begin
  If N <= 0 Then Begin FRead := 0; Exit; End;
  {$IFDEF OS2PC}
  A := 0;
  If DosRead(H, LongInt(P), N, LongInt(@A)) <> 0 Then A := -1;
  FRead := A;
  {$ELSE}
  A := fpRead(H, P, N);
  FRead := A;
  {$ENDIF}
End;

Function FWrite(H : LongInt; P : Pointer; N : LongInt) : LongInt;
Var A : LongInt;
Begin
  If N <= 0 Then Begin FWrite := 0; Exit; End;
  {$IFDEF OS2PC}
  A := 0;
  If DosWrite(H, LongInt(P), N, LongInt(@A)) <> 0 Then A := -1;
  FWrite := A;
  {$ELSE}
  A := fpWrite(H, P, N);
  FWrite := A;
  {$ENDIF}
End;

Function FSeek(H, Pos : LongInt) : Boolean;
Var A : LongInt;
Begin
  {$IFDEF OS2PC}
  A := 0;
  FSeek := DosSetFilePtr(H, Pos, 0, LongInt(@A)) = 0;
  {$ELSE}
  A := fpLseek(H, Pos, Seek_Set);
  FSeek := A = Pos;
  {$ENDIF}
End;

Function FTell(H : LongInt) : LongInt;
Var A : LongInt;
Begin
  {$IFDEF OS2PC}
  A := 0;
  If DosSetFilePtr(H, 0, 1, LongInt(@A)) <> 0 Then A := -1;
  FTell := A;
  {$ELSE}
  FTell := fpLseek(H, 0, Seek_Cur);
  A := 0;
  {$ENDIF}
End;

Function FSize(H : LongInt) : LongInt;
Var Cur, Sz, A : LongInt;
Begin
  Cur := FTell(H);
  {$IFDEF OS2PC}
  Sz := 0; A := 0;
  If DosSetFilePtr(H, 0, 2, LongInt(@Sz)) <> 0 Then Sz := -1;
  DosSetFilePtr(H, Cur, 0, LongInt(@A));
  {$ELSE}
  Sz := fpLseek(H, 0, Seek_End);
  fpLseek(H, Cur, Seek_Set);
  A := 0;
  {$ENDIF}
  FSize := Sz;
End;

Function FTrunc(H, Size : LongInt) : Boolean;
Begin
  {$IFDEF OS2PC}
  FTrunc := DosSetFileSize(H, Size) = 0;
  {$ELSE}
  FTrunc := fpFTruncate(H, Size) = 0;
  {$ENDIF}
End;

Procedure FClose(H : LongInt);
Begin
  If H < 0 Then Exit;
  {$IFDEF OS2PC}
  DosClose(H);
  {$ELSE}
  fpClose(H);
  {$ENDIF}
End;

Function FDelete(Const N : String) : Boolean;
Begin
  {$IFDEF OS2PC}
  FDelete := DosDelete(MtZ(N)) = 0;
  {$ELSE}
  FDelete := fpUnlink(MtPC(N)) = 0;
  {$ENDIF}
End;

Function FRmDir(Const N : String) : Boolean;
Begin
  {$IFDEF OS2PC}
  FRmDir := DosDeleteDir(MtZ(N)) = 0;
  {$ELSE}
  FRmDir := fpRmdir(MtPC(N)) = 0;
  {$ENDIF}
End;

Function FRename(Const OldN, NewN : String) : Boolean;
Begin
  {$IFDEF OS2PC}
  FRename := DosMove(MtZ(OldN), MtZ2(NewN)) = 0;
  {$ELSE}
  MtZ(OldN); MtZ2(NewN);
  FRename := fpRename(PChar(@MtZBuf), PChar(@MtZBuf2)) = 0;
  {$ENDIF}
End;

Function FMkDir(Const N : String) : Boolean;
Begin
  {$IFDEF OS2PC}
  FMkDir := DosCreateDir(MtZ(N), 0) = 0;
  {$ELSE}
  FMkDir := fpMkdir(MtPC(N), &755) = 0;
  {$ENDIF}
End;

{ taille, date DOS et attributs DOS (10h = repertoire) ; Faux si absent }
Function FInfo(Const N : String; Var Size, DTime, Attr : LongInt) : Boolean;
{$IFDEF OS2PC}
Var B : Array[0..23] Of Byte;
Begin
  FInfo := False;
  If DosQueryPathInfo(MtZ(N), 1, LongInt(@B), 24) <> 0 Then Exit;
  DTime := (MtRd16(@B, 8) Shl 16) Or MtRd16(@B, 10);
  Size := MtRd32(@B, 12);
  Attr := MtRd32(@B, 20) And $37;
  FInfo := True;
End;
{$ELSE}
Var St : Stat;
Begin
  FInfo := False;
  If fpStat(MtPC(N), St) <> 0 Then Exit;
  Size := St.st_size;
  DTime := MtUnixToDos(St.st_mtime);
  Attr := $20;
  If fpS_ISDIR(St.st_mode) Then Attr := $10;
  If (St.st_mode And &200) = 0 Then Attr := Attr Or 1;
  FInfo := True;
End;
{$ENDIF}

Function FExists(Const N : String) : Boolean;
Var S, T, A : LongInt;
Begin
  FExists := FInfo(N, S, T, A);
End;

Function FIsDir(Const N : String) : Boolean;
Var S, T, A : LongInt;
Begin
  FIsDir := False;
  If FInfo(N, S, T, A) Then FIsDir := (A And $10) <> 0;
End;

Procedure FSetInfo(Const N : String; DTime, Attr : LongInt);
{$IFDEF OS2PC}
Var B : Array[0..23] Of Byte; H, A : LongInt;
Begin
  If DosQueryPathInfo(MtZ(N), 1, LongInt(@B), 24) <> 0 Then Exit;
  If DTime <> 0 Then
  Begin
    MtWr16(@B, 8, DTime Shr 16);
    MtWr16(@B, 10, DTime And $FFFF);
  End;
  MtWr32(@B, 20, Attr And $27);
  { la date ne se change que par un handle (DosSetPathInfo d'OS2-Zero
    ne garde que les attributs) }
  H := -1; A := 0;
  If DosOpen(MtZ(N), LongInt(@H), LongInt(@A), 0, 0, 1, $42, 0) = 0 Then
  Begin
    DosSetFileInfo(H, 1, LongInt(@B), 24);
    DosClose(H);
  End
  Else DosSetPathInfo(MtZ(N), 1, LongInt(@B), 24, 0);
End;
{$ELSE}
Var U : TUTimBuf; St : Stat; M : LongInt;
Begin
  If DTime <> 0 Then
  Begin
    U.actime := MtDosToUnix(DTime);
    U.modtime := U.actime;
    fpUtime(MtPC(N), @U);
  End;
  If fpStat(MtPC(N), St) = 0 Then
  Begin
    M := St.st_mode And &7777;
    If (Attr And 1) <> 0 Then M := M And Not &222 Else M := M Or &200;
    fpChmod(MtPC(N), M);
  End;
End;
{$ENDIF}

{ parcours d'un repertoire (sans . ni ..) }
Function MtFindFill(Var F : TMtFind) : Boolean;
{$IFDEF OS2PC}
Var K, L : LongInt;
Begin
  F.Attr := MtRd32(@F.Buf, 24);
  F.IsDir := (F.Attr And $10) <> 0;
  F.Size := MtRd32(@F.Buf, 16);
  F.Time := (MtRd16(@F.Buf, 12) Shl 16) Or MtRd16(@F.Buf, 14);
  L := F.Buf[28];
  F.Name := '';
  For K := 0 To L - 1 Do F.Name := F.Name + Chr(F.Buf[29 + K]);
  MtFindFill := (F.Name <> '.') And (F.Name <> '..') And (F.Name <> '');
End;
{$ELSE}
Begin
  MtFindFill := FInfo(F.Dir + '/' + F.Name, F.Size, F.Time, F.Attr);
  F.IsDir := (F.Attr And $10) <> 0;
  If (F.Name = '.') Or (F.Name = '..') Then MtFindFill := False;
End;
{$ENDIF}

Function MtFindNext(Var F : TMtFind) : Boolean;
Var N : LongInt;
{$IFNDEF OS2PC}
    E : PDirent; K : LongInt;
{$ENDIF}
Begin
  MtFindNext := False;
  {$IFDEF OS2PC}
  Repeat
    N := 1;
    If DosFindNext(F.H, LongInt(@F.Buf), 320, LongInt(@N)) <> 0 Then Exit;
    If N < 1 Then Exit;
  Until MtFindFill(F);
  MtFindNext := True;
  {$ELSE}
  N := 0;
  If F.D = Nil Then Exit;
  Repeat
    E := fpReadDir(PDir(F.D)^);
    If E = Nil Then Exit;
    F.Name := '';
    K := 0;
    While (K < 255) And (E^.d_name[K] <> #0) Do
    Begin
      F.Name := F.Name + E^.d_name[K];
      Inc(K);
    End;
  Until MtFindFill(F);
  MtFindNext := True;
  {$ENDIF}
End;

Function MtFindFirst(Const Dir : String; Var F : TMtFind) : Boolean;
Var N : LongInt;
Begin
  MtFindFirst := False;
  {$IFDEF OS2PC}
  F.H := -1; N := 1;
  If DosFindFirst(MtZ(MtJoin(Dir, '*')), LongInt(@F.H), $37, LongInt(@F.Buf), 320, LongInt(@N), 1) <> 0 Then
  Begin
    F.H := -1;
    Exit;
  End;
  If N < 1 Then Exit;
  If MtFindFill(F) Then MtFindFirst := True Else MtFindFirst := MtFindNext(F);
  {$ELSE}
  N := 0;
  F.Dir := Dir;
  F.D := fpOpenDir(MtPC(Dir));
  If F.D = Nil Then Exit;
  MtFindFirst := MtFindNext(F);
  {$ENDIF}
End;

Procedure MtFindClose(Var F : TMtFind);
Begin
  {$IFDEF OS2PC}
  If F.H <> -1 Then DosFindClose(F.H);
  F.H := -1;
  {$ELSE}
  If F.D <> Nil Then fpCloseDir(PDir(F.D)^);
  F.D := Nil;
  {$ENDIF}
End;

{ cree tous les repertoires d'un chemin }
Function MtMakePath(Const P : String) : Boolean;
Var D : String;
Begin
  MtMakePath := True;
  If (P = '') Or FIsDir(P) Then Exit;
  If (Length(P) = 2) And (P[2] = ':') Then Exit;
  D := MtDirName(P);
  If (D <> '') And (D <> P) Then MtMakePath(D);
  FMkDir(P);
  MtMakePath := FIsDir(P);
End;

{ repertoire des fichiers temporaires }
Function MtTempDir : String;
{$IFDEF OS2PC}
Var P : LongInt; S : String; B : PMtBytes; K : LongInt;
Begin
  S := '';
  P := 0;
  If DosScanEnv(MtZ('TEMP'), LongInt(@P)) = 0 Then
  Begin
    B := PMtBytes(P);
    K := 0;
    While (K < 200) And (B^[K] <> 0) Do
    Begin
      S := S + Chr(B^[K]);
      Inc(K);
    End;
  End;
  If (S = '') Or Not FIsDir(S) Then S := 'C:\TEMP';
  If Not FIsDir(S) Then FMkDir(S);
  If Not FIsDir(S) Then S := 'C:\';
  MtTempDir := S;
End;
{$ELSE}
Begin
  MtTempDir := '/tmp';
End;
{$ENDIF}

Function MtTempName(Const Dir, Ext : String) : String;
Var K : LongInt; N : String;
Begin
  K := 0;
  Repeat
    N := MtJoin(Dir, 'ARC' + MtHex(MtRandom * 7 + K, 5) + Ext);
    Inc(K);
  Until Not FExists(N) Or (K > 500);
  MtTempName := N;
End;

{ ---------------------------------------------------------------------
  Flux du moteur
  - lecteur d'entree (MtIn*) : l'archive (ou un fichier temporaire),
    par tampons de 64 Ko, avec une limite (taille compressee de l'entree)
    et le dechiffrement ZIP a la volee ;
  - sortie (MtOut*) : les donnees decompressees, vers un fichier ou vers
    rien (test), avec CRC, progression et annulation ;
  - ecrivain d'archive (MtAw*) : l'archive en cours d'ecriture ;
  - source (MtSrc*) : le fichier a compresser, avec CRC et progression.
  --------------------------------------------------------------------- }

Var
  MtInH, MtInPos, MtInLen, MtInLeft, MtInFPos : LongInt;
  MtInBuf : PMtBytes;
  MtInEnd : Boolean;
  MtInCrypt : Boolean;
  MtK0, MtK1, MtK2 : LongInt;           { cles du chiffrement PKWARE }

  MtOutH, MtOutCnt, MtOutN, MtOutCrc, MtOutKind : LongInt;
  MtOutBuf : PMtBytes;
  MtOutCHi : LongInt;                   { CRC-64 : moitie haute (MtOutCrc = basse) }
  MtOutMem : PMtBytes;                  { MtOutH = -2 : copie en memoire }
  MtOutMemMax, MtOutMemN : LongInt;

  MtAwH, MtAwCnt, MtAwPos : LongInt;    { MtAwPos : position du tampon }
  MtAwBuf : PMtBytes;
  MtAwCrypt : Boolean;

  MtSrcH, MtSrcPos, MtSrcLen, MtSrcN, MtSrcCrc, MtSrcCrc16 : LongInt;
  MtSrcBuf : PMtBytes;
  MtSrcEof : Boolean;

  { lecture de bits : poids faible d'abord (L) ou poids fort d'abord (M) }
  MtBB, MtBC, MtBOver : LongInt;
  { ecriture de bits }
  MtWB, MtWC : LongInt;

  MtLastYield : LongInt;

{ rend la main aux autres fils (PM n'est pas preemptif) toutes les 15 ms }
Procedure MtYield;
{$IFDEF OS2PC}
Var T : LongInt;
Begin
  T := 0;
  DosQuerySysInfo(14, 14, LongInt(@T), 4);
  If (T - MtLastYield >= 15) Or (T < MtLastYield) Then
  Begin
    DosSleep(0);
    MtLastYield := T;
  End;
End;
{$ELSE}
Begin
End;
{$ENDIF}

{ --- chiffrement traditionnel PKWARE --- }

Procedure MtKeyUpd(C : LongInt);
Begin
  MtK0 := MtCrcTab[(MtK0 Xor C) And 255] Xor (MtK0 Shr 8);
  MtK1 := MtK1 + (MtK0 And 255);
  MtK1 := MtK1 * 134775813 + 1;
  MtK2 := MtCrcTab[(MtK2 Xor (MtK1 Shr 24)) And 255] Xor (MtK2 Shr 8);
End;

Function MtKeyByte : LongInt;
Var T : LongInt;
Begin
  T := (MtK2 And $FFFF) Or 2;
  MtKeyByte := ((T * (T Xor 1)) Shr 8) And 255;
End;

Procedure MtKeyInit(Const Pwd : String);
Var K : LongInt;
Begin
  MtK0 := 305419896; MtK1 := 591751049; MtK2 := 878082192;
  For K := 1 To Length(Pwd) Do MtKeyUpd(Ord(Pwd[K]));
End;

Function MtDecrypt(C : LongInt) : LongInt;
Begin
  C := (C Xor MtKeyByte) And 255;
  MtKeyUpd(C);
  MtDecrypt := C;
End;

Function MtEncrypt(C : LongInt) : LongInt;
Var T : LongInt;
Begin
  T := MtKeyByte;
  MtKeyUpd(C);
  MtEncrypt := (C Xor T) And 255;
End;

{ --- lecteur d'entree --- }

Procedure MtInStart(H, Pos, Limit : LongInt);
Begin
  MtInH := H;
  If Pos >= 0 Then FSeek(H, Pos) Else Pos := FTell(H);
  MtInFPos := Pos;
  MtInPos := 0; MtInLen := 0;
  If Limit < 0 Then MtInLeft := MtNoLimit Else MtInLeft := Limit;
  MtInEnd := False;
  MtInCrypt := False;
  MtBB := 0; MtBC := 0; MtBOver := 0;
End;

Function MtInFill : Boolean;
Var N, K : LongInt;
Begin
  MtInFill := False;
  MtInPos := 0; MtInLen := 0;
  If MtInLeft <= 0 Then Exit;
  N := MtBufSz;
  If N > MtInLeft Then N := MtInLeft;
  N := FRead(MtInH, MtInBuf, N);
  If N <= 0 Then
  Begin
    MtInLeft := 0;
    Exit;
  End;
  If MtInCrypt Then
    For K := 0 To N - 1 Do MtInBuf^[K] := MtDecrypt(MtInBuf^[K]);
  MtInLen := N;
  Inc(MtInFPos, N);
  If MtInLeft <> MtNoLimit Then Dec(MtInLeft, N);
  MtYield;
  MtInFill := True;
End;

Function MtGetB : LongInt;
Begin
  If MtInPos >= MtInLen Then
    If Not MtInFill Then
    Begin
      MtInEnd := True;
      MtGetB := -1;
      Exit;
    End;
  MtGetB := MtInBuf^[MtInPos];
  Inc(MtInPos);
End;

{ position (dans le fichier) du prochain octet a lire }
Function MtInTell : LongInt;
Begin
  MtInTell := MtInFPos - (MtInLen - MtInPos);
End;

Function MtInRead(P : PMtBytes; N : LongInt) : LongInt;
Var Got, K : LongInt;
Begin
  Got := 0;
  While Got < N Do
  Begin
    If MtInPos >= MtInLen Then
      If Not MtInFill Then Break;
    K := MtInLen - MtInPos;
    If K > N - Got Then K := N - Got;
    Move(MtInBuf^[MtInPos], P^[Got], K);
    Inc(MtInPos, K);
    Inc(Got, K);
  End;
  MtInRead := Got;
End;

Function MtGet16 : LongInt;
Var A : LongInt;
Begin
  A := MtGetB;
  MtGet16 := (A And 255) Or ((MtGetB And 255) Shl 8);
End;

Function MtGet32 : LongInt;
Var A : LongInt;
Begin
  A := MtGet16;
  MtGet32 := A Or (MtGet16 Shl 16);
End;

{ --- sortie des donnees decompressees --- }

{ Kind : 0 aucun controle, 1 CRC-32, 2 CRC-16, 3 CRC-64 (XZ) ;
  H : fichier, -1 rien (essai), -2 memoire (MtOutMem, MtOutMemMax) }
Procedure MtOutResetCrc;
Begin
  If MtOutKind = 2 Then MtOutCrc := 0 Else MtOutCrc := LongInt($FFFFFFFF);
  MtOutCHi := LongInt($FFFFFFFF);
End;

Procedure MtOutStart(H, Kind : LongInt);
Begin
  MtOutH := H; MtOutKind := Kind;
  MtOutCnt := 0; MtOutN := 0; MtOutMemN := 0;
  MtOutResetCrc;
End;

Procedure MtCrc64Buf(P : PMtBytes; N : LongInt);
Var K, I, Lo, Hi : LongInt;
Begin
  Lo := MtOutCrc; Hi := MtOutCHi;
  For K := 0 To N - 1 Do
  Begin
    I := (Lo Xor P^[K]) And 255;
    Lo := ((Lo Shr 8) Or (Hi Shl 24)) Xor MtC64Lo[I];
    Hi := (Hi Shr 8) Xor MtC64Hi[I];
  End;
  MtOutCrc := Lo; MtOutCHi := Hi;
End;

Procedure MtOutFlush;
Var K : LongInt;
Begin
  If MtOutCnt = 0 Then Exit;
  If MtOutKind = 1 Then MtOutCrc := MtCrc32Buf(MtOutCrc, MtOutBuf, MtOutCnt)
  Else If MtOutKind = 2 Then MtOutCrc := MtCrc16Buf(MtOutCrc, MtOutBuf, MtOutCnt)
  Else If MtOutKind = 3 Then MtCrc64Buf(MtOutBuf, MtOutCnt);
  If MtOutH = -2 Then
  Begin
    K := MtOutMemMax - MtOutMemN;
    If K > MtOutCnt Then K := MtOutCnt;
    If K > 0 Then Move(MtOutBuf^[0], MtOutMem^[MtOutMemN], K);
    If K > 0 Then Inc(MtOutMemN, K);
  End
  Else If MtOutH >= 0 Then
    If FWrite(MtOutH, MtOutBuf, MtOutCnt) <> MtOutCnt Then
      If MtErr = 0 Then MtErr := AE_WRITE;
  Inc(ArcProgDone, MtOutCnt);
  MtOutCnt := 0;
  MtYield;
  If (ArcCancel <> 0) And (MtErr = 0) Then MtErr := AE_CANCEL;
End;

Procedure MtPutB(B : LongInt);
Begin
  MtOutBuf^[MtOutCnt] := B;
  Inc(MtOutCnt);
  Inc(MtOutN);
  If MtOutCnt >= MtBufSz Then MtOutFlush;
End;

Procedure MtPutBlk(P : PMtBytes; N : LongInt);
Var K : LongInt;
Begin
  While N > 0 Do
  Begin
    K := MtBufSz - MtOutCnt;
    If K > N Then K := N;
    Move(P^[0], MtOutBuf^[MtOutCnt], K);
    Inc(MtOutCnt, K); Inc(MtOutN, K);
    If MtOutCnt >= MtBufSz Then MtOutFlush;
    P := PMtBytes(@P^[K]);
    Dec(N, K);
  End;
End;

{ CRC final (CRC-32 inverse ou CRC-16) }
Function MtOutCrcVal : LongInt;
Begin
  MtOutFlush;
  If MtOutKind <> 2 Then MtOutCrcVal := MtOutCrc Xor LongInt($FFFFFFFF)
  Else MtOutCrcVal := MtOutCrc And $FFFF;
End;

{ --- ecrivain d'archive --- }

Procedure MtAwStart(H : LongInt);
Begin
  MtAwH := H; MtAwCnt := 0; MtAwPos := FTell(H); MtAwCrypt := False;
  MtWB := 0; MtWC := 0;
End;

Procedure MtAwFlush;
Begin
  If MtAwCnt = 0 Then Exit;
  If FWrite(MtAwH, MtAwBuf, MtAwCnt) <> MtAwCnt Then
    If MtErr = 0 Then MtErr := AE_WRITE;
  Inc(MtAwPos, MtAwCnt);
  MtAwCnt := 0;
  MtYield;
End;

Procedure MtAwB(B : LongInt);
Begin
  If MtAwCrypt Then B := MtEncrypt(B);
  MtAwBuf^[MtAwCnt] := B;
  Inc(MtAwCnt);
  If MtAwCnt >= MtBufSz Then MtAwFlush;
End;

Procedure MtAw16(V : LongInt);
Begin
  MtAwB(V And 255); MtAwB((V Shr 8) And 255);
End;

Procedure MtAw32(V : LongInt);
Begin
  MtAw16(V And $FFFF); MtAw16((V Shr 16) And $FFFF);
End;

Procedure MtAwBlk(P : PMtBytes; N : LongInt);
Var K : LongInt;
Begin
  If MtAwCrypt Then
  Begin
    For K := 0 To N - 1 Do MtAwB(P^[K]);
    Exit;
  End;
  While N > 0 Do
  Begin
    K := MtBufSz - MtAwCnt;
    If K > N Then K := N;
    Move(P^[0], MtAwBuf^[MtAwCnt], K);
    Inc(MtAwCnt, K);
    If MtAwCnt >= MtBufSz Then MtAwFlush;
    P := PMtBytes(@P^[K]);
    Dec(N, K);
  End;
End;

Procedure MtAwStr(Const S : String);
Var K : LongInt;
Begin
  For K := 1 To Length(S) Do MtAwB(Ord(S[K]));
End;

Function MtAwTell : LongInt;
Begin
  MtAwTell := MtAwPos + MtAwCnt;
End;

Procedure MtAwSeek(Pos : LongInt);
Begin
  MtAwFlush;
  FSeek(MtAwH, Pos);
  MtAwPos := Pos;
End;

{ recopie N octets de l'entree vers l'archive (copie brute) }
Procedure MtCopyRaw(N : LongInt);
Var K : LongInt;
Begin
  While (N > 0) And (MtErr = 0) Do
  Begin
    If MtInPos >= MtInLen Then
      If Not MtInFill Then
      Begin
        MtErr := AE_FORMAT;
        Exit;
      End;
    K := MtInLen - MtInPos;
    If K > N Then K := N;
    MtAwBlk(PMtBytes(@MtInBuf^[MtInPos]), K);
    Inc(MtInPos, K);
    Dec(N, K);
    Inc(ArcProgDone, K);
    If ArcCancel <> 0 Then MtErr := AE_CANCEL;
  End;
End;

{ --- source a compresser --- }

Procedure MtSrcStart(H : LongInt);
Begin
  MtSrcH := H; MtSrcPos := 0; MtSrcLen := 0; MtSrcN := 0;
  MtSrcCrc := LongInt($FFFFFFFF); MtSrcCrc16 := 0;
  MtSrcEof := False;
  If H >= 0 Then FSeek(H, 0);
End;

Function MtSrcFill : Boolean;
Var N : LongInt;
Begin
  MtSrcFill := False;
  MtSrcPos := 0; MtSrcLen := 0;
  If MtSrcEof Then Exit;
  N := FRead(MtSrcH, MtSrcBuf, MtBufSz);
  If N <= 0 Then
  Begin
    MtSrcEof := True;
    Exit;
  End;
  MtSrcCrc := MtCrc32Buf(MtSrcCrc, MtSrcBuf, N);
  MtSrcCrc16 := MtCrc16Buf(MtSrcCrc16, MtSrcBuf, N);
  MtSrcLen := N;
  Inc(MtSrcN, N);
  Inc(ArcProgDone, N);
  MtYield;
  If (ArcCancel <> 0) And (MtErr = 0) Then MtErr := AE_CANCEL;
  MtSrcFill := True;
End;

Function MtSrcGetB : LongInt;
Begin
  If MtSrcPos >= MtSrcLen Then
    If Not MtSrcFill Then
    Begin
      MtSrcGetB := -1;
      Exit;
    End;
  MtSrcGetB := MtSrcBuf^[MtSrcPos];
  Inc(MtSrcPos);
End;

Function MtSrcRead(P : PMtBytes; N : LongInt) : LongInt;
Var Got, K : LongInt;
Begin
  Got := 0;
  While (Got < N) And (MtErr = 0) Do
  Begin
    If MtSrcPos >= MtSrcLen Then
      If Not MtSrcFill Then Break;
    K := MtSrcLen - MtSrcPos;
    If K > N - Got Then K := N - Got;
    Move(MtSrcBuf^[MtSrcPos], P^[Got], K);
    Inc(MtSrcPos, K);
    Inc(Got, K);
  End;
  MtSrcRead := Got;
End;

Function MtSrcCrcVal : LongInt;
Begin
  MtSrcCrcVal := MtSrcCrc Xor LongInt($FFFFFFFF);
End;

{ --- lecture de bits, poids faible d'abord (Deflate, LZW...) --- }

Function MtLBits(N : LongInt) : LongInt;
Var C : LongInt;
Begin
  While MtBC < N Do
  Begin
    C := MtGetB;
    If C < 0 Then Begin C := 0; Inc(MtBOver); End;
    MtBB := MtBB Or (C Shl MtBC);
    Inc(MtBC, 8);
  End;
  MtLBits := MtBB And ((LongInt(1) Shl N) - 1);
  MtBB := MtBB Shr N;
  Dec(MtBC, N);
End;

Function MtLPeek(N : LongInt) : LongInt;
Var C : LongInt;
Begin
  While MtBC < N Do
  Begin
    C := MtGetB;
    If C < 0 Then Begin C := 0; Inc(MtBOver); End;
    MtBB := MtBB Or (C Shl MtBC);
    Inc(MtBC, 8);
  End;
  MtLPeek := MtBB And ((LongInt(1) Shl N) - 1);
End;

Procedure MtLDrop(N : LongInt);
Begin
  MtBB := MtBB Shr N;
  Dec(MtBC, N);
End;

Procedure MtLAlign;
Begin
  MtLDrop(MtBC And 7);
End;

{ --- lecture de bits, poids fort d'abord (LHA, ARJ, BZIP2...) --- }

Procedure MtMFill(N : LongInt);
Var C : LongInt;
Begin
  While MtBC < N Do
  Begin
    C := MtGetB;
    If C < 0 Then Begin C := 0; Inc(MtBOver); End;
    MtBB := (MtBB Shl 8) Or C;
    Inc(MtBC, 8);
  End;
End;

Function MtMPeek(N : LongInt) : LongInt;    { N <= 24 }
Begin
  If MtBC < N Then MtMFill(N);
  MtMPeek := (MtBB Shr (MtBC - N)) And ((LongInt(1) Shl N) - 1);
End;

Procedure MtMDrop(N : LongInt);
Begin
  Dec(MtBC, N);
End;

Function MtMBits(N : LongInt) : LongInt;   { N <= 24 }
Begin
  If N = 0 Then Begin MtMBits := 0; Exit; End;
  If MtBC < N Then MtMFill(N);
  Dec(MtBC, N);
  MtMBits := (MtBB Shr MtBC) And ((LongInt(1) Shl N) - 1);
End;

{ --- ecriture de bits vers l'archive --- }

Procedure MtLPut(V, N : LongInt);    { poids faible d'abord, N <= 24 }
Begin
  MtWB := MtWB Or ((V And ((LongInt(1) Shl N) - 1)) Shl MtWC);
  Inc(MtWC, N);
  While MtWC >= 8 Do
  Begin
    MtAwB(MtWB And 255);
    MtWB := MtWB Shr 8;
    Dec(MtWC, 8);
  End;
End;

Procedure MtLFlush;
Begin
  If MtWC > 0 Then MtAwB(MtWB And 255);
  MtWB := 0; MtWC := 0;
End;

Procedure MtMPut(V, N : LongInt);    { poids fort d'abord, N <= 24 }
Begin
  If N = 0 Then Exit;
  MtWB := (MtWB Shl N) Or (V And ((LongInt(1) Shl N) - 1));
  Inc(MtWC, N);
  While MtWC >= 8 Do
  Begin
    Dec(MtWC, 8);
    MtAwB((MtWB Shr MtWC) And 255);
  End;
End;

Procedure MtMPut32(V : LongInt);
Begin
  MtMPut((V Shr 16) And $FFFF, 16);
  MtMPut(V And $FFFF, 16);
End;

Procedure MtMFlush;
Begin
  If MtWC > 0 Then MtAwB((MtWB Shl (8 - MtWC)) And 255);
  MtWB := 0; MtWC := 0;
End;

{ ---------------------------------------------------------------------
  Huffman : longueurs limitees, codes canoniques, decodeur (poids fort)
  --------------------------------------------------------------------- }

Const
  MtHMax = 600;

Type
  THuffM = Record
    N, MaxLen, Single : LongInt;    { Single >= 0 : un seul symbole, sans bit }
    Count : Array[0..24] Of LongInt;
    Sym   : Array[0..MtHMax - 1] Of Word;
    Fast  : Array[0..1023] Of Word; { (sym Shl 5) Or longueur, $FFFF : plus long }
  End;

Var
  MtHFreq   : Array[0..2 * MtHMax] Of LongInt;
  MtHPar    : Array[0..2 * MtHMax] Of LongInt;
  MtHHeap   : Array[0..2 * MtHMax] Of LongInt;
  MtHOrd    : Array[0..MtHMax] Of LongInt;
  MtHW      : Array[0..MtHMax] Of LongInt;   { poids des feuilles }

{ longueurs de Huffman (au plus MaxLen bits) d'apres les frequences.
  Un symbole seul recoit la longueur 1. }
Procedure MtHuffLens(Freq : PMtLongs; N, MaxLen : LongInt; Lens : PMtBytes);
Var I, J, K, Nn, HN, A, B, NodeN, Overflow, D, T : LongInt;
    BlCount : Array[0..32] Of LongInt;

  Procedure Down(I : LongInt);
  Var J, V : LongInt;
  Begin
    V := MtHHeap[I];
    J := I * 2;
    While J <= HN Do
    Begin
      If (J < HN) And (MtHFreq[MtHHeap[J + 1]] < MtHFreq[MtHHeap[J]]) Then Inc(J);
      If MtHFreq[V] <= MtHFreq[MtHHeap[J]] Then Break;
      MtHHeap[I] := MtHHeap[J];
      I := J; J := I * 2;
    End;
    MtHHeap[I] := V;
  End;

Begin
  For I := 0 To N - 1 Do Lens^[I] := 0;
  Nn := 0;
  For I := 0 To N - 1 Do
    If Freq^[I] > 0 Then
    Begin
      MtHOrd[Nn] := I;
      Inc(Nn);
    End;
  If Nn = 0 Then Exit;
  If Nn = 1 Then
  Begin
    Lens^[MtHOrd[0]] := 1;
    Exit;
  End;
  { arbre de Huffman par un tas ; si une profondeur depasse MaxLen, les
    poids sont reduits de moitie et l'arbre refait (comme bzip2) : le code
    reste complet }
  For I := 0 To N - 1 Do MtHW[I] := Freq^[I];
  Repeat
    HN := 0;
    For I := 0 To N - 1 Do
    Begin
      MtHFreq[I] := MtHW[I];
      MtHPar[I] := -1;
      If MtHW[I] > 0 Then
      Begin
        Inc(HN);
        MtHHeap[HN] := I;
      End;
    End;
    For I := HN Div 2 DownTo 1 Do Down(I);
    NodeN := N;
    While HN > 1 Do
    Begin
      A := MtHHeap[1];
      MtHHeap[1] := MtHHeap[HN]; Dec(HN);
      Down(1);
      B := MtHHeap[1];
      MtHFreq[NodeN] := MtHFreq[A] + MtHFreq[B];
      MtHPar[NodeN] := -1;
      MtHPar[A] := NodeN; MtHPar[B] := NodeN;
      MtHHeap[1] := NodeN;
      Inc(NodeN);
      Down(1);
    End;
    { profondeurs }
    For I := 0 To 32 Do BlCount[I] := 0;
    Overflow := 0;
    For K := 0 To Nn - 1 Do
    Begin
      I := MtHOrd[K];
      D := 0; J := I;
      While MtHPar[J] >= 0 Do
      Begin
        Inc(D);
        J := MtHPar[J];
      End;
      If D > MaxLen Then Overflow := 1 Else Inc(BlCount[D]);
    End;
    If Overflow = 0 Then Break;
    For I := 0 To N - 1 Do
      If MtHW[I] > 0 Then MtHW[I] := 1 + MtHW[I] Div 2;
  Until False;
  { tri des symboles par frequence croissante (tri de Shell) }
  K := 1;
  While K < Nn Do K := K * 3 + 1;
  While K > 1 Do
  Begin
    K := K Div 3;
    For I := K To Nn - 1 Do
    Begin
      T := MtHOrd[I];
      J := I;
      While (J >= K) And ((Freq^[MtHOrd[J - K]] > Freq^[T]) Or
            ((Freq^[MtHOrd[J - K]] = Freq^[T]) And (MtHOrd[J - K] > T))) Do
      Begin
        MtHOrd[J] := MtHOrd[J - K];
        Dec(J, K);
      End;
      MtHOrd[J] := T;
    End;
  End;
  { les moins frequents recoivent les codes les plus longs }
  K := 0;
  For D := MaxLen DownTo 1 Do
    For J := 1 To BlCount[D] Do
    Begin
      Lens^[MtHOrd[K]] := D;
      Inc(K);
    End;
End;

{ codes canoniques (poids fort d'abord) }
Procedure MtHuffCodes(Lens : PMtBytes; N : LongInt; Codes : PMtLongs);
Var Cnt, Nxt : Array[0..32] Of LongInt; I, C : LongInt;
Begin
  For I := 0 To 32 Do Cnt[I] := 0;
  For I := 0 To N - 1 Do Inc(Cnt[Lens^[I]]);
  Cnt[0] := 0;
  C := 0;
  For I := 1 To 32 Do
  Begin
    C := ((C + Cnt[I - 1]) Shl 1) And $3FFFFFFF;
    Nxt[I] := C;
  End;
  For I := 0 To N - 1 Do
    If Lens^[I] <> 0 Then
    Begin
      Codes^[I] := Nxt[Lens^[I]];
      Inc(Nxt[Lens^[I]]);
    End
    Else Codes^[I] := 0;
End;

{ table de decodage (poids fort d'abord) ; Faux si les longueurs sont
  incoherentes (sur-souscription) }
Function MtHuffBuild(Var H : THuffM; Lens : PMtBytes; N : LongInt) : Boolean;
Var I, L, K, C, Idx, Left, Fill, Code : LongInt;
    Offs : Array[0..25] Of LongInt;
Begin
  MtHuffBuild := False;
  H.N := N; H.Single := -1;
  For I := 0 To 24 Do H.Count[I] := 0;
  H.MaxLen := 0;
  For I := 0 To N - 1 Do
  Begin
    If Lens^[I] > 24 Then Exit;
    Inc(H.Count[Lens^[I]]);
    If Lens^[I] > H.MaxLen Then H.MaxLen := Lens^[I];
  End;
  H.Count[0] := 0;
  Left := 1;
  For L := 1 To 24 Do
  Begin
    Left := Left Shl 1;
    Dec(Left, H.Count[L]);
    If Left < 0 Then Exit;
  End;
  Offs[1] := 0;
  For L := 1 To 24 Do Offs[L + 1] := Offs[L] + H.Count[L];
  For I := 0 To N - 1 Do
    If Lens^[I] <> 0 Then
    Begin
      H.Sym[Offs[Lens^[I]]] := I;
      Inc(Offs[Lens^[I]]);
    End;
  For I := 0 To 1023 Do H.Fast[I] := $FFFF;
  Code := 0; Idx := 0;
  For L := 1 To 10 Do
  Begin
    For K := 0 To H.Count[L] - 1 Do
    Begin
      C := (Code + K) Shl (10 - L);
      Fill := LongInt(1) Shl (10 - L);
      For I := 0 To Fill - 1 Do H.Fast[C + I] := (H.Sym[Idx + K] Shl 5) Or L;
    End;
    Inc(Idx, H.Count[L]);
    Code := (Code + H.Count[L]) Shl 1;
  End;
  MtHuffBuild := True;
End;

Function MtHuffDec(Var H : THuffM) : LongInt;
Var E, L, Code, First, Idx, Cnt, P : LongInt;
Begin
  If H.Single >= 0 Then
  Begin
    MtHuffDec := H.Single;
    Exit;
  End;
  E := H.Fast[MtMPeek(10)];
  If E <> $FFFF Then
  Begin
    MtMDrop(E And 31);
    MtHuffDec := E Shr 5;
    Exit;
  End;
  P := MtMPeek(24);
  Code := 0; First := 0; Idx := 0;
  For L := 1 To 24 Do
  Begin
    Code := Code Or ((P Shr (24 - L)) And 1);
    Cnt := H.Count[L];
    If Code - First < Cnt Then
    Begin
      MtMDrop(L);
      MtHuffDec := H.Sym[Idx + Code - First];
      Exit;
    End;
    Inc(Idx, Cnt);
    Inc(First, Cnt);
    First := First Shl 1;
    Code := Code Shl 1;
  End;
  MtMDrop(1);
  MtHuffDec := 0;
  If MtErr = 0 Then MtErr := AE_FORMAT;
End;

{ ---------------------------------------------------------------------
  Inflate (Deflate et Deflate64) : decodeur a tables, fenetre de 64 Ko
  --------------------------------------------------------------------- }

Const
  MtLBase : Array[0..28] Of LongInt = (3,4,5,6,7,8,9,10,11,13,15,17,19,23,27,31,
    35,43,51,59,67,83,99,115,131,163,195,227,258);
  MtLExt : Array[0..28] Of LongInt = (0,0,0,0,0,0,0,0,1,1,1,1,2,2,2,2,3,3,3,3,4,4,
    4,4,5,5,5,5,0);
  MtDBase : Array[0..31] Of LongInt = (1,2,3,4,5,7,9,13,17,25,33,49,65,97,129,193,
    257,385,513,769,1025,1537,2049,3073,4097,6145,8193,12289,16385,24577,32769,49153);
  MtDExt : Array[0..31] Of LongInt = (0,0,0,0,1,1,2,2,3,3,4,4,5,5,6,6,7,7,8,8,9,9,
    10,10,11,11,12,12,13,13,14,14);
  MtClOrd : Array[0..18] Of LongInt = (16,17,18,0,8,7,9,6,10,5,11,4,12,3,13,2,14,
    1,15);

Type
  THuffL = Record                { decodeur poids faible d'abord }
    Inv   : Boolean;                { bits inverses (Implode) }
    Count : Array[0..16] Of LongInt;
    Sym   : Array[0..319] Of Word;
    Fast  : Array[0..511] Of Word;  { (sym Shl 4) Or longueur ; $FFFF sinon }
  End;

Var
  MtWin : PMtBytes;              { fenetre glissante des decodeurs LZ77 }
  MtWinMask, MtWinPos : LongInt;
  MtHL, MtHD : THuffL;

Function MtRev(C, N : LongInt) : LongInt;
Var R, K : LongInt;
Begin
  R := 0;
  For K := 1 To N Do
  Begin
    R := (R Shl 1) Or (C And 1);
    C := C Shr 1;
  End;
  MtRev := R;
End;

Function MtHuffLBuild(Var H : THuffL; Lens : PMtBytes; N : LongInt) : Boolean;
Var I, L, K, Left, Code, Idx, R, Fill : LongInt; Offs : Array[0..17] Of LongInt;
Begin
  MtHuffLBuild := False;
  H.Inv := False;
  For I := 0 To 16 Do H.Count[I] := 0;
  For I := 0 To N - 1 Do
  Begin
    If Lens^[I] > 16 Then Exit;
    Inc(H.Count[Lens^[I]]);
  End;
  H.Count[0] := 0;
  Left := 1;
  For L := 1 To 16 Do
  Begin
    Left := Left Shl 1;
    Dec(Left, H.Count[L]);
    If Left < 0 Then Exit;
  End;
  Offs[1] := 0;
  For L := 1 To 16 Do Offs[L + 1] := Offs[L] + H.Count[L];
  For I := 0 To N - 1 Do
    If Lens^[I] <> 0 Then
    Begin
      H.Sym[Offs[Lens^[I]]] := I;
      Inc(Offs[Lens^[I]]);
    End;
  For I := 0 To 511 Do H.Fast[I] := $FFFF;
  Code := 0; Idx := 0;
  For L := 1 To 9 Do
  Begin
    For K := 0 To H.Count[L] - 1 Do
    Begin
      R := MtRev(Code + K, L);
      Fill := 0;
      While Fill < 512 Do
      Begin
        H.Fast[R + Fill] := (H.Sym[Idx + K] Shl 4) Or L;
        Inc(Fill, LongInt(1) Shl L);
      End;
    End;
    Inc(Idx, H.Count[L]);
    Code := (Code + H.Count[L]) Shl 1;
  End;
  MtHuffLBuild := True;
End;

Function MtHuffLDec(Var H : THuffL) : LongInt;
Var E, L, Code, First, Idx, Cnt, P : LongInt;
Begin
  P := MtLPeek(9);
  If H.Inv Then P := (Not P) And 511;
  E := H.Fast[P];
  If E <> $FFFF Then
  Begin
    MtLDrop(E And 15);
    MtHuffLDec := E Shr 4;
    Exit;
  End;
  Code := 0; First := 0; Idx := 0;
  For L := 1 To 16 Do
  Begin
    P := MtLBits(1);
    If H.Inv Then P := 1 - P;
    Code := Code Or P;
    Cnt := H.Count[L];
    If Code - First < Cnt Then
    Begin
      MtHuffLDec := H.Sym[Idx + Code - First];
      Exit;
    End;
    Inc(Idx, Cnt);
    Inc(First, Cnt);
    First := First Shl 1;
    Code := Code Shl 1;
  End;
  MtHuffLDec := 0;
  If MtErr = 0 Then MtErr := AE_FORMAT;
End;

Procedure MtWinPut(B : LongInt);
Begin
  MtWin^[MtWinPos] := B;
  MtWinPos := (MtWinPos + 1) And MtWinMask;
  MtPutB(B);
End;

Procedure MtWinCopy(Dist, Len : LongInt);
Var P : LongInt;
Begin
  P := (MtWinPos - Dist) And MtWinMask;
  While Len > 0 Do
  Begin
    MtWinPut(MtWin^[P]);
    P := (P + 1) And MtWinMask;
    Dec(Len);
  End;
End;

Function MtWinAlloc(Size : LongInt) : Boolean;
Begin
  GetMem(MtWin, Size);
  MtWinAlloc := MtWin <> Nil;
  If MtWin <> Nil Then FillChar(MtWin^, Size, 0);
  MtWinMask := Size - 1;
  MtWinPos := 0;
End;

Procedure MtWinFree(Size : LongInt);
Begin
  If MtWin <> Nil Then FreeMem(MtWin, Size);
  MtWin := Nil;
End;

{ decode un flux Deflate (D64 : Deflate64) ; Limit : arret apres Limit octets }
Procedure MtInflate(D64 : Boolean; Limit : LongInt);
Var Final, Typ, I, N, Sym, Len, Dist, NLen, NDist, NCode, Rep, Prev : LongInt;
    Lens : Array[0..319] Of Byte;
    CLens : Array[0..18] Of Byte;
    HC : THuffL;
Begin
  If Not MtWinAlloc(65536) Then Begin MtErr := AE_MEM; Exit; End;
  Repeat
    Final := MtLBits(1);
    Typ := MtLBits(2);
    If Typ = 0 Then
    Begin
      MtLAlign;
      N := MtLBits(16);
      I := MtLBits(16);
      If (N Xor $FFFF) <> I Then Begin MtErr := AE_FORMAT; Break; End;
      While (N > 0) And (MtErr = 0) Do
      Begin
        MtWinPut(MtLBits(8));
        Dec(N);
      End;
    End
    Else If Typ = 1 Then
    Begin
      For I := 0 To 143 Do Lens[I] := 8;
      For I := 144 To 255 Do Lens[I] := 9;
      For I := 256 To 279 Do Lens[I] := 7;
      For I := 280 To 287 Do Lens[I] := 8;
      MtHuffLBuild(MtHL, @Lens, 288);
      For I := 0 To 31 Do Lens[I] := 5;
      MtHuffLBuild(MtHD, @Lens, 32);
    End
    Else If Typ = 2 Then
    Begin
      NLen := MtLBits(5) + 257;
      NDist := MtLBits(5) + 1;
      NCode := MtLBits(4) + 4;
      For I := 0 To 18 Do CLens[I] := 0;
      For I := 0 To NCode - 1 Do CLens[MtClOrd[I]] := MtLBits(3);
      If Not MtHuffLBuild(HC, @CLens, 19) Then Begin MtErr := AE_FORMAT; Break; End;
      I := 0; Prev := 0;
      While (I < NLen + NDist) And (MtErr = 0) Do
      Begin
        Sym := MtHuffLDec(HC);
        If Sym < 16 Then
        Begin
          Lens[I] := Sym; Prev := Sym; Inc(I);
        End
        Else
        Begin
          If Sym = 16 Then Begin Rep := 3 + MtLBits(2); If I = 0 Then MtErr := AE_FORMAT; End
          Else If Sym = 17 Then Begin Rep := 3 + MtLBits(3); Prev := 0; End
          Else Begin Rep := 11 + MtLBits(7); Prev := 0; End;
          If I + Rep > NLen + NDist Then MtErr := AE_FORMAT;
          While (Rep > 0) And (MtErr = 0) Do
          Begin
            Lens[I] := Prev; Inc(I); Dec(Rep);
          End;
        End;
      End;
      If MtErr <> 0 Then Break;
      If Not MtHuffLBuild(MtHL, @Lens, NLen) Then Begin MtErr := AE_FORMAT; Break; End;
      If Not MtHuffLBuild(MtHD, PMtBytes(@Lens[NLen]), NDist) Then Begin MtErr := AE_FORMAT; Break; End;
    End
    Else
    Begin
      MtErr := AE_FORMAT;
      Break;
    End;
    If Typ <> 0 Then
      Repeat
        Sym := MtHuffLDec(MtHL);
        If Sym < 256 Then MtWinPut(Sym)
        Else If Sym > 256 Then
        Begin
          Sym := Sym - 257;
          If Sym > 28 Then Begin MtErr := AE_FORMAT; Break; End;
          If D64 And (Sym = 28) Then Len := 3 + MtLBits(16)
          Else Len := MtLBase[Sym] + MtLBits(MtLExt[Sym]);
          Sym := MtHuffLDec(MtHD);
          If (Sym > 31) Or ((Sym > 29) And Not D64) Then Begin MtErr := AE_FORMAT; Break; End;
          Dist := MtDBase[Sym] + MtLBits(MtDExt[Sym]);
          MtWinCopy(Dist, Len);
        End;
        If MtBOver > 8 Then MtErr := AE_FORMAT;
      Until (Sym = 256) Or (MtErr <> 0) Or ((Limit >= 0) And (MtOutN > Limit));
    If MtBOver > 8 Then MtErr := AE_FORMAT;
  Until (Final <> 0) Or (MtErr <> 0) Or ((Limit >= 0) And (MtOutN > Limit));
  MtWinFree(65536);
End;

{ ---------------------------------------------------------------------
  Deflate (compression) : zlib porte en Pascal, repris de TOOLS/MKZEXE.PAS
  (lui-meme repris de APPS/ANYMP4.PAS) ; flux brut (sans en-tete zlib).
  --------------------------------------------------------------------- }

Const
  ZLWSize = 32768;
  ZLWMask = 32767;
  ZLHashMask = 32767;
  ZLHashShift = 5;
  ZLLitBuf = 16384;
  ZLPendSize = 65536;
  ZLSymEnd = 49149;
  ZLWinSize = 65536;
  ZLMaxDist = 32506;
  ZLMinLook = 262;
  ZLHeapSize = 573;
  ZLCfg : Array[0..39] Of LongInt = (
    0,0,0,0, 4,4,8,4, 4,5,16,8, 4,6,32,32, 4,4,16,16, 8,16,32,32,
    8,16,128,128, 8,32,128,256, 32,128,258,1024, 32,258,258,4096);
  ZLExtraL : Array[0..28] Of LongInt = (0,0,0,0,0,0,0,0,1,1,1,1,2,2,2,2,3,3,3,3,4,
    4,4,4,5,5,5,5,0);
  ZLExtraD : Array[0..29] Of LongInt = (0,0,0,0,1,1,2,2,3,3,4,4,5,5,6,6,7,7,8,8,9,
    9,10,10,11,11,12,12,13,13);
  ZLExtraBL : Array[0..18] Of LongInt = (0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,2,3,7);
  ZLBLOrder : Array[0..18] Of Byte = (16,17,18,0,8,7,9,6,10,5,11,4,12,3,13,2,14,1,
    15);

Type
  ZLCt = Record
    Fc, Dl : Word;
  End;
  ZLTree = Array[0..572] Of ZLCt;
  ZLWArr = Array[0..65535] Of Word;
  PZLWArr = ^ZLWArr;

Var
  ZLIn, ZLOut, ZLWin, ZLPend : PMtBytes;
  ZLInPos, ZLAvailIn, ZLOutPos, ZLAvailOut : LongInt;
  ZLTotalIn, ZLTotalOut : LongInt;
  ZLPrev, ZLHead : PZLWArr;
  ZLDynL, ZLDynD, ZLBlT, ZLStL, ZLStD : ZLTree;
  ZLLMax, ZLDMax, ZLBMax : LongInt;
  ZLHeap : Array[0..572] Of LongInt;
  ZLDepth : Array[0..572] Of Byte;
  ZLBlCount : Array[0..15] Of Word;
  ZLLenCode : Array[0..255] Of Byte;
  ZLDistCode : Array[0..511] Of Byte;
  ZLBaseLen : Array[0..28] Of LongInt;
  ZLBaseDist : Array[0..29] Of LongInt;
  ZLStaticDone : Boolean;
  ZLHeapLen, ZLHeapMax : LongInt;
  ZLOptLen, ZLStaticLen : LongInt;
  ZLSymNext, ZLMatches, ZLPending, ZLPendOut : LongInt;
  ZLBiBuf, ZLBiValid : LongInt;
  ZLStatus, ZLLevel, ZLLastFlush : LongInt;
  ZLStrStart, ZLBlockStart, ZLLookahead, ZLInsert, ZLInsH : LongInt;
  ZLMatchLen, ZLPrevLen, ZLMatchStart, ZLPrevMatch, ZLMatchAvail : LongInt;
  ZLMaxLazy, ZLGood, ZLNice, ZLMaxChain : LongInt;
  ZLHighWater : LongInt;

Procedure ZLPutByte(C : LongInt);
Begin
  ZLPend^[ZLPending] := C And 255; Inc(ZLPending);
End;

Procedure ZLPutShort(W : LongInt);
Begin
  ZLPutByte(W And 255); ZLPutByte((W Shr 8) And 255);
End;

Procedure ZLSendBits(Value, Len : LongInt);
Begin
  Value := Value And $FFFF;
  If ZLBiValid > 16 - Len Then
  Begin
    ZLBiBuf := (ZLBiBuf Or (Value Shl ZLBiValid)) And $FFFF;
    ZLPutShort(ZLBiBuf);
    ZLBiBuf := Value Shr (16 - ZLBiValid);
    ZLBiValid := ZLBiValid + Len - 16;
  End
  Else
  Begin
    ZLBiBuf := (ZLBiBuf Or (Value Shl ZLBiValid)) And $FFFF;
    ZLBiValid := ZLBiValid + Len;
  End;
End;

Procedure ZLBiFlush;
Begin
  If ZLBiValid = 16 Then
  Begin
    ZLPutShort(ZLBiBuf); ZLBiBuf := 0; ZLBiValid := 0;
  End
  Else If ZLBiValid >= 8 Then
  Begin
    ZLPutByte(ZLBiBuf); ZLBiBuf := ZLBiBuf Shr 8; ZLBiValid := ZLBiValid - 8;
  End;
End;

Procedure ZLBiWindup;
Begin
  If ZLBiValid > 8 Then ZLPutShort(ZLBiBuf)
  Else If ZLBiValid > 0 Then ZLPutByte(ZLBiBuf);
  ZLBiBuf := 0; ZLBiValid := 0;
End;

Function ZLBiReverse(Code, Len : LongInt) : LongInt;
Var Res : LongInt;
Begin
  Res := 0;
  Repeat
    Res := Res Or (Code And 1); Code := Code Shr 1; Res := Res Shl 1; Dec(Len);
  Until Len <= 0;
  ZLBiReverse := Res Shr 1;
End;

Procedure ZLGenCodes(Var Tree : ZLTree; MaxCode : LongInt);
Var NextCode : Array[0..15] Of LongInt; Code, Bits, N, Len : LongInt;
Begin
  Code := 0;
  For Bits := 1 To 15 Do
  Begin
    Code := ((Code + ZLBlCount[Bits - 1]) Shl 1) And $FFFF; NextCode[Bits] := Code;
  End;
  For N := 0 To MaxCode Do
  Begin
    Len := Tree[N].Dl;
    If Len <> 0 Then
    Begin
      Tree[N].Fc := ZLBiReverse(NextCode[Len], Len);
      NextCode[Len] := (NextCode[Len] + 1) And $FFFF;
    End;
  End;
End;

Procedure ZLStaticInit;
Var N, Bits, Length, Code, Dist : LongInt;
Begin
  If ZLStaticDone Then Exit;
  Length := 0;
  For Code := 0 To 27 Do
  Begin
    ZLBaseLen[Code] := Length;
    For N := 0 To (1 Shl ZLExtraL[Code]) - 1 Do
    Begin
      ZLLenCode[Length] := Code; Inc(Length);
    End;
  End;
  ZLLenCode[Length - 1] := 28;
  Dist := 0;
  For Code := 0 To 15 Do
  Begin
    ZLBaseDist[Code] := Dist;
    For N := 0 To (1 Shl ZLExtraD[Code]) - 1 Do
    Begin
      ZLDistCode[Dist] := Code; Inc(Dist);
    End;
  End;
  Dist := Dist Shr 7;
  For Code := 16 To 29 Do
  Begin
    ZLBaseDist[Code] := Dist Shl 7;
    For N := 0 To (1 Shl (ZLExtraD[Code] - 7)) - 1 Do
    Begin
      ZLDistCode[256 + Dist] := Code; Inc(Dist);
    End;
  End;
  For Bits := 0 To 15 Do ZLBlCount[Bits] := 0;
  N := 0;
  While N <= 143 Do Begin ZLStL[N].Dl := 8; Inc(ZLBlCount[8]); Inc(N); End;
  While N <= 255 Do Begin ZLStL[N].Dl := 9; Inc(ZLBlCount[9]); Inc(N); End;
  While N <= 279 Do Begin ZLStL[N].Dl := 7; Inc(ZLBlCount[7]); Inc(N); End;
  While N <= 287 Do Begin ZLStL[N].Dl := 8; Inc(ZLBlCount[8]); Inc(N); End;
  ZLGenCodes(ZLStL, 287);
  For N := 0 To 29 Do
  Begin
    ZLStD[N].Dl := 5; ZLStD[N].Fc := ZLBiReverse(N, 5);
  End;
  ZLStaticDone := True;
End;

Function ZLDCode(Dist : LongInt) : LongInt;
Begin
  If Dist < 256 Then ZLDCode := ZLDistCode[Dist] Else ZLDCode := ZLDistCode[256 + (Dist Shr 7)];
End;

Procedure ZLInitBlock;
Var N : LongInt;
Begin
  For N := 0 To 285 Do ZLDynL[N].Fc := 0;
  For N := 0 To 29 Do ZLDynD[N].Fc := 0;
  For N := 0 To 18 Do ZLBlT[N].Fc := 0;
  ZLDynL[256].Fc := 1;
  ZLOptLen := 0; ZLStaticLen := 0; ZLSymNext := 0; ZLMatches := 0;
End;

Function ZLSmaller(Var Tree : ZLTree; N, M : LongInt) : Boolean;
Begin
  ZLSmaller := (Tree[N].Fc < Tree[M].Fc) Or ((Tree[N].Fc = Tree[M].Fc) And (ZLDepth[N] <= ZLDepth[M]));
End;

Procedure ZLPqDownHeap(Var Tree : ZLTree; K : LongInt);
Var V, J : LongInt;
Begin
  V := ZLHeap[K]; J := K Shl 1;
  While J <= ZLHeapLen Do
  Begin
    If (J < ZLHeapLen) And ZLSmaller(Tree, ZLHeap[J + 1], ZLHeap[J]) Then Inc(J);
    If ZLSmaller(Tree, V, ZLHeap[J]) Then Break;
    ZLHeap[K] := ZLHeap[J]; K := J; J := J Shl 1;
  End;
  ZLHeap[K] := V;
End;

Procedure ZLGenBitLen(Var Tree : ZLTree; Which, MaxCode : LongInt);
Var Base, MaxLength, H, N, M, Bits, XBits, Overflow, F : LongInt;
Begin
  Overflow := 0;
  Case Which Of
    0 : Begin Base := 257; MaxLength := 15; End;
    1 : Begin Base := 0; MaxLength := 15; End;
  Else
    Begin Base := 0; MaxLength := 7; End;
  End;
  For Bits := 0 To 15 Do ZLBlCount[Bits] := 0;
  Tree[ZLHeap[ZLHeapMax]].Dl := 0;
  For H := ZLHeapMax + 1 To ZLHeapSize - 1 Do
  Begin
    N := ZLHeap[H];
    Bits := Tree[Tree[N].Dl].Dl + 1;
    If Bits > MaxLength Then Begin Bits := MaxLength; Inc(Overflow); End;
    Tree[N].Dl := Bits;
    If N <= MaxCode Then
    Begin
      Inc(ZLBlCount[Bits]);
      XBits := 0;
      If N >= Base Then
      Begin
        Case Which Of
          0 : XBits := ZLExtraL[N - Base];
          1 : XBits := ZLExtraD[N - Base];
        Else
          XBits := ZLExtraBL[N - Base];
        End;
      End;
      F := Tree[N].Fc;
      ZLOptLen := ZLOptLen + F * (Bits + XBits);
      If Which = 0 Then ZLStaticLen := ZLStaticLen + F * (ZLStL[N].Dl + XBits)
      Else If Which = 1 Then ZLStaticLen := ZLStaticLen + F * (ZLStD[N].Dl + XBits);
    End;
  End;
  If Overflow = 0 Then Exit;
  H := ZLHeapSize;
  Repeat
    Bits := MaxLength - 1;
    While ZLBlCount[Bits] = 0 Do Dec(Bits);
    Dec(ZLBlCount[Bits]);
    ZLBlCount[Bits + 1] := ZLBlCount[Bits + 1] + 2;
    Dec(ZLBlCount[MaxLength]);
    Overflow := Overflow - 2;
  Until Overflow <= 0;
  Bits := MaxLength;
  While Bits <> 0 Do
  Begin
    N := ZLBlCount[Bits];
    While N <> 0 Do
    Begin
      Dec(H); M := ZLHeap[H];
      If M <= MaxCode Then
      Begin
        If Tree[M].Dl <> Bits Then
        Begin
          ZLOptLen := ZLOptLen + (Bits - Tree[M].Dl) * Tree[M].Fc;
          Tree[M].Dl := Bits;
        End;
        Dec(N);
      End;
    End;
    Dec(Bits);
  End;
End;

Procedure ZLBuildTree(Var Tree : ZLTree; Which : LongInt; Var MaxCodeOut : LongInt);
Var Elems, N, M, Node, MaxCode : LongInt;
Begin
  Case Which Of
    0 : Elems := 286;
    1 : Elems := 30;
  Else
    Elems := 19;
  End;
  MaxCode := -1; ZLHeapLen := 0; ZLHeapMax := ZLHeapSize;
  For N := 0 To Elems - 1 Do
  Begin
    If Tree[N].Fc <> 0 Then
    Begin
      Inc(ZLHeapLen); ZLHeap[ZLHeapLen] := N; MaxCode := N; ZLDepth[N] := 0;
    End
    Else Tree[N].Dl := 0;
  End;
  While ZLHeapLen < 2 Do
  Begin
    Inc(ZLHeapLen);
    If MaxCode < 2 Then Begin Inc(MaxCode); Node := MaxCode; End Else Node := 0;
    ZLHeap[ZLHeapLen] := Node;
    Tree[Node].Fc := 1; ZLDepth[Node] := 0;
    Dec(ZLOptLen);
    If Which = 0 Then ZLStaticLen := ZLStaticLen - ZLStL[Node].Dl
    Else If Which = 1 Then ZLStaticLen := ZLStaticLen - ZLStD[Node].Dl;
  End;
  MaxCodeOut := MaxCode;
  For N := ZLHeapLen Div 2 DownTo 1 Do ZLPqDownHeap(Tree, N);
  Node := Elems;
  Repeat
    N := ZLHeap[1];
    ZLHeap[1] := ZLHeap[ZLHeapLen]; Dec(ZLHeapLen);
    ZLPqDownHeap(Tree, 1);
    M := ZLHeap[1];
    Dec(ZLHeapMax); ZLHeap[ZLHeapMax] := N;
    Dec(ZLHeapMax); ZLHeap[ZLHeapMax] := M;
    Tree[Node].Fc := (Tree[N].Fc + Tree[M].Fc) And $FFFF;
    If ZLDepth[N] >= ZLDepth[M] Then ZLDepth[Node] := ZLDepth[N] + 1 Else ZLDepth[Node] := ZLDepth[M] + 1;
    Tree[N].Dl := Node; Tree[M].Dl := Node;
    ZLHeap[1] := Node; Inc(Node);
    ZLPqDownHeap(Tree, 1);
  Until ZLHeapLen < 2;
  Dec(ZLHeapMax); ZLHeap[ZLHeapMax] := ZLHeap[1];
  ZLGenBitLen(Tree, Which, MaxCode);
  ZLGenCodes(Tree, MaxCode);
End;

Procedure ZLScanTree(Var Tree : ZLTree; MaxCode : LongInt);
Var N, PrevLen, CurLen, NextLen, Count, MaxCount, MinCount : LongInt;
Begin
  PrevLen := -1; NextLen := Tree[0].Dl; Count := 0; MaxCount := 7; MinCount := 4;
  If NextLen = 0 Then Begin MaxCount := 138; MinCount := 3; End;
  Tree[MaxCode + 1].Dl := $FFFF;
  For N := 0 To MaxCode Do
  Begin
    CurLen := NextLen; NextLen := Tree[N + 1].Dl;
    Inc(Count);
    If (Count < MaxCount) And (CurLen = NextLen) Then Continue
    Else If Count < MinCount Then ZLBlT[CurLen].Fc := (ZLBlT[CurLen].Fc + Count) And $FFFF
    Else If CurLen <> 0 Then
    Begin
      If CurLen <> PrevLen Then ZLBlT[CurLen].Fc := (ZLBlT[CurLen].Fc + 1) And $FFFF;
      ZLBlT[16].Fc := (ZLBlT[16].Fc + 1) And $FFFF;
    End
    Else If Count <= 10 Then ZLBlT[17].Fc := (ZLBlT[17].Fc + 1) And $FFFF
    Else ZLBlT[18].Fc := (ZLBlT[18].Fc + 1) And $FFFF;
    Count := 0; PrevLen := CurLen;
    If NextLen = 0 Then Begin MaxCount := 138; MinCount := 3; End
    Else If CurLen = NextLen Then Begin MaxCount := 6; MinCount := 3; End
    Else Begin MaxCount := 7; MinCount := 4; End;
  End;
End;

Procedure ZLSendCode(C : LongInt; Var Tree : ZLTree);
Begin
  ZLSendBits(Tree[C].Fc, Tree[C].Dl);
End;

Procedure ZLSendTree(Var Tree : ZLTree; MaxCode : LongInt);
Var N, PrevLen, CurLen, NextLen, Count, MaxCount, MinCount : LongInt;
Begin
  PrevLen := -1; NextLen := Tree[0].Dl; Count := 0; MaxCount := 7; MinCount := 4;
  If NextLen = 0 Then Begin MaxCount := 138; MinCount := 3; End;
  For N := 0 To MaxCode Do
  Begin
    CurLen := NextLen; NextLen := Tree[N + 1].Dl;
    Inc(Count);
    If (Count < MaxCount) And (CurLen = NextLen) Then Continue
    Else If Count < MinCount Then
    Begin
      Repeat
        ZLSendCode(CurLen, ZLBlT); Dec(Count);
      Until Count = 0;
    End
    Else If CurLen <> 0 Then
    Begin
      If CurLen <> PrevLen Then
      Begin
        ZLSendCode(CurLen, ZLBlT); Dec(Count);
      End;
      ZLSendCode(16, ZLBlT); ZLSendBits(Count - 3, 2);
    End
    Else If Count <= 10 Then
    Begin
      ZLSendCode(17, ZLBlT); ZLSendBits(Count - 3, 3);
    End
    Else
    Begin
      ZLSendCode(18, ZLBlT); ZLSendBits(Count - 11, 7);
    End;
    Count := 0; PrevLen := CurLen;
    If NextLen = 0 Then Begin MaxCount := 138; MinCount := 3; End
    Else If CurLen = NextLen Then Begin MaxCount := 6; MinCount := 3; End
    Else Begin MaxCount := 7; MinCount := 4; End;
  End;
End;

Function ZLBuildBlTree : LongInt;
Var MaxBlIndex : LongInt;
Begin
  ZLScanTree(ZLDynL, ZLLMax);
  ZLScanTree(ZLDynD, ZLDMax);
  ZLBuildTree(ZLBlT, 2, ZLBMax);
  MaxBlIndex := 18;
  While MaxBlIndex >= 3 Do
  Begin
    If ZLBlT[ZLBLOrder[MaxBlIndex]].Dl <> 0 Then Break;
    Dec(MaxBlIndex);
  End;
  ZLOptLen := ZLOptLen + 3 * (MaxBlIndex + 1) + 5 + 5 + 4;
  ZLBuildBlTree := MaxBlIndex;
End;

Procedure ZLSendAllTrees(LCodes, DCodes, BlCodes : LongInt);
Var Rank : LongInt;
Begin
  ZLSendBits(LCodes - 257, 5);
  ZLSendBits(DCodes - 1, 5);
  ZLSendBits(BlCodes - 4, 4);
  For Rank := 0 To BlCodes - 1 Do ZLSendBits(ZLBlT[ZLBLOrder[Rank]].Dl, 3);
  ZLSendTree(ZLDynL, LCodes - 1);
  ZLSendTree(ZLDynD, DCodes - 1);
End;

Procedure ZLStoredBlock(BufAt : LongInt; StoredLen : LongInt; Last : LongInt);
Begin
  ZLSendBits(Last, 3);
  ZLBiWindup;
  ZLPutShort(StoredLen And $FFFF);
  ZLPutShort((Not StoredLen) And $FFFF);
  If StoredLen <> 0 Then Move(ZLWin^[BufAt], ZLPend^[ZLPending], StoredLen);
  Inc(ZLPending, StoredLen);
End;

Procedure ZLCompressBlock(Var LTree, DTree : ZLTree);
Var Dist, Lc, Sx, Code, Extra : LongInt;
Begin
  Sx := 0;
  If ZLSymNext <> 0 Then
    Repeat
      Dist := ZLPend^[ZLLitBuf + Sx]; Inc(Sx);
      Dist := Dist + ZLPend^[ZLLitBuf + Sx] * 256; Inc(Sx);
      Lc := ZLPend^[ZLLitBuf + Sx]; Inc(Sx);
      If Dist = 0 Then ZLSendCode(Lc, LTree)
      Else
      Begin
        Code := ZLLenCode[Lc];
        ZLSendCode(Code + 257, LTree);
        Extra := ZLExtraL[Code];
        If Extra <> 0 Then
        Begin
          Lc := Lc - ZLBaseLen[Code]; ZLSendBits(Lc, Extra);
        End;
        Dec(Dist);
        Code := ZLDCode(Dist);
        ZLSendCode(Code, DTree);
        Extra := ZLExtraD[Code];
        If Extra <> 0 Then
        Begin
          Dist := Dist - ZLBaseDist[Code]; ZLSendBits(Dist, Extra);
        End;
      End;
    Until Sx >= ZLSymNext;
  ZLSendCode(256, LTree);
End;

Procedure ZLFlushBlock(BufAt, StoredLen, Last : LongInt);
Var OptLenB, StaticLenB, MaxBlIndex : LongInt;
Begin
  MaxBlIndex := 0;
  If ZLLevel > 0 Then
  Begin
    ZLBuildTree(ZLDynL, 0, ZLLMax);
    ZLBuildTree(ZLDynD, 1, ZLDMax);
    MaxBlIndex := ZLBuildBlTree;
    OptLenB := (ZLOptLen + 3 + 7) Shr 3;
    StaticLenB := (ZLStaticLen + 3 + 7) Shr 3;
    If StaticLenB <= OptLenB Then OptLenB := StaticLenB;
  End
  Else
  Begin
    OptLenB := StoredLen + 5; StaticLenB := OptLenB;
  End;
  If (StoredLen + 4 <= OptLenB) And (BufAt >= 0) Then ZLStoredBlock(BufAt, StoredLen, Last)
  Else If StaticLenB = OptLenB Then
  Begin
    ZLSendBits(2 + Last, 3);
    ZLCompressBlock(ZLStL, ZLStD);
  End
  Else
  Begin
    ZLSendBits(4 + Last, 3);
    ZLSendAllTrees(ZLLMax + 1, ZLDMax + 1, MaxBlIndex + 1);
    ZLCompressBlock(ZLDynL, ZLDynD);
  End;
  ZLInitBlock;
  If Last <> 0 Then ZLBiWindup;
End;

Function ZLTallyLit(C : LongInt) : Boolean;
Begin
  ZLPend^[ZLLitBuf + ZLSymNext] := 0; Inc(ZLSymNext);
  ZLPend^[ZLLitBuf + ZLSymNext] := 0; Inc(ZLSymNext);
  ZLPend^[ZLLitBuf + ZLSymNext] := C; Inc(ZLSymNext);
  ZLDynL[C].Fc := (ZLDynL[C].Fc + 1) And $FFFF;
  ZLTallyLit := ZLSymNext = ZLSymEnd;
End;

Function ZLTallyDist(Dist, Len : LongInt) : Boolean;
Var Code : LongInt;
Begin
  Dist := Dist And $FFFF; Len := Len And 255;
  ZLPend^[ZLLitBuf + ZLSymNext] := Dist And 255; Inc(ZLSymNext);
  ZLPend^[ZLLitBuf + ZLSymNext] := Dist Shr 8; Inc(ZLSymNext);
  ZLPend^[ZLLitBuf + ZLSymNext] := Len; Inc(ZLSymNext);
  Dec(Dist);
  Code := ZLLenCode[Len] + 257;
  ZLDynL[Code].Fc := (ZLDynL[Code].Fc + 1) And $FFFF;
  Code := ZLDCode(Dist);
  ZLDynD[Code].Fc := (ZLDynD[Code].Fc + 1) And $FFFF;
  ZLTallyDist := ZLSymNext = ZLSymEnd;
End;

Procedure ZLClearHash;
Begin
  FillChar(ZLHead^, ZLWSize * 2, 0);
End;

Procedure ZLSlideHash;
Var N, M : LongInt;
Begin
  For N := 0 To ZLWSize - 1 Do
  Begin
    M := ZLHead^[N];
    If M >= ZLWSize Then ZLHead^[N] := M - ZLWSize Else ZLHead^[N] := 0;
    M := ZLPrev^[N];
    If M >= ZLWSize Then ZLPrev^[N] := M - ZLWSize Else ZLPrev^[N] := 0;
  End;
End;

Function ZLReadBuf(Buf : PMtBytes; At, Size : LongInt) : LongInt;
Var Len : LongInt;
Begin
  Len := ZLAvailIn; If Len > Size Then Len := Size;
  If Len = 0 Then Begin ZLReadBuf := 0; Exit; End;
  Dec(ZLAvailIn, Len);
  Move(ZLIn^[ZLInPos], Buf^[At], Len);
  Inc(ZLInPos, Len); Inc(ZLTotalIn, Len);
  ZLReadBuf := Len;
End;

Procedure ZLUpdHash(C : LongInt);
Begin
  ZLInsH := ((ZLInsH Shl ZLHashShift) Xor C) And ZLHashMask;
End;

Function ZLInsertString(Str : LongInt) : LongInt;
Var H : LongInt;
Begin
  ZLUpdHash(ZLWin^[Str + 2]);
  H := ZLHead^[ZLInsH];
  ZLPrev^[Str And ZLWMask] := H;
  ZLHead^[ZLInsH] := Str;
  ZLInsertString := H;
End;

Procedure ZLFillWindow;
Var N, More, Str, Curr, Init : LongInt;
Begin
  Repeat
    More := ZLWinSize - ZLLookahead - ZLStrStart;
    If ZLStrStart >= ZLWSize + ZLMaxDist Then
    Begin
      Move(ZLWin^[ZLWSize], ZLWin^[0], ZLWSize - More);
      Dec(ZLMatchStart, ZLWSize);
      Dec(ZLStrStart, ZLWSize);
      Dec(ZLBlockStart, ZLWSize);
      If ZLInsert > ZLStrStart Then ZLInsert := ZLStrStart;
      ZLSlideHash;
      Inc(More, ZLWSize);
    End;
    If ZLAvailIn = 0 Then Break;
    N := ZLReadBuf(ZLWin, ZLStrStart + ZLLookahead, More);
    Inc(ZLLookahead, N);
    If ZLLookahead + ZLInsert >= 3 Then
    Begin
      Str := ZLStrStart - ZLInsert;
      ZLInsH := ZLWin^[Str];
      ZLUpdHash(ZLWin^[Str + 1]);
      While ZLInsert <> 0 Do
      Begin
        ZLUpdHash(ZLWin^[Str + 2]);
        ZLPrev^[Str And ZLWMask] := ZLHead^[ZLInsH];
        ZLHead^[ZLInsH] := Str;
        Inc(Str); Dec(ZLInsert);
        If ZLLookahead + ZLInsert < 3 Then Break;
      End;
    End;
  Until (ZLLookahead >= ZLMinLook) Or (ZLAvailIn = 0);
  If ZLHighWater < ZLWinSize Then
  Begin
    Curr := ZLStrStart + ZLLookahead;
    If ZLHighWater < Curr Then
    Begin
      Init := ZLWinSize - Curr; If Init > 258 Then Init := 258;
      FillChar(ZLWin^[Curr], Init, 0);
      ZLHighWater := Curr + Init;
    End
    Else If ZLHighWater < Curr + 258 Then
    Begin
      Init := Curr + 258 - ZLHighWater;
      If Init > ZLWinSize - ZLHighWater Then Init := ZLWinSize - ZLHighWater;
      FillChar(ZLWin^[ZLHighWater], Init, 0);
      Inc(ZLHighWater, Init);
    End;
  End;
End;

Function ZLLongestMatch(CurMatch : LongInt) : LongInt;
Var Chain, Scan, Match, S, M, Len, BestLen, NiceMatch, Limit, StrEnd : LongInt;
    End1, End0 : Byte;
Begin
  Chain := ZLMaxChain; Scan := ZLStrStart; BestLen := ZLPrevLen; NiceMatch := ZLNice;
  If ZLStrStart > ZLMaxDist Then Limit := ZLStrStart - ZLMaxDist Else Limit := 0;
  StrEnd := ZLStrStart + 258;
  End1 := ZLWin^[Scan + BestLen - 1]; End0 := ZLWin^[Scan + BestLen];
  If ZLPrevLen >= ZLGood Then Chain := Chain Shr 2;
  If NiceMatch > ZLLookahead Then NiceMatch := ZLLookahead;
  Repeat
    Match := CurMatch;
    If (ZLWin^[Match + BestLen] = End0) And (ZLWin^[Match + BestLen - 1] = End1)
       And (ZLWin^[Match] = ZLWin^[Scan]) And (ZLWin^[Match + 1] = ZLWin^[Scan + 1]) Then
    Begin
      S := Scan + 2; M := Match + 2;
      Repeat
        Inc(S); Inc(M);
      Until (ZLWin^[S] <> ZLWin^[M]) Or (S >= StrEnd);
      Len := 258 - (StrEnd - S);
      If Len > BestLen Then
      Begin
        ZLMatchStart := CurMatch; BestLen := Len;
        If Len >= NiceMatch Then Break;
        End1 := ZLWin^[Scan + BestLen - 1]; End0 := ZLWin^[Scan + BestLen];
      End;
    End;
    CurMatch := ZLPrev^[CurMatch And ZLWMask];
    If CurMatch <= Limit Then Break;
    Dec(Chain);
  Until Chain = 0;
  If BestLen <= ZLLookahead Then ZLLongestMatch := BestLen Else ZLLongestMatch := ZLLookahead;
End;

Procedure ZLFlushPending;
Var Len : LongInt;
Begin
  ZLBiFlush;
  Len := ZLPending; If Len > ZLAvailOut Then Len := ZLAvailOut;
  If Len = 0 Then Exit;
  Move(ZLPend^[ZLPendOut], ZLOut^[ZLOutPos], Len);
  Inc(ZLOutPos, Len); Inc(ZLPendOut, Len); Inc(ZLTotalOut, Len);
  Dec(ZLAvailOut, Len); Dec(ZLPending, Len);
  If ZLPending = 0 Then ZLPendOut := 0;
End;

Procedure ZLFlushBlockOnly(Last : LongInt);
Begin
  If ZLBlockStart >= 0 Then ZLFlushBlock(ZLBlockStart, ZLStrStart - ZLBlockStart, Last)
  Else ZLFlushBlock(-1, ZLStrStart - ZLBlockStart, Last);
  ZLBlockStart := ZLStrStart;
  ZLFlushPending;
End;

Function ZLDeflateFast(Flush : LongInt) : LongInt;
Var HashHead : LongInt; Fl : Boolean;
Begin
  Repeat
    If ZLLookahead < ZLMinLook Then
    Begin
      ZLFillWindow;
      If (ZLLookahead < ZLMinLook) And (Flush = 0) Then Begin ZLDeflateFast := 0; Exit; End;
      If ZLLookahead = 0 Then Break;
    End;
    HashHead := 0;
    If ZLLookahead >= 3 Then HashHead := ZLInsertString(ZLStrStart);
    If (HashHead <> 0) And (ZLStrStart - HashHead <= ZLMaxDist) Then ZLMatchLen := ZLLongestMatch(HashHead);
    If ZLMatchLen >= 3 Then
    Begin
      Fl := ZLTallyDist(ZLStrStart - ZLMatchStart, ZLMatchLen - 3);
      Dec(ZLLookahead, ZLMatchLen);
      If (ZLMatchLen <= ZLMaxLazy) And (ZLLookahead >= 3) Then
      Begin
        Dec(ZLMatchLen);
        Repeat
          Inc(ZLStrStart);
          HashHead := ZLInsertString(ZLStrStart);
          Dec(ZLMatchLen);
        Until ZLMatchLen = 0;
        Inc(ZLStrStart);
      End
      Else
      Begin
        Inc(ZLStrStart, ZLMatchLen);
        ZLMatchLen := 0;
        ZLInsH := ZLWin^[ZLStrStart];
        ZLUpdHash(ZLWin^[ZLStrStart + 1]);
      End;
    End
    Else
    Begin
      Fl := ZLTallyLit(ZLWin^[ZLStrStart]);
      Dec(ZLLookahead); Inc(ZLStrStart);
    End;
    If Fl Then
    Begin
      ZLFlushBlockOnly(0);
      If ZLAvailOut = 0 Then Begin ZLDeflateFast := 0; Exit; End;
    End;
  Until False;
  If ZLStrStart < 2 Then ZLInsert := ZLStrStart Else ZLInsert := 2;
  If Flush = 4 Then
  Begin
    ZLFlushBlockOnly(1);
    If ZLAvailOut = 0 Then ZLDeflateFast := 2 Else ZLDeflateFast := 3;
    Exit;
  End;
  If ZLSymNext <> 0 Then
  Begin
    ZLFlushBlockOnly(0);
    If ZLAvailOut = 0 Then Begin ZLDeflateFast := 0; Exit; End;
  End;
  ZLDeflateFast := 1;
End;

Function ZLDeflateSlow(Flush : LongInt) : LongInt;
Var HashHead, MaxInsert : LongInt; Fl : Boolean;
Begin
  Fl := False;
  Repeat
    If ZLLookahead < ZLMinLook Then
    Begin
      ZLFillWindow;
      If (ZLLookahead < ZLMinLook) And (Flush = 0) Then Begin ZLDeflateSlow := 0; Exit; End;
      If ZLLookahead = 0 Then Break;
    End;
    HashHead := 0;
    If ZLLookahead >= 3 Then HashHead := ZLInsertString(ZLStrStart);
    ZLPrevLen := ZLMatchLen; ZLPrevMatch := ZLMatchStart;
    ZLMatchLen := 2;
    If (HashHead <> 0) And (ZLPrevLen < ZLMaxLazy) And (ZLStrStart - HashHead <= ZLMaxDist) Then
    Begin
      ZLMatchLen := ZLLongestMatch(HashHead);
      If (ZLMatchLen <= 5) And (ZLMatchLen = 3) And (ZLStrStart - ZLMatchStart > 4096) Then ZLMatchLen := 2;
    End;
    If (ZLPrevLen >= 3) And (ZLMatchLen <= ZLPrevLen) Then
    Begin
      MaxInsert := ZLStrStart + ZLLookahead - 3;
      Fl := ZLTallyDist(ZLStrStart - 1 - ZLPrevMatch, ZLPrevLen - 3);
      Dec(ZLLookahead, ZLPrevLen - 1);
      Dec(ZLPrevLen, 2);
      Repeat
        Inc(ZLStrStart);
        If ZLStrStart <= MaxInsert Then HashHead := ZLInsertString(ZLStrStart);
        Dec(ZLPrevLen);
      Until ZLPrevLen = 0;
      ZLMatchAvail := 0;
      ZLMatchLen := 2;
      Inc(ZLStrStart);
      If Fl Then
      Begin
        ZLFlushBlockOnly(0);
        If ZLAvailOut = 0 Then Begin ZLDeflateSlow := 0; Exit; End;
      End;
    End
    Else If ZLMatchAvail <> 0 Then
    Begin
      Fl := ZLTallyLit(ZLWin^[ZLStrStart - 1]);
      If Fl Then ZLFlushBlockOnly(0);
      Inc(ZLStrStart); Dec(ZLLookahead);
      If ZLAvailOut = 0 Then Begin ZLDeflateSlow := 0; Exit; End;
    End
    Else
    Begin
      ZLMatchAvail := 1; Inc(ZLStrStart); Dec(ZLLookahead);
    End;
  Until False;
  If ZLMatchAvail <> 0 Then
  Begin
    Fl := ZLTallyLit(ZLWin^[ZLStrStart - 1]);
    ZLMatchAvail := 0;
  End;
  If ZLStrStart < 2 Then ZLInsert := ZLStrStart Else ZLInsert := 2;
  If Flush = 4 Then
  Begin
    ZLFlushBlockOnly(1);
    If ZLAvailOut = 0 Then ZLDeflateSlow := 2 Else ZLDeflateSlow := 3;
    Exit;
  End;
  If ZLSymNext <> 0 Then
  Begin
    ZLFlushBlockOnly(0);
    If ZLAvailOut = 0 Then Begin ZLDeflateSlow := 0; Exit; End;
  End;
  ZLDeflateSlow := 1;
End;

Procedure ZLLmInit;
Begin
  ZLClearHash;
  ZLMaxLazy := ZLCfg[ZLLevel * 4 + 1]; ZLGood := ZLCfg[ZLLevel * 4];
  ZLNice := ZLCfg[ZLLevel * 4 + 2]; ZLMaxChain := ZLCfg[ZLLevel * 4 + 3];
  ZLStrStart := 0; ZLBlockStart := 0; ZLLookahead := 0; ZLInsert := 0;
  ZLMatchLen := 2; ZLPrevLen := 2; ZLMatchAvail := 0; ZLInsH := 0;
End;

Function ZLDeflateInit(Level : LongInt) : Boolean;
Begin
  ZLDeflateInit := False;
  If (Level < 1) Or (Level > 9) Then Level := 6;
  ZLStaticInit;
  GetMem(ZLWin, ZLWinSize + 512);
  GetMem(ZLPend, ZLPendSize);
  GetMem(ZLPrev, ZLWSize * 2); GetMem(ZLHead, ZLWSize * 2);
  GetMem(ZLIn, MtBufSz); GetMem(ZLOut, MtBufSz);
  If (ZLWin = Nil) Or (ZLPend = Nil) Or (ZLPrev = Nil) Or (ZLHead = Nil) Or (ZLIn = Nil) Or (ZLOut = Nil) Then Exit;
  FillChar(ZLWin^, ZLWinSize + 512, 0);
  FillChar(ZLPrev^, ZLWSize * 2, 0);
  ZLHighWater := 0; ZLLevel := Level;
  ZLTotalIn := 0; ZLTotalOut := 0; ZLPending := 0; ZLPendOut := 0;
  ZLStatus := 113; ZLLastFlush := -2;
  ZLBiBuf := 0; ZLBiValid := 0;
  ZLInitBlock;
  ZLLmInit;
  ZLInPos := 0; ZLAvailIn := 0; ZLOutPos := 0; ZLAvailOut := 0;
  ZLDeflateInit := True;
End;

Procedure ZLDeflateEnd;
Begin
  If ZLWin <> Nil Then FreeMem(ZLWin, ZLWinSize + 512);
  If ZLPend <> Nil Then FreeMem(ZLPend, ZLPendSize);
  If ZLPrev <> Nil Then FreeMem(ZLPrev, ZLWSize * 2);
  If ZLHead <> Nil Then FreeMem(ZLHead, ZLWSize * 2);
  If ZLIn <> Nil Then FreeMem(ZLIn, MtBufSz);
  If ZLOut <> Nil Then FreeMem(ZLOut, MtBufSz);
  ZLWin := Nil; ZLPend := Nil; ZLPrev := Nil; ZLHead := Nil; ZLIn := Nil; ZLOut := Nil;
End;

Function ZLDeflate(Flush : LongInt) : LongInt;
Var BState : LongInt;
Begin
  If ZLAvailOut = 0 Then Begin ZLDeflate := -5; Exit; End;
  ZLLastFlush := Flush;
  If ZLPending <> 0 Then
  Begin
    ZLFlushPending;
    If ZLAvailOut = 0 Then Begin ZLLastFlush := -1; ZLDeflate := 0; Exit; End;
  End;
  If (ZLStatus = 666) And (ZLAvailIn <> 0) Then Begin ZLDeflate := -5; Exit; End;
  If (ZLAvailIn <> 0) Or (ZLLookahead <> 0) Or ((Flush <> 0) And (ZLStatus <> 666)) Then
  Begin
    If ZLLevel <= 3 Then BState := ZLDeflateFast(Flush)
    Else BState := ZLDeflateSlow(Flush);
    If (BState = 2) Or (BState = 3) Then ZLStatus := 666;
    If (BState = 0) Or (BState = 2) Then
    Begin
      If ZLAvailOut = 0 Then ZLLastFlush := -1;
      ZLDeflate := 0; Exit;
    End;
  End;
  If Flush <> 4 Then Begin ZLDeflate := 0; Exit; End;
  ZLDeflate := 1;
End;

{ compresse la source (MtSrc) vers l'archive (MtAw) en Deflate brut }
Procedure MtDeflate(Level : LongInt);
Var N, Fl, R : LongInt; Eof : Boolean;
Begin
  If Not ZLDeflateInit(Level) Then
  Begin
    ZLDeflateEnd;
    MtErr := AE_MEM;
    Exit;
  End;
  Eof := False;
  Repeat
    If (ZLAvailIn = 0) And Not Eof Then
    Begin
      N := MtSrcRead(ZLIn, MtBufSz);
      ZLInPos := 0; ZLAvailIn := N;
      If N = 0 Then Eof := True;
    End;
    If Eof Then Fl := 4 Else Fl := 0;
    ZLOutPos := 0; ZLAvailOut := MtBufSz;
    R := ZLDeflate(Fl);
    MtAwBlk(ZLOut, ZLOutPos);
    If R < 0 Then
    Begin
      If MtErr = 0 Then MtErr := AE_FORMAT;
    End;
  Until (Eof And (R = 1)) Or (MtErr <> 0);
  ZLDeflateEnd;
End;

{ ---------------------------------------------------------------------
  Anciennes methodes ZIP (reprises de UNZIP.PAS, depot corail) :
  Shrink (1), Reduce (2 a 5), Implode (6)
  --------------------------------------------------------------------- }

{ Implode : arbres de Shannon-Fano (codes inverses, poids faible d'abord) }
Function MtImplodeTree(Var H : THuffL; N : LongInt) : Boolean;
Var Lens : Array[0..255] Of Byte; Cnt, I, J, B, L, R, P : LongInt;
Begin
  MtImplodeTree := False;
  Cnt := MtLBits(8) + 1;
  P := 0;
  For I := 1 To Cnt Do
  Begin
    B := MtLBits(8);
    L := (B And 15) + 1;
    R := ((B Shr 4) And 15) + 1;
    For J := 1 To R Do
    Begin
      If P >= N Then Exit;
      Lens[P] := L;
      Inc(P);
    End;
  End;
  If P <> N Then Exit;
  If Not MtHuffLBuild(H, @Lens, N) Then Exit;
  H.Inv := True;
  MtImplodeTree := True;
End;

Procedure MtExplode(Flags, Size : LongInt);
Var Lit, LenT, DistT : THuffL;
    HasLit : Boolean; DistBits, MinLen, Low, Sym, Len, Dist : LongInt;
Begin
  If Not MtWinAlloc(65536) Then Begin MtErr := AE_MEM; Exit; End;
  HasLit := (Flags And 4) <> 0;
  If (Flags And 2) <> 0 Then DistBits := 7 Else DistBits := 6;
  If HasLit Then MinLen := 3 Else MinLen := 2;
  If HasLit Then
    If Not MtImplodeTree(Lit, 256) Then MtErr := AE_FORMAT;
  If MtErr = 0 Then If Not MtImplodeTree(LenT, 64) Then MtErr := AE_FORMAT;
  If MtErr = 0 Then If Not MtImplodeTree(DistT, 64) Then MtErr := AE_FORMAT;
  While (MtOutN < Size) And (MtErr = 0) Do
  Begin
    If MtLBits(1) <> 0 Then
    Begin
      If HasLit Then MtWinPut(MtHuffLDec(Lit)) Else MtWinPut(MtLBits(8));
    End
    Else
    Begin
      Low := MtLBits(DistBits);
      Sym := MtHuffLDec(DistT);
      Dist := (Sym Shl DistBits) + Low + 1;
      Sym := MtHuffLDec(LenT);
      Len := Sym + MinLen;
      If Sym = 63 Then Inc(Len, MtLBits(8));
      If MtOutN + Len > Size Then Len := Size - MtOutN;
      MtWinCopy(Dist, Len);
    End;
    If MtBOver > 4 Then MtErr := AE_FORMAT;
  End;
  MtWinFree(65536);
End;

{ Shrink : LZW dynamique de 9 a 13 bits avec effacement partiel }
Procedure MtUnShrink(Size : LongInt);
Const SMax = 8191;
Var Prefix : PMtLongs; Suffix, Stack : PMtBytes; Active : PMtBytes;
    Used : PMtBytes;
    CodeSize, Code, OldCode, Sub, Top, I, C, NextFree : LongInt;
    FirstChar, OldFirst : LongInt;

  Function Decode(C : LongInt) : LongInt;    { empile, rend la hauteur }
  Var T, G : LongInt;
  Begin
    T := 0; G := 0;
    While C >= 0 Do
    Begin
      If (C > SMax) Or (Active^[C] = 0) Or (G > SMax) Then
      Begin
        MtErr := AE_FORMAT;
        Break;
      End;
      Stack^[T] := Suffix^[C];
      Inc(T);
      If C < 256 Then Break;
      C := Prefix^[C];
      Inc(G);
    End;
    If T > 0 Then FirstChar := Stack^[T - 1];
    Decode := T;
  End;

  Procedure Emit(T : LongInt);
  Begin
    While T > 0 Do
    Begin
      Dec(T);
      MtPutB(Stack^[T]);
    End;
  End;

Begin
  GetMem(Prefix, (SMax + 1) * 4); GetMem(Suffix, SMax + 1);
  GetMem(Stack, SMax + 1); GetMem(Active, SMax + 1); GetMem(Used, SMax + 1);
  For I := 0 To SMax Do
  Begin
    Prefix^[I] := -1; Suffix^[I] := 0; Active^[I] := 0;
  End;
  For I := 0 To 255 Do
  Begin
    Suffix^[I] := I; Active^[I] := 1;
  End;
  CodeSize := 9; OldCode := -1; OldFirst := 0; NextFree := 257;
  While (MtOutN < Size) And (MtErr = 0) Do
  Begin
    Code := MtLBits(CodeSize);
    If MtBOver > 4 Then Begin MtErr := AE_FORMAT; Break; End;
    If Code = 256 Then
    Begin
      Sub := MtLBits(CodeSize);
      If Sub = 1 Then
      Begin
        If CodeSize < 13 Then Inc(CodeSize);
      End
      Else If Sub = 2 Then
      Begin
        For I := 0 To SMax Do Used^[I] := 0;
        For I := 257 To SMax Do
          If (Active^[I] <> 0) And (Prefix^[I] >= 257) Then Used^[Prefix^[I]] := 1;
        For I := 257 To SMax Do
          If (Active^[I] <> 0) And (Used^[I] = 0) Then
          Begin
            Active^[I] := 0; Prefix^[I] := -1;
          End;
        NextFree := 257;
      End
      Else MtErr := AE_FORMAT;
    End
    Else If OldCode < 0 Then
    Begin
      Top := Decode(Code);
      Emit(Top);
      OldCode := Code; OldFirst := FirstChar;
    End
    Else
    Begin
      If (Code <= SMax) And (Active^[Code] <> 0) Then
      Begin
        Top := Decode(Code);
        Emit(Top);
      End
      Else
      Begin
        Top := Decode(OldCode);
        Emit(Top);
        MtPutB(OldFirst);
        FirstChar := OldFirst;
      End;
      { nouveau code : le premier libre }
      While (NextFree <= SMax) And (Active^[NextFree] <> 0) Do Inc(NextFree);
      If NextFree <= SMax Then
      Begin
        Prefix^[NextFree] := OldCode;
        Suffix^[NextFree] := FirstChar;
        Active^[NextFree] := 1;
        Inc(NextFree);
      End;
      OldCode := Code; OldFirst := FirstChar;
    End;
  End;
  C := 0;
  FreeMem(Prefix, (SMax + 1) * 4); FreeMem(Suffix, SMax + 1);
  FreeMem(Stack, SMax + 1); FreeMem(Active, SMax + 1); FreeMem(Used, SMax + 1);
End;

{ Reduce : ensembles de suivants puis LZ77 (facteur 1 a 4) }
Procedure MtUnReduce(Factor, Size : LongInt);
Var FSize, FBits : Array[0..255] Of Byte;
    Fol : PMtBytes;            { 256 x 32 }
    Prev, V, W, B, LenBits, LenMask, Len, Dist, I, N : LongInt;

  Function RdByte : LongInt;
  Var Idx : LongInt;
  Begin
    If FSize[Prev] = 0 Then RdByte := MtLBits(8)
    Else If MtLBits(1) = 1 Then RdByte := MtLBits(8)
    Else
    Begin
      Idx := MtLBits(FBits[Prev]);
      If Idx >= FSize[Prev] Then MtErr := AE_FORMAT;
      RdByte := Fol^[Prev * 32 + (Idx And 31)];
    End;
  End;

Begin
  GetMem(Fol, 256 * 32);
  If Not MtWinAlloc(65536) Then Begin MtErr := AE_MEM; FreeMem(Fol, 256 * 32); Exit; End;
  For I := 255 DownTo 0 Do
  Begin
    N := MtLBits(6);
    If N > 32 Then MtErr := AE_FORMAT;
    FSize[I] := N And 63;
    If N > 16 Then FBits[I] := 5 Else If N > 8 Then FBits[I] := 4
    Else If N > 4 Then FBits[I] := 3 Else If N > 2 Then FBits[I] := 2
    Else If N > 0 Then FBits[I] := 1 Else FBits[I] := 0;
    For V := 0 To N - 1 Do Fol^[I * 32 + (V And 31)] := MtLBits(8);
  End;
  Prev := 0;
  LenBits := 8 - Factor;
  LenMask := (LongInt(1) Shl LenBits) - 1;
  While (MtOutN < Size) And (MtErr = 0) Do
  Begin
    B := RdByte; Prev := B;
    If B <> 144 Then MtWinPut(B)
    Else
    Begin
      V := RdByte; Prev := V;
      If V = 0 Then MtWinPut(144)
      Else
      Begin
        Len := V And LenMask;
        If Len = LenMask Then
        Begin
          B := RdByte; Prev := B;
          Inc(Len, B);
        End;
        Inc(Len, 3);
        W := RdByte; Prev := W;
        Dist := ((V Shr LenBits) * 256) + W + 1;
        If MtOutN + Len > Size Then Len := Size - MtOutN;
        MtWinCopy(Dist, Len);
      End;
    End;
    If MtBOver > 4 Then MtErr := AE_FORMAT;
  End;
  MtWinFree(65536);
  FreeMem(Fol, 256 * 32);
End;

{ ---------------------------------------------------------------------
  BZIP2 : decompression (blocs jusqu'a 900 Ko, plusieurs flux a la suite)
  et compression (transformee de Burrows-Wheeler par doublement de
  prefixes, MTF, RUNA/RUNB, 2 a 6 tables de Huffman). D'apres le format
  de bzip2 (Julian Seward) et BZIP2.PAS du depot LINUX-0.
  --------------------------------------------------------------------- }

Var
  MtBzTab : Array[0..5] Of THuffM;

Function MtBzCrcByte(C, B : LongInt) : LongInt;
Begin
  MtBzCrcByte := (C Shl 8) Xor MtCrcBTab[((C Shr 24) Xor B) And 255];
End;

{ decode les flux bzip2 de l'entree ; Faux si erreur (MtErr) }
Procedure MtBunzip(Limit : LongInt);
Var TT : PMtLongs; TTSize, Level, Magic1, Magic2, BlockCrc, CombCrc, MyComb, OrigPtr : LongInt;
    InUse16, I, J, T, NInUse, AlphaSize, NGroups, NSel, Curr, NBlock, Sym, Es, N, Uc, GroupNo, GroupPos : LongInt;
    SeqToUnseq : Array[0..255] Of Byte;
    Yy : Array[0..255] Of Byte;
    Cftab : Array[0..256] Of LongInt;
    Lens : Array[0..259] Of Byte;
    SelMtf : PMtBytes;
    Pos : Array[0..5] Of Byte;
    TPos, Ch, LastCh, RunCnt, Crc, K : LongInt;
    StreamOk : Boolean;
Begin
  TT := Nil; TTSize := 0;
  GetMem(SelMtf, 18010);
  StreamOk := False;
  Repeat
    { en-tete de flux BZh1..9 }
    If (MtMBits(8) <> Ord('B')) Or (MtMBits(8) <> Ord('Z')) Or (MtMBits(8) <> Ord('h')) Then
    Begin
      If Not StreamOk Then MtErr := AE_FORMAT;
      Break;
    End;
    Level := MtMBits(8) - Ord('0');
    If (Level < 1) Or (Level > 9) Then Begin MtErr := AE_FORMAT; Break; End;
    If TTSize < Level * 100000 Then
    Begin
      If TT <> Nil Then FreeMem(TT, TTSize * 4);
      TTSize := Level * 100000;
      GetMem(TT, TTSize * 4);
      If TT = Nil Then Begin MtErr := AE_MEM; TTSize := 0; Break; End;
    End;
    MyComb := 0;
    While MtErr = 0 Do
    Begin
      Magic1 := MtMBits(24); Magic2 := MtMBits(24);
      If (Magic1 = $177245) And (Magic2 = $385090) Then
      Begin
        CombCrc := MtMBits(16) Shl 16; CombCrc := CombCrc Or MtMBits(16);
        If CombCrc <> MyComb Then MtErr := AE_CRC;
        MtMDrop(MtBC And 7);
        Break;
      End;
      If (Magic1 <> $314159) Or (Magic2 <> $265359) Then Begin MtErr := AE_FORMAT; Break; End;
      BlockCrc := MtMBits(16) Shl 16; BlockCrc := BlockCrc Or MtMBits(16);
      If MtMBits(1) <> 0 Then Begin MtErr := AE_METHOD; Break; End;   { bloc "randomise" }
      OrigPtr := MtMBits(24);
      InUse16 := MtMBits(16);
      NInUse := 0;
      For I := 0 To 15 Do
        If (InUse16 And ($8000 Shr I)) <> 0 Then
        Begin
          J := MtMBits(16);
          For T := 0 To 15 Do
            If (J And ($8000 Shr T)) <> 0 Then
            Begin
              SeqToUnseq[NInUse] := I * 16 + T;
              Inc(NInUse);
            End;
        End;
      If NInUse = 0 Then Begin MtErr := AE_FORMAT; Break; End;
      AlphaSize := NInUse + 2;
      NGroups := MtMBits(3);
      NSel := MtMBits(15);
      If (NGroups < 2) Or (NGroups > 6) Or (NSel < 1) Or (NSel > 18002) Then Begin MtErr := AE_FORMAT; Break; End;
      For I := 0 To NGroups - 1 Do Pos[I] := I;
      For I := 0 To NSel - 1 Do
      Begin
        J := 0;
        While MtMBits(1) = 1 Do
        Begin
          Inc(J);
          If J >= NGroups Then Begin MtErr := AE_FORMAT; Break; End;
        End;
        If MtErr <> 0 Then Break;
        { MTF inverse des selecteurs }
        T := Pos[J];
        While J > 0 Do Begin Pos[J] := Pos[J - 1]; Dec(J); End;
        Pos[0] := T;
        SelMtf^[I] := T;
      End;
      If MtErr <> 0 Then Break;
      For T := 0 To NGroups - 1 Do
      Begin
        Curr := MtMBits(5);
        For I := 0 To AlphaSize - 1 Do
        Begin
          Repeat
            If (Curr < 1) Or (Curr > 20) Then Begin MtErr := AE_FORMAT; Break; End;
            If MtMBits(1) = 0 Then Break;
            If MtMBits(1) = 0 Then Inc(Curr) Else Dec(Curr);
          Until False;
          If MtErr <> 0 Then Break;
          Lens[I] := Curr;
        End;
        If MtErr <> 0 Then Break;
        If Not MtHuffBuild(MtBzTab[T], @Lens, AlphaSize) Then Begin MtErr := AE_FORMAT; Break; End;
      End;
      If MtErr <> 0 Then Break;
      { symboles MTF / RLE2 }
      For I := 0 To 255 Do Begin Yy[I] := I; Cftab[I] := 0; End;
      NBlock := 0; GroupNo := -1; GroupPos := 0;
      Es := 0; N := 1;
      While MtErr = 0 Do
      Begin
        If GroupPos = 0 Then
        Begin
          Inc(GroupNo);
          If GroupNo >= NSel Then Begin MtErr := AE_FORMAT; Break; End;
          GroupPos := 50;
        End;
        Dec(GroupPos);
        Sym := MtHuffDec(MtBzTab[SelMtf^[GroupNo]]);
        If Sym <= 1 Then
        Begin
          If Sym = 0 Then Inc(Es, N) Else Inc(Es, 2 * N);
          N := N * 2;
          If Es > TTSize Then Begin MtErr := AE_FORMAT; Break; End;
          Continue;
        End;
        If Es > 0 Then
        Begin
          Uc := SeqToUnseq[Yy[0]];
          Inc(Cftab[Uc], Es);
          If NBlock + Es > Level * 100000 Then Begin MtErr := AE_FORMAT; Break; End;
          While Es > 0 Do Begin TT^[NBlock] := Uc; Inc(NBlock); Dec(Es); End;
          N := 1;
        End;
        If Sym = NInUse + 1 Then Break;      { fin de bloc }
        J := Sym - 1;
        If J >= NInUse Then Begin MtErr := AE_FORMAT; Break; End;
        T := Yy[J];
        While J > 0 Do Begin Yy[J] := Yy[J - 1]; Dec(J); End;
        Yy[0] := T;
        Uc := SeqToUnseq[T];
        Inc(Cftab[Uc]);
        If NBlock >= Level * 100000 Then Begin MtErr := AE_FORMAT; Break; End;
        TT^[NBlock] := Uc; Inc(NBlock);
        If MtBOver > 8 Then MtErr := AE_FORMAT;
      End;
      If MtErr <> 0 Then Break;
      If (OrigPtr < 0) Or (OrigPtr >= NBlock) Then Begin MtErr := AE_FORMAT; Break; End;
      { transformee inverse }
      J := 0;
      For I := 0 To 255 Do Begin T := Cftab[I]; Cftab[I] := J; Inc(J, T); End;
      For I := 0 To NBlock - 1 Do
      Begin
        Uc := TT^[I] And 255;
        TT^[Cftab[Uc]] := TT^[Cftab[Uc]] Or (I Shl 8);
        Inc(Cftab[Uc]);
      End;
      TPos := TT^[OrigPtr] Shr 8;
      Crc := LongInt($FFFFFFFF);
      LastCh := -1; RunCnt := 0;
      For I := 0 To NBlock - 1 Do
      Begin
        TPos := TT^[TPos];
        Ch := TPos And 255;
        TPos := TPos Shr 8;
        If RunCnt = 4 Then
        Begin
          For K := 1 To Ch Do
          Begin
            MtPutB(LastCh);
            Crc := MtBzCrcByte(Crc, LastCh);
          End;
          RunCnt := 0; LastCh := -1;
          Continue;
        End;
        If Ch = LastCh Then Inc(RunCnt) Else Begin RunCnt := 1; LastCh := Ch; End;
        MtPutB(Ch);
        Crc := MtBzCrcByte(Crc, Ch);
        If MtErr <> 0 Then Break;
      End;
      Crc := Crc Xor LongInt($FFFFFFFF);
      If Crc <> BlockCrc Then MtErr := AE_CRC;
      MyComb := ((MyComb Shl 1) Or (MyComb Shr 31)) Xor Crc;
      If (Limit >= 0) And (MtOutN > Limit) Then MtErr := AE_FORMAT;
    End;
    StreamOk := True;
    { un autre flux concatene ? }
    If MtErr = 0 Then
      If (MtBC < 8) And (MtInPos >= MtInLen) And (MtInLeft <= 0) Then Break;
  Until MtErr <> 0;
  If TT <> Nil Then FreeMem(TT, TTSize * 4);
  FreeMem(SelMtf, 18010);
End;

{ --- compression --- }

Var
  MtBzBlk : PMtBytes;          { bloc apres RLE1 }
  MtBzSA, MtBzRk, MtBzTmp, MtBzCnt : PMtLongs;
  MtBzMtf : PMtWords;
  MtBzSel : PMtBytes;
  MtBzN, MtBzMax, MtBzCrc, MtBzComb : LongInt;

{ tri des rotations : doublement de prefixes avec tris par denombrement }
Procedure MtBzSort(N : LongInt);
Var I, J, K, R, M, Kk, A, B : LongInt;
Begin
  M := 256;
  For I := 0 To M - 1 Do MtBzCnt^[I] := 0;
  For I := 0 To N - 1 Do Inc(MtBzCnt^[MtBzBlk^[I]]);
  J := 0;
  For I := 0 To M - 1 Do Begin K := MtBzCnt^[I]; MtBzCnt^[I] := J; Inc(J, K); End;
  For I := 0 To N - 1 Do
  Begin
    MtBzSA^[MtBzCnt^[MtBzBlk^[I]]] := I;
    Inc(MtBzCnt^[MtBzBlk^[I]]);
  End;
  For I := 0 To N - 1 Do MtBzRk^[I] := MtBzBlk^[I];
  Kk := 1;
  While Kk < N Do
  Begin
    { ordre par la seconde cle : rotations decalees de Kk }
    For J := 0 To N - 1 Do
    Begin
      I := MtBzSA^[J] - Kk;
      If I < 0 Then Inc(I, N);
      MtBzTmp^[J] := I;
    End;
    { tri stable par la premiere cle }
    If M < N Then R := N Else R := M;
    For I := 0 To R - 1 Do MtBzCnt^[I] := 0;
    For I := 0 To N - 1 Do Inc(MtBzCnt^[MtBzRk^[I]]);
    J := 0;
    For I := 0 To R - 1 Do Begin K := MtBzCnt^[I]; MtBzCnt^[I] := J; Inc(J, K); End;
    For J := 0 To N - 1 Do
    Begin
      I := MtBzTmp^[J];
      MtBzSA^[MtBzCnt^[MtBzRk^[I]]] := I;
      Inc(MtBzCnt^[MtBzRk^[I]]);
    End;
    { nouveaux rangs }
    MtBzTmp^[MtBzSA^[0]] := 0;
    R := 0;
    For J := 1 To N - 1 Do
    Begin
      A := MtBzSA^[J]; B := MtBzSA^[J - 1];
      I := A + Kk; If I >= N Then Dec(I, N);
      K := B + Kk; If K >= N Then Dec(K, N);
      If (MtBzRk^[A] <> MtBzRk^[B]) Or (MtBzRk^[I] <> MtBzRk^[K]) Then Inc(R);
      MtBzTmp^[A] := R;
    End;
    For I := 0 To N - 1 Do MtBzRk^[I] := MtBzTmp^[I];
    M := R + 1;
    If M >= N Then Break;
    Kk := Kk * 2;
    MtYield;
    If (ArcCancel <> 0) And (MtErr = 0) Then MtErr := AE_CANCEL;
    If MtErr <> 0 Then Break;
  End;
End;

Procedure MtBzWriteBlock;
Var N, I, J, K, T, OrigPtr, NInUse, NMtf, ZPend, AlphaSize, NGroups, NSel, Iter : LongInt;
    InUse : Array[0..255] Of Boolean;
    Unseq : Array[0..255] Of Byte;
    Yy : Array[0..255] Of Byte;
    Freq : Array[0..259] Of LongInt;
    Lens : Array[0..1559] Of Byte;
    Codes : Array[0..259] Of LongInt;
    LensT : Array[0..259] Of Byte;
    TFreq : Array[0..1559] Of LongInt;
    Cost : Array[0..5] Of LongInt;
    Pos : Array[0..5] Of Byte;
    Gs, Ge, Bt, Bc, NPart, RemF, TFr, AFr, Lo, Hi, V, Curr : LongInt;
    Ch : Byte;
Begin
  N := MtBzN;
  If N = 0 Then Exit;
  MtBzSort(N);
  If MtErr <> 0 Then Exit;
  { BWT : derniere colonne, et position de la chaine d'origine }
  OrigPtr := 0;
  For I := 0 To 255 Do InUse[I] := False;
  For I := 0 To N - 1 Do InUse[MtBzBlk^[I]] := True;
  NInUse := 0;
  For I := 0 To 255 Do
    If InUse[I] Then Begin Unseq[I] := NInUse; Inc(NInUse); End;
  AlphaSize := NInUse + 2;
  For I := 0 To 255 Do Yy[I] := I;
  For I := 0 To AlphaSize - 1 Do Freq[I] := 0;
  NMtf := 0; ZPend := 0;
  For J := 0 To N - 1 Do
  Begin
    I := MtBzSA^[J];
    If I = 0 Then Begin OrigPtr := J; I := N; End;
    Ch := Unseq[MtBzBlk^[I - 1]];
    If Yy[0] = Ch Then Begin Inc(ZPend); Continue; End;
    If ZPend > 0 Then
    Begin
      Dec(ZPend);
      Repeat
        If (ZPend And 1) <> 0 Then T := 1 Else T := 0;
        MtBzMtf^[NMtf] := T; Inc(NMtf); Inc(Freq[T]);
        If ZPend < 2 Then Break;
        ZPend := (ZPend - 2) Div 2;
      Until False;
      ZPend := 0;
    End;
    K := 1;
    While Yy[K] <> Ch Do Inc(K);
    For T := K DownTo 1 Do Yy[T] := Yy[T - 1];
    Yy[0] := Ch;
    MtBzMtf^[NMtf] := K + 1; Inc(NMtf); Inc(Freq[K + 1]);
  End;
  If ZPend > 0 Then
  Begin
    Dec(ZPend);
    Repeat
      If (ZPend And 1) <> 0 Then T := 1 Else T := 0;
      MtBzMtf^[NMtf] := T; Inc(NMtf); Inc(Freq[T]);
      If ZPend < 2 Then Break;
      ZPend := (ZPend - 2) Div 2;
    Until False;
  End;
  MtBzMtf^[NMtf] := NInUse + 1; Inc(NMtf); Inc(Freq[NInUse + 1]);
  { nombre de tables }
  If NMtf < 200 Then NGroups := 2 Else If NMtf < 600 Then NGroups := 3
  Else If NMtf < 1200 Then NGroups := 4 Else If NMtf < 2400 Then NGroups := 5
  Else NGroups := 6;
  { tables de depart : partage des frequences }
  NPart := NGroups; RemF := NMtf; Gs := 0;
  While NPart > 0 Do
  Begin
    TFr := RemF Div NPart;
    Ge := Gs - 1; AFr := 0;
    While (AFr < TFr) And (Ge < AlphaSize - 1) Do
    Begin
      Inc(Ge);
      Inc(AFr, Freq[Ge]);
    End;
    If (Ge > Gs) And (NPart <> NGroups) And (NPart <> 1) And (((NGroups - NPart) Mod 2) = 1) Then
    Begin
      Dec(AFr, Freq[Ge]);
      Dec(Ge);
    End;
    For V := 0 To AlphaSize - 1 Do
      If (V >= Gs) And (V <= Ge) Then Lens[(NPart - 1) * 260 + V] := 0 Else Lens[(NPart - 1) * 260 + V] := 15;
    Dec(NPart);
    Gs := Ge + 1;
    Dec(RemF, AFr);
  End;
  NSel := (NMtf + 49) Div 50;
  { iterations d'amelioration }
  For Iter := 1 To 4 Do
  Begin
    For T := 0 To NGroups - 1 Do
      For V := 0 To AlphaSize - 1 Do TFreq[T * 260 + V] := 0;
    Gs := 0; K := 0;
    While Gs < NMtf Do
    Begin
      Ge := Gs + 49;
      If Ge >= NMtf Then Ge := NMtf - 1;
      For T := 0 To NGroups - 1 Do Cost[T] := 0;
      For I := Gs To Ge Do
      Begin
        V := MtBzMtf^[I];
        For T := 0 To NGroups - 1 Do Inc(Cost[T], Lens[(T) * 260 + V]);
      End;
      Bc := $7FFFFFFF; Bt := 0;
      For T := 0 To NGroups - 1 Do
        If Cost[T] < Bc Then Begin Bc := Cost[T]; Bt := T; End;
      MtBzSel^[K] := Bt; Inc(K);
      For I := Gs To Ge Do Inc(TFreq[Bt * 260 + MtBzMtf^[I]]);
      Gs := Ge + 1;
    End;
    For T := 0 To NGroups - 1 Do
    Begin
      For V := 0 To AlphaSize - 1 Do Freq[V] := TFreq[T * 260 + V] * 16 + 1;
      MtHuffLens(@Freq, AlphaSize, 17, @LensT);
      For V := 0 To AlphaSize - 1 Do Lens[(T) * 260 + V] := LensT[V];
    End;
  End;
  { ecriture du bloc }
  MtMPut($314159, 24); MtMPut($265359, 24);
  MtMPut32(MtBzCrc);
  MtMPut(0, 1);
  MtMPut(OrigPtr, 24);
  V := 0;
  For I := 0 To 15 Do
  Begin
    For J := 0 To 15 Do
      If InUse[I * 16 + J] Then Begin V := V Or ($8000 Shr I); Break; End;
  End;
  MtMPut(V, 16);
  For I := 0 To 15 Do
    If (V And ($8000 Shr I)) <> 0 Then
    Begin
      K := 0;
      For J := 0 To 15 Do If InUse[I * 16 + J] Then K := K Or ($8000 Shr J);
      MtMPut(K, 16);
    End;
  MtMPut(NGroups, 3);
  MtMPut(NSel, 15);
  For I := 0 To NGroups - 1 Do Pos[I] := I;
  For I := 0 To NSel - 1 Do
  Begin
    T := MtBzSel^[I];
    J := 0;
    While Pos[J] <> T Do Inc(J);
    For K := J DownTo 1 Do Pos[K] := Pos[K - 1];
    Pos[0] := T;
    For K := 1 To J Do MtMPut(1, 1);
    MtMPut(0, 1);
  End;
  For T := 0 To NGroups - 1 Do
  Begin
    Curr := Lens[T * 260];
    MtMPut(Curr, 5);
    For V := 0 To AlphaSize - 1 Do
    Begin
      While Curr < Lens[(T) * 260 + V] Do Begin MtMPut(2, 2); Inc(Curr); End;
      While Curr > Lens[(T) * 260 + V] Do Begin MtMPut(3, 2); Dec(Curr); End;
      MtMPut(0, 1);
    End;
  End;
  Gs := 0; K := 0;
  While Gs < NMtf Do
  Begin
    Ge := Gs + 49;
    If Ge >= NMtf Then Ge := NMtf - 1;
    T := MtBzSel^[K]; Inc(K);
    For V := 0 To AlphaSize - 1 Do LensT[V] := Lens[(T) * 260 + V];
    MtHuffCodes(@LensT, AlphaSize, @Codes);
    For I := Gs To Ge Do
    Begin
      V := MtBzMtf^[I];
      MtMPut(Codes[V], LensT[V]);
    End;
    Gs := Ge + 1;
  End;
  Lo := 0; Hi := 0;
  MtBzComb := ((MtBzComb Shl 1) Or (MtBzComb Shr 31)) Xor MtBzCrc;
End;

{ compresse la source en un flux bzip2 (Level : 1 a 9, centaines de Ko) }
Procedure MtBzip2(Level : LongInt);
Var C, RunCh, RunLen, K, Sz : LongInt;

  Procedure FlushRun;
  Var K : LongInt;
  Begin
    If RunLen = 0 Then Exit;
    For K := 1 To RunLen Do MtBzCrc := MtBzCrcByte(MtBzCrc, RunCh);
    If RunLen < 4 Then
      For K := 1 To RunLen Do Begin MtBzBlk^[MtBzN] := RunCh; Inc(MtBzN); End
    Else
    Begin
      For K := 1 To 4 Do Begin MtBzBlk^[MtBzN] := RunCh; Inc(MtBzN); End;
      MtBzBlk^[MtBzN] := RunLen - 4; Inc(MtBzN);
    End;
    RunLen := 0;
  End;

  Procedure EndBlock;
  Begin
    If MtBzN > 0 Then
    Begin
      MtBzCrc := MtBzCrc Xor LongInt($FFFFFFFF);
      MtBzWriteBlock;
    End;
    MtBzN := 0;
    MtBzCrc := LongInt($FFFFFFFF);
  End;

Begin
  If Level < 1 Then Level := 1;
  If Level > 9 Then Level := 9;
  MtBzMax := Level * 100000 - 19;
  Sz := Level * 100000 + 64;
  GetMem(MtBzBlk, Sz); GetMem(MtBzSA, Sz * 4); GetMem(MtBzRk, Sz * 4);
  GetMem(MtBzTmp, Sz * 4); GetMem(MtBzCnt, Sz * 4); GetMem(MtBzMtf, Sz * 2 + 16);
  GetMem(MtBzSel, 18010);
  If (MtBzBlk = Nil) Or (MtBzSA = Nil) Or (MtBzRk = Nil) Or (MtBzTmp = Nil) Or (MtBzCnt = Nil) Or
     (MtBzMtf = Nil) Or (MtBzSel = Nil) Then
    MtErr := AE_MEM;
  MtMPut(Ord('B'), 8); MtMPut(Ord('Z'), 8); MtMPut(Ord('h'), 8); MtMPut(Ord('0') + Level, 8);
  MtBzN := 0; MtBzCrc := LongInt($FFFFFFFF); MtBzComb := 0;
  RunLen := 0; RunCh := -1;
  While MtErr = 0 Do
  Begin
    C := MtSrcGetB;
    If C < 0 Then Break;
    If (C = RunCh) And (RunLen < 255) Then Inc(RunLen)
    Else
    Begin
      FlushRun;
      If MtBzN >= MtBzMax - 6 Then EndBlock;
      RunCh := C; RunLen := 1;
    End;
  End;
  FlushRun;
  EndBlock;
  MtMPut($177245, 24); MtMPut($385090, 24);
  MtMPut32(MtBzComb);
  MtMFlush;
  K := 0;
  FreeMem(MtBzBlk, Sz); FreeMem(MtBzSA, Sz * 4); FreeMem(MtBzRk, Sz * 4);
  FreeMem(MtBzTmp, Sz * 4); FreeMem(MtBzCnt, Sz * 4); FreeMem(MtBzMtf, Sz * 2 + 16);
  FreeMem(MtBzSel, 18010);
End;

{ ---------------------------------------------------------------------
  LZMA / LZMA2 : decodeur (ZIP methode 14, .lzma, .xz) et codeur LZMA2
  (glouton avec chaines de hachage, comme KERNEL32/USR/XZ.PAS du depot
  LINUX-0, mais en flux : fenetre glissante, blocs LZMA2 de 60 Ko).
  --------------------------------------------------------------------- }

Const
  LzIsMatch = 0; LzIsRep = 192; LzIsRepG0 = 204; LzIsRepG1 = 216; LzIsRepG2 = 228;
  LzIsRep0Long = 240; LzPosSlot = 432; LzSpecPos = 688; LzAlign = 816;
  LzLenC = 832; LzRepLenC = 1346; LzLit = 1860;

Var
  MtLzP : PMtWords;
  MtLzPSize : LongInt;
  MtLzLc, MtLzLp, MtLzPb : LongInt;
  MtLzState, MtLzRep0, MtLzRep1, MtLzRep2, MtLzRep3 : LongInt;
  MtLzRange, MtLzCode : LongInt;
  MtLzDict : PMtBytes;
  MtLzDictSize, MtLzDPos, MtLzFull, MtLzTotal : LongInt;

Function MtLzProps(B : LongInt) : Boolean;
Var N : LongInt;
Begin
  MtLzProps := False;
  If (B < 0) Or (B >= 225) Then Exit;
  MtLzLc := B Mod 9; B := B Div 9;
  MtLzLp := B Mod 5; MtLzPb := B Div 5;
  If MtLzLc + MtLzLp > 8 Then Exit;
  N := LzLit + ($300 Shl (MtLzLc + MtLzLp));
  If N > MtLzPSize Then
  Begin
    If MtLzP <> Nil Then FreeMem(MtLzP, MtLzPSize * 2);
    MtLzPSize := N;
    GetMem(MtLzP, N * 2);
    If MtLzP = Nil Then Begin MtLzPSize := 0; Exit; End;
  End;
  MtLzProps := True;
End;

Procedure MtLzReset;
Var I, N : LongInt;
Begin
  N := LzLit + ($300 Shl (MtLzLc + MtLzLp));
  For I := 0 To N - 1 Do MtLzP^[I] := 1024;
  MtLzState := 0; MtLzRep0 := 0; MtLzRep1 := 0; MtLzRep2 := 0; MtLzRep3 := 0;
End;

Procedure MtLzFreeAll;
Begin
  If MtLzP <> Nil Then FreeMem(MtLzP, MtLzPSize * 2);
  MtLzP := Nil; MtLzPSize := 0;
  If MtLzDict <> Nil Then FreeMem(MtLzDict, MtLzDictSize);
  MtLzDict := Nil; MtLzDictSize := 0;
End;

Function MtLzDictAlloc(Size : LongInt) : Boolean;
Begin
  If Size < 4096 Then Size := 4096;
  If (MtLzDict <> Nil) And (MtLzDictSize <> Size) Then
  Begin
    FreeMem(MtLzDict, MtLzDictSize);
    MtLzDict := Nil;
  End;
  If MtLzDict = Nil Then
  Begin
    GetMem(MtLzDict, Size);
    MtLzDictSize := Size;
  End;
  MtLzDPos := 0; MtLzFull := 0; MtLzTotal := 0;
  MtLzDictAlloc := MtLzDict <> Nil;
  If MtLzDict = Nil Then MtLzDictSize := 0;
End;

{ --- decodeur de plage --- }

Procedure MtRcInit;
Var K : LongInt;
Begin
  MtLzRange := LongInt($FFFFFFFF); MtLzCode := 0;
  MtGetB;
  For K := 1 To 4 Do MtLzCode := (MtLzCode Shl 8) Or (MtGetB And 255);
End;

Function MtRcBit(I : LongInt) : LongInt;
Var Bound, P : LongInt;
Begin
  P := MtLzP^[I];
  Bound := (MtLzRange Shr 11) * P;
  If MtULess(MtLzCode, Bound) Then
  Begin
    MtLzRange := Bound;
    MtLzP^[I] := P + ((2048 - P) Shr 5);
    MtRcBit := 0;
  End
  Else
  Begin
    MtLzRange := MtLzRange - Bound;
    MtLzCode := MtLzCode - Bound;
    MtLzP^[I] := P - (P Shr 5);
    MtRcBit := 1;
  End;
  If MtULess(MtLzRange, $01000000) Then
  Begin
    MtLzRange := MtLzRange Shl 8;
    MtLzCode := (MtLzCode Shl 8) Or (MtGetB And 255);
  End;
End;

Function MtRcDirect(N : LongInt) : LongInt;
Var R : LongInt;
Begin
  R := 0;
  While N > 0 Do
  Begin
    MtLzRange := MtLzRange Shr 1;
    If MtULess(MtLzCode, MtLzRange) Then R := R Shl 1
    Else
    Begin
      MtLzCode := MtLzCode - MtLzRange;
      R := (R Shl 1) Or 1;
    End;
    If MtULess(MtLzRange, $01000000) Then
    Begin
      MtLzRange := MtLzRange Shl 8;
      MtLzCode := (MtLzCode Shl 8) Or (MtGetB And 255);
    End;
    Dec(N);
  End;
  MtRcDirect := R;
End;

Function MtRcTree(Base, Bits : LongInt) : LongInt;
Var M, K : LongInt;
Begin
  M := 1;
  For K := 1 To Bits Do M := (M Shl 1) Or MtRcBit(Base + M);
  MtRcTree := M - (LongInt(1) Shl Bits);
End;

Function MtRcRTree(Base, Bits : LongInt) : LongInt;
Var M, K, R, B : LongInt;
Begin
  M := 1; R := 0;
  For K := 0 To Bits - 1 Do
  Begin
    B := MtRcBit(Base + M);
    M := (M Shl 1) Or B;
    R := R Or (B Shl K);
  End;
  MtRcRTree := R;
End;

Function MtLzLenDec(Base, PosState : LongInt) : LongInt;
Begin
  If MtRcBit(Base) = 0 Then MtLzLenDec := MtRcTree(Base + 2 + PosState * 8, 3)
  Else If MtRcBit(Base + 1) = 0 Then MtLzLenDec := 8 + MtRcTree(Base + 130 + PosState * 8, 3)
  Else MtLzLenDec := 16 + MtRcTree(Base + 258, 8);
End;

Procedure MtLzPut(B : LongInt);
Begin
  MtLzDict^[MtLzDPos] := B;
  Inc(MtLzDPos);
  If MtLzDPos >= MtLzDictSize Then MtLzDPos := 0;
  If MtLzFull < MtLzDictSize Then Inc(MtLzFull);
  Inc(MtLzTotal);
  MtPutB(B);
End;

Function MtLzGet(Dist : LongInt) : LongInt;
Var P : LongInt;
Begin
  P := MtLzDPos - Dist - 1;
  If P < 0 Then Inc(P, MtLzDictSize);
  MtLzGet := MtLzDict^[P];
End;

{ decode jusqu'a Limit octets (Limit < 0 : jusqu'au marqueur de fin) }
Procedure MtLzDecode(Limit : LongInt);
Var Done, PosState, PrevB, Off, Sym, MB, Bit, K, Len, Slot, NDir, Dist, LS : LongInt;
Begin
  Done := 0;
  While ((Limit < 0) Or (Done < Limit)) And (MtErr = 0) Do
  Begin
    PosState := MtLzTotal And ((LongInt(1) Shl MtLzPb) - 1);
    If MtRcBit(LzIsMatch + MtLzState * 16 + PosState) = 0 Then
    Begin
      PrevB := 0;
      If MtLzFull > 0 Then PrevB := MtLzGet(0);
      Off := LzLit + $300 * (((MtLzTotal And ((LongInt(1) Shl MtLzLp) - 1)) Shl MtLzLc) +
             (PrevB Shr (8 - MtLzLc)));
      Sym := 1;
      If MtLzState >= 7 Then
      Begin
        MB := MtLzGet(MtLzRep0);
        Repeat
          Bit := (MB Shr 7) And 1;
          MB := MB Shl 1;
          K := MtRcBit(Off + ((1 + Bit) Shl 8) + Sym);
          Sym := (Sym Shl 1) Or K;
        Until (K <> Bit) Or (Sym >= 256);
      End;
      While Sym < 256 Do Sym := (Sym Shl 1) Or MtRcBit(Off + Sym);
      MtLzPut(Sym And 255);
      Inc(Done);
      If MtLzState < 4 Then MtLzState := 0
      Else If MtLzState < 10 Then Dec(MtLzState, 3)
      Else Dec(MtLzState, 6);
      If MtInEnd Then MtErr := AE_FORMAT;
      Continue;
    End;
    If MtRcBit(LzIsRep + MtLzState) = 0 Then
    Begin
      MtLzRep3 := MtLzRep2; MtLzRep2 := MtLzRep1; MtLzRep1 := MtLzRep0;
      Len := MtLzLenDec(LzLenC, PosState);
      If MtLzState < 7 Then MtLzState := 7 Else MtLzState := 10;
      If Len < 4 Then LS := Len Else LS := 3;
      Slot := MtRcTree(LzPosSlot + LS * 64, 6);
      If Slot < 4 Then Dist := Slot
      Else
      Begin
        NDir := (Slot Shr 1) - 1;
        Dist := (2 Or (Slot And 1)) Shl NDir;
        If Slot < 14 Then Dist := Dist + MtRcRTree(LzSpecPos + Dist - Slot - 1, NDir)
        Else
        Begin
          Dist := Dist + (MtRcDirect(NDir - 4) Shl 4);
          Dist := Dist + MtRcRTree(LzAlign, 4);
        End;
      End;
      MtLzRep0 := Dist;
      If Dist = LongInt($FFFFFFFF) Then
      Begin
        If Limit >= 0 Then MtErr := AE_FORMAT;
        Exit;                         { marqueur de fin }
      End;
    End
    Else
    Begin
      If MtLzFull = 0 Then Begin MtErr := AE_FORMAT; Exit; End;
      If MtRcBit(LzIsRepG0 + MtLzState) = 0 Then
      Begin
        If MtRcBit(LzIsRep0Long + MtLzState * 16 + PosState) = 0 Then
        Begin
          If MtLzState < 7 Then MtLzState := 9 Else MtLzState := 11;
          MtLzPut(MtLzGet(MtLzRep0));
          Inc(Done);
          Continue;
        End;
      End
      Else
      Begin
        If MtRcBit(LzIsRepG1 + MtLzState) = 0 Then
        Begin
          Dist := MtLzRep1;
        End
        Else
        Begin
          If MtRcBit(LzIsRepG2 + MtLzState) = 0 Then Dist := MtLzRep2
          Else
          Begin
            Dist := MtLzRep3;
            MtLzRep3 := MtLzRep2;
          End;
          MtLzRep2 := MtLzRep1;
        End;
        MtLzRep1 := MtLzRep0;
        MtLzRep0 := Dist;
      End;
      Len := MtLzLenDec(LzRepLenC, PosState);
      If MtLzState < 7 Then MtLzState := 8 Else MtLzState := 11;
    End;
    Inc(Len, 2);
    If (MtLzRep0 < 0) Or (MtLzRep0 >= MtLzFull) Then Begin MtErr := AE_FORMAT; Exit; End;
    If (Limit >= 0) And (Done + Len > Limit) Then Begin MtErr := AE_FORMAT; Exit; End;
    For K := 1 To Len Do MtLzPut(MtLzGet(MtLzRep0));
    Inc(Done, Len);
    If MtInEnd Then MtErr := AE_FORMAT;
  End;
End;

{ flux LZMA2 (blocs) ; DictSize : taille du dictionnaire }
Procedure MtLzma2Dec(DictSize : LongInt);
Var Ctl, Un, Pk, Start, Props, Mode, K : LongInt; NeedProps : Boolean;
Begin
  If Not MtLzDictAlloc(DictSize) Then Begin MtErr := AE_MEM; Exit; End;
  NeedProps := True;
  While MtErr = 0 Do
  Begin
    Ctl := MtGetB;
    If Ctl < 0 Then Begin MtErr := AE_FORMAT; Exit; End;
    If Ctl = 0 Then Exit;
    If (Ctl = 1) Or (Ctl = 2) Then
    Begin
      Un := (MtGetB Shl 8) Or MtGetB;
      Inc(Un);
      If Ctl = 1 Then MtLzFull := 0;
      For K := 1 To Un Do
      Begin
        MtLzPut(MtGetB And 255);
        If MtInEnd Then Begin MtErr := AE_FORMAT; Exit; End;
      End;
      Continue;
    End;
    If Ctl < $80 Then Begin MtErr := AE_FORMAT; Exit; End;
    Un := ((Ctl And $1F) Shl 16) + (MtGetB Shl 8);
    Un := Un + MtGetB + 1;
    Pk := (MtGetB Shl 8);
    Pk := Pk + MtGetB + 1;
    Mode := (Ctl Shr 5) And 3;
    If Mode = 3 Then MtLzFull := 0;
    If Mode >= 2 Then
    Begin
      Props := MtGetB;
      If Not MtLzProps(Props) Then Begin MtErr := AE_FORMAT; Exit; End;
      If MtLzLc + MtLzLp > 4 Then Begin MtErr := AE_FORMAT; Exit; End;
      NeedProps := False;
    End;
    If NeedProps Then Begin MtErr := AE_FORMAT; Exit; End;
    If Mode >= 1 Then MtLzReset;
    Start := MtInTell;
    MtBOver := 0;
    MtRcInit;
    MtLzDecode(Un);
    If MtErr <> 0 Then Exit;
    If MtInTell <> Start + Pk Then Begin MtErr := AE_FORMAT; Exit; End;
  End;
End;

{ --- codeur LZMA2 --- }

Const
  LzChunk = 60000;               { octets bruts par bloc LZMA2 }
  LzHashSz = 65536;

Var
  MtEcLow, MtEcCarry, MtEcRange, MtEcCache, MtEcCSize : LongInt;
  MtEcBuf : PMtBytes;            { sortie du bloc en cours }
  MtEcLen : LongInt;
  MtLzW : PMtBytes;              { fenetre : octets absolus [MtLzWBase, MtLzWEnd) }
  MtLzWSize, MtLzWBase, MtLzWEnd : LongInt;
  MtLzHash : PMtLongs;
  MtLzPrev : PMtLongs;           { chaines : MtLzDictE entrees }
  MtLzDictE, MtLzChain : LongInt;

Procedure MtEcPut(B : LongInt);
Begin
  MtEcBuf^[MtEcLen] := B And 255;
  Inc(MtEcLen);
End;

Procedure MtEcShift;
Var T : LongInt;
Begin
  If MtULess(MtEcLow, LongInt($FF000000)) Or (MtEcCarry <> 0) Then
  Begin
    T := MtEcCache;
    Repeat
      MtEcPut(T + MtEcCarry);
      T := $FF;
      Dec(MtEcCSize);
    Until MtEcCSize = 0;
    MtEcCache := (MtEcLow Shr 24) And 255;
  End;
  Inc(MtEcCSize);
  MtEcLow := MtEcLow Shl 8;
  MtEcCarry := 0;
End;

Procedure MtEcInit;
Begin
  MtEcLow := 0; MtEcCarry := 0; MtEcRange := LongInt($FFFFFFFF);
  MtEcCache := 0; MtEcCSize := 1; MtEcLen := 0;
End;

Procedure MtEcFlush;
Var K : LongInt;
Begin
  For K := 1 To 5 Do MtEcShift;
End;

Procedure MtEcBit(I, Bit : LongInt);
Var Bound, P, NL : LongInt;
Begin
  P := MtLzP^[I];
  Bound := (MtEcRange Shr 11) * P;
  If Bit = 0 Then
  Begin
    MtEcRange := Bound;
    MtLzP^[I] := P + ((2048 - P) Shr 5);
  End
  Else
  Begin
    NL := MtEcLow + Bound;
    If MtULess(NL, MtEcLow) Then MtEcCarry := 1;
    MtEcLow := NL;
    MtEcRange := MtEcRange - Bound;
    MtLzP^[I] := P - (P Shr 5);
  End;
  While MtULess(MtEcRange, $01000000) Do
  Begin
    MtEcRange := MtEcRange Shl 8;
    MtEcShift;
  End;
End;

Procedure MtEcDirect(V, N : LongInt);
Var K, NL : LongInt;
Begin
  For K := N - 1 DownTo 0 Do
  Begin
    MtEcRange := MtEcRange Shr 1;
    If ((V Shr K) And 1) <> 0 Then
    Begin
      NL := MtEcLow + MtEcRange;
      If MtULess(NL, MtEcLow) Then MtEcCarry := 1;
      MtEcLow := NL;
    End;
    While MtULess(MtEcRange, $01000000) Do
    Begin
      MtEcRange := MtEcRange Shl 8;
      MtEcShift;
    End;
  End;
End;

Procedure MtEcTree(Base, Bits, Sym : LongInt);
Var M, K, B : LongInt;
Begin
  M := 1;
  For K := Bits - 1 DownTo 0 Do
  Begin
    B := (Sym Shr K) And 1;
    MtEcBit(Base + M, B);
    M := (M Shl 1) Or B;
  End;
End;

Procedure MtEcRTree(Base, Bits, Sym : LongInt);
Var M, K, B : LongInt;
Begin
  M := 1;
  For K := 0 To Bits - 1 Do
  Begin
    B := (Sym Shr K) And 1;
    MtEcBit(Base + M, B);
    M := (M Shl 1) Or B;
  End;
End;

Procedure MtEcLenC(Base, Len, PosState : LongInt);
Begin
  Len := Len - 2;
  If Len < 8 Then
  Begin
    MtEcBit(Base, 0);
    MtEcTree(Base + 2 + PosState * 8, 3, Len);
  End
  Else If Len < 16 Then
  Begin
    MtEcBit(Base, 1); MtEcBit(Base + 1, 0);
    MtEcTree(Base + 130 + PosState * 8, 3, Len - 8);
  End
  Else
  Begin
    MtEcBit(Base, 1); MtEcBit(Base + 1, 1);
    MtEcTree(Base + 258, 8, Len - 16);
  End;
End;

Function MtLzB(P : LongInt) : LongInt;    { octet a la position absolue P }
Begin
  MtLzB := MtLzW^[P - MtLzWBase];
End;

Function MtLzH(P : LongInt) : LongInt;
Begin
  MtLzH := ((MtLzB(P) * 251 + MtLzB(P + 1) * 31 + MtLzB(P + 2)) * 7) And (LzHashSz - 1);
End;

Procedure MtLzInsert(P : LongInt);
Var H : LongInt;
Begin
  If P + 3 > MtLzWEnd Then Exit;
  H := MtLzH(P);
  MtLzPrev^[P And (MtLzDictE - 1)] := MtLzHash^[H];
  MtLzHash^[H] := P;
End;

{ plus longue correspondance a la position P (au plus MaxL) }
Procedure MtLzFind(P, MaxL : LongInt; Var BestL, BestD : LongInt);
Var Cand, Chain, L, D, Lim : LongInt;
Begin
  BestL := 0; BestD := 0;
  If MaxL < 3 Then Exit;
  Cand := MtLzHash^[MtLzH(P)];
  Chain := MtLzChain;
  Lim := P - MtLzDictE + 16;
  If Lim < MtLzWBase Then Lim := MtLzWBase;
  While (Cand >= Lim) And (Cand < P) And (Chain > 0) Do
  Begin
    If (MtLzB(Cand + BestL) = MtLzB(P + BestL)) Or (BestL = 0) Then
    Begin
      L := 0;
      While (L < MaxL) And (MtLzB(Cand + L) = MtLzB(P + L)) Do Inc(L);
      If L > BestL Then
      Begin
        D := P - Cand - 1;
        If (L > 3) Or (D < 32768) Then
        Begin
          BestL := L; BestD := D;
          If L >= MaxL Then Break;
        End;
      End;
    End;
    Cand := MtLzPrev^[Cand And (MtLzDictE - 1)];
    Dec(Chain);
  End;
End;

Function MtLzRepLen(P, Dist, MaxL : LongInt) : LongInt;
Var L : LongInt;
Begin
  L := 0;
  If P - Dist - 1 >= MtLzWBase Then
    While (L < MaxL) And (MtLzB(P - Dist - 1 + L) = MtLzB(P + L)) Do Inc(L);
  MtLzRepLen := L;
End;

Function MtLzSlot(Dist : LongInt) : LongInt;
Var K : LongInt;
Begin
  If Dist < 4 Then Begin MtLzSlot := Dist; Exit; End;
  K := 31;
  While ((Dist Shr K) And 1) = 0 Do Dec(K);
  MtLzSlot := (K * 2) + ((Dist Shr (K - 1)) And 1);
End;

Procedure MtLzEncLit(P : LongInt);
Var PosState, PrevB, Off, Sym, MB, K, Bit, Dst, MBit : LongInt; Matched : Boolean;
Begin
  PosState := P And ((LongInt(1) Shl MtLzPb) - 1);
  MtEcBit(LzIsMatch + MtLzState * 16 + PosState, 0);
  PrevB := 0;
  If P > 0 Then PrevB := MtLzB(P - 1);
  Off := LzLit + $300 * (((P And ((LongInt(1) Shl MtLzLp) - 1)) Shl MtLzLc) + (PrevB Shr (8 - MtLzLc)));
  Sym := MtLzB(P);
  Dst := 1;
  Matched := MtLzState >= 7;
  If Matched Then MB := MtLzB(P - MtLzRep0 - 1) Else MB := 0;
  For K := 7 DownTo 0 Do
  Begin
    Bit := (Sym Shr K) And 1;
    If Matched Then
    Begin
      MBit := (MB Shr K) And 1;
      MtEcBit(Off + ((1 + MBit) Shl 8) + Dst, Bit);
      If MBit <> Bit Then Matched := False;
    End
    Else MtEcBit(Off + Dst, Bit);
    Dst := (Dst Shl 1) Or Bit;
  End;
  If MtLzState < 4 Then MtLzState := 0
  Else If MtLzState < 10 Then Dec(MtLzState, 3)
  Else Dec(MtLzState, 6);
End;

Procedure MtLzEncMatch(P, Len, Dist : LongInt);
Var PosState, LS, Sl, NDir, Base : LongInt;
Begin
  PosState := P And ((LongInt(1) Shl MtLzPb) - 1);
  MtEcBit(LzIsMatch + MtLzState * 16 + PosState, 1);
  MtEcBit(LzIsRep + MtLzState, 0);
  MtEcLenC(LzLenC, Len, PosState);
  If Len - 2 < 4 Then LS := Len - 2 Else LS := 3;
  Sl := MtLzSlot(Dist);
  MtEcTree(LzPosSlot + LS * 64, 6, Sl);
  If Sl >= 4 Then
  Begin
    NDir := (Sl Shr 1) - 1;
    Base := (2 Or (Sl And 1)) Shl NDir;
    If Sl < 14 Then MtEcRTree(LzSpecPos + Base - Sl - 1, NDir, Dist - Base)
    Else
    Begin
      MtEcDirect((Dist - Base) Shr 4, NDir - 4);
      MtEcRTree(LzAlign, 4, (Dist - Base) And 15);
    End;
  End;
  MtLzRep3 := MtLzRep2; MtLzRep2 := MtLzRep1; MtLzRep1 := MtLzRep0; MtLzRep0 := Dist;
  If MtLzState < 7 Then MtLzState := 7 Else MtLzState := 10;
End;

{ Idx : 0 a 3 (rep0..rep3) ; Len = 1 : rep courte }
Procedure MtLzEncRep(P, Idx, Len : LongInt);
Var PosState, D : LongInt;
Begin
  PosState := P And ((LongInt(1) Shl MtLzPb) - 1);
  MtEcBit(LzIsMatch + MtLzState * 16 + PosState, 1);
  MtEcBit(LzIsRep + MtLzState, 1);
  If Idx = 0 Then
  Begin
    MtEcBit(LzIsRepG0 + MtLzState, 0);
    If Len = 1 Then
    Begin
      MtEcBit(LzIsRep0Long + MtLzState * 16 + PosState, 0);
      If MtLzState < 7 Then MtLzState := 9 Else MtLzState := 11;
      Exit;
    End;
    MtEcBit(LzIsRep0Long + MtLzState * 16 + PosState, 1);
  End
  Else
  Begin
    MtEcBit(LzIsRepG0 + MtLzState, 1);
    If Idx = 1 Then
    Begin
      MtEcBit(LzIsRepG1 + MtLzState, 0);
      D := MtLzRep1;
    End
    Else
    Begin
      MtEcBit(LzIsRepG1 + MtLzState, 1);
      If Idx = 2 Then
      Begin
        MtEcBit(LzIsRepG2 + MtLzState, 0);
        D := MtLzRep2;
      End
      Else
      Begin
        MtEcBit(LzIsRepG2 + MtLzState, 1);
        D := MtLzRep3;
        MtLzRep3 := MtLzRep2;
      End;
      MtLzRep2 := MtLzRep1;
    End;
    MtLzRep1 := MtLzRep0;
    MtLzRep0 := D;
  End;
  MtEcLenC(LzRepLenC, Len, PosState);
  If MtLzState < 7 Then MtLzState := 8 Else MtLzState := 11;
End;

{ code les octets [P0, P1) : un bloc LZMA2 }
Procedure MtLzEncRange(P0, P1 : LongInt; Lazy : Boolean);
Var Pp, Mx, Bl2, Bd2, Nl2, Nd2, Rl2, Ri2, Kk, L2, U : LongInt;
    RepD : Array[0..3] Of LongInt;
Begin
  Pp := P0;
  While (Pp < P1) And (MtErr = 0) Do
  Begin
    Mx := P1 - Pp;
    If Mx > 273 Then Mx := 273;
    MtLzFind(Pp, Mx, Bl2, Bd2);
    RepD[0] := MtLzRep0; RepD[1] := MtLzRep1; RepD[2] := MtLzRep2; RepD[3] := MtLzRep3;
    Rl2 := 0; Ri2 := 0;
    If Pp > 0 Then
      For Kk := 0 To 3 Do
      Begin
        L2 := MtLzRepLen(Pp, RepD[Kk], Mx);
        If L2 > Rl2 Then Begin Rl2 := L2; Ri2 := Kk; End;
      End;
    U := 1;
    If (Rl2 >= 2) And ((Rl2 + 1 >= Bl2) Or ((Rl2 + 2 >= Bl2) And (Bd2 >= 512))) Then
    Begin
      MtLzEncRep(Pp, Ri2, Rl2);
      U := Rl2;
    End
    Else If Bl2 >= 3 Then
    Begin
      If Lazy And (Bl2 < Mx) And (Pp + 1 < P1) Then
      Begin
        MtLzInsert(Pp);
        Nl2 := P1 - Pp - 1; If Nl2 > 273 Then Nl2 := 273;
        MtLzFind(Pp + 1, Nl2, Nl2, Nd2);
        If (Nl2 > Bl2 + 1) Or ((Nl2 > Bl2) And (Nd2 Shr 7 < Bd2)) Then
        Begin
          { mieux vaut un litteral maintenant }
          If MtLzRepLen(Pp, MtLzRep0, 1) = 1 Then MtLzEncRep(Pp, 0, 1)
          Else MtLzEncLit(Pp);
          Inc(Pp);
          Continue;
        End;
        MtLzEncMatch(Pp, Bl2, Bd2);
        For Kk := 1 To Bl2 - 1 Do MtLzInsert(Pp + Kk);
        Inc(Pp, Bl2);
        Continue;
      End;
      MtLzEncMatch(Pp, Bl2, Bd2);
      U := Bl2;
    End
    Else If (Pp > MtLzRep0) And (MtLzRepLen(Pp, MtLzRep0, 1) = 1) Then
    Begin
      MtLzEncRep(Pp, 0, 1);
    End
    Else MtLzEncLit(Pp);
    For Kk := 0 To U - 1 Do MtLzInsert(Pp + Kk);
    Inc(Pp, U);
  End;
End;

{ compresse la source en flux LZMA2 (sans conteneur) ; rend le nombre
  d'octets bruts. DictLog : 18 a 22, Chain : profondeur de recherche }
Function MtLzma2Enc(DictLog, Chain : LongInt; Lazy : Boolean) : LongInt;
Var N, Got, P0, Ctl, Total, K, Keep : LongInt; First, NeedReset : Boolean;
Begin
  MtLzma2Enc := 0;
  MtLzDictE := LongInt(1) Shl DictLog;
  MtLzChain := Chain;
  MtLzWSize := MtLzDictE + 2 * LzChunk + 4096;
  GetMem(MtLzW, MtLzWSize); GetMem(MtLzHash, LzHashSz * 4);
  GetMem(MtLzPrev, MtLzDictE * 4); GetMem(MtEcBuf, 2 * LzChunk + 8192);
  If (MtLzW = Nil) Or (MtLzHash = Nil) Or (MtLzPrev = Nil) Or (MtEcBuf = Nil) Then MtErr := AE_MEM;
  If MtErr = 0 Then
  Begin
    For K := 0 To LzHashSz - 1 Do MtLzHash^[K] := -1;
    MtLzLc := 3; MtLzLp := 0; MtLzPb := 2;
    If Not MtLzProps(3 + 2 * 45) Then MtErr := AE_MEM;
  End;
  If MtErr = 0 Then MtLzReset;
  MtLzWBase := 0; MtLzWEnd := 0; Total := 0;
  First := True; NeedReset := False;
  While MtErr = 0 Do
  Begin
    { faire de la place : garder le dictionnaire }
    If MtLzWEnd - MtLzWBase + LzChunk > MtLzWSize Then
    Begin
      Keep := MtLzDictE;
      K := MtLzWEnd - Keep;            { nouvelle base }
      Move(MtLzW^[K - MtLzWBase], MtLzW^[0], Keep);
      MtLzWBase := K;
    End;
    Got := MtSrcRead(PMtBytes(@MtLzW^[MtLzWEnd - MtLzWBase]), LzChunk);
    If Got <= 0 Then Break;
    P0 := MtLzWEnd;
    Inc(MtLzWEnd, Got);
    Inc(Total, Got);
    If NeedReset Then MtLzReset;
    MtEcInit;
    MtLzEncRange(P0, P0 + Got, Lazy);
    MtEcFlush;
    If MtErr <> 0 Then Break;
    If MtEcLen >= Got Then
    Begin
      { incompressible : bloc non compresse }
      If First Then Ctl := 1 Else Ctl := 2;
      MtAwB(Ctl);
      MtAwB(((Got - 1) Shr 8) And 255); MtAwB((Got - 1) And 255);
      MtAwBlk(PMtBytes(@MtLzW^[P0 - MtLzWBase]), Got);
      NeedReset := True;
      First := False;
      { l'etat du decodeur reste celui d'avant ce bloc : on repart a zero }
      Continue;
    End;
    If First Then Ctl := $E0 Else If NeedReset Then Ctl := $C0 Else Ctl := $80;
    MtAwB(Ctl Or (((Got - 1) Shr 16) And $1F));
    MtAwB(((Got - 1) Shr 8) And 255); MtAwB((Got - 1) And 255);
    MtAwB(((MtEcLen - 1) Shr 8) And 255); MtAwB((MtEcLen - 1) And 255);
    If Ctl >= $C0 Then MtAwB((MtLzPb * 5 + MtLzLp) * 9 + MtLzLc);
    MtAwBlk(MtEcBuf, MtEcLen);
    First := False; NeedReset := False;
  End;
  MtAwB(0);
  If MtLzW <> Nil Then FreeMem(MtLzW, MtLzWSize);
  If MtLzHash <> Nil Then FreeMem(MtLzHash, LzHashSz * 4);
  If MtLzPrev <> Nil Then FreeMem(MtLzPrev, MtLzDictE * 4);
  If MtEcBuf <> Nil Then FreeMem(MtEcBuf, 2 * LzChunk + 8192);
  MtLzW := Nil; MtLzHash := Nil; MtLzPrev := Nil; MtEcBuf := Nil;
  MtLzma2Enc := Total;
End;

{ ---------------------------------------------------------------------
  Famille LHA / ARJ / ZOO
  - decodeur "Huffman statique par blocs" (ar002 d'Okumura) : -lh4- a
    -lh7-, ARJ 1 a 3, ZOO methode 2 ; codeur correspondant (lh5, ARJ) ;
  - ARJ methode 4 (decodeur et codeur, d'apres ARJ.PAS d'OS2-Zero) ;
  - -lh1- (Huffman adaptatif de LZHUF, d'apres LHICE.PAS d'OS2-Zero) ;
  - -lzs- et -lz5- (LArc).
  --------------------------------------------------------------------- }

Var
  MtArC, MtArP, MtArT : THuffM;
  MtArBlock, MtArNp, MtArPBit : LongInt;

Function MtArPtLen(Var H : THuffM; NN, NBit, ISpecial : LongInt) : Boolean;
Var N, I, C : LongInt; Lens : Array[0..31] Of Byte;
Begin
  MtArPtLen := False;
  N := MtMBits(NBit);
  If N = 0 Then
  Begin
    C := MtMBits(NBit);
    H.Single := C;
    MtArPtLen := C < NN;
    Exit;
  End;
  If N > NN Then Exit;
  I := 0;
  While I < N Do
  Begin
    C := MtMBits(3);
    If C = 7 Then
      While MtMBits(1) = 1 Do
      Begin
        Inc(C);
        If C > 24 Then Exit;
      End;
    Lens[I] := C;
    Inc(I);
    If I = ISpecial Then
    Begin
      C := MtMBits(2);
      While (C > 0) And (I < NN) Do
      Begin
        Lens[I] := 0; Inc(I); Dec(C);
      End;
    End;
  End;
  While I < NN Do Begin Lens[I] := 0; Inc(I); End;
  MtArPtLen := MtHuffBuild(H, @Lens, NN);
End;

Function MtArCLen : Boolean;
Var N, I, C : LongInt; Lens : Array[0..511] Of Byte;
Begin
  MtArCLen := False;
  N := MtMBits(9);
  If N = 0 Then
  Begin
    C := MtMBits(9);
    MtArC.Single := C;
    MtArCLen := C < 510;
    Exit;
  End;
  If N > 510 Then Exit;
  I := 0;
  While I < N Do
  Begin
    C := MtHuffDec(MtArT);
    If C <= 2 Then
    Begin
      If C = 0 Then C := 1
      Else If C = 1 Then C := MtMBits(4) + 3
      Else C := MtMBits(9) + 20;
      While (C > 0) And (I < 510) Do
      Begin
        Lens[I] := 0; Inc(I); Dec(C);
      End;
    End
    Else
    Begin
      Lens[I] := C - 2;
      Inc(I);
    End;
  End;
  While I < 510 Do Begin Lens[I] := 0; Inc(I); End;
  MtArCLen := MtHuffBuild(MtArC, @Lens, 510);
End;

Function MtArDecC : LongInt;
Begin
  If MtArBlock = 0 Then
  Begin
    MtArBlock := MtMBits(16);
    If Not MtArPtLen(MtArT, 19, 5, 3) Then MtErr := AE_FORMAT
    Else If Not MtArCLen Then MtErr := AE_FORMAT
    Else If Not MtArPtLen(MtArP, MtArNp, MtArPBit, -1) Then MtErr := AE_FORMAT;
    If MtErr <> 0 Then Begin MtArDecC := 0; Exit; End;
  End;
  Dec(MtArBlock);
  MtArDecC := MtHuffDec(MtArC);
End;

Function MtArDecP : LongInt;
Var J : LongInt;
Begin
  J := MtHuffDec(MtArP);
  If J <> 0 Then J := (LongInt(1) Shl (J - 1)) + MtMBits(J - 1);
  MtArDecP := J;
End;

{ lh4..lh7, ARJ 1..3, ZOO 2 : Np = nombre de codes de position }
Procedure MtArDecode(Np, PBit, Size : LongInt);
Var C, Len : LongInt;
Begin
  If Not MtWinAlloc(65536) Then Begin MtErr := AE_MEM; Exit; End;
  MtArBlock := 0; MtArNp := Np; MtArPBit := PBit;
  MtArC.Single := -1; MtArP.Single := -1; MtArT.Single := -1;
  While (MtOutN < Size) And (MtErr = 0) Do
  Begin
    C := MtArDecC;
    If MtErr <> 0 Then Break;
    If C < 256 Then MtWinPut(C)
    Else
    Begin
      Len := C - 253;
      If MtOutN + Len > Size Then Len := Size - MtOutN;
      MtWinCopy(MtArDecP + 1, Len);
    End;
    If MtBOver > 8 Then MtErr := AE_FORMAT;
  End;
  MtWinFree(65536);
End;

{ ARJ methode 4 }
Function MtArj4Len : LongInt;
Var Plus, Pwr, W : LongInt;
Begin
  Plus := 0; Pwr := 1; W := 0;
  While W < 7 Do
  Begin
    If MtMBits(1) = 0 Then Break;
    Inc(Plus, Pwr); Pwr := Pwr Shl 1; Inc(W);
  End;
  MtArj4Len := MtMBits(W) + Plus;
End;

Function MtArj4Ptr : LongInt;
Var Plus, Pwr, W : LongInt;
Begin
  Plus := 0; Pwr := 512; W := 9;
  While W < 13 Do
  Begin
    If MtMBits(1) = 0 Then Break;
    Inc(Plus, Pwr); Pwr := Pwr Shl 1; Inc(W);
  End;
  MtArj4Ptr := MtMBits(W) + Plus;
End;

Procedure MtArj4Decode(Size : LongInt);
Var C, Len : LongInt;
Begin
  If Not MtWinAlloc(65536) Then Begin MtErr := AE_MEM; Exit; End;
  While (MtOutN < Size) And (MtErr = 0) Do
  Begin
    C := MtArj4Len;
    If C = 0 Then MtWinPut(MtMBits(8))
    Else
    Begin
      Len := C + 2;
      If MtOutN + Len > Size Then Len := Size - MtOutN;
      MtWinCopy(MtArj4Ptr + 1, Len);
    End;
    If MtBOver > 8 Then MtErr := AE_FORMAT;
  End;
  MtWinFree(65536);
End;

{ -lh1- : Huffman adaptatif (LZHUF) }
Const
  LhNChar = 314; LhT = 627; LhR = 626; LhMaxFreq = $8000;

Var
  LhFreq : Array[0..LhT] Of Word;
  LhPrnt : Array[0..LhT + LhNChar - 1] Of Word;
  LhSon  : Array[0..LhT] Of Word;

Procedure LhStart;
Var I, J : LongInt;
Begin
  For I := 0 To LhNChar - 1 Do
  Begin
    LhFreq[I] := 1;
    LhSon[I] := I + LhT;
    LhPrnt[I + LhT] := I;
  End;
  I := 0; J := LhNChar;
  While J <= LhR Do
  Begin
    LhFreq[J] := LhFreq[I] + LhFreq[I + 1];
    LhSon[J] := I;
    LhPrnt[I] := J; LhPrnt[I + 1] := J;
    Inc(I, 2); Inc(J);
  End;
  LhFreq[LhT] := $FFFF;
  LhPrnt[LhR] := 0;
End;

Procedure LhReconst;
Var I, J, K, F, L : LongInt;
Begin
  J := 0;
  For I := 0 To LhT - 1 Do
    If LhSon[I] >= LhT Then
    Begin
      LhFreq[J] := (LhFreq[I] + 1) Shr 1;
      LhSon[J] := LhSon[I];
      Inc(J);
    End;
  I := 0; J := LhNChar;
  While J < LhT Do
  Begin
    K := I + 1;
    F := LhFreq[I] + LhFreq[K];
    LhFreq[J] := F;
    K := J - 1;
    While F < LhFreq[K] Do Dec(K);
    Inc(K);
    L := (J - K) * 2;
    Move(LhFreq[K], LhFreq[K + 1], L);
    LhFreq[K] := F;
    Move(LhSon[K], LhSon[K + 1], L);
    LhSon[K] := I;
    Inc(I, 2); Inc(J);
  End;
  For I := 0 To LhT - 1 Do
  Begin
    K := LhSon[I];
    If K >= LhT Then LhPrnt[K] := I
    Else
    Begin
      LhPrnt[K] := I; LhPrnt[K + 1] := I;
    End;
  End;
End;

Procedure LhUpdate(C : LongInt);
Var I, J, K, L : LongInt;
Begin
  If LhFreq[LhR] = LhMaxFreq Then LhReconst;
  C := LhPrnt[C + LhT];
  Repeat
    Inc(LhFreq[C]);
    K := LhFreq[C];
    L := C + 1;
    If (L < LhT) And (K > LhFreq[L]) Then
    Begin
      While (L < LhT) And (K > LhFreq[L]) Do Inc(L);
      Dec(L);
      LhFreq[C] := LhFreq[L];
      LhFreq[L] := K;
      I := LhSon[C];
      LhPrnt[I] := L;
      If I < LhT Then LhPrnt[I + 1] := L;
      J := LhSon[L];
      LhSon[L] := I;
      LhPrnt[J] := C;
      If J < LhT Then LhPrnt[J + 1] := C;
      LhSon[C] := J;
      C := L;
    End;
    C := LhPrnt[C];
  Until C = 0;
End;

Procedure MtLh1Decode(Size : LongInt);
Var C, Len, Dist, I : LongInt; PH : THuffM; Lens : Array[0..63] Of Byte;
Begin
  If Not MtWinAlloc(4096) Then Begin MtErr := AE_MEM; Exit; End;
  FillChar(MtWin^, 4096, 32);
  For I := 0 To 63 Do
    If I < 1 Then Lens[I] := 3 Else If I < 4 Then Lens[I] := 4 Else If I < 12 Then Lens[I] := 5
    Else If I < 24 Then Lens[I] := 6 Else If I < 48 Then Lens[I] := 7 Else Lens[I] := 8;
  MtHuffBuild(PH, @Lens, 64);
  LhStart;
  While (MtOutN < Size) And (MtErr = 0) Do
  Begin
    C := LhSon[LhR];
    While C < LhT Do C := LhSon[C + MtMBits(1)];
    C := C - LhT;
    LhUpdate(C);
    If C < 256 Then MtWinPut(C)
    Else
    Begin
      Len := C - 253;
      Dist := (MtHuffDec(PH) Shl 6) Or MtMBits(6);
      If MtOutN + Len > Size Then Len := Size - MtOutN;
      MtWinCopy(Dist + 1, Len);
    End;
    If MtBOver > 8 Then MtErr := AE_FORMAT;
  End;
  MtWinFree(4096);
End;

{ -lzs- (LArc, fenetre de 2 Ko) et -lz5- (LArc, 4 Ko) }
Procedure MtLArcDecode(Lz5 : Boolean; Size : LongInt);
Var Mask, Flag, FlagCnt, C, MPos, Len, I, Src : LongInt;
Begin
  If Not MtWinAlloc(4096) Then Begin MtErr := AE_MEM; Exit; End;
  FillChar(MtWin^, 4096, 32);
  If Lz5 Then
  Begin
    Mask := 4095;
    For I := 0 To 255 Do FillChar(MtWin^[I * 13 + 18], 13, I);
    For I := 0 To 255 Do MtWin^[256 * 13 + 18 + I] := I;
    For I := 0 To 255 Do MtWin^[256 * 13 + 256 + 18 + I] := 255 - I;
    FillChar(MtWin^[256 * 13 + 512 + 18], 128, 0);
    FillChar(MtWin^[256 * 13 + 512 + 128 + 18], 128 - 18, 32);
  End
  Else Mask := 2047;
  MtWinMask := Mask;
  Flag := 0; FlagCnt := 0;
  While (MtOutN < Size) And (MtErr = 0) Do
  Begin
    If Lz5 Then
    Begin
      If FlagCnt = 0 Then Begin FlagCnt := 8; Flag := MtGetB; End;
      Dec(FlagCnt);
      C := MtGetB;
      If (Flag And 1) = 0 Then
      Begin
        MPos := C;
        C := MtGetB;
        MPos := MPos + ((C And $F0) Shl 4);
        Len := (C And 15) + 3;
        Src := MPos + 18;
      End
      Else Len := 0;
      Flag := Flag Shr 1;
    End
    Else
    Begin
      If MtMBits(1) <> 0 Then
      Begin
        C := MtMBits(8);
        Len := 0;
      End
      Else
      Begin
        MPos := MtMBits(11);
        Len := MtMBits(4) + 2;
        Src := MPos + 17;
      End;
    End;
    If Len = 0 Then MtWinPut(C And 255)
    Else
    Begin
      If MtOutN + Len > Size Then Len := Size - MtOutN;
      For I := 0 To Len - 1 Do MtWinPut(MtWin^[(Src + I) And Mask]);
    End;
    If (Lz5 And MtInEnd) Or (MtBOver > 8) Then MtErr := AE_FORMAT;
  End;
  MtWinFree(4096);
End;

{ ---------------------------------------------------------------------
  Codeurs LZ77 a fenetre courte (lh5, ARJ 1 a 4, ZOO 2)
  --------------------------------------------------------------------- }

Const
  MfHashSz = 32768;
  MfMaxMatch = 256;
  MfBlockMax = 16000;            { symboles par bloc ar002 }

Var
  MfBuf : PMtBytes;
  MfSize, MfBase, MfEnd, MfWin, MfMaxDist, MfChain, MfKind : LongInt;
  MfHash, MfPrev : PMtLongs;
  MfEof : Boolean;
  MfZooEnd : Boolean;            { ZOO : bloc vide final (fin des donnees) }
  { bloc ar002 }
  ArSymC : PMtWords;
  ArSymP : PMtLongs;
  ArBlkN : LongInt;
  ArFreqC : Array[0..511] Of LongInt;
  ArFreqP : Array[0..31] Of LongInt;
  ArFreqT : Array[0..31] Of LongInt;
  ArLenC : Array[0..511] Of Byte;
  ArLenP, ArLenT : Array[0..31] Of Byte;
  ArCodeC : Array[0..511] Of LongInt;
  ArCodeP, ArCodeT : Array[0..31] Of LongInt;
  ArNp, ArPBit : LongInt;

Function MfB(P : LongInt) : LongInt;
Begin
  MfB := MfBuf^[P - MfBase];
End;

Function MfH(P : LongInt) : LongInt;
Begin
  MfH := ((MfB(P) Shl 10) Xor (MfB(P + 1) Shl 5) Xor MfB(P + 2)) And (MfHashSz - 1);
End;

Procedure MfInsert(P : LongInt);
Var H : LongInt;
Begin
  If P + 3 > MfEnd Then Exit;
  H := MfH(P);
  MfPrev^[P And (MfWin - 1)] := MfHash^[H];
  MfHash^[H] := P;
End;

{ garantit au moins MfMaxMatch octets d'avance apres P (sauf fin) }
Procedure MfFill(P : LongInt);
Var K, Got, NB : LongInt;
Begin
  If MfEof Or (MfEnd - P > MfMaxMatch + 4) Then Exit;
  If MfEnd - MfBase + 32768 > MfSize Then
  Begin
    NB := P - MfWin;
    If NB > MfBase Then
    Begin
      Move(MfBuf^[NB - MfBase], MfBuf^[0], MfEnd - NB);
      MfBase := NB;
    End;
  End;
  K := MfSize - (MfEnd - MfBase);
  If K > 32768 Then K := 32768;
  Got := MtSrcRead(PMtBytes(@MfBuf^[MfEnd - MfBase]), K);
  If Got <= 0 Then MfEof := True Else Inc(MfEnd, Got);
End;

Procedure MfFind(P : LongInt; Var BestL, BestD : LongInt);
Var Cand, Chain, L, MaxL, Lim : LongInt;
Begin
  BestL := 0; BestD := 0;
  MaxL := MfEnd - P;
  If MaxL > MfMaxMatch Then MaxL := MfMaxMatch;
  If MaxL < 3 Then Exit;
  Cand := MfHash^[MfH(P)];
  Chain := MfChain;
  Lim := P - MfMaxDist;
  If Lim < MfBase Then Lim := MfBase;
  While (Cand >= Lim) And (Cand < P) And (Chain > 0) Do
  Begin
    If MfB(Cand + BestL) = MfB(P + BestL) Then
    Begin
      L := 0;
      While (L < MaxL) And (MfB(Cand + L) = MfB(P + L)) Do Inc(L);
      If L > BestL Then
      Begin
        BestL := L; BestD := P - Cand;
        If L >= MaxL Then Break;
      End;
    End;
    Cand := MfPrev^[Cand And (MfWin - 1)];
    Dec(Chain);
  End;
  If BestL < 3 Then BestL := 0;
End;

{ --- sortie ar002 --- }

Procedure ArCountT(N : LongInt);
Var I, K, Cnt : LongInt;
Begin
  For I := 0 To 18 Do ArFreqT[I] := 0;
  I := 0;
  While I < N Do
  Begin
    K := ArLenC[I]; Inc(I);
    If K = 0 Then
    Begin
      Cnt := 1;
      While (I < N) And (ArLenC[I] = 0) Do Begin Inc(I); Inc(Cnt); End;
      If Cnt <= 2 Then Inc(ArFreqT[0], Cnt)
      Else If Cnt <= 18 Then Inc(ArFreqT[1])
      Else If Cnt = 19 Then Begin Inc(ArFreqT[0]); Inc(ArFreqT[1]); End
      Else Inc(ArFreqT[2]);
    End
    Else Inc(ArFreqT[K + 2]);
  End;
End;

Procedure ArWritePt(Lens : PMtBytes; N, NBit, ISpecial : LongInt);
Var I, K : LongInt;
Begin
  While (N > 0) And (Lens^[N - 1] = 0) Do Dec(N);
  MtMPut(N, NBit);
  I := 0;
  While I < N Do
  Begin
    K := Lens^[I]; Inc(I);
    If K <= 6 Then MtMPut(K, 3)
    Else MtMPut((LongInt(1) Shl (K - 3)) - 2, K - 3);
    If I = ISpecial Then
    Begin
      While (I < 6) And (Lens^[I] = 0) Do Inc(I);
      MtMPut((I - 3) And 3, 2);
    End;
  End;
End;

Procedure ArWriteC(N : LongInt);
Var I, K, Cnt : LongInt;
Begin
  MtMPut(N, 9);
  I := 0;
  While I < N Do
  Begin
    K := ArLenC[I]; Inc(I);
    If K = 0 Then
    Begin
      Cnt := 1;
      While (I < N) And (ArLenC[I] = 0) Do Begin Inc(I); Inc(Cnt); End;
      If Cnt <= 2 Then
        For K := 1 To Cnt Do MtMPut(ArCodeT[0], ArLenT[0])
      Else If Cnt <= 18 Then
      Begin
        MtMPut(ArCodeT[1], ArLenT[1]); MtMPut(Cnt - 3, 4);
      End
      Else If Cnt = 19 Then
      Begin
        MtMPut(ArCodeT[0], ArLenT[0]);
        MtMPut(ArCodeT[1], ArLenT[1]); MtMPut(15, 4);
      End
      Else
      Begin
        MtMPut(ArCodeT[2], ArLenT[2]); MtMPut(Cnt - 20, 9);
      End;
    End
    Else MtMPut(ArCodeT[K + 2], ArLenT[K + 2]);
  End;
End;

Function ArNBits(P : LongInt) : LongInt;
Var C : LongInt;
Begin
  C := 0;
  While P <> 0 Do Begin P := P Shr 1; Inc(C); End;
  ArNBits := C;
End;

Function ArCountNZ(Freq : PMtLongs; N : LongInt; Var Last : LongInt) : LongInt;
Var I, K : LongInt;
Begin
  K := 0; Last := 0;
  For I := 0 To N - 1 Do
    If Freq^[I] <> 0 Then Begin Inc(K); Last := I; End;
  ArCountNZ := K;
End;

Procedure ArSendBlock;
Var I, N, C, P, K, OnlyC, OnlyP, OnlyT, NC, NP, NT : LongInt;
Begin
  If ArBlkN = 0 Then Exit;
  For I := 0 To 509 Do ArFreqC[I] := 0;
  For I := 0 To ArNp - 1 Do ArFreqP[I] := 0;
  For I := 0 To ArBlkN - 1 Do
  Begin
    C := ArSymC^[I];
    Inc(ArFreqC[C]);
    If C >= 256 Then Inc(ArFreqP[ArNBits(ArSymP^[I])]);
  End;
  MtMPut(ArBlkN, 16);
  NC := ArCountNZ(@ArFreqC, 510, OnlyC);
  If NC > 1 Then
  Begin
    MtHuffLens(@ArFreqC, 510, 16, @ArLenC);
    MtHuffCodes(@ArLenC, 510, @ArCodeC);
    N := 510;
    While (N > 0) And (ArLenC[N - 1] = 0) Do Dec(N);
    ArCountT(N);
    NT := ArCountNZ(@ArFreqT, 19, OnlyT);
    If NT > 1 Then
    Begin
      MtHuffLens(@ArFreqT, 19, 16, @ArLenT);
      MtHuffCodes(@ArLenT, 19, @ArCodeT);
      ArWritePt(@ArLenT, 19, 5, 3);
    End
    Else
    Begin
      For I := 0 To 18 Do ArLenT[I] := 0;
      MtMPut(0, 5); MtMPut(OnlyT, 5);
    End;
    ArWriteC(N);
  End
  Else
  Begin
    For I := 0 To 509 Do ArLenC[I] := 0;
    MtMPut(0, 5); MtMPut(0, 5); MtMPut(0, 9); MtMPut(OnlyC, 9);
  End;
  NP := ArCountNZ(@ArFreqP, ArNp, OnlyP);
  If NP > 1 Then
  Begin
    MtHuffLens(@ArFreqP, ArNp, 16, @ArLenP);
    MtHuffCodes(@ArLenP, ArNp, @ArCodeP);
    ArWritePt(@ArLenP, ArNp, ArPBit, -1);
  End
  Else
  Begin
    For I := 0 To ArNp - 1 Do ArLenP[I] := 0;
    MtMPut(0, ArPBit); MtMPut(OnlyP, ArPBit);
  End;
  For I := 0 To ArBlkN - 1 Do
  Begin
    C := ArSymC^[I];
    MtMPut(ArCodeC[C], ArLenC[C]);
    If C >= 256 Then
    Begin
      P := ArSymP^[I];
      K := ArNBits(P);
      MtMPut(ArCodeP[K], ArLenP[K]);
      If K > 1 Then MtMPut(P, K - 1);
    End;
  End;
  ArBlkN := 0;
End;

{ --- sortie ARJ methode 4 --- }

Procedure Arj4Len(C : LongInt);
Var W : LongInt;
Begin
  If C = 0 Then W := 0 Else If C <= 2 Then W := 1 Else If C <= 6 Then W := 2
  Else If C <= 14 Then W := 3 Else If C <= 30 Then W := 4 Else If C <= 62 Then W := 5
  Else If C <= 126 Then W := 6 Else W := 7;
  If W < 7 Then
  Begin
    If W > 0 Then MtMPut((LongInt(1) Shl W) - 1, W);
    MtMPut(0, 1);
  End
  Else MtMPut(127, 7);
  If W > 0 Then MtMPut(C - ((LongInt(1) Shl W) - 1), W);
End;

Procedure Arj4Ptr(D : LongInt);
Var W, Plus : LongInt;
Begin
  If D < 512 Then Begin W := 9; Plus := 0; End
  Else If D < 1536 Then Begin W := 10; Plus := 512; End
  Else If D < 3584 Then Begin W := 11; Plus := 1536; End
  Else If D < 7680 Then Begin W := 12; Plus := 3584; End
  Else Begin W := 13; Plus := 7680; End;
  If W < 13 Then
  Begin
    If W > 9 Then MtMPut((LongInt(1) Shl (W - 9)) - 1, W - 9);
    MtMPut(0, 1);
  End
  Else MtMPut(15, 4);
  MtMPut(D - Plus, W);
End;

Procedure MfLit(B : LongInt);
Begin
  If MfKind = 4 Then
  Begin
    Arj4Len(0); MtMPut(B, 8);
  End
  Else
  Begin
    ArSymC^[ArBlkN] := B; Inc(ArBlkN);
    If ArBlkN >= MfBlockMax Then ArSendBlock;
  End;
End;

Procedure MfMatch(Len, Dist : LongInt);
Begin
  If MfKind = 4 Then
  Begin
    Arj4Len(Len - 2); Arj4Ptr(Dist - 1);
  End
  Else
  Begin
    ArSymC^[ArBlkN] := Len + 253; ArSymP^[ArBlkN] := Dist - 1; Inc(ArBlkN);
    If ArBlkN >= MfBlockMax Then ArSendBlock;
  End;
End;

{ compresse la source : Kind 0 = ar002 (Np, PBit, WinBits), 4 = ARJ 4 }
Procedure MtLzEncode(Kind, Np, PBit, WinBits, MaxDist, Chain : LongInt; Lazy : Boolean);
Var P, L, D, L2, D2, K : LongInt;
Begin
  MfKind := Kind; ArNp := Np; ArPBit := PBit;
  MfWin := LongInt(1) Shl WinBits; MfMaxDist := MaxDist; MfChain := Chain;
  MfSize := MfWin * 2 + 65536;
  GetMem(MfBuf, MfSize); GetMem(MfHash, MfHashSz * 4); GetMem(MfPrev, MfWin * 4);
  GetMem(ArSymC, MfBlockMax * 2 + 16); GetMem(ArSymP, MfBlockMax * 4 + 16);
  If (MfBuf = Nil) Or (MfHash = Nil) Or (MfPrev = Nil) Or (ArSymC = Nil) Or (ArSymP = Nil) Then
    MtErr := AE_MEM
  Else
  Begin
    For K := 0 To MfHashSz - 1 Do MfHash^[K] := -1;
    MfBase := 0; MfEnd := 0; MfEof := False; ArBlkN := 0;
    P := 0;
    MfFill(P);
    While (P < MfEnd) And (MtErr = 0) Do
    Begin
      MfFind(P, L, D);
      If L >= 3 Then
      Begin
        If Lazy And (L < MfMaxMatch) And (P + 1 < MfEnd) Then
        Begin
          MfInsert(P);
          MfFind(P + 1, L2, D2);
          If L2 > L + 1 Then
          Begin
            MfLit(MfB(P));
            Inc(P);
            MfFill(P);
            Continue;
          End;
          MfMatch(L, D);
          For K := 1 To L - 1 Do MfInsert(P + K);
          Inc(P, L);
        End
        Else
        Begin
          MfMatch(L, D);
          For K := 0 To L - 1 Do MfInsert(P + K);
          Inc(P, L);
        End;
      End
      Else
      Begin
        MfLit(MfB(P));
        MfInsert(P);
        Inc(P);
      End;
      MfFill(P);
    End;
    If MfKind <> 4 Then ArSendBlock;
    If MfZooEnd Then MtMPut(0, 16);
    MtMFlush;
  End;
  If MfBuf <> Nil Then FreeMem(MfBuf, MfSize);
  If MfHash <> Nil Then FreeMem(MfHash, MfHashSz * 4);
  If MfPrev <> Nil Then FreeMem(MfPrev, MfWin * 4);
  If ArSymC <> Nil Then FreeMem(ArSymC, MfBlockMax * 2 + 16);
  If ArSymP <> Nil Then FreeMem(ArSymP, MfBlockMax * 4 + 16);
  MfBuf := Nil; MfHash := Nil; MfPrev := Nil; ArSymC := Nil; ArSymP := Nil;
End;

{ ---------------------------------------------------------------------
  Famille LZW et ARC
  - RLE90 (ARC : octet $90 = repetition) dans les deux sens ;
  - LZW de compress (.Z), d'ARC 8 (crunch, 12 bits) et d'ARC 9 (squash,
    13 bits), avec la particularite des groupes de N octets de compress ;
  - ancien "crunch" d'ARC 5 a 7 (12 bits fixes, table hachee) ;
  - "squeeze" d'ARC 4 (Huffman statique) ;
  - LZW de ZOO (methode 1, 9 a 13 bits, codes 256 = remise a zero,
    257 = fin).
  Ecrit d'apres les descriptions publiques des formats.
  --------------------------------------------------------------------- }

Var
  MtRleOn : Boolean;       { la sortie passe par le decodeur RLE90 }
  MtRleSt, MtRleLast : LongInt;
  MtEmitMax : LongInt;     { taille d'origine a ne pas depasser (-1 : libre) }
  { codeur RLE90 : file d'attente de sortie }
  MtRqBuf : Array[0..7] Of Byte;
  MtRqN, MtRqP, MtRqPend : LongInt;
  MtRqEof : Boolean;
  { les codeurs LZW lisent par MtPull : RLE90 ou source directe }
  MtPullRle : Boolean;
  MtPullN : LongInt;       { octets fournis au codeur }

Procedure MtRleReset;
Begin
  MtRleSt := 0; MtRleLast := 0; MtEmitMax := -1;
End;

{ octet decompresse : passe par le decodeur RLE90 si besoin }
Procedure MtEmit(B : LongInt);
Var K : LongInt;
Begin
  If Not MtRleOn Then
  Begin
    MtPutB(B);
    Exit;
  End;
  If MtRleSt = 0 Then
  Begin
    If B = $90 Then MtRleSt := 1
    Else
    Begin
      MtPutB(B); MtRleLast := B;
    End;
  End
  Else
  Begin
    If B = 0 Then MtPutB($90)
    Else
      For K := 2 To B Do
        If (MtEmitMax < 0) Or (MtOutN < MtEmitMax) Then MtPutB(MtRleLast);
    MtRleSt := 0;
  End;
End;

{ RLE90 en lecture : copie decodee de l'entree (ARC methode 3) }
Procedure MtUnRle(Limit : LongInt);
Var C : LongInt;
Begin
  MtRleOn := True; MtRleReset;
  While (MtErr = 0) Do
  Begin
    C := MtGetB;
    If C < 0 Then Break;
    MtEmit(C);
  End;
End;

{ codeur RLE90 : fournit l'octet suivant (-1 a la fin) }
Procedure MtRqStart;
Begin
  MtRqN := 0; MtRqP := 0; MtRqEof := False;
  MtRqPend := MtSrcGetB;
End;

Function MtRleGet : LongInt;
Var B, N : LongInt;
Begin
  If MtRqP >= MtRqN Then
  Begin
    MtRqN := 0; MtRqP := 0;
    B := MtRqPend;
    If B < 0 Then Begin MtRleGet := -1; Exit; End;
    N := 1;
    MtRqPend := MtSrcGetB;
    If B = $90 Then
    Begin
      MtRqBuf[0] := $90; MtRqBuf[1] := 0; MtRqN := 2;
    End
    Else
    Begin
      While (MtRqPend = B) And (N < 255) Do
      Begin
        Inc(N);
        MtRqPend := MtSrcGetB;
      End;
      MtRqBuf[0] := B;
      If N >= 3 Then
      Begin
        MtRqBuf[1] := $90; MtRqBuf[2] := N; MtRqN := 3;
      End
      Else If N = 2 Then
      Begin
        MtRqBuf[1] := B; MtRqN := 2;
      End
      Else MtRqN := 1;
    End;
  End;
  MtRleGet := MtRqBuf[MtRqP];
  Inc(MtRqP);
End;

Function MtPull : LongInt;
Var B : LongInt;
Begin
  If MtPullRle Then B := MtRleGet Else B := MtSrcGetB;
  If B >= 0 Then Inc(MtPullN);
  MtPull := B;
End;

{ ---------------------------------------------------------------------
  LZW de compress
  --------------------------------------------------------------------- }

Const
  MtLzHSize = 69001;

Var
  LwPrefix : PMtWords;
  LwSuffix, LwStack : PMtBytes;
  LwHTab : PMtLongs;
  LwCTab : PMtWords;
  LwNBits, LwMaxCode, LwMaxMax, LwNext, LwUsed, LwEp, LwAvail : LongInt;
  LwClear : Boolean;

Function LwAlloc(Enc : Boolean) : Boolean;
Begin
  If Enc Then
  Begin
    GetMem(LwHTab, MtLzHSize * 4);
    GetMem(LwCTab, MtLzHSize * 2);
    LwAlloc := (LwHTab <> Nil) And (LwCTab <> Nil);
  End
  Else
  Begin
    GetMem(LwPrefix, 65536 * 2);
    GetMem(LwSuffix, 65536);
    GetMem(LwStack, 65536);
    LwAlloc := (LwPrefix <> Nil) And (LwSuffix <> Nil) And (LwStack <> Nil);
  End;
End;

Procedure LwRelease;
Begin
  If LwHTab <> Nil Then FreeMem(LwHTab, MtLzHSize * 4);
  If LwCTab <> Nil Then FreeMem(LwCTab, MtLzHSize * 2);
  If LwPrefix <> Nil Then FreeMem(LwPrefix, 65536 * 2);
  If LwSuffix <> Nil Then FreeMem(LwSuffix, 65536);
  If LwStack <> Nil Then FreeMem(LwStack, 65536);
  LwHTab := Nil; LwCTab := Nil; LwPrefix := Nil; LwSuffix := Nil; LwStack := Nil;
End;

Procedure LwSkip(N : LongInt);
Var K : LongInt;
Begin
  While N > 0 Do
  Begin
    K := N;
    If K > 16 Then K := 16;
    MtLBits(K);
    Inc(LwUsed, K);
    Dec(N, K);
  End;
End;

Function LwGetCode(MaxBits : LongInt) : LongInt;
Var R : LongInt;
Begin
  If LwClear Or (LwNext > LwMaxCode) Then
  Begin
    R := (LwUsed - LwEp) Mod (LwNBits * 8);
    If R <> 0 Then LwSkip(LwNBits * 8 - R);
    LwEp := LwUsed;
    If LwNext > LwMaxCode Then
    Begin
      Inc(LwNBits);
      If LwNBits = MaxBits Then LwMaxCode := LwMaxMax
      Else LwMaxCode := (LongInt(1) Shl LwNBits) - 1;
    End;
    If LwClear Then
    Begin
      LwNBits := 9; LwMaxCode := 511; LwClear := False;
    End;
  End;
  If LwAvail - LwUsed < LwNBits Then
  Begin
    LwGetCode := -1;
    Exit;
  End;
  Inc(LwUsed, LwNBits);
  LwGetCode := MtLBits(LwNBits);
End;

{ decode CompLen octets de LZW (compress) ; MaxBits de 9 a 16 }
Procedure MtLzwDecode(MaxBits, CompLen : LongInt; BlockMode : Boolean);
Var Code, OldCode, InCode, FinChar, Sp : LongInt;
Begin
  If (MaxBits < 9) Or (MaxBits > 16) Then Begin MtErr := AE_METHOD; Exit; End;
  If Not LwAlloc(False) Then Begin LwRelease; MtErr := AE_MEM; Exit; End;
  LwNBits := 9; LwMaxCode := 511; LwMaxMax := LongInt(1) Shl MaxBits;
  If BlockMode Then LwNext := 257 Else LwNext := 256;
  LwClear := False; LwUsed := 0; LwEp := 0;
  If CompLen > $0FFFFFFF Then CompLen := $0FFFFFFF;
  LwAvail := CompLen * 8;
  For Code := 0 To 255 Do
  Begin
    LwPrefix^[Code] := 0; LwSuffix^[Code] := Code;
  End;
  OldCode := LwGetCode(MaxBits);
  FinChar := OldCode;
  If OldCode >= 0 Then
  Begin
    If OldCode > 255 Then MtErr := AE_FORMAT Else MtEmit(OldCode);
    While MtErr = 0 Do
    Begin
      Code := LwGetCode(MaxBits);
      If Code < 0 Then Break;
      If (Code = 256) And BlockMode Then
      Begin
        LwClear := True;
        LwNext := 256;
        Code := LwGetCode(MaxBits);
        If Code < 0 Then Break;
      End;
      InCode := Code;
      Sp := 0;
      If Code >= LwNext Then
      Begin
        If Code > LwNext Then Begin MtErr := AE_FORMAT; Break; End;
        LwStack^[Sp] := FinChar; Inc(Sp);
        Code := OldCode;
      End;
      While (Code >= 256) And (Sp < 65535) Do
      Begin
        LwStack^[Sp] := LwSuffix^[Code]; Inc(Sp);
        Code := LwPrefix^[Code];
      End;
      FinChar := LwSuffix^[Code];
      LwStack^[Sp] := FinChar; Inc(Sp);
      While Sp > 0 Do
      Begin
        Dec(Sp);
        MtEmit(LwStack^[Sp]);
      End;
      If LwNext < LwMaxMax Then
      Begin
        LwPrefix^[LwNext] := OldCode;
        LwSuffix^[LwNext] := FinChar;
        Inc(LwNext);
      End;
      OldCode := InCode;
    End;
  End;
  LwRelease;
End;

{ --- codeur LZW de compress --- }

Var
  LeEp, LeBitsOut : LongInt;

Procedure LeOutput(Code, MaxBits : LongInt);
Var R : LongInt;
Begin
  MtLPut(Code, LwNBits);
  Inc(LeEp, LwNBits); Inc(LeBitsOut, LwNBits);
  If (LwNext > LwMaxCode) Or LwClear Then
  Begin
    R := LeEp Mod (LwNBits * 8);
    If R <> 0 Then
    Begin
      R := LwNBits * 8 - R;
      Inc(LeBitsOut, R);
      While R > 0 Do
      Begin
        If R >= 16 Then Begin MtLPut(0, 16); Dec(R, 16); End
        Else Begin MtLPut(0, R); R := 0; End;
      End;
    End;
    LeEp := 0;
    If LwClear Then
    Begin
      LwNBits := 9; LwMaxCode := 511; LwClear := False;
    End
    Else
    Begin
      Inc(LwNBits);
      If LwNBits = MaxBits Then LwMaxCode := LwMaxMax
      Else LwMaxCode := (LongInt(1) Shl LwNBits) - 1;
    End;
  End;
End;

{ compresse les octets de MtPull ; ecrit par MtLPut (l'appelant ecrit
  l'en-tete et appelle MtLFlush) }
Procedure MtLzwEncode(MaxBits : LongInt);
Var Ent, C, FCode, I, Disp, InCount, Checkpoint, Ratio, Rat, BytesOut : LongInt;
    Found : Boolean;
Begin
  If Not LwAlloc(True) Then Begin LwRelease; MtErr := AE_MEM; Exit; End;
  For I := 0 To MtLzHSize - 1 Do LwHTab^[I] := -1;
  LwNBits := 9; LwMaxCode := 511; LwMaxMax := LongInt(1) Shl MaxBits;
  LwNext := 257; LwClear := False; LeEp := 0; LeBitsOut := 24;
  Ratio := 0; Checkpoint := 10000;
  Ent := MtPull;
  If Ent >= 0 Then
  Begin
    InCount := 1;
    While MtErr = 0 Do
    Begin
      C := MtPull;
      If C < 0 Then Break;
      Inc(InCount);
      FCode := (C Shl MaxBits) + Ent;
      I := (C Shl 8) Xor Ent;
      Found := False;
      If LwHTab^[I] = FCode Then Found := True
      Else If LwHTab^[I] >= 0 Then
      Begin
        If I = 0 Then Disp := 1 Else Disp := MtLzHSize - I;
        Repeat
          Dec(I, Disp);
          If I < 0 Then Inc(I, MtLzHSize);
          If LwHTab^[I] = FCode Then Found := True;
        Until Found Or (LwHTab^[I] < 0);
      End;
      If Found Then
      Begin
        Ent := LwCTab^[I];
        Continue;
      End;
      LeOutput(Ent, MaxBits);
      Ent := C;
      If LwNext < LwMaxMax Then
      Begin
        LwCTab^[I] := LwNext;
        Inc(LwNext);
        LwHTab^[I] := FCode;
      End
      Else If InCount >= Checkpoint Then
      Begin
        Checkpoint := InCount + 10000;
        BytesOut := LeBitsOut Shr 3;
        If BytesOut < 1 Then BytesOut := 1;
        If InCount > $007FFFFF Then
        Begin
          Rat := BytesOut Shr 8;
          If Rat = 0 Then Rat := $7FFFFFFF Else Rat := InCount Div Rat;
        End
        Else Rat := (InCount Shl 8) Div BytesOut;
        If Rat > Ratio Then Ratio := Rat
        Else
        Begin
          Ratio := 0;
          For I := 0 To MtLzHSize - 1 Do LwHTab^[I] := -1;
          LwNext := 257;
          LwClear := True;
          LeOutput(256, MaxBits);
        End;
      End;
    End;
    LeOutput(Ent, MaxBits);
  End;
  LwRelease;
End;

{ ---------------------------------------------------------------------
  ARC 5 a 7 : ancien crunch (12 bits fixes)
  --------------------------------------------------------------------- }

Function MtOldH(Pred, Foll : LongInt) : LongInt;
Var L : LongInt;
Begin
  L := ((Pred + Foll) Or $0800) And $FFFF;
  L := L * L;
  MtOldH := (L Shr 6) And $0FFF;
End;

Function MtNewH(Pred, Foll : LongInt) : LongInt;
Begin
  MtNewH := (((Pred + Foll) And $FFFF) * 15073) And $0FFF;
End;

{ table : LwPrefix = predecesseur ($FFFF = aucun), LwSuffix = suivant,
  LwHTab^[i] = suivant dans la liste (bits 0..15) + utilise (bit 16) }
Procedure MtOcUpd(Pred, Foll : LongInt; NewHash : Boolean);
Var L, T, N : LongInt;
Begin
  If NewHash Then L := MtNewH(Pred, Foll) Else L := MtOldH(Pred, Foll);
  If (LwHTab^[L] And $10000) <> 0 Then
  Begin
    N := 0;
    While ((LwHTab^[L] And $FFFF) <> 0) And (N < 4096) Do
    Begin
      L := LwHTab^[L] And $FFFF; Inc(N);
    End;
    T := (L + 101) And $0FFF;
    N := 0;
    While ((LwHTab^[T] And $10000) <> 0) And (N < 4096) Do
    Begin
      Inc(T); If T = 4096 Then T := 0; Inc(N);
    End;
    If N >= 4096 Then Exit;
    LwHTab^[L] := (LwHTab^[L] And $10000) Or T;
    L := T;
  End;
  LwHTab^[L] := $10000;
  LwPrefix^[L] := Pred And $FFFF;
  LwSuffix^[L] := Foll;
End;

Procedure MtOldCrunch(CompLen : LongInt; NewHash : Boolean);
Var Code, OldCode, InCode, FinChar, LastChar, Sp, I, Used, Added : LongInt;
    Unknown : Boolean;
Begin
  If Not LwAlloc(False) Then Begin LwRelease; MtErr := AE_MEM; Exit; End;
  GetMem(LwHTab, 4096 * 4);
  If LwHTab = Nil Then Begin LwRelease; MtErr := AE_MEM; Exit; End;
  For I := 0 To 4095 Do Begin LwHTab^[I] := 0; LwPrefix^[I] := $FFFF; LwSuffix^[I] := 0; End;
  For I := 0 To 255 Do MtOcUpd($FFFF, I, NewHash);
  Added := 256;
  Used := 0;
  If CompLen * 8 >= 12 Then
  Begin
    Code := MtMBits(12); Inc(Used, 12);
    OldCode := Code;
    FinChar := LwSuffix^[Code];
    MtEmit(FinChar);
    While (MtErr = 0) And (CompLen * 8 - Used >= 12) Do
    Begin
      Code := MtMBits(12); Inc(Used, 12);
      InCode := Code;
      Unknown := False;
      If (LwHTab^[Code] And $10000) = 0 Then
      Begin
        LastChar := FinChar; Code := OldCode; Unknown := True;
      End;
      Sp := 0;
      While (LwPrefix^[Code] <> $FFFF) And (Sp < 4096) Do
      Begin
        LwStack^[Sp] := LwSuffix^[Code]; Inc(Sp);
        Code := LwPrefix^[Code];
      End;
      FinChar := LwSuffix^[Code];
      MtEmit(FinChar);
      While Sp > 0 Do Begin Dec(Sp); MtEmit(LwStack^[Sp]); End;
      If Unknown Then
      Begin
        FinChar := LastChar;
        MtEmit(FinChar);
      End;
      If Added < 4096 Then
      Begin
        MtOcUpd(OldCode, FinChar, NewHash);
        Inc(Added);
      End;
      OldCode := InCode;
    End;
  End;
  FreeMem(LwHTab, 4096 * 4); LwHTab := Nil;
  LwRelease;
End;

{ ---------------------------------------------------------------------
  ARC 4 : squeeze
  --------------------------------------------------------------------- }

Procedure MtUnSqueeze(Size : LongInt);
Var NumNodes, I, Cur, A : LongInt;
    Node : PMtLongs;
Begin
  NumNodes := MtGet16;
  If (NumNodes < 0) Or (NumNodes > 257) Then Begin MtErr := AE_FORMAT; Exit; End;
  If NumNodes = 0 Then Exit;
  GetMem(Node, NumNodes * 8);
  If Node = Nil Then Begin MtErr := AE_MEM; Exit; End;
  For I := 0 To NumNodes * 2 - 1 Do
  Begin
    A := MtGet16;
    If A >= $8000 Then A := A - $10000;
    Node^[I] := A;
  End;
  MtBB := 0; MtBC := 0;
  MtEmitMax := Size;
  While (MtErr = 0) Do
  Begin
    Cur := 0;
    Repeat
      Cur := Node^[Cur * 2 + MtLBits(1)];
      If MtBOver > 2 Then Cur := -257;
    Until (Cur < 0) Or (Cur >= NumNodes);
    If Cur >= NumNodes Then Begin MtErr := AE_FORMAT; Break; End;
    Cur := -(Cur + 1);
    If Cur = 256 Then Break;
    MtEmit(Cur);
    { ARC 5.21 ecrit parfois des octets de trop apres une longue
      repetition : la taille d'origine fait foi (comme nomarch) }
    If MtOutN >= Size Then Break;
  End;
  MtEmitMax := -1;
  FreeMem(Node, NumNodes * 8);
End;

{ ---------------------------------------------------------------------
  LZW de ZOO (methode 1)
  --------------------------------------------------------------------- }

Procedure MtZooLzwDecode(Size : LongInt);
Var Code, OldCode, InCode, FinChar, Sp, NBits, MaxCode, Free : LongInt;
    First : Boolean;
Begin
  If Not LwAlloc(False) Then Begin LwRelease; MtErr := AE_MEM; Exit; End;
  For Code := 0 To 255 Do Begin LwPrefix^[Code] := 0; LwSuffix^[Code] := Code; End;
  NBits := 9; MaxCode := 512; Free := 258; First := True;
  OldCode := 0; FinChar := 0;
  While MtErr = 0 Do
  Begin
    Code := MtLBits(NBits);
    If MtBOver > 4 Then Begin MtErr := AE_FORMAT; Break; End;
    If Code = 256 Then
    Begin
      NBits := 9; MaxCode := 512; Free := 258; First := True;
      Continue;
    End;
    If Code = 257 Then Break;
    If First Then
    Begin
      If Code > 255 Then Begin MtErr := AE_FORMAT; Break; End;
      OldCode := Code; FinChar := Code;
      MtPutB(Code);
      First := False;
      Continue;
    End;
    InCode := Code;
    Sp := 0;
    If Code >= Free Then
    Begin
      If Code > Free Then Begin MtErr := AE_FORMAT; Break; End;
      LwStack^[Sp] := FinChar; Inc(Sp);
      Code := OldCode;
    End;
    While (Code > 255) And (Sp < 65535) Do
    Begin
      LwStack^[Sp] := LwSuffix^[Code]; Inc(Sp);
      Code := LwPrefix^[Code];
    End;
    FinChar := Code;
    MtPutB(Code);
    While Sp > 0 Do Begin Dec(Sp); MtPutB(LwStack^[Sp]); End;
    If Free < 8192 Then
    Begin
      LwSuffix^[Free] := FinChar;
      LwPrefix^[Free] := OldCode;
      Inc(Free);
      If (Free >= MaxCode) And (NBits < 13) Then
      Begin
        Inc(NBits); MaxCode := MaxCode Shl 1;
      End;
    End;
    OldCode := InCode;
  End;
  LwRelease;
End;

Var
  ZeBits, ZeFree, ZeMax : LongInt;
  ZeFirst : Boolean;

Procedure ZeEmit(Code : LongInt);
Begin
  MtLPut(Code, ZeBits);
  If Code = 256 Then
  Begin
    ZeBits := 9; ZeMax := 512; ZeFree := 258; ZeFirst := True;
  End
  Else If Code = 257 Then
  Else If ZeFirst Then ZeFirst := False
  Else If ZeFree < 8192 Then
  Begin
    Inc(ZeFree);
    If (ZeFree >= ZeMax) And (ZeBits < 13) Then
    Begin
      Inc(ZeBits); ZeMax := ZeMax Shl 1;
    End;
  End;
End;

Procedure MtZooLzwEncode;
Var Ent, C, FCode, I, Disp, EncFree : LongInt;
    Found : Boolean;
Begin
  If Not LwAlloc(True) Then Begin LwRelease; MtErr := AE_MEM; Exit; End;
  For I := 0 To MtLzHSize - 1 Do LwHTab^[I] := -1;
  ZeBits := 9;
  ZeEmit(256);
  EncFree := 258;
  Ent := MtPull;
  If Ent >= 0 Then
  Begin
    While MtErr = 0 Do
    Begin
      C := MtPull;
      If C < 0 Then Break;
      FCode := (C Shl 13) + Ent;
      I := (C Shl 8) Xor Ent;
      Found := False;
      If LwHTab^[I] = FCode Then Found := True
      Else If LwHTab^[I] >= 0 Then
      Begin
        If I = 0 Then Disp := 1 Else Disp := MtLzHSize - I;
        Repeat
          Dec(I, Disp);
          If I < 0 Then Inc(I, MtLzHSize);
          If LwHTab^[I] = FCode Then Found := True;
        Until Found Or (LwHTab^[I] < 0);
      End;
      If Found Then
      Begin
        Ent := LwCTab^[I];
        Continue;
      End;
      ZeEmit(Ent);
      Ent := C;
      If EncFree < 8192 Then
      Begin
        LwCTab^[I] := EncFree;
        LwHTab^[I] := FCode;
        Inc(EncFree);
      End;
      If EncFree >= 8192 Then
      Begin
        ZeEmit(256);
        For I := 0 To MtLzHSize - 1 Do LwHTab^[I] := -1;
        EncFree := 258;
      End;
    End;
    ZeEmit(Ent);
  End;
  ZeEmit(257);
  MtLFlush;
  LwRelease;
End;

{ ---------------------------------------------------------------------
  Catalogue : entrees, index des noms, repertoires implicites
  --------------------------------------------------------------------- }

Const
  MtHashSz = 16384;

Var
  MtXA, MtXB, MtXC : PMtLongs;   { champs supplementaires des entrees }
  MtHHead : PMtLongs;            { index des noms : tete de liste }
  MtHLink : PMtLongs;            { suivant dans la liste }
  MtEff : PMtBytes;              { selection effective / entrees gardees }
  MtHdr : Array[0..1023] Of Byte;   { en-tete en preparation }
  MtNoTar : Boolean;

Procedure MtInit;
Begin
  If MtReady Then Exit;
  MtInitCrc;
  GetMem(MtInBuf, MtBufSz); GetMem(MtOutBuf, MtBufSz);
  GetMem(MtAwBuf, MtBufSz); GetMem(MtSrcBuf, MtBufSz);
  GetMem(MtXA, ArcMaxEnt * 4); GetMem(MtXB, ArcMaxEnt * 4); GetMem(MtXC, ArcMaxEnt * 4);
  GetMem(MtHHead, MtHashSz * 4); GetMem(MtHLink, ArcMaxEnt * 4);
  GetMem(MtEff, ArcMaxEnt);
  MtArcH := -1; MtTmpFile := '';
  MtSeed := 12345;
  MtReady := True;
End;

Function MtNameHash(Const S : String) : LongInt;
Var K, H, C : LongInt;
Begin
  H := 0;
  For K := 1 To Length(S) Do
  Begin
    C := Ord(S[K]);
    If (C >= 97) And (C <= 122) Then Dec(C, 32);
    H := (H * 31 + C) And (MtHashSz - 1);
  End;
  MtNameHash := H;
End;

Function MtFindName(Const S : String) : LongInt;
Var I : LongInt; U : String;
Begin
  MtFindName := -1;
  U := MtUp(S);
  I := MtHHead^[MtNameHash(S)];
  While I >= 0 Do
  Begin
    If MtUp(ArcEnt[I]^.Name) = U Then
    Begin
      MtFindName := I;
      Exit;
    End;
    I := MtHLink^[I];
  End;
End;

Var
  MtFull : Boolean;        { catalogue plein : archive non modifiable }

Procedure MtClearEnts;
Var I : LongInt;
Begin
  MtFull := False;
  For I := 0 To ArcCount - 1 Do
    If ArcEnt[I] <> Nil Then
    Begin
      FreeMem(ArcEnt[I], SizeOf(TArcEnt));
      ArcEnt[I] := Nil;
    End;
  ArcCount := 0;
  For I := 0 To MtHashSz - 1 Do MtHHead^[I] := -1;
End;

{ nouvelle entree (Nil si le catalogue est plein) }
Function MtNewEnt(Const Name : String) : PArcEnt;
Var E : PArcEnt; H : LongInt;
Begin
  MtNewEnt := Nil;
  If ArcCount >= ArcMaxEnt Then Begin MtFull := True; Exit; End;
  GetMem(E, SizeOf(TArcEnt));
  If E = Nil Then Begin MtErr := AE_MEM; Exit; End;
  E^.Name := MtCleanName(Name);
  E^.Size := 0; E^.&Packed := 0; E^.DosTime := 0; E^.Attr := $20; E^.Crc := 0;
  E^.Method := ''; E^.IsDir := False; E^.Crypted := False;
  E^.P1 := -1; E^.P2 := -1; E^.P3 := 0; E^.P4 := 0;
  ArcEnt[ArcCount] := E;
  ArcSel[ArcCount] := 0;
  MtXA^[ArcCount] := 0; MtXB^[ArcCount] := 0; MtXC^[ArcCount] := -1;
  H := MtNameHash(E^.Name);
  MtHLink^[ArcCount] := MtHHead^[H];
  MtHHead^[H] := ArcCount;
  Inc(ArcCount);
  MtNewEnt := E;
End;

Function MtDirMethod : String;
Begin
  MtDirMethod := 'R'#130'pertoire';
End;

Procedure MtImplicitDirs;
Var I : LongInt; D : String; E : PArcEnt;
Begin
  I := 0;
  While I < ArcCount Do
  Begin
    D := MtDirName(ArcEnt[I]^.Name);
    While (D <> '') And (MtFindName(D) < 0) Do
    Begin
      E := MtNewEnt(D);
      If E = Nil Then Exit;
      E^.IsDir := True; E^.Attr := $10; E^.DosTime := ArcEnt[I]^.DosTime;
      E^.Method := MtDirMethod;
      D := MtDirName(D);
    End;
    Inc(I);
  End;
End;

{ un nom sur a extraire : ni lecteur, ni '..' }
Function MtSafeName(Const S : String) : Boolean;
Var K : LongInt; T : String;
Begin
  MtSafeName := False;
  If (S = '') Or (Pos(':', S) > 0) Then Exit;
  T := '\' + S + '\';
  If Pos('\..\', T) > 0 Then Exit;
  For K := 1 To Length(S) Do If S[K] < ' ' Then Exit;
  MtSafeName := True;
End;

{ --- lecteur : se placer a une position (sans relire si deja en tampon) --- }
Procedure MtInGoto(Pos : LongInt);
Var B : LongInt;
Begin
  B := MtInFPos - MtInLen;
  If (MtInH = MtArcH) And (MtInLeft = MtNoLimit) And Not MtInCrypt And (Pos >= B) And (Pos <= MtInFPos) Then
  Begin
    MtInPos := Pos - B;
    MtInEnd := False;
    MtBB := 0; MtBC := 0; MtBOver := 0;
  End
  Else MtInStart(MtArcH, Pos, -1);
End;

{ realigne le lecteur sur l'octet qui suit les bits deja consommes }
Procedure MtInSync;
Var P, L : LongInt;
Begin
  P := MtInTell - (MtBC Shr 3);
  If MtInLeft = MtNoLimit Then L := -1 Else L := MtInLeft + (MtInLen - MtInPos) + (MtBC Shr 3);
  MtInStart(MtInH, P, L);
End;

Function MtGetStr(N : LongInt) : String;    { N octets ; s'arrete au 0 }
Var S : String; K, C : LongInt; Z : Boolean;
Begin
  S := ''; Z := False;
  For K := 1 To N Do
  Begin
    C := MtGetB;
    If C <= 0 Then Z := True;
    If Not Z And (Length(S) < 255) Then S := S + Chr(C);
  End;
  MtGetStr := S;
End;

Function MtGetZStr : String;                 { chaine terminee par 0 }
Var S : String; C : LongInt;
Begin
  S := '';
  Repeat
    C := MtGetB;
    If C > 0 Then If Length(S) < 255 Then S := S + Chr(C);
  Until C <= 0;
  MtGetZStr := S;
End;

Procedure MtSkip(N : LongInt);
Begin
  While (N > 0) And Not MtInEnd Do
  Begin
    MtGetB;
    Dec(N);
  End;
End;

Function MtUnixAttr(Mode : LongInt) : LongInt;
Begin
  If (Mode And $F000) = $4000 Then MtUnixAttr := $10
  Else If (Mode And $80) = 0 Then MtUnixAttr := $21
  Else MtUnixAttr := $20;
End;

{ ---------------------------------------------------------------------
  ZIP
  --------------------------------------------------------------------- }

Function MtZipMethName(M : LongInt) : String;
Begin
  Case M Of
    0 : MtZipMethName := 'Stock'#130;
    1 : MtZipMethName := 'Shrunk';
    2, 3, 4, 5 : MtZipMethName := 'Reduced' + MtNum(M - 1);
    6 : MtZipMethName := 'Imploded';
    8 : MtZipMethName := 'Deflate';
    9 : MtZipMethName := 'Deflate64';
    12 : MtZipMethName := 'BZip2';
    14 : MtZipMethName := 'LZMA';
    99 : MtZipMethName := 'AES';
  Else
    MtZipMethName := 'M'#130'thode ' + MtNum(M);
  End;
End;

Procedure MtReadZip;
Var Sz, TailN, K, EocdAt, NEnt, CdSize, CdOff, CLen, Delta, CdPos, Made, Flags, Meth, Tm, Dt,
    Crc, CSz, USz, NLen, XLen, MLen, EAttr, Off, Id, DSz, XP, Sig, I, Host : LongInt;
    Buf : PMtBytes; Name, UName : String; E : PArcEnt;
Begin
  Sz := FSize(MtArcH);
  TailN := 65557 + 22;
  If TailN > Sz Then TailN := Sz;
  GetMem(Buf, TailN + 4);
  If Buf = Nil Then Begin MtErr := AE_MEM; Exit; End;
  FSeek(MtArcH, Sz - TailN);
  FRead(MtArcH, Buf, TailN);
  EocdAt := -1;
  K := TailN - 22;
  While K >= 0 Do
  Begin
    If (Buf^[K] = $50) And (Buf^[K + 1] = $4B) And (Buf^[K + 2] = 5) And (Buf^[K + 3] = 6) Then
    Begin
      EocdAt := K;
      Break;
    End;
    Dec(K);
  End;
  If EocdAt < 0 Then
  Begin
    FreeMem(Buf, TailN + 4);
    MtErr := AE_FORMAT;
    Exit;
  End;
  NEnt := MtRd16(Buf, EocdAt + 10);
  CdSize := MtRd32(Buf, EocdAt + 12);
  CdOff := MtRd32(Buf, EocdAt + 16);
  CLen := MtRd16(Buf, EocdAt + 20);
  ArcComment := '';
  For K := 0 To CLen - 1 Do
    If (K < 255) And (EocdAt + 22 + K < TailN) Then
      ArcComment := ArcComment + Chr(Buf^[EocdAt + 22 + K]);
  EocdAt := Sz - TailN + EocdAt;
  FreeMem(Buf, TailN + 4);
  Delta := 0;
  If (NEnt = $FFFF) Or (CdOff = -1) Or (CdSize = -1) Then
  Begin
    { ZIP64 : localisateur 20 octets avant }
    MtInStart(MtArcH, EocdAt - 20, 20);
    If MtGet32 = $07064B50 Then
    Begin
      MtGet32;
      K := MtGet32;
      MtInStart(MtArcH, K, 56);
      If MtGet32 = $06064B50 Then
      Begin
        MtSkip(20);
        MtGet32; MtGet32;
        NEnt := MtGet32; MtGet32;
        CdSize := MtGet32; MtGet32;
        CdOff := MtGet32;
      End;
    End;
  End
  Else
    Delta := EocdAt - (CdOff + CdSize);
  If Delta < 0 Then Delta := 0;
  MtInStart(MtArcH, CdOff + Delta, -1);
  While MtErr = 0 Do
  Begin
    CdPos := MtInTell;
    Sig := MtGet32;
    If Sig <> $02014B50 Then Break;
    Made := MtGet16; MtGet16;
    Flags := MtGet16; Meth := MtGet16; Tm := MtGet16; Dt := MtGet16;
    Crc := MtGet32; CSz := MtGet32; USz := MtGet32;
    NLen := MtGet16; XLen := MtGet16; MLen := MtGet16;
    MtGet16; MtGet16;
    EAttr := MtGet32; Off := MtGet32;
    Name := MtGetStr(NLen);
    UName := '';
    { champs supplementaires : ZIP64, nom Unicode }
    XP := 0;
    While XP + 4 <= XLen Do
    Begin
      Id := MtGet16; DSz := MtGet16;
      Inc(XP, 4);
      If Id = 1 Then
      Begin
        I := 0;
        If USz = -1 Then Begin USz := MtGet32; MtGet32; Inc(I, 8); End;
        If (CSz = -1) And (I + 8 <= DSz) Then Begin CSz := MtGet32; MtGet32; Inc(I, 8); End;
        If (Off = -1) And (I + 8 <= DSz) Then Begin Off := MtGet32; MtGet32; Inc(I, 8); End;
        MtSkip(DSz - I);
      End
      Else If (Id = $7075) And (DSz > 5) And (DSz - 5 <= 255) Then
      Begin
        { nom Unicode d'Info-ZIP : version, CRC-32 du nom, nom UTF-8 }
        MtGetB; MtGet32;
        UName := MtGetStr(DSz - 5);
      End
      Else MtSkip(DSz);
      Inc(XP, DSz);
    End;
    If XP < XLen Then MtSkip(XLen - XP);
    MtSkip(MLen);
    If MtInEnd Then Begin MtErr := AE_FORMAT; Break; End;
    If UName <> '' Then Name := UName;
    {$IFDEF OS2PC}
    { UTF-8 : drapeau 11, nom Unicode, ou archive faite sous Unix }
    If ((Flags And $800) <> 0) Or (UName <> '') Or (((Made Shr 8) And 255) = 3) Then
      Name := MtToCp850(Name);
    {$ENDIF}
    E := MtNewEnt(Name);
    If E = Nil Then Break;
    Host := (Made Shr 8) And 255;
    E^.IsDir := (Length(Name) > 0) And ((Name[Length(Name)] = '/') Or (Name[Length(Name)] = '\'));
    If (Host = 3) And ((EAttr Shr 16) <> 0) Then E^.Attr := MtUnixAttr((EAttr Shr 16) And $FFFF)
    Else E^.Attr := EAttr And $37;
    If (E^.Attr And $10) <> 0 Then E^.IsDir := True;
    If E^.IsDir Then E^.Attr := E^.Attr Or $10;
    E^.Size := USz; E^.&Packed := CSz;
    E^.DosTime := (Dt Shl 16) Or Tm;
    E^.Crc := Crc;
    E^.Crypted := (Flags And 1) <> 0;
    If E^.IsDir Then E^.Method := MtDirMethod Else E^.Method := MtZipMethName(Meth);
    E^.P1 := Off + Delta; E^.P2 := -1; E^.P3 := Meth; E^.P4 := Flags;
    MtXA^[ArcCount - 1] := CdPos;
    MtXB^[ArcCount - 1] := MtInTell - CdPos;
    MtXC^[ArcCount - 1] := -1;
    If (NEnt <> $FFFF) And (ArcCount >= NEnt) And (NEnt > 0) Then
      If MtInTell >= CdOff + Delta + CdSize Then Break;
  End;
End;

{ position des donnees ZIP et fin de l'enregistrement local }
Function MtZipLocal(I : LongInt) : Boolean;
Var E : PArcEnt; NLen, XLen, S : LongInt;
Begin
  MtZipLocal := False;
  E := ArcEnt[I];
  If E^.P1 < 0 Then Exit;
  If E^.P2 < 0 Then
  Begin
    MtInStart(MtArcH, E^.P1, 30);
    If MtGet32 <> $04034B50 Then Exit;
    MtSkip(22);
    NLen := MtGet16; XLen := MtGet16;
    E^.P2 := E^.P1 + 30 + NLen + XLen;
    MtXC^[I] := E^.P2 + E^.&Packed;
    If (E^.P4 And 8) <> 0 Then
    Begin
      MtInStart(MtArcH, MtXC^[I], 4);
      S := MtGet32;
      If S = $08074B50 Then Inc(MtXC^[I], 16) Else Inc(MtXC^[I], 12);
    End;
  End;
  MtZipLocal := True;
End;

{ ---------------------------------------------------------------------
  ARJ
  --------------------------------------------------------------------- }

{ lit un en-tete de base ARJ a Pos dans MtHdr ; Len = 0 : fin d'archive ;
  Next = debut des donnees }
Function MtArjHdr(Pos : LongInt; Var Len, Next : LongInt) : Boolean;
Var K, C, X : LongInt;
Begin
  MtArjHdr := False;
  MtInGoto(Pos);
  If (MtGetB <> $60) Or (MtGetB <> $EA) Then Exit;
  Len := MtGet16;
  If Len = 0 Then Begin Next := Pos + 4; MtArjHdr := True; Exit; End;
  If Len > 2600 Then Exit;
  For K := 0 To Len - 1 Do
  Begin
    C := MtGetB;
    If K < 1024 Then MtHdr[K] := C And 255;
  End;
  C := MtGet32;
  If Len <= 1024 Then
    If MtCrc32Buf(LongInt($FFFFFFFF), @MtHdr, Len) Xor LongInt($FFFFFFFF) <> C Then Exit;
  Repeat
    X := MtGet16;
    If X > 0 Then MtSkip(X + 4);
  Until (X = 0) Or MtInEnd;
  If MtInEnd Then Exit;
  Next := MtInTell;
  MtArjHdr := True;
End;

Function MtHdrStr(Off : LongInt; Var Next : LongInt) : String;
Var S : String;
Begin
  S := '';
  While (Off < 1024) And (MtHdr[Off] <> 0) Do
  Begin
    If Length(S) < 255 Then S := S + Chr(MtHdr[Off]);
    Inc(Off);
  End;
  Next := Off + 1;
  MtHdrStr := S;
End;

Procedure MtReadArj;
Var Pos, Len, Next, Sz, NO, M, Ty, Host : LongInt; Name : String; E : PArcEnt; Found : Boolean;
Begin
  Sz := FSize(MtArcH);
  Pos := 0; Found := False;
  While (Pos < Sz - 4) And (Pos < 131072) And Not Found Do
  Begin
    If MtArjHdr(Pos, Len, Next) Then
      If Len > 0 Then Found := True;
    If Not Found Then Inc(Pos);
  End;
  If Not Found Then Begin MtErr := AE_FORMAT; Exit; End;
  Name := MtHdrStr(MtHdr[0], NO);
  ArcComment := MtHdrStr(NO, NO);
  Pos := Next;
  While MtErr = 0 Do
  Begin
    If Not MtArjHdr(Pos, Len, Next) Then Begin MtErr := AE_FORMAT; Break; End;
    If Len = 0 Then Break;
    Ty := MtHdr[6];
    M := MtHdr[5];
    Host := MtHdr[3];
    Name := MtHdrStr(MtHdr[0], NO);
    If (Ty <> 4) And (Ty <> 2) Then
    Begin
      E := MtNewEnt(Name);
      If E = Nil Then Break;
      E^.DosTime := MtRd32(@MtHdr, 8);
      E^.&Packed := MtRd32(@MtHdr, 12);
      E^.Size := MtRd32(@MtHdr, 16);
      E^.Crc := MtRd32(@MtHdr, 20);
      If (Host = 0) Or (Host = 6) Or (Host = 10) Or (Host = 11) Then E^.Attr := MtRd16(@MtHdr, 26) And $37
      Else E^.Attr := MtUnixAttr(MtRd16(@MtHdr, 26));
      E^.IsDir := Ty = 3;
      If E^.IsDir Then E^.Attr := E^.Attr Or $10;
      E^.Crypted := (MtHdr[4] And 1) <> 0;
      E^.P1 := Pos; E^.P2 := Next;
      If M = 0 Then E^.P3 := MM_STORE Else E^.P3 := MM_ARJ1 + M - 1;
      E^.P4 := M;
      If E^.IsDir Then E^.Method := MtDirMethod
      Else If M = 0 Then E^.Method := 'Stock'#130
      Else E^.Method := 'ARJ ' + MtNum(M);
      MtXC^[ArcCount - 1] := Next + E^.&Packed;
    End;
    Pos := Next + MtRd32(@MtHdr, 12);
  End;
End;

{ ---------------------------------------------------------------------
  LZH (LHA, en-tetes de niveau 0, 1 et 2)
  --------------------------------------------------------------------- }

Function MtLzhMeth(Const M : String) : LongInt;
Begin
  If M = '-lh0-' Then MtLzhMeth := MM_STORE
  Else If M = '-lh1-' Then MtLzhMeth := MM_LH1
  Else If M = '-lh4-' Then MtLzhMeth := MM_LH4
  Else If M = '-lh5-' Then MtLzhMeth := MM_LH5
  Else If M = '-lh6-' Then MtLzhMeth := MM_LH6
  Else If M = '-lh7-' Then MtLzhMeth := MM_LH7
  Else If M = '-lzs-' Then MtLzhMeth := MM_LZS
  Else If M = '-lz5-' Then MtLzhMeth := MM_LZ5
  Else If M = '-lz4-' Then MtLzhMeth := MM_LZ4
  Else If M = '-lhd-' Then MtLzhMeth := MM_LHD
  Else MtLzhMeth := MM_UNKNOWN;
End;

{ en-tetes etendus (niveaux 1 et 2) : lus au fil de l'entree }
Procedure MtLzhExt(FirstSize : LongInt; Var Name, Dir : String; Var Attr, UTime, ExtTotal : LongInt; Level2 : Boolean);
Var Sz, Ty, K, C : LongInt; S : String;
Begin
  Sz := FirstSize;
  ExtTotal := 0;
  While (Sz > 0) And Not MtInEnd Do
  Begin
    Inc(ExtTotal, Sz);
    Ty := MtGetB;
    If (Ty = 1) Or (Ty = 2) Then
    Begin
      S := '';
      For K := 1 To Sz - 3 Do
      Begin
        C := MtGetB;
        If (C = $FF) Or (C = Ord('/')) Then C := Ord('\');
        If (C > 0) And (Length(S) < 255) Then S := S + Chr(C);
      End;
      If Ty = 1 Then Name := S Else Dir := S;
    End
    Else If (Ty = $40) And (Sz >= 5) Then
    Begin
      Attr := MtGet16;
      MtSkip(Sz - 5);
    End
    Else If (Ty = $54) And (Sz >= 7) Then
    Begin
      UTime := MtGet32;
      MtSkip(Sz - 7);
    End
    Else MtSkip(Sz - 3);
    Sz := MtGet16;
  End;
End;

Procedure MtReadLzh;
Var Pos, Sz, B0, Lev, HSize, CSz, USz, Tm, Attr, NLen, Crc, K, C, Ext, ExtTot, UTime, M, DPos, Sum : LongInt;
    Meth, Name, Dir : String; E : PArcEnt; Found : Boolean;
    H : Array[0..25] Of Byte;
Begin
  Sz := FSize(MtArcH);
  Pos := 0; Found := False;
  { programme auto-extractible : chercher le premier en-tete }
  While (Pos < Sz - 22) And (Pos < 131072) And Not Found Do
  Begin
    MtInGoto(Pos);
    For K := 0 To 21 Do H[K] := MtGetB And 255;
    If (H[2] = Ord('-')) And (H[3] = Ord('l')) And (H[6] = Ord('-')) And (H[20] <= 2) Then Found := True
    Else Inc(Pos);
  End;
  If Not Found Then Begin MtErr := AE_FORMAT; Exit; End;
  While MtErr = 0 Do
  Begin
    MtInGoto(Pos);
    B0 := MtGetB;
    If B0 <= 0 Then Break;
    H[0] := B0;
    For K := 1 To 21 Do H[K] := MtGetB And 255;
    If MtInEnd Then Break;
    Lev := H[20];
    Meth := '';
    For K := 2 To 6 Do Meth := Meth + Chr(H[K]);
    CSz := MtRd32(@H, 7); USz := MtRd32(@H, 11);
    Name := ''; Dir := ''; Attr := $20; UTime := 0; Crc := 0;
    If Lev <= 1 Then
    Begin
      HSize := B0 + 2;
      Tm := MtRd32(@H, 15);
      Attr := H[19];
      NLen := H[21];
      Sum := 0;
      For K := 2 To 21 Do Inc(Sum, H[K]);
      For K := 1 To NLen Do
      Begin
        C := MtGetB;
        Inc(Sum, C And 255);
        If C = $FF Then C := Ord('\');
        If Length(Name) < 255 Then Name := Name + Chr(C And 255);
      End;
      Crc := MtGet16;
      Inc(Sum, Crc And 255); Inc(Sum, Crc Shr 8);
      K := 24 + NLen;
      While K < HSize Do
      Begin
        C := MtGetB;
        Inc(Sum, C And 255);
        If K = HSize - 2 Then Ext := C And 255;
        If K = HSize - 1 Then Ext := Ext Or ((C And 255) Shl 8);
        Inc(K);
      End;
      If Lev = 0 Then
      Begin
        If (Sum And 255) <> H[1] Then Begin If ArcCount = 0 Then MtErr := AE_FORMAT; Break; End;
        DPos := Pos + HSize;
      End
      Else
      Begin
        MtLzhExt(Ext, Name, Dir, Attr, UTime, ExtTot, False);
        Dec(CSz, ExtTot);
        DPos := MtInTell;
      End;
    End
    Else If Lev = 2 Then
    Begin
      HSize := B0 Or (H[1] Shl 8);
      UTime := MtRd32(@H, 15);
      Tm := 0;
      Crc := H[21] Or ((MtGetB And 255) Shl 8);
      MtGetB;
      Ext := MtGet16;
      MtLzhExt(Ext, Name, Dir, Attr, UTime, ExtTot, True);
      DPos := Pos + HSize;
    End
    Else
    Begin
      MtErr := AE_FORMAT;
      Break;
    End;
    If MtInEnd Then Begin MtErr := AE_FORMAT; Break; End;
    If UTime <> 0 Then Tm := MtUnixToDos(UTime);
    If (Dir <> '') And (Dir[Length(Dir)] <> '\') Then Dir := Dir + '\';
    M := MtLzhMeth(Meth);
    E := MtNewEnt(Dir + Name);
    If E = Nil Then Break;
    E^.Size := USz; E^.&Packed := CSz; E^.DosTime := Tm;
    E^.Attr := Attr And $37; E^.Crc := Crc;
    E^.IsDir := M = MM_LHD;
    If E^.IsDir Then Begin E^.Attr := E^.Attr Or $10; E^.Method := MtDirMethod; End
    Else E^.Method := Copy(Meth, 2, 3);
    E^.P1 := Pos; E^.P2 := DPos; E^.P3 := M; E^.P4 := Lev;
    MtXC^[ArcCount - 1] := DPos + CSz;
    If E^.Name = '' Then Begin Dec(ArcCount); FreeMem(E, SizeOf(TArcEnt)); End;
    Pos := DPos + CSz;
    If Pos >= Sz Then Break;
  End;
End;

{ ---------------------------------------------------------------------
  ARC (SEA) et PAK de NoGate
  --------------------------------------------------------------------- }

Procedure MtReadArc;
Var Pos, Sz, M, CSz, USz, Dt, Tm, Crc, HL : LongInt; Name : String; E : PArcEnt;
Begin
  Sz := FSize(MtArcH);
  Pos := 0;
  While (MtErr = 0) And (Pos < Sz) Do
  Begin
    MtInGoto(Pos);
    If MtGetB <> $1A Then
    Begin
      If ArcCount = 0 Then MtErr := AE_FORMAT;
      Break;
    End;
    M := MtGetB;
    If M <= 0 Then Break;
    Name := MtGetStr(13);
    CSz := MtGet32; Dt := MtGet16; Tm := MtGet16; Crc := MtGet16;
    If M = 1 Then Begin USz := CSz; HL := 25; End Else Begin USz := MtGet32; HL := 29; End;
    If MtInEnd Or (CSz < 0) Then Begin MtErr := AE_FORMAT; Break; End;
    If M < 20 Then
    Begin
      E := MtNewEnt(Name);
      If E = Nil Then Break;
      E^.Size := USz; E^.&Packed := CSz; E^.DosTime := (Dt Shl 16) Or Tm; E^.Crc := Crc;
      E^.P1 := Pos; E^.P2 := Pos + HL; E^.P4 := M;
      Case M Of
        1, 2 : Begin E^.P3 := MM_STORE; E^.Method := 'Stock'#130; End;
        3 : Begin E^.P3 := MM_ARCPACK; E^.Method := 'Packed'; End;
        4 : Begin E^.P3 := MM_ARCSQ; E^.Method := 'Squeezed'; End;
        5 : Begin E^.P3 := MM_ARCCR5; E^.Method := 'Crunched5'; End;
        6 : Begin E^.P3 := MM_ARCCR6; E^.Method := 'Crunched6'; End;
        7 : Begin E^.P3 := MM_ARCCR7; E^.Method := 'Crunched7'; End;
        8 : Begin E^.P3 := MM_ARCCR8; E^.Method := 'Crunched'; End;
        9 : Begin E^.P3 := MM_ARCSQSH; E^.Method := 'Squashed'; End;
        10 : Begin E^.P3 := MM_UNKNOWN; E^.Method := 'Crushed'; End;
        11 : Begin E^.P3 := MM_UNKNOWN; E^.Method := 'Distilled'; End;
      Else
        E^.P3 := MM_UNKNOWN; E^.Method := 'M'#130'thode ' + MtNum(M);
      End;
      MtXC^[ArcCount - 1] := Pos + HL + CSz;
    End;
    Pos := Pos + HL + CSz;
  End;
End;

{ ---------------------------------------------------------------------
  ZOO
  --------------------------------------------------------------------- }

Procedure MtReadZoo;
Var Pos, Nxt, Off, Dt, Tm, Crc, USz, CSz, Ty, M, VLen, NLen, DLen, K, Del, Guard : LongInt;
    FName, LName, DName : String; E : PArcEnt;
Begin
  MtInStart(MtArcH, 20, -1);
  If MtGet32 <> LongInt($FDC4A7DC) Then Begin MtErr := AE_FORMAT; Exit; End;
  Pos := MtGet32;
  Guard := 0;
  While (MtErr = 0) And (Guard < 65536) Do
  Begin
    Inc(Guard);
    MtInGoto(Pos);
    If MtGet32 <> LongInt($FDC4A7DC) Then Begin MtErr := AE_FORMAT; Break; End;
    Ty := MtGetB; M := MtGetB;
    Nxt := MtGet32; Off := MtGet32;
    If Nxt = 0 Then Break;
    Dt := MtGet16; Tm := MtGet16; Crc := MtGet16;
    USz := MtGet32; CSz := MtGet32;
    MtGetB; MtGetB;
    Del := MtGetB; MtGetB;
    MtGet32; MtGet16;
    FName := MtGetStr(13);
    LName := ''; DName := '';
    If Ty = 2 Then
    Begin
      VLen := MtGet16;
      MtGetB; MtGet16;
      If VLen >= 2 Then
      Begin
        NLen := MtGetB; DLen := MtGetB;
        LName := MtGetStr(NLen);
        DName := MtGetStr(DLen);
      End;
    End;
    If MtInEnd Then Begin MtErr := AE_FORMAT; Break; End;
    If Del = 0 Then
    Begin
      If LName <> '' Then FName := LName;
      If DName <> '' Then FName := DName + '\' + FName;
      E := MtNewEnt(FName);
      If E = Nil Then Break;
      E^.Size := USz; E^.&Packed := CSz; E^.DosTime := (Dt Shl 16) Or Tm; E^.Crc := Crc;
      E^.P1 := Pos; E^.P2 := Off; E^.P4 := M;
      Case M Of
        0 : Begin E^.P3 := MM_STORE; E^.Method := 'Stock'#130; End;
        1 : Begin E^.P3 := MM_ZOOLZW; E^.Method := 'LZW'; End;
        2 : Begin E^.P3 := MM_ZOOLZH; E^.Method := 'LZH'; End;
      Else
        E^.P3 := MM_UNKNOWN; E^.Method := 'M'#130'thode ' + MtNum(M);
      End;
      MtXC^[ArcCount - 1] := Off + CSz;
    End;
    If Nxt <= Pos Then Break;
    Pos := Nxt;
  End;
End;

{ ---------------------------------------------------------------------
  Formats a un seul fichier : GZIP, BZIP2, COMPRESS, XZ
  --------------------------------------------------------------------- }

Function MtSingleName(Ext : String) : String;
Var B, U : String;
Begin
  B := MtBaseName(ArcFile);
  U := MtUp(MtExt(B));
  If (U = '.TGZ') Or (U = '.TBZ') Or (U = '.TBZ2') Or (U = '.TB2') Or (U = '.TAZ') Or (U = '.TXZ') Then
    MtSingleName := MtStripExt(B) + '.tar'
  Else If (U = Ext) Or (U = '.GZ') Or (U = '.BZ2') Or (U = '.Z') Or (U = '.XZ') Or (U = '.LZMA') Or (U = '.LZM') Or (U = '.BZ') Then
    MtSingleName := MtStripExt(B)
  Else
    MtSingleName := B + '.out';
End;

Procedure MtReadGz;
Var Fl, MTime, Sz, K : LongInt; Name : String; E : PArcEnt;
Begin
  Sz := FSize(MtArcH);
  MtInStart(MtArcH, 0, -1);
  If (MtGetB <> $1F) Or (MtGetB <> $8B) Then Begin MtErr := AE_FORMAT; Exit; End;
  If MtGetB <> 8 Then Begin MtErr := AE_METHOD; Exit; End;
  Fl := MtGetB;
  MTime := MtGet32;
  MtGetB; MtGetB;
  If (Fl And 4) <> 0 Then MtSkip(MtGet16);
  Name := '';
  If (Fl And 8) <> 0 Then Name := MtBaseName(MtGetZStr);
  If (Fl And 16) <> 0 Then ArcComment := MtGetZStr;
  If (Fl And 2) <> 0 Then MtGet16;
  If Name = '' Then Name := MtSingleName('.GZ');
  E := MtNewEnt(Name);
  If E = Nil Then Exit;
  E^.P2 := MtInTell;
  E^.&Packed := Sz - E^.P2 - 8;
  MtInStart(MtArcH, Sz - 8, 8);
  E^.Crc := MtGet32;
  E^.Size := MtGet32;
  If MTime <> 0 Then E^.DosTime := MtUnixToDos(MTime)
  Else FInfo(ArcFile, K, E^.DosTime, K);
  E^.P1 := 0; E^.P3 := MM_GZ; E^.Method := 'Deflate';
  MtXC^[0] := Sz;
End;

Procedure MtReadXz;
Var Sz, BSz, IPos, N, K, U, Tot, C : LongInt; E : PArcEnt; Lzma : Boolean;

  Function Vli : LongInt;
  Var R, Sh, B : LongInt;
  Begin
    R := 0; Sh := 0;
    Repeat
      B := MtGetB;
      If Sh < 28 Then R := R Or ((B And $7F) Shl Sh)
      Else If Sh = 28 Then R := R Or ((B And 7) Shl 28);
      Inc(Sh, 7);
    Until (B < $80) Or (Sh > 63);
    Vli := R;
  End;

Begin
  Sz := FSize(MtArcH);
  MtInStart(MtArcH, 0, -1);
  C := MtGetB;
  Lzma := C <> $FD;
  E := MtNewEnt(MtSingleName('.XZ'));
  If E = Nil Then Exit;
  FInfo(ArcFile, K, E^.DosTime, K);
  E^.P1 := 0; E^.&Packed := Sz;
  MtXC^[0] := Sz;
  If Lzma Then
  Begin
    MtGet32;
    E^.Size := MtGet32;
    If MtGet32 <> 0 Then E^.Size := -1;
    E^.P4 := 1;
    If E^.Size = -1 Then Begin E^.Size := 0; E^.P4 := 0; End;
    E^.P2 := 13; E^.P3 := MM_LZMAALONE; E^.Method := 'LZMA';
    Exit;
  End;
  E^.P2 := 12; E^.P3 := MM_XZ; E^.Method := 'LZMA2';
  { index : taille d'origine }
  MtInStart(MtArcH, Sz - 12, 12);
  MtGet32;
  BSz := MtGet32;
  If (BSz < 0) Or (BSz > Sz Div 4) Then Exit;
  IPos := Sz - 12 - (BSz + 1) * 4;
  If IPos < 12 Then Exit;
  MtInStart(MtArcH, IPos, -1);
  If MtGetB <> 0 Then Exit;
  N := Vli;
  Tot := 0;
  For K := 1 To N Do
  Begin
    Vli;
    U := Vli;
    If (U < 0) Or (Tot > $3FFFFFFF) Or (U > $3FFFFFFF) Then Break;
    Inc(Tot, U);
    If K > 100000 Then Break;
  End;
  E^.Size := Tot;
End;

{ compte les octets d'un flux sans taille connue (BZIP2, COMPRESS) }
Procedure MtCountSize(I : LongInt); Forward;

Procedure MtReadBz2Z(Fmt : LongInt);
Var Sz, K : LongInt; E : PArcEnt;
Begin
  Sz := FSize(MtArcH);
  If Fmt = AF_BZ2 Then E := MtNewEnt(MtSingleName('.BZ2')) Else E := MtNewEnt(MtSingleName('.Z'));
  If E = Nil Then Exit;
  FInfo(ArcFile, K, E^.DosTime, K);
  E^.P1 := 0; E^.&Packed := Sz;
  MtXC^[0] := Sz;
  If Fmt = AF_BZ2 Then
  Begin
    E^.P2 := 0; E^.P3 := MM_BZ2; E^.Method := 'BZip2';
  End
  Else
  Begin
    E^.P2 := 3; E^.P3 := MM_ZLZW; E^.Method := 'LZW';
  End;
  { taille : seulement pour les petits fichiers (decompression a blanc) }
  If Sz <= 1048576 Then MtCountSize(0);
End;

{ ---------------------------------------------------------------------
  TAR (ustar, GNU, v7)
  --------------------------------------------------------------------- }

Function MtOctal(P : PMtBytes; O, N : LongInt) : LongInt;
Var V, K, C : LongInt;
Begin
  If (P^[O] And $80) <> 0 Then
  Begin
    { codage base 256 : 4 derniers octets }
    MtOctal := ((P^[O + N - 4] And $7F) Shl 24) Or (P^[O + N - 3] Shl 16) Or (P^[O + N - 2] Shl 8) Or P^[O + N - 1];
    Exit;
  End;
  V := 0;
  For K := O To O + N - 1 Do
  Begin
    C := P^[K];
    If (C >= Ord('0')) And (C <= Ord('7')) Then
    Begin
      If V >= $10000000 Then Break;          { valeur absurde }
      V := V * 8 + C - Ord('0');
    End
    Else If (C = 0) Or ((C = 32) And (V > 0)) Then Break;
  End;
  MtOctal := V;
End;

Function MtTarOk(P : PMtBytes) : Boolean;
Var K, S, C : LongInt;
Begin
  S := 0;
  For K := 0 To 511 Do
    If (K >= 148) And (K < 156) Then Inc(S, 32) Else Inc(S, P^[K]);
  C := MtOctal(P, 148, 8);
  MtTarOk := (S = C) And (S > 256);
End;

Function MtCStr(P : PMtBytes; O, N : LongInt) : String;
Var S : String; K : LongInt;
Begin
  S := '';
  For K := O To O + N - 1 Do
  Begin
    If P^[K] = 0 Then Break;
    If Length(S) < 255 Then S := S + Chr(P^[K]);
  End;
  MtCStr := S;
End;

Procedure MtReadTar;
Var Pos, Sz, RecStart, Size, Next, K, L, C, V : LongInt; Ty : Char;
    Name, LongName, Pref, Rec : String; E : PArcEnt; Zero : Boolean;
Begin
  Sz := FSize(MtArcH);
  Pos := 0; LongName := ''; RecStart := -1;
  While MtErr = 0 Do
  Begin
    If Pos + 512 > Sz Then Break;
    MtInGoto(Pos);
    If MtInRead(@MtHdr, 512) < 512 Then Break;
    Zero := True;
    For K := 0 To 511 Do If MtHdr[K] <> 0 Then Begin Zero := False; Break; End;
    If Zero Then Break;
    If Not MtTarOk(@MtHdr) Then
    Begin
      If ArcCount = 0 Then MtErr := AE_FORMAT;
      Break;
    End;
    If RecStart < 0 Then RecStart := Pos;
    Size := MtOctal(@MtHdr, 124, 12);
    Ty := Chr(MtHdr[156]);
    Next := Pos + 512 + ((Size + 511) And Not 511);
    Name := MtCStr(@MtHdr, 0, 100);
    If (MtHdr[257] = Ord('u')) And (MtHdr[258] = Ord('s')) And (MtHdr[259] = Ord('t')) Then
    Begin
      Pref := MtCStr(@MtHdr, 345, 155);
      If (Pref <> '') And (MtHdr[262] <> Ord(' ')) Then Name := Pref + '/' + Name;
    End;
    If (Ty = 'L') Or (Ty = 'x') Then
    Begin
      { nom long (GNU) ou en-tete etendu (pax) }
      MtInGoto(Pos + 512);
      If Ty = 'L' Then LongName := MtGetStr(Size)
      Else
      Begin
        { en-tete pax : enregistrements "longueur cle=valeur" + LF }
        L := Size;
        If L > 1024 Then L := 1024;
        L := MtInRead(@MtHdr, L);
        K := 0;
        While K < L Do
        Begin
          V := 0; C := K;
          While (C < L) And (MtHdr[C] >= 48) And (MtHdr[C] <= 57) Do
          Begin
            V := V * 10 + MtHdr[C] - 48; Inc(C);
          End;
          If (V <= 0) Or (C >= L) Then Break;
          Rec := '';
          Inc(C);
          While (C < K + V - 1) And (C < L) Do
          Begin
            If Length(Rec) < 255 Then Rec := Rec + Chr(MtHdr[C]);
            Inc(C);
          End;
          If Copy(Rec, 1, 5) = 'path=' Then LongName := Copy(Rec, 6, 255);
          Inc(K, V);
        End;
      End;
      Pos := Next;
      Continue;
    End;
    If (Ty = 'K') Or (Ty = 'g') Then Begin Pos := Next; Continue; End;
    If LongName <> '' Then Name := LongName;
    LongName := '';
    If (Ty = '0') Or (Ty = #0) Or (Ty = '7') Or (Ty = '5') Or (Ty = '1') Or (Ty = '2') Then
    Begin
      {$IFDEF OS2PC}
      Name := MtToCp850(Name);
      {$ENDIF}
      E := MtNewEnt(Name);
      If E = Nil Then Break;
      E^.DosTime := MtUnixToDos(MtOctal(@MtHdr, 136, 12));
      E^.Attr := MtUnixAttr(MtOctal(@MtHdr, 100, 8) And $FFF);
      E^.IsDir := (Ty = '5') Or ((Ty = #0) And (Name <> '') And (Name[Length(Name)] = '/'));
      E^.P1 := RecStart; E^.P2 := Pos + 512; E^.P3 := MM_STORE;
      If E^.IsDir Then
      Begin
        E^.Attr := $10; E^.Method := MtDirMethod; Size := 0;
      End
      Else If (Ty = '1') Or (Ty = '2') Then
      Begin
        E^.P3 := MM_LINK; E^.Method := 'Lien'; Size := 0;
      End
      Else E^.Method := 'Stock'#130;
      E^.Size := Size; E^.&Packed := Size;
      MtXC^[ArcCount - 1] := Next;
    End;
    RecStart := -1;
    Pos := Next;
  End;
End;

{ ---------------------------------------------------------------------
  CPIO (newc, crc, odc)
  --------------------------------------------------------------------- }

Function MtHexN(Const S : String) : LongInt;
Var V, K, C : LongInt;
Begin
  V := 0;
  For K := 1 To Length(S) Do
  Begin
    C := Ord(UpCase(S[K]));
    If (C >= 48) And (C <= 57) Then V := V * 16 + C - 48
    Else If (C >= 65) And (C <= 70) Then V := V * 16 + C - 55;
  End;
  MtHexN := V;
End;

Function MtOctN(Const S : String) : LongInt;
Var V, K : LongInt;
Begin
  V := 0;
  For K := 1 To Length(S) Do
    If (S[K] >= '0') And (S[K] <= '7') Then V := V * 8 + Ord(S[K]) - 48;
  MtOctN := V;
End;

Procedure MtReadCpio;
Var Pos, Sz, Mode, MTime, NSz, FSz, DPos, Next, K : LongInt; Mag, Name : String; E : PArcEnt;
    F : Array[0..12] Of LongInt; Newc : Boolean;
Begin
  Sz := FSize(MtArcH);
  Pos := 0;
  While (MtErr = 0) And (Pos + 76 <= Sz) Do
  Begin
    MtInGoto(Pos);
    Mag := MtGetStr(6);
    Newc := (Mag = '070701') Or (Mag = '070702');
    If Newc Then
    Begin
      For K := 0 To 12 Do F[K] := MtHexN(MtGetStr(8));
      Mode := F[1]; MTime := F[5]; FSz := F[6]; NSz := F[11];
      Name := MtGetStr(NSz);
      DPos := (Pos + 110 + NSz + 3) And Not 3;
      Next := (DPos + FSz + 3) And Not 3;
    End
    Else If Mag = '070707' Then
    Begin
      MtGetStr(12);
      Mode := MtOctN(MtGetStr(6));
      MtGetStr(24);
      MTime := MtOctN(MtGetStr(11));
      NSz := MtOctN(MtGetStr(6));
      FSz := MtOctN(MtGetStr(11));
      Name := MtGetStr(NSz);
      DPos := Pos + 76 + NSz;
      Next := DPos + FSz;
    End
    Else
    Begin
      If ArcCount = 0 Then MtErr := AE_FORMAT;
      Break;
    End;
    If Name = 'TRAILER!!!' Then Break;
    If (Name <> '.') And (((Mode And $F000) = $4000) Or ((Mode And $F000) = $8000) Or ((Mode And $F000) = $A000)) Then
    Begin
      {$IFDEF OS2PC}
      Name := MtToCp850(Name);
      {$ENDIF}
      E := MtNewEnt(Name);
      If E = Nil Then Break;
      E^.DosTime := MtUnixToDos(MTime);
      E^.Attr := MtUnixAttr(Mode);
      E^.P1 := Pos; E^.P2 := DPos; E^.P3 := MM_STORE; E^.Method := 'Stock'#130;
      E^.Size := FSz; E^.&Packed := FSz;
      If (Mode And $F000) = $4000 Then
      Begin
        E^.IsDir := True; E^.Method := MtDirMethod; E^.Size := 0; E^.&Packed := 0;
      End
      Else If (Mode And $F000) = $A000 Then
      Begin
        E^.P3 := MM_LINK; E^.Method := 'Lien';
      End;
      MtXC^[ArcCount - 1] := Next;
      If E^.Name = '' Then Begin Dec(ArcCount); FreeMem(E, SizeOf(TArcEnt)); End;
    End;
    If Next <= Pos Then Break;
    Pos := Next;
  End;
End;

{ ---------------------------------------------------------------------
  PAK (UPAK d'OS2-Zero : TOOLS/MKPAK.PAS, UNPACK.PAS)
  Version 1 : entrees 'D' (dossier), 'F' (fichier stocke), 'E' (fin).
  Version 2 (MKPAK /Z, ex. CARTOGRA.PAK du CD d'installation) : de plus
  'Z' longueur nom, taille d'origine(4), taille compressee(4), flux zlib
  (en-tete de 2 octets, deflate, Adler-32) : lu par MtInflate, comme une
  entree Deflate d'un ZIP.
  --------------------------------------------------------------------- }

Procedure MtReadPak;
Var Pos, C, L, Sz, T, K, CSz, DPos : LongInt; Name : String; E : PArcEnt;
Begin
  MtInStart(MtArcH, 0, -1);
  If MtGetStr(4) <> 'UPAK' Then Begin MtErr := AE_FORMAT; Exit; End;
  MtGetB;
  FInfo(ArcFile, K, T, K);
  While MtErr = 0 Do
  Begin
    Pos := MtInTell;
    C := MtGetB;
    If (C = Ord('E')) Or (C < 0) Then Break;
    If (C <> Ord('D')) And (C <> Ord('F')) And (C <> Ord('Z')) Then Begin MtErr := AE_FORMAT; Break; End;
    L := MtGetB;
    Name := MtGetStr(L);
    Sz := 0; CSz := 0;
    If C = Ord('F') Then
    Begin
      Sz := MtGet32;
      CSz := Sz;
    End
    Else If C = Ord('Z') Then
    Begin
      Sz := MtGet32;
      CSz := MtGet32;
      If CSz < 6 Then Begin MtErr := AE_FORMAT; Break; End;
    End;
    If MtInEnd Then Begin MtErr := AE_FORMAT; Break; End;
    E := MtNewEnt(Name);
    If E = Nil Then Break;
    DPos := MtInTell;
    E^.DosTime := T;
    E^.P1 := Pos; E^.P2 := DPos; E^.P3 := MM_STORE;
    If C = Ord('D') Then
    Begin
      E^.IsDir := True; E^.Attr := $10; E^.Method := MtDirMethod;
    End
    Else If C = Ord('Z') Then
    Begin
      { le flux deflate commence apres l'en-tete zlib (2 octets) }
      E^.Size := Sz; E^.&Packed := CSz; E^.Method := 'Deflate';
      E^.P2 := DPos + 2; E^.P3 := MM_DEFLATE;
    End
    Else
    Begin
      E^.Size := Sz; E^.&Packed := Sz; E^.Method := 'Stock'#130;
    End;
    MtXC^[ArcCount - 1] := DPos + CSz;
    If C <> Ord('D') Then MtInGoto(DPos + CSz);
  End;
End;

{ ---------------------------------------------------------------------
  Decompression d'une entree
  --------------------------------------------------------------------- }

{ recopie N octets de l'entree vers la sortie }
Procedure MtCopyOut(N : LongInt);
Var K : LongInt;
Begin
  While (N > 0) And (MtErr = 0) Do
  Begin
    If MtInPos >= MtInLen Then
      If Not MtInFill Then
      Begin
        MtErr := AE_FORMAT;
        Exit;
      End;
    K := MtInLen - MtInPos;
    If K > N Then K := N;
    MtPutBlk(PMtBytes(@MtInBuf^[MtInPos]), K);
    Inc(MtInPos, K);
    Dec(N, K);
  End;
End;

{ GZIP : tous les membres, CRC-32 et taille verifies pour chacun }
Procedure MtGunzip;
Var Fl, N0, Crc, ISz, B : LongInt; First : Boolean;
Begin
  MtInStart(MtArcH, 0, -1);
  First := True;
  While MtErr = 0 Do
  Begin
    B := MtGetB;
    If B < 0 Then Break;
    If (B <> $1F) Or (MtGetB <> $8B) Then
    Begin
      If First Then MtErr := AE_FORMAT;
      Break;
    End;
    If MtGetB <> 8 Then Begin MtErr := AE_METHOD; Break; End;
    Fl := MtGetB;
    MtSkip(6);
    If (Fl And 4) <> 0 Then MtSkip(MtGet16);
    If (Fl And 8) <> 0 Then MtGetZStr;
    If (Fl And 16) <> 0 Then MtGetZStr;
    If (Fl And 2) <> 0 Then MtGet16;
    MtOutFlush;
    MtOutResetCrc;
    N0 := MtOutN;
    MtBB := 0; MtBC := 0; MtBOver := 0;
    MtInflate(False, -1);
    If MtErr <> 0 Then Break;
    MtInSync;
    Crc := MtGet32; ISz := MtGet32;
    If MtInEnd Then Begin MtErr := AE_FORMAT; Break; End;
    If MtOutCrcVal <> Crc Then Begin MtErr := AE_CRC; Break; End;
    If (MtOutN - N0) <> ISz Then Begin MtErr := AE_CRC; Break; End;
    First := False;
  End;
End;

Function MtXzDict(B : LongInt) : LongInt;
Begin
  If B >= 40 Then MtXzDict := $4000000
  Else MtXzDict := (2 Or (B And 1)) Shl (B Div 2 + 11);
End;

{ XZ : blocs LZMA2, controle CRC-32 ou CRC-64 de chaque bloc }
Procedure MtUnXz;
Var K, Chk, CKind, CSz, B, HSize, Fl, P, NF, Id, PSz, Dict, DStart, V, W, USz : LongInt;

  Function HVli : LongInt;
  Var R, Sh, C : LongInt;
  Begin
    R := 0; Sh := 0;
    Repeat
      C := MtHdr[P]; Inc(P);
      If Sh < 28 Then R := R Or ((C And $7F) Shl Sh)
      Else If Sh = 28 Then R := R Or ((C And 7) Shl 28);
      Inc(Sh, 7);
    Until (C < $80) Or (P >= HSize);
    HVli := R;
  End;

Begin
  MtInStart(MtArcH, 0, -1);
  If (MtGetB <> $FD) Or (MtGetStr(5) <> '7zXZ') Then Begin MtErr := AE_FORMAT; Exit; End;
  MtGetB;
  Chk := MtGetB And 15;
  MtGet32;
  CKind := 0;
  If Chk = 1 Then CKind := 1 Else If Chk = 4 Then CKind := 3;
  If Chk = 0 Then CSz := 0 Else CSz := 4 Shl ((Chk - 1) Div 3);
  MtOutStart(MtOutH, CKind);
  While MtErr = 0 Do
  Begin
    B := MtGetB;
    If B = 0 Then Break;
    If B < 0 Then Begin MtErr := AE_FORMAT; Break; End;
    HSize := (B + 1) * 4 - 1;
    If MtInRead(@MtHdr, HSize) <> HSize Then Begin MtErr := AE_FORMAT; Break; End;
    Fl := MtHdr[0];
    P := 1;
    USz := -1;
    If (Fl And $40) <> 0 Then HVli;
    If (Fl And $80) <> 0 Then USz := HVli;
    NF := (Fl And 3) + 1;
    Id := HVli; PSz := HVli;
    If (NF <> 1) Or (Id <> $21) Or (PSz <> 1) Then Begin MtErr := AE_METHOD; Break; End;
    Dict := MtXzDict(MtHdr[P]);
    { un dictionnaire plus grand que les donnees est inutile (xz -9 : 64 Mo) }
    If (USz > 0) And (Dict > USz) Then Dict := USz;
    If (ArcCount > 0) And (ArcEnt[0]^.Size > 0) And (Dict > ArcEnt[0]^.Size) Then Dict := ArcEnt[0]^.Size;
    MtOutFlush;
    MtOutResetCrc;
    DStart := MtInTell;
    MtLzma2Dec(Dict);
    If MtErr <> 0 Then Break;
    K := (MtInTell - DStart) And 3;
    If K <> 0 Then MtSkip(4 - K);
    V := MtOutCrcVal;
    W := MtOutCHi Xor LongInt($FFFFFFFF);
    If CKind = 1 Then
    Begin
      If MtGet32 <> V Then MtErr := AE_CRC;
    End
    Else If CKind = 3 Then
    Begin
      If MtGet32 <> V Then MtErr := AE_CRC;
      If MtGet32 <> W Then MtErr := AE_CRC;
    End
    Else MtSkip(CSz);
  End;
  MtLzFreeAll;
End;

{ LZMA (ZIP methode 14 et .lzma) : proprietes deja lues }
Procedure MtUnLzma(Props, Dict, Size : LongInt);
Begin
  If Not MtLzProps(Props) Then Begin MtErr := AE_FORMAT; Exit; End;
  If (Size > 0) And (Dict > Size) Then Dict := Size;
  If Dict > $4000000 Then Dict := $4000000;
  If Not MtLzDictAlloc(Dict) Then Begin MtErr := AE_MEM; MtLzFreeAll; Exit; End;
  MtLzReset;
  MtRcInit;
  MtLzDecode(Size);
  MtLzFreeAll;
End;

{ decompresse l'entree I vers OutH (-1 : essai seulement) }
Function MtExtractEnt(I, OutH : LongInt) : LongInt;
Var E : PArcEnt; Kind, M, K, B, Props, Dict, Chk, Lim : LongInt; NoCheck : Boolean;
Begin
  MtErr := 0;
  E := ArcEnt[I];
  ArcProgName := E^.Name;
  MtExtractEnt := 0;
  If E^.IsDir Or (E^.P1 < 0) Then Exit;
  M := E^.P3;
  Kind := 0;
  Case ArcFormat Of
    AF_ZIP, AF_ARJ, AF_GZ : Kind := 1;
    AF_LZH, AF_ARC, AF_ZOO : Kind := 2;
  End;
  NoCheck := (M = MM_GZ) Or (M = MM_BZ2) Or (M = MM_ZLZW) Or (M = MM_XZ) Or (M = MM_LZMAALONE) Or (Kind = 0);
  MtOutStart(OutH, Kind);
  MtRleOn := False;
  If ArcFormat = AF_ZIP Then
    If Not MtZipLocal(I) Then
    Begin
      MtErr := AE_FORMAT;
      MtExtractEnt := MtErr;
      Exit;
    End;
  Lim := E^.&Packed;
  If NoCheck Then Lim := -1;
  If M = MM_ZLZW Then MtInStart(MtArcH, E^.P2 - 1, -1)
  Else If (M = MM_GZ) Or (M = MM_XZ) Or (M = MM_BZ2) Or (M = MM_LZMAALONE) Then MtInStart(MtArcH, 0, -1)
  Else MtInStart(MtArcH, E^.P2, Lim);
  If E^.Crypted Then
  Begin
    If (ArcFormat <> AF_ZIP) Or (ArcPassword = '') Then MtErr := AE_PASSWORD
    Else If (M = 99) Or ((E^.P4 And $40) <> 0) Then MtErr := AE_METHOD
    Else
    Begin
      MtKeyInit(ArcPassword);
      For K := 1 To 12 Do B := MtDecrypt(MtGetB And 255);
      If (E^.P4 And 8) <> 0 Then Chk := (E^.DosTime Shr 8) And 255
      Else Chk := (E^.Crc Shr 24) And 255;
      If B <> Chk Then MtErr := AE_PASSWORD
      Else
      Begin
        For K := MtInPos To MtInLen - 1 Do MtInBuf^[K] := MtDecrypt(MtInBuf^[K]);
        MtInCrypt := True;
      End;
    End;
  End;
  If MtErr = 0 Then
    Case M Of
      MM_STORE, MM_LZ4 : MtCopyOut(E^.Size);
      MM_SHRINK : MtUnShrink(E^.Size);
      2, 3, 4, 5 : MtUnReduce(M - 1, E^.Size);
      MM_IMPLODE : MtExplode(E^.P4, E^.Size);
      MM_DEFLATE : MtInflate(False, -1);
      MM_DEFLATE64 : MtInflate(True, -1);
      MM_BZIP2 : MtBunzip(E^.Size);
      MM_LZMA :
        Begin
          MtGet16;
          K := MtGet16;
          Props := MtGetB; Dict := MtGet32;
          MtSkip(K - 5);
          If (E^.P4 And 2) <> 0 Then MtUnLzma(Props, Dict, E^.Size)
          Else MtUnLzma(Props, Dict, E^.Size);
        End;
      MM_LH1 : MtLh1Decode(E^.Size);
      MM_LH4, MM_LH5, MM_ZOOLZH : MtArDecode(14, 4, E^.Size);
      MM_LH6 : MtArDecode(16, 5, E^.Size);
      MM_LH7 : MtArDecode(17, 5, E^.Size);
      MM_LZS : MtLArcDecode(False, E^.Size);
      MM_LZ5 : MtLArcDecode(True, E^.Size);
      MM_ARJ1, MM_ARJ2, MM_ARJ3 : MtArDecode(17, 5, E^.Size);
      MM_ARJ4 : MtArj4Decode(E^.Size);
      MM_ARCPACK : MtUnRle(E^.&Packed);
      MM_ARCSQ : Begin MtRleOn := True; MtRleReset; MtUnSqueeze(E^.Size); End;
      MM_ARCCR5 : MtOldCrunch(E^.&Packed, False);
      MM_ARCCR6 : Begin MtRleOn := True; MtRleReset; MtOldCrunch(E^.&Packed, False); End;
      MM_ARCCR7 : Begin MtRleOn := True; MtRleReset; MtOldCrunch(E^.&Packed, True); End;
      MM_ARCCR8 :
        Begin
          MtRleOn := True; MtRleReset;
          B := MtGetB;
          If (B < 9) Or (B > 16) Then MtErr := AE_FORMAT
          Else MtLzwDecode(B, E^.&Packed - 1, True);
        End;
      MM_ARCSQSH : MtLzwDecode(13, E^.&Packed, True);
      MM_ZOOLZW : MtZooLzwDecode(E^.Size);
      MM_GZ : MtGunzip;
      MM_BZ2 : MtBunzip(-1);
      MM_ZLZW :
        Begin
          B := MtGetB;
          MtLzwDecode(B And $1F, E^.&Packed - 3, (B And $80) <> 0);
        End;
      MM_XZ : MtUnXz;
      MM_LZMAALONE :
        Begin
          Props := MtGetB; Dict := MtGet32;
          MtGet32; MtGet32;
          If E^.P4 = 1 Then MtUnLzma(Props, Dict, E^.Size) Else MtUnLzma(Props, Dict, -1);
        End;
    Else
      MtErr := AE_METHOD;
    End;
  MtOutFlush;
  MtRleOn := False;
  If (MtErr = 0) And Not NoCheck Then
  Begin
    If MtOutN <> E^.Size Then MtErr := AE_CRC
    Else If Kind = 1 Then
    Begin
      If MtOutCrcVal <> E^.Crc Then MtErr := AE_CRC;
    End
    Else If Kind = 2 Then
      If MtOutCrcVal <> (E^.Crc And $FFFF) Then MtErr := AE_CRC;
  End;
  If (MtErr = 0) And (ArcFormat = AF_ZIP) And (M = MM_STORE) And (E^.Size = 0) Then MtErr := 0;
  { PAK version 2 (entree 'Z') : la taille d'origine est verifiee }
  If (MtErr = 0) And (ArcFormat = AF_PAK) And (M = MM_DEFLATE) And (MtOutN <> E^.Size) Then MtErr := AE_CRC;
  Inc(ArcProgFiles);
  MtExtractEnt := MtErr;
End;

Procedure MtCountSize(I : LongInt);
Var D : LongInt;
Begin
  D := ArcProgDone;
  If MtExtractEnt(I, -1) = 0 Then ArcEnt[I]^.Size := MtOutN;
  MtErr := 0;
  ArcProgDone := D;
  ArcProgFiles := 0;
End;

{ ---------------------------------------------------------------------
  Detection et noms des formats
  --------------------------------------------------------------------- }

Function MtEndsWith(Const S, T : String) : Boolean;
Begin
  MtEndsWith := (Length(S) >= Length(T)) And (MtUp(Copy(S, Length(S) - Length(T) + 1, 255)) = T);
End;

Function ArcDetect(Const FileName : String) : LongInt;
Var H, N, K : LongInt; B : Array[0..511] Of Byte; X : String;
Begin
  MtInit;
  ArcDetect := AF_NONE;
  H := FOpenRead(FileName);
  If H < 0 Then Exit;
  For K := 0 To 511 Do B[K] := 0;
  N := FRead(H, @B, 512);
  FClose(H);
  If N < 2 Then Exit;
  X := MtExt(FileName);
  If (B[0] = $50) And (B[1] = $4B) And (((B[2] = 3) And (B[3] = 4)) Or ((B[2] = 5) And (B[3] = 6)) Or
     ((B[2] = 7) And (B[3] = 8))) Then ArcDetect := AF_ZIP
  Else If (B[0] = $60) And (B[1] = $EA) Then ArcDetect := AF_ARJ
  Else If (N >= 22) And (B[2] = Ord('-')) And (B[3] = Ord('l')) And (B[6] = Ord('-')) Then ArcDetect := AF_LZH
  Else If (N >= 24) And (B[0] = Ord('Z')) And (B[1] = Ord('O')) And (B[2] = Ord('O')) And
     (B[20] = $DC) And (B[21] = $A7) And (B[22] = $C4) And (B[23] = $FD) Then ArcDetect := AF_ZOO
  Else If (B[0] = $1F) And (B[1] = $8B) Then
  Begin
    If (X = '.TGZ') Or (X = '.TAZ') Or MtEndsWith(FileName, '.TAR.GZ') Then ArcDetect := AF_TGZ
    Else ArcDetect := AF_GZ;
  End
  Else If (B[0] = Ord('B')) And (B[1] = Ord('Z')) And (B[2] = Ord('h')) Then
  Begin
    If (X = '.TBZ') Or (X = '.TBZ2') Or (X = '.TB2') Or MtEndsWith(FileName, '.TAR.BZ2') Then ArcDetect := AF_TBZ
    Else ArcDetect := AF_BZ2;
  End
  Else If (B[0] = $1F) And (B[1] = $9D) Then ArcDetect := AF_Z
  Else If (B[0] = $FD) And (B[1] = Ord('7')) And (B[2] = Ord('z')) And (B[3] = Ord('X')) And (B[4] = Ord('Z')) Then
    ArcDetect := AF_XZ
  Else If ((X = '.LZMA') Or (X = '.LZM')) And (B[0] < 225) Then ArcDetect := AF_XZ
  Else If (B[0] = Ord('U')) And (B[1] = Ord('P')) And (B[2] = Ord('A')) And (B[3] = Ord('K')) Then ArcDetect := AF_PAK
  Else If (B[0] = Ord('0')) And (B[1] = Ord('7')) And (B[2] = Ord('0')) And (B[3] = Ord('7')) And (B[4] = Ord('0')) Then
    ArcDetect := AF_CPIO
  Else If (N >= 512) And MtTarOk(@B) Then ArcDetect := AF_TAR
  Else If (B[0] = $1A) And (((B[1] >= 1) And (B[1] <= 11)) Or ((B[1] >= 20) And (B[1] <= 30))) And
     (B[2] >= 32) And (B[2] < 127) Then ArcDetect := AF_ARC;
End;

Function ArcFormatName(F : LongInt) : String;
Begin
  Case F Of
    AF_ZIP : ArcFormatName := 'ZIP';
    AF_ARJ : ArcFormatName := 'ARJ';
    AF_LZH : ArcFormatName := 'LZH';
    AF_ARC : ArcFormatName := 'ARC';
    AF_ZOO : ArcFormatName := 'ZOO';
    AF_GZ : ArcFormatName := 'GZIP';
    AF_TAR : ArcFormatName := 'TAR';
    AF_TGZ : ArcFormatName := 'TAR.GZ';
    AF_BZ2 : ArcFormatName := 'BZIP2';
    AF_Z : ArcFormatName := 'COMPRESS (.Z)';
    AF_XZ : ArcFormatName := 'XZ';
    AF_PAK : ArcFormatName := 'PAK';
    AF_TBZ : ArcFormatName := 'TAR.BZ2';
    AF_CPIO : ArcFormatName := 'CPIO';
  Else
    ArcFormatName := '';
  End;
End;

Function ArcFormatExt(F : LongInt) : String;
Begin
  Case F Of
    AF_ZIP : ArcFormatExt := '.ZIP';
    AF_ARJ : ArcFormatExt := '.ARJ';
    AF_LZH : ArcFormatExt := '.LZH';
    AF_ARC : ArcFormatExt := '.ARC';
    AF_ZOO : ArcFormatExt := '.ZOO';
    AF_GZ : ArcFormatExt := '.GZ';
    AF_TAR : ArcFormatExt := '.TAR';
    AF_TGZ : ArcFormatExt := '.TGZ';
    AF_BZ2 : ArcFormatExt := '.BZ2';
    AF_Z : ArcFormatExt := '.Z';
    AF_XZ : ArcFormatExt := '.XZ';
    AF_PAK : ArcFormatExt := '.PAK';
    AF_TBZ : ArcFormatExt := '.TBZ';
    AF_CPIO : ArcFormatExt := '.CPI';
  Else
    ArcFormatExt := '';
  End;
End;

Function ArcCanWrite(F : LongInt) : Boolean;
Begin
  ArcCanWrite := (F >= AF_ZIP) And (F <= AF_LAST) And (F <> AF_CPIO);
End;

Function ArcIsSingle(F : LongInt) : Boolean;
Begin
  ArcIsSingle := (F = AF_GZ) Or (F = AF_BZ2) Or (F = AF_Z) Or (F = AF_XZ);
End;

Function ArcErrText(Code : LongInt) : String;
Begin
  Case Code Of
    AE_OK : ArcErrText := 'Op'#130'ration r'#130'ussie';
    AE_OPEN : ArcErrText := 'Impossible d''ouvrir le fichier';
    AE_FORMAT : ArcErrText := 'Archive endommag'#130'e ou format inconnu';
    AE_METHOD : ArcErrText := 'M'#130'thode de compression non prise en charge';
    AE_CRC : ArcErrText := 'Erreur de CRC : donn'#130'es endommag'#130'es';
    AE_WRITE : ArcErrText := 'Erreur d'''#130'criture (disque plein ou prot'#130'g'#130')';
    AE_CANCEL : ArcErrText := 'Op'#130'ration annul'#130'e';
    AE_READONLY : ArcErrText := 'Ce format est en lecture seule';
    AE_MEM : ArcErrText := 'M'#130'moire insuffisante';
    AE_PASSWORD : ArcErrText := 'Mot de passe absent ou incorrect';
    AE_SINGLE : ArcErrText := 'Ce format ne contient qu''un seul fichier';
    AE_EXISTS : ArcErrText := 'Le fichier existe d'#130'j'#133;
    AE_NOTFOUND : ArcErrText := 'Fichier introuvable';
  Else
    ArcErrText := 'Erreur ' + MtNum(Code);
  End;
End;

{ ---------------------------------------------------------------------
  Ouverture et fermeture
  --------------------------------------------------------------------- }

Procedure ArcClose;
Begin
  MtInit;
  If MtArcH >= 0 Then FClose(MtArcH);
  MtArcH := -1;
  If MtTmpFile <> '' Then FDelete(MtTmpFile);
  MtTmpFile := '';
  MtClearEnts;
  ArcFile := ''; ArcFormat := AF_NONE; ArcComment := '';
End;

{ un .gz / .bz2 qui contient une archive TAR ? }
Function MtPeekTar(F : LongInt) : Boolean;
Var Pk : Array[0..1023] Of Byte; Fl : LongInt;
Begin
  MtPeekTar := False;
  MtOutStart(-2, 0);
  MtOutMem := @Pk; MtOutMemMax := 1024;
  MtInStart(MtArcH, 0, -1);
  If F = AF_GZ Then
  Begin
    MtSkip(3);
    Fl := MtGetB;
    MtSkip(6);
    If (Fl And 4) <> 0 Then MtSkip(MtGet16);
    If (Fl And 8) <> 0 Then MtGetZStr;
    If (Fl And 16) <> 0 Then MtGetZStr;
    If (Fl And 2) <> 0 Then MtGet16;
    MtInflate(False, 600);
  End
  Else MtBunzip(600);
  MtOutFlush;
  MtPeekTar := (MtOutMemN >= 512) And MtTarOk(@Pk);
  MtErr := 0;
End;

{ TAR.GZ / TAR.BZ2 : decompresse le TAR dans un fichier temporaire }
Procedure MtUnpackTar(F : LongInt);
Var H : LongInt;
Begin
  MtTmpFile := MtTempName(MtTempDir, '.TAR');
  H := FCreate(MtTmpFile);
  If H < 0 Then Begin MtErr := AE_WRITE; MtTmpFile := ''; Exit; End;
  ArcProgName := MtBaseName(ArcFile);
  MtOutStart(H, 1);
  If F = AF_TGZ Then MtGunzip
  Else
  Begin
    MtInStart(MtArcH, 0, -1);
    MtBunzip(-1);
  End;
  MtOutFlush;
  FClose(H);
  FClose(MtArcH);
  MtArcH := FOpenRead(MtTmpFile);
  If MtArcH < 0 Then MtErr := AE_OPEN;
End;

Function ArcOpen(Const FileName : String) : LongInt;
Var F, H, R : LongInt;
Begin
  ArcClose;
  MtErr := 0;
  ArcErrName := '';
  ArcProgDone := 0; ArcProgFiles := 0; ArcProgFileTotal := 0;
  ArcOpen := AE_NOTFOUND;
  If Not FExists(FileName) Then Exit;
  ArcOpen := AE_FORMAT;
  F := ArcDetect(FileName);
  If F = AF_NONE Then Exit;
  H := FOpenRead(FileName);
  ArcOpen := AE_OPEN;
  If H < 0 Then Exit;
  MtArcH := H;
  ArcFile := FileName;
  ArcFormat := F;
  ArcProgTotal := FSize(H);
  If (F = AF_GZ) Or (F = AF_BZ2) Then
    If MtPeekTar(F) Then
    Begin
      If F = AF_GZ Then F := AF_TGZ Else F := AF_TBZ;
      ArcFormat := F;
    End;
  MtErr := 0;
  Case F Of
    AF_ZIP : MtReadZip;
    AF_ARJ : MtReadArj;
    AF_LZH : MtReadLzh;
    AF_ARC : MtReadArc;
    AF_ZOO : MtReadZoo;
    AF_GZ : MtReadGz;
    AF_TAR : MtReadTar;
    AF_TGZ, AF_TBZ :
      Begin
        MtUnpackTar(F);
        If MtErr = 0 Then MtReadTar;
      End;
    AF_BZ2, AF_Z : MtReadBz2Z(F);
    AF_XZ : MtReadXz;
    AF_PAK : MtReadPak;
    AF_CPIO : MtReadCpio;
  End;
  R := MtErr;
  If R = 0 Then MtImplicitDirs;
  If (R = 0) And MtFull Then
  Begin
    { plus de ArcMaxEnt entrees : catalogue partiel, lecture seule }
    R := AE_MEM;
    ArcErrName := 'plus de ' + MtNum(ArcMaxEnt) + ' entr'#130'es';
  End;
  If (R <> 0) And (ArcCount = 0) Then ArcClose;
  ArcProgDone := 0; ArcProgFiles := 0;
  ArcOpen := R;
End;

{ ---------------------------------------------------------------------
  Selection, extraction, essai
  --------------------------------------------------------------------- }

{ MtEff : entrees selectionnees, ou contenues dans un repertoire
  selectionne ; tout si rien n'est selectionne et AllIfNone }
Function MtComputeEff(AllIfNone : Boolean) : LongInt;
Var I, J, N : LongInt; Any : Boolean; D : String;
Begin
  Any := False;
  For I := 0 To ArcCount - 1 Do If ArcSel[I] <> 0 Then Any := True;
  N := 0;
  For I := 0 To ArcCount - 1 Do
  Begin
    MtEff^[I] := 0;
    If (Not Any And AllIfNone) Or (ArcSel[I] <> 0) Then MtEff^[I] := 1
    Else If Any Then
    Begin
      D := MtDirName(ArcEnt[I]^.Name);
      While D <> '' Do
      Begin
        J := MtFindName(D);
        If J >= 0 Then
          If (ArcSel[J] <> 0) And ArcEnt[J]^.IsDir Then
          Begin
            MtEff^[I] := 1;
            Break;
          End;
        D := MtDirName(D);
      End;
    End;
    If MtEff^[I] <> 0 Then Inc(N);
  End;
  MtComputeEff := N;
End;

Procedure MtProgInit;
Var I : LongInt;
Begin
  ArcProgDone := 0; ArcProgTotal := 0; ArcProgFiles := 0; ArcProgFileTotal := 0;
  For I := 0 To ArcCount - 1 Do
    If (MtEff^[I] <> 0) And Not ArcEnt[I]^.IsDir Then
    Begin
      Inc(ArcProgTotal, ArcEnt[I]^.Size);
      Inc(ArcProgFileTotal);
    End;
End;

Function ArcExtractSel(Const DestDir : String; FullPaths, Overwrite : Boolean;
                       Const StripPrefix : String) : LongInt;
Var I, H, R, Res : LongInt; E : PArcEnt; Name, T, SP : String;
Begin
  MtInit;
  ArcExtractSel := AE_OPEN;
  If MtArcH < 0 Then Exit;
  MtComputeEff(False);
  MtProgInit;
  Res := 0;
  ArcErrName := '';
  SP := MtUp(MtCleanName(StripPrefix));
  If DestDir <> '' Then MtMakePath(DestDir);
  For I := 0 To ArcCount - 1 Do
  Begin
    If MtEff^[I] = 0 Then Continue;
    E := ArcEnt[I];
    Name := E^.Name;
    If (SP <> '') And (MtUp(Copy(Name, 1, Length(SP) + 1)) = SP + '\') Then Delete(Name, 1, Length(SP) + 1)
    Else If (SP <> '') And (MtUp(Name) = SP) Then Continue;
    If Not MtSafeName(Name) Then
    Begin
      If Res = 0 Then Begin Res := AE_FORMAT; ArcErrName := E^.Name; End;
      Continue;
    End;
    If Not FullPaths Then Name := MtBaseName(Name);
    T := MtJoin(DestDir, Name);
    If E^.IsDir Then
    Begin
      If FullPaths Then MtMakePath(T);
      Continue;
    End;
    If E^.P3 = MM_LINK Then Continue;
    ArcProgName := E^.Name;
    If FExists(T) And Not Overwrite Then
    Begin
      Inc(ArcProgDone, E^.Size);
      Inc(ArcProgFiles);
      Continue;
    End;
    If MtDirName(T) <> '' Then MtMakePath(MtDirName(T));
    If FExists(T) Then
    Begin
      FSetInfo(T, 0, $20);
      FDelete(T);
    End;
    H := FCreate(T);
    If H < 0 Then
    Begin
      If Res = 0 Then Begin Res := AE_WRITE; ArcErrName := E^.Name; End;
      Continue;
    End;
    R := MtExtractEnt(I, H);
    FClose(H);
    If R <> 0 Then
    Begin
      FDelete(T);
      If Res = 0 Then Begin Res := R; ArcErrName := E^.Name; End;
      If R = AE_CANCEL Then Break;
    End
    Else FSetInfo(T, E^.DosTime, E^.Attr);
  End;
  ArcExtractSel := Res;
End;

Function ArcTestSel : LongInt;
Var I, R, Res : LongInt; Nm : String;
Begin
  MtInit;
  ArcTestBad := 0;
  ArcTestSel := AE_OPEN;
  If MtArcH < 0 Then Exit;
  MtComputeEff(True);
  MtProgInit;
  Res := 0; Nm := '';
  For I := 0 To ArcCount - 1 Do
  Begin
    If (MtEff^[I] = 0) Or ArcEnt[I]^.IsDir Then Continue;
    If ArcEnt[I]^.P3 = MM_LINK Then Continue;
    R := MtExtractEnt(I, -1);
    If R <> 0 Then
    Begin
      Inc(ArcTestBad);
      If Res = 0 Then Begin Res := R; Nm := ArcEnt[I]^.Name; End;
      If R = AE_CANCEL Then Break;
    End;
  End;
  If Res <> 0 Then ArcErrName := Nm Else ArcErrName := '';
  ArcTestSel := Res;
End;

{ ---------------------------------------------------------------------
  Ecriture des archives
  --------------------------------------------------------------------- }

Type
  TMtAdd = Record
    Src   : String;
    Name  : String;
    IsDir : Boolean;
    Size, Time, Attr : LongInt;
  End;
  TMtAddArr = Array[0..ArcMaxEnt - 1] Of TMtAdd;
  PMtAddArr = ^TMtAddArr;

  TMtZW = Record                 { entree ZIP ecrite : pour le repertoire central }
    Src, Off, Crc, CSz, USz, Time, Attr, Meth, Flag : LongInt;
    Name : String;
  End;
  TMtZWArr = Array[0..ArcMaxEnt - 1] Of TMtZW;
  PMtZWArr = ^TMtZWArr;

Var
  MtAdd : PMtAddArr;
  MtAddN : LongInt;
  MtZW : PMtZWArr;
  MtZWN : LongInt;
  MtWLevel : LongInt;
  MtWTarget : String;

{ --- outils --- }

Function MtSlash(Const S : String) : String;    { '\' -> '/' }
Var T : String; K : LongInt;
Begin
  T := S;
  For K := 1 To Length(T) Do If T[K] = '\' Then T[K] := '/';
  MtSlash := T;
End;

Procedure MtStoreCopy;
Var N : LongInt;
Begin
  While MtErr = 0 Do
  Begin
    N := MtSrcRead(MtOutBuf, MtBufSz);
    If N <= 0 Then Break;
    MtAwBlk(MtOutBuf, N);
  End;
End;

{ ouvre la source ; Faux (MtErr) si impossible }
Function MtSrcOpen(Const Src : String; Var H : LongInt) : Boolean;
Begin
  H := FOpenRead(Src);
  MtSrcOpen := H >= 0;
  If H < 0 Then
  Begin
    MtErr := AE_OPEN;
    ArcErrName := Src;
    Exit;
  End;
  MtSrcStart(H);
End;

{ revient au debut des donnees pour les ecrire autrement }
Procedure MtRedo(H, DataPos : LongInt);
Begin
  MtAwSeek(DataPos);
  FTrunc(MtAwH, DataPos);
  Dec(ArcProgDone, MtSrcN);
  MtSrcStart(H);
  MtWB := 0; MtWC := 0;
End;

{ recrit l'en-tete MtHdr[0..HL-1] a Pos puis revient a la fin }
Procedure MtPatchHdr(Pos, HL : LongInt);
Var EndPos : LongInt;
Begin
  EndPos := MtAwTell;
  MtAwSeek(Pos);
  MtAwBlk(@MtHdr, HL);
  MtAwSeek(EndPos);
End;

Procedure MtHdrPut(Var P : LongInt; Const S : String);
Var K : LongInt;
Begin
  For K := 1 To Length(S) Do
  Begin
    MtHdr[P] := Ord(S[K]);
    Inc(P);
  End;
End;

{ ---------------------------------------------------------------------
  ZIP
  --------------------------------------------------------------------- }

Procedure MtZipLocalHdr(Const ZN : String; Ver, Flag, Meth, Time, Crc, CSz, USz : LongInt; Var HL : LongInt);
Var P : LongInt;
Begin
  MtWr32(@MtHdr, 0, $04034B50);
  MtWr16(@MtHdr, 4, Ver); MtWr16(@MtHdr, 6, Flag); MtWr16(@MtHdr, 8, Meth);
  MtWr16(@MtHdr, 10, Time And $FFFF); MtWr16(@MtHdr, 12, (Time Shr 16) And $FFFF);
  MtWr32(@MtHdr, 14, Crc); MtWr32(@MtHdr, 18, CSz); MtWr32(@MtHdr, 22, USz);
  MtWr16(@MtHdr, 26, Length(ZN)); MtWr16(@MtHdr, 28, 0);
  P := 30;
  MtHdrPut(P, ZN);
  HL := P;
End;

Procedure MtZipCentral(Const ZN : String; Flag, Meth, Time, Crc, CSz, USz, Attr, Off : LongInt);
Var P, Ver : LongInt;
Begin
  If Meth = 0 Then Ver := 10 Else Ver := 20;
  MtWr32(@MtHdr, 0, $02014B50);
  MtWr16(@MtHdr, 4, 20); MtWr16(@MtHdr, 6, Ver);
  MtWr16(@MtHdr, 8, Flag); MtWr16(@MtHdr, 10, Meth);
  MtWr16(@MtHdr, 12, Time And $FFFF); MtWr16(@MtHdr, 14, (Time Shr 16) And $FFFF);
  MtWr32(@MtHdr, 16, Crc); MtWr32(@MtHdr, 20, CSz); MtWr32(@MtHdr, 24, USz);
  MtWr16(@MtHdr, 28, Length(ZN)); MtWr16(@MtHdr, 30, 0); MtWr16(@MtHdr, 32, 0);
  MtWr16(@MtHdr, 34, 0); MtWr16(@MtHdr, 36, 0);
  MtWr32(@MtHdr, 38, Attr And $37); MtWr32(@MtHdr, 42, Off);
  P := 46;
  MtHdrPut(P, ZN);
  MtAwBlk(@MtHdr, P);
End;

Procedure MtZipData(Meth, Lvl : LongInt; Crypt : Boolean; Crc : LongInt);
Var K : LongInt;
Begin
  If Crypt Then
  Begin
    MtKeyInit(ArcPassword);
    MtAwCrypt := True;
    For K := 1 To 11 Do MtAwB(MtRandom And 255);
    MtAwB((Crc Shr 24) And 255);
  End;
  If Meth = 8 Then MtDeflate(Lvl) Else MtStoreCopy;
  MtAwCrypt := False;
End;

Procedure MtZipPut(Const A : TMtAdd);
Var Off, H, Meth, Flag, DataPos, CSz, Crc, Lvl, HL, USz, Ovh, Ver : LongInt; ZN : String; Crypt : Boolean;
Begin
  If MtZWN >= ArcMaxEnt Then Exit;
  ZN := MtSlash(A.Name);
  If A.IsDir Then ZN := ZN + '/';
  Crypt := (ArcPassword <> '') And Not A.IsDir;
  Flag := 0;
  If Crypt Then Flag := 1;
  Meth := 8;
  If A.IsDir Or (MtWLevel = AL_STORE) Then Meth := 0;
  Case MtWLevel Of
    AL_FAST : Begin Lvl := 1; End;
    AL_MAX : Begin Lvl := 9; End;
  Else
    Lvl := 6;
  End;
  If Meth = 8 Then
  Begin
    If Lvl = 9 Then Flag := Flag Or 2;
    If Lvl = 1 Then Flag := Flag Or 4;
  End;
  Off := MtAwTell;
  MtZipLocalHdr(ZN, 20, Flag, Meth, A.Time, 0, 0, 0, HL);
  MtAwBlk(@MtHdr, HL);
  DataPos := MtAwTell;
  Crc := 0; CSz := 0; USz := 0;
  If Not A.IsDir Then
  Begin
    If Not MtSrcOpen(A.Src, H) Then Exit;
    If Crypt Then
    Begin
      While MtSrcFill Do;
      Crc := MtSrcCrcVal;
      Dec(ArcProgDone, MtSrcN);
      MtSrcStart(H);
    End;
    MtZipData(Meth, Lvl, Crypt, Crc);
    CSz := MtAwTell - DataPos;
    If Crypt Then Ovh := 12 Else Ovh := 0;
    If (MtErr = 0) And (Meth = 8) And (CSz - Ovh >= MtSrcN) Then
    Begin
      MtRedo(H, DataPos);
      Meth := 0; Flag := Flag And 1;
      MtZipData(0, 0, Crypt, Crc);
      CSz := MtAwTell - DataPos;
    End;
    Crc := MtSrcCrcVal; USz := MtSrcN;
    FClose(H);
  End;
  If Meth = 0 Then Ver := 10 Else Ver := 20;
  MtZipLocalHdr(ZN, Ver, Flag, Meth, A.Time, Crc, CSz, USz, HL);
  MtPatchHdr(Off, HL);
  MtZW^[MtZWN].Src := -1; MtZW^[MtZWN].Name := ZN;
  MtZW^[MtZWN].Time := A.Time; MtZW^[MtZWN].Attr := A.Attr;
  MtZW^[MtZWN].Crc := Crc; MtZW^[MtZWN].CSz := CSz; MtZW^[MtZWN].USz := USz;
  MtZW^[MtZWN].Meth := Meth; MtZW^[MtZWN].Flag := Flag; MtZW^[MtZWN].Off := Off;
  Inc(MtZWN);
End;

Procedure MtZipCopy(I : LongInt);
Var N : LongInt;
Begin
  If MtZWN >= ArcMaxEnt Then Exit;
  If Not MtZipLocal(I) Then Begin MtErr := AE_FORMAT; Exit; End;
  N := MtXC^[I] - ArcEnt[I]^.P1;
  MtInStart(MtArcH, ArcEnt[I]^.P1, N);
  MtZW^[MtZWN].Src := I;
  MtZW^[MtZWN].Off := MtAwTell;
  MtCopyRaw(N);
  Inc(MtZWN);
End;

Procedure MtZipEnd;
Var CdOff, CdSize, I, J, N : LongInt; E : PArcEnt;
Begin
  CdOff := MtAwTell;
  For J := 0 To MtZWN - 1 Do
  Begin
    If MtErr <> 0 Then Exit;
    I := MtZW^[J].Src;
    If I >= 0 Then
    Begin
      E := ArcEnt[I];
      N := MtXB^[I];
      MtInStart(MtArcH, MtXA^[I], N);
      If (N >= 46) And (MtInRead(@MtHdr, 46) = 46) And (MtRd32(@MtHdr, 42) <> -1) Then
      Begin
        MtWr32(@MtHdr, 42, MtZW^[J].Off);
        MtAwBlk(@MtHdr, 46);
        MtCopyRaw(N - 46);
      End
      Else
      Begin
        If E^.IsDir Then
          MtZipCentral(MtSlash(E^.Name) + '/', E^.P4, E^.P3, E^.DosTime, E^.Crc, E^.&Packed, E^.Size, E^.Attr, MtZW^[J].Off)
        Else
          MtZipCentral(MtSlash(E^.Name), E^.P4, E^.P3, E^.DosTime, E^.Crc, E^.&Packed, E^.Size, E^.Attr, MtZW^[J].Off);
      End;
    End
    Else
      MtZipCentral(MtZW^[J].Name, MtZW^[J].Flag, MtZW^[J].Meth, MtZW^[J].Time, MtZW^[J].Crc,
                   MtZW^[J].CSz, MtZW^[J].USz, MtZW^[J].Attr, MtZW^[J].Off);
  End;
  CdSize := MtAwTell - CdOff;
  MtAw32($06054B50);
  MtAw16(0); MtAw16(0);
  MtAw16(MtZWN); MtAw16(MtZWN);
  MtAw32(CdSize); MtAw32(CdOff);
  MtAw16(Length(ArcComment));
  MtAwStr(ArcComment);
End;

{ ---------------------------------------------------------------------
  ARJ
  --------------------------------------------------------------------- }

Procedure MtArjBuild(Const AName, Comment : String; Main : Boolean; Meth, Ty, Time, CSz, USz, Crc, Attr : LongInt;
                     Var HL : LongInt);
Var P, Basic, K : LongInt; N : String;
Begin
  N := MtSlash(AName);
  For K := 0 To 33 Do MtHdr[K] := 0;
  MtHdr[0] := $60; MtHdr[1] := $EA;
  MtHdr[4] := 30; MtHdr[5] := 11; MtHdr[6] := 1; MtHdr[7] := 0;
  If Main Then
  Begin
    MtHdr[8] := 0; MtHdr[9] := 0; MtHdr[10] := 2;
    MtWr32(@MtHdr, 12, Time); MtWr32(@MtHdr, 16, Time);
  End
  Else
  Begin
    MtHdr[8] := $10; MtHdr[9] := Meth; MtHdr[10] := Ty;
    MtWr32(@MtHdr, 12, Time); MtWr32(@MtHdr, 16, CSz); MtWr32(@MtHdr, 20, USz);
    MtWr32(@MtHdr, 24, Crc);
    MtWr16(@MtHdr, 28, Length(N) - Length(MtBaseName(N)));
    MtWr16(@MtHdr, 30, Attr And $27);
  End;
  P := 34;
  MtHdrPut(P, N);
  MtHdr[P] := 0; Inc(P);
  MtHdrPut(P, Comment);
  MtHdr[P] := 0; Inc(P);
  Basic := P - 4;
  MtWr16(@MtHdr, 2, Basic);
  MtWr32(@MtHdr, P, MtCrc32Buf(LongInt($FFFFFFFF), PMtBytes(@MtHdr[4]), Basic) Xor LongInt($FFFFFFFF));
  Inc(P, 4);
  MtWr16(@MtHdr, P, 0);
  Inc(P, 2);
  HL := P;
End;

Procedure MtArjPut(Const A : TMtAdd);
Var Off, H, Meth, DataPos, CSz, Crc, USz, HL, Ty : LongInt;
Begin
  Ty := 0;
  If A.IsDir Then Ty := 3;
  Meth := 1;
  If A.IsDir Or (MtWLevel = AL_STORE) Then Meth := 0
  Else If MtWLevel = AL_FAST Then Meth := 4;
  Off := MtAwTell;
  MtArjBuild(A.Name, '', False, Meth, Ty, A.Time, 0, 0, 0, A.Attr, HL);
  MtAwBlk(@MtHdr, HL);
  DataPos := MtAwTell;
  Crc := 0; CSz := 0; USz := 0;
  If Not A.IsDir Then
  Begin
    If Not MtSrcOpen(A.Src, H) Then Exit;
    MfZooEnd := False;
    Case Meth Of
      0 : MtStoreCopy;
      4 : MtLzEncode(4, 0, 0, 14, 15872, 16, False);
    Else
      If MtWLevel = AL_MAX Then MtLzEncode(0, 17, 5, 15, 26624, 512, True)
      Else MtLzEncode(0, 17, 5, 15, 26624, 48, True);
    End;
    CSz := MtAwTell - DataPos;
    If (MtErr = 0) And (Meth <> 0) And (CSz >= MtSrcN) Then
    Begin
      MtRedo(H, DataPos);
      Meth := 0;
      MtStoreCopy;
      CSz := MtAwTell - DataPos;
    End;
    Crc := MtSrcCrcVal; USz := MtSrcN;
    FClose(H);
  End;
  MtArjBuild(A.Name, '', False, Meth, Ty, A.Time, CSz, USz, Crc, A.Attr, HL);
  MtPatchHdr(Off, HL);
End;

{ ---------------------------------------------------------------------
  LZH (en-tete de niveau 2)
  --------------------------------------------------------------------- }

Procedure MtLzhBuild(Const AName : String; IsDir : Boolean; Const Meth : String; CSz, USz, Time, Crc, Attr : LongInt;
                     Var HL : LongInt);
Var P, PrevNext, CrcAt, K, C : LongInt; D, B : String;

  Procedure ExtBegin(Ty : LongInt);
  Begin
    MtHdr[P] := Ty;
    Inc(P);
  End;

  Procedure ExtEnd;
  Begin
    { taille de cet en-tete etendu : dans le champ "suivant" du precedent }
    MtWr16(@MtHdr, PrevNext, P + 2 - (PrevNext + 2));
    PrevNext := P;
    MtWr16(@MtHdr, P, 0);
    Inc(P, 2);
  End;

Begin
  If IsDir Then Begin D := AName; B := ''; End
  Else Begin D := MtDirName(AName); B := MtBaseName(AName); End;
  For K := 0 To 25 Do MtHdr[K] := 0;
  For K := 1 To 5 Do MtHdr[1 + K] := Ord(Meth[K]);
  MtWr32(@MtHdr, 7, CSz); MtWr32(@MtHdr, 11, USz);
  MtWr32(@MtHdr, 15, MtDosToUnix(Time));
  MtHdr[19] := $20; MtHdr[20] := 2;
  MtWr16(@MtHdr, 21, Crc);
  MtHdr[23] := Ord('M');
  PrevNext := 24;
  P := 26;
  ExtBegin(0); CrcAt := P; MtHdr[P] := 0; MtHdr[P + 1] := 0; Inc(P, 2); ExtEnd;
  If B <> '' Then Begin ExtBegin(1); MtHdrPut(P, B); ExtEnd; End;
  If D <> '' Then
  Begin
    ExtBegin(2);
    For K := 1 To Length(D) Do
    Begin
      C := Ord(D[K]);
      If (C = Ord('\')) Or (C = Ord('/')) Then C := $FF;
      MtHdr[P] := C; Inc(P);
    End;
    MtHdr[P] := $FF; Inc(P);
    ExtEnd;
  End;
  ExtBegin($40); MtWr16(@MtHdr, P, Attr And $27); Inc(P, 2); ExtEnd;
  If (P And $FF) = 0 Then Begin MtHdr[P] := 0; Inc(P); End;
  MtWr16(@MtHdr, 0, P);
  MtWr16(@MtHdr, CrcAt, MtCrc16Buf(0, @MtHdr, P));
  HL := P;
End;

Procedure MtLzhPut(Const A : TMtAdd);
Var Off, H, DataPos, CSz, Crc, USz, HL : LongInt; Meth : String;
Begin
  If A.IsDir Then Meth := '-lhd-'
  Else If MtWLevel = AL_STORE Then Meth := '-lh0-'
  Else If MtWLevel = AL_MAX Then Meth := '-lh7-'
  Else Meth := '-lh5-';
  Off := MtAwTell;
  MtLzhBuild(A.Name, A.IsDir, Meth, 0, 0, A.Time, 0, A.Attr, HL);
  MtAwBlk(@MtHdr, HL);
  DataPos := MtAwTell;
  Crc := 0; CSz := 0; USz := 0;
  If Not A.IsDir Then
  Begin
    If Not MtSrcOpen(A.Src, H) Then Exit;
    MfZooEnd := False;
    If Meth = '-lh0-' Then MtStoreCopy
    Else If Meth = '-lh7-' Then MtLzEncode(0, 17, 5, 16, 65536, 1024, True)
    Else If MtWLevel = AL_FAST Then MtLzEncode(0, 14, 4, 13, 8192, 16, False)
    Else MtLzEncode(0, 14, 4, 13, 8192, 128, True);
    CSz := MtAwTell - DataPos;
    If (MtErr = 0) And (Meth <> '-lh0-') And (CSz >= MtSrcN) Then
    Begin
      MtRedo(H, DataPos);
      Meth := '-lh0-';
      MtStoreCopy;
      CSz := MtAwTell - DataPos;
    End;
    Crc := MtSrcCrc16 And $FFFF; USz := MtSrcN;
    FClose(H);
  End;
  MtLzhBuild(A.Name, A.IsDir, Meth, CSz, USz, A.Time, Crc, A.Attr, HL);
  MtPatchHdr(Off, HL);
End;

{ ---------------------------------------------------------------------
  ARC
  --------------------------------------------------------------------- }

Function MtName83(Const N : String) : String;
Var B, E : String; K : LongInt;
Begin
  B := MtUp(MtStripExt(MtBaseName(N)));
  E := MtUp(MtExt(N));
  For K := Length(B) DownTo 1 Do If (B[K] = ' ') Or (B[K] = '.') Then Delete(B, K, 1);
  If Length(B) > 8 Then B := Copy(B, 1, 8);
  If Length(E) > 4 Then E := Copy(E, 1, 4);
  If B = '' Then B := 'FICHIER';
  MtName83 := B + E;
End;

Procedure MtArcBuild(Const N : String; Meth, CSz, Time, Crc, USz : LongInt);
Var K : LongInt;
Begin
  MtHdr[0] := $1A; MtHdr[1] := Meth;
  For K := 0 To 12 Do MtHdr[2 + K] := 0;
  For K := 1 To Length(N) Do If K <= 12 Then MtHdr[1 + K] := Ord(N[K]);
  MtWr32(@MtHdr, 15, CSz);
  MtWr16(@MtHdr, 19, (Time Shr 16) And $FFFF); MtWr16(@MtHdr, 21, Time And $FFFF);
  MtWr16(@MtHdr, 23, Crc); MtWr32(@MtHdr, 25, USz);
End;

Procedure MtArcPut(Const A : TMtAdd);
Var Off, H, DataPos, CSz, RleN, USz, Meth, Best : LongInt; N : String;
Begin
  If A.IsDir Then Exit;
  N := MtName83(A.Name);
  Off := MtAwTell;
  MtArcBuild(N, 2, 0, A.Time, 0, 0);
  MtAwBlk(@MtHdr, 29);
  DataPos := MtAwTell;
  If Not MtSrcOpen(A.Src, H) Then Exit;
  Meth := 2;
  If MtWLevel = AL_STORE Then MtStoreCopy
  Else
  Begin
    { taille apres RLE90 (methode 3) }
    MtRqStart;
    RleN := 0;
    While MtRleGet >= 0 Do Inc(RleN);
    USz := MtSrcN;
    Dec(ArcProgDone, USz);
    MtSrcStart(H);
    { crunch (methode 8) : LZW 12 bits sur RLE90 }
    MtRqStart; MtPullRle := True;
    MtAwB(12);
    MtWB := 0; MtWC := 0;
    MtLzwEncode(12);
    MtLFlush;
    MtPullRle := False;
    CSz := MtAwTell - DataPos;
    Meth := 8;
    Best := USz;
    If RleN < Best Then Best := RleN;
    If (MtErr = 0) And (CSz >= Best) Then
    Begin
      MtRedo(H, DataPos);
      If RleN < USz Then
      Begin
        Meth := 3;
        MtRqStart;
        Repeat
          RleN := MtRleGet;
          If RleN >= 0 Then MtAwB(RleN);
        Until RleN < 0;
      End
      Else
      Begin
        Meth := 2;
        MtStoreCopy;
      End;
    End;
  End;
  CSz := MtAwTell - DataPos;
  USz := MtSrcN;
  MtArcBuild(N, Meth, CSz, A.Time, MtSrcCrc16 And $FFFF, USz);
  FClose(H);
  MtPatchHdr(Off, 29);
End;

{ ---------------------------------------------------------------------
  ZOO
  --------------------------------------------------------------------- }

Procedure MtZooBuild(Const AName : String; Meth, Next, Off, Time, Crc, USz, CSz : LongInt; Var HL : LongInt);
Var P, K, VL : LongInt; D, B, S8 : String;
Begin
  D := MtSlash(MtDirName(AName));
  B := MtBaseName(AName);
  S8 := MtLow(MtName83(B));
  For K := 0 To 55 Do MtHdr[K] := 0;
  MtWr32(@MtHdr, 0, LongInt($FDC4A7DC));
  MtHdr[4] := 2; MtHdr[5] := Meth;
  MtWr32(@MtHdr, 6, Next); MtWr32(@MtHdr, 10, Off);
  MtWr16(@MtHdr, 14, (Time Shr 16) And $FFFF); MtWr16(@MtHdr, 16, Time And $FFFF);
  MtWr16(@MtHdr, 18, Crc);
  MtWr32(@MtHdr, 20, USz); MtWr32(@MtHdr, 24, CSz);
  If Meth = 2 Then Begin MtHdr[28] := 2; MtHdr[29] := 1; End
  Else Begin MtHdr[28] := 1; MtHdr[29] := 0; End;
  For K := 1 To Length(S8) Do If K <= 12 Then MtHdr[37 + K] := Ord(S8[K]);
  MtHdr[53] := 127;
  If S8 = B Then B := '';
  P := 56;
  If B <> '' Then MtHdr[P] := Length(B) + 1 Else MtHdr[P] := 0;
  If D <> '' Then MtHdr[P + 1] := Length(D) + 1 Else MtHdr[P + 1] := 0;
  Inc(P, 2);
  If B <> '' Then Begin MtHdrPut(P, B); MtHdr[P] := 0; Inc(P); End;
  If D <> '' Then Begin MtHdrPut(P, D); MtHdr[P] := 0; Inc(P); End;
  For K := 0 To 7 Do Begin MtHdr[P] := 0; Inc(P); End;
  VL := P - 56;
  MtWr16(@MtHdr, 51, VL);
  MtWr16(@MtHdr, 54, MtCrc16Buf(0, @MtHdr, P));
  HL := P;
End;

Procedure MtZooLeader;
Begin
  MtAwStr('@)#(');
  MtAwB(0);
End;

Procedure MtZooPut(Const A : TMtAdd);
Var Off, H, DataPos, CSz, USz, HL, Meth : LongInt;
Begin
  If A.IsDir Then Exit;
  Meth := 2;
  If MtWLevel = AL_STORE Then Meth := 0 Else If MtWLevel = AL_FAST Then Meth := 1;
  If A.Size = 0 Then Meth := 0;
  Off := MtAwTell;
  MtZooBuild(A.Name, Meth, 0, 0, A.Time, 0, 0, 0, HL);
  MtAwBlk(@MtHdr, HL);
  MtZooLeader;
  DataPos := MtAwTell;
  If Not MtSrcOpen(A.Src, H) Then Exit;
  Case Meth Of
    0 : MtStoreCopy;
    1 : Begin MtPullRle := False; MtZooLzwEncode; End;
  Else
    MfZooEnd := True;
    If MtWLevel = AL_MAX Then MtLzEncode(0, 14, 4, 13, 8192, 512, True)
    Else MtLzEncode(0, 14, 4, 13, 8192, 64, True);
    MfZooEnd := False;
  End;
  CSz := MtAwTell - DataPos;
  If (MtErr = 0) And (Meth <> 0) And (CSz >= MtSrcN) Then
  Begin
    MtRedo(H, DataPos);
    Meth := 0;
    MtStoreCopy;
    CSz := MtAwTell - DataPos;
  End;
  USz := MtSrcN;
  FClose(H);
  MtZooBuild(A.Name, Meth, MtAwTell, DataPos, A.Time, MtSrcCrc16 And $FFFF, USz, CSz, HL);
  MtPatchHdr(Off, HL);
End;

Procedure MtZooCopy(I : LongInt);
Var Off, HL, M : LongInt; E : PArcEnt;
Begin
  E := ArcEnt[I];
  M := E^.P4;
  Off := MtAwTell;
  MtZooBuild(E^.Name, M, 0, 0, E^.DosTime, E^.Crc, E^.Size, E^.&Packed, HL);
  Off := Off + HL + 5;
  MtZooBuild(E^.Name, M, Off + E^.&Packed, Off, E^.DosTime, E^.Crc, E^.Size, E^.&Packed, HL);
  MtAwBlk(@MtHdr, HL);
  MtZooLeader;
  MtInStart(MtArcH, E^.P2, E^.&Packed);
  MtCopyRaw(E^.&Packed);
End;

Procedure MtZooBegin;
Var K : LongInt; S : String;
Begin
  S := 'ZOO 2.10 Archive.'#26;
  MtAwStr(S);
  For K := Length(S) + 1 To 20 Do MtAwB(0);
  MtAw32(LongInt($FDC4A7DC));
  MtAw32(42); MtAw32(-42);
  MtAwB(2); MtAwB(0); MtAwB(1);
  MtAw32(0); MtAw16(0); MtAwB(3);
End;

Procedure MtZooEnd;
Var K : LongInt;
Begin
  For K := 0 To 55 Do MtHdr[K] := 0;
  MtWr32(@MtHdr, 0, LongInt($FDC4A7DC));
  MtHdr[4] := 2;
  MtWr16(@MtHdr, 54, MtCrc16Buf(0, @MtHdr, 56));
  MtAwBlk(@MtHdr, 56);
End;

{ ---------------------------------------------------------------------
  TAR
  --------------------------------------------------------------------- }

Procedure MtOctOut(O, N, V : LongInt);    { N-1 chiffres octaux + 0 }
Var K : LongInt;
Begin
  For K := N - 2 DownTo 0 Do
  Begin
    MtHdr[O + K] := Ord('0') + (V And 7);
    V := V Shr 3;
  End;
  MtHdr[O + N - 1] := 0;
End;

Procedure MtTarHdr(Const N : String; Ty : Char; Size, Time, Mode : LongInt);
Var K, S, Cut : LongInt; Nm, Pf : String;
Begin
  For K := 0 To 511 Do MtHdr[K] := 0;
  Nm := N; Pf := '';
  If Length(Nm) > 100 Then
  Begin
    Cut := Length(Nm) - 101;
    If Cut < 1 Then Cut := 1;
    While (Cut <= Length(Nm)) And (Nm[Cut] <> '/') Do Inc(Cut);
    If (Cut <= Length(Nm)) And (Cut - 1 <= 155) And (Length(Nm) - Cut <= 100) Then
    Begin
      Pf := Copy(Nm, 1, Cut - 1);
      Nm := Copy(Nm, Cut + 1, 255);
    End
    Else Nm := Copy(Nm, 1, 100);
  End;
  For K := 1 To Length(Nm) Do MtHdr[K - 1] := Ord(Nm[K]);
  For K := 1 To Length(Pf) Do MtHdr[344 + K] := Ord(Pf[K]);
  MtOctOut(100, 8, Mode);
  MtOctOut(108, 8, 0); MtOctOut(116, 8, 0);
  MtOctOut(124, 12, Size);
  MtOctOut(136, 12, MtDosToUnix(Time));
  MtHdr[156] := Ord(Ty);
  MtHdr[257] := Ord('u'); MtHdr[258] := Ord('s'); MtHdr[259] := Ord('t');
  MtHdr[260] := Ord('a'); MtHdr[261] := Ord('r'); MtHdr[262] := 0;
  MtHdr[263] := Ord('0'); MtHdr[264] := Ord('0');
  S := 0;
  For K := 0 To 511 Do If (K >= 148) And (K < 156) Then Inc(S, 32) Else Inc(S, MtHdr[K]);
  MtOctOut(148, 7, S);
  MtHdr[155] := 32;
End;

Procedure MtTarPad;
Var K : LongInt;
Begin
  K := MtAwTell And 511;
  If K <> 0 Then
    For K := K To 511 Do MtAwB(0);
End;

Procedure MtTarPut(Const A : TMtAdd);
Var N : String; H, Mode : LongInt; Ty : Char;
Begin
  N := MtSlash(A.Name);
  {$IFDEF OS2PC}
  N := MtToUtf8(N);    { les TAR recents sont en UTF-8 }
  {$ENDIF}
  If A.IsDir Then Begin N := N + '/'; Ty := '5'; Mode := $1ED; End
  Else Begin Ty := '0'; Mode := $1A4; End;
  If (A.Attr And 1) <> 0 Then Mode := Mode And Not $92;
  If Length(N) > 100 Then
  Begin
    { nom long GNU }
    MtTarHdr('././@LongLink', 'L', Length(N) + 1, A.Time, 0);
    MtAwBlk(@MtHdr, 512);
    MtAwStr(N); MtAwB(0);
    MtTarPad;
  End;
  If A.IsDir Then
  Begin
    MtTarHdr(N, Ty, 0, A.Time, Mode);
    MtAwBlk(@MtHdr, 512);
    Exit;
  End;
  If Not MtSrcOpen(A.Src, H) Then Exit;
  MtTarHdr(N, Ty, A.Size, A.Time, Mode);
  MtAwBlk(@MtHdr, 512);
  MtStoreCopy;
  If (MtErr = 0) And (MtSrcN <> A.Size) Then MtErr := AE_OPEN;
  FClose(H);
  MtTarPad;
End;

{ ---------------------------------------------------------------------
  PAK (UPAK)
  --------------------------------------------------------------------- }

Procedure MtPakPut(Const A : TMtAdd);
Var H : LongInt;
Begin
  If A.IsDir Then
  Begin
    MtAwB(Ord('D')); MtAwB(Length(A.Name)); MtAwStr(A.Name);
    Exit;
  End;
  If Not MtSrcOpen(A.Src, H) Then Exit;
  MtAwB(Ord('F')); MtAwB(Length(A.Name)); MtAwStr(A.Name);
  MtAw32(A.Size);
  MtStoreCopy;
  If (MtErr = 0) And (MtSrcN <> A.Size) Then MtErr := AE_OPEN;
  FClose(H);
End;

{ ---------------------------------------------------------------------
  Formats a un seul fichier
  --------------------------------------------------------------------- }

Procedure MtSinglePut(Fmt : LongInt; Const A : TMtAdd);
Var H, Lvl, Bits, DS, P0, CSz, K, IPos, Unp : LongInt; N : String;
Begin
  If Not MtSrcOpen(A.Src, H) Then Exit;
  Case Fmt Of
    AF_GZ, AF_TGZ :
      Begin
        Case MtWLevel Of
          AL_STORE, AL_FAST : Lvl := 1;
          AL_MAX : Lvl := 9;
        Else
          Lvl := 6;
        End;
        N := MtBaseName(A.Name);
        MtAwB($1F); MtAwB($8B); MtAwB(8); MtAwB(8);
        MtAw32(MtDosToUnix(A.Time));
        If Lvl = 9 Then MtAwB(2) Else If Lvl = 1 Then MtAwB(4) Else MtAwB(0);
        MtAwB(0);
        MtAwStr(N); MtAwB(0);
        MtDeflate(Lvl);
        MtAw32(MtSrcCrcVal);
        MtAw32(MtSrcN);
      End;
    AF_BZ2, AF_TBZ :
      Begin
        Case MtWLevel Of
          AL_STORE, AL_FAST : Lvl := 1;
          AL_MAX : Lvl := 9;
        Else
          Lvl := 5;
        End;
        MtWB := 0; MtWC := 0;
        MtBzip2(Lvl);
      End;
    AF_Z :
      Begin
        If MtWLevel = AL_FAST Then Bits := 12 Else Bits := 16;
        MtAwB($1F); MtAwB($9D); MtAwB($80 Or Bits);
        MtWB := 0; MtWC := 0;
        MtPullRle := False;
        MtLzwEncode(Bits);
        MtLFlush;
      End;
    AF_XZ :
      Begin
        Case MtWLevel Of
          AL_STORE, AL_FAST : Begin Lvl := 18; Bits := 4; End;
          AL_MAX : Begin Lvl := 21; Bits := 128; End;
        Else
          Lvl := 20; Bits := 24;
        End;
        DS := (Lvl - 12) * 2;
        { en-tete de flux : controle CRC-32 }
        MtAwB($FD); MtAwStr('7zXZ'); MtAwB(0);
        MtAwB(0); MtAwB(1);
        MtHdr[0] := 0; MtHdr[1] := 1;
        MtAw32(MtCrc32Buf(LongInt($FFFFFFFF), @MtHdr, 2) Xor LongInt($FFFFFFFF));
        { en-tete de bloc : 1 filtre LZMA2 }
        MtHdr[0] := 2; MtHdr[1] := 0; MtHdr[2] := $21; MtHdr[3] := 1; MtHdr[4] := DS;
        MtHdr[5] := 0; MtHdr[6] := 0; MtHdr[7] := 0;
        MtWr32(@MtHdr, 8, MtCrc32Buf(LongInt($FFFFFFFF), @MtHdr, 8) Xor LongInt($FFFFFFFF));
        MtAwBlk(@MtHdr, 12);
        P0 := MtAwTell;
        Unp := MtLzma2Enc(Lvl, Bits, MtWLevel >= AL_NORMAL);
        CSz := MtAwTell - P0;
        K := CSz And 3;
        If K <> 0 Then For K := K To 3 Do MtAwB(0);
        MtAw32(MtSrcCrcVal);
        { index }
        IPos := MtAwTell;
        DS := 0;
        MtHdr[DS] := 0; Inc(DS);
        MtHdr[DS] := 1; Inc(DS);
        K := 12 + CSz + 4;
        Repeat
          MtHdr[DS] := K And $7F; K := K Shr 7;
          If K <> 0 Then MtHdr[DS] := MtHdr[DS] Or $80;
          Inc(DS);
        Until K = 0;
        K := Unp;
        Repeat
          MtHdr[DS] := K And $7F; K := K Shr 7;
          If K <> 0 Then MtHdr[DS] := MtHdr[DS] Or $80;
          Inc(DS);
        Until K = 0;
        While (DS And 3) <> 0 Do Begin MtHdr[DS] := 0; Inc(DS); End;
        MtWr32(@MtHdr, DS, MtCrc32Buf(LongInt($FFFFFFFF), @MtHdr, DS) Xor LongInt($FFFFFFFF));
        Inc(DS, 4);
        MtAwBlk(@MtHdr, DS);
        { pied de flux }
        MtWr32(@MtHdr, 4, DS Div 4 - 1);
        MtHdr[8] := 0; MtHdr[9] := 1;
        MtWr32(@MtHdr, 0, MtCrc32Buf(LongInt($FFFFFFFF), PMtBytes(@MtHdr[4]), 6) Xor LongInt($FFFFFFFF));
        MtHdr[10] := Ord('Y'); MtHdr[11] := Ord('Z');
        MtAwBlk(@MtHdr, 12);
      End;
  End;
  FClose(H);
End;

{ ---------------------------------------------------------------------
  Liste des elements a ajouter
  --------------------------------------------------------------------- }

Procedure MtAddItem(Const Src, Name : String; IsDir : Boolean);
Var Sz, Tm, At : LongInt;
Begin
  If MtAddN >= ArcMaxEnt Then Exit;
  If MtUp(Src) = MtUp(MtWTarget) Then Exit;
  If Not FInfo(Src, Sz, Tm, At) Then Exit;
  MtAdd^[MtAddN].Src := Src;
  MtAdd^[MtAddN].Name := MtCleanName(Name);
  MtAdd^[MtAddN].IsDir := IsDir;
  MtAdd^[MtAddN].Size := Sz;
  MtAdd^[MtAddN].Time := Tm;
  MtAdd^[MtAddN].Attr := At;
  If IsDir Then MtAdd^[MtAddN].Size := 0;
  If MtAdd^[MtAddN].Name <> '' Then Inc(MtAddN);
End;

Procedure MtAddTree(Const Dir, Name : String; Depth : LongInt);
Var F : TMtFind; S, N : String;
Begin
  If Depth > 32 Then Exit;
  If Not MtFindFirst(Dir, F) Then Exit;
  Repeat
    S := MtJoin(Dir, F.Name);
    N := Name + '\' + F.Name;
    If F.IsDir Then
    Begin
      MtAddItem(S, N, True);
      MtAddTree(S, N, Depth + 1);
    End
    Else MtAddItem(S, N, False);
  Until Not MtFindNext(F) Or (MtAddN >= ArcMaxEnt);
  MtFindClose(F);
End;

Function MtNormPath(Const S : String) : String;
Var T : String; K : LongInt;
Begin
  T := S;
  For K := 1 To Length(T) Do If T[K] = '/' Then T[K] := '\';
  While (Length(T) > 1) And (T[Length(T)] = '\') And (T[Length(T) - 1] <> ':') Do Delete(T, Length(T), 1);
  MtNormPath := T;
End;

{ construit MtAdd a partir de ArcAddList ; Faux si un element manque }
Function MtBuildAdd : Boolean;
Var I : LongInt; S, B, Rel, N : String;
Begin
  MtBuildAdd := True;
  MtAddN := 0;
  B := MtNormPath(ArcAddBase);
  For I := 0 To ArcAddCount - 1 Do
  Begin
    S := MtNormPath(ArcAddList[I]);
    If Not FExists(S) Then
    Begin
      MtBuildAdd := False;
      ArcErrName := S;
      Continue;
    End;
    If (B = '') And (Pos(':', S) = 0) And (Copy(S, 1, 1) <> '\') Then Rel := S
    Else If (B <> '') And (MtUp(Copy(S, 1, Length(B) + 1)) = MtUp(B) + '\') Then Rel := Copy(S, Length(B) + 2, 255)
    Else If (B <> '') And (Length(B) >= 1) And (B[Length(B)] = '\') And (MtUp(Copy(S, 1, Length(B))) = MtUp(B)) Then
      Rel := Copy(S, Length(B) + 1, 255)
    Else Rel := MtBaseName(S);
    N := MtCleanName(MtJoin(MtNormPath(ArcAddPrefix), Rel));
    If FIsDir(S) Then
    Begin
      MtAddItem(S, N, True);
      MtAddTree(S, N, 0);
    End
    Else MtAddItem(S, N, False);
  End;
End;

{ ---------------------------------------------------------------------
  Ecriture complete : entrees gardees (MtEff) + nouvelles (MtAdd)
  --------------------------------------------------------------------- }

Function MtFmtDirs(Fmt : LongInt) : Boolean;
Begin
  MtFmtDirs := (Fmt = AF_ZIP) Or (Fmt = AF_ARJ) Or (Fmt = AF_LZH) Or (Fmt = AF_TAR) Or (Fmt = AF_PAK);
End;

Procedure MtWriteMulti(Const OutName : String; Fmt : LongInt);
Var OutH, I, HL, T, K : LongInt; E : PArcEnt;
Begin
  OutH := FCreate(OutName);
  If OutH < 0 Then Begin MtErr := AE_WRITE; ArcErrName := OutName; Exit; End;
  MtAwStart(OutH);
  MtZWN := 0;
  If Fmt = AF_ZIP Then
  Begin
    GetMem(MtZW, SizeOf(TMtZWArr));
    If MtZW = Nil Then MtErr := AE_MEM;
  End;
  { en-tete d'archive }
  Case Fmt Of
    AF_ARJ :
      Begin
        FInfo(OutName, K, T, K);
        If T = 0 Then T := MtUnixToDos(0);
        MtArjBuild(MtBaseName(MtWTarget), ArcComment, True, 0, 2, T, 0, 0, 0, 0, HL);
        MtAwBlk(@MtHdr, HL);
      End;
    AF_ZOO : MtZooBegin;
    AF_PAK :
      Begin
        { version 2 si une entree compressee ('Z', MKPAK /Z) est gardee }
        K := 1;
        If ArcFormat = AF_PAK Then
          For I := 0 To ArcCount - 1 Do
            If (MtEff^[I] <> 0) And (ArcEnt[I]^.P1 >= 0) And (ArcEnt[I]^.P3 = MM_DEFLATE) Then K := 2;
        MtAwStr('UPAK'); MtAwB(K);
      End;
  End;
  { entrees gardees : copie brute }
  For I := 0 To ArcCount - 1 Do
  Begin
    If MtErr <> 0 Then Break;
    If MtEff^[I] = 0 Then Continue;
    E := ArcEnt[I];
    If E^.P1 < 0 Then Continue;
    ArcProgName := E^.Name;
    Case Fmt Of
      AF_ZIP : MtZipCopy(I);
      AF_ZOO : MtZooCopy(I);
    Else
      If MtXC^[I] > E^.P1 Then
      Begin
        MtInStart(MtArcH, E^.P1, MtXC^[I] - E^.P1);
        MtCopyRaw(MtXC^[I] - E^.P1);
      End;
    End;
    Inc(ArcProgFiles);
  End;
  { nouveaux elements }
  For I := 0 To MtAddN - 1 Do
  Begin
    If MtErr <> 0 Then Break;
    If MtAdd^[I].IsDir And Not MtFmtDirs(Fmt) Then Continue;
    ArcProgName := MtAdd^[I].Name;
    Case Fmt Of
      AF_ZIP : MtZipPut(MtAdd^[I]);
      AF_ARJ : MtArjPut(MtAdd^[I]);
      AF_LZH : MtLzhPut(MtAdd^[I]);
      AF_ARC : MtArcPut(MtAdd^[I]);
      AF_ZOO : MtZooPut(MtAdd^[I]);
      AF_TAR, AF_TGZ, AF_TBZ : MtTarPut(MtAdd^[I]);
      AF_PAK : MtPakPut(MtAdd^[I]);
    End;
    Inc(ArcProgFiles);
  End;
  { fin d'archive }
  If MtErr = 0 Then
    Case Fmt Of
      AF_ZIP : MtZipEnd;
      AF_ARJ : Begin MtAwB($60); MtAwB($EA); MtAw16(0); End;
      AF_LZH : MtAwB(0);
      AF_ARC : Begin MtAwB($1A); MtAwB(0); End;
      AF_ZOO : MtZooEnd;
      AF_TAR, AF_TGZ, AF_TBZ : For K := 1 To 1024 Do MtAwB(0);
      AF_PAK : MtAwB(Ord('E'));
    End;
  MtAwFlush;
  FClose(OutH);
  If Fmt = AF_ZIP Then
    If MtZW <> Nil Then FreeMem(MtZW, SizeOf(TMtZWArr));
  MtZW := Nil;
End;

{ ecrit l'archive dans un temporaire puis remplace Target }
Function MtRewrite(Const Target : String; Fmt, Level : LongInt) : LongInt;
Var Tmp, TarTmp, Dir : String; I, OutH : LongInt; A : TMtAdd;
Begin
  MtErr := 0;
  MtWLevel := Level;
  MtWTarget := Target;
  Dir := MtDirName(Target);
  Tmp := MtTempName(Dir, '.$$$');
  { progression }
  ArcProgDone := 0; ArcProgTotal := 0; ArcProgFiles := 0; ArcProgFileTotal := 0;
  For I := 0 To ArcCount - 1 Do
    If (MtEff^[I] <> 0) And (ArcEnt[I]^.P1 >= 0) Then
    Begin
      Inc(ArcProgTotal, ArcEnt[I]^.&Packed);
      Inc(ArcProgFileTotal);
    End;
  For I := 0 To MtAddN - 1 Do
  Begin
    Inc(ArcProgTotal, MtAdd^[I].Size);
    Inc(ArcProgFileTotal);
  End;
  If ArcIsSingle(Fmt) Then
  Begin
    OutH := FCreate(Tmp);
    If OutH < 0 Then MtErr := AE_WRITE
    Else
    Begin
      MtAwStart(OutH);
      ArcProgName := MtAdd^[0].Name;
      MtSinglePut(Fmt, MtAdd^[0]);
      MtAwFlush;
      FClose(OutH);
    End;
  End
  Else If (Fmt = AF_TGZ) Or (Fmt = AF_TBZ) Then
  Begin
    TarTmp := MtTempName(MtTempDir, '.TAR');
    MtWriteMulti(TarTmp, Fmt);
    If MtErr = 0 Then
    Begin
      Inc(ArcProgTotal, ArcProgTotal);
      OutH := FCreate(Tmp);
      If OutH < 0 Then MtErr := AE_WRITE
      Else
      Begin
        MtAwStart(OutH);
        A.Src := TarTmp;
        A.Name := MtStripExt(MtBaseName(Target)) + '.tar';
        A.IsDir := False;
        FInfo(TarTmp, A.Size, A.Time, A.Attr);
        MtSinglePut(Fmt, A);
        MtAwFlush;
        FClose(OutH);
      End;
    End;
    FDelete(TarTmp);
  End
  Else MtWriteMulti(Tmp, Fmt);
  If MtErr <> 0 Then
  Begin
    FDelete(Tmp);
    MtRewrite := MtErr;
    Exit;
  End;
  { remplacer l'archive }
  ArcClose;
  If FExists(Target) Then
  Begin
    FSetInfo(Target, 0, $20);
    If Not FDelete(Target) Then
    Begin
      FDelete(Tmp);
      ArcErrName := Target;
      MtRewrite := AE_WRITE;
      Exit;
    End;
  End;
  If Not FRename(Tmp, Target) Then
  Begin
    ArcErrName := Target;
    MtRewrite := AE_WRITE;
    Exit;
  End;
  MtRewrite := 0;
End;

Function ArcDeleteSel : LongInt;
Var I, N, R, R2 : LongInt; Fn : String;
Begin
  MtInit;
  ArcDeleteSel := AE_OPEN;
  If MtArcH < 0 Then Exit;
  ArcDeleteSel := AE_READONLY;
  If Not ArcCanWrite(ArcFormat) Or MtFull Then Exit;
  ArcDeleteSel := AE_SINGLE;
  If ArcIsSingle(ArcFormat) Then Exit;
  N := MtComputeEff(False);
  ArcDeleteSel := 0;
  If N = 0 Then Exit;
  For I := 0 To ArcCount - 1 Do
    If (MtEff^[I] <> 0) Or (ArcEnt[I]^.P1 < 0) Then MtEff^[I] := 0 Else MtEff^[I] := 1;
  MtAddN := 0;
  GetMem(MtAdd, SizeOf(TMtAdd));
  Fn := ArcFile;
  R := MtRewrite(Fn, ArcFormat, AL_NORMAL);
  FreeMem(MtAdd, SizeOf(TMtAdd));
  MtAdd := Nil;
  R2 := ArcOpen(Fn);
  If R = 0 Then R := R2;
  ArcDeleteSel := R;
End;

Function ArcAdd(Const ArchiveName : String; Fmt, Level : LongInt) : LongInt;
Var I, J, R : LongInt; HaveOld, Ok : Boolean;
Begin
  MtInit;
  ArcErrName := '';
  HaveOld := FExists(ArchiveName);
  If HaveOld Then
  Begin
    R := ArcOpen(ArchiveName);
    If R <> 0 Then
    Begin
      ArcClose;
      ArcAdd := R;
      Exit;
    End;
    Fmt := ArcFormat;
  End
  Else ArcClose;
  If Not ArcCanWrite(Fmt) Then
  Begin
    ArcClose;
    ArcAdd := AE_READONLY;
    Exit;
  End;
  GetMem(MtAdd, SizeOf(TMtAddArr));
  If MtAdd = Nil Then
  Begin
    ArcClose;
    ArcAdd := AE_MEM;
    Exit;
  End;
  MtWTarget := ArchiveName;
  Ok := MtBuildAdd;
  R := 0;
  If Not Ok Then R := AE_NOTFOUND
  Else If MtAddN = 0 Then R := AE_NOTFOUND
  Else If ArcIsSingle(Fmt) And ((MtAddN <> 1) Or MtAdd^[0].IsDir) Then R := AE_SINGLE;
  If R = 0 Then
  Begin
    For I := 0 To ArcCount - 1 Do
      If ArcEnt[I]^.P1 >= 0 Then MtEff^[I] := 1 Else MtEff^[I] := 0;
    If ArcIsSingle(Fmt) Then
      For I := 0 To ArcCount - 1 Do MtEff^[I] := 0;
    For I := 0 To MtAddN - 1 Do
    Begin
      J := MtFindName(MtAdd^[I].Name);
      If J >= 0 Then MtEff^[J] := 0;
    End;
    R := MtRewrite(ArchiveName, Fmt, Level);
  End;
  ArcClose;
  FreeMem(MtAdd, SizeOf(TMtAddArr));
  MtAdd := Nil;
  ArcAdd := R;
End;

{ ===== MOTEUR : FIN ===== }
{ ===== LIGNE DE COMMANDE : DEBUT ===== }

{ ---------------------------------------------------------------------
  Mode ligne de commande et essai automatique
    ARCHIVE /L archive                         catalogue
    ARCHIVE /X archive [dest] [/E] [/O]        extraction (/E : sans les
                                               chemins, /O : remplacer)
    ARCHIVE /T archive                         essai (CRC)
    ARCHIVE /A archive [/F:fmt] [/N:0..3] [/P:mdp] fichiers...
    ARCHIVE /D archive noms...                 suppression
    ARCHIVE /TEST                              essai de tous les formats
  Sous OS2-Zero, la sortie va sur COM1 et dans C:\ARCHIVE.LOG ; sous
  Linux (Free Pascal), sur la sortie standard.
  --------------------------------------------------------------------- }

Var
  CliExit : LongInt;
  CliLogH : LongInt;
  CliArg : Array[0..63] Of String;
  CliArgN : LongInt;
  CliOptE, CliOptO : Boolean;
  CliOptF, CliOptN : LongInt;
  CliOk, CliBad : LongInt;
  CliDir : String;

{$IFDEF OS2PC}
Procedure CliCom(S : String);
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
{$ELSE}
{ page de code 850 -> UTF-8 pour le terminal Linux ; les noms lus dans
  les archives sont deja en UTF-8 sous Linux : une suite UTF-8 valide est
  recopiee telle quelle }
Function CliUtf8(Const S : String) : String;
Var T : String; K, C, N, J : LongInt; Ok : Boolean;
Begin
  T := ''; K := 1;
  While K <= Length(S) Do
  Begin
    C := Ord(S[K]);
    If C < 128 Then Begin T := T + S[K]; Inc(K); Continue; End;
    N := 0;
    If (C And $E0) = $C0 Then N := 1
    Else If (C And $F0) = $E0 Then N := 2
    Else If (C And $F8) = $F0 Then N := 3;
    Ok := (N > 0) And (K + N <= Length(S));
    If Ok Then
      For J := 1 To N Do
        If (Ord(S[K + J]) And $C0) <> $80 Then Ok := False;
    If Ok Then
    Begin
      T := T + Copy(S, K, N + 1);
      Inc(K, N + 1);
    End
    Else
    Begin
      T := T + MtToUtf8(S[K]);
      Inc(K);
    End;
  End;
  CliUtf8 := T;
End;
{$ENDIF}

Procedure CliOut(Const S : String);
Var Cr : Array[0..1] Of Byte;
Begin
  {$IFDEF OS2PC}
  CliCom(S);
  If CliLogH >= 0 Then
  Begin
    If Length(S) > 0 Then FWrite(CliLogH, @S[1], Length(S));
    Cr[0] := 13; Cr[1] := 10;
    FWrite(CliLogH, @Cr, 2);
  End;
  {$ELSE}
  Cr[0] := 0;
  WriteLn(CliUtf8(S));
  {$ENDIF}
End;

Function CliTicks : LongInt;
Var T : LongInt;
{$IFNDEF OS2PC}
    TV : TTimeVal;
{$ENDIF}
Begin
  {$IFDEF OS2PC}
  T := 0;
  DosQuerySysInfo(14, 14, LongInt(@T), 4);
  {$ELSE}
  fpGetTimeOfDay(@TV, Nil);
  T := LongInt((TV.tv_sec Mod 1000000) * 1000 + TV.tv_usec Div 1000);
  {$ENDIF}
  CliTicks := T;
End;

Function CliPad(Const S : String; N : LongInt) : String;    { a gauche }
Var T : String;
Begin
  T := S;
  While Length(T) < N Do T := ' ' + T;
  CliPad := T;
End;

Function CliPadR(Const S : String; N : LongInt) : String;   { a droite }
Var T : String;
Begin
  T := S;
  While Length(T) < N Do T := T + ' ';
  CliPadR := T;
End;

Function Cli2(N : LongInt) : String;
Begin
  If N < 10 Then Cli2 := '0' + MtNum(N) Else Cli2 := MtNum(N);
End;

Function CliDate(D : LongInt) : String;
Begin
  CliDate := Cli2((D Shr 16) And 31) + '/' + Cli2((D Shr 21) And 15) + '/' + MtNum(1980 + ((D Shr 25) And 127)) +
             ' ' + Cli2((D Shr 11) And 31) + ':' + Cli2((D Shr 5) And 63);
End;

Function CliRatio(PkSz, Size : LongInt) : String;
Var R : LongInt;
Begin
  If Size <= 0 Then Begin CliRatio := '  -'; Exit; End;
  If Size > 20000000 Then R := PkSz Div (Size Div 100)
  Else R := (PkSz * 100) Div Size;
  CliRatio := CliPad(MtNum(R), 3) + ' %';
End;

Function CliSecs(Ms : LongInt) : String;
Begin
  If Ms < 0 Then Ms := 0;
  CliSecs := MtNum(Ms Div 1000) + ',' + Cli2((Ms Mod 1000) Div 10) + ' s';
End;

Function CliIsOpt(Const S : String) : Boolean;
Var U : String;
Begin
  U := MtUp(S);
  CliIsOpt := (U = '/E') Or (U = '/O') Or (Copy(U, 1, 3) = '/F:') Or (Copy(U, 1, 3) = '/N:') Or (Copy(U, 1, 3) = '/P:');
End;

Function CliFmtOf(Const S : String) : LongInt;
Var U : String; F : LongInt;
Begin
  U := MtUp(S);
  If (Length(U) > 0) And (U[1] <> '.') Then U := '.' + U;
  CliFmtOf := AF_NONE;
  If MtEndsWith(U, '.TAR.GZ') Then Begin CliFmtOf := AF_TGZ; Exit; End;
  If MtEndsWith(U, '.TAR.BZ2') Then Begin CliFmtOf := AF_TBZ; Exit; End;
  U := MtExt(U);
  If U = '.LHA' Then U := '.LZH';
  If U = '.TBZ2' Then U := '.TBZ';
  If U = '.LZMA' Then U := '.XZ';
  For F := AF_ZIP To AF_LAST Do
    If ArcFormatExt(F) = U Then CliFmtOf := F;
End;

Procedure CliResult(R : LongInt);
Begin
  If R = 0 Then CliOut('Termin'#130' : ' + ArcErrText(0))
  Else
  Begin
    If ArcErrName <> '' Then CliOut('Erreur : ' + ArcErrText(R) + ' (' + ArcErrName + ')')
    Else CliOut('Erreur : ' + ArcErrText(R));
    CliExit := R;
  End;
End;

{ --- commandes --- }

{ catalogue lu en partie (archive endommagee, trop d'entrees) }
Procedure CliOpenWarn(R : LongInt);
Begin
  If (R <> 0) And (ArcCount > 0) Then
    If ArcErrName <> '' Then CliOut('Attention : ' + ArcErrText(R) + ' (' + ArcErrName + ')')
    Else CliOut('Attention : ' + ArcErrText(R));
End;

Procedure CliList;
Var R, I, NF, TS, TP : LongInt; E : PArcEnt; S : String;
Begin
  R := ArcOpen(CliArg[0]);
  If ArcCount = 0 Then Begin CliResult(R); Exit; End;
  CliOut('Archive ' + CliArg[0] + ' (' + ArcFormatName(ArcFormat) + ')');
  If ArcComment <> '' Then CliOut('Commentaire : ' + ArcComment);
  CliOut('    Taille   Compr.  Taux  M'#130'thode       Date             Nom');
  NF := 0; TS := 0; TP := 0;
  For I := 0 To ArcCount - 1 Do
  Begin
    E := ArcEnt[I];
    If E^.IsDir Then S := CliPad('<REP>', 10) + CliPad('', 9) + '      '
    Else
    Begin
      S := CliPad(MtNum(E^.Size), 10) + CliPad(MtNum(E^.&Packed), 9) + ' ' + CliRatio(E^.&Packed, E^.Size);
      Inc(NF); Inc(TS, E^.Size); Inc(TP, E^.&Packed);
    End;
    If E^.Crypted Then S := S + '*' Else S := S + ' ';
    S := S + CliPadR(E^.Method, 13) + CliDate(E^.DosTime) + '  ' + E^.Name;
    CliOut(S);
  End;
  CliOut(CliPad(MtNum(TS), 10) + CliPad(MtNum(TP), 9) + ' ' + CliRatio(TP, TS) + '  ' + MtNum(NF) + ' fichier(s), ' +
         MtNum(ArcCount) + ' entr'#130'e(s)');
  CliResult(R);
  ArcClose;
End;

Procedure CliExtract;
Var R, R0, I : LongInt; D : String;
Begin
  R := ArcOpen(CliArg[0]);
  If ArcCount = 0 Then Begin CliResult(R); Exit; End;
  CliOpenWarn(R);
  R0 := R;
  If CliArgN > 1 Then D := CliArg[1] Else D := '.';
  For I := 0 To ArcCount - 1 Do ArcSel[I] := 1;
  R := ArcExtractSel(D, Not CliOptE, CliOptO, '');
  If (R = 0) And (R0 <> 0) Then R := R0;
  CliOut(MtNum(ArcProgFiles) + ' fichier(s) extrait(s) vers ' + D);
  CliResult(R);
  ArcClose;
End;

Procedure CliTest;
Var R, I, Bad, Res, N : LongInt; E : PArcEnt;
Begin
  R := ArcOpen(CliArg[0]);
  If ArcCount = 0 Then Begin CliResult(R); Exit; End;
  CliOut('Essai de ' + CliArg[0] + ' (' + ArcFormatName(ArcFormat) + ')');
  CliOpenWarn(R);
  Bad := 0; Res := R; N := 0;
  For I := 0 To ArcCount - 1 Do
  Begin
    E := ArcEnt[I];
    If E^.IsDir Or (E^.P3 = MM_LINK) Then Continue;
    R := MtExtractEnt(I, -1);
    Inc(N);
    If R = 0 Then CliOut('  OK     ' + CliPadR(E^.Method, 12) + E^.Name)
    Else
    Begin
      CliOut('  ECHEC  ' + CliPadR(E^.Method, 12) + E^.Name + ' : ' + ArcErrText(R));
      Inc(Bad);
      If Res = 0 Then Res := R;
    End;
  End;
  CliOut(MtNum(N) + ' fichier(s) essay'#130'(s), ' + MtNum(Bad) + ' erreur(s)');
  CliResult(Res);
  ArcClose;
End;

Procedure CliAddCmd;
Var R, I, F : LongInt;
Begin
  If CliArgN < 2 Then Begin CliOut('Aucun fichier '#133' ajouter'); CliExit := 1; Exit; End;
  F := CliOptF;
  If F = AF_NONE Then F := CliFmtOf(CliArg[0]);
  If F = AF_NONE Then F := AF_ZIP;
  ArcAddCount := 0;
  For I := 1 To CliArgN - 1 Do
    If ArcAddCount < ArcMaxAdd Then
    Begin
      ArcAddList[ArcAddCount] := CliArg[I];
      Inc(ArcAddCount);
    End;
  ArcAddBase := ''; ArcAddPrefix := '';
  R := ArcAdd(CliArg[0], F, CliOptN);
  If R = 0 Then CliOut(MtNum(ArcProgFileTotal) + ' '#130'l'#130'ment(s) dans ' + CliArg[0] + ' (' + ArcFormatName(F) + ')');
  CliResult(R);
End;

Procedure CliDelete;
Var R, I, J, N : LongInt;
Begin
  R := ArcOpen(CliArg[0]);
  If ArcCount = 0 Then Begin CliResult(R); Exit; End;
  N := 0;
  For I := 1 To CliArgN - 1 Do
  Begin
    J := MtFindName(MtCleanName(CliArg[I]));
    If J >= 0 Then Begin ArcSel[J] := 1; Inc(N); End
    Else CliOut('Introuvable : ' + CliArg[I]);
  End;
  R := ArcDeleteSel;
  If R = 0 Then CliOut(MtNum(N) + ' entr'#130'e(s) supprim'#130'e(s)');
  CliResult(R);
  ArcClose;
End;

{ ---------------------------------------------------------------------
  /TEST : essai de tous les formats ecrits par le moteur
  --------------------------------------------------------------------- }

Procedure CliRmTree(Const Dir : String; Depth : LongInt);
Var F : TMtFind; S : String;
Begin
  If Depth > 16 Then Exit;
  If MtFindFirst(Dir, F) Then
  Begin
    Repeat
      S := MtJoin(Dir, F.Name);
      If F.IsDir Then
      Begin
        CliRmTree(S, Depth + 1);
        FRmDir(S);
      End
      Else
      Begin
        FSetInfo(S, 0, $20);
        FDelete(S);
      End;
    Until Not MtFindNext(F);
    MtFindClose(F);
  End;
End;

Procedure CliMakeFile(Const N : String; Kind, Size : LongInt);
Const
  W : Array[0..15] Of String[12] = ('archive', 'fichier', 'compression', 'OS2-Zero', 'donn'#130'es', 'arbre',
    'Huffman', 'fen'#136'tre', 'bloc', 'syst'#138'me', 'disque', 'Pascal', 'catalogue', 'octet', 'm'#130'thode', 'r'#130'pertoire');
Var H, P, K, L, Ln : LongInt; B : PMtBytes; S : String;
Begin
  GetMem(B, Size + 300);
  P := 0; Ln := 0;
  While P < Size Do
  Begin
    Case Kind Of
      0 : S := 'Ligne ' + MtNum(Ln) + ' : Le vif renard brun saute par-dessus le chien paresseux.'#13#10;
      1 : Begin S := ''; For K := 1 To 64 Do S := S + Chr(MtRandom And 255); End;
    Else
      S := '';
      For K := 1 To 1 + (MtRandom Mod 12) Do S := S + W[MtRandom And 15] + ' ';
      If (Ln Mod 7) = 0 Then S := S + MtNum(MtRandom * 7) + ' ';
      S := S + #13#10;
    End;
    Inc(Ln);
    L := Length(S);
    If P + L > Size Then L := Size - P;
    For K := 1 To L Do B^[P + K - 1] := Ord(S[K]);
    Inc(P, L);
  End;
  H := FCreate(N);
  If Size > 0 Then FWrite(H, B, Size);
  FClose(H);
  FreeMem(B, Size + 300);
End;

Function CliSame(Const A, B : String) : Boolean;
Var H1, H2, N1, N2, K : LongInt; P1, P2 : PMtBytes; Ok : Boolean;
Begin
  CliSame := False;
  H1 := FOpenRead(A);
  H2 := FOpenRead(B);
  If (H1 < 0) Or (H2 < 0) Then
  Begin
    FClose(H1); FClose(H2);
    Exit;
  End;
  GetMem(P1, 65536); GetMem(P2, 65536);
  Ok := True;
  Repeat
    N1 := FRead(H1, P1, 65536);
    N2 := FRead(H2, P2, 65536);
    If N1 <> N2 Then Ok := False
    Else
      For K := 0 To N1 - 1 Do
        If P1^[K] <> P2^[K] Then Begin Ok := False; Break; End;
  Until (N1 <= 0) Or Not Ok;
  FreeMem(P1, 65536); FreeMem(P2, 65536);
  FClose(H1); FClose(H2);
  CliSame := Ok;
End;

Function CliFSize(Const N : String) : LongInt;
Var S, T, A : LongInt;
Begin
  If FInfo(N, S, T, A) Then CliFSize := S Else CliFSize := -1;
End;

Procedure CliStep(Const Fmt, Step : String; Ok : Boolean; Const Info : String);
Var S : String;
Begin
  If Ok Then S := 'OK   ' Else S := 'ECHEC';
  CliOut(CliPadR(Fmt, 10) + CliPadR(Step, 22) + S + ' ' + Info);
  If Ok Then Inc(CliOk) Else Inc(CliBad);
End;

Const
  CliNF = 5;
  CliFiles : Array[1..CliNF] Of String[20] = ('texte.txt', 'binaire.bin', 'vide.txt', 'gros.dat', 'sous\note.txt');

Function CliExpect(Fmt, K : LongInt) : String;
Begin
  If Fmt = AF_ARC Then CliExpect := MtName83(MtBaseName(CliFiles[K]))
  Else CliExpect := 'SRC\' + CliFiles[K];
End;

{ extrait tout vers Out et compare avec la source ; Mask : fichiers attendus }
Function CliCheck(Fmt : LongInt; Const Out : String; Mask : LongInt; Var Info : String) : Boolean;
Var K, R, I : LongInt; Ok : Boolean;
Begin
  CliRmTree(Out, 0);
  FRmDir(Out);
  For I := 0 To ArcCount - 1 Do ArcSel[I] := 1;
  R := ArcExtractSel(Out, True, True, '');
  Ok := R = 0;
  Info := '';
  If Not Ok Then Info := ArcErrText(R) + ' ' + ArcErrName;
  For K := 1 To CliNF Do
    If Ok And ((Mask And (1 Shl K)) <> 0) Then
      If Not CliSame(MtJoin(CliDir, 'SRC\' + CliFiles[K]), MtJoin(Out, CliExpect(Fmt, K))) Then
      Begin
        Ok := False;
        Info := 'diff'#130'rence : ' + CliFiles[K];
      End;
  CliCheck := Ok;
End;

Procedure CliTestMulti(Fmt, Level : LongInt; Const Tag : String; Full : Boolean);
Var Arch, Out, Info, Nm : String; R, T, N, I, Src, Asz : LongInt; Ok : Boolean;
Begin
  Arch := MtJoin(CliDir, 'TEST' + MtNum(Level) + ArcFormatExt(Fmt));
  Out := MtJoin(CliDir, 'OUT');
  FSetInfo(Arch, 0, $20);
  FDelete(Arch);
  Src := 0;
  For I := 1 To CliNF Do Inc(Src, CliFSize(MtJoin(CliDir, 'SRC\' + CliFiles[I])));
  { 1. creation }
  ArcAddCount := 1;
  ArcAddList[0] := MtJoin(CliDir, 'SRC');
  ArcAddBase := CliDir; ArcAddPrefix := '';
  T := CliTicks;
  R := ArcAdd(Arch, Fmt, Level);
  T := CliTicks - T;
  Asz := CliFSize(Arch);
  CliStep(Tag, 'cr'#130'ation', R = 0, MtNum(Src) + ' -> ' + MtNum(Asz) + ' octets (' + CliRatio(Asz, Src) + ') en ' +
          CliSecs(T) + ' ' + ArcErrText(R));
  If R <> 0 Then Exit;
  { 2. ouverture }
  R := ArcOpen(Arch);
  N := ArcCount;
  CliStep(Tag, 'ouverture', (R = 0) And (N >= CliNF), MtNum(N) + ' entr'#130'es');
  If R <> 0 Then Exit;
  { 3. essai }
  T := CliTicks;
  R := ArcTestSel;
  CliStep(Tag, 'essai (CRC)', (R = 0) And (ArcTestBad = 0), CliSecs(CliTicks - T) + ' ' + ArcErrText(R) + ' ' + ArcErrName);
  { 4. extraction et comparaison }
  T := CliTicks;
  Ok := CliCheck(Fmt, Out, $3E, Info);
  CliStep(Tag, 'extraction + compar.', Ok, CliSecs(CliTicks - T) + ' ' + Info);
  ArcClose;
  If Not Full Then Exit;
  { 5. ajout d'un fichier }
  ArcAddCount := 1;
  ArcAddList[0] := MtJoin(CliDir, 'ajout.txt');
  ArcAddBase := CliDir; ArcAddPrefix := '';
  R := ArcAdd(Arch, Fmt, Level);
  If R = 0 Then R := ArcOpen(Arch);
  If Fmt = AF_ARC Then Nm := 'AJOUT.TXT' Else Nm := 'ajout.txt';
  CliStep(Tag, 'ajout', (R = 0) And (ArcCount = N + 1) And (MtFindName(Nm) >= 0),
          MtNum(ArcCount) + ' entr'#130'es ' + ArcErrText(R));
  N := ArcCount;
  { 6. suppression }
  If Fmt = AF_ARC Then Nm := 'BINAIRE.BIN' Else Nm := 'SRC\binaire.bin';
  For I := 0 To ArcCount - 1 Do ArcSel[I] := 0;
  I := MtFindName(Nm);
  If I >= 0 Then ArcSel[I] := 1;
  R := ArcDeleteSel;
  CliStep(Tag, 'suppression', (I >= 0) And (R = 0) And (ArcCount = N - 1) And (MtFindName(Nm) < 0),
          MtNum(ArcCount) + ' entr'#130'es ' + ArcErrText(R));
  { 7. nouvel essai et verification }
  R := ArcTestSel;
  Ok := CliCheck(Fmt, Out, $3A, Info);
  If Ok Then
    If Fmt = AF_ARC Then Ok := CliSame(MtJoin(CliDir, 'ajout.txt'), MtJoin(Out, 'AJOUT.TXT'))
    Else Ok := CliSame(MtJoin(CliDir, 'ajout.txt'), MtJoin(Out, 'ajout.txt'));
  CliStep(Tag, 'essai final', (R = 0) And (ArcTestBad = 0) And Ok, ArcErrText(R) + ' ' + Info);
  ArcClose;
End;

Procedure CliTestSingle(Fmt, Level : LongInt; Const Tag : String);
Var Arch, Out, Src, Info : String; R, T, Asz, Ssz : LongInt; Ok : Boolean;
Begin
  Arch := MtJoin(CliDir, 'TEST' + MtNum(Level) + ArcFormatExt(Fmt));
  Out := MtJoin(CliDir, 'OUT');
  Src := MtJoin(CliDir, 'SRC\gros.dat');
  FDelete(Arch);
  ArcAddCount := 1; ArcAddList[0] := Src;
  ArcAddBase := MtJoin(CliDir, 'SRC'); ArcAddPrefix := '';
  T := CliTicks;
  R := ArcAdd(Arch, Fmt, Level);
  T := CliTicks - T;
  Asz := CliFSize(Arch); Ssz := CliFSize(Src);
  CliStep(Tag, 'cr'#130'ation', R = 0, MtNum(Ssz) + ' -> ' + MtNum(Asz) + ' octets (' + CliRatio(Asz, Ssz) + ') en ' +
          CliSecs(T) + ' ' + ArcErrText(R));
  If R <> 0 Then Exit;
  R := ArcOpen(Arch);
  CliStep(Tag, 'ouverture', (R = 0) And (ArcCount = 1), '1 entr'#130'e : ' + ArcEnt[0]^.Name);
  If R <> 0 Then Exit;
  T := CliTicks;
  R := ArcTestSel;
  CliStep(Tag, 'essai (CRC)', (R = 0) And (ArcTestBad = 0), CliSecs(CliTicks - T) + ' ' + ArcErrText(R));
  CliRmTree(Out, 0);
  FRmDir(Out);
  ArcSel[0] := 1;
  R := ArcExtractSel(Out, True, True, '');
  Ok := (R = 0) And CliSame(Src, MtJoin(Out, ArcEnt[0]^.Name));
  Info := ArcErrText(R);
  CliStep(Tag, 'extraction + compar.', Ok, Info);
  ArcClose;
End;

Procedure CliSelfTest;
Var T0, R : LongInt; Arch, Info : String;
Begin
  {$IFDEF OS2PC}
  CliDir := 'C:\TEMP\ARCTEST';
  {$ELSE}
  CliDir := 'arctest';
  {$ENDIF}
  CliOk := 0; CliBad := 0;
  T0 := CliTicks;
  CliOut('Essai automatique du moteur d''ARCHIVE dans ' + CliDir);
  MtMakePath(CliDir);
  CliRmTree(CliDir, 0);
  MtMakePath(MtJoin(CliDir, 'SRC\sous'));
  MtSeed := 4321;
  CliMakeFile(MtJoin(CliDir, 'SRC\texte.txt'), 0, 40000);
  CliMakeFile(MtJoin(CliDir, 'SRC\binaire.bin'), 1, 20000);
  CliMakeFile(MtJoin(CliDir, 'SRC\vide.txt'), 0, 0);
  CliMakeFile(MtJoin(CliDir, 'SRC\gros.dat'), 2, 300000);
  CliMakeFile(MtJoin(CliDir, 'SRC\sous\note.txt'), 0, 500);
  CliMakeFile(MtJoin(CliDir, 'ajout.txt'), 2, 3000);
  CliOut('Fichiers d''essai : texte 40000, binaire 20000, vide, gros 300000, sous\note 500 octets');
  CliTestMulti(AF_ZIP, AL_NORMAL, 'ZIP', True);
  CliTestMulti(AF_ARJ, AL_NORMAL, 'ARJ', True);
  CliTestMulti(AF_LZH, AL_NORMAL, 'LZH', True);
  CliTestMulti(AF_ARC, AL_NORMAL, 'ARC', True);
  CliTestMulti(AF_ZOO, AL_NORMAL, 'ZOO', True);
  CliTestMulti(AF_TAR, AL_NORMAL, 'TAR', True);
  CliTestMulti(AF_TGZ, AL_NORMAL, 'TAR.GZ', True);
  CliTestMulti(AF_TBZ, AL_NORMAL, 'TAR.BZ2', True);
  CliTestMulti(AF_PAK, AL_NORMAL, 'PAK', True);
  CliTestSingle(AF_GZ, AL_NORMAL, 'GZIP');
  CliTestSingle(AF_BZ2, AL_NORMAL, 'BZIP2');
  CliTestSingle(AF_Z, AL_NORMAL, 'COMPRESS');
  CliTestSingle(AF_XZ, AL_NORMAL, 'XZ');
  CliOut('Variantes (niveaux et m'#130'thodes) :');
  CliTestMulti(AF_ZIP, AL_STORE, 'ZIP n0', False);
  CliTestMulti(AF_ZIP, AL_FAST, 'ZIP n1', False);
  CliTestMulti(AF_ZIP, AL_MAX, 'ZIP n3', False);
  CliTestMulti(AF_ARJ, AL_FAST, 'ARJ m4', False);
  CliTestMulti(AF_ARJ, AL_STORE, 'ARJ m0', False);
  CliTestMulti(AF_LZH, AL_MAX, 'LZH lh7', False);
  CliTestMulti(AF_LZH, AL_STORE, 'LZH lh0', False);
  CliTestMulti(AF_ARC, AL_STORE, 'ARC m2', False);
  CliTestMulti(AF_ZOO, AL_FAST, 'ZOO LZW', False);
  CliTestSingle(AF_GZ, AL_MAX, 'GZIP n3');
  CliTestSingle(AF_BZ2, AL_FAST, 'BZIP2 n1');
  CliTestSingle(AF_Z, AL_FAST, 'Z 12 bits');
  CliTestSingle(AF_XZ, AL_FAST, 'XZ n1');
  { ZIP chiffre }
  ArcPassword := 'Secret-1';
  CliTestMulti(AF_ZIP, AL_NORMAL + 4, 'ZIP mdp', False);
  Arch := MtJoin(CliDir, 'TEST6.ZIP');
  ArcPassword := 'mauvais';
  R := ArcOpen(Arch);
  If R = 0 Then R := ArcTestSel;
  CliStep('ZIP mdp', 'mauvais mot de passe', R = AE_PASSWORD, ArcErrText(R));
  ArcClose;
  ArcPassword := '';
  R := ArcOpen(Arch);
  If R = 0 Then R := ArcTestSel;
  CliStep('ZIP mdp', 'sans mot de passe', R = AE_PASSWORD, ArcErrText(R));
  ArcClose;
  Info := '';
  CliOut(MtNum(CliOk) + ' '#130'tape(s) r'#130'ussie(s), ' + MtNum(CliBad) + ' '#130'chec(s), dur'#130'e ' +
         CliSecs(CliTicks - T0));
  If CliBad = 0 Then CliExit := 0 Else CliExit := 1;
End;

Function CliMain : Boolean;
Var I : LongInt; Cmd, S, U : String; HasSlash : Boolean;
Begin
  CliMain := False;
  CliExit := 0;
  HasSlash := False;
  For I := 1 To ParamCount Do
    If Copy(ParamStr(I), 1, 1) = '/' Then HasSlash := True;
  If Not HasSlash Then Exit;
  { /ADD, /EXTRACT, /HERE et /CHECK : commandes de l'interface (menu
    contextuel de l'Explorateur), traitees par PmMain }
  U := ParamStr(1);
  For I := 1 To Length(U) Do U[I] := UpCase(U[I]);
  If (U = '/ADD') Or (U = '/EXTRACT') Or (U = '/HERE') Or (U = '/CHECK') Then Exit;
  CliMain := True;
  MtInit;
  CliLogH := -1;
  {$IFDEF OS2PC}
  CliLogH := FCreate('C:\ARCHIVE.LOG');
  {$ENDIF}
  Cmd := MtUp(ParamStr(1));
  CliArgN := 0; CliOptE := False; CliOptO := False; CliOptF := AF_NONE; CliOptN := AL_NORMAL;
  ArcPassword := '';
  For I := 2 To ParamCount Do
  Begin
    S := ParamStr(I);
    U := MtUp(S);
    If CliIsOpt(S) Then
    Begin
      If U = '/E' Then CliOptE := True
      Else If U = '/O' Then CliOptO := True
      Else If Copy(U, 1, 3) = '/F:' Then CliOptF := CliFmtOf(Copy(S, 4, 255))
      Else If Copy(U, 1, 3) = '/N:' Then
      Begin
        CliOptN := Ord(S[4]) - Ord('0');
        If (CliOptN < 0) Or (CliOptN > 3) Then CliOptN := AL_NORMAL;
      End
      Else If Copy(U, 1, 3) = '/P:' Then ArcPassword := Copy(S, 4, 255);
    End
    Else If CliArgN < 64 Then
    Begin
      CliArg[CliArgN] := S;
      Inc(CliArgN);
    End;
  End;
  If Cmd = '/TEST' Then CliSelfTest
  Else If (CliArgN < 1) Or ((Cmd <> '/L') And (Cmd <> '/X') And (Cmd <> '/T') And (Cmd <> '/A') And (Cmd <> '/D')) Then
  Begin
    CliOut('ARCHIVE - Archive compress'#130' d''OS2-Zero');
    CliOut('  ARCHIVE /L archive                    catalogue');
    CliOut('  ARCHIVE /X archive [dest] [/E] [/O]   extraction (/E sans chemins, /O remplacer)');
    CliOut('  ARCHIVE /T archive                    essai (CRC)');
    CliOut('  ARCHIVE /A archive [/F:fmt] [/N:0..3] [/P:mdp] fichiers...');
    CliOut('  ARCHIVE /D archive noms...            suppression');
    CliOut('  ARCHIVE /TEST                         essai de tous les formats');
    CliOut('  Formats : ZIP ARJ LZH ARC ZOO GZ TAR TGZ TBZ BZ2 Z XZ PAK (lecture : CPIO)');
    CliExit := 1;
  End
  Else If Cmd = '/L' Then CliList
  Else If Cmd = '/X' Then CliExtract
  Else If Cmd = '/T' Then CliTest
  Else If Cmd = '/A' Then CliAddCmd
  Else If Cmd = '/D' Then CliDelete;
  If CliLogH >= 0 Then FClose(CliLogH);
  CliLogH := -1;
End;

{ ===== LIGNE DE COMMANDE : FIN ===== }
{ ===== INTERFACE : DEBUT ===== }

{$IFDEF OS2PC}

{ ==================================================================== }
{ Interface de Presentation Manager                                     }
{ ==================================================================== }
{ Les noms propres a l'interface commencent souvent par U (utilitaires)
  pour ne pas rencontrer ceux du moteur. }

Const
  WM_SIZE = $0007; WM_COMMAND = $0020; WM_PAINT = $0023; WM_TIMER = $0024;
  WM_CLOSE = $0029; WM_QUIT = $002A; WM_CONTROL = $0030; WM_VSCROLL = $0031; WM_CHAR = $007A;
  WM_MOUSEMOVE = $0070; WM_BUTTON1DOWN = $0071; WM_BUTTON1UP = $0072; WM_BUTTON1DBLCLK = $0073;
  WM_BUTTON2DOWN = $0074;
  FCF_TITLEBAR = 1; FCF_SYSMENU = 2; FCF_SIZEBORDER = 8; FCF_MINBUTTON = $10; FCF_MAXBUTTON = $20;
  FCF_DLGBORDER = $100; FCF_TASKLIST = $800;
  HWND_DESKTOP = 1; HWND_TOP = 3;
  SWP_SIZE = 1; SWP_MOVE = 2; SWP_ZORDER = 4; SWP_SHOW = 8; SWP_HIDE = $10; SWP_ACTIVATE = $80;
  SV_CXSCREEN = 20; SV_CYSCREEN = 21;
  MIS_TEXT = 1; MIS_SEPARATOR = 4; MIS_SUBMENU = $10;
  MIA_CHECKED = $2000; MIA_DISABLED = $4000; MM_SETITEMATTR = $0192;
  MB_OK = 0; MB_OKCANCEL = 1; MB_YESNOCANCEL = 5; MB_YESNO = 4; MB_QUERY = $10; MB_WARNING = $20;
  MB_INFORMATION = $30; MB_ERROR = $40; MB_MOVEABLE = $4000; MBID_OK = 1; MBID_CANCEL = 2; MBID_YES = 6;
  MBID_NO = 7; WM_USER = $1000;
  KC_CHAR = 1; KC_VIRTUALKEY = 2; KC_SHIFT = 8; KC_CTRL = $10; KC_ALT = $20; KC_KEYUP = $40;
  VK_BACKSPACE = $05; VK_TAB = $06; VK_NEWLINE = $08; VK_SHIFTK = $09; VK_CTRLK = $0A; VK_ESC = $0F;
  VK_SPACE = $10; VK_PAGEUP = $11; VK_PAGEDOWN = $12; VK_END = $13; VK_HOME = $14; VK_LEFT = $15; VK_UP = $16;
  VK_RIGHT = $17; VK_DOWN = $18; VK_INSERT = $1A; VK_DELETE = $1B; VK_ENTER = $1E;
  VK_F1 = $20; VK_F3 = $22; VK_F5 = $24; VK_F6 = $25; VK_F10 = $29;
  CLR_WHITE = -2; CLR_BLACK = -1; CLR_BLUE = 1; CLR_RED = 2; CLR_DARKGRAY = 8; CLR_DARKBLUE = 9;
  CLR_DARKGREEN = 12; CLR_PALEGRAY = 15; CLR_GREEN = 4; CLR_YELLOW = 6;
  WC_COMBOBOX = $FFFF0002; WC_BUTTON = $FFFF0003; WC_STATIC = $FFFF0005; WC_ENTRYFIELD = $FFFF0006;
  WC_LISTBOX = $FFFF0007; WC_SCROLLBAR = $FFFF0008;
  WS_VISIBLE = $80000000; WS_TABSTOP = $00020000; WS_GROUP = $00010000;
  BS_PUSHBUTTON = 0; BS_AUTOCHECKBOX = 2; BS_AUTORADIOBUTTON = 4; BS_DEFAULT = $0400;
  SS_TEXT = 1; DT_VCENTER = $0400;
  ES_AUTOSCROLL = 4; ES_MARGIN = 8; ES_UNREADABLE = $80;
  CBS_DROPDOWNLIST = 4; LS_MULTIPLESEL = 1;
  SBS_VERT = 1; SBM_SETSCROLLBAR = $01A0; SBM_SETPOS = $01A1; SBM_SETTHUMBSIZE = $01A6;
  SB_LINEUP = 1; SB_LINEDOWN = 2; SB_PAGEUP = 3; SB_PAGEDOWN = 4; SB_SLIDERTRACK = 5; SB_SLIDERPOSITION = 6;
  EM_SETSEL = $0142; EM_SETTEXTLIMIT = $0143;
  BM_QUERYCHECK = $0124; BM_SETCHECK = $0125; BN_CLICKED = 1; EN_CHANGE = 4;
  LM_INSERTITEM = $0161; LM_SELECTITEM = $0164; LM_QUERYSELECTION = $0165; LM_DELETEALL = $016E;
  LN_SELECT = 1; LN_ENTER = 5; CBN_LBSELECT = 3;
  ID_OK = 1; ID_CANCEL = 2; ID_HELP = 3;

  { couleurs de l'image en memoire (palette d'OS/2) }
  kNoir = 0; kBlanc = 1; kGris = 2; kGrisF = 3; kMarine = 4; kBleu = 5; kRouge = 6; kBordeaux = 7;
  kVertF = 8; kVert = 9; kJaune = 10; kOlive = 11; kCyan = 12; kSarcelle = 13; kRose = 14; kViolet = 15;

  { commandes des menus }
  cmOpenArc = 101; cmNewArc = 102; cmOpenItem = 103; cmProps = 104; cmCloseArc = 105; cmQuit = 106;
  cmSelAll = 111; cmDeselAll = 112; cmInvert = 113; cmSelMask = 114;
  cmRefresh = 121; cmParent = 122; cmRoot = 123; cmDrives = 124;
  cmSortName = 125; cmSortSize = 126; cmSortDate = 127; cmSortType = 128; cmToolbar = 129; cmStatus = 130;
  cmAdd = 141; cmExtract = 142; cmTest = 143; cmCopyTo = 144; cmMoveTo = 145; cmDelete = 146; cmInfo = 147;
  cmExtractHere = 148;
  cmFmtBase = 160;                  { 161..174 : format par defaut AF_* }
  cmLvlBase = 180;                  { 180..183 : niveau }
  cmAskRepl = 190;
  cmHelp = 191; cmFormats = 192; cmKeys = 193; cmAbout = 194;

  { genres d'elements de la liste }
  ikFile = 0; ikDir = 1; ikArc = 2; ikDrive = 3;
  { vues }
  vwDrives = 0; vwFs = 1; vwArc = 2;
  { cles de tri }
  skName = 0; skSize = 1; skDate = 2; skType = 3; skPacked = 4; skRatio = 5; skMethod = 6; skCrc = 7;
  skAttr = 8; skFree = 9;

  MaxIt = 8192;
  RowH = 18; HdrH = 20; SbW = 16;

Type
  TUBytes = Array[0..$3FFFFFFF] Of Byte;
  PUBytes = ^TUBytes;
  PUByte = ^Byte;
  PULong = ^LongInt;
  TItem = Record
    Name : String;
    Size, Packed, DT, Attr, Crc, Ent, Free : LongInt;
    Kind : LongInt;
    Method : String[15];
    Typ : String[15];
    Crypted : Boolean;
    Sel : Boolean;
  End;
  PItem = ^TItem;
  TULongs = Array[0..$3FFFFFF] Of LongInt;
  PULongs = ^TULongs;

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
Function WinQueryWindowRect(H, P : LongInt) : LongInt; External 'PMWIN';
Function WinSetWindowPos(H, HB, X, Y, Cx, Cy, Fl : LongInt) : LongInt; External 'PMWIN';
Function WinCalcFrameRect(H, P, FClient : LongInt) : LongInt; External 'PMWIN';
Function WinQuerySysValue(HD, Ix : LongInt) : LongInt; External 'PMWIN';
Function WinMessageBox(HPar, HOwn, PText, PCap, Id, Fl : LongInt) : LongInt; External 'PMWIN';
Function WinPostMsg(H, Msg, Mp1, Mp2 : LongInt) : LongInt; External 'PMWIN';
Function WinSendMsg(H, Msg, Mp1, Mp2 : LongInt) : LongInt; External 'PMWIN';
Function WinCreateMenu(HPar, P : LongInt) : LongInt; External 'PMWIN';
Function WinPopupMenu(HPar, HOwn, HMenu, X, Y, Id, Fs : LongInt) : LongInt; External 'PMWIN';
Function WinStartTimer(Hab, H, Id, Dt : LongInt) : LongInt; External 'PMWIN';
Function WinStopTimer(Hab, H, Id : LongInt) : LongInt; External 'PMWIN';
Function WinSetFocus(HD, H : LongInt) : LongInt; External 'PMWIN';
Function WinQueryFocus(HD : LongInt) : LongInt; External 'PMWIN';
Function WinEnableWindow(H, En : LongInt) : LongInt; External 'PMWIN';
Function WinShowWindow(H, Show : LongInt) : LongInt; External 'PMWIN';
Function WinSetWindowText(H, P : LongInt) : LongInt; External 'PMWIN';
Function WinQueryWindowText(H, Cch, P : LongInt) : LongInt; External 'PMWIN';
Function WinAlarm(HD, Typ : LongInt) : LongInt; External 'PMWIN';
Function WinSetPresParam(H, Id, Cb, P : LongInt) : LongInt; External 'PMWIN';
Function WinSetActiveWindow(HD, H : LongInt) : LongInt; External 'PMWIN';
Function WinSetCapture(HD, H : LongInt) : LongInt; External 'PMWIN';
Function WinGetKeyState(HD, Vk : LongInt) : LongInt; External 'PMWIN';
Function WinQuerySysPointer(HD, Id, Load : LongInt) : LongInt; External 'PMWIN';
Function WinSetPointer(HD, Hptr : LongInt) : LongInt; External 'PMWIN';
Function GpiDrawBits(Hps, PBits, Pbmi, N, P, Rop, Fl : LongInt) : LongInt; External 'PMGPI';
Function VioGetFont(PInfo, H : LongInt) : LongInt; External 'VIOCALLS' Name 'VioGetFont';
Function KSes(Op, P1, P2 : LongInt) : LongInt; External 'DOSCALLS' Name 'KrnSesCtl';
Function KExeCtl(Op, P1, P2, P3 : LongInt) : LongInt; External 'DOSCALLS' Name 'KrnTaskCtl';

Var
  Dmy : LongInt;
  Hab, Hmq, Frame, Client, MenuH, CtxMenu, HAddr, HSb : LongInt;
  UZBuf, UZBuf2 : Array[0..1023] Of Byte;
  TxtBuf : Array[0..511] Of Byte;
  MsgBuf : Array[0..4095] Of Byte;
  MsgLen : LongInt;
  ArgBuf, FailBuf : Array[0..1023] Of Byte;
  UFind : Array[0..4095] Of Byte;
  Qmsg : Array[0..7] Of LongInt;

{ ==================================================================== }
{ Utilitaires                                                           }
{ ==================================================================== }

Procedure UWrB(A, V : LongInt);
Var Q : PUByte;
Begin
  Q := Pointer(A);
  Q^ := V;
End;

Function URdB(A : LongInt) : LongInt;
Var Q : PUByte;
Begin
  Q := Pointer(A);
  URdB := Q^;
End;

Function URdL(A : LongInt) : LongInt;
Var Q : PULong;
Begin
  Q := Pointer(A);
  URdL := Q^;
End;

Function URdW(A : LongInt) : LongInt;
Begin
  URdW := URdB(A) Or (URdB(A + 1) Shl 8);
End;

Procedure UPutZ(A : LongInt; Const S : String);
Var K : LongInt;
Begin
  For K := 1 To Length(S) Do UWrB(A + K - 1, Ord(S[K]));
  UWrB(A + Length(S), 0);
End;

Function UGetZ(A : LongInt) : String;
Var S : String; C : LongInt;
Begin
  S := '';
  If A <> 0 Then
  Begin
    C := URdB(A);
    While (C <> 0) And (Length(S) < 255) Do
    Begin
      S := S + Chr(C);
      Inc(A);
      C := URdB(A);
    End;
  End;
  UGetZ := S;
End;

Function UZ(Const S : String) : LongInt;
Begin
  UPutZ(LongInt(@UZBuf), S);
  UZ := LongInt(@UZBuf);
End;

Function UZ2(Const S : String) : LongInt;
Begin
  UPutZ(LongInt(@UZBuf2), S);
  UZ2 := LongInt(@UZBuf2);
End;

Function ULo16(V : LongInt) : LongInt;
Begin
  ULo16 := V And $FFFF;
End;

Function UHi16(V : LongInt) : LongInt;
Begin
  UHi16 := (V Shr 16) And $FFFF;
End;

Function USLo(V : LongInt) : LongInt;
Begin
  V := V And $FFFF;
  If V >= $8000 Then V := V - $10000;
  USLo := V;
End;

Function USHi(V : LongInt) : LongInt;
Begin
  USHi := USLo(V Shr 16);
End;

Function UMax(A, B : LongInt) : LongInt;
Begin
  If A > B Then UMax := A Else UMax := B;
End;

Function UMin(A, B : LongInt) : LongInt;
Begin
  If A < B Then UMin := A Else UMin := B;
End;

Function UInt(V : LongInt) : String;
Var S : String;
Begin
  Str(V, S);
  UInt := S;
End;

{ nombre avec separateur des milliers (espace) }
Function UNum(V : LongInt) : String;
Var S, R : String; K : LongInt;
Begin
  S := UInt(V);
  R := '';
  For K := Length(S) DownTo 1 Do
  Begin
    R := S[K] + R;
    If ((Length(S) - K + 1) Mod 3 = 0) And (K > 1) And (S[K - 1] <> '-') Then R := ' ' + R;
  End;
  UNum := R;
End;

Function UPad2(V : LongInt) : String;
Begin
  If V < 10 Then UPad2 := '0' + UInt(V) Else UPad2 := UInt(V);
End;

Function UHex8(V : LongInt) : String;
Const Hx : String[16] = '0123456789ABCDEF';
Var S : String; K : LongInt;
Begin
  S := '';
  For K := 7 DownTo 0 Do S := S + Hx[((V Shr (K * 4)) And 15) + 1];
  UHex8 := S;
End;

Function UUp(S : String) : String;
Var K : LongInt;
Begin
  For K := 1 To Length(S) Do
    Case S[K] Of
      'a'..'z' : S[K] := Chr(Ord(S[K]) - 32);
      #130 : S[K] := #144;
      #138, #136, #137 : S[K] := 'E';
      #133, #131, #132 : S[K] := 'A';
      #135 : S[K] := #128;
      #147, #148 : S[K] := 'O';
      #150, #151, #129 : S[K] := 'U';
      #139, #140 : S[K] := 'I';
    End;
  UUp := S;
End;

Function UTrim(S : String) : String;
Begin
  While (S <> '') And (S[1] = ' ') Do Delete(S, 1, 1);
  While (S <> '') And (S[Length(S)] = ' ') Do Delete(S, Length(S), 1);
  UTrim := S;
End;

Function UUnquote(S : String) : String;
Begin
  S := UTrim(S);
  If (S <> '') And (S[1] = '"') Then Delete(S, 1, 1);
  If (S <> '') And (S[Length(S)] = '"') Then Delete(S, Length(S), 1);
  UUnquote := S;
End;

Function UMs : LongInt;
Var T : LongInt;
Begin
  T := 0;
  Dmy := DosQuerySysInfo(14, 14, LongInt(@T), 4);
  UMs := T;
End;

{ nom d'un chemin (apres le dernier \) }
Function UBase(Const P : String) : String;
Var K : LongInt;
Begin
  K := Length(P);
  While (K > 0) And (P[K] <> '\') And (P[K] <> ':') Do Dec(K);
  UBase := Copy(P, K + 1, 255);
End;

{ dossier d'un chemin : C:\A\B -> C:\A ; C:\A -> C:\ }
Function UDirOf(Const P : String) : String;
Var K : LongInt;
Begin
  K := Length(P);
  While (K > 0) And (P[K] <> '\') Do Dec(K);
  If K = 0 Then UDirOf := ''
  Else If K <= 3 Then UDirOf := Copy(P, 1, K)
  Else UDirOf := Copy(P, 1, K - 1);
End;

Function UJoin(Const D, N : String) : String;
Begin
  If D = '' Then UJoin := N
  Else If D[Length(D)] = '\' Then UJoin := D + N
  Else UJoin := D + '\' + N;
End;

{ extension en majuscules sans le point ('' : aucune) }
Function UExt(Const N : String) : String;
Var K : LongInt;
Begin
  K := Length(N);
  While (K > 0) And (N[K] <> '.') And (N[K] <> '\') Do Dec(K);
  If (K > 0) And (N[K] = '.') Then UExt := UUp(Copy(N, K + 1, 20)) Else UExt := '';
End;

{ nom sans extension (TAR.GZ, TAR.BZ2 : les deux) }
Function UNoExt(Const N : String) : String;
Var K : LongInt; S : String;
Begin
  S := N;
  K := Length(S);
  While (K > 0) And (S[K] <> '.') And (S[K] <> '\') Do Dec(K);
  If (K > 1) And (S[K] = '.') Then S := Copy(S, 1, K - 1);
  If UExt(S) = 'TAR' Then S := Copy(S, 1, Length(S) - 4);
  UNoExt := S;
End;

Function UDate(DT : LongInt) : String;
Var D, T : LongInt;
Begin
  D := (DT Shr 16) And $FFFF; T := DT And $FFFF;
  If D = 0 Then
  Begin
    UDate := '';
    Exit;
  End;
  UDate := UPad2(D And 31) + '/' + UPad2((D Shr 5) And 15) + '/' + UPad2(((D Shr 9) + 1980) Mod 100) + ' ' +
           UPad2(T Shr 11) + ':' + UPad2((T Shr 5) And 63);
End;

Function ULongDate(DT : LongInt) : String;
Var D, T : LongInt;
Begin
  D := (DT Shr 16) And $FFFF; T := DT And $FFFF;
  If D = 0 Then
  Begin
    ULongDate := '';
    Exit;
  End;
  ULongDate := UPad2(D And 31) + '/' + UPad2((D Shr 5) And 15) + '/' + UInt((D Shr 9) + 1980) + ' ' +
               UPad2(T Shr 11) + ':' + UPad2((T Shr 5) And 63) + ':' + UPad2((T And 31) * 2);
End;

{ taille courte : octets, Ko, Mo }
Function USize(V : LongInt) : String;
Begin
  If V < 0 Then USize := '>2 Go'
  Else If V < 10000000 Then USize := UNum(V)
  Else USize := UNum((V + 1023) Div 1024) + ' Ko';
End;

Function USizeKo(V : LongInt) : String;
Begin
  If V < 0 Then USizeKo := '>2 Go'
  Else If V < 1024 Then USizeKo := UNum(V) + ' octets'
  Else If V < 104857600 Then USizeKo := UNum((V + 1023) Div 1024) + ' Ko'
  Else USizeKo := UNum(V Div 1048576) + ' Mo';
End;

{ Taux de compression : 100 - compresse / origine }
Function URatio(Sz, Pk : LongInt) : String;
Var R : LongInt;
Begin
  If Sz <= 0 Then
  Begin
    URatio := '';
    Exit;
  End;
  If Sz > 20000000 Then R := 100 - (Pk Div (Sz Div 100 + 1)) Else R := 100 - (Pk * 100) Div Sz;
  If R < 0 Then R := 0;
  URatio := UInt(R) + '%';
End;

Function UWild(Const G, S : String) : Boolean;
Var I, J, SI, SJ : LongInt;
Begin
  I := 1; J := 1; SI := 0; SJ := 0;
  While J <= Length(S) Do
  Begin
    If (I <= Length(G)) And ((G[I] = '?') Or (UpCase(G[I]) = UpCase(S[J]))) Then
    Begin
      Inc(I); Inc(J);
    End
    Else If (I <= Length(G)) And (G[I] = '*') Then
    Begin
      SI := I; SJ := J;
      Inc(I);
    End
    Else If SI > 0 Then
    Begin
      I := SI + 1;
      Inc(SJ);
      J := SJ;
    End
    Else
    Begin
      UWild := False;
      Exit;
    End;
  End;
  While (I <= Length(G)) And (G[I] = '*') Do Inc(I);
  UWild := I > Length(G);
End;

{ un des masques separes par ; ou espace }
Function UMaskOk(M : String; Const S : String) : Boolean;
Var T : String; K : LongInt;
Begin
  UMaskOk := False;
  M := M + ';';
  T := '';
  For K := 1 To Length(M) Do
    If (M[K] = ';') Or (M[K] = ' ') Or (M[K] = ',') Then
    Begin
      If T <> '' Then
        If UWild(T, S) Or ((T = '*.*') And (Pos('.', S) = 0)) Then
        Begin
          UMaskOk := True;
          Exit;
        End;
      T := '';
    End
    Else T := T + M[K];
End;

Function UKeyDown(Vk : LongInt) : Boolean;
Begin
  UKeyDown := (WinGetKeyState(HWND_DESKTOP, Vk) And $8000) <> 0;
End;

{ --- fichiers --- }

{ FILESTATUS3 (24 octets) ; faux si le chemin n'existe pas }
Function UStat(Const P : String; B : LongInt) : Boolean;
Begin
  UStat := DosQueryPathInfo(UZ(P), 1, B, 24) = 0;
End;

Function UExists(Const P : String) : Boolean;
Var H, C, Rc : LongInt;
Begin
  If (Length(P) = 3) And (P[2] = ':') Then
  Begin
    UExists := True;
    Exit;
  End;
  H := -1; C := 1;
  Rc := DosFindFirst(UZ(P), LongInt(@H), $37, LongInt(@UFind), 4096, LongInt(@C), 1);
  If H <> -1 Then Dmy := DosFindClose(H);
  UExists := (Rc = 0) And (C > 0);
End;

Function UIsDir(S : String) : Boolean;
Var H, C, Rc, D, Map : LongInt;
Begin
  UIsDir := False;
  S := UTrim(S);
  If (Length(S) = 2) And (S[2] = ':') Then S := S + '\';
  If (Length(S) = 3) And (S[2] = ':') And (S[3] = '\') Then
  Begin
    D := 0; Map := 0;
    Dmy := DosQueryCurrentDisk(LongInt(@D), LongInt(@Map));
    D := Ord(UpCase(S[1])) - 65;
    UIsDir := (D >= 0) And (D < 26) And ((Map And (1 Shl D)) <> 0);
    Exit;
  End;
  While (Length(S) > 3) And (S[Length(S)] = '\') Do Delete(S, Length(S), 1);
  H := -1; C := 1;
  Rc := DosFindFirst(UZ(S), LongInt(@H), $37, LongInt(@UFind), 4096, LongInt(@C), 1);
  If H <> -1 Then Dmy := DosFindClose(H);
  UIsDir := (Rc = 0) And (C > 0) And ((URdL(LongInt(@UFind) + 24) And $10) <> 0);
End;

Function UIsFile(Const S : String) : Boolean;
Var H, C, Rc : LongInt;
Begin
  UIsFile := False;
  If (S = '') Or (S[Length(S)] = '\') Or (Pos('*', S) > 0) Or (Pos('?', S) > 0) Then Exit;
  H := -1; C := 1;
  Rc := DosFindFirst(UZ(S), LongInt(@H), $37, LongInt(@UFind), 4096, LongInt(@C), 1);
  If H <> -1 Then Dmy := DosFindClose(H);
  UIsFile := (Rc = 0) And (C > 0) And ((URdL(LongInt(@UFind) + 24) And $10) = 0);
End;

{ taille et date d'un fichier (DosFindFirst) }
Function UFileInfo(Const S : String; Var Sz, Dt, At : LongInt) : Boolean;
Var H, C, Rc : LongInt;
Begin
  Sz := 0; Dt := 0; At := 0;
  H := -1; C := 1;
  Rc := DosFindFirst(UZ(S), LongInt(@H), $37, LongInt(@UFind), 4096, LongInt(@C), 1);
  If H <> -1 Then Dmy := DosFindClose(H);
  UFileInfo := (Rc = 0) And (C > 0);
  If (Rc = 0) And (C > 0) Then
  Begin
    Sz := URdL(LongInt(@UFind) + 16);
    Dt := (URdW(LongInt(@UFind) + 12) Shl 16) Or URdW(LongInt(@UFind) + 14);
    At := URdL(LongInt(@UFind) + 24);
  End;
End;

{ chemin complet d'un nom tape (relatif au dossier D) }
Function UFull(S : String; Const D : String) : String;
Begin
  S := UUnquote(S);
  If (Length(S) >= 2) And (S[2] = ':') Then
  Begin
    If Length(S) = 2 Then S := S + '\';
  End
  Else If (S <> '') And (S[1] = '\') Then S := Copy(D, 1, 2) + S
  Else S := UJoin(D, S);
  While (Length(S) > 3) And (S[Length(S)] = '\') Do Delete(S, Length(S), 1);
  If (Length(S) >= 1) Then S[1] := UpCase(S[1]);
  UFull := S;
End;

{ cree un dossier et ses parents }
Function UMkDirs(S : String) : Boolean;
Var K : LongInt; P : String;
Begin
  While (Length(S) > 3) And (S[Length(S)] = '\') Do Delete(S, Length(S), 1);
  If UIsDir(S) Then
  Begin
    UMkDirs := True;
    Exit;
  End;
  P := '';
  For K := 1 To Length(S) Do
  Begin
    If (S[K] = '\') And (K > 3) Then Dmy := DosCreateDir(UZ(P), 0);
    P := P + S[K];
  End;
  Dmy := DosCreateDir(UZ(S), 0);
  UMkDirs := UIsDir(S);
End;

{ supprimer un fichier ou un dossier et tout son contenu (de EXPLORER) }
Function UDeleteTree(P : String) : LongInt;
Var H, N, R, A : LongInt; B : Array[0..299] Of Byte; S : String; Found : Boolean;
    St : Array[0..31] Of Byte;
Begin
  If Not UStat(P, LongInt(@St)) Then
  Begin
    UDeleteTree := 2;
    Exit;
  End;
  A := URdL(LongInt(@St) + 20);
  If (A And $10) = 0 Then
  Begin
    If (A And 7) <> 0 Then
    Begin
      UWrB(LongInt(@St) + 20, A And $20);
      Dmy := DosSetPathInfo(UZ(P), 1, LongInt(@St), 24, 0);
    End;
    UDeleteTree := DosDelete(UZ(P));
    Exit;
  End;
  R := 0;
  Repeat
    Found := False;
    H := -1; N := 1;
    If DosFindFirst(UZ(P + '\*'), LongInt(@H), $37, LongInt(@B), 300, LongInt(@N), 1) = 0 Then
    Begin
      Repeat
        S := '';
        For A := 0 To URdB(LongInt(@B) + 28) - 1 Do S := S + Chr(URdB(LongInt(@B) + 29 + A));
        If (S <> '.') And (S <> '..') And (S <> '') Then Found := True
        Else
        Begin
          N := 1;
          If DosFindNext(H, LongInt(@B), 300, LongInt(@N)) <> 0 Then N := 0;
        End;
      Until Found Or (N = 0);
    End;
    If H <> -1 Then Dmy := DosFindClose(H);
    If Found Then R := UDeleteTree(P + '\' + S);
  Until (Not Found) Or (R <> 0);
  If R = 0 Then R := DosDeleteDir(UZ(P));
  UDeleteTree := R;
End;

Function UFileErr(R : LongInt) : String;
Begin
  Case R Of
    2, 3 : UFileErr := 'Fichier ou dossier introuvable.';
    5 : UFileErr := 'Acc'#138's refus'#130'.';
    19 : UFileErr := 'Le disque est prot'#130'g'#130' en '#130'criture.';
    32 : UFileErr := 'Le fichier est utilis'#130' par un autre programme.';
    80, 183 : UFileErr := 'Le fichier existe d'#130'j'#133'.';
    112 : UFileErr := 'Le disque est plein.';
    123, 206 : UFileErr := 'Nom de fichier incorrect.';
  Else
    UFileErr := 'Erreur ' + UInt(R) + '.';
  End;
End;

{ extension d'archive connue (icone ; l'ouverture passe par ArcDetect) }
Function UArcName(Const N : String) : Boolean;
Var E : String; F : LongInt;
Begin
  E := UExt(N);
  UArcName := False;
  If E = '' Then Exit;
  For F := 1 To AF_LAST Do
    If ArcFormatExt(F) = '.' + E Then
    Begin
      UArcName := True;
      Exit;
    End;
  UArcName := (E = 'LHA') Or (E = 'TAZ') Or (E = 'CPIO') Or (E = 'TBZ2') Or (E = 'JAR');
End;

Function UGetEnv(Const N : String) : String;
Var P : LongInt;
Begin
  P := 0;
  If DosScanEnv(UZ(N), LongInt(@P)) = 0 Then UGetEnv := UGetZ(P) Else UGetEnv := '';
End;

{ ==================================================================== }
{ Image en memoire (8 bits, palette) et police 8 x 16 du VGA            }
{ ==================================================================== }

Var
  Fb : PUBytes;                     { pels, de bas en haut }
  FbW, FbH, FbCap : LongInt;
  Bmi : Array[0..16 + 256 * 4 - 1] Of Byte;
  UFont : Array[0..4095] Of Byte;
  UFontH : LongInt;
  ClX1, ClY1, ClX2, ClY2 : LongInt; { decoupage (inclus) }
  IcGray : Boolean;                 { icones grisees }

Procedure US32(P : PUBytes; O, V : LongInt);
Begin
  P^[O] := V And 255; P^[O + 1] := (V Shr 8) And 255;
  P^[O + 2] := (V Shr 16) And 255; P^[O + 3] := (V Shr 24) And 255;
End;

Procedure US16(P : PUBytes; O, V : LongInt);
Begin
  P^[O] := V And 255;
  P^[O + 1] := (V Shr 8) And 255;
End;

Procedure SetPal(I, C : LongInt);
Begin
  Bmi[16 + I * 4] := C And 255; Bmi[17 + I * 4] := (C Shr 8) And 255; Bmi[18 + I * 4] := (C Shr 16) And 255;
End;

Procedure InitImage;
Var K, Sw, Sh : LongInt; Inf : Array[0..15] Of Byte; P : PUBytes;
Begin
  FillChar(Bmi, SizeOf(Bmi), 0);
  US32(@Bmi, 0, 16); US16(@Bmi, 12, 1); US16(@Bmi, 14, 8);
  SetPal(kNoir, $000000); SetPal(kBlanc, $FFFFFF); SetPal(kGris, $CCCCCC); SetPal(kGrisF, $808080);
  SetPal(kMarine, $000080); SetPal(kBleu, $0000FF); SetPal(kRouge, $FF0000); SetPal(kBordeaux, $800000);
  SetPal(kVertF, $008000); SetPal(kVert, $00FF00); SetPal(kJaune, $FFFF00); SetPal(kOlive, $808000);
  SetPal(kCyan, $00FFFF); SetPal(kSarcelle, $008080); SetPal(kRose, $FF00FF); SetPal(kViolet, $800080);
  Sw := WinQuerySysValue(HWND_DESKTOP, SV_CXSCREEN); Sh := WinQuerySysValue(HWND_DESKTOP, SV_CYSCREEN);
  If Sw < 640 Then Sw := 640;
  If Sh < 480 Then Sh := 480;
  FbCap := (Sw + 8) * (Sh + 8);
  K := 0;
  If DosAllocMem(LongInt(@K), FbCap, $13) <> 0 Then Halt(8);
  Fb := Pointer(K);
  FbW := 4; FbH := 4;
  UFontH := 0;
  For K := 0 To 15 Do Inf[K] := 0;
  US16(@Inf, 0, 14); US16(@Inf, 2, 1);
  If VioGetFont(LongInt(@Inf), 0) <> 0 Then Exit;
  P := Pointer(Inf[8] Or (Inf[9] Shl 8) Or (Inf[10] Shl 16) Or (Inf[11] Shl 24));
  K := Inf[6] Or (Inf[7] Shl 8);
  If (P = Nil) Or (K < 8) Or (K > 16) Then Exit;
  Move(P^[0], UFont, 256 * K);
  UFontH := K;
End;

{ taille de l'image = zone cliente (largeur multiple de 4) }
Procedure ImgSize(W, H : LongInt);
Begin
  W := (W + 3) And Not 3;
  If W < 4 Then W := 4;
  If H < 4 Then H := 4;
  If W * H > FbCap Then H := FbCap Div W;
  FbW := W; FbH := H;
  US32(@Bmi, 4, FbW); US32(@Bmi, 8, FbH);
  ClX1 := 0; ClY1 := 0; ClX2 := FbW - 1; ClY2 := FbH - 1;
End;

Procedure ClipAll;
Begin
  ClX1 := 0; ClY1 := 0; ClX2 := FbW - 1; ClY2 := FbH - 1;
End;

Procedure ClipTo(X1, Y1, X2, Y2 : LongInt);
Begin
  ClX1 := UMax(0, X1); ClY1 := UMax(0, Y1); ClX2 := UMin(FbW - 1, X2); ClY2 := UMin(FbH - 1, Y2);
End;

{ rectangle plein, coins inclus, Y vers le bas }
Procedure Fill(X1, Y1, X2, Y2, C : LongInt);
Var Y : LongInt;
Begin
  If X1 < ClX1 Then X1 := ClX1;
  If Y1 < ClY1 Then Y1 := ClY1;
  If X2 > ClX2 Then X2 := ClX2;
  If Y2 > ClY2 Then Y2 := ClY2;
  If (X2 < X1) Or (Y2 < Y1) Then Exit;
  For Y := Y1 To Y2 Do FillChar(Fb^[(FbH - 1 - Y) * FbW + X1], X2 - X1 + 1, C);
End;

Procedure Px(X, Y, C : LongInt);
Begin
  If (X >= ClX1) And (X <= ClX2) And (Y >= ClY1) And (Y <= ClY2) Then Fb^[(FbH - 1 - Y) * FbW + X] := C;
End;

Procedure HL(X1, X2, Y, C : LongInt);
Begin
  Fill(X1, Y, X2, Y, C);
End;

Procedure VL(X, Y1, Y2, C : LongInt);
Begin
  Fill(X, Y1, X, Y2, C);
End;

Procedure Edge(X1, Y1, X2, Y2, Lt, Dk : LongInt);
Begin
  HL(X1, X2, Y1, Lt); VL(X1, Y1, Y2, Lt);
  HL(X1, X2, Y2, Dk); VL(X2, Y1, Y2, Dk);
End;

Procedure Box(X1, Y1, X2, Y2, C : LongInt);
Begin
  Edge(X1, Y1, X2, Y2, C, C);
End;

{ relief d'OS/2 : bouton (Down : enfonce) }
Procedure Raised(X1, Y1, X2, Y2 : LongInt; Down : Boolean);
Begin
  Fill(X1, Y1, X2, Y2, kGris);
  If Down Then
  Begin
    Edge(X1, Y1, X2, Y2, kGrisF, kBlanc);
    Edge(X1 + 1, Y1 + 1, X2 - 1, Y2 - 1, kNoir, kGris);
  End
  Else
  Begin
    Edge(X1, Y1, X2, Y2, kBlanc, kNoir);
    Edge(X1 + 1, Y1 + 1, X2 - 1, Y2 - 1, kBlanc, kGrisF);
  End;
End;

{ trait epais de (X1,Y1) a (X2,Y2) }
Procedure ThickLine(X1, Y1, X2, Y2, T, C : LongInt);
Var Dx, Dy, Sx, Sy, E, E2, N : LongInt;
Begin
  Dx := Abs(X2 - X1); Dy := Abs(Y2 - Y1);
  If X1 < X2 Then Sx := 1 Else Sx := -1;
  If Y1 < Y2 Then Sy := 1 Else Sy := -1;
  E := Dx - Dy;
  N := 0;
  While N < 2000 Do
  Begin
    Fill(X1, Y1, X1 + T - 1, Y1 + T - 1, C);
    If (X1 = X2) And (Y1 = Y2) Then Exit;
    E2 := 2 * E;
    If E2 > -Dy Then
    Begin
      E := E - Dy; X1 := X1 + Sx;
    End;
    If E2 < Dx Then
    Begin
      E := E + Dx; Y1 := Y1 + Sy;
    End;
    Inc(N);
  End;
End;

{ texte transparent : Y est le haut de la cellule de 16 points }
Procedure Txt(X, Y : LongInt; Const S : String; C : LongInt);
Var K, R, B, Bits, Xx, Py, Top : LongInt;
Begin
  If (S = '') Or (UFontH = 0) Then Exit;
  Top := Y + (16 - UFontH) Div 2;
  For K := 1 To Length(S) Do
  Begin
    Xx := X + (K - 1) * 8;
    If Xx > ClX2 Then Exit;
    If Xx + 7 >= ClX1 Then
      For R := 0 To UFontH - 1 Do
      Begin
        Py := Top + R;
        If (Py >= ClY1) And (Py <= ClY2) Then
        Begin
          Bits := UFont[Ord(S[K]) * UFontH + R];
          If Bits <> 0 Then
            For B := 0 To 7 Do
              If ((Bits And ($80 Shr B)) <> 0) And (Xx + B >= ClX1) And (Xx + B <= ClX2) Then
                Fb^[(FbH - 1 - Py) * FbW + Xx + B] := C;
        End;
      End;
  End;
End;

{ texte grave (desactive) d'OS/2 }
Procedure TxtGray(X, Y : LongInt; Const S : String);
Begin
  Txt(X + 1, Y + 1, S, kBlanc);
  Txt(X, Y, S, kGrisF);
End;

{ texte coupe a N caracteres }
Function UCut(Const S : String; N : LongInt) : String;
Begin
  If N < 1 Then UCut := ''
  Else If Length(S) <= N Then UCut := S
  Else If N <= 2 Then UCut := Copy(S, 1, N)
  Else UCut := Copy(S, 1, N - 2) + '..';
End;

{ chemin coupe par la gauche }
Function UCutL(Const S : String; N : LongInt) : String;
Begin
  If Length(S) <= N Then UCutL := S
  Else If N <= 2 Then UCutL := Copy(S, Length(S) - N + 1, N)
  Else UCutL := '..' + Copy(S, Length(S) - N + 3, N - 2);
End;

{ recopie d'une partie de l'image (X2, Y2 inclus) dans la fenetre }
Procedure Blit(Hps, X1, Y1, X2, Y2 : LongInt);
Var P : Array[0..7] Of LongInt;
Begin
  If X2 > FbW - 1 Then X2 := FbW - 1;
  If Y2 > FbH - 1 Then Y2 := FbH - 1;
  If (X2 < X1) Or (Y2 < Y1) Then Exit;
  { cible (PM : Y vers le haut, X2 Y2 exclus) puis source (lignes de bas en haut) }
  P[0] := X1; P[1] := FbH - 1 - Y2; P[2] := X2 + 1; P[3] := FbH - Y1;
  P[4] := X1; P[5] := FbH - 1 - Y2; P[6] := X2 + 1; P[7] := FbH - Y1;
  Dmy := GpiDrawBits(Hps, LongInt(Fb), LongInt(@Bmi), 4, LongInt(@P), $CC, 0);
End;

{ ==================================================================== }
{ Icones dessinees (16 x 16 dans la liste, 24 x 24 dans la barre)       }
{ ==================================================================== }

{ couleur d'une icone (grisee : gris fonce) }
Function IC(C : LongInt) : LongInt;
Begin
  If IcGray And (C <> kBlanc) And (C <> kGris) Then IC := kGrisF Else IC := C;
End;

Procedure IFill(X1, Y1, X2, Y2, C : LongInt);
Begin
  Fill(X1, Y1, X2, Y2, IC(C));
End;

Procedure IcoFolder(X, Y : LongInt);
Begin
  IFill(X + 1, Y + 2, X + 6, Y + 3, kNoir);
  IFill(X + 1, Y + 3, X + 6, Y + 4, kJaune);
  HL(X + 1, X + 6, Y + 2, IC(kNoir));
  IFill(X, Y + 4, X + 15, Y + 13, kNoir);
  IFill(X + 1, Y + 5, X + 14, Y + 12, kJaune);
  HL(X + 1, X + 14, Y + 5, kBlanc);
  VL(X + 1, Y + 5, Y + 12, kBlanc);
  HL(X + 2, X + 14, Y + 12, IC(kOlive));
  VL(X + 14, Y + 6, Y + 12, IC(kOlive));
  Px(X, Y + 3, IC(kNoir)); Px(X + 7, Y + 3, IC(kNoir));
End;

Procedure IcoFile(X, Y : LongInt);
Var K : LongInt;
Begin
  { page blanche, coin replie }
  IFill(X + 2, Y, X + 10, Y, kNoir);
  VL(X + 2, Y, Y + 15, IC(kNoir));
  HL(X + 2, X + 13, Y + 15, IC(kNoir));
  VL(X + 13, Y + 4, Y + 15, IC(kNoir));
  Fill(X + 3, Y + 1, X + 9, Y + 14, kBlanc);
  Fill(X + 10, Y + 4, X + 12, Y + 14, kBlanc);
  For K := 0 To 3 Do Px(X + 10 + K, Y + K, IC(kNoir));
  Fill(X + 10, Y + 1, X + 10, Y + 3, IC(kGrisF));
  Fill(X + 11, Y + 3, X + 12, Y + 3, IC(kGrisF));
  Fill(X + 11, Y + 2, X + 11, Y + 2, IC(kGrisF));
  For K := 0 To 3 Do HL(X + 4, X + 11 - (K Mod 2) * 2, Y + 6 + K * 2, IC(kGrisF));
End;

{ archive : boite fermee par une serre (sangle et poignee) }
Procedure IcoArc(X, Y : LongInt);
Begin
  IFill(X + 1, Y + 3, X + 14, Y + 15, kNoir);
  IFill(X + 2, Y + 4, X + 13, Y + 14, kOlive);
  HL(X + 2, X + 13, Y + 4, IC(kJaune));
  VL(X + 2, Y + 4, Y + 14, IC(kJaune));
  HL(X + 1, X + 14, Y + 7, IC(kNoir));
  { sangle verticale et boucle }
  IFill(X + 6, Y + 3, X + 9, Y + 15, kBleu);
  IFill(X + 5, Y + 8, X + 10, Y + 11, kNoir);
  Fill(X + 6, Y + 9, X + 9, Y + 10, kGris);
  { poignee }
  IFill(X + 5, Y, X + 10, Y + 1, kNoir);
  VL(X + 5, Y, Y + 3, IC(kNoir)); VL(X + 10, Y, Y + 3, IC(kNoir));
End;

Procedure IcoDrive(X, Y : LongInt; Cd : Boolean);
Begin
  IFill(X, Y + 5, X + 15, Y + 13, kNoir);
  Fill(X + 1, Y + 6, X + 14, Y + 12, kGris);
  HL(X + 1, X + 14, Y + 6, kBlanc);
  VL(X + 1, Y + 6, Y + 12, kBlanc);
  HL(X + 2, X + 14, Y + 12, IC(kGrisF));
  If Cd Then
  Begin
    IFill(X + 3, Y + 9, X + 10, Y + 9, kNoir);
    IFill(X + 12, Y + 8, X + 13, Y + 9, kJaune);
  End
  Else IFill(X + 11, Y + 9, X + 13, Y + 10, kVert);
  HL(X + 3, X + 8, Y + 10, IC(kGrisF));
End;

{ --- barre d'outils (24 x 24) --- }

Procedure TbPlus(X, Y : LongInt);
Begin
  IFill(X + 9, Y + 2, X + 15, Y + 21, kNoir);
  IFill(X + 2, Y + 9, X + 21, Y + 15, kNoir);
  IFill(X + 10, Y + 3, X + 14, Y + 20, kVertF);
  IFill(X + 3, Y + 10, X + 20, Y + 14, kVertF);
  IFill(X + 10, Y + 3, X + 11, Y + 19, kVert);
  IFill(X + 3, Y + 10, X + 19, Y + 11, kVert);
End;

Procedure TbMinus(X, Y : LongInt);
Begin
  IFill(X + 2, Y + 9, X + 21, Y + 15, kNoir);
  IFill(X + 3, Y + 10, X + 20, Y + 14, kMarine);
  IFill(X + 3, Y + 10, X + 19, Y + 11, kBleu);
End;

Procedure TbCheck(X, Y : LongInt);
Begin
  ThickLine(X + 2, Y + 12, X + 8, Y + 18, 4, IC(kNoir));
  ThickLine(X + 8, Y + 18, X + 19, Y + 3, 4, IC(kNoir));
  ThickLine(X + 3, Y + 12, X + 8, Y + 17, 2, IC(kSarcelle));
  ThickLine(X + 9, Y + 17, X + 19, Y + 4, 2, IC(kSarcelle));
  ThickLine(X + 3, Y + 12, X + 8, Y + 17, 1, IC(kCyan));
End;

{ fleche vers la droite (corps de X1 a X2, pointe en X2) }
Procedure TbArrow(X1, Y, X2, C, C2 : LongInt);
Var K : LongInt;
Begin
  IFill(X1, Y - 3, X2 - 6, Y + 3, kNoir);
  IFill(X1 + 1, Y - 2, X2 - 6, Y + 2, C);
  For K := 0 To 7 Do
  Begin
    VL(X2 - 7 + K, Y - 7 + K, Y + 7 - K, IC(kNoir));
    If K < 7 Then VL(X2 - 7 + K, Y - 6 + K, Y + 6 - K, IC(C));
  End;
  HL(X1 + 1, X2 - 7, Y - 2, IC(C2));
End;

Procedure TbCopy(X, Y : LongInt);
Begin
  TbArrow(X + 1, Y + 7, X + 20, kSarcelle, kCyan);
  TbArrow(X + 3, Y + 16, X + 22, kSarcelle, kCyan);
End;

Procedure TbMove(X, Y : LongInt);
Begin
  TbArrow(X + 1, Y + 12, X + 22, kMarine, kBleu);
End;

Procedure TbCross(X, Y : LongInt);
Begin
  ThickLine(X + 3, Y + 3, X + 18, Y + 18, 4, IC(kNoir));
  ThickLine(X + 18, Y + 3, X + 3, Y + 18, 4, IC(kNoir));
  ThickLine(X + 4, Y + 4, X + 18, Y + 18, 2, IC(kRouge));
  ThickLine(X + 18, Y + 4, X + 4, Y + 18, 2, IC(kRouge));
End;

Procedure TbInfo(X, Y : LongInt);
Begin
  { "i" : point et jambage a empattements }
  IFill(X + 9, Y + 1, X + 14, Y + 5, kNoir);
  IFill(X + 10, Y + 2, X + 13, Y + 4, kBleu);
  IFill(X + 7, Y + 8, X + 14, Y + 20, kNoir);
  IFill(X + 6, Y + 19, X + 17, Y + 23, kNoir);
  IFill(X + 8, Y + 9, X + 13, Y + 21, kBleu);
  IFill(X + 7, Y + 20, X + 16, Y + 22, kBleu);
  IFill(X + 8, Y + 9, X + 9, Y + 20, kCyan);
End;

{ dossier parent : petit dossier et fleche vers le haut }
Procedure IcoParent(X, Y : LongInt);
Var K : LongInt;
Begin
  IcoFolder(X, Y + 2);
  For K := 0 To 4 Do HL(X + 9 - K, X + 9 + K, Y + K, IC(kVertF));
  IFill(X + 8, Y + 4, X + 10, Y + 11, kVertF);
End;

{ ==================================================================== }
{ Journal sur COM1 (ARCHIVE ... /UILOG : essais automatiques)           }
{ ==================================================================== }

Var
  UiLog : Boolean;

Procedure Log(S : String);
Var I, C : LongInt;
Begin
  If Not UiLog Then Exit;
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

{ ==================================================================== }
{ Etat de la fenetre : elements affiches                                }
{ ==================================================================== }

Var
  View : LongInt;                   { vwDrives, vwFs, vwArc }
  FsDir : String;                   { dossier affiche (vwFs) ou dossier de l'archive }
  ArcDir : String;                  { dossier dans l'archive ('' : racine) }
  ItBase, OrdBase, TmpBase : LongInt;
  NIt : LongInt;
  Cur, Anchor, Top : LongInt;       { rang (ordre d'affichage) }
  SortKey, SortDesc : LongInt;
  ShowTool, ShowStat, AskRepl : Boolean;
  DefFmt, DefLvl : LongInt;
  CW, CH : LongInt;                 { zone cliente }
  { geometrie (Y vers le bas) }
  TbH, AdY, LX1, LY1, LX2, LY2, RY1, StH, SbX1 : LongInt;
  TbX1, TbX2 : Array[0..6] Of LongInt;
  TbPress, TbHot : LongInt;         { bouton enfonce (-1 : aucun) }
  ParPress : Boolean;
  { colonnes }
  ColN : LongInt;
  ColW, ColKey : Array[0..7] Of LongInt;
  ColT : Array[0..7] Of String[15];
  ColR : Array[0..7] Of Boolean;
  { recherche par premiere lettre }
  DragSb : Boolean;
  IniPath : String;
  DrvMap : LongInt;
  QuitAfter : Boolean;              { modes /HERE, /EXTRACT, /CHECK, /ADD }

Function It(I : LongInt) : PItem;
Begin
  It := Pointer(ItBase + I * SizeOf(TItem));
End;

Function OrdP : PULongs;
Begin
  OrdP := Pointer(OrdBase);
End;

{ element de la ligne R (ordre d'affichage) }
Function DI(R : LongInt) : PItem;
Begin
  DI := It(OrdP^[R]);
End;

Function SelCount : LongInt;
Var K, N : LongInt;
Begin
  N := 0;
  For K := 0 To NIt - 1 Do If It(K)^.Sel Then Inc(N);
  SelCount := N;
End;

{ selection ou, a defaut, l'element courant : marque Sel }
Function UseSel : LongInt;
Begin
  If (SelCount = 0) And (Cur >= 0) And (Cur < NIt) Then DI(Cur)^.Sel := True;
  UseSel := SelCount;
End;

Procedure ClearSel;
Var K : LongInt;
Begin
  For K := 0 To NIt - 1 Do It(K)^.Sel := False;
End;

Function ItemKindName(P : PItem) : String;
Begin
  Case P^.Kind Of
    ikDir : ItemKindName := 'Dossier';
    ikArc : ItemKindName := 'Archive';
    ikDrive : ItemKindName := 'Lecteur';
  Else
    ItemKindName := 'Fichier';
  End;
End;

Function NewItem : PItem;
Var P : PItem;
Begin
  NewItem := Nil;
  If NIt >= MaxIt Then Exit;
  P := It(NIt);
  P^.Name := ''; P^.Size := 0; P^.Packed := 0; P^.DT := 0; P^.Attr := 0; P^.Crc := 0; P^.Ent := -1; P^.Free := 0;
  P^.Kind := ikFile; P^.Method := ''; P^.Typ := ''; P^.Crypted := False; P^.Sel := False;
  OrdP^[NIt] := NIt;
  Inc(NIt);
  NewItem := P;
End;

{ --- lecteurs --- }

Function FsOf(D : LongInt) : String;
Var Cb : LongInt; B : Array[0..63] Of Byte;
Begin
  Cb := 64;
  FsOf := '';
  If DosQueryFSAttach(UZ(Chr(64 + D) + ':'), 0, 1, LongInt(@B), LongInt(@Cb)) = 0 Then
    FsOf := UUp(UGetZ(LongInt(@B) + 11));
End;

{ taille et espace libre en Ko }
Function DriveSpace(K : LongInt; Var FreeKb, TotKb : LongInt) : Boolean;
Var B : Array[0..31] Of Byte; Spc, Tot, Fr, Bps : LongInt;
Begin
  DriveSpace := False;
  FreeKb := 0; TotKb := 0;
  If DosQueryFSInfo(K + 1, 1, LongInt(@B), 18) <> 0 Then Exit;
  Spc := URdL(LongInt(@B) + 4); Tot := URdL(LongInt(@B) + 8); Fr := URdL(LongInt(@B) + 12);
  Bps := URdW(LongInt(@B) + 16);
  If (Spc <= 0) Or (Bps <= 0) Then Exit;
  TotKb := (Tot Div 1024) * Spc * Bps + ((Tot Mod 1024) * Spc * Bps) Div 1024;
  FreeKb := (Fr Div 1024) * Spc * Bps + ((Fr Mod 1024) * Spc * Bps) Div 1024;
  DriveSpace := TotKb > 0;
End;

Procedure ListDrives;
Var K, C0, Fk, Tk : LongInt; P : PItem; S : String; B : Array[0..63] Of Byte; J : LongInt;
Begin
  NIt := 0;
  C0 := 0; DrvMap := 0;
  Dmy := DosQueryCurrentDisk(LongInt(@C0), LongInt(@DrvMap));
  For K := 0 To 25 Do
    If (DrvMap And (1 Shl K)) <> 0 Then
    Begin
      P := NewItem;
      If P = Nil Then Exit;
      P^.Kind := ikDrive;
      P^.Name := Chr(65 + K) + ':';
      If K < 2 Then
      Begin
        P^.Typ := 'Disquette';
        P^.Attr := 0;
      End
      Else
      Begin
        S := FsOf(K + 1);
        P^.Typ := Copy(S, 1, 15);
        If (S = 'CDFS') Or (S = 'ISO9660') Or (S = 'UDF') Then P^.Attr := 1 Else P^.Attr := 0;
        If DriveSpace(K, Fk, Tk) Then
        Begin
          P^.Size := Tk; P^.Free := Fk;
        End;
        FillChar(B, SizeOf(B), 0);
        If DosQueryFSInfo(K + 1, 2, LongInt(@B), 64) = 0 Then
          If (B[4] > 0) And (B[4] < 13) Then
          Begin
            S := '';
            For J := 1 To B[4] Do S := S + Chr(B[4 + J]);
            P^.Method := UTrim(S);
          End;
      End;
      If P^.Method = '' Then
      Begin
        If K < 2 Then P^.Method := 'Disquette'
        Else If P^.Attr = 1 Then P^.Method := 'CD-ROM'
        Else P^.Method := 'Disque local';
      End;
    End;
End;

{ --- dossier du systeme de fichiers --- }

Function ListFs(Const D : String) : Boolean;
Var H, C, R, A, K, Off : LongInt; S : String; P : PItem;
Begin
  NIt := 0;
  H := -1; C := 60;
  R := DosFindFirst(UZ(UJoin(D, '*')), LongInt(@H), $37, LongInt(@UFind), 4096, LongInt(@C), 1);
  ListFs := (R = 0) Or (R = 18) Or (R = 2);
  While (R = 0) And (C > 0) Do
  Begin
    Off := 0;
    While C > 0 Do
    Begin
      A := URdL(LongInt(@UFind) + Off + 24);
      S := '';
      For K := 0 To URdB(LongInt(@UFind) + Off + 28) - 1 Do S := S + Chr(URdB(LongInt(@UFind) + Off + 29 + K));
      If (S <> '.') And (S <> '..') And (S <> '') Then
      Begin
        P := NewItem;
        If P <> Nil Then
        Begin
          P^.Name := S;
          P^.Attr := A;
          P^.Size := URdL(LongInt(@UFind) + Off + 16);
          P^.DT := (URdW(LongInt(@UFind) + Off + 12) Shl 16) Or URdW(LongInt(@UFind) + Off + 14);
          If (A And $10) <> 0 Then
          Begin
            P^.Kind := ikDir; P^.Size := 0;
          End
          Else If UArcName(S) Then P^.Kind := ikArc
          Else P^.Kind := ikFile;
        End;
      End;
      Dec(C);
      If URdL(LongInt(@UFind) + Off) = 0 Then C := 0 Else Off := Off + URdL(LongInt(@UFind) + Off);
    End;
    C := 60;
    R := DosFindNext(H, LongInt(@UFind), 4096, LongInt(@C));
  End;
  If H <> -1 Then Dmy := DosFindClose(H);
End;

{ --- dossier dans l'archive ouverte --- }

{ parent d'un nom d'entree ('' : racine) }
Function EntParent(Const N : String) : String;
Var K : LongInt;
Begin
  K := Length(N);
  While (K > 0) And (N[K] <> '\') Do Dec(K);
  If K > 0 Then EntParent := Copy(N, 1, K - 1) Else EntParent := '';
End;

{ nom d'entree normalise : separateur \, sans \ au debut ni a la fin }
Function EntNorm(S : String) : String;
Var K : LongInt;
Begin
  For K := 1 To Length(S) Do If S[K] = '/' Then S[K] := '\';
  While (S <> '') And (S[1] = '\') Do Delete(S, 1, 1);
  While (S <> '') And (S[Length(S)] = '\') Do Delete(S, Length(S), 1);
  EntNorm := S;
End;

Function ArcDirExists(Const D : String) : Boolean;
Var K : LongInt; U : String;
Begin
  ArcDirExists := D = '';
  If D = '' Then Exit;
  U := UUp(D);
  For K := 0 To ArcCount - 1 Do
    If ArcEnt[K]^.IsDir And (UUp(EntNorm(ArcEnt[K]^.Name)) = U) Then
    Begin
      ArcDirExists := True;
      Exit;
    End;
  { repertoire implicite non ajoute par le moteur }
  U := U + '\';
  For K := 0 To ArcCount - 1 Do
    If Copy(UUp(EntNorm(ArcEnt[K]^.Name)), 1, Length(U)) = U Then
    Begin
      ArcDirExists := True;
      Exit;
    End;
End;

Procedure ListArc(Const D : String);
Var K, J, Nd : LongInt; N, U, UD, Child : String; P : PItem; Deep : Boolean;
Begin
  NIt := 0;
  UD := UUp(D);
  If UD <> '' Then UD := UD + '\';
  Nd := 0;
  For K := 0 To ArcCount - 1 Do
  Begin
    N := EntNorm(ArcEnt[K]^.Name);
    U := UUp(N);
    If (N <> '') And ((UD = '') Or (Copy(U, 1, Length(UD)) = UD)) Then
    Begin
      Child := Copy(N, Length(UD) + 1, 255);
      Deep := Pos('\', Child) > 0;
      If Deep Then Child := Copy(Child, 1, Pos('\', Child) - 1);
      If Deep Or ArcEnt[K]^.IsDir Then
      Begin
        { dossier : un seul element, qui cumule les tailles }
        J := 0;
        While (J < Nd) And (UUp(DI(J)^.Name) <> UUp(Child)) Do Inc(J);
        If J >= Nd Then
        Begin
          P := NewItem;
          If P = Nil Then Exit;
          P^.Name := Child; P^.Kind := ikDir; P^.Attr := $10; P^.DT := ArcEnt[K]^.DosTime;
          { les dossiers restent en tete pendant la lecture }
          OrdP^[NIt - 1] := OrdP^[Nd];
          OrdP^[Nd] := NIt - 1;
          J := Nd;
          Inc(Nd);
        End;
        P := DI(J);
        If Not Deep Then
        Begin
          P^.Ent := K;
          P^.DT := ArcEnt[K]^.DosTime;
        End
        Else
        Begin
          P^.Size := P^.Size + ArcEnt[K]^.Size;
          P^.Packed := P^.Packed + ArcEnt[K]^.Packed;
          If ArcEnt[K]^.Crypted Then P^.Crypted := True;
        End;
      End
      Else
      Begin
        P := NewItem;
        If P = Nil Then Exit;
        P^.Name := Child; P^.Ent := K;
        P^.Size := ArcEnt[K]^.Size; P^.Packed := ArcEnt[K]^.Packed; P^.DT := ArcEnt[K]^.DosTime;
        P^.Attr := ArcEnt[K]^.Attr; P^.Crc := ArcEnt[K]^.Crc; P^.Method := ArcEnt[K]^.Method;
        P^.Crypted := ArcEnt[K]^.Crypted;
        If UArcName(Child) Then P^.Kind := ikArc Else P^.Kind := ikFile;
      End;
    End;
  End;
  For K := 0 To NIt - 1 Do OrdP^[K] := K;
End;

{ --- tri (par fusion, stable ; dossiers en tete) --- }

Function CmpName(Const A, B : String) : LongInt;
Var K, CA, CB, N : LongInt;
Begin
  N := Length(A);
  If Length(B) < N Then N := Length(B);
  For K := 1 To N Do
  Begin
    CA := Ord(UpCase(A[K])); CB := Ord(UpCase(B[K]));
    If CA <> CB Then
    Begin
      CmpName := CA - CB;
      Exit;
    End;
  End;
  CmpName := Length(A) - Length(B);
End;

Function CmpL(A, B : LongInt) : LongInt;
Begin
  If A < B Then CmpL := -1 Else If A > B Then CmpL := 1 Else CmpL := 0;
End;

{ taux en dix-milliemes, pour le tri }
Function RatioKey(P : PItem) : LongInt;
Begin
  If P^.Size <= 0 Then RatioKey := 0
  Else If P^.Size > 200000 Then RatioKey := 10000 - P^.Packed Div (P^.Size Div 10000 + 1)
  Else RatioKey := 10000 - (P^.Packed * 10000) Div P^.Size;
End;

Function CmpItem(IA, IB : LongInt) : LongInt;
Var A, B : PItem; R, DA, DB : LongInt;
Begin
  A := It(IA); B := It(IB);
  If (A^.Kind = ikDir) Then DA := 0 Else DA := 1;
  If (B^.Kind = ikDir) Then DB := 0 Else DB := 1;
  If DA <> DB Then
  Begin
    CmpItem := DA - DB;
    Exit;
  End;
  Case SortKey Of
    skSize : R := CmpL(A^.Size, B^.Size);
    skDate : R := CmpL(A^.DT, B^.DT);
    skType :
      Begin
        If A^.Kind = ikDrive Then R := CmpName(A^.Typ, B^.Typ) Else R := CmpName(UExt(A^.Name), UExt(B^.Name));
      End;
    skPacked : R := CmpL(A^.Packed, B^.Packed);
    skRatio : R := CmpL(RatioKey(A), RatioKey(B));
    skMethod : R := CmpName(A^.Method, B^.Method);
    skCrc : R := CmpL(A^.Crc Xor $80000000, B^.Crc Xor $80000000);
    skAttr : R := CmpL(A^.Attr, B^.Attr);
    skFree : R := CmpL(A^.Free, B^.Free);
  Else
    R := 0;
  End;
  If R = 0 Then R := CmpName(A^.Name, B^.Name);
  If SortDesc <> 0 Then R := -R;
  CmpItem := R;
End;

Procedure SortItems;
Var A, T : PULongs; W, I, L, M, R, P, Q, K, N : LongInt;
Begin
  N := NIt;
  A := OrdP; T := Pointer(TmpBase);
  For K := 0 To N - 1 Do A^[K] := K;
  W := 1;
  While W < N Do
  Begin
    I := 0;
    While I < N Do
    Begin
      L := I; M := UMin(I + W, N); R := UMin(I + 2 * W, N);
      P := L; Q := M; K := L;
      While (P < M) And (Q < R) Do
      Begin
        If CmpItem(A^[P], A^[Q]) <= 0 Then
        Begin
          T^[K] := A^[P]; Inc(P);
        End
        Else
        Begin
          T^[K] := A^[Q]; Inc(Q);
        End;
        Inc(K);
      End;
      While P < M Do
      Begin
        T^[K] := A^[P]; Inc(P); Inc(K);
      End;
      While Q < R Do
      Begin
        T^[K] := A^[Q]; Inc(Q); Inc(K);
      End;
      I := I + 2 * W;
    End;
    For K := 0 To N - 1 Do A^[K] := T^[K];
    W := W * 2;
  End;
End;

{ ==================================================================== }
{ Options : C:\ARCHIVE.INI (texte simple, cle=valeur)                   }
{ ==================================================================== }

Var
  IniK : Array[0..31] Of String[31];
  IniV : Array[0..31] Of String;
  IniN : LongInt;
  IoBuf : Array[0..8191] Of Byte;

Function IniGet(Const K, Def : String) : String;
Var I : LongInt;
Begin
  IniGet := Def;
  For I := 0 To IniN - 1 Do
    If UUp(IniK[I]) = UUp(K) Then
    Begin
      IniGet := IniV[I];
      Exit;
    End;
End;

Function IniInt(Const K : String; Def : LongInt) : LongInt;
Var S : String; V, C : LongInt;
Begin
  S := IniGet(K, '');
  Val(S, V, C);
  If (S = '') Or (C <> 0) Then V := Def;
  IniInt := V;
End;

Procedure IniLoad;
Var H, Act, N, K, P : LongInt; S : String; C : Char;
Begin
  IniN := 0;
  H := 0; Act := 0;
  If DosOpen(UZ(IniPath), LongInt(@H), LongInt(@Act), 0, 0, 1, $40, 0) <> 0 Then Exit;
  N := 0;
  Dmy := DosRead(H, LongInt(@IoBuf), 8000, LongInt(@N));
  Dmy := DosClose(H);
  S := '';
  For K := 0 To N Do
  Begin
    If K < N Then C := Chr(IoBuf[K]) Else C := #10;
    If (C = #13) Or (C = #10) Then
    Begin
      S := UTrim(S);
      P := Pos('=', S);
      If (P > 1) And (S[1] <> ';') And (S[1] <> '[') And (IniN < 32) Then
      Begin
        IniK[IniN] := UTrim(Copy(S, 1, P - 1));
        IniV[IniN] := UTrim(Copy(S, P + 1, 255));
        Inc(IniN);
      End;
      S := '';
    End
    Else If Length(S) < 255 Then S := S + C;
  End;
End;

Procedure IniSave;
Var H, Act, N, W : LongInt;

  Procedure Put(Const T : String);
  Var I : LongInt;
  Begin
    For I := 1 To Length(T) Do
    Begin
      IoBuf[N] := Ord(T[I]);
      Inc(N);
    End;
    IoBuf[N] := 13; IoBuf[N + 1] := 10; N := N + 2;
  End;

  Function B01(B : Boolean) : String;
  Begin
    If B Then B01 := '1' Else B01 := '0';
  End;

Begin
  N := 0;
  Put('; ARCHIVE.INI - Archive compress'#130' (OS2-Zero) : options');
  Put('[Options]');
  Put('Format=' + UInt(DefFmt));
  Put('Niveau=' + UInt(DefLvl));
  Put('Remplacer=' + B01(AskRepl));
  Put('Tri=' + UInt(SortKey));
  Put('TriInverse=' + UInt(SortDesc));
  Put('BarreOutils=' + B01(ShowTool));
  Put('BarreEtat=' + B01(ShowStat));
  H := 0; Act := 0;
  If DosOpen(UZ(IniPath), LongInt(@H), LongInt(@Act), N, 0, $12, $41, 0) <> 0 Then Exit;
  W := 0;
  Dmy := DosWrite(H, LongInt(@IoBuf), N, LongInt(@W));
  Dmy := DosClose(H);
End;

{ ==================================================================== }
{ Geometrie et dessin de la fenetre principale                          }
{ ==================================================================== }

Function TbLabel(I : LongInt) : String;
Begin
  Case I Of
    0 : TbLabel := 'Ajouter';
    1 : TbLabel := 'Extraire';
    2 : TbLabel := 'Tester';
    3 : TbLabel := 'Copier';
    4 : TbLabel := 'D'#130'placer';
    5 : TbLabel := 'Supprimer';
  Else
    TbLabel := 'Informations';
  End;
End;

Function TbCmd(I : LongInt) : LongInt;
Begin
  Case I Of
    0 : TbCmd := cmAdd;
    1 : TbCmd := cmExtract;
    2 : TbCmd := cmTest;
    3 : TbCmd := cmCopyTo;
    4 : TbCmd := cmMoveTo;
    5 : TbCmd := cmDelete;
  Else
    TbCmd := cmInfo;
  End;
End;

Procedure SetCols;
Var K, Fixed, Avail : LongInt;

  Procedure C(Const T : String; W, Key : LongInt; R : Boolean);
  Begin
    ColT[ColN] := T; ColW[ColN] := W; ColKey[ColN] := Key; ColR[ColN] := R;
    Inc(ColN);
  End;

Begin
  ColN := 0;
  C('Nom', 0, skName, False);
  Case View Of
    vwDrives :
      Begin
        C('Type', 96, skType, False);
        C('Taille', 112, skSize, True);
        C('Libre', 112, skFree, True);
      End;
    vwFs :
      Begin
        C('Taille', 96, skSize, True);
        C('Modifi'#130' le', 128, skDate, False);
        C('Attributs', 88, skAttr, False);
      End;
  Else
    Begin
      C('Taille', 80, skSize, True);
      C('Compress'#130, 84, skPacked, True);
      C('Taux', 44, skRatio, True);
      C('Modifi'#130' le', 120, skDate, False);
      C('M'#130'thode', 68, skMethod, False);
      C('CRC', 72, skCrc, False);
    End;
  End;
  Fixed := 0;
  For K := 1 To ColN - 1 Do Fixed := Fixed + ColW[K];
  Avail := (SbX1 - 1) - (LX1 + 2) + 1;
  ColW[0] := UMax(96, Avail - Fixed);
End;

Procedure Geometry;
Var K, X, W : LongInt;
Begin
  If ShowTool Then TbH := 52 Else TbH := 0;
  If ShowStat Then StH := 22 Else StH := 0;
  AdY := TbH + 3;
  LX1 := 3; LX2 := CW - 4;
  LY1 := AdY + 26; LY2 := CH - 1 - StH - 2;
  If LY2 < LY1 + 40 Then LY2 := LY1 + 40;
  RY1 := LY1 + 2 + HdrH;
  SbX1 := LX2 - 1 - SbW;
  X := 4;
  For K := 0 To 6 Do
  Begin
    W := UMax(60, Length(TbLabel(K)) * 8 + 14);
    TbX1[K] := X; TbX2[K] := X + W - 1;
    X := X + W + 2;
  End;
  SetCols;
End;

Function VisRows : LongInt;
Begin
  VisRows := UMax(1, (LY2 - 1 - RY1) Div RowH);
End;

Procedure ClampTop;
Var M : LongInt;
Begin
  M := UMax(0, NIt - VisRows);
  If Top > M Then Top := M;
  If Top < 0 Then Top := 0;
End;

Procedure ShowCur;
Begin
  If Cur < 0 Then Exit;
  If Cur < Top Then Top := Cur;
  If Cur >= Top + VisRows Then Top := Cur - VisRows + 1;
  ClampTop;
End;

{ --- etat des commandes --- }

Var
  EnAdd, EnExtract, EnTest, EnCopy, EnMove, EnDelete, EnInfo : Boolean;

Function CurItem : PItem;
Begin
  If (Cur >= 0) And (Cur < NIt) Then CurItem := DI(Cur) Else CurItem := Nil;
End;

{ un element choisi (ou courant) est une archive du disque }
Function FsArcChosen : Boolean;
Var K : LongInt; Any : Boolean;
Begin
  FsArcChosen := False;
  If View <> vwFs Then Exit;
  Any := SelCount > 0;
  For K := 0 To NIt - 1 Do
    If (It(K)^.Kind = ikArc) And (It(K)^.Sel Or ((Not Any) And (CurItem = It(K)))) Then
    Begin
      FsArcChosen := True;
      Exit;
    End;
End;

Procedure CalcEnables;
Var Some, Wr : Boolean;
Begin
  Some := (SelCount > 0) Or (CurItem <> Nil);
  Wr := (View = vwArc) And ArcCanWrite(ArcFormat);
  EnAdd := ((View = vwFs) And Some) Or Wr;
  EnExtract := (View = vwArc) Or FsArcChosen;
  EnTest := EnExtract;
  EnCopy := ((View = vwFs) Or (View = vwArc)) And Some;
  EnMove := ((View = vwFs) And Some) Or (Wr And Some);
  EnDelete := ((View = vwFs) And Some) Or (Wr And Some);
  EnInfo := (View = vwArc) Or ((View <> vwDrives) And (CurItem <> Nil)) Or ((View = vwDrives) And (CurItem <> Nil));
End;

Function TbEnabled(I : LongInt) : Boolean;
Begin
  Case I Of
    0 : TbEnabled := EnAdd;
    1 : TbEnabled := EnExtract;
    2 : TbEnabled := EnTest;
    3 : TbEnabled := EnCopy;
    4 : TbEnabled := EnMove;
    5 : TbEnabled := EnDelete;
  Else
    TbEnabled := EnInfo;
  End;
End;

{ --- dessin --- }

Procedure DrawToolbar;
Var K, X, Y, CX : LongInt; En : Boolean; T : String;
Begin
  If TbH = 0 Then Exit;
  Fill(0, 0, CW - 1, TbH - 1, kGris);
  For K := 0 To 6 Do
  Begin
    En := TbEnabled(K);
    Raised(TbX1[K], 3, TbX2[K], 46, (TbPress = K) And (TbHot = K));
    CX := (TbX1[K] + TbX2[K]) Div 2;
    X := CX - 12; Y := 5;
    If (TbPress = K) And (TbHot = K) Then
    Begin
      Inc(X); Inc(Y);
    End;
    IcGray := Not En;
    Case K Of
      0 : TbPlus(X, Y);
      1 : TbMinus(X, Y);
      2 : TbCheck(X, Y);
      3 : TbCopy(X, Y);
      4 : TbMove(X, Y);
      5 : TbCross(X, Y);
      6 : TbInfo(X, Y);
    End;
    IcGray := False;
    T := TbLabel(K);
    If En Then Txt(X + 12 - Length(T) * 4, Y + 24, T, kNoir) Else TxtGray(X + 12 - Length(T) * 4, Y + 24, T);
  End;
  HL(0, CW - 1, TbH - 2, kGrisF);
  HL(0, CW - 1, TbH - 1, kBlanc);
End;

Procedure DrawAddrBar;
Var D : Boolean;
Begin
  Fill(0, TbH, CW - 1, LY1 - 1, kGris);
  D := ParPress;
  Raised(4, AdY, 27, AdY + 21, D);
  IcGray := View = vwDrives;
  If D Then IcoParent(9, AdY + 4) Else IcoParent(8, AdY + 3);
  IcGray := False;
  { cadre en creux autour du champ }
  Edge(31, AdY, CW - 5, AdY + 21, kGrisF, kBlanc);
End;

Procedure DrawIcon(P : PItem; X, Y : LongInt);
Begin
  Case P^.Kind Of
    ikDir : IcoFolder(X, Y);
    ikArc : IcoArc(X, Y);
    ikDrive : IcoDrive(X, Y, P^.Attr = 1);
  Else
    IcoFile(X, Y);
  End;
End;

Function AttrText(A : LongInt) : String;
Var S : String;
Begin
  S := '';
  If (A And $10) <> 0 Then S := S + 'D';
  If (A And $01) <> 0 Then S := S + 'R';
  If (A And $02) <> 0 Then S := S + 'H';
  If (A And $04) <> 0 Then S := S + 'S';
  If (A And $20) <> 0 Then S := S + 'A';
  AttrText := S;
End;

Function CellText(P : PItem; C : LongInt) : String;
Var S : String;
Begin
  S := '';
  Case ColKey[C] Of
    skName :
      Begin
        If P^.Kind = ikDrive Then S := P^.Name + '  ' + P^.Method Else S := P^.Name;
        If P^.Crypted And (P^.Kind <> ikDir) Then S := S + ' *';
      End;
    skType : S := P^.Typ;
    skSize :
      If P^.Kind = ikDrive Then
      Begin
        If P^.Size > 0 Then
        Begin
          If P^.Size >= 1048576 Then S := UNum(P^.Size Div 1048576) + ' Go'
          Else If P^.Size >= 10240 Then S := UNum(P^.Size Div 1024) + ' Mo'
          Else S := UNum(P^.Size) + ' Ko';
        End;
      End
      Else If (P^.Kind <> ikDir) Or (View = vwArc) Then S := USize(P^.Size);
    skFree :
      If P^.Size > 0 Then
      Begin
        If P^.Free >= 1048576 Then S := UNum(P^.Free Div 1048576) + ' Go'
        Else If P^.Free >= 10240 Then S := UNum(P^.Free Div 1024) + ' Mo'
        Else S := UNum(P^.Free) + ' Ko';
      End;
    skPacked : S := USize(P^.Packed);
    skRatio : S := URatio(P^.Size, P^.Packed);
    skDate : S := UDate(P^.DT);
    skAttr : S := AttrText(P^.Attr);
    skMethod : S := P^.Method;
    skCrc : If (P^.Kind <> ikDir) And (P^.Crc <> 0) Then S := UHex8(P^.Crc);
  End;
  CellText := S;
End;

Procedure DrawHeader;
Var X, I, W, Y, A : LongInt; T : String;
Begin
  X := LX1 + 2; Y := LY1 + 2;
  ClipTo(LX1 + 2, Y, LX2 - 2, Y + HdrH - 1);
  For I := 0 To ColN - 1 Do
  Begin
    W := ColW[I];
    Raised(X, Y, X + W - 1, Y + HdrH - 1, False);
    T := ColT[I];
    If ColKey[I] = SortKey Then T := UCut(T, (W - 20) Div 8) Else T := UCut(T, (W - 8) Div 8);
    If ColR[I] And (ColKey[I] <> SortKey) Then Txt(X + W - 5 - Length(T) * 8, Y + 2, T, kNoir)
    Else Txt(X + 5, Y + 2, T, kNoir);
    If ColKey[I] = SortKey Then
    Begin
      { fleche du tri : vers le haut (croissant) ou le bas }
      For A := 0 To 3 Do
        If SortDesc = 0 Then HL(X + W - 12 - A, X + W - 12 + A, Y + 7 + A, kNoir)
        Else HL(X + W - 12 - A, X + W - 12 + A, Y + 13 - A, kNoir);
    End;
    X := X + W;
  End;
  If X <= LX2 - 2 Then Raised(X, Y, LX2 - 2, Y + HdrH - 1, False);
  ClipAll;
End;

Procedure DrawRow(R : LongInt);
Var X, Y, I, W, Fg, Bg, N : LongInt; T : String; P : PItem; Foc : Boolean;
Begin
  Y := RY1 + (R - Top) * RowH;
  If (R < Top) Or (R >= Top + VisRows) Then Exit;
  ClipTo(LX1 + 2, Y, SbX1 - 1, UMin(Y + RowH - 1, LY2 - 2));
  If R >= NIt Then
  Begin
    Fill(LX1 + 2, Y, SbX1 - 1, Y + RowH - 1, kBlanc);
    ClipAll;
    Exit;
  End;
  P := DI(R);
  If P^.Sel Then
  Begin
    Bg := kMarine; Fg := kBlanc;
  End
  Else
  Begin
    Bg := kBlanc; Fg := kNoir;
  End;
  Fill(LX1 + 2, Y, SbX1 - 1, Y + RowH - 1, kBlanc);
  X := LX1 + 2;
  For I := 0 To ColN - 1 Do
  Begin
    W := ColW[I];
    ClipTo(X, Y, UMin(X + W - 1, SbX1 - 1), UMin(Y + RowH - 1, LY2 - 2));
    If I = 0 Then
    Begin
      DrawIcon(P, X + 3, Y + 1);
      T := UCut(CellText(P, I), (W - 26) Div 8);
      If P^.Sel Then Fill(X + 21, Y + 1, X + W - 1, Y + RowH - 2, Bg);
      Txt(X + 23, Y + 1, T, Fg);
    End
    Else
    Begin
      N := (W - 8) Div 8;
      T := UCut(CellText(P, I), N);
      If P^.Sel Then Fill(X, Y + 1, X + W - 1, Y + RowH - 2, Bg);
      If ColR[I] Then Txt(X + W - 5 - Length(T) * 8, Y + 1, T, Fg) Else Txt(X + 4, Y + 1, T, Fg);
    End;
    X := X + W;
  End;
  ClipTo(LX1 + 2, Y, SbX1 - 1, UMin(Y + RowH - 1, LY2 - 2));
  If P^.Sel Then Fill(X, Y + 1, SbX1 - 1, Y + RowH - 2, Bg);
  { element courant : cadre pointille }
  Foc := R = Cur;
  If Foc Then
  Begin
    For I := LX1 + 21 To SbX1 - 2 Do
      If (I And 1) = 0 Then
      Begin
        Px(I, Y, kNoir); Px(I, Y + RowH - 1, kNoir);
      End;
    For I := Y To Y + RowH - 1 Do
      If (I And 1) = 0 Then
      Begin
        Px(LX1 + 21, I, kNoir); Px(SbX1 - 2, I, kNoir);
      End;
  End;
  ClipAll;
End;

Procedure DrawList;
Var R : LongInt;
Begin
  Edge(LX1, LY1, LX2, LY2, kGrisF, kBlanc);
  Edge(LX1 + 1, LY1 + 1, LX2 - 1, LY2 - 1, kNoir, kGris);
  DrawHeader;
  For R := Top To Top + VisRows - 1 Do DrawRow(R);
  R := RY1 + VisRows * RowH;
  If R <= LY2 - 2 Then Fill(LX1 + 2, R, SbX1 - 1, LY2 - 2, kBlanc);
  { place de la barre de defilement (controle de PM par-dessus) }
  Fill(SbX1, RY1, LX2 - 2, LY2 - 2, kGris);
  If NIt = 0 Then
  Begin
    ClipTo(LX1 + 2, RY1, SbX1 - 1, LY2 - 2);
    If View = vwArc Then Txt(LX1 + 24, RY1 + 4, '(dossier vide)', kGrisF)
    Else Txt(LX1 + 24, RY1 + 4, '(aucun '#130'l'#130'ment)', kGrisF);
    ClipAll;
  End;
End;

Function SelBytes : LongInt;
Var K, S : LongInt;
Begin
  S := 0;
  For K := 0 To NIt - 1 Do
    If It(K)^.Sel And (It(K)^.Kind <> ikDrive) Then S := S + It(K)^.Size;
  SelBytes := S;
End;

Procedure DrawStatus;
Var X1, X2, X3, X4, N, F, T, K : LongInt; S : String; P : PItem;

  Procedure Pane(A, B : LongInt; Const S : String);
  Begin
    Edge(A, CH - StH + 3, B, CH - 2, kGrisF, kBlanc);
    ClipTo(A + 1, CH - StH + 3, B - 1, CH - 2);
    Txt(A + 4, CH - StH + 4, S, kNoir);
    ClipAll;
  End;

Begin
  If StH = 0 Then Exit;
  Fill(0, CH - StH, CW - 1, CH - 1, kGris);
  HL(0, CW - 1, CH - StH, kBlanc);
  N := SelCount;
  If N <= 1 Then S := UNum(N) + ' objet s'#130'lectionn'#130
  Else S := UNum(N) + ' objets s'#130'lectionn'#130's';
  F := 0; T := 0;
  For K := 0 To NIt - 1 Do
    If It(K)^.Kind <> ikDir Then
    Begin
      Inc(F);
      If (It(K)^.Kind <> ikDrive) And (T >= 0) Then
      Begin
        T := T + It(K)^.Size;
        If T < 0 Then T := -1;
      End;
    End;
  { cases : selection, taille de la selection, total, date courante }
  X1 := 2; X2 := X1 + UMax(180, (CW * 28) Div 100);
  X3 := X2 + UMax(88, (CW * 14) Div 100);
  X4 := CW - 3 - 124;
  If X4 < X3 + 200 Then X4 := CW - 1;      { fenetre etroite : pas de case de date }
  Pane(X1, X2 - 2, S);
  S := '';
  If N > 0 Then
  Begin
    K := SelBytes;
    If (K > 0) Or (View = vwArc) Then S := USizeKo(K);
  End;
  Pane(X2, X3 - 2, S);
  If View = vwDrives Then S := 'Total : ' + UNum(NIt) + ' lecteur(s)'
  Else
  Begin
    If F = 1 Then S := 'Total : 1 fichier, ' Else S := 'Total : ' + UNum(F) + ' fichiers, ';
    If T < 0 Then S := S + '>2 Go'
    Else If T < 10485760 Then S := S + UNum((T + 1023) Div 1024) + ' Ko'
    Else S := S + UNum(T Div 1048576) + ' Mo';
  End;
  Pane(X3, X4 - 2, S);
  P := CurItem;
  S := '';
  If P <> Nil Then S := UDate(P^.DT);
  If X4 < CW - 1 Then Pane(X4, CW - 3, S);
End;

Procedure RenderAll;
Begin
  ImgSize(CW, CH);
  Geometry;
  CalcEnables;
  DrawToolbar;
  DrawAddrBar;
  DrawList;
  DrawStatus;
End;

{ recopie de l'image hors des controles de PM (champ d'adresse, barre de
  defilement) }
Procedure BlitAll(Hps : LongInt);
Begin
  Blit(Hps, 0, 0, CW - 1, AdY);
  Blit(Hps, 0, AdY + 1, 31, AdY + 20);
  Blit(Hps, CW - 5, AdY + 1, CW - 1, AdY + 20);
  Blit(Hps, 0, AdY + 21, CW - 1, RY1 - 1);
  Blit(Hps, 0, RY1, SbX1 - 1, LY2 - 2);
  Blit(Hps, LX2 - 1, RY1, CW - 1, LY2 - 2);
  Blit(Hps, 0, LY2 - 1, CW - 1, CH - 1);
End;

Procedure SyncScroll;
Var N, V : LongInt;
Begin
  If HSb = 0 Then Exit;
  N := NIt; V := VisRows;
  Dmy := WinSendMsg(HSb, SBM_SETTHUMBSIZE, (V And $FFFF) Or ((UMax(N, 1) And $FFFF) Shl 16), 0);
  Dmy := WinSendMsg(HSb, SBM_SETSCROLLBAR, Top, (UMax(0, N - V) And $FFFF) Shl 16);
  Dmy := WinEnableWindow(HSb, Ord(N > V));
End;

{ place des controles selon la taille de la fenetre }
Procedure PlaceControls;
Begin
  Geometry;
  If HAddr <> 0 Then Dmy := WinSetWindowPos(HAddr, 0, 32, CH - (AdY + 21), CW - 37, 20, SWP_MOVE Or SWP_SIZE);
  If HSb <> 0 Then
    Dmy := WinSetWindowPos(HSb, 0, SbX1, CH - (LY2 - 1), SbW, (LY2 - 2) - RY1 + 1, SWP_MOVE Or SWP_SIZE);
  ClampTop;
  SyncScroll;
End;

Procedure Repaint;
Var Hps : LongInt;
Begin
  If (Client = 0) Or (Fb = Nil) Then Exit;
  Hps := WinGetPS(Client);
  If Hps = 0 Then Exit;
  RenderAll;
  BlitAll(Hps);
  Dmy := WinReleasePS(Hps);
  SyncScroll;
End;

{ ==================================================================== }
{ Messages                                                              }
{ ==================================================================== }

Const
  AppTitle = 'Archive compress'#130;

Procedure MClr;
Begin
  MsgLen := 0;
End;

Procedure MAddS(Const S : String);
Var K : LongInt;
Begin
  For K := 1 To Length(S) Do
    If MsgLen < 4000 Then
    Begin
      MsgBuf[MsgLen] := Ord(S[K]);
      Inc(MsgLen);
    End;
End;

Function DlgOwner : LongInt; Forward;

Function MShow(Const Cap : String; Fl : LongInt) : LongInt;
Begin
  MsgBuf[MsgLen] := 0;
  MShow := WinMessageBox(HWND_DESKTOP, DlgOwner, LongInt(@MsgBuf), UZ2(Cap), 0, Fl Or MB_MOVEABLE);
End;

Function Ask(Const Text : String; Fl : LongInt) : LongInt;
Begin
  MClr;
  MAddS(Text);
  Ask := MShow(AppTitle, Fl);
End;

{ ==================================================================== }
{ Menus (gabarit de PM ; sous-menus emboites)                           }
{ ==================================================================== }

Var
  MnTpl : Array[0..8191] Of Byte;
  MnLen, MnCnt, MnDepth : LongInt;
  MnHdrS, MnCntS : Array[0..7] Of LongInt;

Procedure MAdd(Id : LongInt; Const S : String);
Begin
  If Id = 0 Then US16(@MnTpl, MnLen, MIS_SEPARATOR) Else US16(@MnTpl, MnLen, MIS_TEXT);
  US16(@MnTpl, MnLen + 2, 0);
  US16(@MnTpl, MnLen + 4, Id);
  MnLen := MnLen + 6;
  If Id <> 0 Then
  Begin
    UPutZ(LongInt(@MnTpl) + MnLen, S);
    MnLen := MnLen + Length(S) + 1;
  End;
  Inc(MnCnt);
End;

Procedure MSubBegin(Id : LongInt; Const S : String);
Begin
  US16(@MnTpl, MnLen, MIS_TEXT Or MIS_SUBMENU);
  US16(@MnTpl, MnLen + 2, 0);
  US16(@MnTpl, MnLen + 4, Id);
  MnLen := MnLen + 6;
  UPutZ(LongInt(@MnTpl) + MnLen, S);
  MnLen := MnLen + Length(S) + 1;
  MnCntS[MnDepth] := MnCnt + 1;
  MnHdrS[MnDepth] := MnLen;
  Inc(MnDepth);
  MnLen := MnLen + 6;
  MnCnt := 0;
End;

Procedure MSubEnd;
Begin
  Dec(MnDepth);
  US16(@MnTpl, MnHdrS[MnDepth], MnLen - MnHdrS[MnDepth]);
  US16(@MnTpl, MnHdrS[MnDepth] + 2, 0);
  US16(@MnTpl, MnHdrS[MnDepth] + 4, MnCnt);
  MnCnt := MnCntS[MnDepth];
End;

{ formats proposes dans Options -> Format par defaut (et la boite Ajouter) }
Function FmtListN : LongInt;
Begin
  FmtListN := 11;
End;

Function FmtList(I : LongInt) : LongInt;
Begin
  Case I Of
    0 : FmtList := AF_ZIP;
    1 : FmtList := AF_ARJ;
    2 : FmtList := AF_LZH;
    3 : FmtList := AF_ARC;
    4 : FmtList := AF_ZOO;
    5 : FmtList := AF_GZ;
    6 : FmtList := AF_TAR;
    7 : FmtList := AF_TGZ;
    8 : FmtList := AF_BZ2;
    9 : FmtList := AF_XZ;
  Else
    FmtList := AF_PAK;
  End;
End;

Function LvlName(L : LongInt) : String;
Begin
  Case L Of
    AL_STORE : LvlName := 'Sans compression';
    AL_FAST : LvlName := 'Rapide';
    AL_NORMAL : LvlName := 'Normal';
  Else
    LvlName := 'Maximal';
  End;
End;

Procedure BuildMenu;
Var K, F : LongInt;
Begin
  MnLen := 6; MnCnt := 0; MnDepth := 0;
  MSubBegin(300, '~Fichier');
  MAdd(cmOpenArc, '~Ouvrir...'#9'Ctrl+O');
  MAdd(cmNewArc, '~Nouvelle archive...');
  MAdd(0, '');
  MAdd(cmOpenItem, 'Ou~vrir l'''#130'l'#130'ment'#9'Entr'#130'e');
  MAdd(cmProps, '~Propri'#130't'#130's...'#9'Alt+Entr'#130'e');
  MAdd(0, '');
  MAdd(cmCloseArc, '~Fermer l''archive');
  MAdd(0, '');
  MAdd(cmQuit, '~Quitter'#9'F3');
  MSubEnd;
  MSubBegin(301, '~'#144'dition');
  MAdd(cmSelAll, 'S'#130'lectionner ~tout'#9'Ctrl+A');
  MAdd(cmDeselAll, '~D'#130's'#130'lectionner tout');
  MAdd(cmInvert, '~Inverser la s'#130'lection'#9'*');
  MAdd(0, '');
  MAdd(cmSelMask, 'S'#130'lectionner par ~masque...'#9'+');
  MSubEnd;
  MSubBegin(302, '~Affichage');
  MAdd(cmRefresh, '~Actualiser'#9'Ctrl+R');
  MAdd(cmParent, 'Dossier ~parent'#9'Retour arri'#138're');
  MAdd(cmRoot, '~Racine');
  MAdd(cmDrives, '~Lecteurs');
  MAdd(0, '');
  MAdd(cmSortName, 'Trier par ~nom');
  MAdd(cmSortSize, 'Trier par ~taille');
  MAdd(cmSortDate, 'Trier par ~date');
  MAdd(cmSortType, 'Trier par t~ype');
  MAdd(0, '');
  MAdd(cmToolbar, 'Barre d''~outils');
  MAdd(cmStatus, 'Barre d'''#130'~tat');
  MSubEnd;
  MSubBegin(303, '~Commandes');
  MAdd(cmAdd, '~Ajouter...'#9'Alt+A');
  MAdd(cmExtract, '~Extraire...'#9'Alt+E');
  MAdd(cmTest, '~Tester'#9'Alt+T');
  MAdd(0, '');
  MAdd(cmCopyTo, '~Copier vers...'#9'F5');
  MAdd(cmMoveTo, '~D'#130'placer vers...'#9'F6');
  MAdd(cmDelete, '~Supprimer'#9'Suppr');
  MAdd(0, '');
  MAdd(cmInfo, '~Informations'#9'Alt+I');
  MSubEnd;
  MSubBegin(304, '~Options');
  MSubBegin(310, 'Format par ~d'#130'faut');
  For K := 0 To FmtListN - 1 Do
  Begin
    F := FmtList(K);
    MAdd(cmFmtBase + F, ArcFormatName(F));
  End;
  MSubEnd;
  MSubBegin(311, '~Niveau de compression');
  MAdd(cmLvlBase + AL_STORE, '~Sans compression');
  MAdd(cmLvlBase + AL_FAST, '~Rapide');
  MAdd(cmLvlBase + AL_NORMAL, '~Normal');
  MAdd(cmLvlBase + AL_MAX, '~Maximal');
  MSubEnd;
  MAdd(0, '');
  MAdd(cmAskRepl, 'Demander avant de ~remplacer');
  MSubEnd;
  MSubBegin(305, '~Aide');
  MAdd(cmHelp, '~Index de l''aide'#9'F1');
  MAdd(cmFormats, '~Formats pris en charge');
  MAdd(cmKeys, '~Raccourcis clavier');
  MAdd(0, '');
  MAdd(cmAbout, '~A propos d''Archive compress'#130);
  MSubEnd;
  US16(@MnTpl, 0, MnLen); US16(@MnTpl, 2, 0); US16(@MnTpl, 4, MnCnt);
  MenuH := WinCreateMenu(Frame, LongInt(@MnTpl));
End;

Procedure MenuCheck(Id : LongInt; On : Boolean);
Begin
  If MenuH = 0 Then Exit;
  If On Then Dmy := WinSendMsg(MenuH, MM_SETITEMATTR, Id Or $10000, MIA_CHECKED Or (MIA_CHECKED Shl 16))
  Else Dmy := WinSendMsg(MenuH, MM_SETITEMATTR, Id Or $10000, MIA_CHECKED);
End;

Procedure MenuEnable(Id : LongInt; On : Boolean);
Begin
  If MenuH = 0 Then Exit;
  If On Then Dmy := WinSendMsg(MenuH, MM_SETITEMATTR, Id Or $10000, MIA_DISABLED)
  Else Dmy := WinSendMsg(MenuH, MM_SETITEMATTR, Id Or $10000, MIA_DISABLED Or (MIA_DISABLED Shl 16));
End;

Procedure SyncMenu;
Var K, F : LongInt; Some : Boolean;
Begin
  If MenuH = 0 Then Exit;
  CalcEnables;
  Some := (SelCount > 0) Or (CurItem <> Nil);
  MenuEnable(cmAdd, EnAdd);
  MenuEnable(cmExtract, EnExtract);
  MenuEnable(cmTest, EnTest);
  MenuEnable(cmCopyTo, EnCopy);
  MenuEnable(cmMoveTo, EnMove);
  MenuEnable(cmDelete, EnDelete);
  MenuEnable(cmInfo, EnInfo);
  MenuEnable(cmOpenItem, CurItem <> Nil);
  MenuEnable(cmProps, Some Or (View = vwArc));
  MenuEnable(cmCloseArc, View = vwArc);
  MenuEnable(cmParent, View <> vwDrives);
  MenuEnable(cmRoot, View <> vwDrives);
  MenuEnable(cmSelAll, NIt > 0);
  MenuEnable(cmDeselAll, NIt > 0);
  MenuEnable(cmInvert, NIt > 0);
  MenuEnable(cmSelMask, NIt > 0);
  MenuCheck(cmSortName, SortKey = skName);
  MenuCheck(cmSortSize, SortKey = skSize);
  MenuCheck(cmSortDate, SortKey = skDate);
  MenuCheck(cmSortType, SortKey = skType);
  MenuCheck(cmToolbar, ShowTool);
  MenuCheck(cmStatus, ShowStat);
  MenuCheck(cmAskRepl, AskRepl);
  For K := 0 To FmtListN - 1 Do
  Begin
    F := FmtList(K);
    MenuCheck(cmFmtBase + F, F = DefFmt);
    MenuEnable(cmFmtBase + F, ArcCanWrite(F));
  End;
  For K := AL_STORE To AL_MAX Do MenuCheck(cmLvlBase + K, K = DefLvl);
End;

{ menu contextuel }
Var
  PopTpl : Array[0..2047] Of Byte;
  PopLen, PopCnt : LongInt;

Procedure PAdd(Id : LongInt; Const S : String);
Begin
  If Id = 0 Then US16(@PopTpl, PopLen, MIS_SEPARATOR) Else US16(@PopTpl, PopLen, MIS_TEXT);
  US16(@PopTpl, PopLen + 2, 0);
  US16(@PopTpl, PopLen + 4, Id);
  PopLen := PopLen + 6;
  If Id <> 0 Then
  Begin
    UPutZ(LongInt(@PopTpl) + PopLen, S);
    PopLen := PopLen + Length(S) + 1;
  End;
  Inc(PopCnt);
End;

Procedure Context(X, Y : LongInt);
Begin
  CalcEnables;
  PopLen := 6; PopCnt := 0;
  PAdd(cmOpenItem, '~Ouvrir');
  PAdd(0, '');
  If EnAdd Then PAdd(cmAdd, '~Ajouter '#133' l''archive...');
  If EnExtract Then
  Begin
    PAdd(cmExtract, '~Extraire...');
    PAdd(cmExtractHere, 'Extraire ~ici');
  End;
  If EnTest Then PAdd(cmTest, '~Tester');
  PAdd(0, '');
  If EnCopy Then PAdd(cmCopyTo, '~Copier vers...');
  If EnMove Then PAdd(cmMoveTo, '~D'#130'placer vers...');
  If EnDelete Then PAdd(cmDelete, '~Supprimer');
  PAdd(0, '');
  PAdd(cmProps, '~Propri'#130't'#130's');
  US16(@PopTpl, 0, PopLen); US16(@PopTpl, 2, 0); US16(@PopTpl, 4, PopCnt);
  If CtxMenu <> 0 Then Dmy := WinDestroyWindow(CtxMenu);
  CtxMenu := WinCreateMenu(HWND_DESKTOP, LongInt(@PopTpl));
  If CtxMenu <> 0 Then Dmy := WinPopupMenu(Client, Client, CtxMenu, X, Y, cmOpenItem, 0);
End;

{ ==================================================================== }
{ Boites de dialogue (cadre de PM, zone cliente grise ; emboitables)    }
{ ==================================================================== }
{ Genres : 1 choix de fichier ou de dossier ; 2 Ajouter ; 3 Extraire ;
  4 destination (Copier, Deplacer) ; 5 masque ; 6 informations ;
  7 progression ; 8 formats ; 9 a propos. Les boutons OK, Annuler et
  Aide sont en bas a gauche, comme dans OS/2. }

Const
  MaxDlg = 4;

Var
  DlgFr, DlgCl, DlgKind, DlgW, DlgH, DlgEnd, DLv : LongInt;
  DlgReg : Boolean;
  DsFr, DsCl, DsKind, DsW, DsH, DsEnd : Array[0..MaxDlg - 1] Of LongInt;
  { mnemoniques (~) des boutons et cases de la boite : Alt+lettre }
  MnKey : Array[0..MaxDlg * 16 - 1] Of Char;
  MnWin, MnId, MnKind : Array[0..MaxDlg * 16 - 1] Of LongInt;
  MnNs : Array[0..MaxDlg - 1] Of LongInt;
  PaintH : LongInt;

Procedure DlgCmd(Id : LongInt); Forward;
Procedure DlgCtl(Id, Code : LongInt); Forward;
Procedure DlgPaint(Ps, Kind : LongInt); Forward;
Procedure DlgTimer; Forward;

Function DlgOwner : LongInt;
Begin
  If DLv > 0 Then DlgOwner := DlgFr Else DlgOwner := Frame;
End;

Procedure MnReg(Const T : String; H, Id, Kind : LongInt);
Var K, L : LongInt;
Begin
  K := Pos('~', T);
  L := DLv - 1;
  If (L < 0) Or (K = 0) Or (K >= Length(T)) Or (MnNs[L] > 15) Then Exit;
  MnKey[L * 16 + MnNs[L]] := UpCase(T[K + 1]);
  MnWin[L * 16 + MnNs[L]] := H; MnId[L * 16 + MnNs[L]] := Id; MnKind[L * 16 + MnNs[L]] := Kind;
  Inc(MnNs[L]);
End;

Function MnHit(Ch : LongInt) : Boolean;
Var K, L, I : LongInt;
Begin
  MnHit := False;
  L := DLv - 1;
  If L < 0 Then Exit;
  For K := 0 To MnNs[L] - 1 Do
  Begin
    I := L * 16 + K;
    If MnKey[I] = UpCase(Chr(Ch)) Then
    Begin
      MnHit := True;
      Case MnKind[I] Of
        0 : DlgCmd(MnId[I]);
        1 :
          Begin
            Dmy := WinSendMsg(MnWin[I], BM_SETCHECK, Ord(WinSendMsg(MnWin[I], BM_QUERYCHECK, 0, 0) = 0), 0);
            DlgCtl(MnId[I], BN_CLICKED);
          End;
        2 :
          Begin
            Dmy := WinSendMsg(MnWin[I], BM_SETCHECK, 1, 0);
            DlgCtl(MnId[I], BN_CLICKED);
          End;
        3 : Dmy := WinSetFocus(HWND_DESKTOP, MnWin[I]);
      End;
      Exit;
    End;
  End;
End;

Function DlgProc(H, Msg, Mp1, Mp2 : LongInt) : LongInt;
Var Ps, Fl, Vk, K, Lv : LongInt; Rc : Array[0..3] Of LongInt;
Begin
  DlgProc := 0;
  { niveau de la boite qui recoit le message }
  Lv := -1;
  For K := 0 To DLv - 2 Do If DsCl[K] = H Then Lv := K;
  If H = DlgCl Then Lv := DLv - 1;
  Case Msg Of
    WM_PAINT :
      Begin
        Ps := WinBeginPaint(H, 0, 0);
        Dmy := WinQueryWindowRect(H, LongInt(@Rc));
        Dmy := WinFillRect(Ps, LongInt(@Rc), CLR_PALEGRAY);
        If Lv = DLv - 1 Then
        Begin
          PaintH := DlgH;
          DlgPaint(Ps, DlgKind);
        End
        Else If Lv >= 0 Then
        Begin
          PaintH := DsH[Lv];
          DlgPaint(Ps, DsKind[Lv]);
        End;
        Dmy := WinEndPaint(Ps);
      End;
    WM_TIMER : If (H = DlgCl) Then DlgTimer;
    WM_COMMAND : If H = DlgCl Then DlgCmd(ULo16(Mp1));
    WM_CONTROL : If H = DlgCl Then DlgCtl(ULo16(Mp1), UHi16(Mp1));
    WM_CHAR :
      Begin
        Fl := ULo16(Mp1); Vk := UHi16(Mp2);
        DlgProc := 1;
        If H <> DlgCl Then
        Else If ((Fl And KC_KEYUP) = 0) And ((Fl And KC_VIRTUALKEY) <> 0) And ((Vk = VK_ENTER) Or (Vk = VK_NEWLINE)) Then
          DlgCmd(ID_OK)
        Else If ((Fl And KC_KEYUP) = 0) And ((Fl And KC_VIRTUALKEY) <> 0) And (Vk = VK_ESC) Then
          DlgCmd(ID_CANCEL)
        Else If ((Fl And KC_KEYUP) = 0) And ((Fl And KC_VIRTUALKEY) <> 0) And (Vk = VK_F1) Then
          DlgCmd(ID_HELP)
        Else If ((Fl And KC_KEYUP) = 0) And ((Fl And KC_ALT) <> 0) And ((Fl And KC_CHAR) <> 0) And
                MnHit(ULo16(Mp2) And 255) Then
          DlgProc := 1
        Else DlgProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
      End;
    WM_CLOSE : If H = DlgCl Then DlgCmd(ID_CANCEL);
    WM_USER + 77 : If H = DlgCl Then Dmy := WinSetFocus(HWND_DESKTOP, Mp1);
  Else
    DlgProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
  End;
End;

Function DlgOpen(Const Title : String; Kind, W, H : LongInt; Show : Boolean) : Boolean;
Var Fl, X, Y : LongInt; Rc : Array[0..3] Of LongInt;
Begin
  DlgOpen := False;
  If DLv >= MaxDlg Then Exit;
  If Not DlgReg Then
  Begin
    Dmy := WinRegisterClass(Hab, UZ('ArchiveDlg'), LongInt(@DlgProc), 0, 0);
    DlgReg := True;
  End;
  If DLv > 0 Then
  Begin
    DsFr[DLv - 1] := DlgFr; DsCl[DLv - 1] := DlgCl; DsKind[DLv - 1] := DlgKind;
    DsW[DLv - 1] := DlgW; DsH[DLv - 1] := DlgH; DsEnd[DLv - 1] := DlgEnd;
  End;
  Inc(DLv);
  MnNs[DLv - 1] := 0;
  DlgW := W; DlgH := H; DlgKind := Kind; DlgEnd := 0;
  Fl := FCF_TITLEBAR Or FCF_SYSMENU Or FCF_DLGBORDER;
  DlgCl := 0;
  DlgFr := WinCreateStdWindow(HWND_DESKTOP, 0, LongInt(@Fl), UZ('ArchiveDlg'), UZ2(Title), 0, 0, 0,
                              LongInt(@DlgCl));
  If DlgFr = 0 Then
  Begin
    Dec(DLv);
    If DLv > 0 Then
    Begin
      DlgFr := DsFr[DLv - 1]; DlgCl := DsCl[DLv - 1]; DlgKind := DsKind[DLv - 1];
      DlgW := DsW[DLv - 1]; DlgH := DsH[DLv - 1]; DlgEnd := DsEnd[DLv - 1];
    End;
    Exit;
  End;
  DlgOpen := True;
  Rc[0] := 0; Rc[1] := 0; Rc[2] := W; Rc[3] := H;
  Dmy := WinCalcFrameRect(DlgFr, LongInt(@Rc), 0);
  W := Rc[2] - Rc[0]; H := Rc[3] - Rc[1];
  X := UMax(0, (WinQuerySysValue(HWND_DESKTOP, SV_CXSCREEN) - W) Div 2);
  Y := UMax(0, (WinQuerySysValue(HWND_DESKTOP, SV_CYSCREEN) - H) Div 2);
  If Show Then Fl := SWP_SIZE Or SWP_MOVE Or SWP_ZORDER Or SWP_SHOW Or SWP_ACTIVATE
  Else Fl := SWP_SIZE Or SWP_MOVE;
  Dmy := WinSetWindowPos(DlgFr, HWND_TOP, X, Y, W, H, Fl);
End;

Procedure GrayBack(H : LongInt);
Var C : LongInt;
Begin
  C := CLR_PALEGRAY;
  Dmy := WinSetPresParam(H, 4, 4, LongInt(@C));
End;

Function DCtl(Cls, Txt : LongInt; Style, X, Y, W, H, Id : LongInt) : LongInt;
Var R : LongInt;
Begin
  R := WinCreateWindow(DlgCl, Cls, Txt, WS_VISIBLE Or Style, X, DlgH - Y - H, W, H, DlgCl, HWND_TOP, Id, 0, 0);
  If (Cls = WC_BUTTON) Or (Cls = WC_STATIC) Then GrayBack(R);
  DCtl := R;
End;

Function DLabel(Const S : String; X, Y, W : LongInt) : LongInt;
Var R : LongInt;
Begin
  R := DCtl(WC_STATIC, UZ(S), SS_TEXT Or DT_VCENTER Or $2000, X, Y, W, 20, 0);
  DLabel := R;
End;

Function DEdit(X, Y, W, Id, Lim : LongInt) : LongInt;
Var R : LongInt;
Begin
  R := DCtl(WC_ENTRYFIELD, UZ(''), WS_TABSTOP Or ES_AUTOSCROLL Or ES_MARGIN, X, Y, W, 20, Id);
  Dmy := WinSendMsg(R, EM_SETTEXTLIMIT, Lim, 0);
  DEdit := R;
End;

Function DBtn(Const T : String; Style, X, Y, W, Id : LongInt) : LongInt;
Var R : LongInt;
Begin
  R := DCtl(WC_BUTTON, UZ(T), WS_TABSTOP Or Style, X, Y, W, 26, Id);
  MnReg(T, R, Id, 0);
  DBtn := R;
End;

Function DCheck(Const T : String; Style, X, Y, W, Id : LongInt) : LongInt;
Var R : LongInt;
Begin
  R := DCtl(WC_BUTTON, UZ(T), WS_TABSTOP Or Style, X, Y, W, 18, Id);
  If (Style And BS_AUTORADIOBUTTON) <> 0 Then MnReg(T, R, Id, 2) Else MnReg(T, R, Id, 1);
  DCheck := R;
End;

{ OK, Annuler, Aide en bas a gauche }
Procedure DButtons(Const OkT : String; Help : Boolean);
Var W : LongInt;
Begin
  W := UMax(96, Length(OkT) * 8 + 24);
  Dmy := DBtn(OkT, BS_PUSHBUTTON Or BS_DEFAULT Or WS_GROUP, 10, DlgH - 36, W, ID_OK);
  Dmy := DBtn('Annuler', BS_PUSHBUTTON, 16 + W, DlgH - 36, 96, ID_CANCEL);
  If Help Then Dmy := DBtn('Aide', BS_PUSHBUTTON, 22 + W + 96, DlgH - 36, 80, ID_HELP);
End;

Function DlgRun(Foc : LongInt) : LongInt;
Var Qm : Array[0..7] Of LongInt;
Begin
  If DLv > 1 Then Dmy := WinEnableWindow(DsFr[DLv - 2], 0)
  Else If Frame <> 0 Then Dmy := WinEnableWindow(Frame, 0);
  Dmy := WinSetActiveWindow(HWND_DESKTOP, DlgFr);
  If Foc <> 0 Then Dmy := WinSetFocus(HWND_DESKTOP, Foc);
  { le focus est redonne apres l'activation du cadre (boite emboitee) }
  If Foc <> 0 Then Dmy := WinPostMsg(DlgCl, WM_USER + 77, Foc, 0)
  Else Dmy := WinPostMsg(DlgCl, WM_USER + 77, DlgCl, 0);
  While DlgEnd = 0 Do
    If WinGetMsg(Hab, LongInt(@Qm), 0, 0, 0) = 0 Then DlgEnd := ID_CANCEL
    Else Dmy := WinDispatchMsg(Hab, LongInt(@Qm));
  DlgRun := DlgEnd;
End;

Procedure DlgClose;
Var Prev : LongInt;
Begin
  If DLv > 1 Then Prev := DsFr[DLv - 2] Else Prev := Frame;
  If Prev <> 0 Then Dmy := WinEnableWindow(Prev, 1);
  If DlgFr <> 0 Then Dmy := WinDestroyWindow(DlgFr);
  Dec(DLv);
  If DLv > 0 Then
  Begin
    DlgFr := DsFr[DLv - 1]; DlgCl := DsCl[DLv - 1]; DlgKind := DsKind[DLv - 1];
    DlgW := DsW[DLv - 1]; DlgH := DsH[DLv - 1]; DlgEnd := DsEnd[DLv - 1];
  End
  Else
  Begin
    DlgFr := 0; DlgCl := 0; DlgKind := 0; DlgEnd := 0;
  End;
  If Prev <> 0 Then
  Begin
    Dmy := WinSetActiveWindow(HWND_DESKTOP, Prev);
    If (Prev = Frame) And (Client <> 0) Then Dmy := WinSetFocus(HWND_DESKTOP, Client);
  End;
End;

Function Checked(H : LongInt) : Boolean;
Begin
  Checked := WinSendMsg(H, BM_QUERYCHECK, 0, 0) <> 0;
End;

Procedure SetCheck(H : LongInt; On : Boolean);
Begin
  Dmy := WinSendMsg(H, BM_SETCHECK, Ord(On), 0);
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

Procedure SetText(H : LongInt; Const S : String);
Begin
  Dmy := WinSetWindowText(H, UZ(S));
End;

{ dessin dans une boite (Y vers le bas, hauteur PaintH) }
Procedure DBar(Ps, X1, Y1, X2, Y2, C : LongInt);
Var Rc : Array[0..3] Of LongInt;
Begin
  If (X2 < X1) Or (Y2 < Y1) Then Exit;
  Rc[0] := X1; Rc[1] := PaintH - 1 - Y2; Rc[2] := X2 + 1; Rc[3] := PaintH - Y1;
  Dmy := WinFillRect(Ps, LongInt(@Rc), C);
End;

Procedure DEdge(Ps, X1, Y1, X2, Y2, Lt, Dk : LongInt);
Begin
  DBar(Ps, X1, Y1, X2, Y1, Lt); DBar(Ps, X1, Y1, X1, Y2, Lt);
  DBar(Ps, X1, Y2, X2, Y2, Dk); DBar(Ps, X2, Y1, X2, Y2, Dk);
End;

Procedure DTxt(Ps, X, Y : LongInt; Const S : String; Fg, Bg : LongInt);
Var Rc : Array[0..3] Of LongInt;
Begin
  If S = '' Then Exit;
  UPutZ(LongInt(@TxtBuf), S);
  Rc[0] := X; Rc[1] := PaintH - Y - 16; Rc[2] := X + Length(S) * 8; Rc[3] := PaintH - Y;
  Dmy := WinDrawText(Ps, Length(S), LongInt(@TxtBuf), LongInt(@Rc), Fg, Bg, 0);
End;

{ cadre de groupe grave d'OS/2 Warp, avec son titre }
Procedure DGroup(Ps, X, Y, W, H : LongInt; Const T : String);
Begin
  DEdge(Ps, X, Y + 8, X + W - 2, Y + H - 2, CLR_DARKGRAY, CLR_DARKGRAY);
  DEdge(Ps, X + 1, Y + 9, X + W - 1, Y + H - 1, CLR_WHITE, CLR_WHITE);
  DBar(Ps, X + 8, Y, X + 16 + Length(T) * 8, Y + 15, CLR_PALEGRAY);
  DTxt(Ps, X + 12, Y, T, CLR_DARKBLUE, CLR_PALEGRAY);
End;

{ ---------- 1. Choix d'un fichier ou d'un dossier ---------- }

Const
  FdMax = 700;
  fmOpen = 0; fmSave = 1; fmMulti = 2; fmFolder = 3;

Var
  FdEdit, FdList, FdLbl, FdMode : LongInt;
  FdDir, FdMask, FdResult : String;
  FdItem : Array[0..FdMax - 1] Of String[127];
  FdKind : Array[0..FdMax - 1] Of Byte;     { 0 fichier, 1 dossier, 2 unite, 3 parent }
  FdN : LongInt;
  FdBuf : Array[0..4095] Of Byte;
  FdRes : Array[0..ArcMaxAdd - 1] Of String;  { fmMulti : chemins choisis }
  FdResN : LongInt;

Procedure FdAdd(Const S : String; K : LongInt);
Begin
  If FdN >= FdMax Then Exit;
  FdItem[FdN] := S;
  FdKind[FdN] := K;
  Inc(FdN);
End;

Procedure FdSort(A, B : LongInt);
Var I, J : LongInt; T : String[127]; TK : Byte;
Begin
  For I := A + 1 To B Do
  Begin
    T := FdItem[I]; TK := FdKind[I];
    J := I - 1;
    While (J >= A) And (CmpName(FdItem[J], T) > 0) Do
    Begin
      FdItem[J + 1] := FdItem[J]; FdKind[J + 1] := FdKind[J];
      Dec(J);
    End;
    FdItem[J + 1] := T; FdKind[J + 1] := TK;
  End;
End;

Procedure FdFill;
Var H, C, R, A, K, Off, Cur0, Map, D0 : LongInt; S : String;
Begin
  If Not UIsDir(FdDir) Then FdDir := 'C:\';
  If FdDir[Length(FdDir)] <> '\' Then FdDir := FdDir + '\';
  FdN := 0;
  If Length(FdDir) > 3 Then FdAdd('[..]', 3);
  D0 := FdN;
  H := -1; C := 40;
  R := DosFindFirst(UZ(FdDir + '*'), LongInt(@H), $37, LongInt(@FdBuf), 4096, LongInt(@C), 1);
  While (R = 0) And (C > 0) Do
  Begin
    Off := 0;
    While C > 0 Do
    Begin
      A := URdL(LongInt(@FdBuf) + Off + 24);
      S := '';
      For K := 0 To URdB(LongInt(@FdBuf) + Off + 28) - 1 Do S := S + Chr(URdB(LongInt(@FdBuf) + Off + 29 + K));
      If (S <> '.') And (S <> '..') And (S <> '') And (Length(S) <= 125) Then
      Begin
        If (A And $10) <> 0 Then FdAdd('[' + S + ']', 1)
        Else If (FdMode <> fmFolder) And UMaskOk(FdMask, S) Then FdAdd(S, 0);
      End;
      Dec(C);
      If URdL(LongInt(@FdBuf) + Off) = 0 Then C := 0 Else Off := Off + URdL(LongInt(@FdBuf) + Off);
    End;
    C := 40;
    R := DosFindNext(H, LongInt(@FdBuf), 4096, LongInt(@C));
  End;
  If H <> -1 Then Dmy := DosFindClose(H);
  { dossiers puis fichiers, en ordre alphabetique }
  K := D0;
  For A := D0 To FdN - 1 Do
    If FdKind[A] = 1 Then
    Begin
      S := FdItem[A]; FdItem[A] := FdItem[K]; FdItem[K] := S;
      C := FdKind[A]; FdKind[A] := FdKind[K]; FdKind[K] := C;
      Inc(K);
    End;
  FdSort(D0, K - 1);
  FdSort(K, FdN - 1);
  Cur0 := 0; Map := 0;
  Dmy := DosQueryCurrentDisk(LongInt(@Cur0), LongInt(@Map));
  For K := 0 To 25 Do
    If ((Map And (1 Shl K)) <> 0) And (K <> 1) Then FdAdd('[-' + Chr(65 + K) + '-]', 2);
  Dmy := WinSendMsg(FdList, LM_DELETEALL, 0, 0);
  For K := 0 To FdN - 1 Do Dmy := WinSendMsg(FdList, LM_INSERTITEM, -1, UZ(FdItem[K]));
  If FdMode = fmFolder Then
  Begin
    SetText(FdLbl, 'Dossier : ' + UCutL(FdDir, 40));
    S := FdDir;
    If Length(S) > 3 Then Delete(S, Length(S), 1);
    SetText(FdEdit, S);
  End
  Else SetText(FdLbl, 'Dossier : ' + UCutL(FdDir + FdMask, 40));
End;

Function FdParent(S : String) : String;
Begin
  If (Length(S) > 3) And (S[Length(S)] = '\') Then Delete(S, Length(S), 1);
  While (Length(S) > 3) And (S[Length(S)] <> '\') Do Delete(S, Length(S), 1);
  FdParent := S;
End;

Function FdPathOf(K : LongInt) : String;
Begin
  Case FdKind[K] Of
    0 : FdPathOf := FdDir + FdItem[K];
    1 : FdPathOf := FdDir + Copy(FdItem[K], 2, Length(FdItem[K]) - 2);
    2 : FdPathOf := FdItem[K][3] + ':\';
  Else
    FdPathOf := FdParent(FdDir);
  End;
End;

{ element K : ouvrir le dossier, ou choisir le fichier }
Procedure FdActivate(K : LongInt);
Begin
  If (K < 0) Or (K >= FdN) Then Exit;
  Case FdKind[K] Of
    0 :
      Begin
        FdResult := FdDir + FdItem[K];
        FdResN := 1; FdRes[0] := FdResult;
        DlgEnd := ID_OK;
      End;
    1 :
      Begin
        FdDir := FdDir + Copy(FdItem[K], 2, Length(FdItem[K]) - 2) + '\';
        FdFill;
      End;
    2 :
      Begin
        FdDir := FdItem[K][3] + ':\';
        FdFill;
      End;
    3 :
      Begin
        FdDir := FdParent(FdDir);
        FdFill;
      End;
  End;
End;

Procedure FdOk;
Var S, P : String; K, J : LongInt;
Begin
  S := UUnquote(CtlText(FdEdit));
  If FdMode = fmMulti Then
  Begin
    { elements choisis dans la liste (fichiers et dossiers) }
    FdResN := 0;
    K := WinSendMsg(FdList, LM_QUERYSELECTION, -1, 0);
    J := 0;
    While (K >= 0) And (K < FdN) And (J < 2000) Do
    Begin
      If (FdKind[K] <= 1) And (FdResN < ArcMaxAdd) Then
      Begin
        FdRes[FdResN] := FdPathOf(K);
        Inc(FdResN);
      End;
      K := WinSendMsg(FdList, LM_QUERYSELECTION, K, 0);
      Inc(J);
    End;
    If FdResN > 0 Then
    Begin
      FdResult := FdDir;
      DlgEnd := ID_OK;
      Exit;
    End;
  End;
  If S = '' Then
  Begin
    K := WinSendMsg(FdList, LM_QUERYSELECTION, -1, 0);
    If (K >= 0) And (K < FdN) Then FdActivate(K) Else Dmy := WinAlarm(HWND_DESKTOP, 0);
    Exit;
  End;
  P := UFull(S, FdDir);
  If (Pos('*', P) > 0) Or (Pos('?', P) > 0) Then
  Begin
    K := Length(P);
    While (K > 0) And (P[K] <> '\') Do Dec(K);
    FdDir := Copy(P, 1, K);
    FdMask := Copy(P, K + 1, 255);
    SetText(FdEdit, '');
    FdFill;
    Exit;
  End;
  If FdMode = fmFolder Then
  Begin
    If UIsDir(P) Or UMkDirs(P) Then
    Begin
      FdResult := P;
      DlgEnd := ID_OK;
    End
    Else Dmy := Ask('Dossier incorrect : ' + P, MB_OK Or MB_ERROR);
    Exit;
  End;
  If UIsDir(P) Then
  Begin
    FdDir := P;
    SetText(FdEdit, '');
    FdFill;
    Exit;
  End;
  If ((FdMode = fmOpen) Or (FdMode = fmMulti)) And Not UIsFile(P) Then
  Begin
    Dmy := Ask('Fichier introuvable : ' + P, MB_OK Or MB_ERROR);
    Exit;
  End;
  FdResult := P;
  FdResN := 1; FdRes[0] := P;
  DlgEnd := ID_OK;
End;

{ boite de choix ; Name : propose et choisi }
Function FileDialog(Const Title, OkT : String; Mode : LongInt; Var Name : String) : Boolean;
Var W, H, K, St : LongInt; Lb : String;
Begin
  FileDialog := False;
  W := 460; H := 350;
  FdMode := Mode;
  FdMask := '*';
  FdResN := 0;
  If Name <> '' Then
  Begin
    If UIsDir(Name) Then FdDir := Name
    Else
    Begin
      K := Length(Name);
      While (K > 0) And (Name[K] <> '\') Do Dec(K);
      If K > 0 Then FdDir := Copy(Name, 1, K);
    End;
  End;
  If FdDir = '' Then FdDir := 'C:\';
  If Not DlgOpen(Title, 1, W, H, True) Then Exit;
  If Mode = fmFolder Then Lb := '~Dossier :' Else Lb := '~Nom :';
  K := DLabel(Lb, 12, 10, 90);
  FdEdit := DEdit(100, 10, W - 112, 10, 255);
  MnReg(Lb, FdEdit, 10, 3);
  FdLbl := DLabel('', 12, 36, W - 24);
  If Mode = fmMulti Then St := WS_TABSTOP Or LS_MULTIPLESEL Else St := WS_TABSTOP;
  FdList := DCtl(WC_LISTBOX, 0, St, 12, 60, W - 24, H - 60 - 70, 11);
  If Mode = fmMulti Then
    K := DLabel('Clic : choisir ; double-clic : ouvrir le dossier.', 12, H - 64,
                W - 24)
  Else If Mode = fmFolder Then
    K := DLabel('Double-clic : ouvrir. Un dossier absent sera cr'#130#130'.', 12, H - 64, W - 24)
  Else K := DLabel('Double-clic : ouvrir le dossier ou choisir le fichier.', 12, H - 64, W - 24);
  DButtons(OkT, False);
  FdFill;
  If (Name <> '') And Not UIsDir(Name) And (Mode <> fmFolder) Then
  Begin
    K := Length(Name);
    While (K > 0) And (Name[K] <> '\') Do Dec(K);
    SetText(FdEdit, Copy(Name, K + 1, 255));
    Dmy := WinSendMsg(FdEdit, EM_SETSEL, 255 Shl 16, 0);
  End;
  If Mode = fmMulti Then K := FdList Else K := FdEdit;
  If DlgRun(K) = ID_OK Then
  Begin
    Name := FdResult;
    FileDialog := True;
  End;
  DlgClose;
End;

{ ---------- 2. Ajouter a l'archive ---------- }

Var
  AdArc, AdFmt, AdLv : Array[0..3] Of LongInt;
  AdArcH, AdFmtH, AdPassH : LongInt;
  AdFmts : Array[0..15] Of LongInt;
  AdFmtN, AdNow : LongInt;
  AdName : String;
  AdLevel, AdFormat : LongInt;
  AdItems : LongInt;
  AdPass : String;

{ remplace l'extension du nom d'archive par celle du format }
Function WithExt(Const N : String; F : LongInt) : String;
Var S, E : String; K : LongInt;
Begin
  S := N;
  E := UExt(S);
  For K := 1 To AF_LAST Do
    If ('.' + E = ArcFormatExt(K)) Or (E = 'LHA') Or (E = 'CPIO') Then
    Begin
      S := UNoExt(S);
      Break;
    End;
  WithExt := S + ArcFormatExt(F);
End;

Procedure AdSync;
Var K : LongInt;
Begin
  K := WinSendMsg(AdFmtH, LM_QUERYSELECTION, -1, 0);
  If (K >= 0) And (K < AdFmtN) Then AdFormat := AdFmts[K];
  Dmy := WinEnableWindow(AdPassH, Ord(AdFormat = AF_ZIP));
End;

Function AddDialog(Var Name : String; Var Fmt, Lvl : LongInt; NItems : LongInt; Var Pass : String) : Boolean;
Var W, H, K, F, Sel : LongInt; S : String;
Begin
  AddDialog := False;
  W := 470; H := 300;
  AdName := Name; AdFormat := Fmt; AdLevel := Lvl; AdItems := NItems;
  If Not DlgOpen('Ajouter '#133' l''archive', 2, W, H, True) Then Exit;
  K := DLabel('A~rchive :', 12, 30, 80);
  AdArcH := DEdit(96, 30, W - 96 - 116, 20, 255);
  MnReg('A~rchive', AdArcH, 20, 3);
  Dmy := DBtn('~Parcourir...', BS_PUSHBUTTON, W - 110, 27, 98, 21);
  K := DLabel('~Format :', 12, 62, 80);
  AdFmtH := DCtl(WC_COMBOBOX, 0, WS_TABSTOP Or CBS_DROPDOWNLIST, 96, 62, 168, 22, 22);
  MnReg('~Format', AdFmtH, 22, 3);
  AdFmtN := 0; Sel := 0;
  For K := 0 To FmtListN - 1 Do
  Begin
    F := FmtList(K);
    If ArcCanWrite(F) Then
    Begin
      If F = AdFormat Then Sel := AdFmtN;
      AdFmts[AdFmtN] := F;
      Inc(AdFmtN);
      Dmy := WinSendMsg(AdFmtH, LM_INSERTITEM, -1, UZ(ArcFormatName(F) + '  (' + ArcFormatExt(F) + ')'));
    End;
  End;
  If AdFmtN > 0 Then AdFormat := AdFmts[Sel];
  AdLv[0] := DCheck('~Sans compression', WS_GROUP Or BS_AUTORADIOBUTTON, 288, 108, 170, 24);
  AdLv[1] := DCheck('Ra~pide', BS_AUTORADIOBUTTON, 288, 128, 170, 25);
  AdLv[2] := DCheck('~Normal', BS_AUTORADIOBUTTON, 288, 148, 170, 26);
  AdLv[3] := DCheck('~Maximal', BS_AUTORADIOBUTTON, 288, 168, 170, 27);
  K := DLabel('Mot de passe (ZIP) :', 12, 108, 170);
  AdPassH := DCtl(WC_ENTRYFIELD, UZ(''), WS_TABSTOP Or ES_AUTOSCROLL Or ES_MARGIN Or ES_UNREADABLE, 12, 132, 252, 20, 28);
  Dmy := WinSendMsg(AdPassH, EM_SETTEXTLIMIT, 64, 0);
  K := DLabel('(facultatif : chiffrement ZIP)', 12, 156, 260);
  If NItems = 1 Then S := '1 '#130'l'#130'ment '#133' ajouter'
  Else S := UNum(NItems) + ' '#130'l'#130'ments '#133' ajouter';
  K := DLabel(S, 12, 212, W - 24);
  DButtons('~Ajouter', True);
  SetText(AdArcH, AdName);
  Dmy := WinSendMsg(AdArcH, EM_SETSEL, 255 Shl 16, 0);
  Dmy := WinSendMsg(AdFmtH, LM_SELECTITEM, Sel, 1);
  For K := 0 To 3 Do SetCheck(AdLv[K], K = AdLevel);
  AdSync;
  If DlgRun(AdArcH) = ID_OK Then
  Begin
    Name := AdName; Fmt := AdFormat; Lvl := AdLevel; Pass := AdPass;
    AddDialog := True;
  End;
  DlgClose;
End;

{ ---------- 3. Extraire ---------- }

Var
  ExDestH, ExFullH, ExNoneH, ExOverH, ExPassH : LongInt;
  ExDest, ExPass : String;
  ExFull, ExOver, ExNeedPass : Boolean;

Function ExtractDialog(Var Dest : String; Var Full, Over : Boolean; NeedPass : Boolean; Var Pass : String;
                       Const Info : String) : Boolean;
Var W, H, K : LongInt;
Begin
  ExtractDialog := False;
  W := 530; H := 260;
  ExNeedPass := NeedPass;
  If Not DlgOpen('Extraire', 3, W, H, True) Then Exit;
  K := DLabel(UCut(Info, (W - 24) Div 8), 12, 6, W - 24);
  K := DLabel('Extraire ~vers :', 12, 32, 130);
  ExDestH := DEdit(12, 54, W - 24 - 110, 30, 255);
  MnReg('Extraire ~vers', ExDestH, 30, 3);
  Dmy := DBtn('~Parcourir...', BS_PUSHBUTTON, W - 110, 51, 98, 31);
  ExFullH := DCheck('Chemins ~complets', WS_GROUP Or BS_AUTORADIOBUTTON, 22, 104, 200, 32);
  ExNoneH := DCheck('Aucu~n chemin', BS_AUTORADIOBUTTON, 22, 124, 200, 33);
  ExOverH := DCheck('~Remplacer les fichiers existants', WS_GROUP Or BS_AUTOCHECKBOX, 232, 104, 288, 34);
  ExPassH := 0;
  If NeedPass Then
  Begin
    K := DLabel('Mot de passe :', 232, 130, 140);
    ExPassH := DCtl(WC_ENTRYFIELD, UZ(''), WS_TABSTOP Or ES_AUTOSCROLL Or ES_MARGIN Or ES_UNREADABLE, 232, 152,
                    W - 244, 20, 35);
    Dmy := WinSendMsg(ExPassH, EM_SETTEXTLIMIT, 64, 0);
    SetText(ExPassH, Pass);
  End;
  DButtons('~Extraire', True);
  SetText(ExDestH, Dest);
  Dmy := WinSendMsg(ExDestH, EM_SETSEL, 255 Shl 16, 0);
  SetCheck(ExFullH, Full); SetCheck(ExNoneH, Not Full);
  SetCheck(ExOverH, Over);
  If DlgRun(ExDestH) = ID_OK Then
  Begin
    Dest := ExDest; Full := ExFull; Over := ExOver; Pass := ExPass;
    ExtractDialog := True;
  End;
  DlgClose;
End;

{ ---------- 4. Destination (Copier vers, Deplacer vers) ---------- }

Var
  DsDestH : LongInt;
  DsResult : String;

Function DestDialog(Const Title, Info : String; Var Dest : String) : Boolean;
Var W, H, K : LongInt;
Begin
  DestDialog := False;
  W := 460; H := 170;
  If Not DlgOpen(Title, 4, W, H, True) Then Exit;
  K := DLabel(UCut(Info, (W - 24) Div 8), 12, 8, W - 24);
  K := DLabel('~Dossier de destination :', 12, 36, 220);
  DsDestH := DEdit(12, 60, W - 24 - 110, 40, 255);
  MnReg('~Dossier', DsDestH, 40, 3);
  Dmy := DBtn('~Parcourir...', BS_PUSHBUTTON, W - 110, 57, 98, 41);
  K := DLabel('Un dossier absent sera cr'#130#130'.', 12, 88, W - 24);
  DButtons('OK', True);
  SetText(DsDestH, Dest);
  Dmy := WinSendMsg(DsDestH, EM_SETSEL, 255 Shl 16, 0);
  If DlgRun(DsDestH) = ID_OK Then
  Begin
    Dest := DsResult;
    DestDialog := True;
  End;
  DlgClose;
End;

{ ---------- 5. Selectionner par masque ---------- }

Var
  MkEdH : LongInt;
  MkResult : String;
  MkLast : String;

Function MaskDialog(Var M : String) : Boolean;
Var W, H, K : LongInt;
Begin
  MaskDialog := False;
  W := 360; H := 130;
  If Not DlgOpen('S'#130'lectionner par masque', 5, W, H, True) Then Exit;
  K := DLabel('~Masque (ex. *.PAS;*.TXT) :', 12, 10, W - 24);
  MkEdH := DEdit(12, 34, W - 24, 50, 120);
  MnReg('~Masque', MkEdH, 50, 3);
  DButtons('OK', False);
  SetText(MkEdH, M);
  Dmy := WinSendMsg(MkEdH, EM_SETSEL, 255 Shl 16, 0);
  If DlgRun(MkEdH) = ID_OK Then
  Begin
    M := MkResult;
    MaskDialog := True;
  End;
  DlgClose;
End;

{ ---------- 6. Informations (lignes libelle / valeur) ---------- }

Var
  InLbl : Array[0..23] Of String[31];
  InVal : Array[0..23] Of String;
  InN : LongInt;
  InIcon : LongInt;             { ikFile, ikDir, ikArc, ikDrive }

Procedure InAdd(Const L, V : String);
Begin
  If InN > 23 Then Exit;
  InLbl[InN] := L; InVal[InN] := V;
  Inc(InN);
End;

Procedure BigArcIcon(Ps, X, Y : LongInt);
Begin
  DBar(Ps, X + 4, Y + 10, X + 43, Y + 45, CLR_BLACK);
  DBar(Ps, X + 6, Y + 12, X + 41, Y + 43, 14);           { olive : CLR_BROWN }
  DBar(Ps, X + 6, Y + 12, X + 41, Y + 13, CLR_WHITE);
  DBar(Ps, X + 4, Y + 20, X + 43, Y + 21, CLR_BLACK);
  DBar(Ps, X + 18, Y + 10, X + 29, Y + 45, CLR_DARKBLUE);
  DBar(Ps, X + 15, Y + 24, X + 32, Y + 33, CLR_BLACK);
  DBar(Ps, X + 18, Y + 27, X + 29, Y + 30, CLR_PALEGRAY);
  DBar(Ps, X + 14, Y + 2, X + 33, Y + 5, CLR_BLACK);
  DBar(Ps, X + 14, Y + 2, X + 17, Y + 11, CLR_BLACK);
  DBar(Ps, X + 30, Y + 2, X + 33, Y + 11, CLR_BLACK);
End;

{ grandes icones (48 x 48) des proprietes }
Procedure BigIcon(Ps, X, Y, Kind : LongInt);
Var K : LongInt;
Begin
  Case Kind Of
    ikArc : BigArcIcon(Ps, X, Y);
    ikDir :
      Begin
        DBar(Ps, X + 2, Y + 8, X + 20, Y + 15, CLR_BLACK);
        DBar(Ps, X + 4, Y + 10, X + 18, Y + 15, CLR_YELLOW);
        DBar(Ps, X + 2, Y + 14, X + 45, Y + 42, CLR_BLACK);
        DBar(Ps, X + 4, Y + 16, X + 43, Y + 40, CLR_YELLOW);
        DBar(Ps, X + 4, Y + 16, X + 43, Y + 17, CLR_WHITE);
        DBar(Ps, X + 4, Y + 38, X + 43, Y + 40, 14);
      End;
    ikDrive :
      Begin
        DBar(Ps, X + 2, Y + 14, X + 45, Y + 36, CLR_BLACK);
        DBar(Ps, X + 4, Y + 16, X + 43, Y + 34, CLR_PALEGRAY);
        DBar(Ps, X + 4, Y + 16, X + 43, Y + 17, CLR_WHITE);
        DBar(Ps, X + 4, Y + 28, X + 43, Y + 34, CLR_DARKGRAY);
        DBar(Ps, X + 34, Y + 22, X + 39, Y + 24, CLR_GREEN);
      End;
  Else
    Begin
      DBar(Ps, X + 8, Y + 2, X + 39, Y + 45, CLR_BLACK);
      DBar(Ps, X + 10, Y + 4, X + 37, Y + 43, CLR_WHITE);
      DBar(Ps, X + 30, Y + 2, X + 39, Y + 11, CLR_PALEGRAY);
      DBar(Ps, X + 30, Y + 2, X + 31, Y + 11, CLR_BLACK);
      DBar(Ps, X + 30, Y + 10, X + 39, Y + 11, CLR_BLACK);
      For K := 0 To 5 Do DBar(Ps, X + 14, Y + 16 + K * 4, X + 33, Y + 16 + K * 4, CLR_DARKGRAY);
    End;
  End;
End;

Procedure InfoPaint(Ps : LongInt);
Var K, Y : LongInt;
Begin
  { icone dessinee en grand (rectangles) }
  BigIcon(Ps, 8, 14, InIcon);
  Y := 14;
  For K := 0 To InN - 1 Do
  Begin
    DTxt(Ps, 64, Y, InLbl[K], CLR_DARKBLUE, CLR_PALEGRAY);
    DTxt(Ps, 64 + 20 * 8, Y, UCut(InVal[K], (DlgW - 64 - 20 * 8 - 10) Div 8), CLR_BLACK, CLR_PALEGRAY);
    Y := Y + 18;
  End;
End;

Procedure InfoDialog(Const Title : String);
Var W, H : LongInt;
Begin
  W := 560; H := UMax(14 + InN * 18 + 56, 130);
  If Not DlgOpen(Title, 6, W, H, True) Then Exit;
  Dmy := DBtn('OK', BS_PUSHBUTTON Or BS_DEFAULT, 10, H - 36, 96, ID_OK);
  Dmy := DlgRun(0);
  DlgClose;
End;

{ ---------- 8. Formats pris en charge ---------- }

Procedure FormatsPaint(Ps : LongInt);
Var F, Y : LongInt;
Begin
  DTxt(Ps, 16, 10, 'Format', CLR_DARKBLUE, CLR_PALEGRAY);
  DTxt(Ps, 176, 10, 'Extension', CLR_DARKBLUE, CLR_PALEGRAY);
  DTxt(Ps, 280, 10, 'Lecture', CLR_DARKBLUE, CLR_PALEGRAY);
  DTxt(Ps, 360, 10, #144'criture', CLR_DARKBLUE, CLR_PALEGRAY);
  DBar(Ps, 12, 28, 452, 28, CLR_DARKGRAY);
  DBar(Ps, 12, 29, 452, 29, CLR_WHITE);
  Y := 34;
  For F := 1 To AF_LAST Do
  Begin
    DTxt(Ps, 16, Y, ArcFormatName(F), CLR_BLACK, CLR_PALEGRAY);
    DTxt(Ps, 176, Y, ArcFormatExt(F), CLR_BLACK, CLR_PALEGRAY);
    DTxt(Ps, 280, Y, 'oui', CLR_DARKGREEN, CLR_PALEGRAY);
    If ArcCanWrite(F) Then DTxt(Ps, 360, Y, 'oui', CLR_DARKGREEN, CLR_PALEGRAY)
    Else DTxt(Ps, 360, Y, 'non', CLR_RED, CLR_PALEGRAY);
    Y := Y + 17;
  End;
  DTxt(Ps, 16, Y + 4, 'GZIP, BZIP2, XZ, .Z : un seul fichier compress'#130'.', CLR_BLACK, CLR_PALEGRAY);
End;

Procedure FormatsDialog;
Var W, H : LongInt;
Begin
  W := 464; H := 34 + AF_LAST * 17 + 30 + 46;
  If Not DlgOpen('Formats pris en charge', 8, W, H, True) Then Exit;
  Dmy := DBtn('OK', BS_PUSHBUTTON Or BS_DEFAULT, 10, H - 36, 96, ID_OK);
  Dmy := DlgRun(0);
  DlgClose;
End;

{ ---------- 9. A propos ---------- }

{ icone de l'application (boite d'archive en grand) dans une boite }
Procedure AboutPaint(Ps : LongInt);
Begin
  BigArcIcon(Ps, 20, 18);
  DTxt(Ps, 92, 16, 'Archive compress'#130, CLR_DARKBLUE, CLR_PALEGRAY);
  DTxt(Ps, 92, 36, 'OS2-Zero - version 1.0 (2026)', CLR_BLACK, CLR_PALEGRAY);
  DTxt(Ps, 92, 62, 'Gestionnaire d''archives : parcourir, ouvrir,', CLR_BLACK, CLR_PALEGRAY);
  DTxt(Ps, 92, 80, 'ajouter, extraire, tester, supprimer.', CLR_BLACK, CLR_PALEGRAY);
  DTxt(Ps, 92, 106, 'Formats : ZIP, ARJ, LZH, ARC, ZOO, GZIP, TAR,', CLR_BLACK, CLR_PALEGRAY);
  DTxt(Ps, 92, 124, 'BZIP2, XZ, Z, PAK, CPIO', CLR_BLACK, CLR_PALEGRAY);
  DTxt(Ps, 92, 150, 'Sylvain Maltais (support@gladir.com)', CLR_BLACK, CLR_PALEGRAY);
  DTxt(Ps, 92, 168, 'https://www.gladir.com/os2-0', CLR_BLACK, CLR_PALEGRAY);
End;

Procedure AboutDialog;
Var W, H : LongInt;
Begin
  W := 470; H := 236;
  If Not DlgOpen('A propos d''Archive compress'#130, 9, W, H, True) Then Exit;
  Dmy := DBtn('OK', BS_PUSHBUTTON Or BS_DEFAULT, 10, H - 36, 96, ID_OK);
  Dmy := DlgRun(0);
  DlgClose;
End;

{ ==================================================================== }
{ Travail en arriere-plan : fil de travail et boite de progression      }
{ ==================================================================== }

Const
  jkOpen = 1; jkExtract = 2; jkTest = 3; jkDelete = 4; jkAdd = 5; jkFsCopy = 6; jkFsMove = 7; jkFsDelete = 8;
  FsErrMax = 1;

Var
  JobKind, JobRes, JobDone, JobTid : LongInt;
  JArc, JDest, JStrip : String;
  JFull, JOver : Boolean;
  JFmt, JLvl : LongInt;
  FsSrc : Array[0..ArcMaxAdd - 1] Of String;
  FsN, FsSkip, FsErr : LongInt;
  FsErrName : String;
  PgTitle : String;
  PgStart, PgShowAt : LongInt;
  PgShown : Boolean;
  PgCancelH : LongInt;
  PgCanceled : Boolean;

{ --- operations sur les fichiers, dans le fil de travail (tampons a lui) --- }

Function WZ(Const S : String; B : LongInt) : LongInt;
Begin
  UPutZ(B, S);
  WZ := B;
End;

Function WExists(Const P : String) : Boolean;
Var B : Array[0..299] Of Byte; St : Array[0..31] Of Byte;
Begin
  WExists := DosQueryPathInfo(WZ(P, LongInt(@B)), 1, LongInt(@St), 24) = 0;
End;

Function WDeleteTree(P : String) : LongInt;
Var H, N, R, A : LongInt; B : Array[0..299] Of Byte; Zb : Array[0..299] Of Byte; S : String; Found : Boolean;
    St : Array[0..31] Of Byte;
Begin
  If DosQueryPathInfo(WZ(P, LongInt(@Zb)), 1, LongInt(@St), 24) <> 0 Then
  Begin
    WDeleteTree := 2;
    Exit;
  End;
  A := St[20];
  If (A And $10) = 0 Then
  Begin
    If (A And 7) <> 0 Then
    Begin
      St[20] := A And $20;
      Dmy := DosSetPathInfo(WZ(P, LongInt(@Zb)), 1, LongInt(@St), 24, 0);
    End;
    WDeleteTree := DosDelete(WZ(P, LongInt(@Zb)));
    Exit;
  End;
  R := 0;
  Repeat
    Found := False;
    H := -1; N := 1;
    If DosFindFirst(WZ(P + '\*', LongInt(@Zb)), LongInt(@H), $37, LongInt(@B), 300, LongInt(@N), 1) = 0 Then
    Begin
      Repeat
        S := '';
        For A := 0 To B[28] - 1 Do S := S + Chr(B[29 + A]);
        If (S <> '.') And (S <> '..') And (S <> '') Then Found := True
        Else
        Begin
          N := 1;
          If DosFindNext(H, LongInt(@B), 300, LongInt(@N)) <> 0 Then N := 0;
        End;
      Until Found Or (N = 0);
    End;
    If H <> -1 Then Dmy := DosFindClose(H);
    If Found Then R := WDeleteTree(P + '\' + S);
  Until (Not Found) Or (R <> 0) Or (ArcCancel <> 0);
  If R = 0 Then R := DosDeleteDir(WZ(P, LongInt(@Zb)));
  WDeleteTree := R;
End;

Procedure WNote(R : LongInt; Const N : String);
Begin
  If (R <> 0) And (FsErr = 0) Then
  Begin
    FsErr := R;
    FsErrName := N;
  End;
End;

Procedure WFsOps;
Var K, R : LongInt; S, D : String; B1, B2 : Array[0..299] Of Byte;
Begin
  ArcProgFileTotal := FsN; ArcProgFiles := 0; ArcProgTotal := 0; ArcProgDone := 0;
  For K := 0 To FsN - 1 Do
  Begin
    If ArcCancel <> 0 Then
    Begin
      JobRes := AE_CANCEL;
      Exit;
    End;
    S := FsSrc[K];
    ArcProgName := S;
    If JobKind = jkFsDelete Then WNote(WDeleteTree(S), S)
    Else
    Begin
      D := UJoin(JDest, UBase(S));
      If UUp(D) = UUp(S) Then Inc(FsSkip)
      Else
      Begin
        R := 0;
        If WExists(D) Then
        Begin
          If JOver Then R := WDeleteTree(D) Else R := -1;
        End;
        If R = -1 Then Inc(FsSkip)
        Else If R <> 0 Then WNote(R, D)
        Else
        Begin
          R := 1;
          If (JobKind = jkFsMove) And (UpCase(S[1]) = UpCase(D[1])) Then
            R := DosMove(WZ(S, LongInt(@B1)), WZ(D, LongInt(@B2)));
          If R <> 0 Then
          Begin
            R := DosCopy(WZ(S, LongInt(@B1)), WZ(D, LongInt(@B2)), 0);
            If (R = 0) And (JobKind = jkFsMove) Then R := WDeleteTree(S);
          End;
          WNote(R, S);
        End;
      End;
    End;
    Inc(ArcProgFiles);
  End;
  If FsErr <> 0 Then JobRes := AE_WRITE;
End;

Function WorkThread(Arg : LongInt) : LongInt;
Begin
  JobRes := AE_OK;
  Case JobKind Of
    jkOpen : JobRes := ArcOpen(JArc);
    jkExtract : JobRes := ArcExtractSel(JDest, JFull, JOver, JStrip);
    jkTest : JobRes := ArcTestSel;
    jkDelete : JobRes := ArcDeleteSel;
    jkAdd : JobRes := ArcAdd(JArc, JFmt, JLvl);
    jkFsCopy, jkFsMove, jkFsDelete : WFsOps;
  End;
  JobDone := 1;
  WorkThread := 0;
End;

Function PgTime(Ms : LongInt) : String;
Var S : LongInt;
Begin
  S := Ms Div 1000;
  PgTime := UInt(S Div 60) + ':' + UPad2(S Mod 60);
End;

{ dessin de la progression (PaintH : hauteur de la boite) }
Procedure PgPaint(Ps : LongInt; Full : Boolean);
Var W, X1, X2, Y, P, Done, Tot, F, FT : LongInt; S, Nm : String;
Begin
  W := DlgW;
  Done := ArcProgDone; Tot := ArcProgTotal; F := ArcProgFiles; FT := ArcProgFileTotal;
  Nm := ArcProgName;
  If Full Then
  Begin
    DTxt(Ps, 12, 10, PgTitle, CLR_DARKBLUE, CLR_PALEGRAY);
    DTxt(Ps, 12, 34, #144'l'#130'ment :', CLR_BLACK, CLR_PALEGRAY);
  End;
  DBar(Ps, 100, 34, W - 12, 49, CLR_PALEGRAY);
  If PgCanceled Then S := 'Annulation en cours...' Else S := UCutL(Nm, (W - 112) Div 8);
  DTxt(Ps, 100, 34, S, CLR_BLACK, CLR_PALEGRAY);
  { barre de progression en creux }
  X1 := 12; X2 := W - 13; Y := 60;
  DEdge(Ps, X1, Y, X2, Y + 21, CLR_DARKGRAY, CLR_WHITE);
  If Tot > 0 Then
  Begin
    If Tot > 2000000 Then P := (Done Div 1024) * 1000 Div UMax(1, Tot Div 1024) Else P := (Done * 1000) Div Tot;
  End
  Else If FT > 0 Then P := (F * 1000) Div FT
  Else P := 0;
  If P > 1000 Then P := 1000;
  If P < 0 Then P := 0;
  X2 := X1 + 1 + ((X2 - X1 - 2) * P) Div 1000;
  If X2 > X1 + 1 Then DBar(Ps, X1 + 1, Y + 1, X2, Y + 20, CLR_DARKBLUE);
  DBar(Ps, UMax(X1 + 1, X2 + 1), Y + 1, W - 14, Y + 20, CLR_WHITE);
  { lignes de chiffres }
  DBar(Ps, 12, 90, W - 12, 125, CLR_PALEGRAY);
  If FT > 0 Then S := 'Fichiers : ' + UNum(F) + ' / ' + UNum(FT) Else S := 'Fichiers : ' + UNum(F);
  S := S + '   (' + UInt(P Div 10) + ' %)';
  DTxt(Ps, 12, 90, S, CLR_BLACK, CLR_PALEGRAY);
  If Tot > 0 Then DTxt(Ps, 12, 108, 'Octets : ' + USizeKo(Done) + ' / ' + USizeKo(Tot), CLR_BLACK, CLR_PALEGRAY);
  S := 'Temps '#130'coul'#130' : ' + PgTime(UMs - PgStart);
  DTxt(Ps, W - 12 - Length(S) * 8, 90, S, CLR_BLACK, CLR_PALEGRAY);
End;

Procedure PgTick;
Var Ps : LongInt;
Begin
  If JobDone <> 0 Then
  Begin
    DlgEnd := ID_OK;
    Exit;
  End;
  If Not PgShown Then
  Begin
    If UMs < PgShowAt Then Exit;
    PgShown := True;
    Dmy := WinSetWindowPos(DlgFr, HWND_TOP, 0, 0, 0, 0, SWP_SHOW Or SWP_ZORDER Or SWP_ACTIVATE);
    Dmy := WinSetFocus(HWND_DESKTOP, PgCancelH);
    Exit;
  End;
  Ps := WinGetPS(DlgCl);
  If Ps = 0 Then Exit;
  PaintH := DlgH;
  PgPaint(Ps, False);
  Dmy := WinReleasePS(Ps);
End;

{ lance le travail ; Delay : la boite n'apparait qu'apres Delay ms }
Function RunJob(Const Title : String; Kind, Delay : LongInt) : LongInt;
Var W, H, R, Own : LongInt;
Begin
  JobKind := Kind; JobDone := 0; JobRes := AE_OK;
  ArcCancel := 0; ArcProgDone := 0; ArcProgTotal := 0; ArcProgFiles := 0; ArcProgFileTotal := 0;
  ArcProgName := ''; ArcErrName := ''; ArcTestBad := 0;
  FsSkip := 0; FsErr := 0; FsErrName := '';
  PgTitle := Title; PgCanceled := False;
  PgStart := UMs; PgShowAt := PgStart + Delay; PgShown := Delay <= 0;
  W := 440; H := 180;
  Log('JOB ' + UInt(Kind) + ' ' + Title);
  If Not DlgOpen(Title, 7, W, H, PgShown) Then
  Begin
    RunJob := AE_MEM;
    Exit;
  End;
  PgCancelH := DBtn('Annuler', BS_PUSHBUTTON Or BS_DEFAULT, 10, H - 36, 96, ID_CANCEL);
  Dmy := WinStartTimer(Hab, DlgCl, 2, 200);
  JobTid := 0;
  R := DosCreateThread(LongInt(@JobTid), LongInt(@WorkThread), 0, 0, 2097152);
  If R <> 0 Then
  Begin
    JobRes := AE_MEM;
    JobDone := 1;
  End;
  If DLv > 1 Then Own := DsFr[DLv - 2] Else Own := Frame;
  If Own <> 0 Then Dmy := WinEnableWindow(Own, 0);
  If PgShown Then
  Begin
    Dmy := WinSetActiveWindow(HWND_DESKTOP, DlgFr);
    Dmy := WinSetFocus(HWND_DESKTOP, PgCancelH);
  End;
  While (DlgEnd = 0) And (JobDone = 0) Do
    If WinGetMsg(Hab, LongInt(@Qmsg), 0, 0, 0) = 0 Then DlgEnd := ID_CANCEL
    Else Dmy := WinDispatchMsg(Hab, LongInt(@Qmsg));
  { fin du fil (WM_QUIT recu : on attend quand meme le fil) }
  R := 0;
  While (JobDone = 0) And (R < 600) Do
  Begin
    ArcCancel := 1;
    Dmy := DosSleep(50);
    Inc(R);
  End;
  Dmy := WinStopTimer(Hab, DlgCl, 2);
  DlgClose;
  Log('JOBEND ' + UInt(JobRes) + ' ' + UInt(ArcProgFiles) + '/' + UInt(ArcProgFileTotal) + ' bad=' + UInt(ArcTestBad));
  RunJob := JobRes;
End;

{ message d'erreur d'une operation du moteur }
Procedure ErrBox(Const What : String; R : LongInt);
Var S : String;
Begin
  If R = AE_OK Then Exit;
  MClr;
  If What <> '' Then MAddS(What + #10#10);
  MAddS(ArcErrText(R));
  If (ArcErrName <> '') And (R <> AE_CANCEL) Then
  Begin
    S := #10#10 + #144'l'#130'ment en cause : ' + ArcErrName;
    MAddS(S);
  End;
  If R = AE_CANCEL Then Dmy := MShow(AppTitle, MB_OK Or MB_INFORMATION)
  Else Dmy := MShow(AppTitle, MB_OK Or MB_ERROR);
End;

{ ==================================================================== }
{ Aide                                                                  }
{ ==================================================================== }

Procedure ShowHelp;
Begin
  MClr;
  MAddS('Archive compress'#130' : gestionnaire d''archives d''OS2-Zero.'#10#10);
  MAddS('- La liste montre les lecteurs, un dossier ou l''int'#130'rieur d''une archive. Double-clic ou Entr'#130'e : ');
  MAddS('entrer dans un dossier, ouvrir une archive comme un dossier, ou ouvrir un fichier de l''archive ');
  MAddS('(il est extrait dans C:\TEMP\ARCVIEW).'#10);
  MAddS('- Retour arri'#138're ou le bouton '#133' gauche de l''adresse : dossier parent. Tapez un emplacement ');
  MAddS('dans le champ d''adresse puis Entr'#130'e (ex. C:\DOCS\SOURCES.ZIP\SRC).'#10);
  MAddS('- Barre d''outils : Ajouter (cr'#130'er une archive ou y ajouter des fichiers), Extraire, Tester ');
  MAddS('(v'#130'rifier les CRC), Copier et D'#130'placer (vers un dossier), Supprimer, Informations.'#10);
  MAddS('- S'#130'lection : clic, Ctrl+clic, Maj+clic, Espace, Inser, Ctrl+A, + (masque), * (inverser).'#10);
  MAddS('- Un clic sur un en-t'#136'te de colonne trie la liste (un second clic inverse l''ordre).'#10);
  MAddS('- Bouton 2 de la souris : menu contextuel.'#10#10);
  MAddS('Options (format et niveau par d'#130'faut, demander avant de remplacer) : C:\ARCHIVE.INI.');
  Dmy := MShow('Index de l''aide', MB_OK Or MB_INFORMATION);
End;

Procedure ShowKeys;

  Procedure KL(Const K, D : String);
  Var T : String;
  Begin
    T := K;
    While Length(T) < 17 Do T := T + ' ';
    MAddS(T + D + #10);
  End;

Begin
  MClr;
  KL('Entr'#130'e', 'ouvrir l'''#130'l'#130'ment');
  KL('Alt+Entr'#130'e', 'propri'#130't'#130's');
  KL('Retour arri'#138're', 'dossier parent');
  KL('Ctrl+O', 'ouvrir une archive');
  KL('Ctrl+R', 'actualiser');
  KL('Alt+A', 'ajouter');
  KL('Alt+E', 'extraire');
  KL('Alt+T', 'tester');
  KL('Alt+I', 'informations');
  KL('F5 / F6', 'copier / d'#130'placer vers');
  KL('Suppr', 'supprimer');
  KL('Espace', 'choisir / laisser l'''#130'l'#130'ment');
  KL('Inser', 'choisir et descendre');
  KL('Ctrl+A', 'tout s'#130'lectionner');
  KL('+ / *', 's'#130'lectionner par masque / inverser');
  KL('Tab', 'liste / champ d''adresse');
  KL('F1', 'aide');
  KL('F3', 'quitter');
  Dmy := MShow('Raccourcis clavier', MB_OK Or MB_INFORMATION);
End;

Procedure DlgHelp;
Begin
  MClr;
  Case DlgKind Of
    2 :
      Begin
        MAddS('Ajouter '#133' l''archive'#10#10);
        MAddS('Archive : le fichier '#133' cr'#130'er ; s''il existe, les '#130'l'#130'ments y sont ajout'#130's (ceux de ');
        MAddS('m'#136'me nom sont remplac'#130's) et l''archive garde son format.'#10);
        MAddS('Format : les formats que le programme sait '#130'crire. GZIP, BZIP2 et XZ ne prennent qu''un ');
        MAddS('seul fichier.'#10);
        MAddS('Niveau : de Sans compression (le plus rapide) '#133' Maximal (le plus petit).'#10);
        MAddS('Mot de passe : chiffrement ZIP traditionnel (facultatif).');
      End;
    3 :
      Begin
        MAddS('Extraire'#10#10);
        MAddS('Extraire vers : le dossier de destination (cr'#130#130' s''il n''existe pas).'#10);
        MAddS('Chemins complets : recr'#130'e les dossiers de l''archive ; Aucun chemin : tous les fichiers ');
        MAddS('vont directement dans le dossier.'#10);
        MAddS('Remplacer les fichiers existants : sinon un fichier d'#130'j'#133' pr'#130'sent est laiss'#130' tel quel ');
        MAddS('(Options -> Demander avant de remplacer : la question est pos'#130'e).');
      End;
    4 :
      Begin
        MAddS('Copier vers / D'#130'placer vers'#10#10);
        MAddS('Dans une archive, Copier extrait les '#130'l'#130'ments choisis dans le dossier ; D'#130'placer les ');
        MAddS('extrait puis les supprime de l''archive. Sur le disque, les fichiers et dossiers sont copi'#130's ');
        MAddS('ou d'#130'plac'#130's (avec leur contenu).');
      End;
  Else
    MAddS('Pas d''aide pour cette bo'#140'te.');
  End;
  Dmy := MShow('Aide', MB_OK Or MB_INFORMATION);
End;

{ ==================================================================== }
{ Commandes des boites                                                  }
{ ==================================================================== }

Procedure DlgCmd(Id : LongInt);
Var S : String; K : LongInt;
Begin
  If Id = ID_HELP Then
  Begin
    DlgHelp;
    Exit;
  End;
  Case DlgKind Of
    1 :
      If Id = ID_OK Then FdOk
      Else If Id = ID_CANCEL Then DlgEnd := ID_CANCEL;
    2 :
      If Id = 21 Then
      Begin
        S := UFull(CtlText(AdArcH), 'C:\');
        If FileDialog('Nom de l''archive', 'OK', fmSave, S) Then
        Begin
          SetText(AdArcH, WithExt(S, AdFormat));
          AdSync;
        End;
      End
      Else If Id = ID_OK Then
      Begin
        S := UUnquote(CtlText(AdArcH));
        AdSync;
        If S = '' Then
        Begin
          Dmy := WinAlarm(HWND_DESKTOP, 0);
          Exit;
        End;
        If UExt(S) = '' Then S := S + ArcFormatExt(AdFormat);
        AdName := UFull(S, UDirOf(AdName));
        If UIsDir(AdName) Then
        Begin
          Dmy := Ask('C''est un dossier : indiquez le nom du fichier d''archive.', MB_OK Or MB_WARNING);
          Exit;
        End;
        AdLevel := AL_NORMAL;
        For K := 0 To 3 Do If Checked(AdLv[K]) Then AdLevel := K;
        If AdFormat = AF_ZIP Then AdPass := CtlText(AdPassH) Else AdPass := '';
        DlgEnd := ID_OK;
      End
      Else If Id = ID_CANCEL Then DlgEnd := ID_CANCEL;
    3 :
      If Id = 31 Then
      Begin
        S := UUnquote(CtlText(ExDestH));
        If S = '' Then S := 'C:\';
        If UIsDir(S) Then K := 0 Else S := UDirOf(S);
        If FileDialog('Extraire vers', 'OK', fmFolder, S) Then SetText(ExDestH, S);
      End
      Else If Id = ID_OK Then
      Begin
        S := UUnquote(CtlText(ExDestH));
        If S = '' Then
        Begin
          Dmy := WinAlarm(HWND_DESKTOP, 0);
          Exit;
        End;
        ExDest := UFull(S, 'C:\');
        ExFull := Checked(ExFullH);
        ExOver := Checked(ExOverH);
        If ExPassH <> 0 Then ExPass := CtlText(ExPassH) Else ExPass := '';
        DlgEnd := ID_OK;
      End
      Else If Id = ID_CANCEL Then DlgEnd := ID_CANCEL;
    4 :
      If Id = 41 Then
      Begin
        S := UUnquote(CtlText(DsDestH));
        If Not UIsDir(S) Then S := UDirOf(S);
        If S = '' Then S := 'C:\';
        If FileDialog('Choisir le dossier', 'OK', fmFolder, S) Then SetText(DsDestH, S);
      End
      Else If Id = ID_OK Then
      Begin
        S := UUnquote(CtlText(DsDestH));
        If S = '' Then
        Begin
          Dmy := WinAlarm(HWND_DESKTOP, 0);
          Exit;
        End;
        DsResult := UFull(S, 'C:\');
        DlgEnd := ID_OK;
      End
      Else If Id = ID_CANCEL Then DlgEnd := ID_CANCEL;
    5 :
      If Id = ID_OK Then
      Begin
        MkResult := UTrim(CtlText(MkEdH));
        DlgEnd := ID_OK;
      End
      Else If Id = ID_CANCEL Then DlgEnd := ID_CANCEL;
    7 :
      If Id = ID_CANCEL Then
      Begin
        ArcCancel := 1;
        PgCanceled := True;
        Dmy := WinEnableWindow(PgCancelH, 0);
      End;
  Else
    If (Id = ID_OK) Or (Id = ID_CANCEL) Then DlgEnd := Id;
  End;
End;

Procedure DlgCtl(Id, Code : LongInt);
Var K : LongInt;
Begin
  Case DlgKind Of
    1 :
      If Id = 11 Then
      Begin
        K := WinSendMsg(FdList, LM_QUERYSELECTION, -1, 0);
        If (K >= 0) And (K < FdN) Then
        Begin
          If Code = LN_ENTER Then FdActivate(K)
          Else If (Code = LN_SELECT) And (FdMode = fmFolder) And (FdKind[K] <> 3) Then SetText(FdEdit, FdPathOf(K))
          Else If (Code = LN_SELECT) And (FdKind[K] = 0) And (FdMode <> fmMulti) Then SetText(FdEdit, FdItem[K]);
        End;
      End;
    2 :
      If (Id = 22) And ((Code = LN_SELECT) Or (Code = CBN_LBSELECT)) Then
      Begin
        AdSync;
        SetText(AdArcH, WithExt(UUnquote(CtlText(AdArcH)), AdFormat));
      End;
  End;
End;

Procedure DlgPaint(Ps, Kind : LongInt);
Begin
  Case Kind Of
    2 :
      Begin
        DGroup(Ps, 276, 86, 184, 112, 'Niveau');
        DTxt(Ps, 12, 6, 'Cr'#130'er une archive ou ajouter '#133' une archive existante.', CLR_BLACK, CLR_PALEGRAY);
      End;
    3 :
      Begin
        DGroup(Ps, 12, 82, 216, 72, 'Chemins');
      End;
    6 : InfoPaint(Ps);
    7 : PgPaint(Ps, True);
    8 : FormatsPaint(Ps);
    9 : AboutPaint(Ps);
  End;
End;

Procedure DlgTimer;
Begin
  If DlgKind = 7 Then PgTick;
End;

{ ==================================================================== }
{ Lancer un fichier avec son programme (comme l'Explorateur OS2-Zero)   }
{ ==================================================================== }

Function Comspec : String;
Var S : String;
Begin
  S := UGetEnv('COMSPEC');
  If (S = '') Or (Pos('PMSHELL', UUp(S)) > 0) Then S := 'C:\CMD.EXE';
  Comspec := S;
End;

Function AppPath(Const N : String) : String;
Var S : String;
Begin
  AppPath := '';
  If UIsFile('C:\' + N) Then AppPath := 'C:\' + N
  Else
  Begin
    S := Comspec;
    While (S <> '') And (S[Length(S)] <> '\') Do Delete(S, Length(S), 1);
    If (S <> '') And UIsFile(S + N) Then AppPath := S + N;
  End;
End;

Function QArg(Const S : String) : String;
Begin
  If (Pos(' ', S) > 0) And (Copy(S, 1, 1) <> '"') Then QArg := '"' + S + '"' Else QArg := S;
End;

Procedure SetDir(Dir : String);
Begin
  If (Length(Dir) >= 2) And (Dir[2] = ':') Then
  Begin
    Dmy := DosSetDefaultDisk(Ord(UpCase(Dir[1])) - 64);
    If Length(Dir) = 2 Then Dir := Dir + '\';
    Dmy := DosSetCurrentDir(UZ(Dir));
  End;
End;

Procedure RunPm(Const P, Params : String);
Var Res : Array[0..1] Of LongInt; Rc : LongInt;
Begin
  UPutZ(LongInt(@ArgBuf), P);
  UPutZ(LongInt(@ArgBuf) + Length(P) + 1, Params);
  UWrB(LongInt(@ArgBuf) + Length(P) + Length(Params) + 2, 0);
  UPutZ(LongInt(@UZBuf2), P);
  Res[0] := 0; Res[1] := 0;
  Rc := DosExecPgm(LongInt(@FailBuf), 64, 4, LongInt(@ArgBuf), 0, LongInt(@Res), LongInt(@UZBuf2));
  If Rc <> 0 Then
    Dmy := Ask('SYS1041: Impossible de lancer ' + P + ' (' + UInt(Rc) + ').', MB_OK Or MB_ERROR);
End;

{ programme en mode texte : nouvelle session }
Procedure RunProgram(Const Prog, Params, Dir : String);
Var Res : Array[0..1] Of LongInt; Rc, K, S : LongInt;
Begin
  SetDir(Dir);
  UPutZ(LongInt(@ArgBuf), Prog);
  K := Length(Prog) + 1;
  UPutZ(LongInt(@ArgBuf) + K, Params);
  UWrB(LongInt(@ArgBuf) + K + Length(Params) + 1, 0);
  S := KSes(4, UZ(UUp(UBase(Prog))), 0);
  If S < 0 Then
  Begin
    Dmy := Ask('Trop de sessions : fermez un programme.', MB_OK Or MB_WARNING);
    Exit;
  End;
  Dmy := KSes(16, S, 1);
  Dmy := KSes(12, S, 0);
  UPutZ(LongInt(@UZBuf2), Prog);
  Res[0] := 0; Res[1] := 0;
  Rc := DosExecPgm(LongInt(@FailBuf), 64, 4, LongInt(@ArgBuf), 0, LongInt(@Res), LongInt(@UZBuf2));
  If Rc <> 0 Then
  Begin
    Dmy := KSes(12, -1, 0);
    Dmy := KSes(17, S, 0);
    Dmy := Ask('SYS1041: Impossible de lancer ' + Prog + ' (' + UInt(Rc) + ').', MB_OK Or MB_ERROR);
  End
  Else Dmy := KSes(3, S, 0);
End;

{ programme de Presentation Manager ? (comme IsPmProgram de l'Explorateur) }
Var
  PmH, PmNSec, PmOptEnd : LongInt;
  PmB : Array[0..255] Of Byte;
  PmZip : Boolean;
  PmZName : Array[0..259] Of Byte;
  PmZBlk : Array[0..2] Of LongInt;

Function PmReadAt(Pos, N : LongInt) : Boolean;
Var A : LongInt;
Begin
  A := 0;
  PmReadAt := False;
  If PmZip Then
  Begin
    PmZBlk[0] := Pos; PmZBlk[1] := LongInt(@PmB); PmZBlk[2] := N;
    PmReadAt := KExeCtl(130, LongInt(@PmZName), LongInt(@PmZBlk), 0) = N;
    Exit;
  End;
  If DosSetFilePtr(PmH, Pos, 0, LongInt(@A)) <> 0 Then Exit;
  A := 0;
  If DosRead(PmH, LongInt(@PmB), N, LongInt(@A)) <> 0 Then Exit;
  PmReadAt := A = N;
End;

Function PmW(I : LongInt) : LongInt;
Begin
  PmW := PmB[I] Or (PmB[I + 1] Shl 8);
End;

Function PmD(I : LongInt) : LongInt;
Begin
  PmD := PmW(I) Or (PmW(I + 2) Shl 16);
End;

Function PmFileOfs(R : LongInt) : LongInt;
Var I, VS, VA, Raw, RS : LongInt;
Begin
  PmFileOfs := -1;
  For I := 0 To PmNSec - 1 Do
    If PmReadAt(PmOptEnd + I * 40, 40) Then
    Begin
      VS := PmD(8); VA := PmD(12); RS := PmD(16); Raw := PmD(20);
      If VS < RS Then VS := RS;
      If (R >= VA) And (R < VA + VS) Then
      Begin
        PmFileOfs := R - VA + Raw;
        Exit;
      End;
    End;
End;

Function IsPmProgram(Const Path : String) : Boolean;
Var A, Ne, Imp, Off, K, J, Rva, NmOff, Opt : LongInt; S : String; R : Boolean;
Begin
  IsPmProgram := False;
  R := False;
  PmH := 0; A := 0;
  PmZip := False;
  If DosOpen(UZ(Path), LongInt(@PmH), LongInt(@A), 0, 0, 1, $40, 0) <> 0 Then Exit;
  If PmReadAt(0, 64) And (PmB[0] = Ord('M')) And (PmB[1] = Ord('Z')) Then
  Begin
    If PmD($1C) = $5A32534F Then
    Begin
      For K := 1 To Length(Path) Do PmZName[K - 1] := Ord(Path[K]);
      PmZName[Length(Path)] := 0;
      PmZip := True;
    End;
    Ne := PmD($3C);
    If (Ne > 0) And PmReadAt(Ne, 248) Then
    Begin
      If (PmB[0] = Ord('L')) And ((PmB[1] = Ord('X')) Or (PmB[1] = Ord('E'))) Then
        R := (PmD($10) And $700) = $300
      Else If (PmB[0] = Ord('N')) And (PmB[1] = Ord('E')) Then
        R := (PmW($0C) And $300) = $300
      Else If (PmB[0] = Ord('P')) And (PmB[1] = Ord('E')) And (PmB[2] = 0) And (PmB[3] = 0) Then
      Begin
        PmNSec := PmW(6); Opt := Ne + 24; PmOptEnd := Opt + PmW(20);
        If PmW(24) = $20B Then Imp := PmD(24 + 120) Else Imp := PmD(24 + 104);
        Off := -1;
        If (Imp <> 0) And (PmNSec > 0) And (PmNSec < 64) Then Off := PmFileOfs(Imp);
        K := 0;
        While (Off > 0) And (K < 64) Do
        Begin
          If Not PmReadAt(Off + K * 20, 20) Then K := 64
          Else
          Begin
            Rva := PmD(12);
            If Rva = 0 Then K := 64
            Else
            Begin
              NmOff := PmFileOfs(Rva);
              S := '';
              If (NmOff > 0) And PmReadAt(NmOff, 16) Then
              Begin
                J := 0;
                While (J < 16) And (PmB[J] <> 0) Do
                Begin
                  S := S + UpCase(Chr(PmB[J]));
                  Inc(J);
                End;
              End;
              If (Copy(S, 1, 5) = 'PMWIN') Or (Copy(S, 1, 5) = 'PMGPI') Or (Copy(S, 1, 7) = 'PMMERGE') Then
              Begin
                R := True;
                K := 64;
              End;
              Inc(K);
            End;
          End;
        End;
      End;
    End;
  End;
  Dmy := DosClose(PmH);
  IsPmProgram := R;
End;

Procedure OpenFile(Const P : String);
Var X, A, D : String;
Begin
  X := UExt(P);
  D := UDirOf(P);
  If (X = 'EXE') And IsPmProgram(P) Then
  Begin
    SetDir(D);
    RunPm(P, '');
  End
  Else If (X = 'EXE') Or (X = 'COM') Then RunProgram(P, '', D)
  Else If (X = 'CMD') Or (X = 'BAT') Then RunProgram(Comspec, '/C ' + QArg(P), D)
  Else
  Begin
    A := '';
    If ((X = 'DOC') Or (X = 'DOCX') Or (X = 'WPD') Or (X = 'PDF')) And (AppPath('WORDIUM.EXE') <> '') Then
      A := AppPath('WORDIUM.EXE')
    Else If ((X = 'XLC') Or (X = 'XLS') Or (X = 'XLSX')) And (AppPath('EXCELSIO.EXE') <> '') Then
      A := AppPath('EXCELSIO.EXE')
    Else If (X = 'TXT') Or (X = 'PAS') Or (X = 'INI') Or (X = 'SYS') Or (X = 'LOG') Or (X = 'CFG') Or (X = 'ME') Or
            (X = 'INC') Or (X = 'ASM') Or (X = 'DOC') Or (X = 'C') Or (X = 'H') Or (X = 'LST') Or (X = '') Then
    Begin
      A := AppPath('PASDEV.EXE');
      If A = '' Then A := AppPath('NOTEPAD.EXE');
    End
    Else If X = 'WAV' Then A := AppPath('DIGAUDIO.EXE')
    Else If (X = 'MP3') Or (X = 'M3U') Or (X = 'PLS') Then A := AppPath('MP3PLAY.EXE')
    Else If (X = 'SON') Or (X = 'MID') Then A := AppPath('NOTATOR.EXE')
    Else If (X = 'HTM') Or (X = 'HTML') Then A := AppPath('BROWSER.EXE')
    Else If (X = 'BMP') Or (X = 'PCX') Or (X = 'GIF') Or (X = 'PNG') Or (X = 'JPG') Or (X = 'JPE') Or
            (X = 'TIF') Or (X = 'ICO') Or (X = 'CUR') Or (X = 'PPM') Or (X = 'LBM') Or (X = 'DIB') Then
      A := AppPath('PAINT.EXE');
    If A <> '' Then
    Begin
      SetDir(D);
      RunPm(A, QArg(P));
    End
    Else
      Dmy := Ask('Aucune application n''est associ'#130'e '#133' ce fichier :' + #10 + P, MB_OK Or MB_INFORMATION);
  End;
End;

{ ==================================================================== }
{ Navigation                                                            }
{ ==================================================================== }

Function LocText : String;
Begin
  Case View Of
    vwDrives : LocText := 'Lecteurs';
    vwFs : LocText := FsDir;
  Else
    If ArcDir = '' Then LocText := ArcFile Else LocText := ArcFile + '\' + ArcDir;
  End;
End;

Procedure SetLocation;
Begin
  If Frame <> 0 Then Dmy := WinSetWindowText(Frame, UZ(AppTitle + ' - ' + LocText));
  If HAddr <> 0 Then SetText(HAddr, LocText);
  Log('LOC ' + LocText + ' (' + UInt(NIt) + ')');
End;

{ place le curseur sur l'element nomme (ou le premier) }
Procedure FocusName(Const Nm : String);
Var K : LongInt;
Begin
  Cur := 0;
  If NIt = 0 Then Cur := -1;
  If Nm <> '' Then
    For K := 0 To NIt - 1 Do
      If UUp(DI(K)^.Name) = UUp(Nm) Then Cur := K;
  Anchor := Cur;
  Top := 0;
  ShowCur;
  Top := UMax(0, UMin(Top, Cur - VisRows Div 2));
  If (Cur >= Top + VisRows) Then ShowCur;
  ClampTop;
End;

Procedure AfterList(Const Nm : String);
Begin
  SortItems;
  Geometry;
  FocusName(Nm);
  SetLocation;
  SyncMenu;
  Repaint;
End;

Procedure GoDrives(Const Nm : String);
Begin
  If ArcFile <> '' Then ArcClose;
  View := vwDrives;
  ListDrives;
  AfterList(Nm);
End;

Function GoFs(D : String; Const Nm : String) : Boolean;
Begin
  GoFs := False;
  If (Length(D) = 2) And (D[2] = ':') Then D := D + '\';
  While (Length(D) > 3) And (D[Length(D)] = '\') Do Delete(D, Length(D), 1);
  If Not UIsDir(D) Then
  Begin
    Dmy := Ask('Dossier introuvable : ' + D, MB_OK Or MB_ERROR);
    Exit;
  End;
  If ArcFile <> '' Then ArcClose;
  View := vwFs;
  FsDir := D;
  If Not ListFs(D) Then
  Begin
    Dmy := Ask('Impossible de lire le dossier ' + D, MB_OK Or MB_ERROR);
  End;
  AfterList(Nm);
  GoFs := True;
End;

Procedure GoArcDir(Const D, Nm : String);
Begin
  View := vwArc;
  If ArcDirExists(D) Then ArcDir := D Else ArcDir := '';
  ListArc(ArcDir);
  AfterList(Nm);
End;

{ ouvre une archive comme un dossier }
Function OpenArchive(Const P, Inner, Nm : String) : Boolean;
Var R : LongInt;
Begin
  OpenArchive := False;
  If ArcFile <> '' Then ArcClose;
  JArc := P;
  R := RunJob('Ouverture de ' + UBase(P), jkOpen, 500);
  If R <> AE_OK Then
  Begin
    ErrBox('Impossible d''ouvrir l''archive ' + P, R);
    ArcClose;
    If (View = vwArc) Or (View = vwFs) Then
    Begin
      View := vwFs;
      If Not UIsDir(FsDir) Then FsDir := UDirOf(P);
      If ListFs(FsDir) Then ;
      AfterList(UBase(P));
    End;
    Exit;
  End;
  FsDir := UDirOf(P);
  GoArcDir(EntNorm(Inner), Nm);
  OpenArchive := True;
End;

Procedure GoUp;
Var D, N : String;
Begin
  Case View Of
    vwArc :
      If ArcDir <> '' Then
      Begin
        N := UBase(ArcDir);
        GoArcDir(EntParent(ArcDir), N);
      End
      Else
      Begin
        N := UBase(ArcFile); D := UDirOf(ArcFile);
        If GoFs(D, N) Then ;
      End;
    vwFs :
      If Length(FsDir) <= 3 Then GoDrives(Copy(FsDir, 1, 2))
      Else If GoFs(UDirOf(FsDir), UBase(FsDir)) Then ;
  End;
End;

{ aller a un emplacement tape : dossier, archive, dossier dans une archive }
Procedure GoAddress(S : String);
Var T, Pre, Inner : String; K : LongInt;
Begin
  S := UUnquote(S);
  If (S = '') Or (UUp(S) = 'LECTEURS') Then
  Begin
    GoDrives('');
    Exit;
  End;
  If View = vwFs Then T := UFull(S, FsDir) Else If View = vwArc Then T := UFull(S, UDirOf(ArcFile))
  Else T := UFull(S, 'C:\');
  { dossier dans l'archive deja ouverte }
  If (View = vwArc) And (Copy(UUp(T), 1, Length(ArcFile) + 1) = UUp(ArcFile) + '\') Then
  Begin
    Inner := EntNorm(Copy(T, Length(ArcFile) + 2, 255));
    If ArcDirExists(Inner) Then
    Begin
      GoArcDir(Inner, '');
      Exit;
    End;
  End;
  If (View = vwArc) And (UUp(T) = UUp(ArcFile)) Then
  Begin
    GoArcDir('', '');
    Exit;
  End;
  If UIsDir(T) Then
  Begin
    If GoFs(T, '') Then ;
    Exit;
  End;
  K := Length(T);
  While K >= 3 Do
  Begin
    If (K = Length(T)) Or (T[K + 1] = '\') Then
    Begin
      Pre := Copy(T, 1, K);
      If UIsFile(Pre) Then
      Begin
        Inner := Copy(T, K + 2, 255);
        If ArcDetect(Pre) <> AF_NONE Then
        Begin
          If OpenArchive(Pre, Inner, '') Then ;
        End
        Else If GoFs(UDirOf(Pre), UBase(Pre)) Then ;
        Exit;
      End;
    End;
    Dec(K);
  End;
  Dmy := Ask('Emplacement introuvable :' + #10 + T, MB_OK Or MB_ERROR);
  SetLocation;
End;

Procedure Refresh;
Var N : String; P : PItem;
Begin
  P := CurItem;
  If P <> Nil Then N := P^.Name Else N := '';
  Case View Of
    vwDrives : GoDrives(N);
    vwFs : If GoFs(FsDir, N) Then ;
  Else
    If OpenArchive(ArcFile, ArcDir, N) Then ;
  End;
End;

{ ==================================================================== }
{ Selection des entrees de l'archive pour le moteur                     }
{ ==================================================================== }

{ chemin dans l'archive de l'element P de la vue }
Function ItemArcPath(P : PItem) : String;
Begin
  If ArcDir = '' Then ItemArcPath := P^.Name Else ItemArcPath := ArcDir + '\' + P^.Name;
End;

{ ArcSel d'apres les elements choisis ; Deep : aussi le contenu des
  dossiers (Supprimer, Tester) ; sinon un dossier choisi suffit (le
  moteur extrait tout son contenu) }
Function MarkArcSel(Deep : Boolean) : LongInt;
Var K, J, N : LongInt; P : PItem; U : String;
Begin
  For J := 0 To ArcCount - 1 Do ArcSel[J] := 0;
  N := 0;
  For K := 0 To NIt - 1 Do
  Begin
    P := It(K);
    If P^.Sel Then
    Begin
      Inc(N);
      If P^.Ent >= 0 Then ArcSel[P^.Ent] := 1;
      If (P^.Kind = ikDir) And (Deep Or (P^.Ent < 0)) Then
      Begin
        U := UUp(ItemArcPath(P)) + '\';
        For J := 0 To ArcCount - 1 Do
          If Copy(UUp(EntNorm(ArcEnt[J]^.Name)), 1, Length(U)) = U Then ArcSel[J] := 1;
      End;
    End;
  End;
  MarkArcSel := N;
End;

{ nombre de fichiers deja presents a l'arrivee d'une extraction }
Function Conflicts(Const Dest : String; Full : Boolean; Const Strip : String) : LongInt;
Var K, J, N : LongInt; Nm, U : String; Mark : Boolean;
Begin
  N := 0;
  For K := 0 To ArcCount - 1 Do
    If Not ArcEnt[K]^.IsDir Then
    Begin
      Nm := EntNorm(ArcEnt[K]^.Name);
      Mark := ArcSel[K] <> 0;
      If Not Mark Then
        For J := 0 To ArcCount - 1 Do
          If (ArcSel[J] <> 0) And ArcEnt[J]^.IsDir And Not Mark Then
          Begin
            U := UUp(EntNorm(ArcEnt[J]^.Name)) + '\';
            If Copy(UUp(Nm), 1, Length(U)) = U Then Mark := True;
          End;
      If Mark Then
      Begin
        If Full Then
        Begin
          If (Strip <> '') And (Copy(UUp(Nm), 1, Length(Strip) + 1) = UUp(Strip) + '\') Then
            Delete(Nm, 1, Length(Strip) + 1);
        End
        Else Nm := UBase(Nm);
        If UIsFile(UJoin(Dest, Nm)) Then Inc(N);
      End;
      If N > 99 Then
      Begin
        Conflicts := N;
        Exit;
      End;
    End;
  Conflicts := N;
End;

{ demande pour les fichiers existants : faux = annuler }
Function AskOverwrite(Const Dest : String; Full : Boolean; Const Strip : String; Var Over : Boolean) : Boolean;
Var N, R : LongInt;
Begin
  AskOverwrite := True;
  If Over Or Not AskRepl Then Exit;
  N := Conflicts(Dest, Full, Strip);
  If N = 0 Then Exit;
  MClr;
  If N > 99 Then MAddS('Plus de 100 fichiers existent d'#130'j'#133' dans ' + Dest + '.')
  Else MAddS(UNum(N) + ' fichier(s) existe(nt) d'#130'j'#133' dans ' + Dest + '.');
  MAddS(#10#10'Voulez-vous les remplacer ?'#10'(Non : les fichiers existants sont gard'#130's.)');
  R := MShow('Confirmer le remplacement', MB_YESNOCANCEL Or MB_QUERY);
  If R = MBID_CANCEL Then AskOverwrite := False;
  Over := R = MBID_YES;
End;

{ ==================================================================== }
{ Commandes                                                             }
{ ==================================================================== }

Function ArcNeedPass : Boolean;
Var K : LongInt;
Begin
  ArcNeedPass := False;
  For K := 0 To ArcCount - 1 Do
    If ArcEnt[K]^.Crypted Then
    Begin
      ArcNeedPass := True;
      Exit;
    End;
End;

{ dossier propose pour extraire l'archive A : son dossier + son nom sans extension }
Function ExtractTarget(Const A : String) : String;
Begin
  ExtractTarget := UJoin(UDirOf(A), UNoExt(UBase(A)));
End;

{ extrait la selection de l'archive ouverte (Ask : boite Extraire) ;
  vrai si tout s'est bien passe }
Function ExtractOpen(Dest : String; Ask0, Full : Boolean; Const Strip : String; Var Files : LongInt) : Boolean;
Var R : LongInt; Over : Boolean; Pass : String;
Begin
  ExtractOpen := False;
  Files := 0;
  Over := Not AskRepl;
  Pass := ArcPassword;
  If Ask0 Then
    If Not ExtractDialog(Dest, Full, Over, ArcNeedPass, Pass, 'Archive : ' + UBase(ArcFile)) Then Exit;
  ArcPassword := Pass;
  If Not UMkDirs(Dest) Then
  Begin
    Dmy := Ask('Impossible de cr'#130'er le dossier ' + Dest, MB_OK Or MB_ERROR);
    Exit;
  End;
  If Not AskOverwrite(Dest, Full, Strip, Over) Then Exit;
  JDest := Dest; JFull := Full; JOver := Over; JStrip := Strip;
  R := RunJob('Extraction', jkExtract, 0);
  Files := ArcProgFiles;
  If R <> AE_OK Then
  Begin
    ErrBox('Extraction vers ' + Dest, R);
    Exit;
  End;
  ExtractOpen := True;
End;

Procedure ExtractDoneBox(Const Dest : String; Files : LongInt);
Begin
  Dmy := Ask('Extraction termin'#130'e : ' + UNum(Files) + ' fichier(s) dans ' + Dest + '.', MB_OK Or MB_INFORMATION);
End;

{ archives choisies dans un dossier du disque }
Function FsChosenArcs(Var L : Array Of String) : LongInt;
Var K, N : LongInt; Any : Boolean; P : PItem;
Begin
  N := 0;
  Any := SelCount > 0;
  For K := 0 To NIt - 1 Do
  Begin
    P := DI(K);
    If (P^.Kind = ikArc) And (P^.Sel Or ((Not Any) And (K = Cur))) And (N <= High(L)) Then
    Begin
      L[N] := UJoin(FsDir, P^.Name);
      Inc(N);
    End;
  End;
  FsChosenArcs := N;
End;

Procedure DoExtract(Here : Boolean);
Var Dest, Strip, Back, BackNm, D : String; N, K, R, F, Tot : LongInt; Full, Over, None : Boolean; Pass : String;
    L : Array[0..63] Of String;
Begin
  CalcEnables;
  If Not EnExtract Then Exit;
  If View = vwArc Then
  Begin
    { selection (ou tout le dossier courant) de l'archive ouverte }
    None := SelCount = 0;
    If None Then
      For K := 0 To NIt - 1 Do It(K)^.Sel := True;
    N := MarkArcSel(False);
    If None Then ClearSel;
    Strip := ArcDir;
    Dest := ExtractTarget(ArcFile);
    If ExtractOpen(Dest, Not Here, True, Strip, F) Then ExtractDoneBox(Dest, F);
    Repaint;
    Exit;
  End;
  { archives du disque : chacune est ouverte puis extraite }
  N := FsChosenArcs(L);
  If N = 0 Then Exit;
  Back := FsDir; BackNm := '';
  If CurItem <> Nil Then BackNm := CurItem^.Name;
  If N = 1 Then Dest := ExtractTarget(L[0]) Else Dest := FsDir;
  Full := True; Over := Not AskRepl; Pass := '';
  If Not Here Then
  Begin
    If N = 1 Then D := 'Archive : ' + UBase(L[0]) Else D := UNum(N) + ' archives (chacune dans un dossier '#133' son nom)';
    If Not ExtractDialog(Dest, Full, Over, False, Pass, D) Then Exit;
  End;
  Tot := 0;
  For K := 0 To N - 1 Do
  Begin
    JArc := L[K];
    R := RunJob('Ouverture de ' + UBase(L[K]), jkOpen, 500);
    If R <> AE_OK Then
    Begin
      ErrBox('Impossible d''ouvrir l''archive ' + L[K], R);
      Continue;
    End;
    ArcPassword := Pass;
    For R := 0 To ArcCount - 1 Do ArcSel[R] := 0;
    ListArc('');
    For R := 0 To NIt - 1 Do It(R)^.Sel := True;
    Dmy := MarkArcSel(False);
    If N = 1 Then D := Dest Else D := UJoin(Dest, UNoExt(UBase(L[K])));
    If Not ExtractOpen(D, False, Full, '', F) Then
    Begin
      ArcClose;
      Break;
    End;
    Tot := Tot + F;
    ArcClose;
  End;
  If GoFs(Back, BackNm) Then ;
  If Tot > 0 Then ExtractDoneBox(Dest, Tot);
End;

Procedure TestResultBox(Const A : String; R : LongInt);
Begin
  If (R = AE_OK) And (ArcTestBad = 0) Then
    Dmy := Ask('Aucune erreur dans les ' + UNum(ArcProgFiles) + ' fichiers de ' + UBase(A) + '.',
               MB_OK Or MB_INFORMATION)
  Else If R = AE_CANCEL Then ErrBox('Test de ' + UBase(A), R)
  Else
  Begin
    MClr;
    If ArcTestBad > 0 Then MAddS(UNum(ArcTestBad) + ' erreur(s) dans ' + UBase(A) + ' (' + UNum(ArcProgFiles) +
                                 ' fichiers test'#130's).'#10#10);
    MAddS(ArcErrText(R));
    If ArcErrName <> '' Then MAddS(#10#10#144'l'#130'ment en cause : ' + ArcErrName);
    Dmy := MShow('Test de l''archive', MB_OK Or MB_ERROR);
  End;
End;

Procedure DoTest;
Var N, K, R : LongInt; L : Array[0..63] Of String; Back, BackNm : String;
Begin
  CalcEnables;
  If Not EnTest Then Exit;
  If View = vwArc Then
  Begin
    If SelCount = 0 Then
      For K := 0 To ArcCount - 1 Do ArcSel[K] := 0
    Else Dmy := MarkArcSel(True);
    R := RunJob('Test', jkTest, 0);
    TestResultBox(ArcFile, R);
    Exit;
  End;
  N := FsChosenArcs(L);
  Back := FsDir; BackNm := '';
  If CurItem <> Nil Then BackNm := CurItem^.Name;
  For K := 0 To N - 1 Do
  Begin
    JArc := L[K];
    R := RunJob('Ouverture de ' + UBase(L[K]), jkOpen, 500);
    If R <> AE_OK Then ErrBox('Impossible d''ouvrir l''archive ' + L[K], R)
    Else
    Begin
      For R := 0 To ArcCount - 1 Do ArcSel[R] := 0;
      R := RunJob('Test de ' + UBase(L[K]), jkTest, 0);
      TestResultBox(L[K], R);
      ArcClose;
    End;
  End;
  If GoFs(Back, BackNm) Then ;
End;

{ Ajouter : sur le disque, la selection va dans une archive (boite
  Ajouter) ; dans une archive, des fichiers choisis vont dans son dossier
  courant }
Procedure DoAdd;
Var N, K, R, Fmt, Lvl : LongInt; Name, Pass, Back, D, S : String; P : PItem;
Begin
  CalcEnables;
  If Not EnAdd Then Exit;
  If View = vwArc Then
  Begin
    If ArcIsSingle(ArcFormat) Then
    Begin
      Dmy := Ask('Une archive ' + ArcFormatName(ArcFormat) + ' ne contient qu''un seul fichier : cr'#130'ez une ' +
                 'nouvelle archive depuis le disque.', MB_OK Or MB_WARNING);
      Exit;
    End;
    D := UDirOf(ArcFile);
    If Not FileDialog('Ajouter '#133' ' + UBase(ArcFile), '~Ajouter', fmMulti, D) Then Exit;
    If FdResN = 0 Then Exit;
    ArcAddCount := 0;
    For K := 0 To FdResN - 1 Do
      If ArcAddCount < ArcMaxAdd Then
      Begin
        ArcAddList[ArcAddCount] := FdRes[K];
        Inc(ArcAddCount);
      End;
    S := FdDir;
    If (Length(S) > 3) And (S[Length(S)] = '\') Then Delete(S, Length(S), 1);
    ArcAddBase := S;
    ArcAddPrefix := ArcDir;
    ArcPassword := '';
    Back := ArcDir;
    JArc := ArcFile; JFmt := ArcFormat; JLvl := DefLvl;
    R := RunJob('Compression', jkAdd, 0);
    If R <> AE_OK Then ErrBox('Ajout '#133' ' + ArcFile, R)
    Else Dmy := Ask('Ajout termin'#130' : ' + UNum(ArcAddCount) + ' '#130'l'#130'ment(s) dans ' + UBase(ArcFile) + '.',
                    MB_OK Or MB_INFORMATION);
    If OpenArchive(JArc, Back, UBase(FdRes[0])) Then ;
    Exit;
  End;
  { disque }
  Dmy := UseSel;
  ArcAddCount := 0;
  For K := 0 To NIt - 1 Do
  Begin
    P := DI(K);
    If P^.Sel And (ArcAddCount < ArcMaxAdd) Then
    Begin
      ArcAddList[ArcAddCount] := UJoin(FsDir, P^.Name);
      Inc(ArcAddCount);
    End;
  End;
  If ArcAddCount = 0 Then Exit;
  ArcAddBase := FsDir;
  ArcAddPrefix := '';
  If ArcAddCount = 1 Then Name := UJoin(FsDir, UNoExt(UBase(ArcAddList[0])))
  Else If Length(FsDir) > 3 Then Name := UJoin(FsDir, UBase(FsDir))
  Else Name := UJoin(FsDir, 'ARCHIVE');
  Fmt := DefFmt;
  If Not ArcCanWrite(Fmt) Then Fmt := AF_ZIP;
  Name := Name + ArcFormatExt(Fmt);
  Lvl := DefLvl; Pass := '';
  If Not AddDialog(Name, Fmt, Lvl, ArcAddCount, Pass) Then Exit;
  ArcPassword := Pass;
  JArc := Name; JFmt := Fmt; JLvl := Lvl;
  R := RunJob('Compression', jkAdd, 0);
  If R <> AE_OK Then ErrBox('Compression dans ' + Name, R)
  Else Dmy := Ask('Compression termin'#130'e : ' + UNum(ArcAddCount) + ' '#130'l'#130'ment(s) dans ' + Name + '.',
                  MB_OK Or MB_INFORMATION);
  If UUp(UDirOf(Name)) = UUp(FsDir) Then
  Begin
    If GoFs(FsDir, UBase(Name)) Then ;
  End
  Else If GoFs(FsDir, '') Then ;
End;

Procedure DoCopyMove(Move : Boolean);
Var N, K, R, F : LongInt; Dest, T, Back : String; P : PItem; Over : Boolean;
Begin
  CalcEnables;
  If Move And Not EnMove Then Exit;
  If (Not Move) And Not EnCopy Then Exit;
  N := UseSel;
  If N = 0 Then Exit;
  If Move Then T := 'D'#130'placer vers' Else T := 'Copier vers';
  If View = vwArc Then
  Begin
    Dest := UDirOf(ArcFile);
    If Not DestDialog(T, UNum(N) + ' '#130'l'#130'ment(s) de ' + UBase(ArcFile), Dest) Then Exit;
    Dmy := MarkArcSel(False);
    If Not ExtractOpen(Dest, False, True, ArcDir, F) Then Exit;
    If Not Move Then
      Dmy := Ask('Copie termin'#130'e : ' + UNum(F) + ' fichier(s) dans ' + Dest + '.', MB_OK Or MB_INFORMATION);
    If Move Then
    Begin
      Dmy := MarkArcSel(True);
      R := RunJob('Suppression', jkDelete, 0);
      If R <> AE_OK Then ErrBox('Suppression dans ' + ArcFile, R)
      Else Dmy := Ask('D'#130'placement termin'#130' : ' + UNum(F) + ' fichier(s) dans ' + Dest + '.',
                      MB_OK Or MB_INFORMATION);
      Back := ArcDir;
      If OpenArchive(ArcFile, Back, '') Then ;
    End
    Else Repaint;
    Exit;
  End;
  If View <> vwFs Then Exit;
  Dest := FsDir;
  If Not DestDialog(T, UNum(N) + ' '#130'l'#130'ment(s) de ' + FsDir, Dest) Then Exit;
  If Not UMkDirs(Dest) Then
  Begin
    Dmy := Ask('Impossible de cr'#130'er le dossier ' + Dest, MB_OK Or MB_ERROR);
    Exit;
  End;
  FsN := 0;
  For K := 0 To NIt - 1 Do
  Begin
    P := DI(K);
    If P^.Sel And (FsN < ArcMaxAdd) Then
    Begin
      FsSrc[FsN] := UJoin(FsDir, P^.Name);
      Inc(FsN);
    End;
  End;
  { elements deja presents }
  Over := Not AskRepl;
  If AskRepl Then
  Begin
    F := 0;
    For K := 0 To FsN - 1 Do
      If (UUp(UJoin(Dest, UBase(FsSrc[K]))) <> UUp(FsSrc[K])) And UExists(UJoin(Dest, UBase(FsSrc[K]))) Then Inc(F);
    If F > 0 Then
    Begin
      R := Ask(UNum(F) + ' '#130'l'#130'ment(s) existe(nt) d'#130'j'#133' dans ' + Dest + '.'#10#10 +
               'Voulez-vous les remplacer ?', MB_YESNOCANCEL Or MB_QUERY);
      If R = MBID_CANCEL Then Exit;
      Over := R = MBID_YES;
    End;
  End;
  JDest := Dest; JOver := Over;
  If Move Then R := RunJob('D'#130'placement', jkFsMove, 0) Else R := RunJob('Copie', jkFsCopy, 0);
  If R = AE_CANCEL Then ErrBox('', R)
  Else If FsErr <> 0 Then
    Dmy := Ask('Impossible de traiter ' + FsErrName + #10 + UFileErr(FsErr), MB_OK Or MB_ERROR)
  Else If Move Then Dmy := Ask('D'#130'placement termin'#130' : ' + UNum(FsN) + ' '#130'l'#130'ment(s) vers ' + Dest + '.',
                               MB_OK Or MB_INFORMATION)
  Else Dmy := Ask('Copie termin'#130'e : ' + UNum(FsN) + ' '#130'l'#130'ment(s) vers ' + Dest + '.', MB_OK Or MB_INFORMATION);
  If GoFs(FsDir, '') Then ;
End;

Procedure DoDelete;
Var N, R : LongInt; Back, Nm : String;
Begin
  CalcEnables;
  If Not EnDelete Then Exit;
  N := UseSel;
  If N = 0 Then Exit;
  If View = vwArc Then
  Begin
    If N = 1 Then R := Ask('Supprimer l'''#130'l'#130'ment s'#130'lectionn'#130' de l''archive ?', MB_YESNO Or MB_QUERY)
    Else R := Ask('Supprimer les ' + UNum(N) + ' '#130'l'#130'ments s'#130'lectionn'#130's de l''archive ?',
                  MB_YESNO Or MB_QUERY);
    If R <> MBID_YES Then Exit;
    Dmy := MarkArcSel(True);
    R := RunJob('Suppression', jkDelete, 0);
    If R <> AE_OK Then ErrBox('Suppression dans ' + ArcFile, R);
    Back := ArcDir;
    { le moteur a rouvert l'archive }
    If ArcFile <> '' Then GoArcDir(Back, '') Else If GoFs(FsDir, '') Then ;
    Exit;
  End;
  If View <> vwFs Then Exit;
  If N = 1 Then R := Ask('Supprimer l'''#130'l'#130'ment s'#130'lectionn'#130' du disque ?', MB_YESNO Or MB_WARNING)
  Else R := Ask('Supprimer les ' + UNum(N) + ' '#130'l'#130'ments s'#130'lectionn'#130's du disque ?', MB_YESNO Or MB_WARNING);
  If R <> MBID_YES Then Exit;
  FsN := 0;
  For R := 0 To NIt - 1 Do
    If DI(R)^.Sel And (FsN < ArcMaxAdd) Then
    Begin
      FsSrc[FsN] := UJoin(FsDir, DI(R)^.Name);
      Inc(FsN);
    End;
  Nm := '';
  R := RunJob('Suppression', jkFsDelete, 0);
  If FsErr <> 0 Then Dmy := Ask('Impossible de supprimer ' + FsErrName + #10 + UFileErr(FsErr), MB_OK Or MB_ERROR);
  If GoFs(FsDir, Nm) Then ;
End;

{ --- informations, proprietes --- }

Procedure ArcInfoRows(Const A : String);
Var K, Files, Dirs, Sz, Pk, Cr, Fs, Dt, At : LongInt; M, S : String;
Begin
  InN := 0;
  Files := 0; Dirs := 0; Sz := 0; Pk := 0; Cr := 0; M := '';
  For K := 0 To ArcCount - 1 Do
    If ArcEnt[K]^.IsDir Then Inc(Dirs)
    Else
    Begin
      Inc(Files);
      Sz := Sz + ArcEnt[K]^.Size; Pk := Pk + ArcEnt[K]^.Packed;
      If ArcEnt[K]^.Crypted Then Inc(Cr);
      S := ArcEnt[K]^.Method;
      If (S <> '') And (Pos(',' + UUp(S) + ',', ',' + UUp(M) + ',') = 0) And (Length(M) < 200) Then
      Begin
        If M = '' Then M := S Else M := M + ', ' + S;
      End;
    End;
  InAdd('Archive :', UBase(A));
  InAdd('Dossier :', UDirOf(A));
  InAdd('Format :', ArcFormatName(ArcFormat));
  If ArcCanWrite(ArcFormat) Then InAdd('Modification :', 'possible') Else InAdd('Modification :', 'lecture seule');
  If UFileInfo(A, Fs, Dt, At) Then
  Begin
    InAdd('Taille du fichier :', USizeKo(Fs) + ' (' + UNum(Fs) + ' octets)');
    InAdd('Modifi'#130' le :', ULongDate(Dt));
  End;
  InAdd('Fichiers :', UNum(Files));
  InAdd('Dossiers :', UNum(Dirs));
  InAdd('Taille d''origine :', USizeKo(Sz) + ' (' + UNum(Sz) + ' octets)');
  InAdd('Taille compress'#130'e :', USizeKo(Pk) + ' (' + UNum(Pk) + ' octets)');
  InAdd('Taux global :', URatio(Sz, Pk));
  InAdd('M'#130'thodes :', M);
  If Cr > 0 Then InAdd('Chiffr'#130's :', UNum(Cr) + ' fichier(s)');
  If ArcComment <> '' Then InAdd('Commentaire :', ArcComment);
  InIcon := ikArc;
End;

Procedure ItemRows(P : PItem);
Var F, T : LongInt; S : String;
Begin
  InN := 0;
  If P^.Kind = ikDrive Then
  Begin
    InAdd('Lecteur :', P^.Name);
    InAdd('Nom :', P^.Method);
    InAdd('Syst'#138'me de fichiers :', P^.Typ);
    If P^.Size > 0 Then
    Begin
      InAdd('Taille :', UNum(P^.Size) + ' Ko');
      InAdd('Libre :', UNum(P^.Free) + ' Ko');
    End;
    Exit;
  End;
  InAdd('Nom :', P^.Name);
  If View = vwArc Then
  Begin
    InAdd('Archive :', ArcFile);
    InAdd('Chemin :', ItemArcPath(P));
  End
  Else InAdd('Dossier :', FsDir);
  InAdd('Type :', ItemKindName(P));
  If (P^.Kind <> ikDir) Or (View = vwArc) Then InAdd('Taille :', USizeKo(P^.Size) + ' (' + UNum(P^.Size) + ' octets)');
  If View = vwArc Then
  Begin
    InAdd('Compress'#130' :', USizeKo(P^.Packed) + ' (' + UNum(P^.Packed) + ' octets)');
    InAdd('Taux :', URatio(P^.Size, P^.Packed));
    If P^.Kind <> ikDir Then
    Begin
      InAdd('M'#130'thode :', P^.Method);
      InAdd('CRC :', UHex8(P^.Crc));
      If P^.Crypted Then InAdd('Chiffr'#130' :', 'oui') Else InAdd('Chiffr'#130' :', 'non');
    End;
  End
  Else If P^.Kind = ikArc Then
  Begin
    F := ArcDetect(UJoin(FsDir, P^.Name));
    If F <> AF_NONE Then InAdd('Format :', ArcFormatName(F)) Else InAdd('Format :', 'inconnu');
  End;
  InAdd('Modifi'#130' le :', ULongDate(P^.DT));
  S := '';
  If (P^.Attr And 1) <> 0 Then S := S + 'lecture seule ';
  If (P^.Attr And 2) <> 0 Then S := S + 'cach'#130' ';
  If (P^.Attr And 4) <> 0 Then S := S + 'syst'#138'me ';
  If (P^.Attr And $20) <> 0 Then S := S + 'archive ';
  If S = '' Then S := '(aucun)';
  InAdd('Attributs :', S);
  InIcon := P^.Kind;
  T := 0;
  If T = 0 Then ;
End;

Procedure DoInfo(Props : Boolean);
Var P : PItem; R : LongInt; L : Array[0..0] Of String; Back, BackNm : String;
Begin
  P := CurItem;
  If (View = vwArc) And ((Not Props) Or (P = Nil)) Then
  Begin
    ArcInfoRows(ArcFile);
    InfoDialog('Informations sur l''archive');
    Exit;
  End;
  If P = Nil Then Exit;
  If (Not Props) And (View = vwFs) And (P^.Kind = ikArc) Then
  Begin
    Back := FsDir; BackNm := P^.Name;
    JArc := UJoin(FsDir, P^.Name);
    R := RunJob('Ouverture de ' + P^.Name, jkOpen, 500);
    If R <> AE_OK Then ErrBox('Impossible d''ouvrir l''archive ' + JArc, R)
    Else
    Begin
      ArcInfoRows(JArc);
      ArcClose;
      If GoFs(Back, BackNm) Then ;
      InfoDialog('Informations sur l''archive');
    End;
    Exit;
  End;
  ItemRows(P);
  InfoDialog('Propri'#130't'#130's de ' + UCut(P^.Name, 30));
  If L[0] = '' Then ;
End;

{ ouvrir l'element courant }
Procedure OpenCur;
Var P : PItem; Path, D : String; R, F : LongInt;
Begin
  P := CurItem;
  If P = Nil Then Exit;
  Case View Of
    vwDrives : If GoFs(P^.Name + '\', '') Then ;
    vwFs :
      Begin
        Path := UJoin(FsDir, P^.Name);
        If P^.Kind = ikDir Then
        Begin
          If GoFs(Path, '') Then ;
        End
        Else If ArcDetect(Path) <> AF_NONE Then
        Begin
          If OpenArchive(Path, '', '') Then ;
        End
        Else OpenFile(Path);
      End;
  Else
    If P^.Kind = ikDir Then GoArcDir(ItemArcPath(P), '')
    Else
    Begin
      { fichier de l'archive : extrait dans C:\TEMP\ARCVIEW puis ouvert }
      D := 'C:\TEMP\ARCVIEW';
      If Not UMkDirs(D) Then
      Begin
        Dmy := Ask('Impossible de cr'#130'er le dossier ' + D, MB_OK Or MB_ERROR);
        Exit;
      End;
      For R := 0 To ArcCount - 1 Do ArcSel[R] := 0;
      If P^.Ent >= 0 Then ArcSel[P^.Ent] := 1;
      JDest := D; JFull := False; JOver := True; JStrip := ArcDir;
      R := RunJob('Extraction de ' + P^.Name, jkExtract, 300);
      If R <> AE_OK Then
      Begin
        ErrBox('Extraction de ' + P^.Name, R);
        Exit;
      End;
      Path := UJoin(D, P^.Name);
      If ArcDetect(Path) <> AF_NONE Then
      Begin
        If OpenArchive(Path, '', '') Then ;
      End
      Else OpenFile(Path);
    End;
  End;
  F := 0;
  If F = 0 Then ;
End;

Procedure DoOpenArc;
Var S : String;
Begin
  If View = vwArc Then S := UDirOf(ArcFile) Else If View = vwFs Then S := FsDir Else S := 'C:\';
  If Not FileDialog('Ouvrir une archive', '~Ouvrir', fmOpen, S) Then Exit;
  If UIsDir(S) Then
  Begin
    If GoFs(S, '') Then ;
  End
  Else If ArcDetect(S) <> AF_NONE Then
  Begin
    If OpenArchive(S, '', '') Then ;
  End
  Else Dmy := Ask(S + #10#10'Ce fichier n''est pas une archive reconnue.', MB_OK Or MB_WARNING);
End;

{ Nouvelle archive : son nom, puis les fichiers a y mettre }
Procedure DoNewArc;
Var Name, D, Pass : String; Fmt, Lvl, K, R : LongInt;
Begin
  If View = vwFs Then D := FsDir Else If View = vwArc Then D := UDirOf(ArcFile) Else D := 'C:\';
  Name := UJoin(D, 'NOUVELLE' + ArcFormatExt(DefFmt));
  Fmt := DefFmt;
  If Not ArcCanWrite(Fmt) Then Fmt := AF_ZIP;
  If Not FileDialog('Nouvelle archive', 'OK', fmSave, Name) Then Exit;
  If UExt(Name) = '' Then Name := Name + ArcFormatExt(Fmt);
  If UIsFile(Name) Then
  Begin
    Dmy := Ask('Le fichier existe d'#130'j'#133' : ' + Name, MB_OK Or MB_WARNING);
    Exit;
  End;
  D := UDirOf(Name);
  If Not FileDialog('Fichiers '#133' mettre dans ' + UBase(Name), '~Ajouter', fmMulti, D) Then Exit;
  If FdResN = 0 Then Exit;
  ArcAddCount := 0;
  For K := 0 To FdResN - 1 Do
  Begin
    ArcAddList[ArcAddCount] := FdRes[K];
    Inc(ArcAddCount);
  End;
  D := FdDir;
  If (Length(D) > 3) And (D[Length(D)] = '\') Then Delete(D, Length(D), 1);
  ArcAddBase := D; ArcAddPrefix := '';
  Lvl := DefLvl; Pass := '';
  If Not AddDialog(Name, Fmt, Lvl, ArcAddCount, Pass) Then Exit;
  ArcPassword := Pass;
  JArc := Name; JFmt := Fmt; JLvl := Lvl;
  R := RunJob('Compression', jkAdd, 0);
  If R <> AE_OK Then ErrBox('Compression dans ' + Name, R)
  Else If OpenArchive(Name, '', '') Then ;
End;

{ --- selection --- }

Procedure SelectOnly(R : LongInt);
Begin
  ClearSel;
  If (R >= 0) And (R < NIt) Then DI(R)^.Sel := True;
End;

Procedure SelRange(A, B : LongInt);
Var K, T : LongInt;
Begin
  ClearSel;
  If A > B Then
  Begin
    T := A; A := B; B := T;
  End;
  For K := UMax(0, A) To UMin(NIt - 1, B) Do DI(K)^.Sel := True;
End;

Procedure MoveCur(R : LongInt; Shift : Boolean);
Begin
  If NIt = 0 Then Exit;
  If R < 0 Then R := 0;
  If R >= NIt Then R := NIt - 1;
  Cur := R;
  If Shift Then SelRange(Anchor, Cur)
  Else
  Begin
    SelectOnly(Cur);
    Anchor := Cur;
  End;
  ShowCur;
  SyncMenu;
  Repaint;
End;

Procedure DoSelMask;
Var M : String; K : LongInt;
Begin
  If MkLast = '' Then MkLast := '*.*';
  M := MkLast;
  If Not MaskDialog(M) Then Exit;
  If M = '' Then Exit;
  MkLast := M;
  For K := 0 To NIt - 1 Do
    If UMaskOk(M, It(K)^.Name) Then It(K)^.Sel := True;
  SyncMenu;
  Repaint;
End;

Procedure SetSort(K : LongInt; Toggle : Boolean);
Var Nm : String; P : PItem;
Begin
  P := CurItem;
  If P <> Nil Then Nm := P^.Name Else Nm := '';
  If Toggle And (SortKey = K) Then SortDesc := 1 - SortDesc
  Else
  Begin
    SortKey := K; SortDesc := 0;
  End;
  SortItems;
  FocusName(Nm);
  SyncMenu;
  Repaint;
End;

Procedure Command(Id : LongInt);
Var P : PItem;
Begin
  Case Id Of
    cmOpenArc : DoOpenArc;
    cmNewArc : DoNewArc;
    cmOpenItem : OpenCur;
    cmProps : DoInfo(True);
    cmCloseArc : If View = vwArc Then GoUp;
    cmQuit : Dmy := WinPostMsg(Client, WM_CLOSE, 0, 0);
    cmSelAll :
      Begin
        For Id := 0 To NIt - 1 Do It(Id)^.Sel := True;
        SyncMenu; Repaint;
      End;
    cmDeselAll :
      Begin
        ClearSel;
        SyncMenu; Repaint;
      End;
    cmInvert :
      Begin
        For Id := 0 To NIt - 1 Do It(Id)^.Sel := Not It(Id)^.Sel;
        SyncMenu; Repaint;
      End;
    cmSelMask : DoSelMask;
    cmRefresh : Refresh;
    cmParent : GoUp;
    cmRoot :
      If View = vwArc Then GoArcDir('', '')
      Else If View = vwFs Then
      Begin
        If GoFs(Copy(FsDir, 1, 3), '') Then ;
      End;
    cmDrives :
      Begin
        If View = vwFs Then GoDrives(Copy(FsDir, 1, 2))
        Else If View = vwArc Then GoDrives(Copy(ArcFile, 1, 2))
        Else GoDrives('');
      End;
    cmSortName : SetSort(skName, False);
    cmSortSize : SetSort(skSize, False);
    cmSortDate : SetSort(skDate, False);
    cmSortType : SetSort(skType, False);
    cmToolbar, cmStatus :
      Begin
        If Id = cmToolbar Then ShowTool := Not ShowTool Else ShowStat := Not ShowStat;
        PlaceControls;
        ShowCur;
        IniSave;
        SyncMenu;
        Dmy := WinInvalidateRect(Client, 0, 1);
      End;
    cmAdd : DoAdd;
    cmExtract : DoExtract(False);
    cmExtractHere : DoExtract(True);
    cmTest : DoTest;
    cmCopyTo : DoCopyMove(False);
    cmMoveTo : DoCopyMove(True);
    cmDelete : DoDelete;
    cmInfo : DoInfo(False);
    cmAskRepl :
      Begin
        AskRepl := Not AskRepl;
        IniSave; SyncMenu;
      End;
    cmHelp : ShowHelp;
    cmFormats : FormatsDialog;
    cmKeys : ShowKeys;
    cmAbout : AboutDialog;
  Else
    If (Id > cmFmtBase) And (Id <= cmFmtBase + AF_LAST) Then
    Begin
      If ArcCanWrite(Id - cmFmtBase) Then DefFmt := Id - cmFmtBase;
      IniSave; SyncMenu;
    End
    Else If (Id >= cmLvlBase) And (Id <= cmLvlBase + AL_MAX) Then
    Begin
      DefLvl := Id - cmLvlBase;
      IniSave; SyncMenu;
    End;
  End;
  P := Nil;
  If P = Nil Then ;
End;

{ ==================================================================== }
{ Souris et clavier de la fenetre principale                            }
{ ==================================================================== }

Function TbAt(X, Y : LongInt) : LongInt;
Var K : LongInt;
Begin
  TbAt := -1;
  If (TbH = 0) Or (Y < 3) Or (Y > 46) Then Exit;
  For K := 0 To 6 Do If (X >= TbX1[K]) And (X <= TbX2[K]) Then TbAt := K;
End;

Function OnParent(X, Y : LongInt) : Boolean;
Begin
  OnParent := (X >= 4) And (X <= 27) And (Y >= AdY) And (Y <= AdY + 21);
End;

Procedure HeaderClick(X : LongInt);
Var I, XX : LongInt;
Begin
  XX := LX1 + 2;
  For I := 0 To ColN - 1 Do
  Begin
    If (X >= XX) And (X < XX + ColW[I]) Then
    Begin
      SetSort(ColKey[I], True);
      Exit;
    End;
    XX := XX + ColW[I];
  End;
End;

Procedure Mouse(Mp1, Mp2 : LongInt; Dbl, Btn2 : Boolean);
Var X, Y, R, K : LongInt;
Begin
  X := USLo(Mp1); Y := CH - 1 - USHi(Mp1);
  Geometry;
  If Btn2 = False Then
  Begin
    K := TbAt(X, Y);
    If (K >= 0) And Not Dbl Then
    Begin
      CalcEnables;
      If TbEnabled(K) Then
      Begin
        TbPress := K; TbHot := K;
        Dmy := WinSetCapture(HWND_DESKTOP, Client);
        Repaint;
      End;
      Exit;
    End;
    If OnParent(X, Y) And (View <> vwDrives) Then
    Begin
      ParPress := True;
      Dmy := WinSetCapture(HWND_DESKTOP, Client);
      Repaint;
      Exit;
    End;
  End;
  If (X < LX1) Or (X > SbX1 - 1) Or (Y < LY1) Or (Y > LY2) Then Exit;
  Dmy := WinSetFocus(HWND_DESKTOP, Client);
  If Y < RY1 Then
  Begin
    If Not (Dbl Or Btn2) Then HeaderClick(X);
    Exit;
  End;
  R := Top + (Y - RY1) Div RowH;
  If (R >= NIt) Or (R < 0) Then
  Begin
    If Not Btn2 Then
    Begin
      ClearSel;
      SyncMenu; Repaint;
    End
    Else
    Begin
      SyncMenu;
      Context(X, USHi(Mp1));
    End;
    Exit;
  End;
  If Btn2 Then
  Begin
    If Not DI(R)^.Sel Then SelectOnly(R);
    Cur := R; Anchor := R;
    SyncMenu;
    Repaint;
    Context(X, USHi(Mp1));
    Exit;
  End;
  If Dbl Then
  Begin
    Cur := R;
    SelectOnly(R);
    Repaint;
    OpenCur;
    Exit;
  End;
  If UKeyDown(VK_CTRLK) Or ((UHi16(Mp2) And KC_CTRL) <> 0) Then
  Begin
    DI(R)^.Sel := Not DI(R)^.Sel;
    Cur := R; Anchor := R;
  End
  Else If UKeyDown(VK_SHIFTK) Or ((UHi16(Mp2) And KC_SHIFT) <> 0) Then
  Begin
    Cur := R;
    SelRange(Anchor, R);
  End
  Else
  Begin
    Cur := R; Anchor := R;
    SelectOnly(R);
  End;
  SyncMenu;
  Repaint;
End;

Procedure MouseMove(Mp1 : LongInt);
Var X, Y, K : LongInt;
Begin
  If TbPress < 0 Then Exit;
  X := USLo(Mp1); Y := CH - 1 - USHi(Mp1);
  K := TbAt(X, Y);
  If K <> TbPress Then K := -1;
  If K <> TbHot Then
  Begin
    TbHot := K;
    Repaint;
  End;
End;

Procedure MouseUp(Mp1 : LongInt);
Var X, Y, K : LongInt; P : Boolean;
Begin
  If (TbPress < 0) And Not ParPress Then Exit;
  Dmy := WinSetCapture(HWND_DESKTOP, 0);
  X := USLo(Mp1); Y := CH - 1 - USHi(Mp1);
  K := -1;
  If (TbPress >= 0) And (TbAt(X, Y) = TbPress) Then K := TbPress;
  P := ParPress And OnParent(X, Y);
  TbPress := -1; TbHot := -1; ParPress := False;
  Repaint;
  If K >= 0 Then Command(TbCmd(K))
  Else If P Then GoUp;
End;

Procedure VScroll(Mp2 : LongInt);
Var Cmd, Pos : LongInt;
Begin
  Cmd := UHi16(Mp2); Pos := USLo(Mp2);
  Case Cmd Of
    SB_LINEUP : Top := Top - 1;
    SB_LINEDOWN : Top := Top + 1;
    SB_PAGEUP : Top := Top - VisRows;
    SB_PAGEDOWN : Top := Top + VisRows;
    SB_SLIDERTRACK, SB_SLIDERPOSITION : Top := Pos;
  Else
    Exit;
  End;
  ClampTop;
  Repaint;
End;

Function KeyChar(Mp1, Mp2 : LongInt) : Boolean;
Var Fl, Vk, Ch, K, J : LongInt; Sh : Boolean; C : Char;
Begin
  KeyChar := True;
  Fl := ULo16(Mp1); Ch := ULo16(Mp2); Vk := UHi16(Mp2);
  If (Fl And KC_KEYUP) <> 0 Then
  Begin
    KeyChar := False;
    Exit;
  End;
  Sh := (Fl And KC_SHIFT) <> 0;
  { champ d'adresse : Entree = aller, Echap = revenir a la liste }
  If (HAddr <> 0) And (WinQueryFocus(HWND_DESKTOP) = HAddr) Then
  Begin
    If (Fl And KC_VIRTUALKEY) <> 0 Then
      Case Vk Of
        VK_ENTER, VK_NEWLINE :
          Begin
            GoAddress(CtlText(HAddr));
            Dmy := WinSetFocus(HWND_DESKTOP, Client);
            Exit;
          End;
        VK_ESC, VK_TAB :
          Begin
            SetLocation;
            Dmy := WinSetFocus(HWND_DESKTOP, Client);
            Exit;
          End;
      End;
    KeyChar := False;
    Exit;
  End;
  { Alt+lettre : commandes (avant les menus) }
  If ((Fl And KC_ALT) <> 0) And ((Fl And KC_CHAR) <> 0) Then
  Begin
    C := UpCase(Chr(Ch And 255));
    If C = 'A' Then Command(cmAdd)
    Else If C = 'E' Then Command(cmExtract)
    Else If C = 'T' Then Command(cmTest)
    Else If C = 'I' Then Command(cmInfo)
    Else KeyChar := False;
    Exit;
  End;
  If (Fl And KC_VIRTUALKEY) <> 0 Then
  Begin
    Case Vk Of
      VK_ENTER, VK_NEWLINE :
        Begin
          If (Fl And KC_ALT) <> 0 Then DoInfo(True) Else OpenCur;
          Exit;
        End;
      VK_BACKSPACE : Begin GoUp; Exit; End;
      VK_DELETE : Begin Command(cmDelete); Exit; End;
      VK_F1 : Begin ShowHelp; Exit; End;
      VK_F3 : Begin Command(cmQuit); Exit; End;
      VK_F5 : Begin Command(cmCopyTo); Exit; End;
      VK_F6 : Begin Command(cmMoveTo); Exit; End;
      VK_TAB :
        Begin
          If HAddr <> 0 Then
          Begin
            Dmy := WinSetFocus(HWND_DESKTOP, HAddr);
            Dmy := WinSendMsg(HAddr, EM_SETSEL, 255 Shl 16, 0);
          End;
          Exit;
        End;
      VK_UP, VK_DOWN, VK_PAGEUP, VK_PAGEDOWN, VK_HOME, VK_END :
        If (Fl And KC_CTRL) <> 0 Then
        Begin
          { Ctrl+fleche : deplace le curseur sans changer la selection }
          Case Vk Of
            VK_UP : K := Cur - 1;
            VK_DOWN : K := Cur + 1;
            VK_PAGEUP : K := Cur - VisRows + 1;
            VK_PAGEDOWN : K := Cur + VisRows - 1;
            VK_HOME : K := 0;
          Else
            K := NIt - 1;
          End;
          If NIt > 0 Then
          Begin
            Cur := UMax(0, UMin(NIt - 1, K));
            ShowCur;
            Repaint;
          End;
          Exit;
        End;
    End;
    Case Vk Of
      VK_UP : Begin MoveCur(Cur - 1, Sh); Exit; End;
      VK_DOWN : Begin MoveCur(Cur + 1, Sh); Exit; End;
      VK_PAGEUP : Begin MoveCur(Cur - VisRows + 1, Sh); Exit; End;
      VK_PAGEDOWN : Begin MoveCur(Cur + VisRows - 1, Sh); Exit; End;
      VK_HOME : Begin MoveCur(0, Sh); Exit; End;
      VK_END : Begin MoveCur(NIt - 1, Sh); Exit; End;
      VK_SPACE :
        Begin
          If (Cur >= 0) And (Cur < NIt) Then DI(Cur)^.Sel := Not DI(Cur)^.Sel;
          SyncMenu; Repaint;
          Exit;
        End;
      VK_INSERT :
        Begin
          If (Cur >= 0) And (Cur < NIt) Then DI(Cur)^.Sel := Not DI(Cur)^.Sel;
          If Cur < NIt - 1 Then Inc(Cur);
          ShowCur;
          SyncMenu; Repaint;
          Exit;
        End;
      VK_F10 :
        If Sh Then
        Begin
          SyncMenu;
          Context(LX1 + 40, CH - (RY1 + (Cur - Top + 1) * RowH));
          Exit;
        End;
    End;
  End;
  If ((Fl And KC_CTRL) <> 0) And (Ch > 0) And (Ch < 256) Then
  Begin
    C := UpCase(Chr(Ch));
    If (Ch = 1) Or (C = 'A') Then Command(cmSelAll)
    Else If (Ch = 15) Or (C = 'O') Then Command(cmOpenArc)
    Else If (Ch = 18) Or (C = 'R') Then Command(cmRefresh)
    Else KeyChar := False;
    Exit;
  End;
  If ((Fl And KC_CHAR) <> 0) And (Ch > 32) And (Ch < 256) Then
  Begin
    If Ch = Ord('+') Then
    Begin
      DoSelMask;
      Exit;
    End;
    If Ch = Ord('*') Then
    Begin
      Command(cmInvert);
      Exit;
    End;
    If Ch = Ord('-') Then
    Begin
      Command(cmDeselAll);
      Exit;
    End;
    { premiere lettre : element suivant qui commence par elle }
    For K := 1 To NIt Do
    Begin
      J := (UMax(Cur, -1) + K) Mod NIt;
      If (DI(J)^.Name <> '') And (UpCase(DI(J)^.Name[1]) = UpCase(Chr(Ch))) Then
      Begin
        MoveCur(J, False);
        Exit;
      End;
    End;
    Exit;
  End;
  KeyChar := False;
End;

Function MainProc(H, Msg0, Mp1, Mp2 : LongInt) : LongInt;
Var Ps : LongInt;
Begin
  MainProc := 0;
  Case Msg0 Of
    WM_SIZE :
      Begin
        CW := ULo16(Mp2); CH := UHi16(Mp2);
        If (CW > 0) And (CH > 0) Then PlaceControls;
      End;
    WM_PAINT :
      Begin
        Ps := WinBeginPaint(H, 0, 0);
        RenderAll;
        BlitAll(Ps);
        Dmy := WinEndPaint(Ps);
      End;
    WM_COMMAND : Command(ULo16(Mp1));
    WM_VSCROLL :
      If Mp1 = 0 Then
      Begin
        { molette }
        If UHi16(Mp2) = SB_LINEUP Then Top := Top - 3 Else Top := Top + 3;
        ClampTop;
        Repaint;
      End
      Else VScroll(Mp2);
    WM_BUTTON1DOWN :
      Begin
        Mouse(Mp1, Mp2, False, False);
        MainProc := 1;
      End;
    WM_BUTTON1DBLCLK :
      Begin
        Mouse(Mp1, Mp2, True, False);
        MainProc := 1;
      End;
    WM_BUTTON2DOWN :
      Begin
        Mouse(Mp1, Mp2, False, True);
        MainProc := 1;
      End;
    WM_MOUSEMOVE :
      Begin
        MouseMove(Mp1);
        MainProc := WinDefWindowProc(H, Msg0, Mp1, Mp2);
      End;
    WM_BUTTON1UP :
      Begin
        MouseUp(Mp1);
        MainProc := WinDefWindowProc(H, Msg0, Mp1, Mp2);
      End;
    WM_CHAR :
      If KeyChar(Mp1, Mp2) Then MainProc := 1 Else MainProc := WinDefWindowProc(H, Msg0, Mp1, Mp2);
    WM_CLOSE :
      Begin
        IniSave;
        Dmy := WinPostMsg(H, WM_QUIT, 0, 0);
      End;
  Else
    MainProc := WinDefWindowProc(H, Msg0, Mp1, Mp2);
  End;
End;

{ ==================================================================== }
{ Modes sans fenetre principale : /HERE, /EXTRACT, /CHECK, /ADD         }
{ ==================================================================== }

Function OpenQuiet(Const A : String) : Boolean;
Var R : LongInt;
Begin
  OpenQuiet := False;
  If Not UIsFile(A) Then
  Begin
    Dmy := Ask('Fichier introuvable : ' + A, MB_OK Or MB_ERROR);
    Exit;
  End;
  JArc := A;
  R := RunJob('Ouverture de ' + UBase(A), jkOpen, 500);
  If R <> AE_OK Then
  Begin
    ErrBox('Impossible d''ouvrir l''archive ' + A, R);
    Exit;
  End;
  OpenQuiet := True;
End;

Procedure QuietExtract(Const A : String; Here : Boolean);
Var K, F : LongInt; Dest : String;
Begin
  If Not OpenQuiet(A) Then Exit;
  View := vwArc; ArcDir := '';
  ListArc('');
  For K := 0 To NIt - 1 Do It(K)^.Sel := True;
  Dmy := MarkArcSel(False);
  { Decompresser ici : dans le dossier de l'archive ; Decompresser... :
    boite Extraire, dossier propose au nom de l'archive }
  If Here Then Dest := UDirOf(A) Else Dest := ExtractTarget(A);
  If ExtractOpen(Dest, Not Here, True, '', F) Then ExtractDoneBox(Dest, F);
  ArcClose;
End;

Procedure QuietCheck(Const A : String);
Var K, R : LongInt;
Begin
  If Not OpenQuiet(A) Then Exit;
  For K := 0 To ArcCount - 1 Do ArcSel[K] := 0;
  R := RunJob('Test de ' + UBase(A), jkTest, 0);
  TestResultBox(A, R);
  ArcClose;
End;

{ lit un fichier liste (@liste : un chemin par ligne) puis le supprime }
Procedure ReadList(Const F : String);
Var H, Act, N, K : LongInt; S : String; C : Char; Buf : PUBytes; P : LongInt;
Begin
  H := 0; Act := 0;
  If DosOpen(UZ(F), LongInt(@H), LongInt(@Act), 0, 0, 1, $40, 0) <> 0 Then Exit;
  P := 0;
  If DosAllocMem(LongInt(@P), 1048576, $13) <> 0 Then
  Begin
    Dmy := DosClose(H);
    Exit;
  End;
  Buf := Pointer(P);
  N := 0;
  Dmy := DosRead(H, P, 1048000, LongInt(@N));
  Dmy := DosClose(H);
  S := '';
  For K := 0 To N Do
  Begin
    If K < N Then C := Chr(Buf^[K]) Else C := #10;
    If (C = #13) Or (C = #10) Then
    Begin
      S := UUnquote(S);
      If (S <> '') And (ArcAddCount < ArcMaxAdd) Then
      Begin
        ArcAddList[ArcAddCount] := S;
        Inc(ArcAddCount);
      End;
      S := '';
    End
    Else If Length(S) < 255 Then S := S + C;
  End;
  Dmy := DosDelete(UZ(F));
End;

Procedure QuietAdd;
Var Name, Pass, D : String; Fmt, Lvl, R : LongInt;
Begin
  If ArcAddCount = 0 Then
  Begin
    Dmy := Ask('Rien '#133' ajouter.', MB_OK Or MB_WARNING);
    Exit;
  End;
  D := UDirOf(ArcAddList[0]);
  ArcAddBase := D;
  If (Length(ArcAddBase) > 3) And (ArcAddBase[Length(ArcAddBase)] = '\') Then
    Delete(ArcAddBase, Length(ArcAddBase), 1);
  ArcAddPrefix := '';
  Fmt := DefFmt;
  If Not ArcCanWrite(Fmt) Then Fmt := AF_ZIP;
  Name := UJoin(D, UNoExt(UBase(ArcAddList[0]))) + ArcFormatExt(Fmt);
  Lvl := DefLvl; Pass := '';
  If Not AddDialog(Name, Fmt, Lvl, ArcAddCount, Pass) Then Exit;
  ArcPassword := Pass;
  JArc := Name; JFmt := Fmt; JLvl := Lvl;
  If UIsFile(Name) Then D := 'Archive mise '#133' jour : ' Else D := 'Archive cr'#130#130'e : ';
  R := RunJob('Compression', jkAdd, 0);
  If R <> AE_OK Then ErrBox('Compression dans ' + Name, R)
  Else Dmy := Ask(D + Name + ' (' + UNum(ArcAddCount) + ' '#130'l'#130'ment(s) ajout'#130'(s)).',
                  MB_OK Or MB_INFORMATION);
End;

{ ==================================================================== }
{ Programme principal de l'interface                                    }
{ ==================================================================== }

Procedure PmMain;
Var Fl, K, Sw, Sh, Fw, Fh, D0, Map, N : LongInt; Rc : Array[0..3] Of LongInt;
    S, U, Mode, Arg, Start : String; B : Array[0..299] Of Byte;
Begin
  { valeurs de depart }
  Frame := 0; Client := 0; MenuH := 0; CtxMenu := 0; HAddr := 0; HSb := 0;
  DLv := 0; DlgFr := 0; DlgCl := 0; DlgReg := False; DlgKind := 0;
  View := vwDrives; FsDir := 'C:\'; ArcDir := ''; NIt := 0; Cur := -1; Anchor := -1; Top := 0;
  TbPress := -1; TbHot := -1; ParPress := False; DragSb := False;
  ArcCount := 0; ArcFile := ''; ArcPassword := ''; ArcAddCount := 0; ArcAddBase := ''; ArcAddPrefix := '';
  FdDir := ''; MkLast := '';
  Fb := Nil;
  UiLog := False; QuitAfter := False;
  IniPath := 'C:\ARCHIVE.INI';
  IniLoad;
  DefFmt := IniInt('Format', AF_ZIP);
  If (DefFmt < 1) Or (DefFmt > AF_LAST) Then DefFmt := AF_ZIP;
  DefLvl := IniInt('Niveau', AL_NORMAL);
  If (DefLvl < AL_STORE) Or (DefLvl > AL_MAX) Then DefLvl := AL_NORMAL;
  AskRepl := IniInt('Remplacer', 1) <> 0;
  SortKey := IniInt('Tri', skName);
  If (SortKey < 0) Or (SortKey > skFree) Then SortKey := skName;
  SortDesc := IniInt('TriInverse', 0) And 1;
  ShowTool := IniInt('BarreOutils', 1) <> 0;
  ShowStat := IniInt('BarreEtat', 1) <> 0;
  { memoire des elements }
  ItBase := 0; OrdBase := 0; TmpBase := 0;
  If DosAllocMem(LongInt(@ItBase), MaxIt * SizeOf(TItem), $13) <> 0 Then Halt(8);
  If DosAllocMem(LongInt(@OrdBase), MaxIt * 4, $13) <> 0 Then Halt(8);
  If DosAllocMem(LongInt(@TmpBase), MaxIt * 4, $13) <> 0 Then Halt(8);
  { ligne de commande }
  Mode := ''; Arg := '';
  For K := 1 To ParamCount Do
  Begin
    S := ParamStr(K);
    U := UUp(S);
    If U = '/UILOG' Then UiLog := True
    Else If (U = '/ADD') Or (U = '/EXTRACT') Or (U = '/HERE') Or (U = '/CHECK') Then Mode := U
    Else If (S <> '') Then
    Begin
      If (Mode = '/ADD') And (S[1] = '@') Then ReadList(UUnquote(Copy(S, 2, 255)))
      Else If Mode = '/ADD' Then
      Begin
        If ArcAddCount < ArcMaxAdd Then
        Begin
          ArcAddList[ArcAddCount] := UFull(S, 'C:\');
          Inc(ArcAddCount);
        End;
      End
      Else If Arg = '' Then Arg := UUnquote(S);
    End;
  End;
  Hab := WinInitialize(0);
  Hmq := WinCreateMsgQueue(Hab, 64);
  InitImage;
  Log('ARCHIVE ' + Mode + ' ' + Arg);
  If Mode <> '' Then
  Begin
    QuitAfter := True;
    If Arg <> '' Then Arg := UFull(Arg, 'C:\');
    If Mode = '/ADD' Then QuietAdd
    Else If Mode = '/CHECK' Then QuietCheck(Arg)
    Else QuietExtract(Arg, Mode = '/HERE');
    Log('FIN');
    Halt(0);
  End;
  Dmy := WinRegisterClass(Hab, UZ('ArchiveMain'), LongInt(@MainProc), 0, 0);
  Fl := FCF_TITLEBAR Or FCF_SYSMENU Or FCF_SIZEBORDER Or FCF_MINBUTTON Or FCF_MAXBUTTON Or FCF_TASKLIST;
  Frame := WinCreateStdWindow(HWND_DESKTOP, 0, LongInt(@Fl), UZ('ArchiveMain'), UZ2(AppTitle), 0, 0, 0,
                              LongInt(@Client));
  If Frame = 0 Then Halt(1);
  BuildMenu;
  Sw := WinQuerySysValue(HWND_DESKTOP, SV_CXSCREEN); Sh := WinQuerySysValue(HWND_DESKTOP, SV_CYSCREEN);
  Fw := UMin(Sw, 640); Fh := UMin(Sh - 24, 450);
  If Sw >= 1000 Then
  Begin
    Fw := 760; Fh := 540;
  End;
  Rc[0] := 0; Rc[1] := 0; Rc[2] := Fw; Rc[3] := Fh;
  CW := Fw - 8; CH := Fh - 50;
  { controles : champ d'adresse et barre de defilement }
  HAddr := WinCreateWindow(Client, WC_ENTRYFIELD, UZ(''), WS_VISIBLE Or WS_TABSTOP Or ES_AUTOSCROLL Or ES_MARGIN,
                           32, 0, 100, 20, Client, HWND_TOP, 900, 0, 0);
  Dmy := WinSendMsg(HAddr, EM_SETTEXTLIMIT, 255, 0);
  HSb := WinCreateWindow(Client, WC_SCROLLBAR, 0, WS_VISIBLE Or SBS_VERT, 0, 0, SbW, 100, Client, HWND_TOP, 901, 0, 0);
  Dmy := WinSetWindowPos(Frame, HWND_TOP, UMax(0, (Sw - Fw) Div 2), UMax(0, (Sh - Fh) Div 2), Fw, Fh,
                         SWP_SIZE Or SWP_MOVE Or SWP_ZORDER Or SWP_SHOW Or SWP_ACTIVATE);
  Dmy := WinQueryWindowRect(Client, LongInt(@Rc));
  CW := Rc[2]; CH := Rc[3];
  PlaceControls;
  { point de depart : parametre, sinon le dossier courant }
  Start := '';
  If Arg <> '' Then Start := UFull(Arg, 'C:\')
  Else
  Begin
    D0 := 0; Map := 0;
    Dmy := DosQueryCurrentDisk(LongInt(@D0), LongInt(@Map));
    N := 256;
    FillChar(B, SizeOf(B), 0);
    If (D0 >= 1) And (D0 <= 26) And (DosQueryCurrentDir(0, LongInt(@B), LongInt(@N)) = 0) Then
      Start := Chr(64 + D0) + ':\' + UGetZ(LongInt(@B))
    Else Start := 'C:\';
  End;
  If UIsDir(Start) Then
  Begin
    If Not GoFs(Start, '') Then GoDrives('');
  End
  Else If UIsFile(Start) And (ArcDetect(Start) <> AF_NONE) Then
  Begin
    If Not OpenArchive(Start, '', '') Then
      If Not GoFs(UDirOf(Start), UBase(Start)) Then GoDrives('');
  End
  Else If UIsFile(Start) Then
  Begin
    If Not GoFs(UDirOf(Start), UBase(Start)) Then GoDrives('');
  End
  Else GoAddress(Start);
  Dmy := WinSetActiveWindow(HWND_DESKTOP, Frame);
  Dmy := WinSetFocus(HWND_DESKTOP, Client);
  While WinGetMsg(Hab, LongInt(@Qmsg), 0, 0, 0) <> 0 Do Dmy := WinDispatchMsg(Hab, LongInt(@Qmsg));
  Dmy := WinDestroyWindow(Frame);
End;

{$ELSE}

Procedure PmMain;
Begin
  WriteLn('ARCHIVE : interface PM seulement dans OS2-Zero (options : /L /X /T /A /D /TEST)');
End;

{$ENDIF}

{ ===== INTERFACE : FIN ===== }

Begin
  If CliMain Then Halt(CliExit);
  PmMain;
End.
