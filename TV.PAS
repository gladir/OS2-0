{ @author: Sylvain Maltais (support@gladir.com)
  @created: 2026
  @website(https://www.gladir.com/os2-0)
  @abstract(Target: OS2PC -COS2)
  @description: TV - Televiseur (syntoniseur TV) du dossier Multimedia :
                television numerique ATSC (antenne) et QAM (cable) par la
                clef USB Mygica (Geniatech) A681B, mode Air (NTSC
                analogique), changement de canal, recherche des canaux,
                enregistrement et horaire tele (guide PSIP), avec une
                source de demonstration quand aucune clef n'est branchee.
}

{ TV [/DEMO] [/TEST [/CON]] [/USBTEST] [fichier.TS]

  Televiseur est le syntoniseur TV (TV Tuner) d'OS2-Zero. La fenetre
  (Presentation Manager, apparence d'OS/2 Warp 3, 632 x 420 points,
  lisible en 16 couleurs) a cinq vues choisies par les onglets, le menu
  Affichage ou la touche Tab :

  - Television : l'image du canal (cadre 4:3, bandes noires pour le 16:9),
    a droite le canal (numero x.y, indicatif, nom long), l'emission en
    cours et la suivante (guide), la source, le canal RF et sa frequence,
    la modulation, le niveau du signal (barre et rapport signal/bruit),
    le verrouillage et l'enregistrement en cours ; dessous, les boutons
    Canal -, Canal +, Rechercher, Enregistrer et Horaire ;
  - Canaux : la liste des canaux trouves dans le mode courant (numero,
    nom, canal RF, frequence, modulation, programme MPEG) : Entree ou un
    double clic choisit le canal ;
  - Horaire : la grille des emissions (un rang par canal, 3 heures par
    page, colonnes d'une demi-heure), fleches pour se deplacer, Pg
    prec./suiv. pour changer d'heure ; le cadre du bas donne le titre,
    l'heure, la duree et la description (ETT) de l'emission choisie ;
    Entree programme son enregistrement ;
  - Enregistrements : les enregistrements programmes (canal, jour, heure,
    duree, etat) et les fichiers enregistres de C:\TV (taille, date) ;
    Entree relit un fichier .TS, Suppr retire une programmation ;
  - Syntoniseur : la clef (detectee ou non), ses identifiants USB, le
    micrologiciel, la puce, le signal et les compteurs du flux, et le
    journal du pilote.

  Menus : Fichier (Ouvrir un fichier TS, Enregistrer l'image BMP,
  Quitter), Canal (suivant, precedent, aller au canal x.y, canal
  precedent, rechercher les canaux, effacer la liste), Source (Antenne,
  Air, Cable ; syntoniseur, demonstration), Affichage (les cinq vues,
  son coupe), Enregistrement (enregistrer maintenant, arreter,
  enregistrer pendant..., programmer..., enregistrements programmes),
  Horaire (grille, emission en cours, programmer l'emission choisie,
  actualiser l'horaire de tous les canaux), Aide (utilisation,
  syntoniseurs et micrologiciel, a propos).
  Touches : + / - ou Pg prec. / Pg suiv. (canal), chiffres et point
  (aller au canal), Retour arriere (canal precedent), R (enregistrer),
  S (arreter), M (son), F2 (horaire), F5 (rechercher), F1 (aide), F3
  (quitter).

  Les modes Antenne, Air et Cable (Amerique du Nord)
  ---------------------------------------------------
  - Antenne : television numerique ATSC 1.0 hertzienne, modulation 8VSB,
    canaux RF 2 a 36 (plan apres la reattribution de 2020 : 2-4 a
    57-69 MHz, 5-6 a 79-85 MHz, 7-13 a 177-213 MHz, 14-36 a 473-605
    MHz, centres des canaux de 6 MHz) ; canaux virtuels x.y lus dans la
    TVCT (PSIP).
  - Air : television analogique NTSC hertzienne, canaux 2 a 69 (meme
    plan, prolonge jusqu'a 803 MHz). La clef A681B ne la capte pas : sa
    puce MxL692 n'a pas de demodulateur analogique (voir plus bas) ; les
    stations NTSC de pleine puissance ont cesse en 2009 aux Etats-Unis
    et en 2011 au Canada, les dernieres de faible puissance en 2021. Le
    mode Air sert donc a un syntoniseur analogique et a la
    demonstration (mire NTSC avec de la neige).
  - Cable : cable numerique en clair (ClearQAM, ITU-T J.83 annexe B,
    QAM 64 ou 256 reconnue par le demodulateur) sur le plan EIA/CEA-542
    "STD" (canaux 2 a 134, 57 a 855 MHz) ; canaux x.y de la CVCT quand
    le cablodistributeur en envoie une, sinon RF-programme (ex. 78-1).
    Le cable analogique NTSC (memes canaux) n'est que dans la
    demonstration. Les canaux chiffres sont ecartes.

  La clef Mygica A681B
  --------------------
  Recherche faite sur les sources publiques suivantes (decembre 2026) :
   - pilote Linux : "[RFC PATCH 2/2] media: dvb-usb-v2: Add support for
     Geniatech/MyGica A681B and PT682C", Forest Crossman, liste
     linux-media, 1er octobre 2025 (lkml.org/lkml/2025/10/1/136) : la
     clef est une MxL692 (syntoniseur et demodulateur ATSC/QAM en une
     seule puce, MaxLinear) derriere le pont USB du pilote dvbsky ;
   - drivers/media/dvb-frontends/mxl692.c (Brad Love, 2020, d'apres le
     code MaxLinear publie sous GPL 2) et
     drivers/media/usb/dvb-usb-v2/dvbsky.c (Max Nibble, 2013) du noyau
     Linux (github.com/torvalds/linux) ;
   - projet "mygica-mxl692-tv" (github.com/lowrck/mygica-mxl692-tv) :
     portage en espace utilisateur de ces deux pilotes (Android), qui
     confirme les identifiants et le reglage du flux MPEG ;
   - fiche Geniatech A681 (54 a 862 MHz, ATSC 8VSB et QAM 64/256).
  Identifiants USB : 1F4D:692F (A681B), 1F4D:E691 (PT682C, la meme
  carte), 1F4D:692A (variante MxL691 : ATSC seulement, pas de cable).
  Malgre son annonce ("antenne TV analogique"), la clef est NUMERIQUE
  seulement : la MxL692 fait l'ATSC 8VSB et le QAM annexe B, pas le NTSC.
  Il n'y a pas de decodeur analogique ni de convertisseur de son sur la
  carte : le flux de transport MPEG-2 (TS) sort du demodulateur et passe
  par le pont USB.

  Pilote (dans ce programme) :
  1. Pile USB : GAMEPAD.DLL (UHCI, OHCI, EHCI, xHCI), chargee a la demande
     (DosLoadModule) ; la clef est haute vitesse (USB 2.0) : EHCI ou xHCI.
     GAMEPAD.DLL la classe "Syntoniseur TV USB" et ouvre trois flux en
     bloc : point 01h en sortie (commandes, UsbStrWrite), 81h en entree
     (reponses) et 82h en entree (flux TS, 16 Ko par transfert).
  2. Pont DVBSky (dvbsky.c) : chaque commande est un transfert en bloc
     sur 01h suivi de la reponse sur 81h. 0Eh port valeur : sortie
     generale (GPIO) ; 08h adresse longueur donnees... : ecriture I2C
     (60 octets au plus) ; 09h longueur_ecrite longueur_lue adresse
     donnees... : lecture I2C (la reponse a un octet d'etat puis les
     donnees) ; 37h 00h 00h puis 36h 03h 00h : arret puis depart du flux
     TS. Remise a zero de la MxL692 : GPIO 80h a 0, 100 ms, puis a 1.
  3. MxL692 (mxl692.c), adresse I2C 60h. Acces memoire : FCh longueur
     adresse(4) valeur(4) en ecriture, FBh 04h adresse(4) puis lecture de
     4 octets ; messages a la micro-programmation : FEh longueur puis un
     en-tete de 8 octets (code, numero de sequence, taille, etat, somme
     de controle) et les parametres, mots de 32 bits inverses octet par
     octet ; reponse lue par FDh 00h puis par mots de 4 octets. Somme :
     somme des mots gros-boutistes XOR DEADBEEFh. Initialisation :
     memoire 80000100h = 2 (I2C), regulateurs (90000000h, 90000018h),
     quartz (capacite 26, etalonnage, pas de partage d'horloge),
     chargement du micrologiciel en deux segments (DRAM puis IRAM,
     blocs de 52 octets), 70000018h = 1 (depart du processeur), etat,
     version (puce 691, 248 ou 692), puis mode actif. Reglage d'un canal
     : type de demodulateur (ATSC 2, QAM 0), sortie MPEG (parallele, MSB
     d'abord, synchro d'un octet, horloge negative, 3 fils, 13,5 MHz),
     parametres QAM (annexe B, type automatique, debits 5,057 et 5,361
     Msymb/s), frequence (Hz) et largeur 6 MHz, puis ATSC_INIT ou
     QAM_RESTART ; etat : verrouillages, SNR (1/10 dB), erreurs.
  4. Micrologiciel : la MxL692 n'a pas de memoire morte ; son
     micrologiciel (dvb-demod-mxl692.fw, de MaxLinear) n'est PAS livre
     avec OS2-Zero. TV le cherche dans C:\TV\MXL692.FW, puis
     C:\TV\DVB-DEMOD-MXL692.FW, puis dans le pilote Windows de Geniatech
     copie en C:\TV\CYDTV.SYS (l'image y est retrouvee par son en-tete
     4D 31 10 02 40 00 00 80 et verifiee par sa somme). Sans lui, la clef
     est detectee mais ne peut pas recevoir : la vue Syntoniseur et
     Aide -> Syntoniseurs l'expliquent.
  Ce pilote est ecrit d'apres ces sources ; il n'a pas pu etre essaye
  sur une vraie clef (QEMU n'emule pas ce peripherique). La couche USB
  (flux en bloc en sortie et en entree) est essayee dans QEMU par
  TV /USBTEST sur une cle de stockage USB (commande INQUIRY du protocole
  Bulk-Only : CBW sur le point de sortie, reponse et CSW en entree).

  Image, son, guide
  -----------------
  - Le flux TS est demultiplexe ici : PAT, PMT, puis les tables PSIP
    (ATSC A/65) sur le PID 1FFBh : MGT (PID des EIT et ETT), TVCT/CVCT
    (canaux virtuels x.y, noms courts en UTF-16, noms longs du
    descripteur A0h, numero de programme, source_id), STT (heure GPS et
    ecart GPS-UTC), EIT-0 a EIT-3 (12 heures d'emissions par source) et
    ETT (descriptions). Les textes sont des "multiple string structure"
    (mode 0 : Latin-1, convertis en page 850) ; le texte comprime par
    Huffman (A/65 annexe C) n'est pas decode ("texte comprime").
  - Image MPEG-2 (ATSC : jusqu'a 1920 x 1080) : decodeur V2 recopie de
    APPS/ANYMP4.PAS (portage de FFmpeg, LGPL 2.1 ou superieure), dans un
    fil preempte (KrnTaskCtl 37). L'image est convertie en BGR 24 bits
    directement a la taille du cadre (448 points de large ; 336 lignes
    en 4:3, 252 en 16:9) : GpiDrawBits la recopie sans etirement (son
    chemin rapide vers l'ecran VESA). Quatre tampons : le fil video
    n'ecrit jamais dans celui que la fenetre recopie (VDraw). L'octet
    bleu evite 00h, 80h, CCh et FFh (ClipB) : ce chemin de PMGPI
    remplace un pel egal a une des 16 couleurs par defaut de PM par la
    couleur du VGA, ce qui changeait la teinte des aplats par blocs.
    Si le decodage prend du retard, les images B sont sautees, puis
    tout jusqu'a l'image I suivante. Un flux H.264 (ATSC 1.0 ne
    l'emploie pas) donne un message.
  - Son AC-3 (Dolby Digital, ATSC A/52) : decodeur recopie de
    APPS/VIDPLAY.PAS (ProcessAC3E, d'apres FFmpeg, LGPL 2.1 ou
    superieure), mixe en stereo et joue par MDM.DLL (MdmStream/MdmFeed)
    dans un deuxieme fil.
  - Horaire : les emissions des EIT sont gardees par canal (source_id,
    canal RF) et dans C:\TV\HORAIRE.DAT ; Horaire -> Actualiser parcourt
    les canaux RF connus (environ 6 secondes chacun) pour remplir la
    grille de tous les canaux. L'heure locale vient de la STT et de
    l'horloge du systeme (fuseau arrondi au quart d'heure).
  - Enregistrement numerique : les paquets TS du programme (PAT, PMT,
    image, son, PCR, PSIP, EIT et ETT) vont dans C:\TV\MMJJHHMM.TS ;
    Enregistrement -> Enregistrer pendant... arrete au bout de la duree.
    Les enregistrements programmes (C:\TV\PROGRAM.DAT) se font tant que
    Televiseur est ouvert : a l'heure, le canal est choisi et le fichier
    ecrit. Fichier -> Ouvrir relit un .TS (le sien, ou un autre fichier
    ATSC/MPEG-2), au rythme de ses PCR.
  - Enregistrement analogique (mode Air) : la clef A681B ne recoit pas
    le NTSC, et les mires de demonstration sont calculees : il n'y a pas
    de flux a enregistrer, Televiseur le dit dans une boite (pas de
    fichier AVI pour l'instant).
  - Canaux : C:\TV\CANAUX.DAT (un canal par ligne).

  Demonstration
  -------------
  Sans clef (c'est le cas dans QEMU), la barre d'etat le dit ("Aucun
  syntoniseur Mygica A681B detecte") et la source de demonstration est
  prise : tout ce qui vient d'elle est marque DEMONSTRATION. Antenne : le
  canal RF 7 joue C:\TV\DEMO.TS en boucle (deux canaux 2.1 et 2.2, image
  MPEG-2 352 x 240, son AC-3, et de vraies tables PSIP : TVCT, STT, EIT,
  ETT, dont les heures sont recalees sur l'heure actuelle), le canal RF
  22 une mire numerique ; Air : les canaux 3, 9 et 12 sont des mires
  NTSC simulees, plus ou moins enneigees ; Cable : le canal 78 (QAM)
  joue DEMO.TS (78-1, 78-2), le canal 3 une mire analogique. La
  recherche des canaux, le guide, l'enregistrement et la programmation
  marchent comme avec la clef. DEMO.TS a ete fait pour OS2-Zero (mires
  de FFmpeg, tables PSIP ecrites par un petit outil) : les emissions sont
  fictives.

  Canal 0.1 "Feu de cheminee" (demande 306)
  ------------------------------------------
  Un canal local, qui ne vient ni de l'antenne ni du cable : il est en
  tete de la liste dans les trois modes, avec ou sans syntoniseur (et
  en demonstration), et il n'est jamais ecrit dans CANAUX.DAT. On y va
  comme ailleurs (Canal + / -, taper 0.1 puis Entree, liste des
  canaux) ; l'horaire donne "Feu de cheminee" 24 heures sur 24. Il ne
  s'enregistre pas (aucun flux MPEG-2 : tout est calcule) : une boite
  le dit.
  - Image : calculee en direct par le fil de la source (pkFire,
    FoFrame), en nombres entiers seulement (pas de virgule flottante).
    La scene fixe (foyer voute de briques sable et ocre, briques du
    fond et des cotes en perspective, sol de cendres, trois buches
    procedurales : ecorce en plaques (cellules de Worley deformees),
    bout coupe avec cernes et fentes, bois carbonise "en peau de
    crocodile" dont les fentes rougeoient, lit de braises) est dessinee
    une fois par taille d'image (FoPrepare) dans un tampon BGR, avec
    pour chaque point une zone (fond, buche, braises, devant) et son
    occlusion. A chaque image (FoFlames) : une grille de chaleur de
    96 x 84 cases faite de langues de flamme (enveloppes gaussiennes
    qui s'amincissent en montant, hauteurs en marche aleatoire lente,
    balancement) erodees par un bruit de valeur fractal (fbm 8.8 fixe)
    qui defile vers le haut, lissee dans le temps et par un filtre
    [1 2 1] ; FoCompose l'agrandit (bilineaire) et ajoute la couleur du
    corps noir (blanc-jaune au coeur, orange puis rouge aux bords) a la
    scene eclairee par la lumiere du feu (tables FoMulR/G/B qui suivent
    l'intensite des flammes) ; les fentes des buches et les braises
    pulsent lentement (grille FoPul) ; de rares etincelles montent ; la
    buche du milieu s'affaisse doucement toutes les 4 a 12 minutes. Les
    decalages du bruit sont pris modulo 65536 : rien ne deborde, meme
    apres des heures. Au-dela de 520000 points, l'image est calculee a
    demi-resolution et doublee. En 16 couleurs (DevQueryCaps), l'image
    est tramee (matrice de Bayer 4 x 4 entre deux couleurs du VGA) et
    devient une image de 8 bits par point a palette (BgrIdx) : le
    chemin rapide de PMGPI la recopie sans chercher la couleur la plus
    proche de chaque point.
  - Son : seulement le feu de bois (SfFill, dans le fil du son a la
    place de la mire, par MdmStream/MdmFeed comme le reste) :
    grondement doux (bruit brun filtre), froissement 300-1200 Hz,
    crepitements et petits claquements au hasard (bruit derive sous
    enveloppe, resonateurs amortis de 350 a 2050 Hz, grappes de
    micro-crepitements, taux qui varie lentement), et, rarement, le
    sifflement de la seve. Rien ne se repete en boucle ; le son coupe
    (M) et le volume de Televiseur s'appliquent.

  Fenetre agrandissable et plein ecran
  ------------------------------------
  La fenetre a une bordure de taille et un bouton Agrandir : le cadre
  de l'image, les boutons et les colonnes suivent (Layout ; au moins
  632 x 420). Les images (MPEG-2, mires, feu) sont produites a la
  taille du cadre (VidBoxW x VidBoxH, BoxFit) pour garder le chemin
  rapide de GpiDrawBits. Affichage -> Plein ecran (F11, Alt+Entree, ou
  double clic sur l'image) : le cadre sort de l'ecran et seule l'image
  reste, sur fond noir ; Echap, F11 ou un double clic reviennent a la
  fenetre.

  Canal 0.2 "Meteo" (demande 306)
  --------------------------------
  Un deuxieme canal local, range juste apres le 0.1 et branche comme
  lui (kdWeather, origine orLocal : avec ou sans syntoniseur, dans les
  trois modes, jamais dans CANAUX.DAT ; Canal + / -, 0.2 puis Entree,
  liste ; horaire "Meteo en continu" 24 heures sur 24 ; il ne
  s'enregistre pas : une boite le dit). Une emission meteo en continu :
  - Donnees : Open-Meteo (api.open-meteo.com/v1/forecast, gratuit, sans
    clef, CC BY 4.0). Le fil MeThread (preempte, KrnTaskCtl 37) ne
    travaille que si le canal est regarde ; il charge TCPIP32.DLL et
    TLS32.DLL a la demande (DosLoadModule : Televiseur demarre sans
    elles) et demande en HTTPS (port 443), puis en HTTP (port 80) si la
    poignee de main TLS echoue. Deux requetes a plusieurs coordonnees
    (tableau JSON) : les villes du pays courant (current =
    temperature_2m, relative_humidity_2m, apparent_temperature,
    weather_code, wind_speed_10m, is_day ; daily = weather_code,
    temperature_2m_max/min sur 5 jours ; timezone=auto) puis 20 grandes
    villes du monde. Pays courant : METEOPAYS, sinon COUNTRY (CONFIG.SYS
    COUNTRY=), sinon Canada (Montreal 45.50, -73.57) ; 47 pays et
    298 villes en table (MePC, MeVN...). Lecteur JSON propre (MeParse :
    nombres en dixiemes, entiers seulement), en-tetes HTTP (Date:,
    Content-Length, chunked). Mise a jour toutes les 20 minutes ; en
    cas d'echec : nouvel essai dans 60 s sans donnees, 5 min si les
    anciennes donnees restent affichees (elles valent 6 heures).
    SET METEOHOTE=hote:port (HTTP) ou https://hote:port : serveur
    d'essai a la place d'api.open-meteo.com.
  - Image : une scene de reference de 640 x 480 (MeCan) ramenee a la
    taille du cadre (bilineaire ; tramee en 16 couleurs comme le 0.1).
    Le fond d'un segment (MeCache) est refait au changement de segment,
    de donnees ou de minute ; chaque image ajoute la presentatrice, le
    bandeau defilant, l'heure et les parties animees. Dessin vectoriel
    antialiase en nombres entiers (MeFill : polygones en 1/16 de point,
    4 sous-rangees), pictogrammes WMO dessines (soleil, lune, nuages,
    pluie, neige, orage, brouillard), carte du monde (contours dessines
    pour OS2-Zero, projection de Miller). Cinq segments en boucle (12 a
    18 s) : conditions actuelles de la grande ville du pays, previsions
    de 4 jours, villes du pays, carte du monde (elle montre chaque
    ville a tour de role) et grandes villes du monde avec l'heure
    locale. Sans donnees : "Nous eprouvons des difficultes techniques"
    sur une mire, avec la raison et le compte a rebours du nouvel essai.
  - Presentatrice : un dessin anime original (cheveux blonds, veste
    rouge) ; elle cligne des yeux, parle (bouche), montre la carte du
    bras, change de pose a chaque segment et s'excuse pendant les
    difficultes techniques.
  - Son : musique d'ambiance douce composee et calculee ici (MuFill :
    nappe, basse, arpege avec echo) ; M et le volume s'appliquent.

  /DEMO : demonstration meme si une clef est branchee.
  /TEST : essai sans fenetre (COM1, ou la sortie standard avec /CON) :
  detection USB, lecture de DEMO.TS (tables, image, son), recherche des
  canaux de demonstration, enregistrement de 3 secondes et relecture,
  canal 0.1 (images par seconde en 448 x 336, 640 x 480 et tramee en
  16 couleurs, son produit), canal 0.2 (JSON d'essai d'un lieu et de
  plusieurs lieux, erreur d'Open-Meteo, JSON tronque, codes WMO, pays
  courant, musique, demande au reseau ou difficultes techniques, images
  par seconde, cout de chaque segment).
  /USBTEST : essai de la couche USB en bloc sur une cle de stockage. }

Program TV;

{$R-,S-,I-}
{ Optimiseur d OS2PC : variables locales et parametres de 32 bits dans
  ESI, EDI ou EBX, optimisations a lucarne (voir OS2PC.PAS, RvFlush) }
{$OPTIMIZATION REGVAR,PEEPHOLE}

Type
  TBytes = Array[0..$3FFFFFFF] Of Byte;
  PBytes = ^TBytes;
  TLongs = Array[0..$0FFFFFFF] Of LongInt;
  PLongs = ^TLongs;
  PLong = ^LongInt;

Const
  { zone cliente de depart (la fenetre s'agrandit : voir Layout) }
  CW0 = 632; CH0 = 420;
  TopH = 26;
  MaxLines = 600;

  { cadre de l'image de depart (vue Television) }
  VW0 = 448; VH0 = 336;

  WM_PAINT = $0023; WM_COMMAND = $0020; WM_CONTROL = $0030; WM_TIMER = $0024; WM_CLOSE = $0029;
  WM_QUIT = $002A; WM_CHAR = $007A; WM_ERASEBACKGROUND = $004F;
  WM_BUTTON1DOWN = $0071; WM_BUTTON1DBLCLK = $0073;
  FCF_TITLEBAR = 1; FCF_SYSMENU = 2; FCF_SIZEBORDER = 8; FCF_MINBUTTON = $10; FCF_MAXBUTTON = $20;
  FCF_DLGBORDER = $100; FCF_TASKLIST = $800;
  WM_SIZE = $0007;
  HWND_DESKTOP = 1; HWND_TOP = 3;
  SWP_SIZE = 1; SWP_MOVE = 2; SWP_ZORDER = 4; SWP_SHOW = 8; SWP_ACTIVATE = $80; SWP_MAXIMIZE = $800;
  SWP_RESTORE = $1000;
  MIS_TEXT = 1; MIS_SUBMENU = $10; MIS_SEPARATOR = 4;
  MM_SETITEMATTR = $0192; MIA_CHECKED = $2000; MIA_DISABLED = $4000;
  SV_CXSCREEN = 20; SV_CYSCREEN = 21;
  MB_OK = 0; MB_OKCANCEL = 1; MB_YESNO = 4; MB_QUERY = $10; MB_ICONEXCLAMATION = $20; MB_ICONINFO = $30;
  MB_MOVEABLE = $4000; MBID_OK = 1; MBID_YES = 6;
  KC_CHAR = 1; KC_VIRTUALKEY = 2; KC_ALT = $20; KC_KEYUP = $40;
  VK_BACKSPACE = $05; VK_TAB = $06; VK_BACKTAB = $07; VK_NEWLINE = $08; VK_ESC = $0F; VK_SPACE = $10;
  VK_PAGEUP = $11; VK_PAGEDOWN = $12; VK_END = $13; VK_HOME = $14;
  VK_LEFT = $15; VK_UP = $16; VK_RIGHT = $17; VK_DOWN = $18; VK_DELETE = $1B; VK_ENTER = $1E;
  VK_F1 = $20; VK_F2 = $21; VK_F3 = $22; VK_F4 = $23; VK_F5 = $24; VK_F11 = $2A;
  CLR_PALEGRAY = 15;
  DT_LEFT = 0; DT_VCENTER = $400;
  WC_BUTTON = $FFFF0003; WC_STATIC = $FFFF0005; WC_ENTRYFIELD = $FFFF0006; WC_LISTBOX = $FFFF0007;
  WS_VISIBLE = $80000000; WS_TABSTOP = $00020000; WS_GROUP = $00010000;
  BS_PUSHBUTTON = 0; BS_DEFAULT = $0400;
  SS_TEXT = 1;
  ES_AUTOSCROLL = 4; ES_MARGIN = 8;
  EM_SETSEL = $0142; EM_SETTEXTLIMIT = $0143;
  LM_INSERTITEM = $0161; LM_SELECTITEM = $0164; LM_QUERYSELECTION = $0165; LM_DELETEALL = $016E;
  LN_ENTER = 5;
  ID_OK = 1; ID_CANCEL = 2;

  { commandes }
  cmOpen = 100; cmSnap = 101; cmQuit = 102;
  cmNext = 110; cmPrev = 111; cmGoto = 112; cmLast = 113; cmScan = 114; cmClear = 115;
  cmMode0 = 120; cmSrcTuner = 124; cmSrcDemo = 125;
  cmView0 = 130; cmMute = 136; cmFull = 137;
  cmRecNow = 140; cmRecStop = 141; cmRecFor = 142; cmProg = 143; cmProgList = 144;
  cmGuide = 150; cmNow = 151; cmProgSel = 152; cmGuideRefresh = 153;
  cmHelp = 160; cmTuners = 161; cmAbout = 162;
  cmBtn = 170;

  TM_UI = 1;
  UiMs = 40;

  { modes (source du signal) }
  mdAnt = 0; mdAir = 1; mdCab = 2;
  { modulations }
  moVsb = 1; moQam = 2; moNtsc = 3;
  { genre d'un canal (kdFire : canal local 0.1 Feu de cheminee ;
    kdWeather : canal local 0.2 Meteo) }
  kdDigital = 0; kdAnalog = 1; kdBars = 2; kdFire = 3; kdWeather = 4;
  { origine (orLocal : canal calcule par Televiseur, ni antenne ni cable) }
  orTuner = 0; orDemo = 1; orFile = 2; orLocal = 3;
  { sources }
  skNone = 0; skTuner = 1; skDemo = 2; skFile = 3;

  MaxCh = 240;
  MaxEv = 1500;
  MaxProg = 32;
  MaxFiles = 64;
  MaxProgTs = 16;

  { couleurs : les 16 du VGA (indices de la palette de l'image) }
  cBlack = 0; cDBlue = 1; cDGreen = 2; cDCyan = 3; cDRed = 4; cDMag = 5; cBrown = 6; cGray = 7;
  cDGray = 8; cBlue = 9; cGreen = 10; cCyan = 11; cRed = 12; cMag = 13; cYellow = 14; cWhite = 15;
  VgaRgb : Array[0..15] Of LongInt = (
    $000000, $000080, $008000, $008080, $800000, $800080, $808000, $C0C0C0,
    $808080, $0000FF, $00FF00, $00FFFF, $FF0000, $FF00FF, $FFFF00, $FFFFFF);

  NViews = 5;
  ViewName : Array[0..4] Of String[16] = ('T'#130'l'#130'vision', 'Canaux', 'Horaire', 'Enregistrements',
                                          'Syntoniseur');
  ModeName : Array[0..2] Of String[8] = ('Antenne', 'Air', 'C'#131'ble');
  ModeLong : Array[0..2] Of String[40] = ('Antenne - ATSC num'#130'rique (8VSB)',
                                          'Air - NTSC analogique',
                                          'C'#131'ble - QAM num'#130'rique et NTSC');
  JourNom : Array[0..6] Of String[3] = ('dim', 'lun', 'mar', 'mer', 'jeu', 'ven', 'sam');

Type
  TChan = Record
    Mode, Rf, Freq, Modul, Kind, Origin : LongInt;     { Freq en kHz }
    Major, Minor, Prog, Src, Tsid, Vct, Svc : LongInt;
    VPid, APid, PmtPid, PcrPid, VType, AType : LongInt;
    Name : String[8];
    Long : String[40];
  End;

  TEvent = Record
    Used, Origin, Mode, Rf, Src, EvId : LongInt;
    Start, Dur : LongInt;                               { secondes depuis 2000 (heure locale) }
    Title : String[70];
    Desc : String[250];
  End;

  TProgRec = Record
    Used, Origin, Mode, Rf, Major, Minor, Prog : LongInt;
    Start, Dur, State : LongInt;                        { State : 0 attente, 1 en cours, 2 fait, 3 manque }
    Title : String[40];
  End;

  { programme d'un flux TS (PAT/PMT) }
  TTsProg = Record
    Num, PmtPid, PcrPid, VPid, APid, VType, AType : LongInt;
  End;

Function WinInitialize(Fl : LongInt) : LongInt; External 'PMWIN';
Function WinCreateMsgQueue(Hab, N : LongInt) : LongInt; External 'PMWIN';
Function WinGetMsg(Hab, P, HF, First, Last : LongInt) : LongInt; External 'PMWIN';
Function WinDispatchMsg(Hab, P : LongInt) : LongInt; External 'PMWIN';
Function WinRegisterClass(Hab, PName, Proc, Style, Cb : LongInt) : LongInt; External 'PMWIN';
Function WinCreateStdWindow(HPar, Style, PFl, PCls, PTitle, CStyle, Hmod, Id, PClient : LongInt) : LongInt;
  External 'PMWIN';
Function WinCreateWindow(HPar, PCls, PName, Style, X, Y, Cx, Cy, HOwn, HBehind, Id, PCtl, PPres : LongInt) : LongInt;
  External 'PMWIN';
Function WinDestroyWindow(H : LongInt) : LongInt; External 'PMWIN';
Function WinDefWindowProc(H, Msg, Mp1, Mp2 : LongInt) : LongInt; External 'PMWIN';
Function WinBeginPaint(H, Hps, P : LongInt) : LongInt; External 'PMWIN';
Function WinEndPaint(Hps : LongInt) : LongInt; External 'PMWIN';
Function WinGetPS(H : LongInt) : LongInt; External 'PMWIN';
Function WinReleasePS(Hps : LongInt) : LongInt; External 'PMWIN';
Function WinFillRect(Hps, P, C : LongInt) : LongInt; External 'PMWIN';
Function WinDrawText(Hps, Cch, P, PR, Fg, Bg, Fl : LongInt) : LongInt; External 'PMWIN';
Function WinQueryWindowRect(H, P : LongInt) : LongInt; External 'PMWIN';
Function WinInvalidateRect(H, P, Inc : LongInt) : LongInt; External 'PMWIN';
Function WinSetWindowPos(H, HB, X, Y, Cx, Cy, Fl : LongInt) : LongInt; External 'PMWIN';
Function WinMessageBox(HPar, HOwn, PText, PCap, Id, Fl : LongInt) : LongInt; External 'PMWIN';
Function WinSendMsg(H, Msg, Mp1, Mp2 : LongInt) : LongInt; External 'PMWIN';
Function WinPostMsg(H, Msg, Mp1, Mp2 : LongInt) : LongInt; External 'PMWIN';
Function WinCreateMenu(HPar, P : LongInt) : LongInt; External 'PMWIN';
Function WinQuerySysValue(HD, Ix : LongInt) : LongInt; External 'PMWIN';
Function WinCalcFrameRect(H, P, FClient : LongInt) : LongInt; External 'PMWIN';
Function WinSetFocus(HD, H : LongInt) : LongInt; External 'PMWIN';
Function WinSetActiveWindow(HD, H : LongInt) : LongInt; External 'PMWIN';
Function WinEnableWindow(H, En : LongInt) : LongInt; External 'PMWIN';
Function WinSetWindowText(H, P : LongInt) : LongInt; External 'PMWIN';
Function WinQueryWindowText(H, Cch, P : LongInt) : LongInt; External 'PMWIN';
Function WinSetPresParam(H, Id, Cb, P : LongInt) : LongInt; External 'PMWIN';
Function WinStartTimer(Hab, H, Id, Dt : LongInt) : LongInt; External 'PMWIN';
Function WinStopTimer(Hab, H, Id : LongInt) : LongInt; External 'PMWIN';
Function WinQueryWindowPos(H, P : LongInt) : LongInt; External 'PMWIN';
Function WinOpenWindowDC(H : LongInt) : LongInt; External 'PMWIN';
Function DevQueryCaps(H, St, N, P : LongInt) : LongInt; External 'PMGPI';
Function GpiDrawBits(Hps, PBits, Pbmi, N, P, Rop, Fl : LongInt) : LongInt; External 'PMGPI';
Function DosLoadModule(PObj, CbObj, PName, PHmod : LongInt) : LongInt; External 'DOSCALLS';
Function DosQueryProcAddr(H, Ord, PName, PPfn : LongInt) : LongInt; External 'DOSCALLS';
Function DosQuerySysInfo(IStart, ILast, PBuf, CbBuf : LongInt) : LongInt; External 'DOSCALLS';
Function DosQueryPathInfo(PName, Lvl, PBuf, Cb : LongInt) : LongInt; External 'DOSCALLS';
Function DosSleep(Ms : LongInt) : LongInt; External 'DOSCALLS';
Function DosAllocMem(PPb, Cb, Flag : LongInt) : LongInt; External 'DOSCALLS';
Function DosFreeMem(Pb : LongInt) : LongInt; External 'DOSCALLS';
Function DosCreateThread(PTid, PFn, Param, Flags, CbStack : LongInt) : LongInt; External 'DOSCALLS';
Function DosGetDateTime(P : LongInt) : LongInt; External 'DOSCALLS';
Function DosCreateDir(PName, PEa : LongInt) : LongInt; External 'DOSCALLS';
Function DosDelete(PName : LongInt) : LongInt; External 'DOSCALLS';
Function DosFindFirst(PSpec, PHDir, Attr, PBuf, CbBuf, PCount, Level : LongInt) : LongInt; External 'DOSCALLS';
Function DosFindNext(HDir, PBuf, CbBuf, PCount : LongInt) : LongInt; External 'DOSCALLS';
Function DosFindClose(HDir : LongInt) : LongInt; External 'DOSCALLS';
Function DosExecPgm(PObj, CbObj, Flags, PArg, PEnv, PRes, PName : LongInt) : LongInt; External 'DOSCALLS';
Function KrnTaskCtl(Op, P1, P2, P3 : LongInt) : LongInt; External 'DOSCALLS' Name 'KrnTaskCtl';
Function VioGetFont(PInfo, H : LongInt) : LongInt; External 'VIOCALLS' Name 'VioGetFont';
Function MdmStream(PRing, RingBytes, Rate, Bits, Ch : LongInt) : LongInt; External 'MDM' Name 'MDMSTREAM';
Function MdmFeed(TotalBytes, EndFlag : LongInt) : LongInt; External 'MDM' Name 'MDMFEED';
Function MdmStop : LongInt; External 'MDM' Name 'MDMSTOP';
Function MdmVolume(V : LongInt) : LongInt; External 'MDM' Name 'MDMVOLUME';

Var
  Dummy, Hab, Hmq, MainFr, MainCl, MenuH : LongInt;
  Qmsg : Array[0..7] Of LongInt;
  ZBuf, ZBuf2 : Array[0..299] Of Byte;
  BigBuf : Array[0..4095] Of Byte;
  BigLen : LongInt;
  MnTpl : Array[0..4095] Of Byte;
  MnLen, MnCnt, MnSubHdr, MnSubOuter : LongInt;
  Font : Array[0..4095] Of Byte;
  FontH : LongInt;

  { mise en page (Layout) : zone cliente CW x CH, image en memoire BW x BH
    (BW multiple de 4), cadre de l'image VX, VY, VW x VH }
  CW, CH, BW, BH, VX, VY, VW, VH, PX1, PX2, BtnY, StatY : LongInt;
  FullScr : Boolean;                 { plein ecran : l'image seule }
  SavX, SavY, SavW, SavH, SavMax : LongInt;
  ScrW, ScrH, ScrBpp : LongInt;
  FbMax : LongInt;
  { taille de l'image voulue par la fenetre (lue par les fils qui la
    produisent) ; plus grande taille possible des tampons BGR }
  VidBoxW, VidBoxH, VidDither, RndMaxW, RndMaxH : LongInt;

  { image en memoire (8 bits par point, palette des 16 couleurs du VGA) }
  Fb, Prev : PBytes;
  Bmi : Array[0..16 + 256 * 4 - 1] Of Byte;
  VBmi : Array[0..15] Of Byte;
  PrevOk : Boolean;

  { canaux, guide, programmation }
  Chans : Array[0..MaxCh - 1] Of TChan;
  NChans : LongInt;
  Evs : Array[0..MaxEv - 1] Of TEvent;
  NEvs : LongInt;
  Progs : Array[0..MaxProg - 1] Of TProgRec;
  CurMode, CurCh, LastCh, ChanSeq, GuideSeq : LongInt;
  Muted : Boolean;
  Volume : LongInt;

  { source }
  SrcKind, WantDemo : LongInt;
  TunerFound, TunerReady : Boolean;
  TunerMsg : String[90];
  ForceDemo, TestMode, ToCon, UsbTestMode : Boolean;
  DemoPath : String[80];
  FilePath : String[120];
  StatMsg : String[90];
  StatMsgT : LongInt;

  { horloge }
  TzOfs, TzKnown, GpsLeap : LongInt;
  DemoShift : LongInt;

  { signal (du fil de travail) }
  SigLock, SigSnr10, SigQual, SigErr, SigPkts, SigBytes, SigTs : LongInt;
  SigDemo : Boolean;

{ ==================================================================== }
{ Utilitaires                                                           }
{ ==================================================================== }

Procedure PutZ(A : LongInt; S : String);
Var K : LongInt; P : PBytes;
Begin
  P := Pointer(A);
  For K := 1 To Length(S) Do P^[K - 1] := Ord(S[K]);
  P^[Length(S)] := 0;
End;

Function Z(S : String) : LongInt;
Begin
  PutZ(LongInt(@ZBuf), S);
  Z := LongInt(@ZBuf);
End;

Function Z2(S : String) : LongInt;
Begin
  PutZ(LongInt(@ZBuf2), S);
  Z2 := LongInt(@ZBuf2);
End;

Procedure BigAdd(S : String);
Var K : LongInt;
Begin
  For K := 1 To Length(S) Do
    If BigLen < SizeOf(BigBuf) - 2 Then
    Begin
      BigBuf[BigLen] := Ord(S[K]);
      Inc(BigLen);
    End;
  BigBuf[BigLen] := 0;
End;

Procedure S16(P : PBytes; O, V : LongInt);
Begin
  P^[O] := V And 255; P^[O + 1] := (V Shr 8) And 255;
End;

Procedure WrL(A, V : LongInt); Register;
Begin
  PLong(A)^ := V;
End;

Function RdL(A : LongInt) : LongInt; Register;
Begin
  RdL := PLong(A)^;
End;

Function RdB(A : LongInt) : LongInt; Register;
Begin
  RdB := PBytes(A)^[0];
End;

Function IStr(N : LongInt) : String;
Var S : String;
Begin
  Str(N, S);
  IStr := S;
End;

Function I2(N : LongInt) : String;
Begin
  If N < 10 Then I2 := '0' + IStr(N) Else I2 := IStr(N);
End;

Function LPad(S : String; N : Integer) : String;
Begin
  While Length(S) < N Do S := ' ' + S;
  LPad := S;
End;

Function RPad(S : String; N : Integer) : String;
Begin
  While Length(S) < N Do S := S + ' ';
  RPad := S;
End;

Function Cut(S : String; N : LongInt) : String;
Begin
  If Length(S) > N Then Cut := Copy(S, 1, N) Else Cut := S;
End;

Function HexN(V, N : LongInt) : String;
Const Dg : String[16] = '0123456789ABCDEF';
Var S : String; K : LongInt;
Begin
  S := '';
  For K := N - 1 DownTo 0 Do S := S + Dg[((V Shr (K * 4)) And 15) + 1];
  HexN := S;
End;

Function UpStr(S : String) : String;
Var K : LongInt;
Begin
  For K := 1 To Length(S) Do If (S[K] >= 'a') And (S[K] <= 'z') Then S[K] := Chr(Ord(S[K]) - 32);
  UpStr := S;
End;

{ valeur x 10 -> "29,9" }
Function Dec10(V : LongInt) : String;
Var S : String;
Begin
  S := '';
  If V < 0 Then
  Begin
    S := '-';
    V := -V;
  End;
  Dec10 := S + IStr(V Div 10) + ',' + IStr(V Mod 10);
End;

{ kHz -> "177,000 MHz" (ou "57 MHz") }
Function FreqStr(K : LongInt) : String;
Var S : String;
Begin
  S := IStr(K Div 1000);
  If K Mod 1000 <> 0 Then S := S + ',' + Copy(IStr(1000 + K Mod 1000), 2, 3);
  FreqStr := S + ' MHz';
End;

Function MsNow : LongInt;
Var T : LongInt;
Begin
  T := 0;
  Dummy := DosQuerySysInfo(14, 14, LongInt(@T), 4);
  MsNow := T;
End;

Function FileExists(S : String) : Boolean;
Var Info : Array[0..63] Of Byte;
Begin
  FileExists := DosQueryPathInfo(Z(S), 1, LongInt(@Info), 64) = 0;
End;

{ COM1 (mode /TEST) }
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

Procedure Out(S : String);
Begin
  If ToCon Then WriteLn(S) Else ComOut(S);
End;

{ exceptions du x87 masquees (donnees de flux abimees : pas d'arret) }
Procedure FpuQuiet;
Var X : Word;
Begin
  X := $137F;
  asm
    fldcw X
  end;
End;

{ ---- dates : secondes depuis le 1er janvier 2000 (heure locale) ---- }

Function DaysFromCivil(Y, M, D : LongInt) : LongInt;
Var Era, Yoe, Doy, Doe : LongInt;
Begin
  If M <= 2 Then Dec(Y);
  If Y >= 0 Then Era := Y Div 400 Else Era := (Y - 399) Div 400;
  Yoe := Y - Era * 400;
  If M > 2 Then Doy := (153 * (M - 3) + 2) Div 5 + D - 1 Else Doy := (153 * (M + 9) + 2) Div 5 + D - 1;
  Doe := Yoe * 365 + Yoe Div 4 - Yoe Div 100 + Doy;
  DaysFromCivil := Era * 146097 + Doe - 730425;      { 0 = 2000-01-01 }
End;

Procedure CivilFromDays(Z0 : LongInt; Var Y, M, D : LongInt);
Var Era, Doe, Yoe, Doy, Mp, Zz : LongInt;
Begin
  Zz := Z0 + 730425;
  If Zz >= 0 Then Era := Zz Div 146097 Else Era := (Zz - 146096) Div 146097;
  Doe := Zz - Era * 146097;
  Yoe := (Doe - Doe Div 1460 + Doe Div 36524 - Doe Div 146096) Div 365;
  Y := Yoe + Era * 400;
  Doy := Doe - (365 * Yoe + Yoe Div 4 - Yoe Div 100);
  Mp := (5 * Doy + 2) Div 153;
  D := Doy - (153 * Mp + 2) Div 5 + 1;
  If Mp < 10 Then M := Mp + 3 Else M := Mp - 9;
  If M <= 2 Then Inc(Y);
End;

Function NowLocal : LongInt;
Var T : Array[0..15] Of Byte; Y : LongInt;
Begin
  FillChar(T, SizeOf(T), 0);
  Dummy := DosGetDateTime(LongInt(@T));
  Y := T[6] + T[7] * 256;
  If (Y < 2000) Or (T[5] < 1) Or (T[5] > 12) Then Y := 2026;
  NowLocal := DaysFromCivil(Y, T[5], T[4]) * 86400 + T[0] * 3600 + T[1] * 60 + T[2];
End;

Function DayOf(T : LongInt) : LongInt;
Begin
  If T >= 0 Then DayOf := T Div 86400 Else DayOf := -((-T + 86399) Div 86400);
End;

Function HM(T : LongInt) : String;
Var S : LongInt;
Begin
  S := T - DayOf(T) * 86400;
  HM := I2(S Div 3600) + ':' + I2((S Div 60) Mod 60);
End;

Function DateStr(T : LongInt) : String;
Var Y, M, D, Dw : LongInt;
Begin
  CivilFromDays(DayOf(T), Y, M, D);
  Dw := (DayOf(T) + 6) Mod 7;        { 2000-01-01 : samedi }
  If Dw < 0 Then Dw := Dw + 7;
  DateStr := JourNom[Dw] + ' ' + I2(D) + '/' + I2(M);
End;

Function DateLong(T : LongInt) : String;
Var Y, M, D : LongInt;
Begin
  CivilFromDays(DayOf(T), Y, M, D);
  DateLong := DateStr(T) + '/' + IStr(Y) + ' ' + HM(T);
End;

{ heure GPS (secondes depuis le 6 janvier 1980, UTC + secondes intercalaires)
  -> heure locale en secondes depuis 2000 }
Function GpsToLocal(G : LongInt) : LongInt;
Begin
  GpsToLocal := G - 630720000 - GpsLeap + TzOfs;
End;

{ Latin-1 -> page 850 (lettres accentuees du francais) }
Function Lat1(C : LongInt) : Char;
Begin
  Case C Of
    $E0 : Lat1 := #133; $E2 : Lat1 := #131; $E7 : Lat1 := #135; $E8 : Lat1 := #138;
    $E9 : Lat1 := #130; $EA : Lat1 := #136; $EB : Lat1 := #137; $EE : Lat1 := #140;
    $EF : Lat1 := #139; $F4 : Lat1 := #147; $F9 : Lat1 := #151; $FB : Lat1 := #150;
    $FC : Lat1 := #129; $C9 : Lat1 := #144; $C7 : Lat1 := #128; $E4 : Lat1 := #132;
    $F6 : Lat1 := #148; $F1 : Lat1 := #164; $E1 : Lat1 := #160; $ED : Lat1 := #161;
    $F3 : Lat1 := #162; $FA : Lat1 := #163;
  Else
    If (C >= 32) And (C < 127) Then Lat1 := Chr(C) Else Lat1 := '?';
  End;
End;

{ ---- appel d'une fonction par son adresse (DLL chargee a la demande) ---- }
Function CC7(F, P1, P2, P3, P4, P5, P6, P7 : LongInt) : LongInt;
Var R : LongInt;
Begin
  R := -1;
  If F <> 0 Then
    asm
      push ebx
      push esi
      push edi
      mov ebx,esp
      mov eax,P7
      push eax
      mov eax,P6
      push eax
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
  CC7 := R;
End;

Function CC(F, P1, P2, P3 : LongInt) : LongInt;
Begin
  CC := CC7(F, P1, P2, P3, 0, 0, 0, 0);
End;

Function DosOpen(PName, PHf, PAct, Cb, Attr, Fl, Mode, PEa : LongInt) : LongInt; External 'DOSCALLS';
Function DosRead(H, B, Cb, PA : LongInt) : LongInt; External 'DOSCALLS';
Function DosWrite(H, B, Cb, PA : LongInt) : LongInt; External 'DOSCALLS';
Function DosClose(H : LongInt) : LongInt; External 'DOSCALLS';
Function DosSetFilePtr(H, Ib, Method, PActual : LongInt) : LongInt; External 'DOSCALLS';

{ ==================================================================== }
{ Fichiers                                                              }
{ ==================================================================== }

Function FOpenR(S : String) : LongInt;
Var H, A : LongInt;
Begin
  H := 0; A := 0;
  If DosOpen(Z(S), LongInt(@H), LongInt(@A), 0, 0, 1, $40, 0) <> 0 Then H := 0;
  FOpenR := H;
End;

Function FCreate(S : String) : LongInt;
Var H, A : LongInt;
Begin
  H := 0; A := 0;
  If DosOpen(Z(S), LongInt(@H), LongInt(@A), 0, 0, $12, $41, 0) <> 0 Then H := 0;
  FCreate := H;
End;

Function FRead(H, P, N : LongInt) : LongInt;
Var A : LongInt;
Begin
  A := 0;
  If DosRead(H, P, N, LongInt(@A)) <> 0 Then A := -1;
  FRead := A;
End;

Function FWrite(H, P, N : LongInt) : LongInt;
Var A : LongInt;
Begin
  A := 0;
  If N <= 0 Then
  Begin
    FWrite := 0;
    Exit;
  End;
  If DosWrite(H, P, N, LongInt(@A)) <> 0 Then A := -1;
  FWrite := A;
End;

Function FSize(H : LongInt) : LongInt;
Var A, B : LongInt;
Begin
  A := 0; B := 0;
  If DosSetFilePtr(H, 0, 2, LongInt(@A)) <> 0 Then A := 0;
  Dummy := DosSetFilePtr(H, 0, 0, LongInt(@B));
  FSize := A;
End;

Procedure FSeek(H, Pos : LongInt);
Var A : LongInt;
Begin
  A := 0;
  Dummy := DosSetFilePtr(H, Pos, 0, LongInt(@A));
End;

{ ecriture de lignes de texte (fichiers .DAT) }
Var
  TwH, TwN : LongInt;
  TwBuf : Array[0..8191] Of Byte;

Procedure TwFlush;
Begin
  If (TwH <> 0) And (TwN > 0) Then Dummy := FWrite(TwH, LongInt(@TwBuf), TwN);
  TwN := 0;
End;

Procedure TwLine(S : String);
Var K : LongInt;
Begin
  If TwN + Length(S) + 2 > SizeOf(TwBuf) Then TwFlush;
  For K := 1 To Length(S) Do
  Begin
    TwBuf[TwN] := Ord(S[K]);
    Inc(TwN);
  End;
  TwBuf[TwN] := 13; TwBuf[TwN + 1] := 10;
  Inc(TwN, 2);
End;

{ lecture de lignes de texte }
Var
  TrP : PBytes;
  TrN, TrPos : LongInt;

Function TrOpen(S : String; Max : LongInt) : Boolean;
Var H, N : LongInt;
Begin
  TrOpen := False;
  TrN := 0; TrPos := 0;
  H := FOpenR(S);
  If H = 0 Then Exit;
  N := FSize(H);
  If (N <= 0) Or (N > Max) Then
  Begin
    Dummy := DosClose(H);
    Exit;
  End;
  If TrP = Nil Then
    If DosAllocMem(LongInt(@TrP), 1048576, $13) <> 0 Then
    Begin
      TrP := Nil;
      Dummy := DosClose(H);
      Exit;
    End;
  If N > 1048576 Then N := 1048576;
  TrN := FRead(H, LongInt(TrP), N);
  Dummy := DosClose(H);
  If TrN < 0 Then TrN := 0;
  TrOpen := TrN > 0;
End;

Function TrLine(Var S : String) : Boolean;
Begin
  S := '';
  TrLine := TrPos < TrN;
  While (TrPos < TrN) And (TrP^[TrPos] <> 10) Do
  Begin
    If (TrP^[TrPos] <> 13) And (Length(S) < 255) Then S := S + Chr(TrP^[TrPos]);
    Inc(TrPos);
  End;
  If TrPos < TrN Then Inc(TrPos);
End;

{ champ N (0, 1...) d'une ligne separee par des '|' }
Function Fld(Const S : String; N : LongInt) : String;
Var K, I : LongInt; R : String;
Begin
  R := ''; I := 0;
  For K := 1 To Length(S) Do
    If S[K] = '|' Then Inc(I)
    Else If I = N Then R := R + S[K];
  Fld := R;
End;

Function FldI(Const S : String; N : LongInt) : LongInt;
Var V, E : LongInt;
Begin
  Val(Fld(S, N), V, E);
  If E <> 0 Then V := 0;
  FldI := V;
End;

{ ==================================================================== }
{ Journal du pilote (vue Syntoniseur)                                   }
{ ==================================================================== }

Const
  MaxLog = 64;
Var
  LogTx : Array[0..MaxLog - 1] Of String[78];
  LogN : LongInt;

Procedure Log(S : String);
Begin
  LogTx[LogN Mod MaxLog] := Cut(HM(NowLocal) + ' ' + S, 78);
  Inc(LogN);
  If TestMode Or UsbTestMode Then Out('  ' + S);
End;

{ ==================================================================== }
{ Pile USB : GAMEPAD.DLL, chargee a la demande                          }
{ ==================================================================== }

Const
  KN_TVTUNER = 12;
  PidA681B = $692F; PidPT682C = $E691; Pid692A = $692A;

Var
  GpMod : LongInt;
  FGpOpen, FGpClose, FDevCount, FDevInfo, FUCtl, FStrOpen, FStrRead, FStrWrite, FStrInfo,
  FStrClose, FUPoll : LongInt;
  UsbState : LongInt;             { 0 pas essaye, 1 pas de GAMEPAD.DLL, 2 trop ancienne, 3 prete }
  UsbOpened : Boolean;
  DevInfo : Array[0..79] Of LongInt;
  TnHdl, TnVid, TnPid, TnSpeed, TnHost, TnPort, TnAddr : LongInt;
  TnProd, TnManu : String[64];
  SCmdOut, SCmdIn, STs : LongInt;
  EpOutMps, EpInMps, EpTsMps : LongInt;
  RespBuf : PBytes;               { 32 Ko : reponses du pont }
  TsRdBuf : PBytes;               { 532 Ko : lecture du flux TS }
  UsbErr : LongInt;
  NUsbDev : LongInt;

Function GetFn(S : String) : LongInt;
Var F : LongInt;
Begin
  F := 0;
  If DosQueryProcAddr(GpMod, 0, Z(S), LongInt(@F)) <> 0 Then F := 0;
  GetFn := F;
End;

Function UErr(R : LongInt) : String;
Begin
  Case R Of
    -1 : UErr := 'd'#130'lai d'#130'pass'#130;
    -2 : UErr := 'point arr'#136't'#130' (STALL)';
    -3 : UErr := 'erreur de transaction';
    -4 : UErr := 'pas de r'#130'ponse';
    -5 : UErr := 'contr'#147'leur sans flux (UHCI/OHCI)';
    -6 : UErr := 'cl'#130' d'#130'branch'#130'e';
    -7 : UErr := 'm'#130'moire insuffisante';
    -8 : UErr := 'argument refus'#130;
    -9 : UErr := 'pile USB occup'#130'e';
  Else
    UErr := 'erreur ' + IStr(R);
  End;
End;

Function UsbLoad : Boolean;
Var Fail : Array[0..63] Of Byte;
Begin
  UsbLoad := UsbState = 3;
  If UsbState <> 0 Then Exit;
  UsbState := 1;
  If Not FileExists('C:\GAMEPAD.DLL') Then Exit;
  GpMod := 0;
  If DosLoadModule(LongInt(@Fail), 64, Z('GAMEPAD'), LongInt(@GpMod)) <> 0 Then Exit;
  FGpOpen := GetFn('GPOPEN'); FGpClose := GetFn('GPCLOSE');
  FDevCount := GetFn('USBDEVCOUNT'); FDevInfo := GetFn('USBDEVINFO');
  FUCtl := GetFn('USBCTL'); FStrOpen := GetFn('USBSTROPEN'); FStrRead := GetFn('USBSTRREAD');
  FStrWrite := GetFn('USBSTRWRITE'); FStrInfo := GetFn('USBSTRINFO'); FStrClose := GetFn('USBSTRCLOSE');
  FUPoll := GetFn('USBPOLL');
  If (FGpOpen = 0) Or (FDevCount = 0) Or (FDevInfo = 0) Or (FUCtl = 0) Or (FStrOpen = 0) Or
     (FStrRead = 0) Or (FStrClose = 0) Then Exit;
  UsbState := 2;
  If FStrWrite = 0 Then Exit;    { GAMEPAD.DLL sans flux en sortie }
  UsbState := 3;
  If RespBuf = Nil Then
    If DosAllocMem(LongInt(@RespBuf), 32768, $13) <> 0 Then RespBuf := Nil;
  If TsRdBuf = Nil Then
    If DosAllocMem(LongInt(@TsRdBuf), 544768, $13) <> 0 Then TsRdBuf := Nil;
  UsbLoad := (RespBuf <> Nil) And (TsRdBuf <> Nil);
End;

Function UsbOpen : Boolean;
Var R : LongInt;
Begin
  UsbOpen := False;
  If Not UsbLoad Then Exit;
  If Not UsbOpened Then
  Begin
    R := CC(FGpOpen, 0, 0, 0);
    If R < 0 Then
    Begin
      Log('GpOpen : ' + UErr(R));
      Exit;
    End;
    UsbOpened := True;
  End;
  UsbOpen := True;
End;

Function GetZS(A, Max : LongInt) : String;
Var S : String; K : LongInt;
Begin
  S := '';
  K := 0;
  While (K < Max) And (PBytes(A)^[K] <> 0) Do
  Begin
    If Length(S) < 255 Then S := S + Chr(PBytes(A)^[K]);
    Inc(K);
  End;
  GetZS := S;
End;

{ cherche la clef : rend True si un syntoniseur Mygica/Geniatech est branche }
Function TunerDetect : Boolean;
Var N, K : LongInt;
Begin
  TunerDetect := False;
  TnHdl := 0;
  If Not UsbOpen Then Exit;
  If FUPoll <> 0 Then Dummy := CC(FUPoll, 0, 0, 0);
  N := CC(FDevCount, 0, 0, 0);
  If N > 64 Then N := 64;
  If N < 0 Then N := 0;
  NUsbDev := 0;
  For K := 0 To N - 1 Do
  Begin
    FillChar(DevInfo, SizeOf(DevInfo), 0);
    If CC(FDevInfo, K, LongInt(@DevInfo), 0) <> 0 Then Inc(NUsbDev);
    If DevInfo[0] <> 0 Then
      If (DevInfo[5] = $1F4D) And ((DevInfo[6] = PidA681B) Or (DevInfo[6] = PidPT682C) Or (DevInfo[6] = Pid692A)) Then
      Begin
        TnHdl := DevInfo[0]; TnHost := DevInfo[14]; TnPort := DevInfo[2]; TnAddr := DevInfo[3];
        TnSpeed := DevInfo[4]; TnVid := DevInfo[5]; TnPid := DevInfo[6];
        TnProd := GetZS(LongInt(@DevInfo) + 128, 63);
        TnManu := GetZS(LongInt(@DevInfo) + 64, 63);
        TunerDetect := True;
        Exit;
      End;
  End;
End;

Function TunerModel : String;
Begin
  Case TnPid Of
    PidA681B : TunerModel := 'Mygica A681B';
    PidPT682C : TunerModel := 'Mygica PT682C';
    Pid692A : TunerModel := 'Geniatech 1F4D:692A (MxL691)';
  Else
    TunerModel := 'Geniatech ' + HexN(TnPid, 4);
  End;
End;

Function HostName(T : LongInt) : String;
Begin
  Case T Of
    1 : HostName := 'UHCI';
    2 : HostName := 'OHCI';
    3 : HostName := 'EHCI';
    4 : HostName := 'xHCI';
  Else
    HostName := '?';
  End;
End;

Function SpeedName(S : LongInt) : String;
Begin
  Case S Of
    0 : SpeedName := 'pleine vitesse (12 Mbit/s)';
    1 : SpeedName := 'basse vitesse';
    2 : SpeedName := 'haute vitesse (480 Mbit/s)';
    3 : SpeedName := 'SuperSpeed';
  Else
    SpeedName := '?';
  End;
End;

{ ---- descripteur de configuration : les trois points du pont DVBSky ---- }
Function FindEndpoints(Hdl : LongInt) : Boolean;
Var Cfg : Array[0..1023] Of Byte; N, P, L, Ep : LongInt;
Begin
  FindEndpoints := False;
  EpOutMps := 0; EpInMps := 0; EpTsMps := 0;
  FillChar(Cfg, SizeOf(Cfg), 0);
  N := CC7(FUCtl, Hdl, $80, 6, $0200, 0, 9, LongInt(@Cfg));
  If N < 4 Then
  Begin
    Log('Descripteur de configuration : ' + UErr(N));
    Exit;
  End;
  L := Cfg[2] + Cfg[3] * 256;
  If L > 1024 Then L := 1024;
  N := CC7(FUCtl, Hdl, $80, 6, $0200, 0, L, LongInt(@Cfg));
  If N < 9 Then Exit;
  P := 0;
  While P + 2 <= N Do
  Begin
    L := Cfg[P];
    If L < 2 Then Break;
    If (Cfg[P + 1] = 5) And (L >= 7) And ((Cfg[P + 3] And 3) = 2) Then
    Begin
      Ep := Cfg[P + 2];
      Case Ep Of
        $01 : EpOutMps := Cfg[P + 4] + Cfg[P + 5] * 256;
        $81 : EpInMps := Cfg[P + 4] + Cfg[P + 5] * 256;
        $82 : EpTsMps := Cfg[P + 4] + Cfg[P + 5] * 256;
      End;
    End;
    P := P + L;
  End;
  Log('Points en bloc : 01h (' + IStr(EpOutMps) + '), 81h (' + IStr(EpInMps) + '), 82h (' + IStr(EpTsMps) + ')');
  FindEndpoints := (EpOutMps > 0) And (EpInMps > 0) And (EpTsMps > 0);
End;

Procedure CloseStreams;
Begin
  If STs > 0 Then Dummy := CC(FStrClose, STs, 0, 0);
  If SCmdIn > 0 Then Dummy := CC(FStrClose, SCmdIn, 0, 0);
  If SCmdOut > 0 Then Dummy := CC(FStrClose, SCmdOut, 0, 0);
  STs := 0; SCmdIn := 0; SCmdOut := 0;
End;

Function OpenStreams : Boolean;
Begin
  OpenStreams := False;
  CloseStreams;
  SCmdOut := CC7(FStrOpen, TnHdl, $01, 2, EpOutMps, 0, 16384, 0);
  SCmdIn := CC7(FStrOpen, TnHdl, $81, 2, EpInMps, 0, 16384, 0);
  If (SCmdOut <= 0) Or (SCmdIn <= 0) Then
  Begin
    If SCmdOut <= 0 Then Log('Flux 01h : ' + UErr(SCmdOut)) Else Log('Flux 81h : ' + UErr(SCmdIn));
    If SCmdOut < 0 Then SCmdOut := 0;
    If SCmdIn < 0 Then SCmdIn := 0;
    CloseStreams;
    Exit;
  End;
  OpenStreams := True;
End;

Function OpenTsStream : Boolean;
Begin
  If STs <= 0 Then
  Begin
    STs := CC7(FStrOpen, TnHdl, $82, 2, EpTsMps, 0, 16384, 0);
    If STs <= 0 Then
    Begin
      Log('Flux TS 82h : ' + UErr(STs));
      STs := 0;
    End;
  End;
  OpenTsStream := STs > 0;
End;

{ ==================================================================== }
{ Pont DVBSky (dvbsky.c) : commande sur 01h, reponse sur 81h            }
{ ==================================================================== }

Var
  DvOk : Boolean;
  DvCmds, DvFails : LongInt;

{ ecrit WLen octets, puis attend une reponse (RLen > 0) ; rend True si fait }
Function DvRw(PW, WLen, PR, RLen : LongInt) : Boolean;
Var R, T0, N, P, H, L, Got, Spin : LongInt;
Begin
  DvRw := False;
  Inc(DvCmds);
  If SCmdOut <= 0 Then Exit;
  R := CC(FStrWrite, SCmdOut, PW, WLen);
  If R <> WLen Then
  Begin
    UsbErr := R;
    Inc(DvFails);
    Exit;
  End;
  If RLen <= 0 Then
  Begin
    DvRw := True;
    Exit;
  End;
  T0 := MsNow; Spin := 0;
  Repeat
    N := CC(FStrRead, SCmdIn, LongInt(RespBuf), 32768);
    If N < 0 Then
    Begin
      UsbErr := N;
      Inc(DvFails);
      Exit;
    End;
    P := 0; Got := -1;
    While P + 4 <= N Do
    Begin
      H := PLong(LongInt(RespBuf) + P)^;
      L := H And $FFFF;
      P := P + 4;
      If (((H Shr 16) And $FF) = 0) And (L > 0) And (Got < 0) Then
      Begin
        Got := L;
        If L > RLen Then L := RLen;
        Move(RespBuf^[P], PBytes(PR)^[0], L);
      End;
      P := P + ((H And $FFFF) + 3) And Not 3;
    End;
    If Got > 0 Then
    Begin
      DvRw := Got >= RLen;
      If Got < RLen Then Inc(DvFails);
      Exit;
    End;
    Inc(Spin);
    If Spin > 50 Then Dummy := DosSleep(1);
  Until MsNow - T0 > 500;
  UsbErr := -1;
  Inc(DvFails);
End;

Function DvGpio(Port, V : LongInt) : Boolean;
Var B : Array[0..3] Of Byte; R : Array[0..63] Of Byte;
Begin
  B[0] := $0E; B[1] := Port; B[2] := V;
  DvGpio := DvRw(LongInt(@B), 3, LongInt(@R), 1);
End;

Function DvI2cW(Adr, P, N : LongInt) : Boolean;
Var B : Array[0..71] Of Byte; R : Array[0..63] Of Byte;
Begin
  DvI2cW := False;
  If (N < 1) Or (N > 60) Then Exit;
  B[0] := $08; B[1] := Adr; B[2] := N;
  Move(PBytes(P)^[0], B[3], N);
  DvI2cW := DvRw(LongInt(@B), N + 3, LongInt(@R), 1);
End;

Function DvI2cR(Adr, P, N : LongInt) : Boolean;
Var B : Array[0..7] Of Byte; R : Array[0..71] Of Byte;
Begin
  DvI2cR := False;
  If (N < 1) Or (N > 60) Then Exit;
  B[0] := $09; B[1] := 0; B[2] := N; B[3] := Adr;
  If Not DvRw(LongInt(@B), 4, LongInt(@R), N + 1) Then Exit;
  Move(R[1], PBytes(P)^[0], N);
  DvI2cR := True;
End;

{ depart / arret du flux TS du pont }
Function DvStream(On : Boolean) : Boolean;
Var B : Array[0..3] Of Byte;
Begin
  B[0] := $37; B[1] := 0; B[2] := 0;
  DvStream := DvRw(LongInt(@B), 3, 0, 0);
  If On Then
  Begin
    Dummy := DosSleep(20);
    B[0] := $36; B[1] := 3; B[2] := 0;
    DvStream := DvRw(LongInt(@B), 3, 0, 0);
  End;
End;

{ ==================================================================== }
{ MxL692 (mxl692.c) : syntoniseur et demodulateur ATSC / QAM            }
{ ==================================================================== }

Const
  MxAddr = $60;
  OpDemodType = 0; OpMpegOut = 1; OpPower = 2; OpVersion = 7; OpStatus = 8; OpTune = 10;
  OpAgc = 12; OpAtscInit = 13; OpAtscStatus = 15; OpAtscErr = 16; OpQamParams = 19;
  OpQamRestart = 20; OpQamStatus = 21; OpQamErr = 22;

Var
  MxSeq : LongInt;
  MxOk : Boolean;
  MxRx : Array[0..63] Of Byte;
  MxChip, MxFw : String[24];
  MxQam : Boolean;                 { la puce fait le QAM (MxL692, MxL248) }
  FwBuf : PBytes;
  FwLen : LongInt;
  FwState : LongInt;               { 0 non cherche, 1 absent, 2 invalide, 3 trouve, 4 charge }
  FwName : String[64];
  FwWhy : String[80];

Procedure PutLE(Var B : Array Of Byte; O, V : LongInt);
Begin
  B[O] := V And 255; B[O + 1] := (V Shr 8) And 255; B[O + 2] := (V Shr 16) And 255; B[O + 3] := (V Shr 24) And 255;
End;

Procedure PutBE(Var B : Array Of Byte; O, V : LongInt);
Begin
  B[O] := (V Shr 24) And 255; B[O + 1] := (V Shr 16) And 255; B[O + 2] := (V Shr 8) And 255; B[O + 3] := V And 255;
End;

Function GetBE(Var B : Array Of Byte; O : LongInt) : LongInt;
Begin
  GetBE := (B[O] Shl 24) Or (B[O + 1] Shl 16) Or (B[O + 2] Shl 8) Or B[O + 3];
End;

{ inverse les octets de chaque mot de 32 bits (convert_endian) }
Procedure SwapW(P, N : LongInt);
Var Q : PBytes; I, A : LongInt;
Begin
  Q := Pointer(P);
  I := 0;
  While I + 4 <= N Do
  Begin
    A := Q^[I]; Q^[I] := Q^[I + 3]; Q^[I + 3] := A;
    A := Q^[I + 1]; Q^[I + 1] := Q^[I + 2]; Q^[I + 2] := A;
    I := I + 4;
  End;
  Case N And 3 Of
    2 : Begin A := Q^[I]; Q^[I] := Q^[I + 1]; Q^[I + 1] := A; End;
    3 : Begin A := Q^[I]; Q^[I] := Q^[I + 2]; Q^[I + 2] := A; End;
  End;
End;

Procedure MxMemW(Adr, V : LongInt);
Var B : Array[0..15] Of Byte;
Begin
  B[0] := $FC; B[1] := 8;
  PutLE(B, 2, Adr); PutLE(B, 6, V);
  If Not DvI2cW(MxAddr, LongInt(@B), 10) Then MxOk := False;
End;

Function MxMemR(Adr : LongInt) : LongInt;
Var B : Array[0..15] Of Byte; R : Array[0..7] Of Byte;
Begin
  MxMemR := 0;
  B[0] := $FB; B[1] := 4;
  PutLE(B, 2, Adr);
  If Not DvI2cW(MxAddr, LongInt(@B), 6) Then
  Begin
    MxOk := False;
    Exit;
  End;
  If Not DvI2cR(MxAddr, LongInt(@R), 4) Then
  Begin
    MxOk := False;
    Exit;
  End;
  MxMemR := R[0] Or (R[1] Shl 8) Or (R[2] Shl 16) Or (R[3] Shl 24);
End;

Function MxCheck(Var B : Array Of Byte; N : LongInt) : LongInt;
Var S, W, K, I : LongInt;
Begin
  S := 0;
  For W := 0 To (N + 3) Div 4 - 1 Do
  Begin
    K := 0;
    For I := 0 To 3 Do
      If W * 4 + I < N Then K := (K Shl 8) Or B[W * 4 + I] Else K := K Shl 8;
    S := S + K;
  End;
  MxCheck := S Xor LongInt($DEADBEEF);
End;

{ message a la micro-programmation et sa reponse (RxN octets dans MxRx) }
Function MxCmd(Op : LongInt; Var Tx : Array Of Byte; TxN, RxN : LongInt) : Boolean;
Var M : Array[0..63] Of Byte; W : Array[0..71] Of Byte; Sq, Tot, K, Tries, Ck, Got : LongInt; Empty : Boolean;
Begin
  MxCmd := False;
  If TxN + 8 > 56 Then Exit;
  FillChar(M, SizeOf(M), 0);
  Sq := MxSeq;
  If MxSeq >= 255 Then MxSeq := 1 Else Inc(MxSeq);
  M[0] := Op; M[1] := Sq; M[2] := TxN;
  For K := 0 To TxN - 1 Do M[8 + K] := Tx[K];
  PutBE(M, 4, MxCheck(M, 8 + TxN));
  Tot := (8 + TxN + 3) And Not 3;
  W[0] := $FE; W[1] := Tot;
  Move(M, W[2], Tot);
  SwapW(LongInt(@W) + 2, Tot);
  If Not DvI2cW(MxAddr, LongInt(@W), Tot + 2) Then Exit;
  Tot := (RxN + 8 + 3) And Not 3;
  Tries := 40;
  Repeat
    W[0] := $FD; W[1] := 0;
    If Not DvI2cW(MxAddr, LongInt(@W), 2) Then Exit;
    K := 0;
    While K < Tot Do
    Begin
      If Not DvI2cR(MxAddr, LongInt(@MxRx) + K, 4) Then Exit;
      K := K + 4;
    End;
    SwapW(LongInt(@MxRx), Tot);
    Dec(Tries);
    Empty := (MxRx[1] = 0) And (MxRx[4] = 0) And (MxRx[5] = 0) And (MxRx[6] = 0) And (MxRx[7] = 0);
    If Empty Then Dummy := DosSleep(2);
  Until (Not Empty) Or (Tries <= 0);
  If Empty Then
  Begin
    Log('MxL692 : pas de r'#130'ponse (code ' + IStr(Op) + ')');
    Exit;
  End;
  If MxRx[3] <> 0 Then
  Begin
    Log('MxL692 : code ' + IStr(Op) + ' refus'#130' (' + IStr(MxRx[3]) + ')');
    Exit;
  End;
  If (MxRx[0] <> Op) Or (MxRx[1] <> Sq) Or (MxRx[2] <> RxN) Then
  Begin
    Log('MxL692 : mauvaise r'#130'ponse au code ' + IStr(Op));
    Exit;
  End;
  Got := GetBE(MxRx, 4);
  MxRx[4] := 0; MxRx[5] := 0; MxRx[6] := 0; MxRx[7] := 0;
  Ck := MxCheck(MxRx, 8 + RxN);
  If Ck <> Got Then
  Begin
    Log('MxL692 : somme de contr'#147'le fausse (code ' + IStr(Op) + ')');
    Exit;
  End;
  { les donnees de la reponse commencent a MxRx[8] }
  MxCmd := True;
End;

Function MxCmd0(Op, RxN : LongInt) : Boolean;
Var T : Array[0..0] Of Byte;
Begin
  T[0] := 0;
  MxCmd0 := MxCmd(Op, T, 0, RxN);
End;

Function MxCmd1(Op, V, RxN : LongInt) : Boolean;
Var T : Array[0..0] Of Byte;
Begin
  T[0] := V;
  MxCmd1 := MxCmd(Op, T, 1, RxN);
End;

{ ---- micrologiciel ---- }

Function FwCheck(P : PBytes; N : LongInt) : String;
Var K, S, D : LongInt;
Begin
  FwCheck := 'taille';
  If (N < 16) Or (N > 76000) Then Exit;
  FwCheck := 'en-t'#136'te';
  If (P^[0] <> $4D) Or (P^[1] <> $31) Or (P^[2] <> $10) Or (P^[3] <> $02) Or (P^[4] <> $40) Or
     (P^[5] <> 0) Or (P^[6] <> 0) Or (P^[7] <> $80) Then Exit;
  D := (P^[8] Shl 16) Or (P^[9] Shl 8) Or P^[10];
  FwCheck := 'longueur';
  If D <> N - 16 Then Exit;
  S := 0;
  For K := 16 To N - 1 Do S := S + P^[K];
  FwCheck := 'somme';
  If (S And 255) <> P^[11] Then Exit;
  FwCheck := '';
End;

{ lit un fichier entier (2 Mo au plus) dans un bloc alloue }
Function ReadAll(S : String; Var P : PBytes; Var N : LongInt) : Boolean;
Var H : LongInt;
Begin
  ReadAll := False;
  P := Nil; N := 0;
  H := FOpenR(S);
  If H = 0 Then Exit;
  N := FSize(H);
  If (N <= 0) Or (N > 2097152) Then
  Begin
    Dummy := DosClose(H);
    Exit;
  End;
  If DosAllocMem(LongInt(@P), N + 16, $13) <> 0 Then
  Begin
    P := Nil;
    Dummy := DosClose(H);
    Exit;
  End;
  N := FRead(H, LongInt(P), N);
  Dummy := DosClose(H);
  ReadAll := N > 0;
End;

Procedure FwFind;
Var P : PBytes; N, K, D, L : LongInt; Why : String;
  Procedure Take(Q : PBytes; Len : LongInt; Nm : String);
  Begin
    If DosAllocMem(LongInt(@FwBuf), Len + 16, $13) <> 0 Then Exit;
    Move(Q^[0], FwBuf^[0], Len);
    FwLen := Len; FwState := 3; FwName := Nm;
  End;
Begin
  If FwState >= 3 Then Exit;
  FwState := 1; FwWhy := '';
  If ReadAll('C:\TV\MXL692.FW', P, N) Then
  Begin
    Why := FwCheck(P, N);
    If Why = '' Then Take(P, N, 'C:\TV\MXL692.FW')
    Else
    Begin
      FwState := 2; FwWhy := 'C:\TV\MXL692.FW : ' + Why + ' incorrect(e)';
    End;
    Dummy := DosFreeMem(LongInt(P));
    If FwState = 3 Then Exit;
  End;
  If ReadAll('C:\TV\DVB-DEMOD-MXL692.FW', P, N) Then
  Begin
    Why := FwCheck(P, N);
    If Why = '' Then Take(P, N, 'C:\TV\DVB-DEMOD-MXL692.FW')
    Else
    Begin
      FwState := 2; FwWhy := 'DVB-DEMOD-MXL692.FW : ' + Why + ' incorrect(e)';
    End;
    Dummy := DosFreeMem(LongInt(P));
    If FwState = 3 Then Exit;
  End;
  { pilote Windows de Geniatech : l'image y est cherchee par son en-tete }
  If ReadAll('C:\TV\CYDTV.SYS', P, N) Then
  Begin
    K := 0;
    While (K + 16 < N) And (FwState <> 3) Do
    Begin
      If (P^[K] = $4D) And (P^[K + 1] = $31) And (P^[K + 2] = $10) And (P^[K + 3] = $02) And (P^[K + 4] = $40) Then
      Begin
        D := (P^[K + 8] Shl 16) Or (P^[K + 9] Shl 8) Or P^[K + 10];
        L := D + 16;
        If (L > 16) And (K + L <= N) Then
          If FwCheck(PBytes(LongInt(P) + K), L) = '' Then Take(PBytes(LongInt(P) + K), L, 'C:\TV\CYDTV.SYS (+' + HexN(K, 6) + 'h)');
      End;
      Inc(K);
    End;
    If FwState <> 3 Then
    Begin
      FwState := 2; FwWhy := 'CYDTV.SYS : aucune image MxL692 valide';
    End;
    Dummy := DosFreeMem(LongInt(P));
  End;
End;

{ un segment (DRAM ou IRAM) : rend la position suivante ou -1 }
Function FwSegment(Ix : LongInt) : LongInt;
Var Tot, Adr, Prev, Ch, K : LongInt; B : Array[0..63] Of Byte;
Begin
  FwSegment := -1;
  If (Ix + 8 > FwLen) Or (FwBuf^[Ix] <> $53) Then Exit;
  Tot := (FwBuf^[Ix + 1] Shl 16) Or (FwBuf^[Ix + 2] Shl 8) Or FwBuf^[Ix + 3];
  Tot := (Tot + 3) And Not 3;
  Adr := (FwBuf^[Ix + 4] Shl 24) Or (FwBuf^[Ix + 5] Shl 16) Or (FwBuf^[Ix + 6] Shl 8) Or FwBuf^[Ix + 7];
  Ix := Ix + 8;
  Prev := 0;
  While Tot > 0 Do
  Begin
    Ch := Tot;
    If Ch > 52 Then Ch := 52;
    B[0] := $FC; B[1] := Ch + 4;
    PutLE(B, 2, Adr + Prev);
    For K := 0 To Ch - 1 Do
      If Ix + K < FwLen Then B[6 + K] := FwBuf^[Ix + K] Else B[6 + K] := 0;
    SwapW(LongInt(@B) + 6, Ch);
    If Not DvI2cW(MxAddr, LongInt(@B), Ch + 6) Then Exit;
    Prev := Prev + Ch; Tot := Tot - Ch; Ix := Ix + Ch;
  End;
  FwSegment := Ix;
End;

{ initialisation complete (remise a zero, horloges, micrologiciel) }
Function MxInit : Boolean;
Var R, R1, Ix : LongInt;
Const Ids : Array[0..3] Of String[4] = ('?', '691', '248', '692');
Begin
  MxInit := False;
  MxOk := True;
  MxSeq := 1;
  If Not DvGpio($80, 0) Then
  Begin
    Log('Pont DVBSky : pas de r'#130'ponse (' + UErr(UsbErr) + ')');
    Exit;
  End;
  Dummy := DosSleep(100);
  Dummy := DvGpio($80, 1);
  Dummy := DosSleep(100);
  MxMemW(LongInt($80000100), 2);
  R := MxMemR($70000188);
  Dummy := DosSleep(50);
  If Not MxOk Then
  Begin
    Log('MxL692 : pas de r'#130'ponse sur le bus I2C');
    Exit;
  End;
  Log('MxL692 : SKU ' + HexN(R, 8));
  { regulateurs }
  R := MxMemR(LongInt($90000000));
  MxMemW(LongInt($90000000), (R And $00FFFFFF) Or $10000000);
  R := MxMemR(LongInt($90000018)) Or $800;
  MxMemW(LongInt($90000018), R);
  { quartz : capacite 26, sans sortie d'horloge ni partage }
  R := MxMemR(LongInt($90000000));
  R := (R And LongInt($FFFFFFE0)) Or 26;
  R := R And LongInt($FFFFFEFF);
  MxMemW(LongInt($90000000), R);
  R := R And LongInt($FFFFFDFF);
  MxMemW(LongInt($90000000), R);
  R := R And LongInt($FFFEFBFF);
  MxMemW(LongInt($90000000), R);
  R1 := MxMemR(LongInt($90000030));
  R1 := (R1 And LongInt($FFFFFFFD)) Or $30;
  MxMemW(LongInt($90000030), R1);
  R := MxMemR($70000010) Or 8;
  MxMemW($70000010, R);
  R := MxMemR($70000018) Or $10;
  MxMemW($70000018, R);
  R := MxMemR(LongInt($9001014C)) And LongInt($FFFFEFFF);
  MxMemW(LongInt($9001014C), R);
  R := R Or $1000;
  MxMemW(LongInt($9001014C), R);
  Dummy := DosSleep(50);
  If Not MxOk Then
  Begin
    Log('MxL692 : r'#130'glage des horloges impossible');
    Exit;
  End;
  { micrologiciel }
  FwFind;
  If FwState <> 3 Then
  Begin
    If FwState = 2 Then Log('Micrologiciel : ' + FwWhy) Else Log('Micrologiciel MxL692 introuvable (C:\TV\MXL692.FW)');
    Exit;
  End;
  Log('Chargement de ' + FwName + ' (' + IStr(FwLen) + ' octets)');
  Ix := FwSegment(16);
  If Ix > 0 Then Ix := FwSegment(Ix);
  If Ix < 0 Then
  Begin
    Log('Chargement du micrologiciel interrompu');
    Exit;
  End;
  MxMemW($70000018, 1);
  Dummy := DosSleep(50);
  If Not MxCmd0(OpStatus, 4) Then Exit;
  If Not MxCmd0(OpVersion, 11) Then Exit;
  R := MxRx[8];
  If R > 3 Then R := 0;
  MxChip := 'MxL' + Ids[R];
  MxQam := (R = 2) Or (R = 3);
  MxFw := IStr(MxRx[9]) + '.' + IStr(MxRx[10]) + '.' + IStr(MxRx[11]) + '.' + IStr(MxRx[12]) + ' RC' + IStr(MxRx[13]);
  Log('Puce ' + MxChip + ', micrologiciel ' + MxFw);
  FwState := 4;
  If Not MxCmd1(OpPower, 1, 0) Then Exit;
  Dummy := DosSleep(50);
  MxInit := True;
End;

{ reglage : FreqKhz, Qam = cable (annexe B) }
Function MxTune(FreqKhz : LongInt; Qam : Boolean) : Boolean;
Var T : Array[0..15] Of Byte;
Begin
  MxTune := False;
  If Qam Then T[0] := 0 Else T[0] := 2;
  If Not MxCmd(OpDemodType, T, 1, 0) Then Exit;
  Dummy := DosSleep(20);
  T[0] := 1; T[1] := 1; T[2] := 1; T[3] := 0; T[4] := 0; T[5] := 1; T[6] := 1; T[7] := 3;
  T[8] := 3; T[9] := 3; T[10] := 3; T[11] := 3;
  If Not MxCmd(OpMpegOut, T, 12, 0) Then Exit;
  If Qam Then
  Begin
    T[0] := 0; T[1] := 7; T[2] := 2; T[3] := 0; T[4] := 0;
    PutBE(T, 5, 5057000); PutBE(T, 9, 5361000);
    If Not MxCmd(OpQamParams, T, 13, 0) Then Exit;
  End;
  Dummy := DosSleep(20);
  PutBE(T, 0, FreqKhz * 1000);
  T[4] := 0; T[5] := 0;
  If Not MxCmd(OpTune, T, 6, 0) Then Exit;
  Dummy := DosSleep(20);
  If Qam Then MxTune := MxCmd0(OpQamRestart, 0) Else MxTune := MxCmd0(OpAtscInit, 0);
End;

{ etat du signal : SigLock, SigSnr10, SigQual }
Function MxStatus(Qam : Boolean) : Boolean;
Var Snr, Lo, Hi, Q : LongInt;
Begin
  MxStatus := False;
  If Qam Then
  Begin
    If Not MxCmd0(OpQamStatus, 16) Then Exit;
    SigLock := Ord((MxRx[8 + 5] <> 0) And (MxRx[8 + 6] <> 0));
    Snr := (MxRx[8 + 8] Shl 8) Or MxRx[8 + 9];
    Case MxRx[8 + 1] Of
      1 : Begin Lo := 210; Hi := 340; End;
    Else
      Begin Lo := 270; Hi := 400; End;
    End;
  End
  Else
  Begin
    If Not MxCmd0(OpAtscStatus, 11) Then Exit;
    SigLock := Ord(MxRx[8 + 9] <> 0);
    Snr := (MxRx[8] Shl 8) Or MxRx[9];
    If Snr >= 32768 Then Snr := Snr - 65536;
    Lo := 140; Hi := 300;
  End;
  SigSnr10 := Snr;
  If SigLock <> 0 Then
  Begin
    Q := (Snr - Lo) * 100 Div (Hi - Lo);
    If Q < 0 Then Q := 0;
    If Q > 100 Then Q := 100;
  End
  Else Q := 0;
  SigQual := Q;
  MxStatus := True;
End;

{ ==================================================================== }
{ Plans de frequences (Amerique du Nord)                                }
{ ==================================================================== }

Function RfMin(M : LongInt) : LongInt;
Begin
  RfMin := 2;
End;

Function RfMax(M : LongInt) : LongInt;
Begin
  Case M Of
    mdAnt : RfMax := 36;
    mdAir : RfMax := 69;
  Else
    RfMax := 134;
  End;
End;

{ frequence du centre du canal, en kHz }
Function RfFreq(M, Rf : LongInt) : LongInt;
Var F : LongInt;
Begin
  F := 0;
  Case Rf Of
    2..4 : F := 57 + (Rf - 2) * 6;
    5..6 : F := 79 + (Rf - 5) * 6;
    7..13 : F := 177 + (Rf - 7) * 6;
  Else
    If M = mdCab Then
      Case Rf Of
        14..22 : F := 123 + (Rf - 14) * 6;
        23..94 : F := 219 + (Rf - 23) * 6;
        95..99 : F := 93 + (Rf - 95) * 6;
        100..158 : F := 651 + (Rf - 100) * 6;
      End
    Else If (Rf >= 14) And (Rf <= 69) Then F := 473 + (Rf - 14) * 6;
  End;
  RfFreq := F * 1000;
End;

Function ModulName(Mo : LongInt) : String;
Begin
  Case Mo Of
    moVsb : ModulName := '8VSB';
    moQam : ModulName := 'QAM';
    moNtsc : ModulName := 'NTSC';
  Else
    ModulName := '?';
  End;
End;

{ ==================================================================== }
{ Demonstration : ce qu'il y a sur chaque canal RF                      }
{ ==================================================================== }

Const
  dkNone = 0; dkFile = 1; dkBars = 2; dkNtsc = 3;

Function DemoKind(M, Rf : LongInt) : LongInt;
Begin
  DemoKind := dkNone;
  Case M Of
    mdAnt : If Rf = 7 Then DemoKind := dkFile Else If Rf = 22 Then DemoKind := dkBars;
    mdAir : If (Rf = 3) Or (Rf = 9) Or (Rf = 12) Then DemoKind := dkNtsc;
    mdCab : If Rf = 78 Then DemoKind := dkFile Else If Rf = 3 Then DemoKind := dkNtsc;
  End;
End;

{ bruit de la mire analogique (0 a 100) }
Function DemoNoise(M, Rf : LongInt) : LongInt;
Begin
  If M = mdCab Then DemoNoise := 4
  Else
    Case Rf Of
      3 : DemoNoise := 12;
      9 : DemoNoise := 30;
    Else
      DemoNoise := 55;
    End;
End;

{ ==================================================================== }
{ Canaux                                                                }
{ ==================================================================== }

Var
  ChBusy : LongInt;
  CurOrigin : LongInt;

Function ChNum(Const C : TChan) : String;
Begin
  If C.Kind = kdAnalog Then ChNum := IStr(C.Rf)
  Else If C.Vct <> 0 Then ChNum := IStr(C.Major) + '.' + IStr(C.Minor)
  Else ChNum := IStr(C.Major) + '-' + IStr(C.Minor);
End;

Function ChKey(Const C : TChan) : LongInt;
Begin
  If C.Kind = kdAnalog Then ChKey := C.Rf * 1024
  Else ChKey := C.Major * 1024 + C.Minor;
End;

Function ChVisible(I : LongInt) : Boolean;
Begin
  ChVisible := (I >= 0) And (I < NChans) And (((Chans[I].Mode = CurMode) And (Chans[I].Origin = CurOrigin)) Or
               (Chans[I].Origin = orLocal));
End;

{ liste des canaux visibles, tries }
Var
  VisIx : Array[0..MaxCh - 1] Of LongInt;
  NVis : LongInt;

Procedure BuildVis;
Var I, J, K, T : LongInt;
Begin
  NVis := 0;
  For I := 0 To NChans - 1 Do
    If ChVisible(I) Then
    Begin
      VisIx[NVis] := I;
      Inc(NVis);
    End;
  For I := 1 To NVis - 1 Do
  Begin
    T := VisIx[I]; K := ChKey(Chans[T]);
    J := I - 1;
    While (J >= 0) And (ChKey(Chans[VisIx[J]]) > K) Do
    Begin
      VisIx[J + 1] := VisIx[J];
      Dec(J);
    End;
    VisIx[J + 1] := T;
  End;
End;

Function VisPos(Ix : LongInt) : LongInt;
Var K : LongInt;
Begin
  VisPos := -1;
  For K := 0 To NVis - 1 Do
    If VisIx[K] = Ix Then
    Begin
      VisPos := K;
      Exit;
    End;
End;

Function FindChan(Org, M, Rf, Prog : LongInt) : LongInt;
Var I : LongInt;
Begin
  FindChan := -1;
  For I := 0 To NChans - 1 Do
    If (Chans[I].Origin = Org) And (Chans[I].Mode = M) And (Chans[I].Rf = Rf) And (Chans[I].Prog = Prog) Then
    Begin
      FindChan := I;
      Exit;
    End;
End;

{ ajoute ou met a jour ; rend l'indice }
Function PutChan(Const C : TChan) : LongInt;
Var I : LongInt;
Begin
  I := FindChan(C.Origin, C.Mode, C.Rf, C.Prog);
  If I < 0 Then
  Begin
    If NChans >= MaxCh Then
    Begin
      PutChan := -1;
      Exit;
    End;
    I := NChans;
    Chans[I] := C;
    Inc(NChans);
  End
  Else Chans[I] := C;
  Inc(ChanSeq);
  PutChan := I;
End;

{ canal 0.1 "Feu de cheminee" : local (ni antenne ni cable), toujours en
  tete de la liste, avec ou sans syntoniseur ; jamais ecrit dans CANAUX.DAT }
Function FireChan : LongInt;
Var I : LongInt;
Begin
  FireChan := -1;
  For I := 0 To NChans - 1 Do
    If (Chans[I].Origin = orLocal) And (Chans[I].Kind = kdFire) Then
    Begin
      FireChan := I;
      Exit;
    End;
End;

{ canal 0.2 "Meteo" : local lui aussi, juste apres le 0.1, avec ou sans
  syntoniseur ; jamais ecrit dans CANAUX.DAT }
Function WeatherChan : LongInt;
Var I : LongInt;
Begin
  WeatherChan := -1;
  For I := 0 To NChans - 1 Do
    If (Chans[I].Origin = orLocal) And (Chans[I].Kind = kdWeather) Then
    Begin
      WeatherChan := I;
      Exit;
    End;
End;

Procedure EnsureFire;
Var C : TChan;
Begin
  If (FireChan >= 0) Or (NChans >= MaxCh) Then Exit;
  FillChar(C, SizeOf(C), 0);
  C.Origin := orLocal; C.Mode := mdAnt; C.Rf := 0; C.Freq := 0; C.Modul := 0; C.Kind := kdFire;
  C.Major := 0; C.Minor := 1; C.Prog := 1; C.Src := 1; C.Vct := 1;
  C.Name := 'FOYER'; C.Long := 'Feu de chemin'#130'e';
  Chans[NChans] := C;
  Inc(NChans);
  Inc(ChanSeq);
End;

Procedure EnsureWeather;
Var C : TChan;
Begin
  If (WeatherChan >= 0) Or (NChans >= MaxCh) Then Exit;
  FillChar(C, SizeOf(C), 0);
  C.Origin := orLocal; C.Mode := mdAnt; C.Rf := 0; C.Freq := 0; C.Modul := 0; C.Kind := kdWeather;
  C.Major := 0; C.Minor := 2; C.Prog := 2; C.Src := 2; C.Vct := 1;
  C.Name := 'METEO'; C.Long := 'M'#130't'#130'o en continu';
  Chans[NChans] := C;
  Inc(NChans);
  Inc(ChanSeq);
End;

{ premier canal visible qui n'est ni le 0.1 ni le 0.2 (-1 : aucun) }
Function FirstTvVis : LongInt;
Var K : LongInt;
Begin
  FirstTvVis := -1;
  For K := 0 To NVis - 1 Do
    If Chans[VisIx[K]].Origin <> orLocal Then
    Begin
      FirstTvVis := VisIx[K];
      Exit;
    End;
End;

{ efface les canaux d'un mode (recherche) }
Procedure ClearChans(Org, M : LongInt);
Var I, J : LongInt;
Begin
  J := 0;
  For I := 0 To NChans - 1 Do
    If Not ((Chans[I].Origin = Org) And (Chans[I].Mode = M)) Then
    Begin
      If J <> I Then Chans[J] := Chans[I];
      Inc(J);
    End;
  NChans := J;
  Inc(ChanSeq);
End;

Function Clean(S : String) : String;
Var K : LongInt;
Begin
  For K := 1 To Length(S) Do If (S[K] = '|') Or (S[K] < ' ') Then S[K] := ' ';
  Clean := S;
End;

Procedure SaveChans;
Var I : LongInt; C : TChan;
Begin
  TwH := FCreate('C:\TV\CANAUX.DAT');
  If TwH = 0 Then Exit;
  TwN := 0;
  TwLine('; TV - canaux (origine|mode|rf|kHz|modulation|genre|majeur|mineur|programme|source|tsid|vct|service|video|son|pmt|nom|nom long)');
  For I := 0 To NChans - 1 Do
  Begin
    C := Chans[I];
    If (C.Origin <> orFile) And (C.Origin <> orLocal) Then
      TwLine(IStr(C.Origin) + '|' + IStr(C.Mode) + '|' + IStr(C.Rf) + '|' + IStr(C.Freq) + '|' + IStr(C.Modul) + '|' +
             IStr(C.Kind) + '|' + IStr(C.Major) + '|' + IStr(C.Minor) + '|' + IStr(C.Prog) + '|' + IStr(C.Src) + '|' +
             IStr(C.Tsid) + '|' + IStr(C.Vct) + '|' + IStr(C.Svc) + '|' + IStr(C.VPid) + '|' + IStr(C.APid) + '|' +
             IStr(C.PmtPid) + '|' + Clean(C.Name) + '|' + Clean(C.Long));
  End;
  TwFlush;
  Dummy := DosClose(TwH);
  TwH := 0;
End;

Procedure LoadChans;
Var S : String; C : TChan;
Begin
  NChans := 0;
  If Not TrOpen('C:\TV\CANAUX.DAT', 262144) Then
  Begin
    EnsureFire;
    EnsureWeather;
    Exit;
  End;
  While TrLine(S) Do
    If (S <> '') And (S[1] <> ';') And (NChans < MaxCh) Then
    Begin
      FillChar(C, SizeOf(C), 0);
      C.Origin := FldI(S, 0); C.Mode := FldI(S, 1); C.Rf := FldI(S, 2); C.Freq := FldI(S, 3);
      C.Modul := FldI(S, 4); C.Kind := FldI(S, 5); C.Major := FldI(S, 6); C.Minor := FldI(S, 7);
      C.Prog := FldI(S, 8); C.Src := FldI(S, 9); C.Tsid := FldI(S, 10); C.Vct := FldI(S, 11);
      C.Svc := FldI(S, 12); C.VPid := FldI(S, 13); C.APid := FldI(S, 14); C.PmtPid := FldI(S, 15);
      C.Name := Cut(Fld(S, 16), 8); C.Long := Cut(Fld(S, 17), 40);
      If (C.Mode >= 0) And (C.Mode <= 2) And (C.Rf >= 2) And (C.Rf <= 158) Then
      Begin
        Chans[NChans] := C;
        Inc(NChans);
      End;
    End;
  Inc(ChanSeq);
  EnsureFire;
  EnsureWeather;
End;

{ ==================================================================== }
{ Horaire (evenements des EIT)                                          }
{ ==================================================================== }

Function FindEv(Org, M, Rf, Src, Id : LongInt) : LongInt;
Var I : LongInt;
Begin
  FindEv := -1;
  For I := 0 To NEvs - 1 Do
    If (Evs[I].Used <> 0) And (Evs[I].EvId = Id) And (Evs[I].Src = Src) And (Evs[I].Rf = Rf) And
       (Evs[I].Mode = M) And (Evs[I].Origin = Org) Then
    Begin
      FindEv := I;
      Exit;
    End;
End;

Procedure PutEv(Org, M, Rf, Src, Id, Start, Dur : LongInt; Const Title : String);
Var I, Old, T : LongInt;
Begin
  I := FindEv(Org, M, Rf, Src, Id);
  If I >= 0 Then
  Begin
    If (Evs[I].Start <> Start) Or (Evs[I].Dur <> Dur) Or (Evs[I].Title <> Title) Then
    Begin
      Evs[I].Start := Start; Evs[I].Dur := Dur; Evs[I].Title := Title;
      Inc(GuideSeq);
    End;
    Exit;
  End;
  { meme heure de debut sur la meme source : remplace (nouvel identifiant) }
  For I := 0 To NEvs - 1 Do
    If (Evs[I].Used <> 0) And (Evs[I].Src = Src) And (Evs[I].Rf = Rf) And (Evs[I].Mode = M) And
       (Evs[I].Origin = Org) And (Evs[I].Start = Start) Then
    Begin
      Evs[I].EvId := Id; Evs[I].Dur := Dur; Evs[I].Title := Title;
      Inc(GuideSeq);
      Exit;
    End;
  I := -1;
  T := NowLocal - 3 * 3600;
  For Old := 0 To NEvs - 1 Do
    If (Evs[Old].Used = 0) Or (Evs[Old].Start + Evs[Old].Dur < T) Then
    Begin
      I := Old;
      Break;
    End;
  If I < 0 Then
  Begin
    If NEvs >= MaxEv Then Exit;
    I := NEvs;
    Evs[I].Used := 0;
    Inc(NEvs);
  End;
  Evs[I].Used := 0;
  Evs[I].Origin := Org; Evs[I].Mode := M; Evs[I].Rf := Rf; Evs[I].Src := Src; Evs[I].EvId := Id;
  Evs[I].Start := Start; Evs[I].Dur := Dur; Evs[I].Title := Title; Evs[I].Desc := '';
  Evs[I].Used := 1;
  Inc(GuideSeq);
End;

Procedure PutEvDesc(Org, M, Rf, Src, Id : LongInt; Const D : String);
Var I : LongInt;
Begin
  I := FindEv(Org, M, Rf, Src, Id);
  If (I >= 0) And (Evs[I].Desc <> D) Then
  Begin
    Evs[I].Desc := D;
    Inc(GuideSeq);
  End;
End;

{ emission d'un canal a l'instant T (-1 : aucune) }
Function EvAt(Ci, T : LongInt) : LongInt;
Var I : LongInt;
Begin
  EvAt := -1;
  If (Ci < 0) Or (Ci >= NChans) Then Exit;
  For I := 0 To NEvs - 1 Do
    If (Evs[I].Used <> 0) And (Evs[I].Src = Chans[Ci].Src) And (Evs[I].Rf = Chans[Ci].Rf) And
       (Evs[I].Mode = Chans[Ci].Mode) And (Evs[I].Origin = Chans[Ci].Origin) And
       (Evs[I].Start <= T) And (Evs[I].Start + Evs[I].Dur > T) Then
    Begin
      EvAt := I;
      Exit;
    End;
End;

{ emission suivante (debut apres T) }
Function EvNext(Ci, T : LongInt) : LongInt;
Var I, Best : LongInt;
Begin
  EvNext := -1;
  If (Ci < 0) Or (Ci >= NChans) Then Exit;
  Best := -1;
  For I := 0 To NEvs - 1 Do
    If (Evs[I].Used <> 0) And (Evs[I].Src = Chans[Ci].Src) And (Evs[I].Rf = Chans[Ci].Rf) And
       (Evs[I].Mode = Chans[Ci].Mode) And (Evs[I].Origin = Chans[Ci].Origin) And (Evs[I].Start > T) Then
      If (Best < 0) Or (Evs[I].Start < Evs[Best].Start) Then Best := I;
  EvNext := Best;
End;

Procedure SaveGuide;
Var I, T : LongInt; E : TEvent;
Begin
  TwH := FCreate('C:\TV\HORAIRE.DAT');
  If TwH = 0 Then Exit;
  TwN := 0;
  TwLine('; TV - horaire (origine|mode|rf|source|evenement|debut|duree|titre|description)');
  T := NowLocal - 3600;
  For I := 0 To NEvs - 1 Do
  Begin
    E := Evs[I];
    If (E.Used <> 0) And (E.Origin <> orFile) And (E.Origin <> orLocal) And (E.Start + E.Dur > T) Then
      TwLine(IStr(E.Origin) + '|' + IStr(E.Mode) + '|' + IStr(E.Rf) + '|' + IStr(E.Src) + '|' + IStr(E.EvId) + '|' +
             IStr(E.Start) + '|' + IStr(E.Dur) + '|' + Clean(E.Title) + '|' + Clean(Copy(E.Desc, 1, 180)));
  End;
  TwFlush;
  Dummy := DosClose(TwH);
  TwH := 0;
End;

Procedure LoadGuide;
Var S : String; T, I : LongInt;
Begin
  NEvs := 0;
  If Not TrOpen('C:\TV\HORAIRE.DAT', 1048576) Then Exit;
  T := NowLocal - 3600;
  While TrLine(S) Do
    If (S <> '') And (S[1] <> ';') And (NEvs < MaxEv) Then
      If FldI(S, 5) + FldI(S, 6) > T Then
      Begin
        I := NEvs;
        Evs[I].Origin := FldI(S, 0); Evs[I].Mode := FldI(S, 1); Evs[I].Rf := FldI(S, 2);
        Evs[I].Src := FldI(S, 3); Evs[I].EvId := FldI(S, 4); Evs[I].Start := FldI(S, 5);
        Evs[I].Dur := FldI(S, 6); Evs[I].Title := Cut(Fld(S, 7), 70); Evs[I].Desc := Fld(S, 8);
        Evs[I].Used := 1;
        Inc(NEvs);
      End;
  Inc(GuideSeq);
End;

{ ==================================================================== }
{ Enregistrements programmes                                            }
{ ==================================================================== }

Function ProgState(S : LongInt) : String;
Begin
  Case S Of
    0 : ProgState := 'pr'#130'vu';
    1 : ProgState := 'en cours';
    2 : ProgState := 'fait';
  Else
    ProgState := 'manqu'#130;
  End;
End;

Procedure SaveProgs;
Var I : LongInt;
Begin
  TwH := FCreate('C:\TV\PROGRAM.DAT');
  If TwH = 0 Then Exit;
  TwN := 0;
  TwLine('; TV - enregistrements programmes (origine|mode|rf|majeur|mineur|programme|debut|duree|etat|titre)');
  For I := 0 To MaxProg - 1 Do
    If Progs[I].Used <> 0 Then
      TwLine(IStr(Progs[I].Origin) + '|' + IStr(Progs[I].Mode) + '|' + IStr(Progs[I].Rf) + '|' + IStr(Progs[I].Major) + '|' +
             IStr(Progs[I].Minor) + '|' + IStr(Progs[I].Prog) + '|' + IStr(Progs[I].Start) + '|' + IStr(Progs[I].Dur) + '|' +
             IStr(Progs[I].State) + '|' + Clean(Progs[I].Title));
  TwFlush;
  Dummy := DosClose(TwH);
  TwH := 0;
End;

Procedure LoadProgs;
Var S : String; I : LongInt;
Begin
  FillChar(Progs, SizeOf(Progs), 0);
  If Not TrOpen('C:\TV\PROGRAM.DAT', 65536) Then Exit;
  I := 0;
  While TrLine(S) And (I < MaxProg) Do
    If (S <> '') And (S[1] <> ';') Then
    Begin
      Progs[I].Origin := FldI(S, 0); Progs[I].Mode := FldI(S, 1); Progs[I].Rf := FldI(S, 2);
      Progs[I].Major := FldI(S, 3); Progs[I].Minor := FldI(S, 4); Progs[I].Prog := FldI(S, 5);
      Progs[I].Start := FldI(S, 6); Progs[I].Dur := FldI(S, 7); Progs[I].State := FldI(S, 8);
      Progs[I].Title := Cut(Fld(S, 9), 40);
      If Progs[I].State = 1 Then Progs[I].State := 3;
      Progs[I].Used := 1;
      Inc(I);
    End;
End;

Function AddProg(Ci, Start, Dur : LongInt; Const Title : String) : Boolean;
Var I : LongInt;
Begin
  AddProg := False;
  If (Ci < 0) Or (Ci >= NChans) Then Exit;
  For I := 0 To MaxProg - 1 Do
    If Progs[I].Used = 0 Then
    Begin
      Progs[I].Origin := Chans[Ci].Origin; Progs[I].Mode := Chans[Ci].Mode; Progs[I].Rf := Chans[Ci].Rf;
      Progs[I].Major := Chans[Ci].Major; Progs[I].Minor := Chans[Ci].Minor; Progs[I].Prog := Chans[Ci].Prog;
      Progs[I].Start := Start; Progs[I].Dur := Dur; Progs[I].State := 0;
      Progs[I].Title := Cut(Title, 40);
      Progs[I].Used := 1;
      AddProg := True;
      SaveProgs;
      Exit;
    End;
End;

Function ProgChan(I : LongInt) : LongInt;
Begin
  ProgChan := FindChan(Progs[I].Origin, Progs[I].Mode, Progs[I].Rf, Progs[I].Prog);
End;

{ ==================================================================== }
{ Anneau des paquets TS (fil de la source -> fil de travail)            }
{ ==================================================================== }

Const
  RingPk = 40000;                  { 7,5 Mo : environ 3 s de flux ATSC }

Var
  TsRing : PBytes;
  PkW, PkR, TsDrops : LongInt;
  TsGen : LongInt;                 { change a chaque nouveau reglage (source -> travail) }
  ProgGen, WantProg : LongInt;     { programme MPEG a montrer (0 : le premier) }
  { canal regle (ecrit par le fil de la source) }
  TnMode, TnRf, TnFreq, TnModul, TnOrigin, TnKind : LongInt;
  TnScan : Boolean;                { recherche : les tables du canal vont dans la liste }
  Stg : Array[0..16383 + 376] Of Byte;
  StgN : LongInt;

Procedure RingPush(P : PBytes);
Begin
  If PkW - PkR >= RingPk Then
  Begin
    Inc(TsDrops);
    Exit;
  End;
  Move(P^[0], TsRing^[(PkW Mod RingPk) * 188], 188);
  Inc(PkW);
End;

{ octets bruts du pont USB : resynchronisation sur 47h }
Procedure TsBytesIn(P : PBytes; N : LongInt);
Var Pos, Take, K : LongInt;
Begin
  Pos := 0;
  While Pos < N Do
  Begin
    Take := N - Pos;
    If Take > SizeOf(Stg) - StgN Then Take := SizeOf(Stg) - StgN;
    Move(P^[Pos], Stg[StgN], Take);
    StgN := StgN + Take; Pos := Pos + Take;
    K := 0;
    While K + 188 <= StgN Do
    Begin
      If (Stg[K] = $47) And ((K + 188 >= StgN) Or (Stg[K + 188] = $47)) Then
      Begin
        RingPush(@Stg[K]);
        K := K + 188;
      End
      Else Inc(K);
    End;
    If K > 0 Then
    Begin
      If K < StgN Then Move(Stg[K], Stg[0], StgN - K);
      StgN := StgN - K;
    End;
  End;
End;

{ ==================================================================== }
{ Image : quatre tampons BGR 24 bits (fils video et mire -> fenetre).   }
{ VFront : derniere image complete ; VDraw : tampon que la fenetre est  }
{ en train de recopier ; VWkBuf, VMiBuf : tampons en cours d'ecriture.  }
{ Un producteur prend un tampon qui n'est aucun des quatre : la fenetre }
{ ne montre jamais une image a moitie recrite (dechirures, blocs).      }
{ ==================================================================== }

Const
  NBgr = 4;
  AspNone = 0; Asp43 = 1; Asp169 = 2;

Var
  BgrBuf : Array[0..NBgr - 1] Of PBytes;
  BgrW, BgrH, BgrA : Array[0..NBgr - 1] Of LongInt;
  { image de 8 bits par point (indices des 16 couleurs du VGA, canal 0.1
    en 16 couleurs) au lieu de BGR 24 bits }
  BgrIdx : Array[0..NBgr - 1] Of Boolean;
  VFront, FrameSeq, ShownSeq : LongInt;
  VDraw, VWkBuf, VMiBuf : LongInt;
  VidOn : Boolean;                 { une image est a montrer }
  VidFrames, VidSkipped : LongInt;
  VidW, VidH, VidAsp : LongInt;    { taille de la source }
  ClipT, ClipB : Array[-512..767] Of Byte;  { ClipB : octet bleu, voir InitClip }
  VidMsg : String[60];

Procedure InitClip;
Var K : LongInt;
Begin
  For K := -512 To 767 Do
  Begin
    If K < 0 Then ClipT[K] := 0 Else If K > 255 Then ClipT[K] := 255 Else ClipT[K] := K;
    { GpiDrawBits (chemin direct 24 bits) remplace un pel egal a une des 16
      couleurs par defaut de PM par la couleur du VGA : il les reconnait a
      leur octet bleu (00h, 80h, CCh, FFh). L'image video evite ces quatre
      valeurs (ecart d'une unite, invisible) ; sinon les aplats satures
      (rouge, bleu, jaune...) changent de teinte par blocs. }
    ClipB[K] := ClipT[K];
    Case ClipB[K] Of
      $00 : ClipB[K] := $01;
      $80 : ClipB[K] := $81;
      $CC : ClipB[K] := $CD;
      $FF : ClipB[K] := $FE;
    End;
  End;
End;

{ image YUV du decodeur MPEG-2 -> BGR a la taille du cadre (448 points de
  large, 336 lignes en 4:3, 252 en 16:9 ; plus grande quand la fenetre
  est agrandie ou en plein ecran : VidBoxW x VidBoxH) : la fenetre la
  recopie sans etirement (chemin rapide de GpiDrawBits) }
Var
  VidAspIn : LongInt;              { aspect_ratio_information de la sequence }
  XMap : Array[0..4095] Of LongInt;

{ tampon libre pour une nouvelle image (-1 : aucun) }
Function PickBack : LongInt;
Var B : LongInt;
Begin
  PickBack := -1;
  For B := 0 To NBgr - 1 Do
    If (B <> VFront) And (B <> VDraw) And (B <> VWkBuf) And (B <> VMiBuf) And (BgrBuf[B] <> Nil) Then
    Begin
      PickBack := B;
      BgrIdx[B] := False;
      Exit;
    End;
End;

{ la fenetre retient l'image a recopier : rend son tampon }
Function HoldFront : LongInt;
Var F : LongInt;
Begin
  Repeat
    F := VFront;
    VDraw := F;
  Until VFront = F;
  HoldFront := F;
End;

{ taille de sortie dans le cadre VidBoxW x VidBoxH, pour un rapport
  largeur / hauteur AN / AD (largeur multiple de 4 : rangees BMP) }
Procedure BoxFit(AN, AD : LongInt; Var OW, OH : LongInt);
Var BW0, BH0 : LongInt;
Begin
  BW0 := VidBoxW; BH0 := VidBoxH;
  If BW0 > RndMaxW Then BW0 := RndMaxW;
  If BH0 > RndMaxH Then BH0 := RndMaxH;
  If BW0 < 64 Then BW0 := 64;
  If BH0 < 48 Then BH0 := 48;
  OW := BW0; OH := BW0 * AD Div AN;
  If OH > BH0 Then
  Begin
    OH := BH0; OW := BH0 * AN Div AD;
  End;
  OW := OW And Not 3; OH := OH And Not 1;
End;

Procedure VidFrameOut(Y, U, V : PEABuffer; W, H, Stride, CStride, CsX, CsY, PType : LongInt);
Var OW, OH, B, R, X, Sy, Sx, Yo, Co, Cy, Cu, Cv, D, Rr, Gg : LongInt; Dst : PBytes;
Begin
  If (W <= 0) Or (H <= 0) Then Exit;
  Case VidAspIn Of
    2 : BoxFit(4, 3, OW, OH);
    3 : BoxFit(16, 9, OW, OH);
    4 : BoxFit(221, 100, OW, OH);
  Else
    BoxFit(W, H, OW, OH);
  End;
  If OH < 2 Then Exit;
  B := PickBack;
  If B < 0 Then Exit;
  VWkBuf := B;
  Dst := BgrBuf[B];
  For X := 0 To OW - 1 Do XMap[X] := X * W Div OW;
  For R := 0 To OH - 1 Do
  Begin
    Sy := R * H Div OH;
    Yo := Sy * Stride;
    Co := (Sy Shr CsY) * CStride;
    D := (OH - 1 - R) * OW * 3;
    For X := 0 To OW - 1 Do
    Begin
      Sx := XMap[X];
      Cy := (Y^[Yo + Sx] - 16) * 298;
      Cu := U^[Co + (Sx Shr CsX)] - 128;
      Cv := V^[Co + (Sx Shr CsX)] - 128;
      Rr := (Cy + 409 * Cv + 128) Div 256;
      Gg := (Cy - 100 * Cu - 208 * Cv + 128) Div 256;
      If Rr < -512 Then Rr := -512 Else If Rr > 767 Then Rr := 767;
      If Gg < -512 Then Gg := -512 Else If Gg > 767 Then Gg := 767;
      Cy := (Cy + 516 * Cu + 128) Div 256;
      If Cy < -512 Then Cy := -512 Else If Cy > 767 Then Cy := 767;
      Dst^[D] := ClipB[Cy];
      Dst^[D + 1] := ClipT[Gg];
      Dst^[D + 2] := ClipT[Rr];
      D := D + 3;
    End;
  End;
  BgrW[B] := OW; BgrH[B] := OH; BgrA[B] := AspNone;
  VidW := W; VidH := H; VidAsp := VidAspIn;
  VFront := B;
  VWkBuf := -1;
  Inc(FrameSeq);
  Inc(VidFrames);
  VidOn := True;
End;

{ ==================================================================== }
{ Mires de demonstration (fil de la source)                             }
{ ==================================================================== }

Var
  NoiseSeed : LongInt;

Function Rnd8 : LongInt;
Begin
  NoiseSeed := NoiseSeed * 1103515245 + 12345;
  Rnd8 := (NoiseSeed Shr 16) And 255;
End;

{ texte 8 x 16 dans une image BGR (Z = agrandissement) }
Procedure BgrText(P : PBytes; W, H, X, Y, Z : LongInt; S : String; R, G, B : LongInt);
Var I, Rw, K, Bits, Px, Py, A, Zx, Zy : LongInt;
Begin
  If FontH = 0 Then Exit;
  For I := 1 To Length(S) Do
    For Rw := 0 To FontH - 1 Do
    Begin
      Bits := Font[Ord(S[I]) * FontH + Rw];
      If Bits <> 0 Then
        For K := 0 To 7 Do
          If (Bits And ($80 Shr K)) <> 0 Then
            For Zy := 0 To Z - 1 Do
              For Zx := 0 To Z - 1 Do
              Begin
                Px := X + ((I - 1) * 8 + K) * Z + Zx;
                Py := Y + Rw * Z + Zy;
                If (Px >= 0) And (Px < W) And (Py >= 0) And (Py < H) Then
                Begin
                  A := ((H - 1 - Py) * W + Px) * 3;
                  P^[A] := B; P^[A + 1] := G; P^[A + 2] := R;
                End;
              End;
    End;
End;

Procedure BgrBox(P : PBytes; W, H, X1, Y1, X2, Y2, R, G, B : LongInt);
Var X, Y, A : LongInt;
Begin
  If X1 < 0 Then X1 := 0;
  If Y1 < 0 Then Y1 := 0;
  If X2 > W - 1 Then X2 := W - 1;
  If Y2 > H - 1 Then Y2 := H - 1;
  For Y := Y1 To Y2 Do
  Begin
    A := ((H - 1 - Y) * W + X1) * 3;
    For X := X1 To X2 Do
    Begin
      P^[A] := B; P^[A + 1] := G; P^[A + 2] := R;
      A := A + 3;
    End;
  End;
End;

Const
  BarR : Array[0..6] Of Byte = (192, 192, 0, 0, 192, 192, 0);
  BarG : Array[0..6] Of Byte = (192, 192, 192, 192, 0, 0, 0);
  BarB : Array[0..6] Of Byte = (192, 0, 192, 0, 192, 0, 192);

Var
  MireTmp : PBytes;                { mire dessinee a 448 x 336 avant mise a l'echelle }
  MXMap : Array[0..4095] Of LongInt;

{ Kind : dkBars (numerique, nette) ou dkNtsc (analogique, neige) }
Procedure MireFrame(Kind, Noise, Rf, Tick : LongInt; Const L1, L2 : String);
Var P, Q : PBytes; W, H, B, X, Y, K, A, N, Sh, Lv, OW, OH, Sy : LongInt; S : String;
Begin
  W := VW0; H := VH0;
  B := PickBack;
  If B < 0 Then Exit;
  VMiBuf := B;
  BoxFit(4, 3, OW, OH);
  If (OW = W) And (OH = H) Then P := BgrBuf[B] Else P := MireTmp;
  If P = Nil Then P := BgrBuf[B];
  { barres de couleur (SMPTE simplifiees) }
  For K := 0 To 6 Do BgrBox(P, W, H, K * W Div 7, 0, (K + 1) * W Div 7 - 1, 223, BarR[K], BarG[K], BarB[K]);
  For K := 0 To 6 Do
    If Odd(K) Then BgrBox(P, W, H, K * W Div 7, 224, (K + 1) * W Div 7 - 1, 251, 16, 16, 16)
    Else BgrBox(P, W, H, K * W Div 7, 224, (K + 1) * W Div 7 - 1, 251, BarR[6 - K], BarG[6 - K], BarB[6 - K]);
  For K := 0 To 3 Do
  Begin
    Lv := K * 80;
    If Lv > 255 Then Lv := 255;
    BgrBox(P, W, H, K * 112, 252, K * 112 + 111, H - 1, Lv, Lv, Lv);
  End;
  { cartouche }
  BgrBox(P, W, H, 56, 72, W - 57, 171, 0, 0, 96);
  BgrText(P, W, H, W Div 2 - Length(L1) * 12, 78, 3, L1, 255, 255, 255);
  BgrText(P, W, H, W Div 2 - Length(L2) * 4, 140, 1, L2, 255, 255, 0);
  S := HM(NowLocal) + ':' + I2(NowLocal Mod 60);
  BgrText(P, W, H, W Div 2 - Length(S) * 8, 280, 2, S, 255, 255, 255);
  { barre qui defile (montre que l'image vit) }
  X := (Tick * 6) Mod W;
  BgrBox(P, W, H, X, H - 5, X + 28, H - 1, 255, 0, 0);
  If Kind = dkNtsc Then
  Begin
    { neige et decalage des lignes (reception analogique faible) }
    N := Noise;
    For Y := 0 To H - 1 Do
    Begin
      Sh := 0;
      If (Rnd8 < N Div 4) Then Sh := (Rnd8 Mod 6) - 3;
      A := (H - 1 - Y) * W * 3;
      If Sh > 0 Then Move(P^[A], P^[A + Sh * 3], (W - Sh) * 3);
      For X := 0 To W - 1 Do
      Begin
        Lv := Rnd8;
        If Lv < N * 2 Then
        Begin
          Lv := Rnd8;
          P^[A] := (P^[A] * (100 - N) + Lv * N) Div 100;
          P^[A + 1] := (P^[A + 1] * (100 - N) + Lv * N) Div 100;
          P^[A + 2] := (P^[A + 2] * (100 - N) + Lv * N) Div 100;
        End;
        A := A + 3;
      End;
    End;
  End;
  If P <> BgrBuf[B] Then
  Begin
    { agrandissement au plus proche voisin (rapide) }
    Q := BgrBuf[B];
    For X := 0 To OW - 1 Do MXMap[X] := (X * W Div OW) * 3;
    For Y := 0 To OH - 1 Do
    Begin
      Sy := (Y * H Div OH) * W * 3;
      A := Y * OW * 3;
      For X := 0 To OW - 1 Do
      Begin
        K := Sy + MXMap[X];
        Q^[A] := P^[K]; Q^[A + 1] := P^[K + 1]; Q^[A + 2] := P^[K + 2];
        A := A + 3;
      End;
    End;
    W := OW; H := OH;
  End;
  BgrW[B] := W; BgrH[B] := H; BgrA[B] := AspNone;
  VidW := 640; VidH := 480; VidAsp := 2;
  VFront := B;
  VMiBuf := -1;
  Inc(FrameSeq);
  Inc(VidFrames);
  VidOn := True;
End;
{ ---- debut du canal 0.1 : image ---- }
{ memoire de la scene du feu (un seul bloc, rendu a chaque nouvelle taille) }
Var FoBlk, FoBlkSz : LongInt;

Function FoGetMem(N : LongInt) : PBytes;
Var P : LongInt;
Begin
  P := 0;
  If DosAllocMem(LongInt(@P), N, $13) <> 0 Then P := 0;
  FoBlk := P; FoBlkSz := N;
  FoGetMem := PBytes(P);
End;

Procedure FoFreeMem;
Begin
  If FoBlk <> 0 Then Dummy := DosFreeMem(FoBlk);
  FoBlk := 0;
End;

{ ==================================================================== }
{ Canal 0.1 "Feu de cheminee" : image calculee (fil de la source)       }
{ Voir l'en-tete du programme : scene precalculee a la taille de        }
{ l'image (foyer, buches, braises), feu calcule sur une grille de       }
{ FoGW x FoGH cases, etire en douceur, couleurs du corps noir.          }
{ Tout est en entiers (pas de virgule flottante : mot de controle x87). }
{ ==================================================================== }

Const
  FoGW = 96; FoGH = 84;            { grille du feu }
  FoPW = 40; FoPH = 20;            { grille de la pulsation des braises }
  FoNS = 11;                        { langues de flammes }
  FoMaxSp = 48;                    { etincelles }
  { zone du feu dans le dessin de reference de 640 x 480 }
  FoRX0 = 100; FoRX1 = 540; FoRY0 = 30; FoRY1 = 414;
  FoBay : Array[0..15] Of Byte = (0, 8, 2, 10, 12, 4, 14, 6, 3, 11, 1, 9, 15, 7, 13, 5);

Type
  TFoLog = Record
    X1, Y1, X2, Y2, R : LongInt;   { points de reference }
    Chr0, Occ0, Bark, Face1, Face2, Seed, Amb : LongInt;
  End;

Var
  FoInit : Boolean;
  FoPerm : Array[0..511] Of Byte;
  FoVal : Array[0..255] Of Byte;
  FoFade : Array[0..256] Of LongInt;
  FoGauss : Array[0..256] Of LongInt;
  FoCirc : Array[0..256] Of LongInt;
  FoAsin : Array[0..256] Of LongInt;
  FoSeed : LongInt;
  { scene a la taille de l'image }
  FoW, FoH, FoSc, FoDither : LongInt;    { FoSc : 2 = calcul a demi-taille }
  FoWantW, FoWantH, FoWantDither : LongInt;
  FoBase : PBytes;                 { BGR, rangees de haut en bas }
  FoOcc, FoEmb, FoFront : PBytes;  { zone du feu : visibilite du feu, braises, buche avant }
  FoZX0, FoZY0, FoZW, FoZH : LongInt;   { zone du feu (points) }
  FoMem, FoMemSz : LongInt;
  FoTmp : PBytes;                  { image a demi-taille (FoSc = 2) }
  { buche du milieu (lutin : elle peut s'affaisser) }
  FoMX0, FoMY0, FoMW, FoMH : LongInt;
  FoMCol : PBytes;                 { BGR }
  FoMA, FoMOcc, FoMEmb : PBytes;
  FoDrop, FoDropT : LongInt;       { affaissement (1/256 de point de reference) }
  { grille du feu }
  FoHeat, FoHeat2, FoHeat3 : Array[0..FoGW * FoGH - 1] Of LongInt;
  FoPul : Array[0..FoPW * FoPH - 1] Of LongInt;
  FoRowH : Array[0..FoGW + 1] Of LongInt;
  FoRowP : Array[0..FoPW + 1] Of LongInt;
  FoXI, FoXW, FoXP, FoXQ : Array[0..2047] Of LongInt;
  FoWarp : Array[0..FoGH - 1] Of LongInt;
  { langues de flammes }
  FoSU, FoSWd, FoSH, FoSHT, FoSSw, FoSSwT, FoSTm : Array[0..FoNS - 1] Of LongInt;
  FoInt, FoIntT, FoIntTm : LongInt;
  FoScr1, FoScr2, FoScr3, FoScrW, FoScrP, FoDrift, FoDriftT : LongInt;
  FoLight, FoEnergy : LongInt;
  FoSlump, FoSlumpT, FoNextSlump, FoFlare : LongInt;
  FoLastT, FoClock : LongInt;
  FoFrames, FoFps, FoFpsT, FoFpsN : LongInt;
  { etincelles }
  FoSpX, FoSpY, FoSpVX, FoSpVY, FoSpL, FoSpL0 : Array[0..FoMaxSp - 1] Of LongInt;
  FoNextSp : LongInt;
  { palettes }
  FoFR, FoFG, FoFB : Array[0..255] Of LongInt;   { feu, additif }
  FoER, FoEG, FoEB : Array[0..255] Of LongInt;   { braises, additif }
  FoMulR, FoMulG, FoMulB : Array[0..255] Of LongInt;
  FoClp : Array[0..1023] Of Byte;
  FoClpB : Array[0..1023] Of Byte;
  { tramage 16 couleurs }
  FoDA, FoDB, FoDT : Array[0..4095] Of Byte;
  FoDQ : Array[0..65535] Of Byte;  { (Bayer 4 x 4, couleur 12 bits) -> couleur du VGA }
  FoDitOk : Boolean;
  FoLogs : Array[0..2] Of TFoLog;

Function FoRnd(N : LongInt) : LongInt;
Begin
  FoSeed := FoSeed * 1103515245 + 12345;
  If N <= 0 Then FoRnd := 0 Else FoRnd := ((FoSeed Shr 8) And $FFFFFF) Mod N;
End;

{ bruit de valeur 2D lisse : X, Y en 8.8 (cases), rend 0..255 }
Function FoNoise(X, Y : LongInt) : LongInt;
Var Xi, Yi, Fx, Fy, A, B, C, D : LongInt;
Begin
  Xi := (X Shr 8) And 255; Yi := (Y Shr 8) And 255;
  Fx := FoFade[X And 255]; Fy := FoFade[Y And 255];
  A := FoPerm[Xi] + Yi; B := FoPerm[Xi + 1] + Yi;
  C := FoVal[FoPerm[A]]; D := FoVal[FoPerm[B]];
  A := FoVal[FoPerm[A + 1]]; B := FoVal[FoPerm[B + 1]];
  C := C * (256 - Fx) + D * Fx;
  A := A * (256 - Fx) + B * Fx;
  FoNoise := (C * (256 - Fy) + A * Fy) Shr 16;
End;

Function FoFbm(X, Y : LongInt) : LongInt;
Begin
  FoFbm := (FoNoise(X, Y) * 4 + FoNoise(X * 2 + 3371, Y * 2 + 1197) * 2 + FoNoise(X * 4 + 917, Y * 4 + 5413)) Div 7;
End;

{ arete : 0 sur les lignes du bruit (fissures), 255 loin d'elles }
Function FoRidge(X, Y : LongInt) : LongInt;
Var N : LongInt;
Begin
  N := FoNoise(X, Y) - 128;
  If N < 0 Then N := -N;
  FoRidge := N * 2;
End;

Function FoHash(A, B : LongInt) : LongInt;
Begin
  FoHash := FoVal[FoPerm[(FoPerm[A And 255] + B) And 511]];
End;

Function FoClampI(V, A, B : LongInt) : LongInt;
Begin
  If V < A Then V := A Else If V > B Then V := B;
  FoClampI := V;
End;

{ racine entiere }
Function FoSqrt(V : LongInt) : LongInt;
Var R, B : LongInt;
Begin
  R := 0; B := $40000000;
  While B > V Do B := B Shr 2;
  While B <> 0 Do
  Begin
    If V >= R + B Then
    Begin
      V := V - R - B;
      R := (R Shr 1) + B;
    End
    Else R := R Shr 1;
    B := B Shr 2;
  End;
  FoSqrt := R;
End;

{ angle 0..1023 (tour complet) }
Function FoAtan2(Y, X : LongInt) : LongInt;
Var Ax, Ay, A : LongInt;
Begin
  Ax := Abs(X); Ay := Abs(Y);
  If (Ax = 0) And (Ay = 0) Then
  Begin
    FoAtan2 := 0;
    Exit;
  End;
  { approximation de atan(t) sur [0,1] : t * (pi/4) + 0.273 t (1 - t) en 1/1024 de tour }
  If Ax >= Ay Then
  Begin
    A := Ay * 256 Div Ax;
    A := (A * 128 + A * (256 - A) * 45 Div 256) Div 256;
  End
  Else
  Begin
    A := Ax * 256 Div Ay;
    A := 256 - (A * 128 + A * (256 - A) * 45 Div 256) Div 256;
  End;
  If X < 0 Then A := 512 - A;
  If Y < 0 Then A := 1024 - A;
  FoAtan2 := A And 1023;
End;

Procedure FoKey(Var R, G, B : Array Of LongInt; I0, I1, R0, G0, B0, R1, G1, B1 : LongInt);
Var I : LongInt;
Begin
  For I := I0 To I1 Do
  Begin
    R[I] := R0 + (R1 - R0) * (I - I0) Div (I1 - I0);
    G[I] := G0 + (G1 - G0) * (I - I0) Div (I1 - I0);
    B[I] := B0 + (B1 - B0) * (I - I0) Div (I1 - I0);
  End;
End;

Procedure FoTables;
Var I, J, T, A : LongInt;
Begin
  FoSeed := 20261227;
  For I := 0 To 255 Do
  Begin
    FoPerm[I] := I;
    FoVal[I] := FoRnd(256);
  End;
  For I := 255 DownTo 1 Do
  Begin
    J := FoRnd(I + 1);
    T := FoPerm[I]; FoPerm[I] := FoPerm[J]; FoPerm[J] := T;
  End;
  For I := 0 To 255 Do FoPerm[256 + I] := FoPerm[I];
  For I := 0 To 256 Do
  Begin
    FoFade[I] := (I * I * (768 - 2 * I)) Div 65536;          { lissage 3t2 - 2t3 }
    T := 256 - I;
    FoCirc[I] := FoSqrt(65536 - I * I);                       { sqrt(1 - s2) }
    A := (I * I) Div 256;                                     { exp(-3 t2) approche }
    FoGauss[I] := 256 * (256 - A) Div 256;
    FoGauss[I] := FoGauss[I] * FoGauss[I] Div 256;
    FoGauss[I] := FoGauss[I] * FoGauss[I] Div 256;
  End;
  { asin(s) / (pi/2) en 0..256 }
  For I := 0 To 256 Do
  Begin
    A := FoAtan2(I, FoCirc[I]);                               { 0..256 (quart de tour) }
    FoAsin[I] := A;
  End;
  { feu : corps noir (additif) }
  FoKey(FoFR, FoFG, FoFB, 0, 40, 0, 0, 0, 52, 6, 1);
  FoKey(FoFR, FoFG, FoFB, 40, 90, 52, 6, 1, 160, 34, 3);
  FoKey(FoFR, FoFG, FoFB, 90, 135, 160, 34, 3, 238, 96, 10);
  FoKey(FoFR, FoFG, FoFB, 135, 175, 238, 96, 10, 255, 158, 34);
  FoKey(FoFR, FoFG, FoFB, 175, 212, 255, 158, 34, 255, 208, 92);
  FoKey(FoFR, FoFG, FoFB, 212, 240, 255, 208, 92, 255, 238, 168);
  FoKey(FoFR, FoFG, FoFB, 240, 255, 255, 238, 168, 255, 248, 214);
  { braises : rouge sombre -> orange vif -> jaune }
  FoKey(FoER, FoEG, FoEB, 0, 60, 0, 0, 0, 90, 8, 0);
  FoKey(FoER, FoEG, FoEB, 60, 140, 90, 8, 0, 220, 60, 4);
  FoKey(FoER, FoEG, FoEB, 140, 210, 220, 60, 4, 255, 130, 20);
  FoKey(FoER, FoEG, FoEB, 210, 255, 255, 130, 20, 255, 196, 80);
  For I := 0 To 1023 Do
  Begin
    If I > 255 Then FoClp[I] := 255 Else FoClp[I] := I;
    FoClpB[I] := FoClp[I];
    { octet bleu : voir InitClip (couleurs par defaut de PM) }
    Case FoClpB[I] Of
      $00 : FoClpB[I] := $01;
      $80 : FoClpB[I] := $81;
      $CC : FoClpB[I] := $CD;
      $FF : FoClpB[I] := $FE;
    End;
  End;
  FoInit := True;
End;

{ tramage : couleur 12 bits -> deux couleurs du VGA et une proportion }
Procedure FoInitDither;
Var I, A, B, Best, D, T, R, G, Bl, Ra, Ga, Ba, Rb, Gb, Bb, Dx, Dy, Dz, L, Pa, E : LongInt;
Begin
  For I := 0 To 4095 Do
  Begin
    R := ((I Shr 8) And 15) * 17; G := ((I Shr 4) And 15) * 17; Bl := (I And 15) * 17;
    Best := $7FFFFFFF; Pa := 0;
    For A := 0 To 15 Do
    Begin
      Ra := (VgaRgb[A] Shr 16) And 255; Ga := (VgaRgb[A] Shr 8) And 255; Ba := VgaRgb[A] And 255;
      D := (R - Ra) * (R - Ra) * 3 + (G - Ga) * (G - Ga) * 4 + (Bl - Ba) * (Bl - Ba) * 2;
      If D < Best Then
      Begin
        Best := D; Pa := A;
      End;
    End;
    FoDA[I] := Pa; FoDB[I] := Pa; FoDT[I] := 0;
    Ra := (VgaRgb[Pa] Shr 16) And 255; Ga := (VgaRgb[Pa] Shr 8) And 255; Ba := VgaRgb[Pa] And 255;
    For B := 0 To 15 Do
      If B <> Pa Then
      Begin
        Rb := (VgaRgb[B] Shr 16) And 255; Gb := (VgaRgb[B] Shr 8) And 255; Bb := VgaRgb[B] And 255;
        Dx := Rb - Ra; Dy := Gb - Ga; Dz := Bb - Ba;
        L := Dx * Dx * 3 + Dy * Dy * 4 + Dz * Dz * 2;
        If L > 0 Then
        Begin
          T := ((R - Ra) * Dx * 3 + (G - Ga) * Dy * 4 + (Bl - Ba) * Dz * 2) * 16 Div L;
          If T > 0 Then
          Begin
            If T > 16 Then T := 16;
            D := (R - (Ra + Dx * T Div 16)) * (R - (Ra + Dx * T Div 16)) * 3 +
                 (G - (Ga + Dy * T Div 16)) * (G - (Ga + Dy * T Div 16)) * 4 +
                 (Bl - (Ba + Dz * T Div 16)) * (Bl - (Ba + Dz * T Div 16)) * 2;
            E := D + L * T * (16 - T) Div 1600;
            If E < Best Then
            Begin
              Best := E; FoDB[I] := B; FoDT[I] := T;
            End;
          End;
        End;
      End;
  End;
  For A := 0 To 15 Do
    For I := 0 To 4095 Do
      If FoDT[I] > FoBay[A] Then FoDQ[A * 4096 + I] := FoDB[I] Else FoDQ[A * 4096 + I] := FoDA[I];
  FoDitOk := True;
End;

{ ---- dessin de la scene (une fois par taille) ---- }

Var
  FoKx, FoKy : LongInt;            { points de reference par point x 65536 }

{ melange d'un point de la scene : C couleur 00RRGGBB, A couverture 0..256 }
Procedure FoPut(X, Y, R, G, B, A : LongInt);
Var O : LongInt;
Begin
  If (X < 0) Or (Y < 0) Or (X >= FoW) Or (Y >= FoH) Or (A <= 0) Then Exit;
  O := (Y * FoW + X) * 3;
  If A >= 256 Then
  Begin
    FoBase^[O] := FoClampI(B, 0, 255); FoBase^[O + 1] := FoClampI(G, 0, 255); FoBase^[O + 2] := FoClampI(R, 0, 255);
  End
  Else
  Begin
    FoBase^[O] := (FoBase^[O] * (256 - A) + FoClampI(B, 0, 255) * A) Shr 8;
    FoBase^[O + 1] := (FoBase^[O + 1] * (256 - A) + FoClampI(G, 0, 255) * A) Shr 8;
    FoBase^[O + 2] := (FoBase^[O + 2] * (256 - A) + FoClampI(R, 0, 255) * A) Shr 8;
  End;
End;

Function FoZone(X, Y : LongInt) : LongInt;
Begin
  If (X < FoZX0) Or (Y < FoZY0) Or (X >= FoZX0 + FoZW) Or (Y >= FoZY0 + FoZH) Then FoZone := -1
  Else FoZone := (Y - FoZY0) * FoZW + X - FoZX0;
End;

{ brique : rend la teinte (0..255) et le joint (0 joint .. 256 brique) }
Var FoBrId, FoBrJ, FoBrU, FoBrV : LongInt;

Procedure FoBrick(Rx, Ry, Bw, Bh, Mj : LongInt);
Var Row, Cx, U, V, J, Ju : LongInt;
Begin
  { Rx, Ry en 1/256 de point de reference }
  Row := Ry Div (Bh * 256);
  If Ry < 0 Then Row := Row - 1;
  V := Ry - Row * Bh * 256;
  If Odd(Row) Then Rx := Rx + Bw * 128;
  Cx := Rx Div (Bw * 256);
  If Rx < 0 Then Cx := Cx - 1;
  U := Rx - Cx * Bw * 256;
  FoBrId := FoHash(Cx * 7 + 13, Row * 3 + 5);
  FoBrU := U Div Bw; FoBrV := V Div Bh;
  { joint : distance au bord en 1/256 de point }
  J := V; If Bh * 256 - V < J Then J := Bh * 256 - V;
  Ju := U; If Bw * 256 - U < Ju Then Ju := Bw * 256 - U;
  If Ju < J Then J := Ju;
  J := (J - Mj * 128) * 2;
  If J < 0 Then J := 0 Else If J > 256 Then J := 256;
  FoBrJ := J;
End;

{ fond : facade de briques claires, voute, interieur, atre }
Procedure FoBackPix(X, Y : LongInt; Var R, G, B : LongInt);
Var Rx, Ry, Dx, Dy, Q, Qo, T, N, Lt, Lf, D, S, Ang, Br, Ar, Ag, Ab, Cy, Kd, Soot, Fx, Fy : LongInt;
Begin
  Rx := X * FoKx Div 256 + FoKx Div 512; Ry := Y * FoKy Div 256 + FoKy Div 512;   { 1/256 de point de reference }
  Dx := Rx - 320 * 256; Dy := Ry - 182 * 256;
  { ellipse de la voute : 232 x 122 }
  Q := (Dx Div 64) * (Dx Div 64) Div ((232 * 4) * (232 * 4) Div 256) + (Dy Div 64) * (Dy Div 64) Div ((122 * 4) * (122 * 4) Div 256);
  Qo := (Dx Div 64) * (Dx Div 64) Div ((268 * 4) * (268 * 4) Div 256) + (Dy Div 64) * (Dy Div 64) Div ((156 * 4) * (156 * 4) Div 256);
  N := FoNoise(Rx Div 3, Ry Div 3) - 128;
  { lumiere du feu (point lumineux vers 320, 300) }
  Fx := (Rx - 320 * 256) Div 256; Fy := (Ry - 300 * 256) Div 256;
  D := Fx * Fx + Fy * Fy * 2;
  Lf := 256 * 26000 Div (26000 + D);                              { 0..256 }
  If ((Dy >= 0) And (Abs(Dx) < 232 * 256) And (Ry < 412 * 256)) Or ((Dy < 0) And (Q < 256)) Then
  Begin
    { --- interieur du foyer --- }
    { fond (mur du fond) : rectangle 172..468, voute 150 x 96 }
    Cy := 196 * 256;
    Kd := 0;
    If Ry < 342 * 256 Then
    Begin
      T := (Rx - 320 * 256) Div 64; S := (Ry - Cy) Div 64;
      If ((Ry >= Cy) And (Abs(Rx - 320 * 256) < 148 * 256)) Or
         ((Ry < Cy) And (T * T Div ((148 * 4) * (148 * 4) Div 256) + S * S Div ((100 * 4) * (100 * 4) Div 256) < 256)) Then
        Kd := 1
      Else Kd := 2;
    End
    Else Kd := 3;
    If Kd = 1 Then
    Begin
      FoBrick(Rx, Ry - 3 * 256, 30, 11, 2);
      Br := FoBrId;
    End
    Else If Kd = 2 Then
    Begin
      { parois et plafond : briques en perspective vers le point (320, 270) }
      T := Abs(Rx - 320 * 256) Div 256;
      S := 256 + (232 - T) * 2;                                { echelle }
      If S < 256 Then S := 256;
      FoBrick(Rx * 256 Div S + 9000, (Ry - 270 * 256) * 300 Div S, 30, 12, 2);
      Br := FoBrId;
    End
    Else
    Begin
      { sol : cendre et briques refractaires }
      FoBrick(Rx + 5000, (Ry - 342 * 256) * 3, 34, 30, 3);
      Br := FoBrId;
    End;
    { brique refractaire noircie de suie }
    Ar := 92 + (Br - 128) Div 6 + N Div 10; Ag := 58 + (Br - 128) Div 8 + N Div 14; Ab := 42 + (Br - 128) Div 10 + N Div 16;
    If FoBrJ < 256 Then
    Begin
      Ar := (Ar * FoBrJ + 62 * (256 - FoBrJ)) Div 256;
      Ag := (Ag * FoBrJ + 52 * (256 - FoBrJ)) Div 256;
      Ab := (Ab * FoBrJ + 44 * (256 - FoBrJ)) Div 256;
    End;
    Soot := FoFbm(Rx Div 40, Ry Div 26);
    Soot := 40 + Soot Div 2 + (320 - Ry Div 256) Div 3;   { plus de suie en haut }
    If Soot > 256 Then Soot := 256;
    Soot := 256 - Soot;
    If Soot < 40 Then Soot := 40;
    If Kd = 3 Then
    Begin
      { cendre grise sur le sol }
      T := FoFbm(Rx Div 12, Ry Div 6);
      Ar := (Ar * (256 - T) + 120 * T) Div 256; Ag := (Ag * (256 - T) + 112 * T) Div 256; Ab := (Ab * (256 - T) + 104 * T) Div 256;
      Soot := 200;
    End;
    Ar := Ar * Soot Div 256; Ag := Ag * Soot Div 256; Ab := Ab * Soot Div 256;
    { lumiere : surtout celle du feu }
    Lt := 20 + Lf * 380 Div 256;
    R := Ar * Lt * 300 Div 65536; G := Ag * Lt * 210 Div 65536; B := Ab * Lt * 150 Div 65536;
    { rebord interieur (epaisseur du mur) : bande plus claire pres de l'ouverture }
    T := 232 * 256 - Abs(Dx);
    If (Dy >= 0) And (T < 18 * 256) Then
    Begin
      S := 256 - T Div 18;                                     { 256 au bord }
      FoBrick(Rx * 4, Ry, 30, 14, 2);
      Ar := 196 + (FoBrId - 128) Div 6; Ag := 150 + (FoBrId - 128) Div 7; Ab := 100 + (FoBrId - 128) Div 8;
      If FoBrJ < 256 Then
      Begin
        Ar := (Ar * FoBrJ + 150 * (256 - FoBrJ)) Div 256; Ag := (Ag * FoBrJ + 134 * (256 - FoBrJ)) Div 256;
        Ab := (Ab * FoBrJ + 112 * (256 - FoBrJ)) Div 256;
      End;
      Lt := 60 + Lf * 300 Div 256;
      Ar := Ar * Lt * 280 Div 65536; Ag := Ag * Lt * 205 Div 65536; Ab := Ab * Lt * 150 Div 65536;
      S := S * S Div 256;
      R := (R * (256 - S) + Ar * S) Div 256; G := (G * (256 - S) + Ag * S) Div 256; B := (B * (256 - S) + Ab * S) Div 256;
    End
    Else If (Dy < 0) And (Q > 210) Then
    Begin
      S := (Q - 210) * 256 Div 46;
      If S > 256 Then S := 256;
      Ang := FoAtan2(Dy, Dx);
      FoBrick(Ang * 256 * 3, Q * 256, 9, 40, 1);
      Ar := 190 + (FoBrId - 128) Div 6; Ag := 146 + (FoBrId - 128) Div 7; Ab := 98 + (FoBrId - 128) Div 8;
      Lt := 50 + Lf * 280 Div 256;
      Ar := Ar * Lt * 280 Div 65536; Ag := Ag * Lt * 205 Div 65536; Ab := Ab * Lt * 150 Div 65536;
      S := S * S Div 256;
      R := (R * (256 - S) + Ar * S) Div 256; G := (G * (256 - S) + Ag * S) Div 256; B := (B * (256 - S) + Ab * S) Div 256;
    End;
    Exit;
  End;
  If Ry >= 412 * 256 Then
  Begin
    { --- atre : dalle de pierre, bord avant --- }
    T := FoFbm(Rx Div 20, Ry Div 9);
    Ar := 150 + (T - 128) Div 5 + N Div 8; Ag := 132 + (T - 128) Div 5 + N Div 9; Ab := 112 + (T - 128) Div 6 + N Div 10;
    If Ry < 418 * 256 Then
    Begin
      Ar := Ar * 70 Div 100; Ag := Ag * 70 Div 100; Ab := Ab * 70 Div 100;
    End
    Else If Ry > 452 * 256 Then
    Begin
      { face avant de la dalle, dans l'ombre }
      Ar := Ar * 55 Div 100; Ag := Ag * 55 Div 100; Ab := Ab * 55 Div 100;
      If Ry > 456 * 256 Then
      Begin
        Ar := 46 + N Div 12; Ag := 34 + N Div 14; Ab := 26 + N Div 16;   { plancher sombre }
      End;
    End;
    Lt := 110 + Lf * 260 Div 256;
    R := Ar * Lt * 270 Div 65536; G := Ag * Lt * 215 Div 65536; B := Ab * Lt * 170 Div 65536;
    Exit;
  End;
  { --- facade --- }
  If (Dy < 0) And (Qo < 256) Then
  Begin
    { claveaux de la voute, rayonnants }
    Ang := FoAtan2(Dy, Dx);
    FoBrick(Ang * 256 * 3 + 64, (Q - 256) * 256 * 2, 9, 1000, 2);
    { joint aussi entre la voute et les rangs }
    If Q < 262 Then FoBrJ := FoBrJ * (Q - 256) Div 6;
    If Qo > 244 Then FoBrJ := FoBrJ * (256 - Qo) Div 12;
    Br := FoBrId;
  End
  Else
  Begin
    FoBrick(Rx, Ry + 6 * 256, 44, 15, 2);
    Br := FoBrId;
  End;
  { brique claire couleur sable / ocre, grain }
  T := FoNoise(Rx Div 2 + Br * 97, Ry Div 2) - 128;
  Ar := 202 + (Br - 128) Div 4 + T Div 8 + N Div 10;
  Ag := 160 + (Br - 128) Div 5 + T Div 9 + N Div 11;
  Ab := 108 + (Br - 128) Div 6 + T Div 10 + N Div 12;
  If (Br And 15) = 3 Then
  Begin
    Ar := Ar - 30; Ag := Ag - 30; Ab := Ab - 24;           { quelques briques plus sombres }
  End;
  { arete : biseau eclaire en haut, ombre en bas }
  If FoBrV < 22 Then
  Begin
    Ar := Ar + 10; Ag := Ag + 8; Ab := Ab + 6;
  End
  Else If FoBrV > 232 Then
  Begin
    Ar := Ar - 22; Ag := Ag - 20; Ab := Ab - 16;
  End;
  If FoBrJ < 256 Then
  Begin
    Ar := (Ar * FoBrJ + (168 + N Div 8) * (256 - FoBrJ)) Div 256;
    Ag := (Ag * FoBrJ + (156 + N Div 8) * (256 - FoBrJ)) Div 256;
    Ab := (Ab * FoBrJ + (138 + N Div 8) * (256 - FoBrJ)) Div 256;
  End;
  { suie au-dessus de la voute }
  If (Dy < 0) And (Qo < 400) And (Qo >= 256) Then
  Begin
    S := 256 - (Qo - 256) * 256 Div 144;
    S := S * (FoFbm(Rx Div 30, Ry Div 30) + 64) Div 384;
    Ar := Ar * (256 - S) Div 256; Ag := Ag * (256 - S) Div 256; Ab := Ab * (256 - S) Div 256;
  End;
  { lumiere : piece tamisee + reflet chaud du feu pres de l'ouverture }
  Dx := (Rx - 320 * 256) Div 256; Dy := (Ry - 260 * 256) Div 256;
  D := Dx * Dx + Dy * Dy;
  Lf := 256 * 40000 Div (40000 + D);
  Lt := 118 + Lf * 110 Div 256;
  R := Ar * Lt * (256 + Lf Div 3) Div 65536; G := Ag * Lt * (232 + Lf Div 8) Div 65536; B := Ab * Lt * (200 - Lf Div 8) Div 65536;
End;

{ buche : rend la couleur, la couverture (0..256), les braises et la visibilite du feu }
Var FoLR, FoLG, FoLB, FoLA, FoLE, FoLO : LongInt;

{ cellules (Worley) etirees : Px, Py en 1/256, cases de Cw x Ch points ;
  rend FoCeE (distance au joint, 1/256 de case) et FoCeId (teinte 0..255) }
Var FoCeE, FoCeId : LongInt;

Procedure FoCell(Px, Py, Cw, Ch, Sd : LongInt);
Var Gx, Gy, I, J, Hx, Hy, D, D1, D2, Qx, Qy : LongInt;
Begin
  Px := Px Div Cw; Py := Py Div Ch;                           { 1/256 de case }
  Gx := Px Shr 8; Gy := Py Shr 8;
  If Px < 0 Then Gx := -((-Px + 255) Shr 8);
  If Py < 0 Then Gy := -((-Py + 255) Shr 8);
  D1 := $7FFFFFFF; D2 := $7FFFFFFF; FoCeId := 0;
  For J := -1 To 1 Do
    For I := -1 To 1 Do
    Begin
      Hx := (Gx + I) * 256 + 40 + FoHash(Gx + I + Sd, Gy + J) * 176 Div 256;
      Hy := (Gy + J) * 256 + 40 + FoHash(Gx + I + 101, Gy + J + Sd) * 176 Div 256;
      Qx := Px - Hx; Qy := Py - Hy;
      D := Qx * Qx + Qy * Qy;
      If D < D1 Then
      Begin
        D2 := D1; D1 := D; FoCeId := FoHash(Gx + I + 7 + Sd, Gy + J + 3);
      End
      Else If D < D2 Then D2 := D;
    End;
  FoCeE := FoSqrt(D2) - FoSqrt(D1);
End;

Procedure FoLogPix(Const L : TFoLog; Rx, Ry : LongInt);
Var Dx, Dy, Ux, Uy, Len, T, D, S, As0, Nz, Rr, A, Fc, Rho, Ang, Ar, Ag, Ab, C, Cr, N, Lf, La, E, Ex, Ey, Ap, Pe : LongInt;
    Face : Boolean;
Begin
  FoLA := 0; FoLE := 0;
  { Rx, Ry en 1/256 de point de reference }
  Dx := L.X2 - L.X1; Dy := L.Y2 - L.Y1;
  Len := FoSqrt(Dx * Dx + Dy * Dy);
  Ux := Dx * 256 Div Len; Uy := Dy * 256 Div Len;
  Ex := Rx - L.X1 * 256; Ey := Ry - L.Y1 * 256;
  T := (Ex Div 16 * Ux + Ey Div 16 * Uy) Div 16;            { 1/256 de point, le long de la buche }
  D := (-(Ex Div 16) * Uy + (Ey Div 16) * Ux) Div 16;       { en travers (+ : dessous) }
  Rr := L.R * 256;
  Fc := Rr * 46 Div 100;                                      { demi-largeur des bouts }
  Pe := 65536 * 256 Div FoKx;                                 { un point de l'image, en 1/256 de point de reference }
  Face := False;
  A := 0; Rho := 0;
  { bouts : ellipses }
  If T < Fc Then
  Begin
    S := (T Div 64) * (T Div 64) * 256 Div ((Fc Div 64) * (Fc Div 64)) + (D Div 64) * (D Div 64) * 256 Div ((Rr Div 64) * (Rr Div 64));
    If S <= 256 Then
    Begin
      If L.Face1 <> 0 Then
      Begin
        Face := True; Rho := S; A := 256;
        If S > 244 Then A := (256 - S) * 21;
      End
      Else If T < 0 Then
      Begin
        A := 256;
        If S > 236 Then A := (256 - S) * 12;
      End;
    End
    Else If T < 0 Then Exit;
  End;
  If (Not Face) And (T > Len * 256 - Fc) Then
  Begin
    E := T - Len * 256;
    S := (E Div 64) * (E Div 64) * 256 Div ((Fc Div 64) * (Fc Div 64)) + (D Div 64) * (D Div 64) * 256 Div ((Rr Div 64) * (Rr Div 64));
    If S <= 256 Then
    Begin
      If L.Face2 <> 0 Then
      Begin
        Face := True; Rho := S; A := 256;
        If S > 244 Then A := (256 - S) * 21;
      End
      Else If E > 0 Then
      Begin
        A := 256;
        If S > 236 Then A := (256 - S) * 12;
      End;
    End
    Else If E > 0 Then Exit;
  End;
  If Not Face Then
  Begin
    If Abs(D) >= Rr Then Exit;
    E := (Rr - Abs(D)) * 256 Div Pe;                          { bord adouci sur un point }
    If E > 256 Then E := 256;
    If (A = 0) Or (E < A) Then A := E;
  End;
  If A <= 0 Then Exit;
  S := D * 256 Div Rr;                                        { -256 (dessus) .. 256 (dessous) }
  If S > 256 Then S := 256 Else If S < -256 Then S := -256;
  Nz := FoCirc[Abs(S)];
  As0 := FoAsin[Abs(S)];
  If S < 0 Then As0 := -As0;
  If Face Then
  Begin
    { bout coupe : bois clair, cernes, fentes rayonnantes, ecorce autour }
    Rho := FoSqrt(Rho * 256);                                 { 0..256 }
    If T > Fc Then Ex := T - Len * 256 Else Ex := T;
    Ang := FoAtan2(D, Ex * Rr Div Fc);
    N := FoNoise(Ang * 3 + L.Seed * 50, Rho * 2) - 128;
    C := (Rho * 11 + N * 2) And 255;                          { cernes }
    If C > 127 Then C := 255 - C;
    Ar := 214 - C Div 4 + N Div 10; Ag := 172 - C Div 4 + N Div 12; Ab := 118 - C Div 5 + N Div 14;
    If Rho < 22 Then
    Begin
      Ar := Ar - 40; Ag := Ag - 40; Ab := Ab - 30;          { coeur }
    End;
    Cr := FoRidge(Ang * 5 + L.Seed * 91, 200 + L.Seed * 30);
    If (Cr < 14) And (Rho > 18) And (Rho < 225) Then
    Begin
      Ar := Ar * 2 Div 5; Ag := Ag * 2 Div 5; Ab := Ab * 2 Div 5;
    End;
    If Rho > 228 Then
    Begin
      Ar := 72 + N Div 6; Ag := 54 + N Div 7; Ab := 40 + N Div 8;    { ecorce }
    End
    Else If Rho > 208 Then
    Begin
      Ar := Ar * 80 Div 100; Ag := Ag * 72 Div 100; Ab := Ab * 64 Div 100;   { aubier plus sombre }
    End;
    { le haut du bout noircit }
    C := (-D) * 256 Div Rr - 90 + N;
    If C > 0 Then
    Begin
      C := C * 2;
      If C > 230 Then C := 230;
      Ar := (Ar * (256 - C) + 28 * C) Div 256; Ag := (Ag * (256 - C) + 22 * C) Div 256; Ab := (Ab * (256 - C) + 18 * C) Div 256;
    End;
    Lf := 150 + (-S) * 40 Div 256;
    FoLR := Ar * Lf * 270 Div 65536; FoLG := Ag * Lf * 222 Div 65536; FoLB := Ab * Lf * 178 Div 65536;
    FoLA := A; FoLE := 0; FoLO := 20;
    Exit;
  End;
  { position sur l'ecorce : T le long, Ap autour (longueur d'arc) }
  Ap := As0 * L.R * 402 Div 256;
  { ecorce en plaques allongees, fissures sombres }
  FoCell(T + L.Seed * 9000 + (FoNoise(T Div 24, Ap Div 10) - 128) * 40, Ap + L.Seed * 3000 + (FoNoise(T Div 30 + 500, Ap Div 8) - 128) * 14, 52, 7, L.Seed);
  N := FoNoise(T Div 40 + L.Seed * 1000, Ap Div 12) - 128;
  If L.Bark = 0 Then
  Begin
    Ar := 172 + (FoCeId - 128) Div 5 + N Div 4; Ag := 156 + (FoCeId - 128) Div 5 + N Div 4; Ab := 128 + (FoCeId - 128) Div 6 + N Div 5;
    If FoCeId > 190 Then
    Begin
      Ar := (Ar + 112) Div 2; Ag := (Ag + 80) Div 2; Ab := (Ab + 56) Div 2;           { plaques brunes }
    End;
  End
  Else
  Begin
    Ar := 98 + (FoCeId - 128) Div 6 + N Div 5; Ag := 72 + (FoCeId - 128) Div 7 + N Div 6; Ab := 52 + (FoCeId - 128) Div 8 + N Div 7;
  End;
  If FoCeE < 46 Then
  Begin
    C := 60 + FoCeE * 4;                                      { fissure }
    Ar := Ar * C Div 256; Ag := Ag * C Div 256; Ab := Ab * C Div 256;
  End;
  { carbonisation : surtout le dessus, par taches }
  C := L.Chr0 + (-S) * 100 Div 256 + (FoFbm(T Div 36 + 4000, Ap Div 20 + L.Seed * 13) - 128) * 3 Div 2;
  If C < 0 Then C := 0 Else If C > 256 Then C := 256;
  E := 0;
  If C > 0 Then
  Begin
    { charbon en ecailles (peau de crocodile), fentes rougeoyantes }
    FoCell(T + 5000 + L.Seed * 777, Ap + 9000, 10, 7, L.Seed + 40);
    N := FoCeId;
    Cr := 24 + N Div 14;
    If N > 225 Then Cr := Cr + (N - 225) * 2;                 { ecailles de cendre grise }
    Ar := (Ar * (256 - C) + Cr * C) Div 256;
    Ag := (Ag * (256 - C) + (Cr * 92 Div 100) * C) Div 256;
    Ab := (Ab * (256 - C) + (Cr * 86 Div 100) * C) Div 256;
    If FoCeE < 28 Then
    Begin
      E := (28 - FoCeE) * 9 * C Div 256;
      E := E * (90 + (S + 256) * 166 Div 512) Div 256;       { plus vif dessous }
      Ar := Ar * FoCeE Div 28; Ag := Ag * FoCeE Div 28; Ab := Ab * FoCeE Div 28;
    End;
    E := E + C * (S + 256) Div 3000;                          { lueur douce du dessous }
  End;
  { lumiere : feu derriere et dessus (bord eclaire), ambiance devant }
  Lf := -S;
  If Lf < 0 Then Lf := 0;
  Lf := 30 + Lf * Lf * 300 Div 65536;
  La := L.Occ0 Shr 8;                                         { inutilise }
  La := Nz * L.Amb Div 256;
  FoLR := Ar * (Lf * 300 Div 256 + La) Div 256;
  FoLG := Ag * (Lf * 200 Div 256 + La * 15 Div 16) Div 256;
  FoLB := Ab * (Lf * 130 Div 256 + La * 13 Div 16) Div 256;
  { ombre au contact du dessous }
  If S > 140 Then
  Begin
    C := 256 - (S - 140) * 200 Div 116;
    FoLR := FoLR * C Div 256; FoLG := FoLG * C Div 256; FoLB := FoLB * C Div 256;
  End;
  If E > 255 Then E := 255;
  FoLA := A; FoLE := E;
  FoLO := L.Occ0 + (-S) * L.Occ0 Div 400;                     { le feu passe surtout devant le dessus }
  If FoLO > 255 Then FoLO := 255 Else If FoLO < 0 Then FoLO := 0;
End;

{ boite d'une buche en points }
Procedure FoLogBox(Const L : TFoLog; Var X0, Y0, X1, Y1 : LongInt);
Var A, B, M : LongInt;
Begin
  A := L.X1; B := L.X2;
  If B < A Then
  Begin
    A := L.X2; B := L.X1;
  End;
  M := L.R + 2;
  X0 := (A - M) * 65536 Div FoKx - 1; X1 := (B + M) * 65536 Div FoKx + 1;
  A := L.Y1; B := L.Y2;
  If B < A Then
  Begin
    A := L.Y2; B := L.Y1;
  End;
  Y0 := (A - M) * 65536 Div FoKy - 1; Y1 := (B + M) * 65536 Div FoKy + 1;
  If X0 < 0 Then X0 := 0;
  If Y0 < 0 Then Y0 := 0;
  If X1 > FoW - 1 Then X1 := FoW - 1;
  If Y1 > FoH - 1 Then Y1 := FoH - 1;
End;

Procedure FoDrawLog(Ix : LongInt; ToSprite : Boolean);
Var X, Y, X0, Y0, X1, Y1, Z, O, A : LongInt;
Begin
  FoLogBox(FoLogs[Ix], X0, Y0, X1, Y1);
  If ToSprite Then
  Begin
    FoMX0 := X0; FoMY0 := Y0; FoMW := X1 - X0 + 1; FoMH := Y1 - Y0 + 1;
    If FoMW * FoMH > 0 Then
    Begin
      FillChar(FoMA^, FoMW * FoMH, 0);
      FillChar(FoMEmb^, FoMW * FoMH, 0);
    End;
  End;
  For Y := Y0 To Y1 Do
    For X := X0 To X1 Do
    Begin
      FoLogPix(FoLogs[Ix], X * FoKx Div 256 + FoKx Div 512, Y * FoKy Div 256 + FoKy Div 512);
      If FoLA > 0 Then
      Begin
        If ToSprite Then
        Begin
          O := (Y - Y0) * FoMW + X - X0;
          A := FoLA; If A > 255 Then A := 255;
          FoMA^[O] := A;
          FoMCol^[O * 3] := FoClampI(FoLB, 0, 255); FoMCol^[O * 3 + 1] := FoClampI(FoLG, 0, 255);
          FoMCol^[O * 3 + 2] := FoClampI(FoLR, 0, 255);
          FoMOcc^[O] := FoLO; FoMEmb^[O] := FoLE;
        End
        Else
        Begin
          FoPut(X, Y, FoLR, FoLG, FoLB, FoLA);
          Z := FoZone(X, Y);
          If Z >= 0 Then
          Begin
            A := FoLA; If A > 256 Then A := 256;
            FoOcc^[Z] := (FoOcc^[Z] * (256 - A) + FoLO * A) Shr 8;
            FoEmb^[Z] := (FoEmb^[Z] * (256 - A) + FoLE * A) Shr 8;
            If Ix = 2 Then FoFront^[Z] := FoClampI(A, 0, 255);
          End;
        End;
      End;
    End;
End;

{ lit de braises : morceaux de charbon (cellules), joints sombres }
Procedure FoDrawBed(Cx, Cy, Rx, Ry, Hot : LongInt);
Var X, Y, X0, Y0, X1, Y1, Px, Py, Gx, Gy, I, J, Hx, Hy, D, D1, D2, Id, Q, Z, Ar, Ag, Ab, E, A, Qx, Qy, Ash : LongInt;
Begin
  X0 := (Cx - Rx) * 65536 Div FoKx; X1 := (Cx + Rx) * 65536 Div FoKx;
  Y0 := (Cy - Ry) * 65536 Div FoKy; Y1 := (Cy + Ry) * 65536 Div FoKy;
  If X0 < 0 Then X0 := 0;
  If Y0 < 0 Then Y0 := 0;
  If X1 > FoW - 1 Then X1 := FoW - 1;
  If Y1 > FoH - 1 Then Y1 := FoH - 1;
  For Y := Y0 To Y1 Do
    For X := X0 To X1 Do
    Begin
      Px := X * FoKx Div 256; Py := Y * FoKy Div 256;          { 1/256 de point de reference }
      Qx := (Px - Cx * 256) Div Rx; Qy := (Py - Cy * 256) Div Ry;
      Q := (Qx * Qx + Qy * Qy) Div 256;                        { 0..256 au bord }
      If Q < 256 Then
      Begin
        { cellules de 11 x 7 points : distance au germe le plus proche et au suivant }
        Gx := Px Div (11 * 256); Gy := Py Div (7 * 256);
        D1 := $7FFFFFFF; D2 := $7FFFFFFF; Id := 0;
        For J := -1 To 1 Do
          For I := -1 To 1 Do
          Begin
            Hx := (Gx + I) * 11 * 256 + FoHash(Gx + I, Gy + J) * 11;
            Hy := (Gy + J) * 7 * 256 + FoHash(Gx + I + 101, Gy + J + 37) * 7;
            D := ((Px - Hx) Div 16) * ((Px - Hx) Div 16) + ((Py - Hy) Div 16) * ((Py - Hy) Div 16) * 2;
            If D < D1 Then
            Begin
              D2 := D1; D1 := D; Id := FoHash(Gx + I + 7, Gy + J + 3);
            End
            Else If D < D2 Then D2 := D;
          End;
        D := FoSqrt(D2) - FoSqrt(D1);                         { 1/16 de point : distance au joint }
        A := 256 - Q * Q Div 256;                              { bord du lit adouci }
        If Q > 200 Then A := A * (256 - Q) Div 56;
        { braise : coeur incandescent, croute grise ou noire }
        E := Hot * (60 + Id) Div 316;
        If D < 24 Then E := E * D Div 24;
        Ash := FoNoise(Px Div 300 + Id * 9, Py Div 300);
        Ar := 30 + Id Div 12; Ag := 24 + Id Div 14; Ab := 20 + Id Div 16;
        If Ash > 190 Then
        Begin
          Ar := Ar + (Ash - 190) * 2; Ag := Ag + (Ash - 190) * 2; Ab := Ab + (Ash - 190) * 2;   { cendre blanche }
          E := E Div 2;
        End;
        If D < 10 Then
        Begin
          Ar := Ar Div 2; Ag := Ag Div 2; Ab := Ab Div 2;
        End;
        E := E * A Div 256;
        FoPut(X, Y, Ar, Ag, Ab, A);
        Z := FoZone(X, Y);
        If Z >= 0 Then
          If E > FoEmb^[Z] Then FoEmb^[Z] := FoClampI(E, 0, 255);
      End;
    End;
End;

Procedure FoSetLogs;
Begin
  { buche du fond (charbonneuse) }
  FoLogs[0].X1 := 180; FoLogs[0].Y1 := 318; FoLogs[0].X2 := 472; FoLogs[0].Y2 := 308; FoLogs[0].R := 27;
  FoLogs[0].Chr0 := 170; FoLogs[0].Occ0 := 150; FoLogs[0].Bark := 1; FoLogs[0].Face1 := 0; FoLogs[0].Face2 := 0;
  FoLogs[0].Seed := 3; FoLogs[0].Amb := 40; FoLogs[0].Occ0 := 40;
  { buche du milieu (sur les deux autres ; peut s'affaisser) }
  FoLogs[1].X1 := 232; FoLogs[1].Y1 := 330; FoLogs[1].X2 := 444; FoLogs[1].Y2 := 302; FoLogs[1].R := 22;
  FoLogs[1].Chr0 := 140; FoLogs[1].Occ0 := 115; FoLogs[1].Bark := 1; FoLogs[1].Face1 := 0; FoLogs[1].Face2 := 1;
  FoLogs[1].Seed := 7; FoLogs[1].Amb := 60; FoLogs[1].Occ0 := 22;
  { buche avant : ecorce claire, bout coupe visible a gauche }
  FoLogs[2].X1 := 150; FoLogs[2].Y1 := 374; FoLogs[2].X2 := 506; FoLogs[2].Y2 := 362; FoLogs[2].R := 31;
  FoLogs[2].Chr0 := -40; FoLogs[2].Occ0 := 56; FoLogs[2].Bark := 0; FoLogs[2].Face1 := 1; FoLogs[2].Face2 := 0;
  FoLogs[2].Seed := 11; FoLogs[2].Amb := 130; FoLogs[2].Occ0 := 14;
End;

{ prepare la scene pour une image de W x H points }
Function FoPrepare(W, H, Dither : LongInt) : Boolean;
Var X, Y, R, G, B, O, Need, Sc, Zs : LongInt;
Begin
  FoPrepare := False;
  If Not FoInit Then FoTables;
  If (Dither <> 0) And Not FoDitOk Then FoInitDither;
  Sc := 1;
  If W * H > 520000 Then Sc := 2;
  FoFreeMem;
  FoSc := Sc; FoDither := Dither;
  FoW := W Div Sc; FoH := H Div Sc;
  If (FoW < 16) Or (FoH < 16) Then Exit;
  FoKx := 640 * 65536 Div FoW; FoKy := 480 * 65536 Div FoH;
  FoZX0 := FoRX0 * 65536 Div FoKx; FoZY0 := FoRY0 * 65536 Div FoKy;
  FoZW := FoRX1 * 65536 Div FoKx - FoZX0; FoZH := FoRY1 * 65536 Div FoKy - FoZY0;
  If FoZX0 + FoZW > FoW Then FoZW := FoW - FoZX0;
  If FoZY0 + FoZH > FoH Then FoZH := FoH - FoZY0;
  Zs := FoZW * FoZH;
  Need := FoW * FoH * 3 + Zs * 3 + (FoW * FoH Div 2) * 6 + 64;
  If Sc > 1 Then Need := Need + FoW * FoH * 3;
  FoBase := FoGetMem(Need);
  If FoBase = Nil Then Exit;
  FoOcc := PBytes(LongInt(FoBase) + FoW * FoH * 3);
  FoEmb := PBytes(LongInt(FoOcc) + Zs);
  FoFront := PBytes(LongInt(FoEmb) + Zs);
  FoMCol := PBytes(LongInt(FoFront) + Zs);
  FoMA := PBytes(LongInt(FoMCol) + (FoW * FoH Div 2) * 3);
  FoMOcc := PBytes(LongInt(FoMA) + (FoW * FoH Div 2));
  FoMEmb := PBytes(LongInt(FoMOcc) + (FoW * FoH Div 2));
  If Sc > 1 Then FoTmp := PBytes(LongInt(FoMEmb) + (FoW * FoH Div 2) + 16) Else FoTmp := Nil;
  For Y := 0 To FoH - 1 Do
  Begin
    O := Y * FoW * 3;
    For X := 0 To FoW - 1 Do
    Begin
      FoBackPix(X, Y, R, G, B);
      FoBase^[O] := FoClampI(B, 0, 255); FoBase^[O + 1] := FoClampI(G, 0, 255); FoBase^[O + 2] := FoClampI(R, 0, 255);
      O := O + 3;
    End;
  End;
  FillChar(FoOcc^, Zs, 255);
  FillChar(FoEmb^, Zs, 0);
  FillChar(FoFront^, Zs, 0);
  FoSetLogs;
  FoDrawBed(322, 352, 150, 16, 255);       { braises entre les buches }
  FoDrawBed(326, 396, 212, 15, 235);       { lit de braises devant }
  FoDrawLog(0, False);
  FoDrawLog(1, True);
  FoDrawLog(2, False);
  { colonnes de la grille du feu et des braises }
  For X := 0 To FoZW - 1 Do
  Begin
    FoXI[X] := X * (FoGW - 1) * 256 Div FoZW;
    FoXW[X] := FoXI[X] And 255; FoXI[X] := FoXI[X] Shr 8;
    FoXP[X] := X * (FoPW - 1) * 256 Div FoZW;
    FoXQ[X] := FoXP[X] And 255; FoXP[X] := FoXP[X] Shr 8;
  End;
  FoPrepare := True;
End;

{ ---- animation ---- }

Procedure FoStart;
Var K : LongInt;
Begin
  If Not FoInit Then FoTables;
  FoSeed := FoSeed Xor MsNow;
  For K := 0 To FoNS - 1 Do
  Begin
    FoSU[K] := 46 + K * 164 Div (FoNS - 1) + FoRnd(10) - 5;
    FoSWd[K] := 22 + FoRnd(12);
    FoSH[K] := 120; FoSHT[K] := 150; FoSSw[K] := 0; FoSSwT[K] := 0; FoSTm[K] := 0;
  End;
  FoInt := 230; FoIntT := 240; FoIntTm := 0;
  FoScr1 := FoRnd(65536); FoScr2 := FoRnd(65536); FoScr3 := FoRnd(65536); FoScrW := FoRnd(65536); FoScrP := FoRnd(65536);
  FoDrift := 0; FoDriftT := 0;
  FillChar(FoHeat, SizeOf(FoHeat), 0);
  For K := 0 To FoMaxSp - 1 Do FoSpL[K] := 0;
  FoNextSp := 0; FoLight := 256; FoEnergy := 0;
  FoSlump := 0; FoNextSlump := 240000 + FoRnd(480000); FoFlare := 0; FoDrop := 0;
  FoLastT := MsNow; FoClock := 0;
  FoFps := 0; FoFpsN := 0; FoFpsT := MsNow;
End;

{ etat lent : langues, intensite, affaissement, etincelles }
Procedure FoStep(Dt : LongInt);
Var K, Ht, Prof, U, P : LongInt;
Begin
  FoClock := FoClock + Dt;
  For K := 0 To FoNS - 1 Do
  Begin
    FoSTm[K] := FoSTm[K] - Dt;
    If FoSTm[K] <= 0 Then
    Begin
      FoSTm[K] := 1200 + FoRnd(3500);
      U := Abs(FoSU[K] - 128);                                { centre : plus haut }
      Prof := 256 - U * U Div 70;
      If Prof < 70 Then Prof := 70;
      FoSHT[K] := (70 + FoRnd(220)) * Prof Div 256;
      If FoRnd(6) = 0 Then FoSHT[K] := FoSHT[K] * 3 Div 2;
      If FoRnd(5) = 0 Then FoSHT[K] := FoSHT[K] Div 3;
      FoSSwT[K] := FoRnd(61) - 30;
    End;
    FoSH[K] := FoSH[K] + (FoSHT[K] - FoSH[K]) * Dt Div 1400;
    FoSSw[K] := FoSSw[K] + (FoSSwT[K] - FoSSw[K]) * Dt Div 2500;
  End;
  FoIntTm := FoIntTm - Dt;
  If FoIntTm <= 0 Then
  Begin
    FoIntTm := 15000 + FoRnd(40000);
    FoIntT := 205 + FoRnd(52);
  End;
  FoInt := FoInt + (FoIntT - FoInt) * Dt Div 9000;
  FoDriftT := FoDriftT + Dt;
  If FoDriftT > 30000 Then
  Begin
    FoDriftT := 0;
    FoDrift := FoDrift + FoRnd(2000) - 1000;
  End;
  { affaissement d'une buche (toutes les 4 a 12 minutes) }
  FoNextSlump := FoNextSlump - Dt;
  If (FoSlump = 0) And (FoNextSlump <= 0) Then
  Begin
    FoSlump := 1; FoSlumpT := 0;
    FoNextSlump := 240000 + FoRnd(480000);
  End;
  If FoSlump = 1 Then
  Begin
    FoSlumpT := FoSlumpT + Dt;
    P := FoSlumpT * 256 Div 3500;                            { descente en 3,5 s }
    If P > 256 Then P := 256;
    P := FoFade[P];
    FoDropT := 6 * 256 * P Div 256;
    If FoDrop < FoDropT Then FoDrop := FoDropT;
    If (FoSlumpT > 600) And (FoSlumpT - Dt <= 600) Then
    Begin
      FoFlare := 256;
      FoInt := FoInt * 70 Div 100;
      For K := 0 To 13 Do FoNextSp := -1000;
    End;
    If FoSlumpT >= 3500 Then FoSlump := 2;
  End
  Else If FoDrop > 0 Then
  Begin
    { la buche reprend sa place, tres lentement (imperceptible) }
    FoSlumpT := FoSlumpT + Dt;
    If FoSlumpT > 60000 Then
    Begin
      FoSlumpT := FoSlumpT - 60000 + 60000 - 60000;
      FoSlumpT := 0;
      FoDrop := FoDrop - 128 * 60 Div 60;
      If FoDrop < 0 Then FoDrop := 0;
    End;
    If FoDrop = 0 Then FoSlump := 0;
  End;
  If FoFlare > 0 Then FoFlare := FoFlare - Dt * 256 Div 20000;
  If FoFlare < 0 Then FoFlare := 0;
  { etincelles : rares, plus nombreuses quand une buche s'affaisse }
  FoNextSp := FoNextSp - Dt;
  While FoNextSp <= 0 Do
  Begin
    If FoSlump = 1 Then FoNextSp := FoNextSp + 60 + FoRnd(120)
    Else FoNextSp := FoNextSp + 900 + FoRnd(4000);
    For K := 0 To FoMaxSp - 1 Do
      If FoSpL[K] <= 0 Then
      Begin
        FoSpX[K] := (230 + FoRnd(190)) * 256;
        FoSpY[K] := (300 + FoRnd(30)) * 256;
        FoSpVX[K] := FoRnd(41) - 20;
        FoSpVY[K] := -(40 + FoRnd(70));
        FoSpL0[K] := 900 + FoRnd(1800);
        FoSpL[K] := FoSpL0[K];
        Break;
      End;
  End;
  For K := 0 To FoMaxSp - 1 Do
    If FoSpL[K] > 0 Then
    Begin
      FoSpL[K] := FoSpL[K] - Dt;
      FoSpX[K] := FoSpX[K] + FoSpVX[K] * Dt * 256 Div 1000 + (FoNoise(FoSpY[K] Div 16, K * 300) - 128) * Dt Div 40;
      FoSpY[K] := FoSpY[K] + FoSpVY[K] * Dt * 256 Div 1000;
      FoSpVY[K] := FoSpVY[K] - Dt Div 60;                    { l'air chaud les accelere un peu }
      If FoSpY[K] < 20 * 256 Then FoSpL[K] := 0;
    End;
  { defilement du bruit (modulo 256 cases : pas de debordement apres des heures) }
  FoScr1 := (FoScr1 + Dt * 230 Div 1000) And $FFFF;
  FoScr2 := (FoScr2 + Dt * 390 Div 1000) And $FFFF;
  FoScr3 := (FoScr3 + Dt * 610 Div 1000) And $FFFF;
  FoScrW := (FoScrW + Dt * 160 Div 1000) And $FFFF;
  FoScrP := (FoScrP + Dt * 40 Div 1000) And $FFFF;
  Ht := 0;
End;

{ grille du feu }
Procedure FoFlames;
Var I, J, V, U, E, K, G, Dx, Wd, Ek, Fr, N, H, Vb, Er, Ci, Sum, Hx, O, Xs, Rise, Ws : LongInt;
    Cen : Array[0..FoNS - 1] Of LongInt;
Begin
  Vb := 62;
  Sum := 0;
  For J := 0 To FoGH - 1 Do
  Begin
    V := (FoGH - 1 - J) * 256 Div (FoGH - 1);
    { ondulation laterale qui monte avec la flamme }
    FoWarp[J] := (FoNoise(V * 2 + 7777, FoScrW) - 128) * (V - Vb + 30) Div 400;
    If V < Vb Then FoWarp[J] := 0;
    Rise := V - Vb;
    If Rise < 0 Then Rise := 0;
    For K := 0 To FoNS - 1 Do Cen[K] := FoSU[K] + FoSSw[K] * Rise Div 256 + FoWarp[J];
    O := J * FoGW;
    For I := 0 To FoGW - 1 Do
    Begin
      U := I * 256 Div (FoGW - 1);
      { enveloppe : la plus haute des langues a cette colonne ; une langue
        s'amincit en montant (pointe) }
      E := 0;
      For K := 0 To FoNS - 1 Do
      Begin
        Ws := FoSWd[K] * (256 - Rise * 150 Div (FoSH[K] + 1)) Div 256;
        If Ws < FoSWd[K] Div 4 Then Ws := FoSWd[K] Div 4;
        Dx := Abs(U - Cen[K]) * 256 Div Ws;
        If Dx < 256 Then
        Begin
          Ek := FoSH[K] * FoGauss[Dx] Div 256;
          If Ek > E Then E := Ek;
        End;
      End;
      { grandes variations lentes de la silhouette }
      E := E * (150 + FoNoise(U * 5 + FoDrift, FoScrW * 2 + 40000) * 3 Div 4) Div 256;
      E := E * FoInt Div 256 + Vb;
      H := 0;
      If (E > Vb + 2) And (V < E + 30) And (V > 26) Then
      Begin
        Fr := (E - V) * 256 Div (E - Vb);
        If Fr > 256 Then Fr := 256;
        Xs := U * 7 + FoDrift + FoWarp[J] * 3;
        N := (FoNoise(Xs, V * 4 - FoScr1) * 4 + FoNoise(Xs * 2 + 1000, V * 7 - FoScr2) * 2 +
              FoNoise(Xs * 4 + 3000, V * 13 - FoScr3)) Div 7;
        Er := 46 + Rise * 3 Div 2;
        H := Fr * 420 Div 256 - (N - 84) * Er Div 40;
        If V < Vb Then H := H * (V - 26) Div (Vb - 26);         { sous les buches : s'eteint vers le sol }
        If H < 0 Then H := 0 Else If H > 255 Then H := 255;
      End;
      FoHeat[O + I] := (FoHeat[O + I] * 3 + H * 5) Shr 3;
      Sum := Sum + FoHeat[O + I];
    End;
  End;
  FoEnergy := Sum Div (FoGW * FoGH);
  { flou [1 2 1] : contours doux }
  For J := 0 To FoGH - 1 Do
  Begin
    O := J * FoGW;
    For I := 0 To FoGW - 1 Do
    Begin
      If I = 0 Then Hx := FoHeat[O] * 3 + FoHeat[O + 1]
      Else If I = FoGW - 1 Then Hx := FoHeat[O + I] * 3 + FoHeat[O + I - 1]
      Else Hx := FoHeat[O + I - 1] + FoHeat[O + I] * 2 + FoHeat[O + I + 1];
      FoHeat2[O + I] := Hx;
    End;
  End;
  For J := 0 To FoGH - 1 Do
  Begin
    O := J * FoGW;
    For I := 0 To FoGW - 1 Do
    Begin
      If J = 0 Then Hx := FoHeat2[O + I] * 3 + FoHeat2[O + FoGW + I]
      Else If J = FoGH - 1 Then Hx := FoHeat2[O + I] * 3 + FoHeat2[O - FoGW + I]
      Else Hx := FoHeat2[O - FoGW + I] + FoHeat2[O + I] * 2 + FoHeat2[O + FoGW + I];
      FoHeat3[O + I] := Hx;                                   { x 16 }
    End;
  End;
  { pulsation lente des braises }
  For J := 0 To FoPH - 1 Do
    For I := 0 To FoPW - 1 Do
    Begin
      N := (FoNoise(I * 90 + FoScrP, J * 120 + 500) + FoNoise(I * 170 + 900, J * 200 - FoScrP * 2)) Div 2;
      N := 120 + (N - 128) * 3 Div 2 + FoFlare Div 3;
      If N < 40 Then N := 40 Else If N > 300 Then N := 300;
      FoPul[J * FoPW + I] := N;
    End;
  { lumiere generale (suit l'energie du feu, adoucie) }
  K := 216 + FoEnergy * 2 Div 3 + FoFlare Div 8;
  FoLight := FoLight + (K - FoLight) Div 4;
  For I := 0 To 255 Do
  Begin
    FoMulR[I] := I * FoLight Div 256;
    FoMulG[I] := I * (FoLight * 15 Div 16 + 16) Div 256;
    FoMulB[I] := I * (FoLight * 7 Div 8 + 32) Div 256;
  End;
End;

{ image du feu dans Dst (BGR, rangees de bas en haut, W x H de la scene) }
Procedure FoCompose(Dst : PBytes);
Var X, Y, O, D, Gy, Gw, Py, Pw, I, H, E, Z, R, G, B, Mi, Ma, MyD, Mx : LongInt;
    Src : PBytes;
Begin
  MyD := FoDrop * 65536 Div FoKy Div 256;                     { affaissement en points }
  For Y := 0 To FoH - 1 Do
  Begin
    O := Y * FoW * 3;
    D := (FoH - 1 - Y) * FoW * 3;
    If (Y < FoZY0) Or (Y >= FoZY0 + FoZH) Then
    Begin
      For X := 0 To FoW - 1 Do
      Begin
        Dst^[D] := FoClpB[FoMulB[FoBase^[O]]];
        Dst^[D + 1] := FoMulG[FoBase^[O + 1]];
        Dst^[D + 2] := FoMulR[FoBase^[O + 2]];
        O := O + 3; D := D + 3;
      End;
      Continue;
    End;
    { rangee de la grille du feu et des braises }
    Gy := (Y - FoZY0) * (FoGH - 1) * 256 Div FoZH;
    Gw := Gy And 255; Gy := Gy Shr 8;
    If Gy >= FoGH - 1 Then
    Begin
      Gy := FoGH - 2; Gw := 256;
    End;
    For I := 0 To FoGW - 1 Do
      FoRowH[I] := (FoHeat3[Gy * FoGW + I] * (256 - Gw) + FoHeat3[(Gy + 1) * FoGW + I] * Gw) Shr 4;   { 8.8 }
    FoRowH[FoGW] := FoRowH[FoGW - 1];
    Py := (Y - FoZY0) * (FoPH - 1) * 256 Div FoZH;
    Pw := Py And 255; Py := Py Shr 8;
    If Py >= FoPH - 1 Then
    Begin
      Py := FoPH - 2; Pw := 256;
    End;
    For I := 0 To FoPW - 1 Do
      FoRowP[I] := (FoPul[Py * FoPW + I] * (256 - Pw) + FoPul[(Py + 1) * FoPW + I] * Pw) Shr 8;
    FoRowP[FoPW] := FoRowP[FoPW - 1];
    For X := 0 To FoZX0 - 1 Do
    Begin
      Dst^[D] := FoClpB[FoMulB[FoBase^[O]]];
      Dst^[D + 1] := FoMulG[FoBase^[O + 1]];
      Dst^[D + 2] := FoMulR[FoBase^[O + 2]];
      O := O + 3; D := D + 3;
    End;
    Z := (Y - FoZY0) * FoZW;
    { buche du milieu dans cette rangee ? }
    Mi := Y - MyD - FoMY0;
    For X := 0 To FoZW - 1 Do
    Begin
      B := FoBase^[O]; G := FoBase^[O + 1]; R := FoBase^[O + 2];
      I := FoXI[X];
      H := (FoRowH[I] * (256 - FoXW[X]) + FoRowH[I + 1] * FoXW[X]) Shr 16;
      Ma := FoOcc^[Z];
      E := FoEmb^[Z];
      If (Mi >= 0) And (Mi < FoMH) Then
      Begin
        Mx := FoZX0 + X - FoMX0;
        If (Mx >= 0) And (Mx < FoMW) Then
        Begin
          I := Mi * FoMW + Mx;
          Pw := FoMA^[I];
          If Pw > 0 Then
          Begin
            Pw := Pw * (255 - FoFront^[Z]) Div 255;
            B := (B * (256 - Pw) + FoMCol^[I * 3] * Pw) Shr 8;
            G := (G * (256 - Pw) + FoMCol^[I * 3 + 1] * Pw) Shr 8;
            R := (R * (256 - Pw) + FoMCol^[I * 3 + 2] * Pw) Shr 8;
            Ma := (Ma * (256 - Pw) + FoMOcc^[I] * Pw) Shr 8;
            E := (E * (256 - Pw) + FoMEmb^[I] * Pw) Shr 8;
          End;
        End;
      End;
      H := H * Ma Shr 8;
      If E > 0 Then
      Begin
        I := FoXP[X];
        E := E * ((FoRowP[I] * (256 - FoXQ[X]) + FoRowP[I + 1] * FoXQ[X]) Shr 8) Shr 8;
        If E > 255 Then E := 255;
      End;
      Dst^[D] := FoClpB[FoMulB[B] + FoFB[H] + FoEB[E]];
      Dst^[D + 1] := FoClp[FoMulG[G] + FoFG[H] + FoEG[E]];
      Dst^[D + 2] := FoClp[FoMulR[R] + FoFR[H] + FoER[E]];
      O := O + 3; D := D + 3; Inc(Z);
    End;
    For X := FoZX0 + FoZW To FoW - 1 Do
    Begin
      Dst^[D] := FoClpB[FoMulB[FoBase^[O]]];
      Dst^[D + 1] := FoMulG[FoBase^[O + 1]];
      Dst^[D + 2] := FoMulR[FoBase^[O + 2]];
      O := O + 3; D := D + 3;
    End;
  End;
End;

{ etincelles : petits points jaunes qui montent et s'eteignent }
Procedure FoSparks(Dst : PBytes);
Var K, X, Y, D, L, R, G, B : LongInt;
Begin
  For K := 0 To FoMaxSp - 1 Do
    If FoSpL[K] > 0 Then
    Begin
      X := (FoSpX[K] Div 256) * 65536 Div FoKx; Y := (FoSpY[K] Div 256) * 65536 Div FoKy;
      If (X >= 1) And (Y >= 1) And (X < FoW - 1) And (Y < FoH - 1) Then
      Begin
        L := FoSpL[K] * 256 Div FoSpL0[K];
        R := 120 + L; G := 30 + L * 3 Div 4; B := L Div 4;
        D := ((FoH - 1 - Y) * FoW + X) * 3;
        Dst^[D] := FoClpB[Dst^[D] + B]; Dst^[D + 1] := FoClp[Dst^[D + 1] + G]; Dst^[D + 2] := FoClp[Dst^[D + 2] + R];
        If L > 120 Then
        Begin
          D := D + 3;
          Dst^[D] := FoClpB[Dst^[D] + B Div 2]; Dst^[D + 1] := FoClp[Dst^[D + 1] + G Div 2]; Dst^[D + 2] := FoClp[Dst^[D + 2] + R Div 2];
        End;
      End;
    End;
End;

{ 16 couleurs : tramage ordonne vers les couleurs du VGA. L'image BGR
  devient sur place une image de 8 bits par point (indices des 16
  couleurs du VGA, W octets par rangee) : GpiDrawBits la recopie par son
  chemin rapide des images a palette, sans chercher la couleur la plus
  proche pour chaque point. }
Procedure FoDitherImg(Dst : PBytes; W, H : LongInt);
Var X, Y, S, D, Bo : LongInt;
Begin
  S := 0; D := 0;
  For Y := 0 To H - 1 Do
  Begin
    Bo := (Y And 3) Shl 14;
    For X := 0 To W - 1 Do
    Begin
      Dst^[D] := FoDQ[Bo + ((X And 3) Shl 12) + ((Dst^[S + 2] Shr 4) Shl 8) + (Dst^[S + 1] And $F0) + (Dst^[S] Shr 4)];
      S := S + 3; Inc(D);
    End;
  End;
End;

{ une image : Dst recoit W x H (taille demandee) }
Procedure FoFrame(Dst : PBytes; W, H : LongInt);
Var T, Dt, X, Y, S, D, Sw : LongInt;
    P : PBytes;
Begin
  T := MsNow;
  Dt := T - FoLastT;
  If Dt < 0 Then Dt := 0;
  If Dt > 250 Then Dt := 250;
  FoLastT := T;
  FoStep(Dt);
  FoFlames;
  If FoSc > 1 Then P := FoTmp Else P := Dst;
  FoCompose(P);
  FoSparks(P);
  If FoSc > 1 Then
  Begin
    { agrandissement x 2 (point double) }
    Sw := FoW * 3;
    For Y := 0 To H - 1 Do
    Begin
      S := ((Y Div 2) * FoW) * 3;
      If S >= FoW * FoH * 3 Then S := (FoH - 1) * Sw;
      D := Y * W * 3;
      For X := 0 To W - 1 Do
      Begin
        If X Div 2 < FoW Then
        Begin
          Dst^[D] := P^[S + (X Div 2) * 3]; Dst^[D + 1] := P^[S + (X Div 2) * 3 + 1]; Dst^[D + 2] := P^[S + (X Div 2) * 3 + 2];
        End;
        D := D + 3;
      End;
    End;
  End;
  If FoDither <> 0 Then FoDitherImg(Dst, W, H);
  Inc(FoFrames);
  Inc(FoFpsN);
  If T - FoFpsT >= 2000 Then
  Begin
    FoFps := FoFpsN * 10000 Div (T - FoFpsT);                { dixiemes d'image par seconde }
    FoFpsN := 0; FoFpsT := T;
  End;
End;
{ ---- fin du canal 0.1 : image ---- }
{ ---- debut du canal 0.2 : donnees ---- }
{ ==================================================================== }
{ Canal 0.2 "Meteo" : villes, donnees Open-Meteo et lecture du JSON     }
{ Voir l'en-tete du programme. Les temperatures et le vent sont gardes  }
{ en dixiemes (entiers : pas de virgule flottante).                     }
{ ==================================================================== }

Const
  MeMaxC = 8;                      { villes du pays courant }
  MeMaxW = 20;                     { grandes villes du monde }
  MeDays = 5;                      { previsions : aujourd'hui et 4 jours }
  MeNone = -9999;                  { valeur absente }
  MeNP = 47;                       { pays connus (code COUNTRY=) }
  MeNV = 298;                      { villes de ces pays }
  MePC : Array[0..MeNP - 1] Of LongInt = (
    2, 1, 33, 32, 41, 49, 34, 39, 44, 351, 46, 45, 47, 358, 31, 355, 40, 7, 81, 86, 82, 785, 91, 90, 30, 48, 380, 36,
    421, 422, 386, 385, 359, 972, 880, 62, 997, 370, 60, 92, 66, 84, 353, 356, 61, 55, 52);
  MePN : Array[0..MeNP - 1] Of String[14] = (
    'Canada', #144'tats-Unis', 'France', 'Belgique', 'Suisse', 'Allemagne', 'Espagne', 'Italie', 'Royaume-Uni',
    'Portugal', 'Su'#138'de', 'Danemark', 'Norv'#138'ge', 'Finlande', 'Pays-Bas', 'Albanie', 'Roumanie', 'Russie',
    'Japon', 'Chine', 'Cor'#130'e du Sud', 'Pays arabes', 'Inde', 'Turquie', 'Gr'#138'ce', 'Pologne', 'Ukraine',
    'Hongrie', 'Tch'#130'quie', 'Slovaquie', 'Slov'#130'nie', 'Croatie', 'Bulgarie', 'Isra'#137'l', 'Bangladesh',
    'Indon'#130'sie', 'Kazakhstan', 'Lituanie', 'Malaisie', 'Pakistan', 'Tha'#139'lande', 'Vi'#136't Nam', 'Irlande',
    'Malte', 'Australie', 'Br'#130'sil', 'Mexique');
  { premiere ville de chaque pays dans MeVN (la ville principale) }
  MePF : Array[0..MeNP] Of LongInt = (
    0, 8, 16, 24, 31, 38, 46, 54, 62, 70, 77, 83, 88, 93, 98, 104, 110, 116, 124, 132, 140, 147, 155, 163, 170, 176,
    183, 189, 194, 199, 204, 208, 214, 219, 224, 229, 235, 240, 244, 250, 256, 261, 267, 272, 276, 284, 291, 298);
  MeVN : Array[0..MeNV - 1] Of String[18] = (
    'Montr'#130'al', 'Qu'#130'bec', 'Ottawa', 'Toronto', 'Halifax', 'Winnipeg', 'Calgary', 'Vancouver', 'Washington',
    'New York', 'Chicago', 'Miami', 'Houston', 'Denver', 'Los Angeles', 'Seattle', 'Paris', 'Lyon', 'Marseille',
    'Toulouse', 'Bordeaux', 'Lille', 'Nantes', 'Strasbourg', 'Bruxelles', 'Anvers', 'Gand', 'Li'#138'ge',
    'Charleroi', 'Namur', 'Bruges', 'Berne', 'Zurich', 'Gen'#138've', 'B'#131'le', 'Lausanne', 'Lugano',
    'Saint-Moritz', 'Berlin', 'Hambourg', 'Munich', 'Cologne', 'Francfort', 'Stuttgart', 'Dresde', 'Leipzig',
    'Madrid', 'Barcelone', 'Valence', 'S'#130'ville', 'Bilbao', 'Malaga', 'Saragosse', 'Palma', 'Rome', 'Milan',
    'Naples', 'Turin', 'Venise', 'Florence', 'Palerme', 'Bari', 'Londres', 'Manchester', 'Birmingham', 'Glasgow',
    #144'dimbourg', 'Cardiff', 'Belfast', 'Bristol', 'Lisbonne', 'Porto', 'Coimbra', 'Faro', 'Braga', 'Funchal',
    'Ponta Delgada', 'Stockholm', 'G'#148'teborg', 'Malm'#148, 'Uppsala', 'Ume'#134, 'Kiruna', 'Copenhague',
    'Aarhus', 'Odense', 'Aalborg', 'Esbjerg', 'Oslo', 'Bergen', 'Trondheim', 'Stavanger', 'Troms'#155, 'Helsinki',
    'Tampere', 'Turku', 'Oulu', 'Rovaniemi', 'Amsterdam', 'Rotterdam', 'La Haye', 'Utrecht', 'Eindhoven',
    'Groningue', 'Tirana', 'Durr'#137's', 'Vlor'#137, 'Shkod'#137'r', 'Kor'#135#137, 'Gjirokast'#137'r', 'Bucarest',
    'Cluj-Napoca', 'Timisoara', 'Iasi', 'Constanta', 'Brasov', 'Moscou', 'Saint-P'#130'tersbourg', 'Kazan',
    'Iekaterinbourg', 'Novossibirsk', 'Irkoutsk', 'Vladivostok', 'Sotchi', 'Tokyo', 'Osaka', 'Kyoto', 'Nagoya',
    'Sapporo', 'Sendai', 'Fukuoka', 'Naha', 'P'#130'kin', 'Shanghai', 'Canton', 'Hong Kong', 'Chengdu', 'Wuhan',
    'Xi''an', 'Harbin', 'S'#130'oul', 'Busan', 'Incheon', 'Daegu', 'Daejeon', 'Gwangju', 'Jeju', 'Le Caire', 'Riyad',
    'Duba'#139, 'Casablanca', 'Alger', 'Tunis', 'Beyrouth', 'Bagdad', 'New Delhi', 'Mumbai', 'Calcutta', 'Chennai',
    'Bangalore', 'Hyderabad', 'Jaipur', 'Srinagar', 'Ankara', 'Istanbul', 'Izmir', 'Antalya', 'Bursa', 'Trabzon',
    'Erzurum', 'Ath'#138'nes', 'Thessalonique', 'Patras', 'H'#130'raklion', 'Rhodes', 'Ioannina', 'Varsovie',
    'Cracovie', 'Gdansk', 'Wroclaw', 'Poznan', 'Lodz', 'Zakopane', 'Kyiv', 'Kharkiv', 'Odessa', 'Lviv', 'Dnipro',
    'Tchernivtsi', 'Budapest', 'Debrecen', 'Szeged', 'P'#130'cs', 'Gy'#148'r', 'Prague', 'Brno', 'Ostrava', 'Plzen',
    'Liberec', 'Bratislava', 'Kosice', 'Zilina', 'Bansk'#160' Bystrica', 'Poprad', 'Ljubljana', 'Maribor', 'Celje',
    'Koper', 'Zagreb', 'Split', 'Rijeka', 'Osijek', 'Zadar', 'Dubrovnik', 'Sofia', 'Plovdiv', 'Varna', 'Bourgas',
    'Rouss'#130, 'J'#130'rusalem', 'Tel-Aviv', 'Ha'#139'fa', 'Beer-Sheva', 'Eilat', 'Dacca', 'Chittagong', 'Khulna',
    'Rajshahi', 'Sylhet', 'Jakarta', 'Surabaya', 'Bandung', 'Medan', 'Denpasar', 'Makassar', 'Astana', 'Almaty',
    'Chymkent', 'Karaganda', 'Aktaou', 'Vilnius', 'Kaunas', 'Klaipeda', 'Siauliai', 'Kuala Lumpur', 'George Town',
    'Johor Bahru', 'Ipoh', 'Kuching', 'Kota Kinabalu', 'Islamabad', 'Karachi', 'Lahore', 'Peshawar', 'Quetta',
    'Multan', 'Bangkok', 'Chiang Mai', 'Phuket', 'Khon Kaen', 'Pattaya', 'Hano'#139, 'H'#147' Chi Minh-Ville',
    'Da Nang', 'Hu'#130, 'Haiphong', 'Can Tho', 'Dublin', 'Cork', 'Galway', 'Limerick', 'Waterford', 'La Valette',
    'Mdina', 'Victoria', 'Marsaxlokk', 'Canberra', 'Sydney', 'Melbourne', 'Brisbane', 'Perth', 'Ad'#130'la'#139'de',
    'Darwin', 'Hobart', 'Brasilia', 'S'#198'o Paulo', 'Rio de Janeiro', 'Salvador', 'Recife', 'Manaus',
    'Porto Alegre', 'Mexico', 'Guadalajara', 'Monterrey', 'Puebla', 'M'#130'rida', 'Canc'#163'n', 'Tijuana');
  { latitude, longitude (centiemes de degre) }
  MeVLa : Array[0..MeNV - 1] Of LongInt = (
    4550, 4681, 4542, 4365, 4465, 4990, 5105, 4928, 3891, 4071, 4188, 2576, 2976, 3974, 3405, 4761, 4885, 4576, 4330,
    4360, 4484, 5063, 4722, 4857, 5085, 5122, 5105, 5063, 5041, 5047, 5121, 4695, 4737, 4620, 4756, 4652, 4600, 4650,
    5252, 5355, 4814, 5094, 5011, 4878, 5105, 5134, 4042, 4139, 3947, 3739, 4326, 3672, 4165, 3957, 4190, 4546, 4085,
    4507, 4544, 4377, 3812, 4112, 5151, 5348, 5249, 5586, 5595, 5148, 5460, 5145, 3872, 4115, 4021, 3702, 4155, 3265,
    3774, 5933, 5771, 5560, 5986, 6383, 6786, 5568, 5616, 5540, 5705, 5548, 5991, 6039, 6343, 5897, 6965, 6017, 6150,
    6045, 6501, 6650, 5237, 5192, 5208, 5209, 5144, 5322, 4133, 4132, 4047, 4207, 4062, 4008, 4443, 4677, 4575, 4716,
    4418, 4566, 5576, 5993, 5580, 5684, 5501, 5229, 4312, 4360, 3568, 3469, 3501, 3518, 4306, 3827, 3359, 2621, 3990,
    3123, 2313, 2232, 3057, 3059, 3434, 4580, 3757, 3518, 3746, 3587, 3635, 3516, 3350, 3004, 2471, 2520, 3357, 3675,
    3681, 3389, 3331, 2861, 1908, 2257, 1308, 1297, 1739, 2691, 3408, 3993, 4101, 3842, 3690, 4019, 4100, 3990, 3798,
    4064, 3825, 3534, 3643, 3966, 5223, 5006, 5435, 5111, 5241, 5176, 4930, 5045, 4999, 4648, 4984, 4846, 4829, 4750,
    4753, 4625, 4607, 4769, 5008, 4920, 4982, 4975, 5077, 4815, 4872, 4922, 4874, 4906, 4606, 4655, 4624, 4555, 4581,
    4351, 4533, 4555, 4412, 4265, 4270, 4214, 4321, 4250, 4385, 3177, 3209, 3279, 3125, 2956, 2381, 2236, 2285, 2437,
    2489, -621, -725, -692, 360, -865, -515, 5117, 4324, 4232, 4980, 4365, 5469, 5490, 5570, 5593, 314, 541, 149,
    460, 155, 598, 3368, 2486, 3155, 3401, 3018, 3020, 1376, 1879, 788, 1643, 1293, 2103, 1082, 1605, 1646, 2084,
    1005, 5335, 5190, 5327, 5266, 5226, 3590, 3589, 3604, 3584, -3528, -3387, -3781, -2747, -3195, -3493, -1246,
    -4288, -1579, -2355, -2291, -1297, -805, -312, -3003, 1943, 2067, 2569, 1904, 2097, 2116, 3251);
  MeVLo : Array[0..MeNV - 1] Of LongInt = (
    -7357, -7121, -7570, -7938, -6358, -9714, -11407, -12312, -7704, -7401, -8763, -8019, -9537, -10499, -11824,
    -12233, 235, 484, 537, 144, -58, 306, -155, 775, 435, 440, 372, 557, 444, 487, 322, 745, 854, 614, 759, 663, 895,
    984, 1340, 999, 1158, 696, 868, 918, 1374, 1237, -370, 217, -38, -598, -293, -442, -89, 265, 1250, 919, 1427,
    769, 1232, 1126, 1336, 1687, -13, -224, -189, -425, -319, -318, -593, -259, -914, -861, -843, -793, -842, -1691,
    -2567, 1807, 1197, 1300, 1764, 2026, 2023, 1257, 1020, 1039, 992, 846, 1075, 532, 1040, 573, 1896, 2494, 2376,
    2227, 2547, 2573, 490, 448, 430, 512, 547, 657, 1982, 1945, 1949, 1951, 2078, 2014, 2610, 2360, 2123, 2759, 2865,
    2561, 3762, 3034, 4911, 6061, 8293, 10428, 13189, 3973, 13969, 13550, 13577, 13691, 14135, 14087, 13040, 12768,
    11641, 12147, 11326, 11417, 10407, 11431, 10894, 12653, 12698, 12908, 12671, 12860, 12738, 12685, 12653, 3124,
    4668, 5527, -759, 306, 1018, 3550, 4436, 7721, 7288, 8836, 8027, 7759, 7849, 7579, 7480, 3286, 2898, 2714, 3070,
    2906, 3972, 4127, 2373, 2294, 2173, 2513, 2822, 2085, 2101, 1994, 1865, 1704, 1693, 1946, 1995, 3052, 3623, 3072,
    2403, 3505, 2594, 1904, 2163, 2015, 1823, 1763, 1444, 1661, 1826, 1338, 1506, 1711, 2126, 1874, 1915, 2030, 1451,
    1565, 1527, 1373, 1598, 1644, 1444, 1869, 1523, 1809, 2332, 2475, 2791, 2747, 2597, 3521, 3478, 3499, 3479, 3495,
    9041, 9178, 8954, 8860, 9187, 10685, 11275, 10761, 9867, 11522, 11943, 7145, 7689, 6960, 7310, 5117, 2528, 2390,
    2114, 2331, 10169, 10033, 10374, 10108, 11036, 11607, 7305, 6701, 7434, 7158, 6698, 7147, 10050, 9898, 9839,
    10284, 10088, 10585, 10663, 10820, 10759, 10669, 10575, -626, -847, -905, -863, -711, 1451, 1440, 1424, 1454,
    14913, 15121, 14496, 15303, 11586, 13860, 13084, 14733, -4788, -4663, -4317, -3850, -3488, -6002, -5123, -9913,
    -10335, -10032, -9821, -8962, -8685, -11704);
  { grandes villes du monde }
  MeWN : Array[0..MeMaxW - 1] Of String[14] = (
    'Paris', 'Londres', 'Reykjavik', 'New York', 'Los Angeles', 'Mexico', 'Rio de Janeiro', 'Buenos Aires',
    'Le Caire', 'Lagos', 'Nairobi', 'Johannesburg', 'Moscou', 'Duba'#139, 'Mumbai', 'P'#130'kin', 'Tokyo',
    'Singapour', 'Sydney', 'Anchorage');
  MeWLa : Array[0..MeMaxW - 1] Of LongInt = (
    4885, 5151, 6415, 4071, 3405, 1943, -2291, -3460, 3004, 652, -129, -2620, 5576, 2520, 1908, 3990, 3568, 135,
    -3387, 6122);
  MeWLo : Array[0..MeMaxW - 1] Of LongInt = (
    235, -13, -2194, -7401, -11824, -9913, -4317, -5838, 3124, 338, 3682, 2805, 3762, 5527, 7288, 11641, 13969,
    10382, 15121, -14990);
  MeMapNP = 35;                   { contours : terres puis lacs et mers interieures }
  MeMapLake = 32;
  MeMapPts = 1478;
  MeMapCnt : Array[0..MeMapNP - 1] Of Integer = (
    158, 26, 16, 22, 10, 11, 9, 93, 477, 9, 37, 15, 47, 7, 7, 8, 11, 13, 10, 18, 13, 25, 17, 29, 149, 19, 91, 9, 17,
    17, 14, 11, 25, 20, 18);
  { longitude, latitude (dixiemes de degre) }
  MeMapD : Array[0..2 * MeMapPts - 1] Of Integer = (
    -1680, 660, -1630, 695, -1560, 713, -1480, 703, -1410, 696, -1330, 694, -1250, 700, -1170, 688, -1080, 683, -980,
    680, -940, 695, -890, 686, -820, 686, -820, 665, -870, 645, -920, 625, -940, 600, -930, 585, -900, 570, -850,
    553, -820, 530, -800, 515, -790, 545, -770, 570, -775, 600, -780, 623, -740, 623, -700, 610, -650, 603, -630,
    580, -610, 560, -575, 540, -560, 520, -590, 490, -645, 488, -665, 492, -700, 472, -660, 452, -640, 456, -610,
    455, -635, 446, -660, 438, -700, 436, -705, 418, -738, 406, -745, 393, -760, 380, -763, 368, -756, 352, -775,
    344, -792, 332, -813, 313, -806, 285, -800, 265, -804, 252, -812, 252, -822, 268, -828, 285, -840, 300, -865,
    304, -895, 302, -905, 291, -935, 297, -965, 282, -974, 265, -977, 240, -972, 215, -962, 193, -945, 182, -920,
    186, -905, 198, -903, 210, -872, 215, -876, 185, -883, 160, -860, 159, -833, 150, -836, 115, -820, 90, -795, 95,
    -774, 86, -779, 73, -800, 74, -810, 80, -830, 84, -857, 100, -858, 113, -875, 130, -895, 136, -922, 146, -940,
    160, -965, 157, -986, 163, -1010, 174, -1035, 183, -1056, 204, -1053, 216, -1064, 232, -1085, 253, -1104, 276,
    -1122, 293, -1135, 310, -1148, 318, -1145, 305, -1132, 292, -1126, 280, -1115, 264, -1104, 242, -1096, 231,
    -1103, 236, -1120, 250, -1122, 264, -1142, 277, -1144, 294, -1160, 308, -1171, 326, -1184, 339, -1206, 346,
    -1219, 363, -1225, 377, -1238, 395, -1243, 415, -1241, 438, -1239, 462, -1247, 484, -1233, 489, -1250, 500,
    -1275, 510, -1285, 530, -1305, 545, -1318, 560, -1345, 580, -1365, 589, -1395, 597, -1435, 600, -1465, 608,
    -1495, 598, -1518, 592, -1515, 607, -1540, 590, -1565, 576, -1586, 562, -1615, 553, -1645, 546, -1630, 556,
    -1600, 569, -1575, 586, -1605, 588, -1622, 598, -1648, 606, -1653, 623, -1644, 632, -1610, 644, -1630, 646,
    -1662, 647, -1665, 656, -1645, 665, -1680, 660, -730, 782, -660, 805, -580, 820, -450, 828, -320, 835, -220, 826,
    -190, 800, -185, 770, -205, 745, -220, 720, -245, 698, -305, 682, -360, 658, -405, 645, -430, 602, -465, 608,
    -495, 620, -515, 642, -530, 665, -540, 685, -550, 706, -565, 725, -585, 752, -630, 763, -680, 765, -730, 782,
    -810, 736, -765, 726, -710, 712, -675, 695, -625, 667, -620, 650, -655, 628, -715, 630, -750, 643, -780, 646,
    -738, 672, -775, 698, -830, 700, -885, 705, -850, 722, -810, 736, -1210, 713, -1170, 735, -1110, 745, -1050, 735,
    -985, 743, -950, 763, -890, 778, -840, 798, -760, 822, -660, 830, -615, 823, -700, 803, -760, 790, -800, 772,
    -880, 758, -930, 746, -970, 715, -1020, 696, -1080, 695, -1140, 693, -1190, 696, -1210, 713, -242, 654, -220,
    664, -185, 662, -150, 664, -136, 652, -149, 643, -185, 634, -216, 638, -226, 643, -242, 654, -849, 218, -825,
    227, -804, 231, -775, 218, -756, 210, -742, 202, -776, 199, -778, 207, -805, 218, -828, 220, -849, 218, -744,
    184, -734, 198, -716, 199, -699, 197, -684, 186, -700, 182, -714, 176, -728, 181, -744, 184, -774, 86, -760, 104,
    -753, 110, -734, 113, -718, 124, -712, 110, -700, 116, -683, 106, -660, 106, -640, 107, -620, 106, -608, 85,
    -590, 80, -575, 61, -550, 59, -525, 52, -510, 40, -500, 18, -485, -2, -465, -9, -444, -24, -415, -29, -392, -36,
    -372, -49, -352, -56, -349, -75, -353, -94, -370, -112, -386, -130, -391, -155, -393, -180, -402, -203, -410,
    -220, -425, -230, -446, -232, -469, -243, -485, -260, -487, -283, -502, -306, -523, -325, -534, -337, -549, -349,
    -567, -346, -582, -343, -573, -356, -576, -378, -595, -387, -622, -389, -623, -405, -646, -410, -638, -424, -650,
    -432, -655, -450, -674, -462, -659, -478, -676, -494, -690, -507, -684, -524, -700, -528, -684, -534, -671, -549,
    -695, -552, -720, -543, -743, -526, -755, -500, -753, -475, -743, -455, -735, -430, -737, -402, -734, -373, -724,
    -350, -716, -322, -715, -286, -708, -255, -703, -220, -703, -184, -716, -175, -745, -156, -762, -137, -772, -116,
    -788, -87, -798, -69, -812, -59, -812, -42, -800, -29, -809, -18, -802, 2, -795, 12, -786, 18, -774, 39, -774,
    65, -779, 74, -774, 86, -93, 431, -89, 415, -95, 388, -88, 370, -74, 372, -62, 363, -53, 361, -44, 367, -21, 368,
    -8, 376, -3, 392, 9, 408, 32, 419, 31, 431, 46, 434, 63, 431, 76, 438, 88, 444, 102, 439, 105, 429, 122, 418,
    137, 412, 156, 401, 157, 389, 161, 380, 171, 389, 166, 397, 171, 405, 185, 402, 180, 410, 160, 419, 152, 420,
    141, 426, 136, 436, 123, 446, 125, 455, 137, 457, 144, 452, 152, 443, 164, 434, 176, 429, 187, 424, 195, 417,
    194, 405, 202, 396, 211, 384, 217, 369, 226, 365, 231, 376, 240, 380, 229, 393, 226, 403, 237, 407, 244, 409,
    261, 408, 265, 402, 262, 394, 268, 384, 272, 372, 281, 367, 296, 362, 306, 368, 320, 365, 346, 368, 361, 366,
    358, 354, 359, 346, 355, 336, 350, 328, 345, 316, 343, 312, 349, 295, 355, 280, 366, 260, 375, 245, 388, 228,
    392, 214, 400, 198, 412, 180, 424, 165, 428, 148, 433, 130, 436, 126, 446, 128, 464, 134, 484, 140, 500, 149,
    522, 156, 540, 167, 554, 178, 564, 179, 578, 190, 588, 210, 598, 225, 586, 237, 572, 240, 564, 249, 563, 262,
    558, 255, 546, 243, 536, 241, 516, 242, 512, 260, 504, 258, 501, 266, 491, 278, 484, 286, 480, 300, 490, 302,
    501, 301, 510, 288, 526, 274, 546, 265, 564, 271, 574, 259, 596, 254, 616, 252, 635, 253, 664, 254, 673, 246,
    682, 236, 690, 224, 705, 210, 726, 212, 729, 194, 734, 170, 740, 150, 748, 128, 758, 106, 766, 89, 775, 81, 782,
    89, 792, 103, 799, 118, 803, 134, 801, 152, 809, 159, 822, 167, 836, 180, 851, 195, 866, 203, 871, 215, 884, 217,
    894, 219, 906, 224, 916, 226, 923, 214, 926, 206, 935, 194, 944, 174, 943, 160, 954, 157, 966, 165, 976, 166,
    978, 149, 985, 130, 986, 106, 983, 82, 986, 79, 997, 66, 1004, 53, 1012, 30, 1026, 19, 1035, 13, 1042, 14, 1034,
    38, 1034, 50, 1022, 63, 1010, 69, 1003, 83, 997, 94, 992, 104, 996, 116, 1001, 134, 1009, 127, 1018, 126, 1026,
    122, 1031, 110, 1044, 104, 1051, 87, 1062, 94, 1067, 104, 1080, 108, 1092, 116, 1093, 133, 1089, 152, 1083, 160,
    1072, 170, 1063, 183, 1057, 190, 1065, 200, 1074, 211, 1084, 216, 1096, 216, 1103, 212, 1103, 203, 1115, 215,
    1128, 219, 1136, 223, 1143, 224, 1155, 228, 1166, 232, 1176, 238, 1187, 248, 1196, 256, 1198, 266, 1207, 276,
    1215, 284, 1220, 296, 1214, 303, 1219, 311, 1212, 322, 1206, 332, 1196, 344, 1192, 351, 1202, 359, 1210, 366,
    1224, 370, 1225, 374, 1207, 378, 1190, 372, 1186, 381, 1175, 387, 1178, 395, 1192, 394, 1206, 403, 1216, 409,
    1223, 405, 1213, 390, 1220, 390, 1232, 396, 1243, 399, 1250, 396, 1252, 386, 1255, 377, 1266, 372, 1264, 360,
    1264, 345, 1274, 345, 1286, 349, 1294, 355, 1295, 366, 1290, 379, 1284, 386, 1275, 397, 1285, 403, 1296, 410,
    1299, 423, 1307, 424, 1318, 432, 1332, 428, 1348, 434, 1363, 446, 1376, 459, 1386, 470, 1398, 483, 1405, 498,
    1407, 515, 1414, 529, 1412, 534, 1398, 542, 1378, 538, 1368, 546, 1376, 554, 1388, 565, 1409, 578, 1426, 590,
    1454, 594, 1485, 594, 1506, 596, 1522, 590, 1542, 593, 1551, 600, 1566, 614, 1586, 618, 1603, 618, 1601, 606,
    1618, 604, 1635, 612, 1640, 624, 1633, 625, 1648, 626, 1666, 616, 1690, 612, 1708, 606, 1724, 609, 1738, 616,
    1756, 620, 1774, 626, 1790, 632, 1800, 645, 1800, 689, 1775, 696, 1735, 698, 1704, 701, 1665, 695, 1630, 696,
    1608, 696, 1597, 708, 1568, 710, 1520, 708, 1494, 722, 1466, 723, 1441, 726, 1406, 728, 1388, 715, 1344, 714,
    1312, 708, 1296, 711, 1286, 726, 1266, 736, 1240, 736, 1210, 729, 1186, 735, 1140, 736, 1129, 750, 1102, 766,
    1062, 774, 1044, 777, 1010, 766, 988, 762, 955, 760, 928, 755, 882, 752, 868, 740, 836, 736, 810, 726, 810, 717,
    786, 724, 764, 722, 740, 728, 726, 728, 720, 712, 728, 694, 704, 668, 692, 672, 686, 686, 670, 694, 666, 706,
    684, 716, 666, 710, 640, 694, 606, 698, 590, 686, 572, 686, 554, 684, 536, 689, 536, 682, 502, 678, 474, 676,
    442, 685, 434, 679, 442, 672, 438, 662, 422, 665, 406, 656, 398, 646, 370, 640, 366, 648, 348, 646, 348, 659,
    336, 663, 326, 670, 344, 666, 362, 664, 384, 661, 410, 666, 404, 676, 380, 682, 356, 691, 334, 694, 310, 698,
    284, 710, 258, 711, 236, 706, 210, 702, 190, 700, 172, 694, 154, 684, 142, 674, 130, 662, 124, 654, 110, 646, 96,
    636, 74, 630, 54, 622, 49, 612, 50, 598, 56, 588, 66, 581, 80, 581, 96, 589, 106, 594, 112, 591, 118, 580, 124,
    568, 128, 558, 142, 554, 158, 561, 164, 566, 166, 578, 168, 588, 182, 593, 186, 602, 174, 606, 172, 618, 176,
    626, 192, 634, 208, 639, 216, 646, 224, 656, 242, 658, 254, 652, 252, 644, 236, 638, 224, 632, 214, 626, 214,
    612, 216, 606, 228, 600, 246, 602, 266, 604, 286, 606, 298, 600, 282, 596, 266, 595, 242, 594, 236, 588, 242,
    582, 238, 576, 224, 576, 210, 570, 211, 560, 212, 552, 198, 544, 186, 546, 168, 546, 146, 540, 130, 542, 112,
    539, 108, 545, 100, 552, 106, 562, 104, 576, 90, 571, 82, 566, 81, 554, 86, 544, 88, 538, 72, 534, 60, 534, 50,
    530, 46, 524, 38, 516, 32, 513, 24, 510, 16, 504, 14, 500, 2, 496, -10, 493, -14, 496, -18, 496, -15, 487, -28,
    485, -46, 486, -44, 478, -29, 474, -22, 471, -14, 462, -11, 450, -13, 440, -16, 434, -30, 434, -46, 434, -65,
    436, -80, 437, -93, 431, -1800, 650, -1760, 650, -1730, 644, -1718, 654, -1698, 660, -1710, 669, -1740, 670,
    -1766, 684, -1800, 689, -57, 501, -42, 504, -30, 507, -10, 508, 14, 512, 16, 520, 17, 527, 3, 533, 1, 536, -4,
    544, -12, 546, -16, 554, -21, 559, -26, 563, -18, 576, -30, 577, -33, 586, -50, 586, -54, 582, -58, 576, -56,
    566, -58, 556, -49, 552, -50, 548, -34, 549, -33, 542, -29, 538, -31, 533, -46, 533, -42, 526, -48, 520, -52,
    517, -42, 516, -30, 515, -44, 511, -50, 505, -57, 501, -60, 522, -62, 533, -61, 540, -56, 546, -64, 552, -74,
    553, -84, 550, -86, 543, -100, 542, -96, 534, -104, 522, -96, 516, -84, 516, -70, 521, -60, 522, 1302, 312, 1314,
    314, 1319, 328, 1317, 336, 1330, 334, 1346, 337, 1354, 335, 1360, 342, 1369, 343, 1380, 346, 1388, 346, 1398,
    349, 1404, 352, 1408, 358, 1406, 368, 1410, 382, 1416, 386, 1420, 396, 1415, 406, 1414, 414, 1400, 414, 1412,
    418, 1432, 420, 1444, 430, 1454, 433, 1446, 439, 1430, 444, 1418, 454, 1416, 444, 1414, 434, 1404, 432, 1400,
    424, 1398, 406, 1400, 394, 1396, 384, 1386, 377, 1374, 369, 1368, 372, 1360, 359, 1352, 357, 1330, 355, 1320,
    350, 1310, 344, 1304, 336, 1298, 330, 1300, 320, 1302, 312, 1201, 230, 1207, 246, 1216, 253, 1220, 249, 1214,
    232, 1209, 220, 1201, 230, 1086, 192, 1096, 200, 1106, 201, 1110, 196, 1100, 183, 1090, 184, 1086, 192, 798, 62,
    798, 86, 802, 98, 812, 86, 819, 72, 816, 64, 806, 59, 798, 62, 1420, 460, 1434, 466, 1432, 492, 1446, 490, 1432,
    516, 1432, 534, 1426, 543, 1422, 536, 1422, 516, 1418, 490, 1420, 460, 1200, 146, 1198, 162, 1204, 170, 1206,
    185, 1222, 185, 1224, 170, 1216, 158, 1220, 142, 1240, 130, 1232, 128, 1218, 136, 1206, 138, 1200, 146, 1220, 70,
    1236, 80, 1248, 89, 1256, 96, 1264, 84, 1264, 70, 1256, 58, 1244, 62, 1236, 76, 1220, 70, 953, 56, 975, 52, 988,
    36, 1004, 22, 1016, 14, 1038, -10, 1046, -24, 1060, -32, 1058, -58, 1046, -59, 1034, -48, 1022, -36, 1010, -22,
    1002, -6, 990, 12, 978, 24, 964, 38, 953, 56, 1052, -68, 1060, -59, 1076, -62, 1086, -67, 1106, -64, 1126, -69,
    1144, -76, 1144, -87, 1126, -84, 1106, -81, 1086, -78, 1066, -74, 1052, -68, 1090, 14, 1090, 0, 1096, -10, 1102,
    -28, 1116, -34, 1130, -32, 1146, -40, 1162, -38, 1166, -24, 1162, -14, 1174, 0, 1178, 8, 1188, 10, 1178, 28,
    1184, 44, 1192, 52, 1178, 60, 1172, 70, 1162, 62, 1154, 49, 1142, 45, 1130, 32, 1114, 24, 1102, 18, 1090, 14,
    1194, -55, 1204, -56, 1204, -28, 1214, -46, 1232, -44, 1220, -30, 1212, -16, 1230, -8, 1210, -6, 1214, 4, 1246,
    4, 1252, 16, 1242, 10, 1204, 10, 1198, -2, 1190, -24, 1194, -55, 1310, -13, 1324, -4, 1342, -8, 1352, -32, 1378,
    -16, 1394, -22, 1410, -26, 1444, -38, 1458, -52, 1476, -62, 1478, -80, 1490, -90, 1504, -104, 1490, -104, 1464,
    -88, 1442, -78, 1434, -88, 1424, -92, 1410, -91, 1390, -81, 1382, -74, 1388, -68, 1378, -53, 1358, -46, 1336,
    -40, 1328, -40, 1320, -28, 1326, -22, 1310, -13, -175, 147, -166, 166, -162, 192, -169, 213, -164, 228, -156,
    242, -146, 260, -134, 276, -118, 282, -102, 294, -97, 304, -98, 316, -92, 326, -84, 334, -68, 341, -62, 354, -59,
    358, -52, 358, -42, 352, -22, 351, -12, 356, 8, 364, 30, 368, 52, 367, 70, 370, 86, 369, 98, 373, 110, 370, 104,
    362, 110, 356, 106, 346, 102, 342, 110, 336, 126, 328, 152, 324, 156, 314, 174, 310, 188, 304, 200, 309, 200,
    322, 214, 328, 230, 326, 250, 318, 266, 316, 288, 309, 306, 314, 322, 312, 343, 312, 349, 295, 342, 280, 336,
    278, 326, 299, 326, 290, 338, 270, 346, 256, 356, 238, 368, 220, 372, 196, 384, 180, 392, 160, 400, 154, 412,
    146, 424, 132, 432, 124, 434, 116, 446, 104, 466, 108, 488, 112, 512, 118, 510, 104, 508, 94, 496, 76, 486, 56,
    474, 40, 460, 24, 440, 10, 422, -6, 410, -20, 402, -28, 396, -42, 392, -50, 388, -64, 394, -80, 396, -100, 404,
    -106, 406, -126, 408, -146, 402, -160, 386, -172, 370, -180, 354, -194, 352, -218, 354, -238, 330, -254, 328,
    -266, 324, -286, 312, -296, 302, -310, 288, -326, 274, -336, 256, -340, 228, -339, 206, -346, 192, -346, 184,
    -342, 184, -330, 178, -316, 172, -298, 164, -286, 152, -268, 146, -240, 144, -222, 132, -200, 122, -180, 118,
    -166, 122, -144, 128, -130, 138, -116, 132, -90, 128, -70, 122, -60, 118, -44, 102, -28, 92, -12, 94, 4, 96, 18,
    98, 34, 88, 44, 72, 44, 58, 42, 48, 58, 42, 64, 24, 63, 6, 58, -16, 50, -32, 50, -46, 52, -62, 46, -76, 44, -92,
    52, -108, 64, -116, 70, -130, 80, -134, 92, -144, 104, -154, 112, -166, 122, -168, 134, -175, 147, 440, -250,
    434, -226, 438, -210, 444, -194, 440, -174, 444, -162, 464, -156, 478, -144, 486, -134, 494, -120, 502, -144,
    504, -156, 496, -170, 494, -186, 486, -210, 478, -234, 470, -250, 452, -256, 440, -250, 1136, -220, 1134, -244,
    1142, -262, 1148, -282, 1152, -304, 1156, -318, 1156, -334, 1150, -342, 1166, -350, 1182, -350, 1198, -342, 1214,
    -338, 1236, -338, 1244, -330, 1262, -322, 1280, -318, 1296, -316, 1312, -315, 1328, -320, 1342, -328, 1352, -344,
    1358, -348, 1368, -336, 1378, -326, 1378, -338, 1372, -348, 1384, -346, 1380, -356, 1396, -364, 1398, -374, 1408,
    -380, 1424, -384, 1436, -388, 1446, -380, 1454, -384, 1464, -390, 1474, -382, 1486, -378, 1498, -376, 1502, -360,
    1508, -346, 1514, -336, 1524, -324, 1530, -310, 1536, -286, 1532, -268, 1530, -254, 1522, -246, 1510, -234, 1506,
    -226, 1494, -216, 1488, -204, 1476, -196, 1464, -188, 1460, -170, 1454, -150, 1446, -144, 1436, -140, 1434, -124,
    1426, -108, 1420, -118, 1416, -136, 1416, -156, 1408, -174, 1396, -176, 1380, -168, 1366, -158, 1354, -148, 1358,
    -136, 1368, -122, 1358, -118, 1344, -120, 1328, -114, 1322, -122, 1308, -124, 1302, -132, 1296, -148, 1284, -148,
    1274, -140, 1262, -142, 1254, -150, 1244, -162, 1236, -172, 1222, -182, 1214, -192, 1200, -198, 1188, -204, 1170,
    -206, 1156, -212, 1146, -218, 1136, -220, 1447, -407, 1464, -412, 1483, -409, 1482, -420, 1478, -432, 1468, -436,
    1454, -426, 1448, -416, 1447, -407, 1727, -345, 1736, -352, 1746, -362, 1756, -372, 1764, -378, 1780, -376, 1784,
    -384, 1774, -392, 1768, -402, 1758, -414, 1750, -416, 1748, -404, 1738, -392, 1746, -384, 1746, -370, 1734, -356,
    1727, -345, 1727, -405, 1738, -410, 1743, -417, 1734, -428, 1726, -436, 1712, -446, 1706, -458, 1694, -466, 1678,
    -464, 1666, -460, 1668, -450, 1682, -440, 1696, -434, 1708, -426, 1716, -416, 1721, -410, 1727, -405, 520, 714,
    550, 706, 574, 706, 556, 724, 568, 738, 600, 756, 640, 764, 686, 768, 674, 758, 620, 750, 584, 738, 560, 728,
    534, 724, 520, 714, 110, 786, 136, 798, 166, 800, 200, 804, 240, 802, 270, 790, 226, 782, 210, 774, 170, 766,
    150, 774, 110, 786, 280, 413, 280, 434, 296, 450, 306, 464, 318, 466, 334, 460, 326, 454, 336, 444, 350, 448,
    364, 452, 376, 466, 392, 472, 382, 462, 374, 452, 386, 444, 400, 434, 416, 416, 402, 409, 384, 409, 366, 414,
    350, 420, 334, 420, 312, 412, 290, 412, 280, 413, 468, 446, 474, 458, 490, 466, 514, 470, 532, 466, 530, 452,
    512, 445, 516, 430, 528, 418, 528, 402, 538, 390, 538, 374, 516, 367, 502, 372, 490, 378, 494, 396, 490, 408,
    482, 420, 476, 430, 468, 446, -920, 468, -878, 486, -846, 470, -824, 458, -816, 432, -792, 432, -764, 440, -796,
    438, -816, 422, -834, 418, -826, 430, -824, 454, -844, 458, -866, 418, -876, 426, -874, 456, -896, 468, -920, 468);
  { sinus de 0 a 90 degres (x 4096) }
  MeSinT : Array[0..90] Of LongInt = (
    0, 71, 143, 214, 286, 357, 428, 499, 570, 641, 711, 782, 852, 921, 991, 1060, 1129, 1198, 1266, 1334, 1401, 1468,
    1534, 1600, 1666, 1731, 1796, 1860, 1923, 1986, 2048, 2110, 2171, 2231, 2290, 2349, 2408, 2465, 2522, 2578, 2633,
    2687, 2741, 2793, 2845, 2896, 2946, 2996, 3044, 3091, 3138, 3183, 3228, 3271, 3314, 3355, 3396, 3435, 3474, 3511,
    3547, 3582, 3617, 3650, 3681, 3712, 3742, 3770, 3798, 3824, 3849, 3873, 3896, 3917, 3937, 3956, 3974, 3991, 4006,
    4021, 4034, 4046, 4056, 4065, 4074, 4080, 4086, 4090, 4094, 4095, 4096);
  { arc tangente de i / 64 (seiziemes de degre) }
  MeAtT : Array[0..64] Of LongInt = (
    0, 14, 29, 43, 57, 71, 86, 100, 114, 128, 142, 156, 170, 184, 197, 211, 225, 238, 251, 265, 278, 291, 304, 316,
    329, 341, 354, 366, 378, 390, 402, 414, 425, 436, 448, 459, 470, 481, 491, 502, 512, 522, 532, 542, 552, 562,
    571, 581, 590, 599, 608, 617, 626, 634, 642, 651, 659, 667, 675, 683, 690, 698, 705, 713, 720);
  { projection de Miller : ordonnee (x 1000) de la latitude -60 a 85 degres }
  MeMil : Array[0..145] Of LongInt = (
    -1197, -1171, -1145, -1120, -1096, -1071, -1047, -1023, -1000, -977, -954, -931, -909, -886, -865, -843, -821,
    -800, -779, -758, -738, -717, -697, -677, -657, -637, -617, -597, -578, -559, -540, -521, -502, -483, -464, -445,
    -427, -409, -390, -372, -354, -336, -318, -300, -282, -264, -246, -228, -210, -193, -175, -157, -140, -122, -105,
    -87, -70, -52, -35, -17, 0, 17, 35, 52, 70, 87, 105, 122, 140, 157, 175, 193, 210, 228, 246, 264, 282, 300, 318,
    336, 354, 372, 390, 409, 427, 445, 464, 483, 502, 521, 540, 559, 578, 597, 617, 637, 657, 677, 697, 717, 738,
    758, 779, 800, 821, 843, 865, 886, 909, 931, 954, 977, 1000, 1023, 1047, 1071, 1096, 1120, 1145, 1171, 1197,
    1223, 1250, 1277, 1305, 1333, 1361, 1390, 1420, 1450, 1481, 1513, 1545, 1578, 1612, 1646, 1682, 1718, 1755, 1793,
    1832, 1873, 1914, 1957, 2002, 2047);

Type
  TMeLoc = Record
    Ok, Temp, Feel, Hum, Code, Wind, IsDay, UtcOfs, CurT, DN : LongInt;
    DCode, DMax, DMin, DDay : Array[0..MeDays - 1] Of LongInt;
  End;
  TMeLocs = Array[0..31] Of TMeLoc;
  PMeLocs = ^TMeLocs;
  TMeData = Record
    NC, NW, Pays : LongInt;        { Pays : indice dans MePC }
    UpdT : LongInt;                { heure locale (systeme) de la mise a jour }
    UtcT, UtcMs : LongInt;         { heure UTC (en-tete Date:) et MsNow de la reponse }
    C : Array[0..MeMaxC - 1] Of TMeLoc;
    W : Array[0..MeMaxW - 1] Of TMeLoc;
  End;

Var
  { lecteur JSON }
  JB : PBytes;
  JN, JP, JLoc, JLocN, JMaxLoc, JErrFlag : LongInt;
  JL : PMeLocs;
  JBad : Boolean;
  JReason : String[80];

Procedure MeClearLoc(Var L : TMeLoc);
Var K : LongInt;
Begin
  L.Ok := 0; L.Temp := MeNone; L.Feel := MeNone; L.Hum := MeNone; L.Code := MeNone; L.Wind := MeNone;
  L.IsDay := 1; L.UtcOfs := 0; L.CurT := 0; L.DN := 0;
  For K := 0 To MeDays - 1 Do
  Begin
    L.DCode[K] := MeNone; L.DMax[K] := MeNone; L.DMin[K] := MeNone; L.DDay[K] := 0;
  End;
End;

Procedure JWs;
Begin
  While (JP < JN) And (JB^[JP] <= 32) Do Inc(JP);
End;

{ chaine JSON (au plus 80 caracteres ASCII gardes) }
Function JStr(Var S : String) : Boolean;
Var C : LongInt;
Begin
  JStr := False;
  S := '';
  JWs;
  If (JP >= JN) Or (JB^[JP] <> 34) Then
  Begin
    JBad := True;
    Exit;
  End;
  Inc(JP);
  While JP < JN Do
  Begin
    C := JB^[JP];
    Inc(JP);
    If C = 34 Then
    Begin
      JStr := True;
      Exit;
    End;
    If C = 92 Then
    Begin
      If JP >= JN Then Break;
      C := JB^[JP];
      Inc(JP);
      If C = Ord('u') Then
      Begin
        JP := JP + 4;
        C := Ord('?');
      End
      Else If (C = Ord('n')) Or (C = Ord('t')) Or (C = Ord('r')) Then C := 32;
    End;
    If (C >= 32) And (C < 127) And (Length(S) < 80) Then S := S + Chr(C);
  End;
  JBad := True;
End;

{ nombre -> dixiemes (arrondi) ; IsNull : la valeur null }
Function JNum(Var V : LongInt; Var IsNull : Boolean) : Boolean;
Var Neg, NegE : Boolean; I, F, Nf, E : LongInt;
Begin
  JNum := False;
  V := 0;
  IsNull := False;
  JWs;
  If JP >= JN Then
  Begin
    JBad := True;
    Exit;
  End;
  If JB^[JP] = Ord('n') Then
  Begin
    JP := JP + 4;
    IsNull := True;
    JNum := True;
    Exit;
  End;
  Neg := False;
  If JB^[JP] = Ord('-') Then
  Begin
    Neg := True;
    Inc(JP);
  End;
  If (JP >= JN) Or (JB^[JP] < 48) Or (JB^[JP] > 57) Then
  Begin
    JBad := True;
    Exit;
  End;
  I := 0; F := 0; Nf := 0;
  While (JP < JN) And (JB^[JP] >= 48) And (JB^[JP] <= 57) Do
  Begin
    If I < 10000000 Then I := I * 10 + JB^[JP] - 48;
    Inc(JP);
  End;
  If (JP < JN) And (JB^[JP] = Ord('.')) Then
  Begin
    Inc(JP);
    While (JP < JN) And (JB^[JP] >= 48) And (JB^[JP] <= 57) Do
    Begin
      If Nf < 2 Then
      Begin
        F := F * 10 + JB^[JP] - 48;
        Inc(Nf);
      End;
      Inc(JP);
    End;
  End;
  If Nf = 0 Then V := I * 10
  Else If Nf = 1 Then V := I * 10 + F
  Else V := I * 10 + (F + 5) Div 10;
  { exposant (rare) : 1e-5 -> 0, 1.5e2 -> 150 }
  If (JP < JN) And ((JB^[JP] = Ord('e')) Or (JB^[JP] = Ord('E'))) Then
  Begin
    Inc(JP);
    NegE := False;
    If (JP < JN) And ((JB^[JP] = Ord('-')) Or (JB^[JP] = Ord('+'))) Then
    Begin
      NegE := JB^[JP] = Ord('-');
      Inc(JP);
    End;
    E := 0;
    While (JP < JN) And (JB^[JP] >= 48) And (JB^[JP] <= 57) Do
    Begin
      If E < 100 Then E := E * 10 + JB^[JP] - 48;
      Inc(JP);
    End;
    While (E > 0) And (V <> 0) Do
    Begin
      If NegE Then V := V Div 10
      Else If V < 100000000 Then V := V * 10;
      Dec(E);
    End;
  End;
  If Neg Then V := -V;
  JNum := True;
End;

Const
  jcTop = 0; jcLoc = 1; jcCur = 2; jcDay = 3; jcSkip = 4;
  jfNone = 0; jfTemp = 1; jfHum = 2; jfFeel = 3; jfCode = 4; jfWind = 5; jfIsDay = 6; jfTime = 7;
  jfUtc = 10; jfErr = 11; jfReason = 12;
  jfDTime = 20; jfDCode = 21; jfDMax = 22; jfDMin = 23;

{ "2026-12-27" ou "2026-12-27T15:00" -> jour (depuis 2000) et secondes du jour }
Function JDate(Const S : String; Var Sec : LongInt) : LongInt;
Var Y, M, D, H, Mi, E : LongInt;
Begin
  JDate := 0;
  Sec := 0;
  If Length(S) < 10 Then Exit;
  Val(Copy(S, 1, 4), Y, E);
  If E <> 0 Then Exit;
  Val(Copy(S, 6, 2), M, E);
  If (E <> 0) Or (M < 1) Or (M > 12) Then Exit;
  Val(Copy(S, 9, 2), D, E);
  If (E <> 0) Or (D < 1) Or (D > 31) Then Exit;
  If (Length(S) >= 16) And (S[11] = 'T') Then
  Begin
    Val(Copy(S, 12, 2), H, E);
    If E = 0 Then Val(Copy(S, 15, 2), Mi, E);
    If E = 0 Then Sec := H * 3600 + Mi * 60;
  End;
  JDate := DaysFromCivil(Y, M, D);
End;

Function JField(Ctx : LongInt; Const S : String) : LongInt;
Begin
  JField := jfNone;
  If Ctx = jcCur Then
  Begin
    If S = 'temperature_2m' Then JField := jfTemp
    Else If S = 'relative_humidity_2m' Then JField := jfHum
    Else If S = 'apparent_temperature' Then JField := jfFeel
    Else If S = 'weather_code' Then JField := jfCode
    Else If S = 'wind_speed_10m' Then JField := jfWind
    Else If S = 'is_day' Then JField := jfIsDay
    Else If S = 'time' Then JField := jfTime;
  End
  Else If Ctx = jcDay Then
  Begin
    If S = 'time' Then JField := jfDTime
    Else If S = 'weather_code' Then JField := jfDCode
    Else If S = 'temperature_2m_max' Then JField := jfDMax
    Else If S = 'temperature_2m_min' Then JField := jfDMin;
  End;
End;

{ une valeur numerique (dixiemes) pour le lieu JLoc }
Procedure JPutNum(Fld, Idx, V : LongInt);
Begin
  If (JLoc < 0) Or (JLoc >= JMaxLoc) Then Exit;
  Case Fld Of
    jfTemp : Begin JL^[JLoc].Temp := V; JL^[JLoc].Ok := JL^[JLoc].Ok Or 1; End;
    jfHum : JL^[JLoc].Hum := (V + 5) Div 10;
    jfFeel : JL^[JLoc].Feel := V;
    jfCode : Begin JL^[JLoc].Code := V Div 10; JL^[JLoc].Ok := JL^[JLoc].Ok Or 2; End;
    jfWind : JL^[JLoc].Wind := V;
    jfIsDay : JL^[JLoc].IsDay := V Div 10;
    jfUtc : JL^[JLoc].UtcOfs := V Div 10;
    jfDCode, jfDMax, jfDMin :
      If (Idx >= 0) And (Idx < MeDays) Then
      Begin
        If Fld = jfDCode Then JL^[JLoc].DCode[Idx] := V Div 10
        Else If Fld = jfDMax Then JL^[JLoc].DMax[Idx] := V
        Else JL^[JLoc].DMin[Idx] := V;
        If Idx + 1 > JL^[JLoc].DN Then JL^[JLoc].DN := Idx + 1;
      End;
  End;
End;

Procedure JPutStr(Fld, Idx : LongInt; Const S : String);
Var D, Sec : LongInt;
Begin
  If Fld = jfReason Then
  Begin
    JReason := Copy(S, 1, 80);
    Exit;
  End;
  If (JLoc < 0) Or (JLoc >= JMaxLoc) Then Exit;
  D := JDate(S, Sec);
  If D = 0 Then Exit;
  If Fld = jfTime Then JL^[JLoc].CurT := D * 86400 + Sec
  Else If (Fld = jfDTime) And (Idx >= 0) And (Idx < MeDays) Then JL^[JLoc].DDay[Idx] := D;
End;

{ une valeur JSON ; Ctx : ou on est ; Fld : champ vise ; Idx : rang dans un tableau }
Procedure JValue(Ctx, Fld, Idx : LongInt);
Var N, Sub, F2, V : LongInt; S : String; Nul : Boolean;
Begin
  If JBad Then Exit;
  JWs;
  If JP >= JN Then
  Begin
    JBad := True;
    Exit;
  End;
  Case JB^[JP] Of
    123 :                          { objet }
      Begin
        Inc(JP);
        If Ctx = jcTop Then
        Begin
          { un seul lieu (ou une erreur) : l'objet du sommet }
          JLoc := 0;
          If JLocN < 1 Then JLocN := 1;
          Ctx := jcLoc;
        End;
        JWs;
        If (JP < JN) And (JB^[JP] = 125) Then
        Begin
          Inc(JP);
          Exit;
        End;
        Repeat
          If Not JStr(S) Then Exit;
          JWs;
          If (JP >= JN) Or (JB^[JP] <> 58) Then
          Begin
            JBad := True;
            Exit;
          End;
          Inc(JP);
          Sub := jcSkip; F2 := jfNone;
          Case Ctx Of
            jcLoc : If S = 'current' Then Sub := jcCur
                    Else If S = 'daily' Then Sub := jcDay
                    Else If S = 'utc_offset_seconds' Then
                    Begin
                      Sub := jcLoc; F2 := jfUtc;
                    End
                    Else If S = 'error' Then F2 := jfErr
                    Else If S = 'reason' Then F2 := jfReason;
            jcCur, jcDay : Begin
                             Sub := Ctx; F2 := JField(Ctx, S);
                           End;
          End;
          JValue(Sub, F2, -1);
          If JBad Then Exit;
          JWs;
          If JP >= JN Then
          Begin
            JBad := True;
            Exit;
          End;
          If JB^[JP] = 44 Then Inc(JP)
          Else If JB^[JP] = 125 Then
          Begin
            Inc(JP);
            Exit;
          End
          Else
          Begin
            JBad := True;
            Exit;
          End;
        Until JBad;
      End;
    91 :                           { tableau }
      Begin
        Inc(JP);
        N := 0;
        JWs;
        If (JP < JN) And (JB^[JP] = 93) Then
        Begin
          Inc(JP);
          Exit;
        End;
        Repeat
          If Ctx = jcTop Then
          Begin
            { plusieurs lieux : un objet par lieu, dans l'ordre de la demande }
            JLoc := N;
            If N + 1 > JLocN Then JLocN := N + 1;
            JValue(jcLoc, jfNone, N);
          End
          Else JValue(Ctx, Fld, N);
          If JBad Then Exit;
          Inc(N);
          JWs;
          If JP >= JN Then
          Begin
            JBad := True;
            Exit;
          End;
          If JB^[JP] = 44 Then Inc(JP)
          Else If JB^[JP] = 93 Then
          Begin
            Inc(JP);
            Exit;
          End
          Else
          Begin
            JBad := True;
            Exit;
          End;
        Until JBad;
      End;
    34 : If JStr(S) Then JPutStr(Fld, Idx, S);
    116 : Begin                    { true }
            JP := JP + 4;
            If Fld = jfErr Then JErrFlag := 1;
          End;
    102 : JP := JP + 5;            { false }
  Else
    If JNum(V, Nul) Then
    Begin
      If Not Nul Then JPutNum(Fld, Idx, V);
    End;
  End;
End;

{ lit une reponse d'Open-Meteo (un objet ou un tableau d'objets) dans
  A[0..Max-1] ; rend le nombre de lieux lus, -1 si le JSON est mauvais,
  -2 pour une erreur d'Open-Meteo (JReason) }
Function MeParse(Buf : PBytes; Len : LongInt; A : PMeLocs; MaxN : LongInt) : LongInt;
Var K : LongInt;
Begin
  For K := 0 To MaxN - 1 Do MeClearLoc(A^[K]);
  JB := Buf; JN := Len; JP := 0; JLoc := -1; JLocN := 0; JMaxLoc := MaxN; JL := A;
  JErrFlag := 0; JBad := False; JReason := '';
  JValue(jcTop, jfNone, -1);
  If JErrFlag <> 0 Then
  Begin
    MeParse := -2;
    Exit;
  End;
  If JBad Or (JLocN = 0) Then
  Begin
    MeParse := -1;
    Exit;
  End;
  MeParse := JLocN;
End;

{ codes WMO (Open-Meteo, weather_code) -> texte et pictogramme }
Const
  ikSun = 0; ikPart = 1; ikCloud = 2; ikFog = 3; ikDrizzle = 4; ikRain = 5; ikSnow = 6; ikShower = 7; ikStorm = 8;
  ikNone = 9;

Function MeIconOf(C : LongInt) : LongInt;
Begin
  Case C Of
    0 : MeIconOf := ikSun;
    1, 2 : MeIconOf := ikPart;
    3 : MeIconOf := ikCloud;
    45, 48 : MeIconOf := ikFog;
    51, 53, 55, 56, 57 : MeIconOf := ikDrizzle;
    61, 63, 65, 66, 67 : MeIconOf := ikRain;
    71, 73, 75, 77, 85, 86 : MeIconOf := ikSnow;
    80, 81, 82 : MeIconOf := ikShower;
    95, 96, 99 : MeIconOf := ikStorm;
  Else
    If C = MeNone Then MeIconOf := ikNone Else MeIconOf := ikCloud;
  End;
End;

{ texte d'un code (page 850) ; Court : 13 caracteres au plus }
Function MeWmo(C : LongInt; Court : Boolean) : String;
Var S : String;
Begin
  Case C Of
    0 : S := 'Ciel d'#130'gag'#130;
    1 : If Court Then S := 'Peu nuageux' Else S := 'G'#130'n'#130'ralement d'#130'gag'#130;
    2 : If Court Then S := 'Nuageux' Else S := 'Partiellement nuageux';
    3 : S := 'Couvert';
    45 : S := 'Brouillard';
    48 : If Court Then S := 'Brouillard' Else S := 'Brouillard givrant';
    51 : If Court Then S := 'Bruine' Else S := 'Bruine faible';
    53 : If Court Then S := 'Bruine' Else S := 'Bruine mod'#130'r'#130'e';
    55 : If Court Then S := 'Bruine' Else S := 'Bruine dense';
    56, 57 : If Court Then S := 'Bruine vergl.' Else S := 'Bruine vergla'#135'ante';
    61 : If Court Then S := 'Pluie' Else S := 'Pluie faible';
    63 : If Court Then S := 'Pluie' Else S := 'Pluie mod'#130'r'#130'e';
    65 : If Court Then S := 'Forte pluie' Else S := 'Pluie forte';
    66, 67 : If Court Then S := 'Pluie vergl.' Else S := 'Pluie vergla'#135'ante';
    71 : If Court Then S := 'Neige' Else S := 'Neige faible';
    73 : If Court Then S := 'Neige' Else S := 'Neige mod'#130'r'#130'e';
    75 : If Court Then S := 'Forte neige' Else S := 'Neige forte';
    77 : If Court Then S := 'Grains neige' Else S := 'Grains de neige';
    80 : If Court Then S := 'Averses' Else S := 'Averses faibles';
    81 : If Court Then S := 'Averses' Else S := 'Averses mod'#130'r'#130'es';
    82 : If Court Then S := 'Fortes averses' Else S := 'Averses violentes';
    85, 86 : If Court Then S := 'Averses neige' Else S := 'Averses de neige';
    95 : S := 'Orage';
    96, 99 : If Court Then S := 'Orage, gr'#136'le' Else S := 'Orage avec gr'#136'le';
  Else
    If C = MeNone Then S := '-' Else S := 'Code ' + IStr(C);
  End;
  If Court And (Length(S) > 14) Then S := Copy(S, 1, 14);
  MeWmo := S;
End;

{ temperature en dixiemes -> "-3" + degre (arrondi) }
Function MeDeg(T : LongInt) : String;
Var V : LongInt;
Begin
  If T = MeNone Then
  Begin
    MeDeg := '--';
    Exit;
  End;
  If T >= 0 Then V := (T + 5) Div 10 Else V := -((-T + 5) Div 10);
  MeDeg := IStr(V) + #248;
End;

{ pays courant : variable COUNTRY (ligne COUNTRY= de CONFIG.SYS, code du
  pays d'OS/2), sinon le Canada (pays par defaut de DOSCALLS) }
Function MeFindPays(Code : LongInt) : LongInt;
Var K : LongInt;
Begin
  MeFindPays := 0;
  For K := 0 To MeNP - 1 Do
    If MePC[K] = Code Then
    Begin
      MeFindPays := K;
      Exit;
    End;
End;


{ etat du canal 0.2, partage par le fil du reseau (MeThread), le fil de
  la source (image) et la fenetre }
Var
  MeD : TMeData;                   { dernieres donnees publiees }
  MeGen : LongInt;                 { + 1 a chaque publication }
  MeState : LongInt;               { 0 : premiere demande ; 1 : donnees ; 2 : echec sans donnees }
  MeBusy : Boolean;                { demande en cours }
  MeErr : String[80];              { raison du dernier echec }
  MeNextMs, MeOkMs, MeReqMs, MeWantMs, MeTries, MeFails, MeOkN : LongInt;
  MeHostS : String[80];            { serveur interroge (api.open-meteo.com ou METEOHOTE) }
  MeTls : Boolean;                 { derniere demande reussie en HTTPS }
{ ---- fin du canal 0.2 : donnees ---- }
{ ---- debut du canal 0.2 : image ---- }
{ ==================================================================== }
{ Canal 0.2 "Meteo" : image calculee (fil de la source)                 }
{ Tout est dessine dans une image de reference de 640 x 480 (BGR, de    }
{ haut en bas) : remplissage de polygones avec couverture (4 sous-      }
{ lignes par rangee, bords horizontaux exacts : contours adoucis),      }
{ ellipses, membres, texte 8 x 16 agrandi en douceur. Le fond d'un      }
{ segment (carte, tableaux) est garde dans MeCache ; a chaque image on  }
{ y ajoute la presentatrice, le bandeau defilant et l'heure, puis on    }
{ ramene l'image a la taille du cadre (bilineaire) et, en 16 couleurs,  }
{ on la trame comme le canal 0.1.                                       }
{ ==================================================================== }

Const
  MeCW = 640; MeCH = 480;
  MeMaxPt = 720;

Var
  MeCan, MeCache, MeMapBuf : PBytes;
  MeCov : Array[0..MeCW] Of LongInt;
  MeCx0, MeCx1 : LongInt;
  MePX, MePY : Array[0..MeMaxPt - 1] Of LongInt;    { seiziemes de point }
  MeNPt : LongInt;
  MeXS : Array[0..255] Of LongInt;
  MeRnd : LongInt;
  MeMapX0, MeMapY0, MeMapW, MeMapH : LongInt;       { carte gardee dans MeMapBuf }

Function MeRand(N : LongInt) : LongInt;
Begin
  MeRnd := MeRnd * 1103515245 + 12345;
  If N <= 0 Then MeRand := 0 Else MeRand := ((MeRnd Shr 8) And $FFFFFF) Mod N;
End;

Function MeSin(D : LongInt) : LongInt;
Begin
  D := D Mod 360;
  If D < 0 Then D := D + 360;
  If D <= 90 Then MeSin := MeSinT[D]
  Else If D <= 180 Then MeSin := MeSinT[180 - D]
  Else If D <= 270 Then MeSin := -MeSinT[D - 180]
  Else MeSin := -MeSinT[360 - D];
End;

Function MeCos(D : LongInt) : LongInt;
Begin
  MeCos := MeSin(D + 90);
End;

{ angle (degres, 0 a droite, 90 en bas) du vecteur Dx, Dy }
Function MeAtan2(Dy, Dx : LongInt) : LongInt;
Var Ax, Ay, A : LongInt;
Begin
  Ax := Abs(Dx); Ay := Abs(Dy);
  If (Ax = 0) And (Ay = 0) Then
  Begin
    MeAtan2 := 0;
    Exit;
  End;
  If Ax >= Ay Then A := (MeAtT[Ay * 64 Div Ax] + 8) Div 16
  Else A := 90 - (MeAtT[Ax * 64 Div Ay] + 8) Div 16;
  If Dx < 0 Then A := 180 - A;
  If Dy < 0 Then A := 360 - A;
  MeAtan2 := A Mod 360;
End;

{ melange d'un point : C = $RRGGBB, A = 0..256 }
Procedure MeMix(O, C, A : LongInt);
Var V : LongInt;
Begin
  V := MeCan^[O]; MeCan^[O] := V + ((C And 255) - V) * A Div 256;
  V := MeCan^[O + 1]; MeCan^[O + 1] := V + (((C Shr 8) And 255) - V) * A Div 256;
  V := MeCan^[O + 2]; MeCan^[O + 2] := V + (((C Shr 16) And 255) - V) * A Div 256;
End;

Function MeLerpC(C1, C2, T, N : LongInt) : LongInt;
Var R, G, B : LongInt;
Begin
  If N <= 0 Then N := 1;
  R := ((C1 Shr 16) And 255) + ((((C2 Shr 16) And 255) - ((C1 Shr 16) And 255)) * T) Div N;
  G := ((C1 Shr 8) And 255) + ((((C2 Shr 8) And 255) - ((C1 Shr 8) And 255)) * T) Div N;
  B := (C1 And 255) + (((C2 And 255) - (C1 And 255)) * T) Div N;
  MeLerpC := (R Shl 16) Or (G Shl 8) Or B;
End;

Procedure MeRect(X1, Y1, X2, Y2, C, A : LongInt);
Var X, Y, O, B, G, R : LongInt;
Begin
  If X1 < 0 Then X1 := 0;
  If Y1 < 0 Then Y1 := 0;
  If X2 > MeCW - 1 Then X2 := MeCW - 1;
  If Y2 > MeCH - 1 Then Y2 := MeCH - 1;
  If (X2 < X1) Or (Y2 < Y1) Then Exit;
  B := C And 255; G := (C Shr 8) And 255; R := (C Shr 16) And 255;
  For Y := Y1 To Y2 Do
  Begin
    O := (Y * MeCW + X1) * 3;
    If A >= 256 Then
      For X := X1 To X2 Do
      Begin
        MeCan^[O] := B; MeCan^[O + 1] := G; MeCan^[O + 2] := R;
        O := O + 3;
      End
    Else
      For X := X1 To X2 Do
      Begin
        MeMix(O, C, A);
        O := O + 3;
      End;
  End;
End;

{ degrade vertical de C1 (haut) a C2 (bas) }
Procedure MeGradV(X1, Y1, X2, Y2, C1, C2 : LongInt);
Var Y : LongInt;
Begin
  For Y := Y1 To Y2 Do MeRect(X1, Y, X2, Y, MeLerpC(C1, C2, Y - Y1, Y2 - Y1), 256);
End;

{ ---- polygones avec couverture ---- }

Procedure MeSpan(Xa, Xb : LongInt);
Var Ia, Ib, K : LongInt;
Begin
  If Xa < 0 Then Xa := 0;
  If Xb > MeCW * 16 Then Xb := MeCW * 16;
  If Xb <= Xa Then Exit;
  Ia := Xa Shr 4; Ib := Xb Shr 4;
  If Ia < MeCx0 Then MeCx0 := Ia;
  If Ib > MeCx1 Then MeCx1 := Ib;
  If Ia = Ib Then MeCov[Ia] := MeCov[Ia] + (Xb - Xa) * 4
  Else
  Begin
    MeCov[Ia] := MeCov[Ia] + (16 - (Xa And 15)) * 4;
    For K := Ia + 1 To Ib - 1 Do MeCov[K] := MeCov[K] + 64;
    MeCov[Ib] := MeCov[Ib] + (Xb And 15) * 4;
  End;
End;

Procedure MeFlush(Y, C, A : LongInt);
Var X, O, V, B, G, R : LongInt;
Begin
  If MeCx1 > MeCW - 1 Then MeCx1 := MeCW - 1;
  If (Y >= 0) And (Y < MeCH) And (MeCx0 <= MeCx1) Then
  Begin
    B := C And 255; G := (C Shr 8) And 255; R := (C Shr 16) And 255;
    O := (Y * MeCW + MeCx0) * 3;
    For X := MeCx0 To MeCx1 Do
    Begin
      V := MeCov[X];
      If V > 0 Then
      Begin
        If V > 256 Then V := 256;
        If A < 256 Then V := V * A Div 256;
        If V >= 252 Then
        Begin
          MeCan^[O] := B; MeCan^[O + 1] := G; MeCan^[O + 2] := R;
        End
        Else MeMix(O, C, V);
        MeCov[X] := 0;
      End;
      O := O + 3;
    End;
  End;
  If MeCx0 <= MeCx1 Then
    For X := MeCx0 To MeCx1 Do MeCov[X] := 0;
  MeCov[MeCW] := 0;
  MeCx0 := MeCW; MeCx1 := -1;
End;

Procedure MePt16(X, Y : LongInt);
Begin
  If MeNPt < MeMaxPt Then
  Begin
    MePX[MeNPt] := X; MePY[MeNPt] := Y;
    Inc(MeNPt);
  End;
End;

Procedure MePt(X, Y : LongInt);
Begin
  MePt16(X * 16, Y * 16);
End;

{ remplit le polygone MePX/MePY (regle pair-impair), couleur C, opacite A }
Procedure MeFill(C, A : LongInt);
Var Y, S, Sy, I, J, NX, K, T, Y0, Y1, Ya, Yb : LongInt; Go : Boolean;
Begin
  If MeNPt < 3 Then
  Begin
    MeNPt := 0;
    Exit;
  End;
  Ya := MePY[0]; Yb := Ya;
  For I := 1 To MeNPt - 1 Do
  Begin
    If MePY[I] < Ya Then Ya := MePY[I];
    If MePY[I] > Yb Then Yb := MePY[I];
  End;
  If Ya < 0 Then Y0 := 0 Else Y0 := Ya Div 16;
  Y1 := (Yb + 15) Div 16;
  If Y1 > MeCH - 1 Then Y1 := MeCH - 1;
  MeCx0 := MeCW; MeCx1 := -1;
  For Y := Y0 To Y1 Do
  Begin
    For S := 0 To 3 Do
    Begin
      Sy := Y * 16 + S * 4 + 2;
      NX := 0; J := MeNPt - 1;
      For I := 0 To MeNPt - 1 Do
      Begin
        If ((MePY[I] <= Sy) And (MePY[J] > Sy)) Or ((MePY[J] <= Sy) And (MePY[I] > Sy)) Then
          If NX < 256 Then
          Begin
            MeXS[NX] := MePX[I] + (Sy - MePY[I]) * (MePX[J] - MePX[I]) Div (MePY[J] - MePY[I]);
            Inc(NX);
          End;
        J := I;
      End;
      For I := 1 To NX - 1 Do
      Begin
        T := MeXS[I]; K := I - 1;
        Go := True;
        While Go Do
        Begin
          If K < 0 Then Go := False
          Else If MeXS[K] <= T Then Go := False
          Else
          Begin
            MeXS[K + 1] := MeXS[K];
            Dec(K);
          End;
        End;
        MeXS[K + 1] := T;
      End;
      I := 0;
      While I + 1 < NX Do
      Begin
        MeSpan(MeXS[I], MeXS[I + 1]);
        I := I + 2;
      End;
    End;
    MeFlush(Y, C, A);
  End;
  MeNPt := 0;
End;

{ ajoute un arc d'ellipse (centre et rayons en seiziemes, rotation Ang) }
Procedure MeArc16(Cx, Cy, Rx, Ry, Ang, A1, A2, Stp : LongInt);
Var T, Px, Py, Ca, Sa : LongInt;
Begin
  Ca := MeCos(Ang); Sa := MeSin(Ang);
  T := A1;
  Repeat
    If T > A2 Then T := A2;
    Px := Rx * MeCos(T) Div 4096; Py := Ry * MeSin(T) Div 4096;
    MePt16(Cx + (Px * Ca - Py * Sa) Div 4096, Cy + (Px * Sa + Py * Ca) Div 4096);
    If T >= A2 Then Break;
    T := T + Stp;
  Until False;
End;

Function MeStep(R16 : LongInt) : LongInt;
Begin
  If R16 > 640 Then MeStep := 5
  Else If R16 > 320 Then MeStep := 8
  Else If R16 > 128 Then MeStep := 12
  Else MeStep := 20;
End;

{ ellipse pleine (seiziemes), tournee de Ang degres }
Procedure MeEll16(Cx, Cy, Rx, Ry, Ang, C, A : LongInt);
Var S : LongInt;
Begin
  If Rx > Ry Then S := MeStep(Rx) Else S := MeStep(Ry);
  MeNPt := 0;
  MeArc16(Cx, Cy, Rx, Ry, Ang, 0, 360 - S, S);
  MeFill(C, A);
End;

Procedure MeEll(Cx, Cy, Rx, Ry, C : LongInt);
Begin
  MeEll16(Cx * 16, Cy * 16, Rx * 16, Ry * 16, 0, C, 256);
End;

{ membre : de (X, Y) dans la direction Ang sur Len, rayons R1 puis R2
  (seiziemes) ; rend le bout dans X, Y }
Procedure MeLimb(Var X, Y : LongInt; Ang, Len, R1, R2, C : LongInt);
Var Ex, Ey : LongInt;
Begin
  Ex := X + Len * MeCos(Ang) Div 4096; Ey := Y + Len * MeSin(Ang) Div 4096;
  MeNPt := 0;
  MeArc16(Ex, Ey, R2, R2, 0, Ang - 90, Ang + 90, 15);
  MeArc16(X, Y, R1, R1, 0, Ang + 90, Ang + 270, 15);
  MeFill(C, 256);
  X := Ex; Y := Ey;
End;

{ trait epais de (X1, Y1) a (X2, Y2), rayon R (seiziemes) }
Procedure MeSeg16(X1, Y1, X2, Y2, R, C, A : LongInt);
Var An : LongInt;
Begin
  An := MeAtan2(Y2 - Y1, X2 - X1);
  MeNPt := 0;
  MeArc16(X2, Y2, R, R, 0, An - 90, An + 90, 30);
  MeArc16(X1, Y1, R, R, 0, An + 90, An + 270, 30);
  MeFill(C, A);
End;

{ rectangle a coins arrondis (seiziemes) }
Procedure MeRound16(X1, Y1, X2, Y2, R, C, A : LongInt);
Begin
  MeNPt := 0;
  MeArc16(X2 - R, Y1 + R, R, R, 0, 270, 360, 15);
  MeArc16(X2 - R, Y2 - R, R, R, 0, 0, 90, 15);
  MeArc16(X1 + R, Y2 - R, R, R, 0, 90, 180, 15);
  MeArc16(X1 + R, Y1 + R, R, R, 0, 180, 270, 15);
  MeFill(C, A);
End;

Procedure MeRound(X1, Y1, X2, Y2, R, C, A : LongInt);
Begin
  MeRound16(X1 * 16, Y1 * 16, X2 * 16 + 16, Y2 * 16 + 16, R * 16, C, A);
End;

{ croissant de lune (seiziemes) }
Procedure MeMoon16(Cx, Cy, R, C : LongInt);
Var T, Px, Py, Ca, Sa, Ang : LongInt;
Begin
  Ang := -35;
  Ca := MeCos(Ang); Sa := MeSin(Ang);
  MeNPt := 0;
  T := 51;
  While T <= 309 Do
  Begin
    Px := R * MeCos(T) Div 4096; Py := R * MeSin(T) Div 4096;
    MePt16(Cx + (Px * Ca - Py * Sa) Div 4096, Cy + (Px * Sa + Py * Ca) Div 4096);
    T := T + 12;
  End;
  { bord interieur : la moitie gauche du cercle decale, en revenant }
  T := 282;
  While T >= 78 Do
  Begin
    Px := R * 45 Div 100 + (R * 80 Div 100) * MeCos(T) Div 4096; Py := (R * 80 Div 100) * MeSin(T) Div 4096;
    MePt16(Cx + (Px * Ca - Py * Sa) Div 4096, Cy + (Px * Sa + Py * Ca) Div 4096);
    T := T - 12;
  End;
  MeFill(C, 256);
End;

{ ---- texte (police 8 x 16 de l'ecran, page 850) ---- }

Procedure MeText(X, Y : LongInt; Const S : String; C : LongInt);
Var I, R, K, Bits, O, Px, Py : LongInt;
Begin
  If FontH = 0 Then Exit;
  For I := 1 To Length(S) Do
    For R := 0 To FontH - 1 Do
    Begin
      Bits := Font[Ord(S[I]) * FontH + R];
      Py := Y + R;
      If (Bits <> 0) And (Py >= 0) And (Py < MeCH) Then
        For K := 0 To 7 Do
          If (Bits And ($80 Shr K)) <> 0 Then
          Begin
            Px := X + (I - 1) * 8 + K;
            If (Px >= 0) And (Px < MeCW) Then
            Begin
              O := (Py * MeCW + Px) * 3;
              MeCan^[O] := C And 255; MeCan^[O + 1] := (C Shr 8) And 255; MeCan^[O + 2] := (C Shr 16) And 255;
            End;
          End;
    End;
End;

Function MeGlyph(Ch, X, Y : LongInt) : LongInt;
Begin
  If (X < 0) Or (X > 7) Or (Y < 0) Or (Y >= FontH) Then MeGlyph := 0
  Else If (Font[Ch * FontH + Y] And ($80 Shr X)) <> 0 Then MeGlyph := 1
  Else MeGlyph := 0;
End;

{ texte agrandi de Zq / 4 (6 : x 1,5 ; 8 : x 2...), contours adoucis }
Procedure MeTextZ(X, Y, Zq : LongInt; Const S : String; C : LongInt);
Var I, Ch, Gw, Gh, Px, Py, U, V, Ix, Iy, Fx, Fy, W, A, O, Ox, Oy : LongInt;
Begin
  If FontH = 0 Then Exit;
  If Zq <= 4 Then
  Begin
    MeText(X, Y, S, C);
    Exit;
  End;
  Gw := 8 * Zq Div 4; Gh := FontH * Zq Div 4;
  For I := 1 To Length(S) Do
  Begin
    Ch := Ord(S[I]);
    Ox := X + (I - 1) * Gw;
    If (Ch <> 32) And (Ox + Gw > 0) And (Ox < MeCW) Then
      For Py := 0 To Gh - 1 Do
      Begin
        Oy := Y + Py;
        If (Oy >= 0) And (Oy < MeCH) Then
        Begin
          V := ((2 * Py + 1) * 32) Div Zq - 8;
          Iy := (V + 160) Div 16 - 10; Fy := V - Iy * 16;
          For Px := 0 To Gw - 1 Do
            If (Ox + Px >= 0) And (Ox + Px < MeCW) Then
            Begin
              U := ((2 * Px + 1) * 32) Div Zq - 8;
              Ix := (U + 160) Div 16 - 10; Fx := U - Ix * 16;
              W := MeGlyph(Ch, Ix, Iy) * (16 - Fx) * (16 - Fy) + MeGlyph(Ch, Ix + 1, Iy) * Fx * (16 - Fy) +
                   MeGlyph(Ch, Ix, Iy + 1) * (16 - Fx) * Fy + MeGlyph(Ch, Ix + 1, Iy + 1) * Fx * Fy;
              A := (W - 80) * 256 Div 96;
              If A > 0 Then
              Begin
                If A > 256 Then A := 256;
                O := (Oy * MeCW + Ox + Px) * 3;
                MeMix(O, C, A);
              End;
            End;
        End;
      End;
  End;
End;

Function MeTW(Const S : String; Zq : LongInt) : LongInt;
Begin
  MeTW := Length(S) * 8 * Zq Div 4;
End;

{ texte avec ombre portee }
Procedure MeTextS(X, Y, Zq : LongInt; Const S : String; C, Sh : LongInt);
Var D : LongInt;
Begin
  D := Zq Div 5;
  If D < 1 Then D := 1;
  MeTextZ(X + D, Y + D, Zq, S, Sh);
  MeTextZ(X, Y, Zq, S, C);
End;

Procedure MeTextC(Cx, Y, Zq : LongInt; Const S : String; C, Sh : LongInt);
Begin
  MeTextS(Cx - MeTW(S, Zq) Div 2, Y, Zq, S, C, Sh);
End;

{ ---- pictogrammes ---- }

Procedure MeSun16(Cx, Cy, R : LongInt);
Var K, A : LongInt;
Begin
  For K := 0 To 7 Do
  Begin
    A := K * 45 + 22;
    MeNPt := 0;
    MePt16(Cx + R * MeCos(A) Div 4096, Cy + R * MeSin(A) Div 4096);
    MePt16(Cx + (R * 64 Div 100) * MeCos(A + 15) Div 4096, Cy + (R * 64 Div 100) * MeSin(A + 15) Div 4096);
    MePt16(Cx + (R * 64 Div 100) * MeCos(A - 15) Div 4096, Cy + (R * 64 Div 100) * MeSin(A - 15) Div 4096);
    MeFill($FFB424, 256);
  End;
  MeEll16(Cx, Cy, R * 60 Div 100, R * 60 Div 100, 0, $FFA01E, 256);
  MeEll16(Cx - R * 3 Div 100, Cy - R * 3 Div 100, R * 51 Div 100, R * 51 Div 100, 0, $FFD83C, 256);
End;

{ nuage : Col (blanc ou gris), Sh (ombre) }
Procedure MeCloud16(Cx, Cy, R, Col, Sh : LongInt);
Var K, D, C : LongInt;
Begin
  For K := 0 To 1 Do
  Begin
    If K = 0 Then
    Begin
      D := R Div 10; C := Sh;
    End
    Else
    Begin
      D := 0; C := Col;
    End;
    MeEll16(Cx - R * 48 Div 100 + D, Cy + R * 12 Div 100 + D, R * 40 Div 100, R * 38 Div 100, 0, C, 256);
    MeEll16(Cx - R * 5 Div 100 + D, Cy - R * 16 Div 100 + D, R * 54 Div 100, R * 52 Div 100, 0, C, 256);
    MeEll16(Cx + R * 50 Div 100 + D, Cy + R * 8 Div 100 + D, R * 40 Div 100, R * 38 Div 100, 0, C, 256);
    MeRound16(Cx - R * 86 Div 100 + D, Cy + D, Cx + R * 88 Div 100 + D, Cy + R * 50 Div 100 + D, R * 24 Div 100, C, 256);
  End;
End;

Procedure MeDrop16(X, Y, R : LongInt);
Var W : LongInt;
Begin
  W := R * 7 Div 100;
  If W < 12 Then W := 12;
  MeSeg16(X, Y, X - R * 12 Div 100, Y + R * 30 Div 100, W, $3C8CF0, 256);
End;

Procedure MeFlake16(X, Y, R : LongInt);
Var K, L, W : LongInt;
Begin
  L := R * 16 Div 100;
  W := R * 4 Div 100;
  If W < 8 Then W := 8;
  For K := 0 To 2 Do
    MeSeg16(X - L * MeCos(K * 60 + 90) Div 4096, Y - L * MeSin(K * 60 + 90) Div 4096,
            X + L * MeCos(K * 60 + 90) Div 4096, Y + L * MeSin(K * 60 + 90) Div 4096, W, $F4FAFF, 256);
End;

{ pictogramme K au centre (Cx, Cy), rayon R (points) ; Night : lune }
Procedure MeIcon(K, Cx, Cy, R : LongInt; Night : Boolean);
Var X, Y, Q : LongInt;
Begin
  X := Cx * 16; Y := Cy * 16; Q := R * 16;
  Case K Of
    ikSun : If Night Then MeMoon16(X, Y, Q * 70 Div 100, $F4EEB0) Else MeSun16(X, Y, Q);
    ikPart, ikShower :
      Begin
        If Night Then MeMoon16(X - Q * 28 Div 100, Y - Q * 30 Div 100, Q * 52 Div 100, $F4EEB0)
        Else MeSun16(X - Q * 30 Div 100, Y - Q * 30 Div 100, Q * 70 Div 100);
        If K = ikPart Then MeCloud16(X + Q * 14 Div 100, Y + Q * 16 Div 100, Q * 74 Div 100, $FFFFFF, $B4C0CE)
        Else
        Begin
          MeCloud16(X + Q * 12 Div 100, Y - Q * 2 Div 100, Q * 72 Div 100, $FFFFFF, $B4C0CE);
          MeDrop16(X - Q * 10 Div 100, Y + Q * 48 Div 100, Q);
          MeDrop16(X + Q * 30 Div 100, Y + Q * 48 Div 100, Q);
        End;
      End;
    ikCloud :
      Begin
        MeCloud16(X + Q * 22 Div 100, Y - Q * 22 Div 100, Q * 56 Div 100, $D6DEE8, $98A6B6);
        MeCloud16(X - Q * 6 Div 100, Y + Q * 6 Div 100, Q * 82 Div 100, $FFFFFF, $AAB6C4);
      End;
    ikFog :
      Begin
        MeCloud16(X, Y - Q * 22 Div 100, Q * 66 Div 100, $E6EAF0, $A8B2BE);
        MeRound16(X - Q * 78 Div 100, Y + Q * 30 Div 100, X + Q * 70 Div 100, Y + Q * 42 Div 100, Q * 6 Div 100 + 8, $C8D0DA, 256);
        MeRound16(X - Q * 60 Div 100, Y + Q * 52 Div 100, X + Q * 84 Div 100, Y + Q * 64 Div 100, Q * 6 Div 100 + 8, $C8D0DA, 256);
        MeRound16(X - Q * 84 Div 100, Y + Q * 74 Div 100, X + Q * 50 Div 100, Y + Q * 86 Div 100, Q * 6 Div 100 + 8, $C8D0DA, 256);
      End;
    ikDrizzle, ikRain :
      Begin
        MeCloud16(X, Y - Q * 22 Div 100, Q * 82 Div 100, $F0F4F8, $A0ACBA);
        If K = ikRain Then
        Begin
          MeDrop16(X - Q * 40 Div 100, Y + Q * 46 Div 100, Q);
          MeDrop16(X, Y + Q * 50 Div 100, Q);
          MeDrop16(X + Q * 40 Div 100, Y + Q * 46 Div 100, Q);
        End
        Else
        Begin
          MeEll16(X - Q * 38 Div 100, Y + Q * 56 Div 100, Q * 8 Div 100 + 6, Q * 8 Div 100 + 6, 0, $3C8CF0, 256);
          MeEll16(X - Q * 6 Div 100, Y + Q * 74 Div 100, Q * 8 Div 100 + 6, Q * 8 Div 100 + 6, 0, $3C8CF0, 256);
          MeEll16(X + Q * 28 Div 100, Y + Q * 56 Div 100, Q * 8 Div 100 + 6, Q * 8 Div 100 + 6, 0, $3C8CF0, 256);
          MeEll16(X + Q * 50 Div 100, Y + Q * 76 Div 100, Q * 8 Div 100 + 6, Q * 8 Div 100 + 6, 0, $3C8CF0, 256);
        End;
      End;
    ikSnow :
      Begin
        MeCloud16(X, Y - Q * 22 Div 100, Q * 82 Div 100, $F0F4F8, $A0ACBA);
        MeFlake16(X - Q * 42 Div 100, Y + Q * 58 Div 100, Q);
        MeFlake16(X + Q * 2 Div 100, Y + Q * 72 Div 100, Q);
        MeFlake16(X + Q * 44 Div 100, Y + Q * 56 Div 100, Q);
      End;
    ikStorm :
      Begin
        MeCloud16(X, Y - Q * 24 Div 100, Q * 84 Div 100, $7A8494, $4E5866);
        MeNPt := 0;
        MePt16(X + Q * 8 Div 100, Y + Q * 14 Div 100);
        MePt16(X - Q * 26 Div 100, Y + Q * 62 Div 100);
        MePt16(X - Q * 2 Div 100, Y + Q * 60 Div 100);
        MePt16(X - Q * 16 Div 100, Y + Q * 100 Div 100);
        MePt16(X + Q * 30 Div 100, Y + Q * 46 Div 100);
        MePt16(X + Q * 6 Div 100, Y + Q * 48 Div 100);
        MePt16(X + Q * 24 Div 100, Y + Q * 14 Div 100);
        MeFill($FFD21E, 256);
      End;
  Else
    MeEll16(X, Y, Q Div 3, Q Div 3, 0, $808890, 160);
  End;
End;

{ ---- carte du monde (projection de Miller, 80 N a 58 S) ---- }

Function MeMilV(Lat10 : LongInt) : LongInt;
Var I, F : LongInt;
Begin
  If Lat10 < -600 Then Lat10 := -600;
  If Lat10 > 849 Then Lat10 := 849;
  I := (Lat10 + 600) Div 10; F := (Lat10 + 600) Mod 10;
  MeMilV := MeMil[I] + (MeMil[I + 1] - MeMil[I]) * F Div 10;
End;

{ point de la carte (seiziemes) d'une position en dixiemes de degre }
Procedure MeProj(Lon10, Lat10 : LongInt; Var X, Y : LongInt);
Var T, B : LongInt;
Begin
  T := MeMilV(800); B := MeMilV(-580);
  X := MeMapX0 * 16 + (Lon10 + 1800) * MeMapW * 16 Div 3600;
  Y := MeMapY0 * 16 + (T - MeMilV(Lat10)) * MeMapH * 16 Div (T - B);
End;

{ dessine la carte dans le rectangle (X0, Y0, W, H) ; gardee dans MeMapBuf }
Procedure MeMap(X0, Y0, W, H : LongInt);
Var K, I, J, N, P, X, Y, C, Pass : LongInt;
Begin
  If (MeMapBuf <> Nil) And (X0 = MeMapX0) And (Y0 = MeMapY0) And (W = MeMapW) And (H = MeMapH) Then
  Begin
    For Y := 0 To H - 1 Do Move(MeMapBuf^[Y * W * 3], MeCan^[((Y0 + Y) * MeCW + X0) * 3], W * 3);
    Exit;
  End;
  MeMapX0 := X0; MeMapY0 := Y0; MeMapW := W; MeMapH := H;
  MeGradV(X0, Y0, X0 + W - 1, Y0 + H - 1, $1A4A86, $2E78BC);
  { meridiens et paralleles tous les 30 degres }
  For K := -5 To 5 Do
  Begin
    MeProj(K * 300, 0, X, Y);
    MeRect(X Div 16, Y0, X Div 16, Y0 + H - 1, $5A9AD8, 70);
  End;
  For K := -1 To 2 Do
  Begin
    MeProj(0, K * 300, X, Y);
    MeRect(X0, Y Div 16, X0 + W - 1, Y Div 16, $5A9AD8, 70);
  End;
  { terres : ombre puis couleur ; lacs et mers interieures }
  For Pass := 0 To 2 Do
  Begin
    P := 0;
    For K := 0 To MeMapNP - 1 Do
    Begin
      N := MeMapCnt[K];
      If ((Pass < 2) And (K < MeMapLake)) Or ((Pass = 2) And (K >= MeMapLake)) Then
      Begin
        MeNPt := 0;
        For I := 0 To N - 1 Do
        Begin
          J := (P + I) * 2;
          MeProj(MeMapD[J], MeMapD[J + 1], X, Y);
          If Pass = 0 Then MePt16(X + 24, Y + 32) Else MePt16(X, Y);
        End;
        Case Pass Of
          0 : C := $10335E;
          1 : C := $79B85C;
        Else
          C := $2A68AA;
        End;
        If Pass = 0 Then MeFill(C, 150) Else MeFill(C, 256);
      End;
      P := P + N;
    End;
  End;
  MeRect(X0, Y0, X0 + W - 1, Y0, $0C2A50, 256);
  MeRect(X0, Y0 + H - 1, X0 + W - 1, Y0 + H - 1, $0C2A50, 256);
  If MeMapBuf <> Nil Then
    For Y := 0 To H - 1 Do Move(MeCan^[((Y0 + Y) * MeCW + X0) * 3], MeMapBuf^[Y * W * 3], W * 3);
End;

{ ---- la presentatrice (dessin anime, cheveux blonds) ---- }

Const
  mpPoint = 0; mpPresent = 1; mpHands = 2; mpSorry = 3;
  { couleurs }
  McSkin = $F7CFAE; McSkinSh = $E9B08C; McSkinDk = $C98A6A;
  McHair = $F2CB52; McHairMd = $E0AE36; McHairDk = $BC8A22; McHairHi = $FFE89C;
  McJack = $CF3440; McJackSh = $9E2430; McLapel = $B02A36; McBlouse = $FAF6EE;
  McIris = $3C82D2; McPupil = $1C2438; McLash = $3A2818; McBrow = $B4893A;
  McLips = $D54652; McMouth = $7A1C28;

Var
  MeAL1, MeAL2, MeAR1, MeAR2 : LongInt;        { angles des bras (seiziemes de degre) }
  MeTL1, MeTL2, MeTR1, MeTR2 : LongInt;        { angles voulus (degres) }
  MeGPose : LongInt;

Procedure MeHand(Wx, Wy, Ang, Side : LongInt);
Var Hx, Hy : LongInt;
Begin
  { manchette blanche, main ouverte, pouce }
  MeEll16(Wx, Wy, 4 * 16, 11 * 16, Ang, McBlouse, 256);
  Hx := Wx + (10 * 16) * MeCos(Ang) Div 4096; Hy := Wy + (10 * 16) * MeSin(Ang) Div 4096;
  MeEll16(Hx, Hy, 12 * 16, 8 * 16, Ang, McSkin, 256);
  MeEll16(Hx + (6 * 16) * MeCos(Ang - 90 * Side) Div 4096 - (3 * 16) * MeCos(Ang) Div 4096,
          Hy + (6 * 16) * MeSin(Ang - 90 * Side) Div 4096 - (3 * 16) * MeSin(Ang) Div 4096,
          6 * 16, 4 * 16, Ang - 50 * Side, McSkin, 256);
  MeSeg16(Hx + (2 * 16) * MeCos(Ang) Div 4096, Hy + (2 * 16) * MeSin(Ang) Div 4096,
          Hx + (9 * 16) * MeCos(Ang) Div 4096, Hy + (9 * 16) * MeSin(Ang) Div 4096, 12, McSkinSh, 200);
End;

Procedure MeArm(Sx, Sy, A1, A2, Side : LongInt);
Var X, Y : LongInt;
Begin
  X := Sx * 16; Y := Sy * 16;
  MeLimb(X, Y, A1, 58 * 16, 15 * 16, 12 * 16, McJack);
  MeLimb(X, Y, A2, 52 * 16, 12 * 16, 10 * 16, McJack);
  MeHand(X, Y, A2, Side);
End;

{ Cx : milieu ; Blink : yeux fermes ; Mouth : 0 (sourire) a 3 (ouverte) }
Procedure MeGirl(Cx, Blink, Mouth : LongInt; Sad : Boolean);
Var K, Ex, D, Lv : LongInt;
Begin
  { cheveux de derriere }
  MeEll(Cx, 148, 54, 62, McHairDk);
  MeNPt := 0;
  MePt(Cx - 54, 140); MePt(Cx - 60, 190); MePt(Cx - 60, 232); MePt(Cx - 52, 262); MePt(Cx - 30, 258);
  MePt(Cx + 30, 258); MePt(Cx + 52, 262); MePt(Cx + 60, 232); MePt(Cx + 60, 190); MePt(Cx + 54, 140);
  MeFill(McHairDk, 256);
  { veste, chemisier, revers }
  MeNPt := 0;
  MePt(Cx - 24, 218); MePt(Cx + 24, 218); MePt(Cx + 50, 228); MePt(Cx + 64, 244); MePt(Cx + 68, 282);
  MePt(Cx + 62, 332); MePt(Cx + 56, 376); MePt(Cx + 60, 422); MePt(Cx + 62, 480); MePt(Cx - 62, 480);
  MePt(Cx - 60, 422); MePt(Cx - 56, 376); MePt(Cx - 62, 332); MePt(Cx - 68, 282); MePt(Cx - 64, 244);
  MePt(Cx - 50, 228);
  MeFill(McJack, 256);
  MeNPt := 0;
  MePt(Cx + 40, 232); MePt(Cx + 64, 244); MePt(Cx + 68, 282); MePt(Cx + 62, 332); MePt(Cx + 56, 376);
  MePt(Cx + 60, 422); MePt(Cx + 62, 480); MePt(Cx + 46, 480); MePt(Cx + 44, 376); MePt(Cx + 50, 292);
  MeFill(McJackSh, 110);
  MeNPt := 0;
  MePt(Cx - 20, 219); MePt(Cx + 20, 219); MePt(Cx, 286);
  MeFill(McBlouse, 256);
  MeNPt := 0;
  MePt(Cx - 13, 219); MePt(Cx + 13, 219); MePt(Cx, 254);
  MeFill(McSkin, 256);
  For K := -1 To 1 Do
    If K <> 0 Then
    Begin
      MeNPt := 0;
      MePt(Cx + K * 21, 219); MePt(Cx + K * 34, 228); MePt(Cx + K * 32, 254); MePt(Cx + K * 9, 296); MePt(Cx + K * 3, 288);
      MeFill(McLapel, 256);
    End;
  MeEll16((Cx - 2) * 16, 316 * 16, 48, 48, 0, $6A1820, 256);
  MeEll16((Cx - 2) * 16, 346 * 16, 48, 48, 0, $6A1820, 256);
  { bras (avant la tete : les meches tombent sur les epaules) }
  MeArm(Cx - 52, 240, MeAL1 Div 16, MeAL2 Div 16, 1);
  MeArm(Cx + 52, 240, MeAR1 Div 16, MeAR2 Div 16, -1);
  { cou }
  MeNPt := 0;
  MePt(Cx - 12, 186); MePt(Cx + 12, 186); MePt(Cx + 13, 222); MePt(Cx - 13, 222);
  MeFill(McSkin, 256);
  MeEll16(Cx * 16, 193 * 16, 15 * 16, 6 * 16, 0, McSkinSh, 200);
  { oreilles et visage }
  MeEll(Cx - 35, 156, 7, 10, McSkinSh);
  MeEll(Cx + 35, 156, 7, 10, McSkinSh);
  MeEll16(Cx * 16, 150 * 16, 36 * 16, 44 * 16, 0, McSkin, 256);
  { joues }
  MeEll16((Cx - 23) * 16, 170 * 16, 8 * 16, 4 * 16 + 8, 0, $F49696, 70);
  MeEll16((Cx + 23) * 16, 170 * 16, 8 * 16, 4 * 16 + 8, 0, $F49696, 70);
  { yeux }
  For K := -1 To 1 Do
    If K <> 0 Then
    Begin
      Ex := Cx + K * 14;
      If Blink <> 0 Then
      Begin
        MeSeg16((Ex - 8) * 16, 152 * 16, Ex * 16, 155 * 16, 20, McLash, 256);
        MeSeg16(Ex * 16, 155 * 16, (Ex + 8) * 16, 152 * 16, 20, McLash, 256);
      End
      Else
      Begin
        MeEll16(Ex * 16, 152 * 16, 8 * 16, 6 * 16 + 8, 0, $FFFFFF, 256);
        MeEll16((Ex + 1) * 16, 152 * 16 + 8, 5 * 16, 5 * 16 + 4, 0, McIris, 256);
        MeEll16((Ex + 1) * 16, 152 * 16 + 8, 40, 40, 0, McPupil, 256);
        MeEll16((Ex + 3) * 16, 150 * 16, 24, 24, 0, $FFFFFF, 256);
        MeSeg16((Ex - 9) * 16, 150 * 16, Ex * 16, 146 * 16 + 8, 22, McLash, 256);
        MeSeg16(Ex * 16, 146 * 16 + 8, (Ex + 9) * 16, 149 * 16, 22, McLash, 256);
        MeSeg16((Ex + K * 9) * 16, (149 + (1 - K) Div 2) * 16, (Ex + K * 12) * 16, 146 * 16, 16, McLash, 256);
      End;
      { sourcils (tristes : le bout du cote du nez remonte) }
      If Sad Then D := 4 Else D := 0;
      MeSeg16((Ex - 9) * 16, (140 + (K + 1) * D Div 2) * 16, Ex * 16, 136 * 16, 22, McBrow, 256);
      MeSeg16(Ex * 16, 136 * 16, (Ex + 8) * 16, (139 - (1 - K) * D Div 2) * 16, 22, McBrow, 256);
    End;
  { nez }
  MeSeg16((Cx + 1) * 16, 160 * 16, (Cx + 3) * 16, 168 * 16, 14, McSkinDk, 120);
  MeEll16((Cx + 1) * 16, 170 * 16, 3 * 16, 24, 0, McSkinSh, 256);
  { bouche }
  If Mouth <= 0 Then
  Begin
    MeNPt := 0;
    MePt16((Cx - 10) * 16, 178 * 16); MePt16((Cx - 4) * 16, 179 * 16 + 8); MePt16((Cx + 1) * 16, 180 * 16);
    MePt16((Cx + 6) * 16, 179 * 16 + 8); MePt16((Cx + 11) * 16, 178 * 16); MePt16((Cx + 7) * 16, 182 * 16 + 8);
    MePt16((Cx + 1) * 16, 184 * 16); MePt16((Cx - 6) * 16, 182 * 16 + 8);
    MeFill(McLips, 256);
    MeSeg16((Cx - 9) * 16, 179 * 16, (Cx + 10) * 16, 179 * 16, 10, $9A2632, 200);
  End
  Else
  Begin
    Lv := Mouth;
    MeEll16((Cx + 1) * 16, 181 * 16 + Lv * 6, (8 + Lv) * 16, 36 + Lv * 18, 0, McLips, 256);
    MeEll16((Cx + 1) * 16, 181 * 16 + Lv * 6, (6 + Lv) * 16, 10 + Lv * 18, 0, McMouth, 256);
    If Lv >= 2 Then MeEll16((Cx + 1) * 16, 181 * 16 + Lv * 6 - (10 + Lv * 18) + 14, (4 + Lv) * 16, 14, 0, $FFFFFF, 220);
  End;
  { cheveux de devant : calotte et frange de cote }
  MeNPt := 0;
  MeArc16(Cx * 16, 146 * 16, 43 * 16, 51 * 16, 0, 162, 378, 9);
  MePt(Cx + 39, 150); MePt(Cx + 35, 130); MePt(Cx + 26, 117); MePt(Cx + 12, 113); MePt(Cx, 117);
  MePt(Cx - 12, 124); MePt(Cx - 24, 132); MePt(Cx - 33, 144); MePt(Cx - 38, 160);
  MeFill(McHair, 256);
  MeNPt := 0;
  MePt(Cx - 26, 110); MePt(Cx - 10, 101); MePt(Cx + 12, 100); MePt(Cx + 4, 106); MePt(Cx - 12, 111); MePt(Cx - 24, 121);
  MeFill(McHairHi, 210);
  MeNPt := 0;
  MePt(Cx + 10, 114); MePt(Cx + 24, 117); MePt(Cx + 33, 128); MePt(Cx + 20, 121);
  MeFill(McHairMd, 200);
  { meches sur les epaules }
  For K := -1 To 1 Do
    If K <> 0 Then
    Begin
      MeNPt := 0;
      MePt(Cx + K * 43, 148); MePt(Cx + K * 36, 160); MePt(Cx + K * 35, 200); MePt(Cx + K * 38, 232);
      MePt(Cx + K * 46, 256); MePt(Cx + K * 60, 266); MePt(Cx + K * 57, 236); MePt(Cx + K * 53, 200);
      MePt(Cx + K * 49, 168);
      MeFill(McHair, 256);
      MeNPt := 0;
      MePt(Cx + K * 44, 170); MePt(Cx + K * 42, 210); MePt(Cx + K * 47, 244); MePt(Cx + K * 50, 246);
      MePt(Cx + K * 47, 208); MePt(Cx + K * 47, 172);
      MeFill(McHairMd, 220);
    End;
  { goutte de sueur (difficultes) }
  If Sad Then
  Begin
    MeNPt := 0;
    MePt(Cx + 30, 112); MePt(Cx + 34, 120); MePt(Cx + 35, 125); MePt(Cx + 32, 128); MePt(Cx + 28, 126);
    MePt(Cx + 27, 121);
    MeFill($8CCCFF, 230);
  End;
End;

{ angles des bras d'une pose (degres) ; Tx, Ty : point montre (mpPoint) }
Procedure MeSetPose(P, Cx, Tx, Ty, Tm : LongInt);
Var A, G : LongInt;
Begin
  MeGPose := P;
  G := MeSin(Tm Div 8) * 5 Div 4096;           { geste lent }
  Case P Of
    mpPoint :
      Begin
        A := MeAtan2(Ty - 240, Tx - (Cx - 52));
        If A < 90 Then A := A + 360;
        MeTL2 := A + G;
        If MeTL2 < 145 Then MeTL2 := 145;
        If MeTL2 > 235 Then MeTL2 := 235;
        MeTL1 := MeTL2 - 10;
        If MeTL1 < 112 Then MeTL1 := 112;
        If MeTL1 > 180 Then MeTL1 := 180;
        MeTR1 := 62; MeTR2 := 128;
      End;
    mpPresent :
      Begin
        MeTL1 := 104; MeTL2 := 192 + G;
        MeTR1 := 62; MeTR2 := 128;
      End;
    mpHands :
      Begin
        MeTL1 := 100; MeTL2 := 16 + G Div 2;
        MeTR1 := 80; MeTR2 := 164 - G Div 2;
      End;
  Else
    Begin
      MeTL1 := 118; MeTL2 := 208 + G;
      MeTR1 := 62; MeTR2 := 332 - G;
    End;
  End;
End;

{ rapproche un angle (seiziemes) de sa cible (degres) par le plus court chemin }
Procedure MeEase(Var A : LongInt; T, Init : LongInt);
Var D : LongInt;
Begin
  T := T * 16;
  If Init <> 0 Then
  Begin
    A := T;
    Exit;
  End;
  D := T - A;
  While D > 180 * 16 Do D := D - 360 * 16;
  While D < -180 * 16 Do D := D + 360 * 16;
  A := A + D Div 4;
  If Abs(D) < 8 Then A := T;
End;

{ ---- segments de l'emission ---- }

Const
  sgNow = 0; sgFcst = 1; sgPays = 2; sgMap = 3; sgCities = 4; sgTech = 10; sgLoad = 11;
  MeSegMs : Array[0..4] Of LongInt = (12000, 12000, 14000, 18000, 14000);
  MeGX = 556;                      { milieu de la presentatrice }
  JourLong : Array[0..6] Of String[8] = ('Dimanche', 'Lundi', 'Mardi', 'Mercredi', 'Jeudi', 'Vendredi', 'Samedi');
  { decalage des pictogrammes sur la carte (villes proches) }
  MeWDx : Array[0..MeMaxW - 1] Of LongInt = (6, -10, 0, 0, 0, 0, 2, 0, 0, -4, 6, 0, 0, -6, 4, -8, 8, 0, 0, 0);
  MeWDy : Array[0..MeMaxW - 1] Of LongInt = (8, -10, -4, 0, 0, 0, 0, 2, -6, 0, 2, 0, -2, 4, 6, -2, 2, 2, 0, 0);

Var
  MeSnap : TMeData;
  MeSnapGen, MeSeg, MeSegIx, MeSegT0, MeCacheKey, MeLastT, MeFirst : LongInt;
  MeBlinkT, MeBlinkEnd, MeMouthT, MeMouthLv, MeTalkEnd, MeQuietEnd : LongInt;
  MeTkB : Array[0..2047] Of Byte;
  MeTkN, MeTkGen : LongInt;
  MeFocusX, MeFocusY, MeFocusI : LongInt;
  MeFrames, MeFps, MeFpsN, MeFpsT, MeBuildMs, MeDrawMs : LongInt;
  MeOX, MeOF : Array[0..2047] Of LongInt;

Function MeTempCol(T : LongInt) : LongInt;
Begin
  If T = MeNone Then MeTempCol := $C0C8D0
  Else If T < -100 Then MeTempCol := $9CC8FF
  Else If T < 0 Then MeTempCol := $CCE6FF
  Else If T < 150 Then MeTempCol := $FFFFFF
  Else If T < 250 Then MeTempCol := $FFD27A
  Else MeTempCol := $FF9A62;
End;

Function MeNight(Const L : TMeLoc) : Boolean;
Begin
  MeNight := L.IsDay = 0;
End;

{ heure UTC actuelle (secondes depuis 2000) d'apres l'en-tete Date: }
Function MeUtcNow : LongInt;
Begin
  If MeSnap.UtcT <> 0 Then MeUtcNow := MeSnap.UtcT + (MsNow - MeSnap.UtcMs) Div 1000
  Else MeUtcNow := 0;
End;

{ heure locale d'un lieu }
Function MeLocalT(Const L : TMeLoc) : LongInt;
Var U : LongInt;
Begin
  U := MeUtcNow;
  If U <> 0 Then MeLocalT := U + L.UtcOfs
  Else MeLocalT := L.CurT + (NowLocal - MeSnap.UpdT);
End;

Procedure MeTkAdd(Const S : String);
Var K : LongInt;
Begin
  For K := 1 To Length(S) Do
    If MeTkN < SizeOf(MeTkB) Then
    Begin
      MeTkB[MeTkN] := Ord(S[K]);
      Inc(MeTkN);
    End;
End;

{ texte du bandeau defilant }
Procedure MeBuildTicker(Tech : Boolean);
Var K, P : LongInt;
Begin
  MeTkN := 0;
  If Tech Then
  Begin
    MeTkAdd('NOUS '#144'PROUVONS DES DIFFICULT'#144'S TECHNIQUES   '#254'   LE SERVICE M'#144'T'#144'O REPRENDRA ');
    MeTkAdd('D'#212'S QUE POSSIBLE   '#254'   VEUILLEZ RESTER '#183' L'''#144'COUTE   '#254'   ');
    Exit;
  End;
  P := MeSnap.Pays;
  MeTkAdd('M'#130't'#130'o ' + MePN[P] + ' :   ');
  For K := 0 To MeSnap.NC - 1 Do
    If (MeSnap.C[K].Ok And 1) <> 0 Then
      MeTkAdd(MeVN[MePF[P] + K] + ' ' + MeDeg(MeSnap.C[K].Temp) + ' ' + MeWmo(MeSnap.C[K].Code, False) + '   '#254'   ');
  If MeSnap.NW > 0 Then
  Begin
    MeTkAdd('Dans le monde :   ');
    For K := 0 To MeSnap.NW - 1 Do
      If (MeSnap.W[K].Ok And 1) <> 0 Then
        MeTkAdd(MeWN[K] + ' ' + MeDeg(MeSnap.W[K].Temp) + ' ' + MeWmo(MeSnap.W[K].Code, True) + '   '#254'   ');
  End;
  MeTkAdd('Donn'#130'es Open-Meteo.com, mises '#133' jour '#133' ' + HM(MeSnap.UpdT) + '   '#254'   ');
End;

Procedure MePanel(X1, Y1, X2, Y2 : LongInt);
Begin
  MeRound(X1 + 3, Y1 + 4, X2 + 3, Y2 + 4, 10, $061A38, 110);
  MeRound(X1, Y1, X2, Y2, 10, $0E2C5C, 215);
  MeRect(X1 + 10, Y1 + 1, X2 - 10, Y1 + 1, $6C9CD8, 140);
End;

Procedure MeBanner(Const Title : String);
Begin
  MeGradV(0, 0, MeCW - 1, 37, $0E2A56, $1A4884);
  MeRect(0, 38, MeCW - 1, 39, $F0B428, 256);
  MeRound(6, 4, 122, 33, 6, $F0B428, 256);
  MeRound(8, 6, 120, 31, 5, $C8302C, 256);
  MeTextS(14, 8, 5, '0.2', $FFFFFF, $5A0C0C);
  MeText(52, 11, 'M'#144'T'#144'O', $FFFFFF);
  MeText(53, 11, 'M'#144'T'#144'O', $FFFFFF);
  MeTextS(134, 9, 5, Title, $FFFFFF, $06142A);
End;

Procedure MeSky;
Begin
  MeGradV(0, 40, MeCW - 1, MeCH - 1, $4FA6E0, $1C5CA4);
End;

{ un texte en lignes de N caracteres au plus (coupe aux espaces) }
Function MeWrap(Const S : String; N, Line : LongInt) : String;
Var P, L, C, K : LongInt; R : String;
Begin
  P := 1; L := 0; R := '';
  While P <= Length(S) Do
  Begin
    C := Length(S) - P + 1;
    If C > N Then
    Begin
      C := N;
      K := P + N;
      While (K > P) And (S[K] <> ' ') Do Dec(K);
      If K > P Then C := K - P;
    End;
    If L = Line Then
    Begin
      R := Copy(S, P, C);
      While (R <> '') And (R[1] = ' ') Do Delete(R, 1, 1);
      MeWrap := R;
      Exit;
    End;
    P := P + C;
    While (P <= Length(S)) And (S[P] = ' ') Do Inc(P);
    Inc(L);
  End;
  MeWrap := '';
End;

Procedure MeSegNow;
Var L : TMeLoc; P : LongInt; S : String;
Begin
  P := MeSnap.Pays;
  L := MeSnap.C[0];
  MeBanner('Conditions actuelles');
  MePanel(14, 50, 424, 434);
  MeTextS(32, 62, 8, MeVN[MePF[P]], $FFFFFF, $000818);
  MeText(34, 98, MePN[P] + ' - ' + HM(MeLocalT(L)), $A8C8F0);
  MeIcon(MeIconOf(L.Code), 112, 196, 62, MeNight(L));
  S := MeDeg(L.Temp);
  MeTextS(206, 134, 20, S, MeTempCol(L.Temp), $000818);
  MeTextS(32, 276, 7, Copy(MeWmo(L.Code, False), 1, 28), $FFE07A, $000818);
  MeText(36, 326, 'Ressenti', $A8C8F0);
  MeTextS(180, 320, 6, MeDeg(L.Feel), $FFFFFF, $000818);
  MeText(36, 354, 'Humidit'#130, $A8C8F0);
  If L.Hum <> MeNone Then S := IStr(L.Hum) + ' %' Else S := '--';
  MeTextS(180, 348, 6, S, $FFFFFF, $000818);
  MeText(36, 382, 'Vent', $A8C8F0);
  If L.Wind <> MeNone Then S := IStr((L.Wind + 5) Div 10) + ' km/h' Else S := '--';
  MeTextS(180, 376, 6, S, $FFFFFF, $000818);
  MeText(36, 412, 'Mis '#133' jour '#133' ' + HM(MeSnap.UpdT) + ' - Open-Meteo.com', $8CA6C8);
End;

Procedure MeSegFcst;
Var L : TMeLoc; P, K, X, Dw, Y, M, D : LongInt; S : String;
Begin
  P := MeSnap.Pays;
  L := MeSnap.C[0];
  MeBanner('Pr'#130'visions - ' + MeVN[MePF[P]]);
  For K := 0 To 3 Do
  Begin
    X := 14 + K * 102;
    MeRound(X + 3, 60, X + 97, 432, 10, $061A38, 110);
    MeRound(X, 56, X + 94, 428, 10, $0E2C5C, 215);
    MeRound(X, 56, X + 94, 96, 10, $1D4E8E, 256);
    MeRect(X, 84, X + 94, 96, $1D4E8E, 256);
    If (K < L.DN) And (L.DDay[K] <> 0) Then
    Begin
      Dw := (L.DDay[K] + 6) Mod 7;
      If Dw < 0 Then Dw := Dw + 7;
      CivilFromDays(L.DDay[K], Y, M, D);
      If K = 0 Then MeTextC(X + 47, 68, 4, 'Aujourd''hui', $FFFFFF, $000818)
      Else MeTextC(X + 47, 66, 5, Copy(JourLong[Dw], 1, 3) + ' ' + IStr(D), $FFFFFF, $000818);
      MeIcon(MeIconOf(L.DCode[K]), X + 47, 150, 30, False);
      MeTextC(X + 47, 196, 4, 'max', $A8C8F0, $000818);
      MeTextC(X + 47, 214, 9, MeDeg(L.DMax[K]), $FFB070, $000818);
      MeTextC(X + 47, 266, 4, 'min', $A8C8F0, $000818);
      MeTextC(X + 47, 284, 7, MeDeg(L.DMin[K]), $9CD2FF, $000818);
      S := MeWmo(L.DCode[K], False);
      MeTextC(X + 47, 338, 4, MeWrap(S, 12, 0), $FFE07A, $000818);
      MeTextC(X + 47, 356, 4, MeWrap(S, 12, 1), $FFE07A, $000818);
      MeTextC(X + 47, 374, 4, MeWrap(S, 12, 2), $FFE07A, $000818);
    End
    Else MeTextC(X + 47, 200, 4, '--', $A8C8F0, $000818);
  End;
End;

Procedure MeSegPays;
Var P, K, Y, N : LongInt; S : String;
Begin
  P := MeSnap.Pays;
  MeBanner('M'#130't'#130'o - ' + MePN[P]);
  MePanel(14, 50, 424, 434);
  N := MeSnap.NC;
  For K := 0 To N - 1 Do
  Begin
    Y := 56 + K * 47;
    If Odd(K) Then MeRect(20, Y, 418, Y + 45, $3A6AB0, 60);
    If (MeSnap.C[K].Ok And 1) <> 0 Then
    Begin
      MeIcon(MeIconOf(MeSnap.C[K].Code), 46, Y + 23, 17, MeNight(MeSnap.C[K]));
      MeTextS(74, Y + 3, 6, MeVN[MePF[P] + K], $FFFFFF, $000818);
      MeText(76, Y + 27, MeWmo(MeSnap.C[K].Code, False), $A8C8F0);
      S := MeDeg(MeSnap.C[K].Temp);
      MeTextS(412 - MeTW(S, 9), Y + 6, 9, S, MeTempCol(MeSnap.C[K].Temp), $000818);
    End
    Else MeTextS(74, Y + 3, 6, MeVN[MePF[P] + K], $90A0B0, $000818);
  End;
End;

Procedure MeCityXY(K : LongInt; Var X, Y : LongInt);
Begin
  MeProj(MeWLo[K] Div 10, MeWLa[K] Div 10, X, Y);
  X := X Div 16; Y := Y Div 16;
End;

Procedure MeSegMap;
Var K, X, Y, Ix, Iy : LongInt; S : String;
Begin
  MeBanner('Carte du monde');
  MeMap(6, 46, 470, 300);
  For K := 0 To MeSnap.NW - 1 Do
    If (MeSnap.W[K].Ok And 1) <> 0 Then
    Begin
      MeCityXY(K, X, Y);
      MeEll(X, Y, 2, 2, $FFFFFF);
      Ix := X + MeWDx[K]; Iy := Y + MeWDy[K];
      MeIcon(MeIconOf(MeSnap.W[K].Code), Ix, Iy, 10, MeNight(MeSnap.W[K]));
      S := MeDeg(MeSnap.W[K].Temp);
      MeText(Ix + 11, Iy - 7, S, $06142A);
      MeText(Ix + 10, Iy - 8, S, MeTempCol(MeSnap.W[K].Temp));
    End;
  MePanel(6, 352, 476, 436);
End;

Procedure MeSegCities;
Var K, X, Y, Col, R : LongInt; S : String;
Begin
  MeBanner('Grandes villes du monde');
  MePanel(10, 48, 428, 436);
  For K := 0 To MeSnap.NW - 1 Do
  Begin
    Col := K Div 10; R := K Mod 10;
    X := 18 + Col * 206; Y := 54 + R * 38;
    If Odd(R) Then MeRect(X - 4, Y - 2, X + 198, Y + 35, $3A6AB0, 55);
    If (MeSnap.W[K].Ok And 1) <> 0 Then
    Begin
      MeIcon(MeIconOf(MeSnap.W[K].Code), X + 14, Y + 16, 12, MeNight(MeSnap.W[K]));
      MeText(X + 32, Y + 1, MeWN[K], $FFFFFF);
      MeText(X + 32, Y + 18, HM(MeLocalT(MeSnap.W[K])), $A8C8F0);
      S := MeDeg(MeSnap.W[K].Temp);
      MeTextS(X + 196 - MeTW(S, 6), Y + 6, 6, S, MeTempCol(MeSnap.W[K].Temp), $000818);
    End
    Else MeText(X + 32, Y + 1, MeWN[K], $90A0B0);
  End;
End;

Procedure MeSegTech;
Var K, W : LongInt;
Begin
  { mire en couleurs, assombrie }
  W := MeCW Div 7;
  For K := 0 To 6 Do MeRect(K * W, 40, K * W + W - 1, 330, (LongInt(BarR[K]) Shl 16) Or (LongInt(BarG[K]) Shl 8) Or BarB[K], 256);
  For K := 0 To 6 Do
    If Odd(K) Then MeRect(K * W, 331, K * W + W - 1, 360, $101010, 256)
    Else MeRect(K * W, 331, K * W + W - 1, 360, (LongInt(BarR[6 - K]) Shl 16) Or (LongInt(BarG[6 - K]) Shl 8) Or BarB[6 - K], 256);
  MeGradV(0, 361, MeCW - 1, MeCH - 1, $202020, $606060);
  MeRect(0, 40, MeCW - 1, MeCH - 1, $000000, 120);
  MeBanner('Difficult'#130's techniques');
  MeRound(18, 82, 442, 392, 14, $F2F2F2, 256);
  MeRound(22, 86, 438, 388, 12, $13306A, 256);
  MeTextC(230, 106, 8, 'NOUS '#144'PROUVONS', $FFFFFF, $000818);
  MeTextC(230, 146, 8, 'DES DIFFICULT'#144'S', $FFFFFF, $000818);
  MeTextC(230, 186, 8, 'TECHNIQUES', $FFD84A, $000818);
  MeTextC(230, 246, 5, 'Veuillez rester '#133' l'''#130'coute.', $E8F0FF, $000818);
End;

Procedure MeSegLoad;
Begin
  MeSky;
  MeBanner('M'#130't'#130'o en continu');
  MePanel(22, 120, 438, 360);
  MeTextC(230, 146, 7, 'Mise '#133' jour', $FFFFFF, $000818);
  MeTextC(230, 182, 7, 'de la m'#130't'#130'o...', $FFFFFF, $000818);
  MeTextC(230, 232, 4, 'Connexion '#133' ' + Copy(MeHostS, 1, 40), $A8C8F0, $000818);
End;

{ fond du segment (garde dans MeCache) }
Procedure MeBuild;
Begin
  Case MeSeg Of
    sgTech : MeSegTech;
    sgLoad : MeSegLoad;
  Else
    MeSky;
    Case MeSeg Of
      sgNow : MeSegNow;
      sgFcst : MeSegFcst;
      sgPays : MeSegPays;
      sgMap : MeSegMap;
      sgCities : MeSegCities;
    End;
  End;
End;

{ segment suivant possible avec les donnees }
Function MeSegOk(S : LongInt) : Boolean;
Begin
  Case S Of
    sgFcst : MeSegOk := MeSnap.C[0].DN > 0;
    sgMap, sgCities : MeSegOk := MeSnap.NW > 0;
  Else
    MeSegOk := True;
  End;
End;

{ choix du segment : boucle des cinq segments, ou difficultes techniques
  (pas de donnees, ou plus vieilles que 6 heures), ou attente }
Procedure MeChoose(T : LongInt);
Var Have : Boolean; K, Old : LongInt;
Begin
  Old := MeSeg;
  Have := (MeSnapGen > 0) And (MeSnap.NC > 0) And (T - MeOkMs < 6 * 3600000);
  If Not Have Then
  Begin
    If (MeState = 2) Or ((MeSnapGen > 0) And Not MeBusy) Then MeSeg := sgTech Else MeSeg := sgLoad;
    If MeSeg <> Old Then MeSegT0 := T;
    Exit;
  End;
  If (Old >= sgTech) Or (Old < 0) Then
  Begin
    MeSegIx := 0; MeSeg := sgNow; MeSegT0 := T;
    Exit;
  End;
  If T - MeSegT0 >= MeSegMs[MeSegIx] Then
  Begin
    For K := 1 To 5 Do
    Begin
      MeSegIx := (MeSegIx + 1) Mod 5;
      If MeSegOk(MeSegIx) Then Break;
    End;
    MeSeg := MeSegIx;
    MeSegT0 := T;
  End;
End;

{ clignement des yeux et bouche qui parle }
Procedure MeAnim(T : LongInt; Var Blink, Mouth : LongInt);
Begin
  If T >= MeBlinkT Then
  Begin
    MeBlinkEnd := T + 130;
    If MeRand(5) = 0 Then MeBlinkT := T + 320 Else MeBlinkT := T + 2400 + MeRand(3200);
  End;
  If T < MeBlinkEnd Then Blink := 1 Else Blink := 0;
  If T >= MeTalkEnd Then
  Begin
    MeQuietEnd := T + 700 + MeRand(1100);
    MeTalkEnd := MeQuietEnd + 2500 + MeRand(4000);
  End;
  If T < MeQuietEnd Then Mouth := 0
  Else
  Begin
    If T >= MeMouthT Then
    Begin
      MeMouthLv := MeRand(4);
      MeMouthT := T + 90 + MeRand(80);
    End;
    Mouth := MeMouthLv;
  End;
End;

Procedure MeTicker(T : LongInt);
Var W, Pos, X0, I, K : LongInt; S : String;
Begin
  MeRect(0, 444, MeCW - 1, MeCH - 1, $0A1E40, 256);
  MeRect(0, 444, MeCW - 1, 445, $F0B428, 256);
  If MeTkN > 0 Then
  Begin
    W := MeTkN * 8;
    Pos := (T Div 14) Mod (W + 560);
    X0 := MeCW - Pos;
    S := '';
    I := 0;
    { premier caractere visible }
    If X0 < 96 Then I := (96 - X0) Div 8;
    K := X0 + I * 8;
    While (I < MeTkN) And (Length(S) < 70) And (K + Length(S) * 8 < MeCW) Do
    Begin
      S := S + Chr(MeTkB[I + Length(S)]);
      If I + Length(S) >= MeTkN Then Break;
    End;
    MeText(K, 454, S, $FFFFFF);
  End;
  MeRect(0, 446, 95, MeCH - 1, $C8302C, 256);
  MeText(24, 454, 'M'#144'T'#144'O', $FFFFFF);
  MeText(25, 454, 'M'#144'T'#144'O', $FFFFFF);
End;

{ parties qui bougent : villes montrees, compte a rebours, attente }
Procedure MeDynamic(T : LongInt);
Var K, N, R, X, Y, S, A : LongInt; L : TMeLoc; St : String;
Begin
  MeFocusX := 200; MeFocusY := 200;
  Case MeSeg Of
    sgMap :
      Begin
        N := 0;
        For K := 0 To MeSnap.NW - 1 Do If (MeSnap.W[K].Ok And 1) <> 0 Then Inc(N);
        If N = 0 Then Exit;
        S := ((T - MeSegT0) Div 2600) Mod N;
        MeFocusI := 0;
        For K := 0 To MeSnap.NW - 1 Do
          If (MeSnap.W[K].Ok And 1) <> 0 Then
          Begin
            If S = 0 Then
            Begin
              MeFocusI := K;
              Break;
            End;
            Dec(S);
          End;
        K := MeFocusI;
        L := MeSnap.W[K];
        MeCityXY(K, X, Y);
        MeFocusX := X; MeFocusY := Y;
        R := 15 + MeSin(T Div 3) * 3 Div 4096;
        MeNPt := 0;
        MeArc16(X * 16, Y * 16, R * 16, R * 16, 0, 0, 350, 10);
        MeArc16(X * 16, Y * 16, (R - 3) * 16, (R - 3) * 16, 0, 0, 350, 10);
        MeFill($FFE040, 256);
        MeIcon(MeIconOf(L.Code), 42, 394, 24, MeNight(L));
        MeTextS(76, 360, 7, MeWN[K], $FFFFFF, $000818);
        MeText(78, 392, MeWmo(L.Code, False), $FFE07A);
        St := 'Heure locale ' + HM(MeLocalT(L));
        If L.Wind <> MeNone Then St := St + ' - vent ' + IStr((L.Wind + 5) Div 10) + ' km/h';
        MeText(78, 412, St, $A8C8F0);
        St := MeDeg(L.Temp);
        MeTextS(466 - MeTW(St, 12), 364, 12, St, MeTempCol(L.Temp), $000818);
      End;
    sgTech :
      Begin
        S := (MeNextMs - T) Div 1000;
        If MeBusy Then St := 'Nouvel essai en cours...'
        Else If S > 0 Then St := 'Nouvel essai dans ' + IStr(S Div 60) + ':' + I2(S Mod 60)
        Else St := 'Nouvel essai...';
        MeTextC(230, 290, 5, St, $FFD84A, $000818);
        If MeErr <> '' Then MeTextC(230, 330, 4, Copy(MeErr, 1, 48), $A8C8F0, $000818);
        If MeOkN > 0 Then MeTextC(230, 352, 4, 'Derni'#138're mise '#133' jour : ' + HM(MeSnap.UpdT), $A8C8F0, $000818);
      End;
    sgLoad :
      For K := 0 To 7 Do
      Begin
        A := K * 45 + (T Div 4) Mod 360;
        S := 50 + ((K + 8 - (T Div 110) Mod 8) Mod 8) * 25;
        If S > 256 Then S := 256;
        MeEll16(230 * 16 + 28 * MeCos(A) Div 256, 300 * 16 + 28 * MeSin(A) Div 256, 80, 80, 0, $FFFFFF, S);
      End;
  End;
End;

{ ramene l'image de reference a W x H (BGR, rangees de bas en haut) }
Procedure MeOutput(Dst : PBytes; W, H : LongInt);
Var X, Y, D, S, Iy, Fy, S2, Ix, Fx, A, B, V : LongInt;
Begin
  If (W = MeCW) And (H = MeCH) Then
  Begin
    For Y := 0 To H - 1 Do
    Begin
      S := Y * MeCW * 3; D := (H - 1 - Y) * W * 3;
      For X := 0 To W - 1 Do
      Begin
        V := MeCan^[S];
        Dst^[D] := ClipB[V]; Dst^[D + 1] := MeCan^[S + 1]; Dst^[D + 2] := MeCan^[S + 2];
        S := S + 3; D := D + 3;
      End;
    End;
    Exit;
  End;
  If W > 2048 Then W := 2048;
  For X := 0 To W - 1 Do
  Begin
    A := ((2 * X + 1) * MeCW * 8) Div W - 8;
    If A < 0 Then A := 0;
    Ix := A Shr 4; Fx := A And 15;
    If Ix >= MeCW - 1 Then
    Begin
      Ix := MeCW - 2; Fx := 16;
    End;
    MeOX[X] := Ix * 3; MeOF[X] := Fx;
  End;
  For Y := 0 To H - 1 Do
  Begin
    A := ((2 * Y + 1) * MeCH * 8) Div H - 8;
    If A < 0 Then A := 0;
    Iy := A Shr 4; Fy := A And 15;
    If Iy >= MeCH - 1 Then
    Begin
      Iy := MeCH - 2; Fy := 16;
    End;
    S := Iy * MeCW * 3; S2 := S + MeCW * 3;
    D := (H - 1 - Y) * W * 3;
    For X := 0 To W - 1 Do
    Begin
      Ix := MeOX[X]; Fx := MeOF[X];
      A := (MeCan^[S + Ix] * (16 - Fx) + MeCan^[S + Ix + 3] * Fx);
      B := (MeCan^[S2 + Ix] * (16 - Fx) + MeCan^[S2 + Ix + 3] * Fx);
      Dst^[D] := ClipB[(A * (16 - Fy) + B * Fy) Shr 8];
      A := (MeCan^[S + Ix + 1] * (16 - Fx) + MeCan^[S + Ix + 4] * Fx);
      B := (MeCan^[S2 + Ix + 1] * (16 - Fx) + MeCan^[S2 + Ix + 4] * Fx);
      Dst^[D + 1] := (A * (16 - Fy) + B * Fy) Shr 8;
      A := (MeCan^[S + Ix + 2] * (16 - Fx) + MeCan^[S + Ix + 5] * Fx);
      B := (MeCan^[S2 + Ix + 2] * (16 - Fx) + MeCan^[S2 + Ix + 5] * Fx);
      Dst^[D + 2] := (A * (16 - Fy) + B * Fy) Shr 8;
      D := D + 3;
    End;
  End;
End;

Function MeAlloc : Boolean;
Var P : LongInt;
Begin
  If MeCan = Nil Then
  Begin
    P := 0;
    If DosAllocMem(LongInt(@P), MeCW * MeCH * 3 * 2 + 470 * 300 * 3 + 4096, $13) = 0 Then
    Begin
      MeCan := PBytes(P);
      MeCache := PBytes(P + MeCW * MeCH * 3);
      MeMapBuf := PBytes(P + MeCW * MeCH * 3 * 2);
    End;
  End;
  MeAlloc := MeCan <> Nil;
End;

{ une image du canal 0.2 dans Dst (W x H) }
Procedure MeFrame(Dst : PBytes; W, H : LongInt);
Var T, T1, Key, Blink, Mouth, P, Init : LongInt;
Begin
  If Not MeAlloc Then Exit;
  T := MsNow;
  Init := 0;
  If MeFirst = 0 Then
  Begin
    MeFirst := 1; Init := 1;
    MeRnd := T; MeSeg := -1; MeSegIx := 0; MeSegT0 := T; MeCacheKey := -1;
    MeBlinkT := T + 1500; MeTalkEnd := 0; MeFpsT := T; MeFpsN := 0;
  End;
  { donnees publiees par le fil du reseau }
  If (MeSnapGen <> MeGen) And Not Odd(MeGen) Then
  Begin
    Repeat
      P := MeGen;
      MeSnap := MeD;
      If Odd(P) Or (P <> MeGen) Then Dummy := DosSleep(1);
    Until (P = MeGen) And Not Odd(P);
    MeSnapGen := P;
    MeCacheKey := -1;
  End;
  MeChoose(T);
  If (MeSeg = sgTech) Or (MeSeg = sgLoad) Then
  Begin
    If MeTkGen <> -1 Then
    Begin
      MeBuildTicker(True);
      MeTkGen := -1;
    End;
  End
  Else If MeTkGen <> MeSnapGen Then
  Begin
    MeBuildTicker(False);
    MeTkGen := MeSnapGen;
  End;
  { fond du segment : refait au changement de segment, de donnees ou de minute }
  Key := MeSeg * 100000 + (MeSnapGen Mod 50) * 2000 + (NowLocal Div 60) Mod 2000;
  If Key <> MeCacheKey Then
  Begin
    T1 := MsNow;
    MeBuild;
    Move(MeCan^, MeCache^, MeCW * MeCH * 3);
    MeCacheKey := Key;
    MeBuildMs := MsNow - T1;
  End
  Else Move(MeCache^, MeCan^, MeCW * MeCH * 3);
  MeDynamic(T);
  { presentatrice }
  Case MeSeg Of
    sgMap : MeSetPose(mpPoint, MeGX, MeFocusX, MeFocusY, T);
    sgCities, sgLoad, sgPays : MeSetPose(mpHands, MeGX, 0, 0, T);
    sgTech : MeSetPose(mpSorry, MeGX, 0, 0, T);
  Else
    MeSetPose(mpPresent, MeGX, 0, 0, T);
  End;
  MeEase(MeAL1, MeTL1, Init); MeEase(MeAL2, MeTL2, Init);
  MeEase(MeAR1, MeTR1, Init); MeEase(MeAR2, MeTR2, Init);
  MeAnim(T, Blink, Mouth);
  MeGirl(MeGX, Blink, Mouth, MeSeg = sgTech);
  MeTicker(T);
  { heure }
  MeText(492, 12, DateStr(NowLocal), $C8D8F0);
  MeTextS(572, 7, 6, HM(NowLocal), $FFFFFF, $06142A);
  MeOutput(Dst, W, H);
  MeDrawMs := MsNow - T;
  Inc(MeFrames);
  Inc(MeFpsN);
  If T - MeFpsT >= 2000 Then
  Begin
    MeFps := MeFpsN * 10000 Div (T - MeFpsT);
    MeFpsN := 0; MeFpsT := T;
  End;
End;
{ ---- fin du canal 0.2 : image ---- }

{ ---- debut du canal 0.2 : reseau ---- }
{ Le fil MeThread interroge Open-Meteo tant que le canal 0.2 est regarde
  (MeWantMs, mis a jour a chaque image). TCPIP32.DLL et TLS32.DLL sont
  chargees a la demande (DosLoadModule) : le televiseur demarre sans
  elles. Une demande : HTTPS (TLS32) vers api.open-meteo.com port 443 ;
  si la poignee de main TLS echoue, HTTP sur le port 80. Variable
  METEOHOTE (essais) : "hote:port" en HTTP ou "https://hote:port".
  Deux requetes : les villes du pays courant (conditions actuelles et
  previsions de 5 jours) puis les 20 grandes villes du monde (conditions
  actuelles). Les appels de TCPIP32 attendent par DosSleep : le fil ne
  bloque ni PM ni l'image. Les donnees sont publiees dans MeD sous un
  compteur MeGen (impair pendant l'ecriture). }

Function DosScanEnv(PName, PPValue : LongInt) : LongInt; External 'DOSCALLS';

Const
  MeRxMax = 262144;
  MeApi = 'api.open-meteo.com';

Var
  MeNetSt : LongInt;               { 0 : DLL pas chargees ; 1 : echec ; 2 : TCPIP32 ; 3 : TCPIP32 + TLS32 }
  MeFSockInit, MeFSocket, MeFConnect, MeFSend, MeFRecv, MeFClose, MeFHost : LongInt;
  MeFTOpen, MeFTSend, MeFTRecv, MeFTClose, MeFTErr : LongInt;
  MeTcpMod, MeTlsMod : LongInt;
  MeRx : PBytes;
  MeRxN : LongInt;
  MeQ : Array[0..4095] Of Byte;
  MeQN : LongInt;
  MeZB : Array[0..259] Of Byte;
  MeAddr : Array[0..15] Of Byte;
  MeSock, MeTH : LongInt;
  MeNoTls : Boolean;               { HTTPS refuse une fois : HTTP ensuite }
  MeNew : TMeData;
  MeHost : String[80];
  MePort : LongInt;
  MeForce : LongInt;               { 0 : HTTPS puis HTTP ; 1 : HTTP seul ; 2 : HTTPS seul }
  MeStatus, MeCLen, MeTid : LongInt;
  MeChunk : Boolean;
  MeDateT : LongInt;
  MeQuit : LongInt;

Function MeZ(Const S : String) : LongInt;
Var K : LongInt;
Begin
  For K := 1 To Length(S) Do MeZB[K - 1] := Ord(S[K]);
  MeZB[Length(S)] := 0;
  MeZ := LongInt(@MeZB);
End;

Function MeRdL(A : LongInt) : LongInt;
Type PL = ^LongInt;
Begin
  MeRdL := PL(A)^;
End;

{ valeur d'une variable d'environnement ('' si absente) }
Function MeEnv(Const N : String) : String;
Var P, K : LongInt; Nm : Array[0..31] Of Byte; S : String; Q : PBytes;
Begin
  MeEnv := '';
  For K := 1 To Length(N) Do Nm[K - 1] := Ord(N[K]);
  Nm[Length(N)] := 0;
  P := 0;
  If DosScanEnv(LongInt(@Nm), LongInt(@P)) <> 0 Then Exit;
  If P = 0 Then Exit;
  Q := PBytes(P);
  S := '';
  K := 0;
  While (K < 200) And (Q^[K] <> 0) Do
  Begin
    S := S + Chr(Q^[K]);
    Inc(K);
  End;
  MeEnv := S;
End;

{ pays courant : METEOPAYS, sinon COUNTRY (CONFIG.SYS), sinon Canada }
Function MeCountry : LongInt;
Var S : String; V, E : LongInt;
Begin
  S := MeEnv('METEOPAYS');
  If S = '' Then S := MeEnv('COUNTRY');
  If Pos(',', S) > 0 Then S := Copy(S, 1, Pos(',', S) - 1);
  Val(S, V, E);
  If (E <> 0) Or (V <= 0) Then V := 2;
  MeCountry := V;
End;

Function MeFn(Md : LongInt; Const S : String) : LongInt;
Var F : LongInt;
Begin
  F := 0;
  If DosQueryProcAddr(Md, 0, MeZ(S), LongInt(@F)) <> 0 Then F := 0;
  MeFn := F;
End;

Function MeNetLoad : Boolean;
Var Fail : Array[0..63] Of Byte;
Begin
  If MeNetSt = 0 Then
  Begin
    MeNetSt := 1;
    MeTcpMod := 0;
    If DosLoadModule(LongInt(@Fail), 64, MeZ('TCPIP32'), LongInt(@MeTcpMod)) = 0 Then
    Begin
      MeFSockInit := MeFn(MeTcpMod, 'sock_init'); MeFSocket := MeFn(MeTcpMod, 'socket');
      MeFConnect := MeFn(MeTcpMod, 'connect'); MeFSend := MeFn(MeTcpMod, 'send');
      MeFRecv := MeFn(MeTcpMod, 'recv'); MeFClose := MeFn(MeTcpMod, 'soclose');
      MeFHost := MeFn(MeTcpMod, 'gethostbyname');
      If (MeFSockInit <> 0) And (MeFSocket <> 0) And (MeFConnect <> 0) And (MeFSend <> 0) And
         (MeFRecv <> 0) And (MeFClose <> 0) And (MeFHost <> 0) Then MeNetSt := 2;
    End;
    If MeNetSt = 2 Then
    Begin
      MeTlsMod := 0;
      If DosLoadModule(LongInt(@Fail), 64, MeZ('TLS32'), LongInt(@MeTlsMod)) = 0 Then
      Begin
        MeFTOpen := MeFn(MeTlsMod, 'TLSOPEN'); MeFTSend := MeFn(MeTlsMod, 'TLSSEND');
        MeFTRecv := MeFn(MeTlsMod, 'TLSRECV'); MeFTClose := MeFn(MeTlsMod, 'TLSCLOSE');
        MeFTErr := MeFn(MeTlsMod, 'TLSERROR');
        If (MeFTOpen <> 0) And (MeFTSend <> 0) And (MeFTRecv <> 0) And (MeFTClose <> 0) Then MeNetSt := 3;
      End;
    End;
    If MeRx = Nil Then
      If DosAllocMem(LongInt(@MeRx), MeRxMax + 16, $13) <> 0 Then MeRx := Nil;
  End;
  MeNetLoad := (MeNetSt >= 2) And (MeRx <> Nil);
End;

Procedure MeQAdd(Const S : String);
Var K : LongInt;
Begin
  For K := 1 To Length(S) Do
    If MeQN < SizeOf(MeQ) Then
    Begin
      MeQ[MeQN] := Ord(S[K]);
      Inc(MeQN);
    End;
End;

{ 4550 -> '45.50' ; -7357 -> '-73.57' }
Function MeCoord(V : LongInt) : String;
Var S : String;
Begin
  If V < 0 Then
  Begin
    S := '-'; V := -V;
  End
  Else S := '';
  MeCoord := S + IStr(V Div 100) + '.' + I2(V Mod 100);
End;

{ adresse IPv4 ecrite en chiffres ("10.0.2.2") }
Function MeDotted(Const S : String; Var A : LongInt) : Boolean;
Var K, N, V, Dots : LongInt; B : Array[0..3] Of LongInt;
Begin
  MeDotted := False;
  N := 0; V := -1; Dots := 0;
  For K := 1 To Length(S) Do
    If (S[K] >= '0') And (S[K] <= '9') Then
    Begin
      If V < 0 Then V := 0;
      V := V * 10 + Ord(S[K]) - 48;
      If V > 255 Then Exit;
    End
    Else If S[K] = '.' Then
    Begin
      If (V < 0) Or (N > 3) Then Exit;
      B[N] := V; Inc(N); V := -1; Inc(Dots);
    End
    Else Exit;
  If (V < 0) Or (N <> 3) Then Exit;
  B[3] := V;
  A := B[0] Or (B[1] Shl 8) Or (B[2] Shl 16) Or (B[3] Shl 24);
  MeDotted := True;
End;

Procedure MeClose;
Begin
  If MeTH > 0 Then Dummy := CC(MeFTClose, MeTH, 0, 0);
  MeTH := 0;
  If MeSock >= 0 Then Dummy := CC(MeFClose, MeSock, 0, 0);
  MeSock := -1;
End;

{ connexion (et poignee de main TLS) ; False avec MeErr }
Function MeConnect(Tls : Boolean) : Boolean;
Var Hp, A, K, N : LongInt; S : String;
Begin
  MeConnect := False;
  MeSock := -1; MeTH := 0;
  If CC(MeFSockInit, 0, 0, 0) <> 0 Then
  Begin
    MeErr := 'R'#130'seau indisponible (carte, DHCP)';
    Exit;
  End;
  If Not MeDotted(MeHost, A) Then
  Begin
    Hp := CC(MeFHost, MeZ(MeHost), 0, 0);
    If Hp = 0 Then
    Begin
      MeErr := 'Nom introuvable : ' + MeHost;
      Exit;
    End;
    A := MeRdL(MeRdL(Hp + 16));
    A := MeRdL(A);
  End;
  For K := 0 To 15 Do MeAddr[K] := 0;
  MeAddr[0] := 16; MeAddr[1] := 2; MeAddr[2] := (MePort Shr 8) And 255; MeAddr[3] := MePort And 255;
  For K := 0 To 3 Do MeAddr[4 + K] := (A Shr (K * 8)) And 255;
  MeSock := CC(MeFSocket, 2, 1, 0);
  If MeSock < 0 Then
  Begin
    MeErr := 'Socket refus'#130'e';
    Exit;
  End;
  If CC(MeFConnect, MeSock, LongInt(@MeAddr), 16) <> 0 Then
  Begin
    MeErr := 'Pas de r'#130'ponse de ' + MeHost + ' (port ' + IStr(MePort) + ')';
    MeClose;
    Exit;
  End;
  If Tls Then
  Begin
    If CC(MeFTOpen, MeSock, MeZ(MeHost), 0) <> 1 Then
    Begin
      S := '';
      If MeFTErr <> 0 Then
      Begin
        For K := 0 To 255 Do MeZB[K] := 0;
        Dummy := CC(MeFTErr, LongInt(@MeZB), 200, 0);
        N := 0;
        While (N < 60) And (MeZB[N] <> 0) Do
        Begin
          S := S + Chr(MeZB[N]);
          Inc(N);
        End;
      End;
      MeErr := 'TLS : ' + S;
      MeTH := 0;
      MeClose;
      Exit;
    End;
    MeTH := 1;
  End;
  MeConnect := True;
End;

Function MeSendAll(P, N : LongInt) : Boolean;
Var R : LongInt;
Begin
  MeSendAll := False;
  While N > 0 Do
  Begin
    If MeTH > 0 Then R := CC(MeFTSend, MeTH, P, N)
    Else R := CC7(MeFSend, MeSock, P, N, 0, 0, 0, 0);
    If R <= 0 Then Exit;
    P := P + R; N := N - R;
  End;
  MeSendAll := True;
End;

{ ligne d'en-tete ; Date: -> MeDateT (secondes depuis 2000, UTC) }
Procedure MeHdr(Const L : String);
Const Mois = 'JANFEBMARAPRMAYJUNJULAUGSEPOCTNOVDEC';
Var U : String; K, D, M, Y, H, Mi, Se, E : LongInt;
Begin
  U := L;
  For K := 1 To Length(U) Do U[K] := UpCase(U[K]);
  If Copy(U, 1, 5) = 'HTTP/' Then
  Begin
    K := Pos(' ', U);
    If K > 0 Then Val(Copy(U, K + 1, 3), MeStatus, E);
  End
  Else If Copy(U, 1, 15) = 'CONTENT-LENGTH:' Then
  Begin
    U := Copy(U, 16, 20);
    While (U <> '') And (U[1] = ' ') Do Delete(U, 1, 1);
    Val(U, MeCLen, E);
    If E <> 0 Then MeCLen := -1;
  End
  Else If (Copy(U, 1, 18) = 'TRANSFER-ENCODING:') And (Pos('CHUNKED', U) > 0) Then MeChunk := True
  Else If Copy(U, 1, 5) = 'DATE:' Then
  Begin
    { Date: Sun, 27 Dec 2026 15:42:00 GMT }
    K := Pos(',', U);
    If K = 0 Then Exit;
    U := Copy(U, K + 1, 40);
    While (U <> '') And (U[1] = ' ') Do Delete(U, 1, 1);
    If Length(U) < 20 Then Exit;
    Val(Copy(U, 1, 2), D, E);
    If E <> 0 Then Exit;
    M := (Pos(Copy(U, 4, 3), Mois) + 2) Div 3;
    Val(Copy(U, 8, 4), Y, E);
    If (E <> 0) Or (M < 1) Then Exit;
    Val(Copy(U, 13, 2), H, E);
    If E = 0 Then Val(Copy(U, 16, 2), Mi, E);
    If E = 0 Then Val(Copy(U, 19, 2), Se, E);
    If E <> 0 Then Exit;
    MeDateT := DaysFromCivil(Y, M, D) * 86400 + H * 3600 + Mi * 60 + Se;
  End;
End;

{ contenu "chunked" : decode sur place, rend la nouvelle longueur }
Function MeDechunk(P : PBytes; N : LongInt) : LongInt;
Var R, W, Sz, C : LongInt;
Begin
  R := 0; W := 0;
  While R < N Do
  Begin
    Sz := 0;
    While R < N Do
    Begin
      C := P^[R];
      If (C >= 48) And (C <= 57) Then Sz := Sz * 16 + C - 48
      Else If (C >= 65) And (C <= 70) Then Sz := Sz * 16 + C - 55
      Else If (C >= 97) And (C <= 102) Then Sz := Sz * 16 + C - 87
      Else Break;
      Inc(R);
    End;
    While (R < N) And (P^[R] <> 10) Do Inc(R);
    Inc(R);
    If Sz <= 0 Then Break;
    If R + Sz > N Then Sz := N - R;
    Move(P^[R], P^[W], Sz);
    W := W + Sz; R := R + Sz;
    While (R < N) And (P^[R] <> 10) Do Inc(R);
    Inc(R);
  End;
  MeDechunk := W;
End;

{ une requete GET (chemin dans MeQ) ; rend la longueur du contenu
  (range au debut de MeRx) ou -1 avec MeErr }
Function MeGet(Tls : Boolean) : LongInt;
Var R, K, Hs, Bs : LongInt; L : String; Q : Array[0..1023] Of Byte;
Begin
  MeGet := -1;
  If Not MeConnect(Tls) Then Exit;
  { MeQ contient deja "GET chemin" : on termine la requete dans Q }
  L := ' HTTP/1.1'#13#10'Host: ' + MeHost + #13#10'User-Agent: OS2-Zero-TV/1.0'#13#10 +
       'Accept: application/json'#13#10'Connection: close'#13#10#13#10;
  For K := 1 To Length(L) Do Q[K - 1] := Ord(L[K]);
  If Not MeSendAll(LongInt(@MeQ), MeQN) Or Not MeSendAll(LongInt(@Q), Length(L)) Then
  Begin
    MeErr := 'Envoi de la requ'#136'te impossible';
    MeClose;
    Exit;
  End;
  MeRxN := 0;
  Repeat
    If MeTH > 0 Then R := CC(MeFTRecv, MeTH, LongInt(@MeRx^[MeRxN]), MeRxMax - MeRxN)
    Else R := CC7(MeFRecv, MeSock, LongInt(@MeRx^[MeRxN]), MeRxMax - MeRxN, 0, 0, 0, 0);
    If R > 0 Then MeRxN := MeRxN + R;
  Until (R <= 0) Or (MeRxN >= MeRxMax);
  MeClose;
  If MeRxN = 0 Then
  Begin
    MeErr := 'R'#130'ponse vide de ' + MeHost;
    Exit;
  End;
  { en-tetes }
  MeStatus := 0; MeCLen := -1; MeChunk := False;
  Hs := 0; L := ''; Bs := -1;
  K := 0;
  While K < MeRxN Do
  Begin
    If MeRx^[K] = 10 Then
    Begin
      If L = '' Then
      Begin
        Bs := K + 1;
        Break;
      End;
      MeHdr(L);
      L := '';
    End
    Else If (MeRx^[K] <> 13) And (Length(L) < 250) Then L := L + Chr(MeRx^[K]);
    Inc(K);
  End;
  If Bs < 0 Then
  Begin
    MeErr := 'R'#130'ponse HTTP incompl'#138'te';
    Exit;
  End;
  R := MeRxN - Bs;
  Move(MeRx^[Bs], MeRx^[0], R);
  If MeChunk Then R := MeDechunk(MeRx, R)
  Else If (MeCLen >= 0) And (MeCLen < R) Then R := MeCLen;
  If (MeStatus <> 200) And (MeStatus <> 400) Then
  Begin
    MeErr := 'Erreur HTTP ' + IStr(MeStatus) + ' de ' + MeHost;
    Exit;
  End;
  MeGet := R;
End;

Type
  TLongs = Array[0..63] Of LongInt;
  PLongs = ^TLongs;

{ requete Open-Meteo pour N lieux (latitudes, longitudes en centiemes) }
Function MeAsk(N : LongInt; La, Lo : PLongs; Daily : Boolean; A : PMeLocs) : LongInt;
Var K, R, Try : LongInt; Tls : Boolean;
Begin
  MeAsk := -1;
  For Try := 0 To 1 Do
  Begin
    If MeForce = 1 Then Tls := False
    Else If MeForce = 2 Then Tls := True
    Else Tls := (Try = 0) And Not MeNoTls;
    If Tls And (MeNetSt < 3) Then Tls := False;
    If (MeForce = 0) And (MeHost = MeApi) Then
    Begin
      If Tls Then MePort := 443 Else MePort := 80;
    End;
    MeQN := 0;
    MeQAdd('GET /v1/forecast?latitude=');
    For K := 0 To N - 1 Do
    Begin
      If K > 0 Then MeQAdd(',');
      MeQAdd(MeCoord(La^[K]));
    End;
    MeQAdd('&longitude=');
    For K := 0 To N - 1 Do
    Begin
      If K > 0 Then MeQAdd(',');
      MeQAdd(MeCoord(Lo^[K]));
    End;
    MeQAdd('&current=temperature_2m,relative_humidity_2m,apparent_temperature,weather_code,wind_speed_10m,is_day');
    If Daily Then MeQAdd('&daily=weather_code,temperature_2m_max,temperature_2m_min&forecast_days=5');
    MeQAdd('&timezone=auto');
    R := MeGet(Tls);
    If R >= 0 Then
    Begin
      MeTls := Tls;
      K := MeParse(MeRx, R, A, N);
      If K = -2 Then
      Begin
        MeErr := 'Open-Meteo : ' + JReason;
        Exit;
      End;
      If K <> N Then
      Begin
        MeErr := 'R'#130'ponse illisible (JSON)';
        Exit;
      End;
      MeAsk := N;
      Exit;
    End;
    { HTTPS refuse : on retente en HTTP, sauf erreur de nom ou de reseau }
    If Not Tls Or (MeForce <> 0) Or (Copy(MeErr, 1, 5) <> 'TLS :') Then Exit;
    MeNoTls := True;
  End;
End;

Procedure MeSetHost;
Var S : String; K, E, V : LongInt;
Begin
  S := MeEnv('METEOHOTE');
  MeForce := 0; MeHost := MeApi; MePort := 443;
  If S = '' Then Exit;
  If Copy(S, 1, 8) = 'https://' Then
  Begin
    MeForce := 2; MePort := 443; Delete(S, 1, 8);
  End
  Else
  Begin
    MeForce := 1; MePort := 80;
    If Copy(S, 1, 7) = 'http://' Then Delete(S, 1, 7);
  End;
  K := Pos('/', S);
  If K > 0 Then S := Copy(S, 1, K - 1);
  K := Pos(':', S);
  If K > 0 Then
  Begin
    Val(Copy(S, K + 1, 6), V, E);
    If (E = 0) And (V > 0) And (V < 65536) Then MePort := V;
    S := Copy(S, 1, K - 1);
  End;
  If S <> '' Then MeHost := S;
End;

{ une mise a jour complete ; publie MeD si les villes du pays sont lues }
Procedure MeFetch;
Var P, N, K, R, T0 : LongInt; La, Lo : Array[0..31] Of LongInt; Ok : Boolean;
Begin
  T0 := MsNow;
  MeBusy := True;
  Inc(MeTries);
  MeSetHost;
  MeHostS := MeHost;
  Ok := False;
  If Not MeNetLoad Then
  Begin
    If MeRx = Nil Then MeErr := 'M'#130'moire insuffisante'
    Else MeErr := 'TCPIP32.DLL absente';
  End
  Else
  Begin
    P := MeFindPays(MeCountry);
    N := MePF[P + 1] - MePF[P];
    If N > MeMaxC Then N := MeMaxC;
    MeNew.Pays := P; MeNew.NC := 0; MeNew.NW := 0;
    For K := 0 To N - 1 Do
    Begin
      La[K] := MeVLa[MePF[P] + K]; Lo[K] := MeVLo[MePF[P] + K];
    End;
    MeDateT := 0;
    R := MeAsk(N, @La, @Lo, True, @MeNew.C);
    If R = N Then
    Begin
      Ok := True;
      MeNew.NC := N;
      MeNew.UtcT := MeDateT; MeNew.UtcMs := MsNow;
      For K := 0 To MeMaxW - 1 Do
      Begin
        La[K] := MeWLa[K]; Lo[K] := MeWLo[K];
      End;
      If MeAsk(MeMaxW, @La, @Lo, False, @MeNew.W) = MeMaxW Then MeNew.NW := MeMaxW;
      MeNew.UpdT := NowLocal;
      { publication (compteur impair pendant la copie) }
      Inc(MeGen);
      MeD := MeNew;
      Inc(MeGen);
      MeState := 1; MeOkMs := MsNow; Inc(MeOkN); MeErr := '';
    End;
  End;
  MeReqMs := MsNow - T0;
  If Ok Then MeNextMs := MsNow + 20 * 60000
  Else
  Begin
    Inc(MeFails);
    If MeOkN = 0 Then
    Begin
      MeState := 2; MeNextMs := MsNow + 60000;
    End
    Else MeNextMs := MsNow + 5 * 60000;
  End;
  MeBusy := False;
End;

{ fil du reseau : une demande quand le canal 0.2 est regarde et que
  l'heure de la prochaine mise a jour est passee }
Function MeThread(Arg : LongInt) : LongInt;
Var T : LongInt;
Begin
  MeThread := 0;
  Dummy := KrnTaskCtl(37, 1, 0, 0);
  FpuQuiet;
  While MeQuit = 0 Do
  Begin
    T := MsNow;
    If (MeWantMs <> 0) And (T - MeWantMs < 3000) And (T - MeNextMs >= 0) Then MeFetch
    Else Dummy := DosSleep(250);
  End;
End;
{ ---- fin du canal 0.2 : reseau ---- }
{ ==================================================================== }
{ Decodeur video MPEG-1/2 (ISO/IEC 13818-2) : V2*, recopie de           }
{ APPS/ANYMP4.PAS (portage de FFmpeg mpeg12dec.c, mpeg12data.c,          }
{ mpegvideo, LGPL-2.1-or-later) avec son lecteur de bits et son IDCT     }
{ (H3*). Seule la sortie change : V2Emit remet l'image a VidFrameOut.   }
{ ==================================================================== }
Type
 TEABuffer=Array[0..2147483000] Of Byte; PEABuffer=^TEABuffer;
 TH3Blk=Array[0..63] Of SmallInt;
 TH3Vlc=Record Sym: Array[0..65535] Of SmallInt; Len: Array[0..65535] Of Byte;
  Bits: LongInt; End;
Const
 H3Zigzag: Array[0..63] Of Byte=(0,1,8,16,9,2,3,10,17,24,32,25,18,11,4,5,12,19,
  26,33,40,48,41,34,27,20,13,6,7,14,21,28,
  35,42,49,56,57,50,43,36,29,22,15,23,30,37,44,51,58,59,52,45,38,31,39,46,53,60,
   61,54,47,55,62,63);
 H3AltV: Array[0..63] Of Byte=(0,8,16,24,1,9,2,10,17,25,32,40,48,56,57,49,41,33,
  26,18,3,11,4,12,19,27,34,42,50,58,35,43,
  51,59,20,28,5,13,6,14,21,29,36,44,52,60,37,45,53,61,22,30,7,15,23,31,38,46,54,
   62,39,47,55,63);
Var
 H3Buf: PEABuffer; H3Size,H3Pos: LongInt;

Function AVSar(V: Int64; N: Integer): Int64;Begin
 If V>=0 Then AVSar:=V Shr N Else AVSar:=-1-((-1-V) Shr N);
End;
Function H3Left: LongInt;Begin H3Left:=H3Size*8-H3Pos; End;
Function H3Show(N: LongInt): LongInt;
Var P: LongInt; V: Int64;
Begin
 If N=0 Then Begin H3Show:=0; Exit; End;
 P:=H3Pos Shr 3;
 V:=(Int64(H3Buf^[P]) Shl 32) Or (Int64(H3Buf^[P+1]) Shl 24) Or (Int64(H3Buf^[P+
  2]) Shl 16) Or (Int64(H3Buf^[P+3]) Shl 8) Or Int64(H3Buf^[P+4]);
 H3Show:=(V Shr (40-(H3Pos And 7)-N)) And ((Int64(1) Shl N)-1);
End;
Function H3Bits(N: LongInt): LongInt;Begin H3Bits:=H3Show(N); Inc(H3Pos,N); End;
Function H3Bit: LongInt;Begin H3Bit:=(H3Buf^[H3Pos Shr 3] Shr (7-(H3Pos And 7)))
 And 1; Inc(H3Pos); End;
Procedure H3Skip(N: LongInt);Begin Inc(H3Pos,N); End;
Function H3SBits(N: LongInt): LongInt;
Var V: LongInt;
Begin V:=H3Show(N); If V>=(LongInt(1) Shl (N-1)) Then V:=V-(LongInt(1) Shl N);
 H3SBits:=V; End;
Function H3GetVlc(Var T: TH3Vlc): LongInt;
Var Ix: LongInt;
Begin
 Ix:=H3Show(T.Bits);
 H3GetVlc:=T.Sym[Ix]; Inc(H3Pos,T.Len[Ix]);
End;
{ IDCT simple 8 bits : Add=0 ecrit, Add=1 ajoute ; Dest = plan, Off decalage }
Procedure H3Idct(Var Blk: TH3Blk; Dest: PEABuffer; Off,Stride: LongInt; Add:
 Boolean);
Const W1=22725; W2=21407; W3=19266; W4=16383; W5=12873; W6=8867; W7=4520;
Var
 I,K: Integer; A0,A1,A2,A3,B0,B1,B2,B3: Int64; R: Array[0..7] Of Int64; V:
  Int64;
Procedure Put(Col,Row: Integer; X: Int64);
Var D: Int64;
Begin
 X:=AVSar(X,20);
 If Add Then X:=X+Dest^[Off+Row*Stride+Col];
 If X<0 Then X:=0; If X>255 Then X:=255;
 Dest^[Off+Row*Stride+Col]:=X;
End;
Begin
 For I:=0 To 7 Do Begin
  For K:=0 To 7 Do R[K]:=Blk[I*8+K];
  If (R[1] Or R[2] Or R[3] Or R[4] Or R[5] Or R[6] Or R[7])=0 Then Begin
   V:=SmallInt(R[0]*8); For K:=0 To 7 Do Blk[I*8+K]:=V;
  End Else Begin
   A0:=W4*R[0]+(1 Shl 10); A1:=A0; A2:=A0; A3:=A0;
   Inc(A0,W2*R[2]); Inc(A1,W6*R[2]); Dec(A2,W6*R[2]); Dec(A3,W2*R[2]);
   B0:=W1*R[1]+W3*R[3]; B1:=W3*R[1]-W7*R[3]; B2:=W5*R[1]-W1*R[3]; B3:=W7*R[1]-
    W5*R[3];
   If (R[4] Or R[5] Or R[6] Or R[7])<>0 Then Begin
    Inc(A0,W4*R[4]+W6*R[6]); Inc(A1,-W4*R[4]-W2*R[6]); Inc(A2,-W4*R[4]+W2*R[6]);
     Inc(A3,W4*R[4]-W6*R[6]);
    Inc(B0,W5*R[5]+W7*R[7]); Inc(B1,-W1*R[5]-W5*R[7]); Inc(B2,W7*R[5]+W3*R[7]);
     Inc(B3,W3*R[5]-W1*R[7]);
   End;
   Blk[I*8+0]:=SmallInt(AVSar(A0+B0,11)); Blk[I*8+7]:=SmallInt(AVSar(A0-B0,11));
   Blk[I*8+1]:=SmallInt(AVSar(A1+B1,11)); Blk[I*8+6]:=SmallInt(AVSar(A1-B1,11));
   Blk[I*8+2]:=SmallInt(AVSar(A2+B2,11)); Blk[I*8+5]:=SmallInt(AVSar(A2-B2,11));
   Blk[I*8+3]:=SmallInt(AVSar(A3+B3,11)); Blk[I*8+4]:=SmallInt(AVSar(A3-B3,11));
  End;
 End;
 For I:=0 To 7 Do Begin
  For K:=0 To 7 Do R[K]:=Blk[K*8+I];
  A0:=W4*(R[0]+32); A1:=A0; A2:=A0; A3:=A0;
  Inc(A0,W2*R[2]); Inc(A1,W6*R[2]); Dec(A2,W6*R[2]); Dec(A3,W2*R[2]);
  B0:=W1*R[1]+W3*R[3]; B1:=W3*R[1]-W7*R[3]; B2:=W5*R[1]-W1*R[3]; B3:=W7*R[1]-W5*
   R[3];
  If R[4]<>0 Then Begin Inc(A0,W4*R[4]); Dec(A1,W4*R[4]); Dec(A2,W4*R[4]); Inc(
   A3,W4*R[4]); End;
  If R[5]<>0 Then Begin Inc(B0,W5*R[5]); Dec(B1,W1*R[5]); Inc(B2,W7*R[5]); Inc(
   B3,W3*R[5]); End;
  If R[6]<>0 Then Begin Inc(A0,W6*R[6]); Dec(A1,W2*R[6]); Inc(A2,W2*R[6]); Dec(
   A3,W6*R[6]); End;
  If R[7]<>0 Then Begin Inc(B0,W7*R[7]); Dec(B1,W5*R[7]); Inc(B2,W3*R[7]); Dec(
   B3,W1*R[7]); End;
  Put(I,0,A0+B0); Put(I,1,A1+B1); Put(I,2,A2+B2); Put(I,3,A3+B3);
  Put(I,4,A3-B3); Put(I,5,A2-B2); Put(I,6,A1-B1); Put(I,7,A0-B0);
 End;
End;
Type
 TV2Arr=Array[0..16777215] Of LongInt;
 PV2Arr=^TV2Arr;
 PV2Vlc=^TH3Vlc;
 TV2Pic=Record
  Y,U,V: PEABuffer; Mt: PV2Arr;
  Ref,Used,Ilace,Tff: Boolean; PType: LongInt;
 End;
Const
 V2ZeroMv=$20000000;
 V2L0=12288;
 V2L1=49152;
 V2Cbp=131072;
 V2Quant=65536;
 V2Skip=2048;
 V2Il=128;
 V2M16x16=8;
 V2M16x8=16;
Var
 V2Init: Boolean;
 V2VRl1,V2VRl2,V2VDcL,V2VDcC,V2VInc,V2VPat,V2VMv,V2VPt,V2VBt: TH3Vlc;
 V2Pic: Array[0..5] Of TV2Pic;
 V2Cur,V2Last,V2Next: LongInt;
 V2W,V2H,V2MbW,V2MbH,V2MbStride,V2Stride,V2CStride,V2CsX,V2CsY,V2Chroma,V2Codec,
  V2Prog,V2LowDelay: LongInt;
 V2Have: Boolean;
 V2FrNum,V2FrDen,V2FrIdx,V2ExtN,V2ExtD,V2Aspect: LongInt;
 V2PicType,V2Struct,V2IntraDc,V2TopFirst,V2FramePredDct,V2Conceal,V2QType,
  V2IntraVlc,V2AltScan,V2RepeatFirst,V2ProgFrame,V2FirstField: LongInt;
 V2FCode: Array[0..1,0..1] Of LongInt;
 V2FullPel: Array[0..1] Of LongInt;
 V2IntraM,V2ChrIntraM,V2InterM,V2ChrInterM: Array[0..63] Of LongInt;
 V2Scan: PEABuffer;
 V2Qscale,V2MbX,V2MbY,V2MbSkipRun,V2MbIntra,V2IDct,V2MvDir,V2MvType,V2MbSkipped,
  V2FirstSlice: LongInt;
 V2LastDc: Array[0..2] Of LongInt;
 V2LastMv: Array[0..1,0..1,0..1] Of LongInt;
 V2Mv: Array[0..1,0..3,0..1] Of LongInt;
 V2FieldSel: Array[0..1,0..1] Of LongInt;
 V2Blk: Array[0..11] Of TH3Blk;
 V2BLast: Array[0..11] Of LongInt;
 V2DestY,V2DestC,V2LineY,V2LineC: LongInt;
 V2Sync,V2Closed,V2Dirty,V2EdgeV: LongInt;
 V2OutBuf: PEABuffer;
 V2OutBegun: Boolean;
 V2OutCount: LongInt;
 V2AllocW,V2AllocH,V2AllocC,V2AllocP,V2AllocCodec: LongInt;
Const
 V2DefIntra: Array[0..63] Of Byte=(
 8,16,19,22,26,27,29,34,16,16,22,24,27,29,34,37,19,22,26,27,29,34,34,38,22,22,
  26,27,29,34,37,40,22,26,27,29,
 32,35,40,48,26,27,29,32,35,40,48,58,26,27,29,34,38,46,56,69,27,29,35,38,46,56,
  69,83);
 V2DcLumCode: Array[0..11] Of Word=(
 $4,$0,$1,$5,$6,$e,$1e,$3e,$7e,$fe,$1fe,$1ff);
 V2DcLumBits: Array[0..11] Of Byte=(
 3,2,2,3,3,4,5,6,7,8,9,9);
 V2DcChrCode: Array[0..11] Of Word=(
 $0,$1,$2,$6,$e,$1e,$3e,$7e,$fe,$1fe,$3fe,$3ff);
 V2DcChrBits: Array[0..11] Of Byte=(
 2,2,2,3,4,5,6,7,8,9,10,10);
 V2Rl1Code: Array[0..112] Of Word=(
 $3,$4,$5,$6,$26,$21,$a,$1d,$18,$13,$10,$1a,$19,$18,$17,$1f,$1e,$1d,$1c,$1b,$1a,
  $19,$18,$17,$16,$15,$14,$13,
 $12,$11,$10,$18,$17,$16,$15,$14,$13,$12,$11,$10,$3,$6,$25,$c,$1b,$16,$15,$1f,
  $1e,$1d,$1c,$1b,$1a,$19,$13,$12,
 $11,$10,$5,$4,$b,$14,$14,$7,$24,$1c,$13,$6,$f,$12,$7,$9,$12,$5,$1e,$14,$4,$15,
  $7,$11,$5,$11,$27,$10,$23,$1a,
 $22,$19,$20,$18,$e,$17,$d,$16,$8,$15,$1f,$1a,$19,$17,$16,$1f,$1e,$1d,$1c,$1b,
  $1f,$1e,$1d,$1c,$1b,$1,$2);
 V2Rl1Len: Array[0..112] Of Byte=(
 2,4,5,7,8,8,10,12,12,12,12,13,13,13,13,14,14,14,14,14,14,14,14,14,14,14,14,14,
  14,14,14,15,15,15,15,15,15,15,
 15,15,3,6,8,10,12,13,13,15,15,15,15,15,15,15,16,16,16,16,4,7,10,12,13,5,8,12,
  13,5,10,12,6,10,13,6,12,16,6,12,
 7,12,7,13,8,13,8,16,8,16,8,16,10,16,10,16,10,16,12,12,12,12,12,13,13,13,13,13,
  16,16,16,16,16,6,2);
 V2Rl2Code: Array[0..112] Of Word=(
 $02,$06,$07,$1c,$1d,$05,$04,$7b,$7c,$23,$22,$fa,$fb,$fe,$ff,$1f,$1e,$1d,$1c,
  $1b,$1a,$19,$18,$17,$16,$15,$14,
 $13,$12,$11,$10,$18,$17,$16,$15,$14,$13,$12,$11,$10,$02,$06,$79,$27,$20,$16,
  $15,$1f,$1e,$1d,$1c,$1b,$1a,$19,
 $13,$12,$11,$10,$05,$07,$fc,$0c,$14,$07,$26,$1c,$13,$06,$fd,$12,$07,$04,$12,
  $06,$1e,$14,$04,$15,$05,$11,$78,
 $11,$7a,$10,$21,$1a,$25,$19,$24,$18,$05,$17,$07,$16,$0d,$15,$1f,$1a,$19,$17,
  $16,$1f,$1e,$1d,$1c,$1b,$1f,$1e,
 $1d,$1c,$1b,$01,$06);
 V2Rl2Len: Array[0..112] Of Byte=(
 2,3,4,5,5,6,6,7,7,8,8,8,8,8,8,14,14,14,14,14,14,14,14,14,14,14,14,14,14,14,14,
  15,15,15,15,15,15,15,15,15,3,5,
 7,8,8,13,13,15,15,15,15,15,15,15,16,16,16,16,5,7,8,10,13,5,8,12,13,6,8,12,6,9,
  13,7,12,16,7,12,7,12,7,13,7,13,
 8,16,8,16,8,16,9,16,9,16,10,16,12,12,12,12,12,13,13,13,13,13,16,16,16,16,16,6,
  4);
 V2Level: Array[0..110] Of ShortInt=(
 1,2,3,4,5,6,7,8,9,10,11,12,13,14,15,16,17,18,19,20,21,22,23,24,25,26,27,28,29,
  30,31,32,33,34,35,36,37,38,39,
 40,1,2,3,4,5,6,7,8,9,10,11,12,13,14,15,16,17,18,1,2,3,4,5,1,2,3,4,1,2,3,1,2,3,
  1,2,3,1,2,1,2,1,2,1,2,1,2,1,2,
 1,2,1,2,1,2,1,2,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1);
 V2Run: Array[0..110] Of ShortInt=(
 0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,
  0,1,1,1,1,1,1,1,1,1,1,1,1,1,1,
 1,1,1,1,2,2,2,2,2,3,3,3,3,4,4,4,5,5,5,6,6,6,7,7,8,8,9,9,10,10,11,11,12,12,13,
  13,14,14,15,15,16,16,17,18,19,
 20,21,22,23,24,25,26,27,28,29,30,31);
 V2IncCode: Array[0..35] Of Word=(
 $1,$3,$2,$3,$2,$3,$2,$7,$6,$b,$a,$9,$8,$7,$6,$17,$16,$15,$14,$13,$12,$23,$22,
  $21,$20,$1f,$1e,$1d,$1c,$1b,$1a,
 $19,$18,$8,$f,$0);
 V2IncLen: Array[0..35] Of Byte=(
 1,3,3,4,4,5,5,7,7,8,8,8,8,8,8,10,10,10,10,10,10,11,11,11,11,11,11,11,11,11,11,
  11,11,11,11,8);
 V2PatCode: Array[0..63] Of Word=(
 $1,$b,$9,$d,$d,$17,$13,$1f,$c,$16,$12,$1e,$13,$1b,$17,$13,$b,$15,$11,$1d,$11,
  $19,$15,$11,$f,$f,$d,$3,$f,$b,
 $7,$7,$a,$14,$10,$1c,$e,$e,$c,$2,$10,$18,$14,$10,$e,$a,$6,$6,$12,$1a,$16,$12,
  $d,$9,$5,$5,$c,$8,$4,$4,$7,$a,
 $8,$c);
 V2PatLen: Array[0..63] Of Byte=(
 9,5,5,6,4,7,7,8,4,7,7,8,5,8,8,8,4,7,7,8,5,8,8,8,6,8,8,9,5,8,8,9,4,7,7,8,6,8,8,
  9,5,8,8,8,5,8,8,9,5,8,8,8,5,8,
 8,9,5,8,8,9,3,5,5,6);
 V2MvCode: Array[0..16] Of Word=(
 $1,$1,$1,$1,$3,$5,$4,$3,$b,$a,$9,$11,$10,$f,$e,$d,$c);
 V2MvLen: Array[0..16] Of Byte=(
 1,2,3,4,6,7,7,7,9,9,9,10,10,10,10,10,10);
 V2NonLin: Array[0..31] Of Byte=(0,1,2,3,4,5,6,7,8,10,12,14,16,18,20,22,24,28,
  32,36,40,44,48,52,56,64,72,80,88,96,104,112);
 V2Pt: Array[0..6,0..1] Of Byte=((3,5),(1,2),(1,3),(1,1),(1,6),(1,5),(2,5));
 V2Bt: Array[0..10,0..1] Of Byte=((3,5),(2,3),(3,3),(2,4),(3,4),(2,2),(3,2),(1,
  6),(2,6),(3,6),(2,5));
 V2PtMb: Array[0..6] Of LongInt=(1,
  V2L0 Or V2Cbp Or V2ZeroMv Or 8,
  V2L0,
  V2L0 Or V2Cbp,
  65536 Or 1,
  65536 Or V2L0 Or V2Cbp Or V2ZeroMv Or 8,
  65536 Or V2L0 Or V2Cbp);
 V2BtMb: Array[0..10] Of LongInt=(1,V2L1,V2L1 Or V2Cbp,V2L0,V2L0 Or V2Cbp,V2L0
  Or V2L1,V2L0 Or V2L1 Or V2Cbp,
  65536 Or 1,65536 Or V2L1 Or V2Cbp,65536 Or V2L0 Or V2Cbp,65536 Or V2L0 Or V2L1
   Or V2Cbp);
 V2Rates: Array[0..14,0..1] Of LongInt=((0,0),(24000,1001),(24,1),(25,1),(30000,
  1001),(30,1),(50,1),(60000,1001),(60,1),(1,1),(5,1),(10,1),(12,1),(15,1),(0,
  0));
 V2Asp1: Array[0..14] Of Double=(0.0,1.0,0.6735,0.7031,0.7615,0.8055,0.8437,
  0.8935,0.9157,0.9815,1.0255,1.0695,1.0950,1.1575,1.2015);
Procedure V2BuildVlc(Var T: TH3Vlc; N: LongInt; Const Codes: Array Of Word;
 Const Lens: Array Of Byte);
Var I,J,Len,Span,Code: LongInt;
Begin
 T.Bits:=0;
 For I:=0 To N-1 Do If Lens[I]>T.Bits Then T.Bits:=Lens[I];
 For I:=0 To (LongInt(1) Shl T.Bits)-1 Do Begin T.Sym[I]:=-1; T.Len[I]:=0; End;
 For I:=0 To N-1 Do Begin
  Len:=Lens[I]; If Len=0 Then Continue;
  Code:=Codes[I]; Span:=LongInt(1) Shl (T.Bits-Len);
  For J:=0 To Span-1 Do Begin
   T.Sym[(Code Shl (T.Bits-Len))+J]:=I; T.Len[(Code Shl (T.Bits-Len))+J]:=Len;
  End;
 End;
End;
Procedure V2InitTables;
Var Tc: Array[0..11] Of Word; Tl: Array[0..11] Of Byte; I: LongInt;
Begin
 If V2Init Then Exit;
 V2Init:=True;
 V2BuildVlc(V2VRl1,113,V2Rl1Code,V2Rl1Len);
 V2BuildVlc(V2VRl2,113,V2Rl2Code,V2Rl2Len);
 V2BuildVlc(V2VDcL,12,V2DcLumCode,V2DcLumBits);
 V2BuildVlc(V2VDcC,12,V2DcChrCode,V2DcChrBits);
 V2BuildVlc(V2VInc,36,V2IncCode,V2IncLen);
 V2BuildVlc(V2VPat,64,V2PatCode,V2PatLen);
 V2BuildVlc(V2VMv,17,V2MvCode,V2MvLen);
 For I:=0 To 6 Do Begin Tc[I]:=V2Pt[I,0]; Tl[I]:=V2Pt[I,1]; End;
 V2BuildVlc(V2VPt,7,Tc,Tl);
 For I:=0 To 10 Do Begin Tc[I]:=V2Bt[I,0]; Tl[I]:=V2Bt[I,1]; End;
 V2BuildVlc(V2VBt,11,Tc,Tl);
End;
Function V2Sar(V,N: LongInt): LongInt;
Begin If V>=0 Then V2Sar:=V Shr N Else V2Sar:=-1-((-1-V) Shr N); End;
Function V2XBits(N: LongInt): LongInt;
Var V: LongInt;
Begin
 V:=H3Bits(N);
 If V>=(LongInt(1) Shl (N-1)) Then V2XBits:=V Else V2XBits:=V-((LongInt(1) Shl
  N)-1);
End;
Function V2DecodeDc(Comp: LongInt): LongInt;
Var Code: LongInt;
Begin
 If Comp=0 Then Code:=H3GetVlc(V2VDcL) Else Code:=H3GetVlc(V2VDcC);
 If Code<0 Then Begin V2DecodeDc:=$FFFF; Exit; End;
 If Code=0 Then V2DecodeDc:=0 Else V2DecodeDc:=V2XBits(Code);
End;
Function V2GetQscale: LongInt;
Var Q: LongInt;
Begin
 Q:=H3Bits(5);
 If V2QType<>0 Then V2GetQscale:=V2NonLin[Q] Else V2GetQscale:=Q Shl 1;
End;
Function V2DecMotion(FCode,Pred: LongInt): LongInt;
Var Code,Sign,Val,Shift,Bits: LongInt;
Begin
 Code:=H3GetVlc(V2VMv);
 If Code=0 Then Begin V2DecMotion:=Pred; Exit; End;
 If Code<0 Then Begin V2DecMotion:=$FFFF; Exit; End;
 Sign:=H3Bit;
 Shift:=FCode-1;
 Val:=Code;
 If Shift<>0 Then Begin
  Val:=(Val-1) Shl Shift;
  Val:=Val Or H3Bits(Shift);
  Inc(Val);
 End;
 If Sign<>0 Then Val:=-Val;
 Inc(Val,Pred);
 Bits:=5+Shift;
 Val:=Val And ((LongInt(1) Shl Bits)-1);
 If Val>=(LongInt(1) Shl (Bits-1)) Then Val:=Val-(LongInt(1) Shl Bits);
 V2DecMotion:=Val;
End;
Function V2Peek2: LongInt;
Begin V2Peek2:=H3Show(2); End;
Function V2Mpeg1Intra(N: LongInt): LongInt;
Var Comp,Diff,Dc,I,J,Sym,Level,Run,Sg: LongInt; Quit: Boolean;
Begin
 V2Mpeg1Intra:=-1;
 FillChar(V2Blk[N],SizeOf(TH3Blk),0);
 If N<=3 Then Comp:=0 Else Comp:=N-4+1;
 Diff:=V2DecodeDc(Comp);
 If Diff>=$FFFF Then Exit;
 Dc:=V2LastDc[Comp]+Diff; V2LastDc[Comp]:=Dc;
 V2Blk[N][0]:=SmallInt(Dc*V2IntraM[0]);
 I:=0;
 If V2Peek2<>2 Then Begin
  Repeat
   Sym:=H3GetVlc(V2VRl1);
   If Sym<0 Then Exit;
   If Sym<111 Then Begin
    Run:=V2Run[Sym]+1; Level:=V2Level[Sym];
    Inc(I,Run);
    If I>63 Then Exit;
    J:=V2Scan^[I];
    Level:=(Level*V2Qscale*V2IntraM[J]) Shr 4;
    Level:=(Level-1) Or 1;
    Sg:=H3Bit; If Sg<>0 Then Level:=-Level;
   End Else If Sym=111 Then Begin
    Run:=H3Bits(6)+1;
    Level:=H3SBits(8); H3Skip(8);
    If Level=-128 Then Level:=H3Bits(8)-256
    Else If Level=0 Then Level:=H3Bits(8);
    Inc(I,Run);
    If I>63 Then Exit;
    J:=V2Scan^[I];
    If Level<0 Then Begin
     Level:=-Level; Level:=(Level*V2Qscale*V2IntraM[J]) Shr 4; Level:=(Level-1)
      Or 1; Level:=-Level;
    End Else Begin
     Level:=(Level*V2Qscale*V2IntraM[J]) Shr 4; Level:=(Level-1) Or 1;
    End;
   End Else Exit;
   V2Blk[N][J]:=SmallInt(Level);
   Quit:=V2Peek2=2;
  Until Quit;
 End;
 H3Skip(2);
 V2BLast[N]:=I;
 V2Mpeg1Intra:=0;
End;
Function V2Mpeg1Inter(N: LongInt): LongInt;
Var I,J,Sym,Level,Run,Sg: LongInt; Quit: Boolean;
Begin
 V2Mpeg1Inter:=-1;
 FillChar(V2Blk[N],SizeOf(TH3Blk),0);
 I:=-1; Quit:=False;
 If H3Show(1)=1 Then Begin
  Level:=(3*V2Qscale*V2InterM[0]) Shr 5;
  Level:=(Level-1) Or 1;
  If H3Show(2)=3 Then Level:=-Level;
  V2Blk[N][0]:=SmallInt(Level);
  Inc(I);
  H3Skip(2);
  If V2Peek2=2 Then Quit:=True;
 End;
 If Not Quit Then Begin
  Repeat
   Sym:=H3GetVlc(V2VRl1);
   If Sym<0 Then Exit;
   If Sym<111 Then Begin
    Run:=V2Run[Sym]+1; Level:=V2Level[Sym];
    Inc(I,Run);
    If I>63 Then Exit;
    J:=V2Scan^[I];
    Level:=((Level*2+1)*V2Qscale*V2InterM[J]) Shr 5;
    Level:=(Level-1) Or 1;
    Sg:=H3Bit; If Sg<>0 Then Level:=-Level;
   End Else If Sym=111 Then Begin
    Run:=H3Bits(6)+1;
    Level:=H3SBits(8); H3Skip(8);
    If Level=-128 Then Level:=H3Bits(8)-256
    Else If Level=0 Then Level:=H3Bits(8);
    Inc(I,Run);
    If I>63 Then Exit;
    J:=V2Scan^[I];
    If Level<0 Then Begin
     Level:=-Level; Level:=((Level*2+1)*V2Qscale*V2InterM[J]) Shr 5; Level:=(
      Level-1) Or 1; Level:=-Level;
    End Else Begin
     Level:=((Level*2+1)*V2Qscale*V2InterM[J]) Shr 5; Level:=(Level-1) Or 1;
    End;
   End Else Exit;
   V2Blk[N][J]:=SmallInt(Level);
   If V2Peek2=2 Then Quit:=True;
  Until Quit;
 End;
 H3Skip(2);
 V2BLast[N]:=I;
 V2Mpeg1Inter:=0;
End;
Function V2Mpeg2Intra(N: LongInt): LongInt;
Var Comp,Diff,Dc,I,J,Sym,Level,Run,Mismatch,Sg: LongInt; Rl: PV2Vlc;
Begin
 V2Mpeg2Intra:=-1;
 FillChar(V2Blk[N],SizeOf(TH3Blk),0);
 If N<4 Then Begin Comp:=0; End Else Begin Comp:=(N And 1)+1; End;
 Diff:=V2DecodeDc(Comp);
 If Diff>=$FFFF Then Exit;
 Dc:=V2LastDc[Comp]+Diff; V2LastDc[Comp]:=Dc;
 V2Blk[N][0]:=SmallInt(Dc*(LongInt(1) Shl (3-V2IntraDc)));
 Mismatch:=V2Blk[N][0] Xor 1;
 I:=0;
 If V2IntraVlc<>0 Then Rl:=@V2VRl2 Else Rl:=@V2VRl1;
 Repeat
  Sym:=H3GetVlc(Rl^);
  If Sym<0 Then Exit;
  If Sym=112 Then Break;
  If Sym<111 Then Begin
   Run:=V2Run[Sym]+1; Level:=V2Level[Sym];
   Inc(I,Run);
   If I>63 Then Exit;
   J:=V2Scan^[I];
   If N<4 Then Level:=(Level*V2Qscale*V2IntraM[J]) Shr 4 Else Level:=(Level*
    V2Qscale*V2ChrIntraM[J]) Shr 4;
   Sg:=H3Bit; If Sg<>0 Then Level:=-Level;
  End Else Begin
   Run:=H3Bits(6)+1;
   Level:=H3SBits(12); H3Skip(12);
   Inc(I,Run);
   If I>63 Then Exit;
   J:=V2Scan^[I];
   If Level<0 Then Begin
    If N<4 Then Level:=(-Level*V2Qscale*V2IntraM[J]) Shr 4 Else Level:=(-Level*
     V2Qscale*V2ChrIntraM[J]) Shr 4;
    Level:=-Level;
   End Else Begin
    If N<4 Then Level:=(Level*V2Qscale*V2IntraM[J]) Shr 4 Else Level:=(Level*
     V2Qscale*V2ChrIntraM[J]) Shr 4;
   End;
  End;
  Mismatch:=Mismatch Xor Level;
  V2Blk[N][J]:=SmallInt(Level);
 Until False;
 V2Blk[N][63]:=SmallInt(V2Blk[N][63] Xor (Mismatch And 1));
 V2BLast[N]:=I;
 V2Mpeg2Intra:=0;
End;
Function V2Mpeg2Inter(N: LongInt): LongInt;
Var I,J,Sym,Level,Run,Mismatch,Q,Sg: LongInt; Mt: Array[0..63] Of LongInt; Quit:
 Boolean;
Begin
 V2Mpeg2Inter:=-1;
 FillChar(V2Blk[N],SizeOf(TH3Blk),0);
 If N<4 Then Move(V2InterM,Mt,SizeOf(Mt)) Else Move(V2ChrInterM,Mt,SizeOf(Mt));
 Mismatch:=1; I:=-1; Quit:=False;
 If H3Show(1)=1 Then Begin
  Level:=(3*V2Qscale*Mt[0]) Shr 5;
  If H3Show(2)=3 Then Level:=-Level;
  V2Blk[N][0]:=SmallInt(Level);
  Mismatch:=Mismatch Xor Level;
  Inc(I);
  H3Skip(2);
  If V2Peek2=2 Then Quit:=True;
 End;
 If Not Quit Then Begin
  Repeat
   Sym:=H3GetVlc(V2VRl1);
   If Sym<0 Then Exit;
   If Sym<111 Then Begin
    Run:=V2Run[Sym]+1; Level:=V2Level[Sym];
    Inc(I,Run);
    If I>63 Then Exit;
    J:=V2Scan^[I];
    Level:=((Level*2+1)*V2Qscale*Mt[J]) Shr 5;
    Sg:=H3Bit; If Sg<>0 Then Level:=-Level;
   End Else If Sym=111 Then Begin
    Run:=H3Bits(6)+1;
    Level:=H3SBits(12); H3Skip(12);
    Inc(I,Run);
    If I>63 Then Exit;
    J:=V2Scan^[I];
    If Level<0 Then Begin
     Level:=((-Level*2+1)*V2Qscale*Mt[J]) Shr 5; Level:=-Level;
    End Else Level:=((Level*2+1)*V2Qscale*Mt[J]) Shr 5;
   End Else Exit;
   Mismatch:=Mismatch Xor Level;
   V2Blk[N][J]:=SmallInt(Level);
   If V2Peek2=2 Then Quit:=True;
  Until Quit;
 End;
 H3Skip(2);
 V2Blk[N][63]:=SmallInt(V2Blk[N][63] Xor (Mismatch And 1));
 V2BLast[N]:=I;
 V2Mpeg2Inter:=0;
End;
Var
 V2Tmp: Array[0..24*24] Of Byte;
Procedure V2Fetch(Src: PEABuffer; SStr,EdgeW,EdgeH,X0,Y0,W,H,RowMul,Par:
 LongInt);
Var I,J,XX,YY: LongInt;
Begin
 For J:=0 To H Do Begin
  YY:=Y0+J; If YY<0 Then YY:=0 Else If YY>=EdgeH Then YY:=EdgeH-1;
  For I:=0 To W Do Begin
   XX:=X0+I; If XX<0 Then XX:=0 Else If XX>=EdgeW Then XX:=EdgeW-1;
   V2Tmp[J*24+I]:=Src^[(YY*RowMul+Par)*SStr+XX];
  End;
 End;
End;
Procedure V2Pel(Dst: PEABuffer; DOff,DStr: LongInt; W,H,Dxy: LongInt; Avg,NoRnd:
 Boolean);
Var X,Y,A,B,C,D,V: LongInt;
Begin
 For Y:=0 To H-1 Do
  For X:=0 To W-1 Do Begin
   A:=V2Tmp[Y*24+X];
   Case Dxy Of
    0: V:=A;
    1: Begin B:=V2Tmp[Y*24+X+1]; If NoRnd Then V:=(A+B) Shr 1 Else V:=(A+B+1)
     Shr 1; End;
    2: Begin C:=V2Tmp[(Y+1)*24+X]; If NoRnd Then V:=(A+C) Shr 1 Else V:=(A+C+1)
     Shr 1; End;
    Else Begin
     B:=V2Tmp[Y*24+X+1]; C:=V2Tmp[(Y+1)*24+X]; D:=V2Tmp[(Y+1)*24+X+1];
     If NoRnd Then V:=(A+B+C+D+1) Shr 2 Else V:=(A+B+C+D+2) Shr 2;
    End;
   End;
   If Avg Then V:=(Dst^[DOff+Y*DStr+X]+V+1) Shr 1;
   Dst^[DOff+Y*DStr+X]:=V;
  End;
End;
Procedure V2Motion(FieldBased,Bottom,Fsel: LongInt; Ref: LongInt; Mx,My,H,
 Is16x8,MbY: LongInt; Avg: Boolean);
Var
 Dxy,UvDxy,SrcX,SrcY,UvX,UvY,BlockYHalf,Mxc,Myc,RowMul,EdgeVY,EdgeVC,CW,CHh,DY,
  DC,CwBlk,Ch: LongInt; P: ^TV2Pic;
Begin
 P:=@V2Pic[Ref];
 BlockYHalf:=FieldBased Or Is16x8;
 If (FieldBased<>0) Or (V2Struct<>3) Then RowMul:=2 Else RowMul:=1;
 { hauteur de reference en lignes d'une trame (image trame) ou d'un champ }
 EdgeVY:=V2MbH*16; If RowMul=2 Then EdgeVY:=EdgeVY Shr 1;
 Dxy:=((My And 1) Shl 1) Or (Mx And 1);
 SrcX:=V2MbX*16+V2Sar(Mx,1);
 SrcY:=(MbY Shl (4-BlockYHalf))+V2Sar(My,1);
 If V2CsY<>0 Then Begin
  Mxc:=Mx Div 2; Myc:=My Div 2;
  UvDxy:=((Myc And 1) Shl 1) Or (Mxc And 1);
  UvX:=V2MbX*8+V2Sar(Mxc,1);
  UvY:=(MbY Shl (3-BlockYHalf))+V2Sar(Myc,1);
 End Else If V2CsX<>0 Then Begin
  Mxc:=Mx Div 2;
  UvDxy:=((My And 1) Shl 1) Or (Mxc And 1);
  UvX:=V2MbX*8+V2Sar(Mxc,1);
  UvY:=SrcY;
 End Else Begin
  UvDxy:=Dxy; UvX:=SrcX; UvY:=SrcY;
 End;
 { destination : lignes de la destination courante }
 DY:=V2DestY; DC:=V2DestC;
 If Bottom<>0 Then Begin Inc(DY,V2Stride); Inc(DC,V2CStride); End;
 { luma }
 V2Fetch(P^.Y,V2Stride,V2MbW*16,EdgeVY,SrcX,SrcY,16,H,RowMul,Fsel);
 V2Pel(V2Pic[V2Cur].Y,DY,V2LineY Shl FieldBased,16,H,Dxy,Avg,False);
 { chroma }
 If V2CsX<>0 Then CwBlk:=8 Else CwBlk:=16;
 If V2CsY<>0 Then Ch:=H Shr 1 Else Ch:=H;
 EdgeVC:=V2MbH*16; If V2CsY<>0 Then EdgeVC:=EdgeVC Shr 1; If RowMul=2 Then
  EdgeVC:=EdgeVC Shr 1;
 V2Fetch(P^.U,V2CStride,(V2MbW*16) Shr V2CsX,EdgeVC,UvX,UvY,CwBlk,Ch,RowMul,
  Fsel);
 V2Pel(V2Pic[V2Cur].U,DC,V2LineC Shl FieldBased,CwBlk,Ch,UvDxy,Avg,False);
 V2Fetch(P^.V,V2CStride,(V2MbW*16) Shr V2CsX,EdgeVC,UvX,UvY,CwBlk,Ch,RowMul,
  Fsel);
 V2Pel(V2Pic[V2Cur].V,DC,V2LineC Shl FieldBased,CwBlk,Ch,UvDxy,Avg,False);
End;
Procedure V2MvMotion(Dir: LongInt; Ref: LongInt; Avg: Boolean);
Var I,J,Ref2,SaveY,SaveC: LongInt; A: Boolean;
Begin
 Case V2MvType Of
  0: V2Motion(0,0,0,Ref,V2Mv[Dir,0,0],V2Mv[Dir,0,1],16,0,V2MbY,Avg);
  3: If V2Struct=3 Then Begin
      V2Motion(1,0,V2FieldSel[Dir,0],Ref,V2Mv[Dir,0,0],V2Mv[Dir,0,1],8,0,V2MbY,
       Avg);
      V2Motion(1,1,V2FieldSel[Dir,1],Ref,V2Mv[Dir,1,0],V2Mv[Dir,1,1],8,0,V2MbY,
       Avg);
     End Else Begin
      Ref2:=Ref;
      If ((V2Struct<>V2FieldSel[Dir,0]+1) And (V2PicType<>3) And (
       V2FirstField=0)) Or (Ref<0) Then Ref2:=V2Cur;
      V2Motion(0,0,V2FieldSel[Dir,0],Ref2,V2Mv[Dir,0,0],V2Mv[Dir,0,1],16,0,V2MbY
       Shr 1,Avg);
     End;
  2: Begin
      SaveY:=V2DestY; SaveC:=V2DestC;
      For I:=0 To 1 Do Begin
       If (((V2Struct=V2FieldSel[Dir,I]+1) Or (V2PicType=3) Or (
        V2FirstField<>0)) And (Ref>=0)) Then Ref2:=Ref Else Ref2:=V2Cur;
       V2Motion(0,0,V2FieldSel[Dir,I],Ref2,V2Mv[Dir,I,0],V2Mv[Dir,I,1],8,1,(
        V2MbY And -2)+I,Avg);
       Inc(V2DestY,16*V2Stride); Inc(V2DestC,(16 Shr V2CsY)*V2CStride);
      End;
      V2DestY:=SaveY; V2DestC:=SaveC;
     End;
  4: Begin
      A:=Avg;
      If V2Struct=3 Then Begin
       For I:=0 To 1 Do Begin
        For J:=0 To 1 Do V2Motion(1,J,J Xor I,Ref,V2Mv[Dir,2*I+J,0],V2Mv[Dir,2*
         I+J,1],8,0,V2MbY,A);
        A:=True;
       End;
      End Else Begin
       Ref2:=Ref; If Ref<0 Then Ref2:=V2Cur;
       For I:=0 To 1 Do Begin
        V2Motion(0,0,Ord(V2Struct<>I+1),Ref2,V2Mv[Dir,2*I,0],V2Mv[Dir,2*I,1],16,
         0,V2MbY Shr 1,A);
        A:=True;
        If V2FirstField=0 Then Ref2:=V2Cur;
       End;
      End;
     End;
 End;
End;
Procedure V2Recon;
Var
 DOffs,I,DctLine,DctOff,CLine,COff,Pd,Pc: LongInt; Cur: ^TV2Pic; Avg: Boolean;
  Y,U,V: PEABuffer;
 Procedure Put(N: LongInt; Pl: PEABuffer; Off,Line: LongInt; AddIt: Boolean);
 Begin
  If AddIt Then Begin
   If V2BLast[N]>=0 Then H3Idct(V2Blk[N],Pl,Off,Line,True);
  End Else H3Idct(V2Blk[N],Pl,Off,Line,False);
 End;
Begin
 Cur:=@V2Pic[V2Cur]; Y:=Cur^.Y; U:=Cur^.U; V:=Cur^.V;
 If V2MbIntra=0 Then Begin
  V2LastDc[0]:=128 Shl V2IntraDc; V2LastDc[1]:=V2LastDc[0]; V2LastDc[2]:=
   V2LastDc[0];
 End;
 Pd:=V2DestY; Pc:=V2DestC;
 DctLine:=V2LineY Shl V2IDct;
 If V2IDct<>0 Then DctOff:=V2LineY Else DctOff:=V2LineY*8;
 If V2MbIntra=0 Then Begin
  Avg:=False;
  If (V2MvDir And 1)<>0 Then Begin V2MvMotion(0,V2Last,False); Avg:=True; End;
  If (V2MvDir And 2)<>0 Then V2MvMotion(1,V2Next,Avg);
  Put(0,Y,Pd,DctLine,True); Put(1,Y,Pd+8,DctLine,True);
  Put(2,Y,Pd+DctOff,DctLine,True); Put(3,Y,Pd+DctOff+8,DctLine,True);
  If V2CsY<>0 Then Begin
   Put(4,U,Pc,V2LineC,True); Put(5,V,Pc,V2LineC,True);
  End Else Begin
   CLine:=V2LineC Shl V2IDct; If V2IDct<>0 Then COff:=V2LineC Else COff:=
    V2LineC*8;
   Put(4,U,Pc,CLine,True); Put(5,V,Pc,CLine,True);
   Put(6,U,Pc+COff,CLine,True); Put(7,V,Pc+COff,CLine,True);
   If V2CsX=0 Then Begin
    Put(8,U,Pc+8,CLine,True); Put(9,V,Pc+8,CLine,True);
    Put(10,U,Pc+8+COff,CLine,True); Put(11,V,Pc+8+COff,CLine,True);
   End;
  End;
 End Else Begin
  Put(0,Y,Pd,DctLine,False); Put(1,Y,Pd+8,DctLine,False);
  Put(2,Y,Pd+DctOff,DctLine,False); Put(3,Y,Pd+DctOff+8,DctLine,False);
  If V2CsY<>0 Then Begin
   Put(4,U,Pc,V2LineC,False); Put(5,V,Pc,V2LineC,False);
  End Else Begin
   CLine:=V2LineC Shl V2IDct; If V2IDct<>0 Then COff:=V2LineC Else COff:=
    V2LineC*8;
   Put(4,U,Pc,CLine,False); Put(5,V,Pc,CLine,False);
   Put(6,U,Pc+COff,CLine,False); Put(7,V,Pc+COff,CLine,False);
   If V2CsX=0 Then Begin
    Put(8,U,Pc+8,CLine,False); Put(9,V,Pc+8,CLine,False);
    Put(10,U,Pc+8+COff,CLine,False); Put(11,V,Pc+8+COff,CLine,False);
   End;
  End;
 End;
End;
Function V2GetDmv: LongInt;
Begin
 If H3Bit<>0 Then V2GetDmv:=1-(H3Bit Shl 1) Else V2GetDmv:=0;
End;
Function V2DecodeMb: LongInt;
Var
 I,J,K,Cbp,Val,MbType,MotionType,Xy,BlockCount,Prev,Dmx,Dmy,Mx,My,M,MyShift:
  LongInt;
Begin
 V2DecodeMb:=-1;
 Xy:=V2MbX+V2MbY*V2MbStride;
 BlockCount:=4+(LongInt(1) Shl V2Chroma);
 Dec(V2MbSkipRun);
 If V2MbSkipRun+1<>0 Then Begin
  { macrobloc saute }
  If V2PicType=2 Then Begin
   V2MbSkipped:=1;
   V2Pic[V2Cur].Mt^[Xy]:=V2Skip Or V2L0 Or V2M16x16;
  End Else Begin
   If V2MbX<>0 Then Prev:=V2Pic[V2Cur].Mt^[Xy-1]
   Else Prev:=V2Pic[V2Cur].Mt^[V2MbW+(V2MbY-1)*V2MbStride-1];
   If (Prev And 7)<>0 Then Exit;
   V2Pic[V2Cur].Mt^[Xy]:=Prev Or V2Skip;
   If (V2Mv[0,0,0] Or V2Mv[0,0,1] Or V2Mv[1,0,0] Or V2Mv[1,0,1])=0 Then
    V2MbSkipped:=1;
  End;
  V2DecodeMb:=0; Exit;
 End;
 Case V2PicType Of
  1: Begin
   If H3Bit=0 Then Begin
    If H3Bit=0 Then Exit;
    MbType:=V2Quant Or 1;
   End Else MbType:=1;
  End;
  2: Begin
   MbType:=H3GetVlc(V2VPt);
   If MbType<0 Then Exit;
   MbType:=V2PtMb[MbType];
  End;
  Else Begin
   MbType:=H3GetVlc(V2VBt);
   If MbType<0 Then Exit;
   MbType:=V2BtMb[MbType];
  End;
 End;
 If (MbType And 7)<>0 Then Begin
  { macrobloc intra }
  If (V2Struct=3) And (V2FramePredDct=0) Then V2IDct:=H3Bit;
  If (MbType And V2Quant)<>0 Then V2Qscale:=V2GetQscale;
  If V2Conceal<>0 Then Begin
   If V2Struct<>3 Then H3Skip(1);
   V2Mv[0,0,0]:=V2DecMotion(V2FCode[0,0],V2LastMv[0,0,0]);
   V2LastMv[0,0,0]:=V2Mv[0,0,0]; V2LastMv[0,1,0]:=V2Mv[0,0,0];
   V2Mv[0,0,1]:=V2DecMotion(V2FCode[0,1],V2LastMv[0,0,1]);
   V2LastMv[0,0,1]:=V2Mv[0,0,1]; V2LastMv[0,1,1]:=V2Mv[0,0,1];
   H3Skip(1);
  End Else FillChar(V2LastMv,SizeOf(V2LastMv),0);
  V2MbIntra:=1;
  For I:=0 To 11 Do V2BLast[I]:=-1;
  If V2Codec=2 Then Begin
   For I:=0 To BlockCount-1 Do If V2Mpeg2Intra(I)<0 Then Exit;
  End Else Begin
   For I:=0 To 5 Do If V2Mpeg1Intra(I)<0 Then Exit;
  End;
 End Else Begin
  If (MbType And V2ZeroMv)<>0 Then Begin
   V2MvDir:=1;
   If V2Struct=3 Then Begin
    If V2FramePredDct=0 Then V2IDct:=H3Bit;
    V2MvType:=0;
   End Else Begin
    V2MvType:=3; MbType:=MbType Or V2Il;
    V2FieldSel[0,0]:=V2Struct-1;
   End;
   If (MbType And V2Quant)<>0 Then V2Qscale:=V2GetQscale;
   FillChar(V2LastMv,SizeOf(V2LastMv),0);
   V2Mv[0,0,0]:=0; V2Mv[0,0,1]:=0;
  End Else Begin
   If (V2Struct=3) And (V2FramePredDct<>0) Then MotionType:=2
   Else Begin
    MotionType:=H3Bits(2);
    If (V2Struct=3) And ((MbType And V2Cbp)<>0) Then V2IDct:=H3Bit;
   End;
   If (MbType And V2Quant)<>0 Then V2Qscale:=V2GetQscale;
   V2MvDir:=(MbType Shr 13) And 3;
   Case MotionType Of
    2: If V2Struct=3 Then Begin
        MbType:=MbType Or V2M16x16; V2MvType:=0;
        For I:=0 To 1 Do If (MbType And (LongInt(12288) Shl (2*I)))<>0 Then
         Begin
         V2Mv[I,0,0]:=V2DecMotion(V2FCode[I,0],V2LastMv[I,0,0]);
         If V2Mv[I,0,0]>=$FFFF Then Exit;
         V2LastMv[I,0,0]:=V2Mv[I,0,0]; V2LastMv[I,1,0]:=V2Mv[I,0,0];
         V2Mv[I,0,1]:=V2DecMotion(V2FCode[I,1],V2LastMv[I,0,1]);
         V2LastMv[I,0,1]:=V2Mv[I,0,1]; V2LastMv[I,1,1]:=V2Mv[I,0,1];
         If V2FullPel[I]<>0 Then Begin V2Mv[I,0,0]:=V2Mv[I,0,0]*2; V2Mv[I,0,1]:=
          V2Mv[I,0,1]*2; End;
        End;
       End Else Begin
        MbType:=MbType Or V2M16x8 Or V2Il; V2MvType:=2;
        For I:=0 To 1 Do If (MbType And (LongInt(12288) Shl (2*I)))<>0 Then
         For J:=0 To 1 Do Begin
          V2FieldSel[I,J]:=H3Bit;
          For K:=0 To 1 Do Begin
           Val:=V2DecMotion(V2FCode[I,K],V2LastMv[I,J,K]);
           V2LastMv[I,J,K]:=Val; V2Mv[I,J,K]:=Val;
          End;
         End;
       End;
    1: Begin
        V2MvType:=3;
        If V2Struct=3 Then Begin
         MbType:=MbType Or V2M16x8 Or V2Il;
         For I:=0 To 1 Do If (MbType And (LongInt(12288) Shl (2*I)))<>0 Then
          For J:=0 To 1 Do Begin
           V2FieldSel[I,J]:=H3Bit;
           Val:=V2DecMotion(V2FCode[I,0],V2LastMv[I,J,0]);
           V2LastMv[I,J,0]:=Val; V2Mv[I,J,0]:=Val;
           Val:=V2DecMotion(V2FCode[I,1],V2Sar(V2LastMv[I,J,1],1));
           V2LastMv[I,J,1]:=2*Val; V2Mv[I,J,1]:=Val;
          End;
        End Else Begin
         MbType:=MbType Or V2M16x16 Or V2Il;
         For I:=0 To 1 Do If (MbType And (LongInt(12288) Shl (2*I)))<>0 Then
          Begin
          V2FieldSel[I,0]:=H3Bit;
          For K:=0 To 1 Do Begin
           Val:=V2DecMotion(V2FCode[I,K],V2LastMv[I,0,K]);
           V2LastMv[I,0,K]:=Val; V2LastMv[I,1,K]:=Val; V2Mv[I,0,K]:=Val;
          End;
         End;
        End;
       End;
    3: Begin
        If V2Prog<>0 Then Exit;
        V2MvType:=4;
        For I:=0 To 1 Do If (MbType And (LongInt(12288) Shl (2*I)))<>0 Then
         Begin
         If V2Struct=3 Then MyShift:=1 Else MyShift:=0;
         Mx:=V2DecMotion(V2FCode[I,0],V2LastMv[I,0,0]);
         V2LastMv[I,0,0]:=Mx; V2LastMv[I,1,0]:=Mx;
         Dmx:=V2GetDmv;
         My:=V2DecMotion(V2FCode[I,1],V2Sar(V2LastMv[I,0,1],MyShift));
         Dmy:=V2GetDmv;
         V2LastMv[I,0,1]:=My*(LongInt(1) Shl MyShift); V2LastMv[I,1,1]:=My*(
          LongInt(1) Shl MyShift);
         V2Mv[I,0,0]:=Mx; V2Mv[I,0,1]:=My; V2Mv[I,1,0]:=Mx; V2Mv[I,1,1]:=My;
         If V2Struct=3 Then Begin
          MbType:=MbType Or V2M16x16 Or V2Il;
          If V2TopFirst<>0 Then M:=1 Else M:=3;
          V2Mv[I,2,0]:=V2Sar(Mx*M+Ord(Mx>0),1)+Dmx;
          V2Mv[I,2,1]:=V2Sar(My*M+Ord(My>0),1)+Dmy-1;
          M:=4-M;
          V2Mv[I,3,0]:=V2Sar(Mx*M+Ord(Mx>0),1)+Dmx;
          V2Mv[I,3,1]:=V2Sar(My*M+Ord(My>0),1)+Dmy+1;
         End Else Begin
          MbType:=MbType Or V2M16x16;
          V2Mv[I,2,0]:=V2Sar(Mx+Ord(Mx>0),1)+Dmx;
          V2Mv[I,2,1]:=V2Sar(My+Ord(My>0),1)+Dmy;
          If V2Struct=1 Then Dec(V2Mv[I,2,1]) Else Inc(V2Mv[I,2,1]);
         End;
        End;
       End;
    Else Exit;
   End;
  End;
  V2MbIntra:=0;
  For I:=0 To 11 Do V2BLast[I]:=-1;
  If (MbType And V2Cbp)<>0 Then Begin
   Cbp:=H3GetVlc(V2VPat);
   If BlockCount>6 Then Begin
    Cbp:=Cbp*(LongInt(1) Shl (BlockCount-6));
    Cbp:=Cbp Or H3Bits(BlockCount-6);
   End;
   If Cbp<=0 Then Exit;
   If V2Codec=2 Then Begin
    Cbp:=Cbp Shl (12-BlockCount);
    For I:=0 To BlockCount-1 Do Begin
     If (Cbp And (1 Shl 11))<>0 Then Begin
      If V2Mpeg2Inter(I)<0 Then Exit;
     End;
     Cbp:=Cbp+Cbp;
    End;
   End Else Begin
    For I:=0 To 5 Do Begin
     If (Cbp And 32)<>0 Then Begin
      If V2Mpeg1Inter(I)<0 Then Exit;
     End;
     Cbp:=Cbp+Cbp;
    End;
   End;
  End;
 End;
 V2Pic[V2Cur].Mt^[Xy]:=MbType;
 V2DecodeMb:=0;
End;
Procedure V2SetDest;
Var Row: LongInt;
Begin
 If V2Struct=3 Then Begin
  V2LineY:=V2Stride; V2LineC:=V2CStride;
  V2DestY:=V2MbY*16*V2Stride+V2MbX*16;
  V2DestC:=(V2MbY*(16 Shr V2CsY))*V2CStride+V2MbX*(16 Shr V2CsX);
 End Else Begin
  V2LineY:=V2Stride*2; V2LineC:=V2CStride*2;
  Row:=V2MbY Shr 1;
  V2DestY:=Row*16*V2LineY+V2MbX*16;
  V2DestC:=Row*(16 Shr V2CsY)*V2LineC+V2MbX*(16 Shr V2CsX);
  If V2Struct=2 Then Begin Inc(V2DestY,V2Stride); Inc(V2DestC,V2CStride); End;
 End;
End;
Procedure V2CleanBuffers;
Begin
 V2LastDc[0]:=LongInt(1) Shl (7+V2IntraDc); V2LastDc[1]:=V2LastDc[0]; V2LastDc[
  2]:=V2LastDc[0];
 FillChar(V2LastMv,SizeOf(V2LastMv),0);
End;
Function V2DecodeSlice(MbRow: LongInt): LongInt;
Var Code,I,FieldPic: LongInt; Ret: LongInt;
Label Eos;
Begin
 V2DecodeSlice:=-1;
 If V2Struct<>3 Then FieldPic:=1 Else FieldPic:=0;
 If (V2Codec<>1) And (V2MbH>2800 Div 16) Then H3Skip(3);
 V2CleanBuffers;
 V2IDct:=0;
 V2Qscale:=V2GetQscale;
 If V2Qscale=0 Then Exit;
 { extra slice info }
 While H3Bit<>0 Do Begin H3Skip(8); If H3Left<0 Then Exit; End;
 V2MbX:=0;
 While H3Left>0 Do Begin
  Code:=H3GetVlc(V2VInc);
  If Code<0 Then Exit;
  If Code>=33 Then Begin
   If Code=33 Then Inc(V2MbX,33);
  End Else Begin
   Inc(V2MbX,Code); Break;
  End;
 End;
 If V2MbX>=V2MbW Then Exit;
 V2MbY:=MbRow;
 V2MbSkipRun:=0;
 V2SetDest;
 Repeat
  Ret:=V2DecodeMb;
  If Ret<0 Then Exit;
  V2Recon;
  Inc(V2DestY,16); Inc(V2DestC,16 Shr V2CsX);
  V2MbSkipped:=0;
  Inc(V2MbX);
  If V2MbX>=V2MbW Then Begin
   V2MbX:=0; Inc(V2MbY,1 Shl FieldPic);
   If V2MbY>=V2MbH Then Begin
    I:=H3Left;
    If (I<0) Or ((I<>0) And (H3Show(23)<>0) And (I>=23)) Or ((I<>0) And (I<23)
     And (H3Show(I)<>0)) Then Exit;
    GoTo Eos;
   End;
   I:=H3Left;
   If (V2MbY>=((V2H+15) Shr 4)) And (V2Prog=0) And (I<=25) And (I>=0) And (
    V2MbSkipRun=-1) And ((I=0) Or (H3Show(I)=0)) Then GoTo Eos;
   V2SetDest;
  End;
  If V2MbSkipRun=-1 Then Begin
   V2MbSkipRun:=0;
   Repeat
    Code:=H3GetVlc(V2VInc);
    If Code<0 Then Exit;
    If Code>=33 Then Begin
     If Code=33 Then Inc(V2MbSkipRun,33)
     Else If Code=35 Then Begin
      If (V2MbSkipRun<>0) Or (H3Show(15)<>0) Then Exit;
      GoTo Eos;
     End;
    End Else Begin
     Inc(V2MbSkipRun,Code); Break;
    End;
   Until False;
   If V2MbSkipRun<>0 Then Begin
    If V2PicType=1 Then Exit;
    V2MbIntra:=0;
    For I:=0 To 11 Do V2BLast[I]:=-1;
    If V2Struct=3 Then V2MvType:=0 Else V2MvType:=3;
    If V2PicType=2 Then Begin
     V2MvDir:=1;
     V2Mv[0,0,0]:=0; V2Mv[0,0,1]:=0;
     FillChar(V2LastMv[0],SizeOf(V2LastMv[0]),0);
     V2FieldSel[0,0]:=(V2Struct-1) And 1;
    End Else Begin
     V2Mv[0,0,0]:=V2LastMv[0,0,0]; V2Mv[0,0,1]:=V2LastMv[0,0,1];
     V2Mv[1,0,0]:=V2LastMv[1,0,0]; V2Mv[1,0,1]:=V2LastMv[1,0,1];
     V2FieldSel[0,0]:=(V2Struct-1) And 1; V2FieldSel[1,0]:=(V2Struct-1) And 1;
    End;
   End;
  End;
 Until False;
Eos:
 If H3Left<0 Then Exit;
 V2DecodeSlice:=0;
End;
Procedure V2FreeAll;
Var I: LongInt;
Begin
 If Not V2Have Then Exit;
 For I:=0 To 5 Do Begin
  FreeMem(V2Pic[I].Y); FreeMem(V2Pic[I].U); FreeMem(V2Pic[I].V); FreeMem(V2Pic[
   I].Mt);
 End;
 V2Have:=False;
End;
Procedure V2Alloc;
Var I,YS,CS: LongInt;
Begin
 V2FreeAll;
 V2MbW:=(V2W+15) Div 16;
 If (V2Codec=2) And (V2Prog=0) Then V2MbH:=(V2H+31) Div 32*2 Else V2MbH:=(V2H+
  15) Div 16;
 V2MbStride:=V2MbW+1;
 Case V2Chroma Of 1: Begin V2CsX:=1; V2CsY:=1; End; 2: Begin V2CsX:=1; V2CsY:=0;
  End; Else Begin V2CsX:=0; V2CsY:=0; End; End;
 V2Stride:=V2MbW*16; V2CStride:=V2Stride Shr V2CsX;
 YS:=V2Stride*V2MbH*16; CS:=V2CStride*(V2MbH*16 Shr V2CsY);
 For I:=0 To 5 Do Begin
  GetMem(V2Pic[I].Y,YS+64); GetMem(V2Pic[I].U,CS+64); GetMem(V2Pic[I].V,CS+64);
  FillChar(V2Pic[I].Y^,YS+64,0); FillChar(V2Pic[I].U^,CS+64,0); FillChar(V2Pic[
   I].V^,CS+64,0);
  GetMem(V2Pic[I].Mt,V2MbStride*(V2MbH+2)*4); FillChar(V2Pic[I].Mt^,V2MbStride*(
   V2MbH+2)*4,0);
  V2Pic[I].Used:=False; V2Pic[I].Ref:=False;
 End;
 V2Cur:=-1; V2Last:=-1; V2Next:=-1;
 V2Have:=True;
End;
Function V2FindFree: LongInt;
Var I: LongInt;
Begin
 For I:=0 To 5 Do If Not V2Pic[I].Used Then Begin V2FindFree:=I; Exit; End;
 V2FindFree:=0;
End;
Procedure V2Gray(I: LongInt);
Begin
 FillChar(V2Pic[I].Y^,V2Stride*V2MbH*16,128);
 FillChar(V2Pic[I].U^,V2CStride*(V2MbH*16 Shr V2CsY),128);
 FillChar(V2Pic[I].V^,V2CStride*(V2MbH*16 Shr V2CsY),128);
End;
Procedure V2FrameStart;
Var I,Idx: LongInt;
Begin
 { liberation des images devenues inutiles }
 If (V2PicType<>3) And (V2Last>=0) And (V2Last<>V2Next) Then V2Pic[
  V2Last].Used:=False;
 For I:=0 To 5 Do If (I<>V2Last) And (I<>V2Next) And (Not V2Pic[I].Ref Or True)
  Then Begin
  If (I<>V2Last) And (I<>V2Next) Then Begin V2Pic[I].Used:=False; V2Pic[I].Ref:=
   False; End;
 End;
 Idx:=V2FindFree;
 V2Cur:=Idx;
 V2Pic[Idx].Used:=True;
 V2Pic[Idx].Ref:=V2PicType<>3;
 V2Pic[Idx].PType:=V2PicType;
 V2Pic[Idx].Ilace:=(V2ProgFrame=0) And (V2Prog=0);
 V2Pic[Idx].Tff:=V2TopFirst<>0;
 FillChar(V2Pic[Idx].Mt^,V2MbStride*(V2MbH+2)*4,0);
 If V2PicType<>3 Then Begin
  V2Last:=V2Next;
  V2Next:=V2Cur;
 End;
 If (V2Last<0) And (V2PicType<>1) Then Begin
  I:=V2FindFree; V2Last:=I; V2Pic[I].Used:=True; V2Pic[I].Ref:=True; V2Gray(I);
 End;
 If (V2Next<0) And (V2PicType=3) Then Begin
  I:=V2FindFree; V2Next:=I; V2Pic[I].Used:=True; V2Pic[I].Ref:=True; V2Gray(I);
 End;
End;
Function V2Sequence: Boolean;
Var Width,Height,I,J: LongInt;
Begin
 V2Sequence:=False;
 Width:=H3Bits(12); Height:=H3Bits(12);
 V2Aspect:=H3Bits(4);
 V2FrIdx:=H3Bits(4);
 If (V2FrIdx=0) Or (V2FrIdx>13) Then V2FrIdx:=1;
 H3Skip(18);
 If H3Bit=0 Then Exit;
 H3Skip(10); H3Skip(1);
 If H3Bit<>0 Then Begin
  For I:=0 To 63 Do Begin
   J:=H3Bits(8);
   If J=0 Then Exit;
   If I=0 Then If J<>8 Then J:=8;
   V2IntraM[H3Zigzag[I]]:=J; V2ChrIntraM[H3Zigzag[I]]:=J;
  End;
 End Else
  For I:=0 To 63 Do Begin V2IntraM[I]:=V2DefIntra[I]; V2ChrIntraM[I]:=
   V2DefIntra[I]; End;
 If H3Bit<>0 Then Begin
  For I:=0 To 63 Do Begin
   J:=H3Bits(8);
   If J=0 Then Exit;
   V2InterM[H3Zigzag[I]]:=J; V2ChrInterM[H3Zigzag[I]]:=J;
  End;
 End Else
  For I:=0 To 63 Do Begin V2InterM[H3Zigzag[I]]:=16; V2ChrInterM[H3Zigzag[I]]:=
   16; End;
 If H3Show(23)<>0 Then Exit;
 V2W:=Width; V2H:=Height;
 V2Prog:=1; V2ProgFrame:=1; V2Struct:=3; V2FirstField:=0; V2FramePredDct:=1;
  V2Chroma:=1; V2Codec:=1;
 V2Sequence:=True;
End;
Procedure V2SeqExt;
Var HExt,VExt: LongInt;
Begin
 H3Skip(1); H3Skip(3); H3Skip(4);
 V2Prog:=H3Bit;
 V2Chroma:=H3Bits(2);
 If V2Chroma=0 Then V2Chroma:=1;
 HExt:=H3Bits(2); VExt:=H3Bits(2);
 V2W:=V2W Or (HExt Shl 12); V2H:=V2H Or (VExt Shl 12);
 H3Skip(12); H3Skip(1); H3Skip(8);
 V2LowDelay:=H3Bit;
 V2ExtN:=H3Bits(2)+1; V2ExtD:=H3Bits(5)+1;
 V2Codec:=2;
End;
Procedure V2LoadMatrix(Intra: Boolean; Both,Chroma: Boolean);
Var I,J: LongInt;
Begin
 For I:=0 To 63 Do Begin
  J:=H3Bits(8);
  If J=0 Then Exit;
  If Intra And (I=0) And (J<>8) Then J:=8;
  If Intra Then Begin
   V2ChrIntraM[H3Zigzag[I]]:=J; If Both Then V2IntraM[H3Zigzag[I]]:=J;
  End Else Begin
   V2ChrInterM[H3Zigzag[I]]:=J; If Both Then V2InterM[H3Zigzag[I]]:=J;
  End;
 End;
End;
Procedure V2QuantExt;
Begin
 If H3Bit<>0 Then V2LoadMatrix(True,True,True);
 If H3Bit<>0 Then V2LoadMatrix(False,True,True);
 If H3Bit<>0 Then V2LoadMatrix(True,False,True);
 If H3Bit<>0 Then V2LoadMatrix(False,False,True);
End;
Procedure V2SetScan;
Begin
 If V2AltScan<>0 Then V2Scan:=@H3AltV Else V2Scan:=@H3Zigzag;
End;
Function V2PicCodingExt: Boolean;
Begin
 V2FullPel[0]:=0; V2FullPel[1]:=0;
 V2FCode[0,0]:=H3Bits(4); V2FCode[0,1]:=H3Bits(4); V2FCode[1,0]:=H3Bits(4);
  V2FCode[1,1]:=H3Bits(4);
 If V2FCode[0,0]=0 Then Inc(V2FCode[0,0]); If V2FCode[0,1]=0 Then Inc(V2FCode[0,
  1]);
 If V2FCode[1,0]=0 Then Inc(V2FCode[1,0]); If V2FCode[1,1]=0 Then Inc(V2FCode[1,
  1]);
 V2IntraDc:=H3Bits(2); V2Struct:=H3Bits(2); V2TopFirst:=H3Bit; V2FramePredDct:=
  H3Bit; V2Conceal:=H3Bit;
 V2QType:=H3Bit; V2IntraVlc:=H3Bit; V2AltScan:=H3Bit; V2RepeatFirst:=H3Bit;
  H3Skip(1); V2ProgFrame:=H3Bit;
 V2SetScan;
 V2PicCodingExt:=True;
End;
Function V2PictureHdr: Boolean;
Var FC: LongInt;
Begin
 V2PictureHdr:=False;
 H3Skip(10);
 V2PicType:=H3Bits(3);
 If (V2PicType=0) Or (V2PicType>3) Then Exit;
 H3Skip(16);
 If (V2PicType=2) Or (V2PicType=3) Then Begin
  V2FullPel[0]:=H3Bit;
  FC:=H3Bits(3); If FC=0 Then FC:=1;
  V2FCode[0,0]:=FC; V2FCode[0,1]:=FC;
 End;
 If V2PicType=3 Then Begin
  V2FullPel[1]:=H3Bit;
  FC:=H3Bits(3); If FC=0 Then FC:=1;
  V2FCode[1,0]:=FC; V2FCode[1,1]:=FC;
 End;
 V2PictureHdr:=True;
End;
{ image prete (ordre d'affichage) : remise au programme }
Procedure V2Emit(P: LongInt);
Begin
 Inc(V2OutCount);
 VidFrameOut(V2Pic[P].Y,V2Pic[P].U,V2Pic[P].V,V2W,V2H,V2Stride,V2CStride,V2CsX,V2CsY,V2Pic[P].PType);
End;
Procedure V2Packet(Pk: PEABuffer; Len: LongInt);
Var
 Pos,SC,LastCode,SkipFrame,MbRow,Ext,I,Consumed,Ret0: LongInt; Ok: Boolean;
  Code: LongWord; Found: Boolean;
 Procedure NextSC;
 Begin
  Found:=False;
  While Pos+3<Len Do Begin
   If (Pk^[Pos]=0) And (Pk^[Pos+1]=0) And (Pk^[Pos+2]=1) Then Begin Found:=True;
    SC:=Pk^[Pos+3]; Inc(Pos,4); Exit; End;
   Inc(Pos);
  End;
 End;
Begin
 Pos:=0; LastCode:=0; SkipFrame:=0;
 FillChar(Pk^[Len],16,0);
 H3Buf:=Pk;
 Repeat
  NextSC;
  If Not Found Then Break;
  H3Pos:=Pos*8; H3Size:=Len;
  Case SC Of
   $B3: If LastCode=0 Then Begin
         If V2Sequence Then V2Sync:=1;
        End;
   $00: Begin
         If (LastCode=0) Or (LastCode=$101) Then Begin
          { postinit }
          If (Not V2Have) Or (V2AllocW<>V2W) Or (V2AllocH<>V2H) Or (
           V2AllocC<>V2Chroma) Or (V2AllocP<>V2Prog) Or (V2AllocCodec<>V2Codec)
           Then Begin
           V2Alloc; V2AllocW:=V2W; V2AllocH:=V2H; V2AllocC:=V2Chroma; V2AllocP:=
            V2Prog; V2AllocCodec:=V2Codec;
          End;
          If Not V2PictureHdr Then V2PicType:=0;
          V2FirstSlice:=1; LastCode:=0;
          LastCode:=$100;
         End;
        End;
   $B5: Begin
         Ext:=H3Bits(4);
         Case Ext Of
          1: If LastCode=0 Then V2SeqExt;
          3: V2QuantExt;
          8: If LastCode=$100 Then V2PicCodingExt;
         End;
        End;
   $B8: If LastCode=0 Then Begin
         V2FirstField:=0;
         H3Skip(25); V2Closed:=H3Bit; H3Skip(1);
         V2Sync:=1;
        End;
   $01..$AF: If (LastCode<>0) Then Begin
         If (V2Prog<>0) And (V2ProgFrame=0) Then V2ProgFrame:=1;
         If (V2Struct=0) Or ((V2ProgFrame<>0) And (V2Struct<>3)) Then V2Struct:=
          3;
         If LastCode=$100 Then Begin
          If V2Struct=3 Then V2FirstField:=0 Else V2FirstField:=V2FirstField Xor
           1;
         End;
         MbRow:=SC-1;
         If (V2Codec<>1) And (V2MbH>2800 Div 16) Then MbRow:=MbRow+((Pk^[Pos]
          And $E0) Shl 2);
         If V2Struct<>3 Then MbRow:=MbRow Shl 1;
         If V2Struct=2 Then Inc(MbRow);
         LastCode:=$101;
         Ok:=True;
         If MbRow>=V2MbH Then Ok:=False;
         If Ok And (V2Last<0) And (V2PicType=3) And (V2Closed=0) Then Begin
          SkipFrame:=1; Ok:=False; End;
         If V2PicType=1 Then V2Sync:=1;
         If Ok And (V2Next<0) And (V2PicType=2) And (V2Sync=0) Then Begin
          SkipFrame:=1; Ok:=False; End;
         If Ok And (V2PicType=0) Then Ok:=False;
         If Ok Then Begin
          If V2FirstSlice<>0 Then Begin
           SkipFrame:=0; V2FirstSlice:=0;
           If (V2FirstField<>0) Or (V2Struct=3) Then V2FrameStart;
          End;
          If V2Cur>=0 Then Begin
           V2EdgeV:=0;
           H3Pos:=Pos*8; H3Size:=Len;
           Ret0:=V2DecodeSlice(MbRow);
           { avance au-dela de la tranche }
           Consumed:=(H3Pos-Pos*8-1) Div 8; If Consumed<0 Then Consumed:=0;
           If Ret0>=0 Then Inc(Pos,Consumed);
          End;
         End;
        End;
  End;
 Until False;
 { fin du paquet : slice_end }
 If (V2Cur>=0) And (V2FirstField=0) And (V2FirstSlice=0) And (SkipFrame=0) Then
  Begin
  If (V2PicType=3) Or (V2LowDelay<>0) Then V2Emit(V2Cur)
  Else If V2Last>=0 Then V2Emit(V2Last);
 End;
End;
Procedure V2Reset;
Begin
 V2Init:=False; V2InitTables; V2Have:=False; V2OutBuf:=Nil; V2OutBegun:=False;
  V2OutCount:=0;
 V2Cur:=-1; V2Last:=-1; V2Next:=-1; V2Sync:=0; V2Closed:=0; V2LowDelay:=0;
 V2W:=0; V2H:=0; V2Chroma:=1; V2Prog:=1; V2Codec:=1; V2Struct:=3; V2PicType:=0;
  V2FirstField:=0; V2FirstSlice:=0;
 V2FramePredDct:=1; V2ProgFrame:=1; V2IntraDc:=0; V2AltScan:=0; V2IntraVlc:=0;
  V2QType:=0; V2Conceal:=0; V2TopFirst:=0;
 V2ExtN:=1; V2ExtD:=1; V2FrIdx:=1; V2Aspect:=1; V2MbH:=0; V2MbW:=0;
 V2AllocW:=-1; V2AllocH:=-1; V2AllocC:=-1; V2AllocP:=-1; V2AllocCodec:=-1;
 V2SetScan; V2MvType:=0; V2MvDir:=0; V2MbSkipped:=0;
 FillChar(V2Mv,SizeOf(V2Mv),0); FillChar(V2LastMv,SizeOf(V2LastMv),0);
End;
{ ---- DCT-IV / IMDCT rapides (FFT complexe de N/2 points) ----
  McDct4  : U[n] = somme_k X[k] cos(pi/N (n+1/2)(k+1/2)), n=0..N-1 (N = 64, 128, 256, 512, 1024)
  McImdct : Y[n] = (1/N) somme_k X[k] cos(pi/N (n+1/2+N/2)(k+1/2)), n=0..2N-1 (AAC)  }
Type
 TMcDbl = Array[0..4095] Of Double;
 PMcDbl = ^TMcDbl;
 TMcTw = Record
  N: LongInt;
  Pre,Post,Fw: Array[0..511] Of Record R,I: Double; End;   { Pre/Post : N/2 ; Fw : N/4 }
  Rev: Array[0..511] Of SmallInt;
 End;
Var
 McTw: Array[0..3] Of TMcTw;
 McTwN: Array[0..3] Of LongInt;
 McTwI: Boolean;
 McTwNext: LongInt;

Procedure McDct4(X: PMcDbl; N: LongInt; U: PMcDbl);
Var
 T: ^TMcTw; Slot,M,I,J,K,Len,Half,Step,Bits: LongInt; A,Wr,Wi,Br,Bi,Cr,Ci: Double;
 Tr,Ti: Array[0..511] Of Double;
Begin
 If Not McTwI Then Begin FillChar(McTwN,SizeOf(McTwN),0); McTwNext:=0; McTwI:=True; End;
 Slot:=-1;
 For I:=0 To 3 Do If McTwN[I]=N Then Slot:=I;
 If Slot<0 Then Begin
  Slot:=McTwNext; McTwNext:=(McTwNext+1) And 3;
  McTwN[Slot]:=N; T:=@McTw[Slot]; M:=N Div 2;
  T^.N:=N;
  For I:=0 To M-1 Do Begin
   A:=-Pi*(I+0.25)/N; T^.Pre[I].R:=Cos(A); T^.Pre[I].I:=Sin(A);
   A:=-Pi*I/N; T^.Post[I].R:=Cos(A); T^.Post[I].I:=Sin(A);
  End;
  For I:=0 To M Div 2-1 Do Begin
   A:=-2*Pi*I/M; T^.Fw[I].R:=Cos(A); T^.Fw[I].I:=Sin(A);
  End;
  Bits:=0; While (1 Shl Bits)<M Do Inc(Bits);
  For I:=0 To M-1 Do Begin
   J:=0; For K:=0 To Bits-1 Do If (I And (1 Shl K))<>0 Then J:=J Or (1 Shl (Bits-1-K));
   T^.Rev[I]:=J;
  End;
 End;
 T:=@McTw[Slot]; M:=N Div 2;
 For I:=0 To M-1 Do Begin
  Cr:=X^[2*I]; Ci:=X^[N-1-2*I];
  J:=T^.Rev[I];
  Tr[J]:=Cr*T^.Pre[I].R-Ci*T^.Pre[I].I; Ti[J]:=Cr*T^.Pre[I].I+Ci*T^.Pre[I].R;
 End;
 Len:=2;
 While Len<=M Do Begin
  Half:=Len Div 2; Step:=M Div Len;
  I:=0;
  While I<M Do Begin
   For K:=0 To Half-1 Do Begin
    Wr:=T^.Fw[K*Step].R; Wi:=T^.Fw[K*Step].I;
    Br:=Tr[I+K+Half]*Wr-Ti[I+K+Half]*Wi; Bi:=Tr[I+K+Half]*Wi+Ti[I+K+Half]*Wr;
    Tr[I+K+Half]:=Tr[I+K]-Br; Ti[I+K+Half]:=Ti[I+K]-Bi;
    Tr[I+K]:=Tr[I+K]+Br; Ti[I+K]:=Ti[I+K]+Bi;
   End;
   Inc(I,Len);
  End;
  Len:=Len*2;
 End;
 For K:=0 To M-1 Do Begin
  Cr:=Tr[K]*T^.Post[K].R-Ti[K]*T^.Post[K].I; Ci:=Tr[K]*T^.Post[K].I+Ti[K]*T^.Post[K].R;
  U^[2*K]:=Cr; U^[N-1-2*K]:=-Ci;
 End;
End;


{ ==================================================================== }
{ Son : file AC-3 (travail -> fil du son), sortie MDM                   }
{ ==================================================================== }

Const
  AesSz = 262144;
  AudRingSz = 192000;              { 1 s a 48 kHz, stereo 16 bits }
  A3FW : Array[0..113] Of Integer = (
    64,69,96,64,70,96,80,87,120,80,88,120,96,104,144,96,
    105,144,112,121,168,112,122,168,128,139,192,128,140,192,160,174,
    240,160,175,240,192,208,288,192,209,288,224,243,336,224,244,336,
    256,278,384,256,279,384,320,348,480,320,349,480,384,417,576,384,
    418,576,448,487,672,448,488,672,512,557,768,512,558,768,640,696,
    960,640,697,960,768,835,1152,768,836,1152,896,975,1344,896,976,1344,
    1024,1114,1536,1024,1115,1536,1152,1253,1728,1152,1254,1728,1280,1393,1920,
    1280,1394,1920);

Var
  Aes : PBytes;
  AesW, AesR, AesDrops : LongInt;
  A3Quit, A3Reset, A3Bad, A3Frames, A3Mode, A3Lfe, A3Rate, A3Kbps, A3Ready, AudDone : LongInt;
  AudRing : PBytes;
  AudFed, AudPlayed, AudRate, AudDrops, AudSil : LongInt;
  AudOn, AudNoCard : Boolean;
  ToneOn, ToneHz, ToneNoise, TonePh : LongInt;

{ octets AC-3 du fil de travail }
Procedure AesPut(P : PBytes; N : LongInt);
Var O, N1 : LongInt;
Begin
  If (Aes = Nil) Or (N <= 0) Then Exit;
  If AesW - AesR + N > AesSz Then
  Begin
    Inc(AesDrops);
    Exit;
  End;
  O := AesW Mod AesSz;
  N1 := N;
  If N1 > AesSz - O Then N1 := AesSz - O;
  Move(P^[0], Aes^[O], N1);
  If N > N1 Then Move(P^[N1], Aes^[0], N - N1);
  AesW := AesW + N;
End;

Function AesAt(K : LongInt) : LongInt;
Begin
  AesAt := Aes^[(AesR + K) Mod AesSz];
End;

{ une trame AC-3 complete (rend sa taille, 0 si pas encore la) }
Function A3Fetch(PDst : LongInt) : LongInt;
Var Av, B4, Sz, Scan, O, N1 : LongInt;
Begin
  A3Fetch := 0;
  If Aes = Nil Then Exit;
  Scan := 0;
  While Scan < 65536 Do
  Begin
    Av := AesW - AesR;
    If Av < 8 Then Exit;
    If (AesAt(0) = $0B) And (AesAt(1) = $77) Then
    Begin
      B4 := AesAt(4);
      If ((B4 Shr 6) < 3) And ((B4 And 63) <= 37) Then
      Begin
        Sz := A3FW[(B4 And 63) * 3 + (B4 Shr 6)] * 2;
        If (Sz < 128) Or (Sz > 4096) Then
        Begin
          Inc(AesR);
          Inc(Scan);
          Continue;
        End;
        If Av < Sz Then Exit;
        O := AesR Mod AesSz;
        N1 := Sz;
        If N1 > AesSz - O Then N1 := AesSz - O;
        Move(Aes^[O], PBytes(PDst)^[0], N1);
        If Sz > N1 Then Move(Aes^[0], PBytes(PDst)^[N1], Sz - N1);
        AesR := AesR + Sz;
        A3Fetch := Sz;
        Exit;
      End;
    End;
    Inc(AesR);
    Inc(Scan);
  End;
End;

Procedure AudFeedUpdate;
Var R : LongInt;
Begin
  If AudOn Then
  Begin
    R := MdmFeed(AudFed, 0);
    If R >= 0 Then AudPlayed := R;
  End;
End;

Procedure AudStop;
Begin
  If AudOn Then Dummy := MdmStop;
  AudOn := False;
  AudFed := 0; AudPlayed := 0;
End;

Procedure AudStart;
Begin
  If AudNoCard Or AudOn Then Exit;
  If MdmStream(LongInt(AudRing), AudRingSz, AudRate, 16, 2) <> 0 Then
  Begin
    AudNoCard := True;
    Exit;
  End;
  If Muted Then Dummy := MdmVolume(0) Else Dummy := MdmVolume(Volume);
  AudOn := True;
  AudFeedUpdate;
End;

{ echantillons stereo 16 bits du decodeur AC-3 (ou de la mire) }
Procedure AudPut(P, N, Rate : LongInt);
Var O, N1, T0 : LongInt;
Begin
  If (AudRing = Nil) Or (N <= 0) Then Exit;
  If Rate <> AudRate Then
  Begin
    AudStop;
    AudRate := Rate;
  End;
  If AudNoCard Then Exit;
  If AudRate <= 0 Then Exit;
  { direct : pas plus de 0,7 s d'avance }
  If AudOn And (AudFed - AudPlayed > AudRate * 4 * 7 Div 10) Then
  Begin
    Inc(AudDrops);
    AudFeedUpdate;
    Exit;
  End;
  T0 := MsNow;
  While AudFed - AudPlayed + N > AudRingSz Do
  Begin
    If Not AudOn Then AudStart;
    If AudNoCard Or (A3Quit <> 0) Or (MsNow - T0 > 2000) Then Exit;
    Dummy := DosSleep(5);
    AudFeedUpdate;
  End;
  O := AudFed Mod AudRingSz;
  N1 := N;
  If N1 > AudRingSz - O Then N1 := AudRingSz - O;
  Move(PBytes(P)^[0], AudRing^[O], N1);
  If N > N1 Then Move(PBytes(P)^[N1], AudRing^[0], N - N1);
  AudFed := AudFed + N;
  If Not AudOn Then
  Begin
    If AudFed >= AudRate Then AudStart;     { 0,25 s d'avance }
  End
  Else AudFeedUpdate;
End;

{ ---- debut du canal 0.1 : son ---- }
{ ==================================================================== }
{ Canal 0.1 : son d'un feu de bois, calcule en direct (fil du son)       }
{ Souffle grave (bruit filtre), craquements et petits claquements       }
{ (salves), eclats plus forts et rares (resonance amortie), sifflements }
{ de seve tres rares. Generateur pseudo-aleatoire : jamais de boucle.   }
{ ==================================================================== }

Const
  SfNV = 16;                       { voix de craquement }

Var
  SfSeed, SfRate : LongInt;
  SfLp1L, SfLp2L, SfLp1R, SfLp2R, SfLp3, SfLp4, SfCrL, SfCrR : LongInt;   { 16.8 }
  SfEnv, SfEnvT, SfEnvTm, SfFl, SfFlT, SfFlTm : LongInt;
  SfLam, SfLamT, SfLamTm : LongInt;     { craquements par seconde x 256 }
  SfKind, SfAmp, SfEnvV, SfDec, SfY1, SfY2, SfC, SfR2, SfGL, SfGR, SfPrev, SfLeft, SfNz : Array[0..SfNV - 1] Of LongInt;
  SfClLeft, SfClNext : LongInt;
  SfHsOn, SfHsPos, SfHsLen, SfHsAmp, SfHsLp, SfHsLp2, SfHsPh, SfHsF, SfHsW, SfHsWa : LongInt;
  SfReady : Boolean;
  SfSamples, SfPeak : LongInt;    { echantillons produits, crete (essai /TEST) }

Function SfRnd : LongInt;
Begin
  SfSeed := SfSeed * 1664525 + 1013904223;
  SfRnd := (SfSeed Shr 8) And $FFFFFF;     { 24 bits }
End;

{ bruit blanc -32768..32767 }
Function SfWhite : LongInt;
Begin
  SfSeed := SfSeed * 1664525 + 1013904223;
  SfWhite := ((SfSeed Shr 16) And $FFFF) - 32768;
End;

{ sinus approche, phase 0..65535, rend -32768..32767 }
Function SfSin(Ph : LongInt) : LongInt;
Var V, S : LongInt;
Begin
  Ph := Ph And $FFFF;
  If Ph < 32768 Then S := 1 Else S := -1;
  V := (Ph And $7FFF) * 2;                 { 0..65535 sur une demi-periode }
  V := V * (65536 - V) Div 16384;          { parabole 0..65536 }
  If V > 65535 Then V := 65535;
  SfSin := S * (V Shr 1);
End;

Procedure SfStart(Rate : LongInt);
Var K : LongInt;
Begin
  SfSeed := SfSeed Xor MsNow Xor $5A17;
  SfRate := Rate;
  SfLp1L := 0; SfLp2L := 0; SfLp1R := 0; SfLp2R := 0; SfLp3 := 0; SfLp4 := 0; SfCrL := 0; SfCrR := 0;
  SfEnv := 200; SfEnvT := 220; SfEnvTm := 0;
  SfFl := 128; SfFlT := 128; SfFlTm := 0;
  SfLam := 4 * 256; SfLamT := 4 * 256; SfLamTm := 0;
  For K := 0 To SfNV - 1 Do SfLeft[K] := 0;
  SfClLeft := 0; SfClNext := 0;
  SfHsOn := 0;
  SfReady := True;
End;

{ nouvelle voix : Kind 0 claquement sec, 1 eclat resonant }
Procedure SfVoice(Kind, Amp : LongInt);
Var K, V, F, Tau, P : LongInt;
Begin
  V := -1;
  For K := 0 To SfNV - 1 Do
    If (V < 0) And (SfLeft[K] <= 0) Then V := K;
  If V < 0 Then Exit;
  SfKind[V] := Kind; SfAmp[V] := Amp;
  SfEnvV[V] := 65536;
  If Kind = 0 Then
  Begin
    Tau := 20 + SfRnd Mod 160;                        { 0,4 a 3,7 ms a 48 kHz }
    If SfRnd Mod 5 = 0 Then Tau := Tau * 3;
  End
  Else Tau := 150 + SfRnd Mod 700;                    { 3 a 18 ms }
  Tau := Tau * SfRate Div 48000;
  If Tau < 4 Then Tau := 4;
  { decroissance exp(-1/Tau) en 16.16 : 1 - 1/Tau + 1/(2 Tau2) }
  SfDec[V] := 65536 - 65536 Div Tau + 32768 Div (Tau * Tau) ;
  SfLeft[V] := Tau * 7;
  SfY1[V] := 0; SfY2[V] := 0; SfPrev[V] := 0;
  SfNz[V] := 0;
  If Kind = 1 Then
  Begin
    F := 350 + SfRnd Mod 1700;                          { Hz }
    { c = 2 r cos(w) en 2.14, r2 = r^2 en 2.14 ; w = 2 pi F / Rate }
    P := F * 65536 Div SfRate;                          { phase par echantillon }
    SfC[V] := SfSin(P + 16384);                         { 2 cos(w) en 2.14 }
    SfR2[V] := 16384 - 16384 * 2 Div (Tau + 1);
    SfC[V] := SfC[V] * (16384 - 16384 Div (Tau + 1)) Div 16384;
    SfY1[V] := Amp; SfY2[V] := Amp * (SfC[V] Div 2) Div 16384;   { depart au sommet : amplitude Amp }
  End;
  { position stereo : proche du centre }
  P := 96 + SfRnd Mod 64;
  SfGL[V] := 256 - P + 64; SfGR[V] := P + 64;
End;

{ N echantillons stereo 16 bits dans P }
Procedure SfFill(P : PBytes; N : LongInt; Mute : Boolean);
Var I, K, L, R, W, A, X, Fl, Hs, Th, O, Rate, Cl, Cr : LongInt;
Begin
  If Not SfReady Then SfStart(48000);
  Rate := SfRate;
  { etat lent, une fois par bloc }
  SfEnvTm := SfEnvTm - N;
  If SfEnvTm <= 0 Then
  Begin
    SfEnvTm := Rate * (2 + SfRnd Mod 6);
    SfEnvT := 150 + SfRnd Mod 106;
  End;
  SfEnv := SfEnv + (SfEnvT - SfEnv) * N Div (Rate * 2);
  SfFlTm := SfFlTm - N;
  If SfFlTm <= 0 Then
  Begin
    SfFlTm := Rate Div 6 + SfRnd Mod (Rate Div 3);
    SfFlT := 60 + SfRnd Mod 196;
  End;
  SfFl := SfFl + (SfFlT - SfFl) * N Div (Rate Div 4);
  SfLamTm := SfLamTm - N;
  If SfLamTm <= 0 Then
  Begin
    SfLamTm := Rate * (3 + SfRnd Mod 9);
    SfLamT := 768 + SfRnd Mod 2600;                     { 3 a 13 par seconde }
  End;
  SfLam := SfLam + (SfLamT - SfLam) * N Div (Rate * 3);
  Th := SfLam * 65536 Div Rate;                         { seuil sur 24 bits }
  SfSamples := SfSamples + N;
  O := 0;
  For I := 0 To N - 1 Do
  Begin
    { souffle grave : bruit brun (deux passe-bas), un peu different a gauche et a droite }
    W := SfWhite;
    SfLp1L := SfLp1L + (W * 256 - SfLp1L) Div 48;
    SfLp2L := SfLp2L + (SfLp1L - SfLp2L) Div 24;
    W := SfWhite;
    SfLp1R := SfLp1R + (W * 256 - SfLp1R) Div 48;
    SfLp2R := SfLp2R + (SfLp1R - SfLp2R) Div 24;
    { bruissement (bande 300 - 1200 Hz) module par le vacillement }
    W := SfWhite;
    SfLp3 := SfLp3 + (W * 256 - SfLp3) Div 8;
    SfLp4 := SfLp4 + (SfLp3 - SfLp4) Div 40;
    Fl := ((SfLp3 - SfLp4) Div 256) * SfFl Div 2600;
    L := (SfLp2L Div 256) * SfEnv Div 800 + Fl;
    R := (SfLp2R Div 256) * SfEnv Div 800 + Fl;
    { craquements }
    If SfRnd < Th Then
    Begin
      A := SfRnd And 1023;
      A := 200 + (A * A Div 1024) * (A * A Div 1024) Div 1024 * 9;    { beaucoup de petits, peu de forts }
      SfVoice(0, A);
      If (SfRnd And 3) = 0 Then
      Begin
        SfClLeft := 3 + SfRnd Mod 10;
        SfClNext := Rate Div 200 + SfRnd Mod (Rate Div 18);
      End;
    End;
    If SfClLeft > 0 Then
    Begin
      Dec(SfClNext);
      If SfClNext <= 0 Then
      Begin
        Dec(SfClLeft);
        SfClNext := Rate Div 300 + SfRnd Mod (Rate Div 14);
        SfVoice(0, 150 + SfRnd Mod 1800);
      End;
    End;
    { eclat plus fort, rare (en moyenne toutes les 6 s) }
    If SfRnd < 16777216 Div (Rate * 6) Then
    Begin
      A := 1500 + SfRnd Mod 4500;
      SfVoice(1, A);
      SfVoice(0, A * 3 Div 4);
    End;
    Cl := 0; Cr := 0;
    For K := 0 To SfNV - 1 Do
      If SfLeft[K] > 0 Then
      Begin
        Dec(SfLeft[K]);
        If SfKind[K] = 0 Then
        Begin
          W := SfWhite * SfAmp[K] Div 32768 * SfEnvV[K] Div 65536;
          X := W - SfPrev[K];                             { derivee : son clair et sec }
          SfPrev[K] := W;
        End
        Else
        Begin
          X := (SfC[K] * SfY1[K] - SfR2[K] * SfY2[K]) Div 16384;
          SfY2[K] := SfY1[K]; SfY1[K] := X;
        End;
        SfEnvV[K] := SfEnvV[K] * (SfDec[K] Shr 4) Div 4096;
        Cl := Cl + X * SfGL[K] Div 256;
        Cr := Cr + X * SfGR[K] Div 256;
      End;
    { passe-bas doux (vers 6 kHz) : craquements moins durs }
    SfCrL := SfCrL + (Cl - SfCrL) * 9 Div 16;
    SfCrR := SfCrR + (Cr - SfCrR) * 9 Div 16;
    L := L + SfCrL * 3 Div 2; R := R + SfCrR * 3 Div 2;
    { sifflement de seve, tres rare (en moyenne toutes les 75 s) }
    If (SfHsOn = 0) And (SfRnd < 16777216 Div (Rate * 75)) Then
    Begin
      SfHsOn := 1; SfHsPos := 0;
      SfHsLen := Rate * (15 + SfRnd Mod 35) Div 10;
      SfHsAmp := 140 + SfRnd Mod 220;
      SfHsF := (2200 + SfRnd Mod 1400) * 65536 Div Rate;
      SfHsW := 0; SfHsWa := 0;
    End;
    If SfHsOn <> 0 Then
    Begin
      Inc(SfHsPos);
      A := SfHsPos * 256 Div (Rate Div 2 + 1);           { attaque 0,5 s }
      If A > 256 Then A := 256;
      X := (SfHsLen - SfHsPos) * 256 Div (Rate + 1);     { extinction 1 s }
      If X < A Then A := X;
      If A < 0 Then A := 0;
      W := SfWhite;
      SfHsLp := SfHsLp + (W - SfHsLp) Div 4;
      SfHsLp2 := SfHsLp2 + ((W - SfHsLp) - SfHsLp2) Div 2;
      SfHsPh := (SfHsPh + SfHsF + (SfSin(SfHsW) Div 2048) * SfHsF Div 1024) And $FFFF;
      SfHsW := (SfHsW + 2) And $FFFF;
      Hs := (SfHsLp2 * SfHsAmp Div 22000 + SfSin(SfHsPh) * SfHsAmp Div 60000) * A Div 256;
      L := L + Hs; R := R + Hs * 3 Div 4;
      If SfHsPos >= SfHsLen Then SfHsOn := 0;
    End;
    If Mute Then
    Begin
      L := 0; R := 0;
    End;
    If L > 32767 Then L := 32767 Else If L < -32768 Then L := -32768;
    If R > 32767 Then R := 32767 Else If R < -32768 Then R := -32768;
    If Abs(L) > SfPeak Then SfPeak := Abs(L);
    P^[O] := L And 255; P^[O + 1] := (L Shr 8) And 255;
    P^[O + 2] := R And 255; P^[O + 3] := (R Shr 8) And 255;
    O := O + 4;
  End;
End;
{ ---- fin du canal 0.1 : son ---- }
{ ---- debut du canal 0.2 : son ---- }
{ Musique d'ambiance du canal 0.2, composee ici et calculee a la volee
  (aucun fichier) : 84 temps par minute, quatre accords de deux mesures
  (Fa majeur 7, Re mineur 9, Si bemol majeur 7, Do 9 suspendu), une
  nappe douce (sinus legerement desaccordes, attaque et extinction
  lentes), une basse sur les temps 1 et 3 et un arpege de piano
  electrique en croches (sinus + octave, decroissance) avec un echo a la
  croche pointee. Sinus par table de 1024 points ; tout en entiers. La
  touche M (sourdine) et le volume du televiseur s'appliquent. }

Const
  MuHz : Array[28..89] Of LongInt = (
    659, 698, 740, 784, 831, 880, 932, 988, 1047, 1109, 1175, 1245,
    1319, 1397, 1480, 1568, 1661, 1760, 1865, 1976, 2093, 2217, 2349, 2489,
    2637, 2794, 2960, 3136, 3322, 3520, 3729, 3951, 4186, 4435, 4699, 4978,
    5274, 5588, 5920, 6272, 6645, 7040, 7459, 7902, 8372, 8870, 9397, 9956,
    10548, 11175, 11840, 12544, 13290, 14080, 14917, 15804, 16744, 17740, 18795, 19912,
    21096, 22351);
  MuBass : Array[0..3] Of LongInt = (41, 38, 34, 36);
  MuPad : Array[0..15] Of LongInt = (53, 57, 60, 64,  50, 53, 57, 60,  46, 50, 53, 57,  48, 55, 58, 62);
  MuArp : Array[0..15] Of LongInt = (69, 72, 76, 77,  65, 69, 72, 76,  65, 69, 74, 77,  67, 70, 74, 77);
  MuPat : Array[0..31] Of LongInt = (0, 1, 2, 3, 2, 1, -1, 2,   0, 2, 1, 3, -1, 2, 1, -1,
                                     1, 2, 3, 2, 3, -1, 2, 1,   0, -1, 2, 3, 1, 2, -1, -1);
  MuDlyN = 32768;

Var
  MuSinT : Array[0..1023] Of LongInt;
  MuDly : Array[0..MuDlyN - 1] Of SmallInt;
  MuReady : Boolean;
  MuRate, MuPos, MuBt, MuDlyP, MuDlyL : LongInt;
  MuPadPh, MuPadInc : Array[0..5] Of LongInt;
  MuArpPh, MuArpInc, MuArpEnv, MuArpDec : Array[0..3] Of LongInt;
  MuArpNext, MuBassPh, MuBassInc, MuBassEnv, MuBassDec, MuChord, MuBassAt : LongInt;

Function MuInc(Note, Cents : LongInt) : LongInt;
Var F : LongInt;
Begin
  F := MuHz[Note];
  F := F + F * Cents Div 1730;                    { ~ cents / 1730 (1 cent = 1/1731) }
  MuInc := (F * 65536 Div MuRate) * 16;            { phase sur 24 bits }
End;

Function MuS(Ph : LongInt) : LongInt;
Begin
  MuS := MuSinT[(Ph Shr 14) And 1023];
End;

Procedure MuStart(Rate : LongInt);
Var K : LongInt;
Begin
  For K := 0 To 1023 Do MuSinT[K] := SfSin(K * 64);
  MuRate := Rate;
  MuBt := Rate * 60 Div 84;
  MuDlyL := MuBt * 3 Div 4;
  If MuDlyL >= MuDlyN Then MuDlyL := MuDlyN - 1;
  For K := 0 To MuDlyN - 1 Do MuDly[K] := 0;
  MuDlyP := 0;
  MuPos := 0; MuChord := -1; MuArpNext := 0;
  For K := 0 To 3 Do
  Begin
    MuArpEnv[K] := 0; MuArpPh[K] := 0; MuArpInc[K] := 0; MuArpDec[K] := 1000;
  End;
  MuBassEnv := 0;
  MuReady := True;
End;

{ N echantillons stereo 16 bits dans P }
Procedure MuFill(P : PBytes; N : LongInt; Mute : Boolean);
Var I, K, O, L, R, C, Lc, Tc, A, Pad, Arp, Bs, Bar, E, V, Dl : LongInt;
Begin
  If Not MuReady Then MuStart(48000);
  Lc := MuBt * 8;                                   { un accord : deux mesures }
  O := 0;
  For I := 0 To N - 1 Do
  Begin
    C := (MuPos Div Lc) Mod 4;
    Tc := MuPos Mod Lc;
    If C <> MuChord Then
    Begin
      MuChord := C;
      For K := 0 To 3 Do MuPadInc[K] := MuInc(MuPad[C * 4 + K], 0);
      MuPadInc[4] := MuInc(MuPad[C * 4 + 2], 7);
      MuPadInc[5] := MuInc(MuPad[C * 4 + 3], -6);
    End;
    { basse : temps 1 et 3 }
    If Tc Mod (MuBt * 2) = 0 Then
    Begin
      MuBassInc := MuInc(MuBass[C], 0);
      MuBassEnv := 4194304; MuBassAt := 0;
      MuBassDec := MuRate Div 2;
    End;
    { arpege : une croche }
    If Tc Mod (MuBt Div 2) = 0 Then
    Begin
      Bar := (MuPos Div (MuBt * 4)) Mod 4;
      V := MuPat[Bar * 8 + (Tc Div (MuBt Div 2)) Mod 8];
      If V >= 0 Then
      Begin
        K := MuArpNext;
        MuArpNext := (MuArpNext + 1) And 3;
        MuArpInc[K] := MuInc(MuArp[C * 4 + V], 0);
        MuArpPh[K] := 0;
        MuArpEnv[K] := 4194304;
        MuArpDec[K] := MuRate * 2 Div 5;
      End;
    End;
    { nappe : attaque et extinction de 0,6 s }
    A := Tc * 256 Div (MuRate * 3 Div 5);
    E := (Lc - Tc) * 256 Div (MuRate * 3 Div 5);
    If E < A Then A := E;
    If A > 256 Then A := 256;
    Pad := 0;
    For K := 0 To 5 Do
    Begin
      MuPadPh[K] := MuPadPh[K] + MuPadInc[K];
      Pad := Pad + MuS(MuPadPh[K]);
    End;
    Pad := (Pad Div 56) * A Div 256;
    { arpege }
    Arp := 0;
    For K := 0 To 3 Do
      If MuArpEnv[K] > 0 Then
      Begin
        MuArpPh[K] := MuArpPh[K] + MuArpInc[K];
        E := MuArpEnv[K];
        Arp := Arp + (MuS(MuArpPh[K]) + MuS(MuArpPh[K] * 2) Div 4) Div 16 * (E Shr 14) Div 256;
        MuArpEnv[K] := E - E Div MuArpDec[K] - 1;
      End;
    { basse }
    Bs := 0;
    If MuBassEnv > 0 Then
    Begin
      MuBassPh := MuBassPh + MuBassInc;
      Bs := (MuS(MuBassPh) + MuS(MuBassPh * 2) Div 5) Div 12 * (MuBassEnv Shr 14) Div 256;
      If MuBassAt < 256 Then
      Begin
        Bs := Bs * MuBassAt Div 256;
        Inc(MuBassAt);
      End;
      MuBassEnv := MuBassEnv - MuBassEnv Div MuBassDec - 1;
    End;
    { echo de l'arpege }
    Dl := MuDly[(MuDlyP + MuDlyN - MuDlyL) Mod MuDlyN];
    MuDly[MuDlyP] := (Arp + Dl * 2 Div 5);
    MuDlyP := (MuDlyP + 1) Mod MuDlyN;
    L := Pad + Bs + Arp + Dl Div 2;
    R := Pad + Bs + Arp * 3 Div 4 + Dl;
    If Mute Then
    Begin
      L := 0; R := 0;
    End;
    If L > 32767 Then L := 32767 Else If L < -32768 Then L := -32768;
    If R > 32767 Then R := 32767 Else If R < -32768 Then R := -32768;
    P^[O] := L And 255; P^[O + 1] := (L Shr 8) And 255;
    P^[O + 2] := R And 255; P^[O + 3] := (R Shr 8) And 255;
    O := O + 4;
    Inc(MuPos);
    If MuPos >= Lc * 4 Then MuPos := 0;
  End;
End;
{ ---- fin du canal 0.2 : son ---- }

{ pas de trame : son de la mire, ou silence pour ne pas manquer }
Procedure A3Idle;
Var Buf : Array[0..4095] Of Byte; K, V, S, Bf : LongInt;
Begin
  If AudNoCard Then
  Begin
    Dummy := DosSleep(20);
    Exit;
  End;
  If AudRate <= 0 Then AudRate := 48000;
  AudFeedUpdate;
  Bf := AudFed - AudPlayed;
  If (ToneOn = 2) And (Bf < AudRate * 4 Div 4) Then
  Begin
    { canal 0.1 : le feu de bois, rien d'autre }
    If (Not SfReady) Or (SfRate <> AudRate) Then SfStart(AudRate);
    SfFill(@Buf, 1024, Muted);
    AudPut(LongInt(@Buf), 4096, AudRate);
    Exit;
  End;
  If (ToneOn = 3) And (Bf < AudRate * 4 Div 4) Then
  Begin
    { canal 0.2 : musique d'ambiance douce }
    If (Not MuReady) Or (MuRate <> AudRate) Then MuStart(AudRate);
    MuFill(@Buf, 1024, Muted);
    AudPut(LongInt(@Buf), 4096, AudRate);
    Exit;
  End;
  If (ToneOn = 1) And (Bf < AudRate * 4 Div 4) Then
  Begin
    For K := 0 To 1023 Do
    Begin
      TonePh := (TonePh + ToneHz * 65536 Div AudRate) And $FFFF;
      If TonePh < 32768 Then S := 1 Else S := -1;
      { sinus approche (parabole) }
      V := TonePh - 32768;
      V := 32768 - Abs(V) * 2;
      V := V * (65536 - Abs(V)) Div 65536;
      V := V Div 6;
      If ToneNoise > 0 Then V := (V * (100 - ToneNoise) + (Rnd8 - 128) * 40 * ToneNoise) Div 100;
      If Muted Then V := 0;
      Buf[K * 4] := V And 255; Buf[K * 4 + 1] := (V Shr 8) And 255;
      Buf[K * 4 + 2] := V And 255; Buf[K * 4 + 3] := (V Shr 8) And 255;
    End;
    AudPut(LongInt(@Buf), 4096, AudRate);
    Exit;
  End;
  If AudOn And (Bf < AudRate * 4 Div 20) Then
  Begin
    FillChar(Buf, 3840, 0);
    Inc(AudSil);
    AudPut(LongInt(@Buf), 3840, AudRate);
    Exit;
  End;
  Dummy := DosSleep(8);
End;
{ ==================================================================== }
{ Decodeur AC-3 (ATSC A/52) : recopie du decodeur de APPS/VIDPLAY.PAS     }
{ (ProcessAC3E, d'apres FFmpeg ac3dec.c, LGPL-2.1-or-later) ; la boucle  }
{ sur un fichier est remplacee par une boucle sur les trames du fil du    }
{ son (A3Fetch) et la sortie WAV par un mixage stereo 16 bits (AudPut).   }
{ Le moteur reste une seule procedure : ses noms restent locaux.          }
{ ==================================================================== }
Procedure Ac3Engine;
Const
 APi=3.14159265358979323846;
 BandStart:Array[0..50] Of Integer=(
 0,1,2,3,4,5,6,7,8,9,10,11,12,13,14,15,
 16,17,18,19,20,21,22,23,24,25,26,27,28,31,34,37,
 40,43,46,49,55,61,67,73,79,85,97,109,121,133,157,181,
 205,229,253);
 BinBand:Array[0..252] Of Byte=(
 0,1,2,3,4,5,6,7,8,9,10,11,12,13,14,15,
 16,17,18,19,20,21,22,23,24,25,26,27,28,28,28,29,
 29,29,30,30,30,31,31,31,32,32,32,33,33,33,34,34,
 34,35,35,35,35,35,35,36,36,36,36,36,36,37,37,37,
 37,37,37,38,38,38,38,38,38,39,39,39,39,39,39,40,
 40,40,40,40,40,41,41,41,41,41,41,41,41,41,41,41,
 41,42,42,42,42,42,42,42,42,42,42,42,42,43,43,43,
 43,43,43,43,43,43,43,43,43,44,44,44,44,44,44,44,
 44,44,44,44,44,45,45,45,45,45,45,45,45,45,45,45,
 45,45,45,45,45,45,45,45,45,45,45,45,45,46,46,46,
 46,46,46,46,46,46,46,46,46,46,46,46,46,46,46,46,
 46,46,46,46,46,47,47,47,47,47,47,47,47,47,47,47,
 47,47,47,47,47,47,47,47,47,47,47,47,47,48,48,48,
 48,48,48,48,48,48,48,48,48,48,48,48,48,48,48,48,
 48,48,48,48,48,49,49,49,49,49,49,49,49,49,49,49,
 49,49,49,49,49,49,49,49,49,49,49,49,49);
 LogAdd:Array[0..259] Of Byte=(
 64,63,62,61,60,59,58,57,56,55,54,53,52,52,51,50,
 49,48,47,47,46,45,44,44,43,42,41,41,40,39,38,38,
 37,36,36,35,35,34,33,33,32,32,31,30,30,29,29,28,
 28,27,27,26,26,25,25,24,24,23,23,22,22,21,21,21,
 20,20,19,19,19,18,18,18,17,17,17,16,16,16,15,15,
 15,14,14,14,13,13,13,13,12,12,12,12,11,11,11,11,
 10,10,10,10,10,9,9,9,9,9,8,8,8,8,8,8,
 7,7,7,7,7,7,6,6,6,6,6,6,6,6,5,5,
 5,5,5,5,5,5,4,4,4,4,4,4,4,4,4,4,
 4,3,3,3,3,3,3,3,3,3,3,3,3,3,3,2,
 2,2,2,2,2,2,2,2,2,2,2,2,2,2,2,2,
 2,2,1,1,1,1,1,1,1,1,1,1,1,1,1,1,
 1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,
 1,1,0,0,0,0,0,0,0,0,0,0,0,0,0,0,
 0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,
 0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,
 0,0,0,0);
 Threshold:Array[0..149] Of Integer=(
 1232,1264,1408,1232,1264,1408,1088,1120,1200,1024,1040,1104,992,992,1056,960,
 976,1008,944,960,992,944,944,976,928,944,960,928,928,944,928,928,
 944,928,928,944,928,928,928,912,928,928,912,912,928,912,912,928,
 896,912,928,896,896,928,880,896,928,880,896,928,864,880,912,864,
 880,912,848,864,912,848,864,912,832,848,896,832,848,896,816,832,
 896,800,832,880,784,800,864,768,784,848,752,768,832,752,752,816,
 752,752,800,752,752,784,768,752,768,784,768,752,832,800,752,912,
 848,752,992,912,768,1056,992,784,1120,1056,816,1168,1104,848,1184,1184,
 960,1120,1168,1040,1088,1120,1136,1088,1088,1184,1312,1152,1120,2048,1584,1088,
 2112,2112,1104,2112,2112,1248);
 FrameWords:Array[0..113] Of Integer=(
 64,69,96,64,70,96,80,87,120,80,88,120,96,104,144,96,
 105,144,112,121,168,112,122,168,128,139,192,128,140,192,160,174,
 240,160,175,240,192,208,288,192,209,288,224,243,336,224,244,336,
 256,278,384,256,279,384,320,348,480,320,349,480,384,417,576,384,
 418,576,448,487,672,448,488,672,512,557,768,512,558,768,640,696,
 960,640,697,960,768,835,1152,768,836,1152,896,975,1344,896,976,1344,
 1024,1114,1536,1024,1115,1536,1152,1253,1728,1152,1254,1728,1280,1393,1920,
  1280,
 1394,1920);
 Rates:Array[0..3] Of LongInt=(
 48000,44100,32000,0);
 BitRates:Array[0..18] Of Integer=(
 32,40,48,56,64,80,96,112,128,160,192,224,256,320,384,448,
 512,576,640);
 BAPTable:Array[0..63] Of Byte=(
 0,1,1,1,1,1,2,2,3,3,3,4,4,5,5,6,
 6,6,6,7,7,7,7,8,8,8,8,9,9,9,9,10,
 10,10,10,11,11,11,11,12,12,12,12,13,13,13,13,14,
 14,14,14,14,14,14,14,15,15,15,15,15,15,15,15,15);
 SlowDecayTable:Array[0..3] Of Integer=(
 15,17,19,21);
 FastDecayTable:Array[0..3] Of Integer=(
 63,83,103,123);
 SlowGainTable:Array[0..3] Of Integer=(
 1344,1240,1144,1040);
 DBTable:Array[0..3] Of Integer=(
 0,1792,2304,2816);
 FloorTable:Array[0..7] Of Integer=(
 752,688,624,560,496,368,240,-2048);
 FastGainTable:Array[0..7] Of Integer=(
 128,256,384,512,640,768,896,1024);
 QBits:Array[0..15] Of Integer=(
 0,3,5,7,11,15,5,6,7,8,9,10,11,12,14,16);
 RematBand:Array[0..4] Of Integer=(
 13,25,37,61,253);
 ChannelCount:Array[0..7] Of Integer=(
 2,1,2,3,3,4,4,5);
 NoiseInitLo:Array[0..63] Of Word=(
 0,0,0,0,0,0,0,0,27486,59235,43004,45767,59034,1455,20682,32688,
 59627,34723,55475,36002,46200,11700,64463,31028,58037,19762,45190,6191,38385,
  18167,14929,
 47668,
 29477,58335,58676,62172,27601,48401,52832,44829,63054,48390,30597,56404,39566,
  37368,
 57125,39662,
 50451,10717,55985,24362,8973,30679,14055,58055,15074,26346,15514,18114,34086,
  59839,32073,
 53048);
 NoiseInitHi:Array[0..63] Of Word=(
 0,0,0,0,0,0,0,0,15159,62827,52130,38737,23327,34315,11046,37545,
 29461,35682,11739,7433,27237,51634,38455,54338,45968,37544,8464,9641,9106,
  50936,23643,
 59047,
 54873,42295,52096,60140,39867,11944,35846,26713,61785,49683,10845,58913,47307,
  59044,
 34263,37245,
 45398,23513,63145,50156,21013,58038,28702,21509,56779,38328,7857,13414,35748,
  45861,10736,
 51590);
Type
 TChannel=Record
  Start,Stop,Strategy,FastGain,SNR,DeltaMode,Segments:Integer;
  Expn,BAP:Array[0..255] Of Byte;
  DOffset,DLength,DValue:Array[0..7] Of Byte;
  Spec:Array[0..255] Of Double;
  Delay:Array[0..127] Of Double;
  PCM:Array[0..255] Of Double;
  Enc:Array[0..5,0..255] Of Double;
  Previous:Array[0..255] Of Double;
  Coord:Array[0..17] Of Double;
  Coupled,ShortBlock,Dither:Boolean;
 End;
 PChannel=^TChannel;
 TWork=Record
  Data:Array[0..4095] Of Byte;
  PCMBytes:Array[0..3071] Of Byte;
  Win:Array[0..255] Of Double;
  Temp,Time:Array[0..511] Of Double;
  NoiseLo,NoiseHi:Array[0..63] Of Word;
 End;
 PWork=^TWork;
Var
 W:PWork;
 Ch:Array[0..6] Of PChannel;
 Pos,Limit,Written,FrameNumber,Rate,DataStart,DataSize,InputFrame,
  InputFrames:LongInt;
 BP,BL,OldRate:LongInt;
 FrameSize,SR,SRShift,Mode,Channels,FBW,LFE,OutChannels,BSID,BlockNo:Integer;
 OldMode,OldLFE,SlowDecay,FastDecay,SlowGain,DBPerBit,FloorVal,FastLeak,
  SlowLeak:Integer;
 CplSizes:Array[0..17] Of Integer;
 NCpl,NRemat,NoiseIndex,BitCode,EncBW,EncSNR,C,I,Code:Integer;
 Remat:Array[0..3] Of Boolean;
 Phase:Array[0..17] Of Boolean;
 Coupling,PhaseUse,Counting:Boolean;
 Gain:Array[0..1] Of Double;
 GroupValues:Array[1..4,0..2] Of Double;
 GroupLeft:Array[1..4] Of Integer;
 CenterLevel,SurroundLevel:Double;
 OutMap:Array[0..7] Of Integer;
 OutMask:LongInt;
 InMap:Array[1..6] Of Integer;
 InChans:Integer;
 InMask:LongInt;
 A3Err:Boolean;
 P2Tab:Array[0..140] Of Double;
 NOut,NExtra:Integer;
 LMap,RMap,CMap,SLMap,SRMap:Integer;

Function MinI(A,B:Integer):Integer;Begin
 If A<B Then MinI:=A Else MinI:=B;
End;

Function MaxI(A,B:Integer):Integer;Begin
 If A>B Then MaxI:=A Else MaxI:=B;
End;

Procedure Bad(Const S:String);Begin
 A3Err:=True;
End;

{ lecteur de bits : apres une erreur, rend 0 jusqu'a la fin de la trame }
Function Bits(N:Integer):LongInt;
Var
 V:LongInt;
 K:Integer;
Begin
 If A3Err Or (N<0) Or (N>24) Or (N>BL-BP) Then Begin A3Err:=True; Bits:=0; Exit; End;
 V:=0;
 For K:=1 To N Do Begin
  V:=V*2+((W^.Data[BP Div 8] Shr (7-(BP Mod 8))) And 1); Inc(BP);
 End; Bits:=V;
End;

Function Pow2(N:Integer):Double;Begin
 If (N>=-100) And (N<=40) Then Pow2:=P2Tab[N+100] Else Pow2:=Exp(N*0.69314718055994530942);
End;

Function CRC(First,Last:Integer):Word;
Var
 R:Word;
 I,J:Integer;
 High:Boolean;
Begin
 R:=0;
 For I:=First To Last-1 Do Begin
  R:=R Xor (Word(W^.Data[I]) Shl 8);
  For J:=1 To 8 Do Begin
   High:=(R And $8000)<>0; R:=(LongInt(R)*2) And 65535; If High Then R:=R Xor
    $8005;
  End;
 End; CRC:=R;
End;

Function RandomMant:Double;
Var
 A,B,V:LongInt;
Begin
 A:=LongInt(W^.NoiseLo[(NoiseIndex+40) And 63])+W^.NoiseLo[(NoiseIndex+9) And
  63];
 B:=(LongInt(W^.NoiseHi[(NoiseIndex+40) And 63])+W^.NoiseHi[(NoiseIndex+9) And
  63]+(
 A Shr 16)) And 65535;
 W^.NoiseLo[NoiseIndex]:=A And 65535; W^.NoiseHi[NoiseIndex]:=B;
 V:=B*256+((A And 65535) Shr 8); NoiseIndex:=(NoiseIndex+1) And 63;
 RandomMant:=(Trunc(V*181.0/256)-5931008)/8388608.0;
End;

Function LowComp(A,B0,B1,Value:Integer):Integer;Begin
 If B0+256=B1 Then A:=Value Else If B0>B1 Then A:=MaxI(A-64,0); LowComp:=A;
End;

Procedure Allocate(Index:Integer);
Var
 P:PChannel;
 PSD:Array[0..255] Of Integer;
 BandPSD,Excite,Mask:Array[0..49] Of Integer;
 Bin,Band,StopBand,StartBand,EndBin,V,Adr,M,LC,FL,SL,BeginBand,End1,K,S,
  Delta:Integer;
Begin
 P:=Ch[Index]; FillChar(P^.BAP,SizeOf(P^.BAP),0);
 If (P^.Start<0) Or (P^.Stop<=P^.Start) Or (P^.Stop>253) Then Bad(
 'Bande spectrale incorrecte.');
 FillChar(BandPSD,SizeOf(BandPSD),0);
 For Bin:=P^.Start To P^.Stop-1 Do PSD[Bin]:=3072-Integer(P^.Expn[Bin])*128;
 Bin:=P^.Start; Band:=BinBand[Bin]; StartBand:=Band; StopBand:=BinBand[P^.Stop-
  1]+1;
 While Bin<P^.Stop Do Begin
  V:=PSD[Bin]; Inc(Bin); EndBin:=MinI(BandStart[Band+1],P^.Stop);
  While Bin<EndBin Do Begin
   M:=MaxI(V,PSD[Bin]); Adr:=MinI(M-((V+PSD[Bin]+1) Div 2),255); V:=M+LogAdd[
    Adr];
   Inc(Bin);
  End;
  BandPSD[Band]:=V; Inc(Band);
 End;
 If StartBand=0 Then Begin
  LC:=LowComp(0,BandPSD[0],BandPSD[1],384); Excite[0]:=BandPSD[0]-P^.FastGain-
   LC;
  LC:=LowComp(LC,BandPSD[1],BandPSD[2],384); Excite[1]:=BandPSD[1]-P^.FastGain-
   LC;
  BeginBand:=7;
  For Band:=2 To 6 Do Begin
   If Not ((Index=LFE) And (Band=6)) Then LC:=LowComp(LC,BandPSD[Band],BandPSD[
    Band+1],
   384);
   FL:=BandPSD[Band]-P^.FastGain; SL:=BandPSD[Band]-SlowGain; Excite[Band]:=FL-
    LC;
   If Not ((Index=LFE) And (Band=6)) Then If BandPSD[Band]<=BandPSD[Band+1] Then
    Begin
    BeginBand:=Band+1; Break;
   End;
  End;
  End1:=MinI(StopBand,22);
  For Band:=BeginBand To End1-1 Do Begin
   If Not ((Index=LFE) And (Band=6)) Then Begin
    If Band<7 Then LC:=LowComp(LC,BandPSD[Band],BandPSD[Band+1],384) Else
    If Band<20 Then LC:=LowComp(LC,BandPSD[Band],BandPSD[Band+1],320) Else LC:=
     MaxI(
    LC-128,0);
   End;
   FL:=MaxI(FL-FastDecay,BandPSD[Band]-P^.FastGain);
   SL:=MaxI(SL-SlowDecay,BandPSD[Band]-SlowGain);
   Excite[Band]:=MaxI(FL-LC,SL);
  End; BeginBand:=22;
 End Else
 Begin
  BeginBand:=StartBand; FL:=FastLeak*256+768; SL:=SlowLeak*256+768;
 End;
 For Band:=BeginBand To StopBand-1 Do Begin
  FL:=MaxI(FL-FastDecay,BandPSD[Band]-P^.FastGain);
  SL:=MaxI(SL-SlowDecay,BandPSD[Band]-SlowGain); Excite[Band]:=MaxI(FL,SL);
 End;
 For Band:=StartBand To StopBand-1 Do Begin
  V:=DBPerBit-BandPSD[Band]; If V>0 Then Inc(Excite[Band],V Div 4);
  Mask[Band]:=MaxI(Threshold[(Band Shr SRShift)*3+SR],Excite[Band]);
 End;
 If P^.DeltaMode<2 Then Begin
  Band:=StartBand;
  For S:=0 To P^.Segments-1 Do Begin
   Inc(Band,P^.DOffset[S]);
   If (Band>=50) Or (P^.DLength[S]>50-Band) Then Bad(
    'Allocation delta hors limites.');
   V:=P^.DValue[S]; If V>=4 Then Delta:=(V-3)*128 Else Delta:=(V-4)*128;
   For K:=1 To P^.DLength[S] Do Begin
    Inc(Mask[Band],Delta); Inc(Band);
   End;
  End;
 End;
 If P^.SNR=-960 Then Exit;
 For Bin:=P^.Start To P^.Stop-1 Do Begin
  Band:=BinBand[Bin]; M:=(MaxI(Mask[Band]-P^.SNR-FloorVal,0) And $1FE0)+
   FloorVal;
  V:=PSD[Bin]-M; If V<0 Then Adr:=0 Else Adr:=MinI(V Div 32,63);
  P^.BAP[Bin]:=BAPTable[Adr];
 End;
End;

Procedure Exponents(Index:Integer);
Var
 P:PChannel;
 Size,Groups,At,V,Code,I,J,K,D:Integer;
 Diff:Array[0..2] Of Integer;
Begin
 P:=Ch[Index]; Size:=P^.Strategy; If Size=3 Then Size:=4;
 If Index=0 Then Groups:=(P^.Stop-P^.Start) Div (3*Size)
            Else Groups:=(P^.Stop+3*Size-4) Div (3*Size);
 V:=Bits(4); At:=P^.Start;
 If Index=0 Then V:=V*2 Else
 Begin
  P^.Expn[0]:=V; Inc(At);
 End;
 For I:=1 To Groups Do Begin
  Code:=Bits(7); If Code>=125 Then Bad('Exposants groupes invalides.');
  Diff[0]:=Code Div 25; Diff[1]:=(Code Div 5) Mod 5; Diff[2]:=Code Mod 5;
  For J:=0 To 2 Do Begin
   Inc(V,Diff[J]-2); If (V<0) Or (V>24) Then Bad('Exposant hors limites.');
   For K:=1 To Size Do Begin
    If At>=256 Then Bad('Trop dexposants.'); P^.Expn[At]:=V; Inc(At);
   End;
  End;
 End;
 If (Index<>0) And (Index<>LFE) Then D:=Bits(2);
End;

Procedure Mantissas(Index:Integer);
Var
 P:PChannel;
 K,B,Q,Levels,Count,I,Raw:Integer;
 V:LongInt;
 X:Double;
Begin
 P:=Ch[Index];
 For K:=P^.Start To P^.Stop-1 Do Begin
  B:=P^.BAP[K]; X:=0;
  If B=0 Then Begin
   If P^.Dither Or (Index=0) Then X:=RandomMant;
  End
  Else If (B=1) Or (B=2) Or (B=4) Then Begin
   If GroupLeft[B]=0 Then Begin
    Levels:=QBits[B]; If B=4 Then Count:=2 Else Count:=3;
    If B=1 Then V:=Bits(5) Else V:=Bits(7);
    Raw:=1;
    For I:=1 To Count Do Raw:=Raw*Levels;
    If V>=Raw Then Bad('Mantisse groupee invalide.');
    For I:=Count-1 Downto 0 Do Begin
     Q:=V Mod Levels; V:=V Div Levels; GroupValues[B,I]:=(2*Q-(Levels-1))/
      Levels;
    End;
    GroupLeft[B]:=Count;
   End;
   If B=4 Then Count:=2 Else Count:=3;
   X:=GroupValues[B,Count-GroupLeft[B]]; Dec(GroupLeft[B]);
  End Else If (B=3) Or (B=5) Then Begin
   If B=3 Then Q:=Bits(3) Else Q:=Bits(4); Levels:=QBits[B];
   If Q>=Levels Then Bad('Mantisse symetrique invalide.'); X:=(2*Q-(Levels-1))/
    Levels;
  End Else
  Begin
   Q:=QBits[B]; V:=Bits(Q); If V>=(LongInt(1) Shl (Q-1)) Then Dec(V,LongInt(1)
    Shl Q);
   X:=V/Pow2(Q-1);
  End;
  P^.Spec[K]:=X*Pow2(-P^.Expn[K]);
 End;
End;

Procedure HalfTransform(Index,N,Offset,Step:Integer);
Var
 I,K:Integer;
 X,U:Array[0..255] Of Double;
Begin
 { Temp[I] = -2 somme_K Spec[Offset+K*Step] cos(pi/N (I+1/2+N)(K+1/2)) = 2 U[N-1-I], U = DCT-IV (FFT) }
 For K:=0 To N-1 Do X[K]:=Ch[Index]^.Spec[Offset+K*Step];
 McDct4(PMcDbl(@X),N,PMcDbl(@U));
 For I:=0 To N-1 Do W^.Temp[I]:=2*U[N-1-I];
End;

Procedure Synthesis(Index:Integer);
Var
 I:Integer;
 S0,S1:Double;
Begin
 If Ch[Index]^.ShortBlock Then HalfTransform(Index,128,0,2) Else HalfTransform(
  Index,256,
 0,1);
 For I:=0 To 127 Do Begin
  S0:=Ch[Index]^.Delay[I]; S1:=W^.Temp[127-I];
  Ch[Index]^.PCM[I]:=S0*W^.Win[255-I]-S1*W^.Win[I];
  Ch[Index]^.PCM[255-I]:=S0*W^.Win[I]+S1*W^.Win[255-I];
 End;
 If Ch[Index]^.ShortBlock Then Begin
  HalfTransform(Index,128,1,2);
  For I:=0 To 127 Do Ch[Index]^.Delay[I]:=W^.Temp[I];
 End
  Else
 For I:=0 To 127 Do Ch[Index]^.Delay[I]:=W^.Temp[I+128];
End;

Procedure DecodeBlock;
Var
 I,J,K,C,B,StartSub,EndSub,Master,E,M,Coarse,First,Have:Integer;
 NewCoord,GotCpl:Boolean;
 X,Y:Double;
Begin
 For C:=1 To FBW Do Ch[C]^.ShortBlock:=Bits(1)<>0;
 For C:=1 To FBW Do Ch[C]^.Dither:=Bits(1)<>0;
 I:=0; If Mode=0 Then I:=1;
 For J:=I Downto 0 Do If Bits(1)<>0 Then Begin
  E:=Bits(8); Gain[J]:=Pow2((E Shr 5)-(E Shr 7)*8-5)*((E And 31)+32);
 End Else If BlockNo=0 Then Gain[J]:=1;
 If Bits(1)<>0 Then Begin
  Coupling:=Bits(1)<>0;
  For C:=1 To FBW Do Ch[C]^.Coupled:=False;
  If Coupling Then Begin
   If Mode<2 Then Bad('Couplage interdit en mono.');
   Have:=0;
   For C:=1 To FBW Do Begin
    Ch[C]^.Coupled:=Bits(1)<>0; If Ch[C]^.Coupled Then Inc(Have);
   End;
   If Have<2 Then Bad('Couplage exige deux canaux.');
   PhaseUse:=False; If Mode=2 Then PhaseUse:=Bits(1)<>0;
   StartSub:=Bits(4); EndSub:=Bits(4)+3;
   If StartSub>=EndSub Then Bad('Bande de couplage incorrecte.');
   Ch[0]^.Start:=StartSub*12+37; Ch[0]^.Stop:=EndSub*12+37;
   NCpl:=1; CplSizes[0]:=12;
   For I:=StartSub+1 To EndSub-1 Do If Bits(1)<>0 Then Inc(CplSizes[NCpl-1],12)
    Else
   Begin
    CplSizes[NCpl]:=12; Inc(NCpl);
   End;
  End;
 End Else If BlockNo=0 Then Bad('Strategie couplage absente.');
 If Coupling Then Begin
  NewCoord:=False;
  For C:=1 To FBW Do If Ch[C]^.Coupled Then Begin
   If Bits(1)<>0 Then Begin
    NewCoord:=True; Master:=3*Bits(2);
    For B:=0 To NCpl-1 Do Begin
     E:=Bits(4); M:=Bits(4); If E=15 Then X:=M*0.5 Else X:=(M+16)*0.25;
     Ch[C]^.Coord[B]:=X*Pow2(-E-Master);
    End;
   End Else If BlockNo=0 Then Bad('Coordonnees couplage absentes.');
  End;
  If (Mode=2) And NewCoord Then
  For B:=0 To NCpl-1 Do Begin
   Phase[B]:=False; If PhaseUse Then Phase[B]:=Bits(1)<>0;
  End;
 End;
 If Mode=2 Then Begin
  If Bits(1)<>0 Then Begin
   NRemat:=4; If Coupling And (Ch[0]^.Start<=61) Then Begin
    Dec(NRemat); If Ch[0]^.Start=37 Then Dec(NRemat);
   End;
   For I:=0 To NRemat-1 Do Remat[I]:=Bits(1)<>0;
  End Else If BlockNo=0 Then NRemat:=0;
 End;
 First:=1; If Coupling Then First:=0;
 For C:=First To Channels Do Begin
  If C=LFE Then Ch[C]^.Strategy:=Bits(1) Else Ch[C]^.Strategy:=Bits(2);
  If (BlockNo=0) And (Ch[C]^.Strategy=0) Then Bad(
   'Exposants initiaux absents.');
 End;
 For C:=1 To FBW Do If Ch[C]^.Strategy<>0 Then Begin
  Ch[C]^.Start:=0;
  If Ch[C]^.Coupled Then Ch[C]^.Stop:=Ch[0]^.Start Else
  Begin
   I:=Bits(6); If I>60 Then Bad('Bande passante incorrecte.'); Ch[C]^.Stop:=I*3+
    73;
  End;
 End;
 For C:=First To Channels Do If Ch[C]^.Strategy<>0 Then Exponents(C);
 If Bits(1)<>0 Then Begin
  SlowDecay:=SlowDecayTable[Bits(2)] Shr SRShift;
  FastDecay:=FastDecayTable[Bits(2)] Shr SRShift;
  SlowGain:=SlowGainTable[Bits(2)]; DBPerBit:=DBTable[Bits(2)];
  FloorVal:=FloorTable[Bits(3)];
 End Else If BlockNo=0 Then Bad('Allocation initiale absente.');
 If Bits(1)<>0 Then Begin
  Coarse:=(Bits(6)-15)*16;
  For C:=First To Channels Do Begin
   Ch[C]^.SNR:=(Coarse+Bits(4))*4; Ch[C]^.FastGain:=FastGainTable[Bits(3)];
  End;
 End Else If BlockNo=0 Then Bad('SNR initial absent.');
 If Coupling Then Begin
  If Bits(1)<>0 Then Begin
   FastLeak:=Bits(3); SlowLeak:=Bits(3);
  End Else If BlockNo=0 Then Bad('Fuite couplage absente.');
 End;
 If Bits(1)<>0 Then Begin
  For C:=First To FBW Do Begin
   Ch[C]^.DeltaMode:=Bits(2);
   If Ch[C]^.DeltaMode=3 Then Bad('Allocation delta reservee.');
  End;
  For C:=First To FBW Do If Ch[C]^.DeltaMode=1 Then Begin
   Ch[C]^.Segments:=Bits(3)+1;
   For I:=0 To Ch[C]^.Segments-1 Do Begin
    Ch[C]^.DOffset[I]:=Bits(5); Ch[C]^.DLength[I]:=Bits(4); Ch[C]^.DValue[I]:=
     Bits(3);
   End;
  End;
 End Else If BlockNo=0 Then
 For C:=0 To Channels Do Ch[C]^.DeltaMode:=2;
 For C:=First To Channels Do Allocate(C);
 If Bits(1)<>0 Then Begin
  I:=Bits(9);
  For J:=1 To I Do K:=Bits(8);
 End;
 FillChar(GroupLeft,SizeOf(GroupLeft),0); GotCpl:=False;
 For C:=0 To Channels Do FillChar(Ch[C]^.Spec,SizeOf(Ch[C]^.Spec),0);
 For C:=1 To Channels Do Begin
  Mantissas(C);
  If Ch[C]^.Coupled And Not GotCpl Then Begin
   Mantissas(0); GotCpl:=True;
  End;
 End;
 If Coupling Then Begin
  K:=Ch[0]^.Start;
  For B:=0 To NCpl-1 Do Begin
   For C:=1 To FBW Do If Ch[C]^.Coupled Then Begin
    X:=Ch[C]^.Coord[B]; If (C=2) And Phase[B] Then X:=-X;
    For I:=K To K+CplSizes[B]-1 Do     If (Ch[0]^.BAP[I]=0)
    And Not Ch[C]^.Dither Then Ch[C]^.Spec[I]:=0 Else Ch[C]^.Spec[I]:=Ch[
     0]^.Spec[I]*X;
   End;
   Inc(K,CplSizes[B]);
  End;
 End;
 If Mode=2 Then
 For B:=0 To NRemat-1 Do If Remat[B] Then Begin
  J:=MinI(MinI(Ch[1]^.Stop,Ch[2]^.Stop),RematBand[B+1]);
  For I:=RematBand[B] To J-1 Do Begin
   X:=Ch[1]^.Spec[I]; Y:=Ch[2]^.Spec[I]; Ch[1]^.Spec[I]:=X+Y; Ch[2]^.Spec[I]:=X-
    Y;
  End;
 End;
 For C:=1 To Channels Do Begin
  J:=0; If (Mode=0) And (C=1) Then J:=1;
  For I:=0 To 255 Do Ch[C]^.Spec[I]:=Ch[C]^.Spec[I]*Gain[J]; Synthesis(C);
 End;
End;

Procedure WindowInit;
Var
 I,K:Integer;
 X,T,S,Total:Double;
Begin
 Total:=0;
 For I:=0 To 256 Do Begin
  X:=2.0*I/256-1; X:=25*APi*APi*(1-X*X)/4; T:=1; S:=1;
  For K:=1 To 60 Do Begin
   T:=T*X/(K*1.0*K); S:=S+T; If T<S*1E-16 Then Break;
  End;
  W^.Temp[I]:=S; Total:=Total+S;
 End;
 S:=0;
 For I:=0 To 255 Do Begin
  S:=S+W^.Temp[I]; W^.Win[I]:=Sqrt(S/Total);
 End;
End;


{ L, C, R, surround : numeros des canaux selon acmod (Mode) }
Procedure SetupOutput;
Begin
 LMap:=1; RMap:=2; CMap:=-1; SLMap:=-1; SRMap:=-1;
 Case Mode Of
  0: Begin LMap:=1; RMap:=2; End;
  1: Begin LMap:=1; RMap:=1; End;
  2: Begin LMap:=1; RMap:=2; End;
  3: Begin LMap:=1; CMap:=2; RMap:=3; End;
  4: Begin LMap:=1; RMap:=2; SLMap:=3; SRMap:=3; End;
  5: Begin LMap:=1; CMap:=2; RMap:=3; SLMap:=4; SRMap:=4; End;
  6: Begin LMap:=1; RMap:=2; SLMap:=3; SRMap:=4; End;
 Else
  Begin LMap:=1; CMap:=2; RMap:=3; SLMap:=4; SRMap:=5; End;
 End;
 NExtra:=0;
 If CMap>0 Then Inc(NExtra);
 If SLMap>0 Then Inc(NExtra);
 OutChannels:=2;
End;

{ un bloc de 256 echantillons -> stereo 16 bits (mixage ATSC simple) }
Procedure OutputBlock;
Var
 I,At:Integer;
 V:LongInt;
 X,Y,K,Nrm:Double;
Begin
 At:=0;
 Nrm:=1.0/(1.0+0.7071*NExtra);
 For I:=0 To 255 Do Begin
  X:=Ch[LMap]^.PCM[I]; Y:=Ch[RMap]^.PCM[I];
  If CMap>0 Then Begin K:=0.7071*Ch[CMap]^.PCM[I]; X:=X+K; Y:=Y+K; End;
  If SLMap>0 Then Begin X:=X+0.7071*Ch[SLMap]^.PCM[I]; Y:=Y+0.7071*Ch[SRMap]^.PCM[I]; End;
  X:=X*Nrm*32768; Y:=Y*Nrm*32768;
  If X>=32767 Then V:=32767 Else If X<=-32768 Then V:=-32768 Else V:=Round(X);
  W^.PCMBytes[At]:=V And 255; W^.PCMBytes[At+1]:=(V Shr 8) And 255;
  If Y>=32767 Then V:=32767 Else If Y<=-32768 Then V:=-32768 Else V:=Round(Y);
  W^.PCMBytes[At+2]:=V And 255; W^.PCMBytes[At+3]:=(V Shr 8) And 255;
  Inc(At,4);
 End;
 AudPut(LongInt(@W^.PCMBytes),At,Rate);
End;

{ une trame complete dans W^.Data (de A3Fetch) }
Procedure DecodeFrame;
Var
 I,J,V,Split,B:Integer;
Begin
 A3Err:=False;
 If (W^.Data[0]<>$0B) Or (W^.Data[1]<>$77) Then Exit;
 SR:=W^.Data[4] Shr 6; V:=W^.Data[4] And 63; BSID:=W^.Data[5] Shr 3;
 If (SR=3) Or (V>37) Or (BSID>10) Then Begin Inc(A3Bad); Exit; End;
 SRShift:=MaxI(BSID,8)-8; Rate:=Rates[SR] Shr SRShift; FrameSize:=FrameWords[V*3+SR]*2;
 Split:=((FrameSize Div 2) Div 2+(FrameSize Div 2) Div 8)*2;
 If (CRC(2,Split)<>0) Or (CRC(Split,FrameSize)<>0) Then Begin Inc(A3Bad); Exit; End;
 BP:=48; BL:=FrameSize*8-16; Mode:=Bits(3); FBW:=ChannelCount[Mode]; Channels:=FBW;
 CenterLevel:=0; SurroundLevel:=0;
 If Odd(Mode) And (Mode<>1) Then Begin
  I:=Bits(2); Case I Of 0:CenterLevel:=0.7071067811865475; 2:CenterLevel:=0.5;
  Else CenterLevel:=0.5946035575013605; End;
 End;
 If (Mode And 4)<>0 Then Begin
  I:=Bits(2); Case I Of 0:SurroundLevel:=0.7071067811865475; 2:SurroundLevel:=0;
  Else SurroundLevel:=0.5; End;
 End;
 If Mode=2 Then V:=Bits(2);
 LFE:=-1; If Bits(1)<>0 Then Begin
  Inc(Channels); LFE:=Channels; Ch[LFE]^.Stop:=7; Ch[LFE]^.Start:=0;
 End;
 SetupOutput;
 A3Mode:=Mode; A3Lfe:=Ord(LFE>0); A3Rate:=Rate; A3Kbps:=BitRates[(W^.Data[4] And 63) Shr 1];
 J:=0; If Mode=0 Then J:=1;
 For I:=0 To J Do Begin
  V:=Bits(5); If Bits(1)<>0 Then V:=Bits(8); If Bits(1)<>0 Then V:=Bits(8);
  If Bits(1)<>0 Then V:=Bits(7);
 End;
 V:=Bits(2); If Bits(1)<>0 Then V:=Bits(14); If Bits(1)<>0 Then V:=Bits(14);
 If Bits(1)<>0 Then Begin
  J:=Bits(6)+1;
  For I:=1 To J Do V:=Bits(8);
 End;
 If A3Err Then Begin Inc(A3Bad); Exit; End;
 Coupling:=False; FillChar(Phase,SizeOf(Phase),0);
 For I:=0 To Channels Do Begin
  Ch[I]^.Segments:=0; Ch[I]^.DeltaMode:=2; Ch[I]^.Coupled:=False;
 End;
 For B:=0 To 5 Do Begin
  BlockNo:=B; DecodeBlock;
  If A3Err Then Begin Inc(A3Bad); Exit; End;
  OutputBlock;
 End;
 Inc(A3Frames);
End;

Begin
 New(W); FillChar(W^,SizeOf(W^),0);
 For C:=0 To 6 Do Begin
  New(Ch[C]); FillChar(Ch[C]^,SizeOf(TChannel),0);
 End;
 For I:=0 To 63 Do Begin
  W^.NoiseLo[I]:=NoiseInitLo[I]; W^.NoiseHi[I]:=NoiseInitHi[I];
 End;
 For I:=0 To 140 Do P2Tab[I]:=Exp((I-100)*0.69314718055994530942);
 NoiseIndex:=0; Written:=0; WindowInit; A3Err:=False; A3Ready:=1;
 While A3Quit=0 Do Begin
  If A3Reset<>0 Then Begin
   For C:=0 To 6 Do FillChar(Ch[C]^,SizeOf(TChannel),0);
   A3Reset:=0;
  End;
  FrameSize:=A3Fetch(LongInt(@W^.Data));
  If FrameSize>0 Then DecodeFrame Else A3Idle;
 End;
 For C:=0 To 6 Do Dispose(Ch[C]); Dispose(W);
End;

{ ==================================================================== }
{ Son : fil du decodeur AC-3                                            }
{ ==================================================================== }

Function AudThread(Arg : LongInt) : LongInt;
Begin
  AudThread := 0;
  Dummy := KrnTaskCtl(37, 1, 0, 0);
  FpuQuiet;
  Ac3Engine;
  AudStop;
  AudDone := 1;
End;

{ ==================================================================== }
{ Demultiplexeur MPEG-2 TS et tables PSIP (fil de travail)              }
{ ==================================================================== }

Const
  MaxSec = 24;
  MaxVct = 24;

Type
  TSecAsm = Record
    Pid, Len, Need : LongInt;
    Buf : Array[0..4299] Of Byte;
  End;
  TVctEnt = Record
    Major, Minor, Prog, Src, Tsid, Svc, Hidden, Modul : LongInt;
    Name : String[8];
    Long : String[40];
  End;

Var
  Sec : Array[0..MaxSec - 1] Of TSecAsm;
  NSec : LongInt;
  Crc32T : Array[0..255] Of LongInt;
  { tables du multiplex courant }
  TsProgs : Array[0..MaxProgTs - 1] Of TTsProg;
  NTsProgs, PatTsid, PatVer : LongInt;
  PmtSeen : Array[0..MaxProgTs - 1] Of Boolean;
  PatSeen, VctSeen, SttSeen, MgtSeen : Boolean;
  Vct : Array[0..MaxVct - 1] Of TVctEnt;
  NVct : LongInt;
  EitPid, EttPid : Array[0..3] Of LongInt;
  NEit : LongInt;
  SttTime, SttLeap : LongInt;
  TabT0 : LongInt;                 { premiere table PAT/PMT complete (ms) }
  RfDone : Boolean;                { tables du canal assez completes }
  RfDoneGen : LongInt;
  RfCommitted : Boolean;
  ScanFound : LongInt;
  { programme suivi }
  SelProg, SelIx : LongInt;
  VPidC, APidC, PcrPidC, PmtPidC, VTypeC, ATypeC : LongInt;
  VidCodecMsg : String[60];
  { assemblage des PES }
  VEs : PBytes;
  VEsLen, VScan : LongInt;
  VSlice, VSynced, VWaitI : Boolean;
  VHdrLeft, AHdrLeft : LongInt;
  VInPes, AInPes : Boolean;
  FrBuf : PEABuffer;
  AHdr : Array[0..31] Of Byte;
  { enregistrement }
  RecOn : Boolean;
  RecH, RecBytes, RecT0, RecEnd, RecReq, RecReqEnd, RecProg : LongInt;
  RecName : String[40];
  RecBuf : PBytes;
  RecN : LongInt;
  RecAvi : Boolean;
  { etat du fil }
  WkQuit, WkDone, WkGen, WkProgGen : LongInt;
  CurProgName : String[8];
  CurProgLong : String[40];
  CurMajor, CurMinor, CurSrc, CurVct : LongInt;
  DemoShiftSet : Boolean;
  WkBusyMs : LongInt;

Procedure InitCrc;
Var I, J, C : LongInt;
Begin
  For I := 0 To 255 Do
  Begin
    C := I Shl 24;
    For J := 0 To 7 Do
      If (C And LongInt($80000000)) <> 0 Then C := (C Shl 1) Xor $04C11DB7 Else C := C Shl 1;
    Crc32T[I] := C;
  End;
End;

Function Crc32(P : PBytes; N : LongInt) : LongInt;
Var C, K : LongInt;
Begin
  C := -1;
  For K := 0 To N - 1 Do C := (C Shl 8) Xor Crc32T[((C Shr 24) Xor P^[K]) And 255];
  Crc32 := C;
End;

Function BE16(P : PBytes; O : LongInt) : LongInt;
Begin
  BE16 := (P^[O] Shl 8) Or P^[O + 1];
End;

Function BE32(P : PBytes; O : LongInt) : LongInt;
Begin
  BE32 := (P^[O] Shl 24) Or (P^[O + 1] Shl 16) Or (P^[O + 2] Shl 8) Or P^[O + 3];
End;

{ multiple string structure (A/65 6.10) : premiere chaine, Latin-1 ou UTF-16 }
Function Mss(P : PBytes; O, N : LongInt) : String;
Var S : String; NStr, NSeg, Ct, Md, Nb, Sg, K, E, Best, Pass : LongInt;
Begin
  S := '';
  Mss := '';
  If N < 1 Then Exit;
  E := O + N;
  NStr := P^[O];
  Best := -1;
  { 1er passage : chercher le francais ('fra'), 2e : prendre la premiere }
  For Pass := 0 To 1 Do
  Begin
    K := O + 1;
    Sg := 0;
    While (Sg < NStr) And (K + 4 <= E) Do
    Begin
      If (Pass = 1) Or ((P^[K] = Ord('f')) And (P^[K + 1] = Ord('r')) And (P^[K + 2] = Ord('a'))) Then
      Begin
        Best := K;
        Break;
      End;
      NSeg := P^[K + 3];
      K := K + 4;
      While (NSeg > 0) And (K + 3 <= E) Do
      Begin
        K := K + 3 + P^[K + 2];
        Dec(NSeg);
      End;
      Inc(Sg);
    End;
    If Best >= 0 Then Break;
  End;
  If Best < 0 Then Exit;
  K := Best;
  NSeg := P^[K + 3];
  K := K + 4;
  While (NSeg > 0) And (K + 3 <= E) Do
  Begin
    Ct := P^[K]; Md := P^[K + 1]; Nb := P^[K + 2];
    K := K + 3;
    If K + Nb > E Then Nb := E - K;
    If Ct <> 0 Then S := S + '(texte compress'#130')'
    Else If Md = 0 Then
    Begin
      For Sg := 0 To Nb - 1 Do
        If Length(S) < 250 Then S := S + Lat1(P^[K + Sg]);
    End
    Else If Md = $3F Then
    Begin
      Sg := 0;
      While Sg + 1 < Nb Do
      Begin
        If (P^[K + Sg] = 0) And (Length(S) < 250) Then S := S + Lat1(P^[K + Sg + 1])
        Else If Length(S) < 250 Then S := S + '?';
        Sg := Sg + 2;
      End;
    End;
    K := K + Nb;
    Dec(NSeg);
  End;
  Mss := S;
End;

Function SecFind(Pid : LongInt; Create : Boolean) : LongInt;
Var K : LongInt;
Begin
  SecFind := -1;
  For K := 0 To NSec - 1 Do
    If Sec[K].Pid = Pid Then
    Begin
      SecFind := K;
      Exit;
    End;
  If Create And (NSec < MaxSec) Then
  Begin
    Sec[NSec].Pid := Pid; Sec[NSec].Len := 0; Sec[NSec].Need := -1;
    SecFind := NSec;
    Inc(NSec);
  End;
End;

Function PidWanted(Pid : LongInt) : Boolean;
Var K : LongInt;
Begin
  PidWanted := True;
  If (Pid = 0) Or (Pid = $1FFB) Then Exit;
  For K := 0 To NTsProgs - 1 Do If TsProgs[K].PmtPid = Pid Then Exit;
  For K := 0 To NEit - 1 Do If (EitPid[K] = Pid) Or (EttPid[K] = Pid) Then Exit;
  PidWanted := False;
End;

{ ---- choix du programme a montrer ---- }

Procedure SelectProgram;
Var K, Best : LongInt;
Begin
  Best := -1;
  For K := 0 To NTsProgs - 1 Do
    If TsProgs[K].Num = WantProg Then Best := K;
  If Best < 0 Then
    For K := 0 To NTsProgs - 1 Do
      If (Best < 0) And PmtSeen[K] And (TsProgs[K].VPid > 0) Then Best := K;
  If (Best < 0) And (NTsProgs > 0) And (WantProg = 0) Then Best := 0;
  If Best < 0 Then Exit;
  SelIx := Best;
  SelProg := TsProgs[Best].Num;
  If Not PmtSeen[Best] Then Exit;
  If (VPidC <> TsProgs[Best].VPid) Or (APidC <> TsProgs[Best].APid) Then
  Begin
    VPidC := TsProgs[Best].VPid; APidC := TsProgs[Best].APid;
    VTypeC := TsProgs[Best].VType; ATypeC := TsProgs[Best].AType;
    VEsLen := 0; VScan := 0; VSlice := False; VInPes := False; AInPes := False; VWaitI := True;
    AesR := AesW; A3Reset := 1;
    V2Reset;
    VidCodecMsg := '';
    If (VPidC > 0) And (VTypeC = $1B) Then VidCodecMsg := 'Image H.264 : non d'#130'cod'#130'e';
    If (VPidC > 0) And (VTypeC = $24) Then VidCodecMsg := 'Image HEVC : non d'#130'cod'#130'e';
    If (APidC = 0) And (TsProgs[Best].AType <> 0) Then VidCodecMsg := VidCodecMsg;
  End;
  PcrPidC := TsProgs[Best].PcrPid; PmtPidC := TsProgs[Best].PmtPid;
End;

{ nom et numero du programme suivi (d'apres la VCT) }
Procedure UpdateCurName;
Var K : LongInt;
Begin
  For K := 0 To NVct - 1 Do
    If Vct[K].Prog = SelProg Then
    Begin
      CurProgName := Vct[K].Name; CurProgLong := Vct[K].Long;
      If TnMode = mdCab Then
      Begin
        CurMajor := Vct[K].Major; CurMinor := Vct[K].Minor;
      End
      Else
      Begin
        CurMajor := Vct[K].Major; CurMinor := Vct[K].Minor;
      End;
      CurSrc := Vct[K].Src; CurVct := 1;
      Exit;
    End;
End;

{ ---- tables ---- }

Procedure OnPat(P : PBytes; N : LongInt);
Var K, Pn, Pid, I : LongInt; Same : Boolean;
Begin
  If P^[6] <> 0 Then Exit;            { une seule section suffit ici }
  PatTsid := BE16(P, 3);
  I := 0;
  K := 8;
  Same := PatSeen;
  While (K + 4 <= N - 4) And (I < MaxProgTs) Do
  Begin
    Pn := BE16(P, K); Pid := BE16(P, K + 2) And $1FFF;
    If Pn <> 0 Then
    Begin
      If (I >= NTsProgs) Or (TsProgs[I].Num <> Pn) Or (TsProgs[I].PmtPid <> Pid) Then
      Begin
        Same := False;
        FillChar(TsProgs[I], SizeOf(TTsProg), 0);
        TsProgs[I].Num := Pn; TsProgs[I].PmtPid := Pid;
        PmtSeen[I] := False;
      End;
      Inc(I);
    End;
    K := K + 4;
  End;
  If I <> NTsProgs Then Same := False;
  NTsProgs := I;
  If Not Same Then RfDone := False;
  PatSeen := True;
End;

Procedure OnPmt(P : PBytes; N : LongInt);
Var Pn, K, I, Il, St, Pid, El, D, Dl : LongInt; IsAc3 : Boolean;
Begin
  Pn := BE16(P, 3);
  I := -1;
  For K := 0 To NTsProgs - 1 Do If TsProgs[K].Num = Pn Then I := K;
  If I < 0 Then Exit;
  TsProgs[I].PcrPid := BE16(P, 8) And $1FFF;
  Il := BE16(P, 10) And $FFF;
  K := 12 + Il;
  TsProgs[I].VPid := 0; TsProgs[I].APid := 0; TsProgs[I].VType := 0; TsProgs[I].AType := 0;
  While K + 5 <= N - 4 Do
  Begin
    St := P^[K]; Pid := BE16(P, K + 1) And $1FFF; El := BE16(P, K + 3) And $FFF;
    IsAc3 := St = $81;
    If St = $06 Then
    Begin
      D := K + 5;
      While D + 2 <= K + 5 + El Do
      Begin
        Dl := P^[D + 1];
        If (P^[D] = $6A) Or (P^[D] = $81) Then IsAc3 := True;
        If (P^[D] = $05) And (Dl >= 4) And (P^[D + 2] = Ord('A')) And (P^[D + 3] = Ord('C')) And (P^[D + 4] = Ord('-')) And
           (P^[D + 5] = Ord('3')) Then IsAc3 := True;
        D := D + 2 + Dl;
      End;
    End;
    If (TsProgs[I].VPid = 0) And ((St = 1) Or (St = 2) Or (St = $80) Or (St = $1B) Or (St = $24)) Then
    Begin
      TsProgs[I].VPid := Pid; TsProgs[I].VType := St;
    End
    Else If (TsProgs[I].APid = 0) And IsAc3 Then
    Begin
      TsProgs[I].APid := Pid; TsProgs[I].AType := $81;
    End
    Else If (TsProgs[I].AType = 0) And ((St = 3) Or (St = 4) Or (St = $0F) Or (St = $11) Or (St = $87)) Then
      TsProgs[I].AType := St;
    K := K + 5 + El;
  End;
  If Not PmtSeen[I] Then
  Begin
    PmtSeen[I] := True;
    If TabT0 = 0 Then TabT0 := MsNow;
  End;
  If (SelIx < 0) Or (SelIx = I) Or (WantProg = 0) Then SelectProgram;
End;

Procedure OnMgt(P : PBytes; N : LongInt);
Var K, Cnt, I, Tt, Pid, Dl : LongInt;
Begin
  Cnt := BE16(P, 9);
  K := 11;
  NEit := 0;
  For I := 0 To 3 Do
  Begin
    EitPid[I] := 0; EttPid[I] := 0;
  End;
  While (Cnt > 0) And (K + 11 <= N - 4) Do
  Begin
    Tt := BE16(P, K); Pid := BE16(P, K + 2) And $1FFF;
    Dl := BE16(P, K + 9) And $FFF;
    If (Tt >= $100) And (Tt <= $103) Then
    Begin
      EitPid[Tt - $100] := Pid;
      If Tt - $100 + 1 > NEit Then NEit := Tt - $100 + 1;
    End;
    If (Tt >= $200) And (Tt <= $203) Then
    Begin
      EttPid[Tt - $200] := Pid;
      If Tt - $200 + 1 > NEit Then NEit := Tt - $200 + 1;
    End;
    K := K + 11 + Dl;
    Dec(Cnt);
  End;
  MgtSeen := True;
End;

Procedure OnVct(P : PBytes; N : LongInt);
Var K, Cnt, W, Fl, Dl, D, E, I, C : LongInt; S : String; V : TVctEnt;
Begin
  Cnt := P^[9];
  K := 10;
  While (Cnt > 0) And (K + 32 <= N - 4) Do
  Begin
    FillChar(V, SizeOf(V), 0);
    S := '';
    For I := 0 To 6 Do
    Begin
      C := BE16(P, K + I * 2);
      If (C >= 32) And (C < 256) Then S := S + Lat1(C);
    End;
    While (Length(S) > 0) And (S[Length(S)] = ' ') Do Delete(S, Length(S), 1);
    V.Name := Cut(S, 8);
    W := BE32(P, K + 14);
    V.Major := (W Shr 18) And $3FF; V.Minor := (W Shr 8) And $3FF; V.Modul := W And 255;
    V.Tsid := BE16(P, K + 22); V.Prog := BE16(P, K + 24);
    Fl := BE16(P, K + 26);
    V.Hidden := (Fl Shr 12) And 1; V.Svc := Fl And $3F;
    V.Src := BE16(P, K + 28);
    Dl := BE16(P, K + 30) And $3FF;
    D := K + 32; E := D + Dl;
    While D + 2 <= E Do
    Begin
      If P^[D] = $A0 Then V.Long := Cut(Mss(P, D + 2, P^[D + 1]), 40);
      D := D + 2 + P^[D + 1];
    End;
    If V.Long = '' Then V.Long := V.Name;
    I := 0;
    While (I < NVct) And Not ((Vct[I].Major = V.Major) And (Vct[I].Minor = V.Minor)) Do Inc(I);
    If I < MaxVct Then
    Begin
      Vct[I] := V;
      If I = NVct Then Inc(NVct);
    End;
    K := E;
    Dec(Cnt);
  End;
  VctSeen := True;
  UpdateCurName;
End;

Procedure OnStt(P : PBytes; N : LongInt);
Var Gps, Loc, Ofs : LongInt;
Begin
  Gps := BE32(P, 9);
  SttLeap := P^[13];
  SttTime := Gps;
  GpsLeap := SttLeap;
  If Not SttSeen Then
  Begin
    SttSeen := True;
    If TnOrigin = orTuner Then
    Begin
      { fuseau : ecart entre l'horloge du systeme et l'UTC, au quart d'heure }
      Loc := NowLocal;
      Ofs := Loc - (Gps - 630720000 - SttLeap);
      If (Ofs > -14 * 3600) And (Ofs < 14 * 3600) Then
      Begin
        If Ofs >= 0 Then TzOfs := ((Ofs + 450) Div 900) * 900 Else TzOfs := -(((-Ofs) + 450) Div 900) * 900;
        TzKnown := 1;
      End;
    End
    Else If (TnOrigin = orDemo) And Not DemoShiftSet Then
    Begin
      { demonstration : l'horaire du fichier est recale sur l'heure actuelle }
      Loc := GpsToLocal(Gps);
      DemoShift := (DayOf(NowLocal) * 24 + (NowLocal - DayOf(NowLocal) * 86400) Div 3600) * 3600 -
                   (DayOf(Loc) * 24 + (Loc - DayOf(Loc) * 86400) Div 3600) * 3600;
      DemoShiftSet := True;
    End;
  End;
End;

Function EvShift : LongInt;
Begin
  If TnOrigin = orDemo Then EvShift := DemoShift Else EvShift := 0;
End;

Procedure OnEit(P : PBytes; N : LongInt);
Var Src, Cnt, K, Id, St, Dur, Tl, Dl : LongInt; T : String;
Begin
  If Not SttSeen Then Exit;
  If (TnOrigin = orDemo) And Not DemoShiftSet Then Exit;
  Src := BE16(P, 3);
  Cnt := P^[9];
  K := 10;
  While (Cnt > 0) And (K + 12 <= N - 4) Do
  Begin
    Id := BE16(P, K) And $3FFF;
    St := BE32(P, K + 2);
    Dur := ((P^[K + 6] And $0F) Shl 16) Or (P^[K + 7] Shl 8) Or P^[K + 8];
    Tl := P^[K + 9];
    T := Cut(Mss(P, K + 10, Tl), 70);
    Dl := BE16(P, K + 10 + Tl) And $FFF;
    If T = '' Then T := '(sans titre)';
    If TnOrigin <> orFile Then
      PutEv(TnOrigin, TnMode, TnRf, Src, Id, GpsToLocal(St) + EvShift, Dur, T)
    Else
      PutEv(orFile, 0, 0, Src, Id, GpsToLocal(St), Dur, T);
    K := K + 12 + Tl + Dl;
    Dec(Cnt);
  End;
End;

Procedure OnEtt(P : PBytes; N : LongInt);
Var Id, Src, Ev : LongInt; D : String;
Begin
  Id := BE32(P, 9);
  If (Id And 3) <> 2 Then Exit;
  Src := (Id Shr 16) And $FFFF; Ev := (Id Shr 2) And $3FFF;
  D := Mss(P, 13, N - 4 - 13);
  If TnOrigin <> orFile Then PutEvDesc(TnOrigin, TnMode, TnRf, Src, Ev, D)
  Else PutEvDesc(orFile, 0, 0, Src, Ev, D);
End;

Procedure OnSection(Pid : LongInt; P : PBytes; N : LongInt);
Var Tid : LongInt;
Begin
  If N < 8 Then Exit;
  If (P^[1] And $80) <> 0 Then
    If Crc32(P, N) <> 0 Then Exit;
  If (P^[5] And 1) = 0 Then Exit;     { pas encore applicable }
  Tid := P^[0];
  Case Tid Of
    $00 : If Pid = 0 Then OnPat(P, N);
    $02 : OnPmt(P, N);
    $C7 : If Pid = $1FFB Then OnMgt(P, N);
    $C8, $C9 : If Pid = $1FFB Then OnVct(P, N);
    $CD : If Pid = $1FFB Then OnStt(P, N);
    $CB : OnEit(P, N);
    $CC : OnEtt(P, N);
  End;
End;

{ morceau de charge utile d'un PID a sections }
Procedure SecFeed(Pid : LongInt; P : PBytes; O, N : LongInt; Pusi : Boolean);
Var S, Ptr, Take, E : LongInt;
  Procedure Push(A, L : LongInt);
  Var T : LongInt;
  Begin
    While L > 0 Do
    Begin
      If Sec[S].Need < 0 Then
      Begin
        { debut de section : 0FFh = bourrage }
        If (Sec[S].Len = 0) And (P^[A] = $FF) Then Exit;
      End;
      T := L;
      If Sec[S].Need >= 0 Then
        If T > Sec[S].Need - Sec[S].Len Then T := Sec[S].Need - Sec[S].Len;
      If Sec[S].Len + T > 4300 Then
      Begin
        Sec[S].Len := 0; Sec[S].Need := -1;
        Exit;
      End;
      If Sec[S].Need < 0 Then
      Begin
        If T > 3 - Sec[S].Len Then T := 3 - Sec[S].Len;
      End;
      Move(P^[A], Sec[S].Buf[Sec[S].Len], T);
      Sec[S].Len := Sec[S].Len + T;
      A := A + T; L := L - T;
      If (Sec[S].Need < 0) And (Sec[S].Len >= 3) Then
      Begin
        Sec[S].Need := 3 + (((Sec[S].Buf[1] And $0F) Shl 8) Or Sec[S].Buf[2]);
        If Sec[S].Need > 4096 + 3 Then
        Begin
          Sec[S].Len := 0; Sec[S].Need := -1;
          Exit;
        End;
      End;
      If (Sec[S].Need >= 0) And (Sec[S].Len >= Sec[S].Need) Then
      Begin
        OnSection(Pid, @Sec[S].Buf, Sec[S].Need);
        Sec[S].Len := 0; Sec[S].Need := -1;
      End;
    End;
  End;
Begin
  S := SecFind(Pid, True);
  If S < 0 Then Exit;
  E := O + N;
  If Pusi Then
  Begin
    Ptr := P^[O];
    Inc(O);
    If O + Ptr > E Then Exit;
    If (Sec[S].Len > 0) And (Ptr > 0) Then Push(O, Ptr);
    Sec[S].Len := 0; Sec[S].Need := -1;
    O := O + Ptr;
    Take := E - O;
    If Take > 0 Then Push(O, Take);
  End
  Else If Sec[S].Len > 0 Then Push(O, N);
End;

{ ---- image : decoupage en images (codes de debut) ---- }

Procedure VidDecodeFrame(Len : LongInt);
Var K, Pt : LongInt; Behind : Boolean;
Begin
  { type de l'image (I, P, B) }
  Pt := 0;
  K := 0;
  While K + 5 < Len Do
  Begin
    If (VEs^[K] = 0) And (VEs^[K + 1] = 0) And (VEs^[K + 2] = 1) And (VEs^[K + 3] = 0) Then
    Begin
      Pt := (VEs^[K + 5] Shr 3) And 7;
      Break;
    End;
    Inc(K);
  End;
  { retard : on saute les images B, puis tout jusqu'a l'image I }
  Behind := PkW - PkR > RingPk Div 2;
  If Behind And (Pt <> 1) Then VWaitI := True;
  If VWaitI And (Pt <> 1) Then
  Begin
    Inc(VidSkipped);
    Exit;
  End;
  If (PkW - PkR > RingPk Div 8) And (Pt = 3) Then
  Begin
    Inc(VidSkipped);
    Exit;
  End;
  If Pt = 1 Then VWaitI := False;
  If (VTypeC <> 1) And (VTypeC <> 2) And (VTypeC <> $80) Then Exit;
  Move(VEs^[0], FrBuf^[0], Len);
  VidAspIn := V2Aspect;
  V2Packet(FrBuf, Len);
End;

Procedure VidScanFrames;
Var K, C, Cut0 : LongInt;
Begin
  K := VScan;
  While K + 4 <= VEsLen Do
  Begin
    If (VEs^[K] = 0) And (VEs^[K + 1] = 0) And (VEs^[K + 2] = 1) Then
    Begin
      C := VEs^[K + 3];
      If (C >= 1) And (C <= $AF) Then VSlice := True
      Else If VSlice And ((C = 0) Or (C = $B3) Or (C = $B8) Or (C = $B7)) Then
      Begin
        Cut0 := K;
        If C = $B7 Then Cut0 := K + 4;
        VidDecodeFrame(Cut0);
        If Cut0 < VEsLen Then Move(VEs^[Cut0], VEs^[0], VEsLen - Cut0);
        VEsLen := VEsLen - Cut0;
        VSlice := False;
        K := 0;
        If C = $B7 Then Continue;
        K := 4;
        Continue;
      End;
      K := K + 3;
    End
    Else Inc(K);
  End;
  VScan := K;
  If VScan < 0 Then VScan := 0;
End;

Procedure VidAppend(P : PBytes; O, N : LongInt);
Begin
  If N <= 0 Then Exit;
  If VEsLen + N > 1572864 Then
  Begin
    { image trop grande ou flux abime : on repart }
    VEsLen := 0; VScan := 0; VSlice := False; VWaitI := True;
    Exit;
  End;
  Move(P^[O], VEs^[VEsLen], N);
  VEsLen := VEsLen + N;
End;

{ charge utile d'un PES (image ou son) : saute l'en-tete PES }
Procedure PesFeed(IsVid : Boolean; P : PBytes; O, N : LongInt; Pusi : Boolean);
Var H : LongInt;
Begin
  If Pusi Then
  Begin
    If (N < 9) Or (P^[O] <> 0) Or (P^[O + 1] <> 0) Or (P^[O + 2] <> 1) Then
    Begin
      If IsVid Then VInPes := False Else AInPes := False;
      Exit;
    End;
    H := 9 + P^[O + 8];
    If IsVid Then VInPes := True Else AInPes := True;
    If H >= N Then
    Begin
      If IsVid Then VHdrLeft := H - N Else AHdrLeft := H - N;
      Exit;
    End;
    O := O + H; N := N - H;
    If IsVid Then VHdrLeft := 0 Else AHdrLeft := 0;
  End
  Else
  Begin
    If IsVid And Not VInPes Then Exit;
    If (Not IsVid) And Not AInPes Then Exit;
    If IsVid And (VHdrLeft > 0) Then
    Begin
      H := VHdrLeft;
      If H > N Then H := N;
      VHdrLeft := VHdrLeft - H; O := O + H; N := N - H;
    End;
    If (Not IsVid) And (AHdrLeft > 0) Then
    Begin
      H := AHdrLeft;
      If H > N Then H := N;
      AHdrLeft := AHdrLeft - H; O := O + H; N := N - H;
    End;
  End;
  If N <= 0 Then Exit;
  If IsVid Then
  Begin
    VidAppend(P, O, N);
    VidScanFrames;
  End
  Else AesPut(PBytes(LongInt(P) + O), N);
End;

{ ---- enregistrement ---- }

Procedure RecFlush;
Var R : LongInt;
Begin
  If (RecH <> 0) And (RecN > 0) Then
  Begin
    R := FWrite(RecH, LongInt(RecBuf), RecN);
    If R > 0 Then RecBytes := RecBytes + R;
  End;
  RecN := 0;
End;

Function NewRecName(Ext : String) : String;
Var T, Y, M, D, K : LongInt; S, B : String;
Begin
  T := NowLocal;
  CivilFromDays(DayOf(T), Y, M, D);
  B := I2(M) + I2(D) + I2((T - DayOf(T) * 86400) Div 3600) + I2(((T - DayOf(T) * 86400) Div 60) Mod 60);
  S := 'C:\TV\' + B + Ext;
  K := 0;
  While FileExists(S) And (K < 26) Do
  Begin
    S := 'C:\TV\' + Copy(B, 1, 7) + Chr(65 + K) + Ext;
    Inc(K);
  End;
  NewRecName := S;
End;

Procedure RecStart;
Begin
  If RecOn Then Exit;
  Dummy := DosCreateDir(Z('C:\TV'), 0);
  RecName := NewRecName('.TS');
  RecH := FCreate(RecName);
  If RecH = 0 Then
  Begin
    RecName := '';
    Exit;
  End;
  RecN := 0; RecBytes := 0; RecT0 := NowLocal;
  RecProg := SelProg;
  RecOn := True;
End;

Procedure RecStop;
Begin
  If Not RecOn Then Exit;
  RecFlush;
  Dummy := DosClose(RecH);
  RecH := 0;
  RecOn := False;
End;

Procedure RecPacket(P : PBytes; Pid : LongInt);
Begin
  If Not ((Pid = VPidC) Or (Pid = APidC) Or (Pid = PcrPidC) Or PidWanted(Pid)) Then Exit;
  If RecN + 188 > 262144 Then RecFlush;
  Move(P^[0], RecBuf^[RecN], 188);
  RecN := RecN + 188;
End;

{ ---- un paquet ---- }

Procedure TsPacket(P : PBytes);
Var Pid, Afc, O, N : LongInt; Pusi : Boolean;
Begin
  If P^[0] <> $47 Then Exit;
  If (P^[1] And $80) <> 0 Then Exit;          { erreur de transport }
  Pid := ((P^[1] And $1F) Shl 8) Or P^[2];
  If Pid = $1FFF Then Exit;
  Pusi := (P^[1] And $40) <> 0;
  Afc := (P^[3] Shr 4) And 3;
  If RecOn Then RecPacket(P, Pid);
  If (Afc And 1) = 0 Then Exit;
  O := 4;
  If (Afc And 2) <> 0 Then O := 5 + P^[4];
  If O >= 188 Then Exit;
  N := 188 - O;
  If Pid = VPidC Then PesFeed(True, P, O, N, Pusi)
  Else If (Pid = APidC) And (APidC > 0) Then PesFeed(False, P, O, N, Pusi)
  Else If PidWanted(Pid) Then SecFeed(Pid, P, O, N, Pusi);
End;

{ ---- canaux trouves : ajoutes a la liste ---- }

Procedure CommitRf;
Var K, J, Vi : LongInt; C : TChan;
Begin
  If TnOrigin = orFile Then Exit;
  ChBusy := 1;
  For K := 0 To NTsProgs - 1 Do
    If PmtSeen[K] And ((TsProgs[K].VPid > 0) Or (TsProgs[K].APid > 0)) Then
    Begin
      Vi := -1;
      For J := 0 To NVct - 1 Do
        If Vct[J].Prog = TsProgs[K].Num Then Vi := J;
      If (Vi >= 0) And (Vct[Vi].Hidden <> 0) Then Continue;
      FillChar(C, SizeOf(C), 0);
      C.Origin := TnOrigin; C.Mode := TnMode; C.Rf := TnRf; C.Freq := TnFreq; C.Modul := TnModul;
      C.Kind := kdDigital; C.Prog := TsProgs[K].Num; C.Tsid := PatTsid;
      C.VPid := TsProgs[K].VPid; C.APid := TsProgs[K].APid; C.PmtPid := TsProgs[K].PmtPid;
      C.PcrPid := TsProgs[K].PcrPid; C.VType := TsProgs[K].VType; C.AType := TsProgs[K].AType;
      If Vi >= 0 Then
      Begin
        C.Vct := 1; C.Major := Vct[Vi].Major; C.Minor := Vct[Vi].Minor; C.Src := Vct[Vi].Src;
        C.Name := Vct[Vi].Name; C.Long := Vct[Vi].Long; C.Svc := Vct[Vi].Svc;
      End
      Else
      Begin
        C.Vct := 0; C.Major := TnRf; C.Minor := TsProgs[K].Num; C.Src := 0;
        C.Name := 'RF' + IStr(TnRf); C.Long := 'Canal ' + IStr(TnRf) + '-' + IStr(TsProgs[K].Num);
        If TsProgs[K].VPid > 0 Then C.Svc := 2 Else C.Svc := 3;
      End;
      { cable : numerotation RF-programme quand le cablodistributeur n'envoie pas de CVCT }
      If (TnMode = mdCab) And (C.Vct <> 0) And (Vct[Vi].Major = 0) Then
      Begin
        C.Vct := 0; C.Major := TnRf; C.Minor := TsProgs[K].Num;
      End;
      If (TnMode = mdCab) And (C.Vct <> 0) And (TnOrigin = orDemo) Then
      Begin
        { la demonstration n'a qu'une TVCT : au cable, numeros RF-programme }
        C.Vct := 0; C.Major := TnRf; C.Minor := TsProgs[K].Num;
      End;
      If PutChan(C) >= 0 Then Inc(ScanFound);
    End;
  ChBusy := 0;
  Inc(ChanSeq);
  RfCommitted := True;
End;

Procedure WkReset;
Var K : LongInt;
Begin
  NSec := 0; NTsProgs := 0; PatSeen := False; VctSeen := False; SttSeen := False; MgtSeen := False;
  NVct := 0; NEit := 0; TabT0 := 0; RfDone := False; RfCommitted := False;
  For K := 0 To 3 Do
  Begin
    EitPid[K] := 0; EttPid[K] := 0;
  End;
  For K := 0 To MaxProgTs - 1 Do PmtSeen[K] := False;
  SelProg := 0; SelIx := -1;
  VPidC := -1; APidC := -1; PcrPidC := -1; PmtPidC := -1; VTypeC := 0; ATypeC := 0;
  VEsLen := 0; VScan := 0; VSlice := False; VInPes := False; AInPes := False; VWaitI := True;
  AesR := AesW; A3Reset := 1;
  CurProgName := ''; CurProgLong := ''; CurMajor := 0; CurMinor := 0; CurSrc := 0; CurVct := 0;
  VidCodecMsg := '';
  VidOn := False;
  V2Reset;
End;

Procedure WkCheckDone;
Var K : LongInt; All : Boolean;
Begin
  If RfDone Or Not PatSeen Then Exit;
  All := NTsProgs > 0;
  For K := 0 To NTsProgs - 1 Do If Not PmtSeen[K] Then All := False;
  If Not All Then Exit;
  If VctSeen Or (MsNow - TabT0 > 2000) Then
  Begin
    RfDone := True;
    If (TnOrigin <> orFile) And Not RfCommitted Then CommitRf;
    RfDoneGen := WkGen;
  End;
End;

{ ==================================================================== }
{ Fil de travail                                                        }
{ ==================================================================== }

Function WkThread(Arg : LongInt) : LongInt;
Var N, T0 : LongInt;
Begin
  WkThread := 0;
  Dummy := KrnTaskCtl(37, 1, 0, 0);
  FpuQuiet;
  WkGen := -1; WkProgGen := ProgGen;
  While WkQuit = 0 Do
  Begin
    If WkGen <> TsGen Then
    Begin
      WkGen := TsGen;
      PkR := PkW;
      WkProgGen := ProgGen;
      WkReset;
    End;
    If WkProgGen <> ProgGen Then
    Begin
      WkProgGen := ProgGen;
      SelIx := -1;
      SelectProgram;
      UpdateCurName;
    End;
    { enregistrement : demandes de la fenetre }
    If RecReq = 1 Then
    Begin
      RecReq := 0;
      RecEnd := RecReqEnd;
      RecStart;
    End
    Else If RecReq = 2 Then
    Begin
      RecReq := 0;
      RecStop;
    End;
    If RecOn And (RecEnd > 0) And (NowLocal >= RecEnd) Then RecStop;
    N := 0;
    T0 := MsNow;
    While (PkR < PkW) And (N < 256) And (WkGen = TsGen) Do
    Begin
      TsPacket(PBytes(LongInt(TsRing) + (PkR Mod RingPk) * 188));
      Inc(PkR);
      Inc(N);
    End;
    WkBusyMs := MsNow - T0;
    WkCheckDone;
    If N = 0 Then
    Begin
      If RecOn And (RecN > 0) Then RecFlush;
      Dummy := DosSleep(5);
    End;
  End;
  RecStop;
  WkDone := 1;
End;

{ ==================================================================== }
{ Fil de la source : syntoniseur, demonstration, fichier, recherche     }
{ ==================================================================== }

Const
  pkNone = 0; pkTuner = 1; pkFile = 2; pkBars = 3; pkNtsc = 4; pkFire = 5; pkWeather = 6;
  FireMs = 50;                     { canal 0.1 : une image toutes les 50 ms au plus (20 images/s) }
  WxMs = 66;                       { canal 0.2 : une image toutes les 66 ms au plus (15 images/s) }
  rqTune = 1; rqFile = 2; rqScan = 3; rqGuide = 4; rqStop = 5; rqSource = 6; rqCancel = 7;

Type
  TReq = Record
    Kind, Arg : LongInt;
    Ch : TChan;
    Path : String[120];
  End;

Var
  SrcQuit, SrcDone : LongInt;
  RqQ : Array[0..15] Of TReq;
  RqW, RqR : LongInt;
  Rq : TReq;
  PlayKind : LongInt;
  PlayCh : TChan;                  { canal en cours (ou demande) }
  SrcMsg : String[80];
  SrcBusy : Boolean;               { reglage ou initialisation en cours }
  TnStreaming : Boolean;
  LastStatT : LongInt;
  { fichier TS (demonstration ou Fichier -> Ouvrir) }
  DfH, DfN, DfPos, DfPcr0, DfT0, DfPcrPid, DfLoops, DfSize, DfRead : LongInt;
  DfLoop, DfEof : Boolean;   { DfEof : fichier lu en entier, la file se vide }
  DfEofT : LongInt;
  DfBuf : Array[0..188 * 256 - 1] Of Byte;
  DfName : String[120];
  { mires }
  MireT, MireTick, MireNoise : LongInt;
  { canal 0.1 }
  FireT, FirePrepMs : LongInt;
  FireReady : Boolean;
  { canal 0.2 }
  WxT : LongInt;
  MireL1, MireL2 : String[40];
  { recherche }
  ScanOn : Boolean;
  ScanKind, ScanMode, ScanRf, ScanPhase, ScanT0, ScanTotal, ScanAbort, ScanEndSeq : LongInt;
  ScanRfs : Array[0..MaxCh - 1] Of LongInt;
  ScanNRf, ScanIx : LongInt;
  ScanFoundTot : LongInt;
  ScanMsg : String[60];

Procedure DfClose;
Begin
  DfEof := False;
  If DfH <> 0 Then Dummy := DosClose(DfH);
  DfH := 0; DfN := 0; DfPos := 0;
End;

Function DfOpen(S : String; Loop : Boolean) : Boolean;
Begin
  DfClose;
  DfH := FOpenR(S);
  DfOpen := DfH <> 0;
  If DfH = 0 Then Exit;
  DfSize := FSize(DfH);
  DfRead := 0;
  DfName := S; DfLoop := Loop; DfPcr0 := -1; DfPcrPid := -1; DfLoops := 0;
End;

{ paquets du fichier, au rythme de ses PCR }
Procedure DfProduce;
Var K, Pid, Pcr, Due, Cnt : LongInt; P : PBytes;
Begin
  If DfEof Then
  Begin
    { fin d'un fichier : on laisse le fil de travail decoder ce qui reste
      dans la file avant d'annoncer la fin }
    If PkR < PkW Then DfEofT := MsNow
    Else If MsNow - DfEofT > 1000 Then
    Begin
      DfEof := False;
      PlayKind := pkNone;
      SrcMsg := 'Fin du fichier';
    End;
    Exit;
  End;
  If DfH = 0 Then Exit;
  Cnt := 0;
  While Cnt < 600 Do
  Begin
    If DfPos + 188 > DfN Then
    Begin
      If DfPos < DfN Then Move(DfBuf[DfPos], DfBuf[0], DfN - DfPos);
      DfN := DfN - DfPos; DfPos := 0;
      K := FRead(DfH, LongInt(@DfBuf) + DfN, SizeOf(DfBuf) - DfN);
      If K > 0 Then
      Begin
        DfN := DfN + K;
        DfRead := DfRead + K;
      End;
      If DfN < 188 Then
      Begin
        If DfLoop Then
        Begin
          FSeek(DfH, 0);
          DfN := 0; DfPos := 0; DfPcr0 := -1; DfRead := 0;
          Inc(DfLoops);
          Continue;
        End;
        DfClose;
        DfEof := True;
        DfEofT := MsNow;
        Exit;
      End;
    End;
    P := @DfBuf[DfPos];
    If P^[0] <> $47 Then
    Begin
      Inc(DfPos);
      Continue;
    End;
    Pid := ((P^[1] And $1F) Shl 8) Or P^[2];
    If ((P^[3] And $20) <> 0) And (P^[4] >= 7) And ((P^[5] And $10) <> 0) And ((DfPcrPid < 0) Or (DfPcrPid = Pid)) Then
    Begin
      DfPcrPid := Pid;
      Pcr := (P^[6] Shl 24) Or (P^[7] Shl 16) Or (P^[8] Shl 8) Or P^[9];
      If DfPcr0 = -1 Then
      Begin
        DfPcr0 := Pcr; DfT0 := MsNow;
      End
      Else
      Begin
        Due := DfT0 + (Pcr - DfPcr0) Div 45;
        If (Due < MsNow - 3000) Or (Due > MsNow + 3000) Then
        Begin
          DfPcr0 := Pcr; DfT0 := MsNow;
        End
        Else If Due > MsNow Then Exit;
      End;
    End;
    RingPush(P);
    DfPos := DfPos + 188;
    Inc(Cnt);
  End;
End;

{ ---- flux du syntoniseur ---- }

Procedure TunerProduce;
Var N, P, H, L : LongInt;
Begin
  If STs <= 0 Then Exit;
  N := CC(FStrRead, STs, LongInt(TsRdBuf), 544768);
  If N < 0 Then
  Begin
    SrcMsg := 'Flux USB : ' + UErr(N);
    Log(SrcMsg);
    PlayKind := pkNone;
    TnStreaming := False;
    If N = -6 Then
    Begin
      TunerReady := False;
      TunerFound := False;
    End;
    Exit;
  End;
  SigBytes := SigBytes + N;
  P := 0;
  While P + 4 <= N Do
  Begin
    H := PLong(LongInt(TsRdBuf) + P)^;
    L := H And $FFFF;
    P := P + 4;
    If (((H Shr 16) And $FF) = 0) And (L > 0) And (P + L <= N) Then TsBytesIn(PBytes(LongInt(TsRdBuf) + P), L)
    Else If ((H Shr 16) And $FF) <> 0 Then Inc(SigErr);
    P := P + ((L + 3) And Not 3);
  End;
End;

Procedure TunerStreamOff;
Begin
  If TnStreaming Then
  Begin
    Dummy := DvStream(False);
    TnStreaming := False;
  End;
End;

{ reglage d'un canal RF du syntoniseur ; rend True si verrouille }
Function TunerTuneRf(M, Rf : LongInt; Wait : LongInt) : Boolean;
Var T0 : LongInt; Qam : Boolean;
Begin
  TunerTuneRf := False;
  SigLock := 0; SigSnr10 := 0; SigQual := 0;
  If Not TunerReady Then Exit;
  TunerStreamOff;
  Qam := M = mdCab;
  If Qam And Not MxQam Then
  Begin
    SrcMsg := MxChip + ' : pas de c'#131'ble (QAM)';
    Exit;
  End;
  If Not MxTune(RfFreq(M, Rf), Qam) Then
  Begin
    SrcMsg := 'R'#130'glage refus'#130' par le d'#130'modulateur';
    Exit;
  End;
  T0 := MsNow;
  Repeat
    Dummy := DosSleep(100);
    If MxStatus(Qam) And (SigLock <> 0) Then
    Begin
      TunerTuneRf := True;
      Exit;
    End;
  Until (MsNow - T0 > Wait) Or (ScanAbort <> 0) Or (SrcQuit <> 0);
End;

Function TunerStart : Boolean;
Begin
  TunerStart := False;
  If Not OpenTsStream Then Exit;
  StgN := 0;
  If DvStream(True) Then
  Begin
    TnStreaming := True;
    TunerStart := True;
  End;
End;

{ ---- canal : choix de la production ---- }

Procedure StopPlay;
Begin
  TunerStreamOff;
  DfClose;
  ToneOn := 0;
  PlayKind := pkNone;
  VidOn := False;
  SigLock := 0; SigSnr10 := 0; SigQual := 0;
End;

Procedure SetTn(M, Rf, Mo, Org, Kd : LongInt);
Begin
  TnMode := M; TnRf := Rf; TnFreq := RfFreq(M, Rf); TnModul := Mo; TnOrigin := Org; TnKind := Kd;
End;

Procedure StartMire(Kd, M, Rf : LongInt);
Begin
  If Kd = dkBars Then
  Begin
    PlayKind := pkBars;
    MireL1 := 'MIRE ' + IStr(Rf) + '.1'; MireL2 := 'NUMERIQUE ATSC - DEMONSTRATION';
    MireNoise := 0; ToneHz := 1000; ToneNoise := 0;
    SigLock := 1; SigSnr10 := 312; SigQual := 100;
  End
  Else
  Begin
    PlayKind := pkNtsc;
    MireL1 := 'CANAL ' + IStr(Rf); MireL2 := 'NTSC ANALOGIQUE - DEMONSTRATION';
    MireNoise := DemoNoise(M, Rf); ToneHz := 1000; ToneNoise := MireNoise;
    SigLock := 1; SigSnr10 := 0; SigQual := 100 - MireNoise;
  End;
  ToneOn := 1;
  MireT := 0;
End;

{ canal 0.1 : une image du feu (scene refaite si la taille a change) }
Procedure FireProduce;
Var B, W, H, Dit, T0 : LongInt;
Begin
  BoxFit(4, 3, W, H);
  Dit := VidDither;
  If (Not FireReady) Or (W Div FoSc <> FoW) Or (H Div FoSc <> FoH) Or (Dit <> FoDither) Then
  Begin
    T0 := MsNow;
    If Not FireReady Then SrcMsg := 'Allumage du feu...';
    FireReady := FoPrepare(W, H, Dit);
    FirePrepMs := MsNow - T0;
    SrcMsg := '';
    If Not FireReady Then
    Begin
      SrcMsg := 'M'#130'moire insuffisante pour le canal 0.1';
      Exit;
    End;
    Log('Canal 0.1 : sc'#138'ne de ' + IStr(W) + ' x ' + IStr(H) + ' pr'#130'par'#130'e en ' + IStr(FirePrepMs) + ' ms');
    FoFpsN := 0; FoFpsT := MsNow; FoLastT := MsNow;
  End;
  B := PickBack;
  If B < 0 Then Exit;
  VMiBuf := B;
  FoFrame(BgrBuf[B], W, H);
  BgrIdx[B] := FoDither <> 0;
  BgrW[B] := W; BgrH[B] := H; BgrA[B] := AspNone;
  VidW := W; VidH := H; VidAsp := 2;
  VFront := B;
  VMiBuf := -1;
  Inc(FrameSeq);
  Inc(VidFrames);
  VidOn := True;
End;

Procedure StartFire;
Begin
  PlayKind := pkFire;
  FoStart;
  SigLock := 1; SigSnr10 := 0; SigQual := 100;
  ToneOn := 2;
  FireT := 0;
End;

{ canal 0.2 : une image de la meteo (taille du cadre, 16 couleurs tramees
  comme le 0.1) ; MeWantMs reveille le fil du reseau }
Procedure WeatherProduce;
Var B, W, H : LongInt;
Begin
  MeWantMs := MsNow;
  If MeWantMs = 0 Then MeWantMs := 1;
  If Not MeAlloc Then
  Begin
    SrcMsg := 'M'#130'moire insuffisante pour le canal 0.2';
    Exit;
  End;
  BoxFit(4, 3, W, H);
  If W > 2048 Then W := 2048;
  If (VidDither <> 0) And Not FoDitOk Then FoInitDither;
  B := PickBack;
  If B < 0 Then Exit;
  VMiBuf := B;
  MeFrame(BgrBuf[B], W, H);
  If VidDither <> 0 Then FoDitherImg(BgrBuf[B], W, H);
  BgrIdx[B] := VidDither <> 0;
  BgrW[B] := W; BgrH[B] := H; BgrA[B] := AspNone;
  VidW := W; VidH := H; VidAsp := 2;
  VFront := B;
  VMiBuf := -1;
  Inc(FrameSeq);
  Inc(VidFrames);
  VidOn := True;
End;

Procedure StartWeather;
Begin
  PlayKind := pkWeather;
  SigLock := 1; SigSnr10 := 0; SigQual := 100;
  MeFirst := 0;                    { la presentatrice reprend au debut }
  MeWantMs := MsNow;
  ToneOn := 3;
  WxT := 0;
End;

Procedure TuneChannel(Const C : TChan);
Var Kd : LongInt; SameMux : Boolean;
Begin
  SameMux := (C.Kind = kdDigital) And ((PlayKind = pkTuner) Or (PlayKind = pkFile)) And (TnOrigin = C.Origin) And
             (TnMode = C.Mode) And (TnRf = C.Rf) And (C.Origin <> orFile);
  PlayCh := C;
  WantProg := C.Prog;
  SrcMsg := '';
  Log('Canal ' + ChNum(C) + ' : RF ' + IStr(C.Rf) + ', programme ' + IStr(C.Prog));
  If SameMux Then
  Begin
    Inc(ProgGen);
    Exit;
  End;
  StopPlay;
  SetTn(C.Mode, C.Rf, C.Modul, C.Origin, C.Kind);
  Inc(TsGen);
  StgN := 0;
  SigDemo := C.Origin = orDemo;
  If (C.Origin = orLocal) And (C.Kind = kdWeather) Then
  Begin
    { canal 0.2 : calcule ici, sans syntoniseur }
    TnFreq := 0;
    StartWeather;
    Exit;
  End;
  If C.Origin = orLocal Then
  Begin
    { canal 0.1 : calcule ici, sans syntoniseur }
    TnFreq := 0;
    StartFire;
    Exit;
  End;
  If C.Origin = orDemo Then
  Begin
    Kd := DemoKind(C.Mode, C.Rf);
    Case Kd Of
      dkFile : If DfOpen(DemoPath, True) Then
               Begin
                 PlayKind := pkFile;
                 SigLock := 1; SigSnr10 := 287; SigQual := 92;
               End
               Else SrcMsg := 'Fichier de d'#130'monstration absent : ' + DemoPath;
      dkBars, dkNtsc : StartMire(Kd, C.Mode, C.Rf);
    Else
      SrcMsg := 'Pas de signal';
    End;
    Exit;
  End;
  { syntoniseur }
  If C.Modul = moNtsc Then
  Begin
    SrcMsg := 'Le NTSC analogique n''est pas capt'#130' par la clef A681B';
    Exit;
  End;
  If Not TunerReady Then
  Begin
    SrcMsg := 'Syntoniseur pas pr'#136't';
    Exit;
  End;
  SrcBusy := True;
  SrcMsg := 'R'#130'glage sur ' + FreqStr(RfFreq(C.Mode, C.Rf)) + '...';
  If TunerTuneRf(C.Mode, C.Rf, 2500) Then
  Begin
    If TunerStart Then
    Begin
      PlayKind := pkTuner;
      SrcMsg := '';
    End
    Else SrcMsg := 'Flux TS : ' + UErr(UsbErr);
  End
  Else If SrcMsg = '' Then SrcMsg := 'Pas de signal';
  Inc(TsGen);
  SrcBusy := False;
End;

{ ---- recherche des canaux / actualisation de l'horaire ---- }

{ horaire des mires de demonstration (12 heures, une emission par heure) }
Procedure SynthGuide(Const C : TChan);
Var H, T0, Id : LongInt; S : String;
Begin
  If C.Kind = kdFire Then
  Begin
    { canal 0.1 : le meme programme en continu, une emission par jour }
    T0 := (NowLocal Div 86400) * 86400;
    For H := -1 To 1 Do
    Begin
      Id := ((T0 Div 86400) + H) Mod 16000;
      PutEv(C.Origin, C.Mode, C.Rf, C.Src, Id, T0 + H * 86400, 86400, 'Feu de chemin'#130'e');
      PutEvDesc(C.Origin, C.Mode, C.Rf, C.Src, Id, 'Des b'#150'ches br'#150'lent doucement dans un foyer de briques : ' +
                'flammes, braises et cr'#130'pitement du bois, sans musique ni parole. En continu, 24 heures sur 24.');
    End;
    Exit;
  End;
  If C.Kind = kdWeather Then
  Begin
    { canal 0.2 : la meteo en continu, une emission par jour }
    T0 := (NowLocal Div 86400) * 86400;
    For H := -1 To 1 Do
    Begin
      Id := ((T0 Div 86400) + H) Mod 16000;
      PutEv(C.Origin, C.Mode, C.Rf, C.Src, Id, T0 + H * 86400, 86400, 'M'#130't'#130'o en continu');
      PutEvDesc(C.Origin, C.Mode, C.Rf, C.Src, Id, 'La pr'#130'sentatrice m'#130't'#130'o pr'#130'sente en boucle les conditions ' +
                'actuelles, les pr'#130'visions, les villes du pays et la carte du monde (donn'#130'es Open-Meteo.com, ' +
                'mises '#133' jour toutes les 20 minutes). En continu, 24 heures sur 24.');
    End;
    Exit;
  End;
  T0 := (NowLocal Div 3600) * 3600;
  For H := -1 To 11 Do
  Begin
    Id := ((T0 Div 3600) + H) Mod 16000;
    If C.Kind = kdBars Then
    Begin
      If Odd(H) Then S := 'Essais techniques' Else S := 'Mire de r'#130'glage num'#130'rique';
    End
    Else
    Begin
      If Odd(H) Then S := 'Programme analogique (mire)' Else S := 'Mire NTSC et tonalit'#130' 1 kHz';
    End;
    PutEv(C.Origin, C.Mode, C.Rf, C.Src, Id, T0 + H * 3600, 3600, S);
    If C.Kind = kdBars Then
      PutEvDesc(C.Origin, C.Mode, C.Rf, C.Src, Id, 'Mire de barres de couleur de la d'#130'monstration de T'#130'l'#130'viseur ' +
                '(aucune clef USB n''est branch'#130'e) : 1 kHz, horloge et barre qui d'#130'file.')
    Else
      PutEvDesc(C.Origin, C.Mode, C.Rf, C.Src, Id, 'Mire NTSC simul'#130'e de la d'#130'monstration : la neige montre ' +
                'la r'#130'ception analogique d''un canal faible.');
  End;
End;

Procedure SynthGuideAll;
Var K : LongInt;
Begin
  For K := 0 To NChans - 1 Do
    If ((Chans[K].Origin = orDemo) And (Chans[K].Kind <> kdDigital)) Or (Chans[K].Origin = orLocal) Then
      SynthGuide(Chans[K]);
End;

Procedure ScanFinish(Msg : String);
Begin
  StopPlay;
  TnScan := False;
  ScanOn := False;
  ScanMsg := Msg;
  Inc(ScanEndSeq);
End;

Procedure ScanBegin(Kind, M : LongInt);
Var K, I : LongInt; Have : Boolean;
Begin
  StopPlay;
  If Kind = 1 Then Log('Recherche des canaux') Else Log('Mise '#133' jour de l''horaire');
  ScanKind := Kind; ScanMode := M; ScanAbort := 0; ScanFoundTot := 0; ScanPhase := 0;
  ScanNRf := 0;
  If Kind = 1 Then
  Begin
    If (CurOrigin = orTuner) And (M = mdAir) Then
    Begin
      ScanOn := True;
      ScanFinish('La clef A681B ne capte pas le NTSC analogique (mode Air)');
      Exit;
    End;
    For K := RfMin(M) To RfMax(M) Do
    Begin
      ScanRfs[ScanNRf] := K;
      Inc(ScanNRf);
    End;
    ChBusy := 1;
    ClearChans(CurOrigin, M);
    ChBusy := 0;
  End
  Else
  Begin
    { horaire : les canaux RF numeriques connus }
    BuildVis;
    For K := 0 To NVis - 1 Do
      If Chans[VisIx[K]].Kind = kdDigital Then
      Begin
        Have := False;
        For I := 0 To ScanNRf - 1 Do If ScanRfs[I] = Chans[VisIx[K]].Rf Then Have := True;
        If Not Have Then
        Begin
          ScanRfs[ScanNRf] := Chans[VisIx[K]].Rf;
          Inc(ScanNRf);
        End;
      End;
  End;
  ScanIx := 0;
  ScanTotal := ScanNRf;
  ScanOn := True;
  TnScan := True;
  ScanMsg := '';
End;

Procedure ScanNext;
Begin
  StopPlay;
  Inc(ScanIx);
  ScanPhase := 0;
End;

Procedure ScanStep;
Var Kd, Wt : LongInt; C : TChan;
Begin
  If ScanAbort <> 0 Then
  Begin
    ScanFinish('Recherche interrompue');
    Exit;
  End;
  If ScanIx >= ScanNRf Then
  Begin
    If ScanKind = 1 Then ScanFinish(IStr(ScanFoundTot) + ' canal(aux) trouv'#130'(s)')
    Else ScanFinish('Horaire actualis'#130);
    Exit;
  End;
  ScanRf := ScanRfs[ScanIx];
  Case ScanPhase Of
    0 : Begin
          SetTn(ScanMode, ScanRf, 0, CurOrigin, kdDigital);
          If ScanMode = mdAnt Then TnModul := moVsb Else If ScanMode = mdCab Then TnModul := moQam Else TnModul := moNtsc;
          ScanFound := 0;
          ScanT0 := MsNow;
          WantProg := 0;
          If CurOrigin = orDemo Then
          Begin
            Kd := DemoKind(ScanMode, ScanRf);
            If (Kd = dkFile) And DfOpen(DemoPath, True) Then
            Begin
              Inc(TsGen);
              PlayKind := pkFile;
              SigLock := 1; SigSnr10 := 287; SigQual := 92;
              ScanPhase := 2;
            End
            Else If ((Kd = dkBars) Or (Kd = dkNtsc)) And (ScanKind = 1) Then
            Begin
              FillChar(C, SizeOf(C), 0);
              C.Origin := orDemo; C.Mode := ScanMode; C.Rf := ScanRf; C.Freq := RfFreq(ScanMode, ScanRf);
              C.Prog := 1; C.Src := 1;
              If Kd = dkBars Then
              Begin
                C.Kind := kdBars; C.Modul := moVsb; C.Vct := 1; C.Major := ScanRf; C.Minor := 1; C.Svc := 2;
                C.Name := 'MIRE-HD'; C.Long := 'Mire num'#130'rique (d'#130'monstration)';
              End
              Else
              Begin
                C.Kind := kdAnalog; C.Modul := moNtsc; C.Major := ScanRf; C.Minor := 0; C.Svc := 1;
                C.Name := 'NTSC-' + IStr(ScanRf); C.Long := 'Mire analogique (d'#130'monstration)';
                If ScanMode = mdCab Then C.Kind := kdAnalog;
              End;
              ChBusy := 1;
              Dummy := PutChan(C);
              ChBusy := 0;
              SynthGuide(C);
              Inc(ScanFoundTot);
              StartMire(Kd, ScanMode, ScanRf);
              ScanPhase := 3;
            End
            Else ScanPhase := 4;
          End
          Else
          Begin
            { syntoniseur }
            SrcBusy := True;
            If TunerTuneRf(ScanMode, ScanRf, 2500) And TunerStart Then
            Begin
              Inc(TsGen);
              PlayKind := pkTuner;
              ScanPhase := 2;
              ScanT0 := MsNow;
            End
            Else ScanNext;
            SrcBusy := False;
          End;
        End;
    2 : Begin
          If ScanKind = 1 Then
          Begin
            If CurOrigin = orDemo Then Wt := 8000 Else Wt := 6000;
            If ((RfDoneGen = TsGen) And RfCommitted) Or (MsNow - ScanT0 > Wt) Then
            Begin
              ScanFoundTot := ScanFoundTot + ScanFound;
              ScanNext;
            End;
          End
          Else
          Begin
            If CurOrigin = orDemo Then Wt := 3000 Else Wt := 8000;
            If MsNow - ScanT0 > Wt Then ScanNext;
          End;
        End;
    3 : If MsNow - ScanT0 > 600 Then ScanNext;
    4 : If MsNow - ScanT0 > 25 Then ScanNext;
  End;
End;

{ ---- requetes de la fenetre ---- }

Procedure TunerBringUp;
Begin
  SrcBusy := True;
  TunerReady := False;
  SrcMsg := 'Initialisation du syntoniseur...';
  Log('Cl'#130' ' + TunerModel + ' (' + HexN(TnVid, 4) + ':' + HexN(TnPid, 4) + ') sur ' + HostName(TnHost) +
      ', ' + SpeedName(TnSpeed));
  If (TnHost <> 3) And (TnHost <> 4) Then
  Begin
    TunerMsg := 'La cl'#130' est sur un contr'#147'leur ' + HostName(TnHost) + ' : il faut l''EHCI ou le xHCI';
    Log(TunerMsg);
  End
  Else If Not FindEndpoints(TnHdl) Then
  Begin
    TunerMsg := 'Points du pont DVBSky introuvables';
    Log(TunerMsg);
  End
  Else If Not OpenStreams Then TunerMsg := 'Ouverture des flux USB impossible'
  Else If Not MxInit Then
  Begin
    If FwState < 3 Then TunerMsg := 'Micrologiciel MxL692 absent : voir Aide -> Syntoniseurs'
    Else TunerMsg := 'Initialisation de la MxL692 impossible';
  End
  Else
  Begin
    TunerReady := True;
    TunerMsg := TunerModel + ' pr'#136't (' + MxChip + ', micrologiciel ' + MxFw + ')';
  End;
  SrcMsg := '';
  SrcBusy := False;
End;

Procedure HandleReq;
Begin
  Case Rq.Kind Of
    rqTune : If Not ScanOn Then TuneChannel(Rq.Ch);
    rqFile : Begin
               If ScanOn Then ScanFinish('');
               StopPlay;
               FillChar(PlayCh, SizeOf(PlayCh), 0);
               PlayCh.Origin := orFile; PlayCh.Kind := kdDigital;
               SetTn(CurMode, 0, 0, orFile, kdDigital);
               WantProg := 0;
               Inc(TsGen);
               If DfOpen(Rq.Path, False) Then
               Begin
                 PlayKind := pkFile;
                 SigLock := 1; SigSnr10 := 0; SigQual := 100;
                 SrcMsg := '';
               End
               Else SrcMsg := 'Ouverture impossible : ' + Rq.Path;
             End;
    rqScan : ScanBegin(1, Rq.Arg);
    rqGuide : ScanBegin(2, Rq.Arg);
    rqStop : Begin
               If ScanOn Then ScanFinish('');
               StopPlay;
               Inc(TsGen);
             End;
    rqSource : Begin
                 StopPlay;
                 If (Rq.Arg = skTuner) And TunerFound And Not TunerReady Then TunerBringUp;
               End;
    rqCancel : If ScanOn Then ScanAbort := 1;
  End;
End;

Function SrcThread(Arg : LongInt) : LongInt;
Var Did : Boolean;
Begin
  SrcThread := 0;
  Dummy := KrnTaskCtl(37, 1, 0, 0);
  FpuQuiet;
  While SrcQuit = 0 Do
  Begin
    While RqR < RqW Do
    Begin
      Rq := RqQ[RqR Mod 16];
      Inc(RqR);
      { plusieurs changements de canal en file : seul le dernier compte }
      If (Rq.Kind = rqTune) And (RqR < RqW) And (RqQ[RqR Mod 16].Kind = rqTune) Then Continue;
      HandleReq;
    End;
    If ScanOn Then ScanStep;
    Did := False;
    Case PlayKind Of
      pkTuner : Begin
                  TunerProduce;
                  If MsNow - LastStatT > 1000 Then
                  Begin
                    LastStatT := MsNow;
                    Dummy := MxStatus(TnMode = mdCab);
                  End;
                  Dummy := DosSleep(2);
                  Did := True;
                End;
      pkFile : Begin
                 DfProduce;
                 Dummy := DosSleep(4);
                 Did := True;
               End;
      pkFire : Begin
                 If MsNow - FireT >= FireMs Then
                 Begin
                   FireT := MsNow;
                   FireProduce;
                 End;
                 Dummy := DosSleep(2);
                 Did := True;
               End;
      pkWeather : Begin
                    If MsNow - WxT >= WxMs Then
                    Begin
                      WxT := MsNow;
                      WeatherProduce;
                    End;
                    Dummy := DosSleep(2);
                    Did := True;
                  End;
      pkBars, pkNtsc : Begin
                         If MsNow - MireT >= 100 Then
                         Begin
                           MireT := MsNow;
                           Inc(MireTick);
                           If PlayKind = pkBars Then MireFrame(dkBars, 0, TnRf, MireTick, MireL1, MireL2)
                           Else MireFrame(dkNtsc, MireNoise, TnRf, MireTick, MireL1, MireL2);
                         End;
                         Dummy := DosSleep(10);
                         Did := True;
                       End;
    End;
    If Not Did Then Dummy := DosSleep(15);
  End;
  StopPlay;
  SrcDone := 1;
End;

{ ==================================================================== }
{ Fenetre : etat de l'interface                                         }
{ ==================================================================== }

Var
  View, InDlg : LongInt;
  TimerOn, Dirty : Boolean;
  LastVX, LastVY, LastVW, LastVH : LongInt;
  ListSel, ListTop : LongInt;
  GRow, GTop, GT0, GSelEv : LongInt;
  RecSel : LongInt;
  NumEntry : String[12];
  NumT : LongInt;
  LastRender, LastSec, LastGuideSave, GuideSaved, LastScanEnd, LastChanSeq, LastSynth : LongInt;
  ModeCh : Array[0..2] Of LongInt;
  { fichiers de C:\TV }
  FlName : Array[0..MaxFiles - 1] Of String[12];
  FlSize, FlDate : Array[0..MaxFiles - 1] Of LongInt;
  NFl : LongInt;
  ActiveProg : LongInt;
  AutoScanDone : Array[0..2] Of Boolean;
  ScanFromUi : Boolean;

Procedure Post(Kind, Arg : LongInt);
Var K : LongInt;
Begin
  If RqW - RqR >= 15 Then Exit;
  K := RqW Mod 16;
  RqQ[K].Kind := Kind; RqQ[K].Arg := Arg;
  RqQ[K].Path := '';
  Inc(RqW);
End;

Procedure PostTune(Ix : LongInt);
Var K : LongInt;
Begin
  If RqW - RqR >= 15 Then Exit;
  K := RqW Mod 16;
  RqQ[K].Kind := rqTune; RqQ[K].Arg := Ix; RqQ[K].Ch := Chans[Ix]; RqQ[K].Path := '';
  Inc(RqW);
End;

Procedure PostFile(S : String);
Var K : LongInt;
Begin
  If RqW - RqR >= 15 Then Exit;
  K := RqW Mod 16;
  RqQ[K].Kind := rqFile; RqQ[K].Arg := 0; RqQ[K].Path := S;
  Inc(RqW);
End;

{ ==================================================================== }
{ Dessin dans l'image en memoire                                        }
{ ==================================================================== }

Procedure InitBmi;
Var I, A : LongInt;
Begin
  FillChar(Bmi, SizeOf(Bmi), 0);
  WrL(LongInt(@Bmi), 16);
  WrL(LongInt(@Bmi) + 4, BW);
  WrL(LongInt(@Bmi) + 8, BH);
  Bmi[12] := 1; Bmi[13] := 0;
  Bmi[14] := 8; Bmi[15] := 0;
  For I := 0 To 15 Do
  Begin
    A := 16 + I * 4;
    Bmi[A] := VgaRgb[I] And 255;
    Bmi[A + 1] := (VgaRgb[I] Shr 8) And 255;
    Bmi[A + 2] := (VgaRgb[I] Shr 16) And 255;
  End;
End;

{ mise en page pour une zone cliente de W x H : fenetre (au moins
  632 x 420 ; plus grande, le cadre de l'image et les boutons suivent) ou
  plein ecran (l'image seule) }
Procedure Layout(W, H : LongInt);
Var LW, LH : LongInt;
Begin
  If W < 1 Then W := 1;
  If H < 1 Then H := 1;
  CW := W; CH := H;
  If FullScr Then
  Begin
    LW := W; LH := H;
  End
  Else
  Begin
    LW := W; LH := H;
    If LW < CW0 Then LW := CW0;
    If LH < CH0 Then LH := CH0;
  End;
  BW := (LW + 3) And Not 3; BH := LH;
  If BW * BH > FbMax Then
  Begin
    { ecran agrandi depuis le depart : on garde la taille de l'image en memoire }
    BW := CW0; BH := CH0; LW := CW0; LH := CH0;
  End;
  If FullScr Then
  Begin
    VX := 0; VY := 0; VW := LW; VH := LH;
    PX1 := LW; PX2 := LW; BtnY := LH + 40; StatY := LH;
  End
  Else
  Begin
    VX := 6; VY := 32;
    PX2 := LW - 6; PX1 := PX2 - 166;
    VW := PX1 - 6 - VX; VH := LH - 84;
    BtnY := LH - 48; StatY := LH - 20;
  End;
  VidBoxW := VW; VidBoxH := VH;
  InitBmi;
  PrevOk := False;
  LastVW := 0;
End;

Procedure LoadFont;
Var P, K : LongInt; Inf : Array[0..15] Of Byte;
Begin
  FontH := 0;
  For K := 0 To 15 Do Inf[K] := 0;
  Inf[0] := 14; Inf[2] := 1;
  If VioGetFont(LongInt(@Inf), 0) <> 0 Then Exit;
  P := RdL(LongInt(@Inf) + 8);
  K := Inf[6] Or (Inf[7] Shl 8);
  If (P = 0) Or (K < 8) Or (K > 16) Then Exit;
  FontH := K;
  For K := 0 To 256 * FontH - 1 Do Font[K] := PBytes(P)^[K];
End;

Procedure Pix(X, Y, C : LongInt);
Begin
  If (X >= 0) And (X < BW) And (Y >= 0) And (Y < BH) Then Fb^[(BH - 1 - Y) * BW + X] := C;
End;

Procedure Box(X1, Y1, X2, Y2, C : LongInt);
Var Y, B : LongInt;
Begin
  If X1 < 0 Then X1 := 0;
  If Y1 < 0 Then Y1 := 0;
  If X2 > BW - 1 Then X2 := BW - 1;
  If Y2 > BH - 1 Then Y2 := BH - 1;
  If X2 < X1 Then Exit;
  For Y := Y1 To Y2 Do
  Begin
    B := (BH - 1 - Y) * BW;
    FillChar(Fb^[B + X1], X2 - X1 + 1, C);
  End;
End;

Procedure HLine(X1, X2, Y, C : LongInt);
Begin
  Box(X1, Y, X2, Y, C);
End;

Procedure VLine(X, Y1, Y2, C : LongInt);
Begin
  Box(X, Y1, X, Y2, C);
End;

Procedure Edge(X1, Y1, X2, Y2, CL, CD : LongInt);
Begin
  HLine(X1, X2, Y1, CL); VLine(X1, Y1, Y2, CL);
  HLine(X1, X2, Y2, CD); VLine(X2, Y1, Y2, CD);
End;

Procedure Frame(X1, Y1, X2, Y2, C : LongInt);
Begin
  Edge(X1, Y1, X2, Y2, C, C);
End;

Procedure Raised(X1, Y1, X2, Y2 : LongInt);
Begin
  Edge(X1, Y1, X2, Y2, cWhite, cBlack);
  Edge(X1 + 1, Y1 + 1, X2 - 1, Y2 - 1, cGray, cDGray);
End;

Procedure Sunken(X1, Y1, X2, Y2 : LongInt);
Begin
  Edge(X1, Y1, X2, Y2, cDGray, cWhite);
End;

Procedure Txt(X, Y : LongInt; S : String; C : LongInt);
Var I, R, K, B, Y0 : LongInt;
Begin
  If FontH = 0 Then Exit;
  Y0 := Y + (16 - FontH) Div 2;
  For I := 1 To Length(S) Do
  Begin
    If X + (I - 1) * 8 >= BW Then Exit;
    If S[I] <> ' ' Then
      For R := 0 To FontH - 1 Do
      Begin
        B := Font[Ord(S[I]) * FontH + R];
        If B <> 0 Then
          For K := 0 To 7 Do
            If (B And ($80 Shr K)) <> 0 Then Pix(X + (I - 1) * 8 + K, Y0 + R, C);
      End;
  End;
End;

{ texte agrandi deux fois }
Procedure Txt2(X, Y : LongInt; S : String; C : LongInt);
Var I, R, K, B : LongInt;
Begin
  If FontH = 0 Then Exit;
  For I := 1 To Length(S) Do
    If S[I] <> ' ' Then
      For R := 0 To FontH - 1 Do
      Begin
        B := Font[Ord(S[I]) * FontH + R];
        If B <> 0 Then
          For K := 0 To 7 Do
            If (B And ($80 Shr K)) <> 0 Then Box(X + ((I - 1) * 8 + K) * 2, Y + R * 2, X + ((I - 1) * 8 + K) * 2 + 1, Y + R * 2 + 1, C);
      End;
End;

Procedure TxtC(CX, Y : LongInt; S : String; C : LongInt);
Begin
  Txt(CX - Length(S) * 4, Y, S, C);
End;

Procedure TxtR(XR, Y : LongInt; S : String; C : LongInt);
Begin
  Txt(XR - Length(S) * 8, Y, S, C);
End;

Procedure Group(X1, Y1, X2, Y2 : LongInt; T : String);
Begin
  Frame(X1, Y1 + 8, X2 - 1, Y2 - 1, cDGray);
  Frame(X1 + 1, Y1 + 9, X2, Y2, cWhite);
  If T <> '' Then
  Begin
    Box(X1 + 6, Y1, X1 + 10 + Length(T) * 8, Y1 + 15, cGray);
    Txt(X1 + 8, Y1, T, cDBlue);
  End;
End;

Procedure Button(X1, Y1, X2, Y2 : LongInt; S : String; On : Boolean);
Begin
  Box(X1, Y1, X2, Y2, cGray);
  If On Then
  Begin
    Edge(X1, Y1, X2, Y2, cBlack, cWhite);
    Edge(X1 + 1, Y1 + 1, X2 - 1, Y2 - 1, cDGray, cGray);
    TxtC((X1 + X2) Div 2 + 1, (Y1 + Y2) Div 2 - 7, S, cBlack);
  End
  Else
  Begin
    Raised(X1, Y1, X2, Y2);
    TxtC((X1 + X2) Div 2, (Y1 + Y2) Div 2 - 8, S, cBlack);
  End;
End;

Procedure Bar(X1, Y1, X2, Y2, Pct, C : LongInt);
Var W : LongInt;
Begin
  Sunken(X1, Y1, X2, Y2);
  Box(X1 + 1, Y1 + 1, X2 - 1, Y2 - 1, cWhite);
  If Pct < 0 Then Pct := 0;
  If Pct > 100 Then Pct := 100;
  W := (X2 - X1 - 2) * Pct Div 100;
  If W > 0 Then Box(X1 + 1, Y1 + 1, X1 + W, Y2 - 1, C);
End;

{ ==================================================================== }
{ Textes communs                                                        }
{ ==================================================================== }

Function CurChOk : Boolean;
Begin
  CurChOk := (CurCh >= 0) And (CurCh < NChans) And (PlayCh.Origin <> orFile);
End;

Function ProgTitleAt(Ci, T : LongInt) : String;
Var E : LongInt;
Begin
  E := EvAt(Ci, T);
  If E >= 0 Then ProgTitleAt := Evs[E].Title Else ProgTitleAt := '';
End;

Function SizeStr(N : LongInt) : String;
Begin
  If N >= 10485760 Then SizeStr := IStr(N Div 1048576) + ' Mo'
  Else If N >= 1048576 Then SizeStr := IStr(N Div 1048576) + ',' + IStr((N Mod 1048576) * 10 Div 1048576) + ' Mo'
  Else SizeStr := IStr((N + 1023) Div 1024) + ' Ko';
End;

Function DurStr(S : LongInt) : String;
Begin
  If S < 0 Then S := 0;
  If S >= 3600 Then DurStr := IStr(S Div 3600) + ' h ' + I2((S Div 60) Mod 60)
  Else DurStr := IStr(S Div 60) + ' min';
End;

Function SrcName : String;
Begin
  If PlayCh.Origin = orFile Then SrcName := 'Fichier'
  Else If (PlayCh.Origin = orLocal) And (PlayCh.Kind = kdWeather) Then SrcName := 'Local (M'#130't'#130'o)'
  Else If PlayCh.Origin = orLocal Then SrcName := 'Local (Feu)'
  Else If CurOrigin = orDemo Then SrcName := ModeName[CurMode] + ' (d'#130'mo)'
  Else SrcName := ModeName[CurMode];
End;

{ coupe un texte en lignes de N caracteres }
Function WrapPart(Const S : String; N, Line : LongInt) : String;
Var P, K, L, Cut0 : LongInt; R : String;
Begin
  P := 1; L := 0; R := '';
  While P <= Length(S) Do
  Begin
    Cut0 := Length(S) - P + 1;
    If Cut0 > N Then
    Begin
      Cut0 := N;
      K := P + N;
      While (K > P) And (S[K] <> ' ') Do Dec(K);
      If K > P Then Cut0 := K - P;
    End;
    If L = Line Then
    Begin
      R := Copy(S, P, Cut0);
      While (Length(R) > 0) And (R[1] = ' ') Do Delete(R, 1, 1);
      WrapPart := R;
      Exit;
    End;
    P := P + Cut0;
    While (P <= Length(S)) And (S[P] = ' ') Do Inc(P);
    Inc(L);
  End;
  WrapPart := '';
End;

{ ==================================================================== }
{ Les vues                                                              }
{ ==================================================================== }

Var
  TabX : Array[0..NViews] Of LongInt;

Procedure DrawTabs;
Var K, X, W : LongInt;
Begin
  X := 4;
  For K := 0 To NViews - 1 Do
  Begin
    W := Length(ViewName[K]) * 8 + 16;
    TabX[K] := X;
    If K = View Then
    Begin
      Box(X, 2, X + W, TopH, cGray);
      HLine(X, X + W, 2, cWhite); VLine(X, 2, TopH, cWhite);
      VLine(X + W, 2, TopH - 1, cBlack); VLine(X + W - 1, 3, TopH - 1, cDGray);
      Txt(X + 8, 6, ViewName[K], cBlack);
    End
    Else
    Begin
      Box(X + 1, 5, X + W - 1, TopH - 1, cGray);
      HLine(X + 1, X + W - 1, 5, cWhite); VLine(X + 1, 5, TopH - 2, cWhite);
      VLine(X + W - 1, 5, TopH - 2, cDGray);
      Txt(X + 8, 8, ViewName[K], cDGray);
    End;
    X := X + W + 2;
  End;
  TabX[NViews] := X;
  HLine(0, BW - 1, TopH, cWhite);
  If View >= 0 Then Box(TabX[View] + 1, TopH, TabX[View] + Length(ViewName[View]) * 8 + 15, TopH, cGray);
  { bandeau DEMONSTRATION }
  If SigDemo Or (CurOrigin = orDemo) Then
  Begin
    Box(BW - 122, 5, BW - 5, TopH - 4, cYellow);
    Frame(BW - 122, 5, BW - 5, TopH - 4, cBrown);
    TxtC(BW - 63, 6, 'D'#144'MONSTRATION', cDRed);
  End;
End;

Function VideoMsg : String;
Begin
  If ScanOn Then
  Begin
    If ScanKind = 1 Then VideoMsg := 'Recherche des canaux...' Else VideoMsg := 'Actualisation de l''horaire...';
  End
  Else If SrcBusy And (SrcMsg <> '') Then VideoMsg := SrcMsg
  Else If SrcMsg <> '' Then VideoMsg := SrcMsg
  Else If VidCodecMsg <> '' Then VideoMsg := VidCodecMsg
  Else If (PlayKind = pkNone) And (NVis = 0) Then VideoMsg := 'Aucun canal : Canal -> Rechercher (F5)'
  Else If PlayKind = pkNone Then VideoMsg := 'Pas de signal'
  Else If (VPidC = 0) And (APidC > 0) Then VideoMsg := 'Radio (son seulement)'
  Else VideoMsg := 'Attente de l''image...';
End;

Function ShowVideo : Boolean;
Begin
  ShowVideo := VidOn And (PlayKind <> pkNone) And Not ScanOn And (BgrBuf[VFront] <> Nil) And (BgrW[VFront] > 0);
End;

{ boutons de la vue Television : 5 sur la largeur (6 .. PX2) }
Function BtnX1(K : LongInt) : LongInt;
Begin
  BtnX1 := 6 + K * (PX2 - 6 + 4) Div 5;
End;

Function BtnX2(K : LongInt) : LongInt;
Begin
  If K = 4 Then BtnX2 := PX2 Else BtnX2 := BtnX1(K + 1) - 4;
End;

Procedure ViewTv;
Var S, T : String; E, N, Y, Pc, X, Ci : LongInt; Now0 : LongInt;
Begin
  Sunken(VX - 2, VY - 2, VX + VW + 1, VY + VH + 1);
  Frame(VX - 1, VY - 1, VX + VW, VY + VH, cBlack);
  Box(VX, VY, VX + VW - 1, VY + VH - 1, cBlack);
  If Not ShowVideo Then
  Begin
    S := VideoMsg;
    TxtC(VX + VW Div 2, VY + VH Div 2 - 24, Cut(S, 54), cWhite);
    If ScanOn And (ScanTotal > 0) Then
    Begin
      T := ModeName[ScanMode] + ' : canal RF ' + IStr(ScanRf) + '  (' + FreqStr(RfFreq(ScanMode, ScanRf)) + ')';
      TxtC(VX + VW Div 2, VY + VH Div 2, T, cYellow);
      Bar(VX + 64, VY + VH Div 2 + 24, VX + VW - 64, VY + VH Div 2 + 36, ScanIx * 100 Div ScanTotal, cBlue);
      If ScanKind = 1 Then TxtC(VX + VW Div 2, VY + VH Div 2 + 44, IStr(ScanFoundTot + ScanFound) + ' canal(aux) trouv'#130'(s)', cWhite);
    End
    Else If (CurOrigin = orTuner) And Not TunerReady Then
      TxtC(VX + VW Div 2, VY + VH Div 2, Cut(TunerMsg, 54), cYellow);
  End;
  { panneau de droite }
  Box(PX1, VY - 2, PX2, VY + VH + 1, cGray);
  Group(PX1, VY - 4, PX2, VY + 74, 'Canal');
  Ci := -1;
  If CurChOk Then Ci := CurCh;
  If PlayCh.Origin = orFile Then
  Begin
    Txt2(PX1 + 10, VY + 14, 'TS', cDBlue);
    If CurProgName <> '' Then Txt(PX1 + 80, VY + 22, Cut(CurProgName, 9), cBlack);
    Txt(PX1 + 8, VY + 50, Cut(DfName, 20), cDGray);
  End
  Else If Ci >= 0 Then
  Begin
    S := ChNum(Chans[Ci]);
    Txt2(PX1 + 10, VY + 14, S, cDBlue);
    Txt(PX1 + 18 + Length(S) * 16, VY + 22, Cut(Chans[Ci].Name, 18 - Length(S) * 2), cBlack);
    Txt(PX1 + 8, VY + 50, Cut(Chans[Ci].Long, 20), cDGray);
  End
  Else Txt(PX1 + 8, VY + 22, '(aucun canal)', cDGray);
  { emission }
  Group(PX1, VY + 78, PX2, VY + 178, #144'mission');
  Now0 := NowLocal;
  E := -1;
  If Ci >= 0 Then E := EvAt(Ci, Now0);
  If E >= 0 Then
  Begin
    Txt(PX1 + 8, VY + 96, Cut(WrapPart(Evs[E].Title, 19, 0), 19), cBlack);
    Txt(PX1 + 8, VY + 112, Cut(WrapPart(Evs[E].Title, 19, 1), 19), cBlack);
    If Evs[E].Dur >= 86400 Then Txt(PX1 + 8, VY + 130, 'En continu, 24 h', cDGray)
    Else Txt(PX1 + 8, VY + 130, HM(Evs[E].Start) + ' - ' + HM(Evs[E].Start + Evs[E].Dur), cDGray);
    If Evs[E].Dur > 0 Then Pc := (Now0 - Evs[E].Start) * 100 Div Evs[E].Dur Else Pc := 0;
    Bar(PX1 + 8, VY + 148, PX2 - 8, VY + 154, Pc, cDBlue);
  End
  Else Txt(PX1 + 8, VY + 96, '(pas d''horaire)', cDGray);
  N := -1;
  If Ci >= 0 Then N := EvNext(Ci, Now0);
  If N >= 0 Then Txt(PX1 + 8, VY + 158, Cut(HM(Evs[N].Start) + ' ' + Evs[N].Title, 19), cDBlue);
  { signal }
  Group(PX1, VY + 182, PX2, VY + 282, 'Signal');
  Y := VY + 198;
  Txt(PX1 + 8, Y, Cut(SrcName, 19), cBlack);
  If PlayKind = pkFire Then
  Begin
    Txt(PX1 + 8, Y + 16, 'Canal local', cBlack);
    If FoFps > 0 Then Txt(PX1 + 8, Y + 32, Dec10(FoFps) + ' images/s', cDGray)
    Else Txt(PX1 + 8, Y + 32, 'Calcul en direct', cDGray);
  End
  Else If PlayKind = pkWeather Then
  Begin
    If MeBusy Then Txt(PX1 + 8, Y + 16, 'Open-Meteo...', cBlack)
    Else If MeOkN > 0 Then Txt(PX1 + 8, Y + 16, 'Open-Meteo ' + HM(MeD.UpdT), cBlack)
    Else If MeState = 2 Then Txt(PX1 + 8, Y + 16, 'Pas de donn'#130'es', cRed)
    Else Txt(PX1 + 8, Y + 16, 'Canal local', cBlack);
    If MeFps > 0 Then Txt(PX1 + 8, Y + 32, Dec10(MeFps) + ' images/s', cDGray)
    Else Txt(PX1 + 8, Y + 32, 'Calcul en direct', cDGray);
  End
  Else If (PlayCh.Origin <> orFile) And (TnRf > 0) Then
  Begin
    Txt(PX1 + 8, Y + 16, 'RF ' + IStr(TnRf) + ' ' + FreqStr(TnFreq), cBlack);
    Txt(PX1 + 8, Y + 32, ModulName(TnModul), cDGray);
  End;
  Bar(PX1 + 8, Y + 52, PX2 - 8, Y + 62, SigQual, cGreen);
  If SigLock <> 0 Then
  Begin
    If SigSnr10 > 0 Then S := 'SNR ' + Dec10(SigSnr10) + ' dB' Else S := 'Qualit'#130' ' + IStr(SigQual) + ' %';
    Txt(PX1 + 8, Y + 66, S, cDGreen);
  End
  Else If PlayKind <> pkNone Then Txt(PX1 + 8, Y + 66, 'Pas verrouill'#130, cRed)
  Else Txt(PX1 + 8, Y + 66, 'Pas de signal', cDGray);
  { enregistrement }
  Group(PX1, VY + 286, PX2, VY + VH + 1, 'Enregistrement');
  If RecOn Then
  Begin
    Box(PX1 + 10, VY + 306, PX1 + 19, VY + 315, cRed);
    X := NowLocal - RecT0;
    Txt(PX1 + 26, VY + 302, 'REC ' + I2(X Div 60) + ':' + I2(X Mod 60), cRed);
    Txt(PX1 + 8, VY + 318, Cut(Copy(RecName, 7, 12) + ' ' + SizeStr(RecBytes + RecN), 19), cBlack);
  End
  Else Txt(PX1 + 8, VY + 304, 'Aucun', cDGray);
  { boutons (repartis sur la largeur de la fenetre) }
  Button(BtnX1(0), BtnY, BtnX2(0), BtnY + 22, '< Canal -', False);
  Button(BtnX1(1), BtnY, BtnX2(1), BtnY + 22, 'Canal + >', False);
  If ScanOn Then Button(BtnX1(2), BtnY, BtnX2(2), BtnY + 22, 'Arr'#136'ter', False)
  Else Button(BtnX1(2), BtnY, BtnX2(2), BtnY + 22, 'Rechercher', False);
  If RecOn Then Button(BtnX1(3), BtnY, BtnX2(3), BtnY + 22, 'Arr'#136'ter REC', False)
  Else Button(BtnX1(3), BtnY, BtnX2(3), BtnY + 22, 'Enregistrer', False);
  Button(BtnX1(4), BtnY, BtnX2(4), BtnY + 22, 'Horaire', False);
End;

Const
  LRow0 = 62; LRowH = 16;

Function ListRows : LongInt;
Begin
  ListRows := (StatY - 8 - LRow0) Div LRowH;
End;

Procedure ViewChannels;
Var K, I, Y, R, Fg : LongInt; S : String; C : TChan;
Begin
  Group(4, 28, BW - 4, StatY - 4, 'Canaux - ' + ModeLong[CurMode]);
  Box(10, 46, BW - 10, 61, cDGray);
  Txt(12, 46, 'Canal  Nom      Nom long                RF  Fr'#130'quence  Modul. Prog.', cWhite);
  R := ListRows;
  If ListSel >= NVis Then ListSel := NVis - 1;
  If ListSel < 0 Then ListSel := 0;
  If ListSel < ListTop Then ListTop := ListSel;
  If ListSel >= ListTop + R Then ListTop := ListSel - R + 1;
  If ListTop < 0 Then ListTop := 0;
  If NVis = 0 Then
  Begin
    Txt(16, LRow0 + 8, 'Aucun canal dans ce mode. Canal -> Rechercher les canaux (F5).', cDGray);
    Exit;
  End;
  For K := 0 To R - 1 Do
  Begin
    I := ListTop + K;
    If I >= NVis Then Break;
    C := Chans[VisIx[I]];
    Y := LRow0 + K * LRowH;
    Fg := cBlack;
    If I = ListSel Then
    Begin
      Box(10, Y, BW - 10, Y + LRowH - 1, cDBlue);
      Fg := cWhite;
    End;
    If VisIx[I] = CurCh Then S := '>' Else S := ' ';
    If (C.Kind = kdFire) Or (C.Kind = kdWeather) Then
      S := S + RPad(ChNum(C), 6) + RPad(C.Name, 9) + RPad(Cut(C.Long, 22), 23) + '  -' + ' ' + LPad('local', 11) + ' '
    Else
      S := S + RPad(ChNum(C), 6) + RPad(C.Name, 9) + RPad(Cut(C.Long, 22), 23) + LPad(IStr(C.Rf), 3) + ' ' +
           LPad(FreqStr(C.Freq), 11) + ' ';
    If (C.Kind = kdFire) Or (C.Kind = kdWeather) Then
      S := S + 'Local  -'
    Else If C.Kind = kdAnalog Then S := S + 'NTSC   -'
    Else S := S + RPad(ModulName(C.Modul), 7) + IStr(C.Prog);
    Txt(12, Y, S, Fg);
  End;
  Txt(12, StatY - 22, IStr(NVis) + ' canal(aux). Entr'#130'e ou double clic : regarder.', cDGray);
End;

{ ---- grille horaire ---- }

Const
  GX0 = 124; GX1 = 622; GRow0 = 64; GRowH = 20; GRows = 11; GSpan = 10800;

Function GX(T : LongInt) : LongInt;
Begin
  GX := GX0 + (T - GT0) * (GX1 - GX0) Div GSpan;
End;

Procedure ViewGuide;
Var K, I, Y, Ci, X1, X2, E, Now0, T, Fg, Bg, Any : LongInt; S : String;
Begin
  Group(4, 28, BW - 4, 290, 'Horaire - ' + DateStr(GT0));
  If GT0 = 0 Then GT0 := (NowLocal Div 1800) * 1800;
  { echelle }
  Box(8, 46, BW - 8, 61, cDGray);
  Txt(12, 46, 'Canal', cWhite);
  For K := 0 To 5 Do Txt(GX(GT0 + K * 1800) + 2, 46, HM(GT0 + K * 1800), cWhite);
  If GRow >= NVis Then GRow := NVis - 1;
  If GRow < 0 Then GRow := 0;
  If GRow < GTop Then GTop := GRow;
  If GRow >= GTop + GRows Then GTop := GRow - GRows + 1;
  Now0 := NowLocal;
  Any := 0;
  For K := 0 To GRows - 1 Do
  Begin
    I := GTop + K;
    If I >= NVis Then Break;
    Ci := VisIx[I];
    Y := GRow0 + K * GRowH;
    If I = GRow Then Box(8, Y, GX0 - 3, Y + GRowH - 2, cDBlue);
    If I = GRow Then Fg := cWhite Else Fg := cBlack;
    Txt(10, Y + 1, Cut(RPad(ChNum(Chans[Ci]), 6) + Chans[Ci].Name, 14), Fg);
    Box(GX0, Y, GX1, Y + GRowH - 2, cWhite);
    For E := 0 To NEvs - 1 Do
      If (Evs[E].Used <> 0) And (Evs[E].Src = Chans[Ci].Src) And (Evs[E].Rf = Chans[Ci].Rf) And
         (Evs[E].Mode = Chans[Ci].Mode) And (Evs[E].Origin = Chans[Ci].Origin) And
         (Evs[E].Start < GT0 + GSpan) And (Evs[E].Start + Evs[E].Dur > GT0) Then
      Begin
        Inc(Any);
        X1 := GX(Evs[E].Start); X2 := GX(Evs[E].Start + Evs[E].Dur) - 1;
        If X1 < GX0 Then X1 := GX0;
        If X2 > GX1 Then X2 := GX1;
        If E = GSelEv Then Bg := cDBlue
        Else If (Evs[E].Start <= Now0) And (Evs[E].Start + Evs[E].Dur > Now0) Then Bg := cCyan
        Else Bg := cGray;
        Box(X1, Y, X2, Y + GRowH - 2, Bg);
        Frame(X1, Y, X2, Y + GRowH - 2, cDGray);
        If E = GSelEv Then Fg := cWhite Else Fg := cBlack;
        If X2 - X1 > 12 Then Txt(X1 + 3, Y + 1, Cut(Evs[E].Title, (X2 - X1 - 4) Div 8), Fg);
      End;
  End;
  { heure actuelle }
  If (Now0 >= GT0) And (Now0 < GT0 + GSpan) Then
  Begin
    X1 := GX(Now0);
    VLine(X1, GRow0 - 2, GRow0 + GRows * GRowH, cRed);
  End;
  If NVis = 0 Then Txt(GX0 + 4, GRow0 + 4, 'Aucun canal : Canal -> Rechercher (F5)', cDGray)
  Else If Any = 0 Then Txt(GX0 + 4, GRow0 + GRowH * 2 + 2, 'Pas d''horaire pour ces heures : Horaire -> Actualiser', cDGray);
  { details de l'emission choisie }
  Group(4, 292, BW - 4, StatY - 4, 'D'#130'tails');
  If (GSelEv >= 0) And (GSelEv < NEvs) And (Evs[GSelEv].Used <> 0) Then
  Begin
    E := GSelEv;
    S := DateStr(Evs[E].Start) + ' ' + HM(Evs[E].Start) + ' - ' + HM(Evs[E].Start + Evs[E].Dur) + ' (' + DurStr(Evs[E].Dur) + ')  ';
    Txt(12, 308, S, cDBlue);
    Txt(12 + Length(S) * 8, 308, Cut(Evs[E].Title, 76 - Length(S)), cBlack);
    For K := 0 To 4 Do Txt(12, 326 + K * 14, WrapPart(Evs[E].Desc, 76, K), cBlack);
    If Evs[E].Desc = '' Then Txt(12, 326, '(pas de description)', cDGray);
  End
  Else Txt(12, 308, 'Fl'#138'ches : choisir une '#130'mission ; Entr'#130'e : programmer son enregistrement.', cDGray);
End;

{ ---- enregistrements ---- }

Procedure ScanFiles;
Var Hd, Cnt, Rc, K, A : LongInt; Buf : Array[0..299] Of Byte; S : String;
Begin
  NFl := 0;
  Hd := -1; Cnt := 1;
  FillChar(Buf, SizeOf(Buf), 0);
  Rc := DosFindFirst(Z('C:\TV\*.TS'), LongInt(@Hd), $27, LongInt(@Buf), SizeOf(Buf), LongInt(@Cnt), 1);
  While (Rc = 0) And (NFl < MaxFiles) Do
  Begin
    S := '';
    For K := 0 To Buf[28] - 1 Do S := S + Chr(Buf[29 + K]);
    FlName[NFl] := Cut(S, 12);
    FlSize[NFl] := RdL(LongInt(@Buf) + 16);
    A := Buf[12] Or (Buf[13] Shl 8);
    K := Buf[14] Or (Buf[15] Shl 8);
    FlDate[NFl] := DaysFromCivil(1980 + (A Shr 9), (A Shr 5) And 15, A And 31) * 86400 + (K Shr 11) * 3600 +
                   ((K Shr 5) And 63) * 60;
    Inc(NFl);
    Cnt := 1;
    Rc := DosFindNext(Hd, LongInt(@Buf), SizeOf(Buf), LongInt(@Cnt));
  End;
  If Hd <> -1 Then Dummy := DosFindClose(Hd);
End;

Function NProgs : LongInt;
Var K, N : LongInt;
Begin
  N := 0;
  For K := 0 To MaxProg - 1 Do If Progs[K].Used <> 0 Then Inc(N);
  NProgs := N;
End;

Function ProgIx(N : LongInt) : LongInt;
Var K : LongInt;
Begin
  ProgIx := -1;
  For K := 0 To MaxProg - 1 Do
    If Progs[K].Used <> 0 Then
    Begin
      If N = 0 Then
      Begin
        ProgIx := K;
        Exit;
      End;
      Dec(N);
    End;
End;

Procedure ViewRecs;
Var K, Y, Np, I, Fg : LongInt; S : String;
Begin
  Np := NProgs;
  If RecSel >= Np + NFl Then RecSel := Np + NFl - 1;
  If RecSel < 0 Then RecSel := 0;
  Group(4, 28, BW - 4, 186, 'Enregistrements programm'#130's');
  Box(10, 46, BW - 10, 61, cDGray);
  Txt(12, 46, 'Canal  Jour       D'#130'but  Dur'#130'e    '#144'tat      Titre', cWhite);
  If Np = 0 Then Txt(12, 64, 'Aucun : Enregistrement -> Programmer, ou Entr'#130'e dans l''horaire.', cDGray);
  For K := 0 To 7 Do
  Begin
    I := ProgIx(K);
    If I < 0 Then Break;
    Y := 62 + K * 16;
    Fg := cBlack;
    If K = RecSel Then
    Begin
      Box(10, Y, BW - 10, Y + 15, cDBlue);
      Fg := cWhite;
    End;
    If Progs[I].Major > 0 Then
    Begin
      If (Progs[I].Origin <> orFile) And (Progs[I].Minor > 0) Then S := IStr(Progs[I].Major) + '.' + IStr(Progs[I].Minor)
      Else S := IStr(Progs[I].Rf);
      If (Progs[I].Mode = mdCab) And (Progs[I].Minor > 0) Then S := IStr(Progs[I].Major) + '-' + IStr(Progs[I].Minor);
    End
    Else S := IStr(Progs[I].Rf);
    S := RPad(S, 7) + RPad(DateStr(Progs[I].Start), 11) + RPad(HM(Progs[I].Start), 7) + RPad(DurStr(Progs[I].Dur), 9) +
         RPad(ProgState(Progs[I].State), 10) + Progs[I].Title;
    Txt(12, Y, Cut(S, 76), Fg);
  End;
  Group(4, 190, BW - 4, StatY - 4, 'Fichiers enregistr'#130's (C:\TV)');
  Box(10, 208, BW - 10, 223, cDGray);
  Txt(12, 208, 'Fichier         Taille      Date', cWhite);
  If NFl = 0 Then Txt(12, 226, 'Aucun fichier .TS dans C:\TV.', cDGray);
  For K := 0 To 8 Do
  Begin
    If K >= NFl Then Break;
    Y := 224 + K * 16;
    Fg := cBlack;
    If Np + K = RecSel Then
    Begin
      Box(10, Y, BW - 10, Y + 15, cDBlue);
      Fg := cWhite;
    End;
    Txt(12, Y, RPad(FlName[K], 16) + RPad(SizeStr(FlSize[K]), 12) + DateLong(FlDate[K]), Fg);
  End;
  Txt(12, StatY - 22, 'Entr'#130'e : relire le fichier ; Suppr : retirer la programmation ou le fichier.', cDGray);
End;

{ ---- syntoniseur ---- }

Procedure ViewTuner;
Var Y, K, N, Info : LongInt; S : String; SI : Array[0..15] Of LongInt;
Begin
  Group(4, 28, 312, 214, 'Cl'#130' USB');
  Y := 46;
  If UsbState < 2 Then
  Begin
    Txt(12, Y, 'GAMEPAD.DLL absente : pas de pile USB', cRed);
    Inc(Y, 16);
  End
  Else If UsbState = 2 Then
  Begin
    Txt(12, Y, 'GAMEPAD.DLL trop ancienne', cRed);
    Txt(12, Y + 16, '(pas de flux en sortie)', cRed);
    Inc(Y, 32);
  End;
  If TunerFound Then
  Begin
    Txt(12, Y, TunerModel, cDBlue);
    Txt(12, Y + 16, 'USB ' + HexN(TnVid, 4) + ':' + HexN(TnPid, 4) + ', ' + HostName(TnHost) + ' port ' + IStr(TnPort), cBlack);
    Txt(12, Y + 32, Cut(SpeedName(TnSpeed), 37), cBlack);
    If TnProd <> '' Then Txt(12, Y + 48, Cut(TnManu + ' ' + TnProd, 37), cDGray);
    If MxChip <> '' Then Txt(12, Y + 64, 'Puce ' + MxChip + ', microlog. ' + Cut(MxFw, 14), cBlack)
    Else Txt(12, Y + 64, 'Puce MxL692 (pas encore lue)', cDGray);
    Case FwState Of
      0 : S := 'Micrologiciel : pas encore cherch'#130;
      1 : S := 'Micrologiciel : absent (C:\TV\MXL692.FW)';
      2 : S := 'Micrologiciel : ' + FwWhy;
      3 : S := 'Micrologiciel : ' + FwName;
    Else
      S := 'Micrologiciel charg'#130' (' + IStr(FwLen) + ' octets)';
    End;
    Txt(12, Y + 80, Cut(S, 37), cBlack);
    If TunerReady Then Txt(12, Y + 104, 'Pr'#136't', cDGreen) Else Txt(12, Y + 104, Cut(TunerMsg, 37), cRed);
  End
  Else
  Begin
    Txt(12, Y, 'Aucun syntoniseur Mygica A681B', cRed);
    Txt(12, Y + 16, 'd'#130'tect'#130' (' + IStr(NUsbDev) + ' p'#130'riph'#130'rique(s) USB).', cRed);
    Txt(12, Y + 40, 'Cl'#130's reconnues (VID 1F4D) :', cBlack);
    Txt(12, Y + 56, ' 692F A681B, E691 PT682C,', cDGray);
    Txt(12, Y + 72, ' 692A (MxL691, ATSC seul)', cDGray);
    Txt(12, Y + 96, 'Source : d'#130'monstration.', cDBlue);
  End;
  Group(316, 28, BW - 4, 214, 'Flux');
  Y := 46;
  Txt(324, Y, 'Paquets TS     ' + IStr(PkW), cBlack);
  Txt(324, Y + 16, 'Pertes         ' + IStr(TsDrops + SigErr), cBlack);
  Txt(324, Y + 32, 'Images         ' + IStr(VidFrames) + ' (saut'#130'es ' + IStr(VidSkipped) + ')', cBlack);
  If VidW > 0 Then Txt(324, Y + 48, 'Format         ' + IStr(VidW) + ' x ' + IStr(VidH), cBlack);
  Txt(324, Y + 64, 'Son AC-3       ' + IStr(A3Frames) + ' trames', cBlack);
  If A3Rate > 0 Then Txt(324, Y + 80, '               ' + IStr(A3Kbps) + ' kbit/s, ' + IStr(A3Rate) + ' Hz', cBlack);
  If AudNoCard Then Txt(324, Y + 96, 'Pas de carte son (MDM)', cRed)
  Else If AudOn Then Txt(324, Y + 96, 'Sortie MDM en marche', cDGreen);
  Txt(324, Y + 112, 'Tables : PAT ' + IStr(Ord(PatSeen)) + ' VCT ' + IStr(Ord(VctSeen)) + ' STT ' + IStr(Ord(SttSeen)) +
      ' EIT ' + IStr(NEit), cDGray);
  If TunerFound Then
    Txt(324, Y + 128, 'Commandes ' + IStr(DvCmds) + ' (' + IStr(DvFails) + ' '#130'checs)', cDGray);
  Txt(324, Y + 144, 'Horaire : ' + IStr(NEvs) + ' '#130'missions', cDGray);
  Group(4, 218, BW - 4, StatY - 4, 'Journal du pilote');
  N := LogN;
  If N > 10 Then K := N - 10 Else K := 0;
  Y := 234;
  While K < N Do
  Begin
    Txt(12, Y, LogTx[K Mod MaxLog], cBlack);
    Inc(K);
    Inc(Y, 15);
  End;
  If N = 0 Then Txt(12, Y, '(vide)', cDGray);
End;

Procedure StatusBar;
Var S : String;
Begin
  Box(0, StatY, BW - 1, BH - 1, cGray);
  Sunken(2, StatY + 2, BW - 140, BH - 2);
  Sunken(BW - 136, StatY + 2, BW - 3, BH - 2);
  If NumEntry <> '' Then S := 'Canal : ' + NumEntry + '_'
  Else If (StatMsg <> '') And (MsNow - StatMsgT < 6000) Then S := StatMsg
  Else If ScanOn Then S := 'Recherche : RF ' + IStr(ScanRf) + ' (' + IStr(ScanIx + 1) + '/' + IStr(ScanTotal) + ')'
  Else If (CurOrigin = orDemo) And Not TunerFound Then S := 'Aucun syntoniseur Mygica A681B d'#130'tect'#130' : d'#130'monstration'
  Else If CurOrigin = orDemo Then S := 'D'#130'monstration (le syntoniseur est branch'#130')'
  Else If Not TunerReady Then S := TunerMsg
  Else S := TunerMsg;
  Txt(6, StatY + 2, Cut(S, 61), cBlack);
  TxtR(BW - 8, StatY + 2, DateStr(NowLocal) + ' ' + HM(NowLocal), cBlack);
End;

Procedure RenderAll;
Begin
  If FullScr Then
  Begin
    { plein ecran : fond noir, l'image par-dessus (DrawVideo) }
    Box(0, 0, BW - 1, BH - 1, cBlack);
    If Not ShowVideo Then TxtC(CW Div 2, CH Div 2 - 8, Cut(VideoMsg, 70), cWhite);
    LastRender := MsNow;
    Exit;
  End;
  Box(0, 0, BW - 1, BH - 1, cGray);
  DrawTabs;
  If ChBusy = 0 Then
    Case View Of
      0 : ViewTv;
      1 : ViewChannels;
      2 : ViewGuide;
      3 : ViewRecs;
      4 : ViewTuner;
    End;
  StatusBar;
  LastRender := MsNow;
End;

{ ==================================================================== }
{ Recopie a l'ecran                                                     }
{ ==================================================================== }

Procedure BlitRect(H, X1, Y1, X2, Y2 : LongInt);
Var P : Array[0..7] Of LongInt;
Begin
  If X1 < 0 Then X1 := 0;
  If Y1 < 0 Then Y1 := 0;
  If X2 > BW - 1 Then X2 := BW - 1;
  If Y2 > BH - 1 Then Y2 := BH - 1;
  If (X2 < X1) Or (Y2 < Y1) Then Exit;
  P[0] := X1; P[1] := CH - 1 - Y2; P[2] := X2 + 1; P[3] := CH - Y1;
  P[4] := X1; P[5] := BH - 1 - Y2; P[6] := X2 + 1; P[7] := BH - Y1;
  Dummy := GpiDrawBits(H, LongInt(Fb), LongInt(@Bmi), 4, LongInt(@P), $CC, 0);
End;

Function Overlap(X1, Y1, X2, Y2 : LongInt) : Boolean;
Begin
  Overlap := (X2 >= VX) And (X1 < VX + VW) And (Y2 >= VY) And (Y1 < VY + VH);
End;

{ recopie ce qui a change ; rend True si le cadre de l'image a ete touche }
Function Present : Boolean;
Var A, B : PLongs; R, K, Base, Band, BX1, BX2, X1, X2, Y1, Y2, Hps, L4 : LongInt; Any, Hit : Boolean;
Begin
  Hit := False;
  If Not PrevOk Then
  Begin
    Hps := WinGetPS(MainCl);
    If Hps = 0 Then
    Begin
      Present := False;
      Exit;
    End;
    BlitRect(Hps, 0, 0, BW - 1, BH - 1);
    Dummy := WinReleasePS(Hps);
    Move(Fb^, Prev^, BW * BH);
    PrevOk := True;
    LastVW := 0;
    Present := True;
    Exit;
  End;
  A := PLongs(Fb); B := PLongs(Prev);
  L4 := BW Div 4;
  Hps := 0;
  Any := False;
  X1 := 0; X2 := -1; Y1 := 0; Y2 := -1;
  For Band := 0 To (BH + 15) Div 16 - 1 Do
  Begin
    BX1 := BW; BX2 := -1;
    For R := Band * 16 To Band * 16 + 15 Do
      If R < BH Then
      Begin
        Base := (BH - 1 - R) * L4;
        For K := 0 To L4 - 1 Do
          If A^[Base + K] <> B^[Base + K] Then
          Begin
            If K * 4 < BX1 Then BX1 := K * 4;
            If K * 4 + 3 > BX2 Then BX2 := K * 4 + 3;
          End;
      End;
    If BX2 >= 0 Then
    Begin
      If Any Then
      Begin
        If BX1 < X1 Then X1 := BX1;
        If BX2 > X2 Then X2 := BX2;
        Y2 := Band * 16 + 15;
      End
      Else
      Begin
        X1 := BX1; X2 := BX2; Y1 := Band * 16; Y2 := Band * 16 + 15;
        Any := True;
      End;
    End
    Else If Any Then
    Begin
      If Hps = 0 Then Hps := WinGetPS(MainCl);
      If Hps <> 0 Then BlitRect(Hps, X1, Y1, X2, Y2);
      If Overlap(X1, Y1, X2, Y2) Then Hit := True;
      Any := False;
    End;
  End;
  If Any Then
  Begin
    If Hps = 0 Then Hps := WinGetPS(MainCl);
    If Hps <> 0 Then BlitRect(Hps, X1, Y1, X2, Y2);
    If Overlap(X1, Y1, X2, Y2) Then Hit := True;
  End;
  If Hps <> 0 Then Dummy := WinReleasePS(Hps);
  Move(Fb^, Prev^, BW * BH);
  Present := Hit;
End;

{ image du canal, dans le cadre 4:3 (16:9 : bandes noires) }
Var IBmi : Array[0..16 + 256 * 4 - 1] Of Byte;

Procedure DrawVideo(H : LongInt);
Var B, W, Hh, X, Y, DW, DH, Own, K : LongInt; P : Array[0..7] Of LongInt;
Begin
  If (MainCl = 0) Or (View <> 0) Or Not ShowVideo Then Exit;
  B := HoldFront;
  W := BgrW[B]; Hh := BgrH[B];
  If (W <= 0) Or (Hh <= 0) Or (BgrBuf[B] = Nil) Then
  Begin
    VDraw := -1;
    Exit;
  End;
  If (W <= VW) And (Hh <= VH) Then
  Begin
    DW := W; DH := Hh;
  End
  Else
  Begin
    DW := VW; DH := VW * Hh Div W;
    If DH > VH Then
    Begin
      DH := VH; DW := VH * W Div Hh;
    End;
  End;
  X := VX + (VW - DW) Div 2; Y := VY + (VH - DH) Div 2;
  Own := 0;
  If H = 0 Then
  Begin
    H := WinGetPS(MainCl);
    If H = 0 Then
    Begin
      VDraw := -1;
      Exit;
    End;
    Own := 1;
  End;
  If (LastVW > 0) And ((LastVX <> X) Or (LastVY <> Y) Or (LastVW <> DW) Or (LastVH <> DH)) Then
    BlitRect(H, VX, VY, VX + VW - 1, VY + VH - 1);
  LastVX := X; LastVY := Y; LastVW := DW; LastVH := DH;
  P[0] := X; P[1] := CH - (Y + DH); P[2] := X + DW; P[3] := CH - Y;
  P[4] := 0; P[5] := 0; P[6] := W; P[7] := Hh;
  If BgrIdx[B] Then
  Begin
    { 16 couleurs tramees : image a palette (chemin rapide de PMGPI) }
    For K := 0 To 15 Do
    Begin
      IBmi[16 + K * 4] := VgaRgb[K] And 255;
      IBmi[17 + K * 4] := (VgaRgb[K] Shr 8) And 255;
      IBmi[18 + K * 4] := (VgaRgb[K] Shr 16) And 255;
      IBmi[19 + K * 4] := 0;
    End;
    WrL(LongInt(@IBmi), 16);
    WrL(LongInt(@IBmi) + 4, W);
    WrL(LongInt(@IBmi) + 8, Hh);
    WrL(LongInt(@IBmi) + 12, 1 Or (8 Shl 16));
    Dummy := GpiDrawBits(H, LongInt(BgrBuf[B]), LongInt(@IBmi), 4, LongInt(@P), $CC, 2);
  End
  Else
  Begin
    WrL(LongInt(@VBmi), 16);
    WrL(LongInt(@VBmi) + 4, W);
    WrL(LongInt(@VBmi) + 8, Hh);
    WrL(LongInt(@VBmi) + 12, 1 Or (24 Shl 16));
    Dummy := GpiDrawBits(H, LongInt(BgrBuf[B]), LongInt(@VBmi), 4, LongInt(@P), $CC, 2);
  End;
  VDraw := -1;
  If Own <> 0 Then Dummy := WinReleasePS(H);
  ShownSeq := FrameSeq;
End;

Procedure Paint(H : LongInt);
Var Hps : LongInt; Rc : Array[0..3] Of LongInt;
Begin
  Rc[0] := 0; Rc[1] := 0; Rc[2] := CW; Rc[3] := CH;
  Hps := WinBeginPaint(H, 0, LongInt(@Rc));
  If Hps = 0 Then Exit;
  RenderAll;
  Dirty := False;
  BlitRect(Hps, 0, 0, BW - 1, BH - 1);
  { WinBeginPaint limite le dessin a la region a repeindre (par exemple
    la place d'une boite qui vient de se fermer) : le reste de l'ecran
    n'a pas forcement recu cette image. La prochaine mise a jour recopie
    donc toute la fenetre (WinGetPS) au lieu de comparer avec Prev. }
  PrevOk := False;
  LastVW := 0;
  DrawVideo(Hps);
  Dummy := WinEndPaint(Hps);
  Dirty := True;
End;

Procedure Update;
Begin
  If MainCl = 0 Then Exit;
  RenderAll;
  Dirty := False;
  If Present Then LastVW := 0;
  If ShowVideo And (View = 0) And ((LastVW = 0) Or (FrameSeq <> ShownSeq)) Then DrawVideo(0);
End;

Procedure SetTitle;
Var S : String;
Begin
  S := 'T'#130'l'#130'viseur';
  If CurOrigin = orDemo Then S := S + ' - d'#130'monstration';
  If MainFr <> 0 Then Dummy := WinSetWindowText(MainFr, Z(S));
End;

{ ==================================================================== }
{ Menus                                                                 }
{ ==================================================================== }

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

Procedure SyncMenu;
Var K : LongInt;
Begin
  For K := 0 To 2 Do MenuCheck(cmMode0 + K, K = CurMode);
  MenuCheck(cmSrcTuner, CurOrigin = orTuner);
  MenuCheck(cmSrcDemo, CurOrigin = orDemo);
  MenuEnable(cmSrcTuner, TunerFound);
  For K := 0 To NViews - 1 Do MenuCheck(cmView0 + K, K = View);
  MenuCheck(cmMute, Muted);
  MenuCheck(cmFull, FullScr);
  MenuEnable(cmRecStop, RecOn);
  MenuEnable(cmRecNow, Not RecOn);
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

Procedure BuildMenu;
Begin
  MnLen := 6; MnCnt := 0;
  MSubBegin(300, '~Fichier');
  MAdd(cmOpen, '~Ouvrir un fichier TS...');
  MAdd(cmSnap, 'Enregistrer l''~image (BMP)');
  MAdd(0, '');
  MAdd(cmQuit, '~Quitter'#9'F3');
  MSubEnd;
  MSubBegin(301, '~Canal');
  MAdd(cmNext, 'Canal ~suivant'#9'+');
  MAdd(cmPrev, 'Canal ~pr'#130'c'#130'dent'#9'-');
  MAdd(cmGoto, '~Aller au canal...');
  MAdd(cmLast, '~Retour au canal d''avant'#9'Retour arr.');
  MAdd(0, '');
  MAdd(cmScan, 'R~echercher les canaux'#9'F5');
  MAdd(cmClear, 'E~ffacer la liste des canaux');
  MSubEnd;
  MSubBegin(302, '~Source');
  MAdd(cmMode0, '~Antenne (ATSC num'#130'rique)');
  MAdd(cmMode0 + 1, 'A~ir (NTSC analogique)');
  MAdd(cmMode0 + 2, '~C'#131'ble (QAM et NTSC)');
  MAdd(0, '');
  MAdd(cmSrcTuner, '~Syntoniseur USB (Mygica A681B)');
  MAdd(cmSrcDemo, '~D'#130'monstration');
  MSubEnd;
  MSubBegin(303, '~Affichage');
  MAdd(cmView0, '~T'#130'l'#130'vision');
  MAdd(cmView0 + 1, '~Canaux');
  MAdd(cmView0 + 2, '~Horaire');
  MAdd(cmView0 + 3, '~Enregistrements');
  MAdd(cmView0 + 4, '~Syntoniseur');
  MAdd(0, '');
  MAdd(cmFull, '~Plein '#130'cran'#9'F11');
  MAdd(cmMute, 'Son ~coup'#130#9'M');
  MSubEnd;
  MSubBegin(304, '~Enregistrement');
  MAdd(cmRecNow, '~Enregistrer maintenant'#9'R');
  MAdd(cmRecStop, '~Arr'#136'ter l''enregistrement'#9'S');
  MAdd(cmRecFor, 'Enregistrer ~pendant...');
  MAdd(0, '');
  MAdd(cmProg, 'P~rogrammer un enregistrement...');
  MAdd(cmProgList, 'Enregistrements ~programm'#130's');
  MSubEnd;
  MSubBegin(305, '~Horaire');
  MAdd(cmGuide, '~Grille horaire'#9'F2');
  MAdd(cmNow, #144'mission en ~cours');
  MAdd(cmProgSel, '~Programmer l'''#130'mission choisie');
  MAdd(0, '');
  MAdd(cmGuideRefresh, '~Actualiser l''horaire de tous les canaux');
  MSubEnd;
  MSubBegin(306, 'A~ide');
  MAdd(cmHelp, '~Utilisation'#9'F1');
  MAdd(cmTuners, '~Syntoniseurs et micrologiciel');
  MAdd(0, '');
  MAdd(cmAbout, '~A propos de T'#130'l'#130'viseur...');
  MSubEnd;
  S16(@MnTpl, 0, MnLen); S16(@MnTpl, 2, 0); S16(@MnTpl, 4, MnCnt);
  MenuH := WinCreateMenu(MainFr, LongInt(@MnTpl));
End;

{ ==================================================================== }
{ Boites de dialogue (fenetre grise, comme les autres programmes)       }
{ ==================================================================== }

Const
  CLR_WHITE = -2; CLR_BLACK = -1; CLR_DARKGRAY = 8;

Var
  DlgReg, DlgFill : Boolean;
  DlgFr, DlgCl, DlgW, DlgH, DlgEnd : LongInt;
  DtN : LongInt;
  DtX, DtY, DtC : Array[0..11] Of LongInt;
  DtS : Array[0..11] Of String[70];
  TxtBuf : Array[0..299] Of Byte;
  DLst : LongInt;

Function Lo16(V : LongInt) : LongInt;
Begin
  Lo16 := V And $FFFF;
End;

Function Hi16(V : LongInt) : LongInt;
Begin
  Hi16 := (V Shr 16) And $FFFF;
End;

Function DlgProc(H, Msg, Mp1, Mp2 : LongInt) : LongInt;
Var Ps, Fl, Vk, K : LongInt; Rc : Array[0..3] Of LongInt;
Begin
  DlgProc := 0;
  Case Msg Of
    WM_PAINT :
      Begin
        Ps := WinBeginPaint(H, 0, 0);
        Dummy := WinQueryWindowRect(H, LongInt(@Rc));
        Dummy := WinFillRect(Ps, LongInt(@Rc), CLR_PALEGRAY);
        For K := 0 To DtN - 1 Do
          If DtS[K] <> '' Then
          Begin
            PutZ(LongInt(@TxtBuf), DtS[K]);
            Rc[0] := DtX[K]; Rc[1] := DlgH - DtY[K] - 16; Rc[2] := DtX[K] + Length(DtS[K]) * 8; Rc[3] := DlgH - DtY[K];
            Dummy := WinDrawText(Ps, Length(DtS[K]), LongInt(@TxtBuf), LongInt(@Rc), DtC[K], CLR_PALEGRAY, 0);
          End;
        Dummy := WinEndPaint(Ps);
      End;
    WM_COMMAND : DlgEnd := Lo16(Mp1);
    WM_CONTROL : If (Not DlgFill) And (Hi16(Mp1) = LN_ENTER) Then DlgEnd := ID_OK;
    WM_CHAR :
      Begin
        Fl := Lo16(Mp1); Vk := Hi16(Mp2);
        DlgProc := 1;
        If ((Fl And KC_KEYUP) = 0) And ((Fl And KC_VIRTUALKEY) <> 0) And ((Vk = VK_ENTER) Or (Vk = VK_NEWLINE)) Then
          DlgEnd := ID_OK
        Else If ((Fl And KC_KEYUP) = 0) And ((Fl And KC_VIRTUALKEY) <> 0) And (Vk = VK_ESC) Then
          DlgEnd := ID_CANCEL
        Else DlgProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
      End;
    WM_CLOSE : DlgEnd := ID_CANCEL;
  Else
    DlgProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
  End;
End;

Procedure StartUi;
Begin
  If (InDlg = 0) And Not TimerOn And (MainCl <> 0) Then
  Begin
    Dummy := WinStartTimer(Hab, MainCl, TM_UI, UiMs);
    TimerOn := True;
  End;
End;

Procedure StopUi;
Begin
  If TimerOn Then
  Begin
    Dummy := WinStopTimer(Hab, MainCl, TM_UI);
    TimerOn := False;
  End;
End;

Function DlgOpen(Title : String; W, H : LongInt) : Boolean;
Var Fl, X, Y : LongInt; Rc : Array[0..3] Of LongInt;
Begin
  If Not DlgReg Then
  Begin
    Dummy := WinRegisterClass(Hab, Z('TvDlg'), LongInt(@DlgProc), 0, 0);
    DlgReg := True;
  End;
  Inc(InDlg);
  StopUi;
  DlgW := W; DlgH := H; DtN := 0; DLst := 0;
  Fl := FCF_TITLEBAR Or FCF_SYSMENU Or FCF_DLGBORDER;
  DlgCl := 0;
  DlgFill := True;
  DlgFr := WinCreateStdWindow(HWND_DESKTOP, 0, LongInt(@Fl), Z('TvDlg'), Z2(Title), 0, 0, 0, LongInt(@DlgCl));
  DlgOpen := DlgFr <> 0;
  If DlgFr = 0 Then
  Begin
    Dec(InDlg);
    StartUi;
    Exit;
  End;
  Rc[0] := 0; Rc[1] := 0; Rc[2] := W; Rc[3] := H;
  Dummy := WinCalcFrameRect(DlgFr, LongInt(@Rc), 0);
  W := Rc[2] - Rc[0]; H := Rc[3] - Rc[1];
  X := (WinQuerySysValue(HWND_DESKTOP, SV_CXSCREEN) - W) Div 2;
  Y := (WinQuerySysValue(HWND_DESKTOP, SV_CYSCREEN) - H) Div 2;
  If X < 0 Then X := 0;
  If Y < 0 Then Y := 0;
  Dummy := WinSetWindowPos(DlgFr, HWND_TOP, X, Y, W, H, SWP_SIZE Or SWP_MOVE Or SWP_ZORDER Or SWP_SHOW Or SWP_ACTIVATE);
End;

Function DCtl(Cls, Tx : LongInt; Style, X, Y, W, H, Id : LongInt) : LongInt;
Var R, C : LongInt;
Begin
  R := WinCreateWindow(DlgCl, Cls, Tx, WS_VISIBLE Or Style, X, DlgH - Y - H, W, H, DlgCl, HWND_TOP, Id, 0, 0);
  If (Cls = WC_BUTTON) Or (Cls = WC_STATIC) Then
  Begin
    C := CLR_PALEGRAY;
    Dummy := WinSetPresParam(R, 4, 4, LongInt(@C));
  End;
  DCtl := R;
End;

Procedure DText(X, Y : LongInt; S : String; C : LongInt);
Begin
  If DtN > 11 Then Exit;
  DtX[DtN] := X; DtY[DtN] := Y; DtS[DtN] := S; DtC[DtN] := C;
  Inc(DtN);
End;

Function DEdit(X, Y, W, Id, Lim : LongInt; S : String) : LongInt;
Var R : LongInt;
Begin
  R := DCtl(WC_ENTRYFIELD, Z(S), WS_TABSTOP Or ES_AUTOSCROLL Or ES_MARGIN, X, Y, W, 20, Id);
  Dummy := WinSendMsg(R, EM_SETTEXTLIMIT, Lim, 0);
  DEdit := R;
End;

Function DBtn(T : String; Style, X, Y, W, Id : LongInt) : LongInt;
Begin
  DBtn := DCtl(WC_BUTTON, Z(T), WS_TABSTOP Or Style, X, Y, W, 26, Id);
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

Function DlgRun(Foc : LongInt) : LongInt;
Var Qm : Array[0..7] Of LongInt;
Begin
  DlgFill := False;
  Dummy := WinEnableWindow(MainFr, 0);
  Dummy := WinSetActiveWindow(HWND_DESKTOP, DlgFr);
  If Foc <> 0 Then
  Begin
    Dummy := WinSetFocus(HWND_DESKTOP, Foc);
    Dummy := WinSendMsg(Foc, EM_SETSEL, $7FFF0000, 0);
  End;
  DlgEnd := 0;
  While DlgEnd = 0 Do
    If WinGetMsg(Hab, LongInt(@Qm), 0, 0, 0) = 0 Then
    Begin
      DlgEnd := ID_CANCEL;
      Dummy := WinPostMsg(0, WM_QUIT, 0, 0);
    End
    Else Dummy := WinDispatchMsg(Hab, LongInt(@Qm));
  DlgRun := DlgEnd;
End;

Procedure DlgClose;
Begin
  Dummy := WinEnableWindow(MainFr, 1);
  Dummy := WinSetActiveWindow(HWND_DESKTOP, MainFr);
  If DlgFr <> 0 Then Dummy := WinDestroyWindow(DlgFr);
  DlgFr := 0; DlgCl := 0; DLst := 0;
  Dummy := WinSetFocus(HWND_DESKTOP, MainCl);
  Dec(InDlg);
  PrevOk := False;
  Dummy := WinInvalidateRect(MainCl, 0, 0);
  StartUi;
End;

Function Box2(Cap : String; Fl : LongInt) : LongInt;
Begin
  Inc(InDlg);
  StopUi;
  Box2 := WinMessageBox(HWND_DESKTOP, MainFr, LongInt(@BigBuf), Z(Cap), 0, Fl Or MB_MOVEABLE);
  Dec(InDlg);
  StartUi;
End;

Procedure MsgBox(S1, S2, S3 : String; Ico : LongInt);
Begin
  BigLen := 0;
  BigAdd(S1); BigAdd(S2); BigAdd(S3);
  Dummy := Box2('T'#130'l'#130'viseur', MB_OK Or Ico);
End;

Procedure Note(S : String);
Begin
  StatMsg := S;
  StatMsgT := MsNow;
  Dirty := True;
End;

{ ==================================================================== }
{ Actions                                                               }
{ ==================================================================== }

Function RowEv(Row, T : LongInt; After : Boolean) : LongInt;
Var Ci, E, Best : LongInt;
Begin
  RowEv := -1;
  If (Row < 0) Or (Row >= NVis) Then Exit;
  Ci := VisIx[Row];
  Best := -1;
  For E := 0 To NEvs - 1 Do
    If (Evs[E].Used <> 0) And (Evs[E].Src = Chans[Ci].Src) And (Evs[E].Rf = Chans[Ci].Rf) And
       (Evs[E].Mode = Chans[Ci].Mode) And (Evs[E].Origin = Chans[Ci].Origin) Then
    Begin
      If (Evs[E].Start <= T) And (Evs[E].Start + Evs[E].Dur > T) Then
      Begin
        RowEv := E;
        Exit;
      End;
      If After And (Evs[E].Start > T) Then
        If (Best < 0) Or (Evs[E].Start < Evs[Best].Start) Then Best := E;
      If (Not After) And (Evs[E].Start + Evs[E].Dur <= T) Then
        If (Best < 0) Or (Evs[E].Start > Evs[Best].Start) Then Best := E;
    End;
  RowEv := Best;
End;

Procedure SetFull(On : Boolean); Forward;

Procedure SetView(V : LongInt);
Begin
  If (V < 0) Or (V >= NViews) Then Exit;
  If FullScr And (V <> 0) Then SetFull(False);
  View := V;
  If V = 3 Then ScanFiles;
  If V = 2 Then
  Begin
    If GT0 = 0 Then GT0 := (NowLocal Div 1800) * 1800;
    BuildVis;
    If (CurCh >= 0) And (VisPos(CurCh) >= 0) Then GRow := VisPos(CurCh);
    If (GSelEv < 0) Or (GSelEv >= NEvs) Then GSelEv := -1;
    If GSelEv < 0 Then GSelEv := RowEv(GRow, NowLocal, True);
  End;
  If V = 1 Then
  Begin
    BuildVis;
    If VisPos(CurCh) >= 0 Then ListSel := VisPos(CurCh);
  End;
  LastVW := 0;
  SyncMenu;
  Update;
End;

Procedure Tune(Ix : LongInt);
Begin
  If (Ix < 0) Or (Ix >= NChans) Then Exit;
  If ScanOn Then
  Begin
    Note('Recherche en cours : attendre ou l''arr'#136'ter');
    Exit;
  End;
  If (CurCh <> Ix) And (CurCh >= 0) Then LastCh := CurCh;
  CurCh := Ix;
  ModeCh[CurMode] := Ix;
  PostTune(Ix);
  SrcMsg := '';
  VidOn := False;
  Dirty := True;
  Update;
End;

Procedure ChanStep(D : LongInt);
Var P : LongInt;
Begin
  BuildVis;
  If NVis = 0 Then
  Begin
    Note('Aucun canal : Canal -> Rechercher (F5)');
    Exit;
  End;
  P := VisPos(CurCh);
  If P < 0 Then
  Begin
    If D > 0 Then P := -1 Else P := 0;
  End;
  P := (P + D + NVis) Mod NVis;
  Tune(VisIx[P]);
End;

Procedure StartScan(Kind : LongInt);
Begin
  If ScanOn Then
  Begin
    Post(rqCancel, 0);
    Exit;
  End;
  If (Kind = 1) And (CurOrigin = orTuner) And Not TunerReady Then
  Begin
    MsgBox('Le syntoniseur n''est pas pr'#136't : ', TunerMsg, '.', MB_ICONEXCLAMATION);
    Exit;
  End;
  If RecOn Then
  Begin
    Note('Arr'#136'ter l''enregistrement avant la recherche');
    Exit;
  End;
  ScanFromUi := True;
  Post(Kind + 2, CurMode);    { rqScan = 3, rqGuide = 4 }
  ScanOn := True;             { montre la recherche tout de suite }
  ScanKind := Kind; ScanMode := CurMode; ScanIx := 0; ScanTotal := 0; ScanRf := RfMin(CurMode);
  ScanFound := 0; ScanFoundTot := 0;
  If View <> 0 Then SetView(0);
  Dirty := True;
  Update;
End;

{ apres une recherche : premier canal, ou celui d'avant }
Procedure ScanEnded;
Var Ix : LongInt;
Begin
  BuildVis;
  SaveChans;
  SaveGuide;
  If ScanMsg <> '' Then Note(ScanMsg);
  Ix := -1;
  If (CurCh >= 0) And (VisPos(CurCh) >= 0) And (Chans[CurCh].Origin <> orLocal) Then Ix := CurCh;
  If Ix < 0 Then Ix := FirstTvVis;
  If (Ix < 0) And (CurCh >= 0) And (VisPos(CurCh) >= 0) Then Ix := CurCh;
  If (Ix < 0) And (NVis > 0) Then Ix := VisIx[0];
  CurCh := -1;
  If Ix >= 0 Then Tune(Ix);
  Dirty := True;
End;

{ choisit le mode (Antenne, Air, Cable) }
Procedure SetMode(M : LongInt);
Begin
  If ScanOn Then Post(rqCancel, 0);
  CurMode := M;
  BuildVis;
  SyncMenu;
  CurCh := -1;
  If (ModeCh[M] >= 0) And ChVisible(ModeCh[M]) Then Tune(ModeCh[M])
  Else If FirstTvVis >= 0 Then Tune(FirstTvVis)
  Else
  Begin
    Post(rqStop, 0);
    If (CurOrigin = orDemo) And Not AutoScanDone[M] Then
    Begin
      AutoScanDone[M] := True;
      StartScan(1);
    End
    Else
    Begin
      { aucun canal recu : le canal local 0.1 reste la }
      If FireChan >= 0 Then Tune(FireChan);
      Note('Aucun canal : Canal -> Rechercher (F5)');
    End;
  End;
  Dirty := True;
  Update;
End;

Procedure SetSource(K : LongInt);
Begin
  If (K = skTuner) And Not TunerFound Then
  Begin
    MsgBox('Aucun syntoniseur Mygica A681B d'#130'tect'#130'.'#10#10,
           'Brancher la cl'#130' sur un port USB 2.0 (EHCI) ou 3.0 (xHCI), ',
           'puis choisir de nouveau Source -> Syntoniseur USB.', MB_ICONEXCLAMATION);
    If UsbState >= 2 Then
      If TunerDetect Then TunerFound := True;
    If Not TunerFound Then Exit;
  End;
  If RecOn Then RecReq := 2;
  SrcKind := K;
  If K = skTuner Then CurOrigin := orTuner Else CurOrigin := orDemo;
  SigDemo := CurOrigin = orDemo;
  Post(rqSource, K);
  SetTitle;
  ModeCh[0] := -1; ModeCh[1] := -1; ModeCh[2] := -1;
  SetMode(CurMode);
End;

{ canal visible d'apres son numero (7.1, 78-1, 12) ; -1 si aucun }
Function ChanByNum(S : String) : LongInt;
Var P, A, B, E, K, Ix : LongInt; Dig : Boolean;
Begin
  ChanByNum := -1;
  If S = '' Then Exit;
  BuildVis;
  P := Pos('.', S);
  If P = 0 Then P := Pos('-', S);
  Dig := P > 0;
  If Dig Then
  Begin
    Val(Copy(S, 1, P - 1), A, E);
    If E <> 0 Then Exit;
    Val(Copy(S, P + 1, 5), B, E);
    If E <> 0 Then Exit;
  End
  Else
  Begin
    Val(S, A, E);
    If E <> 0 Then Exit;
    B := -1;
  End;
  Ix := -1;
  For K := 0 To NVis - 1 Do
    If Ix < 0 Then
      If Chans[VisIx[K]].Kind = kdAnalog Then
      Begin
        If (Not Dig) And (Chans[VisIx[K]].Rf = A) Then Ix := VisIx[K];
      End
      Else If (Chans[VisIx[K]].Major = A) And ((B < 0) Or (Chans[VisIx[K]].Minor = B)) Then Ix := VisIx[K];
  ChanByNum := Ix;
End;

Procedure GoNum(S : String);
Var Ix : LongInt;
Begin
  NumEntry := '';
  If S = '' Then Exit;
  Ix := ChanByNum(S);
  If Ix >= 0 Then Tune(Ix) Else Note('Canal ' + S + ' introuvable dans ce mode');
  Dirty := True;
End;

Procedure RecNow(Mins : LongInt);
Begin
  If RecOn Then Exit;
  If (PlayKind <> pkTuner) And (PlayKind <> pkFile) Then
  Begin
    If PlayKind = pkFire Then
      MsgBox('Le canal 0.1 Feu de chemin'#130'e est calcul'#130' en direct par T'#130'l'#130'viseur : il n''y a pas ',
             'de flux MPEG-2 '#133' enregistrer (il se regarde quand on veut, 24 heures sur 24). ',
             'Les canaux num'#130'riques s''enregistrent en .TS.', MB_ICONINFO)
    Else If PlayKind = pkWeather Then
      MsgBox('Le canal 0.2 M'#130't'#130'o est calcul'#130' en direct par T'#130'l'#130'viseur avec les donn'#130'es ',
             'd''Open-Meteo : il n''y a pas de flux MPEG-2 '#133' enregistrer (il est l'#133' 24 heures sur 24). ',
             'Les canaux num'#130'riques s''enregistrent en .TS.', MB_ICONINFO)
    Else If (PlayKind = pkBars) Or (PlayKind = pkNtsc) Then
      MsgBox('Ce canal de d'#130'monstration est une mire calcul'#130'e : il n''y a pas de flux MPEG-2 ',
             #133' enregistrer. Les canaux num'#130'riques (Antenne 2.1 et 2.2, C'#131'ble 78-1 et 78-2) ',
             's''enregistrent en .TS.', MB_ICONINFO)
    Else Note('Rien '#133' enregistrer : pas de signal');
    Exit;
  End;
  If Mins > 0 Then RecReqEnd := NowLocal + Mins * 60 Else RecReqEnd := 0;
  RecReq := 1;
  If Mins > 0 Then Note('Enregistrement pendant ' + IStr(Mins) + ' min dans C:\TV')
  Else Note('Enregistrement dans C:\TV (S pour arr'#136'ter)');
End;

Procedure RecHalt;
Begin
  If RecOn Then
  Begin
    RecReq := 2;
    Note('Enregistrement arr'#136't'#130' : ' + RecName);
  End;
End;

Function ParseHM(S : String; Var V : LongInt) : Boolean;
Var P, H, M, E1, E2 : LongInt;
Begin
  ParseHM := False;
  P := Pos(':', S);
  If P = 0 Then P := Pos('h', S);
  If P = 0 Then Exit;
  Val(Copy(S, 1, P - 1), H, E1);
  Val(Copy(S, P + 1, 2), M, E2);
  If (E1 <> 0) Or (E2 <> 0) Or (H < 0) Or (H > 23) Or (M < 0) Or (M > 59) Then Exit;
  V := H * 3600 + M * 60;
  ParseHM := True;
End;

Function ParseDM(S : String; Var V : LongInt) : Boolean;
Var P, D, M, E1, E2, Y, Yd, Md, Dd : LongInt;
Begin
  ParseDM := False;
  P := Pos('/', S);
  If P = 0 Then Exit;
  Val(Copy(S, 1, P - 1), D, E1);
  Val(Copy(S, P + 1, 2), M, E2);
  If (E1 <> 0) Or (E2 <> 0) Or (D < 1) Or (D > 31) Or (M < 1) Or (M > 12) Then Exit;
  CivilFromDays(DayOf(NowLocal), Y, Md, Dd);
  If (M < Md) Or ((M = Md) And (D < Dd)) Then Inc(Y);
  V := DaysFromCivil(Y, M, D);
  ParseDM := True;
End;


{ ==================================================================== }
{ Boites : aller au canal, duree, programmation, ouvrir                 }
{ ==================================================================== }

Procedure DlgGoto;
Var E, R : LongInt; S : String;
Begin
  If Not DlgOpen('Aller au canal', 344, 112) Then Exit;
  DText(12, 10, 'Num'#130'ro du canal (ex. 7.1, 78-1 ou 12) :', CLR_BLACK);
  E := DEdit(12, 34, 296, 10, 8, '');
  Dummy := DBtn('OK', BS_PUSHBUTTON Or BS_DEFAULT, 12, 74, 90, ID_OK);
  Dummy := DBtn('Annuler', BS_PUSHBUTTON, 110, 74, 90, ID_CANCEL);
  R := DlgRun(E);
  S := CtlText(E);
  DlgClose;
  If R = ID_OK Then GoNum(S);
End;

Procedure DlgRecFor;
Var E, R, M, Er : LongInt; S : String;
Begin
  If Not DlgOpen('Enregistrer pendant', 344, 112) Then Exit;
  DText(12, 10, 'Dur'#130'e de l''enregistrement (minutes) :', CLR_BLACK);
  E := DEdit(12, 34, 120, 10, 4, '30');
  Dummy := DBtn('Enregistrer', BS_PUSHBUTTON Or BS_DEFAULT, 12, 74, 110, ID_OK);
  Dummy := DBtn('Annuler', BS_PUSHBUTTON, 130, 74, 90, ID_CANCEL);
  R := DlgRun(E);
  S := CtlText(E);
  DlgClose;
  If R <> ID_OK Then Exit;
  Val(S, M, Er);
  If (Er <> 0) Or (M < 1) Or (M > 600) Then
  Begin
    MsgBox('Dur'#130'e incorrecte : de 1 a 600 minutes.', '', '', MB_ICONEXCLAMATION);
    Exit;
  End;
  RecNow(M);
End;

{ programmation : canal, date, heure, duree, titre }
Procedure DlgProg(Ci, Start, Dur : LongInt; Title : String);
Var EC, ED, EH, EM, ET, R, D, H, M, Er, Ix : LongInt; Sc, Sd, Sh, Sm, St : String; Ok : Boolean;
Begin
  If Ci < 0 Then
  Begin
    BuildVis;
    If NVis = 0 Then
    Begin
      MsgBox('Aucun canal : rechercher les canaux d''abord (F5).', '', '', MB_ICONEXCLAMATION);
      Exit;
    End;
    If CurChOk Then Ci := CurCh Else Ci := VisIx[0];
  End;
  If Start = 0 Then Start := ((NowLocal + 300) Div 300) * 300;
  If Dur <= 0 Then Dur := 3600;
  Repeat
    If Not DlgOpen('Programmer un enregistrement', 420, 220) Then Exit;
    DText(12, 12, 'Canal :', CLR_BLACK);
    EC := DEdit(156, 10, 90, 10, 8, ChNum(Chans[Ci]));
    DText(12, 40, 'Date (JJ/MM) :', CLR_BLACK);
    ED := DEdit(156, 38, 90, 11, 5, I2(0) + '');
    DText(12, 68, 'Heure (HH:MM) :', CLR_BLACK);
    EH := DEdit(156, 66, 90, 12, 5, HM(Start));
    DText(12, 96, 'Dur'#130'e (minutes) :', CLR_BLACK);
    EM := DEdit(156, 94, 90, 13, 4, IStr(Dur Div 60));
    DText(12, 124, 'Titre :', CLR_BLACK);
    ET := DEdit(156, 122, 252, 14, 40, Title);
    DText(258, 12, Cut(Chans[Ci].Name, 18), CLR_DARKGRAY);
    Dummy := WinSetWindowText(ED, Z(Copy(DateStr(Start), 5, 5)));
    Dummy := DBtn('Programmer', BS_PUSHBUTTON Or BS_DEFAULT, 12, 180, 110, ID_OK);
    Dummy := DBtn('Annuler', BS_PUSHBUTTON, 130, 180, 90, ID_CANCEL);
    R := DlgRun(EH);
    Sc := CtlText(EC); Sd := CtlText(ED); Sh := CtlText(EH); Sm := CtlText(EM); St := CtlText(ET);
    DlgClose;
    If R <> ID_OK Then Exit;
    Ok := True;
    Ix := ChanByNum(Sc);
    If Ix < 0 Then
    Begin
      MsgBox('Canal ' + Sc + ' introuvable dans le mode ', ModeName[CurMode], '.', MB_ICONEXCLAMATION);
      Ok := False;
    End
    Else Ci := Ix;
    If Ok And Not ParseDM(Sd, D) Then
    Begin
      MsgBox('Date incorrecte : JJ/MM (ex. 24/12).', '', '', MB_ICONEXCLAMATION);
      Ok := False;
    End;
    If Ok And Not ParseHM(Sh, H) Then
    Begin
      MsgBox('Heure incorrecte : HH:MM (ex. 20:30).', '', '', MB_ICONEXCLAMATION);
      Ok := False;
    End;
    Val(Sm, M, Er);
    If Ok And ((Er <> 0) Or (M < 1) Or (M > 600)) Then
    Begin
      MsgBox('Dur'#130'e incorrecte : de 1 a 600 minutes.', '', '', MB_ICONEXCLAMATION);
      Ok := False;
    End;
    If Ok Then
    Begin
      Start := D * 86400 + H;
      Dur := M * 60;
      If Start + Dur <= NowLocal Then
      Begin
        MsgBox('Cette heure est d'#130'j'#133' pass'#130'e.', '', '', MB_ICONEXCLAMATION);
        Ok := False;
      End;
    End;
    If Ok And (Chans[Ci].Kind = kdFire) Then
    Begin
      MsgBox('Le canal 0.1 Feu de chemin'#130'e est calcul'#130' en direct : il ne s''enregistre pas ',
             '(il est l'#133' 24 heures sur 24).', '', MB_ICONINFO);
      Exit;
    End;
    If Ok And (Chans[Ci].Kind = kdWeather) Then
    Begin
      MsgBox('Le canal 0.2 M'#130't'#130'o est calcul'#130' en direct : il ne s''enregistre pas ',
             '(il est l'#133' 24 heures sur 24).', '', MB_ICONINFO);
      Exit;
    End;
    If Ok Then
    Begin
      If St = '' Then St := 'Canal ' + ChNum(Chans[Ci]);
      If AddProg(Ci, Start, Dur, St) Then
        Note('Programm'#130' : ' + ChNum(Chans[Ci]) + ' ' + DateStr(Start) + ' ' + HM(Start) + ' (' + DurStr(Dur) + ')')
      Else MsgBox('La liste des enregistrements programm'#130's est pleine (32).', '', '', MB_ICONEXCLAMATION);
      Exit;
    End;
    Title := St;
  Until False;
End;

Procedure PlayFile(S : String);
Begin
  If RecOn Then RecReq := 2;
  If ScanOn Then Post(rqCancel, 0);
  PostFile(S);
  FillChar(PlayCh, SizeOf(PlayCh), 0);
  PlayCh.Origin := orFile;
  CurCh := -1;
  VidOn := False;
  Note('Lecture de ' + S);
  SetView(0);
End;

Procedure DlgOpenFile;
Var L, E, R, K, Sel : LongInt; S : String;
Begin
  ScanFiles;
  If Not DlgOpen('Ouvrir un fichier TS', 400, 260) Then Exit;
  DText(12, 8, 'Fichiers de C:\TV :', CLR_BLACK);
  L := DCtl(WC_LISTBOX, 0, WS_TABSTOP, 12, 28, 376, 140, 20);
  DLst := L;
  For K := 0 To NFl - 1 Do
    Dummy := WinSendMsg(L, LM_INSERTITEM, -1, Z(RPad(FlName[K], 14) + SizeStr(FlSize[K])));
  DText(12, 176, 'Ou le chemin d''un fichier :', CLR_BLACK);
  E := DEdit(12, 196, 376, 21, 100, '');
  If NFl > 0 Then Dummy := WinSendMsg(L, LM_SELECTITEM, 0, 1);
  Dummy := DBtn('Ouvrir', BS_PUSHBUTTON Or BS_DEFAULT, 12, 226, 100, ID_OK);
  Dummy := DBtn('Annuler', BS_PUSHBUTTON, 120, 226, 100, ID_CANCEL);
  R := DlgRun(L);
  S := CtlText(E);
  Sel := WinSendMsg(L, LM_QUERYSELECTION, -1, 0);
  DlgClose;
  If R <> ID_OK Then Exit;
  If S = '' Then
  Begin
    If (Sel >= 0) And (Sel < NFl) Then S := 'C:\TV\' + FlName[Sel] Else Exit;
  End;
  If Not FileExists(S) Then
  Begin
    MsgBox('Fichier introuvable : ', S, '', MB_ICONEXCLAMATION);
    Exit;
  End;
  PlayFile(S);
End;

{ ==================================================================== }
{ Aide                                                                  }
{ ==================================================================== }

Procedure ShowHelp;
Begin
  BigLen := 0;
  BigAdd('T'#130'l'#130'viseur : syntoniseur TV (ATSC, QAM, NTSC).'#10#10);
  BigAdd('Source -> Antenne, Air ou C'#131'ble choisit le mode ; Canal -> Rechercher (F5) ');
  BigAdd('parcourt les canaux RF du mode et garde ceux qui ont une '#130'mission.'#10#10);
  BigAdd('Canal + / - (ou Pg pr'#130'c. / Pg suiv.) change de canal ; taper un num'#130'ro (7.1, 78-1, 12) ');
  BigAdd('puis Entr'#130'e pour y aller ; Retour arri'#138're : canal d''avant.'#10#10);
  BigAdd('R enregistre le canal dans C:\TV\MMJJHHMM.TS, S arr'#136'te ; Enregistrement -> Programmer ');
  BigAdd('enregistre plus tard (T'#130'l'#130'viseur doit rester ouvert).'#10#10);
  BigAdd('F2 : horaire (guide PSIP) ; fl'#138'ches pour choisir, Entr'#130'e pour programmer. ');
  BigAdd('Horaire -> Actualiser lit l''horaire de tous les canaux.'#10#10);
  BigAdd('Canal 0.1 : Feu de chemin'#130'e, un canal local (sans antenne ni c'#131'ble) toujours en t'#136'te de la liste : ');
  BigAdd('des b'#150'ches qui br'#150'lent, avec le seul cr'#130'pitement du feu.'#10#10);
  BigAdd('Canal 0.2 : M'#130't'#130'o en continu, local lui aussi, juste apr'#138's le 0.1 : une pr'#130'sentatrice ');
  BigAdd('dessin'#130'e montre la m'#130't'#130'o du pays (COUNTRY= de CONFIG.SYS) et des grandes villes du monde, ');
  BigAdd('d''apr'#138's Open-Meteo.com (r'#130'seau n'#130'cessaire, mise '#133' jour toutes les 20 minutes).'#10#10);
  BigAdd('F11 ou Alt+Entr'#130'e (ou double clic sur l''image) : plein '#130'cran ; Echap revient '#133' la fen'#136'tre. ');
  BigAdd('La fen'#136'tre s''agrandit (bouton Agrandir ou bordure).'#10#10);
  BigAdd('Tab : vue suivante ; M : son coup'#130' ; F3 : quitter.');
  Dummy := Box2('Utilisation', MB_OK Or MB_ICONINFO);
End;

Procedure ShowTuners;
Begin
  BigLen := 0;
  BigAdd('Cl'#130' reconnue : Mygica (Geniatech) A681B, USB 1F4D:692F (aussi PT682C 1F4D:E691 et 1F4D:692A). ');
  BigAdd('Puce MaxLinear MxL692 : ATSC 8VSB (Antenne) et QAM 64/256 (C'#131'ble). Elle ne capte PAS le NTSC ');
  BigAdd('analogique (mode Air) malgr'#130' son annonce.'#10#10);
  BigAdd('Il faut un contr'#147'leur USB EHCI ou xHCI et GAMEPAD.DLL.'#10#10);
  BigAdd('Le micrologiciel de la MxL692 (MaxLinear) n''est pas livr'#130' avec OS2-Zero. Copier ');
  BigAdd('dvb-demod-mxl692.fw (paquet dvb-firmware de LibreELEC, par exemple) en ');
  BigAdd('C:\TV\MXL692.FW, ou le pilote Windows de la cl'#130' cyDtv.sys en C:\TV\CYDTV.SYS : ');
  BigAdd('T'#130'l'#130'viseur y retrouve l''image et la v'#130'rifie.'#10#10);
  BigAdd('Sans cl'#130', T'#130'l'#130'viseur montre une d'#130'monstration (C:\TV\DEMO.TS et des mires).');
  Dummy := Box2('Syntoniseurs', MB_OK Or MB_ICONINFO);
End;

Procedure About;
Begin
  BigLen := 0;
  BigAdd('T'#130'l'#130'viseur pour OS2-Zero'#10#10);
  BigAdd('Syntoniseur TV : ATSC (Antenne), NTSC (Air), QAM (C'#131'ble), horaire PSIP, ');
  BigAdd('enregistrement MPEG-2 TS.'#10#10);
  BigAdd('Canal 0.1 Feu de chemin'#130'e : image et son calcul'#130's en direct (flammes, b'#150'ches, braises).'#10#10);
  BigAdd('Canal 0.2 M'#130't'#130'o : pr'#130'sentatrice dessin'#130'e et musique calcul'#130'es en direct ; ');
  BigAdd('donn'#130'es m'#130't'#130'o d''Open-Meteo.com (CC BY 4.0).'#10#10);
  BigAdd('Pilote de la Mygica A681B d''apr'#138's les pilotes Linux mxl692 et dvbsky (GPL). ');
  BigAdd('D'#130'codeurs MPEG-2 et AC-3 d''apr'#138's FFmpeg (LGPL), repris de ANYMP4 et VIDPLAY.'#10#10);
  BigAdd('Sylvain Maltais - www.gladir.com/os2-0');
  Dummy := Box2('A propos de T'#130'l'#130'viseur', MB_OK Or MB_ICONINFO);
End;

Procedure ShowNow;
Var E, N : LongInt;
Begin
  If Not CurChOk Then
  Begin
    Note('Aucun canal');
    Exit;
  End;
  E := EvAt(CurCh, NowLocal);
  N := EvNext(CurCh, NowLocal);
  BigLen := 0;
  BigAdd(ChNum(Chans[CurCh]) + ' ' + Chans[CurCh].Long + #10#10);
  If E >= 0 Then
  Begin
    BigAdd(HM(Evs[E].Start) + ' - ' + HM(Evs[E].Start + Evs[E].Dur) + ' : ' + Evs[E].Title + #10);
    BigAdd(Evs[E].Desc + #10#10);
  End
  Else BigAdd('Pas d''horaire pour ce canal.'#10#10);
  If N >= 0 Then BigAdd('Ensuite, ' + HM(Evs[N].Start) + ' : ' + Evs[N].Title);
  Dummy := Box2(#144'mission en cours', MB_OK Or MB_ICONINFO);
End;

{ image du canal en BMP 24 bits dans C:\TV }
Procedure SaveSnap;
Var H, B, W, Hh, N, Sz : LongInt; Hd : Array[0..53] Of Byte; S : String; Pal : Array[0..63] Of Byte;
Begin
  If Not ShowVideo Then
  Begin
    Note('Pas d''image '#133' enregistrer');
    Exit;
  End;
  B := HoldFront;
  W := BgrW[B]; Hh := BgrH[B];
  N := 1;
  Repeat
    S := 'C:\TV\IMAGE' + Chr(48 + N Div 100) + Chr(48 + (N Div 10) Mod 10) + Chr(48 + N Mod 10) + '.BMP';
    Inc(N);
  Until Not FileExists(S) Or (N > 999);
  If BgrIdx[B] Then Sz := W * Hh Else Sz := W * Hh * 3;
  FillChar(Hd, SizeOf(Hd), 0);
  Hd[0] := Ord('B'); Hd[1] := Ord('M');
  PutLE(Hd, 2, 54 + Sz); PutLE(Hd, 10, 54); PutLE(Hd, 14, 40); PutLE(Hd, 18, W); PutLE(Hd, 22, Hh);
  Hd[26] := 1; Hd[28] := 24; PutLE(Hd, 34, Sz);
  If BgrIdx[B] Then
  Begin
    { 16 couleurs tramees : BMP de 8 bits par point, palette du VGA }
    PutLE(Hd, 2, 54 + 64 + Sz); PutLE(Hd, 10, 54 + 64); Hd[28] := 8; PutLE(Hd, 46, 16);
    For N := 0 To 15 Do
    Begin
      Pal[N * 4] := VgaRgb[N] And 255; Pal[N * 4 + 1] := (VgaRgb[N] Shr 8) And 255;
      Pal[N * 4 + 2] := (VgaRgb[N] Shr 16) And 255; Pal[N * 4 + 3] := 0;
    End;
  End;
  H := FCreate(S);
  If H = 0 Then
  Begin
    VDraw := -1;
    Note(#144'criture impossible : ' + S);
    Exit;
  End;
  Dummy := FWrite(H, LongInt(@Hd), 54);
  If BgrIdx[B] Then Dummy := FWrite(H, LongInt(@Pal), 64);
  Dummy := FWrite(H, LongInt(BgrBuf[B]), Sz);
  Dummy := DosClose(H);
  VDraw := -1;
  Note('Image enregistr'#130'e : ' + S + ' (' + IStr(W) + ' x ' + IStr(Hh) + ')');
End;

{ ==================================================================== }
{ Horaire : choix d'une emission                                        }
{ ==================================================================== }

Procedure GuideFollow;
Begin
  If (GSelEv >= 0) And (Evs[GSelEv].Used <> 0) Then
  Begin
    If Evs[GSelEv].Start >= GT0 + GSpan Then GT0 := (Evs[GSelEv].Start Div 1800) * 1800;
    If Evs[GSelEv].Start + Evs[GSelEv].Dur <= GT0 Then GT0 := (Evs[GSelEv].Start Div 1800) * 1800;
  End;
End;

Procedure GuideRow(D : LongInt);
Var T : LongInt;
Begin
  GRow := GRow + D;
  If GRow < 0 Then GRow := 0;
  If GRow >= NVis Then GRow := NVis - 1;
  If (GSelEv >= 0) And (Evs[GSelEv].Used <> 0) Then T := Evs[GSelEv].Start + 60 Else T := NowLocal;
  If T < GT0 Then T := GT0;
  GSelEv := RowEv(GRow, T, True);
End;

Procedure GuideMove(D : LongInt);
Var T : LongInt;
Begin
  If (GSelEv < 0) Or (Evs[GSelEv].Used = 0) Then
  Begin
    GSelEv := RowEv(GRow, NowLocal, True);
    GuideFollow;
    Exit;
  End;
  If D > 0 Then T := Evs[GSelEv].Start + Evs[GSelEv].Dur Else T := Evs[GSelEv].Start - 1;
  T := RowEv(GRow, T, D > 0);
  If T >= 0 Then GSelEv := T;
  GuideFollow;
End;

Procedure ProgSelected;
Begin
  If (GSelEv < 0) Or (GSelEv >= NEvs) Or (Evs[GSelEv].Used = 0) Or (GRow < 0) Or (GRow >= NVis) Then
  Begin
    MsgBox('Choisir d''abord une '#130'mission dans l''horaire (F2).', '', '', MB_ICONINFO);
    Exit;
  End;
  If Evs[GSelEv].Start + Evs[GSelEv].Dur <= NowLocal Then
  Begin
    MsgBox('Cette '#130'mission est termin'#130'e.', '', '', MB_ICONINFO);
    Exit;
  End;
  If Chans[VisIx[GRow]].Kind = kdFire Then
  Begin
    MsgBox('Le canal 0.1 Feu de chemin'#130'e est calcul'#130' en direct : il ne s''enregistre pas ',
           '(il est l'#133' 24 heures sur 24).', '', MB_ICONINFO);
    Exit;
  End;
  If Chans[VisIx[GRow]].Kind = kdWeather Then
  Begin
    MsgBox('Le canal 0.2 M'#130't'#130'o est calcul'#130' en direct : il ne s''enregistre pas ',
           '(il est l'#133' 24 heures sur 24).', '', MB_ICONINFO);
    Exit;
  End;
  DlgProg(VisIx[GRow], Evs[GSelEv].Start, Evs[GSelEv].Dur, Evs[GSelEv].Title);
End;

{ ==================================================================== }
{ Minuterie, souris, clavier                                            }
{ ==================================================================== }

Procedure CheckProgs;
Var K, Ci, T : LongInt; Ch : Boolean;
Begin
  T := NowLocal;
  Ch := False;
  For K := 0 To MaxProg - 1 Do
    If (Progs[K].Used <> 0) And (Progs[K].Origin = CurOrigin) Then
      Case Progs[K].State Of
        0 : If T >= Progs[K].Start + Progs[K].Dur Then
            Begin
              Progs[K].State := 3;
              Ch := True;
            End
            Else If (T >= Progs[K].Start) And Not RecOn And (RecReq = 0) And Not ScanOn Then
            Begin
              Ci := ProgChan(K);
              If Ci < 0 Then
              Begin
                Progs[K].State := 3;
                Ch := True;
              End
              Else
              Begin
                If CurMode <> Progs[K].Mode Then
                Begin
                  CurMode := Progs[K].Mode;
                  BuildVis;
                  SyncMenu;
                End;
                If CurCh <> Ci Then Tune(Ci);
                RecReqEnd := Progs[K].Start + Progs[K].Dur;
                RecReq := 1;
                Progs[K].State := 1;
                ActiveProg := K;
                Note('Enregistrement programm'#130' : ' + Progs[K].Title);
                Ch := True;
              End;
            End;
        1 : If Not RecOn And (RecReq = 0) And (T > Progs[K].Start + 5) Then
            Begin
              Progs[K].State := 2;
              Ch := True;
              If View = 3 Then ScanFiles;
            End;
      End;
  If Ch Then SaveProgs;
End;

Procedure Tick;
Var WasRec : Boolean;
Begin
  If ScanEndSeq <> LastScanEnd Then
  Begin
    LastScanEnd := ScanEndSeq;
    ScanEnded;
  End;
  If (ChanSeq <> LastChanSeq) And (ChBusy = 0) Then
  Begin
    LastChanSeq := ChanSeq;
    BuildVis;
    Dirty := True;
  End;
  If (NumEntry <> '') And (MsNow - NumT > 2500) Then GoNum(NumEntry);
  If MsNow - LastSec >= 1000 Then
  Begin
    LastSec := MsNow;
    WasRec := RecOn;
    CheckProgs;
    If (GuideSeq <> GuideSaved) And (MsNow - LastGuideSave > 60000) And Not ScanOn Then
    Begin
      GuideSaved := GuideSeq;
      LastGuideSave := MsNow;
      SaveGuide;
    End;
    If NowLocal - LastSynth > 1800 Then
    Begin
      LastSynth := NowLocal;
      SynthGuideAll;
    End;
    SyncMenu;
    Dirty := True;
  End;
  If Dirty Or (MsNow - LastRender > 500) Then Update
  Else If (View = 0) And (FrameSeq <> ShownSeq) Then DrawVideo(0);
End;

{ plein ecran : le cadre, le titre et le menu sortent de l'ecran, la zone
  cliente le couvre en entier et ne montre que l'image (comme NES.PAS) }
Procedure SetFull(On : Boolean);
Var Rc : Array[0..3] Of LongInt; Swp : Array[0..8] Of LongInt;
Begin
  If (On = FullScr) Or (MainFr = 0) Then Exit;
  ScrW := WinQuerySysValue(HWND_DESKTOP, SV_CXSCREEN); ScrH := WinQuerySysValue(HWND_DESKTOP, SV_CYSCREEN);
  If On Then
  Begin
    FillChar(Swp, SizeOf(Swp), 0);
    Dummy := WinQueryWindowPos(MainFr, LongInt(@Swp));
    { fenetre agrandie : d'abord retablie (SWP_RESTORE reprendrait sinon
      la taille d'avant l'agrandissement), agrandie de nouveau au retour }
    SavMax := 0;
    If (Swp[0] And SWP_MAXIMIZE) <> 0 Then
    Begin
      SavMax := 1;
      Dummy := WinSetWindowPos(MainFr, 0, 0, 0, 0, 0, SWP_RESTORE);
      Dummy := WinQueryWindowPos(MainFr, LongInt(@Swp));
    End;
    SavX := Swp[4]; SavY := Swp[3]; SavW := Swp[2]; SavH := Swp[1];
    FullScr := True;
    View := 0;
    NumEntry := '';
    Rc[0] := 0; Rc[1] := 0; Rc[2] := ScrW; Rc[3] := ScrH;
    Dummy := WinCalcFrameRect(MainFr, LongInt(@Rc), 0);
    Dummy := WinSetWindowPos(MainFr, HWND_TOP, Rc[0], Rc[1], Rc[2] - Rc[0], Rc[3] - Rc[1],
                             SWP_SIZE Or SWP_MOVE Or SWP_ZORDER Or SWP_SHOW);
  End
  Else
  Begin
    FullScr := False;
    If (SavW > 0) And (SavH > 0) Then
      Dummy := WinSetWindowPos(MainFr, HWND_TOP, SavX, SavY, SavW, SavH, SWP_SIZE Or SWP_MOVE Or SWP_ZORDER Or SWP_SHOW);
    If SavMax <> 0 Then Dummy := WinSetWindowPos(MainFr, HWND_TOP, 0, 0, 0, 0, SWP_MAXIMIZE Or SWP_ZORDER Or SWP_SHOW);
  End;
  Dummy := WinQueryWindowRect(MainCl, LongInt(@Rc));
  Layout(Rc[2] - Rc[0], Rc[3] - Rc[1]);
  Dummy := WinSetFocus(HWND_DESKTOP, MainCl);
  SyncMenu;
  Dirty := True;
  Dummy := WinInvalidateRect(MainCl, 0, 0);
End;

Procedure Click(X, Y : LongInt; Dbl : Boolean);
Var K, Np, T : LongInt;
Begin
  If FullScr Then
  Begin
    { plein ecran : un double clic revient a la fenetre }
    If Dbl Then SetFull(False);
    Exit;
  End;
  If Y <= TopH Then
  Begin
    For K := 0 To NViews - 1 Do
      If (X >= TabX[K]) And (X < TabX[K + 1]) Then SetView(K);
    Exit;
  End;
  Case View Of
    0 : If (Y >= BtnY) And (Y <= BtnY + 22) Then
        Begin
          If (X >= BtnX1(0)) And (X <= BtnX2(0)) Then ChanStep(-1)
          Else If (X >= BtnX1(1)) And (X <= BtnX2(1)) Then ChanStep(1)
          Else If (X >= BtnX1(2)) And (X <= BtnX2(2)) Then StartScan(1)
          Else If (X >= BtnX1(3)) And (X <= BtnX2(3)) Then
          Begin
            If RecOn Then RecHalt Else RecNow(0);
          End
          Else If (X >= BtnX1(4)) And (X <= BtnX2(4)) Then SetView(2);
        End
        Else If Dbl And (X >= VX) And (X < VX + VW) And (Y >= VY) And (Y < VY + VH) Then
        Begin
          { double clic sur l'image : plein ecran }
          SetFull(True);
          Exit;
        End;
    1 : If (Y >= LRow0) And (Y < LRow0 + ListRows * LRowH) Then
        Begin
          K := ListTop + (Y - LRow0) Div LRowH;
          If K < NVis Then
          Begin
            ListSel := K;
            If Dbl Then
            Begin
              Tune(VisIx[K]);
              SetView(0);
              Exit;
            End;
          End;
        End;
    2 : If (Y >= GRow0) And (Y < GRow0 + GRows * GRowH) Then
        Begin
          K := GTop + (Y - GRow0) Div GRowH;
          If K < NVis Then
          Begin
            GRow := K;
            If X >= GX0 Then
            Begin
              T := GT0 + (X - GX0) * GSpan Div (GX1 - GX0);
              GSelEv := RowEv(GRow, T, True);
              If Dbl Then
              Begin
                Update;
                ProgSelected;
                Exit;
              End;
            End
            Else If Dbl Then
            Begin
              Tune(VisIx[K]);
              SetView(0);
              Exit;
            End;
          End;
        End;
    3 : Begin
          Np := NProgs;
          If (Y >= 62) And (Y < 62 + 8 * 16) Then
          Begin
            K := (Y - 62) Div 16;
            If K < Np Then RecSel := K;
          End
          Else If (Y >= 224) And (Y < 224 + 9 * 16) Then
          Begin
            K := (Y - 224) Div 16;
            If K < NFl Then
            Begin
              RecSel := Np + K;
              If Dbl Then
              Begin
                PlayFile('C:\TV\' + FlName[K]);
                Exit;
              End;
            End;
          End;
        End;
  End;
  Dirty := True;
  Update;
End;

Procedure RecDelete;
Var Np, I : LongInt;
Begin
  Np := NProgs;
  If RecSel < Np Then
  Begin
    I := ProgIx(RecSel);
    If I < 0 Then Exit;
    If Progs[I].State = 1 Then RecHalt;
    Progs[I].Used := 0;
    SaveProgs;
    Note('Programmation retir'#130'e');
  End
  Else If RecSel - Np < NFl Then
  Begin
    BigLen := 0;
    BigAdd('Supprimer le fichier C:\TV\' + FlName[RecSel - Np] + ' ?');
    If Box2('Supprimer', MB_YESNO Or MB_QUERY) = MBID_YES Then
    Begin
      If DosDelete(Z('C:\TV\' + FlName[RecSel - Np])) = 0 Then Note('Fichier supprim'#130)
      Else Note('Suppression impossible (fichier ouvert ?)');
      ScanFiles;
    End;
  End;
  Dirty := True;
End;

Procedure ClearList;
Begin
  BigLen := 0;
  BigAdd('Effacer la liste des canaux du mode ' + ModeName[CurMode] + ' ?');
  If Box2('Canaux', MB_YESNO Or MB_QUERY) <> MBID_YES Then Exit;
  Post(rqStop, 0);
  ChBusy := 1;
  ClearChans(CurOrigin, CurMode);
  ChBusy := 0;
  CurCh := -1;
  BuildVis;
  SaveChans;
  Dirty := True;
End;

Procedure ToggleMute;
Begin
  Muted := Not Muted;
  If AudOn Then
    If Muted Then Dummy := MdmVolume(0) Else Dummy := MdmVolume(Volume);
  If Muted Then Note('Son coup'#130) Else Note('Son r'#130'tabli');
  SyncMenu;
End;

Procedure DoCommand(Id : LongInt);
Begin
  Case Id Of
    cmOpen : DlgOpenFile;
    cmSnap : SaveSnap;
    cmQuit : Dummy := WinPostMsg(MainCl, WM_QUIT, 0, 0);
    cmNext : ChanStep(1);
    cmPrev : ChanStep(-1);
    cmGoto : DlgGoto;
    cmLast : If (LastCh >= 0) And ChVisible(LastCh) Then Tune(LastCh);
    cmScan : StartScan(1);
    cmClear : ClearList;
    cmMode0..cmMode0 + 2 : SetMode(Id - cmMode0);
    cmSrcTuner : SetSource(skTuner);
    cmSrcDemo : SetSource(skDemo);
    cmView0..cmView0 + 4 : SetView(Id - cmView0);
    cmMute : ToggleMute;
    cmFull : SetFull(Not FullScr);
    cmRecNow : RecNow(0);
    cmRecStop : RecHalt;
    cmRecFor : DlgRecFor;
    cmProg : DlgProg(-1, 0, 0, '');
    cmProgList : SetView(3);
    cmGuide : SetView(2);
    cmNow : ShowNow;
    cmProgSel : ProgSelected;
    cmGuideRefresh : StartScan(2);
    cmHelp : ShowHelp;
    cmTuners : ShowTuners;
    cmAbout : About;
  End;
  Dirty := True;
End;

Function MainProc(H, Msg, Mp1, Mp2 : LongInt) : LongInt;
Var Fl, Vk, Cc0 : LongInt; Rc : Array[0..3] Of LongInt;
Begin
  MainProc := 0;
  Case Msg Of
    WM_PAINT : Paint(H);
    WM_ERASEBACKGROUND : MainProc := 0;
    WM_SIZE :
      Begin
        { fenetre agrandie, retablie ou redimensionnee : l'image suit }
        Dummy := WinQueryWindowRect(H, LongInt(@Rc));
        Layout(Rc[2] - Rc[0], Rc[3] - Rc[1]);
        Dirty := True;
      End;
    WM_TIMER : If ((Mp1 And $FFFF) = TM_UI) And (InDlg = 0) Then Tick;
    WM_BUTTON1DOWN, WM_BUTTON1DBLCLK :
      Begin
        Dummy := WinSetFocus(HWND_DESKTOP, H);
        If InDlg = 0 Then Click(Mp1 And $FFFF, CH - 1 - ((Mp1 Shr 16) And $FFFF), Msg = WM_BUTTON1DBLCLK);
        MainProc := 1;
      End;
    WM_COMMAND : If InDlg = 0 Then DoCommand(Mp1 And $FFFF);
    WM_CHAR :
      Begin
        Fl := Mp1 And $FFFF; Vk := (Mp2 Shr 16) And $FFFF; Cc0 := Mp2 And $FFFF;
        MainProc := 1;
        If (Fl And KC_KEYUP) <> 0 Then MainProc := WinDefWindowProc(H, Msg, Mp1, Mp2)
        Else If ((Fl And KC_VIRTUALKEY) <> 0) And (((Vk = VK_F11)) Or
                (((Fl And KC_ALT) <> 0) And ((Vk = VK_ENTER) Or (Vk = VK_NEWLINE)))) Then
          SetFull(Not FullScr)
        Else If FullScr And ((Fl And KC_VIRTUALKEY) <> 0) And (Vk = VK_ESC) And (NumEntry = '') Then
          SetFull(False)
        Else If ((Fl And KC_CHAR) <> 0) And (((Cc0 >= Ord('0')) And (Cc0 <= Ord('9'))) Or
                ((NumEntry <> '') And ((Cc0 = Ord('.')) Or (Cc0 = Ord('-'))))) Then
        Begin
          If Length(NumEntry) < 7 Then NumEntry := NumEntry + Chr(Cc0);
          NumT := MsNow;
          Dirty := True;
          Update;
        End
        Else If (Fl And KC_VIRTUALKEY) <> 0 Then
        Begin
          Case Vk Of
            VK_F1 : ShowHelp;
            VK_F2 : SetView(2);
            VK_F3 : Dummy := WinPostMsg(H, WM_QUIT, 0, 0);
            VK_F5 : StartScan(1);
            VK_TAB : SetView((View + 1) Mod NViews);
            VK_BACKTAB : SetView((View + NViews - 1) Mod NViews);
            VK_ESC : NumEntry := '';
            VK_BACKSPACE : If NumEntry <> '' Then Delete(NumEntry, Length(NumEntry), 1)
                           Else If (LastCh >= 0) And ChVisible(LastCh) Then Tune(LastCh);
            VK_UP : Case View Of
                      0 : ChanStep(1);
                      1 : Dec(ListSel);
                      2 : GuideRow(-1);
                      3 : Dec(RecSel);
                    End;
            VK_DOWN : Case View Of
                        0 : ChanStep(-1);
                        1 : Inc(ListSel);
                        2 : GuideRow(1);
                        3 : Inc(RecSel);
                      End;
            VK_LEFT : If View = 2 Then GuideMove(-1);
            VK_RIGHT : If View = 2 Then GuideMove(1);
            VK_PAGEUP : Case View Of
                          0 : ChanStep(1);
                          1 : ListSel := ListSel - ListRows;
                          2 : GT0 := GT0 - GSpan;
                        End;
            VK_PAGEDOWN : Case View Of
                            0 : ChanStep(-1);
                            1 : ListSel := ListSel + ListRows;
                            2 : GT0 := GT0 + GSpan;
                          End;
            VK_HOME : If View = 2 Then
                      Begin
                        GT0 := (NowLocal Div 1800) * 1800;
                        GSelEv := RowEv(GRow, NowLocal, True);
                      End
                      Else If View = 1 Then ListSel := 0;
            VK_END : If View = 1 Then ListSel := NVis - 1;
            VK_DELETE : If View = 3 Then RecDelete;
            VK_ENTER, VK_NEWLINE :
              If NumEntry <> '' Then GoNum(NumEntry)
              Else
                Case View Of
                  1 : If (ListSel >= 0) And (ListSel < NVis) Then
                      Begin
                        Tune(VisIx[ListSel]);
                        SetView(0);
                      End;
                  2 : ProgSelected;
                  3 : If (RecSel >= NProgs) And (RecSel - NProgs < NFl) Then PlayFile('C:\TV\' + FlName[RecSel - NProgs]);
                End;
          Else
            If (Fl And KC_CHAR) = 0 Then MainProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
          End;
          If (Fl And KC_CHAR) <> 0 Then
            Case Cc0 Of
              Ord('+') : ChanStep(1);
              Ord('-') : ChanStep(-1);
            End;
          Dirty := True;
          Update;
        End
        Else If (Fl And KC_CHAR) <> 0 Then
        Begin
          Case Cc0 Of
            Ord('+') : ChanStep(1);
            Ord('-') : ChanStep(-1);
            Ord('r'), Ord('R') : RecNow(0);
            Ord('s'), Ord('S') : RecHalt;
            Ord('m'), Ord('M') : ToggleMute;
            Ord('g'), Ord('G') : SetView(2);
          Else
            MainProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
          End;
          Dirty := True;
          Update;
        End
        Else MainProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
      End;
    WM_CLOSE : Dummy := WinPostMsg(H, WM_QUIT, 0, 0);
  Else
    MainProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
  End;
End;

{ ==================================================================== }
{ Mode /TEST (COM1) et /USBTEST                                         }
{ ==================================================================== }

Procedure WaitMs(N : LongInt);
Var T : LongInt;
Begin
  T := MsNow;
  While MsNow - T < N Do Dummy := DosSleep(20);
End;

Procedure TPost(Kind, Arg : LongInt);
Begin
  Post(Kind, Arg);
End;

{ ---- essai du canal 0.2 (TV /TEST) ---- }
Const
  MtJ1 : String = '{"latitude":45.5,"longitude":-73.57,"generationtime_ms":0.05,"utc_offset_seconds":-18000,' +
                  '"timezone":"America/Toronto","timezone_abbreviation":"GMT-5","elevation":36.0,' +
                  '"current_units":{"time":"iso8601","temperature_2m":"\u00b0C"},';
  MtJ2 : String = '"current":{"time":"2026-12-27T15:00","interval":900,"temperature_2m":-3.4,"relative_humidity_2m":78,' +
                  '"apparent_temperature":-8.9,"weather_code":71,"wind_speed_10m":15.2,"is_day":1},';
  MtJ3 : String = '"daily_units":{"time":"iso8601"},"daily":{"time":["2026-12-27","2026-12-28","2026-12-29","2026-12-30",' +
                  '"2026-12-31"],"weather_code":[71,3,0,61,95],';
  MtJ4 : String = '"temperature_2m_max":[-1.2,0.4,-5.0,2.25,3.1],"temperature_2m_min":[-6.8,-4.0,-12.3,-1.0,0.0]}}';
  MtM1 : String = '[{"latitude":48.86,"longitude":2.35,"utc_offset_seconds":3600,"current":{"time":"2026-12-27T21:00",' +
                  '"temperature_2m":6.1,"relative_humidity_2m":87,"apparent_temperature":3.0,"weather_code":61,' +
                  '"wind_speed_10m":12.0,"is_day":0}},';
  MtM2 : String = '{"latitude":51.5,"longitude":-0.12,"utc_offset_seconds":0,"current":{"time":"2026-12-27T20:00",' +
                  '"temperature_2m":4.5e0,"relative_humidity_2m":90,"apparent_temperature":1.2,"weather_code":45,' +
                  '"wind_speed_10m":8.3,"is_day":0}},';
  MtM3 : String = '{"latitude":-33.87,"longitude":151.2,"utc_offset_seconds":39600,"current":{"time":"2026-12-28T07:00",' +
                  '"temperature_2m":24.0,"relative_humidity_2m":null,"apparent_temperature":25.5,"weather_code":1,' +
                  '"wind_speed_10m":19.4,"is_day":1}}]';
  MtE1 : String = '{"error":true,"reason":"Latitude must be in range of -90 to 90\u00b0. Given: 145.0."}';
  MtB1 : String = '{"latitude":45.5,"current":{"temperature_2m":-3.4,';
  MtWmo : Array[0..12] Of LongInt = (0, 1, 2, 3, 45, 51, 61, 65, 71, 77, 81, 95, 99);

Var
  MtBuf : Array[0..2047] Of Byte;
  MtN : LongInt;

Procedure MtAdd(Const S : String);
Var K : LongInt;
Begin
  For K := 1 To Length(S) Do
    If MtN < SizeOf(MtBuf) Then
    Begin
      MtBuf[MtN] := Ord(S[K]);
      Inc(MtN);
    End;
End;

Procedure MtCheck(Ok : Boolean; Const S : String);
Begin
  If Ok Then Out('  OK : ' + S) Else Out('  ECHEC : ' + S);
End;

Procedure RunTestMeteo;
Var K, N, Ix, F0, T0, E, A0, Pk, V : LongInt; S : String; L : TMeLocs; Snd : Array[0..4095] Of Byte;
Begin
  Out('Canal 0.2 Meteo :');
  { 1. reponse d'un lieu (conditions actuelles et previsions) }
  MtN := 0; MtAdd(MtJ1); MtAdd(MtJ2); MtAdd(MtJ3); MtAdd(MtJ4);
  N := MeParse(@MtBuf, MtN, @L, 1);
  MtCheck(N = 1, 'JSON d''un lieu (' + IStr(MtN) + ' octets) : ' + IStr(N) + ' lieu');
  MtCheck((L[0].Temp = -34) And (L[0].Feel = -89) And (L[0].Hum = 78) And (L[0].Code = 71) And (L[0].Wind = 152) And
          (L[0].IsDay = 1) And (L[0].UtcOfs = -18000),
          'actuel ' + MeDeg(L[0].Temp) + ' ressenti ' + MeDeg(L[0].Feel) + ' humidite ' + IStr(L[0].Hum) + ' code ' +
          IStr(L[0].Code) + ' vent ' + IStr(L[0].Wind) + ' decalage ' + IStr(L[0].UtcOfs));
  MtCheck((L[0].DN = 5) And (L[0].DCode[4] = 95) And (L[0].DMax[3] = 23) And (L[0].DMin[2] = -123) And
          (L[0].DDay[0] = DaysFromCivil(2026, 12, 27)) And (HM(L[0].CurT) = '15:00'),
          'previsions : ' + IStr(L[0].DN) + ' jours, max[3] ' + IStr(L[0].DMax[3]) + ' min[2] ' + IStr(L[0].DMin[2]) +
          ', heure ' + HM(L[0].CurT));
  { 2. plusieurs lieux (tableau JSON) }
  MtN := 0; MtAdd(MtM1); MtAdd(MtM2); MtAdd(MtM3);
  N := MeParse(@MtBuf, MtN, @L, 20);
  MtCheck(N = 3, 'JSON de plusieurs lieux : ' + IStr(N) + ' lieux');
  MtCheck((L[0].Temp = 61) And (L[0].Code = 61) And (L[0].IsDay = 0) And (L[1].Temp = 45) And (L[1].Code = 45) And
          (L[2].Temp = 240) And (L[2].Hum = MeNone) And (L[2].UtcOfs = 39600) And (L[2].DN = 0),
          'Paris ' + MeDeg(L[0].Temp) + ', Londres ' + MeDeg(L[1].Temp) + ' (4.5e0), Sydney ' + MeDeg(L[2].Temp) +
          ' humidite null');
  { 3. erreur d'Open-Meteo et JSON tronque }
  MtN := 0; MtAdd(MtE1);
  N := MeParse(@MtBuf, MtN, @L, 1);
  MtCheck((N = -2) And (Copy(JReason, 1, 8) = 'Latitude'), 'erreur Open-Meteo : ' + IStr(N) + ' "' + JReason + '"');
  MtN := 0; MtAdd(MtB1);
  N := MeParse(@MtBuf, MtN, @L, 1);
  MtCheck(N = -1, 'JSON tronque refuse : ' + IStr(N));
  { 4. codes WMO }
  S := '';
  For K := 0 To 12 Do S := S + IStr(MtWmo[K]) + '=' + IStr(MeIconOf(MtWmo[K])) + ' ';
  Out('  pictogrammes WMO : ' + S);
  For K := 0 To 12 Do Out('    ' + IStr(MtWmo[K]) + ' : ' + MeWmo(MtWmo[K], False) + ' / ' + MeWmo(MtWmo[K], True));
  { 5. pays courant }
  K := MeFindPays(MeCountry);
  Out('  pays courant : COUNTRY=' + MeEnv('COUNTRY') + ' -> ' + IStr(MePC[K]) + ' ' + MePN[K] + ', ' +
      IStr(MePF[K + 1] - MePF[K]) + ' villes (' + MeVN[MePF[K]] + '...), ' + IStr(MeMaxW) + ' villes du monde');
  S := MeEnv('METEOHOTE');
  If S <> '' Then Out('  METEOHOTE=' + S);
  { 6. musique }
  MuStart(48000);
  Pk := 0;
  For K := 1 To 47 Do
  Begin
    MuFill(@Snd, 1024, False);
    For N := 0 To 1023 Do
    Begin
      V := SmallInt(Snd[N * 4] Or (Snd[N * 4 + 1] Shl 8));
      If Abs(V) > Pk Then Pk := Abs(V);
    End;
  End;
  MtCheck((Pk > 1000) And (Pk < 32000), 'musique : 1 s calculee, crete ' + IStr(Pk));
  MuReady := False;
  { 7. le canal : liste, horaire, reseau, images }
  Ix := ChanByNum('0.2');
  If Ix < 0 Then
  Begin
    Out('  ECHEC : canal 0.2 introuvable');
    Exit;
  End;
  Out('  Canal ' + ChNum(Chans[Ix]) + ' ' + Chans[Ix].Name + ' (' + Chans[Ix].Long + '), position ' + IStr(VisPos(Ix)) +
      ' dans la liste de ' + IStr(NVis) + ' canaux');
  E := EvAt(Ix, NowLocal);
  If E >= 0 Then Out('  Horaire : ' + Evs[E].Title + ' ' + HM(Evs[E].Start) + ' ' + DurStr(Evs[E].Dur))
  Else Out('  ECHEC : pas d''emission en cours sur 0.2');
  F0 := VidFrames; A0 := MuPos;
  PostTune(Ix);
  CurCh := Ix;
  T0 := MsNow;
  { premiere demande : on attend la reponse (90 s au plus) }
  WaitMs(1500);
  While MeBusy And (MsNow - T0 < 90000) Do WaitMs(500);
  If MeOkN > 0 Then
  Begin
    Out('  Open-Meteo (' + MeHostS + ', ' + IStr(MeReqMs) + ' ms, HTTPS ' + IStr(Ord(MeTls)) + ') : ' + IStr(MeD.NC) +
        ' villes du pays, ' + IStr(MeD.NW) + ' villes du monde, ' + MeVN[MePF[MeD.Pays]] + ' ' + MeDeg(MeD.C[0].Temp) + ' ' +
        MeWmo(MeD.C[0].Code, False));
    S := '';
    For K := 0 To MeD.NC - 1 Do S := S + MeDeg(MeD.C[K].Temp) + ' ';
    Out('    pays : ' + S);
    S := '';
    For K := 0 To MeD.NW - 1 Do S := S + MeDeg(MeD.W[K].Temp) + ' ';
    Out('    monde : ' + S);
    If MeD.UtcT <> 0 Then Out('    heure UTC (Date:) ' + HM(MeD.UtcT) + ', ' + MeWN[16] + ' ' + HM(MeD.UtcT + MeD.W[16].UtcOfs));
  End
  Else Out('  Pas de donnees (' + IStr(MeReqMs) + ' ms) : ' + MeErr + ' ; nouvel essai dans ' +
           IStr((MeNextMs - MsNow) Div 1000) + ' s');
  WaitMs(4000);
  Out('  Canal 0.2 ' + IStr(VidW) + ' x ' + IStr(VidH) + ' : ' + IStr(VidFrames - F0) + ' images (' + Dec10(MeFps) +
      ' images/s), segment ' + IStr(MeSeg) + ' (10 : difficultes techniques), fond refait en ' + IStr(MeBuildMs) +
      ' ms, image en ' + IStr(MeDrawMs) + ' ms');
  If AudNoCard Then Out('  son : pas de carte son')
  Else Out('  son : ' + IStr(MuPos - A0) + ' echantillons de musique a ' + IStr(AudRate) + ' Hz');
  VidBoxW := 640; VidBoxH := 480; VidDither := 1;
  WaitMs(2000);
  F0 := VidFrames;
  WaitMs(6000);
  Out('  Canal 0.2 en 16 couleurs tramees ' + IStr(VidW) + ' x ' + IStr(VidH) + ' : ' + IStr(VidFrames - F0) +
      ' images en 6 s (' + Dec10(MeFps) + ' images/s)');
  VidDither := 0; VidBoxW := VW0; VidBoxH := VH0;
  Post(rqStop, 0);
  WaitMs(300);
  { cout d'une image de chaque segment avec les donnees d'essai }
  If MeOkN = 0 Then
  Begin
    MtN := 0; MtAdd(MtJ1); MtAdd(MtJ2); MtAdd(MtJ3); MtAdd(MtJ4);
    N := MeParse(@MtBuf, MtN, @L, 1);
    Inc(MeGen);
    MeD.Pays := MeFindPays(MeCountry); MeD.NC := 1; MeD.C[0] := L[0];
    MtN := 0; MtAdd(MtM1); MtAdd(MtM2); MtAdd(MtM3);
    N := MeParse(@MtBuf, MtN, @L, 20);
    MeD.NW := 3;
    For K := 0 To 2 Do MeD.W[K] := L[K];
    MeD.UpdT := NowLocal; MeD.UtcT := 0;
    Inc(MeGen);
    MeOkMs := MsNow; MeState := 1; Inc(MeOkN);
  End;
  If (BgrBuf[0] <> Nil) And MeAlloc Then
  Begin
    MeFirst := 0;
    For E := 0 To 4 Do
    Begin
      MeFrame(BgrBuf[0], 640, 480);
      MeSeg := E; MeSegIx := E; MeSegT0 := MsNow; MeCacheKey := -1;
      T0 := MsNow;
      For K := 1 To 10 Do MeFrame(BgrBuf[0], 640, 480);
      Out('  segment ' + IStr(E) + ' : fond ' + IStr(MeBuildMs) + ' ms, ' + IStr((MsNow - T0) Div 10) +
          ' ms par image en 640 x 480');
    End;
    T0 := MsNow;
    For K := 1 To 10 Do MeFrame(BgrBuf[0], 448, 336);
    Out('  ' + IStr((MsNow - T0) Div 10) + ' ms par image en 448 x 336');
  End;
End;

Procedure RunTest;
Var K, T, T0, F0, A0, E, N, Ix : LongInt; S : String;
Begin
  Out('TV /TEST');
  Case UsbState Of
    1 : Out('GAMEPAD.DLL : absente');
    2 : Out('GAMEPAD.DLL : sans USBSTRWRITE (trop ancienne)');
    3 : Out('GAMEPAD.DLL : chargee, ' + IStr(NUsbDev) + ' peripherique(s) USB');
  End;
  If TunerFound Then Out('Syntoniseur : ' + TunerModel + ' ' + HexN(TnVid, 4) + ':' + HexN(TnPid, 4) + ' sur ' + HostName(TnHost))
  Else Out('Aucun syntoniseur Mygica A681B detecte');
  FwFind;
  Case FwState Of
    1 : Out('Micrologiciel MxL692 : absent (C:\TV\MXL692.FW)');
    2 : Out('Micrologiciel MxL692 : ' + FwWhy);
    3 : Out('Micrologiciel MxL692 : ' + FwName + ' (' + IStr(FwLen) + ' octets)');
  End;
  If Not FileExists(DemoPath) Then Out('ECHEC : ' + DemoPath + ' absent');
  { recherche de demonstration, mode Antenne }
  CurOrigin := orDemo; CurMode := mdAnt;
  TPost(rqScan, mdAnt);
  T := MsNow;
  WaitMs(300);
  While ScanOn And (MsNow - T < 60000) Do WaitMs(100);
  BuildVis;
  Out('Recherche Antenne : ' + ScanMsg + ' en ' + IStr((MsNow - T) Div 100) + ' dixiemes de s');
  For K := 0 To NVis - 1 Do
  Begin
    Ix := VisIx[K];
    Out('  ' + RPad(ChNum(Chans[Ix]), 6) + RPad(Chans[Ix].Name, 9) + RPad(Chans[Ix].Long, 34) + ' RF ' + IStr(Chans[Ix].Rf) +
        ' prog ' + IStr(Chans[Ix].Prog) + ' video ' + HexN(Chans[Ix].VPid, 4) + ' son ' + HexN(Chans[Ix].APid, 4));
  End;
  { lecture du canal 2.1 : image, son, horaire }
  Ix := ChanByNum('2.1');
  If Ix < 0 Then Out('ECHEC : canal 2.1 introuvable')
  Else
  Begin
    F0 := VidFrames; A0 := A3Frames;
    PostTune(Ix);
    CurCh := Ix;
    WaitMs(6000);
    Out('Canal 2.1 : ' + IStr(VidFrames - F0) + ' images (' + IStr(VidW) + ' x ' + IStr(VidH) + '), sautees ' +
        IStr(VidSkipped) + ', son AC-3 ' + IStr(A3Frames - A0) + ' trames (' + IStr(A3Kbps) + ' kbit/s, ' + IStr(A3Rate) +
        ' Hz), erreurs ' + IStr(A3Bad));
    If AudNoCard Then Out('  (pas de carte son : le son est decode sans sortie)');
    Out('  Tables : PAT ' + IStr(Ord(PatSeen)) + ' VCT ' + IStr(Ord(VctSeen)) + ' STT ' + IStr(Ord(SttSeen)) + ' MGT ' +
        IStr(Ord(MgtSeen)) + ' EIT ' + IStr(NEit) + ', decalage de demonstration ' + IStr(DemoShift) + ' s');
    N := 0;
    For E := 0 To NEvs - 1 Do
      If (Evs[E].Used <> 0) And (Evs[E].Origin = orDemo) And (Evs[E].Rf = 7) Then
      Begin
        Inc(N);
        If N <= 8 Then Out('  ' + DateStr(Evs[E].Start) + ' ' + HM(Evs[E].Start) + ' ' + DurStr(Evs[E].Dur) + ' src ' +
                           IStr(Evs[E].Src) + ' ' + Evs[E].Title + ' / ' + Cut(Evs[E].Desc, 40));
      End;
    Out('  Horaire : ' + IStr(N) + ' emissions sur RF 7');
    E := EvAt(Ix, NowLocal);
    If E >= 0 Then Out('  En cours sur 2.1 : ' + Evs[E].Title) Else Out('  ECHEC : pas d''emission en cours sur 2.1');
    { enregistrement de 3 secondes }
    RecReqEnd := 0; RecReq := 1;
    WaitMs(3200);
    RecReq := 2;
    T := MsNow;
    WaitMs(400);
    While RecOn And (MsNow - T < 8000) Do WaitMs(100);
    S := RecName;
    Out('Enregistrement : ' + S + ' ' + IStr(RecBytes) + ' octets');
    If (S <> '') And (RecBytes > 0) Then
    Begin
      F0 := VidFrames;
      PostFile(S);
      WaitMs(3500);
      Out('Relecture : ' + IStr(VidFrames - F0) + ' images, programme ' + IStr(SelProg) + ' ' + CurProgName + ', EIT ' + IStr(NEit));
    End;
  End;
  { mode Air (mires NTSC) et Cable }
  CurMode := mdAir;
  TPost(rqScan, mdAir);
  T := MsNow;
  WaitMs(300);
  While ScanOn And (MsNow - T < 60000) Do WaitMs(100);
  BuildVis;
  Out('Recherche Air : ' + ScanMsg + ' (' + IStr(NVis) + ')');
  CurMode := mdCab;
  TPost(rqScan, mdCab);
  T := MsNow;
  WaitMs(300);
  While ScanOn And (MsNow - T < 90000) Do WaitMs(100);
  BuildVis;
  S := '';
  For K := 0 To NVis - 1 Do S := S + ChNum(Chans[VisIx[K]]) + ' ';
  Out('Recherche Cable : ' + ScanMsg + ' : ' + S);
  Post(rqStop, 0);
  WaitMs(300);
  SaveChans;
  SaveGuide;
  { canal local 0.1 : feu de cheminee (image et son calcules) }
  Ix := ChanByNum('0.1');
  If Ix < 0 Then Out('ECHEC : canal 0.1 introuvable')
  Else
  Begin
    Out('Canal ' + ChNum(Chans[Ix]) + ' ' + Chans[Ix].Name + ' (' + Chans[Ix].Long + '), position ' + IStr(VisPos(Ix)) +
        ' dans la liste de ' + IStr(NVis) + ' canaux');
    F0 := VidFrames; A0 := SfSamples;
    PostTune(Ix);
    CurCh := Ix;
    WaitMs(8000);
    Out('Canal 0.1 ' + IStr(VidW) + ' x ' + IStr(VidH) + ' : ' + IStr(VidFrames - F0) + ' images en 8 s (' + Dec10(FoFps) +
        ' images/s), scene preparee en ' + IStr(FirePrepMs) + ' ms');
    If AudNoCard Then Out('  son : pas de carte son')
    Else Out('  son : ' + IStr(SfSamples - A0) + ' echantillons a ' + IStr(AudRate) + ' Hz, crete ' + IStr(SfPeak));
    E := EvAt(Ix, NowLocal);
    If E >= 0 Then Out('  Horaire : ' + Evs[E].Title + ' ' + HM(Evs[E].Start) + ' ' + DurStr(Evs[E].Dur))
    Else Out('  ECHEC : pas d''emission en cours sur 0.1');
    VidBoxW := 640; VidBoxH := 480;
    WaitMs(3000);
    F0 := VidFrames;
    WaitMs(6000);
    Out('Canal 0.1 ' + IStr(VidW) + ' x ' + IStr(VidH) + ' : ' + IStr(VidFrames - F0) + ' images en 6 s (' + Dec10(FoFps) +
        ' images/s), scene preparee en ' + IStr(FirePrepMs) + ' ms');
    VidDither := 1;
    WaitMs(3000);
    F0 := VidFrames;
    WaitMs(6000);
    Out('Canal 0.1 en 16 couleurs tramees ' + IStr(VidW) + ' x ' + IStr(VidH) + ' : ' + IStr(VidFrames - F0) + ' images en 6 s');
    VidDither := 0; VidBoxW := VW0; VidBoxH := VH0;
    Post(rqStop, 0);
    WaitMs(300);
    { cout d'une image, sans limite de cadence (fil de l'essai seul) }
    If FoPrepare(640, 480, 0) And (BgrBuf[0] <> Nil) Then
    Begin
      T0 := MsNow;
      For K := 1 To 20 Do FoFrame(BgrBuf[0], 640, 480);
      Out('Canal 0.1 : ' + IStr((MsNow - T0) Div 20) + ' ms par image en 640 x 480 (sans limite de cadence)');
      If FoPrepare(448, 336, 0) Then
      Begin
        T0 := MsNow;
        For K := 1 To 20 Do FoFrame(BgrBuf[0], 448, 336);
        Out('Canal 0.1 : ' + IStr((MsNow - T0) Div 20) + ' ms par image en 448 x 336 (sans limite de cadence)');
      End;
    End;
  End;
  { canal local 0.2 : meteo (Open-Meteo, presentatrice dessinee) }
  RunTestMeteo;
  Out('Pertes TS ' + IStr(TsDrops) + ', file AC-3 pleine ' + IStr(AesDrops) + ', silences ' + IStr(AudSil));
  Out('TV /TEST : fin');
End;

{ essai de la couche USB en bloc : commande INQUIRY a une cle de stockage }
Procedure RunUsbTest;
Var N, K, Hdl, R, SO, SI, P, H, L, T0, Got, Mo, Mi : LongInt; Cfg : Array[0..255] Of Byte;
    Cbw : Array[0..31] Of Byte; S : String; Ok : Boolean;
Begin
  Out('TV /USBTEST');
  If Not UsbOpen Then
  Begin
    Out('ECHEC : pile USB (GAMEPAD.DLL) indisponible, etat ' + IStr(UsbState));
    Exit;
  End;
  If FUPoll <> 0 Then Dummy := CC(FUPoll, 0, 0, 0);
  N := CC(FDevCount, 0, 0, 0);
  If N > 64 Then N := 64;
  Hdl := 0; Got := 0;
  For K := 0 To N - 1 Do
  Begin
    FillChar(DevInfo, SizeOf(DevInfo), 0);
    If CC(FDevInfo, K, LongInt(@DevInfo), 0) <> 0 Then
    Begin
      Inc(Got);
      Out('  ' + HexN(DevInfo[5], 4) + ':' + HexN(DevInfo[6], 4) + ' classe ' + HexN(DevInfo[11], 2) + ' ' +
          HostName(DevInfo[14]) + ' ' + GetZS(LongInt(@DevInfo) + 256, 40));
      If (DevInfo[11] = 8) And (Hdl = 0) Then
      Begin
        Hdl := DevInfo[0];
        TnHost := DevInfo[14];
      End;
    End;
  End;
  Out(IStr(Got) + ' peripherique(s) USB');
  If Hdl = 0 Then
  Begin
    Out('ECHEC : aucune cle de stockage USB');
    Exit;
  End;
  FillChar(Cfg, SizeOf(Cfg), 0);
  R := CC7(FUCtl, Hdl, $80, 6, $0200, 0, 255, LongInt(@Cfg));
  Mo := 0; Mi := 0; SO := 0; SI := 0;
  P := 0;
  While (P + 2 <= R) And (Cfg[P] >= 2) Do
  Begin
    If (Cfg[P + 1] = 5) And ((Cfg[P + 3] And 3) = 2) Then
    Begin
      If (Cfg[P + 2] And $80) <> 0 Then
      Begin
        If SI = 0 Then
        Begin
          SI := Cfg[P + 2]; Mi := Cfg[P + 4] + Cfg[P + 5] * 256;
        End;
      End
      Else If SO = 0 Then
      Begin
        SO := Cfg[P + 2]; Mo := Cfg[P + 4] + Cfg[P + 5] * 256;
      End;
    End;
    P := P + Cfg[P];
  End;
  Out('Points en bloc : sortie ' + HexN(SO, 2) + ' (' + IStr(Mo) + '), entree ' + HexN(SI, 2) + ' (' + IStr(Mi) + '), ' +
      HostName(TnHost));
  If (SO = 0) Or (SI = 0) Then Exit;
  SCmdOut := CC7(FStrOpen, Hdl, SO, 2, Mo, 0, 16384, 0);
  SCmdIn := CC7(FStrOpen, Hdl, SI, 2, Mi, 0, 16384, 0);
  Out('UsbStrOpen : sortie ' + IStr(SCmdOut) + ', entree ' + IStr(SCmdIn));
  If (SCmdOut <= 0) Or (SCmdIn <= 0) Then
  Begin
    If SCmdOut <= 0 Then Out('ECHEC : ' + UErr(SCmdOut)) Else Out('ECHEC : ' + UErr(SCmdIn));
    If SCmdOut < 0 Then SCmdOut := 0;
    If SCmdIn < 0 Then SCmdIn := 0;
    CloseStreams;
    Exit;
  End;
  Ok := True;
  For K := 1 To 3 Do
  Begin
    { CBW : INQUIRY de 36 octets }
    FillChar(Cbw, SizeOf(Cbw), 0);
    Cbw[0] := $55; Cbw[1] := $53; Cbw[2] := $42; Cbw[3] := $43;
    PutLE(Cbw, 4, $1000 + K); PutLE(Cbw, 8, 36);
    Cbw[12] := $80; Cbw[13] := 0; Cbw[14] := 6;
    Cbw[15] := $12; Cbw[19] := 36;
    R := CC(FStrWrite, SCmdOut, LongInt(@Cbw), 31);
    If R <> 31 Then
    Begin
      Out('ECHEC : UsbStrWrite rend ' + IStr(R) + ' (' + UErr(R) + ')');
      Ok := False;
      Break;
    End;
    { donnees (36) puis CSW (13) }
    Got := 0; S := '';
    T0 := MsNow;
    While (Got < 2) And (MsNow - T0 < 1500) Do
    Begin
      R := CC(FStrRead, SCmdIn, LongInt(RespBuf), 32768);
      P := 0;
      While P + 4 <= R Do
      Begin
        H := PLong(LongInt(RespBuf) + P)^;
        L := H And $FFFF;
        P := P + 4;
        If (((H Shr 16) And $FF) = 0) And (L > 0) Then
        Begin
          Inc(Got);
          If Got = 1 Then
          Begin
            S := '';
            For N := 8 To 34 Do If (N < L) And (RespBuf^[P + N] >= 32) Then S := S + Chr(RespBuf^[P + N]);
            Out('  donnees : ' + IStr(L) + ' octets, "' + S + '"');
          End
          Else Out('  CSW : ' + IStr(L) + ' octets, signature ' + HexN(RespBuf^[P + 3], 2) + HexN(RespBuf^[P + 2], 2) +
                   HexN(RespBuf^[P + 1], 2) + HexN(RespBuf^[P], 2) + ', etat ' + IStr(RespBuf^[P + 12]));
        End;
        P := P + ((L + 3) And Not 3);
      End;
      If R = 0 Then Dummy := DosSleep(2);
    End;
    If Got < 2 Then
    Begin
      Out('ECHEC : reponse incomplete (' + IStr(Got) + ')');
      Ok := False;
      Break;
    End;
  End;
  CloseStreams;
  If Ok Then Out('TV /USBTEST : flux en bloc en sortie et en entree : OK') Else Out('TV /USBTEST : ECHEC');
End;

{ ==================================================================== }
{ Programme principal                                                   }
{ ==================================================================== }

Var
  Fl, K, E, Cx, Cy : LongInt;
  Rc : Array[0..3] Of LongInt;
  Tid1, Tid2, Tid3, Tid4 : LongInt;
  S : String;

Function Alloc(N : LongInt) : Pointer;
Var P : LongInt;
Begin
  P := 0;
  If DosAllocMem(LongInt(@P), N, $13) <> 0 Then P := 0;
  Alloc := Pointer(P);
End;

Begin
  TestMode := False; ToCon := False; UsbTestMode := False; ForceDemo := False; FilePath := '';
  For K := 1 To ParamCount Do
  Begin
    S := UpStr(ParamStr(K));
    If S = '/TEST' Then TestMode := True
    Else If S = '/CON' Then ToCon := True
    Else If S = '/USBTEST' Then UsbTestMode := True
    Else If S = '/DEMO' Then ForceDemo := True
    Else If (S <> '') And (S[1] <> '/') Then FilePath := ParamStr(K);
  End;
  InitCrc;
  InitClip;
  NoiseSeed := MsNow;
  Volume := 80;
  TsRing := Alloc(RingPk * 188);
  VDraw := -1; VWkBuf := -1; VMiBuf := -1; VFront := 0;
  { tampons d'image a la taille de l'ecran (fenetre agrandie, plein ecran) }
  ScrW := WinQuerySysValue(HWND_DESKTOP, SV_CXSCREEN); ScrH := WinQuerySysValue(HWND_DESKTOP, SV_CYSCREEN);
  If (ScrW < 640) Or (ScrH < 480) Then
  Begin
    ScrW := 640; ScrH := 480;
  End;
  RndMaxW := ScrW And Not 3; RndMaxH := ScrH;
  If RndMaxW > 1600 Then RndMaxW := 1600;
  If RndMaxH > 1200 Then RndMaxH := 1200;
  For K := 0 To NBgr - 1 Do BgrBuf[K] := Alloc(RndMaxW * RndMaxH * 3 + 1024);
  If (BgrBuf[0] = Nil) Or (BgrBuf[NBgr - 1] = Nil) Then
  Begin
    For K := 0 To NBgr - 1 Do
      If BgrBuf[K] <> Nil Then Dummy := DosFreeMem(LongInt(BgrBuf[K]));
    RndMaxW := 640; RndMaxH := 480;
    For K := 0 To NBgr - 1 Do BgrBuf[K] := Alloc(RndMaxW * RndMaxH * 3 + 1024);
  End;
  MireTmp := Alloc(VW0 * VH0 * 3 + 1024);
  VidBoxW := VW0; VidBoxH := VH0;
  VEs := Alloc(1572864 + 65536);
  FrBuf := Alloc(1572864 + 65536);
  RecBuf := Alloc(262144 + 4096);
  Aes := Alloc(AesSz);
  AudRing := Alloc(AudRingSz);
  If (TsRing = Nil) Or (BgrBuf[0] = Nil) Or (BgrBuf[NBgr - 1] = Nil) Or (VEs = Nil) Or (FrBuf = Nil) Or (RecBuf = Nil) Or
     (Aes = Nil) Or (AudRing = Nil) Then
  Begin
    If TestMode Then Out('ECHEC : memoire insuffisante');
    Halt(1);
  End;
  Dummy := DosCreateDir(Z('C:\TV'), 0);
  DemoPath := 'C:\TV\DEMO.TS';
  CurMode := mdAnt; CurCh := -1; LastCh := -1; RfDoneGen := -1; GT0 := 0; GSelEv := -1; ActiveProg := -1;
  For K := 0 To 2 Do ModeCh[K] := -1;
  LoadFont;
  If UsbTestMode Then
  Begin
    If UsbLoad Then RunUsbTest Else Out('TV /USBTEST : GAMEPAD.DLL indisponible (etat ' + IStr(UsbState) + ')');
    If UsbOpened And (FGpClose <> 0) Then Dummy := CC(FGpClose, 0, 0, 0);
    Halt(0);
  End;
  TunerFound := False;
  If UsbLoad Then TunerFound := TunerDetect;
  If TunerFound Then TunerMsg := TunerModel + ' d'#130'tect'#130'e'
  Else TunerMsg := 'Aucun syntoniseur Mygica A681B d'#130'tect'#130;
  If TunerFound And Not ForceDemo Then
  Begin
    SrcKind := skTuner; CurOrigin := orTuner;
  End
  Else
  Begin
    SrcKind := skDemo; CurOrigin := orDemo;
  End;
  SigDemo := CurOrigin = orDemo;
  LoadChans;
  LoadGuide;
  LoadProgs;
  SynthGuideAll;
  LastSynth := NowLocal;
  { fils : son (d'abord : il alloue sa memoire), travail, source }
  Dummy := DosCreateThread(LongInt(@Tid1), LongInt(@AudThread), 0, 0, 262144);
  K := 0;
  While (A3Ready = 0) And (K < 100) Do
  Begin
    Dummy := DosSleep(20);
    Inc(K);
  End;
  Dummy := DosCreateThread(LongInt(@Tid2), LongInt(@WkThread), 0, 0, 262144);
  Dummy := DosCreateThread(LongInt(@Tid3), LongInt(@SrcThread), 0, 0, 131072);
  { canal 0.2 : fil du reseau (Open-Meteo), endormi tant que le canal n'est pas regarde }
  Dummy := DosCreateThread(LongInt(@Tid4), LongInt(@MeThread), 0, 0, 65536);
  If SrcKind = skTuner Then Post(rqSource, skTuner);
  If TestMode Then
  Begin
    RunTest;
    SrcQuit := 1; WkQuit := 1; A3Quit := 1; MeQuit := 1;
    WaitMs(500);
    If UsbOpened And (FGpClose <> 0) Then Dummy := CC(FGpClose, 0, 0, 0);
    Halt(0);
  End;
  Hab := WinInitialize(0);
  Hmq := WinCreateMsgQueue(Hab, 0);
  { image en memoire de la fenetre : assez grande pour tout l'ecran }
  ScrW := WinQuerySysValue(HWND_DESKTOP, SV_CXSCREEN); ScrH := WinQuerySysValue(HWND_DESKTOP, SV_CYSCREEN);
  E := ScrW; If E < CW0 Then E := CW0;
  K := ScrH; If K < CH0 Then K := CH0;
  FbMax := ((E + 3) And Not 3) * K;
  Fb := Alloc(FbMax + 64); Prev := Alloc(FbMax + 64);
  If (Fb = Nil) Or (Prev = Nil) Then Halt(1);
  FullScr := False;
  Layout(CW0, CH0);
  Dummy := WinRegisterClass(Hab, Z('TvMain'), LongInt(@MainProc), 0, 0);
  { cadre redimensionnable et bouton Agrandir ; plein ecran par F11 }
  Fl := FCF_TITLEBAR Or FCF_SYSMENU Or FCF_SIZEBORDER Or FCF_MINBUTTON Or FCF_MAXBUTTON Or FCF_TASKLIST;
  MainFr := WinCreateStdWindow(HWND_DESKTOP, 0, LongInt(@Fl), Z('TvMain'), Z2('T'#130'l'#130'viseur'), 0, 0, 0,
                               LongInt(@MainCl));
  If MainFr = 0 Then Halt(1);
  BuildMenu;
  SetTitle;
  { profondeur de l'ecran : en 16 couleurs, le canal 0.1 est trame }
  ScrBpp := 24;
  K := WinOpenWindowDC(MainCl);
  If K <> 0 Then
    If DevQueryCaps(K, 16, 1, LongInt(@ScrBpp)) = 0 Then ScrBpp := 24;
  If ScrBpp <= 4 Then VidDither := 1 Else VidDither := 0;
  Rc[0] := 0; Rc[1] := 0; Rc[2] := CW; Rc[3] := CH;
  Dummy := WinCalcFrameRect(MainFr, LongInt(@Rc), 0);
  Cx := WinQuerySysValue(HWND_DESKTOP, SV_CXSCREEN); Cy := WinQuerySysValue(HWND_DESKTOP, SV_CYSCREEN);
  E := Cx - (Rc[2] - Rc[0]);
  If E < 0 Then E := 0;
  K := Cy - (Rc[3] - Rc[1]);
  If K < 0 Then K := 0;
  Dummy := WinSetWindowPos(MainFr, HWND_TOP, E Div 2, K Div 2, Rc[2] - Rc[0], Rc[3] - Rc[1],
                           SWP_SIZE Or SWP_MOVE Or SWP_ZORDER Or SWP_SHOW Or SWP_ACTIVATE);
  Dummy := WinSetFocus(HWND_DESKTOP, MainCl);
  LastSec := MsNow; LastGuideSave := MsNow; GuideSaved := GuideSeq; LastScanEnd := ScanEndSeq;
  If FilePath <> '' Then PlayFile(FilePath)
  Else SetMode(CurMode);
  SyncMenu;
  StartUi;
  While WinGetMsg(Hab, LongInt(@Qmsg), 0, 0, 0) <> 0 Do Dummy := WinDispatchMsg(Hab, LongInt(@Qmsg));
  StopUi;
  If RecOn Then RecReq := 2;
  SaveChans;
  SaveGuide;
  SaveProgs;
  { fin des fils (1,5 s au plus) }
  SrcQuit := 1;
  K := 0;
  While (SrcDone = 0) And (K < 50) Do
  Begin
    Dummy := DosSleep(20);
    Inc(K);
  End;
  WkQuit := 1; A3Quit := 1; MeQuit := 1;
  K := 0;
  While ((WkDone = 0) Or (AudDone = 0)) And (K < 50) Do
  Begin
    Dummy := DosSleep(20);
    Inc(K);
  End;
  If AudOn Then Dummy := MdmStop;
  If TunerReady Then Dummy := MxCmd1(OpPower, 0, 0);
  CloseStreams;
  If UsbOpened And (FGpClose <> 0) Then Dummy := CC(FGpClose, 0, 0, 0);
  Dummy := WinDestroyWindow(MainFr);
End.
