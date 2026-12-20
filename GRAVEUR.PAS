{ @author: Sylvain Maltais (support@gladir.com)
  @created: 2026
  @website(https://www.gladir.com/os2-0)
  @abstract(Target: OS2PC -COS2)
  @description: GRAVEUR - Graveur CD/DVD d'OS2-Zero : compilation de
                disques de donnees (ISO 9660 niveau 1 et noms longs
                Joliet, CD amorcable El Torito), CD audio a partir de
                fichiers .WAV, creation et gravure d'images ISO, copie de
                disque, effacement des disques reinscriptibles et
                informations sur le graveur (dossier Multimedia).
}

{ Graveur CD/DVD pour OS2-Zero
  ============================

  Syntaxe : GRAVEUR [projet.GRV | image.ISO] [/?]

    projet.GRV  projet a ouvrir (fichier texte ecrit par le programme)
    image.ISO   image a graver (la boite Graver s'ouvre)

  Fenetre (allure d'OS/2 Warp 3 : menus Fichier, Projet, Graveur,
  Options et Aide, mnemoniques, boites grises)
  -------------------------------------------------------------------
  - En haut : le type du projet (disque de donnees ou CD audio) et le
    nom du volume.
  - Au centre : l'arbre du projet (dossiers repliables, icones, taille
    et date de chaque element ; pistes numerotees avec leur duree pour
    un CD audio) et, a droite, les boutons Ajouter des fichiers, Ajouter
    un dossier, Nouveau dossier, Renommer, Retirer, Monter et Descendre.
  - En bas : le support vise (CD 650 Mo / 74 min, CD 700 Mo / 80 min,
    DVD 4,7 Go, DVD double couche 8,5 Go, ou le disque insere dans le
    graveur), la jauge de remplissage (verte, rouge au-dela de la
    capacite, graduee) et les boutons Graver, Creer l'image et Aide.

  Projets
  -------
  - Disque de donnees : image ISO 9660 niveau 1 (noms 8.3 en
    majuscules, calcules et rendus uniques : LONGNO~1.TXT), avec un
    second arbre Joliet (noms longs en UCS-2 de 64 caracteres, lus par
    OS/2, Windows et Linux). Rock Ridge (attributs Unix) n'est pas
    ecrit. Les dates des fichiers sont gardees. Option : CD amorcable El
    Torito (catalogue BOOT.CAT et image d'amorce a la racine ; sans
    emulation - comme le CD d'OS2-Zero, image chargee en 0000:7C00 - ou
    disquette 1,2 / 1,44 / 2,88 Mo).
  - CD audio : pistes .WAV. Le format du CD (PCM 44,1 kHz, 16 bits,
    stereo) est copie tel quel ; les autres WAV PCM (8 ou 16 bits, mono
    ou stereo, 8 a 96 kHz) sont convertis a la volee (interpolation
    lineaire) ; les WAV compresses (ADPCM, MP3...) sont refuses. Chaque
    piste dure au moins 4 secondes (completee de silence).
  - Le projet s'enregistre dans un fichier texte .GRV (une ligne par
    element : D dossier, F fichier, A piste ; options du disque).

  Actions (menu Graveur)
  ----------------------
  - Graver le projet : l'image est fabriquee en flux et envoyee au
    graveur sans fichier temporaire (un DVD de plus de 2 Go ne peut pas
    passer par un fichier : les fichiers d'OS2-Zero sont limites a 2 Go).
  - Creer une image ISO (projet de donnees) ou BIN/CUE (CD audio).
  - Graver une image ISO existante.
  - Copier un disque : lecture d'un CD/DVD de donnees vers une image
    .ISO (identique, secteur par secteur), puis gravure facultative de
    cette image (sur le meme graveur : le programme demande le disque
    vierge) ; avec deux lecteurs, copie directe sans fichier.
  - Effacer un disque reinscriptible (CD-RW, DVD-RW) : rapide ou
    complet.
  - Informations sur le disque et le graveur : INQUIRY, profils (GET
    CONFIGURATION), etat du disque (READ DISC INFORMATION), pistes (READ
    TOC, READ TRACK INFORMATION), capacite (READ CAPACITY), vitesses
    (page 2Ah de MODE SENSE).
  - Options : simulation (ecriture sans laser, bit Test Write : CD-R/RW
    et DVD-R/RW seulement), verification apres gravure (relecture et
    comparaison avec l'image refabriquee), finaliser le disque (sinon il
    reste ouvert : multisession), ejection a la fin, vitesse, methode.

  Ecriture : commandes MMC par paquets ATAPI
  -----------------------------------------
  Le noyau passe les paquets de 12 octets aux lecteurs ATAPI (IDE en
  mode PIO, ou SATA AHCI) : KrnDiskCtl 23 (liste des lecteurs) et 24
  (commande, donnees de 64 Ko au plus, "sense" rendu). Sans ces
  fonctions (noyau plus ancien), le programme le dit : la creation des
  images reste possible.
    - Preparation : TEST UNIT READY, GET CONFIGURATION (profil courant),
      READ DISC INFORMATION (vierge ?), READ TRACK INFORMATION (adresse
      ecrivable, blocs libres), SET CD SPEED.
    - CD-R/RW : page 05h (Write Parameters) par MODE SENSE(10) puis
      MODE SELECT(10) : piste par piste (TAO, type 1, mode 4, blocs de
      2048 octets ; audio : mode 0, blocs de 2352 octets, pause de 2 s)
      ou disque entier (SAO, type 2, avec SEND CUE SHEET et ecriture a
      partir de l'adresse -150) ; WRITE(10) de 32 secteurs ; SYNCHRONIZE
      CACHE ; CLOSE TRACK puis CLOSE SESSION (TAO). Multisession : bits
      11b de la page 05h quand le disque n'est pas finalise. BUFE
      (protection contre la rupture du flux) si le graveur l'accepte.
    - DVD-R/-RW sequentiel : incremental (type 0, mode 5) ou DAO (type
      2 et RESERVE TRACK) ; DVD+R : ecriture sequentielle, CLOSE TRACK
      puis fermeture de la session ou finalisation (fonction 5) ;
      DVD+RW, DVD-RW en ecrasement, DVD-RAM : ecriture directe (FORMAT
      UNIT d'un DVD+RW neuf).
    - Effacement : BLANK (01h rapide, 00h complet) avec IMMED, puis
      attente par TEST UNIT READY (progression lue dans le sense).
    - Les erreurs du graveur (cle, ASC, ASCQ) sont traduites en francais
      dans le journal et dans le message final.
  Limites : ecrit d'apres les specifications MMC publiques, sans
  graveur reel pour l'essayer (QEMU n'emule pas de graveur : ses lecteurs
  refusent WRITE et MODE SELECT, ce que le programme rapporte
  proprement). Pas de Blu-ray, pas d'ajout de session a un disque deja
  ecrit (le disque doit etre vierge, ou reinscriptible a acces direct),
  pas de CD-TEXT ni de copie de CD audio.

  Fonctionnement : le bureau ne fige pas
  --------------------------------------
  Les longs travaux (image de plusieurs Go, gravure, copie, effacement,
  verification) se font dans un fil d'execution (DosCreateThread) qui
  cede le processeur (DosSleep) entre deux commandes ; la fenetre de
  progression lit son etat a la minuterie : etapes cochees, barre de
  progression, tampon du graveur (READ BUFFER CAPACITY), quantite
  ecrite, debit (Mo/s et vitesse "x"), temps ecoule et restant, journal.
  Annuler arrete le travail apres la commande en cours.
}

Program Graveur;

{$R-,S-,I-}

Type
  TBA = Array[0..65535] Of Byte;
  PBytes = ^TBA;
  PLong = ^LongInt;

Const
  AppName = 'Graveur CD/DVD';
  AppVer  = '1.0';
  NMax    = 2000;          { elements d'un projet }
  NK_DIR  = 0;             { dossier }
  NK_FILE = 1;             { fichier }
  NK_CAT  = 2;             { catalogue d'amorce El Torito (BOOT.CAT) }
  NK_WAV  = 3;             { piste audio (.WAV) }
  PT_DATA = 0; PT_AUDIO = 1;
  SecSz   = 2048;
  AuSz    = 2352;
  ChunkS  = 32;            { secteurs de donnees par WRITE(10) }
  ChunkA  = 27;            { secteurs audio par WRITE(10) (63504 octets) }
  MaxDrv  = 8;
  LogMax  = 400;
  { supports de la jauge }
  NMedia = 5;
  MediaName : Array[0..NMedia - 1] Of String[24] = ('CD 650 Mo (74 min)', 'CD 700 Mo (80 min)',
    'DVD 4,7 Go', 'DVD double couche 8,5 Go', 'Disque dans le graveur');
  MediaSec : Array[0..NMedia - 1] Of LongInt = (333000, 360000, 2295104, 4171712, 0);
  { vitesses proposees (en "x") }
  NSpdCD = 10;
  SpdCD : Array[0..NSpdCD - 1] Of LongInt = (1, 2, 4, 8, 10, 16, 24, 32, 40, 48);
  NSpdDVD = 7;
  SpdDVD : Array[0..NSpdDVD - 1] Of LongInt = (1, 2, 4, 6, 8, 12, 16);
  { codes d'erreur internes }
  E_OK = 0; E_STOP = 1; E_FAIL = 2;
  { page 850 -> ASCII sans accent (noms ISO 9660) : caracteres 128 a 255 }
  Cp850Asc : String[128] =
    'CUEAAAACEEEIIIAAE__OOOUUYOU_____AIOUNNAO___11________AAA______________AA__________EEE_III_____I_O_OOOO___UUUYY_____3_______132__';
  { page 850 -> Unicode (noms Joliet) : caracteres 128 a 255 }
  Cp850Uni : Array[0..127] Of Word = (
    $00C7, $00FC, $00E9, $00E2, $00E4, $00E0, $00E5, $00E7, $00EA, $00EB, $00E8, $00EF, $00EE, $00EC, $00C4, $00C5,
    $00C9, $00E6, $00C6, $00F4, $00F6, $00F2, $00FB, $00F9, $00FF, $00D6, $00DC, $00F8, $00A3, $00D8, $00D7, $0192,
    $00E1, $00ED, $00F3, $00FA, $00F1, $00D1, $00AA, $00BA, $00BF, $00AE, $00AC, $00BD, $00BC, $00A1, $00AB, $00BB,
    $2591, $2592, $2593, $2502, $2524, $00C1, $00C2, $00C0, $00A9, $2563, $2551, $2557, $255D, $00A2, $00A5, $2510,
    $2514, $2534, $252C, $251C, $2500, $253C, $00E3, $00C3, $255A, $2554, $2569, $2566, $2560, $2550, $256C, $00A4,
    $00F0, $00D0, $00CA, $00CB, $00C8, $0131, $00CD, $00CE, $00CF, $2518, $250C, $2588, $2584, $00A6, $00CC, $2580,
    $00D3, $00DF, $00D4, $00D2, $00F5, $00D5, $00B5, $00FE, $00DE, $00DA, $00DB, $00D9, $00FD, $00DD, $00AF, $00B4,
    $00AD, $00B1, $2017, $00BE, $00B6, $00A7, $00F7, $00B8, $00B0, $00A8, $00B7, $00B9, $00B3, $00B2, $25A0, $00A0);

Type
  TNode = Record
    Par   : LongInt;       { parent (-1 : racine) }
    Kind  : LongInt;       { NK_* }
    Open  : Boolean;       { dossier deplie dans l'arbre }
    Name  : String[64];    { nom long (page 850) ; piste : titre }
    Src   : String[160];   { fichier source ('' : dossier cree) }
    Size  : LongInt;       { octets }
    FDate : LongInt;       { date DOS (poids fort) et heure DOS (poids faible) }
    IsoN  : String[12];    { nom ISO 9660 niveau 1 }
    Lba, Secs : LongInt;   { extent du fichier, ou du dossier ISO }
    JLba, JSecs : LongInt; { extent du dossier Joliet }
    PtI, PtJ : LongInt;    { numero du dossier dans les tables des chemins }
    Level : LongInt;       { profondeur (racine : 1) }
    { piste audio : format du WAV }
    WFmt, WCh, WRate, WBits, WOff, WLen : LongInt;
    ASecs : LongInt;       { secteurs de 2352 octets de la piste }
  End;

  TDrive = Record
    Bus, Port, Slave, Sys : LongInt;
    Vendor : String[8];
    Model  : String[16];
    Rev    : String[4];
    Writer : Boolean;        { au moins un profil inscriptible }
    Profs  : String[120];    { profils pris en charge }
    WrProfs : String[120];   { profils inscriptibles }
  End;

Function KDisk(Op, P1, P2 : LongInt) : LongInt; External 'DOSCALLS' Name 'KrnDiskCtl';
Function DosSleep(Ms : LongInt) : LongInt; External 'DOSCALLS';
Function DosQuerySysInfo(I0, I1, PBuf, Cb : LongInt) : LongInt; External 'DOSCALLS';
Function DosCreateThread(PTid, PFn, Param, Flags, CbStack : LongInt) : LongInt; External 'DOSCALLS';
Function DosScanEnv(PName, PPValue : LongInt) : LongInt; External 'DOSCALLS';
Function DosFindFirst(PSpec, PHDir, Attr, PBuf, CbBuf, PCount, Level : LongInt) : LongInt; External 'DOSCALLS';
Function DosFindNext(HDir, PBuf, CbBuf, PCount : LongInt) : LongInt; External 'DOSCALLS';
Function DosFindClose(HDir : LongInt) : LongInt; External 'DOSCALLS';
Function DosQueryCurrentDisk(PDisk, PMap : LongInt) : LongInt; External 'DOSCALLS';
Function DosGetDateTime(P : LongInt) : LongInt; External 'DOSCALLS';

Var
  { projet }
  Nodes   : Array[0..NMax - 1] Of TNode;
  NNode   : LongInt;
  PrjType : LongInt;
  VolName : String[32];
  Publisher, Preparer : String[64];
  OJoliet : Boolean;
  OBoot   : Boolean;
  BootSrc : String[160];
  BootEmu : LongInt;       { 0 sans emulation, 1 disquette 1,2 Mo, 2 1,44 Mo, 3 2,88 Mo }
  BootLoad : LongInt;      { secteurs de 512 octets charges (0 : tout le fichier) }
  PrjFile : String;
  Dirty   : Boolean;
  MediaSel : LongInt;
  InsSecs : LongInt;       { capacite du disque insere (0 : inconnue) }
  { options de gravure }
  ODrive, OSpeed, OMode : LongInt;   { OSpeed : "x" (0 : maximale) ; OMode : 0 auto, 1 DAO/SAO, 2 TAO }
  OSim, OVerify, OFinal, OEject : Boolean;
  { lecteurs }
  Drv     : Array[0..MaxDrv - 1] Of TDrive;
  NDrv    : LongInt;
  MmcOk   : Boolean;          { le noyau passe les commandes ATAPI }
  HdBootF : Boolean;          { systeme demarre du disque dur }
  { commande MMC (un seul fil a la fois) }
  Cdb     : Array[0..15] Of Byte;
  CmdBlk  : Array[0..7] Of LongInt;
  SenseB  : Array[0..31] Of Byte;
  LastRc, LastKey, LastAsc, LastAscq, LastDone : LongInt;
  MBuf    : Array[0..65535] Of Byte;   { tampon des commandes du fil de la fenetre }
  { journal }
  LogL    : Array[0..LogMax - 1] Of String[100];
  LogN    : LongInt;

{ ==================================================================== }
{ Utilitaires                                                          }
{ ==================================================================== }

Function IStr(V : LongInt) : String;
Var S : String;
Begin
  Str(V, S);
  IStr := S;
End;

Function I2(V : LongInt) : String;
Begin
  If V < 10 Then I2 := '0' + IStr(V) Else I2 := IStr(V);
End;

Function Hex2(V : LongInt) : String;
Const Hx : String[16] = '0123456789ABCDEF';
Begin
  Hex2 := Hx[((V Shr 4) And 15) + 1] + Hx[(V And 15) + 1];
End;

Function Hex4(V : LongInt) : String;
Begin
  Hex4 := Hex2(V Shr 8) + Hex2(V);
End;

Function MinL(A, B : LongInt) : LongInt;
Begin
  If A < B Then MinL := A Else MinL := B;
End;

Function MaxL(A, B : LongInt) : LongInt;
Begin
  If A > B Then MaxL := A Else MaxL := B;
End;

Function Trim(S : String) : String;
Begin
  While (Length(S) > 0) And ((S[Length(S)] = ' ') Or (S[Length(S)] = #0)) Do Delete(S, Length(S), 1);
  While (Length(S) > 0) And (S[1] = ' ') Do Delete(S, 1, 1);
  Trim := S;
End;

Function UpStr(S : String) : String;
Var I : LongInt;
Begin
  For I := 1 To Length(S) Do S[I] := UpCase(S[I]);
  UpStr := S;
End;

{ Majuscule d'un nom (accents de la page 850 compris), pour comparer }
Function UpName(S : String) : String;
Var I, C : LongInt;
Begin
  For I := 1 To Length(S) Do
  Begin
    C := Ord(S[I]);
    If (C >= 97) And (C <= 122) Then S[I] := Chr(C - 32)
    Else If C >= 128 Then S[I] := Cp850Asc[C - 127];
  End;
  UpName := S;
End;

Function RdL(A : LongInt) : LongInt;
Var P : PLong;
Begin
  P := Pointer(A);
  RdL := P^;
End;

Function MsCount : LongInt;
Var T : LongInt;
Begin
  T := 0;
  DosQuerySysInfo(14, 14, LongInt(@T), 4);
  MsCount := T;
End;

{ Taille en octets, Ko, Mo ou Go, a partir d'un nombre de secteurs de
  2048 octets }
Function SecText(Secs : LongInt) : String;
Var K : LongInt; R : Double;
Begin
  If Secs < 512 Then SecText := IStr(Secs * 2) + ' Ko'
  Else If Secs < 512 * 1024 Then
  Begin
    K := Secs * 10 Div 512;          { dixiemes de Mo }
    SecText := IStr(K Div 10) + ',' + IStr(K Mod 10) + ' Mo';
  End
  Else
  Begin
    R := Secs;
    K := Trunc(R * 100 / 524288.0);   { centiemes de Go }
    SecText := IStr(K Div 100) + ',' + I2(K Mod 100) + ' Go';
  End;
End;

{ Taille d'un fichier (octets) }
Function SizeText(B : LongInt) : String;
Var K : LongInt;
Begin
  If B < 1024 Then SizeText := IStr(B) + ' o'
  Else If B < 1048576 Then
  Begin
    K := B Div 1024;
    If K >= 1000 Then SizeText := IStr(K Div 1000) + ' ' + Copy(IStr(1000 + K Mod 1000), 2, 3) + ' Ko'
    Else SizeText := IStr(K) + ' Ko';
  End
  Else
  Begin
    K := B Div 104858;               { dixiemes de Mo }
    SizeText := IStr(K Div 10) + ',' + IStr(K Mod 10) + ' Mo';
  End;
End;

{ Duree mm:ss d'un nombre de secteurs audio (75 par seconde) }
Function MsfText(Secs : LongInt) : String;
Var S : LongInt;
Begin
  S := Secs Div 75;
  MsfText := IStr(S Div 60) + ':' + I2(S Mod 60);
End;

Function TimeText(Ms : LongInt) : String;
Var S : LongInt;
Begin
  If Ms < 0 Then Ms := 0;
  S := Ms Div 1000;
  If S >= 3600 Then TimeText := IStr(S Div 3600) + ':' + I2((S Div 60) Mod 60) + ':' + I2(S Mod 60)
  Else TimeText := I2(S Div 60) + ':' + I2(S Mod 60);
End;

Function DosDateText(D : LongInt) : String;
Var Dt : LongInt;
Begin
  Dt := (D Shr 16) And $FFFF;
  If Dt = 0 Then
  Begin
    DosDateText := '';
    Exit;
  End;
  DosDateText := I2(Dt And 31) + '/' + I2((Dt Shr 5) And 15) + '/' + IStr(1980 + (Dt Shr 9)) + ' ' +
                 I2((D Shr 11) And 31) + ':' + I2((D Shr 5) And 63);
End;

{ Date et heure actuelles en date DOS (poids fort) et heure DOS }
Function NowDos : LongInt;
Var Dt : Array[0..11] Of Byte; Y : LongInt;
Begin
  FillChar(Dt, SizeOf(Dt), 0);
  DosGetDateTime(LongInt(@Dt));
  Y := Dt[6] Or (Dt[7] Shl 8);
  If Y < 1980 Then Y := 2026;
  If Dt[5] = 0 Then Dt[5] := 1;
  If Dt[4] = 0 Then Dt[4] := 1;
  NowDos := (((Y - 1980) Shl 9) Or (Dt[5] Shl 5) Or Dt[4]) Shl 16 Or
            ((Dt[0] Shl 11) Or (Dt[1] Shl 5) Or (Dt[2] Div 2));
End;

Function BaseName(S : String) : String;
Var I : LongInt;
Begin
  I := Length(S);
  While (I > 0) And (S[I] <> '\') And (S[I] <> ':') Do Dec(I);
  BaseName := Copy(S, I + 1, 255);
End;

Function DirName(S : String) : String;
Var I : LongInt;
Begin
  I := Length(S);
  While (I > 0) And (S[I] <> '\') Do Dec(I);
  DirName := Copy(S, 1, I);
End;

Function ExtOf(S : String) : String;
Var I : LongInt;
Begin
  S := BaseName(S);
  I := Length(S);
  While (I > 0) And (S[I] <> '.') Do Dec(I);
  If I = 0 Then ExtOf := '' Else ExtOf := UpStr(Copy(S, I + 1, 255));
End;

{ Taille d'un fichier (-1 : introuvable) }
Function FileLen(Const N : String) : LongInt;
Var F : File; R : LongInt;
Begin
  FileLen := -1;
  FileMode := 0;
  Assign(F, N);
  Reset(F, 1);
  FileMode := 2;
  If IOResult <> 0 Then Exit;
  FileLen := FileSize(F);
  Close(F);
  R := IOResult;
End;

{ Journal (le fil de travail ajoute, la fenetre lit) }
Procedure LogAdd(S : String);
Begin
  If Length(S) > 100 Then S := Copy(S, 1, 100);
  LogL[LogN Mod LogMax] := S;
  Inc(LogN);
End;

{ ==================================================================== }
{ Commandes MMC (paquets ATAPI passes par le noyau)                    }
{ ==================================================================== }

Function KeyText(K : LongInt) : String;
Begin
  Case K Of
    0 : KeyText := 'aucune erreur';
    1 : KeyText := 'erreur corrig'#130'e';
    2 : KeyText := 'lecteur pas pr'#136't';
    3 : KeyText := 'erreur du support';
    4 : KeyText := 'erreur mat'#130'rielle';
    5 : KeyText := 'requ'#136'te invalide';
    6 : KeyText := 'attention de l''unit'#130;
    7 : KeyText := 'support prot'#130'g'#130' en '#130'criture';
    8 : KeyText := 'support vierge';
    11 : KeyText := 'commande abandonn'#130'e';
  Else
    KeyText := 'cl'#130' ' + Hex2(K) + 'h';
  End;
End;

{ ASC/ASCQ des graveurs (MMC), en francais }
Function AscText(A, Q : LongInt) : String;
Var S : String;
Begin
  S := '';
  Case A Of
    $00 : If Q = $00 Then S := 'pas d''information suppl'#130'mentaire'
          Else If Q = $16 Then S := 'op'#130'ration en cours';
    $02 : S := 'pas de positionnement termin'#130;
    $03 : S := 'd'#130'faut d'''#130'criture';
    $04 : Case Q Of
            $00 : S := 'cause inconnue';
            $01 : S := 'le lecteur se pr'#130'pare (le disque tourne)';
            $02 : S := 'commande d''initialisation n'#130'cessaire';
            $03 : S := 'intervention manuelle n'#130'cessaire';
            $04 : S := 'formatage en cours';
            $07 : S := 'op'#130'ration en cours';
            $08 : S := #130'criture longue en cours (tampon plein)';
          Else S := 'lecteur pas pr'#136't';
          End;
    $05 : S := 'le lecteur ne r'#130'pond pas';
    $06 : S := 'pas de r'#130'f'#130'rence trouv'#130'e';
    $08 : S := 'erreur de communication';
    $09 : Case Q Of
            $00 : S := 'erreur de suivi de piste';
            $01 : S := 'erreur d''asservissement de piste';
            $02 : S := 'erreur de mise au point';
            $03 : S := 'erreur de rotation';
          Else S := 'erreur d''asservissement';
          End;
    $0C : Case Q Of
            $00 : S := 'erreur d'''#130'criture';
            $07 : S := #130'criture : r'#130'cup'#130'ration impossible';
            $09 : S := 'rupture du flux de donn'#130'es (tampon vide)';
            $0A : S := 'erreur d'''#130'criture : bloc incomplet';
          Else S := 'erreur d'''#130'criture';
          End;
    $11 : Case Q Of
            $05 : S := 'erreur de lecture : correction impossible (L-EC)';
            $06 : S := 'erreur de lecture : correction impossible (CIRC)';
          Else S := 'erreur de lecture irr'#130'cup'#130'rable';
          End;
    $15 : S := 'erreur de positionnement de la t'#136'te';
    $17 : S := 'donn'#130'es lues avec reprises';
    $18 : S := 'donn'#130'es corrig'#130'es';
    $1A : S := 'longueur de la liste de param'#138'tres incorrecte';
    $20 : S := 'commande non prise en charge par ce lecteur';
    $21 : If Q = $02 Then S := 'adresse d'''#130'criture invalide'
          Else S := 'adresse de bloc hors du disque';
    $24 : S := 'champ invalide dans la commande';
    $25 : S := 'unit'#130' logique non prise en charge';
    $26 : If Q = $01 Then S := 'param'#138'tre non pris en charge'
          Else If Q = $02 Then S := 'valeur de param'#138'tre invalide'
          Else S := 'champ invalide dans la liste de param'#138'tres';
    $27 : S := 'support prot'#130'g'#130' en '#130'criture';
    $28 : S := 'le disque a chang'#130' (tiroir ouvert ou ferm'#130')';
    $29 : S := 'remise '#133' z'#130'ro du lecteur';
    $2A : S := 'les param'#138'tres ont chang'#130;
    $2C : S := 'commande dans un ordre incorrect';
    $30 : Case Q Of
            $00 : S := 'support incompatible';
            $01 : S := 'format du support inconnu';
            $02 : S := 'format du support incompatible';
            $05 : S := 'ce support ne peut pas '#136'tre '#130'crit par ce lecteur';
            $06 : S := 'ce support ne peut pas '#136'tre format'#130;
            $08 : S := 'code d''application du disque incompatible';
          Else S := 'support incompatible';
          End;
    $31 : If Q = $01 Then S := #130'chec du formatage' Else S := 'support mal format'#130;
    $34 : S := 'panne du dispositif de refroidissement';
    $35 : S := 'erreur du bo'#140'tier';
    $37 : S := 'param'#138'tre arrondi';
    $39 : S := 'enregistrement des pages de mode impossible';
    $3A : Case Q Of
            $01 : S := 'pas de disque (tiroir ferm'#130')';
            $02 : S := 'pas de disque (tiroir ouvert)';
          Else S := 'pas de disque dans le lecteur';
          End;
    $3B : S := 'erreur de chargement du disque';
    $3E : S := 'le lecteur n''a pas fini de s''initialiser';
    $3F : S := 'les param'#138'tres du lecteur ont chang'#130;
    $40 : S := 'panne d''un composant du lecteur';
    $44 : S := 'erreur interne du lecteur';
    $47 : S := 'erreur de parit'#130' sur le bus';
    $4E : S := 'commandes superpos'#130'es';
    $51 : S := #130'chec de l''effacement';
    $53 : If Q = $02 Then S := 'retrait du disque emp'#136'ch'#130 Else S := #130'chec du chargement ou de l'''#130'jection';
    $55 : S := 'ressources du syst'#138'me insuffisantes';
    $57 : S := 'table des mati'#138'res (TOC) illisible';
    $5A : S := 'intervention de l''op'#130'rateur';
    $5D : S := 'le lecteur pr'#130'voit une panne';
    $63 : If Q = $01 Then S := 'le paquet ne tient pas dans l''espace libre'
          Else S := 'fin de la zone utilisateur atteinte (disque plein)';
    $64 : S := 'mode de piste interdit pour cette op'#130'ration';
    $6F : S := 'protection contre la copie';
    $72 : Case Q Of
            $00 : S := 'erreur de fermeture de la session';
            $01 : S := 'erreur d'''#130'criture de l''introduction (lead-in)';
            $02 : S := 'erreur d'''#130'criture de la fin (lead-out)';
            $03 : S := 'session incompl'#138'te : fermeture impossible';
            $04 : S := 'disque vide ou piste partiellement '#130'crite';
            $05 : S := 'plus de r'#130'servation de piste possible';
          Else S := 'erreur de fermeture de la session';
          End;
    $73 : Case Q Of
            $00 : S := 'erreur de contr'#147'le du CD';
            $01 : S := 'zone de calibrage presque pleine';
            $02 : S := 'zone de calibrage pleine (disque us'#130')';
            $03 : S := #130'chec du calibrage de puissance du laser (OPC)';
            $04 : S := 'erreur de mise '#133' jour de la PMA';
            $05 : S := 'PMA pleine';
            $06 : S := 'PMA presque pleine';
          Else S := 'erreur de contr'#147'le du CD';
          End;
  End;
  If S = '' Then S := 'code ' + Hex2(A) + 'h/' + Hex2(Q) + 'h';
  AscText := S;
End;

{ Message d'erreur de la derniere commande }
Function SenseText : String;
Begin
  If LastRc = 2 Then SenseText := 'le lecteur ne r'#130'pond pas (d'#130'lai d'#130'pass'#130')'
  Else If LastRc = 15 Then SenseText := 'lecteur inconnu'
  Else If LastRc = 87 Then SenseText := 'param'#138'tre invalide'
  Else If LastRc = 99 Then SenseText := 'le noyau ne passe pas les commandes ATAPI'
  Else SenseText := KeyText(LastKey) + ' : ' + AscText(LastAsc, LastAscq) +
                    ' [' + Hex2(LastKey) + '/' + Hex2(LastAsc) + '/' + Hex2(LastAscq) + ']';
End;

Procedure CdbClear;
Begin
  FillChar(Cdb, SizeOf(Cdb), 0);
End;

{ Commande au lecteur D : paquet Cdb, sens (0 sans donnees, 1 lecture,
  2 ecriture), tampon, longueur, delai en ms. Vrai si elle est acceptee }
Function Mmc(D, Dir, Buf, Len, Ms : LongInt) : Boolean;
Begin
  Mmc := False;
  LastKey := 0; LastAsc := 0; LastAscq := 0; LastDone := 0;
  If Not MmcOk Then
  Begin
    LastRc := 99;
    Exit;
  End;
  FillChar(SenseB, SizeOf(SenseB), 0);
  CmdBlk[0] := LongInt(@Cdb); CmdBlk[1] := Dir; CmdBlk[2] := Buf; CmdBlk[3] := Len;
  CmdBlk[4] := LongInt(@SenseB); CmdBlk[5] := Ms; CmdBlk[6] := 0;
  LastRc := KDisk(24, D, LongInt(@CmdBlk));
  LastDone := CmdBlk[6];
  If LastRc = 1 Then
  Begin
    LastKey := SenseB[2] And $0F; LastAsc := SenseB[12]; LastAscq := SenseB[13];
    { UNIT ATTENTION (disque change, remise a zero) : la commande n'a pas
      ete executee ; on la refait une fois }
    If LastKey = 6 Then
    Begin
      FillChar(SenseB, SizeOf(SenseB), 0);
      CmdBlk[6] := 0;
      LastRc := KDisk(24, D, LongInt(@CmdBlk));
      LastDone := CmdBlk[6];
      LastKey := 0; LastAsc := 0; LastAscq := 0;
      If LastRc = 1 Then
      Begin
        LastKey := SenseB[2] And $0F; LastAsc := SenseB[12]; LastAscq := SenseB[13];
      End;
    End;
  End;
  Mmc := LastRc = 0;
End;

Function BE16(P : PBytes; O : LongInt) : LongInt;
Begin
  BE16 := (P^[O] Shl 8) Or P^[O + 1];
End;

Function BE32(P : PBytes; O : LongInt) : LongInt;
Begin
  BE32 := (P^[O] Shl 24) Or (P^[O + 1] Shl 16) Or (P^[O + 2] Shl 8) Or P^[O + 3];
End;

Procedure PutBE16(P : PBytes; O, V : LongInt);
Begin
  P^[O] := (V Shr 8) And 255; P^[O + 1] := V And 255;
End;

Procedure PutBE32(P : PBytes; O, V : LongInt);
Begin
  P^[O] := (V Shr 24) And 255; P^[O + 1] := (V Shr 16) And 255;
  P^[O + 2] := (V Shr 8) And 255; P^[O + 3] := V And 255;
End;

{ Nom d'un profil MMC (GET CONFIGURATION) }
Function ProfName(P : LongInt) : String;
Begin
  Case P Of
    $0000 : ProfName := 'aucun disque';
    $0002 : ProfName := 'disque amovible';
    $0008 : ProfName := 'CD-ROM';
    $0009 : ProfName := 'CD-R';
    $000A : ProfName := 'CD-RW';
    $0010 : ProfName := 'DVD-ROM';
    $0011 : ProfName := 'DVD-R';
    $0012 : ProfName := 'DVD-RAM';
    $0013 : ProfName := 'DVD-RW (r'#130#130'criture)';
    $0014 : ProfName := 'DVD-RW';
    $0015 : ProfName := 'DVD-R DL';
    $0016 : ProfName := 'DVD-R DL (sauts)';
    $0017 : ProfName := 'DVD-RW DL';
    $001A : ProfName := 'DVD+RW';
    $001B : ProfName := 'DVD+R';
    $002A : ProfName := 'DVD+RW DL';
    $002B : ProfName := 'DVD+R DL';
    $0040 : ProfName := 'BD-ROM';
    $0041 : ProfName := 'BD-R';
    $0042 : ProfName := 'BD-R (al'#130'atoire)';
    $0043 : ProfName := 'BD-RE';
    $0050 : ProfName := 'HD DVD-ROM';
    $0051 : ProfName := 'HD DVD-R';
    $0052 : ProfName := 'HD DVD-RAM';
  Else
    ProfName := 'profil ' + Hex4(P) + 'h';
  End;
End;

Function ProfWritable(P : LongInt) : Boolean;
Begin
  ProfWritable := (P = $09) Or (P = $0A) Or ((P >= $11) And (P <= $17)) Or (P = $1A) Or (P = $1B) Or
                  (P = $2A) Or (P = $2B) Or ((P >= $41) And (P <= $43));
End;

Function ProfIsDVD(P : LongInt) : Boolean;
Begin
  ProfIsDVD := (P >= $10) And (P < $40);
End;

{ TEST UNIT READY }
Function MmcTur(D : LongInt) : Boolean;
Begin
  CdbClear;
  MmcTur := Mmc(D, 0, 0, 0, 5000);
End;

{ INQUIRY : fabricant, modele, revision }
Function MmcInquiry(D : LongInt; Var Ven, Model, Rev : String) : Boolean;
Var I : LongInt;
Begin
  MmcInquiry := False;
  CdbClear;
  Cdb[0] := $12; Cdb[4] := 36;
  FillChar(MBuf, 64, 0);
  If Not Mmc(D, 1, LongInt(@MBuf), 36, 5000) Then Exit;
  Ven := ''; Model := ''; Rev := '';
  For I := 8 To 15 Do If MBuf[I] >= 32 Then Ven := Ven + Chr(MBuf[I]);
  For I := 16 To 31 Do If MBuf[I] >= 32 Then Model := Model + Chr(MBuf[I]);
  For I := 32 To 35 Do If MBuf[I] >= 32 Then Rev := Rev + Chr(MBuf[I]);
  Ven := Trim(Ven); Model := Trim(Model); Rev := Trim(Rev);
  MmcInquiry := True;
End;

{ GET CONFIGURATION : profil courant (-1 : commande refusee) }
Function MmcProfile(D : LongInt) : LongInt;
Begin
  MmcProfile := -1;
  CdbClear;
  Cdb[0] := $46; Cdb[1] := 1; Cdb[8] := 8;
  FillChar(MBuf, 16, 0);
  If Not Mmc(D, 1, LongInt(@MBuf), 8, 5000) Then Exit;
  MmcProfile := BE16(@MBuf, 6);
End;

{ READ DISC INFORMATION (34 octets dans Buf) }
Function MmcDiscInfo(D : LongInt; Buf : PBytes) : Boolean;
Begin
  CdbClear;
  Cdb[0] := $51; Cdb[8] := 34;
  FillChar(Buf^, 34, 0);
  MmcDiscInfo := Mmc(D, 1, LongInt(Buf), 34, 5000);
End;

{ READ TRACK INFORMATION de la piste T (36 octets dans Buf) }
Function MmcTrackInfo(D, T : LongInt; Buf : PBytes) : Boolean;
Begin
  CdbClear;
  Cdb[0] := $52; Cdb[1] := 1;
  PutBE32(@Cdb, 2, T);
  Cdb[8] := 36;
  FillChar(Buf^, 36, 0);
  MmcTrackInfo := Mmc(D, 1, LongInt(Buf), 36, 5000);
End;

{ READ CAPACITY : nombre de blocs (0 : refusee) }
Function MmcCapacity(D : LongInt) : LongInt;
Var B : Array[0..7] Of Byte;
Begin
  MmcCapacity := 0;
  CdbClear;
  Cdb[0] := $25;
  FillChar(B, 8, 0);
  If Not Mmc(D, 1, LongInt(@B), 8, 5000) Then Exit;
  MmcCapacity := BE32(@B, 0) + 1;
End;

{ READ(10) de N secteurs de 2048 octets }
Function MmcRead(D, Lba, N, Buf : LongInt) : Boolean;
Begin
  CdbClear;
  Cdb[0] := $28;
  PutBE32(@Cdb, 2, Lba);
  Cdb[7] := (N Shr 8) And 255; Cdb[8] := N And 255;
  MmcRead := Mmc(D, 1, Buf, N * SecSz, 20000);
End;

{ START STOP UNIT : ejecter (Load = False) ou charger le disque }
Function MmcEject(D : LongInt; Load : Boolean) : Boolean;
Begin
  CdbClear;
  Cdb[0] := $1E;                 { PREVENT ALLOW MEDIUM REMOVAL : permettre }
  Mmc(D, 0, 0, 0, 5000);
  CdbClear;
  Cdb[0] := $1B;
  If Load Then Cdb[4] := 3 Else Cdb[4] := 2;
  MmcEject := Mmc(D, 0, 0, 0, 20000);
End;

{ SET CD SPEED : vitesse d'ecriture en Ko/s (0 : maximale) }
Function MmcSetSpeed(D, Kbs : LongInt) : Boolean;
Begin
  CdbClear;
  Cdb[0] := $BB;
  Cdb[2] := $FF; Cdb[3] := $FF;
  If Kbs <= 0 Then
  Begin
    Cdb[4] := $FF; Cdb[5] := $FF;
  End
  Else PutBE16(@Cdb, 4, Kbs);
  MmcSetSpeed := Mmc(D, 0, 0, 0, 5000);
End;

{ MODE SENSE(10) de la page Pg dans Buf (Len octets au plus) }
Function MmcModeSense(D, Pg, Buf, Len : LongInt) : Boolean;
Begin
  CdbClear;
  Cdb[0] := $5A; Cdb[1] := $08; Cdb[2] := Pg And $3F;
  Cdb[7] := (Len Shr 8) And 255; Cdb[8] := Len And 255;
  FillChar(PBytes(Buf)^, Len, 0);
  MmcModeSense := Mmc(D, 1, Buf, Len, 5000);
End;

{ READ BUFFER CAPACITY : remplissage du tampon du graveur en % (-1 : inconnu) }
Function MmcBufFill(D : LongInt) : LongInt;
Var B : Array[0..15] Of Byte; T, F : LongInt;
Begin
  MmcBufFill := -1;
  CdbClear;
  Cdb[0] := $5C; Cdb[8] := 12;
  FillChar(B, 16, 0);
  If Not Mmc(D, 1, LongInt(@B), 12, 3000) Then Exit;
  T := BE32(@B, 4); F := BE32(@B, 8);
  If (T <= 0) Or (F < 0) Or (F > T) Then Exit;
  MmcBufFill := Trunc((T - F) * 100.0 / T);
End;

{ Liste des lecteurs ATAPI (KrnDiskCtl 23) et leur description }
Procedure ScanDrives;
Var R, I, N, K, P, L, Cur : LongInt; Info : Array[0..3] Of LongInt; V, M, Rv, S, W : String;
Begin
  NDrv := 0;
  R := KDisk(23, -1, 0);
  MmcOk := (R And $FFFFFF00) = $4D4D4300;
  HdBootF := KDisk(10, 0, 0) = 1;
  If Not MmcOk Then Exit;
  N := MinL(R And 255, MaxDrv);
  For I := 0 To N - 1 Do
  Begin
    FillChar(Info, SizeOf(Info), 0);
    If KDisk(23, I, LongInt(@Info)) = 0 Then
    Begin
      Drv[NDrv].Bus := Info[0]; Drv[NDrv].Port := Info[1]; Drv[NDrv].Slave := Info[2];
      Drv[NDrv].Sys := Info[3];
      V := ''; M := ''; Rv := '';
      If Not MmcInquiry(I, V, M, Rv) Then
      Begin
        V := '?'; M := 'Lecteur ATAPI';
      End;
      Drv[NDrv].Vendor := V; Drv[NDrv].Model := M; Drv[NDrv].Rev := Rv;
      Drv[NDrv].Writer := False; Drv[NDrv].Profs := ''; Drv[NDrv].WrProfs := '';
      { liste des profils : caracteristique 0000h de GET CONFIGURATION }
      CdbClear;
      Cdb[0] := $46; Cdb[1] := 2; Cdb[7] := 1; Cdb[8] := 0;
      FillChar(MBuf, 256, 0);
      If Mmc(I, 1, LongInt(@MBuf), 256, 5000) Then
      Begin
        L := MBuf[11];                         { longueur des descripteurs }
        S := ''; W := '';
        K := 12;
        While (K < 12 + L) And (K < 252) Do
        Begin
          P := BE16(@MBuf, K);
          If Pos(ProfName(P), S) = 0 Then
          Begin
            If S <> '' Then S := S + ', ';
            S := S + ProfName(P);
          End;
          If ProfWritable(P) Then
          Begin
            Drv[NDrv].Writer := True;
            If Pos(ProfName(P), W) = 0 Then
            Begin
              If W <> '' Then W := W + ', ';
              W := W + ProfName(P);
            End;
          End;
          K := K + 4;
        End;
        Drv[NDrv].Profs := Copy(S, 1, 120); Drv[NDrv].WrProfs := Copy(W, 1, 120);
      End
      Else
      Begin
        { lecteur MMC-1 : la page 2Ah dit s'il ecrit les CD-R/RW }
        If MmcModeSense(I, $2A, LongInt(@MBuf), 64) Then
        Begin
          K := 8 + BE16(@MBuf, 6);
          If (MBuf[K] And $3F) = $2A Then
          Begin
            S := 'CD-ROM';
            If (MBuf[K + 2] And 8) <> 0 Then S := S + ', DVD-ROM';
            If (MBuf[K + 3] And 3) <> 0 Then
            Begin
              Drv[NDrv].Writer := True;
              W := '';
              If (MBuf[K + 3] And 1) <> 0 Then W := 'CD-R';
              If (MBuf[K + 3] And 2) <> 0 Then
              Begin
                If W <> '' Then W := W + ', ';
                W := W + 'CD-RW';
              End;
              Drv[NDrv].WrProfs := W;
              S := S + ', ' + W;
            End;
            Drv[NDrv].Profs := S;
          End;
        End;
      End;
      Inc(NDrv);
    End;
  End;
  Cur := 0;
  If ODrive >= NDrv Then ODrive := 0;
End;

{ Place du lecteur (texte) }
Function DrvPlace(I : LongInt) : String;
Var S : String;
Begin
  If Drv[I].Bus = 2 Then S := 'SATA, port ' + IStr(Drv[I].Port)
  Else
  Begin
    If Drv[I].Port = $1F0 Then S := 'IDE primaire' Else S := 'IDE secondaire';
    If Drv[I].Slave <> 0 Then S := S + ', esclave' Else S := S + ', ma'#140'tre';
  End;
  DrvPlace := S;
End;

Function DrvName(I : LongInt) : String;
Var S : String;
Begin
  If (I < 0) Or (I >= NDrv) Then
  Begin
    DrvName := '(aucun lecteur)';
    Exit;
  End;
  S := Drv[I].Vendor;
  If (S <> '') And (S <> '?') Then S := S + ' ';
  S := S + Drv[I].Model + ' (' + DrvPlace(I) + ')';
  DrvName := S;
End;

{ Le lecteur porte-t-il le CD-ROM du systeme demarre (CD en direct) ? }
Function DrvIsLiveCd(I : LongInt) : Boolean;
Begin
  DrvIsLiveCd := (I >= 0) And (I < NDrv) And (Drv[I].Sys <> 0) And Not HdBootF;
End;

{ ==================================================================== }
{ Projet : arbre des dossiers, fichiers et pistes                      }
{ ==================================================================== }

Var
  FindBuf : Array[0..511] Of Byte;
  AddCount, AddSkip : LongInt;    { elements ajoutes et refuses (dernier ajout) }
  AddFull : Boolean;              { projet plein (NMax) }
  AddMsg  : String;               { premier refus (piste audio) }
  NameZF  : Array[0..299] Of Byte;

Function ZF(S : String) : LongInt;
Var K : LongInt;
Begin
  For K := 1 To Length(S) Do NameZF[K - 1] := Ord(S[K]);
  NameZF[Length(S)] := 0;
  ZF := LongInt(@NameZF);
End;

Procedure PrjNew(T : LongInt);
Begin
  PrjType := T;
  NNode := 1;
  FillChar(Nodes[0], SizeOf(TNode), 0);
  Nodes[0].Par := -1; Nodes[0].Kind := NK_DIR; Nodes[0].Open := True;
  Nodes[0].Name := ''; Nodes[0].Src := ''; Nodes[0].FDate := NowDos;
  If T = PT_AUDIO Then VolName := 'CD_AUDIO' Else VolName := 'NOUVEAU';
  Publisher := ''; Preparer := '';
  OJoliet := True; OBoot := False; BootSrc := ''; BootEmu := 0; BootLoad := 0;
  PrjFile := '';
  Dirty := False;
  If T = PT_AUDIO Then
  Begin
    If MediaSel > 1 Then MediaSel := 1;
  End;
End;

Function ChildCount(P : LongInt) : LongInt;
Var I, N : LongInt;
Begin
  N := 0;
  For I := 1 To NNode - 1 Do
    If Nodes[I].Par = P Then Inc(N);
  ChildCount := N;
End;

Function Depth(I : LongInt) : LongInt;
Var D : LongInt;
Begin
  D := 0;
  While (I > 0) And (D < 64) Do
  Begin
    I := Nodes[I].Par;
    Inc(D);
  End;
  Depth := D;
End;

{ A est-il B ou un de ses ancetres ? }
Function IsAncestor(A, B : LongInt) : Boolean;
Var N : LongInt;
Begin
  IsAncestor := False;
  N := 0;
  While (B >= 0) And (N < 64) Do
  Begin
    If B = A Then
    Begin
      IsAncestor := True;
      Exit;
    End;
    B := Nodes[B].Par;
    Inc(N);
  End;
End;

Function NameExists(P : LongInt; Const N : String; Except : LongInt) : Boolean;
Var I : LongInt; U : String;
Begin
  NameExists := False;
  U := UpName(N);
  For I := 1 To NNode - 1 Do
    If (Nodes[I].Par = P) And (I <> Except) And (UpName(Nodes[I].Name) = U) Then
    Begin
      NameExists := True;
      Exit;
    End;
End;

{ Nom unique dans le dossier P : "nom (2).ext" }
Function UniqueName(P : LongInt; N : String; Except : LongInt) : String;
Var B, E, S : String; I, K : LongInt;
Begin
  If Length(N) > 64 Then N := Copy(N, 1, 64);
  If Not NameExists(P, N, Except) Then
  Begin
    UniqueName := N;
    Exit;
  End;
  I := Length(N);
  While (I > 0) And (N[I] <> '.') Do Dec(I);
  If I > 1 Then
  Begin
    B := Copy(N, 1, I - 1); E := Copy(N, I, 255);
  End
  Else
  Begin
    B := N; E := '';
  End;
  K := 2;
  Repeat
    S := ' (' + IStr(K) + ')';
    S := Copy(B, 1, 64 - Length(S) - Length(E)) + S + E;
    Inc(K);
  Until (Not NameExists(P, S, Except)) Or (K > 999);
  UniqueName := S;
End;

Function NodeAdd(P, K : LongInt; Const N, Src : String; Sz, Dt : LongInt) : LongInt;
Var I : LongInt;
Begin
  NodeAdd := -1;
  If NNode >= NMax Then
  Begin
    AddFull := True;
    Exit;
  End;
  I := NNode;
  FillChar(Nodes[I], SizeOf(TNode), 0);
  Nodes[I].Par := P; Nodes[I].Kind := K; Nodes[I].Open := False;
  Nodes[I].Name := UniqueName(P, N, -1);
  Nodes[I].Src := Src; Nodes[I].Size := Sz; Nodes[I].FDate := Dt;
  Inc(NNode);
  Dirty := True;
  NodeAdd := I;
End;

{ Retirer l'element I et tout ce qu'il contient }
Procedure NodeDelete(I : LongInt);
Var Map : Array[0..NMax - 1] Of LongInt; J, N : LongInt;
Begin
  If (I <= 0) Or (I >= NNode) Then Exit;
  N := 0;
  For J := 0 To NNode - 1 Do
    If (J > 0) And IsAncestor(I, J) Then Map[J] := -1
    Else
    Begin
      Map[J] := N;
      Inc(N);
    End;
  For J := 0 To NNode - 1 Do
    If Map[J] >= 0 Then
    Begin
      If Map[J] <> J Then Nodes[Map[J]] := Nodes[J];
      If Nodes[Map[J]].Par >= 0 Then Nodes[Map[J]].Par := Map[Nodes[Map[J]].Par];
    End;
  NNode := N;
  Dirty := True;
End;

{ Echanger deux elements freres (ordre des pistes) }
Procedure NodeSwap(A, B : LongInt);
Var T : TNode; J : LongInt;
Begin
  If (A <= 0) Or (B <= 0) Or (A >= NNode) Or (B >= NNode) Or (A = B) Then Exit;
  T := Nodes[A]; Nodes[A] := Nodes[B]; Nodes[B] := T;
  For J := 1 To NNode - 1 Do
    If Nodes[J].Par = A Then Nodes[J].Par := B
    Else If Nodes[J].Par = B Then Nodes[J].Par := A;
  Dirty := True;
End;

{ ---- fichiers WAV ---- }

{ En-tete RIFF/WAVE : format, canaux, frequence, bits, position et
  longueur des donnees ; Err dit pourquoi le fichier est refuse }
Function WavParse(Const N : String; Var Fmt, Ch, Rate, Bits, Off, Len : LongInt; Var Err : String) : Boolean;
Var F : File; H : Array[0..39] Of Byte; Pos0, Sz, FSz, Id, Got, R : LongInt; HaveFmt : Boolean;
Begin
  WavParse := False;
  Err := 'fichier illisible';
  Fmt := 0; Ch := 0; Rate := 0; Bits := 0; Off := 0; Len := 0;
  FileMode := 0;
  Assign(F, N);
  Reset(F, 1);
  FileMode := 2;
  If IOResult <> 0 Then Exit;
  FSz := FileSize(F);
  BlockRead(F, H, 12, Got);
  If (IOResult <> 0) Or (Got < 12) Or (H[0] <> Ord('R')) Or (H[1] <> Ord('I')) Or (H[8] <> Ord('W')) Or
     (H[9] <> Ord('A')) Then
  Begin
    Err := 'ce n''est pas un fichier WAV (RIFF/WAVE)';
    Close(F);
    R := IOResult;
    Exit;
  End;
  Pos0 := 12;
  HaveFmt := False;
  Err := 'pas de donn'#130'es audio (bloc data absent)';
  While Pos0 + 8 <= FSz Do
  Begin
    Seek(F, Pos0);
    BlockRead(F, H, 8, Got);
    If Got < 8 Then Break;
    Id := RdL(LongInt(@H));
    Sz := RdL(LongInt(@H) + 4);
    If Sz < 0 Then Break;
    If (H[0] = Ord('f')) And (H[1] = Ord('m')) And (H[2] = Ord('t')) Then
    Begin
      FillChar(H, SizeOf(H), 0);
      BlockRead(F, H, MinL(Sz, 40), Got);
      Fmt := H[0] Or (H[1] Shl 8); Ch := H[2] Or (H[3] Shl 8);
      Rate := RdL(LongInt(@H) + 4); Bits := H[14] Or (H[15] Shl 8);
      If (Fmt = $FFFE) And (Sz >= 26) Then Fmt := H[24] Or (H[25] Shl 8);
      HaveFmt := True;
    End
    Else If (H[0] = Ord('d')) And (H[1] = Ord('a')) And (H[2] = Ord('t')) And (H[3] = Ord('a')) Then
    Begin
      Off := Pos0 + 8;
      Len := Sz;
      If Off + Len > FSz Then Len := FSz - Off;
      Break;
    End;
    Pos0 := Pos0 + 8 + Sz + (Sz And 1);
  End;
  Close(F);
  R := IOResult;
  If Not HaveFmt Then
  Begin
    Err := 'bloc fmt absent';
    Exit;
  End;
  If Fmt <> 1 Then
  Begin
    Err := 'format compress'#130' (code ' + IStr(Fmt) + ') : seul le PCM est accept'#130;
    Exit;
  End;
  If (Ch < 1) Or (Ch > 2) Then
  Begin
    Err := IStr(Ch) + ' canaux : seuls mono et st'#130'r'#130'o sont accept'#130's';
    Exit;
  End;
  If (Bits <> 8) And (Bits <> 16) And (Bits <> 24) Then
  Begin
    Err := IStr(Bits) + ' bits par '#130'chantillon : 8, 16 ou 24 attendus';
    Exit;
  End;
  If (Rate < 8000) Or (Rate > 96000) Then
  Begin
    Err := 'fr'#130'quence de ' + IStr(Rate) + ' Hz non prise en charge';
    Exit;
  End;
  If Off = 0 Then Exit;
  If Len <= 0 Then
  Begin
    Err := 'aucun '#130'chantillon';
    Exit;
  End;
  Err := '';
  WavParse := True;
End;

{ Secteurs de 2352 octets d'une piste (4 secondes au moins) }
Function WavSecs(Ch, Rate, Bits, Len : LongInt) : LongInt;
Var NIn, B : Double; S : LongInt;
Begin
  NIn := Len Div (Ch * (Bits Div 8));
  B := NIn * (44100.0 / Rate) * 4.0;
  { secteurs de 2352 octets, arrondi au-dessus (le dernier est complete de silence) }
  S := Trunc(B / AuSz);
  If S * 1.0 * AuSz < B - 0.5 Then Inc(S);
  If S < 300 Then S := 300;
  WavSecs := S;
End;

Function WavFmtText(I : LongInt) : String;
Var S : String;
Begin
  S := IStr(Nodes[I].WRate Div 1000);
  If (Nodes[I].WRate Mod 1000) <> 0 Then S := S + ',' + IStr((Nodes[I].WRate Mod 1000) Div 100);
  S := S + ' kHz ' + IStr(Nodes[I].WBits) + ' bits ';
  If Nodes[I].WCh = 1 Then S := S + 'mono' Else S := S + 'st'#130'r'#130'o';
  WavFmtText := S;
End;

Function WavNative(I : LongInt) : Boolean;
Begin
  WavNative := (Nodes[I].WRate = 44100) And (Nodes[I].WCh = 2) And (Nodes[I].WBits = 16);
End;

{ ---- ajout de fichiers et de dossiers ---- }

{ Description d'un fichier par DosFindFirst : taille, date, dossier }
Function FindInfo(Const Path : String; Var Sz, Dt : LongInt; Var IsDir : Boolean; Var LName : String) : Boolean;
Var H, N, Rc, K : LongInt;
Begin
  FindInfo := False;
  H := -1; N := 1;
  FillChar(FindBuf, SizeOf(FindBuf), 0);
  Rc := DosFindFirst(ZF(Path), LongInt(@H), $37, LongInt(@FindBuf), SizeOf(FindBuf), LongInt(@N), 1);
  If (Rc = 0) And (N > 0) Then
  Begin
    Sz := RdL(LongInt(@FindBuf) + 16);
    Dt := ((FindBuf[12] Or (FindBuf[13] Shl 8)) Shl 16) Or (FindBuf[14] Or (FindBuf[15] Shl 8));
    IsDir := (FindBuf[24] And $10) <> 0;
    LName := '';
    For K := 0 To FindBuf[28] - 1 Do
      If K < 200 Then LName := LName + Chr(FindBuf[29 + K]);
    FindInfo := True;
  End;
  If H <> -1 Then DosFindClose(H);
End;

{ Ajouter une piste audio (fichier WAV) }
Function AddTrack(Const Path : String) : Boolean;
Var Fmt, Ch, Rate, Bits, Off, Len, I, Sz, Dt : LongInt; Err, LN : String; D : Boolean;
Begin
  AddTrack := False;
  If Not WavParse(Path, Fmt, Ch, Rate, Bits, Off, Len, Err) Then
  Begin
    Inc(AddSkip);
    If AddMsg = '' Then AddMsg := BaseName(Path) + ' : ' + Err;
    Exit;
  End;
  Sz := 0; Dt := 0; LN := BaseName(Path);
  If Not FindInfo(Path, Sz, Dt, D, LN) Then LN := BaseName(Path);
  { titre de la piste : le nom du fichier sans .WAV }
  If (Length(LN) > 4) And (UpStr(Copy(LN, Length(LN) - 3, 4)) = '.WAV') Then LN := Copy(LN, 1, Length(LN) - 4);
  I := NodeAdd(0, NK_WAV, LN, Path, Sz, Dt);
  If I < 0 Then Exit;
  Nodes[I].WFmt := Fmt; Nodes[I].WCh := Ch; Nodes[I].WRate := Rate; Nodes[I].WBits := Bits;
  Nodes[I].WOff := Off; Nodes[I].WLen := Len;
  Nodes[I].ASecs := WavSecs(Ch, Rate, Bits, Len);
  Inc(AddCount);
  AddTrack := True;
End;

Procedure ScanDir(P : LongInt; Const Path : String; Lvl : LongInt);
Var H, N, Rc, K, Sz, Dt, I, A : LongInt; Nm : String; Bf : Array[0..299] Of Byte;
Begin
  If Lvl > 24 Then Exit;
  H := -1; N := 1;
  FillChar(Bf, SizeOf(Bf), 0);
  Rc := DosFindFirst(ZF(Path + '\*'), LongInt(@H), $37, LongInt(@Bf), SizeOf(Bf), LongInt(@N), 1);
  While (Rc = 0) And (N > 0) And Not AddFull Do
  Begin
    Nm := '';
    For K := 0 To Bf[28] - 1 Do
      If K < 200 Then Nm := Nm + Chr(Bf[29 + K]);
    A := Bf[24];
    Sz := RdL(LongInt(@Bf) + 16);
    Dt := ((Bf[12] Or (Bf[13] Shl 8)) Shl 16) Or (Bf[14] Or (Bf[15] Shl 8));
    If (Nm <> '.') And (Nm <> '..') And (Nm <> '') Then
    Begin
      If (A And $10) <> 0 Then
      Begin
        I := NodeAdd(P, NK_DIR, Nm, Path + '\' + Nm, 0, Dt);
        If I >= 0 Then
        Begin
          Inc(AddCount);
          ScanDir(I, Path + '\' + Nm, Lvl + 1);
        End;
      End
      Else
      Begin
        I := NodeAdd(P, NK_FILE, Nm, Path + '\' + Nm, Sz, Dt);
        If I >= 0 Then Inc(AddCount);
      End;
    End;
    N := 1;
    Rc := DosFindNext(H, LongInt(@Bf), SizeOf(Bf), LongInt(@N));
  End;
  If H <> -1 Then DosFindClose(H);
End;

{ Ajouter un fichier (donnees) dans le dossier P }
Function AddFile(P : LongInt; Const Path : String) : Boolean;
Var Sz, Dt, I : LongInt; D : Boolean; LN : String;
Begin
  AddFile := False;
  If PrjType = PT_AUDIO Then
  Begin
    AddFile := AddTrack(Path);
    Exit;
  End;
  If Not FindInfo(Path, Sz, Dt, D, LN) Then
  Begin
    Inc(AddSkip);
    If AddMsg = '' Then AddMsg := Path + ' : introuvable';
    Exit;
  End;
  If D Then
  Begin
    I := NodeAdd(P, NK_DIR, LN, Path, 0, Dt);
    If I >= 0 Then
    Begin
      Inc(AddCount);
      ScanDir(I, Path, Depth(I));
    End;
  End
  Else
  Begin
    I := NodeAdd(P, NK_FILE, LN, Path, Sz, Dt);
    If I >= 0 Then Inc(AddCount);
  End;
  AddFile := I >= 0;
End;

{ Ajouter un dossier (ou seulement son contenu) dans le dossier P }
Procedure AddFolder(P : LongInt; Path : String; OnlyContent : Boolean);
Var Sz, Dt, I, H, N, Rc, K : LongInt; D : Boolean; LN, Nm : String; Bf : Array[0..299] Of Byte;
Begin
  While (Length(Path) > 3) And (Path[Length(Path)] = '\') Do Delete(Path, Length(Path), 1);
  If PrjType = PT_AUDIO Then
  Begin
    { CD audio : les fichiers .WAV du dossier, dans l'ordre des noms }
    If Path[Length(Path)] = '\' Then Delete(Path, Length(Path), 1);
    H := -1; N := 1;
    Rc := DosFindFirst(ZF(Path + '\*.WAV'), LongInt(@H), $27, LongInt(@Bf), SizeOf(Bf), LongInt(@N), 1);
    While (Rc = 0) And (N > 0) Do
    Begin
      Nm := '';
      For K := 0 To Bf[28] - 1 Do Nm := Nm + Chr(Bf[29 + K]);
      AddTrack(Path + '\' + Nm);
      N := 1;
      Rc := DosFindNext(H, LongInt(@Bf), SizeOf(Bf), LongInt(@N));
    End;
    If H <> -1 Then DosFindClose(H);
    Exit;
  End;
  If Path[Length(Path)] = '\' Then
  Begin
    { racine d'une unite : toujours son contenu }
    ScanDir(P, Copy(Path, 1, Length(Path) - 1), Depth(P) + 1);
    Exit;
  End;
  If OnlyContent Then
  Begin
    ScanDir(P, Path, Depth(P) + 1);
    Exit;
  End;
  If Not FindInfo(Path, Sz, Dt, D, LN) Then
  Begin
    Inc(AddSkip);
    If AddMsg = '' Then AddMsg := Path + ' : introuvable';
    Exit;
  End;
  I := NodeAdd(P, NK_DIR, LN, Path, 0, Dt);
  If I >= 0 Then
  Begin
    Inc(AddCount);
    ScanDir(I, Path, Depth(I) + 1);
  End;
End;

{ Fichier d'amorce El Torito et catalogue BOOT.CAT a la racine }
Procedure BootSync;
Var I, B, C, Sz, Dt : LongInt; D : Boolean; LN : String;
Begin
  B := -1; C := -1;
  For I := 1 To NNode - 1 Do
    If Nodes[I].Par = 0 Then
    Begin
      If Nodes[I].Kind = NK_CAT Then C := I;
      If (Nodes[I].Kind = NK_FILE) And (BootSrc <> '') And (UpStr(Nodes[I].Src) = UpStr(BootSrc)) Then B := I;
    End;
  If Not OBoot Then
  Begin
    If C > 0 Then NodeDelete(C);
    Exit;
  End;
  If C < 0 Then
  Begin
    C := NodeAdd(0, NK_CAT, 'BOOT.CAT', '', SecSz, NowDos);
  End;
  If (B < 0) And (BootSrc <> '') Then
    If FindInfo(BootSrc, Sz, Dt, D, LN) And Not D Then
      B := NodeAdd(0, NK_FILE, LN, BootSrc, Sz, Dt);
End;

{ Element du catalogue et de l'image d'amorce (-1 : absent) }
Function BootNode : LongInt;
Var I : LongInt;
Begin
  BootNode := -1;
  If Not OBoot Or (BootSrc = '') Then Exit;
  For I := 1 To NNode - 1 Do
    If (Nodes[I].Par = 0) And (Nodes[I].Kind = NK_FILE) And (UpStr(Nodes[I].Src) = UpStr(BootSrc)) Then
    Begin
      BootNode := I;
      Exit;
    End;
End;

Function CatNode : LongInt;
Var I : LongInt;
Begin
  CatNode := -1;
  For I := 1 To NNode - 1 Do
    If Nodes[I].Kind = NK_CAT Then CatNode := I;
End;

{ ---- enregistrement du projet (.GRV, texte) ---- }

Function SaveProject(Const N : String) : Boolean;
Var F : Text; I, R : LongInt;
Begin
  SaveProject := False;
  Assign(F, N);
  Rewrite(F);
  If IOResult <> 0 Then Exit;
  WriteLn(F, '; Projet du Graveur CD/DVD d''OS2-Zero');
  WriteLn(F, 'GRAVEUR=1');
  If PrjType = PT_AUDIO Then WriteLn(F, 'TYPE=AUDIO') Else WriteLn(F, 'TYPE=DONNEES');
  WriteLn(F, 'VOLUME=', VolName);
  WriteLn(F, 'EDITEUR=', Publisher);
  WriteLn(F, 'PREPARATEUR=', Preparer);
  WriteLn(F, 'JOLIET=', Ord(OJoliet));
  WriteLn(F, 'AMORCE=', Ord(OBoot));
  WriteLn(F, 'IMAGEAMORCE=', BootSrc);
  WriteLn(F, 'EMULATION=', BootEmu);
  WriteLn(F, 'SECTEURS=', BootLoad);
  WriteLn(F, 'SUPPORT=', MediaSel);
  { D parent|nom|source  F parent|nom|source  A parent|titre|source }
  For I := 1 To NNode - 1 Do
  Begin
    Case Nodes[I].Kind Of
      NK_DIR : Write(F, 'D ');
      NK_FILE : Write(F, 'F ');
      NK_WAV : Write(F, 'A ');
    Else
      Write(F, 'C ');
    End;
    WriteLn(F, Nodes[I].Par, '|', Nodes[I].Name, '|', Nodes[I].Src);
  End;
  Close(F);
  R := IOResult;
  SaveProject := R = 0;
  If R = 0 Then Dirty := False;
End;

{ Ouvrir un projet ; Miss : elements dont la source est introuvable }
Function LoadProject(Const N : String; Var Miss : LongInt; Var Err : String) : Boolean;
Var F : Text; L, K, V, Nm, Sr : String; I, P, C, Sz, Dt, R, J : LongInt; D, Ok : Boolean;
    Fmt, Ch, Rate, Bits, Off, Len : LongInt; WE : String;
Begin
  LoadProject := False;
  Miss := 0;
  Err := 'fichier illisible';
  FileMode := 0;
  Assign(F, N);
  Reset(F);
  FileMode := 2;
  If IOResult <> 0 Then Exit;
  ReadLn(F, L);
  If (Copy(L, 1, 1) = ';') Then ReadLn(F, L);
  If Copy(L, 1, 9) <> 'GRAVEUR=1' Then
  Begin
    Close(F);
    R := IOResult;
    Err := 'ce n''est pas un projet du Graveur CD/DVD';
    Exit;
  End;
  PrjNew(PT_DATA);
  While Not Eof(F) Do
  Begin
    ReadLn(F, L);
    If IOResult <> 0 Then Break;
    If (Length(L) > 2) And (L[2] = ' ') And (L[1] In ['D', 'F', 'A', 'C']) Then
    Begin
      C := Ord(L[1]);
      L := Copy(L, 3, 255);
      I := Pos('|', L);
      If I = 0 Then Continue;
      Val(Copy(L, 1, I - 1), P, R);
      L := Copy(L, I + 1, 255);
      I := Pos('|', L);
      If I = 0 Then Continue;
      Nm := Copy(L, 1, I - 1); Sr := Copy(L, I + 1, 255);
      If (R <> 0) Or (P < 0) Or (P >= NNode) Then P := 0;
      If Nodes[P].Kind <> NK_DIR Then P := 0;
      Sz := 0; Dt := 0;
      Ok := True;
      If (C = Ord('F')) Or ((C = Ord('D')) And (Sr <> '')) Then
      Begin
        Ok := FindInfo(Sr, Sz, Dt, D, WE);
        If Not Ok Then Inc(Miss);
      End;
      If C = Ord('D') Then
      Begin
        J := NodeAdd(P, NK_DIR, Nm, Sr, 0, Dt);
        If J >= 0 Then Nodes[J].Name := Nm;
      End
      Else If C = Ord('F') Then
      Begin
        J := NodeAdd(P, NK_FILE, Nm, Sr, Sz, Dt);
        If J >= 0 Then Nodes[J].Name := Nm;
      End
      Else If C = Ord('C') Then
        J := NodeAdd(P, NK_CAT, 'BOOT.CAT', '', SecSz, NowDos)
      Else
      Begin
        If WavParse(Sr, Fmt, Ch, Rate, Bits, Off, Len, WE) Then
        Begin
          FindInfo(Sr, Sz, Dt, D, WE);
          J := NodeAdd(0, NK_WAV, Nm, Sr, Sz, Dt);
          If J >= 0 Then
          Begin
            Nodes[J].Name := Nm;
            Nodes[J].WFmt := Fmt; Nodes[J].WCh := Ch; Nodes[J].WRate := Rate; Nodes[J].WBits := Bits;
            Nodes[J].WOff := Off; Nodes[J].WLen := Len;
            Nodes[J].ASecs := WavSecs(Ch, Rate, Bits, Len);
          End;
        End
        Else Inc(Miss);
      End;
    End
    Else
    Begin
      I := Pos('=', L);
      If I = 0 Then Continue;
      K := UpStr(Copy(L, 1, I - 1)); V := Copy(L, I + 1, 255);
      Val(V, J, R);
      If K = 'TYPE' Then
      Begin
        If UpStr(V) = 'AUDIO' Then PrjType := PT_AUDIO Else PrjType := PT_DATA;
      End
      Else If K = 'VOLUME' Then VolName := Copy(V, 1, 32)
      Else If K = 'EDITEUR' Then Publisher := Copy(V, 1, 64)
      Else If K = 'PREPARATEUR' Then Preparer := Copy(V, 1, 64)
      Else If K = 'JOLIET' Then OJoliet := V <> '0'
      Else If K = 'AMORCE' Then OBoot := V = '1'
      Else If K = 'IMAGEAMORCE' Then BootSrc := Copy(V, 1, 160)
      Else If (K = 'EMULATION') And (R = 0) And (J >= 0) And (J <= 3) Then BootEmu := J
      Else If (K = 'SECTEURS') And (R = 0) And (J >= 0) Then BootLoad := J
      Else If (K = 'SUPPORT') And (R = 0) And (J >= 0) And (J < NMedia) Then MediaSel := J;
    End;
  End;
  Close(F);
  R := IOResult;
  PrjFile := N;
  Dirty := False;
  Err := '';
  LoadProject := True;
End;

{ ==================================================================== }
{ Image ISO 9660 (niveau 1) + Joliet + El Torito, fabriquee en flux    }
{ ==================================================================== }
{ Disposition (secteurs de 2048 octets) :
    0-15   zone du systeme (zeros)
    16     descripteur primaire (PVD)
    17     descripteur d'amorce El Torito (si amorcable)
    ..     descripteur supplementaire Joliet (SVD, sequences %/E)
    ..     terminateur de l'ensemble des descripteurs
    ..     catalogue d'amorce (BOOT.CAT)
    ..     tables des chemins ISO (L puis M), puis Joliet (L puis M)
    ..     repertoires ISO (ordre de la table des chemins), puis Joliet
    ..     donnees des fichiers, contigues, dans l'ordre de l'arbre
  Les deux arbres partagent les extents des fichiers. Les secteurs sont
  calcules a la demande (GenSectors) : l'image n'est jamais tenue
  entiere en memoire ni ecrite dans un fichier temporaire. }

Var
  LbaBR, LbaSVD, LbaTerm, LbaCat : LongInt;
  LbaPtL, LbaPtM, LbaJPtL, LbaJPtM, PtSecsI, PtSecsJ, PtSizeI, PtSizeJ : LongInt;
  DirIStart, DirJStart, FileStart, ImgTotal : LongInt;
  NDir : LongInt;
  DirI, DirJ : Array[0..NMax - 1] Of LongInt;     { dossiers dans l'ordre des tables }
  KidI, KidJ : Array[0..NMax - 1] Of LongInt;     { enfants tries, par dossier }
  KidS, KidN : Array[0..NMax - 1] Of LongInt;     { debut et nombre dans KidI/KidJ }
  FileL : Array[0..NMax - 1] Of LongInt;          { fichiers dans l'ordre des extents }
  NFileL : LongInt;
  IsoDeep : Boolean;                              { profondeur > 8 }
  IsoStamp : LongInt;                             { date du disque (DOS) }
  GErr : String;
  { fichier source ouvert par le generateur }
  GFile : File;
  GOpen : LongInt;                                { element ouvert (-1 : aucun) }
  GPos : LongInt;
  IdB : Array[0..159] Of Byte;                    { identificateur en cours }
  RecB : Array[0..299] Of Byte;                   { enregistrement en cours }

{ Caractere d'un nom ISO 9660 (d-caracteres : A-Z, 0-9, _) }
Function IsoCh(C : Char) : Char;
Var K : LongInt;
Begin
  K := Ord(C);
  If (K >= 97) And (K <= 122) Then K := K - 32
  Else If K >= 128 Then K := Ord(Cp850Asc[K - 127]);
  If ((K >= 65) And (K <= 90)) Or ((K >= 48) And (K <= 57)) Or (K = 95) Then IsoCh := Chr(K)
  Else IsoCh := '_';
End;

Function IsoClean(S : String; Max : LongInt) : String;
Var R : String; I : LongInt;
Begin
  R := '';
  For I := 1 To Length(S) Do
    If Length(R) < Max Then R := R + IsoCh(S[I]);
  IsoClean := R;
End;

{ Nom ISO 9660 niveau 1 (8.3) propose pour l'element I }
Function IsoBase(I : LongInt; Var B, E : String) : Boolean;
Var N : String; K : LongInt;
Begin
  N := Nodes[I].Name;
  E := '';
  If Nodes[I].Kind = NK_DIR Then B := IsoClean(N, 8)
  Else
  Begin
    K := Length(N);
    While (K > 0) And (N[K] <> '.') Do Dec(K);
    If K > 0 Then
    Begin
      E := IsoClean(Copy(N, K + 1, 255), 3);
      B := IsoClean(Copy(N, 1, K - 1), 8);
    End
    Else B := IsoClean(N, 8);
  End;
  If B = '' Then B := '_';
  IsoBase := True;
End;

Function IsoFull(I : LongInt) : String;
Begin
  If Nodes[I].Kind = NK_DIR Then IsoFull := Nodes[I].IsoN Else IsoFull := Nodes[I].IsoN;
End;

{ Noms ISO uniques dans chaque dossier (LONGNO~1.TXT) }
Procedure IsoNames;
Var I, J, K, N : LongInt; B, E, S, T : String; Clash : Boolean;
Begin
  For I := 1 To NNode - 1 Do
  Begin
    IsoBase(I, B, E);
    If Nodes[I].Kind = NK_DIR Then S := B Else S := B + '.' + E;
    { conflit avec un frere deja nomme ? }
    N := 0;
    Repeat
      Clash := False;
      For J := 1 To I - 1 Do
        If (Nodes[J].Par = Nodes[I].Par) And (Nodes[J].IsoN = S) Then Clash := True;
      If Clash Then
      Begin
        Inc(N);
        T := '~' + IStr(N);
        K := 8 - Length(T);
        If Length(B) < K Then K := Length(B);
        If Nodes[I].Kind = NK_DIR Then S := Copy(B, 1, K) + T Else S := Copy(B, 1, K) + T + '.' + E;
      End;
    Until (Not Clash) Or (N > 9999);
    Nodes[I].IsoN := S;
  End;
End;

{ Clef de tri ISO : nom sur 8, extension sur 3 (blancs) }
Function IsoKey(I : LongInt) : String;
Var S, B, E : String; K : LongInt;
Begin
  S := Nodes[I].IsoN;
  K := Pos('.', S);
  If K > 0 Then
  Begin
    B := Copy(S, 1, K - 1); E := Copy(S, K + 1, 3);
  End
  Else
  Begin
    B := S; E := '';
  End;
  While Length(B) < 8 Do B := B + ' ';
  While Length(E) < 3 Do E := E + ' ';
  IsoKey := B + E;
End;

{ Caractere Joliet (UCS-2) d'un caractere de la page 850 }
Function JChar(C : Char) : LongInt;
Var K : LongInt;
Begin
  K := Ord(C);
  If K >= 128 Then JChar := Cp850Uni[K - 128]
  Else If (K < 32) Or (C = '*') Or (C = '/') Or (C = ':') Or (C = ';') Or (C = '?') Or (C = '\') Then JChar := Ord('_')
  Else JChar := K;
End;

{ Longueur du nom Joliet (caracteres, sans ;1) }
Function JLen(I : LongInt) : LongInt;
Var L : LongInt;
Begin
  L := Length(Nodes[I].Name);
  If Nodes[I].Kind = NK_DIR Then
  Begin
    If L > 64 Then L := 64;
  End
  Else If L > 62 Then L := 62;
  If L = 0 Then L := 1;
  JLen := L;
End;

Function JCh(I, K : LongInt) : LongInt;
Begin
  If Length(Nodes[I].Name) = 0 Then JCh := Ord('_') Else JCh := JChar(Nodes[I].Name[K]);
End;

{ Comparaison de deux elements : ISO (J faux) ou Joliet }
Function KCmp(A, B : LongInt; J : Boolean) : LongInt;
Var KA, KB : String; I, LA, LB, CA, CB : LongInt;
Begin
  If Not J Then
  Begin
    KA := IsoKey(A); KB := IsoKey(B);
    If KA < KB Then KCmp := -1 Else If KA > KB Then KCmp := 1 Else KCmp := 0;
    Exit;
  End;
  LA := JLen(A); LB := JLen(B);
  I := 1;
  While (I <= LA) And (I <= LB) Do
  Begin
    CA := JCh(A, I); CB := JCh(B, I);
    If CA <> CB Then
    Begin
      If CA < CB Then KCmp := -1 Else KCmp := 1;
      Exit;
    End;
    Inc(I);
  End;
  If LA < LB Then KCmp := -1 Else If LA > LB Then KCmp := 1 Else KCmp := 0;
End;

{ Tri de Shell des enfants d'un dossier (KidI, ou KidJ pour Joliet) }
Procedure SortKids(S, N : LongInt; J : Boolean);
Var Gap, I, K, T, X : LongInt;
Begin
  Gap := N Div 2;
  While Gap > 0 Do
  Begin
    For I := Gap To N - 1 Do
    Begin
      If J Then T := KidJ[S + I] Else T := KidI[S + I];
      K := I;
      While K >= Gap Do
      Begin
        If J Then X := KidJ[S + K - Gap] Else X := KidI[S + K - Gap];
        If KCmp(X, T, J) <= 0 Then Break;
        If J Then KidJ[S + K] := X Else KidI[S + K] := X;
        K := K - Gap;
      End;
      If J Then KidJ[S + K] := T Else KidI[S + K] := T;
    End;
    Gap := Gap Div 2;
  End;
End;

{ Identificateur d'un enfant dans IdB ; rend sa longueur en octets }
Function MakeId(I : LongInt; J : Boolean) : LongInt;
Var S : String; K, L, C : LongInt;
Begin
  If Not J Then
  Begin
    S := Nodes[I].IsoN;
    If Nodes[I].Kind <> NK_DIR Then S := S + ';1';
    For K := 1 To Length(S) Do IdB[K - 1] := Ord(S[K]);
    MakeId := Length(S);
    Exit;
  End;
  L := JLen(I);
  For K := 1 To L Do
  Begin
    C := JCh(I, K);
    IdB[(K - 1) * 2] := (C Shr 8) And 255; IdB[(K - 1) * 2 + 1] := C And 255;
  End;
  K := L * 2;
  If Nodes[I].Kind <> NK_DIR Then
  Begin
    IdB[K] := 0; IdB[K + 1] := Ord(';'); IdB[K + 2] := 0; IdB[K + 3] := Ord('1');
    K := K + 4;
  End;
  MakeId := K;
End;

Function RecLen(IdLen : LongInt) : LongInt;
Begin
  If (IdLen And 1) = 0 Then RecLen := 34 + IdLen Else RecLen := 33 + IdLen;
End;

{ Taille (secteurs) du repertoire D }
Function DirSecs(D : LongInt; J : Boolean) : LongInt;
Var Sec, Off, K, L, C : LongInt;
Begin
  Sec := 0; Off := 68;                         { "." et ".." : 34 octets chacun }
  For K := 0 To KidN[D] - 1 Do
  Begin
    If J Then C := KidJ[KidS[D] + K] Else C := KidI[KidS[D] + K];
    L := RecLen(MakeId(C, J));
    If Off + L > SecSz Then
    Begin
      Inc(Sec);
      Off := 0;
    End;
    Off := Off + L;
  End;
  DirSecs := Sec + 1;
End;

Function PtRecLen(D : LongInt; J : Boolean) : LongInt;
Var L : LongInt;
Begin
  If D = 0 Then L := 1 Else L := MakeId(D, J);
  PtRecLen := 8 + L + (L And 1);
End;

{ Calcul de la disposition de l'image ; rend le nombre de secteurs }
Function Layout : LongInt;
Var I, K, N, Q, Next, D, P : LongInt;
Begin
  IsoNames;
  IsoDeep := False;
  { enfants de chaque dossier, tries }
  For I := 0 To NNode - 1 Do
  Begin
    KidN[I] := 0; KidS[I] := 0;
    Nodes[I].Level := Depth(I) + 1;
    If Nodes[I].Level > 8 Then IsoDeep := True;
  End;
  For I := 1 To NNode - 1 Do Inc(KidN[Nodes[I].Par]);
  K := 0;
  For I := 0 To NNode - 1 Do
  Begin
    KidS[I] := K;
    K := K + KidN[I];
    KidN[I] := 0;
  End;
  For I := 1 To NNode - 1 Do
  Begin
    P := Nodes[I].Par;
    KidI[KidS[P] + KidN[P]] := I;
    KidJ[KidS[P] + KidN[P]] := I;
    Inc(KidN[P]);
  End;
  For I := 0 To NNode - 1 Do
    If (Nodes[I].Kind = NK_DIR) And (KidN[I] > 1) Then
    Begin
      SortKids(KidS[I], KidN[I], False);
      If OJoliet Then SortKids(KidS[I], KidN[I], True);
    End;
  { dossiers dans l'ordre des tables des chemins (largeur d'abord) }
  NDir := 1; DirI[0] := 0; Q := 0;
  While Q < NDir Do
  Begin
    D := DirI[Q];
    For K := 0 To KidN[D] - 1 Do
      If Nodes[KidI[KidS[D] + K]].Kind = NK_DIR Then
      Begin
        DirI[NDir] := KidI[KidS[D] + K];
        Inc(NDir);
      End;
    Inc(Q);
  End;
  For I := 0 To NDir - 1 Do Nodes[DirI[I]].PtI := I + 1;
  N := 1; DirJ[0] := 0; Q := 0;
  While Q < N Do
  Begin
    D := DirJ[Q];
    For K := 0 To KidN[D] - 1 Do
      If Nodes[KidJ[KidS[D] + K]].Kind = NK_DIR Then
      Begin
        DirJ[N] := KidJ[KidS[D] + K];
        Inc(N);
      End;
    Inc(Q);
  End;
  For I := 0 To NDir - 1 Do Nodes[DirJ[I]].PtJ := I + 1;
  { descripteurs }
  Next := 17;
  LbaBR := -1; LbaSVD := -1; LbaCat := -1;
  If OBoot And (BootNode > 0) Then
  Begin
    LbaBR := Next;
    Inc(Next);
  End;
  If OJoliet Then
  Begin
    LbaSVD := Next;
    Inc(Next);
  End;
  LbaTerm := Next;
  Inc(Next);
  If LbaBR > 0 Then
  Begin
    LbaCat := Next;
    Inc(Next);
  End;
  { tables des chemins }
  PtSizeI := 0; PtSizeJ := 0;
  For I := 0 To NDir - 1 Do
  Begin
    PtSizeI := PtSizeI + PtRecLen(DirI[I], False);
    If OJoliet Then PtSizeJ := PtSizeJ + PtRecLen(DirJ[I], True);
  End;
  PtSecsI := (PtSizeI + SecSz - 1) Div SecSz;
  PtSecsJ := (PtSizeJ + SecSz - 1) Div SecSz;
  LbaPtL := Next; Next := Next + PtSecsI;
  LbaPtM := Next; Next := Next + PtSecsI;
  If OJoliet Then
  Begin
    LbaJPtL := Next; Next := Next + PtSecsJ;
    LbaJPtM := Next; Next := Next + PtSecsJ;
  End;
  { repertoires }
  DirIStart := Next;
  For I := 0 To NDir - 1 Do
  Begin
    D := DirI[I];
    Nodes[D].Lba := Next;
    Nodes[D].Secs := DirSecs(D, False);
    Next := Next + Nodes[D].Secs;
  End;
  DirJStart := Next;
  If OJoliet Then
    For I := 0 To NDir - 1 Do
    Begin
      D := DirJ[I];
      Nodes[D].JLba := Next;
      Nodes[D].JSecs := DirSecs(D, True);
      Next := Next + Nodes[D].JSecs;
    End;
  { fichiers }
  FileStart := Next;
  NFileL := 0;
  For I := 1 To NNode - 1 Do
    If Nodes[I].Kind = NK_CAT Then
    Begin
      Nodes[I].Lba := LbaCat; Nodes[I].Secs := 1; Nodes[I].Size := SecSz;
      If LbaCat < 0 Then Nodes[I].Lba := 0;
    End
    Else If Nodes[I].Kind = NK_FILE Then
    Begin
      Nodes[I].Lba := Next;
      Nodes[I].Secs := (Nodes[I].Size + SecSz - 1) Div SecSz;
      If Nodes[I].Secs > 0 Then
      Begin
        FileL[NFileL] := I;
        Inc(NFileL);
      End;
      Next := Next + Nodes[I].Secs;
    End;
  ImgTotal := Next;
  Layout := Next;
End;

{ ---- ecriture des structures ---- }

Procedure PutLE16(P : PBytes; O, V : LongInt);
Begin
  P^[O] := V And 255; P^[O + 1] := (V Shr 8) And 255;
End;

Procedure PutLE32(P : PBytes; O, V : LongInt);
Begin
  P^[O] := V And 255; P^[O + 1] := (V Shr 8) And 255;
  P^[O + 2] := (V Shr 16) And 255; P^[O + 3] := (V Shr 24) And 255;
End;

Procedure PutB16(P : PBytes; O, V : LongInt);
Begin
  PutLE16(P, O, V); PutBE16(P, O + 2, V);
End;

Procedure PutB32(P : PBytes; O, V : LongInt);
Begin
  PutLE32(P, O, V); PutBE32(P, O + 4, V);
End;

{ Texte a-caracteres complete de blancs }
Procedure PutA(P : PBytes; O, Len : LongInt; S : String);
Var I : LongInt;
Begin
  For I := 0 To Len - 1 Do
    If I < Length(S) Then P^[O + I] := Ord(S[I + 1]) Else P^[O + I] := 32;
End;

{ Texte UCS-2 (Joliet) complete de blancs ; Len en octets }
Procedure PutJ(P : PBytes; O, Len : LongInt; S : String);
Var I, C : LongInt;
Begin
  For I := 0 To Len Div 2 - 1 Do
  Begin
    If I < Length(S) Then C := JChar(S[I + 1]) Else C := 32;
    P^[O + I * 2] := (C Shr 8) And 255; P^[O + I * 2 + 1] := C And 255;
  End;
End;

{ Date d'un enregistrement de repertoire (7 octets) }
Procedure PutDate7(P : PBytes; O, Dt : LongInt);
Var D, T : LongInt;
Begin
  D := (Dt Shr 16) And $FFFF; T := Dt And $FFFF;
  If D = 0 Then
  Begin
    D := (IsoStamp Shr 16) And $FFFF; T := IsoStamp And $FFFF;
  End;
  P^[O] := 80 + (D Shr 9); P^[O + 1] := (D Shr 5) And 15; P^[O + 2] := D And 31;
  P^[O + 3] := (T Shr 11) And 31; P^[O + 4] := (T Shr 5) And 63; P^[O + 5] := (T And 31) * 2;
  P^[O + 6] := 0;
End;

{ Date d'un descripteur de volume (17 octets) }
Procedure PutDate17(P : PBytes; O, Dt : LongInt);
Var D, T : LongInt; S : String;
Begin
  If Dt = 0 Then
  Begin
    PutA(P, O, 16, '0000000000000000');
    P^[O + 16] := 0;
    Exit;
  End;
  D := (Dt Shr 16) And $FFFF; T := Dt And $FFFF;
  S := IStr(1980 + (D Shr 9)) + I2((D Shr 5) And 15) + I2(D And 31) + I2((T Shr 11) And 31) +
       I2((T Shr 5) And 63) + I2((T And 31) * 2) + '00';
  PutA(P, O, 16, S);
  P^[O + 16] := 0;
End;

{ Enregistrement de repertoire dans RecB ; rend sa longueur }
Function MakeRec(Lba, Size, Flags, Dt, IdLen : LongInt) : LongInt;
Var L, K : LongInt;
Begin
  L := RecLen(IdLen);
  FillChar(RecB, L, 0);
  RecB[0] := L;
  PutB32(@RecB, 2, Lba);
  PutB32(@RecB, 10, Size);
  PutDate7(@RecB, 18, Dt);
  RecB[25] := Flags;
  PutB16(@RecB, 28, 1);
  RecB[32] := IdLen;
  For K := 0 To IdLen - 1 Do RecB[33 + K] := IdB[K];
  MakeRec := L;
End;

Procedure DirOf(D : LongInt; J : Boolean; Var Lba, Size : LongInt);
Begin
  If J Then
  Begin
    Lba := Nodes[D].JLba; Size := Nodes[D].JSecs * SecSz;
  End
  Else
  Begin
    Lba := Nodes[D].Lba; Size := Nodes[D].Secs * SecSz;
  End;
End;

{ Secteur K du repertoire D }
Procedure DirSector(D, K : LongInt; J : Boolean; P : PBytes);
Var Sec, Off, I, L, C, Lb, Sz, Fl : LongInt;
Begin
  Sec := 0; Off := 0;
  For I := -2 To KidN[D] - 1 Do
  Begin
    If I = -2 Then
    Begin
      DirOf(D, J, Lb, Sz);
      IdB[0] := 0;
      L := MakeRec(Lb, Sz, 2, Nodes[D].FDate, 1);
    End
    Else If I = -1 Then
    Begin
      If D = 0 Then DirOf(0, J, Lb, Sz) Else DirOf(Nodes[D].Par, J, Lb, Sz);
      IdB[0] := 1;
      L := MakeRec(Lb, Sz, 2, Nodes[D].FDate, 1);
    End
    Else
    Begin
      If J Then C := KidJ[KidS[D] + I] Else C := KidI[KidS[D] + I];
      L := MakeId(C, J);
      If Nodes[C].Kind = NK_DIR Then
      Begin
        DirOf(C, J, Lb, Sz);
        Fl := 2;
      End
      Else
      Begin
        Lb := Nodes[C].Lba; Sz := Nodes[C].Size; Fl := 0;
        If Nodes[C].Kind = NK_CAT Then Sz := SecSz;
        If Sz = 0 Then Lb := 0;
      End;
      L := MakeRec(Lb, Sz, Fl, Nodes[C].FDate, L);
    End;
    If Off + L > SecSz Then
    Begin
      Inc(Sec);
      Off := 0;
    End;
    If Sec > K Then Exit;
    If Sec = K Then Move(RecB, P^[Off], L);
    Off := Off + L;
  End;
End;

{ Secteur K d'une table des chemins (Msb : table M, gros-boutiste) }
Procedure PtSector(K : LongInt; J, Msb : Boolean; P : PBytes);
Var I, D, L, Pos0, B0, B1, X, Lb, Par : LongInt;
Begin
  Pos0 := 0;
  B0 := K * SecSz; B1 := B0 + SecSz;
  For I := 0 To NDir - 1 Do
  Begin
    If J Then D := DirJ[I] Else D := DirI[I];
    If D = 0 Then
    Begin
      L := 1; IdB[0] := 0;
    End
    Else L := MakeId(D, J);
    FillChar(RecB, 8 + L + 1, 0);
    RecB[0] := L;
    If J Then Lb := Nodes[D].JLba Else Lb := Nodes[D].Lba;
    If D = 0 Then Par := 1
    Else If J Then Par := Nodes[Nodes[D].Par].PtJ
    Else Par := Nodes[Nodes[D].Par].PtI;
    If Msb Then
    Begin
      PutBE32(@RecB, 2, Lb); PutBE16(@RecB, 6, Par);
    End
    Else
    Begin
      PutLE32(@RecB, 2, Lb); PutLE16(@RecB, 6, Par);
    End;
    Move(IdB, RecB[8], L);
    L := 8 + L + (L And 1);
    For X := 0 To L - 1 Do
      If (Pos0 + X >= B0) And (Pos0 + X < B1) Then P^[Pos0 + X - B0] := RecB[X];
    Pos0 := Pos0 + L;
    If Pos0 >= B1 Then Exit;
  End;
End;

{ Descripteur de volume primaire (J faux) ou Joliet }
Procedure VolDesc(J : Boolean; P : PBytes);
Var V : String; Lb, Sz : LongInt;
Begin
  If J Then P^[0] := 2 Else P^[0] := 1;
  PutA(P, 1, 5, 'CD001');
  P^[6] := 1;
  V := VolName;
  If V = '' Then V := 'CDROM';
  If J Then
  Begin
    PutJ(P, 8, 32, 'OS2-Zero');
    PutJ(P, 40, 32, Copy(V, 1, 16));
    P^[88] := $25; P^[89] := $2F; P^[90] := $45;     { %/E : UCS-2 niveau 3 }
  End
  Else
  Begin
    PutA(P, 8, 32, 'OS2-ZERO');
    PutA(P, 40, 32, IsoClean(V, 32));
  End;
  PutB32(P, 80, ImgTotal);
  PutB16(P, 120, 1);
  PutB16(P, 124, 1);
  PutB16(P, 128, SecSz);
  If J Then
  Begin
    PutB32(P, 132, PtSizeJ);
    PutLE32(P, 140, LbaJPtL); PutBE32(P, 148, LbaJPtM);
  End
  Else
  Begin
    PutB32(P, 132, PtSizeI);
    PutLE32(P, 140, LbaPtL); PutBE32(P, 148, LbaPtM);
  End;
  DirOf(0, J, Lb, Sz);
  IdB[0] := 0;
  MakeRec(Lb, Sz, 2, IsoStamp, 1);
  Move(RecB, P^[156], 34);
  If J Then
  Begin
    PutJ(P, 190, 128, V);
    PutJ(P, 318, 128, Publisher);
    PutJ(P, 446, 128, Preparer);
    PutJ(P, 574, 128, 'OS2-Zero Graveur CD/DVD ' + AppVer);
    PutJ(P, 702, 36, ''); PutJ(P, 739, 36, ''); PutJ(P, 776, 36, '');
  End
  Else
  Begin
    PutA(P, 190, 128, IsoClean(V, 128));
    PutA(P, 318, 128, UpName(Publisher));
    PutA(P, 446, 128, UpName(Preparer));
    PutA(P, 574, 128, 'OS2-ZERO GRAVEUR CD/DVD ' + AppVer);
    PutA(P, 702, 37, ''); PutA(P, 739, 37, ''); PutA(P, 776, 37, '');
  End;
  PutDate17(P, 813, IsoStamp);
  PutDate17(P, 830, IsoStamp);
  PutDate17(P, 847, 0);
  PutDate17(P, 864, IsoStamp);
  P^[881] := 1;
End;

{ Catalogue d'amorce El Torito }
Procedure CatSector(P : PBytes);
Var B, Sum, I, Cnt : LongInt;
Begin
  B := BootNode;
  P^[0] := 1;                         { entree de validation }
  P^[1] := 0;                         { 80x86 }
  PutA(P, 4, 24, 'OS2-ZERO');
  P^[30] := $55; P^[31] := $AA;
  Sum := 0;
  For I := 0 To 15 Do Sum := Sum + (P^[I * 2] Or (P^[I * 2 + 1] Shl 8));
  PutLE16(P, 28, (-Sum) And $FFFF);
  P^[32] := $88;                      { entree initiale : amorcable }
  P^[33] := BootEmu;                  { 0 sans emulation, 1-3 disquettes }
  PutLE16(P, 34, 0);                  { segment de chargement : 07C0h }
  P^[36] := 0;
  If BootEmu = 0 Then
  Begin
    Cnt := BootLoad;
    If (Cnt <= 0) And (B > 0) Then Cnt := (Nodes[B].Size + 511) Div 512;
    If Cnt <= 0 Then Cnt := 4;
    If Cnt > 65535 Then Cnt := 65535;
  End
  Else Cnt := 1;
  PutLE16(P, 38, Cnt);
  If B > 0 Then PutLE32(P, 40, Nodes[B].Lba);
End;

Procedure GenClose;
Var R : LongInt;
Begin
  If GOpen >= 0 Then
  Begin
    Close(GFile);
    R := IOResult;
  End;
  GOpen := -1;
End;

{ Un secteur hors des donnees des fichiers }
Procedure Gen1(S : LongInt; P : PBytes);
Var I, Lo, Hi, M, D : LongInt; V : String;
Begin
  FillChar(P^, SecSz, 0);
  If S < 16 Then Exit;
  If S = 16 Then VolDesc(False, P)
  Else If S = LbaBR Then
  Begin
    P^[0] := 0;
    PutA(P, 1, 5, 'CD001');
    P^[6] := 1;
    V := 'EL TORITO SPECIFICATION';
    For I := 1 To Length(V) Do P^[6 + I] := Ord(V[I]);
    PutLE32(P, 71, LbaCat);
  End
  Else If S = LbaSVD Then VolDesc(True, P)
  Else If S = LbaTerm Then
  Begin
    P^[0] := 255;
    PutA(P, 1, 5, 'CD001');
    P^[6] := 1;
  End
  Else If S = LbaCat Then CatSector(P)
  Else If (S >= LbaPtL) And (S < LbaPtL + PtSecsI) Then PtSector(S - LbaPtL, False, False, P)
  Else If (S >= LbaPtM) And (S < LbaPtM + PtSecsI) Then PtSector(S - LbaPtM, False, True, P)
  Else If OJoliet And (S >= LbaJPtL) And (S < LbaJPtL + PtSecsJ) Then PtSector(S - LbaJPtL, True, False, P)
  Else If OJoliet And (S >= LbaJPtM) And (S < LbaJPtM + PtSecsJ) Then PtSector(S - LbaJPtM, True, True, P)
  Else If (S >= DirIStart) And (S < DirJStart) Then
  Begin
    { repertoire ISO : recherche dichotomique (extents croissants) }
    Lo := 0; Hi := NDir - 1;
    While Lo < Hi Do
    Begin
      M := (Lo + Hi + 1) Div 2;
      If Nodes[DirI[M]].Lba <= S Then Lo := M Else Hi := M - 1;
    End;
    D := DirI[Lo];
    DirSector(D, S - Nodes[D].Lba, False, P);
  End
  Else If OJoliet And (S >= DirJStart) And (S < FileStart) Then
  Begin
    Lo := 0; Hi := NDir - 1;
    While Lo < Hi Do
    Begin
      M := (Lo + Hi + 1) Div 2;
      If Nodes[DirJ[M]].JLba <= S Then Lo := M Else Hi := M - 1;
    End;
    D := DirJ[Lo];
    DirSector(D, S - Nodes[D].JLba, True, P);
  End;
End;

{ N secteurs a partir de Lba dans Buf ; faux (GErr) si un fichier source
  ne peut pas etre lu }
Function GenSectors(Lba, N : LongInt; Buf : PBytes) : Boolean;
Var S, Done, Lo, Hi, M, F, K, Want, Off, Got, R : LongInt; P : PBytes;
Begin
  GenSectors := False;
  Done := 0;
  While Done < N Do
  Begin
    S := Lba + Done;
    P := @Buf^[Done * SecSz];
    If (S >= FileStart) And (NFileL > 0) And (S < ImgTotal) Then
    Begin
      Lo := 0; Hi := NFileL - 1;
      While Lo < Hi Do
      Begin
        M := (Lo + Hi + 1) Div 2;
        If Nodes[FileL[M]].Lba <= S Then Lo := M Else Hi := M - 1;
      End;
      F := FileL[Lo];
      If (S >= Nodes[F].Lba) And (S < Nodes[F].Lba + Nodes[F].Secs) Then
      Begin
        K := MinL(N - Done, Nodes[F].Lba + Nodes[F].Secs - S);
        FillChar(P^, K * SecSz, 0);
        If GOpen <> F Then
        Begin
          GenClose;
          FileMode := 0;
          Assign(GFile, Nodes[F].Src);
          Reset(GFile, 1);
          FileMode := 2;
          If IOResult <> 0 Then
          Begin
            GErr := 'impossible d''ouvrir ' + Nodes[F].Src;
            Exit;
          End;
          GOpen := F;
          GPos := 0;
        End;
        Off := (S - Nodes[F].Lba) * SecSz;
        Want := MinL(K * SecSz, Nodes[F].Size - Off);
        If Want > 0 Then
        Begin
          If GPos <> Off Then
          Begin
            Seek(GFile, Off);
            GPos := Off;
          End;
          Got := 0;
          BlockRead(GFile, P^, Want, Got);
          R := IOResult;
          If R <> 0 Then
          Begin
            GErr := 'erreur de lecture de ' + Nodes[F].Src;
            GenClose;
            Exit;
          End;
          GPos := GPos + Got;
          { fichier raccourci depuis l'ajout : complete de zeros }
          If Got < Want Then GPos := -1;
        End;
        Done := Done + K;
        Continue;
      End;
    End;
    Gen1(S, P);
    Inc(Done);
  End;
  GenSectors := True;
End;

{ Verifications avant de fabriquer l'image ; rend '' ou le probleme.
  Le resultat n'est affecte qu'a la fin (variable R) : OS2PC range le
  resultat d'une fonction String dans un anneau de 256 tampons, que les
  milliers de concatenations de la boucle (FindInfo) recouvriraient. }
Function ProjectCheck : String;
Var I, B, Sz, Dt : LongInt; D : Boolean; LN, R : String;
Begin
  R := '';
  If PrjType = PT_AUDIO Then
  Begin
    If NNode <= 1 Then R := 'Le CD audio ne contient aucune piste.'
    Else If NNode - 1 > 99 Then R := 'Un CD audio a 99 pistes au plus.';
    ProjectCheck := R;
    Exit;
  End;
  If NNode <= 1 Then
    R := 'Le projet est vide : ajoutez des fichiers ou des dossiers.'
  Else If OBoot Then
  Begin
    B := BootNode;
    If B < 0 Then
      R := 'Disque amor'#135'able : choisissez l''image d''amorce (Projet, Propri'#130't'#130's du disque).'
    Else If (BootEmu = 1) And (Nodes[B].Size <> 1228800) Or (BootEmu = 2) And (Nodes[B].Size <> 1474560) Or
       (BootEmu = 3) And (Nodes[B].Size <> 2949120) Then
      R := 'L''image d''amorce n''a pas la taille de la disquette '#130'mul'#130'e (' + SizeText(Nodes[B].Size) + ').';
  End;
  If R = '' Then
    For I := 1 To NNode - 1 Do
      If (Nodes[I].Kind = NK_FILE) And (Nodes[I].Src <> '') Then
        If Not FindInfo(Nodes[I].Src, Sz, Dt, D, LN) Then
        Begin
          R := 'Fichier introuvable : ' + Nodes[I].Src;
          Break;
        End
        Else If Sz <> Nodes[I].Size Then
        Begin
          Nodes[I].Size := Sz;
          Nodes[I].FDate := Dt;
        End;
  ProjectCheck := R;
End;

{ ---- CD audio : secteurs de 2352 octets convertis a la volee ---- }

Var
  AFile : File;
  AOpen : LongInt;          { piste ouverte (-1 : aucune) }
  ANext : LongInt;          { prochain secteur attendu dans la piste }
  APosIn : Double;          { position (echantillons source) de la conversion }
  AInBuf : Array[0..16383] Of Byte;
  AInFirst, AInCnt : LongInt;   { echantillons source dans AInBuf }

Procedure AuClose;
Var R : LongInt;
Begin
  If AOpen >= 0 Then
  Begin
    Close(AFile);
    R := IOResult;
  End;
  AOpen := -1;
End;

{ Echantillon source K (canal C) en 16 bits signes }
Function AuSample(T, K, C : LongInt) : LongInt;
Var Fr, Need, Got, B, O, V, R : LongInt;
Begin
  AuSample := 0;
  Fr := Nodes[T].WCh * (Nodes[T].WBits Div 8);
  If (K < 0) Or (K >= Nodes[T].WLen Div Fr) Then Exit;
  If (K < AInFirst) Or (K >= AInFirst + AInCnt) Then
  Begin
    Need := SizeOf(AInBuf) Div Fr;
    Seek(AFile, Nodes[T].WOff + K * Fr);
    Got := 0;
    BlockRead(AFile, AInBuf, MinL(Need * Fr, Nodes[T].WLen - K * Fr), Got);
    R := IOResult;
    AInFirst := K;
    AInCnt := Got Div Fr;
    If AInCnt <= 0 Then Exit;
  End;
  If C >= Nodes[T].WCh Then C := Nodes[T].WCh - 1;
  B := Nodes[T].WBits Div 8;
  O := (K - AInFirst) * Fr + C * B;
  Case B Of
    1 : V := (AInBuf[O] - 128) * 256;
    2 : Begin
          V := AInBuf[O] Or (AInBuf[O + 1] Shl 8);
          If V >= 32768 Then V := V - 65536;
        End;
  Else
    Begin
      V := AInBuf[O + 1] Or (AInBuf[O + 2] Shl 8);
      If V >= 32768 Then V := V - 65536;
    End;
  End;
  AuSample := V;
End;

{ N secteurs audio de la piste T a partir du secteur K de la piste }
Function AuSectors(T, K, N : LongInt; Buf : PBytes) : Boolean;
Var Total, Want, Got, Off, I, Smp, C, V, A, B, R, FIn, NIn : LongInt; Pos1, Fr0 : Double;
Begin
  AuSectors := False;
  FillChar(Buf^, N * AuSz, 0);
  If AOpen <> T Then
  Begin
    AuClose;
    FileMode := 0;
    Assign(AFile, Nodes[T].Src);
    Reset(AFile, 1);
    FileMode := 2;
    If IOResult <> 0 Then
    Begin
      GErr := 'impossible d''ouvrir ' + Nodes[T].Src;
      Exit;
    End;
    AOpen := T;
    AInFirst := 0; AInCnt := 0;
  End;
  Off := K * AuSz;
  If WavNative(T) Then
  Begin
    { 44,1 kHz 16 bits stereo : copie }
    Want := MinL(N * AuSz, Nodes[T].WLen - Off);
    If Want > 0 Then
    Begin
      Seek(AFile, Nodes[T].WOff + Off);
      Got := 0;
      BlockRead(AFile, Buf^, Want, Got);
      R := IOResult;
      If R <> 0 Then
      Begin
        GErr := 'erreur de lecture de ' + Nodes[T].Src;
        Exit;
      End;
    End;
    AuSectors := True;
    Exit;
  End;
  { conversion : interpolation lineaire vers 44100 Hz stereo 16 bits }
  FIn := Nodes[T].WCh * (Nodes[T].WBits Div 8);
  NIn := Nodes[T].WLen Div FIn;
  For I := 0 To N * (AuSz Div 4) - 1 Do
  Begin
    Smp := (Off Div 4) + I;
    Pos1 := Smp * (Nodes[T].WRate / 44100.0);
    A := Trunc(Pos1);
    If A >= NIn Then Break;
    Fr0 := Pos1 - A;
    For C := 0 To 1 Do
    Begin
      V := AuSample(T, A, C);
      If (Fr0 > 0.0001) And (A + 1 < NIn) Then
      Begin
        B := AuSample(T, A + 1, C);
        V := V + Round((B - V) * Fr0);
      End;
      If V > 32767 Then V := 32767;
      If V < -32768 Then V := -32768;
      Buf^[I * 4 + C * 2] := V And 255;
      Buf^[I * 4 + C * 2 + 1] := (V Shr 8) And 255;
    End;
  End;
  AuSectors := True;
End;

{ Secteurs audio du disque (pistes bout a bout, sans les pauses) }
Function AudioTotal : LongInt;
Var I, T : LongInt;
Begin
  T := 0;
  For I := 1 To NNode - 1 Do
    If Nodes[I].Kind = NK_WAV Then T := T + Nodes[I].ASecs;
  AudioTotal := T;
End;

{ ==================================================================== }
{ Travaux du fil d'execution : gravure, image, copie, effacement       }
{ ==================================================================== }

Const
  JK_BURN   = 1;      { graver (projet, image ISO ou disque source) }
  JK_ISO    = 2;      { creer une image ISO (projet de donnees) }
  JK_COPY   = 3;      { copier un disque dans une image }
  JK_BLANK  = 4;      { effacer un disque reinscriptible }
  JK_BINCUE = 5;      { creer une image BIN/CUE (CD audio) }
  JS_IDLE = 0; JS_RUN = 1; JS_OK = 2; JS_FAIL = 3; JS_STOP = 4;
  SK_PRJ = 1; SK_FILE = 2; SK_DISC = 3; SK_AUDIO = 4;
  MaxStep = 8;

Type
  TDisc = Record
    Prof, Status, LastSess, Sessions, LastTrack, TrackNo, BgFmt : LongInt;
    Erasable, NwaOk, InfoOk : Boolean;
    Nwa, Free, Cap, LeadOut : LongInt;
  End;

Var
  JKind, JState, JStep, JNSteps : LongInt;
  JStepName : Array[0..MaxStep - 1] Of String[52];
  JStepSt   : Array[0..MaxStep - 1] Of LongInt;   { 0 a faire, 1 faite, 2 erreur, 3 sautee }
  JW        : Array[0..MaxStep - 1] Of LongInt;   { poids des etapes }
  JCur, JMax, JUnit : LongInt;   { avancement de l'etape (unites de JUnit octets) }
  JT0, JStepT0 : LongInt;
  JErr      : String;
  JStop     : Boolean;
  JBufPct   : LongInt;
  JTitle    : String;
  JResult   : String;
  JIsDvd    : Boolean;
  { parametres du travail }
  JDrv, JSrcDrv, JSrcKind, JMode, JSpeed : LongInt;
  JSim, JVerify, JFinal, JEject, JFull : Boolean;
  JFile     : String;     { image lue ou ecrite }
  JTotal    : LongInt;    { secteurs de l'image }
  JWritten  : LongInt;
  JImg      : File;
  JImgOpen  : Boolean;
  JMethod   : String;
  Disc      : TDisc;
  WBuf, VBuf : Array[0..65535] Of Byte;
  PBuf, SBuf : Array[0..255] Of Byte;
  LastYield : LongInt;
  AnWait    : LongInt;   { attente du lecteur dans Analyze (ms) }
  JQuiet    : Boolean;   { examen depuis la fenetre : erreurs sans journal }

Procedure Yield;
Begin
  If MsCount - LastYield >= 20 Then
  Begin
    DosSleep(0);
    LastYield := MsCount;
  End;
End;

Procedure JLog(S : String);
Begin
  LogAdd('[' + TimeText(MsCount - JT0) + '] ' + S);
End;

Procedure StepBegin(I, Max, Unit0 : LongInt);
Begin
  JStep := I;
  JCur := 0; JMax := Max; JUnit := Unit0;
  JStepT0 := MsCount;
  JLog(JStepName[I] + '...');
End;

Procedure StepEnd(I : LongInt);
Begin
  JStepSt[I] := 1;
  JCur := JMax;
End;

Procedure StepSkip(I : LongInt);
Begin
  JStepSt[I] := 3;
End;

Function JFail(S : String) : Boolean;
Begin
  If JErr = '' Then JErr := S;
  If JQuiet Then
  Begin
    JFail := False;
    Exit;
  End;
  JLog('Erreur : ' + S);
  If (JStep >= 0) And (JStep < MaxStep) Then JStepSt[JStep] := 2;
  JFail := False;
End;

{ Attendre que le lecteur soit pret (fin d'une operation lancee avec
  IMMED : effacement, fermeture, vidage du cache) ; avancement lu dans
  le sense (cle 2, ASC 04h) }
Function WaitReady(D, MaxMs : LongInt; Prog : Boolean) : Boolean;
Var T0, NoAns : LongInt;
Begin
  WaitReady := False;
  T0 := MsCount;
  NoAns := 0;
  Repeat
    If MmcTur(D) Then
    Begin
      WaitReady := True;
      Exit;
    End;
    If LastRc = 99 Then
    Begin
      JFail(SenseText);
      Exit;
    End;
    If LastRc <> 1 Then
    Begin
      Inc(NoAns);
      If NoAns > 20 Then
      Begin
        JFail(SenseText);
        Exit;
      End;
    End
    Else If (LastKey = 2) And (LastAsc = $3A) Then
    Begin
      JFail('aucun disque dans le lecteur');
      Exit;
    End
    Else If (LastKey = 2) And (LastAsc = $04) Then
    Begin
      If Prog And ((SenseB[15] And $80) <> 0) Then
      Begin
        JMax := 65536; JUnit := 0;
        JCur := BE16(@SenseB, 16);
      End;
    End
    Else If (LastKey <> 6) And (LastKey <> 2) And (LastKey <> 0) Then
    Begin
      JFail(SenseText);
      Exit;
    End;
    DosSleep(250);
  Until MsCount - T0 > MaxMs;
  JFail('le lecteur n''est pas pr'#136't apr'#138's ' + IStr(MaxMs Div 1000) + ' s');
End;

{ Etat du disque insere dans le lecteur D }
Function Analyze(D : LongInt; Var Di : TDisc) : Boolean;
Var M, S, F : LongInt;
Begin
  Analyze := False;
  FillChar(Di, SizeOf(Di), 0);
  Di.Prof := -1; Di.Status := -1;
  If Not WaitReady(D, AnWait, False) Then Exit;
  Di.Prof := MmcProfile(D);
  If MmcDiscInfo(D, @PBuf) Then
  Begin
    Di.InfoOk := True;
    Di.Status := PBuf[2] And 3;
    Di.LastSess := (PBuf[2] Shr 2) And 3;
    Di.Erasable := (PBuf[2] And $10) <> 0;
    Di.Sessions := PBuf[4] Or (PBuf[9] Shl 8);
    Di.LastTrack := PBuf[6] Or (PBuf[11] Shl 8);
    Di.BgFmt := PBuf[7] And 3;
    M := PBuf[21]; S := PBuf[22]; F := PBuf[23];
    If (M < 100) And (S < 60) And (F < 75) And ((M Or S Or F) <> 0) Then
      Di.LeadOut := (M * 60 + S) * 75 + F - 150;
    If Di.LastTrack > 0 Then
      If MmcTrackInfo(D, Di.LastTrack, @SBuf) Then
      Begin
        Di.TrackNo := SBuf[2] Or (SBuf[32] Shl 8);
        Di.NwaOk := (SBuf[7] And 1) <> 0;
        Di.Nwa := BE32(@SBuf, 12);
        Di.Free := BE32(@SBuf, 16);
      End;
  End;
  If Di.Status <> 0 Then Di.Cap := MmcCapacity(D);
  If Di.Prof < 0 Then
  Begin
    { lecteur sans GET CONFIGURATION : CD (inscriptible si vierge) }
    If Di.Status = 0 Then
    Begin
      If Di.Erasable Then Di.Prof := $0A Else Di.Prof := $09;
    End
    Else Di.Prof := $08;
  End;
  Analyze := True;
End;

Function StatusText(S : LongInt) : String;
Begin
  Case S Of
    0 : StatusText := 'vierge';
    1 : StatusText := 'ouvert (sessions ajoutables)';
    2 : StatusText := 'ferm'#130' (finalis'#130')';
    3 : StatusText := 'autre (acc'#138's direct)';
  Else
    StatusText := 'inconnu';
  End;
End;

{ Vitesse "x" -> Ko/s }
Function SpeedKbs(X : LongInt; Dvd : Boolean) : LongInt;
Begin
  If X <= 0 Then SpeedKbs := 0
  Else If Dvd Then SpeedKbs := X * 1385
  Else SpeedKbs := (X * 1764 + 5) Div 10;
End;

{ Page 05h (Write Parameters) : MODE SENSE puis MODE SELECT }
Function WriteParams(D, WType, TMode, DBlock, Multi : LongInt; Test : Boolean) : Boolean;
Var Bd, K, PL, Try0 : LongInt;
Begin
  WriteParams := False;
  If Not MmcModeSense(D, 5, LongInt(@PBuf), 128) Then
  Begin
    JFail('lecture de la page des param'#138'tres d'''#130'criture (MODE SENSE 05h) : ' + SenseText);
    Exit;
  End;
  Bd := BE16(@PBuf, 6);
  K := 8 + Bd;
  PL := PBuf[K + 1] + 2;
  If ((PBuf[K] And $3F) <> 5) Or (PL < 16) Or (K + PL > 128) Then
  Begin
    JFail('page 05h invalide');
    Exit;
  End;
  For Try0 := 0 To 1 Do
  Begin
    FillChar(SBuf, SizeOf(SBuf), 0);
    Move(PBuf[K], SBuf[8], PL);
    SBuf[8] := SBuf[8] And $3F;
    SBuf[10] := WType And 15;
    If Try0 = 0 Then SBuf[10] := SBuf[10] Or $40;     { BUFE }
    If Test Then SBuf[10] := SBuf[10] Or $10;          { Test Write : simulation }
    SBuf[11] := ((Multi And 3) Shl 6) Or (TMode And 15);
    SBuf[12] := DBlock And 15;
    SBuf[13] := 0; SBuf[15] := 0; SBuf[16] := 0;
    SBuf[18] := 0; SBuf[19] := 0; SBuf[20] := 0; SBuf[21] := 0;
    SBuf[22] := 0; SBuf[23] := 150;                    { pause audio : 2 s }
    CdbClear;
    Cdb[0] := $55; Cdb[1] := $10;
    Cdb[7] := ((8 + PL) Shr 8) And 255; Cdb[8] := (8 + PL) And 255;
    If Mmc(D, 2, LongInt(@SBuf), 8 + PL, 5000) Then
    Begin
      If Try0 = 0 Then JLog('Protection contre la rupture du flux (BUFE) activ'#130'e.')
      Else JLog('Le graveur refuse BUFE : gravure sans protection contre la rupture du flux.');
      WriteParams := True;
      Exit;
    End;
    If LastKey <> 5 Then Break;
  End;
  JFail('param'#138'tres d'''#130'criture refus'#130's (MODE SELECT 05h) : ' + SenseText);
End;

{ WRITE(10) de N blocs de Bs octets a l'adresse Lba ; attend quand le
  tampon du graveur est plein }
Function WriteBlocks(D, Lba, N, Bs : LongInt; Buf : LongInt) : Boolean;
Var T0 : LongInt;
Begin
  WriteBlocks := False;
  T0 := MsCount;
  Repeat
    CdbClear;
    Cdb[0] := $2A;
    PutBE32(@Cdb, 2, Lba);
    Cdb[7] := (N Shr 8) And 255; Cdb[8] := N And 255;
    If Mmc(D, 2, Buf, N * Bs, 30000) Then
    Begin
      WriteBlocks := True;
      Exit;
    End;
    If Not ((LastRc = 1) And (LastKey = 2) And (LastAsc = 4) And ((LastAscq = 7) Or (LastAscq = 8))) Then
    Begin
      JFail(#130'criture refus'#130'e au secteur ' + IStr(Lba) + ' : ' + SenseText);
      Exit;
    End;
    DosSleep(20);
  Until MsCount - T0 > 60000;
  JFail('le graveur ne lib'#138're pas son tampon (secteur ' + IStr(Lba) + ')');
End;

Function SyncCache(D : LongInt) : Boolean;
Begin
  SyncCache := False;
  CdbClear;
  Cdb[0] := $35; Cdb[1] := 2;                  { IMMED }
  If Not Mmc(D, 0, 0, 0, 60000) Then
    If Not ((LastRc = 1) And (LastKey = 2) And (LastAsc = 4)) Then
    Begin
      JFail('vidage du tampon (SYNCHRONIZE CACHE) : ' + SenseText);
      Exit;
    End;
  SyncCache := WaitReady(D, 30 * 60000, False);
End;

{ CLOSE TRACK/SESSION : fonction F (1 piste, 2 session, 5 finaliser un
  DVD+R), numero N }
Function CloseTS(D, F, N : LongInt) : Boolean;
Begin
  CloseTS := False;
  CdbClear;
  Cdb[0] := $5B; Cdb[1] := 1; Cdb[2] := F And 7;
  Cdb[4] := (N Shr 8) And 255; Cdb[5] := N And 255;
  If Not Mmc(D, 0, 0, 0, 60000) Then
    If Not ((LastRc = 1) And (LastKey = 2) And (LastAsc = 4)) Then
    Begin
      JFail('fermeture (CLOSE TRACK/SESSION ' + IStr(F) + ') : ' + SenseText);
      Exit;
    End;
  CloseTS := WaitReady(D, 30 * 60000, True);
End;

{ Position MSF d'une adresse (cue sheet : 75 trames par seconde, +2 s) }
Procedure PutMsf(P : PBytes; O, Lba : LongInt);
Var F : LongInt;
Begin
  F := Lba + 150;
  P^[O] := F Div 4500; P^[O + 1] := (F Div 75) Mod 60; P^[O + 2] := F Mod 75;
End;

Function Bcd(V : LongInt) : LongInt;
Begin
  Bcd := ((V Div 10) Shl 4) Or (V Mod 10);
End;

Procedure CueAdd(Var N : LongInt; Ctl, Tno, Idx, Form, Lba : LongInt);
Var O : LongInt;
Begin
  O := N * 8;
  SBuf[O] := Ctl; SBuf[O + 1] := Tno; SBuf[O + 2] := Idx; SBuf[O + 3] := Form; SBuf[O + 4] := 0;
  If Lba = -999999 Then
  Begin
    SBuf[O + 5] := 0; SBuf[O + 6] := 0; SBuf[O + 7] := 0;
  End
  Else PutMsf(@SBuf, O + 5, Lba);
  Inc(N);
End;

Function SendCue(D, N : LongInt) : Boolean;
Begin
  CdbClear;
  Cdb[0] := $5D;
  Cdb[6] := ((N * 8) Shr 16) And 255; Cdb[7] := ((N * 8) Shr 8) And 255; Cdb[8] := (N * 8) And 255;
  SendCue := Mmc(D, 2, LongInt(@SBuf), N * 8, 10000);
  If LastRc <> 0 Then JFail('cue sheet refus'#130'e (SEND CUE SHEET) : ' + SenseText);
End;

{ ---- sources de donnees ---- }

Function SrcOpen : Boolean;
Var R : LongInt; Sz : LongInt;
Begin
  SrcOpen := False;
  GOpen := -1; AOpen := -1;
  JImgOpen := False;
  Case JSrcKind Of
    SK_PRJ :
      Begin
        IsoStamp := NowDos;
        JTotal := Layout;
      End;
    SK_FILE :
      Begin
        FileMode := 0;
        Assign(JImg, JFile);
        Reset(JImg, 1);
        FileMode := 2;
        If IOResult <> 0 Then
        Begin
          JFail('impossible d''ouvrir l''image ' + JFile);
          Exit;
        End;
        JImgOpen := True;
        Sz := FileSize(JImg);
        R := IOResult;
        JTotal := (Sz + SecSz - 1) Div SecSz;
        If (Sz Mod SecSz) <> 0 Then JLog('Attention : la taille de l''image n''est pas un multiple de 2048 octets.');
      End;
    SK_DISC :
      Begin
        JTotal := MmcCapacity(JSrcDrv);
        If JTotal <= 0 Then
        Begin
          JFail('capacit'#130' du disque source illisible : ' + SenseText);
          Exit;
        End;
      End;
    SK_AUDIO :
      JTotal := AudioTotal;
  End;
  SrcOpen := True;
End;

Procedure SrcClose;
Var R : LongInt;
Begin
  GenClose;
  AuClose;
  If JImgOpen Then
  Begin
    Close(JImg);
    R := IOResult;
    JImgOpen := False;
  End;
End;

{ N secteurs de donnees de la source a partir de Lba }
Function SrcRead(Lba, N : LongInt; Buf : PBytes) : Boolean;
Var Got, R, T : LongInt;
Begin
  SrcRead := False;
  Case JSrcKind Of
    SK_PRJ :
      If Not GenSectors(Lba, N, Buf) Then
      Begin
        JFail(GErr);
        Exit;
      End;
    SK_FILE :
      Begin
        FillChar(Buf^, N * SecSz, 0);
        Seek(JImg, Lba * SecSz);
        Got := 0;
        BlockRead(JImg, Buf^, N * SecSz, Got);
        R := IOResult;
        If R <> 0 Then
        Begin
          JFail('erreur de lecture de l''image (secteur ' + IStr(Lba) + ')');
          Exit;
        End;
      End;
    SK_DISC :
      Begin
        For T := 1 To 3 Do
          If MmcRead(JSrcDrv, Lba, N, LongInt(Buf)) Then
          Begin
            SrcRead := True;
            Exit;
          End;
        JFail('lecture du disque source impossible au secteur ' + IStr(Lba) + ' : ' + SenseText);
        Exit;
      End;
  End;
  SrcRead := True;
End;

{ ---- gravure ---- }

Function MediaClass(P : LongInt) : LongInt;
{ 1 CD inscriptible, 2 DVD-R/-RW sequentiel, 3 DVD+R, 4 acces direct
  (DVD+RW, DVD-RW en ecrasement, DVD-RAM), 0 non inscriptible }
Begin
  Case P Of
    $09, $0A : MediaClass := 1;
    $11, $14, $15, $16 : MediaClass := 2;
    $1B, $2B : MediaClass := 3;
    $12, $13, $1A, $2A : MediaClass := 4;
  Else
    MediaClass := 0;
  End;
End;

{ FORMAT UNIT d'un DVD+RW neuf (type 26h, en arriere-plan) }
Function FormatPlusRW(D : LongInt) : Boolean;
Var L, K, Blk, Ty : LongInt;
Begin
  FormatPlusRW := True;
  CdbClear;
  Cdb[0] := $23; Cdb[7] := 0; Cdb[8] := $FC;
  FillChar(PBuf, SizeOf(PBuf), 0);
  If Not Mmc(D, 1, LongInt(@PBuf), $FC, 5000) Then Exit;
  L := PBuf[3];
  If (PBuf[8] And 3) = 2 Then Exit;          { deja formate }
  Blk := -1;
  K := 12;
  While K + 8 <= 4 + L Do
  Begin
    Ty := PBuf[K + 4] Shr 2;
    If Ty = $26 Then Blk := BE32(@PBuf, K);
    K := K + 8;
  End;
  If Blk <= 0 Then Blk := BE32(@PBuf, 4);
  JLog('Formatage du DVD+RW neuf (en arri'#138're-plan)...');
  FillChar(SBuf, 12, 0);
  SBuf[1] := $02; SBuf[3] := 8;
  PutBE32(@SBuf, 4, Blk);
  SBuf[8] := $26 Shl 2;
  CdbClear;
  Cdb[0] := $04; Cdb[1] := $11;
  If Not Mmc(D, 2, LongInt(@SBuf), 12, 60000) Then
  Begin
    FormatPlusRW := JFail('formatage du DVD+RW refus'#130' : ' + SenseText);
    Exit;
  End;
  FormatPlusRW := WaitReady(D, 10 * 60000, False);
End;

{ Ecrire JTotal secteurs de la source sur le disque du lecteur D a partir
  de l'adresse Start (blocs de Bs octets ; Pre : secteurs de silence ou
  de zeros envoyes avant, pour la pre-pause d'un disque SAO) }
Function WriteStream(D, Start, Pre : LongInt) : Boolean;
Var L, N, LastBuf, P : LongInt;
Begin
  WriteStream := False;
  LastBuf := MsCount;
  { pre-pause (SAO) }
  If Pre > 0 Then
  Begin
    FillChar(WBuf, SizeOf(WBuf), 0);
    L := 0;
    While L < Pre Do
    Begin
      N := MinL(ChunkS, Pre - L);
      If Not WriteBlocks(D, Start + L, N, SecSz, LongInt(@WBuf)) Then Exit;
      L := L + N;
      Yield;
    End;
    Start := Start + Pre;
  End;
  L := 0;
  While L < JTotal Do
  Begin
    If JStop Then Exit;
    N := MinL(ChunkS, JTotal - L);
    If Not SrcRead(L, N, @WBuf) Then Exit;
    If Not WriteBlocks(D, Start + L, N, SecSz, LongInt(@WBuf)) Then Exit;
    L := L + N;
    JCur := L;
    JWritten := L;
    If MsCount - LastBuf > 1000 Then
    Begin
      P := MmcBufFill(D);
      If P >= 0 Then JBufPct := P;
      LastBuf := MsCount;
    End;
    Yield;
  End;
  WriteStream := True;
End;

{ Relire le disque et le comparer a la source }
Function VerifyDisc(D : LongInt) : Boolean;
Var L, N, K, T : LongInt; Ok : Boolean;
Begin
  VerifyDisc := False;
  L := 0;
  While L < JTotal Do
  Begin
    If JStop Then Exit;
    N := MinL(ChunkS, JTotal - L);
    If Not SrcRead(L, N, @WBuf) Then Exit;
    Ok := False;
    For T := 1 To 3 Do
      If Not Ok Then Ok := MmcRead(D, L, N, LongInt(@VBuf));
    If Not Ok Then
    Begin
      JFail('relecture impossible au secteur ' + IStr(L) + ' : ' + SenseText);
      Exit;
    End;
    For K := 0 To N * SecSz - 1 Do
      If WBuf[K] <> VBuf[K] Then
      Begin
        JFail('le disque diff'#138're de l''image au secteur ' + IStr(L + K Div SecSz));
        Exit;
      End;
    L := L + N;
    JCur := L;
    Yield;
  End;
  VerifyDisc := True;
End;

{ Gravure d'une image de donnees (projet, fichier ISO ou disque source) }
Procedure DoBurnData;
Var D, Cl, Multi, WType, Start, Pre, N, Track : LongInt; Ok : Boolean;
Begin
  D := JDrv;
  { 0 : analyse }
  StepBegin(0, 1, 0);
  If Not Analyze(D, Disc) Then Exit;
  Cl := MediaClass(Disc.Prof);
  JIsDvd := ProfIsDVD(Disc.Prof);
  JLog('Support : ' + ProfName(Disc.Prof) + ', ' + StatusText(Disc.Status) + '.');
  If Cl = 0 Then
  Begin
    If Disc.Prof >= $40 Then JFail('les disques Blu-ray ne sont pas pris en charge par cette version')
    Else JFail('le disque ins'#130'r'#130' (' + ProfName(Disc.Prof) + ') n''est pas inscriptible');
    Exit;
  End;
  If (Cl <> 4) And (Disc.Status <> 0) Then
  Begin
    If Disc.Erasable Then JFail('le disque n''est pas vierge : effacez-le d''abord (Graveur, Effacer un disque)')
    Else JFail('le disque n''est pas vierge : ins'#130'rez un disque vierge');
    Exit;
  End;
  If JSim And ((Cl = 3) Or (Cl = 4)) Then
  Begin
    JFail('ce support (' + ProfName(Disc.Prof) + ') ne permet pas la simulation');
    Exit;
  End;
  StepEnd(0);
  { 1 : image }
  StepBegin(1, 1, 0);
  If Not SrcOpen Then Exit;
  JLog('Image : ' + IStr(JTotal) + ' secteurs (' + SecText(JTotal) + ').');
  If (Cl <> 4) And (Disc.Free > 0) And (JTotal > Disc.Free) Then
  Begin
    JFail('l''image (' + SecText(JTotal) + ') d'#130'passe l''espace libre du disque (' + SecText(Disc.Free) + ')');
    Exit;
  End;
  If (Cl = 1) And (Disc.Free = 0) And (Disc.LeadOut > 0) And (JTotal > Disc.LeadOut) Then
  Begin
    JFail('l''image (' + SecText(JTotal) + ') d'#130'passe la capacit'#130' du disque (' + SecText(Disc.LeadOut) + ')');
    Exit;
  End;
  StepEnd(1);
  { 2 : parametres }
  StepBegin(2, 1, 0);
  If MmcSetSpeed(D, SpeedKbs(JSpeed, JIsDvd)) Then
  Begin
    If JSpeed > 0 Then JLog('Vitesse d'''#130'criture : ' + IStr(JSpeed) + 'x.') Else JLog('Vitesse d'''#130'criture : maximale.');
  End
  Else JLog('Vitesse non r'#130'gl'#130'e (' + SenseText + ') : le graveur choisit.');
  If JFinal Then Multi := 0 Else Multi := 3;
  Start := 0; Pre := 0;
  Track := Disc.TrackNo;
  If Track <= 0 Then Track := 1;
  WType := 1;
  Case Cl Of
    1 : Begin
          If JMode = 1 Then
          Begin
            { CD SAO : cue sheet d'une piste de donnees (mode 1) }
            JMethod := 'disque entier (SAO)';
            If Not WriteParams(D, 2, 4, 8, Multi, JSim) Then Exit;
            N := 0;
            CueAdd(N, $41, 0, 0, $14, -999999);
            CueAdd(N, $41, 1, 0, $10, -150);
            CueAdd(N, $41, 1, 1, $10, 0);
            CueAdd(N, $41, $AA, 1, $14, JTotal);
            If Not SendCue(D, N) Then Exit;
            Start := -150; Pre := 150;
          End
          Else
          Begin
            JMethod := 'piste par piste (TAO)';
            If Not WriteParams(D, 1, 4, 8, Multi, JSim) Then Exit;
            If Disc.NwaOk Then Start := Disc.Nwa;
          End;
        End;
    2 : Begin
          If JMode <> 2 Then
          Begin
            JMethod := 'disque entier (DAO)';
            If Not WriteParams(D, 2, 5, 8, Multi, JSim) Then Exit;
            CdbClear;
            Cdb[0] := $53;
            PutBE32(@Cdb, 5, JTotal);
            If Not Mmc(D, 0, 0, 0, 30000) Then
            Begin
              JFail('r'#130'servation de la piste refus'#130'e (RESERVE TRACK) : ' + SenseText);
              Exit;
            End;
          End
          Else
          Begin
            JMethod := 'incr'#130'mentale';
            If Not WriteParams(D, 0, 5, 8, Multi, JSim) Then Exit;
            If Disc.NwaOk Then Start := Disc.Nwa;
          End;
        End;
    3 : Begin
          JMethod := 's'#130'quentielle (DVD+R)';
          If Disc.NwaOk Then Start := Disc.Nwa;
        End;
    4 : Begin
          JMethod := 'acc'#138's direct';
          If Disc.Prof = $1A Then
            If Not FormatPlusRW(D) Then Exit;
        End;
  End;
  JLog('M'#130'thode : ' + JMethod + ', d'#130'but au secteur ' + IStr(Start) + '.');
  If JSim Then JLog('SIMULATION : le laser n'''#130'crit pas sur le disque.');
  StepEnd(2);
  { 3 : ecriture }
  StepBegin(3, JTotal, SecSz);
  If Not WriteStream(D, Start, Pre) Then Exit;
  StepEnd(3);
  JLog(IStr(JTotal) + ' secteurs envoy'#130's au graveur.');
  { 4 : fermeture }
  StepBegin(4, 1, 0);
  If Not SyncCache(D) Then Exit;
  Ok := True;
  Case Cl Of
    1 : If JMode <> 1 Then
        Begin
          Ok := CloseTS(D, 1, Track);
          If Ok Then Ok := CloseTS(D, 2, 0);
        End;
    2 : If JMode = 2 Then
        Begin
          Ok := CloseTS(D, 1, Track);
          If Ok Then Ok := CloseTS(D, 2, 0);
        End;
    3 : Begin
          Ok := CloseTS(D, 1, Track);
          If Ok Then
          Begin
            If JFinal Then Ok := CloseTS(D, 5, 0) Else Ok := CloseTS(D, 2, 0);
          End;
        End;
    4 : If (Disc.Prof = $1A) And ((Disc.BgFmt = 1) Or (Disc.BgFmt = 2)) Then
        Begin
          CdbClear;
          Cdb[0] := $5B; Cdb[1] := 1; Cdb[2] := 2;
          Mmc(D, 0, 0, 0, 60000);
          WaitReady(D, 10 * 60000, True);
          JErr := '';
        End;
  End;
  If Not Ok Then Exit;
  StepEnd(4);
  { 5 : verification }
  If JVerify And Not JSim Then
  Begin
    StepBegin(5, JTotal, SecSz);
    If Not WaitReady(D, 120000, False) Then Exit;
    If Not VerifyDisc(D) Then Exit;
    JLog('V'#130'rification : le disque est identique '#133' l''image.');
    StepEnd(5);
  End
  Else StepSkip(5);
  { 6 : ejection }
  If JEject Then
  Begin
    StepBegin(6, 1, 0);
    If Not MmcEject(D, False) Then JLog('Ejection refus'#130'e : ' + SenseText);
    StepEnd(6);
  End
  Else StepSkip(6);
  If JSim Then JResult := 'La simulation de la gravure a r'#130'ussi : un vrai disque peut '#136'tre grav'#130' avec ces r'#130'glages.'
  Else JResult := 'Le disque a '#130't'#130' grav'#130' (' + SecText(JTotal) + ', ' + JMethod + ').';
  JState := JS_OK;
End;

{ Gravure d'un CD audio : une piste par fichier WAV }
Procedure DoBurnAudio;
Var D, I, T, N, L, Pos0, Total, Start, K, Lb, Tn : LongInt; Ok : Boolean;
Begin
  D := JDrv;
  StepBegin(0, 1, 0);
  If Not Analyze(D, Disc) Then Exit;
  JLog('Support : ' + ProfName(Disc.Prof) + ', ' + StatusText(Disc.Status) + '.');
  If MediaClass(Disc.Prof) <> 1 Then
  Begin
    JFail('un CD audio se grave sur un CD-R ou un CD-RW (disque ins'#130'r'#130' : ' + ProfName(Disc.Prof) + ')');
    Exit;
  End;
  If Disc.Status <> 0 Then
  Begin
    JFail('le CD n''est pas vierge');
    Exit;
  End;
  StepEnd(0);
  StepBegin(1, 1, 0);
  N := 0;
  For I := 1 To NNode - 1 Do
    If Nodes[I].Kind = NK_WAV Then Inc(N);
  Total := AudioTotal + 150 * N;
  JTotal := AudioTotal;
  JLog(IStr(N) + ' piste(s), ' + MsfText(Total) + ' avec les pauses.');
  If (Disc.Free > 0) And (Total > Disc.Free) Then
  Begin
    JFail('les pistes (' + MsfText(Total) + ') d'#130'passent la dur'#130'e du CD (' + MsfText(Disc.Free) + ')');
    Exit;
  End;
  StepEnd(1);
  StepBegin(2, 1, 0);
  If Not MmcSetSpeed(D, SpeedKbs(JSpeed, False)) Then JLog('Vitesse non r'#130'gl'#130'e : ' + SenseText);
  If JMode = 1 Then
  Begin
    JMethod := 'disque entier (SAO)';
    If Not WriteParams(D, 2, 0, 0, 0, JSim) Then Exit;
    L := 0;
    CueAdd(L, $01, 0, 0, $01, -999999);
    Pos0 := 0; Tn := 0;
    For I := 1 To NNode - 1 Do
      If Nodes[I].Kind = NK_WAV Then
      Begin
        Inc(Tn);
        CueAdd(L, $01, Bcd(Tn), 0, $00, Pos0 - 150);
        CueAdd(L, $01, Bcd(Tn), 1, $00, Pos0);
        Pos0 := Pos0 + Nodes[I].ASecs + 150;
      End;
    CueAdd(L, $01, $AA, 1, $01, Pos0 - 150);
    If Not SendCue(D, L) Then Exit;
  End
  Else
  Begin
    JMethod := 'piste par piste (TAO)';
    If Not WriteParams(D, 1, 0, 0, 0, JSim) Then Exit;
  End;
  JLog('M'#130'thode : ' + JMethod + '.');
  If JSim Then JLog('SIMULATION : le laser n'''#130'crit pas sur le disque.');
  StepEnd(2);
  StepBegin(3, Total, AuSz);
  AOpen := -1;
  Pos0 := 0; Tn := 0;
  Start := -150;
  For I := 1 To NNode - 1 Do
    If Nodes[I].Kind = NK_WAV Then
    Begin
      Inc(Tn);
      JLog('Piste ' + IStr(Tn) + ' : ' + Nodes[I].Name + ' (' + MsfText(Nodes[I].ASecs) + ').');
      If JMode <> 1 Then
      Begin
        { TAO : adresse ecrivable de la piste invisible }
        If Tn > 1 Then
          If Not WriteParams(D, 1, 0, 0, 0, JSim) Then Exit;
        If Not Analyze(D, Disc) Then Exit;
        If Disc.NwaOk Then Start := Disc.Nwa Else Start := 0;
        Lb := Start;
      End
      Else
      Begin
        { SAO : pre-pause de 2 s envoyee par l'ordinateur }
        FillChar(WBuf, SizeOf(WBuf), 0);
        K := 0;
        While K < 150 Do
        Begin
          T := MinL(ChunkA, 150 - K);
          If Not WriteBlocks(D, Start + K, T, AuSz, LongInt(@WBuf)) Then Exit;
          K := K + T;
        End;
        Start := Start + 150;
        Lb := Start;
      End;
      K := 0;
      While K < Nodes[I].ASecs Do
      Begin
        If JStop Then Exit;
        T := MinL(ChunkA, Nodes[I].ASecs - K);
        If Not AuSectors(I, K, T, @WBuf) Then
        Begin
          JFail(GErr);
          Exit;
        End;
        If Not WriteBlocks(D, Lb + K, T, AuSz, LongInt(@WBuf)) Then Exit;
        K := K + T;
        JCur := Pos0 + K;
        Yield;
      End;
      Pos0 := Pos0 + Nodes[I].ASecs + 150;
      JCur := Pos0;
      If JMode <> 1 Then
      Begin
        If Not SyncCache(D) Then Exit;
        If Not CloseTS(D, 1, Disc.TrackNo) Then Exit;
      End
      Else Start := Start + Nodes[I].ASecs;
    End;
  AuClose;
  StepEnd(3);
  StepBegin(4, 1, 0);
  If JMode <> 1 Then Ok := CloseTS(D, 2, 0) Else Ok := SyncCache(D);
  If Not Ok Then Exit;
  StepEnd(4);
  StepSkip(5);
  If JEject Then
  Begin
    StepBegin(6, 1, 0);
    MmcEject(D, False);
    StepEnd(6);
  End
  Else StepSkip(6);
  If JSim Then JResult := 'La simulation de la gravure du CD audio a r'#130'ussi.'
  Else JResult := 'Le CD audio a '#130't'#130' grav'#130' (' + IStr(Tn) + ' pistes, ' + MsfText(Total) + ').';
  JState := JS_OK;
End;

{ Image ISO du projet dans un fichier (2 Go au plus) }
Procedure DoMakeIso;
Var F : File; L, N, W, R : LongInt;
Begin
  StepBegin(0, 1, 0);
  JSrcKind := SK_PRJ;
  If Not SrcOpen Then Exit;
  JLog('Image : ' + IStr(JTotal) + ' secteurs (' + SecText(JTotal) + '), ' + IStr(NDir) + ' dossier(s).');
  If JTotal >= 1048576 Then
  Begin
    JFail('l''image d'#130'passe 2 Go, la taille maximale d''un fichier d''OS2-Zero : gravez le projet directement');
    Exit;
  End;
  StepEnd(0);
  StepBegin(1, JTotal, SecSz);
  Assign(F, JFile);
  Rewrite(F, 1);
  If IOResult <> 0 Then
  Begin
    JFail('impossible de cr'#130'er ' + JFile);
    Exit;
  End;
  L := 0;
  While L < JTotal Do
  Begin
    If JStop Then Break;
    N := MinL(ChunkS, JTotal - L);
    If Not SrcRead(L, N, @WBuf) Then Break;
    W := 0;
    BlockWrite(F, WBuf, N * SecSz, W);
    If (IOResult <> 0) Or (W <> N * SecSz) Then
    Begin
      JFail('erreur d'''#130'criture dans ' + JFile + ' (disque plein ?)');
      Break;
    End;
    L := L + N;
    JCur := L;
    Yield;
  End;
  Close(F);
  R := IOResult;
  If L < JTotal Then
  Begin
    Erase(F);
    R := IOResult;
    Exit;
  End;
  StepEnd(1);
  StepBegin(2, 1, 0);
  StepEnd(2);
  JResult := 'L''image ' + JFile + ' a '#130't'#130' cr'#130#130'e (' + SecText(JTotal) + ').';
  JState := JS_OK;
End;

{ Image BIN/CUE d'un CD audio }
Procedure DoMakeBinCue;
Var F : File; T : Text; I, K, N, W, R, Tn, Pos0 : LongInt; CueN, BinN : String;
Begin
  StepBegin(0, 1, 0);
  JTotal := AudioTotal;
  If JTotal >= 913000 Then
  Begin
    JFail('le fichier BIN d'#130'passerait 2 Go');
    Exit;
  End;
  BinN := JFile;
  CueN := Copy(BinN, 1, Length(BinN) - Length(ExtOf(BinN))) + 'CUE';
  If ExtOf(BinN) = '' Then CueN := BinN + '.CUE';
  StepEnd(0);
  StepBegin(1, JTotal, AuSz);
  Assign(F, BinN);
  Rewrite(F, 1);
  If IOResult <> 0 Then
  Begin
    JFail('impossible de cr'#130'er ' + BinN);
    Exit;
  End;
  Pos0 := 0;
  AOpen := -1;
  For I := 1 To NNode - 1 Do
    If (Nodes[I].Kind = NK_WAV) And (JErr = '') And Not JStop Then
    Begin
      K := 0;
      While (K < Nodes[I].ASecs) And Not JStop Do
      Begin
        N := MinL(ChunkA, Nodes[I].ASecs - K);
        If Not AuSectors(I, K, N, @WBuf) Then
        Begin
          JFail(GErr);
          Break;
        End;
        W := 0;
        BlockWrite(F, WBuf, N * AuSz, W);
        If (IOResult <> 0) Or (W <> N * AuSz) Then
        Begin
          JFail('erreur d'''#130'criture dans ' + BinN);
          Break;
        End;
        K := K + N;
        JCur := Pos0 + K;
        Yield;
      End;
      Pos0 := Pos0 + Nodes[I].ASecs;
    End;
  AuClose;
  Close(F);
  R := IOResult;
  If (JErr <> '') Or JStop Then Exit;
  StepEnd(1);
  StepBegin(2, 1, 0);
  Assign(T, CueN);
  Rewrite(T);
  If IOResult <> 0 Then
  Begin
    JFail('impossible de cr'#130'er ' + CueN);
    Exit;
  End;
  WriteLn(T, 'FILE "', BaseName(BinN), '" BINARY');
  Pos0 := 0; Tn := 0;
  For I := 1 To NNode - 1 Do
    If Nodes[I].Kind = NK_WAV Then
    Begin
      Inc(Tn);
      WriteLn(T, '  TRACK ', I2(Tn), ' AUDIO');
      WriteLn(T, '    TITLE "', Nodes[I].Name, '"');
      If Tn > 1 Then WriteLn(T, '    PREGAP 00:02:00');
      WriteLn(T, '    INDEX 01 ', I2(Pos0 Div 4500), ':', I2((Pos0 Div 75) Mod 60), ':', I2(Pos0 Mod 75));
      Pos0 := Pos0 + Nodes[I].ASecs;
    End;
  Close(T);
  R := IOResult;
  StepEnd(2);
  JResult := 'Image du CD audio cr'#130#130'e : ' + BinN + ' et ' + CueN + ' (' + MsfText(JTotal) + ').';
  JState := JS_OK;
End;

{ Copier un disque de donnees dans une image ISO }
Procedure DoCopy;
Var F : File; L, N, W, R, Cap, VSz, T, K : LongInt; Ok : Boolean; Tb : Array[0..15] Of Byte;
Begin
  StepBegin(0, 1, 0);
  If Not Analyze(JSrcDrv, Disc) Then Exit;
  JLog('Disque source : ' + ProfName(Disc.Prof) + ', ' + StatusText(Disc.Status) + '.');
  { premiere piste : donnees ? (READ TOC) }
  CdbClear;
  Cdb[0] := $43; Cdb[6] := 1; Cdb[8] := 12;
  FillChar(Tb, SizeOf(Tb), 0);
  If Mmc(JSrcDrv, 1, LongInt(@Tb), 12, 5000) Then
    If (Tb[5] And 4) = 0 Then
    Begin
      JFail('le disque source est un CD audio : seule la copie des disques de donn'#130'es est prise en charge');
      Exit;
    End;
  Cap := MmcCapacity(JSrcDrv);
  If Cap <= 0 Then
  Begin
    JFail('capacit'#130' du disque source illisible : ' + SenseText);
    Exit;
  End;
  VSz := 0;
  If MmcRead(JSrcDrv, 16, 1, LongInt(@VBuf)) Then
    If (VBuf[1] = Ord('C')) And (VBuf[2] = Ord('D')) And (VBuf[3] = Ord('0')) Then
      VSz := VBuf[80] Or (VBuf[81] Shl 8) Or (VBuf[82] Shl 16) Or (VBuf[83] Shl 24);
  JLog('Capacit'#130' : ' + IStr(Cap) + ' secteurs ; volume ISO 9660 : ' + IStr(VSz) + ' secteurs.');
  JTotal := Cap;
  If JTotal >= 1048576 Then
  Begin
    JFail('le disque contient plus de 2 Go : une image ne peut pas d'#130'passer 2 Go dans OS2-Zero (copiez directement vers un autre graveur)');
    Exit;
  End;
  StepEnd(0);
  StepBegin(1, JTotal, SecSz);
  Assign(F, JFile);
  Rewrite(F, 1);
  If IOResult <> 0 Then
  Begin
    JFail('impossible de cr'#130'er ' + JFile);
    Exit;
  End;
  L := 0;
  While (L < JTotal) And Not JStop Do
  Begin
    N := MinL(ChunkS, JTotal - L);
    Ok := False;
    For T := 1 To 3 Do
      If Not Ok Then Ok := MmcRead(JSrcDrv, L, N, LongInt(@WBuf));
    If Not Ok Then
    Begin
      { secteur par secteur ; fin de piste illisible (TAO) au-dela du volume }
      K := 0;
      While (K < N) And MmcRead(JSrcDrv, L + K, 1, LongInt(@WBuf[K * SecSz])) Do Inc(K);
      If (VSz > 0) And (L + K >= VSz) Then
      Begin
        JLog('Fin du disque : ' + IStr(JTotal - L - K) + ' secteur(s) de fin de piste illisibles ignor'#130's.');
        N := K;
        JTotal := L + K;
      End
      Else
      Begin
        JFail('secteur ' + IStr(L + K) + ' illisible : ' + SenseText);
        Break;
      End;
    End;
    W := 0;
    If N > 0 Then BlockWrite(F, WBuf, N * SecSz, W);
    If (IOResult <> 0) Or (W <> N * SecSz) Then
    Begin
      JFail('erreur d'''#130'criture dans ' + JFile + ' (disque plein ?)');
      Break;
    End;
    L := L + N;
    JCur := L;
    Yield;
  End;
  Close(F);
  R := IOResult;
  If (JErr <> '') Or JStop Then
  Begin
    Erase(F);
    R := IOResult;
    Exit;
  End;
  StepEnd(1);
  StepBegin(2, 1, 0);
  StepEnd(2);
  JResult := 'Le disque a '#130't'#130' copi'#130' dans ' + JFile + ' (' + IStr(JTotal) + ' secteurs, ' + SecText(JTotal) + ').';
  JState := JS_OK;
End;

{ Effacer un disque reinscriptible }
Procedure DoBlank;
Var D : LongInt;
Begin
  D := JDrv;
  StepBegin(0, 1, 0);
  If Not Analyze(D, Disc) Then Exit;
  JLog('Support : ' + ProfName(Disc.Prof) + ', ' + StatusText(Disc.Status) + '.');
  If (Disc.Prof = $1A) Or (Disc.Prof = $2A) Or (Disc.Prof = $12) Or (Disc.Prof = $43) Then
  Begin
    JFail('ce support (' + ProfName(Disc.Prof) + ') n''a pas besoin d'''#136'tre effac'#130' : il est r'#130#130'crit directement');
    Exit;
  End;
  If Not ((Disc.Prof = $0A) Or (Disc.Prof = $13) Or (Disc.Prof = $14) Or (Disc.Prof = $17) Or
          ((Disc.Prof < 0) And Disc.Erasable)) Then
  Begin
    JFail('le disque ins'#130'r'#130' (' + ProfName(Disc.Prof) + ') n''est pas r'#130'inscriptible');
    Exit;
  End;
  StepEnd(0);
  StepBegin(1, 65536, 0);
  CdbClear;
  Cdb[0] := $A1;
  If JFull Then Cdb[1] := $10 Else Cdb[1] := $11;   { IMMED ; 0 complet, 1 rapide }
  If Not Mmc(D, 0, 0, 0, 60000) Then
    If Not ((LastRc = 1) And (LastKey = 2) And (LastAsc = 4)) Then
    Begin
      JFail('effacement refus'#130' (BLANK) : ' + SenseText);
      Exit;
    End;
  If Not WaitReady(D, 120 * 60000, True) Then Exit;
  StepEnd(1);
  If JEject Then
  Begin
    StepBegin(2, 1, 0);
    MmcEject(D, False);
    StepEnd(2);
  End
  Else StepSkip(2);
  If JFull Then JResult := 'Le disque a '#130't'#130' enti'#138'rement effac'#130'.'
  Else JResult := 'Le disque a '#130't'#130' effac'#130' (effacement rapide).';
  JState := JS_OK;
End;

Function Worker(Arg : LongInt) : LongInt;
Begin
  Worker := 0;
  JT0 := MsCount;
  LastYield := MsCount;
  Case JKind Of
    JK_BURN :
      If JSrcKind = SK_AUDIO Then DoBurnAudio Else DoBurnData;
    JK_ISO : DoMakeIso;
    JK_BINCUE : DoMakeBinCue;
    JK_COPY : DoCopy;
    JK_BLANK : DoBlank;
  End;
  SrcClose;
  If JState <> JS_OK Then
  Begin
    If JStop And (JErr = '') Then
    Begin
      JLog('Travail annul'#130'.');
      JState := JS_STOP;
    End
    Else
    Begin
      If JErr = '' Then JErr := 'erreur inconnue';
      JState := JS_FAIL;
    End;
  End
  Else JLog(JResult);
End;

{ ==================================================================== }
{ Presentation Manager                                                 }
{ ==================================================================== }

Const
  WM_SETFOCUS = $000F; WM_COMMAND = $0020; WM_PAINT = $0023; WM_TIMER = $0024;
  WM_CLOSE = $0029; WM_QUIT = $002A; WM_CONTROL = $0030; WM_VSCROLL = $0031;
  WM_ERASEBACKGROUND = $004F; WM_BUTTON1DOWN = $0071; WM_BUTTON1DBLCLK = $0073;
  WM_BUTTON2DOWN = $0074; WM_CHAR = $007A;
  FCF_TITLEBAR = 1; FCF_SYSMENU = 2; FCF_MINBUTTON = $10; FCF_DLGBORDER = $100; FCF_TASKLIST = $800;
  HWND_DESKTOP = 1; HWND_TOP = 3;
  SWP_SIZE = 1; SWP_MOVE = 2; SWP_ZORDER = 4; SWP_SHOW = 8; SWP_ACTIVATE = $80;
  SV_CXSCREEN = 20; SV_CYSCREEN = 21;
  MIS_TEXT = 1; MIS_SEPARATOR = 4; MIS_SUBMENU = $10;
  MIA_CHECKED = $2000; MIA_DISABLED = $4000; MM_SETITEMATTR = $0192;
  MB_OK = 0; MB_OKCANCEL = 1; MB_YESNO = 4; MB_YESNOCANCEL = 3;
  MB_WARNING = $20; MB_INFORMATION = $30; MB_ERROR = $40; MB_QUERY = $10;
  MB_MOVEABLE = $4000; MBID_OK = 1; MBID_CANCEL = 2; MBID_YES = 6; MBID_NO = 7;
  KC_CHAR = 1; KC_VIRTUALKEY = 2; KC_SHIFT = 8; KC_CTRL = $10; KC_KEYUP = $40;
  VK_TAB = 6; VK_BACKTAB = 7; VK_NEWLINE = 8; VK_ESC = $0F; VK_SPACE = $10;
  VK_PAGEUP = $11; VK_PAGEDOWN = $12; VK_END = $13; VK_HOME = $14;
  VK_LEFT = $15; VK_UP = $16; VK_RIGHT = $17; VK_DOWN = $18;
  VK_INSERT = $1A; VK_DELETE = $1B; VK_ENTER = $1E;
  VK_F1 = $20; VK_F2 = $21; VK_F3 = $22; VK_F5 = $24;
  CLR_WHITE = -2; CLR_BLACK = -1; CLR_BLUE = 1; CLR_RED = 2; CLR_PINK = 3; CLR_GREEN = 4;
  CLR_CYAN = 5; CLR_YELLOW = 6; CLR_DARKGRAY = 8; CLR_DARKBLUE = 9; CLR_DARKRED = 10;
  CLR_DARKPINK = 11; CLR_DARKGREEN = 12; CLR_DARKCYAN = 13; CLR_BROWN = 14; CLR_PALEGRAY = 15;
  WC_COMBOBOX = $FFFF0002; WC_BUTTON = $FFFF0003; WC_STATIC = $FFFF0005;
  WC_ENTRYFIELD = $FFFF0006; WC_LISTBOX = $FFFF0007; WC_SCROLLBAR = $FFFF0008;
  WS_VISIBLE = $80000000; WS_DISABLED = $40000000; WS_TABSTOP = $00020000; WS_GROUP = $00010000;
  BS_PUSHBUTTON = 0; BS_AUTOCHECKBOX = 2; BS_AUTORADIOBUTTON = 4; BS_DEFAULT = $0400;
  CBS_DROPDOWNLIST = 4; SS_TEXT = 1; SBS_VERT = 1;
  DT_CENTER = $0100; DT_RIGHT = $0200; DT_VCENTER = $0400;
  ES_AUTOSCROLL = 4; ES_MARGIN = 8; EM_SETSEL = $0142; EM_SETTEXTLIMIT = $0143;
  BM_QUERYCHECK = $0124; BM_SETCHECK = $0125; BN_CLICKED = 1;
  LM_QUERYITEMCOUNT = $0160; LM_INSERTITEM = $0161; LM_SETTOPINDEX = $0162;
  LM_SELECTITEM = $0164; LM_QUERYSELECTION = $0165; LM_DELETEALL = $016E;
  LN_SELECT = 1; LN_ENTER = 5; CBN_LBSELECT = 3; LS_MULTIPLESEL = 1;
  SBM_SETSCROLLBAR = $01A0; SBM_SETPOS = $01A1; SBM_SETTHUMBSIZE = $01A6;
  SB_LINEUP = 1; SB_LINEDOWN = 2; SB_PAGEUP = 3; SB_PAGEDOWN = 4;
  SB_SLIDERTRACK = 5; SB_SLIDERPOSITION = 6;
  { fenetre principale (zone cliente, coordonnees de haut en bas) }
  CW = 628; CH = 404;
  TrX = 8; TrY = 34; TrW = 464; TrH = 272;   { arbre du projet }
  BtX = 480; BtW = 140;                       { boutons de droite }
  GgY = 336;                                  { jauge }
  BotY = 376;                                 { boutons du bas }
  RowH = 16; HdrH = 18; SbW = 16;
  { identificateurs des controles }
  ID_VOL = 100; ID_TREE = 101; ID_MEDIA = 102; ID_SB = 103;
  ID_ADDF = 110; ID_ADDD = 111; ID_NEWD = 112; ID_REN = 113; ID_DEL = 114;
  ID_UP = 115; ID_DOWN = 116; ID_PROPS = 117;
  ID_BURN = 120; ID_MKIMG = 121; ID_INFO = 122; ID_HELPB = 123;
  { commandes des menus }
  cmNewData = 201; cmNewAudio = 202; cmOpen = 203; cmSave = 204; cmSaveAs = 205; cmQuit = 206;
  cmAddFiles = 211; cmAddDir = 212; cmNewDir = 213; cmRename = 214; cmRemove = 215;
  cmUp = 216; cmDown = 217; cmProps = 218; cmExpand = 219; cmCollapse = 220; cmClear = 221;
  cmBurn = 231; cmMakeImg = 232; cmBurnIso = 233; cmCopy = 234; cmBlank = 235;
  cmInfo = 236; cmEject = 237; cmRescan = 238; cmLog = 239;
  cmSim = 241; cmVerify = 242; cmFinal = 243; cmEjectEnd = 244;
  cmModeAuto = 245; cmModeDao = 246; cmModeTao = 247;
  cmHelp = 251; cmHelpErr = 252; cmHelpKeys = 253; cmAbout = 254;
  SM_FILE = 301; SM_PRJ = 302; SM_BURN = 303; SM_OPT = 304; SM_HELP = 305;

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
Function WinMapWindowPoints(HFrom, HTo, P, N : LongInt) : LongInt; External 'PMWIN';
Function WinStartTimer(Hab, H, Id, Dt : LongInt) : LongInt; External 'PMWIN';
Function WinStopTimer(Hab, H, Id : LongInt) : LongInt; External 'PMWIN';
Function WinSetFocus(HD, H : LongInt) : LongInt; External 'PMWIN';
Function WinQueryFocus(HD : LongInt) : LongInt; External 'PMWIN';
Function WinSetActiveWindow(HD, H : LongInt) : LongInt; External 'PMWIN';
Function WinEnableWindow(H, En : LongInt) : LongInt; External 'PMWIN';
Function WinSetWindowText(H, P : LongInt) : LongInt; External 'PMWIN';
Function WinQueryWindowText(H, Cch, P : LongInt) : LongInt; External 'PMWIN';
Function WinQueryWindowRect(H, P : LongInt) : LongInt; External 'PMWIN';
Function WinAlarm(HD, Typ : LongInt) : LongInt; External 'PMWIN';
Function WinSetPresParam(H, Id, Cb, P : LongInt) : LongInt; External 'PMWIN';

Var
  Hab, Hmq, Frame, Client, MenuH, Dummy, Hps, PH, Tid : LongInt;
  HVol, HTree, HSb, HMedia, HTot : LongInt;
  HBtn : Array[ID_ADDF..ID_HELPB] Of LongInt;
  Running : Boolean;          { un travail est en cours (fil) }
  Filling : Boolean;          { remplissage des listes (notifications ignorees) }
  ModalDepth : LongInt;
  NameZ, NameZ2 : Array[0..1023] Of Byte;
  TxtBuf : Array[0..1023] Of Byte;
  MsgBuf : Array[0..4095] Of Byte;
  MsgLen : LongInt;
  MnTpl : Array[0..4095] Of Byte;
  MnLen, MnCnt, MnSubHdr, MnSubOuter : LongInt;
  Qmsg : Array[0..7] Of LongInt;
  { arbre affiche }
  Vis : Array[0..NMax - 1] Of LongInt;
  VisN, TTop, TSel : LongInt;
  TFocus : Boolean;
  { totaux du projet }
  TotSecs, TotFiles, TotDirs, TotBytes : LongInt;
  TotKb : Double;
  PopH : LongInt;             { menu contextuel }
  BtnType : LongInt;          { type de projet des textes des boutons }
  LastDir : String;           { dernier dossier parcouru }

Procedure PutZ(A : LongInt; S : String);
Var K : LongInt; P : PBytes;
Begin
  P := Pointer(A);
  For K := 1 To Length(S) Do P^[K - 1] := Ord(S[K]);
  P^[Length(S)] := 0;
End;

Function GetZ(A : LongInt) : String;
Var S : String; P : PBytes;
Begin
  S := '';
  P := Pointer(A);
  While (P^[Length(S)] <> 0) And (Length(S) < 255) Do S := S + Chr(P^[Length(S)]);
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

Function Lo16(V : LongInt) : LongInt;
Begin
  Lo16 := V And $FFFF;
End;

Function Hi16(V : LongInt) : LongInt;
Begin
  Hi16 := (V Shr 16) And $FFFF;
End;

Function SLo(V : LongInt) : LongInt;
Var R : LongInt;
Begin
  R := V And $FFFF;
  If R >= $8000 Then R := R - $10000;
  SLo := R;
End;

Function SHi(V : LongInt) : LongInt;
Var R : LongInt;
Begin
  R := (V Shr 16) And $FFFF;
  If R >= $8000 Then R := R - $10000;
  SHi := R;
End;

Procedure S16(P : PBytes; O, V : LongInt);
Begin
  P^[O] := V And 255;
  P^[O + 1] := (V Shr 8) And 255;
End;

Function BoolL(B : Boolean) : LongInt;
Begin
  If B Then BoolL := 1 Else BoolL := 0;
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

Function MShowO(Owner : LongInt; Cap : String; Fl : LongInt) : LongInt;
Begin
  MsgBuf[MsgLen] := 0;
  MShowO := WinMessageBox(HWND_DESKTOP, Owner, LongInt(@MsgBuf), Z2(Cap), 0, Fl Or MB_MOVEABLE);
End;

Function MShow(Cap : String; Fl : LongInt) : LongInt;
Begin
  MShow := MShowO(Frame, Cap, Fl);
End;

Function Ask(Text, Cap : String; Fl : LongInt) : LongInt;
Begin
  MClr;
  MAddS(Text);
  Ask := MShow(Cap, Fl);
End;

Procedure Info(Text : String);
Begin
  Ask(Text, AppName, MB_OK Or MB_INFORMATION);
End;

Procedure Warn(Text : String);
Begin
  Ask(Text, AppName, MB_OK Or MB_WARNING);
End;

Function CtlText(H : LongInt) : String;
Begin
  FillChar(TxtBuf, 260, 0);
  Dummy := WinQueryWindowText(H, 255, LongInt(@TxtBuf));
  CtlText := GetZ(LongInt(@TxtBuf));
End;

Procedure SetText(H : LongInt; S : String);
Begin
  Dummy := WinSetWindowText(H, Z(S));
End;

{ Fond gris (PP_BACKGROUNDCOLORINDEX) : comme dans une boite de dialogue }
Procedure Gray(H : LongInt);
Var C : LongInt;
Begin
  C := CLR_PALEGRAY;
  Dummy := WinSetPresParam(H, 4, 4, LongInt(@C));
End;

{ --- dessin (coordonnees de haut en bas ; PH : hauteur de la fenetre) --- }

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

{ Cadre en creux (champ, liste, jauge) }
Procedure Sunken(X1, Y1, X2, Y2 : LongInt);
Begin
  Edge(X1, Y1, X2, Y2, CLR_DARKGRAY, CLR_WHITE);
  Edge(X1 + 1, Y1 + 1, X2 - 1, Y2 - 1, CLR_BLACK, CLR_PALEGRAY);
End;

Procedure OutTxt(X, Y : LongInt; S : String; Fg, Bg : LongInt);
Var Rc : Array[0..3] Of LongInt;
Begin
  If S = '' Then Exit;
  PutZ(LongInt(@TxtBuf), S);
  Rc[0] := X; Rc[1] := PH - Y - 16; Rc[2] := X + Length(S) * 8; Rc[3] := PH - Y;
  Dummy := WinDrawText(Hps, Length(S), LongInt(@TxtBuf), LongInt(@Rc), Fg, Bg, 0);
End;

{ Texte coupe a W points (fin remplacee par ...) }
Function Fit(S : String; W : LongInt) : String;
Begin
  If Length(S) * 8 > W Then
  Begin
    If W Div 8 > 3 Then S := Copy(S, 1, W Div 8 - 3) + '...'
    Else S := Copy(S, 1, MaxL(W Div 8, 0));
  End;
  Fit := S;
End;

{ Texte aligne a droite sur X2 }
Procedure OutRight(X2, Y : LongInt; S : String; Fg, Bg : LongInt);
Begin
  OutTxt(X2 - Length(S) * 8, Y, S, Fg, Bg);
End;

{ Texte dans une zone de largeur fixe (le reste est efface) }
Procedure OutFix(X, Y, W : LongInt; S : String; Fg : LongInt);
Begin
  S := Fit(S, W);
  FBar(X, Y, X + W - 1, Y + 15, CLR_PALEGRAY);
  OutTxt(X, Y, S, Fg, CLR_PALEGRAY);
End;

{ Cadre de groupe grave a l'OS/2 Warp, avec son titre }
Procedure GroupBox(X, Y, W, H : LongInt; T : String);
Begin
  Edge(X, Y + 8, X + W - 2, Y + H - 2, CLR_DARKGRAY, CLR_DARKGRAY);
  Edge(X + 1, Y + 9, X + W - 1, Y + H - 1, CLR_WHITE, CLR_WHITE);
  FBar(X + 8, Y, X + 16 + Length(T) * 8, Y + 15, CLR_PALEGRAY);
  OutTxt(X + 12, Y, T, CLR_DARKBLUE, CLR_PALEGRAY);
End;

{ Coche verte, croix rouge (erreur), fleche (etape en cours), tiret (sautee) }
Procedure DrawMark(X, Y, Kind : LongInt);
Var I : LongInt;
Begin
  FBar(X, Y, X + 15, Y + 15, CLR_PALEGRAY);
  Case Kind Of
    1 : Begin
          For I := 0 To 3 Do FBar(X + 2 + I, Y + 7 + I, X + 3 + I, Y + 8 + I, CLR_DARKGREEN);
          For I := 0 To 7 Do FBar(X + 6 + I, Y + 10 - I, X + 7 + I, Y + 11 - I, CLR_DARKGREEN);
        End;
    2 : For I := 0 To 9 Do
        Begin
          FBar(X + 3 + I, Y + 3 + I, X + 4 + I, Y + 4 + I, CLR_RED);
          FBar(X + 12 - I, Y + 3 + I, X + 13 - I, Y + 4 + I, CLR_RED);
        End;
    3 : For I := 0 To 5 Do FBar(X + 5 + I, Y + 2 + I, X + 5 + I, Y + 13 - I, CLR_DARKBLUE);
    4 : FBar(X + 4, Y + 7, X + 11, Y + 8, CLR_DARKGRAY);
  End;
End;

{ Barre de progression (bleue a l'OS/2) avec le pourcentage au milieu }
Procedure ProgBar(X, Y, W, H, Pm, C : LongInt; Txt : Boolean);
Var F : LongInt; S : String;
Begin
  If Pm < 0 Then Pm := 0;
  If Pm > 1000 Then Pm := 1000;
  Sunken(X, Y, X + W - 1, Y + H - 1);
  F := ((W - 4) * Pm) Div 1000;
  FBar(X + 2, Y + 2, X + 1 + F, Y + H - 3, C);
  FBar(X + 2 + F, Y + 2, X + W - 3, Y + H - 3, CLR_WHITE);
  If Txt Then
  Begin
    S := IStr(Pm Div 10) + ' %';
    If X + 2 + F > X + (W - Length(S) * 8) Div 2 + Length(S) * 4 Then
      OutTxt(X + (W - Length(S) * 8) Div 2, Y + (H - 16) Div 2, S, CLR_WHITE, C)
    Else OutTxt(X + (W - Length(S) * 8) Div 2, Y + (H - 16) Div 2, S, CLR_BLACK, CLR_WHITE);
  End;
End;

{ --- petites icones (12 x 12) --- }

Procedure IconFolder(X, Y : LongInt; Open : Boolean);
Begin
  FBar(X, Y + 2, X + 5, Y + 3, CLR_BROWN);
  FBar(X, Y + 3, X + 12, Y + 12, CLR_BROWN);
  FBar(X + 1, Y + 4, X + 11, Y + 11, CLR_YELLOW);
  If Open Then FBar(X + 1, Y + 6, X + 11, Y + 6, CLR_BROWN);
End;

Procedure IconFile(X, Y : LongInt; Boot : Boolean);
Begin
  FBar(X + 1, Y, X + 10, Y + 13, CLR_DARKGRAY);
  FBar(X + 2, Y + 1, X + 9, Y + 12, CLR_WHITE);
  FBar(X + 7, Y, X + 10, Y + 3, CLR_PALEGRAY);
  FBar(X + 7, Y + 1, X + 7, Y + 3, CLR_DARKGRAY);
  FBar(X + 7, Y + 3, X + 9, Y + 3, CLR_DARKGRAY);
  If Boot Then FBar(X + 3, Y + 6, X + 8, Y + 10, CLR_RED)
  Else
  Begin
    FBar(X + 3, Y + 5, X + 8, Y + 5, CLR_DARKBLUE);
    FBar(X + 3, Y + 7, X + 8, Y + 7, CLR_DARKBLUE);
    FBar(X + 3, Y + 9, X + 6, Y + 9, CLR_DARKBLUE);
  End;
End;

Procedure IconCat(X, Y : LongInt);
Begin
  FBar(X + 1, Y + 1, X + 11, Y + 12, CLR_DARKGRAY);
  FBar(X + 2, Y + 2, X + 10, Y + 11, CLR_CYAN);
  FBar(X + 4, Y + 4, X + 8, Y + 5, CLR_DARKBLUE);
  FBar(X + 4, Y + 7, X + 8, Y + 8, CLR_DARKBLUE);
End;

{ Disque optique : anneau gris, reflet, trou central }
Procedure IconDisc(X, Y : LongInt);
Begin
  FBar(X + 3, Y, X + 9, Y + 12, CLR_DARKGRAY);
  FBar(X, Y + 3, X + 12, Y + 9, CLR_DARKGRAY);
  FBar(X + 4, Y + 1, X + 8, Y + 11, CLR_PALEGRAY);
  FBar(X + 1, Y + 4, X + 11, Y + 8, CLR_PALEGRAY);
  FBar(X + 2, Y + 2, X + 10, Y + 10, CLR_PALEGRAY);
  FBar(X + 3, Y + 3, X + 5, Y + 5, CLR_CYAN);
  FBar(X + 7, Y + 7, X + 9, Y + 9, CLR_PINK);
  FBar(X + 5, Y + 5, X + 7, Y + 7, CLR_WHITE);
  FBar(X + 6, Y + 6, X + 6, Y + 6, CLR_DARKGRAY);
End;

{ Note de musique (piste audio) }
Procedure IconNote(X, Y : LongInt);
Begin
  FBar(X + 8, Y, X + 9, Y + 9, CLR_DARKBLUE);
  FBar(X + 9, Y, X + 12, Y + 2, CLR_DARKBLUE);
  FBar(X + 4, Y + 8, X + 9, Y + 12, CLR_DARKBLUE);
  FBar(X + 5, Y + 9, X + 7, Y + 11, CLR_BLUE);
End;

{ Grande icone du produit (A propos, boite Graver) : disque 32 x 32 }
Procedure BigDisc(X, Y : LongInt);
Var I, W : LongInt;
Const Prof : Array[0..15] Of Byte = (5, 8, 10, 11, 12, 13, 14, 14, 15, 15, 15, 16, 16, 16, 16, 16);
Begin
  For I := 0 To 15 Do
  Begin
    W := Prof[I];
    FBar(X + 16 - W, Y + I, X + 15 + W, Y + I, CLR_DARKGRAY);
    FBar(X + 16 - W, Y + 31 - I, X + 15 + W, Y + 31 - I, CLR_DARKGRAY);
    If W > 1 Then
    Begin
      FBar(X + 17 - W, Y + I, X + 14 + W, Y + I, CLR_PALEGRAY);
      FBar(X + 17 - W, Y + 31 - I, X + 14 + W, Y + 31 - I, CLR_PALEGRAY);
    End;
  End;
  FBar(X + 6, Y + 8, X + 12, Y + 12, CLR_CYAN);
  FBar(X + 20, Y + 20, X + 26, Y + 24, CLR_PINK);
  FBar(X + 9, Y + 20, X + 12, Y + 25, CLR_YELLOW);
  FBar(X + 12, Y + 12, X + 19, Y + 19, CLR_WHITE);
  FBar(X + 14, Y + 14, X + 17, Y + 17, CLR_DARKGRAY);
  FBar(X + 15, Y + 15, X + 16, Y + 16, CLR_PALEGRAY);
End;

{ --- menus (gabarit de PM) --- }

Procedure MStart;
Begin
  MnLen := 6; MnCnt := 0;
End;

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

Function MDone(Owner : LongInt) : LongInt;
Begin
  S16(@MnTpl, 0, MnLen); S16(@MnTpl, 2, 0); S16(@MnTpl, 4, MnCnt);
  MDone := WinCreateMenu(Owner, LongInt(@MnTpl));
End;

Procedure BuildMenu;
Begin
  MStart;
  MSubBegin(SM_FILE, '~Fichier');
  MAdd(cmNewData, '~Nouveau disque de donn'#130'es'#9'Ctrl+N');
  MAdd(cmNewAudio, 'Nouveau ~CD audio');
  MAdd(0, '');
  MAdd(cmOpen, '~Ouvrir un projet...'#9'Ctrl+O');
  MAdd(cmSave, '~Enregistrer'#9'Ctrl+S');
  MAdd(cmSaveAs, 'Enregistrer ~sous...');
  MAdd(0, '');
  MAdd(cmQuit, '~Quitter'#9'F3');
  MSubEnd;
  MSubBegin(SM_PRJ, '~Projet');
  MAdd(cmAddFiles, '~Ajouter des fichiers...'#9'Inser');
  MAdd(cmAddDir, 'Ajouter un ~dossier...'#9'Ctrl+D');
  MAdd(cmNewDir, '~Nouveau dossier...'#9'Ctrl+R');
  MAdd(0, '');
  MAdd(cmRename, '~Renommer...'#9'F2');
  MAdd(cmRemove, 'Re~tirer'#9'Suppr');
  MAdd(cmUp, '~Monter la piste'#9'Ctrl+Haut');
  MAdd(cmDown, 'D~escendre la piste'#9'Ctrl+Bas');
  MAdd(0, '');
  MAdd(cmExpand, 'D'#130'~plier tout');
  MAdd(cmCollapse, 'Re~plier tout');
  MAdd(cmClear, '~Vider le projet');
  MAdd(0, '');
  MAdd(cmProps, '~Propri'#130't'#130's du disque...'#9'Alt+Entr'#130'e');
  MSubEnd;
  MSubBegin(SM_BURN, '~Graveur');
  MAdd(cmBurn, '~Graver le projet...'#9'Ctrl+G');
  MAdd(cmMakeImg, '~Cr'#130'er une image du projet...'#9'Ctrl+I');
  MAdd(0, '');
  MAdd(cmBurnIso, 'Graver une image ~ISO...');
  MAdd(cmCopy, 'C~opier un disque...');
  MAdd(cmBlank, '~Effacer un disque r'#130'inscriptible...');
  MAdd(0, '');
  MAdd(cmInfo, '~Informations sur le disque...'#9'Ctrl+F');
  MAdd(cmEject, 'E~jecter le disque'#9'Ctrl+E');
  MAdd(cmRescan, '~Actualiser la liste des graveurs'#9'F5');
  MAdd(0, '');
  MAdd(cmLog, '~Journal des op'#130'rations...'#9'Ctrl+J');
  MSubEnd;
  MSubBegin(SM_OPT, '~Options');
  MAdd(cmSim, '~Simulation (le laser n'''#130'crit pas)');
  MAdd(cmVerify, '~V'#130'rifier apr'#138's la gravure');
  MAdd(cmFinal, '~Finaliser le disque');
  MAdd(cmEjectEnd, '~Ejecter '#133' la fin');
  MAdd(0, '');
  MAdd(cmModeAuto, 'M'#130'thode ~automatique');
  MAdd(cmModeDao, '~Disque entier (DAO/SAO)');
  MAdd(cmModeTao, '~Piste par piste (TAO)');
  MSubEnd;
  MSubBegin(SM_HELP, '~Aide');
  MAdd(cmHelp, '~Aide g'#130'n'#130'rale'#9'F1');
  MAdd(cmHelpKeys, 'Aide sur les ~touches');
  MAdd(cmHelpErr, 'Messages du ~graveur');
  MAdd(0, '');
  MAdd(cmAbout, '~Informations sur le produit');
  MSubEnd;
  MenuH := MDone(Frame);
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

{ ==================================================================== }
{ Boites de dialogue (cadre de boite, controles de PM)                  }
{ ==================================================================== }

Const
  MaxDc = 20;
  DK_NONE = 0; DK_BURN = 1; DK_PROPS = 2; DK_INFO = 3; DK_BLANK = 4; DK_COPY = 5; DK_INPUT = 6;
  DK_LOG = 7; DK_HELP = 8; DK_ABOUT = 9;

Var
  DlgFrm, DlgWnd, DlgRes, DlgW, DlgH, DlgKind : LongInt;
  DlgDone : Boolean;
  DCtl : Array[0..MaxDc - 1] Of LongInt;
  DVal : Array[0..MaxDc - 1] Of String;
  DChk : Array[0..MaxDc - 1] Of Boolean;
  DSel : Array[0..MaxDc - 1] Of LongInt;
  DIsEdit, DIsChk, DIsCombo : Array[0..MaxDc - 1] Of Boolean;
  DBrMode : Array[0..MaxDc - 1] Of LongInt;
  DOwner : LongInt;

Function FileBox(Mode, Owner : LongInt; Var Path : String) : Boolean; Forward;
Procedure DlgControl(Id, Code : LongInt); Forward;
Procedure DlgCommand(Id : LongInt); Forward;
Procedure DlgPaint; Forward;

Function DlgCreate(Title : String; W, H : LongInt) : Boolean;
Var Rc : Array[0..3] Of LongInt; Fl, Fw, Fh, K : LongInt;
Begin
  DlgDone := False; DlgRes := 2;
  DlgW := W; DlgH := H;
  For K := 0 To MaxDc - 1 Do
  Begin
    DCtl[K] := 0; DVal[K] := ''; DChk[K] := False; DSel[K] := -1;
    DIsEdit[K] := False; DIsChk[K] := False; DIsCombo[K] := False; DBrMode[K] := -1;
  End;
  Fl := FCF_TITLEBAR Or FCF_SYSMENU Or FCF_DLGBORDER;
  DlgWnd := 0;
  PutZ(LongInt(@NameZ2), 'GrvDlg');
  DlgFrm := WinCreateStdWindow(HWND_DESKTOP, 0, LongInt(@Fl), LongInt(@NameZ2), Z(Title), 0, 0, 0,
                               LongInt(@DlgWnd));
  DlgCreate := DlgFrm <> 0;
  If DlgFrm = 0 Then Exit;
  Rc[0] := 0; Rc[1] := 0; Rc[2] := W; Rc[3] := H;
  Dummy := WinCalcFrameRect(DlgFrm, LongInt(@Rc), 0);
  Fw := Rc[2] - Rc[0]; Fh := Rc[3] - Rc[1];
  Dummy := WinSetWindowPos(DlgFrm, HWND_TOP,
                           MaxL(0, (WinQuerySysValue(HWND_DESKTOP, SV_CXSCREEN) - Fw) Div 2),
                           MaxL(0, (WinQuerySysValue(HWND_DESKTOP, SV_CYSCREEN) - Fh) Div 2),
                           Fw, Fh, SWP_SIZE Or SWP_MOVE Or SWP_ZORDER Or SWP_SHOW Or SWP_ACTIVATE);
End;

{ controle a X, Y (Y vers le bas depuis le haut de la boite) }
Function DMake(Cls : LongInt; T : String; Style, X, Y, W, H, Id : LongInt) : LongInt;
Begin
  DMake := WinCreateWindow(DlgWnd, Cls, Z(T), WS_VISIBLE Or Style, X, DlgH - Y - H, W, H, DlgWnd, HWND_TOP,
                           Id, 0, 0);
End;

Function DLabel(T : String; X, Y, W : LongInt) : LongInt;
Var H, K : LongInt;
Begin
  { le controle statique de PMWIN ne traite pas le '~' des mnemoniques }
  K := Pos('~', T);
  If K > 0 Then Delete(T, K, 1);
  H := DMake(WC_STATIC, T, SS_TEXT Or DT_VCENTER, X, Y, W, 22, 0);
  Gray(H);
  DLabel := H;
End;

Procedure DEdit(Ix : LongInt; T : String; X, Y, W, Lim : LongInt);
Begin
  DCtl[Ix] := DMake(WC_ENTRYFIELD, '', ES_AUTOSCROLL Or ES_MARGIN Or WS_TABSTOP Or WS_GROUP, X, Y, W, 22, 100 + Ix);
  Dummy := WinSendMsg(DCtl[Ix], EM_SETTEXTLIMIT, Lim, 0);
  SetText(DCtl[Ix], T);
  DIsEdit[Ix] := True;
End;

{ bouton Parcourir... d'un champ (Mode : voir FileBox) }
Procedure DBrowse(Ix, Mode, X, Y : LongInt);
Begin
  DBrMode[Ix] := Mode;
  Dummy := DMake(WC_BUTTON, '~Parcourir...', BS_PUSHBUTTON Or WS_TABSTOP Or WS_GROUP, X, Y - 2, 104, 26, 200 + Ix);
End;

Procedure DCheck(Ix : LongInt; T : String; X, Y, W : LongInt; On : Boolean);
Begin
  DCtl[Ix] := DMake(WC_BUTTON, T, BS_AUTOCHECKBOX Or WS_TABSTOP Or WS_GROUP, X, Y, W, 20, 100 + Ix);
  Gray(DCtl[Ix]);
  Dummy := WinSendMsg(DCtl[Ix], BM_SETCHECK, Ord(On), 0);
  DIsChk[Ix] := True;
End;

{ bouton radio : First pour le premier du groupe }
Procedure DRadio(Ix : LongInt; T : String; X, Y, W : LongInt; On, First : Boolean);
Var St : LongInt;
Begin
  St := BS_AUTORADIOBUTTON Or WS_TABSTOP;
  If First Then St := St Or WS_GROUP;
  DCtl[Ix] := DMake(WC_BUTTON, T, St, X, Y, W, 20, 100 + Ix);
  Gray(DCtl[Ix]);
  Dummy := WinSendMsg(DCtl[Ix], BM_SETCHECK, Ord(On), 0);
  DIsChk[Ix] := True;
End;

Procedure DCombo(Ix, X, Y, W : LongInt);
Begin
  DCtl[Ix] := DMake(WC_COMBOBOX, '', CBS_DROPDOWNLIST Or WS_TABSTOP Or WS_GROUP, X, Y, W, 22, 100 + Ix);
  DIsCombo[Ix] := True;
End;

Procedure DComboAdd(Ix : LongInt; S : String);
Begin
  Dummy := WinSendMsg(DCtl[Ix], LM_INSERTITEM, -1, Z(S));
End;

Procedure DComboSel(Ix, K : LongInt);
Begin
  Filling := True;
  Dummy := WinSendMsg(DCtl[Ix], LM_SELECTITEM, K, 1);
  Filling := False;
  DSel[Ix] := K;
End;

Function DComboGet(Ix : LongInt) : LongInt;
Begin
  DComboGet := WinSendMsg(DCtl[Ix], LM_QUERYSELECTION, -1, 0);
End;

Procedure DButtons(OkText : String);
Begin
  Dummy := DMake(WC_BUTTON, OkText, BS_PUSHBUTTON Or BS_DEFAULT Or WS_TABSTOP Or WS_GROUP, DlgW - 300, DlgH - 38, 96, 28, 1);
  Dummy := DMake(WC_BUTTON, 'Annuler', BS_PUSHBUTTON Or WS_TABSTOP, DlgW - 196, DlgH - 38, 90, 28, 2);
  Dummy := DMake(WC_BUTTON, 'Aide', BS_PUSHBUTTON Or WS_TABSTOP, DlgW - 98, DlgH - 38, 88, 28, 3);
End;

Procedure DlgCollect;
Var K : LongInt;
Begin
  For K := 0 To MaxDc - 1 Do
    If DCtl[K] <> 0 Then
    Begin
      If DIsEdit[K] Then DVal[K] := CtlText(DCtl[K])
      Else If DIsChk[K] Then DChk[K] := WinSendMsg(DCtl[K], BM_QUERYCHECK, 0, 0) <> 0
      Else If DIsCombo[K] Then DSel[K] := DComboGet(K);
    End;
End;

Procedure ModalLoop;
Var Q : Boolean;
Begin
  Inc(ModalDepth);
  If DOwner = 0 Then DOwner := Frame;
  Dummy := WinEnableWindow(DOwner, 0);
  Q := False;
  If DCtl[0] <> 0 Then
  Begin
    Dummy := WinSetFocus(HWND_DESKTOP, DCtl[0]);
    If DIsEdit[0] Then Dummy := WinSendMsg(DCtl[0], EM_SETSEL, $7FFF0000, 0);
  End;
  While Not DlgDone Do
  Begin
    If WinGetMsg(Hab, LongInt(@Qmsg), 0, 0, 0) = 0 Then
    Begin
      Q := True;
      Break;
    End;
    Dummy := WinDispatchMsg(Hab, LongInt(@Qmsg));
  End;
  Dummy := WinEnableWindow(DOwner, 1);
  If DlgFrm <> 0 Then Dummy := WinDestroyWindow(DlgFrm);
  DlgFrm := 0; DlgWnd := 0;
  Dummy := WinSetActiveWindow(HWND_DESKTOP, DOwner);
  If (DOwner = Frame) And (HTree <> 0) Then Dummy := WinSetFocus(HWND_DESKTOP, HTree);
  DOwner := 0;
  DlgKind := DK_NONE;
  Dec(ModalDepth);
  If Q Then Dummy := WinPostMsg(0, WM_QUIT, 0, 0);
End;

Function DlgProc(H, Msg, Mp1, Mp2 : LongInt) : LongInt;
Var Fl, Vk, Id, Ix, SH, SP : LongInt; Rc : Array[0..3] Of LongInt; S : String;
Begin
  DlgProc := 0;
  Case Msg Of
    WM_PAINT :
      Begin
        SH := Hps; SP := PH;
        Hps := WinBeginPaint(H, 0, 0);
        If Hps <> 0 Then
        Begin
          Rc[0] := 0; Rc[1] := 0; Rc[2] := DlgW; Rc[3] := DlgH;
          Dummy := WinQueryWindowRect(H, LongInt(@Rc));
          PH := Rc[3];
          FBar(0, 0, Rc[2] - 1, Rc[3] - 1, CLR_PALEGRAY);
          FBar(8, Rc[3] - 48, Rc[2] - 9, Rc[3] - 48, CLR_DARKGRAY);
          FBar(8, Rc[3] - 47, Rc[2] - 9, Rc[3] - 47, CLR_WHITE);
          DlgPaint;
          Dummy := WinEndPaint(Hps);
        End;
        Hps := SH; PH := SP;
      End;
    WM_ERASEBACKGROUND : DlgProc := 0;
    WM_CONTROL :
      If Not Filling Then DlgControl(Lo16(Mp1), Hi16(Mp1));
    WM_COMMAND :
      Begin
        Id := Lo16(Mp1);
        Case Id Of
          1 :
            Begin
              DlgCollect;
              DlgRes := 1;
              DlgCommand(1);
            End;
          2 :
            Begin
              DlgRes := 2; DlgDone := True;
            End;
        Else
          If (Id >= 200) And (Id < 200 + MaxDc) And (DBrMode[Id - 200] >= 0) Then
          Begin
            Ix := Id - 200;
            If DCtl[Ix] <> 0 Then
            Begin
              S := CtlText(DCtl[Ix]);
              If FileBox(DBrMode[Ix], DlgFrm, S) Then SetText(DCtl[Ix], S);
              Dummy := WinSetActiveWindow(HWND_DESKTOP, DlgFrm);
              Dummy := WinSetFocus(HWND_DESKTOP, DCtl[Ix]);
            End;
          End
          Else DlgCommand(Id);
        End;
      End;
    WM_CHAR :
      Begin
        Fl := Lo16(Mp1); Vk := Hi16(Mp2);
        DlgProc := 1;
        If ((Fl And KC_KEYUP) <> 0) Or ((Fl And KC_VIRTUALKEY) = 0) Then
          DlgProc := WinDefWindowProc(H, Msg, Mp1, Mp2)
        Else If (Vk = VK_NEWLINE) Or (Vk = VK_ENTER) Then Dummy := WinPostMsg(H, WM_COMMAND, 1, 0)
        Else If Vk = VK_ESC Then Dummy := WinPostMsg(H, WM_COMMAND, 2, 0)
        Else If Vk = VK_F1 Then Dummy := WinPostMsg(H, WM_COMMAND, 3, 0)
        Else DlgProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
      End;
    WM_CLOSE :
      Begin
        DlgRes := 2; DlgDone := True;
      End;
  Else
    DlgProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
  End;
End;

{ ==================================================================== }
{ Boite de choix d'un fichier ou d'un dossier                           }
{ ==================================================================== }
{ WinFileDlg ne rend que DID_CANCEL dans OS2-Zero : la boite est faite
  de controles PM. Modes :
    0 ouvrir un projet (.GRV)        1 choisir un dossier
    2 ajouter des fichiers (choix multiple ; .WAV pour un CD audio)
    3 enregistrer le projet (.GRV)   4 ouvrir une image (.ISO)
    5 enregistrer une image (.ISO)   6 image d'amorce (tout fichier)
    7 enregistrer une image BIN/CUE (.BIN)
    8 enregistrer le journal (.LOG) }

Const
  FbW = 470; FbH = 350;
  FbMaxSel = 400;

Var
  FbFrame, FbClient, FbName, FbList, FbChkH, FbChk2 : LongInt;
  FbDone, FbOk, FbFilt, FbContent : Boolean;
  FbMode : LongInt;
  FbDir, FbMask, FbRes, FbExt : String;
  FbN : LongInt;
  FbItem : Array[0..999] Of String[80];
  FbMark : Array[0..999] Of Boolean;   { selection precedente (mode 2) }
  FbTog : LongInt;                       { dernier element (de)marque }
  FbNew : Array[0..999] Of Boolean;
  FbSel : Array[0..FbMaxSel - 1] Of String[160];
  FbNSel : LongInt;
  FbBuf : Array[0..4095] Of Byte;

Function FbMatch(N, M : String) : Boolean;
Var I, J, SI, SJ : LongInt;
Begin
  N := UpStr(N); M := UpStr(M);
  I := 1; J := 1; SI := 0; SJ := 0;
  While I <= Length(N) Do
  Begin
    If (J <= Length(M)) And ((M[J] = '?') Or (M[J] = N[I])) Then
    Begin
      Inc(I); Inc(J);
    End
    Else If (J <= Length(M)) And (M[J] = '*') Then
    Begin
      SJ := J; SI := I; Inc(J);
    End
    Else If SJ > 0 Then
    Begin
      J := SJ + 1; Inc(SI); I := SI;
    End
    Else
    Begin
      FbMatch := False;
      Exit;
    End;
  End;
  While (J <= Length(M)) And (M[J] = '*') Do Inc(J);
  FbMatch := J > Length(M);
End;

Function FbShow(N : String) : Boolean;
Begin
  If FbMode = 1 Then FbShow := False
  Else If FbFilt And (FbExt <> '') Then FbShow := FbMatch(N, '*.' + FbExt)
  Else FbShow := (FbMask = '*.*') Or (FbMask = '*') Or FbMatch(N, FbMask);
End;

{ un element de la liste, range sans l'afficher (FbFill trie puis remplit) }
Procedure FbPut(S : String);
Begin
  If FbN > 999 Then Exit;
  FbItem[FbN] := S;
  Inc(FbN);
End;

Procedure FbFill;
Var H, N, Rc, Off, A, K, Pass, Dsk, Map, St, Gap, I, J : LongInt; S, T : String;
Begin
  Dummy := WinSendMsg(FbList, LM_DELETEALL, 0, 0);
  FbN := 0;
  FillChar(FbMark, SizeOf(FbMark), 0);
  FbTog := -1;
  If Length(FbDir) > 3 Then FbPut('[..]');
  For Pass := 1 To 2 Do
  Begin
    St := FbN;
    H := -1; N := 1;
    Rc := DosFindFirst(Z(FbDir + '*.*'), LongInt(@H), $37, LongInt(@FbBuf), SizeOf(FbBuf), LongInt(@N), 1);
    While (Rc = 0) And (N > 0) Do
    Begin
      Off := 0;
      While N > 0 Do
      Begin
        A := FbBuf[Off + 24];
        S := '';
        For K := 0 To FbBuf[Off + 28] - 1 Do
          If K < 78 Then S := S + Chr(FbBuf[Off + 29 + K]);
        If (S <> '.') And (S <> '..') Then
        Begin
          If Pass = 1 Then
          Begin
            If (A And $10) <> 0 Then FbPut('[' + S + ']');
          End
          Else If ((A And $10) = 0) And FbShow(S) Then FbPut(S);
        End;
        Dec(N);
        K := FbBuf[Off] Or (FbBuf[Off + 1] Shl 8);
        If K = 0 Then N := 0 Else Off := Off + K;
      End;
      N := 1;
      Rc := DosFindNext(H, LongInt(@FbBuf), SizeOf(FbBuf), LongInt(@N));
    End;
    If H <> -1 Then Dummy := DosFindClose(H);
    { tri sans tenir compte de la casse (tri de Shell) }
    Gap := (FbN - St) Div 2;
    While Gap > 0 Do
    Begin
      For I := St + Gap To FbN - 1 Do
      Begin
        T := FbItem[I]; S := UpStr(T);
        J := I;
        While (J - Gap >= St) And (UpStr(FbItem[J - Gap]) > S) Do
        Begin
          FbItem[J] := FbItem[J - Gap];
          J := J - Gap;
        End;
        FbItem[J] := T;
      End;
      Gap := Gap Div 2;
    End;
  End;
  Dsk := 0; Map := 0;
  If DosQueryCurrentDisk(LongInt(@Dsk), LongInt(@Map)) = 0 Then
    For K := 0 To 25 Do
      If ((Map Shr K) And 1) <> 0 Then FbPut('[-' + Chr(65 + K) + '-]');
  For I := 0 To FbN - 1 Do Dummy := WinSendMsg(FbList, LM_INSERTITEM, -1, Z(FbItem[I]));
  If (FbMode = 2) And (FbName <> 0) Then SetText(FbName, '');
  If FbClient <> 0 Then Dummy := WinInvalidateRect(FbClient, 0, 0);
End;

Procedure FbEnter(D : String);
Var K : LongInt;
Begin
  If D = '..' Then
  Begin
    K := Length(FbDir) - 1;
    While (K > 0) And (FbDir[K] <> '\') Do Dec(K);
    If K > 0 Then FbDir := Copy(FbDir, 1, K);
  End
  Else FbDir := FbDir + D + '\';
  FbFill;
  If FbMode = 1 Then SetText(FbName, FbDir);
End;

{ Est-ce un dossier existant ? }
Function DirExists(S : String) : Boolean;
Var Sz, Dt : LongInt; D : Boolean; LN : String;
Begin
  While (Length(S) > 3) And (S[Length(S)] = '\') Do Delete(S, Length(S), 1);
  If Length(S) <= 3 Then
  Begin
    DirExists := True;
    Exit;
  End;
  DirExists := FindInfo(S, Sz, Dt, D, LN) And D;
End;

Function FileExists(S : String) : Boolean;
Var Sz, Dt : LongInt; D : Boolean; LN : String;
Begin
  FileExists := FindInfo(S, Sz, Dt, D, LN) And Not D;
End;

{ Element S (de la liste ou tape) : vrai quand il designe le resultat }
Function FbChoose(S : String) : Boolean;
Begin
  FbChoose := False;
  S := Trim(S);
  If S = '' Then Exit;
  If (Length(S) = 5) And (Copy(S, 1, 2) = '[-') And (Copy(S, 4, 2) = '-]') Then
  Begin
    FbDir := S[3] + ':\'; FbFill;
    If FbMode = 1 Then SetText(FbName, FbDir);
    Exit;
  End;
  If (S[1] = '[') And (S[Length(S)] = ']') Then
  Begin
    FbEnter(Copy(S, 2, Length(S) - 2));
    Exit;
  End;
  If (Pos('*', S) > 0) Or (Pos('?', S) > 0) Then
  Begin
    FbMask := S; FbFilt := False;
    If FbChkH <> 0 Then Dummy := WinSendMsg(FbChkH, BM_SETCHECK, 0, 0);
    FbFill;
    Exit;
  End;
  If (Length(S) = 2) And (S[2] = ':') Then S := S + '\';
  If (Pos(':', S) = 0) And (S[1] <> '\') Then S := FbDir + S
  Else If S[1] = '\' Then S := Copy(FbDir, 1, 2) + S;
  If S[Length(S)] = '\' Then
  Begin
    If FbMode = 1 Then
    Begin
      FbRes := S;
      FbChoose := DirExists(S);
      Exit;
    End;
    FbDir := S; FbFill;
    Exit;
  End;
  If DirExists(S) Then
  Begin
    If FbMode = 1 Then
    Begin
      FbRes := S;
      FbChoose := True;
      Exit;
    End;
    FbDir := S + '\'; FbFill;
    Exit;
  End;
  If FbMode = 1 Then
  Begin
    MClr;
    MAddS('Dossier introuvable : ' + S);
    MShowO(FbFrame, AppName, MB_OK Or MB_WARNING);
    Exit;
  End;
  { enregistrement : extension par defaut }
  If ((FbMode = 3) Or (FbMode = 5) Or (FbMode = 7) Or (FbMode = 8)) And (ExtOf(S) = '') And (FbExt <> '') Then S := S + '.' + FbExt;
  If ((FbMode = 0) Or (FbMode = 2) Or (FbMode = 4) Or (FbMode = 6)) And Not FileExists(S) Then
  Begin
    MClr;
    MAddS('Fichier introuvable : ' + S);
    MShowO(FbFrame, AppName, MB_OK Or MB_WARNING);
    Exit;
  End;
  FbRes := S;
  FbChoose := True;
End;

{ Fichiers marques dans la liste (choix multiple) }
Function FbCollect : LongInt;
Var I : LongInt;
Begin
  FbNSel := 0;
  I := WinSendMsg(FbList, LM_QUERYSELECTION, -1, 0);
  While (I >= 0) And (I < FbN) And (FbNSel < FbMaxSel) Do
  Begin
    If FbItem[I][1] <> '[' Then
    Begin
      FbSel[FbNSel] := FbDir + FbItem[I];
      Inc(FbNSel);
    End;
    I := WinSendMsg(FbList, LM_QUERYSELECTION, I, 0);
  End;
  FbCollect := FbNSel;
End;

Procedure FbAccept;
Var S : String;
Begin
  If FbMode = 2 Then
  Begin
    If FbCollect > 0 Then
    Begin
      S := Trim(CtlText(FbName));
      If (FbNSel = 1) And (S <> '') And (UpStr(S) <> UpStr(BaseName(FbSel[0]))) Then
      Begin
        If FbChoose(S) Then
        Begin
          FbSel[0] := FbRes;
          FbOk := True; FbDone := True;
        End;
        Exit;
      End;
      FbRes := FbSel[0];
      FbOk := True; FbDone := True;
      Exit;
    End;
  End;
  S := Trim(CtlText(FbName));
  If S = '' Then
  Begin
    If FbMode = 1 Then
    Begin
      FbRes := FbDir; FbOk := True; FbDone := True;
    End;
    Exit;
  End;
  If FbChoose(S) Then
  Begin
    If FbMode = 2 Then
    Begin
      FbSel[0] := FbRes; FbNSel := 1;
    End;
    FbOk := True; FbDone := True;
  End;
End;

Function FbTitle : String;
Begin
  Case FbMode Of
    0 : FbTitle := 'Ouvrir un projet';
    1 : FbTitle := 'Ajouter un dossier';
    2 : If PrjType = PT_AUDIO Then FbTitle := 'Ajouter des pistes (.WAV)' Else FbTitle := 'Ajouter des fichiers';
    3 : FbTitle := 'Enregistrer le projet sous';
    4 : FbTitle := 'Choisir une image ISO';
    5 : FbTitle := 'Enregistrer l''image ISO sous';
    6 : FbTitle := 'Choisir l''image d''amorce';
    7 : FbTitle := 'Enregistrer l''image BIN/CUE sous';
    8 : FbTitle := 'Enregistrer le journal sous';
  Else
    FbTitle := 'Choisir un fichier';
  End;
End;

Function FbProc(H, Msg, Mp1, Mp2 : LongInt) : LongInt;
Var Fl, Vk, I, K, SH, SP : LongInt; Rc : Array[0..3] Of LongInt; S : String;
Begin
  FbProc := 0;
  Case Msg Of
    WM_PAINT :
      Begin
        SH := Hps; SP := PH;
        Hps := WinBeginPaint(H, 0, 0);
        If Hps <> 0 Then
        Begin
          Rc[0] := 0; Rc[1] := 0; Rc[2] := FbW; Rc[3] := FbH;
          Dummy := WinQueryWindowRect(H, LongInt(@Rc));
          PH := Rc[3];
          FBar(0, 0, Rc[2] - 1, Rc[3] - 1, CLR_PALEGRAY);
          If FbMode = 1 Then S := 'Dossier :' Else If FbMode = 2 Then S := 'Fichier(s) :' Else S := 'Nom du fichier :';
          OutTxt(10, 8, S, CLR_BLACK, CLR_PALEGRAY);
          S := 'Dossier courant : ' + FbDir;
          If FbMode <> 1 Then
          Begin
            If FbFilt And (FbExt <> '') Then S := S + '*.' + FbExt Else S := S + FbMask;
          End;
          OutTxt(10, 58, Fit(S, FbW - 20), CLR_DARKBLUE, CLR_PALEGRAY);
          If FbMode = 2 Then
            OutTxt(10, FbH - 66, 'Espace ou clic : marquer plusieurs fichiers', CLR_DARKGRAY, CLR_PALEGRAY);
          FBar(8, FbH - 46, FbW - 9, FbH - 46, CLR_DARKGRAY);
          FBar(8, FbH - 45, FbW - 9, FbH - 45, CLR_WHITE);
          Dummy := WinEndPaint(Hps);
        End;
        Hps := SH; PH := SP;
      End;
    WM_ERASEBACKGROUND : FbProc := 0;
    WM_CONTROL :
      Begin
        K := Hi16(Mp1);
        If Lo16(Mp1) = 102 Then
        Begin
          If FbMode = 2 Then
          Begin
            If K = LN_ENTER Then
            Begin
              { double clic : dossier -> y entrer ; fichier -> le choisir.
                Les deux clics ont marque puis demarque l'element : on
                retient le dernier element touche (FbTog) }
              I := WinSendMsg(FbList, LM_QUERYSELECTION, -1, 0);
              K := -1;
              If (FbTog >= 0) And (FbTog < FbN) Then
                If FbItem[FbTog][1] = '[' Then K := FbTog;
              While I >= 0 Do
              Begin
                If FbItem[I][1] = '[' Then K := I;
                I := WinSendMsg(FbList, LM_QUERYSELECTION, I, 0);
              End;
              If K >= 0 Then FbChoose(FbItem[K])
              Else FbAccept;
            End
            Else If K = LN_SELECT Then
            Begin
              { quel element vient de changer ? }
              For I := 0 To FbN - 1 Do FbNew[I] := False;
              I := WinSendMsg(FbList, LM_QUERYSELECTION, -1, 0);
              While (I >= 0) And (I < FbN) Do
              Begin
                FbNew[I] := True;
                I := WinSendMsg(FbList, LM_QUERYSELECTION, I, 0);
              End;
              For I := FbN - 1 DownTo 0 Do
              Begin
                If FbNew[I] <> FbMark[I] Then FbTog := I;
                FbMark[I] := FbNew[I];
              End;
              FbCollect;
              If FbNSel = 1 Then SetText(FbName, BaseName(FbSel[0]))
              Else If FbNSel > 1 Then SetText(FbName, '(' + IStr(FbNSel) + ' fichiers marqu'#130's)')
              Else SetText(FbName, '');
            End;
          End
          Else
          Begin
            I := WinSendMsg(FbList, LM_QUERYSELECTION, -1, 0);
            If (I >= 0) And (I < FbN) Then
            Begin
              If K = LN_ENTER Then
              Begin
                If FbChoose(FbItem[I]) Then
                Begin
                  FbOk := True; FbDone := True;
                End;
              End
              Else If (K = LN_SELECT) And (FbItem[I][1] <> '[') Then SetText(FbName, FbItem[I])
              Else If (K = LN_SELECT) And (FbMode = 1) And (FbItem[I] <> '[..]') And (FbItem[I][2] <> '-') Then
                SetText(FbName, FbDir + Copy(FbItem[I], 2, Length(FbItem[I]) - 2));
            End;
          End;
        End
        Else If (Lo16(Mp1) = 103) And (FbChkH <> 0) Then
        Begin
          FbFilt := WinSendMsg(FbChkH, BM_QUERYCHECK, 0, 0) = 1;
          If FbFilt Then FbMask := '*.*';
          FbFill;
        End;
      End;
    WM_COMMAND :
      Case Lo16(Mp1) Of
        1 : FbAccept;
      Else
        FbDone := True;
      End;
    WM_CHAR :
      Begin
        Fl := Lo16(Mp1); Vk := Hi16(Mp2);
        If ((Fl And KC_KEYUP) = 0) And ((Fl And KC_VIRTUALKEY) <> 0) And ((Vk = VK_ENTER) Or (Vk = VK_NEWLINE)) Then
          Dummy := WinPostMsg(H, WM_COMMAND, 1, 0)
        Else If ((Fl And KC_KEYUP) = 0) And ((Fl And KC_VIRTUALKEY) <> 0) And (Vk = VK_ESC) Then FbDone := True
        Else FbProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
      End;
    WM_CLOSE : FbDone := True;
  Else
    FbProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
  End;
End;

Function FileBox(Mode, Owner : LongInt; Var Path : String) : Boolean;
Var Fl, I, Fw, Fh, Sw, Sh, LSt, Lh : LongInt; S : String; Rc : Array[0..3] Of LongInt; Q : Array[0..7] Of LongInt;
Begin
  FileBox := False;
  FbMode := Mode;
  FbNSel := 0;
  Path := Trim(Path);
  If Path = '' Then Path := LastDir;
  I := Length(Path);
  While (I > 0) And (Path[I] <> '\') Do Dec(I);
  FbDir := Copy(Path, 1, I);
  If (Length(FbDir) < 3) Or (FbDir[2] <> ':') Then FbDir := 'C:\';
  If Not DirExists(FbDir) Then FbDir := Copy(FbDir, 1, 3);
  S := Copy(Path, I + 1, 255);
  If (Mode = 1) Or (Mode = 2) Then S := '';
  If Mode = 1 Then S := FbDir;
  FbMask := '*.*';
  Case Mode Of
    0, 3 : FbExt := 'GRV';
    4, 5 : FbExt := 'ISO';
    7 : FbExt := 'BIN';
    8 : FbExt := 'LOG';
    2 : If PrjType = PT_AUDIO Then FbExt := 'WAV' Else FbExt := '';
  Else
    FbExt := '';
  End;
  FbFilt := FbExt <> '';
  Fl := FCF_TITLEBAR Or FCF_SYSMENU Or FCF_DLGBORDER;
  FbClient := 0;
  FbFrame := WinCreateStdWindow(HWND_DESKTOP, 0, LongInt(@Fl), Z('GrvFDlg'), Z2(FbTitle), 0, 0, 0, LongInt(@FbClient));
  If FbFrame = 0 Then Exit;
  FbName := WinCreateWindow(FbClient, WC_ENTRYFIELD, Z(S), WS_VISIBLE Or WS_TABSTOP Or ES_AUTOSCROLL Or ES_MARGIN,
                            10, FbH - 52, FbW - 20, 20, FbClient, HWND_TOP, 101, 0, 0);
  Dummy := WinSendMsg(FbName, EM_SETTEXTLIMIT, 250, 0);
  LSt := WS_VISIBLE Or WS_TABSTOP;
  If Mode = 2 Then LSt := LSt Or LS_MULTIPLESEL;
  Lh := FbH - 170;
  If Mode = 2 Then Lh := Lh - 16;
  FbList := WinCreateWindow(FbClient, WC_LISTBOX, Z(''), LSt, 10, FbH - 80 - Lh, FbW - 20, Lh,
                            FbClient, HWND_TOP, 102, 0, 0);
  FbChkH := 0; FbChk2 := 0;
  If FbExt <> '' Then
  Begin
    FbChkH := WinCreateWindow(FbClient, WC_BUTTON, Z('Seulement les fichiers .' + FbExt),
                              WS_VISIBLE Or WS_TABSTOP Or BS_AUTOCHECKBOX, 10, 52, FbW - 20, 20, FbClient, HWND_TOP, 103, 0, 0);
    Gray(FbChkH);
    Dummy := WinSendMsg(FbChkH, BM_SETCHECK, 1, 0);
  End;
  If (Mode = 1) And (PrjType = PT_DATA) Then
  Begin
    FbChk2 := WinCreateWindow(FbClient, WC_BUTTON, Z('Seulement le ~contenu du dossier choisi'),
                              WS_VISIBLE Or WS_TABSTOP Or BS_AUTOCHECKBOX, 10, 52, FbW - 20, 20, FbClient, HWND_TOP, 104, 0, 0);
    Gray(FbChk2);
    Dummy := WinSendMsg(FbChk2, BM_SETCHECK, BoolL(FbContent), 0);
  End;
  Case Mode Of
    1 : S := 'Ajouter';
    2 : S := 'Ajouter';
    3, 5, 7, 8 : S := 'Enregistrer';
    6 : S := 'Choisir';
  Else
    S := 'Ouvrir';
  End;
  Dummy := WinCreateWindow(FbClient, WC_BUTTON, Z(S), WS_VISIBLE Or WS_TABSTOP Or BS_PUSHBUTTON Or BS_DEFAULT,
                           FbW - 200, 10, 96, 28, FbClient, HWND_TOP, 1, 0, 0);
  Dummy := WinCreateWindow(FbClient, WC_BUTTON, Z('Annuler'), WS_VISIBLE Or WS_TABSTOP Or BS_PUSHBUTTON,
                           FbW - 98, 10, 88, 28, FbClient, HWND_TOP, 2, 0, 0);
  FbFill;
  Rc[0] := 0; Rc[1] := 0; Rc[2] := FbW; Rc[3] := FbH;
  Dummy := WinCalcFrameRect(FbFrame, LongInt(@Rc), 0);
  Fw := Rc[2] - Rc[0]; Fh := Rc[3] - Rc[1];
  Sw := WinQuerySysValue(HWND_DESKTOP, SV_CXSCREEN); Sh := WinQuerySysValue(HWND_DESKTOP, SV_CYSCREEN);
  Dummy := WinSetWindowPos(FbFrame, HWND_TOP, MaxL(0, (Sw - Fw) Div 2), MaxL(0, (Sh - Fh) Div 2), Fw, Fh,
                           SWP_SIZE Or SWP_MOVE Or SWP_ZORDER Or SWP_SHOW Or SWP_ACTIVATE);
  Dummy := WinSetActiveWindow(HWND_DESKTOP, FbFrame);
  { comme le dialogue de fichiers d'OS/2 : le nom a le focus (la liste
    seulement pour marquer plusieurs fichiers) }
  If Mode <> 2 Then
  Begin
    Dummy := WinSetFocus(HWND_DESKTOP, FbName);
    Dummy := WinSendMsg(FbName, EM_SETSEL, $7FFF0000, 0);
  End
  Else Dummy := WinSetFocus(HWND_DESKTOP, FbList);
  If Owner <> 0 Then Dummy := WinEnableWindow(Owner, 0);
  Inc(ModalDepth);
  FbDone := False; FbOk := False; FbRes := '';
  While Not FbDone Do
  Begin
    If WinGetMsg(Hab, LongInt(@Q), 0, 0, 0) = 0 Then
    Begin
      FbDone := True; DlgDone := True;
      Dummy := WinPostMsg(Client, WM_CLOSE, 0, 0);
    End
    Else Dummy := WinDispatchMsg(Hab, LongInt(@Q));
  End;
  Dec(ModalDepth);
  If FbChk2 <> 0 Then FbContent := WinSendMsg(FbChk2, BM_QUERYCHECK, 0, 0) <> 0;
  If Owner <> 0 Then Dummy := WinEnableWindow(Owner, 1);
  Dummy := WinDestroyWindow(FbFrame);
  FbFrame := 0; FbClient := 0;
  If Owner <> 0 Then Dummy := WinSetActiveWindow(HWND_DESKTOP, Owner);
  If FbOk And (FbRes <> '') Then
  Begin
    Path := FbRes;
    LastDir := FbDir;
    If (Mode <> 1) And (Mode <> 2) And (Pos('\', FbRes) > 0) Then LastDir := DirName(FbRes);
    FileBox := True;
  End;
End;

{ ==================================================================== }
{ Arbre du projet (fenetre de classe GrvTree)                          }
{ ==================================================================== }

Var
  SortO : Array[0..NMax - 1] Of LongInt;   { elements tries : dossiers d'abord, puis nom }
  NTrack : LongInt;

Function Rows : LongInt;
Begin
  Rows := (TrH - 4 - HdrH) Div RowH;
End;

Function SortLess(A, B : LongInt) : Boolean;
Var Da, Db : Boolean;
Begin
  Da := Nodes[A].Kind = NK_DIR; Db := Nodes[B].Kind = NK_DIR;
  If Da <> Db Then SortLess := Da
  Else SortLess := UpName(Nodes[A].Name) < UpName(Nodes[B].Name);
End;

Procedure SortAll;
Var I, J, G, T : LongInt;
Begin
  For I := 0 To NNode - 1 Do SortO[I] := I;
  G := NNode Div 2;
  While G > 0 Do
  Begin
    For I := G To NNode - 1 Do
    Begin
      T := SortO[I];
      J := I;
      While (J >= G) And SortLess(T, SortO[J - G]) Do
      Begin
        SortO[J] := SortO[J - G];
        J := J - G;
      End;
      SortO[J] := T;
    End;
    G := G Div 2;
  End;
End;

Procedure VisAdd(P : LongInt);
Var K : LongInt;
Begin
  If VisN >= NMax Then Exit;
  Vis[VisN] := P;
  Inc(VisN);
  If (Nodes[P].Kind = NK_DIR) And Nodes[P].Open Then
    For K := 0 To NNode - 1 Do
      If Nodes[SortO[K]].Par = P Then VisAdd(SortO[K]);
End;

Procedure BuildVis;
Var I, Old : LongInt;
Begin
  Old := -1;
  If (TSel >= 0) And (TSel < VisN) Then Old := Vis[TSel];
  VisN := 0;
  NTrack := 0;
  If PrjType = PT_AUDIO Then
  Begin
    For I := 1 To NNode - 1 Do
      If Nodes[I].Kind = NK_WAV Then
      Begin
        Vis[VisN] := I;
        Inc(VisN);
        Inc(NTrack);
      End;
  End
  Else
  Begin
    SortAll;
    VisAdd(0);
  End;
  TSel := -1;
  If Old >= 0 Then
    For I := 0 To VisN - 1 Do
      If Vis[I] = Old Then TSel := I;
  If (TSel < 0) And (VisN > 0) Then TSel := 0;
  If TTop > VisN - Rows Then TTop := VisN - Rows;
  If TTop < 0 Then TTop := 0;
End;

{ Selectionner l'element N (et l'amener dans la vue) }
Procedure SelectNode(N : LongInt);
Var I : LongInt;
Begin
  For I := 0 To VisN - 1 Do
    If Vis[I] = N Then TSel := I;
End;

Function SelNode : LongInt;
Begin
  If (TSel >= 0) And (TSel < VisN) Then SelNode := Vis[TSel] Else SelNode := -1;
End;

Procedure TreeSync;
Begin
  If TSel >= 0 Then
  Begin
    If TSel < TTop Then TTop := TSel;
    If TSel >= TTop + Rows Then TTop := TSel - Rows + 1;
  End;
  If TTop > VisN - Rows Then TTop := VisN - Rows;
  If TTop < 0 Then TTop := 0;
  If HSb <> 0 Then
  Begin
    Dummy := WinSendMsg(HSb, SBM_SETSCROLLBAR, TTop, (MaxL(0, VisN - Rows) Shl 16));
    Dummy := WinSendMsg(HSb, SBM_SETTHUMBSIZE, Rows Or (MaxL(VisN, 1) Shl 16), 0);
  End;
  If HTree <> 0 Then Dummy := WinInvalidateRect(HTree, 0, 0);
End;

Function FmtShort(I : LongInt) : String;
Var S : String;
Begin
  S := IStr(Nodes[I].WRate Div 1000);
  If (Nodes[I].WRate Mod 1000) <> 0 Then S := S + ',' + IStr((Nodes[I].WRate Mod 1000) Div 100);
  S := S + ' kHz ' + IStr(Nodes[I].WBits) + 'b ';
  If Nodes[I].WCh = 1 Then S := S + 'mono' Else S := S + 'st'#130'r'#130'o';
  FmtShort := S;
End;

Function DateShort(D : LongInt) : String;
Var Dd, Mm, Yy : LongInt;
Begin
  Dd := (D Shr 16) And 31; Mm := (D Shr 21) And 15; Yy := 1980 + ((D Shr 25) And 127);
  If (Dd = 0) Or (Mm = 0) Then DateShort := ''
  Else DateShort := I2(Dd) + '/' + I2(Mm) + '/' + IStr(Yy);
End;

{ Taille totale d'un dossier (octets, en Ko pour ne pas deborder) }
Function DirKb(P : LongInt) : Double;
Var I : LongInt; R : Double;
Begin
  R := 0;
  For I := 1 To NNode - 1 Do
    If (Nodes[I].Kind = NK_FILE) And IsAncestor(P, I) Then R := R + (Nodes[I].Size + 1023) Div 1024;
  DirKb := R;
End;

Function KbText(R : Double) : String;
Var K : LongInt;
Begin
  If R < 1000 Then KbText := IStr(Trunc(R)) + ' Ko'
  Else If R < 1024 Then KbText := '1 ' + Copy(IStr(1000 + Trunc(R) Mod 1000), 2, 3) + ' Ko'
  Else If R < 1048576.0 Then
  Begin
    K := Trunc(R * 10 / 1024);
    KbText := IStr(K Div 10) + ',' + IStr(K Mod 10) + ' Mo';
  End
  Else
  Begin
    K := Trunc(R * 100 / 1048576.0);
    KbText := IStr(K Div 100) + ',' + I2(K Mod 100) + ' Go';
  End;
End;

Procedure TreePaint(H : LongInt);
Var Rc : Array[0..3] Of LongInt; R, Y, N, L, X, Fg, Bg, W, K, TrN : LongInt; S : String;
    SH, SP : LongInt;
Begin
  SH := Hps; SP := PH;
  Hps := WinBeginPaint(H, 0, 0);
  If Hps = 0 Then
  Begin
    Hps := SH;
    Exit;
  End;
  PH := TrH;
  W := TrW - 4 - SbW;           { largeur utile }
  Sunken(0, 0, TrW - 1, TrH - 1);
  { en-tete des colonnes }
  FBar(2, 2, TrW - 3, 2 + HdrH - 1, CLR_PALEGRAY);
  Edge(2, 2, TrW - 3, 2 + HdrH - 1, CLR_WHITE, CLR_DARKGRAY);
  If PrjType = PT_AUDIO Then
  Begin
    OutTxt(6, 3, 'N'#248, CLR_BLACK, CLR_PALEGRAY);
    FBar(32, 4, 32, HdrH - 1, CLR_DARKGRAY);
    OutTxt(38, 3, 'Titre de la piste', CLR_BLACK, CLR_PALEGRAY);
    FBar(226, 4, 226, HdrH - 1, CLR_DARKGRAY);
    OutRight(276, 3, 'Dur'#130'e', CLR_BLACK, CLR_PALEGRAY);
    FBar(282, 4, 282, HdrH - 1, CLR_DARKGRAY);
    OutTxt(288, 3, 'Format', CLR_BLACK, CLR_PALEGRAY);
  End
  Else
  Begin
    OutTxt(6, 3, 'Nom', CLR_BLACK, CLR_PALEGRAY);
    FBar(258, 4, 258, HdrH - 1, CLR_DARKGRAY);
    OutRight(340, 3, 'Taille', CLR_BLACK, CLR_PALEGRAY);
    FBar(346, 4, 346, HdrH - 1, CLR_DARKGRAY);
    OutTxt(352, 3, 'Date', CLR_BLACK, CLR_PALEGRAY);
  End;
  { lignes }
  FBar(2, 2 + HdrH, 2 + W - 1, TrH - 3, CLR_WHITE);
  If VisN = 0 Then
  Begin
    If PrjType = PT_AUDIO Then
    Begin
      OutTxt(12, 2 + HdrH + 24, 'Le CD audio est vide.', CLR_DARKGRAY, CLR_WHITE);
      OutTxt(12, 2 + HdrH + 48, 'Ajoutez des pistes .WAV : bouton Ajouter', CLR_DARKGRAY, CLR_WHITE);
      OutTxt(12, 2 + HdrH + 64, 'fichiers, ou touche Inser.', CLR_DARKGRAY, CLR_WHITE);
    End;
  End;
  For R := 0 To Rows - 1 Do
  Begin
    K := TTop + R;
    If K >= VisN Then Break;
    N := Vis[K];
    Y := 2 + HdrH + R * RowH;
    If K = TSel Then
    Begin
      If TFocus Then Bg := CLR_DARKBLUE Else Bg := CLR_DARKGRAY;
      Fg := CLR_WHITE;
    End
    Else
    Begin
      Bg := CLR_WHITE; Fg := CLR_BLACK;
    End;
    If PrjType = PT_AUDIO Then
    Begin
      FBar(2, Y, 2 + W - 1, Y + RowH - 1, Bg);
      S := I2(K + 1);
      OutRight(26, Y, S, Fg, Bg);
      IconNote(36, Y + 2);
      OutTxt(52, Y, Fit(Nodes[N].Name, 172), Fg, Bg);
      OutRight(276, Y, MsfText(Nodes[N].ASecs), Fg, Bg);
      If WavNative(N) Then OutTxt(288, Y, Fit(FmtShort(N), W - 290), Fg, Bg)
      Else
      Begin
        If K = TSel Then OutTxt(288, Y, Fit(FmtShort(N) + ' *', W - 290), Fg, Bg)
        Else OutTxt(288, Y, Fit(FmtShort(N) + ' *', W - 290), CLR_DARKRED, Bg);
      End;
    End
    Else
    Begin
      L := Depth(N);
      X := 4 + L * 16;
      { trait de l'arborescence }
      If L > 0 Then
      Begin
        FBar(X - 10, Y, X - 10, Y + RowH - 1, CLR_PALEGRAY);
        FBar(X - 10, Y + 8, X - 2, Y + 8, CLR_PALEGRAY);
      End;
      If (Nodes[N].Kind = NK_DIR) And (N > 0) And (ChildCount(N) > 0) Then
      Begin
        FBar(X - 14, Y + 4, X - 6, Y + 12, CLR_DARKGRAY);
        FBar(X - 13, Y + 5, X - 7, Y + 11, CLR_WHITE);
        FBar(X - 12, Y + 8, X - 8, Y + 8, CLR_BLACK);
        If Not Nodes[N].Open Then FBar(X - 10, Y + 6, X - 10, Y + 10, CLR_BLACK);
      End;
      If N = 0 Then IconDisc(X, Y + 2)
      Else If Nodes[N].Kind = NK_DIR Then IconFolder(X, Y + 2, Nodes[N].Open)
      Else If Nodes[N].Kind = NK_CAT Then IconCat(X, Y + 2)
      Else IconFile(X, Y + 2, N = BootNode);
      If N = 0 Then S := VolName Else S := Nodes[N].Name;
      FBar(X + 16, Y, 2 + W - 1, Y + RowH - 1, CLR_WHITE);
      S := Fit(S, MaxL(256 - X - 18, 24));
      FBar(X + 16, Y, X + 19 + Length(S) * 8, Y + RowH - 1, Bg);
      OutTxt(X + 18, Y, S, Fg, Bg);
      Fg := CLR_BLACK;
      If N = 0 Then
      Begin
        If NNode > 1 Then OutRight(340, Y, SecText(TotSecs), CLR_DARKBLUE, CLR_WHITE);
      End
      Else If Nodes[N].Kind = NK_DIR Then OutRight(340, Y, KbText(DirKb(N)), CLR_DARKGRAY, CLR_WHITE)
      Else OutRight(340, Y, SizeText(Nodes[N].Size), Fg, CLR_WHITE);
      If N > 0 Then OutTxt(352, Y, DateShort(Nodes[N].FDate), Fg, CLR_WHITE);
    End;
  End;
  Dummy := WinEndPaint(Hps);
  Hps := SH; PH := SP;
End;

Procedure CmdDo(Id : LongInt); Forward;
Procedure ToggleNode(N : LongInt); Forward;
Procedure UpdateUI; Forward;

Procedure TreeMove(K : LongInt);
Begin
  If VisN = 0 Then Exit;
  If K < 0 Then K := 0;
  If K >= VisN Then K := VisN - 1;
  TSel := K;
  TreeSync;
  UpdateUI;
End;

{ Menu contextuel de l'arbre }
Procedure TreePopup(X, Y : LongInt);
Var P : Array[0..1] Of LongInt; Pm, N : LongInt;
Begin
  N := SelNode;
  MStart;
  MAdd(cmAddFiles, 'Ajouter des ~fichiers...');
  If PrjType = PT_DATA Then
  Begin
    MAdd(cmAddDir, 'Ajouter un ~dossier...');
    MAdd(cmNewDir, '~Nouveau dossier...');
  End;
  MAdd(0, '');
  MAdd(cmRename, '~Renommer...');
  If N > 0 Then MAdd(cmRemove, 'Re~tirer');
  If PrjType = PT_AUDIO Then
  Begin
    MAdd(cmUp, '~Monter');
    MAdd(cmDown, 'D~escendre');
  End;
  MAdd(0, '');
  MAdd(cmProps, '~Propri'#130't'#130's du disque...');
  If PopH <> 0 Then Dummy := WinDestroyWindow(PopH);
  Pm := MDone(HWND_DESKTOP);
  PopH := Pm;
  P[0] := X; P[1] := Y;
  Dummy := WinMapWindowPoints(HTree, HWND_DESKTOP, LongInt(@P[0]), 1);
  If Pm <> 0 Then Dummy := WinPopupMenu(HWND_DESKTOP, Client, Pm, P[0], P[1], 0, 0);
End;

Function TreeKey(Mp1, Mp2 : LongInt) : Boolean;
Var Fl, Vk, N : LongInt; Ctrl : Boolean;
Begin
  TreeKey := True;
  Fl := Lo16(Mp1); Vk := Hi16(Mp2);
  Ctrl := (Fl And KC_CTRL) <> 0;
  If ((Fl And KC_KEYUP) <> 0) Or ((Fl And KC_VIRTUALKEY) = 0) Then
  Begin
    TreeKey := False;
    Exit;
  End;
  N := SelNode;
  Case Vk Of
    VK_UP : If Ctrl And (PrjType = PT_AUDIO) Then CmdDo(cmUp) Else TreeMove(TSel - 1);
    VK_DOWN : If Ctrl And (PrjType = PT_AUDIO) Then CmdDo(cmDown) Else TreeMove(TSel + 1);
    VK_PAGEUP : TreeMove(TSel - Rows + 1);
    VK_PAGEDOWN : TreeMove(TSel + Rows - 1);
    VK_HOME : TreeMove(0);
    VK_END : TreeMove(VisN - 1);
    VK_LEFT :
      If N >= 0 Then
      Begin
        If (Nodes[N].Kind = NK_DIR) And Nodes[N].Open And (N > 0) Then ToggleNode(N)
        Else If N > 0 Then
        Begin
          SelectNode(Nodes[N].Par);
          TreeSync;
          UpdateUI;
        End;
      End;
    VK_RIGHT :
      If (N >= 0) And (Nodes[N].Kind = NK_DIR) And Not Nodes[N].Open Then ToggleNode(N);
    VK_SPACE :
      If (N > 0) And (Nodes[N].Kind = NK_DIR) Then ToggleNode(N);
    VK_NEWLINE, VK_ENTER :
      If (Fl And $20) <> 0 Then CmdDo(cmProps)
      Else If (N > 0) And (Nodes[N].Kind = NK_DIR) Then ToggleNode(N)
      Else If N = 0 Then CmdDo(cmProps)
      Else If N > 0 Then CmdDo(cmRename);
  Else
    TreeKey := False;
  End;
End;

Function TreeProc(H, Msg, Mp1, Mp2 : LongInt) : LongInt;
Var X, Y, K, N, L : LongInt;
Begin
  TreeProc := 0;
  Case Msg Of
    WM_PAINT : TreePaint(H);
    WM_ERASEBACKGROUND : TreeProc := 0;
    WM_SETFOCUS :
      Begin
        TFocus := Mp2 <> 0;
        Dummy := WinInvalidateRect(H, 0, 0);
      End;
    WM_BUTTON1DOWN, WM_BUTTON1DBLCLK, WM_BUTTON2DOWN :
      Begin
        Dummy := WinSetFocus(HWND_DESKTOP, H);
        X := SLo(Mp1); Y := TrH - 1 - SHi(Mp1);
        If (Y >= 2 + HdrH) And (X < TrW - 2 - SbW) Then
        Begin
          K := TTop + (Y - 2 - HdrH) Div RowH;
          If K < VisN Then
          Begin
            N := Vis[K];
            TSel := K;
            If PrjType = PT_DATA Then L := 4 + Depth(N) * 16 Else L := 0;
            If (Msg = WM_BUTTON1DOWN) And (Nodes[N].Kind = NK_DIR) And (N > 0) And (X >= L - 16) And (X < L - 2) Then
              ToggleNode(N)
            Else If Msg = WM_BUTTON1DBLCLK Then
            Begin
              If (Nodes[N].Kind = NK_DIR) And (N > 0) Then ToggleNode(N)
              Else If N = 0 Then CmdDo(cmProps)
              Else CmdDo(cmRename);
            End
            Else
            Begin
              TreeSync;
              UpdateUI;
            End;
          End;
        End;
        If Msg = WM_BUTTON2DOWN Then TreePopup(SLo(Mp1), SHi(Mp1));
        TreeProc := 1;
      End;
    WM_VSCROLL :
      Begin
        Case Hi16(Mp2) Of
          SB_LINEUP : TTop := TTop - 1;
          SB_LINEDOWN : TTop := TTop + 1;
          SB_PAGEUP : TTop := TTop - Rows;
          SB_PAGEDOWN : TTop := TTop + Rows;
          SB_SLIDERTRACK, SB_SLIDERPOSITION : TTop := SLo(Mp2);
        End;
        If TTop > VisN - Rows Then TTop := VisN - Rows;
        If TTop < 0 Then TTop := 0;
        Dummy := WinSendMsg(HSb, SBM_SETPOS, TTop, 0);
        Dummy := WinInvalidateRect(H, 0, 0);
      End;
    WM_CHAR :
      If Not TreeKey(Mp1, Mp2) Then TreeProc := WinDefWindowProc(H, Msg, Mp1, Mp2) Else TreeProc := 1;
  Else
    TreeProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
  End;
End;

{ ==================================================================== }
{ Fenetre principale                                                   }
{ ==================================================================== }

Function MediaCap : LongInt;
Begin
  If (MediaSel >= 0) And (MediaSel < NMedia - 1) Then MediaCap := MediaSec[MediaSel]
  Else MediaCap := InsSecs;
End;

{ Totaux du projet (et disposition de l'image) }
Procedure Recalc;
Var I : LongInt;
Begin
  TotFiles := 0; TotDirs := 0; TotKb := 0;
  For I := 1 To NNode - 1 Do
    Case Nodes[I].Kind Of
      NK_DIR : Inc(TotDirs);
      NK_FILE, NK_WAV :
        Begin
          Inc(TotFiles);
          TotKb := TotKb + (Nodes[I].Size + 1023) Div 1024;
        End;
    End;
  If PrjType = PT_AUDIO Then TotSecs := AudioTotal + 150 * TotFiles
  Else
  Begin
    IsoStamp := NowDos;
    TotSecs := Layout;
  End;
End;

Procedure FrameTitle;
Var S : String;
Begin
  If PrjFile <> '' Then S := BaseName(PrjFile) Else S := 'Sans titre';
  If Dirty Then S := S + ' *';
  S := AppName + ' - ' + S;
  Dummy := WinSetWindowText(Frame, Z(S));
End;

Procedure Ctlen(Id : LongInt; On : Boolean);
Begin
  If HBtn[Id] <> 0 Then Dummy := WinEnableWindow(HBtn[Id], BoolL(On));
End;

{ Etat des boutons et des menus }
Procedure UpdateUIReal;
Var N : LongInt; Aud, Data, HasSel, Any : Boolean;
Begin
  N := SelNode;
  Aud := PrjType = PT_AUDIO; Data := Not Aud;
  HasSel := (N > 0);
  Any := NNode > 1;
  Ctlen(ID_ADDD, Data); Ctlen(ID_NEWD, Data);
  Ctlen(ID_REN, (N >= 0) And (N <> CatNode));
  Ctlen(ID_DEL, HasSel);
  Ctlen(ID_UP, Aud And HasSel And (TSel > 0));
  Ctlen(ID_DOWN, Aud And HasSel And (TSel < VisN - 1));
  Ctlen(ID_BURN, Any); Ctlen(ID_MKIMG, Any);
  MenuEnable(cmAddDir, Data); MenuEnable(cmNewDir, Data);
  MenuEnable(cmRename, (N >= 0) And (N <> CatNode));
  MenuEnable(cmRemove, HasSel);
  MenuEnable(cmUp, Aud And HasSel And (TSel > 0));
  MenuEnable(cmDown, Aud And HasSel And (TSel < VisN - 1));
  MenuEnable(cmExpand, Data); MenuEnable(cmCollapse, Data);
  MenuEnable(cmBurn, Any); MenuEnable(cmMakeImg, Any);
  MenuEnable(cmClear, Any);
  MenuCheck(cmSim, OSim); MenuCheck(cmVerify, OVerify);
  MenuCheck(cmFinal, OFinal); MenuCheck(cmEjectEnd, OEject);
  MenuCheck(cmModeAuto, OMode = 0); MenuCheck(cmModeDao, OMode = 1); MenuCheck(cmModeTao, OMode = 2);
  If BtnType = PrjType Then Exit;
  BtnType := PrjType;
  If Aud Then
  Begin
    SetText(HBtn[ID_ADDF], '~Ajouter pistes');
    SetText(HBtn[ID_MKIMG], '~Cr'#130'er BIN/CUE...');
  End
  Else
  Begin
    SetText(HBtn[ID_ADDF], '~Ajouter fichiers');
    SetText(HBtn[ID_MKIMG], '~Cr'#130'er l''image...');
  End;
End;

Procedure UpdateUI;
Begin
  UpdateUIReal;
End;

{ Jauge et totaux (dessines dans la fenetre principale) }
Procedure DrawGauge;
Var Cap, Used, Scale, X0, X1, Xc, Xu, Step, T, Xt, Unit0 : LongInt; S, U, RTxt : String; R : Double;
Begin
  Cap := MediaCap;
  Used := TotSecs;
  If NNode <= 1 Then Used := 0;
  { totaux }
  If PrjType = PT_AUDIO Then
  Begin
    S := IStr(TotFiles) + ' piste';
    If TotFiles > 1 Then S := S + 's';
    S := S + ' : ' + MsfText(Used);
  End
  Else
  Begin
    S := IStr(TotFiles) + ' fichier';
    If TotFiles > 1 Then S := S + 's';
    S := S + ', ' + IStr(TotDirs) + ' dossier';
    If TotDirs > 1 Then S := S + 's';
    S := S + ' : ' + SecText(Used);
  End;
  OutFix(328, 316, 292, S, CLR_BLACK);
  X0 := 8; X1 := CW - 9;
  FBar(X0, GgY - 2, X1, GgY + 34, CLR_PALEGRAY);
  If (Cap <= 0) Then Scale := MaxL(Used + Used Div 4, 1)
  Else If Used > Cap Then Scale := Used + Used Div 20
  Else Scale := Cap;
  Sunken(X0, GgY, X1, GgY + 17);
  FBar(X0 + 2, GgY + 2, X1 - 2, GgY + 15, CLR_WHITE);
  R := Used;
  Xu := X0 + 2 + Trunc(R * (X1 - X0 - 4) / Scale);
  If Cap > 0 Then
  Begin
    R := Cap;
    Xc := X0 + 2 + Trunc(R * (X1 - X0 - 4) / Scale);
  End
  Else Xc := X1;
  If Used > 0 Then
  Begin
    If Used <= Cap Then FBar(X0 + 2, GgY + 2, MinL(Xu, X1 - 2), GgY + 15, CLR_DARKGREEN)
    Else
    Begin
      FBar(X0 + 2, GgY + 2, Xc, GgY + 15, CLR_DARKGREEN);
      FBar(Xc + 1, GgY + 2, MinL(Xu, X1 - 2), GgY + 15, CLR_RED);
    End;
    If Cap <= 0 Then FBar(X0 + 2, GgY + 2, MinL(Xu, X1 - 2), GgY + 15, CLR_DARKCYAN);
  End;
  { texte de droite (libre, depassement) : les graduations s'arretent avant }
  If Cap > 0 Then
  Begin
    If Used > Cap Then
    Begin
      If PrjType = PT_AUDIO Then S := 'D'#130'passe de ' + MsfText(Used - Cap)
      Else S := 'D'#130'passe de ' + SecText(Used - Cap);
    End
    Else
    Begin
      If PrjType = PT_AUDIO Then S := 'Libre : ' + MsfText(Cap - Used)
      Else S := 'Libre : ' + SecText(Cap - Used);
      R := Used; R := R * 100 / Cap;
      S := IStr(Trunc(R)) + ' % - ' + S;
    End;
  End
  Else S := 'Capacit'#130' inconnue';
  RTxt := S;
  { graduation }
  If PrjType = PT_AUDIO Then
  Begin
    Unit0 := 4500; U := ' min';       { 1 minute = 4500 secteurs }
    Step := 10;
    If Scale Div 4500 > 90 Then Step := 20;
  End
  Else If Scale < 600000 Then
  Begin
    Unit0 := 512; U := ' Mo';         { 1 Mo = 512 secteurs }
    Step := 100;
    If Scale Div 512 > 900 Then Step := 200;
    If Scale Div 512 < 300 Then Step := 50;
  End
  Else
  Begin
    Unit0 := 524288; U := ' Go';
    Step := 1;
    If Scale Div 524288 > 8 Then Step := 2;
  End;
  T := Step;
  While T * Unit0 < Scale Do
  Begin
    R := T; R := R * Unit0;
    Xt := X0 + 2 + Trunc(R * (X1 - X0 - 4) / Scale);
    FBar(Xt, GgY + 12, Xt, GgY + 15, CLR_BLACK);
    S := IStr(T);
    If Xt + (Length(S) + Length(U)) * 4 + 8 < X1 - Length(RTxt) * 8 Then
    Begin
      If T = Step Then S := S + U;
      OutTxt(Xt - Length(S) * 4, GgY + 18, S, CLR_DARKGRAY, CLR_PALEGRAY);
    End;
    T := T + Step;
  End;
  If Cap > 0 Then
  Begin
    FBar(Xc, GgY + 1, Xc + 1, GgY + 16, CLR_BLACK);
    If Used > Cap Then OutRight(X1, GgY + 18, RTxt, CLR_RED, CLR_PALEGRAY)
    Else OutRight(X1, GgY + 18, RTxt, CLR_DARKBLUE, CLR_PALEGRAY);
  End
  Else OutRight(X1, GgY + 18, RTxt, CLR_DARKGRAY, CLR_PALEGRAY);
End;

Procedure PaintMain(H : LongInt);
Begin
  Hps := WinBeginPaint(H, 0, 0);
  If Hps = 0 Then Exit;
  PH := CH;
  FBar(0, 0, CW - 1, CH - 1, CLR_PALEGRAY);
  OutTxt(8, 9, 'Projet :', CLR_BLACK, CLR_PALEGRAY);
  If PrjType = PT_AUDIO Then OutTxt(80, 9, 'CD audio', CLR_DARKBLUE, CLR_PALEGRAY)
  Else
  Begin
    If OBoot Then OutTxt(80, 9, 'Donn'#130'es (amor'#135'able)', CLR_DARKBLUE, CLR_PALEGRAY)
    Else OutTxt(80, 9, 'Disque de donn'#130'es', CLR_DARKBLUE, CLR_PALEGRAY);
  End;
  If PrjType = PT_AUDIO Then OutRight(370, 9, 'Titre :', CLR_BLACK, CLR_PALEGRAY)
  Else OutRight(370, 9, 'Volume :', CLR_BLACK, CLR_PALEGRAY);
  OutTxt(8, 316, 'Support :', CLR_BLACK, CLR_PALEGRAY);
  DrawGauge;
  FBar(8, BotY - 4, CW - 9, BotY - 4, CLR_DARKGRAY);
  FBar(8, BotY - 3, CW - 9, BotY - 3, CLR_WHITE);
  Dummy := WinEndPaint(Hps);
End;

Procedure RedrawGauge;
Begin
  Hps := WinGetPS(Client);
  If Hps = 0 Then Exit;
  PH := CH;
  DrawGauge;
  Dummy := WinReleasePS(Hps);
End;

Procedure FillMedia;
Var K : LongInt;
Begin
  Filling := True;
  Dummy := WinSendMsg(HMedia, LM_DELETEALL, 0, 0);
  If PrjType = PT_AUDIO Then
  Begin
    Dummy := WinSendMsg(HMedia, LM_INSERTITEM, -1, Z('CD 74 min (650 Mo)'));
    Dummy := WinSendMsg(HMedia, LM_INSERTITEM, -1, Z('CD 80 min (700 Mo)'));
    Dummy := WinSendMsg(HMedia, LM_INSERTITEM, -1, Z(MediaName[4]));
    If MediaSel = 4 Then K := 2 Else K := MinL(MediaSel, 1);
  End
  Else
  Begin
    For K := 0 To NMedia - 1 Do Dummy := WinSendMsg(HMedia, LM_INSERTITEM, -1, Z(MediaName[K]));
    K := MediaSel;
  End;
  Dummy := WinSendMsg(HMedia, LM_SELECTITEM, K, 1);
  Filling := False;
End;

{ Tout remettre a jour apres un changement du projet }
Procedure ProjectChanged;
Begin
  Recalc;
  BuildVis;
  TreeSync;
  UpdateUI;
  FrameTitle;
  Dummy := WinInvalidateRect(Client, 0, 0);
End;

Procedure ToggleNode(N : LongInt);
Begin
  If (N <= 0) Or (Nodes[N].Kind <> NK_DIR) Then Exit;
  Nodes[N].Open := Not Nodes[N].Open;
  BuildVis;
  SelectNode(N);
  TreeSync;
  UpdateUI;
End;

{ Controles de PM de la fenetre (coordonnees de haut en bas) }
Function Ctl(Cls, Txt : LongInt; Style, X, Y, W, H, Id : LongInt) : LongInt;
Begin
  Ctl := WinCreateWindow(Client, Cls, Txt, WS_VISIBLE Or Style, X, CH - Y - H, W, H, Client, HWND_TOP, Id, 0, 0);
End;

Procedure MkBtn(Id : LongInt; S : String; X, Y, W : LongInt; Def : Boolean);
Var St : LongInt;
Begin
  St := WS_TABSTOP Or BS_PUSHBUTTON;
  If Def Then St := St Or BS_DEFAULT;
  HBtn[Id] := Ctl(WC_BUTTON, Z(S), St, X, Y, W, 26, Id);
End;

Procedure CreateControls;
Var K : LongInt;
Begin
  For K := ID_ADDF To ID_HELPB Do HBtn[K] := 0;
  HVol := Ctl(WC_ENTRYFIELD, Z(VolName), WS_TABSTOP Or WS_GROUP Or ES_AUTOSCROLL Or ES_MARGIN, 378, 6, CW - 386, 22, ID_VOL);
  Dummy := WinSendMsg(HVol, EM_SETTEXTLIMIT, 32, 0);
  HTree := WinCreateWindow(Client, Z('GrvTree'), 0, WS_VISIBLE Or WS_TABSTOP Or WS_GROUP, TrX, CH - TrY - TrH, TrW, TrH,
                           Client, HWND_TOP, ID_TREE, 0, 0);
  HSb := WinCreateWindow(HTree, WC_SCROLLBAR, 0, WS_VISIBLE Or SBS_VERT, TrW - 2 - SbW, 2, SbW, TrH - 4 - HdrH,
                         HTree, HWND_TOP, ID_SB, 0, 0);
  MkBtn(ID_ADDF, '~Ajouter fichiers', BtX, TrY, BtW, False);
  MkBtn(ID_ADDD, 'Ajouter ~dossier', BtX, TrY + 30, BtW, False);
  MkBtn(ID_NEWD, '~Nouveau dossier', BtX, TrY + 60, BtW, False);
  MkBtn(ID_REN, '~Renommer', BtX, TrY + 96, BtW, False);
  MkBtn(ID_DEL, 'Re~tirer', BtX, TrY + 126, BtW, False);
  MkBtn(ID_UP, '~Monter', BtX, TrY + 162, BtW, False);
  MkBtn(ID_DOWN, 'D~escendre', BtX, TrY + 192, BtW, False);
  MkBtn(ID_PROPS, '~Propri'#130't'#130's', BtX, TrY + TrH - 26, BtW, False);
  HMedia := Ctl(WC_COMBOBOX, 0, WS_TABSTOP Or WS_GROUP Or CBS_DROPDOWNLIST, 88, 313, 228, 22, ID_MEDIA);
  MkBtn(ID_BURN, '~Graver...', 8, BotY, 112, True);
  MkBtn(ID_MKIMG, '~Cr'#130'er l''image...', 128, BotY, 148, False);
  MkBtn(ID_INFO, '~Informations...', 284, BotY, 136, False);
  MkBtn(ID_HELPB, 'Aide', CW - 100, BotY, 92, False);
  FillMedia;
End;

{ ==================================================================== }
{ Disque insere : description (depuis la fenetre)                      }
{ ==================================================================== }

Var
  UiDisc : TDisc;

{ Examiner le disque du lecteur D (attente courte, sans journal) }
Function DiscText(D : LongInt) : String;
Var S : String; Ok : Boolean;
Begin
  If Not MmcOk Then
  Begin
    DiscText := 'le noyau ne passe pas les commandes ATAPI';
    Exit;
  End;
  If (D < 0) Or (D >= NDrv) Then
  Begin
    DiscText := 'aucun lecteur';
    Exit;
  End;
  JQuiet := True; AnWait := 3000; JErr := ''; JStep := -1;
  Ok := Analyze(D, UiDisc);
  JQuiet := False; AnWait := 30000;
  If Not Ok Then
  Begin
    S := JErr;
    If S = '' Then S := SenseText;
    JErr := '';
    DiscText := S;
    UiDisc.Prof := -1;
    Exit;
  End;
  JErr := '';
  S := ProfName(UiDisc.Prof);
  If UiDisc.InfoOk Then
  Begin
    S := S + ' ' + StatusText(UiDisc.Status);
    If (UiDisc.Status = 0) And (UiDisc.Free > 0) Then
    Begin
      S := S + ', ' + SecText(UiDisc.Free) + ' libres';
      If Not ProfIsDVD(UiDisc.Prof) Then S := S + ' (' + MsfText(UiDisc.Free) + ')';
    End
    Else If UiDisc.Cap > 0 Then S := S + ', ' + SecText(UiDisc.Cap);
  End
  Else If UiDisc.Cap > 0 Then S := S + ', ' + SecText(UiDisc.Cap);
  DiscText := S;
End;

{ Lecteur par defaut : premier graveur qui ne porte pas le CD en direct }
Function BestDrive : LongInt;
Var I, R : LongInt;
Begin
  R := -1;
  For I := NDrv - 1 DownTo 0 Do
    If Drv[I].Writer And Not DrvIsLiveCd(I) Then R := I;
  If R < 0 Then
    For I := NDrv - 1 DownTo 0 Do
      If Not DrvIsLiveCd(I) Then R := I;
  If R < 0 Then R := 0;
  BestDrive := R;
End;

Function DriveLine(I : LongInt) : String;
Var S : String;
Begin
  S := DrvName(I);
  If DrvIsLiveCd(I) Then S := S + ' - CD du syst'#138'me'
  Else If Not Drv[I].Writer Then S := S + ' - lecteur';
  DriveLine := S;
End;

{ ==================================================================== }
{ Fenetre de progression des travaux                                   }
{ ==================================================================== }

Const
  PgW = 540; PgH = 440;
  PbX = 184;

Var
  ProgFrame, ProgClient, ProgList, ProgBtn : LongInt;
  ProgShown : LongInt;
  ProgEnded : Boolean;
  ProgSub : String;            { sous-titre (lecteur, fichier) }
  { travail a enchainer (copie puis gravure) }
  ChainBurn : Boolean;
  ChainDrv : LongInt;
  ChainDel : Boolean;

Procedure ProgAddLogs;
Var I, N : LongInt;
Begin
  If ProgList = 0 Then Exit;
  If LogN - ProgShown > LogMax Then ProgShown := LogN - LogMax;
  N := 0;
  While ProgShown < LogN Do
  Begin
    Dummy := WinSendMsg(ProgList, LM_INSERTITEM, -1, Z(LogL[ProgShown Mod LogMax]));
    Inc(ProgShown);
    Inc(N);
  End;
  If N > 0 Then
  Begin
    I := WinSendMsg(ProgList, LM_QUERYITEMCOUNT, 0, 0);
    Dummy := WinSendMsg(ProgList, LM_SETTOPINDEX, MaxL(0, I - 4), 0);
  End;
End;

Function OverallPm : LongInt;
Var I, Tot : LongInt; Done, F : Double;
Begin
  Tot := 0; Done := 0;
  For I := 0 To JNSteps - 1 Do
    If JStepSt[I] <> 3 Then
    Begin
      Tot := Tot + JW[I];
      If JStepSt[I] = 1 Then Done := Done + JW[I]
      Else If (I = JStep) And (JMax > 0) Then
      Begin
        F := JCur; F := F / JMax;
        If F > 1 Then F := 1;
        Done := Done + JW[I] * F;
      End;
    End;
  If Tot <= 0 Then OverallPm := 0 Else OverallPm := Trunc(Done * 1000 / Tot);
End;

{ Dessin de la fenetre de progression : seul ce qui a change est
  redessine (chaque appel de PM coute : un dessin complet a chaque tic
  de la minuterie prenait tout le processeur au fil de travail) }
Var
  PCs : Array[0..47] Of String[120];
  PCn : LongInt;
  PCAll : Boolean;
  PCTick : LongInt;         { tous les 5 tics : textes et barres redessines }
  PCForce : Boolean;

Function PChanged(Key : String) : Boolean;
Begin
  PChanged := False;
  If PCn > 47 Then Exit;
  If PCAll Or (PCs[PCn] <> Key) Then
  Begin
    PCs[PCn] := Key;
    PChanged := True;
  End;
  Inc(PCn);
End;

Procedure OutFixP(X, Y, W : LongInt; S : String; Fg : LongInt);
Begin
  If PChanged(Chr(Fg And 255) + S) Then OutFix(X, Y, W, S, Fg);
End;

Procedure ProgBarP(X, Y, W, H, Pm, C : LongInt; Txt : Boolean);
Begin
  If Pm < 0 Then Pm := 0;
  If Pm > 1000 Then Pm := 1000;
  If Not Txt Then Pm := (Pm Div 2) * 2;
  If PChanged(IStr(Pm) + '/' + IStr(Ord(Txt))) Then ProgBar(X, Y, W, H, Pm, C, Txt);
End;

Procedure OutRightP(Y : LongInt; S : String);
Begin
  If PChanged(S) Then
  Begin
    FBar(312, Y, PgW - 11, Y + 15, CLR_PALEGRAY);
    OutRight(PgW - 12, Y, S, CLR_BLACK, CLR_PALEGRAY);
  End;
End;

Procedure ProgDraw(Full : Boolean);
Var I, Y, M, Pm, El, St : LongInt; S, S2 : String; R, Rate : Double;
Begin
  PH := PgH;
  PCn := 0;
  PCAll := Full Or PCForce;
  If Full Then
  Begin
    FBar(0, 0, PgW - 1, PgH - 1, CLR_PALEGRAY);
    BigDisc(12, 8);
    OutTxt(56, 8, Fit(JTitle, PgW - 66), CLR_DARKBLUE, CLR_PALEGRAY);
    OutTxt(56, 26, Fit(ProgSub, PgW - 66), CLR_BLACK, CLR_PALEGRAY);
    GroupBox(8, 46, PgW - 16, JNSteps * 18 + 26, 'Etapes');
    FBar(8, PgH - 48, PgW - 9, PgH - 48, CLR_DARKGRAY);
    FBar(8, PgH - 47, PgW - 9, PgH - 47, CLR_WHITE);
  End;
  { etapes }
  For I := 0 To JNSteps - 1 Do
  Begin
    Y := 64 + I * 18;
    If JStepSt[I] = 1 Then M := 1
    Else If JStepSt[I] = 2 Then M := 2
    Else If JStepSt[I] = 3 Then M := 4
    Else If (I = JStep) And (JState = JS_RUN) Then M := 3
    Else M := 0;
    If M = 4 Then S := JStepName[I] + ' (sans objet)' Else S := JStepName[I];
    If PChanged(Chr(M) + S) Then
    Begin
      DrawMark(20, Y, M);
      If (I = JStep) And (JState = JS_RUN) Then OutFix(42, Y, PgW - 60, S, CLR_DARKBLUE)
      Else If M = 4 Then OutFix(42, Y, PgW - 60, S, CLR_DARKGRAY)
      Else OutFix(42, Y, PgW - 60, S, CLR_BLACK);
    End;
  End;
  Y := 64 + JNSteps * 18 + 14;
  { barres }
  OutFixP(12, Y + 1, PbX - 16, 'Etape en cours :', CLR_BLACK);
  If (JMax > 0) And (JState = JS_RUN) Then
  Begin
    R := JCur; R := R * 1000 / JMax;
    ProgBarP(PbX, Y, PgW - PbX - 10, 18, Trunc(R), CLR_DARKBLUE, True);
  End
  Else If JState = JS_OK Then ProgBarP(PbX, Y, PgW - PbX - 10, 18, 1000, CLR_DARKBLUE, True)
  Else ProgBarP(PbX, Y, PgW - PbX - 10, 18, 0, CLR_DARKBLUE, False);
  Y := Y + 22;
  OutFixP(12, Y + 1, PbX - 16, 'Ensemble :', CLR_BLACK);
  Pm := OverallPm;
  If JState = JS_OK Then Pm := 1000;
  ProgBarP(PbX, Y, PgW - PbX - 10, 18, Pm, CLR_DARKGREEN, True);
  Y := Y + 22;
  If JKind = JK_BURN Then
  Begin
    OutFixP(12, Y + 1, PbX - 16, 'Tampon du graveur :', CLR_BLACK);
    If (JBufPct >= 0) And (JStep = 3) And (JState = JS_RUN) Then
      ProgBarP(PbX, Y + 3, PgW - PbX - 10, 12, JBufPct * 10, CLR_DARKCYAN, False)
    Else ProgBarP(PbX, Y + 3, PgW - PbX - 10, 12, 0, CLR_DARKCYAN, False);
    Y := Y + 22;
  End;
  { quantites, debit, temps }
  El := MsCount - JT0;
  If Not Running Then El := JStepT0 - JT0;
  S := ''; S2 := '';
  Rate := 0;
  If (JUnit > 0) And (JMax > 0) Then
  Begin
    R := JCur; R := R * JUnit / 1024;
    S := 'Trait'#130' : ' + KbText(R);
    R := JMax; R := R * JUnit / 1024;
    S := S + ' sur ' + KbText(R);
    St := MsCount - JStepT0;
    If (St > 800) And (JCur > 0) And Running Then
    Begin
      Rate := JCur; Rate := Rate * JUnit * 1000 / St;    { octets/s }
      R := Rate / 1048576.0;
      S2 := 'D'#130'bit : ' + IStr(Trunc(R)) + ',' + IStr(Trunc(R * 10) Mod 10) + ' Mo/s';
      If JKind = JK_BURN Then
      Begin
        If JIsDvd Then R := Rate / 1385000.0
        Else If JSrcKind = SK_AUDIO Then R := Rate / 176400.0
        Else R := Rate / 153600.0;
        S2 := S2 + ' (' + IStr(Trunc(R)) + ',' + IStr(Trunc(R * 10) Mod 10) + 'x)';
      End;
    End;
  End;
  OutFixP(12, Y, 300, S, CLR_BLACK);
  OutRightP(Y, S2);
  Y := Y + 18;
  S := 'Temps '#130'coul'#130' : ' + TimeText(El);
  S2 := '';
  If Running And (Rate > 0) And (JMax > JCur) Then
  Begin
    R := JMax - JCur; R := R * JUnit / Rate;     { secondes }
    If R < 360000 Then S2 := 'Restant (estimation) : ' + TimeText(Trunc(R) * 1000);
  End;
  OutFixP(12, Y, 300, S, CLR_BLACK);
  OutRightP(Y, S2);
  Y := Y + 20;
  { etat }
  If Running Then
  Begin
    If JStop Then OutFixP(12, Y, PgW - 24, 'Annulation en cours (fin de la commande en cours)...', CLR_DARKRED)
    Else If JSim And (JKind = JK_BURN) Then OutFixP(12, Y, PgW - 24, 'SIMULATION : le laser n'''#130'crit pas sur le disque.', CLR_DARKPINK)
    Else OutFixP(12, Y, PgW - 24, 'Annuler arr'#136'te le travail apr'#138's la commande en cours.', CLR_DARKGRAY);
  End
  Else If JState = JS_OK Then OutFixP(12, Y, PgW - 24, JResult, CLR_DARKGREEN)
  Else If JState = JS_STOP Then OutFixP(12, Y, PgW - 24, 'Travail annul'#130'.', CLR_DARKRED)
  Else OutFixP(12, Y, PgW - 24, 'Echec : ' + JErr, CLR_RED);
End;

Function ProgLogY : LongInt;
Begin
  If JKind = JK_BURN Then ProgLogY := 64 + JNSteps * 18 + 14 + 22 * 3 + 18 + 20 + 22
  Else ProgLogY := 64 + JNSteps * 18 + 14 + 22 * 2 + 18 + 20 + 22;
End;

Procedure ProgRefresh;
Var SH, SP : LongInt;
Begin
  If ProgClient = 0 Then Exit;
  SH := Hps; SP := PH;
  Hps := WinGetPS(ProgClient);
  If Hps <> 0 Then
  Begin
    Inc(PCTick);
    { un texte parfois rogne par PM se repare au tour suivant }
    PCForce := PCTick Mod 5 = 0;
    ProgDraw(False);
    PCForce := False;
    Dummy := WinReleasePS(Hps);
  End;
  Hps := SH; PH := SP;
  ProgAddLogs;
End;

Procedure ProgClose;
Begin
  If ProgFrame = 0 Then Exit;
  Dummy := WinStopTimer(Hab, ProgClient, 1);
  Dummy := WinEnableWindow(Frame, 1);
  Dummy := WinDestroyWindow(ProgFrame);
  ProgFrame := 0; ProgClient := 0; ProgList := 0; ProgBtn := 0;
  Dummy := WinSetActiveWindow(HWND_DESKTOP, Frame);
  Dummy := WinSetFocus(HWND_DESKTOP, HTree);
End;

Procedure JobChain; Forward;

{ Fin du travail : bouton Fermer, message }
Procedure ProgFinished;
Var Fl : LongInt;
Begin
  ProgEnded := True;
  Running := False;
  JStepT0 := MsCount;
  ProgRefresh;
  SetText(ProgBtn, 'Fermer');
  MClr;
  If JState = JS_OK Then
  Begin
    MAddS(JResult);
    Fl := MB_OK Or MB_INFORMATION;
    Dummy := WinAlarm(HWND_DESKTOP, 0);
  End
  Else If JState = JS_STOP Then
  Begin
    MAddS('Le travail a '#130't'#130' annul'#130'.');
    If (JKind = JK_BURN) And (JStep >= 3) And Not JSim Then
      MAddS(#10#10'Le disque est incomplet : un CD-R ou un DVD-R est perdu ; un disque r'#130'inscriptible doit '#136'tre effac'#130'.');
    Fl := MB_OK Or MB_WARNING;
  End
  Else
  Begin
    MAddS('Le travail a '#130'chou'#130' :'#10#10 + JErr);
    If (LastRc = 99) Or Not MmcOk Then
      MAddS(#10#10'La cr'#130'ation des images ISO et BIN/CUE reste possible sans le passage des commandes par le noyau.');
    Fl := MB_OK Or MB_ERROR;
    Dummy := WinAlarm(HWND_DESKTOP, 2);
  End;
  MShowO(ProgFrame, JTitle, Fl);
  If (JState = JS_OK) And (JKind = JK_COPY) And ChainBurn Then
  Begin
    ProgClose;
    JobChain;
  End;
End;

Function ProgProc(H, Msg, Mp1, Mp2 : LongInt) : LongInt;
Var SH, SP, Fl, Vk : LongInt;
Begin
  ProgProc := 0;
  Case Msg Of
    WM_PAINT :
      Begin
        SH := Hps; SP := PH;
        Hps := WinBeginPaint(H, 0, 0);
        If Hps <> 0 Then
        Begin
          ProgDraw(True);
          Dummy := WinEndPaint(Hps);
        End;
        Hps := SH; PH := SP;
      End;
    WM_ERASEBACKGROUND : ProgProc := 0;
    WM_TIMER :
      If Not ProgEnded Then
      Begin
        ProgRefresh;
        If JState <> JS_RUN Then ProgFinished;
      End;
    WM_COMMAND :
      Case Lo16(Mp1) Of
        1, 2 :
          If Running Then
          Begin
            If Not JStop Then
            Begin
              MClr;
              MAddS('Arr'#136'ter le travail en cours ?');
              If (JKind = JK_BURN) And (JStep >= 3) And Not JSim Then
                MAddS(#10#10'La gravure est commenc'#130'e : le disque sera inutilisable (un disque r'#130'inscriptible devra '#136'tre effac'#130').');
              If MShowO(ProgFrame, JTitle, MB_YESNO Or MB_WARNING) = MBID_YES Then
              Begin
                JStop := True;
                ProgRefresh;
              End;
            End;
          End
          Else ProgClose;
      End;
    WM_CHAR :
      Begin
        Fl := Lo16(Mp1); Vk := Hi16(Mp2);
        If ((Fl And KC_KEYUP) = 0) And ((Fl And KC_VIRTUALKEY) <> 0) And (Vk = VK_ESC) Then
          Dummy := WinPostMsg(H, WM_COMMAND, 2, 0)
        Else ProgProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
      End;
    WM_CLOSE : Dummy := WinPostMsg(H, WM_COMMAND, 2, 0);
  Else
    ProgProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
  End;
End;

Procedure ProgOpen;
Var Fl, Fw, Fh, Ly : LongInt; Rc : Array[0..3] Of LongInt;
Begin
  Fl := FCF_TITLEBAR Or FCF_SYSMENU Or FCF_DLGBORDER Or FCF_TASKLIST;
  ProgClient := 0;
  ProgFrame := WinCreateStdWindow(HWND_DESKTOP, 0, LongInt(@Fl), Z('GrvProg'), Z2(JTitle), 0, 0, 0, LongInt(@ProgClient));
  If ProgFrame = 0 Then Exit;
  Ly := ProgLogY;
  ProgList := WinCreateWindow(ProgClient, WC_LISTBOX, 0, WS_VISIBLE Or WS_TABSTOP, 10, 56, PgW - 20, PgH - 56 - Ly,
                              ProgClient, HWND_TOP, 10, 0, 0);
  ProgBtn := WinCreateWindow(ProgClient, WC_BUTTON, Z('Annuler'), WS_VISIBLE Or WS_TABSTOP Or BS_PUSHBUTTON Or BS_DEFAULT,
                             PgW - 110, 10, 100, 28, ProgClient, HWND_TOP, 2, 0, 0);
  Rc[0] := 0; Rc[1] := 0; Rc[2] := PgW; Rc[3] := PgH;
  Dummy := WinCalcFrameRect(ProgFrame, LongInt(@Rc), 0);
  Fw := Rc[2] - Rc[0]; Fh := Rc[3] - Rc[1];
  Dummy := WinSetWindowPos(ProgFrame, HWND_TOP,
                           MaxL(0, (WinQuerySysValue(HWND_DESKTOP, SV_CXSCREEN) - Fw) Div 2),
                           MaxL(0, (WinQuerySysValue(HWND_DESKTOP, SV_CYSCREEN) - Fh) Div 2),
                           Fw, Fh, SWP_SIZE Or SWP_MOVE Or SWP_ZORDER Or SWP_SHOW Or SWP_ACTIVATE);
  Dummy := WinEnableWindow(Frame, 0);
  Dummy := WinSetActiveWindow(HWND_DESKTOP, ProgFrame);
  Dummy := WinSetFocus(HWND_DESKTOP, ProgBtn);
  Dummy := WinStartTimer(Hab, ProgClient, 1, 400);
End;

{ ==================================================================== }
{ Lancement des travaux                                                }
{ ==================================================================== }

Procedure SetStep(I : LongInt; S : String; W : LongInt);
Begin
  JStepName[I] := S; JW[I] := W; JStepSt[I] := 0;
  If I + 1 > JNSteps Then JNSteps := I + 1;
End;

Procedure StartJob(Kind : LongInt; Title, Sub : String);
Var I, R : LongInt;
Begin
  JKind := Kind;
  JNSteps := 0;
  For I := 0 To MaxStep - 1 Do
  Begin
    JStepName[I] := ''; JStepSt[I] := 0; JW[I] := 0;
  End;
  Case Kind Of
    JK_BURN :
      Begin
        SetStep(0, 'Analyse du disque ins'#130'r'#130, 2);
        Case JSrcKind Of
          SK_PRJ : SetStep(1, 'Disposition de l''image ISO 9660 / Joliet', 2);
          SK_FILE : SetStep(1, 'Ouverture de l''image ' + BaseName(JFile), 1);
          SK_DISC : SetStep(1, 'Lecture de la capacit'#130' du disque source', 1);
          SK_AUDIO : SetStep(1, 'Pr'#130'paration des pistes audio', 1);
        End;
        SetStep(2, 'Param'#138'tres d'''#130'criture (vitesse, m'#130'thode)', 2);
        If JSim Then SetStep(3, 'Simulation de l'''#130'criture', 100)
        Else SetStep(3, 'Ecriture des donn'#130'es', 100);
        SetStep(4, 'Fermeture de la piste et de la session', 4);
        If JVerify And Not JSim And (JSrcKind <> SK_AUDIO) Then SetStep(5, 'V'#130'rification (relecture et comparaison)', 90)
        Else If JSim Then SetStep(5, 'V'#130'rification (sans objet en simulation)', 0)
        Else If JSrcKind = SK_AUDIO Then SetStep(5, 'V'#130'rification (sans objet en audio)', 0)
        Else SetStep(5, 'V'#130'rification (non demand'#130'e)', 0);
        If JEject Then SetStep(6, 'Ejection du disque', 1)
        Else SetStep(6, 'Disque laiss'#130' dans le graveur', 1);
      End;
    JK_ISO :
      Begin
        SetStep(0, 'Disposition de l''image ISO 9660 / Joliet', 2);
        SetStep(1, 'Ecriture de l''image ' + BaseName(JFile), 100);
        SetStep(2, 'Fermeture du fichier', 1);
      End;
    JK_BINCUE :
      Begin
        SetStep(0, 'Calcul des pistes', 1);
        SetStep(1, 'Ecriture du fichier BIN (conversion des WAV)', 100);
        SetStep(2, 'Ecriture du fichier CUE', 1);
      End;
    JK_COPY :
      Begin
        SetStep(0, 'Analyse du disque source', 2);
        SetStep(1, 'Lecture du disque vers ' + BaseName(JFile), 100);
        SetStep(2, 'Fermeture de l''image', 1);
      End;
    JK_BLANK :
      Begin
        SetStep(0, 'Analyse du disque ins'#130'r'#130, 2);
        If JFull Then SetStep(1, 'Effacement complet', 100) Else SetStep(1, 'Effacement rapide', 100);
        SetStep(2, 'Ejection du disque', 1);
      End;
  End;
  JTitle := Title;
  ProgSub := Sub;
  JState := JS_RUN; JStep := -1; JStop := False; JErr := ''; JResult := '';
  JCur := 0; JMax := 0; JUnit := 0; JBufPct := -1; JWritten := 0;
  JT0 := MsCount; JStepT0 := JT0;
  JQuiet := False; AnWait := 30000;
  ProgShown := LogN;
  ProgEnded := False;
  LogAdd('--- ' + Title + ' ---');
  Running := True;
  ProgOpen;
  R := DosCreateThread(LongInt(@Tid), LongInt(@Worker), 0, 0, 1048576);
  If R <> 0 Then
  Begin
    JErr := 'impossible de cr'#130'er le fil de travail (erreur ' + IStr(R) + ')';
    JState := JS_FAIL;
  End;
End;

{ Graver : source projet, image ou disque }
Procedure StartBurn;
Var T, S : String;
Begin
  JDrv := ODrive; JSpeed := OSpeed; JMode := OMode;
  JSim := OSim; JVerify := OVerify; JFinal := OFinal; JEject := OEject;
  Case JSrcKind Of
    SK_PRJ : T := 'Gravure du disque ' + VolName;
    SK_AUDIO : T := 'Gravure du CD audio ' + VolName;
    SK_FILE : T := 'Gravure de l''image ' + BaseName(JFile);
    SK_DISC : T := 'Copie directe du disque';
  End;
  If JSim Then T := 'Simulation : ' + T;
  S := 'Graveur : ' + DrvName(JDrv);
  StartJob(JK_BURN, T, S);
End;

{ Gravure enchainee apres la copie d'un disque dans une image }
Procedure JobChain;
Var S : String;
Begin
  ChainBurn := False;
  If ChainDrv = JSrcDrv Then
  Begin
    MmcEject(JSrcDrv, False);
    S := 'L''image ' + JFile + ' est pr'#136'te.'#10#10'Ins'#130'rez un disque vierge dans ' + DrvName(ChainDrv) +
         ' puis choisissez OK pour le graver.';
    If Ask(S, 'Copier un disque', MB_OKCANCEL Or MB_INFORMATION) <> MBID_OK Then Exit;
  End;
  ODrive := ChainDrv;
  JSrcKind := SK_FILE;
  StartBurn;
End;

{ ==================================================================== }
{ Aide                                                                 }
{ ==================================================================== }

Var
  HelpL : Array[0..399] Of String[80];
  HelpN : LongInt;

{ Une ligne d'aide, coupee aux espaces pour tenir dans la liste
  (62 caracteres visibles) ; la suite garde le retrait de la ligne }
Procedure HA(S : String);
Var Ind, K : LongInt; Pre : String;
Begin
  Ind := 0;
  While (Ind < Length(S)) And (S[Ind + 1] = ' ') Do Inc(Ind);
  If (Ind + 2 <= Length(S)) And (S[Ind + 1] >= '0') And (S[Ind + 1] <= '9') And (S[Ind + 2] = '.') Then Ind := Ind + 3
  Else If (Ind + 2 <= Length(S)) And (S[Ind + 1] = '-') And (S[Ind + 2] = ' ') Then Ind := Ind + 2;
  Pre := '';
  For K := 1 To Ind Do Pre := Pre + ' ';
  While (Length(S) > 62) And (HelpN < 400) Do
  Begin
    K := 63;
    While (K > Ind + 1) And (S[K] <> ' ') Do Dec(K);
    If K <= Ind + 1 Then K := 63;
    HelpL[HelpN] := Copy(S, 1, K - 1);
    Inc(HelpN);
    S := Pre + Copy(S, K + 1, 255);
  End;
  If HelpN < 400 Then
  Begin
    HelpL[HelpN] := S;
    Inc(HelpN);
  End;
End;

Procedure HelpText(K : LongInt);
Begin
  HelpN := 0;
  Case K Of
    0 :
      Begin
        HA('GRAVEUR CD/DVD D''OS2-ZERO');
        HA('');
        HA('Le graveur fabrique des disques de donn'#130'es (ISO 9660 niveau 1');
        HA('avec les noms longs Joliet, amor'#135'ables El Torito au besoin),');
        HA('des CD audio '#133' partir de fichiers .WAV, des images ISO ou');
        HA('BIN/CUE, copie des disques et efface les disques');
        HA('r'#130'inscriptibles.');
        HA('');
        HA('PROJET DE DONNEES');
        HA('  1. Fichier, Nouveau disque de donn'#130'es.');
        HA('  2. Ajouter fichiers (Inser) ou Ajouter dossier (Ctrl+D) :');
        HA('     les '#130'l'#130'ments vont dans le dossier choisi de l''arbre.');
        HA('  3. Nouveau dossier, Renommer (F2), Retirer (Suppr) : les');
        HA('     fichiers du disque dur ne sont jamais modifi'#130's.');
        HA('  4. Propri'#130't'#130's : nom du volume, '#130'diteur, Joliet, amor'#135'age.');
        HA('  5. La jauge montre la place prise sur le support choisi ;');
        HA('     rouge : le projet d'#130'passe la capacit'#130'.');
        HA('  6. Graver (Ctrl+G) ou Cr'#130'er l''image (Ctrl+I).');
        HA('');
        HA('CD AUDIO');
        HA('  Pistes .WAV en PCM. Le format du CD (44,1 kHz, 16 bits,');
        HA('  st'#130'r'#130'o) est copi'#130' tel quel ; les autres (marqu'#130's d''une *)');
        HA('  sont convertis.');
        HA('  Monter / Descendre (Ctrl+Haut / Ctrl+Bas) changent l''ordre.');
        HA('  80 minutes au plus sur un CD-R de 700 Mo.');
        HA('');
        HA('GRAVURE');
        HA('  Le graveur et la vitesse se choisissent dans la bo'#140'te');
        HA('  Graver.');
        HA('  Simulation : tout est fait sauf l''allumage du laser');
        HA('  (CD-R/RW, DVD-R/RW). V'#130'rifier : le disque est relu et');
        HA('  compar'#130' '#133' l''image.');
        HA('  Finaliser : le disque est ferm'#130' (lecteurs de salon) ; sinon');
        HA('  une session pourra '#136'tre ajout'#130'e plus tard par un autre');
        HA('  logiciel.');
        HA('  M'#130'thode : disque entier (DAO/SAO, sans pause) ou piste par');
        HA('  piste (TAO). Automatique choisit DAO pour un CD, s'#130'quentiel');
        HA('  pour un DVD.');
        HA('  L''image est fabriqu'#130'e pendant la gravure : aucun fichier');
        HA('  temporaire n''est '#130'crit (un DVD peut d'#130'passer 2 Go).');
        HA('');
        HA('IMAGES ET COPIE');
        HA('  Cr'#130'er l''image : fichier .ISO (donn'#130'es) ou .BIN + .CUE');
        HA('  (audio).');
        HA('  Graver une image ISO : grave un fichier .ISO existant.');
        HA('  Copier un disque : lit un CD/DVD de donn'#130'es dans une image');
        HA('  .ISO identique (puis la grave si demand'#130'), ou le copie');
        HA('  directement sur un second graveur.');
        HA('  Les fichiers d''OS2-Zero sont limit'#130's '#133' 2 Go.');
        HA('');
        HA('EFFACER');
        HA('  CD-RW et DVD-RW : rapide (table des mati'#138'res) ou complet.');
        HA('  DVD+RW et DVD-RAM se r'#130#130'crivent sans effacement.');
        HA('');
        HA('LIMITES');
        HA('  Les commandes passent par le noyau (KrnDiskCtl 23 et 24)');
        HA('  vers les lecteurs ATAPI IDE et SATA (AHCI). Pas de Blu-ray,');
        HA('  pas d''ajout de session '#133' un disque d'#130'j'#133' '#130'crit, pas de');
        HA('  CD-TEXT ni de copie de CD audio. Le lecteur qui porte le CD');
        HA('  d''OS2-Zero (syst'#138'me d'#130'marr'#130' du CD) ne peut pas graver :');
        HA('  utilisez un second lecteur ou installez OS2-Zero sur le');
        HA('  disque dur.');
      End;
    1 :
      Begin
        HA('TOUCHES');
        HA('');
        HA('  Ctrl+N     Nouveau disque de donn'#130'es');
        HA('  Ctrl+O     Ouvrir un projet (.GRV)');
        HA('  Ctrl+S     Enregistrer le projet');
        HA('  Inser      Ajouter des fichiers (ou des pistes)');
        HA('  Ctrl+D     Ajouter un dossier');
        HA('  Ctrl+R     Nouveau dossier');
        HA('  F2         Renommer');
        HA('  Suppr      Retirer du projet');
        HA('  Ctrl+Haut  Monter la piste (CD audio)');
        HA('  Ctrl+Bas   Descendre la piste');
        HA('  Fl'#138'ches    Parcourir l''arbre ; Droite/Gauche : ouvrir/fermer');
        HA('  Espace     D'#130'plier ou replier le dossier');
        HA('  Entr'#130'e     Dossier : d'#130'plier ; fichier : renommer');
        HA('  Alt+Entr'#130'e Propri'#130't'#130's du disque');
        HA('  Ctrl+G     Graver le projet');
        HA('  Ctrl+I     Cr'#130'er l''image du projet');
        HA('  Ctrl+F     Informations sur le disque');
        HA('  Ctrl+E     Ejecter le disque');
        HA('  Ctrl+J     Journal des op'#130'rations');
        HA('  F5         Actualiser la liste des graveurs');
        HA('  F1         Aide');
        HA('  F3         Quitter');
        HA('  Tab        Contr'#147'le suivant ; Echap : fermer une bo'#140'te');
        HA('');
        HA('  Bouton droit sur l''arbre : menu contextuel.');
      End;
    2 :
      Begin
        HA('MESSAGES DU GRAVEUR');
        HA('');
        HA('Une commande refus'#130'e par le graveur rend un code "sense" :');
        HA('cl'#130', ASC et ASCQ, affich'#130's [cl'#130'/ASC/ASCQ] et traduits dans le');
        HA('journal.');
        HA('');
        HA('  [02/3A/xx]  aucun disque dans le lecteur');
        HA('  [02/04/xx]  le lecteur se pr'#130'pare (attente automatique)');
        HA('  [03/0C/xx]  erreur d'''#130'criture (disque de mauvaise qualit'#130' ?)');
        HA('  [03/73/xx]  erreur de calibrage du laser (OPC) ou disque plein');
        HA('  [05/20/00]  commande inconnue du lecteur (pas un graveur ?)');
        HA('  [05/21/00]  adresse hors du disque');
        HA('  [05/24/00]  champ invalide dans la commande');
        HA('  [05/26/00]  param'#138'tre invalide (page 05h refus'#130'e)');
        HA('  [05/30/xx]  support incompatible ou non format'#130);
        HA('  [05/64/00]  mode de piste interdit');
        HA('  [06/28/00]  le disque a chang'#130);
        HA('  [06/29/00]  remise '#133' z'#130'ro du lecteur');
        HA('');
        HA('Autres messages :');
        HA('  "le noyau ne passe pas les commandes ATAPI" : noyau trop');
        HA('  ancien (KrnDiskCtl 23/24 absents) ; les images restent');
        HA('  possibles.');
        HA('  "le lecteur ne r'#130'pond pas" : d'#130'lai d'#130'pass'#130' ou erreur du bus.');
        HA('  "le disque n''est pas vierge" : effacez un RW, ou changez de');
        HA('  disque.');
        HA('');
        HA('Le journal complet : Graveur, Journal des op'#130'rations (Ctrl+J).');
      End;
  End;
End;

{ ==================================================================== }
{ Boites : Graver, Proprietes, Informations, Effacer, Copier, Saisie,  }
{ Journal, Aide, A propos                                              }
{ ==================================================================== }

Var
  DMedia : LongInt;          { texte "disque insere" d'une boite }
  DSrcText, DSrcText2 : String;
  DPrompt : String;
  DInfoBox : LongInt;        { liste des informations }
  DDrvMap : Array[0..MaxDrv - 1] Of LongInt;
  DHelpTopic : LongInt;

Procedure ShowHelp(K : LongInt); Forward;

Procedure FillDrives(Ix, Sel : LongInt);
Var I : LongInt;
Begin
  Filling := True;
  Dummy := WinSendMsg(DCtl[Ix], LM_DELETEALL, 0, 0);
  If NDrv = 0 Then DComboAdd(Ix, '(aucun lecteur ATAPI trouv'#130')')
  Else
    For I := 0 To NDrv - 1 Do DComboAdd(Ix, DriveLine(I));
  Filling := False;
  If (Sel < 0) Or (Sel >= NDrv) Then Sel := 0;
  DComboSel(Ix, Sel);
End;

Procedure FillSpeeds(Ix : LongInt; Dvd : Boolean);
Var I, K, Sel : LongInt;
Begin
  Filling := True;
  Dummy := WinSendMsg(DCtl[Ix], LM_DELETEALL, 0, 0);
  DComboAdd(Ix, 'Maximale');
  Sel := 0; K := 0;
  If Dvd Then
  Begin
    For I := 0 To NSpdDVD - 1 Do
    Begin
      DComboAdd(Ix, IStr(SpdDVD[I]) + 'x (' + IStr(SpdDVD[I] * 1385) + ' Ko/s)');
      If SpdDVD[I] = OSpeed Then Sel := I + 1;
    End;
  End
  Else
    For I := 0 To NSpdCD - 1 Do
    Begin
      DComboAdd(Ix, IStr(SpdCD[I]) + 'x (' + IStr(SpdCD[I] * 176) + ' Ko/s)');
      If SpdCD[I] = OSpeed Then Sel := I + 1;
    End;
  Filling := False;
  DComboSel(Ix, Sel);
  K := K;
End;

Procedure DiscRefresh(Ix : LongInt);
Var D : LongInt;
Begin
  D := DComboGet(Ix);
  If DMedia <> 0 Then SetText(DMedia, 'Examen du disque...');
  SetText(DMedia, Fit(DiscText(D), 300));
End;

Function SpeedOf(Ix : LongInt; Dvd : Boolean) : LongInt;
Var K : LongInt;
Begin
  K := DComboGet(Ix);
  If K <= 0 Then SpeedOf := 0
  Else If Dvd Then SpeedOf := SpdDVD[MinL(K - 1, NSpdDVD - 1)]
  Else SpeedOf := SpdCD[MinL(K - 1, NSpdCD - 1)];
End;

Var
  BurnDvd : Boolean;

{ Boite Graver : vrai si l'utilisateur confirme }
Function DlgBurn : Boolean;
Var D : LongInt;
Begin
  DlgBurn := False;
  DlgKind := DK_BURN;
  If Not DlgCreate('Graver', 520, 372) Then Exit;
  D := ODrive;
  If (D < 0) Or (D >= NDrv) Or DrvIsLiveCd(D) Then D := BestDrive;
  Dummy := DLabel('~Graveur :', 12, 64, 90);
  DCombo(0, 110, 64, 398);
  FillDrives(0, D);
  Dummy := DLabel('Disque :', 12, 94, 90);
  DMedia := DMake(WC_STATIC, '', SS_TEXT Or DT_VCENTER, 110, 94, 300, 22, 0);
  Gray(DMedia);
  Dummy := DMake(WC_BUTTON, '~Examiner', BS_PUSHBUTTON Or WS_TABSTOP Or WS_GROUP, 418, 92, 90, 26, 301);
  Dummy := DLabel('~Vitesse :', 12, 128, 90);
  DCombo(1, 110, 128, 160);
  Dummy := DLabel('~M'#130'thode :', 286, 128, 80);
  DCombo(2, 366, 128, 142);
  DComboAdd(2, 'Automatique');
  DComboAdd(2, 'Disque entier (DAO)');
  DComboAdd(2, 'Piste par piste (TAO)');
  DComboSel(2, OMode);
  DCheck(3, '~Simulation (le laser n'''#130'crit pas : essai sans risque)', 24, 182, 470, OSim);
  DCheck(4, 'V'#130'~rifier le disque apr'#138's la gravure (relecture compl'#138'te)', 24, 204, 470, OVerify);
  DCheck(5, '~Finaliser le disque (ferm'#130', lisible partout)', 24, 226, 470, OFinal);
  DCheck(6, '~Ejecter le disque '#133' la fin', 24, 248, 470, OEject);
  If JSrcKind = SK_AUDIO Then
  Begin
    Dummy := WinSendMsg(DCtl[4], BM_SETCHECK, 0, 0);
    Dummy := WinEnableWindow(DCtl[4], 0);
    Dummy := WinSendMsg(DCtl[5], BM_SETCHECK, 1, 0);
    Dummy := WinEnableWindow(DCtl[5], 0);
  End;
  DButtons('Graver');
  DiscRefresh(0);
  BurnDvd := ProfIsDVD(UiDisc.Prof);
  FillSpeeds(1, BurnDvd);
  ModalLoop;
  If DlgRes <> 1 Then Exit;
  ODrive := DSel[0];
  OSpeed := 0;
  If DSel[1] > 0 Then
  Begin
    If BurnDvd Then OSpeed := SpdDVD[MinL(DSel[1] - 1, NSpdDVD - 1)]
    Else OSpeed := SpdCD[MinL(DSel[1] - 1, NSpdCD - 1)];
  End;
  If DSel[2] >= 0 Then OMode := DSel[2];
  OSim := DChk[3];
  If JSrcKind <> SK_AUDIO Then OVerify := DChk[4];
  If JSrcKind <> SK_AUDIO Then OFinal := DChk[5];
  OEject := DChk[6];
  UpdateUI;
  DlgBurn := True;
End;

{ Verifications communes avant d'ecrire sur le lecteur D }
Function DriveUsable(D : LongInt; Owner : LongInt) : Boolean;
Var S : String;
Begin
  DriveUsable := False;
  S := '';
  If Not MmcOk Then
    S := 'Ce noyau ne passe pas les commandes ATAPI aux lecteurs (KrnDiskCtl 23 et 24) : la gravure est impossible. ' +
         'La cr'#130'ation des images ISO et BIN/CUE reste possible.'
  Else If NDrv = 0 Then S := 'Aucun lecteur de CD/DVD ATAPI n''a '#130't'#130' trouv'#130'.'
  Else If (D < 0) Or (D >= NDrv) Then S := 'Choisissez un graveur.'
  Else If DrvIsLiveCd(D) Then
    S := 'Ce lecteur porte le CD d''OS2-Zero en cours d''utilisation : il ne peut pas graver pendant que le syst'#138'me ' +
         'en d'#130'pend. Utilisez un second lecteur, ou installez OS2-Zero sur le disque dur.';
  If S <> '' Then
  Begin
    MClr;
    MAddS(S);
    MShowO(Owner, AppName, MB_OK Or MB_WARNING);
    Exit;
  End;
  If Not Drv[D].Writer Then
  Begin
    MClr;
    MAddS(DrvName(D) + ' ne d'#130'clare aucun profil inscriptible (lecteur seulement). Essayer quand m'#136'me ?');
    If MShowO(Owner, AppName, MB_YESNO Or MB_QUERY) <> MBID_YES Then Exit;
  End;
  DriveUsable := True;
End;

Procedure DlgPropsOpen;
Var K : LongInt;
Begin
  DlgKind := DK_PROPS;
  If PrjType = PT_AUDIO Then
  Begin
    If Not DlgCreate('Propri'#130't'#130's du CD audio', 480, 210) Then Exit;
    Dummy := DLabel('~Titre du disque :', 12, 16, 150);
    DEdit(0, VolName, 170, 16, 290, 32);
    Dummy := DLabel('~Interpr'#138'te :', 12, 48, 150);
    DEdit(1, Publisher, 170, 48, 290, 64);
    DButtons('OK');
    ModalLoop;
    If DlgRes <> 1 Then Exit;
    VolName := Trim(DVal[0]);
    Publisher := Trim(DVal[1]);
    Dirty := True;
    SetText(HVol, VolName);
    ProjectChanged;
    Exit;
  End;
  If Not DlgCreate('Propri'#130't'#130's du disque', 520, 380) Then Exit;
  Dummy := DLabel('~Nom du volume :', 12, 14, 150);
  DEdit(0, VolName, 170, 14, 200, 32);
  Dummy := DLabel('~Editeur :', 12, 44, 150);
  DEdit(1, Publisher, 170, 44, 338, 64);
  Dummy := DLabel('~Pr'#130'parateur :', 12, 74, 150);
  DEdit(2, Preparer, 170, 74, 338, 64);
  DCheck(3, 'Noms longs ~Joliet (64 caract'#138'res : OS/2, Windows, Linux)', 12, 106, 496, OJoliet);
  DCheck(4, 'Disque ~amor'#135'able (El Torito)', 24, 154, 470, OBoot);
  Dummy := DLabel('~Image d''amorce :', 24, 182, 140);
  DEdit(5, BootSrc, 170, 182, 226, 160);
  DBrowse(5, 6, 404, 182);
  Dummy := DLabel('E~mulation :', 24, 212, 140);
  DCombo(6, 170, 212, 338);
  DComboAdd(6, 'Aucune (comme le CD d''OS2-Zero)');
  DComboAdd(6, 'Disquette 1,2 Mo');
  DComboAdd(6, 'Disquette 1,44 Mo');
  DComboAdd(6, 'Disquette 2,88 Mo');
  DComboSel(6, BootEmu);
  Dummy := DLabel('~Secteurs charg'#130's :', 24, 242, 146);
  DEdit(7, IStr(BootLoad), 170, 242, 60, 5);
  Dummy := DLabel('de 512 octets (0 : tout)', 238, 242, 270);
  For K := 5 To 7 Do Dummy := WinEnableWindow(DCtl[K], BoolL(OBoot));
  DButtons('OK');
  ModalLoop;
  If DlgRes <> 1 Then Exit;
  VolName := Copy(UpStr(Trim(DVal[0])), 1, 32);
  Publisher := Trim(DVal[1]); Preparer := Trim(DVal[2]);
  OJoliet := DChk[3];
  OBoot := DChk[4];
  If UpStr(Trim(DVal[5])) <> UpStr(BootSrc) Then
  Begin
    { l'ancienne image d'amorce quitte la racine }
    K := BootNode;
    If K > 0 Then NodeDelete(K);
  End;
  BootSrc := Trim(DVal[5]);
  If DSel[6] >= 0 Then BootEmu := DSel[6];
  BootLoad := 0;
  Val(Trim(DVal[7]), BootLoad, K);
  If (K <> 0) Or (BootLoad < 0) Then BootLoad := 0;
  If BootEmu <> 0 Then BootLoad := 0;
  BootSync;
  Dirty := True;
  SetText(HVol, VolName);
  ProjectChanged;
End;

{ Lignes de la boite Informations }
Procedure InfoAdd(S : String);
Begin
  Dummy := WinSendMsg(DInfoBox, LM_INSERTITEM, -1, Z(Copy(S, 1, 120)));
End;

Procedure InfoFill(D : LongInt);
Var S : String; K, I, N, Ft, Lt, L, A : LongInt; Tb : Array[0..15] Of Byte;
Begin
  Dummy := WinSendMsg(DInfoBox, LM_DELETEALL, 0, 0);
  If Not MmcOk Then
  Begin
    InfoAdd('Le noyau ne passe pas les commandes ATAPI aux lecteurs');
    InfoAdd('(KrnDiskCtl 23 et 24 absents) : informations indisponibles.');
    InfoAdd('La cr'#130'ation des images ISO et BIN/CUE reste possible.');
    Exit;
  End;
  If (D < 0) Or (D >= NDrv) Then
  Begin
    InfoAdd('Aucun lecteur de CD/DVD ATAPI trouv'#130'.');
    Exit;
  End;
  InfoAdd('LECTEUR');
  InfoAdd('  Fabricant et mod'#138'le : ' + Drv[D].Vendor + ' ' + Drv[D].Model + '  (r'#130'vision ' + Drv[D].Rev + ')');
  S := '  Branchement : ' + DrvPlace(D);
  If Drv[D].Bus = 2 Then S := S + ' (AHCI)' Else S := S + ' (mode PIO)';
  InfoAdd(S);
  If Drv[D].Sys <> 0 Then
  Begin
    If DrvIsLiveCd(D) Then InfoAdd('  Porte le CD d''OS2-Zero (syst'#138'me d'#130'marr'#130' du CD) : gravure interdite')
    Else InfoAdd('  Lecteur CD-ROM du syst'#138'me (lettre du CD)');
  End;
  If Drv[D].Profs <> '' Then InfoAdd('  Supports lus : ' + Drv[D].Profs);
  If Drv[D].WrProfs <> '' Then InfoAdd('  Supports '#130'crits : ' + Drv[D].WrProfs)
  Else InfoAdd('  Supports '#130'crits : aucun (lecteur seulement)');
  { page 2Ah : vitesses et tampon }
  FillChar(MBuf, 256, 0);
  If MmcModeSense(D, $2A, LongInt(@MBuf), 252) Then
  Begin
    K := 8 + BE16(@MBuf, 6);
    If ((MBuf[K] And $3F) = $2A) And (K < 200) Then
    Begin
      L := MBuf[K + 1];
      If BE16(@MBuf, K + 8) > 0 Then InfoAdd('  Vitesse de lecture maximale : ' + IStr(BE16(@MBuf, K + 8)) + ' Ko/s (' +
                                            IStr(BE16(@MBuf, K + 8) Div 176) + 'x CD)');
      If BE16(@MBuf, K + 12) > 0 Then InfoAdd('  M'#130'moire tampon : ' + IStr(BE16(@MBuf, K + 12)) + ' Ko');
      If (L >= 20) And (BE16(@MBuf, K + 18) > 0) Then
        InfoAdd('  Vitesse d'''#130'criture maximale : ' + IStr(BE16(@MBuf, K + 18)) + ' Ko/s');
      If L >= 30 Then
      Begin
        N := BE16(@MBuf, K + 30);
        S := '';
        For I := 0 To MinL(N, 12) - 1 Do
          If K + 32 + I * 4 + 3 < 256 Then
          Begin
            A := BE16(@MBuf, K + 32 + I * 4 + 2);
            If S <> '' Then S := S + ', ';
            S := S + IStr(A);
          End;
        If S <> '' Then InfoAdd('  Vitesses d'''#130'criture (Ko/s) : ' + S);
      End;
      S := '';
      If (MBuf[K + 3] And 4) <> 0 Then S := S + ', simulation';
      If (MBuf[K + 4] And $80) <> 0 Then S := S + ', protection contre le vidage du tampon';
      If (MBuf[K + 6] And 8) <> 0 Then S := S + ', '#130'jection';
      If (MBuf[K + 4] And 1) <> 0 Then S := S + ', lecture audio';
      If S = '' Then S := ', (aucune)';
      S := '  Fonctions : ' + Copy(S, 3, 255);
      InfoAdd(S);
    End;
  End;
  InfoAdd('');
  InfoAdd('DISQUE');
  S := DiscText(D);
  If UiDisc.Prof < 0 Then
  Begin
    InfoAdd('  ' + S);
    Exit;
  End;
  InfoAdd('  Support : ' + ProfName(UiDisc.Prof));
  If UiDisc.InfoOk Then
  Begin
    S := '  Etat : ' + StatusText(UiDisc.Status);
    If UiDisc.Erasable Then S := S + ', r'#130'inscriptible' Else S := S + ', non r'#130'inscriptible';
    InfoAdd(S);
    InfoAdd('  Sessions : ' + IStr(UiDisc.Sessions) + ' ; derni'#138're piste : ' + IStr(UiDisc.LastTrack));
    If UiDisc.Free > 0 Then InfoAdd('  Espace libre : ' + IStr(UiDisc.Free) + ' secteurs (' + SecText(UiDisc.Free) + ')');
    If UiDisc.NwaOk Then InfoAdd('  Prochaine adresse inscriptible : ' + IStr(UiDisc.Nwa));
    If UiDisc.LeadOut > 0 Then InfoAdd('  D'#130'but de la zone de fin possible : ' + MsfText(UiDisc.LeadOut) + ' (' +
                                       IStr(UiDisc.LeadOut) + ' secteurs)');
  End;
  K := MmcCapacity(D);
  If K > 0 Then InfoAdd('  Capacit'#130' (READ CAPACITY) : ' + IStr(K) + ' secteurs (' + SecText(K) + ')');
  { table des matieres }
  CdbClear;
  Cdb[0] := $43; Cdb[6] := 1; Cdb[7] := 3; Cdb[8] := $24;
  FillChar(MBuf, 1024, 0);
  If Mmc(D, 1, LongInt(@MBuf), 804, 5000) Then
  Begin
    Ft := MBuf[2]; Lt := MBuf[3];
    If (Ft >= 1) And (Lt >= Ft) And (Lt <= 99) Then
    Begin
      InfoAdd('  Pistes : ' + IStr(Ft) + ' '#133' ' + IStr(Lt));
      N := (BE16(@MBuf, 0) - 2) Div 8;
      For I := 0 To MinL(N, 100) - 1 Do
      Begin
        Tb[0] := MBuf[4 + I * 8 + 1]; Tb[1] := MBuf[4 + I * 8 + 2];
        A := BE32(@MBuf, 4 + I * 8 + 4);
        If Tb[1] = $AA Then S := '    Fin du disque (lead-out) : secteur ' + IStr(A)
        Else
        Begin
          S := '    Piste ' + IStr(Tb[1]) + ' : ';
          If (Tb[0] And 4) <> 0 Then S := S + 'donn'#130'es' Else S := S + 'audio';
          S := S + ', d'#130'but au secteur ' + IStr(A) + ' (' + MsfText(A) + ')';
        End;
        InfoAdd(S);
      End;
    End;
  End;
  { volume ISO 9660 }
  If MmcRead(D, 16, 1, LongInt(@MBuf)) Then
    If (MBuf[1] = Ord('C')) And (MBuf[2] = Ord('D')) And (MBuf[3] = Ord('0')) Then
    Begin
      S := '';
      For I := 40 To 71 Do S := S + Chr(MBuf[I]);
      InfoAdd('  Volume ISO 9660 : ' + Trim(S) + ' (' + IStr(RdL(LongInt(@MBuf) + 80)) + ' secteurs)');
    End;
End;

Procedure DlgInfoOpen;
Var D : LongInt;
Begin
  DlgKind := DK_INFO;
  If Not DlgCreate('Informations sur le disque et le graveur', 580, 400) Then Exit;
  D := ODrive;
  If (D < 0) Or (D >= NDrv) Then D := 0;
  Dummy := DLabel('~Lecteur :', 12, 12, 80);
  DCombo(0, 96, 12, 472);
  FillDrives(0, D);
  DInfoBox := DMake(WC_LISTBOX, '', WS_TABSTOP Or WS_GROUP, 12, 44, 556, 300, 150);
  Dummy := DMake(WC_BUTTON, '~Actualiser', BS_PUSHBUTTON Or WS_TABSTOP Or WS_GROUP, 12, DlgH - 38, 110, 28, 301);
  Dummy := DMake(WC_BUTTON, '~Ejecter/charger', BS_PUSHBUTTON Or WS_TABSTOP, 130, DlgH - 38, 150, 28, 302);
  Dummy := DMake(WC_BUTTON, 'Fermer', BS_PUSHBUTTON Or BS_DEFAULT Or WS_TABSTOP, DlgW - 196, DlgH - 38, 90, 28, 2);
  Dummy := DMake(WC_BUTTON, 'Aide', BS_PUSHBUTTON Or WS_TABSTOP, DlgW - 98, DlgH - 38, 88, 28, 3);
  InfoFill(D);
  ModalLoop;
End;

Procedure DlgBlankOpen;
Var D : LongInt; S : String;
Begin
  DlgKind := DK_BLANK;
  If Not DlgCreate('Effacer un disque r'#130'inscriptible', 500, 280) Then Exit;
  D := ODrive;
  If (D < 0) Or (D >= NDrv) Or DrvIsLiveCd(D) Then D := BestDrive;
  Dummy := DLabel('~Graveur :', 12, 14, 80);
  DCombo(0, 96, 14, 392);
  FillDrives(0, D);
  Dummy := DLabel('Disque :', 12, 44, 80);
  DMedia := DMake(WC_STATIC, '', SS_TEXT Or DT_VCENTER, 96, 44, 290, 22, 0);
  Gray(DMedia);
  Dummy := DMake(WC_BUTTON, '~Examiner', BS_PUSHBUTTON Or WS_TABSTOP Or WS_GROUP, 398, 42, 90, 26, 301);
  DRadio(1, 'Effacement ~rapide (table des mati'#138'res : 1 '#133' 2 minutes)', 24, 96, 460, Not JFull, True);
  DRadio(2, 'Effacement ~complet (tout le disque : jusqu''a une heure)', 24, 120, 460, JFull, False);
  DCheck(3, '~Ejecter le disque '#133' la fin', 24, 156, 460, OEject);
  DButtons('Effacer');
  DiscRefresh(0);
  ModalLoop;
  If DlgRes <> 1 Then Exit;
  D := DSel[0];
  ODrive := D;
  JFull := DChk[2];
  JEject := DChk[3];
  JDrv := D;
  S := 'Effacement du disque';
  If JFull Then S := S + ' (complet)' Else S := S + ' (rapide)';
  StartJob(JK_BLANK, S, 'Graveur : ' + DrvName(D));
End;

Procedure DlgCopyOpen;
Var D, T : LongInt; F, S : String;
Begin
  DlgKind := DK_COPY;
  If Not DlgCreate('Copier un disque', 540, 340) Then Exit;
  D := 0;
  For T := NDrv - 1 DownTo 0 Do
    If DrvIsLiveCd(T) Then D := T;
  If NDrv > 0 Then D := MinL(D, NDrv - 1);
  Dummy := DLabel('~Source :', 12, 14, 80);
  DCombo(0, 96, 14, 432);
  FillDrives(0, D);
  Dummy := DLabel('Disque :', 12, 44, 80);
  DMedia := DMake(WC_STATIC, '', SS_TEXT Or DT_VCENTER, 96, 44, 330, 22, 0);
  Gray(DMedia);
  Dummy := DMake(WC_BUTTON, '~Examiner', BS_PUSHBUTTON Or WS_TABSTOP Or WS_GROUP, 438, 42, 90, 26, 301);
  DRadio(1, 'Dans un fichier ~image (.ISO), identique au disque', 12, 84, 510, True, True);
  DRadio(2, '~Directement sur un autre graveur (sans fichier)', 12, 176, 510, False, False);
  Dummy := DLabel('~Fichier :', 36, 110, 70);
  F := 'C:\COPIE.ISO';
  If LastDir <> '' Then F := LastDir + 'COPIE.ISO';
  DEdit(3, F, 110, 110, 300, 160);
  DBrowse(3, 5, 418, 110);
  DCheck(4, '~Puis graver l''image (sur le graveur ci-dessous)', 36, 140, 480, False);
  Dummy := DLabel('~Graveur :', 12, 210, 80);
  DCombo(5, 96, 210, 432);
  FillDrives(5, BestDrive);
  DButtons('Copier');
  DiscRefresh(0);
  ModalLoop;
  If DlgRes <> 1 Then Exit;
  JSrcDrv := DSel[0];
  ChainDrv := DSel[5];
  ChainBurn := DChk[4];
  If DChk[2] Then
  Begin
    { copie directe }
    If JSrcDrv = ChainDrv Then
    Begin
      Warn('Copie directe : le lecteur source et le graveur doivent '#136'tre deux lecteurs diff'#130'rents. '+
           'Avec un seul lecteur, copiez d''abord le disque dans un fichier image.');
      Exit;
    End;
    ODrive := ChainDrv;
    JSrcKind := SK_DISC;
    DSrcText := 'Source : ' + DrvName(JSrcDrv);
    DSrcText2 := 'Copie directe, secteur par secteur';
    If DlgBurn Then StartBurn;
    Exit;
  End;
  JFile := Trim(DVal[3]);
  If ExtOf(JFile) = '' Then JFile := JFile + '.ISO';
  If FileExists(JFile) Then
    If Ask('Le fichier ' + JFile + ' existe d'#130'j'#133'. Le remplacer ?', 'Copier un disque', MB_YESNO Or MB_QUERY) <> MBID_YES Then Exit;
  S := 'Lecteur source : ' + DrvName(JSrcDrv);
  StartJob(JK_COPY, 'Copie du disque dans ' + BaseName(JFile), S);
End;

Function InputBox(Title, Prompt : String; Var S : String) : Boolean;
Begin
  InputBox := False;
  DlgKind := DK_INPUT;
  DPrompt := Prompt;
  If Not DlgCreate(Title, 440, 136) Then Exit;
  Dummy := DLabel(Prompt, 12, 12, 416);
  DEdit(0, S, 12, 40, 416, 64);
  DButtons('OK');
  ModalLoop;
  If DlgRes <> 1 Then Exit;
  S := Trim(DVal[0]);
  InputBox := S <> '';
End;

Procedure DlgLogOpen;
Var I, H : LongInt;
Begin
  DlgKind := DK_LOG;
  If Not DlgCreate('Journal des op'#130'rations', 600, 400) Then Exit;
  H := DMake(WC_LISTBOX, '', WS_TABSTOP Or WS_GROUP, 12, 12, 576, 334, 150);
  DInfoBox := H;
  If LogN = 0 Then InfoAdd('(journal vide)');
  For I := MaxL(0, LogN - LogMax) To LogN - 1 Do InfoAdd(LogL[I Mod LogMax]);
  If LogN > 18 Then Dummy := WinSendMsg(H, LM_SETTOPINDEX, LogN - 18, 0);
  Dummy := DMake(WC_BUTTON, '~Enregistrer...', BS_PUSHBUTTON Or WS_TABSTOP Or WS_GROUP, 12, DlgH - 38, 130, 28, 301);
  Dummy := DMake(WC_BUTTON, '~Vider', BS_PUSHBUTTON Or WS_TABSTOP, 150, DlgH - 38, 90, 28, 302);
  Dummy := DMake(WC_BUTTON, 'Fermer', BS_PUSHBUTTON Or BS_DEFAULT Or WS_TABSTOP, DlgW - 98, DlgH - 38, 88, 28, 2);
  DCtl[0] := H;
  ModalLoop;
End;

Procedure ShowHelp(K : LongInt);
Var I, H : LongInt; T : String;
Begin
  If DlgFrm <> 0 Then
  Begin
    { aide demandee depuis une boite : l'aide de cette boite }
    MClr;
    Case DlgKind Of
      DK_BURN :
        Begin
          MAddS('Choisissez le graveur et la vitesse. La m'#130'thode automatique '#130'crit le disque entier d''un coup (DAO/SAO) ');
          MAddS('quand le graveur le permet, sinon piste par piste (TAO).'#10#10);
          MAddS('La simulation fait tout le travail laser '#130'teint : rien n''est '#130'crit. La v'#130'rification relit le disque ');
          MAddS('et le compare '#133' la source. Un disque finalis'#130' se lit partout, mais on ne peut plus rien y ajouter.');
        End;
      DK_PROPS :
        Begin
          MAddS('Le nom du volume (32 caract'#138'res), l'''#130'diteur et le pr'#130'parateur sont '#130'crits dans le descripteur ');
          MAddS('du volume. Joliet ajoute les noms longs.'#10#10);
          MAddS('Disque amor'#135'able : le BIOS charge l''image d''amorce (El Torito), par exemple OS2BOOT. Sans '#130'mulation, ');
          MAddS('indiquez le nombre de secteurs de 512 octets '#133' charger (0 : tout le fichier).');
        End;
      DK_INFO :
        Begin
          MAddS('Le lecteur : fabricant, branchement, supports lus et '#130'crits, vitesses, fonctions. Le disque ins'#130'r'#130' : ');
          MAddS('type, '#130'tat, capacit'#130', pistes et volume ISO 9660.'#10#10'Actualiser relit le disque ; Ejecter/charger ouvre ou referme le tiroir.');
        End;
      DK_BLANK :
        Begin
          MAddS('Seuls les CD-RW et DVD-RW s''effacent. L''effacement rapide efface la table des mati'#138'res (1 '#133' 2 minutes) ; ');
          MAddS('l''effacement complet r'#130#130'crit tout le disque.'#10#10'Un DVD+RW ne s''efface pas : on grave directement par-dessus.');
        End;
      DK_COPY :
        Begin
          MAddS('La copie dans un fichier image (.ISO) est identique au disque source, secteur par secteur ; Puis graver ');
          MAddS('encha'#140'ne la gravure de l''image.'#10#10'La copie directe lit le disque source pendant l'''#130'criture : ');
          MAddS('le lecteur source doit lire plus vite que le graveur n'''#130'crit.');
        End;
    Else
      Begin
        HelpText(MaxL(K, 0));
        For I := 0 To MinL(HelpN, 30) - 1 Do MAddS(HelpL[I] + #10);
      End;
    End;
    MShowO(DlgFrm, 'Aide', MB_OK Or MB_INFORMATION);
    Exit;
  End;
  DlgKind := DK_HELP;
  Case K Of
    1 : T := 'Aide sur les touches - ' + AppName;
    2 : T := 'Messages du graveur - ' + AppName;
  Else
    T := 'Aide g'#130'n'#130'rale - ' + AppName;
  End;
  If Not DlgCreate(T, 600, 400) Then Exit;
  H := DMake(WC_LISTBOX, '', WS_TABSTOP Or WS_GROUP, 12, 12, 576, 334, 150);
  DInfoBox := H;
  HelpText(K);
  For I := 0 To HelpN - 1 Do InfoAdd(HelpL[I]);
  Dummy := DMake(WC_BUTTON, '~Touches', BS_PUSHBUTTON Or WS_TABSTOP Or WS_GROUP, 12, DlgH - 38, 100, 28, 311);
  Dummy := DMake(WC_BUTTON, '~Messages', BS_PUSHBUTTON Or WS_TABSTOP, 120, DlgH - 38, 100, 28, 312);
  Dummy := DMake(WC_BUTTON, 'Fermer', BS_PUSHBUTTON Or BS_DEFAULT Or WS_TABSTOP, DlgW - 98, DlgH - 38, 88, 28, 2);
  DCtl[0] := H;
  ModalLoop;
End;

Procedure ShowAbout;
Begin
  DlgKind := DK_ABOUT;
  If Not DlgCreate('Informations sur le produit', 440, 260) Then Exit;
  Dummy := DMake(WC_BUTTON, 'OK', BS_PUSHBUTTON Or BS_DEFAULT Or WS_TABSTOP, (DlgW - 90) Div 2, DlgH - 38, 90, 28, 2);
  ModalLoop;
End;

{ Dessin propre a chaque boite (PH : hauteur de la boite) }
Procedure DlgPaint;
Var Y : LongInt;
Begin
  Case DlgKind Of
    DK_BURN :
      Begin
        BigDisc(12, 10);
        OutTxt(56, 10, Fit(DSrcText, DlgW - 66), CLR_DARKBLUE, CLR_PALEGRAY);
        OutTxt(56, 30, Fit(DSrcText2, DlgW - 66), CLR_BLACK, CLR_PALEGRAY);
        GroupBox(12, 160, DlgW - 24, 116, 'Options');
        If (NDrv > 0) And Not MmcOk Then
          OutTxt(12, 290, 'Le noyau ne passe pas les commandes ATAPI.', CLR_RED, CLR_PALEGRAY);
      End;
    DK_PROPS :
      If PrjType = PT_DATA Then
      Begin
        GroupBox(12, 132, DlgW - 24, 146, 'D'#130'marrage');
        OutTxt(378, 18, '(32 car. au plus)', CLR_DARKGRAY, CLR_PALEGRAY);
        OutTxt(12, 288, 'Noms ISO 9660 : 8.3 en majuscules (calcul'#130's).', CLR_DARKGRAY, CLR_PALEGRAY);
      End
      Else OutTxt(12, 86, 'Le CD-TEXT n''est pas '#130'crit (titres dans le projet).', CLR_DARKGRAY, CLR_PALEGRAY);
    DK_BLANK :
      Begin
        GroupBox(12, 74, DlgW - 24, 74, 'M'#130'thode');
        OutTxt(12, 186, 'Tout le contenu du disque sera perdu.', CLR_DARKRED, CLR_PALEGRAY);
      End;
    DK_ABOUT :
      Begin
        BigDisc(24, 20);
        Y := 18;
        OutTxt(80, Y, AppName + ' ' + AppVer, CLR_DARKBLUE, CLR_PALEGRAY);
        OutTxt(80, Y + 20, 'pour OS2-Zero', CLR_BLACK, CLR_PALEGRAY);
        OutTxt(80, Y + 48, 'ISO 9660, Joliet, El Torito, CD audio,', CLR_BLACK, CLR_PALEGRAY);
        OutTxt(80, Y + 66, 'images ISO et BIN/CUE, copie,', CLR_BLACK, CLR_PALEGRAY);
        OutTxt(80, Y + 84, 'effacement ; commandes MMC (ATAPI).', CLR_BLACK, CLR_PALEGRAY);
        OutTxt(80, Y + 112, 'Sylvain Maltais', CLR_BLACK, CLR_PALEGRAY);
        OutTxt(80, Y + 130, 'www.gladir.com/os2-0', CLR_DARKBLUE, CLR_PALEGRAY);
        If MmcOk Then
          OutTxt(80, Y + 158, 'Lecteurs ATAPI trouv'#130's : ' + IStr(NDrv), CLR_DARKGREEN, CLR_PALEGRAY)
        Else OutTxt(80, Y + 158, 'Noyau sans passage ATAPI', CLR_DARKRED, CLR_PALEGRAY);
      End;
  End;
End;

Procedure DlgControl(Id, Code : LongInt);
Begin
  Case DlgKind Of
    DK_BURN :
      If (Id = 100) And (Code = CBN_LBSELECT) Then
      Begin
        DiscRefresh(0);
        If ProfIsDVD(UiDisc.Prof) <> BurnDvd Then
        Begin
          BurnDvd := ProfIsDVD(UiDisc.Prof);
          FillSpeeds(1, BurnDvd);
        End;
      End;
    DK_BLANK, DK_COPY :
      If (Id = 100) And (Code = CBN_LBSELECT) Then DiscRefresh(0);
    DK_INFO :
      If (Id = 100) And (Code = CBN_LBSELECT) Then InfoFill(DComboGet(0));
    DK_PROPS :
      If (Id = 104) And (Code = BN_CLICKED) And (DCtl[5] <> 0) Then
      Begin
        Dummy := WinEnableWindow(DCtl[5], WinSendMsg(DCtl[4], BM_QUERYCHECK, 0, 0));
        Dummy := WinEnableWindow(DCtl[6], WinSendMsg(DCtl[4], BM_QUERYCHECK, 0, 0));
        Dummy := WinEnableWindow(DCtl[7], WinSendMsg(DCtl[4], BM_QUERYCHECK, 0, 0));
      End;
  End;
End;

Procedure DlgCommand(Id : LongInt);
Var S, F : String; T : Text; I, R : LongInt; Ok : Boolean;
Begin
  Case Id Of
    1 :
      Begin
        Case DlgKind Of
          DK_BURN, DK_BLANK :
            If Not DriveUsable(DSel[0], DlgFrm) Then Exit;
          DK_COPY :
            Begin
              If Not MmcOk Then
              Begin
                DriveUsable(0, DlgFrm);
                Exit;
              End;
              If DChk[2] Or DChk[4] Then
              Begin
                If DChk[2] And (DSel[5] = DSel[0]) Then
                Begin
                  MClr;
                  MAddS('La copie directe demande deux lecteurs : choisissez un autre graveur, ou copiez dans une image.');
                  MShowO(DlgFrm, AppName, MB_OK Or MB_WARNING);
                  Exit;
                End;
                If Not DriveUsable(DSel[5], DlgFrm) Then Exit;
              End;
              If DChk[1] And (Trim(DVal[3]) = '') Then Exit;
            End;
          DK_PROPS :
            If (PrjType = PT_DATA) And DChk[4] Then
            Begin
              S := Trim(DVal[5]);
              If (S = '') Or Not FileExists(S) Then
              Begin
                MClr;
                MAddS('Disque amor'#135'able : choisissez un fichier d''image d''amorce existant (ex. C:\OS2BOOT, ou une image de disquette).');
                MShowO(DlgFrm, AppName, MB_OK Or MB_WARNING);
                Exit;
              End;
            End;
        End;
        DlgDone := True;
      End;
    3 :
      Case DlgKind Of
        DK_HELP, DK_LOG, DK_ABOUT : ShowHelp(0);
      Else
        ShowHelp(-1);
      End;
    301 :
      Case DlgKind Of
        DK_BURN :
          Begin
            DiscRefresh(0);
            If ProfIsDVD(UiDisc.Prof) <> BurnDvd Then
            Begin
              BurnDvd := ProfIsDVD(UiDisc.Prof);
              FillSpeeds(1, BurnDvd);
            End;
          End;
        DK_BLANK, DK_COPY : DiscRefresh(0);
        DK_INFO : InfoFill(DComboGet(0));
        DK_LOG :
          Begin
            F := 'C:\GRAVEUR.LOG';
            If FileBox(8, DlgFrm, F) Then
            Begin
              Assign(T, F);
              Rewrite(T);
              If IOResult = 0 Then
              Begin
                For I := MaxL(0, LogN - LogMax) To LogN - 1 Do WriteLn(T, LogL[I Mod LogMax]);
                Close(T);
                R := IOResult;
                MClr;
                MAddS('Journal enregistr'#130' dans ' + F + '.');
                MShowO(DlgFrm, AppName, MB_OK Or MB_INFORMATION);
              End
              Else
              Begin
                MClr;
                MAddS('Impossible de cr'#130'er ' + F + '.');
                MShowO(DlgFrm, AppName, MB_OK Or MB_ERROR);
              End;
            End;
          End;
      End;
    302 :
      Case DlgKind Of
        DK_INFO :
          Begin
            I := DComboGet(0);
            If MmcOk And (I >= 0) And (I < NDrv) Then
            Begin
              { pas de disque (02/3A/xx, tiroir ouvert) : on referme ; sinon ejection }
              Ok := MmcTur(I);
              If Not Ok And (LastKey = 6) Then Ok := MmcTur(I);   { attention : disque change }
              If Not Ok And (LastKey = 2) And (LastAsc = $3A) Then
              Begin
                Ok := MmcEject(I, True);
              End
              Else Ok := MmcEject(I, False);
              If Not Ok Then
              Begin
                MClr;
                MAddS('Commande refus'#130'e : ' + SenseText);
                MShowO(DlgFrm, AppName, MB_OK Or MB_WARNING);
              End
              Else InfoFill(I);
            End;
          End;
        DK_LOG :
          Begin
            LogN := 0;
            Dummy := WinSendMsg(DInfoBox, LM_DELETEALL, 0, 0);
          End;
      End;
    311 : If DlgKind = DK_HELP Then
          Begin
            HelpText(1);
            SetText(DlgFrm, 'Aide sur les touches - ' + AppName);
            Dummy := WinSendMsg(DInfoBox, LM_DELETEALL, 0, 0);
            For I := 0 To HelpN - 1 Do InfoAdd(HelpL[I]);
          End;
    312 : If DlgKind = DK_HELP Then
          Begin
            HelpText(2);
            SetText(DlgFrm, 'Messages du graveur - ' + AppName);
            Dummy := WinSendMsg(DInfoBox, LM_DELETEALL, 0, 0);
            For I := 0 To HelpN - 1 Do InfoAdd(HelpL[I]);
          End;
  End;
End;

{ ==================================================================== }
{ Commandes                                                            }
{ ==================================================================== }

{ Dossier qui recoit les ajouts }
Function TargetDir : LongInt;
Var N : LongInt;
Begin
  TargetDir := 0;
  If PrjType = PT_AUDIO Then Exit;
  N := SelNode;
  If N < 0 Then Exit;
  If Nodes[N].Kind = NK_DIR Then TargetDir := N Else TargetDir := Nodes[N].Par;
End;

Procedure AddReport;
Var S : String;
Begin
  S := '';
  If AddFull Then S := 'Le projet est plein (' + IStr(NMax) + ' '#130'l'#130'ments au plus) : une partie n''a pas '#130't'#130' ajout'#130'e.';
  If AddSkip > 0 Then
  Begin
    If S <> '' Then S := S + #10#10;
    S := S + IStr(AddSkip) + ' fichier(s) refus'#130'(s).';
    If AddMsg <> '' Then S := S + #10#10 + AddMsg;
  End;
  If S <> '' Then Warn(S);
End;

Procedure AddBegin;
Begin
  AddCount := 0; AddSkip := 0; AddFull := False; AddMsg := '';
End;

Function SaveAs : Boolean;
Var S : String;
Begin
  SaveAs := False;
  S := PrjFile;
  If S = '' Then S := VolName + '.GRV';
  If Not FileBox(3, Frame, S) Then Exit;
  If FileExists(S) And (UpStr(S) <> UpStr(PrjFile)) Then
    If Ask('Le fichier ' + S + ' existe d'#130'j'#133'. Le remplacer ?', AppName, MB_YESNO Or MB_QUERY) <> MBID_YES Then Exit;
  If Not SaveProject(S) Then
  Begin
    Warn('Impossible d'''#130'crire ' + S + '.');
    Exit;
  End;
  PrjFile := S;
  Dirty := False;
  FrameTitle;
  SaveAs := True;
End;

Function DoSave : Boolean;
Begin
  If PrjFile = '' Then
  Begin
    DoSave := SaveAs;
    Exit;
  End;
  DoSave := False;
  If SaveProject(PrjFile) Then
  Begin
    Dirty := False;
    FrameTitle;
    DoSave := True;
  End
  Else Warn('Impossible d'''#130'crire ' + PrjFile + '.');
End;

{ Projet modifie : l'enregistrer ? (faux : abandonner l'action) }
Function CanDiscard : Boolean;
Var R : LongInt;
Begin
  CanDiscard := True;
  If Not Dirty Or (NNode <= 1) Then Exit;
  R := Ask('Le projet a '#130't'#130' modifi'#130'. L''enregistrer ?', AppName, MB_YESNOCANCEL Or MB_QUERY);
  If R = MBID_YES Then CanDiscard := DoSave
  Else If R <> MBID_NO Then CanDiscard := False;
End;

Procedure NewProject(T : LongInt);
Begin
  PrjNew(T);
  TSel := 0; TTop := 0;
  SetText(HVol, VolName);
  FillMedia;
  ProjectChanged;
End;

Procedure OpenProject(N : String);
Var Miss : LongInt; Err : String;
Begin
  Miss := 0; Err := '';
  If Not LoadProject(N, Miss, Err) Then
  Begin
    If Err = '' Then Err := 'fichier illisible';
    Warn('Impossible d''ouvrir ' + N + ' : ' + Err);
    PrjNew(PT_DATA);
  End
  Else
  Begin
    PrjFile := N;
    Dirty := False;
    If Miss > 0 Then Warn(IStr(Miss) + ' fichier(s) du projet sont introuvables : ils ont '#130't'#130' retir'#130's.');
  End;
  TSel := 0; TTop := 0;
  SetText(HVol, VolName);
  FillMedia;
  ProjectChanged;
End;

Function NameOk(S : String) : Boolean;
Var I : LongInt;
Begin
  NameOk := False;
  If S = '' Then Exit;
  For I := 1 To Length(S) Do
    If (S[I] < ' ') Or (Pos(S[I], '\/:*?"<>|') > 0) Then
    Begin
      Warn('Un nom ne peut pas contenir les caract'#138'res \ / : * ? " < > |');
      Exit;
    End;
  NameOk := True;
End;

{ Image de sortie : nom propose, confirmation }
Function ImageTarget(Mode : LongInt; Var F : String) : Boolean;
Begin
  ImageTarget := False;
  If Not FileBox(Mode, Frame, F) Then Exit;
  If FileExists(F) Then
    If Ask('Le fichier ' + F + ' existe d'#130'j'#133'. Le remplacer ?', AppName, MB_YESNO Or MB_QUERY) <> MBID_YES Then Exit;
  ImageTarget := True;
End;

Function CheckProject : Boolean;
Var S : String;
Begin
  CheckProject := False;
  If PrjType = PT_DATA Then BootSync;
  S := ProjectCheck;
  If S <> '' Then
  Begin
    ProjectChanged;
    Warn(S);
    Exit;
  End;
  Recalc;
  If PrjType = PT_DATA Then
  Begin
    If IsoDeep Then
      If Ask('L''arbre a plus de 8 niveaux : ISO 9660 niveau 1 l''interdit (Joliet les accepte). Continuer ?',
             AppName, MB_YESNO Or MB_WARNING) <> MBID_YES Then Exit;
  End;
  CheckProject := True;
End;

Procedure CmdDo(Id : LongInt);
Var N, T, K, P : LongInt; S, F : String;
Begin
  If Running Or (ModalDepth > 0) Then Exit;
  N := SelNode;
  Case Id Of
    cmNewData : If CanDiscard Then NewProject(PT_DATA);
    cmNewAudio : If CanDiscard Then NewProject(PT_AUDIO);
    cmOpen :
      If CanDiscard Then
      Begin
        S := PrjFile;
        If FileBox(0, Frame, S) Then OpenProject(S);
      End;
    cmSave : DoSave;
    cmSaveAs : SaveAs;
    cmQuit : Dummy := WinPostMsg(Client, WM_CLOSE, 0, 0);
    cmAddFiles :
      Begin
        S := '';
        If FileBox(2, Frame, S) Then
        Begin
          AddBegin;
          T := TargetDir;
          For K := 0 To FbNSel - 1 Do
            If Not AddFull Then AddFile(T, FbSel[K]);
          If T >= 0 Then Nodes[T].Open := True;
          ProjectChanged;
          AddReport;
        End;
      End;
    cmAddDir :
      If PrjType = PT_DATA Then
      Begin
        S := '';
        If FileBox(1, Frame, S) Then
        Begin
          AddBegin;
          T := TargetDir;
          AddFolder(T, S, FbContent);
          Nodes[T].Open := True;
          ProjectChanged;
          AddReport;
        End;
      End
      Else
      Begin
        S := '';
        If FileBox(1, Frame, S) Then
        Begin
          AddBegin;
          AddFolder(0, S, True);
          ProjectChanged;
          AddReport;
        End;
      End;
    cmNewDir :
      If PrjType = PT_DATA Then
      Begin
        S := 'Nouveau dossier';
        If TargetDir = 0 Then F := 'Nom du dossier (dans la racine du disque) :'
        Else F := 'Nom du dossier (dans ' + Nodes[TargetDir].Name + ') :';
        If InputBox('Nouveau dossier', F, S) Then
          If NameOk(S) Then
          Begin
            T := TargetDir;
            K := NodeAdd(T, NK_DIR, S, '', 0, NowDos);
            If K < 0 Then Warn('Le projet est plein.')
            Else
            Begin
              Nodes[T].Open := True;
              ProjectChanged;
              SelectNode(K);
              TreeSync;
              UpdateUI;
            End;
          End;
      End;
    cmRename :
      If N = 0 Then CmdDo(cmProps)
      Else If (N > 0) And (N <> CatNode) Then
      Begin
        S := Nodes[N].Name;
        If PrjType = PT_AUDIO Then F := 'Titre de la piste :' Else F := 'Nouveau nom :';
        If InputBox('Renommer', F, S) Then
          If NameOk(S) Then
          Begin
            Nodes[N].Name := UniqueName(Nodes[N].Par, S, N);
            Dirty := True;
            ProjectChanged;
          End;
      End;
    cmRemove :
      If N > 0 Then
      Begin
        If (Nodes[N].Kind = NK_DIR) And (ChildCount(N) > 0) Then
          If Ask('Retirer le dossier ' + Nodes[N].Name + ' et tout son contenu du projet ?'#10#10 +
                 '(Les fichiers du disque dur ne sont pas effac'#130's.)', AppName, MB_YESNO Or MB_QUERY) <> MBID_YES Then Exit;
        If (N = CatNode) Or (N = BootNode) Then
        Begin
          If Ask('Cet '#130'l'#130'ment sert au d'#130'marrage : le disque ne sera plus amor'#135'able. Continuer ?',
                 AppName, MB_YESNO Or MB_QUERY) <> MBID_YES Then Exit;
          OBoot := False;
          NodeDelete(N);
          BootSync;
        End
        Else NodeDelete(N);
        { la selection reste sur la meme ligne (l'element suivant) : les
          numeros des noeuds ont change, on refait la liste d'abord }
        K := TSel;
        TSel := -1;
        BuildVis;
        TSel := MinL(K, VisN - 1);
        ProjectChanged;
      End;
    cmUp, cmDown :
      If (PrjType = PT_AUDIO) And (N > 0) Then
      Begin
        If Id = cmUp Then K := TSel - 1 Else K := TSel + 1;
        If (K >= 0) And (K < VisN) Then
        Begin
          T := Vis[K];
          NodeSwap(N, T);
          ProjectChanged;
          SelectNode(T);
          TreeSync;
          UpdateUI;
        End;
      End;
    cmExpand, cmCollapse :
      Begin
        For K := 1 To NNode - 1 Do
          If Nodes[K].Kind = NK_DIR Then Nodes[K].Open := Id = cmExpand;
        ProjectChanged;
      End;
    cmClear :
      If Ask('Retirer tous les '#130'l'#130'ments du projet ?', AppName, MB_YESNO Or MB_QUERY) = MBID_YES Then
      Begin
        S := VolName;
        PrjNew(PrjType);
        VolName := S;
        Dirty := True;
        ProjectChanged;
      End;
    cmProps : DlgPropsOpen;
    cmBurn :
      If CheckProject Then
      Begin
        If PrjType = PT_AUDIO Then JSrcKind := SK_AUDIO Else JSrcKind := SK_PRJ;
        If (MediaCap > 0) And (TotSecs > MediaCap) Then
          If Ask('Le projet d'#130'passe la capacit'#130' du support choisi. Graver quand m'#136'me ?', AppName,
                 MB_YESNO Or MB_WARNING) <> MBID_YES Then Exit;
        If PrjType = PT_AUDIO Then DSrcText := 'Source : CD audio ' + VolName
        Else DSrcText := 'Source : projet ' + VolName;
        If PrjType = PT_AUDIO Then DSrcText2 := IStr(TotFiles) + ' piste(s), ' + MsfText(TotSecs)
        Else DSrcText2 := IStr(TotFiles) + ' fichier(s), ' + SecText(TotSecs) + ' (' + IStr(TotSecs) + ' secteurs)';
        If DlgBurn Then StartBurn;
      End;
    cmMakeImg :
      If CheckProject Then
      Begin
        If PrjType = PT_AUDIO Then
        Begin
          F := VolName + '.BIN';
          If LastDir <> '' Then F := LastDir + F;
          If ImageTarget(7, F) Then
          Begin
            JFile := F;
            StartJob(JK_BINCUE, 'Cr'#130'ation de l''image BIN/CUE', 'Fichier : ' + F);
          End;
        End
        Else
        Begin
          F := VolName + '.ISO';
          If LastDir <> '' Then F := LastDir + F;
          If ImageTarget(5, F) Then
          Begin
            JFile := F;
            JSrcKind := SK_PRJ;
            StartJob(JK_ISO, 'Cr'#130'ation de l''image ISO', 'Fichier : ' + F);
          End;
        End;
      End;
    cmBurnIso :
      Begin
        S := '';
        If FileBox(4, Frame, S) Then
        Begin
          JFile := S;
          JSrcKind := SK_FILE;
          K := FileLen(S);
          DSrcText := 'Source : image ' + S;
          If K >= 0 Then DSrcText2 := SizeText(K) + ' (' + IStr((K + 2047) Div 2048) + ' secteurs)'
          Else DSrcText2 := '';
          If DlgBurn Then StartBurn;
        End;
      End;
    cmCopy :
      Begin
        DSrcText := 'Source : disque du lecteur choisi';
        DSrcText2 := 'Copie secteur par secteur';
        DlgCopyOpen;
      End;
    cmBlank : DlgBlankOpen;
    cmInfo : DlgInfoOpen;
    cmEject :
      If Not MmcOk Then Warn('Le noyau ne passe pas les commandes ATAPI aux lecteurs.')
      Else If (ODrive >= 0) And (ODrive < NDrv) Then
      Begin
        If Not MmcEject(ODrive, False) Then Warn('Ejection refus'#130'e : ' + SenseText);
      End;
    cmRescan :
      Begin
        ScanDrives;
        If Not MmcOk Then Warn('Le noyau ne passe pas les commandes ATAPI (KrnDiskCtl 23 et 24) : la gravure est impossible, ' +
                               'la cr'#130'ation des images reste possible.')
        Else
        Begin
          MClr;
          MAddS(IStr(NDrv) + ' lecteur(s) ATAPI :'#10);
          For K := 0 To NDrv - 1 Do MAddS(#10 + DriveLine(K));
          MShow(AppName, MB_OK Or MB_INFORMATION);
        End;
      End;
    cmLog : DlgLogOpen;
    cmSim : Begin OSim := Not OSim; UpdateUI; End;
    cmVerify : Begin OVerify := Not OVerify; UpdateUI; End;
    cmFinal : Begin OFinal := Not OFinal; UpdateUI; End;
    cmEjectEnd : Begin OEject := Not OEject; UpdateUI; End;
    cmModeAuto : Begin OMode := 0; UpdateUI; End;
    cmModeDao : Begin OMode := 1; UpdateUI; End;
    cmModeTao : Begin OMode := 2; UpdateUI; End;
    cmHelp : ShowHelp(0);
    cmHelpKeys : ShowHelp(1);
    cmHelpErr : ShowHelp(2);
    cmAbout : ShowAbout;
  End;
End;

{ Touches de la fenetre principale }
Function KeyMain(Mp1, Mp2 : LongInt) : Boolean;
Var Fl, Vk, Ch : LongInt; C : Char;
Begin
  KeyMain := True;
  Fl := Lo16(Mp1); Vk := Hi16(Mp2); Ch := Lo16(Mp2) And 255;
  If (Fl And KC_KEYUP) <> 0 Then
  Begin
    KeyMain := False;
    Exit;
  End;
  If (Fl And KC_VIRTUALKEY) <> 0 Then
  Begin
    Case Vk Of
      VK_F1 : Begin CmdDo(cmHelp); Exit; End;
      VK_F2 : Begin CmdDo(cmRename); Exit; End;
      VK_F3 : Begin CmdDo(cmQuit); Exit; End;
      VK_F5 : Begin CmdDo(cmRescan); Exit; End;
      VK_INSERT : Begin CmdDo(cmAddFiles); Exit; End;
      VK_DELETE :
        If WinQueryFocus(HWND_DESKTOP) = HTree Then
        Begin
          CmdDo(cmRemove);
          Exit;
        End;
      VK_NEWLINE, VK_ENTER :
        If (Fl And $20) <> 0 Then
        Begin
          CmdDo(cmProps);
          Exit;
        End;
    End;
  End;
  If ((Fl And KC_CTRL) <> 0) And (Ch > 0) Then
  Begin
    If Ch < 32 Then C := Chr(Ch + 64) Else C := UpCase(Chr(Ch));
    Case C Of
      'N' : CmdDo(cmNewData);
      'O' : CmdDo(cmOpen);
      'S' : CmdDo(cmSave);
      'D' : CmdDo(cmAddDir);
      'R' : CmdDo(cmNewDir);
      'G' : CmdDo(cmBurn);
      'I' : CmdDo(cmMakeImg);
      'F' : CmdDo(cmInfo);
      'E' : CmdDo(cmEject);
      'J' : CmdDo(cmLog);
    Else
      KeyMain := False;
    End;
    Exit;
  End;
  KeyMain := False;
End;

{ Nom du volume tape dans le champ }
Procedure VolChanged;
Var S : String;
Begin
  S := Trim(CtlText(HVol));
  If PrjType = PT_DATA Then S := UpStr(S);
  If S <> VolName Then
  Begin
    VolName := S;
    Dirty := True;
    FrameTitle;
    If HTree <> 0 Then Dummy := WinInvalidateRect(HTree, 0, 0);
  End;
End;

Procedure MediaChanged;
Var K : LongInt; S : String;
Begin
  K := WinSendMsg(HMedia, LM_QUERYSELECTION, -1, 0);
  If K < 0 Then Exit;
  If PrjType = PT_AUDIO Then
  Begin
    If K = 2 Then K := 4;
  End;
  MediaSel := K;
  If MediaSel = 4 Then
  Begin
    InsSecs := 0;
    If MmcOk And (NDrv > 0) Then
    Begin
      K := ODrive;
      If (K < 0) Or (K >= NDrv) Then K := BestDrive;
      S := DiscText(K);
      If UiDisc.Prof >= 0 Then
      Begin
        If (UiDisc.Status = 0) And (UiDisc.Free > 0) Then InsSecs := UiDisc.Free
        Else If MediaClass(UiDisc.Prof) = 4 Then InsSecs := UiDisc.Cap;
      End;
      If InsSecs = 0 Then
      Begin
        If (UiDisc.Prof > 0) And Not ProfWritable(UiDisc.Prof) Then
          Warn('Disque dans ' + DrvName(K) + ' : ' + S + '.'#10#10'Ce disque n''est pas inscriptible. Ins'#130'rez un disque vierge.')
        Else If (UiDisc.Prof >= 0) And UiDisc.InfoOk And (UiDisc.Status = 2) And
           (UiDisc.Prof <> $0A) And (UiDisc.Prof <> $13) And (UiDisc.Prof <> $14) And (UiDisc.Prof <> $17) Then
          Warn('Disque dans ' + DrvName(K) + ' : ' + S + '.'#10#10'Ce disque est ferm'#130' : plus rien ne peut y '#136'tre '#130'crit. Ins'#130'rez un disque vierge.')
        Else If (UiDisc.Prof >= 0) And UiDisc.InfoOk And (UiDisc.Status = 2) Then
          Warn('Disque dans ' + DrvName(K) + ' : ' + S + '.'#10#10'Ce disque est ferm'#130' : effacez-le d''abord (Graveur, Effacer un disque r'#130'inscriptible).')
        Else
          Warn('Disque dans ' + DrvName(K) + ' : ' + S + '.'#10#10'Sa capacit'#130' libre est inconnue.');
      End;
    End
    Else Warn('Aucun graveur accessible : la capacit'#130' du disque ins'#130'r'#130' est inconnue.');
  End;
  RedrawGauge;
End;

Function MainProc(H, Msg0, Mp1, Mp2 : LongInt) : LongInt;
Var Id : LongInt;
Begin
  MainProc := 0;
  Case Msg0 Of
    WM_PAINT : PaintMain(H);
    WM_ERASEBACKGROUND : MainProc := 0;
    WM_COMMAND :
      Begin
        Id := Lo16(Mp1);
        Case Id Of
          ID_ADDF : CmdDo(cmAddFiles);
          ID_ADDD : CmdDo(cmAddDir);
          ID_NEWD : CmdDo(cmNewDir);
          ID_REN : CmdDo(cmRename);
          ID_DEL : CmdDo(cmRemove);
          ID_UP : CmdDo(cmUp);
          ID_DOWN : CmdDo(cmDown);
          ID_PROPS : CmdDo(cmProps);
          ID_BURN : CmdDo(cmBurn);
          ID_MKIMG : CmdDo(cmMakeImg);
          ID_INFO : CmdDo(cmInfo);
          ID_HELPB : CmdDo(cmHelp);
        Else
          CmdDo(Id);
        End;
      End;
    WM_CONTROL :
      If Not Filling Then
      Begin
        Id := Lo16(Mp1);
        If (Id = ID_MEDIA) And (Hi16(Mp1) = CBN_LBSELECT) Then MediaChanged
        Else If Id = ID_VOL Then VolChanged;
      End;
    WM_CHAR :
      If Not KeyMain(Mp1, Mp2) Then MainProc := WinDefWindowProc(H, Msg0, Mp1, Mp2) Else MainProc := 1;
    WM_CLOSE :
      Begin
        If Running Then
        Begin
          Warn('Un travail est en cours : annulez-le d''abord.');
          Exit;
        End;
        VolChanged;
        If Not CanDiscard Then Exit;
        Dummy := WinPostMsg(H, WM_QUIT, 0, 0);
      End;
  Else
    MainProc := WinDefWindowProc(H, Msg0, Mp1, Mp2);
  End;
End;

{ ==================================================================== }
{ Programme principal                                                  }
{ ==================================================================== }

Var
  Fl, K, Sw, Sh, Fw, Fh, Dsk, Map : LongInt;
  Rc : Array[0..3] Of LongInt;
  S, ArgF : String;
  ShowUsage : Boolean;

BEGIN
  Running := False; Filling := False; MenuH := 0; Client := 0; HTree := 0; HSb := 0;
  ModalDepth := 0; DlgFrm := 0; DlgKind := DK_NONE; DOwner := 0; ProgFrame := 0;
  LogN := 0; VisN := 0; TTop := 0; TSel := 0; TFocus := False;
  ODrive := 0; OSpeed := 0; OMode := 0; OSim := False; OVerify := True; OFinal := True; OEject := True;
  MediaSel := 1; InsSecs := 0; LastDir := ''; FbContent := False;
  JState := JS_IDLE; JQuiet := False; AnWait := 30000; JFull := False; ChainBurn := False;
  DMedia := 0; DInfoBox := 0; PopH := 0; BtnType := -1;
  PrjNew(PT_DATA);
  ShowUsage := False; ArgF := '';
  For K := 1 To ParamCount Do
  Begin
    S := ParamStr(K);
    If (S = '/?') Or (S = '-?') Then ShowUsage := True
    Else If ArgF = '' Then ArgF := S;
  End;
  ScanDrives;
  ODrive := BestDrive;
  { systeme demarre du CD : C: est en lecture seule ; les images et les
    projets vont par defaut sur le premier disque suivant (D:...) }
  If Not HdBootF Then
  Begin
    Dsk := 0; Map := 0;
    If DosQueryCurrentDisk(LongInt(@Dsk), LongInt(@Map)) = 0 Then
      For K := 25 DownTo 3 Do
        If ((Map Shr K) And 1) <> 0 Then LastDir := Chr(65 + K) + ':\';
  End;
  If MmcOk Then LogAdd('Graveur CD/DVD : ' + IStr(NDrv) + ' lecteur(s) ATAPI.')
  Else LogAdd('Graveur CD/DVD : le noyau ne passe pas les commandes ATAPI (KrnDiskCtl 23/24).');
  For K := 0 To NDrv - 1 Do LogAdd('  ' + DriveLine(K));
  Hab := WinInitialize(0);
  Hmq := WinCreateMsgQueue(Hab, 64);
  Dummy := WinRegisterClass(Hab, Z('GrvMain'), LongInt(@MainProc), 0, 0);
  Dummy := WinRegisterClass(Hab, Z('GrvTree'), LongInt(@TreeProc), 0, 0);
  Dummy := WinRegisterClass(Hab, Z('GrvDlg'), LongInt(@DlgProc), 0, 0);
  Dummy := WinRegisterClass(Hab, Z('GrvFDlg'), LongInt(@FbProc), 0, 0);
  Dummy := WinRegisterClass(Hab, Z('GrvProg'), LongInt(@ProgProc), 0, 0);
  Fl := FCF_TITLEBAR Or FCF_SYSMENU Or FCF_MINBUTTON Or FCF_DLGBORDER Or FCF_TASKLIST;
  Frame := WinCreateStdWindow(HWND_DESKTOP, 0, LongInt(@Fl), Z('GrvMain'), Z2(AppName), 0, 0, 0, LongInt(@Client));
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
  ProjectChanged;
  Dummy := WinSetFocus(HWND_DESKTOP, HTree);
  If ShowUsage Then
  Begin
    MClr;
    MAddS('GRAVEUR [projet.GRV | image.ISO] [/?]'#10#10);
    MAddS('  projet.GRV   projet '#133' ouvrir'#10);
    MAddS('  image.ISO    image '#133' graver (la bo'#140'te Graver s''ouvre)');
    MShow(AppName, MB_OK Or MB_INFORMATION);
  End;
  If ArgF <> '' Then
  Begin
    If UpStr(ExtOf(ArgF)) = 'ISO' Then
    Begin
      JFile := ArgF;
      JSrcKind := SK_FILE;
      K := FileLen(ArgF);
      DSrcText := 'Source : image ' + ArgF;
      If K >= 0 Then DSrcText2 := SizeText(K) Else DSrcText2 := '';
      If K < 0 Then Warn('Image introuvable : ' + ArgF)
      Else If DlgBurn Then StartBurn;
    End
    Else OpenProject(ArgF);
  End;
  While WinGetMsg(Hab, LongInt(@Qmsg), 0, 0, 0) <> 0 Do Dummy := WinDispatchMsg(Hab, LongInt(@Qmsg));
  Dummy := WinDestroyWindow(Frame);
END.
