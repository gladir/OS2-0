{ @author: Sylvain Maltais (support@gladir.com)
  @created: 2026
  @website(https://www.gladir.com/os2-0)
  @abstract(Target: OS2PC -COS2)
  @description: APPLE2 - Emulateur Apple II (II+ et carte langage) pour
                OS2-Zero : 6502, video texte, basse et haute resolution,
                haut-parleur, manettes, lecteur Disk II ; ROM maison
                (moniteur et BASIC) ecrite en Pascal (APPS/APPLEROM.PAS).
}

{ Compilation : OS2PC -Q APPS\APPLE2.PAS APPLE2.EXE
  Banc d'essai sous Linux : fpc -Mtp -O1 -oapple2 APPS/APPLE2.PAS
    apple2 /RUN rom script      demarre la machine avec la ROM et execute
                                le script (t texte : frappe, w n : attendre
                                n trames, b fichier.bin : charger, d
                                fichier.dsk : inserer, s : ecran sur la
                                sortie, p f.ppm : image, q : fin)

Fonctionnement

  La machine emulee est un Apple II+ de 48 Ko avec carte langage (16 Ko
  de RAM en $D000-$FFFF, commutee par $C080-$C08F), soit 64 Ko de RAM :

  - 6502 NMOS complet (codes documentes, mode decimal, nombre de cycles
    de chaque instruction et page franchie), 1 MHz : 17030 cycles par
    trame de 60 Hz. Les codes non documentes avancent sans rien faire ;
    le code $02 (absent du 6502) sert aux services de l'emulateur
    (amorce du Disk II), ce qui ne gene aucun programme.
  - ROM : 14 Ko de $C800 a $FFFF (demande 153 ; 12 Ko de $D000 a $FFFF
    avant), lus dans C:\APPLE2\OS2ZERO.ROM : les 2 premiers Ko sont une
    banque de ROM maison en $C800-$CFFF, toujours visible (aucune carte
    emulee n'a de ROM d'extension $C800). C'est
    la ROM MAISON d'OS2-Zero, ecrite en Pascal (APPS/APPLEROM.PAS) et
    compilee par OS2PC -CAPPLEIIROM (compilateur Pascal -> 6502 R65,
    inclus dans OS2PC) : moniteur compatible (points d'entree COUT,
    RDKEY, GETLN, HOME, PLOT, PRBYTE... aux adresses d'origine, page 3,
    moniteur interactif : examen, depot, G, M, L absent) et BASIC
    compatible Applesoft (memes jetons, memes adresses de la page zero,
    memes messages d'erreur, nombres en 5 octets). Elle ne reprend
    aucun octet des ROM d'Apple ni de Microsoft. Une autre ROM de 12 Ko
    (ou la fin d'une image de 16 ou 20 Ko) se charge par /ROM: ou par
    Fichier -> Charger une autre ROM. Sans /ROM:, C:\APPLE2\APPLE2.ROM
    est prise si elle existe : la ROM d'origine de l'Apple II+ (12 Ko),
    que l'utilisateur fournit (OS2-Zero n'en livre aucune).
  - Clavier : $C000 (bit 7 : touche prete) et $C010 ; tampon de 64 Ko
    pour le collage du presse-papiers (Fichier -> Coller), tape a la
    cadence ou le programme lit le clavier. Minuscules -> majuscules,
    fleches gauche/droite -> Ctrl+H et Ctrl+U, haut et bas -> Ctrl+K et
    Ctrl+J, Ctrl+lettre -> code de controle, F12 = Ctrl+Reset.
  - Video : texte 40 x 24 (police maison 5 x 7 dans ce source, inverse
    et clignotant), basse resolution 40 x 48 en 16 couleurs, haute
    resolution 280 x 192 (couleurs par paires de points et bit 7 de
    chaque octet, ou monochrome vert ou blanc), modes mixtes (4 lignes
    de texte), pages 1 et 2 ($C050-$C057). L'image fait 560 x 384
    (points doubles) dans une image de 8 bits par point.
  - Son : le haut-parleur ($C030) est note au cycle pres puis converti
    en un flux de 44100 Hz (filtre passe-haut) pour MDM.DLL.
  - Manettes : PDL(0) et PDL(1) ($C064, $C065, remise a zero par $C070)
    et boutons ($C061, $C062) par GAMEPAD.DLL, ou la souris dans la
    fenetre (position -> manettes, boutons -> boutons).
  - Disk II dans le connecteur 6, deux lecteurs, images de 140 Ko
    (.DSK et .DO dans l'ordre des secteurs de DOS 3.3, .PO dans l'ordre
    de ProDOS), en lecture et en ecriture : la piste sous la tete est
    convertie en quartets (champs d'adresse D5 AA 96 et de donnees
    D5 AA AD, codage 6 et 2, volume 254) que le programme du 6502 lit et
    ecrit par $C08C-$C08F du connecteur ; phases du moteur pas a pas
    (demi-pistes), moteur, choix du lecteur. Une piste ecrite est
    decodee de nouveau en secteurs, et l'image est enregistree sur le
    disque de l'hote toutes les 5 secondes et a l'ejection. L'amorce
    (connecteur 6) charge le secteur 0 en $0800 et saute en $0801 comme
    la carte d'origine, puis les secteurs suivants par le point d'entree
    $C65C : c'est le chemin pris par les secteurs d'amorce de DOS 3.3
    et de ProDOS. (Demande 153 : DOS 3.3 et ProDOS 2.4 avec BASIC.SYSTEM
    ont ete essayes, avec la ROM maison et avec une ROM d'origine.) Le
    moteur s'arrete une seconde apres $C088 (comme le vrai lecteur) et
    une lecture sur deux rend 0 (registre vide entre deux quartets) :
    la RWTS de DOS 3.3 reconnait ainsi un disque qui tourne. Le bloc
    d'amorce de ProDOS recopie $C65C-$C6EA de la carte et le modifie :
    un service (02 03 en $C663) lit alors un secteur de la piste sous
    la tete comme le code d'origine.
    Formats (demande 153) : .DSK/.DO, .PO (140 Ko, lecture et ecriture),
    .NIB (35 pistes de 6656 quartets, lecture et ecriture : la piste est
    rendue telle quelle), .WOZ 1 et 2 (lecture seule : les bits de chaque
    piste passent par le registre a decalage pour donner les quartets,
    longueur de piste propre), .2MG (en-tete de 64 octets, image DOS,
    ProDOS ou NIB de 5,25 pouces ; l'en-tete est garde a l'ecriture).
  - Connecteur 5 (demande 153) : disque dur ProDOS (carte de blocs
    maison, sans ROM d'origine), image .HDV ou .PO (blocs de 512 octets
    dans l'ordre de ProDOS, 32 Mo au plus) ou .2MG au format ProDOS, lue
    et ecrite bloc par bloc dans le fichier. ProDOS le trouve par
    l'empreinte de $C501-$C507 et appelle son pilote en $C50A (service
    5) ; sans disquette dans le lecteur 1, l'amorce passe au disque dur
    (service 4). Voir HdInsert et HostTrap.
    Les protections contre la copie (pistes non standard, minutage fin
    du registre a decalage) ne sont pas reproduites.
  - Connecteur 7 : carte de service d'OS2-Zero : SAVE NOM et LOAD NOM du
    BASIC de la ROM maison enregistrent et relisent le programme en
    texte (NOM.BAS) dans C:\APPLE2.
  - Programmes : .BIN (en-tete de 4 octets : adresse et longueur, comme
    BSAVE ; produits par OS2PC -CAPPLEIIBIN) charges puis lances ; .BAS
    (texte) tapes puis RUN ; .DSK/.DO/.PO/.NIB/.WOZ/.2MG inseres puis
    demarrage ; .HDV monte dans le connecteur 5 puis demarrage.

  Le frontal reprend celui de l'emulateur Atari ST (APPS/ATARIST.PAS) :
  un fil d'emulation (trames de 1/60 s rythmees par DosSleep, vitesse
  normale, double ou maximale) et le fil de Presentation Manager (menus
  Fichier, Machine, Options, Aide ; image 560 x 384 recopiee par
  GpiDrawBits). APPLE2 /FS ouvre sa propre session plein ecran (VESA
  640 x 480 en 256 couleurs, ou VGA 16 couleurs avec /VGA) : Ctrl+Echap
  revient au bureau, Ctrl+Fin quitte. Reglages dans OS2.INI
  (application APPLE2). APPLE2 /TEST fait les essais sur COM1 (BASIC,
  LIST, chaines, binaire, moniteur, Disk II ; demande 153 : points
  d'entree d'Applesoft appeles par DOS 3.3 et ProDOS, .NIB et .WOZ faits
  en memoire, disque dur C:\APPLE2\ESSAI.HDV) ; /TRACE:n y ajoute la
  trace des n premieres instructions.

  Exemples (C:\APPLE2) : BONJOUR, GAMME et BARRES (Pascal compile par
  OS2PC -CAPPLEIIBIN), BIENVENU, TABLES, SPIRALE, COULEURS et DEVINE
  (BASIC en texte). }

Program Apple2;

{$R-,S-,I-}
{$IFNDEF OS2PC}
{$MODE TP}
{$Q-}
{$ENDIF}

{$IFNDEF OS2PC}
Uses Dos;
{$ENDIF}

{ ==================================================================== }
{ Types, constantes et etat de la machine                               }
{ ==================================================================== }

Type
  TBytes = Array[0..$3FFFFFF] Of Byte;
  PBytes = ^TBytes;
  TOpProc = Procedure;

Const
  { cycles de base des instructions du 6502 (NMOS) }
  CycTab : Array[0..255] Of Byte = (
    7,6,2,8,3,3,5,5,3,2,2,2,4,4,6,6,  2,5,2,8,4,4,6,6,2,4,2,7,4,4,7,7,
    6,6,2,8,3,3,5,5,4,2,2,2,4,4,6,6,  2,5,2,8,4,4,6,6,2,4,2,7,4,4,7,7,
    6,6,2,8,3,3,5,5,3,2,2,2,3,4,6,6,  2,5,2,8,4,4,6,6,2,4,2,7,4,4,7,7,
    6,6,2,8,3,3,5,5,4,2,2,2,5,4,6,6,  2,5,2,8,4,4,6,6,2,4,2,7,4,4,7,7,
    2,6,2,6,3,3,3,3,2,2,2,2,4,4,4,4,  2,6,2,6,4,4,4,4,2,5,2,5,5,5,5,5,
    2,6,2,6,3,3,3,3,2,2,2,2,4,4,4,4,  2,5,2,5,4,4,4,4,2,4,2,4,4,4,4,4,
    2,6,2,8,3,3,5,5,2,2,2,2,4,4,6,6,  2,5,2,8,4,4,6,6,2,4,2,7,4,4,7,7,
    2,6,2,8,3,3,5,5,2,2,2,2,4,4,6,6,  2,5,2,8,4,4,6,6,2,4,2,7,4,4,7,7);

  { longueur (en octets) des instructions, pour les codes non documentes }
  LenTab : Array[0..255] Of Byte = (
    1,2,1,2,2,2,2,2,1,2,1,2,3,3,3,3,  2,2,1,2,2,2,2,2,1,3,1,3,3,3,3,3,
    3,2,1,2,2,2,2,2,1,2,1,2,3,3,3,3,  2,2,1,2,2,2,2,2,1,3,1,3,3,3,3,3,
    1,2,1,2,2,2,2,2,1,2,1,2,3,3,3,3,  2,2,1,2,2,2,2,2,1,3,1,3,3,3,3,3,
    1,2,1,2,2,2,2,2,1,2,1,2,3,3,3,3,  2,2,1,2,2,2,2,2,1,3,1,3,3,3,3,3,
    2,2,2,2,2,2,2,2,1,2,1,2,3,3,3,3,  2,2,1,2,2,2,2,2,1,3,1,3,3,3,3,3,
    2,2,2,2,2,2,2,2,1,2,1,2,3,3,3,3,  2,2,1,2,2,2,2,2,1,3,1,3,3,3,3,3,
    2,2,2,2,2,2,2,2,1,2,1,2,3,3,3,3,  2,2,1,2,2,2,2,2,1,3,1,3,3,3,3,3,
    2,2,2,2,2,2,2,2,1,2,1,2,3,3,3,3,  2,2,1,2,2,2,2,2,1,3,1,3,3,3,3,3);

  CpuHz = 1020484;                    { 14,31818 MHz / 14 (cycle long tous les 65) }
  FrameCyc = 17030;                   { 65 cycles x 262 lignes : 60 trames par seconde }

  { police d'affichage maison : 96 caracteres ($20 a $7F), 7 lignes de 5
    points (bit 4 = colonne de gauche), dessinee pour OS2-Zero }
  FontData : Array[0..671] Of Byte = (
    $00,$00,$00,$00,$00,$00,$00,  $04,$04,$04,$04,$04,$00,$04,  { espace ! }
    $0A,$0A,$0A,$00,$00,$00,$00,  $0A,$0A,$1F,$0A,$1F,$0A,$0A,  { " # }
    $04,$0F,$14,$0E,$05,$1E,$04,  $18,$19,$02,$04,$08,$13,$03,  { $ % }
    $08,$14,$14,$08,$15,$12,$0D,  $04,$04,$08,$00,$00,$00,$00,  { & ' }
    $02,$04,$08,$08,$08,$04,$02,  $08,$04,$02,$02,$02,$04,$08,  { ( ) }
    $00,$04,$15,$0E,$15,$04,$00,  $00,$04,$04,$1F,$04,$04,$00,  { * + }
    $00,$00,$00,$00,$04,$04,$08,  $00,$00,$00,$1F,$00,$00,$00,  { , - }
    $00,$00,$00,$00,$00,$00,$04,  $00,$01,$02,$04,$08,$10,$00,  { . / }
    $0E,$11,$13,$15,$19,$11,$0E,  $04,$0C,$04,$04,$04,$04,$0E,  { 0 1 }
    $0E,$11,$01,$06,$08,$10,$1F,  $1F,$01,$02,$06,$01,$11,$0E,  { 2 3 }
    $02,$06,$0A,$12,$1F,$02,$02,  $1F,$10,$1E,$01,$01,$11,$0E,  { 4 5 }
    $07,$08,$10,$1E,$11,$11,$0E,  $1F,$01,$02,$04,$08,$08,$08,  { 6 7 }
    $0E,$11,$11,$0E,$11,$11,$0E,  $0E,$11,$11,$0F,$01,$02,$1C,  { 8 9 }
    $00,$00,$04,$00,$04,$00,$00,  $00,$00,$04,$00,$04,$04,$08,  { : ; }
    $02,$04,$08,$10,$08,$04,$02,  $00,$00,$1F,$00,$1F,$00,$00,  { < = }
    $08,$04,$02,$01,$02,$04,$08,  $0E,$11,$02,$04,$04,$00,$04,  { > ? }
    $0E,$11,$15,$17,$16,$10,$0F,  $04,$0A,$11,$11,$1F,$11,$11,  { @ A }
    $1E,$11,$11,$1E,$11,$11,$1E,  $0E,$11,$10,$10,$10,$11,$0E,  { B C }
    $1E,$11,$11,$11,$11,$11,$1E,  $1F,$10,$10,$1E,$10,$10,$1F,  { D E }
    $1F,$10,$10,$1E,$10,$10,$10,  $0F,$10,$10,$13,$11,$11,$0F,  { F G }
    $11,$11,$11,$1F,$11,$11,$11,  $0E,$04,$04,$04,$04,$04,$0E,  { H I }
    $01,$01,$01,$01,$01,$11,$0E,  $11,$12,$14,$18,$14,$12,$11,  { J K }
    $10,$10,$10,$10,$10,$10,$1F,  $11,$1B,$15,$15,$11,$11,$11,  { L M }
    $11,$11,$19,$15,$13,$11,$11,  $0E,$11,$11,$11,$11,$11,$0E,  { N O }
    $1E,$11,$11,$1E,$10,$10,$10,  $0E,$11,$11,$11,$15,$12,$0D,  { P Q }
    $1E,$11,$11,$1E,$14,$12,$11,  $0E,$11,$10,$0E,$01,$11,$0E,  { R S }
    $1F,$04,$04,$04,$04,$04,$04,  $11,$11,$11,$11,$11,$11,$0E,  { T U }
    $11,$11,$11,$11,$11,$0A,$04,  $11,$11,$11,$15,$15,$1B,$11,  { V W }
    $11,$11,$0A,$04,$0A,$11,$11,  $11,$11,$0A,$04,$04,$04,$04,  { X Y }
    $1F,$01,$02,$04,$08,$10,$1F,  $1E,$18,$18,$18,$18,$18,$1E,  { Z [ }
    $00,$10,$08,$04,$02,$01,$00,  $0F,$03,$03,$03,$03,$03,$0F,  { \ ] }
    $04,$0A,$11,$00,$00,$00,$00,  $00,$00,$00,$00,$00,$00,$1F,  { ^ _ }
    $08,$04,$02,$00,$00,$00,$00,  $00,$00,$0E,$01,$0F,$11,$0F,  { ` a }
    $10,$10,$1E,$11,$11,$11,$1E,  $00,$00,$0F,$10,$10,$10,$0F,  { b c }
    $01,$01,$0F,$11,$11,$11,$0F,  $00,$00,$0E,$11,$1F,$10,$0E,  { d e }
    $06,$09,$08,$1C,$08,$08,$08,  $00,$00,$0F,$11,$0F,$01,$0E,  { f g }
    $10,$10,$1E,$11,$11,$11,$11,  $04,$00,$0C,$04,$04,$04,$0E,  { h i }
    $02,$00,$06,$02,$02,$12,$0C,  $10,$10,$12,$14,$18,$14,$12,  { j k }
    $0C,$04,$04,$04,$04,$04,$0E,  $00,$00,$1A,$15,$15,$15,$15,  { l m }
    $00,$00,$1E,$11,$11,$11,$11,  $00,$00,$0E,$11,$11,$11,$0E,  { n o }
    $00,$00,$1E,$11,$1E,$10,$10,  $00,$00,$0F,$11,$0F,$01,$01,  { p q }
    $00,$00,$16,$19,$10,$10,$10,  $00,$00,$0F,$10,$0E,$01,$1E,  { r s }
    $08,$08,$1C,$08,$08,$09,$06,  $00,$00,$11,$11,$11,$13,$0D,  { t u }
    $00,$00,$11,$11,$11,$0A,$04,  $00,$00,$11,$11,$15,$15,$0A,  { v w }
    $00,$00,$11,$0A,$04,$0A,$11,  $00,$00,$11,$11,$0F,$01,$0E,  { x y }
    $00,$00,$1F,$02,$04,$08,$1F,  $06,$08,$08,$10,$08,$08,$06,  { z accolade }
    $04,$04,$04,$04,$04,$04,$04,  $0C,$02,$02,$01,$02,$02,$0C,  { barre accolade }
    $00,$08,$15,$02,$00,$00,$00,  $15,$0A,$15,$0A,$15,$0A,$15); { ~ damier }

  { couleurs : 0-15 basse resolution (et haute : 0 noir, 3 violet, 6 bleu,
    9 orange, 12 vert, 15 blanc), 16 phosphore du mode monochrome }
  LoRgb : Array[0..15] Of LongInt = (
    $000000, $DD0033, $000099, $DD22DD, $007722, $555555, $2222FF, $66AAFF,
    $885500, $FF6600, $AAAAAA, $FF9988, $11DD00, $FFFF00, $44FF99, $FFFFFF);

  { secteur physique -> secteur du fichier (ordre DOS 3.3 et ProDOS) }
  PhysDos : Array[0..15] Of Byte = (0, 7, 14, 6, 13, 5, 12, 4, 11, 3, 10, 2, 9, 1, 8, 15);
  PhysPro : Array[0..15] Of Byte = (0, 8, 1, 9, 2, 10, 3, 11, 4, 12, 5, 13, 6, 14, 7, 15);
  { codage 6 et 2 du Disk II }
  Nib62 : Array[0..63] Of Byte = (
    $96,$97,$9A,$9B,$9D,$9E,$9F,$A6,$A7,$AB,$AC,$AD,$AE,$AF,$B2,$B3,
    $B4,$B5,$B6,$B7,$B9,$BA,$BB,$BC,$BD,$BE,$BF,$CB,$CD,$CE,$CF,$D3,
    $D6,$D7,$D9,$DA,$DB,$DC,$DD,$DE,$DF,$E5,$E6,$E7,$E9,$EA,$EB,$EC,
    $ED,$EE,$EF,$F2,$F3,$F4,$F5,$F6,$F7,$F9,$FA,$FB,$FC,$FD,$FE,$FF);

  ScrW = 560;                         { image produite : 280 x 192 doublee }
  ScrH = 384;
  TrkNib = 6656;                      { octets (quartets du disque) par piste }
  DiskSize = 143360;                  { 35 pistes x 16 secteurs x 256 octets }
  NibSize = 232960;                   { .NIB : 35 pistes x 6656 quartets }
  ImgMax = 524288;                    { taille lue au plus pour une image (.WOZ, .2MG) }

Var
  { --- processeur 6502 --- }
  RA, RX, RY, RS, RPC : LongInt;
  FN, FZ, FC, FV, FI, FD : LongInt;   { N : bit 7 de FN ; Z : FZ = 0 }
  Cyc : LongInt;                      { cycles depuis le debut de la trame }
  TotCyc : LongInt;                   { cycles depuis la mise sous tension (repli) }
  CpuJam : Boolean;
  OpTab : Array[0..255] Of TOpProc;
  CurOp : LongInt;
  IrqLine : Boolean;

  { --- memoire --- }
  Ram : Array[0..$FFFF] Of Byte;      { 48 Ko utilises ($0000-$BFFF) }
  Rom : Array[0..$2FFF] Of Byte;      { ROM de $D000-$FFFF (12 Ko) }
  LcRam : Array[0..$3FFF] Of Byte;    { carte langage : $D000 banque 1, $D000 banque 2, $E000-$FFFF }
  SlotRom : Array[0..$FFF] Of Byte;   { $C000-$C7FF : pages des cartes ($C600 Disk II) ;
                                        $C800-$CFFF : extension de la ROM maison }
  LcOn : Boolean;                     { carte langage presente }
  LcRead, LcWrite, LcBank2, LcPre : Boolean;
  RomName : String;
  RomOwn : Boolean;                   { ROM maison (sinon ROM chargee par l'utilisateur) }

  { --- commutateurs video --- }
  VText, VMixed, VPage2, VHires : Boolean;
  Annun : LongInt;

  { --- clavier, haut-parleur, manettes --- }
  KbdLatch : LongInt;                 { touche, bit 7 : disponible }
  KeyQ : Array[0..65535] Of Byte;    { touches a taper (programme charge, presse-papiers) }
  KeyQh, KeyQt : LongInt;
  SpkLog : Array[0..8191] Of LongInt; { cycles des basculements dans la trame }
  SpkN : LongInt;
  SpkLevel : LongInt;
  Pdl : Array[0..3] Of LongInt;       { 0-255 }
  PdlTrig : LongInt;                  { cycle total du declenchement }
  Btn : Array[0..2] Of Boolean;

  { --- Disk II (carte en connecteur 6) --- }
  DkPresent : Array[0..1] Of Boolean;
  DkPath : Array[0..1] Of String;
  DkPro : Array[0..1] Of Boolean;     { image en ordre ProDOS (.PO) }
  DkProt : Array[0..1] Of Boolean;    { protegee en ecriture }
  DkData : Array[0..1] Of PBytes;     { 143360 octets }
  DkKind : Array[0..1] Of LongInt;    { 0 secteurs (.DSK .DO .PO), 1 quartets (.NIB), 2 .WOZ }
  DkNib : Array[0..1] Of PBytes;      { .NIB et .WOZ : 35 pistes de 6656 quartets }
  DkTLen : Array[0..1, 0..34] Of LongInt;   { quartets utiles de chaque piste }
  DkHdr : Array[0..1, 0..63] Of Byte; { en-tete d'une image .2MG (recrit a l'enregistrement) }
  DkHdrLen : Array[0..1] Of LongInt;
  DkLen : LongInt;                    { quartets de la piste sous la tete }
  DkImg : PBytes;                     { tampon de lecture et d'ecriture des fichiers }
  DkDirty : Array[0..1] Of Boolean;
  DkHalf : Array[0..1] Of LongInt;    { position de la tete en demi-pistes }
  DkPhase : Array[0..1] Of LongInt;
  DkCur : LongInt;                    { lecteur choisi }
  DkMotor : Boolean;
  DkOffCyc : LongInt;                 { cycle de l'arret du moteur (il tourne encore 1 s) }
  DkQ6, DkQ7 : Boolean;
  DkHold : Boolean;                   { lecture suivante : registre vide }
  DkLatch : LongInt;
  DkTrk : LongInt;                    { piste dans le tampon (-1 aucune) }
  DkTrkDrv : LongInt;
  DkTrkDirty : Boolean;
  DkBuf : Array[0..TrkNib - 1] Of Byte;
  DkPos : LongInt;
  DkLastCyc : LongInt;

  { --- disque dur ProDOS (carte de blocs, connecteur 5) --- }
  HdOn : Boolean;
  HdPath : String;
  HdF : File;
  HdOfs, HdBlocks : LongInt;
  HdProt : Boolean;

  { --- carte de service d'OS2-Zero (connecteur 7, $C0F0-$C0FF) --- }
  HcCmd, HcStat : LongInt;
  HcHook : LongInt;                   { 0 : rien a faire }

  { --- image --- }
  Screen : PBytes;                    { 560 x 384, indices de couleur, de haut en bas }
  MonoMode : LongInt;                 { 0 couleur, 1 vert, 2 blanc }
  FlashOn : Boolean;
  FrameNo : LongInt;
  ScrDirty : Boolean;
  Shadow : Array[0..8191 + 1024 + 16] Of Byte;
  ShadowOk : Boolean;

  { --- divers --- }
  TestMode : Boolean;
  Dummy : LongInt;

{ ==================================================================== }
{ Utilitaires                                                           }
{ ==================================================================== }

{$IFDEF OS2PC}
Function DosAllocMem(PP, Cb, Fl : LongInt) : LongInt; External 'DOSCALLS';
Function DosOpen(PName, PHf, PAct, Cb, Attr, Fl, Mode, PEa : LongInt) : LongInt; External 'DOSCALLS';
Function DosClose(H : LongInt) : LongInt; External 'DOSCALLS';
Function DosCreateDir(PName, PEa : LongInt) : LongInt; External 'DOSCALLS';
Function DosFindFirst(PSpec, PHDir, Attr, PBuf, CbBuf, PCount, Level : LongInt) : LongInt; External 'DOSCALLS';
Function DosFindNext(HDir, PBuf, CbBuf, PCount : LongInt) : LongInt; External 'DOSCALLS';
Function DosFindClose(HDir : LongInt) : LongInt; External 'DOSCALLS';
Function DosQuerySysInfo(I0, I1, PBuf, Cb : LongInt) : LongInt; External 'DOSCALLS';
Function DosSleep(Ms : LongInt) : LongInt; External 'DOSCALLS';
Function DosCreateThread(PTid, PFn, Param, Flags, CbStack : LongInt) : LongInt; External 'DOSCALLS';
Function DosLoadModule(PObj, CbObj, PName, PHmod : LongInt) : LongInt; External 'DOSCALLS';
Function DosQueryProcAddr(H, Ord, PName, PPfn : LongInt) : LongInt; External 'DOSCALLS';
Function KTaskCtl(Op, P1, P2, P3 : LongInt) : LongInt; External 'DOSCALLS' Name 'KrnTaskCtl';
Function KKbdCtl(Op, V : LongInt) : LongInt; External 'DOSCALLS' Name 'KrnKbdCtl';
Function KSes(Op, P1, P2 : LongInt) : LongInt; External 'DOSCALLS' Name 'KrnSesCtl';
Function KVideo(Op, P1, P2 : LongInt) : LongInt; External 'DOSCALLS' Name 'KrnVideo';
Function KKbdRead(P, Flags : LongInt) : LongInt; External 'DOSCALLS' Name 'KrnKbdRead';
{$ENDIF}

Type
  PByte = ^Byte;
  PLong = ^LongInt;

Var
  NameZ, NameZ2 : Array[0..511] Of Byte;

Procedure PokeB(A, V : LongInt);
Var Q : PByte;
Begin
  Q := Pointer(A);
  Q^ := V;
End;

Function PeekB(A : LongInt) : LongInt;
Var Q : PByte;
Begin
  Q := Pointer(A);
  PeekB := Q^;
End;

Procedure PokeL(A, V : LongInt);
Var Q : PLong;
Begin
  Q := Pointer(A);
  Q^ := V;
End;

Procedure PokeW(A, V : LongInt);
Begin
  PokeB(A, V And 255);
  PokeB(A + 1, (V Shr 8) And 255);
End;

Procedure PutZ(A : LongInt; S : String);
Var K : LongInt;
Begin
  For K := 1 To Length(S) Do PokeB(A + K - 1, Ord(S[K]));
  PokeB(A + Length(S), 0);
End;

Function GetZ(A : LongInt) : String;
Var S : String; C : LongInt;
Begin
  S := '';
  If A <> 0 Then
  Begin
    C := PeekB(A);
    While (C <> 0) And (Length(S) < 250) Do
    Begin
      S := S + Chr(C);
      Inc(A);
      C := PeekB(A);
    End;
  End;
  GetZ := S;
End;

Function Z(S : String) : LongInt;
Begin
  PutZ(LongInt(@NameZ), S);
  Z := LongInt(@NameZ);
End;

Function BigMem(N : LongInt) : Pointer;
Var P : Pointer;
{$IFDEF OS2PC}
    A : LongInt;
{$ENDIF}
Begin
  {$IFDEF OS2PC}
  A := 0;
  If DosAllocMem(LongInt(@A), N, $13) <> 0 Then A := 0;
  P := Pointer(A);
  {$ELSE}
  GetMem(P, N);
  {$ENDIF}
  If P <> Nil Then FillChar(P^, N, 0);
  BigMem := P;
End;

{ milliseconde de l'horloge du systeme }
Function NowMs : LongInt;
{$IFDEF OS2PC}
Var T : LongInt;
Begin
  T := 0;
  Dummy := DosQuerySysInfo(14, 14, LongInt(@T), 4);
  NowMs := T;
End;
{$ELSE}
Var H, M, S, C : Word;
Begin
  GetTime(H, M, S, C);
  NowMs := ((LongInt(H) * 60 + M) * 60 + S) * 1000 + LongInt(C) * 10;
End;
{$ENDIF}

Procedure SleepMs(Ms : LongInt);
Begin
  {$IFDEF OS2PC}
  Dummy := DosSleep(Ms);
  {$ENDIF}
End;

{ journal : port serie COM1 (mode /TEST) ; sortie standard sous Linux }
Procedure ComOut(S : String);
{$IFDEF OS2PC}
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
Begin
  WriteLn(S);
End;
{$ENDIF}

Function SVal(S : String; Def : LongInt) : LongInt;
Var V : LongInt; C : Integer;
Begin
  Val(S, V, C);
  If C <> 0 Then V := Def;
  SVal := V;
End;

Function IStr(N : LongInt) : String;
Var S : String;
Begin
  Str(N, S);
  IStr := S;
End;

Function Hx(V, N : LongInt) : String;
Const D : String[16] = '0123456789ABCDEF';
Var S : String;
Begin
  S := '';
  While N > 0 Do
  Begin
    S := D[(V And 15) + 1] + S;
    V := V Shr 4;
    Dec(N);
  End;
  Hx := S;
End;

Function UpStr(S : String) : String;
Var I : LongInt;
Begin
  For I := 1 To Length(S) Do
    If (S[I] >= 'a') And (S[I] <= 'z') Then S[I] := Chr(Ord(S[I]) - 32);
  UpStr := S;
End;

Function ExtOf(S : String) : String;
Var K : LongInt;
Begin
  K := Length(S);
  While (K > 0) And (S[K] <> '.') And (S[K] <> '\') And (S[K] <> '/') Do Dec(K);
  If (K > 0) And (S[K] = '.') Then ExtOf := UpStr(Copy(S, K + 1, 255)) Else ExtOf := '';
End;

Function MinL(A, B : LongInt) : LongInt;
Begin
  If A < B Then MinL := A Else MinL := B;
End;

Function MaxL(A, B : LongInt) : LongInt;
Begin
  If A > B Then MaxL := A Else MaxL := B;
End;

{ lecture d'un fichier entier (au plus Max octets) ; -1 si erreur }
Function ReadFile(Name : String; Var Buf; Max : LongInt) : LongInt;
Var F : File; N, Got : LongInt;
Begin
  ReadFile := -1;
  FileMode := 0;
  Assign(F, Name);
  Reset(F, 1);
  If IOResult <> 0 Then Exit;
  N := FileSize(F);
  If N > Max Then N := Max;
  Got := 0;
  If N > 0 Then BlockRead(F, Buf, N, Got);
  Close(F);
  Dummy := IOResult;
  ReadFile := Got;
End;

Function WriteFile(Name : String; Var Buf; N : LongInt) : Boolean;
Var F : File; Put : LongInt;
Begin
  WriteFile := False;
  FileMode := 2;
  Assign(F, Name);
  Rewrite(F, 1);
  If IOResult <> 0 Then Exit;
  Put := 0;
  If N > 0 Then BlockWrite(F, Buf, N, Put);
  Close(F);
  WriteFile := (IOResult = 0) And (Put = N);
End;

Function FileExists(Name : String) : Boolean;
Var F : File;
Begin
  FileMode := 0;
  Assign(F, Name);
  Reset(F, 1);
  If IOResult <> 0 Then
  Begin
    FileExists := False;
    Exit;
  End;
  Close(F);
  FileExists := True;
End;

{ ==================================================================== }
{ Memoire et entrees-sorties                                            }
{ ==================================================================== }

Function IoRead(A : LongInt) : LongInt; Forward;
Procedure IoWrite(A, V : LongInt); Forward;

Function Rd(A : LongInt) : LongInt;
Begin
  If A < $C000 Then Rd := Ram[A]
  Else If A >= $D000 Then
  Begin
    If LcRead Then
    Begin
      If A >= $E000 Then Rd := LcRam[A - $C000]
      Else If LcBank2 Then Rd := LcRam[A - $C000]
      Else Rd := LcRam[A - $D000];
    End
    Else Rd := Rom[A - $D000];
  End
  Else If A < $C100 Then Rd := IoRead(A)
  Else Rd := SlotRom[A - $C000];
End;

Procedure Wr(A, V : LongInt);
Begin
  If A < $C000 Then
  Begin
    Ram[A] := V;
    If (A >= $400) And (A < $6000) Then ScrDirty := True;
  End
  Else If A >= $D000 Then
  Begin
    If LcWrite Then
    Begin
      If A >= $E000 Then LcRam[A - $C000] := V
      Else If LcBank2 Then LcRam[A - $C000] := V
      Else LcRam[A - $D000] := V;
    End;
  End
  Else If A < $C100 Then IoWrite(A, V);
End;

{ ==================================================================== }
{ Processeur 6502 (NMOS, mode decimal, cycles)                          }
{ ==================================================================== }

Function Fetch : LongInt;
Var A : LongInt;
Begin
  A := RPC;
  RPC := (RPC + 1) And $FFFF;
  If A < $C000 Then Fetch := Ram[A] Else Fetch := Rd(A);
End;

Function GetP : LongInt;
Var P : LongInt;
Begin
  P := $20 Or (FN And $80);
  If FZ = 0 Then P := P Or 2;
  If FC <> 0 Then P := P Or 1;
  If FV <> 0 Then P := P Or $40;
  If FI <> 0 Then P := P Or 4;
  If FD <> 0 Then P := P Or 8;
  GetP := P;
End;

Procedure SetP(P : LongInt);
Begin
  FN := P And $80;
  If (P And 2) <> 0 Then FZ := 0 Else FZ := 1;
  FC := P And 1;
  FV := (P Shr 6) And 1;
  FI := (P Shr 2) And 1;
  FD := (P Shr 3) And 1;
End;

Procedure Push(V : LongInt);
Begin
  Ram[$100 + RS] := V And $FF;
  RS := (RS - 1) And $FF;
End;

Function Pull : LongInt;
Begin
  RS := (RS + 1) And $FF;
  Pull := Ram[$100 + RS];
End;

Procedure DoInt(Vec, BFlag : LongInt);
Begin
  Push(RPC Shr 8);
  Push(RPC And $FF);
  Push(GetP Or BFlag);
  FI := 1;
  RPC := Rd(Vec) Or (Rd(Vec + 1) Shl 8);
  Inc(Cyc, 7);
End;

Function AdZp : LongInt;
Begin
  AdZp := Fetch;
End;

Function AdZpX : LongInt;
Begin
  AdZpX := (Fetch + RX) And $FF;
End;

Function AdZpY : LongInt;
Begin
  AdZpY := (Fetch + RY) And $FF;
End;

Function AdAbs : LongInt;
Var L : LongInt;
Begin
  L := Fetch;
  AdAbs := L Or (Fetch Shl 8);
End;

Function AdAbX(P : Boolean) : LongInt;
Var B, A : LongInt;
Begin
  B := AdAbs;
  A := (B + RX) And $FFFF;
  If P And ((A Xor B) And $FF00 <> 0) Then Inc(Cyc);
  AdAbX := A;
End;

Function AdAbY(P : Boolean) : LongInt;
Var B, A : LongInt;
Begin
  B := AdAbs;
  A := (B + RY) And $FFFF;
  If P And ((A Xor B) And $FF00 <> 0) Then Inc(Cyc);
  AdAbY := A;
End;

Function AdIzX : LongInt;
Var Z : LongInt;
Begin
  Z := (Fetch + RX) And $FF;
  AdIzX := Ram[Z] Or (Ram[(Z + 1) And $FF] Shl 8);
End;

Function AdIzY(P : Boolean) : LongInt;
Var Z, B, A : LongInt;
Begin
  Z := Fetch;
  B := Ram[Z] Or (Ram[(Z + 1) And $FF] Shl 8);
  A := (B + RY) And $FFFF;
  If P And ((A Xor B) And $FF00 <> 0) Then Inc(Cyc);
  AdIzY := A;
End;

Procedure DoADC(M : LongInt);
Var S, Lo, Hi : LongInt;
Begin
  If FD = 0 Then
  Begin
    S := RA + M + FC;
    FV := ((Not (RA Xor M)) And (RA Xor S) And $80) Shr 7;
    FC := S Shr 8;
    RA := S And $FF;
    FN := RA; FZ := RA;
  End
  Else
  Begin
    Lo := (RA And $0F) + (M And $0F) + FC;
    If Lo > 9 Then Lo := Lo + 6;
    Hi := (RA Shr 4) + (M Shr 4);
    If Lo > $0F Then Inc(Hi);
    FZ := (RA + M + FC) And $FF;
    FN := (Hi Shl 4) And $80;
    FV := ((Not (RA Xor M)) And (RA Xor (Hi Shl 4)) And $80) Shr 7;
    If Hi > 9 Then Hi := Hi + 6;
    If Hi > $0F Then FC := 1 Else FC := 0;
    RA := ((Hi Shl 4) Or (Lo And $0F)) And $FF;
  End;
End;

Procedure DoSBC(M : LongInt);
Var S, Lo, Hi : LongInt;
Begin
  S := RA - M - (1 - FC);
  FV := ((RA Xor M) And (RA Xor S) And $80) Shr 7;
  If FD = 0 Then
  Begin
    If S >= 0 Then FC := 1 Else FC := 0;
    RA := S And $FF;
    FN := RA; FZ := RA;
  End
  Else
  Begin
    Lo := (RA And $0F) - (M And $0F) - (1 - FC);
    Hi := (RA Shr 4) - (M Shr 4);
    If Lo < 0 Then
    Begin
      Lo := Lo - 6;
      Dec(Hi);
    End;
    If Hi < 0 Then Hi := Hi - 6;
    If S >= 0 Then FC := 1 Else FC := 0;
    FN := S And $80; FZ := S And $FF;
    RA := ((Hi Shl 4) Or (Lo And $0F)) And $FF;
  End;
End;

Procedure DoCmp(R, M : LongInt);
Var T : LongInt;
Begin
  T := R - M;
  If T >= 0 Then FC := 1 Else FC := 0;
  FN := T And $80; FZ := T And $FF;
End;

Procedure DoORA(M : LongInt); Begin RA := RA Or M; FN := RA; FZ := RA; End;
Procedure DoAND(M : LongInt); Begin RA := RA And M; FN := RA; FZ := RA; End;
Procedure DoEOR(M : LongInt); Begin RA := RA Xor M; FN := RA; FZ := RA; End;
Procedure DoLDA(M : LongInt); Begin RA := M; FN := M; FZ := M; End;
Procedure DoLDX(M : LongInt); Begin RX := M; FN := M; FZ := M; End;
Procedure DoLDY(M : LongInt); Begin RY := M; FN := M; FZ := M; End;

Procedure DoBIT(M : LongInt);
Begin
  FN := M And $80;
  FV := (M Shr 6) And 1;
  FZ := RA And M;
End;

Function DoASL(M : LongInt) : LongInt;
Begin
  FC := (M Shr 7) And 1;
  M := (M Shl 1) And $FF;
  FN := M; FZ := M;
  DoASL := M;
End;

Function DoLSR(M : LongInt) : LongInt;
Begin
  FC := M And 1;
  M := M Shr 1;
  FN := M; FZ := M;
  DoLSR := M;
End;

Function DoROL(M : LongInt) : LongInt;
Var C : LongInt;
Begin
  C := FC;
  FC := (M Shr 7) And 1;
  M := ((M Shl 1) Or C) And $FF;
  FN := M; FZ := M;
  DoROL := M;
End;

Function DoROR(M : LongInt) : LongInt;
Var C : LongInt;
Begin
  C := FC;
  FC := M And 1;
  M := (M Shr 1) Or (C Shl 7);
  FN := M; FZ := M;
  DoROR := M;
End;

Procedure Branch(Cond : Boolean);
Var D, T : LongInt;
Begin
  D := Fetch;
  If Cond Then
  Begin
    If D >= $80 Then D := D - 256;
    T := (RPC + D) And $FFFF;
    Inc(Cyc);
    If (T Xor RPC) And $FF00 <> 0 Then Inc(Cyc);
    RPC := T;
  End;
End;

{ lecture-modification-ecriture : F 0 ASL, 1 LSR, 2 ROL, 3 ROR, 4 INC, 5 DEC }
Procedure Rmw(A, F : LongInt);
Var M : LongInt;
Begin
  M := Rd(A);
  Wr(A, M);                           { double ecriture du 6502 (commutateurs) }
  Case F Of
    0 : M := DoASL(M);
    1 : M := DoLSR(M);
    2 : M := DoROL(M);
    3 : M := DoROR(M);
    4 : Begin M := (M + 1) And $FF; FN := M; FZ := M; End;
    5 : Begin M := (M - 1) And $FF; FN := M; FZ := M; End;
  End;
  Wr(A, M);
End;

Procedure HostTrap; Forward;

Procedure O00; Begin RPC := (RPC + 1) And $FFFF; DoInt($FFFE, $10); Dec(Cyc, 7); End;
Procedure O01; Begin DoORA(Rd(AdIzX)); End;
Procedure O02; Begin HostTrap; End;
Procedure O05; Begin DoORA(Ram[AdZp]); End;
Procedure O06; Begin Rmw(AdZp, 0); End;
Procedure O08; Begin Push(GetP Or $10); End;
Procedure O09; Begin DoORA(Fetch); End;
Procedure O0A; Begin RA := DoASL(RA); End;
Procedure O0D; Begin DoORA(Rd(AdAbs)); End;
Procedure O0E; Begin Rmw(AdAbs, 0); End;
Procedure O10; Begin Branch((FN And $80) = 0); End;
Procedure O11; Begin DoORA(Rd(AdIzY(True))); End;
Procedure O15; Begin DoORA(Ram[AdZpX]); End;
Procedure O16; Begin Rmw(AdZpX, 0); End;
Procedure O18; Begin FC := 0; End;
Procedure O19; Begin DoORA(Rd(AdAbY(True))); End;
Procedure O1D; Begin DoORA(Rd(AdAbX(True))); End;
Procedure O1E; Begin Rmw(AdAbX(False), 0); End;
Procedure O20;
Var L, H : LongInt;
Begin
  L := Fetch;
  H := Rd(RPC);
  Push(RPC Shr 8);
  Push(RPC And $FF);
  RPC := L Or (H Shl 8);
End;
Procedure O21; Begin DoAND(Rd(AdIzX)); End;
Procedure O24; Begin DoBIT(Ram[AdZp]); End;
Procedure O25; Begin DoAND(Ram[AdZp]); End;
Procedure O26; Begin Rmw(AdZp, 2); End;
Procedure O28; Begin SetP(Pull); End;
Procedure O29; Begin DoAND(Fetch); End;
Procedure O2A; Begin RA := DoROL(RA); End;
Procedure O2C; Begin DoBIT(Rd(AdAbs)); End;
Procedure O2D; Begin DoAND(Rd(AdAbs)); End;
Procedure O2E; Begin Rmw(AdAbs, 2); End;
Procedure O30; Begin Branch((FN And $80) <> 0); End;
Procedure O31; Begin DoAND(Rd(AdIzY(True))); End;
Procedure O35; Begin DoAND(Ram[AdZpX]); End;
Procedure O36; Begin Rmw(AdZpX, 2); End;
Procedure O38; Begin FC := 1; End;
Procedure O39; Begin DoAND(Rd(AdAbY(True))); End;
Procedure O3D; Begin DoAND(Rd(AdAbX(True))); End;
Procedure O3E; Begin Rmw(AdAbX(False), 2); End;
Procedure O40;
Begin
  SetP(Pull);
  RPC := Pull;
  RPC := RPC Or (Pull Shl 8);
End;
Procedure O41; Begin DoEOR(Rd(AdIzX)); End;
Procedure O45; Begin DoEOR(Ram[AdZp]); End;
Procedure O46; Begin Rmw(AdZp, 1); End;
Procedure O48; Begin Push(RA); End;
Procedure O49; Begin DoEOR(Fetch); End;
Procedure O4A; Begin RA := DoLSR(RA); End;
Procedure O4C; Begin RPC := AdAbs; End;
Procedure O4D; Begin DoEOR(Rd(AdAbs)); End;
Procedure O4E; Begin Rmw(AdAbs, 1); End;
Procedure O50; Begin Branch(FV = 0); End;
Procedure O51; Begin DoEOR(Rd(AdIzY(True))); End;
Procedure O55; Begin DoEOR(Ram[AdZpX]); End;
Procedure O56; Begin Rmw(AdZpX, 1); End;
Procedure O58; Begin FI := 0; End;
Procedure O59; Begin DoEOR(Rd(AdAbY(True))); End;
Procedure O5D; Begin DoEOR(Rd(AdAbX(True))); End;
Procedure O5E; Begin Rmw(AdAbX(False), 1); End;
Procedure O60;
Begin
  RPC := Pull;
  RPC := ((RPC Or (Pull Shl 8)) + 1) And $FFFF;
End;
Procedure O61; Begin DoADC(Rd(AdIzX)); End;
Procedure O65; Begin DoADC(Ram[AdZp]); End;
Procedure O66; Begin Rmw(AdZp, 3); End;
Procedure O68; Begin RA := Pull; FN := RA; FZ := RA; End;
Procedure O69; Begin DoADC(Fetch); End;
Procedure O6A; Begin RA := DoROR(RA); End;
Procedure O6C;
Var P, L : LongInt;
Begin
  P := AdAbs;
  L := Rd(P);
  { defaut du 6502 NMOS : l'octet haut est lu dans la meme page }
  RPC := L Or (Rd((P And $FF00) Or ((P + 1) And $FF)) Shl 8);
End;
Procedure O6D; Begin DoADC(Rd(AdAbs)); End;
Procedure O6E; Begin Rmw(AdAbs, 3); End;
Procedure O70; Begin Branch(FV <> 0); End;
Procedure O71; Begin DoADC(Rd(AdIzY(True))); End;
Procedure O75; Begin DoADC(Ram[AdZpX]); End;
Procedure O76; Begin Rmw(AdZpX, 3); End;
Procedure O78; Begin FI := 1; End;
Procedure O79; Begin DoADC(Rd(AdAbY(True))); End;
Procedure O7D; Begin DoADC(Rd(AdAbX(True))); End;
Procedure O7E; Begin Rmw(AdAbX(False), 3); End;
Procedure O81; Begin Wr(AdIzX, RA); End;
Procedure O84; Begin Ram[AdZp] := RY; End;
Procedure O85; Begin Ram[AdZp] := RA; End;
Procedure O86; Begin Ram[AdZp] := RX; End;
Procedure O88; Begin RY := (RY - 1) And $FF; FN := RY; FZ := RY; End;
Procedure O8A; Begin RA := RX; FN := RA; FZ := RA; End;
Procedure O8C; Begin Wr(AdAbs, RY); End;
Procedure O8D; Begin Wr(AdAbs, RA); End;
Procedure O8E; Begin Wr(AdAbs, RX); End;
Procedure O90; Begin Branch(FC = 0); End;
Procedure O91; Begin Wr(AdIzY(False), RA); End;
Procedure O94; Begin Ram[AdZpX] := RY; End;
Procedure O95; Begin Ram[AdZpX] := RA; End;
Procedure O96; Begin Ram[AdZpY] := RX; End;
Procedure O98; Begin RA := RY; FN := RA; FZ := RA; End;
Procedure O99; Begin Wr(AdAbY(False), RA); End;
Procedure O9A; Begin RS := RX; End;
Procedure O9D; Begin Wr(AdAbX(False), RA); End;
Procedure OA0; Begin DoLDY(Fetch); End;
Procedure OA1; Begin DoLDA(Rd(AdIzX)); End;
Procedure OA2; Begin DoLDX(Fetch); End;
Procedure OA4; Begin DoLDY(Ram[AdZp]); End;
Procedure OA5; Begin DoLDA(Ram[AdZp]); End;
Procedure OA6; Begin DoLDX(Ram[AdZp]); End;
Procedure OA8; Begin RY := RA; FN := RA; FZ := RA; End;
Procedure OA9; Begin DoLDA(Fetch); End;
Procedure OAA; Begin RX := RA; FN := RA; FZ := RA; End;
Procedure OAC; Begin DoLDY(Rd(AdAbs)); End;
Procedure OAD; Begin DoLDA(Rd(AdAbs)); End;
Procedure OAE; Begin DoLDX(Rd(AdAbs)); End;
Procedure OB0; Begin Branch(FC <> 0); End;
Procedure OB1; Begin DoLDA(Rd(AdIzY(True))); End;
Procedure OB4; Begin DoLDY(Ram[AdZpX]); End;
Procedure OB5; Begin DoLDA(Ram[AdZpX]); End;
Procedure OB6; Begin DoLDX(Ram[AdZpY]); End;
Procedure OB8; Begin FV := 0; End;
Procedure OB9; Begin DoLDA(Rd(AdAbY(True))); End;
Procedure OBA; Begin RX := RS; FN := RX; FZ := RX; End;
Procedure OBC; Begin DoLDY(Rd(AdAbX(True))); End;
Procedure OBD; Begin DoLDA(Rd(AdAbX(True))); End;
Procedure OBE; Begin DoLDX(Rd(AdAbY(True))); End;
Procedure OC0; Begin DoCmp(RY, Fetch); End;
Procedure OC1; Begin DoCmp(RA, Rd(AdIzX)); End;
Procedure OC4; Begin DoCmp(RY, Ram[AdZp]); End;
Procedure OC5; Begin DoCmp(RA, Ram[AdZp]); End;
Procedure OC6; Begin Rmw(AdZp, 5); End;
Procedure OC8; Begin RY := (RY + 1) And $FF; FN := RY; FZ := RY; End;
Procedure OC9; Begin DoCmp(RA, Fetch); End;
Procedure OCA; Begin RX := (RX - 1) And $FF; FN := RX; FZ := RX; End;
Procedure OCC; Begin DoCmp(RY, Rd(AdAbs)); End;
Procedure OCD; Begin DoCmp(RA, Rd(AdAbs)); End;
Procedure OCE; Begin Rmw(AdAbs, 5); End;
Procedure OD0; Begin Branch(FZ <> 0); End;
Procedure OD1; Begin DoCmp(RA, Rd(AdIzY(True))); End;
Procedure OD5; Begin DoCmp(RA, Ram[AdZpX]); End;
Procedure OD6; Begin Rmw(AdZpX, 5); End;
Procedure OD8; Begin FD := 0; End;
Procedure OD9; Begin DoCmp(RA, Rd(AdAbY(True))); End;
Procedure ODD; Begin DoCmp(RA, Rd(AdAbX(True))); End;
Procedure ODE; Begin Rmw(AdAbX(False), 5); End;
Procedure OE0; Begin DoCmp(RX, Fetch); End;
Procedure OE1; Begin DoSBC(Rd(AdIzX)); End;
Procedure OE4; Begin DoCmp(RX, Ram[AdZp]); End;
Procedure OE5; Begin DoSBC(Ram[AdZp]); End;
Procedure OE6; Begin Rmw(AdZp, 4); End;
Procedure OE8; Begin RX := (RX + 1) And $FF; FN := RX; FZ := RX; End;
Procedure OE9; Begin DoSBC(Fetch); End;
Procedure OEA; Begin End;
Procedure OEC; Begin DoCmp(RX, Rd(AdAbs)); End;
Procedure OED; Begin DoSBC(Rd(AdAbs)); End;
Procedure OEE; Begin Rmw(AdAbs, 4); End;
Procedure OF0; Begin Branch(FZ = 0); End;
Procedure OF1; Begin DoSBC(Rd(AdIzY(True))); End;
Procedure OF5; Begin DoSBC(Ram[AdZpX]); End;
Procedure OF6; Begin Rmw(AdZpX, 4); End;
Procedure OF8; Begin FD := 1; End;
Procedure OF9; Begin DoSBC(Rd(AdAbY(True))); End;
Procedure OFD; Begin DoSBC(Rd(AdAbX(True))); End;
Procedure OFE; Begin Rmw(AdAbX(False), 4); End;
{ codes non documentes : sautes avec leur longueur (NOP) }
Procedure ONop; Begin RPC := (RPC + LenTab[CurOp] - 1) And $FFFF; End;

Procedure CpuInitTable;
Var I : LongInt;
Begin
  For I := 0 To 255 Do OpTab[I] := ONop;
  OpTab[$02] := O02;
  OpTab[$00] := O00; OpTab[$01] := O01; OpTab[$05] := O05; OpTab[$06] := O06; OpTab[$08] := O08;
  OpTab[$09] := O09; OpTab[$0A] := O0A; OpTab[$0D] := O0D; OpTab[$0E] := O0E; OpTab[$10] := O10;
  OpTab[$11] := O11; OpTab[$15] := O15; OpTab[$16] := O16; OpTab[$18] := O18; OpTab[$19] := O19;
  OpTab[$1D] := O1D; OpTab[$1E] := O1E; OpTab[$20] := O20; OpTab[$21] := O21; OpTab[$24] := O24;
  OpTab[$25] := O25; OpTab[$26] := O26; OpTab[$28] := O28; OpTab[$29] := O29; OpTab[$2A] := O2A;
  OpTab[$2C] := O2C; OpTab[$2D] := O2D; OpTab[$2E] := O2E; OpTab[$30] := O30; OpTab[$31] := O31;
  OpTab[$35] := O35; OpTab[$36] := O36; OpTab[$38] := O38; OpTab[$39] := O39; OpTab[$3D] := O3D;
  OpTab[$3E] := O3E; OpTab[$40] := O40; OpTab[$41] := O41; OpTab[$45] := O45; OpTab[$46] := O46;
  OpTab[$48] := O48; OpTab[$49] := O49; OpTab[$4A] := O4A; OpTab[$4C] := O4C; OpTab[$4D] := O4D;
  OpTab[$4E] := O4E; OpTab[$50] := O50; OpTab[$51] := O51; OpTab[$55] := O55; OpTab[$56] := O56;
  OpTab[$58] := O58; OpTab[$59] := O59; OpTab[$5D] := O5D; OpTab[$5E] := O5E; OpTab[$60] := O60;
  OpTab[$61] := O61; OpTab[$65] := O65; OpTab[$66] := O66; OpTab[$68] := O68; OpTab[$69] := O69;
  OpTab[$6A] := O6A; OpTab[$6C] := O6C; OpTab[$6D] := O6D; OpTab[$6E] := O6E; OpTab[$70] := O70;
  OpTab[$71] := O71; OpTab[$75] := O75; OpTab[$76] := O76; OpTab[$78] := O78; OpTab[$79] := O79;
  OpTab[$7D] := O7D; OpTab[$7E] := O7E; OpTab[$81] := O81; OpTab[$84] := O84; OpTab[$85] := O85;
  OpTab[$86] := O86; OpTab[$88] := O88; OpTab[$8A] := O8A; OpTab[$8C] := O8C; OpTab[$8D] := O8D;
  OpTab[$8E] := O8E; OpTab[$90] := O90; OpTab[$91] := O91; OpTab[$94] := O94; OpTab[$95] := O95;
  OpTab[$96] := O96; OpTab[$98] := O98; OpTab[$99] := O99; OpTab[$9A] := O9A; OpTab[$9D] := O9D;
  OpTab[$A0] := OA0; OpTab[$A1] := OA1; OpTab[$A2] := OA2; OpTab[$A4] := OA4; OpTab[$A5] := OA5;
  OpTab[$A6] := OA6; OpTab[$A8] := OA8; OpTab[$A9] := OA9; OpTab[$AA] := OAA; OpTab[$AC] := OAC;
  OpTab[$AD] := OAD; OpTab[$AE] := OAE; OpTab[$B0] := OB0; OpTab[$B1] := OB1; OpTab[$B4] := OB4;
  OpTab[$B5] := OB5; OpTab[$B6] := OB6; OpTab[$B8] := OB8; OpTab[$B9] := OB9; OpTab[$BA] := OBA;
  OpTab[$BC] := OBC; OpTab[$BD] := OBD; OpTab[$BE] := OBE; OpTab[$C0] := OC0; OpTab[$C1] := OC1;
  OpTab[$C4] := OC4; OpTab[$C5] := OC5; OpTab[$C6] := OC6; OpTab[$C8] := OC8; OpTab[$C9] := OC9;
  OpTab[$CA] := OCA; OpTab[$CC] := OCC; OpTab[$CD] := OCD; OpTab[$CE] := OCE; OpTab[$D0] := OD0;
  OpTab[$D1] := OD1; OpTab[$D5] := OD5; OpTab[$D6] := OD6; OpTab[$D8] := OD8; OpTab[$D9] := OD9;
  OpTab[$DD] := ODD; OpTab[$DE] := ODE; OpTab[$E0] := OE0; OpTab[$E1] := OE1; OpTab[$E4] := OE4;
  OpTab[$E5] := OE5; OpTab[$E6] := OE6; OpTab[$E8] := OE8; OpTab[$E9] := OE9; OpTab[$EA] := OEA;
  OpTab[$EC] := OEC; OpTab[$ED] := OED; OpTab[$EE] := OEE; OpTab[$F0] := OF0; OpTab[$F1] := OF1;
  OpTab[$F5] := OF5; OpTab[$F6] := OF6; OpTab[$F8] := OF8; OpTab[$F9] := OF9; OpTab[$FD] := OFD;
  OpTab[$FE] := OFE;
End;

Procedure CpuReset;
Begin
  RS := $FD; FI := 1; FD := 0;
  RPC := Rd($FFFC) Or (Rd($FFFD) Shl 8);
  CpuJam := False;
End;

{ execute jusqu'a la fin de la trame }
Procedure CpuRun(Til : LongInt);
Var Op : LongInt; F : TOpProc;
Begin
  While (Cyc < Til) And Not CpuJam Do
  Begin
    If IrqLine And (FI = 0) Then DoInt($FFFE, 0);
    If RPC < $C000 Then Op := Ram[RPC] Else Op := Rd(RPC);
    RPC := (RPC + 1) And $FFFF;
    CurOp := Op;
    Inc(Cyc, CycTab[Op]);
    { (appel par une variable : OS2PC n'appelle pas OpTab[Op] ecrit seul) }
    F := OpTab[Op];
    F;
  End;
End;

{ ==================================================================== }
{ Disk II (connecteur 6) : quartets d'une piste, codage 6 et 2          }
{ ==================================================================== }
{ L'image (.DSK/.DO : ordre de DOS 3.3 ; .PO : ordre de ProDOS) est
  gardee en memoire. La piste sous la tete est convertie en quartets
  (champs d'adresse D5 AA 96 et de donnees D5 AA AD, volume 254) dans
  DkBuf ; le programme du 6502 (RWTS de DOS 3.3, ProDOS...) la lit et
  l'ecrit octet par octet par $C0EC. Une piste ecrite est reconvertie en
  secteurs quand la tete la quitte. }

Var
  DeNib : Array[0..255] Of Byte;      { quartet -> 6 bits ($FF : invalide) }

Procedure DkPutNib(V : LongInt);
Begin
  If DkPos < TrkNib Then DkBuf[DkPos] := V;
  Inc(DkPos);
End;

Procedure DkPut44(V : LongInt);
Begin
  DkPutNib((V Shr 1) Or $AA);
  DkPutNib(V Or $AA);
End;

Function DkSecOfs(D, T, S : LongInt) : LongInt;
Begin
  If DkPro[D] Then DkSecOfs := (T * 16 + PhysPro[S]) * 256
  Else DkSecOfs := (T * 16 + PhysDos[S]) * 256;
End;

Procedure DkNibblize(D, T : LongInt);
Var S, I, V, Prev, O : LongInt; Buf : Array[0..341] Of Byte;
Begin
  DkPos := 0;
  For I := 1 To 48 Do DkPutNib($FF);
  For S := 0 To 15 Do
  Begin
    DkPutNib($D5); DkPutNib($AA); DkPutNib($96);
    DkPut44(254); DkPut44(T); DkPut44(S); DkPut44(254 Xor T Xor S);
    DkPutNib($DE); DkPutNib($AA); DkPutNib($EB);
    For I := 1 To 6 Do DkPutNib($FF);
    DkPutNib($D5); DkPutNib($AA); DkPutNib($AD);
    O := DkSecOfs(D, T, S);
    For I := 0 To 85 Do
    Begin
      V := ((DkData[D]^[O + I] And 1) Shl 1) Or ((DkData[D]^[O + I] And 2) Shr 1);
      V := V Or ((DkData[D]^[O + I + 86] And 1) Shl 3) Or ((DkData[D]^[O + I + 86] And 2) Shl 1);
      If I + 172 < 256 Then
        V := V Or ((DkData[D]^[O + I + 172] And 1) Shl 5) Or ((DkData[D]^[O + I + 172] And 2) Shl 3);
      Buf[I] := V;
    End;
    For I := 0 To 255 Do Buf[86 + I] := DkData[D]^[O + I] Shr 2;
    Prev := 0;
    For I := 0 To 341 Do
    Begin
      DkPutNib(Nib62[Buf[I] Xor Prev]);
      Prev := Buf[I];
    End;
    DkPutNib(Nib62[Prev]);
    DkPutNib($DE); DkPutNib($AA); DkPutNib($EB);
    For I := 1 To 20 Do DkPutNib($FF);
  End;
  While DkPos < TrkNib Do DkPutNib($FF);
  DkPos := 0;
End;

Function DkNibAt(P : LongInt) : LongInt;
Begin
  DkNibAt := DkBuf[P Mod TrkNib];
End;

{ piste ecrite -> secteurs de l'image }
Procedure DkDenibblize(D, T : LongInt);
Var P, N, S, I, V, Prev, O, B, Sec, Trk : LongInt; Buf : Array[0..341] Of Byte; Ok : Boolean;
Begin
  P := 0; Sec := -1;
  N := 0;
  While N < TrkNib + 400 Do
  Begin
    If (DkNibAt(P) = $D5) And (DkNibAt(P + 1) = $AA) And (DkNibAt(P + 2) = $96) Then
    Begin
      Trk := ((DkNibAt(P + 5) Shl 1) Or 1) And DkNibAt(P + 6);
      Sec := ((DkNibAt(P + 7) Shl 1) Or 1) And DkNibAt(P + 8);
      If Trk <> T Then Sec := -1;
      P := P + 11; N := N + 11;
    End
    Else If (DkNibAt(P) = $D5) And (DkNibAt(P + 1) = $AA) And (DkNibAt(P + 2) = $AD) And (Sec >= 0) And (Sec < 16) Then
    Begin
      Ok := True;
      Prev := 0;
      For I := 0 To 341 Do
      Begin
        V := DeNib[DkNibAt(P + 3 + I)];
        If V = $FF Then Ok := False;
        Buf[I] := (V Xor Prev) And $3F;
        Prev := Buf[I];
      End;
      If Ok Then
      Begin
        O := DkSecOfs(D, T, Sec);
        For I := 0 To 255 Do
        Begin
          B := (Buf[I Mod 86] Shr ((I Div 86) * 2)) And 3;
          DkData[D]^[O + I] := ((Buf[86 + I] Shl 2) Or ((B And 1) Shl 1) Or ((B And 2) Shr 1)) And $FF;
        End;
        DkDirty[D] := True;
      End;
      Sec := -1;
      P := P + 346; N := N + 346;
    End
    Else
    Begin
      Inc(P); Inc(N);
    End;
  End;
End;

Procedure DkFlushTrack;
Begin
  If (DkTrk >= 0) And DkTrkDirty And DkPresent[DkTrkDrv] Then
  Begin
    If DkKind[DkTrkDrv] = 0 Then DkDenibblize(DkTrkDrv, DkTrk)
    Else If DkKind[DkTrkDrv] = 1 Then
    Begin
      Move(DkBuf, DkNib[DkTrkDrv]^[DkTrk * TrkNib], TrkNib);
      DkDirty[DkTrkDrv] := True;
    End;
  End;
  DkTrkDirty := False;
End;

Procedure DkSync;
Var T : LongInt;
Begin
  T := DkHalf[DkCur] Shr 1;
  If T > 34 Then T := 34;
  If (T <> DkTrk) Or (DkCur <> DkTrkDrv) Then
  Begin
    DkFlushTrack;
    DkTrk := T; DkTrkDrv := DkCur;
    DkLen := TrkNib;
    If Not DkPresent[DkCur] Then FillChar(DkBuf, TrkNib, 0)
    Else If DkKind[DkCur] = 0 Then DkNibblize(DkCur, T)
    Else
    Begin
      Move(DkNib[DkCur]^[T * TrkNib], DkBuf, TrkNib);
      If DkTLen[DkCur, T] > 0 Then DkLen := DkTLen[DkCur, T];
    End;
    DkPos := 0;
  End;
End;

{ image modifiee -> fichier (.2MG : son en-tete d'abord) }
Procedure DkSave(D : LongInt);
Var N, H : LongInt;
Begin
  If DkTrkDrv = D Then DkFlushTrack;
  If Not (DkPresent[D] And DkDirty[D] And Not DkProt[D]) Or (DkImg = Nil) Then Exit;
  H := DkHdrLen[D];
  If H > 0 Then Move(DkHdr[D], DkImg^[0], H);
  If DkKind[D] = 1 Then
  Begin
    Move(DkNib[D]^[0], DkImg^[H], NibSize);
    N := H + NibSize;
  End
  Else
  Begin
    Move(DkData[D]^[0], DkImg^[H], DiskSize);
    N := H + DiskSize;
  End;
  If WriteFile(DkPath[D], DkImg^[0], N) Then DkDirty[D] := False;
End;

Procedure DkEject(D : LongInt);
Begin
  DkSave(D);
  DkPresent[D] := False;
  DkPath[D] := '';
  DkTrk := -1;
End;

Function LE16(P : PBytes; I : LongInt) : LongInt;
Begin
  LE16 := P^[I] Or (P^[I + 1] Shl 8);
End;

Function LE32(P : PBytes; I : LongInt) : LongInt;
Begin
  LE32 := P^[I] Or (P^[I + 1] Shl 8) Or (P^[I + 2] Shl 16) Or (P^[I + 3] Shl 24);
End;

{ .WOZ (versions 1 et 2) : chaque piste est une suite de bits telle que
  la tete la lit ; le registre a decalage de la carte la change en
  quartets (un quartet est complet quand son bit 7 arrive a 1 ; les bits
  0 de synchronisation entre deux $FF sont ainsi sautes). Deux tours :
  le premier cale le registre, le second garde les quartets. }
Function WozLoad(D, N : LongInt) : Boolean;
Var P, Sz, TMap, Trks, T, Idx, Base, Bits, I, Bit, Reg, Cnt, Pass, O : LongInt; V2 : Boolean;
Begin
  WozLoad := False;
  V2 := DkImg^[3] = Ord('2');
  P := 12; TMap := -1; Trks := -1;
  While P + 8 <= N Do
  Begin
    Sz := LE32(DkImg, P + 4);
    If (DkImg^[P] = Ord('T')) And (DkImg^[P + 1] = Ord('M')) And (DkImg^[P + 2] = Ord('A')) Then TMap := P + 8;
    If (DkImg^[P] = Ord('T')) And (DkImg^[P + 1] = Ord('R')) And (DkImg^[P + 2] = Ord('K')) Then Trks := P + 8;
    If (Sz < 0) Or (Sz > N) Then Break;
    P := P + 8 + Sz;
  End;
  If (TMap < 0) Or (Trks < 0) Then Exit;
  FillChar(DkNib[D]^[0], NibSize, 0);
  For T := 0 To 34 Do
  Begin
    DkTLen[D, T] := 0;
    Idx := DkImg^[TMap + T * 4];
    If Idx = $FF Then Continue;
    If V2 Then
    Begin
      Base := LE16(DkImg, Trks + Idx * 8) * 512;
      Bits := LE32(DkImg, Trks + Idx * 8 + 4);
    End
    Else
    Begin
      Base := Trks + Idx * 6656;
      Bits := LE16(DkImg, Base + 6648);
    End;
    If (Bits <= 0) Or (Base + (Bits + 7) Div 8 > N) Then Continue;
    Reg := 0; Cnt := 0; O := T * TrkNib;
    For Pass := 0 To 1 Do
      For I := 0 To Bits - 1 Do
      Begin
        Bit := (DkImg^[Base + (I Shr 3)] Shr (7 - (I And 7))) And 1;
        Reg := (Reg Shl 1) Or Bit;
        If Reg >= $80 Then
        Begin
          If (Pass = 1) And (Cnt < TrkNib) Then
          Begin
            DkNib[D]^[O + Cnt] := Reg;
            Inc(Cnt);
          End;
          Reg := 0;
        End;
      End;
    DkTLen[D, T] := Cnt;
  End;
  WozLoad := True;
End;

{ image de disquette : .DSK/.DO (ordre DOS 3.3), .PO (ordre ProDOS),
  .NIB (quartets, 232960 octets), .WOZ (lecture seule), .2MG (en-tete de
  64 octets puis une image DOS, ProDOS ou NIB de 5,25 pouces) }
Function DkInsert(D : LongInt; Path : String) : Boolean;
Var N, Fmt, Ofs, Len : LongInt; E : String;
Begin
  DkInsert := False;
  DkEject(D);
  If DkData[D] = Nil Then DkData[D] := BigMem(DiskSize + 16);
  If DkNib[D] = Nil Then DkNib[D] := BigMem(NibSize + 16);
  If DkImg = Nil Then DkImg := BigMem(ImgMax + 16);
  If (DkData[D] = Nil) Or (DkNib[D] = Nil) Or (DkImg = Nil) Then Exit;
  N := ReadFile(Path, DkImg^[0], ImgMax);
  If N < 12 Then Exit;
  E := UpStr(ExtOf(Path));
  DkHdrLen[D] := 0; DkKind[D] := 0; DkPro[D] := False;
  DkProt[D] := False;
  If (DkImg^[0] = Ord('2')) And (DkImg^[1] = Ord('I')) And (DkImg^[2] = Ord('M')) And (DkImg^[3] = Ord('G')) Then
  Begin
    If N < 64 Then Exit;
    Fmt := LE32(DkImg, 12); Ofs := LE32(DkImg, 24); Len := LE32(DkImg, 28);
    If (Ofs < 16) Or (Ofs > 64) Or (Ofs + Len > N) Then Exit;
    If (Fmt = 2) And (Len = NibSize) Then
    Begin
      DkKind[D] := 1;
      Move(DkImg^[Ofs], DkNib[D]^[0], NibSize);
    End
    Else If ((Fmt = 0) Or (Fmt = 1)) And (Len = DiskSize) Then
    Begin
      DkPro[D] := Fmt = 1;
      Move(DkImg^[Ofs], DkData[D]^[0], DiskSize);
    End
    Else Exit;
    Move(DkImg^[0], DkHdr[D], Ofs);
    DkHdrLen[D] := Ofs;
    { verrouillee (bit 31 des indicateurs) ou suivie d'autres donnees }
    If ((DkImg^[19] And $80) <> 0) Or (N > Ofs + Len) Then DkProt[D] := True;
  End
  Else If (DkImg^[0] = Ord('W')) And (DkImg^[1] = Ord('O')) And (DkImg^[2] = Ord('Z')) Then
  Begin
    If Not WozLoad(D, N) Then Exit;
    DkKind[D] := 2;
    DkProt[D] := True;
  End
  Else If N = DiskSize Then
  Begin
    Move(DkImg^[0], DkData[D]^[0], DiskSize);
    DkPro[D] := E = 'PO';
  End
  Else If N = NibSize Then
  Begin
    Move(DkImg^[0], DkNib[D]^[0], NibSize);
    DkKind[D] := 1;
  End
  Else Exit;
  If DkKind[D] = 1 Then
    For N := 0 To 34 Do DkTLen[D, N] := TrkNib;
  DkPath[D] := Path;
  DkPresent[D] := True;
  DkDirty[D] := False;
  DkTrk := -1;
  DkInsert := True;
End;

Function NowCyc : LongInt; Forward;

{ le moteur tourne encore pendant 1 s apres $C0E8 (DOS 3.3 et ProDOS
  regardent si les quartets changent pour eviter d'attendre le demarrage) }
Function DkSpin : Boolean;
Var D : LongInt;
Begin
  D := NowCyc - DkOffCyc;
  DkSpin := DkMotor Or ((D >= 0) And (D < 1000000));
End;

Function DkIo(N : LongInt; IsWr : Boolean; V : LongInt) : LongInt;
Var P, D : LongInt;
Begin
  DkIo := 0;
  Case N Of
    0..7 :
      Begin
        P := N Shr 1;
        If (N And 1) <> 0 Then
        Begin
          DkPhase[DkCur] := DkPhase[DkCur] Or (1 Shl P);
          D := (P - (DkHalf[DkCur] And 3)) And 3;
          If D = 1 Then Inc(DkHalf[DkCur])
          Else If D = 3 Then Dec(DkHalf[DkCur]);
          If DkHalf[DkCur] < 0 Then DkHalf[DkCur] := 0;
          If DkHalf[DkCur] > 69 Then DkHalf[DkCur] := 69;
        End
        Else DkPhase[DkCur] := DkPhase[DkCur] And Not (1 Shl P);
      End;
    8 :
      Begin
        If DkMotor Then DkOffCyc := NowCyc;
        DkMotor := False;
      End;
    9 : DkMotor := True;
    10 : DkCur := 0;
    11 : DkCur := 1;
    12 : DkQ6 := False;
    13 : DkQ6 := True;
    14 : DkQ7 := False;
    15 : DkQ7 := True;
  End;
  If IsWr And DkQ7 And DkQ6 Then DkLatch := V;
  If (N = 12) Then
  Begin
    DkSync;
    If DkQ7 Then
    Begin
      { ecriture : le registre a decalage part sur le disque }
      If DkPresent[DkCur] And Not DkProt[DkCur] And DkSpin Then
      Begin
        DkBuf[DkPos] := DkLatch;
        DkTrkDirty := True;
      End;
      DkPos := (DkPos + 1) Mod DkLen;
    End
    Else
    Begin
      If DkPresent[DkCur] And DkSpin Then
      Begin
        { un quartet complet une lecture sur deux : entre deux quartets, le
          registre a decalage de la carte se vide (bit 7 a 0) ; DOS 3.3 sait
          ainsi que le disque tourne, meme dans une suite d'octets $FF }
        If DkHold Then
        Begin
          DkIo := 0;
          DkHold := False;
        End
        Else
        Begin
          DkIo := DkBuf[DkPos];
          DkPos := (DkPos + 1) Mod DkLen;
          DkHold := True;
        End;
      End
      Else DkIo := 0;
    End;
  End
  Else If (N = 14) And DkQ6 And Not DkQ7 Then
  Begin
    { etat de la protection en ecriture }
    If DkProt[DkCur] Or Not DkPresent[DkCur] Then DkIo := $80 Else DkIo := 0;
  End;
End;

Procedure DkInit;
Var I : LongInt;
Begin
  For I := 0 To 255 Do DeNib[I] := $FF;
  For I := 0 To 63 Do DeNib[Nib62[I]] := I;
  For I := 0 To 1 Do
  Begin
    DkHalf[I] := 0; DkPhase[I] := 0;
  End;
  DkCur := 0; DkMotor := False; DkQ6 := False; DkQ7 := False; DkTrk := -1; DkTrkDirty := False;
  DkLen := TrkNib; DkKind[0] := 0; DkKind[1] := 0; DkHdrLen[0] := 0; DkHdrLen[1] := 0;
  HdOn := False; HdPath := '';
  DkOffCyc := -2000000;
End;

{ ==================================================================== }
{ Pages des cartes ($C100-$C7FF)                                        }
{ ==================================================================== }
{ Connecteur 6 : carte Disk II. Sa ROM d'origine (P5) n'est pas reprise :
  la page $C600 garde seulement l'empreinte qui fait reconnaitre la carte
  (octets 1, 3, 5 et 7 : $20 $00 $03 $3C, cherchee par l'autostart et
  par ProDOS) et deux instructions de service de l'emulateur (code $02,
  absent du 6502) :
    $C608 : 02 01   amorce : secteur 0 de la piste 0 en $0800, puis
                    JMP $0801 avec X = $60 (comme la carte d'origine) ;
    $C65C : 02 02   lecture des secteurs suivants de la piste 0 :
                    secteur physique ($3D) dans la page ($27), INC $27,
                    INC $3D, jusqu'au nombre de secteurs donne par $0800,
                    puis JMP $0801 (point d'entree utilise par les secteurs
                    d'amorce de DOS 3.3 et de ProDOS).
  Le DOS charge ensuite le reste par sa propre RWTS (quartets en $C0EC).
  Connecteur 7 : carte de service d'OS2-Zero (LOAD et SAVE du BASIC de
  la ROM maison vers des fichiers texte de l'hote) : $C700 porte
  l'empreinte $02 $4F $32 $5A ('O2Z'). }

Procedure SlotInit;
Begin
  FillChar(SlotRom, $800, 0);
  SlotRom[$600] := $A2; SlotRom[$601] := $20;     { LDX #$20 }
  SlotRom[$602] := $A0; SlotRom[$603] := $00;     { LDY #$00 }
  SlotRom[$604] := $A2; SlotRom[$605] := $03;     { LDX #$03 }
  SlotRom[$606] := $86; SlotRom[$607] := $3C;     { STX $3C }
  SlotRom[$608] := $02; SlotRom[$609] := $01;     { service 1 : amorce }
  SlotRom[$65C] := $02; SlotRom[$65D] := $02;     { service 2 : secteurs suivants }
  SlotRom[$663] := $02; SlotRom[$664] := $03;     { service 3 : un secteur (amorce ProDOS) }
  SlotRom[$6FF] := $00;
  SlotRom[$700] := $02; SlotRom[$701] := $4F; SlotRom[$702] := $32; SlotRom[$703] := $5A;
  SlotRom[$704] := $60;
End;

{ Connecteur 5 : disque dur ProDOS (carte de blocs, sans ROM d'origine).
  Image .HDV ou .PO (blocs de 512 octets dans l'ordre de ProDOS) ou .2MG
  (en-tete de 64 octets, format 1 = ordre ProDOS), lue et ecrite bloc par
  bloc dans le fichier. Sa page $C500 n'existe que si une image est
  montee : empreinte d'amorce ($C501 $20, $C503 $00, $C505 $03, $C507
  $3C), $C5FF = $0A (entree du pilote de blocs de ProDOS en $C50A),
  $C5FE = $07 (un volume, lecture, ecriture, etat), $C5FC-$C5FD = 0 (le
  nombre de blocs est rendu par l'appel d'etat). Services :
    $C508 : 02 04   amorce : bloc 0 en $0800-$09FF, JMP $0801, X = $50 ;
    $C50A : 02 05   pilote : commande $42 (0 etat, 1 lecture, 2 ecriture,
                    3 formatage), unite $43, tampon $44, bloc $46 ;
                    retour par le RTS de $C50C, C et A = code d'erreur
                    ($27 E/S, $28 pas de peripherique, $2B protege). }
Procedure HdEject;
Begin
  If HdOn Then
  Begin
    Close(HdF);
    Dummy := IOResult;
  End;
  HdOn := False;
  HdPath := '';
  FillChar(SlotRom[$500], 256, 0);
End;

Function HdInsert(Path : String) : Boolean;
Var H : Array[0..63] Of Byte; N, Got, Fmt : LongInt;
Begin
  HdInsert := False;
  HdEject;
  HdProt := False;
  Assign(HdF, Path);
  FileMode := 2;
  Reset(HdF, 1);
  If IOResult <> 0 Then
  Begin
    FileMode := 0;
    Reset(HdF, 1);
    If IOResult <> 0 Then Exit;
    HdProt := True;
  End;
  N := FileSize(HdF);
  HdOfs := 0; HdBlocks := N Div 512;
  Got := 0;
  If N >= 64 Then BlockRead(HdF, H, 64, Got);
  If (Got = 64) And (H[0] = Ord('2')) And (H[1] = Ord('I')) And (H[2] = Ord('M')) And (H[3] = Ord('G')) Then
  Begin
    Fmt := H[12] Or (H[13] Shl 8);
    HdOfs := H[24] Or (H[25] Shl 8) Or (H[26] Shl 16);
    HdBlocks := (H[28] Or (H[29] Shl 8) Or (H[30] Shl 16) Or (H[31] Shl 24)) Div 512;
    If (H[19] And $80) <> 0 Then HdProt := True;
    If (Fmt <> 1) Or (HdOfs + HdBlocks * 512 > N) Then HdBlocks := 0;
  End;
  If HdBlocks > 65535 Then HdBlocks := 65535;
  If HdBlocks < 8 Then
  Begin
    Close(HdF);
    Dummy := IOResult;
    Exit;
  End;
  HdOn := True;
  HdPath := Path;
  FillChar(SlotRom[$500], 256, 0);
  SlotRom[$500] := $A2; SlotRom[$501] := $20; SlotRom[$502] := $A0; SlotRom[$503] := $00;
  SlotRom[$504] := $A2; SlotRom[$505] := $03; SlotRom[$506] := $86; SlotRom[$507] := $3C;
  SlotRom[$508] := $02; SlotRom[$509] := $04;     { service 4 : amorce }
  SlotRom[$50A] := $02; SlotRom[$50B] := $05;     { service 5 : pilote de blocs }
  SlotRom[$50C] := $60;
  SlotRom[$5FE] := $07; SlotRom[$5FF] := $0A;
  HdInsert := True;
End;

{ un bloc de 512 octets entre le fichier et la memoire du 6502 ; rend le
  code d'erreur de ProDOS (0 : correct) }
Function HdBlock(Wrt : Boolean; Blk, Adr : LongInt) : LongInt;
Var B : Array[0..511] Of Byte; I, Got : LongInt;
Begin
  HdBlock := $27;
  If Not HdOn Then
  Begin
    HdBlock := $28;
    Exit;
  End;
  If Blk >= HdBlocks Then Exit;
  If Wrt And HdProt Then
  Begin
    HdBlock := $2B;
    Exit;
  End;
  Seek(HdF, HdOfs + Blk * 512);
  If IOResult <> 0 Then Exit;
  Got := 0;
  If Wrt Then
  Begin
    For I := 0 To 511 Do B[I] := Rd((Adr + I) And $FFFF);
    BlockWrite(HdF, B, 512, Got);
  End
  Else
  Begin
    BlockRead(HdF, B, 512, Got);
    If Got = 512 Then
      For I := 0 To 511 Do Wr((Adr + I) And $FFFF, B[I]);
  End;
  If (IOResult <> 0) Or (Got <> 512) Then Exit;
  HdBlock := 0;
End;

{ secteur physique S de la piste T d'une image en quartets (.NIB, .WOZ) :
  champ d'adresse D5 AA 96 du secteur, puis champ de donnees D5 AA AD
  decode (6 et 2) dans Out }
Function DkNibSector(D, T, S : LongInt; Var Out : Array Of Byte) : Boolean;
Var P, N, L, B, I, V, Prev, Sec, O : LongInt; Buf : Array[0..341] Of Byte;
  Function At(K : LongInt) : LongInt;
  Begin
    At := DkNib[D]^[O + (K Mod L)];
  End;
Begin
  DkNibSector := False;
  O := T * TrkNib;
  L := DkTLen[D, T];
  If L <= 0 Then Exit;
  P := 0; Sec := -1; N := 0;
  While N < 2 * L Do
  Begin
    If (At(P) = $D5) And (At(P + 1) = $AA) And (At(P + 2) = $96) Then
    Begin
      Sec := ((At(P + 7) Shl 1) Or 1) And At(P + 8);
      P := P + 11; N := N + 11;
    End
    Else If (At(P) = $D5) And (At(P + 1) = $AA) And (At(P + 2) = $AD) And (Sec = S) Then
    Begin
      Prev := 0;
      For I := 0 To 341 Do
      Begin
        V := DeNib[At(P + 3 + I)];
        If V = $FF Then Exit;
        Buf[I] := (V Xor Prev) And $3F;
        Prev := Buf[I];
      End;
      For I := 0 To 255 Do
      Begin
        B := (Buf[I Mod 86] Shr ((I Div 86) * 2)) And 3;
        Out[I] := ((Buf[86 + I] Shl 2) Or ((B And 1) Shl 1) Or ((B And 2) Shr 1)) And $FF;
      End;
      DkNibSector := True;
      Exit;
    End
    Else
    Begin
      Inc(P); Inc(N);
    End;
  End;
End;

{ secteur physique Sec de la piste T du lecteur D -> page du 6502 }
Procedure ReadSectorTo(D, T, Sec, Page : LongInt);
Var O, I : LongInt; Buf : Array[0..255] Of Byte;
Begin
  If DkKind[D] = 0 Then
  Begin
    O := DkSecOfs(D, T, Sec And 15);
    For I := 0 To 255 Do Wr(((Page And $FF) Shl 8) + I, DkData[D]^[O + I]);
  End
  Else
  Begin
    If Not DkNibSector(D, T, Sec And 15, Buf) Then FillChar(Buf, 256, 0);
    For I := 0 To 255 Do Wr(((Page And $FF) Shl 8) + I, Buf[I]);
  End;
End;

Procedure ReadBootSector(Sec, Page : LongInt);
Begin
  ReadSectorTo(0, 0, Sec, Page);
End;

Procedure HostTrap;
Var F, T, D, O, I : LongInt;
Begin
  F := Fetch;
  Case F Of
    1 : Begin
          If Not DkPresent[0] Then
          Begin
            { pas de disquette : le disque dur s'il y en a un, sinon le
              BASIC (demarrage a froid) }
            If HdOn Then RPC := $C500 Else RPC := $E000;
            Exit;
          End;
          DkCur := 0; DkHalf[0] := 0; DkMotor := True;
          ReadBootSector(0, $08);
          Ram[$26] := 0; Ram[$27] := $09; Ram[$3D] := 1; Ram[$2B] := $60; Ram[$41] := 0;
          { comme la carte d'origine : A = secteur suivant, C = 1 (ProDOS
            s'en sert pour savoir combien de secteurs sont deja lus) }
          RX := $60; RA := 1; FC := 1; FN := 0; FZ := 1;
          RPC := $0801;
        End;
    2 : Begin
          If Not DkPresent[0] Then
          Begin
            RPC := $E000;
            Exit;
          End;
          Repeat
            ReadBootSector(Ram[$3D], Ram[$27]);
            Ram[$27] := (Ram[$27] + 1) And $FF;
            Ram[$3D] := (Ram[$3D] + 1) And $FF;
          Until Ram[$3D] >= Ram[$0800];
          RX := Ram[$2B]; RA := Ram[$3D]; FC := 1; FN := RA; FZ := RA;
          RPC := $0801;
        End;
    3 : Begin
          { lecture d'un secteur pour le secteur d'amorce de ProDOS, qui
            recopie la page $C663-$C6EA dans sa propre memoire et la
            complete : ce service peut donc s'executer a une autre adresse.
            La tete est deja sur la piste voulue ($41) ; le secteur physique
            ($3D) va dans la page ($27) ; $40 recoit la piste lue. Retour
            par le code que ProDOS ajoute apres la page copiee (+$88 :
            LDX $2B / CLC / RTS ; +$8C : nouvelle recherche de la piste). }
          T := RPC - 2;
          RS := (RS + 1) And $FF;      { le PHP fait avant l'entree (champ cherche) }
          DkFlushTrack;
          D := DkHalf[DkCur] Shr 1;
          If D > 34 Then D := 34;
          Ram[$40] := D;
          If Not DkPresent[DkCur] Then RPC := (T + $8C) And $FFFF
          Else If D <> Ram[$41] Then RPC := (T + $8C) And $FFFF
          Else
          Begin
            ReadSectorTo(DkCur, D, Ram[$3D], Ram[$27]);
            RPC := (T + $88) And $FFFF;
          End;
        End;
    4 : Begin
          { amorce du disque dur : bloc 0 en $0800 }
          If HdBlock(False, 0, $0800) <> 0 Then
          Begin
            RPC := $E000;
            Exit;
          End;
          RX := $50; RA := 1; FC := 1; FN := 0; FZ := 1;
          RPC := $0801;
        End;
    5 : Begin
          { pilote de blocs de ProDOS }
          D := 0;
          If (Ram[$43] And $80) <> 0 Then D := $28
          Else
            Case Ram[$42] Of
              0 : Begin
                    RX := HdBlocks And $FF; RY := (HdBlocks Shr 8) And $FF;
                    If Not HdOn Then D := $28;
                  End;
              1 : D := HdBlock(False, Ram[$46] Or (Ram[$47] Shl 8), Ram[$44] Or (Ram[$45] Shl 8));
              2 : D := HdBlock(True, Ram[$46] Or (Ram[$47] Shl 8), Ram[$44] Or (Ram[$45] Shl 8));
              3 : If HdProt Then D := $2B;
            Else
              D := $01;
            End;
          RA := D; FZ := D; FN := D;
          If D <> 0 Then FC := 1 Else FC := 0;
          RPC := $C50C;
        End;
  Else
    CpuJam := True;
  End;
End;

{ ==================================================================== }
{ Entrees-sorties ($C000-$C0FF)                                         }
{ ==================================================================== }

Var
  KeyStrobeCyc : LongInt;             { cycle total du dernier effacement de $C010 }
  HostOut : Text;                     { fichier de SAVE (carte de service) }
  HostOutOn : Boolean;
  HostName : String;
  HostDir : String;                   { repertoire des fichiers du BASIC }

Function NowCyc : LongInt;
Begin
  NowCyc := TotCyc + Cyc;
End;

Procedure KeyFeed;
Begin
  If ((KbdLatch And $80) = 0) And (KeyQh <> KeyQt) And (NowCyc - KeyStrobeCyc > 3000) Then
  Begin
    KbdLatch := KeyQ[KeyQt] Or $80;
    KeyQt := (KeyQt + 1) And 65535;
  End;
End;

Procedure KeyPush(C : LongInt);
Begin
  If ((KeyQh + 1) And 65535) = KeyQt Then Exit;
  KeyQ[KeyQh] := C And $7F;
  KeyQh := (KeyQh + 1) And 65535;
End;

{ texte tape au clavier (presse-papiers, programme BASIC) : minuscules en
  majuscules (clavier de l'Apple II+), fin de ligne = Retour }
Procedure TypeText(S : String);
Var I, C : LongInt;
Begin
  For I := 1 To Length(S) Do
  Begin
    C := Ord(S[I]);
    If C = 10 Then C := 13
    Else If C = 13 Then
    Begin
      If (I < Length(S)) And (S[I + 1] = #10) Then Continue;
    End;
    If C = 9 Then C := 32;
    If (C >= $61) And (C <= $7A) Then C := C - 32;
    If ((C >= 32) And (C < 127)) Or (C = 13) Or (C = 8) Or (C = 27) Then KeyPush(C);
  End;
End;

Function TypeFile(Name : String) : Boolean;
Var T : Text; L : String;
Begin
  TypeFile := False;
  FileMode := 0;
  Assign(T, Name);
  Reset(T);
  If IOResult <> 0 Then Exit;
  While Not Eof(T) Do
  Begin
    ReadLn(T, L);
    If IOResult <> 0 Then Break;
    While (L <> '') And ((L[Length(L)] = ' ') Or (L[Length(L)] = #13)) Do Delete(L, Length(L), 1);
    If L <> '' Then TypeText(L + #13);
  End;
  Close(T);
  Dummy := IOResult;
  TypeFile := True;
End;

{ mots reserves du BASIC de la ROM maison (jetons $80 a $EA, meme ordre
  que la table Keywords d'APPS/APPLEROM.PAS), separes par des espaces }
Const
  TokA = 'END FOR NEXT DATA INPUT DEL DIM READ GR TEXT PR# IN# CALL PLOT HLIN VLIN HGR2 HGR HCOLOR= HPLOT DRAW ' +
         'XDRAW HTAB HOME ROT= SCALE= SHLOAD TRACE NOTRACE NORMAL INVERSE FLASH COLOR= POP VTAB HIMEM: LOMEM: ';
  TokB = 'ONERR RESUME RECALL STORE SPEED= LET GOTO RUN IF RESTORE & GOSUB RETURN REM STOP ON WAIT LOAD SAVE DEF ' +
         'POKE PRINT CONT LIST CLEAR GET NEW TAB( TO FN SPC( THEN AT NOT STEP + - * / ^ AND OR > = < ';
  TokC = 'SGN INT ABS USR FRE SCRN( PDL POS SQR RND LOG EXP COS SIN TAN ATN PEEK LEN STR$ VAL ASC CHR$ LEFT$ ' +
         'RIGHT$ MID$ ';

Function TokName(N : LongInt) : String;
Var S, W : String; I, K : LongInt;
Begin
  TokName := '';
  K := 0;
  For I := 0 To 2 Do
  Begin
    If I = 0 Then S := TokA Else If I = 1 Then S := TokB Else S := TokC;
    While Pos(' ', S) > 0 Do
    Begin
      W := Copy(S, 1, Pos(' ', S) - 1);
      Delete(S, 1, Pos(' ', S));
      If K = N Then
      Begin
        TokName := W;
        Exit;
      End;
      Inc(K);
    End;
  End;
End;

{ nom de fichier de LOAD et SAVE : la suite de l'instruction dans la ligne
  du BASIC (TXTPTR en $B8, jetons developpes), avec ou sans guillemets ;
  8 caracteres au plus, extension .BAS par defaut, dans HostDir }
Function HostFileName : String;
Var S, T : String; I, C, A, K : LongInt; Q : Boolean;
Begin
  S := '';
  A := Ram[$B8] Or (Ram[$B9] Shl 8);
  Q := False;
  For I := 0 To 80 Do
  Begin
    C := Ram[(A + I) And $FFFF];
    If C = 0 Then Break;
    If C = Ord('"') Then
    Begin
      Q := Not Q;
      Continue;
    End;
    If (C = Ord(':')) And Not Q Then Break;
    If C >= $80 Then T := TokName(C - $80) Else T := Chr(C And $7F);
    For K := 1 To Length(T) Do
    Begin
      C := Ord(UpCase(T[K]));
      If ((C >= Ord('A')) And (C <= Ord('Z'))) Or ((C >= Ord('0')) And (C <= Ord('9'))) Or (C = Ord('.')) Or
         (C = Ord('_')) Or (C = Ord('-')) Then S := S + Chr(C);
    End;
  End;
  If S = '' Then S := 'SANSNOM';
  K := Pos('.', S);
  If K = 0 Then
  Begin
    If Length(S) > 8 Then S := Copy(S, 1, 8);
    S := S + '.BAS';
  End
  Else If K > 9 Then S := Copy(S, 1, 8) + Copy(S, K, 4);
  HostFileName := HostDir + S;
End;

{ carte de service : $C0F0 commande, $C0F1 caractere sauve, $C0F2 etat }
Procedure HostCmd(V : LongInt);
Begin
  HcStat := 0;
  Case V Of
    1 : Begin           { SAVE : ouvre le fichier }
          If HostOutOn Then Close(HostOut);
          HostName := HostFileName;
          FileMode := 2;
          Assign(HostOut, HostName);
          Rewrite(HostOut);
          HostOutOn := IOResult = 0;
          If Not HostOutOn Then HcStat := 1;
        End;
    2 : Begin           { fin du SAVE }
          If HostOutOn Then
          Begin
            Close(HostOut);
            Dummy := IOResult;
          End;
          HostOutOn := False;
        End;
    3 : Begin           { LOAD : le fichier est tape au clavier }
          KeyQt := KeyQh;
          If Not TypeFile(HostFileName) Then HcStat := 1;
        End;
  End;
End;

Procedure LcAccess(N : LongInt; IsRead : Boolean);
Begin
  If Not LcOn Then Exit;
  LcBank2 := (N And 8) = 0;
  LcRead := ((N And 3) = 0) Or ((N And 3) = 3);
  If (N And 1) <> 0 Then
  Begin
    If IsRead Then
    Begin
      If LcPre Then LcWrite := True;
      LcPre := True;
    End
    Else LcPre := False;
  End
  Else
  Begin
    LcWrite := False;
    LcPre := False;
  End;
End;

Procedure Switch(A : LongInt);
Begin
  Case A And $0F Of
    0 : VText := False;
    1 : VText := True;
    2 : VMixed := False;
    3 : VMixed := True;
    4 : VPage2 := False;
    5 : VPage2 := True;
    6 : VHires := False;
    7 : VHires := True;
  Else
    If (A And 1) <> 0 Then Annun := Annun Or (1 Shl (((A And 7) Shr 1)))
    Else Annun := Annun And Not (1 Shl (((A And 7) Shr 1)));
  End;
  ScrDirty := True;
End;

Function FloatBus : LongInt;
Begin
  { octet "flottant" : derniere donnee lue par la video (approximation) }
  FloatBus := Ram[$400 + (NowCyc Mod 960)];
End;

Function IoRead(A : LongInt) : LongInt;
Var R : LongInt;
Begin
  R := 0;
  Case (A Shr 4) And $0F Of
    0 : Begin
          KeyFeed;
          R := KbdLatch;
        End;
    1 : Begin
          R := (KbdLatch And $7F) Or (FloatBus And $80);
          KbdLatch := KbdLatch And $7F;
          KeyStrobeCyc := NowCyc;
        End;
    3 : Begin
          If SpkN < 8192 Then
          Begin
            SpkLog[SpkN] := Cyc;
            Inc(SpkN);
          End;
          R := FloatBus;
        End;
    5 : Begin
          Switch(A);
          R := FloatBus;
        End;
    6 : Begin
          R := FloatBus And $7F;
          Case A And 7 Of
            1, 2, 3 : If Btn[(A And 7) - 1] Then R := R Or $80;
            4, 5, 6, 7 :
              If NowCyc - PdlTrig < Pdl[(A And 7) - 4] * 11 Then R := R Or $80;
          End;
        End;
    7 : Begin
          PdlTrig := NowCyc;
          R := FloatBus;
        End;
    8 : Begin
          LcAccess(A And $0F, True);
          R := FloatBus;
        End;
    $E : R := DkIo(A And $0F, False, 0);
    $F : Case A And $0F Of
           2 : R := HcStat;
         Else
           R := 0;
         End;
  Else
    R := FloatBus;
  End;
  IoRead := R;
End;

Procedure IoWrite(A, V : LongInt);
Begin
  Case (A Shr 4) And $0F Of
    1 : Begin
          KbdLatch := KbdLatch And $7F;
          KeyStrobeCyc := NowCyc;
        End;
    3 : If SpkN < 8192 Then
        Begin
          SpkLog[SpkN] := Cyc;
          Inc(SpkN);
        End;
    5 : Switch(A);
    7 : PdlTrig := NowCyc;
    8 : LcAccess(A And $0F, False);
    $E : Dummy := DkIo(A And $0F, True, V);
    $F : Case A And $0F Of
           0 : HostCmd(V);
           1 : If HostOutOn Then
               Begin
                 V := V And $7F;
                 If V = 13 Then WriteLn(HostOut)
                 Else If V >= 32 Then Write(HostOut, Chr(V));
               End;
         End;
  End;
End;

{ ==================================================================== }
{ Image : texte 40 x 24, basse et haute resolution -> 560 x 384         }
{ ==================================================================== }
{ Chaque point de l'Apple II (280 x 192) donne 2 x 2 points de l'image
  (8 bits, rangees du bas vers le haut pour GpiDrawBits). Indices : 0 a
  15 couleurs de la basse resolution, 16 a 31 les memes en monochrome
  (vert ou blanc, selon la luminance). Haute resolution en couleur : un
  point allume seul prend la couleur de sa colonne (paire : violet ou
  bleu, impaire : vert ou orange, selon le bit 7 de l'octet), deux points
  voisins allumes donnent du blanc, un point eteint entre deux points de
  meme couleur prend cette couleur (approximation de l'artefact NTSC). }

Var
  Glyph : Array[0..255, 0..7] Of Byte;    { octet d'ecran -> 7 points par ligne (bit 6 a gauche), bit 7 : inverse }
  RowBuf : Array[0..559] Of Byte;
  DotOn : Array[0..281] Of Byte;
  DotPal : Array[0..281] Of Byte;
  OutRgb : Array[0..31] Of LongInt;
  PalDirty : Boolean;

Procedure GlyphInit;
Var B, Ch, R, Bits, Inv : LongInt;
Begin
  For B := 0 To 255 Do
  Begin
    If B < $80 Then Ch := B And $3F Else Ch := B And $7F;
    If Ch < $20 Then Ch := Ch + $40;
    Inv := 0;
    If B < $40 Then Inv := 1 Else If B < $80 Then Inv := 2;
    For R := 0 To 7 Do
    Begin
      If R < 7 Then Bits := FontData[(Ch - $20) * 7 + R] Shl 1 Else Bits := 0;
      Glyph[B, R] := Bits And $3F;
    End;
    { bit 7 de la ligne 0 : 1 inverse, ligne 1 : 1 clignotant }
    If Inv = 1 Then Glyph[B, 0] := Glyph[B, 0] Or $80;
    If Inv = 2 Then Glyph[B, 1] := Glyph[B, 1] Or $80;
  End;
End;

Procedure ColorsInit;
Var I, R, G, B, L, Tint : LongInt;
Begin
  For I := 0 To 15 Do OutRgb[I] := LoRgb[I];
  For I := 0 To 15 Do
  Begin
    R := (LoRgb[I] Shr 16) And 255; G := (LoRgb[I] Shr 8) And 255; B := LoRgb[I] And 255;
    L := (R * 30 + G * 59 + B * 11) Div 100;
    If I = 15 Then L := 255;
    If MonoMode = 2 Then Tint := (L Shl 16) Or (L Shl 8) Or L
    Else Tint := ((L * 20 Div 100) Shl 16) Or (L Shl 8) Or (L * 40 Div 100);
    OutRgb[16 + I] := Tint;
  End;
  PalDirty := True;
End;

Procedure PutRow(Y : LongInt);
Var O : LongInt;
Begin
  O := (ScrH - 1 - Y * 2) * ScrW;
  Move(RowBuf, Screen^[O], ScrW);
  Move(RowBuf, Screen^[O - ScrW], ScrW);
End;

Procedure RenderText(R0, R1, Base : LongInt);
Var Row, L, Col, B, G, X, K, Fg, Bg, Mo : LongInt;
Begin
  If MonoMode <> 0 Then Mo := 16 Else Mo := 0;
  For Row := R0 To R1 Do
    For L := 0 To 7 Do
    Begin
      X := 0;
      For Col := 0 To 39 Do
      Begin
        B := Ram[Base + ((Row And 7) Shl 7) + (Row Shr 3) * 40 + Col];
        G := Glyph[B, L] And $7F;
        Fg := 15 + Mo; Bg := Mo;
        If ((Glyph[B, 0] And $80) <> 0) Or (((Glyph[B, 1] And $80) <> 0) And FlashOn) Then
        Begin
          Fg := Mo; Bg := 15 + Mo;
        End;
        For K := 6 DownTo 0 Do
        Begin
          If ((G Shr K) And 1) <> 0 Then
          Begin
            RowBuf[X] := Fg; RowBuf[X + 1] := Fg;
          End
          Else
          Begin
            RowBuf[X] := Bg; RowBuf[X + 1] := Bg;
          End;
          X := X + 2;
        End;
      End;
      PutRow(Row * 8 + L);
    End;
End;

Procedure RenderLores(R0, R1, Base : LongInt);
Var Row, L, Col, B, C, X, K, Mo : LongInt;
Begin
  If MonoMode <> 0 Then Mo := 16 Else Mo := 0;
  For Row := R0 To R1 Do
    For L := 0 To 7 Do
    Begin
      X := 0;
      For Col := 0 To 39 Do
      Begin
        B := Ram[Base + ((Row And 7) Shl 7) + (Row Shr 3) * 40 + Col];
        If L < 4 Then C := B And 15 Else C := B Shr 4;
        C := C + Mo;
        For K := 0 To 13 Do RowBuf[X + K] := C;
        X := X + 14;
      End;
      PutRow(Row * 8 + L);
    End;
End;

Procedure RenderHires(Y0, Y1, Base : LongInt);
Var Y, A, Col, B, K, X, D, C, Wh : LongInt;
Begin
  For Y := Y0 To Y1 Do
  Begin
    A := Base + ((Y And 7) Shl 10) + (((Y Shr 3) And 7) Shl 7) + (Y Shr 6) * 40;
    D := 1;
    DotOn[0] := 0; DotOn[281] := 0;
    For Col := 0 To 39 Do
    Begin
      B := Ram[A + Col];
      For K := 0 To 6 Do
      Begin
        DotOn[D] := (B Shr K) And 1;
        DotPal[D] := B Shr 7;
        Inc(D);
      End;
    End;
    If MonoMode <> 0 Then
    Begin
      For X := 1 To 280 Do
      Begin
        If DotOn[X] <> 0 Then C := 31 Else C := 16;
        RowBuf[(X - 1) * 2] := C; RowBuf[(X - 1) * 2 + 1] := C;
      End;
    End
    Else
    Begin
      Wh := 15;
      For X := 1 To 280 Do
      Begin
        C := 0;
        If DotOn[X] <> 0 Then
        Begin
          If (DotOn[X - 1] <> 0) Or (DotOn[X + 1] <> 0) Then C := Wh
          Else If DotPal[X] = 0 Then
          Begin
            If ((X - 1) And 1) = 0 Then C := 3 Else C := 12;
          End
          Else
          Begin
            If ((X - 1) And 1) = 0 Then C := 6 Else C := 9;
          End;
        End
        Else If (DotOn[X - 1] <> 0) And (DotOn[X + 1] <> 0) And (X > 1) And (X < 280) Then
        Begin
          If DotPal[X - 1] = 0 Then
          Begin
            If ((X - 2) And 1) = 0 Then C := 3 Else C := 12;
          End
          Else
          Begin
            If ((X - 2) And 1) = 0 Then C := 6 Else C := 9;
          End;
        End;
        RowBuf[(X - 1) * 2] := C; RowBuf[(X - 1) * 2 + 1] := C;
      End;
    End;
    PutRow(Y);
  End;
End;

Procedure Render;
Var TBase, GBase, HBase, GEnd : LongInt;
Begin
  If Screen = Nil Then Exit;
  If VPage2 Then
  Begin
    TBase := $800; HBase := $4000;
  End
  Else
  Begin
    TBase := $400; HBase := $2000;
  End;
  GBase := TBase;
  If VText Then RenderText(0, 23, TBase)
  Else
  Begin
    If VMixed Then GEnd := 19 Else GEnd := 23;
    If VHires Then RenderHires(0, GEnd * 8 + 7, HBase)
    Else RenderLores(0, GEnd, GBase);
    If VMixed Then RenderText(20, 23, TBase);
  End;
  ScrDirty := False;
End;

{ ==================================================================== }
{ Machine : ROM, mise sous tension, reinitialisation, programmes        }
{ ==================================================================== }

Function LoadRom(Name : String) : Boolean;
Var N : LongInt; Buf : PBytes;
Begin
  LoadRom := False;
  Buf := BigMem(20480);
  If Buf = Nil Then Exit;
  N := ReadFile(Name, Buf^, 20480);
  { 14 Ko : la ROM maison, $C800-$FFFF (ses 2 premiers Ko sont l'extension
    vue en $C800-$CFFF, toujours presente : aucune carte de cet Apple II ne
    s'y place) ; les autres tailles : une ROM sans extension }
  If N = 14336 Then
  Begin
    Move(Buf^, SlotRom[$800], 2048);
    Move(Buf^[2048], Rom, 12288);
    RomName := Name;
    LoadRom := True;
    Exit;
  End;
  If (N <> 12288) And (N <> 16384) And (N <> 20480) Then Exit;
  FillChar(SlotRom[$800], 2048, 0);
  If N = 12288 Then Move(Buf^, Rom, 12288)
  Else If N = 20480 Then Move(Buf^[8192], Rom, 12288)     { image $B000-$FFFF : les 12 Ko du haut }
  Else If N = 16384 Then Move(Buf^[4096], Rom, 12288)     { image $C000-$FFFF }
  Else Exit;
  RomName := Name;
  LoadRom := True;
End;

Procedure MachineReset;
Begin
  { Ctrl+Reset : la ROM reprend par le vecteur $FFFC ; la carte langage
    revient en lecture de la ROM }
  LcRead := False; LcWrite := False; LcBank2 := True; LcPre := False;
  VText := True; VMixed := False; VPage2 := False; VHires := False;
  Annun := 0;
  DkMotor := False;
  CpuReset;
  ScrDirty := True;
End;

Procedure MachinePower;
Var I : LongInt;
Begin
  { memoire : motif de mise sous tension (alternance $00/$FF par 2 octets) }
  For I := 0 To $BFFF Do
    If (I And 2) = 0 Then Ram[I] := 0 Else Ram[I] := $FF;
  FillChar(LcRam, SizeOf(LcRam), 0);
  { la page 3 et les vecteurs du DOS invalides : demarrage a froid }
  Ram[$3F4] := 0; Ram[$3F3] := 0; Ram[$3F2] := 0;
  KbdLatch := 0; KeyQh := 0; KeyQt := 0; SpkN := 0;
  Cyc := 0; TotCyc := 0; DkOffCyc := -2000000;
  RA := 0; RX := 0; RY := 0; SetP($24);
  For I := 0 To 3 Do Pdl[I] := 128;
  For I := 0 To 2 Do Btn[I] := False;
  MachineReset;
End;

{ fichier binaire : en-tete de 4 octets (adresse, longueur) comme les
  fichiers B de DOS 3.3 et les .BIN produits par OS2PC -CAPPLEII ; il est
  copie en memoire puis lance (JMP), retour par RTS au BASIC ($E003) }
Function LoadBin(Name : String; Run : Boolean) : Boolean;
Var Buf : PBytes; N, A, L, I : LongInt;
Begin
  LoadBin := False;
  Buf := BigMem(65536 + 16);
  If Buf = Nil Then Exit;
  N := ReadFile(Name, Buf^, 65536);
  If N < 5 Then Exit;
  A := Buf^[0] Or (Buf^[1] Shl 8);
  L := Buf^[2] Or (Buf^[3] Shl 8);
  If L > N - 4 Then L := N - 4;
  If (A + L > $C000) Or (L <= 0) Then Exit;
  For I := 0 To L - 1 Do Ram[A + I] := Buf^[4 + I];
  If Run Then
  Begin
    { comme un CALL depuis le BASIC : retour au BASIC par RTS }
    RS := $FD;
    Push(($E003 - 1) Shr 8);
    Push(($E003 - 1) And $FF);
    RPC := A;
    FD := 0;
    CpuJam := False;
  End;
  LoadBin := True;
End;

{ execute une trame (1/60 s) }
Procedure RunFrame(Mult : LongInt);
Begin
  SpkN := 0;
  Cyc := 0;
  CpuRun(FrameCyc * Mult);
  TotCyc := TotCyc + Cyc;
  If TotCyc > 1000000000 Then
  Begin
    TotCyc := TotCyc - 900000000;
    KeyStrobeCyc := KeyStrobeCyc - 900000000;
    PdlTrig := PdlTrig - 900000000;
    DkOffCyc := DkOffCyc - 900000000;
  End;
  Cyc := 0;
  Inc(FrameNo);
  If ((FrameNo Shr 4) And 1 <> 0) <> FlashOn Then
  Begin
    FlashOn := Not FlashOn;
    ScrDirty := True;
  End;
  KeyFeed;
End;

{ texte de l'ecran (page 1), pour les essais }
Function ScreenLine(R : LongInt) : String;
Var S : String; C, B, I : LongInt;
Begin
  S := '';
  For I := 0 To 39 Do
  Begin
    B := Ram[$400 + ((R And 7) Shl 7) + (R Shr 3) * 40 + I];
    If B < $80 Then C := B And $3F Else C := B And $7F;
    If C < $20 Then C := C + $40;
    S := S + Chr(C);
  End;
  While (S <> '') And (S[Length(S)] = ' ') Do Delete(S, Length(S), 1);
  ScreenLine := S;
End;

Function ScreenHas(T : String) : Boolean;
Var R : LongInt;
Begin
  ScreenHas := False;
  For R := 0 To 23 Do
    If Pos(T, ScreenLine(R)) > 0 Then
    Begin
      ScreenHas := True;
      Exit;
    End;
End;

Procedure MachineInit;
Begin
  CpuInitTable;
  GlyphInit;
  DkInit;
  SlotInit;
  ColorsInit;
  LcOn := True;
  If Screen = Nil Then Screen := BigMem(ScrW * ScrH + 64);
End;

{ ==================================================================== }
{ Mode /TEST : essais sur COM1, sans fenetre                             }
{ ==================================================================== }

Var
  TestFails, TraceN : LongInt;

Procedure TestScreen;
Var R : LongInt;
Begin
  For R := 0 To 23 Do
    If ScreenLine(R) <> '' Then ComOut('  |' + ScreenLine(R));
End;

{ attend (au plus N trames) qu'une ligne de l'ecran soit exactement T }
Function TestWaitLine(T : String; N : LongInt) : Boolean;
Var I, R : LongInt;
Begin
  TestWaitLine := False;
  For I := 1 To N Do
  Begin
    RunFrame(1);
    For R := 0 To 23 Do
      If ScreenLine(R) = T Then
      Begin
        TestWaitLine := True;
        Exit;
      End;
  End;
End;

Procedure TestCheck(Nom : String; Ok : Boolean);
Begin
  If Ok Then ComOut('APPLE2 /TEST : ' + Nom + ' : OK')
  Else
  Begin
    ComOut('APPLE2 /TEST : ' + Nom + ' : ECHEC');
    Inc(TestFails);
    TestScreen;
  End;
End;

Procedure TestHome;
Begin
  TypeText('HOME'#13);
  If TestWaitLine(']', 60) Then ;
End;

{ Disk II sans fichier : image en memoire (secteur d'amorce maison), puis
  une piste lue et recrite quartet par quartet par $C0EC/$C0ED comme le
  fait une RWTS, et decodee de nouveau en secteurs }
Const
  TestBoot : Array[0..22] Of Byte = ($01, $A0, $00, $B9, $20, $08, $F0, $09, $09, $80,
    $20, $ED, $FD, $C8, $4C, $03, $08, $20, $8E, $FD, $4C, $69, $FF);
  TestBootMsg = 'AMORCE DISK II';

{ .NIB puis .WOZ en memoire, faits des pistes de l'image de TestDisk :
  amorce et lecture d'un secteur par les quartets }
Procedure TestNibWoz;
Var T, I, K, V, P, Base, NBits, Blocks : LongInt; Ok : Boolean; Sec : Array[0..255] Of Byte;
  Procedure PutBit(B : LongInt);
  Begin
    If B <> 0 Then
      DkImg^[Base + (NBits Shr 3)] := DkImg^[Base + (NBits Shr 3)] Or ($80 Shr (NBits And 7));
    Inc(NBits);
  End;
  Procedure Put32(A, V : LongInt);
  Begin
    DkImg^[A] := V And $FF; DkImg^[A + 1] := (V Shr 8) And $FF;
    DkImg^[A + 2] := (V Shr 16) And $FF; DkImg^[A + 3] := (V Shr 24) And $FF;
  End;
Begin
  If DkNib[0] = Nil Then DkNib[0] := BigMem(NibSize + 16);
  If DkImg = Nil Then DkImg := BigMem(ImgMax + 16);
  If (DkNib[0] = Nil) Or (DkImg = Nil) Then Exit;
  For T := 0 To 34 Do
  Begin
    DkNibblize(0, T);
    Move(DkBuf, DkNib[0]^[T * TrkNib], TrkNib);
    DkTLen[0, T] := TrkNib;
  End;
  DkKind[0] := 1; DkPresent[0] := True; DkTrk := -1; DkDirty[0] := False;
  Ok := DkNibSector(0, 17, 5, Sec);
  For I := 0 To 255 Do
    If Sec[I] <> DkData[0]^[DkSecOfs(0, 17, 5) + I] Then Ok := False;
  TestCheck('.NIB : secteur decode depuis les quartets', Ok);
  MachinePower;
  TestCheck('.NIB : amorce', TestWaitLine('*', 300) And ScreenHas(TestBootMsg));
  { .WOZ 2 : en-tete, INFO, TMAP (piste T -> entree T), TRKS (bits) }
  FillChar(DkImg^[0], ImgMax, 0);
  DkImg^[0] := Ord('W'); DkImg^[1] := Ord('O'); DkImg^[2] := Ord('Z'); DkImg^[3] := Ord('2');
  DkImg^[4] := $FF; DkImg^[5] := $0A; DkImg^[6] := $0D; DkImg^[7] := $0A;
  DkImg^[12] := Ord('I'); DkImg^[13] := Ord('N'); DkImg^[14] := Ord('F'); DkImg^[15] := Ord('O');
  Put32(16, 60); DkImg^[20] := 2; DkImg^[21] := 1;
  DkImg^[80] := Ord('T'); DkImg^[81] := Ord('M'); DkImg^[82] := Ord('A'); DkImg^[83] := Ord('P');
  Put32(84, 160);
  For I := 0 To 159 Do DkImg^[88 + I] := $FF;
  DkImg^[248] := Ord('T'); DkImg^[249] := Ord('R'); DkImg^[250] := Ord('K'); DkImg^[251] := Ord('S');
  P := 1536;
  For T := 0 To 34 Do
  Begin
    DkImg^[88 + T * 4] := T;
    Base := P; NBits := 0;
    For I := 0 To TrkNib - 1 Do
    Begin
      V := DkNib[0]^[T * TrkNib + I];
      For K := 7 DownTo 0 Do PutBit((V Shr K) And 1);
      { octet de synchronisation : $FF suivi de deux bits 0 }
      If (V = $FF) And (((I > 0) And (DkNib[0]^[T * TrkNib + I - 1] = $FF)) Or
         ((I < TrkNib - 1) And (DkNib[0]^[T * TrkNib + I + 1] = $FF))) Then
      Begin
        PutBit(0); PutBit(0);
      End;
    End;
    Blocks := ((NBits + 7) Div 8 + 511) Div 512;
    DkImg^[256 + T * 8] := (Base Div 512) And $FF; DkImg^[257 + T * 8] := (Base Div 512) Shr 8;
    DkImg^[258 + T * 8] := Blocks;
    Put32(260 + T * 8, NBits);
    P := Base + Blocks * 512;
  End;
  Put32(252, P - 256);
  FillChar(DkNib[0]^[0], NibSize, 0);
  Ok := WozLoad(0, P);
  DkKind[0] := 2; DkProt[0] := True; DkTrk := -1;
  TestCheck('.WOZ : pistes lues (bits -> quartets, ' + IStr(DkTLen[0, 0]) + ' quartets)', Ok And (DkTLen[0, 0] > 6000));
  MachinePower;
  TestCheck('.WOZ : amorce', TestWaitLine('*', 300) And ScreenHas(TestBootMsg));
  DkProt[0] := False;
End;

Procedure TestDisk;
Var I, T, O, Graine, N, Trouve : LongInt; Ok : Boolean; Sauve : PBytes; Piste : PBytes;
Begin
  If DkData[0] = Nil Then DkData[0] := BigMem(DiskSize + 16);
  Sauve := BigMem(4096 + 16);
  Piste := BigMem(TrkNib + 16);
  If (DkData[0] = Nil) Or (Sauve = Nil) Or (Piste = Nil) Then
  Begin
    TestCheck('Disk II (memoire)', False);
    Exit;
  End;
  FillChar(DkData[0]^, DiskSize, 0);
  Graine := 12345;
  For I := 4096 To DiskSize - 1 Do
  Begin
    Graine := (Graine * 1103 + 12345) And $FFFFFF;
    DkData[0]^[I] := (Graine Shr 8) And $FF;
  End;
  For I := 0 To 22 Do DkData[0]^[I] := TestBoot[I];
  For I := 1 To Length(TestBootMsg) Do DkData[0]^[$20 + I - 1] := Ord(TestBootMsg[I]);
  DkPresent[0] := True; DkPro[0] := False; DkProt[0] := False; DkPath[0] := ''; DkDirty[0] := False;
  DkKind[0] := 0; DkHdrLen[0] := 0;
  DkTrk := -1;
  MachinePower;
  TestCheck('Disk II : amorce (connecteur 6)', TestWaitLine('*', 300) And ScreenHas(TestBootMsg));
  { piste 17 : lecture des quartets (champ d'adresse D5 AA 96 attendu) }
  T := 17;
  DkCur := 0; DkHalf[0] := T * 2; DkMotor := True;
  Dummy := DkIo(14, False, 0); Dummy := DkIo(12, False, 0);
  Trouve := 0;
  For I := 0 To TrkNib - 1 Do
  Begin
    { une lecture sur deux rend 0 (registre vide entre deux quartets) }
    N := 0;
    Repeat
      Piste^[I] := DkIo(12, False, 0);
      Inc(N);
    Until (Piste^[I] >= $80) Or (N > 4);
    If (I >= 2) And (Piste^[I - 2] = $D5) And (Piste^[I - 1] = $AA) And (Piste^[I] = $96) Then Inc(Trouve);
  End;
  TestCheck('Disk II : lecture d''une piste (16 champs d''adresse)', Trouve = 16);
  { la piste est effacee dans l'image puis recrite par le registre }
  O := T * 16 * 256;
  Move(DkData[0]^[O], Sauve^[0], 4096);
  FillChar(DkData[0]^[O], 4096, 0);
  Dummy := DkIo(13, False, 0); Dummy := DkIo(15, False, 0);
  For I := 0 To TrkNib - 1 Do
  Begin
    Dummy := DkIo(13, True, Piste^[I]);
    Dummy := DkIo(12, False, 0);
  End;
  Dummy := DkIo(14, False, 0); Dummy := DkIo(12, False, 0);
  DkFlushTrack;
  Ok := True; N := 0;
  For I := 0 To 4095 Do
    If DkData[0]^[O + I] <> Sauve^[I] Then
    Begin
      Ok := False; Inc(N);
    End;
  TestCheck('Disk II : ecriture d''une piste (6 et 2, 4096 octets ; ' + IStr(N) + ' differences)', Ok);
  DkDirty[0] := False; DkTrk := -1; DkMotor := False;
  TestNibWoz;
  DkDirty[0] := False; DkPresent[0] := False; DkKind[0] := 0; DkTrk := -1; DkMotor := False;
  { (Sauve et Piste : rendus a la fin du programme) }
End;

{ octets en hexadecimal ('A9 00 85 D8') ranges a partir de A }
Procedure PokeHex(A : LongInt; H : String);
Var I, V, N : LongInt; C : Char;
Begin
  V := 0; N := 0;
  For I := 1 To Length(H) + 1 Do
  Begin
    If I <= Length(H) Then C := UpCase(H[I]) Else C := ' ';
    If (C >= '0') And (C <= '9') Then
    Begin
      V := V * 16 + Ord(C) - 48; Inc(N);
    End
    Else If (C >= 'A') And (C <= 'F') Then
    Begin
      V := V * 16 + Ord(C) - 55; Inc(N);
    End
    Else If N > 0 Then
    Begin
      Wr(A, V And $FF); Inc(A);
      V := 0; N := 0;
    End;
  End;
End;

{ points d'entree d'Applesoft appeles par DOS 3.3 et BASIC.SYSTEM (ROM
  maison ou d'origine) : des sous-programmes en langage machine font ce
  que font ces systemes, lances par CALL }
Procedure TestEntries;
Var Ok : Boolean;
Begin
  TestHome;
  TypeText('NEW'#13);
  TypeText('10 PRINT "DOS";: PRINT 6 * 7'#13);
  TypeText('20 AB = 5: X1 = 3: PRINT AB * X1'#13);
  If TestWaitLine(']', 60) Then ;
  { RUN de DOS 3.3 : JSR $D665 (SETPTRS), ERRFLG = 0, JMP $D7D2 (NEWSTT) }
  PokeHex($0300, '20 65 D6 A9 00 85 D8 4C D2 D7');
  { FNDLIN ($D61A) de la ligne 20 : C et LOWTR ($9B) en $0340-$0342 }
  PokeHex($0310, 'A9 14 85 50 A9 00 85 51 20 1A D6 A9 00 2A 8D 40 03 A5 9B 8D 41 03 A5 9C 8D 42 03 60');
  { LINPRT ($ED24) : A = $30, X = $39 -> 12345 }
  PokeHex($0330, 'A9 30 A2 39 20 24 ED 60');
  { INSDS2 ($F88E) : longueurs de JSR, LDA #, NOP, STA abs,X -> $0344-$0347 }
  PokeHex($0350, 'A9 20 20 8E F8 A5 2F 8D 44 03 A9 A9 20 8E F8 A5 2F 8D 45 03 ' +
                 'A9 EA 20 8E F8 A5 2F 8D 46 03 A9 9D 20 8E F8 A5 2F 8D 47 03 60');
  TestHome;
  TypeText('CALL 768'#13);
  TestCheck('RUN par $D665 et $D7D2 (comme DOS 3.3 et BASIC.SYSTEM)', TestWaitLine('DOS42', 300) And TestWaitLine('15', 60));
  TestHome;
  TypeText('CALL 784: CALL 816: CALL 848'#13);
  Ok := TestWaitLine('12345', 120);
  { (CALL 848 vient apres l'affichage : attendre l'invite) }
  Ok := TestWaitLine(']', 120) And Ok;
  { la ligne 20 suit la ligne 10 : son adresse est le lien de la ligne 10 }
  Ok := Ok And (Rd($0340) = 1) And (Rd($0341) = Rd($0801)) And (Rd($0342) = Rd($0802));
  TestCheck('FNDLIN $D61A et LINPRT $ED24', Ok);
  TestCheck('INSDS2 $F88E (longueurs 2, 1, 0, 2 : ' + IStr(Rd($0344)) + ' ' + IStr(Rd($0345)) + ' ' +
            IStr(Rd($0346)) + ' ' + IStr(Rd($0347)) + ')',
            (Rd($0344) = 2) And (Rd($0345) = 1) And (Rd($0346) = 0) And (Rd($0347) = 2));
  { erreur du DOS par $D865 (X = numero) avec ONERR GOTO }
  PokeHex($0380, 'A2 06 A9 00 4C 65 D8');
  TestHome;
  TypeText('NEW'#13);
  TypeText('10 ONERR GOTO 100'#13);
  TypeText('20 CALL 896'#13);
  TypeText('30 END'#13);
  TypeText('100 PRINT "ERREUR";PEEK(222)'#13);
  TypeText('RUN'#13);
  TestCheck('erreur du DOS par $D865 et ONERR GOTO', TestWaitLine('ERREUR6', 300));
  { LOAD de DOS 3.3 : programme mis en memoire (liens faux), puis $D4F2 }
  TestHome;
  TypeText('NEW'#13);
  If TestWaitLine(']', 60) Then ;
  PokeHex($0801, '01 01 0A 00 BA 22 4F 4B 22 00 01 01 14 00 BA 31 C8 31 00 00 00');
  Wr($AF, $16); Wr($B0, $08); Wr($69, $16); Wr($6A, $08);
  PokeHex($0390, '4C F2 D4');
  TypeText('CALL 912'#13);
  If TestWaitLine(']', 60) Then ;
  TypeText('RUN'#13);
  TestCheck('LOAD par $D4F2 (FIX.LINKS) puis RUN', TestWaitLine('OK', 300) And TestWaitLine('2', 60));
End;

{ disque dur ProDOS (connecteur 5) : petite image de 16 blocs ecrite dans
  C:\APPLE2\ESSAI.HDV (bloc 0 : amorce qui affiche un message puis lit le
  bloc 1 en $2000 par le pilote de blocs $C50A ; bloc 1 : motif) }
Procedure TestHd;
Var Img : PBytes; I : LongInt; Nom : String; Ok : Boolean;
Const
  Msg = 'AMORCE HDV';
Begin
  Img := BigMem(16 * 512 + 16);
  If Img = Nil Then Exit;
  FillChar(Img^[0], 16 * 512, 0);
  For I := 0 To 511 Do Img^[512 + I] := (I * 7) And $FF;
  PokeHex($0800, '01 A0 00 B9 80 08 F0 06 20 ED FD C8 D0 F5 A9 01 85 42 A9 50 85 43 A9 00 85 44 ' +
                 'A9 20 85 45 A9 01 85 46 A9 00 85 47 20 0A C5 4C 69 FF');
  For I := 0 To $7F Do Img^[I] := Ram[$0800 + I];
  For I := 1 To Length(Msg) Do Img^[$80 + I - 1] := Ord(Msg[I]) Or $80;
  Nom := HostDir + 'ESSAI.HDV';
  If Not WriteFile(Nom, Img^[0], 16 * 512) Then
  Begin
    TestCheck('disque dur : ecriture de ' + Nom, False);
    Exit;
  End;
  TestCheck('disque dur : ' + Nom + ' monte (16 blocs)', HdInsert(Nom) And (HdBlocks = 16));
  If Not HdOn Then Exit;
  TestCheck('disque dur : carte en $C500 (empreinte ProDOS, pilote en $C50A)',
            (Rd($C501) = $20) And (Rd($C503) = 0) And (Rd($C505) = 3) And (Rd($C5FF) = $0A));
  DkEject(0); DkEject(1);
  MachinePower;
  TestCheck('disque dur : amorce sans disquette (connecteur 5)', TestWaitLine('*', 300) And ScreenHas(Msg));
  TestCheck('disque dur : lecture du bloc 1 par $C50A',
            (Ram[$2000] = 0) And (Ram[$2001] = 7) And (Ram[$21FF] = (511 * 7) And $FF));
  { ecriture du bloc 5 puis relecture }
  For I := 0 To 511 Do Ram[$3000 + I] := (I Xor $5A) And $FF;
  Ok := HdBlock(True, 5, $3000) = 0;
  FillChar(Ram[$3000], 512, 0);
  Ok := Ok And (HdBlock(False, 5, $3000) = 0);
  For I := 0 To 511 Do
    If Ram[$3000 + I] <> (I Xor $5A) And $FF Then Ok := False;
  TestCheck('disque dur : ecriture et relecture du bloc 5', Ok);
  HdEject;
End;

Procedure TestMain(Bin : String);
Begin
  TestFails := 0;
  ComOut('APPLE2 /TEST : ROM ' + RomName + ', vecteur RESET $' + Hx(Rd($FFFC) Or (Rd($FFFD) Shl 8), 4));
  MachinePower;
  For TestFails := 1 To TraceN Do
  Begin
    ComOut('T ' + Hx(RPC, 4) + ' ' + Hx(Rd(RPC), 2) + ' ' + Hx(RA, 2) + ' ' + Hx(RX, 2) + ' ' + Hx(RY, 2) + ' ' +
           Hx(RS, 2) + ' ' + Hx(GetP, 2));
    Cyc := 0;
    CpuRun(1);
  End;
  TestFails := 0;
  RunFrame(1);
  ComOut('APPLE2 /TEST : apres une trame, PC=$' + Hx(RPC, 4) + ' A=$' + Hx(RA, 2) + ' S=$' + Hx(RS, 2) +
         ' cycles ' + IStr(TotCyc) + ' arret ' + IStr(Ord(CpuJam)));
  TestCheck('invite du BASIC (OS2-ZERO ][ puis ])', TestWaitLine(']', 300) And ScreenHas('OS2-ZERO ]['));
  { petit programme BASIC }
  TestHome;
  TypeText('10 FOR I = 1 TO 4: PRINT I * I;" ";: NEXT'#13);
  TypeText('20 PRINT: PRINT "FIN";2 ^ 10'#13);
  TypeText('RUN'#13);
  TestCheck('programme BASIC (FOR, PRINT, ^)', TestWaitLine('1 4 9 16', 600) And TestWaitLine('FIN1024', 120));
  TestHome;
  TypeText('LIST'#13);
  TestCheck('LIST', TestWaitLine('20  PRINT : PRINT "FIN";2 ^ 10', 300) And ScreenHas('10  FOR I = 1 TO 4: PRINT I * I'));
  TestHome;
  TypeText('A$ = "OS2": B$ = A$ + "-ZERO": PRINT B$;LEN(B$);MID$(B$,5,2)'#13);
  TestCheck('chaines', TestWaitLine('OS2-ZERO8ZE', 300));
  { binaire produit par OS2PC -CAPPLEIIBIN }
  If Bin = '' Then Bin := 'C:\APPLE2\BONJOUR.BIN';
  TestHome;
  If LoadBin(Bin, True) Then
    TestCheck('binaire ' + Bin, TestWaitLine(']', 300) And TestWaitLine('BONJOUR DE PASCAL', 1))
  Else TestCheck('binaire ' + Bin + ' (fichier illisible)', False);
  { moniteur }
  TestHome;
  TypeText('CALL -151'#13);
  TestCheck('moniteur (CALL -151)', TestWaitLine('*', 120));
  TypeText('300:A9 C1 20 ED FD 60'#13);
  TypeText('300.305'#13);
  TestCheck('moniteur : examen', TestWaitLine('0300- A9 C1 20 ED FD 60', 120));
  TypeText('300G'#13);
  TestCheck('moniteur : G', TestWaitLine('A', 120));
  KeyPush(3); KeyPush(13);
  TestCheck('retour au BASIC (Ctrl+C)', TestWaitLine(']', 120));
  TestScreen;
  TestEntries;
  TestScreen;
  TestDisk;
  TestScreen;
  TestHd;
  TestScreen;
  If TestFails = 0 Then ComOut('APPLE2 /TEST : tout est correct')
  Else ComOut('APPLE2 /TEST : ' + IStr(TestFails) + ' essai(s) en echec');
End;

{$IFDEF OS2PC}
{ ==================================================================== }
{ Frontal d'OS2-Zero : fenetre de Presentation Manager, plein ecran,    }
{ son du haut-parleur, manette et clavier                               }
{ ==================================================================== }
{ Deux fils :
  - le fil de l'emulation (EmuThread) fait tourner l'Apple II trame par
    trame (17030 cycles, 60 par seconde) : il applique les demandes de
    la fenetre (programme, disquette, ROM, reinitialisation), lit la
    manette, produit le son de la trame (basculements du haut-parleur
    notes dans SpkLog, a leur cycle), refait l'image quand l'ecran a
    change (ScrDirty) et attend le temps reel ;
  - le fil principal est la fenetre de PM (minuterie de 30 ms : image,
    titre) ou, avec /FS, la boucle du plein ecran.
  L'image (560 x 384, 8 bits, rangees du bas vers le haut) est remise a
  la fenetre par DrawPend : tant qu'elle ne l'a pas affichee, l'emulation
  n'y touche plus (pas de dechirure). Le clavier de l'Apple II+ ne donne
  que des caracteres (majuscules) : les touches de l'hote sont traduites
  en codes de l'Apple II (fleches gauche et droite = Ctrl+H et Ctrl+U,
  Retour, Echap, Ctrl+lettre) et mises dans la file KeyQ. }

Const
  WM_CREATE = $0001; WM_DESTROY = $0002; WM_COMMAND = $0020; WM_PAINT = $0023;
  WM_TIMER = $0024; WM_CLOSE = $0029; WM_QUIT = $002A; WM_CONTROL = $0030; WM_INITMENU = $0033;
  WM_MENUEND = $0035; WM_MOUSEMOVE = $0070; WM_BUTTON1DOWN = $0071; WM_BUTTON1UP = $0072;
  WM_BUTTON1DBLCLK = $0073; WM_BUTTON2DOWN = $0074; WM_BUTTON2UP = $0075; WM_BUTTON2DBLCLK = $0076;
  WM_CHAR = $007A; WM_ERASEBACKGROUND = $004F;
  FCF_TITLEBAR = 1; FCF_SYSMENU = 2; FCF_MINBUTTON = $10; FCF_DLGBORDER = $100; FCF_BORDER = $200;
  FCF_TASKLIST = $800;
  HWND_DESKTOP = 1; HWND_TOP = 3;
  SWP_SIZE = 1; SWP_MOVE = 2; SWP_ZORDER = 4; SWP_SHOW = 8; SWP_ACTIVATE = $80;
  SV_CXSCREEN = 20; SV_CYSCREEN = 21;
  WS_VISIBLE = LongInt($80000000); WS_TABSTOP = $00020000;
  WC_BUTTON = LongInt($FFFF0003); WC_STATIC = LongInt($FFFF0005); WC_ENTRYFIELD = LongInt($FFFF0006);
  WC_LISTBOX = LongInt($FFFF0007);
  BS_PUSHBUTTON = 0; BS_DEFAULT = $0400;
  SS_TEXT = 1; DT_VCENTER = $0400;
  ES_AUTOSCROLL = 4; ES_MARGIN = 8; EM_SETTEXTLIMIT = $0143; EM_SETSEL = $0142;
  LM_INSERTITEM = $0161; LM_QUERYSELECTION = $0165; LM_DELETEALL = $016E;
  LN_SELECT = 1; LN_ENTER = 5;
  MIS_TEXT = 1; MIS_SEPARATOR = 4; MIS_SUBMENU = $10;
  MIA_CHECKED = $2000; MIA_DISABLED = $4000; MM_SETITEMATTR = $0192;
  MB_OK = 0; MB_YESNO = 4; MB_ERROR = $40; MB_WARNING = $20; MB_INFORMATION = $30; MB_ICONQUESTION = $10;
  MB_MOVEABLE = $4000; MBID_YES = 6;
  KC_CHAR = 1; KC_VIRTUALKEY = 2; KC_SCANCODE = 4; KC_SHIFT = 8; KC_CTRL = $10; KC_ALT = $20; KC_KEYUP = $40;
  VK_ENTER = $1E; VK_NEWLINE = $08; VK_ESC = $0F;
  CLR_PALEGRAY = 15;
  ID_OK = 1; ID_CANCEL = 2; ID_EF = 20; ID_LIST = 21;
  { menus }
  idFile = 100; idOpenPrg = 101; idInsD1 = 102; idInsD2 = 103; idEjD1 = 104; idEjD2 = 105;
  idLoadRom = 106; idCtrlReset = 107; idPaste = 108; idExit = 109;
  idInsHd = 110; idEjHd = 111;
  idMach = 200; idPause = 201; idReset = 202; idPower = 203; idSpdM = 204;
  idSpd0 = 210;                        { 210 a 212 : normale, double, maximale }
  idOpt = 300; idCol0 = 301;           { 301 a 303 : couleur, vert, blanc }
  idSound = 305; idPad = 306;
  idHelpM = 400; idKeys = 401; idUsage = 402; idAbout = 403;
  TimerId = 1;
  PmW = ScrW; PmH = ScrH;              { 560 x 384 : chaque point de l'Apple II en 2 x 2 }
  RingS = 16384;                       { trames de l'anneau du son (44 100 Hz, stereo) }
  RingBytes = RingS * 4;
  OutRate = 44100;
  SpeedTab : Array[0..2] Of LongInt = (100, 200, 0);
  { requetes de la fenetre au fil de l'emulation }
  RqProg = 1; RqDisk = 2; RqEject = 3; RqRom = 4; RqReset = 5; RqPower = 6; RqPaste = 7;
  RqHd = 8; RqHdEject = 9;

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
Function WinQueryWindowRect(H, P : LongInt) : LongInt; External 'PMWIN';
Function WinSetWindowPos(H, HB, X, Y, Cx, Cy, Fl : LongInt) : LongInt; External 'PMWIN';
Function WinQueryWindowPos(H, P : LongInt) : LongInt; External 'PMWIN';
Function WinSetWindowText(H, P : LongInt) : LongInt; External 'PMWIN';
Function WinQueryWindowText(H, Cch, P : LongInt) : LongInt; External 'PMWIN';
Function WinMessageBox(HPar, HOwn, PText, PCap, Id, Fl : LongInt) : LongInt; External 'PMWIN';
Function WinSendMsg(H, Msg, Mp1, Mp2 : LongInt) : LongInt; External 'PMWIN';
Function WinPostMsg(H, Msg, Mp1, Mp2 : LongInt) : LongInt; External 'PMWIN';
Function WinCreateMenu(HPar, P : LongInt) : LongInt; External 'PMWIN';
Function WinQuerySysValue(HD, Ix : LongInt) : LongInt; External 'PMWIN';
Function WinSetFocus(HD, H : LongInt) : LongInt; External 'PMWIN';
Function WinSetActiveWindow(HD, H : LongInt) : LongInt; External 'PMWIN';
Function WinEnableWindow(H, En : LongInt) : LongInt; External 'PMWIN';
Function WinCalcFrameRect(H, P, FClient : LongInt) : LongInt; External 'PMWIN';
Function WinSetPresParam(H, Id, Cb, P : LongInt) : LongInt; External 'PMWIN';
Function WinStartTimer(Hab, H, Id, Dt : LongInt) : LongInt; External 'PMWIN';
Function WinStopTimer(Hab, H, Id : LongInt) : LongInt; External 'PMWIN';
Function WinOpenClipbrd(Hab : LongInt) : LongInt; External 'PMWIN';
Function WinQueryClipbrdData(Hab, Fmt : LongInt) : LongInt; External 'PMWIN';
Function WinCloseClipbrd(Hab : LongInt) : LongInt; External 'PMWIN';
Function GpiDrawBits(Hps, PBits, Pbmi, N, P, Rop, Fl : LongInt) : LongInt; External 'PMGPI';
Function PrfQueryProfileString(H, A, K, Df, B, M : LongInt) : LongInt; External 'PMMERGE';
Function PrfWriteProfileString(H, A, K, D : LongInt) : LongInt; External 'PMMERGE';
Function KMouRead(P : LongInt) : LongInt; External 'DOSCALLS' Name 'KrnMouRead';

Var
  { chaines du fil de la fenetre (Z() est au fil de l'emulation) }
  PNameZ, PNameZ2 : Array[0..511] Of Byte;
  FailBuf : Array[0..63] Of Byte;
  LBuf : Array[0..2047] Of Byte;
  LLen : LongInt;
  { reglages }
  SpeedSel : LongInt;
  SndOn, PadOn, FsMode, FsNoVbe : Boolean;
  RomPath, LastDir : String;
  StartArg : String;
  { fil de l'emulation }
  EmuTid : LongInt;
  EmuQuit, EmuGone, Paused : Boolean;
  EmuFrames : LongInt;
  ReqOp, ReqDrv : LongInt;
  ReqPath : String;
  ReqOk : Boolean;
  PasteBuf : PBytes;                   { texte a taper (presse-papiers), termine par 0 }
  PasteLen : LongInt;
  DiskSaveT : LongInt;
  { image }
  DrawPend, PalOut : Boolean;
  RenderT : LongInt;
  { cadence }
  PaceT0, PaceAcc : LongInt;
  PaceReset : Boolean;
  FpsT, FpsN, FpsVal : LongInt;
  { souris comme manettes (sans GAMEPAD.DLL) }
  MouseX, MouseY, MouseBtn : LongInt;

Function PZ(S : String) : LongInt;
Begin
  PutZ(LongInt(@PNameZ), S);
  PZ := LongInt(@PNameZ);
End;

Function PZ2(S : String) : LongInt;
Begin
  PutZ(LongInt(@PNameZ2), S);
  PZ2 := LongInt(@PNameZ2);
End;

Function Lo16(V : LongInt) : LongInt;
Begin
  Lo16 := V And $FFFF;
End;

Function Hi16(V : LongInt) : LongInt;
Begin
  Hi16 := (V Shr 16) And $FFFF;
End;

Function Sx16(V : LongInt) : LongInt;
Begin
  V := V And $FFFF;
  If V >= $8000 Then V := V - $10000;
  Sx16 := V;
End;

Function Trim(S : String) : String;
Begin
  While (S <> '') And (S[1] = ' ') Do Delete(S, 1, 1);
  While (S <> '') And (S[Length(S)] = ' ') Do Delete(S, Length(S), 1);
  Trim := S;
End;

Function FeBase(S : String) : String;
Var K : LongInt;
Begin
  K := Length(S);
  While (K > 0) And (S[K] <> '\') And (S[K] <> ':') Do Dec(K);
  FeBase := Copy(S, K + 1, 255);
End;

Function FeDir(S : String) : String;
Var K : LongInt;
Begin
  K := Length(S);
  While (K > 0) And (S[K] <> '\') And (S[K] <> ':') Do Dec(K);
  FeDir := Copy(S, 1, K);
End;

Procedure LClr;
Begin
  LLen := 0;
  LBuf[0] := 0;
End;

Procedure LAdd(S : String);
Var K : LongInt;
Begin
  For K := 1 To Length(S) Do
    If LLen < 2046 Then
    Begin
      If S[K] = '|' Then LBuf[LLen] := 10 Else LBuf[LLen] := Ord(S[K]);
      Inc(LLen);
    End;
  LBuf[LLen] := 0;
End;

{ ------------------------------------------- profil de l'utilisateur }

Function PrfGet(Key : String) : String;
Var B : Array[0..299] Of Byte;
Begin
  B[0] := 0;
  Dummy := PrfQueryProfileString(-1, PZ('APPLE2'), PZ2(Key), 0, LongInt(@B), 290);
  PrfGet := GetZ(LongInt(@B));
End;

Procedure PrfPut(Key, Value : String);
Var B : Array[0..299] Of Byte;
Begin
  PutZ(LongInt(@B), Value);
  Dummy := PrfWriteProfileString(-1, PZ('APPLE2'), PZ2(Key), LongInt(@B));
End;

Function PrfInt(Key : String; Def : LongInt) : LongInt;
Var S : String;
Begin
  S := PrfGet(Key);
  If S = '' Then PrfInt := Def Else PrfInt := SVal(S, Def);
End;

Procedure SaveSettings;
Begin
  PrfPut('SPEED', IStr(SpeedSel));
  PrfPut('MONO', IStr(MonoMode));
  PrfPut('SOUND', IStr(Ord(SndOn)));
  PrfPut('PAD', IStr(Ord(PadOn)));
  PrfPut('ROM', RomPath);
  PrfPut('DIR', LastDir);
End;

Procedure LoadSettings;
Begin
  SpeedSel := MinL(2, MaxL(0, PrfInt('SPEED', 0)));
  MonoMode := MinL(2, MaxL(0, PrfInt('MONO', 0)));
  SndOn := PrfInt('SOUND', 1) <> 0;
  PadOn := PrfInt('PAD', 1) <> 0;
  RomPath := PrfGet('ROM');
  LastDir := PrfGet('DIR');
  If LastDir = '' Then LastDir := 'C:\APPLE2\';
End;

{ ==================================================================== }
{ Appels des DLL chargees a l'execution (MDM, GAMEPAD)                   }
{ ==================================================================== }

Function DllCall(F, P1, P2, P3, P4, P5 : LongInt) : LongInt;
Var Rv : LongInt;
Begin
  Rv := -1;
  If F <> 0 Then
    asm
      push ebx
      push esi
      push edi
      mov ebx,esp
      mov eax,P5
      push eax
      mov eax,P4
      push eax
      mov eax,P3
      push eax
      mov eax,P2
      push eax
      mov eax,P1
      push eax
      mov eax,F
      call eax
      mov esp,ebx
      pop edi
      pop esi
      pop ebx
      mov Rv,eax
    end;
  DllCall := Rv;
End;

Function ProcOf(M : LongInt; S : String) : LongInt;
Var A : LongInt;
Begin
  A := 0;
  If (M = 0) Or (DosQueryProcAddr(M, 0, PZ(S), LongInt(@A)) <> 0) Then A := 0;
  ProcOf := A;
End;

{ ==================================================================== }
{ Son : haut-parleur de l'Apple II ($C030) -> flux de MDM.DLL           }
{ ==================================================================== }
{ Chaque acces a $C030 inverse la membrane ; la trame note le cycle de
  chaque basculement (SpkLog). Le son de la trame (735 echantillons a
  44 100 Hz) suit ces basculements ; un filtre passe-haut ramene le
  niveau a zero quand le haut-parleur se tait (pas de composante
  continue). }

Var
  MdmMod, FnStream, FnFeed, FnStop : LongInt;
  StreamOn : Boolean;
  Fed, SndT0, SndF0 : LongInt;
  Ring : Array[0..RingBytes - 1] Of Byte;
  SampAcc, HpX, HpY : LongInt;

Procedure MdmLoad;
Begin
  MdmMod := 0; FnStream := 0; FnFeed := 0; FnStop := 0;
  If DosLoadModule(LongInt(@FailBuf), 64, PZ('MDM'), LongInt(@MdmMod)) <> 0 Then
  Begin
    MdmMod := 0;
    Exit;
  End;
  FnStream := ProcOf(MdmMod, 'MDMSTREAM'); FnFeed := ProcOf(MdmMod, 'MDMFEED');
  FnStop := ProcOf(MdmMod, 'MDMSTOP');
  If (FnStream = 0) Or (FnFeed = 0) Then
  Begin
    FnStream := 0; FnFeed := 0;
  End;
End;

Procedure SndStop;
Begin
  If StreamOn And (FnStop <> 0) Then Dummy := DllCall(FnStop, 0, 0, 0, 0, 0);
  StreamOn := False;
End;

Procedure SndPut(V : LongInt);
Var P : LongInt;
Begin
  P := (Fed Mod RingS) * 4;
  PokeL(LongInt(@Ring) + P, (V And $FFFF) Or (V Shl 16));
  Inc(Fed);
End;

Procedure SndStart;
Var K : LongInt;
Begin
  StreamOn := False; Fed := 0;
  If FnStream = 0 Then Exit;
  FillChar(Ring, RingBytes, 0);
  For K := 1 To 2600 Do SndPut(0);
  SndT0 := NowMs; SndF0 := 0;
  If DllCall(FnStream, LongInt(@Ring), RingBytes, OutRate, 16, 2) = 0 Then
  Begin
    StreamOn := True;
    Dummy := DllCall(FnFeed, Fed * 4, 0, 0, 0, 0);
  End;
End;

{ position que devrait avoir l'ecriture d'apres l'horloge (0,2 s d'avance) }
Function SndTarget : LongInt;
Var Now : LongInt;
Begin
  Now := NowMs;
  While Now - SndT0 >= 10000 Do
  Begin
    SndT0 := SndT0 + 10000;
    SndF0 := SndF0 + 441000;
  End;
  SndTarget := SndF0 + (Now - SndT0) * 441 Div 10 + 8820;
End;

Procedure SoundFrame(Play : Boolean);
Var N, I, J, T, X, Lim : LongInt;
Begin
  SampAcc := SampAcc + OutRate;
  N := SampAcc Div 60;
  SampAcc := SampAcc Mod 60;
  If Not Play Then
  Begin
    If (SpkN And 1) <> 0 Then SpkLevel := 1 - SpkLevel;
    Exit;
  End;
  T := SndTarget;
  If Fed > T + 4410 Then N := 0;
  If Fed < T - 4410 Then
    While Fed < T - 2205 Do SndPut(0);
  J := 0;
  For I := 0 To N - 1 Do
  Begin
    Lim := (I + 1) * FrameCyc Div MaxL(1, N);
    While (J < SpkN) And (SpkLog[J] < Lim) Do
    Begin
      SpkLevel := 1 - SpkLevel;
      Inc(J);
    End;
    If SpkLevel <> 0 Then X := 7000 Else X := -7000;
    HpY := X - HpX + (HpY * 250) Div 256;
    HpX := X;
    SndPut(MaxL(-32000, MinL(32000, HpY)));
  End;
  While J < SpkN Do
  Begin
    SpkLevel := 1 - SpkLevel;
    Inc(J);
  End;
  If StreamOn Then Dummy := DllCall(FnFeed, Fed * 4, 0, 0, 0, 0);
End;

{ ==================================================================== }
{ Manettes : GAMEPAD.DLL (deux axes -> PDL(0) et PDL(1), boutons A et B }
{ -> boutons 0 et 1) ; sans manette, la souris dans la fenetre          }
{ ==================================================================== }

Var
  GpMod, FnOpen, FnClose, FnPoll : LongInt;
  PadOk : Boolean;
  GpSt : Array[0..15] Of LongInt;

Procedure PadLoad;
Begin
  PadOk := False; GpMod := 0; FnOpen := 0; FnClose := 0; FnPoll := 0;
  If DosLoadModule(LongInt(@FailBuf), 64, PZ('GAMEPAD'), LongInt(@GpMod)) <> 0 Then
  Begin
    GpMod := 0;
    Exit;
  End;
  FnOpen := ProcOf(GpMod, 'GpOpen'); FnClose := ProcOf(GpMod, 'GpClose'); FnPoll := ProcOf(GpMod, 'GpPoll');
  If (FnOpen = 0) Or (FnPoll = 0) Then Exit;
  If DllCall(FnOpen, 0, 0, 0, 0, 0) < 0 Then Exit;
  PadOk := True;
End;

Procedure PadClose;
Begin
  If PadOk And (FnClose <> 0) Then Dummy := DllCall(FnClose, 0, 0, 0, 0, 0);
  PadOk := False;
End;

Procedure PadFrame;
Var B : LongInt;
Begin
  If Not PadOn Then
  Begin
    Pdl[0] := 128; Pdl[1] := 128;
    Btn[0] := False; Btn[1] := False;
    Exit;
  End;
  If PadOk Then
  Begin
    FillChar(GpSt, SizeOf(GpSt), 0);
    If (DllCall(FnPoll, 0, LongInt(@GpSt), 0, 0, 0) = 0) And (GpSt[0] <> 0) Then
    Begin
      B := GpSt[1];
      Pdl[0] := MaxL(0, MinL(255, (GpSt[2] + 32768) Div 256));
      Pdl[1] := MaxL(0, MinL(255, (GpSt[3] + 32768) Div 256));
      Btn[0] := (B And 5) <> 0;
      Btn[1] := (B And 10) <> 0;
      Exit;
    End;
  End;
  { la souris : position dans l'image (0 a 255), boutons 1 et 2 }
  Pdl[0] := MaxL(0, MinL(255, MouseX * 256 Div PmW));
  Pdl[1] := MaxL(0, MinL(255, MouseY * 256 Div PmH));
  Btn[0] := (MouseBtn And 1) <> 0;
  Btn[1] := (MouseBtn And 2) <> 0;
End;

{ ==================================================================== }
{ Clavier : touche de l'hote -> code de l'Apple II                       }
{ ==================================================================== }
{ Sc : code de balayage du PC, Ch : caractere de l'hote, Ext : touche
  etendue, Ctrl : touche Ctrl enfoncee. F12 = Ctrl+Reset. }
Procedure HostKey(Sc, Ch : LongInt; Ext, Ctrl : Boolean);
Var C : LongInt;
Begin
  C := -1;
  Case Sc Of
    $4B : If Ext Or (Ch = 0) Or (Ch = $E0) Then C := 8;       { fleche gauche }
    $4D : If Ext Or (Ch = 0) Or (Ch = $E0) Then C := 21;      { fleche droite }
    $48 : If Ext Or (Ch = 0) Or (Ch = $E0) Then C := 11;      { haut (Apple IIe) }
    $50 : If Ext Or (Ch = 0) Or (Ch = $E0) Then C := 10;      { bas }
    $1C : C := 13;
    $0E : C := 8;
    $01 : C := 27;
    $0F : C := 9;
    $58 : Begin                                               { F12 : Ctrl+Reset }
            ReqOp := RqReset;
            Exit;
          End;
  End;
  If C < 0 Then
  Begin
    If (Ch = 0) Or (Ch = $E0) Or (Ch > 127) Then Exit;
    C := Ch;
    If Ctrl And (((C >= $40) And (C <= $5F)) Or ((C >= $61) And (C <= $7A))) Then C := C And $1F;
    If (C >= $61) And (C <= $7A) Then C := C - 32;
  End;
  KeyPush(C);
End;

{ ==================================================================== }
{ Fil de l'emulation                                                    }
{ ==================================================================== }

Procedure PostQuit; Forward;

{ programme ou disquette demande (fichier) : .DSK .DO .PO .NIB .WOZ .2MG
  -> lecteur 1 et demarrage ; .HDV (ou .PO, .2MG plus grand qu'une
  disquette) -> disque dur du connecteur 5 et demarrage ; .BIN -> memoire et JMP ; .BAS (ou texte) -> tape au clavier
  apres NEW, puis RUN }
Function OpenFile(Path : String; Run : Boolean) : Boolean;
Var E : String;
Begin
  OpenFile := False;
  E := UpStr(ExtOf(Path));
  If (E = 'DSK') Or (E = 'DO') Or (E = 'PO') Or (E = 'NIB') Or (E = 'WOZ') Or (E = '2MG') Or (E = 'HDV') Then
  Begin
    If (E <> 'HDV') And DkInsert(0, Path) Then
    Begin
      If Run Then MachinePower;
      OpenFile := True;
    End
    Else If ((E = 'HDV') Or (E = 'PO') Or (E = '2MG')) And HdInsert(Path) Then
    Begin
      { disque dur : le lecteur 1 est vide pour demarrer dessus }
      DkEject(0);
      If Run Then MachinePower;
      OpenFile := True;
    End;
  End
  Else If E = 'BIN' Then
  Begin
    { attendre l'invite du BASIC pour ne pas couper la mise sous tension }
    OpenFile := LoadBin(Path, Run);
  End
  Else
  Begin
    KeyQt := KeyQh;
    TypeText('NEW'#13);
    If Not TypeFile(Path) Then Exit;
    If Run Then TypeText('RUN'#13);
    OpenFile := True;
  End;
End;

Procedure HostRequests;
Var D, K : LongInt;
Begin
  If ReqOp <> 0 Then
  Begin
    ReqOk := True;
    Case ReqOp Of
      RqProg : ReqOk := OpenFile(ReqPath, True);
      RqDisk : ReqOk := DkInsert(ReqDrv, ReqPath);
      RqEject : DkEject(ReqDrv);
      RqHd : Begin
               ReqOk := HdInsert(ReqPath);
               If ReqOk And Not DkPresent[0] Then MachinePower;
             End;
      RqHdEject : HdEject;
      RqRom : Begin
                ReqOk := LoadRom(ReqPath);
                If ReqOk Then MachinePower;
              End;
      RqReset : MachineReset;
      RqPower : MachinePower;
      RqPaste : ;
    End;
    ReqOp := 0;
    PaceReset := True;
  End;
  { presse-papiers : verse dans la file du clavier a mesure qu'elle se vide }
  If (PasteBuf <> Nil) And (PasteLen > 0) And (((KeyQh - KeyQt) And 65535) < 256) Then
  Begin
    K := 0;
    While (K < PasteLen) And (K < 2048) Do Inc(K);
    For D := 0 To K - 1 Do
    Begin
      If PasteBuf^[D] = 10 Then
      Begin
        If (D = 0) Or (PasteBuf^[D - 1] <> 13) Then KeyPush(13);
      End
      Else If (PasteBuf^[D] >= 32) And (PasteBuf^[D] < 127) Then
      Begin
        If (PasteBuf^[D] >= $61) And (PasteBuf^[D] <= $7A) Then KeyPush(PasteBuf^[D] - 32)
        Else KeyPush(PasteBuf^[D]);
      End
      Else If PasteBuf^[D] = 13 Then KeyPush(13)
      Else If PasteBuf^[D] = 9 Then KeyPush(32);
    End;
    Move(PasteBuf^[K], PasteBuf^[0], PasteLen - K);
    PasteLen := PasteLen - K;
  End;
  { disquettes modifiees : enregistrees toutes les 5 secondes }
  Inc(DiskSaveT);
  If DiskSaveT >= 300 Then
  Begin
    DiskSaveT := 0;
    For D := 0 To 1 Do DkSave(D);
  End;
End;

Function EmuThread(Arg0 : LongInt) : LongInt;
Var Spd, Now, Due, T0 : LongInt; Play : Boolean;
Begin
  Dummy := KTaskCtl(37, 1, 0, 0);
  PaceReset := True;
  While Not EmuQuit Do
  Begin
    HostRequests;
    If Paused Then
    Begin
      SndStop;
      SleepMs(20);
      PaceReset := True;
      Continue;
    End;
    PadFrame;
    Spd := SpeedTab[SpeedSel];
    If Spd = 0 Then
    Begin
      { vitesse maximale : des trames pendant 25 ms, puis l'image }
      T0 := NowMs;
      Repeat
        RunFrame(1);
        Inc(EmuFrames);
        SpkN := 0;
      Until (NowMs - T0 >= 25) Or EmuQuit Or (ReqOp <> 0);
    End
    Else
    Begin
      RunFrame(Spd Div 100);
      Inc(EmuFrames);
    End;
    { son : seulement a la vitesse normale }
    Play := SndOn And (Spd = 100) And (FnStream <> 0);
    If Play And Not StreamOn Then SndStart;
    If Not Play And StreamOn Then SndStop;
    SoundFrame(StreamOn);
    { image : au plus 30 fois par seconde, quand l'ecran a change }
    Now := NowMs;
    If Not DrawPend And (ScrDirty Or PalDirty) And (Now - RenderT >= 30) Then
    Begin
      RenderT := Now;
      If PalDirty Then
      Begin
        PalDirty := False;
        PalOut := True;
      End;
      Render;
      DrawPend := True;
    End;
    If CpuJam Then
    Begin
      { instruction illegale : la machine s'arrete (Ctrl+Reset la relance) }
      SleepMs(20);
      PaceReset := True;
      Continue;
    End;
    { temps reel }
    If Spd = 0 Then Continue;
    Now := NowMs;
    If PaceReset Then
    Begin
      PaceReset := False;
      PaceT0 := Now; PaceAcc := 0;
    End;
    PaceAcc := PaceAcc + 16667;
    Due := PaceT0 + PaceAcc Div 1000;
    If Now - Due > 250 Then
    Begin
      PaceT0 := Now; PaceAcc := 0;
    End
    Else If Due > Now Then SleepMs(Due - Now);
    If PaceAcc > 100000000 Then
    Begin
      PaceT0 := PaceT0 + PaceAcc Div 1000;
      PaceAcc := PaceAcc Mod 1000;
    End;
  End;
  DkSave(0); DkSave(1);
  HdEject;
  SndStop;
  EmuGone := True;
  EmuThread := 0;
End;

Procedure EmuStart;
Begin
  EmuQuit := False; EmuGone := False; Paused := False;
  EmuTid := 0;
  If DosCreateThread(LongInt(@EmuTid), LongInt(@EmuThread), 0, 0, 1048576) <> 0 Then
  Begin
    EmuTid := 0;
    EmuGone := True;
  End;
End;

Procedure EmuStop;
Var T : LongInt;
Begin
  EmuQuit := True;
  Paused := False;
  T := NowMs;
  While (EmuTid <> 0) And Not EmuGone And (NowMs - T < 5000) Do Dummy := DosSleep(10);
End;

{ demande au fil de l'emulation ; attend qu'il l'ait faite (2 s au plus) }
Function Request(Op, Drv : LongInt; Path : String) : Boolean;
Var T : LongInt;
Begin
  T := NowMs;
  While (ReqOp <> 0) And (NowMs - T < 2000) Do Dummy := DosSleep(10);
  ReqPath := Path; ReqDrv := Drv; ReqOk := False;
  ReqOp := Op;
  If EmuGone Then
  Begin
    HostRequests;
    Request := ReqOk;
    Exit;
  End;
  T := NowMs;
  While (ReqOp <> 0) And (NowMs - T < 2000) Do Dummy := DosSleep(10);
  Request := ReqOk And (ReqOp = 0);
End;

{ ==================================================================== }
{ Fenetre de Presentation Manager                                       }
{ ==================================================================== }

Var
  Hab, Hmq, Frame, Client, MenuHw : LongInt;
  Qmsg : Array[0..7] Of LongInt;
  MenuT : Array[0..2047] Of Byte;
  MenuLen : LongInt;
  Bmi : Array[0..16 + 256 * 4 - 1] Of Byte;
  DeskCx, DeskCy : LongInt;
  MenuOn : Boolean;
  InDlg : LongInt;
  TitleS : String;
  { boites de dialogue }
  DlgEnd, DlgFr, DlgCl, DlgW, DlgH, DlgEf, DlgLb, DlgDl : LongInt;
  FdDir, FdMask, FdRes : String;
  FdN : LongInt;
  FdItem : Array[0..299] Of String[40];
  FindBuf : Array[0..2047] Of Byte;

Procedure PostQuit;
Begin
  If FsMode Then Exit;
  If Client <> 0 Then Dummy := WinPostMsg(Client, WM_CLOSE, 0, 0);
End;

Function MsgBox(T : String; Fl : LongInt) : LongInt;
Var I : LongInt;
Begin
  For I := 1 To Length(T) Do If T[I] = '|' Then T[I] := Chr(10);
  Inc(InDlg);
  MsgBox := WinMessageBox(HWND_DESKTOP, Frame, PZ(T), PZ2('Apple II'), 0, Fl Or MB_MOVEABLE);
  Dec(InDlg);
End;

Function LMsgBox(Cap : String; Fl : LongInt) : LongInt;
Begin
  Inc(InDlg);
  LMsgBox := WinMessageBox(HWND_DESKTOP, Frame, LongInt(@LBuf), PZ2(Cap), 0, Fl Or MB_MOVEABLE);
  Dec(InDlg);
End;

Function PmFileExists(Path : String) : Boolean;
Var H, A : LongInt;
Begin
  H := 0; A := 0;
  PmFileExists := False;
  If DosOpen(PZ(Path), LongInt(@H), LongInt(@A), 0, 0, 1, $40, 0) <> 0 Then Exit;
  Dummy := DosClose(H);
  PmFileExists := True;
End;

Function PmDirExists(D : String) : Boolean;
Var H, N, A : LongInt;
Begin
  PmDirExists := False;
  If (Length(D) > 3) And (D[Length(D)] = '\') Then D := Copy(D, 1, Length(D) - 1);
  If (Length(D) = 3) And (D[2] = ':') Then
  Begin
    PmDirExists := True;
    Exit;
  End;
  H := -1; N := 1;
  If DosFindFirst(PZ(D), LongInt(@H), $37, LongInt(@FindBuf), SizeOf(FindBuf), LongInt(@N), 1) = 0 Then
  Begin
    A := PeekB(LongInt(@FindBuf) + 24);
    Dummy := DosFindClose(H);
    PmDirExists := (A And $10) <> 0;
  End;
End;

{ ------------------------------------------- menus }

Procedure MnB(V : LongInt);
Begin
  MenuT[MenuLen] := V And 255;
  Inc(MenuLen);
End;

Procedure MnW(V : LongInt);
Begin
  MnB(V And 255); MnB((V Shr 8) And 255);
End;

Function PmMnOpen : LongInt;
Begin
  PmMnOpen := MenuLen;
  MnW(0); MnW(0); MnW(0);
End;

Procedure PmMnClose(H, Count : LongInt);
Begin
  PokeW(LongInt(@MenuT) + H, MenuLen - H);
  PokeW(LongInt(@MenuT) + H + 4, Count);
End;

Procedure MnItem(Style, Attr, Id : LongInt; S : String);
Var K : LongInt;
Begin
  MnW(Style); MnW(Attr); MnW(Id);
  If (Style And MIS_SEPARATOR) = 0 Then
  Begin
    For K := 1 To Length(S) Do MnB(Ord(S[K]));
    MnB(0);
  End;
End;

Procedure PmBuildMenu;
Var H0, H1, H2 : LongInt;
Begin
  MenuLen := 0;
  H0 := PmMnOpen;
  MnItem(MIS_TEXT Or MIS_SUBMENU, 0, idFile, '~Fichier');
  H1 := PmMnOpen;
  MnItem(MIS_TEXT, 0, idOpenPrg, '~Ouvrir un programme ou une disquette...');
  MnItem(MIS_TEXT, 0, idInsD1, 'Ins'#130'rer une disquette dans le lecteur ~1...');
  MnItem(MIS_TEXT, 0, idInsD2, 'Ins'#130'rer une disquette dans le lecteur ~2...');
  MnItem(MIS_TEXT, 0, idEjD1, #144'~jecter la disquette du lecteur 1');
  MnItem(MIS_TEXT, 0, idEjD2, #144'je~cter la disquette du lecteur 2');
  MnItem(MIS_TEXT, 0, idInsHd, '~Disque dur ProDOS (connecteur 5)...');
  MnItem(MIS_TEXT, 0, idEjHd, 'Retirer le disque d~ur');
  MnItem(MIS_SEPARATOR, 0, 0, '');
  MnItem(MIS_TEXT, 0, idLoadRom, 'Charger une autre ~ROM...');
  MnItem(MIS_TEXT, 0, idCtrlReset, '~R'#130'initialiser (Ctrl+Reset)' + Chr(9) + 'F12');
  MnItem(MIS_TEXT, 0, idPaste, 'Co~ller le presse-papiers (frappe)');
  MnItem(MIS_SEPARATOR, 0, 0, '');
  MnItem(MIS_TEXT, 0, idExit, '~Quitter' + Chr(9) + 'Alt+F4');
  PmMnClose(H1, 13);
  MnItem(MIS_TEXT Or MIS_SUBMENU, 0, idMach, '~Machine');
  H1 := PmMnOpen;
  MnItem(MIS_TEXT, 0, idPause, '~Pause');
  MnItem(MIS_TEXT, 0, idReset, '~R'#130'initialisation (Ctrl+Reset)');
  MnItem(MIS_TEXT, 0, idPower, '~Mise sous tension (d'#130'marrage '#133' froid)');
  MnItem(MIS_SEPARATOR, 0, 0, '');
  MnItem(MIS_TEXT Or MIS_SUBMENU, 0, idSpdM, '~Vitesse');
  H2 := PmMnOpen;
  MnItem(MIS_TEXT, 0, idSpd0, '~Normale (1 MHz)');
  MnItem(MIS_TEXT, 0, idSpd0 + 1, '~Double (2 MHz)');
  MnItem(MIS_TEXT, 0, idSpd0 + 2, '~Maximale');
  PmMnClose(H2, 3);
  PmMnClose(H1, 5);
  MnItem(MIS_TEXT Or MIS_SUBMENU, 0, idOpt, '~Options');
  H1 := PmMnOpen;
  MnItem(MIS_TEXT, 0, idCol0, '~Couleur');
  MnItem(MIS_TEXT, 0, idCol0 + 1, 'Monochrome ~vert');
  MnItem(MIS_TEXT, 0, idCol0 + 2, 'Monochrome ~blanc');
  MnItem(MIS_SEPARATOR, 0, 0, '');
  MnItem(MIS_TEXT, 0, idSound, '~Son');
  MnItem(MIS_TEXT, 0, idPad, '~Manette (ou souris)');
  PmMnClose(H1, 6);
  MnItem(MIS_TEXT Or MIS_SUBMENU, 0, idHelpM, 'A~ide');
  H1 := PmMnOpen;
  MnItem(MIS_TEXT, 0, idKeys, '~Touches');
  MnItem(MIS_TEXT, 0, idUsage, '~Utilisation');
  MnItem(MIS_SEPARATOR, 0, 0, '');
  MnItem(MIS_TEXT, 0, idAbout, '~A propos de l'''#130'mulateur Apple II...');
  PmMnClose(H1, 4);
  PmMnClose(H0, 4);
  MenuHw := WinCreateMenu(Frame, LongInt(@MenuT));
End;

Procedure MenuAttr(Id, Attr : LongInt; On : Boolean);
Var V : LongInt;
Begin
  If On Then V := Attr Else V := 0;
  Dummy := WinSendMsg(MenuHw, MM_SETITEMATTR, Id Or $10000, Attr Or (V Shl 16));
End;

Procedure InitMenu;
Var K : LongInt;
Begin
  For K := 0 To 2 Do MenuAttr(idSpd0 + K, MIA_CHECKED, K = SpeedSel);
  For K := 0 To 2 Do MenuAttr(idCol0 + K, MIA_CHECKED, K = MonoMode);
  MenuAttr(idPause, MIA_CHECKED, Paused);
  MenuAttr(idPad, MIA_CHECKED, PadOn);
  MenuAttr(idSound, MIA_CHECKED, SndOn);
  MenuAttr(idSound, MIA_DISABLED, FnStream = 0);
  MenuAttr(idEjD1, MIA_DISABLED, Not DkPresent[0]);
  MenuAttr(idEjD2, MIA_DISABLED, Not DkPresent[1]);
End;

{ ------------------------------------------- boites de dialogue }

Function DlgOpen(Title : String; W, H : LongInt) : Boolean;
Var Fl, X, Y : LongInt; Rc : Array[0..3] Of LongInt;
Begin
  Fl := FCF_TITLEBAR Or FCF_SYSMENU Or FCF_DLGBORDER;
  DlgCl := 0; DlgW := W; DlgH := H;
  DlgFr := WinCreateStdWindow(HWND_DESKTOP, 0, LongInt(@Fl), PZ('APPLE2DLG'), PZ2(Title), 0, 0, 0, LongInt(@DlgCl));
  DlgOpen := DlgFr <> 0;
  If DlgFr = 0 Then Exit;
  Rc[0] := 0; Rc[1] := 0; Rc[2] := W; Rc[3] := H;
  Dummy := WinCalcFrameRect(DlgFr, LongInt(@Rc), 0);
  W := Rc[2] - Rc[0]; H := Rc[3] - Rc[1];
  X := MaxL(0, (DeskCx - W) Div 2);
  Y := MaxL(0, (DeskCy - H) Div 2);
  Dummy := WinSetWindowPos(DlgFr, HWND_TOP, X, Y, W, H, SWP_SIZE Or SWP_MOVE Or SWP_ZORDER Or SWP_SHOW Or SWP_ACTIVATE);
End;

Function DlgRun(Focus : LongInt) : LongInt;
Begin
  Inc(InDlg);
  Dummy := WinEnableWindow(Frame, 0);
  Dummy := WinSetActiveWindow(HWND_DESKTOP, DlgFr);
  If Focus <> 0 Then Dummy := WinSetFocus(HWND_DESKTOP, Focus);
  DlgEnd := 0;
  While DlgEnd = 0 Do
    If WinGetMsg(Hab, LongInt(@Qmsg), 0, 0, 0) = 0 Then DlgEnd := ID_CANCEL
    Else Dummy := WinDispatchMsg(Hab, LongInt(@Qmsg));
  DlgRun := DlgEnd;
End;

Procedure DlgClose;
Begin
  Dummy := WinEnableWindow(Frame, 1);
  Dummy := WinSetActiveWindow(HWND_DESKTOP, Frame);
  Dummy := WinSetFocus(HWND_DESKTOP, Client);
  Dummy := WinDestroyWindow(DlgFr);
  DlgFr := 0;
  Dec(InDlg);
End;

Function DCtl(Cls, Txt : LongInt; Style, X, Y, W, H, Id : LongInt) : LongInt;
Begin
  DCtl := WinCreateWindow(DlgCl, Cls, Txt, Style Or WS_VISIBLE, X, Y, W, H, DlgCl, HWND_TOP, Id, 0, 0);
End;

Function DLabel(S : String; X, Y, W, H, Id : LongInt) : LongInt;
Var C, Gc : LongInt;
Begin
  C := DCtl(WC_STATIC, PZ(S), SS_TEXT Or DT_VCENTER, X, Y, W, H, Id);
  Gc := CLR_PALEGRAY;
  Dummy := WinSetPresParam(C, 4, 4, LongInt(@Gc));
  DLabel := C;
End;

Function CtlText(H : LongInt) : String;
Var N : LongInt; B : Array[0..259] Of Byte; S : String;
Begin
  N := WinQueryWindowText(H, 250, LongInt(@B));
  S := '';
  While (Length(S) < N) And (B[Length(S)] <> 0) Do S := S + Chr(B[Length(S)]);
  CtlText := S;
End;

Function FdMatch1(N, M : String) : Boolean;
Var I, J, SI, SJ : LongInt;
Begin
  I := 1; J := 1; SI := 0; SJ := 0;
  While I <= Length(N) Do
  Begin
    If (J <= Length(M)) And ((M[J] = '?') Or (M[J] = N[I])) Then Begin Inc(I); Inc(J); End
    Else If (J <= Length(M)) And (M[J] = '*') Then Begin SJ := J; SI := I; Inc(J); End
    Else If SJ > 0 Then Begin J := SJ + 1; Inc(SI); I := SI; End
    Else Begin FdMatch1 := False; Exit; End;
  End;
  While (J <= Length(M)) And (M[J] = '*') Do Inc(J);
  FdMatch1 := J > Length(M);
End;

Function FdMatch(N, M : String) : Boolean;
Var K : LongInt; P : String;
Begin
  FdMatch := False;
  N := UpStr(N); M := UpStr(M) + ';';
  P := '';
  For K := 1 To Length(M) Do
    If M[K] = ';' Then
    Begin
      If (P <> '') And FdMatch1(N, P) Then
      Begin
        FdMatch := True;
        Exit;
      End;
      P := '';
    End
    Else P := P + M[K];
End;

Procedure FdAdd(S : String);
Begin
  If FdN > 299 Then Exit;
  FdItem[FdN] := S; Inc(FdN);
  Dummy := WinSendMsg(DlgLb, LM_INSERTITEM, -1, PZ(S));
End;

Procedure FdFill;
Var H, N, Rc, Off, A, K, Pass : LongInt; S : String;
Begin
  Dummy := WinSendMsg(DlgLb, LM_DELETEALL, 0, 0);
  FdN := 0;
  If Length(FdDir) > 3 Then FdAdd('[..]');
  For Pass := 1 To 2 Do
  Begin
    H := -1; N := 1;
    Rc := DosFindFirst(PZ(FdDir + '*.*'), LongInt(@H), $37, LongInt(@FindBuf), SizeOf(FindBuf), LongInt(@N), 1);
    While (Rc = 0) And (N > 0) Do
    Begin
      Off := 0;
      While N > 0 Do
      Begin
        A := PeekB(LongInt(@FindBuf) + Off + 24);
        S := '';
        For K := 0 To PeekB(LongInt(@FindBuf) + Off + 28) - 1 Do S := S + Chr(PeekB(LongInt(@FindBuf) + Off + 29 + K));
        If (S <> '.') And (S <> '..') And (Length(S) <= 38) Then
        Begin
          If Pass = 1 Then
          Begin
            If (A And $10) <> 0 Then FdAdd('[' + S + ']');
          End
          Else If ((A And $10) = 0) And FdMatch(S, FdMask) Then FdAdd(S);
        End;
        Dec(N);
        K := PeekB(LongInt(@FindBuf) + Off) Or (PeekB(LongInt(@FindBuf) + Off + 1) Shl 8);
        If K = 0 Then N := 0 Else Off := Off + K;
      End;
      N := 1;
      Rc := DosFindNext(H, LongInt(@FindBuf), SizeOf(FindBuf), LongInt(@N));
    End;
    If H <> -1 Then Dummy := DosFindClose(H);
  End;
  Dummy := WinSetWindowText(DlgDl, PZ(FdDir + FdMask));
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

Function FdChoose(S : String) : Boolean;
Begin
  FdChoose := False;
  S := Trim(S);
  If S = '' Then Exit;
  If (S[1] = '[') And (S[Length(S)] = ']') Then
  Begin
    FdEnter(Copy(S, 2, Length(S) - 2));
    Exit;
  End;
  If (Pos('*', S) > 0) Or (Pos('?', S) > 0) Then
  Begin
    FdMask := S; FdFill;
    Exit;
  End;
  If (Length(S) = 2) And (S[2] = ':') Then S := S + '\';
  If (Pos(':', S) = 0) And (S[1] <> '\') Then S := FdDir + S
  Else If S[1] = '\' Then S := Copy(FdDir, 1, 2) + S;
  If S[Length(S)] = '\' Then
  Begin
    FdDir := S; FdFill;
    Exit;
  End;
  If PmDirExists(S) Then
  Begin
    FdDir := S + '\'; FdFill;
    Exit;
  End;
  FdRes := S;
  FdChoose := True;
End;

Function FileDialog(Title, Mask, Btn : String; Var Name : String) : Boolean;
Var W, H : LongInt; S : String;
Begin
  FileDialog := False;
  W := 440; H := 330;
  If Not DlgOpen(Title, W, H) Then Exit;
  Dummy := DLabel('Nom du fichier :', 10, H - 28, W - 20, 20, 10);
  DlgEf := DCtl(WC_ENTRYFIELD, 0, WS_TABSTOP Or ES_AUTOSCROLL Or ES_MARGIN, 10, H - 52, W - 20, 20, ID_EF);
  Dummy := WinSendMsg(DlgEf, EM_SETTEXTLIMIT, 250, 0);
  Dummy := DLabel('R'#130'pertoire :', 10, H - 78, 100, 20, 11);
  DlgDl := DLabel('', 110, H - 78, W - 120, 20, 12);
  DlgLb := DCtl(WC_LISTBOX, 0, WS_TABSTOP, 10, 44, W - 20, H - 44 - 86, ID_LIST);
  Dummy := DCtl(WC_BUTTON, PZ(Btn), WS_TABSTOP Or BS_PUSHBUTTON Or BS_DEFAULT, W - 208, 8, 96, 26, ID_OK);
  Dummy := DCtl(WC_BUTTON, PZ('Annuler'), WS_TABSTOP Or BS_PUSHBUTTON, W - 104, 8, 96, 26, ID_CANCEL);
  FdMask := Mask;
  FdDir := FeDir(Name);
  If FdDir = '' Then FdDir := 'C:\APPLE2\';
  S := FeBase(Name);
  FdFill;
  Dummy := WinSetWindowText(DlgEf, PZ(S));
  Dummy := WinSendMsg(DlgEf, EM_SETSEL, Length(S) Shl 16, 0);
  FdRes := '';
  If DlgRun(DlgEf) = ID_OK Then
  Begin
    Name := FdRes;
    FileDialog := True;
  End;
  DlgClose;
End;

Procedure FileControl(Mp1 : LongInt);
Var I : LongInt;
Begin
  If Lo16(Mp1) <> ID_LIST Then Exit;
  I := WinSendMsg(DlgLb, LM_QUERYSELECTION, -1, 0);
  If (I < 0) Or (I >= FdN) Then Exit;
  If Hi16(Mp1) = LN_ENTER Then
  Begin
    If FdChoose(FdItem[I]) Then DlgEnd := ID_OK;
  End
  Else If Hi16(Mp1) = LN_SELECT Then
    If FdItem[I][1] <> '[' Then Dummy := WinSetWindowText(DlgEf, PZ(FdItem[I]));
End;

Function DlgProc(H, Msg, Mp1, Mp2 : LongInt) : LongInt;
Var Fl, Vk, Hps : LongInt; Rc : Array[0..3] Of LongInt;
Begin
  DlgProc := 0;
  Case Msg Of
    WM_PAINT :
      Begin
        Hps := WinBeginPaint(H, 0, 0);
        Dummy := WinQueryWindowRect(H, LongInt(@Rc));
        Dummy := WinFillRect(Hps, LongInt(@Rc), CLR_PALEGRAY);
        Dummy := WinEndPaint(Hps);
      End;
    WM_CONTROL : FileControl(Mp1);
    WM_COMMAND :
      If Lo16(Mp1) = ID_OK Then
      Begin
        If FdChoose(CtlText(DlgEf)) Then DlgEnd := ID_OK;
      End
      Else If Lo16(Mp1) = ID_CANCEL Then DlgEnd := ID_CANCEL;
    WM_CHAR :
      Begin
        Fl := Lo16(Mp1); Vk := Hi16(Mp2);
        DlgProc := 1;
        If ((Fl And KC_KEYUP) = 0) And ((Fl And KC_VIRTUALKEY) <> 0) And ((Vk = VK_ENTER) Or (Vk = VK_NEWLINE)) Then
          Dummy := WinPostMsg(H, WM_COMMAND, ID_OK, 0)
        Else If ((Fl And KC_KEYUP) = 0) And ((Fl And KC_VIRTUALKEY) <> 0) And (Vk = VK_ESC) Then DlgEnd := ID_CANCEL
        Else DlgProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
      End;
    WM_CLOSE : DlgEnd := ID_CANCEL;
  Else
    DlgProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
  End;
End;

{ ------------------------------------------- commandes }

Procedure ChooseProgram;
Var N : String;
Begin
  N := LastDir;
  If Not FileDialog('Ouvrir un programme ou une disquette', '*.BAS;*.BIN;*.TXT;*.DSK;*.DO;*.PO;*.NIB;*.WOZ;*.2MG;*.HDV',
                    'Ouvrir', N) Then Exit;
  If Not PmFileExists(N) Then
  Begin
    Dummy := MsgBox('Fichier introuvable :|' + N, MB_OK Or MB_ERROR);
    Exit;
  End;
  LastDir := FeDir(N);
  If Not Request(RqProg, 0, N) Then
    Dummy := MsgBox('Impossible d''ouvrir :|' + N + '|(image de disquette .DSK .DO .PO .NIB .WOZ .2MG, ' +
                    'disque dur .HDV, binaire de DOS 3.3 ou programme BASIC en texte)', MB_OK Or MB_ERROR);
End;

Procedure ChooseDisk(D : LongInt);
Var N : String;
Begin
  N := LastDir;
  If Not FileDialog('Ins'#130'rer une disquette dans le lecteur ' + IStr(D + 1), '*.DSK;*.DO;*.PO;*.NIB;*.WOZ;*.2MG',
                    'Ins'#130'rer', N) Then Exit;
  If Not PmFileExists(N) Then
  Begin
    Dummy := MsgBox('Fichier introuvable :|' + N, MB_OK Or MB_ERROR);
    Exit;
  End;
  LastDir := FeDir(N);
  If Not Request(RqDisk, D, N) Then
    Dummy := MsgBox('Image de disquette illisible :|' + N + '|(.DSK, .DO, .PO de 143 360 octets, .NIB de ' +
                    '232 960 octets, .WOZ, .2MG)', MB_OK Or MB_ERROR);
End;

Procedure ChooseHd;
Var N : String;
Begin
  N := LastDir;
  If Not FileDialog('Disque dur ProDOS (connecteur 5)', '*.HDV;*.PO;*.2MG', 'Monter', N) Then Exit;
  If Not PmFileExists(N) Then
  Begin
    Dummy := MsgBox('Fichier introuvable :|' + N, MB_OK Or MB_ERROR);
    Exit;
  End;
  LastDir := FeDir(N);
  If Not Request(RqHd, 0, N) Then
    Dummy := MsgBox('Image de disque dur illisible :|' + N + '|(blocs de 512 octets dans l''ordre de ProDOS : ' +
                    '.HDV, .PO, ou .2MG au format ProDOS)', MB_OK Or MB_ERROR);
End;

Procedure ChooseRom;
Var N : String;
Begin
  N := RomPath;
  If N = '' Then N := 'C:\APPLE2\OS2ZERO.ROM';
  If Not FileDialog('Charger une ROM ($D000-$FFFF)', '*.ROM;*.BIN', 'Charger', N) Then Exit;
  If Not Request(RqRom, 0, N) Then
  Begin
    Dummy := MsgBox('ROM illisible (12, 16 ou 20 Ko attendus) :|' + N, MB_OK Or MB_ERROR);
    Exit;
  End;
  RomPath := N;
End;

Procedure PasteClip;
Var A, N : LongInt; P : PBytes;
Begin
  If WinOpenClipbrd(Hab) = 0 Then Exit;
  A := WinQueryClipbrdData(Hab, 1);
  If (A <> 0) And (PasteBuf <> Nil) And (PasteLen = 0) Then
  Begin
    P := PBytes(A);
    N := 0;
    While (N < 65000) And (P^[N] <> 0) Do Inc(N);
    Move(P^[0], PasteBuf^[0], N);
    PasteLen := N;
  End;
  Dummy := WinCloseClipbrd(Hab);
End;

Procedure HelpKeys;
Begin
  LClr;
  LAdd('Le clavier de l''Apple II+ n''a que des majuscules : les lettres tap'#130'es sont ');
  LAdd('envoy'#130'es en majuscules.||');
  LAdd('Retour : RETURN|Fl'#136'che gauche ou Retour arri'#138're : '#165' (Ctrl+H)|');
  LAdd('Fl'#136'che droite : '#175' (Ctrl+U)|Echap : ESC (moniteur, BASIC)|');
  LAdd('Ctrl+C : arr'#136't du programme BASIC (BREAK)|Ctrl+lettre : caract'#138're de contr'#147'le|');
  LAdd('F12 : Ctrl+Reset (retour '#133' l''invite, programme conserv'#130')||');
  LAdd('Manette (GAMEPAD.DLL) : axes = PDL(0) et PDL(1), boutons A et B = boutons 0 et 1. ');
  LAdd('Sans manette, la souris dans la fen'#136'tre tient lieu de manettes de jeu.||');
  LAdd('Alt+F4 ferme l'''#130'mulateur.');
  Dummy := LMsgBox('Touches', MB_OK Or MB_INFORMATION);
End;

Procedure HelpUsage;
Begin
  LClr;
  LAdd('Au d'#130'marrage, la ROM maison affiche OS2-ZERO ][ puis l''invite ] du BASIC ');
  LAdd('(compatible Applesoft : PRINT, INPUT, GOTO, GOSUB, FOR, DIM, GR, HGR, HPLOT...).||');
  LAdd('CALL -151 ouvre le moniteur (invite *) : 300.30F, 300:A9 C1, 300G, 300L. ');
  LAdd('Ctrl+C puis Retour revient au BASIC.||');
  LAdd('SAVE NOM et LOAD NOM enregistrent et relisent un programme dans C:\APPLE2 ');
  LAdd('(NOM.BAS, en texte).||');
  LAdd('Fichier -> Ouvrir : .BAS (tap'#130' puis RUN), .BIN (en-t'#136'te de 4 octets, ');
  LAdd('comme OS2PC -CAPPLEIIBIN : charg'#130' puis lanc'#130'), .DSK/.DO/.PO/.NIB/.WOZ/.2MG ');
  LAdd('(lecteur 1, red'#130'marrage sur la disquette), .HDV (disque dur ProDOS du connecteur 5).||');
  LAdd('DOS 3.3 et ProDOS (BASIC.SYSTEM) d'#130'marrent avec la ROM maison : CATALOG, ');
  LAdd('SAVE, LOAD, RUN, BLOAD, BRUN, INIT ; CAT, PREFIX, CREATE, - ... Une ROM ');
  LAdd('d''origine de l''Apple II+ (12 Ko), si vous en avez une, se place dans ');
  LAdd('C:\APPLE2\APPLE2.ROM : elle est alors prise au d'#130'marrage.||');
  LAdd('APPLE2 /FS : plein '#130'cran (Ctrl+Echap revient au bureau d''OS2-Zero).');
  Dummy := LMsgBox('Utilisation', MB_OK Or MB_INFORMATION);
End;

Procedure AboutBox;
Begin
  LClr;
  LAdd('Apple II pour OS2-Zero||');
  LAdd('Apple II+ : 6502 (mode d'#130'cimal, cycles), 48 Ko et carte langage de 16 Ko, ');
  LAdd('texte 40 x 24, basse et haute r'#130'solution, haut-parleur, manettes, ');
  LAdd('Disk II (connecteur 6, deux lecteurs : .DSK .DO .PO .NIB .WOZ .2MG), ');
  LAdd('disque dur ProDOS (connecteur 5 : .HDV .PO .2MG).||');
  LAdd('ROM maison (moniteur et BASIC compatible Applesoft, avec les points ');
  LAdd('d''entr'#130'e utilis'#130's par DOS 3.3 et ProDOS) ');
  LAdd(''#130'crite en Pascal (APPS/APPLEROM.PAS) et compil'#130'e par OS2PC -CAPPLEIIROM : ');
  LAdd('aucune ROM d''origine n''est livr'#130'e (C:\APPLE2\APPLE2.ROM, fournie par ');
  LAdd('l''utilisateur, est prise si elle existe).||');
  LAdd('ROM : ');
  LAdd(RomName);
  LAdd('|Son : ');
  If FnStream <> 0 Then LAdd('MDM.DLL') Else LAdd('aucun (MDM.DLL absente)');
  LAdd(' ; manette : ');
  If PadOk Then LAdd('GAMEPAD.DLL') Else LAdd('souris');
  LAdd('|Gladir.com - OS2-Zero');
  Dummy := LMsgBox('A propos', MB_OK Or MB_INFORMATION);
End;

Procedure PmCommand(Id : LongInt);
Begin
  Case Id Of
    idOpenPrg : ChooseProgram;
    idInsD1 : ChooseDisk(0);
    idInsD2 : ChooseDisk(1);
    idEjD1 : Dummy := Request(RqEject, 0, '');
    idEjD2 : Dummy := Request(RqEject, 1, '');
    idInsHd : ChooseHd;
    idEjHd : Dummy := Request(RqHdEject, 0, '');
    idLoadRom : ChooseRom;
    idCtrlReset, idReset : Dummy := Request(RqReset, 0, '');
    idPower : Dummy := Request(RqPower, 0, '');
    idPaste : PasteClip;
    idExit : Dummy := WinPostMsg(Client, WM_CLOSE, 0, 0);
    idPause : Paused := Not Paused;
    idSound : SndOn := Not SndOn;
    idPad : PadOn := Not PadOn;
    idKeys : HelpKeys;
    idUsage : HelpUsage;
    idAbout : AboutBox;
  Else
    If (Id >= idSpd0) And (Id <= idSpd0 + 2) Then
    Begin
      SpeedSel := Id - idSpd0;
      PaceReset := True;
    End
    Else If (Id >= idCol0) And (Id <= idCol0 + 2) Then
    Begin
      MonoMode := Id - idCol0;
      ColorsInit;
      ScrDirty := True;
    End;
  End;
  SaveSettings;
End;

{ ------------------------------------------- affichage }

Procedure BmiSet;
Var I, A, C : LongInt;
Begin
  PokeL(LongInt(@Bmi), 16);
  PokeL(LongInt(@Bmi) + 4, PmW);
  PokeL(LongInt(@Bmi) + 8, PmH);
  PokeW(LongInt(@Bmi) + 12, 1);
  PokeW(LongInt(@Bmi) + 14, 8);
  For I := 0 To 255 Do
  Begin
    If I < 32 Then C := OutRgb[I] Else C := 0;
    A := LongInt(@Bmi) + 16 + I * 4;
    PokeB(A, C And 255); PokeB(A + 1, (C Shr 8) And 255); PokeB(A + 2, (C Shr 16) And 255); PokeB(A + 3, 0);
  End;
End;

Procedure Blit(Hps : LongInt);
Var P : Array[0..7] Of LongInt;
Begin
  If Screen = Nil Then Exit;
  P[0] := 0; P[1] := 0; P[2] := PmW; P[3] := PmH;
  P[4] := 0; P[5] := 0; P[6] := PmW; P[7] := PmH;
  Dummy := GpiDrawBits(Hps, LongInt(Screen), LongInt(@Bmi), 4, LongInt(@P), $CC, 0);
End;

Procedure SetTitle;
Var S : String;
Begin
  S := 'Apple II';
  If Paused Then S := S + ' (pause)'
  Else If CpuJam Then S := S + ' (arr'#136't'#130' : F12 = Ctrl+Reset)'
  Else If SpeedSel <> 0 Then S := S + ' - ' + IStr(FpsVal) + ' trames/s';
  If S <> TitleS Then
  Begin
    TitleS := S;
    Dummy := WinSetWindowText(Frame, PZ(S));
  End;
End;

Procedure Tick;
Var Hps, Now : LongInt;
Begin
  If DrawPend Then
  Begin
    Hps := WinGetPS(Client);
    If PalOut Then
    Begin
      PalOut := False;
      BmiSet;
    End;
    Blit(Hps);
    Dummy := WinReleasePS(Hps);
    DrawPend := False;
  End;
  Now := NowMs;
  If Now - FpsT >= 1000 Then
  Begin
    FpsVal := ((EmuFrames - FpsN) * 1000 + (Now - FpsT) Div 2) Div (Now - FpsT);
    FpsN := EmuFrames; FpsT := Now;
    SetTitle;
  End;
End;

Procedure Paint(H : LongInt);
Var Hps : LongInt;
Begin
  Hps := WinBeginPaint(H, 0, 0);
  BmiSet;
  Blit(Hps);
  Dummy := WinEndPaint(Hps);
End;

Procedure PmShutdown;
Var Swp : Array[0..8] Of LongInt;
Begin
  Dummy := WinStopTimer(Hab, Client, TimerId);
  EmuStop;
  SndStop;
  PadClose;
  FillChar(Swp, SizeOf(Swp), 0);
  If WinQueryWindowPos(Frame, LongInt(@Swp)) <> 0 Then
    PrfPut('POS', IStr(Swp[4]) + ' ' + IStr(Swp[3]));
  SaveSettings;
End;

Function ClientProc(H, Msg, Mp1, Mp2 : LongInt) : LongInt;
Var Fl, Sc, Ch : LongInt;
Begin
  ClientProc := 0;
  Case Msg Of
    WM_PAINT : Paint(H);
    WM_ERASEBACKGROUND : ClientProc := 1;
    WM_TIMER : If Lo16(Mp1) = TimerId Then Tick;
    WM_BUTTON1DOWN, WM_BUTTON1DBLCLK, WM_BUTTON2DOWN, WM_BUTTON2DBLCLK :
      Begin
        MenuOn := False;
        Dummy := WinSetFocus(HWND_DESKTOP, H);
        If (Msg = WM_BUTTON1DOWN) Or (Msg = WM_BUTTON1DBLCLK) Then MouseBtn := MouseBtn Or 1
        Else MouseBtn := MouseBtn Or 2;
        ClientProc := 1;
      End;
    WM_BUTTON1UP : Begin MouseBtn := MouseBtn And Not 1; ClientProc := 1; End;
    WM_BUTTON2UP : Begin MouseBtn := MouseBtn And Not 2; ClientProc := 1; End;
    WM_MOUSEMOVE :
      Begin
        MouseX := MaxL(0, MinL(PmW - 1, Sx16(Mp1 And $FFFF)));
        MouseY := PmH - 1 - MaxL(0, MinL(PmH - 1, Sx16(Mp1 Shr 16)));
        ClientProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
      End;
    WM_CHAR :
      Begin
        Fl := Lo16(Mp1);
        If (Fl And KC_KEYUP) <> 0 Then
        Begin
          ClientProc := 1;
          Exit;
        End;
        If (Fl And KC_ALT) <> 0 Then
        Begin
          ClientProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
          Exit;
        End;
        Sc := (Mp1 Shr 24) And 255; Ch := Lo16(Mp2) And 255;
        If (Fl And KC_CHAR) = 0 Then Ch := 0;
        HostKey(Sc, Ch, False, (Fl And KC_CTRL) <> 0);
        ClientProc := 1;
      End;
    WM_INITMENU :
      Begin
        MenuOn := True;
        InitMenu;
      End;
    WM_MENUEND : MenuOn := False;
    WM_COMMAND : PmCommand(Lo16(Mp1));
    WM_CLOSE :
      Begin
        PmShutdown;
        Dummy := WinPostMsg(H, WM_QUIT, 0, 0);
      End;
  Else
    ClientProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
  End;
End;

Procedure PmMain;
Var Fl, X, Y, W, H, P : LongInt; Rc : Array[0..3] Of LongInt; S : String;
Begin
  Hab := WinInitialize(0);
  Hmq := WinCreateMsgQueue(Hab, 0);
  Frame := 0; Client := 0; DlgFr := 0; MenuHw := 0;
  MenuOn := False; InDlg := 0;
  TitleS := '';
  Dummy := WinRegisterClass(Hab, PZ('APPLE2'), LongInt(@ClientProc), 0, 0);
  Dummy := WinRegisterClass(Hab, PZ('APPLE2DLG'), LongInt(@DlgProc), 0, 0);
  Fl := FCF_TITLEBAR Or FCF_SYSMENU Or FCF_MINBUTTON Or FCF_BORDER Or FCF_TASKLIST;
  Frame := WinCreateStdWindow(HWND_DESKTOP, 0, LongInt(@Fl), PZ('APPLE2'), PZ2('Apple II'), 0, 0, 0, LongInt(@Client));
  PmBuildMenu;
  DeskCx := WinQuerySysValue(HWND_DESKTOP, SV_CXSCREEN); DeskCy := WinQuerySysValue(HWND_DESKTOP, SV_CYSCREEN);
  Rc[0] := 0; Rc[1] := 0; Rc[2] := PmW; Rc[3] := PmH;
  Dummy := WinCalcFrameRect(Frame, LongInt(@Rc), 0);
  W := Rc[2] - Rc[0]; H := Rc[3] - Rc[1];
  X := MaxL(0, (DeskCx - W) Div 2); Y := MaxL(0, (DeskCy - H) Div 2);
  S := PrfGet('POS') + ' ';
  P := Pos(' ', S);
  If P > 1 Then
  Begin
    X := SVal(Copy(S, 1, P - 1), X);
    Delete(S, 1, P);
    P := Pos(' ', S);
    If P > 1 Then Y := SVal(Copy(S, 1, P - 1), Y);
    If (X < 0) Or (X + W > DeskCx) Then X := MaxL(0, (DeskCx - W) Div 2);
    If (Y < 0) Or (Y + H > DeskCy) Then Y := MaxL(0, (DeskCy - H) Div 2);
  End;
  Dummy := WinSetWindowPos(Frame, HWND_TOP, X, Y, W, H, SWP_SIZE Or SWP_MOVE Or SWP_ZORDER Or SWP_SHOW Or SWP_ACTIVATE);
  Dummy := WinSetActiveWindow(HWND_DESKTOP, Frame);
  Dummy := WinSetFocus(HWND_DESKTOP, Client);
  FpsT := NowMs; FpsN := 0;
  EmuStart;
  If EmuTid = 0 Then Dummy := MsgBox('Impossible de cr'#130'er le fil de l'''#130'mulation.', MB_OK Or MB_ERROR);
  Dummy := WinStartTimer(Hab, Client, TimerId, 30);
  While WinGetMsg(Hab, LongInt(@Qmsg), 0, 0, 0) <> 0 Do Dummy := WinDispatchMsg(Hab, LongInt(@Qmsg));
  Dummy := WinDestroyWindow(Frame);
End;

{ ==================================================================== }
{ Plein ecran : APPLE2 /FS dans sa propre session                       }
{ ==================================================================== }
{ VESA 640 x 480 en 256 couleurs a memoire lineaire (KrnVideo 2 et 3),
  sinon VGA 12h (16 couleurs en quatre plans, compares a une copie).
  L'image (560 x 384) est centree. Clavier par KrnKbdRead (mode 3).
  Ctrl+Echap (noyau) revient au bureau d'OS2-Zero ; Ctrl+Fin quitte. }

Type
  TFsShad = Array[0..3, 0..9599] Of LongInt;

Var
  FsLfb, FsPitch, FsVbe, FsVbeLfb, FsMask : LongInt;
  FsShadOk, FsEnd : Boolean;
  FsTab : Array[0..255] Of LongInt;
  FsShad : ^TFsShad;
  FsPl : Array[0..3, 0..19] Of LongInt;
  FsLine : Array[0..639] Of Byte;

Procedure OutB(P, V : LongInt);
Begin
  asm
    mov edx,P
    mov eax,V
    out dx,al
  end;
End;

Procedure FsFindVbe;
Var I, N : LongInt; E : Array[0..12] Of LongInt;
Begin
  FsVbe := 0; FsVbeLfb := 0; FsPitch := 0;
  If FsNoVbe Then Exit;
  If KVideo(0, 0, 0) = 0 Then Exit;
  N := KVideo(1, 0, 0);
  For I := 0 To N - 1 Do
    If (FsVbe = 0) And (KVideo(2, I, LongInt(@E)) <> 0) Then
      If (E[1] = 640) And (E[2] = 480) And (E[3] = 8) And (E[5] <> 0) And (E[4] >= 640) Then
      Begin
        FsVbe := E[0]; FsPitch := E[4]; FsVbeLfb := E[5];
      End;
End;

{ index de couleur (0 a 31) -> 4 bits des plans (en VGA, les couleurs du
  monochrome 16 a 31 prennent les entrees 0 a 15 du DAC) }
Procedure FsInitTab;
Var C, V : LongInt;
Begin
  For C := 0 To 255 Do
  Begin
    V := C And 15;
    FsTab[C] := 0;
    If (V And 1) <> 0 Then FsTab[C] := FsTab[C] Or $00000001;
    If (V And 2) <> 0 Then FsTab[C] := FsTab[C] Or $00000100;
    If (V And 4) <> 0 Then FsTab[C] := FsTab[C] Or $00010000;
    If (V And 8) <> 0 Then FsTab[C] := FsTab[C] Or $01000000;
  End;
End;

Procedure FsPalette;
Const AttrMap : Array[0..15] Of Byte = (0, 1, 2, 3, 4, 5, $14, 7, $38, $39, $3A, $3B, $3C, $3D, $3E, $3F);
Var I, N, C : LongInt;
Begin
  If FsLfb <> 0 Then N := 32 Else N := 16;
  For I := 0 To N - 1 Do
  Begin
    If FsLfb <> 0 Then
    Begin
      OutB($3C8, I);
      C := OutRgb[I];
    End
    Else
    Begin
      OutB($3C8, AttrMap[I]);
      If MonoMode <> 0 Then C := OutRgb[16 + I] Else C := OutRgb[I];
    End;
    OutB($3C9, ((C Shr 16) And $FF) Shr 2);
    OutB($3C9, ((C Shr 8) And $FF) Shr 2);
    OutB($3C9, (C And $FF) Shr 2);
  End;
End;

Procedure FsSetMode;
Var I : LongInt;
Begin
  FsShadOk := False; FsMask := -1;
  If FsShad = Nil Then FsShad := BigMem(SizeOf(TFsShad));
  If (FsVbe <> 0) And (KVideo(3, FsVbe, 0) = 0) Then
  Begin
    FsLfb := FsVbeLfb;
    For I := 0 To 479 Do FillChar(Pointer(FsLfb + I * FsPitch)^, 640, 0);
  End
  Else
  Begin
    FsLfb := 0;
    Dummy := KVideo(4, $12, 0);
  End;
  FsPalette;
End;

{ l'image entiere vers l'ecran (rangee R de l'image -> ligne 48 + R) }
Procedure FsFlush;
Var R, Y, A, S, X, D, G, K, P, Acc, W : LongInt; Dif : Boolean;
Begin
  If FsLfb <> 0 Then
  Begin
    For R := 0 To PmH - 1 Do
    Begin
      A := FsLfb + (48 + R) * FsPitch + 40;
      S := LongInt(Screen) + (PmH - 1 - R) * PmW;
      Move(Pointer(S)^, Pointer(A)^, PmW);
    End;
    Exit;
  End;
  OutB($3CE, 5); OutB($3CF, 0);
  OutB($3CE, 1); OutB($3CF, 0);
  OutB($3CE, 3); OutB($3CF, 0);
  OutB($3CE, 8); OutB($3CF, $FF);
  FillChar(FsLine, SizeOf(FsLine), 0);
  For R := 0 To PmH - 1 Do
  Begin
    Y := 48 + R;
    Move(Screen^[(PmH - 1 - R) * PmW], FsLine[40], PmW);
    For D := 0 To 19 Do
    Begin
      For P := 0 To 3 Do FsPl[P, D] := 0;
      For G := 0 To 3 Do
      Begin
        Acc := 0;
        X := D * 32 + G * 8;
        For K := 0 To 7 Do Acc := (Acc Shl 1) Or FsTab[FsLine[X + K]];
        For P := 0 To 3 Do
          FsPl[P, D] := FsPl[P, D] Or (((Acc Shr (P * 8)) And $FF) Shl (G * 8));
      End;
    End;
    A := $A0000 + Y * 80;
    W := Y * 20;
    For P := 0 To 3 Do
      For D := 0 To 19 Do
      Begin
        If (FsShad = Nil) Or Not FsShadOk Then Dif := True Else Dif := FsShad^[P, W + D] <> FsPl[P, D];
        If Dif Then
        Begin
          If FsMask <> P Then
          Begin
            OutB($3C4, 2); OutB($3C5, 1 Shl P);
            FsMask := P;
          End;
          PokeL(A + D * 4, FsPl[P, D]);
          If FsShad <> Nil Then FsShad^[P, W + D] := FsPl[P, D];
        End;
      End;
  End;
  FsShadOk := True;
End;

Procedure FsRun;
Var Mine : Boolean; Ep, E, OldMode, Sc : LongInt; Kb : Array[0..3] Of LongInt; Mo : Array[0..3] Of LongInt;
Begin
  Dummy := KSes(8, 1, 0);           { la session est graphique }
  FsInitTab;
  FsFindVbe;
  Mine := False; Ep := -1; OldMode := 0; FsEnd := False;
  MouseX := PmW Div 2; MouseY := PmH Div 2;
  EmuStart;
  While Not EmuGone And Not FsEnd Do
  Begin
    If KSes(9, 0, 0) = 1 Then
    Begin
      E := KSes(2, 0, 0);
      If Not Mine Or (E <> Ep) Then
      Begin
        Mine := True; Ep := E;
        OldMode := KKbdCtl(2, 3);
        FsSetMode;
        DrawPend := False;
        ScrDirty := True;
        If FsLfb <> 0 Then ComOut('APPLE2 /FS : VESA 640 x 480 x 8 (mode ' + IStr(FsVbe) + ')')
        Else ComOut('APPLE2 /FS : VGA 640 x 480 x 16 (plans)');
      End;
      { clavier : touches enfoncees seulement ; Ctrl+Fin quitte }
      While KKbdRead(LongInt(@Kb), 0) = 1 Do
        If ((Kb[1] And $20000) = 0) And ((Kb[1] And $60000) <> $60000) Then
        Begin
          Sc := (Kb[0] Shr 8) And $7F;
          If (Sc = $4F) And ((Kb[1] And 4) <> 0) Then FsEnd := True
          Else HostKey(Sc, Kb[0] And $FF, (Kb[1] And $10000) <> 0, (Kb[1] And 4) <> 0);
        End;
      { souris : manettes }
      While KMouRead(LongInt(@Mo)) = 1 Do
      Begin
        If (Mo[2] And $10000) <> 0 Then
        Begin
          MouseX := MaxL(0, MinL(PmW - 1, (Mo[0] * 640) Div 65536 - 40));
          MouseY := MaxL(0, MinL(PmH - 1, (Mo[1] * 480) Div 65536 - 48));
        End
        Else
        Begin
          MouseX := MaxL(0, MinL(PmW - 1, MouseX + Mo[0] * 2));
          MouseY := MaxL(0, MinL(PmH - 1, MouseY + Mo[1] * 2));
        End;
        MouseBtn := Mo[2] And 3;
      End;
      { image }
      If DrawPend Then
      Begin
        If PalOut Then
        Begin
          PalOut := False;
          FsPalette;
        End;
        FsFlush;
        DrawPend := False;
      End;
      Dummy := DosSleep(10);
    End
    Else
    Begin
      If Mine Then Dummy := KKbdCtl(2, OldMode);
      Mine := False;
      DrawPend := False;
      Dummy := DosSleep(30);
    End;
  End;
  EmuStop;
  If Mine Then Dummy := KKbdCtl(2, OldMode);
  Dummy := KVideo(4, 3, 0);
End;

{ ==================================================================== }
{ Programme principal                                                   }
{ ==================================================================== }

Procedure ShowCmdHelp;
Begin
  WriteLn('APPLE2 - Emulateur Apple II (ROM maison : moniteur et BASIC compatible Applesoft)');
  WriteLn;
  WriteLn('Syntaxe : APPLE2 [/FS [/VGA]] [/ROM:fichier] [fichier]');
  WriteLn('          APPLE2 /TEST [programme.BIN]');
  WriteLn;
  WriteLn('  (rien)        Apple II dans une fen'#136'tre de Presentation Manager.');
  WriteLn('  /FS           Plein '#130'cran, dans sa propre session (VESA 640 x 480 en');
  WriteLn('                256 couleurs) ; Ctrl+Echap revient au bureau, Ctrl+Fin quitte.');
  WriteLn('  /VGA          Avec /FS : VGA 16 couleurs (plans) au lieu de VESA.');
  WriteLn('  /ROM:fichier  ROM de $D000-$FFFF (12 Ko ; 16 ou 20 Ko : la fin) au lieu');
  WriteLn('                de la ROM maison C:\APPLE2\OS2ZERO.ROM (14 Ko, $C800-$FFFF).');
  WriteLn('                Sans /ROM:, C:\APPLE2\APPLE2.ROM (ROM d''origine de');
  WriteLn('                l''Apple II+, fournie par l''utilisateur) est prise si elle existe.');
  WriteLn('  fichier       .DSK, .DO, .PO, .NIB, .WOZ ou .2MG : disquette du lecteur 1');
  WriteLn('                (d'#130'marrage ; DOS 3.3, ProDOS) ; .HDV (ou .PO, .2MG plus');
  WriteLn('                grands) : disque dur ProDOS du connecteur 5 (d'#130'marrage) ;');
  WriteLn('                .BIN : binaire (en-t'#136'te de 4 octets) charg'#130' puis lanc'#130' ;');
  WriteLn('                .BAS : programme BASIC en texte, tap'#130' puis RUN.');
  WriteLn('  /TEST         Essai sans fen'#136'tre (BASIC, binaire, moniteur, Disk II, .NIB,');
  WriteLn('                points d''entr'#130'e d''Applesoft pour DOS 3.3 et ProDOS, disque');
  WriteLn('                dur), sur COM1.');
  WriteLn('  /?            Affiche cette aide.');
  WriteLn;
  WriteLn('SAVE NOM et LOAD NOM (BASIC) utilisent le r'#130'pertoire C:\APPLE2.');
End;

Var
  ArgI : LongInt;
  Arg, UArg, TestBin, RomArg : String;
  OptTest : Boolean;

Begin
  TraceN := 0;
  FsMode := False; FsNoVbe := False; OptTest := False; StartArg := ''; TestBin := ''; RomArg := '';
  ArgI := 1;
  While ArgI <= ParamCount Do
  Begin
    Arg := ParamStr(ArgI);
    UArg := UpStr(Arg);
    If (UArg = '/?') Or (UArg = '-?') Or (UArg = '/H') Or (UArg = '-H') Or (UArg = '/HELP') Or (UArg = '--HELP') Then
    Begin
      ShowCmdHelp;
      Halt(0);
    End
    Else If (UArg = '/FS') Or (UArg = '-FS') Then FsMode := True
    Else If (UArg = '/VGA') Or (UArg = '-VGA') Then FsNoVbe := True
    Else If (UArg = '/TEST') Or (UArg = '-TEST') Then OptTest := True
    Else If (Copy(UArg, 1, 5) = '/ROM:') Or (Copy(UArg, 1, 5) = '-ROM:') Then RomArg := Copy(Arg, 6, 255)
    Else If OptTest And (Copy(UArg, 1, 7) = '/TRACE:') Then TraceN := SVal(Copy(Arg, 8, 9), 0)
    Else If OptTest Then TestBin := Arg
    Else StartArg := Arg;
    Inc(ArgI);
  End;
  MachineInit;
  HostDir := 'C:\APPLE2\';
  Dummy := DosCreateDir(Z('C:\APPLE2'), 0);
  PasteBuf := BigMem(65536 + 16);
  PasteLen := 0;
  If OptTest Then
  Begin
    TestMode := True;
    SpeedSel := 0; MonoMode := 0; SndOn := False; PadOn := False;
    RomPath := RomArg;
  End
  Else LoadSettings;
  If RomArg <> '' Then RomPath := RomArg;
  { ROM d'origine de l'utilisateur, si elle est la (jamais livree) }
  If (RomPath = '') And Not OptTest And FileExists('C:\APPLE2\APPLE2.ROM') Then RomPath := 'C:\APPLE2\APPLE2.ROM';
  If (RomPath = '') Or Not LoadRom(RomPath) Then
  Begin
    RomPath := '';
    If Not LoadRom('C:\APPLE2\OS2ZERO.ROM') Then
    Begin
      ComOut('APPLE2 : ROM introuvable (C:\APPLE2\OS2ZERO.ROM)');
      If Not OptTest And Not FsMode Then
      Begin
        Hab := WinInitialize(0);
        Hmq := WinCreateMsgQueue(Hab, 0);
        Frame := 0;
        Dummy := MsgBox('ROM introuvable : C:\APPLE2\OS2ZERO.ROM||Elle est produite par OS2PC -CAPPLEIIROM ' +
                        'APPS\APPLEROM.PAS (construction d''OS2-Zero).', MB_OK Or MB_ERROR);
      End;
      Halt(1);
    End;
  End;
  ColorsInit;
  If OptTest Then
  Begin
    TestMain(TestBin);
    Halt(0);
  End;
  MachinePower;
  If StartArg <> '' Then
  Begin
    { programme ou disquette de la ligne de commande : apres 1/2 seconde
      (la ROM a fini sa mise sous tension) }
    For ArgI := 1 To 30 Do RunFrame(1);
    If Not OpenFile(StartArg, True) Then ComOut('APPLE2 : fichier illisible ' + StartArg);
  End;
  MdmLoad;
  PadLoad;
  If FsMode Then
  Begin
    FsRun;
    SndStop;
    PadClose;
    SaveSettings;
    Halt(0);
  End;
  PmMain;
End.
{$ELSE}
{ ==================================================================== }
{ Banc d'essai sous Linux (Free Pascal)                                 }
{ ==================================================================== }

Procedure DumpScreen;
Var R : LongInt;
Begin
  WriteLn('+----------------------------------------+');
  For R := 0 To 23 Do WriteLn('|', ScreenLine(R), '':40 - Length(ScreenLine(R)), '|');
  WriteLn('+----------------------------------------+');
End;

Procedure DumpPpm(N : String);
Var F : File; X, Y, C : LongInt; B : Array[0..2] Of Byte; Hd : String;
Begin
  Render;
  Assign(F, N); Rewrite(F, 1);
  Hd := 'P6 ' + IStr(ScrW) + ' ' + IStr(ScrH) + ' 255'#10;
  BlockWrite(F, Hd[1], Length(Hd));
  For Y := 0 To ScrH - 1 Do
    For X := 0 To ScrW - 1 Do
    Begin
      C := OutRgb[Screen^[(ScrH - 1 - Y) * ScrW + X] And 31];
      B[0] := (C Shr 16) And 255; B[1] := (C Shr 8) And 255; B[2] := C And 255;
      BlockWrite(F, B, 3);
    End;
  Close(F);
End;

Var
  Tf : Text;
  L, Cmd : String;
  P, N, K : LongInt;
  Bf : File;
  Q, CallsAll : LongInt;
  Hb : Array[0..255] Of Byte;
  HistPc : Array[0..63] Of LongInt;
  HistN : LongInt;

Begin
  TestMode := True;
  HistN := 0; CallsAll := 0;
  MachineInit;
  HostDir := '';
  If ParamCount < 2 Then
  Begin
    WriteLn('apple2 /RUN rom script');
    Halt(1);
  End;
  If Not LoadRom(ParamStr(2)) Then
  Begin
    WriteLn('ROM illisible : ', ParamStr(2));
    Halt(1);
  End;
  MachinePower;
  Assign(Tf, ParamStr(3)); Reset(Tf);
  While Not Eof(Tf) Do
  Begin
    ReadLn(Tf, L);
    P := Pos(' ', L);
    If P > 0 Then
    Begin
      Cmd := Copy(L, 1, P - 1); L := Copy(L, P + 1, 255);
    End
    Else
    Begin
      Cmd := L; L := '';
    End;
    If Cmd = 'w' Then
    Begin
      N := SVal(L, 1);
      For K := 1 To N Do
        If Not CpuJam Then RunFrame(1);
    End
    Else If Cmd = 'u' Then
    Begin
      { u n texte : jusqu'a ce que l'ecran contienne le texte (n trames au plus) }
      P := Pos(' ', L);
      N := SVal(Copy(L, 1, P - 1), 100);
      L := Copy(L, P + 1, 255);
      K := 0;
      While (K < N) And Not ScreenHas(L) And Not CpuJam Do
      Begin
        RunFrame(1);
        Inc(K);
      End;
      If ScreenHas(L) Then WriteLn('OK : "', L, '" apres ', K, ' trames')
      Else WriteLn('ECHEC : "', L, '" absent apres ', K, ' trames');
    End
    Else If Cmd = 't' Then TypeText(L + #13)
    Else If Cmd = 'k' Then TypeText(L)
    Else If Cmd = 'c' Then KeyPush(SVal(L, 10))
    Else If Cmd = 'b' Then
    Begin
      If Not LoadBin(L, True) Then WriteLn('BIN illisible : ', L);
    End
    Else If Cmd = 'd' Then
    Begin
      If Not DkInsert(0, L) Then WriteLn('DSK illisible : ', L);
    End
    Else If Cmd = 'reset' Then MachineReset
    Else If Cmd = 'power' Then MachinePower
    Else If Cmd = 's' Then DumpScreen
    Else If Cmd = 'p' Then DumpPpm(L)
    Else If Cmd = 'mono' Then
    Begin
      MonoMode := SVal(L, 0);
      ColorsInit;
    End
    Else If Cmd = 'pc' Then WriteLn('PC=$', Hx(RPC, 4), ' A=', Hx(RA, 2), ' X=', Hx(RX, 2), ' Y=', Hx(RY, 2),
                                    ' S=', Hx(RS, 2), ' P=', Hx(GetP, 2), ' jam=', CpuJam, ' moteur=', DkMotor, ' arret=', NowCyc - DkOffCyc, ' demi-piste=', DkHalf[DkCur])
    Else If Cmd = 'mem' Then
    Begin
      P := SVal('$' + L, 0);
      Write('$', Hx(P, 4), ':');
      For K := 0 To 15 Do Write(' ', Hx(Rd(P + K), 2));
      WriteLn;
    End
    Else If Cmd = 'trace' Then
    Begin
      N := SVal(L, 10);
      For K := 1 To N Do
      Begin
        WriteLn('PC=$', Hx(RPC, 4), ' op=', Hx(Rd(RPC), 2), ' A=', Hx(RA, 2), ' X=', Hx(RX, 2), ' Y=', Hx(RY, 2),
                ' S=', Hx(RS, 2), ' P=', Hx(GetP, 2));
        TotCyc := TotCyc + Cyc; Cyc := 0;
        CpuRun(1);
      End;
    End
    Else If Cmd = 'test' Then TestMain(L)
    Else If Cmd = 'nibsave' Then
    Begin
      { nibsave fichier : les 35 pistes du lecteur 1 en quartets (.NIB) }
      Assign(Bf, L); Rewrite(Bf, 1);
      For K := 0 To 34 Do
      Begin
        If DkKind[0] = 0 Then DkNibblize(0, K) Else Move(DkNib[0]^[K * TrkNib], DkBuf, TrkNib);
        BlockWrite(Bf, DkBuf, TrkNib);
      End;
      Close(Bf);
      DkTrk := -1;
    End
    Else If Cmd = 'hd' Then
    Begin
      If Not HdInsert(L) Then WriteLn('HDV illisible : ', L);
    End
    Else If Cmd = 'd2' Then
    Begin
      If Not DkInsert(1, L) Then WriteLn('DSK illisible : ', L);
    End
    Else If Cmd = 'ram' Then
    Begin
      { ram fichier : les 64 Ko vus par le 6502 ($C000-$CFFF : 0) }
      Assign(Bf, L); Rewrite(Bf, 1);
      For K := 0 To 65535 Do
      Begin
        If (K >= $C000) And (K < $D000) Then Hb[K And 255] := 0 Else Hb[K And 255] := Rd(K);
        If (K And 255) = 255 Then BlockWrite(Bf, Hb, 256);
      End;
      Close(Bf);
    End
    Else If Cmd = 'until' Then
    Begin
      { until n adr : pas a pas (n trames au plus) jusqu'a PC = adr ; garde
        les 64 derniers PC (commande hist) }
      P := Pos(' ', L);
      N := SVal(Copy(L, 1, P - 1), 10) * 17030;
      P := SVal('$' + Copy(L, P + 1, 255), 0);
      K := 0;
      While (K < N) And (RPC <> P) And Not CpuJam Do
      Begin
        HistPc[HistN And 63] := RPC; Inc(HistN);
        TotCyc := TotCyc + Cyc; Cyc := 0;
        CpuRun(1);
        Inc(K);
      End;
      If RPC = P Then WriteLn('PC=$', Hx(P, 4), ' atteint apres ', K, ' instructions')
      Else WriteLn('PC=$', Hx(P, 4), ' non atteint (PC=$', Hx(RPC, 4), ')');
    End
    Else If Cmd = 'callsall' Then CallsAll := 1
    Else If Cmd = 'calls' Then
    Begin
      { calls n : n trames pas a pas ; affiche chaque premier passage de la
        RAM vers la ROM ($C100-$FFFF) : adresse d'appel -> adresse en ROM }
      N := SVal(L, 10) * 17030;
      K := 0; HistN := 0;
      While (K < N) And Not CpuJam Do
      Begin
        P := RPC;
        TotCyc := TotCyc + Cyc; Cyc := 0;
        CpuRun(1);
        If ((P < $C000) And (RPC >= $C100)) Or ((P >= $D000) And (RPC < $C000) And (RPC > $00FF)) Then
        Begin
          Q := 0;
          While (Q < HistN) And (HistPc[Q] <> RPC) And (CallsAll = 0) Do Inc(Q);
          If ((Q = HistN) And (HistN < 64)) Or ((CallsAll > 0) And (HistN < 2000)) Then
          Begin
            HistPc[HistN And 63] := RPC; Inc(HistN);
            WriteLn(Hx(P, 4), ' -> ', Hx(RPC, 4));
          End;
        End;
        Inc(K);
      End;
      HistN := 0;
    End
    Else If Cmd = 'hist' Then
    Begin
      For K := HistN - 64 To HistN - 1 Do
        If K >= 0 Then Write(Hx(HistPc[K And 63], 4), ' ');
      WriteLn;
    End
    Else If Cmd = 'q' Then Break;
  End;
  Close(Tf);
  For K := 0 To 1 Do DkSave(K);
End.
{$ENDIF}
