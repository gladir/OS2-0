{ @author: Sylvain Maltais (support@gladir.com)
  @created: 2026
  @website(https://www.gladir.com/os2-0)
  @abstract(Target: OS2PC -COS2)
  @description: NES - Emulateur de la console NES (Nintendo Entertainment
  System) pour Presentation Manager.
}

{ NES.EXE - Emulateur NES d'OS2-Zero (dossier Systeme OS2-Zero)
  =============================================================

  Origine
  -------
  Portage pour OS/2 (Presentation Manager, compilateur OS2PC) de
  l'emulateur NES.PAS du depot DEV-COOLS de l'auteur
  (https://github.com/gladir/DEV-COOLS, NES.PAS : Free Pascal et
  PtcGraph, processeur 6502, PPU, mappers 0 a 4, palette EGA de 16
  couleurs, sans son). Le coeur a ete repris et complete : synchronisation
  au point pres par ligne, defilement "loopy" (registres v, t, x, w),
  vraie palette de 64 couleurs, APU complet (son), mappers 7, 11, 34, 66
  et 71, sauvegardes rapides, memoire sauvegardee par pile. L'interface
  est celle d'une application de PM (menus d'OS/2 Warp 3, boites grises).

  Un seul fichier, deux cibles : avec OS2PC (symbole OS2PC), l'application
  de PM ; avec Free Pascal (fpc -Mtp NES.PAS, sous Linux), un petit banc
  d'essai en ligne de commande (nestest, tests de blargg, image PPM, son
  WAV) qui partage exactement le meme coeur.

  Ce qui est emule
  ----------------
    - Processeur 2A03 (6502 sans mode decimal) : les 151 instructions
      officielles et les instructions non documentees stables (LAX, SAX,
      DCP, ISB, SLO, RLA, SRE, RRA, ANC, ALR, ARR, AXS, SHX, SHY, NOP
      etendus...), cycles exacts (page franchie, branchement pris),
      interruptions NMI et IRQ, DMA des sprites ($4014, 513 ou 514
      cycles). Le decodage passe par une table de 256 procedures (un Case
      de 256 branches est compile par OS2PC en une suite de comparaisons,
      quatre fois plus lente).
    - PPU 2C02 : 262 lignes de 341 points, image impaire plus courte,
      drapeau de VBlank et NMI au point 1 de la ligne 241, sprite 0
      (instant exact du contact dans la ligne), debordement de sprites,
      defilement loopy (v, t, x fin, bascule w) avec copie horizontale au
      point 257 et verticale aux points 280 a 304 de la ligne de
      pre-rendu, tampon de lecture de $2007, miroirs de la palette,
      niveaux de gris et accentuation des couleurs (bits 5 a 7 de $2001),
      sprites 8 x 8 et 8 x 16. Chaque ligne est dessinee d'un coup au
      debut de la ligne (les effets au milieu d'une ligne ne sont pas
      rendus).
    - Mappers : 0 NROM, 1 MMC1 (SxROM, y compris SUROM de 512 Ko), 2 UxROM,
      3 CNROM, 4 MMC3 (TxROM, compteur de lignes et IRQ : front montant de
      A12 au point 260, ou 324 quand le fond est en $1000 et les sprites
      en $0000 ; aussi par $2006 / $2007), 7 AxROM, 11 Color Dreams,
      34 BNROM / NINA-001, 66 GxROM, 71 Camerica. Format iNES et NES 2.0
      (taille de la RAM des tuiles, sous-mapper), en-tetes abimes
      ("DiskDude!"), trainer de 512 octets.
    - APU 2A03 (son) : deux carres (rapport cyclique, enveloppe, balayage
      et son silence au-dela de 7FFh), triangle (compteur lineaire),
      bruit (registre de 15 bits, deux modes), DMC (echantillons de 1 bit
      lus en memoire, vol de cycles du processeur, IRQ), compteur de
      trames (4 et 5 pas, IRQ), compteurs de longueur. L'APU avance par
      evenements, au cycle exact : les ecritures, la lecture de $4015 et
      les IRQ possibles le font rattraper le processeur. Melange non
      lineaire (tables calculees au depart), filtre passe-haut, 22 050 Hz
      ; tout est en entiers (le mot de controle du x87 d'OS2PC demasque
      les exceptions : aucun calcul en virgule flottante dans la boucle).
    - Manettes : deux manettes standard ($4016, $4017).

  Essais (banc Free Pascal sous Linux et mode /TEST sous OS2-Zero)
  -----------------------------------------------------------------
    nestest (mode automatique) : 8991 instructions, aucune difference
    avec le journal de reference (registres et cycles) ; instr_test v5
    (official_only, all_instrs) : 16 essais sur 16 ; cpu_timing_test6,
    sprite_hit_tests (01.basics, 02.alignment), sprite_overflow (1.Basics),
    vbl_nmi_timing (1.frame_basics), palette_ram, blargg_apu_2005 (01 a
    03) : reussis ; mmc3_test : 1-clocking, 2-details, 3-A12_clocking,
    5-MMC3 reussis, 4-scanline_timing non (le compteur est avance a un
    point fixe de la ligne) ; apu_test : 7 essais sur 8 (8-dmc_rates non) ;
    ppu_vbl_nmi : 02-vbl_set_time non (lecture de $2002 au point pres).

  Fenetre et menus
  ----------------
  Fenetre de PM a bordure de taille (image agrandie a la taille de la
  zone client en gardant les proportions), ligne d'etat grise en bas
  (etat, ROM ou message bref, images par seconde ou son, entree utilisee).
    Fichier : Ouvrir une ROM (Ctrl+O ; boite Ouvrir propre a
      l'application, masque *.NES ; sans ROM, elle montre le repertoire
      des ROM choisi, sinon C:\NES, ou sont installes les exemples),
      ROM recentes (six dernieres), Informations sur la ROM (format,
      mapper, tailles, miroir, pile, trainer, PAL/NTSC, CRC-32), Fermer
      la ROM, Quitter (F3).
    Emulation : Pause (Pause, Ctrl+P), Reinitialiser (Ctrl+R, bouton
      RESET), Mise sous tension (Ctrl+T, memoire effacee), Vitesse (50,
      100, 150, 200 % ou maximale ; le son ne joue qu'a 100 %),
      Sauvegarde rapide (F5), Chargement rapide (F7), Emplacement 0 a 9
      (F6 : le suivant). Les sauvegardes sont des fichiers ROM.SS0 a
      ROM.SS9 a cote de la ROM (dans le repertoire TEMP si celui de la ROM
      est protege, sur le CD-ROM par exemple) ; une sauvegarde d'une autre
      ROM (CRC different) est refusee.
    Affichage : Taille (x1, x1,5, x2, x3 : celles qui ne tiennent pas dans
      l'ecran sont grisees ; x1,5 par defaut en 640 x 480), Plein ecran
      (Alt+Entree, F11 ou double clic ; Echap pour revenir : le cadre et le
      menu sortent de l'ecran, l'image est agrandie d'un facteur entier
      au centre), Afficher les 240 lignes (sinon les 224 du milieu, comme
      un televiseur), Filtre (aucun, lignes de balayage : une ligne sur
      deux assombrie quand l'image est au moins doublee), Afficher les
      images par seconde.
    Options : Manettes et clavier (touches des deux joueurs, choix d'une
      touche par capture, Effacer, Par defaut ; manettes de jeu), Son
      (activer, volume, canaux de l'APU ; nom de la carte son), Son active
      (Ctrl+S), Repertoire des ROM.
    Aide : Utilisation, Touches, A propos (avec une manette dessinee).
  Les reglages sont gardes dans OS2.INI (application NES) : position,
  taille, vitesse, filtre, son, volume, canaux, touches, emplacement,
  repertoire des ROM, ROM recentes.

  Ligne de commande
  -----------------
    NES [unite:][chemin]jeu.nes   ouvre la ROM
    NES /?                         aide (boite de message)
    NES /TEST                      essais sur COM1, sans fenetre : chaque
                                   exemple de C:\NES tourne 600 images
                                   avec une manette simulee (vitesse en
                                   images par seconde, CRC de l'image,
                                   energie du son), puis une sauvegarde
                                   rapide est rechargee et doit donner
                                   la meme suite d'images
    NES /TEST rom.nes [journal]    test de blargg (resultat en $6000 et
                                   texte en $6004) ; avec un journal :
                                   nestest compare au journal
    NES /BENCH [rom.nes ou masque] [images] [agrandissements]
                                   mesure sur COM1, sans fenetre (demande
                                   374) : pour chaque ROM (C:\NES\*.NES
                                   par defaut), temps de N images (1200
                                   par defaut, manette simulee de /TEST,
                                   son produit), puis la meme suite avec
                                   le CRC de toutes les images, de tout le
                                   son et de la RAM, et le temps de
                                   l'agrandissement de la derniere image
                                   (200 fois par defaut ; 24 bits x1,5,
                                   16 couleurs x1,5, 24 bits x2 avec les
                                   lignes de balayage) et son CRC

  Image
  -----
  Le PPU remplit FrameBuf (256 x 240 indices de couleur). A chaque image
  affichee, l'image est agrandie (plus proche voisin, tables XMap / YMap)
  dans une image en memoire de la taille de la zone, puis recopiee par un
  seul GpiDrawBits : 24 bits par point sur un ecran de 15 a 32 bits (le
  chemin rapide de PMGPI, FastDraw24 ; aucune couleur n'est exactement
  une couleur par defaut de PM, que PMGPI changerait en couleur du VGA),
  8 bits et la palette de la NES sur un ecran de 256 couleurs, et sur un
  ecran de 16 couleurs un tramage ordonne (Bayer 4 x 4) de deux des 16
  couleurs du VGA, choisies une fois pour chacune des 64 couleurs. Une
  rangee identique a la precedente est recopiee (CopyL : REP MOVSD).

  Optimisations (demande 374)
  ---------------------------
  Le programme est compile avec la directive OPTIMIZATION REGVAR,PEEPHOLE
  d'OS2PC (Free Pascal ne la voit pas) et ses petites routines chaudes
  sont Register (memoire, modes d'adressage, operations du 6502, PPU,
  APU, rangees de l'image) ; le fond est dessine quatre points a la fois
  par tables (BgTab, BgCol) directement dans FrameBuf, les sprites de
  chaque ligne viennent de listes refaites quand l'OAM change, et le
  tramage en 16 couleurs lit une table (DitTab) : memes images et meme
  son qu'avant (NES /BENCH), environ quatre fois plus vite.

  Cadence
  -------
  Une minuterie de PM de 10 ms fait tourner le nombre d'images du par
  l'horloge (60,0988 images par seconde x vitesse) : au plus 4 par tour
  (au-dela, des images sont sautees : la machine est trop lente), seule
  la derniere est dessinee. Un programme de PM n'est pas preempte : un
  tour ne dure qu'une a quelques images. L'emulation s'arrete pendant un
  menu (WM_INITMENU / WM_MENUEND), une boite de dialogue, une pause, ou
  sans ROM ; elle continue quand la fenetre n'est pas active (le clavier
  est alors rendu au systeme).

  Son (MDM.DLL, chargee par DosLoadModule ; sans elle ou sans carte, muet)
  ------------------------------------------------------------------------
  Le son de chaque image (environ 367 echantillons a 22 050 Hz, 16 bits)
  part dans un flux de MDM (MDMSTREAM, MDMFEED) a 44 100 Hz stereo (deux
  trames par echantillon, la premiere a mi-chemin) : c'est le format ou
  l'anneau de la carte dure le moins. L'ecriture suit l'horloge du
  systeme (DosQuerySysInfo, millisecondes) et non la position rendue par
  MDMFEED (depuis la demande 167, MDM copie aussitot dans la carte ce
  qui a ete ecrit, compte exactement le silence qu'il ajoute quand
  l'anneau est vide et n'en ajoute que 40 a 60 ms d'avance). Le but est
  0,2 s d'avance sur l'horloge ; plus de 0,1 s au-dela, le son d'une
  image est laisse de cote ; plus de 0,1 s en deca (emulation plus
  lente que 60 images par seconde), du silence
  comble le trou. Le flux s'arrete en pause, a une vitesse autre que
  100 % et pendant les menus. Essai dans QEMU (Sound Blaster 16, sortie
  WAV) : son continu tant que l'emulation tient 59-60 images par
  seconde ; des trous d'environ 0,1 s quand QEMU ralentit.

  Manettes de jeu (GAMEPAD.DLL, chargee par DosLoadModule)
  ---------------------------------------------------------
  Manettes 1 et 2 de GAMEPAD.DLL lues a chaque tour (GpPoll) : A ou Y =
  A, B ou X = B, Affichage = Select, Menu = Start, croix, chapeau ou
  manche gauche (zone morte 8000) = directions. Elles s'ajoutent au
  clavier ; on peut ne pas les utiliser (Options - Manettes et clavier).

  Clavier
  -------
  PM ne signale pas qu'une touche est relachee (pas de KC_KEYUP) : quand
  la fenetre est active et que le jeu tourne, l'emulateur prend le
  moniteur du clavier du noyau (KrnMonIo, peripherique 0) et lit tous
  les paquets (appui, relachement drapeau 20000h, touches d'etat
  40000h) ; il rend au systeme les seuls appuis ordinaires (comme sans
  moniteur) : les touches de commande et les menus de PM marchent
  toujours. Le moniteur est rendu dans un menu, une boite, en pause,
  quand la fenetre perd l'activation, et par le noyau a la fin du
  programme. Si un autre programme a deja le moniteur, une frappe tient
  la touche jusqu'a la repetition suivante de PM (moins precis).
  Touches par defaut du joueur 1 : fleches, X = A, Z = B, Entree = Start,
  Maj droite = Select (les lettres suivent la disposition de KEYB,
  KrnKbdCtl 8) ; joueur 2 : I J K L, G = A, F = B, Y = Start, T = Select.

  Limites
  -------
  Pas de rendu au milieu d'une ligne (changements de palette ou de
  defilement au point pres), pas de PAL (les ROM PAL tournent a la
  cadence NTSC), pas de Famicom Disk System ni de son des puces des
  cartouches japonaises, MMC3 a un point fixe de la ligne. }

Program Nes;

{$R-,S-,I-}
{$IFDEF OS2PC}
{ optimiseur d'OS2PC (demande 374) : variables dans ESI, EDI, EBX et
  optimisations a lucarne ; Free Pascal ne voit pas la directive }
{$OPTIMIZATION REGVAR,PEEPHOLE}
{$ENDIF}
{$IFNDEF OS2PC}
{$MODE TP}
{$Q-}
{$ENDIF}

{ ==================================================================== }
{ Types et etat de la console                                           }
{ ==================================================================== }

Type
  TBytes = Array[0..$3FFFFFF] Of Byte;
  PBytes = ^TBytes;
  TOpProc = Procedure;
  PByte = ^Byte;
  PLong = ^LongInt;

Const
  { palette de la NES (2C02) : 64 couleurs RVB }
  NesRgb : Array[0..63] Of LongInt = (
    $7C7C7C, $0000FC, $0000BC, $4428BC, $940084, $A80020, $A81000, $881400,
    $503000, $007800, $006800, $005800, $004058, $000000, $000000, $000000,
    $BCBCBC, $0078F8, $0058F8, $6844FC, $D800CC, $E40058, $F83800, $E45C10,
    $AC7C00, $00B800, $00A800, $00A844, $008888, $000000, $000000, $000000,
    $F8F8F8, $3CBCFC, $6888FC, $9878F8, $F878F8, $F85898, $F87858, $FCA044,
    $F8B800, $B8F818, $58D854, $58F898, $00E8D8, $787878, $000000, $000000,
    $FCFCFC, $A4E4FC, $B8B8F8, $D8B8F8, $F8B8F8, $F8A4C0, $F0D0B0, $FCE0A8,
    $F8D878, $D8F878, $B8F8B8, $B8F8D8, $00FCFC, $F8D8F8, $000000, $000000);

  { cycles de base de chaque instruction du 6502 (officielles et non
    documentees ; les KIL comptent 2) }
  CycTab : Array[0..255] Of Byte = (
    7,6,2,8,3,3,5,5,3,2,2,2,4,4,6,6,  2,5,2,8,4,4,6,6,2,4,2,7,4,4,7,7,
    6,6,2,8,3,3,5,5,4,2,2,2,4,4,6,6,  2,5,2,8,4,4,6,6,2,4,2,7,4,4,7,7,
    6,6,2,8,3,3,5,5,3,2,2,2,3,4,6,6,  2,5,2,8,4,4,6,6,2,4,2,7,4,4,7,7,
    6,6,2,8,3,3,5,5,4,2,2,2,5,4,6,6,  2,5,2,8,4,4,6,6,2,4,2,7,4,4,7,7,
    2,6,2,6,3,3,3,3,2,2,2,2,4,4,4,4,  2,6,2,6,4,4,4,4,2,5,2,5,5,5,5,5,
    2,6,2,6,3,3,3,3,2,2,2,2,4,4,4,4,  2,5,2,5,4,4,4,4,2,4,2,4,4,4,4,4,
    2,6,2,8,3,3,5,5,2,2,2,2,4,4,6,6,  2,5,2,8,4,4,6,6,2,4,2,7,4,4,7,7,
    2,6,2,8,3,3,5,5,2,2,2,2,4,4,6,6,  2,5,2,8,4,4,6,6,2,4,2,7,4,4,7,7);

  { APU : compteur de longueur, periodes du bruit et du DMC (NTSC) }
  LenTab : Array[0..31] Of Byte = (
    10, 254, 20, 2, 40, 4, 80, 6, 160, 8, 60, 10, 14, 12, 26, 14,
    12, 16, 24, 18, 48, 20, 96, 22, 192, 24, 72, 26, 16, 28, 32, 30);
  NoiseTab : Array[0..15] Of LongInt = (
    4, 8, 16, 32, 64, 96, 128, 160, 202, 254, 380, 508, 762, 1016, 2034, 4068);
  DmcTab : Array[0..15] Of LongInt = (
    428, 380, 340, 320, 286, 254, 226, 214, 190, 160, 142, 128, 106, 84, 72, 54);
  DutyTab : Array[0..31] Of Byte = (
    0, 1, 0, 0, 0, 0, 0, 0,  0, 1, 1, 0, 0, 0, 0, 0,
    0, 1, 1, 1, 1, 0, 0, 0,  1, 0, 0, 1, 1, 1, 1, 1);
  TriTab : Array[0..31] Of Byte = (
    15, 14, 13, 12, 11, 10, 9, 8, 7, 6, 5, 4, 3, 2, 1, 0,
    0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15);

  { boutons de la manette de la NES (registre a decalage, bit 0 lu en
    premier) }
  NB_A = 1; NB_B = 2; NB_SELECT = 4; NB_START = 8;
  NB_UP = 16; NB_DOWN = 32; NB_LEFT = 64; NB_RIGHT = 128;

  { frequence du son produit }
  AudRate = 22050;
  CpuHz = 1789773;

  { taille maximale des ROM acceptees }
  PrgMax = 2097152;
  ChrMax = 1048576;

Var
  { --- processeur 6502 (2A03) : registres en entiers 32 bits --- }
  RA, RX, RY, RS, RPC : LongInt;
  FN, FZ, FC, FV, FI, FD : LongInt;   { N : bit 7 de FN ; Z : FZ = 0 }
  Cyc : LongInt;                      { cycles depuis le debut de l'image }
  CycPar : LongInt;                   { parite du premier cycle de l'image }
  NmiPend : Boolean;
  IrqLine : LongInt;                  { 1 trame APU, 2 DMC, 4 mapper }
  CpuJam : Boolean;                   { instruction KIL rencontree }
  CpuTil : LongInt;                   { fin du CpuRun en cours (KIL : -MaxLongInt) }
  JamPC : LongInt;
  OpTab : Array[0..255] Of TOpProc;

  { --- memoire --- }
  Ram : Array[0..$7FF] Of Byte;
  Sram : Array[0..$1FFF] Of Byte;     { PRG-RAM de 8 Ko ($6000-$7FFF) }
  SramOn, SramWr : Boolean;
  SramDirty : Boolean;
  Prg : PBytes;                       { ROM du programme }
  ChrMem : PBytes;                       { ROM ou RAM des motifs }
  PrgSize, ChrSize : LongInt;
  ChrRam : Boolean;
  PrgMap : Array[0..3] Of LongInt;    { banques de 8 Ko vues en $8000-$FFFF }
  ChrMap : Array[0..7] Of LongInt;    { banques de 1 Ko vues en $0000-$1FFF }
  Vram : Array[0..$FFF] Of Byte;      { tables de noms (4 Ko : 4 ecrans) }
  NtMap : Array[0..3] Of LongInt;
  PalRam : Array[0..31] Of Byte;
  Oam : Array[0..255] Of Byte;

  { --- PPU (2C02) --- }
  PpuCtrl, PpuMask, PpuStatus, OamAddr : LongInt;
  VAddr, TAddr, FineX, WLatch, ReadBuf, PpuBus : LongInt;
  ScanLine : LongInt;                 { ligne en cours (0-261) }
  FrameOdd : Boolean;
  FrameNo : LongInt;
  DotOfs : LongInt;                   { reste des points (sur 3) d'une image a l'autre }
  Spr0Cyc : LongInt;
  LastA12, M3Dot : LongInt;           { MMC3 : etat de A12, point du compteur }                  { cycle du contact du sprite 0 sur la ligne (-1 : aucun) }
  FrameBuf : Array[0..61439] Of Byte; { image : index de couleur 0-63 }
  Emph : LongInt;                     { bits d'accentuation de la derniere image }
  LineBg : Array[0..279] Of Byte;
  LineSp : Array[0..263] Of Byte;     { couleur des sprites (bit 6 : derriere ; bit 7 : sprite 0) }
  Inter : Array[0..255] Of LongInt;   { bits d'un octet espaces de deux }
  RevTab : Array[0..255] Of Byte;     { bits d'un octet inverses }
  BgTab : Array[0..1023] Of LongInt;  { quatre points du fond (palette, quartets des deux plans) }
  SpMin, SpMax : LongInt;             { points de la ligne ou un sprite a pu etre dessine }
  LineCol : Array[0..279] Of Byte;    { couleurs du fond de la ligne }
  BgCol : Array[0..1023] Of LongInt;  { BgTab en couleurs de PalRam }
  PalSnap : Array[0..15] Of Byte;     { couleurs du fond utilisees pour BgCol }
  SprCnt : Array[0..239] Of Byte;     { sprites de chaque ligne }
  SprIdx : Array[0..15359] Of Byte;   { leurs numeros (ligne * 64 + rang) }
  SprListH : LongInt;                 { hauteur des sprites des listes }
  OamDirty : Boolean;                 { Oam change depuis les listes }
  SprPal : LongInt;                   { couleur du sprite dessine par SprPix }

  { --- manettes --- }
  PadState : Array[0..1] Of LongInt;
  PadShift : Array[0..1] Of LongInt;
  PadStrobe : LongInt;

  { --- cartouche --- }
  Mapper, SubMapper : LongInt;
  Mirroring : LongInt;                { 0 horiz., 1 vert., 2 ecran A, 3 ecran B, 4 quatre ecrans }
  Battery, Trainer, Nes20, PalRom : Boolean;
  PrgBanks8, ChrBanks1 : LongInt;
  RomCrc : LongInt;
  RomLoaded : Boolean;
  { MMC1 }
  M1Sh, M1Cnt, M1Ctrl, M1Chr0, M1Chr1, M1Prg : LongInt;
  { MMC3 }
  M3Sel : LongInt;
  M3R : Array[0..7] Of LongInt;
  M3Latch, M3Count, M3Reload, M3IrqOn : LongInt;
  { mappers simples : dernier registre ecrit }
  MReg : LongInt;

  { --- APU (2A03) --- }
  ApuCyc : LongInt;                   { cycle (dans l'image) jusqu'ou l'APU est avance }
  ApuPoll : LongInt;                  { prochain rattrapage de l'APU (IRQ) }
  ApuFrac : LongInt;                  { reste (16.16) du pas d'echantillonnage }
  ApuStep : LongInt;                  { cycles par sous-echantillon (16.16) }
  SampAt : LongInt;                   { cycle du prochain sous-echantillon }
  FcCyc, FcMode, FcIrqOff, FcIrq, FcLast : LongInt;
  { carres 0 et 1 }
  PDuty, PVol, PConst, PLoop, PEnvStart, PEnvDiv, PEnvDec : Array[0..1] Of LongInt;
  PSwOn, PSwPer, PSwNeg, PSwSh, PSwDiv, PSwRel : Array[0..1] Of LongInt;
  PPer, PPos, PSeq, PLen, PEn : Array[0..1] Of LongInt;
  { triangle }
  TCtl, TLinRel, TLin, TLinFlag, TPer, TPos, TSeq, TLen, TEn : LongInt;
  { bruit }
  NVol, NConst, NLoop, NEnvStart, NEnvDiv, NEnvDec, NMode, NPer, NPos, NLfsr, NLen, NEn : LongInt;
  { DMC }
  DIrqOn, DLoop, DPer, DPos, DLevel, DAddr0, DLen0, DAddr, DLeft : LongInt;
  DBuf, DBufFull, DShift, DBits, DSilent : LongInt;
  { mixage }
  PulseMix : Array[0..31] Of LongInt;
  TndMix : Array[0..203] Of LongInt;
  MixAcc, MixN, HpX, HpY : LongInt;
  AudVol : LongInt;                   { volume 0-100 }
  AudOn : Boolean;                    { son produit }
  AudBuf : Array[0..4095] Of LongInt; { echantillons de l'image en cours }
  AudN : LongInt;
  ChanMask : LongInt;                 { canaux entendus (bits 0-4) }

{ ==================================================================== }
{ Memoire de la console                                                 }
{ ==================================================================== }

Procedure PpuWrite(R, V : LongInt); Register; Forward;
Function PpuRead(R : LongInt) : LongInt; Register; Forward;
Procedure IoWrite(A, V : LongInt); Register; Forward;
Function IoRead(A : LongInt) : LongInt; Register; Forward;
Procedure MapWrite(A, V : LongInt); Register; Forward;
Procedure ApuRun(Til : LongInt); Register; Forward;

Function Rd(A : LongInt) : LongInt; Register;
Begin
  If A >= $8000 Then Rd := Prg^[PrgMap[(A Shr 13) And 3] + (A And $1FFF)]
  Else If A < $2000 Then Rd := Ram[A And $7FF]
  Else If A < $4000 Then Rd := PpuRead(A And 7)
  Else If A < $4020 Then Rd := IoRead(A)
  Else If A >= $6000 Then
  Begin
    If SramOn Then Rd := Sram[A And $1FFF] Else Rd := A Shr 8;
  End
  Else Rd := A Shr 8;
End;

Procedure Wr(A, V : LongInt); Register;
Begin
  If A < $2000 Then Ram[A And $7FF] := V
  Else If A < $4000 Then PpuWrite(A And 7, V)
  Else If A < $4020 Then IoWrite(A, V)
  Else If A >= $8000 Then MapWrite(A, V)
  Else If A >= $6000 Then
  Begin
    If SramOn And SramWr Then
    Begin
      Sram[A And $1FFF] := V;
      SramDirty := True;
    End;
    If Mapper = 34 Then MapWrite(A, V);
  End
  Else If Mapper = 34 Then MapWrite(A, V);
End;

{ ==================================================================== }
{ Processeur 6502                                                       }
{ ==================================================================== }

Function Fetch : LongInt;
Var A : LongInt;
Begin
  A := RPC;
  RPC := (A + 1) And $FFFF;
  If A >= $8000 Then Fetch := Prg^[PrgMap[(A Shr 13) And 3] + (A And $1FFF)]
  Else Fetch := Rd(A);
End;

Function GetP : LongInt;
Var P : LongInt;
Begin
  P := $20 Or FC Or (FI Shl 2) Or (FD Shl 3);
  If FZ = 0 Then P := P Or 2;
  If FV <> 0 Then P := P Or $40;
  If (FN And $80) <> 0 Then P := P Or $80;
  GetP := P;
End;

Procedure SetP(P : LongInt); Register;
Begin
  FC := P And 1;
  If (P And 2) <> 0 Then FZ := 0 Else FZ := 1;
  FI := (P Shr 2) And 1;
  FD := (P Shr 3) And 1;
  FV := (P Shr 6) And 1;
  FN := P And $80;
End;

Procedure Push(V : LongInt); Register;
Begin
  Ram[$100 + RS] := V;
  RS := (RS - 1) And $FF;
End;

Function Pull : LongInt;
Begin
  RS := (RS + 1) And $FF;
  Pull := Ram[$100 + RS];
End;

Procedure DoInt(Vec, BFlag : LongInt); Register;
Var L : LongInt;
Begin
  Push(RPC Shr 8);
  Push(RPC And $FF);
  Push(GetP Or BFlag);
  FI := 1;
  L := Rd(Vec);
  RPC := L Or (Rd(Vec + 1) Shl 8);
  Inc(Cyc, 7);
End;

{ --- modes d'adressage (rendent l'adresse) --- }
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

{ abs,X et abs,Y : P = True ajoute le cycle du changement de page }
Function AdAbX(P : LongInt) : LongInt; Register;
Var B, A : LongInt;
Begin
  B := AdAbs;
  A := (B + RX) And $FFFF;
  If P <> 0 Then
    If ((A Xor B) And $FF00) <> 0 Then Inc(Cyc);
  AdAbX := A;
End;

Function AdAbY(P : LongInt) : LongInt; Register;
Var B, A : LongInt;
Begin
  B := AdAbs;
  A := (B + RY) And $FFFF;
  If P <> 0 Then
    If ((A Xor B) And $FF00) <> 0 Then Inc(Cyc);
  AdAbY := A;
End;

Function AdIzX : LongInt;
Var Z : LongInt;
Begin
  Z := (Fetch + RX) And $FF;
  AdIzX := Ram[Z] Or (Ram[(Z + 1) And $FF] Shl 8);
End;

Function AdIzY(P : LongInt) : LongInt; Register;
Var Z, B, A : LongInt;
Begin
  Z := Fetch;
  B := Ram[Z] Or (Ram[(Z + 1) And $FF] Shl 8);
  A := (B + RY) And $FFFF;
  If P <> 0 Then
    If ((A Xor B) And $FF00) <> 0 Then Inc(Cyc);
  AdIzY := A;
End;

{ --- operations --- }
Procedure DoADC(M : LongInt); Register;
Var S : LongInt;
Begin
  S := RA + M + FC;
  FV := ((Not (RA Xor M)) And (RA Xor S)) And $80;
  FC := (S Shr 8) And 1;
  RA := S And $FF;
  FN := RA; FZ := RA;
End;

Procedure DoSBC(M : LongInt); Register;
Begin
  DoADC(M Xor $FF);
End;

Procedure DoCmp(R, M : LongInt); Register;
Var T : LongInt;
Begin
  T := R - M;
  If T >= 0 Then FC := 1 Else FC := 0;
  FN := T And $FF; FZ := FN;
End;

Procedure DoORA(M : LongInt); Register;
Begin
  RA := RA Or M; FN := RA; FZ := RA;
End;

Procedure DoAND(M : LongInt); Register;
Begin
  RA := RA And M; FN := RA; FZ := RA;
End;

Procedure DoEOR(M : LongInt); Register;
Begin
  RA := RA Xor M; FN := RA; FZ := RA;
End;

Procedure DoLDA(M : LongInt); Register;
Begin
  RA := M; FN := M; FZ := M;
End;

Procedure DoLDX(M : LongInt); Register;
Begin
  RX := M; FN := M; FZ := M;
End;

Procedure DoLDY(M : LongInt); Register;
Begin
  RY := M; FN := M; FZ := M;
End;

Procedure DoBIT(M : LongInt); Register;
Begin
  FN := M; FV := M And $40; FZ := RA And M;
End;

Function DoASL(M : LongInt) : LongInt; Register;
Begin
  FC := (M Shr 7) And 1;
  M := (M Shl 1) And $FF;
  FN := M; FZ := M;
  DoASL := M;
End;

Function DoLSR(M : LongInt) : LongInt; Register;
Begin
  FC := M And 1;
  M := M Shr 1;
  FN := M; FZ := M;
  DoLSR := M;
End;

Function DoROL(M : LongInt) : LongInt; Register;
Var C : LongInt;
Begin
  C := FC;
  FC := (M Shr 7) And 1;
  M := ((M Shl 1) Or C) And $FF;
  FN := M; FZ := M;
  DoROL := M;
End;

Function DoROR(M : LongInt) : LongInt; Register;
Var C : LongInt;
Begin
  C := FC;
  FC := M And 1;
  M := (M Shr 1) Or (C Shl 7);
  FN := M; FZ := M;
  DoROR := M;
End;

Function DoINC(M : LongInt) : LongInt; Register;
Begin
  M := (M + 1) And $FF;
  FN := M; FZ := M;
  DoINC := M;
End;

Function DoDEC(M : LongInt) : LongInt; Register;
Begin
  M := (M - 1) And $FF;
  FN := M; FZ := M;
  DoDEC := M;
End;

{ branchement pris (BrYes) ou non (BrNo : l'octet du deplacement est lu) }
Procedure BrYes;
Var D, T : LongInt;
Begin
  D := Fetch;
  If D >= 128 Then D := D - 256;
  T := (RPC + D) And $FFFF;
  Inc(Cyc);
  If ((T Xor RPC) And $FF00) <> 0 Then Inc(Cyc);
  RPC := T;
End;

Procedure BrNo;
Var D : LongInt;
Begin
  D := Fetch;
End;

{ lecture-modification-ecriture en memoire : F = 0 ASL, 1 LSR, 2 ROL,
  3 ROR, 4 INC, 5 DEC, puis les combinaisons non documentees 6 SLO,
  7 SRE, 8 RLA, 9 RRA, 10 DCP, 11 ISB }
Procedure Rmw(A, F : LongInt); Register;
Var M : LongInt;
Begin
  If A < $2000 Then M := Ram[A And $7FF] Else M := Rd(A);
  Case F Of
    0 : M := DoASL(M);
    1 : M := DoLSR(M);
    2 : M := DoROL(M);
    3 : M := DoROR(M);
    4 : M := DoINC(M);
    5 : M := DoDEC(M);
    6 : Begin M := DoASL(M); DoORA(M); End;
    7 : Begin M := DoLSR(M); DoEOR(M); End;
    8 : Begin M := DoROL(M); DoAND(M); End;
    9 : Begin M := DoROR(M); DoADC(M); End;
    10 : Begin M := (M - 1) And $FF; DoCmp(RA, M); End;
    11 : Begin M := (M + 1) And $FF; DoSBC(M); End;
  End;
  If A < $2000 Then Ram[A And $7FF] := M Else Wr(A, M);
End;

{ lecture d'un octet en zero page ou ailleurs }
Function RdZ(A : LongInt) : LongInt; Register;
Begin
  RdZ := Ram[A];
End;

{ SHX, SHY, SHA, TAS : ecrit V And (octet fort + 1) ; l'octet fort de
  l'adresse est remplace en cas de changement de page }
Procedure DoSH(B, Idx, V : LongInt); Register;
Var A, H : LongInt;
Begin
  A := (B + Idx) And $FFFF;
  H := (B Shr 8) + 1;
  V := V And H And $FF;
  If ((A Xor B) And $FF00) <> 0 Then A := (A And $FF) Or (V Shl 8);
  Wr(A, V);
End;

{ --- les 256 instructions --- }
Procedure O00; Begin RPC := (RPC + 1) And $FFFF; DoInt($FFFE, $10); Dec(Cyc, 7); End;
Procedure O01; Begin DoORA(Rd(AdIzX)); End;
Procedure OKil; Begin CpuJam := True; JamPC := (RPC - 1) And $FFFF; RPC := JamPC; CpuTil := -MaxLongInt; End;
Procedure O03; Begin Rmw(AdIzX, 6); End;
Procedure ONopZ; Begin RPC := (RPC + 1) And $FFFF; End;
Procedure O05; Begin DoORA(Ram[Fetch]); End;
Procedure O06; Begin Rmw(Fetch, 0); End;
Procedure O07; Begin Rmw(Fetch, 6); End;
Procedure O08; Begin Push(GetP Or $10); End;
Procedure O09; Begin DoORA(Fetch); End;
Procedure O0A; Begin RA := DoASL(RA); End;
Procedure OANC; Begin DoAND(Fetch); FC := (RA Shr 7) And 1; End;
Procedure ONopA; Begin RPC := (RPC + 2) And $FFFF; End;
Procedure O0D; Begin DoORA(Rd(AdAbs)); End;
Procedure O0E; Begin Rmw(AdAbs, 0); End;
Procedure O0F; Begin Rmw(AdAbs, 6); End;
Procedure O10; Begin If (FN And $80) = 0 Then BrYes Else BrNo; End;
Procedure O11; Begin DoORA(Rd(AdIzY(1))); End;
Procedure O13; Begin Rmw(AdIzY(0), 6); End;
Procedure ONopZX; Begin RPC := (RPC + 1) And $FFFF; End;
Procedure O15; Begin DoORA(Ram[AdZpX]); End;
Procedure O16; Begin Rmw(AdZpX, 0); End;
Procedure O17; Begin Rmw(AdZpX, 6); End;
Procedure O18; Begin FC := 0; End;
Procedure O19; Begin DoORA(Rd(AdAbY(1))); End;
Procedure ONop; Begin End;
Procedure O1B; Begin Rmw(AdAbY(0), 6); End;
Procedure ONopAX; Var A : LongInt; Begin A := AdAbX(1); End;
Procedure O1D; Begin DoORA(Rd(AdAbX(1))); End;
Procedure O1E; Begin Rmw(AdAbX(0), 0); End;
Procedure O1F; Begin Rmw(AdAbX(0), 6); End;
Procedure O20;
Var L, H : LongInt;
Begin
  L := Fetch;
  Push(RPC Shr 8);
  Push(RPC And $FF);
  H := Fetch;
  RPC := L Or (H Shl 8);
End;
Procedure O21; Begin DoAND(Rd(AdIzX)); End;
Procedure O23; Begin Rmw(AdIzX, 8); End;
Procedure O24; Begin DoBIT(Ram[Fetch]); End;
Procedure O25; Begin DoAND(Ram[Fetch]); End;
Procedure O26; Begin Rmw(Fetch, 2); End;
Procedure O27; Begin Rmw(Fetch, 8); End;
Procedure O28; Begin SetP(Pull); End;
Procedure O29; Begin DoAND(Fetch); End;
Procedure O2A; Begin RA := DoROL(RA); End;
Procedure O2C; Begin DoBIT(Rd(AdAbs)); End;
Procedure O2D; Begin DoAND(Rd(AdAbs)); End;
Procedure O2E; Begin Rmw(AdAbs, 2); End;
Procedure O2F; Begin Rmw(AdAbs, 8); End;
Procedure O30; Begin If (FN And $80) <> 0 Then BrYes Else BrNo; End;
Procedure O31; Begin DoAND(Rd(AdIzY(1))); End;
Procedure O33; Begin Rmw(AdIzY(0), 8); End;
Procedure O35; Begin DoAND(Ram[AdZpX]); End;
Procedure O36; Begin Rmw(AdZpX, 2); End;
Procedure O37; Begin Rmw(AdZpX, 8); End;
Procedure O38; Begin FC := 1; End;
Procedure O39; Begin DoAND(Rd(AdAbY(1))); End;
Procedure O3B; Begin Rmw(AdAbY(0), 8); End;
Procedure O3D; Begin DoAND(Rd(AdAbX(1))); End;
Procedure O3E; Begin Rmw(AdAbX(0), 2); End;
Procedure O3F; Begin Rmw(AdAbX(0), 8); End;
Procedure O40;
Var L : LongInt;
Begin
  SetP(Pull);
  L := Pull;
  RPC := L Or (Pull Shl 8);
End;
Procedure O41; Begin DoEOR(Rd(AdIzX)); End;
Procedure O43; Begin Rmw(AdIzX, 7); End;
Procedure O45; Begin DoEOR(Ram[Fetch]); End;
Procedure O46; Begin Rmw(Fetch, 1); End;
Procedure O47; Begin Rmw(Fetch, 7); End;
Procedure O48; Begin Push(RA); End;
Procedure O49; Begin DoEOR(Fetch); End;
Procedure O4A; Begin RA := DoLSR(RA); End;
Procedure O4B; Begin RA := RA And Fetch; RA := DoLSR(RA); End;
Procedure O4C; Begin RPC := AdAbs; End;
Procedure O4D; Begin DoEOR(Rd(AdAbs)); End;
Procedure O4E; Begin Rmw(AdAbs, 1); End;
Procedure O4F; Begin Rmw(AdAbs, 7); End;
Procedure O50; Begin If FV = 0 Then BrYes Else BrNo; End;
Procedure O51; Begin DoEOR(Rd(AdIzY(1))); End;
Procedure O53; Begin Rmw(AdIzY(0), 7); End;
Procedure O55; Begin DoEOR(Ram[AdZpX]); End;
Procedure O56; Begin Rmw(AdZpX, 1); End;
Procedure O57; Begin Rmw(AdZpX, 7); End;
Procedure O58; Begin FI := 0; End;
Procedure O59; Begin DoEOR(Rd(AdAbY(1))); End;
Procedure O5B; Begin Rmw(AdAbY(0), 7); End;
Procedure O5D; Begin DoEOR(Rd(AdAbX(1))); End;
Procedure O5E; Begin Rmw(AdAbX(0), 1); End;
Procedure O5F; Begin Rmw(AdAbX(0), 7); End;
Procedure O60;
Var L : LongInt;
Begin
  L := Pull;
  RPC := ((L Or (Pull Shl 8)) + 1) And $FFFF;
End;
Procedure O61; Begin DoADC(Rd(AdIzX)); End;
Procedure O63; Begin Rmw(AdIzX, 9); End;
Procedure O65; Begin DoADC(Ram[Fetch]); End;
Procedure O66; Begin Rmw(Fetch, 3); End;
Procedure O67; Begin Rmw(Fetch, 9); End;
Procedure O68; Begin RA := Pull; FN := RA; FZ := RA; End;
Procedure O69; Begin DoADC(Fetch); End;
Procedure O6A; Begin RA := DoROR(RA); End;
Procedure O6B;
Var B6, B5 : LongInt;
Begin
  RA := ((RA And Fetch) Shr 1) Or (FC Shl 7);
  FN := RA; FZ := RA;
  B6 := (RA Shr 6) And 1; B5 := (RA Shr 5) And 1;
  FC := B6;
  FV := B6 Xor B5;
End;
Procedure O6C;
Var P, L, H : LongInt;
Begin
  P := AdAbs;
  L := Rd(P);
  H := Rd((P And $FF00) Or ((P + 1) And $FF));
  RPC := L Or (H Shl 8);
End;
Procedure O6D; Begin DoADC(Rd(AdAbs)); End;
Procedure O6E; Begin Rmw(AdAbs, 3); End;
Procedure O6F; Begin Rmw(AdAbs, 9); End;
Procedure O70; Begin If FV <> 0 Then BrYes Else BrNo; End;
Procedure O71; Begin DoADC(Rd(AdIzY(1))); End;
Procedure O73; Begin Rmw(AdIzY(0), 9); End;
Procedure O75; Begin DoADC(Ram[AdZpX]); End;
Procedure O76; Begin Rmw(AdZpX, 3); End;
Procedure O77; Begin Rmw(AdZpX, 9); End;
Procedure O78; Begin FI := 1; End;
Procedure O79; Begin DoADC(Rd(AdAbY(1))); End;
Procedure O7B; Begin Rmw(AdAbY(0), 9); End;
Procedure O7D; Begin DoADC(Rd(AdAbX(1))); End;
Procedure O7E; Begin Rmw(AdAbX(0), 3); End;
Procedure O7F; Begin Rmw(AdAbX(0), 9); End;
Procedure ONopI; Begin RPC := (RPC + 1) And $FFFF; End;
Procedure O81; Begin Wr(AdIzX, RA); End;
Procedure O83; Begin Wr(AdIzX, RA And RX); End;
Procedure O84; Begin Ram[Fetch] := RY; End;
Procedure O85; Begin Ram[Fetch] := RA; End;
Procedure O86; Begin Ram[Fetch] := RX; End;
Procedure O87; Begin Ram[Fetch] := RA And RX; End;
Procedure O88; Begin RY := (RY - 1) And $FF; FN := RY; FZ := RY; End;
Procedure O8A; Begin RA := RX; FN := RA; FZ := RA; End;
Procedure O8B; Begin RA := (RA Or $EE) And RX And Fetch; FN := RA; FZ := RA; End;
Procedure O8C; Begin Wr(AdAbs, RY); End;
Procedure O8D; Begin Wr(AdAbs, RA); End;
Procedure O8E; Begin Wr(AdAbs, RX); End;
Procedure O8F; Begin Wr(AdAbs, RA And RX); End;
Procedure O90; Begin If FC = 0 Then BrYes Else BrNo; End;
Procedure O91; Begin Wr(AdIzY(0), RA); End;
Procedure O93;
Var Z, B : LongInt;
Begin
  Z := Fetch;
  B := Ram[Z] Or (Ram[(Z + 1) And $FF] Shl 8);
  DoSH(B, RY, RA And RX);
End;
Procedure O94; Begin Ram[AdZpX] := RY; End;
Procedure O95; Begin Ram[AdZpX] := RA; End;
Procedure O96; Begin Ram[AdZpY] := RX; End;
Procedure O97; Begin Ram[AdZpY] := RA And RX; End;
Procedure O98; Begin RA := RY; FN := RA; FZ := RA; End;
Procedure O99; Begin Wr(AdAbY(0), RA); End;
Procedure O9A; Begin RS := RX; End;
Procedure O9B; Begin RS := RA And RX; DoSH(AdAbs, RY, RS); End;
Procedure O9C; Begin DoSH(AdAbs, RX, RY); End;
Procedure O9D; Begin Wr(AdAbX(0), RA); End;
Procedure O9E; Begin DoSH(AdAbs, RY, RX); End;
Procedure O9F; Begin DoSH(AdAbs, RY, RA And RX); End;
Procedure OA0; Begin DoLDY(Fetch); End;
Procedure OA1; Begin DoLDA(Rd(AdIzX)); End;
Procedure OA2; Begin DoLDX(Fetch); End;
Procedure OA3; Begin DoLDA(Rd(AdIzX)); RX := RA; End;
Procedure OA4; Begin DoLDY(Ram[Fetch]); End;
Procedure OA5; Begin DoLDA(Ram[Fetch]); End;
Procedure OA6; Begin DoLDX(Ram[Fetch]); End;
Procedure OA7; Begin DoLDA(Ram[Fetch]); RX := RA; End;
Procedure OA8; Begin RY := RA; FN := RA; FZ := RA; End;
Procedure OA9; Begin DoLDA(Fetch); End;
Procedure OAA; Begin RX := RA; FN := RA; FZ := RA; End;
Procedure OAB; Begin DoLDA(Fetch); RX := RA; End;
Procedure OAC; Begin DoLDY(Rd(AdAbs)); End;
Procedure OAD; Begin DoLDA(Rd(AdAbs)); End;
Procedure OAE; Begin DoLDX(Rd(AdAbs)); End;
Procedure OAF; Begin DoLDA(Rd(AdAbs)); RX := RA; End;
Procedure OB0; Begin If FC <> 0 Then BrYes Else BrNo; End;
Procedure OB1; Begin DoLDA(Rd(AdIzY(1))); End;
Procedure OB3; Begin DoLDA(Rd(AdIzY(1))); RX := RA; End;
Procedure OB4; Begin DoLDY(Ram[AdZpX]); End;
Procedure OB5; Begin DoLDA(Ram[AdZpX]); End;
Procedure OB6; Begin DoLDX(Ram[AdZpY]); End;
Procedure OB7; Begin DoLDA(Ram[AdZpY]); RX := RA; End;
Procedure OB8; Begin FV := 0; End;
Procedure OB9; Begin DoLDA(Rd(AdAbY(1))); End;
Procedure OBA; Begin RX := RS; FN := RX; FZ := RX; End;
Procedure OBB; Begin RS := Rd(AdAbY(1)) And RS; RA := RS; RX := RS; FN := RS; FZ := RS; End;
Procedure OBC; Begin DoLDY(Rd(AdAbX(1))); End;
Procedure OBD; Begin DoLDA(Rd(AdAbX(1))); End;
Procedure OBE; Begin DoLDX(Rd(AdAbY(1))); End;
Procedure OBF; Begin DoLDA(Rd(AdAbY(1))); RX := RA; End;
Procedure OC0; Begin DoCmp(RY, Fetch); End;
Procedure OC1; Begin DoCmp(RA, Rd(AdIzX)); End;
Procedure OC3; Begin Rmw(AdIzX, 10); End;
Procedure OC4; Begin DoCmp(RY, Ram[Fetch]); End;
Procedure OC5; Begin DoCmp(RA, Ram[Fetch]); End;
Procedure OC6; Begin Rmw(Fetch, 5); End;
Procedure OC7; Begin Rmw(Fetch, 10); End;
Procedure OC8; Begin RY := (RY + 1) And $FF; FN := RY; FZ := RY; End;
Procedure OC9; Begin DoCmp(RA, Fetch); End;
Procedure OCA; Begin RX := (RX - 1) And $FF; FN := RX; FZ := RX; End;
Procedure OCB;
Var T : LongInt;
Begin
  T := (RA And RX) - Fetch;
  If T >= 0 Then FC := 1 Else FC := 0;
  RX := T And $FF; FN := RX; FZ := RX;
End;
Procedure OCC; Begin DoCmp(RY, Rd(AdAbs)); End;
Procedure OCD; Begin DoCmp(RA, Rd(AdAbs)); End;
Procedure OCE; Begin Rmw(AdAbs, 5); End;
Procedure OCF; Begin Rmw(AdAbs, 10); End;
Procedure OD0; Begin If FZ <> 0 Then BrYes Else BrNo; End;
Procedure OD1; Begin DoCmp(RA, Rd(AdIzY(1))); End;
Procedure OD3; Begin Rmw(AdIzY(0), 10); End;
Procedure OD5; Begin DoCmp(RA, Ram[AdZpX]); End;
Procedure OD6; Begin Rmw(AdZpX, 5); End;
Procedure OD7; Begin Rmw(AdZpX, 10); End;
Procedure OD8; Begin FD := 0; End;
Procedure OD9; Begin DoCmp(RA, Rd(AdAbY(1))); End;
Procedure ODB; Begin Rmw(AdAbY(0), 10); End;
Procedure ODD; Begin DoCmp(RA, Rd(AdAbX(1))); End;
Procedure ODE; Begin Rmw(AdAbX(0), 5); End;
Procedure ODF; Begin Rmw(AdAbX(0), 10); End;
Procedure OE0; Begin DoCmp(RX, Fetch); End;
Procedure OE1; Begin DoSBC(Rd(AdIzX)); End;
Procedure OE3; Begin Rmw(AdIzX, 11); End;
Procedure OE4; Begin DoCmp(RX, Ram[Fetch]); End;
Procedure OE5; Begin DoSBC(Ram[Fetch]); End;
Procedure OE6; Begin Rmw(Fetch, 4); End;
Procedure OE7; Begin Rmw(Fetch, 11); End;
Procedure OE8; Begin RX := (RX + 1) And $FF; FN := RX; FZ := RX; End;
Procedure OE9; Begin DoSBC(Fetch); End;
Procedure OEC; Begin DoCmp(RX, Rd(AdAbs)); End;
Procedure OED; Begin DoSBC(Rd(AdAbs)); End;
Procedure OEE; Begin Rmw(AdAbs, 4); End;
Procedure OEF; Begin Rmw(AdAbs, 11); End;
Procedure OF0; Begin If FZ = 0 Then BrYes Else BrNo; End;
Procedure OF1; Begin DoSBC(Rd(AdIzY(1))); End;
Procedure OF3; Begin Rmw(AdIzY(0), 11); End;
Procedure OF5; Begin DoSBC(Ram[AdZpX]); End;
Procedure OF6; Begin Rmw(AdZpX, 4); End;
Procedure OF7; Begin Rmw(AdZpX, 11); End;
Procedure OF8; Begin FD := 1; End;
Procedure OF9; Begin DoSBC(Rd(AdAbY(1))); End;
Procedure OFB; Begin Rmw(AdAbY(0), 11); End;
Procedure OFD; Begin DoSBC(Rd(AdAbX(1))); End;
Procedure OFE; Begin Rmw(AdAbX(0), 4); End;
Procedure OFF; Begin Rmw(AdAbX(0), 11); End;

Procedure InitOps;
Var I : LongInt;
Begin
  For I := 0 To 255 Do OpTab[I] := ONop;
  OpTab[$00] := O00; OpTab[$01] := O01; OpTab[$03] := O03; OpTab[$04] := ONopZ; OpTab[$05] := O05;
  OpTab[$06] := O06; OpTab[$07] := O07; OpTab[$08] := O08; OpTab[$09] := O09; OpTab[$0A] := O0A;
  OpTab[$0B] := OANC; OpTab[$0C] := ONopA; OpTab[$0D] := O0D; OpTab[$0E] := O0E; OpTab[$0F] := O0F;
  OpTab[$10] := O10; OpTab[$11] := O11; OpTab[$13] := O13; OpTab[$14] := ONopZX; OpTab[$15] := O15;
  OpTab[$16] := O16; OpTab[$17] := O17; OpTab[$18] := O18; OpTab[$19] := O19; OpTab[$1A] := ONop;
  OpTab[$1B] := O1B; OpTab[$1C] := ONopAX; OpTab[$1D] := O1D; OpTab[$1E] := O1E; OpTab[$1F] := O1F;
  OpTab[$20] := O20; OpTab[$21] := O21; OpTab[$23] := O23; OpTab[$24] := O24; OpTab[$25] := O25;
  OpTab[$26] := O26; OpTab[$27] := O27; OpTab[$28] := O28; OpTab[$29] := O29; OpTab[$2A] := O2A;
  OpTab[$2B] := OANC; OpTab[$2C] := O2C; OpTab[$2D] := O2D; OpTab[$2E] := O2E; OpTab[$2F] := O2F;
  OpTab[$30] := O30; OpTab[$31] := O31; OpTab[$33] := O33; OpTab[$34] := ONopZX; OpTab[$35] := O35;
  OpTab[$36] := O36; OpTab[$37] := O37; OpTab[$38] := O38; OpTab[$39] := O39; OpTab[$3A] := ONop;
  OpTab[$3B] := O3B; OpTab[$3C] := ONopAX; OpTab[$3D] := O3D; OpTab[$3E] := O3E; OpTab[$3F] := O3F;
  OpTab[$40] := O40; OpTab[$41] := O41; OpTab[$43] := O43; OpTab[$44] := ONopZ; OpTab[$45] := O45;
  OpTab[$46] := O46; OpTab[$47] := O47; OpTab[$48] := O48; OpTab[$49] := O49; OpTab[$4A] := O4A;
  OpTab[$4B] := O4B; OpTab[$4C] := O4C; OpTab[$4D] := O4D; OpTab[$4E] := O4E; OpTab[$4F] := O4F;
  OpTab[$50] := O50; OpTab[$51] := O51; OpTab[$53] := O53; OpTab[$54] := ONopZX; OpTab[$55] := O55;
  OpTab[$56] := O56; OpTab[$57] := O57; OpTab[$58] := O58; OpTab[$59] := O59; OpTab[$5A] := ONop;
  OpTab[$5B] := O5B; OpTab[$5C] := ONopAX; OpTab[$5D] := O5D; OpTab[$5E] := O5E; OpTab[$5F] := O5F;
  OpTab[$60] := O60; OpTab[$61] := O61; OpTab[$63] := O63; OpTab[$64] := ONopZ; OpTab[$65] := O65;
  OpTab[$66] := O66; OpTab[$67] := O67; OpTab[$68] := O68; OpTab[$69] := O69; OpTab[$6A] := O6A;
  OpTab[$6B] := O6B; OpTab[$6C] := O6C; OpTab[$6D] := O6D; OpTab[$6E] := O6E; OpTab[$6F] := O6F;
  OpTab[$70] := O70; OpTab[$71] := O71; OpTab[$73] := O73; OpTab[$74] := ONopZX; OpTab[$75] := O75;
  OpTab[$76] := O76; OpTab[$77] := O77; OpTab[$78] := O78; OpTab[$79] := O79; OpTab[$7A] := ONop;
  OpTab[$7B] := O7B; OpTab[$7C] := ONopAX; OpTab[$7D] := O7D; OpTab[$7E] := O7E; OpTab[$7F] := O7F;
  OpTab[$80] := ONopI; OpTab[$81] := O81; OpTab[$82] := ONopI; OpTab[$83] := O83; OpTab[$84] := O84;
  OpTab[$85] := O85; OpTab[$86] := O86; OpTab[$87] := O87; OpTab[$88] := O88; OpTab[$89] := ONopI;
  OpTab[$8A] := O8A; OpTab[$8B] := O8B; OpTab[$8C] := O8C; OpTab[$8D] := O8D; OpTab[$8E] := O8E;
  OpTab[$8F] := O8F; OpTab[$90] := O90; OpTab[$91] := O91; OpTab[$93] := O93; OpTab[$94] := O94;
  OpTab[$95] := O95; OpTab[$96] := O96; OpTab[$97] := O97; OpTab[$98] := O98; OpTab[$99] := O99;
  OpTab[$9A] := O9A; OpTab[$9B] := O9B; OpTab[$9C] := O9C; OpTab[$9D] := O9D; OpTab[$9E] := O9E;
  OpTab[$9F] := O9F; OpTab[$A0] := OA0; OpTab[$A1] := OA1; OpTab[$A2] := OA2; OpTab[$A3] := OA3;
  OpTab[$A4] := OA4; OpTab[$A5] := OA5; OpTab[$A6] := OA6; OpTab[$A7] := OA7; OpTab[$A8] := OA8;
  OpTab[$A9] := OA9; OpTab[$AA] := OAA; OpTab[$AB] := OAB; OpTab[$AC] := OAC; OpTab[$AD] := OAD;
  OpTab[$AE] := OAE; OpTab[$AF] := OAF; OpTab[$B0] := OB0; OpTab[$B1] := OB1; OpTab[$B3] := OB3;
  OpTab[$B4] := OB4; OpTab[$B5] := OB5; OpTab[$B6] := OB6; OpTab[$B7] := OB7; OpTab[$B8] := OB8;
  OpTab[$B9] := OB9; OpTab[$BA] := OBA; OpTab[$BB] := OBB; OpTab[$BC] := OBC; OpTab[$BD] := OBD;
  OpTab[$BE] := OBE; OpTab[$BF] := OBF; OpTab[$C0] := OC0; OpTab[$C1] := OC1; OpTab[$C2] := ONopI;
  OpTab[$C3] := OC3; OpTab[$C4] := OC4; OpTab[$C5] := OC5; OpTab[$C6] := OC6; OpTab[$C7] := OC7;
  OpTab[$C8] := OC8; OpTab[$C9] := OC9; OpTab[$CA] := OCA; OpTab[$CB] := OCB; OpTab[$CC] := OCC;
  OpTab[$CD] := OCD; OpTab[$CE] := OCE; OpTab[$CF] := OCF; OpTab[$D0] := OD0; OpTab[$D1] := OD1;
  OpTab[$D3] := OD3; OpTab[$D4] := ONopZX; OpTab[$D5] := OD5; OpTab[$D6] := OD6; OpTab[$D7] := OD7;
  OpTab[$D8] := OD8; OpTab[$D9] := OD9; OpTab[$DA] := ONop; OpTab[$DB] := ODB; OpTab[$DC] := ONopAX;
  OpTab[$DD] := ODD; OpTab[$DE] := ODE; OpTab[$DF] := ODF; OpTab[$E0] := OE0; OpTab[$E1] := OE1;
  OpTab[$E2] := ONopI; OpTab[$E3] := OE3; OpTab[$E4] := OE4; OpTab[$E5] := OE5; OpTab[$E6] := OE6;
  OpTab[$E7] := OE7; OpTab[$E8] := OE8; OpTab[$E9] := OE9; OpTab[$EA] := ONop; OpTab[$EB] := OE9;
  OpTab[$EC] := OEC; OpTab[$ED] := OED; OpTab[$EE] := OEE; OpTab[$EF] := OEF; OpTab[$F0] := OF0;
  OpTab[$F1] := OF1; OpTab[$F3] := OF3; OpTab[$F4] := ONopZX; OpTab[$F5] := OF5; OpTab[$F6] := OF6;
  OpTab[$F7] := OF7; OpTab[$F8] := OF8; OpTab[$F9] := OF9; OpTab[$FA] := ONop; OpTab[$FB] := OFB;
  OpTab[$FC] := ONopAX; OpTab[$FD] := OFD; OpTab[$FE] := OFE; OpTab[$FF] := OFF;
  For I := 0 To 15 Do
    If (I <> 8) And (I <> 10) And (I <> 12) And (I <> 14) Then OpTab[I * 16 + 2] := OKil;
End;

{ executer des instructions jusqu'au cycle Til de l'image ; l'octet de
  l'instruction est lu ici (comme Fetch) ; KIL arrete la boucle par
  CpuTil }
Procedure CpuRun(Til : LongInt); Register;
Var Op, A : LongInt; F : TOpProc;
Begin
  CpuTil := Til;
  If (Cyc < Til) And Not CpuJam Then
  Repeat
    { IRQ de l'APU (compteur de trames, fin d'echantillon DMC) : le son
      est calcule en retard ; on le rattrape souvent quand une IRQ peut
      venir de lui }
    If Cyc >= ApuPoll Then
    Begin
      ApuPoll := Cyc + 6;
      If (FI = 0) And ((((FcMode Or FcIrqOff) = 0)) Or ((DIrqOn <> 0) And (DLeft > 0))) Then ApuRun(Cyc)
      Else ApuPoll := Cyc + 64;
    End;
    If NmiPend Then
    Begin
      NmiPend := False;
      DoInt($FFFA, 0);
    End
    Else If IrqLine <> 0 Then
      If FI = 0 Then DoInt($FFFE, 0);
    A := RPC;
    RPC := (A + 1) And $FFFF;
    If A >= $8000 Then Op := Prg^[PrgMap[(A Shr 13) And 3] + (A And $1FFF)]
    Else Op := Rd(A);
    Cyc := Cyc + CycTab[Op];
    F := OpTab[Op];
    F;
  Until Cyc >= CpuTil;
  If CpuJam And (Cyc < Til) Then Cyc := Til;
End;

{ ==================================================================== }
{ Cartouche : banques et mappers                                        }
{ ==================================================================== }

Procedure SetPrg8(Slot, Bank : LongInt); Register;
Begin
  If PrgBanks8 <= 0 Then Exit;
  Bank := Bank Mod PrgBanks8;
  If Bank < 0 Then Bank := Bank + PrgBanks8;
  PrgMap[Slot And 3] := Bank * $2000;
End;

Procedure SetPrg16(Slot, Bank : LongInt); Register;
Begin
  SetPrg8(Slot * 2, Bank * 2);
  SetPrg8(Slot * 2 + 1, Bank * 2 + 1);
End;

Procedure SetPrg32(Bank : LongInt); Register;
Begin
  SetPrg16(0, Bank * 2);
  SetPrg16(1, Bank * 2 + 1);
End;

Procedure SetChr1(Slot, Bank : LongInt); Register;
Begin
  If ChrBanks1 <= 0 Then Exit;
  Bank := Bank Mod ChrBanks1;
  If Bank < 0 Then Bank := Bank + ChrBanks1;
  ChrMap[Slot And 7] := Bank * $400;
End;

Procedure SetChr4(Slot, Bank : LongInt); Register;
Var I : LongInt;
Begin
  For I := 0 To 3 Do SetChr1(Slot * 4 + I, Bank * 4 + I);
End;

Procedure SetChr8(Bank : LongInt); Register;
Var I : LongInt;
Begin
  For I := 0 To 7 Do SetChr1(I, Bank * 8 + I);
End;

{ 0 horizontal, 1 vertical, 2 ecran A, 3 ecran B, 4 quatre ecrans }
Procedure SetMirror(M : LongInt); Register;
Begin
  Case M Of
    0 : Begin NtMap[0] := 0; NtMap[1] := 0; NtMap[2] := $400; NtMap[3] := $400; End;
    1 : Begin NtMap[0] := 0; NtMap[1] := $400; NtMap[2] := 0; NtMap[3] := $400; End;
    2 : Begin NtMap[0] := 0; NtMap[1] := 0; NtMap[2] := 0; NtMap[3] := 0; End;
    3 : Begin NtMap[0] := $400; NtMap[1] := $400; NtMap[2] := $400; NtMap[3] := $400; End;
  Else
    Begin NtMap[0] := 0; NtMap[1] := $400; NtMap[2] := $800; NtMap[3] := $C00; End;
  End;
End;

{ MMC1 : banques d'apres les registres }
Procedure M1Apply;
Var Outer, B : LongInt;
Begin
  Case M1Ctrl And 3 Of
    0 : SetMirror(2);
    1 : SetMirror(3);
    2 : SetMirror(1);
    3 : SetMirror(0);
  End;
  { SUROM (512 Ko) : le bit 4 du registre CHR choisit la moitie }
  Outer := 0;
  If PrgSize > 262144 Then Outer := M1Chr0 And $10;
  B := M1Prg And $0F;
  Case (M1Ctrl Shr 2) And 3 Of
    0, 1 : SetPrg32((Outer + (B And $0E)) Shr 1);
    2 : Begin SetPrg16(0, Outer); SetPrg16(1, Outer + B); End;
    3 : Begin SetPrg16(0, Outer + B); SetPrg16(1, Outer + $0F); End;
  End;
  If (M1Ctrl And $10) = 0 Then
  Begin
    SetChr4(0, M1Chr0 And $1E);
    SetChr4(1, (M1Chr0 And $1E) + 1);
  End
  Else
  Begin
    SetChr4(0, M1Chr0);
    SetChr4(1, M1Chr1);
  End;
  SramOn := True;
End;

{ MMC3 : banques d'apres les registres }
Procedure M3Apply;
Begin
  If (M3Sel And $40) = 0 Then
  Begin
    SetPrg8(0, M3R[6]); SetPrg8(2, -2);
  End
  Else
  Begin
    SetPrg8(0, -2); SetPrg8(2, M3R[6]);
  End;
  SetPrg8(1, M3R[7]);
  SetPrg8(3, -1);
  If (M3Sel And $80) = 0 Then
  Begin
    SetChr1(0, M3R[0] And $FE); SetChr1(1, M3R[0] Or 1);
    SetChr1(2, M3R[1] And $FE); SetChr1(3, M3R[1] Or 1);
    SetChr1(4, M3R[2]); SetChr1(5, M3R[3]); SetChr1(6, M3R[4]); SetChr1(7, M3R[5]);
  End
  Else
  Begin
    SetChr1(4, M3R[0] And $FE); SetChr1(5, M3R[0] Or 1);
    SetChr1(6, M3R[1] And $FE); SetChr1(7, M3R[1] Or 1);
    SetChr1(0, M3R[2]); SetChr1(1, M3R[3]); SetChr1(2, M3R[4]); SetChr1(3, M3R[5]);
  End;
End;

{ ecriture dans l'espace de la cartouche ($8000-$FFFF ; $6000-$7FFF
  pour le BNROM/NINA) }
Procedure MapWrite(A, V : LongInt); Register;
Begin
  Case Mapper Of
    1 :
      If (V And $80) <> 0 Then
      Begin
        M1Sh := 0; M1Cnt := 0;
        M1Ctrl := M1Ctrl Or $0C;
        M1Apply;
      End
      Else
      Begin
        M1Sh := M1Sh Or ((V And 1) Shl M1Cnt);
        Inc(M1Cnt);
        If M1Cnt = 5 Then
        Begin
          Case (A Shr 13) And 3 Of
            0 : M1Ctrl := M1Sh;
            1 : M1Chr0 := M1Sh;
            2 : M1Chr1 := M1Sh;
            3 : M1Prg := M1Sh;
          End;
          M1Sh := 0; M1Cnt := 0;
          M1Apply;
        End;
      End;
    2 : Begin MReg := V; SetPrg16(0, V); End;
    3 : Begin MReg := V; SetChr8(V); End;
    4 :
      Case ((A Shr 12) And 6) Or (A And 1) Of
        0 : Begin M3Sel := V; M3Apply; End;
        1 : Begin M3R[M3Sel And 7] := V; M3Apply; End;
        2 : If Mirroring <> 4 Then
            Begin
              If (V And 1) = 0 Then SetMirror(1) Else SetMirror(0);
              MReg := V;
            End;
        3 : Begin SramOn := (V And $80) <> 0; SramWr := (V And $40) = 0; End;
        4 : M3Latch := V;
        5 : Begin M3Count := 0; M3Reload := 1; End;
        6 : Begin M3IrqOn := 0; IrqLine := IrqLine And Not 4; End;
        7 : M3IrqOn := 1;
      End;
    7 :
      Begin
        MReg := V;
        SetPrg32(V And 15);
        If (V And $10) <> 0 Then SetMirror(3) Else SetMirror(2);
      End;
    11 : Begin MReg := V; SetPrg32(V And 3); SetChr8(V Shr 4); End;
    34 :
      If A >= $8000 Then
      Begin
        MReg := V;
        SetPrg32(V);
      End
      Else If ChrSize > 8192 Then
      Begin
        { NINA-001 }
        If A = $7FFD Then SetPrg32(V And 1)
        Else If A = $7FFE Then SetChr4(0, V And 15)
        Else If A = $7FFF Then SetChr4(1, V And 15);
      End;
    66 : Begin MReg := V; SetPrg32((V Shr 4) And 3); SetChr8(V And 3); End;
    71 :
      If A >= $C000 Then
      Begin
        MReg := V;
        SetPrg16(0, V);
      End
      Else If (A >= $9000) And (A < $A000) Then
      Begin
        If (V And $10) <> 0 Then SetMirror(3) Else SetMirror(2);
      End;
  End;
End;

{ MMC3 : compteur de lignes (front montant de A12, une fois par ligne
  quand le rendu est actif) }
Procedure M3Clock;
Begin
  If (M3Count = 0) Or (M3Reload <> 0) Then
  Begin
    M3Count := M3Latch;
    M3Reload := 0;
  End
  Else Dec(M3Count);
  If (M3Count = 0) And (M3IrqOn <> 0) Then IrqLine := IrqLine Or 4;
End;

Function MapperName(M : LongInt) : String;
Begin
  Case M Of
    0 : MapperName := 'NROM';
    1 : MapperName := 'MMC1 (SxROM)';
    2 : MapperName := 'UxROM';
    3 : MapperName := 'CNROM';
    4 : MapperName := 'MMC3 (TxROM)';
    7 : MapperName := 'AxROM';
    11 : MapperName := 'Color Dreams';
    34 : MapperName := 'BNROM / NINA-001';
    66 : MapperName := 'GxROM';
    71 : MapperName := 'Camerica (BF909x)';
  Else
    MapperName := '';
  End;
End;

Function MapperOk(M : LongInt) : Boolean;
Begin
  MapperOk := MapperName(M) <> '';
End;

Procedure MapperReset;
Var I : LongInt;
Begin
  For I := 0 To 3 Do PrgMap[I] := 0;
  For I := 0 To 7 Do ChrMap[I] := 0;
  SetPrg16(0, 0); SetPrg16(1, -1);
  SetChr8(0);
  SetMirror(Mirroring);
  SramOn := True; SramWr := True;
  MReg := 0;
  M1Sh := 0; M1Cnt := 0; M1Ctrl := $0C; M1Chr0 := 0; M1Chr1 := 0; M1Prg := 0;
  M3Sel := 0; M3Latch := 0; M3Count := 0; M3Reload := 0; M3IrqOn := 0;
  M3R[0] := 0; M3R[1] := 2; M3R[2] := 4; M3R[3] := 5; M3R[4] := 6; M3R[5] := 7; M3R[6] := 0; M3R[7] := 1;
  Case Mapper Of
    1 : M1Apply;
    4 : M3Apply;
    7, 11, 34, 66 : SetPrg32(0);
  End;
  If Mapper = 7 Then SetMirror(2);
End;

{ ==================================================================== }
{ PPU                                                                   }
{ ==================================================================== }

Function ChrRd(A : LongInt) : LongInt; Register;
Begin
  ChrRd := ChrMem^[ChrMap[(A Shr 10) And 7] + (A And $3FF)];
End;

Function PalIdx(A : LongInt) : LongInt; Register;
Begin
  A := A And $1F;
  If (A And $13) = $10 Then A := A And $0F;
  PalIdx := A;
End;

Function VramRd(A : LongInt) : LongInt; Register;
Begin
  A := A And $3FFF;
  If A < $2000 Then VramRd := ChrMem^[ChrMap[A Shr 10] + (A And $3FF)]
  Else If A < $3F00 Then VramRd := Vram[NtMap[(A Shr 10) And 3] + (A And $3FF)]
  Else VramRd := PalRam[PalIdx(A)];
End;

Procedure VramWr(A, V : LongInt); Register;
Begin
  A := A And $3FFF;
  If A < $2000 Then
  Begin
    If ChrRam Then ChrMem^[ChrMap[A Shr 10] + (A And $3FF)] := V;
  End
  Else If A < $3F00 Then Vram[NtMap[(A Shr 10) And 3] + (A And $3FF)] := V
  Else PalRam[PalIdx(A)] := V And $3F;
End;

{ MMC3 : front montant de la ligne A12 du bus du PPU hors du rendu
  (acces par $2006 et $2007) }
Procedure PpuA12;
Var B : LongInt;
Begin
  B := VAddr And $1000;
  If (B <> 0) And (LastA12 = 0) And (Mapper = 4) Then M3Clock;
  LastA12 := B;
End;

Function PpuRead(R : LongInt) : LongInt; Register;
Var V : LongInt;
Begin
  Case R Of
    2 :
      Begin
        V := (PpuStatus And $E0) Or (PpuBus And $1F);
        PpuStatus := PpuStatus And $7F;
        WLatch := 0;
        PpuBus := V;
      End;
    4 :
      Begin
        V := Oam[OamAddr];
        If (OamAddr And 3) = 2 Then V := V And $E3;
        PpuBus := V;
      End;
    7 :
      Begin
        If (VAddr And $3FFF) < $3F00 Then
        Begin
          V := ReadBuf;
          ReadBuf := VramRd(VAddr);
        End
        Else
        Begin
          V := (PalRam[PalIdx(VAddr)] And $3F) Or (PpuBus And $C0);
          ReadBuf := VramRd(VAddr - $1000);
        End;
        If (PpuCtrl And 4) <> 0 Then VAddr := (VAddr + 32) And $7FFF
        Else VAddr := (VAddr + 1) And $7FFF;
        PpuBus := V;
        PpuA12;
      End;
  Else
    V := PpuBus;
  End;
  PpuRead := V;
End;

Procedure PpuWrite(R, V : LongInt); Register;
Begin
  PpuBus := V;
  Case R Of
    0 :
      Begin
        If ((V And $80) <> 0) And ((PpuCtrl And $80) = 0) And ((PpuStatus And $80) <> 0) Then NmiPend := True;
        PpuCtrl := V;
        TAddr := (TAddr And $F3FF) Or ((V And 3) Shl 10);
      End;
    1 : PpuMask := V;
    3 : OamAddr := V;
    4 :
      Begin
        Oam[OamAddr] := V;
        OamDirty := True;
        OamAddr := (OamAddr + 1) And $FF;
      End;
    5 :
      If WLatch = 0 Then
      Begin
        TAddr := (TAddr And $7FE0) Or (V Shr 3);
        FineX := V And 7;
        WLatch := 1;
      End
      Else
      Begin
        TAddr := (TAddr And $0C1F) Or ((V And 7) Shl 12) Or ((V And $F8) Shl 2);
        WLatch := 0;
      End;
    6 :
      If WLatch = 0 Then
      Begin
        TAddr := (TAddr And $00FF) Or ((V And $3F) Shl 8);
        WLatch := 1;
      End
      Else
      Begin
        TAddr := (TAddr And $7F00) Or V;
        VAddr := TAddr;
        WLatch := 0;
        PpuA12;
      End;
    7 :
      Begin
        VramWr(VAddr, V);
        If (PpuCtrl And 4) <> 0 Then VAddr := (VAddr + 32) And $7FFF
        Else VAddr := (VAddr + 1) And $7FFF;
        PpuA12;
      End;
  End;
End;

Procedure InitInter;
Var I, K, V, P, L, H, Px : LongInt;
Begin
  For I := 0 To 255 Do
  Begin
    V := 0;
    For K := 0 To 7 Do
      If (I And (1 Shl K)) <> 0 Then V := V Or (1 Shl (K * 2));
    Inter[I] := V;
    { bits inverses : un sprite retourne horizontalement se dessine comme
      un sprite droit dont les deux octets du motif sont inverses }
    V := 0;
    For K := 0 To 7 Do
      If (I And (1 Shl K)) <> 0 Then V := V Or (1 Shl (7 - K));
    RevTab[I] := V;
  End;
  { quatre points du fond : palette P, quartets L (plan 0) et H (plan 1) ;
    octet K = point K (de gauche a droite), 0 si le point est transparent,
    sinon P * 4 + couleur (comme Pal Or Px de RenderLine) }
  For P := 0 To 3 Do
    For L := 0 To 15 Do
      For H := 0 To 15 Do
      Begin
        V := 0;
        For K := 0 To 3 Do
        Begin
          Px := ((L Shr (3 - K)) And 1) Or (((H Shr (3 - K)) And 1) Shl 1);
          If Px <> 0 Then V := V Or ((P * 4 + Px) Shl (K * 8));
        End;
        BgTab[P * 256 + L * 16 + H] := V;
      End;
End;

{ couleurs du fond : BgCol est BgTab ou chaque indice est remplace par
  sa couleur PalRam ; refait quand une des 16 couleurs du fond change
  (copie PalSnap comparee a chaque ligne) }
Procedure BgColMake;
Var I, V : LongInt;
Begin
  For I := 0 To 1023 Do
  Begin
    V := BgTab[I];
    BgCol[I] := PalRam[V And $FF] Or (PalRam[(V Shr 8) And $FF] Shl 8) Or
                (PalRam[(V Shr 16) And $FF] Shl 16) Or (PalRam[(V Shr 24) And $FF] Shl 24);
  End;
  For I := 0 To 15 Do PalSnap[I] := PalRam[I];
End;

{ fond d'une ligne (33 tuiles, decalage fin compris), quatre points par
  ecriture : couleurs dans FrameBuf a partir de Base (les tuiles 0 et 32,
  a moitie visibles, passent par LineCol) et, si NeedBg <> 0 (sprites sur
  la ligne), indices dans LineBg[8..271] pour la priorite des sprites.
  La tuile et sa moitie haute (B + 8) sont dans la meme banque de 1 Ko :
  un seul ChrMap par tuile ; l'octet d'attribut ne change que toutes les
  quatre tuiles et la table de noms au passage d'un ecran a l'autre. Le
  long de la ligne, seuls changent X grossier (bits 0-4 de v) et l'ecran
  (bit 10) : Y fin, la rangee des attributs et la moitie haute ou basse
  de l'octet d'attribut sont calcules une fois. }
Procedure BgRender(Base, NeedBg : LongInt); Register;
Var V, X, T, Nt, B, Pal, Lo, Hi, FY, At, K, K2, D, AtSh, AtRow : LongInt;
Begin
  V := VAddr;
  FY := ((PpuCtrl And $10) Shl 8) + ((V Shr 12) And 7);
  AtSh := (V Shr 4) And 4;
  AtRow := $3C0 + ((V Shr 4) And $38);
  X := 8 - FineX;
  D := Base - 8;
  Nt := NtMap[(V Shr 10) And 3];
  At := Vram[Nt + AtRow + ((V Shr 2) And 7)] Shr AtSh;
  For T := 0 To 32 Do
  Begin
    B := FY + (Vram[Nt + (V And $3FF)] Shl 4);
    Pal := ((At Shr (V And 2)) And 3) Shl 8;
    B := ChrMap[B Shr 10] + (B And $3FF);
    Lo := ChrMem^[B];
    Hi := ChrMem^[B + 8];
    K := Pal + (Lo And $F0) + (Hi Shr 4);
    K2 := Pal + ((Lo And $0F) Shl 4) + (Hi And $0F);
    If NeedBg <> 0 Then
    Begin
      PLong(@LineBg[X])^ := BgTab[K];
      PLong(@LineBg[X + 4])^ := BgTab[K2];
    End;
    If (T <> 0) And (T <> 32) Then
    Begin
      PLong(@FrameBuf[D + X])^ := BgCol[K];
      PLong(@FrameBuf[D + X + 4])^ := BgCol[K2];
    End
    Else
    Begin
      PLong(@LineCol[X])^ := BgCol[K];
      PLong(@LineCol[X + 4])^ := BgCol[K2];
    End;
    Inc(X, 8);
    If (V And $1F) = 31 Then
    Begin
      V := (V And $7FE0) Xor $400;
      Nt := NtMap[(V Shr 10) And 3];
      At := Vram[Nt + AtRow + ((V Shr 2) And 7)] Shr AtSh;
    End
    Else
    Begin
      Inc(V);
      If (V And 3) = 0 Then At := Vram[Nt + AtRow + ((V Shr 2) And 7)] Shr AtSh;
    End;
  End;
End;

{ listes des sprites de chaque ligne (dans l'ordre de Oam), refaites
  quand Oam ou la hauteur des sprites change (OamDirty) : le sprite I
  est sur la ligne Y si Y - 1 - Oam[I * 4] est dans 0..H-1 }
Procedure SprLists(H : LongInt);
Var I, Y, E : LongInt;
Begin
  FillChar(SprCnt, SizeOf(SprCnt), 0);
  For I := 0 To 63 Do
  Begin
    Y := Oam[I * 4] + 1;
    E := Y + H - 1;
    If E > 239 Then E := 239;
    While Y <= E Do
    Begin
      SprIdx[Y * 64 + SprCnt[Y]] := I;
      Inc(SprCnt[Y]);
      Inc(Y);
    End;
  End;
  SprListH := H;
  OamDirty := False;
End;

{ listes a jour pour la hauteur des sprites de PpuCtrl }
Procedure SprCheck;
Var H : LongInt;
Begin
  If (PpuCtrl And $20) <> 0 Then H := 16 Else H := 8;
  If OamDirty Or (H <> SprListH) Then SprLists(H);
End;

{ huit points d'un sprite (plans Lo et Hi, bit 7 a gauche) a partir du
  point X de LineSp ; un point deja pris par un sprite precedent reste }
Procedure SprPix(X, Lo, Hi : LongInt); Register;
Var T, Px : LongInt;
Begin
  For T := 0 To 7 Do
  Begin
    Px := ((Lo Shr 7) And 1) Or ((Hi Shr 6) And 2);
    Lo := Lo Shl 1;
    Hi := Hi Shl 1;
    If Px <> 0 Then
      If X < 256 Then
        If LineSp[X] = 0 Then LineSp[X] := SprPal Or Px;
    Inc(X);
  End;
End;

{ sprites de la ligne Y dans LineSp (par les listes de SprLists) ;
  SpMin..SpMax : points ou un sprite a pu etre dessine (LineSp vaut 0
  ailleurs) }
Procedure SprRender(Y : LongInt; SpOn : Boolean);
Var H, N, J, I, Row, Tile, Attr, SX, Base, Lo, Hi : LongInt;
Begin
  H := SprListH;
  N := 0;
  For J := 0 To SprCnt[Y] - 1 Do
  Begin
    I := SprIdx[Y * 64 + J];
    If N = 8 Then
    Begin
      PpuStatus := PpuStatus Or $20;
      Exit;
    End;
    Inc(N);
    Row := Y - Oam[I * 4] - 1;
    Tile := Oam[I * 4 + 1];
    Attr := Oam[I * 4 + 2];
    SX := Oam[I * 4 + 3];
    If (Attr And $80) <> 0 Then Row := H - 1 - Row;
    If H = 16 Then
    Begin
      Base := (Tile And 1) * $1000 + (Tile And $FE) * 16;
      If Row >= 8 Then Base := Base + 16 + (Row - 8) Else Base := Base + Row;
    End
    Else Base := ((PpuCtrl And 8) Shl 9) + Tile * 16 + Row;
    Base := ChrMap[Base Shr 10] + (Base And $3FF);
    Lo := ChrMem^[Base];
    Hi := ChrMem^[Base + 8];
    If ((Lo Or Hi) <> 0) And SpOn Then
    Begin
      SprPal := $10 Or ((Attr And 3) Shl 2);
      If (Attr And $20) <> 0 Then SprPal := SprPal Or $40;
      If I = 0 Then SprPal := SprPal Or $80;
      If (Attr And $40) <> 0 Then
      Begin
        Lo := RevTab[Lo];
        Hi := RevTab[Hi];
      End;
      SprPix(SX, Lo, Hi);
      If SX < SpMin Then SpMin := SX;
      If SX + 7 > SpMax Then SpMax := SX + 7;
    End;
  End;
End;

{ dessin d'une ligne visible Y d'apres v (VAddr) au debut de la ligne ;
  rend dans Spr0Cyc le point (0-255) du contact du sprite 0 ou -1.
  Les valeurs du fond dans LineBg sont 0 (transparent) ou palette * 4 +
  couleur (1 a 3) : un point sans sprite est PalRam[LineBg] ; seuls les
  points SpMin..SpMax passent par la priorite des sprites. }
Procedure RenderLine(Y : LongInt);
Var X, B, Px, Base, Hit, NeedBg : LongInt; BgOn, SpOn : Boolean;
Begin
  Hit := -1;
  BgOn := (PpuMask And 8) <> 0;
  SpOn := (PpuMask And 16) <> 0;
  Base := Y * 256;
  SprCheck;
  { LineBg ne sert qu'aux points des sprites }
  If SpOn And (SprCnt[Y] <> 0) Then NeedBg := 1 Else NeedBg := 0;
  { --- fond (couleurs directement dans FrameBuf) --- }
  If BgOn Then
  Begin
    If (PLong(@PalSnap[0])^ <> PLong(@PalRam[0])^) Or (PLong(@PalSnap[4])^ <> PLong(@PalRam[4])^) Or
       (PLong(@PalSnap[8])^ <> PLong(@PalRam[8])^) Or (PLong(@PalSnap[12])^ <> PLong(@PalRam[12])^) Then BgColMake;
    BgRender(Base, NeedBg);
    { bouts visibles des tuiles 0 (8 - x fin points) et 32 (x fin points) }
    For X := 8 To 15 - FineX Do FrameBuf[Base + X - 8] := LineCol[X];
    For X := 264 - FineX To 263 Do FrameBuf[Base + X - 8] := LineCol[X];
    If (PpuMask And 2) = 0 Then
    Begin
      PLong(@LineBg[8])^ := 0;
      PLong(@LineBg[12])^ := 0;
      FillChar(FrameBuf[Base], 8, PalRam[0]);
    End;
  End
  Else
  Begin
    If NeedBg <> 0 Then FillChar(LineBg[8], 256, 0);
    FillChar(FrameBuf[Base], 256, PalRam[0]);
  End;
  { --- sprites --- }
  SpMin := 256; SpMax := -1;
  SprRender(Y, SpOn);
  If SpMax > 255 Then SpMax := 255;
  If (SpMin <= SpMax) And ((PpuMask And 4) = 0) Then
    For X := 0 To 7 Do LineSp[X] := 0;
  { --- sprites devant ou derriere le fond --- }
  If SpMin <= SpMax Then
    For X := SpMin To SpMax Do
    Begin
      Px := LineSp[X];
      If Px <> 0 Then
      Begin
        B := LineBg[X + 8];
        If ((Px And $80) <> 0) And ((B And 3) <> 0) And BgOn And (X < 255) And (Hit < 0) Then Hit := X;
        If ((Px And 3) <> 0) And (((Px And $40) = 0) Or ((B And 3) = 0)) Then FrameBuf[Base + X] := PalRam[Px And $1F];
        LineSp[X] := 0;
      End;
    End;
  If (PpuMask And 1) <> 0 Then
    For X := 0 To 255 Do FrameBuf[Base + X] := FrameBuf[Base + X] And $30;
  Spr0Cyc := Hit;
End;

{ fin de ligne visible : Y fin + 1, X recharge depuis t }
Procedure PpuEndLine;
Var Fy, Cy : LongInt;
Begin
  If (VAddr And $7000) <> $7000 Then Inc(VAddr, $1000)
  Else
  Begin
    VAddr := VAddr And $0FFF;
    Cy := (VAddr Shr 5) And 31;
    If Cy = 29 Then
    Begin
      Cy := 0;
      VAddr := VAddr Xor $800;
    End
    Else If Cy = 31 Then Cy := 0
    Else Inc(Cy);
    VAddr := (VAddr And $7C1F) Or (Cy Shl 5);
  End;
  Fy := 0;
  VAddr := (VAddr And $7BE0) Or (TAddr And $041F) Or Fy;
End;

{ ==================================================================== }
{ APU                                                                   }
{ ==================================================================== }

Procedure ApuInitMix;
Var I : LongInt; R : Real;
Begin
  PulseMix[0] := 0;
  For I := 1 To 31 Do
  Begin
    R := 95.52 / (8128.0 / I + 100.0);
    PulseMix[I] := Round(R * 52000.0);
  End;
  TndMix[0] := 0;
  For I := 1 To 203 Do
  Begin
    R := 163.67 / (24329.0 / I + 100.0);
    TndMix[I] := Round(R * 52000.0);
  End;
End;

Function SweepMute(C : LongInt) : Boolean; Register;
Var T : LongInt;
Begin
  If PPer[C] < 8 Then
  Begin
    SweepMute := True;
    Exit;
  End;
  T := PPer[C] Shr PSwSh[C];
  If PSwNeg[C] = 0 Then SweepMute := PPer[C] + T > $7FF Else SweepMute := False;
End;

{ quart de trame : enveloppes et compteur lineaire }
Procedure ApuQuarter;
Var C : LongInt;
Begin
  For C := 0 To 1 Do
    If PEnvStart[C] <> 0 Then
    Begin
      PEnvStart[C] := 0; PEnvDec[C] := 15; PEnvDiv[C] := PVol[C];
    End
    Else If PEnvDiv[C] = 0 Then
    Begin
      PEnvDiv[C] := PVol[C];
      If PEnvDec[C] > 0 Then Dec(PEnvDec[C])
      Else If PLoop[C] <> 0 Then PEnvDec[C] := 15;
    End
    Else Dec(PEnvDiv[C]);
  If NEnvStart <> 0 Then
  Begin
    NEnvStart := 0; NEnvDec := 15; NEnvDiv := NVol;
  End
  Else If NEnvDiv = 0 Then
  Begin
    NEnvDiv := NVol;
    If NEnvDec > 0 Then Dec(NEnvDec)
    Else If NLoop <> 0 Then NEnvDec := 15;
  End
  Else Dec(NEnvDiv);
  If TLinFlag <> 0 Then TLin := TLinRel
  Else If TLin > 0 Then Dec(TLin);
  If (TCtl And $80) = 0 Then TLinFlag := 0;
End;

{ demi-trame : longueurs et balayages }
Procedure ApuHalf;
Var C, T : LongInt;
Begin
  For C := 0 To 1 Do
  Begin
    If (PLoop[C] = 0) And (PLen[C] > 0) Then Dec(PLen[C]);
    If (PSwDiv[C] = 0) And (PSwOn[C] <> 0) And (PSwSh[C] > 0) And Not SweepMute(C) Then
    Begin
      T := PPer[C] Shr PSwSh[C];
      If PSwNeg[C] <> 0 Then
      Begin
        T := PPer[C] - T;
        If C = 0 Then Dec(T);
        If T < 0 Then T := 0;
      End
      Else T := PPer[C] + T;
      PPer[C] := T;
    End;
    If (PSwDiv[C] = 0) Or (PSwRel[C] <> 0) Then
    Begin
      PSwDiv[C] := PSwPer[C];
      PSwRel[C] := 0;
    End
    Else Dec(PSwDiv[C]);
  End;
  If ((TCtl And $80) = 0) And (TLen > 0) Then Dec(TLen);
  If (NLoop = 0) And (NLen > 0) Then Dec(NLen);
End;

{ DMC : octet suivant de l'echantillon }
Procedure DmcFetch;
Begin
  If (DBufFull = 0) And (DLeft > 0) Then
  Begin
    DBuf := Rd(DAddr);
    DBufFull := 1;
    Inc(Cyc, 3);
    If DAddr = $FFFF Then DAddr := $8000 Else Inc(DAddr);
    Dec(DLeft);
    If DLeft = 0 Then
    Begin
      If DLoop <> 0 Then
      Begin
        DAddr := DAddr0; DLeft := DLen0;
      End
      Else If DIrqOn <> 0 Then IrqLine := IrqLine Or 2;
    End;
  End;
End;

{ avance des canaux de N cycles du processeur }
Procedure ApuChannels(N : LongInt); Register;
Var P, K, B : LongInt;
Begin
  For K := 0 To 1 Do
    If PPer[K] >= 8 Then
    Begin
      P := (PPer[K] + 1) * 2;
      Inc(PPos[K], N);
      If PPos[K] >= P Then
      Begin
        PSeq[K] := (PSeq[K] + PPos[K] Div P) And 7;
        PPos[K] := PPos[K] Mod P;
      End;
    End;
  If (TPer >= 2) And (TLin > 0) And (TLen > 0) Then
  Begin
    P := TPer + 1;
    Inc(TPos, N);
    If TPos >= P Then
    Begin
      TSeq := (TSeq + TPos Div P) And 31;
      TPos := TPos Mod P;
    End;
  End;
  P := NoiseTab[NPer];
  Inc(NPos, N);
  While NPos >= P Do
  Begin
    Dec(NPos, P);
    If NMode <> 0 Then B := (NLfsr Xor (NLfsr Shr 6)) And 1
    Else B := (NLfsr Xor (NLfsr Shr 1)) And 1;
    NLfsr := (NLfsr Shr 1) Or (B Shl 14);
  End;
  P := DmcTab[DPer];
  Inc(DPos, N);
  While DPos >= P Do
  Begin
    Dec(DPos, P);
    If DSilent = 0 Then
    Begin
      If (DShift And 1) <> 0 Then
      Begin
        If DLevel <= 125 Then Inc(DLevel, 2);
      End
      Else If DLevel >= 2 Then Dec(DLevel, 2);
    End;
    DShift := DShift Shr 1;
    Dec(DBits);
    If DBits <= 0 Then
    Begin
      DBits := 8;
      If DBufFull <> 0 Then
      Begin
        DSilent := 0;
        DShift := DBuf;
        DBufFull := 0;
        DmcFetch;
      End
      Else DSilent := 1;
    End;
  End;
End;

{ niveau de sortie mixe (sans le filtre) }
Function ApuOut : LongInt;
Var P0, P1, T, Nz, V : LongInt;
Begin
  P0 := 0; P1 := 0; T := 0; Nz := 0;
  If (PLen[0] > 0) And Not SweepMute(0) And (DutyTab[PDuty[0] * 8 + PSeq[0]] <> 0) And ((ChanMask And 1) <> 0) Then
    If PConst[0] <> 0 Then P0 := PVol[0] Else P0 := PEnvDec[0];
  If (PLen[1] > 0) And Not SweepMute(1) And (DutyTab[PDuty[1] * 8 + PSeq[1]] <> 0) And ((ChanMask And 2) <> 0) Then
    If PConst[1] <> 0 Then P1 := PVol[1] Else P1 := PEnvDec[1];
  If (ChanMask And 4) <> 0 Then T := TriTab[TSeq];
  If (NLen > 0) And ((NLfsr And 1) = 0) And ((ChanMask And 8) <> 0) Then
    If NConst <> 0 Then Nz := NVol Else Nz := NEnvDec;
  V := 0;
  If (ChanMask And 16) <> 0 Then V := DLevel;
  ApuOut := PulseMix[P0 + P1] + TndMix[3 * T + 2 * Nz + V];
End;

{ prochain evenement du compteur de trames (cycles depuis sa remise a
  zero ; mode 0 : 7458, 14914, 22372, 29829 (IRQ), 29830 (fin) ; mode
  1 : 7458, 14914, 22372, 37282 (fin)) }
Function FcNext : LongInt;
Begin
  If (FcLast <> 0) And (FcCyc < 1) Then FcNext := 1
  Else If FcCyc < 7458 Then FcNext := 7458
  Else If FcCyc < 14914 Then FcNext := 14914
  Else If FcCyc < 22372 Then FcNext := 22372
  Else If FcMode = 0 Then
  Begin
    If FcCyc < 29829 Then FcNext := 29829 Else FcNext := 29830;
  End
  Else FcNext := 37282;
End;

Procedure FcIrqSet;
Begin
  If FcIrqOff = 0 Then
  Begin
    FcIrq := 1;
    IrqLine := IrqLine Or 1;
  End;
End;

Procedure FcEvent;
Begin
  Case FcCyc Of
    1 :
      Begin
        { le drapeau est leve trois cycles de suite (29829 a 29831) }
        If FcLast <> 0 Then FcIrqSet;
        FcLast := 0;
      End;
    7458, 22372 : ApuQuarter;
    14914 : Begin ApuQuarter; ApuHalf; End;
    29829 : If FcMode = 0 Then FcIrqSet;
    29830 :
      If FcMode = 0 Then
      Begin
        ApuQuarter; ApuHalf;
        FcIrqSet;
        FcCyc := 0;
        FcLast := 1;
      End;
    37282 :
      Begin
        ApuQuarter; ApuHalf;
        FcCyc := 0;
      End;
  End;
End;

{ un echantillon de sortie (moyenne de deux sous-echantillons) }
Procedure ApuSample;
Var S : LongInt;
Begin
  Inc(MixAcc, ApuOut);
  Inc(MixN);
  If MixN < 2 Then Exit;
  S := MixAcc Shr 1;
  MixAcc := 0; MixN := 0;
  { filtre passe-haut (retire la composante continue) }
  HpY := S - HpX + ((HpY * 32604) Div 32768);
  If HpY > 65535 Then HpY := 65535;
  If HpY < -65535 Then HpY := -65535;
  HpX := S;
  S := (HpY * AudVol) Div 100;
  If S > 32767 Then S := 32767;
  If S < -32768 Then S := -32768;
  If AudN < 4096 Then
  Begin
    AudBuf[AudN] := S;
    Inc(AudN);
  End;
End;

{ avancer l'APU jusqu'au cycle Til de l'image, en s'arretant exactement
  aux evenements du compteur de trames et aux sous-echantillons (deux
  par echantillon de sortie) }
Procedure ApuRun(Til : LongInt); Register;
Var N, E, Ev : LongInt;
Begin
  While ApuCyc < Til Do
  Begin
    N := Til - ApuCyc;
    Ev := FcNext;
    E := Ev - FcCyc;
    If E < N Then N := E;
    E := SampAt - ApuCyc;
    If E < N Then N := E;
    If N > 0 Then
    Begin
      ApuChannels(N);
      Inc(ApuCyc, N);
      Inc(FcCyc, N);
    End;
    If FcCyc = Ev Then FcEvent;
    If ApuCyc >= SampAt Then
    Begin
      ApuFrac := ApuFrac + ApuStep;
      SampAt := SampAt + (ApuFrac Shr 16);
      ApuFrac := ApuFrac And $FFFF;
      If AudOn Then ApuSample;
    End;
  End;
End;

Procedure ApuWrite(A, V : LongInt); Register;
Var C : LongInt;
Begin
  ApuRun(Cyc);
  If A <= $4007 Then
  Begin
    C := (A Shr 2) And 1;
    Case A And 3 Of
      0 :
        Begin
          PDuty[C] := V Shr 6;
          PLoop[C] := (V Shr 5) And 1;
          PConst[C] := (V Shr 4) And 1;
          PVol[C] := V And 15;
        End;
      1 :
        Begin
          PSwOn[C] := V Shr 7;
          PSwPer[C] := (V Shr 4) And 7;
          PSwNeg[C] := (V Shr 3) And 1;
          PSwSh[C] := V And 7;
          PSwRel[C] := 1;
        End;
      2 : PPer[C] := (PPer[C] And $700) Or V;
      3 :
        Begin
          PPer[C] := (PPer[C] And $FF) Or ((V And 7) Shl 8);
          If PEn[C] <> 0 Then PLen[C] := LenTab[V Shr 3];
          PSeq[C] := 0;
          PEnvStart[C] := 1;
        End;
    End;
  End
  Else
    Case A Of
      $4008 : Begin TCtl := V; TLinRel := V And $7F; End;
      $400A : TPer := (TPer And $700) Or V;
      $400B :
        Begin
          TPer := (TPer And $FF) Or ((V And 7) Shl 8);
          If TEn <> 0 Then TLen := LenTab[V Shr 3];
          TLinFlag := 1;
        End;
      $400C :
        Begin
          NLoop := (V Shr 5) And 1;
          NConst := (V Shr 4) And 1;
          NVol := V And 15;
        End;
      $400E : Begin NMode := (V Shr 7) And 1; NPer := V And 15; End;
      $400F :
        Begin
          If NEn <> 0 Then NLen := LenTab[V Shr 3];
          NEnvStart := 1;
        End;
      $4010 :
        Begin
          DIrqOn := V Shr 7;
          DLoop := (V Shr 6) And 1;
          DPer := V And 15;
          If DIrqOn = 0 Then IrqLine := IrqLine And Not 2;
        End;
      $4011 : DLevel := V And $7F;
      $4012 : DAddr0 := $C000 + V * 64;
      $4013 : DLen0 := V * 16 + 1;
      $4015 :
        Begin
          PEn[0] := V And 1; PEn[1] := (V Shr 1) And 1;
          TEn := (V Shr 2) And 1; NEn := (V Shr 3) And 1;
          If PEn[0] = 0 Then PLen[0] := 0;
          If PEn[1] = 0 Then PLen[1] := 0;
          If TEn = 0 Then TLen := 0;
          If NEn = 0 Then NLen := 0;
          IrqLine := IrqLine And Not 2;
          If (V And $10) = 0 Then DLeft := 0
          Else If DLeft = 0 Then
          Begin
            DAddr := DAddr0; DLeft := DLen0;
            DmcFetch;
          End;
        End;
      $4017 :
        Begin
          FcMode := V Shr 7;
          FcIrqOff := (V Shr 6) And 1;
          If FcIrqOff <> 0 Then
          Begin
            FcIrq := 0;
            IrqLine := IrqLine And Not 1;
          End;
          { remise a zero 3 ou 4 cycles apres l'ecriture (selon la parite
            du cycle) }
          FcCyc := -2 - ((Cyc + CycPar) And 1);
          FcLast := 0;
          If FcMode <> 0 Then
          Begin
            ApuQuarter;
            ApuHalf;
          End;
        End;
    End;
End;

Function ApuStatus : LongInt;
Var V : LongInt;
Begin
  ApuRun(Cyc);
  V := 0;
  If PLen[0] > 0 Then V := V Or 1;
  If PLen[1] > 0 Then V := V Or 2;
  If TLen > 0 Then V := V Or 4;
  If NLen > 0 Then V := V Or 8;
  If DLeft > 0 Then V := V Or 16;
  If FcIrq <> 0 Then V := V Or $40;
  If (IrqLine And 2) <> 0 Then V := V Or $80;
  FcIrq := 0;
  IrqLine := IrqLine And Not 1;
  ApuStatus := V;
End;

Procedure ApuReset;
Var C : LongInt;
Begin
  For C := 0 To 1 Do
  Begin
    PDuty[C] := 0; PVol[C] := 0; PConst[C] := 0; PLoop[C] := 0; PEnvStart[C] := 0; PEnvDiv[C] := 0;
    PEnvDec[C] := 0; PSwOn[C] := 0; PSwPer[C] := 0; PSwNeg[C] := 0; PSwSh[C] := 0; PSwDiv[C] := 0;
    PSwRel[C] := 0; PPer[C] := 0; PPos[C] := 0; PSeq[C] := 0; PLen[C] := 0; PEn[C] := 0;
  End;
  TCtl := 0; TLinRel := 0; TLin := 0; TLinFlag := 0; TPer := 0; TPos := 0; TSeq := 0; TLen := 0; TEn := 0;
  NVol := 0; NConst := 0; NLoop := 0; NEnvStart := 0; NEnvDiv := 0; NEnvDec := 0; NMode := 0; NPer := 0;
  NPos := 0; NLfsr := 1; NLen := 0; NEn := 0;
  DIrqOn := 0; DLoop := 0; DPer := 0; DPos := 0; DLevel := 0; DAddr0 := $C000; DLen0 := 1; DAddr := $C000;
  DLeft := 0; DBuf := 0; DBufFull := 0; DShift := 0; DBits := 8; DSilent := 1;
  FcCyc := 0; FcMode := 0; FcIrqOff := 0; FcIrq := 0; FcLast := 0;
  ApuCyc := 0; ApuFrac := 0; SampAt := 0; ApuPoll := 0;
  MixAcc := 0; MixN := 0; HpX := 0; HpY := 0;
End;

{ ==================================================================== }
{ Entrees et sorties ($4000-$401F)                                      }
{ ==================================================================== }

Procedure IoWrite(A, V : LongInt); Register;
Var I, B : LongInt;
Begin
  If A = $4014 Then
  Begin
    B := V Shl 8;
    For I := 0 To 255 Do Oam[(OamAddr + I) And $FF] := Rd(B + I);
    OamDirty := True;
    Inc(Cyc, 513 + ((Cyc + CycPar) And 1));
  End
  Else If A = $4016 Then
  Begin
    PadStrobe := V And 1;
    If PadStrobe <> 0 Then
    Begin
      PadShift[0] := PadState[0];
      PadShift[1] := PadState[1];
    End;
  End
  Else If A <= $4017 Then ApuWrite(A, V);
End;

Function IoRead(A : LongInt) : LongInt; Register;
Var P, V : LongInt;
Begin
  If A = $4015 Then IoRead := ApuStatus
  Else If (A = $4016) Or (A = $4017) Then
  Begin
    P := A - $4016;
    If PadStrobe <> 0 Then PadShift[P] := PadState[P];
    V := PadShift[P] And 1;
    PadShift[P] := (PadShift[P] Shr 1) Or $80;
    IoRead := V Or $40;
  End
  Else IoRead := A Shr 8;
End;

{ ==================================================================== }
{ Une image complete (262 lignes)                                       }
{ ==================================================================== }

Procedure RunFrame;
Var L, Dot0, Til, Rend : LongInt;
Begin
  AudN := 0;
  For L := 0 To 261 Do
  Begin
    ScanLine := L;
    { MMC3 : point du front de A12 (sprites en $1000 : 260 ; fond en
      $1000 et sprites en $0000 : 324, chargement des tuiles suivantes) }
    If ((PpuCtrl And $20) <> 0) Or ((PpuCtrl And 8) <> 0) Then M3Dot := 260
    Else If (PpuCtrl And $10) <> 0 Then M3Dot := 324
    Else M3Dot := 260;
    Dot0 := L * 341 + DotOfs;
    Rend := PpuMask And $18;
    If L < 240 Then
    Begin
      If Rend <> 0 Then RenderLine(L)
      Else
      Begin
        { rendu coupe : couleur de fond (ou celle que montre v) }
        If (VAddr And $3F00) = $3F00 Then Til := PalRam[PalIdx(VAddr)] Else Til := PalRam[0];
        For Dot0 := 0 To 255 Do FrameBuf[L * 256 + Dot0] := Til;
        Dot0 := L * 341 + DotOfs;
        Spr0Cyc := -1;
      End;
      If Spr0Cyc >= 0 Then
      Begin
        CpuRun((Dot0 + Spr0Cyc + 2) Div 3);
        PpuStatus := PpuStatus Or $40;
      End;
      CpuRun((Dot0 + 257) Div 3);
      If Rend <> 0 Then PpuEndLine;
      If (Rend <> 0) And (Mapper = 4) Then
      Begin
        CpuRun((Dot0 + M3Dot) Div 3);
        M3Clock;
        LastA12 := 0;
      End;
      CpuRun((Dot0 + 341) Div 3);
    End
    Else If L = 241 Then
    Begin
      CpuRun((Dot0 + 1) Div 3);
      PpuStatus := PpuStatus Or $80;
      If (PpuCtrl And $80) <> 0 Then NmiPend := True;
      Emph := PpuMask And $E0;
      CpuRun((Dot0 + 341) Div 3);
    End
    Else If L = 261 Then
    Begin
      CpuRun((Dot0 + 1) Div 3);
      PpuStatus := PpuStatus And $1F;
      Rend := PpuMask And $18;
      If (Rend <> 0) And (Mapper = 4) And (M3Dot < 280) Then
      Begin
        CpuRun((Dot0 + M3Dot) Div 3);
        M3Clock;
        LastA12 := 0;
      End;
      CpuRun((Dot0 + 280) Div 3);
      If Rend <> 0 Then VAddr := (VAddr And $041F) Or (TAddr And $7BE0);
      If (Rend <> 0) And (Mapper = 4) And (M3Dot >= 280) Then
      Begin
        CpuRun((Dot0 + M3Dot) Div 3);
        M3Clock;
        LastA12 := 0;
      End;
      If FrameOdd And (Rend <> 0) Then Til := (Dot0 + 340) Div 3 Else Til := (Dot0 + 341) Div 3;
      CpuRun(Til);
    End
    Else CpuRun((Dot0 + 341) Div 3);
  End;
  { cycles de l'image : 89342 points (89341 une image impaire sur deux
    quand le rendu est actif) }
  If FrameOdd And ((PpuMask And $18) <> 0) Then L := 89341 Else L := 89342;
  L := L + DotOfs;
  Til := L Div 3;
  DotOfs := L Mod 3;
  ApuRun(Til);
  Cyc := Cyc - Til;
  ApuCyc := ApuCyc - Til;
  SampAt := SampAt - Til;
  ApuPoll := ApuPoll - Til;
  CycPar := (CycPar + Til) And 1;
  FrameOdd := Not FrameOdd;
  Inc(FrameNo);
End;

{ ==================================================================== }
{ Mise sous tension, remise a zero, chargement d'une ROM                 }
{ ==================================================================== }

Var
  CrcTab : Array[0..255] Of LongInt;
  RomErr : String;                    { raison d'un echec de chargement }
  RomFile : String;                   { nom complet de la ROM chargee }
  RomPrgK, RomChrK : LongInt;         { tailles en Ko (pour les informations) }
  RomHdr : Array[0..15] Of Byte;

Procedure InitCrc;
Var I, K, C : LongInt;
Begin
  For I := 0 To 255 Do
  Begin
    C := I;
    For K := 0 To 7 Do
      If (C And 1) <> 0 Then C := ((C Shr 1) And $7FFFFFFF) Xor LongInt($EDB88320)
      Else C := (C Shr 1) And $7FFFFFFF;
    CrcTab[I] := C;
  End;
End;

Function CrcAdd(C : LongInt; P : PBytes; N : LongInt) : LongInt; Register;
Var I : LongInt;
Begin
  For I := 0 To N - 1 Do
    C := CrcTab[(C Xor P^[I]) And $FF] Xor ((C Shr 8) And $00FFFFFF);
  CrcAdd := C;
End;

Procedure CpuReset;
Var L : LongInt;
Begin
  L := Rd($FFFC);
  RPC := L Or (Rd($FFFD) Shl 8);
  RS := (RS - 3) And $FF;
  FI := 1;
  CpuJam := False;
  NmiPend := False;
  IrqLine := 0;
  Cyc := 7;
End;

{ remise a zero (bouton RESET) : la memoire est gardee }
Procedure NesReset;
Begin
  PpuCtrl := 0; PpuMask := 0; WLatch := 0; ReadBuf := 0; FineX := 0;
  ApuWrite($4015, 0);
  ApuWrite($4017, 0);
  FcIrq := 0;
  MapperReset;
  CpuReset;
  FrameOdd := False;
  DotOfs := 0;
  ApuCyc := 0; ApuFrac := 0; SampAt := 0; ApuPoll := 0;
End;

{ mise sous tension : memoire effacee }
Procedure NesPower;
Var I : LongInt;
Begin
  For I := 0 To $7FF Do Ram[I] := 0;
  For I := 0 To $FFF Do Vram[I] := 0;
  For I := 0 To 255 Do Oam[I] := 0;
  OamDirty := True;
  For I := 0 To 31 Do PalRam[I] := 0;
  If ChrRam Then
    For I := 0 To ChrSize - 1 Do ChrMem^[I] := 0;
  If Not Battery Then
    For I := 0 To $1FFF Do Sram[I] := 0;
  RA := 0; RX := 0; RY := 0; RS := 0;
  SetP($34);
  PpuStatus := 0; OamAddr := 0; VAddr := 0; TAddr := 0; PpuBus := 0;
  ApuReset;
  PadShift[0] := 0; PadShift[1] := 0; PadStrobe := 0;
  FrameNo := 0;
  RS := 0;
  NesReset;
  RS := $FD;
End;

{ Lecture d'une ROM iNES ou NES 2.0 ; False et RomErr en cas d'echec }
Function LoadRom(Name : String) : Boolean;
Var
  F : File;
  N, PrgN, ChrN, ChrRamSz, I, E, Got : LongInt;
  Ok : Boolean;
Begin
  LoadRom := False;
  RomErr := '';
  FileMode := 0;
  Assign(F, Name);
  Reset(F, 1);
  If IOResult <> 0 Then
  Begin
    RomErr := 'Impossible d''ouvrir le fichier.';
    Exit;
  End;
  Got := 0;
  BlockRead(F, RomHdr, 16, Got);
  If (Got <> 16) Or (RomHdr[0] <> $4E) Or (RomHdr[1] <> $45) Or (RomHdr[2] <> $53) Or (RomHdr[3] <> $1A) Then
  Begin
    Close(F);
    RomErr := 'Ce n''est pas une ROM de NES (en-t'#136'te iNES absent).';
    Exit;
  End;
  Nes20 := (RomHdr[7] And $0C) = $08;
  PrgN := RomHdr[4];
  ChrN := RomHdr[5];
  Mapper := (RomHdr[6] Shr 4) Or (RomHdr[7] And $F0);
  SubMapper := 0;
  ChrRamSz := 8192;
  PalRom := False;
  If Nes20 Then
  Begin
    PrgN := PrgN Or ((RomHdr[9] And $0F) Shl 8);
    ChrN := ChrN Or ((RomHdr[9] And $F0) Shl 4);
    Mapper := Mapper Or ((RomHdr[8] And $0F) Shl 8);
    SubMapper := RomHdr[8] Shr 4;
    If (RomHdr[11] And $0F) <> 0 Then ChrRamSz := 64 Shl (RomHdr[11] And $0F);
    PalRom := (RomHdr[12] And 3) = 1;
  End
  Else
  Begin
    { en-tete abime ("DiskDude!") : octets 7 a 15 ignores }
    If (RomHdr[12] <> 0) Or (RomHdr[13] <> 0) Or (RomHdr[14] <> 0) Or (RomHdr[15] <> 0) Then
      Mapper := RomHdr[6] Shr 4;
    PalRom := (RomHdr[9] And 1) <> 0;
  End;
  If Not MapperOk(Mapper) Then
  Begin
    Close(F);
    Str(Mapper, RomErr);
    RomErr := 'Mapper ' + RomErr + ' non pris en charge.';
    Exit;
  End;
  If (PrgN = 0) Or (LongInt(PrgN) * 16384 > PrgMax) Or (LongInt(ChrN) * 8192 > ChrMax) Then
  Begin
    Close(F);
    RomErr := 'Taille de ROM non valide.';
    Exit;
  End;
  If ChrRamSz > 32768 Then ChrRamSz := 32768;
  If ChrRamSz < 8192 Then ChrRamSz := 8192;
  Battery := (RomHdr[6] And 2) <> 0;
  Trainer := (RomHdr[6] And 4) <> 0;
  If (RomHdr[6] And 8) <> 0 Then Mirroring := 4
  Else If (RomHdr[6] And 1) <> 0 Then Mirroring := 1
  Else Mirroring := 0;
  For I := 0 To $1FFF Do Sram[I] := 0;
  If Trainer Then
  Begin
    BlockRead(F, Sram[$1000], 512, Got);
  End;
  PrgSize := LongInt(PrgN) * 16384;
  BlockRead(F, Prg^, PrgSize, Got);
  Ok := Got = PrgSize;
  If ChrN > 0 Then
  Begin
    ChrSize := LongInt(ChrN) * 8192;
    BlockRead(F, ChrMem^, ChrSize, Got);
    If Got <> ChrSize Then Ok := False;
    ChrRam := False;
  End
  Else
  Begin
    ChrSize := ChrRamSz;
    ChrRam := True;
  End;
  Close(F);
  E := IOResult;
  If Not Ok Then
  Begin
    RomErr := 'Fichier tronqu'#130' (ROM incompl'#138'te).';
    Exit;
  End;
  RomPrgK := PrgSize Div 1024;
  If ChrRam Then RomChrK := 0 Else RomChrK := ChrSize Div 1024;
  PrgBanks8 := PrgSize Div 8192;
  ChrBanks1 := ChrSize Div 1024;
  N := LongInt($FFFFFFFF);
  N := CrcAdd(N, Prg, PrgSize);
  If Not ChrRam Then N := CrcAdd(N, ChrMem, ChrSize);
  RomCrc := N Xor LongInt($FFFFFFFF);
  RomFile := Name;
  RomLoaded := True;
  LoadRom := True;
End;

{ ==================================================================== }
{ Etat complet de la console (sauvegardes rapides)                      }
{ ==================================================================== }

Const
  StateMagic = $3153454E;   { 'NES1' }
  StateMax = 131072;

Var
  StBuf : PBytes;
  StPos : LongInt;
  StSave : Boolean;

Procedure SPut(Var V; N : LongInt);
Begin
  If StPos + N <= StateMax Then Move(V, StBuf^[StPos], N);
  Inc(StPos, N);
End;

Procedure SGet(Var V; N : LongInt);
Begin
  If StPos + N <= StateMax Then Move(StBuf^[StPos], V, N);
  Inc(StPos, N);
End;

Procedure SX(Var V; N : LongInt);
Begin
  If StSave Then SPut(V, N) Else SGet(V, N);
End;

{ Save = True : etat -> StBuf ; False : StBuf -> etat. Rend la taille. }
Function StateIO(Save : Boolean) : LongInt;
Var M : LongInt;
Begin
  StSave := Save;
  StPos := 0;
  M := StateMagic;
  SX(M, 4);
  SX(RomCrc, 4);
  SX(RA, 4); SX(RX, 4); SX(RY, 4); SX(RS, 4); SX(RPC, 4);
  SX(FN, 4); SX(FZ, 4); SX(FC, 4); SX(FV, 4); SX(FI, 4); SX(FD, 4);
  SX(Cyc, 4); SX(NmiPend, SizeOf(NmiPend)); SX(IrqLine, 4);
  SX(Ram, SizeOf(Ram)); SX(Sram, SizeOf(Sram));
  SX(SramOn, SizeOf(SramOn)); SX(SramWr, SizeOf(SramWr));
  SX(PrgMap, SizeOf(PrgMap)); SX(ChrMap, SizeOf(ChrMap));
  SX(Vram, SizeOf(Vram)); SX(NtMap, SizeOf(NtMap)); SX(PalRam, SizeOf(PalRam)); SX(Oam, SizeOf(Oam));
  OamDirty := True;
  If ChrRam Then SX(ChrMem^, ChrSize);
  SX(PpuCtrl, 4); SX(PpuMask, 4); SX(PpuStatus, 4); SX(OamAddr, 4);
  SX(VAddr, 4); SX(TAddr, 4); SX(FineX, 4); SX(WLatch, 4); SX(ReadBuf, 4); SX(PpuBus, 4);
  SX(FrameOdd, SizeOf(FrameOdd)); SX(DotOfs, 4);
  SX(M1Sh, 4); SX(M1Cnt, 4); SX(M1Ctrl, 4); SX(M1Chr0, 4); SX(M1Chr1, 4); SX(M1Prg, 4);
  SX(M3Sel, 4); SX(M3R, SizeOf(M3R)); SX(M3Latch, 4); SX(M3Count, 4); SX(M3Reload, 4); SX(M3IrqOn, 4);
  SX(MReg, 4);
  SX(ApuCyc, 4); SX(ApuFrac, 4); SX(SampAt, 4); SX(CycPar, 4); SX(FcCyc, 4); SX(FcMode, 4); SX(FcIrqOff, 4); SX(FcIrq, 4); SX(FcLast, 4);
  SX(PDuty, SizeOf(PDuty)); SX(PVol, SizeOf(PVol)); SX(PConst, SizeOf(PConst)); SX(PLoop, SizeOf(PLoop));
  SX(PEnvStart, SizeOf(PEnvStart)); SX(PEnvDiv, SizeOf(PEnvDiv)); SX(PEnvDec, SizeOf(PEnvDec));
  SX(PSwOn, SizeOf(PSwOn)); SX(PSwPer, SizeOf(PSwPer)); SX(PSwNeg, SizeOf(PSwNeg)); SX(PSwSh, SizeOf(PSwSh));
  SX(PSwDiv, SizeOf(PSwDiv)); SX(PSwRel, SizeOf(PSwRel)); SX(PPer, SizeOf(PPer)); SX(PPos, SizeOf(PPos));
  SX(PSeq, SizeOf(PSeq)); SX(PLen, SizeOf(PLen)); SX(PEn, SizeOf(PEn));
  SX(TCtl, 4); SX(TLinRel, 4); SX(TLin, 4); SX(TLinFlag, 4); SX(TPer, 4); SX(TPos, 4); SX(TSeq, 4); SX(TLen, 4); SX(TEn, 4);
  SX(NVol, 4); SX(NConst, 4); SX(NLoop, 4); SX(NEnvStart, 4); SX(NEnvDiv, 4); SX(NEnvDec, 4); SX(NMode, 4);
  SX(NPer, 4); SX(NPos, 4); SX(NLfsr, 4); SX(NLen, 4); SX(NEn, 4);
  SX(DIrqOn, 4); SX(DLoop, 4); SX(DPer, 4); SX(DPos, 4); SX(DLevel, 4); SX(DAddr0, 4); SX(DLen0, 4); SX(DAddr, 4);
  SX(DLeft, 4); SX(DBuf, 4); SX(DBufFull, 4); SX(DShift, 4); SX(DBits, 4); SX(DSilent, 4);
  SX(FrameNo, 4);
  SX(FrameBuf, SizeOf(FrameBuf));
  M := StateMagic;
  SX(M, 4);
  StateIO := StPos;
End;
{$IFDEF OS2PC}
{ ==================================================================== }
{ Presentation Manager : constantes et fonctions des DLL du systeme     }
{ ==================================================================== }

Const
  WM_CREATE = $0001; WM_DESTROY = $0002; WM_SIZE = $0007; WM_ACTIVATE = $000D;
  WM_COMMAND = $0020; WM_PAINT = $0023; WM_TIMER = $0024; WM_CLOSE = $0029; WM_QUIT = $002A;
  WM_CONTROL = $0030; WM_INITMENU = $0033; WM_MENUEND = $0035; WM_BUTTON1DOWN = $0071;
  WM_BUTTON1DBLCLK = $0073; WM_CHAR = $007A; WM_ERASEBACKGROUND = $004F;
  FCF_TITLEBAR = 1; FCF_SYSMENU = 2; FCF_SIZEBORDER = 8; FCF_MINBUTTON = $10; FCF_MAXBUTTON = $20;
  FCF_DLGBORDER = $200; FCF_TASKLIST = $800;
  HWND_DESKTOP = 1; HWND_TOP = 3;
  SWP_SIZE = 1; SWP_MOVE = 2; SWP_ZORDER = 4; SWP_SHOW = 8; SWP_ACTIVATE = $80;
  SWP_MINIMIZE = $400; SWP_MAXIMIZE = $800; SWP_RESTORE = $1000;
  SV_CXSCREEN = 20; SV_CYSCREEN = 21;
  WS_VISIBLE = $80000000; WS_TABSTOP = $00020000; WS_GROUP = $00010000;
  WC_COMBOBOX = $FFFF0002; WC_BUTTON = $FFFF0003; WC_STATIC = $FFFF0005; WC_ENTRYFIELD = $FFFF0006;
  WC_LISTBOX = $FFFF0007;
  BS_PUSHBUTTON = 0; BS_AUTOCHECKBOX = 2; BS_RADIOBUTTON = 3; BS_DEFAULT = $0400;
  BM_QUERYCHECK = $0124; BM_SETCHECK = $0125; BN_CLICKED = 1;
  SS_TEXT = 1; SS_GROUPBOX = 2;
  DT_LEFT = 0; DT_CENTER = $0100; DT_VCENTER = $0400;
  ES_AUTOSCROLL = 4; ES_MARGIN = 8;
  EM_SETTEXTLIMIT = $0143; EM_SETSEL = $0142;
  CBS_DROPDOWNLIST = 4;
  LM_INSERTITEM = $0161; LM_SELECTITEM = $0164; LM_QUERYSELECTION = $0165; LM_SETITEMTEXT = $0166;
  LM_DELETEALL = $016E;
  LN_SELECT = 1; LN_ENTER = 5;
  MM_INSERTITEM = $0180; MM_DELETEITEM = $0181; MM_QUERYITEM = $0182; MM_SETITEMATTR = $0192;
  MM_SETITEMTEXT = $018E;
  MIS_TEXT = 1; MIS_SEPARATOR = 4; MIS_SUBMENU = $10;
  MIA_CHECKED = $2000; MIA_DISABLED = $4000;
  MB_OK = 0; MB_YESNO = 4; MB_ERROR = $40; MB_WARNING = $20; MB_INFORMATION = $30; MB_ICONQUESTION = $10;
  MB_MOVEABLE = $4000;
  MBID_YES = 6;
  KC_CHAR = 1; KC_VIRTUALKEY = 2; KC_SCANCODE = 4; KC_SHIFT = 8; KC_CTRL = $10; KC_ALT = $20;
  KC_KEYUP = $40;
  VK_NEWLINE = $08; VK_PAUSE = $0D; VK_ESC = $0F; VK_ENTER = $1E; VK_F1 = $20;
  CLR_WHITE = -2; CLR_BLACK = -1; CLR_BLUE = 1; CLR_RED = 2; CLR_DARKGRAY = 8; CLR_DARKBLUE = 9;
  CLR_DARKRED = 10; CLR_PALEGRAY = 15;
  { boites de dialogue }
  ID_OK = 1; ID_CANCEL = 2;
  { menus }
  idFile = 100; idOpen = 101; idRecentM = 102; idInfo = 103; idCloseRom = 104; idExit = 105;
  idRecent0 = 110; idRecentNone = 119;
  idEmu = 200; idPause = 201; idReset = 202; idPower = 203; idSpeedM = 204; idSave = 205;
  idLoad = 206; idSlotM = 207;
  idSpd0 = 210;                        { 210 a 214 : 50, 100, 150, 200 %, maximum }
  idSlot0 = 220;                       { 220 a 229 : emplacements 0 a 9 }
  idView = 300; idZoomM = 301; idFull = 305; idOver = 306; idFiltM = 307; idFps = 308;
  idZoom0 = 310;                       { 310 a 313 : x1, x1,5, x2, x3 }
  idFilt0 = 320;                       { 320, 321 : aucun, lignes de balayage }
  idOpt = 400; idPads = 401; idSound = 402; idRomDir = 403; idSoundOn = 404;
  idHelpM = 500; idUsage = 501; idKeysHelp = 502; idAbout = 503;
  { divers }
  StatH = 22;                          { hauteur de la ligne d'etat }
  TimerId = 1;
  MaxRecent = 6;
  RingS = 16384;                       { trames de l'anneau du son (44 100 Hz, stereo) }
  RingBytes = RingS * 4;
  OutRate = 44100;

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
Function WinQueryActiveWindow(HD : LongInt) : LongInt; External 'PMWIN';
Function WinEnableWindow(H, En : LongInt) : LongInt; External 'PMWIN';
Function WinCalcFrameRect(H, P, FClient : LongInt) : LongInt; External 'PMWIN';
Function WinSetPresParam(H, Id, Cb, P : LongInt) : LongInt; External 'PMWIN';
Function WinStartTimer(Hab, H, Id, Dt : LongInt) : LongInt; External 'PMWIN';
Function WinStopTimer(Hab, H, Id : LongInt) : LongInt; External 'PMWIN';
Function WinOpenWindowDC(H : LongInt) : LongInt; External 'PMWIN';
Function WinAlarm(HD, Typ : LongInt) : LongInt; External 'PMWIN';
Function DevQueryCaps(H, St, N, P : LongInt) : LongInt; External 'PMGPI';
Function GpiDrawBits(Hps, PBits, Pbmi, N, P, Rop, Fl : LongInt) : LongInt; External 'PMGPI';
Function PrfQueryProfileString(H, A, K, Df, B, M : LongInt) : LongInt; External 'PMMERGE';
Function PrfWriteProfileString(H, A, K, D : LongInt) : LongInt; External 'PMMERGE';
Function DosScanEnv(PName, PPValue : LongInt) : LongInt; External 'DOSCALLS';
Function DosOpen(PName, PHf, PAct, Cb, Attr, Fl, Mode, PEa : LongInt) : LongInt; External 'DOSCALLS';
Function DosRead(H, B, Cb, PA : LongInt) : LongInt; External 'DOSCALLS';
Function DosWrite(H, B, Cb, PA : LongInt) : LongInt; External 'DOSCALLS';
Function DosClose(H : LongInt) : LongInt; External 'DOSCALLS';
Function DosFindFirst(PSpec, PHDir, Attr, PBuf, CbBuf, PCount, Level : LongInt) : LongInt; External 'DOSCALLS';
Function DosFindNext(HDir, PBuf, CbBuf, PCount : LongInt) : LongInt; External 'DOSCALLS';
Function DosFindClose(HDir : LongInt) : LongInt; External 'DOSCALLS';
Function DosQueryCurrentDisk(PDisk, PLogical : LongInt) : LongInt; External 'DOSCALLS';
Function DosQueryCurrentDir(Disk, PBuf, PLen : LongInt) : LongInt; External 'DOSCALLS';
Function DosQuerySysInfo(I0, I1, PBuf, Cb : LongInt) : LongInt; External 'DOSCALLS';
Function DosAllocMem(PP, Cb, Fl : LongInt) : LongInt; External 'DOSCALLS';
Function DosLoadModule(PObj, CbObj, PName, PHmod : LongInt) : LongInt; External 'DOSCALLS';
Function DosQueryProcAddr(H, Ord, PName, PPfn : LongInt) : LongInt; External 'DOSCALLS';
Function DosSleep(Ms : LongInt) : LongInt; External 'DOSCALLS';
Function KKbdCtl(Op, V : LongInt) : LongInt; External 'DOSCALLS' Name 'KrnKbdCtl';
Function KMonIo(Dev, Op, P : LongInt) : LongInt; External 'DOSCALLS' Name 'KrnMonIo';

Type

Var
  Hab, Hmq, Frame, Client, MenuHw, Dummy : LongInt;
  NameZ, NameZ2 : Array[0..511] Of Byte;
  MenuT : Array[0..2047] Of Byte;
  MenuLen : LongInt;
  Qmsg : Array[0..7] Of LongInt;
  LBuf : Array[0..4095] Of Byte;       { textes de plus de 255 caracteres }
  LLen : LongInt;
  FailBuf : Array[0..63] Of Byte;
  TestMode : Boolean;
  { boites de dialogue }
  DlgEnd, DlgFr, DlgCl, DlgW, DlgH : LongInt;
  DlgEf, DlgLb, DlgDl : LongInt;
  FdDir, FdMask, FdRes : String;
  FdN : LongInt;
  FdItem : Array[0..399] Of String[64];
  FindBuf : Array[0..4095] Of Byte;

{ ------------------------------------------------------- utilitaires }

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

Procedure WrW(A, V : LongInt);
Begin
  WrB(A, V And 255);
  WrB(A + 1, (V Shr 8) And 255);
End;

Procedure WrL(A, V : LongInt);
Var Q : PLong;
Begin
  Q := Pointer(A);
  Q^ := V;
End;

Function RdL(A : LongInt) : LongInt;
Var Q : PLong;
Begin
  Q := Pointer(A);
  RdL := Q^;
End;

Procedure PutZ(A : LongInt; S : String);
Var K : LongInt;
Begin
  For K := 1 To Length(S) Do WrB(A + K - 1, Ord(S[K]));
  WrB(A + Length(S), 0);
End;

Function GetZ(A : LongInt) : String;
Var S : String; C : LongInt;
Begin
  S := '';
  If A <> 0 Then
  Begin
    C := RdB(A);
    While (C <> 0) And (Length(S) < 250) Do
    Begin
      S := S + Chr(C);
      Inc(A);
      C := RdB(A);
    End;
  End;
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

Function MinL(A, B : LongInt) : LongInt;
Begin
  If A < B Then MinL := A Else MinL := B;
End;

Function MaxL(A, B : LongInt) : LongInt;
Begin
  If A > B Then MaxL := A Else MaxL := B;
End;

Function UpStr(S : String) : String;
Var K : LongInt;
Begin
  For K := 1 To Length(S) Do
    If (S[K] >= 'a') And (S[K] <= 'z') Then S[K] := Chr(Ord(S[K]) - 32);
  UpStr := S;
End;

Function IStr(N : LongInt) : String;
Var S : String;
Begin
  Str(N, S);
  IStr := S;
End;

Function SVal(S : String; Def : LongInt) : LongInt;
Var V, C : LongInt;
Begin
  Val(S, V, C);
  If C <> 0 Then V := Def;
  SVal := V;
End;

Function GetEnvS(N : String) : String;
Var P : LongInt;
Begin
  P := 0;
  If DosScanEnv(Z(N), LongInt(@P)) = 0 Then GetEnvS := GetZ(P) Else GetEnvS := '';
End;

Function AppName : String;
Begin
  AppName := #144'mulateur NES';
End;

Function BaseName(S : String) : String;
Var K : LongInt;
Begin
  K := Length(S);
  While (K > 0) And (S[K] <> '\') And (S[K] <> ':') Do Dec(K);
  BaseName := Copy(S, K + 1, 255);
End;

Function DirOf(S : String) : String;
Var K : LongInt;
Begin
  K := Length(S);
  While (K > 0) And (S[K] <> '\') Do Dec(K);
  DirOf := Copy(S, 1, K);
End;

Function NoExt(S : String) : String;
Var K : LongInt;
Begin
  K := Length(S);
  While (K > 0) And (S[K] <> '.') And (S[K] <> '\') Do Dec(K);
  If (K > 0) And (S[K] = '.') Then NoExt := Copy(S, 1, K - 1) Else NoExt := S;
End;

{ milliseconde du systeme (QSV_MS_COUNT) }
Function NowMs : LongInt;
Var T : LongInt;
Begin
  T := 0;
  Dummy := DosQuerySysInfo(14, 14, LongInt(@T), 4);
  NowMs := T;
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

Procedure Out(S : String);
Begin
  Log(S);
End;

{ grand bloc de memoire (hors de la fenetre de 4 Mo du programme) }
Function BigMem(N : LongInt) : Pointer;
Var A : LongInt;
Begin
  A := 0;
  If DosAllocMem(LongInt(@A), N, $13) <> 0 Then A := 0;
  BigMem := Pointer(A);
End;

{ repertoire courant (X:\...\) }
Function CurDir : String;
Var D, Lg, N : LongInt; B : Array[0..259] Of Byte; S : String;
Begin
  D := 0; Lg := 0;
  Dummy := DosQueryCurrentDisk(LongInt(@D), LongInt(@Lg));
  If (D < 1) Or (D > 26) Then D := 3;
  N := 250; B[0] := 0;
  Dummy := DosQueryCurrentDir(0, LongInt(@B), LongInt(@N));
  S := Chr(Ord('A') + D - 1) + ':\' + GetZ(LongInt(@B));
  If S[Length(S)] <> '\' Then S := S + '\';
  CurDir := S;
End;

{ nom complet d'un nom donne sur la ligne de commande }
Function FullName(S : String) : String;
Begin
  If S = '' Then
  Begin
    FullName := '';
    Exit;
  End;
  If (Length(S) >= 2) And (S[2] = ':') Then
  Begin
    If (Length(S) = 2) Or (S[3] <> '\') Then
    Begin
      If UpStr(Copy(S, 1, 1)) = Copy(CurDir, 1, 1) Then S := CurDir + Copy(S, 3, 255)
      Else S := Copy(S, 1, 2) + '\' + Copy(S, 3, 255);
    End;
  End
  Else If S[1] = '\' Then S := Copy(CurDir, 1, 2) + S
  Else S := CurDir + S;
  FullName := S;
End;

Function FileExists(Path : String) : Boolean;
Var H, A : LongInt;
Begin
  H := 0; A := 0;
  FileExists := False;
  If DosOpen(Z(Path), LongInt(@H), LongInt(@A), 0, 0, 1, $40, 0) <> 0 Then Exit;
  Dummy := DosClose(H);
  FileExists := True;
End;

Function DirExists(D : String) : Boolean;
Var H, N, A : LongInt;
Begin
  DirExists := False;
  If (Length(D) > 3) And (D[Length(D)] = '\') Then D := Copy(D, 1, Length(D) - 1);
  If (Length(D) = 3) And (D[2] = ':') Then
  Begin
    DirExists := True;
    Exit;
  End;
  H := -1; N := 1;
  If DosFindFirst(Z(D), LongInt(@H), $37, LongInt(@FindBuf), SizeOf(FindBuf), LongInt(@N), 1) = 0 Then
  Begin
    A := RdB(LongInt(@FindBuf) + 24);
    Dummy := DosFindClose(H);
    DirExists := (A And $10) <> 0;
  End;
End;

{ lecture et ecriture d'un fichier entier (DosOpen) ; rendent le nombre
  d'octets, -1 en cas d'erreur }
Function ReadFileTo(Path : String; P, Max : LongInt) : LongInt;
Var H, A, Got : LongInt;
Begin
  ReadFileTo := -1;
  H := 0; A := 0;
  If DosOpen(Z(Path), LongInt(@H), LongInt(@A), 0, 0, 1, $40, 0) <> 0 Then Exit;
  Got := 0;
  If DosRead(H, P, Max, LongInt(@Got)) <> 0 Then Got := -1;
  Dummy := DosClose(H);
  ReadFileTo := Got;
End;

Function WriteFileFrom(Path : String; P, N : LongInt) : LongInt;
Var H, A, Put : LongInt;
Begin
  WriteFileFrom := -1;
  H := 0; A := 0;
  { creer ou remplacer (12h), ecriture seule, partage permis (41h) }
  If DosOpen(Z(Path), LongInt(@H), LongInt(@A), 0, 0, $12, $41, 0) <> 0 Then Exit;
  Put := 0;
  If DosWrite(H, P, N, LongInt(@Put)) <> 0 Then Put := -1;
  Dummy := DosClose(H);
  WriteFileFrom := Put;
End;

{ ------------------------------------------- boites de message longues }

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
  Dummy := PrfQueryProfileString(-1, Z('NES'), Z2(Key), 0, LongInt(@B), 290);
  PrfGet := GetZ(LongInt(@B));
End;

Procedure PrfPut(Key, Value : String);
Var B : Array[0..299] Of Byte;
Begin
  PutZ(LongInt(@B), Value);
  Dummy := PrfWriteProfileString(-1, Z('NES'), Z2(Key), LongInt(@B));
End;

Function PrfInt(Key : String; Def : LongInt) : LongInt;
Var S : String;
Begin
  S := PrfGet(Key);
  If S = '' Then PrfInt := Def Else PrfInt := SVal(S, Def);
End;

{ appel d'une fonction d'une DLL par son adresse : cinq parametres
  sont toujours empiles (une fonction qui en prend moins ignore les
  derniers) et ESP est remis en place apres l'appel }
Function DllCall(F, P1, P2, P3, P4, P5 : LongInt) : LongInt;
Var R : LongInt;
Begin
  R := -1;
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
      mov R,eax
    end;
  DllCall := R;
End;

Function ProcOf(M : LongInt; S : String) : LongInt;
Var A : LongInt;
Begin
  A := 0;
  If (M = 0) Or (DosQueryProcAddr(M, 0, Z(S), LongInt(@A)) <> 0) Then A := 0;
  ProcOf := A;
End;
{$ELSE}
{ ==================================================================== }
{ Essais sous Linux (Free Pascal) : sortie, images PPM, son WAV         }
{ ==================================================================== }

Procedure Out(S : String);
Begin
  WriteLn(S);
End;

Function IStr(N : LongInt) : String;
Var S : String;
Begin
  Str(N, S);
  IStr := S;
End;

{$ENDIF}

{ ==================================================================== }
{ Essais automatiques (communs a OS2-Zero et a Free Pascal)              }
{ ==================================================================== }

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

{ nestest.nes en mode automatique (depart en C000h) compare au journal
  de reference nestest.log : PC, A, X, Y, P, S et cycles de chaque
  instruction. Rend le nombre de differences (-1 : journal illisible). }
Function NesTest(LogName : String) : LongInt;
Var T : Text; L, Mine : String; Total, N, Bad, K : LongInt; S : String;
Begin
  NesTest := -1;
  Assign(T, LogName);
  Reset(T);
  If IOResult <> 0 Then Exit;
  RPC := $C000; Cyc := 7; SetP($24); RS := $FD;
  N := 0; Bad := 0;
  While Not Eof(T) Do
  Begin
    ReadLn(T, L);
    If Length(L) < 20 Then Break;
    Total := Cyc;
    Str(Total, S);
    Mine := Hx(RPC, 4) + ' A:' + Hx(RA, 2) + ' X:' + Hx(RX, 2) + ' Y:' + Hx(RY, 2) + ' P:' + Hx(GetP, 2) +
            ' SP:' + Hx(RS, 2) + ' CYC:' + S;
    K := Pos('A:', L);
    S := Copy(L, 1, 4) + ' ' + Copy(L, K, 25) + ' ' + Copy(L, Pos('CYC:', L), 20);
    If S <> Mine Then
    Begin
      Out('ligne ' + IStr(N + 1) + ' : attendu ' + S);
      Out('              obtenu  ' + Mine);
      Inc(Bad);
      If Bad > 3 Then Break;
    End;
    Inc(N);
    CpuRun(Cyc + 1);
  End;
  Close(T);
  Out('nestest : ' + IStr(N) + ' lignes, ' + IStr(Bad) + ' differences ; $02=' + Hx(Ram[2], 2) + ' $03=' + Hx(Ram[3], 2));
  NesTest := Bad;
End;

{ tests de blargg : $6000 = etat (80h en cours), $6004 = texte }
Function BlarggText : String;
Var S : String; I : LongInt;
Begin
  S := '';
  I := 4;
  While (I < 2000) And (Sram[I] <> 0) And (Length(S) < 250) Do
  Begin
    If Sram[I] = 10 Then S := S + ' | ' Else S := S + Chr(Sram[I]);
    Inc(I);
  End;
  BlarggText := S;
End;

{ fait tourner une ROM de test de blargg (au plus Frames images) ; rend
  le code de resultat ($6000, 0 = reussi ; -1 : pas de resultat) }
Function BlarggRun(Frames : LongInt) : LongInt;
Var I : LongInt; Started : Boolean;
Begin
  BlarggRun := -1;
  Started := False;
  For I := 1 To Frames Do
  Begin
    RunFrame;
    If CpuJam Then Exit;
    If (Sram[1] = $DE) And (Sram[2] = $B0) And (Sram[3] = $61) Then
    Begin
      If Sram[0] = $80 Then Started := True
      Else If Started And (Sram[0] < $80) Then
      Begin
        BlarggRun := Sram[0];
        Exit;
      End
      Else If Sram[0] = $81 Then NesReset;
    End;
  End;
End;

{ CRC de l'image courante }
Function FrameCrc : LongInt;
Var N : LongInt;
Begin
  N := CrcAdd(LongInt($FFFFFFFF), PBytes(@FrameBuf), SizeOf(FrameBuf));
  FrameCrc := N Xor LongInt($FFFFFFFF);
End;

{$IFDEF OS2PC}
{ ==================================================================== }
{ Etat de l'application                                                 }
{ ==================================================================== }

Const
  { vitesses (pour cent ; 0 = maximum) }
  SpeedTab : Array[0..4] Of LongInt = (50, 100, 150, 200, 0);
  { tailles de l'image : facteur x 2 (x1, x1,5, x2, x3) }
  ZoomTab : Array[0..3] Of LongInt = (2, 3, 4, 6);
  { couleurs par defaut de PM (index 0 a 15) et couleurs du VGA qu'elles
    donnent sur un ecran de 16 couleurs (PMGPI : PmVga, Vga16) }
  DefTab : Array[0..15] Of LongInt = (
    $FFFFFF, $0000FF, $FF0000, $FF00FF, $00FF00, $00FFFF, $FFFF00, $000000,
    $808080, $000080, $800000, $800080, $008000, $008080, $808000, $CCCCCC);
  PmVga : Array[0..15] Of LongInt = (15, 9, 12, 13, 10, 11, 14, 0, 8, 1, 4, 5, 2, 3, 6, 7);
  Vga16 : Array[0..15] Of LongInt = (
    $000000, $0000AA, $00AA00, $00AAAA, $AA0000, $AA00AA, $AA5500, $AAAAAA,
    $555555, $5555FF, $55FF55, $55FFFF, $FF5555, $FF55FF, $FFFF55, $FFFFFF);
  Bayer : Array[0..15] Of LongInt = (0, 8, 2, 10, 12, 4, 14, 6, 3, 11, 1, 9, 15, 7, 13, 5);
  { touches par defaut (codes de balayage) : A, B, Select, Start, haut,
    bas, gauche, droite ; les lettres sont cherchees dans la disposition
    du clavier (KEYB) }
  DefKey1 : Array[0..7] Of LongInt = ($2D, $2C, $36, $1C, $48, $50, $4B, $4D);
  DefKey2 : Array[0..7] Of LongInt = ($22, $21, $14, $15, $17, $25, $24, $26);
  DefChr1 : String[8] = 'xz';
  DefChr2 : String[8] = 'gfty';
  DefChr2b : String[8] = 'ikjl';

Var
  { reglages (OS2.INI, application NES) }
  RomDir : String;
  Recent : Array[0..MaxRecent - 1] Of String;
  NRecent : LongInt;
  Zoom, Filter, SpeedIdx, Slot : LongInt;
  FullScr, Over240, ShowFps : Boolean;
  SndOn : Boolean;
  SndVol : LongInt;
  KeyMap : Array[0..1, 0..7] Of LongInt;
  PadUse : Boolean;
  { marche de l'emulation }
  Paused, MenuOn : Boolean;
  InDlg : LongInt;
  T0 : LongInt;
  FramesDone : LongInt;
  FrameRate : Real;                    { images par milliseconde }
  FpsT, FpsN, FpsVal, DrawN : LongInt;
  SramT : LongInt;
  LastErr : String;
  { fenetre }
  CliW, CliH, ScrW, ScrH, ScrBpp : LongInt;
  SavX, SavY, SavW, SavH : LongInt;    { position avant le plein ecran }
  StatTxt : Array[0..4] Of String[80];
  StatDirty : Boolean;
  OsdT : LongInt;                      { message bref sur la ligne d'etat }
  OsdMsg : String[80];

{ ==================================================================== }
{ Son : flux de MDM.DLL (chargee par DosLoadModule ; sans elle ou sans  }
{ carte, l'emulateur est muet)                                          }
{ ==================================================================== }

Var
  MdmMod, FnStream, FnFeed, FnStop, FnInfo : LongInt;
  StreamOn, SndErr : LongInt;
  Fed : LongInt;                       { trames ecrites (44 100 Hz) }
  LastSmp : LongInt;
  SndT0, SndF0 : LongInt;
  Ring : Array[0..RingBytes - 1] Of Byte;
  SndCard : String;

Procedure MdmLoad;
Var B : Array[0..255] Of Byte;
Begin
  MdmMod := 0; FnStream := 0; FnFeed := 0; FnStop := 0; FnInfo := 0;
  SndCard := 'MDM.DLL absente : pas de son';
  If DosLoadModule(LongInt(@FailBuf), 64, Z('MDM'), LongInt(@MdmMod)) <> 0 Then
  Begin
    MdmMod := 0;
    Exit;
  End;
  FnStream := ProcOf(MdmMod, 'MDMSTREAM'); FnFeed := ProcOf(MdmMod, 'MDMFEED');
  FnStop := ProcOf(MdmMod, 'MDMSTOP'); FnInfo := ProcOf(MdmMod, 'MDMAUDIOINFO');
  If (FnStream = 0) Or (FnFeed = 0) Then
  Begin
    FnStream := 0; FnFeed := 0;
    Exit;
  End;
  SndCard := 'Carte son inconnue';
  If FnInfo <> 0 Then
  Begin
    B[0] := 0;
    Dummy := DllCall(FnInfo, LongInt(@B), 200, 0, 0, 0);
    SndCard := GetZ(LongInt(@B));
  End;
End;

Procedure SndStop;
Begin
  If (StreamOn <> 0) And (FnStop <> 0) Then Dummy := DllCall(FnStop, 0, 0, 0, 0, 0);
  StreamOn := 0;
End;

{ ecrit N trames de silence (ou du dernier niveau) }
Procedure SndPad(N : LongInt);
Var K, P : LongInt;
Begin
  For K := 1 To N Do
  Begin
    P := (Fed Mod RingS) * 4;
    WrW(LongInt(@Ring) + P, LastSmp); WrW(LongInt(@Ring) + P + 2, LastSmp);
    Inc(Fed);
  End;
End;

Procedure SndStart;
Begin
  StreamOn := 0; Fed := 0; LastSmp := 0;
  If (Not SndOn) Or TestMode Or (FnStream = 0) Then Exit;
  FillChar(Ring, RingBytes, 0);
  { un peu de silence d'avance avant de lancer le flux }
  SndPad(2600);
  SndT0 := NowMs; SndF0 := 0;
  SndErr := DllCall(FnStream, LongInt(@Ring), RingBytes, OutRate, 16, 2);
  If SndErr = 0 Then
  Begin
    StreamOn := 1;
    Dummy := DllCall(FnFeed, Fed * 4, 0, 0, 0, 0);
  End;
End;

{ position que devrait avoir l'ecriture d'apres l'horloge du systeme :
  0,2 s d'avance. La position jouee rendue par MDMFEED ne sert pas. MDM
  copie dans la carte tout ce qui a ete ecrit, et n'ajoute du silence
  s'il n'a rien que pour garder 40 a 60 ms d'avance (demande 167). }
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

{ son d'une image (AudBuf, 22 050 Hz mono) vers l'anneau (44 100 Hz
  stereo : chaque echantillon donne deux trames, la premiere a mi-chemin
  du precedent). L'ecriture suit l'horloge : trop en avance (plus de
  0,1 s), le son de l'image est laisse de cote ; en retard, du silence
  comble le trou. }
Procedure SndFrame;
Var K, P, T, V, M : LongInt;
Begin
  If StreamOn = 0 Then Exit;
  T := SndTarget;
  If Fed > T + 4410 Then Exit;
  If Fed < T - 4410 Then SndPad(MinL(T - Fed, RingS Div 2));
  For K := 0 To AudN - 1 Do
  Begin
    V := AudBuf[K];
    M := (V + LastSmp) Div 2;
    P := (Fed Mod RingS) * 4;
    WrW(LongInt(@Ring) + P, M); WrW(LongInt(@Ring) + P + 2, M);
    Inc(Fed);
    P := (Fed Mod RingS) * 4;
    WrW(LongInt(@Ring) + P, V); WrW(LongInt(@Ring) + P + 2, V);
    Inc(Fed);
    LastSmp := V;
  End;
  If DllCall(FnFeed, Fed * 4, 0, 0, 0, 0) < 0 Then StreamOn := 0;
  { compteur d'octets de MDM : flux relance toutes les 3 heures environ }
  If Fed > 400000000 Then
  Begin
    SndStop;
    SndStart;
  End;
End;

{ le flux est servi (MDM avance quand on l'interroge) }
Procedure SndPump;
Begin
  If StreamOn <> 0 Then
    If DllCall(FnFeed, Fed * 4, 0, 0, 0, 0) < 0 Then StreamOn := 0;
End;

{ ==================================================================== }
{ Manettes de jeu : GAMEPAD.DLL chargee si elle est la                  }
{ ==================================================================== }

Var
  GpMod, FnOpen, FnClose, FnCount, FnPoll, FnGpInfo : LongInt;
  PadOk : LongInt;
  PadBits : Array[0..1] Of LongInt;    { boutons de la NES donnes par la manette }
  PadConn : Array[0..1] Of Boolean;
  GpSt : Array[0..15] Of LongInt;      { TGpState (64 octets) }
  GpInf : Array[0..511] Of Byte;       { TGpInfo }

Procedure PadLoad;
Var R : LongInt;
Begin
  PadOk := 0; GpMod := 0;
  FnOpen := 0; FnClose := 0; FnCount := 0; FnPoll := 0; FnGpInfo := 0;
  PadBits[0] := 0; PadBits[1] := 0; PadConn[0] := False; PadConn[1] := False;
  If DosLoadModule(LongInt(@FailBuf), 64, Z('GAMEPAD'), LongInt(@GpMod)) <> 0 Then
  Begin
    GpMod := 0;
    Exit;
  End;
  FnOpen := ProcOf(GpMod, 'GpOpen'); FnClose := ProcOf(GpMod, 'GpClose'); FnCount := ProcOf(GpMod, 'GpCount');
  FnPoll := ProcOf(GpMod, 'GpPoll'); FnGpInfo := ProcOf(GpMod, 'GpInfo');
  If (FnOpen = 0) Or (FnPoll = 0) Then Exit;
  R := DllCall(FnOpen, 0, 0, 0, 0, 0);
  If R < 0 Then Exit;
  PadOk := 1;
End;

Procedure PadClose;
Begin
  If (PadOk <> 0) And (FnClose <> 0) Then Dummy := DllCall(FnClose, 0, 0, 0, 0, 0);
  PadOk := 0;
End;

{ nom de la manette I ('' : aucune) }
Function PadName(I : LongInt) : String;
Var S : String;
Begin
  PadName := '';
  If (PadOk = 0) Or (FnGpInfo = 0) Then Exit;
  FillChar(GpInf, SizeOf(GpInf), 0);
  If DllCall(FnGpInfo, I, LongInt(@GpInf), 0, 0, 0) <> 0 Then Exit;
  S := GetZ(LongInt(@GpInf) + 192);
  If S = '' Then S := GetZ(LongInt(@GpInf) + 128);
  If S = '' Then S := 'Manette ' + IStr(I + 1);
  PadName := S;
End;

{ lecture des manettes 1 et 2 : A ou Y = A, B ou X = B, Affichage =
  Select, Menu = Start ; croix, chapeau ou manche gauche = directions }
Procedure PadPoll;
Var I, B, N, Hat, Lx, Ly : LongInt;
Begin
  For I := 0 To 1 Do
  Begin
    PadBits[I] := 0;
    PadConn[I] := False;
    If (PadOk <> 0) And PadUse Then
    Begin
      FillChar(GpSt, SizeOf(GpSt), 0);
      If (DllCall(FnPoll, I, LongInt(@GpSt), 0, 0, 0) = 0) And (GpSt[0] <> 0) Then
      Begin
        PadConn[I] := True;
        B := GpSt[1];
        N := 0;
        If (B And (1 Or 8)) <> 0 Then N := N Or NB_A;
        If (B And (2 Or 4)) <> 0 Then N := N Or NB_B;
        If (B And $40) <> 0 Then N := N Or NB_SELECT;
        If (B And $80) <> 0 Then N := N Or NB_START;
        If (B And $800) <> 0 Then N := N Or NB_UP;
        If (B And $1000) <> 0 Then N := N Or NB_DOWN;
        If (B And $2000) <> 0 Then N := N Or NB_LEFT;
        If (B And $4000) <> 0 Then N := N Or NB_RIGHT;
        Hat := GpSt[10];
        If (Hat = 0) Or (Hat = 1) Or (Hat = 7) Then N := N Or NB_UP;
        If (Hat >= 3) And (Hat <= 5) Then N := N Or NB_DOWN;
        If (Hat >= 5) And (Hat <= 7) Then N := N Or NB_LEFT;
        If (Hat >= 1) And (Hat <= 3) Then N := N Or NB_RIGHT;
        Lx := GpSt[2]; Ly := GpSt[3];
        If Ly > 8000 Then N := N Or NB_UP;
        If Ly < -8000 Then N := N Or NB_DOWN;
        If Lx < -8000 Then N := N Or NB_LEFT;
        If Lx > 8000 Then N := N Or NB_RIGHT;
        PadBits[I] := N;
      End;
    End;
  End;
End;

{ ==================================================================== }
{ Clavier : moniteur KBD$ du noyau (KrnMonIo) pour savoir quand une     }
{ touche est relachee ; sans lui, la repetition de PM (WM_CHAR)         }
{ ==================================================================== }

Var
  MonOn, MonBusy : Boolean;
  KeyDown : Array[0..127] Of Boolean;
  KeyT : Array[0..127] Of LongInt;     { sans moniteur : fin de l'appui (ms) }
  MonPk : Array[0..3] Of LongInt;
  CapSc : LongInt;                     { touche capturee par la boite Manettes }

Procedure KeysClear;
Var K : LongInt;
Begin
  For K := 0 To 127 Do
  Begin
    KeyDown[K] := False;
    KeyT[K] := 0;
  End;
End;

{ lit les paquets du moniteur ; rend au systeme les frappes (pas les
  relachements ni les changements d'etat, comme sans moniteur) sauf si
  Keep (capture d'une touche) }
Procedure MonPoll(Keep : Boolean);
Var Sc, Xt, N : LongInt;
Begin
  N := 0;
  While (N < 64) And (KMonIo(0, 1, LongInt(@MonPk)) = 1) Do
  Begin
    Inc(N);
    Sc := (MonPk[0] Shr 8) And 127;
    Xt := MonPk[1];
    If Sc <> 0 Then
    Begin
      If (Xt And $20000) <> 0 Then KeyDown[Sc] := False
      Else
      Begin
        If Keep And (CapSc < 0) And Not KeyDown[Sc] Then CapSc := Sc;
        KeyDown[Sc] := True;
      End;
    End;
    If (Not Keep) And ((Xt And $60000) = 0) Then Dummy := KMonIo(0, 2, LongInt(@MonPk));
  End;
End;

Procedure MonSet(On : Boolean);
Begin
  If On = MonOn Then Exit;
  If On Then
  Begin
    If MonBusy Then Exit;
    If KMonIo(0, 0, 1) <> 0 Then
    Begin
      { un autre programme (serveur Bureau a distance...) a deja le
        moniteur : on s'en passe }
      MonBusy := True;
      Exit;
    End;
    MonOn := True;
    KeysClear;
  End
  Else
  Begin
    MonPoll(False);
    Dummy := KMonIo(0, 0, 0);
    MonOn := False;
    KeysClear;
  End;
End;

{ sans moniteur : une frappe (WM_CHAR) tient la touche jusqu'a la
  repetition suivante (premier delai de PM : environ 500 ms) }
Procedure KeyTyped(Sc : LongInt);
Var Now : LongInt;
Begin
  If (Sc <= 0) Or (Sc > 127) Then Exit;
  Now := NowMs;
  If KeyT[Sc] > Now Then KeyT[Sc] := Now + 120 Else KeyT[Sc] := Now + 560;
End;

Function KeyHeld(Sc : LongInt) : Boolean;
Begin
  If MonOn Then KeyHeld := KeyDown[Sc And 127]
  Else KeyHeld := KeyT[Sc And 127] > NowMs;
End;

{ etat des deux manettes de la NES (clavier + manettes de jeu) }
Procedure UpdateInput;
Var P, B, N : LongInt;
Begin
  For P := 0 To 1 Do
  Begin
    N := PadBits[P];
    For B := 0 To 7 Do
      If (KeyMap[P, B] > 0) And KeyHeld(KeyMap[P, B]) Then N := N Or (1 Shl B);
    { haut et bas (ou gauche et droite) ensemble : impossible sur la
      croix d'une vraie manette, certains jeux s'y perdent }
    If (N And (NB_UP Or NB_DOWN)) = (NB_UP Or NB_DOWN) Then N := N And Not (NB_UP Or NB_DOWN);
    If (N And (NB_LEFT Or NB_RIGHT)) = (NB_LEFT Or NB_RIGHT) Then N := N And Not (NB_LEFT Or NB_RIGHT);
    PadState[P] := N;
  End;
End;

{ code de balayage de la lettre C dans la disposition du clavier }
Function ScanOf(C : Char; Def : LongInt) : LongInt;
Var Sc, V : LongInt;
Begin
  ScanOf := Def;
  For Sc := 2 To 53 Do
  Begin
    V := KKbdCtl(8, Sc);
    If (V = Ord(C)) Or (V = Ord(C) - 32) Then
    Begin
      ScanOf := Sc;
      Exit;
    End;
  End;
End;

Procedure DefaultKeys(P : LongInt);
Var B : LongInt;
Begin
  If P = 0 Then
  Begin
    For B := 0 To 7 Do KeyMap[0, B] := DefKey1[B];
    KeyMap[0, 0] := ScanOf('x', $2D);
    KeyMap[0, 1] := ScanOf('z', $2C);
  End
  Else
  Begin
    For B := 0 To 7 Do KeyMap[1, B] := DefKey2[B];
    KeyMap[1, 0] := ScanOf('g', $22); KeyMap[1, 1] := ScanOf('f', $21);
    KeyMap[1, 2] := ScanOf('t', $14); KeyMap[1, 3] := ScanOf('y', $15);
    KeyMap[1, 4] := ScanOf('i', $17); KeyMap[1, 5] := ScanOf('k', $25);
    KeyMap[1, 6] := ScanOf('j', $24); KeyMap[1, 7] := ScanOf('l', $26);
  End;
End;

{ nom d'une touche }
Function KeyName(Sc : LongInt) : String;
Var S : String; V : LongInt;
Begin
  S := '';
  Case Sc Of
    0 : S := '(aucune)';
    $01 : S := #144'chap';
    $0E : S := 'Retour arri'#138're';
    $0F : S := 'Tab';
    $1C : S := 'Entr'#130'e';
    $1D : S := 'Ctrl';
    $2A : S := 'Maj gauche';
    $36 : S := 'Maj droite';
    $38 : S := 'Alt';
    $39 : S := 'Espace';
    $3A : S := 'Verr Maj';
    $45 : S := 'Verr Num';
    $46 : S := 'Arr'#136't d'#130'fil';
    $47 : S := 'Origine';
    $48 : S := 'Fl'#138'che haut';
    $49 : S := 'Page pr'#130'c.';
    $4A : S := '- (pav'#130')';
    $4B : S := 'Fl'#138'che gauche';
    $4C : S := '5 (pav'#130')';
    $4D : S := 'Fl'#138'che droite';
    $4E : S := '+ (pav'#130')';
    $4F : S := 'Fin';
    $50 : S := 'Fl'#138'che bas';
    $51 : S := 'Page suiv.';
    $52 : S := 'Inser';
    $53 : S := 'Suppr';
    $57 : S := 'F11';
    $58 : S := 'F12';
  End;
  If (S = '') And (Sc >= $3B) And (Sc <= $44) Then S := 'F' + IStr(Sc - $3A);
  If S = '' Then
  Begin
    V := KKbdCtl(8, Sc);
    If (V > 32) And (V < 256) Then
    Begin
      If (V >= Ord('a')) And (V <= Ord('z')) Then V := V - 32;
      S := Chr(V);
    End
    Else S := 'Touche ' + IStr(Sc);
  End;
  KeyName := S;
End;

Function BtnName(B : LongInt) : String;
Begin
  Case B Of
    0 : BtnName := 'A';
    1 : BtnName := 'B';
    2 : BtnName := 'Select';
    3 : BtnName := 'Start';
    4 : BtnName := 'Haut';
    5 : BtnName := 'Bas';
    6 : BtnName := 'Gauche';
  Else
    BtnName := 'Droite';
  End;
End;

{ ==================================================================== }
{ Image : recopie de l'image de la NES (FrameBuf, couleurs 0 a 63)      }
{ dans une image de la taille de la fenetre, puis GpiDrawBits           }
{ ==================================================================== }

Var
  OutMode : LongInt;                   { 0 : 24 bits ; 1 : 8 bits, 64 couleurs ; 2 : 16 couleurs tramees }
  OutBuf : PBytes;
  OutMax : LongInt;
  Bmi : Array[0..16 + 256 * 4 - 1] Of Byte;
  Pal24, Pal24D : Array[0..511] Of LongInt;
  DitA, DitB, DitT : Array[0..63] Of LongInt;
  DitTab : Array[0..1023] Of Byte;    { couleur tramee : (Y And 3) * 256 + (X And 3) * 64 + couleur }
  XMap, YMap : Array[0..2047] Of LongInt;
  AreaW, AreaH, ImgX, ImgY, ImgW, ImgH, ImgTop, ImgLines, OutStride : LongInt;
  LastEmph : LongInt;

{ palette de la NES avec les 8 accentuations (bits 5, 6, 7 de $2001 :
  rouge, vert, bleu ; les autres composantes sont attenuees) }
Procedure InitPal;
Var E, I, C, R, G, B : LongInt;
Begin
  For E := 0 To 7 Do
    For I := 0 To 63 Do
    Begin
      C := NesRgb[I];
      R := (C Shr 16) And 255; G := (C Shr 8) And 255; B := C And 255;
      If (E And 1) <> 0 Then Begin G := G * 209 Div 256; B := B * 209 Div 256; End;
      If (E And 2) <> 0 Then Begin R := R * 209 Div 256; B := B * 209 Div 256; End;
      If (E And 4) <> 0 Then Begin R := R * 209 Div 256; G := G * 209 Div 256; End;
      { une couleur par defaut de PM serait changee en couleur du VGA par
        GpiDrawBits : on l'evite d'une unite }
      C := (R Shl 16) Or (G Shl 8) Or B;
      For R := 0 To 15 Do
        If C = DefTab[R] Then C := C Xor 1;
      If C = 0 Then C := $010101;
      Pal24[E * 64 + I] := C;
      R := (C Shr 16) And 255; G := (C Shr 8) And 255; B := C And 255;
      Pal24D[E * 64 + I] := ((R * 3 Div 4) Shl 16) Or ((G * 3 Div 4) Shl 8) Or (B * 3 Div 4) Or $010101;
    End;
End;

Function Dist(A, B : LongInt) : LongInt;
Var R, G, Bl : LongInt;
Begin
  R := ((A Shr 16) And 255) - ((B Shr 16) And 255);
  G := ((A Shr 8) And 255) - ((B Shr 8) And 255);
  Bl := (A And 255) - (B And 255);
  Dist := R * R * 3 + G * G * 4 + Bl * Bl * 2;
End;

{ ecran de 16 couleurs : chaque couleur de la NES devient un melange
  tramee (matrice de Bayer 4 x 4) de deux couleurs du VGA }
Procedure InitDither;
Var I, A, B, T, C, M, D, Best, R, G, Bl : LongInt;
Begin
  For I := 0 To 63 Do
  Begin
    Best := $7FFFFFFF;
    DitA[I] := 7; DitB[I] := 7; DitT[I] := 0;
    For A := 0 To 15 Do
      For B := A To 15 Do
        For T := 0 To 16 Do
        Begin
          C := Vga16[PmVga[A]]; M := Vga16[PmVga[B]];
          R := (((C Shr 16) And 255) * (16 - T) + ((M Shr 16) And 255) * T) Div 16;
          G := (((C Shr 8) And 255) * (16 - T) + ((M Shr 8) And 255) * T) Div 16;
          Bl := ((C And 255) * (16 - T) + (M And 255) * T) Div 16;
          D := Dist((R Shl 16) Or (G Shl 8) Or Bl, NesRgb[I]);
          { un melange de couleurs eloignees fait du bruit : penalite }
          If (T > 0) And (T < 16) Then D := D + Dist(C, M) Div 12;
          If D < Best Then
          Begin
            Best := D;
            DitA[I] := A; DitB[I] := B; DitT[I] := T;
          End;
        End;
  End;
  { point trame de chaque couleur selon la rangee et la colonne (Y And 3,
    X And 3) de la matrice }
  For A := 0 To 3 Do
    For B := 0 To 3 Do
      For I := 0 To 63 Do
        If Bayer[A * 4 + B] < DitT[I] Then DitTab[A * 256 + B * 64 + I] := DitB[I]
        Else DitTab[A * 256 + B * 64 + I] := DitA[I];
End;

{ en-tete de l'image de sortie (W x H, Bits par point) }
Procedure SetBmi(W, H : LongInt);
Var I, A, C : LongInt;
Begin
  WrL(LongInt(@Bmi), 16);
  WrL(LongInt(@Bmi) + 4, W);
  WrL(LongInt(@Bmi) + 8, H);
  WrW(LongInt(@Bmi) + 12, 1);
  If OutMode = 0 Then WrW(LongInt(@Bmi) + 14, 24) Else WrW(LongInt(@Bmi) + 14, 8);
  For I := 0 To 255 Do
  Begin
    C := 0;
    If OutMode = 1 Then C := Pal24[(LastEmph And 7) * 64 + (I And 63)]
    Else If (OutMode = 2) And (I < 16) Then C := DefTab[I];
    A := LongInt(@Bmi) + 16 + I * 4;
    WrB(A, C And 255); WrB(A + 1, (C Shr 8) And 255); WrB(A + 2, (C Shr 16) And 255); WrB(A + 3, 0);
  End;
End;

{ place de l'image dans la zone (AreaW x AreaH) : la plus grande qui
  garde les proportions }
Procedure Layout;
Var W, H, K : LongInt;
Begin
  If FullScr Then
  Begin
    AreaW := CliW; AreaH := CliH;
  End
  Else
  Begin
    AreaW := CliW; AreaH := MaxL(1, CliH - StatH);
  End;
  If Over240 Then
  Begin
    ImgTop := 0; ImgLines := 240;
  End
  Else
  Begin
    ImgTop := 8; ImgLines := 224;
  End;
  H := AreaH;
  W := H * 256 Div ImgLines;
  If W > AreaW Then
  Begin
    W := AreaW;
    H := W * ImgLines Div 256;
  End;
  { en plein ecran : facteur entier s'il en tient un (pas de points
    inegaux) }
  If FullScr And (H >= ImgLines) Then
  Begin
    K := H Div ImgLines;
    If 256 * K <= AreaW Then
    Begin
      H := ImgLines * K; W := 256 * K;
    End;
  End;
  If W > 2048 Then W := 2048;
  If H > 2048 Then H := 2048;
  If W < 1 Then W := 1;
  If H < 1 Then H := 1;
  ImgW := W; ImgH := H;
  ImgX := (AreaW - W) Div 2;
  If FullScr Then ImgY := (AreaH - H) Div 2 Else ImgY := StatH + (AreaH - H) Div 2;
  For K := 0 To W - 1 Do XMap[K] := K * 256 Div W;
  For K := 0 To H - 1 Do YMap[K] := ImgTop + K * ImgLines Div H;
  If OutMode = 0 Then OutStride := (W * 3 + 3) And Not 3 Else OutStride := (W + 3) And Not 3;
  If OutStride * H + 8 > OutMax Then
  Begin
    { ne devrait pas arriver (tampon de la taille de l'ecran) }
    ImgH := (OutMax - 8) Div OutStride;
    H := ImgH;
  End;
  SetBmi(W, H);
End;

{ copie de N mots de 4 octets (REP MOVSD : Move copie octet par octet,
  comme CopyL de 1942.PAS) }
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

{ une rangee de l'image de sortie (ImgW points depuis la rangee de
  FrameBuf a l'adresse Src) : 24 bits par la palette Pal (Pal24 ou
  Pal24D, accentuation comprise), 8 bits (indices), ou 16 couleurs par
  la table DitTab de la rangee (Y And 3) }
Procedure Row24(A, Src, Pal : LongInt); Register;
Var X : LongInt;
Begin
  For X := 0 To ImgW - 1 Do
  Begin
    PLong(A)^ := PLong(Pal + (PByte(Src + XMap[X])^ And 63) Shl 2)^;
    Inc(A, 3);
  End;
End;

Procedure Row8(A, Src : LongInt); Register;
Var X : LongInt;
Begin
  For X := 0 To ImgW - 1 Do
    PByte(A + X)^ := PByte(Src + XMap[X])^ And 63;
End;

Procedure Row16(A, Src, Tab : LongInt); Register;
Var X : LongInt;
Begin
  For X := 0 To ImgW - 1 Do
    PByte(A + X)^ := PByte(Tab + ((X And 3) Shl 6) + (PByte(Src + XMap[X])^ And 63))^;
End;

{ image de sortie depuis FrameBuf ; rangees du bas vers le haut (bitmap
  de PM), une rangee identique a la precedente est recopiee }
Procedure RenderOut;
Var Y, R, Sy, A, E, Prev : LongInt; Scan, Dark : Boolean;
Begin
  If OutBuf = Nil Then Exit;
  E := (Emph Shr 5) And 7;
  If (OutMode = 1) And (E <> LastEmph) Then
  Begin
    LastEmph := E;
    SetBmi(ImgW, ImgH);
  End;
  Scan := (Filter = 1) And (ImgH >= ImgLines * 2);
  Prev := -1;
  For R := 0 To ImgH - 1 Do
  Begin
    Y := ImgH - 1 - R;
    Sy := YMap[Y];
    A := LongInt(OutBuf) + R * OutStride;
    Dark := Scan And (Y > 0) And (YMap[Y - 1] = Sy);
    If (Sy = Prev) And Not Dark And Not Scan And (OutMode <> 2) Then
      CopyL(A - OutStride, A, OutStride Shr 2)
    Else If OutMode = 0 Then
    Begin
      If Dark Then Row24(A, LongInt(@FrameBuf[Sy * 256]), LongInt(@Pal24D[E * 64]))
      Else Row24(A, LongInt(@FrameBuf[Sy * 256]), LongInt(@Pal24[E * 64]));
    End
    Else If OutMode = 1 Then Row8(A, LongInt(@FrameBuf[Sy * 256]))
    Else Row16(A, LongInt(@FrameBuf[Sy * 256]), LongInt(@DitTab[(Y And 3) * 256]));
    Prev := Sy;
  End;
End;

Procedure Blit(Hps : LongInt);
Var P : Array[0..7] Of LongInt;
Begin
  If OutBuf = Nil Then Exit;
  P[0] := ImgX; P[1] := ImgY; P[2] := ImgX + ImgW; P[3] := ImgY + ImgH;
  P[4] := 0; P[5] := 0; P[6] := ImgW; P[7] := ImgH;
  Dummy := GpiDrawBits(Hps, LongInt(OutBuf), LongInt(@Bmi), 4, LongInt(@P), $CC, 0);
End;

Procedure FillR(Hps, X1, Y1, X2, Y2, C : LongInt);
Var Rc : Array[0..3] Of LongInt;
Begin
  If (X2 <= X1) Or (Y2 <= Y1) Then Exit;
  Rc[0] := X1; Rc[1] := Y1; Rc[2] := X2; Rc[3] := Y2;
  Dummy := WinFillRect(Hps, LongInt(@Rc), C);
End;

Procedure TextAt(Hps, X1, Y1, X2, Y2 : LongInt; S : String; Fg, Bg, Fl : LongInt);
Var Rc : Array[0..3] Of LongInt; B : Array[0..259] Of Byte;
Begin
  Rc[0] := X1; Rc[1] := Y1; Rc[2] := X2; Rc[3] := Y2;
  PutZ(LongInt(@B), S);
  Dummy := WinDrawText(Hps, Length(S), LongInt(@B), LongInt(@Rc), Fg, Bg, Fl);
End;

{ bords noirs autour de l'image }
Procedure DrawBorders(Hps : LongInt);
Var Y0 : LongInt;
Begin
  If FullScr Then Y0 := 0 Else Y0 := StatH;
  FillR(Hps, 0, Y0, CliW, ImgY, CLR_BLACK);
  FillR(Hps, 0, ImgY + ImgH, CliW, CliH, CLR_BLACK);
  FillR(Hps, 0, ImgY, ImgX, ImgY + ImgH, CLR_BLACK);
  FillR(Hps, ImgX + ImgW, ImgY, CliW, ImgY + ImgH, CLR_BLACK);
End;

{ case en creux de la ligne d'etat }
Procedure StatBox(Hps, X1, X2 : LongInt; S : String);
Begin
  FillR(Hps, X1, 3, X2, 4, CLR_WHITE);
  FillR(Hps, X2 - 1, 3, X2, StatH - 3, CLR_WHITE);
  FillR(Hps, X1, StatH - 4, X2, StatH - 3, CLR_DARKGRAY);
  FillR(Hps, X1, 3, X1 + 1, StatH - 3, CLR_DARKGRAY);
  FillR(Hps, X1 + 1, 4, X2 - 1, StatH - 4, CLR_PALEGRAY);
  TextAt(Hps, X1 + 5, 4, X2 - 3, StatH - 4, S, CLR_BLACK, CLR_PALEGRAY, DT_LEFT Or DT_VCENTER);
End;

Procedure DrawStatus(Hps : LongInt);
Var W1, W3, W4, X : LongInt;
Begin
  If FullScr Then Exit;
  FillR(Hps, 0, 0, CliW, StatH, CLR_PALEGRAY);
  FillR(Hps, 0, StatH - 1, CliW, StatH, CLR_WHITE);
  W1 := 80; W3 := 64; W4 := 92;
  If CliW < 420 Then W4 := 0;
  StatBox(Hps, 2, 2 + W1, StatTxt[0]);
  X := CliW - 2 - W3 - W4;
  StatBox(Hps, 4 + W1, X - 2, StatTxt[1]);
  StatBox(Hps, X, X + W3, StatTxt[2]);
  If W4 > 0 Then StatBox(Hps, X + W3 + 2, CliW - 2, StatTxt[3]);
  StatDirty := False;
End;

{ ecran sans ROM : titre et rappel de la commande Ouvrir }
Procedure DrawIdle(Hps : LongInt);
Var Cy : LongInt;
Begin
  FillR(Hps, ImgX, ImgY, ImgX + ImgW, ImgY + ImgH, CLR_DARKBLUE);
  Cy := ImgY + ImgH Div 2;
  TextAt(Hps, ImgX, Cy + 12, ImgX + ImgW, Cy + 36, AppName, CLR_WHITE, CLR_DARKBLUE, DT_CENTER Or DT_VCENTER);
  TextAt(Hps, ImgX, Cy - 12, ImgX + ImgW, Cy + 8, 'Aucune ROM n''est charg'#130'e.', CLR_PALEGRAY, CLR_DARKBLUE,
         DT_CENTER Or DT_VCENTER);
  TextAt(Hps, ImgX, Cy - 34, ImgX + ImgW, Cy - 14, 'Fichier - Ouvrir une ROM (Ctrl+O)', CLR_PALEGRAY, CLR_DARKBLUE,
         DT_CENTER Or DT_VCENTER);
End;

{ images par seconde dans un coin (plein ecran) }
Procedure DrawOsd(Hps : LongInt);
Begin
  If FullScr And ShowFps And RomLoaded Then
    TextAt(Hps, 4, CliH - 20, 100, CliH - 2, IStr(FpsVal) + ' im/s', CLR_WHITE, CLR_BLACK, DT_LEFT Or DT_VCENTER);
End;
{ ==================================================================== }
{ Boites de dialogue (fenetres de PM grises, comme les autres            }
{ applications d'OS2-Zero)                                              }
{ ==================================================================== }

Const
  DK_FILE = 1; DK_KEYS = 2; DK_SOUND = 3; DK_DIR = 4; DK_ABOUT = 5;
  { controles }
  ID_EF = 20; ID_LIST = 21; ID_DEF = 22;
  ID_P1 = 30; ID_P2 = 31; ID_CHANGE = 32; ID_CLEAR = 33; ID_KDEF = 34; ID_PADUSE = 35; ID_PROMPT = 36;
  ID_PAD1 = 37; ID_PAD2 = 38;
  ID_SNDON = 40; ID_VOL = 41; ID_CH0 = 42;   { 42 a 46 : canaux }

Var
  DlgKind : LongInt;
  { boite Manettes et clavier }
  KdMap : Array[0..1, 0..7] Of LongInt;
  KdPl, KdCap, KdCapBtn : LongInt;
  KdCapMon : Boolean;
  KdRadio : Array[0..1] Of LongInt;
  KdSave : Array[0..7] Of LongInt;
  KdPrompt, KdUse : LongInt;
  { boite Son }
  SdOn, SdVol : LongInt;
  SdCh : Array[0..4] Of LongInt;

Function DlgOpen(Kind : LongInt; Title : String; W, H : LongInt) : Boolean;
Var Fl, X, Y : LongInt; Rc : Array[0..3] Of LongInt;
Begin
  DlgKind := Kind;
  Fl := FCF_TITLEBAR Or FCF_SYSMENU Or FCF_DLGBORDER;
  DlgCl := 0; DlgW := W; DlgH := H;
  DlgFr := WinCreateStdWindow(HWND_DESKTOP, 0, LongInt(@Fl), Z('NESDLG'), Z2(Title), 0, 0, 0, LongInt(@DlgCl));
  DlgOpen := DlgFr <> 0;
  If DlgFr = 0 Then Exit;
  Rc[0] := 0; Rc[1] := 0; Rc[2] := W; Rc[3] := H;
  Dummy := WinCalcFrameRect(DlgFr, LongInt(@Rc), 0);
  W := Rc[2] - Rc[0]; H := Rc[3] - Rc[1];
  X := MaxL(0, (WinQuerySysValue(HWND_DESKTOP, SV_CXSCREEN) - W) Div 2);
  Y := MaxL(0, (WinQuerySysValue(HWND_DESKTOP, SV_CYSCREEN) - H) Div 2);
  Dummy := WinSetWindowPos(DlgFr, HWND_TOP, X, Y, W, H, SWP_SIZE Or SWP_MOVE Or SWP_ZORDER Or SWP_SHOW Or SWP_ACTIVATE);
End;

Function DlgRun(Focus : LongInt) : LongInt;
Begin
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
  DlgFr := 0; DlgKind := 0;
End;

Function Ctl(Cls, Txt : LongInt; Style, X, Y, W, H, Id : LongInt) : LongInt;
Begin
  Ctl := WinCreateWindow(DlgCl, Cls, Txt, Style Or WS_VISIBLE, X, Y, W, H, DlgCl, HWND_TOP, Id, 0, 0);
End;

Procedure Gray(H : LongInt);
Var C : LongInt;
Begin
  C := CLR_PALEGRAY;
  Dummy := WinSetPresParam(H, 4, 4, LongInt(@C));
End;

Function Lbl(S : String; X, Y, W, H, Id : LongInt) : LongInt;
Var C : LongInt;
Begin
  C := Ctl(WC_STATIC, Z(S), SS_TEXT Or DT_VCENTER, X, Y, W, H, Id);
  Gray(C);
  Lbl := C;
End;

Function GroupBox(S : String; X, Y, W, H : LongInt) : LongInt;
Var C : LongInt;
Begin
  C := Ctl(WC_STATIC, Z(S), SS_GROUPBOX, X, Y, W, H, 0);
  Gray(C);
  GroupBox := C;
End;

Function Btn(S : String; Style, X, Y, W, H, Id : LongInt) : LongInt;
Var C : LongInt;
Begin
  C := Ctl(WC_BUTTON, Z(S), WS_TABSTOP Or Style, X, Y, W, H, Id);
  If (Style And 15) <> 0 Then Gray(C);
  Btn := C;
End;

Procedure OkCancel;
Begin
  Dummy := Btn('OK', BS_PUSHBUTTON Or BS_DEFAULT, DlgW - 208, 8, 96, 26, ID_OK);
  Dummy := Btn('Annuler', BS_PUSHBUTTON, DlgW - 104, 8, 96, 26, ID_CANCEL);
End;

Function CtlText(H : LongInt) : String;
Var N : LongInt; B : Array[0..259] Of Byte; S : String;
Begin
  N := WinQueryWindowText(H, 250, LongInt(@B));
  S := '';
  While (Length(S) < N) And (B[Length(S)] <> 0) Do S := S + Chr(B[Length(S)]);
  CtlText := S;
End;

Procedure SetCheck(H : LongInt; On : Boolean);
Begin
  Dummy := WinSendMsg(H, BM_SETCHECK, Ord(On), 0);
End;

Function IsChecked(H : LongInt) : Boolean;
Begin
  IsChecked := WinSendMsg(H, BM_QUERYCHECK, 0, 0) <> 0;
End;

Procedure DlgPaint(H : LongInt);
Var Hps, X, Y : LongInt; Rc : Array[0..3] Of LongInt;
Begin
  Hps := WinBeginPaint(H, 0, 0);
  Dummy := WinQueryWindowRect(H, LongInt(@Rc));
  Dummy := WinFillRect(Hps, LongInt(@Rc), CLR_PALEGRAY);
  If DlgKind = DK_ABOUT Then
  Begin
    { manette de la console dessinee : corps gris, croix noire, boutons
      Select et Start, boutons B et A rouges }
    X := 18; Y := DlgH - 112;
    FillR(Hps, X, Y, X + 124, Y + 56, CLR_BLACK);
    FillR(Hps, X + 2, Y + 2, X + 122, Y + 54, CLR_DARKGRAY);
    FillR(Hps, X + 4, Y + 4, X + 120, Y + 44, CLR_PALEGRAY);
    FillR(Hps, X + 4, Y + 46, X + 120, Y + 52, CLR_WHITE);
    FillR(Hps, X + 14, Y + 20, X + 38, Y + 28, CLR_BLACK);
    FillR(Hps, X + 22, Y + 12, X + 30, Y + 36, CLR_BLACK);
    FillR(Hps, X + 48, Y + 14, X + 76, Y + 34, CLR_DARKGRAY);
    FillR(Hps, X + 51, Y + 20, X + 61, Y + 24, CLR_BLACK);
    FillR(Hps, X + 64, Y + 20, X + 74, Y + 24, CLR_BLACK);
    FillR(Hps, X + 82, Y + 16, X + 96, Y + 30, CLR_DARKRED);
    FillR(Hps, X + 84, Y + 18, X + 94, Y + 28, CLR_RED);
    FillR(Hps, X + 100, Y + 16, X + 114, Y + 30, CLR_DARKRED);
    FillR(Hps, X + 102, Y + 18, X + 112, Y + 28, CLR_RED);
    TextAt(Hps, X + 84, Y + 4, X + 96, Y + 16, 'B', CLR_BLACK, CLR_PALEGRAY, DT_CENTER Or DT_VCENTER);
    TextAt(Hps, X + 102, Y + 4, X + 114, Y + 16, 'A', CLR_BLACK, CLR_PALEGRAY, DT_CENTER Or DT_VCENTER);
    { cordon }
    FillR(Hps, X + 60, Y + 56, X + 64, Y + 80, CLR_DARKGRAY);
  End;
  Dummy := WinEndPaint(Hps);
End;

{ ---------------------------------------------- Ouvrir une ROM }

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
  If FdN > 399 Then Exit;
  FdItem[FdN] := S; Inc(FdN);
  Dummy := WinSendMsg(DlgLb, LM_INSERTITEM, -1, Z(S));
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
          Else If ((A And $10) = 0) And ((FdMask = '*.*') Or FdMatch(S, FdMask)) Then FdAdd(S);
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
  Dummy := WinSetWindowText(DlgDl, Z(FdDir + FdMask));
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
  While (S <> '') And (S[1] = ' ') Do Delete(S, 1, 1);
  While (S <> '') And (S[Length(S)] = ' ') Do Delete(S, Length(S), 1);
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
  If DirExists(S) Then
  Begin
    FdDir := S + '\'; FdFill;
    Exit;
  End;
  FdRes := S;
  FdChoose := True;
End;

Function FileDialog(Var Name : String) : Boolean;
Var W, H : LongInt; S : String;
Begin
  FileDialog := False;
  W := 440; H := 330;
  If Not DlgOpen(DK_FILE, 'Ouvrir une ROM', W, H) Then Exit;
  Dummy := Lbl('Nom du fichier :', 10, H - 28, W - 20, 20, 10);
  DlgEf := Ctl(WC_ENTRYFIELD, 0, WS_TABSTOP Or ES_AUTOSCROLL Or ES_MARGIN, 10, H - 52, W - 20, 20, ID_EF);
  Dummy := WinSendMsg(DlgEf, EM_SETTEXTLIMIT, 250, 0);
  Dummy := Lbl('R'#130'pertoire :', 10, H - 78, 100, 20, 11);
  DlgDl := Lbl('', 110, H - 78, W - 120, 20, 12);
  DlgLb := Ctl(WC_LISTBOX, 0, WS_TABSTOP, 10, 44, W - 20, H - 44 - 86, ID_LIST);
  Dummy := Btn('Ouvrir', BS_PUSHBUTTON Or BS_DEFAULT, W - 208, 8, 96, 26, ID_OK);
  Dummy := Btn('Annuler', BS_PUSHBUTTON, W - 104, 8, 96, 26, ID_CANCEL);
  FdMask := '*.NES';
  FdDir := DirOf(Name);
  If FdDir = '' Then FdDir := CurDir;
  S := BaseName(Name);
  FdFill;
  Dummy := WinSetWindowText(DlgEf, Z(S));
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
    If FdItem[I][1] <> '[' Then Dummy := WinSetWindowText(DlgEf, Z(FdItem[I]));
End;

{ ---------------------------------------- Manettes et clavier }

{ ligne de la liste : nom du bouton, puis la touche en colonne }
Function KdLine(B : LongInt) : String;
Var S : String;
Begin
  S := BtnName(B);
  While Length(S) < 10 Do S := S + ' ';
  KdLine := S + ': ' + KeyName(KdMap[KdPl, B]);
End;

Procedure KdFill;
Var B : LongInt;
Begin
  Dummy := WinSendMsg(DlgLb, LM_DELETEALL, 0, 0);
  For B := 0 To 7 Do
    Dummy := WinSendMsg(DlgLb, LM_INSERTITEM, -1, Z(KdLine(B)));
  Dummy := WinSendMsg(DlgLb, LM_SELECTITEM, 0, 1);
  SetCheck(KdRadio[0], KdPl = 0);
  SetCheck(KdRadio[1], KdPl = 1);
End;

Procedure KdRefresh(Sel : LongInt);
Begin
  Dummy := WinSendMsg(DlgLb, LM_SETITEMTEXT, Sel, Z(KdLine(Sel)));
  Dummy := WinSendMsg(DlgLb, LM_SELECTITEM, Sel, 1);
End;

Procedure KdCapEnd(Sc : LongInt);
Begin
  If KdCapMon Then
  Begin
    Dummy := KMonIo(0, 0, 0);
    KdCapMon := False;
  End;
  Dummy := WinStopTimer(Hab, DlgCl, 2);
  KdCap := 0;
  If (Sc > 0) And (Sc <> 1) Then
  Begin
    KdMap[KdPl, KdCapBtn] := Sc;
    KdRefresh(KdCapBtn);
  End;
  Dummy := WinSetWindowText(KdPrompt, Z('Choisissez un bouton puis Changer.'));
  Dummy := WinSetFocus(HWND_DESKTOP, DlgLb);
End;

Procedure KdCapStart;
Var I : LongInt;
Begin
  I := WinSendMsg(DlgLb, LM_QUERYSELECTION, -1, 0);
  If (I < 0) Or (I > 7) Then Exit;
  KdCapBtn := I;
  KdCap := 1;
  CapSc := -1;
  KeysClear;
  Dummy := WinSetWindowText(KdPrompt, Z('Appuyez sur la touche (' + BtnName(I) + ')... '#144'chap : annuler'));
  { avec le moniteur, Maj, Ctrl et Alt se choisissent aussi }
  KdCapMon := False;
  If Not MonBusy Then
    If KMonIo(0, 0, 1) = 0 Then KdCapMon := True;
  Dummy := WinStartTimer(Hab, DlgCl, 2, 30);
  Dummy := WinSetFocus(HWND_DESKTOP, DlgCl);
End;

Procedure KeysCommand(Id : LongInt);
Var I : LongInt;
Begin
  Case Id Of
    ID_OK : DlgEnd := ID_OK;
    ID_CANCEL : DlgEnd := ID_CANCEL;
    ID_CHANGE : KdCapStart;
    ID_CLEAR :
      Begin
        I := WinSendMsg(DlgLb, LM_QUERYSELECTION, -1, 0);
        If (I >= 0) And (I <= 7) Then
        Begin
          KdMap[KdPl, I] := 0;
          KdRefresh(I);
        End;
      End;
    ID_KDEF :
      Begin
        For I := 0 To 7 Do KdSave[I] := KeyMap[KdPl, I];
        DefaultKeys(KdPl);
        For I := 0 To 7 Do
        Begin
          KdMap[KdPl, I] := KeyMap[KdPl, I];
          KeyMap[KdPl, I] := KdSave[I];
        End;
        KdFill;
      End;
  End;
End;

Procedure KeysControl(Mp1 : LongInt);
Var Id : LongInt;
Begin
  Id := Lo16(Mp1);
  If ((Id = ID_P1) Or (Id = ID_P2)) And (Hi16(Mp1) = BN_CLICKED) Then
  Begin
    KdPl := Id - ID_P1;
    KdFill;
  End
  Else If (Id = ID_LIST) And (Hi16(Mp1) = LN_ENTER) Then KdCapStart;
End;

Function PadLine(I : LongInt) : String;
Var S : String;
Begin
  If PadOk = 0 Then
  Begin
    If GpMod = 0 Then S := 'GAMEPAD.DLL absente' Else S := 'pilote de manettes indisponible';
  End
  Else
  Begin
    S := PadName(I);
    PadPoll;
    If (S = '') Or Not PadConn[I] Then
    Begin
      If PadUse Then S := 'non branch'#130'e' Else S := 'non utilis'#130'e';
    End;
  End;
  PadLine := 'Manette ' + IStr(I + 1) + ' : ' + S;
End;

Procedure KeysDialog;
Var W, H, P, B : LongInt;
Begin
  W := 430; H := 362;
  For P := 0 To 1 Do
    For B := 0 To 7 Do KdMap[P, B] := KeyMap[P, B];
  KdPl := 0; KdCap := 0; KdCapMon := False;
  If Not DlgOpen(DK_KEYS, 'Manettes et clavier', W, H) Then Exit;
  Dummy := GroupBox('Clavier', 8, 150, W - 16, H - 156);
  KdRadio[0] := Btn('Joueur ~1', BS_RADIOBUTTON, 20, H - 50, 100, 20, ID_P1);
  KdRadio[1] := Btn('Joueur ~2', BS_RADIOBUTTON, 130, H - 50, 100, 20, ID_P2);
  DlgLb := Ctl(WC_LISTBOX, 0, WS_TABSTOP, 20, 160, 250, H - 216, ID_LIST);
  Dummy := Btn('~Changer...', BS_PUSHBUTTON, 284, H - 82, 128, 26, ID_CHANGE);
  Dummy := Btn('~Effacer', BS_PUSHBUTTON, 284, H - 114, 128, 26, ID_CLEAR);
  Dummy := Btn('~Par d'#130'faut', BS_PUSHBUTTON, 284, H - 146, 128, 26, ID_KDEF);
  KdPrompt := Ctl(WC_STATIC, Z('Choisissez un bouton puis Changer.'), SS_TEXT Or $4000, 284, 160, 132, 50, ID_PROMPT);
  Gray(KdPrompt);
  Dummy := GroupBox('Manettes de jeu', 8, 44, W - 16, 100);
  KdUse := Btn('~Utiliser les manettes de jeu (GAMEPAD.DLL)', BS_AUTOCHECKBOX, 20, 106, W - 40, 20, ID_PADUSE);
  SetCheck(KdUse, PadUse);
  Dummy := Lbl(PadLine(0), 20, 80, W - 40, 20, ID_PAD1);
  Dummy := Lbl(PadLine(1), 20, 56, W - 40, 20, ID_PAD2);
  OkCancel;
  KdFill;
  If DlgRun(DlgLb) = ID_OK Then
  Begin
    For P := 0 To 1 Do
      For B := 0 To 7 Do KeyMap[P, B] := KdMap[P, B];
    PadUse := IsChecked(KdUse);
    For P := 0 To 1 Do
    Begin
      LastErr := '';
      For B := 0 To 7 Do LastErr := LastErr + IStr(KeyMap[P, B]) + ' ';
      PrfPut('KEYS' + IStr(P + 1), LastErr);
    End;
    LastErr := '';
    PrfPut('PAD', IStr(Ord(PadUse)));
  End;
  If KdCap <> 0 Then KdCapEnd(0);
  DlgClose;
End;

{ capture d'une touche : WM_CHAR (sans moniteur) ou minuterie }
Function KeysChar(H, Msg, Mp1, Mp2 : LongInt) : Boolean;
Var Fl, Sc : LongInt;
Begin
  KeysChar := False;
  If KdCap = 0 Then Exit;
  KeysChar := True;
  Fl := Lo16(Mp1);
  If (Fl And KC_KEYUP) <> 0 Then Exit;
  If KdCapMon Then Exit;
  Sc := (Mp1 Shr 24) And 255;
  If Sc > 0 Then KdCapEnd(Sc);
End;

Procedure KeysTimer;
Begin
  If (KdCap = 0) Or Not KdCapMon Then Exit;
  MonPoll(True);
  If CapSc > 0 Then KdCapEnd(CapSc);
End;

{ ------------------------------------------------------------- Son }

Procedure SoundDialog;
Var W, H, K, Hs, Hv : LongInt; Ch : Array[0..4] Of LongInt;
Begin
  W := 380; H := 262;
  If Not DlgOpen(DK_SOUND, 'Son', W, H) Then Exit;
  Hs := Btn('~Activer le son', BS_AUTOCHECKBOX, 16, H - 36, 220, 20, ID_SNDON);
  SetCheck(Hs, SndOn);
  Dummy := Lbl('Volume :', 16, H - 68, 80, 20, 0);
  Hv := Ctl(WC_COMBOBOX, 0, WS_TABSTOP Or WS_GROUP Or CBS_DROPDOWNLIST, 100, H - 70, 120, 22, ID_VOL);
  For K := 0 To 10 Do Dummy := WinSendMsg(Hv, LM_INSERTITEM, -1, Z(IStr(K * 10) + ' %'));
  Dummy := WinSendMsg(Hv, LM_SELECTITEM, MinL(10, MaxL(0, (SndVol + 5) Div 10)), 1);
  Dummy := GroupBox('Canaux de l''APU', 8, 72, W - 16, H - 152);
  Ch[0] := Btn('Carr'#130' ~1', BS_AUTOCHECKBOX, 20, H - 118, 150, 20, ID_CH0);
  Ch[1] := Btn('Carr'#130' ~2', BS_AUTOCHECKBOX, 20, H - 142, 150, 20, ID_CH0 + 1);
  Ch[2] := Btn('~Triangle', BS_AUTOCHECKBOX, 20, H - 166, 150, 20, ID_CH0 + 2);
  Ch[3] := Btn('~Bruit', BS_AUTOCHECKBOX, 190, H - 118, 170, 20, ID_CH0 + 3);
  Ch[4] := Btn('~DMC ('#130'chantillons)', BS_AUTOCHECKBOX, 190, H - 142, 170, 20, ID_CH0 + 4);
  For K := 0 To 4 Do SetCheck(Ch[K], (ChanMask And (1 Shl K)) <> 0);
  Dummy := Lbl('Carte : ' + SndCard, 12, 42, W - 24, 20, 0);
  OkCancel;
  If DlgRun(Hs) = ID_OK Then
  Begin
    SndOn := IsChecked(Hs);
    K := WinSendMsg(Hv, LM_QUERYSELECTION, -1, 0);
    If (K >= 0) And (K <= 10) Then SndVol := K * 10;
    ChanMask := 0;
    For K := 0 To 4 Do
      If IsChecked(Ch[K]) Then ChanMask := ChanMask Or (1 Shl K);
    PrfPut('SOUND', IStr(Ord(SndOn)));
    PrfPut('VOLUME', IStr(SndVol));
    PrfPut('CHANNELS', IStr(ChanMask));
  End;
  DlgClose;
End;

{ ----------------------------------------------- Repertoire des ROM }

Procedure DirDialog;
Var W, H : LongInt; S : String;
Begin
  W := 420; H := 116;
  If Not DlgOpen(DK_DIR, 'R'#130'pertoire des ROM', W, H) Then Exit;
  Dummy := Lbl('R'#130'pertoire montr'#130' par la bo'#140'te Ouvrir une ROM :', 10, H - 30, W - 20, 20, 0);
  DlgEf := Ctl(WC_ENTRYFIELD, 0, WS_TABSTOP Or ES_AUTOSCROLL Or ES_MARGIN, 10, H - 56, W - 20, 20, ID_EF);
  Dummy := WinSendMsg(DlgEf, EM_SETTEXTLIMIT, 200, 0);
  Dummy := WinSetWindowText(DlgEf, Z(RomDir));
  Dummy := WinSendMsg(DlgEf, EM_SETSEL, Length(RomDir) Shl 16, 0);
  Dummy := Btn('~Par d'#130'faut', BS_PUSHBUTTON, 10, 8, 110, 26, ID_DEF);
  OkCancel;
  If DlgRun(DlgEf) = ID_OK Then
  Begin
    S := CtlText(DlgEf);
    While (S <> '') And (S[1] = ' ') Do Delete(S, 1, 1);
    While (S <> '') And (S[Length(S)] = ' ') Do Delete(S, Length(S), 1);
    If (S <> '') And (S[Length(S)] <> '\') Then S := S + '\';
    RomDir := S;
    PrfPut('ROMDIR', RomDir);
  End;
  DlgClose;
End;

{ ------------------------------------------------------- A propos }

Procedure AboutDialog;
Var W, H : LongInt;
Begin
  W := 470; H := 214;
  If Not DlgOpen(DK_ABOUT, 'A propos de l'''#130'mulateur NES', W, H) Then Exit;
  Dummy := Lbl(AppName, 160, H - 34, W - 170, 20, 0);
  Dummy := Lbl('OS2-Zero (Presentation Manager)', 160, H - 56, W - 170, 20, 0);
  Dummy := Lbl('Portage de NES.PAS (DEV-COOLS)', 160, H - 84, W - 170, 20, 0);
  Dummy := Lbl('6502, PPU 2C02, APU 2A03', 160, H - 104, W - 170, 20, 0);
  Dummy := Lbl('Mappers 0 1 2 3 4 7 11 34 66 71', 160, H - 124, W - 170, 20, 0);
  Dummy := Lbl('Copyright (C) 2026 Gladir.com', 160, H - 152, W - 170, 20, 0);
  Dummy := Btn('OK', BS_PUSHBUTTON Or BS_DEFAULT, (W - 96) Div 2, 8, 96, 26, ID_OK);
  Dummy := DlgRun(0);
  DlgClose;
End;

{ -------------------------------------- fenetre de toutes les boites }

Function DlgProc(H, Msg, Mp1, Mp2 : LongInt) : LongInt;
Var Fl, Vk : LongInt;
Begin
  DlgProc := 0;
  Case Msg Of
    WM_PAINT : DlgPaint(H);
    WM_TIMER : If DlgKind = DK_KEYS Then KeysTimer;
    WM_CONTROL :
      If DlgKind = DK_FILE Then FileControl(Mp1)
      Else If DlgKind = DK_KEYS Then KeysControl(Mp1);
    WM_COMMAND :
      Begin
        If DlgKind = DK_KEYS Then KeysCommand(Lo16(Mp1))
        Else If (DlgKind = DK_FILE) And (Lo16(Mp1) = ID_OK) Then
        Begin
          If FdChoose(CtlText(DlgEf)) Then DlgEnd := ID_OK;
        End
        Else If (DlgKind = DK_DIR) And (Lo16(Mp1) = ID_DEF) Then
          Dummy := WinSetWindowText(DlgEf, Z('C:\NES\'))
        Else If Lo16(Mp1) = ID_OK Then DlgEnd := ID_OK
        Else If Lo16(Mp1) = ID_CANCEL Then DlgEnd := ID_CANCEL;
      End;
    WM_CHAR :
      Begin
        If (DlgKind = DK_KEYS) And KeysChar(H, Msg, Mp1, Mp2) Then
        Begin
          DlgProc := 1;
          Exit;
        End;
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
{ ==================================================================== }
{ Menus                                                                 }
{ ==================================================================== }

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
  MenuOpen := MenuLen;
  MW(0); MW(0); MW(0);
End;

Procedure MenuClose(H, Count : LongInt);
Begin
  WrW(LongInt(@MenuT) + H, MenuLen - H);
  WrW(LongInt(@MenuT) + H + 4, Count);
End;

Procedure MItem(Style, Attr, Id : LongInt; S : String);
Var K : LongInt;
Begin
  MW(Style); MW(Attr); MW(Id);
  If (Style And MIS_SEPARATOR) = 0 Then
  Begin
    For K := 1 To Length(S) Do MB(Ord(S[K]));
    MB(0);
  End;
End;

Function RecentText(I : LongInt) : String;
Begin
  RecentText := '~' + IStr(I + 1) + ' ' + BaseName(Recent[I]);
End;

Procedure BuildMenu;
Var H0, H1, H2, K : LongInt;
Begin
  MenuLen := 0;
  H0 := MenuOpen;
  { Fichier }
  MItem(MIS_TEXT Or MIS_SUBMENU, 0, idFile, '~Fichier');
  H1 := MenuOpen;
  MItem(MIS_TEXT, 0, idOpen, '~Ouvrir une ROM...' + Chr(9) + 'Ctrl+O');
  MItem(MIS_TEXT Or MIS_SUBMENU, 0, idRecentM, 'ROM ~r'#130'centes');
  H2 := MenuOpen;
  If NRecent = 0 Then MItem(MIS_TEXT, MIA_DISABLED, idRecentNone, '(aucune)')
  Else
    For K := 0 To NRecent - 1 Do MItem(MIS_TEXT, 0, idRecent0 + K, RecentText(K));
  MenuClose(H2, MaxL(1, NRecent));
  MItem(MIS_TEXT, 0, idInfo, '~Informations sur la ROM...');
  MItem(MIS_TEXT, 0, idCloseRom, '~Fermer la ROM');
  MItem(MIS_SEPARATOR, 0, 0, '');
  MItem(MIS_TEXT, 0, idExit, '~Quitter' + Chr(9) + 'F3');
  MenuClose(H1, 6);
  { Emulation }
  MItem(MIS_TEXT Or MIS_SUBMENU, 0, idEmu, #144'~mulation');
  H1 := MenuOpen;
  MItem(MIS_TEXT, 0, idPause, '~Pause' + Chr(9) + 'Pause');
  MItem(MIS_TEXT, 0, idReset, '~R'#130'initialiser' + Chr(9) + 'Ctrl+R');
  MItem(MIS_TEXT, 0, idPower, '~Mise sous tension' + Chr(9) + 'Ctrl+T');
  MItem(MIS_SEPARATOR, 0, 0, '');
  MItem(MIS_TEXT Or MIS_SUBMENU, 0, idSpeedM, '~Vitesse');
  H2 := MenuOpen;
  MItem(MIS_TEXT, 0, idSpd0, '~50 %');
  MItem(MIS_TEXT, 0, idSpd0 + 1, '~Normale (100 %)');
  MItem(MIS_TEXT, 0, idSpd0 + 2, '15~0 %');
  MItem(MIS_TEXT, 0, idSpd0 + 3, '~200 %');
  MItem(MIS_TEXT, 0, idSpd0 + 4, '~Maximale');
  MenuClose(H2, 5);
  MItem(MIS_SEPARATOR, 0, 0, '');
  MItem(MIS_TEXT, 0, idSave, '~Sauvegarde rapide' + Chr(9) + 'F5');
  MItem(MIS_TEXT, 0, idLoad, '~Chargement rapide' + Chr(9) + 'F7');
  MItem(MIS_TEXT Or MIS_SUBMENU, 0, idSlotM, '~Emplacement' + Chr(9) + 'F6');
  H2 := MenuOpen;
  For K := 0 To 9 Do MItem(MIS_TEXT, 0, idSlot0 + K, 'Emplacement ~' + IStr(K));
  MenuClose(H2, 10);
  MenuClose(H1, 9);
  { Affichage }
  MItem(MIS_TEXT Or MIS_SUBMENU, 0, idView, '~Affichage');
  H1 := MenuOpen;
  MItem(MIS_TEXT Or MIS_SUBMENU, 0, idZoomM, '~Taille');
  H2 := MenuOpen;
  MItem(MIS_TEXT, 0, idZoom0, 'x ~1');
  MItem(MIS_TEXT, 0, idZoom0 + 1, 'x 1~,5');
  MItem(MIS_TEXT, 0, idZoom0 + 2, 'x ~2');
  MItem(MIS_TEXT, 0, idZoom0 + 3, 'x ~3');
  MenuClose(H2, 4);
  MItem(MIS_TEXT, 0, idFull, '~Plein '#130'cran' + Chr(9) + 'Alt+Entr'#130'e');
  MItem(MIS_SEPARATOR, 0, 0, '');
  MItem(MIS_TEXT, 0, idOver, 'Afficher les ~240 lignes');
  MItem(MIS_TEXT Or MIS_SUBMENU, 0, idFiltM, '~Filtre');
  H2 := MenuOpen;
  MItem(MIS_TEXT, 0, idFilt0, '~Aucun');
  MItem(MIS_TEXT, 0, idFilt0 + 1, '~Lignes de balayage');
  MenuClose(H2, 2);
  MItem(MIS_TEXT, 0, idFps, 'Afficher les ~images par seconde');
  MenuClose(H1, 6);
  { Options }
  MItem(MIS_TEXT Or MIS_SUBMENU, 0, idOpt, '~Options');
  H1 := MenuOpen;
  MItem(MIS_TEXT, 0, idPads, '~Manettes et clavier...');
  MItem(MIS_TEXT, 0, idSound, '~Son...');
  MItem(MIS_TEXT, 0, idSoundOn, 'Son ~activ'#130 + Chr(9) + 'Ctrl+S');
  MItem(MIS_SEPARATOR, 0, 0, '');
  MItem(MIS_TEXT, 0, idRomDir, '~R'#130'pertoire des ROM...');
  MenuClose(H1, 5);
  { Aide }
  MItem(MIS_TEXT Or MIS_SUBMENU, 0, idHelpM, 'A~ide');
  H1 := MenuOpen;
  MItem(MIS_TEXT, 0, idUsage, '~Utilisation');
  MItem(MIS_TEXT, 0, idKeysHelp, '~Touches');
  MItem(MIS_SEPARATOR, 0, 0, '');
  MItem(MIS_TEXT, 0, idAbout, '~A propos de l'''#130'mulateur NES...');
  MenuClose(H1, 4);
  MenuClose(H0, 5);
  MenuHw := WinCreateMenu(Frame, LongInt(@MenuT));
End;

Procedure MenuAttr(Id, Attr : LongInt; On : Boolean);
Var V : LongInt;
Begin
  If On Then V := Attr Else V := 0;
  Dummy := WinSendMsg(MenuHw, MM_SETITEMATTR, Id Or $10000, Attr Or (V Shl 16));
End;

{ sous-menu ROM recentes refait (MM_DELETEITEM / MM_INSERTITEM) }
Procedure RecentMenu;
Var K, Sub : LongInt; Mi : Array[0..3] Of LongInt;
Begin
  If MenuHw = 0 Then Exit;
  FillChar(Mi, SizeOf(Mi), 0);
  If WinSendMsg(MenuHw, MM_QUERYITEM, idRecentM Or $10000, LongInt(@Mi)) = 0 Then Exit;
  Sub := Mi[2];
  If Sub = 0 Then Exit;
  Dummy := WinSendMsg(MenuHw, MM_DELETEITEM, idRecentNone Or $10000, 0);
  For K := 0 To MaxRecent - 1 Do Dummy := WinSendMsg(MenuHw, MM_DELETEITEM, (idRecent0 + K) Or $10000, 0);
  If NRecent = 0 Then
  Begin
    WrW(LongInt(@Mi), $FFFF); WrW(LongInt(@Mi) + 2, MIS_TEXT); WrW(LongInt(@Mi) + 4, MIA_DISABLED);
    WrW(LongInt(@Mi) + 6, idRecentNone); Mi[2] := 0; Mi[3] := 0;
    Dummy := WinSendMsg(Sub, MM_INSERTITEM, LongInt(@Mi), Z('(aucune)'));
  End;
  For K := 0 To NRecent - 1 Do
  Begin
    WrW(LongInt(@Mi), $FFFF); WrW(LongInt(@Mi) + 2, MIS_TEXT); WrW(LongInt(@Mi) + 4, 0);
    WrW(LongInt(@Mi) + 6, idRecent0 + K); Mi[2] := 0; Mi[3] := 0;
    Dummy := WinSendMsg(Sub, MM_INSERTITEM, LongInt(@Mi), Z(RecentText(K)));
  End;
End;

Procedure RecentAdd(Path : String);
Var K, J : LongInt;
Begin
  J := -1;
  For K := 0 To NRecent - 1 Do
    If UpStr(Recent[K]) = UpStr(Path) Then J := K;
  If J < 0 Then
  Begin
    If NRecent < MaxRecent Then Inc(NRecent);
    J := NRecent - 1;
  End;
  For K := J DownTo 1 Do Recent[K] := Recent[K - 1];
  Recent[0] := Path;
  For K := 0 To MaxRecent - 1 Do
    If K < NRecent Then PrfPut('RECENT' + IStr(K), Recent[K]) Else PrfPut('RECENT' + IStr(K), '');
  RecentMenu;
End;

{ ==================================================================== }
{ Commandes                                                             }
{ ==================================================================== }

Function MsgBox(T : String; Fl : LongInt) : LongInt;
Var I : LongInt;
Begin
  For I := 1 To Length(T) Do If T[I] = '|' Then T[I] := Chr(10);
  Inc(InDlg);
  MonSet(False);
  MsgBox := WinMessageBox(HWND_DESKTOP, Frame, Z(T), Z2(AppName), 0, Fl Or MB_MOVEABLE);
  Dec(InDlg);
End;

Function LMsgBox(Cap : String; Fl : LongInt) : LongInt;
Begin
  Inc(InDlg);
  MonSet(False);
  LMsgBox := WinMessageBox(HWND_DESKTOP, Frame, LongInt(@LBuf), Z2(Cap), 0, Fl Or MB_MOVEABLE);
  Dec(InDlg);
End;

Procedure Osd(S : String);
Begin
  OsdMsg := S;
  OsdT := NowMs + 2500;
End;

Procedure SetTitle;
Var S : String;
Begin
  S := AppName;
  If RomLoaded Then S := S + ' - ' + BaseName(RomFile);
  Dummy := WinSetWindowText(Frame, Z(S));
End;

Procedure Redraw;
Begin
  Dummy := WinInvalidateRect(Client, 0, 0);
End;

{ cadence : FramesDone images depuis T0 }
Procedure ResetClock;
Var P : LongInt;
Begin
  T0 := NowMs;
  FramesDone := 0;
  P := SpeedTab[SpeedIdx];
  If P = 0 Then P := 100;
  FrameRate := 60.0988 * P / 100000.0;
End;

Function SavName : String;
Begin
  SavName := NoExt(RomFile) + '.SAV';
End;

Function TempDir : String;
Var S : String;
Begin
  S := GetEnvS('TEMP');
  If S = '' Then S := GetEnvS('TMP');
  If S = '' Then S := 'C:\';
  If S[Length(S)] <> '\' Then S := S + '\';
  TempDir := S;
End;

{ memoire sauvegardee par pile : a cote de la ROM, sinon (CD-ROM) dans
  le repertoire temporaire }
Procedure SaveSram;
Begin
  If Not RomLoaded Or Not Battery Or Not SramDirty Then Exit;
  If WriteFileFrom(SavName, LongInt(@Sram), 8192) <> 8192 Then
    Dummy := WriteFileFrom(TempDir + BaseName(SavName), LongInt(@Sram), 8192);
  SramDirty := False;
End;

Procedure LoadSram;
Begin
  If Not Battery Then Exit;
  If ReadFileTo(SavName, LongInt(@Sram), 8192) <> 8192 Then
    Dummy := ReadFileTo(TempDir + BaseName(SavName), LongInt(@Sram), 8192);
  SramDirty := False;
End;

Function StateName(Dir : Boolean) : String;
Var S : String;
Begin
  S := NoExt(RomFile) + '.SS' + IStr(Slot);
  If Not Dir Then S := TempDir + BaseName(S);
  StateName := S;
End;

Procedure QuickSave;
Var N : LongInt;
Begin
  If Not RomLoaded Then Exit;
  N := StateIO(True);
  If N > StateMax Then
  Begin
    Osd('Sauvegarde trop grande');
    Exit;
  End;
  If WriteFileFrom(StateName(True), LongInt(StBuf), N) <> N Then
    If WriteFileFrom(StateName(False), LongInt(StBuf), N) <> N Then
    Begin
      Osd('Sauvegarde impossible');
      Exit;
    End;
  Osd(#144'tat ' + IStr(Slot) + ' sauvegard'#130);
End;

Procedure QuickLoad;
Var N : LongInt;
Begin
  If Not RomLoaded Then Exit;
  N := ReadFileTo(StateName(True), LongInt(StBuf), StateMax);
  If N < 16 Then N := ReadFileTo(StateName(False), LongInt(StBuf), StateMax);
  If N < 16 Then
  Begin
    Osd('Emplacement ' + IStr(Slot) + ' vide');
    Exit;
  End;
  If (RdL(LongInt(StBuf)) <> StateMagic) Or (RdL(LongInt(StBuf) + 4) <> RomCrc) Then
  Begin
    Osd('Sauvegarde d''une autre ROM');
    Exit;
  End;
  Dummy := StateIO(False);
  ApuPoll := 0;
  ResetClock;
  Osd(#144'tat ' + IStr(Slot) + ' charg'#130);
  Redraw;
End;

Procedure CloseRom;
Begin
  SaveSram;
  RomLoaded := False;
  Paused := False;
  SetTitle;
  Redraw;
End;

Procedure OpenRom(Path : String);
Var Old : String; WasOn : Boolean;
Begin
  SaveSram;
  Old := RomFile; WasOn := RomLoaded;
  If Not LoadRom(Path) Then
  Begin
    LastErr := RomErr;
    { l'en-tete a pu changer l'etat de la ROM d'avant : on la recharge }
    RomLoaded := False;
    If WasOn Then
      If LoadRom(Old) Then
      Begin
        LoadSram;
        NesPower;
      End;
    Dummy := MsgBox('Impossible d''ouvrir la ROM :|' + Path + '||' + LastErr, MB_OK Or MB_ERROR);
    SetTitle;
    Redraw;
    Exit;
  End;
  LoadSram;
  NesPower;
  Paused := False;
  ApuPoll := 0;
  RecentAdd(Path);
  SetTitle;
  ResetClock;
  SramT := NowMs;
  If PalRom Then Osd('ROM PAL jou'#130'e en NTSC');
  Redraw;
End;

Procedure DoOpen;
Var S : String;
Begin
  If RomLoaded Then S := DirOf(RomFile)
  Else If (RomDir <> '') And DirExists(RomDir) Then S := RomDir
  Else If DirExists('C:\NES') Then S := 'C:\NES\'
  Else S := CurDir;
  Inc(InDlg);
  MonSet(False);
  If FileDialog(S) Then
  Begin
    Dec(InDlg);
    OpenRom(S);
  End
  Else Dec(InDlg);
  ResetClock;
End;

Function MirrorName : String;
Begin
  Case Mirroring Of
    0 : MirrorName := 'horizontal';
    1 : MirrorName := 'vertical';
    4 : MirrorName := 'quatre '#130'crans';
  Else
    MirrorName := 'un '#130'cran';
  End;
End;

Function YesNo(B : Boolean) : String;
Begin
  If B Then YesNo := 'oui' Else YesNo := 'non';
End;

Procedure RomInfo;
Begin
  If Not RomLoaded Then
  Begin
    Dummy := MsgBox('Aucune ROM n''est charg'#130'e.', MB_OK Or MB_INFORMATION);
    Exit;
  End;
  LClr;
  LAdd('Fichier : ' + RomFile + '|');
  If Nes20 Then LAdd('Format : NES 2.0|') Else LAdd('Format : iNES|');
  LAdd('Mapper : ' + IStr(Mapper) + ' (' + MapperName(Mapper) + ')');
  If SubMapper <> 0 Then LAdd(', sous-mapper ' + IStr(SubMapper));
  LAdd('|ROM du programme (PRG) : ' + IStr(RomPrgK) + ' Ko|');
  If ChrRam Then LAdd('M'#130'moire des tuiles : RAM de ' + IStr(ChrSize Div 1024) + ' Ko|')
  Else LAdd('ROM des tuiles (CHR) : ' + IStr(RomChrK) + ' Ko|');
  LAdd('Miroir des '#130'crans : ' + MirrorName + '|');
  LAdd('M'#130'moire sauvegard'#130'e par pile : ' + YesNo(Battery));
  If Battery Then LAdd(' (' + BaseName(SavName) + ')');
  LAdd('|Trainer : ' + YesNo(Trainer) + '|');
  If PalRom Then LAdd('Syst'#138'me : PAL (jou'#130' '#133' la cadence NTSC)|') Else LAdd('Syst'#138'me : NTSC|');
  LAdd('CRC-32 : ' + Hx(RomCrc, 8));
  Dummy := LMsgBox('Informations sur la ROM', MB_OK Or MB_INFORMATION);
End;

Procedure HelpUsage;
Begin
  LClr;
  LAdd('L'''#130'mulateur fait tourner les jeux de la console NES (Nintendo ');
  LAdd('Entertainment System) enregistr'#130's en fichiers .NES (iNES ou NES 2.0).||');
  LAdd('Fichier - Ouvrir une ROM choisit le jeu (exemples dans C:\NES) ; on peut aussi ');
  LAdd('donner le fichier sur la ligne de commande : NES jeu.nes||');
  LAdd('Les touches et les manettes de jeu se r'#130'glent dans Options - Manettes et clavier ');
  LAdd('(deux joueurs). Par d'#130'faut : fl'#138'ches, X = A, Z = B, Entr'#130'e = Start, Maj droite = Select.||');
  LAdd('F5 / F7 : sauvegarde et chargement rapides (F6 : emplacement suivant). La m'#130'moire ');
  LAdd('sauvegard'#130'e par pile des cartouches est gard'#130'e dans un fichier .SAV '#133' c'#147't'#130' de la ROM.||');
  LAdd('Alt+Entr'#130'e ou un double clic : plein '#130'cran (Echap pour en sortir).');
  Dummy := LMsgBox('Utilisation', MB_OK Or MB_INFORMATION);
End;

Procedure HelpKeys;
Var P, B : LongInt;
Begin
  LClr;
  For P := 0 To 1 Do
  Begin
    LAdd('Joueur ' + IStr(P + 1) + ' : ');
    For B := 0 To 7 Do
    Begin
      LAdd(BtnName(B) + ' = ' + KeyName(KeyMap[P, B]));
      If B < 7 Then LAdd(', ');
    End;
    LAdd('||');
  End;
  LAdd('Manette de jeu : A ou Y = A, B ou X = B, Affichage = Select, Menu = Start, ');
  LAdd('croix ou manche gauche = directions.||');
  LAdd('Ctrl+O ouvrir, Pause ou Ctrl+P pause, Ctrl+R r'#130'initialiser, Ctrl+T mise sous tension, ');
  LAdd('Ctrl+S son, F5 sauvegarder, F6 emplacement suivant, F7 charger, Alt+Entr'#130'e plein '#130'cran, F3 quitter.');
  Dummy := LMsgBox('Touches', MB_OK Or MB_INFORMATION);
End;

{ taille de la fenetre pour le facteur Zoom (garde le coin haut gauche) }
Procedure ApplyZoom;
Var Rc : Array[0..3] Of LongInt; Swp : Array[0..8] Of LongInt; W, H, X, Y, Top : LongInt;
Begin
  If FullScr Then Exit;
  W := MaxL(256 * ZoomTab[Zoom] Div 2, 336);
  If Over240 Then H := 240 Else H := 224;
  H := H * ZoomTab[Zoom] Div 2 + StatH;
  Rc[0] := 0; Rc[1] := 0; Rc[2] := W; Rc[3] := H;
  Dummy := WinCalcFrameRect(Frame, LongInt(@Rc), 0);
  W := Rc[2] - Rc[0]; H := Rc[3] - Rc[1];
  FillChar(Swp, SizeOf(Swp), 0);
  Dummy := WinQueryWindowPos(Frame, LongInt(@Swp));
  X := Swp[4]; Top := Swp[3] + Swp[1];
  If (Swp[1] = 0) Or (Swp[2] = 0) Then
  Begin
    X := (ScrW - W) Div 2; Top := ScrH - (ScrH - H) Div 2;
  End;
  If X + W > ScrW Then X := ScrW - W;
  If X < 0 Then X := 0;
  Y := Top - H;
  If Y < 0 Then Y := 0;
  If Y + H > ScrH Then Y := MaxL(0, ScrH - H);
  Dummy := WinSetWindowPos(Frame, HWND_TOP, X, Y, W, H, SWP_SIZE Or SWP_MOVE Or SWP_ZORDER Or SWP_SHOW Or SWP_RESTORE);
End;

{ le facteur Z tient-il dans l'ecran ? }
Function ZoomFits(Z0 : LongInt) : Boolean;
Var Rc : Array[0..3] Of LongInt;
Begin
  Rc[0] := 0; Rc[1] := 0; Rc[2] := MaxL(256 * ZoomTab[Z0] Div 2, 336);
  Rc[3] := 224 * ZoomTab[Z0] Div 2 + StatH;
  If Over240 Then Rc[3] := 240 * ZoomTab[Z0] Div 2 + StatH;
  Dummy := WinCalcFrameRect(Frame, LongInt(@Rc), 0);
  ZoomFits := (Rc[2] - Rc[0] <= ScrW) And (Rc[3] - Rc[1] <= ScrH);
End;

Procedure SetFull(On : Boolean);
Var Rc : Array[0..3] Of LongInt; Swp : Array[0..8] Of LongInt;
Begin
  If On = FullScr Then Exit;
  If On Then
  Begin
    FillChar(Swp, SizeOf(Swp), 0);
    Dummy := WinQueryWindowPos(Frame, LongInt(@Swp));
    SavX := Swp[4]; SavY := Swp[3]; SavW := Swp[2]; SavH := Swp[1];
    FullScr := True;
    { le cadre, le titre et le menu sortent de l'ecran : la zone client
      le couvre en entier }
    Rc[0] := 0; Rc[1] := 0; Rc[2] := ScrW; Rc[3] := ScrH;
    Dummy := WinCalcFrameRect(Frame, LongInt(@Rc), 0);
    Dummy := WinSetWindowPos(Frame, HWND_TOP, Rc[0], Rc[1], Rc[2] - Rc[0], Rc[3] - Rc[1],
                             SWP_SIZE Or SWP_MOVE Or SWP_ZORDER Or SWP_SHOW Or SWP_RESTORE);
  End
  Else
  Begin
    FullScr := False;
    If (SavW > 0) And (SavH > 0) Then
      Dummy := WinSetWindowPos(Frame, HWND_TOP, SavX, SavY, SavW, SavH, SWP_SIZE Or SWP_MOVE Or SWP_ZORDER Or SWP_SHOW)
    Else ApplyZoom;
  End;
  Dummy := WinSetFocus(HWND_DESKTOP, Client);
  Redraw;
End;

Procedure SetPause(P : Boolean);
Begin
  If Not RomLoaded Then P := False;
  Paused := P;
  ResetClock;
  StatDirty := True;
End;

Procedure ToggleSound;
Begin
  SndOn := Not SndOn;
  PrfPut('SOUND', IStr(Ord(SndOn)));
  If SndOn Then Osd('Son activ'#130) Else Osd('Son coup'#130);
End;

Procedure NextSlot;
Begin
  Slot := (Slot + 1) Mod 10;
  PrfPut('SLOT', IStr(Slot));
  Osd('Emplacement ' + IStr(Slot));
End;

Procedure Command(Id : LongInt);
Begin
  MenuOn := False;
  Case Id Of
    idOpen : DoOpen;
    idInfo : RomInfo;
    idCloseRom : CloseRom;
    idExit : Dummy := WinPostMsg(Client, WM_CLOSE, 0, 0);
    idPause : SetPause(Not Paused);
    idReset : If RomLoaded Then Begin SaveSram; NesReset; ApuPoll := 0; SetPause(False); Osd('R'#130'initialis'#130); End;
    idPower : If RomLoaded Then Begin SaveSram; NesPower; ApuPoll := 0; SetPause(False); Osd('Mise sous tension'); End;
    idSave : QuickSave;
    idLoad : QuickLoad;
    idFull : SetFull(Not FullScr);
    idOver :
      Begin
        Over240 := Not Over240;
        PrfPut('LINES240', IStr(Ord(Over240)));
        If Not ZoomFits(Zoom) Then Zoom := 1;
        ApplyZoom;
        Layout;
        Redraw;
      End;
    idFps : Begin ShowFps := Not ShowFps; PrfPut('FPS', IStr(Ord(ShowFps))); StatDirty := True; Redraw; End;
    idPads : Begin Inc(InDlg); MonSet(False); KeysDialog; Dec(InDlg); ResetClock; End;
    idSound : Begin Inc(InDlg); MonSet(False); SoundDialog; Dec(InDlg); ResetClock; End;
    idSoundOn : ToggleSound;
    idRomDir : Begin Inc(InDlg); MonSet(False); DirDialog; Dec(InDlg); ResetClock; End;
    idUsage : HelpUsage;
    idKeysHelp : HelpKeys;
    idAbout : Begin Inc(InDlg); MonSet(False); AboutDialog; Dec(InDlg); ResetClock; End;
  Else
    If (Id >= idRecent0) And (Id < idRecent0 + NRecent) Then OpenRom(Recent[Id - idRecent0])
    Else If (Id >= idSpd0) And (Id <= idSpd0 + 4) Then
    Begin
      SpeedIdx := Id - idSpd0;
      PrfPut('SPEED', IStr(SpeedIdx));
      ResetClock;
    End
    Else If (Id >= idSlot0) And (Id <= idSlot0 + 9) Then
    Begin
      Slot := Id - idSlot0;
      PrfPut('SLOT', IStr(Slot));
    End
    Else If (Id >= idZoom0) And (Id <= idZoom0 + 3) Then
    Begin
      Zoom := Id - idZoom0;
      PrfPut('ZOOM', IStr(Zoom));
      If FullScr Then SetFull(False);
      ApplyZoom;
    End
    Else If (Id >= idFilt0) And (Id <= idFilt0 + 1) Then
    Begin
      Filter := Id - idFilt0;
      PrfPut('FILTER', IStr(Filter));
      Redraw;
    End;
  End;
  ResetClock;
  StatDirty := True;
End;

Procedure InitMenu;
Var K : LongInt;
Begin
  MenuAttr(idInfo, MIA_DISABLED, Not RomLoaded);
  MenuAttr(idCloseRom, MIA_DISABLED, Not RomLoaded);
  MenuAttr(idPause, MIA_DISABLED, Not RomLoaded);
  MenuAttr(idPause, MIA_CHECKED, Paused);
  MenuAttr(idReset, MIA_DISABLED, Not RomLoaded);
  MenuAttr(idPower, MIA_DISABLED, Not RomLoaded);
  MenuAttr(idSave, MIA_DISABLED, Not RomLoaded);
  MenuAttr(idLoad, MIA_DISABLED, Not RomLoaded);
  For K := 0 To 4 Do MenuAttr(idSpd0 + K, MIA_CHECKED, K = SpeedIdx);
  For K := 0 To 9 Do MenuAttr(idSlot0 + K, MIA_CHECKED, K = Slot);
  For K := 0 To 3 Do
  Begin
    MenuAttr(idZoom0 + K, MIA_CHECKED, (K = Zoom) And Not FullScr);
    MenuAttr(idZoom0 + K, MIA_DISABLED, Not ZoomFits(K));
  End;
  MenuAttr(idFull, MIA_CHECKED, FullScr);
  MenuAttr(idOver, MIA_CHECKED, Over240);
  For K := 0 To 1 Do MenuAttr(idFilt0 + K, MIA_CHECKED, K = Filter);
  MenuAttr(idFps, MIA_CHECKED, ShowFps);
  MenuAttr(idSoundOn, MIA_CHECKED, SndOn);
  MenuAttr(idSoundOn, MIA_DISABLED, FnStream = 0);
End;

{ ==================================================================== }
{ Marche de l'emulation (minuterie de 10 ms)                            }
{ ==================================================================== }

Procedure SetStat(I : LongInt; S : String);
Begin
  If StatTxt[I] <> S Then
  Begin
    StatTxt[I] := S;
    StatDirty := True;
  End;
End;

Procedure UpdateStatus;
Var S : String;
Begin
  If Not RomLoaded Then S := 'Aucune ROM'
  Else If Paused Then S := 'En pause'
  Else S := 'En marche';
  SetStat(0, S);
  If (OsdMsg <> '') And (NowMs < OsdT) Then S := OsdMsg
  Else
  Begin
    OsdMsg := '';
    If RomLoaded Then S := BaseName(RomFile) + ' - mapper ' + IStr(Mapper) Else S := 'Fichier - Ouvrir une ROM';
  End;
  SetStat(1, S);
  If SpeedIdx <> 1 Then
  Begin
    If SpeedTab[SpeedIdx] = 0 Then S := 'Max.' Else S := IStr(SpeedTab[SpeedIdx]) + ' %';
    If ShowFps And RomLoaded Then S := IStr(FpsVal) + ' im/s';
  End
  Else If ShowFps And RomLoaded Then S := IStr(FpsVal) + ' im/s'
  Else If StreamOn <> 0 Then S := 'Son'
  Else S := 'Muet';
  SetStat(2, S);
  If PadConn[0] And PadConn[1] Then S := 'Manettes 1+2'
  Else If PadConn[0] Then S := 'Manette 1'
  Else If PadConn[1] Then S := 'Manette 2'
  Else S := 'Clavier';
  SetStat(3, S);
End;

{ dessin d'une image (et de la ligne d'etat si elle a change) }
Procedure ShowFrame;
Var Hps : LongInt;
Begin
  Hps := WinGetPS(Client);
  RenderOut;
  Blit(Hps);
  If FullScr And ShowFps Then DrawOsd(Hps);
  If StatDirty Then DrawStatus(Hps);
  Dummy := WinReleasePS(Hps);
  Inc(DrawN);
End;

Procedure Tick;
Var Now, Due, N, I, Lim, Hps : LongInt; Want, Go, Snd : Boolean;
Begin
  Now := NowMs;
  Go := RomLoaded And Not Paused And Not MenuOn And (InDlg = 0) And (DlgFr = 0);
  Want := Go And (WinQueryActiveWindow(HWND_DESKTOP) = Frame);
  MonSet(Want);
  If MonOn Then MonPoll(False);
  PadPoll;
  UpdateInput;
  { son : flux lance quand il faut, arrete en pause }
  Snd := Go And SndOn And (SpeedIdx = 1);
  If Snd And (StreamOn = 0) And (FnStream <> 0) Then SndStart;
  If (Not Snd) And (StreamOn <> 0) Then SndStop;
  AudOn := StreamOn <> 0;
  AudVol := SndVol;
  If Now - FpsT >= 1000 Then
  Begin
    FpsVal := (FpsN * 1000 + (Now - FpsT) Div 2) Div (Now - FpsT);
    FpsN := 0; FpsT := Now;
    StatDirty := StatDirty Or ShowFps;
  End;
  UpdateStatus;
  If Not Go Then
  Begin
    ResetClock;
    If StatDirty And Not FullScr Then
    Begin
      Hps := WinGetPS(Client);
      DrawStatus(Hps);
      Dummy := WinReleasePS(Hps);
    End;
    Exit;
  End;
  If SpeedTab[SpeedIdx] = 0 Then
  Begin
    { vitesse maximale : des images pendant 25 ms }
    N := 0;
    Repeat
      RunFrame;
      Inc(N);
    Until (NowMs - Now >= 25) Or (N >= 30);
    Inc(FpsN, N);
  End
  Else
  Begin
    Due := Trunc((Now - T0) * FrameRate);
    N := Due - FramesDone;
    If N <= 0 Then
    Begin
      SndPump;
      Exit;
    End;
    { trop de retard (machine lente) : on saute des images, au plus 4
      par tour }
    Lim := 4;
    If N > Lim Then
    Begin
      FramesDone := Due - Lim;
      N := Lim;
    End;
    For I := 1 To N Do
    Begin
      RunFrame;
      If AudOn Then SndFrame;
      Inc(FramesDone);
    End;
    Inc(FpsN, N);
    If FramesDone >= 3600 Then
    Begin
      T0 := T0 + Round(FramesDone / FrameRate);
      FramesDone := 0;
    End;
  End;
  ShowFrame;
  { memoire sauvegardee par pile : ecrite toutes les 30 s si elle a change }
  If Battery And SramDirty And (Now - SramT > 30000) Then
  Begin
    SaveSram;
    SramT := Now;
  End;
End;

{ ==================================================================== }
{ Fenetre principale                                                    }
{ ==================================================================== }

Procedure Paint(H : LongInt);
Var Hps : LongInt;
Begin
  Hps := WinBeginPaint(H, 0, 0);
  DrawBorders(Hps);
  If RomLoaded Then
  Begin
    RenderOut;
    Blit(Hps);
    DrawOsd(Hps);
  End
  Else DrawIdle(Hps);
  StatDirty := True;
  DrawStatus(Hps);
  Dummy := WinEndPaint(Hps);
End;

{ touches de commande ; True si la touche a ete prise }
Function DoKey(Fl, Ch, Vk, Sc : LongInt) : Boolean;
Var C : LongInt;
Begin
  DoKey := True;
  C := Ch;
  If (C >= 1) And (C <= 26) Then C := C + 96;
  If (C >= Ord('A')) And (C <= Ord('Z')) Then C := C + 32;
  If ((Fl And KC_ALT) <> 0) And ((Fl And KC_VIRTUALKEY) <> 0) And ((Vk = VK_ENTER) Or (Vk = VK_NEWLINE)) Then
    SetFull(Not FullScr)
  Else If ((Fl And KC_CTRL) <> 0) And (C = Ord('o')) Then DoOpen
  Else If ((Fl And KC_CTRL) <> 0) And (C = Ord('p')) Then SetPause(Not Paused)
  Else If ((Fl And KC_CTRL) <> 0) And (C = Ord('r')) Then Command(idReset)
  Else If ((Fl And KC_CTRL) <> 0) And (C = Ord('t')) Then Command(idPower)
  Else If ((Fl And KC_CTRL) <> 0) And (C = Ord('s')) Then ToggleSound
  Else If (Fl And KC_VIRTUALKEY) <> 0 Then
  Begin
    If Vk = VK_PAUSE Then SetPause(Not Paused)
    Else If (Vk = VK_ESC) And FullScr Then SetFull(False)
    Else If Vk = VK_F1 + 2 Then Dummy := WinPostMsg(Client, WM_CLOSE, 0, 0)
    Else If Vk = VK_F1 + 4 Then QuickSave
    Else If Vk = VK_F1 + 5 Then NextSlot
    Else If Vk = VK_F1 + 6 Then QuickLoad
    Else If Vk = VK_F1 + 10 Then SetFull(Not FullScr)
    Else DoKey := False;
  End
  Else DoKey := False;
End;

Procedure Shutdown;
Var Swp : Array[0..8] Of LongInt;
Begin
  Dummy := WinStopTimer(Hab, Client, TimerId);
  MonSet(False);
  SndStop;
  SaveSram;
  PadClose;
  If Not FullScr Then
  Begin
    FillChar(Swp, SizeOf(Swp), 0);
    If WinQueryWindowPos(Frame, LongInt(@Swp)) <> 0 Then
      If (Swp[0] And (SWP_MINIMIZE Or SWP_MAXIMIZE)) = 0 Then
        PrfPut('POS', IStr(Swp[4]) + ' ' + IStr(Swp[3] + Swp[1]));
  End;
End;

Function ClientProc(H, Msg, Mp1, Mp2 : LongInt) : LongInt;
Var Rc : Array[0..3] Of LongInt; Fl, Sc : LongInt;
Begin
  ClientProc := 0;
  Case Msg Of
    WM_PAINT : Paint(H);
    WM_SIZE :
      Begin
        Dummy := WinQueryWindowRect(H, LongInt(@Rc));
        CliW := MaxL(1, Rc[2]); CliH := MaxL(1, Rc[3]);
        Layout;
        Redraw;
      End;
    WM_TIMER : If Lo16(Mp1) = TimerId Then Tick;
    WM_BUTTON1DOWN :
      Begin
        MenuOn := False;
        Dummy := WinSetFocus(HWND_DESKTOP, H);
        ClientProc := 1;
      End;
    WM_BUTTON1DBLCLK :
      Begin
        SetFull(Not FullScr);
        ClientProc := 1;
      End;
    WM_CHAR :
      Begin
        MenuOn := False;
        Fl := Lo16(Mp1);
        If (Fl And KC_KEYUP) = 0 Then
        Begin
          Sc := (Mp1 Shr 24) And 255;
          If Not DoKey(Fl, Lo16(Mp2) And 255, Hi16(Mp2), Sc) Then
          Begin
            If (Fl And KC_ALT) <> 0 Then
            Begin
              ClientProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
              Exit;
            End;
            If Not MonOn Then KeyTyped(Sc);
          End;
        End;
        ClientProc := 1;
      End;
    WM_INITMENU :
      Begin
        MenuOn := True;
        MonSet(False);
        InitMenu;
      End;
    WM_MENUEND : Begin MenuOn := False; ResetClock; End;
    WM_COMMAND : Command(Lo16(Mp1));
    WM_CLOSE :
      Begin
        Shutdown;
        Dummy := WinPostMsg(H, WM_QUIT, 0, 0);
      End;
  Else
    ClientProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
  End;
End;

{ ==================================================================== }
{ Mode /TEST : essais sur COM1, sans fenetre                            }
{ ==================================================================== }

Procedure TestOne(Path : String; Frames : LongInt);
Var I, T, E, K, V, Crc1, Crc2, N : LongInt;
Begin
  If Not LoadRom(Path) Then
  Begin
    Out(BaseName(Path) + ' : ' + RomErr);
    Exit;
  End;
  NesPower;
  AudOn := True;
  E := 0;
  T := NowMs;
  For I := 1 To Frames Do
  Begin
    { manette simulee : droite et A, puis gauche et B, Start une fois }
    If (I Mod 120) < 60 Then PadState[0] := NB_RIGHT Or NB_A Else PadState[0] := NB_LEFT Or NB_B;
    If (I > 100) And (I < 106) Then PadState[0] := NB_START;
    RunFrame;
    For K := 0 To AudN - 1 Do
    Begin
      V := AudBuf[K];
      If V < 0 Then V := -V;
      E := E + V Div 64;
    End;
    If CpuJam Then Break;
  End;
  T := NowMs - T;
  If T < 1 Then T := 1;
  Out(BaseName(Path) + ' : mapper ' + IStr(Mapper) + ', ' + IStr(Frames) + ' images en ' + IStr(T) + ' ms (' +
      IStr(Frames * 1000 Div T) + ' im/s), image ' + Hx(FrameCrc, 8) + ', son ' + IStr(E) + ', PC=' + Hx(RPC, 4));
  If CpuJam Then Out('  instruction KIL en ' + Hx(JamPC, 4));
  { sauvegarde rapide : l'etat recharge doit donner la meme suite }
  N := StateIO(True);
  For I := 1 To 30 Do RunFrame;
  Crc1 := FrameCrc;
  Dummy := StateIO(False);
  ApuPoll := 0;
  For I := 1 To 30 Do RunFrame;
  Crc2 := FrameCrc;
  If Crc1 = Crc2 Then Out('  etat (' + IStr(N) + ' octets) : rechargement identique')
  Else Out('  etat : DIFFERENT apres rechargement');
End;

Procedure TestMain(A1, A2 : String);
Var H, N, Rc, R, T : LongInt; S : String;
Begin
  Out('NES /TEST : emulateur NES d''OS2-Zero');
  If A1 = '' Then
  Begin
    { exemples de C:\NES }
    H := -1; N := 1;
    Rc := DosFindFirst(Z('C:\NES\*.NES'), LongInt(@H), $27, LongInt(@FindBuf), SizeOf(FindBuf), LongInt(@N), 1);
    While (Rc = 0) And (N > 0) Do
    Begin
      S := '';
      For R := 0 To RdB(LongInt(@FindBuf) + 28) - 1 Do S := S + Chr(RdB(LongInt(@FindBuf) + 29 + R));
      TestOne('C:\NES\' + S, 600);
      N := 1;
      Rc := DosFindNext(H, LongInt(@FindBuf), SizeOf(FindBuf), LongInt(@N));
    End;
    If H <> -1 Then Dummy := DosFindClose(H);
  End
  Else If Not LoadRom(A1) Then Out(A1 + ' : ' + RomErr)
  Else
  Begin
    NesPower;
    If A2 <> '' Then
    Begin
      R := NesTest(A2);
      If R = 0 Then Out('nestest : REUSSI') Else Out('nestest : ECHEC');
    End
    Else
    Begin
      T := NowMs;
      R := BlarggRun(6000);
      T := NowMs - T;
      If R >= 0 Then Out(BaseName(A1) + ' : resultat ' + IStr(R) + ' (' + IStr(T) + ' ms) : ' + BlarggText)
      Else Out(BaseName(A1) + ' : ' + IStr(FrameNo) + ' images, $F0=' + Hx(Ram[$F0], 2) + ' $F8=' + Hx(Ram[$F8], 2) +
               ', image ' + Hx(FrameCrc, 8));
    End;
  End;
  Out('NES /TEST : fin');
End;

{ ==================================================================== }
{ Mode /BENCH : mesure de la vitesse sur COM1, sans fenetre (demande    }
{ 374). Le banc est compile sans l'optimiseur pour couter autant avant  }
{ et apres ; seules les routines de l'emulateur qu'il appelle changent. }
{ ==================================================================== }

{$OPTIMIZATION OFF}

Var
  BenchEmu, BenchOut : LongInt;      { totaux (ms) : emulation, agrandissement }
  BenchRep : LongInt;                { agrandissements de la derniere image }

{ manette simulee (la meme que /TEST) }
Procedure BenchPad(I : LongInt);
Begin
  If (I Mod 120) < 60 Then PadState[0] := NB_RIGHT Or NB_A Else PadState[0] := NB_LEFT Or NB_B;
  If (I > 100) And (I < 106) Then PadState[0] := NB_START;
End;

{ agrandissement de la derniere image, N fois : temps (ms) et CRC de
  l'image de sortie dans Crc }
Function BenchRender(Mode, W, H, Filt, N : LongInt; Var Crc : LongInt) : LongInt;
Var I, T : LongInt;
Begin
  OutMode := Mode; Filter := Filt;
  FullScr := False; Over240 := False;
  CliW := W; CliH := H + StatH;
  Layout;
  T := NowMs;
  For I := 1 To N Do RenderOut;
  T := NowMs - T;
  Crc := CrcAdd(LongInt($FFFFFFFF), OutBuf, OutStride * ImgH) Xor LongInt($FFFFFFFF);
  BenchRender := T;
End;

Procedure BenchOne(Path : String; Frames : LongInt);
Var I, T, CI, CS, T1, T2, T3, C1, C2, C3, R : LongInt;
Begin
  If Not LoadRom(Path) Then
  Begin
    Out(BaseName(Path) + ' : ' + RomErr);
    Exit;
  End;
  { 1. vitesse de l'emulation (son produit comme dans la fenetre) }
  NesPower;
  AudOn := True;
  T := NowMs;
  For I := 1 To Frames Do
  Begin
    BenchPad(I);
    RunFrame;
    If CpuJam Then Break;
  End;
  T := NowMs - T;
  If T < 1 Then T := 1;
  Inc(BenchEmu, T);
  { 2. la meme suite, avec les empreintes de chaque image et de tout le
    son (hors du temps mesure) }
  NesPower;
  CI := LongInt($FFFFFFFF); CS := LongInt($FFFFFFFF);
  For I := 1 To Frames Do
  Begin
    BenchPad(I);
    RunFrame;
    CI := CrcAdd(CI, PBytes(@FrameBuf), SizeOf(FrameBuf));
    If AudN > 0 Then CS := CrcAdd(CS, PBytes(@AudBuf), AudN * 4);
    If CpuJam Then Break;
  End;
  CI := CI Xor LongInt($FFFFFFFF); CS := CS Xor LongInt($FFFFFFFF);
  R := CrcAdd(LongInt($FFFFFFFF), PBytes(@Ram), SizeOf(Ram)) Xor LongInt($FFFFFFFF);
  Out(BaseName(Path) + ' : mapper ' + IStr(Mapper) + ', ' + IStr(Frames) + ' images en ' + IStr(T) + ' ms (' +
      IStr(Frames * 1000 Div T) + ' im/s), images ' + Hx(CI, 8) + ', son ' + Hx(CS, 8) + ', RAM ' + Hx(R, 8) +
      ', PC=' + Hx(RPC, 4));
  If CpuJam Then Out('  instruction KIL en ' + Hx(JamPC, 4));
  { 3. agrandissement de la derniere image (x1,5 en 24 bits et en 16
    couleurs tramees, x2 avec les lignes de balayage) }
  If (OutBuf <> Nil) And (BenchRep > 0) Then
  Begin
    T1 := BenchRender(0, 384, 336, 0, BenchRep, C1);
    T2 := BenchRender(2, 384, 336, 0, BenchRep, C2);
    T3 := BenchRender(0, 512, 448, 1, BenchRep, C3);
    Inc(BenchOut, T1 + T2 + T3);
    Out('  agrandissement (' + IStr(BenchRep) + ' fois) : 24 bits x1,5 ' + IStr(T1) + ' ms (' + Hx(C1, 8) + '), 16 couleurs x1,5 ' +
        IStr(T2) + ' ms (' + Hx(C2, 8) + '), 24 bits x2 lignes ' + IStr(T3) + ' ms (' + Hx(C3, 8) + ')');
  End;
End;

{ NES /BENCH [rom.nes ou masque] [images] }
Procedure BenchMain(A1, A2, A3 : String);
Var H, N, Rc, R, Frames : LongInt; S, Dir : String;
Begin
  Out('NES /BENCH : emulateur NES d''OS2-Zero');
  Frames := SVal(A2, 1200);
  If Frames < 1 Then Frames := 1200;
  BenchRep := SVal(A3, 200);
  If BenchRep < 0 Then BenchRep := 200;
  OutMax := 640 * 480 * 3 + 4 * 480 + 64;
  OutBuf := BigMem(OutMax);
  InitDither;
  LastEmph := 0;
  BenchEmu := 0; BenchOut := 0;
  If A1 = '' Then A1 := 'C:\NES\*.NES';
  If (Pos('*', A1) = 0) And (Pos('?', A1) = 0) Then BenchOne(A1, Frames)
  Else
  Begin
    Dir := DirOf(A1);
    H := -1; N := 1;
    Rc := DosFindFirst(Z(A1), LongInt(@H), $27, LongInt(@FindBuf), SizeOf(FindBuf), LongInt(@N), 1);
    While (Rc = 0) And (N > 0) Do
    Begin
      S := '';
      For R := 0 To RdB(LongInt(@FindBuf) + 28) - 1 Do S := S + Chr(RdB(LongInt(@FindBuf) + 29 + R));
      BenchOne(Dir + S, Frames);
      N := 1;
      Rc := DosFindNext(H, LongInt(@FindBuf), SizeOf(FindBuf), LongInt(@N));
    End;
    If H <> -1 Then Dummy := DosFindClose(H);
  End;
  Out('NES /BENCH : emulation ' + IStr(BenchEmu) + ' ms, agrandissement ' + IStr(BenchOut) + ' ms');
End;

{$OPTIMIZATION REGVAR,PEEPHOLE}

{ ==================================================================== }
{ Programme principal                                                   }
{ ==================================================================== }

Var
  Fl, I, X, Y, Hdc, P : LongInt;
  Arg, A1, A2, A3, S : String;
  OptTest, OptHelp, OptBench : Boolean;

BEGIN
  InitOps; InitInter; InitCrc; ApuInitMix; InitPal;
  Prg := BigMem(PrgMax); ChrMem := BigMem(ChrMax); StBuf := BigMem(StateMax);
  ApuStep := Round(CpuHz * 65536.0 / (AudRate * 2));
  AudVol := 100; AudOn := False; ChanMask := 31;
  RomLoaded := False; RomFile := '';
  Arg := ''; A1 := ''; A2 := ''; A3 := ''; OptTest := False; OptHelp := False; OptBench := False;
  For I := 1 To ParamCount Do
  Begin
    S := ParamStr(I);
    If UpStr(S) = '/TEST' Then OptTest := True
    Else If UpStr(S) = '/BENCH' Then
    Begin
      OptTest := True;
      OptBench := True;
    End
    Else If OptBench Then
    Begin
      If (A1 = '') And (SVal(S, -1) < 0) Then A1 := FullName(S)
      Else If A2 = '' Then A2 := S
      Else A3 := S;
    End
    Else If (S = '/?') Or (S = '-?') Or (UpStr(S) = '/H') Then OptHelp := True
    Else If OptTest Then
    Begin
      If A1 = '' Then A1 := FullName(S) Else A2 := FullName(S);
    End
    Else
    Begin
      If Arg <> '' Then Arg := Arg + ' ';
      Arg := Arg + S;
    End;
  End;
  TestMode := OptTest;
  If OptTest Then
  Begin
    If (Prg = Nil) Or (ChrMem = Nil) Or (StBuf = Nil) Then Out('NES /TEST : memoire insuffisante')
    Else If OptBench Then BenchMain(A1, A2, A3)
    Else TestMain(A1, A2);
    Halt(0);
  End;
  If (Length(Arg) >= 2) And (Arg[1] = '"') And (Arg[Length(Arg)] = '"') Then Arg := Copy(Arg, 2, Length(Arg) - 2);
  Arg := FullName(Arg);
  Hab := WinInitialize(0);
  Hmq := WinCreateMsgQueue(Hab, 0);
  Frame := 0; Client := 0; DlgFr := 0; MenuHw := 0;
  If OptHelp Then
  Begin
    LClr;
    LAdd('Syntaxe : NES [unit'#130':][chemin]jeu.nes||');
    LAdd('NES /TEST : essais sur COM1 (exemples de C:\NES)|');
    LAdd('NES /TEST rom.nes [journal.log] : test de blargg, ou nestest compar'#130' au journal|');
    LAdd('NES /BENCH [rom.nes ou masque] [images] [agrandissements] : mesure de la vitesse sur COM1|');
    LAdd('NES /? : cette aide');
    Dummy := WinMessageBox(HWND_DESKTOP, 0, LongInt(@LBuf), Z2(AppName), 0, MB_OK Or MB_INFORMATION Or MB_MOVEABLE);
    Halt(0);
  End;
  If (Prg = Nil) Or (ChrMem = Nil) Or (StBuf = Nil) Then
  Begin
    Dummy := WinMessageBox(HWND_DESKTOP, 0, Z('M'#130'moire insuffisante.'), Z2(AppName), 0, MB_OK Or MB_ERROR);
    Halt(1);
  End;
  { reglages }
  RomDir := PrfGet('ROMDIR');
  NRecent := 0;
  For I := 0 To MaxRecent - 1 Do
  Begin
    S := PrfGet('RECENT' + IStr(I));
    If S <> '' Then
    Begin
      Recent[NRecent] := S;
      Inc(NRecent);
    End;
  End;
  Zoom := MinL(3, MaxL(0, PrfInt('ZOOM', 1)));
  Filter := MinL(1, MaxL(0, PrfInt('FILTER', 0)));
  SpeedIdx := MinL(4, MaxL(0, PrfInt('SPEED', 1)));
  Slot := MinL(9, MaxL(0, PrfInt('SLOT', 0)));
  Over240 := PrfInt('LINES240', 0) <> 0;
  ShowFps := PrfInt('FPS', 0) <> 0;
  SndOn := PrfInt('SOUND', 1) <> 0;
  SndVol := MinL(100, MaxL(0, PrfInt('VOLUME', 80)));
  ChanMask := PrfInt('CHANNELS', 31) And 31;
  PadUse := PrfInt('PAD', 1) <> 0;
  DefaultKeys(0); DefaultKeys(1);
  For P := 0 To 1 Do
  Begin
    S := PrfGet('KEYS' + IStr(P + 1)) + ' ';
    X := 0;
    While (X < 8) And (Pos(' ', S) > 1) Do
    Begin
      Y := SVal(Copy(S, 1, Pos(' ', S) - 1), -1);
      If (Y >= 0) And (Y < 128) Then KeyMap[P, X] := Y;
      Delete(S, 1, Pos(' ', S));
      Inc(X);
    End;
  End;
  Paused := False; MenuOn := False; InDlg := 0;
  MonOn := False; MonBusy := False; KeysClear;
  StreamOn := 0; FullScr := False; SavW := 0; SavH := 0;
  OsdMsg := ''; OsdT := 0; FpsT := NowMs; FpsN := 0; FpsVal := 0; LastErr := '';
  For I := 0 To 4 Do StatTxt[I] := '';
  StatDirty := True;
  MdmLoad;
  PadLoad;
  ResetClock;
  Dummy := WinRegisterClass(Hab, Z('NESEMU'), LongInt(@ClientProc), 0, 0);
  Dummy := WinRegisterClass(Hab, Z('NESDLG'), LongInt(@DlgProc), 0, 0);
  Fl := FCF_TITLEBAR Or FCF_SYSMENU Or FCF_SIZEBORDER Or FCF_MINBUTTON Or FCF_MAXBUTTON Or FCF_TASKLIST;
  Frame := WinCreateStdWindow(HWND_DESKTOP, 0, LongInt(@Fl), Z('NESEMU'), Z2(AppName), 0, 0, 0, LongInt(@Client));
  BuildMenu;
  ScrW := WinQuerySysValue(HWND_DESKTOP, SV_CXSCREEN); ScrH := WinQuerySysValue(HWND_DESKTOP, SV_CYSCREEN);
  { profondeur de l'ecran : 24 bits par point des 15 bits, 256 couleurs,
    ou 16 couleurs tramees }
  ScrBpp := 4;
  Hdc := WinOpenWindowDC(Client);
  If Hdc <> 0 Then
    If DevQueryCaps(Hdc, 16, 1, LongInt(@ScrBpp)) = 0 Then ScrBpp := 4;
  If ScrBpp >= 15 Then OutMode := 0
  Else If ScrBpp = 8 Then OutMode := 1
  Else
  Begin
    OutMode := 2;
    InitDither;
  End;
  LastEmph := 0;
  OutMax := MaxL(ScrW, 640) * MaxL(ScrH, 480) * 3 + 4 * MaxL(ScrH, 480) + 64;
  OutBuf := BigMem(OutMax);
  CliW := 384; CliH := 336 + StatH;
  Layout;
  If Not ZoomFits(Zoom) Then Zoom := 1;
  If Not ZoomFits(Zoom) Then Zoom := 0;
  { position gardee (coin haut gauche), si elle tient dans l'ecran }
  S := PrfGet('POS') + ' ';
  X := -1; Y := -1;
  If Pos(' ', S) > 1 Then
  Begin
    X := SVal(Copy(S, 1, Pos(' ', S) - 1), -1);
    Delete(S, 1, Pos(' ', S));
    If Pos(' ', S) > 1 Then Y := SVal(Copy(S, 1, Pos(' ', S) - 1), -1);
  End;
  If (X >= 0) And (Y >= 100) And (X < ScrW - 64) And (Y <= ScrH) Then
    Dummy := WinSetWindowPos(Frame, HWND_TOP, X, Y - 100, 100, 100, SWP_SIZE Or SWP_MOVE)
  Else
    Dummy := WinSetWindowPos(Frame, HWND_TOP, 0, 0, 0, 0, SWP_SIZE Or SWP_MOVE);
  ApplyZoom;
  Dummy := WinSetWindowPos(Frame, HWND_TOP, 0, 0, 0, 0, SWP_ZORDER Or SWP_SHOW Or SWP_ACTIVATE);
  Dummy := WinSetActiveWindow(HWND_DESKTOP, Frame);
  Dummy := WinSetFocus(HWND_DESKTOP, Client);
  If Arg <> '' Then OpenRom(Arg);
  Dummy := WinStartTimer(Hab, Client, TimerId, 10);
  While WinGetMsg(Hab, LongInt(@Qmsg), 0, 0, 0) <> 0 Do Dummy := WinDispatchMsg(Hab, LongInt(@Qmsg));
  Dummy := WinDestroyWindow(Frame);
END.
{$ELSE}


Procedure WritePpm(Name : String);
Var T : Text; X, Y, C : LongInt;
Begin
  Assign(T, Name);
  Rewrite(T);
  WriteLn(T, 'P3');
  WriteLn(T, '256 240');
  WriteLn(T, '255');
  For Y := 0 To 239 Do
    For X := 0 To 255 Do
    Begin
      C := NesRgb[FrameBuf[Y * 256 + X] And 63];
      WriteLn(T, (C Shr 16) And 255, ' ', (C Shr 8) And 255, ' ', C And 255);
    End;
  Close(T);
End;

Var
  WavF : File;
  WavN : LongInt;

Procedure WavOpen(Name : String);
Var H : Array[0..43] Of Byte; I : LongInt;
Begin
  For I := 0 To 43 Do H[I] := 0;
  Assign(WavF, Name);
  Rewrite(WavF, 1);
  BlockWrite(WavF, H, 44);
  WavN := 0;
End;

Procedure WavAdd;
Var I : LongInt; B : Array[0..8191] Of Byte;
Begin
  For I := 0 To AudN - 1 Do
  Begin
    B[I * 2] := AudBuf[I] And 255;
    B[I * 2 + 1] := (AudBuf[I] Shr 8) And 255;
  End;
  BlockWrite(WavF, B, AudN * 2);
  Inc(WavN, AudN * 2);
End;

Procedure PutL(Var H : Array Of Byte; P, V : LongInt);
Begin
  H[P] := V And 255; H[P + 1] := (V Shr 8) And 255; H[P + 2] := (V Shr 16) And 255; H[P + 3] := (V Shr 24) And 255;
End;

Procedure WavClose;
Var H : Array[0..43] Of Byte;
Begin
  H[0] := Ord('R'); H[1] := Ord('I'); H[2] := Ord('F'); H[3] := Ord('F');
  PutL(H, 4, WavN + 36);
  H[8] := Ord('W'); H[9] := Ord('A'); H[10] := Ord('V'); H[11] := Ord('E');
  H[12] := Ord('f'); H[13] := Ord('m'); H[14] := Ord('t'); H[15] := Ord(' ');
  PutL(H, 16, 16); H[20] := 1; H[21] := 0; H[22] := 1; H[23] := 0;
  PutL(H, 24, AudRate); PutL(H, 28, AudRate * 2); H[32] := 2; H[33] := 0; H[34] := 16; H[35] := 0;
  H[36] := Ord('d'); H[37] := Ord('a'); H[38] := Ord('t'); H[39] := Ord('a');
  PutL(H, 40, WavN);
  Seek(WavF, 0);
  BlockWrite(WavF, H, 44);
  Close(WavF);
End;

Var
  Arg, Mode : String;
  Frames, I, Code : LongInt;
  Started : Boolean;
  Dummy : LongInt;

BEGIN
  InitOps; InitInter; InitCrc; ApuInitMix;
  GetMem(Prg, PrgMax); GetMem(ChrMem, ChrMax); GetMem(StBuf, StateMax);
  ApuStep := Round(CpuHz * 65536.0 / (AudRate * 2));
  AudVol := 100; AudOn := True; ChanMask := 31;
  Arg := ParamStr(1); Mode := ParamStr(2);
  If Not LoadRom(Arg) Then
  Begin
    WriteLn('erreur : ', RomErr);
    Halt(1);
  End;
  WriteLn('ROM ', Arg, ' mapper ', Mapper, ' PRG ', RomPrgK, ' Ko CHR ', RomChrK, ' Ko crc ', Hx(RomCrc, 8));
  NesPower;
  If Mode = 'nestest' Then
  Begin
    Dummy := NesTest(ParamStr(3));
    Halt(0);
  End;
  Val(ParamStr(3), Frames, Code);
  If Frames <= 0 Then Frames := 600;
  If ParamStr(5) <> '' Then WavOpen(ParamStr(5));
  Started := False;
  For I := 1 To Frames Do
  Begin
    If Mode = 'pad' Then
    Begin
      If (I Mod 60) < 30 Then PadState[0] := NB_RIGHT Or NB_A Else PadState[0] := NB_LEFT Or NB_B;
      If (I > 100) And (I < 110) Then PadState[0] := NB_START;
    End;
    RunFrame;
    If ParamStr(5) <> '' Then WavAdd;
    If CpuJam Then
    Begin
      WriteLn('KIL en ', Hx(JamPC, 4), ' image ', I);
      Break;
    End;
    If Mode = 'blargg' Then
    Begin
      If (Sram[1] = $DE) And (Sram[2] = $B0) And (Sram[3] = $61) Then
      Begin
        If Sram[0] = $80 Then Started := True
        Else If Started And (Sram[0] < $80) Then
        Begin
          WriteLn('resultat ', Sram[0], ' : ', BlarggText);
          Break;
        End
        Else If Sram[0] = $81 Then
        Begin
          { demande de remise a zero }
          NesReset;
        End;
      End;
    End;
  End;
  If Mode = 'blargg' Then WriteLn('etat ', Hx(Sram[0], 2), ' image ', I, ' : ', BlarggText);
  If ParamStr(4) <> '' Then WritePpm(ParamStr(4));
  If ParamStr(5) <> '' Then WavClose;
  WriteLn('images ', FrameNo, ' PC=', Hx(RPC, 4), ' F0=', Hx(Ram[$F0],2), ' F8=', Hx(Ram[$F8],2));
END.
{$ENDIF}
